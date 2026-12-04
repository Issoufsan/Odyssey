# pnj.gd : un personnage non joueur (villageois...).
# POUR L'INSTANT : il se promène simplement (pour tester la fluidité).
# Plus tard : horaires, lieux, discussions, mémoire (étape « PNJ »).

class_name Pnj
extends Personnage

@export var nom_affiche := "Villageois"   # Le nom montré dans la boîte de dialogue.
@export var repliques: Array[String] = ["Bonjour."]   # Ce qu'il dit (une réplique par appui).
@export var se_promene := true            # Faux = il reste à sa place (marchand, garde...).

var en_discussion := false         # Vrai pendant qu'il parle au héros (il ne bouge plus).
var chemin: Array[Vector2i] = []   # Les prochaines cases à parcourir.
var attente := 1.0                 # Secondes de pause avant de repartir.


func _ready() -> void:
	vitesse = 96.0                 # Un peu moins vite que le héros (120).
	super()


func _process(delta: float) -> void:
	super(delta)                                   # Le déplacement commun (personnage.gd).
	if en_mouvement or en_discussion or not se_promene:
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



# Le héros lui parle : il s'arrête et se tourne vers lui.
func parler(heros: Personnage) -> void:
	en_discussion = true
	chemin.clear()
	var vers := heros.case - case                  # La direction du héros...
	vers = Vector2i(signi(vers.x), 0) if absi(vers.x) >= absi(vers.y) else Vector2i(0, signi(vers.y))  # ... réduite à haut/bas/gauche/droite.
	if vers != Vector2i.ZERO and not en_mouvement:
		regard = vers
		apparence.arreter(regard)


# Ce qu'il dit (plus tard : selon l'heure, l'amitié, les quêtes...).
func repliques_pour(_heros: Personnage) -> Array:
	return repliques


# La discussion est finie : il reprend sa vie, après une petite pause.
func fin_de_discussion() -> void:
	en_discussion = false
	attente = 1.5
