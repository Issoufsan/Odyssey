# bac_a_sable_interieur.gd : un intérieur de TEST tout simple (pour tester l'entrée et la sortie des maisons).

extends "res://jeu/essai/zone_essai.gd"


# La case où l'on apparaît en entrant (juste au-dessus de la sortie).
func case_entree() -> Vector2i:
	return Vector2i(5, 6)
