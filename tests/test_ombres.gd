# test_ombres.gd : les OMBRES qui suivent l'heure (jeu/monde/ombres.gd), essayées au bac à sable (F2 puis le chemin de l'est du village d'essai).
# On vérifie : l'ombre est plus courte à midi que le matin et le soir ; elle part à l'ouest le matin et à l'est
# le soir ; la nuit, elle est presque invisible et toute droite ; elle change sans saut ; elle est dessinée SOUS
# les personnages et les objets ; pas d'ombre de soleil dans une maison ; la règle du catalogue ; et c'est rapide.

extends TestBase


# Une petite carte AVEC les ombres (dehors ou dedans), ajoutée au jeu.
func _zone_avec_ombres(dehors := true) -> Zone:
	var zone := Zone.new()                                       # Une carte vide...
	zone.ombres = true                                           # ... avec les ombres (à régler AVANT de l'ajouter),
	zone.exterieur = dehors                                      # ... dehors ou dedans.
	var sol := TileMapLayer.new()                                # Un sol d'herbe (il donne la taille de la carte).
	sol.name = "Sol"
	sol.tile_set = load("res://jeu/monde/tuiles_exterieur.tres")
	for x in 20:
		for y in 15:
			sol.set_cell(Vector2i(x, y), 0, Vector2i(21, 11))
	zone.add_child(sol)
	lanceur.add_child(zone)                                      # Dans le jeu (cela crée le nœud des ombres).
	return zone


# ------------------------------------------------------------------ LE SOLEIL

func test_midi_plus_court_que_matin_et_soir() -> void:
	var matin := Ombres.longueur(Ombres.soleil(7.0))             # La longueur de l'ombre à 7 h...
	var midi := Ombres.longueur(Ombres.soleil(12.0))             # ... à midi...
	var soir := Ombres.longueur(Ombres.soleil(18.0))             # ... et à 18 h.
	verifier(midi < matin * 0.6, "À midi l'ombre n'est pas plus courte que le matin (midi %.2f, matin %.2f)" % [midi, matin])
	verifier(midi < soir * 0.6, "À midi l'ombre n'est pas plus courte que le soir (midi %.2f, soir %.2f)" % [midi, soir])


func test_matin_vers_l_ouest_soir_vers_l_est() -> void:
	var matin: float = Ombres.soleil(7.0)["penche"]              # De quel côté part l'ombre à 7 h...
	var soir: float = Ombres.soleil(18.0)["penche"]              # ... et à 18 h.
	verifier(matin < -0.3, "Le matin, l'ombre ne part pas vers l'ouest (à gauche) : %.2f" % matin)
	verifier(soir > 0.3, "Le soir, l'ombre ne part pas vers l'est (à droite) : %.2f" % soir)
	verifier(absf(matin + soir) < 0.15, "Matin et soir ne sont pas opposés (%.2f et %.2f)" % [matin, soir])


func test_nuit_presque_invisible() -> void:
	var jour: float = Ombres.soleil(12.0)["opacite"]             # La force de l'ombre à midi.
	for lune in [0.0, 1.0]:                                      # Sans lune, puis pleine lune :
		var nuit := Ombres.soleil(23.0, lune)                    #   l'ombre à 23 h.
		verifier(nuit["opacite"] < 0.12, "La nuit, l'ombre est trop forte (%.2f, lune %.0f)" % [nuit["opacite"], lune])
		verifier(nuit["opacite"] < jour / 3.0, "La nuit, l'ombre n'est pas bien plus faible que le jour")
		verifier(absf(nuit["penche"]) < 0.02, "La nuit, l'ombre n'est pas droite (%.2f)" % nuit["penche"])
	verifier(Ombres.soleil(23.0, 1.0)["opacite"] > Ombres.soleil(23.0, 0.0)["opacite"], "La pleine lune ne donne pas d'ombre légère")


func test_change_sans_saut() -> void:
	var avant := Ombres.soleil(0.0)                              # L'ombre à minuit...
	var h := 0.0
	while h < 24.0:                                              # ... puis toutes les 36 secondes du jeu, sur 24 heures :
		h += 0.01
		var s := Ombres.soleil(fposmod(h, 24.0))
		for cle in ["penche", "ecrase", "opacite"]:              # Rien ne doit sauter d'un coup.
			if absf(s[cle] - avant[cle]) > 0.02:
				verifier(false, "Saut de « %s » à %.2f h (%.3f -> %.3f)" % [cle, h, avant[cle], s[cle]])
				return
		avant = s


