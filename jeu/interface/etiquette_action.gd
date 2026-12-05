# etiquette_action.gd : l'étiquette qui flotte au-dessus d'un villageois ou d'un objet : « [E] Parler ».
# Décision (2026-12-05) : on doit voir CE QU'ON VA FAIRE (Parler, Regarder, Lire, Dormir...), pas juste « E ».
# Style : une petite bulle sombre, la touche dans un carré doré (≠ du bandeau des portes, en bas de l'écran).
# Elle reste bien visible la nuit (pas assombrie par la teinte du monde).

class_name EtiquetteAction
extends Node2D

var cadre: PanelContainer          # La bulle.
var touche: Label                  # « E », dans son carré doré.
var verbe: Label                   # « Parler », « Regarder »...


func _ready() -> void:
	z_index = 200                                              # Au-dessus de tout le décor...
	z_as_relative = false
	var brillant := CanvasItemMaterial.new()                   # ... et pas assombrie la nuit.
	brillant.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = brillant
	cadre = PanelContainer.new()
	cadre.use_parent_material = true
	var style := StyleBoxFlat.new()                            # Bulle sombre, bord clair, coins arrondis.
	style.bg_color = Color(0.1, 0.08, 0.14, 0.92)
	style.border_color = Color(0.95, 0.88, 0.7)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 3
	style.content_margin_right = 6
	style.content_margin_top = 1
	style.content_margin_bottom = 1
	cadre.add_theme_stylebox_override("panel", style)
	add_child(cadre)
	var ligne := HBoxContainer.new()
	ligne.use_parent_material = true
	ligne.add_theme_constant_override("separation", 4)
	cadre.add_child(ligne)
	var carre := PanelContainer.new()                          # Le carré doré de la touche.
	carre.use_parent_material = true
	var style_touche := StyleBoxFlat.new()
	style_touche.bg_color = Color(0.85, 0.68, 0.32)
	style_touche.set_corner_radius_all(2)
	style_touche.content_margin_left = 3
	style_touche.content_margin_right = 3
	carre.add_theme_stylebox_override("panel", style_touche)
	ligne.add_child(carre)
	touche = Label.new()
	touche.use_parent_material = true
	touche.text = "E"
	touche.add_theme_color_override("font_color", Color(0.12, 0.08, 0.04))
	carre.add_child(touche)
	verbe = Label.new()
	verbe.use_parent_material = true
	verbe.add_theme_color_override("font_color", Color(1, 0.97, 0.9))
	ligne.add_child(verbe)
	visible = false
	appliquer_taille()                                         # Les tailles de police du réglage « taille du texte ».
	Reglages.taille_texte_changee.connect(appliquer_taille)


# Règle les polices selon le réglage « taille du texte » (9 et 10 en « petit », l'ancienne taille).
func appliquer_taille() -> void:
	touche.add_theme_font_size_override("font_size", Reglages.police(9))
	verbe.add_theme_font_size_override("font_size", Reglages.police(10))
	if visible:
		montrer(verbe.text, position + Vector2(cadre.size.x / 2.0, cadre.size.y))   # On la recentre.


# Montre l'étiquette avec ce verbe, centrée au-dessus de ce point (en pixels, depuis le parent).
func montrer(texte: String, au_dessus_de: Vector2) -> void:
	verbe.text = texte
	visible = true
	cadre.reset_size()                                         # La bulle prend la taille du texte...
	position = au_dessus_de - Vector2(cadre.size.x / 2.0, cadre.size.y)   # ... et se centre au-dessus du point.


func cacher() -> void:
	visible = false
