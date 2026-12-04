# test_valcreux.gd : le village de départ. On vérifie qu'on peut tout atteindre à pied,
# que rien n'est posé n'importe où, et que la carte reste rapide.

extends TestBase

const DEPART := Vector2i(6, 16)   # Devant la maison d'Aldren (là où le jeu commence).


func _carte() -> Zone:
	var z: Zone = load("res://jeu/cartes/valcreux/valcreux.tscn").instantiate()
	lanceur.add_child(z)
	return z


# Toutes les cases qu'on peut atteindre en marchant depuis une case (parcours « en largeur »).
func _atteignables(z: Zone, depart: Vector2i) -> Dictionary:
	var vues := {depart: true}
	var file := [depart]
	while not file.is_empty():
		var c: Vector2i = file.pop_front()
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var n: Vector2i = c + d
			if not vues.has(n) and (z.est_libre(n) or z.occupants.get(n) is Personnage):
				vues[n] = true
				file.append(n)
	return vues


func test_depart_libre() -> void:
	var z := _carte()
	verifier(z.est_libre(DEPART), "La case de départ du héros est bloquée")


# Depuis chez Aldren, on atteint : la porte de chaque bâtiment, et les 3 sorties (donc le pont marche).
func test_tout_est_accessible() -> void:
	var z := _carte()
	var ok := _atteignables(z, DEPART)
	var maisons := z.get_children().filter(func(n): return n is Maison)
	verifier(maisons.size() >= 12, "Il manque des maisons (%d)" % maisons.size())
	for m in maisons:
		verifier(ok.has(m.case_porte()), "Porte inaccessible : maison en %s (porte %s)" % [str(m.case_origine()), str(m.case_porte())])
	for s in z.get_children().filter(func(n): return n is Sortie):
		var une := false
		for x in range(s.cases.position.x, s.cases.end.x):
			for y in range(s.cases.position.y, s.cases.end.y):
				une = une or ok.has(Vector2i(x, y))
		verifier(une, "Sortie inaccessible : " + s.name)


# Aucune maison sur l'eau ou sur un chemin, et aucune case d'eau où l'on marche (sauf le pont).
func test_rien_de_mal_place() -> void:
	var z := _carte()
	for m in z.get_children().filter(func(n): return n is Maison):
		for c in m.cases_bloquees():
			verifier(not z.cases_eau.has(c), "Maison dans l'eau en %s" % str(c))
			verifier(z.cases_chemin.get(c, 0) != 15, "Maison en plein sur un chemin en %s" % str(c))
	for c in z.cases_eau:
		verifier(not z.est_libre(c) or z.cases_pont.has(c), "On peut marcher sur l'eau en %s" % str(c))
	verifier(not z.cases_pont.is_empty(), "Pas de pont")


# Village vivant : beaucoup de détails, des lumières pour la nuit.
func test_village_detaille() -> void:
	var z := _carte()
	var decors := z.get_children().filter(func(n): return n is Decor)
	verifier(decors.size() >= 300, "Pas assez de détails (%d décors)" % decors.size())
	var lumieres := arbre().get_nodes_in_group("eclairage_nuit").size()
	verifier(lumieres >= 20, "Pas assez de lumières pour la nuit (%d)" % lumieres)


# La carte se charge vite et une image coûte peu.
func test_rapide() -> void:
	var depart := Time.get_ticks_msec()
	var z := _carte()
	var chargement := Time.get_ticks_msec() - depart
	verifier(chargement < 3000, "Valcreux met %d ms à se construire" % chargement)
	print("    (Valcreux : construite en %d ms)" % chargement)
