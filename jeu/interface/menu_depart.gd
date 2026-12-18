# menu_depart.gd : le MENU DE DÉPART (menu principal), affiché au lancement du jeu (décision du 2026-12-06 : « Lancement »),
# et AUSSI le MENU PAUSE du jeu (touche Échap, en jeu seulement) : les deux partagent les mêmes pages et le même style.
#
# MENU DE DÉPART :
#   - en haut : le titre « ODYSSEY » ; derrière : Valcreux en miniature, qui glisse doucement ;
#   - « Continuer » (la dernière partie, en premier s'il y en a une), « Nouvelle partie » (choix de l'emplacement,
#     puis l'histoire depuis le début), « Charger une partie » (3 emplacements avec zone, jour, heure, durée de jeu
#     et date réelle ; « Effacer une partie » avec confirmation) ;
#   - les entrées de DÉVELOPPEUR (Village d'essai, Valcreux libre, Aller à une étape), puis Réglages et Quitter.
#   - MODE_DEVELOPPEUR = vrai (version de développement) : « Village d'essai » est choisi d'avance (Entrée le lance).
#     Le jour où le jeu sort : MODE_DEVELOPPEUR = faux → les entrées de développeur disparaissent,
#     et c'est « Continuer » (ou « Nouvelle partie ») qui est choisi d'avance.
#
# MENU PAUSE (MenuDepart.ouvrir_pause) : Reprendre / Sauvegarder / Journal / Réglages / Retour au menu principal.
#   Le jeu est en pause derrière (on le voit, assombri). « Sauvegarder » ouvre les 3 emplacements ;
#   dans un DONJON, il est grisé sauf près d'un AUTEL (voir sauvegarde.gd et autel.gd).
# Commandes : flèches / manette pour choisir, Entrée / E / bouton A pour valider, Retour / Échap / bouton B
# pour revenir en arrière. Tout se fait aussi à la souris.
# Le menu ne lance rien lui-même : il envoie le signal "choisi" avec le nom du choix, et jeu.gd s'en occupe.
# (Sauf ce qui ne concerne que les parties : sauvegarder, effacer ; et, en pause, reprendre ou ouvrir le journal.)

class_name MenuDepart   # Utilisable partout sous le nom "MenuDepart".
extends CanvasLayer     # Une couche d'affichage, au-dessus de tout le reste.

signal choisi(id: String)   # Le joueur a choisi : "continuer", "nouvelle:2", "charger:1", "village", "valcreux", "quitter"...

const MODE_DEVELOPPEUR := true                 # VERSION DE DÉVELOPPEMENT : entrées de test visibles, « Village d'essai » choisi d'avance.
const SCENE := "res://jeu/interface/menu_depart.tscn"   # (pour ouvrir le menu pause)
const CartePartie := preload("res://jeu/interface/carte_partie.gd")   # (évite d'attendre le scan de l'éditeur)

const OR := StyleMenu.BORD_OR            # Le doré des bordures (comme la boîte de dialogue et le créateur).
const OR_CLAIR := StyleMenu.OR       # Le doré des titres et du choix en cours.
const FOND := StyleMenu.FOND     # Le fond sombre du cadre.
const TEXTE := StyleMenu.TEXTE          # Le texte normal (crème).
const TEXTE_PALE := StyleMenu.TEXTE_PALE      # Le texte secondaire (aide, « bientôt »).
const IMAGE_FOND := preload("res://assets/graphismes/menu/fond_menu_valcreux.png")   # Valcreux vu de haut, en miniature (le plan des captures, réduit de moitié).
const VITESSE_FOND := 0.035                    # La vitesse du lent va-et-vient de l'image de fond.

