# test_grand_menu.gd : le grand menu (Tab) relie Sac, Héros et Journal (étape 7).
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


# Le nombre de fenêtres de chaque sorte à l'écran : [sac, héros, journal].
func _ouvertes() -> Array:
	return [arbre().get_nodes_in_group("fenetre_inventaire").size(),
		arbre().get_nodes_in_group("fenetre_stats").size(),
		arbre().get_nodes_in_group("journal_quetes").size()]


# L'onglet doré de la bande affichée ("" = pas de bande).
func _onglet_choisi() -> String:
	for groupe in ["fenetre_inventaire", "fenetre_stats", "journal_quetes"]:
		for f in arbre().get_nodes_in_group(groupe):
			var bande: Node = f.get_node_or_null("BandeOnglets")
			if bande == null:
				return ""
			for b in bande.get_children():
				if b is Button and not b.pressed.has_connections():   # (l'onglet affiché n'a pas de clic : on y est déjà)
					return b.text
	return ""


# Tab fait le tour : Sac → Héros → Journal → Sac, le jeu reste en pause, une seule fenêtre à la fois, Échap ferme tout.
func test_tab_fait_le_tour() -> void:
	var monde := Node.new()                                      # (un parent tout simple à la place du monde)
	lanceur.add_child(monde)
	GrandMenu.ouvrir_onglet(monde, GrandMenu.SAC)                # Tab dehors ouvre le Sac.
	await _images()
	egal(_ouvertes(), [1, 0, 0], "Le grand menu ne s'ouvre pas sur le Sac")
	egal(_onglet_choisi(), "Sac", "La bande d'onglets ne montre pas « Sac »")
	var attendus := [[[0, 1, 0], "Héros"], [[0, 0, 1], "Journal"], [[1, 0, 0], "Sac"]]
	for a in attendus:                                           # Trois Tab : le tour complet.
		_touche(KEY_TAB)
		await _images()
		egal(_ouvertes(), a[0], "Tab ne mène pas à l'onglet « %s »" % a[1])
		egal(_onglet_choisi(), a[1], "La bande ne montre pas « %s »" % a[1])
		verifier(arbre().paused, "Le jeu sort de pause en changeant d'onglet (%s)" % a[1])
	_touche(KEY_ESCAPE)                                          # Échap : tout se ferme.
	await _images()
	egal(_ouvertes(), [0, 0, 0], "Échap ne ferme pas le grand menu")
	verifier(not arbre().paused, "Le jeu reste en pause après le grand menu")
	verifier(not GrandMenu.changement, "Le grand menu reste « en changement » (les sons resteraient coupés)")
	arbre().paused = false


# Un clic sur un onglet de la bande y mène directement.
func test_clic_sur_un_onglet() -> void:
	var monde := Node.new()
	lanceur.add_child(monde)
	var sac: Node = GrandMenu.ouvrir_onglet(monde, GrandMenu.SAC)
	await _images()
	var bande: Node = sac.get_node_or_null("BandeOnglets")
	verifier(bande != null, "Le sac n'a pas de bande d'onglets")
	if bande:
		(bande.get_node("Onglet2") as Button).pressed.emit()     # Clic sur « Journal ».
		await _images()
		egal(_ouvertes(), [0, 0, 1], "Un clic sur « Journal » n'ouvre pas le journal")
	for f in arbre().get_nodes_in_group("journal_quetes"):      # (ménage)
		f.fermer()
	arbre().paused = false


# Un coffre ou le sac « donner à… » ne sont pas le grand menu : pas de bande, et Tab ne mène pas ailleurs.
func test_sac_pour_donner_sans_onglets() -> void:
	var monde := Node.new()
	lanceur.add_child(monde)
	FenetreInventaire.choisir_cadeau(monde, "Lysa", func(_id): pass)
	await _images()
	egal(_onglet_choisi(), "", "Le sac « donner à » montre la bande du grand menu")
	_touche(KEY_TAB)
	await _images()
	egal(_ouvertes(), [0, 0, 0], "Tab dans le sac « donner à » n'a pas simplement fermé le sac")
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
