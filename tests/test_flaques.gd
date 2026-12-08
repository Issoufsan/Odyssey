# test_flaques.gd : LES FLAQUES D'EAU APRÈS LA PLUIE (jeu/monde/flaques.gd et bac_a_sable_meteo.gd).
# On vérifie : l'apparition progressive pendant la pluie (dehors seulement) ; les 3 tailles (petite, moyenne, grande) ;
# le placement surtout sur la terre libre et environ 1 sur 6 sur l'herbe rase (jamais sur l'herbe haute, l'eau,
# les ponts, les maisons ni les objets) ; les ronds de gouttes ; le dessin pixel art bleu-gris avec reflet ;
# et la vitesse de séchage selon la météo et Horloge (soleil de jour, nuageux, brouillard, nuit, arrêt s'il repleut).

extends TestBase   # Hérite des outils de vérification communs à tous les tests.

const TUILES: TileSet = preload("res://jeu/monde/tuiles_exterieur.tres")   # Les tuiles extérieures LPC du jeu.

var _sauve: Array = []   # Sauvegarde de l'Horloge et de la Météo avant chaque test.


# Mémorise l'état global (Horloge et Meteo) et met l'Horloge en pause pour contrôler le temps exactement.
func _garder() -> void:   # Appelé au début de chaque test touchant l'heure ou la météo.
	_sauve = [Horloge.heure, Horloge.jour, Horloge.en_pause, Meteo.forcee, Meteo.saison]   # On garde les 5 réglages.
	Horloge.heure = 10.0                                     # Plein jour par défaut pour le test.
	Horloge.jour = 2                                         # Jour 2 (hors prologue).
	Horloge.en_pause = true                                  # Le test avance lui-même l'Horloge.


# Restaure l'état global (Horloge et Meteo) tel qu'il était avant le test.
func _rendre() -> void:   # Appelé à la fin de chaque test pour ne pas gêner les suivants.
	Horloge.heure = float(_sauve[0])                         # On remet l'heure d'origine.
	Horloge.jour = int(_sauve[1])                            # On remet le jour d'origine.
	Horloge.en_pause = bool(_sauve[2])                       # On remet l'état de pause d'origine.
	Meteo.forcee = String(_sauve[3])                         # On remet la météo forcée d'origine.
	Meteo.saison = String(_sauve[4])                         # On remet la saison d'origine.


# Crée une carte de test avec météo, herbe partout, un chemin de terre, et un nœud Flaques piloté par le test.
func _zone_avec_terre(dehors: bool = true) -> Zone:   # Fabrique une petite Zone prête à tester les flaques.
	var zone := Zone.new()                                   # Nouvelle carte de test.
	zone.meteo = "village"                                   # Active la météo du village sur cette carte.
	zone.exterieur = dehors                                  # Dehors (vrai) ou intérieur de bâtiment (faux).
	var sol := TileMapLayer.new()                            # Le calque de fond (herbe rase).
	sol.name = "Sol"                                         # Nom attendu par Zone.
	sol.tile_set = TUILES                                    # Les tuiles LPC.
	for x: int in 20:                                        # Sur 20 colonnes :
		for y: int in 14:                                    # et 14 rangées :
			sol.set_cell(Vector2i(x, y), 0, Vector2i(22, 3)) # on pose l'herbe rase habituelle des cartes.
	zone.add_child(sol)                                      # On ajoute le sol à la Zone.
	var obstacles := TileMapLayer.new()                      # Le calque des obstacles bloquants.
	obstacles.name = "Obstacles"                             # Nom attendu par Zone.
	obstacles.tile_set = TUILES                              # Les tuiles LPC.
	zone.add_child(obstacles)                                # On ajoute les obstacles à la Zone.
	var couche_terre := _ajouter_calque(zone, "Terre")       # Un calque dédié aux chemins de terre.
	var coins_terre: Dictionary = {}                         # Les coins du chemin de terre à peindre.
	Terrain.chemin(coins_terre, [Vector2(1, 7.5), Vector2(18, 7.5)], 3.0)   # Une large bande de terre au milieu.
	Terrain.peindre(couche_terre, coins_terre, Terrain.TERRE)   # On peint la terre avec ses bords naturels.
	var flaques := Flaques.new()                             # Le nœud des flaques à tester.
	zone.add_child(flaques)                                  # Ajouté à la Zone.
	lanceur.add_child(zone)                                  # On installe la Zone dans l'arbre de test.
	var meteo := zone.get_node_or_null("Meteo") as Meteo     # Le nœud Meteo créé par Zone._ready().
	if meteo != null:                                        # S'il est présent :
		meteo.set_process(false)                             # on fige son traitement automatique pendant le test.
	flaques.set_process(false)                               # Le test appelle Flaques._process lui-même.
	return zone                                              # La carte est prête.


# Ajoute un calque TileMapLayer nommé sous les personnages (z_index -10), comme dans les cartes du jeu.
func _ajouter_calque(zone: Zone, nom: String) -> TileMapLayer:   # Utilitaire pour Terre, Eau, HerbeHaute...
	var c := TileMapLayer.new()                              # Nouveau calque de tuiles.
	c.name = nom                                             # Son nom ("Terre", "Eau", "HerbeHaute"...).
	c.tile_set = TUILES                                      # Les tuiles LPC.
	c.z_index = -10                                          # Toujours sous les personnages et les flaques.
	zone.add_child(c)                                        # Ajouté à la carte.
	return c                                                 # On renvoie le calque créé.


# Récupère le nœud Flaques attaché à une Zone.
func _flaques_de(zone: Zone) -> Flaques:   # Raccourci typé pour lire le nœud Flaques.
	return zone.get_node("Flaques") as Flaques               # Renvoie l'instance de Flaques.


