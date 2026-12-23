# test_boutique.gd : les BOUTIQUES (jeu/objets/boutique.gd, donnees_boutiques.gd) et leur FENÊTRE façon Minecraft
# (jeu/interface/fenetre_boutique.gd) : acheter, vendre, refus clairs, prix selon l'amitié, marchands de Valcreux.
# Essayé dans le bac à sable « Boutique et journal » (village d'essai, F2, sortie sud-est).

extends TestBase

const BAC := "res://jeu/essai/bac_a_sable_boutique.tscn"
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"
const H := FenetreInventaire.HAUT
const B := FenetreInventaire.BAS


# Tout comme au début : sac vide, 0 pièce, stocks de départ, amitié 5 pour tous, aucune quête.
func _remettre() -> void:
	Sac.reinitialiser()
	EtatHeros.reinitialiser()
	Boutique.reinitialiser()
	Amitie.reinitialiser()
	Emotes.reinitialiser()
	arbre().paused = false


# La case d'un inventaire qui contient cet objet (-1 sinon).
func _case_de(inv: Inventaire, id: String) -> int:
	for i in inv.taille():
		var p = inv.pile_a(i)
		if p != null and p["id"] == id:
			return i
	return -1


# ------------------------------------------------------------------ PRIX

# Le prix d'achat baisse de 1 % par point d'amitié au-delà de 5 ; la vente = 40 % (arrondi en dessous, au moins 1).
func test_prix_selon_amitie() -> void:
	_remettre()
	egal(Boutique.prix_achat("hachette", "essai"), 40, "Amitié 5 : le prix de base")
	Amitie.regler("Marchande d'essai", 10)
	egal(Boutique.prix_achat("hachette", "essai"), 38, "Amitié 10 : -5 % (40 → 38)")
	Amitie.regler("Marchande d'essai", 7)
	egal(Boutique.prix_achat("hachette", "essai"), 39, "Amitié 7 : -2 % (40 → 39)")
	Amitie.regler("Marchande d'essai", 0)
	egal(Boutique.prix_achat("hachette", "essai"), 40, "En dessous de 5 : pas de hausse")
	Amitie.regler("Marchande d'essai", 25)
	egal(Amitie.de("Marchande d'essai"), 10, "L'amitié ne dépasse pas 10")
	egal(Boutique.prix_achat("hachette", "brunn"), 40, "L'amitié d'un marchand ne change pas les prix d'un autre")
	egal(Boutique.prix_vente("hachette"), 16, "Vente : 40 % de 40")
	egal(Boutique.prix_vente("pain"), 2, "Vente : 40 % de 6, arrondi en dessous")
	egal(Boutique.prix_vente("plume"), 1, "Vente : au moins 1 pièce")
	egal(Boutique.prix_vente("gourde"), 0, "Un objet sans prix ne se vend pas")
	for m in DonneesBoutiques.MARCHANDS:                       # Chaque objet vendu par un marchand existe et a un prix.
		for e in DonneesBoutiques.MARCHANDS[m]["stock"]:
			verifier(CatalogueObjets.existe(e[0]), "%s vend « %s », absent du catalogue" % [m, e[0]])
			verifier(Boutique.prix_de_base(e[0]) > 0, "%s vend « %s » sans prix" % [m, e[0]])
	_remettre()


# ------------------------------------------------------------------ ACHETER, VENDRE, REFUSER

# Acheter : on paie, l'objet va dans le sac, le stock baisse.
func test_acheter() -> void:
	_remettre()
	Sac.ajouter(Sac.PIECES, 20)
	var etal := Boutique.stock("essai")
	var i := _case_de(etal, "pain")
	verifier(i >= 0, "La marchande d'essai vend du pain")
	var r := Boutique.acheter("essai", i, 1)
	egal(r["n"], 1, "Une miche achetée")
	egal(Sac.pieces(), 14, "Le pain coûte 6 pièces")
	egal(Sac.compter("pain"), 1, "Le pain est dans le sac")
	egal(int(etal.pile_a(i)["n"]), 7, "Le stock baisse")
	r = Boutique.acheter("essai", i, 5)                        # 5 de plus, mais seulement 14 pièces : 2 miches.
	egal(r["n"], 2, "On n'achète que ce qu'on peut payer")
	egal(Sac.pieces(), 2, "Il reste 2 pièces")
	_remettre()


