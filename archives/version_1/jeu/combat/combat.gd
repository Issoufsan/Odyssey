# combat.gd : le système de combat au tour par tour.
# Chargé automatiquement au lancement (autoload "Combat").
# Utilisation : var resultat = await Combat.lancer(["gobelin", "gobelin"], {"intro": "Des gobelins !"})
#   -> renvoie "victoire", "defaite" ou "fuite".
#
# Déroulement :
#   1. La caméra fonce sur l'ennemi, l'écran tremble, flash blanc : on passe à l'écran de combat.
#      Le décor du combat est une image floutée de l'endroit où l'on se trouvait.
#   2. Tour du héros : Attaquer (4 attaques selon l'arme en main), Sac (manger, boire), Arme (changer), Fuir.
#   3. Tour de chaque ennemi (de 1 à 5), l'un après l'autre.
#   4. Victoire (butin : pièces, viande, armes...), défaite (on se réveille au village) ou fuite.

extends Node  # Un "Node" : le combat fabrique lui-même tout ce qu'il affiche.

signal action_choisie(action: Dictionary)  # Signal envoyé quand le joueur a choisi ce qu'il fait.

const POLICE := preload("res://assets/polices/PixelifySans.ttf")
const POSITION_HEROS := Vector2(150, 238)  # Place du héros (à gauche).
const PLACES_ENNEMIS := [Vector2(470, 256), Vector2(560, 256), Vector2(515, 206), Vector2(600, 206), Vector2(425, 206)]  # Places des ennemis (2 rangées, à droite).

var en_cours := false               # Vrai pendant un combat.
var couche: CanvasLayer             # La couche où tout est dessiné.
var scene: Node2D                   # Le "plateau" : décor et combattants (c'est lui qui tremble).
var heros: Combattant               # Le héros.
var ennemis: Array[Combattant] = [] # Les ennemis (vivants ou non).
var barres: Dictionary = {}         # Ennemi -> sa barre de vie (au-dessus de lui).
var message: Label                  # Le texte en haut ("Le gobelin attaque !").
var panneau_menu: VBoxContainer     # Le menu en bas à droite.
var boite_info: Label               # La description de l'attaque survolée.
var coeurs: Array[TextureRect] = [] # Les cœurs du héros (en bas à gauche).
var etiquette_arme: Label           # L'arme en main.
var curseur: Label                  # La flèche "▼" au-dessus de l'ennemi visé.
var flash: ColorRect                # Pour les flashs blancs et les fondus au noir.

# Le menu en cours : une liste de choix, et ce qu'on fait quand on valide.
var choix_menu: Array = []          # Chaque choix : {"texte": ..., "action": {...}, "info": ..., "icone": ...}
var selection := 0                  # Le choix sélectionné.
var menu_actif := false             # Vrai quand le joueur peut choisir.
var visant := false                 # Vrai quand le joueur choisit sa cible.
var cibles: Array = []              # Les cibles possibles.
var cible_choisie := 0              # La cible sélectionnée.
var derniere_cible: Combattant      # La dernière cible frappée (la flèche recommence sur elle).
var action_en_attente: Dictionary = {}  # L'attaque choisie, en attente de sa cible.

# États du héros pendant le combat.
var garde := false                  # Dégâts reçus divisés par deux ce tour-ci.
var riposte := false                # Rend un coup quand on l'attaque.
var concentration := false          # Prochaine attaque : critique assuré.
var butin: Array = []               # Ce qu'on gagnera : [{"id": ..., "nombre": ...}]
var pieces_gagnees := 0             # Les pièces gagnées.


# ===========================================================================
# 1. LANCER LE COMBAT
# ===========================================================================

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS              # Le combat marche même quand le reste du jeu est en pause.


func lancer(liste_ennemis: Array, options: Dictionary = {}) -> String:
	en_cours = true
	process_mode = Node.PROCESS_MODE_ALWAYS              # Le combat marche même quand le reste du jeu est en pause.
	Inventaire.autorise = false
	var fond := get_viewport().get_texture().get_image() # On photographie l'écran : ce sera le décor du combat.
	var joueur = get_tree().get_first_node_in_group("joueur")
	var camera: CameraJeu = joueur.get_node("Camera2D") if joueur != null else null
	if camera != null:                                   # La caméra fonce sur l'ennemi en tremblant.
		camera.secouer(0.5)
		await camera.zoomer_sur(options.get("point", joueur.global_position), 2.6, 0.45)
	get_tree().paused = true                             # Le monde s'arrête.
	Meteo.actif = false
	_construire(fond)                                    # On fabrique l'écran de combat.
	flash.color = Color(1, 1, 1, 1)                      # Flash blanc...
	create_tween().tween_property(flash, "color:a", 0.0, 0.35)
	_entree_en_scene()                                   # Les combattants arrivent en glissant.
	for nom_ennemi in liste_ennemis.slice(0, 5):         # (5 ennemis au maximum)
		_ajouter_ennemi(nom_ennemi)
	if options.get("surprise", false):                    # Attaque surprise : les ennemis perdent leur premier tour.
		for e in ennemis:
			e.etourdi = true
	await _attendre(0.6)
	await _dire(options.get("intro", _intro_par_defaut()), 1.4)
	var resultat := await _boucle_de_combat(options.get("fuite_possible", true))
	await _fin(resultat, camera)
	return resultat


# Le texte d'introduction selon les ennemis.
func _intro_par_defaut() -> String:
	if ennemis.size() == 1:
		return "Un %s apparaît !" % ennemis[0].nom.to_lower()
	return "%d ennemis vous attaquent !" % ennemis.size()


