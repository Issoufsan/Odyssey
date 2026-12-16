# cadre_taches.gd : le PETIT CADRE DES TÂCHES en haut à gauche, sous la vie et les pièces (ou sous l'aide en bac à sable).
# Déplié : un petit cadre sombre (200 px max) avec le titre de la dernière quête commencée ou avancée (doré)
# et « ▸ » son objectif actuel. Touche H : replié en une seule ligne « ◆ objectif » sans cadre, coupée par « … ».
# Caché s'il n'y a aucune quête en cours, et pendant les combats, scènes et dialogues (comme hud.gd).

class_name CadreTaches  # Utilisable partout sous le nom « CadreTaches ».
extends CanvasLayer     # Une couche d'interface, au-dessus du jeu.

const LARGEUR_MAX := 200.0   # Largeur maximale du cadre ou de la ligne repliée (pixels du jeu).
const MARGE_BOITE := 5.0     # Marge intérieure du cadre déplié.
const ECART_DESSUS := 4.0    # Espace entre le HUD (ou l'aide) et le cadre des tâches.
const DUREE_RESTE := 3.0     # Secondes d'affichage en mode « auto » après un changement.
const DUREE_FONDU := 0.25    # Secondes pour apparaître ou disparaître en fondu.

var conteneur: Control       # Boîte placée sous la vie/pièces (porte le fondu d'opacité).
var cadre: PanelContainer    # Le petit cadre sombre déplié.
var titre: Label             # Le titre de la quête (doré).
var objectif: Label          # « ▸ » suivi de l'objectif actuel (retour à la ligne).
var ligne_pliee: HBoxContainer   # La ligne unique quand le cadre est replié.
var losange: Label           # Le losange doré « ◆ » devant l'objectif replié.
var objectif_plie: Label     # L'objectif sur une seule ligne, coupé par « … » si trop long.
var plie := false            # Vrai = replié en une ligne sans cadre (touche H).
var _quete_suivie := ""      # Identifiant de la dernière quête commencée ou avancée.
var _temps_reste := 0.0      # Secondes restantes en mode « auto ».


func _ready() -> void:
	name = "CadreTaches"                                  # Nom du nœud dans la scène.
	layer = 99                                            # Au-dessus du jeu et de l'aide (50), sous le voile (100).
	conteneur = Control.new()                             # Conteneur commun pour position et opacité.
	conteneur.mouse_filter = Control.MOUSE_FILTER_IGNORE  # Ne bloque pas la souris.
	add_child(conteneur)
	cadre = PanelContainer.new()                          # Le cadre sombre arrondi (maquette taches_A).
	cadre.add_theme_stylebox_override("panel", StyleMenu.boite(Color(StyleMenu.NOIR, 0.8), StyleMenu.BORD_OR, 1, MARGE_BOITE))
	cadre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	conteneur.add_child(cadre)
	var col := VBoxContainer.new()                        # Titre en haut, objectif dessous.
	col.add_theme_constant_override("separation", 2)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cadre.add_child(col)
	titre = StyleMenu.texte("", 8, StyleMenu.OR)          # Titre de la quête en doré.
	titre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(titre)
	objectif = StyleMenu.texte("", 7, StyleMenu.TEXTE)    # Objectif actuel avec retour à la ligne.
	objectif.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(objectif)
	ligne_pliee = HBoxContainer.new()                     # Ligne unique repliée sans cadre (maquette taches_C).
	ligne_pliee.add_theme_constant_override("separation", 4)
	ligne_pliee.mouse_filter = Control.MOUSE_FILTER_IGNORE
	conteneur.add_child(ligne_pliee)
	losange = StyleMenu.texte("◆", 8, StyleMenu.OR)       # Losange doré devant la ligne repliée.
	losange.add_theme_color_override("font_outline_color", StyleMenu.NOIR)
	ligne_pliee.add_child(losange)
	objectif_plie = StyleMenu.texte("", 8, StyleMenu.TEXTE)   # Texte de l'objectif sur une ligne, coupé par « … ».
	objectif_plie.add_theme_color_override("font_outline_color", StyleMenu.NOIR)
	objectif_plie.autowrap_mode = TextServer.AUTOWRAP_OFF
	objectif_plie.clip_text = true
	objectif_plie.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	ligne_pliee.add_child(objectif_plie)
	Quetes.annonces.objectif_change.connect(_sur_objectif_change)   # Écoute chaque début ou avancée de quête.
	Quetes.annonces.quetes_changees.connect(_rafraichir)  # Écoute les changements généraux (fin, chargement...).
	Reglages.taille_texte_changee.connect(_appliquer_tailles)   # Suit le réglage de taille du texte.
	Reglages.affichage_change.connect(_maj_mode_affichage)      # Suit le réglage auto / toujours.
	_appliquer_tailles()
	_rafraichir()
	conteneur.modulate.a = 1.0 if Reglages.affichage.get("taches", "toujours") == "toujours" else 0.0   # Opacité initiale.


