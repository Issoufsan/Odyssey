# test_bugs_0812.gd : vérifie tous les bugs visuels corrigés le 08/12 :
#   - Fenêtre « Se rendre » et Juke-Box : largeur fixe quand on change de choix, pas d'avion ni de « Voyager » ;
#   - Aide des bacs à sable et émotes : aucun émoji moderne (📍, ✈, 💦) ;
#   - Combat : pas de cadre vide en (0, 0), corps centré sur l'ombre, hauteur réelle des animations, fiches sans chevauchement ;
#   - Cartes : hauteur des bulles sur Gorn/monstres, et aucun animal/monstre dans un mur, l'eau ou un décor.

extends TestBase

const CadreListe := preload("res://jeu/interface/cadre_liste.gd")   # Outil commun pour la largeur fixe des fenêtres de liste.


# Vérifie que « Se rendre » utilise l'icône de carte, aucun « Voyager » / avion, et garde une largeur fixe.
func test_fenetre_se_rendre_taille_fixe() -> void:
	var monde := Monde.new()                                           # Ouvre le village d'essai comme avec F2.
	lanceur.add_child(monde)
	monde.demarrer(VillageEssai.CHEMIN, VillageEssai.DEPART, VillageEssai.DEPART_REGARD, "res://assets/graphismes/lpc/personnages/hero1/standard")
	await arbre().process_frame
	var cible = monde.heros.cible_devant()                             # Le panneau d'accueil devant le héros :
	egal(monde.heros.verbe_action(cible), "Se rendre", "Le panneau doit proposer « Se rendre »")
	monde.heros.interagir()                                            # Ouvre la fenêtre « Se rendre ».
	var f := arbre().get_first_node_in_group("fenetre_voyage") as FenetreVoyage
	verifier(f != null, "La fenêtre « Se rendre » ne s'est pas ouverte")
	if f == null:
		monde.free()
		return
	var textes := []                                                   # Récupère tous les textes et vérifie les icônes.
	var a_icone_carte := false
	for n in f.find_children("*", "Label", true, false):
		textes.append((n as Label).text)
	for n in f.find_children("*", "TextureRect", true, false):
		var t := (n as TextureRect).texture
		if t and "I_Map" in t.resource_path:
			a_icone_carte = true
	verifier(a_icone_carte, "La fenêtre doit afficher l'icône de carte du jeu")
	var tout := "\n".join(textes)
	verifier(not ("✈" in tout) and not ("voyag" in tout.to_lower()), "Plus d'avion ni de « Voyager » : " + tout)
	await arbre().process_frame
	var largeur_base: float = f.cadre.size.x                           # La largeur mesurée sur le 1er choix...
	verifier(largeur_base <= 620.0, "Le cadre dépasse l'écran : %.1f" % largeur_base)
	for i in f.lieux.size():                                           # ... doit rester IDENTIQUE sur tous les autres choix.
		f.choix = i
		f._maj()
		await arbre().process_frame
		egal(f.cadre.size.x, largeur_base, "La largeur a bougé sur « %s » (%.1f != %.1f)" % [f.lieux[i][0], f.cadre.size.x, largeur_base])
	f.fermer()
	monde.free()


# Vérifie que le Juke-Box garde lui aussi une largeur fixe d'un morceau à l'autre.
func test_jukebox_taille_fixe() -> void:
	var jb := JukeBox.ouvrir(lanceur)                                  # Ouvre le juke-box.
	await arbre().process_frame
	var largeur_base: float = jb.cadre.size.x                          # Largeur au départ...
	verifier(largeur_base <= 620.0, "Le Juke-Box dépasse l'écran : %.1f" % largeur_base)
	for i in jb.morceaux.size():                                       # ... identique sur chaque morceau.
		jb.choix = i
		jb._maj()
		await arbre().process_frame
		egal(jb.cadre.size.x, largeur_base, "Le Juke-Box a changé de largeur sur « %s »" % jb.morceaux[i][0])
	jb.fermer()


