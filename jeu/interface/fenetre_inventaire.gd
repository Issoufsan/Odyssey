# fenetre_inventaire.gd : la FENÊTRE DU SAC et des COFFRES / BIBLIOTHÈQUES, façon Minecraft.
#
#   ┌──────────────────────────────┐
#   │ Coffre d'Aldren              │   <- le contenu du coffre (seulement si on a ouvert un coffre)
#   │ [][][][][][]                 │
#   │ [][][][][][]                 │
#   │ Sac                    🪙 12 │   <- le sac du héros, et ses pièces
#   │ [][][][][][]                 │
#   │ [][][][][][]                 │
#   │ Clic : prendre/poser ...     │   <- l'aide (ou un petit message)
#   └──────────────────────────────┘
#
# SOURIS : clic = prendre / poser TOUTE la pile (elle suit la souris) ; on peut aussi la GLISSER-DÉPOSER ;
#          Maj+clic = la ranger d'un coup dans l'autre grille ; clic droit = lire un livre / utiliser.
# CLAVIER / MANETTE : flèches = le curseur (cadre doré) ; E (A) = prendre / poser ; Maj+E (X+A) = ranger d'un coup ;
#          Espace (Y) = lire / utiliser ; Échap, Retour ou I (B) = fermer.
# Au survol : une bulle d'info, dans cet ordre : NOM (et « 12/99 »), PRIX (en boutique), EFFETS, DESCRIPTION. Le jeu est EN PAUSE pendant que la fenêtre est ouverte.

class_name FenetreInventaire  # Utilisable partout sous le nom « FenetreInventaire ».
extends CanvasLayer           # Une couche d'interface, au-dessus du jeu.

signal ferme  # Envoyé quand la fenêtre se ferme.

const COLONNES := 6                    # 6 cases par rangée.
const TAILLE_CASE := 34                # Une case : 34 x 34 pixels (l'icône fait 32).
const ECART := 3                       # L'espace entre deux cases.
const OR := Color(0.95, 0.8, 0.45)     # La couleur dorée des titres.
const HAUT := "haut"                   # La grille du haut (coffre, bibliothèque).
const BAS := "sac"                     # La grille du bas (le sac).
const EQUIP := "equip"                 # Les 8 emplacements du héros (grand menu, onglet Sac) : 0-3 à gauche, 4-7 à droite.
const ECHELLE_HEROS := 2               # Le héros dessiné entre ses emplacements : 2 fois sa taille.
const BARRE := "barre"                 # Les 4 cases de la barre rapide, sous le sac (grand menu) : des raccourcis.

var rangement: Rangement               # Le coffre / la bibliothèque ouvert (null = seulement le sac).
var main = null                        # La pile « tenue » (qui suit la souris), ou null.
var origine_main := ["", -1]           # D'où vient la pile tenue (pour la rendre si on ferme).
var curseur := [BAS, 0]                # La case choisie au clavier (ou survolée par la souris).
var glisse := false                    # Vrai pendant un glisser-déposer (bouton de la souris appuyé).
var case_appui := ["", -1]             # La case où le bouton a été appuyé.
var lecture_ouverte := false           # Vrai pendant qu'on lit un livre.
var _souris := false                   # Vrai si la souris a bougé en dernier (sinon : clavier).
var _pause_avant := false              # Le jeu était-il déjà en pause avant l'ouverture ?
var _message_restant := 0.0            # Secondes avant que le petit message redevienne l'aide.

var fond: ColorRect                    # Le voile sombre derrière la fenêtre.
var cadre: PanelContainer              # La fenêtre.
var titre_haut: Label                  # « Coffre d'Aldren ».
var grille_haut: GridContainer         # Les cases du coffre.
var titre_sac: Label                   # « Sac ».
var texte_pieces: Label                # Le nombre de pièces.
var icone_pieces: TextureRect          # La petite pièce.
var grille_sac: GridContainer          # Les cases du sac.
var message: Label                     # L'aide, ou un petit message (« Tu es déjà en pleine forme »).
var bulle: PanelContainer              # La bulle d'info.
var bulle_nom: Label                   # Son nom.
var bulle_pile: Label                  # Combien dans la case, sur le maximum (« 12/99 »), à droite du nom.
var ligne_prix: HBoxContainer          # La ligne du prix (seulement en boutique) : la pièce et le prix.
var bulle_piece: IconePiece            # La petite pièce dessinée devant le prix.
var bulle_prix: Label                  # Le prix (« 6 », « 38 (prix d'ami, au lieu de 40) »).
var bulle_effets: Label                # Les avantages, effets (« Rend 10 PV »), en vert.
var bulle_texte: Label                 # Sa description.
var dessin_main: Control               # La pile tenue, dessinée sous la souris.
var icone_main: TextureRect
var nombre_main: Label
var page: PanelContainer               # Le livre ouvert (une page de parchemin).
var page_titre: Label
var page_defile: ScrollContainer
var page_texte: Label
var page_pied: Label
var cases_haut: Array = []             # Les cases dessinées du haut.
var cases_sac: Array = []              # Les cases dessinées du sac.
var cases_equip: Array = []            # Les 8 cases des emplacements du héros (vide si pas de panneau du héros).
var cases_barre: Array = []            # Les 4 cases de la barre rapide (vide si pas de panneau du héros).
var ligne_barre: HBoxContainer         # La barre rapide sous le sac : son titre et ses 4 cases.
var panneau_heros: VBoxContainer       # Le héros et ses emplacements (seulement dans le grand menu).
var colonne_gauche: VBoxContainer      # Tête, Corps, Jambes, Pieds.
var colonne_droite: VBoxContainer      # Arme, Main gauche, Bague, Collier.
var apercu: Apparence                  # Le héros dessiné (le même dessin qu'en jeu).
var titre_heros: Label                 # « Héros ».
var texte_bonus: Label                 # Ce que donne l'équipement (« Force +2 · Défense +2 »).
# MODE « DONNER » (rapport du 08/12 : pour offrir un objet, on doit voir son image et sa fiche, pas une liste de mots) :
var sur_cadeau := Callable()           # Appelée avec l'identifiant de l'objet choisi ("" = annulé). Vide = fenêtre normale.
var pour_qui := ""                     # À qui on donne (« Lysa »), pour le titre.
var exclus: Array = []                 # Les objets qu'on ne peut pas donner.


