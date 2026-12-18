# test_equipement_visuel.gd : casque, armure et arme portés se voient sur le héros (carte, menus, combat).
extends TestBase

var _avant := {}   # Le sac et l'équipement d'avant le test, remis à la fin.


func _preparer() -> void:
	_avant = Sac.vers_donnees()                                  # Garde l'état d'origine...
	Sac.reinitialiser()                                          # ... et part d'un sac vide, rien porté.


func _remettre() -> void:
	Sac.depuis_donnees(_avant)                                   # Remet le sac et l'équipement d'origine.


# Seules les armes ont des planches à dessiner, et elles existent (marche et frappe, derrière et devant).
func test_catalogue_chemins_lpc() -> void:
	for id in CatalogueObjets.OBJETS:
		var dossier := CatalogueObjets.lpc(id)
		if dossier == "":
			continue
		egal(Equipement.emplacement_de(id), "arme", "%s : seule une arme se voit sur le héros" % id)
		for f in ["walk/fg", "walk/bg", "grand_slash/fg", "grand_slash/bg"]:
			verifier(ResourceLoader.exists("%s/%s.png" % [dossier, f]), "%s : %s.png manquant" % [id, f])


# Un héros sur une petite carte d'essai.
func _heros() -> Heros:
	var h := Heros.new()
	h.look = ApparenceHeros.par_defaut()
	h.position = Vector2(3, 3) * Personnage.TAILLE_CASE
	creer_zone(12, 8).add_child(h)
	h.set_process(false)
	return h


# Sur la carte : casque, armure et épée ajoutent leurs calques dans le bon ordre ; pantalon/bottes ne changent rien ; un PNJ n'a jamais rien.
func test_casque_armure_et_arme_se_voient() -> void:
	_preparer()
	var avant_casque: bool = Reglages.montrer_casque
	Reglages.changer_montrer_casque(true)
	var h := _heros()
	var pnj := ajouter(h.get_parent(), Pnj.new(), Vector2i(6, 3)) as Pnj
	var app := h.apparence
	var nb_base := app.calques.size()
	for id in ["pantalon", "bottes"]:                              # Pantalon et bottes : stats seulement, pas de calque.
		Sac.ajouter(id)
		verifier(Equipement.equiper(id), "Impossible d'équiper %s" % id)
	egal(app.calques.size(), nb_base, "Pantalon et bottes ne doivent pas ajouter de calque")
	Sac.ajouter("armure_cuir")                                   # Armure équipée : au-dessus des habits (chemise).
	verifier(Equipement.equiper("armure_cuir"), "Impossible d'équiper armure_cuir")
	egal(app.calques_equipement.size(), 1, "L'armure équipée doit ajouter 1 calque")
	var calque_armure := app.calques_equipement[0]
	var calque_habit: Sprite2D = null
	for c in app.calques:
		if not (c in app.calques_equipement) and c.texture and "/torso/" in c.texture.resource_path:
			calque_habit = c
	verifier(calque_habit != null, "Le héros doit avoir un calque d'habit sur le torse")
	verifier(app.calques.find(calque_armure) > app.calques.find(calque_habit), "L'armure doit être dessinée au-dessus des habits")
	Sac.ajouter("casque_cuir")                                   # Casque équipé : au-dessus des cheveux.
	verifier(Equipement.equiper("casque_cuir"), "Impossible d'équiper casque_cuir")
	egal(app.calques_equipement.size(), 2, "Casque + armure : 2 calques d'équipement")
	var calque_casque := app.calques_equipement[0] if "leather_cap" in app.calques_equipement[0].texture.resource_path else app.calques_equipement[1]
	verifier(calque_casque.material != null, "Le casque de cuir doit avoir sa teinte cuir")
	var calque_cheveux: Sprite2D = null
	for c in app.calques:
		if not (c in app.calques_equipement) and c.texture and "/hair/" in c.texture.resource_path:
			calque_cheveux = c
	if calque_cheveux != null:
		verifier(app.calques.find(calque_casque) > app.calques.find(calque_cheveux), "Le casque doit être dessiné au-dessus des cheveux")
	Sac.ajouter("epee_bois")
	Equipement.equiper("epee_bois")
	egal(app.calques_equipement.size(), 4, "Épée + casque + armure : 4 calques")
	egal(pnj.apparence.calques_equipement.size(), 0, "Un PNJ ne doit jamais recevoir l'équipement du héros")
	Equipement.retirer("casque_cuir" if false else "tete")
	egal(app.calques_equipement.size(), 3, "Casque retiré : son calque doit disparaître")
	Equipement.retirer("corps")
	egal(app.calques_equipement.size(), 2, "Armure retirée : son calque doit disparaître")
	Equipement.retirer("arme")
	egal(app.calques.size(), nb_base, "Tout retiré : retour au nombre de calques d'origine")
	Reglages.changer_montrer_casque(avant_casque)
	_remettre()


