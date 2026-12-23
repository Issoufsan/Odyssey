# photos_paysages.gd : capture les 6 nouveaux paysages (D à I + 8 cadres animés) dans captures/maquettes_menu_paysages/.

extends Node

const DOSSIER := "res://captures/maquettes_menu_paysages/"        # Dossier de sortie des captures.
const TAILLE := Vector2i(1280, 720)                                # Résolution exacte des captures.
const SCENES := [                                                  # Liste des 6 paysages à photographier :
	{"nom": "premier_d", "chemin": "res://outils/maquettes_menu/premier_d.tscn"},
	{"nom": "premier_e", "chemin": "res://outils/maquettes_menu/premier_e.tscn"},
	{"nom": "premier_f", "chemin": "res://outils/maquettes_menu/premier_f.tscn"},
	{"nom": "premier_g", "chemin": "res://outils/maquettes_menu/premier_g.tscn"},
	{"nom": "premier_h", "chemin": "res://outils/maquettes_menu/premier_h.tscn"},
	{"nom": "premier_i", "chemin": "res://outils/maquettes_menu/premier_i.tscn"},
]


# Prépare la fenêtre en 1280 x 720 puis enchaîne les 6 captures.
func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))   # Crée le dossier cible.
	await _images(4)                                               # Laisse Reglages finir son initialisation.
	var fenetre := get_window()                                    # Récupère la fenêtre du jeu.
	Reglages.plein_ecran = false                                   # Force le mode fenêtré.
	fenetre.borderless = false                                     # Garde les bordures normales.
	fenetre.mode = Window.MODE_WINDOWED                            # Passe en mode fenêtré.
	fenetre.size = TAILLE                                          # Taille 1280 x 720.
	fenetre.content_scale_size = Reglages.taille_image(Reglages.BASE_INTERFACE, TAILLE)   # Échelle nette 640 x 360.
	await _images(4)                                               # Laisse la fenêtre se stabiliser.
	for entree in SCENES:                                          # Photographie chaque paysage :
		await _photographier(entree["nom"], entree["chemin"])      #   photo fixe + 8 cadres animés.
	print("MAQUETTES PAYSAGES : captures terminées dans %s" % ProjectSettings.globalize_path(DOSSIER))
	get_tree().quit()                                              # Ferme proprement Godot.


# Instancie un paysage, prend sa photo fixe et 8 cadres animés espacés de 0,25 s.
func _photographier(nom: String, chemin: String) -> void:
	var scene: Node = load(chemin).instantiate()                   # Charge la scène du paysage.
	add_child(scene)                                               # L'ajoute à l'arbre de scène.
	await _images(5)                                               # Laisse le décor et les lumières s'afficher.
	_sauver_image(nom + ".png")                                    # Enregistre la photo principale.
	for i in range(1, 9):                                          # Capture 8 cadres animés pour le GIF :
		await get_tree().create_timer(0.25).timeout                #   attend 0,25 seconde d'animation.
		await get_tree().process_frame                             #   attend la fin du rendu.
		_sauver_image("%s_%02d.png" % [nom, i])                    #   enregistre le cadre numéroté.
	scene.queue_free()                                             # Libère la scène avant la suivante.
	await _images(2)                                               # Laisse le nettoyage se faire.


# Enregistre le rendu courant dans captures/maquettes_menu_paysages/.
func _sauver_image(fichier: String) -> void:
	var img := get_viewport().get_texture().get_image()          # Récupère l'image du viewport.
	img.save_png(DOSSIER + fichier)                                # Écrit le PNG sur disque.
	print("OK : %s (%s)" % [fichier, img.get_size()])              # Affiche la confirmation dans la console.


# Attend n images de rendu.
func _images(n: int) -> void:
	for i in n:                                                    # Boucle sur le nombre d'images voulu :
		await get_tree().process_frame                             #   attend la prochaine frame.
