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
	indice = Label.new()                      # Le petit « E » au-dessus de ce qu'on peut utiliser.
	indice.text = "E"
	indice.add_theme_font_size_override("font_size", 10)
	indice.add_theme_constant_override("outline_size", 4)
	indice.add_theme_color_override("font_outline_color", Color.BLACK)
	indice.z_index = 50
	indice.visible = false
	add_child(indice)


var halo: Lumiere
var indice: Label                             # Le « E » qui montre qu'on peut interagir.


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


# Vrai si le héros ne doit pas bouger (passage entre zones, dialogue ouvert...).
func bloque() -> bool:
	var monde := _monde()
	return monde != null and monde.heros_bloque()


func _monde() -> Monde:
	return get_tree().get_first_node_in_group("monde") as Monde


# ------------------------------------------------------------------ INTERAGIR (touche E)

# Appui sur « interagir » : on agit avec ce qui est juste devant le héros.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interagir") and not en_mouvement and not bloque():
		if interagir():
			get_viewport().set_input_as_handled()


# Ce qui est devant le héros, s'il y a quelque chose avec quoi agir (villageois, panneau, porte), sinon null.
func cible_devant() -> Node:
	if zone == null:
		return null
	var devant := case + regard
	var qui = zone.occupants.get(devant)
	if qui is Pnj:
		return qui
	if qui is Decor and qui.est_interactif():
		return qui
	if qui is Maison and qui.case_de_la_porte() == devant:   # Face à une porte.
		return qui
	return null


# Agit avec ce qui est devant. Renvoie vrai s'il s'est passé quelque chose.
func interagir() -> bool:
	var cible := cible_devant()
	var monde := _monde()
	if cible == null or monde == null:
		return false
	if cible is Pnj:
		cible.parler(self)                                    # Le villageois se tourne vers le héros et parle.
		monde.dialogue.ouvrir(cible.repliques_pour(self), cible.nom_affiche)
		monde.dialogue.fini.connect(cible.fin_de_discussion, CONNECT_ONE_SHOT)
	elif cible is Decor:
		monde.dialogue.ouvrir([cible.texte()])                # Panneau, tableau : on lit.
	elif cible is Maison:
		if cible.porte_ouvrable and cible.interieur != "":
			entrer(cible)
		else:
			monde.dialogue.ouvrir([cible.texte_porte_fermee]) # Porte fermée : on frappe.
	return true


# Entre dans un bâtiment (fondu, puis on apparaît à l'intérieur).
func entrer(maison: Maison) -> void:
	var monde := _monde()
	if monde:
		monde.voyager(maison.interieur, maison.case_interieur, Vector2i.UP)


# Il marche vers une porte ouverte : il entre directement (décision : on entre en marchant).
func tenter_pas(direction: Vector2i) -> bool:
	var ok := super(direction)
	if not ok and zone:
		var qui = zone.occupants.get(case + direction)
		if qui is Maison and qui.case_de_la_porte() == case + direction and qui.porte_ouvrable and qui.interieur != "":
			entrer(qui)
	return ok


func _process(delta: float) -> void:
	super(delta)                              # D'abord le déplacement commun.
	_maj_indice()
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


# Affiche le « E » au-dessus de la case devant le héros, s'il y a quelque chose à faire.
func _maj_indice() -> void:
	var cible := cible_devant() if not en_mouvement and not bloque() else null
	indice.visible = cible != null
	if cible:
		indice.position = Vector2(regard * TAILLE_CASE) + Vector2(-3, -62)
