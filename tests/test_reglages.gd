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


func test_enregistrement_relu() -> void:
	var avant := Reglages.zoom
	Reglages.changer_zoom("large")
	var f := ConfigFile.new()
	egal(f.load(Reglages.FICHIER), OK, "Le fichier de réglages n'est pas écrit")
	egal(f.get_value("ecran", "zoom", ""), "large", "Le zoom n'est pas enregistré")
	Reglages.changer_zoom(avant)          # On remet le réglage du joueur.
