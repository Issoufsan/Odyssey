# inventaire.gd : l'écran du sac (touche I ou Tab).
#   - 2 cases d'armes (celle en main est marquée), 4 cases d'objets ;
#   - on se déplace avec les flèches, E pour choisir : prendre en main, utiliser, jeter ;
#   - le jeu est en pause tant que le sac est ouvert.
# Chargé automatiquement au lancement (autoload "Inventaire").

extends CanvasLayer  # Une couche fixe par-dessus le jeu.

const POLICE := preload("res://assets/polices/PixelifySans.ttf")
const TAILLE_CASE := 44        # Taille d'une case du sac, en pixels.

var ouvert := false            # Vrai quand le sac est affiché.
var selection := 0             # Case sélectionnée : 0-1 = armes, 2-5 = objets.
var en_menu := false           # Vrai quand le petit menu d'actions est ouvert.
var choix_menu := 0            # Action sélectionnée dans ce menu.
var actions: Array = []        # Les actions proposées (ex : ["Utiliser", "Jeter", "Retour"]).
var autorise := true           # Faux quand on ne doit pas ouvrir le sac (combat, dialogue, voyage).

var fond: ColorRect            # Assombrit le jeu derrière le sac.
var cadre: PanelContainer      # Le cadre du sac.
var cases: Array[Panel] = []   # Les 6 cases.
var icones: Array[TextureRect] = []   # L'icône de chaque case.
var nombres: Array[Label] = []        # Le nombre d'objets de chaque case.
var etiquette_titre: Label     # Nom de l'objet sélectionné.
var etiquette_description: Label  # Sa description.
var etiquette_infos: Label     # Pièces et vie.
var menu: VBoxContainer        # Le petit menu d'actions.


# Appelée une fois au démarrage : on fabrique l'écran (caché).
func _ready() -> void:
	layer = 15                                       # Au-dessus du HUD et des dialogues.
	process_mode = Node.PROCESS_MODE_ALWAYS          # Il fonctionne même quand le jeu est en pause.
	fond = ColorRect.new()
	fond.color = Color(0, 0, 0, 0.55)
	fond.size = Vector2(640, 360)
	add_child(fond)

	cadre = PanelContainer.new()
	cadre.add_theme_stylebox_override("panel", _style(Color(0.12, 0.09, 0.07, 0.97), Color(0.85, 0.7, 0.45), 2))
	cadre.position = Vector2(150, 50)
	cadre.custom_minimum_size = Vector2(340, 250)
	add_child(cadre)
	var colonne := VBoxContainer.new()
	colonne.add_theme_constant_override("separation", 6)
	cadre.add_child(colonne)

	var titre := _etiquette(18, Color(0.95, 0.8, 0.45))
	titre.text = "Sac"
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	colonne.add_child(titre)

	colonne.add_child(_sous_titre("Armes (2 max)"))
	var ligne_armes := HBoxContainer.new()
	ligne_armes.add_theme_constant_override("separation", 6)
	colonne.add_child(ligne_armes)
	colonne.add_child(_sous_titre("Objets (4 max)"))
	var ligne_objets := HBoxContainer.new()
	ligne_objets.add_theme_constant_override("separation", 6)
	colonne.add_child(ligne_objets)
	for i in Heros.MAX_ARMES + Heros.MAX_OBJETS:        # Les 6 cases.
		var case := Panel.new()
		case.custom_minimum_size = Vector2(TAILLE_CASE, TAILLE_CASE)
		var icone := TextureRect.new()
		icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icone.position = Vector2(6, 6)
		icone.size = Vector2(32, 32)
		case.add_child(icone)
		var nombre := _etiquette(11, Color.WHITE)
		nombre.position = Vector2(28, 26)
		case.add_child(nombre)
		(ligne_armes if i < Heros.MAX_ARMES else ligne_objets).add_child(case)
		cases.append(case)
		icones.append(icone)
		nombres.append(nombre)

	etiquette_titre = _etiquette(15, Color(0.95, 0.8, 0.45))
	colonne.add_child(etiquette_titre)
	etiquette_description = _etiquette(12, Color(0.9, 0.88, 0.84))
	etiquette_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiquette_description.custom_minimum_size = Vector2(320, 30)
	colonne.add_child(etiquette_description)
	etiquette_infos = _etiquette(12, Color(1.0, 0.86, 0.35))
	colonne.add_child(etiquette_infos)
	var aide := _etiquette(10, Color(0.6, 0.58, 0.55))
	aide.text = "Flèches : choisir · E : utiliser · I ou Échap : fermer"
	colonne.add_child(aide)

	menu = VBoxContainer.new()                          # Le petit menu d'actions (à droite du sac).
	var cadre_menu := PanelContainer.new()
	cadre_menu.add_theme_stylebox_override("panel", _style(Color(0.12, 0.09, 0.07, 0.97), Color(0.85, 0.7, 0.45), 2))
	cadre_menu.position = Vector2(496, 120)
	cadre_menu.add_child(menu)
	cadre_menu.name = "CadreMenu"
	add_child(cadre_menu)
	cadre_menu.visible = false
	visible = false
	Heros.change.connect(_rafraichir)