# Refus : pas assez de pièces (rien ne change, message clair).
func test_refus_pas_assez_de_pieces() -> void:
	_remettre()
	Sac.ajouter(Sac.PIECES, 3)
	var i := _case_de(Boutique.stock("essai"), "pain")
	var r := Boutique.acheter("essai", i, 1)
	egal(r["n"], 0, "Sans assez de pièces, rien n'est acheté")
	verifier("Pas assez de pièces" in str(r["message"]), "Le refus doit dire « Pas assez de pièces » (%s)" % r["message"])
	egal(Sac.pieces(), 3, "Les pièces ne bougent pas")
	egal(Sac.compter("pain"), 0, "Pas de pain dans le sac")
	egal(int(Boutique.stock("essai").pile_a(i)["n"]), 8, "Le stock ne bouge pas")
	_remettre()


# Refus : sac plein (rien ne change, message clair).
func test_refus_sac_plein() -> void:
	_remettre()
	Sac.ajouter(Sac.PIECES, 100)
	Sac.ajouter("gourde", Sac.TAILLE_BESACE)                   # 12 gourdes (une par case) : le sac est plein.
	verifier(Sac.contenu.est_plein(), "(le sac devrait être plein)")
	var i := _case_de(Boutique.stock("essai"), "pain")
	var r := Boutique.acheter("essai", i, 1)
	egal(r["n"], 0, "Sac plein : rien n'est acheté")
	verifier("plein" in str(r["message"]), "Le refus doit dire que le sac est plein (%s)" % r["message"])
	egal(Sac.pieces(), 100, "Sac plein : on ne paie pas")
	_remettre()


# Vendre : 40 % du prix, la case du sac se vide, l'objet va dans le stock ; un objet sans prix est refusé.
func test_vendre() -> void:
	_remettre()
	Sac.ajouter("hachette", 1)
	Sac.ajouter("gourde", 1)
	var i := _case_de(Sac.contenu, "hachette")
	var r := Boutique.vendre("brunn", i, 1)
	egal(r["n"], 1, "La hachette est vendue")
	egal(Sac.pieces(), 16, "Vendue 40 % de 40 = 16 pièces")
	egal(Sac.compter("hachette"), 0, "Elle n'est plus dans le sac")
	egal(Boutique.stock("brunn").compter("hachette"), 2, "Elle est dans le stock du forgeron (on peut la racheter)")
	r = Boutique.vendre("brunn", _case_de(Sac.contenu, "gourde"), 1)
	egal(r["n"], 0, "La gourde d'Aldren ne se vend pas")
	verifier("n'en veut pas" in str(r["message"]), "Le refus doit être clair (%s)" % r["message"])
	egal(Sac.compter("gourde"), 1, "La gourde reste dans le sac")
	_remettre()


# ------------------------------------------------------------------ LA FENÊTRE (dans le bac à sable)

