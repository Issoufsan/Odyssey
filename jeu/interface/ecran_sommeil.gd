# ecran_sommeil.gd : DORMIR (ticket #23, choix B + C d'Issouf). Ouvert par Monde.dormir().
#   1. « Dormir jusqu'à... ◄ 7 h ► » : ← → changent l'heure, E valide, Échap annule ;
#   2. la nuit passe : le ciel change de couleur, la lune ou le soleil avance, l'heure défile ;
#   3. certaines nuits, un rêve : des phrases sur fond noir (voir reves.gd) ;
#   4. le résumé du réveil : le jour, l'heure, le temps qu'il fait, la vie.
# E fait avancer les étapes 2 à 4 plus vite. Le monde est bloqué pendant ce temps (Monde.en_voyage).

class_name EcranSommeil  # Utilisable partout sous le nom « EcranSommeil ».
extends CanvasLayer      # Une couche d'affichage, au-dessus du voile noir.

signal heure_choisie(heure: int)   # L'heure du réveil (-1 = on ne dort pas).
signal suite                       # E : étape suivante.

const OR := StyleMenu.OR                 # Le doré des menus.
const TEXTE := StyleMenu.TEXTE             # Le texte clair.
const REVEIL := 7                                  # L'heure proposée au départ.
const DUREE_CIEL := 2.6                            # Secondes pour voir la nuit passer.
const DUREE_PHRASE := 3.2                          # Secondes pour lire une phrase de rêve.
const DUREE_RESUME := 6.0                          # Le résumé se ferme tout seul après ce temps.
# La couleur du ciel selon l'heure : [heure, couleur] (entre deux, on mélange).
const CIEL := [[0.0, Color("0d1030")], [4.5, Color("1a1a4a")], [6.0, Color("8a4a6a")], [7.0, Color("e0965a")], [9.0, Color("6fb2ee")],
	[17.0, Color("6fb2ee")], [19.5, Color("e08a50")], [21.0, Color("3a2a60")], [24.0, Color("0d1030")]]
const TEMPS := {"clair": "Beau temps", "nuageux": "Ciel nuageux", "pluie": "Pluie", "brouillard": "Brouillard", "orage": "Orage"}   # Le temps, en clair.

static var rapidite := 1.0         # Les tests vont plus vite (10 = dix fois).

var heure := REVEIL                # L'heure choisie.
var etape := "choix"               # "choix", "ciel", "reve" ou "resume".
var fond: ColorRect                # Le fond (noir transparent, puis le ciel, puis noir).
var astre: Label                   # La lune ou le soleil.
var titre: Label                   # La grande ligne.
var detail: Label                  # Les petites lignes.
var pied: Label                    # L'aide en bas.
var btn_moins: Button              # Flèche gauche de l'heure (souris).
var btn_plus: Button               # Flèche droite de l'heure (souris).
var boutons_choix: HBoxContainer   # Boutons « Dormir » et « Annuler » (souris).
var _ouvert_a := 0                 # L'image d'ouverture (le E du lit ne doit pas valider tout de suite).


# Ouvre l'écran dans le monde.
static func ouvrir(parent: Node) -> EcranSommeil:
	var e := EcranSommeil.new()
	parent.add_child(e)
	return e


# Combien d'heures dormir pour se réveiller à cette heure (toujours plus de 0, 24 au plus).
static func heures_jusqu_a(h: int) -> float:
	var attente := fposmod(h - Horloge.heure, 24.0)
	return attente if attente > 0.01 else 24.0


# La couleur du ciel à cette heure.
static func couleur_ciel(h: float) -> Color:
	for i in range(1, CIEL.size()):
		if h <= CIEL[i][0]:                                      # Entre deux couleurs connues : le mélange.
			return CIEL[i - 1][1].lerp(CIEL[i][1], inverse_lerp(CIEL[i - 1][0], CIEL[i][0], h))
	return CIEL[0][1]