# Ouvre la fenêtre (une seule à la fois). rangement = null : seulement le sac.
static func ouvrir(parent: Node, r: Rangement = null) -> FenetreInventaire:
	for deja in parent.get_tree().get_nodes_in_group("fenetre_inventaire"):   # Déjà ouverte :
		return deja                                              #   on garde celle-là.
	var f := FenetreInventaire.new()                             # Une nouvelle fenêtre...
	f.rangement = r                                              # ... pour ce coffre (ou le sac seul),
	if r == null and not GrandMenu.changement:                   # (Le sac seul : on entend le sac s'ouvrir ; un coffre a son propre son.)
		Sons.jouer_effet("sac_ouvrir")
	parent.add_child(f)                                          # ... affichée.
	return f                                                     # Renvoyée.


# Ouvre le sac pour CHOISIR un objet à donner à quelqu'un : on voit l'image et la fiche de chaque objet.
# E / clic sur un objet : il est choisi (quand_choisi(id)) et la fenêtre se ferme ; Échap : quand_choisi("").
static func choisir_cadeau(parent: Node, qui: String, quand_choisi: Callable, objets_exclus: Array = []) -> FenetreInventaire:
	for deja in parent.get_tree().get_nodes_in_group("fenetre_inventaire"):   # (Une seule fenêtre à la fois.)
		deja.fermer()
	var f := FenetreInventaire.new()                             # Une nouvelle fenêtre (le sac seul)...
	f.sur_cadeau = quand_choisi                                  # ... en mode « donner »,
	f.pour_qui = qui
	f.exclus = objets_exclus
	Sons.jouer_effet("sac_ouvrir")
	parent.add_child(f)
	return f


# Vrai si la fenêtre sert à choisir un cadeau.
func mode_cadeau() -> bool:
	return sur_cadeau.is_valid()


# ------------------------------------------------------------------ CONSTRUCTION

func _ready() -> void:
	add_to_group("fenetre_inventaire")
	layer = 110                                                  # Au-dessus de tout (jeu, dialogues, nom du lieu).
	process_mode = Node.PROCESS_MODE_ALWAYS                      # Elle marche pendant la pause du jeu.
	_pause_avant = get_tree().paused                             # Le jeu se met en pause derrière.
	get_tree().paused = true
	if rangement == null and not mode_cadeau():                  # Le sac seul : c'est l'onglet « Sac » du grand menu (Tab).
		GrandMenu.ajouter_bande.call_deferred(self, GrandMenu.SAC)   # (après la construction : par-dessus le voile)
	fond = ColorRect.new()                                       # Le voile sombre (il arrête aussi les clics).
	fond.color = Color(0, 0, 0, 0.45)
	fond.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fond)
	cadre = PanelContainer.new()                                 # La fenêtre : fond sombre, bord doré (comme les dialogues).
	cadre.add_theme_stylebox_override("panel", _style(Color(0.07, 0.06, 0.1, 0.95), OR.darkened(0.15), 2, 10))
	cadre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cadre)
	var rangee := HBoxContainer.new()                            # À gauche le héros (grand menu), à droite le sac.
	rangee.add_theme_constant_override("separation", 10)
	rangee.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cadre.add_child(rangee)
	if avec_equipement():                                        # Grand menu, onglet Sac : le héros et ses 8 emplacements.
		_construire_panneau_heros()
		rangee.add_child(panneau_heros)
	var colonne := VBoxContainer.new()                           # Tout, de haut en bas.
	colonne.add_theme_constant_override("separation", 4)
	colonne.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rangee.add_child(colonne)
	titre_haut = _label(OR)                                      # Le titre du coffre...
	colonne.add_child(titre_haut)
	grille_haut = _grille()                                      # ... et ses cases.
	colonne.add_child(grille_haut)
	var ligne := HBoxContainer.new()                             # « Sac » ... et les pièces à droite.
	ligne.mouse_filter = Control.MOUSE_FILTER_IGNORE
	colonne.add_child(ligne)
	titre_sac = _label(OR)
	titre_sac.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ligne.add_child(titre_sac)
	icone_pieces = TextureRect.new()                             # La petite pièce.
	icone_pieces.texture = CatalogueObjets.icone(Sac.PIECES)
	icone_pieces.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone_pieces.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone_pieces.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ligne.add_child(icone_pieces)
	texte_pieces = _label(Color(1.0, 0.9, 0.55))                 # Le nombre de pièces.
	ligne.add_child(texte_pieces)
	grille_sac = _grille()                                       # Les cases du sac.
	colonne.add_child(grille_sac)
	if avec_equipement():                                        # Le grand menu : la barre rapide sous le sac.
		ligne_barre = HBoxContainer.new()
		ligne_barre.add_theme_constant_override("separation", ECART)
		ligne_barre.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var titre_barre := _label(OR)                            # « Barre rapide (1 à 4) ».
		titre_barre.text = "Barre\nrapide"
		titre_barre.add_theme_font_size_override("font_size", Reglages.police(8))   # (petit : la rangée garde la hauteur d'une case)
		titre_barre.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		titre_barre.custom_minimum_size.x = 2 * (TAILLE_CASE + ECART) - ECART
		ligne_barre.add_child(titre_barre)
		colonne.add_child(ligne_barre)
	message = _label(Color(0.85, 0.82, 0.75))                    # L'aide (en bas).
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.custom_minimum_size.x = COLONNES * (TAILLE_CASE + ECART)
	colonne.add_child(message)
	_construire_bulle()                                          # La bulle d'info.
	_construire_main()                                           # La pile tenue.
	_construire_page()                                           # Le livre ouvert.
	_creer_cases()                                               # Les cases des deux grilles.
	curseur = [HAUT, 0] if a_une_grille_haut() else [BAS, 0]     # Le curseur commence en haut à gauche.
	if rangement:                                                # Un coffre : son couvercle se lève,
		rangement.animer_ouverture(true)
		rangement.inventaire().change.connect(_maj)              #   et la fenêtre suit son contenu.
	Sac.contenu.change.connect(_maj)                             # La fenêtre suit le contenu du sac.
	if avec_equipement():
		Equipement.cases.change.connect(_maj)                    # ... et ce que porte le héros.
	appliquer_taille()                                           # Les polices du réglage « taille du texte ».
	Reglages.taille_texte_changee.connect(appliquer_taille)
	_dire("")                                                    # L'aide.
	_maj()                                                       # Le contenu.


# Vrai si la fenêtre montre le héros et ses emplacements : le sac seul du grand menu (pas un coffre, pas « donner », pas une boutique).
func avec_equipement() -> bool:
	return rangement == null and not mode_cadeau() and not a_des_prix()


