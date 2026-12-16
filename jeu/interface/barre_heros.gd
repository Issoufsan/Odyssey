# barre_heros.gd : la BARRE DE VIE du héros sur la carte (en haut à gauche), à la place des cœurs.
# Décision du 08/12 : une barre façon Pokémon pour tout le monde, tout le temps (en combat ET dehors) ;
# rouge partout, plus sombre à 25 % ou moins (mêmes couleurs que les fiches du combat : BarreVie.couleur) ;
# les chiffres seulement pour le héros (« 45 / 60 »).
# La barre GLISSE vers la nouvelle valeur (comme en combat) au lieu de sauter.

class_name BarreHeros   # Utilisable partout sous le nom « BarreHeros ».
extends HBoxContainer   # La barre puis les chiffres, côte à côte.

const DUREE_DESCENTE := 0.7        # Secondes pour que la barre parcoure TOUTE sa longueur.

var pv := 60                       # La vie du héros (la valeur à atteindre).
var pv_max := 60                   # Sa vie maximum.
var pv_affiche := 60.0             # La valeur dessinée en ce moment (elle glisse vers pv).
var barre: Control                 # Le dessin de la barre.
var chiffres: Label                # « 45 / 60 ».
var _premiere := true              # Vrai jusqu'au 1er « definir » : la barre se place d'un coup (pas de glissade au lancement).


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	barre = Control.new()                                    # La barre (dessinée à la main, voir _dessiner).
	barre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	barre.size_flags_vertical = Control.SIZE_SHRINK_CENTER  # Centrée en hauteur sur les chiffres.
	barre.draw.connect(_dessiner)
	add_child(barre)
	chiffres = _texte(Color(0.95, 0.93, 0.88))               # Les chiffres, à droite de la barre.
	add_child(chiffres)
	changer_taille(11.0)


# Un texte à contour sombre (lisible sur l'herbe comme sur la neige).
func _texte(couleur: Color) -> Label:
	var t := Label.new()
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", couleur)
	t.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


# Règle les tailles d'après la hauteur voulue (la hauteur des icônes de l'interface, voir Hud.appliquer_taille).
func changer_taille(hauteur: float) -> void:
	barre.custom_minimum_size = Vector2(roundf(hauteur * 5.5), maxf(4.0, roundf(hauteur * 0.55)))   # Longue et fine.
	chiffres.add_theme_font_size_override("font_size", Reglages.police(9))
	chiffres.add_theme_constant_override("outline_size", maxi(3, Reglages.police(3)))
	add_theme_constant_override("separation", roundi(hauteur * 0.3))
	barre.queue_redraw()


# Donne les valeurs du héros (appelé à chaque image par le Hud).
func definir(nouveau_pv: int, nouveau_max: int) -> void:
	pv = nouveau_pv
	pv_max = maxi(1, nouveau_max)
	if _premiere:                                            # Au lancement : déjà à la bonne valeur.
		pv_affiche = pv
		_premiere = false
	chiffres.text = "%d / %d" % [pv, pv_max]                 # Les chiffres disent la vraie valeur tout de suite.
	barre.queue_redraw()


# À chaque image : la barre glisse vers la vraie valeur.
func _process(delta: float) -> void:
	if is_equal_approx(pv_affiche, pv):
		return
	pv_affiche = move_toward(pv_affiche, pv, pv_max / DUREE_DESCENTE * delta)
	barre.queue_redraw()


# La part de vie dessinée (0 à 1).
func part() -> float:
	return clampf(pv_affiche / float(pv_max), 0.0, 1.0)


# Dessine la barre : un creux sombre, la vie de la bonne couleur, un reflet clair en haut.
func _dessiner() -> void:
	var zone := Rect2(Vector2.ZERO, barre.size)
	barre.draw_rect(zone.grow(1), Color(0.02, 0.02, 0.02, 0.9))            # Le contour noir...
	barre.draw_rect(zone, Color(0.25, 0.2, 0.18, 0.9))                     # ... et le fond (la vie perdue).
	var p := part()
	if p > 0.0:
		var plein := Rect2(zone.position, Vector2(maxf(1.0, zone.size.x * p), zone.size.y))
		barre.draw_rect(plein, BarreVie.couleur(p))                         # Rouge normal, ou rouge sombre sous 25 %.
		barre.draw_rect(Rect2(plein.position, Vector2(plein.size.x, 1)), Color(1, 1, 1, 0.35))   # Le reflet.
