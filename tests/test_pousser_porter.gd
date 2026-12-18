# test_pousser_porter.gd : POUSSER et PORTER (objet_mobile.gd, bouton_sol.gd, pousser_porter.gd, bac_a_sable_pousser.gd).
# On vérifie : une caisse glisse d'une case après un court effort, seulement si la case d'arrivée est libre
# (mur, autre objet, villageois, eau, sortie = refus) ; le rocher est « trop lourd » ; on soulève et on pose un objet ;
# poser est refusé sur une case prise ; porte et villageois sont refusés en portant ; on marche plus lentement en portant ;
# le bouton au sol (seule une caisse l'enfonce) ouvre la barrière ; le bac à sable est relié au village d'essai.

extends TestBase

const IMAGE := 1.0 / 60.0           # La durée d'une image (60 images par seconde).
const DOSSIER_HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"   # Un dessin simple pour le héros.


# Un héros sur une carte de test, à cette case, tourné dans cette direction.
func _heros(zone: Zone, c: Vector2i, regard := Vector2i.RIGHT) -> Heros:
	var h := ajouter(zone, Heros.new(), c, DOSSIER_HEROS) as Heros   # (sans traitement automatique : on fait avancer le temps)
	h.regard = regard
	return h


# Fait avancer le jeu de « secondes » : le héros et les objets donnés, image par image.
func _attendre(h: Heros, secondes: float, objets: Array = []) -> void:
	var t := 0.0
	while t < secondes:
		h._process(IMAGE)                                         # Le héros (et son geste, son effort)...
		for o in objets:
			o.avancer_glisse(IMAGE)                               # ... et la glissade des objets.
		t += IMAGE


# Relâche toutes les touches utilisées (pour ne pas gêner les autres tests).
func _relacher_touches() -> void:
	for action in ["haut", "bas", "gauche", "droite", "courir", "agripper"]:
		Input.action_release(action)


# ------------------------------------------------------------------ POUSSER

# Case libre : après l'effort, la caisse glisse d'UNE case, et le héros la suit dans la case libérée.
func test_caisse_glisse_si_case_libre() -> void:
	var zone := creer_zone(12, 8)
	var h := _heros(zone, Vector2i(3, 3))
	var caisse := ObjetMobile.poser_mobile(zone, "caisse", Vector2i(4, 3), "caisse")
	Input.action_press("droite")
	_attendre(h, PousserPorter.DELAI_POUSSEE * 0.6, [caisse])     # Un effort trop court...
	egal(caisse.case_objet(), Vector2i(4, 3), "Effort trop court : la caisse ne bouge pas encore")
	verifier(not h.en_mouvement, "Pendant l'effort, le héros reste sur place")
	_attendre(h, PousserPorter.DELAI_POUSSEE * 0.6, [caisse])     # ... puis assez long.
	verifier(caisse.en_glisse or caisse.case_objet() == Vector2i(5, 3), "Après l'effort, la caisse doit glisser")
	egal(zone.occupants.get(Vector2i(5, 3)), caisse, "La case d'arrivée est réservée par la caisse dès le départ")
	Input.action_release("droite")
	_attendre(h, 1.0, [caisse])                                   # La glissade se termine.
	egal(caisse.case_objet(), Vector2i(5, 3), "La caisse a glissé d'UNE case")
	egal(caisse.position, Vector2(5 * 32, 4 * 32), "La caisse est pile sur sa case")
	egal(h.case, Vector2i(4, 3), "Le héros a suivi la caisse d'une case")
	verifier(not zone.occupants.has(Vector2i(3, 3)), "L'ancienne case du héros est libre")
	_relacher_touches()


# Chaque obstacle derrière la caisse la bloque : mur, autre objet, villageois, eau, sortie, bord de la carte.
func test_caisse_bloquee() -> void:
	var cas := ["mur", "objet", "villageois", "eau", "sortie", "bord"]
	for quoi in cas:
		var zone := creer_zone(12, 8, [Vector2i(5, 3)] if quoi == "mur" else [])
		var depart := Vector2i(3, 3)
		var c_caisse := Vector2i(4, 3)
		if quoi == "bord":                                        # Au bord de la carte : la caisse est contre le bord droit.
			depart = Vector2i(10, 3)
			c_caisse = Vector2i(11, 3)
		var h := _heros(zone, depart)
		var caisse := ObjetMobile.poser_mobile(zone, "caisse", c_caisse, "caisse")
		match quoi:
			"objet":
				Decor.poser(zone, "tonneau", Vector2i(5, 3))      # Un tonneau derrière.
			"villageois":
				var p := Pnj.new()                                # Un villageois derrière.
				p.se_promene = false
				ajouter(zone, p, Vector2i(5, 3))
			"eau":
				zone.occuper(Vector2i(5, 3), zone)                # L'eau : la carte occupe la case (comme dans les vraies cartes).
			"sortie":
				var s := Sortie.new()                             # Une sortie derrière.
				s.cases = Rect2i(5, 3, 1, 1)
				zone.add_child(s)
		Input.action_press("droite")
		_attendre(h, 1.0, [caisse])
		Input.action_release("droite")
		_attendre(h, 0.6, [caisse])
		egal(caisse.case_objet(), c_caisse, "Obstacle « %s » derrière : la caisse ne doit pas bouger" % quoi)
		egal(h.case, depart, "Obstacle « %s » : le héros ne doit pas avancer" % quoi)
		egal(zone.occupants.get(c_caisse), caisse, "Obstacle « %s » : la caisse occupe toujours sa case" % quoi)
		zone.free()
	_relacher_touches()


# Le gros rocher ne bouge pas : « Trop lourd… » (une seule fois par effort).
func test_rocher_trop_lourd() -> void:
	var zone := creer_zone(12, 8)
	var h := _heros(zone, Vector2i(3, 3))
	var rocher := ObjetMobile.poser_mobile(zone, "rocher", Vector2i(4, 3), "lourd")
	Input.action_press("droite")
	_attendre(h, 1.5, [rocher])
	Input.action_release("droite")
	egal(rocher.case_objet(), Vector2i(4, 3), "Le rocher lourd ne doit pas bouger")
	egal(h.case, Vector2i(3, 3), "Le héros reste devant le rocher")
	egal(h.pousser_porter.dernier_message, PousserPorter.MESSAGE_LOURD, "Le message « Trop lourd… » doit apparaître")
	verifier(not rocher.glisser(Vector2i.RIGHT), "glisser() doit refuser un objet lourd")
	_relacher_touches()


# Rapport du 08/12 : épuisé, le héros poussait quand même. Maintenant : « Trop fatigué… », la caisse ne bouge pas ;
# une fois la jauge remontée au tiers, il pousse de nouveau.
func test_fatigue_empeche_de_pousser() -> void:
	var zone := creer_zone(12, 8)
	var h := _heros(zone, Vector2i(3, 3))
	var caisse := ObjetMobile.poser_mobile(zone, "caisse", Vector2i(4, 3), "caisse")
	h.endurance.valeur = 0.0                                      # Jauge vide :
	h.endurance.epuise = true
	Input.action_press("droite")
	_attendre(h, 1.0, [caisse])
	Input.action_release("droite")
	egal(caisse.case_objet(), Vector2i(4, 3), "Épuisé : la caisse ne doit pas bouger")
	egal(h.case, Vector2i(3, 3), "Épuisé : le héros reste devant la caisse")
	egal(h.pousser_porter.dernier_message, PousserPorter.MESSAGE_FATIGUE, "Le message « Trop fatigué… » doit apparaître")
	h.endurance.remplir()                                         # Reposé :
	Input.action_press("droite")
	_attendre(h, 1.0, [caisse])
	Input.action_release("droite")
	_attendre(h, 0.6, [caisse])
	verifier(caisse.case_objet().x > 4, "Reposé : la caisse glisse de nouveau")
	_relacher_touches()


