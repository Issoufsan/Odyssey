# test_compagnon.gd : le système de COMPAGNONS (jeu/systemes/compagnon.gd), les dialogues de Lysa
# (jeu/dialogues/essai_compagnons.gd), le bac à sable (bac_a_sable_compagnons.gd) et le village d'essai.

extends TestBase

const BAC := "res://jeu/essai/bac_a_sable_compagnons.tscn"
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"
const LYSA := "res://assets/graphismes/lpc/personnages/pnj/lysa/standard"
const SEPT := "res://assets/graphismes/lpc/personnages/pnj/sept/standard"
const JIN := "res://assets/graphismes/lpc/personnages/pnj/jin/standard"


# Remet à neuf l'état global partagé avant/après chaque test.
func _raz() -> void:
	Amitie.reinitialiser()                                             # Affinités et dialogues remis à zéro.
	Emotes.reinitialiser()                                             # Quêtes et marqueurs remis à neuf.
	Sac.reinitialiser()                                                # Sac vidé.
	Equipe.reinitialiser()                                             # État des compagnons remis à zéro.
	Decouvertes.reinitialiser()                                        # Lieux découverts remis à zéro.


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
		verifier("Lysa : attend" in cadre.etat.text, "Le cadre indique « Lysa : attend »")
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
		verifier("Lysa : suit" in cadre.etat.text, "Le cadre indique « Lysa : suit »")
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


# Simule un déplacement du héros avec deux compagnons et vérifie qu'aucun ne partage la même case.
func _marcher_deux(h: Heros, c1: Compagnon, c2: Compagnon, action: String, duree: float) -> bool:
	var collision := false                                             # Vrai si deux personnages partagent une case.
	Input.action_press(action)                                         # Maintient la direction appuyée.
	for _i in int(duree / 0.02):
		_simuler_pas([h, c1, c2], 0.02, 0.02)                          # Avance héros et compagnons ensemble.
		if c1.case == c2.case or c1.case == h.case or c2.case == h.case:
			collision = true                                           # Collision détectée.
	Input.action_release(action)                                       # Relâche la direction.
	return not collision                                               # Vrai si aucune collision sur tout le trajet.


# 8. Sept et Lysa suivent ensemble pendant un long trajet et ne sont jamais sur la même case ni sur celle du héros.
func test_deux_compagnons_suivent_sans_collision() -> void:
	_raz()
	var z := creer_zone(40, 14)                                        # Grande carte libre pour un long trajet.
	var h := ajouter(z, Heros.new(), Vector2i(4, 7), HEROS) as Heros   # Héros au départ.
	var lysa := ajouter(z, Compagnon.new(), Vector2i(2, 6), LYSA) as Compagnon   # Lysa derrière lui.
	lysa.nom_compagnon = "Lysa"
	var sept := ajouter(z, Compagnon.new(), Vector2i(2, 8), SEPT) as Compagnon   # Sept à côté de Lysa.
	sept.nom_compagnon = "Sept"
	verifier(_marcher_deux(h, lysa, sept, "droite", 5.0), "Long trajet à droite : aucune case partagée")
	verifier(_marcher_deux(h, lysa, sept, "haut", 1.5), "Virage en haut : aucune case partagée")
	verifier(_marcher_deux(h, lysa, sept, "gauche", 4.0), "Retour à gauche : aucune case partagée")
	for _i in 60:                                                      # Laisse les deux se placer à côté à l'arrêt.
		_simuler_pas([h, lysa, sept], 0.05)
		verifier(lysa.case != sept.case and lysa.case != h.case and sept.case != h.case, "À l'arrêt : aucune case partagée")
	verifier(Compagnon._distance_cases(lysa.case, h.case) <= 3, "Lysa a suivi le héros jusqu'à l'arrivée")
	verifier(Compagnon._distance_cases(sept.case, h.case) <= 3, "Sept a suivi le héros jusqu'à l'arrivée")
	verifier(not sept._peut_s_asseoir(), "Sept (marche seulement) ne s'assoit pas")
	_simuler_pas([h, lysa, sept], 15.0)                                # Longue attente : Sept reste debout.
	verifier(not sept.assis, "Sept reste debout même après un long arrêt")
	z.free()
	_raz()


