# photos_premier.gd : capture les maquettes du premier lancement (A, B, C + 8 cadres animés)
# et les 4 exemples « selon le lieu » dans captures/maquettes_menu_premier/.

extends Node

const DOSSIER := "res://captures/maquettes_menu_premier/"         # Dossier de sortie des captures.
const TAILLE := Vector2i(1280, 720)                                # Résolution exacte des captures.
const SCENES := [                                                  # Liste des scènes à capturer :
	{"nom": "premier_a", "chemin": "res://outils/maquettes_menu/premier_a.tscn", "anime": true},
	{"nom": "premier_b", "chemin": "res://outils/maquettes_menu/premier_b.tscn", "anime": true},
	{"nom": "premier_c", "chemin": "res://outils/maquettes_menu/premier_c.tscn", "anime": true},
	{"nom": "lieu_valcreux", "chemin": "res://outils/maquettes_menu/lieu_valcreux.tscn", "anime": false},
	{"nom": "lieu_champs", "chemin": "res://outils/maquettes_menu/lieu_champs.tscn", "anime": false},
	{"nom": "lieu_lisiere", "chemin": "res://outils/maquettes_menu/lieu_lisiere.tscn", "anime": false},
	{"nom": "lieu_feu", "chemin": "res://outils/maquettes_menu/lieu_feu.tscn", "anime": false},
]


# Prépare la fenêtre en 1280 x 720 puis enchaîne toutes les captures.
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))   # Crée le dossier cible.
	await _images(4)                                               # Laisse Reglages finir son appliquer() différé.
	var fenetre := get_window()                                    # Fenêtre du jeu.
	Reglages.plein_ecran = false                                   # Force le mode fenêtré.
	fenetre.borderless = false                                     # Garde les bordures normales.
	fenetre.mode = Window.MODE_WINDOWED                            # Passe en fenêtré.
	fenetre.size = TAILLE                                          # Taille 1280 x 720.
	fenetre.content_scale_size = Reglages.taille_image(Reglages.BASE_INTERFACE, TAILLE)   # Échelle nette 640 x 360.
	await _images(4)                                               # Laisse la fenêtre se stabiliser.
	for entree in SCENES:                                          # Photographie chaque scène :
		await _photographier(entree["nom"], entree["chemin"], entree["anime"])
	print("MAQUETTES PREMIER : captures terminées dans %s" % ProjectSettings.globalize_path(DOSSIER))
	get_tree().quit()                                              # Ferme proprement Godot.


# Instancie une scène, prend sa photo principale et 8 images animées si demandé.
func _photographier(nom: String, chemin: String, anime: bool) -> void:
	var scene: Node = load(chemin).instantiate()                   # Charge la scène.
	add_child(scene)                                               # L'ajoute à l'arbre.
	await _images(5)                                               # Laisse le décor et les lumières s'afficher.
	_sauver_image(nom + ".png")                                    # Enregistre la photo fixe.
	if anime:                                                      # Pour A, B, C : capture 8 cadres à 0,25 s :
		for i in range(1, 9):
			await get_tree().create_timer(0.25).timeout
			await get_tree().process_frame
			_sauver_image("%s_%02d.png" % [nom, i])
	scene.queue_free()                                             # Libère la scène avant la suivante.
	await _images(2)


# Enregistre le rendu courant dans captures/maquettes_menu_premier/.
func _sauver_image(fichier: String) -> void:
	var img := get_viewport().get_texture().get_image()          # Récupère l'image du viewport.
	img.save_png(DOSSIER + fichier)                                # Sauve sur disque.
	print("OK : %s (%s)" % [fichier, img.get_size()])


# Attend n images de rendu.
func _images(n: int) -> void:
	for i in n:
		await get_tree().process_frame
