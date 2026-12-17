# terminal_dev.gd : le TERMINAL DE DÉVELOPPEUR, ouvert ou fermé par la touche ² (uniquement en version de développement).
# Il apparaît en bas de l'écran, met le jeu en pause, affiche les 8 dernières lignes de réponse et un champ de saisie.
# Commandes : aide, meteo, heure, aller, soin, pieces, objet, drapeau, affinite, endurance, xp, essai, sprint, vitesse, force, invincible, god, efface.

class_name TerminalDev   # Utilisable partout sous le nom « TerminalDev ».
extends CanvasLayer      # Une couche d'interface, au-dessus de toutes les autres fenêtres.

signal ferme             # Envoyé quand le terminal se ferme.

const MAX_LIGNES := 8                                           # Nombre maximum de lignes affichées en réponse.
const MAX_HISTORIQUE := 50                                      # Nombre maximum de commandes gardées en mémoire.
const GROUPE := &"terminal_dev"                                 # Le groupe qui permet de retrouver le terminal ouvert.
const FOND := Color(0.05, 0.05, 0.08, 0.92)                     # Le fond sombre du terminal.
const BORD := Color(0.78, 0.64, 0.38, 0.9)                      # Le contour doré, discret, comme les cadres du jeu.
const OR := Color(0.95, 0.8, 0.45)                              # La couleur dorée de l'invite « > ».
const TEXTE := Color(0.96, 0.93, 0.86)                          # La couleur du texte des réponses.
const TEXTE_SUGGESTIONS := Color(0.84, 0.80, 0.68)              # La couleur plus douce de la liste sous la ligne.
const ACCENTS_SOURCES := "àâäéèêëîïôöùûüç"                      # Lettres accentuées reconnues pour la recherche Tab.
const ACCENTS_CIBLES := "aaaeeeeiioouuuc"                       # Équivalents sans accent pour comparer les préfixes.

# Toutes les commandes reconnues, dans l'ordre alphabétique pour la complétion Tab.
const COMMANDES: Array[String] = [
	"affinite",
	"aide",
	"aller",
	"drapeau",
	"efface",
	"endurance",
	"essai",                                                    # Commande « essai <n> » pour les bacs à sable.
	"force",
	"god",                                                      # Commande « god » : sprint, force et invincible ensemble ou séparément.
	"heure",
	"invincible",
	"meteo",
	"objet",
	"pieces",
	"soin",
	"sprint",
	"vitesse",                                                  # Commande « vitesse <1-4> » : essai de la vitesse de marche (#7).
	"xp",
]
# Les commandes qui attendent un mot après elles (Tab ajoute un espace après une complétion unique).
const COMMANDES_AVEC_SUITE := ["affinite", "aller", "drapeau", "essai", "heure", "meteo", "objet", "pieces", "vitesse", "xp"]   # Commandes suivies d'un argument.
# Les PNJ connus qui n'ont pas encore d'entrée dans jeu/dialogues/ (pour compléter « affinite » partout).
const PNJ_COMPLEMENTAIRES := [
	"Bertrand",
	"Brunn le forgeron",
	"Le vieux Tobias",
	"Margot Gaudin",
	"Osric",
	"Tessa",
]

# Tous les bacs à sable accessibles par « aller bac <nom> » : nom -> [scène, case d'arrivée, regard].
const BACS := {
	"principal": ["res://jeu/essai/bac_a_sable.tscn", Vector2i(1, 10), Vector2i.RIGHT],
	"combat": ["res://jeu/essai/bac_a_sable_combat.tscn", Vector2i(1, 11), Vector2i.RIGHT],
	"dialogues": ["res://jeu/essai/bac_a_sable_dialogues.tscn", Vector2i(1, 11), Vector2i.RIGHT],
	"meteo": ["res://jeu/essai/bac_a_sable_meteo.tscn", Vector2i(1, 11), Vector2i.RIGHT],
	"boutique": ["res://jeu/essai/bac_a_sable_boutique.tscn", Vector2i(1, 11), Vector2i.RIGHT],
	"sauvegarde": ["res://jeu/essai/bac_a_sable_sauvegarde.tscn", Vector2i(1, 11), Vector2i.RIGHT],
	"horaires": ["res://jeu/essai/bac_a_sable_horaires.tscn", Vector2i(1, 11), Vector2i.RIGHT],
	"scenes": ["res://jeu/essai/bac_a_sable_scenes.tscn", Vector2i(1, 11), Vector2i.RIGHT],
	"emotes": ["res://jeu/essai/bac_a_sable_emotes.tscn", Vector2i(1, 11), Vector2i.RIGHT],
	"pousser": ["res://jeu/essai/bac_a_sable_pousser.tscn", Vector2i(1, 11), Vector2i.RIGHT],
	"interieur": ["res://jeu/essai/bac_a_sable_interieur.tscn", Vector2i(-1, -1), Vector2i.UP],
	"donjon": ["res://jeu/essai/bac_a_sable_sauvegarde_donjon.tscn", Vector2i(-1, -1), Vector2i.UP],
	"faim": ["res://jeu/essai/bac_a_sable_faim.tscn", Vector2i(1, 11), Vector2i.RIGHT],
	"compagnons": ["res://jeu/essai/bac_a_sable_compagnons.tscn", Vector2i(1, 11), Vector2i.RIGHT],
}

# Réglages de confort et de triche en développement (jamais sauvegardés).
static var sprint_infini := false                               # Vrai : course infinie (l'endurance ne baisse plus).
static var force_infinie := false                               # Vrai : dégâts infinis (chaque coup met l'ennemi à 0 PV).
static var invincible := false                                  # Vrai : le héros ne perd plus de PV en combat.
# Les vitesses de marche à comparer (essai #7, en pixels par seconde ; une case = 32 px) : 1 = celle du jeu, puis plus rapide.
const VITESSES_ESSAI := [120.0, 140.0, 160.0, 180.0]

var lignes: Array[String] = []                                  # Les dernières lignes affichées (au plus MAX_LIGNES).
var historique: Array[String] = []                              # Les commandes déjà tapées (Flèche haut).
var index_historique := 0                                       # La place courante dans l'historique.
var _pause_avant := false                                       # Le jeu était-il déjà en pause avant l'ouverture ?
var _niveau_gagne_en_attente := false                           # Vrai si un niveau a été gagné (fenêtre du Système à ouvrir à la fermeture).
var _completions: Array[String] = []                            # Les propositions en cours lors d'appuis répétés sur Tab.
var _completion_base := ""                                      # Le début de la ligne conservé avant le mot complété.
var _completion_index := 0                                      # L'élément actuellement choisi dans _completions.
var _completion_attendu := ""                                   # Le texte posé par Tab (pour détecter une retouche).

var cadre: PanelContainer                                       # Le panneau ancré en bas de l'écran.
var sortie: Label                                               # L'affichage des 8 dernières lignes de réponse.
var invite: Label                                               # Le signe « > » devant la zone de saisie.
var saisie: LineEdit                                            # Le champ où le développeur tape sa commande.
var suggestions: Label                                          # La liste des possibilités affichée sous la ligne.


