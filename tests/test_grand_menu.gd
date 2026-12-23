# test_grand_menu.gd : le grand menu (Tab) relie Héros (avec le sac), Système et Journal.
extends TestBase


# Appuie sur une touche « pour de vrai » (elle passe par le Viewport, comme au clavier).
func _touche(touche: Key) -> void:
	var appui := InputEventKey.new()
	appui.keycode = touche
	appui.physical_keycode = touche
	appui.pressed = true
	lanceur.get_viewport().push_input(appui)


# Attend quelques images (le temps que les fenêtres réagissent).
func _images(n := 3) -> void:
	for i in n:
		await arbre().process_frame


# Le nombre de fenêtres de chaque sorte à l'écran : [héros, système, journal, carte].
func _ouvertes() -> Array:
	return [arbre().get_nodes_in_group("fenetre_inventaire").size(),
		arbre().get_nodes_in_group("fenetre_stats").size(),
		arbre().get_nodes_in_group("journal_quetes").size(),
		arbre().get_nodes_in_group("fenetre_carte").size()]


# L'onglet doré de la bande affichée ("" = pas de bande).
func _onglet_choisi() -> String:
	for groupe in ["fenetre_inventaire", "fenetre_stats", "journal_quetes", "fenetre_carte"]:
		for f in arbre().get_nodes_in_group(groupe):
			var bande: Node = f.get_node_or_null("BandeOnglets")
			if bande == null:
				return ""
			for b in bande.get_children():
				if b is Button and not b.pressed.has_connections():   # (l'onglet affiché n'a pas de clic : on y est déjà)
					return b.text
	return ""


# C, J, I vont d'un onglet à l'autre, le jeu reste en pause, une seule fenêtre à la fois ; Tab ferme tout, dans chaque onglet (#11).
func test_onglets_et_tab_ferme() -> void:
	var monde := Node.new()                                      # (un parent tout simple à la place du monde)
	lanceur.add_child(monde)
	GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)                # Tab dehors ouvre l'onglet Héros.
	await _images()
	egal(_ouvertes(), [1, 0, 0, 0], "Le grand menu ne s'ouvre pas sur l'onglet Héros")
	egal(_onglet_choisi(), "Héros", "La bande d'onglets ne montre pas « Héros »")
	var attendus := [[[0, 1, 0, 0], "Système"], [[0, 0, 1, 0], "Journal"], [[0, 0, 0, 1], "Carte"], [[1, 0, 0, 0], "Héros"]]
	for k in 4:                                                  # Le tour complet, avec C, J, M puis I.
		var a = attendus[k]
		_touche([KEY_C, KEY_J, KEY_M, KEY_I][k])
		await _images()
		egal(_ouvertes(), a[0], "La touche ne mène pas à l'onglet « %s »" % a[1])
		egal(_onglet_choisi(), a[1], "La bande ne montre pas « %s »" % a[1])
		verifier(arbre().paused, "Le jeu sort de pause en changeant d'onglet (%s)" % a[1])
	for i in 4:                                                  # Tab : tout se ferme, depuis chaque onglet.
		if i > 0:
			GrandMenu.ouvrir_onglet(monde, i)
			await _images()
		_touche(KEY_TAB)
		await _images()
		egal(_ouvertes(), [0, 0, 0, 0], "Tab ne ferme pas le grand menu (onglet %d)" % i)
	verifier(not arbre().paused, "Le jeu reste en pause après le grand menu")
	verifier(not GrandMenu.changement, "Le grand menu reste « en changement » (les sons resteraient coupés)")
	arbre().paused = false


