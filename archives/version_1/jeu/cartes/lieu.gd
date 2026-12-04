# lieu.gd : un point de rendez-vous sur la carte (la forge, le puits, la maison de Bram...).
# Les routines des villageois (donnees/villageois.json) disent à quelle heure aller à quel lieu.
# Le NOM du nœud dans la scène est le nom du lieu (ex : "forge").

class_name Lieu   # Nom du script, utilisable partout sous le nom "Lieu".
extends Marker2D  # Marker2D = un simple repère visible dans l'éditeur (une petite croix).

@export var regard: Vector2i = Vector2i.DOWN  # Vers où regarde un villageois qui travaille ici (ex : vers l'enclume).


# Appelée quand le lieu entre dans le jeu : on l'étiquette "lieux" pour que la carte le retrouve.
func _enter_tree() -> void:
	add_to_group("lieux")


# Renvoie la case où se trouve ce lieu.
func case() -> Vector2i:
	return Vector2i((position / Carte.TAILLE_CASE).floor())  # Position en pixels ÷ 32, arrondie vers le bas.
