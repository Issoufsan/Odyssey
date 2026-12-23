# test_reglages.gd : le zoom de l'image et l'enregistrement des réglages.

extends TestBase


func test_zooms() -> void:
	var ancien := Reglages.zoom                                     # Sauvegarde du zoom courant.
	var fenetre := arbre().root.size                                # Taille réelle de la fenêtre de test.
	egal(Reglages.ZOOMS.size(), 6, "Il doit y avoir exactement 6 crans de zoom")   # Vérifie les 6 crans.
	for z in Reglages.ZOOMS:                                        # Teste chacun des 6 zooms.
		Reglages.zoom = z                                           # Sélectionne le zoom.
		Reglages.appliquer()                                        # Applique le réglage.
		var attendu: Vector2i = Reglages.taille_image(Reglages.BASE_INTERFACE, fenetre)   # La taille des menus : la même pour tous les zooms.
		egal(arbre().root.content_scale_size, attendu, "Zoom « %s » mal appliqué" % z)
		var e := Reglages.echelle()                                 # Facteur entier calculé.
		verifier(e >= 1.0 and e == floorf(e), "Échelle %s pas un entier ≥ 1 (zoom %s)" % [e, z])
	Reglages.zoom = ancien                                          # Restaure le zoom d'origine.
	Reglages.appliquer()                                            # Réapplique le réglage d'origine.


# 22/12 (Issouf) : le zoom ne change QUE la caméra. Les menus gardent la même taille, et la carte grossit.
func test_zoom_ne_change_pas_les_menus() -> void:
	var racine := arbre().root                                      # La fenêtre du jeu.
	var taille_avant := racine.size                                 # Sa taille d'avant (rendue à la fin).
	var zoom_avant := Reglages.zoom                                 # Le zoom d'avant.
	racine.size = Vector2i(2560, 1600)                              # L'écran d'Issouf.
	Reglages.appliquer()                                            # L'image s'adapte à cette fenêtre.
	var zone := creer_zone(80, 60)                                  # Une grande carte,
	var h := ajouter(zone, Heros.new(), Vector2i(40, 30)) as Heros  # avec le héros au milieu.
	var precedent := 99.0                                           # Le zoom du cran d'avant (il doit baisser).
	Reglages.zoom = "immense"                                       # On part du dernier cran : le suivant est le premier.
	for n in 5:                                                     # Cet écran a 5 images différentes (« Large » = « Très large »).
		var z := Reglages.zoom_voisin(MenuDepart.ORDRE_ZOOMS, 1)    # Le cran suivant du menu,
		Reglages.zoom = z                                           # on le choisit,
		Reglages.zoom_change.emit()                                 # et on prévient le jeu.
		egal(racine.content_scale_size, Vector2i(640, 400), "« %s » : la taille des menus ne doit pas changer" % z)
		verifier(h.camera.zoom.x < precedent, "« %s » : la caméra doit montrer plus que le cran d'avant" % z)
		verifier(is_equal_approx(Reglages.echelle(), roundf(Reglages.echelle())), "« %s » : un pixel de la carte doit faire un nombre entier de pixels d'écran" % z)
		verifier(h.camera.limit_right <= 80 * 32 and h.camera.limit_left >= 0, "« %s » : la caméra montre le dehors de la carte" % z)
		precedent = h.camera.zoom.x                                 # On retient ce cran.
	egal(Reglages.zoom, "immense", "Cinq pas doivent faire tout le tour des crans utiles")
	zone.free()                                                     # On range.
	Reglages.zoom = zoom_avant                                      # Le zoom d'avant revient,
	racine.size = taille_avant                                      # la fenêtre aussi.
	Reglages.appliquer()


