# bandeau_objectif.gd : le BANDEAU D'OBJECTIF, en haut de l'écran, quand l'objectif d'une quête change.
# Un petit parchemin à l'encre dorée apparaît doucement, reste quelques secondes, puis s'efface :
#     ✦ Le chapeau de Léna ✦
#     Retourne voir Léna et dis-lui où est son chapeau.
# Plusieurs annonces d'un coup : elles passent l'une après l'autre (file d'attente).
# Il écoute Quetes.annonces.objectif_change (jeu/systemes/quetes.gd). Le monde (monde.gd) en pose un.

class_name BandeauObjectif  # Utilisable partout sous le nom « BandeauObjectif ».
extends CanvasLayer         # Une couche d'interface, au-dessus du jeu.

const DUREE := 4.0                                 # Secondes où le bandeau reste lisible.
const FONDU := 0.35                                # Secondes pour apparaître (et autant pour s'effacer).
const HAUT := 6                                    # Pixels entre le haut de l'écran et le bandeau.

var file: Array = []                               # Les annonces qui attendent : [[titre, texte], ...].
var restant := 0.0                                 # Secondes avant de passer à l'annonce suivante (0 = libre).
var cadre: PanelContainer                          # Le petit parchemin.
var titre: Label                                   # « ✦ Le chapeau de Léna ✦ ».
var texte: Label                                   # L'objectif.


func _ready() -> void:
	layer = 101                                    # Au-dessus du jeu et des cœurs, sous les fenêtres (sac, journal).
	process_mode = Node.PROCESS_MODE_ALWAYS        # Il s'efface même si le jeu est en pause.
	cadre = PanelContainer.new()                   # Le parchemin, bord doré.
	var s := StyleBoxFlat.new()
	s.bg_color = StyleMenu.FOND
	s.border_color = StyleMenu.BORD_OR
	s.set_border_width_all(2)
	s.set_corner_radius_all(3)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 4
	s.content_margin_bottom = 5
	cadre.add_theme_stylebox_override("panel", s)
	cadre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cadre.modulate.a = 0.0                         # Caché au départ.
	add_child(cadre)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 1)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cadre.add_child(col)
	titre = Label.new()                            # Le titre de la quête, à l'encre dorée.
	titre.add_theme_color_override("font_color", StyleMenu.OR)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(titre)
	texte = Label.new()                            # L'objectif, à l'encre brune.
	texte.add_theme_color_override("font_color", StyleMenu.TEXTE)
	texte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(texte)
	Quetes.annonces.objectif_change.connect(annoncer)   # On écoute les quêtes.
	Reglages.taille_texte_changee.connect(appliquer_taille)
	appliquer_taille()


# Les polices (réglage « taille du texte »).
func appliquer_taille() -> void:
	titre.add_theme_font_size_override("font_size", Reglages.police(9))
	texte.add_theme_font_size_override("font_size", Reglages.police(10))


# Une nouvelle annonce (titre de la quête, objectif) : dans la file.
func annoncer(titre_quete: String, objectif: String) -> void:
	if objectif == "":
		return
	file.append([titre_quete, objectif])           # Elle attend son tour.
	if restant <= 0.0:                             # Personne à l'écran : tout de suite.
		_suivante()


# Montre l'annonce suivante de la file.
func _suivante() -> void:
	if file.is_empty():
		return
	var a: Array = file.pop_front()
	titre.text = "✦ %s ✦" % a[0]
	texte.text = a[1]
	restant = DUREE + 2 * FONDU                    # Le temps de la montrer (fondus compris).


func _process(delta: float) -> void:
	if restant > 0.0:
		restant -= delta
		var ecoule := DUREE + 2 * FONDU - restant  # Le temps déjà passé.
		cadre.modulate.a = clampf(minf(ecoule, restant) / FONDU, 0.0, 1.0)   # Fondu à l'entrée et à la sortie.
		if restant <= 0.0:
			cadre.modulate.a = 0.0
			_suivante()                            # L'annonce suivante (s'il y en a une).
	var ecran := get_viewport().get_visible_rect().size   # Centré en haut, pas plus large que 80 % de l'écran.
	var police := texte.get_theme_font("font")                    # La largeur du texte sur une seule ligne...
	var largeur := police.get_string_size(texte.text, HORIZONTAL_ALIGNMENT_LEFT, -1, texte.get_theme_font_size("font_size")).x
	texte.custom_minimum_size.x = minf(ceilf(largeur) + 2, ecran.x * 0.8 - 24)   # ... au plus 80 % de l'écran (sinon : à la ligne).
	cadre.reset_size()
	cadre.position = Vector2(floorf((ecran.x - cadre.size.x) / 2.0), HAUT)
	var monde := get_tree().get_first_node_in_group("monde") as Monde   # La vie est affichée en haut à gauche :
	if monde != null and monde.hud != null and monde.hud.vie.modulate.a > 0.0:   # ... le bandeau se pousse à droite pour ne pas la couvrir.
		var fin_vie := monde.hud.vie.get_global_rect().end.x + 8.0
		cadre.position.x = clampf(fin_vie, cadre.position.x, maxf(cadre.position.x, ecran.x - cadre.size.x - 4.0))


# Vrai si le bandeau se voit en ce moment (pour les tests).
func est_visible() -> bool:
	return restant > 0.0
