# menu_depart.gd : le MENU DE DÉPART (menu principal), affiché au lancement du jeu,
# et AUSSI le MENU PAUSE du jeu (touche Échap, en jeu seulement) : les deux partagent les mêmes pages.
#
# Au lancement : paysage vivant plein écran sans grande boîte (titre ODYSSEY, choix en texte avec petite flèche,
# petit « Développeur » dans un coin) piloté par PaysagesMenu et PaysageVivant.
# Les sous-pages (Nouvelle partie, Charger, Réglages, Développeur…) et la Pause restent lisibles par-dessus.

class_name MenuDepart   # Utilisable partout sous le nom "MenuDepart".
extends CanvasLayer     # Une couche d'affichage, au-dessus de tout le reste.

signal choisi(id: String)   # Le joueur a choisi : "continuer", "nouvelle:2", "charger:1", "village", "valcreux", "quitter"...

const MODE_DEVELOPPEUR := true                          # VERSION DE DÉVELOPPEMENT : petit bouton « Développeur » visible en bas.
const SCENE := "res://jeu/interface/menu_depart.tscn"   # (pour ouvrir le menu pause)
const CartePartie := preload("res://jeu/interface/carte_partie.gd")   # (évite d'attendre le scan de l'éditeur)
const PaysagesMenu := preload("res://jeu/interface/paysages_menu.gd")   # Tableau et choix des paysages du menu.
const PaysageVivant := preload("res://jeu/interface/paysage_vivant.gd")   # Constructeur des décors vivants.

const OR := StyleMenu.BORD_OR                           # Le doré des bordures.
const OR_CLAIR := StyleMenu.OR                          # Le doré des titres et du choix en cours.
const FOND := StyleMenu.FOND                            # Le fond sombre du cadre.
const TEXTE := StyleMenu.TEXTE                          # Le texte normal (crème).
const TEXTE_PALE := StyleMenu.TEXTE_PALE                # Le texte secondaire (aide, « bientôt »).
const IMAGE_FOND := preload("res://assets/graphismes/menu/fond_menu_valcreux.png")   # Aperçu du zoom dans Réglages.

const TAILLE_TITRE := 22                                # Taille de base du grand titre des sous-pages / pause.
const TAILLE_SOUS_TITRE := 10                           # Taille de base du sous-titre de la page.
const TAILLE_BOUTON := 11                               # Taille de base des choix et noms de réglages (14 px en « normal »).
const TAILLE_VALEUR := 10                               # Taille de base des valeurs et boutons − / + à droite.
const TAILLE_ACCUEIL_TITRE := 40                        # Taille de base du grand « ODYSSEY » sur le paysage vivant.
const TAILLE_ACCUEIL_CHOIX := 13                        # Taille de base des choix texte sur le paysage vivant.
const TAILLE_ACCUEIL_DEV := 9                           # Taille du petit « Développeur » en bas.

# Les choix de la page Développeur : [nom du choix, texte affiché].
const CHOIX_DEVELOPPEUR := [
	["village", "Village d'essai"],                   # Les bacs à sable.
	["valcreux", "Valcreux (libre)"],                 # Le vrai jeu, sans histoire.
	["etapes", "Aller à une étape de l'histoire"],    # (Une page : la liste des étapes.)
]
# Les choix du MENU PAUSE : [nom du choix, texte affiché].
const CHOIX_PAUSE := [
	["reprendre", "Reprendre"],                       # Revenir au jeu.
	["sauvegarder", "Sauvegarder"],                   # (Une page : les 3 emplacements.)
	["journal", "Journal de quêtes"],                 # Le journal (touche J).
	["reglages", "Réglages"],                         # (Une page : taille du texte, zoom, son.)
	["menu_principal", "Retour au menu principal"],   # Quitter la partie (avec confirmation).
]
const ETAPES_HISTOIRE := []                             # Étapes d'histoire disponibles directement (bientôt).
const PAGES_CARTES := ["nouvelle", "charger", "effacer", "sauvegarder"]   # Pages qui montrent les 3 parties en grandes cartes.
const ORDRE_ZOOMS := ["tres_proche", "proche", "normal", "large", "tres_large", "immense"]   # Les 6 zooms, du plus proche au plus large.
const NOMS_ZOOMS := {                                   # Leurs noms affichés dans le menu Réglages.
	"tres_proche": "Très proche",
	"proche": "Proche",
	"normal": "Normal",
	"large": "Large",
	"tres_large": "Très large",
	"immense": "Immense",
}

var mode := "depart"                                    # "depart" (menu principal, au lancement) ou "pause" (Échap en jeu).
var page := "principal"                                 # Page affichée : "principal", "developpeur", "etapes", "reglages"...
var page_avant := ""                                    # La page d'où vient la question « confirmer ».
var question := ""                                      # La question de la page « confirmer ».
var a_confirmer := ""                                   # Action exécutée si on répond « Oui ».
var message := ""                                       # Message affiché sous le titre ("" = aucun).
var fermer_apres_sauvegarde := false                    # Vrai (autel) : le menu se ferme dès la sauvegarde faite.
var _pause_avant := false                               # (pause) État de pause avant l'ouverture du menu.
var choix := 0                                          # Indice du choix en surbrillance dans la page.
var entrees: Array = []                                 # Les choix de la page affichée : [{id, texte, actif}, ...].
var boutons: Array[Button] = []                         # Un bouton par choix (même ordre que "entrees").
var paysage_config := {}                                # Configuration du paysage vivant (remplie au départ).
var echelle_cartes := 1.0                               # Taille des grandes cartes des parties.
var echelle_titre := 1.0                                # Échelle éventuelle du titre sur les sous-pages.
var _lignes_compactes := false                          # Vrai quand on serre les marges verticales des lignes.
var ajustement := 1.0                                   # Réduction commune si une sous-page déborde de l'écran.

var noir: ColorRect                                     # Fond très sombre sous le décor.
var fond_viewport: SubViewport                          # Sous-viewport isolé qui rend le paysage vivant 640x360.
var paysage_vivant: PaysageVivant                       # Le décor vivant animé derrière le menu.
var fond_decor: TextureRect                             # Affiche la texture du paysage en plein écran sans bandes noires.
var voile: ColorRect                                    # Voile sombre (pause ou sous-pages ; transparent sur l'accueil).

var accueil_conteneur: Control                          # Interface épurée du menu principal (sans grande boîte).
var accueil_ombre: TextureRect                          # Dégradé doux sous le titre et les choix (aucun bord).
var accueil_grad: GradientTexture2D                     # Texture du dégradé orientée selon la place du menu.
var accueil_titre: Label                                # Grand titre « ODYSSEY » sur le paysage.
var accueil_triangle: Label                             # Petit triangle « ▸ » devant le choix actif.
var accueil_pile: VBoxContainer                         # Liste verticale des choix en texte simple.
var bouton_dev: Button                                  # Petit bouton discret « Développeur » dans un coin.

var titre: Label                                        # « ODYSSEY » / « PAUSE » sur les sous-pages et en pause.
var sous_titre: Label                                   # Nom de la sous-page, question ou lieu/heure en pause.
var cadre: PanelContainer                               # Cadre sombre à bord doré des sous-pages et de la pause.
var cadre_vbox: VBoxContainer                           # Conteneur vertical principal dans le cadre.
var corps: HBoxContainer                                # Colonne gauche (liste) + droite (aperçu sur Réglages).
var colonne_gauche: VBoxContainer                       # Zone défilante + séparateur + « Retour » fixe dessous.
var scroll_liste: ScrollContainer                       # Boîte défilante si une liste devient plus haute que l'écran.
var liste: VBoxContainer                                # Liste des choix des sous-pages et de la pause.
var separateur_retour: ColorRect                        # Trait discret au-dessus de « Retour ».
var zone_retour: VBoxContainer                          # Pied fixe en bas pour « Retour ».
var apercu: PanelContainer                              # Panneau droit de Réglages (aperçu zoom et texte).
var rangee_cartes: HBoxContainer                        # Les 3 grandes cartes côte à côte.
var colonne: VBoxContainer                              # Colonne centrée (titre + sous-titre + cadre).
var centre: CenterContainer                             # Boîte qui centre la colonne sur les sous-pages / pause.
var aide: Label                                         # Aide clavier en bas de l'écran (sous-pages et pause).

var _lignes_reglages := {}                              # Références vers les contrôles internes des lignes de réglages.
var _apercu_titre: Label                                # Titre « Aperçu ».
var _apercu_detail: Label                               # Cran actif du zoom.
var _apercu_boite_carte: Control                        # Fenêtre rognée de l'aperçu du zoom.
var _apercu_image: TextureRect                          # Vignette agrandie selon le zoom.
var _apercu_cases: Label                                # Indication du champ visible en cases.
var _apercu_boite_texte: PanelContainer                 # Encadré d'aperçu des tailles de texte.
var _apercu_exemple_dialogues: Label                    # Exemple de texte de dialogue.
var _apercu_exemple_menus: Label                        # Exemple de texte de menu.


# Ouvre le MENU PAUSE par-dessus le jeu (le jeu s'arrête derrière). page_depart : "principal" ou "sauvegarder" (autel).
static func ouvrir_pause(parent: Node, page_depart := "principal") -> MenuDepart:
	for deja in parent.get_tree().get_nodes_in_group("menu_pause"):   # Déjà ouvert : on garde celui-là...
		if not deja.is_queued_for_deletion():           # ... sauf s'il est en train de se fermer.
			return deja
	var m: MenuDepart = load(SCENE).instantiate()       # Le menu...
	m.mode = "pause"                                    # ... en mode pause...
	m.fermer_apres_sauvegarde = page_depart == "sauvegarder"   # (depuis un autel : il se ferme après la sauvegarde)
	parent.add_child(m)                                 # ... affiché...
	if page_depart != "principal":                      # ... sur la bonne page.
		m.afficher_page(page_depart)
	return m


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS             # Marche même quand le jeu est en pause.
	if mode == "pause":                                 # MENU PAUSE :
		layer = 105                                     #   au-dessus des cœurs (100), sous le journal (110) et la sauvegarde (120).
		add_to_group("menu_pause")                      #   retrouvé par F1 / F2 et tests.
		_pause_avant = get_tree().paused                #   retient l'état de pause précédent.
		get_tree().paused = true                        #   met le jeu en pause derrière.
		_montrer_affichage_du_jeu(false)                #   cache cœurs, nom du lieu, tâches et objectifs.
	else:                                               # MENU DE DÉPART :
		layer = 80                                      #   au-dessus du jeu (et sous le fondu noir).
		add_to_group("menu_depart")                     #   permet à Sons de jouer le thème du menu.
		if paysage_config.is_empty():                   #   choisit le paysage vivant selon la sauvegarde :
			paysage_config = PaysagesMenu.choisir_ecran()
	_construire_ecran()                                 # Fabrique tous les nœuds de l'écran.
	afficher_page(page)                                 # Affiche la page de départ (principal par défaut).
	Reglages.taille_texte_changee.connect(_appliquer_tailles)   # Suit les changements de taille de texte.
	Reglages.zoom_change.connect(_appliquer_tailles.call_deferred)   # Suit les changements de zoom.
	get_viewport().size_changed.connect(_appliquer_tailles.call_deferred)   # Suit les changements de fenêtre.


