# robot.gd : le ROBOT JOUEUR (23/12). Il lance le VRAI jeu (jeu.tscn) et joue avec de vraies touches et une vraie souris.
# Il suit une « partie » : un fichier texte, un ordre par ligne (voir outils/robot/LISEZ-MOI.md).
# Lancé par outils/jouer.bat, qui filme l'image et le son. Il n'utilise jamais les vraies sauvegardes d'Issouf (dossier à part).
extends Node

var dossier := "res://captures/robot/"                            # Où ranger les photos et le journal.
var journal: FileAccess                                           # Le journal : ordres, photos et sons, avec leur seconde.
var temps := 0.0                                                  # Les secondes de jeu depuis le lancement (= celles du film).
var souris := Vector2.ZERO                                        # Où est la souris (en pixels de la fenêtre).
var lecteurs: Array[Node] = []                                    # Tous les lecteurs de son du jeu.
var jouait := {}                                                  # Pour chaque lecteur : le son qu'il jouait à l'image d'avant.


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS                       # Le robot continue pendant les pauses du jeu.
	var args := OS.get_cmdline_user_args()                        # « -- <partie> <dossier de sortie> ».
	if args.size() < 2:                                           # Il manque quelque chose :
		push_error("robot : il faut la partie et le dossier")     # on le dit...
		get_tree().quit(1)                                        # ... et on s'arrête.
		return
	dossier = args[1].trim_suffix("/") + "/"                      # Le dossier de cette partie.
	journal = FileAccess.open(dossier + "journal.txt", FileAccess.WRITE)   # Le journal, vide.
	get_tree().node_added.connect(_nouveau_noeud)                 # On repère chaque lecteur de son qui arrive.
	for n in get_tree().root.find_children("*", "", true, false):  # Ceux qui sont déjà là (Sons, par exemple).
		_nouveau_noeud(n)
	var partie := FileAccess.get_file_as_string(args[0])          # Les ordres.
	if partie.is_empty():                                         # Fichier absent ou vide :
		push_error("robot : partie introuvable : " + args[0])     # on le dit.
		get_tree().quit(1)
		return
	Reglages.changer_plein_ecran(false)                           # Petite fenêtre : le film se fait deux fois plus vite.
	get_window().size = Vector2i(1280, 720)
	await get_tree().process_frame                                # (la fenêtre a le temps de changer)
	add_child(load("res://jeu/jeu.tscn").instantiate())           # Le vrai jeu, comme au lancement.
	get_window().size = Vector2i(1280, 720)                      # (le jeu avait remis sa propre taille)
	for ligne in partie.split("\n"):                              # Chaque ligne = un ordre.
		ligne = ligne.strip_edges()
		if ligne.is_empty() or ligne.begins_with("#"):            # Vide ou remarque : rien.
			continue
		noter("ORDRE  " + ligne)
		await _obeir(ligne)
	noter("FIN")
	get_tree().quit()                                             # La partie est finie.


# Compte les secondes et écoute les sons qui commencent.
func _process(delta: float) -> void:
	temps += delta                                                # Une image de plus.
	for l in lecteurs.duplicate():                                # Chaque lecteur de son :
		if not is_instance_valid(l):                              # parti : on l'oublie.
			lecteurs.erase(l)
			continue
		var son: Resource = l.stream if l.playing else null       # Ce qu'il joue maintenant.
		if son != jouait.get(l.get_instance_id()):                # Ça a changé :
			jouait[l.get_instance_id()] = son
			if son:                                               # un son commence.
				noter("SON    %s (%.0f dB)" % [son.resource_path.get_file() if son.resource_path else str(son), l.volume_db])
			else:                                                 # un son s'arrête.
				noter("SILENCE %s" % l.name)


# Garde les lecteurs de son.
func _nouveau_noeud(n: Node) -> void:
	if (n is AudioStreamPlayer or n is AudioStreamPlayer2D) and n not in lecteurs:
		lecteurs.append(n)


# Écrit une ligne du journal, avec la seconde du film.
func noter(texte: String) -> void:
	journal.store_line("%6.1f s  %s" % [temps, texte])
	journal.flush()                                               # (écrit tout de suite, même si le jeu plante après)