# 9. Limite de 2 suiveurs : le 3e est refusé ; après « Attends ici » à Lysa, Jin peut suivre.
func test_limite_suiveurs_et_remplacement() -> void:
	_raz()
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, Vector2i(2, 11), Vector2i.UP, HEROS)
	var bac := monde.zone
	var lysa := bac.get("lysa") as Compagnon                           # Lysa (suit au départ).
	var sept := bac.get("sept") as Compagnon                           # Sept (suit au départ).
	var jin := bac.get("jin") as Compagnon                             # Jin (attend au départ).
	verifier(lysa != null and sept != null and jin != null, "Lysa, Sept et Jin sont présents dans le bac à sable")
	if lysa == null or sept == null or jin == null:
		monde.free()
		_raz()
		return
	verifier(not lysa.en_attente and not sept.en_attente, "Lysa et Sept suivent au départ")
	verifier(jin.en_attente, "Jin attend au départ")
	verifier(not jin.peut_suivre(), "Avec 2 suiveurs, Jin ne peut pas encore suivre")
	verifier(not sept._peut_s_asseoir() and not jin._peut_s_asseoir(), "Sept et Jin ne s'assoient pas")

	# Menu [E] de Sept : pas d'option « Donner un objet ».
	monde.heros.quitter_zone()
	monde.heros.entrer_dans(bac, sept.case + Vector2i.DOWN, Vector2i.UP)
	verifier(monde.heros.interagir(), "E sur Sept ouvre son menu")
	verifier(not ("Donner un objet" in monde.dialogue.choix), "Sept n'a pas l'option Donner un objet")
	monde.dialogue.texte.visible_characters = -1
	monde.dialogue._montrer_choix()
	monde.dialogue._choisir(monde.dialogue.choix.find("Au revoir"))    # « Au revoir » (ferme proprement le menu).
	monde.dialogue.fermer()

	# Menu [E] de Jin : « Suis-moi » refusé tant que Lysa et Sept suivent.
	monde.heros.quitter_zone()
	monde.heros.entrer_dans(bac, jin.case + Vector2i.DOWN, Vector2i.UP)
	verifier(monde.heros.interagir(), "E sur Jin ouvre son menu")
	verifier(not ("Donner un objet" in monde.dialogue.choix), "Jin n'a pas l'option Donner un objet")
	verifier("Suis-moi" in monde.dialogue.choix, "Jin propose Suis-moi")
	monde.dialogue.texte.visible_characters = -1
	monde.dialogue._montrer_choix()
	monde.dialogue._choisir(1)                                         # Choix 1 : « Suis-moi » (sans « Donner un objet »).
	verifier(jin.en_attente, "Le 3e compagnon reste en attente")
	verifier("Vous êtes déjà assez nombreux" in monde.dialogue.texte.text, "Jin explique la limite de 2 compagnons")
	monde.dialogue.fermer()

	# On demande à Lysa d'attendre, puis Jin peut suivre.
	monde.heros.quitter_zone()
	monde.heros.entrer_dans(bac, lysa.case + Vector2i.DOWN, Vector2i.UP)
	verifier(monde.heros.interagir(), "E sur Lysa ouvre son menu")
	monde.dialogue.texte.visible_characters = -1
	monde.dialogue._montrer_choix()
	monde.dialogue._choisir(2)                                         # Choix 2 : « Attends ici » pour Lysa.
	verifier(lysa.en_attente, "Lysa passe en attente")
	monde.dialogue.fermer()
	verifier(jin.peut_suivre(), "Une place s'est libérée : Jin peut maintenant suivre")

	monde.heros.quitter_zone()
	monde.heros.entrer_dans(bac, jin.case + Vector2i.DOWN, Vector2i.UP)
	verifier(monde.heros.interagir(), "E sur Jin rouvre son menu")
	monde.dialogue.texte.visible_characters = -1
	monde.dialogue._montrer_choix()
	monde.dialogue._choisir(1)                                         # Choix 1 : « Suis-moi » pour Jin.
	verifier(not jin.en_attente, "Jin suit maintenant le héros")
	monde.dialogue.fermer()

	var cadre = bac.get("cadre_compagnon")
	if cadre:
		cadre._maj()
		verifier("Lysa : attend" in cadre.lignes_etat[lysa].text, "Le cadre affiche Lysa : attend")
		verifier("Sept : suit" in cadre.lignes_etat[sept].text, "Le cadre affiche Sept : suit")
		verifier("Jin : suit" in cadre.lignes_etat[jin].text, "Le cadre affiche Jin : suit")
	monde.free()
	_raz()


