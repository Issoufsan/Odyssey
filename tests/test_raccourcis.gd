# test_raccourcis.gd : LES TOUCHES F3 À F10 (jeu/jeu.gd, RACCOURCIS_BACS) mènent chacune à un bac à sable.
# On vérifie : 8 touches, chaque carte existe, et la case d'arrivée est libre (on n'arrive pas dans un mur ou un objet).

extends TestBase

const JEU := preload("res://jeu/jeu.gd")                         # Le script du jeu (pour lire ses raccourcis).


# Les 8 touches F3 à F10 ont chacune un bac à sable, et pas deux fois le même.
func test_huit_touches() -> void:
	egal(JEU.RACCOURCIS_BACS.size(), 8, "Il faut 8 raccourcis (F3 à F10)")
	var cartes := {}                                             # Les cartes déjà vues.
	for touche in [KEY_F3, KEY_F4, KEY_F5, KEY_F6, KEY_F7, KEY_F8, KEY_F9, KEY_F10]:
		verifier(JEU.RACCOURCIS_BACS.has(touche), "La touche %s doit avoir un bac à sable" % OS.get_keycode_string(touche))
		if JEU.RACCOURCIS_BACS.has(touche):
			var carte: String = JEU.RACCOURCIS_BACS[touche][0]
			verifier(not cartes.has(carte), "Le bac à sable %s a deux touches" % carte)
			cartes[carte] = true


# Chaque carte se charge et sa case d'arrivée est libre.
func test_arrivee_libre() -> void:
	for touche in JEU.RACCOURCIS_BACS:
		var carte: String = JEU.RACCOURCIS_BACS[touche][0]       # La carte...
		var case: Vector2i = JEU.RACCOURCIS_BACS[touche][1]      # ... et la case d'arrivée.
		var scene := load(carte) as PackedScene
		verifier(scene != null, "La carte %s doit exister" % carte)
		if scene == null:
			continue
		var zone := scene.instantiate() as Zone                  # La carte...
		lanceur.add_child(zone)                                  # ... construite.
		verifier(zone.est_libre(case), "%s : la case d'arrivée %s doit être libre" % [carte, case])
		zone.free()