# Vérifie l'absence d'émojis modernes dans l'aide des bacs à sable et la validité des bulles endurance/faim.
func test_sans_emojis_modernes_et_emotes_valides() -> void:
	var z := Zone.new()
	z.nom_de_la_zone = "Zone de test"
	lanceur.add_child(z)
	var complet := AideEssai.texte_pour(z)
	verifier(not ("📍" in complet) and not ("✈" in complet), "L'aide garde un émoji moderne : " + complet)
	var b := BulleEmote.new("💧")
	egal(b.symbole, "💧", "La goutte « 💧 » doit exister dans BulleEmote")
	b.free()
	var script_endurance := FileAccess.get_file_as_string("res://jeu/personnages/endurance.gd")
	var script_faim := FileAccess.get_file_as_string("res://jeu/systemes/faim.gd")
	verifier(not ('"💦"' in script_endurance) and not ('"💦"' in script_faim), "Endurance et faim ne doivent pas envoyer « 💦 »")
	z.free()


# Le gobelin et l'araignée ne marchent pas sur place à l'arrêt (#51) : leur attente contenait un pas de leur marche.
func test_monstres_immobiles_a_l_arret() -> void:
	for monstre in ["gobelin", "araignee"]:
		for dir in ["haut", "gauche", "bas", "droite"]:
			egal(DonneesMonstres.images(monstre, "attente", dir)[1].size(), 1, "À l'arrêt (%s), %s ne doit pas bouger les pattes" % [dir, monstre])


# Le gobelin ne flotte plus (#43) : à l'arrêt et en marche, chaque image a ses pieds sur la position et son corps au milieu.
func test_gobelin_pose_au_sol() -> void:
	var gobelin := ApparenceMonstre.new()
	for dir in ["bas", "haut", "gauche", "droite"]:
		gobelin.preparer("gobelin", dir)
		for nom in ["attente", "marche"]:
			gobelin.jouer(nom)
			for i in gobelin.rects.size():
				gobelin.montrer_image(i)
				var morceau := gobelin.texture.get_image().get_region(Rect2i(gobelin.region_rect))
				var pieds := morceau.get_used_rect().end.y + gobelin.offset.y          # 0 = posé ; négatif = il flotte.
				var cote := gobelin._centre_de(gobelin.region_rect) + gobelin.offset.x  # 0 = centré sur son ombre.
				egal(pieds, 0.0, "Gobelin %s, %s, image %d : pieds décollés du sol" % [nom, dir, i])
				verifier(absf(cote) <= 0.5, "Gobelin %s, %s, image %d : à côté de son ombre (%.1f)" % [nom, dir, i, cote])
	gobelin.free()


