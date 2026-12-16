# style_menu.gd : LE STYLE DE TOUS LES MENUS (demande d'Issouf, 16/12 : partout les couleurs du sac).
# BLOC COMMUN : une couleur se change ICI, une seule fois, et tous les écrans suivent. Aucun écran n'écrit ses propres couleurs.
# Les couleurs viennent de la maquette B de l'onglet Héros (fond violet presque noir, cases arrondies, bord doré).

class_name StyleMenu   # Utilisable partout sous le nom « StyleMenu ».
extends RefCounted     # (jamais créé : seulement des couleurs et des fonctions)

const OR := Color(0.95, 0.8, 0.45)        # L'or des titres et du texte choisi.
const OR_VIF := Color(0.98, 0.82, 0.4)    # Le bord de ce qui est sous le curseur.
const BORD_OR := Color("dab867")          # Le bord doré d'une fenêtre.
const NOIR := Color("120f1a")             # Le fond d'une fenêtre (opaque)...
const FOND := Color("120f1af7")           # ... et le même, à peine transparent (posé sur le jeu).
const VOILE := Color("0a0710b3")          # Le voile sombre sur le jeu, derrière un écran entier.
const CASE := Color("1c1726")             # Le fond d'une case, d'une carte, d'un bouton.
const CASE_VIVE := Color("251d33")        # Le fond de ce qui est montré ou choisi.
const BORD := Color("3d3350")             # Le bord discret d'une case.
const TEXTE := Color(0.92, 0.9, 0.85)     # Le texte normal.
const TEXTE_PALE := Color("b3a9c2")       # Le texte secondaire (aides, sous-titres).
const PALE := Color("9a90ac")             # Le texte très discret (emplacement vide, place libre).
const ETEINT := Color("6b617c")           # Un bouton ou un choix impossible.
const VERT := Color(0.62, 0.92, 0.55)     # Ce qui monte, ce qui est réussi.
const ROUGE := Color(1.0, 0.55, 0.45)     # Ce qui baisse, un refus.


# Un rectangle arrondi : fond, bord, épaisseur du bord, marge intérieure. Toutes les boîtes des menus passent par ici.
static func boite(fond: Color, bord: Color, epaisseur := 1, marge := 4.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fond
	s.border_color = bord
	s.set_border_width_all(epaisseur)
	s.set_corner_radius_all(4)                                   # Les coins arrondis de la maquette.
	s.set_content_margin_all(marge)
	return s


# Le cadre d'une fenêtre : fond presque noir, bord doré.
static func fenetre(marge := 9.0) -> StyleBoxFlat:
	return boite(FOND, BORD_OR, 2, marge)


# Une carte, une plaque ou une case. "montree" : c'est elle qu'on regarde ; "choisie" : le curseur est dessus (lueur dorée).
static func carte(montree := false, choisie := false, marge := 4.0) -> StyleBoxFlat:
	var s := boite(CASE_VIVE if montree else CASE, OR_VIF if choisie else (OR.darkened(0.25) if montree else BORD), 1, marge)   # (bord toujours de 1 : rien ne bouge)
	if choisie:
		s.shadow_color = Color(OR, 0.25)
		s.shadow_size = 3
	return s


# Une barre (vie, XP, quêtes) : son fond, ou sa partie remplie.
static func barre(couleur := NOIR, remplie := false) -> StyleBoxFlat:
	var s := boite(couleur, couleur if remplie else BORD, 1, 0.0)
	s.set_corner_radius_all(3)
	return s


# Habille un bouton : repos, survol, appui, impossible.
static func habiller_bouton(b: Button, marge := 4.0, choisi := false) -> void:
	b.add_theme_stylebox_override("normal", carte(choisi, choisi, marge))
	b.add_theme_stylebox_override("hover", carte(true, true, marge))
	b.add_theme_stylebox_override("pressed", carte(true, true, marge))
	b.add_theme_stylebox_override("disabled", boite(NOIR, BORD, 1, marge))
	b.add_theme_color_override("font_color", OR if choisi else TEXTE)
	for nom in ["font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(nom, OR)
	b.add_theme_color_override("font_disabled_color", ETEINT)


# Un texte de cette couleur et de cette taille (elle suit le réglage « taille du texte »). Il ne gêne pas la souris.
static func texte(contenu: String, taille := 8, couleur := TEXTE) -> Label:
	var l := Label.new()
	l.text = contenu
	l.add_theme_font_size_override("font_size", Reglages.police(taille))
	l.add_theme_color_override("font_color", couleur)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
