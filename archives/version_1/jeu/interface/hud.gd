# hud.gd : l'affichage permanent en haut de l'écran ("HUD").
#   - en haut à droite : les 5 cœurs de vie, puis les pièces, puis le jour, l'heure et la météo ;
#   - en haut à gauche : les petites notifications ("+5 pièces", "Nouvelle mission"...).
# Chargé automatiquement au lancement (autoload "Hud").

extends CanvasLayer  # Une couche fixe par-dessus le jeu.

const POLICE := preload("res://assets/polices/PixelifySans.ttf")  # La police pixel.

# Le dessin d'un cœur, pixel par pixel ("#" = contour, "o" = intérieur, "." = vide).
const MOTIF_COEUR := [
	".##.##.",
	"#oo#oo#",
	"#ooooo#",
	"#ooooo#",
	".#ooo#.",
	"..#o#..",
	"...#...",
]
const ECHELLE_COEUR := 2  # Chaque pixel du motif devient un carré de 2 × 2 pixels.

var coeurs: Array[TextureRect] = []   # Les 5 cœurs affichés.
var texture_plein: Texture2D          # Cœur plein (rouge).
var texture_moitie: Texture2D         # Demi-cœur.
var texture_vide: Texture2D           # Cœur vide (gris).
var etiquette_pieces: Label           # Le nombre de pièces.
var etiquette_heure: Label            # Le jour, l'heure et la météo.
var zone_notifications: VBoxContainer # Les notifications en haut à gauche.
var pv_affiches := -1                 # Les PV affichés (pour faire "sauter" un cœur quand ils changent).


# Appelée une fois au démarrage : on fabrique l'affichage.
func _ready() -> void:
	layer = 5                                                 # Au-dessus du jeu, sous les dialogues (10) et les combats (20).
	texture_plein = _dessiner_coeur(Color(0.86, 0.13, 0.17), 7)   # Rouge, entièrement rempli.
	texture_moitie = _dessiner_coeur(Color(0.86, 0.13, 0.17), 4)  # Rouge à moitié (les 4 colonnes de gauche).
	texture_vide = _dessiner_coeur(Color(0.86, 0.13, 0.17), 0)    # Vide.

	var colonne := VBoxContainer.new()                         # Une colonne en haut à droite.
	colonne.alignment = BoxContainer.ALIGNMENT_BEGIN
	colonne.add_theme_constant_override("separation", 2)
	colonne.position = Vector2(470, 6)
	colonne.size = Vector2(164, 60)
	add_child(colonne)

	var ligne_coeurs := HBoxContainer.new()                    # Les 5 cœurs côte à côte.
	ligne_coeurs.alignment = BoxContainer.ALIGNMENT_END
	ligne_coeurs.add_theme_constant_override("separation", 2)
	colonne.add_child(ligne_coeurs)
	for i in Heros.PV_MAX / 2:                                 # 10 demi-cœurs = 5 cœurs.
		var coeur := TextureRect.new()
		coeur.texture = texture_plein
		coeur.pivot_offset = Vector2(7, 7)                     # Pour l'animation "sauter" (grossit depuis son centre).
		ligne_coeurs.add_child(coeur)
		coeurs.append(coeur)

	etiquette_pieces = _etiquette(13, Color(1.0, 0.86, 0.35))  # Les pièces, en doré.
	etiquette_pieces.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	colonne.add_child(etiquette_pieces)

	etiquette_heure = _etiquette(12, Color(0.96, 0.92, 0.8))   # Jour, heure, météo.
	etiquette_heure.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	colonne.add_child(etiquette_heure)

	zone_notifications = VBoxContainer.new()                   # Les notifications, en haut à gauche.
	zone_notifications.position = Vector2(8, 8)
	zone_notifications.add_theme_constant_override("separation", 3)
	add_child(zone_notifications)

	Heros.change.connect(_mettre_a_jour)                       # Quand le héros change, on met à jour.
	Horloge.nouvelle_minute.connect(func(_m): _mettre_a_jour_heure())  # Chaque minute : l'heure.
	_mettre_a_jour()
	_mettre_a_jour_heure()


