# test_ennemis_carte.gd : le caractère des monstres sur la carte (ticket #31) : meute, guetteur, fuite, nuit, herbes, renforts.

extends TestBase


# Un monstre dans la zone, à cette case, qui regarde par là.
func _monstre(z: Zone, id: String, c: Vector2i, regard := Vector2i.RIGHT, nombre := 1) -> MonstreCarte:
	var m := MonstreCarte.new()
	for i in nombre:
		m.groupe = [id] if i == 0 else m.groupe + [id]
	m.regard = regard
	m.position = Vector2(c) * Personnage.TAILLE_CASE
	z.add_child(m)
	m.auto = false                                                # (Pas de vrai combat pendant les tests.)
	return m


# Un héros (simple personnage) que les monstres reconnaissent.
func _heros(z: Zone, c: Vector2i) -> Personnage:
	var h := ajouter(z, Personnage.new(), c)
	h.add_to_group("heros")
	return h


# Fait vivre les monstres n images.
func _vivre(monstres: Array, n: int) -> void:
	for i in n:
		for m in monstres:
			m._process(1.0 / 60.0)


func _debut() -> void:
	Progression.reinitialiser()                                   # Niveau 1, aucun monstre battu.
	Horloge.regler(12.0)


# Loups : l'un voit le héros, l'autre (qui lui tourne le dos) arrive aussi. Deux gelées, elles, restent chacune chez soi.
func test_meute() -> void:
	_debut()
	for cas in [["loup", "poursuivre"], ["slime", "errer"]]:
		var z := creer_zone()
		var m1 := _monstre(z, cas[0], Vector2i(5, 5))
		var m2 := _monstre(z, cas[0], Vector2i(3, 8), Vector2i.LEFT)
		var h := _heros(z, Vector2i(9, 5))
		m1._regarder_le_heros(h)
		egal(m1.etat, "poursuivre", "%s : il voit le héros, il attaque" % cas[0])
		egal(m2.etat, cas[1], "%s : et son voisin ?" % cas[0])
		z.free()


# En meute, le 2e loup vise le dos du héros.
func test_meute_entoure() -> void:
	_debut()
	var z := creer_zone()
	var m1 := _monstre(z, "loup", Vector2i(5, 5))
	var m2 := _monstre(z, "loup", Vector2i(5, 8))
	var h := _heros(z, Vector2i(10, 5))
	h.regard = Vector2i.LEFT
	m1.alerter()
	egal(m1._but_de_poursuite(h), h.case, "Le 1er va droit sur le héros")
	egal(m2._but_de_poursuite(h), Vector2i(11, 5), "Le 2e vient dans son dos")


# Un gobelin seul court prévenir les siens, puis tous attaquent. Sans allié, il attaque.
func test_guetteur() -> void:
	_debut()
	var z := creer_zone()
	var seul := _monstre(z, "gobelin", Vector2i(8, 5))
	var autres := _monstre(z, "gobelin", Vector2i(2, 5), Vector2i.LEFT, 2)
	autres.set_process(false)
	var h := _heros(z, Vector2i(12, 5))
	seul._regarder_le_heros(h)
	egal(seul.etat, "prevenir", "Seul, il doit aller prévenir les siens")
	egal(autres.etat, "errer", "Les autres ne savent encore rien")
	for i in 400:                                                 # Il court ; on s'arrête dès que les autres sont prévenus.
		if autres.etat == "errer":
			_vivre([seul], 1)
	egal(autres.etat, "poursuivre", "Prévenus : ils attaquent")
	egal(seul.etat, "poursuivre", "Lui aussi")
	z.free()
	z = creer_zone()
	seul = _monstre(z, "gobelin", Vector2i(8, 5))
	seul._regarder_le_heros(_heros(z, Vector2i(12, 5)))
	egal(seul.etat, "poursuivre", "Sans personne à prévenir : il attaque")


# Le guetteur battu avant d'arriver : les autres ne savent rien. Frappé de dos : avantage.
func test_guetteur_rattrape() -> void:
	_debut()
	egal(MonstreCarte.type_de_contact("heros", Vector2i(5, 5), Vector2i.LEFT, true, Vector2i(6, 5), Vector2i.LEFT), "avantage", "Rattrapé par derrière")


