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
const POLICE_TITRE := preload("res://assets/polices/PixelifySans.ttf")   # Police décorative, réservée aux grands titres (22/12).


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


# Un grand titre (police décorative avec contour sombre, réservée aux titres).
static func titre(contenu: String, taille := 24, couleur := OR) -> Label:
	var l := Label.new()                                         # Crée l'étiquette du titre.
	l.text = contenu                                             # Pose le texte du titre.
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER         # Centre le titre horizontalement.
	l.add_theme_font_override("font", POLICE_TITRE)              # Applique la police décorative (titres seuls).
	l.add_theme_font_size_override("font_size", Reglages.police(taille))   # Suit la taille du texte.
	l.add_theme_color_override("font_color", couleur)            # Couleur dorée du titre.
	l.add_theme_color_override("font_outline_color", NOIR)       # Contour très sombre pour la lisibilité.
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE                 # La souris passe à travers.
	return l                                                     # Renvoie l'étiquette prête.


# Habille une petite pastille cliquable (bouton Oui/Non, − / +) : dorée si active ou choisie, sombre sinon.
static func habiller_pastille(b: Button, active := false, choisie := false, marge := 4.0) -> void:
	var fond := CASE_VIVE if (active or choisie) else NOIR       # Fond plus vif quand l'option est active ou survolée.
	var bord := OR_VIF if choisie else (BORD_OR if active else BORD)   # Bord doré si choisi ou actif, discret sinon.
	var normal := boite(fond, bord, 1, marge)                    # Style au repos.
	var survol := carte(true, true, marge)                       # Style au survol et à l'appui.
	b.add_theme_stylebox_override("normal", normal)              # Applique le style normal.
	b.add_theme_stylebox_override("hover", survol)               # Applique le style de survol.
	b.add_theme_stylebox_override("pressed", survol)             # Applique le style d'appui.
	b.add_theme_stylebox_override("disabled", boite(NOIR, BORD, 1, marge))   # Style grisé si désactivé.
	var coul := OR if (active or choisie) else TEXTE_PALE        # Texte doré si actif/choisi, pâle sinon.
	b.add_theme_color_override("font_color", coul)               # Couleur du texte au repos.
	for nom in ["font_hover_color", "font_pressed_color", "font_focus_color"]:   # Couleur vive au survol et appui.
		b.add_theme_color_override(nom, OR)
	b.add_theme_color_override("font_disabled_color", ETEINT)    # Couleur éteinte si désactivé.


# Curseur à crans (maquette A du 17/12) : piste remplie, encoches rondes cliquables et glissables à la souris.
class CurseurCrans extends Control:
	signal cran_choisi(index: int)                               # Envoyé quand le joueur clique ou glisse sur un cran.

	var nb_crans := 4                                            # Nombre total de crans (au moins 2).
	var cran := 0                                                # Indice du cran actuellement choisi.
	var actif := false                                           # Vrai si la ligne du réglage est sélectionnée.
	var _glisse := false                                         # Vrai tant que le bouton gauche de la souris est maintenu.

	# Initialise les propriétés souris du curseur.
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP                 # Capte les clics et glissements sans laisser passer.
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND   # Montre la main au survol.

	# Met à jour le nombre de crans, le cran actif et l'état de sélection.
	func configurer(total: int, index: int, selectionne: bool) -> void:
		nb_crans = maxi(2, total)                                # Au moins 2 crans pour éviter une division par zéro.
		cran = clampi(index, 0, nb_crans - 1)                    # Borne l'indice dans les crans valides.
		actif = selectionne                                      # Mémorise si la ligne parente est choisie.
		queue_redraw()                                           # Redessine la piste et les encoches.

	# Convertit une position horizontale en indice de cran le plus proche.
	func _cran_pour_x(x: float) -> int:
		var marge := maxf(8.0, size.y * 0.35)                    # Marge aux deux bouts pour centrer les ronds extrêmes.
		var utile := maxf(1.0, size.x - 2.0 * marge)             # Largeur utile entre le premier et le dernier cran.
		var ratio := clampf((x - marge) / utile, 0.0, 1.0)       # Position normalisée entre 0 et 1.
		return clampi(roundi(ratio * float(nb_crans - 1)), 0, nb_crans - 1)   # Arrondit au cran le plus proche.

	# Gère le clic et le glissement sur la piste du curseur.
	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:   # Clic gauche :
			if event.pressed:                                    #   Début du clic ou glissement :
				_glisse = true                                   #     active le mode glissement,
				var nouveau := _cran_pour_x(event.position.x)    #     trouve le cran sous la souris,
				if nouveau != cran:                              #     met à jour si le cran a changé,
					cran = nouveau
					queue_redraw()
				cran_choisi.emit(nouveau)                        #     prévient le menu (même si clic sur un cran).
			else:                                                #   Relâchement du clic :
				_glisse = false                                  #     termine le glissement.
			accept_event()                                       #   Empêche le bouton parent de recevoir ce clic.
		elif event is InputEventMouseMotion and _glisse:         # Mouvement pendant le glissement :
			var nouveau := _cran_pour_x(event.position.x)        #   trouve le cran suivi,
			if nouveau != cran:                                  #   et met à jour dès qu'on change de cran.
				cran = nouveau
				queue_redraw()
				cran_choisi.emit(nouveau)
			accept_event()                                       #   Garde l'événement sur le curseur.

	# Dessine la piste, la barre dorée remplie et chaque encoche ronde.
	func _draw() -> void:
		var cy := size.y * 0.5                                   # Centre vertical de la piste.
		var marge := maxf(8.0, size.y * 0.35)                    # Marge intérieure aux deux extrémités.
		var gauche := marge                                      # Abscisse du premier cran.
		var droite := maxf(gauche + 1.0, size.x - marge)         # Abscisse du dernier cran.
		var hauteur_piste := clampf(size.y * 0.2, 3.0, 5.0)      # Épaisseur de la piste horizontale.
		draw_rect(Rect2(gauche, cy - hauteur_piste * 0.5, droite - gauche, hauteur_piste), BORD)   # Piste de fond.
		var x_actif := lerpf(gauche, droite, float(cran) / float(maxi(1, nb_crans - 1)))   # Position du cran actif.
		var coul_remplie := OR if actif else BORD_OR             # Couleur dorée jusqu'au cran actif.
		draw_rect(Rect2(gauche, cy - hauteur_piste * 0.5, maxf(0.0, x_actif - gauche), hauteur_piste), coul_remplie)   # Barre remplie.
		var r_base := clampf(size.y * 0.18, 2.5, 4.0)            # Rayon d'une encoche inactive.
		var r_actif := clampf(size.y * 0.32, 4.5, 7.0)           # Rayon du gros rond actif.
		for i in nb_crans:                                       # Dessine chaque cran de gauche à droite :
			var xi := lerpf(gauche, droite, float(i) / float(maxi(1, nb_crans - 1)))   # Abscisse du cran i.
			var pos := Vector2(xi, cy)                           # Centre du rond.
			if i == cran:                                        # Cran actif : gros rond doré cerclé de clair.
				draw_circle(pos, r_actif + 1.5, TEXTE if actif else BORD_OR)
				draw_circle(pos, r_actif, coul_remplie)
			else:                                                # Cran inactif : petit rond discret.
				draw_circle(pos, r_base + 1.0, NOIR)
				draw_circle(pos, r_base, coul_remplie if i < cran else BORD)
