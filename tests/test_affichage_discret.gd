# test_affichage_discret.gd : écran de marche discret (vie, pièces, accès rapide), réglages d'affichage et cadre des tâches.
extends TestBase

var _affichage_avant := {}   # Les réglages d'affichage avant le test.
var _taille_avant := ""      # La taille du texte avant le test.
var _sac_avant := {}         # Le sac avant le test.
var _quetes_avant := {}      # Les quêtes avant le test.
var _pv_avant := 0           # Les PV du héros avant le test.


func _sauver_etat() -> void:
	_affichage_avant = Reglages.affichage.duplicate()
	_taille_avant = Reglages.taille_texte
	_sac_avant = Sac.vers_donnees()
	_quetes_avant = Quetes.vers_donnees()
	_pv_avant = EtatHeros.pv


func _remettre_etat() -> void:
	for quoi in _affichage_avant:
		Reglages.changer_affichage(quoi, _affichage_avant[quoi])
	Reglages.changer_taille_texte(_taille_avant)
	Sac.depuis_donnees(_sac_avant)
	Quetes.depuis_donnees(_quetes_avant)
	EtatHeros.pv = _pv_avant


func _images(n := 3) -> void:
	for i in n:
		await arbre().process_frame


# Vérifie les réglages d'affichage par défaut, le signal, et la page « Affichage à l'écran » du menu.
func test_reglages_et_page_menu() -> void:
	_sauver_etat()
	egal(Reglages.affichage["vie"], "auto", "Vie doit être en auto par défaut")
	egal(Reglages.affichage["pieces"], "auto", "Pièces doit être en auto par défaut")
	egal(Reglages.affichage["acces_rapide"], "auto", "Accès rapide doit être en auto par défaut")
	egal(Reglages.affichage["taches"], "toujours", "Tâches doit être en toujours par défaut")
	var signaux := [0]
	var sur_signal := func(): signaux[0] += 1
	Reglages.affichage_change.connect(sur_signal)
	Reglages.changer_affichage("vie", "toujours")
	egal(Reglages.affichage["vie"], "toujours", "changer_affichage doit modifier la valeur")
	egal(signaux[0], 1, "changer_affichage doit émettre affichage_change")
	Reglages.changer_affichage("vie", "auto")
	Reglages.affichage_change.disconnect(sur_signal)
	var menu := MenuDepart.new()
	lanceur.add_child(menu)
	await _images()
	menu.afficher_page("reglages")
	var a_bouton := menu.entrees.any(func(e): return e["id"] == "affichage")
	verifier(a_bouton, "La page réglages doit contenir « Affichage à l'écran »")
	menu.afficher_page("affichage")
	egal(menu.entrees.size(), 7, "La page affichage doit avoir 6 réglages (dont « Montrer le casque », 18/12) et Retour")
	egal(menu._texte_entree(menu.entrees[4]), "Arme en marchant :  ◄ Visible ►", "Le réglage de l'arme manque (16/12)")
	egal(menu._texte_entree(menu.entrees[0]), "Vie :  ◄ Auto ►", "Le texte de Vie doit être « Vie :  ◄ Auto ► »")
	menu.changer_reglage("affichage:vie", 1)
	egal(Reglages.affichage["vie"], "toujours", "Le menu doit basculer Vie vers toujours")
	egal(menu._texte_entree(menu.entrees[0]), "Vie :  ◄ Toujours ►", "Le texte doit afficher Toujours")
	Reglages.changer_taille_texte("tres_grand")
	await _images()
	var ecran := menu.get_viewport().get_visible_rect()
	verifier(ecran.encloses(menu.cadre.get_global_rect()), "La page affichage en très grand texte doit tenir dans l'écran")
	menu.revenir()
	egal(menu.page, "reglages", "Retour depuis affichage doit revenir aux réglages")
	menu.queue_free()
	_remettre_etat()


# Vérifie le fondu discret de la vie et des pièces dans Hud.
func test_hud_discret() -> void:
	_sauver_etat()
	Sac.reinitialiser()
	Reglages.changer_affichage("vie", "auto")
	Reglages.changer_affichage("pieces", "auto")
	EtatHeros.pv = EtatHeros.pv_max()
	var hud := Hud.new()
	lanceur.add_child(hud)
	await _images()
	egal(hud.vie.modulate.a, 0.0, "Vie pleine en auto : cachée au départ")
	egal(hud.ligne_pieces.modulate.a, 0.0, "Pièces en auto : cachées au départ")
	var pos_pieces := hud.ligne_pieces.position
	EtatHeros.pv = EtatHeros.pv_max() - 10                     # Blessé : la vie apparaît.
	hud._process(0.3)
	egal(hud.vie.modulate.a, 1.0, "Blessé : la vie apparaît en 0,25 s")
	EtatHeros.pv = EtatHeros.pv_max()                          # Redevenu plein : reste 3 s.
	hud._process(1.0)
	egal(hud.vie.modulate.a, 1.0, "Vie redevenue pleine : reste visible pendant 3 s")
	hud._process(2.5)                                          # Après 3 s : disparaît.
	hud._process(0.3)
	egal(hud.vie.modulate.a, 0.0, "Après 3 s : la vie pleine disparaît")
	Sac.ajouter(Sac.PIECES, 5)                                 # Gain de pièces : apparaît 3 s.
	hud._process(0.3)
	egal(hud.ligne_pieces.modulate.a, 1.0, "Pièces gagnées : la ligne apparaît")
	hud._process(3.5)
	hud._process(0.3)
	egal(hud.ligne_pieces.modulate.a, 0.0, "Après 3 s : les pièces disparaissent")
	egal(hud.ligne_pieces.position, pos_pieces, "Les places dans le HUD ne doivent jamais changer")
	Reglages.changer_affichage("vie", "toujours")
	hud._process(0.3)
	egal(hud.vie.modulate.a, 1.0, "En mode toujours : la vie reste visible")
	hud.queue_free()
	_remettre_etat()


