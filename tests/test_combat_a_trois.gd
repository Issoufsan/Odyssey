# test_combat_a_trois.gd : les tests du COMBAT À TROIS (héros + 2 compagnons) et des attaques à deux cibles de Lysa.
# On vérifie : les fiches de Sept et Jin, la place de chacun à l'écran, qui vient se battre depuis la carte,
# les PV des ennemis, et le choix de deux ennemis un par un (avec retour en arrière).

extends TestBase

const BAC_COMPAGNONS := "res://jeu/essai/bac_a_sable_compagnons.tscn"     # Carte d'essai avec Lysa, Sept et Jin.
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"   # Apparence du héros de test.


# Un écran de combat RAPIDE avec le héros et ces compagnons, contre ces ennemis.
func _ecran(noms: Array, ids: Array) -> EcranCombat:
	var equipe: Array[Combattant] = [Combattant.heros_de_test()]          # Le héros d'abord...
	for nom in noms:                                                      # ... puis ses compagnons.
		equipe.append(DonneesCompagnons.creer(nom))
	var adversaires: Array[Combattant] = []                               # Les ennemis.
	for id in ids:
		adversaires.append(Combattant.ennemi(id))
	var e: EcranCombat = load(EcranCombat.SCENE).instantiate()
	e.rapide = true                                                       # Sans attente.
	e.preparer(equipe, adversaires, {}, HEROS)
	lanceur.add_child(e)
	return e


# L'attaque de ce nom.
func _attaque(c: Combattant, nom: String) -> Attaque:
	return c.attaques.filter(func(a): return a.nom == nom)[0]


# Une action appuyée (« interagir », « retour », « droite »...) pendant la visée.
func _appuyer(e: EcranCombat, action: String) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	e._touches_visee(ev)


# 1. Sept et Jin ont leur fiche, leurs images de combat, et les chiffres de l'atelier du site (une seule vérité).
func test_fiches_comme_l_atelier() -> void:
	var atelier: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://outils/odyssey_donnees/atelier.json"))
	for nom in ["Lysa", "Sept", "Jin"]:
		var c := DonneesCompagnons.creer(nom)
		verifier(c != null, "%s doit avoir une fiche de combat" % nom)
		if c == null:
			continue
		var p: Dictionary = atelier["personnages"].filter(func(x): return x["cle"] == nom.to_lower())[0]
		egal([c.pv_max, c.force, c.vitesse, c.element], [int(p["pv"]), int(p["force"]), int(p["vitesse"]), p["element"]], "Les chiffres de %s ne sont pas ceux de l'atelier" % nom)
		egal(c.attaques.size(), p["attaques"].size(), "%s n'a pas toutes ses attaques" % nom)
		for cle in p["attaques"]:
			var f: Dictionary = atelier["attaques"].filter(func(x): return x["cle"] == cle)[0]
			var trouvees := c.attaques.filter(func(a): return a.nom == f["nom"])
			egal(trouvees.size(), 1, "%s : il manque l'attaque « %s »" % [nom, f["nom"]])
			if trouvees.size() == 1:
				var a: Attaque = trouvees[0]
				egal([a.element, a.puissance, a.precision, a.chance_critique, a.cout_pm], [f["element"], int(f["puissance"]), int(f["precision"]), int(f["critique"]), int(f["cout_pm"])], "« %s » n'a pas les chiffres de l'atelier" % a.nom)
		for anim in [{"arc": "shoot", "magie": "spellcast"}.get(c.arme, "slash"), "hurt", "walk"]:
			verifier(not ResourceLoader.list_directory(c.dossier + "/" + anim).is_empty(), "%s n'a pas l'image « %s »" % [nom, anim])


# 2. À trois : chacun sa place, aucune fiche l'une sur l'autre, et ni Sept ni Jin ne montrent d'épée.
func test_ecran_a_trois() -> void:
	var e := _ecran(["Sept", "Jin"], ["gobelin", "gobelin", "gobelin"])
	for joueur in e.allies:
		e._montrer_equipe(joueur)                                         # À chaque tour, une autre fiche grandit.
		for i in e.allies.size():
			for j in i:
				var a: BarreVie = e.fiches[e.allies[i]]
				var b: BarreVie = e.fiches[e.allies[j]]
				verifier(not Rect2(a.position, a.size).intersects(Rect2(b.position, b.size)), "Deux fiches se touchent au tour de %s" % joueur.nom)
				verifier(e.visuels[e.allies[i]].place.distance_to(e.visuels[e.allies[j]].place) >= 40.0, "%s et %s sont l'un sur l'autre" % [e.allies[i].nom, e.allies[j].nom])
	for c in [e.allies[1], e.allies[2]]:
		e.visuels[c].jouer("attaque", false)
		verifier(not e.visuels[c].epee_devant.visible and not e.visuels[c].epee_derriere.visible, "%s ne doit pas avoir d'épée" % c.nom)
		verifier(not e.visuels[c].corps.calques.is_empty(), "%s est invisible quand il attaque" % c.nom)
		e.visuels[c].jouer("attente", true)
		verifier(not e.visuels[c].corps.calques.is_empty(), "%s est invisible quand il attend" % c.nom)
	e.queue_free()


