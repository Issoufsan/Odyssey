# barre_heros.gd : la BARRE DE VIE du héros sur la carte (en haut à gauche), à la place des cœurs.
# Décision du 08/12 : une barre façon Pokémon pour tout le monde, tout le temps (en combat ET dehors) ;
# rouge partout, plus sombre à 25 % ou moins (mêmes couleurs que les fiches du combat : BarreVie.couleur) ;
# les chiffres seulement pour le héros (« 45 / 60 »). L'armure : une petite icône et son nombre, s'il y en a.
# La barre GLISSE vers la nouvelle valeur (comme en combat) au lieu de sauter.

class_name BarreHeros   # Utilisable partout sous le nom « BarreHeros ».
extends HBoxContainer   # La barre, les chiffres, puis l'armure, côte à côte.

const ICONE_ARMURE := "res://assets/graphismes/lpc/objets/icones/rpg/A_Armour01.png"   # La petite armure.
const DUREE_DESCENTE := 0.7        # Secondes pour que la barre parcoure TOUTE sa longueur.

var pv := 60                       # La vie du héros (la valeur à atteindre).
var pv_max := 60                   # Sa vie maximum.
var pv_affiche := 60.0             # La valeur dessinée en ce moment (elle glisse vers pv).
var armure := 0                    # Ses points d'armure.
var barre: Control                 # Le dessin de la barre.
var chiffres: Label                # « 45 / 60 ».
var icone_armure: TextureRect      # L'icône d'armure (cachée sans armure).
var texte_armure: Label            # Le nombre de points d'armure.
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
	icone_armure = TextureRect.new()                         # L'armure, au bout.
	icone_armure.texture = load(ICONE_ARMURE)
	icone_armure.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone_armure.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone_armure.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icone_armure.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(icone_armure)
	texte_armure = _texte(Color(0.78, 0.8, 0.85))            # (gris, comme l'acier)
	add_child(texte_armure)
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
	for t in [chiffres, texte_armure]:
		t.add_theme_font_size_override("font_size", Reglages.police(9))
		t.add_theme_constant_override("outline_size", maxi(3, Reglages.police(3)))
	icone_armure.custom_minimum_size = Vector2(hauteur, hauteur)
	add_theme_constant_override("separation", roundi(hauteur * 0.3))
	barre.queue_redraw()


# Donne les valeurs du héros (appelé à chaque image par le Hud).
func definir(nouveau_pv: int, nouveau_max: int, nouvelle_armure := 0) -> void:
	pv = nouveau_pv
	pv_max = maxi(1, nouveau_max)
	armure = nouvelle_armure
	if _premiere:                                            # Au lancement : déjà à la bonne valeur.
		pv_affiche = pv
		_premiere = false
	chiffres.text = "%d / %d" % [pv, pv_max]                 # Les chiffres disent la vraie valeur tout de suite.
	icone_armure.visible = armure > 0
	texte_armure.visible = armure > 0
	texte_armure.text = str(armure)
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
