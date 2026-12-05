# test_horaires_valcreux.gd : les EMPLOIS DU TEMPS dans le vrai jeu (Valcreux, ses intérieurs, les Champs, la Lisière).
# On vérifie : à 3 h, personne dehors (sauf Willem, le veilleur) ; à 10 h, chacun est à son travail ;
# jamais deux villageois sur la même case, ni dans un mur ; personne n'est coincé plus de 20 secondes ;
# frapper la nuit chez quelqu'un qui dort ; les habitants des intérieurs n'y sont qu'à leurs heures ;
# les répliques du soir.

extends TestBase

const VALCREUX := "res://jeu/cartes/valcreux/valcreux.tscn"
const CHAMPS := "res://jeu/cartes/valcreux/champs.tscn"
const LISIERE := "res://jeu/cartes/valcreux/lisiere.tscn"
const INTERIEURS := "res://jeu/cartes/valcreux/interieurs/"
const IMAGE := 1.0 / 60.0                  # La durée d'une image (60 images par seconde).
const COINCE_MAX := 20.0                   # Au-delà de 20 s sans avancer (et pas arrivé) : coincé.

var _sauve := []                           # L'heure d'avant le test (rendue à la fin).


# Arrête l'horloge et règle l'heure (le test fait avancer le temps lui-même).
func _regler_heure(heure: float) -> void:
	if _sauve.is_empty():
		_sauve = [Horloge.heure, Horloge.jour, Horloge.en_pause]
	Horloge.en_pause = true
	Horloge.regler(heure)


# Rend l'heure d'avant le test.
func _remettre_horloge() -> void:
	Horloge.heure = _sauve[0]
	Horloge.jour = _sauve[1]
	Horloge.en_pause = _sauve[2]
	_sauve = []


# Charge une carte à une heure donnée. Les PNJ ne bougent que quand le test le décide.
func _carte(chemin: String, heure: float) -> Zone:
	_regler_heure(heure)
	var zone: Zone = load(chemin).instantiate()
	lanceur.add_child(zone)
	for p in _villageois(zone):
		p.set_process(false)
		p.apparence.set_process(false)
	return zone


# Les villageois qui ont un emploi du temps.
func _villageois(zone: Zone) -> Array:
	return zone.get_children().filter(func(n): return n is Pnj and not n.horaire.is_empty())


# Fait vivre les villageois pendant « secondes ». Renvoie la liste des problèmes de « coincés » trouvés.
func _simuler(zone: Zone, secondes: float, coince := {}) -> Array:
	var problemes := []
	for i in int(secondes * 60.0):
		for p in _villageois(zone):
			var avant: Vector2i = p.case
			p._process(IMAGE)
			_suivre_coince(p, avant, coince, problemes)
	return problemes


# Compte depuis combien de temps un villageois n'avance plus alors qu'il n'est pas arrivé.
func _suivre_coince(p: Pnj, avant: Vector2i, coince: Dictionary, problemes: Array) -> void:
	var info: Array = coince.get(p, [0.0, p._but])             # [secondes sans bouger, son but]
	var arrete: bool = p.visible and p.case == avant and p.case != p._but and not p.en_mouvement and p._but == info[1]
	info[0] = info[0] + IMAGE if arrete else 0.0
	info[1] = p._but
	coince[p] = info
	if info[0] > COINCE_MAX and info[0] <= COINCE_MAX + IMAGE * 1.5:   # (on ne le signale qu'une fois)
		problemes.append("%s coincé en %s depuis 20 s (il veut aller en %s, %.1f h)" % [p.name, p.case, p._but, Horloge.heure])


# Personne dans un mur, un objet ou un autre villageois : chaque villageois visible a sa case à lui.
func _verifier_places(zone: Zone, moment: String) -> void:
	for p in zone.get_children().filter(func(n): return n is Pnj):
		if p.visible and p.dedans == null:                     # (Pendant qu'il passe une porte pour entrer, il est déjà « dedans ».)
			egal(zone.occupants.get(p.case), p, "%s : %s n'est pas seul sur sa case %s (mur, objet ou quelqu'un)" % [moment, p.name, p.case])
			verifier(zone.obstacles == null or zone.obstacles.get_cell_source_id(p.case) == -1, "%s : %s est sur un obstacle en %s" % [moment, p.name, p.case])
			var arret: Vector2i = p._but if p._action == "flaner" else p.case   # Là où il s'arrête (un coin de flânerie, ou son poste).
			if p._action == "flaner" or (not p.en_mouvement and p.case == p._but):   # On doit l'y voir (pas caché sous un toit).
				verifier(not Pnj.cache_par_une_maison(zone, arret), "%s : %s s'arrête caché derrière une maison en %s" % [moment, p.name, arret])
		else:
			verifier(not zone.occupants.values().has(p), "%s : %s est caché mais occupe encore une case" % [moment, p.name])