# Parler à la marchande → « Acheter / vendre » → la fenêtre ; clic = acheter, Maj = une pile, refus en rouge ; prix sur les cases et au survol.
func test_fenetre_boutique() -> void:
	_remettre()
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, Vector2i(12, 10), Vector2i.UP, HEROS)   # Le héros juste sous la marchande, face à elle.
	await arbre().process_frame
	Sac.reinitialiser()                                        # (pas les 60 pièces de la 1re visite : on choisit)
	Sac.ajouter(Sac.PIECES, 20)
	var cible := monde.heros.cible_devant()
	verifier(cible is Pnj and cible.marchand == "essai", "La marchande n'est pas devant le héros")
	verifier(monde.heros.interagir(), "E ne fait rien devant la marchande")
	verifier(monde.dialogue.ouverte, "La marchande ne parle pas")
	egal(monde.dialogue.choix, ["Acheter / vendre", "Au revoir"], "La marchande propose « Acheter / vendre »")
	monde.dialogue._choisir(0)                                 # « Acheter / vendre ».
	await arbre().process_frame
	var f := arbre().get_first_node_in_group("fenetre_inventaire") as FenetreBoutique
	verifier(f != null, "« Acheter / vendre » n'ouvre pas la boutique")
	if f == null:
		_remettre()
		return
	verifier(arbre().paused, "Le jeu doit être en pause derrière la boutique")
	var i := _case_de(f.inv(H), "pain")
	egal(f.prix_haut[i].text, "6", "Le prix d'achat est écrit sur la case")
	f.curseur = [H, i]
	f._maj_bulle()
	verifier("6 pièces" in f.bulle_prix.text and f.ligne_prix.visible, "La bulle doit montrer le prix (%s)" % f.bulle_prix.text)
	f.cliquer(H, i)                                            # Clic : une miche.
	egal(Sac.compter("pain"), 1, "Un clic achète une miche")
	egal(Sac.pieces(), 14, "La miche est payée")
	egal(f.main, null, "En boutique, le clic n'attrape pas la pile")
	var j := _case_de(Sac.contenu, "pain")
	egal(f.prix_sac[j].text, "2", "Le prix de vente est écrit sur la case du sac")
	f.transfert_rapide(H, i)                                   # Maj+clic : une pile (au plus ce qu'on peut payer : 2).
	egal(Sac.compter("pain"), 3, "Maj : on achète autant que possible d'un coup")
	f.cliquer(H, _case_de(f.inv(H), "hachette"))               # 40 pièces : refusé.
	verifier("Pas assez" in f.dernier_refus, "Le refus doit s'afficher (%s)" % f.dernier_refus)
	egal(f.message.get_theme_color("font_color"), FenetreBoutique.COULEUR_REFUS, "Le refus est écrit en rouge")
	f.transfert_rapide(B, _case_de(Sac.contenu, "pain"))       # Maj sur le sac : toute la pile vendue (3 × 2).
	egal(Sac.compter("pain"), 0, "Maj sur le sac : toute la pile est vendue")
	egal(Sac.pieces(), 8, "3 miches vendues 2 pièces chacune")
	f.fermer()
	verifier(not arbre().paused, "Le jeu doit reprendre en fermant la boutique")
	_remettre()