# 3. Flèches jumelles : deux ennemis choisis un par un ; A revient à la cible d'avant, puis à la liste.
func test_deux_cibles_une_par_une() -> void:
	var e := _ecran(["Lysa"], ["gobelin", "gobelin", "gobelin"])
	var lysa: Combattant = e.allies[1]
	var recu := []                                                        # L'action envoyée.
	e.action_choisie.connect(func(a): recu.append(a))
	e._menu_attaques(lysa, "Arme")
	e.combattant_menu = lysa
	e._choisir_cible(lysa, _attaque(lysa, "Flèches jumelles"))
	var ordre := e.cibles.duplicate()                                     # De gauche à droite.
	_appuyer(e, "interagir")                                              # 1re cible : celle de gauche.
	egal(recu.size(), 0, "L'attaque ne doit pas partir après une seule cible")
	verifier(not ordre[0] in e.cibles, "On ne doit pas pouvoir choisir deux fois le même ennemi")
	_appuyer(e, "retour")                                                 # Retour : on la choisit de nouveau.
	verifier(e.visee and e.cibles == ordre and e.cible == 0, "A doit revenir à la 1re cible")
	_appuyer(e, "interagir")
	_appuyer(e, "droite")                                                 # 2e cible : celle de droite.
	_appuyer(e, "interagir")
	egal(recu.size(), 1, "L'attaque doit partir après la 2e cible")
	if recu.size() == 1:
		egal(recu[0]["cibles"], [ordre[0], ordre[2]], "Les deux cibles ne sont pas celles choisies")
		var pv := ordre.map(func(x): return x.pv)
		for x in ordre:
			x.vitesse = -100                                              # (Ils n'esquivent pas.)
		recu[0]["attaque"].precision = 1000
		await e._executer(lysa, recu[0])
		verifier(ordre[0].pv < pv[0] and ordre[2].pv < pv[2], "Les deux ennemis choisis doivent perdre des PV")
		egal(ordre[1].pv, pv[1], "L'ennemi du milieu ne doit rien perdre")
	e._choisir_cible(lysa, _attaque(lysa, "Flèches jumelles"))            # A sans cible choisie : retour à la liste.
	_appuyer(e, "retour")
	verifier(not e.visee, "A sans cible choisie doit revenir aux attaques")
	e.queue_free()


# 4. Flèches ardentes contre un seul ennemi debout : une seule cible suffit, et elle coûte 6 PM.
func test_deux_cibles_un_seul_ennemi() -> void:
	var e := _ecran(["Lysa"], ["gobelin"])
	var lysa: Combattant = e.allies[1]
	var recu := []
	e.action_choisie.connect(func(a): recu.append(a))
	e._choisir_cible(lysa, _attaque(lysa, "Flèches ardentes"))
	egal(recu.size(), 1, "Un seul ennemi : l'attaque part tout de suite")
	if recu.size() == 1:
		var pm := lysa.pm
		await e._executer(lysa, recu[0])
		egal(pm - lysa.pm, 6, "Les Flèches ardentes coûtent 6 PM")
	e.queue_free()


# 5. Depuis la carte : ceux qui SUIVENT viennent se battre, même si un autre attend (Jin était oublié) ; ennemis × 3 PV à trois.
func test_combat_a_trois_depuis_la_carte() -> void:
	Equipe.reinitialiser()
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC_COMPAGNONS, Vector2i(1, 11), Vector2i.RIGHT, HEROS)
	await arbre().process_frame
	egal([monde.zone.sept.pv_max, monde.zone.sept.pv], [38, 38], "Sept sur la carte doit avoir la vie de sa fiche, pleine")
	var vus := {"noms": [], "pv": 0}
	var gagner := func(e: EcranCombat, c: Combattant):
		vus["noms"] = e.allies.slice(1).map(func(x): return x.nom)
		vus["pv"] = e.ennemis[0].pv_max
		c.force = 999
		c.esprit = 999
		return {"type": "attaque", "attaque": c.attaques[0], "cible": e.ennemis[0]}
	await EcranCombat.lancer(monde, ["slime"], {"rapide": true, "choix_auto": gagner})
	egal([vus["noms"], vus["pv"]], [["Lysa", "Sept"], 60], "À trois : Lysa et Sept, et un slime à × 3 PV")
	monde.zone.sept.attendre()                                            # Sept laisse sa place à Jin.
	monde.zone.jin.suivre()
	await EcranCombat.lancer(monde, ["slime"], {"rapide": true, "choix_auto": gagner})
	egal(vus["noms"], ["Lysa", "Jin"], "Jin suit : il doit venir se battre à la place de Sept")
	Equipe.reinitialiser()
	monde.queue_free()