# Vrai quand on affiche l'accueil épuré sur le paysage vivant (sans grande boîte).
func _est_accueil_paysage() -> bool:
	return mode == "depart" and page == "principal"


# ------------------------------------------------------------------ CONSTRUCTION DE L'ÉCRAN

# Fabrique le fond vivant (en mode départ), le voile, l'interface d'accueil sans boîte et le cadre des sous-pages.
func _construire_ecran() -> void:
	noir = ColorRect.new()                              # Fond sombre derrière le paysage.
	noir.color = StyleMenu.NOIR
	noir.set_anchors_preset(Control.PRESET_FULL_RECT)
	noir.mouse_filter = Control.MOUSE_FILTER_IGNORE
	noir.visible = mode == "depart"
	add_child(noir)

	if mode == "depart":                                # Paysage vivant isolé dans un SubViewport 640x360 :
		fond_viewport = SubViewport.new()
		fond_viewport.size = Vector2i(640, 360)
		fond_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		fond_viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		fond_viewport.handle_input_locally = false      # Laisse F1..F12 et les clics au menu et à jeu.gd.
		add_child(fond_viewport)
		paysage_vivant = PaysageVivant.new()
		paysage_vivant.preparer(paysage_config)
		fond_viewport.add_child(paysage_vivant)
		fond_decor = TextureRect.new()                  # Affiche la vue 640x360 en couvrant tout l'écran sans bande noire.
		fond_decor.texture = fond_viewport.get_texture()
		fond_decor.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		fond_decor.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		fond_decor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		fond_decor.set_anchors_preset(Control.PRESET_FULL_RECT)
		fond_decor.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(fond_decor)

	voile = ColorRect.new()                             # Voile sombre (pause ou sous-pages ; transparent sur l'accueil).
	voile.color = StyleMenu.VOILE if mode == "pause" else Color(0, 0, 0, 0)
	voile.mouse_filter = Control.MOUSE_FILTER_STOP if mode == "pause" else Control.MOUSE_FILTER_IGNORE
	voile.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(voile)

	_construire_accueil()                               # Couche sans boîte pour la page principale du lancement.

	centre = CenterContainer.new()                      # Boîte qui centre la colonne des sous-pages et de la pause.
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centre)
	colonne = VBoxContainer.new()                       # Colonne : titre, sous-titre, cadre.
	colonne.alignment = BoxContainer.ALIGNMENT_CENTER
	colonne.mouse_filter = Control.MOUSE_FILTER_IGNORE
	centre.add_child(colonne)
	titre = StyleMenu.titre("PAUSE" if mode == "pause" else "ODYSSEY", TAILLE_TITRE, OR_CLAIR)
	colonne.add_child(titre)
	sous_titre = _texte("", TEXTE_PALE)
	colonne.add_child(sous_titre)
	cadre = PanelContainer.new()
	cadre.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	colonne.add_child(cadre)
	cadre_vbox = VBoxContainer.new()
	cadre_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cadre.add_child(cadre_vbox)
	corps = HBoxContainer.new()
	corps.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cadre_vbox.add_child(corps)
	colonne_gauche = VBoxContainer.new()
	colonne_gauche.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	colonne_gauche.size_flags_vertical = Control.SIZE_EXPAND_FILL
	corps.add_child(colonne_gauche)
	scroll_liste = ScrollContainer.new()
	scroll_liste.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll_liste.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll_liste.follow_focus = false
	scroll_liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_liste.size_flags_vertical = Control.SIZE_EXPAND_FILL
	colonne_gauche.add_child(scroll_liste)
	liste = VBoxContainer.new()
	liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	liste.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll_liste.add_child(liste)
	separateur_retour = ColorRect.new()
	separateur_retour.color = StyleMenu.BORD
	separateur_retour.custom_minimum_size.y = 1.0
	separateur_retour.visible = false
	colonne_gauche.add_child(separateur_retour)
	zone_retour = VBoxContainer.new()
	zone_retour.visible = false
	colonne_gauche.add_child(zone_retour)
	_construire_apercu()
	var touches_dev := "        F1 Valcreux    F2 village d'essai    F12 +2 h" if MODE_DEVELOPPEUR else ""
	aide = _texte(("↑ ↓ choisir    Entrée valider    Échap reprendre" if mode == "pause" else "↑ ↓ choisir    Entrée valider    Retour revenir") + touches_dev + "        " + texte_version(), TEXTE_PALE)
	aide.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	aide.grow_vertical = Control.GROW_DIRECTION_BEGIN
	aide.offset_bottom = -6
	add_child(aide)


# Fabrique les éléments de l'écran d'accueil épuré : ombre douce, grand titre, petite flèche, pile de choix et petit Développeur.
func _construire_accueil() -> void:
	accueil_conteneur = Control.new()
	accueil_conteneur.set_anchors_preset(Control.PRESET_FULL_RECT)
	accueil_conteneur.mouse_filter = Control.MOUSE_FILTER_IGNORE
	accueil_conteneur.visible = false
	add_child(accueil_conteneur)

	accueil_ombre = TextureRect.new()                   # Ombre dégradée douce sans aucun cadre ni bord.
	accueil_ombre.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	accueil_ombre.stretch_mode = TextureRect.STRETCH_SCALE
	accueil_ombre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(0.02, 0.02, 0.05, 0.65), Color(0.02, 0.02, 0.05, 0.0)])
	accueil_grad = GradientTexture2D.new()
	accueil_grad.gradient = grad
	accueil_grad.width = 128
	accueil_grad.height = 128
	accueil_ombre.texture = accueil_grad
	accueil_conteneur.add_child(accueil_ombre)

	accueil_titre = StyleMenu.titre("ODYSSEY", TAILLE_ACCUEIL_TITRE, OR_CLAIR)
	accueil_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	accueil_titre.add_theme_color_override("font_outline_color", StyleMenu.NOIR)
	accueil_titre.add_theme_constant_override("outline_size", 4)
	accueil_titre.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.88))
	accueil_titre.add_theme_constant_override("shadow_offset_x", 2)
	accueil_titre.add_theme_constant_override("shadow_offset_y", 2)
	accueil_conteneur.add_child(accueil_titre)

	accueil_triangle = StyleMenu.texte("▸", TAILLE_ACCUEIL_CHOIX, StyleMenu.OR_VIF)   # Petite flèche à gauche du choix actif.
	accueil_triangle.add_theme_color_override("font_outline_color", StyleMenu.NOIR)
	accueil_triangle.add_theme_constant_override("outline_size", 3)
	accueil_triangle.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	accueil_triangle.add_theme_constant_override("shadow_offset_x", 1)
	accueil_triangle.add_theme_constant_override("shadow_offset_y", 2)
	accueil_conteneur.add_child(accueil_triangle)

	accueil_pile = VBoxContainer.new()                  # Choix alignés en texte simple.
	accueil_pile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	accueil_pile.add_theme_constant_override("separation", 4)
	accueil_conteneur.add_child(accueil_pile)


# Reconstruit le paysage vivant (appelé si la dernière sauvegarde vient d'être effacée).
func _rafraichir_paysage() -> void:
	if mode != "depart" or not is_instance_valid(fond_viewport):
		return
	paysage_config = PaysagesMenu.choisir_ecran()
	if is_instance_valid(paysage_vivant):
		fond_viewport.remove_child(paysage_vivant)
		paysage_vivant.queue_free()
	paysage_vivant = PaysageVivant.new()
	paysage_vivant.preparer(paysage_config)
	fond_viewport.add_child(paysage_vivant)


# Fabrique le panneau d'aperçu de droite (maquette A : zoom et taille du texte).
func _construire_apercu() -> void:
	apercu = PanelContainer.new()
	apercu.visible = false
	apercu.clip_contents = true
	apercu.add_theme_stylebox_override("panel", StyleMenu.carte(false, false, 6.0))
	corps.add_child(apercu)
	var pile := VBoxContainer.new()
	pile.add_theme_constant_override("separation", 4)
	apercu.add_child(pile)
	var entete := HBoxContainer.new()
	pile.add_child(entete)
	_apercu_titre = _texte("Aperçu", OR_CLAIR)
	_apercu_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_apercu_titre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	entete.add_child(_apercu_titre)
	_apercu_detail = _texte("", TEXTE_PALE)
	_apercu_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	entete.add_child(_apercu_detail)
	_apercu_boite_carte = Control.new()
	_apercu_boite_carte.clip_contents = true
	_apercu_boite_carte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apercu_boite_carte.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_apercu_boite_carte.resized.connect(_recaler_pivot_apercu)
	pile.add_child(_apercu_boite_carte)
	var fond_noir := ColorRect.new()
	fond_noir.color = StyleMenu.NOIR
	fond_noir.set_anchors_preset(Control.PRESET_FULL_RECT)
	fond_noir.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apercu_boite_carte.add_child(fond_noir)
	_apercu_image = TextureRect.new()
	_apercu_image.texture = IMAGE_FOND
	_apercu_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_apercu_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_apercu_image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_apercu_image.set_anchors_preset(Control.PRESET_FULL_RECT)
	_apercu_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apercu_boite_carte.add_child(_apercu_image)
	var pastille_cases := PanelContainer.new()
	pastille_cases.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pastille_cases.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	pastille_cases.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	pastille_cases.grow_vertical = Control.GROW_DIRECTION_BEGIN
	pastille_cases.offset_right = -3.0
	pastille_cases.offset_bottom = -3.0
	pastille_cases.add_theme_stylebox_override("panel", StyleMenu.boite(StyleMenu.FOND, StyleMenu.BORD, 1, 2.0))
	_apercu_boite_carte.add_child(pastille_cases)
	_apercu_cases = _texte("", TEXTE)
	pastille_cases.add_child(_apercu_cases)
	_apercu_boite_texte = PanelContainer.new()
	_apercu_boite_texte.clip_contents = true
	_apercu_boite_texte.add_theme_stylebox_override("panel", StyleMenu.boite(StyleMenu.NOIR, StyleMenu.BORD, 1, 4.0))
	pile.add_child(_apercu_boite_texte)
	var pile_texte := VBoxContainer.new()
	pile_texte.add_theme_constant_override("separation", 2)
	_apercu_boite_texte.add_child(pile_texte)
	_apercu_exemple_dialogues = _texte("Dialogues : Normal", TEXTE)
	_apercu_exemple_dialogues.clip_text = true
	_apercu_exemple_dialogues.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	pile_texte.add_child(_apercu_exemple_dialogues)
	_apercu_exemple_menus = _texte("Menus : Normal", TEXTE_PALE)
	_apercu_exemple_menus.clip_text = true
	_apercu_exemple_menus.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	pile_texte.add_child(_apercu_exemple_menus)