# Simule un appui bref sur une touche d'action (ex : F pour agripper / lâcher), sans la maintenir.
func _appuyer_action(h: Heros, nom_action: String) -> void:
	var ev := InputEventAction.new()                               # Un appui simple, vite relâché.
	ev.action = nom_action
	ev.pressed = true
	h._unhandled_input(ev)


# Décision du 08/12 + correction : TIRER. Un appui sur F face à la caisse l'agrippe + flèche opposée :
# le héros recule d'une case (toujours tourné vers elle, sans passer à travers) et la caisse le suit.
# Mur derrière le héros, ou héros épuisé : rien ne bouge.
func test_tirer_une_caisse() -> void:
	for cas in ["libre", "mur", "epuise"]:
		var zone := creer_zone(12, 8, [Vector2i(2, 3)] if cas == "mur" else [])
		var h := _heros(zone, Vector2i(3, 3), Vector2i.RIGHT)
		var caisse := ObjetMobile.poser_mobile(zone, "caisse", Vector2i(4, 3), "caisse")
		if cas == "epuise":
			h.endurance.valeur = 0.0
			h.endurance.epuise = true
		_appuyer_action(h, "agripper")                            # Un seul appui sur F (sans le tenir).
		Input.action_press("gauche")                              # On tire vers la gauche (la caisse est à droite).
		_attendre(h, PousserPorter.DELAI_POUSSEE + 0.15, [caisse])
		if cas == "libre":
			verifier(h.en_mouvement, "Tirer : le héros doit être en train de reculer")
			verifier(h.position.x < Personnage.centre(Vector2i(3, 3)).x, "Tirer : pendant le mouvement, le héros recule à gauche (pas dans la caisse)")
			egal(h.regard, Vector2i.RIGHT, "Tirer : pendant le mouvement, le héros garde le regard vers la caisse")
		Input.action_release("gauche")
		_attendre(h, 1.0, [caisse])
		if cas == "libre":
			egal(h.case, Vector2i(2, 3), "Tirer : le héros recule d'une case")
			egal(caisse.case_objet(), Vector2i(3, 3), "Tirer : la caisse prend la case du héros")
			egal(h.regard, Vector2i.RIGHT, "Tirer : le héros reste tourné vers la caisse")
			egal(zone.occupants.get(Vector2i(3, 3)), caisse, "Tirer : la case de la caisse est bien prise par elle")
		elif cas == "mur":
			egal(h.case, Vector2i(3, 3), "Tirer (mur) : le héros ne doit pas bouger")
			egal(caisse.case_objet(), Vector2i(4, 3), "Tirer (mur) : la caisse ne doit pas bouger")
		else:
			verifier(not h.pousser_porter.est_agrippe(), "Tirer (epuise) : épuisé, il n'agrippe pas la caisse")
			egal(h.pousser_porter.dernier_message, PousserPorter.MESSAGE_FATIGUE, "Tirer (epuise) : message « Trop fatigué… »")
			egal(caisse.case_objet(), Vector2i(4, 3), "Tirer (epuise) : la caisse ne doit pas bouger")
		zone.free()
	_relacher_touches()


