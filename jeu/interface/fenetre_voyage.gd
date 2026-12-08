# fenetre_voyage.gd : la fenêtre « SE RENDRE » du village d'essai (F2) : aller tout de suite dans N'IMPORTE QUEL bac à sable.
# Demande du 08/12 : trop de bacs à sable pour marcher à chaque fois, et les touches F ne suffisent plus.
# La liste vient de TerminalDev.BACS (la même que la commande « aller bac » du terminal) : un seul endroit à tenir à jour.
# Commandes : ↑ ↓ (ou ◄ ►) pour choisir, Entrée / E pour partir, Échap pour fermer. Le jeu est en pause derrière.

class_name FenetreVoyage   # Utilisable partout sous le nom « FenetreVoyage ».
extends CanvasLayer        # Une couche d'affichage, au-dessus du jeu.

const OR := Color(0.78, 0.64, 0.38)                                                # Le doré des bordures (comme le juke-box).
const OR_CLAIR := Color(0.95, 0.8, 0.45)                                           # Le doré du titre et du choix.
const TEXTE_PALE := Color(0.7, 0.66, 0.6)                                          # Le texte secondaire.
const VOISINS := 4                                                                 # Combien de lieux on montre au-dessus et au-dessous du choix.
const ICONE_CARTE := "res://assets/graphismes/lpc/objets/icones/rpg/I_Map.png"     # L'icône de carte médiévale du jeu.
const LARGEUR_MAX := 600.0                                                         # Largeur maximum de la fenêtre (ne déborde jamais de l'écran).

# Les noms lisibles des bacs à sable (clé = le nom court du terminal).
const NOMS := {
	"principal": "Bac à sable principal (arène, sac, pont)",
	"combat": "Combat et monstres",
	"dialogues": "Dialogues et affinités",
	"meteo": "Météo et saisons",
	"boutique": "Boutique et journal",
	"sauvegarde": "Sauvegarde et autels",
	"horaires": "Horaires des villageois",
	"scenes": "Scènes animées",
	"emotes": "Émotes et marqueurs",
	"pousser": "Pousser et porter",
	"interieur": "Intérieur d'essai",
	"donjon": "Crypte (donjon)",
	"faim": "Faim (héros et Sept)",
	"compagnons": "Compagnons (Lysa)",
}

var lieux: Array = []          # Les lieux : [[nom lisible, clé du terminal], ...], triés par nom.
var choix := 0                 # Le numéro du lieu choisi.
var _ouvert_a := 0             # L'image où elle s'est ouverte (le même appui de E ne doit pas faire partir).
var _pause_avant := false      # Le jeu était-il déjà en pause avant ? (on remet pareil en fermant)
var cadre: PanelContainer        # Le cadre doré (largeur fixe quelle que soit la destination).
var ligne_choix: Label         # « ◄  Combat et monstres  ► ».
var liste: Label               # Les lieux autour du choix.


# Ouvre la fenêtre par-dessus le jeu (dans "parent", en général le monde). Renvoie la fenêtre.
static func ouvrir(parent: Node) -> FenetreVoyage:
	var f := FenetreVoyage.new()                        # Une nouvelle fenêtre...
	parent.add_child(f)                                 # ... affichée.
	return f                                            # (renvoyée pour les tests)


func _ready() -> void:
	layer = 105                                         # Au-dessus du jeu, des dialogues et de l'interface.
	process_mode = Node.PROCESS_MODE_ALWAYS             # Elle marche pendant la pause.
	add_to_group("fenetre_voyage")                      # (Les tests la retrouvent grâce à ce groupe.)
	_ouvert_a = Engine.get_process_frames()             # (L'image d'ouverture.)
	_pause_avant = get_tree().paused                    # Le jeu était-il en pause ?
	get_tree().paused = true                            # Le jeu s'arrête derrière.
	for cle in TerminalDev.BACS:                        # Chaque bac à sable connu du terminal...
		lieux.append([NOMS.get(cle, cle), cle])         # ... avec son nom lisible (ou sa clé, s'il est nouveau).
	lieux.sort_custom(func(a, b): return a[0] < b[0])   # Par ordre alphabétique.
	_construire()                                       # On fabrique la fenêtre...
	_maj()                                              # ... et on y écrit le choix.
	Sons.jouer_effet("menu_valider")                    # (petit son d'ouverture)