# Renvoie le terminal déjà ouvert dans l'arbre (ou null s'il n'y en a pas).
static func ouvert(arbre: SceneTree) -> CanvasLayer:
	if arbre == null:                                           # Pas d'arbre : rien d'ouvert.
		return null
	for noeud: Node in arbre.get_nodes_in_group(GROUPE):        # On cherche un terminal encore actif...
		if noeud is CanvasLayer and not noeud.is_queued_for_deletion():
			return noeud as CanvasLayer                         # ... et on le renvoie.
	return null


# Ouvre le terminal (seulement en version de développement, un seul à la fois).
static func ouvrir(parent: Node) -> CanvasLayer:
	if not OS.is_debug_build() or parent == null or not parent.is_inside_tree():
		return null                                             # Interdit hors version de développement.
	var deja := ouvert(parent.get_tree())                       # Déjà ouvert :
	if deja != null:
		return deja                                             #   on garde le même.
	var terminal: CanvasLayer = new()                           # Sinon on crée le terminal...
	parent.add_child(terminal)                                  # ... et on l'ajoute au parent.
	return terminal


# Ouvre le terminal s'il est fermé, ou le ferme s'il est déjà ouvert.
static func basculer(parent: Node) -> CanvasLayer:
	if not OS.is_debug_build() or parent == null or not parent.is_inside_tree():
		return null                                             # Interdit hors version de développement.
	var deja := ouvert(parent.get_tree())                       # S'il est déjà ouvert :
	if deja != null:
		deja.call(&"fermer")                                    #   on le ferme.
		return null
	return ouvrir(parent)                                       # Sinon on l'ouvre.


# Construit l'interface en bas de l'écran et met le jeu en pause.
func _ready() -> void:
	add_to_group(GROUPE)                                        # Enregistré pour pouvoir le retrouver.
	layer = 130                                                 # Au-dessus de toutes les fenêtres du jeu.
	process_mode = Node.PROCESS_MODE_ALWAYS                     # Continue de fonctionner pendant la pause.
	_pause_avant = get_tree().paused                            # Mémorise si le jeu était déjà en pause.
	get_tree().paused = true                                    # Met le jeu en pause.
	_construire_interface()                                     # Fabrique le cadre, la sortie et le champ de saisie.
	_appliquer_taille()                                         # Applique la taille de police actuelle...
	Reglages.taille_texte_changee.connect(_appliquer_taille)    # ... et s'adapte si le réglage change.
	saisie.grab_focus.call_deferred()                           # Donne le focus au champ dès la fin de l'image.


# Gère la fermeture (² ou Échap) et la navigation dans l'historique (Flèche haut / bas).
func _input(event: InputEvent) -> void:
	if is_queued_for_deletion() or not (event is InputEventKey):   # Seulement les touches clavier, tant qu'on est actif.
		return
	var touche := event as InputEventKey                        # Typage explicite de l'événement clavier.
	if not touche.pressed:                                      # On ne réagit qu'à l'appui.
		return
	if not touche.echo and (touche.physical_keycode == KEY_QUOTELEFT or touche.keycode == KEY_ESCAPE or event.is_action_pressed(&"menu")):
		fermer()                                                # ² ou Échap ferme le terminal.
		if get_viewport():                                      # Empêche le caractère « ² » de s'écrire ou le menu pause d'ouvrir.
			get_viewport().set_input_as_handled()
		return
	if touche.keycode == KEY_TAB:                               # Tab : complétion sans jamais quitter le champ de texte.
		completer_tab(-1 if touche.shift_pressed else 1)
		if get_viewport():
			get_viewport().set_input_as_handled()
		return
	if touche.keycode == KEY_UP:                                # Flèche haut : commande précédente.
		historique_precedent()
		if get_viewport():
			get_viewport().set_input_as_handled()
		return
	if touche.keycode == KEY_DOWN:                              # Flèche bas : commande suivante.
		historique_suivant()
		if get_viewport():
			get_viewport().set_input_as_handled()


# Complète la commande ou l'argument en cours avec Tab (pas = +1 pour Tab, -1 pour Maj+Tab).
func completer_tab(pas := 1) -> void:
	if saisie == null:                                          # Sécurité si l'interface n'est pas construite.
		return
	if saisie.is_inside_tree():                                 # Garde le focus dans le champ de texte.
		saisie.grab_focus()
	if _completions.size() > 1 and saisie.text == _completion_attendu:
		_completion_index = posmod(_completion_index + pas, _completions.size())
		_appliquer_suggestion(_completions[_completion_index], false)
		_afficher_suggestions()
		return
	var analyse := _analyser_completion(saisie.text)            # Cherche ce qu'on peut compléter à cette position.
	var candidats: Array[String] = analyse["candidats"]
	if candidats.is_empty():                                    # Aucune proposition : on efface l'ancienne liste.
		_reinitialiser_completion()
		return
	_completion_base = analyse["base"]
	_completions = candidats
	_completion_index = 0
	if candidats.size() == 1:                                   # Une seule possibilité : on complète directement.
		_appliquer_suggestion(candidats[0], bool(analyse["espace_si_unique"]))
		_reinitialiser_completion()
		return
	_appliquer_suggestion(candidats[0], false)                  # Plusieurs possibilités : on pose la 1re...
	_afficher_suggestions()                                     # ... et on montre la liste sous la ligne.


# Ferme le terminal, rend la pause d'avant, puis ouvre la fenêtre du Système si un niveau a été gagné.
func fermer() -> void:
	if is_queued_for_deletion():                                # Évite une double fermeture.
		return
	var ouvrir_stats := _niveau_gagne_en_attente                # Retient s'il faut ouvrir la fenêtre du Système.
	_niveau_gagne_en_attente = false                            # Évite toute réouverture en cas de double appel.
	var arbre := get_tree() if is_inside_tree() else null       # L'arbre de scène courant (si encore attaché).
	if arbre != null:                                           # Rend la pause d'avant (sauf si la fenêtre du Système est déjà ouverte).
		var stats_ouvertes := not arbre.get_nodes_in_group(&"fenetre_stats").is_empty()
		if not stats_ouvertes:
			arbre.paused = _pause_avant                         # Rend la pause d'avant AVANT d'ouvrir la fenêtre du Système.
	ferme.emit()                                                # Prévient ceux qui écoutent la fermeture.
	queue_free()                                                # Supprime la fenêtre proprement.
	if ouvrir_stats and arbre != null:                          # Un niveau a été gagné : ouvre la fenêtre du Système après avoir rendu la pause.
		_ouvrir_fenetre_stats_niveau(arbre)


# Remplit le champ avec la commande précédente de l'historique.
func historique_precedent() -> void:
	_reinitialiser_completion()                                 # Cache la liste Tab si on remonte dans l'historique.
	if historique.is_empty():                                   # Rien dans l'historique : on ne fait rien.
		return
	if index_historique > 0:                                    # On recule d'un cran si possible.
		index_historique -= 1
	saisie.text = historique[index_historique]                  # Affiche la commande retrouvée...
	saisie.caret_column = saisie.text.length()                  # ... et place le curseur à la fin.


