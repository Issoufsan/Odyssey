# test_menu_heros.gd : l'onglet HÉROS du grand menu (16/12) : l'équipe, l'équipement de chacun, le chef, les points de force,
# la fiche fixe, le tri. Essayé au bac à sable des compagnons (Lysa est là).
extends TestBase

const CARTE := "res://jeu/essai/bac_a_sable_compagnons.tscn"
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"
const B := FenetreInventaire.BAS          # Le sac.
const E := FenetreInventaire.EQUIP        # Les emplacements.
const Q := FenetreInventaire.EQUIPE       # L'équipe.
const P := FenetreInventaire.POINTS       # Les plaques.

var _avant := {}   # Le sac d'avant le test, remis à la fin.


# Le monde avec Lysa, un sac vide, et l'onglet Héros ouvert avec ces objets dans le sac.
func _ouvrir(objets: Array) -> FenetreInventaire:
	_avant = Sac.vers_donnees()
	Sac.reinitialiser()
	for id in objets:
		Sac.ajouter(id)
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(CARTE, Vector2i(3, 11), Vector2i.RIGHT, HEROS)
	await _images()
	var f: FenetreInventaire = GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)
	await _images()
	return f


# Ferme tout et remet le sac d'avant.
func _finir(f: FenetreInventaire) -> void:
	f.fermer()
	arbre().paused = false
	Sac.depuis_donnees(_avant)


# Attend quelques images.
func _images(n := 3) -> void:
	for i in n:
		await arbre().process_frame


# Appuie sur une action (touche).
func _action(f: FenetreInventaire, nom: String) -> void:
	var a := InputEventAction.new()
	a.action = nom
	a.pressed = true
	f._input(a)


# La case du sac qui contient cet objet.
func _case(id: String) -> int:
	return Sac.contenu.cases.find_custom(func(p): return p != null and p["id"] == id)


# Lysa porte ses propres objets : ses points montent (au menu et en combat), pas ceux du héros ; la sauvegarde les garde.
func test_equiper_lysa() -> void:
	var f: FenetreInventaire = await _ouvrir(["casque_cuir", "epee_bois", "potion_soin"])
	egal(f.cartes_equipe.map(func(c): return c.qui), ["", "Lysa", "Sept"], "L'équipe doit montrer le héros et les deux qui le suivent")
	var avant := DonneesCompagnons.creer("Lysa").defense
	var heros_avant := Progression.combattant().defense
	f.curseur = [Q, 0]
	f.deplacer_curseur(Vector2i.DOWN)                            # Bas : Lysa s'affiche.
	egal(f.personne, "Lysa", "Le curseur sur Lysa doit la montrer")
	f.utiliser(B, _case("casque_cuir"))
	egal(Equipement.porte("tete", "Lysa"), "casque_cuir", "Lysa ne porte pas le casque")
	egal(Equipement.porte("tete"), "", "Le casque de Lysa est aussi sur le héros")
	egal(DonneesCompagnons.creer("Lysa").defense, avant + 3, "Le casque ne protège pas Lysa en combat")
	egal(Progression.combattant().defense, heros_avant, "Le casque de Lysa protège le héros")
	egal(f.cases_points[1].chiffre.text, str(avant + 3), "La plaque Défense de Lysa n'a pas changé")
	f.curseur = [B, _case("epee_bois")]
	f._maj()
	verifier(f.bulle_effets.visible and "ne porte que des arcs" in f.bulle_effets.text, "La fiche n'explique pas le refus (#57)")
	f.utiliser(B, _case("epee_bois"))                            # L'épée : refusée, elle a son arc.
	egal(Equipement.porte("arme", "Lysa"), "", "Lysa a pris une épée")
	egal(Sac.compter("epee_bois"), 1, "L'épée refusée a disparu")
	verifier("arc" in f.message.text, "Aucun message n'explique le refus (%s)" % f.message.text)
	f.cliquer(B, _case("epee_bois"))                             # Pareil en la posant à la main.
	f.cliquer(E, Equipement.case_de("arme"))
	egal(Equipement.porte("arme", "Lysa"), "", "L'épée posée à la main est acceptée par Lysa")
	f._rendre_main()
	var d := Sac.vers_donnees()                                  # La sauvegarde.
	Sac.reinitialiser()
	egal(Equipement.porte("tete", "Lysa"), "", "Une nouvelle partie garde l'équipement de Lysa")
	Sac.depuis_donnees(d)
	egal(Equipement.porte("tete", "Lysa"), "casque_cuir", "L'équipement de Lysa est perdu à la sauvegarde")
	f.utiliser(E, Equipement.case_de("tete"))                    # Retirer : dans le sac commun.
	egal(Sac.compter("casque_cuir"), 1, "Le casque retiré n'est pas revenu dans le sac")
	_finir(f)


