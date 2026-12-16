# test_compagnon.gd : le système de COMPAGNONS (jeu/systemes/compagnon.gd), les dialogues de Lysa
# (jeu/dialogues/essai_compagnons.gd), le bac à sable (bac_a_sable_compagnons.gd) et le village d'essai.

extends TestBase

const BAC := "res://jeu/essai/bac_a_sable_compagnons.tscn"
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"
const LYSA := "res://assets/graphismes/lpc/personnages/pnj/lysa/standard"


# Remet à neuf l'état global partagé avant/après chaque test.
func _raz() -> void:
	Amitie.reinitialiser()                                             # Affinités et dialogues remis à zéro.
	Emotes.reinitialiser()                                             # Quêtes et marqueurs remis à neuf.
	Sac.reinitialiser()                                                # Sac vidé.


# Fait avancer manuellement le héros et Lysa (quand set_process(false) est utilisé).
func _simuler_pas(persos: Array, duree_sec: float, dt := 0.05) -> void:
	var etapes := ceili(duree_sec / dt)                               # Nombre d'images simulées.
	for _i in etapes:
		for p in persos:
			p._process(dt)


# Cherche la bulle d'émote active au-dessus d'un personnage ("" si aucune).
func _bulle(p: Node) -> String:
	for b in p.get_children():
		if b is BulleEmote and not b.is_queued_for_deletion():
			return b.symbole
	return ""


# 1. Lysa suit le héros, vient à côté de lui quand il s'arrête (choix C), et ne fuit pas quand il se tourne vers elle.
func test_suivi_et_arret() -> void:
	_raz()
	var z := creer_zone(16, 10)                                        # Carte libre de 16 x 10.
	var h := ajouter(z, Heros.new(), Vector2i(2, 5), HEROS) as Heros   # Héros en (2, 5).
	h.regard = Vector2i.RIGHT
	var lysa := ajouter(z, Compagnon.new(), Vector2i(1, 5), LYSA) as Compagnon   # Lysa juste derrière lui.
	for c in [Vector2i(3, 5), Vector2i(4, 5), Vector2i(5, 5), Vector2i(6, 5), Vector2i(7, 5)]:
		verifier(h.tenter_pas(Vector2i.RIGHT), "Le héros avance vers " + str(c))
		_simuler_pas([h, lysa], 0.35)                                  # Laisse le pas finir et Lysa suivre.
	_simuler_pas([h, lysa], 2.5)                                       # Laisse Lysa venir à côté du héros.
	egal(h.case, Vector2i(7, 5), "Le héros est arrivé en (7, 5)")
	var dist := Compagnon._distance_cases(lysa.case, h.case)
	egal(dist, 1, "Lysa vient juste à côté du héros (case = %s)" % lysa.case)
	egal(lysa.case.y, h.case.y, "À sa gauche ou à sa droite sur l'écran : elle ne cache pas le héros")
	egal(lysa.regard, h.case - lysa.case, "Lysa regarde le héros en arrivant")
	var sa_place := lysa.case                                          # Sa place à côté du héros.
	verifier(not lysa.en_mouvement, "Lysa s'arrête quand le héros s'arrête")
	h.regard = Vector2i.LEFT                                           # Le héros se tourne vers elle pour parler.
	_simuler_pas([h, lysa], 0.5)
	egal(lysa.case, sa_place, "Lysa ne bouge pas quand le héros se tourne")
	z.liberer(h.case, h)                                               # Le héros change de place d'un coup (6 cases plus loin).
	h.case = h.case + Vector2i(6, 0)
	h.case_visee = h.case
	h.position = Personnage.centre(h.case)
	z.occuper(h.case, h)
	_simuler_pas([h, lysa], 4.0)
	egal(Compagnon._distance_cases(lysa.case, h.case), 1, "Elle le rejoint même sans l'avoir vu marcher")
	z.free()
	_raz()


