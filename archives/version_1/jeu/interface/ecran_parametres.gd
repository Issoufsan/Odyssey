# ecran_parametres.gd : l'écran des paramètres (utilisé par le menu de lancement ET le menu pause).
#   - haut / bas : choisir un réglage ;
#   - gauche / droite (ou E) : changer sa valeur (appliqué et enregistré tout de suite) ;
#   - Échap : revenir.
# Utilisation : var ecran = EcranParametres.new(); add_child(ecran); await ecran.ferme

class_name EcranParametres  # Nom du script, utilisable partout sous le nom "EcranParametres".
extends Control             # Un élément d'interface.

signal ferme  # Signal envoyé quand le joueur quitte les paramètres.

const POLICE := preload("res://assets/polices/PixelifySans.ttf")
const TOUCHES := "Déplacements : flèches ou ZQSD/WASD   ·   Parler / valider : E   ·   Sac : I ou Tab   ·   Pause : Échap"

var selection := 0                 # Le réglage sélectionné.
var noms: Array = []               # La liste des réglages (dans l'ordre).
var lignes: VBoxContainer          # Les lignes affichées.
var cadre: PanelContainer          # Le cadre (recentré quand la taille des textes change).


# Appelée quand l'écran apparaît : on le fabrique.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS          # Fonctionne même quand le jeu est en pause.
	size = Vector2(640, 360)
	noms = Parametres.REGLAGES.keys()
	var fond := ColorRect.new()                       # Assombrit ce qu'il y a derrière.
	fond.color = Color(0, 0, 0, 0.7)
	fond.size = size
	add_child(fond)
	cadre = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.09, 0.07, 0.97)
	style.border_color = Color(0.85, 0.7, 0.45)
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(12)
	cadre.add_theme_stylebox_override("panel", style)
	cadre.position = Vector2(110, 40)
	cadre.custom_minimum_size = Vector2(420, 0)
	add_child(cadre)
	var colonne := VBoxContainer.new()
	colonne.add_theme_constant_override("separation", 8)
	cadre.add_child(colonne)
	var titre := _etiquette(20, Color(0.95, 0.8, 0.45))
	titre.text = "Paramètres"
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	colonne.add_child(titre)
	lignes = VBoxContainer.new()
	lignes.add_theme_constant_override("separation", 2)
	colonne.add_child(lignes)
	var touches := _etiquette(10, Color(0.6, 0.58, 0.55))   # Rappel des touches.
	touches.text = TOUCHES
	touches.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	touches.custom_minimum_size = Vector2(396, 0)
	colonne.add_child(touches)
	var aide := _etiquette(10, Color(0.6, 0.58, 0.55))
	aide.text = "◀ ▶ : changer   ·   Échap : retour"
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	colonne.add_child(aide)
	_dessiner()


# Redessine la liste des réglages.
func _dessiner() -> void:
	for ancienne in lignes.get_children():
		lignes.remove_child(ancienne)
		ancienne.queue_free()
	for i in noms.size():
		var ligne := HBoxContainer.new()
		var choisi := i == selection
		var nom := _etiquette(13, Color.WHITE if choisi else Color(0.65, 0.62, 0.58))
		nom.text = ("▶ " if choisi else "   ") + Parametres.REGLAGES[noms[i]]["titre"]
		nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ligne.add_child(nom)
		var valeur := _etiquette(13, Color(0.95, 0.8, 0.45) if choisi else Color(0.75, 0.7, 0.6))
		valeur.text = ("◀ %s ▶" if choisi else "%s") % Parametres.texte(noms[i])
		ligne.add_child(valeur)
		lignes.add_child(ligne)


# Les touches.
func _unhandled_input(evenement: InputEvent) -> void:
	if not visible:
		return
	get_viewport().set_input_as_handled()            # Cet écran prend toutes les touches.
	if evenement.is_action_pressed("haut"):
		selection = (selection + noms.size() - 1) % noms.size()
	elif evenement.is_action_pressed("bas"):
		selection = (selection + 1) % noms.size()
	elif evenement.is_action_pressed("gauche"):
		Parametres.changer(noms[selection], -1)
	elif evenement.is_action_pressed("droite") or evenement.is_action_pressed("valider"):
		Parametres.changer(noms[selection], 1)
	elif evenement.is_action_pressed("annuler") or evenement.is_action_pressed("sac"):
		ferme.emit()
		queue_free()
		return
	else:
		return
	_dessiner()


func _etiquette(taille: int, couleur: Color) -> Label:
	var e := Label.new()
	e.add_theme_font_override("font", POLICE)
	Parametres.regler_police(e, taille)
	e.add_theme_color_override("font_color", couleur)
	return e


# Appelée à chaque image : le cadre reste centré, même si les textes grandissent ou rétrécissent.
func _process(_delta: float) -> void:
	cadre.size = cadre.get_combined_minimum_size()                       # Il prend juste la place nécessaire.
	cadre.position = ((Vector2(640, 360) - cadre.size) / 2.0).max(Vector2(4, 4))  # Et se place au centre de l'écran.