# Vérifie sur 9 écrans courants et les 6 zooms qu'il n'y a aucune bande noire (moins de `facteur` px de reste)
# et que la vue garde au moins toute la base (plafonnée à 640 × 360 pour l'interface).
func test_taille_image_sans_bandes_noires() -> void:
	var ecrans := [                                                 # Les 9 résolutions d'écran à couvrir.
		Vector2i(2560, 1600), Vector2i(2560, 1440), Vector2i(1920, 1080),
		Vector2i(1920, 1200), Vector2i(1680, 1050), Vector2i(1600, 900),
		Vector2i(1366, 768), Vector2i(1280, 720), Vector2i(3840, 2160),
	]
	for ecran in ecrans:                                            # Pour chaque résolution :
		for z in Reglages.ZOOMS:                                    #   pour chacun des 6 zooms :
			var base: Vector2i = Reglages.ZOOMS[z]                  #     base du zoom.
			var f: int = Reglages.facteur_image(base, ecran)        #     facteur entier choisi.
			var img: Vector2i = Reglages.taille_image(base, ecran)  #     taille d'image calculée.
			var reste_x: int = ecran.x - img.x * f                  #     pixels non couverts en largeur.
			var reste_y: int = ecran.y - img.y * f                  #     pixels non couverts en hauteur.
			verifier(reste_x >= 0 and reste_x < f, "Reste X=%d >= facteur %d (%s, %s)" % [reste_x, f, z, str(ecran)])
			verifier(reste_y >= 0 and reste_y < f, "Reste Y=%d >= facteur %d (%s, %s)" % [reste_y, f, z, str(ecran)])
			var min_vue := Vector2(mini(base.x, 640), mini(base.y, 360)) * (1.0 if base == Reglages.BASE_INTERFACE else 0.94)   # Minimum de vue (jamais moins pour les menus).
			verifier(float(img.x) >= min_vue.x and float(img.y) >= min_vue.y, "Vue %s trop petite pour %s en %s (min %s)" % [str(img), z, str(ecran), str(min_vue)])
	egal(Reglages.taille_image(Reglages.ZOOMS["proche"], Vector2i(2560, 1600)), Vector2i(512, 320), "2560x1600 proche")   # Référence 2560x1600 proche.
	egal(Reglages.taille_image(Reglages.ZOOMS["normal"], Vector2i(2560, 1600)), Vector2i(640, 400), "2560x1600 normal")   # Référence 2560x1600 normal.
	egal(Reglages.taille_image(Reglages.ZOOMS["large"], Vector2i(2560, 1600)), Vector2i(853, 533), "2560x1600 large")   # Référence 2560x1600 large.
	egal(Reglages.taille_image(Reglages.ZOOMS["proche"], Vector2i(1920, 1080)), Vector2i(480, 270), "1920x1080 proche")   # Référence 1920x1080 proche.
	egal(Reglages.taille_image(Reglages.ZOOMS["normal"], Vector2i(1920, 1080)), Vector2i(640, 360), "1920x1080 normal")   # Référence 1920x1080 normal.
	egal(Reglages.taille_image(Reglages.ZOOMS["large"], Vector2i(1920, 1080)), Vector2i(960, 540), "1920x1080 large")   # Référence 1920x1080 large.
	egal(Reglages.taille_image(Reglages.ZOOMS["proche"], Vector2i(1366, 768)), Vector2i(455, 256), "1366x768 proche")   # Référence 1366x768 proche.
	egal(Reglages.taille_image(Reglages.ZOOMS["normal"], Vector2i(1366, 768)), Vector2i(683, 384), "1366x768 normal")   # Référence 1366x768 normal.
	egal(Reglages.taille_image(Reglages.ZOOMS["large"], Vector2i(1366, 768)), Vector2i(683, 384), "1366x768 large")   # Référence 1366x768 large (facteur 2).
	egal(Reglages.taille_image(Reglages.ZOOMS["tres_large"], Vector2i(1366, 768)), Vector2i(1366, 768), "1366x768 tres_large")   # Référence 1366x768 tres_large (facteur 1).
	egal(Reglages.taille_image(Reglages.ZOOMS["normal"], Vector2i(1280, 720)), Vector2i(640, 360), "1280x720 normal")   # Référence 1280x720 normal.


# Vérifie que les 6 crans du menu sont complets et ont une taille_image différente et strictement croissante.
func test_six_crans_zoom_croissants() -> void:
	egal(MenuDepart.ORDRE_ZOOMS.size(), 6, "Le menu doit proposer 6 crans de zoom")   # 6 crans dans le menu.
	var precedent := Vector2i.ZERO                                  # Taille du cran précédent pour vérifier la croissance.
	var ecran_ref := Vector2i(3840, 2160)                           # Grand écran de référence où chaque cran a un facteur distinct.
	for z in MenuDepart.ORDRE_ZOOMS:                                # Parcourt les 6 crans du plus proche au plus large.
		verifier(Reglages.ZOOMS.has(z), "Le zoom « %s » doit exister dans Reglages.ZOOMS" % z)
		verifier(MenuDepart.NOMS_ZOOMS.has(z), "Le zoom « %s » doit avoir un nom dans MenuDepart.NOMS_ZOOMS" % z)
		var img: Vector2i = Reglages.taille_image(Reglages.ZOOMS[z], ecran_ref)   # Taille d'image calculée pour ce cran.
		verifier(img.x > precedent.x and img.y > precedent.y, "Le cran « %s » (%s) doit être strictement plus grand que %s" % [z, str(img), str(precedent)])
		precedent = img                                             # Mémorise pour le cran suivant.


