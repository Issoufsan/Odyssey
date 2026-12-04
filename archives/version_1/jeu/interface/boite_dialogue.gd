# boite_dialogue.gd : la boîte de texte en bas de l'écran (parler à un PNJ, lire un panneau...),
# la liste de CHOIX de réponses (de 1 à 6), et la case pour ÉCRIRE un texte (ex : ton prénom).
# Chargée automatiquement au lancement (autoload "Dialogue").
#
# Utilisation depuis un autre script :
#   Dialogue.afficher("Panneau", ["Bienvenue !"])                  -> affiche le texte, puis ferme la boîte.
#   await Dialogue.parler("Bram", ["Salut.", "Ça va ?"])            -> affiche le texte et attend qu'il soit lu (la boîte reste ouverte).
#   var n = await Dialogue.choisir("Bram", "Alors ?", ["Saluer", "Au revoir"])  -> renvoie le numéro du choix (0 = le premier).
#   var t = await Dialogue.saisir("Bram", "Comment tu t'appelles ?") -> renvoie le texte écrit par le joueur.
#   Dialogue.fermer()                                                -> ferme la boîte.

extends CanvasLayer  # CanvasLayer = une couche dessinée par-dessus le jeu, qui ne bouge pas avec la caméra.

signal lignes_lues              # Signal envoyé quand toutes les lignes ont été lues.
signal choix_fait(index: int)   # Signal envoyé quand le joueur a choisi une réponse.
signal texte_saisi(texte: String)  # Signal envoyé quand le joueur a fini d'écrire (touche Entrée).
signal termine                  # Signal envoyé quand la boîte se ferme.

const POLICE := preload("res://assets/polices/PixelifySans.ttf")  # La police d'écriture pixel.
const LETTRES_PAR_SECONDE := 45.0                 # Vitesse d'apparition du texte, lettre par lettre.
const COULEUR_DOREE := Color(0.95, 0.80, 0.45)    # Couleur des noms et de la flèche.
const COULEUR_TEXTE := Color(0.96, 0.94, 0.90)    # Couleur du texte.
const COULEUR_GRISE := Color(0.65, 0.62, 0.58)    # Couleur des choix non sélectionnés.

var est_ouvert := false        # Vrai quand la boîte est affichée (le héros ne peut alors plus bouger).
var lignes: Array = []         # Les lignes de texte à afficher, une par une.
var index_ligne := 0           # Numéro de la ligne affichée en ce moment.
var lettres_visibles := 0.0    # Nombre de lettres déjà apparues (avec décimales pour la fluidité).
var en_lecture := false        # Vrai pendant qu'on lit des lignes.
var en_choix := false          # Vrai pendant que le joueur choisit une réponse.
var choix_selectionne := 0     # Numéro du choix surligné.

var cadre: Panel                  # Le fond de la boîte de texte.
var etiquette_nom: Label          # Le nom de la personne qui parle.
var etiquette_texte: Label        # Le texte du dialogue.
var fleche: Label                 # La petite flèche "▼" qui indique qu'on peut passer à la suite.
var cadre_choix: PanelContainer   # Le cadre de la liste des choix (au-dessus de la boîte, à droite).
var liste_choix: VBoxContainer    # La liste verticale des choix.
var champ_texte: LineEdit         # La case où le joueur écrit (son prénom, par exemple).


# Appelée une fois au démarrage : on fabrique la boîte (cachée tant qu'on ne parle à personne).
func _ready() -> void:
	layer = 10                                        # Couche 10 : au-dessus du jeu et de l'affichage de l'heure.
	cadre = Panel.new()                               # Le fond de la boîte.
	cadre.position = Vector2(16, 268)                 # Position en bas de l'écran (l'écran fait 640 × 360).
	cadre.size = Vector2(608, 80)                     # Taille de la boîte.
	cadre.add_theme_stylebox_override("panel", _style())
	add_child(cadre)                                  # On l'ajoute à l'écran.

	etiquette_nom = _nouvelle_etiquette(16, COULEUR_DOREE)  # Le nom, en doré.
	etiquette_nom.position = Vector2(12, 6)                 # En haut à gauche de la boîte.
	cadre.add_child(etiquette_nom)

	etiquette_texte = _nouvelle_etiquette(16, COULEUR_TEXTE)       # Le texte, en blanc cassé.
	etiquette_texte.position = Vector2(12, 28)                     # Sous le nom.
	etiquette_texte.size = Vector2(584, 48)                        # Zone d'écriture.
	etiquette_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART # Retour à la ligne automatique.
	cadre.add_child(etiquette_texte)

	fleche = _nouvelle_etiquette(14, COULEUR_DOREE)  # La flèche "suite".
	fleche.text = "▼"
	fleche.position = Vector2(588, 60)               # En bas à droite de la boîte.
	cadre.add_child(fleche)

	cadre_choix = PanelContainer.new()               # Le cadre des choix.
	cadre_choix.add_theme_stylebox_override("panel", _style())
	add_child(cadre_choix)
	liste_choix = VBoxContainer.new()                # Les choix, les uns sous les autres.
	liste_choix.add_theme_constant_override("separation", 0)
	cadre_choix.add_child(liste_choix)
	cadre_choix.visible = false                      # Cachés tant qu'il n'y a pas de question.

	champ_texte = LineEdit.new()                     # La case pour écrire.
	champ_texte.add_theme_font_override("font", POLICE)
	Parametres.regler_police(champ_texte, 16)  # Taille du texte (agrandie selon les paramètres).
	champ_texte.position = Vector2(12, 50)           # Dans la boîte, sous la question.
	champ_texte.size = Vector2(240, 24)
	champ_texte.max_length = 16                      # Un prénom de 16 lettres maximum.
	champ_texte.placeholder_text = "Écris puis Entrée"
	champ_texte.visible = false                      # Cachée tant qu'on ne demande rien.
	champ_texte.text_submitted.connect(_texte_valide)  # Quand on appuie sur Entrée dans la case : _texte_valide.
	cadre.add_child(champ_texte)

	visible = false  # Au départ, la boîte est cachée.


