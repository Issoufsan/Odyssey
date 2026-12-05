# test_dessins.gd : vérifie les dessins des personnages (planches LPC).
# Bug déjà rencontré : des planches de largeurs différentes découpées de travers (PNJ coupés).

extends TestBase

const RACINE := "res://assets/graphismes/lpc/personnages/"


# Renvoie tous les dossiers d'animation (ceux qui contiennent des .png), ex : ".../mira/standard/walk".
func _dossiers_animation(dossier: String, liste: Array) -> Array:
	if Array(DirAccess.get_files_at(dossier)).any(func(f): return f.ends_with(".png")):
		liste.append(dossier)
	for sous in DirAccess.get_directories_at(dossier):
		_dossiers_animation(dossier.path_join(sous), liste)
	return liste


# Chaque image doit faire un nombre entier d'images de 64 x 64, et tous les calques
# d'une même animation doivent avoir la même taille (sinon ils se décalent).
func test_tailles_des_planches() -> void:
	var dossiers := _dossiers_animation(RACINE, [])
	verifier(dossiers.size() > 0, "Aucun dessin de personnage trouvé")
	for dossier in dossiers:
		var tailles := {}
		for f in DirAccess.get_files_at(dossier):
			if not f.ends_with(".png"):
				continue
			var t: Texture2D = load(dossier.path_join(f))
			verifier(t.get_width() % 64 == 0 and t.get_height() % 64 == 0, "%s/%s : taille %dx%d pas multiple de 64" % [dossier, f, t.get_width(), t.get_height()])
			if "/createur/" in dossier:
				continue                                      # (Créateur : un fichier PAR animation, walk / slash / hurt, de tailles différentes : vérifié à part.)
			tailles[t.get_size()] = true
		verifier(tailles.size() <= 1, "%s : calques de tailles différentes %s" % [dossier, str(tailles.keys())])


# Le créateur : chaque animation a la même taille dans tous ses calques (sinon ils seraient décalés).
func test_tailles_des_planches_du_createur() -> void:
	var tailles := {}                                         # Animation (walk, slash, hurt) → les tailles vues.
	for dossier in _dossiers_animation(RACINE + "createur", []):
		for f in DirAccess.get_files_at(dossier):
			if f.ends_with(".png"):
				var t: Texture2D = load(dossier.path_join(f))
				if not tailles.has(f):
					tailles[f] = {}
				tailles[f][t.get_size()] = true
	for f in ["walk.png", "slash.png", "hurt.png"]:
		verifier(tailles.has(f), "Créateur : aucune image %s" % f)
	for f in tailles:
		verifier(tailles[f].size() == 1, "Créateur : les calques %s n'ont pas tous la même taille %s" % [f, str(tailles[f].keys())])


# Les marches ont 4 directions et au moins 9 images (0 = debout, 1 à 8 = marche).
func test_planches_de_marche() -> void:
	for dossier in _dossiers_animation(RACINE, []):
		if not dossier.ends_with("/walk"):
			continue
		for f in DirAccess.get_files_at(dossier):
			if f.ends_with(".png"):
				var t: Texture2D = load(dossier.path_join(f))
				verifier(t.get_height() / 64 >= 4, "%s/%s : moins de 4 directions" % [dossier, f])
				verifier(t.get_width() / 64 >= 9, "%s/%s : moins de 9 images" % [dossier, f])


# Chaque personnage, dans chaque direction et chaque image de marche : l'image demandée existe
# et elle n'est PAS vide (sinon le personnage disparaît ou est coupé).
func test_chaque_image_de_marche_est_complete() -> void:
	var persos := ["hero1"]
	for p in DirAccess.get_directories_at(RACINE + "pnj"):
		persos.append("pnj/" + p)
	for p in persos:
		var app := Apparence.new()
		lanceur.add_child(app)
		app.charger(RACINE + p + "/standard")
		verifier(app.calques.size() > 0, p + " : aucun calque chargé")
		for direction in [Vector2i.UP, Vector2i.LEFT, Vector2i.DOWN, Vector2i.RIGHT]:
			app.marcher(direction)
			for colonne in range(0, 9):
				app._afficher(colonne)
				var calque: Sprite2D = app.calques[app.calques.size() - 1]
				verifier(calque.frame_coords == Vector2i(colonne, app.ligne), "%s : image %d mal choisie" % [p, colonne])
				# Le découpage réel de CHAQUE calque doit faire des images de 64 x 64 (sinon : personnage coupé).
				for c in app.calques:
					var taille_image := Vector2i(c.texture.get_width() / c.hframes, c.texture.get_height() / c.vframes)
					verifier(taille_image == Vector2i(64, 64), "%s : calque découpé en images de %s au lieu de 64x64" % [p, str(taille_image)])
				# Tous calques ensemble, cette image doit contenir un personnage (assez de pixels visibles).
				# (zone réellement affichée par le calque, d'après SON découpage)
				var t0: Texture2D = app.calques[0].texture
				var taille0 := Vector2i(t0.get_width() / app.calques[0].hframes, t0.get_height() / app.calques[0].vframes)
				var zone := Rect2i(app.calques[0].frame_coords * taille0, taille0)
				var visibles := 0
				var images := app.calques.map(func(c): return c.texture.get_image())
				for x in range(zone.position.x, zone.end.x, 2):
					for y in range(zone.position.y, zone.end.y, 2):
						if images.any(func(img): return img.get_pixel(x, y).a > 0.5):
							visibles += 1
				verifier(visibles > 40, "%s : direction %s image %d presque vide (%d pixels)" % [p, str(direction), colonne, visibles])
		app.free()
