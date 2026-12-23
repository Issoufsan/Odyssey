# icone_sauvegarde.gd : la petite icône DISCRÈTE en haut à droite pendant une sauvegarde (le coin libre : les cœurs
# sont en haut à gauche, l'aide des menus en bas).
#   - pendant l'écriture : un petit cercle de points qui tourne et « Sauvegarde… » ;
#   - ensuite : une coche verte et « Partie sauvegardée » (ou une croix rouge et « Échec de la sauvegarde ») ;
#   - elle reste un court moment, puis s'efface en douceur.
# Elle appartient à l'autoload Sauvegarde (sauvegarde.gd) : sauvegarde automatique, menu pause, autel.

class_name IconeSauvegarde   # Utilisable partout sous le nom « IconeSauvegarde ».
extends CanvasLayer          # Une couche d'affichage, au-dessus du jeu.

const OR := StyleMenu.OR          # Le doré des points qui tournent.
const VERT := Color(0.55, 0.9, 0.5)         # La coche (réussi).
const ROUGE := Color(0.95, 0.4, 0.35)       # La croix (raté).
const TEXTE := StyleMenu.TEXTE       # Le texte (crème).
const NB_POINTS := 8                        # Le nombre de points du cercle qui tourne.

var cadre: PanelContainer                   # Le petit cadre sombre.
var dessin: Control                         # Le petit dessin (points qui tournent, coche ou croix).
var texte: Label                            # « Sauvegarde… » / « Partie sauvegardée ».
var etat := ""                              # "" (caché), "en_cours", "ok" ou "echec".
var reste := 0.0                            # Secondes avant de commencer à s'effacer.
var tour := 0.0                             # L'avancement du cercle qui tourne.
var _en_attente := false                    # Vrai si un message attend la fin d'une scène animée.
var _attente_fini := false                  # Le paramètre "fini" retenu pendant la scène.
var _attente_ok := true                     # Le paramètre "ok" retenu pendant la scène.


func _ready() -> void:
	layer = 120                                          # Au-dessus de tout (même du menu pause).
	process_mode = Node.PROCESS_MODE_ALWAYS              # Elle tourne même quand le jeu est en pause.
	cadre = PanelContainer.new()                         # Le cadre...
	var style := StyleBoxFlat.new()                      # ... sombre, bord doré fin, coins arrondis.
	style.bg_color = Color(StyleMenu.NOIR, 0.8)
	style.border_color = Color(StyleMenu.BORD_OR, 0.8)
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = 6                        # (un peu d'espace à l'intérieur)
	style.content_margin_right = 6
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	cadre.add_theme_stylebox_override("panel", style)
	cadre.anchor_left = 1.0                              # En haut à droite de l'écran...
	cadre.anchor_right = 1.0
	cadre.grow_horizontal = Control.GROW_DIRECTION_BEGIN # ... il grandit vers la gauche (et vers le bas)...
	cadre.offset_right = -6                              # ... à 6 pixels des bords.
	cadre.offset_top = 6
	cadre.mouse_filter = Control.MOUSE_FILTER_IGNORE     # (la souris passe à travers)
	add_child(cadre)
	var ligne := HBoxContainer.new()                     # Le dessin, puis le texte, côte à côte.
	ligne.add_theme_constant_override("separation", 4)
	cadre.add_child(ligne)
	dessin = Control.new()                               # Le petit dessin (fait à la main dans _dessiner).
	dessin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dessin.draw.connect(_dessiner)
	ligne.add_child(dessin)
	texte = Label.new()                                  # Le texte.
	texte.add_theme_color_override("font_color", TEXTE)
	texte.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ligne.add_child(texte)
	cadre.visible = false                                # Caché au départ.
	_tailles()                                           # Tailles d'après le réglage « taille du texte »...
	Reglages.taille_texte_changee.connect(_tailles)      # ... et à chaque changement.


