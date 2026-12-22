# test_combat_a_deux.gd : les tests du COMBAT À DEUX (héros + Lysa).
# On vérifie : la fiche de Lysa, la disposition des fiches, la garde et le mode sonné,
# le gros coup préparé, le bestiaire caché, la pluie de feu, Lysa à terre et les potions de relève,
# les PV après combat et le vrai combat lancé depuis le bac à sable compagnons.

extends TestBase

const BAC_COMPAGNONS := "res://jeu/essai/bac_a_sable_compagnons.tscn"   # Carte d'essai avec Lysa.
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"   # Apparence du héros de test.
const TIRAGE_NORMAL := {"precision": 1, "critique": 100, "variation": 1.0}  # Touche toujours, jamais critique, sans hasard.


# Un écran de combat en mode RAPIDE (sans attente), ajouté au jeu.
func _ecran(equipe: Array[Combattant], adversaires: Array[Combattant], auto: Callable, opts := {}) -> EcranCombat:
	var e: EcranCombat = load(EcranCombat.SCENE).instantiate()            # Instancie la scène de combat.
	e.rapide = true                                                       # Mode rapide sans pauses.
	e.choix_auto = auto                                                   # Décision automatique de test.
	e.hasard_butin = opts.get("hasard", null)                             # Hasard fixé si fourni.
	e.preparer(equipe, adversaires, opts, HEROS)                          # Prépare les combattants et l'interface.
	lanceur.add_child(e)                                                  # Ajoute l'écran au lanceur de test.
	return e


# Choix automatique : le combattant frappe le premier ennemi debout avec sa 1re attaque.
func _frapper(ecran: EcranCombat, c: Combattant) -> Dictionary:
	var cible = ecran.ennemis.filter(func(x): return x.est_vivant())[0]   # Premier ennemi encore debout.
	return {"type": "attaque", "attaque": c.attaques[0], "cible": cible}


# Une touche appuyée (par sa touche physique) envoyée à l'écran de combat.
func _touche(ecran: EcranCombat, physique: Key) -> void:
	var ev := InputEventKey.new()                                         # Crée un événement clavier.
	ev.physical_keycode = physique                                        # Touche physique simulée.
	ev.pressed = true                                                     # Appui sur la touche.
	ecran._input(ev)                                                      # Envoie la touche à l'écran.


# 1. DonneesCompagnons.creer("Lysa") et creer("Inconnu").
func test_donnees_lysa() -> void:
	Bestiaire.reinitialiser()                                             # Remet le bestiaire à zéro.
	var lysa := DonneesCompagnons.creer("Lysa")                           # Crée Lysa depuis sa fiche.
	verifier(lysa != null, "Lysa doit être créée")                        # Vérifie qu'elle existe.
	if lysa != null:
		egal(lysa.pv, 60, "Lysa doit avoir 60 PV")                        # 60 PV au départ.
		egal(lysa.arme, "arc", "Lysa doit avoir un arc")                  # Arme = arc.
		egal(lysa.attaques.size(), 6, "Lysa doit avoir 6 attaques")       # 6 attaques au total.
		var a_spec := lysa.attaques.any(func(a): return a.speciale and a.a_tous)   # Cherche l'attaque spéciale de zone.
		verifier(a_spec, "Lysa doit avoir une attaque spéciale qui touche tous les ennemis")
	egal(DonneesCompagnons.creer("Inconnu"), null, "Un compagnon inconnu doit renvoyer null")


