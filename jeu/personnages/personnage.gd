# personnage.gd : ce que TOUS les personnages ont en commun (héros, villageois, monstres sur la carte) :
#   - une case sur la grille (32 x 32 px) et une direction de regard ;
#   - des pas d'une case, parfaitement fluides ;
#   - une apparence (calques LPC).
#
# COMMENT ON OBTIENT UN MOUVEMENT FLUIDE (leçons de la version 1 + documentation Godot « jitter, stutter ») :
#   1. On bouge dans _process (à CHAQUE image affichée, même sur un écran 144 ou 165 Hz),
#      selon le temps écoulé (delta), et pas 60 fois par seconde seulement.
#   2. La position est arrondie au pixel de L'ÉCRAN (1/4 de pixel du jeu sur un écran 2560 px) :
#      sur un écran 165 Hz, avancer d'un pixel du jeu entier à la fois donnait 1, 1, 0, 1... = saccades.
#      Avec le pixel de l'écran, chaque image avance d'environ 3 pixels d'écran, régulièrement.
#   3. Quand un pas finit et que le suivant commence, on garde les pixels « en trop » :
#      aucun arrêt, même d'une image, entre deux cases.

class_name Personnage  # Utilisable partout sous le nom "Personnage".
extends Node2D

signal pas_fini  # Envoyé à la fin de chaque pas.

const TAILLE_CASE := 32  # Une case = 32 x 32 pixels.

@export var vitesse := 120.0   # Pixels par seconde (120 = 3,75 cases par seconde).
@export var dossier_apparence := ""  # Le dossier de calques LPC de ce personnage.
var look: ApparenceHeros = null      # OU : le look fait dans le créateur de personnage (prioritaire).

var case := Vector2i.ZERO        # La case où il se trouve.
var regard := Vector2i.DOWN      # La direction où il regarde.
var en_mouvement := false        # Vrai pendant un pas.
var case_visee := Vector2i.ZERO  # La case vers laquelle il marche.
var progres := 0.0               # Pixels déjà parcourus dans ce pas (de 0 à 32).
var zone: Zone                   # La carte où il se trouve (pour savoir où il peut aller).
var apparence: Apparence         # Son dessin.
var pas_imposes: Array[Vector2i] = []   # Les pas imposés par une scène animée (cinématique), joués avant tout le reste.
var derniere_trace_pas := ""     # Dernière trace visuelle produite au sol ("poussiere", "eclaboussure" ou "").
var nb_traces_pas := 0           # Nombre total de traces de pas créées (pratique pour les tests).


# Petite trace pixel art éphémère au sol : poussière en courant sur terre sèche, ou éclaboussure dans une flaque.
class TracePas extends Node2D:
	const DUREE := 0.32          # Durée de vie de l'effet en secondes.
	var est_eau := false         # Vrai = éclaboussure bleue ; faux = poussière de terre sèche.
	var age := 0.0               # Temps écoulé depuis la création.
	var grains: Array[Dictionary] = []   # Chaque petit grain pixel art : {"pos", "vel", "taille", "couleur"}.

	# Initialise les quelques grains pixel art selon le type de sol.
	func _init(eclaboussure: bool, dir: Vector2i) -> void:
		est_eau = eclaboussure
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var nb := 5 if est_eau else 4
		for i in nb:
			var angle := (float(i) / float(nb)) * TAU + randf_range(-0.35, 0.35)
			var vitesse_grain := randf_range(14.0, 26.0) if est_eau else randf_range(8.0, 16.0)
			var vel := Vector2(cos(angle), sin(angle) * 0.6) * vitesse_grain
			if est_eau:
				vel.y -= randf_range(10.0, 18.0)              # Les gouttelettes sautent légèrement vers le haut.
			else:
				vel -= Vector2(dir) * 8.0                     # La poussière file légèrement vers l'arrière.
				vel.y -= randf_range(4.0, 10.0)
			var col := Color(0.75, 0.90, 1.0) if est_eau else Color(0.76, 0.64, 0.48)
			if i % 2 == 1:
				col = col.darkened(0.16)
			grains.append({"pos": Vector2(randf_range(-3.0, 3.0), randf_range(-2.0, 2.0)), "vel": vel, "taille": Vector2(2, 1) if est_eau else Vector2(2, 2), "couleur": col})

	# Fait évoluer les grains puis libère le nœud.
	func _process(delta: float) -> void:
		age += delta
		if age >= DUREE:
			queue_free()
			return
		for g: Dictionary in grains:
			g["pos"] = (g["pos"] as Vector2) + (g["vel"] as Vector2) * delta
			if est_eau:
				g["vel"] = (g["vel"] as Vector2) + Vector2(0.0, 65.0 * delta)   # Petite gravité sur les gouttelettes.
		queue_redraw()

	# Dessine les grains nets en pixel art avec fondu progressif.
	func _draw() -> void:
		var alpha := clampf(1.0 - age / DUREE, 0.0, 1.0)
		for g: Dictionary in grains:
			var p := (g["pos"] as Vector2).floor()
			var col := Color(g["couleur"] as Color, alpha * 0.85)
			draw_rect(Rect2(p, g["taille"] as Vector2), col)


