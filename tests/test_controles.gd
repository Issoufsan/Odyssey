# test_controles.gd : les touches. Bug déjà rencontré : ZQSD ne marchait pas en AZERTY.

extends TestBase

const ACTIONS := ["haut", "bas", "gauche", "droite", "interagir", "annuler", "menu", "courir"]
# Position des touches (codes « physiques », comptés sur un clavier QWERTY) :
# W/A/S/D en QWERTY = Z/Q/S/D en AZERTY.
const POSITIONS := {"haut": KEY_W, "gauche": KEY_A, "bas": KEY_S, "droite": KEY_D}
const FLECHES := {"haut": KEY_UP, "gauche": KEY_LEFT, "bas": KEY_DOWN, "droite": KEY_RIGHT}


func test_chaque_action_a_clavier_et_manette() -> void:
	for a in ACTIONS:
		verifier(InputMap.has_action(a), "Action manquante : " + a)
		if not InputMap.has_action(a):
			continue
		var clavier := InputMap.action_get_events(a).any(func(e): return e is InputEventKey)
		var manette := InputMap.action_get_events(a).any(func(e): return e is InputEventJoypadButton or e is InputEventJoypadMotion)
		verifier(clavier, a + " : pas de touche clavier")
		verifier(manette, a + " : pas de bouton manette")


func test_zqsd_azerty_et_fleches() -> void:
	for a in POSITIONS:
		var codes := InputMap.action_get_events(a).filter(func(e): return e is InputEventKey).map(func(e): return e.physical_keycode)
		verifier(POSITIONS[a] in codes, "%s : la touche ZQSD/WASD n'est pas réglée par position" % a)
		verifier(FLECHES[a] in codes, "%s : la flèche manque" % a)


func test_pas_de_touche_en_double() -> void:
	var vues := {}
	for a in ACTIONS:
		for e in InputMap.action_get_events(a):
			if e is InputEventKey:
				var code: int = e.physical_keycode if e.physical_keycode != 0 else e.keycode
				verifier(not vues.has(code), "Touche %s utilisée par %s et %s" % [OS.get_keycode_string(code), vues.get(code, ""), a])
				vues[code] = a
