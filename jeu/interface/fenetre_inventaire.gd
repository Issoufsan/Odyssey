# fenetre_inventaire.gd : l'onglet HÉROS du grand menu (l'équipe, l'équipement et le sac) et la fenêtre des COFFRES / BIBLIOTHÈQUES.
#
# L'ONGLET HÉROS (choix d'Issouf, 16/12 : maquette B, avec les grandes cases de la A, 5 par ligne) :
#   ┌────────┬────────────────────┬──────────────────┐
#   │ Équipe │ [ ]            [ ] │ Sac        🪙 12 │   <- le sac, commun à toute l'équipe (il défile s'il est grand)
#   │ Héros ★│ [ ]  le héros  [ ] │ [][][][][]       │
#   │ Lysa   │ [ ]            [ ] │ [][][][][]       │
#   │ libre  │ [ ]            [ ] │ ┌ la fiche ────┐ │   <- la fiche de l'objet choisi : toujours à la même place
#   │        │ Force Défense Espr.│ └──────────────┘ │
#   └────────┴────────────────────┴──────────────────┘
# UN COFFRE (ou « donner à », ou une boutique) : le coffre EN HAUT, le sac DESSOUS, la fiche à droite (#54). Rien n'est jamais caché.
# Les touches (et les petits messages) sont en bas de la fiche, comme sur la maquette.
#
# SOURIS : clic = prendre / poser TOUTE la pile (elle suit la souris) ; on peut aussi la GLISSER-DÉPOSER ;
#          Maj+clic = la ranger d'un coup dans l'autre grille ; clic droit = lire un livre / utiliser ; molette = défiler.
# CLAVIER / MANETTE : flèches = le curseur (cadre doré) ; E (A) = prendre / poser ; Maj+E (X+A) = ranger d'un coup ;
#          Espace (Y) = lire / utiliser / équiper ; 1 à 4 = accès rapide ; T = trier ; X = jeter (deux fois) ; F = choisir le chef ; Échap, Retour ou I (B) = fermer.
# La fiche, dans cet ordre : NOM (et « 12/99 »), PRIX (en boutique), DESCRIPTION, EFFETS, COMPARAISON. Le jeu est EN PAUSE pendant que la fenêtre est ouverte.

class_name FenetreInventaire  # Utilisable partout sous le nom « FenetreInventaire ».
extends CanvasLayer           # Une couche d'interface, au-dessus du jeu.

signal ferme  # Envoyé quand la fenêtre se ferme.

const LIGNES_AIDE := 2                 # Les lignes gardées en bas de la fiche pour les touches et les messages.
const COLONNES := 5                    # 5 cases par rangée (choix du 16/12).
const TAILLE_CASE := 38                # Une case : 38 x 38 pixels (l'icône fait 32).
const RANGEES_VUES := 3                # 3 rangées du sac visibles au plus, le reste défile.
const RANGEES_VUES_COFFRE := 6         # Coffre et sac ensemble : 6 rangées visibles au plus.
const HAUTEUR_HEROS := 302             # La hauteur des trois colonnes de l'onglet Héros (tout l'écran, sans la bande).
const LARGEUR_FICHE := 206             # La largeur de la fiche de l'objet : celle des 5 cases (onglet Héros).
const LARGEUR_EMPLACEMENT := 48        # La largeur d'un emplacement (Tête, Arme...) : plus large que les cases du sac.
const LARGEUR_PLACE := 186             # La place du personnage, entre ses emplacements.
const ECART := 4                       # L'espace entre deux cases.
const OR := StyleMenu.OR     # La couleur dorée des titres.
const NOIR := StyleMenu.NOIR          # Les couleurs de la maquette (16/12) : le fond du menu,
const CASE := StyleMenu.CASE          #   le fond des cases, des cartes et des plaques (violet sombre),
const BORD := StyleMenu.BORD          #   leur bord,
const CASE_VIVE := StyleMenu.CASE_VIVE     #   le fond de la personne montrée,
const PALE := StyleMenu.PALE          #   et le texte pâle (emplacements vides, place libre).
const BORD_INVITE := Color("5fe0c8")   # Le bord turquoise d'un compagnon invité.
const HAUT := "haut"                   # La grille du haut (coffre, bibliothèque).
const BAS := "sac"                     # La grille du bas (le sac).
const EQUIP := "equip"                 # Les 8 emplacements de la personne choisie (onglet Héros) : 0-3 à gauche, 4-7 à droite.
const EQUIPE := "equipe"               # Les personnes de l'équipe, dans la colonne de gauche.
const POINTS := "points"               # Les 3 plaques : Force, Défense, Esprit.
const CENTRE_CORPS := 13               # Du milieu du corps dessiné au point d'ancrage du personnage, en pixels.
const ECHELLE_HEROS := 3               # La personne dessinée entre ses emplacements : 3 fois sa taille.
const VERT := StyleMenu.VERT  # Ce qui monte, les effets.
const ROUGE := StyleMenu.ROUGE  # Ce qui baisse.
const PLAQUES := [                     # Les points de force : [nom du bonus, nom affiché, icône, explication, stat du Système].
	["force", "Force", "res://assets/graphismes/lpc/objets/icones/rpg/W_Sword001.png", "Rend les coups physiques plus forts : +1 dégât par point.", "force"],
	["defense", "Défense", "res://assets/graphismes/menu/bouclier_etoile.png", "Réduit les coups physiques : griffes, épées, flèches. Elle ne protège pas des attaques d'élément.", "endurance"],
	["esprit", "Esprit", "res://assets/graphismes/lpc/objets/icones/rpg/S_Buff03.png", "Rend les attaques d'élément plus fortes : +1 dégât par point.", "esprit"],
]

var rangement: Rangement               # Le coffre / la bibliothèque ouvert (null = seulement le sac).
var main = null                        # La pile « tenue » (qui suit la souris), ou null.
var origine_main := ["", -1]           # D'où vient la pile tenue (pour la rendre si on ferme).
var curseur := [BAS, 0]                # La case choisie au clavier (ou survolée par la souris).
var glisse := false                    # Vrai pendant un glisser-déposer (bouton de la souris appuyé).
var case_appui := ["", -1]             # La case où le bouton a été appuyé.
var lecture_ouverte := false           # Vrai pendant qu'on lit un livre.
var _souris := false                   # Vrai si la souris a bougé en dernier (sinon : clavier).
var _pause_avant := false              # Le jeu était-il déjà en pause avant l'ouverture ?
var _a_jeter := ["", -1, ""]           # La pile qu'on a demandé de jeter (grille, case, objet) : il faut appuyer une 2e fois.
var _message_restant := 0.0            # Secondes avant que le petit message redevienne l'aide.

