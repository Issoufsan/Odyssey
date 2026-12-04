# sortie.gd : un passage vers une autre zone (bord de carte, porte, escalier...).
# On la pose dans une zone : quand le héros ARRIVE sur une de ses cases, il voyage vers la zone cible.

class_name Sortie
extends Node2D

@export var cases := Rect2i(0, 0, 1, 1)            # Les cases qui déclenchent le passage (en cases, pas en pixels).
@export_file("*.tscn") var zone_cible := ""         # La zone où l'on arrive.
@export var case_arrivee := Vector2i.ZERO           # La case où le héros apparaît là-bas (PAS sur une sortie !).
@export var regard_arrivee := Vector2i.DOWN         # La direction où il regarde en arrivant.
@export var trajet_long := false                    # Vrai = écran de chargement avec le nom du lieu (longs trajets).
@export var nom_destination := ""                   # Le nom affiché pendant un long trajet (ex : « Hautegarde »).
@export var demande_action := false                 # Vrai = il faut appuyer sur « interagir » (porte), faux = on marche dessus.

var scene_cible: PackedScene                        # (Pour les tests : une zone donnée directement, sans fichier.)


func contient(c: Vector2i) -> bool:
	return cases.has_point(c)


# La zone cible : la scène donnée directement, sinon le fichier.
func cible() -> Variant:
	return scene_cible if scene_cible else zone_cible