# Avance vers la commande suivante de l'historique (ou vide le champ à la fin).
func historique_suivant() -> void:
	_reinitialiser_completion()                                 # Cache la liste Tab si on descend dans l'historique.
	if historique.is_empty():                                   # Rien dans l'historique : rien à faire.
		return
	if index_historique < historique.size() - 1:                # Il reste une commande plus récente :
		index_historique += 1                                   #   on avance d'un cran,
		saisie.text = historique[index_historique]              #   on l'affiche,
		saisie.caret_column = saisie.text.length()              #   et on place le curseur à la fin.
	else:                                                       # On est revenu tout en bas :
		index_historique = historique.size()                    #   prêt pour une nouvelle commande,
		saisie.text = ""                                        #   champ vidé.


# Exécute une commande tapée en texte brut, ajoute la réponse aux 8 lignes et renvoie le message.
func executer(texte: String) -> String:
	var brut := texte.strip_edges()                             # Retire les espaces au début et à la fin.
	if brut.is_empty():                                         # Ligne vide : rien à exécuter.
		return ""
	if historique.is_empty() or historique[historique.size() - 1] != brut:
		historique.append(brut)                                 # Ajoute à l'historique (sans doublon consécutif).
	if historique.size() > MAX_HISTORIQUE:                      # Limite la mémoire de l'historique.
		historique.pop_front()
	index_historique = historique.size()                        # Réinitialise le curseur d'historique en bas.
	var morceaux := _decouper(brut)                             # Découpe en commande + arguments (gère les guillemets).
	if morceaux.is_empty():                                     # Sécurité si rien n'a été extrait.
		return ""
	var cmd := morceaux[0].to_lower()                           # Le nom de la commande, en minuscules.
	var args := morceaux.slice(1)                               # Les arguments qui suivent.
	var reponse := _traiter_commande(cmd, args)                 # Lance la commande et récupère la réponse.
	if reponse != "":                                           # Affiche la réponse (sauf « efface » qui vide tout).
		_ajouter_reponse(reponse)
	return reponse


# ------------------------------------------------------------------ INTERFACE

# Fabrique le cadre ancré en bas de l'écran, la zone de réponse et le champ de saisie.
func _construire_interface() -> void:
	cadre = PanelContainer.new()                                # Le cadre du terminal, en bas de l'écran.
	cadre.anchor_left = 0.0                                     # Collé au bord gauche...
	cadre.anchor_right = 1.0                                    # ... jusqu'au bord droit,
	cadre.anchor_top = 1.0                                      # ... ancré tout en bas,
	cadre.anchor_bottom = 1.0
	cadre.grow_horizontal = Control.GROW_DIRECTION_BOTH
	cadre.grow_vertical = Control.GROW_DIRECTION_BEGIN          # ... et pousse vers le haut selon le contenu.
	cadre.offset_left = 8.0                                     # Petites marges sur les côtés et en bas.
	cadre.offset_right = -8.0
	cadre.offset_top = 0.0
	cadre.offset_bottom = -8.0
	cadre.add_theme_stylebox_override(&"panel", _style_cadre())
	add_child(cadre)
	var colonne := VBoxContainer.new()                          # Les réponses au-dessus, la saisie dessous.
	colonne.add_theme_constant_override(&"separation", 4)
	cadre.add_child(colonne)
	sortie = Label.new()                                        # La zone des 8 dernières lignes de réponse.
	sortie.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART       # Coupe proprement les lignes trop longues.
	sortie.add_theme_color_override(&"font_color", TEXTE)
	sortie.visible = false                                      # Cachée tant qu'aucune ligne n'est affichée.
	colonne.add_child(sortie)
	var ligne_saisie := HBoxContainer.new()                     # La barre du bas : « > » + champ de texte.
	ligne_saisie.add_theme_constant_override(&"separation", 4)
	colonne.add_child(ligne_saisie)
	invite = Label.new()                                        # L'invite dorée « > ».
	invite.text = ">"
	invite.add_theme_color_override(&"font_color", OR)
	ligne_saisie.add_child(invite)
	saisie = LineEdit.new()                                     # Le champ de saisie de la commande.
	saisie.size_flags_horizontal = Control.SIZE_EXPAND_FILL     # Prend toute la largeur restante.
	saisie.placeholder_text = "Tape une commande (aide) · Échap ou ² pour fermer"
	saisie.focus_next = ^"."                                    # Empêche Tab de déplacer le focus hors du champ.
	saisie.focus_previous = ^"."                                # Empêche Maj+Tab de quitter aussi le champ.
	saisie.add_theme_color_override(&"font_color", TEXTE)
	saisie.add_theme_color_override(&"font_placeholder_color", Color(0.65, 0.62, 0.56, 0.7))
	saisie.add_theme_stylebox_override(&"normal", _style_saisie())
	saisie.add_theme_stylebox_override(&"focus", _style_saisie())
	saisie.text_submitted.connect(_sur_validation)              # Appui sur Entrée : exécute la commande.
	saisie.text_changed.connect(_sur_texte_modifie)             # Retouche manuelle : réinitialise la liste Tab.
	saisie.keep_editing_on_text_submit = true                   # Garde le champ en mode édition après Entrée.
	ligne_saisie.add_child(saisie)
	suggestions = Label.new()                                   # La liste des possibilités Tab, juste sous la ligne.
	suggestions.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # Coupe proprement les longues listes sur 640 px.
	suggestions.add_theme_color_override(&"font_color", TEXTE_SUGGESTIONS)
	suggestions.visible = false                                 # Cachée tant qu'il n'y a pas plusieurs choix Tab.
	colonne.add_child(suggestions)


# Style sombre à bord doré du cadre du terminal.
func _style_cadre() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()                                 # Un rectangle plat à bordure.
	s.bg_color = FOND                                           # Fond sombre quasi opaque.
	s.border_color = BORD                                       # Bordure dorée.
	s.set_border_width_all(1)                                   # Bordure fine de 1 pixel.
	s.set_corner_radius_all(4)                                  # Coins légèrement arrondis.
	s.content_margin_left = 8                                   # Marges intérieures confortables.
	s.content_margin_right = 8
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	return s


# Style discret du champ de saisie.
func _style_saisie() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()                                 # Fond très sombre pour détacher la ligne active.
	s.bg_color = Color(0.02, 0.02, 0.04, 0.85)
	s.border_color = Color(0.5, 0.42, 0.26, 0.6)
	s.set_border_width_all(1)
	s.set_corner_radius_all(3)
	s.content_margin_left = 6
	s.content_margin_right = 6
	s.content_margin_top = 2
	s.content_margin_bottom = 2
	return s


# Adapte la taille des textes au réglage « taille du texte ».
func _appliquer_taille() -> void:
	var taille := Reglages.police(9)                            # Taille lisible et compacte en 640×360.
	sortie.add_theme_font_size_override(&"font_size", taille)
	invite.add_theme_font_size_override(&"font_size", taille)
	saisie.add_theme_font_size_override(&"font_size", taille)
	suggestions.add_theme_font_size_override(&"font_size", Reglages.police(8))