# La vie, « Attends ici » et « Suis-moi » sont gardés en changeant de carte, et en rechargeant la partie.
func test_etat_garde_carte_et_sauvegarde() -> void:
	_raz()
	var bac: Zone = load(BAC).instantiate()                            # Premier passage au bac à sable.
	arbre().root.add_child(bac)
	bac.sept.definir_pv(20)                                            # Sept est blessée (elle suit).
	bac.lysa._placer(Vector2i(13, 14))                                 # Lysa attend plus loin.
	bac.lysa.attendre()
	bac.jin.suivre()                                                   # Jin a été appelé.
	var donnees: Dictionary = JSON.parse_string(JSON.stringify(Sac.vers_donnees()))   # La sauvegarde, comme dans le fichier.
	bac.free()                                                         # On quitte la carte...
	for passage in ["en revenant sur la carte", "en rechargeant la partie"]:
		if passage == "en rechargeant la partie":                      # ... et la deuxième fois, on recharge la partie.
			_raz()
			Sac.depuis_donnees(donnees)
		var retour: Zone = load(BAC).instantiate()
		arbre().root.add_child(retour)
		egal(retour.sept.pv, 20, "Sept garde sa vie " + passage)
		verifier(not retour.sept.en_attente, "Sept suit toujours " + passage)
		verifier(retour.lysa.en_attente, "Lysa attend toujours " + passage)
		egal(retour.lysa.case, Vector2i(13, 14), "Lysa attend au même endroit " + passage)
		verifier(not retour.jin.en_attente, "Jin suit toujours " + passage)
		retour.free()
	_raz()
	Sac.depuis_donnees({})                                             # Une vieille partie, sans compagnons :
	egal(Equipe.etats, {}, "Une vieille partie ne reprend pas l'état de la précédente")
	_raz()


# À l'arrêt, deux compagnons ne se mettent pas l'un au-dessus de l'autre (l'un cacherait l'autre).
func test_deux_compagnons_a_l_arret_visibles() -> void:
	_raz()
	var zone := creer_zone()                                           # Un terrain vide.
	var heros := Heros.new()
	heros.dossier_apparence = HEROS
	heros.position = Vector2(10, 7) * Personnage.TAILLE_CASE
	for regard in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]:
		var gens := []                                                 # Lysa et Sept, à gauche du héros.
		if heros.get_parent() == null:
			zone.add_child(heros)
		heros.regard = regard
		for nom in ["Lysa", "Sept"]:
			var c := Compagnon.new()
			c.nom_compagnon = nom
			c.dossier_apparence = LYSA
			c.position = Vector2(5, 6 + gens.size()) * Personnage.TAILLE_CASE
			zone.add_child(c)
			c.set_process(false)
			gens.append(c)
		for c in gens:                                                 # Chacun choisit sa place, l'un après l'autre.
			c._placer(c._case_a_cote(heros))
		var ecart: Vector2i = gens[0].case - gens[1].case
		verifier(ecart != Vector2i.ZERO and not (ecart.x == 0 and absi(ecart.y) == 1), "Lysa et Sept se cachent (regard %s, écart %s)" % [regard, ecart])
		for c in gens:
			zone.liberer(c.case, c)
			c.free()
	zone.free()
	_raz()


