extends Node

# Sonde de mesure pour la chasse aux bugs « plein écran, bords noirs, souris, menus ».
# N'appelle JAMAIS Reglages.enregistrer() ni Reglages.changer_*().

func _ready() -> void:
	print("=== DEBUT CHASSE ECRAN ===")
	_mesurer_ecrans()
	await _tester_plein_ecran()
	await _tester_menus_4_cas()
	print("=== FIN CHASSE ECRAN ===")
	get_tree().quit()


func _mesurer_ecrans() -> void:
	var n := DisplayServer.get_screen_count()
	print("Ecrans detectes: ", n)
	for i in n:
		print("  Ecran %d: size=%s usable=%s dpi=%d scale=%f" % [
			i, DisplayServer.screen_get_size(i), DisplayServer.screen_get_usable_rect(i),
			DisplayServer.screen_get_dpi(i), DisplayServer.screen_get_scale(i)
		])


func _etat_fenetre(etiquette: String) -> void:
	var w := get_window()
	var cs := w.content_scale_size
	var ech := Reglages.echelle_interface()
	var rendu := Vector2i(cs.x * int(ech), cs.y * int(ech))
	var diff: Vector2i = w.size - rendu
	print("[%s] mode=%d borderless=%s win=%s content_scale=%s ech=%.0f rendu=%s diff=%s vp=%s" % [
		etiquette, w.mode, w.borderless, w.size, cs, ech, rendu, diff, get_viewport().get_visible_rect().size
	])


func _tester_plein_ecran() -> void:
	var w := get_window()
	Reglages.plein_ecran = false
	Reglages.appliquer()
	w.size = Vector2i(1280, 720)
	await get_tree().create_timer(0.3).timeout
	_etat_fenetre("fenetre_1280x720")

	Reglages.plein_ecran = true
	Reglages.appliquer()
	_etat_fenetre("apres_plein_ecran_t0")
	await get_tree().process_frame
	_etat_fenetre("apres_plein_ecran_f1")
	await get_tree().create_timer(0.3).timeout
	_etat_fenetre("apres_plein_ecran_0.3s")

	if DisplayServer.get_screen_count() > 1:
		Reglages.plein_ecran = false
		Reglages.appliquer()
		await get_tree().create_timer(0.2).timeout
		w.current_screen = 1
		await get_tree().create_timer(0.2).timeout
		_etat_fenetre("ecran1_fenetre")
		Reglages.plein_ecran = true
		Reglages.appliquer()
		await get_tree().create_timer(0.3).timeout
		_etat_fenetre("ecran1_plein_ecran")
		Reglages.plein_ecran = false
		Reglages.appliquer()
		await get_tree().create_timer(0.2).timeout
		w.current_screen = 0
		await get_tree().create_timer(0.2).timeout


func _verifier_debordement(nom: String, ctrl: Control, vp: Vector2) -> void:
	if not is_instance_valid(ctrl):
		return
	var r := ctrl.get_global_rect()
	var m := ctrl.get_combined_minimum_size()
	var dep := r.position.x < -0.5 or r.position.y < -0.5 or r.end.x > vp.x + 0.5 or r.end.y > vp.y + 0.5
	if dep or m.x > vp.x + 0.5 or m.y > vp.y + 0.5:
		print("  !! DEBORDE [%s] rect=%s min=%s scale=%s vp=%s" % [nom, r, m, ctrl.scale, vp])


func _verifier_textes_et_chevauchements(racine: Node, prefixe: String, vp: Vector2) -> void:
	var pile: Array[Node] = [racine]
	while not pile.is_empty():
		var n: Node = pile.pop_back()
		for enf in n.get_children():
			pile.append(enf)
		if not (n is Control):
			continue
		var c := n as Control
		if not c.is_visible_in_tree():
			continue
		var r := c.get_global_rect()
		if r.size.x <= 0.0 or r.size.y <= 0.0:
			continue
		# Verifie debordement hors ecran pour boutons et labels
		if (c is Button or c is Label) and (r.position.x < -1.0 or r.position.y < -1.0 or r.end.x > vp.x + 1.0 or r.end.y > vp.y + 1.0):
			# Ignore les items caches dans un ScrollContainer
			var dans_scroll := false
			var p := c.get_parent()
			while p != null:
				if p is ScrollContainer:
					dans_scroll = true
					break
				p = p.get_parent()
			if not dans_scroll:
				print("  !! HORS_ECRAN [%s/%s] rect=%s vp=%s" % [prefixe, c.name, r, vp])
		# Verifie si un Label a un texte plus large que son rectangle (sans autowrap)
		if c is Label:
			var l := c as Label
			if l.autowrap_mode == TextServer.AUTOWRAP_OFF and l.text != "" and not l.clip_text:
				var pol := l.get_theme_font("font")
				var t := l.get_theme_font_size("font_size")
				if pol:
					var w_txt := pol.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, t).x
					if w_txt > l.size.x + 2.0:
						print("  !! TEXTE_DEPASSE [%s/%s] txt='%s' txt_w=%.1f > box_w=%.1f (font=%d)" % [prefixe, l.name, l.text.substr(0, 28), w_txt, l.size.x, t])