# Appelé quand le développeur appuie sur Entrée dans le champ de saisie.
func _sur_validation(texte: String) -> void:
	_reinitialiser_completion()                                 # Cache les suggestions avant d'exécuter.
	saisie.clear()                                              # Vide le champ immédiatement.
	executer(texte)                                             # Exécute la commande tapée.
	if not is_queued_for_deletion():                            # Garde le focus prêt pour la commande suivante.
		saisie.grab_focus.call_deferred()


# Appelé quand le développeur modifie le texte à la main.
func _sur_texte_modifie(nouveau_texte: String) -> void:
	if nouveau_texte != _completion_attendu:                    # Si la retouche ne vient pas de Tab...
		_reinitialiser_completion()                             # ... on ferme la liste de suggestions.


# Ajoute un texte à l'affichage en ne gardant que les 8 dernières lignes.
func _ajouter_reponse(texte: String) -> void:
	for ligne: String in texte.split("\n"):                     # Chaque ligne du message...
		lignes.append(ligne)                                    # ... est ajoutée à la suite.
	if lignes.size() > MAX_LIGNES:                              # On ne garde que les 8 dernières lignes.
		lignes = lignes.slice(lignes.size() - MAX_LIGNES)
	_rafraichir_sortie()


# Met à jour le texte affiché dans le label de sortie.
func _rafraichir_sortie() -> void:
	sortie.text = "\n".join(lignes)                             # Joint les lignes conservées.
	sortie.visible = not lignes.is_empty()                      # Cache la zone si tout a été effacé.


# ------------------------------------------------------------------ ANALYSE ET COMMANDES

# Découpe une commande en mots, en gardant ensemble les mots entre guillemets "...".
func _decouper(texte: String) -> Array[String]:
	var resultat: Array[String] = []                            # Les morceaux extraits.
	var courant := ""                                           # Le mot en cours de lecture.
	var dans_guillemets := false                                # Vrai si on lit entre guillemets.
	var a_un_mot := false                                       # Retient même un mot vide « "" ».
	for i: int in texte.length():                               # Parcourt caractère par caractère.
		var c := texte[i]
		if c == "\"":                                           # Guillemet : ouvre ou ferme un bloc.
			dans_guillemets = not dans_guillemets
			a_un_mot = true
		elif (c == " " or c == "\t") and not dans_guillemets:   # Espace dehors : fin du mot courant.
			if a_un_mot:
				resultat.append(courant)
				courant = ""
				a_un_mot = false
		else:                                                   # Lettre normale : ajoutée au mot.
			courant += c
			a_un_mot = true
	if a_un_mot:                                                # Dernier mot à la fin de la chaîne.
		resultat.append(courant)
	return resultat


# Dirige la commande vers la bonne fonction, ou renvoie un message clair si elle est inconnue.
func _traiter_commande(cmd: String, args: Array[String]) -> String:
	match cmd:
		"aide":
			return _cmd_aide(args)
		"meteo":
			return _cmd_meteo(args)
		"heure":
			return _cmd_heure(args)
		"aller":
			return _cmd_aller(args)
		"soin":
			return _cmd_soin(args)
		"pieces":
			return _cmd_pieces(args)
		"objet":
			return _cmd_objet(args)
		"drapeau":
			return _cmd_drapeau(args)
		"affinite":
			return _cmd_affinite(args)
		"endurance":
			return _cmd_endurance(args)
		"xp":
			return _cmd_xp(args)
		"essai":                                                # Lance l'action d'essai n du bac à sable en cours.
			return _cmd_essai(args)
		"sprint":
			return _cmd_sprint(args)
		"vitesse":                                              # Essai de la vitesse de marche du héros.
			return _cmd_vitesse(args)
		"force":
			return _cmd_force(args)
		"invincible":
			return _cmd_invincible(args)
		"god":
			return _cmd_god(args)
		"efface":
			return _cmd_efface(args)
		_:
			return "Commande inconnue « %s ». Tape « aide » pour voir la liste." % cmd


# Commande « aide » : liste toutes les commandes en moins de 8 lignes pour tout voir d'un coup.
func _cmd_aide(args: Array[String]) -> String:
	if not args.is_empty():                                     # Aucun argument attendu.
		return "La commande « aide » ne prend pas d'argument."
	return "\n".join([
		"Commandes disponibles :",
		"  aide | efface | soin | endurance | essai <n> | vitesse <1-4>",   # Les commandes courtes (vitesse : essai de marche, 1 = normale).
		"  meteo <clair|nuageux|pluie|brouillard|orage|hasard>",
		"  heure <0-23> | aller <village|valcreux|bac nom>",
		"  pieces <n> | objet <id> [n] | xp <n|zero>",          # Garde l'aide complète en 7 lignes lisibles.
		"  drapeau <nom> [oui|non] | affinite <pnj> <0-10>",
		"  sprint | force | invincible [oui|non]",
		"  god [oui|non|immortel|force|sprint] [oui|non]",
	])


# Commande « meteo <clair|nuageux|pluie|brouillard|orage|hasard> ».
func _cmd_meteo(args: Array[String]) -> String:
	if args.size() != 1:                                        # Un seul argument requis.
		return "Usage : meteo <clair|nuageux|pluie|brouillard|orage|hasard>."
	var choix := args[0].to_lower()                             # Le temps demandé, en minuscules.
	if choix == "hasard":                                       # Retour au tirage normal du jour.
		Meteo.forcee = ""
		return "Météo remise au hasard (%s)." % Meteo.temps_actuel()
	if choix in Meteo.TEMPS:                                    # Un des 5 temps connus de Meteo.
		Meteo.forcee = choix
		return "Météo forcée : %s." % choix
	return "Météo inconnue « %s ». Choix : clair, nuageux, pluie, brouillard, orage, hasard." % args[0]


# Commande « heure <0-23> ».
func _cmd_heure(args: Array[String]) -> String:
	if args.size() != 1:                                        # Une seule heure attendue.
		return "Usage : heure <0-23>."
	if not args[0].is_valid_int():                              # Refus si ce n'est pas un entier.
		return "Heure invalide « %s » : donne un entier entre 0 et 23." % args[0]
	var h := int(args[0])                                       # Convertit en nombre entier.
	if h < 0 or h > 23:                                         # Vérifie les bornes 0 à 23.
		return "Heure hors limites (%d) : donne un entier entre 0 et 23." % h
	Horloge.regler(float(h))                                    # Règle l'horloge du jeu.
	return "Heure réglée à %s." % Horloge.texte()


