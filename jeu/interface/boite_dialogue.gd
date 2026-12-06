# boite_dialogue.gd : la boîte de texte en bas de l'écran (paroles des villageois, panneaux, messages).
# Le texte s'écrit lettre par lettre. « Interagir » (E, Entrée, bouton A) ou un clic :
#   - si le texte s'écrit encore : il s'affiche d'un coup ;
#   - sinon : réplique suivante (ou fermeture après la dernière).
# Pendant qu'elle est ouverte, le héros ne bouge pas.
# Sa hauteur ne bouge JAMAIS pendant une réplique (bug du 2026-12-05 : elle sautait au rythme du triangle « ▼ ») :
#   - le triangle clignote en devenant transparent (il garde sa place) ;
#   - la place des réponses (« Oui », « Non ») est gardée dès le début ;
#   - si une réplique est trop longue pour l'écran, sa police rapetisse un peu (la boîte ne sort jamais de l'écran).

class_name BoiteDialogue
extends CanvasLayer

signal fini              # Envoyé quand la dernière réplique est fermée.
signal choisi(index: int)   # Envoyé quand on a choisi une réponse (0 = la première : « Oui »...).

const LETTRES_PAR_SECONDE := 45.0   # Vitesse d'écriture.
const HAUTEUR_MAX := 0.9            # La boîte ne dépasse jamais 90 % de la hauteur de l'écran.
const POLICE_MINI := 8              # La plus petite police permise pour une réplique trop longue.
const MARGE_COTES := 12             # L'espace entre le bord doré et le texte, à gauche et à droite.

var repliques: Array = []           # Les répliques à afficher, une par une.
var index := 0                      # La réplique affichée.
var ecrites := 0.0                  # Combien de lettres sont déjà écrites.
var ouverte := false                # Vrai pendant qu'on lit.
var _ouverte_depuis := 0            # (Pour ne pas fermer avec le même appui qui a ouvert.)
var _lettres_dites := 0             # Les lettres déjà « dites » (un petit blip de voix toutes les 2 lettres, voir sons.gd).
const LETTRES_PAR_BLIP := 2         # Un blip toutes les 2 lettres (style Animal Crossing).

var cadre: PanelContainer           # Le cadre de la boîte.
var nom: Label                      # Le nom de celui qui parle.
var texte: RichTextLabel            # Le texte.
var suite: Label                    # Le petit triangle « suite ».
var bas: MarginContainer            # Le bas de la boîte : le triangle OU les réponses (au même endroit).
var hauteur_bouton := 0.0           # La hauteur d'un bouton de réponse (pour lui garder sa place).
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
	style.content_margin_left = MARGE_COTES
	style.content_margin_right = MARGE_COTES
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
	bas = MarginContainer.new()                               # Le bas : ses enfants sont posés L'UN SUR L'AUTRE.
	colonne.add_child(bas)
	ligne_choix = HBoxContainer.new()                         # Les réponses : des boutons (clavier ET souris).
	ligne_choix.alignment = BoxContainer.ALIGNMENT_CENTER
	ligne_choix.add_theme_constant_override("separation", 24)
	ligne_choix.visible = false
	bas.add_child(ligne_choix)
	suite = Label.new()
	suite.text = "▼"
	suite.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	suite.modulate.a = 0.0                                    # Invisible au départ, mais il garde sa place.
	bas.add_child(suite)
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
	var essai := Button.new()                                 # Un bouton d'essai, pour mesurer sa hauteur...
	essai.text = "Oui"
	essai.add_theme_font_size_override("font_size", taille)
	ligne_choix.add_child(essai)
	hauteur_bouton = essai.get_combined_minimum_size().y      # ... (c'est la place gardée pour les réponses)...
	essai.free()                                              # ... puis on l'enlève.
	_reserver_bas()
	_ajuster_hauteur()


# Le bas de la boîte garde la place des réponses pendant TOUTE une conversation qui finit par une question
# (sinon la boîte grandirait d'un coup quand les réponses apparaissent).
func _reserver_bas() -> void:
	bas.custom_minimum_size.y = 0.0 if choix.is_empty() else hauteur_bouton