# Point 1 : choisir « Au revoir » dans le menu [E] termine la discussion et libère le compagnon.
func test_menu_au_revoir_libere_compagnon() -> void:
	_raz()                                                             # Repart d'un état propre.
	var monde := Monde.new()                                           # Crée un monde complet avec dialogue.
	lanceur.add_child(monde)                                           # Attache le monde à l'arbre.
	monde.demarrer(BAC, Vector2i(2, 11), Vector2i.UP, HEROS)           # Démarre dans le bac à sable des compagnons.
	var bac := monde.zone                                              # Récupère la zone chargée.
	var sept := bac.get("sept") as Compagnon                           # Récupère Sept (qui suit au départ).
	monde.heros.quitter_zone()                                         # Replace le héros juste devant Sept.
	monde.heros.entrer_dans(bac, sept.case + Vector2i.DOWN, Vector2i.UP)
	verifier(monde.heros.interagir(), "E sur Sept ouvre son menu")     # Ouvre le menu [E] de Sept.
	verifier(sept.en_discussion, "Sept est en discussion pendant le menu")
	monde.dialogue.texte.visible_characters = -1                       # Affiche toute la réplique.
	monde.dialogue._montrer_choix()                                    # Affiche les boutons de choix.
	var idx_au_revoir := monde.dialogue.choix.find("Au revoir")        # Cherche l'index du bouton « Au revoir ».
	monde.dialogue._choisir(idx_au_revoir)                             # Simule le clic sur « Au revoir ».
	verifier(not sept.en_discussion, "Au revoir libère Sept (en_discussion = false)")
	verifier(not sept.en_attente, "Sept continue de suivre après Au revoir")
	monde.free()                                                       # Nettoie le monde de test.
	_raz()                                                             # Nettoie l'état global.


# Point 2 : fermer le menu [E] sans choix (Échap) libère le compagnon et déconnecte _sur_choix_menu.
func test_menu_echap_libere_compagnon_et_deconnecte() -> void:
	_raz()                                                             # Repart d'un état propre.
	var monde := Monde.new()                                           # Crée un monde complet avec dialogue.
	lanceur.add_child(monde)                                           # Attache le monde à l'arbre.
	monde.demarrer(BAC, Vector2i(2, 11), Vector2i.UP, HEROS)           # Démarre dans le bac à sable des compagnons.
	var bac := monde.zone                                              # Récupère la zone chargée.
	var lysa := bac.get("lysa") as Compagnon                           # Récupère Lysa (qui suit au départ).
	monde.heros.quitter_zone()                                         # Replace le héros juste devant Lysa.
	monde.heros.entrer_dans(bac, lysa.case + Vector2i.DOWN, Vector2i.UP)
	verifier(monde.heros.interagir(), "E sur Lysa ouvre son menu")     # Ouvre le menu [E] de Lysa.
	verifier(lysa.en_discussion, "Lysa est en discussion pendant le menu")
	monde.dialogue.fermer()                                            # Simule Échap (ferme sans choix).
	verifier(not lysa.en_discussion, "Échap libère Lysa (en_discussion = false)")
	egal(monde.dialogue.choisi.get_connections().size(), 0, "Échap déconnecte _sur_choix_menu de dialogue.choisi")
	monde.free()                                                       # Nettoie le monde de test.
	_raz()                                                             # Nettoie l'état global.


