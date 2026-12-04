# menu_principal.gd : le menu de lancement du jeu (le premier écran).
#   - en fond : une vue du village qui défile lentement, avec des lucioles ;
#   - le titre "Odyssey" qui flotte ;
#   - Nouvelle partie, Continuer (bientôt), Paramètres, Crédits, Quitter ;
#   - de temps en temps, le héros traverse l'écran... poursuivi par un gobelin.

extends Control  # Un écran d'interface.

const POLICE := preload("res://assets/polices/PixelifySans.ttf")
const FOND := "res://assets/graphismes/menu/fond_valcreux.png"   # La vue du village (fabriquée à partir de la carte).
const CHOIX := ["Nouvelle partie", "Continuer", "Paramètres", "Crédits", "Quitter"]
const CREDITS := """ODYSSEY

Une aventure médiévale en pixel art

— Création —
Le joueur, son équipe... et Claude

— Graphismes —
Liberated Pixel Cup (LPC) et ses nombreux artistes :
personnages, villageois, armes, monstres, décors, objets
(liste complète dans assets/CREDITS.txt)

— Police —
Pixelify Sans (SIL Open Font License)

— Moteur —
Godot Engine 4.7

Merci d'avoir joué !
(ou d'avoir lu les crédits, ce qui est encore plus rare)"""

var selection := 0               # Le choix sélectionné.
var actif := false               # Faux pendant l'animation d'arrivée et dans les sous-écrans.
var liste: VBoxContainer         # Les lignes du menu.
var fond: TextureRect            # L'image du village.
var titre: Label                 # Le grand titre.
var temps := 0.0                 # Temps écoulé (pour les animations).
var minuteur_course := 4.0       # Secondes avant la prochaine traversée du héros.


# Appelée une fois au démarrage : on fabrique le menu et on joue l'animation d'arrivée.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true                         # Le monde (l'horloge...) ne tourne pas pendant le menu.
	Hud.visible = false
	Meteo.actif = false
	size = Vector2(640, 360)

	var ciel := ColorRect.new()                      # Fond de secours (si l'image n'existe pas).
	ciel.color = Color(0.08, 0.07, 0.12)
	ciel.size = size
	add_child(ciel)
	fond = TextureRect.new()
	if ResourceLoader.exists(FOND):
		fond.texture = load(FOND)
	fond.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	fond.size = Vector2(760, 428)                    # Un peu plus grand que l'écran : il peut défiler.
	fond.modulate = Color(0.55, 0.55, 0.7)           # Assombri, un peu bleuté (comme au crépuscule).
	add_child(fond)
	var degrade := TextureRect.new()                 # Le bas de l'écran plus sombre (pour lire le menu).
	var texture_degrade := GradientTexture2D.new()
	texture_degrade.fill_from = Vector2(0, 0)
	texture_degrade.fill_to = Vector2(0, 1)
	texture_degrade.gradient = Gradient.new()
	texture_degrade.gradient.set_color(0, Color(0, 0, 0, 0.1))
	texture_degrade.gradient.set_color(1, Color(0, 0, 0, 0.85))
	degrade.texture = texture_degrade
	degrade.size = size
	degrade.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(degrade)
	add_child(_lucioles())

	titre = _etiquette(54, Color(0.98, 0.84, 0.5))   # Le titre.
	titre.text = "ODYSSEY"
	titre.size = Vector2(640, 70)
	titre.position = Vector2(0, -80)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_color_override("font_outline_color", Color(0.25, 0.1, 0.03))
	titre.add_theme_constant_override("outline_size", 12)
	titre.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	titre.add_theme_constant_override("shadow_offset_y", 4)
	add_child(titre)
	var sous_titre := _etiquette(13, Color(0.9, 0.86, 0.78))
	sous_titre.text = "— Une aventure médiévale —"
	sous_titre.size = Vector2(640, 20)
	sous_titre.position = Vector2(0, 112)
	sous_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sous_titre.add_theme_color_override("font_outline_color", Color.BLACK)
	sous_titre.add_theme_constant_override("outline_size", 4)
	sous_titre.modulate.a = 0.0
	add_child(sous_titre)

	liste = VBoxContainer.new()
	liste.position = Vector2(245, 170)
	liste.custom_minimum_size = Vector2(150, 0)
	liste.add_theme_constant_override("separation", 2)
	liste.modulate.a = 0.0
	add_child(liste)
	var version := _etiquette(9, Color(0.6, 0.58, 0.55))
	version.text = "Version 0.3 — prototype"
	version.position = Vector2(8, 344)
	add_child(version)
	var aide := _etiquette(9, Color(0.6, 0.58, 0.55))
	aide.text = "Flèches : choisir · E : valider"
	aide.position = Vector2(470, 344)
	add_child(aide)
	_dessiner()

	var noir := ColorRect.new()                      # Animation d'arrivée : on part du noir...
	noir.color = Color.BLACK
	noir.size = size
	noir.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(noir)
	var arrivee := create_tween()
	arrivee.tween_property(noir, "color:a", 0.0, 1.2)
	arrivee.tween_property(titre, "position:y", 40.0, 0.7).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)  # ... le titre tombe et rebondit...
	arrivee.tween_property(sous_titre, "modulate:a", 1.0, 0.5)
	arrivee.tween_property(liste, "modulate:a", 1.0, 0.4)   # ... puis le menu apparaît.
	arrivee.tween_callback(func(): actif = true)
	arrivee.tween_callback(noir.queue_free)