# Les tailles suivent le réglage « taille du texte » (règle commune de l'interface).
func _tailles() -> void:
	texte.add_theme_font_size_override("font_size", Reglages.police(8))   # Petit texte discret.
	var cote := roundf(Reglages.taille_interface(9))     # Le petit dessin : à peu près la hauteur du texte.
	dessin.custom_minimum_size = Vector2(cote, cote)


# Vrai si une cinématique est en cours (on diffère l'affichage jusqu'à sa fin).
func _en_scene() -> bool:
	return is_inside_tree() and not get_tree().get_nodes_in_group("cinematiques").is_empty()


# Montre l'icône. fini = faux : « Sauvegarde… » (en cours) ; fini = vrai : le résultat (ok ou échec).
func montrer(fini: bool, ok := true) -> void:
	if not is_inside_tree():                             # (Pas encore prête : rien.)
		return
	if _en_scene():                                      # Pendant une scène animée : on diffère le message à la fin.
		_en_attente = true
		_attente_fini = fini
		_attente_ok = ok
		cadre.visible = false
		return
	_en_attente = false
	etat = ("ok" if ok else "echec") if fini else "en_cours"   # Le nouvel état.
	texte.text = {"en_cours": "Sauvegarde…", "ok": "Partie sauvegardée", "echec": "Échec de la sauvegarde"}[etat]
	reste = DUREE_RESTE if fini else 10.0                # Après le résultat : un court moment, puis on s'efface.
	cadre.visible = true                                 # Visible...
	cadre.modulate.a = 1.0                               # ... pleinement.
	dessin.queue_redraw()                                # (le dessin change)


const DUREE_RESTE := 1.6                                 # Secondes où le résultat reste affiché.
const DUREE_EFFACEMENT := 0.5                            # Secondes pour s'effacer.


# À chaque image : le cercle tourne ; après le résultat, l'icône s'efface en douceur.
func _process(delta: float) -> void:
	if _en_attente and not _en_scene():                  # La scène est finie : on affiche le message retenu.
		_en_attente = false
		if _attente_fini:
			montrer(true, _attente_ok)
		return
	if not cadre.visible:                                # Cachée : rien à faire.
		return
	tour += delta * 10.0                                 # Le cercle tourne.
	reste -= delta                                       # Le temps passe...
	if reste < 0.0:                                      # ... fini d'attendre : on s'efface.
		cadre.modulate.a = maxf(0.0, cadre.modulate.a - delta / DUREE_EFFACEMENT)
		if cadre.modulate.a <= 0.0:                      # Complètement effacée :
			cadre.visible = false                        #   cachée.
			etat = ""
	dessin.queue_redraw()                                # (le dessin bouge)


# Le petit dessin : des points en cercle (le plus brillant tourne), une coche, ou une croix.
func _dessiner() -> void:
	var cote := dessin.size.x                            # La taille du dessin.
	var milieu := dessin.size / 2.0                      # Son centre.
	match etat:
		"en_cours":                                      # Les points qui tournent :
			for i in NB_POINTS:
				var angle := TAU * i / NB_POINTS         #   chaque point sur le cercle...
				var ou := milieu + Vector2(cos(angle), sin(angle)) * cote * 0.36
				var clarte := fposmod(i - tour, NB_POINTS) / NB_POINTS   #   ... plus ou moins brillant (il tourne).
				dessin.draw_circle(ou, maxf(1.0, cote * 0.09), Color(OR, 0.25 + 0.75 * clarte))
		"ok":                                            # La coche verte.
			var epaisseur := maxf(1.5, cote * 0.14)
			dessin.draw_polyline(PackedVector2Array([Vector2(0.15, 0.55) * cote, Vector2(0.42, 0.8) * cote, Vector2(0.88, 0.22) * cote]), VERT, epaisseur)
		"echec":                                         # La croix rouge.
			var epaisseur := maxf(1.5, cote * 0.14)
			dessin.draw_line(Vector2(0.2, 0.2) * cote, Vector2(0.8, 0.8) * cote, ROUGE, epaisseur)
			dessin.draw_line(Vector2(0.8, 0.2) * cote, Vector2(0.2, 0.8) * cote, ROUGE, epaisseur)
