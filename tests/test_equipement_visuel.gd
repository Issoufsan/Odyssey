# test_equipement_visuel.gd : l'équipement porté se voit sur le héros (carte, aperçu du menu Tab, animations).
extends TestBase

var _avant := {}   # Le sac et l'équipement d'avant le test, remis à la fin.


func _preparer() -> void:
	_avant = Sac.vers_donnees()                                  # Garde l'état d'origine...
	Sac.reinitialiser()                                          # ... et part d'un sac vide, rien porté.


func _remettre() -> void:
	Sac.depuis_donnees(_avant)                                   # Remet le sac et l'équipement d'origine.


# Chaque objet équipable avec chemin LPC possède ses planches valides dans le projet.
func test_catalogue_chemins_lpc() -> void:
	for id in CatalogueObjets.OBJETS:
		if Equipement.emplacement_de(id) == "":
			continue
		var chemin := CatalogueObjets.lpc(id)
		if chemin == "":
			continue
		var dossier := chemin.replace("<c>", "male").replace("<j>", "male")
		if Equipement.emplacement_de(id) == "arme":
			verifier(ResourceLoader.exists(dossier + "/walk/fg.png"), "%s : walk/fg.png manquant" % id)
			verifier(ResourceLoader.exists(dossier + "/walk/bg.png"), "%s : walk/bg.png manquant" % id)
			verifier(ResourceLoader.exists(dossier + "/grand_slash/fg.png"), "%s : grand_slash/fg.png manquant" % id)
		else:
			verifier(ResourceLoader.exists(dossier + "/walk.png"), "%s : walk.png manquant" % id)
			verifier(ResourceLoader.exists(dossier + "/slash.png"), "%s : slash.png manquant" % id)


# Équiper / retirer ajoute ou enlève les calques LPC sur le héros (et jamais sur les PNJ), dans le bon ordre.
func test_equiper_et_retirer_sur_la_carte() -> void:
	_preparer()
	var zone := creer_zone(12, 8)
	var h := Heros.new()
	h.look = ApparenceHeros.par_defaut()
	h.position = Vector2(3, 3) * Personnage.TAILLE_CASE
	zone.add_child(h)
	h.set_process(false)
	var pnj := ajouter(zone, Pnj.new(), Vector2i(6, 3)) as Pnj
	var app := h.apparence
	var nb_base := app.calques.size()
	egal(app.calques_equipement.size(), 0, "Sans équipement, aucun calque d'équipement")
	for id in ["casque_cuir", "armure_cuir", "pantalon", "bottes", "epee_bois"]:
		Sac.ajouter(id)
		verifier(Equipement.equiper(id), "Impossible d'équiper %s" % id)
	egal(app.calques_equipement.size(), 6, "5 objets (dont épée en 2 calques) doivent ajouter 6 calques LPC")
	egal(app.calques.size(), nb_base + 6, "Le nombre total de calques du héros doit inclure l'équipement")
	egal(pnj.apparence.calques_equipement.size(), 0, "Un PNJ ne doit jamais recevoir l'équipement du héros")
	# Vérifie l'ordre d'empilement : arme bg < corps < pantalon < bottes < armure < casque < arme fg.
	var bgs := app.calques_equipement.filter(func(c): return c.get_meta("profondeur", 0) == Equipement.PROFONDEUR_ARME_DERRIERE)
	var fgs := app.calques_equipement.filter(func(c): return c.get_meta("profondeur", 0) == 150)
	verifier(not bgs.is_empty() and not fgs.is_empty(), "Les 2 calques de l'épée doivent être présents")
	if not bgs.is_empty() and not fgs.is_empty():
		var i_bg := app.calques.find(bgs[0])
		var i_corps := app.calques.find(app.calque_corps)
		var i_fg := app.calques.find(fgs[0])
		verifier(i_bg >= 0 and i_bg < i_corps, "L'arme derrière (bg) doit être sous le corps")
		verifier(i_fg == app.calques.size() - 1, "L'arme devant (fg) doit être au-dessus de tout")
	# Remplacer l'armure par la tunique puis tout retirer :
	Sac.ajouter("tunique")
	verifier(Equipement.equiper("tunique"), "La tunique doit remplacer l'armure")
	egal(app.calques_equipement.size(), 6, "L'échange armure -> tunique garde 6 calques d'équipement")
	for place in ["tete", "corps", "jambes", "pieds", "arme"]:
		verifier(Equipement.retirer(place), "Impossible de retirer %s" % place)
	egal(app.calques_equipement.size(), 0, "Tout retiré : plus aucun calque d'équipement")
	egal(app.calques.size(), nb_base, "Tout retiré : retour au nombre de calques d'origine")
	_remettre()


