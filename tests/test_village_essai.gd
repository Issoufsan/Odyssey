# test_village_essai.gd : les TOUCHES DE TEST (F1, F2, F12) et le VILLAGE D'ESSAI (jeu/essai/village_essai.gd).
# Décision du 2026-12-06 : F1 = le vrai jeu (Valcreux), F2 = le village d'essai, F12 = +2 heures.
# Du village, on marche vers chaque bac à sable (et chaque bac à sable ramène au village) ;
# l'Atelier du créateur ouvre le créateur (le panneau « Taille du texte » a été retiré le 08/12) ;
# le panneau d'accueil liste toutes les zones, le panneau de direction montre la bonne direction.

extends TestBase                                                        # La base des tests (verifier, egal...).

const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"  # Le dessin du héros.
const VILLAGE := VillageEssai.CHEMIN                                     # Le village d'essai.
const FLECHES := {"↑": Vector2i.UP, "←": Vector2i.LEFT, "→": Vector2i.RIGHT, "↓": Vector2i.DOWN}   # Flèche -> direction.


# Attend (en vraies images) qu'une condition devienne vraie, au plus "secondes".
func _attendre(condition: Callable, secondes := 4.0) -> bool:
	var fin := Time.get_ticks_msec() + int(secondes * 1000)   # L'heure limite.
	while Time.get_ticks_msec() < fin:                        # Tant qu'on a le temps...
		if condition.call():                                  # ... c'est bon ?
			return true
		await arbre().process_frame                           # ... sinon, image suivante.
	return condition.call()                                   # Dernier essai.


# Un monde avec le héros dans le village d'essai, sur une case donnée.
func _monde(c := VillageEssai.DEPART, regard := VillageEssai.DEPART_REGARD) -> Monde:
	var monde := Monde.new()                                  # Le monde...
	lanceur.add_child(monde)                                  # (ajouté au jeu)
	monde.demarrer(VILLAGE, c, regard, HEROS)                 # ... avec le héros dans le village.
	return monde


# Simule l'appui d'une touche du clavier sur la scène du jeu.
func _touche(jeu: Node, touche: Key) -> void:
	var appui := InputEventKey.new()                          # Un appui de touche...
	appui.keycode = touche                                    # ... sur cette touche...
	appui.pressed = true                                      # ... enfoncée.
	jeu._unhandled_input(appui)                               # Le jeu le reçoit.


# Le chemin de la carte affichée (ex : "res://jeu/essai/village_essai.tscn").
func _carte(monde: Monde) -> String:
	return monde.zone.scene_file_path


# ------------------------------------------------------------------ TOUCHES F1, F2, F12

# F2 = le village d'essai ; F1 = le vrai jeu (Valcreux) ; F12 = +2 heures.
func test_touches_f1_f2_f12() -> void:
	var sauve := [Horloge.heure, Horloge.jour, Horloge.en_pause]   # L'horloge d'avant le test.
	Horloge.en_pause = true                                   # (arrêtée : seule F12 la fait avancer)
	var jeu: Node = load("res://jeu/jeu.tscn").instantiate()  # La vraie scène de départ du jeu...
	jeu.menu_au_demarrage = false                             # (sans le menu de départ : test_menu_depart s'en occupe)
	lanceur.add_child(jeu)                                    # ... qui démarre à Valcreux.
	var monde: Monde = jeu.get_node("Monde")                  # Son monde.
	egal(_carte(monde), "res://jeu/cartes/valcreux/valcreux.tscn", "Le jeu ne démarre pas à Valcreux")
	_touche(jeu, KEY_F2)                                      # F2...
	var ok: bool = await _attendre(func(): return _carte(monde) == VILLAGE and not monde.en_voyage)
	verifier(ok, "F2 ne mène pas au village d'essai (carte : %s)" % _carte(monde))
	egal(monde.heros.case, VillageEssai.DEPART, "F2 : mauvaise case d'arrivée dans le village")
	_touche(jeu, KEY_F1)                                      # F1...
	ok = await _attendre(func(): return _carte(monde) == "res://jeu/cartes/valcreux/valcreux.tscn" and not monde.en_voyage)
	verifier(ok, "F1 ne mène pas au vrai jeu (Valcreux) (carte : %s)" % _carte(monde))
	Horloge.regler(10.0)                                      # 10 h...
	_touche(jeu, KEY_F12)                                     # ... F12...
	verifier(is_equal_approx(Horloge.heure, 12.0), "F12 n'avance pas l'heure de 2 h (heure : %s)" % Horloge.heure)
	var zone_avant := monde.zone                              # F12 ne doit pas changer de carte.
	await arbre().process_frame
	verifier(monde.zone == zone_avant and not monde.en_voyage, "F12 ne doit pas faire voyager")
	Horloge.heure = sauve[0]                                  # On rend l'horloge comme avant.
	Horloge.jour = sauve[1]
	Horloge.en_pause = sauve[2]