# Un clic sur un onglet de la bande y mène directement.
func test_clic_sur_un_onglet() -> void:
	var monde := Node.new()
	lanceur.add_child(monde)
	var sac: Node = GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)
	await _images()
	var bande: Node = sac.get_node_or_null("BandeOnglets")
	verifier(bande != null, "Le sac n'a pas de bande d'onglets")
	if bande:
		(bande.get_node("Onglet2") as Button).pressed.emit()     # Clic sur « Journal ».
		await _images()
		egal(_ouvertes(), [0, 0, 1, 0], "Un clic sur « Journal » n'ouvre pas le journal")
	for f in arbre().get_nodes_in_group("journal_quetes"):      # (ménage)
		f.fermer()
	arbre().paused = false


# #11 : un VRAI clic de souris (mouvement, appui, relâchement envoyés à la fenêtre) sur un onglet de la bande y mène,
# depuis chaque onglet (et pas seulement l'appel de la fonction).
func test_vrai_clic_sur_un_onglet() -> void:
	var monde := Node.new()
	lanceur.add_child(monde)
	for depart in [GrandMenu.HEROS, GrandMenu.SYSTEME, GrandMenu.JOURNAL]:
		for cible in [GrandMenu.HEROS, GrandMenu.SYSTEME, GrandMenu.JOURNAL]:
			if cible == depart:
				continue
			var fenetre: Node = GrandMenu.ouvrir_onglet(monde, depart)
			await _images()
			var bouton := fenetre.get_node("BandeOnglets/Onglet%d" % cible) as Button
			var centre := bouton.get_global_rect().get_center()  # Le milieu de l'onglet, à l'écran.
			_souris(centre, false)                               # La souris arrive sur l'onglet...
			_souris(centre, true)                                # ... appuie...
			_souris(centre, false, true)                         # ... et relâche.
			await _images()
			var attendu := [0, 0, 0, 0]
			attendu[cible] = 1
			egal(_ouvertes(), attendu, "Un vrai clic sur l'onglet %d (depuis %d) ne change pas d'onglet" % [cible, depart])
			_touche(KEY_TAB)                                     # (ménage : Tab ferme)
			await _images()
	arbre().paused = false


# Envoie un événement de souris « pour de vrai » : sans appui = déplacement ; appui ; ou relâchement.
func _souris(visee: Vector2, appui: bool, relache := false) -> void:
	var ev: InputEvent
	var position: Vector2 = lanceur.get_viewport().get_final_transform() * visee   # De l'image du jeu vers la fenêtre, comme une vraie souris (23/12).
	if appui or relache:
		var clic := InputEventMouseButton.new()
		clic.button_index = MOUSE_BUTTON_LEFT
		clic.pressed = appui
		clic.position = position
		clic.global_position = position
		ev = clic
	else:
		var mouvement := InputEventMouseMotion.new()
		mouvement.position = position
		mouvement.global_position = position
		ev = mouvement
	lanceur.get_viewport().push_input(ev)


# Un coffre ou le sac « donner à… » ne sont pas le grand menu : pas de bande, et Tab ne mène pas ailleurs.
func test_sac_pour_donner_sans_onglets() -> void:
	var monde := Node.new()
	lanceur.add_child(monde)
	FenetreInventaire.choisir_cadeau(monde, "Lysa", func(_id): pass)
	await _images()
	egal(_onglet_choisi(), "", "Le sac « donner à » montre la bande du grand menu")
	_touche(KEY_TAB)
	await _images()
	egal(_ouvertes(), [0, 0, 0, 0], "Tab dans le sac « donner à » n'a pas simplement fermé le sac")
	arbre().paused = false


# Tab n'est plus la touche « sac » (sinon deux actions à la fois), et I, C, J ouvrent toujours leur fenêtre.
func test_touches() -> void:
	var tab := InputEventKey.new()
	tab.physical_keycode = KEY_TAB
	verifier(InputMap.action_has_event("grand_menu", tab), "Tab n'est pas la touche du grand menu")
	verifier(not InputMap.action_has_event("sac", tab), "Tab ouvre encore AUSSI le sac directement")
	for paire in [["sac", KEY_I], ["stats", KEY_C], ["journal", KEY_J]]:
		var t := InputEventKey.new()
		t.physical_keycode = paire[1]
		verifier(InputMap.action_has_event(paire[0], t), "La touche directe de « %s » a disparu" % paire[0])