# Met à jour les cœurs et les pièces.
func _mettre_a_jour() -> void:
	for i in coeurs.size():
		var reste := Heros.pv - i * 2                          # Combien de demi-cœurs pour ce cœur-là.
		coeurs[i].texture = texture_plein if reste >= 2 else (texture_moitie if reste == 1 else texture_vide)
	if pv_affiches != -1 and Heros.pv != pv_affiches:          # La vie a changé : le cœur concerné "saute".
		var index: int = clampi(min(Heros.pv, pv_affiches) / 2, 0, coeurs.size() - 1)
		var saut := create_tween()
		saut.tween_property(coeurs[index], "scale", Vector2(1.6, 1.6), 0.08)
		saut.tween_property(coeurs[index], "scale", Vector2.ONE, 0.15)
	pv_affiches = Heros.pv
	etiquette_pieces.text = "%d pièces" % Heros.pieces


# Met à jour le jour, l'heure et la météo.
func _mettre_a_jour_heure() -> void:
	etiquette_heure.text = "%s · Jour %d · %s" % [Meteo.nom_du_temps(), Horloge.jour, Horloge.texte_heure()]


# Affiche une petite notification en haut à gauche pendant quelques secondes (ex : "+5 pièces").
func notifier(texte: String, icone: Texture2D = null) -> void:
	var fond := PanelContainer.new()                           # Un petit cadre sombre.
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.08, 0.07, 0.85)
	style.set_corner_radius_all(3)
	style.content_margin_left = 5
	style.content_margin_right = 7
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	fond.add_theme_stylebox_override("panel", style)
	var ligne := HBoxContainer.new()
	fond.add_child(ligne)
	if icone != null:                                          # L'icône de l'objet (si on en a une).
		var image := TextureRect.new()
		image.texture = icone
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.custom_minimum_size = Vector2(16, 16)
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ligne.add_child(image)
	var etiquette := _etiquette(12, Color(0.96, 0.94, 0.9))
	etiquette.text = texte
	ligne.add_child(etiquette)
	zone_notifications.add_child(fond)
	fond.modulate.a = 0.0                                      # Apparition en fondu...
	var anim := create_tween()
	anim.tween_property(fond, "modulate:a", 1.0, 0.2)
	anim.tween_interval(3.0)                                   # ... reste 3 secondes...
	anim.tween_property(fond, "modulate:a", 0.0, 0.5)          # ... puis disparaît.
	anim.tween_callback(fond.queue_free)


# Fabrique l'image d'un cœur à partir du motif. "colonnes_remplies" = combien de colonnes sont rouges (7 = plein).
func _dessiner_coeur(couleur: Color, colonnes_remplies: int) -> Texture2D:
	var image := Image.create(7 * ECHELLE_COEUR, 7 * ECHELLE_COEUR, false, Image.FORMAT_RGBA8)
	for y in MOTIF_COEUR.size():
		for x in MOTIF_COEUR[y].length():
			var caractere: String = MOTIF_COEUR[y][x]
			var c := Color(0, 0, 0, 0)                                     # Transparent par défaut.
			if caractere == "#":
				c = Color(0.15, 0.05, 0.05)                                # Contour sombre.
			elif caractere == "o":
				c = couleur if x < colonnes_remplies else Color(0.35, 0.3, 0.3)  # Rouge, ou gris si vide.
				if x < colonnes_remplies and y == 1:
					c = couleur.lightened(0.45)                            # Un petit reflet en haut.
			image.fill_rect(Rect2i(x * ECHELLE_COEUR, y * ECHELLE_COEUR, ECHELLE_COEUR, ECHELLE_COEUR), c)
	return ImageTexture.create_from_image(image)


# Crée une étiquette de texte avec la police pixel et un contour sombre (lisible sur tous les fonds).
func _etiquette(taille: int, couleur: Color) -> Label:
	var etiquette := Label.new()
	etiquette.add_theme_font_override("font", POLICE)
	Parametres.regler_police(etiquette, taille)  # Taille du texte (agrandie selon les paramètres).
	etiquette.add_theme_color_override("font_color", couleur)
	etiquette.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.04))
	etiquette.add_theme_constant_override("outline_size", 4)
	return etiquette
