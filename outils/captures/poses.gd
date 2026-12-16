# poses.gd : photographie les poses « pousser » et « porter » du héros, image par image, de profil et de face, avec plusieurs tenues.
# Produit captures/poses/<pose>.png : une ligne par tenue et par sens, une colonne par image de marche.
# Lancement : godot --path . res://outils/captures/poses.tscn

extends Node2D

const DOSSIER := "res://captures/poses/"                    # Où ranger les photos.
const SENS := [1, 3, 2, 0]                                  # Les lignes de la planche LPC : gauche, droite, face, dos.
const PAS := Vector2(46, 60)                                # L'écart entre deux vignettes.
const AGRANDI := 3                                          # Agrandissement de la photo.


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))   # Crée le dossier.
	var femme := ApparenceHeros.par_defaut()                # Une tenue avec le corps féminin.
	femme.changer("corps", 1)
	var chemise := ApparenceHeros.par_defaut()              # Une tenue avec une chemise à manches longues.
	chemise.choix["haut"] = 5
	chemise.construire()
	var tenues := [["", ApparenceHeros.par_defaut()], ["armure_cuir", ApparenceHeros.par_defaut()], ["", femme], ["", chemise]]
	for pose in ["pousser", "porter"]:
		var vue := SubViewport.new()                        # La feuille où l'on dessine tout.
		vue.size = Vector2i(PAS * Vector2(9, tenues.size() * SENS.size()))
		vue.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		add_child(vue)
		var fond := ColorRect.new()                         # Un fond vert, comme l'herbe.
		fond.color = Color("2d7f32")
		fond.size = vue.size
		vue.add_child(fond)
		for t in tenues.size():
			Equipement.reinitialiser()                      # Repart sans équipement...
			if tenues[t][0] != "":                          # ... puis met celui de la tenue.
				Sac.ajouter(tenues[t][0])
				Equipement.equiper(tenues[t][0])
			for s in SENS.size():
				for colonne in 9:
					var a := Apparence.new()
					a.avec_equipement = true
					vue.add_child(a)
					a.charger_heros(tenues[t][1])
					a.position = PAS * Vector2(colonne + 0.5, t * SENS.size() + s + 0.9)
					a.set_process(false)
					a.changer_pose(pose)
					a.ligne = SENS[s]
					a._afficher(colonne)
					if a.calques_equipement.is_empty() and tenues[t][0] != "":
						push_error("L'équipement de la tenue n'est pas porté")
					if Equipement.cases.change.is_connected(a.mettre_a_jour_equipement):   # (La tenue suivante ne doit pas changer celle-ci.)
						Equipement.cases.change.disconnect(a.mettre_a_jour_equipement)
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img := vue.get_texture().get_image()
		img.resize(img.get_width() * AGRANDI, img.get_height() * AGRANDI, Image.INTERPOLATE_NEAREST)
		img.save_png(DOSSIER + pose + ".png")
		vue.queue_free()
	get_tree().quit()