# Onglet Sac : le héros et ses 8 emplacements ; Espace sur un équipement du sac le porte ; un emplacement refuse un mauvais objet ;
# ← depuis la 1re colonne du sac va aux emplacements. Pas de panneau du héros dans un coffre ni en mode « donner ».
func test_emplacements_du_heros() -> void:
	var avant := Sac.vers_donnees()                             # (le vrai sac, remis à la fin)
	Sac.reinitialiser()
	Sac.ajouter("casque_cuir")
	Sac.ajouter("pomme", 2)
	var monde := Node.new()
	lanceur.add_child(monde)
	var f: FenetreInventaire = GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)
	await _images()
	egal(f.cases_equip.size(), 8, "Le grand menu ne montre pas les 8 emplacements du héros")
	var i_casque := Sac.contenu.cases.find(Sac.contenu.cases.filter(func(p): return p != null and p["id"] == "casque_cuir")[0])
	f.utiliser(FenetreInventaire.BAS, i_casque)                 # Espace sur le casque :
	egal(Equipement.porte("tete"), "casque_cuir", "Espace sur le casque ne l'équipe pas")
	f.main = Inventaire.pile("pomme", 1)                         # Une pomme tenue, posée sur la Tête :
	f.cliquer(FenetreInventaire.EQUIP, Equipement.case_de("bague"))
	egal(Equipement.porte("bague"), "", "Une pomme se pose dans l'emplacement Bague")
	f.main = null
	f.curseur = [FenetreInventaire.BAS, 0]                       # ← depuis la 1re case du sac :
	f.deplacer_curseur(Vector2i.LEFT)
	egal(f.curseur[0], FenetreInventaire.EQUIP, "← depuis le sac ne va pas aux emplacements du héros")
	f.utiliser(FenetreInventaire.EQUIP, Equipement.case_de("tete"))   # Espace sur le casque porté : retiré.
	egal(Equipement.porte("tete"), "", "Espace sur un objet porté ne le retire pas")
	f.fermer()
	FenetreInventaire.choisir_cadeau(monde, "Lysa", func(_id): pass)   # Mode « donner » : pas de héros.
	await _images()
	for g in arbre().get_nodes_in_group("fenetre_inventaire"):
		egal(g.cases_equip.size(), 0, "Le sac « donner à » montre les emplacements du héros")
		g.fermer()
	arbre().paused = false
	Sac.depuis_donnees(avant)


# Demande du 08/12 : dans le grand menu, chaque fenêtre (Sac, Héros, Journal) prend tout l'écran, et le jeu est en pause.
func test_onglets_en_grand_ecran() -> void:
	var monde := Node.new()                                      # (un parent tout simple à la place du monde)
	lanceur.add_child(monde)
	var ecran := lanceur.get_viewport().get_visible_rect().size  # L'écran du jeu.
	for i in GrandMenu.ONGLETS.size():
		var f: Node = GrandMenu.ouvrir_onglet(monde, i)          # L'onglet numéro i.
		await _images()
		var cadre: Control = f.cadre
		var vue := cadre.size * cadre.scale                      # Le cadre tel qu'il est affiché.
		verifier(vue.x >= ecran.x - 12, "« %s » ne prend pas toute la largeur (%d sur %d)" % [GrandMenu.ONGLETS[i], vue.x, ecran.x])
		verifier(vue.y >= ecran.y * 0.85, "« %s » ne prend pas toute la hauteur (%d sur %d)" % [GrandMenu.ONGLETS[i], vue.y, ecran.y])
		verifier(cadre.position.x >= 0 and cadre.position.x + vue.x <= ecran.x + 1, "« %s » dépasse de l'écran" % GrandMenu.ONGLETS[i])
		verifier(arbre().paused, "Le jeu n'est pas en pause sous « %s »" % GrandMenu.ONGLETS[i])
		f.fermer()
		await _images()
	arbre().paused = false