# Appelée au démarrage.
func _ready() -> void:
	if zone == null:                                       # (Le héros, lui, reçoit sa zone du monde.)
		zone = _zone_parente()  # SA carte (pas l'ancienne, encore en train d'être détruite pendant un changement de carte).
	apparence = Apparence.new()                            # Son dessin...
	add_child(apparence)
	if look:
		apparence.charger_heros(look)                      # ... fait dans le créateur de personnage,
	elif dossier_apparence != "":
		apparence.charger(dossier_apparence)               # ... ou avec les calques d'un dossier.
	case = Vector2i((position / TAILLE_CASE).floor())      # Sa case, d'après sa position.
	position = centre(case)                                # On le pose pile au centre.
	zone.occuper(case, self)                               # Cette case est prise.
	apparence.arreter(regard)


# Change de look (celui fait dans le créateur de personnage), sans bouger ni changer de direction.
func habiller(nouveau_look: ApparenceHeros) -> void:
	look = nouveau_look
	if apparence:                                          # (Avant _ready, le look sera chargé au démarrage.)
		apparence.charger_heros(look)
		apparence.arreter(regard)


# Sort de sa zone (pour aller dans une autre) : il libère ses cases et s'arrête.
func quitter_zone() -> void:
	if zone:
		zone.liberer(case, self)
		zone.liberer(case_visee, self)
	en_mouvement = false
	progres = 0.0
	if get_parent():
		get_parent().remove_child(self)                    # Retiré de la carte, mais PAS détruit.
	zone = null


# Entre dans une zone, sur une case, tourné dans une direction.
func entrer_dans(nouvelle_zone: Zone, c: Vector2i, direction: Vector2i) -> void:
	zone = nouvelle_zone
	regard = direction
	position = centre(c)
	nouvelle_zone.add_child(self)                          # (La 1re fois, _ready s'exécute ici.)
	case = c
	position = centre(c)
	zone.occuper(case, self)
	apparence.arreter(regard)


# Le centre (en pixels) d'une case. Les pieds sont au centre de la case.
static func centre(c: Vector2i) -> Vector2:
	return Vector2(c * TAILLE_CASE) + Vector2(TAILLE_CASE / 2, TAILLE_CASE / 2)


# Essaie de faire un pas. Renvoie vrai si le pas commence.
func tenter_pas(direction: Vector2i) -> bool:
	if en_mouvement:
		return false
	regard = direction                                     # Il se tourne.
	var cible := case + direction
	if not zone.est_libre(cible, self):                    # Mur, objet, quelqu'un ?
		apparence.arreter(regard)                          # Il reste sur place, tourné vers l'obstacle.
		return false
	en_mouvement = true
	case_visee = cible
	zone.occuper(cible, self)                              # On réserve la case d'arrivée tout de suite.
	apparence.images_par_seconde = vitesse / 8.0           # Les jambes suivent le sol (un cycle de 8 images = 2 cases).
	apparence.marcher(regard)
	return true


