# camera_jeu.gd : la caméra qui suit le héros.
# Elle reste collée au héros au PIXEL près (aucun lissage) : c'est ce qui évite que le décor
# et les PNJ « tremblent » quand on marche (leçon de la version 1).

class_name CameraJeu
extends Camera2D


func _ready() -> void:
	position_smoothing_enabled = false   # Pas de lissage : le lissage crée des demi-pixels.
	var parent := get_parent() as Personnage
	ajuster_aux_bords(parent.zone if parent else null)
	offset = decalage_demi_pixel(self)   # Aligne le coin haut-gauche sur un pixel entier.
	get_viewport().size_changed.connect(_sur_taille_changee)   # Recalcule les bords si la fenêtre ou le zoom change.


# Met à jour le décalage d'un demi-pixel à chaque image (selon si la caméra est collée à un bord).
func _process(_delta: float) -> void:
	offset = decalage_demi_pixel(self)   # Garde le coin haut-gauche sur un pixel entier même près des bords.


# Recalcule les bords de la caméra quand la taille vue par la fenêtre change.
func _sur_taille_changee() -> void:
	var parent := get_parent() as Personnage   # Le personnage suivi par cette caméra.
	ajuster_aux_bords(parent.zone if parent else null)   # Met à jour les limites selon la nouvelle taille de vue.
	offset = decalage_demi_pixel(self)   # Recalcule le demi-pixel si la parité de la vue change.


# Renvoie le décalage d'un demi-pixel sur chaque axe impair, sauf si la caméra est déjà collée à une limite.
static func decalage_demi_pixel(camera: Camera2D) -> Vector2:
	var vue := camera.get_viewport_rect().size   # Taille de la vue en pixels du jeu.
	var demi := vue / 2.0   # Moitié de la vue utilisée par Camera2D pour centrer.
	var pos := camera.global_position   # Position actuelle de la caméra dans le monde.
	var x := 0.0   # Décalage horizontal par défaut (aucun).
	if int(roundf(vue.x)) % 2 != 0 and pos.x > float(camera.limit_left) + demi.x and pos.x < float(camera.limit_right) - demi.x:
		x = 0.5   # Ajoute 0,5 px en largeur si la vue est impaire et non collée aux bords gauche/droit.
	var y := 0.0   # Décalage vertical par défaut (aucun).
	if int(roundf(vue.y)) % 2 != 0 and pos.y > float(camera.limit_top) + demi.y and pos.y < float(camera.limit_bottom) - demi.y:
		y = 0.5   # Ajoute 0,5 px en hauteur si la vue est impaire et non collée aux bords haut/bas.
	return Vector2(x, y)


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