# La version du jeu, lue dans VERSION.txt : « v0.1.3 (mise à jour 48) ».
static func texte_version(chemin := "res://VERSION.txt") -> String:
	var lignes := FileAccess.get_file_as_string(chemin).split("\n")
	var valeurs := {}
	for ligne in lignes:
		var morceaux := ligne.strip_edges().split("=", true, 1)
		if morceaux.size() == 2:
			valeurs[morceaux[0]] = morceaux[1]
	if not valeurs.has("jeu"):
		return ""
	return "v%s (mise à jour %s)" % [valeurs["jeu"], valeurs.get("maj", "?")]


# Un texte centré en police lisible, avec un contour sombre.
func _texte(contenu: String, couleur: Color) -> Label:
	var etiquette := Label.new()
	etiquette.text = contenu
	etiquette.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiquette.add_theme_color_override("font_color", couleur)
	etiquette.add_theme_color_override("font_outline_color", StyleMenu.NOIR)
	etiquette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return etiquette


# Vrai si la page affichée montre les 3 parties en grandes cartes côte à côte.
func _est_page_cartes() -> bool:
	return page in PAGES_CARTES


# ------------------------------------------------------------------ LES PAGES

# Affiche une page ("principal", "developpeur", "etapes", "reglages", "affichage", "son", "nouvelle", "charger", "effacer", "sauvegarder", "confirmer").
func afficher_page(nom: String) -> void:
	page = nom
	message = ""
	entrees = _entrees_de_la_page()
	for b in boutons:
		if b.get_parent():
			b.get_parent().remove_child(b)
		b.queue_free()
	boutons.clear()
	bouton_dev = null
	_lignes_reglages.clear()
	if is_instance_valid(rangee_cartes):
		liste.remove_child(rangee_cartes)
		rangee_cartes.queue_free()
		rangee_cartes = null
	scroll_liste.scroll_vertical = 0

	var est_accueil := _est_accueil_paysage()
	accueil_conteneur.visible = est_accueil
	centre.visible = not est_accueil
	aide.visible = not est_accueil
	if mode == "depart":                                # Fond transparent sur l'accueil, léger voile sous les sous-pages :
		voile.color = Color(0, 0, 0, 0) if est_accueil else Color(StyleMenu.NOIR, 0.56)

	if est_accueil:                                     # Accueil sans grande boîte : choix texte simples + petit Développeur :
		for i in entrees.size():
			var id: String = entrees[i]["id"]
			var b := Button.new()
			b.text = str(entrees[i]["texte"])
			b.flat = true
			b.focus_mode = Control.FOCUS_NONE
			b.disabled = not entrees[i]["actif"]
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.mouse_entered.connect(_survol.bind(i))
			b.pressed.connect(activer.bind(i))
			if id == "developpeur":                     # Petit bouton discret dans le coin opposé :
				bouton_dev = b
				accueil_conteneur.add_child(b)
			else:                                       # Choix principal en colonne :
				accueil_pile.add_child(b)
			boutons.append(b)
	elif _est_page_cartes():                            # Page de parties : 3 grandes cartes côte à côte.
		apercu.visible = false
		separateur_retour.visible = false
		zone_retour.visible = false
		rangee_cartes = HBoxContainer.new()
		rangee_cartes.alignment = BoxContainer.ALIGNMENT_CENTER
		liste.add_child(rangee_cartes)
		for i in entrees.size():
			var b: Button
			if i < Sauvegarde.NB_EMPLACEMENTS:
				var c := CartePartie.new()
				var num := i + 1
				c.preparer(num, Sauvegarde.infos(num), page)
				b = c
				rangee_cartes.add_child(b)
			else:
				b = Button.new()
				b.alignment = HORIZONTAL_ALIGNMENT_CENTER
				b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				liste.add_child(b)
			b.focus_mode = Control.FOCUS_NONE
			b.disabled = not entrees[i]["actif"]
			b.mouse_entered.connect(_survol.bind(i))
			b.pressed.connect(activer.bind(i))
			boutons.append(b)
	else:                                               # Autres sous-pages et menu pause dans le cadre :
		apercu.visible = page == "reglages"
		var a_retour := entrees.any(func(e): return e["id"] == "retour")
		separateur_retour.visible = a_retour
		zone_retour.visible = a_retour
		for i in entrees.size():
			var id: String = entrees[i]["id"]
			var b := Button.new()
			b.focus_mode = Control.FOCUS_NONE
			b.disabled = not entrees[i]["actif"]
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.mouse_entered.connect(_survol.bind(i))
			b.pressed.connect(activer.bind(i))
			if _est_reglage(id):
				_construire_ligne_reglage(b, i, id)
			elif id in ["affichage", "son"] and page == "reglages":
				_construire_ligne_sous_page(b, entrees[i]["texte"])
			else:
				b.alignment = HORIZONTAL_ALIGNMENT_CENTER
			if a_retour and id == "retour":
				zone_retour.add_child(b)
			else:
				liste.add_child(b)
			boutons.append(b)
	choix = _choix_par_defaut()
	_maj_sous_titre()
	_appliquer_tailles()


# Construit l'intérieur d'une ligne de réglage : nom à gauche, curseur à crans (+ − / +) ou pastille Oui/Non à droite.
func _construire_ligne_reglage(b: Button, i: int, id: String) -> void:
	b.clip_contents = false
	var marge := MarginContainer.new()
	marge.set_anchors_preset(Control.PRESET_FULL_RECT)
	marge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(marge)
	var est_curseur := _est_curseur(id)
	var deux_lignes := false
	var boite: BoxContainer = VBoxContainer.new() if deux_lignes else HBoxContainer.new()
	boite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marge.add_child(boite)
	var nom := Label.new()
	nom.text = _nom_court_reglage(id)
	nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nom.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var info := {"boite": boite, "marge": marge, "nom": nom, "deux_lignes": deux_lignes}
	if est_curseur:
		var val := Label.new()
		val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		val.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		val.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var btn_moins := Button.new()
		btn_moins.text = "−"
		btn_moins.focus_mode = Control.FOCUS_NONE
		btn_moins.mouse_entered.connect(_survol.bind(i))
		btn_moins.pressed.connect(_pas_curseur.bind(i, -1))
		var curseur := StyleMenu.CurseurCrans.new()
		curseur.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		curseur.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		curseur.mouse_entered.connect(_survol.bind(i))
		curseur.cran_choisi.connect(_sur_cran_choisi.bind(i))
		var btn_plus := Button.new()
		btn_plus.text = "+"
		btn_plus.focus_mode = Control.FOCUS_NONE
		btn_plus.mouse_entered.connect(_survol.bind(i))
		btn_plus.pressed.connect(_pas_curseur.bind(i, 1))
		boite.add_child(nom)
		var droite := HBoxContainer.new()
		droite.mouse_filter = Control.MOUSE_FILTER_IGNORE
		droite.add_child(btn_moins)
		droite.add_child(curseur)
		droite.add_child(btn_plus)
		droite.add_child(val)
		boite.add_child(droite)
		info["droite"] = droite
		info["val"] = val
		info["btn_moins"] = btn_moins
		info["curseur"] = curseur
		info["btn_plus"] = btn_plus
	else:
		boite.add_child(nom)
		var pastille := Button.new()
		pastille.focus_mode = Control.FOCUS_NONE
		pastille.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pastille.mouse_entered.connect(_survol.bind(i))
		pastille.pressed.connect(activer.bind(i))
		boite.add_child(pastille)
		info["pastille"] = pastille
	_lignes_reglages[i] = info


# Construit une ligne de sous-page de réglages (« Affichage à l'écran › », « Son (volumes) › »).
func _construire_ligne_sous_page(b: Button, texte_nom: String) -> void:
	var marge := MarginContainer.new()
	marge.set_anchors_preset(Control.PRESET_FULL_RECT)
	marge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(marge)
	var boite := HBoxContainer.new()
	boite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marge.add_child(boite)
	var nom := Label.new()
	nom.text = texte_nom
	nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nom.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boite.add_child(nom)
	var fleche := Label.new()
	fleche.text = "›"
	fleche.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	fleche.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	fleche.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boite.add_child(fleche)
	_lignes_reglages[boutons.size()] = {"boite": boite, "marge": marge, "nom": nom, "fleche": fleche, "sous_page": true}


# Vrai si ce réglage utilise un curseur à crans.
func _est_curseur(id: String) -> bool:
	return id in ["taille_texte", "taille_menus", "zoom"] or id.begins_with("volume:")


# Nom affiché à gauche d'une ligne de réglage.
func _nom_court_reglage(id: String) -> String:
	match id:
		"taille_texte":
			return "Texte des dialogues"
		"taille_menus":
			return "Texte des menus"
		"zoom":
			return "Zoom de la caméra"
		"plein_ecran":
			return "Plein écran"
		"jauge_endurance":
			return "Endurance"
		"montrer_casque":
			return "Montrer le casque"
	if id.begins_with("volume:"):
		return id.trim_prefix("volume:")
	if id.begins_with("affichage:"):
		var quoi := id.trim_prefix("affichage:")
		return {"vie": "Vie", "pieces": "Pièces", "acces_rapide": "Accès rapide", "taches": "Tâches", "arme": "Arme en marchant"}.get(quoi, quoi)
	return id


