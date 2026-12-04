# test_affichage.gd : l'ordre d'affichage (qui est devant qui).
# Bugs déjà rencontrés : PNJ dessiné sur le héros, PNJ caché par l'herbe.

extends TestBase


func test_sol_toujours_dessous() -> void:
	var zone := creer_zone()
	await arbre().process_frame
	verifier(zone.sol.z_index < 0, "Le sol n'est pas sous les personnages")
	verifier(zone.obstacles.z_index < 0, "Les obstacles plats ne sont pas sous les personnages")
	var p := ajouter(zone, Pnj.new(), Vector2i(3, 3))
	verifier(p.z_index > zone.sol.z_index, "Un personnage est sous le sol")


func test_tri_devant_derriere() -> void:
	var zone := creer_zone()
	verifier(zone.y_sort_enabled, "Le tri devant/derrière (Y-sort) n'est pas activé")
	var haut := ajouter(zone, Pnj.new(), Vector2i(5, 4))
	var bas := ajouter(zone, Pnj.new(), Vector2i(5, 5))
	verifier(haut.get_parent() == zone and bas.get_parent() == zone, "Les personnages ne sont pas triés ensemble")
	verifier(bas.global_position.y > haut.global_position.y, "Le personnage du bas n'est pas plus bas")
	verifier(haut.apparence.z_index == 0 and bas.apparence.z_index == 0, "Un dessin force son ordre (z_index)")


func test_pieds_au_bas_de_la_case() -> void:
	var zone := creer_zone()
	var p := ajouter(zone, Pnj.new(), Vector2i(3, 3))
	# Le dessin de 64 px est centré sur le personnage puis remonté : ses pieds doivent tomber
	# dans la moitié basse de la case (entre le centre et le bas).
	var bas_du_dessin := p.position.y + Apparence.DECALAGE.y + 32
	var bas_de_la_case := float((p.case.y + 1) * 32)
	verifier(bas_du_dessin <= bas_de_la_case + 0.1 and bas_du_dessin >= bas_de_la_case - 16, "Pieds mal placés : bas du dessin %.1f, bas de la case %.1f" % [bas_du_dessin, bas_de_la_case])