# 2. Lysa contourne un obstacle (mur / clôture) pour rejoindre le héros.
func test_contourne_obstacles() -> void:
	_raz()
	var mur: Array[Vector2i] = []                                      # Un mur vertical en x = 6 (y = 3..7).
	for y in range(3, 8):
		mur.append(Vector2i(6, y))
	var z := creer_zone(14, 11, mur)
	var h := ajouter(z, Heros.new(), Vector2i(8, 5), HEROS) as Heros   # Héros de l'autre côté du mur.
	h.regard = Vector2i.RIGHT
	var lysa := ajouter(z, Compagnon.new(), Vector2i(4, 5), LYSA) as Compagnon   # Lysa à gauche du mur.
	_simuler_pas([h, lysa], 4.0)                                       # Assez de temps pour contourner le mur.
	var dist := Compagnon._distance_cases(lysa.case, h.case)
	verifier(dist >= 1 and dist <= 2, "Lysa a contourné le mur et rejoint le héros (case = %s, dist = %d)" % [lysa.case, dist])
	verifier(lysa.case.x >= 7, "Lysa a bien passé de l'autre côté du mur")
	z.free()
	_raz()


# 3. Lysa revient près du héros si elle est trop loin ou complètement bloquée.
func test_revient_si_trop_loin_ou_bloquee() -> void:
	_raz()
	# Cas A : trop loin (> 10 cases).
	var z := creer_zone(24, 10)
	var h := ajouter(z, Heros.new(), Vector2i(18, 5), HEROS) as Heros
	h.regard = Vector2i.RIGHT
	var lysa := ajouter(z, Compagnon.new(), Vector2i(2, 5), LYSA) as Compagnon   # 16 cases d'écart.
	_simuler_pas([h, lysa], 0.2)
	var dist := Compagnon._distance_cases(lysa.case, h.case)
	verifier(dist <= Compagnon.DISTANCE_LIBRE, "Trop loin : Lysa revient aussitôt près du héros (dist = %d)" % dist)
	z.free()

	# Cas B : complètement bloquée par un mur sur toute la hauteur.
	var mur_complet: Array[Vector2i] = []
	for y in 10:
		mur_complet.append(Vector2i(6, y))
	var z2 := creer_zone(14, 10, mur_complet)
	var h2 := ajouter(z2, Heros.new(), Vector2i(9, 5), HEROS) as Heros
	h2.regard = Vector2i.RIGHT
	var lysa2 := ajouter(z2, Compagnon.new(), Vector2i(3, 5), LYSA) as Compagnon
	_simuler_pas([h2, lysa2], 1.5)                                     # Plus que DELAI_BLOQUE (1.0 s).
	var dist2 := Compagnon._distance_cases(lysa2.case, h2.case)
	verifier(dist2 <= 2 and lysa2.case.x > 6, "Bloquée sans chemin : Lysa rejoint le héros (case = %s)" % lysa2.case)
	z2.free()
	_raz()


# Le joueur garde une direction appuyée pendant « duree » secondes. Renvoie ce que Lysa a fait pendant ce temps.
func _marcher(h: Heros, lysa: Compagnon, action: String, duree: float) -> Dictionary:
	var vu := {"departs": 0, "images": 0, "en_file": 0, "loin": 0, "blocages": 0}   # Ce qu'on compte.
	var bougeait := lysa.en_mouvement                                  # Lysa marchait-elle à l'image d'avant ?
	Input.action_press(action)
	for _i in int(duree / 0.02):
		_simuler_pas([h, lysa], 0.02, 0.02)
		var ecart := lysa.case - h.case
		vu["images"] += 1
		vu["departs"] += int(lysa.en_mouvement and not bougeait)       # Elle repart.
		vu["en_file"] += int(ecart.x == 0 or ecart.y == 0)             # Elle est sur la même ligne que lui.
		vu["loin"] = maxi(vu["loin"], Compagnon._distance_cases(lysa.case, h.case))
		vu["blocages"] += int(not h.en_mouvement)                      # Le héros est arrêté malgré la touche.
		bougeait = lysa.en_mouvement
	Input.action_release(action)
	return vu


