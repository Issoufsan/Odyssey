# test_element_plaque.gd : tests de la 4e plaque « Élément » dans l'onglet Héros (22/12).
extends TestBase

const CARTE := "res://jeu/essai/bac_a_sable_compagnons.tscn"       # Bac à sable avec Lysa, Sept et Jin.
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"   # Apparence du héros.
const P := FenetreInventaire.POINTS                              # Grille des plaques.
const E := FenetreInventaire.EQUIP                               # Grille des emplacements.

var _avant_sac := {}                                             # Sac sauvegardé avant le test.
var _avant_taille := ""                                          # Taille du texte sauvegardée avant le test.


# Ouvre l'onglet Héros avec l'équipe (sans Sept si sans_sept = true, pour avoir Jin).
func _ouvrir(sans_sept := false) -> FenetreInventaire:
	_avant_sac = Sac.vers_donnees()                              # Sauve le sac.
	_avant_taille = Reglages.taille_texte                        # Sauve la taille du texte.
	Sac.reinitialiser()                                          # Sac propre pour le test.
	var monde := Monde.new()                                     # Crée le monde.
	lanceur.add_child(monde)
	monde.demarrer(CARTE, Vector2i(3, 11), Vector2i.RIGHT, HEROS)
	await _images(4)
	if sans_sept:                                                # Retire Sept pour que Jin soit dans l'équipe.
		var sept := monde.zone.get_node_or_null("Sept")
		if sept:
			monde.zone.remove_child(sept)
			sept.queue_free()
	var f: FenetreInventaire = GrandMenu.ouvrir_onglet(monde, GrandMenu.HEROS)
	await _images(4)
	return f


# Ferme la fenêtre et restaure l'état initial.
func _finir(f: FenetreInventaire) -> void:
	f.elements_test = []                                         # Nettoie les données de test.
	Reglages.changer_taille_texte(_avant_taille)                 # Remet la taille du texte d'origine.
	f.fermer()
	arbre().paused = false
	Sac.depuis_donnees(_avant_sac)                               # Remet le sac d'origine.


# Attend quelques images.
func _images(n := 3) -> void:
	for i in n:
		await arbre().process_frame


# Vérifie elements_montres() pour le héros, les compagnons et des listes personnalisées.
func test_donnees_elements_montres() -> void:
	egal(DonneesCompagnons.elements_montres(""), [], "Le héros ne doit montrer aucun élément")
	egal(DonneesCompagnons.elements_montres("Inconnu"), [], "Un nom inconnu doit renvoyer []")
	egal(DonneesCompagnons.elements_montres("Lysa"), [Elements.FEU], "Lysa doit montrer Feu")
	egal(DonneesCompagnons.elements_montres("Sept"), [Elements.PLANTE], "Sept doit montrer Plante")
	egal(DonneesCompagnons.elements_montres("Jin"), [Elements.FEU], "Jin doit montrer Feu")


# Héros = 3 plaques ; Lysa, Sept, Jin = 4 plaques avec bonne icône, même largeur totale et portrait fixe.
func test_plaques_personnes_et_largeur() -> void:
	var f: FenetreInventaire = await _ouvrir()
	verifier(not f.plaque_element.visible, "Le héros ne doit avoir que 3 plaques")
	var largeur_3 := f.ligne_points.size.x                       # Largeur de la rangée à 3 plaques.
	var portrait_3 := f.place_heros.size                         # Taille du portrait avec 3 plaques.
	var fenetre_3 := f.cadre.size                                # Taille de la fenêtre avec 3 plaques.
	var p0_3: float = f.cases_points[0].size.x                   # Largeur de la plaque Force pour le héros.
	for nom in ["Lysa", "Sept"]:
		f.choisir_personne(nom)
		await _images(2)
		verifier(f.plaque_element.visible, "%s doit afficher la 4e plaque" % nom)
		var el: String = DonneesCompagnons.elements_montres(nom)[0]
		egal(f.plaque_element.zone_icones.get_child_count(), 1, "Un élément = 1 icône pour %s" % nom)
		var ic: TextureRect = f.plaque_element.zone_icones.get_child(0)
		egal(ic.texture.resource_path, Elements.ICONE[el], "Mauvaise icône pour %s" % nom)
		verifier(f.plaque_element.nom_element.visible, "Le nom de l'élément doit être visible pour %s" % nom)
		egal(f.plaque_element.nom_element.text, el, "Mauvais nom sur la plaque pour %s" % nom)
		egal(f.plaque_element.titre.text, "Élément", "Le sous-titre doit être Élément")
		egal(f.ligne_points.size.x, largeur_3, "Les 4 plaques doivent garder la largeur des 3 (%s)" % nom)
		egal(f.place_heros.size, portrait_3, "Le portrait ne doit pas bouger (%s)" % nom)
		egal(f.cadre.size, fenetre_3, "La fenêtre ne doit pas bouger (%s)" % nom)
	f.choisir_personne("")                                       # Retour au héros :
	await _images(2)
	verifier(not f.plaque_element.visible, "Retour au héros : 3 plaques")
	egal(f.cases_points[0].size.x, p0_3, "Les 3 plaques du héros doivent garder leur taille d'origine")
	_finir(f)


