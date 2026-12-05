# hud.gd : le PETIT AFFICHAGE de la carte, en haut à gauche, discret :
#   ♥♥♥  (les cœurs du héros, voir jeu/systemes/etat_heros.gd)
#   🪙 12 (ses pièces)
# Il se cache pendant les combats et les scènes animées (le monde est alors « en scène »).
# Il fait aussi remonter doucement la vie du héros hors combat (EtatHeros.regenerer).

class_name Hud   # Utilisable partout sous le nom « Hud ».
extends Control  # Un élément d'interface.

const ICONE_PIECE := "res://assets/graphismes/lpc/objets/icones/rpg/I_GoldCoin.png"   # La pièce d'or.
const MARGE := Vector2(6, 5)       # La distance au coin haut gauche de l'écran.

var coeurs: RangeeCoeurs           # La rangée de cœurs.
var icone_piece: TextureRect       # La petite pièce.
var texte_pieces: Label            # Le nombre de pièces.


func _ready() -> void:
	name = "Hud"
	mouse_filter = Control.MOUSE_FILTER_IGNORE                # Il ne gêne pas la souris.
	position = MARGE
	coeurs = RangeeCoeurs.new()                               # Les cœurs, tout en haut.
	add_child(coeurs)
	icone_piece = TextureRect.new()                           # La pièce, sous les cœurs.
	icone_piece.texture = load(ICONE_PIECE)
	icone_piece.expand_mode = TextureRect.EXPAND_IGNORE_SIZE  # On la réduit...
	icone_piece.custom_minimum_size = Vector2(10, 10)         # ... à 10 × 10 pixels.
	icone_piece.size = Vector2(10, 10)
	icone_piece.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone_piece.position = Vector2(-1, 11)
	icone_piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(icone_piece)
	texte_pieces = Label.new()                                # Le nombre, à droite de la pièce.
	texte_pieces.position = Vector2(11, 8)
	texte_pieces.add_theme_font_size_override("font_size", 9)
	texte_pieces.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55))
	texte_pieces.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	texte_pieces.add_theme_constant_override("outline_size", 3)
	texte_pieces.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(texte_pieces)
	_maj()


# À chaque image : la vie remonte doucement (hors combat), puis l'affichage suit les valeurs du héros.
func _process(delta: float) -> void:
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	var en_scene := monde != null and monde.en_scene          # Combat ou scène animée en cours ?
	visible = not en_scene                                    # Caché pendant le combat et les scènes.
	if not en_scene:
		EtatHeros.regenerer(delta)                            # (Pas de vie qui remonte pendant un combat.)
	_maj()


# Recopie les valeurs du héros (cœurs, armure, pièces).
func _maj() -> void:
	coeurs.definir(EtatHeros.pv, EtatHeros.pv_max(), EtatHeros.armure)
	texte_pieces.text = str(EtatHeros.pieces)
