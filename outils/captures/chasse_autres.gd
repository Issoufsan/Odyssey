# chasse_autres.gd : mesure et photographie toutes les fenêtres de la zone dans les 4 cas (640x360, 640x400 x normal, tres_grand).
extends Node

const DOSSIER := "res://captures/chasse_autres/"
const CAS := [
	["640x360", Vector2i(1280, 720), "normal"],
	["640x360", Vector2i(1280, 720), "tres_grand"],
	["640x400", Vector2i(1280, 800), "normal"],
	["640x400", Vector2i(1280, 800), "tres_grand"],
]


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))
	await get_tree().process_frame
	await get_tree().process_frame
	get_window().mode = Window.MODE_WINDOWED
	get_window().borderless = false
	for cas in CAS:
		var nom_res: String = cas[0]
		var win_size: Vector2i = cas[1]
		var t_texte: String = cas[2]
		get_window().size = win_size
		Reglages.taille_texte = t_texte
		Reglages.taille_texte_changee.emit()
		await get_tree().create_timer(0.25).timeout
		var vp := get_viewport().get_visible_rect().size
		print("=== CAS %s | texte=%s | win=%s | vp=%s | scale_size=%s | echelle_ui=%s ===" % [
			nom_res, t_texte, get_window().size, vp, get_window().content_scale_size, Reglages.echelle_interface()
		])
		await _tester_menu_depart(nom_res, t_texte, vp)
		await _tester_createur(nom_res, t_texte, vp)
		await _tester_voyage(nom_res, t_texte, vp)
		await _tester_carte(nom_res, t_texte, vp)
		await _tester_dialogue(nom_res, t_texte, vp)
		await _tester_sommeil(nom_res, t_texte, vp)
		await _tester_cadre_taches(nom_res, t_texte, vp)
		await _tester_coffre(nom_res, t_texte, vp)
		await _tester_boutique(nom_res, t_texte, vp)
	await _tester_plein_ecran()
	print("=== FIN CHASSE ===")
	get_tree().quit()


func _nom_police(ctrl: Control) -> String:
	var f: Font = ctrl.get_theme_font("normal_font") if ctrl is RichTextLabel else ctrl.get_theme_font("font")
	if f == null:
		return "null"
	if f.resource_path != "":
		return f.resource_path.get_file()
	return f.get_class()


func _taille_police(ctrl: Control) -> int:
	if ctrl is RichTextLabel:
		return ctrl.get_theme_font_size("normal_font_size")
	return ctrl.get_theme_font_size("font_size")


func _verifier_debordement(nom_fen: String, ctrl: Control, vp: Vector2) -> void:
	var r := ctrl.get_global_rect()
	var deborde := r.position.x < -0.5 or r.position.y < -0.5 or r.end.x > vp.x + 0.5 or r.end.y > vp.y + 0.5
	if deborde:
		print("  [DEBORDE] %s : rect=%s vp=%s" % [nom_fen, r, vp])
	else:
		print("  [OK_RECT] %s : rect=%s" % [nom_fen, r])


func _tester_menu_depart(nom_res: String, t_texte: String, vp: Vector2) -> void:
	var menu: MenuDepart = load("res://jeu/interface/menu_depart.tscn").instantiate()
	add_child(menu)
	await get_tree().create_timer(0.15).timeout
	print("  [MENU_DEPART principal] titre=(%s,%d) sous_titre=(%s,%d) btn0=(%s,%d) aide=(%s,%d) ajust=%.3f" % [
		_nom_police(menu.titre), _taille_police(menu.titre),
		_nom_police(menu.sous_titre), _taille_police(menu.sous_titre),
		_nom_police(menu.boutons[0]), _taille_police(menu.boutons[0]),
		_nom_police(menu.aide), _taille_police(menu.aide),
		menu.ajustement
	])
	_verifier_debordement("menu_principal.cadre", menu.cadre, vp)
	menu.afficher_page("reglages")
	await get_tree().create_timer(0.15).timeout
	print("  [MENU_DEPART reglages] ajust=%.3f pivot=%s apercu_boite=%s cadre=%s" % [
		menu.ajustement, menu._apercu_image.pivot_offset, menu._apercu_boite_carte.size, menu.cadre.get_global_rect()
	])
	_verifier_debordement("menu_reglages.cadre", menu.cadre, vp)
	if nom_res == "640x360" and t_texte == "tres_grand":
		get_viewport().get_texture().get_image().save_png(DOSSIER + "menu_reglages_640x360_tg.png")
	menu.afficher_page("principal")
	await get_tree().create_timer(0.1).timeout
	print("  [MENU_DEPART retour principal] ajust=%.3f btn0_font=%d" % [menu.ajustement, _taille_police(menu.boutons[0])])
	menu.afficher_page("nouvelle")
	await get_tree().create_timer(0.1).timeout
	print("  [MENU_DEPART nouvelle] echelle_cartes=%.3f carte0_rect=%s" % [menu.echelle_cartes, menu.boutons[0].get_global_rect()])
	_verifier_debordement("menu_nouvelle.cadre", menu.cadre, vp)
	var cp := CartePartie.new()
	cp.preparer(1, {
		"zone": {"nom": "Lisière de Valcreux"},
		"horloge": {"jour": 12, "heure": 23.75},
		"duree_jeu": 45000.0,
		"date_texte": "2026-12-23 01:07:00",
		"raison": "zone",
	}, "charger")
	menu.rangee_cartes.add_child(cp)
	cp.appliquer_style(true, menu.echelle_cartes)
	await get_tree().process_frame
	print("  [CARTE_PARTIE remplie] rect=%s min=%s lieu_font=%d details_font=%d" % [
		cp.get_global_rect(), cp.get_combined_minimum_size(),
		_taille_police(cp._label_lieu), _taille_police(cp._label_details)
	])
	menu.queue_free()
	await get_tree().process_frame