# Appelée à CHAQUE image affichée.
# Les scripts enfants (heros.gd...) qui ont leur propre _process doivent appeler super(delta).
func _process(delta: float) -> void:
	if not en_mouvement:
		return
	progres += vitesse * delta                             # On avance selon le temps écoulé.
	if progres >= TAILLE_CASE:                             # Case atteinte :
		var reste := progres - TAILLE_CASE                 #   les pixels « en trop »,
		_finir_pas()
		var continue_tout_de_suite := _pas_impose() if not pas_imposes.is_empty() else _continuer()   # Une scène lui impose un pas ? Sinon, il décide.
		if continue_tout_de_suite and en_mouvement:        #   s'il continue tout de suite,
			progres = reste                                #   on les garde pour le pas suivant (pas d'arrêt).
		else:
			apparence.arreter(regard)                      #   sinon il s'arrête, debout.
	if en_mouvement:
		var e := Reglages.echelle()                                   # Combien de pixels d'écran par pixel du jeu.
		position = centre(case) + Vector2(case_visee - case) * (roundf(progres * e) / e)   # Vers la case visée (pas le regard : il peut reculer en tirant), arrondi au pixel d'écran.


# Fin d'un pas : il est arrivé sur la case visée.
func _finir_pas() -> void:
	zone.liberer(case, self)
	case = case_visee
	position = centre(case)
	en_mouvement = false
	progres = 0.0
	_emettre_trace_pas()
	pas_fini.emit()


# Crée une trace pixel art au sol : éclaboussure dans une flaque, ou poussière en courant sur terre sèche.
func _emettre_trace_pas() -> void:
	if not visible or zone == null or not zone.exterieur:
		return
	var flaques := zone.get_node_or_null("Flaques") as Flaques
	if flaques != null and flaques.a_flaque(case):             # Sur une flaque : petite éclaboussure + rond d'eau.
		flaques.eclabousser_pas(case, position)
		_ajouter_trace_pas(true, position + Vector2(0.0, 4.0))
	elif vitesse >= 180.0 and Sons.sol_a(zone, case) == "terre" and not Meteo.pluie_sur(zone):
		_ajouter_trace_pas(false, position + Vector2(0.0, 5.0) - Vector2(regard) * 5.0)   # Poussière derrière les talons.


# Ajoute le petit nœud TracePas dans la carte au niveau des pieds du personnage.
func _ajouter_trace_pas(est_eau: bool, ou: Vector2) -> void:
	var trace := TracePas.new(est_eau, regard)
	trace.position = ou
	zone.add_child(trace)
	derniere_trace_pas = "eclaboussure" if est_eau else "poussiere"
	nb_traces_pas += 1


# Juste à la fin d'un pas : veut-il continuer ? (chaque type de personnage décide ; ici : non).
# S'il continue, il doit appeler tenter_pas() et renvoyer vrai.
func _continuer() -> bool:
	return false


# Une scène animée lui impose des pas (voir jeu/scenes/cinematique.gd) : il fait le suivant, si la case est libre.
# (Case prise : il attend sur place ; la cinématique réessaiera à l'image suivante.)
func _pas_impose() -> bool:
	if not zone.est_libre(case + pas_imposes[0], self):    # Quelqu'un ou quelque chose sur la case suivante :
		return false                                       #   il ne force pas le passage.
	return tenter_pas(pas_imposes.pop_front())             # Sinon : il fait ce pas (et le retire de la liste).


# La carte (Zone) qui contient ce personnage : on remonte ses parents. Sinon, la 1re carte du jeu (comme avant).
func _zone_parente() -> Node:
	var noeud := get_parent()                   # On part du parent...
	while noeud != null:                        # ... et on remonte.
		if noeud is Zone:                       # Trouvé : c'est sa carte.
			return noeud
		noeud = noeud.get_parent()
	return get_tree().get_first_node_in_group("zone")   # (Pas de carte parente : comportement d'avant.)
