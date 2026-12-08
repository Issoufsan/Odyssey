# juke_box.gd : le JUKE-BOX du village d'essai (F2) : on écoute TOUTES les musiques du jeu.
# Une fenêtre au milieu de l'écran, avec la liste des morceaux (leur nom lisible).
# Commandes : ◄ ► (ou ↑ ↓) pour changer de morceau, Entrée / E pour jouer ou arrêter, Échap / Retour pour fermer.
# Le morceau choisi continue après la fermeture, tant qu'on reste dans le village (ou jusqu'à « arrêter »).
# Le jeu est en pause derrière (le héros ne bouge pas), mais la musique, elle, continue (Sons marche toujours).

class_name JukeBox    # Utilisable partout sous le nom « JukeBox ».
extends CanvasLayer   # Une couche d'affichage, au-dessus du jeu.

const OR := Color(0.78, 0.64, 0.38)            # Le doré des bordures (comme les autres fenêtres).
const OR_CLAIR := Color(0.95, 0.8, 0.45)       # Le doré du titre et du morceau choisi.
const TEXTE := Color(0.98, 0.93, 0.8)          # Le texte normal (crème).
const TEXTE_PALE := Color(0.7, 0.66, 0.6)      # Le texte secondaire.
const VOISINS := 4                             # Combien de morceaux on montre au-dessus et au-dessous du choix.
const LARGEUR_MAX := 600.0                     # Largeur maximum de la fenêtre (reste toujours dans l'écran).

var morceaux: Array = []       # Toutes les musiques : [[nom, fichier], ...] (voir Sons.toutes_les_musiques).
var choix := 0                 # Le numéro du morceau choisi.
var _ouvert_a := 0             # L'image où il s'est ouvert (le même appui de E ne doit pas lancer un morceau).
var _pause_avant := false      # Le jeu était-il déjà en pause avant ? (on remet pareil en fermant)
var cadre: PanelContainer      # Le cadre doré (largeur fixe quel que soit le morceau).
var titre: Label               # « JUKE-BOX ».
var ligne_choix: Label         # « ◄  Cattus — Town theme  ► ».
var etat: Label                # « ▶ En lecture » / « ■ Arrêté » et le numéro du morceau.
var liste: Label               # Les morceaux autour du choix.
var aide: Label                # Les touches.


# Ouvre le juke-box par-dessus le jeu (dans "parent", en général le monde). Renvoie la fenêtre.
static func ouvrir(parent: Node) -> JukeBox:
	var j := JukeBox.new()                              # Une nouvelle fenêtre...
	parent.add_child(j)                                 # ... affichée.
	return j                                            # (renvoyée pour les tests)


func _ready() -> void:
	layer = 105                                         # Au-dessus du jeu, des dialogues et de l'interface.
	process_mode = Node.PROCESS_MODE_ALWAYS             # Elle marche pendant la pause.
	add_to_group("juke_box")                            # (Les tests et jeu.gd la retrouvent grâce à ce groupe.)
	_ouvert_a = Engine.get_process_frames()             # (L'image d'ouverture.)
	_pause_avant = get_tree().paused                    # Le jeu était-il en pause ?
	get_tree().paused = true                            # Le jeu s'arrête derrière.
	morceaux = Sons.toutes_les_musiques()               # Toutes les musiques du jeu.
	var actuel := Sons.musique_jukebox if Sons.musique_jukebox != "" else Sons.fichier_musique   # Celle qu'on entend...
	for i in morceaux.size():                           # ... est choisie d'avance.
		if morceaux[i][1] == actuel:
			choix = i
	_construire()                                       # On fabrique la fenêtre...
	_maj()                                              # ... et on y écrit le morceau choisi.
	Sons.jouer_effet("menu_valider")                    # (petit son d'ouverture)