# Fait avancer le nœud Flaques d'un nombre de secondes, par petits pas de 0,1 s.
func _avancer_secondes(f: Flaques, secondes: float) -> void:   # Simule l'écoulement d'images successives.
	var pas: int = int(roundf(secondes / 0.1))               # Nombre d'étapes de 0,1 seconde à jouer.
	for _i: int in pas:                                      # À chaque étape :
		f._process(0.1)                                      # on met à jour les flaques.


# ------------------------------------------------------------------ APPARITION PENDANT LA PLUIE

# Pendant la pluie dehors, les flaques apparaissent petit à petit et grossissent ; rien par temps sec ni dedans.
func test_apparition_progressive_dehors_seulement() -> void:   # Vérifie la naissance progressive sous la pluie.
	_garder()                                                # On fige le contexte global.
	Meteo.forcee = "clair"                                   # Beau temps au départ.
	var zone: Zone = _zone_avec_terre(true)                  # Une carte extérieure avec un chemin de terre.
	var f: Flaques = _flaques_de(zone)                       # Le système de flaques de cette carte.
	_avancer_secondes(f, 10.0)                               # 10 secondes par temps clair :
	egal(f.flaques.size(), 0, "Aucune flaque ne doit apparaître par temps clair")   # Toujours sec.
	Meteo.forcee = "brouillard"                              # Même par brouillard sans pluie :
	_avancer_secondes(f, 5.0)                                # 5 secondes plus tard :
	egal(f.flaques.size(), 0, "Aucune flaque ne doit apparaître dans le brouillard sans pluie")   # Toujours sec.
	Meteo.forcee = "pluie"                                   # La pluie commence !
	egal(f.flaques.size(), 0, "Au tout début de la pluie, aucune flaque n'est encore là")   # Pas d'apparition brutale.
	_avancer_secondes(f, 2.2)                                # Après un court moment de pluie :
	var nb_debut: int = f.flaques.size()                     # combien de premières flaques sont nées ?
	var max_possible: int = f.nb_max_flaques()               # plafond prévu sur ce chemin.
	verifier(nb_debut >= 1 and nb_debut < max_possible, "Les flaques doivent apparaître petit à petit (%d sur %d)" % [nb_debut, max_possible])   # Partiel.
	var taille_debut: float = float(f.flaques[0]["taille"])  # Taille de la toute première flaque apparue.
	verifier(taille_debut < 0.7, "Une jeune flaque doit commencer petite (%.2f)" % taille_debut)   # Encore petite.
	_avancer_secondes(f, 25.0)                               # Il pleut plus longtemps :
	verifier(f.flaques.size() > nb_debut, "D'autres flaques doivent apparaître quand la pluie dure")   # Plus nombreuses.
	verifier(is_equal_approx(float(f.flaques[0]["taille"]), 1.0), "La 1re flaque doit avoir atteint sa pleine taille")   # Pleine.
	zone.free()                                              # On nettoie la carte extérieure.
	Meteo.forcee = "orage"                                   # Même en plein orage :
	var interieur: Zone = _zone_avec_terre(false)            # dans une carte d'intérieur (zone.exterieur = false),
	var f_int: Flaques = _flaques_de(interieur)              # ses flaques éventuelles :
	_avancer_secondes(f_int, 15.0)                           # après 15 secondes :
	egal(f_int.flaques.size(), 0, "Aucune flaque ne doit apparaître à l'intérieur d'un bâtiment")   # Zéro dedans.
	interieur.free()                                         # On nettoie l'intérieur.
	_rendre()                                                # On restaure l'horloge et la météo.


# ------------------------------------------------------------------ PLACEMENT SUR LA TERRE UNIQUEMENT