# ------------------------------------------------------------------ DANS LA CARTE

func test_ombre_sous_personnages_et_objets() -> void:
	var zone := _zone_avec_ombres()
	var ombres: Ombres = zone.get_node_or_null("Ombres")         # Le nœud qui dessine toutes les ombres.
	verifier(ombres != null, "Pas de nœud d'ombres dans une carte qui les demande")
	if ombres == null:
		return
	var sapin := Decor.poser(zone, "sapin", Vector2i(5, 8))      # Un grand arbre...
	var perso := ajouter(zone, Personnage.new(), Vector2i(9, 8)) # ... et un personnage.
	ombres.recenser()                                            # (le jeu le fait tout seul à l'image suivante)
	verifier(ombres.personnages.has(perso), "Le personnage n'a pas d'ombre")
	var du_sapin := ombres.porteurs.filter(func(p): return p["noeud"] == sapin)
	verifier(du_sapin.size() == 1, "Le sapin n'a pas d'ombre")
	if du_sapin.size() == 1:                                     # L'ombre part bien du pied de l'arbre (collée au sol).
		egal(du_sapin[0]["pied"], sapin.position, "L'ombre du sapin ne part pas de son pied")
	# L'ORDRE DE DESSIN : le sol (-10) < l'ombre < les objets plats (-5) < les personnages et les objets (0).
	verifier(ombres.z_as_relative and ombres.z_index > zone.sol.z_index, "L'ombre est sous le sol (invisible)")
	verifier(ombres.z_index < Decor.Z_AU_SOL, "L'ombre passe sur les objets plats")
	verifier(ombres.z_index < perso.z_index, "L'ombre est dessinée PAR-DESSUS le personnage")
	verifier(ombres.z_index < sapin.z_index, "L'ombre est dessinée PAR-DESSUS l'arbre")
	for m in [Maison.new()]:                                     # Une maison : son toit et ses murs doivent rester devant l'ombre.
		m.position = Vector2(2, 5) * 32
		zone.add_child(m)
		verifier(ombres.z_index < m.z_index and m.toit.z_index >= 0, "L'ombre passe sur un toit")


func test_pas_d_ombre_de_soleil_dans_une_maison() -> void:
	var zone := _zone_avec_ombres(false)                         # Une carte « dedans ».
	var ombres: Ombres = zone.get_node_or_null("Ombres")
	if ombres == null:
		verifier(false, "Pas de nœud d'ombres")
		return
	Decor.poser(zone, "horloge", Vector2i(5, 8))                 # Un grand meuble...
	Decor.poser(zone, "sapin", Vector2i(8, 8))                   # ... et même un sapin (pour le test).
	var perso := ajouter(zone, Personnage.new(), Vector2i(10, 8))   # Un personnage.
	ombres.recenser()
	egal(ombres.porteurs.size(), 0, "Des ombres de soleil dans une maison")
	verifier(ombres.personnages.has(perso), "Pas de petite ombre ronde sous le personnage dans la maison")
	for h in [7.0, 12.0, 23.0]:                                  # Dedans, l'ombre ne change pas avec l'heure.
		var sauve := Horloge.heure
		Horloge.heure = h
		ombres._process(0.016)
		Horloge.heure = sauve
		verifier(is_equal_approx(ombres.self_modulate.a, Ombres.OPACITE_INTERIEUR), "Dans la maison, l'ombre change avec l'heure (%.0f h)" % h)


# Depuis le 08/12 (« tout ce qui est posé a une ombre ») : les ombres sont là PARTOUT par défaut.
func test_allumees_partout_par_defaut() -> void:
	var zone := creer_zone()                                     # Une carte normale...
	verifier(zone.get_node_or_null("Ombres") != null, "Une carte normale n'a pas d'ombres (elles doivent être là par défaut)")
	var bac: Zone = load("res://jeu/essai/bac_a_sable.tscn").instantiate()   # Le bac à sable...
	verifier(bac.ombres, "Le bac à sable n'a pas les ombres")    # ... les a.
	bac.free()
	var valcreux: Zone = load("res://jeu/cartes/valcreux/valcreux.tscn").instantiate()  # Valcreux : ombres activées (2026-12-06).
	(Engine.get_main_loop() as SceneTree).root.add_child(valcreux)   # Ajoutée au jeu : _ready active les ombres.
	verifier(valcreux.ombres, "Valcreux n'a pas les ombres")
	valcreux.free()


