# fenetre_voyage.gd : la fenêtre « VOYAGER » du village d'essai (F2) : aller tout de suite dans N'IMPORTE QUEL bac à sable.
# Demande du 08/12 : trop de bacs à sable pour marcher à chaque fois, et les touches F ne suffisent plus.
# La liste vient de TerminalDev.BACS (la même que la commande « aller bac » du terminal) : un seul endroit à tenir à jour.
# Commandes : ↑ ↓ (ou ◄ ►) pour choisir, Entrée / E pour partir, Échap pour fermer. Le jeu est en pause derrière.

class_name FenetreVoyage   # Utilisable partout sous le nom « FenetreVoyage ».
extends CanvasLayer        # Une couche d'affichage, au-dessus du jeu.

const OR := Color(0.78, 0.64, 0.38)            # Le doré des bordures (comme le juke-box).
const OR_CLAIR := Color(0.95, 0.8, 0.45)       # Le doré du titre et du choix.
const TEXTE_PALE := Color(0.7, 0.66, 0.6)      # Le texte secondaire.
const VOISINS := 4                             # Combien de lieux on montre au-dessus et au-dessous du choix.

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


# Fabrique la fenêtre : un cadre doré au centre, avec les textes les uns sous les autres (comme le juke-box).
func _construire() -> void:
	var centre := CenterContainer.new()                 # Une boîte qui centre son contenu...
	centre.set_anchors_preset(Control.PRESET_FULL_RECT) # ... sur tout l'écran.
	add_child(centre)
	var cadre := PanelContainer.new()                   # Le cadre.
	var style := StyleBoxFlat.new()                     # Fond sombre, bord doré.
	style.bg_color = Color(0.07, 0.06, 0.1, 0.94)       # (fond)
	style.border_color = OR                             # (bord)
	style.set_border_width_all(2)                       # (épaisseur du bord)
	style.set_corner_radius_all(4)                      # (coins arrondis)
	style.set_content_margin_all(Reglages.taille_interface(10))   # (marge intérieure, à la taille du texte)
	cadre.add_theme_stylebox_override("panel", style)
	centre.add_child(cadre)
	var colonne := VBoxContainer.new()                  # Les textes, de haut en bas.
	colonne.add_theme_constant_override("separation", int(Reglages.taille_interface(4)))
	cadre.add_child(colonne)
	colonne.add_child(_texte("✈ VOYAGER ✈", OR_CLAIR, 14))   # Le titre.
	ligne_choix = _texte("", OR_CLAIR, 12)              # Le lieu choisi.
	colonne.add_child(ligne_choix)
	liste = _texte("", TEXTE_PALE, 9)                   # Les lieux autour.
	colonne.add_child(liste)
	colonne.add_child(_texte("↑ ↓ choisir      Entrée partir      Échap fermer", TEXTE_PALE, 9))   # Les touches.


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