# Nouvel appui F : 1er appui agrippe (sans tenir F), 2e appui lâche ; lâche aussi si éloigné, changement de carte, menu ou fatigue.
func test_agripper_bascule_et_lacher_auto() -> void:
	var zone := creer_zone(12, 8)
	var h := _heros(zone, Vector2i(3, 3), Vector2i.RIGHT)
	var caisse := ObjetMobile.poser_mobile(zone, "caisse", Vector2i(4, 3), "caisse")
	_appuyer_action(h, "agripper")                                # 1er appui sur F : agrippe (sans maintenir).
	verifier(h.pousser_porter.est_agrippe(), "1er appui F : le héros agrippe la caisse")
	egal(h.pousser_porter.agrippe, caisse, "La caisse agrippée est retenue")
	egal(h.apparence.pose, "pousser", "Mains posées sur la caisse")
	Input.action_press("gauche")                                  # Sans tenir F, la flèche opposée tire.
	_attendre(h, PousserPorter.DELAI_POUSSEE + 0.6, [caisse])
	Input.action_release("gauche")
	egal(h.case, Vector2i(2, 3), "Sans tenir F : le héros a tiré la caisse d'une case")
	egal(caisse.case_objet(), Vector2i(3, 3), "Sans tenir F : la caisse a suivi")
	verifier(h.pousser_porter.est_agrippe(), "Après avoir tiré, il garde la prise tant qu'il n'a pas rappuyé sur F")
	_appuyer_action(h, "agripper")                                # 2e appui sur F : lâche.
	verifier(not h.pousser_porter.est_agrippe(), "2e appui F : le héros lâche la caisse")
	egal(h.apparence.pose, "", "2e appui F : les bras reviennent le long du corps")
	Input.action_press("gauche")                                  # Il peut maintenant repartir seul.
	_attendre(h, 0.15, [caisse])
	Input.action_release("gauche")
	_attendre(h, 0.3, [caisse])
	egal(h.case, Vector2i(1, 3), "Une fois lâchée, le héros marche normalement sans la caisse")
	egal(caisse.case_objet(), Vector2i(3, 3), "La caisse reste à sa place")
	# Lâche si le héros s'éloigne :
	var h2 := _heros(zone, Vector2i(7, 3), Vector2i.RIGHT)
	var caisse2 := ObjetMobile.poser_mobile(zone, "caisse", Vector2i(8, 3), "caisse")
	_appuyer_action(h2, "agripper")
	verifier(h2.pousser_porter.est_agrippe(), "Agrippe la 2e caisse")
	h2.tenter_pas(Vector2i.UP)                                    # Le héros s'éloigne (un pas ailleurs).
	_attendre(h2, 0.4, [caisse2])
	verifier(not h2.pousser_porter.est_agrippe(), "Si le héros s'éloigne, il lâche la caisse")
	egal(h2.apparence.pose, "", "Éloigné : les bras reviennent")
	# Lâche si l'endurance est épuisée : il garde la prise sans pouvoir tirer (« Trop fatigué… »).
	var h3 := _heros(zone, Vector2i(7, 5), Vector2i.RIGHT)
	var caisse3 := ObjetMobile.poser_mobile(zone, "caisse", Vector2i(8, 5), "caisse")
	_appuyer_action(h3, "agripper")
	verifier(h3.pousser_porter.est_agrippe(), "Agrippe avant fatigue")
	h3.endurance.valeur = 1.0                                     # Presque épuisé...
	Input.action_press("gauche")                                  # ... il force pour tirer : la jauge se vide.
	_attendre(h3, 0.2, [caisse3])
	Input.action_release("gauche")
	verifier(h3.endurance.epuise, "L'endurance vient de tomber à zéro")
	egal(h3.case, Vector2i(7, 5), "Endurance épuisée : le héros ne recule pas")
	egal(caisse3.case_objet(), Vector2i(8, 5), "Endurance épuisée : la caisse ne bouge pas")
	egal(h3.pousser_porter.dernier_message, PousserPorter.MESSAGE_FATIGUE, "Endurance épuisée : message « Trop fatigué… »")
	# Lâche avec une flèche de côté (et marche dans ce sens) :
	var h5 := _heros(zone, Vector2i(3, 6), Vector2i.RIGHT)
	var caisse5 := ObjetMobile.poser_mobile(zone, "caisse", Vector2i(4, 6), "caisse")
	_appuyer_action(h5, "agripper")
	verifier(h5.pousser_porter.est_agrippe(), "Agrippe avant flèche de côté")
	Input.action_press("bas")                                     # Flèche de côté : il lâche et marche en bas.
	_attendre(h5, 0.4, [caisse5])
	Input.action_release("bas")
	_attendre(h5, 0.3, [caisse5])
	verifier(not h5.pousser_porter.est_agrippe(), "Flèche de côté : il lâche la caisse")
	egal(h5.apparence.pose, "", "Flèche de côté : les bras reviennent")
	egal(h5.case, Vector2i(3, 7), "Flèche de côté : le héros marche sur le côté")
	# Lâche s'il n'y a plus de caisse devant :
	var h6 := _heros(zone, Vector2i(1, 5), Vector2i.RIGHT)
	var caisse6 := ObjetMobile.poser_mobile(zone, "caisse", Vector2i(2, 5), "caisse")
	_appuyer_action(h6, "agripper")
	verifier(h6.pousser_porter.est_agrippe(), "Agrippe avant disparition de la caisse")
	caisse6.quitter_le_sol()                                      # Plus de caisse devant.
	caisse6.free()
	_attendre(h6, IMAGE * 2)
	verifier(not h6.pousser_porter.est_agrippe(), "Plus de caisse devant : il lâche")
	egal(h6.apparence.pose, "", "Plus de caisse devant : les bras reviennent")
	# Agrippé + flèche vers la caisse = il la pousse (et reste agrippé) :
	var h7 := _heros(zone, Vector2i(1, 1), Vector2i.RIGHT)
	var caisse7 := ObjetMobile.poser_mobile(zone, "caisse", Vector2i(2, 1), "caisse")
	_appuyer_action(h7, "agripper")
	Input.action_press("droite")                                  # Flèche vers la caisse.
	_attendre(h7, PousserPorter.DELAI_POUSSEE + 0.6, [caisse7])
	Input.action_release("droite")
	egal(caisse7.case_objet(), Vector2i(3, 1), "Agrippé + flèche vers la caisse : la caisse avance")
	egal(h7.case, Vector2i(2, 1), "Agrippé + flèche vers la caisse : le héros suit")
	verifier(h7.pousser_porter.est_agrippe(), "Après avoir poussé en tenant F : il reste agrippé")
	# Lâche si changement de carte :
	var h4 := _heros(zone, Vector2i(7, 7), Vector2i.RIGHT)
	ObjetMobile.poser_mobile(zone, "caisse", Vector2i(8, 7), "caisse")
	_appuyer_action(h4, "agripper")
	verifier(h4.pousser_porter.est_agrippe(), "Agrippe avant changement de carte")
	h4.quitter_zone()
	verifier(not h4.pousser_porter.est_agrippe(), "Changement de carte : il lâche la caisse")
	h4.free()
	# Lâche si un menu s'ouvre :
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer("res://jeu/essai/bac_a_sable_pousser.tscn", Vector2i(11, 7), Vector2i.RIGHT, DOSSIER_HEROS)
	await arbre().process_frame
	_appuyer_action(monde.heros, "agripper")
	verifier(monde.heros.pousser_porter.est_agrippe(), "Agrippe dans le monde avant d'ouvrir le sac")
	_appuyer_action(monde.heros, "sac")                           # Ouvre le sac (menu).
	verifier(not monde.heros.pousser_porter.est_agrippe(), "Ouverture du sac : il lâche la caisse")
	var f := arbre().get_first_node_in_group("fenetre_inventaire") as FenetreInventaire
	if f:
		f.fermer()
	_relacher_touches()


# Tirer dans les 4 sens : à CHAQUE image, le héros regarde la caisse, garde la pose « pousser » et recule (jamais vers la caisse).
func test_tirer_dans_les_4_sens_regard_et_image() -> void:
	var essais := [
		[Vector2i.LEFT, "gauche"],
		[Vector2i.RIGHT, "droite"],
		[Vector2i.UP, "haut"],
		[Vector2i.DOWN, "bas"],
	]
	for essai in essais:
		var sens: Vector2i = essai[0]
		var action: String = essai[1]
		var face := -sens                                         # Il regarde la caisse (à l'opposé du recul).
		var depart := Vector2i(5, 5)
		var zone := creer_zone(12, 12)
		var h := _heros(zone, depart, face)
		var caisse := ObjetMobile.poser_mobile(zone, "caisse", depart + face, "caisse")
		_appuyer_action(h, "agripper")                            # Un appui sur F : agrippe sans tenir.
		var ligne_attendue: int = Apparence.LIGNE_SELON_DIRECTION[face]
		var pos_depart := Personnage.centre(depart)
		var pos_arrivee := Personnage.centre(depart + sens)
		var proj_precedente := 0.0                                # Avancement le long de « sens » (doit rester >= 0 et monter).
		Input.action_press(action)
		var nb_images := int(ceil((PousserPorter.DELAI_POUSSEE + 0.65) / IMAGE))
		for i in nb_images:
			h._process(IMAGE)
			caisse.avancer_glisse(IMAGE)
			h.apparence._process(IMAGE)
			egal(h.regard, face, "Tirer %s (image %d) : le regard reste vers la caisse" % [action, i])
			egal(h.apparence.ligne, ligne_attendue, "Tirer %s (image %d) : le dessin regarde la caisse" % [action, i])
			egal(h.apparence.pose, "pousser", "Tirer %s (image %d) : la pose reste « pousser »" % [action, i])
			var ecart := h.position - pos_depart                  # Déplacement depuis le départ :
			var proj := ecart.dot(Vector2(sens))                  #   doit aller vers « sens » (jamais vers la caisse : < 0),
			var cote := absf(ecart.dot(Vector2(-sens.y, sens.x))) #   sans dévier sur le côté.
			verifier(proj >= -0.01 and proj <= 32.01, "Tirer %s (image %d) : le héros ne traverse pas la caisse (proj=%.2f)" % [action, i, proj])
			verifier(proj >= proj_precedente - 0.01, "Tirer %s (image %d) : le recul avance sans à-coup (%.2f < %.2f)" % [action, i, proj, proj_precedente])
			egal(cote, 0.0, "Tirer %s (image %d) : aligné sur la grille" % [action, i])
			proj_precedente = proj
			if h.case == depart + sens and not h.en_mouvement:
				Input.action_release(action)
		egal(h.case, depart + sens, "Tirer %s : le héros arrive une case en arrière" % action)
		egal(h.position, pos_arrivee, "Tirer %s : position exacte à l'arrivée" % action)
		egal(caisse.case_objet(), depart, "Tirer %s : la caisse arrive sur l'ancienne case du héros" % action)
		verifier(h.pousser_porter.est_agrippe(), "Tirer %s : il reste agrippé après le pas" % action)
		_relacher_touches()
		zone.free()


