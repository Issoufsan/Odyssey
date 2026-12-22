# test_points_fenetre.gd : tests de l'onglet Système avec colonne Équipe et réglage des points des compagnons.
extends TestBase


# Appuie sur une touche au clavier via le Viewport.
func _touche(touche: Key) -> void:
	var appui := InputEventKey.new()
	appui.keycode = touche
	appui.physical_keycode = touche
	appui.pressed = true
	lanceur.get_viewport().push_input(appui)


# Attend quelques images.
func _images(n := 3) -> void:
	for i in n:
		await arbre().process_frame


# Sauvegarde l'état global avant un test.
func _sauver_etat() -> Dictionary:
	return {
		"prog": Progression.vers_donnees(),
		"chef": Equipe.chef,
		"etats": Equipe.etats.duplicate(true),
		"taille": Reglages.taille_texte,
		"zoom": Reglages.zoom,
	}


# Restaure l'état global à la fin d'un test.
func _restaurer_etat(s: Dictionary) -> void:
	Progression.depuis_donnees(s["prog"])
	Equipe.chef = s["chef"]
	Equipe.etats = s["etats"].duplicate(true)
	Reglages.changer_taille_texte(s["taille"])
	Reglages.zoom = s["zoom"]
	FenetreStats.oublier_attente()
	arbre().paused = false


# Crée un faux monde avec une zone contenant les compagnons demandés.
func _creer_monde_equipe(presents: Array, absents: Dictionary) -> Dictionary:
	var monde := Node.new()
	monde.add_to_group("monde")
	var zone := Zone.new()
	zone.name = "ZoneTest"
	var noeuds := {}
	for nom_c in presents:
		var c := Compagnon.new()
		c.name = nom_c
		c.nom_compagnon = nom_c
		c.nom_affiche = nom_c
		c.pv_max = maxi(1, DonneesCompagnons.pv_max_de(nom_c))
		c.pv = c.pv_max
		zone.add_child(c)
		noeuds[nom_c] = c
	Equipe.etats = absents.duplicate(true)
	# Un petit script sur monde exposant "zone" comme Monde.
	var script_monde := GDScript.new()
	script_monde.source_code = "extends Node\nvar zone: Node\n"
	script_monde.reload()
	monde.set_script(script_monde)
	monde.add_to_group("monde")
	monde.zone = zone
	monde.add_child(zone)
	lanceur.add_child(monde)
	return {"monde": monde, "zone": zone, "compagnons": noeuds}


# Héros seul : aucune colonne Équipe, écran identique à avant ; en Niveau supérieur, héros montré d'abord.
func test_heros_seul_et_niveau_superieur() -> void:
	var sauve := _sauver_etat()
	Progression.reinitialiser()
	Equipe.reinitialiser()
	var monde := Node.new()
	lanceur.add_child(monde)
	var f: FenetreStats = GrandMenu.ouvrir_onglet(monde, GrandMenu.SYSTEME)
	await _images()
	egal(f._colonne_equipe, null, "Héros seul : aucune colonne Équipe attendue")
	egal(f._bloc_points, null, "Héros seul : aucune ligne Points attendue")
	f.fermer()
	await _images(1)
	monde.queue_free()
	# Avec un compagnon et ouverture Niveau supérieur : le héros est montré d'abord.
	var ctx := _creer_monde_equipe(["Lysa"], {})
	var f2 := FenetreStats.ouvrir(ctx["monde"], true)
	await _images()
	verifier(f2._colonne_equipe != null, "Avec Lysa, la colonne Équipe doit exister")
	egal(f2.personne, "", "Après Niveau supérieur, le héros doit être montré d'abord")
	f2.fermer()
	await _images(1)
	ctx["monde"].queue_free()
	_restaurer_etat(sauve)


