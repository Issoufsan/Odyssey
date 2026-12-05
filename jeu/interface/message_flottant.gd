# message_flottant.gd : un petit texte qui MONTE et S'EFFACE au-dessus du héros (« +1 Pomme »).
# Il reste lisible la nuit (pas assombri), et suit le réglage « taille du texte ».

class_name MessageFlottant  # Utilisable partout sous le nom « MessageFlottant ».
extends Node2D              # Posé dans la carte, à un endroit du monde.

const DUREE := 1.3          # Secondes avant de disparaître.
const MONTEE := 22.0        # Pixels parcourus vers le haut.

var texte: Label            # Le texte.


# Montre un message au-dessus de ce point (en pixels du monde), dans ce parent (la carte).
static func montrer(parent: Node, ou: Vector2, message: String, couleur := Color(1.0, 0.93, 0.6)) -> MessageFlottant:
	var m := MessageFlottant.new()                               # Un nouveau message...
	m.position = ou                                              # ... à cet endroit,
	parent.add_child(m)                                          # ... dans la carte.
	m.texte.text = message                                       # Son texte,
	m.texte.add_theme_color_override("font_color", couleur)      # sa couleur,
	m.texte.reset_size()                                         # sa taille (celle du texte),
	m.texte.position = Vector2(-m.texte.size.x / 2.0, -m.texte.size.y)   # centré au-dessus du point.
	return m                                                     # Renvoyé (pour les tests).


func _ready() -> void:
	z_index = 210                                                # Au-dessus de tout le décor (et de l'étiquette « E »).
	z_as_relative = false
	var brillant := CanvasItemMaterial.new()                     # Pas assombri la nuit.
	brillant.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = brillant
	texte = Label.new()                                          # Le texte...
	texte.use_parent_material = true                             # (lui aussi, pas assombri)
	texte.add_theme_font_size_override("font_size", Reglages.police(10))   # ... à la taille du réglage,
	texte.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.02))   # ... avec un contour sombre,
	texte.add_theme_constant_override("outline_size", 4)         # ... bien lisible sur l'herbe.
	add_child(texte)
	var animation := create_tween()                              # L'animation :
	animation.set_parallel(true)                                 #   deux choses en même temps,
	animation.tween_property(self, "position:y", position.y - MONTEE, DUREE).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)   # il monte,
	animation.tween_property(self, "modulate:a", 0.0, DUREE * 0.45).set_delay(DUREE * 0.55)   # puis s'efface,
	animation.chain().tween_callback(queue_free)                 #   et disparaît.
