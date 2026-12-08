# mannequin.gd : un MANNEQUIN D'ENTRAÎNEMENT de l'arène du bac à sable.
# C'est un villageois (Pnj) immobile, dessiné comme le monstre qu'il représente (gobelin, loup).
# On lui parle (E) : il présente le combat, puis demande « Combattre ? ». Oui → l'écran de combat s'ouvre.

class_name Mannequin  # Utilisable partout sous le nom « Mannequin ».
extends Pnj           # Tout ce que sait faire un villageois (parler, se tourner...).


var ennemis: Array = ["gobelin"]          # Les ennemis du combat (identifiants de DonneesMonstres.FICHES).
var dessin := "gobelin"                   # Son dessin sur la carte : "gobelin" ou "loup".
var taille := 1.0                         # Taille du dessin (le « boss » est plus grand).
var teinte := Color.WHITE                 # Couleur du dessin (le « boss » est plus rouge).
var retour_defaite: Array = []            # Où l'on se réveille après une défaite : [scène, case, regard].
var image: ApparenceMonstre               # Son dessin (voir apparence_monstre.gd).


func _ready() -> void:
	se_promene = false                    # Il reste à sa place.
	dossier_apparence = ""                # (Pas de calques de villageois : on dessine le monstre.)
	super()
	image = ApparenceMonstre.new()                     # Le monstre qu'il représente, DE FACE (vers le bas, vers le héros qui arrive).
	image.preparer(dessin, "bas")                      # (Avant : l'image 22 du gobelin, qui le montrait DE DOS.)
	image.scale = Vector2.ONE * taille
	image.position = Vector2(0, Ombres.PIED_PERSO)     # Les pieds en bas de la case, sur son ombre (sinon il « vole »).
	image.self_modulate = teinte
	add_child(image)


# Fin de la présentation : on demande s'il faut lancer le combat.
func fin_de_discussion() -> void:
	super()
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	if monde == null:
		return
	monde.dialogue.ouvrir(["Lancer le combat ?"], nom_affiche, ["Combattre", "Plus tard"])
	monde.dialogue.choisi.connect(func(i: int):
		if i == 0:
			EcranCombat.lancer(monde, ennemis, _options()), CONNECT_ONE_SHOT)


# Les options du combat (intro, réveil après une défaite).
func _options() -> Dictionary:
	var o := {"intro": _intro()}                       # Le texte d'arrivée.
	if not retour_defaite.is_empty():
		o["retour_defaite"] = retour_defaite           # Où l'on se réveille si on perd.
	return o


# Le texte d'arrivée des ennemis.
func _intro() -> String:
	if ennemis.size() == 1:
		return "%s veut s'entraîner avec vous !" % Combattant.ennemi(ennemis[0]).nom
	return "%d adversaires s'avancent !" % ennemis.size()


# ------------------------------------------------------------------ VIVANT (rapport du 08/12 : « figés, pas naturels »)

const RESPIRATION := 0.045                # Il « respire » : son dessin grandit de 4,5 % en hauteur puis revient (les pieds restent au sol).
const DUREE_SOUFFLE := 1.1                # Une inspiration (ou une expiration) dure environ 1,1 seconde.
const PORTEE_REGARD := 4 * 32             # Il se tourne vers le héros quand celui-ci est à moins de 4 cases.

var _temps_vivant := 0.0                  # Le temps qui passe (pour la respiration).
var _decalage_souffle := 0.0              # Chaque mannequin respire à son rythme (pas tous en même temps).


func _process(delta: float) -> void:
	super(delta)                                       # Tout ce que fait un villageois.
	if image == null:                                  # (pas encore de dessin)
		return
	if _decalage_souffle == 0.0:                       # La 1re fois : un décalage selon sa place (toujours le même).
		_decalage_souffle = 0.3 + fposmod(position.x * 0.013 + position.y * 0.007, 1.7)
	_temps_vivant += delta
	var souffle := (1.0 - cos((_temps_vivant + _decalage_souffle) * PI / DUREE_SOUFFLE)) / 2.0   # De 0 à 1 et retour, en douceur.
	image.scale = Vector2(taille, taille * (1.0 + RESPIRATION * souffle))   # Plus haut à l'inspiration (le bas ne bouge pas : pieds au sol).
	var heros := get_tree().get_first_node_in_group("heros") as Node2D   # Le héros...
	if heros and heros.global_position.distance_to(global_position) < PORTEE_REGARD:   # ... tout près :
		var ecart := heros.global_position - global_position   # il le regarde (gauche, droite, haut ou bas).
		var dir := Vector2i(signi(int(ecart.x)), 0) if absf(ecart.x) > absf(ecart.y) else Vector2i(0, signi(int(ecart.y)))
		if dir != Vector2i.ZERO:
			image.tourner(dir)
	else:                                              # Loin : il reprend sa pose, de face.
		image.tourner(Vector2i.DOWN)