# Les flaques ne vont que sur la terre libre : pas sur l'herbe, l'herbe haute, l'eau, les ponts, les maisons, les objets.
func test_exclusions_terrain_ponts_maisons_objets() -> void:   # Vérifie toutes les zones interdites aux flaques.
	_garder()                                                # On fige l'horloge et la météo.
	Meteo.forcee = "orage"                                   # Orage pour faire apparaître toutes les flaques possibles.
	var zone: Zone = _zone_avec_terre(true)                  # Carte avec une large bande de terre (rangées 6 à 8).
	var herbe_haute: TileMapLayer = _ajouter_calque(zone, "HerbeHaute")   # Calque d'herbe haute posé par-dessus un coin de terre.
	var coins_herbe: Dictionary = {}                         # Coins d'herbe haute.
	Terrain.tache(coins_herbe, Vector2(3, 7.5), Vector2(1.6, 1.6), 1)   # Tache d'herbe haute sur la terre à gauche.
	Terrain.peindre(herbe_haute, coins_herbe, Terrain.HERBE_HAUTE)   # Peinte.
	var calque_eau: TileMapLayer = _ajouter_calque(zone, "Eau")   # Calque d'eau qui coupe la terre.
	var coins_eau: Dictionary = {}                           # Coins du ruisseau.
	Terrain.chemin(coins_eau, [Vector2(8.5, 2), Vector2(8.5, 12)], 2.2)   # Ruisseau vertical au milieu.
	Terrain.peindre(calque_eau, coins_eau, Terrain.EAU)      # Peint.
	var pont: Pont = Pont.poser(zone, 7, 7, 10, 1)           # Un pont qui enjambe le ruisseau et mord sur la terre des rives.
	var maison := Maison.new()                               # Une maison posée sur une partie de la terre.
	maison.largeur = 3                                       # Petite chaumière de 3 cases de large.
	maison.porte_colonne = 1                                 # Porte au milieu.
	maison.position = Vector2(12, 9) * Personnage.TAILLE_CASE   # Son mur couvre x = 12..14, y = 6..8 (en pleine terre).
	zone.add_child(maison)                                   # Posée dans la carte.
	var tonneau: Decor = Decor.poser(zone, "tonneau", Vector2i(16, 7), 0)   # Un décor bloquant sur la terre.
	var touffe_haute: Decor = Decor.poser(zone, "herbe_haute", Vector2i(14, 7), 0)   # Une touffe de haute herbe sur la terre.
	var pomme: ObjetAuSol = ObjetAuSol.poser_objet(zone, "pomme", Vector2i(15, 7), "essai_flaque")   # Un petit objet posé au sol.
	zone.obstacles.set_cell(Vector2i(17, 7), 0, Vector2i(16, 2))   # Un obstacle brut sur le calque Obstacles.
	var passant := Pnj.new()                                 # Un villageois debout sur le chemin de terre :
	ajouter(zone, passant, Vector2i(5, 7))                   # un personnage, lui, n'est pas un obstacle définitif au sol.
	var f: Flaques = _flaques_de(zone)                       # Le système de flaques.
	f.recenser_cases()                                       # On force le recensement complet de la carte.
	verifier(not f.est_sur_terre(Vector2i(2, 1)), "L'herbe rase hors chemin ne doit pas être comptée comme terre")   # Pas terre.
	verifier(f.est_sur_herbe_rase(Vector2i(2, 1)), "L'herbe rase libre doit être reconnue comme herbe rase")   # Herbe rase.
	for c_h: Vector2i in herbe_haute.get_used_cells():       # Chaque case peinte en herbe haute :
		verifier(not f.case_autorisee(c_h), "L'herbe haute (%s) ne doit pas recevoir de flaque" % [c_h])   # Refusée.
	verifier(touffe_haute != null and not f.case_autorisee(Vector2i(14, 7)), "Une touffe d'herbe haute ne doit pas avoir de flaque")   # Touffe exclue.
	for c_e: Vector2i in calque_eau.get_used_cells():        # Chaque case peinte en eau :
		verifier(not f.case_autorisee(c_e), "L'eau (%s) ne doit pas recevoir de flaque" % [c_e])   # Refusée.
	for c_p: Vector2i in pont.cases_tablier():               # Chaque case du tablier du pont :
		verifier(not f.case_autorisee(c_p), "Le tablier du pont (%s) ne doit pas recevoir de flaque" % [c_p])   # Refusée.
	for c_r: Vector2i in pont.cases_rambardes():             # Chaque case des rambardes du pont :
		verifier(not f.case_autorisee(c_r), "Les rambardes du pont (%s) ne doivent pas recevoir de flaque" % [c_r])   # Refusée.
	for c_m: Vector2i in maison.cases_bloquees():            # Chaque case couverte par la maison :
		verifier(not f.case_autorisee(c_m), "La maison (%s) ne doit pas recevoir de flaque" % [c_m])   # Refusée.
	verifier(tonneau != null and not f.case_autorisee(Vector2i(16, 7)), "Un décor (tonneau) ne doit pas avoir de flaque")   # Décor.
	verifier(pomme != null and not f.case_autorisee(Vector2i(15, 7)), "Un objet au sol ne doit pas avoir de flaque")   # Objet.
	verifier(not f.case_autorisee(Vector2i(17, 7)), "Une case d'Obstacles ne doit pas avoir de flaque")   # Obstacle.
	verifier(f.case_autorisee(Vector2i(5, 7)), "Une case de chemin où marche un PNJ reste une terre valide")   # Chemin.
	_avancer_secondes(f, 40.0)                               # On laisse pleuvoir longtemps pour remplir le chemin.
	verifier(f.flaques.size() >= 2, "Des flaques doivent tout de même apparaître sur les cases de terre libres")   # Présentes.
	for flaque: Dictionary in f.flaques:                     # On vérifie chacune des flaques réellement créées :
		var c: Vector2i = flaque["case"]                     # sa case sur la carte,
		verifier(f.case_autorisee(c), "Une flaque a été posée sur une case interdite : %s" % [c])   # toujours valide.
	Sac.reinitialiser()                                      # On remet le sac à neuf après l'objet d'essai.
	zone.free()                                              # On détruit la carte de test.
	_rendre()                                                # On restaure l'état global.


# ------------------------------------------------------------------ SÉCHAGE EN 1 À 2 HEURES DE JEU