# L'aperçu du héros dans le menu Tab reflète l'équipement au départ et en direct quand on équipe / retire.
func test_apercu_menu_tab() -> void:
	_preparer()
	Sac.ajouter("casque_cuir")
	Sac.ajouter("armure_cuir")
	Sac.ajouter("epee_bois")
	Equipement.equiper("casque_cuir")
	var monde := Node.new()
	lanceur.add_child(monde)
	var f: FenetreInventaire = GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)
	await arbre().process_frame
	verifier(f.apercu != null, "L'aperçu du héros doit exister dans le menu Tab")
	egal(f.apercu.calques_equipement.size(), 1, "À l'ouverture du menu Tab, le casque déjà porté doit être affiché")
	var i_armure := Sac.contenu.cases.find(Sac.contenu.cases.filter(func(p): return p != null and p["id"] == "armure_cuir")[0])
	f.utiliser(FenetreInventaire.BAS, i_armure)                   # Équipe l'armure depuis le sac.
	egal(f.apercu.calques_equipement.size(), 2, "Équiper dans le menu Tab doit mettre à jour l'aperçu en direct")
	var i_epee := Sac.contenu.cases.find(Sac.contenu.cases.filter(func(p): return p != null and p["id"] == "epee_bois")[0])
	f.utiliser(FenetreInventaire.BAS, i_epee)                     # Équipe l'épée depuis le sac.
	egal(f.apercu.calques_equipement.size(), 4, "Équiper l'épée doit ajouter ses 2 calques dans l'aperçu")
	f.utiliser(FenetreInventaire.EQUIP, Equipement.case_de("tete"))   # Retire le casque depuis l'aperçu.
	egal(f.apercu.calques_equipement.size(), 3, "Retirer dans le menu Tab doit enlever le calque de l'aperçu")
	f.fermer()
	arbre().paused = false
	_remettre()


# Marche, attaque (slash / combat) et pose « porter » gardent tous les calques d'équipement alignés.
func test_animations_alignees_marche_attaque_porter() -> void:
	_preparer()
	for id in ["tunique", "pantalon", "bottes", "casque_cuir", "epee_bois"]:
		Sac.ajouter(id)
		Equipement.equiper(id)
	# 1. Marche sur la carte : tous les calques suivent la direction et l'image.
	var zone := creer_zone(12, 8)
	var h := Heros.new()
	h.look = ApparenceHeros.par_defaut()
	h.position = Vector2(3, 3) * Personnage.TAILLE_CASE
	zone.add_child(h)
	var a := h.apparence
	a.marcher(Vector2i.RIGHT)
	a._process(0.15)
	for calque in a.calques:
		egal(calque.frame_coords, Vector2i(a.colonne_affichee, Apparence.LIGNE_SELON_DIRECTION[Vector2i.RIGHT]), "Marche : un calque n'est pas aligné")
	# 2. Attaque (slash) : charge grand_slash (192x192) et slash.png (64x64) alignés.
	var app_attaque := Apparence.new()
	app_attaque.avec_equipement = true
	lanceur.add_child(app_attaque)
	app_attaque.charger_heros(ApparenceHeros.par_defaut(), "slash")
	egal(app_attaque.calques_equipement.size(), 6, "Attaque (slash) : les calques d'équipement doivent charger")
	app_attaque.ligne = Apparence.LIGNE_SELON_DIRECTION[Vector2i.DOWN]
	app_attaque._afficher(4)
	for calque in app_attaque.calques:
		egal(calque.frame_coords, Vector2i(4, Apparence.LIGNE_SELON_DIRECTION[Vector2i.DOWN]), "Attaque : un calque est désaligné")
	# 3. Pose « porter » : la tunique à manches longues est masquée (pas de double bras) et l'épée est rangée.
	var calque_tunique: Sprite2D = null
	var calques_armes: Array[Sprite2D] = []
	for c in a.calques_equipement:
		if c.texture and "longsleeve" in c.texture.resource_path:
			calque_tunique = c
		if c.get_meta("arme", false):
			calques_armes.append(c)
	verifier(calque_tunique != null, "La tunique à manches longues doit être dans les calques d'équipement")
	if calque_tunique != null:
		var tex_tunique_orig := calque_tunique.texture
		a.changer_pose("porter")
		verifier(calque_tunique.texture != tex_tunique_orig, "En portant, les manches longues de la tunique doivent être masquées")
		for c in calques_armes:
			verifier(not c.visible, "En portant, l'arme tenue doit être cachée")
		a.changer_pose("")
		egal(calque_tunique.texture, tex_tunique_orig, "En reposant, la tunique retrouve ses manches")
		for c in calques_armes:
			verifier(c.visible, "En reposant, l'arme redevient visible")
	_remettre()