func test_regle_du_catalogue() -> void:
	var oui := ["chene", "sapin", "puits", "lampadaire", "statue", "tonneaux", "rondins", "tas_de_rondins"]   # Objets hauts (et rondins en biais) : une ombre de leur forme.
	var non := ["fleurs_rouges", "tonneau", "tombe", "lit", "roue_a_aubes", "ponton", "cloture_h"]  # Plats, petits, dedans, animés...
	for nom in oui:
		verifier(Ombres.a_une_ombre(CatalogueDecors.fiche(nom), CatalogueDecors.region_de(nom, 0)), "« %s » n'a pas d'ombre" % nom)
	for nom in non:
		verifier(not Ombres.a_une_ombre(CatalogueDecors.fiche(nom), CatalogueDecors.region_de(nom, 0)), "« %s » a une ombre (il ne devrait pas)" % nom)


func test_rapide_avec_400_decors() -> void:
	var zone := _zone_avec_ombres()
	var ombres: Ombres = zone.get_node("Ombres")
	var noms := ["chene", "sapin", "pommier", "jeune_arbre", "tonneaux", "statue", "buisson", "lampadaire"]
	var n := 0
	for i in 400:                                                # 400 décors, comme Valcreux (sans se gêner).
		var d := Decor.new()
		d.type = noms[i % noms.size()]
		d.position = Vector2((i % 40) * 96, (i / 40) * 160 + 160)
		zone.add_child(d)
		n += 1
	var depart := Time.get_ticks_usec()
	ombres.recenser()                                            # La liste des ombres (une fois en arrivant).
	var recensement := (Time.get_ticks_usec() - depart) / 1000.0
	verifier(ombres.porteurs.size() == n, "Pas une ombre par décor (%d sur %d)" % [ombres.porteurs.size(), n])
	verifier(recensement < 300.0, "La liste des ombres est trop lente à faire (%.0f ms)" % recensement)
	var sauve := Horloge.heure                                   # (l'heure d'avant, rendue à la fin)
	depart = Time.get_ticks_usec()
	for i in 600:                                                # 10 secondes de jeu (le soleil avance vite exprès).
		Horloge.heure = 6.0 + i * 0.02
		ombres._process(1.0 / 60.0)
	var par_image := (Time.get_ticks_usec() - depart) / 600.0 / 1000.0
	Horloge.heure = sauve
	verifier(par_image < 0.5, "Les ombres coûtent trop cher à chaque image (%.3f ms)" % par_image)
	print("    (ombres : liste de 400 en %.1f ms, %.4f ms par image)" % [recensement, par_image])


# Rapport du 08/12 : pendant qu'une caisse glisse, son ombre restait en arrière (une 2e ombre entre le héros et la caisse).
func test_ombre_suit_la_caisse_qui_glisse() -> void:
	var zone := _zone_avec_ombres()
	var ombres: Ombres = zone.get_node_or_null("Ombres")
	if ombres == null:
		verifier(false, "Pas de nœud d'ombres")
		return
	var caisse := ObjetMobile.poser_mobile(zone, "caisse", Vector2i(5, 8), "caisse", "Caisse")   # Une caisse...
	ombres.recenser()
	var siennes := ombres.porteurs.filter(func(p): return p["noeud"] == caisse) + ombres.contacts.filter(func(c): return c.get("noeud") == caisse)
	verifier(siennes.size() == 1, "La caisse n'a pas d'ombre")
	if siennes.size() != 1:
		return
	verifier(caisse.glisser(Vector2i.RIGHT), "La caisse ne glisse pas")   # ... poussée vers la droite...
	caisse.avancer_glisse(0.25)                                  # ... à mi-chemin :
	var bouge := caisse.position.x - (5 * 32)                    #   elle a bougé de tant de pixels...
	verifier(bouge > 4, "La caisse n'a pas avancé")
	egal(Ombres.deplacement(siennes[0]), Vector2(bouge, 0), "L'ombre de la caisse ne la suit pas pendant la glissade")
	ombres._maj_mobiles()
	verifier(ombres._glissait, "Les ombres ne sont pas redessinées pendant la glissade")