# Couleur du Système selon le niveau (paliers de 25 : bleu, turquoise, violet, or).
func test_couleur_du_niveau() -> void:
	egal(FenetreStats.couleur_du_niveau(1), Color("7fb8ff"), "Niveau 1 : bleu attendu")
	egal(FenetreStats.couleur_du_niveau(24), Color("7fb8ff"), "Niveau 24 : bleu attendu")
	egal(FenetreStats.couleur_du_niveau(25), Color("5fe0c8"), "Niveau 25 : turquoise attendu")
	egal(FenetreStats.couleur_du_niveau(50), Color("b58cff"), "Niveau 50 : violet attendu")
	egal(FenetreStats.couleur_du_niveau(75), StyleMenu.OR, "Niveau 75 : or attendu")
	egal(FenetreStats.couleur_du_niveau(100), StyleMenu.OR, "Niveau 100 : or attendu")


# Fenêtre du Système : tient dans l'écran même en texte « très grand », rien ne bouge au changement de choix,
# et la pastille se cache à 0 sans déplacer la barre d'XP.
func test_fenetre_systeme_maquette() -> void:
	var taille_avant := Reglages.taille_menus
	var points_avant := Progression.points
	Reglages.changer_taille_menus("tres_grand")
	Progression.points = 2
	var monde := Node.new()
	lanceur.add_child(monde)
	var f: FenetreStats = GrandMenu.ouvrir_onglet(monde, GrandMenu.SYSTEME)
	await _images()
	var ecran := lanceur.get_viewport().get_visible_rect().size
	verifier(f.cadre.size.x <= ecran.x and f.cadre.size.y <= ecran.y, "Système déborde en texte très grand (%s > %s)" % [f.cadre.size, ecran])
	verifier(f.cadre.get_combined_minimum_size().y <= f.cadre.size.y + 1, "Le contenu du Système dépasse du cadre en très grand (%d > %d)" % [f.cadre.get_combined_minimum_size().y, f.cadre.size.y])
	var pos_xp := f.barre_xp.global_position
	var pos_lignes: Array = f.lignes.map(func(l): return l.global_position)
	f.choix = 2
	f.remplir()
	await _images(1)
	egal(f.lignes.map(func(l): return l.global_position), pos_lignes, "Déplacer le choix fait bouger les cartes")
	f.ajouter_point()
	f.ajouter_point()
	await _images(1)
	egal(f.barre_xp.global_position, pos_xp, "Cacher la pastille à 0 déplace la barre d'XP")
	f.fermer()
	await _images(1)
	Progression.points = points_avant
	Reglages.changer_taille_menus(taille_avant)
	arbre().paused = false


# La carte : un lieu est découvert quand on y arrive, une maison ou un bac à sable ne compte pas, et tout est sauvegardé.
func test_lieux_decouverts() -> void:
	var avant := Decouvertes.vers_donnees()
	Decouvertes.reinitialiser()
	egal(Decouvertes.connus.keys(), ["valcreux"], "Au début, seul Valcreux est connu")
	Decouvertes.arriver("res://jeu/cartes/valcreux/lisiere.tscn")
	verifier(Decouvertes.est_connu("lisiere") and not Decouvertes.est_connu("champs"), "Arriver à la Lisière doit la découvrir, elle seule")
	Decouvertes.arriver("res://jeu/cartes/valcreux/interieurs/forge.tscn")
	egal(Decouvertes.ici, "lisiere", "Entrer dans une maison ne change pas de lieu")
	var sauve := Decouvertes.vers_donnees()
	Decouvertes.reinitialiser()
	Decouvertes.depuis_donnees(sauve)
	egal([Decouvertes.est_connu("lisiere"), Decouvertes.ici], [true, "lisiere"], "Les lieux découverts ne sont pas sauvegardés")
	Decouvertes.depuis_donnees(avant)


