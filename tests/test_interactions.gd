# test_interactions.gd : parler aux villageois, lire les panneaux, frapper aux portes fermées,
# entrer et sortir des maisons, le « E » d'aide, le pont. Tout est testé sur la carte de test (bac à sable).
# Bugs déjà vus : aucune porte ni villageois utilisable ; héros dessiné SUR les rambardes du pont.

extends TestBase

const BAC := "res://jeu/essai/bac_a_sable.tscn"
const CARTES_PONTS := ["res://jeu/cartes/valcreux/valcreux.tscn", "res://jeu/cartes/valcreux/lisiere.tscn", "res://jeu/cartes/valcreux/champs.tscn", BAC]   # Les cartes qui ont un pont.
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"


func _monde(c: Vector2i, regard: Vector2i) -> Monde:
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, c, regard, HEROS)
	await arbre().process_frame
	return monde


func _attendre(condition: Callable, secondes := 3.0) -> bool:
	var fin := Time.get_ticks_msec() + int(secondes * 1000)
	while Time.get_ticks_msec() < fin:
		if condition.call():
			return true
		await arbre().process_frame
	return condition.call()


# Lit toute la boîte de dialogue jusqu'à la fermeture. Renvoie le nombre d'appuis.
func _lire_jusqu_au_bout(monde: Monde) -> int:
	var appuis := 0
	while monde.dialogue.ouverte and appuis < 20:
		await arbre().process_frame
		monde.dialogue.avancer()
		appuis += 1
	return appuis


func _pnj(monde: Monde, nom: String) -> Pnj:
	return monde.zone.get_node(nom) as Pnj


func test_parler_a_un_villageois() -> void:
	var monde: Monde = await _monde(Vector2i(8, 12), Vector2i.DOWN)   # Le Testeur est juste en dessous.
	var h := monde.heros
	var p := _pnj(monde, "Testeur")
	egal(h.cible_devant(), p, "Le héros ne voit pas le villageois devant lui")
	verifier(h.interagir(), "E ne fait rien face au villageois")
	verifier(monde.dialogue.ouverte, "La boîte de dialogue ne s'ouvre pas")
	egal(monde.dialogue.nom.text, "Testeur", "Mauvais nom affiché")
	egal(p.regard, Vector2i.UP, "Le villageois ne se tourne pas vers le héros")
	# Pendant le dialogue, le héros ne bouge pas.
	Input.action_press("droite")
	for i in 10:
		h._process(1.0 / 60.0)
	Input.action_release("droite")
	verifier(not h.en_mouvement and h.case == Vector2i(8, 12), "Le héros bouge pendant un dialogue")
	var appuis: int = await _lire_jusqu_au_bout(monde)
	verifier(not monde.dialogue.ouverte, "Le dialogue ne se ferme pas")
	verifier(appuis >= 3, "Toutes les répliques n'ont pas été montrées (%d appuis)" % appuis)
	verifier(not p.en_discussion, "Le villageois reste bloqué en discussion")


func test_un_promeneur_s_arrete_pour_parler() -> void:
	var monde: Monde = await _monde(Vector2i(2, 10), Vector2i.RIGHT)
	var p := _pnj(monde, "Promeneuse")
	await _attendre(func(): return not p.en_mouvement)
	var avant := p.case
	p.parler(monde.heros)
	p.attente = 0.0
	for i in 300:
		p._process(1.0 / 60.0)
	egal(p.case, avant, "Le promeneur repart pendant la discussion")


func test_lire_un_panneau() -> void:
	var monde: Monde = await _monde(Vector2i(2, 13), Vector2i.UP)
	verifier(monde.heros.interagir(), "E ne fait rien face au panneau")
	verifier(monde.dialogue.ouverte and monde.dialogue.texte.text != "", "Le panneau n'affiche rien")
	verifier(not monde.dialogue.nom.visible, "Un panneau ne devrait pas avoir de nom")


func test_porte_fermee() -> void:
	var monde: Monde = await _monde(Vector2i(12, 8), Vector2i.UP)
	verifier(monde.heros.interagir(), "E ne fait rien face à la porte fermée")
	verifier("fermé" in monde.dialogue.texte.text, "Pas de message de porte fermée")
	await _lire_jusqu_au_bout(monde)
	monde.heros.tenter_pas(Vector2i.UP)
	await arbre().process_frame
	verifier(not monde.en_voyage, "On entre dans une maison fermée")


