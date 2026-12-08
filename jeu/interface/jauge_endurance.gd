# jauge_endurance.gd : comment le joueur VOIT l'endurance du héros (endurance.gd). Deux façons, au choix dans les
# réglages (Reglages.jauge_endurance, décision du 08/12) :
#   - "rond" : un petit cercle vert à côté du héros, qui se vide ; il n'apparaît que quand la jauge n'est pas pleine
#     (style Zelda Breath of the Wild) ; ROUGE quand le héros est épuisé (marche forcée) ;
#   - "barre" : une barre fine sous les cœurs et les pièces (hud.gd), toujours là.
# Ce fichier dessine les deux : JaugeEndurance.rond(...) pour le cercle, JaugeEndurance.barre(...) pour la barre.

class_name JaugeEndurance  # Utilisable partout sous le nom « JaugeEndurance ».
extends Node2D

const VERT := Color(0.42, 0.85, 0.35)          # La jauge normale.
const ROUGE := Color(0.90, 0.30, 0.25)         # Épuisé : marche forcée.
const FOND := Color(0.10, 0.08, 0.06, 0.55)    # Le fond sombre (la partie vide).
const RAYON := 5.0                             # Le rayon du cercle, en pixels du jeu.
const EPAISSEUR := 2.0                         # L'épaisseur du trait.
const PLACE_ROND := Vector2(20, -46)           # Où est le cercle : à droite de la tête du héros, un peu écarté (rapport du 08/12 : « trop collé »).
const VITESSE_FONDU := 3.0                     # Le cercle apparaît / disparaît en 1/3 de seconde.

var endurance: Endurance = null                # L'endurance qu'on montre.
var est_barre := false                         # Vrai = la barre (dans le HUD) ; faux = le rond (près du héros).
var _opacite := 0.0                            # (le rond : son fondu)


# Le cercle près du héros (à ajouter comme enfant du héros).
static func rond(son_endurance: Endurance) -> JaugeEndurance:
	var j := JaugeEndurance.new()
	j.endurance = son_endurance
	j.name = "JaugeEndurance"
	j.position = PLACE_ROND
	j.z_index = 20                             # Au-dessus du décor proche.
	return j


func _process(delta: float) -> void:
	if endurance == null or not is_instance_valid(endurance):   # Plus d'endurance (héros parti) : rien.
		visible = false
		return
	var voulu := 1.0 if (Reglages.jauge_endurance == "rond" and not endurance.pleine()) else 0.0   # Montré seulement s'il bouge.
	_opacite = move_toward(_opacite, voulu, VITESSE_FONDU * delta)   # Un fondu doux.
	visible = _opacite > 0.0
	modulate.a = _opacite
	queue_redraw()                             # (on redessine : la jauge bouge)


func _draw() -> void:
	if endurance == null:
		return
	var couleur := ROUGE if endurance.epuise else VERT
	draw_arc(Vector2.ZERO, RAYON, 0.0, TAU, 24, FOND, EPAISSEUR + 1.0)   # Le cercle vide, sombre.
	var fin := -PI / 2.0 + TAU * endurance.part()                     # Le cercle plein part du haut, dans le sens des aiguilles.
	if endurance.part() > 0.0:
		draw_arc(Vector2.ZERO, RAYON, -PI / 2.0, fin, 24, couleur, EPAISSEUR)


# ------------------------------------------------------------------ LA BARRE (sous les cœurs)

# Une barre fine pour le HUD (un Control) : elle lit l'endurance du héros (groupe « heros ») à chaque image.
class Barre extends Control:
	const HAUTEUR := 3.0                       # Épaisseur de la barre (en taille « petit »).
	const LARGEUR := 34.0                      # Longueur de la barre (en taille « petit »).

	func _init() -> void:
		name = "BarreEndurance"
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(_delta: float) -> void:
		visible = Reglages.jauge_endurance == "barre"   # Seulement si le joueur a choisi la barre.
		custom_minimum_size = Vector2(Reglages.taille_interface(LARGEUR), Reglages.taille_interface(HAUTEUR))   # Suit la taille du texte.
		queue_redraw()

	func _draw() -> void:
		var h := get_tree().get_first_node_in_group("heros")       # Le héros...
		var e: Endurance = h.get("endurance") if h else null       # ... et son endurance.
		draw_rect(Rect2(Vector2.ZERO, size), FOND)                  # Le fond.
		if e:
			var couleur := ROUGE if e.epuise else VERT
			draw_rect(Rect2(Vector2.ZERO, Vector2(size.x * e.part(), size.y)), couleur)   # La partie pleine.
