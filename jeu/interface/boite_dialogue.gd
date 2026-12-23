# boite_dialogue.gd : la boîte de texte en bas de l'écran (paroles des villageois, panneaux, messages).
# Le texte s'écrit lettre par lettre. « Interagir » (E, Entrée, bouton A) ou un clic :
#   - si le texte s'écrit encore : il s'affiche d'un coup ;
#   - sinon : réplique suivante (ou fermeture après la dernière).
# Pendant qu'elle est ouverte, le héros ne bouge pas.
# Sa hauteur ne bouge JAMAIS pendant une réplique (bug du 2026-12-05 : elle sautait au rythme du triangle « ▼ ») :
#   - le triangle clignote en devenant transparent (il garde sa place) ;
#   - la place des réponses (« Oui », « Non ») est gardée dès le début ;
#   - si une réplique est trop longue pour l'écran, sa police rapetisse un peu (la boîte ne sort jamais de l'écran).
# LES CHOIX (réponses du héros, voir jeu/systemes/dialogues.gd) :
#   - réponses courtes (« Oui », « Non ») : en ligne, côte à côte ;
#   - vraies phrases (« Je vous tiens compagnie. ») : en LISTE, l'une sous l'autre, sous la réplique ;
#   - flèches (clavier ou manette) pour choisir, Entrée / E / bouton A pour valider ; la souris : survol + clic ;
#   - un choix DÉJÀ VU est écrit plus pâle (discret) ;
#   - le choix fait est gardé dans « choix_fait » (lu par dialogues.gd quand la boîte se ferme).
# LE PORTRAIT : sa place est prévue à gauche du texte (« portrait », caché tant qu'il n'y a pas d'image).

class_name BoiteDialogue
extends CanvasLayer

signal fini              # Envoyé quand la dernière réplique est fermée.
signal choisi(index: int)   # Envoyé quand on a choisi une réponse (0 = la première : « Oui »...).

const LETTRES_PAR_SECONDE := 45.0   # Vitesse d'écriture.
const HAUTEUR_MAX := 0.9            # La boîte ne dépasse jamais 90 % de la hauteur de l'écran.
const POLICE_MINI := 8              # La plus petite police permise pour une réplique trop longue.
const MARGE_COTES := 12             # L'espace entre le bord doré et le texte, à gauche et à droite.
const LONGUEUR_COURTE := 16         # Une réponse de plus de 16 lettres = une phrase : les réponses vont en liste.
const ECART_LIGNE := 24             # Pixels entre deux réponses courtes, côte à côte.
const ECART_LISTE := 1              # Pixels entre deux lignes de la liste.
const ECART_PORTRAIT := 8           # Pixels entre le portrait et le texte.
const TAILLE_PORTRAIT := 48         # La taille prévue du portrait (en pixels du jeu, en taille « petit »).
const COULEUR_CHOIX := StyleMenu.TEXTE        # Une réponse (pas encore choisie).
const COULEUR_CHOIX_VU := StyleMenu.PALE   # Une réponse déjà vue : plus pâle.
const COULEUR_OR := StyleMenu.OR          # La réponse sous le curseur : dorée.
const COULEUR_OR_VU := Color(0.78, 0.68, 0.48)      # La réponse sous le curseur, déjà vue : un or plus pâle.

var repliques: Array = []           # Les répliques à afficher, une par une.
var index := 0                      # La réplique affichée.
var ecrites := 0.0                  # Combien de lettres sont déjà écrites.
var ouverte := false                # Vrai pendant qu'on lit.
var _ouverte_depuis := 0            # (Pour ne pas fermer avec le même appui qui a ouvert.)
var _lettres_dites := 0             # Les lettres déjà « dites » (un petit blip de voix toutes les 2 lettres, voir sons.gd).
const LETTRES_PAR_BLIP := 2         # Un blip toutes les 2 lettres (style Animal Crossing).

