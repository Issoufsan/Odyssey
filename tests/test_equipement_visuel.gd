# test_equipement_visuel.gd : seule l'ARME portée se voit sur le héros (16/12) : carte (réglable), menus, combat.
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


# Sur la carte : l'épée ajoute ses 2 calques, les habits et armures rien (et le look reste entier) ; un PNJ n'a jamais rien.
func test_seule_l_arme_se_voit() -> void:
	_preparer()
	var h := _heros()
	var pnj := ajouter(h.get_parent(), Pnj.new(), Vector2i(6, 3)) as Pnj
	var app := h.apparence
	var nb_base := app.calques.size()
	for id in ["casque_cuir", "armure_cuir", "pantalon", "bottes"]:
		Sac.ajouter(id)
		verifier(Equipement.equiper(id), "Impossible d'équiper %s" % id)
	egal(app.calques.size(), nb_base, "Un habit ou une armure ne doit pas changer l'image du héros")
	verifier(app.calques.all(func(c): return c.visible), "Les habits choisis à la création doivent rester visibles")
	Sac.ajouter("epee_bois")
	Equipement.equiper("epee_bois")
	egal(app.calques_equipement.size(), 2, "L'épée : un calque derrière le corps, un devant")
	egal(pnj.apparence.calques_equipement.size(), 0, "Un PNJ ne doit jamais recevoir l'arme du héros")
	verifier(app.calques.find(app.calques_equipement[0]) < app.calques.find(app.calque_corps), "L'arme derrière (bg) doit être sous le corps")
	egal(app.calques.back(), app.calques_equipement[1], "L'arme devant (fg) doit être au-dessus de tout")
	Equipement.retirer("arme")
	egal(app.calques.size(), nb_base, "Arme retirée : retour au nombre de calques d'origine")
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


# Marche, attaque et pose « porter » : l'arme reste alignée, et elle est rangée quand les mains sont prises.
func test_animations_alignees() -> void:
	_preparer()
	Sac.ajouter("epee_bois")
	Equipement.equiper("epee_bois")
	var a := _heros().apparence
	a.marcher(Vector2i.RIGHT)
	a._process(0.15)
	for calque in a.calques:
		egal(calque.frame_coords, Vector2i(a.colonne_affichee, Apparence.LIGNE_SELON_DIRECTION[Vector2i.RIGHT]), "Marche : un calque n'est pas aligné")
	var attaque := Apparence.new()
	attaque.avec_equipement = true
	lanceur.add_child(attaque)
	attaque.charger_heros(ApparenceHeros.par_defaut(), "slash")
	egal(attaque.calques_equipement.size(), 2, "Attaque : les calques de l'épée doivent charger")
	attaque.ligne = Apparence.LIGNE_SELON_DIRECTION[Vector2i.DOWN]
	attaque._afficher(4)
	for calque in attaque.calques:
		egal(calque.frame_coords, Vector2i(4, Apparence.LIGNE_SELON_DIRECTION[Vector2i.DOWN]), "Attaque : un calque est désaligné")
	attaque.queue_free()
	a.changer_pose("porter")
	verifier(a.calques_equipement.all(func(c): return not c.visible), "En portant, l'arme doit être cachée")
	a.changer_pose("")
	verifier(a.calques_equipement.all(func(c): return c.visible), "En reposant, l'arme redevient visible")
	_remettre()
