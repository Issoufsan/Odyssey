# aide_essai.gd : le petit cadre TOUJOURS affiché dans un bac à sable (rapport du 08/12) :
# OÙ l'on est (le nom du lieu) et À QUOI servent les touches (celles du bac à sable + celles de partout).
# Chaque bac à sable écrit ses touches dans une constante AIDE_ESSAI (ex : const AIDE_ESSAI := "1 : +50 pièces").
# Le monde appelle AideEssai.montrer(monde, zone) à chaque changement de zone (voir monde.gd, _installer).
# Placé EN HAUT À GAUCHE, juste sous les cœurs et les pièces (décision du 08/12) ; touche H : le plier / le déplier.

class_name AideEssai
extends CanvasLayer

const DOSSIER_ESSAI := "res://jeu/essai/"                     # Les bacs à sable sont rangés ici.
const TOUCHES_PARTOUT := "F2 : village d'essai · F11 : météo suivante · F12 : +2 h"   # Les touches de test de partout (jeu.gd).

const TOUCHE_PLIER := KEY_H                                   # H : plier / déplier le cadre.
const ECART_SOUS_HUD := 4.0                                   # Pixels entre les pièces et le cadre.

var texte: Label                                              # Le texte du cadre.
var fond: PanelContainer                                      # Le fond en parchemin derrière le texte.
var hud: Control = null                                       # Les cœurs et les pièces (le cadre se met juste dessous).
var plie := false                                             # Vrai = plié : seulement le nom du lieu et « H : aide ».
var texte_complet := ""                                       # Le texte déplié (nom, touches du bac à sable, touches de partout).
var texte_plie := ""                                          # Le texte plié (une seule ligne).


# Affiche (ou cache) le cadre pour cette zone. Renvoie le cadre (ou null s'il n'y en a pas besoin).
static func montrer(monde: Node, zone: Node) -> AideEssai:
	var cadre := monde.get_node_or_null("AideEssai") as AideEssai   # Le cadre déjà créé, s'il existe.
	var dans_un_bac := est_bac_a_sable(zone)                  # Sommes-nous dans un bac à sable ?
	if not dans_un_bac:                                       # Pas un bac à sable (le vrai jeu) :
		if cadre:
			cadre.visible = false                             #   le cadre se cache.
		return null
	if cadre == null:                                         # Premier bac à sable : on crée le cadre.
		cadre = AideEssai.new()
		cadre.name = "AideEssai"
		monde.add_child(cadre)
	cadre.visible = true                                      # Il se montre...
	cadre.texte_complet = texte_pour(zone)                    # ... avec le nom du lieu et ses touches...
	cadre.texte_plie = "✦ " + nom_du_lieu(zone) + " · H : aide"   # ... (ou plié : le nom seul, sans émoji moderne).
	cadre.hud = monde.get("hud") as Control                   # Les cœurs du monde (s'il en a) : le cadre va dessous.
	cadre._maj_texte()
	return cadre


# Le nom du lieu de cette zone (« Bac à sable » s'il n'en a pas).
static func nom_du_lieu(zone: Node) -> String:
	return zone.nom_de_la_zone if zone.nom_de_la_zone != "" else "Bac à sable"


# Vrai si cette zone est un bac à sable (son script ou sa scène est dans jeu/essai/), et seulement pendant le développement.
static func est_bac_a_sable(zone: Node) -> bool:
	if zone == null or not OS.is_debug_build():               # (Jamais dans la version finale du jeu.)
		return false
	var script := zone.get_script() as Script                 # Le script de la zone...
	var chemin_script := script.resource_path if script else ""
	return chemin_script.begins_with(DOSSIER_ESSAI) or zone.scene_file_path.begins_with(DOSSIER_ESSAI)   # ... ou sa scène.


# Le texte du cadre : le nom du lieu, les touches du bac à sable (s'il en a), les touches de partout.
static func texte_pour(zone: Node) -> String:
	var lignes: Array[String] = []
	lignes.append("✦ " + nom_du_lieu(zone) + " · H : plier")    # Le nom du lieu (et comment plier le cadre).
	var script := zone.get_script() as Script
	if script:
		var aide: String = script.get_script_constant_map().get("AIDE_ESSAI", "")   # Les touches propres à ce bac à sable.
		if aide != "":
			lignes.append(aide)
	lignes.append(TOUCHES_PARTOUT)                            # Les touches de partout.
	return "\n".join(lignes)


