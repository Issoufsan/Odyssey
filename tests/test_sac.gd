# test_sac.gd : le SAC du héros (piles, maximum, sac plein, pièces à part) et RAMASSER les objets par terre.
# Tout est essayé dans le bac à sable (F2 puis le chemin de l'est du village d'essai), où 5 objets attendent par terre.

extends TestBase

const BAC := "res://jeu/essai/bac_a_sable.tscn"
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"


# Un monde sur le bac à sable, le héros à cette case, regardant dans cette direction (sac vide au départ).
func _monde(c: Vector2i, regard: Vector2i) -> Monde:
	Sac.reinitialiser()
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, c, regard, HEROS)
	await arbre().process_frame
	return monde


# L'objet par terre qui porte cet identifiant, ou null.
func _objet(monde: Monde, identifiant: String) -> ObjetAuSol:
	return monde.zone.get_node_or_null("Objet_" + identifiant) as ObjetAuSol


# ------------------------------------------------------------------ LE SAC

# Les objets pareils s'empilent jusqu'à leur maximum (99 pommes), puis prennent une nouvelle case.
func test_piles_et_maximum() -> void:
	Sac.reinitialiser()
	egal(Sac.contenu.taille(), 10, "La besace du début doit avoir 10 cases (2 rangées de 5)")
	egal(Sac.ajouter("pomme", 103), 0, "103 pommes doivent rentrer")
	egal(Sac.contenu.pile_a(0), {"id": "pomme", "n": 99}, "La 1re pile doit être pleine (99)")
	egal(Sac.contenu.pile_a(1), {"id": "pomme", "n": 4}, "Le reste dans la 2e case")
	Sac.ajouter("pomme", 3)
	egal(Sac.contenu.pile_a(1), {"id": "pomme", "n": 7}, "Les nouvelles pommes complètent la pile entamée")
	Sac.ajouter("pomme", 95)
	egal(Sac.contenu.pile_a(1), {"id": "pomme", "n": 99}, "Une pile ne dépasse jamais 99")
	egal(Sac.contenu.pile_a(2), {"id": "pomme", "n": 3}, "Le surplus va dans une nouvelle case")
	Sac.retirer("pomme", 95)                                  # 201 - 95 = 106 pommes : la 3e case se vide, la 2e garde 7.
	Sac.ajouter("livre_guilde", 1)
	Sac.ajouter("livre_breches", 1)
	egal(Sac.contenu.pile_a(2)["id"], "livre_guilde", "Un livre prend sa propre case")
	egal(Sac.contenu.pile_a(3)["id"], "livre_breches", "Un livre ne s'empile pas (1 par case)")
	egal(Sac.compter("pomme"), 106, "Compter les pommes")
	verifier(Sac.retirer("pomme", 10), "Retirer 10 pommes doit marcher")
	egal(Sac.compter("pomme"), 96, "Il doit rester 96 pommes")
	verifier(not Sac.retirer("pomme", 200), "On ne peut pas retirer plus qu'on n'a")
	egal(Sac.compter("pomme"), 96, "Un retrait refusé ne change rien")
	Sac.reinitialiser()


# Le maximum par case SELON L'OBJET (décision du 2026-12-07) : 99 petits objets, 20 potions, 1 arme / outil / livre.
func test_maximum_selon_l_objet() -> void:
	for id in ["pomme", "pain", "gateau", "champignon", "sauge", "plume"]:
		egal(CatalogueObjets.max_pile(id), 99, "%s : 99 par case (petit objet)" % id)
	egal(CatalogueObjets.max_pile("potion_soin"), 20, "Potion : 20 par case")
	for id in ["hachette", "couteau", "tunique", "gourde", "livre_guilde"]:
		egal(CatalogueObjets.max_pile(id), 1, "%s : 1 par case" % id)
	for id in CatalogueObjets.OBJETS:                         # Règle générale, par catégorie.
		var cat := CatalogueObjets.categorie(id)
		if cat in ["nourriture", "materiau"]:
			egal(CatalogueObjets.max_pile(id), CatalogueObjets.PETIT, "%s (%s) : 99 par case" % [id, cat])
		elif cat == "potion":
			egal(CatalogueObjets.max_pile(id), CatalogueObjets.POTION, "%s (potion) : 20 par case" % id)
		elif cat in ["livre", "habit"]:
			egal(CatalogueObjets.max_pile(id), CatalogueObjets.UNIQUE, "%s (%s) : 1 par case" % [id, cat])
	Sac.reinitialiser()
	egal(Sac.ajouter("potion_soin", 25), 0, "25 potions rentrent...")
	egal(Sac.contenu.pile_a(0), {"id": "potion_soin", "n": 20}, "... 20 dans la 1re case")
	egal(Sac.contenu.pile_a(1), {"id": "potion_soin", "n": 5}, "... et 5 dans la 2e")
	Sac.ajouter("hachette", 2)
	egal(Sac.contenu.pile_a(2), {"id": "hachette", "n": 1}, "Les hachettes ne s'empilent pas")
	egal(Sac.contenu.pile_a(3), {"id": "hachette", "n": 1}, "Une hachette par case")
	Sac.reinitialiser()


