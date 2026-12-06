# test_trajets_pnj.gd : les décors ne doivent JAMAIS couper un trajet (demande du 2026-12-06 : « rendre les cartes
# plus vivantes SANS bloquer les PNJ »). Sur Valcreux, les Champs et la Lisière, on vérifie à pied, depuis l'arrivée :
#   - chaque porte de maison et chaque sortie est atteignable ;
#   - chaque lieu de chaque emploi du temps est atteignable (« aller » : la case elle-même ; « flaner » : assez de
#     cases libres autour ; « entrer » / « dormir » : la porte de la maison).
# Et on vérifie le test lui-même : si l'on bloque exprès un chemin, il doit le voir.

extends TestBase

const VALCREUX := "res://jeu/cartes/valcreux/valcreux.tscn"   # Le village.
const CHAMPS := "res://jeu/cartes/valcreux/champs.tscn"       # Les champs et le moulin.
const LISIERE := "res://jeu/cartes/valcreux/lisiere.tscn"     # La lisière.
const DEPART_VALCREUX := Vector2i(6, 16)                      # Devant chez Aldren (le début du jeu).
const CASES_FLANERIE_MIN := 5                                 # Pour flâner, il faut au moins 5 cases libres autour du lieu.


# Charge une carte (les PNJ sont figés : on ne regarde que les murs et les objets).
func _carte(chemin: String) -> Zone:
	var z: Zone = load(chemin).instantiate()                  # La carte...
	lanceur.add_child(z)                                      # ... construite.
	for p in z.get_children().filter(func(n): return n is Personnage):
		p.set_process(false)                                  # Les gens ne bougent pas pendant le test.
	return z                                                  # Renvoyée.


# Vrai si on peut passer sur cette case : libre, ou occupée par quelqu'un qui bouge (personne, animal).
func _passable(z: Zone, c: Vector2i) -> bool:
	if z.est_libre(c):                                        # Libre : oui.
		return true
	if z.obstacles and z.obstacles.get_cell_source_id(c) != -1:   # Un obstacle du sol : non.
		return false
	var qui = z.occupants.get(c)                              # Qui est là ?
	return qui is Personnage or qui is Animal                 # Quelqu'un qui finira par bouger : oui.


# Toutes les cases atteignables à pied depuis une case (parcours « en largeur »).
func _atteignables(z: Zone, depart: Vector2i) -> Dictionary:
	var vues := {depart: true}                                # Les cases déjà vues.
	var file := [depart]                                      # Les cases à explorer.
	while not file.is_empty():                                # Tant qu'il en reste...
		var c: Vector2i = file.pop_front()                    # ... la plus ancienne,
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var n: Vector2i = c + d                           # ... chacune de ses voisines :
			if not vues.has(n) and _passable(z, n):           #   pas encore vue, et on y passe :
				vues[n] = true                                #   notée,
				file.append(n)                                #   et à explorer.
	return vues                                               # Le résultat.


# La liste de TOUS les problèmes de trajet d'une carte (vide = tout va bien).
func problemes(z: Zone, depart: Vector2i) -> Array:
	var liste := []                                           # Les problèmes trouvés.
	var ok := _atteignables(z, depart)                        # Les cases où l'on peut aller.
	for m in z.get_children().filter(func(n): return n is Maison):   # Chaque porte.
		if not ok.has(m.case_porte()):
			liste.append("porte %s (%s) inaccessible" % [m.case_porte(), m.name])
	for s in z.get_children().filter(func(n): return n is Sortie):   # Chaque sortie : au moins une case.
		var une := false
		for x in range(s.cases.position.x, s.cases.end.x):
			for y in range(s.cases.position.y, s.cases.end.y):
				une = une or ok.has(Vector2i(x, y))
		if not une:
			liste.append("sortie %s inaccessible" % s.name)
	for p in z.get_children().filter(func(n): return n is Pnj and not n.horaire.is_empty()):   # Chaque villageois...
		for etape in p.horaire:                               # ... chaque étape de sa journée :
			var lieu = etape[1]                               #   où il va,
			var action: String = etape[2]                     #   ce qu'il y fait.
			if lieu is String:                                # Une maison : sa porte doit être atteignable.
				var m := z.get_node_or_null(lieu) as Maison
				if m == null:
					liste.append("%s : maison « %s » introuvable" % [p.name, lieu])
				elif not ok.has(m.case_porte()):
					liste.append("%s : porte de %s inaccessible" % [p.name, lieu])
			elif lieu is Vector2i:                            # Une case : elle doit être atteignable.
				if not ok.has(lieu):
					liste.append("%s : lieu %s (%s à %s h) inaccessible" % [p.name, lieu, action, etape[0]])
				elif action == "flaner":                      # Flâner : assez de place autour.
					var place := 0
					for dx in range(-Horaire.RAYON_FLANERIE, Horaire.RAYON_FLANERIE + 1):
						for dy in range(-Horaire.RAYON_FLANERIE, Horaire.RAYON_FLANERIE + 1):
							if ok.has(lieu + Vector2i(dx, dy)):
								place += 1
					if place < CASES_FLANERIE_MIN:
						liste.append("%s : pas assez de place pour flâner en %s (%d cases)" % [p.name, lieu, place])
	return liste                                              # Tous les problèmes.