# Lâcher la touche avant la fin de l'effort remet l'effort à zéro (deux efforts courts ne font pas un long).
func test_effort_remis_a_zero() -> void:
	var zone := creer_zone(12, 8)
	var h := _heros(zone, Vector2i(3, 3))
	var caisse := ObjetMobile.poser_mobile(zone, "caisse", Vector2i(4, 3), "caisse")
	for i in 3:                                                   # Trois petits efforts, séparés par des pauses.
		Input.action_press("droite")
		_attendre(h, PousserPorter.DELAI_POUSSEE * 0.6, [caisse])
		Input.action_release("droite")
		_attendre(h, 0.1, [caisse])
	egal(caisse.case_objet(), Vector2i(4, 3), "Des efforts courts ne doivent pas pousser la caisse")
	egal(h.apparence.pose, "", "Touche lâchée : les bras reviennent (pose normale)")
	_relacher_touches()


# ------------------------------------------------------------------ PORTER

# E soulève le seau (il quitte sa case, monte au-dessus de la tête), E le pose devant (sa case est de nouveau prise).
func test_soulever_et_poser() -> void:
	var zone := creer_zone(12, 8)
	var h := _heros(zone, Vector2i(3, 3), Vector2i.DOWN)
	var seau := ObjetMobile.poser_mobile(zone, "seau", Vector2i(3, 4), "portable", "Seau")
	egal(h.verbe_action(h.cible_devant()), "Soulever", "Devant un objet portable, l'étiquette dit « Soulever »")
	verifier(h.interagir(), "E devant le seau doit agir")
	egal(h.pousser_porter.porte, seau, "Le héros porte le seau")
	verifier(zone.est_libre(Vector2i(3, 4)), "La case du seau est libre dès qu'on le soulève")
	verifier(h.bloque(), "Pendant le geste, le héros ne bouge pas")
	_attendre(h, PousserPorter.DUREE_GESTE + 0.1)
	verifier(not h.bloque(), "Après le geste, le héros peut bouger")
	egal(seau.get_parent(), h, "Le seau est dans les bras du héros")
	egal(seau.position, Vector2(-16, PousserPorter.HAUT_PORTE), "Le seau est au-dessus de la tête")
	egal(h.apparence.pose, "porter", "Les bras sont levés")
	h.regard = Vector2i.RIGHT                                     # Il se tourne vers la droite...
	verifier(h.pousser_porter.peut_poser(), "Case libre devant : on peut poser")
	verifier(h.interagir(), "E doit poser le seau")
	_attendre(h, PousserPorter.DUREE_GESTE + 0.1)
	egal(h.pousser_porter.porte, null, "Les mains sont libres")
	egal(seau.get_parent(), zone, "Le seau est de retour dans la carte")
	egal(seau.case_objet(), Vector2i(4, 3), "Le seau est posé sur la case devant le héros")
	egal(zone.occupants.get(Vector2i(4, 3)), seau, "La case du seau est de nouveau prise")
	egal(h.apparence.pose, "", "Les bras redescendent")


# Poser sur une case prise (mur, objet, eau, sortie) est refusé : on garde l'objet.
func test_poser_refuse_si_pas_de_place() -> void:
	var zone := creer_zone(12, 8, [Vector2i(4, 3)])               # Un mur à droite du héros.
	var h := _heros(zone, Vector2i(3, 3), Vector2i.DOWN)
	var seau := ObjetMobile.poser_mobile(zone, "seau", Vector2i(3, 4), "portable")
	h.interagir()
	_attendre(h, PousserPorter.DUREE_GESTE + 0.1)
	h.regard = Vector2i.RIGHT                                     # Face au mur.
	verifier(not h.pousser_porter.peut_poser(), "Face au mur : on ne peut pas poser")
	h.interagir()
	_attendre(h, PousserPorter.DUREE_GESTE + 0.1)
	egal(h.pousser_porter.porte, seau, "Face au mur : le héros garde le seau")
	egal(h.pousser_porter.dernier_message, PousserPorter.MESSAGE_PAS_DE_PLACE, "Message « Pas de place ici. »")


# En portant : pas de villageois, pas de porte (« Pose d'abord ce que tu portes. »), on garde l'objet.
func test_porte_et_villageois_refuses() -> void:
	var zone := creer_zone(16, 12)
	var maison := Maison.new()                                    # Une maison, porte fermée.
	maison.largeur = 3
	maison.porte_colonne = 1
	maison.porte_ouvrable = false
	maison.position = Vector2(8, 6) * Personnage.TAILLE_CASE
	zone.add_child(maison)
	var porte := maison.case_de_la_porte()
	var h := _heros(zone, porte + Vector2i(0, 2), Vector2i.UP)    # Deux cases sous la porte, regard vers le haut.
	var seau := ObjetMobile.poser_mobile(zone, "seau", porte + Vector2i(0, 1), "portable")
	h.interagir()                                                 # Il soulève le seau (juste devant).
	_attendre(h, PousserPorter.DUREE_GESTE + 0.1)
	Input.action_press("haut")                                    # Il avance d'une case : face à la porte.
	_attendre(h, 0.5)
	Input.action_release("haut")
	_attendre(h, 0.5)
	egal(h.case, porte + Vector2i(0, 1), "Le héros est devant la porte")
	h.pousser_porter.dernier_message = ""
	h.interagir()
	egal(h.pousser_porter.porte, seau, "Devant une porte : il garde le seau")
	egal(h.pousser_porter.dernier_message, PousserPorter.MESSAGE_REFUS, "Devant une porte : « Pose d'abord ce que tu portes. »")
	var p := Pnj.new()                                            # Un villageois à gauche du héros.
	p.se_promene = false
	ajouter(zone, p, h.case + Vector2i.LEFT)
	h.regard = Vector2i.LEFT
	h.pousser_porter.dernier_message = ""
	verifier(not h.pousser_porter.peut_poser(), "Devant un villageois : on ne pose pas")
	h.interagir()
	egal(h.pousser_porter.porte, seau, "Devant un villageois : il garde le seau")
	egal(h.pousser_porter.dernier_message, PousserPorter.MESSAGE_REFUS, "Devant un villageois : « Pose d'abord ce que tu portes. »")
	_relacher_touches()