# Applique les tailles de police selon Reglages.police().
func _appliquer_tailles() -> void:
	titre.add_theme_font_size_override("font_size", Reglages.police(8))
	objectif.add_theme_font_size_override("font_size", Reglages.police(7))
	losange.add_theme_font_size_override("font_size", Reglages.police(8))
	objectif_plie.add_theme_font_size_override("font_size", Reglages.police(8))
	var contour := maxi(2, Reglages.police(2))           # Contour sombre pour lire la ligne repliée sans cadre.
	losange.add_theme_constant_override("outline_size", contour)
	objectif_plie.add_theme_constant_override("outline_size", contour)
	_maj_affichage()


# Réagit quand le réglage d'affichage passe à « toujours » ou « auto ».
func _maj_mode_affichage() -> void:
	if Reglages.affichage.get("taches", "toujours") == "auto":
		_temps_reste = DUREE_RESTE                        # Laisse 3 s pour voir le changement.


# Appelé quand une quête commence, avance ou se termine.
func _sur_objectif_change(titre_quete: String, _texte: String) -> void:
	for id in Quetes.en_cours():                          # Cherche la quête en cours qui porte ce titre.
		if str(Quetes.fiche(id).get("titre", id)) == titre_quete:
			_quete_suivie = id                            # C'est la dernière quête commencée ou avancée.
			break
	_temps_reste = DUREE_RESTE                            # En mode auto : montre 3 s.
	_rafraichir()


# Met à jour la quête suivie et les textes affichés.
func _rafraichir() -> void:
	var en_cours := Quetes.en_cours()                     # Toutes les quêtes actives.
	if en_cours.is_empty():                               # Aucune quête en cours : rien à montrer.
		_quete_suivie = ""
		_maj_affichage()
		return
	if _quete_suivie == "" or not Quetes.est_en_cours(_quete_suivie):   # La quête suivie est finie ou absente :
		_quete_suivie = str(en_cours.back())              #   on prend la plus récente encore en cours.
	titre.text = str(Quetes.fiche(_quete_suivie).get("titre", _quete_suivie))   # Titre doré.
	var obj := Quetes.objectif_actuel(_quete_suivie)      # Objectif actuel.
	objectif.text = "▸ " + obj                            # « ▸ » devant l'objectif déplié.
	objectif_plie.text = obj                              # Texte de la ligne repliée.
	_maj_affichage()


