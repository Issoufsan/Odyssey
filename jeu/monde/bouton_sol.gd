# bouton_sol.gd : un BOUTON AU SOL (une dalle de pierre gravée d'une rune), pour les petites énigmes.
# Seule une CAISSE poussée dessus l'enfonce (le héros et les petits objets sont trop légers) :
# la dalle s'abaisse, la rune s'allume en or, et le signal « active » part (ex : une barrière s'ouvre).
# Une fois enfoncé, il le reste (l'énigme est résolue).
#
# Pour en poser un :  var b := BoutonSol.poser(self, Vector2i(21, 12))  puis  b.active.connect(ma_fonction)

class_name BoutonSol  # Utilisable partout sous le nom « BoutonSol ».
extends Node2D        # Un dessin posé dans la carte (il ne bloque pas sa case : on marche dessus).

signal active                         # Envoyé une seule fois, quand une caisse enfonce le bouton.

const TAILLE := 22                    # La dalle fait 22 x 22 pixels (au milieu de sa case de 32).
const PIERRE := Color(0.55, 0.53, 0.5)          # La pierre claire de la dalle.
const PIERRE_SOMBRE := Color(0.34, 0.32, 0.31)  # Le bord et l'ombre de la dalle.
const RUNE_ETEINTE := Color(0.25, 0.23, 0.22)   # La rune gravée, éteinte.
const RUNE_ALLUMEE := Color(1.0, 0.82, 0.3)     # La rune allumée (encre dorée du Système).

var case_bouton := Vector2i.ZERO      # La case du bouton.
var enfonce := false                  # Vrai quand une caisse l'a enfoncé.


# Pose un bouton au sol sur une case de la carte. Renvoie le bouton.
static func poser(z: Zone, c: Vector2i) -> BoutonSol:
	var b := BoutonSol.new()                          # Un nouveau bouton...
	b.case_bouton = c                                 # ... sur cette case...
	b.position = Vector2(c * Decor.CASE)              # ... (coin haut-gauche de la case, en pixels).
	z.add_child(b)                                    # Posé dans la carte.
	return b                                          # Renvoyé.


func _ready() -> void:
	z_index = Decor.Z_AU_SOL                          # Tout plat : sous les personnages et les caisses, sur le sol.
	z_as_relative = false                             # (même règle que les fleurs et les tapis)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST   # Pixel net.


# Un objet arrive sur le bouton : seule une caisse (assez lourde) l'enfonce.
func appuyer(objet: Node) -> void:
	if enfonce:                                       # Déjà enfoncé : rien de plus.
		return
	if not (objet is ObjetMobile and objet.poussable()):   # Un pot, un sac : trop léger.
		return
	enfonce = true                                    # Il s'enfonce...
	queue_redraw()                                    # ... (on redessine la dalle)...
	if Sons.has_method("jouer_effet"):                # ... avec un « clac » de pierre.
		Sons.jouer_effet("coffre_fermer", 1.0, 0.7)
	active.emit()                                     # On prévient (la barrière s'ouvre...).


# Le dessin de la dalle (des rectangles nets, pixel par pixel).
func _draw() -> void:
	var marge := (Decor.CASE - TAILLE) / 2            # La dalle est centrée dans sa case.
	var descente := 1 if enfonce else 0               # Enfoncée : le dessus descend d'un pixel.
	draw_rect(Rect2(marge, marge + 1, TAILLE, TAILLE), PIERRE_SOMBRE)                 # L'ombre / le bord de la dalle.
	draw_rect(Rect2(marge, marge + descente, TAILLE, TAILLE - 1), PIERRE_SOMBRE)      # Le contour.
	var dessus := Rect2(marge + 1, marge + 1 + descente, TAILLE - 2, TAILLE - 3)      # Le dessus de la dalle.
	draw_rect(dessus, PIERRE.darkened(0.15) if enfonce else PIERRE)                   # (plus sombre quand elle est enfoncée)
	draw_rect(Rect2(dessus.position, Vector2(dessus.size.x, 1)), PIERRE.lightened(0.2))   # Un reflet clair en haut.
	var encre := RUNE_ALLUMEE if enfonce else RUNE_ETEINTE   # La couleur de la rune.
	var m := Vector2(Decor.CASE / 2.0, Decor.CASE / 2.0 + descente).floor()   # Le milieu de la dalle.
	draw_rect(Rect2(m.x - 1, m.y - 6, 2, 12), encre)  # La rune : un trait vertical...
	draw_rect(Rect2(m.x - 5, m.y - 1, 10, 2), encre)  # ... un trait horizontal (une croix)...
	draw_rect(Rect2(m.x - 4, m.y - 5, 2, 2), encre)   # ... et quatre petits points en diagonale.
	draw_rect(Rect2(m.x + 2, m.y - 5, 2, 2), encre)
	draw_rect(Rect2(m.x - 4, m.y + 3, 2, 2), encre)
	draw_rect(Rect2(m.x + 2, m.y + 3, 2, 2), encre)