# ------------------------------------------------------------------ SORTIES : ALLER ET RETOUR

# Demande du 08/12 : le panneau d'accueil ouvre « Se rendre » (tous les bacs à sable) ; choisir un lieu y emmène.
func test_voyager_vers_un_bac_a_sable() -> void:
	var monde := _monde()                                     # Le héros arrive comme avec F2, devant le panneau.
	egal(monde.heros.verbe_action(monde.heros.cible_devant()), "Se rendre", "Le panneau d'accueil ne propose pas « [E] Se rendre »")
	verifier(monde.heros.interagir(), "E ne fait rien devant le panneau d'accueil")
	var f := arbre().get_first_node_in_group("fenetre_voyage") as FenetreVoyage
	verifier(f != null, "La fenêtre « Se rendre » ne s'ouvre pas")
	if f == null:
		monde.free()
		return
	egal(f.lieux.size(), TerminalDev.BACS.size(), "La fenêtre ne montre pas tous les bacs à sable")
	for i in f.lieux.size():                                  # On choisit « Pousser et porter »...
		if f.lieux[i][1] == "pousser":
			f.choix = i
	f.partir()                                                # ... et on part.
	var ok: bool = await _attendre(func(): return _carte(monde) == TerminalDev.BACS["pousser"][0] and not monde.en_voyage)
	verifier(ok, "« Se rendre » n'emmène pas au bac à sable choisi (carte : %s)" % _carte(monde))
	verifier(not arbre().paused, "Le jeu reste en pause après le voyage")
	monde.free()


# Rapport du 08/12 (village trop chargé) : les essais finis n'ont plus de sortie au village (touches F5-F10 à la place).
func test_essais_finis_retires_du_village() -> void:
	var z: VillageEssai = load(VILLAGE).instantiate()
	lanceur.add_child(z)
	for nom in ["VersHoraires", "VersScenes", "VersEmotes", "VersMeteo", "VersSauvegarde", "VersDialogues"]:
		verifier(z.get_node_or_null(nom) == null, "La sortie « %s » est revenue au village d'essai" % nom)
	verifier(z.get_children().filter(func(n): return n is Sortie).size() <= 6, "Le village d'essai a de nouveau trop de sorties")
	z.free()

