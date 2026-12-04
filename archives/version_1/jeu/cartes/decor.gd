# decor.gd : un objet posé sur la carte (puits, étal, lampadaire, panneau, enseigne, porte...).
# Il peut :
#   - afficher un morceau d'image (une "région" d'une planche de graphismes),
#   - bloquer certaines cases (on ne peut pas marcher dessus),
#   - afficher un texte quand le héros l'examine (touche "interagir").
#
# Repère : la position du décor est le coin BAS-GAUCHE de son image.
# La case juste au-dessus de ce coin s'appelle la "case d'ancrage" ; les cases bloquées
# sont données par rapport à elle : (0, 0) = la case d'ancrage, (1, 0) = celle de droite, (0, -1) = celle du dessus.

class_name Decor  # Nom du script, utilisable partout sous le nom "Decor".
extends Node2D    # Node2D = un élément du monde 2D.

@export var image: Texture2D                       # La planche de graphismes (peut rester vide : porte invisible...).
@export var region := Rect2()                      # Le morceau de la planche à afficher (x, y, largeur, hauteur en pixels).
@export var cases_bloquees: Array[Vector2i] = []   # Les cases bloquées, par rapport à la case d'ancrage.
@export var titre := ""                            # Le nom affiché dans la boîte de dialogue (ex : "Panneau").
@export_multiline var texte := ""                  # Le texte affiché quand on l'examine. "|" = ligne suivante. Vide = pas d'interaction.


# Appelée quand le décor entre dans le jeu : on l'étiquette "decors" pour que la carte le retrouve.
func _enter_tree() -> void:
	add_to_group("decors")


# Appelée une fois au démarrage : on crée l'image à partir des réglages.
func _ready() -> void:
	if image == null:                    # Pas d'image (ex : une porte qui existe déjà dans le décor) :
		return                           # rien à dessiner.
	var dessin := Sprite2D.new()         # On crée une image.
	dessin.texture = image               # La planche de graphismes.
	dessin.region_enabled = true         # On n'en affiche qu'un morceau...
	dessin.region_rect = region          # ... celui-ci.
	dessin.centered = false              # On place l'image par son coin, pas par son centre,
	dessin.offset = Vector2(0, -region.size.y)  # et on la remonte : le coin bas-gauche tombe sur la position du décor.
	add_child(dessin)                    # On l'ajoute au décor (elle devient visible).


# La case d'ancrage : celle qui se trouve juste au-dessus du coin bas-gauche.
func case_ancrage() -> Vector2i:
	return Vector2i(floori(position.x / Carte.TAILLE_CASE), floori(position.y / Carte.TAILLE_CASE) - 1)


# La liste des cases bloquées, en coordonnées de la carte.
func cases_occupees() -> Array[Vector2i]:
	var resultat: Array[Vector2i] = []
	for decalage in cases_bloquees:                # Pour chaque case bloquée (donnée par rapport à l'ancrage),
		resultat.append(case_ancrage() + decalage) # on calcule sa vraie position sur la carte.
	return resultat


# Où afficher la touche "E" : au-dessus du centre de la case qu'on examine (la première case bloquée).
func point_indicateur() -> Vector2:
	var cases := cases_occupees()
	var reference: Vector2i = cases[0] if not cases.is_empty() else case_ancrage()
	return Vector2(reference * Carte.TAILLE_CASE) + Vector2(Carte.TAILLE_CASE / 2.0, -6)


# Vrai si on peut examiner cet objet (il a un texte).
func est_interactif() -> bool:
	return texte != ""


# Appelée par le héros quand il examine l'objet : on affiche son texte.
func interagir(_heros: Node) -> void:
	Dialogue.afficher(titre, Array(texte.split("|")))  # "|" sépare les lignes affichées l'une après l'autre.
