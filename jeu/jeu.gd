# jeu.gd : la scène de départ du jeu. Pour l'instant : elle lance le monde dans les cartes d'essai.
# (Plus tard : écran titre, créateur de personnage, chargement de partie...)

extends Node


func _ready() -> void:
	var monde := Monde.new()          # Le monde (zones, héros, jour/nuit).
	monde.name = "Monde"
	add_child(monde)
	monde.demarrer("res://jeu/cartes/valcreux/valcreux.tscn", Vector2i(6, 16), Vector2i.DOWN, "res://assets/graphismes/lpc/personnages/hero1/standard")


# Touches de TEST (seulement pendant le développement) :
#   F1 : avance l'horloge de 2 heures ;
#   F2 : va dans la carte de test (« bac à sable »), F3 : revient à Valcreux ;
#   F4 : va dans le bac à sable des HORAIRES (villageois qui suivent leur emploi du temps).
#   F5 : va dans le bac à sable des SCÈNES ANIMÉES (touches 1 et 2 : les cinématiques d'essai).
#   F6 : ouvre le CRÉATEUR DE PERSONNAGE ; « Commencer » ramène au bac à sable avec le nouveau look.
#   F7 : change la TAILLE DU TEXTE (petit, normal, grand, très grand) et montre une réplique d'exemple.
func _unhandled_input(event: InputEvent) -> void:
	if not (OS.is_debug_build() and event is InputEventKey and event.pressed):
		return
	var monde: Monde = $Monde
	match event.keycode:
		KEY_F1:
			Horloge.avancer(2.0)
		KEY_F2:
			monde.voyager("res://jeu/essai/bac_a_sable.tscn", Vector2i(2, 10), Vector2i.RIGHT)
		KEY_F3:
			monde.voyager("res://jeu/cartes/valcreux/valcreux.tscn", Vector2i(6, 16), Vector2i.DOWN)
		KEY_F4:
			monde.voyager("res://jeu/essai/bac_a_sable_horaires.tscn", Vector2i(2, 11), Vector2i.RIGHT)  # Le bac à sable des horaires.
		KEY_F5:
			monde.voyager("res://jeu/essai/bac_a_sable_scenes.tscn", Vector2i(13, 11), Vector2i.DOWN)  # Le bac à sable des scènes animées.
		KEY_F6:
			ouvrir_createur()
		KEY_F7:
			Reglages.taille_texte_suivante()                # Taille suivante (enregistrée)...
			monde.dialogue.ouvrir(["Taille du texte : %s. Voici une réplique un peu longue, pour voir la boîte de dialogue s'adapter à la taille choisie. (F7 : taille suivante)" % Reglages.NOMS_TAILLES_TEXTE[Reglages.taille_texte]], "Réglages", ["Oui", "Non"])   # ... et un exemple.


# Ouvre le créateur de personnage par-dessus le jeu (le jeu est en pause derrière).
func ouvrir_createur() -> void:
	var monde: Monde = $Monde
	var createur: CreateurPersonnage = load("res://jeu/interface/createur_personnage.tscn").instantiate()
	createur.preparer(monde.heros.look)                     # On part du look actuel du héros (s'il en a un).
	get_tree().paused = true                                # Le jeu s'arrête derrière l'écran.
	createur.fini.connect(func(look: ApparenceHeros):       # « Commencer » :
		get_tree().paused = false
		monde.heros.habiller(look)                          # le héros prend le nouveau look...
		look.sauver()                                       # (gardé dans un fichier, pour plus tard)
		monde.voyager("res://jeu/essai/bac_a_sable.tscn", Vector2i(2, 10), Vector2i.RIGHT))   # ... dans le bac à sable.
	createur.annule.connect(func(): get_tree().paused = false)   # « Retour » : rien ne change.
	add_child(createur)
