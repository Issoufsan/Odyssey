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
	pas_fini.emit()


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
