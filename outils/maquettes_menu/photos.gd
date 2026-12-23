# photos.gd : lance les trois maquettes (a.tscn, b.tscn, c.tscn) en 1280 x 720 et capture
# 1 photo principale + 8 images à 0,25 s d'écart pour chacune dans captures/maquettes_menu/.

extends Node

const DOSSIER := "res://captures/maquettes_menu/"                 # Dossier de sortie des captures.
const TAILLE := Vector2i(1280, 720)                                # Résolution demandée pour les photos.
const SCENES := [                                                  # Les trois maquettes à photographier.
	{"nom": "a", "chemin": "res://outils/maquettes_menu/a.tscn"},
	{"nom": "b", "chemin": "res://outils/maquettes_menu/b.tscn"},
	{"nom": "c", "chemin": "res://outils/maquettes_menu/c.tscn"},
]


# Prépare la fenêtre en 1280 x 720 puis enchaîne les captures de A, B et C.
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))   # Crée le dossier de sortie.
	await _images(4)                                               # Laisse Reglages finir son appliquer() différé.
	var fenetre := get_window()                                    # Fenêtre du jeu.
	Reglages.plein_ecran = false                                   # Force le mode fenêtré.
	fenetre.borderless = false                                     # Garde les bordures normales.
	fenetre.mode = Window.MODE_WINDOWED                            # Passe en fenêtré.
	fenetre.size = TAILLE                                          # Taille exacte de 1280 x 720.
	fenetre.content_scale_size = Reglages.taille_image(Reglages.BASE_INTERFACE, TAILLE)   # Échelle nette 640 x 360.
	await _images(4)                                               # Laisse la fenêtre se stabiliser.
	for entree in SCENES:                                          # Photographie chaque maquette à tour de rôle :
		await _photographier_maquette(entree["nom"], entree["chemin"])
	print("MAQUETTES MENU : captures terminées dans %s" % ProjectSettings.globalize_path(DOSSIER))
	get_tree().quit()                                              # Ferme proprement Godot.


# Instancie une maquette, prend sa photo fixe puis 8 images espacées de 0,25 s.
func _photographier_maquette(nom: String, chemin: String) -> void:
	var scene: Node = load(chemin).instantiate()                   # Charge la scène de la maquette.
	add_child(scene)                                               # L'ajoute à l'arbre pour l'afficher.
	await _images(5)                                               # Laisse le décor et les shaders s'afficher.
	_sauver_image(nom + ".png")                                    # Photo principale 1280 x 720.
	for i in range(1, 9):                                          # Prend 8 images à 0,25 s d'écart :
		await get_tree().create_timer(0.25).timeout                #   attend un quart de seconde.
		await get_tree().process_frame                             #   attend le rendu de l'image suivante.
		_sauver_image("%s_%02d.png" % [nom, i])                    #   enregistre l'image numérotée.
	scene.queue_free()                                             # Libère la maquette avant la suivante.
	await _images(2)


# Enregistre le rendu courant du viewport dans captures/maquettes_menu/.
func _sauver_image(fichier: String) -> void:
	var img := get_viewport().get_texture().get_image()          # Récupère l'image rendue.
	img.save_png(DOSSIER + fichier)                                # Sauvegarde le PNG sur disque.
	print("OK : %s (%s)" % [fichier, img.get_size()])


# Attend n images de rendu.
func _images(n: int) -> void:
	for i in n:
		await get_tree().process_frame
