# test_horaires.gd : les villageois avec un emploi du temps (horaire.gd + pnj.gd).
# On vérifie : la bonne étape selon l'heure, le chemin qui contourne les obstacles, le PNJ qui arrive
# au bon lieu à la bonne heure, qui rentre chez lui le soir, qui est absent (et dort) la nuit,
# qui ressort le matin, et qu'un PNJ SANS horaire se comporte comme avant.

extends TestBase

const ETAL_ODILE := Vector2i(14, 10)        # L'étal d'Odile sur la place.
const CHAMP_BRAM := Vector2i(18, 12)        # Le champ de Bram.
const IMAGE := 1.0 / 60.0                  # La durée d'une image (60 images par seconde).

var _sauve := []                           # L'heure d'avant le test (rendue à la fin).


# Fabrique une petite zone d'essai avec 3 maisons et 4 villageois à l'heure donnée.
func _bac(heure: float) -> Zone:
	_sauve = [Horloge.heure, Horloge.jour, Horloge.en_pause]
	Horloge.en_pause = true
	Horloge.regler(heure)
	var zone := creer_zone(24, 20)
	for info in [["Boulangerie", 2], ["MaisonBram", 9], ["MaisonMira", 16]]:
		var m := Maison.new()
		m.name = info[0]
		m.largeur = 5
		m.porte_colonne = 2
		m.position = Vector2(info[1], 7) * Personnage.TAILLE_CASE
		zone.add_child(m)
	var odile := Pnj.new()
	odile.name = "Odile"
	odile.nom_affiche = "Odile"
	odile.horaire = [[6.0, ETAL_ODILE, "aller"], [19.0, "Boulangerie", "dormir"]]
	ajouter(zone, odile, ETAL_ODILE)
	var bram := Pnj.new()
	bram.name = "Bram"
	bram.nom_affiche = "Bram"
	bram.horaire = [[6.0, Vector2i(10, 12), "flaner"], [9.0, CHAMP_BRAM, "aller"], [19.5, "MaisonBram", "dormir"]]
	ajouter(zone, bram, CHAMP_BRAM)
	var mira := Pnj.new()
	mira.name = "Mira"
	mira.nom_affiche = "Mira"
	mira.horaire = [[7.0, Vector2i(12, 12), "flaner"], [19.5, "MaisonMira", "entrer"], [22.0, "MaisonMira", "dormir"]]
	ajouter(zone, mira, Vector2i(12, 12))
	var promeneur := Pnj.new()
	promeneur.name = "Promeneur"
	ajouter(zone, promeneur, Vector2i(6, 17))
	for p in _villageois(zone):            # Les PNJ ne bougent que quand le test le décide.
		p.set_process(false)
		p.apparence.set_process(false)
	return zone


# Rend l'heure d'avant le test.
func _remettre_horloge() -> void:
	Horloge.heure = _sauve[0]
	Horloge.jour = _sauve[1]
	Horloge.en_pause = _sauve[2]


func _villageois(zone: Zone) -> Array:
	return zone.get_children().filter(func(n): return n is Pnj)


# Fait vivre tous les villageois pendant un certain nombre de secondes.
func _simuler(zone: Zone, secondes: float) -> void:
	for i in int(secondes * 60.0):
		for p in _villageois(zone):
			p._process(IMAGE)


# Fait vivre les villageois jusqu'à ce que la condition soit vraie (au plus « secondes »).
func _simuler_jusqu_a(zone: Zone, condition: Callable, secondes := 30.0) -> bool:
	for i in int(secondes * 60.0):
		if condition.call():
			return true
		for p in _villageois(zone):
			p._process(IMAGE)
	return condition.call()


# Aucun villageois visible dans un mur, un objet ou un autre villageois : sa case est bien à lui.
func _verifier_places(zone: Zone, moment: String) -> void:
	for p in _villageois(zone):
		if p.visible and p.dedans == null:                     # (Pendant qu'il passe une porte pour entrer, il est déjà « dedans ».)
			egal(zone.occupants.get(p.case), p, "%s : %s n'est pas seul sur sa case %s (mur, objet ou quelqu'un)" % [moment, p.name, p.case])
		else:
			verifier(not zone.occupants.values().has(p), "%s : %s est caché mais occupe encore une case" % [moment, p.name])