# Point 3 : essai 1 ne fait jamais suivre plus de 2 compagnons (SUIVEURS_MAX).
func test_essai_1_respecte_limite_deux_compagnons() -> void:
	_raz()                                                             # Repart d'un état propre.
	var monde := Monde.new()                                           # Crée un monde complet.
	lanceur.add_child(monde)                                           # Attache le monde à l'arbre.
	monde.demarrer(BAC, Vector2i(2, 11), Vector2i.UP, HEROS)           # Démarre dans le bac à sable des compagnons.
	var bac := monde.zone                                              # Récupère la zone chargée.
	var lysa := bac.get("lysa") as Compagnon                           # Lysa (suit au départ).
	var sept := bac.get("sept") as Compagnon                           # Sept (suit au départ).
	var jin := bac.get("jin") as Compagnon                             # Jin (attend au départ).
	lysa.attendre()                                                    # Met Lysa en attente.
	jin.suivre()                                                       # Fait suivre Jin : Sept + Jin = 2 suiveurs.
	bac.essai(1)                                                       # Lance la commande essai 1.
	var suiveurs := 0                                                  # Compte combien de compagnons suivent après essai 1.
	for c in [lysa, sept, jin]:
		if not c.en_attente:
			suiveurs += 1
	verifier(suiveurs <= Compagnon.SUIVEURS_MAX, "essai 1 ne dépasse pas 2 compagnons qui suivent")
	verifier(lysa.en_attente, "Lysa reste en attente si 2 autres compagnons suivent déjà")
	monde.free()                                                       # Nettoie le monde de test.
	_raz()                                                             # Nettoie l'état global.


# Compte le nombre de compagnons portant ce nom dans une zone.
func _compter_compagnon(zone: Node, nom: String) -> int:
	var n := 0
	for enfant in zone.get_children():
		if enfant is Compagnon and enfant.nom_compagnon == nom:
			n += 1
	return n


# 19. Envoyé à Valcreux : absent du bac à sable, présent à Valcreux sur une case libre.
func test_envoyer_valcreux_absent_bac_present_valcreux() -> void:
	_raz()
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, Vector2i(2, 11), Vector2i.UP, HEROS)
	var lysa := monde.zone.get("lysa") as Compagnon
	Equipe.envoyer(lysa, "valcreux")
	monde._installer(BAC, Vector2i(2, 11), Vector2i.UP)
	egal(monde.zone.get_node_or_null("Lysa"), null, "Lysa envoyée ailleurs n'est pas reposée au bac à sable")
	monde._installer(Decouvertes.LIEUX["valcreux"]["scene"], Vector2i(30, 23), Vector2i.UP)
	var lysa_v := monde.zone.get_node_or_null("Lysa") as Compagnon
	verifier(lysa_v != null, "Lysa apparaît à Valcreux au rendez-vous")
	verifier(lysa_v.en_attente, "Lysa attend sur place à Valcreux")
	verifier(monde.zone.est_libre(lysa_v.case, lysa_v), "Lysa est posée sur une case libre à Valcreux")
	monde.free()
	_raz()


# 20. « Suis-moi » au rendez-vous : suit d'une carte à l'autre, une seule fois.
func test_suis_moi_rendez_vous_suit_entre_cartes() -> void:
	_raz()
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, Vector2i(2, 11), Vector2i.UP, HEROS)
	Equipe.envoyer(monde.zone.get("lysa") as Compagnon, "valcreux")
	monde._installer(Decouvertes.LIEUX["valcreux"]["scene"], Vector2i(30, 23), Vector2i.UP)
	var lysa_v := monde.zone.get_node_or_null("Lysa") as Compagnon
	lysa_v.suivre()
	verifier(bool(Equipe.etats["Lysa"].get("voyage", false)), "Suis-moi au rendez-vous active voyage")
	egal(str(Equipe.etats["Lysa"].get("lieu", "")), "", "Suis-moi au rendez-vous vide lieu")
	monde._installer(Decouvertes.LIEUX["lisiere"]["scene"], Vector2i(30, 27), Vector2i.UP)
	egal(_compter_compagnon(monde.zone, "Lysa"), 1, "Lysa apparaît une seule fois à La Lisière")
	var lysa_l := monde.zone.get_node_or_null("Lysa") as Compagnon
	verifier(not lysa_l.en_attente, "Lysa suit le héros à La Lisière")
	monde._installer(Decouvertes.LIEUX["valcreux"]["scene"], Vector2i(30, 23), Vector2i.UP)
	egal(_compter_compagnon(monde.zone, "Lysa"), 1, "Lysa n'est pas dupliquée en revenant à Valcreux")
	monde.free()
	_raz()