# Renvoie [texte_valeur, est_active] pour la pastille d'un réglage à deux choix.
func _etat_pastille(id: String) -> Array:
	match id:
		"plein_ecran":
			return ["Oui" if Reglages.plein_ecran else "Non", Reglages.plein_ecran]
		"jauge_endurance":
			return ["Rond (héros)" if Reglages.jauge_endurance == "rond" else "Barre (vie)", Reglages.jauge_endurance == "barre"]
		"montrer_casque":
			return ["Oui" if Reglages.montrer_casque else "Non", Reglages.montrer_casque]
	if id.begins_with("affichage:"):
		var quoi := id.trim_prefix("affichage:")
		var val: String = Reglages.affichage.get(quoi, "auto")
		if quoi == "arme":
			return ["Visible" if val == "toujours" else "Cachée", val == "toujours"]
		return ["Toujours" if val == "toujours" else "Auto", val == "toujours"]
	return ["", false]


# Renvoie les crans utiles du zoom pour l'écran actuel.
func _crans_zoom_utiles() -> Array[String]:
	var taille := get_window().size
	if taille.x <= 0 or taille.y <= 0:
		taille = Vector2i(get_viewport().get_visible_rect().size)
	var vus := {}
	var facteurs: Array[int] = []
	for z in ORDRE_ZOOMS:
		var f := Reglages.facteur_image(Reglages.ZOOMS[z], taille)
		if not vus.has(f):
			vus[f] = z
			facteurs.append(f)
		elif z == Reglages.zoom:
			vus[f] = z
	var resultat: Array[String] = []
	for f in facteurs:
		resultat.append(vus[f])
	if resultat.size() <= 1:
		for z in ORDRE_ZOOMS:
			resultat.append(z)
		return resultat
	return resultat


# Renvoie [nb_crans, cran_actif, texte_valeur] pour un réglage à curseur.
func _etat_curseur(id: String) -> Array:
	if id == "taille_texte":
		var idx := maxi(0, Reglages.TAILLES_TEXTE.find(Reglages.taille_texte))
		return [Reglages.TAILLES_TEXTE.size(), idx, Reglages.NOMS_TAILLES_TEXTE[Reglages.taille_texte]]
	if id == "taille_menus":
		var idx := maxi(0, Reglages.TAILLES_TEXTE.find(Reglages.taille_menus))
		return [Reglages.TAILLES_TEXTE.size(), idx, Reglages.NOMS_TAILLES_TEXTE[Reglages.taille_menus]]
	if id == "zoom":
		var crans := _crans_zoom_utiles()
		var idx := maxi(0, crans.find(Reglages.zoom))
		return [crans.size(), idx, "%s (%d/%d)" % [NOMS_ZOOMS.get(Reglages.zoom, "Proche"), idx + 1, crans.size()]]
	if id.begins_with("volume:"):
		var nom_bus := id.trim_prefix("volume:")
		var dixiemes := clampi(roundi(Reglages.volumes[nom_bus] * 10.0), 0, 10)
		return [11, dixiemes, "%d %%" % (dixiemes * 10)]
	return [2, 0, ""]


# Clic sur − ou + d'un curseur.
func _pas_curseur(i: int, pas: int) -> void:
	if i < 0 or i >= entrees.size() or not entrees[i]["actif"]:
		return
	choix = i
	var id: String = entrees[i]["id"]
	var etat := _etat_curseur(id)
	var cible := clampi(int(etat[1]) + pas, 0, int(etat[0]) - 1)
	if cible != int(etat[1]):
		_sur_cran_choisi(i, cible)
		if id == "volume:Effets":
			Sons.jouer_effet("menu_valider")
		elif id == "volume:Voix":
			Sons.blip("Lysa")
	else:
		_maj_selection()


# Clic ou glissement sur un cran précis du curseur.
func _sur_cran_choisi(i: int, cran: int) -> void:
	if i < 0 or i >= entrees.size() or not entrees[i]["actif"]:
		return
	choix = i
	var id: String = entrees[i]["id"]
	if id == "taille_texte":
		var cible_t: String = Reglages.TAILLES_TEXTE[clampi(cran, 0, Reglages.TAILLES_TEXTE.size() - 1)]
		if Reglages.taille_texte != cible_t:
			Reglages.changer_taille_texte(cible_t)
	elif id == "taille_menus":
		var cible_m: String = Reglages.TAILLES_TEXTE[clampi(cran, 0, Reglages.TAILLES_TEXTE.size() - 1)]
		if Reglages.taille_menus != cible_m:
			Reglages.changer_taille_menus(cible_m)
	elif id == "zoom":
		var crans := _crans_zoom_utiles()
		var cible_z: String = crans[clampi(cran, 0, crans.size() - 1)]
		if Reglages.zoom != cible_z:
			Reglages.changer_zoom(cible_z)
	elif id.begins_with("volume:"):
		var nom_bus := id.trim_prefix("volume:")
		Reglages.changer_volume(nom_bus, clampi(cran, 0, 10) / 10.0)
	Sons.jouer_effet("menu_deplacer")
	_maj_selection()
	_maj_apercu()


# Choix sélectionné par défaut à l'ouverture d'une page.
func _choix_par_defaut() -> int:
	var cible := ""
	if page == "developpeur":
		cible = "village"                               # Page Développeur : Village d'essai par défaut.
	elif page == "confirmer":
		cible = "non"                                   # Confirmation : Non par défaut.
	elif page == "etapes" and ETAPES_HISTOIRE.is_empty():
		cible = "retour"                                # Étapes vides : Retour par défaut.
	for i in entrees.size():
		if entrees[i]["id"] == cible and entrees[i]["actif"]:
			return i
	return _premier_actif()                             # Accueil : Continuer (si présent), sinon Nouvelle partie.


# Met à jour le sous-titre des sous-pages et de la pause.
func _maj_sous_titre() -> void:
	if message != "":
		sous_titre.text = message
		return
	if page == "confirmer":
		sous_titre.text = question
		return
	var principal := ""
	if mode == "pause":
		principal = _lieu_et_heure()
	sous_titre.text = {"principal": principal, "developpeur": "Développeur", "etapes": "Aller à une étape de l'histoire", "reglages": "Réglages", "son": "Réglages : son",
		"affichage": "Réglages : affichage à l'écran",
		"nouvelle": "Nouvelle partie : choisis un emplacement", "charger": "Charger une partie", "effacer": "Effacer une partie",
		"sauvegarder": "Sauvegarder : choisis un emplacement"}.get(page, "")


# (pause) « Valcreux · Jour 3, 14:20 ».
func _lieu_et_heure() -> String:
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	var lieu := monde.zone.nom_de_la_zone if monde and monde.zone else ""
	return ("%s · " % lieu if lieu != "" else "") + "Jour %d, %s" % [Horloge.jour, Horloge.texte()]


# Montre un message sous le titre jusqu'au prochain changement de page.
func montrer_message(texte_message: String) -> void:
	message = texte_message
	_maj_sous_titre()
	_appliquer_tailles()


# Liste des choix de la page affichée : [{id, texte, actif}, ...].
func _entrees_de_la_page() -> Array:
	var resultat := []
	match page:
		"principal":
			if mode == "pause":
				for c in CHOIX_PAUSE:
					var actif: bool = c[0] != "sauvegarder" or Sauvegarde.peut_sauver_ici()
					var texte_choix: String = c[1] if actif else "Sauvegarder (seulement près d'un autel)"
					resultat.append({"id": c[0], "texte": texte_choix, "actif": actif})
				return resultat
			var derniere := Sauvegarde.plus_recente()   # AU DÉPART : Continuer seulement s'il y a une sauvegarde, en premier.
			if derniere > 0:
				resultat.append({"id": "continuer", "texte": "Continuer", "actif": true})
			resultat.append({"id": "nouvelle", "texte": "Nouvelle partie", "actif": true})
			resultat.append({"id": "charger", "texte": "Charger une partie", "actif": derniere > 0})
			resultat.append({"id": "reglages", "texte": "Réglages", "actif": true})
			resultat.append({"id": "quitter", "texte": "Quitter", "actif": true})
			if MODE_DEVELOPPEUR:                        # Petit bouton discret en bas vers la page Développeur.
				resultat.append({"id": "developpeur", "texte": "Développeur", "actif": true})
		"developpeur":
			for c in CHOIX_DEVELOPPEUR:
				resultat.append({"id": c[0], "texte": c[1], "actif": true})
			resultat.append({"id": "retour", "texte": "Retour", "actif": true})
		"nouvelle", "charger", "effacer", "sauvegarder":
			var prefixe: String = {"nouvelle": "nouvelle:", "charger": "charger:", "effacer": "effacer:", "sauvegarder": "sauver:"}[page]
			for n in range(1, Sauvegarde.NB_EMPLACEMENTS + 1):
				var vide := Sauvegarde.infos(n).is_empty()
				var possible := not vide or page in ["nouvelle", "sauvegarder"]
				resultat.append({"id": prefixe + str(n), "texte": texte_emplacement(n), "actif": possible})
			if page == "charger":
				resultat.append({"id": "effacer", "texte": "Effacer une partie…", "actif": Sauvegarde.existe_une_partie()})
			resultat.append({"id": "retour", "texte": "Retour", "actif": true})
		"confirmer":
			resultat.append({"id": "non", "texte": "Non", "actif": true})
			resultat.append({"id": "oui", "texte": "Oui", "actif": true})
		"etapes":
			for e in ETAPES_HISTOIRE:
				resultat.append({"id": "etape:" + e[0], "texte": e[1], "actif": true})
			if ETAPES_HISTOIRE.is_empty():
				resultat.append({"id": "", "texte": "(bientôt)", "actif": false})
			resultat.append({"id": "retour", "texte": "Retour", "actif": true})
		"reglages":
			resultat.append({"id": "taille_texte", "texte": "", "actif": true})
			resultat.append({"id": "taille_menus", "texte": "", "actif": true})
			resultat.append({"id": "zoom", "texte": "", "actif": true})
			resultat.append({"id": "plein_ecran", "texte": "", "actif": true})
			resultat.append({"id": "jauge_endurance", "texte": "", "actif": true})
			resultat.append({"id": "affichage", "texte": "Affichage à l'écran", "actif": true})
			resultat.append({"id": "son", "texte": "Son (volumes)", "actif": true})
			resultat.append({"id": "retour", "texte": "Retour", "actif": true})
		"affichage":
			for quoi in Reglages.ELEMENTS_AFFICHAGE:
				resultat.append({"id": "affichage:" + quoi, "texte": "", "actif": true})
			resultat.append({"id": "montrer_casque", "texte": "", "actif": true})
			resultat.append({"id": "retour", "texte": "Retour", "actif": true})
		"son":
			for nom_bus in Reglages.BUS_SON:
				resultat.append({"id": "volume:" + nom_bus, "texte": "", "actif": true})
			resultat.append({"id": "retour", "texte": "Retour", "actif": true})
	return resultat