# Vérifie le fondu discret de la barre rapide.
func test_barre_rapide_discrete() -> void:
	_sauver_etat()
	Sac.reinitialiser()
	Reglages.changer_affichage("acces_rapide", "auto")
	var barre := BarreRapideHud.new()
	lanceur.add_child(barre)
	await _images()
	egal(barre.modulate.a, 0.0, "Barre rapide en auto : cachée au départ")
	verifier(barre.visible, "Barre rapide en auto : visible reste vrai (seul modulate.a change)")
	Sac.ajouter("pomme", 1)
	BarreRapide.assigner(0, "pomme")
	barre._process(0.3)
	egal(barre.modulate.a, 1.0, "Changement de contenu : la barre apparaît")
	barre._process(3.5)
	barre._process(0.3)
	egal(barre.modulate.a, 0.0, "Après 3 s : la barre disparaît")
	var touche := InputEventAction.new()
	touche.action = "raccourci_1"
	touche.pressed = true
	barre._input(touche)
	barre._process(0.3)
	egal(barre.modulate.a, 1.0, "Touche 1 appuyée : la barre apparaît")
	barre.queue_free()
	_remettre_etat()


# Vérifie le cadre des tâches : quête suivie, largeur max 200 px, touche H, dialogue, bac à sable.
func test_cadre_taches() -> void:
	_sauver_etat()
	Quetes.reinitialiser()
	Reglages.changer_affichage("taches", "toujours")
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer("res://jeu/essai/bac_a_sable.tscn", Vector2i(2, 10), Vector2i.RIGHT, "res://assets/graphismes/lpc/personnages/hero1/standard")
	await _images(3)
	var ct := monde.cadre_taches
	verifier(ct != null, "Le monde doit installer CadreTaches")
	ct._process(0.1)
	verifier(not ct.visible, "Sans quête en cours : le cadre des tâches est caché")
	var ids := DonneesQuetes.QUETES.keys()
	Quetes.ajouter(ids[0])
	await _images(2)
	ct._process(0.3)
	verifier(ct.visible and ct.cadre.visible, "Avec une quête : le cadre déplié est visible")
	verifier(ct.objectif.text.begins_with("▸ "), "L'objectif déplié commence par « ▸ »")
	verifier(ct.cadre.size.x <= CadreTaches.LARGEUR_MAX + 0.5, "Le cadre ne doit pas dépasser 200 px de large")
	var aide := monde.get_node_or_null("AideEssai") as AideEssai
	verifier(aide != null and aide.visible, "Dans un bac à sable : AideEssai est visible")
	verifier(ct.conteneur.position.y >= aide.fond.get_global_rect().end.y, "En bac à sable : le cadre des tâches est sous l'aide")
	var touche_h := InputEventKey.new()
	touche_h.keycode = KEY_H
	touche_h.pressed = true
	aide._unhandled_input(touche_h)
	ct._unhandled_input(touche_h)
	await _images(2)
	verifier(aide.plie and ct.plie, "Touche H en bac à sable : replie l'aide et les tâches")
	verifier(not ct.cadre.visible and ct.ligne_pliee.visible, "Replié : sans cadre, en une seule ligne")
	egal(ct.losange.text, "◆", "Replié : commence par le losange ◆")
	monde.dialogue.ouvrir(["Test"], "Aldren")
	ct._process(0.1)
	verifier(not ct.visible, "Pendant un dialogue : le cadre des tâches est caché")
	monde.dialogue.fermer()
	ct._process(0.1)
	verifier(ct.visible, "Après le dialogue : le cadre des tâches revient")
	monde.queue_free()
	_remettre_etat()


# Le cadre des tâches colle à son texte (il descendait jusqu'en bas de l'écran, 16/12).
func test_cadre_taches_pas_trop_haut() -> void:
	var c := CadreTaches.new()
	lanceur.add_child(c)
	c._quete_suivie = "chapeau_lena"
	c.titre.text = "Le chapeau de Léna"
	c.objectif.text = "▸ Cherche le chapeau rouge de Léna : le vent l'a emporté vers les champs, au sud."
	c._maj_affichage()
	for i in 4:                                                  # Le temps que le retour à la ligne soit calculé.
		await arbre().process_frame
	verifier(c.cadre.size.y < 120.0, "Le cadre des tâches est bien trop haut (%d pixels)" % c.cadre.size.y)
	c.queue_free()


# Une grande carte de partie montre toutes ses lignes, même en « très grand » (la date était coupée, 16/12).
func test_carte_de_partie_date_entiere() -> void:
	var avant := Reglages.taille_texte
	Reglages.taille_texte = "tres_grand"                         # (sans l'enregistrer dans les réglages du joueur)
	var carte = load("res://jeu/interface/carte_partie.gd").new()
	carte.preparer(1, {"zone": {"nom": "Valcreux"}, "horloge": {"jour": 2, "heure": 15.5}, "duree_jeu": 60.0, "date_texte": "2026-12-08 00:33:00"}, "charger")
	lanceur.add_child(carte)
	carte.appliquer_style(true, 1.0)
	carte.size = carte.custom_minimum_size
	await arbre().process_frame
	await arbre().process_frame
	var bas: float = carte._label_date.get_global_rect().end.y
	verifier(bas <= carte.get_global_rect().end.y, "La date dépasse de la carte (%d > %d)" % [bas, carte.get_global_rect().end.y])
	carte.queue_free()
	Reglages.taille_texte = avant
