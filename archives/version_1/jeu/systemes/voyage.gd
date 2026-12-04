# voyage.gd : passer d'une carte à une autre (village -> forêt -> autre village...), avec un écran de chargement amusant.
# Chargé automatiquement au lancement (autoload "Voyage").
# Utilisation : Voyage.aller_a("valcreux", "entree_est")  -> charge Valcreux et place le héros au lieu "entree_est".
#
# L'écran de chargement montre :
#   - le nom du lieu et une petite description ;
#   - une astuce ou une blague au hasard ;
#   - une barre de chargement sur laquelle le héros court... poursuivi par un gobelin (ou un loup !) ;
#   - des petits textes rigolos qui changent ("On réveille le forgeron...").

extends CanvasLayer  # Une couche fixe par-dessus tout le jeu.

signal arrive  # Signal envoyé quand le héros est arrivé sur la nouvelle carte.

const POLICE := preload("res://assets/polices/PixelifySans.ttf")
var DUREE_MINIMUM: float = Donnees.reglage("duree_chargement", 2.6)   # Durée minimum du chargement (reglages_jeu.csv).
var LIEUX: Dictionary = Donnees.lieux                                  # Les lieux du monde (lieux.csv).
var ASTUCES: Array = Donnees.phrases("astuce")                         # Les astuces et blagues (textes.csv, type "astuce").
var MOTS: Array = Donnees.phrases("chargement")                        # Les petits textes qui défilent (textes.csv, type "chargement").

var en_cours := false            # Vrai pendant un voyage.
var point_arrivee := ""          # Le lieu où le héros doit apparaître sur la nouvelle carte.
var lieu_actuel := ""            # L'identifiant du lieu où l'on se trouve.

var voile: ColorRect             # Le rideau noir (fondus).
var ecran: Control               # L'écran de chargement (créé à chaque voyage, puis détruit).
var barre: ColorRect             # La partie remplie de la barre de chargement.
var coureur: Node2D              # Le héros qui court sur la barre.
var poursuivant: Node2D          # Celui qui le poursuit (gobelin ou loup).
var etiquette_mot: Label         # Le petit texte qui change.
var avancement := 0.0            # Avancement affiché (de 0 à 1).


# Appelée une fois au démarrage.
func _ready() -> void:
	layer = 50                                     # Au-dessus de tout.
	process_mode = Node.PROCESS_MODE_ALWAYS        # Fonctionne même quand le jeu est en pause.
	voile = ColorRect.new()
	voile.color = Color(0, 0, 0, 0)
	voile.size = Vector2(640, 360)
	voile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(voile)


# Remet le monde à zéro pour une nouvelle partie, puis part à Valcreux.
func nouvelle_partie() -> void:
	Heros.nouvelle_partie()                       # Vie, pièces, armes et objets de départ (reglages_jeu.csv).
	Memoire.relations.clear()
	Memoire.faits.clear()
	Horloge.jour = 1
	Horloge.minutes_ecoulees = Horloge.HEURE_DE_DEPART  # Heure de départ (reglages_jeu.csv).
	Meteo.changer("soleil")
	aller_a("valcreux")