# Vérifie l'alignement des sprites, des ombres et des fiches en combat (solo et trio).
func test_combat_alignement_ombres_et_fiches() -> void:
	verifier(CombattantVisuel.DECALAGE_OMBRE_Y <= 0.0, "L'ombre au sol ne doit pas flotter sous les pieds")
	var goblin := ApparenceMonstre.new()                               # Le gobelin tourné à gauche : centré sur son corps (pas sa dague).
	goblin.preparer("gobelin", "gauche")
	verifier(goblin.centre_x > 34.0, "Le centre du gobelin à gauche doit compenser sa dague (%.1f)" % goblin.centre_x)
	goblin.free()
	var slime := ApparenceMonstre.new()                                # Le slime : sa hauteur tient compte de son bond maximal.
	slime.preparer("slime", "bas")
	verifier(slime.hauteur_visible() >= 28.0, "Hauteur visible du slime trop faible : %.1f" % slime.hauteur_visible())
	slime.free()
	var equipe: Array[Combattant] = [Progression.combattant()]         # Combat trio : Loup, Chauve-souris, Squelette.
	var advs: Array[Combattant] = [Combattant.ennemi("loup"), Combattant.ennemi("chauve_souris"), Combattant.ennemi("squelette")]
	var e: EcranCombat = load(EcranCombat.SCENE).instantiate()
	e.rapide = true
	e.preparer(equipe, advs, {"decor": "prairie"}, "res://assets/graphismes/lpc/personnages/hero1/standard")
	lanceur.add_child(e)
	await arbre().process_frame
	var cadre_tours := e.bandeau_tours.get_parent() as Control         # Aucun cadre vide visible en haut à gauche au démarrage.
	verifier(not cadre_tours.visible, "Le bandeau des tours vide ne doit pas être visible en (0, 0)")
	var rects_fiches: Array[Rect2] = []                                # Vérifie qu'aucune fiche ne chevauche un sprite ni une autre fiche.
	for c in e.ennemis:
		var f: BarreVie = e.fiches[c]
		var r := Rect2(f.position, f.size)
		verifier(r.position.x >= 0.0 and r.end.x <= EcranCombat.LARGEUR, "Fiche hors écran en X : %s" % r)
		verifier(r.position.y >= 0.0 and r.end.y <= EcranCombat.HAUTEUR, "Fiche hors écran en Y : %s" % r)
		for autre in rects_fiches:
			verifier(not r.intersects(autre), "Deux fiches de vie se chevauchent : %s et %s" % [r, autre])
		rects_fiches.append(r)
		for c2 in e.ennemis:
			if c2 == c:
				continue
			var v2: CombattantVisuel = e.visuels[c2]
			var b2 := Rect2(v2.place.x - 20.0, v2.place.y - v2.hauteur() + 4.0, 40.0, v2.hauteur() - 8.0)
			verifier(not r.intersects(b2), "La fiche de %s cache %s : %s / %s" % [c.nom, c2.nom, r, b2])
	e.free()


# Vérifie qu'un grand monstre (Gorn) sur la carte place sa bulle d'alerte au-dessus de sa tête.
func test_monstre_carte_hauteur_bulle() -> void:
	Progression.reinitialiser()
	var z: Zone = load("res://jeu/essai/bac_a_sable_combat.tscn").instantiate()
	lanceur.add_child(z)
	await arbre().process_frame
	var gorn := z.get_node_or_null("Gorn") as MonstreCarte
	verifier(gorn != null, "Gorn absent du bac à sable combat")
	if gorn:
		verifier(gorn.barre_vie.position.y < -50.0, "La barre de vie de Gorn est trop basse : %.1f" % gorn.barre_vie.position.y)
		gorn.alerter()
		var bulle: BulleEmote = null
		for enf in gorn.get_children():
			if enf is BulleEmote:
				bulle = enf
		verifier(bulle != null and bulle.hauteur < -50.0, "La bulle de Gorn est trop basse (dans sa poitrine)")
	z.free()