# En portant : marche plus lente, et la touche « courir » ne fait rien.
func test_vitesse_reduite_en_portant() -> void:
	var zone := creer_zone(20, 8)
	var h := _heros(zone, Vector2i(3, 3), Vector2i.DOWN)
	ObjetMobile.poser_mobile(zone, "sac", Vector2i(3, 4), "portable")
	h.regard = Vector2i.RIGHT                                     # (déjà tourné : sinon il se tourne d'abord, ticket #15)
	Input.action_press("courir")
	Input.action_press("droite")
	h._process(IMAGE)
	egal(h.vitesse, Heros.VITESSE_COURSE, "Sans rien porter, on court")
	Input.action_release("droite")
	_attendre(h, 0.5)
	h.regard = Vector2i.DOWN                                      # (de retour face à... rien : on recrée la situation)
	var sac := ObjetMobile.poser_mobile(zone, "sac", h.case + Vector2i.DOWN, "portable")
	h.interagir()
	_attendre(h, PousserPorter.DUREE_GESTE + 0.1)
	egal(h.pousser_porter.porte, sac, "Le héros porte le sac")
	h.regard = Vector2i.RIGHT
	Input.action_press("droite")
	h._process(IMAGE)
	egal(h.vitesse, PousserPorter.VITESSE_PORTE, "En portant : marche lente, même avec « courir »")
	verifier(PousserPorter.VITESSE_PORTE < Heros.VITESSE_MARCHE, "La marche en portant est plus lente que la marche normale")
	_relacher_touches()


# Changer de carte en portant : l'objet est rendu à sa carte (jamais emporté ailleurs).
func test_quitter_la_carte_rend_l_objet() -> void:
	var zone := creer_zone(12, 8)
	var h := _heros(zone, Vector2i(3, 3), Vector2i.DOWN)
	var seau := ObjetMobile.poser_mobile(zone, "seau", Vector2i(3, 4), "portable")
	h.interagir()
	_attendre(h, PousserPorter.DUREE_GESTE + 0.1)
	h.quitter_zone()
	egal(h.pousser_porter.porte, null, "Après le départ, les mains sont libres")
	egal(seau.get_parent(), zone, "Le seau est resté dans sa carte")
	egal(zone.occupants.get(Vector2i(3, 4)), seau, "Le seau est revenu à sa place")
	h.free()


# Partir PENDANT le geste « poser » vers la case d'origine : l'objet n'est jamais détruit (rapport Gemini du 08/12).
func test_partir_pendant_la_pose() -> void:
	var zone := creer_zone(12, 8)
	var h := _heros(zone, Vector2i(3, 3), Vector2i.DOWN)
	var seau := ObjetMobile.poser_mobile(zone, "seau", Vector2i(3, 4), "portable")
	h.interagir()                                                 # Il soulève le seau...
	_attendre(h, PousserPorter.DUREE_GESTE + 0.1)
	h.interagir()                                                 # ... et commence à le reposer au même endroit (case d'origine).
	_attendre(h, PousserPorter.DUREE_GESTE * 0.4)
	h.quitter_zone()                                              # Il part au milieu du geste.
	verifier(is_instance_valid(seau) and not seau.is_queued_for_deletion(), "Le seau n'est pas détruit")
	egal(seau.get_parent(), zone, "Le seau est posé dans sa carte")
	egal(zone.occupants.get(Vector2i(3, 4)), seau, "Le seau est sur sa case")
	h.free()


# Après avoir suivi une caisse, s'il tourne, il ne marche pas bras tendus ; un dialogue arrête l'effort.
func test_bras_normaux_apres_une_poussee() -> void:
	var zone := creer_zone(12, 8)
	var h := _heros(zone, Vector2i(3, 3))
	var caisse := ObjetMobile.poser_mobile(zone, "caisse", Vector2i(4, 3), "caisse")
	Input.action_press("droite")
	_attendre(h, PousserPorter.DELAI_POUSSEE + 0.05, [caisse])    # La caisse part, le héros la suit...
	Input.action_release("droite")
	Input.action_press("bas")                                     # ... et il tourne vers le bas pendant ce pas.
	_attendre(h, 0.6, [caisse])
	verifier(h.apparence.pose != "pousser", "En repartant vers le bas, les bras ne sont plus tendus")
	_relacher_touches()
	var h2 := _heros(zone, Vector2i(8, 6))                        # Un effort contre une caisse...
	var caisse2 := ObjetMobile.poser_mobile(zone, "caisse", Vector2i(9, 6), "caisse")
	Input.action_press("droite")
	_attendre(h2, PousserPorter.DELAI_POUSSEE * 0.5, [caisse2])
	egal(h2.apparence.pose, "pousser", "Pendant l'effort : bras tendus")
	h2.pousser_porter.geste = "soulever"                          # ... puis le héros est bloqué (comme un dialogue) :
	h2.pousser_porter.porte = null                                #   (geste sans objet : avancer() n'y touche pas)
	_attendre(h2, IMAGE * 2)
	h2.pousser_porter.geste = ""
	egal(h2.pousser_porter.direction_poussee, Vector2i.ZERO, "Bloqué : l'effort est remis à zéro")
	_relacher_touches()


# Une caisse ne peut pas être POSÉE (par une carte) dans l'eau, un mur, une sortie ou hors de la carte.
func test_poser_mobile_refuse_les_mauvaises_cases() -> void:
	var zone := creer_zone(12, 8)
	verifier(ObjetMobile.poser_mobile(zone, "caisse", Vector2i(30, 30), "caisse") == null, "Hors de la carte : refusé")
	var s := Sortie.new()                                         # Une sortie sur la case (5, 5)...
	s.cases = Rect2i(5, 5, 1, 1)
	zone.add_child(s)
	verifier(ObjetMobile.poser_mobile(zone, "caisse", Vector2i(5, 5), "caisse") == null, "Sur une sortie : refusé")
	verifier(ObjetMobile.poser_mobile(zone, "caisse", Vector2i(2, 2), "caisse") != null, "Case libre : accepté")
	verifier(ObjetMobile.poser_mobile(zone, "caisse", Vector2i(2, 2), "caisse") == null, "Case déjà prise : refusé")


# Rapport du 08/12 (image « marche_sur_l_eau ») : une caisse poussée au BORD de la mare paraissait flotter.
# Ticket #37 (15/12) : le héros marchait sur la pointe de la mare (case à 1 seul coin d'eau). Toute case qui montre de l'eau est bloquée,
# donc ni héros ni objet n'y va ; et les caisses posées au départ (dont celle en (11, 16)) restent sur de l'herbe.
func test_jamais_un_objet_sur_l_eau() -> void:
	var carte = load("res://jeu/essai/bac_a_sable_pousser.tscn").instantiate()
	lanceur.add_child(carte)
	var eau: TileMapLayer = carte.get_node("Eau")
	var cases_eau := 0                                            # Les cases qui montrent de l'eau.
	for c in eau.get_used_cells():                                # Chaque case qui montre de l'eau :
		cases_eau += 1
		verifier(not carte.est_libre(c), "Case %s (de l'eau, même un seul coin) : le héros peut y marcher" % c)
		verifier(not ObjetMobile.case_libre_pour_objet(carte, c), "Case %s (de l'eau) : un objet peut y arriver" % c)
	verifier(cases_eau > 0, "La mare est vide (le test ne vérifie plus rien)")
	verifier(carte.caisses.size() == 5, "Une caisse de départ est refusée (posée sur l'eau ?) : %d sur 5" % carte.caisses.size())
	carte.free()