# Chaque sortie du village mène au BON bac à sable, et ce bac à sable a une sortie qui ramène au village,
# juste à côté de la sortie d'où l'on vient (jamais dessus).
func test_chaque_sortie_aller_et_retour() -> void:
	var attendus := {                                         # nom de la sortie -> [bac à sable, case de retour au village].
		"VersBacASable": [VillageEssai.BAC, VillageEssai.RETOUR_BAC],
		"VersBoutique": [VillageEssai.BOUTIQUE, VillageEssai.RETOUR_BOUTIQUE],
	}
	for nom in attendus:                                      # Chaque sortie...
		var monde := _monde()                                 # Un monde neuf, dans le village.
		var sortie := monde.zone.get_node_or_null(nom) as Sortie   # ... la sortie du village.
		verifier(sortie != null, "Le village n'a pas de sortie « %s »" % nom)
		if sortie == null:
			monde.free()
			continue
		var cible: String = attendus[nom][0]                  # Le bac à sable attendu.
		var bord := sortie.cases.position                     # Une case de la sortie : le héros s'y met.
		monde.heros.quitter_zone()                            # (on le déplace)
		monde.heros.entrer_dans(monde.zone, bord, Vector2i.UP)
		monde.heros._maj_indice()                             # Le bandeau doit dire où l'on va.
		verifier(sortie.nom_destination in monde.texte_du_bandeau.text, "%s : le bandeau ne dit pas « %s » (%s)" % [nom, sortie.nom_destination, monde.texte_du_bandeau.text])
		verifier(monde.heros.interagir(), "%s : E ne fait rien sur la sortie" % nom)
		var ok: bool = await _attendre(func(): return _carte(monde) == cible and not monde.en_voyage)
		verifier(ok, "%s : on n'arrive pas dans %s (carte : %s)" % [nom, cible.get_file(), _carte(monde)])
		if not ok:
			monde.free()
			continue
		var retour: Sortie = null                             # La sortie du bac à sable vers le village.
		for s in monde.zone.get_children():
			if s is Sortie and s.zone_cible == VILLAGE:
				retour = s
		verifier(retour != null, "%s n'a pas de sortie vers le village d'essai" % cible.get_file())
		if retour == null:
			monde.free()
			continue
		monde.heros.quitter_zone()                            # Le héros va sur la sortie de retour...
		monde.heros.entrer_dans(monde.zone, retour.cases.position, Vector2i.LEFT)
		verifier(monde.heros.interagir(), "%s : E ne fait rien sur la sortie de retour" % cible.get_file())
		ok = await _attendre(func(): return _carte(monde) == VILLAGE and not monde.en_voyage)
		verifier(ok, "%s : la sortie de retour ne ramène pas au village" % cible.get_file())
		egal(monde.heros.case, attendus[nom][1], "%s : on ne revient pas à côté de la sortie « %s »" % [cible.get_file(), nom])
		var pres := monde.zone.get_node(nom) as Sortie        # La sortie d'où l'on vient (dans le nouveau village).
		var ecart := pres.cases.grow(1).has_point(monde.heros.case) and not pres.contient(monde.heros.case)
		verifier(ecart, "%s : retour en %s, pas juste à côté de la sortie %s" % [cible.get_file(), monde.heros.case, pres.cases])
		monde.free()                                          # Monde suivant.


# On arrive dans chaque bac à sable sur une case libre, en marchant tout de suite vers l'intérieur.
func test_arrivees_libres_dans_les_bacs_a_sable() -> void:
	for info in VillageEssai.SORTIES:                         # Chaque bac à sable...
		var z: Zone = load(info[2]).instantiate()             # ... chargé...
		lanceur.add_child(z)
		var arrivee: Vector2i = info[3]                       # ... sa case d'arrivée...
		verifier(z.est_libre(arrivee), "%s : la case d'arrivée %s est prise" % [info[2].get_file(), arrivee])
		verifier(z.est_libre(arrivee + Vector2i.RIGHT), "%s : on ne peut pas avancer en arrivant" % info[2].get_file())
		z.free()


# ------------------------------------------------------------------ ATELIER ET TAILLE DU TEXTE

# Devant la porte de l'Atelier du créateur : le bandeau le nomme, E ouvre le créateur (jeu en pause),
# « Retour » le ferme et le jeu reprend.
func test_atelier_ouvre_le_createur() -> void:
	var village: VillageEssai = load(VILLAGE).instantiate()  # Un village, pour lire la place de la porte...
	lanceur.add_child(village)                                # (posé dans le jeu : il se construit)
	var devant := village.atelier.case_porte()                # ... la case devant la porte.
	village.free()                                            # (rangé)
	var monde := _monde(devant, Vector2i.UP)                  # Le héros devant la porte, face à elle.
	monde.heros._maj_indice()
	verifier(VillageEssai.NOM_ATELIER in monde.texte_du_bandeau.text, "Le bandeau ne dit pas « Atelier du créateur » (%s)" % monde.texte_du_bandeau.text)
	egal(monde.heros.verbe_action(monde.heros.cible_devant()), "Entrer", "Le verbe devant l'atelier")
	verifier(monde.heros.interagir(), "E ne fait rien devant l'atelier")
	var createur := monde.get_children().filter(func(n): return n is CreateurPersonnage)   # Le créateur ouvert.
	egal(createur.size(), 1, "L'atelier n'ouvre pas le créateur de personnage")
	verifier(arbre().paused, "Le jeu n'est pas en pause derrière le créateur")
	verifier(not monde.bandeau.is_visible_in_tree(), "Le bandeau « Atelier du créateur » passe par-dessus le créateur")
	verifier(not monde.hud.is_visible_in_tree(), "Les cœurs passent par-dessus le créateur")
	if createur.size() == 1:
		createur[0].annule.emit()                             # « Retour »...
		createur[0].free()
	verifier(not arbre().paused, "Le jeu reste en pause après « Retour »")
	verifier(monde.hud.is_visible_in_tree(), "Les cœurs ne reviennent pas après « Retour »")
	arbre().paused = false                                    # (sécurité pour les tests suivants)
	egal(_carte(monde), VILLAGE, "On a quitté le village")