# 2. Fiches (_montrer_equipe) : grande pour le joueur actif, réduite pour l'autre, dans l'ordre des personnages à l'écran (#47), sans se toucher.
func test_fiches_equipe() -> void:
	Bestiaire.reinitialiser()                                             # Remet le bestiaire à zéro.
	var heros := Combattant.heros_de_test()                               # Crée le héros.
	var lysa := DonneesCompagnons.creer("Lysa")                           # Crée Lysa.
	var e := _ecran([heros, lysa] as Array[Combattant], [Combattant.ennemi("gobelin")] as Array[Combattant], Callable())
	verifier(not e.fiches[heros].reduite, "Au début la fiche du héros est grande")
	verifier(e.fiches[lysa].reduite, "Au début la fiche de Lysa est réduite")
	verifier(e.visuels[lysa].place.y < e.visuels[heros].place.y, "Lysa est plus haut que le héros à l'écran")
	var bas_lysa_1: float = e.fiches[lysa].position.y + e.fiches[lysa].size.y   # Bas de la fiche de Lysa.
	verifier(bas_lysa_1 < e.fiches[heros].position.y, "La fiche de Lysa doit être au-dessus de celle du héros, sans se toucher (début)")
	e._montrer_equipe(lysa)                                               # Passe le tour visuel à Lysa.
	verifier(e.fiches[heros].reduite, "Après _montrer_equipe(lysa), la fiche du héros est réduite")
	verifier(not e.fiches[lysa].reduite, "Après _montrer_equipe(lysa), la fiche de Lysa est grande")
	var bas_lysa_2: float = e.fiches[lysa].position.y + e.fiches[lysa].size.y   # Bas de la fiche de Lysa.
	verifier(bas_lysa_2 < e.fiches[heros].position.y, "La fiche de Lysa reste au-dessus, sans se toucher (tour de Lysa)")


# 3. Seul contre un loup : pas de mode stratégie ni de garde.
func test_seul_sans_strategie_ni_garde() -> void:
	Bestiaire.reinitialiser()                                             # Remet le bestiaire à zéro.
	var heros := Combattant.heros_de_test()                               # Crée le héros seul.
	var loup := Combattant.ennemi("loup")                                 # Crée un loup.
	var e := _ecran([heros] as Array[Combattant], [loup] as Array[Combattant], Callable())
	verifier(not e.strategie, "En solo, strategie doit être faux")       # Pas de stratégie en solo.
	egal(loup.garde_max, 0, "En solo, garde_max du loup doit valoir 0")   # Pas de garde en solo.


# 4. Garde (_toucher_la_garde) : épée neutre ne retire rien, perçante -1, feu -1, puis sonné à zéro.
func test_garde_et_brise_garde() -> void:
	Bestiaire.reinitialiser()                                             # Remet le bestiaire à zéro.
	var heros := Combattant.heros_de_test()                               # Crée le héros.
	var lysa := DonneesCompagnons.creer("Lysa")                           # Crée Lysa.
	var gobelin := Combattant.ennemi("gobelin")                           # Crée un gobelin (Plante).
	var e := _ecran([heros, lysa] as Array[Combattant], [gobelin] as Array[Combattant], Callable())
	var garde_init := gobelin.garde                                       # Mémorise la garde de départ.
	verifier(garde_init > 0, "Le gobelin à deux doit avoir une garde > 0")
	var epee: Attaque = heros.attaques[0]                                 # Coup d'épée (Neutre).
	var r_epee := EcranCombat.calculer_degats(heros, gobelin, epee, TIRAGE_NORMAL)
	e._toucher_la_garde(gobelin, r_epee, epee)                            # Applique sur la garde.
	egal(gobelin.garde, garde_init, "Coup d'épée sur un gobelin ne retire rien")
	var percante: Attaque = lysa.attaques[1]                              # Flèche perçante (brise_garde = 1).
	var r_perc := EcranCombat.calculer_degats(lysa, gobelin, percante, TIRAGE_NORMAL)
	e._toucher_la_garde(gobelin, r_perc, percante)                        # Retire 1 bouclier.
	egal(gobelin.garde, garde_init - 1, "Flèche perçante retire 1 bouclier")
	var feu: Attaque = lysa.attaques[2]                                   # Flèche de feu (Feu ×2 sur Plante).
	var r_feu := EcranCombat.calculer_degats(lysa, gobelin, feu, TIRAGE_NORMAL)
	gobelin.prepare = gobelin.attaques[0]                                 # Simule un gros coup en préparation avant de briser la garde.
	e._toucher_la_garde(gobelin, r_feu, feu)                              # Retire 1 bouclier.
	egal(gobelin.garde, maxi(0, garde_init - 2), "Flèche de feu retire 1 bouclier")
	while gobelin.garde > 0:                                              # Descend la garde à zéro si besoin.
		e._toucher_la_garde(gobelin, r_perc, percante)
	egal(gobelin.garde, 0, "La garde doit être à zéro")
	verifier(gobelin.sonne, "À garde zéro, sonne doit être vrai")
	egal(gobelin.prepare, null, "À garde zéro, prepare doit redevenir null")


