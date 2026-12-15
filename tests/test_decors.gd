# test_decors.gd : les objets de décor (decor.gd + catalogue_decors.gd).
# On vérifie : chaque objet du catalogue se construit, son image existe et n'est pas vide, ses cases
# sont bloquées puis rendues, les fleurs et les cultures ne bloquent rien, le bas de chaque objet touche
# le sol, les objets hauts deviennent transparents (aussi tout seuls grâce à la carte), les lampadaires
# ont une lumière, les clôtures se posent en ligne, et 400 objets restent rapides.

extends TestBase

const ANCRAGE := Vector2i(10, 10)                 # La case où l'on pose les objets testés un par un.
var _images := {}                                 # Les planches déjà lues (chemin -> Image), pour aller vite.


# L'image (les pixels) d'une planche, lue une seule fois.
func image_de(chemin: String) -> Image:
	if not _images.has(chemin):                   # Pas encore lue :
		_images[chemin] = (load(chemin) as Texture2D).get_image()  # on lit ses pixels.
	return _images[chemin]                        # L'image.


# Vrai si le rectangle est bien DANS l'image et contient au moins un pixel visible.
func region_valide(chemin: String, r: Rect2) -> bool:
	var img := image_de(chemin)                   # Les pixels de la planche.
	var dedans := Rect2(Vector2.ZERO, Vector2(img.get_size())).encloses(r)  # Le rectangle est dans l'image ?
	if not dedans or r.size.x < 1 or r.size.y < 1:  # Dehors, ou vide :
		return false                              #   pas valide.
	return img.get_region(Rect2i(r)).get_used_rect().size != Vector2i.ZERO  # Au moins un pixel visible.


# Le bas (en pixels du monde) du dernier pixel visible d'un morceau d'image.
func bas_visible(s: Sprite2D) -> float:
	var img := image_de(s.texture.resource_path).get_region(Rect2i(s.region_rect))  # Les pixels du morceau.
	return s.global_position.y + img.get_used_rect().end.y   # Sa position + le bas des pixels visibles.


# Chaque objet (et chaque variante) du catalogue : image valide, construit sans erreur, cases prises puis rendues.
func test_tout_le_catalogue_se_construit() -> void:
	var zone := creer_zone(30, 20)                # Une carte assez grande.
	verifier(CatalogueDecors.noms().size() >= 45, "Le catalogue est trop petit (%d objets)" % CatalogueDecors.noms().size())
	for nom in CatalogueDecors.noms():            # Chaque objet...
		var f := CatalogueDecors.fiche(nom)       # ... sa fiche,
		verifier(ResourceLoader.exists(f["image"]), "%s : image introuvable" % nom)
		for frame in f.get("images", []):         # ... ses images d'animation,
			verifier(region_valide(f["image"], frame), "%s : image d'animation hors de la planche ou vide" % nom)
		for calque in f.get("calques", []):       # ... ses morceaux en plus,
			verifier(region_valide(f["image"], calque["region"]), "%s : calque hors de la planche ou vide" % nom)
		for v in CatalogueDecors.nombre_variantes(nom):  # ... et chaque variante :
			var r := CatalogueDecors.region_de(nom, v)  # son rectangle
			verifier(region_valide(f["image"], r), "%s (%d) : rectangle hors de la planche ou vide %s" % [nom, v, str(r)])
			var d := Decor.poser(zone, nom, ANCRAGE, v)  # posé dans la carte.
			verifier(d.dessin != null, "%s (%d) : pas de dessin" % [nom, v])
			egal(d.case_ancrage(), ANCRAGE, "%s : mauvaise case d'ancrage" % nom)
			for c in d.cases_bloquees():          # Ses cases bloquées sont prises par lui.
				egal(zone.occupants.get(c), d, "%s : case %s pas prise" % [nom, str(c)])
			d.free()                              # Enlevé...
			egal(zone.occupants.size(), 0, "%s (%d) : n'a pas rendu ses cases" % [nom, v])  # ... il rend tout.


# Un tonneau bloque sa case ; un puits ses 4 cases ; une fois enlevés, tout est libre.
func test_cases_bloquees_et_liberees() -> void:
	var zone := creer_zone()                      # Une petite carte.
	var t := Decor.poser(zone, "tonneau", Vector2i(4, 4))  # Un tonneau.
	verifier(not zone.est_libre(Vector2i(4, 4)), "La case du tonneau est libre")
	verifier(zone.est_libre(Vector2i(4, 3)) and zone.est_libre(Vector2i(5, 4)), "Le tonneau bloque ses voisines")
	var p := Decor.poser(zone, "puits", Vector2i(8, 6))  # Un puits (2 x 2 cases).
	for c in [Vector2i(8, 6), Vector2i(9, 6), Vector2i(8, 5), Vector2i(9, 5)]:
		verifier(not zone.est_libre(c), "Case du puits libre : %s" % str(c))
	var a := Decor.poser(zone, "chene", Vector2i(14, 8))  # Un chêne : seul le tronc bloque.
	verifier(not zone.est_libre(Vector2i(14, 8)), "Le tronc du chêne ne bloque pas")
	verifier(zone.est_libre(Vector2i(13, 8)) and zone.est_libre(Vector2i(15, 8)), "Les côtés du chêne bloquent")
	verifier(zone.est_libre(Vector2i(14, 7)), "On ne peut pas passer derrière le chêne")
	t.free()                                      # On enlève tout...
	p.free()
	a.free()
	egal(zone.occupants.size(), 0, "Des cases restent prises")  # ... tout est libre.