# Vérifie le zoom par défaut ("proche") et la compatibilité d'un vieux fichier user://reglages.cfg.
func test_vieux_fichier_zoom_reste_valide() -> void:
	var script_reglages := load("res://jeu/systemes/reglages.gd")   # Script des réglages pour tester l'état initial.
	var neuf: Node = script_reglages.new()                          # Instance neuve (sans fichier lu).
	egal(neuf.zoom, "proche", "Le zoom par défaut d'un nouveau joueur doit être « proche »")
	neuf.free()                                                     # Nettoie l'instance temporaire.
	var sauvegarde_existait := FileAccess.file_exists(Reglages.FICHIER)   # Sauve le fichier réel s'il existe.
	var ancien_contenu := FileAccess.get_file_as_string(Reglages.FICHIER) if sauvegarde_existait else ""
	var ancien_zoom := Reglages.zoom                                # Sauvegarde du zoom en cours.
	var fenetre_autoload := Reglages.get_window()                   # Fenêtre écoutée par l'autoload Reglages.
	for vieux_zoom in ["proche", "normal", "large"]:                # Les 3 anciennes valeurs possibles.
		var cfg := ConfigFile.new()                                 # Crée un vieux fichier de réglages.
		cfg.set_value("ecran", "zoom", vieux_zoom)                  # Écrit l'ancienne clé de zoom.
		cfg.save(Reglages.FICHIER)                                  # Enregistre dans user://reglages.cfg.
		var relu: Node = script_reglages.new()                      # Nouvelle instance qui va relire le fichier.
		if fenetre_autoload.size_changed.is_connected(Reglages._sur_taille_fenetre_changee):   # Évite la boucle entre deux instances de Reglages.
			fenetre_autoload.size_changed.disconnect(Reglages._sur_taille_fenetre_changee)
		lanceur.add_child(relu)                                     # Déclenche _ready() pour relire user://reglages.cfg.
		egal(relu.zoom, vieux_zoom, "L'ancien zoom « %s » doit rester valide à la relecture" % vieux_zoom)
		verifier(Reglages.ZOOMS.has(relu.zoom), "L'ancien zoom « %s » doit exister dans Reglages.ZOOMS" % vieux_zoom)
		relu.free()                                                 # Nettoie l'instance de test.
	if not fenetre_autoload.size_changed.is_connected(Reglages._sur_taille_fenetre_changee):   # Reconnecte l'autoload à la fin du test.
		fenetre_autoload.size_changed.connect(Reglages._sur_taille_fenetre_changee)
	if sauvegarde_existait:                                         # Restaure le fichier de réglages d'origine.
		var f := FileAccess.open(Reglages.FICHIER, FileAccess.WRITE)
		f.store_string(ancien_contenu)
		f.close()
	else:
		DirAccess.remove_absolute(Reglages.FICHIER)                 # Supprime le fichier temporaire s'il n'existait pas.
	Reglages.zoom = ancien_zoom                                     # Restaure le zoom d'avant le test.
	Reglages.appliquer()                                            # Réapplique le réglage d'origine.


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


# Pas de bandes noires : project.godot doit étendre l'image pour remplir l'écran (aspect="expand").
func test_aspect_etendu_dans_project() -> void:
	var texte := FileAccess.get_file_as_string("res://project.godot")   # Lit le fichier de configuration du projet.
	verifier(texte.contains('window/stretch/aspect="expand"'), "project.godot doit contenir aspect=\"expand\" pour éviter les bandes noires")
	egal(ProjectSettings.get_setting("display/window/stretch/aspect"), "expand", "Le réglage stretch/aspect doit être expand")


# La caméra recalcule ses bords quand la taille vue par la fenêtre change.
func test_camera_recale_sur_taille_changee() -> void:
	var camera := CameraJeu.new()                                       # Crée une caméra de jeu pour le test.
	lanceur.add_child(camera)                                           # L'ajoute à la scène pour déclencher _ready().
	verifier(camera.get_viewport().size_changed.is_connected(camera._sur_taille_changee), "La caméra doit écouter size_changed du viewport")
	camera.free()                                                       # Nettoie la caméra de test.