# 5. Sonné : dégâts × 1,5, _action_ennemie renvoie "sonne", puis _executer remet debout et garde pleine.
func test_etat_sonne() -> void:
	Bestiaire.reinitialiser()                                             # Remet le bestiaire à zéro.
	var heros := Combattant.heros_de_test()                               # Crée le héros.
	var lysa := DonneesCompagnons.creer("Lysa")                           # Crée Lysa.
	var gobelin := Combattant.ennemi("gobelin")                           # Crée un gobelin.
	var e := _ecran([heros, lysa] as Array[Combattant], [gobelin] as Array[Combattant], Callable())
	var normal: int = EcranCombat.calculer_degats(heros, gobelin, heros.attaques[0], TIRAGE_NORMAL)["degats"]
	gobelin.sonne = true                                                  # Met le gobelin en état sonné.
	var sonne_degats: int = EcranCombat.calculer_degats(heros, gobelin, heros.attaques[0], TIRAGE_NORMAL)["degats"]
	verifier(absi(sonne_degats - roundi(normal * 1.5)) <= 1, "Sonné doit multiplier les dégâts par 1,5 (%d → %d)" % [normal, sonne_degats])   # (à 1 près : l'arrondi se fait à la fin)
	var act := e._action_ennemie(gobelin)                                 # Demande l'action ennemie.
	egal(act.get("type", ""), "sonne", "_action_ennemie doit renvoyer sonne")
	gobelin.garde = 0                                                     # Garde vide avant exécution.
	await e._executer(gobelin, act)                                       # Exécute le tour sonné.
	verifier(not gobelin.sonne, "Après _executer, sonne doit redevenir faux")
	egal(gobelin.garde, gobelin.garde_max, "Après _executer, la garde doit être pleine")


# 6. Gros coup : au 3e appel "preparer", puissance double, signe visible, puis attaque lancée et prepare null.
func test_gros_coup_ennemi() -> void:
	Bestiaire.reinitialiser()                                             # Remet le bestiaire à zéro.
	var heros := Combattant.heros_de_test()                               # Crée le héros.
	var lysa := DonneesCompagnons.creer("Lysa")                           # Crée Lysa.
	var gobelin := Combattant.ennemi("gobelin")                           # Crée un gobelin seul.
	var e := _ecran([heros, lysa] as Array[Combattant], [gobelin] as Array[Combattant], Callable())
	var max_puissance := 0                                                # Cherche la puissance maximale.
	for a in gobelin.attaques:
		max_puissance = maxi(max_puissance, a.puissance)
	e._action_ennemie(gobelin)                                            # 1er appel.
	e._action_ennemie(gobelin)                                            # 2e appel.
	var a3 := e._action_ennemie(gobelin)                                  # 3e appel : doit préparer.
	egal(a3.get("type", ""), "preparer", "Au 3e appel, l'ennemi doit préparer")
	await e._executer(gobelin, a3)                                        # Exécute la préparation.
	verifier(gobelin.prepare != null, "prepare ne doit pas être null après préparation")
	if gobelin.prepare != null:
		egal(gobelin.prepare.puissance, max_puissance * 2, "prepare doit avoir une puissance double de la plus forte")
	verifier(e.signes.has(gobelin) and e.signes[gobelin].visible, "signes[ennemi].visible doit être vrai")
	var a4 := e._action_ennemie(gobelin)                                  # Appel suivant : lance le gros coup.
	egal(a4.get("type", ""), "attaque", "L'appel suivant doit renvoyer une attaque")
	egal(a4["attaque"].puissance, max_puissance * 2, "L'attaque lancée doit être le gros coup préparé")
	egal(gobelin.prepare, null, "prepare doit redevenir null après le lancement")


