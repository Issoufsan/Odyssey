# decouvertes.gd : les LIEUX DÉCOUVERTS par le héros, pour la carte du monde (touche M).
# Un lieu est découvert dès qu'on y met les pieds. Rentrer dans une maison ne change pas de lieu (on reste dans son village).
# BLOC COMMUN : ajouter un lieu au monde = ajouter une ligne à LIEUX ; la carte, la sauvegarde et les tests suivent.

class_name Decouvertes   # Utilisable partout sous le nom « Decouvertes ».
extends RefCounted       # De simples données.

# Chaque lieu : son nom, sa place sur la carte (en part de la largeur et de la hauteur, de 0 à 1), ses voisins (routes), son icône, sa scène et sa case d'attente.
const LIEUX := {
	"valcreux": {"nom": "Valcreux", "ou": "à Valcreux", "place": Vector2(0.5, 0.45), "routes": ["lisiere", "champs", "vieille_route"], "icone": "village", "scene": "res://jeu/cartes/valcreux/valcreux.tscn", "attente": Vector2i(31, 23)},
	"lisiere": {"nom": "La Lisière", "ou": "à la Lisière", "place": Vector2(0.5, 0.15), "routes": ["valcreux"], "icone": "foret", "scene": "res://jeu/cartes/valcreux/lisiere.tscn", "attente": Vector2i(29, 15)},
	"champs": {"nom": "Champs et moulin", "ou": "près du moulin", "place": Vector2(0.5, 0.78), "routes": ["valcreux"], "icone": "champs", "scene": "res://jeu/cartes/valcreux/champs.tscn", "attente": Vector2i(20, 11)},
	"vieille_route": {"nom": "La Vieille Route", "ou": "sur la Vieille Route", "place": Vector2(0.88, 0.42), "routes": ["valcreux"], "icone": "foret", "scene": "", "attente": Vector2i.ZERO},   # Pas encore dans le jeu : seulement les pointillés vers l'est.
}
const DEPART := "valcreux"                 # Le village du début : toujours connu.

static var connus := {DEPART: true}        # Les lieux découverts (identifiant → vrai).
static var ici := DEPART                   # Le lieu où se trouve le héros.


# Début d'une partie : seulement le village du début.
static func reinitialiser() -> void:
	connus = {DEPART: true}
	ici = DEPART


# Le héros arrive dans cette carte (appelé par le monde). Une carte inconnue (maison, bac à sable) ne change rien.
static func arriver(chemin_scene: String) -> void:
	var id := chemin_scene.get_file().get_basename()             # « .../valcreux.tscn » → « valcreux ».
	if LIEUX.has(id) and not chemin_scene.contains("/essai/"):
		connus[id] = true
		ici = id


static func est_connu(id: String) -> bool:
	return connus.has(id)


# ------------------------------------------------------------------ SAUVEGARDE (voir SYSTEMES_EXPOSES dans sauvegarde.gd)

static func vers_donnees() -> Dictionary:
	return {"connus": connus.keys(), "ici": ici}


static func depuis_donnees(d: Dictionary) -> void:
	reinitialiser()
	for id in d.get("connus", []):
		if LIEUX.has(id):                                        # (un lieu retiré du jeu est oublié)
			connus[id] = true
	ici = str(d.get("ici", DEPART)) if LIEUX.has(d.get("ici", DEPART)) else DEPART