# Vérifie sur toutes les cartes qu'aucun animal ou monstre n'est dans un mur, l'eau ou un décor au départ,
# et que les zones des animaux libres et des monstres sont entièrement praticables.
func test_animaux_et_monstres_bien_places_partout() -> void:
	var cartes := [
		"res://jeu/cartes/valcreux/valcreux.tscn",
		"res://jeu/cartes/valcreux/champs.tscn",
		"res://jeu/cartes/valcreux/lisiere.tscn",
		"res://jeu/essai/bac_a_sable.tscn",
		"res://jeu/essai/bac_a_sable_combat.tscn",
	]
	for chemin: String in cartes:
		var z: Zone = load(chemin).instantiate()
		lanceur.add_child(z)
		await arbre().process_frame
		var nom := chemin.get_file()
		var bords := z.bords_en_cases()
		var eau := {}
		if z.get("cases_eau") != null:
			for c in z.get("cases_eau"):
				eau[c] = true
		for n in z.get_children():
			if n is Animal:
				var a := n as Animal
				verifier(bords.has_point(a.case) and not eau.has(a.case), "%s : %s sur l'eau ou hors carte (%s)" % [nom, a.name, a.case])
				var ra := _rect_animal(a)
				for autre in z.get_children():
					if autre == a or not (autre is Decor or autre is Maison) or autre is Animal:
						continue
					if autre is Decor and ((autre as Decor).type.begins_with("herbe") or (autre as Decor).type.begins_with("fleur")):
						continue
					var rd: Rect2 = (autre as Maison).rect_dessin() if autre is Maison else (autre as Decor).rect_dessin()
					verifier(not ra.intersects(rd), "%s : %s(%s) chevauche %s(%s)" % [nom, a.name, a.case, autre.type if autre is Decor else autre.name, autre.case_ancrage() if autre is Decor else Vector2i.ZERO])
				if not (a.espece in ["mouton", "poule", "coq", "cochon", "porcelet"]):
					for x in range(a.enclos.position.x, a.enclos.end.x):
						for y in range(a.enclos.position.y, a.enclos.end.y):
							var ec := Vector2i(x, y)
							verifier(z.est_libre(ec, a) and z.sortie_a(ec) == null, "%s : %s a une case bloquée %s dans %s" % [nom, a.name, ec, a.enclos])
			elif n is MonstreCarte:
				var m := n as MonstreCarte
				verifier(bords.has_point(m.case) and not eau.has(m.case), "%s : %s sur l'eau ou hors carte (%s)" % [nom, m.name, m.case])
				var r := m.zone_errance if m.zone_errance.size != Vector2i.ZERO else Rect2i(m.maison - Vector2i(3, 3), Vector2i(7, 7))
				for x in range(r.position.x, r.end.x):
					for y in range(r.position.y, r.end.y):
						var ec := Vector2i(x, y)
						verifier(z.est_libre(ec, m) and z.sortie_a(ec) == null, "%s : %s a une case bloquée %s" % [nom, m.name, ec])
		z.free()


# Rectangle visible d'un animal sur la carte, en coordonnées globales.
func _rect_animal(a: Animal) -> Rect2:
	if a.dessin == null or a.dessin.texture == null:
		return Rect2()
	var img := a.dessin.texture.get_image().get_region(Rect2i(a.dessin.region_rect))
	var utile := img.get_used_rect()
	return a.dessin.get_global_transform() * Rect2(utile.position, utile.size)


# Point 1 : dans les champs, aucun arbre ni grand buisson ne doit cacher une clôture d'enclos (et le bas du poulailler/porcherie reste dégagé).
func test_champs_aucun_arbre_devant_cloture() -> void:
	var z: Zone = load("res://jeu/cartes/valcreux/champs.tscn").instantiate()   # Charge la carte des champs.
	lanceur.add_child(z)                                                      # L'ajoute à l'arbre pour la construire.
	await arbre().process_frame                                               # Laisse _ready() finir.
	var clotures: Array[Decor] = []                                           # Toutes les clôtures et portails d'enclos (hors barrière est x = 39).
	var hauts: Array[Decor] = []                                              # Tous les arbres et grands buissons.
	var types_hauts := ["chene", "sapin", "arbre_rond", "jeune_arbre", "pommier", "buisson", "buisson_feuillu"]   # Types pouvant masquer une clôture.
	for n in z.get_children():                                                # Parcourt tous les décors de la carte.
		if not (n is Decor and not n is Animal):                              # Ignore ce qui n'est pas un décor fixe.
			continue
		var d := n as Decor                                                   # Décor typé.
		if d.type in ["cloture_h", "cloture_v", "cloture_coin", "portail"] and d.case_ancrage().x < 39:
			clotures.append(d)                                                # Clôture d'enclos retenue.
		elif d.type in types_hauts:                                           # Arbre ou grand buisson :
			hauts.append(d)                                                   #   ajouté à vérifier.
	verifier(clotures.size() >= 100, "Il manque les clôtures des champs (%d)" % clotures.size())
	for d: Decor in hauts:                                                    # Aucun arbre ni grand buisson ne doit couvrir une clôture devant lui.
		var rd: Rect2 = d.rect_dessin()                                       # Rectangle visible de l'arbre ou buisson.
		for cl: Decor in clotures:                                            # Compare à chaque clôture d'enclos.
			if d.global_position.y >= cl.global_position.y:                   # Placé devant ou à même hauteur :
				verifier(not rd.intersects(cl.rect_dessin()), "%s(%s) cache la clôture %s(%s)" % [d.type, d.case_ancrage(), cl.type, cl.case_ancrage()])
	for x in range(z.POULAILLER.position.x, z.POULAILLER.end.x):              # Rangée juste sous le poulailler (y = 27) :
		var bas_poulailler := Vector2i(x, z.POULAILLER.end.y)                 # Case directement sous la clôture du bas.
		var occ = z.occupants.get(bas_poulailler)                             # Ce qui occupe cette case.
		verifier(not (occ is Decor), "Un décor (%s) gêne la clôture du bas du poulailler en %s" % [occ.type if occ is Decor else "", bas_poulailler])
	verifier(z.est_libre(Vector2i(24, 27)), "Le devant du portail du poulailler (24, 27) doit être libre")
	verifier(z.est_libre(Vector2i(16, 28)), "Le devant du portail de la porcherie (16, 28) doit être libre")
	z.free()                                                                  # Nettoie la carte de test.


