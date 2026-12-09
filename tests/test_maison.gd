# test_maison.gd : les maisons du village (maison.gd).
# On vérifie : la porte posée sur le sol, les cases du mur bloquées, la case devant la porte
# libre et accessible, le toit qui ne bloque pas, le tri devant/derrière, la transparence du toit,
# les fenêtres la nuit, et que toutes les tailles et tous les styles se construisent sans erreur.

extends TestBase


# Crée une carte et y pose une maison (origine = case (3, 8) : le mur occupe les rangées 5, 6 et 7).
func creer_maison(zone: Zone, reglages := {}) -> Maison:
	var m := Maison.new()                                   # Une nouvelle maison.
	m.position = Vector2(3 * 32, 8 * 32)                    # Son pied de mur, sur la ligne du sol.
	for cle in reglages:                                    # Les réglages demandés par le test...
		m.set(cle, reglages[cle])                           # ... appliqués un par un.
	zone.add_child(m)                                       # Posée dans la carte (cela la construit).
	return m                                                # Renvoyée au test.


# Le rectangle (dans le monde) d'un morceau d'image.
func rect_de(s: Sprite2D) -> Rect2:
	return s.get_global_transform() * s.get_rect()          # Son rectangle, placé dans le monde.


# Le bas de la porte touche EXACTEMENT le sol (le bas du mur), et le cadre n'est pas plus haut que le mur.
func test_porte_posee_sur_le_sol() -> void:
	var zone := creer_zone()                                # Une petite carte.
	for style in ["rustique", "planches", "vitree"]:        # Chaque style de porte.
		var m := creer_maison(zone, {"style_porte": style})  # Une maison avec ce style.
		var sol := m.global_position.y                      # La ligne du sol (pied du mur).
		var r := rect_de(m.porte)                           # Le rectangle de la porte.
		var bas_mur := 0.0                                  # Le bas des murs (le plus bas des panneaux).
		var haut_mur := INF                                 # Le haut des murs.
		for enfant in m.get_children():                     # Chaque morceau de la maison...
			if enfant is Sprite2D and enfant.name.begins_with("Mur"):  # ... qui est un panneau de mur :
				bas_mur = maxf(bas_mur, rect_de(enfant).end.y)  # son bas,
				haut_mur = minf(haut_mur, rect_de(enfant).position.y)  # son haut.
		egal(r.end.y, bas_mur, "Porte %s : le bas de la porte n'est pas au bas du mur" % style)
		egal(r.end.y, sol, "Porte %s : le bas de la porte n'est pas sur le sol" % style)
		egal(r.size, Vector2(32, 48), "Porte %s : mauvaise taille (1 case x 1,5 case attendu)" % style)
		egal(rect_de(m.porte).position.x, m.global_position.x + m.porte_colonne * 32, "Porte %s : pas dans sa colonne" % style)
		for nom in ["PoteauGauche", "PoteauDroit"]:         # Les deux poteaux du cadre.
			var p := rect_de(m.get_node(nom))               # Le rectangle du poteau.
			egal(p.end.y, sol, "%s : il ne touche pas le sol" % nom)
			verifier(p.position.y >= r.position.y - 8, "%s : plus haut que la porte (+ poutre)" % nom)
			verifier(p.position.y > haut_mur, "%s : plus haut que le mur" % nom)
		var linteau := rect_de(m.get_node("Linteau"))       # La poutre au-dessus de la porte.
		egal(linteau.end.y, r.position.y, "La poutre n'est pas juste au-dessus de la porte")
		m.free()                                            # On enlève cette maison avant la suivante.


# Toutes les cases du mur sont bloquées (personne ne peut y entrer).
func test_cases_du_mur_bloquees() -> void:
	var zone := creer_zone()                                # Une petite carte.
	var m := creer_maison(zone, {"largeur": 5})             # Une maison de 5 cases.
	var cases := m.cases_bloquees()                         # Les cases du mur.
	egal(cases.size(), 5 * 3, "Il faut 5 x 3 cases de mur")
	for c in cases:                                         # Chaque case du mur...
		verifier(not zone.est_libre(c), "Case de mur libre : %s" % str(c))  # ... est prise.
		egal(zone.occupants.get(c), m, "La case %s n'est pas prise par la maison" % str(c))
	verifier(cases.has(Vector2i(3, 7)) and cases.has(Vector2i(7, 5)), "Les coins du mur ne sont pas bloqués")
	verifier(zone.est_libre(Vector2i(2, 7)) and zone.est_libre(Vector2i(8, 7)), "Les côtés de la maison sont bloqués")