# Après la pluie, les flaques rétrécissent selon Horloge et disparaissent toutes entre 1 h et 2 h de jeu.
func test_sechage_en_une_a_deux_heures_de_jeu() -> void:   # Ce test DOIT échouer si on retire le séchage !
	_garder()                                                # Horloge figée à 10 h 00, jour 2.
	Meteo.forcee = "pluie"                                   # Il pleut d'abord pour former de belles flaques.
	var zone: Zone = _zone_avec_terre(true)                  # Carte extérieure avec chemin de terre.
	var f: Flaques = _flaques_de(zone)                       # Le nœud des flaques.
	_avancer_secondes(f, 35.0)                               # Assez de pluie pour atteindre le plafond et la taille 1,0.
	var nb_pleines: int = f.flaques.size()                   # Nombre de flaques formées sous la pluie.
	verifier(nb_pleines >= 4, "Il faut plusieurs flaques bien formées avant de tester le séchage (%d)" % nb_pleines)   # Prérequis.
	for flaque: Dictionary in f.flaques:                     # Au bout de 35 s de pluie :
		flaque["taille"] = 1.0                               # on s'assure qu'elles partent toutes bien pleines (taille 1,0).
	Meteo.forcee = "clair"                                   # LA PLUIE S'ARRÊTE : le beau temps revient.
	_avancer_secondes(f, 1.0)                                # 1 seconde réelle passe, mais l'Horloge est en pause (+0 h) :
	egal(f.flaques.size(), nb_pleines, "Sans avancée de l'Horloge, les flaques ne doivent pas sécher")   # Lié à Horloge.
	Horloge.avancer(0.6)                                     # +0,6 heure de jeu (36 minutes après la pluie) :
	f._process(0.05)                                         # les flaques lisent la nouvelle heure de l'Horloge.
	egal(f.flaques.size(), nb_pleines, "Après 0,6 h de jeu (< 1 h), les flaques pleines sont encore là")   # Pas trop tôt.
	var toutes_retrecies: bool = true                        # Vérifions qu'elles ont toutes commencé à rétrécir :
	var stade_diminue: bool = false                          # et qu'au moins un stade visuel a déjà baissé.
	for flaque: Dictionary in f.flaques:                     # Pour chaque flaque en train de sécher :
		var t: float = float(flaque["taille"])               # sa taille actuelle après 0,6 h,
		if t >= 0.75:                                        # elle aurait dû perdre au moins un quart de son eau :
			toutes_retrecies = false                         # sinon elle n'a pas rétréci !
		if Flaques.stade_taille(t) < Flaques.NB_STADES - 1:  # Son dessin est passé à un stade plus petit que le stade plein :
			stade_diminue = true                             # le rétrécissement est bien visible à l'écran.
	verifier(toutes_retrecies, "Après 0,6 h sans pluie, les flaques doivent rétrécir")   # Rétrécissement réel.
	verifier(stade_diminue, "Le stade visuel des flaques doit diminuer pendant le séchage")   # Rétrécissement dessiné.
	Horloge.avancer(0.35)                                    # Total = 0,95 h de jeu (juste avant 1 heure) :
	f._process(0.05)                                         # mise à jour.
	egal(f.flaques.size(), nb_pleines, "Avant 1 heure de jeu (0,95 h), une flaque pleine ne doit pas encore avoir disparu")   # >= 1 h.
	Horloge.avancer(0.55)                                    # Total = 1,50 h de jeu (au milieu de la fenêtre 1 h - 2 h) :
	f._process(0.05)                                         # mise à jour.
	verifier(f.flaques.size() < nb_pleines or float(f.flaques[0]["taille"]) < 0.25, "Vers 1 h 30, le séchage doit être très avancé")   # En cours.
	Horloge.avancer(0.50)                                    # Total = 2,00 heures de jeu après la fin de la pluie :
	f._process(0.05)                                         # mise à jour finale.
	egal(f.flaques.size(), 0, "Après 2 heures de jeu sans pluie, toutes les flaques doivent avoir séché et disparu")   # Tout est sec !
	Horloge.heure = 23.2                                     # Vérifions aussi le séchage à cheval sur MINUIT :
	Meteo.forcee = "pluie"                                   # une averse de nuit...
	_avancer_secondes(f, 10.0)                               # fait naître des flaques,
	verifier(not f.flaques.is_empty(), "Des flaques doivent naître aussi sous une pluie de nuit")   # nées,
	for flaque: Dictionary in f.flaques:                     # On part de flaques bien remplies :
		flaque["taille"] = 1.0                               # toutes pleines à la fin de l'averse.
	Meteo.forcee = "clair"                                   # puis le ciel se dégage à 23 h 12,
	Horloge.avancer(2.0)                                     # 2 heures passent (il est 01 h 12 le lendemain, encore la nuit) :
	f._process(0.05)                                         # mise à jour après minuit.
	verifier(not f.flaques.is_empty() and float(f.flaques[0]["taille"]) < 1.0, "La nuit, les flaques sèchent plus lentement qu'en plein jour")   # Rétrécissent sans finir en 2 h.
	Horloge.avancer(3.0)                                     # 3 heures de nuit en plus (5 h au total, il est 04 h 12) :
	f._process(0.05)                                         # mise à jour finale avant l'aube.
	egal(f.flaques.size(), 0, "Le séchage de nuit doit finir sans erreur même quand minuit passe")   # Sec après minuit.
	zone.free()                                              # Nettoyage de la carte.
	_rendre()                                                # Restauration de l'état global.


# ------------------------------------------------------------------ RONDS DE GOUTTES ET DESSIN PIXEL ART

# Quand il pleut, les gouttes font des ronds dans les flaques ; plus de nouveaux ronds après ; pixel art bleu-gris + reflet.
func test_ronds_de_gouttes_et_rendu_pixel_art() -> void:   # Vérifie les ronds sous la pluie et l'aspect des images.
	_garder()                                                # Contexte figé.
	Meteo.forcee = "pluie"                                   # Il pleut.
	var zone: Zone = _zone_avec_terre(true)                  # Carte extérieure avec terre.
	var f: Flaques = _flaques_de(zone)                       # Le nœud des flaques.
	_avancer_secondes(f, 12.0)                               # Les flaques grandissent et reçoivent des gouttes.
	verifier(f.nb_ronds_crees >= 5, "Sous la pluie, des gouttes doivent faire des ronds dans les flaques (%d)" % f.nb_ronds_crees)   # Ronds créés.
	verifier(not f.ronds.is_empty(), "Il doit y avoir des ronds visibles pendant qu'il pleut")   # Ronds actifs.
	for rond: Dictionary in f.ronds:                         # Chaque rond en cours :
		var c: Vector2i = rond["case"]                       # la case de sa flaque,
		verifier(f.a_flaque(c), "Chaque rond de goutte doit se trouver dans une vraie flaque")   # bien dedans.
	Meteo.forcee = "clair"                                   # La pluie s'arrête :
	_avancer_secondes(f, 0.8)                                # les derniers ronds finissent de s'estomper (sans avancer Horloge).
	egal(f.ronds.size(), 0, "Après la pluie, il ne doit plus y avoir de ronds de gouttes dans les flaques")   # Calme plat.
	var compteur_apres: int = f.nb_ronds_crees               # On note le compteur une fois la pluie finie.
	_avancer_secondes(f, 2.0)                                # 2 secondes de plus par beau temps (les flaques sont toujours là) :
	egal(f.nb_ronds_crees, compteur_apres, "Aucun nouveau rond ne doit naître quand il ne pleut plus")   # Plus une goutte.
	for forme: int in Flaques.CUVETTES.size():               # Vérifions les images pixel art des 6 formes :
		var img_petite: Image = Flaques.texture_flaque(forme, 1).get_image()   # l'image rétrécie (stade 1),
		var img_grande: Image = Flaques.texture_flaque(forme, 4).get_image()   # l'image pleine (stade 4).
		var px_petite: int = _compter_pixels_visibles(img_petite)   # Nombre de pixels d'eau au stade rétréci.
		var px_grande: int = _compter_pixels_visibles(img_grande)   # Nombre de pixels d'eau au stade plein.
		verifier(px_grande > px_petite and px_petite >= 2, "Forme %d : la flaque doit rétrécir en pixels (%d -> %d)" % [forme, px_grande, px_petite])   # Rétrécit.
		verifier(_verifier_couleurs_flaque(img_grande), "Forme %d : doit être bleu-gris semi-transparente avec un reflet clair" % forme)   # Couleurs.
	zone.free()                                              # On libère la carte.
	_rendre()                                                # On restaure l'état global.


