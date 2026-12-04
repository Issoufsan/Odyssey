# test_lumiere.gd : les lumières de nuit (lanternes, halo du héros) et le nom du lieu.

extends TestBase


func test_lumiere_s_allume_en_douceur() -> void:
	var l := Lumiere.new()
	lanceur.add_child(l)
	l.allumer(false)
	for i in 200:
		l._process(0.05)
	verifier(not l.enabled, "Éteinte le jour, mais encore active")
	l.allumer(true)
	l._process(0.1)
	verifier(l.energy > 0.0 and l.energy < l.puissance * 0.5, "Ne s'allume pas en douceur (%.2f)" % l.energy)
	for i in 100:
		l._process(0.05)
	verifier(absf(l.energy - l.puissance) < 0.01, "Pas pleinement allumée après 5 secondes")


func test_lumiere_toujours_allumee() -> void:
	var l := Lumiere.new()
	l.nuit_seulement = false            # Ex : la forge, un feu de camp, une torche dans un donjon.
	lanceur.add_child(l)
	l.allumer(false)
	verifier(l.est_allumee(), "Une lumière permanente s'éteint le jour")


func test_flamme_vacille() -> void:
	var l := Lumiere.new()
	l.scintille = true
	l.nuit_seulement = false
	lanceur.add_child(l)
	var valeurs := {}
	for i in 30:
		l._process(0.03)
		valeurs[snappedf(l.energy, 0.001)] = true
	verifier(valeurs.size() > 5, "La flamme ne vacille pas")


func test_halo_du_heros() -> void:
	var zone := creer_zone()
	var h := ajouter(zone, Heros.new(), Vector2i(3, 3), "res://assets/graphismes/lpc/personnages/hero1/standard") as Heros
	verifier(h.halo != null and h.halo.is_in_group("eclairage_nuit"), "Le héros n'a pas de halo de nuit")
	h.halo.allumer(true)
	verifier(h.halo.est_allumee(), "Le halo ne s'allume pas")


func test_nom_du_lieu() -> void:
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer("res://jeu/essai/essai_prairie.tscn", Vector2i(10, 8), Vector2i.DOWN, "res://assets/graphismes/lpc/personnages/hero1/standard")
	egal(monde.nom_du_lieu.text, "Prairie d'essai", "Le nom du lieu ne s'affiche pas en arrivant")
	monde.nom_du_lieu.text = ""
	monde._annoncer_lieu("Prairie d'essai")
	egal(monde.nom_du_lieu.text, "", "Le nom est répété alors qu'on est déjà dans ce lieu")