# La case devant la porte est libre, et on peut y marcher depuis plus bas. Plus haut : le mur.
func test_case_porte_libre_et_accessible() -> void:
	var zone := creer_zone()                                # Une petite carte.
	var m := creer_maison(zone, {"porte_colonne": 3})       # Porte dans la 4e colonne.
	egal(m.case_porte(), Vector2i(6, 8), "Mauvaise case devant la porte")
	verifier(zone.est_libre(m.case_porte()), "La case devant la porte est bloquée")
	var p := ajouter(zone, Pnj.new(), m.case_porte() + Vector2i(0, 2)) as Pnj  # Un villageois 2 cases plus bas.
	p.attente = 999.0                                       # Il ne se promène pas tout seul.
	for i in 2:                                             # Deux pas vers le haut...
		verifier(p.tenter_pas(Vector2i.UP), "Il ne peut pas avancer vers la porte (pas %d)" % (i + 1))
		while p.en_mouvement:                               # ... chacun jusqu'au bout.
			p._process(1.0 / 60.0)
	egal(p.case, m.case_porte(), "Il n'est pas arrivé devant la porte")
	verifier(not p.tenter_pas(Vector2i.UP), "Il traverse la porte / le mur")


# Le toit ne bloque pas : on peut marcher derrière la maison.
func test_toit_ne_bloque_pas() -> void:
	var zone := creer_zone()                                # Une petite carte.
	var m := creer_maison(zone, {"largeur": 6})             # Une maison de 6 cases.
	var r := m.rect_toit()                                  # Le rectangle du toit (dans le monde).
	var haut_case := int(floor(r.position.y / 32))          # La rangée la plus haute du toit.
	for y in range(haut_case, 5):                           # Les rangées du toit (au-dessus du mur)...
		for x in range(3, 9):                               # ... sur toute la largeur :
			verifier(zone.est_libre(Vector2i(x, y)), "Case du toit bloquée : %s" % str(Vector2i(x, y)))
	verifier(r.position.y < 5 * 32, "Le toit ne dépasse pas au-dessus du mur")


# Le tri devant/derrière se fait au pied du mur.
func test_tri_au_pied_du_mur() -> void:
	var zone := creer_zone()                                # Une petite carte (triée : Y-sort).
	var m := creer_maison(zone)                             # Une maison.
	egal(m.origine_tri(), 8.0 * 32, "L'origine du tri n'est pas au pied du mur")
	egal(m.get_parent(), zone, "La maison n'est pas triée avec les personnages")
	verifier(zone.y_sort_enabled, "La carte ne trie pas devant/derrière")
	verifier(not m.y_sort_enabled, "La maison ne doit pas trier ses propres morceaux")
	egal(m.z_index, 0, "La maison force son ordre (z_index)")
	var devant := ajouter(zone, Pnj.new(), m.case_porte())  # Un villageois devant la porte...
	var derriere := ajouter(zone, Pnj.new(), Vector2i(5, 3))  # ... et un derrière la maison.
	verifier(devant.global_position.y > m.origine_tri(), "Le villageois devant n'est pas trié devant")
	verifier(derriere.global_position.y < m.origine_tri(), "Le villageois derrière n'est pas trié derrière")