# Le tas de 3 caisses empilées (« caisses ») a été retiré : on vérifie qu'il n'est plus au catalogue et qu'il est remplacé au sol dans chaque carte.
func test_caisses_retirees_et_remplacees() -> void:
	verifier(not CatalogueDecors.noms().has("caisses"), "Le décor « caisses » ne doit plus être dans le catalogue")   # Retiré du catalogue.
	var attendus := {                                                              # Carte -> liste de [case, type, variante] attendus.
		"res://jeu/cartes/valcreux/valcreux.tscn": [[Vector2i(42, 31), "caisse", 0], [Vector2i(43, 31), "caisse_legumes", 1]],  # Derrière les maisons, à côté de la ruelle.
		"res://jeu/cartes/valcreux/interieurs/echoppe.tscn": [[Vector2i(8, 6), "caisse", 0], [Vector2i(9, 6), "coffre", 0]],      # Coin de l'échoppe.
		"res://jeu/cartes/valcreux/interieurs/moulin.tscn": [[Vector2i(0, 5), "sac", 1], [Vector2i(1, 5), "sac", 0]],             # Près de la porte du moulin.
		"res://jeu/essai/bac_a_sable_boutique.tscn": [[Vector2i(15, 8), "caisse_legumes", 2]],                                    # À côté du tonneau.
	}
	for chemin in attendus:                                                        # Pour chaque carte concernée :
		var zone: Zone = load(chemin).instantiate()                                # On charge la carte...
		lanceur.add_child(zone)                                                    # ... et on l'ajoute pour lancer _ready().
		for item in attendus[chemin]:                                              # Pour chaque objet attendu :
			var c: Vector2i = zone.ici(item[0].x, item[0].y) if zone is Interieur else item[0]   # Coordonnées réelles (intérieur décalé).
			var obj = zone.occupants.get(c)                                        # Ce qui occupe la case.
			verifier(obj is Decor, "%s : aucun décor en %s" % [chemin, str(item[0])])   # Un décor doit y être posé.
			if obj is Decor:                                                       # Si présent :
				egal(obj.type, item[1], "%s : mauvais décor en %s" % [chemin, str(item[0])])   # Bon type.
				if item[2] >= 0:                                                   # Si une variante précise est attendue :
					egal(obj.variante, item[2], "%s : mauvaise variante en %s" % [chemin, str(item[0])])   # Bonne variante.
		zone.free()                                                                # On nettoie la carte.


# Les fleurs, l'herbe, les cultures... ne bloquent rien : on marche dessus.
func test_objets_praticables() -> void:
	var zone := creer_zone()                      # Une petite carte.
	for nom in ["fleurs_rouges", "fleurs_bleues", "herbe_haute", "culture", "mais", "semis", "cailloux", "nenuphars", "champignons"]:
		var d := Decor.poser(zone, nom, Vector2i(6, 6))  # Posé...
		egal(d.cases_bloquees().size(), 0, "%s bloque des cases" % nom)
		for c in d.cases_couvertes():             # ... toutes ses cases restent libres.
			verifier(zone.est_libre(c), "%s : case %s bloquée" % [nom, str(c)])
		d.free()
	var f := Decor.poser(zone, "fleurs_jaunes", Vector2i(3, 3))  # Les fleurs sont dessinées sous les personnages.
	verifier(f.z_index < 0, "Les fleurs ne sont pas dessinées au sol")


# Le bas de chaque objet touche la ligne du sol (bas de la case d'ancrage), à 2 pixels près.
func test_pose_sur_le_sol() -> void:
	var zone := creer_zone(30, 20)                # Une carte.
	for nom in CatalogueDecors.noms():            # Chaque objet...
		var f := CatalogueDecors.fiche(nom)
		if f.get("au_sol", false) or f.get("sol_libre", false):  # (sauf les objets plats ou exprès décalés)
			continue
		for v in CatalogueDecors.nombre_variantes(nom):  # ... chaque variante :
			var d := Decor.poser(zone, nom, ANCRAGE, v)
			var sol := float((ANCRAGE.y + 1) * 32)  # Le bas de la case d'ancrage.
			egal(d.global_position.y, sol, "%s : mal placé" % nom)
			var bas := bas_visible(d.dessin)      # Le bas des pixels visibles (le pied, pour un objet haut).
			verifier(absf(bas - sol) <= 2.0, "%s (%d) : ne touche pas le sol (bas %.0f, sol %.0f)" % [nom, v, bas, sol])
			d.free()