# La bulle d'un objet, dans l'ordre : NOM (« 8/99 »), PRIX (pièce dessinée + nombre), EFFETS, DESCRIPTION.
# Le prix est ROUGE quand on n'a pas assez de pièces (sur la case et dans la bulle), doré sinon ; une pièce devant chaque prix.
func test_bulle_et_prix_rouge() -> void:
	_remettre()
	Sac.ajouter(Sac.PIECES, 20)                                # 20 pièces : le pain (6) oui, la hachette (40) non.
	var f := FenetreBoutique.ouvrir_boutique(lanceur, "essai") as FenetreBoutique
	await arbre().process_frame
	var i_pain := _case_de(f.inv(H), "pain")
	var i_hache := _case_de(f.inv(H), "hachette")
	# Les cases : une petite pièce dessinée devant chaque prix ; rouge si trop cher.
	var piece_case = f.prix_haut[i_pain].get_parent().get_child(0)
	verifier(piece_case is IconePiece and piece_case.visible, "Une petite pièce doit être dessinée devant le prix de la case")
	egal(f.prix_haut[i_pain].get_theme_color("font_color"), FenetreBoutique.COULEUR_ACHAT, "Prix payable : doré")
	egal(f.prix_haut[i_hache].get_theme_color("font_color"), FenetreBoutique.COULEUR_TROP_CHER, "Pas assez de pièces : le prix est ROUGE")
	# La bulle du pain : l'ordre, « 8/99 », le prix doré, les effets à part.
	f.curseur = [H, i_pain]
	f._maj_bulle()
	var col := f.bulle_nom.get_parent().get_parent()           # La colonne de la bulle.
	var ordre := [f.bulle_nom.get_parent(), f.ligne_prix, f.bulle_texte, f.bulle_effets, f.titre_compare, f.bulle_compare].map(func(n): return n.get_index())
	egal(ordre, [0, 1, 2, 3, 4, 5], "Ordre de la fiche : nom, prix, description, effets, comparaison (maquette B)")
	egal([col.get_child_count(), f.bulle_elements.get_index()], [7, 6], "La fiche a 6 lignes, puis le bloc des éléments")
	verifier(not f.bulle_elements.visible, "Le bloc des éléments reste caché pour un objet")   # (Il ne sert qu'à la plaque « Élément ».)
	egal(f.bulle_nom.text, "Miche de pain", "1. Le nom")
	egal(f.bulle_pile.text, "8/99", "À côté du nom : combien dans la case, sur le maximum")
	verifier(f.ligne_prix.visible and f.bulle_piece.visible, "2. Le prix, avec sa pièce dessinée")
	egal(f.bulle_prix.get_theme_color("font_color"), FenetreBoutique.COULEUR_ACHAT, "Prix payable : doré dans la bulle")
	egal(f.bulle_effets.text, "Rend 10 PV", "3. Les effets")
	verifier(not ("PV" in f.bulle_texte.text), "La description ne répète pas les effets (%s)" % f.bulle_texte.text)
	# La bulle de la hachette : prix rouge, pas d'effet, « 1/1 ».
	f.curseur = [H, i_hache]
	f._maj_bulle()
	egal(f.bulle_prix.get_theme_color("font_color"), FenetreBoutique.COULEUR_TROP_CHER, "Pas assez de pièces : le prix est ROUGE dans la bulle")
	egal(f.bulle_pile.text, "1/1", "Un outil : un seul par case")
	verifier(not f.bulle_effets.visible, "Pas d'effet : la ligne des effets est cachée")
	Sac.ajouter(Sac.PIECES, 30)                                # 50 pièces : la hachette devient payable.
	f._maj()
	egal(f.prix_haut[i_hache].get_theme_color("font_color"), FenetreBoutique.COULEUR_ACHAT, "Assez de pièces : le prix redevient doré")
	f.fermer()
	_remettre()


# Le SAC seul (pas de boutique) : la bulle montre « 12/99 » mais pas de prix.
func test_bulle_du_sac() -> void:
	_remettre()
	Sac.ajouter("pomme", 12)
	var f := FenetreInventaire.ouvrir(lanceur)
	await arbre().process_frame
	f.curseur = [B, 0]
	f._maj_bulle()
	egal(f.bulle_nom.text, "Pomme", "Le nom")
	egal(f.bulle_pile.text, "12/99", "Le sac montre « 12/99 »")
	verifier(not f.ligne_prix.visible, "Pas de prix dans le sac")
	f.fermer()
	_remettre()


# Un villageois qui n'est pas marchand ne propose pas « Acheter / vendre » ; la marchande avec une quête parle d'abord de la quête.
func test_dialogue_marchand_ou_pas() -> void:
	_remettre()
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, Vector2i(21, 10), Vector2i.UP, HEROS)   # Face à Maëlle (pas marchande).
	await arbre().process_frame
	monde.heros.interagir()
	verifier(monde.dialogue.ouverte, "Maëlle ne parle pas")
	egal(monde.dialogue.choix, [], "Maëlle ne doit pas proposer « Acheter / vendre »")
	monde.dialogue.fermer()
	_remettre()


