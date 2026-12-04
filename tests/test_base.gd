# test_base.gd : la base de tous les fichiers de test.
# Chaque fichier "test_xxx.gd" hérite de ce script et écrit des fonctions qui commencent par "test_".
# Dans une fonction de test, on vérifie des choses avec verifier() et egal() :
# si une vérification échoue, le test est marqué ÉCHEC avec un message clair.

class_name TestBase
extends RefCounted

var lanceur: Node            # Le lanceur de tests (donne accès à l'arbre du jeu).
var echecs: Array[String] = []   # Les problèmes trouvés dans le test en cours.


# Vérifie qu'une condition est vraie.
func verifier(condition: bool, message: String) -> void:
	if not condition:
		echecs.append(message)


# Vérifie que deux valeurs sont égales.
func egal(obtenu, attendu, message: String) -> void:
	if obtenu != attendu:
		echecs.append("%s (obtenu : %s, attendu : %s)" % [message, str(obtenu), str(attendu)])


# L'arbre du jeu (pour ajouter des nœuds pendant un test).
func arbre() -> SceneTree:
	return lanceur.get_tree()


# Crée une petite carte de test (herbe partout, obstacles aux cases données) et l'ajoute au jeu.
func creer_zone(largeur := 20, hauteur := 15, cases_obstacles: Array = []) -> Zone:
	var zone := Zone.new()
	var sol := TileMapLayer.new()
	sol.name = "Sol"
	sol.tile_set = load("res://jeu/monde/tuiles_exterieur.tres")
	var obstacles := TileMapLayer.new()
	obstacles.name = "Obstacles"
	obstacles.tile_set = sol.tile_set
	for x in largeur:
		for y in hauteur:
			sol.set_cell(Vector2i(x, y), 0, Vector2i(21, 11))
	for c in cases_obstacles:
		obstacles.set_cell(c, 0, Vector2i(16, 2))
	zone.add_child(sol)
	zone.add_child(obstacles)
	lanceur.add_child(zone)
	return zone


# Ajoute un personnage (sans traitement automatique : le test fait avancer le temps lui-même).
func ajouter(zone: Zone, perso: Personnage, c: Vector2i, dossier := "res://assets/graphismes/lpc/personnages/pnj/mira/standard") -> Personnage:
	perso.dossier_apparence = dossier
	perso.position = Vector2(c * Personnage.TAILLE_CASE)
	zone.add_child(perso)
	perso.set_process(false)          # C'est le test qui appelle _process, avec la durée d'image voulue.
	perso.apparence.set_process(false)
	return perso
