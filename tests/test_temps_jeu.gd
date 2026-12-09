# test_temps_jeu.gd : le compteur du VRAI temps de jeu (temps_jeu.gd, décision du 09/12).
# On vérifie : rien ne compte avant une 1re touche ; le jeu laissé ouvert sans rien toucher s'arrête après 2 min ;
# la fenêtre derrière ne compte pas ; le temps est rangé par jour et par carte, et relu après enregistrement.

extends TestBase

const CompteurTemps := preload("res://jeu/systemes/temps_jeu.gd")
const ESSAI := "user://test_temps_jeu.json"   # Un fichier à part (le vrai n'est jamais touché).


# Un compteur neuf, sur le fichier d'essai.
func _compteur() -> Node:
	var c: Node = CompteurTemps.new()
	c.fichier = ESSAI
	return c


# Une touche appuyée (comme le joueur).
func _touche() -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = KEY_RIGHT
	e.pressed = true
	return e


# Fait avancer le compteur de « secondes », seconde par seconde.
func _jouer(c: Node, secondes: int, carte := "valcreux") -> void:
	for i in secondes:
		c.avancer(1.0, "2026-12-09", carte)


func test_rien_avant_une_touche() -> void:
	var c := _compteur()
	_jouer(c, 60)
	egal(c.total(), 0.0, "Jeu lancé mais jamais touché : rien ne compte")
	c.free()


func test_jeu_laisse_ouvert() -> void:
	var c := _compteur()
	c.action(_touche())
	_jouer(c, 600)                                           # 10 minutes sans rien toucher.
	egal(c.total(), CompteurTemps.INACTIF_APRES, "Laissé ouvert 10 min : seules les 2 premières minutes comptent")
	c.action(_touche())                                      # Il revient et appuie sur une touche.
	_jouer(c, 30)
	egal(c.total(), CompteurTemps.INACTIF_APRES + 30.0, "Une touche : le temps repart")
	c.free()


func test_souris_seule_ne_compte_pas() -> void:
	var c := _compteur()
	var souris := InputEventMouseMotion.new()
	souris.relative = Vector2(5, 0)
	c.action(souris)
	_jouer(c, 10)
	egal(c.total(), 0.0, "Bouger la souris seule ne compte pas (trop facile par hasard)")
	c.free()


func test_fenetre_derriere() -> void:
	var c := _compteur()
	c.action(_touche())
	c.au_premier_plan = false                                # Le joueur va sur une autre fenêtre.
	_jouer(c, 30)
	egal(c.total(), 0.0, "Fenêtre derrière : rien ne compte")
	c.free()


func test_par_jour_et_par_carte_puis_relu() -> void:
	var c := _compteur()
	c.action(_touche())
	_jouer(c, 40, "valcreux")
	c.action(_touche())
	_jouer(c, 20, "bac_combat")
	egal(c.zones.get("valcreux"), 40.0, "40 s à Valcreux")
	egal(c.zones.get("bac_combat"), 20.0, "20 s au bac à sable du combat")
	egal(c.jours.get("2026-12-09"), 60.0, "60 s ce jour-là")
	c.enregistrer()
	var relu := _compteur()
	relu.charger()
	egal(relu.total(), 60.0, "Relu après enregistrement : 60 s")
	c.free()
	relu.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ESSAI))