# Sac plein : ce qui ne rentre pas est rendu (rien ne disparaît).
func test_sac_plein() -> void:
	Sac.reinitialiser()
	egal(Sac.ajouter("pomme", 10 * 99), 0, "10 piles de 99 pommes doivent rentrer")
	verifier(Sac.contenu.est_plein(), "Le sac doit être plein")
	egal(Sac.ajouter("pomme", 3), 3, "Sac plein : les 3 pommes de trop doivent être rendues")
	egal(Sac.ajouter("pain", 1), 1, "Sac plein : le pain doit être rendu")
	egal(Sac.compter("pomme"), 10 * 99, "Le contenu ne change pas")
	Sac.agrandir(18)                                          # Le sac grandit (prévu pour plus tard).
	egal(Sac.contenu.taille(), 18, "Le sac doit pouvoir grandir")
	egal(Sac.ajouter("pain", 1), 0, "Après agrandissement, le pain rentre")
	Sac.reinitialiser()
	egal(Sac.contenu.taille(), 10, "Une nouvelle partie revient à la besace")


# Les pièces vont dans un compteur à part (elles ne prennent pas de case).
func test_pieces_a_part() -> void:
	Sac.reinitialiser()
	egal(Sac.ajouter(Sac.PIECES, 7), 0, "Les pièces sont toujours acceptées")
	egal(Sac.pieces(), 7, "Le compteur de pièces")
	egal(EtatHeros.pieces, 7, "Les pièces du sac sont celles du héros (affichées en haut à gauche)")
	verifier(Sac.contenu.pile_a(0) == null, "Les pièces ne doivent pas prendre de case")
	verifier(Sac.retirer(Sac.PIECES, 5) and Sac.pieces() == 2, "Payer 5 pièces")
	Sac.reinitialiser()


# Le sac prévient quand il change (pour l'affichage), et se sauvegarde / se recharge.
func test_signal_et_sauvegarde() -> void:
	Sac.reinitialiser()
	var compte := [0]
	var quand := func(): compte[0] += 1
	Sac.contenu.change.connect(quand)
	Sac.ajouter("pain", 2)
	Sac.contenu.change.disconnect(quand)
	verifier(compte[0] >= 1, "Le signal « change » n'est pas envoyé")
	Sac.noter_pris("bac_a_sable/pomme", 1)
	var donnees := Sac.vers_donnees()
	Sac.reinitialiser()
	Sac.depuis_donnees(donnees)
	egal(Sac.compter("pain"), 2, "Le contenu du sac doit revenir après rechargement")
	egal(Sac.deja_pris("bac_a_sable/pomme"), 1, "Les objets ramassés doivent être retenus")
	Sac.reinitialiser()


# ------------------------------------------------------------------ RAMASSER

# « [E] Ramasser » : l'objet va dans le sac, « +1 Pomme » monte, l'objet disparaît... et ne revient JAMAIS.
func test_ramasser_une_seule_fois() -> void:
	var monde: Monde = await _monde(Vector2i(10, 13), Vector2i.UP)   # La pomme est juste au-dessus.
	var h := monde.heros
	var pomme := _objet(monde, "pomme")
	verifier(pomme != null, "Pas de pomme par terre dans le bac à sable")
	if pomme == null:
		return
	egal(h.cible_devant(), pomme, "Le héros ne voit pas la pomme devant lui")
	h._maj_indice()
	egal(h.etiquette.verbe.text, "Ramasser : Pomme", "Face à un objet par terre : « Ramasser : Pomme »")
	verifier(h.interagir(), "E ne fait rien face à la pomme")
	egal(Sac.compter("pomme"), 1, "La pomme n'est pas dans le sac")
	verifier(_objet(monde, "pomme") == null, "La pomme est toujours par terre")
	verifier(monde.zone.est_libre(Vector2i(10, 12)), "La case de la pomme doit se libérer")
	var messages := monde.zone.get_children().filter(func(n): return n is MessageFlottant)
	verifier(messages.size() == 1 and messages[0].texte.text == "+1 Pomme", "Pas de message « +1 Pomme »")
	h._maj_indice()
	verifier(not h.etiquette.visible, "L'étiquette « Ramasser » reste affichée après le ramassage")
	verifier(not h.interagir(), "On ne peut pas ramasser deux fois")
	egal(Sac.compter("pomme"), 1, "Une seule pomme doit être prise")
	monde._installer("res://jeu/essai/essai_prairie.tscn", Vector2i(1, 10), Vector2i.RIGHT)   # On part...
	monde._installer(BAC, Vector2i(10, 13), Vector2i.UP)                                       # ... et on revient.
	verifier(_objet(monde, "pomme") == null, "La pomme est revenue après un changement de carte")
	verifier(_objet(monde, "pain") != null, "Les objets pas encore ramassés doivent rester")
	Sac.reinitialiser()