var fond: ColorRect                    # Le voile sombre derrière la fenêtre.
var cadre: PanelContainer              # La fenêtre.
var titre_haut: Label                  # « Coffre d'Aldren ».
var grille_haut: GridContainer         # Les cases du coffre.
var titre_sac: Label                   # « Sac ».
var texte_pieces: Label                # Le nombre de pièces.
var icone_pieces: TextureRect          # La petite pièce.
var grille_sac: GridContainer          # Les cases du sac.
var message: Label                     # En bas de la fiche : les touches, ou un petit message (« Tu es déjà en pleine forme »).
var bulle: PanelContainer              # La fiche de l'objet choisi (toujours à la même place, 16/12 : elle ne cache plus rien).
var defile_fiche: ScrollContainer      # La fiche défile (molette) si son texte est trop long : elle ne change jamais de taille.
var bulle_contenu: VBoxContainer       # Tout ce qu'elle dit (caché quand la case est vide).
var ligne_nom_bulle: HBoxContainer     # La ligne du nom et de l'icône de l'objet (cachée pour les éléments).
var bulle_elements: VBoxContainer      # Le détail des éléments (affiché quand le curseur est sur la 4e plaque).
var _elements_affiches: Array = []     # Derniers éléments affichés dans la fiche (évite de reconstruire chaque image).
var bulle_icone: TextureRect           # L'image de l'objet.
var bulle_compare: Label               # « Défense 6 → 10 (+4) ».
var titre_compare: Label               # « Si tu l'équipes ».
var bulle_nom: Label                   # Son nom.
var bulle_pile: Label                  # Combien dans la case, sur le maximum (« 12/99 »), à droite du nom.
var bulle_qualite: Label               # La qualité de l'équipement (« Commune », « Rare »...), dans sa couleur.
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
var cases_points: Array = []           # Les plaques : Force, Défense, Esprit, et Élément (si montré).
var plaque_element: PlaqueElement      # La 4e plaque « Élément » (cachée pour le héros ou sans élément).
var elements_test: Array = []          # Liste d'éléments forcée par les tests (vide en jeu normal).
var cartes_equipe: Array = []          # Les cartes des personnes de l'équipe.
var personne := ""                     # La personne montrée : "" = le héros, sinon le nom du compagnon.
var ecarts := {}                       # Ce que l'objet choisi changerait : {"defense": 4} (vide = rien à comparer).
var valeurs := {}                      # Ses points : {"force": 7, "defense": 5, "esprit": 5}.
var bouton_trier: Label                # « T : trier » (seulement si le sac est plus grand que la besace du début).
var defile_haut: ScrollContainer       # Le coffre, qui défile s'il est grand.
var defile_sac: ScrollContainer        # Le sac, qui défile s'il est grand.
var colonne_equipe: VBoxContainer      # La colonne de gauche : l'équipe.
var panneau_heros: VBoxContainer       # La personne et ses emplacements (seulement dans l'onglet Héros).
var place_heros: Panel                 # Le fond sombre derrière elle.
var ligne_points: HBoxContainer        # Les 3 plaques, sous elle.
var colonne_gauche: VBoxContainer      # Tête, Corps, Jambes, Pieds.
var colonne_droite: VBoxContainer      # Arme, Main gauche, Bague, Collier.
var apercu: Apparence                  # Le héros dessiné (le même dessin qu'en jeu).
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
	fond = ColorRect.new()                                       # Le voile sombre (il arrête aussi les clics).
	fond.color = Color(0, 0, 0, 0.45)
	fond.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fond)
	cadre = PanelContainer.new()                                 # La fenêtre : fond sombre, bord doré (comme les dialogues).
	cadre.add_theme_stylebox_override("panel", _style(Color(NOIR, 0.97), OR.darkened(0.1), 2, 9))
	cadre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cadre)
	var rangee := HBoxContainer.new()                            # Les colonnes, côte à côte.
	rangee.add_theme_constant_override("separation", 10)
	rangee.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cadre.add_child(rangee)
	if avec_equipement():                                        # Onglet Héros : l'équipe, puis la personne et ses 8 emplacements.
		_construire_equipe()
		rangee.add_child(colonne_equipe)
		_construire_panneau_heros()
		rangee.add_child(panneau_heros)
	var colonne := _colonne()                                    # Le coffre en haut, le sac dessous.
	rangee.add_child(colonne)
	var colonne_haut := VBoxContainer.new()                      # Le coffre (ou le stock d'une boutique).
	colonne_haut.add_theme_constant_override("separation", 5)
	colonne_haut.mouse_filter = Control.MOUSE_FILTER_IGNORE
	colonne.add_child(colonne_haut)
	titre_haut = _label(OR)                                      # Son titre...
	colonne_haut.add_child(titre_haut)
	grille_haut = _grille()                                      # ... et ses cases.
	defile_haut = _defilement(grille_haut)
	colonne_haut.add_child(defile_haut)
	var ligne := HBoxContainer.new()                             # « Sac » ... « T : trier » et les pièces à droite.
	ligne.mouse_filter = Control.MOUSE_FILTER_IGNORE
	colonne.add_child(ligne)
	titre_sac = _label(OR)
	titre_sac.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ligne.add_child(titre_sac)
	bouton_trier = _label(StyleMenu.TEXTE_PALE)               # (un clic dessus trie aussi)
	bouton_trier.text = "T : trier"
	ligne.add_child(bouton_trier)
	icone_pieces = TextureRect.new()                             # La petite pièce.
	icone_pieces.texture = CatalogueObjets.icone(Sac.PIECES)
	icone_pieces.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone_pieces.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone_pieces.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ligne.add_child(icone_pieces)
	texte_pieces = _label(Color(1.0, 0.9, 0.55))                 # Le nombre de pièces.
	ligne.add_child(texte_pieces)
	grille_sac = _grille()                                       # Les cases du sac.
	defile_sac = _defilement(grille_sac)
	colonne.add_child(defile_sac)
	_construire_bulle()                                          # La fiche de l'objet choisi :
	if avec_equipement():                                        #   sous le sac (onglet Héros),
		colonne.add_child(bulle)
	else:                                                        #   ou à droite (coffre, boutique, cadeau).
		rangee.add_child(bulle)
	_construire_main()                                           # La pile tenue.
	_construire_page()                                           # Le livre ouvert.
	_creer_cases()                                               # Les cases des deux grilles.
	curseur = [HAUT, 0] if a_une_grille_haut() else [BAS, 0]     # Le curseur commence en haut à gauche.
	if rangement:                                                # Un coffre : son couvercle se lève,
		rangement.animer_ouverture(true)
		rangement.inventaire().change.connect(_maj)              #   et la fenêtre suit son contenu.
	Sac.contenu.change.connect(_maj)                             # La fenêtre suit le contenu du sac.
	if avec_equipement():
		for qui in _personnes():                                 # ... et ce que porte chacun.
			Equipement.cases_de(qui).change.connect(_maj)
	appliquer_taille()                                           # Les polices du réglage « taille du texte ».
	Reglages.taille_texte_changee.connect(appliquer_taille)
	_dire("")                                                    # L'aide.
	_maj()                                                       # Le contenu.
	if avec_equipement():                                        # L'onglet « Héros » du grand menu : bande présente dès la 1re image.
		GrandMenu.ajouter_bande(self, GrandMenu.HEROS)
	_placer()                                                    # Placement initial sans saut à l'ouverture.


# Vrai si la fenêtre montre le héros et ses emplacements : le sac seul du grand menu (pas un coffre, pas « donner », pas une boutique).
func avec_equipement() -> bool:
	return rangement == null and not mode_cadeau() and not a_des_prix()


# Les personnes de l'équipe : "" (le héros), puis les compagnons présents sur la carte.
func _personnes() -> Array:
	return [""] + _compagnons().map(func(c): return c.nom_compagnon)


# Les compagnons présents sur la carte.
func _compagnons() -> Array:
	var monde := get_tree().get_first_node_in_group("monde")
	return Equipe.compagnons(monde.get("zone") if monde else null)


# Le compagnon qui porte ce nom, ou null.
func _compagnon(nom: String) -> Compagnon:
	for c in _compagnons():
		if c.nom_compagnon == nom:
			return c
	return null


# La colonne de gauche : une carte par personne, les places libres, et le rappel du chef.
func _construire_equipe() -> void:
	colonne_equipe = _colonne()
	var titre := _label(OR)
	titre.text = "Équipe"
	titre.add_theme_font_size_override("font_size", Reglages.police(8))
	colonne_equipe.add_child(titre)
	var presents := _personnes()                                 # Le héros, puis les compagnons présents.
	var complete := presents.size() >= Equipe.TAILLE             # À trois : cartes et rappel plus serrés, sinon tout le menu rapetisse.
	for qui in presents:                                         # Le héros, puis ses compagnons présents.
		var carte := CarteMembre.new(qui)
		carte.serree = complete
		colonne_equipe.add_child(carte)
		carte.dessiner_personne(self)
		cartes_equipe.append(carte)
	for i in range(cartes_equipe.size(), Equipe.TAILLE):         # Les places encore libres.
		colonne_equipe.add_child(CarteMembre.new("", true))
	var aide := _label(PALE)
	aide.text = "★ : chef (F)\nTab : fermer" if complete else "★ : le chef\nF : choisir le chef\nTab : fermer"
	if complete:
		aide.add_theme_constant_override("line_spacing", -3)
		colonne_equipe.add_theme_constant_override("separation", 2)
	aide.add_theme_font_size_override("font_size", Reglages.police(6))
	aide.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END   # (tout en bas)
	colonne_equipe.add_child(aide)


# Le panneau de la personne : 4 emplacements à gauche, elle au milieu, 4 à droite, les 3 plaques dessous.
func _construire_panneau_heros() -> void:
	panneau_heros = _colonne()
	var ligne := HBoxContainer.new()                             # [4 cases] [la personne] [4 cases]
	ligne.add_theme_constant_override("separation", 5)
	ligne.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ligne.size_flags_vertical = Control.SIZE_EXPAND_FILL         # (elle prend toute la hauteur libre)
	panneau_heros.add_child(ligne)
	colonne_gauche = _colonne_emplacements()
	ligne.add_child(colonne_gauche)
	place_heros = Panel.new()                                    # La place de la personne : un fond sombre.
	place_heros.custom_minimum_size.x = LARGEUR_PLACE
	place_heros.add_theme_stylebox_override("panel", _style(CASE, BORD, 1, 0))
	place_heros.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place_heros.clip_contents = true                             # (le dessin ne déborde pas)
	place_heros.resized.connect(_placer_apercu)
	ligne.add_child(place_heros)
	colonne_droite = _colonne_emplacements()
	ligne.add_child(colonne_droite)
	ligne_points = HBoxContainer.new()                           # Les 3 plaques.
	ligne_points.add_theme_constant_override("separation", 5)
	ligne_points.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panneau_heros.add_child(ligne_points)
	for p in PLAQUES:
		var plaque := Plaque.new(p[1], load(p[2]))
		ligne_points.add_child(plaque)
		cases_points.append(plaque)
	plaque_element = PlaqueElement.new()                         # 4e plaque « Élément » (à droite des 3 autres).
	plaque_element.visible = false                               # Cachée par défaut (le héros n'a pas d'élément).
	ligne_points.add_child(plaque_element)
	cases_points.append(plaque_element)
	_dessiner_personne()


# Dessine la personne choisie, en grand.
func _dessiner_personne() -> void:
	if apercu:                                                   # L'ancienne s'en va.
		apercu.queue_free()
	apercu = nouvelle_apparence(personne)
	apercu.scale = Vector2(ECHELLE_HEROS, ECHELLE_HEROS)
	place_heros.add_child(apercu)
	_placer_apercu()


# La personne au milieu de sa place (son corps va de 46 pixels au-dessus de son centre à 16 dessous).
func _placer_apercu() -> void:
	if apercu:
		apercu.position = Vector2(place_heros.size.x / 2.0, place_heros.size.y / 2.0 + CENTRE_CORPS * ECHELLE_HEROS).floor()


# Le dessin d'une personne de l'équipe, immobile, de face ("" = le héros, avec ce qu'il porte).
func nouvelle_apparence(qui: String) -> Apparence:
	return Equipe.apparence_de(qui, _heros())                # Utilise la fabrique commune de l'équipe.