# À Valcreux : Mère Odile (boulangerie), Brunn (forge) et Tessa (échoppe) sont marchands, avec leurs objets.
func test_marchands_de_valcreux() -> void:
	_remettre()
	var attendus := {"res://jeu/cartes/valcreux/interieurs/boulangerie.tscn": ["Mère Odile", "odile", ["pain", "gateau"]],
		"res://jeu/cartes/valcreux/interieurs/forge.tscn": ["Brunn le forgeron", "brunn", ["torche", "couteau", "hachette"]],
		"res://jeu/cartes/valcreux/interieurs/echoppe.tscn": ["Tessa", "tessa", ["pain", "pomme", "fromage", "potion_soin", "torche", "tunique"]]}
	for chemin in attendus:
		var z: Zone = load(chemin).instantiate()
		lanceur.add_child(z)
		var p := z.get_node_or_null(attendus[chemin][0]) as Pnj
		verifier(p != null, "%s : pas de « %s »" % [chemin.get_file(), attendus[chemin][0]])
		if p:
			egal(p.marchand, attendus[chemin][1], "%s doit tenir sa boutique" % attendus[chemin][0])
			egal(Boutique.nom_marchand(p.marchand), p.nom_affiche, "Le nom du marchand doit être le même que dans le jeu (amitié)")
		for id in attendus[chemin][2]:
			verifier(Boutique.stock(attendus[chemin][1]).compter(id) > 0, "%s doit vendre « %s »" % [attendus[chemin][0], id])
		z.free()
	_remettre()


# À l'échoppe de Valcreux : parler à Tessa derrière son comptoir ouvre sa boutique avec ses objets de village, et on peut acheter un objet.
func test_boutique_tessa_echoppe() -> void:
	_remettre()                                                # Remet sac, stocks et amitié à zéro.
	Sac.ajouter(Sac.PIECES, 10)                                # Donne 10 pièces pour pouvoir acheter un objet.
	var monde := Monde.new()                                   # Crée un monde de jeu complet.
	lanceur.add_child(monde)                                   # L'ajoute à la scène de test.
	monde.demarrer("res://jeu/cartes/valcreux/interieurs/echoppe.tscn", Vector2i.ZERO, Vector2i.UP, HEROS)   # Démarre dans l'échoppe de Tessa.
	await arbre().process_frame                                # Attend la mise en place de la scène.
	var devant_comptoir: Vector2i = (monde.zone as Interieur).ici(4, 4)   # Calcule la case juste devant le comptoir de Tessa.
	monde.heros.case = devant_comptoir                         # Place le héros devant le comptoir.
	monde.heros.position = Vector2(devant_comptoir) * Personnage.TAILLE_CASE   # Met à jour sa position à l'écran.
	var cible := monde.heros.cible_devant()                    # Regarde qui est derrière le comptoir.
	verifier(cible is Pnj and cible.marchand == "tessa", "Tessa doit être devant le héros derrière son comptoir")   # Vérifie la présence de Tessa.
	verifier(monde.heros.interagir(), "E doit lancer le dialogue avec Tessa")   # Appuie sur E pour lui parler.
	verifier(monde.dialogue.ouverte, "Le dialogue avec Tessa doit s'ouvrir")   # Vérifie l'ouverture du dialogue.
	egal(monde.dialogue.choix, ["Acheter / vendre", "Au revoir"], "Tessa doit proposer « Acheter / vendre »")   # Vérifie le choix boutique.
	monde.dialogue._choisir(0)                                 # Choisit « Acheter / vendre ».
	await arbre().process_frame                                # Attend l'ouverture de la fenêtre.
	var f := arbre().get_first_node_in_group("fenetre_inventaire") as FenetreBoutique   # Récupère la fenêtre boutique ouverte.
	verifier(f != null, "« Acheter / vendre » chez Tessa doit ouvrir la boutique")   # Vérifie qu'elle est bien ouverte.
	if f == null:                                              # Si elle ne s'est pas ouverte, on arrête ce test proprement.
		_remettre()                                            # Nettoie l'état global.
		return                                                 # Sort du test.
	for id in ["pain", "pomme", "fromage", "potion_soin", "torche", "tunique"]:   # Parcourt les objets attendus chez Tessa.
		verifier(_case_de(f.inv(H), id) >= 0, "La boutique de Tessa doit contenir « %s »" % id)   # Vérifie que chaque objet est en rayon.
	var i_pain := _case_de(f.inv(H), "pain")                   # Trouve la case du pain dans le stock de Tessa.
	f.cliquer(H, i_pain)                                       # Achète une miche de pain en cliquant dessus.
	egal(Sac.compter("pain"), 1, "Le pain acheté chez Tessa doit être dans le sac")   # Vérifie la réception de l'objet.
	egal(Sac.pieces(), 4, "Le pain coûte 6 pièces sur les 10")   # Vérifie le paiement.
	egal(int(f.inv(H).pile_a(i_pain)["n"]), 5, "Le stock de Tessa doit baisser de 6 à 5")   # Vérifie la baisse du stock.
	f.fermer()                                                 # Ferme la fenêtre boutique.
	_remettre()                                                # Nettoie l'état global après le test.