# Voyage vers un lieu. "arrivee" : le nom du Lieu où le héros apparaît ("" = sa place habituelle).
func aller_a(identifiant: String, arrivee: String = "") -> void:
	if en_cours:
		return
	var infos: Dictionary = LIEUX.get(identifiant, {})
	if infos.is_empty() or not ResourceLoader.exists(infos["scene"]):   # Cette carte n'existe pas encore.
		Hud.notifier("Ce chemin n'est pas encore praticable...")
		return
	en_cours = true
	point_arrivee = arrivee
	Inventaire.autorise = false
	get_tree().paused = true                                    # Le monde s'arrête.
	await _fondu(1.0, 0.45)                                     # Fondu au noir.
	Hud.visible = false
	Meteo.actif = false
	_construire_ecran(infos)                                    # L'écran de chargement apparaît...
	ResourceLoader.load_threaded_request(infos["scene"])        # ... et la carte se charge en arrière-plan.
	await _fondu(0.0, 0.3)
	var debut := Time.get_ticks_msec()
	var progression := []
	while true:                                                 # On attend que tout soit chargé.
		var etat := ResourceLoader.load_threaded_get_status(infos["scene"], progression)
		var vrai_avancement: float = 1.0 if etat == ResourceLoader.THREAD_LOAD_LOADED else progression[0]
		var temps_ecoule := (Time.get_ticks_msec() - debut) / 1000.0
		var cible: float = min(vrai_avancement, temps_ecoule / DUREE_MINIMUM)   # La barre avance au moins pendant 2,6 s.
		_animer(cible)
		if etat == ResourceLoader.THREAD_LOAD_FAILED or etat == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			push_error("Impossible de charger " + infos["scene"])
			break
		if etat == ResourceLoader.THREAD_LOAD_LOADED and temps_ecoule >= DUREE_MINIMUM:
			break
		await get_tree().process_frame
	_animer(1.0)
	await get_tree().create_timer(0.25, true).timeout
	var scene: PackedScene = ResourceLoader.load_threaded_get(infos["scene"])
	await _fondu(1.0, 0.3)                                      # Fondu au noir...
	ecran.queue_free()
	ecran = null
	get_tree().change_scene_to_packed(scene)                    # ... on change de carte...
	await get_tree().process_frame
	await get_tree().process_frame
	lieu_actuel = identifiant
	var carte = get_tree().get_first_node_in_group("carte")
	Meteo.actif = carte == null or carte.meteo_visible          # (pas de pluie dans les maisons)
	Hud.visible = true
	get_tree().paused = false                                   # ... le monde repart...
	await _fondu(0.0, 0.6)                                      # ... et on voit la nouvelle carte.
	_banniere(infos["titre"], infos["sous_titre"])              # Le nom du lieu s'affiche, façon film.
	point_arrivee = ""
	Inventaire.autorise = true
	en_cours = false
	arrive.emit()


# Fondu du rideau noir vers une opacité donnée. À attendre avec "await".
func _fondu(opacite: float, duree: float) -> void:
	var anim := create_tween()
	anim.tween_property(voile, "color:a", opacite, duree)
	await anim.finished


# Fabrique l'écran de chargement.
func _construire_ecran(infos: Dictionary) -> void:
	ecran = Control.new()
	ecran.size = Vector2(640, 360)
	ecran.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ecran)
	move_child(ecran, 0)                                        # Sous le rideau noir.
	var fond := ColorRect.new()                                 # Fond : un dégradé de nuit.
	fond.size = Vector2(640, 360)
	fond.color = Color(0.06, 0.05, 0.09)
	ecran.add_child(fond)
	var etoiles := CPUParticles2D.new()                         # Des petites lucioles qui flottent.
	etoiles.position = Vector2(320, 180)
	etoiles.amount = 40
	etoiles.lifetime = 4.0
	etoiles.preprocess = 4.0
	etoiles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	etoiles.emission_rect_extents = Vector2(320, 180)
	etoiles.direction = Vector2(0, -1)
	etoiles.spread = 60.0
	etoiles.gravity = Vector2.ZERO
	etoiles.initial_velocity_min = 4.0
	etoiles.initial_velocity_max = 12.0
	etoiles.scale_amount_min = 1.0
	etoiles.scale_amount_max = 2.0
	etoiles.color = Color(1.0, 0.9, 0.5, 0.6)
	var fondu_couleur := Gradient.new()                         # Elles apparaissent et disparaissent doucement.
	fondu_couleur.offsets = PackedFloat32Array([0.0, 0.5, 1.0])  # Transparent au début, visible au milieu, transparent à la fin.
	fondu_couleur.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	etoiles.color_ramp = fondu_couleur
	ecran.add_child(etoiles)

	var titre := _etiquette(34, Color(0.95, 0.8, 0.45))         # Le nom du lieu.
	titre.text = infos["titre"]
	titre.position = Vector2(0, 70)
	titre.size = Vector2(640, 40)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_color_override("font_outline_color", Color(0.25, 0.12, 0.05))
	titre.add_theme_constant_override("outline_size", 8)
	ecran.add_child(titre)
	var sous_titre := _etiquette(13, Color(0.75, 0.72, 0.68))
	sous_titre.text = infos["sous_titre"]
	sous_titre.position = Vector2(0, 112)
	sous_titre.size = Vector2(640, 20)
	sous_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ecran.add_child(sous_titre)

	var cadre := PanelContainer.new()                           # L'astuce, dans un petit cadre.
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.09, 0.07, 0.9)
	style.border_color = Color(0.55, 0.45, 0.3)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(10)
	cadre.add_theme_stylebox_override("panel", style)
	cadre.position = Vector2(110, 160)
	cadre.custom_minimum_size = Vector2(420, 0)
	ecran.add_child(cadre)
	var colonne := VBoxContainer.new()
	cadre.add_child(colonne)
	var entete := _etiquette(12, Color(0.95, 0.8, 0.45))
	entete.text = ["Le savais-tu ?", "Astuce", "Conseil d'ami", "Sagesse de taverne"].pick_random()
	colonne.add_child(entete)
	var astuce := _etiquette(13, Color(0.92, 0.9, 0.86))
	astuce.text = ASTUCES.pick_random()
	astuce.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	astuce.custom_minimum_size = Vector2(400, 0)
	colonne.add_child(astuce)

	var fond_barre := ColorRect.new()                           # La barre de chargement.
	fond_barre.color = Color(0.2, 0.16, 0.13)
	fond_barre.position = Vector2(120, 310)
	fond_barre.size = Vector2(400, 6)
	ecran.add_child(fond_barre)
	barre = ColorRect.new()
	barre.color = Color(0.95, 0.75, 0.35)
	barre.size = Vector2(0, 6)
	fond_barre.add_child(barre)
	etiquette_mot = _etiquette(11, Color(0.65, 0.62, 0.58))     # Les petits textes rigolos.
	etiquette_mot.position = Vector2(0, 322)
	etiquette_mot.size = Vector2(640, 16)
	etiquette_mot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiquette_mot.text = MOTS.pick_random()
	ecran.add_child(etiquette_mot)
	var minuteur := Timer.new()                                 # Change de texte toutes les 0,7 s.
	minuteur.wait_time = 0.7
	minuteur.autostart = true
	minuteur.timeout.connect(func(): etiquette_mot.text = MOTS.pick_random())
	ecran.add_child(minuteur)

	coureur = Combattant.new()                                  # Le héros qui court sur la barre...
	coureur.preparer_heros()
	coureur.scale = Vector2(1.0, 1.0)
	coureur.jouer("walk", true, 14.0)
	ecran.add_child(coureur)
	poursuivant = Combattant.new()                              # ... poursuivi par un gobelin ou un loup !
	poursuivant.preparer_ennemi(["gobelin", "gobelin", "loup", "gobelin_chef"].pick_random())
	poursuivant.scale = Vector2(-1.0, 1.0)                      # (retourné : il court vers la droite)
	poursuivant.jouer("marche", true, 12.0)
	ecran.add_child(poursuivant)
	avancement = 0.0
	_animer(0.0)


