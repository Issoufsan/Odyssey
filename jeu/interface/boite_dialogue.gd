# boite_dialogue.gd : la boîte de texte en bas de l'écran (paroles des villageois, panneaux, messages).
# Le texte s'écrit lettre par lettre. « Interagir » (E, Entrée, bouton A) ou un clic :
#   - si le texte s'écrit encore : il s'affiche d'un coup ;
#   - sinon : réplique suivante (ou fermeture après la dernière).
# Pendant qu'elle est ouverte, le héros ne bouge pas.

class_name BoiteDialogue
extends CanvasLayer

signal fini   # Envoyé quand la dernière réplique est fermée.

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


func _ready() -> void:
	layer = 50                                                # Au-dessus du jeu, sous le fondu noir.
	cadre = PanelContainer.new()
	cadre.anchor_left = 0.08                                  # En bas, sur presque toute la largeur.
	cadre.anchor_right = 0.92
	cadre.anchor_top = 0.72
	cadre.anchor_bottom = 0.96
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
	nom.add_theme_font_size_override("font_size", 12)
	colonne.add_child(nom)
	texte = RichTextLabel.new()
	texte.size_flags_vertical = Control.SIZE_EXPAND_FILL
	texte.add_theme_font_size_override("normal_font_size", 12)
	texte.scroll_active = false
	colonne.add_child(texte)
	suite = Label.new()
	suite.text = "▼"
	suite.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	suite.add_theme_font_size_override("font_size", 10)
	colonne.add_child(suite)
	cadre.visible = false


# Ouvre la boîte avec une ou plusieurs répliques. "qui" = le nom affiché (vide = pas de nom, ex : un panneau).
func ouvrir(lignes: Array, qui := "") -> void:
	if lignes.is_empty():
		return
	repliques = lignes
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


func _process(delta: float) -> void:
	if not ouverte:
		return
	ecrites += delta * LETTRES_PAR_SECONDE
	texte.visible_characters = int(ecrites)
	suite.visible = ecrit_en_entier() and Engine.get_process_frames() % 60 < 40   # Le triangle clignote.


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
	if event.is_action_pressed("interagir") or clic:
		avancer()
		get_viewport().set_input_as_handled()
