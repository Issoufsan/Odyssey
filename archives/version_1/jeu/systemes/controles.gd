# controles.gd : définit les touches du jeu.
# Ce script est chargé automatiquement au lancement du jeu ("autoload", voir project.godot),
# avant tout le reste, pour que les touches existent déjà quand le héros en a besoin.

extends Node  # Un "Node" est l'élément de base de Godot : ce script n'affiche rien, il fait juste un réglage.


# _ready() est appelée automatiquement une seule fois, quand le script démarre.
func _ready() -> void:
	# On crée chaque "action" du jeu et on lui associe des touches.
	# KEY_W, KEY_A... désignent la POSITION de la touche sur le clavier (et non la lettre) :
	# sur un clavier français (AZERTY), cela donne Z, Q, S, D. Sur un clavier anglais, W, A, S, D.
	_ajouter_action("haut", [KEY_UP, KEY_W])        # Flèche haut, ou Z
	_ajouter_action("bas", [KEY_DOWN, KEY_S])       # Flèche bas, ou S
	_ajouter_action("gauche", [KEY_LEFT, KEY_A])    # Flèche gauche, ou Q
	_ajouter_action("droite", [KEY_RIGHT, KEY_D])   # Flèche droite, ou D
	_ajouter_action("interagir", [KEY_E])                        # E : parler, examiner, ouvrir une porte
	_ajouter_action("valider", [KEY_E, KEY_SPACE, KEY_ENTER])    # E, Espace ou Entrée : passer le texte, choisir une réponse
	_ajouter_action("sac", [KEY_I, KEY_TAB])                     # I ou Tab : ouvrir / fermer le sac (inventaire)
	_ajouter_action("annuler", [KEY_ESCAPE, KEY_BACKSPACE])      # Échap ou Retour arrière : revenir en arrière


# Crée une action (par exemple "haut") et lui associe une liste de touches.
func _ajouter_action(nom: String, touches: Array) -> void:
	if not InputMap.has_action(nom):                # Si l'action n'existe pas encore...
		InputMap.add_action(nom)                    # ... on la crée.
	for touche in touches:                          # Pour chaque touche de la liste :
		var evenement := InputEventKey.new()        # on prépare un "appui de touche",
		evenement.physical_keycode = touche         # on dit quelle touche (par sa position sur le clavier),
		InputMap.action_add_event(nom, evenement)   # et on l'ajoute à l'action.