# Décision 2026-12-05 : on entre avec E (plus en marchant), et on sort avec E face à la porte.
func test_entrer_et_sortir() -> void:
	var monde: Monde = await _monde(Vector2i(6, 8), Vector2i.UP)
	var h := monde.heros
	h.tenter_pas(Vector2i.UP)                                  # Marcher dans la porte : il ne se passe rien.
	for i in 20:
		await arbre().process_frame
	verifier(not monde.en_voyage and monde.zone.nom_de_la_zone == "Bac à sable (test)", "On entre en marchant (il faut E)")
	h._dernier_etat = []
	h._maj_indice()
	verifier(monde.bandeau.visible and "Intérieur de test" in monde.texte_du_bandeau.text, "Le nom du lieu n'est pas montré devant la porte")
	verifier(h.interagir(), "E ne fait rien devant la porte")
	var dedans: bool = await _attendre(func(): return monde.zone.nom_de_la_zone == "Intérieur de test" and not monde.en_voyage)
	verifier(dedans, "E n'ouvre pas la porte")
	egal(h.case, monde.zone.case_entree(), "Mauvaise case en entrant")
	verifier(not monde.zone.exterieur, "L'intérieur n'est pas marqué « dedans » (lumière)")
	h.tenter_pas(Vector2i.DOWN)                                # Marcher vers le seuil : bloqué, il se tourne.
	await arbre().process_frame
	verifier(not h.en_mouvement, "On peut marcher dans le seuil de la porte")
	verifier(h.cible_devant() is Sortie, "Face à la porte, la sortie n'est pas proposée")
	h.interagir()
	var dehors: bool = await _attendre(func(): return monde.zone.nom_de_la_zone == "Bac à sable (test)" and not monde.en_voyage)
	verifier(dehors, "On ne ressort pas avec E")
	egal(h.case, Vector2i(6, 8), "On ne ressort pas devant la porte")
	egal(h.regard, Vector2i.DOWN, "En sortant, le héros devrait regarder vers le bas")


func _interieur_test() -> Monde:
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer("res://jeu/essai/bac_a_sable_interieur.tscn", Vector2i(-1, -1), Vector2i.UP, HEROS)
	await arbre().process_frame
	return monde


# On parle à la marchande À TRAVERS le comptoir.
func test_parler_par_dessus_un_comptoir() -> void:
	var monde: Monde = await _interieur_test()
	var h := monde.heros
	var p := monde.zone.get_node("Marchande") as Pnj
	var comptoir := monde.zone.occupants.get(p.case + Vector2i.DOWN) as Decor
	verifier(comptoir != null and comptoir.type == "comptoir", "La marchande n'est pas derrière le comptoir")
	h.quitter_zone()
	h.entrer_dans(monde.zone, p.case + Vector2i(0, 2), Vector2i.UP)
	egal(h.cible_devant(), p, "Face au comptoir, on ne peut pas parler à la marchande")
	h.interagir()
	verifier(monde.dialogue.ouverte and monde.dialogue.nom.text == "Marchande", "Pas de dialogue à travers le comptoir")


# Regarder un objet d'intérieur (bibliothèque) affiche son texte.
func test_regarder_un_objet() -> void:
	var monde: Monde = await _interieur_test()
	var h := monde.heros
	var placard: Decor = monde.zone.get_children().filter(func(n): return n is Decor and n.type == "placard")[0]
	var devant := placard.case_ancrage() + Vector2i.DOWN
	while not monde.zone.est_libre(devant):
		devant += Vector2i.DOWN
	h.quitter_zone()
	h.entrer_dans(monde.zone, placard.case_ancrage() + Vector2i.DOWN, Vector2i.UP)
	verifier(h.interagir(), "E ne fait rien face à la bibliothèque")
	verifier("livres" in monde.dialogue.texte.text, "Mauvais texte : " + monde.dialogue.texte.text)