# Commande « aller <village|valcreux|bac nom> ».
func _cmd_aller(args: Array[String]) -> String:
	if args.is_empty():                                         # Aucune destination fournie.
		return "Usage : aller <village|valcreux|bac nom>."
	var dest := args[0].to_lower()                              # La destination principale.
	if dest == "village":                                       # Le village d'essai.
		if args.size() != 1:
			return "Usage : aller village."
		return _voyager_vers(VillageEssai.CHEMIN, VillageEssai.DEPART, VillageEssai.DEPART_REGARD, "le village d'essai")
	if dest == "valcreux":                                      # Valcreux.
		if args.size() != 1:
			return "Usage : aller valcreux."
		var jeu := _noeud_jeu()                                 # Lit les constantes de Valcreux dans jeu.gd.
		if jeu == null:
			return "Impossible de voyager : le nœud principal du jeu est absent."
		return _voyager_vers(jeu.VALCREUX, jeu.DEPART_VALCREUX, Vector2i.DOWN, "Valcreux")
	if dest == "bac":                                           # Un bac à sable nommé.
		var liste_bacs := ", ".join(_noms_bacs())
		if args.size() != 2:
			return "Usage : aller bac <nom>. Disponibles : %s." % liste_bacs
		var nom_bac := args[1].to_lower()
		if not BACS.has(nom_bac):
			return "Bac à sable inconnu « %s ». Disponibles : %s." % [args[1], liste_bacs]
		var info: Array = BACS[nom_bac]
		return _voyager_vers(info[0], info[1], info[2], "le bac « %s »" % nom_bac)
	return "Destination inconnue « %s ». Choix : village, valcreux, bac <nom>." % args[0]


# Lance le voyage via jeu.gd (ferme le menu ou les autres fenêtres sans fermer le terminal).
func _voyager_vers(carte: String, case_depart: Vector2i, regard: Vector2i, nom_lieu: String) -> String:
	var jeu := _noeud_jeu()                                     # Récupère le nœud principal du jeu.
	if jeu == null or not jeu.has_method(&"aller"):
		return "Impossible de voyager : le nœud principal du jeu est absent."
	if jeu.has_method(&"_fermer_ecrans"):                       # Ferme menu/fenêtres qui bloqueraient l'arrivée.
		jeu._fermer_ecrans()
	_pause_avant = false                                        # Le jeu devra reprendre librement à la fermeture.
	if is_inside_tree():                                        # Garde le jeu en pause tant que le terminal est ouvert.
		get_tree().paused = true
	jeu.aller(carte, case_depart, regard)                       # Appelle directement jeu.gd aller().
	return "Voyage vers %s." % nom_lieu


# Commande « soin » : rend toute la vie et tous les PM.
func _cmd_soin(args: Array[String]) -> String:
	if not args.is_empty():                                     # Aucun argument attendu.
		return "La commande « soin » ne prend pas d'argument."
	EtatHeros.soigner_tout()                                    # Soigne PV et PM via EtatHeros.
	return "Soin complet : %d/%d PV, %d/%d PM." % [EtatHeros.pv, EtatHeros.pv_max(), Progression.pm, Progression.pm_max()]


# Commande « pieces <n> » : règle le nombre de pièces du héros.
func _cmd_pieces(args: Array[String]) -> String:
	if args.size() != 1:                                        # Une quantité attendue.
		return "Usage : pieces <n>."
	if not args[0].is_valid_int():                              # Refus si ce n'est pas un entier.
		return "Nombre de pièces invalide « %s » : donne un entier positif ou nul." % args[0]
	var n := int(args[0])                                       # Convertit en entier.
	if n < 0:                                                   # Refuse les montants négatifs.
		return "Le nombre de pièces ne peut pas être négatif."
	EtatHeros.pieces = n                                        # Met à jour le compteur d'EtatHeros.
	Sac.contenu.change.emit()                                   # Prévient l'affichage du sac s'il écoute.
	return "Pièces réglées à %d." % EtatHeros.pieces


# Commande « objet <id> [n] » : ajoute n exemplaires (1 par défaut) d'un objet du catalogue au sac.
func _cmd_objet(args: Array[String]) -> String:
	if args.is_empty() or args.size() > 2:                      # 1 ou 2 arguments attendus.
		return "Usage : objet <id> [n]."
	var id := args[0]                                           # Identifiant de l'objet.
	if not CatalogueObjets.existe(id):                          # Vérifie que l'objet existe bien.
		return "Objet inconnu « %s »." % id
	var n := 1                                                  # Quantité par défaut : 1.
	if args.size() == 2:                                        # Quantité précisée : on vérifie qu'elle vaut >= 1.
		if not args[1].is_valid_int() or int(args[1]) <= 0:
			return "Quantité invalide « %s » : donne un entier positif (au moins 1)." % args[1]
		n = int(args[1])
	var reste := Sac.ajouter(id, n)                             # Ajoute au sac via l'inventaire du héros.
	var ajoutes := n - reste                                    # Nombre réellement rangé dans le sac.
	if ajoutes == 0:                                            # Aucune place libre :
		return "Sac plein : impossible d'ajouter %s." % CatalogueObjets.nom(id, n)
	if reste > 0:                                               # Une partie seulement a tenu :
		return "Ajouté : %d × %s (sac plein, %d non rangé(s))." % [ajoutes, CatalogueObjets.nom(id, ajoutes), reste]
	return "Ajouté : %d × %s." % [n, CatalogueObjets.nom(id, n)]


# Commande « drapeau <nom> [oui|non] » : lève ou baisse un drapeau d'histoire.
func _cmd_drapeau(args: Array[String]) -> String:
	if args.is_empty() or args.size() > 2:                      # 1 ou 2 arguments attendus.
		return "Usage : drapeau <nom> [oui|non]."
	var nom := args[0]                                          # Le nom du drapeau.
	var etat := "oui" if args.size() == 1 else args[1].to_lower()   # Par défaut : oui (lever le drapeau).
	if etat == "oui":                                           # Active le drapeau.
		Dialogues.drapeaux[nom] = true
		return "Drapeau « %s » activé (oui)." % nom
	if etat == "non":                                           # Supprime le drapeau.
		Dialogues.drapeaux.erase(nom)
		return "Drapeau « %s » désactivé (non)." % nom
	return "Valeur invalide « %s » : écris oui ou non." % args[1]


# Commande « affinite <pnj> <0-10> » : règle l'affinité d'un personnage entre 0 et 10.
func _cmd_affinite(args: Array[String]) -> String:
	if args.size() < 2:                                         # Il faut au moins un nom et une note.
		return "Usage : affinite <pnj> <0-10>."
	var valeur_texte := args[args.size() - 1]                   # Le dernier mot est la valeur 0-10.
	var nom_pnj := " ".join(args.slice(0, args.size() - 1)).strip_edges()   # Le nom accepte aussi les espaces sans guillemets.
	if nom_pnj.is_empty():                                      # Nom vide refusé.
		return "Précise le nom du personnage : affinite <pnj> <0-10>."
	if not valeur_texte.is_valid_int():                         # Vérifie que la note est un entier.
		return "Affinité invalide « %s » : donne un entier entre 0 et 10." % valeur_texte
	var valeur := int(valeur_texte)                             # Convertit en entier.
	if valeur < Amitie.MINI or valeur > Amitie.MAXI:            # Vérifie les bornes 0 à 10.
		return "Affinité hors limites (%d) : donne un entier entre 0 et 10." % valeur
	Amitie.regler(nom_pnj, valeur)                              # Enregistre via Amitie.
	return "Affinité avec %s réglée à %d (%s)." % [nom_pnj, valeur, Amitie.palier(nom_pnj)]