# Le panneau « Taille du texte » a été retiré (rapport du 08/12 : village trop chargé ; le réglage est dans Échap > Réglages).
func test_plus_de_panneau_taille_du_texte() -> void:
	var z: VillageEssai = load(VILLAGE).instantiate()
	lanceur.add_child(z)
	verifier(z.get_node_or_null("PanneauTailleTexte") == null, "Le panneau « Taille du texte » est revenu au village d'essai")
	z.free()


# ------------------------------------------------------------------ PANNEAUX

# Le panneau d'accueil cite chaque zone (les bacs à sable et l'atelier) ; le héros arrive devant.
func test_panneau_accueil() -> void:
	var monde := _monde()                                     # Le héros arrive comme avec F2.
	var cible := monde.heros.cible_devant()                   # Ce qu'il a devant lui.
	verifier(cible != null and cible.name == "PanneauAccueil", "En arrivant (F2), le héros n'est pas devant le panneau d'accueil")
	var village := monde.zone as VillageEssai                 # Le village.
	var texte := village.panneau_accueil.texte()              # Le texte du panneau.
	for s in village.get_children().filter(func(n): return n is Sortie):   # Chaque sortie...
		verifier(s.nom_destination in texte, "Le panneau d'accueil ne cite pas « %s »" % s.nom_destination)
	for nom in [VillageEssai.NOM_ATELIER]:                                 # ... et le lieu (l'atelier).
		verifier(nom in texte, "Le panneau d'accueil ne cite pas « %s »" % nom)


# Le panneau de direction : chaque flèche pointe vers le bon endroit, et tout y est (4 sorties + 2 lieux).
func test_panneau_direction_juste() -> void:
	var z: VillageEssai = load(VILLAGE).instantiate()         # Le village...
	lanceur.add_child(z)
	var p := z.panneau_direction                              # ... son panneau de direction.
	verifier(p != null, "Pas de panneau de direction")
	if p == null:
		return
	var endroits := {}                                        # nom -> position, lus sur la VRAIE carte.
	for s in z.get_children().filter(func(n): return n is Sortie):
		endroits[s.nom_destination] = Vector2(s.cases.position) + Vector2(s.cases.size - Vector2i.ONE) / 2.0
	endroits[VillageEssai.NOM_ATELIER] = Vector2(z.atelier.case_de_la_porte())
	var ici := Vector2(p.case_ancrage())                      # La case du panneau.
	var vus := {}                                             # Les noms vus sur le panneau.
	for ligne in p.texte().split("\n"):                       # Chaque ligne...
		var fleche := ligne.substr(0, 1)                      # ... sa flèche...
		verifier(FLECHES.has(fleche), "Ligne sans flèche : « %s »" % ligne)
		if not FLECHES.has(fleche):
			continue
		var sens: Vector2i = FLECHES[fleche]
		for nom: String in ligne.substr(2).split(", "):       # ... et chaque endroit de la ligne.
			vus[nom] = true
			verifier(endroits.has(nom), "« %s » n'existe pas dans le village" % nom)
			if not endroits.has(nom):
				continue
			var ecart: Vector2 = endroits[nom] - ici          # Où il est vraiment.
			var le_long := ecart.x * sens.x + ecart.y * sens.y                 # L'écart dans le sens de la flèche...
			var de_cote := absf(ecart.x * sens.y) + absf(ecart.y * sens.x)     # ... doit être plus grand que l'écart de côté.
			verifier(le_long > 0 and le_long >= de_cote, "« %s %s » pointe du mauvais côté (écart %s)" % [fleche, nom, ecart])
	for nom in endroits:                                      # Tout est sur le panneau.
		verifier(vus.has(nom), "Le panneau de direction n'indique pas « %s »" % nom)
	z.free()


