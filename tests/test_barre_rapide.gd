# test_barre_rapide.gd : la barre rapide (4 raccourcis, touches 1 à 4, décisions du 08/12).
extends TestBase

var _avant := {}   # Le sac d'avant le test (remis à la fin).


func _preparer() -> void:
	_avant = Sac.vers_donnees()
	Sac.reinitialiser()


func _remettre() -> void:
	Sac.depuis_donnees(_avant)


# Attend quelques images.
func _images(n := 3) -> void:
	for i in n:
		await arbre().process_frame


# Un raccourci : l'objet reste dans le sac ; un objet n'a qu'une case ; la touche l'utilise ; plus rien = message.
func test_raccourcis_et_utilisation() -> void:
	_preparer()
	Sac.ajouter("pomme", 2)
	BarreRapide.assigner(0, "pomme")
	BarreRapide.assigner(2, "pomme")                              # (déplacé : plus en case 1)
	egal(BarreRapide.id_a(0), "", "Un objet garde deux raccourcis")
	egal(BarreRapide.id_a(2), "pomme", "Le raccourci n'est pas en case 3")
	egal(Sac.compter("pomme"), 2, "Mettre un raccourci a sorti la pomme du sac")
	EtatHeros.pv = 1
	BarreRapide.utiliser(2)                                       # Touche 3 : on mange.
	verifier(EtatHeros.pv > 1, "La touche de la barre ne fait pas manger la pomme")
	egal(Sac.compter("pomme"), 1, "La pomme mangée est encore dans le sac")
	EtatHeros.pv = 1
	BarreRapide.utiliser(2)
	verifier("Plus de" in BarreRapide.utiliser(2), "Sans pomme, pas de message « Plus de… »")
	verifier("vide" in BarreRapide.utiliser(1), "Une case vide ne dit pas comment la remplir")
	BarreRapide.assigner(1, Sac.PIECES)
	egal(BarreRapide.id_a(1), "", "Les pièces ont un raccourci")
	EtatHeros.pv = EtatHeros.pv_max()
	_remettre()


# La barre est gardée à la sauvegarde ; une vieille partie (sans barre) donne une barre vide.
func test_sauvegarde() -> void:
	_preparer()
	BarreRapide.assigner(3, "potion_soin")
	var d := Sac.vers_donnees()
	Sac.reinitialiser()
	egal(BarreRapide.id_a(3), "", "reinitialiser() ne vide pas la barre")
	Sac.depuis_donnees(d)
	egal(BarreRapide.id_a(3), "potion_soin", "La barre est perdue à la sauvegarde")
	d.erase("barre")
	Sac.depuis_donnees(d)
	egal(BarreRapide.cases.taille(), BarreRapide.TAILLE, "Une vieille partie casse la barre")
	_remettre()


# Dans le sac (grand menu) : la touche 2 sur un objet lui donne la case 2 ; le glisser sur la barre aussi (il reste dans
# le sac) ; clic sur un raccourci le retire. Les touches 1 à 4 sont bien les chiffres du clavier.
func test_remplir_depuis_le_sac() -> void:
	_preparer()
	Sac.ajouter("pain", 3)
	Sac.ajouter("pomme", 1)
	var monde := Node.new()
	lanceur.add_child(monde)
	var f: FenetreInventaire = GrandMenu.ouvrir_onglet(monde, GrandMenu.SAC)
	await _images()
	egal(f.cases_barre.size(), 4, "Le sac ne montre pas les 4 cases de la barre")
	f.curseur = [FenetreInventaire.BAS, 0]                        # Sur le pain, touche 2 :
	var touche := InputEventAction.new()
	touche.action = "raccourci_2"
	touche.pressed = true
	f._input(touche)
	egal(BarreRapide.id_a(1), "pain", "La touche 2 sur le pain ne le met pas en case 2")
	f.appuyer(FenetreInventaire.BAS, 1)                           # On prend la pomme... et on la lâche sur la case 4.
	f.relacher(FenetreInventaire.BARRE, 3)
	egal(BarreRapide.id_a(3), "pomme", "Glisser la pomme sur la barre ne fait pas de raccourci")
	egal(Sac.compter("pomme"), 1, "La pomme glissée sur la barre a quitté le sac")
	verifier(f.main == null, "La pomme reste dans la main après le glisser")
	f.cliquer(FenetreInventaire.BARRE, 3)                         # Clic sur le raccourci (main vide) : retiré.
	egal(BarreRapide.id_a(3), "", "Un clic sur un raccourci ne le retire pas")
	f.fermer()
	arbre().paused = false
	for k in 4:                                                   # Les touches : 1, 2, 3, 4 (rangée des chiffres).
		var t := InputEventKey.new()
		t.physical_keycode = KEY_1 + k
		verifier(InputMap.action_has_event(BarreRapide.ACTIONS[k], t), "La touche %d n'est pas celle de la barre" % (k + 1))
	_remettre()


# Rapport de Yanis (point 13) : la barre rapide doit être cachée pendant un dialogue, et revenir après.
func test_cachee_pendant_dialogue_et_revient_apres() -> void:
	var monde := Monde.new()                                      # Crée un monde complet avec barre rapide et dialogue.
	lanceur.add_child(monde)
	monde.demarrer("res://jeu/essai/bac_a_sable.tscn", Vector2i(2, 10), Vector2i.RIGHT, "res://assets/graphismes/lpc/personnages/hero1/standard")
	await _images(2)
	var barre := monde.find_child("BarreRapide", true, false) as BarreRapideHud   # Récupère la barre rapide du HUD.
	verifier(barre != null, "La barre rapide doit exister dans le monde")
	if barre == null:
		return
	barre._process(0.0)                                           # Met à jour la visibilité hors dialogue.
	verifier(barre.visible, "La barre rapide doit être visible hors dialogue")
	monde.dialogue.ouvrir(["Bonjour !"], "Aldren")                # Ouvre un dialogue.
	barre._process(0.0)                                           # Met à jour la visibilité pendant le dialogue.
	verifier(not barre.visible, "La barre rapide doit être cachée pendant un dialogue")
	monde.dialogue.fermer()                                       # Ferme le dialogue.
	barre._process(0.0)                                           # Met à jour la visibilité après le dialogue.
	verifier(barre.visible, "La barre rapide doit revenir après le dialogue")
