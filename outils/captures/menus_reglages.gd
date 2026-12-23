# menus_reglages.gd : photographie le menu principal et les pages de réglages, à la taille de l'écran d'Issouf.
extends Node

const DOSSIER := "res://captures/menus_reglages/"                # Où ranger les photos.


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))   # Crée le dossier.
	get_window().size = Vector2i(1280, 800)                      # Même forme que son écran (640 × 400 en image).
	await get_tree().create_timer(0.3).timeout                   # Le temps que la fenêtre change.
	for t in ["normal", "tres_grand"]:                           # Deux tailles de texte.
		Reglages.taille_menus = t                                # (Sans enregistrer.)
		Reglages.taille_texte_changee.emit()
		var menu: MenuDepart = load("res://jeu/interface/menu_depart.tscn").instantiate()   # Le menu.
		add_child(menu)
		await get_tree().create_timer(0.5).timeout
		for page in ["", "reglages", "affichage", "son"]:        # Chaque page (« » = la première).
			if page != "":
				menu.afficher_page(page)
			await get_tree().create_timer(0.3).timeout
			get_viewport().get_texture().get_image().save_png(DOSSIER + "%s_%s.png" % [t, page if page != "" else "accueil"])
		menu.queue_free()
		await get_tree().process_frame
	get_tree().quit()                                            # Fini.