# Le look du créateur : en portant ou en poussant, le corps masculin devient « sans bras » ;
# en portant, 2 calques de bras s'ajoutent ; en poussant, 1 calque (avant-bras) ; tout revient comme avant ensuite.
func test_poses_du_look_du_createur() -> void:
	var zone := creer_zone(12, 8)
	var h := Heros.new()
	h.look = ApparenceHeros.par_defaut()                          # Le héros par défaut (corps masculin).
	h.position = Vector2(3, 3) * 32
	zone.add_child(h)
	h.set_process(false)
	var a := h.apparence
	var nombre := a.calques.size()
	var corps := a.calque_corps.texture
	a.changer_pose("porter")
	egal(a.calques.size(), nombre + 2, "Porter : 2 calques de bras en plus")
	verifier(a.calque_corps.texture != corps, "Porter : le corps devient « sans bras »")
	verifier(a.calques_pose[0].material == a.calque_corps.material, "Les bras ont la même peau que le corps")
	egal(a.calques.find(a.calques_pose[0]), a.calques.find(a.calque_corps) - 1, "Les bras de côté sont juste SOUS le corps")
	a.changer_pose("pousser")
	egal(a.calques.size(), nombre + 1, "Pousser : 1 calque de bras en plus")
	verifier(a.calque_corps.texture != corps, "Pousser : le corps devient « sans bras »")   # Même retrait des bras qu'en portant.
	a.changer_pose("")
	egal(a.calques.size(), nombre, "Pose normale : plus de calques en plus")
	egal(a.calque_corps.texture, corps, "Pose normale : le corps d'origine")


# ------------------------------------------------------------------ LE BOUTON AU SOL ET LE BAC À SABLE

# Le bouton : un objet portable ne l'enfonce pas ; la caisse de l'énigme, poussée dessus, l'enfonce et ouvre la barrière.
func test_enigme_du_bac_a_sable() -> void:
	var carte = load("res://jeu/essai/bac_a_sable_pousser.tscn").instantiate()
	lanceur.add_child(carte)
	verifier(carte.barriere != null, "La barrière de l'enclos est posée")
	var passage: Vector2i = carte.barriere.case_ancrage() + Vector2i(1, 0)   # Le milieu du portail (le passage).
	verifier(not carte.est_libre(passage), "Avant le bouton, le passage de la barrière est BLOQUÉ (rapport Gemini du 08/12)")
	carte.barriere.maj_battant(carte.barriere.global_position + Vector2(48, 20))   # Le héros arrive tout contre le portail...
	verifier(not carte.barriere.battant_ouvert, "Avant le bouton, le battant ne s'ouvre pas tout seul")
	verifier(not carte.bouton.enfonce, "Au départ, le bouton n'est pas enfoncé")
	var seau: ObjetMobile = carte.portables[0]                    # Un seau posé sur le bouton : trop léger.
	seau.quitter_le_sol()
	seau.revenir_au_sol(carte, carte.CASE_BOUTON)
	verifier(not carte.bouton.enfonce, "Un seau ne doit pas enfoncer le bouton")
	seau.quitter_le_sol()
	seau.revenir_au_sol(carte, Vector2i(5, 14))
	var caisse: ObjetMobile = carte.caisses[carte.caisses.size() - 1]   # La caisse de l'énigme...
	egal(caisse.case_objet(), carte.CASE_CAISSE_ENIGME, "La caisse de l'énigme est à sa place")
	for sens in [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.UP, Vector2i.UP]:   # ... 2 cases à droite, 2 vers le haut.
		verifier(caisse.glisser(sens), "La caisse doit pouvoir glisser vers %s" % str(sens))
		caisse.avancer_glisse(1.0)
	egal(caisse.case_objet(), carte.CASE_BOUTON, "La caisse est sur le bouton")
	verifier(carte.bouton.enfonce, "La caisse enfonce le bouton")
	verifier(not carte.barriere.verrouille, "Le bouton déverrouille la barrière")
	verifier(carte.rune_barriere != null and carte.rune_barriere.allumee, "La rune de la barrière s'allume quand elle s'ouvre")
	verifier(not carte.barriere.est_interactif(), "Une fois ouverte, la barrière n'affiche plus le message « Fermé »")
	verifier(carte.est_libre(passage), "Après le bouton, le passage est libre (et la clôture n'a pas de trou)")
	verifier(not carte.est_libre(passage + Vector2i.LEFT) and not carte.est_libre(passage + Vector2i.RIGHT), "Les poteaux du portail bloquent toujours")


# E devant la barrière fermée affiche le message explicatif, et la rune s'allume quand le bouton l'ouvre.
func test_barriere_fermee_message_et_rune() -> void:
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer("res://jeu/essai/bac_a_sable_pousser.tscn", Vector2i(25, 8), Vector2i.UP, DOSSIER_HEROS)
	await arbre().process_frame
	var carte = monde.zone
	var h := monde.heros
	verifier(carte.rune_barriere != null and not carte.rune_barriere.allumee, "Au départ, la rune sur la barrière est éteinte")
	egal(h.cible_devant(), carte.barriere, "Devant la barrière fermée, le héros la cible")
	verifier(h.interagir(), "E devant la barrière fermée doit déclencher une interaction")
	verifier(monde.dialogue.ouverte, "E devant la barrière fermée doit ouvrir le message")
	egal(monde.dialogue.texte.text, carte.MESSAGE_BARRIERE_FERMEE, "Le message doit expliquer la rune et le bouton au sol")
	monde.dialogue.avancer()                                     # Ferme le message.
	await arbre().process_frame
	var caisse: ObjetMobile = carte.caisses[carte.caisses.size() - 1]
	for sens in [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.UP, Vector2i.UP]:
		caisse.glisser(sens)
		caisse.avancer_glisse(1.0)
	verifier(carte.rune_barriere.allumee, "La rune sur la barrière s'allume dès que la barrière s'ouvre")
	egal(h.cible_devant(), null, "Une fois ouverte, E devant la barrière n'affiche plus de message")


# Le bac à sable est relié au village d'essai (aller ET retour), et tout y est bien posé.
func test_bac_a_sable_relie_au_village() -> void:
	var village = load(VillageEssai.CHEMIN).instantiate()
	lanceur.add_child(village)
	var aller: Sortie = village.get_node_or_null("VersPousser")
	verifier(aller != null, "Le village d'essai a une sortie vers « Pousser et porter »")
	if aller:
		egal(aller.zone_cible, "res://jeu/essai/bac_a_sable_pousser.tscn", "La sortie mène au bac à sable")
	verifier(village.est_libre(VillageEssai.RETOUR_POUSSER), "La case de retour dans le village est libre")
	verifier(village.sortie_a(VillageEssai.RETOUR_POUSSER) == null, "La case de retour n'est pas sur une sortie")
	var carte = load("res://jeu/essai/bac_a_sable_pousser.tscn").instantiate()
	lanceur.add_child(carte)
	var retour: Sortie = carte.get_node_or_null("VersVillageEssai")
	verifier(retour != null and retour.cases.position.x == 0, "Le bac à sable a une sortie de retour à gauche")
	verifier(carte.est_libre(carte.DEPART), "La case d'arrivée du bac à sable est libre")
	egal(carte.caisses.size(), 5, "5 caisses")
	egal(carte.portables.size(), 3, "3 objets portables")
	for o in carte.caisses + carte.portables:
		verifier(o != null, "Chaque objet mobile est bien posé (aucun sur un autre)")
	verifier(carte.rocher != null and carte.rocher.lourd(), "Le gros rocher est posé, et lourd")
	verifier(carte.remise != null and carte.villageoise != null, "La porte et la villageoise sont là (refus en portant)")
	var aide := AideEssai.texte_pour(carte)                       # Le cadre d'aide commun des bacs à sable :
	verifier(aide.contains("pousser et porter") and aide.contains("R : remettre") and aide.contains("agripper / lâcher") and aide.contains("soulever / poser"), "Le nom du lieu et l'aide des touches sont affichés (vu : %s)" % aide)