# Montre une autre personne de l'équipe ("" = le héros).
func choisir_personne(qui: String) -> void:
	if qui == personne or not qui in _personnes():
		return
	personne = qui
	_dessiner_personne()
	_maj()


# Fait de cette personne le chef de l'équipe : il agit en premier au début des combats.
func choisir_chef(qui: String) -> void:
	if cartes_equipe.size() < 2:                                 # Tout seul : rien à choisir.
		_dire("Tu es seul pour l'instant : le chef, c'est toi.")
		return
	Equipe.chef = qui
	Sons.jouer_effet("menu_valider")
	_dire("Chef de l'équipe : %s. Le chef agit en premier au début des combats." % Equipe.nom(qui))
	_maj()


# Une colonne de la fenêtre.
func _colonne() -> VBoxContainer:
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", 5)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if avec_equipement():                                        # Onglet Héros : toutes les colonnes ont la même hauteur.
		c.custom_minimum_size.y = HAUTEUR_HEROS
	return c


# Une grille qui défile quand elle est trop haute (la molette et le curseur la font bouger).
func _defilement(grille: GridContainer) -> ScrollContainer:
	var d := ScrollContainer.new()
	d.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d.add_child(grille)
	return d


# Règle la hauteur visible d'une grille : « vues » rangées au plus.
func _regler_defilement(d: ScrollContainer, nombre: int, vues: int) -> void:
	var rangees := ceili(nombre / float(COLONNES))
	d.custom_minimum_size = Vector2(COLONNES * (TAILLE_CASE + ECART) - ECART + (10 if rangees > vues else 0),
		mini(rangees, vues) * (TAILLE_CASE + ECART) - ECART)


# Une colonne vide de 4 emplacements (les cases sont créées par _creer_cases).
func _colonne_emplacements() -> VBoxContainer:
	var c := VBoxContainer.new()
	c.add_theme_constant_override("separation", 5)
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


# Le cadre d'une carte ou d'une plaque : bord doré si elle est montrée, plus vif si le curseur est dessus (turquoise si invité).
static func style_carte(montree: bool, choisie: bool, invite := false) -> StyleBoxFlat:
	if invite:                                                   # Compagnon invité : bord turquoise, plus vif si montré ou choisi.
		var bord := BORD_INVITE.lightened(0.3) if choisie else (BORD_INVITE.lightened(0.18) if montree else BORD_INVITE)
		var s := StyleMenu.boite(CASE_VIVE if montree else CASE, bord, 1, 4.0)   # Même fond et épaisseur que les autres cartes.
		if choisie:                                              # Lueur turquoise quand le curseur est dessus.
			s.shadow_color = Color(BORD_INVITE, 0.25)
			s.shadow_size = 3
		return s
	return StyleMenu.carte(montree, choisie)                     # (le style commun de tous les menus)


# Un texte simple, de cette couleur, qui ne gêne pas la souris.
func _label(couleur: Color) -> Label:
	var l := Label.new()
	l.add_theme_color_override("font_color", couleur)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


# Une grille de 5 colonnes.
func _grille() -> GridContainer:
	var g := GridContainer.new()
	g.columns = COLONNES
	g.add_theme_constant_override("h_separation", ECART)
	g.add_theme_constant_override("v_separation", ECART)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return g


# Crée les cases dessinées (autant que de cases dans chaque inventaire).
func _creer_cases() -> void:
	for c in cases_haut + cases_sac + cases_equip:            # Les anciennes cases (le sac a pu grandir) :
		c.queue_free()                                           #   on les enlève.
	cases_haut.clear()
	cases_sac.clear()
	cases_equip.clear()
	if panneau_heros:                                            # Les 8 emplacements du héros, avec leur nom quand ils sont vides.
		for i in Equipement.EMPLACEMENTS.size():
			var c := CaseDessinee.new()
			c.nom_vide = Equipement.NOMS[Equipement.EMPLACEMENTS[i]]
			c.custom_minimum_size.x = LARGEUR_EMPLACEMENT        #   (plus grands que les cases du sac : ils remplissent la hauteur)
			c.size_flags_vertical = Control.SIZE_EXPAND_FILL
			(colonne_gauche if i < 4 else colonne_droite).add_child(c)
			cases_equip.append(c)
	_montrer_grille_haut(rangement != null)                      # Pas de coffre : pas de grille du haut.
	if rangement:
		for i in rangement.inventaire().taille():                # Une case par place du coffre.
			var c := CaseDessinee.new()
			grille_haut.add_child(c)
			cases_haut.append(c)
	for i in Sac.contenu.taille():                               # Une case par place du sac.
		var c := CaseDessinee.new()
		grille_sac.add_child(c)
		cases_sac.append(c)


# Montre ou cache la colonne du coffre.
func _montrer_grille_haut(montree: bool) -> void:
	titre_haut.visible = montree
	grille_haut.visible = montree
	(titre_haut.get_parent() as Control).visible = montree


# La fiche de l'objet choisi.
func _construire_bulle() -> void:
	bulle = PanelContainer.new()                                 # Un cadre sombre, de taille fixe.
	bulle.add_theme_stylebox_override("panel", _style(CASE, OR.darkened(0.1), 1, 6))
	bulle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bulle.size_flags_vertical = Control.SIZE_EXPAND_FILL         # Elle prend toute la hauteur libre.
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 0)
	defile_fiche = ScrollContainer.new()                         # (un long texte défile : la fenêtre ne bouge pas, #34)
	defile_fiche.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	defile_fiche.mouse_filter = Control.MOUSE_FILTER_IGNORE
	defile_fiche.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var pile := VBoxContainer.new()                              # Le texte, puis les touches tout en bas.
	pile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pile.add_theme_constant_override("separation", 2)
	bulle.add_child(pile)
	pile.add_child(defile_fiche)
	message = _label(OR)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	message.max_lines_visible = 3                                # (un message trop long est coupé : la fenêtre ne bouge jamais)
	message.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	pile.add_child(message)
	defile_fiche.add_child(col)
	bulle_contenu = col
	var ligne_nom := HBoxContainer.new()                         # 1. Le nom, et à droite « 12/99 ».
	ligne_nom_bulle = ligne_nom
	ligne_nom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ligne_nom.add_theme_constant_override("separation", 6)
	col.add_child(ligne_nom)
	bulle_icone = TextureRect.new()                              #   Son image.
	bulle_icone.custom_minimum_size = Vector2(24, 24)
	bulle_icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bulle_icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ligne_nom.add_child(bulle_icone)
	bulle_nom = _label(Color.WHITE)                                    #   Le nom, en blanc.
	bulle_nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL   #   (il pousse le nombre tout à droite)
	bulle_nom.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART     #   (un long nom passe à la ligne)
	ligne_nom.add_child(bulle_nom)
	bulle_pile = _label(StyleMenu.TEXTE_PALE)                  #   « 12/99 », en gris clair.
	bulle_pile.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var coin := VBoxContainer.new()                              #   À droite du nom : « 12/99 », ou la qualité d'un équipement.
	coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coin.add_theme_constant_override("separation", 0)
	ligne_nom.add_child(coin)
	coin.add_child(bulle_pile)
	bulle_qualite = _label(Color.WHITE)                          #   La qualité de l'équipement, à la place de « 1/1 ».
	bulle_qualite.visible = false                                #   (cachée pour les objets sans qualité)
	coin.add_child(bulle_qualite)
	ligne_prix = HBoxContainer.new()                             # 2. Le prix (boutique) : la pièce, puis le nombre.
	ligne_prix.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ligne_prix.add_theme_constant_override("separation", 3)
	ligne_prix.visible = false                                   #   (caché dans le sac et les coffres)
	col.add_child(ligne_prix)
	bulle_piece = IconePiece.new()                               #   La petite pièce dessinée...
	ligne_prix.add_child(bulle_piece)
	bulle_prix = _label(Color(1.0, 0.86, 0.4))                   #   ... et le prix, en doré (rouge si trop cher).
	ligne_prix.add_child(bulle_prix)
	bulle_texte = _label(StyleMenu.TEXTE)                 # La description, qui revient à la ligne.
	bulle_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(bulle_texte)
	bulle_effets = _label(VERT)                                  # 3. Les effets, en vert (« Rend 10 PV »).
	bulle_effets.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(bulle_effets)
	titre_compare = _label(OR)                                   # 4. « Si tu l'équipes », puis ce qui change (maquette B).
	titre_compare.text = "Si tu l'équipes"
	col.add_child(titre_compare)
	bulle_compare = _label(VERT)                                 # 4. La comparaison avec ce qui est porté.
	bulle_compare.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(bulle_compare)
	bulle_elements = VBoxContainer.new()                         # Détail des éléments (4e plaque).
	bulle_elements.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bulle_elements.add_theme_constant_override("separation", 4)
	bulle_elements.visible = false
	col.add_child(bulle_elements)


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
		l.add_theme_font_size_override("font_size", Reglages.police(8))
	message.add_theme_font_size_override("font_size", Reglages.police(7))   # Les touches.
	bulle_nom.add_theme_font_size_override("font_size", Reglages.police(10))   # La bulle.
	bulle_texte.add_theme_font_size_override("font_size", Reglages.police(8))
	bulle_pile.add_theme_font_size_override("font_size", Reglages.police(8))     # « 12/99 ».
	bulle_qualite.add_theme_font_size_override("font_size", Reglages.police(7))  # La qualité.
	bulle_prix.add_theme_font_size_override("font_size", Reglages.police(10))    # Le prix.
	bulle_effets.add_theme_font_size_override("font_size", Reglages.police(8))   # Les effets.
	titre_compare.add_theme_font_size_override("font_size", Reglages.police(8))
	bulle_compare.add_theme_font_size_override("font_size", Reglages.police(8))  # La comparaison.
	bouton_trier.add_theme_font_size_override("font_size", Reglages.police(7))
	bulle_piece.regler_hauteur(Reglages.police(10))              # La pièce : la hauteur du texte du prix.
	nombre_main.add_theme_font_size_override("font_size", Reglages.police(8))
	page_titre.add_theme_font_size_override("font_size", Reglages.police(13))   # Le livre.
	page_texte.add_theme_font_size_override("font_size", Reglages.police(10))
	page_pied.add_theme_font_size_override("font_size", Reglages.police(8))
	var cote := float(Reglages.police(10))                       # La petite pièce suit la taille du texte.
	icone_pieces.custom_minimum_size = Vector2(cote, cote)
	for c in cases_haut + cases_sac + cases_equip:               # Le nombre dans chaque case.
		c.nombre.add_theme_font_size_override("font_size", Reglages.police(7))
	for c in cartes_equipe + cases_points:                       # Les cartes de l'équipe et les plaques.
		c.appliquer_taille()
	_maj_taille_elements()                                       # Met à jour les polices du détail des éléments.
	var vues_sac := mini(_rangees(BAS), RANGEES_VUES if avec_equipement() or a_une_grille_haut() else RANGEES_VUES_COFFRE)   # Les rangées du sac visibles.
	_regler_defilement(defile_haut, cases_haut.size(), RANGEES_VUES_COFFRE - vues_sac)   # Le coffre prend les autres (6 en tout).
	_regler_defilement(defile_sac, cases_sac.size(), vues_sac)
	if panneau_heros:                                            # Un sac qui défile : sa barre prend 10 pixels sur la place de la personne.
		place_heros.custom_minimum_size.x = LARGEUR_PLACE - (10 if _rangees(BAS) > vues_sac else 0)
	for l in [bulle_nom, bulle_qualite, bulle_effets, titre_compare, bulle_compare, bulle_texte, message]:   # Des lignes serrées : tout tient dans la fiche.
		l.add_theme_constant_override("line_spacing", -3)
	message.custom_minimum_size.x = LARGEUR_FICHE - 14          # (sa largeur est connue d'avance : sinon, à la 1re image, il se replie mot par mot)
	message.custom_minimum_size.y = LIGNES_AIDE * message.get_line_height()   # Les touches et les messages : leur place est gardée d'avance.
	var agrandi := maxf(0.0, Reglages.police(10) - 15)          # La fiche est plus grande si le texte est grand (15 = la taille normale).
	bulle.custom_minimum_size = Vector2(LARGEUR_FICHE, 120 + 10 * agrandi) if avec_equipement() else Vector2(LARGEUR_FICHE + 24 + 6 * agrandi, 210)
	GrandMenu.appliquer_taille(self)                             # Met à jour la bande d'onglets si le texte change.