# L'étape en cours selon l'heure (la dernière continue après minuit).
func test_etape_selon_l_heure() -> void:
	var h := [[6.0, Vector2i(1, 1), "aller"], [12.0, Vector2i(2, 2), "flaner"], [21.0, "Maison", "dormir"]]
	egal(Horaire.etape_a(h, 7.0), 0, "À 7 h, c'est l'étape de 6 h")
	egal(Horaire.etape_a(h, 12.0), 1, "À midi pile, c'est l'étape de midi")
	egal(Horaire.etape_a(h, 23.0), 2, "À 23 h, c'est l'étape de 21 h")
	egal(Horaire.etape_a(h, 3.0), 2, "À 3 h du matin, c'est encore l'étape de la veille au soir (21 h)")
	egal(Horaire.etape_a([], 3.0), -1, "Sans horaire, aucune étape")


# Le chemin contourne un mur et les personnes, et reste sur les cases libres.
func test_chemin_contourne_les_obstacles() -> void:
	var murs := []
	for y in range(0, 8):                  # Un mur vertical en x = 5, avec un passage en bas (y = 8).
		murs.append(Vector2i(5, y))
	var zone := creer_zone(12, 10, murs)
	var p := Pnj.new()
	ajouter(zone, p, Vector2i(2, 2))
	var dirs := Horaire.chemin(zone, Vector2i(2, 2), Vector2i(8, 2), p)
	verifier(not dirs.is_empty(), "Aucun chemin trouvé alors qu'il y a un passage")
	var c := Vector2i(2, 2)
	for d in dirs:
		verifier(absi(d.x) + absi(d.y) == 1, "Pas en diagonale ou trop long : %s" % d)
		c += d
		verifier(zone.est_libre(c, p), "Le chemin passe par une case bloquée : %s" % c)
	egal(c, Vector2i(8, 2), "Le chemin n'arrive pas au but")
	# Quelqu'un bouche le passage : en évitant les gens, plus de chemin ; sinon, on attend qu'il bouge.
	var bouchon := Pnj.new()
	ajouter(zone, bouchon, Vector2i(5, 8))
	var bloque := Pnj.new()
	ajouter(zone, bloque, Vector2i(5, 9))
	verifier(Horaire.chemin(zone, Vector2i(2, 2), Vector2i(8, 2), p).is_empty(), "Le chemin passe à travers des personnes")
	verifier(not Horaire.chemin(zone, Vector2i(2, 2), Vector2i(8, 2), p, false).is_empty(), "Sans éviter les gens, il devrait y avoir un chemin")


# 6 h : Odile sort de la boulangerie et va à son étal. 9 h : Bram va au champ.
func test_arrive_au_bon_lieu_a_la_bonne_heure() -> void:
	var zone := _bac(5.0)
	var odile: Pnj = zone.get_node("Odile")
	var bram: Pnj = zone.get_node("Bram")
	verifier(odile.dedans != null and not odile.visible, "À 5 h, Odile devrait être dans la boulangerie")
	Horloge.regler(6.0)
	var arrivee := _simuler_jusqu_a(zone, func(): return odile.visible and odile.case == ETAL_ODILE and not odile.en_mouvement)
	verifier(arrivee, "À 6 h, Odile n'arrive pas à son étal (elle est en %s)" % odile.case)
	verifier(odile.visible and odile.dedans == null, "Odile devrait être sortie, visible")
	_verifier_places(zone, "6 h")
	Horloge.regler(9.0)
	arrivee = _simuler_jusqu_a(zone, func(): return bram.visible and bram.case == CHAMP_BRAM and not bram.en_mouvement)
	verifier(arrivee, "À 9 h, Bram n'arrive pas au champ (il est en %s)" % bram.case)
	egal(odile.case, ETAL_ODILE, "À 9 h, Odile devrait être restée à son étal")
	_verifier_places(zone, "9 h")
	_remettre_horloge()