# Un arbre devient transparent quand le héros est derrière, pas quand il est devant.
func test_transparence_objets_hauts() -> void:
	var zone := creer_zone()                      # Une petite carte.
	var a := Decor.poser(zone, "chene", Vector2i(6, 8))  # Un chêne (tronc en (6, 8)).
	verifier(a.est_haut(), "Le chêne n'est pas un objet haut")
	var derriere := Personnage.centre(Vector2i(6, 7))  # Juste derrière le tronc, sous le feuillage.
	var devant := Personnage.centre(Vector2i(6, 9))    # Devant le tronc.
	verifier(a.heros_cache(derriere), "Héros derrière le chêne : pas caché")
	verifier(not a.heros_cache(devant), "Héros devant le chêne : vu comme caché")
	verifier(not a.heros_cache(Personnage.centre(Vector2i(12, 7))), "Héros loin à côté : vu comme caché")
	a.maj_transparence(derriere)                  # Le héros passe derrière...
	a._process(0.05)                              # ... un court instant :
	var alpha := a.dessin_haut.self_modulate.a    # l'opacité baisse doucement,
	verifier(alpha < 1.0 and alpha > Decor.ALPHA_TRANSPARENT, "Pas de fondu doux (%.2f)" % alpha)
	a._process(1.0)                               # un peu plus tard : transparent.
	verifier(is_equal_approx(a.dessin_haut.self_modulate.a, Decor.ALPHA_TRANSPARENT), "Le feuillage n'est pas transparent")
	egal(a.dessin.self_modulate.a, 1.0, "Le tronc est devenu transparent")
	a.maj_transparence(devant)                    # Le héros revient devant :
	a._process(1.0)
	egal(a.dessin_haut.self_modulate.a, 1.0, "Le feuillage ne redevient pas opaque")
	var t := Decor.poser(zone, "tonneau", Vector2i(2, 2))  # Un objet bas ne devient jamais transparent.
	verifier(not t.est_haut(), "Le tonneau est vu comme haut")


# La carte prévient TOUTE SEULE les objets : héros derrière un arbre => le feuillage s'efface après quelques images.
func test_zone_transparence_automatique() -> void:
	var zone := creer_zone()                      # Une petite carte.
	var a := Decor.poser(zone, "sapin", Vector2i(6, 8))  # Un sapin.
	var m := Maison.new()                         # Et une maison (la carte s'en occupe aussi).
	m.position = Vector2(12 * 32, 8 * 32)
	zone.add_child(m)
	var heros := Node2D.new()                     # Un faux héros (juste une position, dans le groupe "heros").
	heros.add_to_group("heros")
	heros.position = Personnage.centre(Vector2i(6, 6))  # Derrière le sapin.
	zone.add_child(heros)
	for i in 20:                                  # On laisse passer quelques images.
		await arbre().process_frame
	verifier(a.dessin_haut.self_modulate.a < 0.99, "La carte n'a pas rendu le sapin transparent (%.2f)" % a.dessin_haut.self_modulate.a)
	heros.position = Personnage.centre(Vector2i(14, 4))  # Le héros passe derrière la maison.
	for i in 60:
		await arbre().process_frame
	verifier(m.toit.self_modulate.a < 0.99, "La carte n'a pas rendu le toit transparent")
	verifier(a.dessin_haut.self_modulate.a > 0.99, "Le sapin n'est pas redevenu opaque")


# Les lampadaires et les feux ont une lumière (groupe "eclairage_nuit") ; le lampadaire s'éteint le jour, le feu non.
func test_lumieres() -> void:
	var zone := creer_zone()                      # Une petite carte.
	var lampe := Decor.poser(zone, "lampadaire", Vector2i(3, 5))  # Un lampadaire.
	verifier(lampe.lumiere != null and lampe.lumiere.get_parent() == lampe, "Le lampadaire n'a pas de lumière")
	verifier(lampe.lumiere.is_in_group("eclairage_nuit"), "La lumière du lampadaire ne s'allume pas la nuit")
	verifier(lampe.lumiere.nuit_seulement, "Le lampadaire reste allumé le jour")
	verifier(lampe.lumiere.position.y < -48, "La lumière n'est pas en haut du lampadaire")
	var feu := Decor.poser(zone, "brasero", Vector2i(8, 5))  # Un feu.
	verifier(feu.lumiere != null and feu.lumiere.scintille, "Le feu n'a pas de flamme qui vacille")
	feu.lumiere.allumer(false)                    # Même le jour...
	verifier(feu.lumiere.est_allumee(), "Le feu s'éteint le jour")  # ... il brûle.
	var avant := feu.dessin.region_rect           # L'animation des flammes avance.
	feu._process(0.2)
	verifier(feu.dessin.region_rect != avant, "Les flammes ne bougent pas")
	egal(Decor.poser(zone, "tonneau", Vector2i(12, 5)).lumiere, null, "Un tonneau a une lumière")