# Compte combien de pixels ont une transparence non nulle dans une petite image de flaque.
func _compter_pixels_visibles(img: Image) -> int:   # Sert à mesurer le rétrécissement réel en pixels.
	var compte: int = 0                                      # Total des pixels allumés.
	for y: int in img.get_height():                          # Chaque ligne :
		for x: int in img.get_width():                       # chaque colonne :
			if img.get_pixel(x, y).a > 0.01:                 # si le pixel n'est pas vide :
				compte += 1                                  # on le compte.
	return compte                                            # Nombre de pixels dessinés.


# Vérifie qu'une image de flaque est bien bleu-gris semi-transparente et possède un reflet plus clair.
func _verifier_couleurs_flaque(img: Image) -> bool:   # Contrôle la palette discrète et la présence du reflet.
	var vu_eau_bleu_gris: bool = false                       # Vrai si on voit l'eau bleu-gris semi-transparente.
	var vu_reflet: bool = false                              # Vrai si on voit au moins un pixel de reflet clair.
	for y: int in img.get_height():                          # Pour chaque ligne de l'image :
		for x: int in img.get_width():                       # pour chaque colonne :
			var c: Color = img.get_pixel(x, y)               # couleur du pixel,
			if c.a <= 0.01:                                  # pixel transparent autour de la forme :
				continue                                     # on l'ignore.
			if c.a > 0.80:                                   # Trop opaque (ne serait plus semi-transparent et discret) :
				return false                                 # refusé.
			if c.b <= c.r:                                   # Pas assez bleuté (doit tirer sur le bleu-gris) :
				return false                                 # refusé.
			if c.get_luminance() > 0.80:                     # Pixel très clair :
				vu_reflet = true                             # c'est le léger reflet !
			else:                                            # Pixel plus doux :
				vu_eau_bleu_gris = true                      # c'est l'eau bleu-gris de la flaque.
	return vu_eau_bleu_gris and vu_reflet                    # Il faut à la fois l'eau bleu-gris et son léger reflet.


# ------------------------------------------------------------------ INTÉGRATION AU BAC À SABLE MÉTÉO

# Le bac à sable météo embarque bien le nœud Flaques, qui mouille ses chemins sous la pluie et sèche ensuite.
func test_bac_a_sable_meteo_integre_les_flaques() -> void:   # Vérifie l'intégration dans jeu/essai/bac_a_sable_meteo.gd.
	_garder()                                                # Contexte figé.
	Meteo.forcee = "pluie"                                   # On teste l'arrivée de la pluie au bac à sable météo.
	var scene := load(VillageEssai.METEO) as PackedScene     # La scène du bac à sable météo.
	var bac: Zone = scene.instantiate() as Zone              # Instanciée.
	lanceur.add_child(bac)                                   # Ajoutée à l'arbre pour lancer son _ready().
	var f: Flaques = bac.get_node_or_null("Flaques") as Flaques   # On cherche le nœud Flaques dans la carte.
	verifier(f != null, "Le bac à sable météo doit contenir un nœud Flaques")   # Doit exister.
	if f != null:                                            # S'il est bien là :
		f.set_process(false)                                 # on le pilote directement pour le test,
		verifier(f.cases_terre().size() >= 30, "Les chemins et la place du bac à sable météo doivent offrir des cases de terre")   # Chemins vus.
		verifier(not f.case_autorisee(Vector2i(16, 17)), "Le puits de la place ne doit pas recevoir de flaque")   # Puits exclu.
		verifier(not f.case_autorisee(Vector2i(11, 13)), "Le banc ne doit pas recevoir de flaque")   # Banc exclu.
		verifier(not f.case_autorisee(Vector2i(20, 14)), "La caisse de légumes de Tom ne doit pas recevoir de flaque")   # Caisse exclue.
		_avancer_secondes(f, 20.0)                           # Il pleut 20 secondes sur le bac à sable :
		verifier(f.flaques.size() >= 5, "Des flaques doivent apparaître sur la rue et la place du bac à sable météo")   # Flaques présentes.
		Meteo.forcee = "clair"                               # Retour au beau temps :
		Horloge.avancer(2.0)                                 # +2 h (comme la touche F12 du bac à sable),
		f._process(0.05)                                     # mise à jour des flaques :
		egal(f.flaques.size(), 0, "Au bac à sable météo, +2 h par temps clair doit sécher toutes les flaques")   # Tout a séché.
	bac.free()                                               # On referme le bac à sable météo.
	_rendre()                                                # On restaure l'état global.