# Choisir Lysa affiche son titre, son niveau, son XP, ses vraies stats et son style.
func test_choisir_lysa_chiffres() -> void:
	var sauve := _sauver_etat()
	Progression.reinitialiser()
	Equipe.reinitialiser()
	var c_lysa := Progression.compagnon("Lysa")
	c_lysa["niveau"] = 2
	c_lysa["xp"] = 12
	Progression.reinitialiser_points("Lysa")
	var ctx := _creer_monde_equipe(["Lysa", "Sept"], {"Jin": {"attend": true, "lieu": "lisiere"}})
	var f: FenetreStats = GrandMenu.ouvrir_onglet(ctx["monde"], GrandMenu.SYSTEME)
	await _images()
	f._choisir_personne("Lysa")
	await _images(1)
	egal(f.titre.text, "ᛟ  Système — Lysa  ᛟ", "Titre attendu pour Lysa")
	egal(f.ligne_niveau.text, "Niveau 2", "Niveau de Lysa attendu")
	egal(f.texte_xp.text, "XP 12 / 50", "XP de Lysa attendue")
	egal(f.valeurs[0].text, "7", "Force de Lysa au niveau 2 auto")
	egal(f.valeurs[1].text, "12", "Agilité de Lysa au niveau 2 auto")
	egal(f.valeurs[2].text, "6", "Endurance de Lysa au niveau 2 auto")
	egal(f.valeurs[3].text, "9", "Esprit de Lysa au niveau 2 auto")
	egal(f._label_style.text, "Style : Agilité et Esprit", "Style de Lysa sans répétition attendu")
	f.fermer()
	await _images(1)
	ctx["monde"].queue_free()
	_restaurer_etat(sauve)


# En mode automatique : boutons −, + et Valider éteints et sans effet.
func test_automatiques_plus_moins_sans_effet() -> void:
	var sauve := _sauver_etat()
	Progression.reinitialiser()
	Equipe.reinitialiser()
	Progression.compagnon("Lysa")["niveau"] = 2
	Progression.reinitialiser_points("Lysa")
	var ctx := _creer_monde_equipe(["Lysa"], {})
	var f: FenetreStats = GrandMenu.ouvrir_onglet(ctx["monde"], GrandMenu.SYSTEME)
	await _images()
	f._choisir_personne("Lysa")
	await _images(1)
	verifier(f._boutons_plus[0].disabled and f._boutons_moins[0].disabled, "Boutons + et − doivent être éteints en auto")
	verifier(f.bouton_valider.disabled, "Valider doit être éteint en auto")
	var agilite_avant := Progression.valeur_de("Lysa", "agilite")
	f.choix = 1
	f.ajouter_point()
	f.retirer_point()
	f.valider()
	egal(Progression.valeur_de("Lysa", "agilite"), agilite_avant, "En auto, + et − ne doivent rien changer")
	f.fermer()
	await _images(1)
	ctx["monde"].queue_free()
	_restaurer_etat(sauve)


# En mode à la main : ajouter, valider, les points restent au retour en automatique.
func test_a_la_main_et_retour_auto() -> void:
	var sauve := _sauver_etat()
	Progression.reinitialiser()
	Equipe.reinitialiser()
	Progression.compagnon("Lysa")["niveau"] = 2
	Progression.regler_auto("Lysa", false)
	Progression.reinitialiser_points("Lysa")
	var ctx := _creer_monde_equipe(["Lysa"], {})
	var f: FenetreStats = GrandMenu.ouvrir_onglet(ctx["monde"], GrandMenu.SYSTEME)
	await _images()
	f._choisir_personne("Lysa")
	await _images(1)
	egal(f.points_restants(), 3, "Lysa niveau 2 à la main doit avoir 3 points")
	f.choix = 0
	f.ajouter_point()
	f.ajouter_point()
	egal(f.en_attente["force"], 2, "2 points doivent être en attente sur Force")
	egal(f.points_restants(), 1, "Il doit rester 1 point à répartir")
	f.valider()
	egal(Progression.valeur_de("Lysa", "force"), 9, "Force de Lysa doit passer à 9 après Valider")
	egal(Progression.points_de("Lysa"), 1, "Il doit rester 1 point non placé")
	f._regler_auto(true)
	egal(Progression.valeur_de("Lysa", "force"), 9, "Les points placés à la main doivent rester en repassant en auto")
	egal(Progression.points_de("Lysa"), 0, "Le point restant doit être placé automatiquement")
	f.fermer()
	await _images(1)
	ctx["monde"].queue_free()
	_restaurer_etat(sauve)