# Le texte affiché d'un choix (les réglages montrent leur valeur actuelle).
func _texte_entree(e: Dictionary) -> String:
	match e["id"]:
		"taille_texte":
			return "Texte des dialogues :  ◄ %s ►" % Reglages.NOMS_TAILLES_TEXTE[Reglages.taille_texte]
		"taille_menus":
			return "Texte des menus :  ◄ %s ►" % Reglages.NOMS_TAILLES_TEXTE[Reglages.taille_menus]
		"zoom":
			return "Zoom :  ◄ %s ►" % NOMS_ZOOMS.get(Reglages.zoom, "Proche")
		"plein_ecran":
			return "Écran :  ◄ %s ►" % ("Plein écran" if Reglages.plein_ecran else "Fenêtre")
		"jauge_endurance":
			return "Endurance :  ◄ %s ►" % ("Rond près du héros" if Reglages.jauge_endurance == "rond" else "Barre sous la vie")
		"montrer_casque":
			return "Montrer le casque :  ◄ %s ►" % ("Oui" if Reglages.montrer_casque else "Non")
	if e["id"].begins_with("volume:"):
		var nom_bus: String = e["id"].trim_prefix("volume:")
		return "%s :  ◄ %d %% ►" % [nom_bus, roundi(Reglages.volumes[nom_bus] * 100.0)]
	if e["id"].begins_with("affichage:"):
		var quoi: String = e["id"].trim_prefix("affichage:")
		var noms := {"vie": "Vie", "pieces": "Pièces", "acces_rapide": "Accès rapide", "taches": "Tâches"}
		if quoi == "arme":
			return "Arme en marchant :  ◄ %s ►" % ("Visible" if Reglages.affichage["arme"] == "toujours" else "Cachée")
		var valeur_texte := "Auto" if Reglages.affichage.get(quoi, "auto") == "auto" else "Toujours"
		return "%s :  ◄ %s ►" % [noms.get(quoi, quoi), valeur_texte]
	return e["texte"]


# Le texte d'un emplacement de sauvegarde.
func texte_emplacement(n: int) -> String:
	var d := Sauvegarde.infos(n)
	if d.is_empty():
		return "Partie %d : vide" % n
	var lieu := str(d.get("zone", {}).get("nom", ""))
	var h: Dictionary = d.get("horloge", {})
	var heure := float(h.get("heure", 0.0))
	var quand := "Jour %d, %02d:%02d" % [int(h.get("jour", 1)), int(heure), int(fmod(heure, 1.0) * 60.0)]
	var auto_ := " (auto)" if str(d.get("raison", "")) in ["zone", "boss", "debut"] else ""
	return "Partie %d : %s%s\n%s · %s de jeu · %s" % [n, lieu if lieu != "" else "?", auto_, quand, texte_duree(float(d.get("duree_jeu", 0.0))), texte_date(str(d.get("date_texte", "")))]


# Une durée de jeu lisible : « 12 min », « 1 h 05 ».
static func texte_duree(secondes: float) -> String:
	var minutes := int(secondes / 60.0)
	if minutes < 60:
		return "%d min" % minutes
	return "%d h %02d" % [minutes / 60, minutes % 60]


# La date réelle lisible : « 2026-12-06 15:42:10 » → « le 06/12/2026 à 15:42 ».
static func texte_date(date: String) -> String:
	if date.length() < 16:
		return ""
	return "le %s/%s/%s à %s" % [date.substr(8, 2), date.substr(5, 2), date.substr(0, 4), date.substr(11, 5)]


# Le numéro du premier choix actif de la page.
func _premier_actif() -> int:
	for i in entrees.size():
		if entrees[i]["actif"]:
			return i
	return 0


# ------------------------------------------------------------------ TAILLES ET SURBRILLANCE

# Met les polices et dispositions à l'échelle (accueil épuré ou cadre des sous-pages).
func _appliquer_tailles() -> void:
	if not is_inside_tree():
		return
	var ecran := get_viewport().get_visible_rect().size
	if ecran.x <= 0.0 or ecran.y <= 0.0:
		return
	if _est_accueil_paysage():
		_poser_tailles_accueil(ecran)
		_maj_selection()
		return
	var cle := "%s|%s" % [Reglages.taille_menus, ecran]
	if not _ajustements_communs.has(cle):
		_calculer_echelles_communes(ecran, cle)
	var reglage_taille: Dictionary = _echelles_communes.get(cle, {"titre": 1.0, "compact": false, "texte": 1.0})
	echelle_titre = float(reglage_taille["titre"])
	_lignes_compactes = bool(reglage_taille["compact"])
	ajustement = float(_ajustements_communs.get(cle, 1.0))
	echelle_cartes = 1.0
	for _essai in 4:
		scroll_liste.custom_minimum_size = Vector2.ZERO
		cadre.custom_minimum_size = Vector2.ZERO
		_poser_tailles(ecran)
		_maj_selection()
		_maj_apercu()
		var place := Vector2(ecran.x - 8.0, ecran.y + centre.offset_bottom - 4.0)
		if _est_page_cartes():
			scroll_liste.custom_minimum_size.y = liste.get_combined_minimum_size().y
			var besoin_cartes := colonne.get_combined_minimum_size()
			var rapport_cartes := minf(place.x / besoin_cartes.x, place.y / besoin_cartes.y)
			if rapport_cartes >= 1.0:
				break
			if echelle_cartes > 0.6:
				echelle_cartes = maxf(0.6, echelle_cartes - maxf(besoin_cartes.y - place.y, 0.0) / CartePartie.TAILLE_BASE.y - 0.02)
				continue
			ajustement *= rapport_cartes * 0.97
			continue
		var largeur_cadre := _largeur_cadre_fixe(ecran)
		var sep_col := float(colonne.get_theme_constant("separation"))
		var h_entete := titre.get_combined_minimum_size().y + sous_titre.get_combined_minimum_size().y + sep_col * 2.0
		var hauteur_cadre := maxf(120.0, place.y - h_entete)
		cadre.custom_minimum_size = Vector2(largeur_cadre, hauteur_cadre)
		var marge_cadre := float(_taille(5)) * 2.0 + 4.0
		var sep_cg := float(colonne_gauche.get_theme_constant("separation"))
		var h_retour := (zone_retour.get_combined_minimum_size().y + separateur_retour.custom_minimum_size.y + sep_cg * 2.0) if zone_retour.visible else 0.0
		var h_max_scroll := maxf(36.0, hauteur_cadre - marge_cadre - h_retour)
		if apercu.visible:
			_caler_hauteur_apercu(hauteur_cadre - marge_cadre)
		_repartir_hauteurs_lignes(h_max_scroll)
		liste.alignment = BoxContainer.ALIGNMENT_CENTER if page in ["principal", "confirmer", "developpeur"] else BoxContainer.ALIGNMENT_BEGIN
		var liste_min := liste.get_combined_minimum_size()
		scroll_liste.custom_minimum_size = Vector2(0.0, minf(liste_min.y, h_max_scroll))
		var besoin := colonne.get_combined_minimum_size()
		if besoin.x <= place.x and (liste_min.y <= h_max_scroll + 1.0 or (page == "etapes" and not ETAPES_HISTOIRE.is_empty())):
			break
		if echelle_titre > 0.65 or not _lignes_compactes:
			_lignes_compactes = true
			echelle_titre = maxf(0.65, echelle_titre - 0.1)
			continue
		ajustement *= minf(place.x / maxf(1.0, besoin.x), 0.94)
	_echelles_communes[cle] = {"titre": echelle_titre, "compact": _lignes_compactes, "texte": ajustement}
	_ajustements_communs[cle] = ajustement
	_assurer_choix_visible.call_deferred()


# Pose les positions et tailles de l'écran d'accueil épuré (gauche ou droite selon la place du menu).
func _poser_tailles_accueil(ecran: Vector2) -> void:
	var cote := str(paysage_config.get("place_menu", "gauche"))
	var facteur := Reglages.taille_interface(1.0)
	var t_titre := clampi(roundi(float(TAILLE_ACCUEIL_TITRE) * lerpf(0.92, 1.08, clampf((facteur - 0.8) / 0.6, 0.0, 1.0))), 34, 46)
	var t_choix := clampi(roundi(float(TAILLE_ACCUEIL_CHOIX) * facteur), 10, 18)
	var t_dev := clampi(roundi(float(TAILLE_ACCUEIL_DEV) * lerpf(0.9, 1.2, clampf((facteur - 0.8) / 0.6, 0.0, 1.0))), 9, 12)
	var sep := maxi(3, roundi(5.0 * clampf(facteur, 0.8, 1.25)))
	var pol_texte := aide.get_theme_font("font")
	var nb_principaux := accueil_pile.get_child_count()
	var h_pile := float(nb_principaux) * (pol_texte.get_height(t_choix) + 4.0) + float(maxi(0, nb_principaux - 1) * sep)
	while t_choix > 9 and (150.0 + h_pile) > ecran.y - 24.0:   # Garde tout lisible et sans chevauchement même en très grand texte :
		t_choix -= 1
		h_pile = float(nb_principaux) * (pol_texte.get_height(t_choix) + 4.0) + float(maxi(0, nb_principaux - 1) * sep)

	accueil_titre.add_theme_font_size_override("font_size", t_titre)
	titre.add_theme_font_size_override("font_size", maxi(9, roundi(Reglages.taille_interface(TAILLE_TITRE))))
	accueil_titre.size = Vector2(230.0, float(t_titre) + 14.0)
	accueil_pile.add_theme_constant_override("separation", sep)
	accueil_triangle.add_theme_font_size_override("font_size", t_choix)
	accueil_triangle.size = Vector2(14.0, pol_texte.get_height(t_choix) + 4.0)

	var x_titre := 28.0 if cote != "droite" else maxf(28.0, ecran.x - 240.0)
	var x_menu := 40.0 if cote != "droite" else maxf(44.0, ecran.x - 196.0)
	var y_titre := 22.0
	var y_menu := clampf(ecran.y * 0.42, y_titre + accueil_titre.size.y + 22.0, maxf(96.0, ecran.y - h_pile - 32.0))
	accueil_titre.position = Vector2(x_titre, y_titre)
	accueil_pile.position = Vector2(x_menu, y_menu)
	accueil_pile.size = Vector2(minf(240.0, ecran.x - x_menu - 12.0), h_pile)

	var style_vide := StyleBoxEmpty.new()
	for i in boutons.size():
		var b := boutons[i]
		b.custom_minimum_size = Vector2.ZERO
		for etat in ["normal", "hover", "pressed", "disabled", "focus"]:
			b.add_theme_stylebox_override(etat, style_vide)
		b.add_theme_constant_override("outline_size", 3 if b != bouton_dev else 2)
		b.add_theme_color_override("font_outline_color", StyleMenu.NOIR)
		if b == bouton_dev:
			b.add_theme_font_size_override("font_size", t_dev)
			var larg_dev := pol_texte.get_string_size("Développeur", HORIZONTAL_ALIGNMENT_LEFT, -1, t_dev).x + 12.0
			var haut_dev := pol_texte.get_height(t_dev) + 6.0
			b.size = Vector2(larg_dev, haut_dev)
			var x_dev := 16.0 if cote == "droite" else maxf(16.0, ecran.x - larg_dev - 14.0)
			b.position = Vector2(x_dev, ecran.y - haut_dev - 10.0)
		else:
			b.add_theme_font_size_override("font_size", t_choix)

	if cote == "droite":                                # Dégradé doux derrière la colonne choisie :
		accueil_grad.fill_from = Vector2(1.0, 0.5)
		accueil_grad.fill_to = Vector2(0.0, 0.5)
		accueil_ombre.position = Vector2(maxf(0.0, ecran.x - 280.0), 0.0)
		accueil_ombre.size = Vector2(280.0, ecran.y)
	else:
		accueil_grad.fill_from = Vector2(0.0, 0.5)
		accueil_grad.fill_to = Vector2(1.0, 0.5)
		accueil_ombre.position = Vector2(0.0, 0.0)
		accueil_ombre.size = Vector2(290.0, ecran.y)


