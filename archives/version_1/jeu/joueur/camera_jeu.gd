# camera_jeu.gd : la caméra qui suit le héros, avec des effets selon les situations :
#   - elle regarde un peu en avant dans la direction où le héros marche ;
#   - elle se rapproche doucement pendant un dialogue ;
#   - elle tremble (tonnerre, coup reçu, combat qui commence...) ;
#   - elle peut zoomer sur un point (début de combat).
# Utilisation depuis un autre script : camera.secouer(0.6), camera.zoomer_sur(position, 2.0, 0.4)...

class_name CameraJeu  # Nom du script, utilisable partout sous le nom "CameraJeu".
extends Camera2D      # Une caméra 2D.

const AVANCE := 18.0             # De combien de pixels la caméra regarde devant le héros.
var ZOOM_DIALOGUE: float = Donnees.reglage("zoom_dialogue", 1.12)   # Zoom pendant un dialogue (reglages_jeu.csv).

var tremblement := 0.0           # Force actuelle du tremblement (de 0 à 1). Diminue toute seule.
var bruit := FastNoiseLite.new() # Un "bruit" pour que le tremblement soit naturel (pas tout à fait au hasard).
var temps := 0.0                 # Temps qui passe (pour parcourir le bruit).
var zoom_normal := 1.0           # Zoom habituel (une forêt peut avoir un zoom différent d'un village).
var effet_en_cours := false      # Vrai pendant un zoom spécial (début de combat) : on ne touche plus au zoom.
var decalage_voulu := Vector2.ZERO  # Où la caméra veut regarder (devant le héros).
var decalage := Vector2.ZERO        # Le décalage réel (avec des virgules) ; à l'écran, on l'arrondit au pixel.


# Appelée une fois au démarrage.
func _ready() -> void:
	bruit.frequency = 2.5                                   # Un bruit qui varie vite (tremblement nerveux).
	position_smoothing_enabled = false                      # La caméra reste collée au héros (au pixel près : pas de tremblotement).
	Meteo.tonnerre.connect(func(): secouer(0.55))           # Un coup de tonnerre fait trembler l'écran.
	Heros.touche.connect(func(perte): secouer(0.25 + perte * 0.1))  # Être blessé aussi.
	var carte = get_tree().get_first_node_in_group("carte")
	if carte != null and "zoom_camera" in carte:            # Chaque carte peut choisir son zoom.
		zoom_normal = carte.zoom_camera
	zoom = Vector2(zoom_normal, zoom_normal)


# Appelée à chaque image : on applique les effets.
func _process(delta: float) -> void:
	temps += delta
	var heros = get_parent()
	if heros is Personnage and heros.en_mouvement:          # Quand le héros marche, on regarde devant lui.
		decalage_voulu = Vector2(heros.regard) * AVANCE
	decalage = decalage.lerp(decalage_voulu, delta * 3.0)   # On glisse doucement vers ce point...
	if not effet_en_cours:                                  # (pendant un zoom de combat, c'est le zoom qui décide)
		offset = decalage.round()                           # ... mais toujours sur un pixel entier (sinon le décor tremblote).
	if not effet_en_cours:                                  # Zoom selon la situation :
		var voulu := zoom_normal * (ZOOM_DIALOGUE if Dialogue.est_ouvert else 1.0)  # un peu plus près pendant un dialogue.
		zoom = zoom.lerp(Vector2(voulu, voulu), delta * 4.0)
	if tremblement > 0.0:                                   # Tremblement :
		var force := tremblement * tremblement              # (au carré : les petits tremblements restent légers)
		offset += Vector2(bruit.get_noise_2d(temps * 60.0, 0.0), bruit.get_noise_2d(0.0, temps * 60.0)) * 14.0 * force
		rotation = bruit.get_noise_2d(temps * 40.0, 50.0) * 0.04 * force  # Une toute petite rotation, pour l'effet.
		tremblement = max(0.0, tremblement - delta * 1.6)   # Le tremblement s'éteint petit à petit.
	else:
		rotation = 0.0


# Fait trembler la caméra. "force" de 0 (rien) à 1 (très fort).
func secouer(force: float) -> void:
	tremblement = clamp(max(tremblement, force * Parametres.valeur("tremblements")), 0.0, 1.0)  # (réglable dans les paramètres)


# Zoome vers un point du monde (ex : sur un ennemi au début d'un combat). À attendre avec "await".
func zoomer_sur(point: Vector2, zoom_vise: float, duree: float) -> void:
	effet_en_cours = true
	var anim := create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	anim.tween_property(self, "zoom", Vector2(zoom_vise, zoom_vise), duree)
	anim.tween_property(self, "offset", point - get_parent().global_position, duree)
	await anim.finished


# Revient au zoom normal, centré sur le héros.
func revenir(duree: float = 0.4) -> void:
	var anim := create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	anim.tween_property(self, "zoom", Vector2(zoom_normal, zoom_normal), duree)
	anim.tween_property(self, "offset", Vector2.ZERO, duree)
	await anim.finished
	decalage = Vector2.ZERO
	effet_en_cours = false