# ------------------------------------------------------------------ 3 TAILLES, HERBE RASE (~1/6) ET SÉCHAGE SELON LA MÉTÉO

# Vérifie les 3 tailles (petite, moyenne, grande), la part (~1/6) sur herbe rase, et la vitesse de séchage selon météo/heure.
func test_tailles_herbe_rase_et_sechage_selon_meteo() -> void:   # Contrôle les 3 gabarits, l'herbe rase et le séchage météo.
	_garder()                                                # On fige l'Horloge (10 h, jour) et la Météo.
	for forme: int in Flaques.CUVETTES.size():               # Pour chacune des 6 formes de cuvette :
		var img_p: Image = Flaques.texture_flaque(forme, 4, 0).get_image()   # petite flaque pleine,
		var img_m: Image = Flaques.texture_flaque(forme, 4, 1).get_image()   # moyenne flaque pleine,
		var img_g: Image = Flaques.texture_flaque(forme, 4, 2).get_image()   # grande flaque pleine.
		var px_p: int = _compter_pixels_visibles(img_p)      # Nombre de pixels visibles (petite).
		var px_m: int = _compter_pixels_visibles(img_m)      # Nombre de pixels visibles (moyenne).
		var px_g: int = _compter_pixels_visibles(img_g)      # Nombre de pixels visibles (grande).
		verifier(px_p < px_m and px_m < px_g, "Forme %d : les 3 tailles doivent être distinctes (%d < %d < %d)" % [forme, px_p, px_m, px_g])   # Ordre strict.
		verifier(_verifier_couleurs_flaque(img_p), "Forme %d (petite) : palette bleu-gris + reflet attendue" % forme)   # Couleurs OK.
		verifier(_verifier_couleurs_flaque(img_g), "Forme %d (grande) : palette bleu-gris + reflet attendue" % forme)   # Couleurs OK.
	var zone := Zone.new()                                   # Grande carte d'essai avec chemin large et herbe rase :
	zone.meteo = "village"                                   # météo activée,
	zone.exterieur = true                                    # en extérieur.
	var sol := TileMapLayer.new()                            # Calque d'herbe rase de fond.
	sol.name = "Sol"                                         # Nom attendu par Zone.
	sol.tile_set = TUILES                                    # Les tuiles LPC.
	for x: int in 30:                                        # Sur 30 colonnes :
		for y: int in 20:                                    # et 20 rangées :
			sol.set_cell(Vector2i(x, y), 0, Vector2i(22, 3)) # herbe rase partout au sol.
	zone.add_child(sol)                                      # Ajouté à la Zone.
	var obs := TileMapLayer.new()                            # Calque Obstacles vide.
	obs.name = "Obstacles"                                   # Nom attendu par Zone.
	obs.tile_set = TUILES                                    # Les tuiles LPC.
	zone.add_child(obs)                                      # Ajouté à la Zone.
	var couche_terre := _ajouter_calque(zone, "Terre")       # Chemin de terre bien large pour générer ~25 flaques :
	var coins_terre: Dictionary = {}                         # coins du chemin,
	Terrain.chemin(coins_terre, [Vector2(2, 10.0), Vector2(27, 10.0)], 4.5)   # large allée de terre au centre,
	Terrain.peindre(couche_terre, coins_terre, Terrain.TERRE)   # peinte avec bords naturels.
	var calque_herbe_haute := _ajouter_calque(zone, "HerbeHaute")   # Zone d'herbe haute interdite aux flaques :
	var coins_hh: Dictionary = {}                            # coins d'herbe haute,
	Terrain.tache(coins_hh, Vector2(6, 4), Vector2(2.5, 2.0), 1)   # tache d'herbe haute,
	Terrain.peindre(calque_herbe_haute, coins_hh, Terrain.HERBE_HAUTE)   # peinte.
	var f := Flaques.new()                                   # Le nœud Flaques à tester.
	zone.add_child(f)                                        # Ajouté à la Zone.
	lanceur.add_child(zone)                                  # Carte montée dans l'arbre de test.
	var meteo := zone.get_node_or_null("Meteo") as Meteo     # Nœud Meteo de la Zone :
	if meteo != null:                                        # s'il existe :
		meteo.set_process(false)                             # on pilote Meteo.forcee manuellement.
	f.set_process(false)                                     # Le test pilote Flaques._process directement.
	Meteo.forcee = "pluie"                                   # Il pleut longtemps pour remplir la carte :
	_avancer_secondes(f, 45.0)                               # ~25 flaques apparaissent.
	var gabarits_vus: Dictionary = {}                        # Pour vérifier que les 3 tailles sont bien tirées au sort.
	var nb_terre: int = 0                                    # Nombre de flaques posées sur les chemins de terre.
	var nb_herbe: int = 0                                    # Nombre de flaques posées sur l'herbe rase.
	for flaque: Dictionary in f.flaques:                     # Pour chaque flaque créée :
		var c: Vector2i = flaque["case"]                     # sa case,
		gabarits_vus[int(flaque["gabarit"])] = true          # on note sa catégorie de taille (0, 1 ou 2),
		if f.est_sur_terre(c):                               # si elle est sur la terre :
			nb_terre += 1                                    # comptée en terre,
		elif f.est_sur_herbe_rase(c):                        # si elle est sur l'herbe rase :
			nb_herbe += 1                                    # comptée en herbe rase,
		verifier(not calque_herbe_haute.get_used_cells().has(c), "Aucune flaque ne doit aller sur l'herbe haute")   # Interdit.
	egal(gabarits_vus.size(), 3, "Les 3 tailles de flaques (petite, moyenne, grande) doivent apparaître")   # 3 gabarits présents.
	verifier(nb_terre > nb_herbe and nb_herbe >= 1, "Surtout sur la terre (%d) et quelques-unes sur l'herbe rase (%d)" % [nb_terre, nb_herbe])   # Répartition.
	var part_herbe: float = float(nb_herbe) / float(maxi(1, nb_terre + nb_herbe))   # Part réelle sur l'herbe rase.
	verifier(part_herbe >= 0.04 and part_herbe <= 0.40, "La part sur herbe rase doit rester proche de 1/6 (%.2f)" % part_herbe)   # Environ 1/6.
	var cible: Dictionary = f.flaques[0]                     # On mesure la vitesse de séchage sur une flaque pleine :
	var duree_ref: float = float(cible["duree_sechage"])     # sa durée de référence au soleil de jour.
	Horloge.heure = 10.0                                     # Plein jour :
	f._derniere_heure_totale = float(Horloge.jour) * 24.0 + Horloge.heure   # on cale le repère de l'horloge sur 10 h 00.
	Meteo.forcee = "clair"                                   # grand soleil :
	cible["taille"] = 1.0                                    # 1) Soleil de jour (clair, 10 h) :
	Horloge.avancer(0.4)                                     # +0,4 h :
	f._process(0.05)                                         # mise à jour :
	var perte_clair_jour: float = 1.0 - float(cible["taille"])   # quantité évaporée au soleil.
	cible["taille"] = 1.0                                    # 2) Temps nuageux de jour (nuageux, 10 h 24) :
	Meteo.forcee = "nuageux"                                 # ciel couvert :
	Horloge.avancer(0.4)                                     # +0,4 h :
	f._process(0.05)                                         # mise à jour :
	var perte_nuageux: float = 1.0 - float(cible["taille"])  # quantité évaporée sous les nuages.
	cible["taille"] = 1.0                                    # 3) Brouillard de jour (brouillard, 10 h 48) :
	Meteo.forcee = "brouillard"                              # brouillard humide :
	Horloge.avancer(0.4)                                     # +0,4 h :
	f._process(0.05)                                         # mise à jour :
	var perte_brouillard: float = 1.0 - float(cible["taille"])   # quantité évaporée dans le brouillard.
	Horloge.heure = 23.0                                     # 4) Nuit claire (23 h) :
	f._derniere_heure_totale = float(Horloge.jour) * 24.0 + Horloge.heure   # on cale le repère sur 23 h 00 sans saut.
	Meteo.forcee = "clair"                                   # ciel dégagé la nuit :
	cible["taille"] = 1.0                                    # flaque remise pleine,
	Horloge.avancer(0.4)                                     # +0,4 h de nuit :
	f._process(0.05)                                         # mise à jour :
	var perte_nuit: float = 1.0 - float(cible["taille"])     # quantité évaporée la nuit.
	verifier(perte_clair_jour > perte_nuageux, "Le soleil de jour (%.3f) doit sécher plus vite que les nuages (%.3f)" % [perte_clair_jour, perte_nuageux])   # Soleil > nuageux.
	verifier(perte_nuageux > perte_brouillard, "Un temps nuageux (%.3f) doit sécher plus vite que le brouillard (%.3f)" % [perte_nuageux, perte_brouillard])   # Nuageux > brouillard.
	verifier(perte_clair_jour > perte_nuit and perte_nuit > 0.0, "La nuit (%.3f) doit sécher plus lentement que le jour (%.3f)" % [perte_nuit, perte_clair_jour])   # Jour > nuit.
	verifier(is_equal_approx(perte_clair_jour, 0.4 / duree_ref), "Au soleil de jour, la vitesse de séchage doit être de 1,0")   # Référence exacte.
	cible["taille"] = 0.45                                   # 5) Arrêt du séchage s'il repleut :
	Horloge.heure = 11.0                                     # en plein jour,
	f._derniere_heure_totale = float(Horloge.jour) * 24.0 + Horloge.heure   # on cale le repère sur 11 h 00.
	Meteo.forcee = "pluie"                                   # il se remet à pleuvoir !
	egal(f.vitesse_sechage(), 0.0, "S'il repleut, la vitesse de séchage doit tomber à 0")   # Vitesse nulle.
	Horloge.avancer(1.0)                                     # 1 heure passe sous la pluie :
	f._process(0.05)                                         # mise à jour sous la pluie :
	verifier(float(cible["taille"]) > 0.45, "S'il repleut, la flaque ne doit plus sécher mais regrossir (%.2f)" % float(cible["taille"]))   # Regrossit au lieu de sécher.
	zone.free()                                              # Nettoyage de la carte de test.
	_rendre()                                                # Restauration de l'Horloge et de la Météo.