# Réglage « Montrer le casque » : caché (absent sur la carte et dans le menu), mais le bonus de défense reste compté.
func test_reglage_montrer_casque() -> void:
	_preparer()
	var avant_casque: bool = Reglages.montrer_casque
	Reglages.changer_montrer_casque(true)
	Sac.ajouter("casque_cuir")
	verifier(Equipement.equiper("casque_cuir"), "Impossible d'équiper casque_cuir")
	var h := _heros()
	var apercu := Apparence.new()
	apercu.avec_equipement = true
	lanceur.add_child(apercu)
	apercu.charger_heros(ApparenceHeros.par_defaut(), "walk")
	egal(h.apparence.calques_equipement.size(), 1, "Casque visible : présent sur la carte")
	egal(apercu.calques_equipement.size(), 1, "Casque visible : présent dans le menu")
	var def_avec := Equipement.bonus("defense")
	verifier(def_avec > 0, "Le casque doit donner son bonus de défense")
	Reglages.changer_montrer_casque(false)
	egal(h.apparence.calques_equipement.size(), 0, "Réglage caché : le casque disparaît de la carte")
	egal(apercu.calques_equipement.size(), 0, "Réglage caché : le casque disparaît du menu")
	egal(Equipement.bonus("defense"), def_avec, "Réglage caché : le bonus du casque doit être gardé")
	Reglages.changer_montrer_casque(true)
	egal(h.apparence.calques_equipement.size(), 1, "Réglage réactivé : le casque revient sur la carte")
	Reglages.changer_montrer_casque(avant_casque)
	apercu.queue_free()
	_remettre()


# Porter un casque sur « tete » cache le chapeau du look (/hat/) sans cacher le casque ; le retirer le réaffiche.
func test_casque_cache_chapeau_du_look() -> void:
	_preparer()
	var avant_casque: bool = Reglages.montrer_casque
	Reglages.changer_montrer_casque(true)
	var look := ApparenceHeros.par_defaut()
	for _i in CatalogueApparence.TETES.size():
		look.changer("tete", 1)
		if look.calques.any(func(c): return "/hat/" in String(c["dossier"])):
			break
	var zone := creer_zone(12, 8)
	var h := Heros.new()
	h.look = look
	h.position = Vector2(3, 3) * Personnage.TAILLE_CASE
	zone.add_child(h)
	h.set_process(false)
	var app := h.apparence
	var chapeaux := app.calques.filter(func(c): return not (c in app.calques_equipement) and c.texture != null and "/hat/" in c.texture.resource_path)
	verifier(not chapeaux.is_empty(), "Le look doit contenir au moins un calque /hat/")
	for c in chapeaux:
		verifier(c.visible, "Sans casque, le chapeau du look doit être visible")
	Sac.ajouter("casque_cuir")
	verifier(Equipement.equiper("casque_cuir"), "Impossible d'équiper casque_cuir")
	for c in chapeaux:
		verifier(not c.visible, "Avec casque, le chapeau du look doit être invisible")
	Equipement.retirer("tete")
	for c in chapeaux:
		verifier(c.visible, "Casque retiré : le chapeau du look doit redevenir visible")
	Reglages.changer_montrer_casque(avant_casque)
	_remettre()


# Après sauvegarde et chargement de l'équipement, le casque et l'armure sont présents sur le héros.
func test_equipement_visible_apres_chargement() -> void:
	_preparer()
	var avant_casque: bool = Reglages.montrer_casque
	Reglages.changer_montrer_casque(true)
	Sac.ajouter("casque_cuir")
	Sac.ajouter("armure_cuir")
	Equipement.equiper("casque_cuir")
	Equipement.equiper("armure_cuir")
	var sauve := Equipement.vers_donnees()
	var h := _heros()
	egal(h.apparence.calques_equipement.size(), 2, "Avant réinitialisation : casque et armure visibles")
	Equipement.reinitialiser()
	egal(h.apparence.calques_equipement.size(), 0, "Après réinitialisation : plus rien de porté")
	Equipement.depuis_donnees(sauve)
	egal(h.apparence.calques_equipement.size(), 2, "Après chargement : casque et armure de nouveau visibles")
	Reglages.changer_montrer_casque(avant_casque)
	_remettre()