# Niveau 99 : 2 000 000 XP donnent 99 et 294 points, critique plafonné à 50 %, texte et barres du Système adaptés.
func test_niveau_99_et_barres_systeme() -> void:
	var sauve := Progression.vers_donnees()                        # Sauve la progression d'avant le test.
	Progression.reinitialiser()                                    # Repart au niveau 1.
	Progression.gagner_xp(2000000)                                 # 2 000 000 XP doivent mener au niveau 99.
	egal(Progression.niveau, 99, "2 000 000 XP doivent donner le niveau 99")
	egal(Progression.points, 294, "Le niveau 99 doit donner 294 points à répartir")
	egal(Progression.bonus_critique_pour(299), 50, "Le critique doit être plafonné à 50 %")
	egal(Progression.bonus_critique_pour(500), 50, "Le critique ne doit jamais dépasser 50 %")
	var monde := Node.new()                                        # Parent temporaire pour la fenêtre du Système.
	lanceur.add_child(monde)
	var f: FenetreStats = GrandMenu.ouvrir_onglet(monde, GrandMenu.SYSTEME)
	await _images()
	egal(f.texte_xp.text, "Niveau maximum", "Au niveau 99, le texte d'XP doit indiquer Niveau maximum")
	egal(f.barre_xp.value, f.barre_xp.max_value, "Au niveau 99, la barre d'XP doit être pleine")
	var pv_base := EtatHeros.coeurs_max * EtatHeros.PV_PAR_COEUR   # Vie de base (cœurs seuls).
	for stat in Progression.STATS:                                 # Teste les 294 points dans une seule stat à la fois.
		for s in Progression.STATS:
			f.en_attente[s] = 0
		f.en_attente[stat] = 294
		f.remplir()
		var v := Progression.STAT_DEPART + 294                     # Valeur totale de la stat (299).
		verifier(pv_base + Progression.bonus_pv_pour(v) <= f._totaux[0]["barre_gain"].max_value, "Barre Vie dépassée pour %s" % stat)
		verifier(Progression.pm_max_pour(v) <= f._totaux[1]["barre_gain"].max_value, "Barre PM dépassée pour %s" % stat)
		verifier(v <= f._totaux[2]["barre_gain"].max_value, "Barre Coups dépassée pour %s" % stat)
		verifier(v <= f._totaux[3]["barre_gain"].max_value, "Barre Sorts dépassée pour %s" % stat)
		verifier(v <= f._totaux[4]["barre_gain"].max_value, "Barre Défense dépassée pour %s" % stat)
		verifier(v <= f._totaux[5]["barre_gain"].max_value, "Barre Éléments dépassée pour %s" % stat)
		verifier(v <= f._totaux[6]["barre_gain"].max_value, "Barre Vitesse dépassée pour %s" % stat)
		verifier(Progression.bonus_critique_pour(v) <= f._totaux[7]["barre_gain"].max_value, "Barre Critique dépassée pour %s" % stat)
	f.fermer()
	await _images(1)
	Progression.depuis_donnees(sauve)                              # Restaure l'état initial.
	arbre().paused = false