# ------------------------------------------------------------------ INTÉGRATION DANS VALCREUX, CHAMPS ET LISIÈRE

# Chaque carte dehors a un nœud Flaques, aucune case autorisée n'est sous un objet/bâtiment/eau/pont, et rien dedans.
func test_cartes_du_jeu_integrent_les_flaques() -> void:   # Vérifie les flaques sur Valcreux, les champs, la lisière et les intérieurs.
	_garder()                                                # On fige l'Horloge et la Météo avant de tester les cartes.
	var cartes_dehors: Array[String] = [                     # Les 3 cartes extérieures du vrai jeu :
		"res://jeu/cartes/valcreux/valcreux.tscn",           # Valcreux,
		"res://jeu/cartes/valcreux/champs.tscn",             # Champs et moulin,
		"res://jeu/cartes/valcreux/lisiere.tscn",            # La Lisière.
	]                                                        # Fin de la liste des cartes extérieures.
	for chemin: String in cartes_dehors:                     # Pour chacune des 3 cartes extérieures :
		Meteo.forcee = "clair"                               # Temps clair au chargement de la carte.
		var scene := load(chemin) as PackedScene             # On charge la scène de la carte.
		var carte: Zone = scene.instantiate() as Zone        # On instancie la Zone.
		lanceur.add_child(carte)                             # On l'ajoute à l'arbre pour lancer son _ready().
		verifier(carte.exterieur, "%s doit être une carte extérieure" % chemin)   # Bien dehors.
		var f: Flaques = carte.get_node_or_null("Flaques") as Flaques   # On cherche le nœud Flaques dans la carte.
		verifier(f != null, "%s doit contenir un nœud Flaques" % chemin)   # Doit exister (échoue si retiré).
		if f != null:                                        # Si le nœud Flaques est bien présent :
			var m: Meteo = carte.get_node_or_null("Meteo") as Meteo   # Le nœud Meteo de la carte,
			if m != null:                                    # s'il existe :
				m.set_process(false)                         # on le fige pour piloter Meteo.forcee dans le test.
			f.set_process(false)                             # Le test pilote Flaques._process lui-même.
			f.recenser_cases()                               # On recense toutes les cases autorisées de la carte.
			verifier(f.cases_terre().size() >= 20, "%s doit avoir des chemins de terre pour les flaques" % chemin)   # Chemins vus.
			for enfant: Node in carte.get_children():        # On vérifie tous les éléments de la carte :
				if enfant is Maison:                         # Bâtiment :
					var maison: Maison = enfant as Maison    # aucune case du mur ne doit recevoir de flaque.
					for c: Vector2i in maison.cases_bloquees():   # Pour chaque case bloquée par la maison :
						verifier(not f.case_autorisee(c), "%s : flaque autorisée sous une maison en %s" % [chemin, c])   # Interdit.
				elif enfant is Pont:                         # Pont :
					var pont: Pont = enfant as Pont          # ni le tablier ni les rambardes ne doivent être autorisés.
					for c: Vector2i in pont.cases_tablier(): # Pour chaque case du tablier du pont :
						verifier(not f.case_autorisee(c), "%s : flaque autorisée sur un pont en %s" % [chemin, c])   # Interdit.
					for c: Vector2i in pont.cases_rambardes():   # Pour chaque case de rambarde :
						verifier(not f.case_autorisee(c), "%s : flaque autorisée sous une rambarde en %s" % [chemin, c])   # Interdit.
				elif enfant is Decor and not (enfant is Animal):   # Décor ou objet au sol (hors animaux mobiles) :
					var decor: Decor = enfant as Decor       # aucune case couverte ou bloquée par l'objet.
					for c: Vector2i in decor.cases_couvertes():   # Pour chaque case couverte par le décor :
						verifier(not f.case_autorisee(c), "%s : flaque autorisée sous un objet (%s) en %s" % [chemin, decor.type, c])   # Interdit.
					for c: Vector2i in decor.cases_bloquees():    # Pour chaque case bloquée par le décor :
						verifier(not f.case_autorisee(c), "%s : flaque autorisée sur un objet bloquant (%s) en %s" % [chemin, decor.type, c])   # Interdit.
				elif enfant is TileMapLayer:                 # Calque de tuiles interdit :
					var couche: TileMapLayer = enfant as TileMapLayer   # calque à inspecter.
					if couche.name in ["Eau", "HerbeHaute", "Obstacles"]:   # Eau, herbe haute ou obstacles :
						for c: Vector2i in couche.get_used_cells():   # pour chaque case peinte dessus :
							verifier(not f.case_autorisee(c), "%s : flaque autorisée sur %s en %s" % [chemin, couche.name, c])   # Interdit.
			Meteo.forcee = "pluie"                           # Il pleut sur la carte :
			_avancer_secondes(f, 20.0)                       # après 20 secondes de pluie :
			verifier(f.flaques.size() >= 3, "%s : des flaques doivent apparaître sous la pluie" % chemin)   # Flaques nées.
			for flaque: Dictionary in f.flaques:             # Chaque flaque réellement apparue :
				var c_flaque: Vector2i = flaque["case"] as Vector2i   # sa case sur la carte,
				verifier(f.case_autorisee(c_flaque), "%s : flaque apparue sur une case interdite %s" % [chemin, c_flaque])   # Valide.
			Meteo.forcee = "clair"                           # Le beau temps revient :
			Horloge.avancer(2.0)                             # +2 heures de jeu :
			f._process(0.05)                                 # mise à jour du séchage :
			egal(f.flaques.size(), 0, "%s : après +2 h de soleil, les flaques doivent avoir séché" % chemin)   # Tout est sec.
		carte.free()                                         # On libère la carte extérieure.
	var dossier_interieurs: String = "res://jeu/cartes/valcreux/interieurs/"   # Dossier de tous les intérieurs du jeu.
	for fichier: String in DirAccess.get_files_at(dossier_interieurs):   # Pour chaque fichier du dossier :
		if not fichier.ends_with(".tscn"):                   # On ne garde que les scènes d'intérieurs :
			continue                                         # on ignore les scripts et fichiers .uid.
		var scene_int := load(dossier_interieurs + fichier) as PackedScene   # Scène de l'intérieur.
		var interieur: Zone = scene_int.instantiate() as Zone   # Instanciée.
		lanceur.add_child(interieur)                         # Ajoutée à l'arbre pour lancer son _ready().
		verifier(not interieur.exterieur, "%s doit rester un intérieur (exterieur = false)" % fichier)   # Bien dedans.
		egal(interieur.get_node_or_null("Flaques"), null, "%s : un intérieur ne doit pas avoir de nœud Flaques" % fichier)   # Pas de flaques dedans.
		interieur.free()                                     # On libère l'intérieur.
	_rendre()                                                # On restaure l'Horloge et la Météo.
