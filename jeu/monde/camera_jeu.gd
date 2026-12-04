# camera_jeu.gd : la caméra qui suit le héros.
# Elle reste collée au héros au PIXEL près (aucun lissage) : c'est ce qui évite que le décor
# et les PNJ « tremblent » quand on marche (leçon de la version 1).

class_name CameraJeu
extends Camera2D


func _ready() -> void:
	position_smoothing_enabled = false   # Pas de lissage : le lissage crée des demi-pixels.
	var parent := get_parent() as Personnage
	ajuster_aux_bords(parent.zone if parent else null)


# Empêche la caméra de montrer le vide au-delà des bords de la carte.
func ajuster_aux_bords(zone: Zone) -> void:
	if zone == null:
		zone = get_tree().get_first_node_in_group("zone")
	if zone == null:
		return
	var bords := zone.bords_en_pixels()
	var vue := Vector2i(get_viewport_rect().size)              # Ce que l'écran montre (en pixels du jeu).
	# Petite pièce (plus petite que l'écran) : la caméra reste CENTRÉE sur la pièce, le reste est noir.
	if bords.size.x < vue.x:
		var milieu := bords.position.x + bords.size.x / 2
		bords.position.x = milieu - vue.x / 2
		bords.size.x = vue.x
	if bords.size.y < vue.y:
		var milieu := bords.position.y + bords.size.y / 2
		bords.position.y = milieu - vue.y / 2
		bords.size.y = vue.y
	limit_left = bords.position.x
	limit_top = bords.position.y
	limit_right = bords.end.x
	limit_bottom = bords.end.y
