# indicateur_touche.gd : la petite touche "E" qui flotte au-dessus d'un PNJ ou d'un objet
# quand le héros est tourné vers lui et peut interagir.

class_name IndicateurTouche  # Nom du script, utilisable partout sous le nom "IndicateurTouche".
extends Node2D               # Node2D = un élément placé dans le monde.

const POLICE := preload("res://assets/polices/PixelifySans.ttf")  # La police d'écriture pixel.

var cible: Node = null   # Le PNJ ou l'objet au-dessus duquel on s'affiche (null = caché).


# Appelée une fois au démarrage : on dessine la touche "E".
func _ready() -> void:
	top_level = true      # Position indépendante du héros : on se place nous-mêmes au-dessus de la cible.
	z_index = 110         # Par-dessus tout le reste, même les bulles.
	visible = false       # Caché au départ.
	var touche := PanelContainer.new()            # Le dessin de la touche :
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.96, 0.93, 0.85)      # fond crème,
	style.border_color = Color(0.25, 0.18, 0.1)   # bordure brune,
	style.set_border_width_all(1)
	style.border_width_bottom = 3                 # plus épaisse en bas (effet de touche en relief),
	style.set_corner_radius_all(3)                # coins arrondis.
	style.content_margin_left = 4
	style.content_margin_right = 4
	touche.add_theme_stylebox_override("panel", style)
	touche.position = Vector2(-7, -10)            # Centrée sur notre position.
	add_child(touche)
	var lettre := Label.new()                     # La lettre "E".
	lettre.text = "E"
	lettre.add_theme_font_override("font", POLICE)
	Parametres.regler_police(lettre, 10)  # Taille du texte (agrandie selon les paramètres).
	lettre.add_theme_color_override("font_color", Color(0.2, 0.14, 0.08))
	touche.add_child(lettre)


# Choisit la cible à indiquer (null pour cacher l'indicateur).
func suivre(nouvelle_cible: Node) -> void:
	cible = nouvelle_cible
	visible = cible != null


# Appelée à chaque image : on se place au-dessus de la cible, avec un léger flottement de haut en bas.
func _process(_delta: float) -> void:
	if cible == null or not is_instance_valid(cible):   # Plus de cible :
		visible = false                                 # on se cache.
		return
	var flottement := roundf(sin(Time.get_ticks_msec() / 200.0) * 1.5)  # Petit mouvement de haut en bas.
	global_position = cible.point_indicateur() + Vector2(0, flottement)
