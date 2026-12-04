# pont.gd : un pont de bois à rambardes, horizontal, qui enjambe un cours d'eau sur une rangée de cases.
# Dessin LPC (base_out_atlas) : bout gauche (colonne 16), milieu (17) répété, bout droit (18).
# Le dessin est coupé en DEUX, sinon le héros a l'air de marcher SUR les rambardes (bug vu en jeu) :
#   - l'arrière (rambarde du fond) : sous les personnages ;
#   - l'avant (rambarde de devant) : trié avec les personnages, il passe DEVANT celui qui traverse
#     et cache ses pieds, comme sur un vrai pont.

class_name Pont
extends Node2D

const IMAGE := "res://assets/graphismes/lpc/decors/Atlas/base_out_atlas.png"
const COUPURE := 45        # Ligne du dessin (en pixels) où commence la rambarde de devant.
const DESCENTE := 22       # Décalage vers le bas : les pieds du héros (bas de sa case) tombent sur les planches du tablier.

var rangee := 0            # La rangée du tablier (où l'on marche).
var debut := 0             # Première et dernière colonne du pont (sur la terre ferme de chaque côté).
var fin := 0
var avants: Array[Sprite2D] = []   # Les morceaux de rambarde de devant (pour les tests).


# RÈGLE : le chemin doit arriver TOUT DROIT sur la rangée du tablier, des deux côtés (vérifié par les tests).

# Pose un pont dans une zone, de la colonne x0 à x1, sur la rangée y.
static func poser(zone: Zone, y: int, x0: int, x1: int) -> Pont:
	var p := Pont.new()
	p.rangee = y
	p.debut = x0
	p.fin = x1
	p.y_sort_enabled = true      # Ses morceaux sont triés avec les personnages de la zone.
	zone.add_child(p)
	return p


func _ready() -> void:
	var image: Texture2D = load(IMAGE)
	var haut := float((rangee - 1) * 32 + DESCENTE)           # Où commence le dessin (en pixels).
	for x in range(debut, fin + 1):
		var colonne := 17                                     # Le milieu...
		if x == debut:
			colonne = 16                                      # ... sauf le bout gauche
		elif x == fin:
			colonne = 18                                      # ... et le bout droit.
		var arriere := _morceau(image, Rect2(colonne * 32, 16 * 32, 32, COUPURE), Vector2(x * 32, haut))
		arriere.z_index = -8                                  # Sous les personnages, au-dessus de l'eau.
		var avant := _morceau(image, Rect2(colonne * 32, 16 * 32 + COUPURE, 32, 96 - COUPURE), Vector2(x * 32, haut + COUPURE))
		avants.append(avant)                                  # Trié : plus bas que les pieds du héros sur le tablier = devant lui.


func _morceau(image: Texture2D, region: Rect2, ou: Vector2) -> Sprite2D:
	var m := Sprite2D.new()
	m.texture = image
	m.region_enabled = true
	m.region_rect = region
	m.centered = false
	m.position = ou
	add_child(m)
	return m


# Les cases où l'on marche (le tablier).
func cases_tablier() -> Array[Vector2i]:
	var liste: Array[Vector2i] = []
	for x in range(debut, fin + 1):
		liste.append(Vector2i(x, rangee))
	return liste