# Fabrique tout l'écran de combat.
func _construire(image_fond: Image) -> void:
	couche = CanvasLayer.new()
	couche.layer = 20                                    # Au-dessus de tout le reste.
	add_child(couche)
	scene = Node2D.new()
	couche.add_child(scene)

	image_fond.resize(96, 54, Image.INTERPOLATE_BILINEAR)    # On floute la photo : on la rétrécit...
	image_fond.resize(640, 360, Image.INTERPOLATE_BILINEAR)  # ... puis on l'agrandit.
	var decor := TextureRect.new()
	decor.texture = ImageTexture.create_from_image(image_fond)
	decor.modulate = Color(0.5, 0.5, 0.6)               # Un peu assombri, pour que les combattants ressortent.
	decor.position = Vector2(-20, -12)                   # (un peu plus grand que l'écran, pour les tremblements)
	decor.size = Vector2(680, 384)
	decor.stretch_mode = TextureRect.STRETCH_SCALE
	scene.add_child(decor)
	for centre in [Vector2(150, 250), Vector2(510, 240)]:    # Deux "estrades" ovales (comme dans les vieux Pokémon).
		var estrade := Polygon2D.new()
		var points := PackedVector2Array()
		for i in 32:
			var angle := TAU * i / 32.0
			points.append(centre + Vector2(cos(angle) * (110 if centre.x > 300 else 80), sin(angle) * 26))
		estrade.polygon = points
		estrade.color = Color(0.1, 0.12, 0.08, 0.35)
		scene.add_child(estrade)
	var vignette := TextureRect.new()                    # Bords assombris (effet cinéma).
	var degrade := GradientTexture2D.new()
	degrade.fill = GradientTexture2D.FILL_RADIAL
	degrade.fill_from = Vector2(0.5, 0.5)
	degrade.fill_to = Vector2(1.0, 1.0)
	degrade.gradient = Gradient.new()
	degrade.gradient.set_color(0, Color(0, 0, 0, 0))
	degrade.gradient.set_color(1, Color(0, 0, 0, 0.6))
	vignette.texture = degrade
	vignette.size = Vector2(640, 360)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	couche.add_child(vignette)

	heros = Combattant.new()                             # Le héros.
	heros.preparer_heros()
	heros.position_depart = POSITION_HEROS
	heros.position = POSITION_HEROS
	scene.add_child(heros)

	var bas := PanelContainer.new()                      # Le panneau du bas.
	bas.add_theme_stylebox_override("panel", _style(Color(0.1, 0.08, 0.07, 0.94), Color(0.85, 0.7, 0.45)))
	bas.position = Vector2(8, 272)
	bas.size = Vector2(624, 82)
	couche.add_child(bas)
	var ligne := HBoxContainer.new()
	ligne.add_theme_constant_override("separation", 12)
	bas.add_child(ligne)
	var gauche := VBoxContainer.new()                    # À gauche : nom, cœurs, arme.
	gauche.custom_minimum_size = Vector2(150, 0)
	ligne.add_child(gauche)
	var nom_heros := _etiquette(15, Color(0.95, 0.8, 0.45))
	nom_heros.text = heros.nom
	gauche.add_child(nom_heros)
	var ligne_coeurs := HBoxContainer.new()
	ligne_coeurs.add_theme_constant_override("separation", 2)
	gauche.add_child(ligne_coeurs)
	coeurs.clear()
	for i in Heros.PV_MAX / 2:
		var c := TextureRect.new()
		c.pivot_offset = Vector2(7, 7)
		ligne_coeurs.add_child(c)
		coeurs.append(c)
	etiquette_arme = _etiquette(11, Color(0.8, 0.78, 0.72))
	gauche.add_child(etiquette_arme)
	boite_info = _etiquette(11, Color(0.85, 0.83, 0.78))  # Au milieu : la description de l'attaque survolée.
	boite_info.custom_minimum_size = Vector2(250, 0)
	boite_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ligne.add_child(boite_info)
	panneau_menu = VBoxContainer.new()                   # À droite : le menu.
	panneau_menu.add_theme_constant_override("separation", -5)
	ligne.add_child(panneau_menu)

	message = _etiquette(16, Color.WHITE)                # Le message en haut de l'écran.
	message.position = Vector2(0, 14)
	message.size = Vector2(640, 24)
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.02))
	message.add_theme_constant_override("outline_size", 6)
	couche.add_child(message)

	curseur = _etiquette(16, Color(1, 0.9, 0.4))         # Flèche de visée.
	curseur.text = "▼"
	curseur.visible = false
	curseur.add_theme_color_override("font_outline_color", Color.BLACK)
	curseur.add_theme_constant_override("outline_size", 4)
	couche.add_child(curseur)

	flash = ColorRect.new()                              # Pour les flashs et les fondus.
	flash.size = Vector2(640, 360)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	couche.add_child(flash)
	_rafraichir_heros()


# Ajoute un ennemi à sa place.
func _ajouter_ennemi(identifiant: String) -> void:
	var e := Combattant.new()
	e.preparer_ennemi(identifiant)
	var place: Vector2 = PLACES_ENNEMIS[ennemis.size()]
	e.position_depart = place
	e.position = place + Vector2(260, 0)                 # Il arrive depuis la droite...
	scene.add_child(e)
	ennemis.append(e)
	e.jouer("marche", true, 10.0)
	var entree := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	entree.tween_interval(ennemis.size() * 0.08)
	entree.tween_property(e, "position", place, 0.55)    # ... et glisse jusqu'à sa place.
	entree.tween_callback(e.jouer.bind("attente", true, 4.0))
	var barre := _creer_barre(e)                         # Sa barre de vie.
	barres[e] = barre
	_trier_profondeur()


# Le héros arrive depuis la gauche.
func _entree_en_scene() -> void:
	heros.position = POSITION_HEROS - Vector2(220, 0)
	heros.jouer("walk", true, 12.0)
	var entree := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	entree.tween_property(heros, "position", POSITION_HEROS, 0.5)
	entree.tween_callback(heros.jouer.bind("combat", true, 3.0))