# Fabrique la fenêtre : un cadre doré au centre, à largeur fixe, avec l'icône de carte et le titre « SE RENDRE ».
func _construire() -> void:
	var centre := CenterContainer.new()                             # Une boîte qui centre son contenu...
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)             # ... sur tout l'écran.
	add_child(centre)                                               # (ajoutée à la couche)
	cadre = PanelContainer.new()                                    # Le cadre.
	var marge := Reglages.taille_interface(10)                      # La marge intérieure, selon la taille d'interface.
	var style := StyleBoxFlat.new()                                 # Fond sombre, bord doré.
	style.bg_color = Color(0.07, 0.06, 0.1, 0.94)                   # (fond)
	style.border_color = OR                                         # (bord)
	style.set_border_width_all(2)                                   # (épaisseur du bord)
	style.set_corner_radius_all(4)                                  # (coins arrondis)
	style.set_content_margin_all(marge)                             # (marge intérieure)
	cadre.add_theme_stylebox_override("panel", style)               # (style appliqué)
	centre.add_child(cadre)                                         # (dans la boîte qui centre)
	var colonne := VBoxContainer.new()                              # Les textes, de haut en bas.
	colonne.add_theme_constant_override("separation", int(Reglages.taille_interface(4)))   # (espace vertical)
	cadre.add_child(colonne)                                        # (dans le cadre)
	var entete := HBoxContainer.new()                               # Ligne du titre : icône + texte + icône.
	entete.alignment = BoxContainer.ALIGNMENT_CENTER                # (centré)
	entete.add_theme_constant_override("separation", int(Reglages.taille_interface(6)))    # (écart entre icône et titre)
	colonne.add_child(entete)                                       # (en haut de la colonne)
	entete.add_child(_icone_carte())                                # Icône carte à gauche.
	var titre := _texte("SE RENDRE", OR_CLAIR, 14)                  # Le titre sans émoji moderne.
	entete.add_child(titre)                                         # (au milieu)
	entete.add_child(_icone_carte())                                # Icône carte à droite.
	ligne_choix = _texte("", OR_CLAIR, 12)                          # Le lieu choisi.
	colonne.add_child(ligne_choix)                                  # (ajouté)
	liste = _texte("", TEXTE_PALE, 9)                               # Les lieux autour.
	colonne.add_child(liste)                                        # (ajouté)
	var bas := _texte("↑ ↓ choisir      Entrée partir      Échap fermer", TEXTE_PALE, 9)   # Les touches.
	colonne.add_child(bas)                                          # (ajouté)
	var largeur_colonne := _largeur_fixe(titre, bas)                # Largeur constante calculée sur le texte le plus long.
	var largeur_cadre := minf(largeur_colonne + marge * 2.0 + 4.0, LARGEUR_MAX)            # Largeur totale du cadre.
	cadre.custom_minimum_size.x = largeur_cadre                     # Empêche le cadre de grandir ou rétrécir.
	colonne.custom_minimum_size.x = largeur_cadre - marge * 2.0 - 4.0                      # Largeur interne disponible.
	for lbl in [ligne_choix, liste]:                                # Les libellés qui changent gardent cette largeur...
		lbl.custom_minimum_size.x = colonne.custom_minimum_size.x   # ... fixée...
		lbl.clip_text = true                                        # ... sans jamais élargir le cadre...
		lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS   # ... et coupent proprement si besoin.
	bas.custom_minimum_size.x = colonne.custom_minimum_size.x       # Le bandeau des touches reste dans la largeur fixe...
	bas.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART              # ... en revenant à la ligne si la police est grande.


# Petite icône de carte (pixel art du jeu) pour l'en-tête.
func _icone_carte() -> TextureRect:
	var tex := TextureRect.new()                                    # Une image d'interface...
	tex.texture = load(ICONE_CARTE)                                 # ... la carte du jeu...
	var cote := Reglages.taille_interface(16)                       # ... adaptée à l'échelle du texte...
	tex.custom_minimum_size = Vector2(cote, cote)                   # ... carrée...
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE                # ... redimensionnée proprement...
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED     # ... centrée sans déformation...
	tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST          # ... en pixels nets.
	return tex                                                      # Renvoyée.


