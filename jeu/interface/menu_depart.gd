# menu_depart.gd : le MENU DE DÉPART, affiché au lancement du jeu (décision du 2026-12-06 : « Lancement »).
# Pour l'instant, c'est un menu de DÉVELOPPEUR (pour aller vite là où on veut tester) ;
# plus tard, il deviendra le vrai menu principal (avec plusieurs sauvegardes).
#   - en haut : le titre « ODYSSEY » ;
#   - derrière : Valcreux en miniature, qui glisse doucement ;
#   - au milieu : la liste des choix. « Village d'essai » est choisi d'avance : Entrée le lance tout de suite.
# Commandes : flèches / manette pour choisir, Entrée / E / bouton A pour valider, Retour / Échap / bouton B
# pour revenir en arrière. Tout se fait aussi à la souris.
# Le menu ne lance rien lui-même : il envoie le signal "choisi" avec le nom du choix, et jeu.gd s'en occupe.

class_name MenuDepart   # Utilisable partout sous le nom "MenuDepart".
extends CanvasLayer     # Une couche d'affichage, au-dessus de tout le reste.

signal choisi(id: String)   # Le joueur a choisi : "village", "valcreux", "histoire" ou "quitter".

const OR := Color(0.78, 0.64, 0.38)            # Le doré des bordures (comme la boîte de dialogue et le créateur).
const OR_CLAIR := Color(0.95, 0.8, 0.45)       # Le doré des titres et du choix en cours.
const FOND := Color(0.07, 0.06, 0.1, 0.92)     # Le fond sombre du cadre.
const TEXTE := Color(0.98, 0.93, 0.8)          # Le texte normal (crème).
const TEXTE_PALE := Color(0.7, 0.66, 0.6)      # Le texte secondaire (aide, « bientôt »).
const IMAGE_FOND := preload("res://jeu/interface/fond_menu_valcreux.png")   # Valcreux vu de haut, en miniature (le plan des captures, réduit de moitié).
const VITESSE_FOND := 0.035                    # La vitesse du lent va-et-vient de l'image de fond.

# Les choix de la page principale : [nom du choix, texte affiché].
const CHOIX_PRINCIPAUX := [
	["village", "Village d'essai"],                   # Les bacs à sable (choisi d'avance).
	["valcreux", "Valcreux (libre)"],                 # Le vrai jeu, sans histoire.
	["histoire", "Commencer l'histoire"],             # L'ouverture, le créateur de personnage, puis Valcreux.
	["etapes", "Aller à une étape de l'histoire"],    # (Une page : la liste des étapes.)
	["reglages", "Réglages"],                         # (Une page : taille du texte, zoom.)
	["quitter", "Quitter"],                           # Fermer le jeu.
]
# Les étapes de l'histoire où l'on pourra sauter directement : [nom du choix, texte affiché].
# Vide pour l'instant : on y mettra les étapes du prologue quand elles seront écrites.
const ETAPES_HISTOIRE := []
const ORDRE_ZOOMS := ["proche", "normal", "large"]   # Les zooms, dans l'ordre (voir Reglages.ZOOMS).
const NOMS_ZOOMS := {"proche": "Proche", "normal": "Normal", "large": "Large"}   # Leurs noms affichés.

var page := "principal"     # La page affichée : "principal", "etapes", "reglages" ou "son".
var choix := 0              # Le numéro du choix en cours (en surbrillance) dans la page.
var entrees: Array = []     # Les choix de la page affichée : [{id, texte, actif}, ...].
var boutons: Array[Button] = []   # Un bouton par choix (même ordre que "entrees").
var temps := 0.0            # Le temps qui passe (pour faire glisser l'image de fond).
var ajustement := 1.0       # Moins de 1 si le menu a dû être réduit pour tenir dans l'écran.

