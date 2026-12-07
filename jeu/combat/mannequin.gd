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