var cadre: PanelContainer           # Le cadre de la boîte.
var portrait: TextureRect           # La place du PORTRAIT de celui qui parle (plus tard ; caché pour l'instant).
var nom: Label                      # Le nom de celui qui parle (titre en haut de la boîte).
var separateur_nom: ColorRect       # Fin trait doré sous le titre (caché quand il n'y a pas de nom).
var texte: RichTextLabel            # Le texte.
var suite: Label                    # Le petit triangle « suite ».
var bas: MarginContainer            # Le bas de la boîte : le triangle OU les réponses (au même endroit).
var hauteur_bouton := 0.0           # La hauteur d'un bouton de réponse (pour lui garder sa place).
var hauteur_bouton_liste := 0.0     # La hauteur d'une ligne de la liste de réponses.
var hauteur_ligne := 0.0            # La hauteur d'une ligne de texte (pour garder la place de 2 ou 3 lignes).
var ligne_choix: HBoxContainer      # Les réponses COURTES (« Oui », « Non »), côte à côte.
var liste_choix: VBoxContainer      # Les réponses en LISTE (des phrases), l'une sous l'autre.
var choix: Array = []               # Les réponses proposées (vide = pas de question).
var choix_vus: Array = []           # Pour chaque réponse : vrai si elle a déjà été choisie (écrite plus pâle).
var choix_fait := -1                # La réponse choisie (-1 = aucune : la boîte s'est fermée sans question).


func _ready() -> void:
	layer = 50                                                # Au-dessus du jeu, sous le fondu noir.
	cadre = PanelContainer.new()
	cadre.anchor_left = 0.08                                  # En bas, sur presque toute la largeur.
	cadre.anchor_right = 0.92
	cadre.anchor_top = 0.96                                   # Collée en bas ; sa HAUTEUR suit la taille du texte
	cadre.anchor_bottom = 0.96                                # (réglage « taille du texte ») : elle grandit vers le haut.
	cadre.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var style := StyleBoxFlat.new()                           # Fond sombre, bord doré, coins un peu arrondis.
	style.bg_color = StyleMenu.FOND
	style.border_color = StyleMenu.BORD_OR
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	style.content_margin_left = MARGE_COTES
	style.content_margin_right = MARGE_COTES
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	cadre.add_theme_stylebox_override("panel", style)
	add_child(cadre)
	var rangee := HBoxContainer.new()                         # Une rangée : le portrait (plus tard), puis le texte.
	rangee.add_theme_constant_override("separation", ECART_PORTRAIT)
	cadre.add_child(rangee)
	portrait = TextureRect.new()                              # LE PORTRAIT : sa place est prête, mais rien n'est dessiné.
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE     # (Plus tard : portrait.texture = son image ; portrait.visible = true.)
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.size_flags_vertical = Control.SIZE_SHRINK_BEGIN  # (En haut, à gauche du nom.)
	portrait.visible = false                                  # Caché : pas encore d'images de portrait.
	rangee.add_child(portrait)
	var colonne := VBoxContainer.new()
	colonne.size_flags_horizontal = Control.SIZE_EXPAND_FILL  # Le texte prend toute la place qui reste.
	rangee.add_child(colonne)
	nom = Label.new()
	nom.add_theme_color_override("font_color", StyleMenu.OR)   # Couleur dorée du titre.
	nom.add_theme_constant_override("outline_size", 2)                   # Contour sombre pour détacher le titre.
	nom.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.08, 0.95))
	colonne.add_child(nom)
	separateur_nom = ColorRect.new()                                     # Ligne dorée discrète sous le nom.
	separateur_nom.custom_minimum_size.y = 1.0
	separateur_nom.color = Color(StyleMenu.BORD_OR, 0.45)
	separateur_nom.visible = false
	colonne.add_child(separateur_nom)
	texte = RichTextLabel.new()
	texte.size_flags_vertical = Control.SIZE_EXPAND_FILL
	texte.scroll_active = false
	texte.fit_content = true                                  # La zone de texte prend la hauteur de TOUT le texte...
	texte.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING   # ... même pendant qu'il s'écrit.
	colonne.add_child(texte)
	bas = MarginContainer.new()                               # Le bas : ses enfants sont posés L'UN SUR L'AUTRE.
	colonne.add_child(bas)
	ligne_choix = HBoxContainer.new()                         # Les réponses courtes : des boutons (clavier ET souris).
	ligne_choix.alignment = BoxContainer.ALIGNMENT_CENTER
	ligne_choix.add_theme_constant_override("separation", ECART_LIGNE)
	ligne_choix.visible = false
	bas.add_child(ligne_choix)
	liste_choix = VBoxContainer.new()                         # Les réponses en liste (des phrases), au même endroit.
	liste_choix.add_theme_constant_override("separation", ECART_LISTE)
	liste_choix.visible = false
	bas.add_child(liste_choix)
	suite = Label.new()
	suite.text = "▼"
	suite.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	suite.modulate.a = 0.0                                    # Invisible au départ, mais il garde sa place.
	bas.add_child(suite)
	cadre.visible = false
	appliquer_taille()                                        # Les tailles de police du réglage.
	Reglages.taille_texte_changee.connect(appliquer_taille)   # Et à chaque changement du réglage.
	for c in [cadre, rangee, portrait, colonne, nom, separateur_nom, texte, bas, ligne_choix, liste_choix, suite]:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE          # Un clic SUR la boîte la traverse et fait avancer (23/12 : elle l'avalait). Les boutons des réponses gardent le leur.