func _ready() -> void:
	layer = 120                                                  # Au-dessus du voile, des dialogues et des menus.
	add_to_group("ecran_sommeil")                                # (Pour les tests et les captures.)
	_ouvert_a = Engine.get_process_frames()
	fond = ColorRect.new()                                       # Le fond couvre tout l'écran.
	fond.color = Color(0.03, 0.02, 0.08, 0.75)
	fond.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fond)
	astre = _label(Color.WHITE, 34)                              # La lune / le soleil (caché au départ).
	astre.visible = false
	var centre := CenterContainer.new()                          # Les textes, au milieu de l'écran.
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(centre)
	add_child(astre)
	var colonne := VBoxContainer.new()
	colonne.add_theme_constant_override("separation", 8)
	centre.add_child(colonne)
	var ligne_heure := HBoxContainer.new()                       # L'heure encadrée par les flèches cliquables.
	ligne_heure.alignment = BoxContainer.ALIGNMENT_CENTER
	ligne_heure.add_theme_constant_override("separation", 12)
	colonne.add_child(ligne_heure)
	btn_moins = _bouton("◄", 14, changer.bind(-1))
	ligne_heure.add_child(btn_moins)
	titre = _label(OR, 20)
	ligne_heure.add_child(titre)
	btn_plus = _bouton("►", 14, changer.bind(1))
	ligne_heure.add_child(btn_plus)
	detail = _label(TEXTE, 12)
	colonne.add_child(detail)
	boutons_choix = HBoxContainer.new()                          # Boutons de validation / annulation à la souris.
	boutons_choix.alignment = BoxContainer.ALIGNMENT_CENTER
	boutons_choix.add_theme_constant_override("separation", 12)
	colonne.add_child(boutons_choix)
	boutons_choix.add_child(_bouton("Dormir", 10, func(): heure_choisie.emit(heure)))
	boutons_choix.add_child(_bouton("Annuler", 10, func(): heure_choisie.emit(-1)))
	pied = _label(TEXTE, 9)
	colonne.add_child(pied)
	for l: Label in [detail, pied]:                              # Un texte trop long passe à la ligne (grande taille du texte).
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = minf(560.0, get_viewport().get_visible_rect().size.x * 0.9)
	_montrer_choix()


# Un bouton au style du jeu pour l'écran de sommeil.
func _bouton(texte_btn: String, taille: int, action: Callable) -> Button:
	var b := Button.new()
	b.text = texte_btn
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", Reglages.police(taille))
	StyleMenu.habiller_bouton(b, 4)
	b.pressed.connect(action)
	return b


# Un texte centré, avec un contour sombre (lisible sur tous les ciels).
func _label(couleur: Color, taille: int) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", couleur)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("outline_size", 4)
	l.add_theme_font_size_override("font_size", Reglages.police(taille))
	return l


# ------------------------------------------------------------------ 1. L'HEURE DU RÉVEIL

func _montrer_choix() -> void:
	var duree := roundi(heures_jusqu_a(heure))                   # « 9 heures de sommeil ».
	btn_moins.visible = true
	btn_plus.visible = true
	boutons_choix.visible = true
	titre.autowrap_mode = TextServer.AUTOWRAP_OFF
	titre.custom_minimum_size.x = 0
	titre.text = "%d h 00" % heure
	detail.text = "Dormir jusqu'à cette heure ?\n%d heure%s de sommeil" % [duree, "s" if duree > 1 else ""]
	pied.text = "← → / cliquer : changer l'heure  ·  E : dormir  ·  Échap : annuler"


# Attend le choix du joueur. Renvoie l'heure, ou -1 s'il annule.
func choisir_heure() -> int:
	return await heure_choisie


# Change l'heure d'un cran (après 23 h : 0 h).
func changer(sens: int) -> void:
	heure = posmod(heure + sens, 24)
	Sons.jouer_effet("menu_deplacer")
	_montrer_choix()


# ------------------------------------------------------------------ 2. LA NUIT PASSE