# 3 bis. Choix B : elle marche librement, un peu de côté, sans « petit train » et sans trembler (départs et arrêts à chaque pas).
func test_marche_libre_sans_petit_train() -> void:
	_raz()
	var z := creer_zone(40, 14)
	var h := ajouter(z, Heros.new(), Vector2i(3, 7), HEROS) as Heros
	var lysa := ajouter(z, Compagnon.new(), Vector2i(2, 7), LYSA) as Compagnon
	var vu := _marcher(h, lysa, "droite", 2.0)                         # Le départ : elle réagit avec un petit retard.
	verifier(vu["loin"] <= 6, "Au départ, elle le rattrape (%d cases au plus)" % vu["loin"])
	vu = _marcher(h, lysa, "droite", 5.0)                              # Puis une longue ligne droite.
	verifier(h.case.x > 25, "Le héros a bien avancé (case = %s)" % h.case)
	verifier(vu["en_file"] < vu["images"] * 0.4, "Elle ne reste pas en file derrière lui (%d images sur %d)" % [vu["en_file"], vu["images"]])
	verifier(vu["loin"] <= 4, "Elle reste à 2 ou 3 cases derrière, une de côté (%d cases au plus)" % vu["loin"])
	verifier(vu["departs"] <= 2, "Elle ne s'arrête pas à chaque pas (%d départs)" % vu["departs"])
	vu = _marcher(h, lysa, "haut", 1.0)                                # Un virage, puis demi-tour vers elle.
	vu = _marcher(h, lysa, "gauche", 5.0)
	verifier(vu["loin"] <= 6, "Après un demi-tour, elle reste avec lui (%d cases au plus)" % vu["loin"])
	z.free()
	_raz()


# 3 ter. Elle laisse passer le héros : il marche vers elle, ou il la pousse au fond d'un couloir sans issue.
func test_laisse_passer_le_heros() -> void:
	_raz()
	for essai in 10:                                                   # (Plusieurs fois : elle choisit son côté au hasard.)
		var z := creer_zone(20, 9)
		var h := ajouter(z, Heros.new(), Vector2i(3, 4), HEROS) as Heros
		var lysa := ajouter(z, Compagnon.new(), Vector2i(6, 4), LYSA) as Compagnon   # Elle est sur sa route.
		_marcher(h, lysa, "droite", 2.0)
		verifier(h.case.x >= 9, "Le héros passe sans être arrêté (case = %s)" % h.case)
		z.free()
	var murs: Array[Vector2i] = []                                     # Un couloir d'une case, fermé à droite.
	for x in range(0, 9):
		murs.append_array([Vector2i(x, 3), Vector2i(x, 5)])
	murs.append(Vector2i(8, 4))
	var z2 := creer_zone(12, 9, murs)
	var h2 := ajouter(z2, Heros.new(), Vector2i(5, 4), HEROS) as Heros
	var lysa2 := ajouter(z2, Compagnon.new(), Vector2i(6, 4), LYSA) as Compagnon
	_marcher(h2, lysa2, "droite", 3.0)
	egal(h2.case, Vector2i(7, 4), "Le héros arrive au fond du couloir")
	verifier(lysa2.case.x < 7, "Lysa est passée derrière lui (case = %s)" % lysa2.case)
	z2.free()
	_raz()


# 3 quater. Choix C : à l'arrêt, elle réagit à des fleurs, puis s'assoit ; elle se lève dès que le héros repart.
func test_vie_a_l_arret() -> void:
	_raz()
	var z := creer_zone(20, 10)
	var h := ajouter(z, Heros.new(), Vector2i(6, 5), HEROS) as Heros
	var lysa := ajouter(z, Compagnon.new(), Vector2i(5, 5), LYSA) as Compagnon
	Decor.poser(z, "fleurs_rouges", Vector2i(6, 7), 0)                 # Des fleurs tout près.
	var bulle := ""                                                    # La bulle qu'elle a montrée.
	for _i in 120:
		_simuler_pas([h, lysa], 0.05)
		if bulle == "":
			bulle = _bulle(lysa)
	egal(bulle, "♪", "Elle réagit aux fleurs")
	verifier(not lysa.assis, "Elle ne s'assoit pas tout de suite")
	_simuler_pas([h, lysa], 10.0)
	verifier(lysa.assis, "Elle s'assoit quand le héros ne bouge plus")
	egal(lysa.apparence._animation, "sit", "Le dessin assis est affiché")
	egal(lysa.apparence.colonne_affichee, Compagnon.COLONNE_ASSIS, "La bonne image de la planche")
	_marcher(h, lysa, "droite", 2.0)
	verifier(not lysa.assis, "Elle se lève quand le héros repart")
	egal(lysa.apparence._animation, "walk", "Le dessin de marche revient")
	verifier(Compagnon._distance_cases(lysa.case, h.case) <= 5, "Elle le suit de nouveau")
	z.free()
	_raz()