# Le lit : on choisit l'heure du réveil, le temps passe, la vie revient, un rêve puis le résumé ; Échap : rien ne change.
func test_dormir() -> void:
	var monde: Monde = await _interieur_test()
	var h := monde.heros
	var lit: Decor = monde.zone.get_children().filter(func(n): return n is Decor and n.action == "dormir")[0]
	var a_cote := lit.case_ancrage() + Vector2i.LEFT
	h.quitter_zone()
	h.entrer_dans(monde.zone, a_cote, Vector2i.RIGHT)
	Horloge.regler(22.0)
	var jour := Horloge.jour
	EcranSommeil.rapidite = 20.0                               # (Les images passent vite pendant le test.)
	EtatHeros.pv = 1
	verifier(h.interagir(), "E ne fait rien face au lit")
	var ecran := arbre().get_first_node_in_group("ecran_sommeil") as EcranSommeil
	verifier(ecran != null and monde.heros_bloque(), "L'écran de sommeil doit s'ouvrir et bloquer le héros")
	ecran.heure_choisie.emit(-1)                               # Échap : on ne dort pas.
	await arbre().process_frame
	verifier(not monde.en_voyage and absf(Horloge.heure - 22.0) < 0.1, "Annuler ne doit rien changer")
	await arbre().process_frame
	h.interagir()
	ecran = arbre().get_first_node_in_group("ecran_sommeil") as EcranSommeil
	egal(ecran.heure, 7, "L'heure proposée au départ")
	ecran.changer(1)
	ecran.changer(1)                                           # 9 h.
	verifier("11 heures" in ecran.detail.text, "De 22 h à 9 h : 11 heures de sommeil (%s)" % ecran.detail.text)
	ecran.heure_choisie.emit(ecran.heure)
	var etapes := {}                                           # Les étapes vues.
	await _attendre(func():
		if is_instance_valid(ecran):
			etapes[ecran.etape] = ecran.detail.text
		return not monde.en_voyage, 8.0)
	verifier(not monde.en_voyage, "Le héros ne se réveille jamais")
	verifier(absf(Horloge.heure - 9.0) < 0.1, "On ne se réveille pas à 9 h (heure : %.2f)" % Horloge.heure)
	egal(Horloge.jour, jour + 1, "Le jour ne change pas après la nuit")
	egal(EtatHeros.pv, EtatHeros.pv_max(), "Dormir doit rendre toute la vie")
	verifier(etapes.has("ciel") and etapes.has("reve") and etapes.has("resume"), "Étapes vues : %s" % str(etapes.keys()))
	verifier("Vie" in etapes.get("resume", ""), "Le résumé doit donner la vie")
	EcranSommeil.rapidite = 1.0
	Horloge.regler(8.0)


# Les rêves : une seule fois chacun, après leur moment de l'histoire, jamais pendant une sieste ; phrases courtes.
func test_reves() -> void:
	var zone := creer_zone()
	Dialogues.drapeaux.clear()
	egal(Reves.de_la_nuit(zone, 9.0), [], "Sans drapeau d'histoire : pas de rêve")
	Dialogues.drapeaux["prologue_3"] = true
	egal(Reves.de_la_nuit(zone, 2.0), [], "Une sieste : pas de rêve")
	egal(Reves.de_la_nuit(zone, 9.0), Reves.LISTE[0]["phrases"], "La 1re nuit après la scène : son rêve")
	egal(Reves.de_la_nuit(zone, 9.0), [], "Un rêve ne revient pas")
	for r in Reves.LISTE:
		for p in r["phrases"]:
			verifier(p.length() <= 60, "Phrase trop longue : " + p)
	Dialogues.drapeaux.clear()

# Le « E » apparaît seulement face à quelque chose d'utilisable.
func test_indice_e() -> void:
	var monde: Monde = await _monde(Vector2i(8, 12), Vector2i.DOWN)
	var h := monde.heros
	h._maj_indice()
	verifier(h.etiquette.visible, "Pas d'étiquette face au villageois")
	egal(h.etiquette.verbe.text, "Parler", "Face à un villageois, l'étiquette doit dire « Parler »")
	var pnj := _pnj(monde, "Testeur")
	verifier(h.etiquette.global_position.y < pnj.global_position.y - 40, "L'étiquette n'est pas au-dessus de la tête du villageois")
	h.regard = Vector2i.UP
	h._maj_indice()
	verifier(not h.etiquette.visible, "Étiquette affichée face à rien")