# ===========================================================================
# 2. LA BOUCLE DU COMBAT
# ===========================================================================

func _boucle_de_combat(fuite_possible: bool) -> String:
	while true:
		garde = false                                    # La garde ne dure qu'un tour.
		riposte = false
		var action: Dictionary = await _tour_du_joueur(fuite_possible)   # Le joueur choisit...
		if action.get("type") == "fuir":
			if randi_range(1, 100) <= Donnees.reglage("chance_fuite", 65):   # Chance de fuir (reglages_jeu.csv).
				await _dire("Tu prends la fuite !", 1.0)
				return "fuite"
			await _dire("Impossible de fuir !", 1.0)
		else:
			await _executer(action)                      # ... et son action se joue.
		if _vivants().is_empty():
			return "victoire"
		for e in _vivants():                             # Puis chaque ennemi joue, l'un après l'autre.
			if e.etourdi:
				e.etourdi = false
				await _dire("%s est étourdi et ne bouge pas !" % e.nom, 1.0)
				continue
			await _tour_ennemi(e)
			if Heros.pv <= 0:
				return "defaite"
		for e in _vivants():                             # Fin du tour : les saignements.
			if e.saignement > 0:
				e.saignement -= 1
				await _blesser_ennemi(e, 1, false, "Saignement")
		if _vivants().is_empty():
			return "victoire"
	return "fuite"


# Les ennemis encore debout.
func _vivants() -> Array[Combattant]:
	var resultat: Array[Combattant] = []
	for e in ennemis:
		if not e.mort:
			resultat.append(e)
	return resultat


# ===========================================================================
# 3. LE TOUR DU JOUEUR (menus)
# ===========================================================================

func _tour_du_joueur(fuite_possible: bool) -> Dictionary:
	message.text = "Que fais-tu ?"
	_menu_principal(fuite_possible)
	var action: Dictionary = await action_choisie
	_vider_menu()
	return action


# Le menu principal : Attaquer, Sac, Arme, Fuir.
func _menu_principal(fuite_possible: bool) -> void:
	var liste: Array = [
		{"texte": "Attaquer", "sous_menu": "attaques", "info": "Choisis une des 4 attaques de ton arme."},
		{"texte": "Sac", "sous_menu": "sac", "info": "Manger ou boire quelque chose (ça prend ton tour)."},
		{"texte": "Arme", "sous_menu": "armes", "info": "Changer d'arme (ça prend ton tour)."},
	]
	if fuite_possible:
		liste.append({"texte": "Fuir", "action": {"type": "fuir"}, "info": "Tenter de prendre la fuite."})
	_ouvrir_menu(liste, fuite_possible)


# Le menu des 4 attaques de l'arme en main.
func _menu_attaques(fuite_possible: bool) -> void:
	var arme: Dictionary = Donnees.armes.get(Heros.arme(), Donnees.armes["poings"])
	var liste: Array = []
	for attaque in arme.get("attaques", []):
		var d: Array = attaque.get("degats", [0, 0])
		var details := "Dégâts %d-%d · Précision %d%%" % [d[0], d[1], attaque.get("precision", 100)] if d[1] > 0 else "Effet spécial"
		if attaque.get("cible") == "tous":
			details += " · Tous"
		if attaque.get("coups", 1) > 1:
			details += " · ×%d" % attaque["coups"]
		liste.append({"texte": attaque["nom"], "icone": attaque.get("icone", ""), "action": {"type": "attaque", "attaque": attaque}, "info": details + "\n" + attaque.get("texte", "")})
	liste.append({"texte": "Retour", "retour": true, "info": ""})
	_ouvrir_menu(liste, fuite_possible)


# Le menu du sac : les objets qui soignent.
func _menu_sac(fuite_possible: bool) -> void:
	var liste: Array = []
	for i in Heros.objets.size():
		var case: Dictionary = Heros.objets[i]
		var infos: Dictionary = Donnees.objets.get(case["id"], {})
		if infos.get("soin", 0) > 0:
			liste.append({"texte": "%s ×%d" % [infos.get("nom", ""), case["nombre"]], "icone": infos.get("icone", ""), "action": {"type": "objet", "index": i}, "info": infos.get("description", "")})
	if liste.is_empty():
		liste.append({"texte": "(rien à manger)", "retour": true, "info": "Ton sac ne contient rien qui soigne."})
	liste.append({"texte": "Retour", "retour": true, "info": ""})
	_ouvrir_menu(liste, fuite_possible)


# Le menu des armes : changer d'arme en main.
func _menu_armes(fuite_possible: bool) -> void:
	var liste: Array = []
	for i in Heros.armes.size():
		var infos: Dictionary = Donnees.armes.get(Heros.armes[i], {})
		var en_main := " (en main)" if i == Heros.arme_equipee else ""
		liste.append({"texte": infos.get("nom", "") + en_main, "icone": infos.get("icone", ""), "action": {"type": "arme", "index": i}, "info": infos.get("description", "")})
	liste.append({"texte": "Poings" + (" (en main)" if Heros.arme() == "poings" else ""), "icone": "W_Fist001", "action": {"type": "arme", "index": -1}, "info": "Se battre à mains nues."})
	liste.append({"texte": "Retour", "retour": true, "info": ""})
	_ouvrir_menu(liste, fuite_possible)


# Affiche un menu et attend le choix du joueur.
func _ouvrir_menu(liste: Array, fuite_possible: bool) -> void:
	choix_menu = liste
	for c in choix_menu:
		c["fuite"] = fuite_possible
	selection = 0
	menu_actif = true
	_dessiner_menu()


