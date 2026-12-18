# test_reglages.gd : le zoom de l'image et l'enregistrement des réglages.

extends TestBase


func test_zooms() -> void:
	var ancien := Reglages.zoom
	for z in Reglages.ZOOMS:
		Reglages.zoom = z
		Reglages.appliquer()
		egal(arbre().root.content_scale_size, Reglages.ZOOMS[z], "Zoom « %s » mal appliqué" % z)
		var e := Reglages.echelle()
		verifier(e >= 1.0 and e == floorf(e), "Échelle %s pas un entier ≥ 1 (zoom %s)" % [e, z])
	Reglages.zoom = ancien
	Reglages.appliquer()


func test_tailles_d_ecran_courantes() -> void:
	# Pour chaque écran courant, le zoom normal doit tenir avec un agrandissement entier.
	for taille in [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160)]:
		for z in Reglages.ZOOMS:
			var base: Vector2i = Reglages.ZOOMS[z]
			var e := mini(taille.x / base.x, taille.y / base.y)
			verifier(e >= 1, "L'image en zoom %s ne tient pas dans un écran %s" % [z, str(taille)])


# Bug du 10/12 (machine virtuelle d'un testeur) : fenêtre 1920 × 1080 sur un écran plus petit = image petite au milieu du noir.
func test_fenetre_tient_dans_l_ecran() -> void:
	var image := Vector2i(640, 360)
	for cas in [[Vector2i(1920, 1040), Vector2i(1280, 720)], [Vector2i(1600, 860), Vector2i(1280, 720)],
			[Vector2i(2560, 1400), Vector2i(1920, 1080)], [Vector2i(1366, 728), Vector2i(640, 360)],
			[Vector2i(800, 500), Vector2i(640, 360)], [Vector2i(500, 300), Vector2i(640, 360)]]:
		var taille: Vector2i = Reglages.taille_fenetre_ideale(image, cas[0])
		egal(taille, cas[1], "Écran libre %s : fenêtre attendue %s" % [str(cas[0]), str(cas[1])])
		verifier(taille.x % image.x == 0 and taille.y % image.y == 0, "La fenêtre %s n'est pas un multiple exact de l'image" % str(taille))
	# Zoom « large » (960 × 540) sur un écran 1920 × 1040 : 1 fois, pas une fenêtre de 1280 (qui laisserait du noir).
	egal(Reglages.taille_fenetre_ideale(Vector2i(960, 540), Vector2i(1920, 1040)), Vector2i(960, 540), "Zoom large mal calculé")
	# Premier lancement : plein écran seulement s'il donne une plus grande image que la fenêtre.
	verifier(Reglages.mieux_en_plein_ecran(image, Vector2i(1920, 1080), Vector2i(1920, 1040)), "Écran 1920 × 1080 : le plein écran (3×) doit l'emporter sur la fenêtre (2×)")
	verifier(Reglages.mieux_en_plein_ecran(image, Vector2i(1366, 768), Vector2i(1366, 728)), "Portable 1366 × 768 : le plein écran (2×) doit l'emporter sur la fenêtre (1×)")
	verifier(Reglages.mieux_en_plein_ecran(image, Vector2i(2560, 1440), Vector2i(2560, 1400)), "Écran 2560 × 1440 : le plein écran (4×) doit l'emporter sur la fenêtre (3×)")
	verifier(not Reglages.mieux_en_plein_ecran(image, Vector2i(1400, 900), Vector2i(1400, 860)), "Écran 1400 × 900 : fenêtre et plein écran font 2× : on garde la fenêtre")


func test_enregistrement_relu() -> void:
	var avant := Reglages.zoom
	Reglages.changer_zoom("large")
	var f := ConfigFile.new()
	egal(f.load(Reglages.FICHIER), OK, "Le fichier de réglages n'est pas écrit")
	egal(f.get_value("ecran", "zoom", ""), "large", "Le zoom n'est pas enregistré")
	Reglages.changer_zoom(avant)          # On remet le réglage du joueur.


# Point 2 : le volume dans les Réglages s'arrête à 0 % et à 100 % (ne boucle plus).
func test_volume_ne_boucle_pas() -> void:
	var sauve: Dictionary = Reglages.volumes.duplicate()           # Les volumes d'avant (rendus à la fin).
	var menu: MenuDepart = load("res://jeu/interface/menu_depart.tscn").instantiate()   # Le menu de départ...
	lanceur.add_child(menu)
	menu.afficher_page("son")                                      # ... page « Son ».
	Reglages.changer_volume("Voix", 0.0)                           # À 0 %...
	menu.changer_reglage("volume:Voix", -1)                        # ... baisser encore reste à 0 % (ne passe pas à 100 %).
	egal(Reglages.volumes["Voix"], 0.0, "À 0 %, baisser le volume ne doit pas boucler à 100 %")
	Reglages.changer_volume("Voix", 1.0)                           # À 100 %...
	menu.changer_reglage("volume:Voix", 1)                         # ... monter encore reste à 100 % (ne passe pas à 0 %).
	egal(Reglages.volumes["Voix"], 1.0, "À 100 %, monter le volume ne doit pas boucler à 0 %")
	menu.free()                                                    # (rangé)
	for nom_bus in sauve:                                          # On rend les volumes d'avant.
		Reglages.changer_volume(nom_bus, sauve[nom_bus])


# Ticket #64 : si le plein écran simple échoue (ex. sous Ubuntu), on essaie l'exclusif puis la fenêtre sans bordure.
func test_mode_plein_ecran_suivant() -> void:
	egal(Reglages.mode_plein_ecran_suivant(Window.MODE_FULLSCREEN, Window.MODE_FULLSCREEN), Window.MODE_FULLSCREEN, "Plein écran accepté : on le garde")
	egal(Reglages.mode_plein_ecran_suivant(Window.MODE_EXCLUSIVE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN), Window.MODE_EXCLUSIVE_FULLSCREEN, "Plein écran exclusif accepté : on le garde")
	egal(Reglages.mode_plein_ecran_suivant(Window.MODE_FULLSCREEN, Window.MODE_WINDOWED), Window.MODE_EXCLUSIVE_FULLSCREEN, "Plein écran refusé : on tente le mode exclusif")
	egal(Reglages.mode_plein_ecran_suivant(Window.MODE_EXCLUSIVE_FULLSCREEN, Window.MODE_WINDOWED), Window.MODE_WINDOWED, "Mode exclusif refusé : dernier recours en fenêtre sans bordure")


# Le réglage « Montrer le casque » (oui par défaut) se change dans Échap > Réglages et est gardé dans le fichier.
func test_montrer_casque_reglage() -> void:
	var avant: bool = Reglages.montrer_casque
	var menu: MenuDepart = load("res://jeu/interface/menu_depart.tscn").instantiate()
	lanceur.add_child(menu)
	menu.afficher_page("affichage")
	menu.changer_reglage("montrer_casque", 1)
	egal(Reglages.montrer_casque, not avant, "Le réglage « Montrer le casque » doit basculer")
	var f := ConfigFile.new()
	egal(f.load(Reglages.FICHIER), OK, "Le fichier de réglages n'est pas écrit")
	egal(bool(f.get_value("interface", "montrer_casque", avant)), not avant, "« Montrer le casque » n'est pas enregistré")
	menu.free()
	Reglages.changer_montrer_casque(avant)