# ------------------------------------------------------------------ AFFICHAGE

# L'inventaire d'une grille (HAUT = le coffre, BAS = le sac).
func inv(grille: String) -> Inventaire:
	if grille == HAUT:
		return rangement.inventaire() if rangement else null
	if grille == EQUIP:                                          # Les emplacements du héros (seulement s'ils sont affichés).
		return Equipement.cases_de(personne) if not cases_equip.is_empty() else null
	if grille in [EQUIPE, POINTS]:                               # (pas des objets)
		return null
	return Sac.contenu


# Les cases dessinées d'une grille.
func _cases(grille: String) -> Array:
	if grille == EQUIP:
		return cases_equip
	if grille == EQUIPE:
		return cartes_equipe
	if grille == POINTS:
		return cases_points
	return cases_haut if grille == HAUT else cases_sac


# Recopie le contenu des inventaires dans les cases dessinées.
func _maj() -> void:
	if not is_inside_tree():
		return
	if cases_sac.size() != Sac.contenu.taille():                 # Le sac a grandi : de nouvelles cases.
		_creer_cases()
		appliquer_taille()
	if not cases_equip.is_empty():                               # L'arme d'un compagnon est la sienne : son nom se lit dans la case.
		cases_equip[Equipement.case_de("arme")].nom_vide = "Arme" if personne == "" else {"arc": "Arc", "epee": "Épée"}.get(DonneesCompagnons.FICHES[personne]["arme"], "Sans arme")
	for g in [HAUT, BAS, EQUIP]:                                 # Chaque grille...
		var inventaire := inv(g)
		if inventaire == null:
			continue
		var liste := _cases(g)
		for i in liste.size():                                   # ... chaque case :
			var p = inventaire.pile_a(i)
			if g == BAS:                                         #   (son numéro d'accès rapide, 1 à 4, dans la case)
				liste[i].raccourci = BarreRapide.case_de(str(p["id"])) + 1 if p != null and not a_des_prix() else 0
			liste[i].montrer(p, [g, i] == curseur)               # son objet, et le cadre doré si choisie.
	titre_haut.text = rangement.titre if rangement else ""      # Les titres.
	var occupees := Sac.contenu.cases.filter(func(p): return p != null).size()
	titre_sac.text = "%s %d / %d" % ["Besace" if Sac.contenu.taille() <= Sac.TAILLE_BESACE else "Sac", occupees, Sac.contenu.taille()]
	bouton_trier.visible = peut_trier()
	if mode_cadeau():                                            # Mode « donner » : le titre dit à qui.
		titre_sac.text = "Donner à %s : choisis un objet" % pour_qui
	texte_pieces.text = str(Sac.pieces())                       # Les pièces.
	if panneau_heros:                                            # L'onglet Héros : la personne, ses points, l'équipe.
		var bord_portrait := BORD_INVITE if Equipe.est_invite(personne) else BORD   # Bord turquoise autour du portrait d'un invité.
		place_heros.add_theme_stylebox_override("panel", _style(CASE, bord_portrait, 1, 0))   # Met à jour le cadre du portrait.
		var c := Equipe.combattant(personne)
		valeurs = {"force": c.force, "defense": c.defense, "esprit": c.esprit}
		var elems := _elements_personne()                          # Éléments montrés pour cette personne.
		plaque_element.visible = not elems.is_empty()            # Cache la 4e plaque pour le héros ou sans élément.
		if elems.is_empty() and curseur[0] == POINTS and curseur[1] >= PLAQUES.size():
			curseur = [POINTS, PLAQUES.size() - 1]               # Revient sur la 3e plaque si la 4e disparaît.
		for i in cartes_equipe.size():
			var carte: CarteMembre = cartes_equipe[i]
			var ami := _compagnon(carte.qui)
			carte.montrer(Equipe.combattant(carte.qui).niveau, ami.pv if ami else EtatHeros.pv, ami.pv_max if ami else EtatHeros.pv_max(),
				carte.qui == personne, [EQUIPE, i] == curseur)
	dessin_main.visible = main != null                           # La pile tenue.
	if main != null:
		icone_main.texture = CatalogueObjets.icone(main["id"])
		nombre_main.text = str(main["n"]) if int(main["n"]) > 1 else ""
		nombre_main.reset_size()
		nombre_main.position = Vector2(33, 33) - nombre_main.size
	_maj_bulle()


# Montre un petit message à la place des touches ("" = les touches).
func _dire(texte: String) -> void:
	_a_jeter = ["", -1, ""]                                      # (un autre message : on ne jette plus rien)
	message.text = texte if texte != "" else _touches()
	message.add_theme_color_override("font_color", Color(1.0, 0.95, 0.8) if texte != "" else OR)
	_message_restant = 3.0 if texte != "" else 0.0               # Un message reste 3 secondes.


# Vrai si le sac du héros ne contient aucun objet.
func _sac_est_vide() -> bool:
	return Sac.contenu.cases.all(func(c): return c == null)              # Toutes les cases sont nulles.


# Les touches utiles pour ce qui est choisi (en bas de la fiche, comme sur la maquette).
func _touches() -> String:
	if mode_cadeau():
		return "Échap : annuler" if _sac_est_vide() else "E ou clic : donner cet objet\nÉchap : annuler"   # Pas de « donner » si le sac est vide.
	if curseur[0] == POINTS:
		return "Passe sur une autre plaque pour la lire"
	if curseur[0] == EQUIPE:
		return "F : choisir le chef"
	var p = inv(curseur[0]).pile_a(curseur[1]) if inv(curseur[0]) else null
	if p == null:                                                # Une case vide :
		return "E : poser" if main != null else "" if avec_equipement() else "Échap : fermer"
	var action := _action_de(curseur[0], str(p["id"]))           # « Espace : équiper · ».
	var debut := "Espace : %s · " % action if action != "" else ""
	if a_une_grille_haut():                                      # Un coffre :
		if curseur[0] == HAUT:
			return "E : prendre · Maj+E : vers le sac\nÉchap : fermer"
		return debut + "E : prendre · X : jeter\nMaj+E : vers le coffre · Échap : fermer"
	if curseur[0] == BAS:                                        # Le sac :
		return debut + "E : déplacer\n1 à 4 : accès rapide · X : jeter"
	return debut + "E : déplacer"                                # Un objet porté.


# Ce que fait Espace sur cet objet ("" = rien).
func _action_de(g: String, id: String) -> String:
	if CatalogueObjets.est_livre(id):
		return "lire"
	if g == EQUIP:
		return "retirer"
	if Equipement.emplacement_de(id) != "":
		return "équiper" if g == BAS and not Equipe.est_invite(personne) and Equipement.arme_permise(id, personne) else ""   # Un invité ne s'équipe pas.
	if int(CatalogueObjets.fiche(id).get("taille_sac", 0)) > 0:
		return "prendre ce sac" if g == BAS else ""
	return "utiliser" if CatalogueObjets.soin(id) > 0 else ""