# Sac plein : l'objet reste par terre, un message prévient.
func test_ramasser_sac_plein() -> void:
	var monde: Monde = await _monde(Vector2i(10, 13), Vector2i.UP)
	Sac.ajouter("pain", Sac.TAILLE_BESACE * CatalogueObjets.max_pile("pain"))   # Le sac est plein de pain.
	monde.heros.interagir()
	verifier(_objet(monde, "pomme") != null, "Sac plein : la pomme ne doit pas disparaître")
	verifier(monde.dialogue.ouverte and "plein" in monde.dialogue.texte.text, "Pas de message « sac plein »")
	egal(Sac.deja_pris(Sac.cle_carte(monde.zone) + "/pomme"), 0, "Une pomme pas prise ne doit pas être notée")
	Sac.reinitialiser()


# Les pièces par terre vont dans le compteur.
func test_ramasser_des_pieces() -> void:
	var monde: Monde = await _monde(Vector2i(15, 15), Vector2i.DOWN)   # Les 5 pièces sont juste en dessous.
	verifier(monde.heros.interagir(), "E ne fait rien face aux pièces")
	egal(Sac.pieces(), 5, "Les 5 pièces ne sont pas dans le compteur")
	verifier(Sac.contenu.pile_a(0) == null, "Les pièces ne doivent pas prendre de case du sac")
	Sac.reinitialiser()


# Tous les objets à ramasser du bac à sable sont là, et chacun est accessible (une case libre à côté).
func test_cinq_objets_au_bac_a_sable() -> void:
	var monde: Monde = await _monde(Vector2i(2, 10), Vector2i.RIGHT)
	var objets := monde.zone.get_children().filter(func(n): return n is ObjetAuSol)
	egal(objets.size(), 5, "Il faut 5 objets à ramasser au bac à sable")
	for o in objets:
		var c: Vector2i = o.case_ancrage()
		var accessible := false
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			accessible = accessible or monde.zone.est_libre(c + d)
		verifier(accessible, "Objet inaccessible : %s en %s" % [o.objet, c])
	Sac.reinitialiser()


# La qualité des équipements et son halo dans les cases du sac (pas de halo sur un pain ou une case vide).
func test_qualite_et_halo() -> void:
	egal(CatalogueObjets.qualite("epee_bois"), "commune", "L'épée en bois doit être commune")
	egal(CatalogueObjets.qualite("pain"), "", "Le pain n'a pas de qualité")
	egal(CatalogueObjets.couleur_qualite("pain"), Color.TRANSPARENT, "Un objet sans qualité a une couleur transparente")
	Sac.reinitialiser()
	Sac.ajouter("epee_bois", 1)                                   # Case 0 : un équipement.
	Sac.ajouter("pain", 1)                                        # Case 1 : de la nourriture.
	var f := FenetreInventaire.ouvrir(lanceur)                    # Ouvre le sac (case 2+ vides).
	await arbre().process_frame
	egal(f.cases_sac[0].qualite, "commune", "La case de l'épée en bois doit avoir la qualité commune")
	verifier(f.cases_sac[0]._halo_de(f.cases_sac[0].qualite) != null, "La case d'un équipement doit montrer son halo")
	egal(f.cases_sac[1].qualite, "", "La case du pain ne doit pas avoir de qualité")
	verifier(f.cases_sac[1]._halo_de(f.cases_sac[1].qualite) == null, "La case d'un pain ne doit pas montrer de halo")
	egal(f.cases_sac[2].qualite, "", "Une case vide ne doit pas avoir de qualité")
	verifier(f.cases_sac[2]._halo_de(f.cases_sac[2].qualite) == null, "Une case vide ne doit pas montrer de halo")
	f.curseur = [FenetreInventaire.BAS, 0]                        # Fiche de l'épée : qualité affichée.
	f._maj_bulle()
	verifier(f.bulle_qualite.visible, "La fiche d'un équipement doit montrer sa qualité")
	egal(f.bulle_qualite.text, "Commune", "La fiche doit écrire « Commune »")
	f.curseur = [FenetreInventaire.BAS, 1]                        # Fiche du pain : qualité cachée.
	f._maj_bulle()
	verifier(not f.bulle_qualite.visible, "La fiche d'un pain ne doit pas montrer de qualité")
	f.fermer()
	Sac.reinitialiser()