# Redessine le menu (avec la flèche sur le choix sélectionné).
func _dessiner_menu() -> void:
	_vider_menu()
	for i in choix_menu.size():
		var ligne := HBoxContainer.new()
		var c: Dictionary = choix_menu[i]
		var fleche := _etiquette(12, Color(1, 0.9, 0.4))
		fleche.text = "▶" if i == selection else " "
		fleche.custom_minimum_size = Vector2(12, 0)
		ligne.add_child(fleche)
		if c.get("icone", "") != "":                     # Une petite icône devant l'attaque ou l'objet.
			var icone := TextureRect.new()
			icone.texture = Donnees.icone(c["icone"])
			icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icone.custom_minimum_size = Vector2(14, 14)
			icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ligne.add_child(icone)
		var texte := _etiquette(12, Color.WHITE if i == selection else Color(0.62, 0.6, 0.56))
		texte.text = c["texte"]
		ligne.add_child(texte)
		panneau_menu.add_child(ligne)
	boite_info.text = choix_menu[selection].get("info", "")


func _vider_menu() -> void:
	for ancien in panneau_menu.get_children():
		panneau_menu.remove_child(ancien)
		ancien.queue_free()


# Les touches pendant le combat.
func _unhandled_input(evenement: InputEvent) -> void:
	if not en_cours:
		return
	if visant:                                           # Choix de la cible (flèches, de gauche à droite comme à l'écran) :
		if evenement.is_action_pressed("gauche") or evenement.is_action_pressed("haut"):
			cible_choisie = (cible_choisie + cibles.size() - 1) % cibles.size()
			_afficher_visee()
		elif evenement.is_action_pressed("droite") or evenement.is_action_pressed("bas"):
			cible_choisie = (cible_choisie + 1) % cibles.size()
			_afficher_visee()
		elif evenement.is_action_pressed("valider"):
			_arreter_visee()
			derniere_cible = cibles[cible_choisie]       # On s'en souvient : au prochain tour, la flèche commence sur lui.
			action_en_attente["cible"] = cibles[cible_choisie]
			action_choisie.emit(action_en_attente)
		elif evenement.is_action_pressed("annuler"):
			_arreter_visee()
			menu_actif = true
			_dessiner_menu()
		get_viewport().set_input_as_handled()
		return
	if not menu_actif:
		return
	get_viewport().set_input_as_handled()
	if evenement.is_action_pressed("haut"):
		selection = (selection + choix_menu.size() - 1) % choix_menu.size()
		_dessiner_menu()
	elif evenement.is_action_pressed("bas"):
		selection = (selection + 1) % choix_menu.size()
		_dessiner_menu()
	elif evenement.is_action_pressed("annuler"):
		menu_actif = false
		_menu_principal(choix_menu[0].get("fuite", true))
	elif evenement.is_action_pressed("valider"):
		_valider(choix_menu[selection])


# Le joueur valide un choix du menu.
func _valider(c: Dictionary) -> void:
	var fuite: bool = c.get("fuite", true)
	menu_actif = false
	if c.get("retour", false):
		_menu_principal(fuite)
	elif c.has("sous_menu"):
		match c["sous_menu"]:
			"attaques": _menu_attaques(fuite)
			"sac": _menu_sac(fuite)
			"armes": _menu_armes(fuite)
	elif c.has("action"):
		var action: Dictionary = c["action"]
		if action.get("type") == "attaque" and action["attaque"].get("cible") == "un" and _vivants().size() > 1:
			action_en_attente = action.duplicate()       # Il faut choisir une cible.
			cibles = _vivants()
			cibles.sort_custom(func(a, b): return a.position.x < b.position.x)   # De gauche à droite, comme à l'écran.
			cible_choisie = max(0, cibles.find(derniere_cible))                  # On commence sur la dernière cible frappée.
			visant = true
			_afficher_visee()
		else:
			if action.get("type") == "attaque" and action["attaque"].get("cible") == "un":
				action = action.duplicate()
				action["cible"] = _vivants()[0]
			action_choisie.emit(action)


# Montre clairement la cible visée : elle brille, les autres s'assombrissent, son nom et sa vie s'affichent.
func _afficher_visee() -> void:
	var cible: Combattant = cibles[cible_choisie]
	for e in _vivants():
		e.self_modulate = Color.WHITE if e == cible else Color(0.55, 0.55, 0.6)   # Les autres passent dans l'ombre.
	message.text = "◀  %s  —  %d / %d PV  ▶" % [cible.nom, cible.pv, cible.pv_max]
	boite_info.text = "Choisis qui attaquer avec les flèches.\nE : frapper · Échap : retour"


# Fin du choix de la cible : tout le monde reprend ses couleurs.
func _arreter_visee() -> void:
	visant = false
	curseur.visible = false
	for e in ennemis:
		e.self_modulate = Color.WHITE
		e.modulate = Color.WHITE


# Appelée à chaque image : la flèche de visée flotte au-dessus de la cible.
func _process(_delta: float) -> void:
	if not en_cours or couche == null:
		return
	if visant and not cibles.is_empty():
		var cible: Combattant = cibles[cible_choisie]
		curseur.visible = true
		cible.modulate = Color(1, 1, 1).lerp(Color(1.6, 1.5, 1.1), 0.5 + 0.5 * sin(Time.get_ticks_msec() / 110.0))  # La cible clignote doucement.
		curseur.position = cible.position + Vector2(-6, -cible.hauteur() - 42 + sin(Time.get_ticks_msec() / 120.0) * 3.0)
	for e in barres:                                     # Les barres de vie suivent leur ennemi.
		barres[e].position = e.position + Vector2(-26, -e.hauteur() - 22)   # Juste au-dessus de sa tête.


# ===========================================================================
# 4. LES ACTIONS DU HÉROS
# ===========================================================================