func _process(delta: float) -> void:
	_placer()                                                    # La fenêtre reste centrée (et tient dans l'écran).
	_maj_bulle()                                                 # La bulle suit la case choisie (même après un déplacement).
	_message_restant -= delta
	if _message_restant <= 0.0:                                  # Pas de message (ou il est fini) : les touches de la case choisie.
		_dire("")
	if main != null:                                             # La pile tenue suit la souris (ou le curseur).
		var ou := get_viewport().get_mouse_position() - Vector2(16, 16) if _souris else _rect_case(curseur).position + Vector2(8, -10)
		dessin_main.position = ou


# Centre la fenêtre (et la page du livre) ; la réduit si l'écran est trop petit (zoom « proche »).
func _placer() -> void:
	var ecran := get_viewport().get_visible_rect().size          # La taille de l'écran du jeu.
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
	for g in [HAUT, BAS, EQUIP, EQUIPE, POINTS]:
		var defile: ScrollContainer = {HAUT: defile_haut, BAS: defile_sac}.get(g)
		if defile and not (defile.get_global_transform() * Rect2(Vector2.ZERO, defile.size)).has_point(point):
			continue                                             # (une case cachée par le défilement ne se clique pas)
		for i in _cases(g).size():
			var ctrl: Control = _cases(g)[i]
			if ctrl.is_visible_in_tree() and _rect_case([g, i]).has_point(point):
				return [g, i]
	return ["", -1]


# La fiche : l'objet sous le curseur, ou l'explication d'un point de force. Vide si la case est vide.
func _maj_bulle() -> void:
	_calculer_ecarts()                                           # Ce que l'objet choisi changerait, montré aussi sur les plaques (#56).
	if panneau_heros:
		for i in PLAQUES.size():
			cases_points[i].montrer(valeurs[PLAQUES[i][0]], [POINTS, i] == curseur, int(ecarts.get(PLAQUES[i][0], 0)))
		if plaque_element.visible:
			plaque_element.montrer(_elements_personne(), [POINTS, PLAQUES.size()] == curseur)
	if curseur[0] == POINTS:                                     # Une plaque : le jeu explique ce point.
		if curseur[1] >= _nb_plaques():
			curseur[1] = _nb_plaques() - 1
		bulle_contenu.visible = true
		if curseur[1] == PLAQUES.size():
			_expliquer_elements()
		else:
			_expliquer_point(PLAQUES[curseur[1]])
		return
	var p = inv(curseur[0]).pile_a(curseur[1]) if inv(curseur[0]) else null
	if p == null and mode_cadeau() and _sac_est_vide():                  # Mode « Donner » avec un sac vide : message explicatif.
		bulle_contenu.visible = true                                     # Affiche le panneau de droite.
		ligne_nom_bulle.visible = false                                  # Cache la ligne du nom d'objet.
		ligne_prix.visible = false                                       # Cache la ligne du prix.
		bulle_effets.visible = false                                     # Cache les effets.
		_cacher_comparaison()                                            # Cache la comparaison d'équipement.
		bulle_elements.visible = false                                   # Cache les éléments.
		bulle_texte.visible = true                                       # Montre le texte explicatif...
		bulle_texte.text = "Ton sac est vide."                           # ... pour ne pas laisser un panneau noir muet.
		return
	bulle_contenu.visible = p != null
	if p != null:
		remplir_bulle(curseur[0], p)                             # Le texte : nom, prix, effets, comparaison, description.


# Explique un point de force : ce qu'il fait, et d'où vient son chiffre.
func _expliquer_point(plaque: Array) -> void:
	ligne_nom_bulle.visible = true
	bulle_texte.visible = true
	bulle_elements.visible = false
	var porte := Equipement.bonus(plaque[0], personne)           # Ce que donne l'équipement.
	bulle_icone.texture = load(plaque[2])
	bulle_nom.text = plaque[1]
	bulle_pile.text = str(valeurs.get(plaque[0], 0))
	bulle_pile.visible = true                                    # (le chiffre de la plaque)
	bulle_qualite.visible = false                                # (une plaque n'a pas de qualité)
	ligne_prix.visible = false
	bulle_effets.visible = true
	bulle_effets.text = "%s : %d · Équipement : %+d" % [Progression.NOMS[plaque[4]], int(valeurs.get(plaque[0], 0)) - porte, porte]
	_cacher_comparaison()
	bulle_texte.text = plaque[3]


# Explique chaque élément montré : icône, nom, « Fort contre : … », « Craint : … ».
func _expliquer_elements() -> void:
	ligne_nom_bulle.visible = false
	ligne_prix.visible = false
	bulle_effets.visible = false
	_cacher_comparaison()
	bulle_texte.visible = false
	bulle_elements.visible = true
	var elems := _elements_personne()
	if _elements_affiches == elems and bulle_elements.get_child_count() > 0:
		return                                                   # Déjà construit pour ces éléments.
	_elements_affiches = elems.duplicate()
	for enfant in bulle_elements.get_children():
		enfant.queue_free()
	for e in elems:                                              # Un bloc par élément de la personne.
		var entete := HBoxContainer.new()                        # Icône + nom coloré.
		entete.mouse_filter = Control.MOUSE_FILTER_IGNORE
		entete.add_theme_constant_override("separation", 6)
		var ic := TextureRect.new()
		ic.texture = load(Elements.ICONE[e])
		ic.custom_minimum_size = Vector2(20, 20)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		entete.add_child(ic)
		var nom_el := _label(Elements.COULEUR.get(e, Color.WHITE))
		nom_el.text = e
		nom_el.set_meta("role", "titre_el")
		entete.add_child(nom_el)
		bulle_elements.add_child(entete)
		var forts: Array = Elements.FORT_CONTRE.get(e, [])       # Forces d'après elements.gd.
		var l_fort := _label(VERT)
		l_fort.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l_fort.text = "Fort contre : %s" % (", ".join(forts) if not forts.is_empty() else "—")
		l_fort.set_meta("role", "detail_el")
		bulle_elements.add_child(l_fort)
		var craint: Array = Elements.faiblesses(e)               # Faiblesses d'après elements.gd.
		var l_craint := _label(ROUGE)
		l_craint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l_craint.text = "Craint : %s" % (", ".join(craint) if not craint.is_empty() else "—")
		l_craint.set_meta("role", "detail_el")
		bulle_elements.add_child(l_craint)
	_maj_taille_elements()


# Applique la taille du texte aux blocs d'éléments de la fiche.
func _maj_taille_elements() -> void:
	if not bulle_elements:
		return
	for enfant in bulle_elements.get_children():
		if enfant is Label:
			enfant.add_theme_font_size_override("font_size", Reglages.police(8))
			enfant.add_theme_constant_override("line_spacing", -3)
		elif enfant is HBoxContainer:
			for sous in enfant.get_children():
				if sous is Label:
					sous.add_theme_font_size_override("font_size", Reglages.police(10))


# Remplit la fiche pour cette pile, dans l'ordre : NOM (« 12/99 »), PRIX, DESCRIPTION, EFFETS, COMPARAISON.
func remplir_bulle(g: String, p: Dictionary) -> void:
	ligne_nom_bulle.visible = true
	bulle_texte.visible = true
	bulle_elements.visible = false
	var id: String = p["id"]                                     # L'objet.
	bulle_icone.texture = CatalogueObjets.icone(id)
	bulle_nom.text = CatalogueObjets.nom(id)                     # 1. Le nom...
	bulle_pile.text = "%d/%d" % [int(p["n"]), CatalogueObjets.max_pile(id)]   #    ... et « 12/99 ».
	var q := CatalogueObjets.qualite(id)                         #    La qualité de l'équipement ("" si aucune).
	bulle_pile.visible = q == ""                                 #    (un équipement est toujours seul dans sa case : sa qualité remplace « 1/1 »)
	bulle_qualite.visible = q != ""                              #    Affichée seulement pour les équipements.
	if q != "":
		bulle_qualite.text = CatalogueObjets.QUALITES.get(q, {}).get("nom", q)   # « Commune », « Atypique »...
		bulle_qualite.add_theme_color_override("font_color", CatalogueObjets.couleur_qualite(id))   # Dans sa couleur.
	remplir_prix(g, id)                                          # 2. Le prix (seulement en boutique).
	bulle_effets.text = CatalogueObjets.effets(id)               # 3. Les effets (« Rend 10 PV »)...
	bulle_effets.add_theme_color_override("font_color", VERT)
	bulle_effets.visible = bulle_effets.text != ""               #    ... cachés s'il n'y en a pas.
	_comparer(g)                                             # 4. Ce que ça change de le porter.
	bulle_texte.text = CatalogueObjets.description(id)           # 5. La description.
	if g == BAS and avec_equipement() and Equipement.emplacement_de(id) != "" and Equipe.est_invite(personne):
		bulle_compare.visible = true                             # À la place de « Si tu l'équipes », indique que l'invité garde ses affaires.
		bulle_compare.text = _refus_invite(personne)             # Texte habituel du refus invité.
		bulle_compare.add_theme_color_override("font_color", PALE)   # En couleur pâle.
	elif g == BAS and avec_equipement() and not Equipement.arme_permise(id, personne):
		bulle_effets.visible = true                              # Pourquoi Espace ne l'équipe pas (#57), bien visible.
		bulle_effets.text = _refus_arme()
		bulle_effets.add_theme_color_override("font_color", ROUGE)


