# menus_reglages.gd : photographie le menu principal, les pages de réglages et la pause, aux 3 tailles d'écran d'Issouf.
extends Node

const DOSSIER := "res://captures/menus_reglages/"                # Où ranger les photos.
const TAILLES := [Vector2i(640, 360), Vector2i(640, 400), Vector2i(768, 432)]   # Les 3 tailles d'image attendues.


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS                      # Continue même quand le menu pause met l'arbre en pause.
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))   # Crée le dossier.
	var avant_menus := Reglages.taille_menus                     # Sauvegarde en mémoire (sans toucher à reglages.cfg).
	for taille in TAILLES:                                       # Pour chaque taille d'image :
		get_window().size = taille                               # Taille directe (facteur 1×, image exacte).
		await get_tree().create_timer(0.3).timeout               # Le temps que la fenêtre change.
		for t in ["normal", "tres_grand"]:                       # Deux tailles de texte des menus.
			Reglages.taille_menus = t                            # (Sans enregistrer.)
			Reglages.taille_texte_changee.emit()
			var menu: MenuDepart = load("res://jeu/interface/menu_depart.tscn").instantiate()   # Le menu principal.
			add_child(menu)
			await get_tree().create_timer(0.4).timeout
			for page in ["", "reglages", "affichage", "son"]:    # Chaque page (« » = accueil).
				if page != "":
					menu.afficher_page(page)
				await get_tree().create_timer(0.25).timeout
				var nom: String = page if page != "" else "accueil"
				get_viewport().get_texture().get_image().save_png(DOSSIER + "%dx%d_%s_%s.png" % [taille.x, taille.y, t, nom])
			menu.queue_free()
			await get_tree().process_frame
			var pause: MenuDepart = load("res://jeu/interface/menu_depart.tscn").instantiate()   # Le menu pause.
			pause.mode = "pause"
			add_child(pause)
			await get_tree().create_timer(0.4).timeout
			get_viewport().get_texture().get_image().save_png(DOSSIER + "%dx%d_%s_pause.png" % [taille.x, taille.y, t])
			pause.fermer()
			await get_tree().process_frame
	Reglages.taille_menus = avant_menus                          # Remet le réglage d'avant.
	get_tree().quit()                                            # Fini.