# Commande « endurance » : remet la jauge d'endurance du héros au maximum.
func _cmd_endurance(args: Array[String]) -> String:
	if not args.is_empty():                                     # Aucun argument attendu.
		return "La commande « endurance » ne prend pas d'argument."
	var arbre := get_tree()                                     # Cherche le héros actuellement en jeu.
	var heros := arbre.get_first_node_in_group(&"heros") as Heros if arbre else null
	if heros == null or heros.endurance == null:                # Pas de héros (ex : menu de départ) :
		return "Aucun héros en jeu : entre d'abord dans une carte."
	heros.endurance.remplir()                                   # Remplit la jauge via Endurance.
	return "Endurance remise au maximum."


# Commande « xp <n|zero> » : donne n points d'XP (ouvre la fenêtre du Système à la fermeture si niveau gagné) ou remet au niveau 1.
func _cmd_xp(args: Array[String]) -> String:
	if args.size() != 1:                                        # Un seul argument attendu.
		return "Usage : xp <n|zero>."
	var arg := args[0]                                          # L'argument reçu (nombre ou « zero »).
	if _normaliser(arg) == "zero":                              # Remet la progression au niveau 1.
		Progression.reinitialiser()
		EtatHeros.pv = mini(EtatHeros.pv, EtatHeros.pv_max())   # Garde les PV dans le maximum du niveau 1.
		_niveau_gagne_en_attente = false                        # Annule l'ouverture en attente de la fenêtre du Système.
		return "Progression remise au niveau 1 (0 XP)."
	if not arg.is_valid_int():                                  # Vérifie que l'argument est bien un entier.
		return "Quantité d'XP invalide « %s » : donne un entier positif ou « zero »." % arg
	if arg.length() > 9:                                        # Refuse plus de 9 chiffres avant int() pour éviter un dépassement moteur.
		return "Quantité d'XP trop grande « %s » : donne au maximum 9 chiffres." % arg
	var n := int(arg)                                           # Convertit en entier.
	if n <= 0:                                                  # Refuse zéro et les nombres négatifs.
		return "Quantité d'XP invalide (%d) : donne un entier positif (au moins 1) ou « zero »." % n
	if Progression.niveau >= Progression.NIVEAU_MAX:            # Au niveau maximum, l'XP ne compte plus.
		return "Niveau maximum atteint (%d) : l'XP ne compte plus." % Progression.niveau
	var avant := Progression.niveau                             # Retient le niveau avant le gain.
	var gagnes := Progression.gagner_xp(n)                      # Ajoute l'XP via Progression.
	if gagnes > 0:                                              # Si au moins un niveau est gagné :
		var fenetres := get_tree().get_nodes_in_group(&"fenetre_stats") if is_inside_tree() else []
		if not fenetres.is_empty():                             # Si la fenêtre du Système est déjà ouverte :
			(fenetres[0] as FenetreStats).remplir()             #   rafraîchit seulement ses valeurs tout de suite.
		else:                                                   # Sinon, retient l'ouverture pour la fermeture du terminal.
			_niveau_gagne_en_attente = true
		return "+%d XP — Niveau %d → %d ! (+%d points à répartir)." % [n, avant, Progression.niveau, gagnes * Progression.POINTS_PAR_NIVEAU]
	return "+%d XP (Niveau %d · %d/%d XP)." % [n, Progression.niveau, Progression.xp, Progression.xp_pour_niveau(Progression.niveau)]


# Commande « essai <n> » : appelle essai(n) sur la carte active (monde.zone) si elle existe.
func _cmd_essai(args: Array[String]) -> String:
	if args.size() != 1:                                        # Un seul numéro d'essai attendu.
		return "Usage : essai <n>."                             # Explique la syntaxe attendue.
	if not args[0].is_valid_int():                              # Refus si l'argument n'est pas un entier.
		return "Numéro d'essai invalide « %s » : donne un entier." % args[0]
	var n := int(args[0])                                       # Convertit le numéro en entier.
	var zone := _zone_active()                                  # Cherche la carte actuellement chargée.
	if zone == null or not zone.has_method(&"essai"):           # Pas de carte ou pas d'essai défini ici :
		return "Pas d'essai ici."                               #   message standard demandé.
	return str(zone.call(&"essai", n))                          # Exécute essai(n) et renvoie son texte.


# Renvoie la carte actuellement affichée dans le monde (ou null s'il n'y en a pas).
func _zone_active() -> Zone:
	if not is_inside_tree():                                    # Sécurité si le terminal n'est pas dans l'arbre.
		return null                                             # Aucune carte accessible hors de l'arbre.
	var monde := get_tree().get_first_node_in_group(&"monde") as Monde   # Cherche le monde actif dans l'arbre.
	if monde != null and monde.zone != null:                    # Monde trouvé avec une zone chargée :
		return monde.zone                                       #   renvoie cette zone.
	var jeu := _noeud_jeu()                                     # Repli via le nœud principal du jeu.
	if jeu != null and jeu.get("monde") != null:                # Si le jeu porte déjà un monde :
		return (jeu.monde as Monde).zone                        #   renvoie sa zone courante.
	return null                                                 # Sinon aucune carte active.


# Commande « sprint [oui|non] » : active ou coupe la course infinie (l'endurance ne baisse plus).
func _cmd_sprint(args: Array[String]) -> String:
	var r := _calculer_bascule(args, sprint_infini, "sprint")   # Lit oui/non ou inverse l'état.
	if not bool(r["ok"]):                                       # Argument invalide : message d'erreur.
		return str(r["erreur"])
	sprint_infini = bool(r["actif"])                            # Met à jour le réglage static.
	return "Course infinie (sprint) : allumée (l'endurance ne baisse plus)." if sprint_infini else "Course infinie (sprint) : éteinte."


# Commande « vitesse <1-4> » (essai #7) : change la vitesse de MARCHE du héros jusqu'à la fin de la partie lancée
# (1 = celle du jeu). Sans argument : dit la vitesse actuelle. Une case = 32 px, donc durée d'un pas = 32 / vitesse.
func _cmd_vitesse(args: Array[String]) -> String:
	var n := VITESSES_ESSAI.find(Heros.vitesse_marche) + 1      # Le numéro de la vitesse actuelle (0 si inconnue).
	if args.size() == 1 and args[0].is_valid_int():             # Un numéro donné :
		n = int(args[0])
		if n < 1 or n > VITESSES_ESSAI.size():                  #   hors de la liste : on explique.
			return "Usage : vitesse <1-%d> (1 = normale)." % VITESSES_ESSAI.size()
		Heros.vitesse_marche = VITESSES_ESSAI[n - 1]            #   la nouvelle vitesse de marche (lue à chaque pas).
	elif not args.is_empty():                                   # Autre chose qu'un numéro : on explique.
		return "Usage : vitesse <1-%d> (1 = normale)." % VITESSES_ESSAI.size()
	var v := Heros.vitesse_marche                               # Le message : numéro, pixels/s et durée d'une case.
	return "Vitesse de marche %d : %d px/s (une case en %.2f s)%s." % [n, int(v), 32.0 / v, " = celle du jeu" if n == 1 else ""]


# Commande « force [oui|non] » : active ou coupe les dégâts infinis en combat.
func _cmd_force(args: Array[String]) -> String:
	var r := _calculer_bascule(args, force_infinie, "force")    # Lit oui/non ou inverse l'état.
	if not bool(r["ok"]):                                       # Argument invalide : message d'erreur.
		return str(r["erreur"])
	force_infinie = bool(r["actif"])                            # Met à jour le réglage static.
	return "Force infinie : allumée (chaque coup du héros met l'ennemi à 0 PV)." if force_infinie else "Force infinie : éteinte."