# 20 h : Bram rentre chez lui (il disparaît par la porte et libère sa case).
func test_rentre_chez_lui_le_soir() -> void:
	var zone := _bac(18.0)
	var bram: Pnj = zone.get_node("Bram")
	var maison: Maison = zone.get_node("MaisonBram")
	verifier(bram.visible, "À 18 h, Bram devrait être dehors")
	Horloge.regler(20.0)
	var rentre := _simuler_jusqu_a(zone, func(): return bram.dedans == maison and not bram.passe_la_porte())
	verifier(rentre, "À 20 h, Bram ne rentre pas chez lui (il est en %s)" % bram.case)
	verifier(not bram.visible, "Bram est rentré mais on le voit encore")
	verifier(bram.dort, "Bram devrait dormir (étape « dormir »)")
	verifier(not zone.occupants.values().has(bram), "Bram est rentré mais occupe encore une case")
	verifier(zone.est_libre(maison.case_porte()), "La case devant la porte devrait être libre")
	_remettre_horloge()


# La nuit : les 3 villageois à horaire sont chez eux, invisibles, et dorment. On frappe : « ... dort ».
# Le matin : ils ressortent.
func test_absent_la_nuit_et_ressort_le_matin() -> void:
	var zone := _bac(23.0)
	for nom in ["Odile", "Bram", "Mira"]:
		var p: Pnj = zone.get_node(nom)
		verifier(p.dedans != null, "À 23 h, %s devrait être chez lui/elle" % nom)
		verifier(not p.visible, "À 23 h, on voit encore %s" % nom)
		verifier(p.dort, "À 23 h, %s devrait dormir" % nom)
		verifier(not zone.occupants.values().has(p), "À 23 h, %s occupe une case dehors" % nom)
	var texte := Pnj.texte_quand_on_frappe(zone.get_node("MaisonBram"))
	verifier(texte.contains("Bram") and texte.contains("dort"), "En frappant chez Bram la nuit : « %s »" % texte)
	_simuler(zone, 5.0)              # La nuit passe un peu : personne ne sort.
	verifier(not zone.get_node("Bram").visible, "Bram est sorti en pleine nuit")
	Horloge.regler(6.5)                    # Le matin : Bram va sur la place.
	var bram: Pnj = zone.get_node("Bram")
	var sorti := _simuler_jusqu_a(zone, func(): return bram.visible)
	verifier(sorti, "À 6 h 30, Bram ne ressort pas de chez lui")
	verifier(bram.dedans == null and not bram.dort, "Bram est dehors mais compté dedans / endormi")
	egal(Pnj.texte_quand_on_frappe(zone.get_node("MaisonBram")), zone.get_node("MaisonBram").texte_porte_fermee, "Maison vide : le texte normal de la porte")
	_remettre_horloge()


# Une journée entière, heure par heure : personne dans un mur, un objet ou un autre villageois.
func test_journee_sans_personne_dans_un_mur() -> void:
	var zone := _bac(5.0)
	var h := 5.0
	while h < 29.0:
		Horloge.regler(h)
		_simuler(zone, 8.0)
		_verifier_places(zone, "%.1f h" % fposmod(h, 24.0))
		h += 1.0
	_remettre_horloge()


# Un PNJ SANS horaire se comporte comme avant : il se promène, l'heure ne change rien, il ne rentre jamais.
func test_pnj_sans_horaire_inchange() -> void:
	var zone := _bac(23.0)
	var promeneur: Pnj = zone.get_node("Promeneur")
	egal(promeneur.horaire.size(), 0, "Le promeneur ne devrait pas avoir d'horaire")
	egal(promeneur.case, Vector2i(6, 17), "Sans horaire, le PNJ doit rester là où on l'a posé au chargement")
	verifier(promeneur.visible and promeneur.dedans == null, "Sans horaire, le PNJ est dehors même la nuit")
	var depart := promeneur.case
	var a_bouge := false                                   # (Il se promène au hasard : il peut revenir sur sa case de départ,
	for seconde in 15:                                     #  donc on regarde s'il a bougé AU MOINS UNE FOIS en 15 s ; avant : test parfois raté.)
		_simuler(zone, 1.0)
		a_bouge = a_bouge or promeneur.case != depart
	verifier(a_bouge, "Sans horaire, le PNJ ne se promène plus")
	egal(promeneur.etape, -1, "Sans horaire, aucune étape ne doit être suivie")
	verifier(promeneur.visible and promeneur.dedans == null, "Sans horaire, le PNJ ne doit jamais rentrer")
	# Un PNJ immobile (se_promene = faux) sans horaire : il ne bouge pas, quelle que soit l'heure.
	var garde := Pnj.new()
	garde.se_promene = false
	ajouter(zone, garde, Vector2i(2, 17))
	for heure in [6.0, 12.0, 20.0, 23.0]:
		Horloge.regler(heure)
		for i in 120:
			garde._process(IMAGE)
		egal(garde.case, Vector2i(2, 17), "Le PNJ immobile sans horaire a bougé à %d h" % heure)
		verifier(garde.visible, "Le PNJ immobile sans horaire a disparu à %d h" % heure)
	_remettre_horloge()