# Appelée à chaque image : le fond défile, le titre flotte, et parfois quelqu'un traverse l'écran.
func _process(delta: float) -> void:
	temps += delta
	fond.position = Vector2(-60 + sin(temps * 0.05) * 55, -34 + cos(temps * 0.07) * 30)   # Défilement très lent.
	if actif:
		titre.position.y = 40.0 + sin(temps * 1.5) * 3.0                                   # Le titre flotte.
	minuteur_course -= delta
	if minuteur_course <= 0.0:
		minuteur_course = randf_range(12.0, 20.0)
		_traversee()


# Le héros traverse le bas de l'écran en courant... poursuivi par un gobelin ou un loup !
func _traversee() -> void:
	var heros := Combattant.new()
	heros.preparer_heros()
	heros.jouer("walk", true, 14.0)
	heros.scale = Vector2(1.2, 1.2)
	heros.position = Vector2(-40, 330)
	add_child(heros)
	var poursuivant := Combattant.new()
	poursuivant.preparer_ennemi(["gobelin", "loup", "gobelin_chef"].pick_random())
	poursuivant.jouer("marche", true, 12.0)
	poursuivant.scale = Vector2(-1.2, 1.2) * (1.25 if poursuivant.type == "gobelin" and poursuivant.nom.begins_with("Chef") else 1.0)
	poursuivant.position = Vector2(-110, 330)
	add_child(poursuivant)
	var course := create_tween().set_parallel(true)
	course.tween_property(heros, "position:x", 720.0, 4.5)
	course.tween_property(poursuivant, "position:x", 650.0, 4.5)
	course.chain().tween_callback(heros.queue_free)
	course.tween_callback(poursuivant.queue_free)


# Les touches.
func _unhandled_input(evenement: InputEvent) -> void:
	if not actif:
		return
	if evenement.is_action_pressed("haut"):
		selection = (selection + CHOIX.size() - 1) % CHOIX.size()
		_dessiner()
	elif evenement.is_action_pressed("bas"):
		selection = (selection + 1) % CHOIX.size()
		_dessiner()
	elif evenement.is_action_pressed("valider"):
		_valider()
	else:
		return
	get_viewport().set_input_as_handled()


# Le joueur valide un choix.
func _valider() -> void:
	match CHOIX[selection]:
		"Nouvelle partie":
			actif = false
			var depart := create_tween()                 # Petit effet : le menu s'efface vers le bas.
			depart.tween_property(liste, "modulate:a", 0.0, 0.3)
			Voyage.nouvelle_partie()
		"Continuer":
			_secouer_ligne()                             # Pas encore de sauvegarde.
		"Paramètres":
			actif = false
			var ecran := EcranParametres.new()
			add_child(ecran)
			await ecran.ferme
			actif = true
			_dessiner()
		"Crédits":
			await _credits()
		"Quitter":
			get_tree().quit()


# Les crédits qui défilent de bas en haut. Une touche pour les arrêter.
func _credits() -> void:
	actif = false
	var voile := ColorRect.new()
	voile.color = Color(0, 0, 0, 0.85)
	voile.size = size
	add_child(voile)
	var texte := _etiquette(13, Color(0.92, 0.88, 0.8))
	texte.text = CREDITS
	texte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texte.size = Vector2(640, 0)
	texte.position = Vector2(0, 370)
	add_child(texte)
	var defilement := create_tween()
	defilement.tween_property(texte, "position:y", -420.0, 16.0)
	while defilement.is_running() and not Input.is_action_just_pressed("valider") and not Input.is_action_just_pressed("annuler"):
		await get_tree().process_frame
	defilement.kill()
	voile.queue_free()
	texte.queue_free()
	await get_tree().process_frame
	actif = true


# "Continuer" n'existe pas encore : la ligne tremble et affiche "bientôt".
func _secouer_ligne() -> void:
	var ligne: Control = liste.get_child(selection)
	var depart := ligne.position.x
	var tremble := create_tween()
	for i in 4:
		tremble.tween_property(ligne, "position:x", depart + (4 if i % 2 == 0 else -4), 0.04)
	tremble.tween_property(ligne, "position:x", depart, 0.04)
	(ligne as Label).text = "   Continuer (bientôt !)"


# Redessine les choix du menu.
func _dessiner() -> void:
	for ancienne in liste.get_children():
		liste.remove_child(ancienne)
		ancienne.queue_free()
	for i in CHOIX.size():
		var choisi := i == selection
		var couleur := Color.WHITE if choisi else Color(0.68, 0.65, 0.6)
		if CHOIX[i] == "Continuer":
			couleur = Color(0.45, 0.43, 0.42) if not choisi else Color(0.7, 0.68, 0.65)   # Grisé (pas encore de sauvegarde).
		var ligne := _etiquette(17, couleur)
		ligne.text = ("▶ " if choisi else "   ") + CHOIX[i]
		ligne.add_theme_color_override("font_outline_color", Color.BLACK)
		ligne.add_theme_constant_override("outline_size", 5)
		liste.add_child(ligne)


# Des lucioles dorées qui flottent devant le village.
func _lucioles() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.position = Vector2(320, 200)
	p.amount = 45
	p.lifetime = 5.0
	p.preprocess = 5.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(330, 170)
	p.direction = Vector2(0.3, -1)
	p.spread = 70.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 5.0
	p.initial_velocity_max = 14.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.5
	p.color = Color(1.0, 0.88, 0.45)
	var apparition := Gradient.new()
	apparition.offsets = PackedFloat32Array([0.0, 0.5, 1.0])  # Transparent au début, visible au milieu, transparent à la fin.
	apparition.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.9), Color(1, 1, 1, 0)])
	p.color_ramp = apparition
	return p


func _etiquette(taille: int, couleur: Color) -> Label:
	var e := Label.new()
	e.add_theme_font_override("font", POLICE)
	Parametres.regler_police(e, taille)
	e.add_theme_color_override("font_color", couleur)
	return e