# Calcule une seule réduction commune à toutes les pages fixes (titre et lignes d'abord, puis texte).
func _calculer_echelles_communes(ecran: Vector2, cle: String) -> void:
	var taille_aide := _calculer_taille_aide(ecran)
	var police_aide := aide.get_theme_font("font")
	var place := Vector2(ecran.x - 8.0, ecran.y - (police_aide.get_height(taille_aide) + 8.0) - 4.0)
	var ech_titre := 1.0
	var comp := false
	var ajust := 1.0
	while not _pages_fixes_tiennent(ecran, place, ech_titre, comp, ajust):
		if not comp:
			comp = true
		elif ech_titre > 0.65:
			ech_titre = maxf(0.65, ech_titre - 0.05)
		elif ajust > 0.55:
			ajust = maxf(0.55, ajust - 0.04)
		else:
			break
	_echelles_communes[cle] = {"titre": ech_titre, "compact": comp, "texte": ajust}
	_ajustements_communs[cle] = ajust


# Vrai si les sous-pages fixes (Réglages à 7 lignes + Retour, Pause) tiennent en hauteur et en largeur.
func _pages_fixes_tiennent(ecran: Vector2, place: Vector2, ech_titre: float, comp: bool, ajust: float) -> bool:
	var pol_titre := titre.get_theme_font("font")
	var pol_texte := sous_titre.get_theme_font("font")
	var t_titre := maxi(9, roundi(Reglages.taille_interface(TAILLE_TITRE) * ajust * ech_titre))
	var t_sous := maxi(9, roundi(Reglages.taille_interface(TAILLE_SOUS_TITRE) * ajust))
	var t_btn := maxi(9, roundi(Reglages.taille_interface(TAILLE_BOUTON) * ajust))
	var t_val := maxi(9, roundi(Reglages.taille_interface(TAILLE_VALEUR) * ajust))
	var sep_col := float(maxi(1 if comp else 2, roundi(Reglages.taille_interface(3) * ajust)))
	var h_entete := pol_titre.get_height(t_titre) + pol_texte.get_height(t_sous) + sep_col * 2.0
	var hauteur_cadre := maxf(120.0, place.y - h_entete)
	var marge_cadre := float(maxi(4, roundi(Reglages.taille_interface(5) * ajust))) * 2.0 + 4.0
	var h_police_btn := pol_texte.get_height(t_btn)
	var marge_btn := 1.0 if comp else maxf(2.0, Reglages.taille_interface(2.0) * ajust)
	var pad_y := 1 if comp else maxi(2, roundi(marge_btn * 0.7))
	var h_ligne_reg := maxf(h_police_btn, float(maxi(12, t_val))) + float(pad_y * 2) + 2.0
	var h_btn := h_police_btn + marge_btn * 2.0 + 2.0
	var sep_liste := 1.0 if comp else 4.0
	var sep_cg := 1.0 if comp else 2.0
	var h_retour := h_btn + 1.0 + sep_cg * 2.0
	var h_reglages := 7.0 * h_ligne_reg + 6.0 * sep_liste + h_retour
	var h_pause := 5.0 * h_btn + 4.0 * sep_liste
	if maxf(h_reglages, h_pause) > hauteur_cadre - marge_cadre:
		return false
	var largeur_cadre := _largeur_cadre_fixe(ecran)
	var apercu_w := clampf(ecran.x * 0.26, 150.0, 190.0)
	var sep_apercu := float(maxi(6, roundi(8.0 * ajust)))
	var largeur_col_reg := largeur_cadre - marge_cadre - apercu_w - sep_apercu
	var pad_x := maxi(6, roundi(marge_btn * 2.0))
	var cote_btn := maxf(12.0, float(t_val))
	var l_nom := pol_texte.get_string_size("▸ Texte des dialogues", HORIZONTAL_ALIGNMENT_LEFT, -1, t_btn).x
	var l_val := pol_texte.get_string_size("Très grand", HORIZONTAL_ALIGNMENT_LEFT, -1, t_val).x + 4.0
	var l_reg := float(pad_x * 2) + l_nom + cote_btn * 2.0 + 75.0 + l_val + 26.0
	var l_etapes_btn := pol_texte.get_string_size("►  Aller à une étape de l'histoire  ◄", HORIZONTAL_ALIGNMENT_LEFT, -1, t_btn).x + marge_btn * 2.0 + 8.0
	return l_reg <= largeur_col_reg and l_etapes_btn <= roundf(largeur_cadre * 0.60)


# Partage la hauteur libre entre les lignes de la liste (entre sa hauteur minimale et 34 px).
func _repartir_hauteurs_lignes(h_max_scroll: float) -> void:
	if page == "etapes" and not ETAPES_HISTOIRE.is_empty():
		return
	var n := liste.get_child_count()
	if n <= 0:
		return
	var sep := float(liste.get_theme_constant("separation"))
	var place_libre := h_max_scroll - float(maxi(0, n - 1)) * sep
	var h_cible := place_libre / float(n)
	for b in boutons:
		if b.get_parent() != liste:
			continue
		var h_min := b.custom_minimum_size.y if _lignes_reglages.has(boutons.find(b)) else b.get_combined_minimum_size().y
		b.custom_minimum_size.y = clampf(h_cible, h_min, 34.0)


# Largeur fixe du cadre (commune à toutes les sous-pages hors cartes de parties).
func _largeur_cadre_fixe(ecran: Vector2) -> float:
	return minf(ecran.x - 16.0, 600.0)


# Calcule la hauteur de la vignette d'aperçu pour qu'elle reste dans la fenêtre sans déborder.
func _caler_hauteur_apercu(h_max_cadre: float) -> void:
	var autre_h := _apercu_titre.get_combined_minimum_size().y + _apercu_boite_texte.get_combined_minimum_size().y + 22.0
	var h_carte := clampf(h_max_cadre - autre_h, 48.0, 84.0)
	_apercu_boite_carte.custom_minimum_size = Vector2(0.0, h_carte)


static var _ajustements_communs := {}
static var _echelles_communes := {}


# Calcule la taille de police de la ligne d'aide en bas de l'écran.
func _calculer_taille_aide(ecran: Vector2) -> int:
	var police_aide := aide.get_theme_font("font")
	var taille_aide := maxi(9, Reglages.police(8))
	while taille_aide > 9 and police_aide.get_string_size(aide.text, HORIZONTAL_ALIGNMENT_LEFT, -1, taille_aide).x > ecran.x - 8.0:
		taille_aide -= 1
	return taille_aide


# Une taille d'interface prévue en « petit », jamais sous 9 px pour le texte des menus.
func _taille(base: float) -> int:
	return maxi(4, roundi(Reglages.taille_interface(base) * ajustement))


# Pose toutes les tailles (polices, cadres, espaces) des sous-pages et de la pause.
func _poser_tailles(ecran: Vector2) -> void:
	titre.add_theme_font_size_override("font_size", maxi(9, roundi(Reglages.taille_interface(TAILLE_TITRE) * ajustement * echelle_titre)))
	titre.add_theme_constant_override("outline_size", maxi(2, roundi(float(_taille(4)) * echelle_titre)))
	sous_titre.add_theme_font_size_override("font_size", maxi(9, _taille(TAILLE_SOUS_TITRE)))
	sous_titre.add_theme_constant_override("outline_size", maxi(1, _taille(2)))
	var sep_col := maxi(1 if _lignes_compactes else 2, _taille(3))
	colonne.add_theme_constant_override("separation", sep_col)
	cadre_vbox.add_theme_constant_override("separation", sep_col)
	corps.add_theme_constant_override("separation", maxi(6, roundi(8.0 * ajustement)))
	colonne_gauche.add_theme_constant_override("separation", 1 if _lignes_compactes else 2)
	liste.add_theme_constant_override("separation", 1 if _lignes_compactes else 4)
	if is_instance_valid(rangee_cartes):
		rangee_cartes.add_theme_constant_override("separation", maxi(6, roundi(12.0 * ajustement)))
	if _est_page_cartes():
		cadre.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	else:
		cadre.add_theme_stylebox_override("panel", StyleMenu.fenetre(_taille(5)))
	if apercu.visible:
		apercu.custom_minimum_size.x = clampf(ecran.x * 0.26, 150.0, 190.0)
		_apercu_titre.add_theme_font_size_override("font_size", maxi(9, _taille(10)))
		_apercu_detail.add_theme_font_size_override("font_size", maxi(9, _taille(9)))
		_apercu_cases.add_theme_font_size_override("font_size", maxi(9, _taille(9)))
		_apercu_exemple_dialogues.add_theme_font_size_override("font_size", maxi(9, Reglages.police_dialogue(9)))
		_apercu_exemple_menus.add_theme_font_size_override("font_size", maxi(9, _taille(9)))
	for b in boutons:
		b.add_theme_font_size_override("font_size", maxi(9, _taille(TAILLE_BOUTON)))
		if not b is CartePartie:
			b.custom_minimum_size.x = _taille(150)
			b.custom_minimum_size.y = 0.0
	var police_aide := aide.get_theme_font("font")
	var taille_aide := _calculer_taille_aide(ecran)
	aide.add_theme_font_size_override("font_size", taille_aide)
	aide.add_theme_constant_override("outline_size", maxi(2, taille_aide / 3))
	centre.offset_bottom = -(police_aide.get_height(taille_aide) + 8.0)