func _tester_menus_4_cas() -> void:
	var w := get_window()
	Reglages.plein_ecran = false
	Reglages.appliquer()
	w.mode = Window.MODE_WINDOWED
	for cas_ecran in [["640x400", Vector2i(1280, 800)], ["640x360", Vector2i(1280, 720)]]:
		var nom_e: String = cas_ecran[0]
		w.size = cas_ecran[1]
		w.content_scale_size = Vector2i(640, 400) if nom_e == "640x400" else Vector2i(640, 360)
		await get_tree().create_timer(0.15).timeout
		var vp := get_viewport().get_visible_rect().size
		for t in ["normal", "tres_grand"]:
			Reglages.taille_texte = t
			Reglages.taille_texte_changee.emit()
			print("--- CAS %s / %s (vp=%s) ---" % [nom_e, t, vp])

			# 1. MenuDepart (y compris nouvelle = cartes)
			var md: MenuDepart = load("res://jeu/interface/menu_depart.tscn").instantiate()
			add_child(md)
			await get_tree().process_frame
			await get_tree().process_frame
			for p in ["principal", "reglages", "affichage", "son", "nouvelle"]:
				md.afficher_page(p)
				await get_tree().process_frame
				await get_tree().process_frame
				_verifier_debordement("MenuDepart." + p + ".cadre", md.cadre, vp)
				_verifier_debordement("MenuDepart." + p + ".colonne", md.colonne, vp)
				_verifier_textes_et_chevauchements(md, "MenuDepart." + p, vp)
				if md.cadre and md.aide:
					var rc := md.cadre.get_global_rect()
					var ra := md.aide.get_global_rect()
					if rc.intersects(ra):
						print("  !! CHEVAUCHE [MenuDepart.%s] cadre=%s aide=%s" % [p, rc, ra])
			md.queue_free()
			await get_tree().process_frame

			# 2. FenetreStats avec compagnon
			var etats_sauv := Equipe.etats.duplicate(true)
			Equipe.etats["Lysa"] = {"pv": 50, "attend": true, "lieu": "maison"}
			var fs := FenetreStats.ouvrir(self)
			await get_tree().process_frame
			await get_tree().process_frame
			_verifier_debordement("FenetreStats.heros.cadre", fs.cadre, vp)
			var bande_s := fs.get_node_or_null("BandeOnglets") as Control
			if bande_s and fs.cadre and bande_s.get_global_rect().intersects(Rect2(fs.cadre.position, Vector2(fs.cadre.size.x, 4))):
				pass
			fs._choisir_personne("Lysa")
			await get_tree().process_frame
			await get_tree().process_frame
			_verifier_debordement("FenetreStats.Lysa.cadre", fs.cadre, vp)
			if bande_s and fs.cadre:
				var rb := bande_s.get_global_rect()
				var rc := fs.cadre.get_global_rect()
				if rb.end.y > rc.position.y + 4.0:
					print("  !! CHEVAUCHE [FenetreStats.Lysa] bande=%s cadre=%s" % [rb, rc])
			_verifier_textes_et_chevauchements(fs, "FenetreStats.Lysa", vp)
			fs.fermer()
			Equipe.etats = etats_sauv
			await get_tree().process_frame

			# 3. FenetreInventaire
			var fi := FenetreInventaire.ouvrir(self)
			await get_tree().process_frame
			await get_tree().process_frame
			_verifier_debordement("FenetreInventaire.cadre", fi.cadre, vp)
			_verifier_textes_et_chevauchements(fi, "FenetreInventaire", vp)
			fi.fermer()
			await get_tree().process_frame

			# 4. JournalQuetes
			var jq := JournalQuetes.ouvrir(self)
			await get_tree().process_frame
			await get_tree().process_frame
			_verifier_debordement("JournalQuetes.cadre", jq.cadre, vp)
			_verifier_textes_et_chevauchements(jq, "JournalQuetes", vp)
			jq.fermer()
			await get_tree().process_frame

			# 5. FenetreCarte
			var fc := FenetreCarte.ouvrir(self)
			await get_tree().process_frame
			await get_tree().process_frame
			_verifier_debordement("FenetreCarte.cadre", fc.cadre, vp)
			if fc._label_note:
				print("  DEBUG [FenetreCarte] dessin=%s plaque=%s note_pos=%s note_size=%s" % [fc.dessin.size, fc.plaque.size, fc._label_note.position, fc._label_note.size])
			_verifier_textes_et_chevauchements(fc, "FenetreCarte", vp)
			fc.fermer()
			await get_tree().process_frame

			# 6. CreateurPersonnage
			var cp: Node = load("res://jeu/interface/createur_personnage.tscn").instantiate()
			add_child(cp)
			await get_tree().process_frame
			await get_tree().process_frame
			_verifier_textes_et_chevauchements(cp, "CreateurPersonnage", vp)
			cp.queue_free()
			await get_tree().process_frame

			# 7. BoiteDialogue
			var bd := BoiteDialogue.new()
			add_child(bd)
			await get_tree().process_frame
			bd.ouvrir(["Ceci est un texte assez long pour tester la boite de dialogue en tres grand."], "Test", ["Oui, bien sur", "Non merci", "Peut-etre plus tard"])
			await get_tree().process_frame
			await get_tree().process_frame
			if bd.cadre:
				_verifier_debordement("BoiteDialogue.cadre", bd.cadre, vp)
			_verifier_textes_et_chevauchements(bd, "BoiteDialogue", vp)
			bd.queue_free()
			await get_tree().process_frame