func _cacher_comparaison() -> void:
	titre_compare.visible = false
	bulle_compare.visible = false


# Ce que l'objet choisi dans le sac changerait s'il était porté : {"defense": 4}. Vide si rien à comparer.
func _calculer_ecarts() -> void:
	ecarts = {}
	var p = Sac.contenu.pile_a(curseur[1]) if curseur[0] == BAS and avec_equipement() else null
	var id := str(p["id"]) if p != null else ""
	var place := Equipement.emplacement_de(id)
	if place == "" or Equipe.est_invite(personne) or not Equipement.arme_permise(id, personne):
		return                                                   # Rien à comparer si pas d'emplacement, invité ou arme refusée.
	var nouveau: Dictionary = CatalogueObjets.fiche(id).get("bonus", {})
	var ancien: Dictionary = CatalogueObjets.fiche(Equipement.porte(place, personne)).get("bonus", {})
	for plaque in PLAQUES:
		var ecart := int(nouveau.get(plaque[0], 0)) - int(ancien.get(plaque[0], 0))
		if ecart != 0:
			ecarts[plaque[0]] = ecart


# La comparaison avec ce qui est porté : « Défense 6 → 10 (+4) » (vert si ça monte, rouge si ça baisse). Cachée si rien ne change.
func _comparer(g: String) -> void:
	_cacher_comparaison()
	if g != BAS or ecarts.is_empty():
		return
	var morceaux: Array = []
	var somme := 0                                               # (monte ou baisse, en tout)
	for plaque in PLAQUES:
		if ecarts.has(plaque[0]):
			var avant := int(valeurs.get(plaque[0], 0))
			morceaux.append("%s %d → %d (%+d)" % [plaque[1], avant, avant + ecarts[plaque[0]], ecarts[plaque[0]]])
			somme += ecarts[plaque[0]]
	bulle_effets.visible = false                                 # (elle dit déjà ce que donne l'objet)
	titre_compare.visible = true
	bulle_compare.visible = true
	bulle_compare.text = "\n".join(morceaux)
	bulle_compare.add_theme_color_override("font_color", VERT if somme >= 0 else ROUGE)


# La ligne du prix : rien dans le sac et les coffres (la boutique la remplit, voir fenetre_boutique.gd).
func remplir_prix(_g: String, _id: String) -> void:
	ligne_prix.visible = false                                   # Pas de prix ici.


# Vrai si cette fenêtre montre des prix (la boutique le dit).
func a_des_prix() -> bool:
	return false                                                 # Le sac et les coffres : non.


# Vrai si le sac peut être trié : seulement quand il est plus grand que la besace du début.
func peut_trier() -> bool:
	return Sac.contenu.taille() > Sac.TAILLE_BESACE and not mode_cadeau()


# Trie le sac : les piles pareilles réunies, puis par genre d'objet.
func trier() -> void:
	if not peut_trier() or main != null:
		return
	Sac.contenu.trier()
	Sons.jouer_effet("sac_fermer")                               # (un bruit de cuir)


# ------------------------------------------------------------------ ACTIONS (souris, clavier, tests)

# Clic (ou E) sur une case : prendre, poser, compléter ou échanger TOUTE la pile.
func cliquer(g: String, i: int) -> void:
	if g == EQUIPE:                                              # Une carte de l'équipe : on montre cette personne.
		choisir_personne(cartes_equipe[i].qui)
		return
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
	if g == EQUIP and Equipe.est_invite(personne) and (main != null or la != null):   # Un invité garde ses affaires : ni équiper, ni prendre, ni échanger.
		Sons.jouer_effet("menu_retour")                          # Petit bruit « non ».
		_dire(_refus_invite(personne))                           # Message habituel du menu.
		return
	if g == EQUIP and main != null and not Equipement.accepte(i, str(main["id"]), personne):   # Un emplacement n'accepte que son genre d'objet.
		var place := Equipement.emplacement_de(str(main["id"]))
		if not Equipement.arme_permise(str(main["id"]), personne):
			_dire(_refus_arme())
			return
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


# X : jette TOUTE la pile du sac. Elle est détruite (choix d'Issouf, 16/12) : il faut donc appuyer deux fois.
func jeter(g: String, i: int) -> void:
	var p = Sac.contenu.pile_a(i) if g == BAS else null
	if p == null or main != null or mode_cadeau() or a_des_prix():
		return
	var id: String = p["id"]
	var nom := CatalogueObjets.nom(id)
	if CatalogueObjets.important(id) or Quetes.demande(id):      # Un objet important ou demandé par une quête : jamais.
		_dire("%s : objet important, il ne se jette pas." % nom)
		return
	if _a_jeter != [g, i, id]:                                   # 1re fois : on demande.
		_dire("Jeter %s%s ? Ce sera détruit.\nX encore une fois : oui" % [nom, " x%d" % int(p["n"]) if int(p["n"]) > 1 else ""])
		_a_jeter = [g, i, id]
		return
	Sac.contenu.vider(i)                                         # 2e fois : c'est jeté.
	Sons.jouer_effet("sac_fermer")
	_dire("Jeté : %s." % nom)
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
		if Equipe.est_invite(personne):                          # Un invité garde ses affaires : refusé.
			Sons.jouer_effet("menu_retour")                      # Petit bruit « non ».
			_dire(_refus_invite(personne))                       # Message habituel du menu.
			return
		if not Equipement.retirer(Equipement.EMPLACEMENTS[i], personne):
			_dire("Plus de place dans le sac !")
		return
	if CatalogueObjets.est_livre(id):                            # Un livre : on l'ouvre.
		ouvrir_lecture(id)
		return
	if g == BAS:                                                 # Un objet du sac : équiper, agrandir le sac, manger... (sac.gd)
		_dire(_utiliser_du_sac(id))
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


# Utilise un objet du sac pour la personne montrée (le héros : sac.gd ; un compagnon : il le porte, ou il guérit).
func _utiliser_du_sac(id: String) -> String:
	var ami := _compagnon(personne) if personne != "" else null
	if ami == null:
		return Sac.utiliser(id)
	if Equipement.emplacement_de(id) != "":                      # Un équipement :
		if Equipe.est_invite(personne):                          # Un invité garde ses affaires : impossible de l'équiper.
			Sons.jouer_effet("menu_retour")                      # Petit bruit « non ».
			return _refus_invite(personne)                       # Renvoie le message de refus.
		if not Equipement.arme_permise(id, personne):
			return _refus_arme()
		if not Equipement.equiper(id, personne):
			return "Plus de place dans le sac pour ce que portait %s !" % personne
		Sons.jouer_effet("sac_fermer")
		return "%s : équipé par %s." % [CatalogueObjets.nom(id), personne]
	var soin := CatalogueObjets.soin(id)
	if soin > 0:                                                 # Une potion, de la nourriture :
		if ami.pv >= ami.pv_max:
			return "%s est déjà en pleine forme." % personne
		var rendus := ami.soigner(soin)                          # (d'abord la vie, puis l'objet : l'affichage suit le sac)
		Sac.retirer(id, 1)
		return "%s : +%d PV pour %s." % [CatalogueObjets.nom(id), rendus, personne]
	return Sac.utiliser(id)


# Pourquoi un invité refuse qu'on touche à son équipement.
func _refus_invite(qui: String) -> String:
	return "%s est un invité : il garde ses affaires." % Equipe.nom(qui)


# Pourquoi un compagnon refuse une arme.
func _refus_arme() -> String:
	if not DonneesCompagnons.FICHES[personne]["arme"] in ["arc", "epee"]:   # Sept et Jin : sorts ou poings.
		return "%s ne se sert pas d'arme." % personne
	return "%s ne porte que %s." % [personne, {"arc": "des arcs", "epee": "des épées"}.get(DonneesCompagnons.FICHES[personne]["arme"], "son genre d'arme")]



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


# Déplace le curseur du clavier. De gauche à droite : l'équipe, les emplacements (les plaques dessous), le sac. Un coffre : le coffre en haut, le sac dessous.
func deplacer_curseur(direction: Vector2i) -> void:
	Sons.jouer_effet("menu_deplacer")                            # Petit « tic » du curseur.
	var g: String = curseur[0]
	if g == EQUIPE:
		_curseur_equipe(direction)
	elif g == EQUIP:
		_curseur_emplacements(direction)
	elif g == POINTS:
		_curseur_points(direction)
	else:
		_curseur_grille(g, direction)
	if curseur[0] in [BAS, HAUT]:                                # La case choisie reste visible quand la grille défile.
		(defile_sac if curseur[0] == BAS else defile_haut).ensure_control_visible(_cases(curseur[0])[curseur[1]])
	_maj()


# Dans le sac ou le coffre. En bas du coffre : le sac ; en haut du sac : le coffre ; au bord gauche du sac : les emplacements.
func _curseur_grille(g: String, direction: Vector2i) -> void:
	var x: int = curseur[1] % COLONNES
	var y: int = curseur[1] / COLONNES
	if direction.x < 0 and x == 0 and g == BAS and not cases_equip.is_empty():   # Vers la colonne droite des emplacements.
		curseur = [EQUIP, 4 + mini(3, y)]
		return
	if direction.y > 0 and g == HAUT and y == _rangees(HAUT) - 1:   # Du coffre vers le sac, même colonne.
		curseur = [BAS, x]
		return
	if direction.y < 0 and g == BAS and y == 0 and a_une_grille_haut():   # Du sac vers le coffre, même colonne.
		curseur = [HAUT, mini((_rangees(HAUT) - 1) * COLONNES + x, inv(HAUT).taille() - 1)]
		return
	x = clampi(x + direction.x, 0, COLONNES - 1)
	y = clampi(y + direction.y, 0, _rangees(g) - 1)
	curseur = [g, mini(y * COLONNES + x, inv(g).taille() - 1)]


