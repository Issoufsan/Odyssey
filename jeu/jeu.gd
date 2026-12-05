# jeu.gd : la scène de départ du jeu. Pour l'instant : elle lance le monde dans les cartes d'essai.
# (Plus tard : écran titre, créateur de personnage, chargement de partie...)

extends Node


func _ready() -> void:
	var monde := Monde.new()          # Le monde (zones, héros, jour/nuit).
	monde.name = "Monde"
	add_child(monde)
	monde.demarrer(VALCREUX, DEPART_VALCREUX, Vector2i.DOWN, "res://assets/graphismes/lpc/personnages/hero1/standard")


# Touches de TEST (seulement pendant le développement) :
#   F1  : va dans le VRAI JEU (Valcreux) ;
#   F2  : va dans le VILLAGE D'ESSAI : de là, on marche vers chaque bac à sable
#         (bac à sable principal, horaires, scènes animées), l'Atelier du créateur et le panneau « Taille du texte » ;
#   F12 : avance l'horloge de 2 heures.
const VALCREUX := "res://jeu/cartes/valcreux/valcreux.tscn"   # Le vrai jeu.
const DEPART_VALCREUX := Vector2i(6, 16)                      # La case de départ à Valcreux.


func _unhandled_input(event: InputEvent) -> void:
	if not (OS.is_debug_build() and event is InputEventKey and event.pressed and not event.echo):   # Seulement un appui (pas la répétition).
		return
	var monde: Monde = $Monde                                 # Le monde (il fait les voyages).
	match event.keycode:
		KEY_F1:                                               # F1 : le vrai jeu.
			monde.voyager(VALCREUX, DEPART_VALCREUX, Vector2i.DOWN)
		KEY_F2:                                               # F2 : le village d'essai.
			monde.voyager(VillageEssai.CHEMIN, VillageEssai.DEPART, VillageEssai.DEPART_REGARD)
		KEY_F12:                                              # F12 : +2 heures.
			Horloge.avancer(2.0)
		_:                                                    # Une autre touche : pas pour nous.
			return
	get_viewport().set_input_as_handled()                     # (La touche est utilisée ici.)
