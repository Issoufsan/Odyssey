# boite_dialogue.gd : la boîte de texte en bas de l'écran (paroles des villageois, panneaux, messages).
# Le texte s'écrit lettre par lettre. « Interagir » (E, Entrée, bouton A) ou un clic :
#   - si le texte s'écrit encore : il s'affiche d'un coup ;
#   - sinon : réplique suivante (ou fermeture après la dernière).
# Pendant qu'elle est ouverte, le héros ne bouge pas.

class_name BoiteDialogue
extends CanvasLayer

signal fini              # Envoyé quand la dernière réplique est fermée.
signal choisi(index: int)   # Envoyé quand on a choisi une réponse (0 = la première : « Oui »...).

const LETTRES_PAR_SECONDE := 45.0   # Vitesse d'écriture.

var repliques: Array = []           # Les répliques à afficher, une par une.
var index := 0                      # La réplique affichée.
var ecrites := 0.0                  # Combien de lettres sont déjà écrites.
var ouverte := false                # Vrai pendant qu'on lit.
var _ouverte_depuis := 0            # (Pour ne pas fermer avec le même appui qui a ouvert.)

var cadre: PanelContainer           # Le cadre de la boîte.
var nom: Label                      # Le nom de celui qui parle.
var texte: RichTextLabel            # Le texte.
var suite: Label                    # Le petit triangle « suite ».
var ligne_choix: HBoxContainer      # Les boutons de réponse (« Oui », « Non »), sous la dernière réplique.
var choix: Array = []               # Les réponses proposées (vide = pas de question).


func _ready() -> void:
	layer = 50                                                # Au-dessus du jeu, sous le fondu noir.
	cadre = PanelContainer.new()
	cadre.anchor_left = 0.08                                  # En bas, sur presque toute la largeur.
	cadre.anchor_right = 0.92
	cadre.anchor_top = 0.96                                   # Collée en bas ; sa HAUTEUR suit la taille du texte
	cadre.anchor_bottom = 0.96                                # (réglage « taille du texte ») : elle grandit vers le haut.
	cadre.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var style := StyleBoxFlat.new()                           # Fond sombre, bord doré, coins un peu arrondis.
	style.bg_color = Color(0.07, 0.06, 0.1, 0.92)
	style.border_color = Color(0.78, 0.64, 0.38)
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	cadre.add_theme_stylebox_override("panel", style)
	add_child(cadre)
	var colonne := VBoxContainer.new()
	cadre.add_child(colonne)
	nom = Label.new()
	nom.add_theme_color_override("font_color", Color(0.95, 0.8, 0.45))
	colonne.add_child(nom)
	texte = RichTextLabel.new()
	texte.size_flags_vertical = Control.SIZE_EXPAND_FILL
	texte.scroll_active = false
	texte.fit_content = true                                  # La zone de texte prend la hauteur de TOUT le texte...
	texte.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING   # ... même pendant qu'il s'écrit.
	colonne.add_child(texte)
	ligne_choix = HBoxContainer.new()                         # Les réponses : des boutons (clavier ET souris).
	ligne_choix.alignment = BoxContainer.ALIGNMENT_CENTER
	ligne_choix.add_theme_constant_override("separation", 24)
	colonne.add_child(ligne_choix)
	suite = Label.new()
	suite.text = "▼"
	suite.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	colonne.add_child(suite)
	cadre.visible = false
	appliquer_taille()                                        # Les tailles de police du réglage.
	Reglages.taille_texte_changee.connect(appliquer_taille)   # Et à chaque changement du réglage.


# Règle les polices selon le réglage « taille du texte » (petit, normal, grand, très grand).
# La boîte garde toujours la place d'au moins 3 lignes, et grandit si une réplique est plus longue.
func appliquer_taille() -> void:
	var taille := Reglages.police(12)                         # 12 en « petit » (l'ancienne taille), 15 en « normal »...
	nom.add_theme_font_size_override("font_size", taille)
	texte.add_theme_font_size_override("normal_font_size", taille)
	suite.add_theme_font_size_override("font_size", Reglages.police(10))
	for b in ligne_choix.get_children():
		b.add_theme_font_size_override("font_size", taille)
	var hauteur_ligne := texte.get_theme_font("normal_font").get_height(taille)   # La hauteur d'une ligne.
	texte.custom_minimum_size.y = ceilf(hauteur_ligne * 3.0)  # Au moins 3 lignes.
	_ajuster_hauteur()


