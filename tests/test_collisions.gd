# test_collisions.gd : on ne traverse ni les murs, ni les bords, ni les autres personnages,
# et la carte sait toujours exactement qui est où.

extends TestBase


func test_obstacle_bloque() -> void:
	var zone := creer_zone(10, 10, [Vector2i(6, 5)])
	var p := ajouter(zone, Pnj.new(), Vector2i(5, 5)) as Pnj
	verifier(not p.tenter_pas(Vector2i.RIGHT), "Il traverse un obstacle")
	egal(p.regard, Vector2i.RIGHT, "Il ne se tourne pas vers l'obstacle")
	egal(p.case, Vector2i(5, 5), "Il a bougé malgré l'obstacle")


func test_bords_de_la_carte() -> void:
	var zone := creer_zone(10, 10)
	var p := ajouter(zone, Pnj.new(), Vector2i(0, 0)) as Pnj
	verifier(not p.tenter_pas(Vector2i.LEFT), "Il sort de la carte par la gauche")
	verifier(not p.tenter_pas(Vector2i.UP), "Il sort de la carte par le haut")
	var q := ajouter(zone, Pnj.new(), Vector2i(9, 9)) as Pnj
	verifier(not q.tenter_pas(Vector2i.RIGHT), "Il sort de la carte par la droite")
	verifier(not q.tenter_pas(Vector2i.DOWN), "Il sort de la carte par le bas")


func test_personnage_bloque_personnage() -> void:
	var zone := creer_zone()
	var a := ajouter(zone, Pnj.new(), Vector2i(5, 5)) as Pnj
	ajouter(zone, Pnj.new(), Vector2i(6, 5))
	verifier(not a.tenter_pas(Vector2i.RIGHT), "Deux personnages sur la même case")


# Deux personnages qui veulent entrer dans la MÊME case au même moment : un seul y arrive.
func test_deux_personnages_meme_case_meme_moment() -> void:
	var zone := creer_zone()
	var a := ajouter(zone, Pnj.new(), Vector2i(4, 5)) as Pnj
	var b := ajouter(zone, Pnj.new(), Vector2i(6, 5)) as Pnj
	var ok_a := a.tenter_pas(Vector2i.RIGHT)
	var ok_b := b.tenter_pas(Vector2i.LEFT)
	verifier(ok_a != ok_b, "Les deux sont entrés dans la même case (ou aucun)")


# Un personnage qui marche bloque SA case de départ ET sa case d'arrivée jusqu'à la fin du pas.
func test_pas_reserve_les_deux_cases() -> void:
	var zone := creer_zone()
	var a := ajouter(zone, Pnj.new(), Vector2i(5, 5)) as Pnj
	a.attente = 999.0
	a.tenter_pas(Vector2i.RIGHT)
	verifier(not zone.est_libre(Vector2i(5, 5)), "Case de départ libérée trop tôt")
	verifier(not zone.est_libre(Vector2i(6, 5)), "Case d'arrivée pas réservée")
	while a.en_mouvement:
		a._process(1.0 / 60.0)
	verifier(zone.est_libre(Vector2i(5, 5)), "Case de départ pas libérée à la fin du pas")


# 40 villageois marchent au hasard pendant 2 minutes de jeu : à la fin, la carte doit savoir
# exactement qui est où (aucune case « fantôme » occupée, personne sur un obstacle, pas de doublon).
func test_longue_promenade_coherente() -> void:
	var obstacles := []
	for i in 60:
		obstacles.append(Vector2i((i * 7) % 30, (i * 11) % 20))
	var zone := creer_zone(30, 20, obstacles)
	var pnjs: Array[Pnj] = []
	var i := 0
	for x in range(1, 30, 3):
		for y in range(1, 20, 5):
			if zone.est_libre(Vector2i(x, y)) and pnjs.size() < 40:
				pnjs.append(ajouter(zone, Pnj.new(), Vector2i(x, y)) as Pnj)
	seed(12345)
	for image in 60 * 120:
		for p in pnjs:
			p._process(1.0 / 60.0)
	var attendu := {}
	for p in pnjs:
		verifier(zone.obstacles.get_cell_source_id(p.case) == -1, "%s est sur un obstacle" % p.name)
		verifier(not attendu.has(p.case), "Deux personnages sur la case %s" % str(p.case))
		attendu[p.case] = p
		if p.en_mouvement:
			attendu[p.case_visee] = p
	for c in zone.occupants:
		verifier(attendu.has(c) and attendu[c] == zone.occupants[c], "Case fantôme occupée : %s" % str(c))
	for c in attendu:
		verifier(zone.occupants.get(c) == attendu[c], "Case %s pas marquée occupée" % str(c))
	# (seulement ceux qui sont arrêtés : pendant un pas, le dessin est entre deux cases)
	var decales := pnjs.filter(func(p): return not p.en_mouvement and p.position != Personnage.centre(p.case)).size()
	egal(decales, 0, "Personnages arrêtés hors du centre de leur case")