# 4. E sur Lysa -> « Attends ici » (elle reste sur place) puis « Suis-moi » (elle reprend).
func test_attends_ici_et_suis_moi() -> void:
	_raz()
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, Vector2i(2, 11), Vector2i.UP, HEROS)           # Héros juste sous Lysa (en (2, 10)).
	var bac := monde.zone
	var lysa := bac.get("lysa") as Compagnon
	verifier(lysa != null, "Lysa est présente dans le bac à sable")
	if lysa == null:
		monde.free()
		_raz()
		return
	egal(lysa.dossier_apparence, LYSA, "Lysa du bac à sable compagnons utilise l'apparence C")
	verifier(lysa.apparence != null and lysa.apparence.calques.size() >= 13, "Les calques de Lysa C sont bien chargés")
	var cible := monde.heros.cible_devant()
	egal(cible, lysa, "Le héros est bien face à Lysa")
	egal(monde.heros.verbe_action(cible), "Parler", "Le verbe d'action sur Lysa est Parler")
	verifier(monde.heros.interagir(), "E sur Lysa ouvre son menu")
	verifier(monde.dialogue.ouverte, "La boîte de dialogue est ouverte")
	egal(monde.dialogue.nom.text, "Lysa", "Le nom affiché est Lysa")
	verifier("Parler" in monde.dialogue.choix and "Donner un objet" in monde.dialogue.choix and "Attends ici" in monde.dialogue.choix, "Le menu E contient Parler, Donner un objet et Attends ici")
	monde.dialogue.texte.visible_characters = -1
	monde.dialogue._montrer_choix()
	monde.dialogue._choisir(2)                                         # Choix 2 : « Attends ici ».
	verifier(lysa.en_attente, "Lysa passe en mode attente")
	monde.dialogue.fermer()
	var cadre = bac.get("cadre_compagnon")
	verifier(cadre != null, "Le cadre parchemin d'état est présent")
	if cadre:
		cadre._maj()
		verifier("Attend ici" in cadre.etat.text, "Le cadre indique « Attend ici »")
	var case_attente := lysa.case
	monde.heros.quitter_zone()                                         # Le héros s'éloigne à droite.
	monde.heros.entrer_dans(bac, Vector2i(10, 11), Vector2i.RIGHT)
	for _i in 15:
		lysa._process(0.1)
	egal(lysa.case, case_attente, "En attente, Lysa reste sur place même si le héros s'éloigne")

	# Retour devant Lysa : choix « Suis-moi ».
	monde.heros.quitter_zone()
	monde.heros.entrer_dans(bac, case_attente + Vector2i.DOWN, Vector2i.UP)
	verifier(monde.heros.interagir(), "E sur Lysa en attente ouvre son menu")
	verifier("Suis-moi" in monde.dialogue.choix, "Le choix « Suis-moi » remplace « Attends ici »")
	monde.dialogue.texte.visible_characters = -1
	monde.dialogue._montrer_choix()
	monde.dialogue._choisir(2)                                         # Choix 2 : « Suis-moi ».
	verifier(not lysa.en_attente, "Lysa quitte le mode attente")
	monde.dialogue.fermer()
	if cadre:
		cadre._maj()
		verifier("Suit" in cadre.etat.text, "Le cadre indique « Suit »")
	monde.heros.quitter_zone()
	monde.heros.entrer_dans(bac, Vector2i(8, 11), Vector2i.RIGHT)
	for _i in 30:
		lysa._process(0.08)
	var dist := Compagnon._distance_cases(lysa.case, monde.heros.case)
	verifier(dist <= 2, "Après « Suis-moi », Lysa reprend le suivi jusqu'au héros (dist = %d)" % dist)
	monde.free()
	_raz()