# Le soir, Mira est chez elle mais réveillée (« Pas maintenant ») ; à 22 h, elle s'endort (« ... dort »).
func test_chez_soi_eveille_puis_endormi() -> void:
	var zone := _bac(20.0)
	var mira: Pnj = zone.get_node("Mira")
	var maison: Maison = zone.get_node("MaisonMira")
	egal(mira.dedans, maison, "À 20 h, Mira devrait être chez elle")
	verifier(not mira.dort, "À 20 h, Mira devrait être réveillée")
	verifier(Pnj.texte_quand_on_frappe(maison).contains("Pas maintenant"), "À 20 h, Mira devrait répondre derrière la porte")
	Horloge.regler(22.0)
	_simuler(zone, 1.0)
	verifier(mira.dort, "À 22 h, Mira ne s'endort pas")
	verifier(Pnj.texte_quand_on_frappe(maison).contains("dort"), "À 22 h, on devrait entendre que Mira dort")
	_remettre_horloge()


# Au chargement de la carte, à n'importe quelle heure, chaque villageois a sa propre case
# (bug vu sur une capture : à 12 h 30, Odile et Mira posées sur la même case de la place).
func test_chargement_chacun_sa_case() -> void:
	for heure in [5.0, 6.0, 7.0, 9.0, 12.5, 15.5, 18.0, 20.0, 23.0]:
		var zone := _bac(heure)
		_verifier_places(zone, "Chargement à %.1f h" % heure)
		var cases := []
		for p in _villageois(zone):
			if p.visible and p.dedans == null:
				verifier(not cases.has(p.case), "Chargement à %.1f h : deux villageois sur la case %s" % [heure, p.case])
				cases.append(p.case)
		_remettre_horloge()
		zone.free()


# Un PNJ à horaire bloqué en plein trajet : _continuer() vide son chemin et met attente > 0.
func test_horaire_bloque_en_plein_trajet() -> void:
	_sauve = [Horloge.heure, Horloge.jour, Horloge.en_pause]   # Sauve l'horloge pour la rendre à la fin.
	Horloge.en_pause = true                                    # Fige le temps pendant le test.
	Horloge.regler(7.0)                                        # Heure dans l'étape de 6 h.
	var zone := creer_zone(10, 5)                              # Petite zone vide de 10 x 5 cases.
	var p := Pnj.new()                                         # Le PNJ à horaire qui marche.
	ajouter(zone, p, Vector2i(1, 2))                           # Posé en (1, 2) sans horaire pour rester au départ.
	p.horaire = [[6.0, Vector2i(5, 2), "aller"]]               # Il doit aller en (5, 2).
	p.attente = 0.0                                            # Il démarre tout de suite.
	p._process(IMAGE)                                          # Il calcule son chemin et entame le 1er pas vers (2, 2).
	verifier(p.en_mouvement, "Le PNJ devrait avoir commencé à marcher")
	var bouchon := Pnj.new()                                   # Un autre PNJ qui surgit sur le chemin.
	ajouter(zone, bouchon, Vector2i(3, 2))                     # Posé en (3, 2), juste devant sa prochaine case.
	for i in 60:                                               # On le laisse finir son pas jusqu'en (2, 2).
		if not p.en_mouvement:
			break
		p._process(IMAGE)
	verifier(not p.en_mouvement, "Bloqué en plein trajet : le PNJ devrait s'être arrêté")
	verifier(p.chemin.is_empty(), "Bloqué en plein trajet : le chemin devrait être vidé")
	verifier(p.attente > 0.0, "Bloqué en plein trajet : attente devrait être > 0")
	_remettre_horloge()                                        # Rend l'horloge d'avant le test.