# Les clôtures se posent en ligne (bouts + milieu), et un enclos laisse passer par son portail.
func test_clotures_en_ligne() -> void:
	var zone := creer_zone(30, 20)                # Une carte.
	var ligne := Decor.poser_ligne(zone, "cloture", Vector2i(2, 3), Vector2i(7, 3))  # 6 morceaux horizontaux.
	egal(ligne.size(), 6, "Mauvais nombre de morceaux")
	egal(ligne[0].variante, 0, "Pas de bout gauche")
	egal(ligne[5].variante, 2, "Pas de bout droit")
	egal(ligne[2].variante, 1, "Pas de morceau du milieu")
	for x in range(2, 8):                         # Toute la ligne bloque.
		verifier(not zone.est_libre(Vector2i(x, 3)), "Trou dans la clôture en %d" % x)
	var verticale := Decor.poser_ligne(zone, "palissade", Vector2i(10, 2), Vector2i(10, 6))  # 5 morceaux verticaux.
	egal(verticale.size(), 5, "Mauvais nombre de morceaux verticaux")
	egal(verticale[0].type, "palissade_v", "Le morceau vertical n'est pas utilisé")
	Decor.poser_ligne(zone, "muret", Vector2i(2, 9), Vector2i(5, 9))  # Un muret.
	verifier(not zone.est_libre(Vector2i(4, 9)), "Le muret ne bloque pas")
	Decor.poser_enclos(zone, Rect2i(14, 4, 7, 5), 2)  # Un enclos de 7 x 5 avec un portail.
	verifier(not zone.est_libre(Vector2i(14, 4)) and not zone.est_libre(Vector2i(20, 8)), "Les coins de l'enclos ne bloquent pas")
	verifier(not zone.est_libre(Vector2i(14, 6)) and not zone.est_libre(Vector2i(20, 6)), "Les côtés de l'enclos ne bloquent pas")
	verifier(zone.est_libre(Vector2i(17, 8)), "On ne passe pas par le portail")
	verifier(not zone.est_libre(Vector2i(16, 8)) and not zone.est_libre(Vector2i(18, 8)), "Les poteaux du portail ne bloquent pas")
	verifier(zone.est_libre(Vector2i(17, 6)), "L'intérieur de l'enclos est bloqué")


# Le tableau des quêtes et les panneaux sont interactifs ; un tonneau non.
func test_objets_interactifs() -> void:
	var zone := creer_zone()                      # Une petite carte.
	var tableau := Decor.poser(zone, "tableau_quetes", Vector2i(3, 3))
	verifier(tableau.est_interactif() and tableau.texte() != "", "Le tableau des quêtes n'est pas interactif")
	verifier(Decor.poser(zone, "panneau", Vector2i(6, 3)).est_interactif(), "Le panneau n'est pas interactif")
	verifier(not Decor.poser(zone, "tonneau", Vector2i(9, 3)).est_interactif(), "Le tonneau est interactif")


# 400 objets dans une carte : la transparence automatique coûte moins d'une milliseconde par image.
func test_quatre_cents_objets_rapides() -> void:
	var zone := creer_zone(60, 40)                # Une grande carte.
	var noms := ["chene", "sapin", "tonneau", "fleurs_rouges", "buisson_rond", "herbe_haute", "lampadaire", "caisse"]
	for i in 400:                                 # 400 objets, en grille.
		Decor.poser(zone, noms[i % noms.size()], Vector2i(1 + (i % 20) * 3, 3 + (i / 20) * 2))
	var heros := Node2D.new()                     # Un faux héros au milieu.
	heros.add_to_group("heros")
	heros.position = Personnage.centre(Vector2i(30, 20))
	zone.add_child(heros)
	zone._process(0.016)                          # Une première fois (il retrouve le héros).
	var depart := Time.get_ticks_usec()
	for image in 200:                             # 200 images...
		heros.position.x = 400.0 + image * 2      # (le héros se déplace un peu)
		zone._process(0.016)
	var par_image := (Time.get_ticks_usec() - depart) / 200.0 / 1000.0  # Durée d'une image, en ms.
	verifier(par_image < 1.0, "400 objets : %.3f ms par image (trop lent)" % par_image)
	print("    (400 décors : %.3f ms par image pour la transparence)" % par_image)
