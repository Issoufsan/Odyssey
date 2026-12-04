# heros.gd : le héros, contrôlé au clavier ou à la manette.
# Il a tout ce qu'a un Personnage (personnage.gd), plus : lire les touches, courir, la caméra.

class_name Heros
extends Personnage

const VITESSE_MARCHE := 120.0   # Pixels par seconde en marchant.
const VITESSE_COURSE := 200.0   # Pixels par seconde en courant (touche Maj / bouton X).


func _ready() -> void:
	add_to_group("heros")
	super()                                   # Le démarrage commun (personnage.gd).
	camera = CameraJeu.new()                  # Une caméra qui le suit.
	add_child(camera)
	halo = Lumiere.new()                      # La nuit : une lueur douce autour de lui, pour voir où il marche.
	halo.rayon = 72.0
	halo.puissance = 0.45
	halo.couleur_lumiere = Color(0.85, 0.85, 1.0)   # Lumière froide, comme la lune.
	halo.position = Vector2(0, -8)
	add_child(halo)


var halo: Lumiere


var camera: CameraJeu


# Entre dans une zone : la caméra se cale sur les bords de la nouvelle carte.
func entrer_dans(nouvelle_zone: Zone, c: Vector2i, direction: Vector2i) -> void:
	super(nouvelle_zone, c, direction)
	camera.ajuster_aux_bords(zone)
	camera.reset_physics_interpolation()      # Pas de glissement de caméra entre deux cartes.


# Fin d'un pas : s'il arrive sur une sortie (qu'on traverse en marchant), il voyage.
func _finir_pas() -> void:
	super()
	var sortie := zone.sortie_a(case)
	if sortie and not sortie.demande_action:
		var monde := get_tree().get_first_node_in_group("monde") as Monde
		if monde:
			monde.voyager(sortie.cible(), sortie.case_arrivee, sortie.regard_arrivee, sortie.trajet_long, sortie.nom_destination)


# Vrai si le héros ne doit pas bouger (passage entre zones en cours...).
func bloque() -> bool:
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	return monde != null and monde.en_voyage


func _process(delta: float) -> void:
	super(delta)                              # D'abord le déplacement commun.
	if not en_mouvement and not bloque():     # Entre deux pas (et pas pendant un passage) :
		var direction := lire_direction()
		if direction != Vector2i.ZERO:
			_regler_vitesse()
			tenter_pas(direction)


# À la fin d'un pas : si une direction est toujours appuyée, il repart AUSSITÔT.
func _continuer() -> bool:
	if bloque():                              # Un passage commence : il s'arrête.
		return false
	var direction := lire_direction()
	if direction == Vector2i.ZERO:
		return false
	_regler_vitesse()
	return tenter_pas(direction)


# Marche ou course, selon la touche "courir".
func _regler_vitesse() -> void:
	vitesse = VITESSE_COURSE if Input.is_action_pressed("courir") else VITESSE_MARCHE


# La direction appuyée (une seule à la fois : pas de diagonale), ou ZERO.
func lire_direction() -> Vector2i:
	if Input.is_action_pressed("haut"):
		return Vector2i.UP
	if Input.is_action_pressed("bas"):
		return Vector2i.DOWN
	if Input.is_action_pressed("gauche"):
		return Vector2i.LEFT
	if Input.is_action_pressed("droite"):
		return Vector2i.RIGHT
	return Vector2i.ZERO