# Décision 2026-12-05 : l'étiquette dit CE QU'ON VA FAIRE, pour chaque interaction.
func test_verbes_des_actions() -> void:
	var monde: Monde = await _monde(Vector2i(2, 13), Vector2i.UP)    # Face au panneau.
	var h := monde.heros
	h._maj_indice()
	egal(h.etiquette.verbe.text, "Lire", "Face à un panneau : « Lire »")
	var monde2: Monde = await _interieur_test()
	var h2 := monde2.heros
	var lit: Decor = monde2.zone.get_children().filter(func(n): return n is Decor and n.action == "dormir")[0]
	h2.quitter_zone()
	h2.entrer_dans(monde2.zone, lit.case_ancrage() + Vector2i.LEFT, Vector2i.RIGHT)
	h2._maj_indice()
	egal(h2.etiquette.verbe.text, "Dormir", "Face au lit : « Dormir »")
	var placard: Decor = monde2.zone.get_children().filter(func(n): return n is Decor and n.type == "placard")[0]
	h2.quitter_zone()
	h2.entrer_dans(monde2.zone, placard.case_ancrage() + Vector2i.DOWN, Vector2i.UP)
	h2._maj_indice()
	egal(h2.etiquette.verbe.text, "Regarder", "Face à une bibliothèque : « Regarder »")


# Un clic de souris fait avancer le dialogue (décision : souris dans les dialogues).
func test_clic_souris_dialogue() -> void:
	var monde: Monde = await _monde(Vector2i(8, 12), Vector2i.DOWN)
	monde.heros.interagir()
	await arbre().process_frame
	var clic := InputEventMouseButton.new()
	clic.button_index = MOUSE_BUTTON_LEFT
	clic.pressed = true
	monde.dialogue._unhandled_input(clic)
	verifier(monde.dialogue.ecrit_en_entier(), "Le clic n'affiche pas le texte d'un coup")


# Le pont : on marche sur le tablier, pas dans l'eau à côté, et la rambarde de devant passe DEVANT le héros.
func test_pont() -> void:
	var monde: Monde = await _monde(Vector2i(17, 10), Vector2i.RIGHT)
	var z := monde.zone
	var pont: Pont = z.get_children().filter(func(n): return n is Pont)[0]
	for c in pont.cases_tablier():
		verifier(z.est_libre(c), "Le tablier du pont est bloqué en %s" % c)
	verifier(not z.est_libre(Vector2i(21, pont.rangee - 1)), "On peut marcher dans l'eau au-dessus du pont")
	verifier(not z.est_libre(Vector2i(21, pont.rangee + pont.largeur)), "On peut marcher dans l'eau au-dessous du pont")
	verifier(pont.y_sort_enabled, "Les morceaux du pont ne sont pas triés avec les personnages")
	var derniere := pont.rangee + pont.largeur - 1                       # La rangée du tablier la plus basse.
	for avant in pont.avants:
		verifier(avant.global_position.y > Personnage.centre(Vector2i(21, derniere)).y, "La rambarde de devant passe derrière le héros")
		egal(avant.z_index, monde.heros.z_index, "La rambarde de devant n'est pas au niveau des personnages")


# Pont LARGE (2026-12-05, bac à sable) : le tablier fait autant de rangées que le chemin (2),
# et son dessin est plus haut d'autant (planches répétées), la rambarde de devant descendue d'autant.
func test_pont_large() -> void:
	var z: Zone = load(BAC).instantiate()
	lanceur.add_child(z)
	var pont: Pont = z.get_children().filter(func(n): return n is Pont)[0]
	egal(pont.largeur, 2, "Le pont du bac à sable doit être large (2 rangées)")
	egal(pont.cases_tablier().size(), 2 * (pont.fin - pont.debut + 1), "Le tablier n'a pas 2 rangées")
	var images := Pont._decouper(2)
	egal(images[0].get_height(), 128, "Le dessin du pont large n'est pas étiré de 32 px")
	z.free()


# Bug vu en jeu : le chemin arrivait une rangée plus bas que le pont (le héros marchait à côté).
# Règle pour TOUS les ponts de TOUTES les cartes : de chaque côté du pont, sur la rangée du tablier,
# on peut marcher (le chemin arrive là), et on traverse le pont d'un bout à l'autre.
func test_tous_les_ponts_sont_alignes() -> void:
	var nb := 0
	for chemin in CARTES_PONTS:
		var z: Zone = load(chemin).instantiate()
		lanceur.add_child(z)
		for p in z.get_children().filter(func(n): return n is Pont):
			nb += 1
			for y in range(p.rangee, p.rangee + p.largeur):          # Chaque rangée du tablier (2 pour un pont large).
				for x in range(p.debut - 1, p.fin + 2):
					verifier(z.est_libre(Vector2i(x, y)), "%s : pont coupé en (%d, %d)" % [chemin.get_file(), x, y])
				if "cases_chemin" in z and y == p.rangee + p.largeur - 1:   # Le milieu de la route = la rangée du bas du tablier :
					for x in [p.debut - 1, p.fin + 1]:                        # la terre y arrive pleine, des 2 côtés.
						egal(z.cases_chemin.get(Vector2i(x, y), 0), 15, "%s : le chemin n'arrive pas droit sur le pont en (%d, %d)" % [chemin.get_file(), x, y])
		z.free()
	verifier(nb >= 4, "Ponts introuvables")