# Version simple : affiche des lignes, attend qu'elles soient lues, puis ferme la boîte.
# (Pour les panneaux, les portes, les objets...)
func afficher(nom: String, nouvelles_lignes: Array) -> void:
	await parler(nom, nouvelles_lignes)
	fermer()


# Affiche des lignes une par une, et attend que le joueur les ait toutes lues. La boîte reste ouverte ensuite.
func parler(nom: String, nouvelles_lignes: Array) -> void:
	if nouvelles_lignes.is_empty():   # Rien à dire :
		return                        # on a fini tout de suite.
	_ouvrir(nom)
	lignes = nouvelles_lignes         # On garde les lignes.
	index_ligne = 0                   # On commence par la première.
	en_lecture = true
	_montrer_ligne()                  # On lance l'affichage de la première ligne.
	await lignes_lues                 # On attend que le joueur ait tout lu.


# Pose une question et propose des réponses (de 1 à 6). Renvoie le numéro de la réponse choisie.
func choisir(nom: String, question: String, choix: Array) -> int:
	_ouvrir(nom)
	_texte_complet(question)                      # La question reste affichée pendant le choix.
	for ancien in liste_choix.get_children():     # On efface les choix précédents.
		liste_choix.remove_child(ancien)
		ancien.queue_free()
	for texte in choix:                           # On crée une ligne par choix.
		var ligne := _nouvelle_etiquette(14, COULEUR_GRISE)
		ligne.text = "   " + texte                # 3 espaces devant : la place de la flèche "▶".
		liste_choix.add_child(ligne)
	choix_selectionne = 0                         # Le premier choix est surligné.
	_surligner()
	cadre_choix.size = Vector2.ZERO               # Le cadre s'adapte à la taille de la liste...
	cadre_choix.visible = true
	await get_tree().process_frame                # (on attend une image que Godot calcule cette taille)
	cadre_choix.position = Vector2(624 - cadre_choix.size.x, 264 - cadre_choix.size.y)  # ... et se place au-dessus de la boîte, à droite.
	en_choix = true
	var index: int = await choix_fait             # On attend que le joueur choisisse.
	return index


# Pose une question et laisse le joueur écrire sa réponse (validée avec Entrée). Renvoie le texte écrit.
func saisir(nom: String, question: String) -> String:
	_ouvrir(nom)
	_texte_complet(question)
	champ_texte.text = ""            # Case vide.
	champ_texte.visible = true       # On l'affiche...
	champ_texte.grab_focus()         # ... et on y place le curseur (les touches tapées y vont).
	var texte: String = await texte_saisi
	return texte


# Appelée quand le joueur appuie sur Entrée dans la case de texte.
func _texte_valide(texte: String) -> void:
	texte = texte.strip_edges()      # On enlève les espaces au début et à la fin.
	if texte == "":                  # Case vide : on attend qu'il écrive quelque chose.
		return
	champ_texte.visible = false
	champ_texte.release_focus()      # Les touches redeviennent celles du jeu.
	texte_saisi.emit(texte)


# Ferme la boîte.
func fermer() -> void:
	if not est_ouvert:
		return
	est_ouvert = false
	en_lecture = false
	en_choix = false
	visible = false
	cadre_choix.visible = false
	termine.emit()   # On prévient ceux qui attendaient la fermeture.


# Ouvre la boîte avec un nom (vide pour un objet).
func _ouvrir(nom: String) -> void:
	etiquette_nom.text = nom
	est_ouvert = true
	visible = true
	fleche.visible = false