# Point 2 : _largeur_fixe est factorisée dans CadreListe (aucun doublon dans FenetreVoyage ni JukeBox).
func test_largeur_fixe_partagee_voyage_et_jukebox() -> void:
	var t1 := Label.new()                                                     # Titre de test pour CadreListe.
	t1.text = "TEST"                                                          # Texte court.
	var t2 := Label.new()                                                     # Aide de test.
	t2.text = "Aide"                                                          # Texte court.
	lanceur.add_child(t1)                                                     # Dans l'arbre pour lire la police par défaut.
	lanceur.add_child(t2)                                                     # Idem pour l'aide.
	var courts := [["A", "a"], ["B", "b"]]                                    # Liste courte.
	var longs := [["A", "a"], ["Destination très longue pour tester la largeur", "b"]]   # Liste avec un nom long.
	var l_courte := CadreListe.largeur_fixe(t1, t2, courts)                   # Largeur calculée pour la liste courte.
	var l_longue := CadreListe.largeur_fixe(t1, t2, longs)                    # Largeur calculée pour la liste longue.
	verifier(l_longue > l_courte, "CadreListe.largeur_fixe doit s'adapter au plus long élément (%.1f <= %.1f)" % [l_longue, l_courte])
	var f := FenetreVoyage.ouvrir(lanceur)                                    # Ouvre « Se rendre ».
	var jb := JukeBox.ouvrir(lanceur)                                         # Ouvre le Juke-box.
	await arbre().process_frame                                               # Laisse les deux fenêtres se construire.
	verifier(not f.has_method("_largeur_fixe"), "FenetreVoyage ne doit plus définir son propre _largeur_fixe")
	verifier(not jb.has_method("_largeur_fixe"), "JukeBox ne doit plus définir son propre _largeur_fixe")
	verifier(f.cadre.size.x >= 100.0 and jb.cadre.size.x >= 100.0, "Les deux fenêtres doivent garder une largeur valide")
	jb.fermer()                                                               # Ferme le juke-box.
	f.fermer()                                                                # Ferme « Se rendre ».
	t1.free()                                                                 # Nettoie le label titre.
	t2.free()                                                                 # Nettoie le label aide.