# 21. « Rentre » : retourne à sa carte et sa case de départ.
func test_renvoyer_retour_case_depart() -> void:
	_raz()
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, Vector2i(2, 11), Vector2i.UP, HEROS)
	var sept := monde.zone.get("sept") as Compagnon
	var depart := sept.case_maison
	Equipe.renvoyer(sept)
	monde._installer(Decouvertes.LIEUX["valcreux"]["scene"], Vector2i(30, 23), Vector2i.UP)
	egal(monde.zone.get_node_or_null("Sept"), null, "Sept renvoyé chez lui n'apparaît pas à Valcreux")
	monde._installer(BAC, Vector2i(2, 11), Vector2i.UP)
	var sept_retour := monde.zone.get_node_or_null("Sept") as Compagnon
	verifier(sept_retour != null, "Sept est de retour au bac à sable")
	egal(sept_retour.case, depart, "Sept retrouve sa case de départ")
	verifier(sept_retour.en_attente, "Sept attend chez lui après Rentre")
	monde.free()
	_raz()


# 22. Sauvegarde puis chargement : le compagnon est toujours au rendez-vous.
func test_sauvegarde_chargement_rendez_vous() -> void:
	_raz()
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, Vector2i(2, 11), Vector2i.UP, HEROS)
	Equipe.envoyer(monde.zone.get("lysa") as Compagnon, "valcreux")
	var donnees := Sac.vers_donnees()
	Equipe.reinitialiser()
	Sac.depuis_donnees(donnees)
	monde._installer(Decouvertes.LIEUX["valcreux"]["scene"], Vector2i(30, 23), Vector2i.UP)
	var lysa_v := monde.zone.get_node_or_null("Lysa") as Compagnon
	verifier(lysa_v != null and lysa_v.en_attente, "Après sauvegarde/chargement, Lysa attend toujours à Valcreux")
	monde.free()
	_raz()


# 23. Vieille sauvegarde sans clés "lieu" ni "voyage" : aucune erreur, fonctionnement conservé.
func test_vieille_sauvegarde_sans_lieu_ni_voyage() -> void:
	_raz()
	Sac.depuis_donnees({"compagnons": {"Lysa": {"pv": 42, "attend": true, "carte": BAC, "case": [4, 11]}}})
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, Vector2i(2, 11), Vector2i.UP, HEROS)
	var lysa := monde.zone.get("lysa") as Compagnon
	verifier(lysa != null, "Lysa est bien posée avec une vieille sauvegarde")
	egal(lysa.pv, 42, "Ses PV de la vieille sauvegarde sont conservés")
	verifier(lysa.en_attente, "Son état d'attente est conservé")
	monde._installer(Decouvertes.LIEUX["valcreux"]["scene"], Vector2i(30, 23), Vector2i.UP)
	egal(monde.zone.get_node_or_null("Lysa"), null, "Vieille sauvegarde : Lysa n'apparaît pas seule à Valcreux")
	monde.free()
	_raz()


# 24. Sans aucun envoi, personne n'apparaît à Valcreux.
func test_sans_envoi_personne_a_valcreux() -> void:
	_raz()
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(Decouvertes.LIEUX["valcreux"]["scene"], Vector2i(30, 23), Vector2i.UP, HEROS)
	egal(Equipe.compagnons(monde.zone).size(), 0, "Sans envoi, aucun compagnon n'apparaît à Valcreux")
	monde.free()
	_raz()