# La hauteur du cadre = celle de son contenu (nom + texte + réponses + triangle), collée en bas de l'écran.
func _ajuster_hauteur() -> void:
	cadre.offset_top = cadre.offset_bottom - cadre.get_combined_minimum_size().y


# Ouvre la boîte avec une ou plusieurs répliques. "qui" = le nom affiché (vide = pas de nom, ex : un panneau).
# "reponses" : des réponses à choisir après la dernière réplique (ex : ["Oui", "Non"]) → signal "choisi".
func ouvrir(lignes: Array, qui := "", reponses: Array = []) -> void:
	if lignes.is_empty():
		return
	repliques = lignes
	choix = reponses
	index = 0
	nom.text = qui
	nom.visible = qui != ""
	ouverte = true
	_ouverte_depuis = Engine.get_process_frames()
	cadre.visible = true
	_afficher()


func _afficher() -> void:
	texte.text = str(repliques[index])
	ecrites = 0.0
	texte.visible_characters = 0
	for b in ligne_choix.get_children():
		b.queue_free()
	ligne_choix.visible = false


# La dernière réplique est écrite : on montre les réponses (s'il y en a).
func _montrer_choix() -> void:
	if choix.is_empty() or ligne_choix.visible or index != repliques.size() - 1:
		return
	ligne_choix.visible = true
	for i in choix.size():
		var b := Button.new()
		b.text = str(choix[i])
		b.add_theme_font_size_override("font_size", Reglages.police(12))
		b.pressed.connect(_choisir.bind(i))                   # Clic de souris (ou Entrée) sur le bouton.
		ligne_choix.add_child(b)
	(ligne_choix.get_child(0) as Button).grab_focus()         # La 1re réponse est choisie au départ (flèches pour changer).


func _choisir(i: int) -> void:
	fermer()
	choisi.emit(i)


# La réponse qui a le focus (celle que E validera), ou -1.
func choix_actuel() -> int:
	for i in ligne_choix.get_child_count():
		if (ligne_choix.get_child(i) as Button).has_focus():
			return i
	return 0 if ligne_choix.visible else -1


func _process(delta: float) -> void:
	if not ouverte:
		return
	_ajuster_hauteur()                                        # (Le contenu a pu changer : nouvelle réplique, réponses...)
	ecrites += delta * LETTRES_PAR_SECONDE
	texte.visible_characters = int(ecrites)
	if ecrit_en_entier():
		_montrer_choix()
	suite.visible = ecrit_en_entier() and not ligne_choix.visible and Engine.get_process_frames() % 60 < 40   # Le triangle clignote.


func ecrit_en_entier() -> bool:
	return texte.visible_characters < 0 or texte.visible_characters >= texte.get_total_character_count()


# Appui sur « interagir » ou clic : on accélère, ou on passe à la suite.
func avancer() -> void:
	if not ouverte or Engine.get_process_frames() == _ouverte_depuis:
		return
	if not ecrit_en_entier():
		texte.visible_characters = -1                         # Tout le texte d'un coup.
		ecrites = 99999.0
		return
	if ligne_choix.visible:                                   # Une question : E valide la réponse choisie.
		_choisir(choix_actuel())
		return
	if not choix.is_empty() and index == repliques.size() - 1:
		_montrer_choix()                                      # (Les réponses n'étaient pas encore affichées.)
		return
	index += 1
	if index < repliques.size():
		_afficher()
	else:
		fermer()


func fermer() -> void:
	ouverte = false
	cadre.visible = false
	fini.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not ouverte:
		return
	var clic: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if ligne_choix.visible and ligne_choix.get_child_count() > 1:   # Flèches gauche/droite : changer de réponse.
		var i := choix_actuel()
		if event.is_action_pressed("gauche") or event.is_action_pressed("haut"):
			(ligne_choix.get_child(maxi(i - 1, 0)) as Button).grab_focus()
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("droite") or event.is_action_pressed("bas"):
			(ligne_choix.get_child(mini(i + 1, ligne_choix.get_child_count() - 1)) as Button).grab_focus()
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("interagir") or clic:
		avancer()
		get_viewport().set_input_as_handled()