# 7. Faiblesse cachée : masquée pendant la visée avant découverte, affichée après, et sauvegardée dans Progression.
func test_faiblesse_cachee_et_bestiaire() -> void:
	Bestiaire.reinitialiser()                                             # Remet le bestiaire à zéro.
	var heros := Combattant.heros_de_test()                               # Crée le héros.
	var lysa := DonneesCompagnons.creer("Lysa")                           # Crée Lysa.
	var g1 := Combattant.ennemi("gobelin")                                # Premier gobelin.
	var g2 := Combattant.ennemi("gobelin")                                # Deuxième gobelin.
	var e := _ecran([heros, lysa] as Array[Combattant], [g1, g2] as Array[Combattant], Callable())
	e.combattant_menu = lysa                                              # Lysa vise.
	e.type_ouvert = "Sorts"                                               # Type ouvert pour la visée.
	e._choisir_cible(lysa, lysa.attaques[2])                              # Vise avec Flèche de feu.
	verifier(not ("Super efficace" in e.bandeau.message.text), "Avant découverte, le message ne doit pas dire Super efficace")
	Bestiaire.noter("gobelin", Elements.FEU)                              # Découvre la faiblesse Feu du gobelin.
	e._afficher_visee()                                                   # Rafraîchit l'affichage de visée.
	verifier("Super efficace" in e.bandeau.message.text, "Après découverte, le message doit dire Super efficace")
	var donnees := Bestiaire.vers_donnees()                               # Exporte le bestiaire.
	Bestiaire.reinitialiser()                                             # Vide le bestiaire.
	verifier(not Bestiaire.connait("gobelin", Elements.FEU), "Après réinitialisation, la faiblesse est oubliée")
	Bestiaire.depuis_donnees(donnees)                                     # Recharge le bestiaire.
	verifier(Bestiaire.connait("gobelin", Elements.FEU), "depuis_donnees doit restaurer ce qui est découvert")
	verifier(Progression.vers_donnees().has("bestiaire"), "Progression.vers_donnees doit contenir la clé bestiaire")


# 8. Pluie de feu sur 3 gobelins : tous blessés et brûlés 2 tours, puis l'effet disparaît après 2 fins de tour.
func test_pluie_de_feu_et_brulure() -> void:
	Bestiaire.reinitialiser()                                             # Remet le bestiaire à zéro.
	var heros := Combattant.heros_de_test()                               # Crée le héros.
	var lysa := DonneesCompagnons.creer("Lysa")                           # Crée Lysa.
	var g1 := Combattant.ennemi("gobelin")                                # Gobelin 1.
	var g2 := Combattant.ennemi("gobelin")                                # Gobelin 2.
	var g3 := Combattant.ennemi("gobelin")                                # Gobelin 3.
	var gobelins := [g1, g2, g3]
	var pv_avant := gobelins.map(func(g): return g.pv)                    # PV avant l'attaque.
	var e := _ecran([heros, lysa] as Array[Combattant], [g1, g2, g3] as Array[Combattant], Callable())
	await e._attaquer_plusieurs(lysa, lysa.attaques[5], e.ennemis)                      # Lance Pluie de feu.
	for i in 3:
		verifier(gobelins[i].pv < pv_avant[i], "Le gobelin %d doit perdre des PV" % i)
		egal(gobelins[i].effets.get("brulure", 0), 2, "Le gobelin %d doit avoir brulure == 2" % i)
	for g in gobelins:
		await e._effets_fin_de_tour(g)                                    # 1re fin de tour.
	for g in gobelins:
		await e._effets_fin_de_tour(g)                                    # 2e fin de tour.
	for i in 3:
		verifier(not gobelins[i].effets.has("brulure"), "Après 2 fins de tour, la brûlure doit disparaître")