# Vrai si le villageois est là où son horaire le veut à cette heure (ou s'il y va encore).
func _a_sa_place(zone: Zone, p: Pnj) -> bool:
	var e: Array = p.horaire[Horaire.etape_a(p.horaire, Horloge.heure)]
	if e[1] is String:                                         # Une maison : il doit être dedans.
		return p.dedans == zone.get_node(e[1])
	var lieu: Vector2i = e[1]
	var ecart := maxi(absi(p.case.x - lieu.x), absi(p.case.y - lieu.y))   # La distance (en cases, diagonales comprises).
	if e[2] == "flaner":
		return p.visible and ecart <= Horaire.RAYON_FLANERIE + 1
	return p.visible and ecart <= 1                            # "aller" : sur sa case (ou juste à côté si elle est prise).


# À 3 h du matin : tous les villageois de Valcreux sont chez eux et dorment (pas de veilleur au village).
func test_valcreux_personne_dehors_a_3h() -> void:
	var zone := _carte(VALCREUX, 3.0)
	var gens := _villageois(zone)
	verifier(gens.size() >= 12, "Valcreux devrait avoir au moins 12 villageois avec un horaire (%d)" % gens.size())
	for p in gens:
		verifier(not p.visible and p.dedans != null, "À 3 h, %s est dehors (case %s)" % [p.name, p.case])
		verifier(p.dort, "À 3 h, %s ne dort pas" % p.name)
	_simuler(zone, 5.0)
	for p in gens:
		verifier(not p.visible, "À 3 h, %s sort en pleine nuit" % p.name)
	_remettre_horloge()


# Champs et Lisière à 3 h : tout le monde dort, sauf Willem qui garde la barrière.
func test_champs_et_lisiere_la_nuit() -> void:
	var champs := _carte(CHAMPS, 3.0)
	for nom in ["Pia", "Gilles", "Le vieux Tobias"]:
		var p: Pnj = champs.get_node(nom)
		verifier(not p.visible and p.dort, "À 3 h, %s devrait dormir chez lui" % nom)
	var texte := Pnj.texte_quand_on_frappe(champs.get_node("MaisonMeunier"))
	verifier(texte.contains("dort"), "En frappant chez le meunier la nuit : « %s »" % texte)
	champs.free()
	_remettre_horloge()
	var lisiere := _carte(LISIERE, 3.0)
	verifier(lisiere.willem.visible, "Willem devrait garder la barrière même la nuit")
	verifier(not lisiere.osric.visible and lisiere.osric.dort, "À 3 h, Osric devrait dormir dans sa cabane")
	verifier(Pnj.texte_quand_on_frappe(lisiere.get_node("CabaneOsric")).contains("Osric dort"), "On frappe chez Osric la nuit : il dort")
	_remettre_horloge()


# À 10 h : chacun est à son travail (ou dans le bâtiment où il travaille), à l'arrivée sur la carte...
# ... et aussi quand on regarde la journée commencer (de 5 h à 10 h, ils y vont à pied).
func test_valcreux_au_travail_a_10h() -> void:
	var zone := _carte(VALCREUX, 10.0)
	for p in _villageois(zone):
		verifier(_a_sa_place(zone, p), "Chargement à 10 h : %s n'est pas à sa place (case %s)" % [p.name, p.case])
	zone.free()
	_remettre_horloge()
	zone = _carte(VALCREUX, 5.0)
	var h := 5.0
	while h <= 10.0:                                           # Le matin passe, demi-heure par demi-heure.
		Horloge.regler(h)
		_simuler(zone, 8.0)
		h += 0.5
	_simuler(zone, 20.0)                                       # (le temps d'arriver)
	for p in _villageois(zone):
		verifier(_a_sa_place(zone, p), "À 10 h, %s n'est pas arrivé à son travail (case %s, but %s)" % [p.name, p.case, p._but])
	_remettre_horloge()