# Le panneau du héros (maquette choisie le 08/12) : 4 emplacements à gauche, le héros au milieu, 4 à droite, les bonus dessous.
func _construire_panneau_heros() -> void:
	panneau_heros = VBoxContainer.new()
	panneau_heros.add_theme_constant_override("separation", 4)
	panneau_heros.mouse_filter = Control.MOUSE_FILTER_IGNORE
	titre_heros = _label(OR)                                     # « Héros ».
	titre_heros.text = "Héros"
	panneau_heros.add_child(titre_heros)
	var ligne := HBoxContainer.new()                             # [4 cases] [le héros] [4 cases]
	ligne.add_theme_constant_override("separation", 4)
	ligne.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panneau_heros.add_child(ligne)
	colonne_gauche = _colonne_emplacements()
	ligne.add_child(colonne_gauche)
	var place := Panel.new()                                     # La place du héros : un fond sombre.
	place.custom_minimum_size = Vector2(70, 4 * TAILLE_CASE + 3 * ECART)
	place.add_theme_stylebox_override("panel", _style(Color(0.12, 0.1, 0.14), Color(0.3, 0.25, 0.2), 1, 0))
	place.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place.clip_contents = true                                   # (le dessin ne déborde pas)
	ligne.add_child(place)
	apercu = Apparence.new()                                     # Le héros, pieds en bas de la place.
	apercu.avec_equipement = true                                # L'aperçu affiche aussi les calques de l'équipement porté.
	apercu.scale = Vector2(ECHELLE_HEROS, ECHELLE_HEROS)
	apercu.position = Vector2(35, place.custom_minimum_size.y - 12 - 16 * ECHELLE_HEROS)
	place.add_child(apercu)
	var heros := _heros()
	if heros and heros.look:                                     # Le look du créateur...
		apercu.charger_heros(heros.look)
	elif heros and heros.dossier_apparence != "":                # ... ou ses calques.
		apercu.charger(heros.dossier_apparence)
	else:                                                        # Repli (tests sans carte) : look par défaut.
		apercu.charger_heros(ApparenceHeros.par_defaut())
	apercu.arreter(Vector2i.DOWN)                                # Immobile, de face.
	colonne_droite = _colonne_emplacements()
	ligne.add_child(colonne_droite)
	texte_bonus = _label(Color(0.62, 0.92, 0.55))                # Les bonus de l'équipement, en vert.
	texte_bonus.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texte_bonus.custom_minimum_size.x = 70 + 2 * TAILLE_CASE + 8
	panneau_heros.add_child(texte_bonus)


# Une colonne vide de 4 emplacements (les cases sont créées par _creer_cases).
func _colonne_emplacements() -> VBoxContainer:
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", ECART)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


# Le héros du jeu (pour le dessiner), ou null.
func _heros() -> Personnage:
	var monde := get_tree().get_first_node_in_group("monde")
	return monde.get("heros") if monde else null