# Les choix de DÉVELOPPEUR de la page principale (seulement si MODE_DEVELOPPEUR) : [nom du choix, texte affiché].
const CHOIX_DEVELOPPEUR := [
	["village", "Village d'essai"],                   # Les bacs à sable (choisi d'avance).
	["valcreux", "Valcreux (libre)"],                 # Le vrai jeu, sans histoire (et sans partie : pas de sauvegarde auto).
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
# Les étapes de l'histoire où l'on pourra sauter directement : [nom du choix, texte affiché].
# Vide pour l'instant : on y mettra les étapes du prologue quand elles seront écrites.
const ETAPES_HISTOIRE := []
const PAGES_CARTES := ["nouvelle", "charger", "effacer", "sauvegarder"]   # Pages qui montrent les 3 parties en grandes cartes.
const ORDRE_ZOOMS := ["tres_proche", "proche", "normal", "large", "tres_large", "immense"]   # Les 6 zooms, du plus proche au plus large (voir Reglages.ZOOMS).
const NOMS_ZOOMS := {   # Leurs noms affichés dans le menu Réglages.
	"tres_proche": "Très proche",
	"proche": "Proche",
	"normal": "Normal",
	"large": "Large",
	"tres_large": "Très large",
	"immense": "Immense",
}

var mode := "depart"        # "depart" (menu principal, au lancement) ou "pause" (Échap en jeu).
var page := "principal"     # La page affichée : "principal", "etapes", "reglages", "son", "affichage", "nouvelle", "charger",
                            # "effacer", "sauvegarder" ou "confirmer".
var page_avant := ""        # La page d'où vient la question « confirmer » (on y revient avec « Non »).
var question := ""          # La question de la page « confirmer » (ex : « Effacer la partie 2 ? »).
var a_confirmer := ""       # Ce qui se fera si on répond « Oui » (ex : "effacer:2").
var message := ""           # Un message à afficher sous le titre (ex : « Partie sauvegardée. »), "" = aucun.
var fermer_apres_sauvegarde := false   # Vrai (autel) : le menu se ferme dès que la partie est sauvegardée.
var _pause_avant := false   # (pause) Le jeu était-il déjà en pause avant le menu ?
var choix := 0              # Le numéro du choix en cours (en surbrillance) dans la page.
var entrees: Array = []     # Les choix de la page affichée : [{id, texte, actif}, ...].
var boutons: Array[Button] = []   # Un bouton par choix (même ordre que "entrees").
var temps := 0.0            # Le temps qui passe (pour faire glisser l'image de fond).
var echelle_cartes := 1.0    # La taille des grandes cartes des parties (moins de 1 seulement si la page ne tient pas).
var ajustement := 1.0       # Moins de 1 si le menu a dû être réduit pour tenir dans l'écran.

var image_fond: TextureRect       # Valcreux en miniature, derrière tout.
var titre: Label                  # « ODYSSEY ».
var sous_titre: Label             # « Menu de développement » (ou le nom de la page).
var cadre: PanelContainer         # Le cadre sombre à bord doré, autour de la liste.
var liste: VBoxContainer          # La liste des choix (dans le cadre).
var rangee_cartes: HBoxContainer  # Les 3 grandes cartes côte à côte (sur les pages de parties).
var colonne: VBoxContainer        # Titre + sous-titre + cadre, de haut en bas.
var centre: CenterContainer       # La boîte qui centre la colonne (au-dessus de l'aide).
var aide: Label                   # L'aide en bas de l'écran (les touches).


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
	process_mode = Node.PROCESS_MODE_ALWAYS             # Il marche même si le jeu est en pause.
	if mode == "pause":                                 # MENU PAUSE :
		layer = 105                                     #   au-dessus des cœurs (100), sous le journal (110) et l'icône de sauvegarde (120),
		add_to_group("menu_pause")                      #   (on le retrouve : touches F1 / F2, tests)
		_pause_avant = get_tree().paused                #   le jeu s'arrête derrière,
		get_tree().paused = true
		_montrer_affichage_du_jeu(false)                #   et les cœurs, le nom du lieu, le bandeau se cachent (rien ne passe sous le titre).
	else:                                               # MENU DE DÉPART :
		layer = 80                                      #   au-dessus du jeu (et sous le fondu noir du monde),
		add_to_group("menu_depart")                     #   (le gestionnaire audio joue le thème du menu tant qu'il est là)
	_construire_ecran()                                 # On fabrique l'écran...
	afficher_page("principal")                          # ... et on montre la page principale.
	Reglages.taille_texte_changee.connect(_appliquer_tailles)   # La taille du texte change : tout s'adapte.
	Reglages.zoom_change.connect(_appliquer_tailles.call_deferred)   # Le zoom change : on vérifie que tout tient encore (après le changement d'écran).


# ------------------------------------------------------------------ CONSTRUCTION DE L'ÉCRAN

# Fabrique tout l'écran (une seule fois) : image de fond, voile, titre, cadre, aide.
func _construire_ecran() -> void:
	var noir := ColorRect.new()                         # Du noir partout, sous l'image (si elle ne couvre pas tout).
	noir.color = StyleMenu.NOIR                         # (presque noir)
	noir.set_anchors_preset(Control.PRESET_FULL_RECT)   # (tout l'écran)
	noir.visible = mode == "depart"                     # (En pause : on voit le jeu derrière.)
	add_child(noir)                                     # (ajouté à l'écran)
	image_fond = TextureRect.new()                      # L'image de Valcreux...
	image_fond.texture = IMAGE_FOND                     # (le plan du village)
	image_fond.size = IMAGE_FOND.get_size()             # ... à sa taille (elle déborde de l'écran : elle glissera).
	image_fond.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR   # (un peu douce : c'est un décor de fond, pas le jeu)
	image_fond.mouse_filter = Control.MOUSE_FILTER_IGNORE   # (la souris passe à travers)
	image_fond.visible = mode == "depart"               # (En pause : pas d'image de fond.)
	add_child(image_fond)                               # (ajoutée à l'écran)
	var voile := ColorRect.new()                        # Un voile sombre par-dessus : le texte reste lisible.
	voile.color = StyleMenu.VOILE                       # (bleu nuit, transparent : le jeu reste visible, assombri, en pause)
	voile.mouse_filter = Control.MOUSE_FILTER_STOP if mode == "pause" else Control.MOUSE_FILTER_IGNORE   # (en pause : la souris ne touche pas le jeu)
	voile.set_anchors_preset(Control.PRESET_FULL_RECT)  # (tout l'écran)
	add_child(voile)                                    # (ajouté à l'écran)
	centre = CenterContainer.new()                 # Une boîte qui centre son contenu au milieu de l'écran.
	centre.set_anchors_preset(Control.PRESET_FULL_RECT) # (tout l'écran)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE   # (la souris passe à travers)
	add_child(centre)                                   # (ajoutée à l'écran)
	colonne = VBoxContainer.new()                       # La colonne : titre, sous-titre, cadre.
	colonne.alignment = BoxContainer.ALIGNMENT_CENTER   # (centrée)
	colonne.mouse_filter = Control.MOUSE_FILTER_IGNORE  # (la souris passe à travers)
	centre.add_child(colonne)                           # (dans la boîte qui centre)
	titre = _texte("PAUSE" if mode == "pause" else "ODYSSEY", OR_CLAIR)   # Le titre (le jeu, ou « PAUSE »), en doré...
	titre.add_theme_color_override("font_outline_color", StyleMenu.NOIR)   # ... avec un contour très sombre.
	colonne.add_child(titre)                            # (dans la colonne)
	sous_titre = _texte("", TEXTE_PALE)                 # Le sous-titre (le nom de la page).
	colonne.add_child(sous_titre)                       # (dans la colonne)
	cadre = PanelContainer.new()                        # Le cadre de la liste.
	cadre.size_flags_horizontal = Control.SIZE_SHRINK_CENTER   # (centré dans la colonne, à la largeur de son contenu)
	colonne.add_child(cadre)                            # (dans la colonne)
	liste = VBoxContainer.new()                         # La liste des choix, de haut en bas.
	cadre.add_child(liste)                              # (dans le cadre)
	var touches_dev := "        F1 Valcreux    F2 village d'essai    F12 +2 h" if MODE_DEVELOPPEUR else ""   # (touches de test)
	aide = _texte(("↑ ↓ choisir    Entrée valider    Échap reprendre" if mode == "pause" else "↑ ↓ choisir    Entrée valider    Retour revenir") + touches_dev + "        " + texte_version(), TEXTE_PALE)   # L'aide, et la version (à donner dans un rapport).
	aide.set_anchors_preset(Control.PRESET_BOTTOM_WIDE) # En bas de l'écran, sur toute la largeur...
	aide.grow_vertical = Control.GROW_DIRECTION_BEGIN   # ... (elle grandit vers le haut, pas sous l'écran)...
	aide.offset_bottom = -6                             # ... un peu au-dessus du bord.
	add_child(aide)                                     # (ajoutée à l'écran)


# La version du jeu, lue dans VERSION.txt (écrit par outils/mettre_a_jour_stable.sh) : « v0.1.3 (mise à jour 48) ».
# Les testeurs la donnent dans leurs rapports : on sait ainsi sur quelle version un bug a été vu (09/12).
static func texte_version(chemin := "res://VERSION.txt") -> String:
	var lignes := FileAccess.get_file_as_string(chemin).split("\n")     # Le fichier (vide s'il manque).
	var valeurs := {}                                                    # « jeu » → « 0.1.3 », « maj » → « 48 ».
	for ligne in lignes:                                                 # Chaque ligne « nom=valeur »...
		var morceaux := ligne.strip_edges().split("=", true, 1)          # ... coupée en deux.
		if morceaux.size() == 2:
			valeurs[morceaux[0]] = morceaux[1]                           # (rangée)
	if not valeurs.has("jeu"):                                           # Pas de fichier : rien à montrer.
		return ""
	return "v%s (mise à jour %s)" % [valeurs["jeu"], valeurs.get("maj", "?")]   # Le texte affiché.


# Un texte centré, avec un contour sombre (lisible sur l'image de fond).
func _texte(contenu: String, couleur: Color) -> Label:
	var etiquette := Label.new()                        # Un texte...
	etiquette.text = contenu                            # (son contenu)
	etiquette.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER   # (centré)
	etiquette.add_theme_color_override("font_color", couleur)      # (sa couleur)
	etiquette.add_theme_color_override("font_outline_color", StyleMenu.NOIR)   # (un contour presque noir)
	etiquette.mouse_filter = Control.MOUSE_FILTER_IGNORE   # (la souris passe à travers)
	return etiquette


# Vrai si la page affichée montre les 3 parties en grandes cartes côte à côte.
func _est_page_cartes() -> bool:
	return page in PAGES_CARTES


# ------------------------------------------------------------------ LES PAGES

# Affiche une page ("principal", "etapes", "reglages", "son", "nouvelle", "charger", "effacer", "sauvegarder",
# "confirmer"). On refait la liste des boutons. (Le message éventuel s'efface : on le remet après si besoin.)
func afficher_page(nom: String) -> void:
	page = nom                                          # La page affichée.
	message = ""                                        # (plus de message)
	entrees = _entrees_de_la_page()                     # Ses choix.
	for b in boutons:                                   # Les anciens boutons s'en vont...
		if b.get_parent():                              # (tout de suite hors de son conteneur : sinon il compterait dans la mesure)
			b.get_parent().remove_child(b)
		b.queue_free()                                  # ... et sont rangés.
	boutons.clear()                                     # (liste vide)
	if is_instance_valid(rangee_cartes):                # L'ancienne rangée de cartes s'en va aussi.
		liste.remove_child(rangee_cartes)
		rangee_cartes.queue_free()
		rangee_cartes = null
	if _est_page_cartes():                              # Page de parties : 3 grandes cartes côte à côte, puis petits boutons dessous.
		rangee_cartes = HBoxContainer.new()
		rangee_cartes.alignment = BoxContainer.ALIGNMENT_CENTER
		liste.add_child(rangee_cartes)
		for i in entrees.size():
			var b: Button
			if i < Sauvegarde.NB_EMPLACEMENTS:          # Les 3 emplacements : des grandes cartes.
				var c := CartePartie.new()
				var num := i + 1
				c.preparer(num, Sauvegarde.infos(num), page)
				b = c
				rangee_cartes.add_child(b)
			else:                                       # « Effacer une partie… », « Retour » : petits boutons centrés dessous.
				b = Button.new()
				b.alignment = HORIZONTAL_ALIGNMENT_CENTER
				b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				liste.add_child(b)
			b.focus_mode = Control.FOCUS_NONE
			b.disabled = not entrees[i]["actif"]
			b.mouse_entered.connect(_survol.bind(i))
			b.pressed.connect(activer.bind(i))
			boutons.append(b)
	else:                                               # Autres pages : une liste de boutons.
		for i in entrees.size():
			var b := Button.new()                       # un bouton...
			b.focus_mode = Control.FOCUS_NONE           # (pas de « focus » de Godot : c'est nous qui gérons le choix en cours)
			b.alignment = HORIZONTAL_ALIGNMENT_CENTER   # (texte centré)
			b.disabled = not entrees[i]["actif"]        # (grisé si on ne peut pas le choisir, ex : « (bientôt) »)
			b.mouse_entered.connect(_survol.bind(i))    # La souris passe dessus : il devient le choix en cours.
			b.pressed.connect(activer.bind(i))          # Clic : on le valide.
			liste.add_child(b)                          # (dans la liste)
			boutons.append(b)                           # (gardé)
	choix = _choix_par_defaut()                         # Le choix d'avance (« Village d'essai » en développement).
	_maj_sous_titre()                                   # Le sous-titre (le nom de la page).
	_appliquer_tailles()                                # Polices et cadres à la bonne taille, textes et surbrillance à jour.


# Le choix d'avance d'une page : « Village d'essai » au départ (développeur), « Retour » s'il n'y a rien d'autre,
# « Non » dans une question (on ne fait rien de grave par accident), sinon le premier choix possible.
func _choix_par_defaut() -> int:
	var cible := ""                                     # Le nom du choix voulu ("" = le premier possible).
	if page == "principal" and mode == "depart" and MODE_DEVELOPPEUR:
		cible = "village"                               # Développement : « Village d'essai » (Entrée le lance).
	elif page == "confirmer":
		cible = "non"                                   # Une question : « Non » d'avance.
	elif page == "etapes" and ETAPES_HISTOIRE.is_empty():
		cible = "retour"                                # Pas encore d'étapes : « Retour ».
	for i in entrees.size():                            # On cherche ce choix...
		if entrees[i]["id"] == cible and entrees[i]["actif"]:
			return i
	return _premier_actif()                             # ... sinon le premier possible.


# Le sous-titre : le nom de la page, la question à confirmer, ou un message (« Partie sauvegardée. »).
func _maj_sous_titre() -> void:
	if message != "":                                   # Un message : il passe avant tout.
		sous_titre.text = message
		return
	if page == "confirmer":                             # Une question.
		sous_titre.text = question
		return
	var principal := "Menu de développement" if MODE_DEVELOPPEUR else ""   # Le sous-titre de la page principale...
	if mode == "pause":                                 # ... en pause : le lieu, le jour et l'heure.
		principal = _lieu_et_heure()
	sous_titre.text = {"principal": principal, "etapes": "Aller à une étape de l'histoire", "reglages": "Réglages", "son": "Réglages : son",
		"affichage": "Réglages : affichage à l'écran",
		"nouvelle": "Nouvelle partie : choisis un emplacement", "charger": "Charger une partie", "effacer": "Effacer une partie",
		"sauvegarder": "Sauvegarder : choisis un emplacement"}.get(page, "")


# (pause) « Valcreux · Jour 3, 14:20 ».
func _lieu_et_heure() -> String:
	var monde := get_tree().get_first_node_in_group("monde") as Monde   # Le monde (sa zone).
	var lieu := monde.zone.nom_de_la_zone if monde and monde.zone else ""
	return ("%s · " % lieu if lieu != "" else "") + "Jour %d, %s" % [Horloge.jour, Horloge.texte()]


# Montre un message sous le titre (ex : « Partie sauvegardée. »), jusqu'au prochain changement de page.
func montrer_message(texte_message: String) -> void:
	message = texte_message
	_maj_sous_titre()
	_appliquer_tailles()                                # (la place a pu changer)


# La liste des choix de la page affichée : [{id, texte, actif}, ...].
func _entrees_de_la_page() -> Array:
	var resultat := []                                  # La liste à remplir.
	match page:
		"principal":                                    # Page principale :
			if mode == "pause":                         # EN PAUSE : reprendre, sauvegarder, journal, réglages, menu principal.
				for c in CHOIX_PAUSE:
					var actif: bool = c[0] != "sauvegarder" or Sauvegarde.peut_sauver_ici()   # (Sauvegarder : grisé dans un donjon, loin d'un autel)
					var texte_choix: String = c[1] if actif else "Sauvegarder (seulement près d'un autel)"
					resultat.append({"id": c[0], "texte": texte_choix, "actif": actif})
				return resultat
			var derniere := Sauvegarde.plus_recente()   # AU DÉPART : la dernière partie (0 = aucune).
			if derniere > 0:                            # « Continuer », en premier, s'il y a une partie.
				resultat.append({"id": "continuer", "texte": "Continuer (partie %d)" % derniere, "actif": true})
			resultat.append({"id": "nouvelle", "texte": "Nouvelle partie", "actif": true})   # L'histoire depuis le début.
			resultat.append({"id": "charger", "texte": "Charger une partie", "actif": derniere > 0})   # (grisé s'il n'y a aucune partie)
			if MODE_DEVELOPPEUR:                        # Les entrées de développeur.
				for c in CHOIX_DEVELOPPEUR:
					resultat.append({"id": c[0], "texte": c[1], "actif": true})
			resultat.append({"id": "reglages", "texte": "Réglages", "actif": true})   # Les réglages.
			resultat.append({"id": "quitter", "texte": "Quitter", "actif": true})     # Fermer le jeu.
		"nouvelle", "charger", "effacer", "sauvegarder":   # Les 3 emplacements :
			var prefixe: String = {"nouvelle": "nouvelle:", "charger": "charger:", "effacer": "effacer:", "sauvegarder": "sauver:"}[page]
			for n in range(1, Sauvegarde.NB_EMPLACEMENTS + 1):
				var vide := Sauvegarde.infos(n).is_empty()   # (rien dans cet emplacement ?)
				var possible := not vide or page in ["nouvelle", "sauvegarder"]   # Charger / effacer : seulement une partie qui existe.
				resultat.append({"id": prefixe + str(n), "texte": texte_emplacement(n), "actif": possible})
			if page == "charger":                       # « Effacer une partie... » (une page à part, avec confirmation).
				resultat.append({"id": "effacer", "texte": "Effacer une partie…", "actif": Sauvegarde.existe_une_partie()})
			resultat.append({"id": "retour", "texte": "Retour", "actif": true})
		"confirmer":                                    # Une question : Non / Oui.
			resultat.append({"id": "non", "texte": "Non", "actif": true})
			resultat.append({"id": "oui", "texte": "Oui", "actif": true})
		"etapes":                                       # Page des étapes :
			for e in ETAPES_HISTOIRE:                   # chaque étape (aucune pour l'instant)...
				resultat.append({"id": "etape:" + e[0], "texte": e[1], "actif": true})
			if ETAPES_HISTOIRE.is_empty():              # ... ou un message grisé...
				resultat.append({"id": "", "texte": "(bientôt)", "actif": false})
			resultat.append({"id": "retour", "texte": "Retour", "actif": true})   # ... et « Retour ».
		"reglages":                                     # Page des réglages :
			resultat.append({"id": "taille_texte", "texte": "", "actif": true})  # la taille du texte (texte calculé plus bas),
			resultat.append({"id": "zoom", "texte": "", "actif": true})          # le zoom,
			resultat.append({"id": "plein_ecran", "texte": "", "actif": true})   # fenêtre ou plein écran (10/12 : pas de moyen avant),
			resultat.append({"id": "jauge_endurance", "texte": "", "actif": true})   # où voir l'endurance (rond / barre),
			resultat.append({"id": "affichage", "texte": "Affichage à l'écran", "actif": true})   # la page d'affichage à l'écran,
			resultat.append({"id": "son", "texte": "Son (volumes)", "actif": true})   # la page du son,
			resultat.append({"id": "retour", "texte": "Retour", "actif": true})  # et « Retour ».
		"affichage":                                    # Page d'affichage à l'écran (ouverte depuis les réglages) :
			for quoi in Reglages.ELEMENTS_AFFICHAGE:    # les 5 éléments (vie, pièces, accès rapide, tâches, arme),
				resultat.append({"id": "affichage:" + quoi, "texte": "", "actif": true})
			resultat.append({"id": "montrer_casque", "texte": "", "actif": true})    # montrer ou cacher le casque porté,
			resultat.append({"id": "retour", "texte": "Retour", "actif": true})  # et « Retour » (vers les réglages).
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
			return "Zoom :  ◄ %s ►" % NOMS_ZOOMS.get(Reglages.zoom, "Proche")
		"plein_ecran":                                  # Fenêtre ou plein écran.
			return "Écran :  ◄ %s ►" % ("Plein écran" if Reglages.plein_ecran else "Fenêtre")
		"jauge_endurance":                              # L'endurance : près du héros ou sous les cœurs.
			return "Endurance :  ◄ %s ►" % ("Rond près du héros" if Reglages.jauge_endurance == "rond" else "Barre sous la vie")
		"montrer_casque":                               # Le casque porté : visible (Oui) ou caché (Non).
			return "Montrer le casque :  ◄ %s ►" % ("Oui" if Reglages.montrer_casque else "Non")
	if e["id"].begins_with("volume:"):                  # Un volume et sa valeur : « Musique :  ◄ 80 % ► ».
		var nom_bus: String = e["id"].trim_prefix("volume:")
		return "%s :  ◄ %d %% ►" % [nom_bus, roundi(Reglages.volumes[nom_bus] * 100.0)]
	if e["id"].begins_with("affichage:"):               # Un élément d'affichage : « Vie :  ◄ Auto ► ».
		var quoi: String = e["id"].trim_prefix("affichage:")
		var noms := {"vie": "Vie", "pieces": "Pièces", "acces_rapide": "Accès rapide", "taches": "Tâches"}
		if quoi == "arme":                              # L'arme du héros sur la carte (dans les menus et en combat, elle se voit toujours).
			return "Arme en marchant :  ◄ %s ►" % ("Visible" if Reglages.affichage["arme"] == "toujours" else "Cachée")
		var valeur_texte := "Auto" if Reglages.affichage.get(quoi, "auto") == "auto" else "Toujours"
		return "%s :  ◄ %s ►" % [noms.get(quoi, quoi), valeur_texte]
	return e["texte"]                                   # Les autres : leur texte fixe.


# Le texte d'un emplacement (2 lignes) : « Partie 1 : Valcreux » puis « Jour 3, 14:20 · 1 h 05 de jeu · le 06/12/2026 à 15:42 ».
func texte_emplacement(n: int) -> String:
	var d := Sauvegarde.infos(n)                        # La dernière sauvegarde de cette partie.
	if d.is_empty():                                    # Rien :
		return "Partie %d : vide" % n
	var lieu := str(d.get("zone", {}).get("nom", ""))   # Le lieu...
	var h: Dictionary = d.get("horloge", {})            # ... le jour et l'heure du jeu...
	var heure := float(h.get("heure", 0.0))
	var quand := "Jour %d, %02d:%02d" % [int(h.get("jour", 1)), int(heure), int(fmod(heure, 1.0) * 60.0)]
	var auto_ := " (auto)" if str(d.get("raison", "")) in ["zone", "boss", "debut"] else ""   # (sauvegarde automatique ?)
	return "Partie %d : %s%s\n%s · %s de jeu · %s" % [n, lieu if lieu != "" else "?", auto_, quand, texte_duree(float(d.get("duree_jeu", 0.0))), texte_date(str(d.get("date_texte", "")))]


# Une durée de jeu lisible : « 12 min », « 1 h 05 ».
static func texte_duree(secondes: float) -> String:
	var minutes := int(secondes / 60.0)                 # En minutes entières.
	if minutes < 60:
		return "%d min" % minutes
	return "%d h %02d" % [minutes / 60, minutes % 60]


# La date réelle lisible : « 2026-12-06 15:42:10 » → « le 06/12/2026 à 15:42 ».
static func texte_date(date: String) -> String:
	if date.length() < 16:                              # (date inconnue)
		return ""
	return "le %s/%s/%s à %s" % [date.substr(8, 2), date.substr(5, 2), date.substr(0, 4), date.substr(11, 5)]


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
	var cle := "%s|%s" % [Reglages.taille_texte, ecran] # (une mesure par taille de texte et par taille d'écran)
	ajustement = _ajustements_communs.get(cle, 1.0)     # D'abord : la taille déjà utilisée par les autres pages (rapport du 08/12 :
	                                                    #   chaque page avait SA taille, le texte changeait d'une page à l'autre).
	echelle_cartes = 1.0                                # Les grandes cartes : leur vraie taille, si elle tient.
	for _essai in 4:                                    # Au plus 4 essais pour trouver une taille qui tient.
		_poser_tailles(ecran)                           # On pose les tailles...
		_maj_selection()                                # (et les textes, pour bien mesurer)
		var place := Vector2(ecran.x - 8.0, ecran.y + centre.offset_bottom - 4.0)   # ... la place libre (au-dessus de l'aide)...
		var besoin := colonne.get_combined_minimum_size()   # ... et la place qu'il faut au menu.
		var rapport := minf(place.x / besoin.x, place.y / besoin.y)   # (Moins de 1 : ça ne tient pas.)
		if rapport >= 1.0:                              # Ça tient : c'est bon.
			break
		if _est_page_cartes() and echelle_cartes > 0.6: # Page des parties : seules les cartes rapetissent, juste de ce qui dépasse.
			echelle_cartes = maxf(0.6, echelle_cartes - maxf(besoin.y - place.y, 0.0) / CartePartie.TAILLE_BASE.y - 0.02)
			continue
		ajustement *= rapport * 0.97                    # Sinon : un peu plus petit, et on recommence.
	_ajustements_communs[cle] = ajustement              # Retenue : toutes les pages gardent cette taille (jamais plus grande).


# La taille commune des pages du menu, par taille de texte et d'écran (la plus petite qu'une page a demandée).
# Le menu mesure sa page principale (la plus longue) dès l'ouverture : les autres pages prennent la même taille.
static var _ajustements_communs := {}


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
	liste.add_theme_constant_override("separation", _taille(4 if _est_page_cartes() else 2))   # L'espace entre deux choix.
	if is_instance_valid(rangee_cartes):                # Espace entre les 3 grandes cartes.
		rangee_cartes.add_theme_constant_override("separation", maxi(6, roundi(12.0 * ajustement)))
	if _est_page_cartes():                              # Pages de cartes : pas de cadre autour, les cartes flottent sur le fond sombre.
		cadre.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	else:                                               # Pages de liste : le cadre du sac (fond sombre, bord doré).
		cadre.add_theme_stylebox_override("panel", StyleMenu.fenetre(_taille(8)))
	for b in boutons:                                   # Chaque bouton :
		b.add_theme_font_size_override("font_size", _taille(12))       # sa police (15 en « normal »),
		if not b is CartePartie:                        # (les cartes ont leur propre taille fixe)
			b.custom_minimum_size.x = _taille(150)                     # une largeur commune (la liste reste bien rangée).
	var police_aide := aide.get_theme_font("font")      # L'aide : la plus grande taille qui tient sur une ligne.
	var taille_aide := maxi(6, Reglages.police(8))      # (sa taille demandée)
	while taille_aide > 6 and police_aide.get_string_size(aide.text, HORIZONTAL_ALIGNMENT_LEFT, -1, taille_aide).x > ecran.x - 8.0:
		taille_aide -= 1                                # (trop large : un cran plus petit)
	aide.add_theme_font_size_override("font_size", taille_aide)        # (sa taille)
	aide.add_theme_constant_override("outline_size", maxi(2, taille_aide / 3))   # (son contour)
	centre.offset_bottom = -(police_aide.get_height(taille_aide) + 8.0)   # Le menu se centre AU-DESSUS de l'aide (jamais dessous).


# Met à jour les textes des boutons et la surbrillance du choix en cours.
func _maj_selection() -> void:
	var marge := Reglages.taille_interface(4) * ajustement   # L'espace intérieur des boutons (suit la taille du texte).
	var transparent := Color(0, 0, 0, 0)                # (pas de fond, pas de bordure)
	# LARGEUR FIXE (bug signalé le 2026-12-07 : le cadre s'agrandissait sur « Aller à une étape de l'histoire ») :
	# tous les boutons prennent la largeur du plus long texte AVEC ses flèches, donc rien ne bouge quand on change de choix.
	var largeur := float(_taille(150))                  # (au moins la largeur commune)
	for i in boutons.size():                            # Chaque choix (sauf les grandes cartes)...
		if boutons[i] is CartePartie:
			continue
		var police := boutons[i].get_theme_font("font")                 # ... sa police,
		var taille := boutons[i].get_theme_font_size("font_size")       # ... sa taille,
		var avec_fleches := "►  %s  ◄" % _texte_entree(entrees[i])      # ... son texte le plus long (choisi),
		largeur = maxf(largeur, police.get_string_size(avec_fleches, HORIZONTAL_ALIGNMENT_LEFT, -1, taille).x + 2.0 * marge + 4.0)   # la plus grande.
	for b in boutons:                                   # La même largeur pour tous les boutons de texte.
		if not b is CartePartie:
			b.custom_minimum_size.x = largeur
	for i in boutons.size():                            # Chaque bouton...
		var b := boutons[i]
		var choisi_ici := i == choix                    # ... est-il le choix en cours ?
		if b is CartePartie:                            # Grande carte de partie :
			(b as CartePartie).appliquer_style(choisi_ici, echelle_cartes)
			continue
		var reglage := _est_reglage(entrees[i]["id"])   # (Un réglage a déjà ses flèches ◄ ►.)
		b.text = ("►  %s  ◄" if choisi_ici and not reglage else "%s") % _texte_entree(entrees[i])   # (des flèches autour du choix en cours)
		var style := StyleMenu.carte(true, true, marge) if choisi_ici else StyleMenu.boite(transparent, transparent, 1, marge)   # Choix en cours : style du sac (lueur dorée).
		for etat in ["normal", "hover", "pressed", "disabled"]:   # Le même style dans tous les états (c'est nous qui gérons la surbrillance).
			b.add_theme_stylebox_override(etat, style)
		var couleur := StyleMenu.OR if choisi_ici else StyleMenu.TEXTE   # Le texte : doré pour le choix en cours, crème sinon.
		for nom in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:   # (la même couleur dans tous les états)
			b.add_theme_color_override(nom, couleur)
		b.add_theme_color_override("font_disabled_color", StyleMenu.ETEINT)   # Un choix grisé : texte éteint.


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
	var action := id.get_slice(":", 0)                  # Le genre de choix (« effacer » pour « effacer:2 »)...
	var n := int(id.get_slice(":", 1)) if id.contains(":") else 0   # ... et son emplacement (2).
	match action:
		"etapes", "reglages", "son", "affichage", "nouvelle", "charger", "effacer", "sauvegarder":   # Une page : on l'ouvre.
			if not id.contains(":"):                    # (Pas un choix « affichage:vie » qui a un sous-nom.)
				afficher_page(id)
				return
	match action:
		"retour", "non":                                # « Retour » ou « Non » : la page d'avant.
			revenir()
		"taille_texte", "zoom", "plein_ecran", "jauge_endurance", "montrer_casque":   # Un réglage : la valeur suivante.
			changer_reglage(id, 1)
		"affichage":                                    # Un élément d'affichage (« affichage:vie ») : Auto <-> Toujours.
			changer_reglage(id, 1)
		"oui":                                          # « Oui » à une question : on le fait.
			_executer(a_confirmer)
		"reprendre":                                    # (pause) Reprendre : le menu se ferme.
			fermer()
		"journal":                                      # (pause) Le journal de quêtes (le menu se ferme d'abord).
			var monde := get_tree().get_first_node_in_group("monde")
			fermer()
			if monde:
				JournalQuetes.ouvrir(monde)
		"menu_principal":                               # (pause) Retour au menu principal : on demande d'abord.
			confirmer("Quitter la partie ? Ce qui n'est pas sauvegardé sera perdu.", "menu_principal")
		"nouvelle":                                     # Nouvelle partie dans un emplacement déjà pris : on demande.
			if not Sauvegarde.infos(n).is_empty():
				confirmer("Remplacer la partie %d ? Elle sera perdue." % n, id)
			else:
				choisi.emit(id)
		"effacer":                                      # Effacer : on demande toujours.
			confirmer("Effacer la partie %d ? Elle sera perdue pour toujours." % n, id)
		"sauver":                                       # Sauvegarder par-dessus UNE AUTRE partie : on demande.
			if not Sauvegarde.infos(n).is_empty() and n != Sauvegarde.emplacement_actif:
				confirmer("Remplacer la partie %d par celle-ci ?" % n, id)
			else:
				_sauver(n)
		_:                                              # Les autres (continuer, charger:N, village, valcreux, quitter, étape:...) :
			choisi.emit(id)                             # on prévient jeu.gd, qui s'en occupe.


# Pose une question (page « confirmer ») : « Oui » fera "action", « Non » revient à la page d'avant.
func confirmer(texte_question: String, action: String) -> void:
	page_avant = page                                   # (on revient ici avec « Non »)
	question = texte_question                           # La question...
	a_confirmer = action                                # ... et ce qui se fera.
	afficher_page("confirmer")


# Fait ce qui a été confirmé par « Oui ».
func _executer(action: String) -> void:
	var n := int(action.get_slice(":", 1)) if action.contains(":") else 0   # (l'emplacement, s'il y en a un)
	match action.get_slice(":", 0):
		"menu_principal":                               # Retour au menu principal :
			fermer()                                    #   le menu pause se ferme,
			get_tree().call_group("jeu", "retour_menu_principal")   #   et jeu.gd ferme la partie.
		"nouvelle":                                     # Nouvelle partie (l'ancienne sera remplacée) : jeu.gd.
			choisi.emit(action)
		"effacer":                                      # Effacer la partie :
			Sauvegarde.effacer(n)
			afficher_page("charger" if Sauvegarde.existe_une_partie() else "principal")   #   (plus aucune partie : la page principale)
			montrer_message("Partie %d effacée." % n)
		"sauver":                                       # Sauvegarder par-dessus une autre partie.
			_sauver(n)


# Sauvegarde dans l'emplacement n, puis revient à la page principale avec un message (ou se ferme, depuis un autel).
func _sauver(n: int) -> void:
	var monde := get_tree().get_first_node_in_group("monde") as Monde   # Le monde (pour noter l'autel si besoin).
	var ancien_autel := Sauvegarde.dernier_autel.duplicate(true)       # (au cas où la sauvegarde échoue)
	if fermer_apres_sauvegarde and monde and monde.heros:               # Depuis un autel : on note le point de retour avant de sauver.
		Sauvegarde.noter_autel(monde.zone.scene_file_path if monde.zone else "", monde.heros.case, monde.heros.regard)
	var ok := Sauvegarde.sauver(n, "autel" if fermer_apres_sauvegarde else "manuelle")   # On sauvegarde (raison « autel » si depuis un autel)...
	if not ok and fermer_apres_sauvegarde:                             # (sauvegarde ratée : on ne garde pas l'autel)
		Sauvegarde.dernier_autel = ancien_autel
	if ok and fermer_apres_sauvegarde:                  # (depuis un autel : c'est fini)
		fermer()
		return
	afficher_page("principal")                          # ... et on revient à la page principale...
	montrer_message("Partie sauvegardée (partie %d)." % n if ok else "La sauvegarde n'a pas pu se faire.")   # ... avec le résultat.


# (pause) Ferme le menu : le jeu reprend.
func fermer() -> void:
	if mode == "pause" and is_inside_tree():            # Le jeu reprend comme avant le menu.
		get_tree().paused = _pause_avant
		_montrer_affichage_du_jeu(true)                 # (les cœurs et le nom du lieu reviennent)
	remove_from_group("menu_pause")                     # Il ne compte plus comme « ouvert » (on peut en rouvrir un tout de suite).
	queue_free()                                        # Le menu s'en va.


# (pause) Montre ou cache l'affichage du jeu par-dessus la carte (cœurs, pièces, nom du lieu, bandeau).
func _montrer_affichage_du_jeu(oui: bool) -> void:
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	if monde and monde.hud and monde.hud.get_parent() is CanvasLayer:
		(monde.hud.get_parent() as CanvasLayer).visible = oui


# Revient à la page d'avant (la page principale en général), sur le choix qui avait ouvert cette page.
# En pause, sur la page principale : le menu se ferme (on reprend le jeu).
func revenir() -> void:
	if page == "principal":                             # Déjà sur la page principale :
		if mode == "pause":                             #   en pause : on reprend le jeu.
			Sons.jouer_effet("menu_retour")
			fermer()
		return
	Sons.jouer_effet("menu_retour")                     # (petit son de retour)
	var ancienne := page                                # La page qu'on quitte...
	var avant := {"son": "reglages", "affichage": "reglages", "effacer": "charger"}.get(ancienne, "principal") as String   # ... la page d'avant...
	if ancienne == "confirmer":                         # (une question : la page d'où elle venait)
		avant = page_avant
		ancienne = page_avant
	if fermer_apres_sauvegarde and ancienne == "sauvegarder":   # (depuis un autel : Retour ferme le menu)
		fermer()
		return
	afficher_page(avant)                                # ... on y revient...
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
	elif id == "plein_ecran":                           # Fenêtre <-> plein écran (2 valeurs : ◄ et ► font pareil).
		Reglages.changer_plein_ecran(not Reglages.plein_ecran)   # (appliqué et enregistré)
	elif id == "jauge_endurance":                       # L'endurance : rond <-> barre.
		var i := Reglages.JAUGES_ENDURANCE.find(Reglages.jauge_endurance)
		Reglages.changer_jauge_endurance(Reglages.JAUGES_ENDURANCE[posmod(i + pas, Reglages.JAUGES_ENDURANCE.size())])   # (appliqué et enregistré)
	elif id == "montrer_casque":                        # Casque visible <-> caché (2 valeurs : ◄ et ► font pareil).
		Reglages.changer_montrer_casque(not Reglages.montrer_casque)   # (appliqué et enregistré)
	elif id.begins_with("volume:"):                     # Un volume : ± 10 % (s'arrête à 0 % et 100 %, sans boucler).
		var nom_bus := id.trim_prefix("volume:")        # (Musique, Ambiance, Effets ou Voix)
		var dixiemes := clampi(roundi(Reglages.volumes[nom_bus] * 10.0) + pas, 0, 10)   # Le cran voisin, borné entre 0 et 10 (0 % à 100 %).
		Reglages.changer_volume(nom_bus, dixiemes / 10.0)   # ... appliqué au bus et enregistré.
		Sons.jouer_effet("menu_deplacer")               # (on entend le nouveau volume des effets)
	elif id.begins_with("affichage:"):                  # Un élément d'affichage : Auto <-> Toujours.
		var quoi := id.trim_prefix("affichage:")        # ("vie", "pieces", "acces_rapide" ou "taches")
		var i := Reglages.AFFICHAGES_POSSIBLES.find(Reglages.affichage.get(quoi, "auto"))
		Reglages.changer_affichage(quoi, Reglages.AFFICHAGES_POSSIBLES[posmod(i + pas, Reglages.AFFICHAGES_POSSIBLES.size())])
	_maj_selection()                                    # (le texte montre la nouvelle valeur)


# Vrai si ce choix est un réglage qui se change avec ◄ ► (taille du texte, zoom, volumes).
func _est_reglage(id: String) -> bool:
	return id in ["taille_texte", "zoom", "plein_ecran", "jauge_endurance", "montrer_casque"] or id.begins_with("volume:") or id.begins_with("affichage:")


# ------------------------------------------------------------------ COMMANDES ET ANIMATION

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("haut", true) or event.is_action_pressed("ui_up", true):         # Haut (on peut rester appuyé).
		deplacer(-1)
	elif event.is_action_pressed("bas", true) or event.is_action_pressed("ui_down", true):      # Bas.
		deplacer(1)
	elif event.is_action_pressed("gauche", true) or event.is_action_pressed("ui_left", true):   # Gauche : réglage ou carte précédente.
		var id: String = entrees[choix]["id"]
		if _est_reglage(id):
			changer_reglage(id, -1)
		elif _est_page_cartes():
			deplacer(-1)
	elif event.is_action_pressed("droite", true) or event.is_action_pressed("ui_right", true):   # Droite : réglage ou carte suivante.
		var id: String = entrees[choix]["id"]
		if _est_reglage(id):
			changer_reglage(id, 1)
		elif _est_page_cartes():
			deplacer(1)
	elif (event.is_action_pressed("interagir") or event.is_action_pressed("ui_accept")) and not event is InputEventMouseButton:   # Entrée, E, Espace, bouton A.
		activer(choix)                                  # On valide le choix en cours.
	elif event.is_action_pressed("annuler") or event.is_action_pressed("menu") or event.is_action_pressed("ui_cancel"):   # Retour, Échap, bouton B.
		revenir()                                       # On revient à la page principale.
	else:
		return                                          # Pas une de nos commandes : on laisse passer (F1, F2, F12...).
	if not is_inside_tree():                            # Ce choix vient de fermer le menu (« Jouer ») : plus d'écran à prévenir (erreur du journal, 11/12).
		return
	get_viewport().set_input_as_handled()               # Commande utilisée : personne d'autre ne la reçoit.


# À chaque image : l'image de fond glisse lentement d'un bord à l'autre (et revient).
func _process(delta: float) -> void:
	if mode == "pause":                                 # (En pause : pas d'image de fond à faire glisser.)
		return
	temps += delta                                      # Le temps passe...
	var ecran := get_viewport().get_visible_rect().size # La taille de l'écran du jeu.
	var agrandi := maxf(1.0, 1.15 * maxf(ecran.x / image_fond.size.x, ecran.y / image_fond.size.y))   # Agrandie si l'écran est grand (zoom « large ») : elle couvre tout, et dépasse un peu pour glisser.
	image_fond.scale = Vector2(agrandi, agrandi)        # (sa taille à l'écran)
	var surplus := (image_fond.size * agrandi - ecran).max(Vector2.ZERO)   # Ce qui dépasse de l'écran (en largeur, en hauteur).
	var avance := 0.5 - 0.5 * cos(temps * VITESSE_FOND) # Va-et-vient tout doux, de 0 à 1 et retour.
	image_fond.position = (-surplus * Vector2(avance, 0.35 + 0.3 * avance)).round()   # (de gauche à droite, en descendant un peu ; au pixel près)