# Fermer le dialogue d'un marchand sans faire de choix (Échap / fermer()) ne doit pas ouvrir la boutique sur un autre dialogue.
func test_boutique_fermee_sans_choix_ne_souvre_pas_plus_tard() -> void:
	_remettre()                                                # Remet sac, stocks et amitié à zéro.
	var monde := Monde.new()                                   # Crée un monde de jeu complet.
	lanceur.add_child(monde)                                   # L'ajoute à la scène de test.
	monde.demarrer("res://jeu/cartes/valcreux/interieurs/echoppe.tscn", Vector2i.ZERO, Vector2i.UP, HEROS)   # Démarre dans l'échoppe de Tessa.
	await arbre().process_frame                                # Attend la mise en place de la scène.
	var devant_comptoir: Vector2i = (monde.zone as Interieur).ici(4, 4)   # Calcule la case devant le comptoir de Tessa.
	monde.heros.case = devant_comptoir                         # Place le héros devant Tessa.
	monde.heros.position = Vector2(devant_comptoir) * Personnage.TAILLE_CASE   # Met à jour sa position à l'écran.
	verifier(monde.heros.interagir(), "E doit lancer le dialogue avec Tessa")   # Parle à Tessa.
	verifier(monde.dialogue.ouverte, "Le dialogue avec Tessa doit s'ouvrir")   # Vérifie que la boîte est ouverte.
	monde.dialogue.fermer()                                    # Ferme le dialogue sans choisir (comme Échap).
	await arbre().process_frame                                # Laisse les signaux de fermeture se propager.
	monde.dialogue.ouvrir(["Autre dialogue"], "", ["Oui", "Non"])   # Ouvre un autre dialogue avec choix.
	monde.dialogue._choisir(0)                                 # Émet choisi(0) depuis cet autre dialogue.
	await arbre().process_frame                                # Attend un éventuel affichage de fenêtre.
	var f := arbre().get_first_node_in_group("fenetre_inventaire") as FenetreBoutique   # Cherche une fenêtre boutique ouverte.
	verifier(f == null, "La boutique de Tessa ne doit pas s'ouvrir après un autre dialogue")   # Vérifie qu'aucune boutique ne s'est ouverte.
	if f != null:                                              # Si le bug a ouvert la boutique :
		f.fermer()                                             #   la ferme pour ne pas laisser l'arbre en pause.
	_remettre()                                                # Nettoie l'état global après le test.


# Le son : seulement si le gestionnaire « Sons » existe ; sinon rien (et pas d'erreur).
func test_son_sans_erreur() -> void:
	var n := Node.new()
	lanceur.add_child(n)
	Boutique.jouer_son(n, "pieces")                            # (avec ou sans Sons : pas d'erreur)
	Boutique.jouer_son(null, "pieces")                         # (sans nœud : rien)
	n.free()
	verifier(true, "")


# Le prix sur une case de la boutique ne déborde pas au-dessus de la case.
func test_prix_reste_dans_la_case() -> void:
	_remettre()
	var f := FenetreBoutique.ouvrir_boutique(lanceur, "odile")
	await lanceur.get_tree().process_frame
	for l in f.prix_haut + f.prix_sac:
		var ligne := l.get_parent() as Control
		verifier(ligne.position.y >= 0.0, "Le prix reste dans la case (y = %.1f >= 0)" % ligne.position.y)
	f.fermer()
	_remettre()