# Appelée quand le joueur appuie sur une touche.
func _unhandled_input(evenement: InputEvent) -> void:
	if not ouvert:
		if evenement.is_action_pressed("sac") and autorise and not Dialogue.est_ouvert and not get_tree().paused:
			get_viewport().set_input_as_handled()
			ouvrir()
		return
	get_viewport().set_input_as_handled()                  # Sac ouvert : il prend toutes les touches.
	if en_menu:
		if evenement.is_action_pressed("haut"):
			choix_menu = (choix_menu + actions.size() - 1) % actions.size()
			_afficher_menu()
		elif evenement.is_action_pressed("bas"):
			choix_menu = (choix_menu + 1) % actions.size()
			_afficher_menu()
		elif evenement.is_action_pressed("valider"):
			_faire_action(actions[choix_menu])
		elif evenement.is_action_pressed("annuler"):
			_fermer_menu()
		return
	if evenement.is_action_pressed("sac") or evenement.is_action_pressed("annuler"):
		fermer()
	elif evenement.is_action_pressed("gauche"):
		_deplacer(-1)
	elif evenement.is_action_pressed("droite"):
		_deplacer(1)
	elif evenement.is_action_pressed("haut") or evenement.is_action_pressed("bas"):
		selection = (selection + Heros.MAX_ARMES) % (Heros.MAX_ARMES + Heros.MAX_OBJETS) if selection < Heros.MAX_ARMES else min(selection - Heros.MAX_ARMES, Heros.MAX_ARMES - 1)
		_rafraichir()
	elif evenement.is_action_pressed("valider"):
		_ouvrir_menu()