# Affiche un texte en entier d'un coup (sans l'effet lettre par lettre).
func _texte_complet(texte: String) -> void:
	etiquette_texte.text = texte
	lettres_visibles = 9999.0
	etiquette_texte.visible_characters = -1   # -1 = toutes les lettres.


# Prépare l'affichage d'une ligne (le texte va apparaître lettre par lettre).
func _montrer_ligne() -> void:
	etiquette_texte.text = lignes[index_ligne]  # On met le texte complet dans l'étiquette...
	lettres_visibles = 0.0                      # ... mais on n'en montre encore aucune lettre.
	etiquette_texte.visible_characters = 0


# Appelée à chaque image : fait apparaître les lettres et clignoter la flèche.
func _process(delta: float) -> void:
	if not en_lecture:                                         # Pas de lecture en cours :
		fleche.visible = false                                 # pas de flèche.
		return
	lettres_visibles += delta * Parametres.valeur("vitesse_texte")  # On ajoute quelques lettres (vitesse choisie dans les paramètres).
	etiquette_texte.visible_characters = int(lettres_visibles) # On les affiche.
	fleche.visible = _ligne_complete() and int(Time.get_ticks_msec() / 400) % 2 == 0  # La flèche clignote quand la ligne est entière.


# Vrai si toutes les lettres de la ligne actuelle sont affichées.
func _ligne_complete() -> bool:
	return lettres_visibles >= etiquette_texte.text.length()


# Appelée quand le joueur appuie sur une touche.
func _unhandled_input(evenement: InputEvent) -> void:
	if not est_ouvert:                        # Boîte fermée : ce n'est pas pour nous.
		return
	if en_choix:                              # Pendant un choix :
		if evenement.is_action_pressed("haut"):       # flèche haut (ou Z) : choix précédent,
			_deplacer_selection(-1)
		elif evenement.is_action_pressed("bas"):      # flèche bas (ou S) : choix suivant,
			_deplacer_selection(1)
		elif evenement.is_action_pressed("valider"):  # E / Espace / Entrée : on valide.
			get_viewport().set_input_as_handled()
			en_choix = false
			cadre_choix.visible = false
			choix_fait.emit(choix_selectionne)
		return
	if not en_lecture or not evenement.is_action_pressed("valider"):  # Pendant la lecture, seule "valider" compte.
		return
	get_viewport().set_input_as_handled()   # On "consomme" la touche : personne d'autre ne la recevra.
	if not _ligne_complete():               # Si le texte est encore en train de s'écrire,
		lettres_visibles = 9999.0           # on l'affiche d'un coup.
		return
	index_ligne += 1                        # Sinon, on passe à la ligne suivante.
	if index_ligne < lignes.size():         # S'il en reste,
		_montrer_ligne()                    # on l'affiche.
	else:                                   # Sinon, la lecture est finie.
		en_lecture = false
		lignes_lues.emit()


# Monte ou descend dans la liste des choix (en boucle : après le dernier, on revient au premier).
func _deplacer_selection(sens: int) -> void:
	get_viewport().set_input_as_handled()
	var nombre := liste_choix.get_child_count()
	choix_selectionne = (choix_selectionne + sens + nombre) % nombre
	_surligner()


# Met en valeur le choix sélectionné (flèche "▶" et couleur claire), les autres en gris.
func _surligner() -> void:
	for i in liste_choix.get_child_count():
		var ligne: Label = liste_choix.get_child(i)
		var texte := ligne.text.substr(3)                                  # Le texte sans les 3 caractères de devant.
		ligne.text = ("▶  " if i == choix_selectionne else "   ") + texte  # La flèche devant le choix sélectionné.
		ligne.add_theme_color_override("font_color", COULEUR_TEXTE if i == choix_selectionne else COULEUR_GRISE)


# Crée une étiquette de texte avec la police pixel, une taille et une couleur.
func _nouvelle_etiquette(taille: int, couleur: Color) -> Label:
	var etiquette := Label.new()
	etiquette.add_theme_font_override("font", POLICE)              # La police pixel.
	Parametres.regler_police(etiquette, taille)  # Taille du texte (agrandie selon les paramètres).    # La taille des lettres.
	etiquette.add_theme_color_override("font_color", couleur)      # La couleur des lettres.
	return etiquette


# Le style des cadres : fond brun foncé, bordure dorée de 2 pixels, coins arrondis, marges intérieures.
func _style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.10, 0.08, 0.07, 0.94)
	style.border_color = Color(0.85, 0.70, 0.45)
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	style.content_margin_left = 8
	style.content_margin_right = 12
	style.content_margin_top = 4
	style.content_margin_bottom = 6
	return style