# Fabrique la fenêtre : un cadre doré au centre, avec les textes les uns sous les autres.
func _construire() -> void:
	var centre := CenterContainer.new()                 # Une boîte qui centre son contenu...
	centre.set_anchors_preset(Control.PRESET_FULL_RECT) # ... sur tout l'écran.
	add_child(centre)                                   # (ajoutée)
	cadre = PanelContainer.new()                        # Le cadre.
	var marge := Reglages.taille_interface(10)          # La marge intérieure, à la taille du texte.
	var style := StyleBoxFlat.new()                     # Fond sombre, bord doré.
	style.bg_color = Color(0.07, 0.06, 0.1, 0.94)       # (fond)
	style.border_color = OR                             # (bord)
	style.set_border_width_all(2)                       # (épaisseur du bord)
	style.set_corner_radius_all(4)                      # (coins arrondis)
	style.set_content_margin_all(marge)                 # (marge intérieure)
	cadre.add_theme_stylebox_override("panel", style)   # (le style posé)
	centre.add_child(cadre)                             # (dans la boîte qui centre)
	var colonne := VBoxContainer.new()                  # Les textes, de haut en bas.
	colonne.add_theme_constant_override("separation", int(Reglages.taille_interface(4)))   # (un peu d'espace entre eux)
	cadre.add_child(colonne)                            # (dans le cadre)
	titre = _texte("♪ JUKE-BOX ♪", OR_CLAIR, 14)        # Le titre.
	colonne.add_child(titre)
	ligne_choix = _texte("", OR_CLAIR, 12)              # Le morceau choisi.
	colonne.add_child(ligne_choix)
	etat = _texte("", TEXTE, 10)                        # En lecture / arrêté.
	colonne.add_child(etat)
	liste = _texte("", TEXTE_PALE, 9)                   # Les morceaux autour.
	colonne.add_child(liste)
	aide = _texte("◄ ► changer      Entrée jouer / arrêter      Échap fermer", TEXTE_PALE, 9)   # Les touches.
	colonne.add_child(aide)
	var largeur_colonne := _largeur_fixe()              # Largeur constante d'après le titre le plus long.
	var largeur_cadre := minf(largeur_colonne + marge * 2.0 + 4.0, LARGEUR_MAX)   # Plafond dans l'écran.
	cadre.custom_minimum_size.x = largeur_cadre         # Le cadre ne rétrécit ni ne grandit quand on change de morceau.
	colonne.custom_minimum_size.x = largeur_cadre - marge * 2.0 - 4.0
	for lbl in [ligne_choix, etat, liste]:              # Les libellés gardent la largeur fixe...
		lbl.custom_minimum_size.x = colonne.custom_minimum_size.x
		lbl.clip_text = true                            # ... sans jamais pousser les bords...
		lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	aide.custom_minimum_size.x = colonne.custom_minimum_size.x
	aide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


# Calcule la largeur fixe nécessaire pour contenir tous les noms de morceaux sans déformer le cadre.
func _largeur_fixe() -> float:
	var police := titre.get_theme_font("font")          # La police du menu.
	var max_l := police.get_string_size(titre.text, HORIZONTAL_ALIGNMENT_LEFT, -1, Reglages.police(14)).x   # Le titre.
	max_l = maxf(max_l, police.get_string_size(aide.text, HORIZONTAL_ALIGNMENT_LEFT, -1, Reglages.police(9)).x)   # L'aide.
	for m in morceaux:                                  # Chaque morceau...
		max_l = maxf(max_l, police.get_string_size("◄   %s   ►" % m[0], HORIZONTAL_ALIGNMENT_LEFT, -1, Reglages.police(12)).x)
		max_l = maxf(max_l, police.get_string_size("» %s «" % m[0], HORIZONTAL_ALIGNMENT_LEFT, -1, Reglages.police(9)).x)
	return ceilf(max_l) + Reglages.taille_interface(12)   # Arrondi avec marge de confort.