# Met à jour la barre et les coureurs.
func _animer(cible: float) -> void:
	avancement = lerpf(avancement, cible, 0.2) if cible < 1.0 else 1.0
	barre.size.x = 400.0 * avancement
	var x := 120.0 + 400.0 * avancement
	var saut := absf(sin(Time.get_ticks_msec() / 90.0)) * 2.0   # Petits bonds de course.
	coureur.position = Vector2(x, 300 - saut)
	poursuivant.position = Vector2(x - 34.0 - sin(Time.get_ticks_msec() / 400.0) * 6.0, 300 - absf(sin(Time.get_ticks_msec() / 80.0)) * 2.0)


# Le nom du lieu qui apparaît en grand en arrivant, puis s'efface (comme au cinéma).
func _banniere(titre: String, sous_titre: String) -> void:
	var boite := VBoxContainer.new()
	boite.position = Vector2(0, 46)            # En haut de l'écran (pas sur le héros).
	boite.size = Vector2(640, 80)
	boite.modulate.a = 0.0
	add_child(boite)
	var nom := _etiquette(30, Color(0.98, 0.88, 0.6))
	nom.text = titre
	nom.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nom.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.02))
	nom.add_theme_constant_override("outline_size", 8)
	boite.add_child(nom)
	var ligne := _etiquette(12, Color(0.9, 0.88, 0.84))
	ligne.text = "— " + sous_titre + " —"
	ligne.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ligne.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.02))
	ligne.add_theme_constant_override("outline_size", 5)
	boite.add_child(ligne)
	var anim := create_tween()
	anim.tween_property(boite, "modulate:a", 1.0, 0.8)
	anim.parallel().tween_property(boite, "position:y", 36.0, 0.8).set_ease(Tween.EASE_OUT)
	anim.tween_interval(2.0)
	anim.tween_property(boite, "modulate:a", 0.0, 1.0)
	anim.tween_callback(boite.queue_free)


func _etiquette(taille: int, couleur: Color) -> Label:
	var e := Label.new()
	e.add_theme_font_override("font", POLICE)
	Parametres.regler_police(e, taille)  # Taille du texte (agrandie selon les paramètres).
	e.add_theme_color_override("font_color", couleur)
	return e