# Dans l'équipe : ↑ ↓ change de personne (elle s'affiche tout de suite), → va à ses emplacements.
func _curseur_equipe(direction: Vector2i) -> void:
	if direction.x > 0:
		curseur = [EQUIP, 0]
	elif direction.y != 0:
		curseur = [EQUIPE, clampi(curseur[1] + direction.y, 0, cartes_equipe.size() - 1)]
		choisir_personne(cartes_equipe[curseur[1]].qui)


# Dans les emplacements : 2 colonnes de 4 (gauche 0-3, droite 4-7).
func _curseur_emplacements(direction: Vector2i) -> void:
	var col: int = curseur[1] / 4                                # 0 = gauche, 1 = droite.
	var rang: int = curseur[1] % 4
	if direction.y > 0 and rang == 3:                            # ↓ depuis le bas : les plaques.
		curseur = [POINTS, 0 if col == 0 else _nb_plaques() - 1]
	elif direction.y != 0:                                       # ↑ ↓ : dans la colonne.
		curseur = [EQUIP, col * 4 + maxi(0, rang + direction.y)]
	elif direction.x > 0 and col == 1:                           # → depuis la droite : le sac, même rangée.
		curseur = [BAS, mini(rang, _rangees(BAS) - 1) * COLONNES]
	elif direction.x < 0 and col == 0:                           # ← depuis la gauche : l'équipe.
		curseur = [EQUIPE, maxi(0, _personnes().find(personne))]
	else:                                                        # ← → : changer de colonne.
		curseur = [EQUIP, (1 - col) * 4 + rang]


# Éléments montrés pour la personne courante (ou liste forcée par les tests).
func _elements_personne() -> Array:
	return elements_test if not elements_test.is_empty() else DonneesCompagnons.elements_montres(personne)


# Nombre de plaques visibles (3 sans élément, 4 avec élément).
func _nb_plaques() -> int:
	return cases_points.size() if plaque_element and plaque_element.visible else PLAQUES.size()


# Dans les plaques : ← → de l'une à l'autre, ↑ revient aux emplacements.
func _curseur_points(direction: Vector2i) -> void:
	var i: int = curseur[1] + direction.x
	if direction.y < 0:
		curseur = [EQUIP, 3 if curseur[1] == 0 else 7]
	elif i < 0:
		curseur = [EQUIPE, maxi(0, _personnes().find(personne))]
	elif i >= _nb_plaques():
		curseur = [BAS, (_rangees(BAS) - 1) * COLONNES]
	else:
		curseur = [POINTS, i]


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
	if event is InputEventMouseButton and GrandMenu.sur_la_bande(self, event.position):   # Clic sur un onglet du haut (même livre ouvert) :
		return                                                   #   on laisse le bouton recevoir le clic pour changer d'onglet.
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
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:   # La molette : la grille sous la souris défile.
			for d: ScrollContainer in [defile_haut, defile_sac, defile_fiche]:
				if event.pressed and d.is_visible_in_tree() and (d.get_global_transform() * Rect2(Vector2.ZERO, d.size)).has_point(event.position):
					d.scroll_vertical += (TAILLE_CASE + ECART) * (1 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1)
			get_viewport().set_input_as_handled()
			return
		var sous := case_sous(event.position)
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed and bouton_trier.is_visible_in_tree() \
				and (bouton_trier.get_global_transform() * Rect2(Vector2.ZERO, bouton_trier.size)).has_point(event.position):
			trier()                                              #   Clic sur « T : trier ».
		elif event.button_index == MOUSE_BUTTON_LEFT:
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
	if avec_equipement() and GrandMenu.touche(self, event, GrandMenu.HEROS):   # Tab : fermer ; C, J : les autres onglets.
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
	elif event.is_action_pressed("jeter"):                       # X : jeter (deux fois).
		jeter(curseur[0], curseur[1])
	elif event.is_action_pressed("trier"):                       # T : trier le sac.
		trier()
	elif event.is_action_pressed("agripper") and avec_equipement():   # F : la personne choisie devient le chef.
		choisir_chef(cartes_equipe[curseur[1]].qui if curseur[0] == EQUIPE else personne)
	elif _touche_barre(event) >= 0 and avec_equipement():        # 1 à 4 sur un objet du sac : son accès rapide (encore une fois : retiré).
		var p = Sac.contenu.pile_a(curseur[1]) if curseur[0] == BAS else null
		if p != null:
			var k := _touche_barre(event)
			if BarreRapide.id_a(k) == str(p["id"]):
				BarreRapide.vider(k)
				_dire("%s : plus d'accès rapide." % CatalogueObjets.nom(str(p["id"])))
			else:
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

# Une case de la grille : un carré aux coins arrondis, l'icône de l'objet, son nombre en bas à droite, un cadre doré si choisie.
class CaseDessinee:
	extends Control

	static var _halos := {}       # Une texture radiale partagée par qualité (clé -> GradientTexture2D).

	var icone: TextureRect        # L'icône de l'objet.
	var nombre: Label             # Le nombre (si plus d'un).
	var choisie := false          # Vrai = le cadre doré (curseur ou survol).
	var nom_vide := ""            # (emplacement du héros) son nom, écrit en pâle quand il est vide : « Tête ».
	var vide := true              # Vrai si la case est vide.
	var raccourci := 0            # Son numéro d'accès rapide (1 à 4), écrit dans un coin. 0 = aucun.
	var marque: Label             # Ce numéro.
	var qualite := ""             # La qualité de l'objet montré ("" si aucune).

	func _init() -> void:
		custom_minimum_size = Vector2(FenetreInventaire.TAILLE_CASE, FenetreInventaire.TAILLE_CASE)
		mouse_filter = Control.MOUSE_FILTER_IGNORE               # (la fenêtre trouve elle-même la case sous la souris)
		icone = TextureRect.new()                                # L'icône, 32 x 32 au milieu.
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
		marque = Label.new()                                     # Le numéro d'accès rapide, en haut à gauche : noir sur or.
		marque.add_theme_color_override("font_color", Color(0.1, 0.07, 0.05))
		marque.add_theme_font_size_override("font_size", 10)
		var fond := StyleBoxFlat.new()
		fond.bg_color = FenetreInventaire.OR
		fond.content_margin_left = 3
		fond.content_margin_right = 3
		fond.content_margin_top = -2
		fond.content_margin_bottom = -2
		marque.add_theme_stylebox_override("normal", fond)
		marque.mouse_filter = Control.MOUSE_FILTER_IGNORE
		marque.visible = false
		add_child(marque)
		resized.connect(_ranger)                                 # L'icône reste au milieu, le nombre dans son coin.
		_ranger()

	# Place l'icône au milieu et le nombre en bas à droite.
	func _ranger() -> void:
		var taille := size.max(custom_minimum_size)
		icone.position = ((taille - Vector2(32, 32)) / 2.0).floor()
		nombre.position = taille - nombre.size + Vector2(-2, 2)

	# Montre une pile (ou rien), et le cadre doré si la case est choisie.
	func montrer(p: Variant, est_choisie: bool) -> void:
		choisie = est_choisie
		icone.texture = CatalogueObjets.icone(p["id"]) if p != null else null
		vide = p == null
		qualite = CatalogueObjets.qualite(str(p["id"])) if p != null else ""   # La qualité ("" si vide ou non-équipement).
		marque.visible = raccourci > 0                           # Son accès rapide.
		marque.text = str(raccourci)
		nombre.text = str(p["n"]) if p != null and int(p["n"]) > 1 else ""
		nombre.reset_size()
		_ranger()
		queue_redraw()

	# Le halo radial partagé pour cette qualité (null si aucune).
	static func _halo_de(q: String) -> GradientTexture2D:
		if q == "" or not CatalogueObjets.QUALITES.has(q):       # Pas de qualité :
			return null                                          #   pas de halo.
		if _halos.has(q):                                        # Déjà fabriqué :
			return _halos[q]                                     #   on réutilise le même.
		var c: Color = CatalogueObjets.QUALITES[q]["couleur"]    # La couleur de la qualité.
		var g := Gradient.new()                                  # Dégradé radial : fort au centre, nul au bord.
		g.offsets = PackedFloat32Array([0.0, 0.7, 1.0])
		g.colors = PackedColorArray([Color(c.r, c.g, c.b, 0.53), Color(c.r, c.g, c.b, 0.13), Color(c.r, c.g, c.b, 0.0)])
		var t := GradientTexture2D.new()                         # Texture radiale partagée par toutes les cases de cette qualité.
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 1.0)                            # Jusqu'aux coins : la couleur remplit la case (maquette B du 10/12).
		t.width = 32
		t.height = 32
		_halos[q] = t                                            # Gardée pour les autres cases.
		return t

	# Le fond de la case et son cadre.
	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_style_box(FenetreInventaire.style_carte(false, choisie), r)         # Violet sombre, coins arrondis ; bord doré si elle est choisie.
		var halo := _halo_de(qualite)                                            # Le fond teinté de la qualité, derrière l'icône.
		if halo != null:
			draw_texture_rect(halo, r.grow(-2.0), false)                         # Toute la case, sans toucher le bord.
		if vide and nom_vide != "":                                              # Un emplacement vide : son nom, en pâle, au milieu.
			var police := get_theme_default_font()
			var t := Reglages.police(6)
			var lignes: PackedStringArray = [nom_vide]
			if police.get_string_size(nom_vide, HORIZONTAL_ALIGNMENT_LEFT, -1, t).x > size.x - 2:
				lignes = nom_vide.split(" ")                                     # Trop long (« Main gauche ») : un mot par ligne.
			for k in lignes.size():                                              # Chaque ligne, centrée.
				var largeur := police.get_string_size(lignes[k], HORIZONTAL_ALIGNMENT_LEFT, -1, t).x
				var y := size.y / 2.0 + t / 3.0 + (k - (lignes.size() - 1) / 2.0) * t
				draw_string(police, Vector2((size.x - largeur) / 2.0, y), lignes[k], HORIZONTAL_ALIGNMENT_LEFT, -1, t, FenetreInventaire.PALE)


