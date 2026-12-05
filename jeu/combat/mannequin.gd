# mannequin.gd : un MANNEQUIN D'ENTRAÎNEMENT de l'arène du bac à sable.
# C'est un villageois (Pnj) immobile, dessiné comme le monstre qu'il représente (gobelin, loup).
# On lui parle (E) : il présente le combat, puis demande « Combattre ? ». Oui → l'écran de combat s'ouvre.

class_name Mannequin  # Utilisable partout sous le nom « Mannequin ».
extends Pnj           # Tout ce que sait faire un villageois (parler, se tourner...).

const IMAGE_GOBELIN := "res://assets/graphismes/lpc/monstres/gobelins/goblinsword_0.png"
const IMAGE_LOUP := "res://assets/graphismes/lpc/monstres/loups/wolfsheet6_0.png"

var ennemis: Array = ["gobelin"]          # Les ennemis du combat (identifiants de Combattant.ENNEMIS).
var dessin := "gobelin"                   # Son dessin sur la carte : "gobelin" ou "loup".
var taille := 1.0                         # Taille du dessin (le « boss » est plus grand).
var teinte := Color.WHITE                 # Couleur du dessin (le « boss » est plus rouge).
var retour_defaite: Array = []            # Où l'on se réveille après une défaite : [scène, case, regard].
var image: Sprite2D                       # Son dessin.


func _ready() -> void:
	se_promene = false                    # Il reste à sa place.
	dossier_apparence = ""                # (Pas de calques de villageois : on dessine le monstre.)
	super()
	image = Sprite2D.new()
	if dessin == "loup":
		image.texture = load(IMAGE_LOUP)
		image.region_enabled = true
		image.region_rect = Rect2(320, 192, 64, 32)   # Le loup assis, tourné vers la gauche.
		image.offset = Vector2(0, -4)                  # Les pattes en bas de la case.
	else:
		image.texture = load(IMAGE_GOBELIN)
		image.hframes = 11
		image.vframes = 5
		image.frame = 22                               # Le gobelin de face (ligne 2 de la planche).
		image.offset = Vector2(0, -16)                 # Comme les villageois : les pieds en bas de la case.
	image.scale = Vector2.ONE * taille
	image.position.y = -16.0 * (taille - 1.0)          # (Plus grand : on le remonte pour garder les pieds au sol.)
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
