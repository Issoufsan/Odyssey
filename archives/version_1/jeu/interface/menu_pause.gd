# menu_pause.gd : le menu pause (touche Échap pendant la partie).
# Reprendre, Sac, Paramètres, Menu principal, Quitter le jeu.
# Chargé automatiquement au lancement (autoload "MenuPause").

extends CanvasLayer  # Une couche fixe par-dessus le jeu.

const POLICE := preload("res://assets/polices/PixelifySans.ttf")
const CHOIX := ["Reprendre", "Sac", "Paramètres", "Menu principal", "Quitter le jeu"]

var ouvert := false        # Vrai quand le menu est affiché.
var selection := 0         # Le choix sélectionné.
var dans_sous_ecran := false  # Vrai quand les paramètres sont ouverts par-dessus.
var liste: VBoxContainer   # Les lignes du menu.
var racine: Control        # Tout le menu.


# Appelée une fois au démarrage : on fabrique le menu (caché).
func _ready() -> void:
	layer = 16
	process_mode = Node.PROCESS_MODE_ALWAYS
	racine = Control.new()
	racine.size = Vector2(640, 360)
	add_child(racine)
	var fond := ColorRect.new()
	fond.color = Color(0, 0, 0, 0.6)
	fond.size = racine.size
	racine.add_child(fond)
	var titre := _etiquette(30, Color(0.95, 0.8, 0.45))
	titre.text = "Pause"
	titre.position = Vector2(0, 70)
	titre.size = Vector2(640, 40)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_color_override("font_outline_color", Color(0.25, 0.12, 0.05))
	titre.add_theme_constant_override("outline_size", 8)
	racine.add_child(titre)
	liste = VBoxContainer.new()
	liste.position = Vector2(250, 130)
	liste.custom_minimum_size = Vector2(140, 0)
	racine.add_child(liste)
	visible = false


# Les touches.
func _unhandled_input(evenement: InputEvent) -> void:
	if dans_sous_ecran:
		return
	if not ouvert:                                        # Échap pendant la partie : on ouvre le menu.
		if evenement.is_action_pressed("annuler") and _peut_ouvrir():
			get_viewport().set_input_as_handled()
			ouvrir()
		return
	get_viewport().set_input_as_handled()
	if evenement.is_action_pressed("haut"):
		selection = (selection + CHOIX.size() - 1) % CHOIX.size()
		_dessiner()
	elif evenement.is_action_pressed("bas"):
		selection = (selection + 1) % CHOIX.size()
		_dessiner()
	elif evenement.is_action_pressed("annuler"):
		fermer()
	elif evenement.is_action_pressed("valider"):
		_valider()


# On ne met pas pause pendant un dialogue, un combat, un voyage, le sac ou au menu de lancement.
func _peut_ouvrir() -> bool:
	return not Dialogue.est_ouvert and not Combat.en_cours and not Voyage.en_cours and not Inventaire.ouvert \
		and get_tree().get_first_node_in_group("carte") != null and not get_tree().paused


func ouvrir() -> void:
	ouvert = true
	visible = true
	selection = 0
	get_tree().paused = true
	_dessiner()


func fermer() -> void:
	ouvert = false
	visible = false
	get_tree().paused = false


# Le joueur valide un choix.
func _valider() -> void:
	match CHOIX[selection]:
		"Reprendre":
			fermer()
		"Sac":
			fermer()
			Inventaire.ouvrir()
		"Paramètres":
			dans_sous_ecran = true
			racine.visible = false
			var ecran := EcranParametres.new()
			add_child(ecran)
			await ecran.ferme
			racine.visible = true
			dans_sous_ecran = false
			_dessiner()
		"Menu principal":
			fermer()
			get_tree().paused = true
			Hud.visible = false
			Meteo.actif = false
			get_tree().change_scene_to_file("res://jeu/interface/menu_principal.tscn")
		"Quitter le jeu":
			get_tree().quit()


# Redessine les choix (avec la flèche).
func _dessiner() -> void:
	for ancienne in liste.get_children():
		liste.remove_child(ancienne)
		ancienne.queue_free()
	for i in CHOIX.size():
		var ligne := _etiquette(16, Color.WHITE if i == selection else Color(0.6, 0.58, 0.55))
		ligne.text = ("▶ " if i == selection else "   ") + CHOIX[i]
		ligne.add_theme_color_override("font_outline_color", Color.BLACK)
		ligne.add_theme_constant_override("outline_size", 4)
		liste.add_child(ligne)


func _etiquette(taille: int, couleur: Color) -> Label:
	var e := Label.new()
	e.add_theme_font_override("font", POLICE)
	Parametres.regler_police(e, taille)
	e.add_theme_color_override("font_color", couleur)
	return e