func _executer(action: Dictionary) -> void:
	match action.get("type"):
		"objet":
			var case: Dictionary = Heros.objets[action["index"]]
			var infos: Dictionary = Donnees.objets.get(case["id"], {})
			Heros.soigner(infos.get("soin", 0))
			Heros.retirer_objet(case["id"], 1)
			_effet_soin()
			_rafraichir_heros()
			await _dire("Tu manges : %s. Miam !" % infos.get("nom", ""), 1.2)
		"arme":
			Heros.arme_equipee = action["index"]
			Heros.change.emit()
			heros.jouer("combat", true, 3.0)
			_rafraichir_heros()
			await _dire("Tu prends en main : %s." % Donnees.armes.get(Heros.arme(), {}).get("nom", "tes poings"), 1.0)
		"attaque":
			await _attaquer(action["attaque"], action.get("cible"))


# Le héros attaque.
func _attaquer(attaque: Dictionary, cible) -> void:
	message.text = attaque["nom"] + " !"
	if attaque.get("cible") == "soi":                    # Garde, parade, concentration...
		await _attaque_sur_soi(attaque)
		return
	var visees: Array = _vivants() if attaque.get("cible") == "tous" else [cible]
	var a_distance: bool = attaque.get("projectile", false)
	var corps_a_corps := not a_distance
	if corps_a_corps:                                    # Il court vers sa cible (ou au centre pour une attaque de zone).
		var arrivee: Vector2 = (visees[0].position + Vector2(-62, 6)) if visees.size() == 1 else Vector2(370, 236)
		heros.jouer("walk", true, 16.0)
		var course := create_tween()
		course.tween_property(heros, "position", arrivee, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await course.finished
	for coup in attaque.get("coups", 1):                 # Une ou plusieurs frappes.
		heros.jouer(attaque.get("anim", "slash"), false, 16.0)
		await _attendre(0.18 if not a_distance else 0.45)    # Le moment où le coup porte.
		for e in visees:
			if e.mort:
				continue
			if a_distance:
				await _fleche(e)
			_resoudre_coup(attaque, e)
			if visees.size() > 1:
				await _attendre(0.08)
		await heros.attendre_fin()
	if corps_a_corps:                                    # Il revient à sa place (en se retournant).
		heros.scale.x = -absf(heros.scale.x)
		heros.jouer("walk", true, 16.0)
		var retour := create_tween()
		retour.tween_property(heros, "position", POSITION_HEROS, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		await retour.finished
		heros.scale.x = absf(heros.scale.x)
	heros.jouer("combat", true, 3.0)
	await _attendre(0.35)


# Calcule et applique un coup du héros sur un ennemi (raté, normal ou critique).
func _resoudre_coup(attaque: Dictionary, e: Combattant) -> void:
	if randi_range(1, 100) > attaque.get("precision", 100):    # Raté !
		_texte_flottant(e.position + Vector2(0, -70), "Raté !", Color(0.8, 0.8, 0.85), 1.0)
		var esquive := create_tween()                           # L'ennemi esquive d'un petit saut.
		esquive.tween_property(e, "position:y", e.position_depart.y - 18, 0.12).set_ease(Tween.EASE_OUT)
		esquive.tween_property(e, "position:y", e.position_depart.y, 0.15).set_ease(Tween.EASE_IN)
		return
	var d: Array = attaque.get("degats", [1, 1])
	var degats := randi_range(d[0], d[1])
	var critique: bool = concentration or randi_range(1, 100) <= attaque.get("critique", 0)
	concentration = false
	if critique:
		degats = int(degats * Donnees.reglage("multiplicateur_critique", 1.75))   # (reglages_jeu.csv)
	_blesser_ennemi(e, degats, critique)
	if randi_range(1, 100) <= attaque.get("etourdit", 0):     # Étourdi ?
		e.etourdi = true
		_texte_flottant(e.position + Vector2(0, -95), "Étourdi !", Color(1, 0.9, 0.4), 0.9)
	if attaque.get("saignement", 0) > 0:                       # Saignement ?
		e.saignement = Donnees.reglage("tours_saignement", 3)   # (reglages_jeu.csv)
		_texte_flottant(e.position + Vector2(0, -95), "Saigne !", Color(0.9, 0.2, 0.2), 0.9)


# Inflige des dégâts à un ennemi, avec tous les effets visuels.
func _blesser_ennemi(e: Combattant, degats: int, critique: bool, raison: String = "") -> void:
	e.pv = max(0, e.pv - degats)
	e.clignoter(Color(3, 3, 3) if not raison else Color(1.6, 0.4, 0.4))  # Flash blanc (rouge pour un saignement).
	e.reculer(20.0 if critique else 12.0)
	_etincelles(e.position + Vector2(0, -36), Color(1, 0.95, 0.6) if not critique else Color(1, 0.5, 0.3), 26 if critique else 14)
	_texte_flottant(e.position + Vector2(randf_range(-10, 10), -80), str(degats), Color(1, 0.35, 0.25) if critique else Color.WHITE, 1.6 if critique else 1.2)
	if critique:                                                # Un coup critique : arrêt sur image, zoom, gros tremblement.
		_texte_flottant(e.position + Vector2(0, -105), "CRITIQUE !", Color(1, 0.8, 0.2), 1.3)
		_secouer(9.0)
		_zoom_coup(e.position)
		Engine.time_scale = 0.08                                # "Hit-stop" : le temps se fige une fraction de seconde.
		await get_tree().create_timer(0.07, true, false, true).timeout
		Engine.time_scale = 1.0
	else:
		_secouer(4.0)
	_mettre_a_jour_barre(e)
	if e.pv <= 0:
		await _mort_ennemi(e)


# Garde, parade, cri de guerre, visée...
func _attaque_sur_soi(attaque: Dictionary) -> void:
	if attaque.get("garde", false):
		garde = true
		riposte = attaque.get("riposte", false)
		_aura(Color(0.4, 0.7, 1.0))
		await _dire("Tu te mets en garde !" + (" Prêt à riposter." if riposte else ""), 1.1)
	if attaque.get("concentration", false):
		concentration = true
		_aura(Color(1.0, 0.6, 0.2))
		heros.jouer("spellcast", false, 12.0)
		await _dire("Tu te concentres... Ta prochaine attaque sera critique !", 1.2)
		heros.jouer("combat", true, 3.0)


# Une flèche vole du héros jusqu'à l'ennemi.
func _fleche(e: Combattant) -> void:
	var fleche := Line2D.new()
	fleche.points = PackedVector2Array([Vector2(-10, 0), Vector2(10, 0), Vector2(6, -3), Vector2(10, 0), Vector2(6, 3)])
	fleche.width = 1.5
	fleche.default_color = Color(0.9, 0.85, 0.7)
	fleche.position = heros.position + Vector2(30, -40)
	scene.add_child(fleche)
	var vol_fleche := create_tween()
	vol_fleche.tween_property(fleche, "position", e.position + Vector2(-10, -36), 0.16)
	await vol_fleche.finished
	fleche.queue_free()


# Un ennemi est vaincu : animation de mort, pièces qui jaillissent, butin.
func _mort_ennemi(e: Combattant) -> void:
	e.mort = true
	e.jouer("mort", false, 9.0)
	barres[e].visible = false
	_etincelles(e.position + Vector2(0, -20), Color(1, 0.85, 0.3), 18)    # Des "pièces" dorées jaillissent.
	var disparition := create_tween()
	disparition.tween_interval(0.6)
	disparition.tween_property(e, "modulate:a", 0.0, 0.5)
	var p: Array = e.infos.get("pieces", [0, 0])                          # Son butin.
	pieces_gagnees += randi_range(p[0], p[1]) + e.vol
	for objet in e.infos.get("butin", []):
		if randi_range(1, 100) <= objet.get("chance", 100):
			butin.append({"id": objet.get("objet", objet.get("arme", "")), "nombre": objet.get("quantite", 1), "arme": objet.has("arme")})
	await _dire("%s est vaincu !" % e.nom, 0.9)


# ===========================================================================
# 5. LE TOUR DES ENNEMIS
# ===========================================================================

func _tour_ennemi(e: Combattant) -> void:
	var attaque := _choisir_attaque_ennemie(e)
	message.text = "%s : %s !" % [e.nom, attaque.get("nom", "")]
	if attaque.get("rien", false):                       # Ricanement : il ne fait rien.
		_texte_flottant(e.position + Vector2(0, -90), attaque.get("texte", "..."), Color(0.9, 0.95, 0.6), 1.0)
		await _attendre(1.0)
		return
	if attaque.get("renfort", false):                    # Cri de guerre / hurlement : les autres deviennent plus forts.
		if e.type == "loup":
			e.jouer("hurle", false, 6.0)
		_texte_flottant(e.position + Vector2(0, -95), attaque.get("texte", "!"), Color(1, 0.5, 0.3), 1.1)
		_secouer(3.0)
		for autre in _vivants():
			autre.bonus = 1
			autre.clignoter(Color(1.6, 0.7, 0.5), 0.5)
		await _attendre(1.1)
		e.jouer("attente", true, 4.0)
		return
	var arrivee := heros.position + Vector2(64, 0)       # Il fonce sur le héros.
	e.jouer("marche", true, 14.0)
	var aller := create_tween()
	if e.type == "loup" and attaque.get("nom") == "Bond":    # Le loup bondit (trajectoire en arc).
		aller.set_parallel(true)
		aller.tween_property(e, "position:x", arrivee.x, 0.35)
		aller.tween_property(e, "position:y", arrivee.y - 50, 0.17).set_ease(Tween.EASE_OUT)
		aller.chain().tween_property(e, "position:y", arrivee.y, 0.18).set_ease(Tween.EASE_IN)
	else:
		aller.tween_property(e, "position", arrivee, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await aller.finished
	e.jouer("attaque", false, 12.0)
	await _attendre(0.22)
	if attaque.has("vol"):                               # Vol à la tire : il prend des pièces.
		if randi_range(1, 100) <= attaque.get("precision", 80) and Heros.pieces > 0:
			var v: Array = attaque["vol"]
			var pris: int = min(Heros.pieces, randi_range(v[0], v[1]))
			Heros.ajouter_pieces(-pris)
			e.vol += pris
			_texte_flottant(heros.position + Vector2(0, -80), "-%d pièces !" % pris, Color(1, 0.85, 0.3), 1.2)
		else:
			_texte_flottant(heros.position + Vector2(0, -80), "Raté !", Color(0.8, 0.8, 0.85), 1.0)
	elif randi_range(1, 100) > attaque.get("precision", 80):  # Le héros esquive.
		_texte_flottant(heros.position + Vector2(0, -80), "Esquive !", Color(0.7, 0.9, 1.0), 1.0)
		var saut := create_tween()
		saut.tween_property(heros, "position:x", POSITION_HEROS.x - 22, 0.1)
		saut.tween_property(heros, "position:x", POSITION_HEROS.x, 0.2)
	else:                                                # Touché !
		var d: Array = attaque.get("degats", [1, 1])
		var degats: int = randi_range(d[0], d[1]) + e.bonus
		if garde:
			degats = max(0, degats / 2)
		Heros.blesser(degats)
		heros.clignoter(Color(2.5, 0.5, 0.5), 0.3)
		heros.reculer(16.0)
		_secouer(5.0 + degats * 2.0)
		_flash_rouge()
		_texte_flottant(heros.position + Vector2(0, -80), ("-%d" % degats) if degats > 0 else "Bloqué !", Color(1, 0.35, 0.3), 1.3)
		_rafraichir_heros()
		if riposte and not e.mort:                       # Riposte !
			await _attendre(0.25)
			heros.jouer(_anim_riposte(), false, 16.0)
			await _attendre(0.15)
			_texte_flottant(heros.position + Vector2(20, -100), "Riposte !", Color(0.5, 0.8, 1.0), 1.0)
			_blesser_ennemi(e, randi_range(2, 3), false)
			await heros.attendre_fin()
			heros.jouer("combat", true, 3.0)
	await e.attendre_fin()
	if not e.mort:                                       # Il retourne à sa place.
		e.scale.x = -absf(e.scale.x)
		e.jouer("marche", true, 14.0)
		var retour := create_tween()
		retour.tween_property(e, "position", e.position_depart, 0.32)
		await retour.finished
		e.scale.x = absf(e.scale.x)
		e.jouer("attente", true, 4.0)
	await _attendre(0.25)


# L'animation de riposte selon l'arme.
func _anim_riposte() -> String:
	var attaques: Array = Donnees.armes.get(Heros.arme(), Donnees.armes["poings"]).get("attaques", [])
	return attaques[0].get("anim", "slash") if not attaques.is_empty() else "slash"


# L'ennemi choisit son attaque au hasard, selon les "poids" (les attaques fréquentes ont un grand poids).
func _choisir_attaque_ennemie(e: Combattant) -> Dictionary:
	var attaques: Array = e.infos.get("attaques", [])
	var total := 0
	for a in attaques:
		total += a.get("poids", 1)
	var tirage := randi_range(1, max(1, total))
	for a in attaques:
		tirage -= a.get("poids", 1)
		if tirage <= 0:
			return a
	return attaques[0] if not attaques.is_empty() else {"nom": "Attaque", "degats": [1, 1]}


# ===========================================================================
# 6. FIN DU COMBAT
# ===========================================================================

func _fin(resultat: String, camera) -> void:
	menu_actif = false
	_vider_menu()
	boite_info.text = ""
	match resultat:
		"victoire":
			await _victoire()
		"defaite":
			heros.jouer("hurt", false, 8.0)
			await _dire("Tu t'effondres...", 1.6)
	var fondu := create_tween()                          # Fondu au noir.
	fondu.tween_property(flash, "color", Color(0, 0, 0, 1), 0.45)
	await fondu.finished
	couche.queue_free()
	couche = null
	ennemis.clear()
	barres.clear()
	butin.clear()
	derniere_cible = null
	pieces_gagnees = 0
	concentration = false
	Engine.time_scale = 1.0
	get_tree().paused = false
	Meteo.actif = true
	if camera != null:
		camera.revenir(0.01)
	if resultat == "defaite":
		var perte := Heros.reveiller_apres_defaite()
		Hud.notifier("Tu t'es réveillé... Il te manque %d pièces." % perte)
	Inventaire.autorise = true
	en_cours = false


# La victoire : bannière, butin, gains.
func _victoire() -> void:
	heros.jouer("combat", true, 3.0)
	var banniere := _etiquette(40, Color(1, 0.85, 0.3))  # "VICTOIRE !" qui s'écrase à l'écran.
	banniere.text = "VICTOIRE !"
	banniere.add_theme_color_override("font_outline_color", Color(0.3, 0.1, 0.0))
	banniere.add_theme_constant_override("outline_size", 10)
	banniere.size = Vector2(640, 60)
	banniere.position = Vector2(0, 90)
	banniere.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banniere.pivot_offset = Vector2(320, 30)
	banniere.scale = Vector2(3, 3)
	banniere.modulate.a = 0.0
	couche.add_child(banniere)
	var arrivee := create_tween().set_parallel(true)
	arrivee.tween_property(banniere, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	arrivee.tween_property(banniere, "modulate:a", 1.0, 0.15)
	await arrivee.finished
	_secouer(6.0)
	var lignes: Array = ["+%d pièces" % pieces_gagnees]   # Le butin.
	Heros.ajouter_pieces(pieces_gagnees)
	for objet in butin:
		var infos := Donnees.info(objet["id"])
		if objet.get("arme", false):
			if Heros.ajouter_arme(objet["id"]):
				lignes.append("Nouvelle arme : " + infos.get("nom", ""))
			else:
				lignes.append(infos.get("nom", "") + " (plus de place pour une 3e arme !)")
		else:
			var reste := Heros.ajouter_objet(objet["id"], objet["nombre"])
			lignes.append("+%d %s" % [objet["nombre"] - reste, infos.get("nom", "")] + (" (sac plein !)" if reste > 0 else ""))
	await _dire(" · ".join(lignes), 2.6)


# ===========================================================================
# 7. EFFETS VISUELS
# ===========================================================================

# Affiche un message en haut pendant "duree" secondes.
func _dire(texte: String, duree: float) -> void:
	message.text = texte
	message.modulate.a = 0.0
	create_tween().tween_property(message, "modulate:a", 1.0, 0.12)
	await _attendre(duree)


# Attend un certain temps (en secondes), même quand le jeu est en pause.
func _attendre(duree: float) -> void:
	await get_tree().create_timer(duree, true, false, true).timeout


# Fait trembler le plateau de combat (plus "force" est grand, plus ça tremble).
func _secouer(force: float) -> void:
	force *= Parametres.valeur("tremblements")             # Réglable dans les paramètres (0 = pas de tremblement).
	var tremble := create_tween()
	for i in 6:
		tremble.tween_property(scene, "position", Vector2(randf_range(-force, force), randf_range(-force, force)), 0.03)
		force *= 0.75
	tremble.tween_property(scene, "position", Vector2.ZERO, 0.04)


# Petit zoom rapide vers le point d'impact (coup critique).
func _zoom_coup(point: Vector2) -> void:
	var z := create_tween()
	var echelle := 1.08
	z.set_parallel(true)
	z.tween_property(scene, "scale", Vector2(echelle, echelle), 0.06)
	z.tween_property(scene, "position", -point * (echelle - 1.0), 0.06)
	z.chain().set_parallel(true)
	z.tween_property(scene, "scale", Vector2.ONE, 0.25)
	z.tween_property(scene, "position", Vector2.ZERO, 0.25)


# Des étincelles (petits carrés lumineux) qui jaillissent d'un point.
func _etincelles(point: Vector2, couleur: Color, nombre: int) -> void:
	var p := CPUParticles2D.new()
	p.position = point
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = nombre
	p.lifetime = 0.45
	p.spread = 180.0
	p.initial_velocity_min = 80.0
	p.initial_velocity_max = 190.0
	p.gravity = Vector2(0, 380)
	p.scale_amount_min = 2.0
	p.scale_amount_max = 3.5
	p.color = couleur
	scene.add_child(p)
	p.emitting = true
	get_tree().create_timer(1.0, true, false, true).timeout.connect(p.queue_free)


# Un chiffre ou un mot qui jaillit, rebondit et s'efface (dégâts, "Raté !"...).
func _texte_flottant(point: Vector2, texte: String, couleur: Color, taille: float) -> void:
	var e := _etiquette(int(16 * taille), couleur)
	e.text = texte
	e.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.02))
	e.add_theme_constant_override("outline_size", 5)
	e.position = point - Vector2(40, 0)
	e.size = Vector2(80, 30)
	e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	e.pivot_offset = Vector2(40, 15)
	e.scale = Vector2(0.3, 0.3)
	couche.add_child(e)
	var anim := create_tween()
	anim.tween_property(e, "scale", Vector2(1.2, 1.2), 0.1).set_trans(Tween.TRANS_BACK)
	anim.tween_property(e, "scale", Vector2.ONE, 0.08)
	anim.parallel().tween_property(e, "position:y", point.y - 28, 0.7).set_ease(Tween.EASE_OUT)
	anim.tween_property(e, "modulate:a", 0.0, 0.3)
	anim.tween_callback(e.queue_free)


# Un flash rouge sur tout l'écran quand le héros est blessé.
func _flash_rouge() -> void:
	flash.color = Color(0.8, 0.05, 0.05, 0.35)
	create_tween().tween_property(flash, "color:a", 0.0, 0.3)


# Des particules vertes qui montent (soin).
func _effet_soin() -> void:
	var p := CPUParticles2D.new()
	p.position = heros.position + Vector2(0, -30)
	p.amount = 20
	p.lifetime = 0.9
	p.one_shot = true
	p.explosiveness = 0.6
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(18, 20)
	p.direction = Vector2(0, -1)
	p.initial_velocity_min = 30
	p.initial_velocity_max = 60
	p.gravity = Vector2.ZERO
	p.scale_amount_min = 2
	p.scale_amount_max = 3
	p.color = Color(0.5, 1, 0.5)
	scene.add_child(p)
	p.emitting = true
	heros.clignoter(Color(0.8, 1.8, 0.8), 0.5)


# Un halo coloré qui pulse autour du héros (garde, concentration).
func _aura(couleur: Color) -> void:
	var halo := Polygon2D.new()
	var points := PackedVector2Array()
	for i in 32:
		var angle := TAU * i / 32.0
		points.append(Vector2(cos(angle) * 34, sin(angle) * 46 - 30))
	halo.polygon = points
	halo.color = Color(couleur, 0.45)
	halo.position = heros.position
	scene.add_child(halo)
	halo.scale = Vector2(0.5, 0.5)
	var anim := create_tween()
	anim.tween_property(halo, "scale", Vector2(1.15, 1.15), 0.25).set_trans(Tween.TRANS_BACK)
	anim.tween_property(halo, "modulate:a", 0.0, 0.6)
	anim.tween_callback(halo.queue_free)


# Crée la barre de vie d'un ennemi (nom + barre rouge).
func _creer_barre(e: Combattant) -> Control:
	var boite := VBoxContainer.new()
	boite.add_theme_constant_override("separation", 0)
	var nom := _etiquette(10, Color.WHITE)
	nom.text = e.nom
	nom.add_theme_color_override("font_outline_color", Color.BLACK)
	nom.add_theme_constant_override("outline_size", 3)
	boite.add_child(nom)
	var fond := ColorRect.new()
	fond.color = Color(0.1, 0.05, 0.05, 0.9)
	fond.custom_minimum_size = Vector2(52, 5)
	boite.add_child(fond)
	var plein := ColorRect.new()
	plein.color = Color(0.85, 0.2, 0.2)
	plein.size = Vector2(52, 5)
	plein.name = "Plein"
	fond.add_child(plein)
	couche.add_child(boite)
	return boite


# Met à jour la barre de vie d'un ennemi (elle se vide en douceur).
func _mettre_a_jour_barre(e: Combattant) -> void:
	var plein: ColorRect = barres[e].get_child(1).get_node("Plein")
	create_tween().tween_property(plein, "size:x", 52.0 * e.pv / float(e.pv_max), 0.25)


# Met à jour les cœurs et l'arme affichés en bas à gauche.
func _rafraichir_heros() -> void:
	for i in coeurs.size():
		var reste := Heros.pv - i * 2
		coeurs[i].texture = Hud.texture_plein if reste >= 2 else (Hud.texture_moitie if reste == 1 else Hud.texture_vide)
	etiquette_arme.text = "Arme : " + Donnees.armes.get(Heros.arme(), {}).get("nom", "Poings")


# Remet les combattants dans le bon ordre d'affichage (ceux du bas devant ceux du haut).
func _trier_profondeur() -> void:
	for e in ennemis:
		e.z_index = int(e.position_depart.y)
	heros.z_index = int(POSITION_HEROS.y)


func _etiquette(taille: int, couleur: Color) -> Label:
	var e := Label.new()
	e.add_theme_font_override("font", POLICE)
	Parametres.regler_police(e, taille)  # Taille du texte (agrandie selon les paramètres).
	e.add_theme_color_override("font_color", couleur)
	return e


func _style(fond: Color, bordure: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fond
	s.border_color = bordure
	s.set_border_width_all(2)
	s.set_corner_radius_all(4)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	return s