# Champs et Lisière à 10 h : Pia au lavoir, Gilles au champ, Tobias au ponton, Osric à sa coupe.
func test_champs_et_lisiere_au_travail() -> void:
	for chemin in [CHAMPS, LISIERE]:
		var zone := _carte(chemin, 6.0)
		Horloge.regler(10.0)
		_simuler(zone, 25.0)
		for p in _villageois(zone):
			verifier(_a_sa_place(zone, p), "%s à 10 h : %s n'est pas à sa place (case %s)" % [zone.nom_de_la_zone, p.name, p.case])
		_verifier_places(zone, "%s 10 h" % zone.nom_de_la_zone)
		zone.free()
		_remettre_horloge()


# Une journée entière à Valcreux (et dans les Champs, à la Lisière) : jamais deux villageois sur la même case,
# personne dans un mur ou un objet, et personne de coincé plus de 20 secondes.
func test_journee_entiere_sans_probleme() -> void:
	for chemin in [VALCREUX, CHAMPS, LISIERE]:
		var zone := _carte(chemin, 4.0)
		var coince := {}
		var problemes := []
		var h := 4.0
		while h < 28.0:                                        # De 4 h à 4 h le lendemain.
			Horloge.regler(fposmod(h, 24.0))
			problemes.append_array(_simuler(zone, 9.0, coince))
			_verifier_places(zone, "%s %.1f h" % [zone.nom_de_la_zone, fposmod(h, 24.0)])
			h += 0.5
		for pb in problemes:
			verifier(false, pb)
		zone.free()
		_remettre_horloge()


# Au chargement, à n'importe quelle heure : chacun sa case (pas deux villageois posés au même endroit).
func test_chargement_a_toute_heure() -> void:
	for heure in [0.0, 5.5, 6.0, 7.0, 8.0, 10.0, 12.0, 12.5, 13.0, 15.0, 17.5, 18.5, 19.5, 21.0, 23.0]:
		var zone := _carte(VALCREUX, heure)
		_verifier_places(zone, "Chargement de Valcreux à %.1f h" % heure)
		zone.free()
		_remettre_horloge()


# On frappe la nuit chez quelqu'un qui dort : « Chut ! ... dort ». Le soir, réveillé : « Pas maintenant ».
func test_frapper_chez_les_villageois() -> void:
	var zone := _carte(VALCREUX, 3.0)
	for maison_et_nom in [["MaisonBram", "Bram"], ["MaisonMira", "Mira"], ["MaisonLena", "Léna"], ["MaisonSana", "Sana"], ["MaisonRoland", "Roland"], ["MaisonJoren", "Joren"]]:
		var m: Maison = zone.get_node(maison_et_nom[0])
		verifier(not m.porte_ouvrable, "%s devrait être fermée (on frappe)" % maison_et_nom[0])
		var texte := Pnj.texte_quand_on_frappe(m)
		verifier(texte.contains("Chut") and texte.contains(maison_et_nom[1]) and texte.contains("dort"), "On frappe à %s la nuit : « %s »" % [maison_et_nom[0], texte])
	egal(Pnj.texte_quand_on_frappe(zone.get_node("MaisonDoyen")), zone.get_node("MaisonDoyen").texte_porte_fermee, "Chez le doyen, personne ne dort : le texte normal")
	zone.free()
	_remettre_horloge()
	zone = _carte(VALCREUX, 20.5)                              # 20 h 30 : Mira est rentrée, mais ne dort pas encore.
	verifier(Pnj.texte_quand_on_frappe(zone.get_node("MaisonMira")).contains("Pas maintenant"), "À 20 h 30, Mira devrait répondre derrière la porte")
	_remettre_horloge()