# ------------------------------------------------------------------ PERSONNAGES CHOISIS (Jin A, Lysa C, Sept AB1)

# Les 3 personnages choisis sont posés avec leur bon dossier d'apparence, sans bloquer de sortie,
# et disent leur réplique de présentation avec leur nom quand on leur parle (E).
func test_personnages_choisis_presents_et_parlants() -> void:
	var monde := _monde()                                     # Le village d'essai avec le héros.
	var village := monde.zone as VillageEssai
	var attendus := [                                         # [nœud, nom affiché, dossier, répliques].
		[village.jin, "Jin", VillageEssai.APPARENCE_JIN, VillageEssai.REPLIQUES_JIN],
		[village.lysa, "Lysa", VillageEssai.APPARENCE_LYSA, VillageEssai.REPLIQUES_LYSA],
		[village.sept, "Sept", VillageEssai.APPARENCE_SEPT, VillageEssai.REPLIQUES_SEPT],
	]
	var sorties := village.get_children().filter(func(n): return n is Sortie)
	for info in attendus:
		var pnj := info[0] as Pnj
		var nom_attendu: String = info[1]
		var dossier_attendu: String = info[2]
		var repliques_attendues: Array[String] = info[3]
		verifier(pnj != null, "%s est absent du village d'essai" % nom_attendu)
		if pnj == null:
			continue
		egal(pnj.dossier_apparence, dossier_attendu, "%s n'a pas le bon dossier d'apparence" % nom_attendu)
		verifier(pnj.apparence != null and pnj.apparence.calques.size() >= 10, "%s n'a pas chargé ses calques LPC" % nom_attendu)
		egal(village.occupants.get(pnj.case), pnj, "%s chevauche un autre élément en %s" % [nom_attendu, pnj.case])
		for s: Sortie in sorties:
			verifier(not s.contient(pnj.case), "%s est posé sur la sortie %s" % [nom_attendu, s.name])
		var devant := pnj.case + Vector2i.DOWN                # Case juste devant lui pour lui parler.
		verifier(village.est_libre(devant), "Impossible de se placer devant %s en %s" % [nom_attendu, devant])
		monde.heros.quitter_zone()
		monde.heros.entrer_dans(village, devant, Vector2i.UP)
		egal(monde.heros.verbe_action(monde.heros.cible_devant()), "Parler", "Le verbe sur %s n'est pas Parler" % nom_attendu)
		verifier(monde.heros.interagir(), "E ne fait rien devant %s" % nom_attendu)
		verifier(monde.dialogue.ouverte, "La boîte de dialogue ne s'ouvre pas pour %s" % nom_attendu)
		egal(monde.dialogue.nom.text, nom_attendu, "Le nom affiché pour %s est faux" % nom_attendu)
		verifier(monde.dialogue.nom.visible, "Le nom de %s n'est pas visible" % nom_attendu)
		egal(monde.dialogue.repliques, repliques_attendues, "Les répliques de %s ne sont pas celles attendues" % nom_attendu)
		monde.dialogue.fermer()
		verifier(not pnj.en_discussion, "%s reste bloqué en discussion après fermeture" % nom_attendu)
	monde.free()


# ------------------------------------------------------------------ PANNEAU ET TOUCHES F3-F10