# Une potion bue avec Lysa affichée la soigne, elle (pas le héros).
func test_potion_pour_lysa() -> void:
	var f: FenetreInventaire = await _ouvrir(["potion_soin"])
	var lysa: Compagnon = f._compagnon("Lysa")
	f.choisir_personne("Lysa")
	f.utiliser(B, 0)
	egal(Sac.compter("potion_soin"), 1, "En pleine forme, la potion de Lysa est bue pour rien")
	lysa.pv = 10
	f.utiliser(B, 0)
	egal(lysa.pv, 30, "La potion ne rend pas 20 PV à Lysa")
	egal(Sac.compter("potion_soin"), 0, "La potion bue est encore dans le sac")
	_finir(f)


# F : la personne choisie devient le chef (★) ; gardé à la sauvegarde.
func test_chef() -> void:
	var f: FenetreInventaire = await _ouvrir([])
	egal(Equipe.chef, "", "Au début, le chef est le héros")
	f.choisir_personne("Lysa")
	_action(f, "agripper")
	egal(Equipe.chef, "Lysa", "F ne fait pas de Lysa le chef")
	verifier("★" in f.cartes_equipe[1].textes[0].text and not "★" in f.cartes_equipe[0].textes[0].text, "L'étoile n'est pas sur la bonne personne")
	var d := Sac.vers_donnees()
	Sac.reinitialiser()
	Sac.depuis_donnees(d)
	egal(Equipe.chef, "Lysa", "Le chef est perdu à la sauvegarde")
	_finir(f)


# Le curseur passe partout : équipe ← emplacements ← sac, et les plaques dessous, qui s'expliquent dans la fiche.
func test_curseur_partout() -> void:
	var f: FenetreInventaire = await _ouvrir(["armure_cuir"])
	f.curseur = [B, 5]
	f.deplacer_curseur(Vector2i.LEFT)
	egal(f.curseur, [E, 5], "Gauche depuis le sac : les emplacements de droite")
	f.deplacer_curseur(Vector2i.LEFT)
	egal(f.curseur, [E, 1], "Encore gauche : les emplacements de gauche")
	f.deplacer_curseur(Vector2i.LEFT)
	egal(f.curseur, [Q, 0], "Encore gauche : l'équipe")
	f.deplacer_curseur(Vector2i.RIGHT)
	for i in 4:
		f.deplacer_curseur(Vector2i.DOWN)
	egal(f.curseur, [P, 0], "Sous les emplacements : les plaques")
	f.deplacer_curseur(Vector2i.RIGHT)
	egal(f.bulle_nom.text, "Défense", "La fiche n'explique pas la Défense")
	verifier("griffes" in f.bulle_texte.text and not "Esprit" in f.bulle_texte.text, "L'explication de la Défense n'est pas la bonne")
	f.curseur = [B, 0]                                           # L'armure de cuir : ce qu'elle changerait.
	f._maj()
	var d: int = f.valeurs["defense"]
	egal(f.bulle_compare.text, "Défense %d → %d (+5)" % [d, d + 5], "La comparaison est fausse")
	egal(f.cases_points[1].chiffre.text, "%d → %d" % [d, d + 5], "La plaque doit montrer le total à venir (#56)")
	egal(f.cases_points[1].chiffre.get_theme_color("font_color"), FenetreInventaire.VERT, "Un total qui monte est en vert")
	egal(f.cases_points[0].chiffre.text, str(f.valeurs["force"]), "La Force ne change pas")
	verifier(f.titre_compare.visible and f.bulle_compare.visible, "La comparaison est cachée")
	verifier(f.bulle_texte.get_index() < f.bulle_compare.get_index(), "La description doit être avant « Si tu l'équipes » (maquette B)")
	f.utiliser(B, 0)                                             # Portée : la comparaison disparaît, la plaque montre le nouveau total.
	f._maj()
	egal(f.cases_points[1].chiffre.text, str(d + 5), "Une fois équipée, la plaque montre le total")
	_finir(f)