# 9. Lysa à terre : etat() et potion de relève.
func test_lysa_a_terre_et_potion_releve() -> void:
	Bestiaire.reinitialiser()                                             # Remet le bestiaire à zéro.
	var heros := Combattant.heros_de_test()                               # Crée le héros.
	var lysa := DonneesCompagnons.creer("Lysa")                           # Crée Lysa.
	var gobelin := Combattant.ennemi("gobelin")                           # Crée un gobelin.
	lysa.pv = 0                                                           # Lysa tombe à terre.
	egal(EcranCombat.etat([heros, lysa], [gobelin]), "", "Tant que le héros est debout, etat() renvoie vide")
	heros.pv = 0                                                          # Le héros tombe aussi.
	egal(EcranCombat.etat([heros, lysa], [gobelin]), "defaite", "Quand les deux sont à terre, etat() renvoie defaite")
	heros.pv = heros.pv_max                                               # Remet le héros debout pour le test d'action.
	var e := _ecran([heros, lysa] as Array[Combattant], [gobelin] as Array[Combattant], Callable())
	e.releves = 1                                                         # Donne 1 potion de relève.
	await e._executer(heros, {"type": "objet", "objet": "potion_releve", "cible": lysa})
	egal(lysa.pv, 20, "La potion de relève doit relever Lysa avec 20 PV")
	egal(e.releves, 0, "Utiliser une potion de relève doit retirer 1 de releves")


# 10. Menu Objets (_objets) à deux : Potion de relève grisée si tous debout, active si Lysa est à terre.
func test_menu_objets_potion_releve() -> void:
	Bestiaire.reinitialiser()                                             # Remet le bestiaire à zéro.
	var heros := Combattant.heros_de_test()                               # Crée le héros.
	var lysa := DonneesCompagnons.creer("Lysa")                           # Crée Lysa.
	var e := _ecran([heros, lysa] as Array[Combattant], [Combattant.ennemi("gobelin")] as Array[Combattant], Callable())
	e.releves = 1                                                         # Donne 1 potion de relève.
	e.combattant_menu = heros                                             # Le héros ouvre le menu.
	e._objets()                                                           # Ouvre le menu Objets.
	var trouves_1 := e.boutons.filter(func(b): return "Potion de relève" in b.text)
	egal(trouves_1.size(), 1, "Le menu Objets doit afficher Potion de relève")
	if not trouves_1.is_empty():
		verifier(trouves_1[0].disabled, "Potion de relève doit être grisée si personne n'est à terre")
	e._objets()                                                           # Referme le menu Objets (#44).
	egal(e.type_ouvert, "", "Un 2e Tab doit refermer les objets")
	lysa.pv = 0                                                           # Met Lysa à terre.
	e._objets()                                                           # Réouvre le menu Objets.
	var trouves_2 := e.boutons.filter(func(b): return "Potion de relève" in b.text)
	if not trouves_2.is_empty():
		verifier(not trouves_2[0].disabled, "Potion de relève doit être active si Lysa est à terre")


