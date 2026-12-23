# chasse_sac.gd : sonde et captures pour la chasse aux bugs du grand menu (Tab).
extends Node

const DOSSIER := "res://captures/chasse_sac/"


func _ready() -> void:
	get_tree().create_timer(20.0).timeout.connect(func(): print("TIMEOUT"); get_tree().quit())
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))

	Equipe.reinitialiser()
	Progression.reinitialiser()
	Progression.points = 3
	Sac.reinitialiser()
	Sac.agrandir(20)
	Sac.ajouter("potion_soin", 5)
	Sac.ajouter("epee_fer", 1)
	Sac.ajouter("pomme", 3)
	EtatHeros.pieces = 42

	var monde := Node2D.new()
	monde.name = "Monde"
	monde.add_to_group("monde")
	var zone := Node2D.new()
	zone.name = "Zone"
	monde.add_child(zone)
	var script_monde := GDScript.new()
	script_monde.source_code = "extends Node2D\nvar zone: Node2D\nvar heros: Node2D\n"
	script_monde.reload()
	monde.set_script(script_monde)
	monde.zone = zone
	add_child(monde)

	var c_lysa := Compagnon.new()
	c_lysa.nom_compagnon = "Lysa"
	zone.add_child(c_lysa)
	var c_sept := Compagnon.new()
	c_sept.nom_compagnon = "Sept"
	zone.add_child(c_sept)

	Equipe.etats["Jin"] = {"pv": 45, "attend": true, "carte": "", "case": [0, 0], "lieu": "maison"}
	Progression.compagnon("Lysa")["points"] = 2
	Progression.compagnon("Sept")["points"] = 2
	Progression.compagnon("Jin")["points"] = 2

	Quetes.reinitialiser()
	Quetes.ajouter("chapeau_lena")
	Amitie.reinitialiser()
	Amitie.ajouter("Léna", 20)
	Amitie.ajouter("Maître Aldren", 50)

	# 1. Test des tailles d'image / bandes noires possibles dans Reglages
	print("=== REGLAGES TAILLE_IMAGE ===")
	for res in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2560, 1600), Vector2i(1366, 768), Vector2i(2048, 1280), Vector2i(1707, 1067)]:
		var f_img := Reglages.facteur_image(Reglages.BASE_INTERFACE, res)
		var t_img := Reglages.taille_image(Reglages.BASE_INTERFACE, res)
		var reste: Vector2i = res - t_img * f_img
		print("res=%s -> facteur=%d taille_image=%s pixels_noirs=%s" % [str(res), f_img, str(t_img), str(reste)])

	# 2. Test 3 écrans x 2 tailles de texte des menus
	var configs := [
		["640x360", Vector2i(1280, 720), "normal"],
		["640x360", Vector2i(1280, 720), "tres_grand"],
		["640x400", Vector2i(1280, 800), "normal"],
		["640x400", Vector2i(1280, 800), "tres_grand"],
		["768x432", Vector2i(1536, 864), "normal"],
		["768x432", Vector2i(1536, 864), "tres_grand"],
	]

	for cfg in configs:
		var nom_ecran: String = cfg[0]
		var win_size: Vector2i = cfg[1]
		var taille_txt: String = cfg[2]
		get_window().size = win_size
		Reglages.taille_menus = taille_txt
		Reglages.taille_texte_changee.emit()
		await get_tree().create_timer(0.2).timeout
		var ecran := get_viewport().get_visible_rect().size
		print("\n=== CONFIG %s | txt=%s | visible=%s ===" % [nom_ecran, taille_txt, str(ecran)])

		await _tester_systeme(monde, nom_ecran, taille_txt, ecran)
		await _tester_heros(monde, nom_ecran, taille_txt, ecran)
		await _tester_journal(monde, nom_ecran, taille_txt, ecran)
		await _tester_carte(monde, nom_ecran, taille_txt, ecran)

	# 3. Test changement dynamique de taille de texte sur FenetreStats ouverte
	get_window().size = Vector2i(1280, 720)
	Reglages.taille_menus = "normal"
	Reglages.taille_texte_changee.emit()
	await get_tree().create_timer(0.15).timeout
	var fs := FenetreStats.ouvrir(monde)
	await get_tree().process_frame
	await get_tree().process_frame
	var font_avant := fs.titre.get_theme_font_size("font_size")
	Reglages.taille_menus = "tres_grand"
	Reglages.taille_texte_changee.emit()
	await get_tree().process_frame
	var font_apres := fs.titre.get_theme_font_size("font_size")
	print("\n=== SYS DYNAMIQUE taille_texte: font_avant=%d font_apres=%d (identique=%s) ===" % [font_avant, font_apres, str(font_avant == font_apres)])
	fs.fermer()
	await get_tree().process_frame

	get_tree().quit()