# Met à jour les textes des boutons, les lignes de réglages et la surbrillance du choix en cours.
func _maj_selection() -> void:
	if _est_accueil_paysage():
		_maj_selection_accueil()
		return
	var ecran := get_viewport().get_visible_rect().size
	var marge := 1.0 if _lignes_compactes else maxf(2.0, Reglages.taille_interface(2.0) * ajustement)
	var transparent := Color(0, 0, 0, 0)
	var largeur_cadre := _largeur_cadre_fixe(ecran)
	var marge_cadre_x := float(_taille(5)) * 2.0 + 4.0
	var sep_apercu := float(maxi(6, roundi(8.0 * ajustement))) if apercu.visible else 0.0
	var largeur_colonne := maxf(float(_taille(150)), largeur_cadre - marge_cadre_x - (apercu.custom_minimum_size.x + sep_apercu if apercu.visible else 0.0))
	var largeur_fixe_bouton := roundf(largeur_cadre * 0.60)
	var centrer_boutons := page in ["principal", "confirmer", "developpeur"]
	for i in boutons.size():
		var b := boutons[i]
		var choisi_ici := i == choix
		if b is CartePartie:
			(b as CartePartie).appliquer_style(choisi_ici, echelle_cartes)
			continue
		if _lignes_reglages.has(i):
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size.x = largeur_colonne
			_maj_ligne_reglage(b, i, choisi_ici, marge)
			continue
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER if centrer_boutons else Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.x = largeur_fixe_bouton if centrer_boutons else largeur_colonne
		var reglage := _est_reglage(entrees[i]["id"])
		b.text = ("►  %s  ◄" if choisi_ici and not reglage else "%s") % _texte_entree(entrees[i])
		var style := StyleMenu.carte(true, true, marge) if choisi_ici else StyleMenu.carte(false, false, marge)
		for etat in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(etat, style)
		var couleur := StyleMenu.OR if choisi_ici else (StyleMenu.TEXTE if entrees[i]["actif"] else StyleMenu.ETEINT)
		for nom_c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(nom_c, couleur)
		b.add_theme_color_override("font_disabled_color", StyleMenu.ETEINT)
		if not entrees[i]["actif"]:
			for etat in ["normal", "hover", "pressed", "disabled"]:
				b.add_theme_stylebox_override(etat, StyleMenu.boite(StyleMenu.NOIR, StyleMenu.BORD, 1, marge))
		elif page in ["principal", "developpeur"] and not choisi_ici:
			for etat in ["normal", "hover", "pressed", "disabled"]:
				b.add_theme_stylebox_override(etat, StyleMenu.boite(Color(StyleMenu.CASE, 0.72), transparent, 1, marge))


# Met à jour la couleur du choix sélectionné et place la petite flèche « ▸ » sur l'accueil épuré.
func _maj_selection_accueil() -> void:
	for i in boutons.size():
		var b := boutons[i]
		var choisi_ici := i == choix
		var couleur: Color
		if b == bouton_dev:
			couleur = StyleMenu.OR_VIF if choisi_ici else StyleMenu.TEXTE_PALE
			b.modulate.a = 1.0 if choisi_ici else 0.78
		else:
			couleur = StyleMenu.OR_VIF if choisi_ici else (StyleMenu.TEXTE if entrees[i]["actif"] else StyleMenu.ETEINT)
		for nom_c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(nom_c, couleur)
		b.add_theme_color_override("font_disabled_color", StyleMenu.ETEINT)
	_replacer_triangle_accueil.call_deferred()


# Positionne le petit triangle « ▸ » juste à gauche du choix sélectionné sans décaler le texte.
func _replacer_triangle_accueil() -> void:
	if not is_inside_tree() or not _est_accueil_paysage() or not is_instance_valid(accueil_triangle):
		return
	if choix < 0 or choix >= boutons.size():
		accueil_triangle.visible = false
		return
	var b := boutons[choix]
	if not is_instance_valid(b):
		accueil_triangle.visible = false
		return
	accueil_triangle.visible = true
	if b == bouton_dev:
		accueil_triangle.position = Vector2(b.position.x - 11.0, b.position.y + 1.0)
	else:
		accueil_triangle.position = Vector2(accueil_pile.position.x - 13.0, accueil_pile.position.y + b.position.y + 1.0)


# Met à jour le contenu et la surbrillance d'une ligne de réglage ou de sous-page.
func _maj_ligne_reglage(b: Button, i: int, choisi_ici: bool, marge: float) -> void:
	var id: String = entrees[i]["id"]
	var info: Dictionary = _lignes_reglages[i]
	b.text = _texte_entree(entrees[i])
	var invisible := Color(0, 0, 0, 0)
	for nom_c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(nom_c, invisible)
	var style := StyleMenu.carte(choisi_ici, choisi_ici, marge)
	for etat in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(etat, style)
	var mc := info["marge"] as MarginContainer
	var pad_x := maxi(6, roundi(marge * 2.0))
	var pad_y := 1 if _lignes_compactes or info.get("deux_lignes", false) else maxi(2, roundi(marge * 0.7))
	for cote in ["margin_left", "margin_right"]:
		mc.add_theme_constant_override(cote, pad_x)
	for cote in ["margin_top", "margin_bottom"]:
		mc.add_theme_constant_override(cote, pad_y)
	var t_nom := maxi(9, _taille(TAILLE_BOUTON))
	var t_val := maxi(9, _taille(TAILLE_VALEUR))
	var coul_nom := StyleMenu.OR if choisi_ici else StyleMenu.TEXTE
	var nom_lbl := info["nom"] as Label
	nom_lbl.add_theme_font_size_override("font_size", t_nom)
	nom_lbl.add_theme_color_override("font_color", coul_nom)
	if info.get("sous_page", false):
		nom_lbl.text = ("▸ " if choisi_ici else "") + str(entrees[i]["texte"])
		var fl := info["fleche"] as Label
		fl.add_theme_font_size_override("font_size", t_nom)
		fl.add_theme_color_override("font_color", StyleMenu.OR if choisi_ici else StyleMenu.TEXTE_PALE)
	elif _est_curseur(id):
		nom_lbl.text = ("▸ " if choisi_ici else "") + _nom_court_reglage(id)
		var etat := _etat_curseur(id)
		var val_lbl := info["val"] as Label
		val_lbl.text = str(etat[2])
		val_lbl.add_theme_font_size_override("font_size", t_val)
		val_lbl.add_theme_color_override("font_color", StyleMenu.TEXTE if choisi_ici else StyleMenu.TEXTE_PALE)
		var pol := val_lbl.get_theme_font("font")
		var ref_val := "Très grand" if page == "reglages" else "100 %"
		val_lbl.custom_minimum_size.x = pol.get_string_size(ref_val, HORIZONTAL_ALIGNMENT_LEFT, -1, t_val).x + 4.0
		var curseur := info["curseur"] as StyleMenu.CurseurCrans
		var h_curseur := maxf(12.0, float(t_val))
		curseur.custom_minimum_size = Vector2(75.0 if page == "reglages" else 130.0, h_curseur)
		curseur.configurer(int(etat[0]), int(etat[1]), choisi_ici)
		var cote_btn := maxf(12.0, float(t_val))
		for btn in [info["btn_moins"] as Button, info["btn_plus"] as Button]:
			btn.add_theme_font_size_override("font_size", t_val)
			btn.custom_minimum_size = Vector2(cote_btn, cote_btn)
			StyleMenu.habiller_pastille(btn, choisi_ici, false, 1.0)
		var boite := info["boite"] as BoxContainer
		boite.add_theme_constant_override("separation", maxi(2, roundi(marge)))
		if info.has("droite"):
			(info["droite"] as HBoxContainer).add_theme_constant_override("separation", 6)
	else:
		nom_lbl.text = ("▸ " if choisi_ici else "") + _nom_court_reglage(id)
		var etat_p := _etat_pastille(id)
		var pastille := info["pastille"] as Button
		pastille.text = str(etat_p[0])
		pastille.add_theme_font_size_override("font_size", t_val)
		StyleMenu.habiller_pastille(pastille, bool(etat_p[1]), choisi_ici, maxf(2.0, marge * 0.7))
		pastille.custom_minimum_size.x = maxf(float(_taille(48)), pastille.get_theme_font("font").get_string_size(pastille.text, HORIZONTAL_ALIGNMENT_LEFT, -1, t_val).x + 14.0)
	b.custom_minimum_size.y = maxf(b.custom_minimum_size.y, (info["boite"] as Control).get_combined_minimum_size().y + float(pad_y * 2) + 2.0)


# Recalcule le pivot de l'aperçu du zoom quand sa boîte change de taille.
func _recaler_pivot_apercu() -> void:
	if is_instance_valid(_apercu_image) and is_instance_valid(_apercu_boite_carte):
		_apercu_image.pivot_offset = _apercu_boite_carte.size * 0.5


# Met à jour le panneau droit d'aperçu (zoom actuel + exemple des deux tailles de texte).
func _maj_apercu() -> void:
	if not is_instance_valid(apercu) or not apercu.visible:
		return
	var crans := _crans_zoom_utiles()
	var idx := maxi(0, crans.find(Reglages.zoom))
	var nom_z: String = NOMS_ZOOMS.get(Reglages.zoom, "Proche")
	_apercu_detail.text = "%s (%d/%d)" % [nom_z, idx + 1, crans.size()]
	var dim: Vector2i = Reglages.ZOOMS.get(Reglages.zoom, Reglages.ZOOMS["proche"])
	_apercu_cases.text = "~%d × %d cases" % [roundi(dim.x / 32.0), roundi(dim.y / 32.0)]
	var zoom_visuel := float(Reglages.ZOOMS["immense"].x) / float(dim.x)
	_recaler_pivot_apercu()
	_apercu_image.scale = Vector2(zoom_visuel, zoom_visuel)
	_apercu_exemple_dialogues.text = "Dialogues : %s" % Reglages.NOMS_TAILLES_TEXTE[Reglages.taille_texte]
	_apercu_exemple_menus.text = "Menus : %s" % Reglages.NOMS_TAILLES_TEXTE[Reglages.taille_menus]