# Calcule la plus grande largeur parmi tous les choix possibles, pour garder une fenêtre de taille fixe.
func _largeur_fixe(titre: Label, bas: Label) -> float:
	var police := titre.get_theme_font("font")                      # La police utilisée par les étiquettes.
	var max_l := police.get_string_size(titre.text, HORIZONTAL_ALIGNMENT_LEFT, -1, Reglages.police(14)).x + Reglages.taille_interface(48)   # Titre + 2 icônes.
	max_l = maxf(max_l, police.get_string_size(bas.text, HORIZONTAL_ALIGNMENT_LEFT, -1, Reglages.police(9)).x)   # Ligne d'aide.
	for lieu in lieux:                                              # Pour chaque destination possible :
		var l_choix := police.get_string_size("◄   %s   ►" % lieu[0], HORIZONTAL_ALIGNMENT_LEFT, -1, Reglages.police(12)).x   # Largeur sélectionnée...
		var l_liste := police.get_string_size("» %s «" % lieu[0], HORIZONTAL_ALIGNMENT_LEFT, -1, Reglages.police(9)).x       # ... et dans la liste.
		max_l = maxf(max_l, maxf(l_choix, l_liste))                 # Garde le maximum.
	return ceilf(max_l) + Reglages.taille_interface(12)             # Arrondi avec petite marge de confort.


# Un texte centré, d'une couleur et d'une taille (prévue en « petit », agrandie selon le réglage).
func _texte(contenu: String, couleur: Color, taille: int) -> Label:
	var t := Label.new()
	t.text = contenu
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_color_override("font_color", couleur)
	t.add_theme_font_size_override("font_size", Reglages.police(taille))
	return t


# Écrit le lieu choisi et ses voisins.
func _maj() -> void:
	ligne_choix.text = "◄   %s   ►" % lieux[choix][0]   # Le lieu choisi, entre les flèches.
	var lignes: Array[String] = []                      # Les voisins (au-dessus et au-dessous)...
	for d in range(-VOISINS, VOISINS + 1):
		var i := posmod(choix + d, lieux.size())        # (on boucle au bout de la liste)
		lignes.append(("» %s «" if d == 0 else "%s") % lieux[i][0])   # (le choix est marqué)
	liste.text = "\n".join(lignes)


# Change de lieu : pas = -1 (précédent) ou +1 (suivant). On boucle.
func deplacer(pas: int) -> void:
	choix = posmod(choix + pas, lieux.size())
	Sons.jouer_effet("menu_deplacer")                   # (petit « tic »)
	_maj()


# Entrée : on part vers le lieu choisi (comme « aller bac <nom> » dans le terminal).
func partir() -> void:
	var info: Array = TerminalDev.BACS[lieux[choix][1]] # [carte, case d'arrivée, regard].
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	get_tree().paused = false                           # Le jeu reprend...
	queue_free()                                        # ... la fenêtre s'en va...
	if monde:
		monde.voyager(info[0], info[1], info[2], false, lieux[choix][0])   # ... et on y va.


# Échap : la fenêtre se ferme, rien ne change.
func fermer() -> void:
	Sons.jouer_effet("menu_retour")
	get_tree().paused = _pause_avant
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if Engine.get_process_frames() == _ouvert_a:        # (Le même appui qui l'a ouverte : ignoré.)
		return
	if event.is_action_pressed("haut", true) or event.is_action_pressed("gauche", true):       # ↑ ou ◄ : précédent.
		deplacer(-1)
	elif event.is_action_pressed("bas", true) or event.is_action_pressed("droite", true):      # ↓ ou ► : suivant.
		deplacer(1)
	elif event.is_action_pressed("interagir") or event.is_action_pressed("ui_accept"):        # Entrée / E : partir.
		partir()
	elif event.is_action_pressed("annuler") or event.is_action_pressed("menu") or event.is_action_pressed("ui_cancel"):   # Échap : fermer.
		fermer()
	else:
		return                                          # Pas une de nos touches : on laisse passer (F1, F2...).
	get_viewport().set_input_as_handled()               # Touche utilisée ici.