# Point 6 : les points en attente dans Système sont gardés quand on change d'onglet, sans être validés tout seuls.
func test_points_attente_gardes_entre_onglets() -> void:
	var sauve := Progression.vers_donnees()                        # Sauvegarde la progression actuelle.
	Progression.reinitialiser()                                    # Repart d'un état propre.
	Progression.points = 3                                         # Donne 3 points à répartir.
	var force_avant := Progression.valeur("force")                 # Mémorise la force initiale.
	var monde := Node.new()                                        # Crée un parent temporaire pour les fenêtres.
	lanceur.add_child(monde)                                       # L'ajoute au lanceur de test.
	var f: FenetreStats = GrandMenu.ouvrir_onglet(monde, GrandMenu.SYSTEME)   # Ouvre l'onglet Système.
	await _images()                                                # Attend l'ouverture.
	f.choix = 0                                                    # Sélectionne la force.
	f.ajouter_point()                                              # Ajoute un premier point en attente.
	f.ajouter_point()                                              # Ajoute un deuxième point en attente.
	egal(f.en_attente["force"], 2, "Les 2 points devraient être en attente")
	_touche(KEY_J)                                                 # Passe à l'onglet Journal.
	await _images()                                                # Attend le changement d'onglet.
	egal(_ouvertes(), [0, 0, 1, 0], "L'onglet Journal ne s'est pas ouvert")
	egal(Progression.points, 3, "Les points ont été validés tout seuls en quittant Système")
	egal(Progression.valeur("force"), force_avant, "La force a changé sans validation")
	_touche(KEY_C)                                                 # Revient sur l'onglet Système.
	await _images()                                                # Attend le retour.
	var f2: FenetreStats = arbre().get_nodes_in_group("fenetre_stats")[0]   # Récupère la fenêtre Système rouverte.
	egal(f2.en_attente["force"], 2, "Les points en attente ont été perdus au changement d'onglet")
	egal(f2.points_restants(), 1, "Le nombre de points restants affiché est faux")
	egal(Progression.points, 3, "Les points ne doivent pas être validés au retour")
	_touche(KEY_TAB)                                               # Ferme complètement le grand menu.
	await _images()                                                # Attend la fermeture.
	var f3: FenetreStats = GrandMenu.ouvrir_onglet(monde, GrandMenu.SYSTEME)   # Rouvre depuis le monde.
	await _images()                                                # Attend l'ouverture.
	egal(f3.en_attente["force"], 0, "Les points non validés auraient dû être oubliés après fermeture")
	f3.fermer()                                                    # Ferme la fenêtre.
	await _images(1)                                               # Attend la fermeture.
	Progression.depuis_donnees(sauve)                              # Restaure la progression initiale.
	arbre().paused = false                                         # Lève la pause.


# Bug 1 & 2 : Système garde une taille et un cadre fixes entre héros, Lysa et Jin absent, même en tres_grand (scale = 1).
func test_systeme_cadre_fixe_equipe_et_heros_scale_1() -> void:
	var taille_avant := Reglages.taille_menus                            # Sauvegarde le réglage de taille des menus.
	var etats_avant := Equipe.etats.duplicate(true)                      # Sauvegarde les états d'équipe.
	Reglages.changer_taille_menus("tres_grand")                          # Passe en texte très grand.
	Equipe.etats["Lysa"] = {"pv": 60, "attend": true, "carte": "", "case": [0, 0], "lieu": "maison"}
	Equipe.etats["Jin"] = {"pv": 45, "attend": true, "carte": "", "case": [0, 0], "lieu": "maison"}
	var monde := Node.new()                                              # Parent temporaire pour les fenêtres.
	lanceur.add_child(monde)
	var f: FenetreStats = GrandMenu.ouvrir_onglet(monde, GrandMenu.SYSTEME)
	await _images()
	var cadre_heros := f.cadre.get_global_rect()                         # Taille du cadre pour le héros.
	var min_heros := f.cadre.get_combined_minimum_size()                 # Taille minimale pour le héros.
	verifier(f.cadre.scale == Vector2.ONE, "Système ne doit pas être réduit en tres_grand")
	f._choisir_personne("Lysa")                                          # Passe sur un compagnon présent/en équipe.
	await _images(2)
	egal(f.cadre.get_global_rect(), cadre_heros, "Le cadre change entre Héros et Lysa")
	egal(f.cadre.get_combined_minimum_size(), min_heros, "La hauteur minimale change entre Héros et Lysa")
	f._choisir_personne("Jin")                                           # Passe sur un compagnon absent.
	await _images(2)
	egal(f.cadre.get_global_rect(), cadre_heros, "Le cadre change entre Héros et Jin")
	egal(f.cadre.get_combined_minimum_size(), min_heros, "La hauteur minimale change entre Héros et Jin")
	f.fermer()                                                           # Ferme Système.
	await _images(1)
	var h: FenetreInventaire = GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)   # Ouvre l'onglet Héros en tres_grand.
	await _images()
	egal(h.cadre.scale, Vector2.ONE, "L'onglet Héros ne doit pas être réduit en tres_grand")
	h.fermer()
	await _images(1)
	Equipe.etats = etats_avant                                           # Restaure l'équipe.
	Reglages.changer_taille_menus(taille_avant)                          # Restaure la taille des menus.
	arbre().paused = false