func _tester_createur(nom_res: String, t_texte: String, vp: Vector2) -> void:
	var cr: CreateurPersonnage = load("res://jeu/interface/createur_personnage.gd").new()
	add_child(cr)
	await get_tree().create_timer(0.15).timeout
	var lbl_nom: Label = cr.lignes_categories[0]["nom"]
	print("  [CREATEUR] onglet_font=(%s,%d) cat_font=%d btn_bas_font=%d aide_font=%d aide_rect=%s aide_text_w=%.1f" % [
		_nom_police(cr.boutons_onglets[0]), _taille_police(cr.boutons_onglets[0]),
		_taille_police(lbl_nom),
		_taille_police(cr.boutons_du_bas[0]),
		_taille_police(cr.aide), cr.aide.get_global_rect(),
		cr.aide.get_theme_font("font").get_string_size(cr.aide.text, HORIZONTAL_ALIGNMENT_LEFT, -1, _taille_police(cr.aide)).x
	])
	if nom_res == "640x400" and t_texte == "tres_grand":
		get_viewport().get_texture().get_image().save_png(DOSSIER + "createur_640x400_tg.png")
	cr.queue_free()
	await get_tree().process_frame


func _tester_voyage(nom_res: String, t_texte: String, vp: Vector2) -> void:
	var v: FenetreVoyage = FenetreVoyage.ouvrir(self)
	await get_tree().create_timer(0.1).timeout
	print("  [VOYAGE] liste_font=(%s,%d) cadre_rect=%s" % [
		_nom_police(v.liste), _taille_police(v.liste), v.cadre.get_global_rect()
	])
	_verifier_debordement("voyage.cadre", v.cadre, vp)
	get_tree().paused = false
	v.queue_free()
	await get_tree().process_frame


func _tester_carte(nom_res: String, t_texte: String, vp: Vector2) -> void:
	var cn: FenetreCarte = FenetreCarte.ouvrir(self)
	await get_tree().create_timer(0.1).timeout
	print("  [CARTE normal] note_rect=%s plaque_rect=%s" % [
		cn._label_note.get_global_rect(), cn.plaque.get_global_rect()
	])
	_verifier_debordement("carte_normal.note", cn._label_note, vp)
	cn.fermer()
	await get_tree().process_frame
	var c: FenetreCarte = FenetreCarte.choisir_attente(self, "Lysa", func(_r): pass)
	await get_tree().create_timer(0.15).timeout
	print("  [CARTE attente] plaque_rect=%s note_rect=%s nom_font=(%s,%d) touches_font=%d" % [
		c.plaque.get_global_rect(), c._label_note.get_global_rect(),
		_nom_police(c._label_nom), _taille_police(c._label_nom), _taille_police(c._label_touches)
	])
	c._ouvrir_confirmation()
	await get_tree().create_timer(0.1).timeout
	print("  [CARTE confirm] confirm_rect=%s btn_font=%d" % [
		c._cadre_confirm.get_global_rect(), _taille_police(c._btn_confirmer)
	])
	_verifier_debordement("carte.confirm", c._cadre_confirm, vp)
	if nom_res == "640x360" and t_texte == "tres_grand":
		get_viewport().get_texture().get_image().save_png(DOSSIER + "carte_confirm_640x360_tg.png")
	c.fermer()
	await get_tree().process_frame


func _tester_dialogue(nom_res: String, t_texte: String, vp: Vector2) -> void:
	var d: BoiteDialogue = BoiteDialogue.new()
	add_child(d)
	await get_tree().process_frame
	d.ouvrir(["Bonjour ! Voici une réplique assez longue pour tester le retour à la ligne et la hauteur de la boîte de dialogue."], "Aldren", ["Première réponse assez longue", "Deuxième réponse assez longue", "Troisième réponse assez longue"])
	d.ecrites = 99999.0
	d.texte.visible_characters = -1
	await get_tree().create_timer(0.1).timeout
	print("  [DIALOGUE] cadre_rect=%s nom_font=(%s,%d) texte_font=%d suite_font=%d texte_mf=%d" % [
		d.cadre.get_global_rect(), _nom_police(d.nom), _taille_police(d.nom),
		_taille_police(d.texte), _taille_police(d.suite), d.texte.mouse_filter
	])
	_verifier_debordement("dialogue.cadre", d.cadre, vp)
	d.queue_free()
	await get_tree().process_frame