# Règle les polices selon le réglage « taille du texte » (petit, normal, grand, très grand).
# La boîte garde toujours la place d'au moins 3 lignes, et grandit si une réplique est plus longue.
func appliquer_taille() -> void:
	var taille := Reglages.police_dialogue(12)                         # 12 en « petit » (l'ancienne taille), 15 en « normal »...
	nom.add_theme_font_size_override("font_size", taille)
	texte.add_theme_font_size_override("normal_font_size", taille)
	suite.add_theme_font_size_override("font_size", Reglages.police_dialogue(10))
	for b in ligne_choix.get_children() + liste_choix.get_children():
		b.add_theme_font_size_override("font_size", taille)
	hauteur_ligne = texte.get_theme_font("normal_font").get_height(taille)   # La hauteur d'une ligne.
	portrait.custom_minimum_size = Vector2.ONE * Reglages.taille_dialogue(TAILLE_PORTRAIT)   # (La place du portrait.)
	var essai := _bouton("Oui", false, false)                 # Un bouton d'essai, pour mesurer sa hauteur...
	ligne_choix.add_child(essai)
	hauteur_bouton = essai.get_combined_minimum_size().y      # ... (c'est la place gardée pour les réponses)...
	essai.free()                                              # ... puis on l'enlève.
	var essai_liste := _bouton("Oui", true, false)            # Pareil pour une ligne de la liste.
	liste_choix.add_child(essai_liste)
	hauteur_bouton_liste = essai_liste.get_combined_minimum_size().y
	essai_liste.free()
	_reserver_bas()
	_ajuster_hauteur()


# Vrai si les réponses vont en LISTE (l'une sous l'autre) : des phrases, ou trop de réponses pour une seule ligne.
func en_liste() -> bool:
	return choix.any(func(c): return str(c).length() > LONGUEUR_COURTE) or _ligne_trop_large()


# Vrai si les réponses côte à côte sortiraient de la boîte (ex : les 6 ordres d'un compagnon, 22/12).
func _ligne_trop_large() -> bool:
	if choix.size() < 2 or cadre.size.x <= 0.0:               # (Une seule réponse, ou boîte pas encore mesurée.)
		return false
	var police := ligne_choix.get_theme_font("font", "Button")   # La police des boutons.
	var marges := ligne_choix.get_theme_stylebox("normal", "Button").get_minimum_size().x   # Les bords d'un bouton.
	var total := ECART_LIGNE * (choix.size() - 1.0)           # Les espaces entre les boutons...
	for c in choix:                                           # ... plus la largeur de chacun.
		total += police.get_string_size(str(c), HORIZONTAL_ALIGNMENT_LEFT, -1, Reglages.police_dialogue(12)).x + marges
	return total > cadre.size.x - MARGE_COTES * 2