var image_fond: TextureRect       # Valcreux en miniature, derrière tout.
var titre: Label                  # « ODYSSEY ».
var sous_titre: Label             # « Menu de développement » (ou le nom de la page).
var cadre: PanelContainer         # Le cadre sombre à bord doré, autour de la liste.
var liste: VBoxContainer          # La liste des choix (dans le cadre).
var colonne: VBoxContainer        # Titre + sous-titre + cadre, de haut en bas.
var centre: CenterContainer       # La boîte qui centre la colonne (au-dessus de l'aide).
var aide: Label                   # L'aide en bas de l'écran (les touches).


func _ready() -> void:
	layer = 80                                          # Au-dessus du jeu (et sous le fondu noir du monde).
	add_to_group("menu_depart")                         # (Le gestionnaire audio joue le thème du menu tant qu'il est là.)
	process_mode = Node.PROCESS_MODE_ALWAYS             # Il marche même si le jeu est en pause.
	_construire_ecran()                                 # On fabrique l'écran...
	afficher_page("principal")                          # ... et on montre la page principale.
	Reglages.taille_texte_changee.connect(_appliquer_tailles)   # La taille du texte change : tout s'adapte.
	Reglages.zoom_change.connect(_appliquer_tailles.call_deferred)   # Le zoom change : on vérifie que tout tient encore (après le changement d'écran).


# ------------------------------------------------------------------ CONSTRUCTION DE L'ÉCRAN

# Fabrique tout l'écran (une seule fois) : image de fond, voile, titre, cadre, aide.
func _construire_ecran() -> void:
	var noir := ColorRect.new()                         # Du noir partout, sous l'image (si elle ne couvre pas tout).
	noir.color = Color(0.02, 0.02, 0.03)                # (presque noir)
	noir.set_anchors_preset(Control.PRESET_FULL_RECT)   # (tout l'écran)
	add_child(noir)                                     # (ajouté à l'écran)
	image_fond = TextureRect.new()                      # L'image de Valcreux...
	image_fond.texture = IMAGE_FOND                     # (le plan du village)
	image_fond.size = IMAGE_FOND.get_size()             # ... à sa taille (elle déborde de l'écran : elle glissera).
	image_fond.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR   # (un peu douce : c'est un décor de fond, pas le jeu)
	image_fond.mouse_filter = Control.MOUSE_FILTER_IGNORE   # (la souris passe à travers)
	add_child(image_fond)                               # (ajoutée à l'écran)
	var voile := ColorRect.new()                        # Un voile sombre par-dessus : le texte reste lisible.
	voile.color = Color(0.03, 0.02, 0.06, 0.62)         # (bleu nuit, transparent aux 2/3)
	voile.set_anchors_preset(Control.PRESET_FULL_RECT)  # (tout l'écran)
	voile.mouse_filter = Control.MOUSE_FILTER_IGNORE    # (la souris passe à travers)
	add_child(voile)                                    # (ajouté à l'écran)
	centre = CenterContainer.new()                 # Une boîte qui centre son contenu au milieu de l'écran.
	centre.set_anchors_preset(Control.PRESET_FULL_RECT) # (tout l'écran)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE   # (la souris passe à travers)
	add_child(centre)                                   # (ajoutée à l'écran)
	colonne = VBoxContainer.new()                       # La colonne : titre, sous-titre, cadre.
	colonne.alignment = BoxContainer.ALIGNMENT_CENTER   # (centrée)
	colonne.mouse_filter = Control.MOUSE_FILTER_IGNORE  # (la souris passe à travers)
	centre.add_child(colonne)                           # (dans la boîte qui centre)
	titre = _texte("ODYSSEY", OR_CLAIR)                 # Le titre du jeu, en doré...
	titre.add_theme_color_override("font_outline_color", Color(0.12, 0.07, 0.02, 1.0))   # ... avec un contour brun très sombre.
	colonne.add_child(titre)                            # (dans la colonne)
	sous_titre = _texte("", TEXTE_PALE)                 # Le sous-titre (le nom de la page).
	colonne.add_child(sous_titre)                       # (dans la colonne)
	cadre = PanelContainer.new()                        # Le cadre de la liste.
	cadre.size_flags_horizontal = Control.SIZE_SHRINK_CENTER   # (centré dans la colonne, à la largeur de son contenu)
	colonne.add_child(cadre)                            # (dans la colonne)
	liste = VBoxContainer.new()                         # La liste des choix, de haut en bas.
	cadre.add_child(liste)                              # (dans le cadre)
	aide = _texte("↑ ↓ choisir    Entrée valider    Retour revenir        F1 Valcreux    F2 village d'essai    F12 +2 h", TEXTE_PALE)   # L'aide.
	aide.set_anchors_preset(Control.PRESET_BOTTOM_WIDE) # En bas de l'écran, sur toute la largeur...
	aide.grow_vertical = Control.GROW_DIRECTION_BEGIN   # ... (elle grandit vers le haut, pas sous l'écran)...
	aide.offset_bottom = -6                             # ... un peu au-dessus du bord.
	add_child(aide)                                     # (ajoutée à l'écran)


