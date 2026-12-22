# scene_sept.gd : filme la scène de l'éveil de Sept (une photo toutes les 2 secondes), puis Valcreux vu d'en haut.
extends Node

const DOSSIER := "res://captures/scene_sept/"                    # Où ranger les photos.


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))   # Crée le dossier.
	Reglages.zoom = "proche"                                     # Le zoom d'un nouveau joueur.
	get_window().size = Vector2i(1280, 720)                      # Une petite fenêtre suffit.
	await get_tree().create_timer(0.3).timeout                   # Le temps que la fenêtre change.
	Reglages.zoom_change.emit()                                  # La caméra s'adapte.
	if "village" in OS.get_cmdline_user_args():                  # « -- village » : le village seulement.
		await _village()
	else:                                                        # Sinon : la scène.
		await _scene()
	get_tree().quit()                                            # Fini.


# La scène, une photo toutes les 2 secondes ; les dialogues avancent tout seuls.
func _scene() -> void:
	var monde := Monde.new()                                     # Le monde du jeu.
	add_child(monde)
	monde.demarrer("res://jeu/essai/bac_a_sable_scenes.tscn", Vector2i(9, 9), Vector2i.UP, "res://assets/graphismes/lpc/personnages/hero1/standard")
	for n in 40:                                                 # 80 secondes au plus.
		await get_tree().create_timer(2.0).timeout
		get_viewport().get_texture().get_image().save_png(DOSSIER + "%02d.png" % n)   # La photo.
		if monde.dialogue.ouverte and n % 2 == 1:                # Une réplique reste 4 secondes au plus :
			var e := InputEventAction.new()                      #   on appuie sur la touche d'action.
			e.action = "interagir"
			e.pressed = true
			Input.parse_input_event(e)
		if n > 5 and not monde.en_scene:                         # Scène finie :
			print("FIN de la scène après %d s" % (n * 2 + 2))
			return


# Tout le village sur une seule image.
func _village() -> void:
	Horloge.en_pause = true                                      # L'heure ne bouge plus.
	Horloge.regler(12.0)                                         # Midi.
	var carte: Node2D = load("res://jeu/cartes/valcreux/valcreux.tscn").instantiate()   # La carte seule.
	add_child(carte)
	var camera := Camera2D.new()                                 # Une caméra très haute, au milieu.
	camera.position = Vector2(84, 64) * 16.0
	camera.zoom = Vector2.ONE * 360.0 / (64.0 * 32.0)
	add_child(camera)
	camera.make_current()
	get_window().size = Vector2i(1920, 1080)                     # Plus grand : on voit mieux.
	await get_tree().create_timer(1.5).timeout
	get_viewport().get_texture().get_image().save_png(DOSSIER + "village.png")