# 10 bis. À deux (#42) : Q et D changent celui qui reçoit la potion ; la relève va à celui qui est à terre.
func test_objets_receveur() -> void:
	Bestiaire.reinitialiser()                                             # Remet le bestiaire à zéro.
	var heros := Combattant.heros_de_test()                               # Crée le héros.
	heros.nom = "Aya"                                                     # (Un nom choisi par le joueur.)
	var lysa := DonneesCompagnons.creer("Lysa")                           # Crée Lysa.
	var e := _ecran([heros, lysa] as Array[Combattant], [Combattant.ennemi("gobelin")] as Array[Combattant], Callable())
	var recu := []                                                        # Les actions envoyées par le menu.
	e.action_choisie.connect(func(a): recu.append(a))
	e._menu_principal(lysa)                                               # C'est Lysa qui joue...
	e._objets()
	egal(e.cibles[e.cible], lysa, "La potion est d'abord pour celui qui joue")
	e._input(_appui(KEY_D))                                               # ... D : pour l'autre.
	egal(e.cibles[e.cible], heros, "D change celui qui reçoit la potion")
	var textes: Array = e.bandeau.cases.find_children("*", "Label", true, false).map(func(l): return l.text)
	verifier("Aya" in textes, "Le milieu montre le nom du héros : %s" % [textes])
	verifier(e.curseur.visible, "La flèche montre qui reçoit la potion")
	e._input(_appui(KEY_E))                                               # E : la potion part.
	verifier(recu.size() == 1 and recu[0]["cible"] == heros and recu[0]["objet"] == EcranCombat.POTION, "La potion va à la personne montrée")
	lysa.pv = 0                                                           # Lysa à terre :
	e.releves = 1
	e._menu_principal(heros)
	e._objets()
	e._focus(1)                                                           # ... la potion de relève est pour elle.
	egal(e.cibles[e.cible], lysa, "La potion de relève va à celui qui est à terre")
	e._objets()                                                           # On referme :
	verifier(not e.curseur.visible, "La flèche disparaît quand on ferme les objets")


# Un appui sur une touche.
func _appui(touche: Key) -> InputEventKey:
	var a := InputEventKey.new()
	a.physical_keycode = touche
	a.pressed = true
	return a


# 11. EcranCombat.pv_apres_combat : 20 si à 0 PV, sinon les PV actuels.
func test_pv_apres_combat() -> void:
	Bestiaire.reinitialiser()                                             # Remet le bestiaire à zéro.
	var lysa := DonneesCompagnons.creer("Lysa")                           # Crée Lysa.
	lysa.pv = 37                                                          # Lysa blessée mais debout.
	egal(EcranCombat.pv_apres_combat(lysa), 37, "Debout, pv_apres_combat renvoie ses PV actuels")
	lysa.pv = 0                                                           # Lysa à terre.
	egal(EcranCombat.pv_apres_combat(lysa), 20, "À 0 PV, pv_apres_combat renvoie 20")