# Le toit devient transparent quand le héros est caché derrière, pas quand il est devant.
func test_transparence_du_toit() -> void:
	var zone := creer_zone()                                # Une petite carte.
	var m := creer_maison(zone)                             # Une maison.
	var derriere := Personnage.centre(Vector2i(5, 4))       # Juste derrière le mur, sous le toit.
	var devant := Personnage.centre(m.case_porte())         # Devant la porte.
	var loin := Personnage.centre(Vector2i(5, -4))          # Loin au-dessus de la maison.
	verifier(m.heros_cache(derriere), "Héros derrière le toit : pas vu comme caché")
	verifier(not m.heros_cache(devant), "Héros devant la porte : vu comme caché")
	verifier(not m.heros_cache(loin), "Héros loin derrière : vu comme caché")
	verifier(not m.heros_cache(Personnage.centre(Vector2i(12, 4))), "Héros à côté de la maison : vu comme caché")
	m.maj_transparence(derriere)                            # Le héros passe derrière...
	m._process(0.05)                                        # ... un court instant :
	var a := m.toit.self_modulate.a                         # l'opacité a commencé à baisser,
	verifier(a < 1.0 and a > Maison.ALPHA_TRANSPARENT, "Pas de fondu doux (opacité %.2f)" % a)  # sans sauter d'un coup.
	m._process(1.0)                                         # Un moment plus tard :
	verifier(is_equal_approx(m.toit.self_modulate.a, Maison.ALPHA_TRANSPARENT), "Le toit n'est pas devenu transparent (%.3f)" % m.toit.self_modulate.a)
	m.maj_transparence(devant)                              # Le héros revient devant :
	m._process(1.0)
	egal(m.toit.self_modulate.a, 1.0, "Le toit ne redevient pas opaque")


# Les fenêtres s'allument la nuit (vitres jaunes + halo) et s'éteignent le jour.
func test_fenetres_la_nuit() -> void:
	var zone := creer_zone()                                # Une petite carte.
	var m := creer_maison(zone, {"fenetres": [0, 2, 4], "porte_colonne": 2})  # Une « fenêtre » sur la porte : ignorée.
	egal(m.fenetres_eteintes.size(), 2, "La fenêtre placée sur la porte n'est pas ignorée")
	egal(m.points_lumiere().size(), 2, "Mauvais nombre de points de lumière")
	m.allumer_fenetres(true)                                # La nuit tombe.
	for i in m.fenetres_allumees.size():
		verifier(m.fenetres_allumees[i].visible and not m.fenetres_eteintes[i].visible, "Fenêtre pas allumée")
		verifier(m.halos[i].visible, "Pas de halo la nuit")
	m.allumer_fenetres(false)                               # Le jour se lève.
	for i in m.fenetres_allumees.size():
		verifier(not m.fenetres_allumees[i].visible and m.fenetres_eteintes[i].visible, "Fenêtre pas éteinte")
		verifier(not m.halos[i].visible, "Halo allumé le jour")
	for point in m.points_lumiere():                        # Chaque lumière est bien dans le mur.
		verifier(point.y < m.origine_tri() and point.y > m.origine_tri() - 96, "Lumière hors du mur")


# Toutes les tailles et tous les styles se construisent, avec la porte sur le sol et le toit au-dessus.
func test_tailles_et_styles() -> void:
	var zone := creer_zone(40, 20)                          # Une carte assez grande.
	for largeur in range(3, 10):                            # Chaque largeur de 3 à 9 cases.
		for mur in ["jaune", "blanc", "pierre"]:            # Chaque couleur de mur.
			for toit in ["chaume", "chaume_brun"]:          # Chaque toit.
				var m := creer_maison(zone, {"largeur": largeur, "style_mur": mur, "style_toit": toit, "porte_colonne": largeur / 2, "fenetres": [0, largeur - 1], "a_enseigne": true, "enseigne": "forge"})
				var nom := "%d cases, %s, %s" % [largeur, mur, toit]  # Pour les messages.
				egal(rect_de(m.porte).end.y, m.global_position.y, "%s : porte pas sur le sol" % nom)
				var largeur_murs := 0.0                     # La largeur totale des panneaux de mur.
				for enfant in m.get_children():
					if enfant is Sprite2D and enfant.name.begins_with("Mur"):
						largeur_murs += rect_de(enfant).size.x
				egal(largeur_murs, largeur * 32.0, "%s : les murs n'ont pas la bonne largeur" % nom)
				var r := m.rect_toit()                      # Le toit...
				verifier(r.size.x >= largeur * 32 and r.end.y <= m.global_position.y - 80, "%s : toit mal placé %s" % [nom, str(r)])
				verifier(m.toit.get_child_count() >= 2, "%s : toit vide" % nom)
				egal(m.cases_bloquees().size(), largeur * 3, "%s : mauvaises cases bloquées" % nom)
				m.free()                                    # On l'enlève (elle rend ses cases).
	egal(zone.occupants.size(), 0, "Des maisons enlevées n'ont pas rendu leurs cases")