# Jin affiche lui aussi la 4e plaque Feu avec la bonne icône.
func test_plaque_jin() -> void:
	var f_jin: FenetreInventaire = await _ouvrir(true)           # Équipe sans Sept : Jin est présent.
	f_jin.choisir_personne("Jin")
	await _images(2)
	verifier(f_jin.plaque_element.visible, "Jin doit afficher la 4e plaque")
	var ic_jin: TextureRect = f_jin.plaque_element.zone_icones.get_child(0)
	egal(ic_jin.texture.resource_path, Elements.ICONE[Elements.FEU], "Mauvaise icône pour Jin")
	egal(f_jin.plaque_element.nom_element.text, Elements.FEU, "Mauvais nom sur la plaque pour Jin")
	_finir(f_jin)


# Deux et trois éléments (données de test) : icônes côte à côte de même taille, sans nom, sans déborder.
func test_plusieurs_elements_et_tailles() -> void:
	var f: FenetreInventaire = await _ouvrir(true)
	f.choisir_personne("Jin")
	for taille_texte in ["normal", "tres_grand"]:
		Reglages.changer_taille_texte(taille_texte)              # Teste en normal puis en très grand.
		for liste in [[Elements.FEU, Elements.EAU], [Elements.FEU, Elements.EAU, Elements.PLANTE]]:
			f.elements_test = liste
			f._maj()
			await _images(3)
			verifier(f.plaque_element.visible, "La 4e plaque doit être visible (%d éléments)" % liste.size())
			verifier(not f.plaque_element.nom_element.visible, "Plusieurs éléments : pas de nom sur la plaque")
			egal(f.plaque_element.zone_icones.get_child_count(), liste.size(), "Toutes les icônes doivent être affichées")
			var taille_ref := (f.plaque_element.zone_icones.get_child(0) as Control).size
			for k in liste.size():
				var ic: TextureRect = f.plaque_element.zone_icones.get_child(k)
				egal(ic.texture.resource_path, Elements.ICONE[liste[k]], "Icône %d incorrecte" % k)
				egal(ic.size, taille_ref, "Toutes les icônes doivent avoir la même taille")
			var rect_plaque := f.plaque_element.get_global_rect()
			var rect_zone := f.plaque_element.zone_icones.get_global_rect()
			verifier(rect_zone.position.x >= rect_plaque.position.x and rect_zone.end.x <= rect_plaque.end.x + 0.5,
				"Les icônes ne doivent pas déborder (%s, %d)" % [taille_texte, liste.size()])
			verifier(f.ligne_points.get_global_rect().end.x <= f.cadre.get_global_rect().end.x + 0.5,
				"La rangée des plaques ne doit pas sortir de la fenêtre (%s)" % taille_texte)
	_finir(f)


# Clavier, souris, fiche de droite et retour sur la 3e plaque si on passe à une personne sans élément.
func test_curseur_fiche_et_retour_sans_element() -> void:
	var f: FenetreInventaire = await _ouvrir()
	f.choisir_personne("Lysa")
	await _images(2)
	var centre_visible := f.plaque_element.get_global_rect().get_center()
	egal(f.case_sous(centre_visible), [P, 3], "La souris doit repérer la 4e plaque visible")
	f.curseur = [E, 7]                                           # Bas droite des emplacements.
	f.deplacer_curseur(Vector2i.DOWN)
	egal(f.curseur, [P, 3], "Bas depuis l'emplacement bas-droite doit aller sur la 4e plaque")
	f.deplacer_curseur(Vector2i.LEFT)
	egal(f.curseur, [P, 2], "Gauche depuis la 4e plaque doit aller sur la 3e")
	f.deplacer_curseur(Vector2i.RIGHT)
	egal(f.curseur, [P, 3], "Droite depuis la 3e plaque doit aller sur la 4e")
	verifier(f.bulle_elements.visible, "La fiche de droite doit montrer le détail des éléments")
	var texte_fiche := ""
	for enfant in f.bulle_elements.get_children():
		if enfant is Label:
			texte_fiche += enfant.text + "\n"
		elif enfant is HBoxContainer:
			for sous in enfant.get_children():
				if sous is Label:
					texte_fiche += sous.text + "\n"
	verifier("Feu" in texte_fiche, "La fiche doit montrer le nom de l'élément")
	verifier("Fort contre : Plante" in texte_fiche, "La fiche doit montrer les forces d'après elements.gd")
	verifier("Craint : Eau, Terre" in texte_fiche, "La fiche doit montrer les faiblesses d'après elements.gd")
	f.choisir_personne("")                                       # Passe au héros (sans élément) avec curseur sur la 4e plaque.
	await _images(2)
	egal(f.curseur, [P, 2], "Passer à une personne sans élément doit ramener le curseur sur la 3e plaque")
	verifier(not f.bulle_elements.visible and f.bulle_nom.text == "Esprit", "La fiche doit alors expliquer Esprit")
	verifier(f.case_sous(centre_visible) != [P, 3], "Quand la 4e plaque est cachée, la souris ne doit plus la repérer")
	_finir(f)