# 12. Vrai combat depuis la carte bac_a_sable_compagnons.tscn contre ["slime"].
func test_combat_depuis_carte_avec_et_sans_lysa() -> void:
	Bestiaire.reinitialiser()                                             # Remet le bestiaire à zéro.
	var monde := Monde.new()                                              # Crée le monde de jeu.
	lanceur.add_child(monde)                                              # L'ajoute au lanceur.
	monde.demarrer(BAC_COMPAGNONS, Vector2i(1, 11), Vector2i.RIGHT, HEROS)
	await arbre().process_frame                                           # Laisse la scène s'initialiser.
	egal(EcranCombat.compagnons_presents(monde.zone).size(), 2, "Lysa et Sept qui suivent doivent être présentes pour le combat")
	monde.zone.sept.attendre()                                            # Sept attend : on se bat à deux.
	egal(EcranCombat.compagnons_presents(monde.zone).size(), 1, "Lysa seule doit rester pour le combat")
	var pv_vus := [0, 0]                                                  # PV max du slime : à deux, puis seul.
	var allies_vus_1 := [0]                                               # Capture le nombre d'alliés dans l'écran.
	var gagner_1 := func(e: EcranCombat, c: Combattant):                  # Frappe fort et note la taille de l'équipe.
		allies_vus_1[0] = e.allies.size()
		pv_vus[0] = e.ennemis[0].pv_max                                   # (À deux, l'ennemi a plus de PV.)
		c.force = 999
		return _frapper(e, c)
	var fin_1: String = await EcranCombat.lancer(monde, ["slime"], {"rapide": true, "choix_auto": gagner_1})
	await arbre().process_frame
	egal(fin_1, "victoire", "Le combat avec Lysa contre un slime doit être gagné")
	egal(allies_vus_1[0], 2, "L'écran de combat avec Lysa doit avoir 2 alliés")
	monde.zone.lysa.attendre()                                            # Demande à Lysa d'attendre.
	egal(EcranCombat.compagnons_presents(monde.zone).size(), 0, "Si Lysa attend, compagnons_presents doit être vide")
	var allies_vus_2 := [0]                                               # Capture le nombre d'alliés sans Lysa.
	var gagner_2 := func(e: EcranCombat, c: Combattant):
		allies_vus_2[0] = e.allies.size()
		pv_vus[1] = e.ennemis[0].pv_max
		c.force = 999
		return _frapper(e, c)
	var fin_2: String = await EcranCombat.lancer(monde, ["slime"], {"rapide": true, "choix_auto": gagner_2})
	await arbre().process_frame
	egal(fin_2, "victoire", "Le combat sans Lysa contre un slime doit être gagné")
	egal(allies_vus_2[0], 1, "Sans Lysa, l'écran de combat doit avoir 1 allié")
	egal(pv_vus, [40, 20], "Le slime doit avoir × 2 PV à deux, et ses PV normaux contre un héros seul")


# 13. L'équipement porté par le héros ne s'affiche jamais sur Lysa, et elle a son arc (pas l'épée).
func test_equipement_du_heros_pas_sur_lysa() -> void:
	var heros := Combattant.heros_de_test()                               # Crée le héros.
	var lysa := DonneesCompagnons.creer("Lysa")                           # Crée Lysa.
	var e := _ecran([heros, lysa] as Array[Combattant], [Combattant.ennemi("gobelin")] as Array[Combattant], Callable())
	verifier(e.visuels[heros].corps._est_heros(), "Le héros porte son équipement en combat")
	verifier(not e.visuels[lysa].corps._est_heros(), "Lysa ne doit pas porter l'équipement du héros")
	e.visuels[lysa].jouer("attaque", false)                               # Elle tire...
	verifier(e.visuels[lysa].epee_devant.visible and "arc" in e.visuels[lysa].epee_devant.texture.resource_path, "Lysa doit tirer avec son arc")


# Les compagnons gagnent la même XP que le héros (16/12), et leur progression est sauvegardée.
func test_lysa_gagne_de_l_xp() -> void:
	var avant := Progression.vers_donnees()                               # La vraie progression, remise à la fin.
	Progression.reinitialiser()
	Progression.gagner_xp(20)                                             # Le héros est au niveau 2.
	egal(DonneesCompagnons.creer("Lysa").niveau, 2, "Lysa arrive au niveau du héros")
	var p := Progression.progres("Lysa", 60)                              # La marche 2 → 3 coûte 50 XP.
	egal([p["niveau_avant"], p["xp_avant"], p["niveau"], p["xp"]], [2, 0, 3, 10], "L'XP de Lysa est fausse")
	egal([Progression.niveau, Progression.xp], [2, 0], "L'XP de Lysa ne doit pas aller au héros")
	var sauve := Progression.vers_donnees()
	Progression.reinitialiser()
	Progression.depuis_donnees(sauve)
	egal([Progression.compagnon("Lysa")["niveau"], Progression.compagnon("Lysa")["xp"], Progression.valeur_de("Lysa", "agilite")], [3, 10, 14], "La progression de Lysa n'est pas sauvegardée")
	var h := Progression.progres("", 50)                                  # Le héros : même calcul, et ses 3 points.
	egal([h["niveau_avant"], h["niveau"], Progression.points], [2, 3, 6], "La progression du héros est fausse")
	Progression.depuis_donnees(avant)