# Le conteneur des réponses en ce moment : la liste (phrases) ou la ligne (réponses courtes).
func boutons_choix() -> BoxContainer:
	return liste_choix if en_liste() else ligne_choix


# Le bas de la boîte garde la place des réponses pendant TOUTE une conversation qui finit par une question
# (sinon la boîte grandirait d'un coup quand les réponses apparaissent).
func _reserver_bas() -> void:
	var lignes_mini := 2.0 if en_liste() else 3.0             # Au moins 3 lignes de texte (2 si une liste de réponses suit :
	texte.custom_minimum_size.y = ceilf(hauteur_ligne * lignes_mini)   # sinon un grand vide entre la réplique et les réponses).
	if choix.is_empty():
		bas.custom_minimum_size.y = 0.0                       # Pas de question : rien à garder.
	elif en_liste():                                          # Une liste : la place de toutes ses lignes.
		bas.custom_minimum_size.y = choix.size() * hauteur_bouton_liste + (choix.size() - 1) * ECART_LISTE
	else:
		bas.custom_minimum_size.y = hauteur_bouton            # Une ligne de boutons.


# Change la police du texte de la réplique (seulement si elle change : sinon Godot refait la mise en page).
func _police_du_texte(taille: int) -> void:
	if texte.get_theme_font_size("normal_font_size") != taille:
		texte.add_theme_font_size_override("normal_font_size", taille)


# La hauteur du cadre = celle de son contenu (nom + texte + réponses + triangle), collée en bas de l'écran.
# Si c'est plus haut que HAUTEUR_MAX de l'écran, la police de la réplique rapetisse jusqu'à ce que ça tienne.
func _ajuster_hauteur() -> void:
	var largeur := cadre.size.x - MARGE_COTES * 2             # La largeur du texte (connue tout de suite)...
	if portrait.visible:                                      # (moins la place du portrait, s'il est montré)
		largeur -= portrait.custom_minimum_size.x + ECART_PORTRAIT
	if largeur > 0.0 and texte.size.x != largeur:
		texte.size.x = largeur                                # ... pour mesurer la hauteur du texte sans attendre.
	var limite := get_viewport().get_visible_rect().size.y * HAUTEUR_MAX   # La hauteur à ne pas dépasser.
	var taille := Reglages.police_dialogue(12)                         # La police prévue pour le réglage...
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
# "vus" : (facultatif) pour chaque réponse, vrai si elle a déjà été choisie (elle s'écrit plus pâle).
func ouvrir(lignes: Array, qui := "", reponses: Array = [], vus: Array = []) -> void:
	if lignes.is_empty():
		return
	repliques = lignes
	choix = reponses
	choix_vus = vus
	choix_fait = -1                                           # Aucune réponse choisie pour l'instant.
	index = 0
	nom.text = qui                                            # Le nom en haut de la boîte (titre).
	nom.visible = qui != ""
	separateur_nom.visible = qui != ""                        # Le trait sous le titre suit sa visibilité.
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
	for b in ligne_choix.get_children() + liste_choix.get_children():
		b.get_parent().remove_child(b)                        # Retiré tout de suite (la mesure ci-dessous ne le compte plus)...
		b.queue_free()                                        # ... et détruit un peu plus tard (il envoie peut-être encore son clic).
	ligne_choix.visible = false
	liste_choix.visible = false
	suite.visible = true                                      # Le triangle reprend sa place (transparent).
	suite.modulate.a = 0.0
	_ajuster_hauteur()                                        # La bonne hauteur DÈS la 1re image (pas celle d'avant).