# Avec une vue paire ou impaire dans chaque sens, le coin haut-gauche de la vue reste sur un pixel entier.
func test_camera_coin_haut_gauche_entier() -> void:
	var sous_vue := SubViewport.new()                                   # Sous-viewport isolé pour imposer chaque taille de vue.
	lanceur.add_child(sous_vue)                                         # Ajoute le sous-viewport à la scène de test.
	var camera := CameraJeu.new()                                       # Crée une caméra de jeu pour le test.
	camera.position = Vector2(500, 400)                                 # Place la caméra sur une position entière.
	sous_vue.add_child(camera)                                          # Ajoute la caméra dans le sous-viewport.
	camera.make_current()                                               # Rend la caméra active dans le sous-viewport.
	var tailles := [                                                    # Teste les 4 combinaisons de parité (paire/impaire).
		Vector2i(640, 400),                                             # Largeur paire, hauteur paire.
		Vector2i(853, 400),                                             # Largeur impaire, hauteur paire.
		Vector2i(640, 533),                                             # Largeur paire, hauteur impaire.
		Vector2i(853, 533),                                             # Largeur impaire, hauteur impaire.
	]
	for t in tailles:                                                   # Pour chaque taille de vue :
		sous_vue.size = t                                               # Impose exactement cette taille de vue.
		for pos in [Vector2(500, 400), Vector2(10, 10), Vector2(1990, 1990)]:   # Teste au centre et collé aux bords.
			camera.limit_left = 0                                       # Bord gauche entier.
			camera.limit_top = 0                                        # Bord haut entier.
			camera.limit_right = 2000                                   # Bord droit entier.
			camera.limit_bottom = 2000                                  # Bord bas entier.
			camera.position = pos                                       # Place la caméra sur cette position entière.
			await arbre().process_frame                                 # Laisse le viewport et la caméra se mettre à jour.
			var vue := camera.get_viewport_rect().size                  # Taille réelle de la vue en pixels du jeu.
			var coin := camera.get_screen_center_position() - vue / 2.0 # Coin haut-gauche visible dans le monde.
			verifier(is_equal_approx(coin.x, roundf(coin.x)), "Coin X=%s pas entier pour vue %s pos %s" % [coin.x, str(t), str(pos)])
			verifier(is_equal_approx(coin.y, roundf(coin.y)), "Coin Y=%s pas entier pour vue %s pos %s" % [coin.y, str(t), str(pos)])
	sous_vue.free()                                                     # Nettoie le sous-viewport et sa caméra.


# 23/12, bords noirs et souris décalée en plein écran sur le 2e écran d'Issouf : l'agrandissement « entier » de Godot
# laissait du noir autour de l'image. L'image doit toujours remplir la fenêtre (c'est Reglages qui garde les pixels nets).
func test_image_remplit_la_fenetre() -> void:
	egal(ProjectSettings.get_setting("display/window/stretch/scale_mode"), "fractional", "L'agrandissement entier ramène les bords noirs")
	egal(Reglages.taille_image(Reglages.BASE_INTERFACE, Vector2i(3072, 1728)), Vector2i(768, 432), "2e écran d'Issouf : jamais moins de 640 × 360 pour les menus")


# Deux réglages de texte séparés (Issouf, 23/12) : celui des dialogues ne grossit plus les menus, et l'inverse.
func test_texte_dialogues_et_menus_separes() -> void:
	var avant := [Reglages.taille_texte, Reglages.taille_menus]     # Rendus à la fin.
	Reglages.taille_menus = "normal"
	Reglages.taille_texte = "petit"
	var menu := Reglages.police(10)                                 # La police d'un menu...
	Reglages.taille_texte = "tres_grand"                            # ... pendant que les dialogues grossissent.
	egal(Reglages.police(10), menu, "Le texte des dialogues change les menus")
	egal(Reglages.police_dialogue(10), 18, "Le texte des dialogues ne grossit pas")
	Reglages.taille_menus = "tres_grand"                            # Les menus grossissent, mais moins.
	egal(Reglages.police(10), 16, "Le texte des menus en « Très grand »")
	egal(Reglages.police_dialogue(10), 18, "Le texte des menus change les dialogues")
	Reglages.taille_texte = avant[0]
	Reglages.taille_menus = avant[1]