# ------------------------------------------------------------------ UNE PLAQUE (Force, Défense, Esprit)

# Une plaque : l'icône, le chiffre et le nom. Cadre doré si elle est choisie (la fiche explique alors ce point).
class Plaque:
	extends PanelContainer

	var chiffre: Label            # « 7 ».
	var nom: Label                # « Force ».

	func _init(texte: String, image: Texture2D) -> void:
		size_flags_horizontal = Control.SIZE_EXPAND_FILL         # (les 3 ont la même largeur)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var col := VBoxContainer.new()                           # L'icône, le chiffre dessous, puis le nom (maquette B).
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_theme_constant_override("separation", -4)
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(col)
		var icone := TextureRect.new()
		icone.texture = image
		icone.custom_minimum_size = Vector2(20, 20)
		icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(icone)
		chiffre = Label.new()
		nom = Label.new()
		nom.text = texte
		nom.add_theme_color_override("font_color", StyleMenu.TEXTE_PALE)
		for l in [chiffre, nom]:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			col.add_child(l)

	# Les polices (taille du texte).
	func appliquer_taille() -> void:
		chiffre.add_theme_font_size_override("font_size", Reglages.police(10))
		nom.add_theme_font_size_override("font_size", Reglages.police(6))
		var avant := chiffre.text                                # Sauve le texte actuel pour mesurer la hauteur avec « → ».
		chiffre.text = "0 → 0"                                   # Texte témoin contenant la flèche (1 px plus haute).
		chiffre.custom_minimum_size.y = chiffre.get_minimum_size().y   # Réserve toujours cette hauteur pour ne pas faire bouger la mise en page.
		chiffre.text = avant                                     # Remet le texte d'origine.

	# Le chiffre (« 6 → 10 » en vert ou en rouge si l'objet choisi le change), et le cadre doré si elle est choisie.
	func montrer(valeur: int, choisie: bool, ecart := 0) -> void:
		chiffre.text = str(valeur) if ecart == 0 else "%d → %d" % [valeur, valeur + ecart]
		chiffre.add_theme_color_override("font_color", StyleMenu.TEXTE if ecart == 0 else FenetreInventaire.VERT if ecart > 0 else FenetreInventaire.ROUGE)
		add_theme_stylebox_override("panel", FenetreInventaire.style_carte(choisie, choisie))


# La 4e plaque « Élément » : 1 élément = icône + nom coloré + « Élément » ; plusieurs = icônes côte à côte sans nom.
class PlaqueElement:
	extends PanelContainer

	var zone_icones: HBoxContainer   # Conteneur des icônes (1 grande ou plusieurs côte à côte).
	var nom_element: Label           # Nom de l'élément (affiché seulement s'il n'y en a qu'un).
	var titre: Label                 # « Élément » dessous.
	var _derniers: Array = []        # Derniers éléments affichés (évite de recréer les icônes à chaque image).

	func _init() -> void:
		size_flags_horizontal = Control.SIZE_EXPAND_FILL         # Même largeur que les 3 autres plaques.
		clip_contents = true                                     # Ne déborde jamais de la plaque.
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var col := VBoxContainer.new()
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_theme_constant_override("separation", -4)
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(col)
		zone_icones = HBoxContainer.new()                        # Ligne centrée pour l'icône ou les icônes.
		zone_icones.alignment = BoxContainer.ALIGNMENT_CENTER
		zone_icones.add_theme_constant_override("separation", 2)
		zone_icones.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(zone_icones)
		nom_element = Label.new()
		nom_element.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(nom_element)
		titre = Label.new()
		titre.text = "Élément"
		titre.add_theme_color_override("font_color", StyleMenu.TEXTE_PALE)
		titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(titre)

	# Les polices (taille du texte).
	func appliquer_taille() -> void:
		nom_element.add_theme_font_size_override("font_size", Reglages.police(10))
		titre.add_theme_font_size_override("font_size", Reglages.police(6))
		var avant := nom_element.text                            # Garde la même hauteur que les autres plaques.
		nom_element.text = "0 → 0"
		nom_element.custom_minimum_size.y = nom_element.get_minimum_size().y
		nom_element.text = avant

	# Met à jour les icônes, le nom (si un seul) et le cadre doré.
	func montrer(elems: Array, choisie: bool) -> void:
		add_theme_stylebox_override("panel", FenetreInventaire.style_carte(choisie, choisie))
		if _derniers == elems:
			return                                               # Même liste : ne recrée pas les icônes.
		_derniers = elems.duplicate()
		for enfant in zone_icones.get_children():
			zone_icones.remove_child(enfant)                     # Retire tout de suite pour que get_child() soit à jour.
			enfant.queue_free()
		var unique := elems.size() == 1                          # Un seul élément -> icône 20x20 et nom coloré.
		var cote := 20.0 if unique else (16.0 if elems.size() <= 3 else 12.0)
		for e in elems:
			var ic := TextureRect.new()
			ic.texture = load(Elements.ICONE[e])
			ic.custom_minimum_size = Vector2(cote, cote)
			ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			zone_icones.add_child(ic)
		nom_element.visible = unique
		if unique:
			nom_element.text = elems[0]
			nom_element.add_theme_color_override("font_color", Elements.COULEUR.get(elems[0], StyleMenu.TEXTE))


# ------------------------------------------------------------------ UNE CARTE DE L'ÉQUIPE

# Une personne de l'équipe : son dessin, son nom (★ si c'est le chef), son niveau et sa vie. Ou une place libre.
class CarteMembre:
	extends PanelContainer

	const HAUTEUR_DESSIN := 52    # La hauteur du portrait (la personne entière).

	var qui := ""                 # "" = le héros, sinon le nom du compagnon.
	var portrait: Control         # La fenêtre du portrait.
	var textes: Array[Label] = [] # Le nom, puis le niveau et la vie.
	var serree := false           # Vrai = équipe complète : niveau et vie sur une seule ligne.
	var place_libre := false      # Vrai = une place encore libre : bord en pointillés.

	func _init(nom_personne: String, libre := false) -> void:
		qui = nom_personne
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		place_libre = libre
		custom_minimum_size.x = 87
		add_theme_stylebox_override("panel", FenetreInventaire.style_carte(false, false))
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", -4)
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(col)
		if not libre:                                            # Le portrait.
			portrait = Control.new()
			portrait.custom_minimum_size.y = HAUTEUR_DESSIN
			portrait.clip_contents = true
			portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
			col.add_child(portrait)
		for i in (1 if libre else 2):                            # Les textes, au milieu.
			var l := Label.new()
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			col.add_child(l)
			textes.append(l)
		if libre:
			textes[0].text = "Place libre"
			textes[0].add_theme_color_override("font_color", FenetreInventaire.PALE)
			custom_minimum_size.y = 33
			add_theme_stylebox_override("panel", StyleBoxEmpty.new())
		appliquer_taille()

	# Une place libre : un bord en pointillés.
	func _draw() -> void:
		if place_libre:
			var coins := [Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y), Vector2.ZERO]
			for k in 4:
				draw_dashed_line(coins[k], coins[k + 1], FenetreInventaire.BORD, 1.0, 4.0)

	# Pose le dessin de la personne entière dans le portrait (sa taille dans le jeu).
	func dessiner_personne(fenetre: FenetreInventaire) -> void:
		var a := fenetre.nouvelle_apparence(qui)
		portrait.add_child(a)
		portrait.resized.connect(func(): a.position = Vector2(floorf(portrait.size.x / 2.0), HAUTEUR_DESSIN - 14))

	# Les polices (taille du texte).
	func appliquer_taille() -> void:
		textes[0].add_theme_font_size_override("font_size", Reglages.police(6 if place_libre else 8))
		if textes.size() > 1:
			textes[1].add_theme_font_size_override("font_size", Reglages.police(6))
			textes[1].add_theme_constant_override("line_spacing", -3)

	# Ses chiffres ; cadre doré si elle est montrée, plus vif si le curseur est dessus.
	func montrer(niveau: int, pv: int, pv_max: int, montree: bool, choisie: bool) -> void:
		textes[0].text = Equipe.nom(qui) + (" ★" if Equipe.chef == qui else "")
		textes[0].add_theme_color_override("font_color", FenetreInventaire.OR if montree else StyleMenu.TEXTE)
		textes[1].text = ("Nv %d · %d / %d" if serree else "Nv %d\nVie %d / %d") % [niveau, pv, pv_max]
		add_theme_stylebox_override("panel", FenetreInventaire.style_carte(montree, choisie, Equipe.est_invite(qui)))