func _init() -> void:
	layer = 50                                                # Au-dessus du jeu (pas assombri la nuit), sous les menus.
	process_mode = Node.PROCESS_MODE_ALWAYS                   # Continue de se cacher/montrer même quand le jeu est en pause.
	fond = PanelContainer.new()                               # Un fond sombre, un peu transparent (le style des menus).
	var style := StyleBoxFlat.new()
	style.bg_color = Color(StyleMenu.NOIR, 0.8)            # (Le fond des menus, un peu transparent.)
	style.border_color = StyleMenu.BORD         # (Le bord discret des menus.)
	style.set_border_width_all(1)
	style.set_content_margin_all(4)                           # (Un peu d'espace autour du texte.)
	style.set_corner_radius_all(4)                            # (Coins arrondis.)
	fond.add_theme_stylebox_override("panel", style)
	add_child(fond)
	texte = Label.new()                                       # Le texte, aligné à gauche (comme les cœurs au-dessus).
	texte.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	texte.add_theme_font_size_override("font_size", Reglages.police(8))    # Petit, pour ne pas cacher le jeu (l'agent l'a trouvé trop grand).
	texte.add_theme_color_override("font_color", StyleMenu.TEXTE)  # Texte clair, comme dans les menus.
	fond.add_child(texte)
	Reglages.taille_texte_changee.connect(_appliquer_taille)  # La taille suit le réglage « Taille du texte ».


# Le réglage « Taille du texte » a changé : le texte du cadre suit.
func _appliquer_taille() -> void:
	texte.add_theme_font_size_override("font_size", Reglages.police(8))


# Montre le texte plié ou déplié.
func _maj_texte() -> void:
	texte.text = texte_plie if plie else texte_complet


# H : plier / déplier le cadre (seulement quand il est affiché).
func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo and event.keycode == TOUCHE_PLIER:
		plie = not plie                                       # Plié <-> déplié (laisse passer H pour le cadre des tâches).
		_maj_texte()


# Vrai si une fenêtre modale (inventaire, boutique, donner, pause, menu) est ouverte.
static func fenetre_ouverte(arbre: SceneTree) -> bool:
	if arbre == null:                                         # Pas d'arbre de scène : aucune fenêtre ouverte.
		return false
	if arbre.paused:                                          # Le jeu est en pause (sac, boutique, donner, pause...).
		return true
	for groupe in ["fenetre_inventaire", "menu_pause", "menu_depart"]:   # Vérifie aussi les groupes de fenêtres.
		if not arbre.get_nodes_in_group(groupe).is_empty():
			return true
	return false


# Toujours en haut à gauche, juste sous les cœurs et les pièces (même si leur taille change).
func _process(_delta: float) -> void:
	fond.reset_size()                                         # (La taille suit le texte.)
	fond.position = position_voulue()
	var d = get_parent().get("dialogue")                      # La boîte de dialogue du monde (s'il en a une).
	var cache_dialogue := bool(d and d.ouverte and fond.get_global_rect().intersects(d.cadre.get_global_rect()))   # Une grande boîte passe dessous : l'aide se cache.
	fond.visible = not cache_dialogue and not fenetre_ouverte(get_tree())   # Cachée sous un grand dialogue ou une fenêtre ouverte.


# Où mettre le cadre : sous les cœurs et les pièces (ou en haut à gauche s'il n'y en a pas).
func position_voulue() -> Vector2:
	if hud and is_instance_valid(hud):                        # Les cœurs sont là :
		var r := hud.get_global_rect()                        #   leur rectangle à l'écran...
		return Vector2(r.position.x, r.end.y + ECART_SOUS_HUD)   #   ... le cadre juste dessous, aligné à gauche.
	return Vector2(6, 5)                                      # (Sinon : le coin haut-gauche.)