# Battu dans un combat à plusieurs, puis le héros fuit : il a disparu ; l'autre, blessé, reste là.
func test_battu_avant_la_fuite() -> void:
	_debut()
	var z := creer_zone(30, 15)
	var battu := _monstre(z, "loup", Vector2i(12, 7))
	var blesse := _monstre(z, "loup", Vector2i(14, 7))
	battu.apres_combat("fuite", [0])
	blesse.apres_combat("fuite", [3])
	verifier(not battu.visible and Progression.monstres_vaincus.has(battu.cle), "Un monstre sans vie reste debout après la fuite")
	verifier(blesse.visible and blesse.pv == 3, "Le monstre blessé doit rester, avec ses 3 PV")
	egal(blesse.etat, "etourdi", "Le monstre blessé est étourdi")


# Héros bien plus fort : le faible s'enfuit et s'éloigne ; un boss, jamais.
func test_fuite_des_faibles() -> void:
	_debut()
	var z := creer_zone(30, 15)
	var m := _monstre(z, "slime", Vector2i(12, 7))
	var h := _heros(z, Vector2i(15, 7))
	Progression.niveau = 3
	m._reagir()
	egal(m.etat, "poursuivre", "2 niveaux d'écart : il attaque encore")
	m.etat = "errer"
	Progression.niveau = 4
	m._reagir()
	egal(m.etat, "fuir", "3 niveaux d'écart : il s'enfuit")
	var avant := Vector2(m.case - h.case).length()
	_vivre([m], 120)
	verifier(Vector2(m.case - h.case).length() > avant, "Il doit s'éloigner du héros")
	var gorn := _monstre(z, "gorn", Vector2i(3, 3))
	Progression.niveau = 20
	gorn._reagir()
	egal(gorn.etat, "poursuivre", "Un boss ne s'enfuit jamais")
	Progression.reinitialiser()


# Le chef ne sort que la nuit, et s'en va au lever du jour.
func test_nocturne() -> void:
	_debut()
	var z := creer_zone()
	var chef := _monstre(z, "chef_gobelin", Vector2i(6, 6))
	egal(chef.etat, "vaincu", "En plein jour, il n'est pas là")
	verifier(not chef.visible and z.est_libre(Vector2i(6, 6)), "Caché, sa case est libre")
	Horloge.regler(23.0)
	_vivre([chef], 1)
	verifier(chef.visible and chef.etat == "errer", "La nuit, il sort")
	Horloge.regler(9.0)
	chef._attente = 100.0
	_vivre([chef], 30)
	verifier(not chef.visible, "Au matin, il s'en va")
	Horloge.regler(8.0)


# Dans les hautes herbes, le héros n'est vu que de tout près, et un poursuivant le perd.
func test_se_cacher_dans_les_herbes() -> void:
	_debut()
	var z := creer_zone()
	var m := _monstre(z, "slime", Vector2i(5, 5))
	var h := _heros(z, Vector2i(9, 5))
	verifier(m.voit_le_heros(h), "À découvert, il le voit")
	m.alerter()
	HautesHerbes.poser(z, [Vector2i(9, 5), Vector2i(6, 5)], 0)
	verifier(not m.voit_le_heros(h), "Caché dans les herbes, il ne le voit plus")
	m._regarder_le_heros(h)
	egal(m.etat, "retour", "Un poursuivant perd le héros caché")
	h.case = Vector2i(6, 5)
	verifier(m.voit_le_heros(h), "Juste à côté, il le voit quand même")


# Les alliés qui poursuivent tout près rejoignent le combat, sans dépasser 3 ennemis.
func test_renforts() -> void:
	_debut()
	var z := creer_zone()
	var m := _monstre(z, "loup", Vector2i(5, 5))
	var pres := _monstre(z, "loup", Vector2i(6, 6))
	var loin := _monstre(z, "loup", Vector2i(12, 5))
	egal(m.renforts(), [], "Un loup qui n'a rien vu ne vient pas")
	for x in [m, pres, loin]:
		x.etat = "poursuivre"
	egal(m.renforts(), [pres], "Seulement celui qui est tout près")
	_monstre(z, "loup", Vector2i(4, 5), Vector2i.RIGHT, 2).etat = "poursuivre"
	verifier(m.renforts().size() == 1, "Jamais plus de 3 ennemis en tout")