# Un texte centré, d'une couleur et d'une taille (prévue en « petit », agrandie selon le réglage).
func _texte(contenu: String, couleur: Color, taille: int) -> Label:
	var t := Label.new()                                # Un texte...
	t.text = contenu                                    # (son contenu)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER   # (centré)
	t.add_theme_color_override("font_color", couleur)   # (sa couleur)
	t.add_theme_font_size_override("font_size", Reglages.police(taille))   # (sa taille)
	return t


# Vrai si le morceau choisi est celui que le juke-box joue en ce moment.
func joue_le_choix() -> bool:
	return not morceaux.is_empty() and Sons.musique_jukebox == morceaux[choix][1]


# Écrit le morceau choisi, son état et ses voisins.
func _maj() -> void:
	if morceaux.is_empty():                             # (Aucune musique trouvée.)
		ligne_choix.text = "(aucune musique)"
		return
	ligne_choix.text = "◄   %s   ►" % morceaux[choix][0]   # Le morceau choisi, entre les flèches.
	etat.text = "%s      %d / %d" % ["▶ En lecture" if joue_le_choix() else "■ Arrêté", choix + 1, morceaux.size()]   # Son état et son numéro.
	var lignes: Array[String] = []                      # Les voisins (au-dessus et au-dessous)...
	for d in range(-VOISINS, VOISINS + 1):
		var i := posmod(choix + d, morceaux.size())     # (on boucle au bout de la liste)
		lignes.append(("» %s «" if d == 0 else "%s") % morceaux[i][0])   # (le choix est marqué)
	liste.text = "\n".join(lignes)                      # ... un par ligne.


# Change de morceau : pas = -1 (précédent) ou +1 (suivant). On boucle.
func deplacer(pas: int) -> void:
	if morceaux.is_empty():                             # (Rien à choisir.)
		return
	choix = posmod(choix + pas, morceaux.size())        # Le voisin.
	Sons.jouer_effet("menu_deplacer")                   # (petit « tic »)
	_maj()


# Entrée : joue le morceau choisi, ou l'arrête s'il joue déjà (retour à la musique du lieu).
func jouer_ou_arreter() -> void:
	if morceaux.is_empty():                             # (Rien à jouer.)
		return
	Sons.choisir_jukebox("" if joue_le_choix() else morceaux[choix][1])   # Arrêter, ou jouer celui-ci.
	_maj()


# Ferme le juke-box : le jeu reprend (la musique choisie continue).
func fermer() -> void:
	Sons.jouer_effet("menu_retour")                     # (petit son de fermeture)
	get_tree().paused = _pause_avant                    # Le jeu reprend.
	queue_free()                                        # La fenêtre s'en va.


# Si quelqu'un d'autre a relancé le jeu (touches F1 / F2 : voyage), le juke-box se ferme tout seul.
func _process(_delta: float) -> void:
	if not get_tree().paused:                           # Le jeu n'est plus en pause :
		queue_free()                                    # la fenêtre s'en va (sans toucher à la pause).


func _unhandled_input(event: InputEvent) -> void:
	if Engine.get_process_frames() == _ouvert_a:        # (Le même appui qui l'a ouverte : ignoré.)
		return
	if event.is_action_pressed("gauche", true) or event.is_action_pressed("haut", true):       # ◄ ou ↑ : précédent.
		deplacer(-1)
	elif event.is_action_pressed("droite", true) or event.is_action_pressed("bas", true):      # ► ou ↓ : suivant.
		deplacer(1)
	elif event.is_action_pressed("interagir") or event.is_action_pressed("ui_accept"):        # Entrée / E : jouer ou arrêter.
		jouer_ou_arreter()
	elif event.is_action_pressed("annuler") or event.is_action_pressed("menu") or event.is_action_pressed("ui_cancel") or event.is_action_pressed("sac"):   # Échap, Retour, I : fermer.
		fermer()
	else:
		return                                          # Pas une de nos touches : on laisse passer (F1, F2...).
	get_viewport().set_input_as_handled()               # Touche utilisée ici.
