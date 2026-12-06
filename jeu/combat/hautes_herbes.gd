# hautes_herbes.gd : une zone de HAUTES HERBES où l'on peut tomber sur des monstres AU HASARD
# (décision du 2026-12-06 : monstres visibles sur la carte + rencontres au hasard dans les herbes et les donjons).
#
# À chaque pas du héros DANS ces cases : une chance (taux, en %) qu'un groupe surgisse.
# Pas trop souvent : jamais pendant les premiers pas (« pas de grâce ») après être entré dans les herbes
# ou après un combat. Avec un taux de 8 % et 4 pas de grâce : en moyenne un combat tous les 16 pas environ.
# Le groupe est tiré dans une liste pondérée : [[["slime"], 50], [["slime", "slime"], 30], ...].
# Cette zone ne dessine rien : la carte peint elle-même l'herbe haute (Terrain.HERBE_HAUTE, touffes...).

class_name HautesHerbes  # Utilisable partout sous le nom « HautesHerbes ».
extends Node             # Un simple surveillant (rien à afficher).

@export var cases := {}              # Les cases d'herbe haute : case → vrai.
@export var taux := 8                # La chance de rencontre à chaque pas dans l'herbe, en %.
@export var pas_de_grace := 4        # Les premiers pas sans rencontre possible.
@export var groupes: Array = [[["slime"], 60], [["slime", "slime"], 30], [["chauve_souris"], 10]]   # [groupe, poids].

var hasard := RandomNumberGenerator.new()   # Le hasard (les tests le fixent).
var auto := true                     # Faux (tests) : on tire la rencontre sans lancer le combat.
var pas_comptes := 0                 # Les pas faits dans l'herbe depuis l'entrée ou le dernier combat.
var _heros: Personnage = null        # Le héros surveillé (on écoute la fin de ses pas).


func _ready() -> void:
	hasard.randomize()                                     # Un hasard différent à chaque partie.


# Chaque image : on s'assure d'écouter les pas du héros quand il est sur notre carte.
func _process(_delta: float) -> void:
	var h := get_tree().get_first_node_in_group("heros") as Personnage   # Le héros...
	if h == _heros:                                        # ... déjà écouté : rien à faire.
		return
	if _heros and is_instance_valid(_heros) and _heros.pas_fini.is_connected(_sur_pas):
		_heros.pas_fini.disconnect(_sur_pas)               # (L'ancien héros n'est plus écouté.)
	_heros = h
	if _heros:
		_heros.pas_fini.connect(_sur_pas)                  # À chaque pas fini : _sur_pas.


# Le héros vient de finir un pas : est-il dans l'herbe ? Une rencontre ?
func _sur_pas() -> void:
	if _heros == null or _heros.zone != get_parent():      # (Pas sur notre carte.)
		return
	var monde := get_tree().get_first_node_in_group("monde") as Monde
	if monde and monde.heros_bloque():                     # Dialogue, passage, combat : rien.
		return
	var groupe := pas_dans_l_herbe(_heros.case)            # Un pas : peut-être une rencontre.
	if groupe.is_empty() or not auto or monde == null:
		return
	HautesHerbes._combat(monde, groupe)                    # Des monstres surgissent !


# Compte un pas sur cette case. Renvoie le groupe de monstres s'il y a rencontre, sinon [].
func pas_dans_l_herbe(c: Vector2i) -> Array:
	if not cases.has(c):                                   # Hors de l'herbe : on repart de zéro.
		pas_comptes = 0
		return []
	pas_comptes += 1                                       # Un pas de plus dans l'herbe.
	if pas_comptes <= pas_de_grace:                        # Les premiers pas : jamais de rencontre.
		return []
	if hasard.randi_range(1, 100) > taux:                  # Pas de chance (ou de malchance) cette fois.
		return []
	pas_comptes = 0                                        # Rencontre ! Le compte repart de zéro.
	return tirer_groupe()


# Tire un groupe dans la liste, selon les poids.
func tirer_groupe() -> Array:
	var total := 0
	for g in groupes:                                      # La somme des poids...
		total += int(g[1])
	var tirage := hasard.randi_range(1, maxi(1, total))    # ... un nombre au hasard dedans...
	for g in groupes:                                      # ... et le groupe où il tombe.
		tirage -= int(g[1])
		if tirage <= 0:
			return (g[0] as Array).duplicate()
	return (groupes[0][0] as Array).duplicate()


# Le combat d'une rencontre (static : il continue même si la carte change, ex : défaite).
static func _combat(monde: Monde, groupe: Array) -> void:
	var intro := "Quelque chose bouge dans les hautes herbes !"   # Le texte d'arrivée.
	await EcranCombat.lancer(monde, groupe, {"intro": intro})


# Ajoute à une carte une zone de hautes herbes, avec ses cases. Renvoie la zone.
static func poser(carte: Zone, liste_cases: Array, taux_rencontre := 8, liste_groupes: Array = []) -> HautesHerbes:
	var h := HautesHerbes.new()
	h.name = "HautesHerbes"
	for c in liste_cases:                                  # Les cases d'herbe haute.
		h.cases[c] = true
	h.taux = taux_rencontre
	if not liste_groupes.is_empty():
		h.groupes = liste_groupes
	carte.add_child(h)
	return h