# Réglage « Arme en marchant » : cachée sur la carte tout de suite, mais toujours visible dans les menus.
func test_reglage_arme_en_marchant() -> void:
	_preparer()
	var avant: String = Reglages.affichage["arme"]
	Reglages.changer_affichage("arme", "toujours")
	Sac.ajouter("epee_bois")
	Equipement.equiper("epee_bois")
	var h := _heros()
	var apercu := Apparence.new()                                # Comme l'aperçu de l'onglet Héros.
	apercu.avec_equipement = true
	lanceur.add_child(apercu)
	apercu.charger_heros(ApparenceHeros.par_defaut(), "walk")
	egal(h.apparence.calques_equipement.size(), 2, "Visible : l'épée se voit sur la carte")
	Reglages.changer_affichage("arme", "auto")
	egal(h.apparence.calques_equipement.size(), 0, "Cachée : l'épée ne se voit plus sur la carte")
	egal(apercu.calques_equipement.size(), 2, "Dans le menu, l'arme se voit toujours")
	Reglages.changer_affichage("arme", avant)
	apercu.queue_free()
	_remettre()


# L'aperçu du menu suit l'arme en direct quand on l'équipe ou la retire.
func test_apercu_menu_tab() -> void:
	_preparer()
	Sac.ajouter("epee_bois")
	var monde := Node.new()
	lanceur.add_child(monde)
	var f: FenetreInventaire = GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)
	await arbre().process_frame
	egal(f.apercu.calques_equipement.size(), 0, "Rien de porté : pas d'arme dans l'aperçu")
	f.utiliser(FenetreInventaire.BAS, 0)
	egal(f.apercu.calques_equipement.size(), 2, "L'épée équipée doit se voir tout de suite dans l'aperçu")
	f.utiliser(FenetreInventaire.EQUIP, Equipement.case_de("arme"))
	egal(f.apercu.calques_equipement.size(), 0, "L'épée retirée doit quitter l'aperçu")
	f.fermer()
	arbre().paused = false
	_remettre()


# Marche, attaque et pose « porter » : arme, casque et armure restent alignés, et seule l'arme est rangée quand les mains sont prises.
func test_animations_alignees() -> void:
	_preparer()
	var avant_casque: bool = Reglages.montrer_casque
	Reglages.changer_montrer_casque(true)
	Sac.ajouter("epee_bois")
	Sac.ajouter("casque_cuir")
	Sac.ajouter("armure_cuir")
	Equipement.equiper("epee_bois")
	Equipement.equiper("casque_cuir")
	Equipement.equiper("armure_cuir")
	var a := _heros().apparence
	a.marcher(Vector2i.RIGHT)
	a._process(0.15)
	for calque in a.calques:
		egal(calque.frame_coords, Vector2i(a.colonne_affichee, Apparence.LIGNE_SELON_DIRECTION[Vector2i.RIGHT]), "Marche : un calque n'est pas aligné")
	var attaque := Apparence.new()
	attaque.avec_equipement = true
	lanceur.add_child(attaque)
	attaque.charger_heros(ApparenceHeros.par_defaut(), "slash")
	egal(attaque.calques_equipement.size(), 4, "Attaque : épée (2) + casque + armure doivent charger")
	attaque.ligne = Apparence.LIGNE_SELON_DIRECTION[Vector2i.DOWN]
	attaque._afficher(4)
	for calque in attaque.calques:
		egal(calque.frame_coords, Vector2i(4, Apparence.LIGNE_SELON_DIRECTION[Vector2i.DOWN]), "Attaque : un calque est désaligné")
	attaque.queue_free()
	a.changer_pose("porter")
	for c in a.calques_equipement:
		if c.get_meta("arme", false):
			verifier(not c.visible, "En portant, l'arme doit être cachée")
		else:
			verifier(c.visible, "En portant, le casque et l'armure restent visibles")
	a.changer_pose("")
	verifier(a.calques_equipement.all(func(c): return c.visible), "En reposant, tout redevient visible")
	Reglages.changer_montrer_casque(avant_casque)
	_remettre()