# Bug 3 & 4 : Survoler une stat allume _zone_clavier = "stats" ; Système suit Reglages.taille_texte_changee.
func test_systeme_survol_et_taille_texte_dynamique() -> void:
	var taille_avant := Reglages.taille_menus                            # Sauvegarde le réglage de taille des menus.
	Reglages.changer_taille_menus("normal")                              # Démarre en taille normale.
	var monde := Node.new()
	lanceur.add_child(monde)
	var f: FenetreStats = GrandMenu.ouvrir_onglet(monde, GrandMenu.SYSTEME)
	await _images()
	f._zone_clavier = "equipe"                                           # Simule le curseur clavier sur l'équipe.
	f.lignes[2].mouse_entered.emit()                                     # Survole la 3e stat à la souris.
	await _images(1)
	egal(f.choix, 2, "Le survol ne sélectionne pas la stat")
	egal(f._zone_clavier, "stats", "Le survol d'une stat doit passer _zone_clavier à stats")
	var police_avant := f.titre.get_theme_font_size("font_size")         # Police avant changement.
	Reglages.changer_taille_menus("tres_grand")                          # Change la taille pendant que Système est ouvert.
	await _images(2)
	var police_apres := f.titre.get_theme_font_size("font_size")         # Police après changement.
	verifier(police_apres > police_avant, "Système n'a pas suivi Reglages.taille_texte_changee")
	f.fermer()
	await _images(1)
	Reglages.changer_taille_menus(taille_avant)
	arbre().paused = false


# Bug 5 & 6 : La bande d'onglets existe dès la 1re image ; livre ouvert, cliquer un onglet change d'onglet.
func test_bande_des_premiere_image_et_clic_livre_ouvert() -> void:
	var monde := Node.new()
	lanceur.add_child(monde)
	for i in GrandMenu.ONGLETS.size():                                   # Chaque onglet a sa bande immédiatement à l'ouverture.
		var f: Node = GrandMenu.ouvrir_onglet(monde, i)
		verifier(f.get_node_or_null("BandeOnglets") != null, "Bande absente dès la 1re image pour l'onglet %d" % i)
		f.fermer()
		await _images(1)
	var sac: FenetreInventaire = GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)   # Ouvre Héros puis un livre.
	await _images()
	sac.ouvrir_lecture("livre_valcreux")                                 # Ouvre un livre.
	await _images(2)
	verifier(sac.lecture_ouverte, "Le livre devrait être ouvert")
	var bouton := sac.get_node("BandeOnglets/Onglet%d" % GrandMenu.SYSTEME) as Button   # Onglet Système.
	var centre := bouton.get_global_rect().get_center()
	_souris(centre, false)                                               # Déplace la souris sur l'onglet Système.
	_souris(centre, true)                                                # Appuie...
	_souris(centre, false, true)                                         # ... et relâche.
	await _images()
	egal(_ouvertes(), [0, 1, 0, 0], "Cliquer sur un onglet avec un livre ouvert doit changer d'onglet")
	_touche(KEY_TAB)                                                     # Ferme le grand menu.
	await _images()
	arbre().paused = false