# Fait défiler la boîte défilante pour garder la ligne sélectionnée visible au clavier.
func _assurer_choix_visible() -> void:
	if not is_instance_valid(scroll_liste) or choix < 0 or choix >= boutons.size():
		return
	var b := boutons[choix]
	if is_instance_valid(b) and b.get_parent() == liste:
		scroll_liste.ensure_control_visible(b)


# ------------------------------------------------------------------ CHOISIR

# La souris passe sur un bouton : il devient le choix en cours.
func _survol(i: int) -> void:
	if entrees[i]["actif"] and choix != i:
		choix = i
		_maj_selection()


# Déplace le choix en cours d'un cran vers le haut (-1) ou le bas (+1), en sautant les choix grisés.
func deplacer(pas: int) -> void:
	for _essai in entrees.size():
		choix = posmod(choix + pas, entrees.size())
		if entrees[choix]["actif"]:
			break
	Sons.jouer_effet("menu_deplacer")
	_maj_selection()
	_assurer_choix_visible.call_deferred()


# Valide le choix numéro "i" (Entrée, E, bouton A ou clic).
func activer(i: int) -> void:
	if i < 0 or i >= entrees.size() or not entrees[i]["actif"]:
		return
	choix = i
	var id: String = entrees[i]["id"]
	if id != "retour":
		Sons.jouer_effet("menu_valider")
	if id.begins_with("volume:"):
		changer_reglage(id, 1)
		return
	var action := id.get_slice(":", 0)
	var n := int(id.get_slice(":", 1)) if id.contains(":") else 0
	match action:
		"developpeur", "etapes", "reglages", "son", "affichage", "nouvelle", "charger", "effacer", "sauvegarder":
			if not id.contains(":"):
				afficher_page(id)
				return
	match action:
		"retour", "non":
			revenir()
		"taille_texte", "taille_menus", "zoom", "plein_ecran", "jauge_endurance", "montrer_casque":
			changer_reglage(id, 1)
		"affichage":
			changer_reglage(id, 1)
		"oui":
			_executer(a_confirmer)
		"reprendre":
			fermer()
		"journal":
			var monde := get_tree().get_first_node_in_group("monde")
			fermer()
			if monde:
				JournalQuetes.ouvrir(monde)
		"menu_principal":
			confirmer("Quitter la partie ? Ce qui n'est pas sauvegardé sera perdu.", "menu_principal")
		"nouvelle":
			if not Sauvegarde.infos(n).is_empty():
				confirmer("Remplacer la partie %d ? Elle sera perdue." % n, id)
			else:
				choisi.emit(id)
		"effacer":
			confirmer("Effacer la partie %d ? Elle sera perdue pour toujours." % n, id)
		"sauver":
			if not Sauvegarde.infos(n).is_empty() and n != Sauvegarde.emplacement_actif:
				confirmer("Remplacer la partie %d par celle-ci ?" % n, id)
			else:
				_sauver(n)
		_:
			choisi.emit(id)


# Pose une question (page « confirmer »).
func confirmer(texte_question: String, action: String) -> void:
	page_avant = page
	question = texte_question
	a_confirmer = action
	afficher_page("confirmer")


# Exécute l'action confirmée par « Oui ».
func _executer(action: String) -> void:
	var n := int(action.get_slice(":", 1)) if action.contains(":") else 0
	match action.get_slice(":", 0):
		"menu_principal":
			fermer()
			get_tree().call_group("jeu", "retour_menu_principal")
		"nouvelle":
			choisi.emit(action)
		"effacer":
			Sauvegarde.effacer(n)
			_rafraichir_paysage()
			afficher_page("charger" if Sauvegarde.existe_une_partie() else "principal")
			montrer_message("Partie %d effacée." % n)
		"sauver":
			_sauver(n)


# Sauvegarde dans l'emplacement n puis affiche un message (ou ferme depuis un autel).
func _sauver(n: int) -> void:
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	var ancien_autel := Sauvegarde.dernier_autel.duplicate(true)
	if fermer_apres_sauvegarde and monde and monde.heros:
		Sauvegarde.noter_autel(monde.zone.scene_file_path if monde.zone else "", monde.heros.case, monde.heros.regard)
	var ok := Sauvegarde.sauver(n, "autel" if fermer_apres_sauvegarde else "manuelle")
	if not ok and fermer_apres_sauvegarde:
		Sauvegarde.dernier_autel = ancien_autel
	if ok and fermer_apres_sauvegarde:
		fermer()
		return
	afficher_page("principal")
	montrer_message("Partie sauvegardée (partie %d)." % n if ok else "La sauvegarde n'a pas pu se faire.")


# (pause) Ferme le menu et réaffiche l'interface du jeu.
func fermer() -> void:
	if mode == "pause" and is_inside_tree():
		get_tree().paused = _pause_avant
		_montrer_affichage_du_jeu(true)
	remove_from_group("menu_pause")
	queue_free()


# (pause) Montre ou cache tout l'affichage du jeu derrière la pause (cœurs, pièces, tâches, bandeau d'objectif).
func _montrer_affichage_du_jeu(oui: bool) -> void:
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	if monde == null:
		return
	if monde.hud and monde.hud.get_parent() is CanvasLayer:
		(monde.hud.get_parent() as CanvasLayer).visible = oui
	if monde.cadre_taches:
		monde.cadre_taches.visible = oui
	if monde.bandeau_objectif:
		monde.bandeau_objectif.visible = oui


# Revient à la page précédente (ou ferme le menu pause depuis sa page principale).
func revenir() -> void:
	if page == "principal":
		if mode == "pause":
			Sons.jouer_effet("menu_retour")
			fermer()
		return
	Sons.jouer_effet("menu_retour")
	var ancienne := page
	var avant := {"son": "reglages", "affichage": "reglages", "effacer": "charger", "etapes": "developpeur"}.get(ancienne, "principal") as String
	if ancienne == "confirmer":
		avant = page_avant
		ancienne = page_avant
	if fermer_apres_sauvegarde and ancienne == "sauvegarder":
		fermer()
		return
	afficher_page(avant)
	for i in entrees.size():
		if entrees[i]["id"] == ancienne:
			choix = i
	_maj_selection()
	_assurer_choix_visible.call_deferred()


# Change un réglage d'un cran ou bascule une option.
func changer_reglage(id: String, pas: int) -> void:
	if id == "taille_texte":
		var i := Reglages.TAILLES_TEXTE.find(Reglages.taille_texte)
		Reglages.changer_taille_texte(Reglages.TAILLES_TEXTE[posmod(i + pas, Reglages.TAILLES_TEXTE.size())])
	elif id == "taille_menus":
		var i := Reglages.TAILLES_TEXTE.find(Reglages.taille_menus)
		Reglages.changer_taille_menus(Reglages.TAILLES_TEXTE[posmod(i + pas, Reglages.TAILLES_TEXTE.size())])
	elif id == "zoom":
		Reglages.changer_zoom(Reglages.zoom_voisin(ORDRE_ZOOMS, pas))
	elif id == "plein_ecran":
		Reglages.changer_plein_ecran(not Reglages.plein_ecran)
	elif id == "jauge_endurance":
		var i := Reglages.JAUGES_ENDURANCE.find(Reglages.jauge_endurance)
		Reglages.changer_jauge_endurance(Reglages.JAUGES_ENDURANCE[posmod(i + pas, Reglages.JAUGES_ENDURANCE.size())])
	elif id == "montrer_casque":
		Reglages.changer_montrer_casque(not Reglages.montrer_casque)
	elif id.begins_with("volume:"):
		var nom_bus := id.trim_prefix("volume:")
		var dixiemes := clampi(roundi(Reglages.volumes[nom_bus] * 10.0) + pas, 0, 10)
		Reglages.changer_volume(nom_bus, dixiemes / 10.0)
		if nom_bus == "Effets":
			Sons.jouer_effet("menu_valider")
		elif nom_bus == "Voix":
			Sons.blip("Lysa")
		else:
			Sons.jouer_effet("menu_deplacer")
	elif id.begins_with("affichage:"):
		var quoi := id.trim_prefix("affichage:")
		var i := Reglages.AFFICHAGES_POSSIBLES.find(Reglages.affichage.get(quoi, "auto"))
		Reglages.changer_affichage(quoi, Reglages.AFFICHAGES_POSSIBLES[posmod(i + pas, Reglages.AFFICHAGES_POSSIBLES.size())])
	_maj_selection()
	_maj_apercu()


# Vrai si ce choix est un réglage interactif.
func _est_reglage(id: String) -> bool:
	return id in ["taille_texte", "taille_menus", "zoom", "plein_ecran", "jauge_endurance", "montrer_casque"] or id.begins_with("volume:") or id.begins_with("affichage:")


# ------------------------------------------------------------------ COMMANDES CLAVIER, SOURIS ET MANETTE

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("haut", true) or event.is_action_pressed("ui_up", true):
		deplacer(-1)
	elif event.is_action_pressed("bas", true) or event.is_action_pressed("ui_down", true):
		deplacer(1)
	elif event.is_action_pressed("gauche", true) or event.is_action_pressed("ui_left", true):
		var id: String = entrees[choix]["id"]
		if _est_reglage(id):
			changer_reglage(id, -1)
		elif _est_page_cartes():
			deplacer(-1)
	elif event.is_action_pressed("droite", true) or event.is_action_pressed("ui_right", true):
		var id: String = entrees[choix]["id"]
		if _est_reglage(id):
			changer_reglage(id, 1)
		elif _est_page_cartes():
			deplacer(1)
	elif (event.is_action_pressed("interagir") or event.is_action_pressed("ui_accept")) and not event is InputEventMouseButton:
		activer(choix)
	elif event.is_action_pressed("annuler") or event.is_action_pressed("menu") or event.is_action_pressed("ui_cancel"):
		revenir()
	else:
		return
	if not is_inside_tree():
		return
	get_viewport().set_input_as_handled()
