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