# #33 et #34 : la fiche ne couvre aucune case, et rien ne bouge ni ne change de taille quand on choisit un objet ou qu'un message s'affiche.
func test_rien_ne_bouge_rien_n_est_cache() -> void:
	var f: FenetreInventaire = await _ouvrir(["armure_cuir", "livre_guilde", "pomme"])
	var depart := []
	for choix in [[B, 9], [B, 0], [B, 1], [B, 2], [P, 1], [E, 0], [Q, 1]]:
		f.curseur = choix
		f._maj()
		f._dire("" if choix[0] == B else "Un message plus long que d'habitude pour voir si la fenêtre bouge quand il apparaît.")
		await _images()
		var places := [f.cadre.get_global_rect(), f.bulle.get_global_rect(), f.cases_sac[0].get_global_rect(), f.cases_equip[0].get_global_rect(), f.cases_points[0].get_global_rect().position]
		if depart.is_empty():
			depart = places
		egal(places, depart, "Quelque chose bouge quand on choisit %s" % [choix])
	for c in f.cases_sac + f.cases_equip + f.cases_points + f.cartes_equipe:
		verifier(not f.bulle.get_global_rect().intersects(c.get_global_rect()), "La fiche cache une case")
	var ecran := f.get_viewport().get_visible_rect()
	verifier(ecran.encloses(f.cadre.get_global_rect()), "Le menu sort de l'écran")
	egal(f.cadre.scale, Vector2.ONE, "Le menu est rapetissé alors que le texte a sa taille normale")
	_finir(f)


# La fiche de CHAQUE objet tient dans son cadre sans défiler (texte normal), même avec un grand sac.
func test_fiche_de_chaque_objet_tient() -> void:
	var f: FenetreInventaire = await _ouvrir([])
	Sac.agrandir(30)
	f.curseur = [B, 0]
	for id in CatalogueObjets.OBJETS:
		Sac.contenu.mettre(0, Inventaire.pile(id, 1))
		await _images(2)
		verifier(f.bulle_contenu.size.y <= f.defile_fiche.size.y, "La fiche de « %s » est trop longue : %d pour %d" % [id, f.bulle_contenu.size.y, f.defile_fiche.size.y])
	_finir(f)


