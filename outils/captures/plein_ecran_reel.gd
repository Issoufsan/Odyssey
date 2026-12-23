# plein_ecran_reel.gd : essaie le VRAI plein écran sur chaque écran et mesure les bords noirs réellement affichés.
# Tout est rose : on compte la partie rose de l'écran. AUCUNE photo n'est enregistrée (elle montrerait le bureau du joueur).
extends Node


func _ready() -> void:
	var couche := CanvasLayer.new()                              # Une couche au-dessus de tout,
	var rose := ColorRect.new()                                  #   avec un grand rectangle rose.
	rose.color = Color(1, 0, 1)
	rose.set_anchors_preset(Control.PRESET_FULL_RECT)
	couche.add_child(rose)
	add_child(couche)
	await _attendre(0.5)
	var w := get_window()
	if "--libre" in OS.get_cmdline_user_args():                  # « --libre » : essaie l'agrandissement libre au lieu d'entier.
		w.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	for e in DisplayServer.get_screen_count():                   # Chaque écran :
		if "--second" in OS.get_cmdline_user_args() and e == 0:  # « -- --second » : le 2e écran seulement.
			continue
		print("ECRAN %d pos=%s taille=%s" % [e, DisplayServer.screen_get_position(e), DisplayServer.screen_get_size(e)])
		for essai in (["plein"] if "--second" in OS.get_cmdline_user_args() else ["plein", "exclusif", "sans_bordure"]):      # Trois façons de remplir l'écran.
			w.mode = Window.MODE_WINDOWED                        # On repart d'une fenêtre sur cet écran.
			w.borderless = false
			w.size = Vector2i(1280, 720)
			w.position = DisplayServer.screen_get_position(e) + Vector2i(100, 100)
			await _attendre(0.4)
			match essai:
				"plein": w.mode = Window.MODE_FULLSCREEN
				"exclusif": w.mode = Window.MODE_EXCLUSIVE_FULLSCREEN
				"sans_bordure":
					w.borderless = true
					w.position = DisplayServer.screen_get_position(e)
					w.size = DisplayServer.screen_get_size(e)
			await _attendre(0.6)
			_mesurer(essai + " 0,6 s", e)
			await _attendre(0.8)
			_mesurer(essai + " 1,4 s", e)
			if "--tenir" in OS.get_cmdline_user_args():          # « --tenir » : reste affiché 5 s de plus (mesures de Windows).
				await _attendre(5.0)
				_mesurer(essai + " 6,4 s", e)
	get_tree().quit()                                            # Fini.


func _attendre(s: float) -> void:
	await get_tree().create_timer(s).timeout


# Cherche où commence et finit le rose sur la ligne et la colonne du milieu de l'écran.
func _mesurer(nom: String, e: int) -> void:
	var w := get_window()
	var img := DisplayServer.screen_get_image(e)                 # Gardée en mémoire seulement.
	var t := img.get_size()
	var g := 0
	while g < t.x and not _rose(img.get_pixel(g, t.y / 2)): g += 1
	var d := 0
	while d < t.x and not _rose(img.get_pixel(t.x - 1 - d, t.y / 2)): d += 1
	var h := 0
	while h < t.y and not _rose(img.get_pixel(t.x / 2, h)): h += 1
	var b := 0
	while b < t.y and not _rose(img.get_pixel(t.x / 2, t.y - 1 - b)): b += 1
	var f := w.get_final_transform()                             # Ce que Godot croit afficher (la souris suit ce calcul).
	print("  %s : fenetre=%s base=%s vue=%s echelle=%s decalage=%s bords g/d/h/b=%d/%d/%d/%d" % [nom, w.size, w.content_scale_size, w.get_visible_rect().size, f.get_scale(), f.origin, g, d, h, b])


func _rose(c: Color) -> bool:
	return c.r > 0.8 and c.g < 0.2 and c.b > 0.8