# Montre le ciel qui change, depuis "depart" pendant "heures" heures (avant le réveil).
func montrer_ciel(depart: float, heures: float) -> void:
	etape = "ciel"
	btn_moins.visible = false
	btn_plus.visible = false
	boutons_choix.visible = false
	titre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	titre.custom_minimum_size.x = minf(560.0, get_viewport().get_visible_rect().size.x * 0.9)
	detail.text = ""
	pied.text = ""
	astre.visible = true
	var temps := 0.0
	while temps < DUREE_CIEL and etape == "ciel":                # (E met l'étape à « fini » : on sort tout de suite.)
		var h := fposmod(depart + heures * temps / DUREE_CIEL, 24.0)
		fond.color = couleur_ciel(h)
		titre.text = "%d h" % int(h)
		var jour := h >= 6.5 and h < 20.0                        # Le soleil le jour, la lune la nuit.
		astre.text = "●"
		astre.add_theme_color_override("font_color", Color("ffe08a") if jour else Color("e8ecff"))
		var part := inverse_lerp(6.5, 20.0, h) if jour else fposmod(h - 20.0, 24.0) / 10.5   # Son chemin, de gauche à droite.
		var ecran := get_viewport().get_visible_rect().size
		astre.position = Vector2(ecran.x * (0.1 + 0.8 * part), ecran.y * (0.42 - 0.3 * sin(PI * part))) - astre.size / 2.0
		await get_tree().process_frame
		temps += get_process_delta_time() * rapidite
	astre.visible = false


# ------------------------------------------------------------------ 3. LE RÊVE

func montrer_reve(phrases: Array) -> void:
	etape = "reve"
	btn_moins.visible = false
	btn_plus.visible = false
	boutons_choix.visible = false
	titre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	titre.custom_minimum_size.x = minf(560.0, get_viewport().get_visible_rect().size.x * 0.9)
	fond.color = Color(0.02, 0.01, 0.06)                         # Presque noir, un peu violet.
	detail.text = ""
	pied.text = "E / clic : suite"
	titre.add_theme_color_override("font_color", Color("cfd6ff"))   # Une couleur froide, de rêve.
	for p in phrases:
		titre.text = p
		titre.modulate.a = 0.0
		create_tween().tween_property(titre, "modulate:a", 1.0, 0.6 / rapidite)   # Chaque phrase apparaît doucement.
		await _attendre(DUREE_PHRASE)
	titre.modulate.a = 1.0
	titre.add_theme_color_override("font_color", OR)


# ------------------------------------------------------------------ 4. LE RÉSUMÉ

func montrer_resume() -> void:
	etape = "resume"
	btn_moins.visible = false
	btn_plus.visible = false
	boutons_choix.visible = false
	titre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	titre.custom_minimum_size.x = minf(560.0, get_viewport().get_visible_rect().size.x * 0.9)
	fond.color = couleur_ciel(Horloge.heure).darkened(0.45)      # Le ciel du réveil, assombri pour lire.
	titre.text = "Jour %d" % Horloge.jour
	detail.text = "%d h 00\n%s\nVie %d / %d  ·  PM %d / %d" % [int(Horloge.heure + 0.01), TEMPS.get(Meteo.temps_actuel(), ""), EtatHeros.pv, EtatHeros.pv_max(), Progression.pm, Progression.pm_max()]
	pied.text = "E / clic : se lever"
	await _attendre(DUREE_RESUME)


# Attend ce temps, ou E.
func _attendre(secondes: float) -> void:
	var minuterie := get_tree().create_timer(secondes / rapidite)
	minuterie.timeout.connect(suite.emit)
	await suite
	if minuterie.timeout.is_connected(suite.emit):               # (E avant la fin : cette minuterie ne doit plus rien faire.)
		minuterie.timeout.disconnect(suite.emit)


func _input(event: InputEvent) -> void:
	var clic_gauche: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if etape != "choix" and clic_gauche:                         # Souris : passer le ciel, le rêve ou le résumé.
		get_viewport().set_input_as_handled()
		if etape == "ciel":
			etape = "fini"
		else:
			suite.emit()
		return
	if not (event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion or event is InputEventAction):
		return
	get_viewport().set_input_as_handled()                        # Rien ne passe au jeu derrière.
	if Engine.get_process_frames() == _ouvert_a:                 # Le même appui que sur le lit : ignoré.
		return
	if etape == "choix":
		if event.is_action_pressed("gauche", true):
			changer(-1)
		elif event.is_action_pressed("droite", true):
			changer(1)
		elif event.is_action_pressed("interagir"):
			heure_choisie.emit(heure)
		elif event.is_action_pressed("annuler") or event.is_action_pressed("menu"):
			heure_choisie.emit(-1)
	elif event.is_action_pressed("interagir"):
		if etape == "ciel":
			etape = "fini"                                       # La nuit passe d'un coup.
		else:
			suite.emit()
