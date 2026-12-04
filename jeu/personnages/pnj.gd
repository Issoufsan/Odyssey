# pnj.gd : un personnage non joueur (villageois...).
# POUR L'INSTANT : il se promène simplement (pour tester la fluidité).
# Plus tard : horaires, lieux, discussions, mémoire (étape « PNJ »).

class_name Pnj
extends Personnage

var chemin: Array[Vector2i] = []   # Les prochaines cases à parcourir.
var attente := 1.0                 # Secondes de pause avant de repartir.


func _ready() -> void:
	vitesse = 96.0                 # Un peu moins vite que le héros (120).
	super()


func _process(delta: float) -> void:
	super(delta)                                   # Le déplacement commun (personnage.gd).
	if en_mouvement:
		return
	attente -= delta
	if attente > 0.0:
		return
	if chemin.is_empty():                          # Plus de chemin : il choisit une ligne droite de 3 à 6 cases.
		var dir: Vector2i = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].pick_random()
		for i in randi_range(3, 6):
			chemin.append(dir)
		attente = randf_range(0.5, 1.5)
		return
	if not tenter_pas(chemin.pop_front()):         # Bloqué : il oublie ce chemin.
		chemin.clear()


# À la fin d'un pas : s'il a encore du chemin, il enchaîne SANS s'arrêter.
func _continuer() -> bool:
	if chemin.is_empty():
		attente = randf_range(0.8, 2.5)
		return false
	return tenter_pas(chemin.pop_front())
