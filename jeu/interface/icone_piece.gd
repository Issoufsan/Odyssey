# icone_piece.gd : une PETITE PIÈCE D'OR dessinée en pixel art (8 x 8 points), à côté d'un prix (boutique).
# Mêmes couleurs que la pièce du compteur en haut à gauche (I_GoldCoin) : bord brun, or, reflet clair, ombre.
# Chaque point est un carré de « pixel » pixels d'écran (1, 2, 3...) : la pièce reste nette à toutes les tailles.
#
# Pour en mettre une :  var p := IconePiece.new() ; p.regler_hauteur(Reglages.police(8)) ; un_conteneur.add_child(p)

class_name IconePiece  # Utilisable partout sous le nom « IconePiece ».
extends Control        # Un petit élément d'interface, dessiné à la main.

const DESSIN := [      # La pièce, ligne par ligne : B = bord, O = or, L = reflet clair, S = ombre, . = vide.
	"..BBBB..",
	".BOOOOB.",
	"BOLLOOSB",
	"BOLOOOSB",
	"BOOOOOSB",
	"BOOOOSSB",
	".BSSSSB.",
	"..BBBB..",
]
const COULEURS := {    # La couleur de chaque lettre (prises sur la pièce du compteur).
	"B": Color(0.42, 0.25, 0.05),   # Le bord, brun foncé (lisible sur toutes les icônes).
	"O": Color(0.96, 0.76, 0.2),    # L'or.
	"L": Color(1.0, 0.95, 0.6),     # Le reflet, presque blanc.
	"S": Color(0.78, 0.52, 0.1),    # L'ombre, en bas à droite.
}
const COTE := 8        # La pièce fait 8 points de côté.

var pixel := 1         # La taille d'un point, en pixels d'écran.


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE                   # Elle ne gêne pas la souris.
	size_flags_vertical = Control.SIZE_SHRINK_CENTER             # Centrée en hauteur à côté du nombre.
	regler_hauteur(COTE)                                         # 8 x 8 au départ.


# Choisit la taille d'un point pour que la pièce fasse à peu près « hauteur » pixels (toujours un nombre entier).
func regler_hauteur(hauteur: float) -> void:
	pixel = maxi(1, floori(hauteur / COTE))                      # 1 point = 1, 2, 3... pixels (jamais flou).
	custom_minimum_size = Vector2(COTE, COTE) * pixel            # La place qu'elle prend.
	queue_redraw()                                               # On la redessine.


# Dessine la pièce point par point.
func _draw() -> void:
	for y in COTE:                                               # Chaque ligne...
		for x in COTE:                                           # ... chaque point :
			var lettre: String = DESSIN[y][x]                    #   sa lettre,
			if COULEURS.has(lettre):                             #   (« . » = rien)
				draw_rect(Rect2(x * pixel, y * pixel, pixel, pixel), COULEURS[lettre])   #   un petit carré de couleur.