# Ouvre le sac (et met le jeu en pause).
func ouvrir() -> void:
	ouvert = true
	visible = true
	selection = 0
	get_tree().paused = true
	_rafraichir()
	cadre.scale = Vector2(0.9, 0.9)                     # Petite animation d'ouverture.
	cadre.pivot_offset = cadre.size / 2.0
	create_tween().tween_property(cadre, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# Ferme le sac (et relance le jeu).
func fermer() -> void:
	_fermer_menu()
	ouvert = false
	visible = false
	get_tree().paused = false


# Se déplace d'une case vers la gauche ou la droite, dans la même rangée.
func _deplacer(sens: int) -> void:
	if selection < Heros.MAX_ARMES:
		selection = (selection + sens + Heros.MAX_ARMES) % Heros.MAX_ARMES
	else:
		selection = Heros.MAX_ARMES + (selection - Heros.MAX_ARMES + sens + Heros.MAX_OBJETS) % Heros.MAX_OBJETS
	_rafraichir()


# Redessine toutes les cases et la description.
func _rafraichir() -> void:
	if not ouvert:
		return
	for i in cases.size():
		var contenu := _contenu(i)
		var est_en_main := i < Heros.MAX_ARMES and i == Heros.arme_equipee
		var bordure := Color(1, 0.9, 0.5) if i == selection else (Color(0.5, 0.85, 0.5) if est_en_main else Color(0.4, 0.33, 0.25))
		cases[i].add_theme_stylebox_override("panel", _style(Color(0.2, 0.16, 0.12), bordure, 2 if i == selection or est_en_main else 1))
		icones[i].texture = Donnees.icone(Donnees.info(contenu["id"]).get("icone", "")) if contenu["id"] != "" else null
		nombres[i].text = str(contenu["nombre"]) if contenu["nombre"] > 1 else ""
	var choisi := _contenu(selection)
	if choisi["id"] == "":
		etiquette_titre.text = "(vide)"
		etiquette_description.text = ""
	else:
		var infos := Donnees.info(choisi["id"])
		etiquette_titre.text = infos.get("nom", "") + ("  (en main)" if selection < Heros.MAX_ARMES and selection == Heros.arme_equipee else "")
		etiquette_description.text = infos.get("description", "")
		if Donnees.armes.has(choisi["id"]):                      # Pour une arme : ses 4 attaques.
			var noms: Array = infos.get("attaques", []).map(func(a): return a["nom"])
			etiquette_description.text += "\nAttaques : " + ", ".join(noms)
	etiquette_infos.text = "%d pièces   ·   Vie : %d / %d cœurs" % [Heros.pieces, ceili(Heros.pv / 2.0), Heros.PV_MAX / 2]


# Ce qu'il y a dans une case : {"id": ..., "nombre": ...} (id vide si la case est vide).
func _contenu(index: int) -> Dictionary:
	if index < Heros.MAX_ARMES:
		return {"id": Heros.armes[index] if index < Heros.armes.size() else "", "nombre": 1}
	var i := index - Heros.MAX_ARMES
	return Heros.objets[i] if i < Heros.objets.size() else {"id": "", "nombre": 0}


# Ouvre le petit menu d'actions pour la case sélectionnée.
func _ouvrir_menu() -> void:
	var contenu := _contenu(selection)
	if contenu["id"] == "":
		return
	if selection < Heros.MAX_ARMES:
		actions = ["Prendre en main", "Jeter", "Retour"]
	else:
		var infos := Donnees.info(contenu["id"])
		actions = ["Utiliser", "Retour"] if infos.get("quete", false) else ["Utiliser", "Jeter", "Retour"]  # On ne jette pas un objet de mission.
	choix_menu = 0
	en_menu = true
	get_node("CadreMenu").visible = true
	_afficher_menu()


# Redessine le menu d'actions.
func _afficher_menu() -> void:
	for ancien in menu.get_children():
		menu.remove_child(ancien)
		ancien.queue_free()
	for i in actions.size():
		var ligne := _etiquette(13, Color.WHITE if i == choix_menu else Color(0.6, 0.58, 0.55))
		ligne.text = ("▶ " if i == choix_menu else "   ") + actions[i]
		menu.add_child(ligne)


# Ferme le menu d'actions.
func _fermer_menu() -> void:
	en_menu = false
	get_node("CadreMenu").visible = false


# Fait l'action choisie.
func _faire_action(action: String) -> void:
	var contenu := _contenu(selection)
	match action:
		"Prendre en main":
			Heros.arme_equipee = selection
			Heros.change.emit()
			Hud.notifier(Donnees.info(contenu["id"]).get("nom", "") + " en main !", Donnees.icone(Donnees.info(contenu["id"]).get("icone", "")))
		"Utiliser":
			Hud.notifier(Heros.utiliser_objet(selection - Heros.MAX_ARMES))
		"Jeter":
			if selection < Heros.MAX_ARMES:
				Heros.jeter_arme(selection)
			else:
				Heros.retirer_objet(contenu["id"], contenu["nombre"])
	_fermer_menu()
	_rafraichir()


func _sous_titre(texte: String) -> Label:
	var e := _etiquette(11, Color(0.7, 0.65, 0.55))
	e.text = texte
	return e


func _etiquette(taille: int, couleur: Color) -> Label:
	var e := Label.new()
	e.add_theme_font_override("font", POLICE)
	Parametres.regler_police(e, taille)  # Taille du texte (agrandie selon les paramètres).
	e.add_theme_color_override("font_color", couleur)
	return e


func _style(fond_couleur: Color, bordure: Color, epaisseur: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fond_couleur
	s.border_color = bordure
	s.set_border_width_all(epaisseur)
	s.set_corner_radius_all(4)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s
