# pont.gd : un pont de bois à rambardes, horizontal, qui enjambe un cours d'eau sur une rangée de cases.
# Dessin LPC (base_out_atlas) : bout gauche (colonne 16), milieu (17) répété, bout droit (18).
# Le dessin est coupé en DEUX, sinon le héros a l'air de marcher SUR les rambardes (bug vu en jeu) :
#   - l'arrière (rambarde du fond + planches) : sous les personnages ;
#   - l'avant (rambarde de devant) : trié avec les personnages, il passe DEVANT celui qui traverse.
# La coupure suit PIXEL PAR PIXEL le haut de la rambarde de devant, qui descend en courbe aux deux bouts
# (2e bug vu en jeu : une coupure droite laissait l'arc des bouts « derrière », le héros passait au travers).

class_name Pont
extends Node2D

const IMAGE := "res://assets/graphismes/lpc/decors/Atlas/base_out_atlas.png"
const DESCENTE := 22       # Décalage vers le bas : les pieds du héros (bas de sa case) tombent sur les planches du tablier.

var rangee := 0            # La (première) rangée du tablier (où l'on marche).
var largeur := 1           # Le nombre de rangées du tablier (2 = pont large, aligné sur un chemin de 2 cases).
var debut := 0             # Première et dernière colonne du pont (sur la terre ferme de chaque côté).
var fin := 0
var avants: Array[Sprite2D] = []   # Les morceaux de rambarde de devant (pour les tests).


# RÈGLE : le chemin doit arriver TOUT DROIT sur la rangée du tablier, des deux côtés (vérifié par les tests).

# Pose un pont dans une zone, de la colonne x0 à x1, sur la rangée y.
static func poser(zone: Zone, y: int, x0: int, x1: int, nb_rangees := 1) -> Pont:
	var p := Pont.new()
	p.rangee = y
	p.largeur = nb_rangees
	p.debut = x0
	p.fin = x1
	p.y_sort_enabled = true      # Ses morceaux sont triés avec les personnages de la zone.
	zone.add_child(p)
	for c in p.cases_rambardes():
		zone.occuper(c, p)       # Les rambardes sont SOLIDES : on ne marche pas sur la bande de terre qu'elles couvrent.
	return p


# Les cases couvertes par les rambardes (juste au-dessus et juste au-dessous du tablier) : on n'y marche pas.
# (3e bug vu en jeu : ces cases restaient marchables, le héros longeait le pont À TRAVERS les rambardes.)
func cases_rambardes() -> Array[Vector2i]:
	var liste: Array[Vector2i] = []
	for x in range(debut, fin + 1):
		liste.append(Vector2i(x, rangee - 1))
		liste.append(Vector2i(x, rangee + largeur))
	return liste



static var _textures := {}   # largeur -> [arrière, avant] : fabriquées une seule fois par largeur de pont.
const PLANCHES := Rect2i(0, 35, 96, 4)   # Une bande de planches SANS barreaux (lignes 35 à 38), répétée pour un pont large.


# Où commence la rambarde de devant (ligne du dessin), pour la colonne x (0 à 95) des 3 tuiles du pont.
# Mesuré sur l'image : ligne 41 au milieu, puis la main courante descend vers les bouts.
static func haut_rambarde_avant(x: int) -> int:
	var d := mini(x, 95 - x)                                  # Distance au bout le plus proche.
	if d >= 24: return 41
	if d >= 18: return 42
	if d >= 11: return 43
	if d >= 4: return 45
	return 46


# Coupe le dessin du pont (3 tuiles x 3) en deux images : arrière et avant.
# Pont large : on ÉTIRE le tablier en répétant sa bande de planches (32 px de plus par rangée en plus).
static func _decouper(nb_rangees := 1) -> Array:
	if not _textures.has(nb_rangees):
		var tout: Image = (load(IMAGE) as Texture2D).get_image()
		var dessin := tout.get_region(Rect2i(16 * 32, 16 * 32, 96, 96))   # Les 3 tuiles du pont.
		dessin.convert(Image.FORMAT_RGBA8)
		var ajout := 32 * (nb_rangees - 1)                       # Pixels de tablier en plus.
		var pont := Image.create(96, 96 + ajout, false, Image.FORMAT_RGBA8)
		pont.blit_rect(dessin, Rect2i(0, 0, 96, 41), Vector2i(0, 0))                 # Le haut (rambarde du fond + planches)...
		for i in ajout / PLANCHES.size.y:
			pont.blit_rect(dessin, PLANCHES, Vector2i(0, 41 + i * PLANCHES.size.y))  # ... des planches en plus...
		pont.blit_rect(dessin, Rect2i(0, 41, 96, 55), Vector2i(0, 41 + ajout))      # ... puis la rambarde de devant et l'arche.
		var arriere := pont.duplicate() as Image
		var avant := pont.duplicate() as Image
		for x in 96:
			var h := haut_rambarde_avant(x) + ajout                # (la rambarde de devant est descendue d'autant)
			for y in pont.get_height():
				if y < h:
					avant.set_pixel(x, y, Color(0, 0, 0, 0))      # Au-dessus de la courbe : pas dans l'avant.
				else:
					arriere.set_pixel(x, y, Color(0, 0, 0, 0))    # En dessous : pas dans l'arrière.
		_textures[nb_rangees] = [ImageTexture.create_from_image(arriere), ImageTexture.create_from_image(avant)]
	return _textures[nb_rangees]


func _ready() -> void:
	var images := _decouper(largeur)
	var hauteur := 96 + 32 * (largeur - 1)                    # Hauteur du dessin (plus grande pour un pont large).
	var haut := float((rangee - 1) * 32 + DESCENTE)           # Où commence le dessin (en pixels).
	for x in range(debut, fin + 1):
		var colonne := 1                                      # Le milieu...
		if x == debut:
			colonne = 0                                       # ... sauf le bout gauche
		elif x == fin:
			colonne = 2                                       # ... et le bout droit.
		var arriere := _morceau(images[0], Rect2(colonne * 32, 0, 32, hauteur), Vector2(x * 32, haut))
		arriere.z_index = -8                                  # Sous les personnages, au-dessus de l'eau.
		# L'avant : placé (pour le tri) au bas de la case du tablier + 6 px, donc toujours DEVANT le héros
		# qui marche sur le tablier ; le dessin, lui, reste à sa place (offset).
		var avant := _morceau(images[1], Rect2(colonne * 32, 0, 32, hauteur), Vector2(x * 32, (rangee + largeur) * 32 + 6))
		avant.offset = Vector2(0, haut - avant.position.y)
		avants.append(avant)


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
		for y in range(rangee, rangee + largeur):
			liste.append(Vector2i(x, y))
	return liste