# Commande « invincible [oui|non] » : active ou coupe l'invincibilité du héros en combat.
func _cmd_invincible(args: Array[String]) -> String:
	var r := _calculer_bascule(args, invincible, "invincible")  # Lit oui/non ou inverse l'état.
	if not bool(r["ok"]):                                       # Argument invalide : message d'erreur.
		return str(r["erreur"])
	invincible = bool(r["actif"])                               # Met à jour le réglage static.
	return "Invincibilité : allumée (le héros ne perd plus de PV)." if invincible else "Invincibilité : éteinte."


# Les modes de test allumés, pour le rappel à l'écran (hud.gd) ; "" s'il n'y en a aucun.
static func modes_allumes() -> String:
	var noms: Array[String] = []
	if sprint_infini:
		noms.append("course infinie")
	if force_infinie:
		noms.append("force infinie")
	if invincible:
		noms.append("invincible")
	return "" if noms.is_empty() else "Mode test : %s\n(² puis « god non » pour l'éteindre)" % ", ".join(noms)


# Commande « god [oui|non|immortel|force|sprint] » : gère sprint, force et invincible ensemble ou séparément.
func _cmd_god(args: Array[String]) -> String:
	if not args.is_empty():                                     # Si un argument est donné, vérifie s'il cible une option.
		var premier := args[0].to_lower()                       # Premier mot en minuscules.
		var reste := args.slice(1)                              # Arguments suivants transmis à la sous-commande.
		if premier == "immortel":                               # Option immortel : délègue à invincible.
			return _cmd_invincible(reste)
		if premier == "force":                                  # Option force : délègue à force.
			return _cmd_force(reste)
		if premier == "sprint":                                 # Option sprint : délègue à sprint.
			return _cmd_sprint(reste)
		if (premier != "oui" and premier != "non") or args.size() > 1:   # Mot inconnu ou arguments en trop.
			return "Usage : god [oui|non|immortel|force|sprint]."
	var tout_allume := sprint_infini and force_infinie and invincible   # Vrai seulement si les trois sont allumés.
	var r := _calculer_bascule(args, tout_allume, "god")        # Lit oui/non ou inverse l'ensemble.
	if not bool(r["ok"]):                                       # Argument invalide : message d'erreur.
		return str(r["erreur"])
	var actif := bool(r["actif"])                               # Nouvel état appliqué aux trois réglages.
	sprint_infini = actif
	force_infinie = actif
	invincible = actif
	return "Mode god allumé : sprint infini, force infinie et invincibilité activés." if actif else "Mode god éteint : sprint infini, force infinie et invincibilité désactivés."


# Calcule le nouvel état d'une commande à bascule [oui|non] sans dupliquer la logique.
func _calculer_bascule(args: Array[String], actuel: bool, nom_cmd: String) -> Dictionary:
	if args.size() > 1:                                         # Au plus un argument accepté.
		return {"ok": false, "actif": actuel, "erreur": "Usage : %s [oui|non]." % nom_cmd}
	if args.is_empty():                                         # Sans argument : on inverse l'état actuel.
		return {"ok": true, "actif": not actuel, "erreur": ""}
	var choix := args[0].to_lower()                             # Compare sans tenir compte des majuscules.
	if choix == "oui":
		return {"ok": true, "actif": true, "erreur": ""}
	if choix == "non":
		return {"ok": true, "actif": false, "erreur": ""}
	return {"ok": false, "actif": actuel, "erreur": "Valeur invalide « %s » : écris oui ou non." % args[0]}


# Ouvre la fenêtre du Système après la fermeture du terminal (si un monde est actif).
func _ouvrir_fenetre_stats_niveau(arbre: SceneTree) -> void:
	var monde := arbre.get_first_node_in_group(&"monde")        # Le monde où afficher la fenêtre.
	if monde == null:                                           # Pas de monde (ex : menu de départ ou test isolé).
		return
	if not arbre.get_nodes_in_group(&"fenetre_stats").is_empty():   # N'ouvre pas en double si déjà présente.
		return
	FenetreStats.ouvrir(monde, true)                            # Ouvre en mode « Niveau supérieur » (lit la vraie pause d'avant).


# Commande « efface » : vide les lignes affichées dans le terminal.
func _cmd_efface(args: Array[String]) -> String:
	if not args.is_empty():                                     # Aucun argument attendu.
		return "La commande « efface » ne prend pas d'argument."
	lignes.clear()                                              # Vide l'historique d'affichage.
	_rafraichir_sortie()                                        # Met à jour le label (caché).
	return ""


# Renvoie le nœud principal « jeu » s'il est dans l'arbre.
func _noeud_jeu() -> Node:
	if not is_inside_tree():                                    # Sécurité hors de l'arbre.
		return null
	return get_tree().get_first_node_in_group(&"jeu")


# Renvoie la liste triée des noms de bacs à sable reconnus.
func _noms_bacs() -> Array[String]:
	var noms: Array[String] = []                                # Tableau typé pour le tri.
	for k: String in BACS.keys():
		noms.append(k)
	noms.sort()
	return noms


# ------------------------------------------------------------------ COMPLÉTION TAB

# Applique la proposition choisie dans le champ et place le curseur à la fin.
func _appliquer_suggestion(mot: String, avec_espace: bool) -> void:
	var texte_final := _completion_base + mot + (" " if avec_espace else "")
	_completion_attendu = texte_final                           # Mémorise pour distinguer Tab d'une frappe clavier.
	saisie.text = texte_final
	saisie.caret_column = texte_final.length()


# Affiche la liste des choix sous la ligne en mettant l'élément actif entre crochets.
func _afficher_suggestions() -> void:
	var morceaux: Array[String] = []                            # Chaque choix mis en forme.
	for i: int in _completions.size():
		if i == _completion_index:
			morceaux.append("[%s]" % _completions[i])           # Le choix actif est encadré de crochets.
		else:
			morceaux.append(_completions[i])
	suggestions.text = "  ·  ".join(morceaux)
	suggestions.visible = true


# Vide l'état de complétion Tab et cache la liste sous la ligne.
func _reinitialiser_completion() -> void:
	_completions.clear()
	_completion_base = ""
	_completion_index = 0
	_completion_attendu = ""
	if suggestions != null:
		suggestions.text = ""
		suggestions.visible = false