# 5. « Parler » lance le dialogue à choix de jeu/dialogues/essai_compagnons.gd avec affinité.
func test_parler_dialogue_et_affinite() -> void:
	_raz()
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, Vector2i(2, 11), Vector2i.UP, HEROS)
	var lysa := monde.zone.get("lysa") as Compagnon
	verifier(monde.heros.interagir(), "E ouvre le menu de Lysa")
	monde.dialogue.texte.visible_characters = -1
	monde.dialogue._montrer_choix()
	monde.dialogue._choisir(0)                                         # Choix 0 : « Parler ».
	verifier(monde.dialogue.ouverte, "Le dialogue de essai_compagnons.gd s'ouvre")
	egal(monde.dialogue.nom.text, "Lysa", "Lysa parle dans la boîte de dialogue")
	for _i in 10:
		if monde.dialogue.choix_affiches():
			break
		monde.dialogue.texte.visible_characters = -1
		monde.dialogue.ecrites = 99999.0
		monde.dialogue._ouverte_depuis = -1
		await arbre().process_frame
		if not monde.dialogue.choix_affiches():
			monde.dialogue.avancer()
	verifier(monde.dialogue.choix_affiches(), "Les choix de dialogue de Lysa s'affichent")
	monde.dialogue._choisir(0)                                         # Choix 0 : « Montre-moi comment faire. » (+1).
	egal(Amitie.de("Lysa"), 6, "Le choix de dialogue fait monter l'affinité de Lysa à 6")
	egal(_bulle(lysa), "♥", "L'émote ♥ s'affiche sur Lysa")
	monde.dialogue.fermer()
	verifier(not lysa.en_discussion, "Lysa n'est plus en discussion après la fermeture")
	monde.free()
	_raz()


# La case du sac où se trouve cet objet (-1 sinon).
func _case(inventaire: Inventaire, id: String) -> int:
	for i in inventaire.taille():
		var p = inventaire.pile_a(i)
		if p != null and p["id"] == id:
			return i
	return -1


# 6. « Donner un objet » depuis le sac : réaction ♥ (aimé) et 💢 (refusé) selon l'objet.
func test_donner_objet() -> void:
	_raz()
	Sac.ajouter("couteau", 1)                                          # Objet aimé (♥, +1).
	Sac.ajouter("fromage", 1)                                          # Objet refusé (💢, -1).
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, Vector2i(2, 11), Vector2i.UP, HEROS)
	var lysa := monde.zone.get("lysa") as Compagnon

	# Don 1 : le couteau (aimé -> ♥, +1, retiré du sac).
	verifier(monde.heros.interagir(), "E ouvre le menu de Lysa")
	monde.dialogue.texte.visible_characters = -1
	monde.dialogue._montrer_choix()
	monde.dialogue._choisir(1)                                         # Choix 1 : « Donner un objet ».
	var sac := arbre().get_first_node_in_group("fenetre_inventaire") as FenetreInventaire
	verifier(sac != null and sac.mode_cadeau(), "Rapport du 08/12 : le SAC (images + fiches) s'ouvre pour choisir le cadeau")
	if sac == null:
		monde.free()
		return
	verifier(sac.titre_sac.text.contains("Lysa"), "Le titre du sac ne dit pas à qui on donne")
	sac.cliquer(FenetreInventaire.BAS, _case(Sac.contenu, "couteau"))   # Offre le couteau (clic sur sa case).
	verifier(not sac.is_inside_tree(), "Le sac reste ouvert après le choix")
	egal(Amitie.de("Lysa"), 6, "Donner un couteau augmente l'affinité de Lysa à 6")
	egal(Sac.compter("couteau"), 0, "Le couteau offert est retiré du sac")
	egal(_bulle(lysa), "♥", "Lysa réagit avec ♥ au couteau")
	monde.dialogue.fermer()

	# Don 2 : le fromage (refusé -> 💢, -1, gardé dans le sac).
	verifier(monde.heros.interagir(), "E rouvre le menu de Lysa")
	monde.dialogue.texte.visible_characters = -1
	monde.dialogue._montrer_choix()
	monde.dialogue._choisir(1)                                         # « Donner un objet ».
	sac = arbre().get_first_node_in_group("fenetre_inventaire") as FenetreInventaire
	sac.cliquer(FenetreInventaire.BAS, _case(Sac.contenu, "fromage"))  # Offre le fromage.
	egal(Amitie.de("Lysa"), 5, "Donner du fromage baisse l'affinité de Lysa à 5")
	egal(Sac.compter("fromage"), 1, "Le fromage refusé reste dans le sac")
	egal(_bulle(lysa), "💢", "Lysa réagit avec 💢 au fromage")
	monde.dialogue.fermer()
	monde.free()
	_raz()


