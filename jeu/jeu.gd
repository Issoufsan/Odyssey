# jeu.gd : la scène de départ du jeu. Pour l'instant : elle lance le monde dans les cartes d'essai.
# (Plus tard : écran titre, créateur de personnage, chargement de partie...)

extends Node


func _ready() -> void:
	var monde := Monde.new()          # Le monde (zones, héros, jour/nuit).
	monde.name = "Monde"
	add_child(monde)
	monde.demarrer("res://jeu/cartes/valcreux/valcreux.tscn", Vector2i(6, 16), Vector2i.DOWN, "res://assets/graphismes/lpc/personnages/hero1/standard")


# Touches de TEST (seulement pendant le développement) : F1 avance l'horloge de 2 heures.
func _unhandled_input(event: InputEvent) -> void:
	if OS.is_debug_build() and event is InputEventKey and event.pressed and event.keycode == KEY_F1:
		Horloge.avancer(2.0)