# Point 3 : toutes les barres de vie sont en rouge (et rouge plus sombre sous 25 % pour signaler le danger) via BarreVie.couleur.
func test_barre_vie_rouge_partout_et_danger() -> void:
	var c_plein := BarreVie.couleur(1.0)                                      # À 100 % : rouge vif.
	var c_moitie := BarreVie.couleur(0.5)                                     # À 50 % : toujours rouge vif.
	var c_quart := BarreVie.couleur(0.25)                                     # À 25 % : rouge sombre de danger.
	var c_critique := BarreVie.couleur(0.1)                                   # À 10 % : rouge sombre de danger.
	verifier(c_plein.r > 0.7 and c_plein.g < 0.35 and c_plein.b < 0.35, "À 100 %%, la barre doit être rouge : %s" % c_plein)
	egal(c_moitie, c_plein, "À 50 %, la barre doit garder le même rouge qu'à 100 % (pas vert/jaune)")
	verifier(c_quart.r < c_plein.r and c_quart.r > 0.35 and c_quart.g < 0.2 and c_quart.b < 0.2, "À 25 %%, la barre doit être d'un rouge plus sombre : %s" % c_quart)
	egal(c_critique, c_quart, "Sous 25 %, la barre garde ce rouge sombre de danger")
	var bh := BarreHeros.new()                                                # 1) Barre dehors (HUD du héros).
	lanceur.add_child(bh)                                                     # Dans l'arbre.
	bh.definir(60, 60)                                                        # 100 % : rouge normal.
	egal(BarreVie.couleur(bh.part()), c_plein, "BarreHeros pleine doit être rouge normal")
	bh.definir(12, 60)                                                        # 20 % : rouge sombre après glissade.
	for i in 60:                                                              # Avance le glissement jusqu'à 12 PV.
		bh._process(1.0 / 60.0)
	egal(BarreVie.couleur(bh.part()), c_quart, "BarreHeros sous 25 % doit être rouge sombre")
	bh.free()                                                                 # Nettoie BarreHeros.
	var bc := BarreVieCarte.new()                                             # 2) Barre sur la carte (monstres / compagnons).
	lanceur.add_child(bc)                                                     # Dans l'arbre.
	bc.definir(15, 20)                                                        # 75 % : rouge normal.
	egal(bc.couleur_actuelle(), c_plein, "BarreVieCarte à 75 % doit être rouge normal")
	bc.definir(5, 20)                                                         # 25 % : rouge sombre.
	egal(bc.couleur_actuelle(), c_quart, "BarreVieCarte à 25 % doit être rouge sombre")
	bc.free()                                                                 # Nettoie BarreVieCarte.
	var equipe: Array[Combattant] = [Combattant.heros_de_test()]              # 3) Fiche en combat (héros et monstre).
	var advs: Array[Combattant] = [Combattant.ennemi("gobelin")]              # Un ennemi de combat.
	var e: EcranCombat = load(EcranCombat.SCENE).instantiate()                # Ouvre l'écran de combat.
	e.rapide = true                                                           # Mode rapide.
	e.preparer(equipe, advs, {"decor": "prairie"}, "res://assets/graphismes/lpc/personnages/hero1/standard")
	lanceur.add_child(e)                                                      # Ajoute à l'arbre.
	var f_heros: BarreVie = e.fiches[equipe[0]]                               # Fiche du héros.
	var f_gob: BarreVie = e.fiches[advs[0]]                                   # Fiche du gobelin.
	egal(BarreVie.couleur(f_heros.pv_affiche / maxf(1.0, f_heros.pv_max)), c_plein, "Fiche combat héros pleine = rouge")
	egal(BarreVie.couleur(f_gob.pv_affiche / maxf(1.0, f_gob.pv_max)), c_plein, "Fiche combat ennemi pleine = rouge")
	var script_heros := FileAccess.get_file_as_string("res://jeu/interface/barre_heros.gd")     # Vérifie que les deux blocs externes...
	var script_carte := FileAccess.get_file_as_string("res://jeu/personnages/barre_vie_carte.gd")   # ... utilisent bien BarreVie.couleur.
	verifier("BarreVie.couleur" in script_heros and "BarreVie.couleur" in script_carte, "Les barres hors combat doivent passer par BarreVie.couleur")
	e.free()                                                                  # Nettoie l'écran de combat.