# Détermine la base, les candidats possibles et s'il faut ajouter un espace après complétion unique.
func _analyser_completion(texte: String) -> Dictionary:
	var sans_debut := texte.strip_edges(true, false)            # Enlève seulement les espaces au tout début.
	var debut_marge := texte.substr(0, texte.length() - sans_debut.length())
	var premier_espace := sans_debut.find(" ")
	if premier_espace == -1:                                    # Pas encore d'espace : on complète la commande.
		var cmds := _filtrer_prefixe(COMMANDES, sans_debut)
		var espace := cmds.size() == 1 and cmds[0] in COMMANDES_AVEC_SUITE
		return {"base": debut_marge, "candidats": cmds, "espace_si_unique": espace}
	var cmd := sans_debut.substr(0, premier_espace).to_lower()  # Le nom de commande déjà tapé.
	var base_cmd := debut_marge + sans_debut.substr(0, premier_espace + 1)
	var apres_cmd := sans_debut.substr(premier_espace + 1)      # Tout ce qui suit le premier espace.
	match cmd:
		"meteo":
			if not apres_cmd.contains(" "):
				return {"base": base_cmd, "candidats": _filtrer_prefixe(_liste_meteo(), apres_cmd), "espace_si_unique": false}
		"aller":
			var espace2 := apres_cmd.find(" ")
			if espace2 == -1:                                   # 1er mot après aller : village, valcreux ou bac.
				var dests := _filtrer_prefixe(["village", "valcreux", "bac"], apres_cmd)
				var espace_bac := dests.size() == 1 and dests[0] == "bac"
				return {"base": base_cmd, "candidats": dests, "espace_si_unique": espace_bac}
			var dest := apres_cmd.substr(0, espace2).to_lower()
			var reste := apres_cmd.substr(espace2 + 1)
			if dest == "bac" and not reste.contains(" "):       # 2e mot après aller bac : nom du bac.
				var base_bac := base_cmd + apres_cmd.substr(0, espace2 + 1)
				return {"base": base_bac, "candidats": _filtrer_prefixe(_noms_bacs(), reste), "espace_si_unique": false}
		"objet":
			if not apres_cmd.contains(" "):
				return {"base": base_cmd, "candidats": _filtrer_prefixe(_noms_objets(), apres_cmd), "espace_si_unique": false}
		"affinite":                                             # Accepte les noms de PNJ contenant des espaces.
			return {"base": base_cmd, "candidats": _filtrer_prefixe(_noms_pnj(), apres_cmd), "espace_si_unique": true}
		"drapeau":
			var espace_drap := apres_cmd.find(" ")
			if espace_drap == -1:                               # 1er mot : propose les drapeaux déjà posés si connus.
				return {"base": base_cmd, "candidats": _filtrer_prefixe(_noms_drapeaux(), apres_cmd), "espace_si_unique": true}
			var reste_drap := apres_cmd.substr(espace_drap + 1)
			if not reste_drap.contains(" "):                    # 2e mot : oui ou non.
				var base_drap := base_cmd + apres_cmd.substr(0, espace_drap + 1)
				return {"base": base_drap, "candidats": _filtrer_prefixe(["oui", "non"], reste_drap), "espace_si_unique": false}
		"xp":
			if not apres_cmd.contains(" "):                       # 1er mot après xp : propose « zero ».
				return {"base": base_cmd, "candidats": _filtrer_prefixe(["zero"], apres_cmd), "espace_si_unique": false}
		"vitesse":
			if not apres_cmd.contains(" "):                       # 1er mot : le numéro de la vitesse.
				return {"base": base_cmd, "candidats": _filtrer_prefixe(["1", "2", "3", "4"], apres_cmd), "espace_si_unique": false}
		"sprint", "force", "invincible":
			if not apres_cmd.contains(" "):                       # 1er mot optionnel : oui ou non.
				return {"base": base_cmd, "candidats": _filtrer_prefixe(["oui", "non"], apres_cmd), "espace_si_unique": false}
		"god":
			var espace_god := apres_cmd.find(" ")               # Cherche la fin du 1er argument après god.
			if espace_god == -1:                                # 1er mot : oui, non, immortel, force ou sprint.
				return {"base": base_cmd, "candidats": _filtrer_prefixe(["oui", "non", "immortel", "force", "sprint"], apres_cmd), "espace_si_unique": false}
			var opt_god := apres_cmd.substr(0, espace_god).to_lower()   # L'option tapée en 1er mot.
			var reste_god := apres_cmd.substr(espace_god + 1)   # Le texte qui suit l'option.
			if opt_god in ["immortel", "force", "sprint"] and not reste_god.contains(" "):   # 2e mot après une option : oui ou non.
				var base_god := base_cmd + apres_cmd.substr(0, espace_god + 1)   # Préfixe conservé avant oui/non.
				return {"base": base_god, "candidats": _filtrer_prefixe(["oui", "non"], reste_god), "espace_si_unique": false}
	return {"base": "", "candidats": [] as Array[String], "espace_si_unique": false}


# Filtre une liste selon un préfixe (sans tenir compte de la casse ni des accents).
func _filtrer_prefixe(liste: Array[String], prefixe: String) -> Array[String]:
	var ref := _normaliser(prefixe)
	var resultat: Array[String] = []
	for element: String in liste:
		if _normaliser(element).begins_with(ref):
			resultat.append(element)
	return resultat


# Met en minuscules et remplace les accents simples pour faciliter la complétion.
func _normaliser(texte: String) -> String:
	var bas := texte.to_lower()
	for i: int in ACCENTS_SOURCES.length():
		bas = bas.replace(ACCENTS_SOURCES[i], ACCENTS_CIBLES[i])
	return bas


# Renvoie la liste des temps reconnus par « meteo ».
func _liste_meteo() -> Array[String]:
	var liste: Array[String] = []
	for t: String in Meteo.TEMPS:
		liste.append(t)
	liste.append("hasard")
	return liste


# Renvoie la liste triée des identifiants d'objets du catalogue.
func _noms_objets() -> Array[String]:
	var noms: Array[String] = []
	for id: String in CatalogueObjets.OBJETS.keys():
		noms.append(id)
	noms.sort()
	return noms


# Renvoie la liste triée des noms de drapeaux actuellement enregistrés.
func _noms_drapeaux() -> Array[String]:
	var noms: Array[String] = []
	for d: String in Dialogues.drapeaux.keys():
		noms.append(d)
	noms.sort()
	return noms


# Renvoie la liste triée de tous les PNJ connus (dialogues, quêtes, amitié et carte active).
func _noms_pnj() -> Array[String]:
	var vus := {}                                               # Dictionnaire pour éviter tout doublon.
	for nom: String in PNJ_COMPLEMENTAIRES:
		vus[nom] = true
	for fichier in Dialogues.FICHIERS:                          # Tous les personnages ayant des dialogues.
		var persos: Dictionary = fichier.PERSONNAGES
		for nom: String in persos.keys():
			vus[nom] = true
	for nom: String in Amitie.valeurs.keys():                   # Ceux déjà modifiés par l'amitié.
		vus[nom] = true
	for nom: String in Amitie.rencontres.keys():                # Ceux déjà rencontrés en jeu.
		vus[nom] = true
	var jeu := _noeud_jeu()                                     # Ceux présents sur la carte active (ex : Aude, Sept).
	if jeu != null and jeu.get("monde") != null and jeu.monde.zone != null:
		for enfant: Node in jeu.monde.zone.get_children():
			if enfant is Pnj and enfant.nom_affiche != "" and enfant.nom_affiche != "Villageois":
				vus[enfant.nom_affiche] = true
	var noms: Array[String] = []
	for nom: String in vus.keys():
		noms.append(nom)
	noms.sort()
	return noms