# Décision du 08/12 : la pierre à rune « Remettre » ramène la caisse de l'énigme à son départ (si sa place est libre).
func test_rune_remet_la_caisse() -> void:
	var carte = load("res://jeu/essai/bac_a_sable_pousser.tscn").instantiate()
	lanceur.add_child(carte)
	var rune: RuneRemise = carte.rune_remise
	verifier(rune != null, "La pierre à rune n'est pas posée (place prise ?)")
	if rune == null:
		carte.free()
		return
	egal(rune.pierre.verbe_perso, "Remettre", "La pierre ne propose pas « [E] Remettre »")
	var caisse: ObjetMobile = rune.caisses[0][0]
	var depart: Vector2i = rune.caisses[0][1]
	egal(rune.remettre(), RuneRemise.MESSAGE_RIEN, "Rien n'a bougé : la rune doit le dire")
	verifier(caisse.glisser(Vector2i.RIGHT), "La caisse de l'énigme doit pouvoir glisser")
	for i in 60:
		caisse.avancer_glisse(1.0 / 60.0)
	egal(caisse.case_objet(), depart + Vector2i.RIGHT, "La caisse a glissé d'une case")
	carte.occuper(depart, carte)                                  # Quelque chose sur sa place de départ :
	egal(rune.remettre(), RuneRemise.MESSAGE_GENE, "Place prise : la rune doit dire que quelque chose gêne")
	egal(caisse.case_objet(), depart + Vector2i.RIGHT, "Place prise : la caisse ne bouge pas")
	carte.liberer(depart, carte)                                  # Place libre :
	egal(rune.remettre(), RuneRemise.MESSAGE_FAIT, "La rune doit remettre la caisse")
	egal(caisse.case_objet(), depart, "La caisse est revenue à son départ")
	egal(carte.occupants.get(depart), caisse, "Sa case de départ est de nouveau prise par elle")
	verifier(not carte.occupants.has(depart + Vector2i.RIGHT), "L'ancienne case de la caisse est libre")
	carte.free()


# Rapport de Yanis (point 13) et #39 : en portant ou en poussant un objet, aucun look (hero1, corps féminin, manches longues)
# ne doit montrer 4 mains (bras normaux + bras de pose) : seuls les bras de la pose sont visibles.
func test_porter_sans_quatre_mains_tous_looks() -> void:
	var zone := creer_zone(12, 8)                                 # Carte simple de test.
	var sans_bras := (load(Apparence.DOSSIER_POSES + "walk without arms.png") as Texture2D).get_image()
	# 1) Dessin de base (dossier hero1/standard, sans look du créateur) :
	var h_base := _heros(zone, Vector2i(3, 3), Vector2i.DOWN)
	h_base.set_process(false)
	var a_base := h_base.apparence
	verifier(a_base.calque_corps != null, "Le dessin de base doit repérer son calque du corps")
	var tex_base := a_base.calque_corps.texture                   # Texture d'origine (avec bras).
	# 2) Look du créateur avec corps féminin :
	var look_femme := ApparenceHeros.par_defaut()                 # Crée un look féminin...
	look_femme.changer("corps", 1)
	var h_femme := Heros.new()
	h_femme.look = look_femme
	h_femme.position = Vector2(5, 3) * 32
	zone.add_child(h_femme)
	h_femme.set_process(false)
	var a_femme := h_femme.apparence
	var tex_femme := a_femme.calque_corps.texture                 # Texture d'origine du corps féminin.
	# 3) Look du créateur avec manches longues (« Chemise ») :
	var look_chemise := ApparenceHeros.par_defaut()               # Crée un look avec chemise à manches longues...
	look_chemise.choix["haut"] = 5
	look_chemise.construire()
	var h_chemise := Heros.new()
	h_chemise.look = look_chemise
	h_chemise.position = Vector2(7, 3) * 32
	zone.add_child(h_chemise)
	h_chemise.set_process(false)
	var a_chemise := h_chemise.apparence
	var calque_chemise: Sprite2D = null
	for c in a_chemise.calques:
		if c.texture and "longsleeve" in c.texture.resource_path:
			calque_chemise = c
			break
	verifier(calque_chemise != null, "La chemise à manches longues doit être chargée")
	for cas in [["porter", 2], ["pousser", 1]]:                   # Vérifie les 3 looks pour « porter » et « pousser ».
		var nom_pose: String = cas[0]                             # Nom de la pose testée.
		var nb_calques: int = cas[1]                              # Nombre de calques de bras attendus (2 ou 1).
		a_base.changer_pose(nom_pose)                             # Passe le héros de base dans la pose.
		verifier(a_base.calque_corps.texture != tex_base, "En %s, le corps de base doit passer sans bras" % nom_pose)
		egal(a_base.calques_pose.size(), nb_calques, "En %s, le corps de base ajoute %d calque(s) de bras" % [nom_pose, nb_calques])
		verifier(a_base.calque_corps.material != null and a_base.calques_pose[0].material == a_base.calque_corps.material, "En %s, les bras du héros de base gardent sa couleur de peau" % nom_pose)
		a_base.changer_pose("")                                   # Retour à la normale :
		egal(a_base.calque_corps.texture, tex_base, "Après %s, le corps de base retrouve sa texture" % nom_pose)
		egal(a_base.calque_corps.material, null, "Après %s, le corps de base retrouve son matériau d'origine" % nom_pose)
		a_femme.changer_pose(nom_pose)                            # Passe le corps féminin dans la pose.
		verifier(a_femme.calque_corps.texture != tex_femme, "En %s, le corps féminin doit masquer ses bras pendants" % nom_pose)
		egal(a_femme.calques_pose.size(), nb_calques, "En %s, le corps féminin ajoute %d calque(s) de bras" % [nom_pose, nb_calques])
		var img_femme := a_femme.calque_corps.texture.get_image() # Vérifie qu'il ne reste aucune main pendante de face (col 0, ligne 2).
		var mains_restantes := 0
		for y in range(2 * 64 + 34, 2 * 64 + 49):                 # Hauteur des mains pendantes sur la vignette.
			for x in range(0, 64):                                # Largeur d'une vignette de face.
				if sans_bras.get_pixel(x, y).a < 0.1 and img_femme.get_pixel(x, y).a > 0.1:
					mains_restantes += 1
		egal(mains_restantes, 0, "En %s, aucune main pendante ne doit rester sur le corps féminin (%d px)" % [nom_pose, mains_restantes])
		a_femme.changer_pose("")                                  # Retour à la normale.
		egal(a_femme.calque_corps.texture, tex_femme, "Après %s, le corps féminin retrouve sa texture" % nom_pose)
		if calque_chemise:                                        # Vérifie les manches longues si le calque est présent.
			var tex_chemise := calque_chemise.texture             # Texture d'origine des manches longues.
			a_chemise.changer_pose(nom_pose)                      # Les manches pendantes doivent disparaître.
			verifier(calque_chemise.texture != tex_chemise, "En %s, les manches longues pendantes doivent être masquées" % nom_pose)
			var img_chemise := calque_chemise.texture.get_image() # Image sans manches pendantes.
			var manches_restantes := 0                            # Compteur de pixels de manches encore visibles.
			for y in range(2 * 64 + 34, 2 * 64 + 49):             # Hauteur des poignets pendants.
				for x in range(0, 64):                            # Largeur de la vignette de face.
					if sans_bras.get_pixel(x, y).a < 0.1 and img_chemise.get_pixel(x, y).a > 0.1:
						manches_restantes += 1
			egal(manches_restantes, 0, "Aucune manche pendante ne doit rester en %s (%d px)" % [nom_pose, manches_restantes])
			a_chemise.changer_pose("")                            # Retour à la normale.
			egal(calque_chemise.texture, tex_chemise, "Après %s, la chemise retrouve ses manches" % nom_pose)
	zone.free()                                                   # Libère la carte de test.