# Change la police du texte de la réplique (seulement si elle change : sinon Godot refait la mise en page).
func _police_du_texte(taille: int) -> void:
	if texte.get_theme_font_size("normal_font_size") != taille:
		texte.add_theme_font_size_override("normal_font_size", taille)


# La hauteur du cadre = celle de son contenu (nom + texte + réponses + triangle), collée en bas de l'écran.
# Si c'est plus haut que HAUTEUR_MAX de l'écran, la police de la réplique rapetisse jusqu'à ce que ça tienne.
func _ajuster_hauteur() -> void:
	var largeur := cadre.size.x - MARGE_COTES * 2             # La largeur du texte (connue tout de suite)...
	if largeur > 0.0 and texte.size.x != largeur:
		texte.size.x = largeur                                # ... pour mesurer la hauteur du texte sans attendre.
	var limite := get_viewport().get_visible_rect().size.y * HAUTEUR_MAX   # La hauteur à ne pas dépasser.
	var taille := Reglages.police(12)                         # La police prévue pour le réglage...
	_police_du_texte(taille)
	while taille > POLICE_MINI and _hauteur_du_contenu() > limite:   # ... trop haut : un cran plus petit.
		taille -= 1
		_police_du_texte(taille)
	cadre.offset_top = cadre.offset_bottom - _hauteur_du_contenu()


# La hauteur dont la boîte a besoin, recalculée TOUT DE SUITE (pas à l'image suivante).
func _hauteur_du_contenu() -> float:
	texte.update_minimum_size()                               # Le texte a pu changer : on oublie l'ancienne mesure.
	return cadre.get_combined_minimum_size().y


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
	_reserver_bas()                                           # La place des réponses (ou pas).
	cadre.visible = true
	_afficher()


func _afficher() -> void:
	texte.text = str(repliques[index])
	ecrites = 0.0
	_lettres_dites = 0                                        # (Les blips repartent du début de la réplique.)
	texte.visible_characters = 0
	for b in ligne_choix.get_children():
		ligne_choix.remove_child(b)                           # Retiré tout de suite (la mesure ci-dessous ne le compte plus)...
		b.queue_free()                                        # ... et détruit un peu plus tard (il envoie peut-être encore son clic).
	ligne_choix.visible = false
	suite.visible = true                                      # Le triangle reprend sa place (transparent).
	suite.modulate.a = 0.0
	_ajuster_hauteur()                                        # La bonne hauteur DÈS la 1re image (pas celle d'avant).


# La dernière réplique est écrite : on montre les réponses (s'il y en a).
func _montrer_choix() -> void:
	if choix.is_empty() or ligne_choix.visible or index != repliques.size() - 1:
		return
	ligne_choix.visible = true
	suite.visible = false                                     # Les réponses prennent la place du triangle.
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
	_dire_lettres()                                           # Petits blips de voix pendant l'écriture.
	if ecrit_en_entier():
		_montrer_choix()
	var montre := ecrit_en_entier() and not ligne_choix.visible and Engine.get_process_frames() % 60 < 40
	suite.modulate.a = 1.0 if montre else 0.0                 # Le triangle clignote SANS changer la taille de la boîte.


# Pendant que le texte s'écrit : un blip de voix (celle de celui qui parle) toutes les 2 lettres,
# mais pas sur une espace ou une ponctuation (le blip « respire » entre les mots). Rien quand tout s'affiche d'un coup.
func _dire_lettres() -> void:
	if ecrit_en_entier() or int(ecrites) < _lettres_dites + LETTRES_PAR_BLIP:   # Texte fini, ou pas encore 2 lettres de plus.
		return
	_lettres_dites = int(ecrites)                             # Ces lettres sont dites.
	var lettre := texte.get_parsed_text().substr(_lettres_dites - 1, 1)   # La dernière lettre écrite.
	if lettre.strip_edges() != "" and not lettre in ".,;:!?…«»()-—":    # Une vraie lettre :
		Sons.blip(nom.text if nom.visible else "")            # un blip à la voix de celui qui parle (rien pour un panneau).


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