func _tester_sommeil(nom_res: String, t_texte: String, vp: Vector2) -> void:
	var s: EcranSommeil = EcranSommeil.ouvrir(self)
	await get_tree().create_timer(0.1).timeout
	print("  [SOMMEIL] titre=(%s,%d) detail=%d pied=%d titre_rect=%s pied_rect=%s" % [
		_nom_police(s.titre), _taille_police(s.titre),
		_taille_police(s.detail), _taille_police(s.pied),
		s.titre.get_global_rect(), s.pied.get_global_rect()
	])
	_verifier_debordement("sommeil.pied", s.pied, vp)
	s.queue_free()
	await get_tree().process_frame


func _tester_cadre_taches(nom_res: String, t_texte: String, vp: Vector2) -> void:
	var t: CadreTaches = CadreTaches.new()
	add_child(t)
	await get_tree().process_frame
	t.titre.text = "Une quête avec un titre long"
	t.objectif.text = "▸ Aller parler à Odile sur la place du village de Valcreux"
	t.visible = true
	t._quete_suivie = "test"
	t._maj_affichage()
	await get_tree().process_frame
	print("  [TACHES] titre=(%s,%d) obj=%d cadre_rect=%s" % [
		_nom_police(t.titre), _taille_police(t.titre),
		_taille_police(t.objectif), t.cadre.get_global_rect()
	])
	t.queue_free()
	await get_tree().process_frame


func _tester_coffre(nom_res: String, t_texte: String, vp: Vector2) -> void:
	var r := Rangement.new()
	r.titre = "Coffre d'essai"
	r.cle = "test/coffre_chasse"
	r.taille_contenu = 16
	var f: FenetreInventaire = FenetreInventaire.ouvrir(self, r)
	await get_tree().create_timer(0.15).timeout
	print("  [COFFRE] titre_haut=(%s,%d) bulle_nom=%d msg=%d cadre_rect=%s" % [
		_nom_police(f.titre_haut), _taille_police(f.titre_haut),
		_taille_police(f.bulle_nom), _taille_police(f.message),
		f.cadre.get_global_rect()
	])
	_verifier_debordement("coffre.cadre", f.cadre, vp)
	if nom_res == "640x360" and t_texte == "tres_grand":
		get_viewport().get_texture().get_image().save_png(DOSSIER + "coffre_640x360_tg.png")
	f.fermer()
	r.queue_free()
	await get_tree().process_frame


func _tester_boutique(nom_res: String, t_texte: String, vp: Vector2) -> void:
	var f: FenetreInventaire = FenetreBoutique.ouvrir_boutique(self, "odile")
	await get_tree().create_timer(0.15).timeout
	var fb := f as FenetreBoutique
	var p_rect: Rect2 = fb.prix_haut[0].get_parent().get_global_rect() if fb.prix_haut.size() > 0 else Rect2()
	var c_rect: Rect2 = fb.cases_haut[0].get_global_rect() if fb.cases_haut.size() > 0 else Rect2()
	print("  [BOUTIQUE] prix_font=%d prix_rect=%s case0_rect=%s cadre_rect=%s" % [
		_taille_police(fb.prix_haut[0]) if fb.prix_haut.size() > 0 else -1,
		p_rect, c_rect, fb.cadre.get_global_rect()
	])
	_verifier_debordement("boutique.cadre", fb.cadre, vp)
	fb.fermer()
	await get_tree().process_frame


func _tester_plein_ecran() -> void:
	print("=== TEST PLEIN ECRAN ===")
	Reglages.plein_ecran = false
	Reglages.appliquer()
	await get_tree().create_timer(0.3).timeout
	print("  Fenetre: mode=%s win_size=%s scale_size=%s vp=%s" % [
		get_window().mode, get_window().size, get_window().content_scale_size, get_viewport().get_visible_rect().size
	])
	Reglages.plein_ecran = true
	Reglages.appliquer()
	await get_tree().create_timer(0.4).timeout
	print("  Plein ecran: mode=%s borderless=%s win_size=%s screen_size=%s scale_size=%s vp=%s" % [
		get_window().mode, get_window().borderless, get_window().size,
		DisplayServer.screen_get_size(get_window().current_screen),
		get_window().content_scale_size, get_viewport().get_visible_rect().size
	])
	Reglages.plein_ecran = false
	Reglages.appliquer()
	await get_tree().create_timer(0.3).timeout
	print("  Retour fenetre: mode=%s win_size=%s scale_size=%s vp=%s" % [
		get_window().mode, get_window().size, get_window().content_scale_size, get_viewport().get_visible_rect().size
	])