# Met à jour les largeurs (200 px max) et l'état plié / déplié.
func _maj_affichage() -> void:
	var actif := _quete_suivie != ""                      # Vrai s'il y a une quête en cours.
	cadre.visible = actif and not plie                    # Cadre seulement si déplié.
	ligne_pliee.visible = actif and plie                  # Ligne seule si replié.
	if not actif:
		return
	var police_t := titre.get_theme_font("font")          # Mesure les largeurs pour ne jamais dépasser 200 px.
	var police_o := objectif.get_theme_font("font")
	var w_t := police_t.get_string_size(titre.text, HORIZONTAL_ALIGNMENT_LEFT, -1, titre.get_theme_font_size("font_size")).x
	var w_o := police_o.get_string_size(objectif.text, HORIZONTAL_ALIGNMENT_LEFT, -1, objectif.get_theme_font_size("font_size")).x
	var max_boite := LARGEUR_MAX - 2.0 * (MARGE_BOITE + 1.0)
	var larg_boite := minf(ceilf(maxf(w_t, w_o)) + 2.0, max_boite)
	titre.custom_minimum_size.x = larg_boite
	objectif.custom_minimum_size.x = larg_boite
	cadre.reset_size()
	var police_p := objectif_plie.get_theme_font("font")   # Largeur de la ligne repliée (200 px max, coupée par « … »).
	var w_losange := losange.get_theme_font("font").get_string_size("◆", HORIZONTAL_ALIGNMENT_LEFT, -1, losange.get_theme_font_size("font_size")).x
	var max_plie := LARGEUR_MAX - w_losange - 6.0
	var w_p := police_p.get_string_size(objectif_plie.text, HORIZONTAL_ALIGNMENT_LEFT, -1, objectif_plie.get_theme_font_size("font_size")).x
	objectif_plie.custom_minimum_size.x = minf(ceilf(w_p) + 2.0, max_plie)
	ligne_pliee.reset_size()


# Touche H : plie ou déplie le cadre des tâches.
func _unhandled_input(event: InputEvent) -> void:
	if not visible or get_tree().paused:                  # Caché ou jeu en pause : on ignore.
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_H:
		plie = not plie                                   # Alterne déplié <-> replié.
		_temps_reste = DUREE_RESTE                        # En mode auto : montre le résultat 3 s.
		_maj_affichage()


# À chaque image : visibilité (caché en combat, scène, dialogue ou sans quête), place et fondu.
func _process(delta: float) -> void:
	var monde := get_tree().get_first_node_in_group("monde") as Monde   # Le monde en cours.
	var en_scene := monde != null and monde.en_scene      # Combat ou scène animée ?
	var en_dialogue := monde != null and monde.dialogue != null and monde.dialogue.ouverte   # Dialogue ouvert ?
	var hud_cache := monde != null and monde.hud != null and not monde.hud.visible   # Caché sous un grand dialogue ou pause ?
	visible = _quete_suivie != "" and not en_scene and not en_dialogue and not hud_cache
	if not visible:
		return
	cadre.reset_size()                                    # Colle au texte (sa hauteur n'est juste qu'une image après le retour à la ligne).
	conteneur.position = position_voulue(monde)           # Place sous la vie/pièces (ou sous l'aide en bac à sable).
	_temps_reste = maxf(0.0, _temps_reste - delta)        # Décompte en mode auto.
	var montrer: bool = str(Reglages.affichage.get("taches", "toujours")) == "toujours" or Input.is_key_pressed(KEY_ALT) or _temps_reste > 0.0
	conteneur.modulate.a = move_toward(conteneur.modulate.a, 1.0 if montrer else 0.0, delta / DUREE_FONDU)


# Calcule la position en haut à gauche sous le HUD (et sous l'aide d'essai s'il est visible).
func position_voulue(monde: Monde) -> Vector2:
	var pos := Hud.MARGE                                  # Coin haut gauche par défaut.
	if monde == null:
		return pos
	if monde.hud != null and is_instance_valid(monde.hud):   # Sous la place de la vie et des pièces.
		var r := monde.hud.get_global_rect()
		pos = Vector2(r.position.x, r.end.y + ECART_DESSUS)
	var aide := monde.get_node_or_null("AideEssai") as AideEssai   # En bac à sable : sous le cadre d'aide.
	if aide != null and aide.visible and aide.fond != null:
		var ra := aide.fond.get_global_rect()
		pos.y = maxf(pos.y, ra.end.y + ECART_DESSUS)
	return pos
