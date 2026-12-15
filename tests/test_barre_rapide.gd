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


# Billet #40 : tout en bas de la carte, la barre rapide monte en haut pour ne pas cacher le héros, avec deux seuils.
func test_barre_monte_quand_heros_en_bas() -> void:
	var monde := Monde.new()                                      # Crée un monde complet avec héros et barre rapide.
	lanceur.add_child(monde)                                      # Ajoute le monde à la scène de test.
	monde.demarrer("res://jeu/essai/bac_a_sable.tscn", Vector2i(2, 10), Vector2i.RIGHT, "res://assets/graphismes/lpc/personnages/hero1/standard")   # Démarre sur le bac à sable.
	await _images(3)                                              # Laisse le monde et la caméra se placer.
	monde.nom_du_lieu.modulate.a = 0.0                            # Coupe le fondu du nom de lieu pour un test stable.
	var barre := monde.find_child("BarreRapide", true, false) as BarreRapideHud   # Récupère la barre rapide du HUD.
	verifier(barre != null, "La barre rapide doit exister dans le monde")          # Vérifie sa présence.
	if barre == null:                                             # Sécurité si la barre est absente.
		return                                                    # Interrompt le test proprement.
	var ecran := barre.get_viewport_rect().size                   # Taille de l'écran en pixels du jeu.
	var taille := barre.get_combined_minimum_size() * BarreRapideHud.ECHELLE   # Taille réelle de la barre.
	var y_bas := ecran.y - taille.y - BarreRapideHud.MARGE_BAS    # Ordonnée attendue en bas de l'écran.
	barre._process(0.0)                                           # Met à jour la position avec le héros au milieu.
	verifier(absf(barre.position.y - y_bas) < 1.0, "Héros au milieu : la barre doit rester en bas")   # Vérifie la position basse.
	var limite_bas := float(monde.heros.camera.limit_bottom)      # Bord bas de la carte où la caméra s'arrête.
	monde.heros.position.y = limite_bas - 10.0                    # Place le héros tout en bas de l'écran.
	await _images(3)                                              # Laisse la caméra et la barre se mettre à jour.
	var pieds_ecran := monde.heros.get_global_transform_with_canvas().origin   # Position des pieds à l'écran.
	var rect_barre := Rect2(barre.position, taille)               # Rectangle occupé par la barre à l'écran.
	var rect_heros := Rect2(pieds_ecran.x - 16.0, pieds_ecran.y - 48.0, 32.0, 48.0)   # Zone du héros à l'écran.
	verifier(barre.position.y < ecran.y * 0.5, "Héros en bas : la barre doit passer en haut")   # Vérifie la position haute.
	verifier(not rect_barre.intersects(rect_heros), "La barre en haut ne doit pas toucher le héros")   # Aucun chevauchement.
	var y_entre := y_bas - BarreRapideHud.MARGE_PROCHE - BarreRapideHud.HYSTERESIS * 0.5   # Position entre les deux seuils.
	monde.heros.position.y = limite_bas - (ecran.y - y_entre)     # Remonte le héros entre les deux seuils.
	await _images(3)                                              # Laisse la caméra et la barre se mettre à jour.
	verifier(barre.position.y < ecran.y * 0.5, "Entre les deux seuils : la barre doit rester en haut")   # Pas de clignotement.
	var y_remonte := y_bas - BarreRapideHud.MARGE_PROCHE - BarreRapideHud.HYSTERESIS - 12.0   # Position au-dessus du seuil haut.
	monde.heros.position.y = limite_bas - (ecran.y - y_remonte)   # Remonte le héros au-dessus du seuil de redescente.
	await _images(3)                                              # Laisse la caméra et la barre se mettre à jour.
	verifier(absf(barre.position.y - y_bas) < 1.0, "Héros remonté : la barre doit revenir en bas")   # Retour en bas.