# 25. R au bac à sable ramène un compagnon parti ailleurs et efface lieu et voyage.
func test_r_remet_tout_apres_envoi() -> void:
	_raz()
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, Vector2i(2, 11), Vector2i.UP, HEROS)
	Equipe.envoyer(monde.zone.get("lysa") as Compagnon, "valcreux")
	monde._installer(BAC, Vector2i(2, 11), Vector2i.UP)
	egal(monde.zone.get("lysa"), null, "Avant R, Lysa est absente du bac à sable")
	monde.zone._reinitialiser_essai(monde)
	var lysa := monde.zone.get("lysa") as Compagnon
	verifier(lysa != null, "R ramène Lysa au bac à sable")
	verifier(not lysa.en_attente, "Lysa suit à nouveau après R")
	egal(str(Equipe.etats.get("Lysa", {}).get("lieu", "")), "", "R efface lieu")
	verifier(not bool(Equipe.etats.get("Lysa", {}).get("voyage", false)), "R efface voyage")
	monde.free()
	_raz()


# 26. Retrouvé à Valcreux puis « Attends ici » : il y est encore quand on revient, et pas au bac à sable.
func test_attends_ici_loin_de_chez_lui() -> void:
	_raz()
	var valcreux: String = Decouvertes.LIEUX["valcreux"]["scene"]
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, Vector2i(2, 11), Vector2i.UP, HEROS)
	Equipe.envoyer(monde.zone.get("lysa") as Compagnon, "valcreux")
	monde._installer(valcreux, Vector2i(30, 23), Vector2i.UP)
	(monde.zone.get_node("Lysa") as Compagnon).suivre()
	(monde.zone.get_node("Lysa") as Compagnon).attendre()
	monde._installer(BAC, Vector2i(2, 11), Vector2i.UP)
	egal(monde.zone.get("lysa"), null, "Lysa n'est pas au bac à sable : elle attend à Valcreux")
	monde._installer(valcreux, Vector2i(30, 23), Vector2i.UP)
	var lysa := monde.zone.get_node_or_null("Lysa") as Compagnon
	verifier(lysa != null and lysa.en_attente, "Lysa attend toujours à Valcreux")
	monde.free()
	_raz()


# 27. Les 6 ordres du menu tiennent dans la boîte (en liste), à toutes les tailles de texte ; « Oui / Non » reste en ligne.
func test_menu_des_ordres_tient_dans_la_boite() -> void:
	var avant := Reglages.taille_texte
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, Vector2i(2, 11), Vector2i.UP, HEROS)
	await lanceur.get_tree().process_frame
	for t in Reglages.TAILLES_TEXTE:
		Reglages.taille_texte = t
		Reglages.taille_texte_changee.emit()
		monde.dialogue.ouvrir(["Tu as besoin de quelque chose ?"], "Lysa", ["Parler", "Donner un objet", "Attends ici", "Attends-moi à…", "Rentre", "Au revoir"])
		monde.dialogue.avancer()
		await lanceur.get_tree().process_frame
		verifier(monde.dialogue.en_liste(), "Les 6 ordres sont en liste (%s)" % t)
		var ecran := monde.get_viewport().get_visible_rect()
		verifier(ecran.encloses(monde.dialogue.cadre.get_global_rect()), "La boîte reste dans l'écran (%s)" % t)
		monde.dialogue.fermer()
		monde.dialogue.ouvrir(["Tu viens ?"], "Lysa", ["Oui", "Non"])
		verifier(not monde.dialogue.en_liste(), "Oui / Non reste en ligne (%s)" % t)
		monde.dialogue.fermer()
	Reglages.taille_texte = avant
	Reglages.taille_texte_changee.emit()
	monde.free()
	_raz()