# 6 bis. Rien à offrir (#46) : le sac s'ouvre quand même, vide, sans message à la place ; Échap finit la discussion.
func test_donner_sac_vide() -> void:
	_raz()
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, Vector2i(2, 11), Vector2i.UP, HEROS)
	verifier(monde.heros.interagir(), "E ouvre le menu de Lysa")
	monde.dialogue.texte.visible_characters = -1
	monde.dialogue._montrer_choix()
	monde.dialogue._choisir(1)                                         # « Donner un objet », sans rien dans le sac.
	var sac := arbre().get_first_node_in_group("fenetre_inventaire") as FenetreInventaire
	verifier(sac != null and sac.mode_cadeau(), "Le sac vide doit s'ouvrir")
	verifier(not monde.dialogue.ouverte, "Aucun message ne doit remplacer le sac vide")
	if sac:
		sac.fermer()
	await arbre().process_frame                                         # (L'annulation arrive à l'image suivante.)
	verifier(not (monde.zone.get("lysa") as Compagnon).en_discussion, "Lysa reste bloquée en discussion après le sac vide")
	monde.free()
	_raz()


# 7. Le bac à sable est relié au village d'essai (aller + retour à gauche + météo + ombres + arrivées libres).
func test_relie_au_village_essai() -> void:
	var village := load(VillageEssai.CHEMIN).instantiate() as VillageEssai
	lanceur.add_child(village)
	var sortie := village.get_node_or_null("VersCompagnons") as Sortie
	verifier(sortie != null and sortie.zone_cible == BAC, "Le village d'essai a une sortie « VersCompagnons » vers le bac à sable")
	verifier(village.est_libre(VillageEssai.RETOUR_COMPAGNONS), "La case de retour depuis Compagnons est libre dans le village")
	if sortie:
		var pres := sortie.cases.grow(1).has_point(VillageEssai.RETOUR_COMPAGNONS) and not sortie.contient(VillageEssai.RETOUR_COMPAGNONS)
		verifier(pres, "La case de retour est juste à côté de la sortie (pas dessus)")
	verifier(VillageEssai.NOM_COMPAGNONS in village.texte_accueil(), "Le panneau d'accueil cite le bac à sable Compagnons")
	village.free()

	var bac := load(BAC).instantiate() as Zone
	lanceur.add_child(bac)
	var retour := bac.get_node_or_null("VersVillageEssai") as Sortie
	verifier(retour != null, "Le bac à sable a une sortie de retour « VersVillageEssai »")
	if retour:
		egal(retour.zone_cible, VillageEssai.CHEMIN, "La sortie de retour mène au village d'essai")
		egal(retour.case_arrivee, VillageEssai.RETOUR_COMPAGNONS, "La sortie de retour arrive à la bonne case")
		egal(retour.cases.position.x, 0, "La sortie de retour est au bord gauche du bac à sable")
	verifier(bac.est_libre(Vector2i(1, 11)) and bac.est_libre(Vector2i(2, 11)), "L'arrivée dans le bac est libre")
	verifier(bac.meteo == "village" and bac.get_node_or_null("Meteo") != null, "La météo est active dans le bac à sable")
	verifier(bac.get_node_or_null("Ombres") != null, "Les ombres sont actives dans le bac à sable")
	bac.free()