# Un bouton de réponse. "phrase" = une ligne de la liste (alignée à gauche, sans fond) ; "vu" = déjà choisie (plus pâle).
func _bouton(texte_bouton: String, phrase: bool, vu: bool) -> Button:
	var b := Button.new()
	b.text = texte_bouton
	b.add_theme_font_size_override("font_size", Reglages.police_dialogue(12))
	if phrase:                                                # Une ligne de la liste :
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT               #   alignée à gauche, comme le texte,
		var vide := StyleBoxEmpty.new()                       #   sans fond (seulement le texte)...
		vide.content_margin_left = 8
		vide.content_margin_top = 1
		vide.content_margin_bottom = 1
		var dessus := StyleBoxFlat.new()                      #   ... et, sous le curseur : un léger fond et un trait doré à gauche.
		dessus.bg_color = Color(1, 1, 1, 0.07)
		dessus.border_color = COULEUR_OR
		dessus.border_width_left = 2
		dessus.content_margin_left = 8
		dessus.content_margin_top = 1
		dessus.content_margin_bottom = 1
		b.add_theme_stylebox_override("normal", vide)
		for etat in ["focus", "hover", "pressed", "hover_pressed"]:
			b.add_theme_stylebox_override(etat, dessus)
		b.add_theme_color_override("font_color", COULEUR_CHOIX_VU if vu else COULEUR_CHOIX)
		for etat in ["font_focus_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
			b.add_theme_color_override(etat, COULEUR_OR_VU if vu else COULEUR_OR)
	b.mouse_entered.connect(b.grab_focus)                     # La souris passe dessus : c'est lui qui est choisi.
	return b


# La dernière réplique est écrite : on montre les réponses (s'il y en a).
func _montrer_choix() -> void:
	var conteneur := boutons_choix()
	if choix.is_empty() or conteneur.visible or index != repliques.size() - 1:
		return
	conteneur.visible = true
	suite.visible = false                                     # Les réponses prennent la place du triangle.
	for i in choix.size():
		var b := _bouton(str(choix[i]), conteneur == liste_choix, i < choix_vus.size() and choix_vus[i])
		b.pressed.connect(_choisir.bind(i))                   # Clic de souris (ou Entrée) sur le bouton.
		conteneur.add_child(b)
	(conteneur.get_child(0) as Button).grab_focus()           # La 1re réponse est choisie au départ (flèches pour changer).


func _choisir(i: int) -> void:
	choix_fait = i                                            # (Retenu : dialogues.gd le lit quand la boîte se ferme.)
	fermer()
	choisi.emit(i)


# La réponse qui a le focus (celle que E validera), ou -1.
func choix_actuel() -> int:
	var conteneur := boutons_choix()
	for i in conteneur.get_child_count():
		if (conteneur.get_child(i) as Button).has_focus():
			return i
	return 0 if conteneur.visible else -1


# Vrai si les réponses sont affichées (en ligne ou en liste).
func choix_affiches() -> bool:
	return ligne_choix.visible or liste_choix.visible


func _process(delta: float) -> void:
	if not ouverte:
		return
	_ajuster_hauteur()                                        # (Le contenu a pu changer : nouvelle réplique, réponses...)
	ecrites += delta * LETTRES_PAR_SECONDE
	texte.visible_characters = int(ecrites)
	_dire_lettres()                                           # Petits blips de voix pendant l'écriture.
	if ecrit_en_entier():
		_montrer_choix()
	var montre := ecrit_en_entier() and not choix_affiches() and Engine.get_process_frames() % 60 < 40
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
	if choix_affiches():                                      # Une question : E valide la réponse choisie.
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
	var conteneur := boutons_choix()
	if conteneur.visible and conteneur.get_child_count() > 1:   # Flèches (ou manette) : changer de réponse.
		var i := choix_actuel()
		if event.is_action_pressed("gauche") or event.is_action_pressed("haut"):
			(conteneur.get_child(maxi(i - 1, 0)) as Button).grab_focus()
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("droite") or event.is_action_pressed("bas"):
			(conteneur.get_child(mini(i + 1, conteneur.get_child_count() - 1)) as Button).grab_focus()
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("interagir") or clic:
		avancer()
		get_viewport().set_input_as_handled()
