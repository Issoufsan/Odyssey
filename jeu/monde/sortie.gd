# sortie.gd : un passage vers une autre zone (bord de carte, porte, escalier...).
# Décision (2026-12-05) : on ne part plus en marchant. Sur la sortie (ou face à elle), un bandeau
# « → Destination [E] » montre où l'on va ; on appuie sur E pour partir.

class_name Sortie
extends Node2D

@export var cases := Rect2i(0, 0, 1, 1)            # Les cases qui déclenchent le passage (en cases, pas en pixels).
@export_file("*.tscn") var zone_cible := ""         # La zone où l'on arrive.
@export var case_arrivee := Vector2i.ZERO           # La case où le héros apparaît là-bas (PAS sur une sortie !).
@export var regard_arrivee := Vector2i.DOWN         # La direction où il regarde en arrivant.
@export var trajet_long := false                    # Vrai = écran de chargement avec le nom du lieu (longs trajets).
@export var nom_destination := ""                   # Où l'on va : affiché dans le bandeau avant de partir (et pendant un long trajet).
@export var demande_action := true                  # Vrai = il faut appuyer sur E (normal) ; faux = on part en marchant dessus (rare).

var scene_cible: PackedScene                        # (Pour les tests : une zone donnée directement, sans fichier.)


func contient(c: Vector2i) -> bool:
	return cases.has_point(c)


# La zone cible : la scène donnée directement, sinon le fichier.
func cible() -> Variant:
	return scene_cible if scene_cible else zone_cible


# Le texte du bandeau : « → Hautegarde ».
func texte_bandeau() -> String:
	return "→ " + (nom_destination if nom_destination != "" else "Partir")