# Les habitants des intérieurs ne sont là qu'à leurs heures (jamais à deux endroits à la fois).
func test_interieurs_selon_l_heure() -> void:
	var cas := [
		# [intérieur, habitant, heure, doit-il être là ?]
		["boulangerie", "Mère Odile", 3.0, false], ["boulangerie", "Mère Odile", 10.0, true], ["boulangerie", "Mère Odile", 6.5, false],
		["forge", "Brunn le forgeron", 10.0, true], ["forge", "Brunn le forgeron", 12.5, false], ["forge", "Brunn le forgeron", 23.0, false],
		["auberge", "Hugo l'aubergiste", 10.0, true], ["auberge", "Hugo l'aubergiste", 3.0, false],
		["auberge", "Bram", 10.0, false], ["auberge", "Bram", 20.0, true], ["auberge", "Roland", 20.0, true], ["auberge", "Brunn le forgeron", 12.5, true],
		["chapelle", "Frère Anselme", 10.0, true], ["chapelle", "Frère Anselme", 14.0, false],
		["echoppe", "Tessa", 10.0, true], ["echoppe", "Tessa", 22.0, false],
		["maison_aldren", "Maître Aldren", 8.0, true], ["maison_aldren", "Maître Aldren", 16.0, false],
	]
	for c in cas:
		_regler_heure(c[2])
		var z: Interieur = load(INTERIEURS + c[0] + ".tscn").instantiate()
		lanceur.add_child(z)
		var p := z.get_node_or_null(c[1]) as Pnj
		verifier(p != null, "%s : %s n'existe pas" % [c[0], c[1]])
		if p:
			egal(p.visible, c[3], "%s à %.1f h : %s %s" % [c[0], c[2], c[1], "devrait être là" if c[3] else "ne devrait pas être là"])
			egal(z.occupants.values().has(p), c[3], "%s à %.1f h : la case de %s" % [c[0], c[2], c[1]])
		z.free()
		_remettre_horloge()
	# L'heure tourne pendant qu'on est dans la forge : à midi, Brunn part manger.
	_regler_heure(11.9)
	var forge: Interieur = load(INTERIEURS + "forge.tscn").instantiate()
	lanceur.add_child(forge)
	var brunn: Pnj = forge.get_node("Brunn le forgeron")
	verifier(brunn.visible, "À 11 h 54, Brunn devrait être dans la forge")
	Horloge.regler(12.1)
	forge._process(1.0)
	verifier(not brunn.visible and not forge.occupants.values().has(brunn), "À midi, Brunn devrait être parti manger")
	_remettre_horloge()


# Le soir, l'auberge est pleine, mais on peut toujours tout atteindre (comptoir, cheminée).
func test_auberge_pleine_le_soir_accessible() -> void:
	_regler_heure(20.0)
	var z: Interieur = load(INTERIEURS + "auberge.tscn").instantiate()
	lanceur.add_child(z)
	var vues := {z.case_entree(): true}
	var file := [z.case_entree()]
	while not file.is_empty():
		var c: Vector2i = file.pop_front()
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var n: Vector2i = c + d
			if not vues.has(n) and z.est_libre(n) and z.sortie_a(n) == null:
				vues[n] = true
				file.append(n)
	for e in [Vector2i(3, 4), Vector2i(11, 1)]:                  # Devant le comptoir, devant la cheminée.
		verifier(vues.has(z.ici(e.x, e.y)), "Auberge à 20 h : endroit inaccessible %s" % e)
	for p in z.presences:                                      # Chaque client : on peut aller lui parler.
		var a_cote := false
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			a_cote = a_cote or vues.has(p.case + d)
		verifier(a_cote, "Auberge à 20 h : on ne peut pas parler à %s" % p.name)
	_remettre_horloge()


# Les répliques changent le soir (« Il se fait tard, petit. »).
func test_repliques_du_soir() -> void:
	var zone := _carte(VALCREUX, 10.0)
	var roland: Pnj = zone.get_node("Roland")
	var jour := roland.repliques_pour(null)
	Horloge.regler(20.0)
	var soir := roland.repliques_pour(null)
	verifier(jour != soir and "tard" in " ".join(soir), "Le soir, Roland devrait dire qu'il se fait tard")
	var avec_soir := 0
	for p in _villageois(zone):
		if not p.repliques_soir.is_empty():
			avec_soir += 1
	verifier(avec_soir >= 4, "Au moins 4 villageois devraient avoir des répliques du soir (%d)" % avec_soir)
	Horloge.regler(10.0)
	egal(roland.repliques_pour(null), jour, "Le matin, Roland reprend ses répliques de jour")
	_remettre_horloge()
