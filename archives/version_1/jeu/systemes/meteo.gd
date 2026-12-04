# meteo.gd : le temps qu'il fait (soleil, nuages, pluie, orage, brouillard). Il change au fil de la journée.
#   - La pluie tombe (particules), l'orage fait des éclairs et trembler l'écran, le brouillard voile la vue.
#   - Le ciel s'assombrit quand il pleut (lumiere_du_jour.gd utilise la "teinte" de la météo).
#   - Les villageois réagissent : sous la pluie, ceux qui flânent rentrent s'abriter.
# Chargé automatiquement au lancement (autoload "Meteo").

extends CanvasLayer  # Une couche par-dessus la carte (sous le HUD) pour dessiner la pluie et le brouillard.

signal changement(temps: String)  # Signal envoyé quand le temps change.
signal tonnerre                    # Signal envoyé à chaque coup de tonnerre (pour secouer la caméra).

# Les temps possibles (donnees/tableaux/meteo.csv) : nom affiché, couleur du ciel, pluie, brouillard, fréquence.
var TEMPS: Dictionary = Donnees.meteo

var temps := "soleil"                    # Le temps actuel.
var teinte := Color(1, 1, 1)             # La couleur du ciel (change en douceur).
var prochain_changement := 0             # Minute de jeu (depuis le début) du prochain changement.
var pluie: CPUParticles2D                # Les gouttes de pluie.
var brouillard: TextureRect              # Le voile de brouillard.
var eclair: ColorRect                    # Le flash blanc des éclairs.
var minuteur_tonnerre := 8.0             # Secondes avant le prochain éclair (pendant un orage).
var actif := true                        # Faux à l'intérieur des maisons et pendant les combats.


# Appelée une fois au démarrage : on fabrique la pluie, le brouillard et l'éclair.
func _ready() -> void:
	layer = 3                                      # Au-dessus de la carte, sous le HUD (5) et les dialogues (10).
	pluie = CPUParticles2D.new()                   # Les gouttes :
	pluie.amount = 260                             # nombre de gouttes à l'écran,
	pluie.lifetime = 0.7                           # durée de vie d'une goutte (secondes),
	pluie.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	pluie.emission_rect_extents = Vector2(420, 10) # elles naissent sur une ligne au-dessus de l'écran,
	pluie.position = Vector2(360, -20)
	pluie.direction = Vector2(-0.25, 1)            # elles tombent en biais (un peu de vent),
	pluie.spread = 3.0
	pluie.gravity = Vector2(0, 0)
	pluie.initial_velocity_min = 520.0             # et vite.
	pluie.initial_velocity_max = 620.0
	pluie.texture = _texture_goutte()              # Une goutte = un petit trait bleuté.
	pluie.emitting = false
	add_child(pluie)

	brouillard = TextureRect.new()                 # Le brouillard : un bruit nuageux qui défile lentement.
	var bruit := NoiseTexture2D.new()
	bruit.width = 320
	bruit.height = 180
	bruit.seamless = true
	bruit.noise = FastNoiseLite.new()
	bruit.noise.frequency = 0.012
	brouillard.texture = bruit
	brouillard.stretch_mode = TextureRect.STRETCH_TILE
	brouillard.size = Vector2(1280, 720)
	brouillard.position = Vector2(-320, -180)
	brouillard.modulate = Color(0.92, 0.94, 0.97, 0.0)
	brouillard.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(brouillard)

	eclair = ColorRect.new()                       # Le flash des éclairs : un rectangle blanc invisible.
	eclair.color = Color(1, 1, 1, 0)
	eclair.size = Vector2(640, 360)
	eclair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(eclair)
	prochain_changement = _minutes_totales() + randi_range(120, 300)


# Appelée à chaque image.
func _process(delta: float) -> void:
	if _minutes_totales() >= prochain_changement:              # C'est l'heure de changer de temps ?
		changer(_tirer_au_sort())
		prochain_changement = _minutes_totales() + randi_range(Donnees.reglage("meteo_duree_min", 120), Donnees.reglage("meteo_duree_max", 360))  # (reglages_jeu.csv)
	var infos: Dictionary = TEMPS[temps]
	teinte = teinte.lerp(infos["teinte"], delta * 0.5)         # Le ciel change de couleur en douceur.
	var visible_ici: bool = actif and visible and Parametres.valeur("effets_meteo")  # (le joueur peut couper les effets)
	pluie.emitting = visible_ici and infos["pluie"] > 0.0
	pluie.modulate.a = clampf(infos["pluie"], 0.35, 1.0)      # Pluie fine = gouttes plus discrètes, orage = bien visibles.
	var opacite_voulue: float = 0.45 * infos["brouillard"] if visible_ici else 0.0
	brouillard.modulate.a = move_toward(brouillard.modulate.a, opacite_voulue, delta * 0.2)  # Le brouillard arrive doucement.
	brouillard.position.x = fmod(brouillard.position.x - delta * 8.0, 320.0) - 320.0         # Il dérive vers la gauche.
	eclair.color.a = move_toward(eclair.color.a, 0.0, delta * 2.5)                            # Le flash s'éteint vite.
	if temps == "orage" and visible_ici:                       # Pendant un orage : des éclairs de temps en temps.
		minuteur_tonnerre -= delta
		if minuteur_tonnerre <= 0.0:
			minuteur_tonnerre = randf_range(6.0, 16.0)
			eclair.color.a = 0.75                              # Flash !
			tonnerre.emit()                                    # Boum (la caméra tremble).


# Change le temps (ex : Meteo.changer("pluie")).
func changer(nouveau: String) -> void:
	if nouveau == temps or not TEMPS.has(nouveau):
		return
	temps = nouveau
	changement.emit(temps)


# Vrai s'il pleut (pluie ou orage).
func pleut() -> bool:
	return TEMPS[temps]["pluie"] > 0.0


# Le nom du temps à afficher (ex : "Pluie").
func nom_du_temps() -> String:
	return TEMPS[temps]["nom"]


# Tire au sort le prochain temps, selon les poids (le soleil est le plus fréquent).
func _tirer_au_sort() -> String:
	var total := 0
	for cle in TEMPS:
		total += TEMPS[cle]["poids"]
	var tirage := randi_range(1, total)
	for cle in TEMPS:
		tirage -= TEMPS[cle]["poids"]
		if tirage <= 0:
			return cle
	return "soleil"


# Le temps écoulé depuis le début du jeu, en minutes (jours compris).
func _minutes_totales() -> int:
	return (Horloge.jour - 1) * Horloge.MINUTES_PAR_JOUR + Horloge.minutes()


# Fabrique l'image d'une goutte de pluie : un trait de 1 × 7 pixels, plus clair en bas.
func _texture_goutte() -> Texture2D:
	var image := Image.create(1, 7, false, Image.FORMAT_RGBA8)
	for y in 7:
		image.set_pixel(0, y, Color(0.75, 0.82, 1.0, 0.25 + y * 0.08))
	return ImageTexture.create_from_image(image)