# Porter un casque sur « tete » cache le chapeau du look (/hat/) sans cacher le casque ; le retirer le réaffiche.
func test_casque_cache_chapeau_du_look() -> void:
	_preparer()                                                  # Sauvegarde le sac et part sans équipement.
	var look := ApparenceHeros.par_defaut()                      # Look de départ du héros.
	for _i in CatalogueApparence.TETES.size():                   # Cherche une option de tête contenant un chapeau (/hat/).
		look.changer("tete", 1)                                  # Passe à l'option de tête suivante.
		if look.calques.any(func(c): return "/hat/" in String(c["dossier"])):   # Trouvé un calque dans /hat/.
			break                                                # Sort dès qu'un chapeau est sélectionné.
	var zone := creer_zone(12, 8)                                # Crée une carte de test.
	var h := Heros.new()                                         # Crée le héros...
	h.look = look                                                # ... avec le look portant un chapeau...
	h.position = Vector2(3, 3) * Personnage.TAILLE_CASE          # ... placé sur la carte.
	zone.add_child(h)                                            # Ajoute le héros à la scène (charge son apparence).
	h.set_process(false)                                         # Désactive le mouvement automatique.
	var app := h.apparence                                       # Raccourci vers son apparence.
	var chapeaux := app.calques.filter(func(c): return not (c in app.calques_equipement) and c.texture != null and "/hat/" in c.texture.resource_path)   # Calques /hat/ du look.
	verifier(not chapeaux.is_empty(), "Le look doit contenir au moins un calque /hat/")   # Vérifie la présence du chapeau.
	for c in chapeaux:                                           # Sans casque, le chapeau du look est visible.
		verifier(c.visible, "Sans casque, le chapeau du look doit être visible")
	Sac.ajouter("casque_cuir")                                   # Ajoute un casque au sac...
	verifier(Equipement.equiper("casque_cuir"), "Impossible d'équiper casque_cuir")   # ... et l'équipe sur la tête.
	egal(app.calques_equipement.size(), 1, "Le casque équipé doit ajouter son calque d'équipement")   # 1 calque ajouté.
	for c in app.calques_equipement:                             # Le casque lui-même reste visible.
		verifier(c.visible, "Le calque du casque équipé doit rester visible")
	for c in chapeaux:                                           # Avec casque, le chapeau du look est caché.
		verifier(not c.visible, "Avec casque, le chapeau du look doit être invisible")
	verifier(Equipement.retirer("tete"), "Impossible de retirer le casque")   # Retire le casque de la tête.
	for c in chapeaux:                                           # Sans casque à nouveau, le chapeau réapparaît.
		verifier(c.visible, "Casque retiré : le chapeau du look doit redevenir visible")
	_remettre()                                                  # Restaure le sac et l'équipement d'origine.