# Un style de cadre (fond, bord, coins, marges).
func _style(fond_couleur: Color, bord: Color, epaisseur: int, marge: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fond_couleur                                    # Le fond,
	s.border_color = bord                                        # le bord,
	s.set_border_width_all(epaisseur)
	s.set_corner_radius_all(4)                                   # les coins un peu arrondis,
	s.set_content_margin_all(marge)                              # les marges.
	return s


# Un texte simple, de cette couleur, qui ne gêne pas la souris.
func _label(couleur: Color) -> Label:
	var l := Label.new()
	l.add_theme_color_override("font_color", couleur)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


# Une grille de 6 colonnes.
func _grille() -> GridContainer:
	var g := GridContainer.new()
	g.columns = COLONNES
	g.add_theme_constant_override("h_separation", ECART)
	g.add_theme_constant_override("v_separation", ECART)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return g


# Crée les cases dessinées (autant que de cases dans chaque inventaire).
func _creer_cases() -> void:
	for c in cases_haut + cases_sac + cases_equip + cases_barre: # Les anciennes cases (le sac a pu grandir) :
		c.queue_free()                                           #   on les enlève.
	cases_haut.clear()
	cases_sac.clear()
	cases_equip.clear()
	cases_barre.clear()
	if ligne_barre:                                              # Les 4 cases de la barre rapide.
		for i in BarreRapide.TAILLE:
			var c := CaseDessinee.new()
			c.nom_vide = str(i + 1)
			c.size_flags_vertical = Control.SIZE_SHRINK_CENTER   # (jamais étirée par le titre)
			ligne_barre.add_child(c)
			cases_barre.append(c)
	if panneau_heros:                                            # Les 8 emplacements du héros, avec leur nom quand ils sont vides.
		for i in Equipement.EMPLACEMENTS.size():
			var c := CaseDessinee.new()
			c.nom_vide = Equipement.NOMS[Equipement.EMPLACEMENTS[i]]
			(colonne_gauche if i < 4 else colonne_droite).add_child(c)
			cases_equip.append(c)
	titre_haut.visible = rangement != null                       # Pas de coffre : pas de grille du haut.
	grille_haut.visible = rangement != null
	if rangement:
		for i in rangement.inventaire().taille():                # Une case par place du coffre.
			var c := CaseDessinee.new()
			grille_haut.add_child(c)
			cases_haut.append(c)
	for i in Sac.contenu.taille():                               # Une case par place du sac.
		var c := CaseDessinee.new()
		grille_sac.add_child(c)
		cases_sac.append(c)


func _construire_bulle() -> void:
	bulle = PanelContainer.new()                                 # La bulle : petit cadre sombre.
	bulle.add_theme_stylebox_override("panel", _style(Color(0.12, 0.09, 0.15, 0.97), Color(0.95, 0.88, 0.7), 1, 5))
	bulle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bulle.visible = false
	add_child(bulle)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bulle.add_child(col)
	var ligne_nom := HBoxContainer.new()                         # 1. Le nom, et à droite « 12/99 ».
	ligne_nom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ligne_nom.add_theme_constant_override("separation", 8)
	col.add_child(ligne_nom)
	bulle_nom = _label(OR)                                       #   Le nom, en doré.
	bulle_nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL   #   (il pousse le nombre tout à droite)
	ligne_nom.add_child(bulle_nom)
	bulle_pile = _label(Color(0.7, 0.68, 0.62))                  #   « 12/99 », en gris clair.
	ligne_nom.add_child(bulle_pile)
	ligne_prix = HBoxContainer.new()                             # 2. Le prix (boutique) : la pièce, puis le nombre.
	ligne_prix.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ligne_prix.add_theme_constant_override("separation", 3)
	ligne_prix.visible = false                                   #   (caché dans le sac et les coffres)
	col.add_child(ligne_prix)
	bulle_piece = IconePiece.new()                               #   La petite pièce dessinée...
	ligne_prix.add_child(bulle_piece)
	bulle_prix = _label(Color(1.0, 0.86, 0.4))                   #   ... et le prix, en doré (rouge si trop cher).
	ligne_prix.add_child(bulle_prix)
	bulle_effets = _label(Color(0.62, 0.92, 0.55))               # 3. Les effets, en vert (« Rend 10 PV »).
	col.add_child(bulle_effets)
	bulle_texte = _label(Color(0.92, 0.9, 0.85))                 # La description, qui revient à la ligne.
	bulle_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(bulle_texte)


func _construire_main() -> void:
	dessin_main = Control.new()                                  # La pile tenue...
	dessin_main.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dessin_main.visible = false
	add_child(dessin_main)
	icone_main = TextureRect.new()                               # ... son icône,
	icone_main.size = Vector2(32, 32)
	icone_main.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone_main.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dessin_main.add_child(icone_main)
	nombre_main = _label(Color.WHITE)                            # ... et son nombre.
	nombre_main.add_theme_color_override("font_outline_color", Color.BLACK)
	nombre_main.add_theme_constant_override("outline_size", 4)
	dessin_main.add_child(nombre_main)


func _construire_page() -> void:
	page = PanelContainer.new()                                  # Une page de parchemin.
	page.add_theme_stylebox_override("panel", _style(Color(0.93, 0.87, 0.72), Color(0.45, 0.3, 0.15), 3, 12))
	page.visible = false
	add_child(page)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	page.add_child(col)
	page_titre = _label(Color(0.5, 0.12, 0.08))                  # Le titre, à l'encre rouge sombre.
	page_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(page_titre)
	page_defile = ScrollContainer.new()                          # Le texte défile s'il est long.
	page_defile.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page_defile.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(page_defile)
	page_texte = _label(Color(0.2, 0.13, 0.07))                  # Le texte, à l'encre brune.
	page_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page_texte.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_defile.add_child(page_texte)
	page_pied = _label(Color(0.42, 0.32, 0.2))                   # En bas : comment fermer.
	page_pied.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page_pied.text = "↑ ↓ : défiler   ·   E, clic ou Échap : fermer le livre"
	col.add_child(page_pied)


# Règle les polices selon le réglage « taille du texte ».
func appliquer_taille() -> void:
	for l in [titre_haut, titre_sac, texte_pieces]:              # Les titres.
		l.add_theme_font_size_override("font_size", Reglages.police(11))
	message.add_theme_font_size_override("font_size", Reglages.police(8))   # L'aide.
	bulle_nom.add_theme_font_size_override("font_size", Reglages.police(10))   # La bulle.
	bulle_texte.add_theme_font_size_override("font_size", Reglages.police(9))
	bulle_pile.add_theme_font_size_override("font_size", Reglages.police(9))     # « 12/99 ».
	bulle_prix.add_theme_font_size_override("font_size", Reglages.police(10))    # Le prix.
	bulle_effets.add_theme_font_size_override("font_size", Reglages.police(9))   # Les effets.
	bulle_piece.regler_hauteur(Reglages.police(10))              # La pièce : la hauteur du texte du prix.
	nombre_main.add_theme_font_size_override("font_size", Reglages.police(8))
	page_titre.add_theme_font_size_override("font_size", Reglages.police(13))   # Le livre.
	page_texte.add_theme_font_size_override("font_size", Reglages.police(10))
	page_pied.add_theme_font_size_override("font_size", Reglages.police(8))
	var cote := float(Reglages.police(10))                       # La petite pièce suit la taille du texte.
	icone_pieces.custom_minimum_size = Vector2(cote, cote)
	for c in cases_haut + cases_sac + cases_equip:               # Le nombre dans chaque case.
		c.nombre.add_theme_font_size_override("font_size", Reglages.police(8))
	if panneau_heros:                                            # Le panneau du héros.
		titre_heros.add_theme_font_size_override("font_size", Reglages.police(11))
		texte_bonus.add_theme_font_size_override("font_size", Reglages.police(8))
		texte_bonus.custom_minimum_size.y = 3.0 * texte_bonus.get_line_height()   # 3 lignes gardées d'avance (« Force · Défense · Armure »).
	message.custom_minimum_size.y = 3.0 * message.get_line_height()   # L'aide et les messages : 3 lignes gardées d'avance.
	bulle_texte.custom_minimum_size.x = 150 + 40 * (Reglages.police(10) - 10) / 8.0   # Bulle plus large si le texte est grand.


# ------------------------------------------------------------------ AFFICHAGE

# L'inventaire d'une grille (HAUT = le coffre, BAS = le sac).
func inv(grille: String) -> Inventaire:
	if grille == HAUT:
		return rangement.inventaire() if rangement else null
	if grille == EQUIP:                                          # Les emplacements du héros (seulement s'ils sont affichés).
		return Equipement.cases if not cases_equip.is_empty() else null
	if grille == BARRE:                                          # La barre rapide (seulement si elle est affichée).
		return BarreRapide.cases if not cases_barre.is_empty() else null
	return Sac.contenu


# Les cases dessinées d'une grille.
func _cases(grille: String) -> Array:
	if grille == EQUIP:
		return cases_equip
	if grille == BARRE:
		return cases_barre
	return cases_haut if grille == HAUT else cases_sac


# Recopie le contenu des inventaires dans les cases dessinées.
func _maj() -> void:
	if not is_inside_tree():
		return
	if cases_sac.size() != Sac.contenu.taille():                 # Le sac a grandi : de nouvelles cases.
		_creer_cases()
		appliquer_taille()
	for g in [HAUT, BAS, EQUIP, BARRE]:                          # Chaque grille...
		var inventaire := inv(g)
		if inventaire == null:
			continue
		var liste := _cases(g)
		for i in liste.size():                                   # ... chaque case :
			var p = inventaire.pile_a(i)
			if g == BARRE and p != null:                         #   (un raccourci : le nombre est celui du sac)
				p = Inventaire.pile(str(p["id"]), maxi(1, Sac.compter(str(p["id"]))))
			liste[i].montrer(p, [g, i] == curseur)               # son objet, et le cadre doré si choisie.
	titre_haut.text = rangement.titre if rangement else ""      # Les titres.
	titre_sac.text = "Sac (besace)" if Sac.contenu.taille() <= Sac.TAILLE_BESACE else "Sac (%d cases)" % Sac.contenu.taille()
	if mode_cadeau():                                            # Mode « donner » : le titre dit à qui.
		titre_sac.text = "Donner à %s : choisis un objet" % pour_qui
	texte_pieces.text = str(Sac.pieces())                       # Les pièces.
	if texte_bonus:                                              # Ce que donne l'équipement porté.
		var morceaux: Array = []
		for nom in Equipement.BONUS_NOMS:
			if Equipement.bonus(nom) != 0:
				morceaux.append("%s %+d" % [Equipement.BONUS_NOMS[nom], Equipement.bonus(nom)])
		texte_bonus.text = " · ".join(morceaux) if not morceaux.is_empty() else "Aucun bonus"
	dessin_main.visible = main != null                           # La pile tenue.
	if main != null:
		icone_main.texture = CatalogueObjets.icone(main["id"])
		nombre_main.text = str(main["n"]) if int(main["n"]) > 1 else ""
		nombre_main.reset_size()
		nombre_main.position = Vector2(33, 33) - nombre_main.size
	_maj_bulle()


# Montre un petit message à la place de l'aide ("" = l'aide).
func _dire(texte: String) -> void:
	if texte == "":                                              # L'aide :
		if mode_cadeau():
			message.text = "E / clic : donner cet objet · Échap : annuler"
		elif rangement:
			message.text = "E / clic : prendre, poser · Maj+clic : tout ranger · Espace / clic droit : lire, utiliser · Échap : fermer"
		else:
			message.text = "E / clic : prendre, poser · Espace / clic droit : utiliser, équiper · 1 à 4 : barre rapide · ← : le héros · Tab : fermer" if avec_equipement() else "E / clic : prendre, poser · Espace / clic droit : lire, utiliser · I / Échap : fermer"
		message.add_theme_color_override("font_color", Color(0.78, 0.75, 0.68))
		_message_restant = 0.0
	else:                                                        # Un message, pour 3 secondes.
		message.text = texte
		message.add_theme_color_override("font_color", Color(1.0, 0.9, 0.6))
		_message_restant = 3.0


func _process(delta: float) -> void:
	_placer()                                                    # La fenêtre reste centrée (et tient dans l'écran).
	_maj_bulle()                                                 # La bulle suit la case choisie (même après un déplacement).
	if _message_restant > 0.0:                                   # Le petit message finit par laisser la place à l'aide.
		_message_restant -= delta
		if _message_restant <= 0.0:
			_dire("")
	if main != null:                                             # La pile tenue suit la souris (ou le curseur).
		var ou := get_viewport().get_mouse_position() - Vector2(16, 16) if _souris else _rect_case(curseur).position + Vector2(8, -10)
		dessin_main.position = ou


# Centre la fenêtre (et la page du livre) ; la réduit si l'écran est trop petit (zoom « proche »).
func _placer() -> void:
	var ecran := get_viewport().get_visible_rect().size          # La taille de l'écran du jeu.
	for l in [message, texte_bonus]:                             # Ces textes changent de longueur : leur place ne rétrécit jamais...
		if l != null and l.get_line_count() > 0:                 # ... (sinon toute la fenêtre saute et les cases changent de taille, rapport du 12/12).
			l.custom_minimum_size.y = maxf(l.custom_minimum_size.y, l.get_minimum_size().y)
	cadre.reset_size()                                           # La taille de son contenu.
	var taille := cadre.size
	var echelle := minf(1.0, minf((ecran.x - 8) / taille.x, (ecran.y - 8) / taille.y))   # Réduite seulement si besoin.
	cadre.scale = Vector2(echelle, echelle)
	cadre.position = ((ecran - taille * echelle) / 2.0).floor()  # Au centre.
	if get_node_or_null("BandeOnglets") != null:                 # Le grand menu (Tab) : sous sa bande d'onglets.
		GrandMenu.placer(self, cadre)
	if page.visible:                                             # Le livre : 70 % de la largeur, 85 % de la hauteur.
		page.size = Vector2(minf(ecran.x * 0.7, 460), ecran.y * 0.85)
		page.position = ((ecran - page.size) / 2.0).floor()
		page_texte.custom_minimum_size.x = page.size.x - 40


# Le rectangle d'une case à l'écran (avec la réduction éventuelle de la fenêtre).
func _rect_case(c: Array) -> Rect2:
	var liste := _cases(c[0])
	if c[1] < 0 or c[1] >= liste.size():
		return Rect2()
	var case_dessinee: Control = liste[c[1]]
	return case_dessinee.get_global_transform() * Rect2(Vector2.ZERO, case_dessinee.size)


# La case sous ce point de l'écran : [grille, numéro], ou ["", -1] s'il n'y en a pas.
func case_sous(point: Vector2) -> Array:
	for g in [HAUT, BAS, EQUIP, BARRE]:
		if inv(g) == null:
			continue
		for i in _cases(g).size():
			if _rect_case([g, i]).has_point(point):
				return [g, i]
	return ["", -1]


# La bulle d'info : nom + description de l'objet sous le curseur (quand on ne tient rien).
func _maj_bulle() -> void:
	var p = inv(curseur[0]).pile_a(curseur[1]) if inv(curseur[0]) else null
	bulle.visible = p != null and main == null and not lecture_ouverte and _message_restant <= 0.0   # (rapport du 08/12 : pendant un message, la bulle le cachait ; elle revient après)
	if not bulle.visible:
		return
	remplir_bulle(curseur[0], p)                                 # Le texte : nom, prix, effets, description.
	_placer_bulle()                                              # Puis la bulle va à côté de la case.


# Remplit la bulle pour cette pile, dans l'ordre : NOM (« 12/99 »), PRIX, EFFETS, DESCRIPTION (et l'aide).
func remplir_bulle(g: String, p: Dictionary) -> void:
	var id: String = p["id"]                                     # L'objet.
	bulle_nom.text = CatalogueObjets.nom(id)                     # 1. Le nom...
	bulle_pile.text = "%d/%d" % [int(p["n"]), CatalogueObjets.max_pile(id)]   #    ... et « 12/99 ».
	remplir_prix(g, id)                                          # 2. Le prix (seulement en boutique).
	bulle_effets.text = CatalogueObjets.effets(id)               # 3. Les effets (« Rend 10 PV »)...
	bulle_effets.visible = bulle_effets.text != ""               #    ... cachés s'il n'y en a pas.
	var texte := CatalogueObjets.description(id)                 # 4. La description.
	if not a_des_prix():                                         # (Dans le sac : l'aide pour lire ou utiliser.)
		if CatalogueObjets.est_livre(id):                        #   Un livre : on rappelle qu'on peut le lire.
			texte += "
(Clic droit ou Espace : lire)"
		elif g == EQUIP:                                         #   Un objet porté : on peut le retirer.
			texte += "\n(Clic droit ou Espace : retirer)"
		elif avec_equipement() and Equipement.emplacement_de(id) != "":   #   Un équipement dans le sac : on peut le porter.
			texte += "\n(Clic droit ou Espace : équiper)"
		elif int(CatalogueObjets.fiche(id).get("taille_sac", 0)) > 0:   #   Un sac : on peut l'utiliser.
			texte += "
(Clic droit ou Espace : prendre ce sac)"
		elif CatalogueObjets.soin(id) > 0:                       #   Nourriture, potion : on peut l'utiliser.
			texte += "
(Clic droit ou Espace : utiliser)"
	bulle_texte.text = texte


# La ligne du prix : rien dans le sac et les coffres (la boutique la remplit, voir fenetre_boutique.gd).
func remplir_prix(_g: String, _id: String) -> void:
	ligne_prix.visible = false                                   # Pas de prix ici.


# Vrai si cette fenêtre montre des prix (la boutique le dit).
func a_des_prix() -> bool:
	return false                                                 # Le sac et les coffres : non.


# Place la bulle à droite de la case choisie (ou à gauche s'il n'y a pas la place).
func _placer_bulle() -> void:
	bulle.reset_size()                                           # La bulle prend la taille de son texte.
	var r := _rect_case(curseur)                                 # À droite de la case...
	var ecran := get_viewport().get_visible_rect().size
	var ou := Vector2(r.end.x + 4, r.position.y)
	if ou.x + bulle.size.x > ecran.x - 2:                        # ... ou à gauche s'il n'y a pas la place.
		ou.x = r.position.x - bulle.size.x - 4
	ou.y = clampf(ou.y, 2, ecran.y - bulle.size.y - 2)
	bulle.position = ou.floor()


# ------------------------------------------------------------------ ACTIONS (souris, clavier, tests)

# Clic (ou E) sur une case : prendre, poser, compléter ou échanger TOUTE la pile.
func cliquer(g: String, i: int) -> void:
	var inventaire := inv(g)
	if inventaire == null or i < 0 or i >= inventaire.taille():
		return
	var la = inventaire.pile_a(i)                                # Ce qu'il y a dans la case.
	if mode_cadeau():                                            # MODE « DONNER » : on choisit, on ne déplace rien.
		if la == null:
			return
		if str(la["id"]) in exclus:                              # (un objet qu'on ne donne pas)
			_dire("%s ne se donne pas." % CatalogueObjets.nom(str(la["id"])))
			return
		var rappel := sur_cadeau                                 # On retient à qui répondre...
		sur_cadeau = Callable()                                  # ... (plus de mode : fermer() ne dira pas « annulé »),
		fermer()                                                 # ... la fenêtre se ferme...
		rappel.call(str(la["id"]))                               # ... et l'objet est donné.
		return
	if g == BARRE:                                               # LA BARRE RAPIDE : des raccourcis, l'objet reste dans le sac.
		if main != null:                                         #   On y pose ce qu'on tient : il devient le raccourci...
			BarreRapide.assigner(i, str(main["id"]))
			_dire("%s : touche %d." % [CatalogueObjets.nom(str(main["id"])), i + 1])
			_rendre_main()                                       #   ... et la pile retourne à sa place.
		else:                                                    #   Main vide : le raccourci est retiré.
			BarreRapide.vider(i)
		_maj()
		return
	if g == EQUIP and main != null and not Equipement.accepte(i, str(main["id"])):   # Un emplacement n'accepte que son genre d'objet.
		var place := Equipement.emplacement_de(str(main["id"]))
		_dire("%s ne se porte pas ici." % CatalogueObjets.nom(str(main["id"])) + (" Place : %s." % Equipement.NOMS[place] if place != "" else ""))
		return
	if main == null:                                             # 1. La main est vide :
		if la != null:                                           #   on prend la pile.
			main = la
			origine_main = [g, i]
			inventaire.vider(i)
	elif g == BAS and main["id"] == Sac.PIECES:                  # 2. Des pièces posées dans le sac : elles vont au compteur.
		Sac.ajouter(Sac.PIECES, int(main["n"]))
		main = null
	elif la == null:                                             # 3. Case vide : on pose toute la pile.
		inventaire.mettre(i, main)
		main = null
	elif la["id"] == main["id"]:                                 # 4. Le même objet : on complète la pile (jusqu'au maximum).
		var place := CatalogueObjets.max_pile(la["id"]) - int(la["n"])
		var mis := mini(place, int(main["n"]))
		la["n"] = int(la["n"]) + mis
		main["n"] = int(main["n"]) - mis
		inventaire.mettre(i, la)
		if int(main["n"]) <= 0:
			main = null
	else:                                                        # 5. Un autre objet : on échange.
		inventaire.mettre(i, main)
		main = la
		origine_main = [g, i]
	_maj()


# Maj+clic : la pile part d'un coup dans l'AUTRE grille (coffre → sac, ou sac → coffre).
func transfert_rapide(g: String, i: int) -> void:
	if rangement == null or inv(g) == null:                      # Pas d'autre grille (le sac seul) : rien.
		return
	var la = inv(g).pile_a(i)
	if la == null:
		return
	var reste: int
	if g == HAUT:                                                # Du coffre vers le sac (les pièces : au compteur).
		reste = Sac.ajouter(la["id"], int(la["n"]))
	else:                                                        # Du sac vers le coffre.
		reste = inv(HAUT).ajouter(la["id"], int(la["n"]))
	la["n"] = reste                                              # Ce qui n'a pas trouvé de place reste là.
	inv(g).mettre(i, la)
	if reste > 0:
		_dire("Plus de place !")
	_maj()


# Bouton de la souris appuyé sur une case : on prend (ou on pose) ; si on garde appuyé, c'est un glisser-déposer.
func appuyer(g: String, i: int) -> void:
	if g == "":
		return
	var avait_main := main != null
	cliquer(g, i)                                                # Comme un clic.
	glisse = not avait_main and main != null                     # On vient de prendre : on glisse peut-être.
	case_appui = [g, i]


# Bouton relâché : si on a glissé jusqu'à une AUTRE case, on y pose la pile.
func relacher(g: String, i: int) -> void:
	if glisse and main != null and g != "" and [g, i] != case_appui:
		cliquer(g, i)                                            # Déposée.
	glisse = false


# Clic droit (ou Espace) : lire un livre, utiliser une potion ou de la nourriture.
func utiliser(g: String, i: int) -> void:
	var inventaire := inv(g)
	var p = inventaire.pile_a(i) if inventaire else null
	if p == null or mode_cadeau():                               # (En mode « donner », on n'utilise rien.)
		return
	var id: String = p["id"]
	if g == EQUIP:                                               # Un objet porté : il retourne dans le sac.
		if not Equipement.retirer(Equipement.EMPLACEMENTS[i]):
			_dire("Plus de place dans le sac !")
		return
	if g == BARRE:                                               # Un raccourci : on le retire.
		BarreRapide.vider(i)
		_maj()
		return
	if CatalogueObjets.est_livre(id):                            # Un livre : on l'ouvre.
		ouvrir_lecture(id)
		return
	if g == BAS:                                                 # Un objet du sac : équiper, agrandir le sac, manger... (sac.gd)
		_dire(Sac.utiliser(id))
		return
	var soin := CatalogueObjets.soin(id)
	if soin > 0:                                                 # Une potion, de la nourriture :
		if EtatHeros.pv >= EtatHeros.pv_max():                   #   déjà en pleine forme : on la garde.
			_dire("Tu es déjà en pleine forme. Garde-la pour plus tard.")
			return
		EtatHeros.pv = mini(EtatHeros.pv_max(), EtatHeros.pv + soin)   #   des PV en plus,
		p["n"] = int(p["n"]) - 1                                 #   un objet en moins.
		inventaire.mettre(i, p)
		_dire("%s : +%d PV." % [CatalogueObjets.nom(id), soin])
		return
	_dire("Tu ne peux rien faire de cet objet pour l'instant.")


# Ouvre un livre : une page de parchemin avec son texte.
func ouvrir_lecture(id: String) -> void:
	lecture_ouverte = true
	page_titre.text = CatalogueObjets.nom(id)
	page_texte.text = CatalogueObjets.texte_livre(id)
	page.visible = true
	page_defile.scroll_vertical = 0                              # Au début du texte.
	bulle.visible = false
	_placer()


# Ferme le livre (on revient à la grille).
func fermer_lecture() -> void:
	lecture_ouverte = false
	page.visible = false
	_maj_bulle()


# Ferme la fenêtre : la pile tenue retourne à sa place, le couvercle se baisse, le jeu reprend.
func fermer() -> void:
	if not is_inside_tree():
		return
	_rendre_main()
	if rangement and is_instance_valid(rangement):
		rangement.animer_ouverture(false)
	elif rangement == null and not GrandMenu.changement:         # Le sac seul : on l'entend se refermer (pas en changeant d'onglet).
		Sons.jouer_effet("sac_fermer")
	get_tree().paused = _pause_avant                             # Le jeu reprend.
	ferme.emit()
	if mode_cadeau():                                            # Fermée sans rien choisir : « annulé ».
		var rappel := sur_cadeau
		sur_cadeau = Callable()
		rappel.call_deferred("")
	get_parent().remove_child(self)                              # Elle quitte l'écran tout de suite...
	queue_free()                                                 # ... et disparaît.


# La pile tenue retourne à sa case d'origine (ou dans le sac, ou dans le coffre) : rien ne se perd.
func _rendre_main() -> void:
	if main == null:
		return
	var origine := inv(origine_main[0])
	if origine and origine.est_vide(origine_main[1]):           # Sa case est libre : elle y retourne.
		origine.mettre(origine_main[1], main)
	else:
		var reste := Sac.ajouter(main["id"], int(main["n"]))     # Sinon dans le sac...
		if reste > 0 and rangement:
			reste = inv(HAUT).ajouter(main["id"], reste)         # ... ou dans le coffre.
	main = null


# Déplace le curseur du clavier (on passe du coffre au sac en descendant).
func deplacer_curseur(direction: Vector2i) -> void:
	Sons.jouer_effet("menu_deplacer")                            # Petit « tic » du curseur.
	if curseur[0] == EQUIP or (direction == Vector2i.LEFT and curseur[0] == BAS and curseur[1] % COLONNES == 0 and inv(EQUIP) != null):
		_curseur_emplacements(direction)                         # Le panneau du héros a ses propres règles.
		_maj()
		return
	var g: String = curseur[0]
	var x: int = curseur[1] % COLONNES
	var y: int = curseur[1] / COLONNES
	x = clampi(x + direction.x, 0, COLONNES - 1)
	y += direction.y
	if y < 0:                                                    # Au-dessus de la grille :
		if g == BAS and a_une_grille_haut():                     #   du sac, on monte dans le coffre (ou le stock d'une boutique).
			g = HAUT
			y = _rangees(HAUT) - 1
		else:
			y = 0
	elif y >= _rangees(g):                                       # Sous la grille :
		if g == HAUT:                                            #   du coffre, on descend dans le sac.
			g = BAS
			y = 0
		else:
			y = _rangees(g) - 1
	curseur = [g, mini(y * COLONNES + x, inv(g).taille() - 1)]
	_maj()


# Le curseur dans les emplacements : 2 colonnes de 4 (gauche 0-3, droite 4-7) ; du sac, ← y entre ; de la colonne droite, → retourne au sac.
func _curseur_emplacements(direction: Vector2i) -> void:
	if curseur[0] == BAS:                                        # Du sac (colonne de gauche) vers la colonne droite des emplacements.
		curseur = [EQUIP, 4 + mini(3, curseur[1] / COLONNES)]
		return
	var col: int = curseur[1] / 4                                # 0 = gauche, 1 = droite.
	var rang: int = curseur[1] % 4
	if direction.y != 0:                                         # ↑ ↓ : dans la colonne.
		rang = clampi(rang + direction.y, 0, 3)
	elif direction.x > 0 and col == 1:                           # → depuis la droite : retour au sac, même rangée.
		curseur = [BAS, mini(rang, _rangees(BAS) - 1) * COLONNES]
		return
	else:                                                        # ← → : changer de colonne.
		col = clampi(col + direction.x, 0, 1)
	curseur = [EQUIP, col * 4 + rang]


# Vrai s'il y a une grille en haut (un coffre ; la boutique, fenetre_boutique.gd, répond aussi vrai).
func a_une_grille_haut() -> bool:
	return rangement != null


# Le nombre de rangées d'une grille.
func _rangees(g: String) -> int:
	return ceili(inv(g).taille() / float(COLONNES))


# ------------------------------------------------------------------ ENTRÉES (souris, clavier, manette)

func _input(event: InputEvent) -> void:
	if not is_inside_tree():
		return
	if event is InputEventMouseMotion:                           # La souris bouge :
		_souris = true
		var sous := case_sous(event.position)
		if sous[0] != "" and sous != curseur:                    #   la case survolée devient la case choisie.
			curseur = sous
			_maj()
		return
	if lecture_ouverte:                                          # UN LIVRE EST OUVERT :
		if event.is_action_pressed("haut"):                      #   défiler...
			page_defile.scroll_vertical -= 24
		elif event.is_action_pressed("bas"):
			page_defile.scroll_vertical += 24
		elif event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			return                                               #   (la molette fait défiler le texte toute seule)
		elif event.is_action_pressed("interagir") or event.is_action_pressed("annuler") or event.is_action_pressed("menu") \
				or event.is_action_pressed("utiliser") or (event is InputEventMouseButton and event.pressed):
			fermer_lecture()                                     #   ... ou le refermer.
		else:
			return
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton:                           # LA SOURIS :
		if GrandMenu.sur_la_bande(self, event.position):         #   Sur un onglet du haut : on laisse le bouton recevoir le clic (#11),
			return                                               #   sinon cette fenêtre l'avalait et on ne pouvait pas changer d'onglet.
		var sous := case_sous(event.position)
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				if event.shift_pressed:                          #   Maj+clic : ranger d'un coup.
					transfert_rapide(sous[0], sous[1])
				else:                                            #   Clic : prendre / poser (et peut-être glisser).
					appuyer(sous[0], sous[1])
			else:
				relacher(sous[0], sous[1])                       #   Relâché : déposer si on a glissé.
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed and sous[0] != "":
			utiliser(sous[0], sous[1])                           #   Clic droit : lire / utiliser.
		get_viewport().set_input_as_handled()
		return
	if not (event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion or event is InputEventAction):
		return
	if avec_equipement() and GrandMenu.touche(self, event, GrandMenu.SAC):   # Tab : fermer ; C, J : les autres onglets.
		return
	if event.is_action_pressed("annuler") or event.is_action_pressed("menu") or event.is_action_pressed("sac") or event.is_action_pressed("grand_menu"):
		get_viewport().set_input_as_handled()                    # (la touche ne sert qu'à fermer : le héros ne la reçoit pas)
		fermer()                                                 # Fermer.
		return
	if event.is_action_pressed("interagir"):                   # E : prendre / poser (Maj ou X tenu : ranger d'un coup).
		_souris = false
		var vite: bool = Input.is_action_pressed("courir") or (event is InputEventKey and event.shift_pressed)
		if vite:
			transfert_rapide(curseur[0], curseur[1])
		else:
			cliquer(curseur[0], curseur[1])
	elif event.is_action_pressed("utiliser"):                    # Espace : lire / utiliser.
		utiliser(curseur[0], curseur[1])
	elif _touche_barre(event) >= 0 and not cases_barre.is_empty():   # 1 à 4 sur un objet du sac : son raccourci.
		var p = Sac.contenu.pile_a(curseur[1]) if curseur[0] == BAS else null
		if p != null:
			var k := _touche_barre(event)
			BarreRapide.assigner(k, str(p["id"]))
			_dire("%s : touche %d." % [CatalogueObjets.nom(str(p["id"])), k + 1])
			_maj()
	elif event.is_action_pressed("haut", true):                  # Les flèches : le curseur.
		_souris = false
		deplacer_curseur(Vector2i.UP)
	elif event.is_action_pressed("bas", true):
		_souris = false
		deplacer_curseur(Vector2i.DOWN)
	elif event.is_action_pressed("gauche", true):
		_souris = false
		deplacer_curseur(Vector2i.LEFT)
	elif event.is_action_pressed("droite", true):
		_souris = false
		deplacer_curseur(Vector2i.RIGHT)
	else:
		return
	if is_inside_tree():
		get_viewport().set_input_as_handled()


# La case de la barre rapide dont la touche (1 à 4) est appuyée, ou -1.
func _touche_barre(event: InputEvent) -> int:
	for k in BarreRapide.TAILLE:
		if event.is_action_pressed(BarreRapide.ACTIONS[k]):
			return k
	return -1


# Si la fenêtre disparaît autrement (fin d'un test...), le jeu ne reste pas en pause.
func _exit_tree() -> void:
	if is_inside_tree() and get_tree().paused and not _pause_avant:
		get_tree().paused = false


# ------------------------------------------------------------------ UNE CASE DESSINÉE

# Une case de la grille : un carré sombre, l'icône de l'objet, son nombre en bas à droite, un cadre doré si choisie.
class CaseDessinee:
	extends Control

	var icone: TextureRect        # L'icône de l'objet.
	var nombre: Label             # Le nombre (si plus d'un).
	var choisie := false          # Vrai = le cadre doré (curseur ou survol).
	var nom_vide := ""            # (emplacement du héros) son nom, écrit en pâle quand il est vide : « Tête ».
	var vide := true              # Vrai si la case est vide.

	func _init() -> void:
		custom_minimum_size = Vector2(FenetreInventaire.TAILLE_CASE, FenetreInventaire.TAILLE_CASE)
		mouse_filter = Control.MOUSE_FILTER_IGNORE               # (la fenêtre trouve elle-même la case sous la souris)
		icone = TextureRect.new()                                # L'icône, 32 x 32 au milieu.
		icone.position = Vector2(1, 1)
		icone.size = Vector2(32, 32)
		icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(icone)
		nombre = Label.new()                                     # Le nombre, en bas à droite.
		nombre.add_theme_color_override("font_color", Color.WHITE)
		nombre.add_theme_color_override("font_outline_color", Color.BLACK)
		nombre.add_theme_constant_override("outline_size", 4)
		nombre.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(nombre)

	# Montre une pile (ou rien), et le cadre doré si la case est choisie.
	func montrer(p: Variant, est_choisie: bool) -> void:
		choisie = est_choisie
		icone.texture = CatalogueObjets.icone(p["id"]) if p != null else null
		vide = p == null
		nombre.text = str(p["n"]) if p != null and int(p["n"]) > 1 else ""
		nombre.reset_size()
		nombre.position = custom_minimum_size - nombre.size + Vector2(0, 3)   # Collé en bas à droite.
		queue_redraw()

	# Le fond de la case et son cadre.
	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, Color(0.16, 0.13, 0.11, 0.95))                              # Fond brun sombre.
		draw_rect(r, Color(0.36, 0.3, 0.24), false, 1.0)                         # Bord discret.
		if vide and nom_vide != "":                                              # Un emplacement vide : son nom, en pâle, au milieu.
			var police := get_theme_default_font()
			var t := Reglages.police(6)
			var lignes: PackedStringArray = [nom_vide]
			if police.get_string_size(nom_vide, HORIZONTAL_ALIGNMENT_LEFT, -1, t).x > size.x - 2:
				lignes = nom_vide.split(" ")                                     # Trop long (« Main gauche ») : un mot par ligne.
			for k in lignes.size():                                              # Chaque ligne, centrée.
				var largeur := police.get_string_size(lignes[k], HORIZONTAL_ALIGNMENT_LEFT, -1, t).x
				var y := size.y / 2.0 + t / 3.0 + (k - (lignes.size() - 1) / 2.0) * t
				draw_string(police, Vector2((size.x - largeur) / 2.0, y), lignes[k], HORIZONTAL_ALIGNMENT_LEFT, -1, t, Color(0.6, 0.55, 0.48, 0.7))
		if choisie:                                                              # Choisie : cadre doré épais.
			draw_rect(r.grow(-1), Color(0.98, 0.82, 0.4), false, 2.0)