# Un texte centré, avec un contour sombre (lisible sur l'image de fond).
func _texte(contenu: String, couleur: Color) -> Label:
	var etiquette := Label.new()                        # Un texte...
	etiquette.text = contenu                            # (son contenu)
	etiquette.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER   # (centré)
	etiquette.add_theme_color_override("font_color", couleur)      # (sa couleur)
	etiquette.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))   # (un contour presque noir)
	etiquette.mouse_filter = Control.MOUSE_FILTER_IGNORE   # (la souris passe à travers)
	return etiquette


# Un cadre sombre à bordure dorée (le style du jeu). "epaisseur" : la bordure ; "marge" : l'espace intérieur.
func _style_cadre(fond: Color, bord: Color, epaisseur: float, marge_x: float, marge_y: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()                     # Un rectangle dessiné...
	style.bg_color = fond                               # (son fond)
	style.border_color = bord                           # (sa bordure)
	style.set_border_width_all(int(epaisseur))          # (épaisseur de la bordure)
	style.set_corner_radius_all(3)                      # (coins un peu arrondis)
	style.content_margin_left = marge_x                 # (espace à gauche...
	style.content_margin_right = marge_x                #  ... à droite...
	style.content_margin_top = marge_y                  #  ... en haut...
	style.content_margin_bottom = marge_y               #  ... et en bas du contenu)
	return style


# ------------------------------------------------------------------ LES PAGES

# Affiche une page : "principal", "etapes" ou "reglages". On refait la liste des boutons.
func afficher_page(nom: String) -> void:
	page = nom                                          # La page affichée.
	entrees = _entrees_de_la_page()                     # Ses choix.
	for b in boutons:                                   # Les anciens boutons s'en vont...
		liste.remove_child(b)                           # (tout de suite hors de la liste : sinon ils compteraient dans la mesure de la taille)
		b.queue_free()                                  # ... et sont rangés.
	boutons.clear()                                     # (liste vide)
	for i in entrees.size():                            # Un bouton par choix :
		var b := Button.new()                           # un bouton...
		b.focus_mode = Control.FOCUS_NONE               # (pas de « focus » de Godot : c'est nous qui gérons le choix en cours)
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER       # (texte centré)
		b.disabled = not entrees[i]["actif"]            # (grisé si on ne peut pas le choisir, ex : « (bientôt) »)
		b.mouse_entered.connect(_survol.bind(i))        # La souris passe dessus : il devient le choix en cours.
		b.pressed.connect(activer.bind(i))              # Clic : on le valide.
		liste.add_child(b)                              # (dans la liste)
		boutons.append(b)                               # (gardé)
	choix = _premier_actif()                            # Le choix d'avance : le premier possible (« Village d'essai »).
	if page == "etapes" and ETAPES_HISTOIRE.is_empty(): # (Pas encore d'étapes : on se place sur « Retour ».)
		choix = entrees.size() - 1
	sous_titre.text = {"principal": "Menu de développement", "etapes": "Aller à une étape de l'histoire", "reglages": "Réglages", "son": "Réglages : son"}[page]   # Le sous-titre.
	_appliquer_tailles()                                # Polices et cadres à la bonne taille, textes et surbrillance à jour.


# La liste des choix de la page affichée : [{id, texte, actif}, ...].
func _entrees_de_la_page() -> Array:
	var resultat := []                                  # La liste à remplir.
	match page:
		"principal":                                    # Page principale : les 6 choix.
			for c in CHOIX_PRINCIPAUX:
				resultat.append({"id": c[0], "texte": c[1], "actif": true})
		"etapes":                                       # Page des étapes :
			for e in ETAPES_HISTOIRE:                   # chaque étape (aucune pour l'instant)...
				resultat.append({"id": "etape:" + e[0], "texte": e[1], "actif": true})
			if ETAPES_HISTOIRE.is_empty():              # ... ou un message grisé...
				resultat.append({"id": "", "texte": "(bientôt)", "actif": false})
			resultat.append({"id": "retour", "texte": "Retour", "actif": true})   # ... et « Retour ».
		"reglages":                                     # Page des réglages :
			resultat.append({"id": "taille_texte", "texte": "", "actif": true})  # la taille du texte (texte calculé plus bas),
			resultat.append({"id": "zoom", "texte": "", "actif": true})          # le zoom,
			resultat.append({"id": "son", "texte": "Son (volumes)", "actif": true})   # la page du son,
			resultat.append({"id": "retour", "texte": "Retour", "actif": true})  # et « Retour ».
		"son":                                          # Page du son (ouverte depuis les réglages) :
			for nom_bus in Reglages.BUS_SON:            # les 4 volumes (Musique, Ambiance, Effets, Voix),
				resultat.append({"id": "volume:" + nom_bus, "texte": "", "actif": true})
			resultat.append({"id": "retour", "texte": "Retour", "actif": true})  # et « Retour » (vers les réglages).
	return resultat


# Le texte affiché d'un choix (les réglages montrent leur valeur actuelle : « Taille du texte : ◄ Normal ► »).
func _texte_entree(e: Dictionary) -> String:
	match e["id"]:
		"taille_texte":                                 # La taille du texte et sa valeur.
			return "Taille du texte :  ◄ %s ►" % Reglages.NOMS_TAILLES_TEXTE[Reglages.taille_texte]
		"zoom":                                         # Le zoom et sa valeur.
			return "Zoom :  ◄ %s ►" % NOMS_ZOOMS.get(Reglages.zoom, "Normal")
	if e["id"].begins_with("volume:"):                  # Un volume et sa valeur : « Musique :  ◄ 80 % ► ».
		var nom_bus: String = e["id"].trim_prefix("volume:")
		return "%s :  ◄ %d %% ►" % [nom_bus, roundi(Reglages.volumes[nom_bus] * 100.0)]
	return e["texte"]                                   # Les autres : leur texte fixe.


# Le numéro du premier choix possible de la page (0 en général).
func _premier_actif() -> int:
	for i in entrees.size():                            # On cherche dans l'ordre...
		if entrees[i]["actif"]:                         # ... le premier possible.
			return i
	return 0                                            # (Aucun : le premier.)


# ------------------------------------------------------------------ TAILLES ET SURBRILLANCE

# Met les polices et les cadres à la taille du réglage « taille du texte » (prévus en « petit », comme tout le jeu).
# Si le menu ne tient pas dans l'écran (texte « très grand » avec le zoom « proche »...), on le réduit juste assez.
func _appliquer_tailles() -> void:
	if not is_inside_tree():                            # (Pas encore affiché : rien à mesurer.)
		return
	var ecran := get_viewport().get_visible_rect().size # La taille de l'écran du jeu.
	ajustement = 1.0                                    # D'abord : la taille demandée.
	for _essai in 4:                                    # Au plus 4 essais pour trouver une taille qui tient.
		_poser_tailles(ecran)                           # On pose les tailles...
		_maj_selection()                                # (et les textes, pour bien mesurer)
		var place := Vector2(ecran.x - 8.0, ecran.y + centre.offset_bottom - 4.0)   # ... la place libre (au-dessus de l'aide)...
		var besoin := colonne.get_combined_minimum_size()   # ... et la place qu'il faut au menu.
		var rapport := minf(place.x / besoin.x, place.y / besoin.y)   # (Moins de 1 : ça ne tient pas.)
		if rapport >= 1.0:                              # Ça tient : c'est bon.
			break
		ajustement *= rapport * 0.97                    # Sinon : un peu plus petit, et on recommence.


# Une taille d'interface prévue en « petit », pour le réglage actuel, réduite si le menu ne tient pas (jamais sous 6).
func _taille(base: float) -> int:
	return maxi(6, roundi(Reglages.taille_interface(base) * ajustement))


# Pose toutes les tailles (polices, cadres, espaces) d'après _taille().
func _poser_tailles(ecran: Vector2) -> void:
	titre.add_theme_font_size_override("font_size", _taille(30))       # Le titre : grand (38 en « normal »).
	titre.add_theme_constant_override("outline_size", _taille(6))      # (son contour suit)
	sous_titre.add_theme_font_size_override("font_size", _taille(10))  # Le sous-titre : petit.
	sous_titre.add_theme_constant_override("outline_size", _taille(3)) # (son contour)
	colonne.add_theme_constant_override("separation", _taille(4))      # L'espace entre titre, sous-titre et cadre.
	liste.add_theme_constant_override("separation", _taille(2))        # L'espace entre deux choix.
	cadre.add_theme_stylebox_override("panel", _style_cadre(FOND, OR, 2, _taille(8), _taille(6)))   # Le cadre doré.
	for b in boutons:                                   # Chaque bouton :
		b.add_theme_font_size_override("font_size", _taille(12))       # sa police (15 en « normal »),
		b.custom_minimum_size.x = _taille(150)                         # une largeur commune (la liste reste bien rangée).
	var police_aide := aide.get_theme_font("font")      # L'aide : la plus grande taille qui tient sur une ligne.
	var taille_aide := maxi(6, Reglages.police(8))      # (sa taille demandée)
	while taille_aide > 6 and police_aide.get_string_size(aide.text, HORIZONTAL_ALIGNMENT_LEFT, -1, taille_aide).x > ecran.x - 8.0:
		taille_aide -= 1                                # (trop large : un cran plus petit)
	aide.add_theme_font_size_override("font_size", taille_aide)        # (sa taille)
	aide.add_theme_constant_override("outline_size", maxi(2, taille_aide / 3))   # (son contour)
	centre.offset_bottom = -(police_aide.get_height(taille_aide) + 8.0)   # Le menu se centre AU-DESSUS de l'aide (jamais dessous).


# Met à jour les textes des boutons et la surbrillance du choix en cours.
func _maj_selection() -> void:
	var marge_x := Reglages.taille_interface(8) * ajustement   # L'espace intérieur des boutons (suit la taille du texte)...
	var marge_y := Reglages.taille_interface(2) * ajustement   # ... en largeur et en hauteur.
	var transparent := Color(0, 0, 0, 0)                # (pas de fond, pas de bordure)
	for i in boutons.size():                            # Chaque bouton...
		var b := boutons[i]
		var choisi_ici := i == choix                    # ... est-il le choix en cours ?
		var reglage := _est_reglage(entrees[i]["id"])   # (Un réglage a déjà ses flèches ◄ ►.)
		b.text = ("►  %s  ◄" if choisi_ici and not reglage else "%s") % _texte_entree(entrees[i])   # (des flèches autour du choix en cours)
		var style := _style_cadre(Color(0.3, 0.22, 0.1, 0.75), OR, 1, marge_x, marge_y) if choisi_ici else _style_cadre(transparent, transparent, 0, marge_x, marge_y)   # Choix en cours : fond brun et bord doré.
		for etat in ["normal", "hover", "pressed", "disabled"]:   # Le même style dans tous les états (c'est nous qui gérons la surbrillance).
			b.add_theme_stylebox_override(etat, style)
		var couleur := OR_CLAIR if choisi_ici else TEXTE        # Le texte : doré pour le choix en cours, crème sinon.
		for nom in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:   # (la même couleur dans tous les états)
			b.add_theme_color_override(nom, couleur)
		b.add_theme_color_override("font_disabled_color", TEXTE_PALE)   # Un choix grisé : texte pâle.


# ------------------------------------------------------------------ CHOISIR

# La souris passe sur un bouton : il devient le choix en cours (s'il est possible).
func _survol(i: int) -> void:
	if entrees[i]["actif"] and choix != i:              # Possible, et pas déjà choisi :
		choix = i                                       # il devient le choix en cours.
		_maj_selection()                                # (surbrillance à jour)


# Déplace le choix en cours d'un cran vers le haut (-1) ou le bas (+1), en sautant les choix grisés. On boucle.
func deplacer(pas: int) -> void:
	for _essai in entrees.size():                       # Au pire, on fait le tour une fois.
		choix = posmod(choix + pas, entrees.size())     # Le choix voisin (on boucle au bout)...
		if entrees[choix]["actif"]:                     # ... s'il est possible, on s'arrête là.
			break
	Sons.jouer_effet("menu_deplacer")                   # (petit « tic »)
	_maj_selection()                                    # (surbrillance à jour)


# Valide le choix numéro "i" (Entrée, E, bouton A, ou clic).
func activer(i: int) -> void:
	if i < 0 or i >= entrees.size() or not entrees[i]["actif"]:   # Choix impossible : rien.
		return
	choix = i                                           # (Il devient le choix en cours.)
	var id: String = entrees[i]["id"]                   # Son nom.
	if id != "retour":                                  # (« Retour » a son propre son, dans revenir().)
		Sons.jouer_effet("menu_valider")                # Petit son de validation.
	if id.begins_with("volume:"):                       # Un volume : le cran suivant.
		changer_reglage(id, 1)
		return
	match id:
		"etapes", "reglages", "son":                    # Une page : on l'ouvre.
			afficher_page(id)
		"retour":                                       # « Retour » : la page principale.
			revenir()
		"taille_texte", "zoom":                         # Un réglage : la valeur suivante.
			changer_reglage(id, 1)
		_:                                              # Les autres (village, valcreux, histoire, quitter, étape:...) :
			choisi.emit(id)                             # on prévient jeu.gd, qui s'en occupe.


# Revient à la page principale (depuis une autre page), sur le choix qui avait ouvert cette page.
func revenir() -> void:
	if page == "principal":                             # Déjà sur la page principale : rien.
		return
	Sons.jouer_effet("menu_retour")                     # (petit son de retour)
	var ancienne := page                                # La page qu'on quitte...
	afficher_page("reglages" if ancienne == "son" else "principal")   # ... on revient à la page d'avant (les réglages pour « Son »)...
	for i in entrees.size():                            # ... sur le choix qui l'avait ouverte.
		if entrees[i]["id"] == ancienne:
			choix = i
	_maj_selection()                                    # (surbrillance à jour)


# Change un réglage d'un cran : "taille_texte" ou "zoom" ; pas = +1 (suivant) ou -1 (précédent). On boucle.
func changer_reglage(id: String, pas: int) -> void:
	if id == "taille_texte":                            # La taille du texte :
		var i := Reglages.TAILLES_TEXTE.find(Reglages.taille_texte)   # sa place dans la liste...
		Reglages.changer_taille_texte(Reglages.TAILLES_TEXTE[posmod(i + pas, Reglages.TAILLES_TEXTE.size())])   # ... la voisine (tout le jeu s'adapte, et c'est enregistré).
	elif id == "zoom":                                  # Le zoom :
		var i := ORDRE_ZOOMS.find(Reglages.zoom)        # sa place dans la liste...
		Reglages.changer_zoom(ORDRE_ZOOMS[posmod(i + pas, ORDRE_ZOOMS.size())])   # ... le voisin (appliqué et enregistré).
	elif id.begins_with("volume:"):                     # Un volume : ± 10 % (de 0 à 100 %, on boucle).
		var nom_bus := id.trim_prefix("volume:")        # (Musique, Ambiance, Effets ou Voix)
		var dixiemes := posmod(roundi(Reglages.volumes[nom_bus] * 10.0) + pas, 11)   # Le cran voisin (0 à 10)...
		Reglages.changer_volume(nom_bus, dixiemes / 10.0)   # ... appliqué au bus et enregistré.
		Sons.jouer_effet("menu_deplacer")               # (on entend le nouveau volume des effets)
	_maj_selection()                                    # (le texte montre la nouvelle valeur)


# Vrai si ce choix est un réglage qui se change avec ◄ ► (taille du texte, zoom, volumes).
func _est_reglage(id: String) -> bool:
	return id in ["taille_texte", "zoom"] or id.begins_with("volume:")


# ------------------------------------------------------------------ COMMANDES ET ANIMATION

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("haut", true) or event.is_action_pressed("ui_up", true):         # Haut (on peut rester appuyé).
		deplacer(-1)
	elif event.is_action_pressed("bas", true) or event.is_action_pressed("ui_down", true):      # Bas.
		deplacer(1)
	elif event.is_action_pressed("gauche") or event.is_action_pressed("droite"):             # Gauche / droite : un réglage change.
		var id: String = entrees[choix]["id"]           # Le choix en cours...
		if _est_reglage(id):                            # ... si c'est un réglage :
			changer_reglage(id, -1 if event.is_action_pressed("gauche") else 1)   # valeur précédente ou suivante.
	elif (event.is_action_pressed("interagir") or event.is_action_pressed("ui_accept")) and not event is InputEventMouseButton:   # Entrée, E, Espace, bouton A.
		activer(choix)                                  # On valide le choix en cours.
	elif event.is_action_pressed("annuler") or event.is_action_pressed("menu") or event.is_action_pressed("ui_cancel"):   # Retour, Échap, bouton B.
		revenir()                                       # On revient à la page principale.
	else:
		return                                          # Pas une de nos commandes : on laisse passer (F1, F2, F12...).
	get_viewport().set_input_as_handled()               # Commande utilisée : personne d'autre ne la reçoit.


# À chaque image : l'image de fond glisse lentement d'un bord à l'autre (et revient).
func _process(delta: float) -> void:
	temps += delta                                      # Le temps passe...
	var ecran := get_viewport().get_visible_rect().size # La taille de l'écran du jeu.
	var agrandi := maxf(1.0, 1.15 * maxf(ecran.x / image_fond.size.x, ecran.y / image_fond.size.y))   # Agrandie si l'écran est grand (zoom « large ») : elle couvre tout, et dépasse un peu pour glisser.
	image_fond.scale = Vector2(agrandi, agrandi)        # (sa taille à l'écran)
	var surplus := (image_fond.size * agrandi - ecran).max(Vector2.ZERO)   # Ce qui dépasse de l'écran (en largeur, en hauteur).
	var avance := 0.5 - 0.5 * cos(temps * VITESSE_FOND) # Va-et-vient tout doux, de 0 à 1 et retour.
	image_fond.position = (-surplus * Vector2(avance, 0.35 + 0.3 * avance)).round()   # (de gauche à droite, en descendant un peu ; au pixel près)