# Attend des secondes de jeu, même pendant une pause.
func attendre(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


# Fait un ordre.
func _obeir(ligne: String) -> void:
	var m := ligne.split(" ", false)                              # Les mots de l'ordre.
	var reste := ligne.substr(m[0].length()).strip_edges()        # Tout ce qui suit le premier mot.
	match m[0]:
		"attendre":                                               # attendre 2
			await attendre(float(m[1]))
		"touche":                                                 # touche Enter 3 (3 fois)
			for i in (int(m[2]) if m.size() > 2 else 1):
				_touche(m[1], true)
				await attendre(0.08)
				_touche(m[1], false)
				await attendre(0.25)
		"tenir":                                                  # tenir Right 1.5
			_touche(m[1], true)
			await attendre(float(m[2]))
			_touche(m[1], false)
			await attendre(0.1)
		"action":                                                 # action interagir (une action du projet)
			for appuye in [true, false]:
				var e := InputEventAction.new()
				e.action = m[1]
				e.pressed = appuye
				Input.parse_input_event(e)
				await attendre(0.12)
		"souris":                                                 # souris 50 30 (en % de la fenêtre)
			await _souris(m)
		"clic":                                                   # clic 50 30
			await _souris(m)
			for appuye in [true, false]:
				_bouton(MOUSE_BUTTON_LEFT, appuye)
				await attendre(0.1)
		"cliquer":                                                # cliquer Nouvelle partie (le bouton qui porte ce texte)
			var trouve := false
			for b in get_tree().root.find_children("*", "Button", true, false):
				if b.is_visible_in_tree() and reste.to_lower() in b.text.to_lower():
					var p: Vector2 = b.get_viewport().get_screen_transform() * b.get_global_rect().get_center()   # Son centre, en pixels.
					p = p / Vector2(get_window().size) * 100.0    # En % de la fenêtre.
					await _obeir("clic %f %f" % [p.x, p.y])
					trouve = true
					break
			if not trouve:                                        # Pas de bouton : on le dit.
				noter("BOUTON INTROUVABLE : " + reste)
		"molette":                                                # molette bas 3
			for i in int(m[2]):
				for appuye in [true, false]:
					_bouton(MOUSE_BUTTON_WHEEL_DOWN if m[1] == "bas" else MOUSE_BUTTON_WHEEL_UP, appuye)
				await attendre(0.1)
		"ecrire":                                                 # ecrire aller bac scenes (du texte au clavier)
			for c in reste:
				for appuye in [true, false]:
					var e := InputEventKey.new()
					e.unicode = c.unicode_at(0)
					e.keycode = OS.find_keycode_from_string("Space" if c == " " else c.to_upper())
					e.pressed = appuye
					Input.parse_input_event(e)
				await attendre(0.03)
		"dialogues":                                              # dialogues 40 : avance les textes pendant 40 s, un toutes les 3 s
			var fin := temps + float(m[1])
			while temps < fin:
				await attendre(3.0)
				var monde := get_tree().root.find_children("*", "Monde", true, false)
				if monde and monde[0].dialogue.ouverte:           # Seulement si une boîte est ouverte.
					await _obeir("action interagir")
		"photo":                                                  # photo menu_accueil
			await RenderingServer.frame_post_draw                 # (l'image est finie de dessiner)
			get_viewport().get_texture().get_image().save_png(dossier + reste + ".png")
		"fenetre":                                                # fenetre 1920 1080
			get_window().size = Vector2i(int(m[1]), int(m[2]))
			await attendre(0.5)
		_:                                                        # Ordre inconnu : on le dit.
			noter("ORDRE INCONNU : " + ligne)
			push_error("robot : ordre inconnu : " + ligne)


# Appuie sur une touche, ou la relâche (nom anglais de Godot : Enter, Escape, Up, F2, E, Tab... ; « Carre » = ²).
func _touche(nom: String, appuye: bool) -> void:
	var e := InputEventKey.new()
	if nom == "Carre":                                            # ² : la touche au-dessus de Tab.
		e.physical_keycode = KEY_QUOTELEFT
		e.unicode = 178
		e.keycode = 178 as Key
	else:
		e.keycode = OS.find_keycode_from_string(nom)
		e.physical_keycode = e.keycode
	if e.keycode == KEY_NONE:                                     # Nom faux : on le dit.
		noter("TOUCHE INCONNUE : " + nom)
	e.pressed = appuye
	Input.parse_input_event(e)


# Bouge la souris, en glissant comme une vraie main.
func _souris(m: PackedStringArray) -> void:
	var but := Vector2(float(m[1]), float(m[2])) / 100.0 * Vector2(get_window().size)
	var depart := souris
	for i in range(1, 9):                                         # 8 petits pas.
		var e := InputEventMouseMotion.new()
		e.position = depart.lerp(but, i / 8.0)
		e.global_position = e.position
		e.relative = e.position - souris
		souris = e.position
		Input.parse_input_event(e)
		await attendre(0.03)


# Un bouton de la souris, là où elle est.
func _bouton(bouton: MouseButton, appuye: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = bouton
	e.pressed = appuye
	e.position = souris
	e.global_position = souris
	Input.parse_input_event(e)