# Réinitialiser demande un 2e appui ; changer de personne annule la confirmation ; actualise pv_max.
func test_reinitialiser_deuxieme_appui() -> void:
	var sauve := _sauver_etat()
	Progression.reinitialiser()
	Equipe.reinitialiser()
	Progression.compagnon("Lysa")["niveau"] = 3
	Progression.regler_auto("Lysa", false)
	Progression.reinitialiser_points("Lysa")
	Progression.repartir_de("Lysa", {"endurance": 3})
	var ctx := _creer_monde_equipe(["Lysa"], {})
	var lysa: Compagnon = ctx["compagnons"]["Lysa"]
	lysa.actualiser_pv_max()
	var pv_avec_endu := lysa.pv_max
	var f: FenetreStats = GrandMenu.ouvrir_onglet(ctx["monde"], GrandMenu.SYSTEME)
	await _images()
	f._choisir_personne("Lysa")
	await _images(1)
	f._sur_clic_reinit()
	egal(f._bouton_reinit.text, "Appuie encore pour confirmer", "1er appui doit demander confirmation")
	egal(Progression.valeur_de("Lysa", "endurance"), 9, "1er appui ne doit pas réinitialiser")
	f._choisir_personne("")
	f._choisir_personne("Lysa")
	egal(f._bouton_reinit.text, "Tout réinitialiser", "Changer de personne doit annuler la confirmation")
	f._sur_clic_reinit()
	f._sur_clic_reinit()
	egal(Progression.valeur_de("Lysa", "endurance"), 6, "2e appui doit réinitialiser les points")
	egal(Progression.points_de("Lysa"), 6, "Tous les points doivent redevenir disponibles")
	verifier(lysa.pv_max < pv_avec_endu, "actualiser_pv_max doit réduire les PV max après réinitialisation")
	verifier(f._bouton_reinit.disabled, "Tout réinitialiser doit être éteint quand aucun point n'est placé")
	f.fermer()
	await _images(1)
	ctx["monde"].queue_free()
	_restaurer_etat(sauve)


# Un compagnon absent est réglable et sa vie affichée ne dépasse jamais son maximum.
func test_absent_reglable_et_pv_plafonnes() -> void:
	var sauve := _sauver_etat()
	Progression.reinitialiser()
	Equipe.reinitialiser()
	Progression.compagnon("Jin")["niveau"] = 2
	Progression.regler_auto("Jin", false)
	Progression.reinitialiser_points("Jin")
	var pv_max_jin := DonneesCompagnons.pv_max_de("Jin")
	var ctx := _creer_monde_equipe([], {"Jin": {"attend": true, "lieu": "lisiere", "pv": pv_max_jin + 50}})
	var f: FenetreStats = GrandMenu.ouvrir_onglet(ctx["monde"], GrandMenu.SYSTEME)
	await _images()
	var entree_jin: Dictionary = f._cartes_equipe[1]
	verifier(entree_jin["info"].text.contains("%d PV" % pv_max_jin), "La vie d'un absent ne doit jamais dépasser son max")
	f._choisir_personne("Jin")
	await _images(1)
	f.choix = 0
	f.ajouter_point()
	f.valider()
	egal(Progression.valeur_de("Jin", "force"), 10, "Un compagnon absent doit être réglable")
	f.fermer()
	await _images(1)
	ctx["monde"].queue_free()
	_restaurer_etat(sauve)


# Navigation complète au clavier : Stats -> Points -> Équipe -> changer personne -> Stats.
func test_navigation_clavier() -> void:
	var sauve := _sauver_etat()
	Progression.reinitialiser()
	Equipe.reinitialiser()
	Progression.compagnon("Lysa")["niveau"] = 2
	Progression.reinitialiser_points("Lysa")
	var ctx := _creer_monde_equipe(["Lysa"], {})
	var f: FenetreStats = GrandMenu.ouvrir_onglet(ctx["monde"], GrandMenu.SYSTEME)
	await _images()
	egal(f._zone_clavier, "stats", "Départ sur les stats")
	_touche(KEY_UP)
	await _images(1)
	egal(f._zone_clavier, "equipe", "↑ depuis la 1re stat du héros va à la colonne Équipe")
	_touche(KEY_DOWN)
	await _images(1)
	egal(f.personne, "Lysa", "↓ dans Équipe sélectionne Lysa")
	_touche(KEY_RIGHT)
	await _images(1)
	egal(f._zone_clavier, "stats", "→ depuis Équipe revient aux stats")
	_touche(KEY_UP)
	await _images(1)
	egal(f._zone_clavier, "points", "↑ depuis la 1re stat d'un compagnon va sur la ligne Points")
	_touche(KEY_RIGHT)
	await _images(1)
	egal(f._est_auto("Lysa"), false, "→ sur Points passe en mode à la main")
	_touche(KEY_LEFT)
	await _images(1)
	egal(f._est_auto("Lysa"), true, "← sur Points repasse en mode automatique")
	_touche(KEY_RIGHT)
	_touche(KEY_RIGHT)
	await _images(1)
	egal(f._focus_points, 1, "→ depuis à la main sélectionne Tout réinitialiser")
	_touche(KEY_E)
	await _images(1)
	egal(f._bouton_reinit.text, "Appuie encore pour confirmer", "E sur Tout réinitialiser demande confirmation")
	_touche(KEY_DOWN)
	await _images(1)
	egal(f._zone_clavier, "stats", "↓ depuis Points revient aux stats")
	f.fermer()
	await _images(1)
	ctx["monde"].queue_free()
	_restaurer_etat(sauve)