# Le panneau « Touches F3-F10 » est posé près de l'arrivée sans rien bloquer, ouvre la boîte de dialogue avec F3-F10,
# puis la liste des bacs à sable existants, et enregistre tout de suite le choix.
func test_panneau_touches_f3_f10() -> void:
	var fichier_test := "user://test_touches_bacs_panneau.cfg"   # Fichier isolé pour ne pas toucher le réglage réel.
	DirAccess.remove_absolute(fichier_test)                      # Part d'un fichier absent.
	var monde := _monde()                                        # Le héros arrive à l'accueil (pas encore devant le panneau touches).
	var village := monde.zone as VillageEssai                    # Le village.
	var p := village.panneau_touches                             # Le panneau « Touches F3-F10 ».
	verifier(p != null, "Le panneau « Touches F3-F10 » est absent du village d'essai")
	if p == null:
		monde.free()
		return
	egal(p.case_ancrage(), VillageEssai.CASE_TOUCHES, "Le panneau « Touches F3-F10 » n'est pas à la case attendue")
	for s: Sortie in village.get_children().filter(func(n): return n is Sortie):
		verifier(not s.contient(p.case_ancrage()), "Le panneau « Touches F3-F10 » bloque la sortie %s" % s.name)
	var devant := VillageEssai.CASE_TOUCHES + Vector2i.DOWN      # Case juste devant le panneau.
	verifier(village.est_libre(devant), "La case devant le panneau « Touches F3-F10 » est bloquée")
	monde.heros.quitter_zone()                                   # Place le héros devant le panneau « Touches F3-F10 ».
	monde.heros.entrer_dans(village, devant, Vector2i.UP)
	village.fichier_touches_bacs = fichier_test                  # Utilise le fichier isolé du test.
	egal(monde.heros.verbe_action(monde.heros.cible_devant()), "Touches F3-F10", "Mauvais verbe devant le panneau des touches")
	verifier(monde.heros.interagir(), "E ne fait rien devant le panneau « Touches F3-F10 »")
	verifier(monde.dialogue.ouverte, "La boîte de dialogue ne s'ouvre pas pour « Touches F3-F10 »")
	egal(monde.dialogue.choix.size(), 8, "Le menu ne liste pas les 8 touches F3 à F10")
	verifier(str(monde.dialogue.choix[0]).begins_with("F3 :"), "La 1re ligne n'est pas F3")
	monde.dialogue._choisir(0)                                   # On choisit F3 (ferme et déclenche la liste des bacs).
	await arbre().process_frame
	verifier(monde.dialogue.ouverte, "La liste des bacs à sable ne s'ouvre pas après le choix de F3")
	var bacs := VillageEssai.lister_bacs_existants()             # Tous les bacs à sable *.tscn existants.
	verifier(bacs.has(VillageEssai.COMBAT), "La liste des bacs à sable ne contient pas le bac de combat")
	var index_combat := bacs.find(VillageEssai.COMBAT)           # Indice du bac de combat (sur la 1re page si < 6).
	if index_combat >= VillageEssai.BACS_PAR_PAGE:               # Si plus loin, on utilise le premier bac de la page 1.
		index_combat = 1
	monde.dialogue._choisir(index_combat)                        # On choisit ce bac à sable.
	await arbre().process_frame
	var lu := VillageEssai.lire_touches_bacs(fichier_test)       # Relit le fichier enregistré.
	egal(lu["F3"], bacs[index_combat], "Le choix de F3 n'a pas été enregistré tout de suite")
	DirAccess.remove_absolute(fichier_test)                      # Nettoie le fichier de test.
	monde.free()


# Sans fichier, F3 ouvre le bac principal comme avant ; après un choix enregistré, F3 ouvre le nouveau bac à sable.
func test_touches_f3_f10_reglage() -> void:
	var fichier_test := "user://test_touches_bacs_jeu.cfg"       # Fichier isolé pour le test.
	DirAccess.remove_absolute(fichier_test)                      # Sans fichier au départ.
	var jeu: Node = load("res://jeu/jeu.tscn").instantiate()     # Le jeu complet.
	jeu.menu_au_demarrage = false
	jeu.fichier_touches_bacs = fichier_test                      # Pointe vers le fichier de test absent.
	lanceur.add_child(jeu)
	var monde: Monde = jeu.get_node("Monde")
	_touche(jeu, KEY_F3)                                         # F3 sans fichier :
	var ok: bool = await _attendre(func(): return _carte(monde) == VillageEssai.BAC and not monde.en_voyage)
	verifier(ok, "Sans fichier, F3 n'ouvre pas le bac principal (carte : %s)" % _carte(monde))
	VillageEssai.sauver_touche_bac("F3", VillageEssai.COMBAT, fichier_test)   # Enregistre le bac combat sur F3.
	_touche(jeu, KEY_F3)                                         # F3 après enregistrement :
	ok = await _attendre(func(): return _carte(monde) == VillageEssai.COMBAT and not monde.en_voyage)
	verifier(ok, "Après enregistrement, F3 n'ouvre pas le nouveau bac à sable (carte : %s)" % _carte(monde))
	DirAccess.remove_absolute(fichier_test)                      # Nettoie le fichier de test.
	jeu.free()