# #39 (vidéo du 16/12) : les habits ont un trou à la place du bras qui balance. En poussant ou en portant, de profil,
# la peau ne doit pas se voir à travers : à la hanche, chaque pixel du bras enlevé est couvert par un habit.
func test_habits_sans_trou_en_poussant() -> void:
	var a := Apparence.new()
	lanceur.add_child(a)
	a.charger_heros(ApparenceHeros.par_defaut())                  # T-shirt et pantalon.
	var trous_avant := _trous_a_la_hanche(a)
	verifier(trous_avant > 0, "Sans la pose, les habits ont bien des trous (sinon ce test ne prouve rien)")
	for nom_pose in ["pousser", "porter"]:
		a.changer_pose(nom_pose)
		egal(_trous_a_la_hanche(a), 0, "En %s, la peau se voit à travers les habits" % nom_pose)
		a.changer_pose("")
		egal(_trous_a_la_hanche(a), trous_avant, "Après %s, les habits retrouvent leur image" % nom_pose)
	a.queue_free()


# Combien de pixels du bras (de profil, à la taille) ne sont couverts par aucun habit.
func _trous_a_la_hanche(a: Apparence) -> int:
	var images: Array[Image] = []                                 # Les images des habits affichés.
	for c in a.calques:
		if c.visible and c != a.calque_corps and not c in a.calques_pose and c.texture.get_height() == 256:
			var img := c.texture.get_image()
			if img.is_compressed():
				img.decompress()
			images.append(img)
	var trous := 0
	for p in Apparence._pixels_du_bras():
		if p.y % 64 < 41 or p.y % 64 > 46:                        # Seulement la taille et la hanche.
			continue
		if not images.any(func(i: Image): return p.x < i.get_width() and i.get_pixelv(p).a > 0.1):
			trous += 1
	return trous


# Rapport du 18/12 (point 1) : si le héros est sur une berge de mare (1 coin d'eau : marchable pour lui,
# mais refusée aux caisses par case_libre_pour_objet), tirer ne doit pas le faire reculer seul.
func test_tirer_depuis_berge_de_mare() -> void:
	var zone := creer_zone(12, 8)
	var eau := TileMapLayer.new()                                 # Calque « Eau » simulé avec une tuile sur la case du héros.
	eau.name = "Eau"
	var ts := TileSet.new()
	ts.tile_size = Vector2i(32, 32)
	var src := TileSetAtlasSource.new()
	src.texture = ImageTexture.create_from_image(Image.create(32, 32, false, Image.FORMAT_RGBA8))
	src.texture_region_size = Vector2i(32, 32)
	src.create_tile(Vector2i.ZERO)
	ts.add_source(src)
	eau.tile_set = ts
	zone.add_child(eau)
	eau.set_cell(Vector2i(3, 3), 0, Vector2i.ZERO)                # La case (3, 3) est une berge de mare.
	var h := _heros(zone, Vector2i(3, 3), Vector2i.RIGHT)
	var caisse := ObjetMobile.poser_mobile(zone, "caisse", Vector2i(4, 3), "caisse")
	_appuyer_action(h, "agripper")                                # Le héros agrippe la caisse.
	Input.action_press("gauche")                                  # Il essaie de tirer vers la gauche.
	_attendre(h, PousserPorter.DELAI_POUSSEE + 0.5, [caisse])
	Input.action_release("gauche")
	_attendre(h, 0.2, [caisse])
	egal(h.case, Vector2i(3, 3), "Sur une berge de mare, le héros ne doit pas reculer seul")
	egal(caisse.case_objet(), Vector2i(4, 3), "Sur une berge de mare, la caisse ne bouge pas")
	verifier(h.pousser_porter.est_agrippe(), "Le héros garde la caisse agrippée")
	_relacher_touches()


# Rapport du 18/12 (point 2) : en posant vers le haut, l'objet ne passe derrière le héros (z_index = -1)
# qu'à mi-geste (t >= 0.5), pas dès le début (t = 0) quand il est encore au-dessus de la tête.
func test_poser_vers_le_haut_ordre_affichage() -> void:
	var zone := creer_zone(12, 8)
	var h := _heros(zone, Vector2i(3, 4), Vector2i.UP)
	var seau := ObjetMobile.poser_mobile(zone, "seau", Vector2i(3, 3), "portable", "Seau")
	verifier(h.interagir(), "Soulève le seau vers le haut")
	_attendre(h, PousserPorter.DUREE_GESTE + 0.05)                # Le seau est au-dessus de la tête.
	verifier(h.interagir(), "Commence à poser le seau vers le haut")
	_attendre(h, PousserPorter.DUREE_GESTE * 0.25)                # Avant la mi-geste (t < 0.5) :
	egal(seau.z_index, 0, "En début de pose vers le haut (t < 0.5), l'objet reste au premier plan")
	_attendre(h, PousserPorter.DUREE_GESTE * 0.35)                # Après la mi-geste (t >= 0.5) :
	egal(seau.z_index, -1, "À mi-geste de pose vers le haut (t >= 0.5), l'objet passe derrière le héros")
	_attendre(h, PousserPorter.DUREE_GESTE)


# Rapport du 18/12 (point 3) : en soulevant de profil (gauche/droite), l'objet arrive directement
# à sa place de portage (sans saut de 2 px à l'image suivant la fin du geste).
func test_soulever_lateral_sans_saut_2px() -> void:
	var zone := creer_zone(12, 8)
	var h := _heros(zone, Vector2i(3, 3), Vector2i.RIGHT)
	var seau := ObjetMobile.poser_mobile(zone, "seau", Vector2i(4, 3), "portable", "Seau")
	verifier(h.interagir(), "Soulève le seau de profil à droite")
	var pos_fin_geste := seau.position
	while h.pousser_porter.geste != "":                           # Avance jusqu'à l'image exacte de fin du geste.
		h._process(IMAGE)
		pos_fin_geste = seau.position
	h._process(IMAGE)                                             # Image suivante (place_portee).
	var pos_apres := seau.position
	egal(pos_fin_geste, Vector2(-16 + 2, PousserPorter.HAUT_PORTE), "En fin de soulèvement à droite, l'objet arrive à x = -14")
	egal(pos_fin_geste, pos_apres, "Aucun saut de 2 px entre la fin du soulèvement et place_portee()")