# Changer de personne oublie les points en attente ; le héros marche comme avant.
func test_changement_personne_oublie_attente_et_heros() -> void:
	var sauve := _sauver_etat()
	Progression.reinitialiser()
	Equipe.reinitialiser()
	Progression.points = 3
	var ctx := _creer_monde_equipe(["Lysa"], {})
	var f: FenetreStats = GrandMenu.ouvrir_onglet(ctx["monde"], GrandMenu.SYSTEME)
	await _images()
	f.choix = 0
	f.ajouter_point()
	egal(f.en_attente["force"], 1, "1 point en attente pour le héros")
	f._choisir_personne("Lysa")
	egal(f.en_attente["force"], 0, "Changer de personne doit oublier les points en attente")
	f._choisir_personne("")
	f.ajouter_point()
	f.valider()
	egal(Progression.valeur("force"), 6, "Le héros doit pouvoir valider ses points comme avant")
	egal(Progression.points, 2, "Les points du héros doivent diminuer après validation")
	f.fermer()
	await _images(1)
	ctx["monde"].queue_free()
	_restaurer_etat(sauve)


# Rien ne sort de l'écran en taille normale et très grande, avec zoom proche et 4 personnes.
func test_tient_dans_ecran_normale_et_tres_grand() -> void:
	var sauve := _sauver_etat()
	Progression.reinitialiser()
	Equipe.reinitialiser()
	Progression.compagnon("Lysa")["niveau"] = 2
	Progression.reinitialiser_points("Lysa")
	Reglages.zoom = "proche"
	var ctx := _creer_monde_equipe(["Lysa", "Sept"], {"Jin": {"attend": true, "lieu": "lisiere"}})
	for taille in ["normal", "tres_grand"]:
		Reglages.changer_taille_texte(taille)
		var f: FenetreStats = GrandMenu.ouvrir_onglet(ctx["monde"], GrandMenu.SYSTEME)
		await _images()
		f._choisir_personne("Lysa")
		await _images(1)
		f._sur_clic_reinit()
		await _images(1)
		var ecran := lanceur.get_viewport().get_visible_rect().size
		var min_cadre := f.cadre.get_combined_minimum_size()
		verifier(f.cadre.size.x <= ecran.x and f.cadre.size.y <= ecran.y, "Déborde de l'écran en %s (%s > %s, min=%s)" % [taille, f.cadre.size, ecran, min_cadre])
		verifier(min_cadre.x <= f.cadre.size.x + 1, "Déborde en largeur en %s (%d > %d)" % [taille, min_cadre.x, f.cadre.size.x])
		verifier(min_cadre.y <= f.cadre.size.y + 1, "Déborde en hauteur en %s (%d > %d)" % [taille, min_cadre.y, f.cadre.size.y])
		f.fermer()
		await _images(1)
	ctx["monde"].queue_free()
	_restaurer_etat(sauve)