# La besace : 2 rangées de 5, pas de tri. Un grand sac : il défile (la case choisie reste visible) et T le trie.
func test_grand_sac_defile_et_se_trie() -> void:
	var f: FenetreInventaire = await _ouvrir([])
	egal([f.cases_sac.size(), f.grille_sac.columns], [10, 5], "La besace doit avoir 2 rangées de 5")
	verifier(not f.bouton_trier.visible, "La petite besace propose de trier")
	Sac.agrandir(30)
	Sac.contenu.mettre(3, Inventaire.pile("livre_guilde", 1))
	Sac.contenu.mettre(7, Inventaire.pile("pomme", 60))
	Sac.contenu.mettre(12, Inventaire.pile("potion_soin", 2))
	Sac.contenu.mettre(29, Inventaire.pile("pomme", 60))
	await _images()
	verifier(f.bouton_trier.visible, "Le grand sac ne propose pas de trier")
	f.curseur = [B, 24]
	f.deplacer_curseur(Vector2i.DOWN)                            # Tout en bas : la grille défile.
	await _images()
	verifier(f.defile_sac.get_global_rect().grow(1).encloses(f.cases_sac[29].get_global_rect()), "La case choisie est cachée sous le bord")
	egal(f.case_sous(f.cases_sac[0].get_global_rect().get_center()), ["", -1], "Une case cachée par le défilement se clique")
	egal(f.cadre.scale, Vector2.ONE, "Le menu est rapetissé avec un grand sac")
	_action(f, "trier")
	egal([0, 1, 2, 3].map(func(i): return Sac.contenu.pile_a(i)), [{"id": "potion_soin", "n": 2}, {"id": "pomme", "n": 99}, {"id": "pomme", "n": 21}, {"id": "livre_guilde", "n": 1}], "T ne trie pas le sac")
	_finir(f)


# #53 : X jette la pile choisie, seulement au 2e appui ; jamais un objet important, ni celui qu'une quête attend.
func test_jeter() -> void:
	var f: FenetreInventaire = await _ouvrir(["pomme", "insigne_gorn", "gateau"])
	f.curseur = [B, _case("pomme")]
	_action(f, "jeter")
	egal(Sac.compter("pomme"), 1, "Un seul appui sur X jette déjà l'objet")
	verifier("détruit" in f.message.text, "Le jeu ne prévient pas que l'objet sera détruit")
	f._dire("")                                                  # Le message est passé : il faut redemander.
	_action(f, "jeter")
	egal(Sac.compter("pomme"), 1, "Une vieille demande suffit pour jeter")
	_action(f, "jeter")
	egal(Sac.compter("pomme"), 0, "Deux appuis sur X ne jettent pas l'objet")
	f.curseur = [B, _case("insigne_gorn")]
	for i in 2:
		_action(f, "jeter")
	egal(Sac.compter("insigne_gorn"), 1, "Un objet important a été jeté")
	var quetes: Dictionary = Quetes.etats.duplicate(true)        # Une quête attend le gâteau.
	for id in DonneesQuetes.QUETES:
		for k in DonneesQuetes.QUETES[id]["etapes"].size():
			if DonneesQuetes.QUETES[id]["etapes"][k].get("donner", "") == "gateau":
				Quetes.etats[id] = {"etape": k, "terminee": false}
	verifier(Quetes.demande("gateau"), "La quête du gâteau ne le demande pas")
	f.curseur = [B, _case("gateau")]
	for i in 2:
		_action(f, "jeter")
	egal(Sac.compter("gateau"), 1, "Le gâteau de la quête a été jeté")
	Quetes.etats = quetes
	_finir(f)


# #52 : comme la maquette B : onglets au milieu, les 5 cases aussi larges que la fiche, les emplacements plus hauts que les cases du sac.
func test_comme_la_maquette() -> void:
	var f: FenetreInventaire = await _ouvrir(["armure_cuir"])
	var bande: Control = f.get_node("BandeOnglets")
	proche(bande.get_global_rect().get_center().x, f.cadre.get_global_rect().get_center().x, "Les onglets ne sont pas au milieu")
	proche(f.cases_sac[4].get_global_rect().end.x, f.bulle.get_global_rect().end.x, "La fiche n'est pas aussi large que les 5 cases")
	proche(f.cases_sac[0].get_global_rect().position.x, f.bulle.get_global_rect().position.x, "La fiche n'est pas alignée avec les cases")
	verifier(f.cases_equip[0].size.y > f.cases_sac[0].size.y, "Les emplacements ne remplissent pas la hauteur")
	_finir(f)


# Vrai à 1 pixel près.
func proche(a: float, b: float, texte: String) -> void:
	verifier(absf(a - b) <= 1.0, "%s (%s et %s)" % [texte, a, b])