func test_valcreux_trajets_possibles() -> void:
	var z := _carte(VALCREUX)
	var liste := problemes(z, DEPART_VALCREUX)
	verifier(liste.is_empty(), "Valcreux : " + ", ".join(liste.slice(0, 8)))


func test_champs_trajets_possibles() -> void:
	var z := _carte(CHAMPS)
	var liste := problemes(z, z.ARRIVEE)
	verifier(liste.is_empty(), "Champs : " + ", ".join(liste.slice(0, 8)))


func test_lisiere_trajets_possibles() -> void:
	var z := _carte(LISIERE)
	var liste := problemes(z, z.ARRIVEE)
	verifier(liste.is_empty(), "Lisière : " + ", ".join(liste.slice(0, 8)))


# LE TEST DU TEST : on bloque exprès des chemins, et il doit le voir.
func test_un_chemin_bloque_est_vu() -> void:
	var z := _carte(VALCREUX)
	var bouchon := Node.new()                                 # Un « mur invisible » pour l'essai.
	lanceur.add_child(bouchon)
	# 1. On entoure le lieu de travail de Mira (le marché) : son trajet doit être signalé.
	var marche: Vector2i = HorairesValcreux.MARCHE
	for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		z.occuper(marche + d, bouchon)
	var liste := problemes(z, DEPART_VALCREUX)
	verifier(liste.any(func(t): return t.begins_with("Mira")), "Le marché encerclé n'est pas vu : %s" % [liste])
	for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		z.liberer(marche + d, bouchon)
	# 2. On bouche le pont (le seul passage depuis chez Aldren) : toutes les sorties deviennent inaccessibles.
	for c in z.cases_pont:
		z.occuper(c, bouchon)
	liste = problemes(z, DEPART_VALCREUX)
	verifier(liste.any(func(t): return t.begins_with("sortie")), "Le pont bouché n'est pas vu : %s" % [liste.slice(0, 3)])
	for c in z.cases_pont:
		z.liberer(c, bouchon)
	# 3. Tout est débouché : plus aucun problème.
	verifier(problemes(z, DEPART_VALCREUX).is_empty(), "Après débouchage, il reste des problèmes")


# Les décors « plus vivants » (2026-12-06) sont bien posés : aucun n'a été refusé en silence (case prise, chemin...).
const ATTENDUS := {
	VALCREUX: ["bois_empile", "billot", "outils_mur", "brouette", "corde_a_linge", "charrette_foin", "botte_longue", "jardiniere", "bottes_empilees", "charrette"],
	CHAMPS: ["mangeoire", "charrette_foin", "cochon", "porcelet"],
	LISIERE: ["billot", "bois_empile", "brouette", "jardiniere", "caisse", "lapin"],
}


func test_decors_vivants_poses() -> void:
	for chemin in ATTENDUS:                                   # Chaque carte...
		var z := _carte(chemin)
		var poses := {}                                       # Les types posés (décors et animaux).
		var liste := []                                       # (pour le compte rendu)
		for n in z.get_children():
			if n is Animal:
				poses[n.espece] = true
				liste.append("%s%s" % [n.espece, n.case])
			elif n is Decor and (ATTENDUS[chemin] as Array).has(n.type):
				poses[n.type] = true
				liste.append("%s%s" % [n.type, n.case_ancrage()])
		print("    (%s : %s)" % [chemin.get_file(), ", ".join(liste)])
		for t in ATTENDUS[chemin]:                            # ... chaque objet attendu y est.
			verifier(poses.has(t), "%s : « %s » n'a pas pu être posé" % [chemin.get_file(), t])
		z.free()