# Petite pièce : la caméra reste centrée (pas de vide gris d'un côté).
func test_camera_petite_piece() -> void:
	var monde: Monde = await _monde(Vector2i(6, 8), Vector2i.DOWN)
	monde.voyager("res://jeu/essai/bac_a_sable_interieur.tscn", Vector2i(-1, -1), Vector2i.UP)
	await _attendre(func(): return not monde.en_voyage and monde.zone.nom_de_la_zone == "Intérieur de test")
	var cam := monde.heros.camera
	var bords := monde.zone.bords_en_pixels()
	var milieu_cam := (cam.limit_left + cam.limit_right) / 2.0
	verifier(absf(milieu_cam - bords.get_center().x) <= 1.0, "La caméra n'est pas centrée sur la petite pièce")


# Toutes les pièces (même de largeur impaire) sont centrées à l'écran.
func test_interieurs_centres() -> void:
	for nom in ["chapelle", "maison_aldren", "auberge"]:
		var z: Zone = load("res://jeu/cartes/valcreux/interieurs/%s.tscn" % nom).instantiate()
		lanceur.add_child(z)
		var cam := CameraJeu.new()
		lanceur.add_child(cam)
		cam.ajuster_aux_bords(z)
		var piece := z.bords_en_pixels()
		verifier(absf((cam.limit_left + cam.limit_right) / 2.0 - piece.get_center().x) <= 0.5, "%s : pièce pas centrée" % nom)
		cam.free()
		z.free()


# 3e bug du pont (vidéo) : on longeait le pont À TRAVERS ses rambardes. Les cases sous les rambardes
# (juste au-dessus et au-dessous du tablier) sont solides, sur toutes les cartes, et aucun objet n'y est posé.
func test_rambardes_solides() -> void:
	for chemin in CARTES_PONTS:
		var z: Zone = load(chemin).instantiate()
		lanceur.add_child(z)
		for p in z.get_children().filter(func(n): return n is Pont):
			for c in p.cases_rambardes():
				verifier(not z.est_libre(c), "%s : on peut marcher dans la rambarde en %s" % [chemin.get_file(), c])
				var o = z.occupants.get(c)
				verifier(not (o is Decor or o is Maison), "%s : un objet est posé dans la rambarde en %s" % [chemin.get_file(), c])
		z.free()


# Bug vu en jeu (2026-12-05) : le pont n'était pas centré sur le ruisseau (1,5 case de bois d'un côté, 2,6 de l'autre).
# Règle pour TOUS les ponts : il dépasse de l'eau d'autant à gauche qu'à droite (exactement autant).
func test_ponts_centres_sur_l_eau() -> void:
	for chemin in CARTES_PONTS:
		var z: Zone = load(chemin).instantiate()
		lanceur.add_child(z)
		for p in z.get_children().filter(func(n): return n is Pont):
			var y: int = p.rangee - 2                                  # Une rangée d'eau juste au-dessus du pont.
			var eau := []
			for x in range(p.debut - 4, p.fin + 5):
				var c := Vector2i(x, y)
				var o = z.occupants.get(c)
				if o == z or (z.obstacles and z.obstacles.get_cell_source_id(c) != -1):
					eau.append(x)                                     # Case d'eau (bloquée par la carte elle-même).
			verifier(eau.size() > 0, "%s : pas d'eau trouvée au-dessus du pont" % chemin.get_file())
			if eau.size() > 0:
				var gauche: int = eau.min() - p.debut                  # Cases de bois avant l'eau...
				var droite: int = p.fin - eau.max()                    # ... et après.
				verifier(gauche == droite, "%s : pont pas centré sur l'eau (%d case(s) à gauche, %d à droite)" % [chemin.get_file(), gauche, droite])
		z.free()