func _tester_systeme(monde: Node, nom_ecran: String, taille_txt: String, ecran: Vector2) -> void:
	var f := FenetreStats.ouvrir(monde)
	await get_tree().process_frame
	await get_tree().process_frame
	var bande := f.get_node_or_null("BandeOnglets") as Control
	for p in ["", "Lysa", "Sept", "Jin"]:
		if p != "":
			f._choisir_personne(p)
		await get_tree().process_frame
		await get_tree().process_frame
		var r := f.cadre.get_global_rect()
		var m := f.cadre.get_combined_minimum_size()
		var b_rect := bande.get_global_rect() if bande else Rect2()
		var pied_rect := f.pied.get_global_rect()
		var pd_rect := f._pied_droite.get_global_rect()
		var hors_bas := r.end.y > ecran.y
		var chevauche_bande := bande != null and r.position.y < b_rect.end.y - 4.0
		var chevauche_pied := pied_rect.intersects(pd_rect)
		print("SYS [%s|%s|%s] cadre=%s scale=%s min=%s bande_end_y=%.1f hors_bas=%s chev_bande=%s chev_pied=%s" % [
			nom_ecran, taille_txt, p if p != "" else "Heros",
			str(r), str(f.cadre.scale), str(m), b_rect.end.y, str(hors_bas), str(chevauche_bande), str(chevauche_pied)
		])
		if nom_ecran == "640x360" and taille_txt == "tres_grand" and p in ["", "Lysa"]:
			var suffixe := "heros" if p == "" else "lysa"
			get_viewport().get_texture().get_image().save_png(DOSSIER + "systeme_%s_640x360_tres_grand.png" % suffixe)
		if p == "Lysa":
			# Teste confirmation Tout réinitialiser
			f._regler_auto(false)
			f.ajouter_point()
			f.valider()
			f._sur_clic_reinit()
			await get_tree().process_frame
			var r_conf := f.cadre.get_global_rect()
			var m_conf := f.cadre.get_combined_minimum_size()
			print("SYS [%s|%s|Lysa_conf_reinit] cadre=%s min=%s reinit_rect=%s" % [
				nom_ecran, taille_txt, str(r_conf), str(m_conf), str(f._bouton_reinit.get_global_rect())
			])
			f._confirmation_reinit = false
			f._regler_auto(true)
			await get_tree().process_frame
	# Teste survol souris sur ligne_stat pendant _zone_clavier == "equipe"
	f._zone_clavier = "equipe"
	f.lignes[2].mouse_entered.emit()
	await get_tree().process_frame
	print("SYS [%s|%s] hover_stat_depuis_equipe: choix=%d zone_clavier=%s" % [nom_ecran, taille_txt, f.choix, f._zone_clavier])
	f.fermer()
	await get_tree().process_frame


func _tester_heros(monde: Node, nom_ecran: String, taille_txt: String, ecran: Vector2) -> void:
	var f := FenetreInventaire.ouvrir(monde)
	await get_tree().process_frame
	await get_tree().process_frame
	f.choisir_personne("Sept")
	await get_tree().process_frame
	await get_tree().process_frame
	var r := f.cadre.get_global_rect()
	var m := f.cadre.get_combined_minimum_size()
	var pe_rect := f._rect_case([FenetreInventaire.POINTS, 3])
	var pe_trouve := f.case_sous(pe_rect.get_center())
	var ce0: Rect2 = f.cartes_equipe[0].get_global_rect()
	print("HEROS_SEPT [%s|%s] cadre=%s scale=%s min=%s carte0_w=%.1f plaque_el=%s case_sous=%s" % [
		nom_ecran, taille_txt, str(r), str(f.cadre.scale), str(m), ce0.size.x, str(pe_rect), str(pe_trouve)
	])
	if nom_ecran == "640x360" and taille_txt == "tres_grand":
		get_viewport().get_texture().get_image().save_png(DOSSIER + "heros_sept_640x360_tres_grand.png")
	f.fermer()
	await get_tree().process_frame


func _tester_journal(monde: Node, nom_ecran: String, taille_txt: String, ecran: Vector2) -> void:
	var f := JournalQuetes.ouvrir(monde)
	await get_tree().process_frame
	await get_tree().process_frame
	f.changer_onglet(JournalQuetes.LIENS)
	f.filtre_lieu = "Valcreux"
	f.remplir()
	await get_tree().process_frame
	await get_tree().process_frame
	var r := f.cadre.get_global_rect()
	var m := f.cadre.get_combined_minimum_size()
	var c_rect := f.compteur.get_global_rect()
	var l_rect := f.onglet_liens.get_global_rect()
	var hors := r.end.x > ecran.x or r.end.y > ecran.y
	print("JOURNAL_LIENS [%s|%s] cadre=%s min=%s liens_end_x=%.1f compteur=%s hors=%s" % [
		nom_ecran, taille_txt, str(r), str(m), l_rect.end.x, str(c_rect), str(hors)
	])
	if nom_ecran == "640x360" and taille_txt == "tres_grand":
		get_viewport().get_texture().get_image().save_png(DOSSIER + "journal_liens_640x360_tres_grand.png")
	f.fermer()
	await get_tree().process_frame


func _tester_carte(monde: Node, nom_ecran: String, taille_txt: String, ecran: Vector2) -> void:
	var f := FenetreCarte.ouvrir(monde)
	await get_tree().process_frame
	await get_tree().process_frame
	var r := f.cadre.get_global_rect()
	var d_rect := f.dessin.get_global_rect()
	var n_rect := f._label_note.get_global_rect()
	var note_dans_dessin := d_rect.encloses(n_rect)
	var hors := r.end.x > ecran.x or r.end.y > ecran.y
	print("CARTE [%s|%s] cadre=%s note=%s dans_dessin=%s hors=%s" % [
		nom_ecran, taille_txt, str(r), str(n_rect), str(note_dans_dessin), str(hors)
	])
	f.fermer()
	await get_tree().process_frame