# Calcule le rectangle des pixels visibles d'une Apparence dans les coordonnées de son parent.
func _boite_apparence(a: Apparence) -> Rect2:
	var boite := Rect2()
	var trouve := false
	for calque in a.calques + a.calques_equipement:
		if not calque.visible or calque.texture == null:
			continue
		var img := calque.texture.get_image()
		if img == null:
			continue
		var fw := calque.texture.get_width() / calque.hframes
		var fh := calque.texture.get_height() / calque.vframes
		var ox := calque.frame_coords.x * fw
		var oy := calque.frame_coords.y * fh
		for py in fh:
			for px in fw:
				if img.get_pixel(ox + px, oy + py).a > 0.1:
					var pos := a.position + calque.position + calque.offset - Vector2(fw / 2.0, fh / 2.0) + Vector2(px, py)
					if not trouve:
						boite = Rect2(pos, Vector2(1, 1))
						trouve = true
					else:
						boite = boite.expand(pos + Vector2(1, 1)).merge(Rect2(pos, Vector2(1, 1)))
	return boite


# Chaque portrait montre la personne entière (tête aux pieds, cheveux et sac) et aucune carte ne sort du cadre.
func test_portraits_entiers_et_cartes_dans_cadre() -> void:
	var sauve := _sauver_etat()
	Progression.reinitialiser()
	Equipe.reinitialiser()
	Reglages.zoom = "proche"
	var ctx := _creer_monde_equipe(["Lysa"], {"Sept": {"attend": true, "lieu": "maison"}, "Jin": {"attend": true, "lieu": "lisiere"}})
	for taille in ["normal", "tres_grand"]:
		Reglages.changer_taille_texte(taille)
		var f: FenetreStats = GrandMenu.ouvrir_onglet(ctx["monde"], GrandMenu.SYSTEME)
		await _images()
		f._choisir_personne("Jin")
		await _images(1)
		egal(f._cartes_equipe.size(), 4, "4 cartes doivent tenir dans la colonne Équipe")
		verifier(f._colonne_equipe.size.x <= 104.5, "Colonne Équipe trop large en %s (%s > 104)" % [taille, f._colonne_equipe.size.x])
		var rect_cadre := f.cadre.get_global_rect()
		for entree in f._cartes_equipe:
			var qui: String = entree["qui"]
			var carte: PanelContainer = entree["carte"]
			var portrait: Control = entree["portrait"]
			var rect_carte := carte.get_global_rect()
			verifier(rect_cadre.encloses(rect_carte), "Carte de %s sort du cadre en %s (%s hors %s)" % [qui, taille, rect_carte, rect_cadre])
			var a := portrait.get_child(0) as Apparence
			var boite := _boite_apparence(a)
			verifier(boite.size != Vector2.ZERO, "Dessin vide pour %s" % qui)
			verifier(boite.position.y >= 0.0 and boite.end.y <= portrait.size.y, "Portrait coupé en hauteur pour %s en %s (%s vs %s)" % [qui, taille, boite, portrait.size])
			verifier(boite.position.x >= 0.0 and boite.end.x <= portrait.size.x, "Portrait coupé en largeur pour %s en %s (%s vs %s)" % [qui, taille, boite, portrait.size])
			if entree["absent"]:
				verifier(portrait.modulate.is_equal_approx(Color(0.55, 0.55, 0.55, 0.65)), "Portrait absent doit être grisé")
				verifier(entree["nom"].get_theme_color("font_color").is_equal_approx(StyleMenu.TEXTE_PALE), "Nom absent doit rester pâle")
				var label_lieu: Label = entree["lieu"]
				verifier(label_lieu != null, "La carte d'un absent doit afficher son lieu")
				verifier(rect_carte.encloses(label_lieu.get_global_rect()), "Le lieu de %s sort de sa carte en %s" % [qui, taille])
				egal(label_lieu.get_visible_line_count(), label_lieu.get_line_count(), "Le lieu de %s est coupé en %s" % [qui, taille])
				if qui == "Sept":
					egal(label_lieu.text, "À la maison", "Texte d'absence à la maison faux")
					verifier(label_lieu.get_theme_color("font_color").is_equal_approx(StyleMenu.TEXTE_PALE), "« À la maison » doit être pâle")
				elif qui == "Jin":
					egal(label_lieu.text, "Attend à la Lisière", "Texte d'absence à la Lisière faux")
					verifier(label_lieu.get_theme_color("font_color").is_equal_approx(StyleMenu.OR), "Le lieu d'attente doit être en doré")
			else:
				egal(entree["lieu"], null, "Un membre présent ne doit pas avoir de 3e ligne de lieu")
		f.fermer()
		await _images(1)
	ctx["monde"].queue_free()
	_restaurer_etat(sauve)
