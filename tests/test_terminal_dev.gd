# test_terminal_dev.gd : tests du TERMINAL DE DÉVELOPPEUR (jeu/interface/terminal_dev.gd) et de la touche ² (jeu/jeu.gd).
# Vérifie l'ouverture/fermeture (² et Échap), la mise en pause, les 8 lignes max, l'historique (Flèche haut)
# et chaque commande : aide, meteo, heure, aller, soin, pieces, objet, drapeau, affinite, endurance, xp, essai, sprint, force, invincible, god, efface.

extends TestBase

const JEU := preload("res://jeu/jeu.tscn")                     # La scène principale du jeu.
const TDev := preload("res://jeu/interface/terminal_dev.gd")    # Le script du terminal de développeur.
const FICHIER_APPARENCE_TEST := "user://test_terminal_aucun_look.tres"   # Évite de toucher au vrai look.

var _etat_sauve := {}                                           # État global sauvegardé avant chaque test.


# Sauvegarde l'état global du jeu avant un test qui le modifie.
func _sauver_etat() -> void:
	_etat_sauve = {
		"heure": Horloge.heure,
		"jour": Horloge.jour,
		"horloge_pause": Horloge.en_pause,
		"meteo": Meteo.forcee,
		"pause": arbre().paused,
		"pieces": EtatHeros.pieces,
		"pv": EtatHeros.pv,
		"coeurs_max": EtatHeros.coeurs_max,
		"pm": Progression.pm,
		"sac": Sac.vers_donnees(),
		"amitie": Amitie.vers_donnees(),
		"emplacement": Sauvegarde.emplacement_actif,
		"niveau": Progression.niveau,
		"xp": Progression.xp,
		"stats": Progression.stats.duplicate(),
		"points": Progression.points,
		"point_retour": Progression.point_de_retour.duplicate(),
		"monstres_vaincus": Progression.monstres_vaincus.duplicate(),
		"sprint_infini": TDev.sprint_infini,
		"force_infinie": TDev.force_infinie,
		"invincible": TDev.invincible,
	}
	Horloge.en_pause = true                                     # L'horloge ne dérive pas pendant le test.


# Restaure exactement l'état global après le test.
func _restaurer_etat() -> void:
	if _etat_sauve.is_empty():                                  # Rien à restaurer si _sauver_etat n'a pas été appelé.
		return
	Horloge.heure = _etat_sauve["heure"]
	Horloge.jour = _etat_sauve["jour"]
	Horloge.en_pause = _etat_sauve["horloge_pause"]
	Meteo.forcee = _etat_sauve["meteo"]
	arbre().paused = _etat_sauve["pause"]
	EtatHeros.coeurs_max = _etat_sauve["coeurs_max"]
	EtatHeros.pv = _etat_sauve["pv"]
	Progression.niveau = _etat_sauve["niveau"]
	Progression.xp = _etat_sauve["xp"]
	Progression.stats = (_etat_sauve["stats"] as Dictionary).duplicate()
	Progression.points = _etat_sauve["points"]
	Progression.pm = _etat_sauve["pm"]
	Progression.point_de_retour = (_etat_sauve["point_retour"] as Array).duplicate()
	Progression.monstres_vaincus = (_etat_sauve["monstres_vaincus"] as Dictionary).duplicate()
	TDev.sprint_infini = _etat_sauve["sprint_infini"]
	TDev.force_infinie = _etat_sauve["force_infinie"]
	TDev.invincible = _etat_sauve["invincible"]
	Sac.depuis_donnees(_etat_sauve["sac"])
	EtatHeros.pieces = _etat_sauve["pieces"]
	Amitie.depuis_donnees(_etat_sauve["amitie"])
	Sauvegarde.emplacement_actif = _etat_sauve["emplacement"]
	_etat_sauve = {}


# Crée un terminal posé sur le lanceur (et attend une image si demandé).
func _creer_terminal() -> TDev:
	var t := TDev.ouvrir(lanceur) as TDev                       # Ouvre le terminal sur le nœud de test.
	return t


# Crée un événement clavier simulé (physique et logique).
func _touche(physique: int, code: int = 0) -> InputEventKey:
	var ev := InputEventKey.new()                               # Nouvel événement clavier.
	ev.physical_keycode = physique as Key                       # Code physique (ex : KEY_QUOTELEFT pour ²).
	ev.keycode = (code if code != 0 else physique) as Key       # Code logique de la touche.
	ev.pressed = true                                           # Appui simple (pas de répétition).
	ev.echo = false
	return ev


# Crée une instance de jeu.tscn pour tester la touche ² et la commande « aller ».
func _creer_jeu(avec_menu := false) -> Node:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(FICHIER_APPARENCE_TEST))
	var j: Node = JEU.instantiate()                             # Instancie la scène principale.
	j.menu_au_demarrage = avec_menu                             # Avec ou sans menu de départ.
	j.fichier_apparence = FICHIER_APPARENCE_TEST                # Look isolé pour les tests.
	j.quitter_le_jeu = func(): pass                             # Empêche Quitter de fermer les tests.
	lanceur.add_child(j)                                        # Ajoute le jeu à l'arbre.
	return j


# ------------------------------------------------------------------ TESTS D'INTERFACE ET TOUCHES

# La touche ² (KEY_QUOTELEFT) ouvre et ferme le terminal, met le jeu en pause, et Échap le ferme aussi.
func test_ouverture_fermeture_et_pause() -> void:
	_sauver_etat()
	arbre().paused = false                                      # Démarre sans pause.
	var j := _creer_jeu(false)                                  # Jeu lancé à Valcreux.
	j._unhandled_input(_touche(KEY_QUOTELEFT))                  # 1er appui sur ² : ouvre le terminal.
	var t := TDev.ouvert(arbre()) as TDev                       # Le terminal doit exister.
	verifier(t != null, "La touche ² doit ouvrir le terminal en debug")
	verifier(arbre().paused, "L'ouverture du terminal doit mettre le jeu en pause")
	if t != null:
		verifier(t.cadre.anchor_top == 1.0 and t.cadre.anchor_bottom == 1.0, "Le terminal doit être ancré en bas de l'écran")
		t._input(_touche(KEY_ESCAPE))                           # Échap ferme le terminal.
		await arbre().process_frame                             # Laisse queue_free s'appliquer.
		verifier(not arbre().paused, "Échap doit retirer la pause à la fermeture")
		verifier(TDev.ouvert(arbre()) == null, "Échap doit fermer le terminal")
	j._unhandled_input(_touche(KEY_QUOTELEFT))                  # Réouvre avec ².
	t = TDev.ouvert(arbre()) as TDev
	verifier(t != null, "² doit rouvrir le terminal")
	verifier(arbre().paused, "Le jeu doit être de nouveau en pause")
	t._input(_touche(KEY_QUOTELEFT))                            # ² directement dans _input du terminal (quand LineEdit a le focus).
	await arbre().process_frame
	verifier(not arbre().paused, "Un second appui sur ² doit retirer la pause")
	verifier(TDev.ouvert(arbre()) == null, "Un second appui sur ² doit fermer le terminal")
	j._unhandled_input(_touche(KEY_QUOTELEFT))                  # Vérifie aussi la bascule via jeu._unhandled_input.
	j._unhandled_input(_touche(KEY_QUOTELEFT))
	await arbre().process_frame
	verifier(TDev.ouvert(arbre()) == null, "La bascule via jeu.gd doit aussi refermer le terminal")
	j.free()
	_restaurer_etat()


# Le terminal garde au plus 8 lignes de réponse et Flèche haut rappelle les commandes précédentes.
func test_historique_et_huit_lignes() -> void:
	_sauver_etat()
	var t := _creer_terminal()                                  # Ouvre un terminal.
	for i: int in 12:                                           # Exécute 12 commandes simples.
		t.executer("pieces %d" % i)
	egal(t.lignes.size(), 8, "Le terminal ne doit garder que les 8 dernières lignes")
	verifier(t.lignes[0].contains("4") and t.lignes[7].contains("11"), "Les 8 dernières lignes doivent être les plus récentes (4 à 11)")
	t._input(_touche(KEY_UP))                                   # Flèche haut : dernière commande.
	egal(t.saisie.text, "pieces 11", "Flèche haut doit rappeler la dernière commande")
	t._input(_touche(KEY_UP))                                   # Flèche haut : avant-dernière commande.
	egal(t.saisie.text, "pieces 10", "Deuxième Flèche haut doit remonter d'un cran")
	t._input(_touche(KEY_DOWN))                                 # Flèche bas : redescend.
	egal(t.saisie.text, "pieces 11", "Flèche bas doit redescendre dans l'historique")
	t.fermer()
	await arbre().process_frame
	_restaurer_etat()


# ------------------------------------------------------------------ UN TEST PAR COMMANDE

# Commande « aide » : affiche la liste des commandes, en moins de 8 lignes, et refuse un argument en trop.
func test_cmd_aide() -> void:
	_sauver_etat()
	var t := _creer_terminal()
	var rep := t.executer("aide")                               # Exécute aide.
	for mot: String in ["meteo", "heure", "aller", "soin", "pieces", "objet", "drapeau", "affinite", "endurance", "xp", "essai", "sprint", "vitesse", "force", "invincible", "god", "efface"]:
		verifier(rep.contains(mot), "aide doit mentionner la commande « %s »" % mot)
	verifier(t.lignes.size() <= 8, "La sortie d'aide doit tenir dans les 8 lignes (%d)" % t.lignes.size())
	var err := t.executer("aide trop")                          # Argument en trop : message clair.
	verifier(err.contains("ne prend pas d'argument"), "aide avec argument doit prévenir clairement")
	t.fermer()
	await arbre().process_frame
	_restaurer_etat()


# Commande « meteo » : force chaque temps, remet au hasard, et rejette un temps inconnu.
func test_cmd_meteo() -> void:
	_sauver_etat()
	var t := _creer_terminal()
	for temps: String in ["clair", "nuageux", "pluie", "brouillard", "orage"]:
		var rep := t.executer("meteo " + temps)                 # Force chaque météo valide.
		egal(Meteo.forcee, temps, "meteo %s doit forcer Meteo.forcee" % temps)
		verifier(rep.contains(temps), "La réponse doit confirmer « %s »" % temps)
	var rep_hasard := t.executer("meteo hasard")                # Retour au hasard.
	egal(Meteo.forcee, "", "meteo hasard doit vider Meteo.forcee")
	verifier(rep_hasard.contains("hasard"), "meteo hasard doit confirmer le retour au hasard")
	var err := t.executer("meteo neige")                        # Météo invalide.
	verifier(err.contains("inconnue"), "Une météo inconnue doit renvoyer un message clair")
	t.fermer()
	await arbre().process_frame
	_restaurer_etat()


# Commande « heure » : règle l'horloge entre 0 et 23 et rejette les valeurs invalides.
func test_cmd_heure() -> void:
	_sauver_etat()
	var t := _creer_terminal()
	var rep := t.executer("heure 14")                           # Heure valide en journée.
	egal(int(Horloge.heure), 14, "heure 14 doit régler Horloge.heure à 14")
	verifier(rep.contains("14:00"), "La réponse doit afficher 14:00")
	t.executer("heure 0")                                       # Borne basse : minuit.
	egal(int(Horloge.heure), 0, "heure 0 doit régler Horloge.heure à 0")
	t.executer("heure 23")                                      # Borne haute : 23 h.
	egal(int(Horloge.heure), 23, "heure 23 doit régler Horloge.heure à 23")
	var err_haut := t.executer("heure 24")                      # Hors bornes.
	egal(int(Horloge.heure), 23, "Une heure invalide ne doit pas changer l'horloge")
	verifier(err_haut.contains("0 et 23"), "heure 24 doit expliquer les bornes 0 et 23")
	var err_texte := t.executer("heure midi")                   # Non numérique.
	verifier(err_texte.contains("invalide"), "heure midi doit renvoyer un message clair")
	t.fermer()
	await arbre().process_frame
	_restaurer_etat()


# Commande « aller » : téléporte vers village, valcreux, ou un bac à sable nommé, et refuse une destination inconnue.
func test_cmd_aller() -> void:
	_sauver_etat()
	var j := _creer_jeu(true)                                   # Démarre avec le menu (monde == null).
	var t := TDev.ouvrir(j) as TDev                             # Ouvre le terminal depuis le menu.
	var rep_village := t.executer("aller village")              # Va au village d'essai.
	verifier(rep_village.contains("village"), "aller village doit confirmer le voyage")
	verifier(j.monde != null and j.monde.zone is VillageEssai, "aller village doit charger VillageEssai")
	var rep_bac := t.executer("aller bac combat")                # Demande un voyage vers le bac combat.
	verifier(rep_bac.contains("combat"), "aller bac combat doit confirmer le voyage")
	t.fermer()                                                  # Ferme le terminal (retire la pause pour laisser le fondu agir).
	for _i: int in 45:                                          # Laisse le fondu de voyage se terminer.
		await arbre().process_frame
		if j.monde != null and j.monde.zone != null and j.monde.zone.scene_file_path == "res://jeu/essai/bac_a_sable_combat.tscn":
			break
	egal(j.monde.zone.scene_file_path, "res://jeu/essai/bac_a_sable_combat.tscn", "aller bac combat doit mener au bac à sable combat")
	t = TDev.ouvrir(j) as TDev                                  # Réouvre pour tester valcreux et les erreurs.
	var rep_valcreux := t.executer("aller valcreux")
	verifier(rep_valcreux.contains("Valcreux"), "aller valcreux doit confirmer le voyage")
	for nom_bac: String in TDev.BACS:                           # Chaque bac du dictionnaire doit pointer vers une vraie scène.
		verifier(ResourceLoader.exists(TDev.BACS[nom_bac][0]), "La scène du bac « %s » doit exister" % nom_bac)
	var err_bac := t.executer("aller bac inconnu")              # Bac inconnu.
	verifier(err_bac.contains("inconnu"), "Un bac inconnu doit afficher un message clair")
	var err_dest := t.executer("aller lune")                    # Destination inconnue.
	verifier(err_dest.contains("inconnue"), "Une destination inconnue doit afficher un message clair")
	t.fermer()
	await arbre().process_frame
	j.free()
	_restaurer_etat()


# Commande « soin » : restaure PV et PM au maximum.
func test_cmd_soin() -> void:
	_sauver_etat()
	EtatHeros.pv = 5                                            # Baisse PV et PM.
	Progression.pm = 1
	var t := _creer_terminal()
	var rep := t.executer("soin")                               # Lance soin.
	egal(EtatHeros.pv, EtatHeros.pv_max(), "soin doit remettre les PV au maximum")
	egal(Progression.pm, Progression.pm_max(), "soin doit remettre les PM au maximum")
	verifier(rep.contains("Soin complet"), "soin doit confirmer la restauration")
	t.saisie.text = "soin"                                      # Vérifie aussi la soumission via LineEdit.
	t.saisie.text_submitted.emit("soin")
	egal(t.saisie.text, "", "La soumission doit vider le champ de saisie")
	t.fermer()
	await arbre().process_frame
	_restaurer_etat()


# Commande « pieces » : règle le nombre de pièces et refuse les valeurs négatives ou invalides.
func test_cmd_pieces() -> void:
	_sauver_etat()
	var t := _creer_terminal()
	var rep := t.executer("pieces 250")                         # Règle à 250 pièces.
	egal(EtatHeros.pieces, 250, "pieces 250 doit régler EtatHeros.pieces à 250")
	verifier(rep.contains("250"), "La réponse doit confirmer 250 pièces")
	var err_neg := t.executer("pieces -10")                     # Négatif refusé.
	egal(EtatHeros.pieces, 250, "Un montant négatif ne doit pas modifier les pièces")
	verifier(err_neg.contains("négatif"), "pieces -10 doit refuser clairement")
	var err_mot := t.executer("pieces beaucoup")                # Texte non entier refusé.
	verifier(err_mot.contains("invalide"), "pieces beaucoup doit refuser clairement")
	t.fermer()
	await arbre().process_frame
	_restaurer_etat()


# Commande « objet » : ajoute 1 ou n objets au sac, et rejette id inconnu ou quantité invalide.
func test_cmd_objet() -> void:
	_sauver_etat()
	Sac.reinitialiser()                                         # Sac vide pour compter précisément.
	var t := _creer_terminal()
	var rep_un := t.executer("objet pomme")                     # Sans [n] : ajoute 1 pomme.
	egal(Sac.compter("pomme"), 1, "objet pomme doit ajouter 1 pomme")
	verifier(rep_un.contains("Pomme"), "La réponse doit nommer l'objet ajouté")
	var rep_plus := t.executer("objet potion_soin 3")           # Avec [n] : ajoute 3 potions.
	egal(Sac.compter("potion_soin"), 3, "objet potion_soin 3 doit ajouter 3 potions")
	verifier(rep_plus.contains("3"), "La réponse doit indiquer la quantité ajoutée")
	var err_id := t.executer("objet objet_inexistant")          # Id inconnu.
	verifier(err_id.contains("inconnu"), "Un id inconnu doit renvoyer un message clair")
	var err_qte := t.executer("objet pomme 0")                  # Quantité nulle refusée.
	egal(Sac.compter("pomme"), 1, "Une quantité invalide ne doit rien ajouter")
	verifier(err_qte.contains("invalide"), "objet pomme 0 doit renvoyer un message clair")
	var plein := t.executer("objet trefle 20")                  # Dépasse la capacité du sac (max 1 par case, 12 cases).
	verifier(plein.contains("sac plein"), "Un sac plein doit prévenir clairement")
	t.fermer()
	await arbre().process_frame
	_restaurer_etat()


# Commande « drapeau » : lève (par défaut ou oui) ou baisse (non) un drapeau d'histoire.
func test_cmd_drapeau() -> void:
	_sauver_etat()
	Dialogues.reinitialiser()                                   # Part sans drapeau.
	var t := _creer_terminal()
	var rep_def := t.executer("drapeau test_quete")             # Sans [oui|non] : active le drapeau.
	verifier(Dialogues.drapeaux.get("test_quete", false), "drapeau <nom> doit activer le drapeau")
	verifier(rep_def.contains("activé"), "La réponse doit confirmer l'activation")
	var rep_non := t.executer("drapeau test_quete non")         # « non » baisse le drapeau.
	verifier(not Dialogues.drapeaux.has("test_quete"), "drapeau <nom> non doit retirer le drapeau")
	verifier(rep_non.contains("désactivé"), "La réponse doit confirmer la désactivation")
	t.executer("drapeau test_quete oui")                        # « oui » le relève.
	verifier(Dialogues.drapeaux.get("test_quete", false), "drapeau <nom> oui doit activer le drapeau")
	var err := t.executer("drapeau test_quete peut_etre")       # Valeur invalide.
	verifier(err.contains("oui ou non"), "Une valeur invalide doit indiquer oui ou non")
	t.fermer()
	await arbre().process_frame
	_restaurer_etat()


# Commande « affinite » : règle l'affinité 0-10 (y compris noms avec espaces) et rejette hors bornes.
func test_cmd_affinite() -> void:
	_sauver_etat()
	Amitie.reinitialiser()
	var t := _creer_terminal()
	var rep := t.executer("affinite Léna 8")                    # Nom simple.
	egal(Amitie.de("Léna"), 8, "affinite Léna 8 doit régler l'affinité à 8")
	verifier(rep.contains("Proche"), "La réponse doit indiquer le palier correspondant")
	t.executer("affinite Maître Aldren 10")                     # Nom avec espace sans guillemets.
	egal(Amitie.de("Maître Aldren"), 10, "affinite doit accepter un nom composé sans guillemets")
	t.executer("affinite \"Mère Odile\" 2")                     # Nom avec guillemets.
	egal(Amitie.de("Mère Odile"), 2, "affinite doit accepter un nom entre guillemets")
	var err_bornes := t.executer("affinite Léna 12")            # > 10 refusé.
	egal(Amitie.de("Léna"), 8, "Une affinité > 10 ne doit pas modifier la valeur")
	verifier(err_bornes.contains("0 et 10"), "affinite 12 doit préciser les bornes 0 et 10")
	t.fermer()
	await arbre().process_frame
	_restaurer_etat()


# Commande « endurance » : remet la jauge du héros au maximum, et prévient s'il n'y a pas de héros.
func test_cmd_endurance() -> void:
	_sauver_etat()
	var t := _creer_terminal()
	var sans_heros := t.executer("endurance")                   # Sans héros en jeu : message clair, aucune erreur.
	verifier(sans_heros.contains("Aucun héros"), "endurance sans héros doit afficher un message clair")
	var j := _creer_jeu(false)                                  # Lance une carte avec un héros.
	j.monde.heros.endurance.valeur = 10.0                       # Vide partiellement l'endurance...
	j.monde.heros.endurance.epuise = true                       # ... et passe en état épuisé.
	var rep := t.executer("endurance")                          # Lance endurance.
	egal(j.monde.heros.endurance.valeur, Endurance.MAXI, "endurance doit remplir la jauge au maximum")
	verifier(not j.monde.heros.endurance.epuise, "endurance doit lever l'état épuisé")
	verifier(rep.contains("Endurance"), "La réponse doit confirmer le remplissage")
	t.fermer()
	await arbre().process_frame
	j.free()
	_restaurer_etat()


# Commande « xp » : donne des points d'XP, ouvre la fenêtre du Système à la fermeture si niveau gagné, et « xp zero » remet au niveau 1.
func test_cmd_xp() -> void:
	_sauver_etat()
	arbre().paused = false                                      # Démarre sans pause.
	Progression.reinitialiser()                                 # Part proprement au niveau 1.
	var j := _creer_jeu(false)                                  # Monde actif pour vérifier l'ouverture de FenetreStats.
	var t := TDev.ouvrir(j) as TDev
	var rep_petit := t.executer("xp 15")                        # 15 XP (< 20) : pas encore de niveau gagné.
	egal(Progression.niveau, 1, "xp 15 ne doit pas encore faire passer au niveau 2")
	egal(Progression.xp, 15, "xp 15 doit ajouter 15 XP")
	verifier(rep_petit.contains("+15 XP"), "xp 15 doit confirmer le gain d'XP")
	verifier(arbre().get_nodes_in_group("fenetre_stats").is_empty(), "Sans niveau gagné, la fenêtre du Système ne doit pas s'ouvrir")
	var rep_niveau := t.executer("xp 10")                       # 15 + 10 = 25 XP : passe niveau 2 (reste 5 XP, +3 points).
	egal(Progression.niveau, 2, "xp 10 doit faire monter au niveau 2")
	egal(Progression.xp, 5, "Le surplus d'XP (5) doit passer au niveau 2")
	egal(Progression.points, 3, "Le niveau gagné doit donner 3 points à répartir")
	verifier(rep_niveau.contains("Niveau 1 → 2"), "La réponse doit annoncer le passage de niveau")
	verifier(arbre().get_nodes_in_group("fenetre_stats").is_empty(), "La fenêtre du Système ne doit pas s'ouvrir sous le terminal")
	t.fermer()                                                  # Ferme le terminal : ouvre alors la fenêtre du Système.
	await arbre().process_frame
	var fenetres := arbre().get_nodes_in_group("fenetre_stats")
	egal(fenetres.size(), 1, "La fermeture du terminal après un niveau gagné doit ouvrir la fenêtre du Système")
	verifier(arbre().paused, "La pause doit rester active tant que la fenêtre du Système est ouverte")
	if not fenetres.is_empty():
		(fenetres[0] as FenetreStats).fermer()                  # Ferme la fenêtre du Système : le jeu reprend.
		await arbre().process_frame
	verifier(not arbre().paused, "La fermeture de la fenêtre du Système doit lever la pause")
	t = TDev.ouvrir(j) as TDev
	t.executer("xp 50")                                         # Gagne un niveau, puis annule avec xp zero avant de fermer.
	var rep_zero := t.executer("xp zero")                       # Remise au niveau 1 : annule aussi l'ouverture en attente.
	egal(Progression.niveau, 1, "xp zero doit remettre au niveau 1")
	egal(Progression.xp, 0, "xp zero doit remettre l'XP à 0")
	egal(Progression.points, 0, "xp zero doit remettre les points à répartir à 0")
	verifier(rep_zero.contains("niveau 1"), "xp zero doit confirmer la remise au niveau 1")
	t.fermer()
	await arbre().process_frame
	verifier(arbre().get_nodes_in_group("fenetre_stats").is_empty(), "xp zero doit annuler l'ouverture de la fenêtre du Système")
	verifier(not arbre().paused, "Après xp zero et fermeture, le jeu ne doit plus être en pause")
	t = TDev.ouvrir(j) as TDev
	var monde := arbre().get_first_node_in_group("monde")        # Ouvre d'abord une fenêtre du Système manuellement.
	FenetreStats.ouvrir(monde, false)
	t.executer("xp 20")                                         # Niveau gagné alors que la fenêtre est déjà ouverte : rafraîchit seulement.
	egal(arbre().get_nodes_in_group("fenetre_stats").size(), 1, "Si la fenêtre du Système est déjà ouverte, xp ne doit pas en ouvrir une deuxième")
	t.fermer()
	await arbre().process_frame
	for f: Node in arbre().get_nodes_in_group("fenetre_stats"): # Ferme la fenêtre du Système ouverte manuellement.
		(f as FenetreStats).fermer()
	await arbre().process_frame
	t = TDev.ouvrir(j) as TDev
	var err_nul := t.executer("xp 0")                           # 0 ou négatif refusé.
	verifier(err_nul.contains("invalide"), "xp 0 doit renvoyer un message clair")
	var err_texte := t.executer("xp beaucoup")                  # Texte inconnu refusé.
	verifier(err_texte.contains("invalide"), "xp beaucoup doit renvoyer un message clair")
	var err_grand := t.executer("xp 99999999999999999999")      # Trop grand (> 9 chiffres) : refusé sans erreur moteur.
	verifier(err_grand.contains("trop grande"), "Un nombre de plus de 9 chiffres doit être refusé proprement")
	t.executer("xp 2000000")                                    # Monte jusqu'au niveau maximum (99).
	egal(Progression.niveau, Progression.NIVEAU_MAX, "xp 2000000 doit atteindre le niveau maximum")
	var rep_max := t.executer("xp 5")                           # Au niveau max, l'XP ne compte plus.
	egal(rep_max, "Niveau maximum atteint (%d) : l'XP ne compte plus." % Progression.NIVEAU_MAX, "Au niveau max, xp 5 doit afficher le message dédié")
	t.fermer()
	await arbre().process_frame
	for f: Node in arbre().get_nodes_in_group("fenetre_stats"): # Nettoie la fenêtre ouverte après le passage au niveau max.
		(f as FenetreStats).fermer()
	await arbre().process_frame
	j.free()
	_restaurer_etat()


# Envoie une vraie touche (appui + relâchement) au viewport courant avec son code Unicode éventuel.
func _pousser_touche(vp: Viewport, code: Key, caractere: String = "") -> void:
	var appui := InputEventKey.new()                            # Événement d'appui sur la touche.
	appui.keycode = code                                        # Code logique de la touche.
	appui.physical_keycode = code                               # Code physique identique.
	appui.pressed = true                                        # Appui.
	if not caractere.is_empty():                                # Caractère imprimable pour LineEdit.
		appui.unicode = caractere.unicode_at(0)
	vp.push_input(appui)                                        # Envoie l'appui dans le vrai pipeline d'entrée.
	var relache := InputEventKey.new()                          # Événement de relâchement.
	relache.keycode = code
	relache.physical_keycode = code
	relache.pressed = false
	vp.push_input(relache)


# Tape un texte caractère par caractère via push_input puis appuie sur Entrée.
func _taper_commande_reelle(vp: Viewport, texte: String) -> void:
	for i: int in texte.length():                               # Envoie chaque caractère au champ actif.
		var ch := texte.substr(i, 1)                            # Caractère courant.
		var code := KEY_SPACE if ch == " " else OS.find_keycode_from_string(ch.to_upper())
		_pousser_touche(vp, code, ch)
	_pousser_touche(vp, KEY_ENTER)                              # Valide avec Entrée.


# Test avec de vraies touches : taper « xp 2000000 », Entrée, puis « xp 5 », Entrée, puis deux Échap.
func test_touches_reelles_xp_puis_echap() -> void:
	_sauver_etat()
	arbre().paused = false                                      # Démarre sans pause.
	Progression.reinitialiser()                                 # Part au niveau 1.
	var j := _creer_jeu(false)                                  # Monde actif pour tester FenetreStats et la pause.
	await arbre().process_frame                                 # Laisse le jeu s'initialiser.
	var t := TDev.ouvrir(j) as TDev                             # Ouvre le terminal.
	await arbre().process_frame                                 # Laisse grab_focus.call_deferred donner le focus à saisie.
	await arbre().process_frame
	var vp := lanceur.get_viewport()                            # Viewport qui distribue les vraies entrées.
	_taper_commande_reelle(vp, "xp 2000000")                    # Tape « xp 2000000 » puis Entrée.
	await arbre().process_frame
	await arbre().process_frame
	egal(Progression.niveau, Progression.NIVEAU_MAX, "La 1re commande réelle doit monter au niveau max")
	verifier(t.saisie.is_editing(), "Le champ saisie doit rester en mode édition après Entrée")
	verifier(arbre().get_nodes_in_group("fenetre_stats").is_empty(), "FenetreStats ne doit pas s'ouvrir sous le terminal")
	_taper_commande_reelle(vp, "xp 5")                          # Tape « xp 5 » puis Entrée.
	await arbre().process_frame
	await arbre().process_frame
	verifier(not t.lignes.is_empty() and t.lignes[-1].contains("Niveau maximum atteint"), "La 2e commande réelle « xp 5 » doit être reçue et exécutée")
	_pousser_touche(vp, KEY_ESCAPE)                             # 1er Échap : ferme le terminal et ouvre FenetreStats.
	await arbre().process_frame
	await arbre().process_frame
	verifier(TDev.ouvert(arbre()) == null, "Le 1er Échap doit fermer le terminal")
	egal(arbre().get_nodes_in_group("fenetre_stats").size(), 1, "Le 1er Échap doit ouvrir la fenêtre du Système")
	verifier(arbre().paused, "Le jeu doit rester en pause tant que la fenêtre du Système est ouverte")
	_pousser_touche(vp, KEY_ESCAPE)                             # 2e Échap : ferme FenetreStats et rend la pause d'avant.
	await arbre().process_frame
	await arbre().process_frame
	verifier(arbre().get_nodes_in_group("fenetre_stats").is_empty(), "Le 2e Échap doit fermer la fenêtre du Système")
	verifier(not arbre().paused, "Après le 2e Échap, le jeu ne doit plus être en pause")
	j.free()
	_restaurer_etat()


# Commande « sprint » : active/coupe la course infinie et empêche l'endurance de baisser.
func test_cmd_sprint() -> void:
	_sauver_etat()
	TDev.sprint_infini = false
	var t := _creer_terminal()
	var rep_on := t.executer("sprint")                          # Sans argument : allume.
	verifier(TDev.sprint_infini, "sprint doit activer TerminalDev.sprint_infini")
	verifier(rep_on.contains("allumée"), "sprint doit confirmer clairement ce qui est allumé")
	var e := Endurance.new()
	e.epuise = true                                             # Même épuisé à 0, sprint infini permet de courir.
	e.valeur = 0.0
	verifier(e.peut_courir(), "Avec sprint infini, peut_courir() doit rester vrai")
	e.remplir()
	for _i: int in 30:                                          # 0,5 s de course : la jauge ne doit pas baisser.
		e.avancer(1.0 / 60.0, "course")
	egal(e.valeur, Endurance.MAXI, "Avec sprint infini, courir ne doit pas faire baisser l'endurance")
	var rep_off := t.executer("sprint")                         # Deuxième appel : éteint.
	verifier(not TDev.sprint_infini, "Un second sprint doit couper TerminalDev.sprint_infini")
	verifier(rep_off.contains("éteinte"), "sprint doit confirmer la coupure")
	e.avancer(0.5, "course")                                    # Sans sprint infini, la jauge baisse de nouveau.
	verifier(e.valeur < Endurance.MAXI, "Sans sprint infini, l'endurance doit baisser à la course")
	t.executer("sprint oui")                                    # Argument explicite oui / non.
	verifier(TDev.sprint_infini, "sprint oui doit activer le sprint infini")
	t.executer("sprint non")
	verifier(not TDev.sprint_infini, "sprint non doit désactiver le sprint infini")
	var err := t.executer("sprint peut_etre")
	verifier(err.contains("oui ou non"), "Un argument invalide sur sprint doit prévenir clairement")
	e.free()
	t.fermer()
	await arbre().process_frame
	_restaurer_etat()


# Commande « vitesse <1-4> » (essai #7, 10/12) : la vitesse du jeu reste 120 ; la commande change la marche du héros
# (lue à chaque pas), « vitesse 1 » la remet ; un mauvais numéro est refusé.
func test_cmd_vitesse() -> void:
	egal(Heros.VITESSE_MARCHE, 120.0, "La vitesse de marche du vrai jeu a changé")
	egal(TDev.VITESSES_ESSAI[0], Heros.VITESSE_MARCHE, "« vitesse 1 » n'est pas la vitesse du jeu")
	_sauver_etat()
	var t := _creer_terminal()
	var zone := creer_zone(12, 8)
	var h := ajouter(zone, Heros.new(), Vector2i(3, 3), "res://assets/graphismes/lpc/personnages/hero1/standard") as Heros
	var rep := t.executer("vitesse 3")                          # La 3e vitesse : 160 px/s.
	egal(Heros.vitesse_marche, 160.0, "vitesse 3 ne règle pas la marche à 160")
	verifier(rep.contains("160"), "La réponse ne dit pas la nouvelle vitesse")
	h._regler_vitesse()                                         # Le héros marche (sans « courir ») :
	egal(h.vitesse, 160.0, "Le héros ne marche pas à la vitesse choisie")
	var err := t.executer("vitesse 9")                          # Hors de la liste : refusé, rien ne change.
	verifier(err.contains("Usage"), "vitesse 9 n'est pas refusé clairement")
	egal(Heros.vitesse_marche, 160.0, "Un mauvais numéro change la vitesse")
	t.executer("vitesse 1")                                     # Retour à la vitesse du jeu.
	egal(Heros.vitesse_marche, Heros.VITESSE_MARCHE, "vitesse 1 ne remet pas la vitesse du jeu")
	h._regler_vitesse()
	egal(h.vitesse, Heros.VITESSE_MARCHE, "Après vitesse 1, le héros ne marche pas à la vitesse du jeu")
	Heros.vitesse_marche = Heros.VITESSE_MARCHE                 # (Sécurité : rien ne reste pour les autres tests.)
	t.fermer()
	await arbre().process_frame
	zone.queue_free()
	_restaurer_etat()


# Commande « force » : active/coupe les dégâts infinis (chaque coup du héros met l'ennemi à 0 PV).
func test_cmd_force() -> void:
	_sauver_etat()
	TDev.force_infinie = false
	var t := _creer_terminal()
	var rep_on := t.executer("force")                           # Allume force infinie.
	verifier(TDev.force_infinie, "force doit activer TerminalDev.force_infinie")
	verifier(rep_on.contains("allumée") and rep_on.contains("0 PV"), "force doit confirmer clairement son effet")
	var heros := Combattant.heros_de_test()                     # Force normale (8), sans triche de stat.
	var boss := Combattant.ennemi("gorn")                       # Gorn a beaucoup de PV.
	var ecran: EcranCombat = load(EcranCombat.SCENE).instantiate()
	ecran.rapide = true
	ecran.choix_auto = func(e: EcranCombat, c: Combattant) -> Dictionary:
		var cible: Combattant = e.ennemis.filter(func(x: Combattant) -> bool: return x.est_vivant())[0]
		return {"type": "attaque", "attaque": c.attaques[0], "cible": cible}
	var equipe: Array[Combattant] = [heros]
	var adversaires: Array[Combattant] = [boss]
	ecran.preparer(equipe, adversaires, {}, "res://assets/graphismes/lpc/personnages/hero1/standard")
	lanceur.add_child(ecran)
	var fin: String = await ecran.deroulement()
	egal(fin, "victoire", "Avec force infinie, le héros doit vaincre l'ennemi")
	egal(boss.pv, 0, "Un seul coup du héros doit mettre l'ennemi à 0 PV")
	ecran.free()
	var rep_off := t.executer("force")                          # Coupe force infinie.
	verifier(not TDev.force_infinie, "Un second force doit couper TerminalDev.force_infinie")
	verifier(rep_off.contains("éteinte"), "force doit confirmer la coupure")
	var d_normal: int = EcranCombat.calculer_degats(Combattant.heros_de_test(), Combattant.ennemi("gorn"), Combattant.heros_de_test().attaques[0], {"precision": 1, "critique": 100, "variation": 1.0})["degats"]
	verifier(d_normal < Combattant.ennemi("gorn").pv, "Sans force infinie, un coup normal ne tue pas Gorn d'un coup")
	t.executer("force oui")
	verifier(TDev.force_infinie, "force oui doit activer la force infinie")
	t.executer("force non")
	verifier(not TDev.force_infinie, "force non doit couper la force infinie")
	t.fermer()
	await arbre().process_frame
	_restaurer_etat()


# Commande « invincible » : active/coupe l'invincibilité (le héros ne perd plus de PV en combat).
func test_cmd_invincible() -> void:
	_sauver_etat()
	TDev.invincible = false
	var t := _creer_terminal()
	var rep_on := t.executer("invincible")                      # Allume l'invincibilité.
	verifier(TDev.invincible, "invincible doit activer TerminalDev.invincible")
	verifier(rep_on.contains("allumée") and rep_on.contains("ne perd plus de PV"), "invincible doit confirmer clairement son effet")
	var heros := Combattant.heros_de_test()
	var pv_depart := heros.pv
	var chef := Combattant.ennemi("chef_gobelin")
	var degats: int = EcranCombat.calculer_degats(chef, heros, chef.attaques[0], {"precision": 1, "critique": 1, "variation": 1.0})["degats"]
	egal(degats, 0, "Avec invincible, les dégâts subis par le héros doivent être 0")
	var ecran: EcranCombat = load(EcranCombat.SCENE).instantiate()
	ecran.rapide = true
	var tours := [0]
	ecran.choix_auto = func(_e: EcranCombat, _c: Combattant) -> Dictionary:
		tours[0] += 1
		if tours[0] >= 3:                                       # Défend 2 tours sous les coups + poison, puis fuit pour finir.
			return {"type": "fuir", "reussite": true}
		return {"type": "defendre"}
	heros.effets["poison"] = 2                                  # Vérifie aussi que le poison n'ôte aucun PV.
	var equipe: Array[Combattant] = [heros]
	var adversaires: Array[Combattant] = [chef]
	ecran.preparer(equipe, adversaires, {}, "res://assets/graphismes/lpc/personnages/hero1/standard")
	lanceur.add_child(ecran)
	await ecran.deroulement()
	egal(heros.pv, pv_depart, "Avec invincible, le héros ne doit perdre aucun PV (coups ni poison)")
	ecran.free()
	var rep_off := t.executer("invincible")                     # Coupe l'invincibilité.
	verifier(not TDev.invincible, "Un second invincible doit couper TerminalDev.invincible")
	verifier(rep_off.contains("éteinte"), "invincible doit confirmer la coupure")
	verifier(EcranCombat.calculer_degats(chef, heros, chef.attaques[0], {"precision": 1, "critique": 100, "variation": 1.0})["degats"] > 0, "Sans invincible, le héros reprend des dégâts")
	t.executer("invincible oui")
	verifier(TDev.invincible, "invincible oui doit activer l'invincibilité")
	t.executer("invincible non")
	verifier(not TDev.invincible, "invincible non doit couper l'invincibilité")
	t.fermer()
	await arbre().process_frame
	_restaurer_etat()


# Commande « god » : allume ou éteint sprint, force et invincible d'un coup.
func test_cmd_god() -> void:
	_sauver_etat()                                              # Sauvegarde l'état global avant le test.
	TDev.sprint_infini = false                                  # Remet les trois modes à zéro.
	TDev.force_infinie = false
	TDev.invincible = false
	var t := _creer_terminal()                                  # Ouvre un terminal isolé.
	var rep_on := t.executer("god")                             # Allume les trois d'un coup.
	verifier(TDev.sprint_infini and TDev.force_infinie and TDev.invincible, "god doit allumer sprint, force et invincible")
	verifier(rep_on.contains("Mode god allumé") and rep_on.contains("sprint") and rep_on.contains("force") and rep_on.contains("invincib"), "god doit lister clairement les trois effets allumés")
	var rep_off := t.executer("god")                            # Deuxième appel : éteint les trois d'un coup.
	verifier(not TDev.sprint_infini and not TDev.force_infinie and not TDev.invincible, "Un second god doit tout éteindre")
	verifier(rep_off.contains("Mode god éteint"), "god doit confirmer clairement l'extinction")
	TDev.sprint_infini = true                                   # Un seul allumé : god complète et allume les trois.
	t.executer("god")
	verifier(TDev.sprint_infini and TDev.force_infinie and TDev.invincible, "god doit tout allumer si les trois n'étaient pas tous actifs")
	t.executer("god non")                                       # Argument explicite non / oui.
	verifier(not TDev.sprint_infini and not TDev.force_infinie and not TDev.invincible, "god non doit tout couper")
	t.executer("god oui")
	verifier(TDev.sprint_infini and TDev.force_infinie and TDev.invincible, "god oui doit tout allumer")
	var err := t.executer("god peut_etre")                      # Argument invalide : affiche l'usage avec oui et non.
	verifier(err.contains("oui") and err.contains("non"), "Un argument invalide sur god doit prévenir avec oui et non")
	t.fermer()                                                  # Ferme le terminal de test.
	await arbre().process_frame
	_restaurer_etat()                                           # Restaure l'état global.


# Options de « god » (immortel, force, sprint), suppression de « dieu » et complétion Tab des options.
func test_god_options() -> void:
	_sauver_etat()                                              # Sauvegarde l'état global avant le test.
	TDev.sprint_infini = false                                  # Part de tous les modes éteints.
	TDev.force_infinie = false
	TDev.invincible = false
	var t := _creer_terminal()                                  # Ouvre un terminal isolé.
	t.executer("god immortel")                                  # Bascule uniquement invincible.
	verifier(TDev.invincible and not TDev.force_infinie and not TDev.sprint_infini, "god immortel doit allumer invincible sans toucher à force ni sprint")
	t.executer("god immortel non")                              # Éteint invincible avec non.
	verifier(not TDev.invincible and not TDev.force_infinie and not TDev.sprint_infini, "god immortel non doit éteindre invincible")
	t.executer("god force")                                     # Bascule uniquement force_infinie.
	verifier(TDev.force_infinie and not TDev.invincible and not TDev.sprint_infini, "god force doit allumer force sans toucher aux autres")
	t.executer("god force non")                                 # Éteint force_infinie avec non.
	verifier(not TDev.force_infinie, "god force non doit éteindre force")
	t.executer("god sprint")                                    # Bascule uniquement sprint_infini.
	verifier(TDev.sprint_infini and not TDev.invincible and not TDev.force_infinie, "god sprint doit allumer sprint sans toucher aux autres")
	t.executer("god sprint non")                                # Éteint sprint_infini avec non.
	verifier(not TDev.sprint_infini, "god sprint non doit éteindre sprint")
	var rep_dieu := t.executer("dieu")                          # L'ancienne commande dieu ne doit plus exister.
	verifier(rep_dieu.contains("inconnue"), "dieu doit répondre commande inconnue")
	t.saisie.text = "god im"                                    # Complétion Tab d'une option de god.
	t._input(_touche(KEY_TAB))
	egal(t.saisie.text, "god immortel", "Tab après « god im » doit compléter « immortel »")
	t.saisie.text = "god immortel "                             # Complétion Tab de oui/non après une option de god.
	t._input(_touche(KEY_TAB))
	egal(t.saisie.text, "god immortel oui", "1er Tab après « god immortel  » doit proposer oui")
	t._input(_touche(KEY_TAB))
	egal(t.saisie.text, "god immortel non", "2e Tab après « god immortel  » doit proposer non")
	t.fermer()                                                  # Ferme le terminal de test.
	await arbre().process_frame
	_restaurer_etat()                                           # Restaure l'état global.


# Commande « essai <n> » : appelle essai(n) sur la zone active, sinon renvoie « Pas d'essai ici. ».
func test_cmd_essai() -> void:
	_sauver_etat()                                              # Sauvegarde l'état global avant le test.
	var t := _creer_terminal()                                  # Ouvre un terminal sans monde actif.
	egal(t.executer("essai 1"), "Pas d'essai ici.", "essai sans carte doit dire Pas d'essai ici.")
	var err_arg := t.executer("essai")                          # Vérifie le message d'usage sans argument.
	verifier(err_arg.contains("Usage"), "essai sans numéro doit afficher son usage")
	var err_texte := t.executer("essai un")                     # Vérifie le refus d'un argument non entier.
	verifier(err_texte.contains("invalide"), "essai avec texte doit prévenir clairement")
	t.fermer()                                                  # Ferme le terminal isolé.
	await arbre().process_frame
	var j := _creer_jeu(false)                                  # Jeu lancé à Valcreux (pas de fonction essai).
	t = TDev.ouvrir(j) as TDev                                  # Ouvre le terminal dans Valcreux.
	egal(t.executer("essai 1"), "Pas d'essai ici.", "essai à Valcreux doit dire Pas d'essai ici.")
	t.executer("aller bac boutique")                            # Voyage vers le bac à sable de la boutique (le bac météo est effacé, 18/12).
	t.fermer()                                                  # Ferme le terminal pour laisser le fondu avancer.
	for _i: int in 45:                                          # Attend l'arrivée dans le bac à sable de la boutique.
		await arbre().process_frame
		if j.monde.zone != null and j.monde.zone.scene_file_path == TDev.BACS["boutique"][0]:
			break
	t = TDev.ouvrir(j) as TDev                                  # Réouvre le terminal dans le bac à sable.
	var avant := Sac.pieces()                                   # Pièces avant l'essai.
	var rep_pieces := t.executer("essai 1")                     # essai 1 dans la boutique donne 50 pièces.
	egal(Sac.pieces(), avant + 50, "essai 1 dans la boutique doit donner 50 pièces")
	verifier(rep_pieces.contains("pièces"), "Le terminal doit afficher le texte renvoyé par essai(1)")
	var rep_zero := t.executer("essai 3")                       # essai 3 remet la boutique à zéro.
	verifier(rep_zero.contains("recommence"), "Le terminal doit afficher le texte renvoyé par essai(3)")
	t.saisie.text = "es"                                        # Vérifie la complétion Tab sur « essai ».
	t._input(_touche(KEY_TAB))
	egal(t.saisie.text, "essai ", "Tab doit compléter « es » en « essai  » avec un espace")
	t.fermer()                                                  # Ferme le terminal...
	await arbre().process_frame
	j.free()                                                    # ... et nettoie le jeu de test.
	_restaurer_etat()                                           # Restaure l'état global.


# Chaque bac à sable converti expose essai(n: int) -> String et n'utilise plus de touches chiffres.
func test_bacs_essai() -> void:
	_sauver_etat()                                              # Sauvegarde l'état global avant de charger les bacs.
	for nom: String in ["boutique", "combat", "compagnons", "faim"]:
		var bac := (load(TDev.BACS[nom][0]) as PackedScene).instantiate() as Zone   # Instancie le bac à sable.
		lanceur.add_child(bac)                                  # L'ajoute à l'arbre pour exécuter _ready().
		verifier(bac.has_method(&"essai"), "Le bac « %s » doit définir essai(n)" % nom)
		var inconnu := str(bac.call(&"essai", 99))              # Un numéro hors plage renvoie un message clair.
		verifier(not inconnu.is_empty(), "essai(99) sur « %s » doit renvoyer un texte" % nom)
		bac.free()                                              # Nettoie le bac à sable.
	_restaurer_etat()                                           # Restaure l'état global.


# Commande « efface » : vide les lignes affichées dans le terminal.
func test_cmd_efface() -> void:
	_sauver_etat()
	var t := _creer_terminal()
	t.executer("aide")                                          # Remplit d'abord l'affichage.
	verifier(not t.lignes.is_empty(), "Le terminal doit contenir des lignes avant efface")
	var rep := t.executer("efface")                             # Efface tout.
	egal(rep, "", "efface ne doit pas ajouter de ligne après nettoyage")
	egal(t.lignes.size(), 0, "efface doit vider toutes les lignes affichées")
	verifier(not t.sortie.visible, "La zone de sortie doit être cachée après efface")
	t.fermer()
	await arbre().process_frame
	_restaurer_etat()


# Commande inconnue : renvoie toujours un message clair en français sans erreur.
func test_commande_inconnue() -> void:
	_sauver_etat()
	var t := _creer_terminal()
	var rep := t.executer("abracadabra")                        # Commande inexistante.
	verifier(rep.contains("Commande inconnue"), "Une commande inconnue doit renvoyer un message clair")
	verifier(rep.contains("aide"), "Le message doit inviter à taper « aide »")
	t.fermer()
	await arbre().process_frame
	_restaurer_etat()


# ------------------------------------------------------------------ COMPLÉTION TAB

# Tab complète une commande unique (« met » -> « meteo ») et ne quitte jamais le champ de saisie.
func test_tab_complete_commande_unique_et_garde_focus() -> void:
	_sauver_etat()
	var t := _creer_terminal()
	await arbre().process_frame                                 # Laisse grab_focus.call_deferred s'appliquer.
	verifier(t.saisie.has_focus(), "Le champ de saisie doit avoir le focus à l'ouverture")
	t.saisie.text = "met"                                       # Préfixe unique de « meteo ».
	t.get_viewport().push_input(_touche(KEY_TAB))               # Envoie vraiment Tab via le Viewport (focus_next testé).
	await arbre().process_frame
	egal(t.saisie.text.strip_edges(), "meteo", "Tab doit compléter « met » en « meteo »")
	egal(t.saisie.text, "meteo ", "Tab doit ajouter un espace après « meteo » pour l'argument suivant")
	verifier(not t.suggestions.visible, "Une complétion unique ne doit pas ouvrir la liste")
	verifier(t.saisie.has_focus(), "Tab ne doit jamais sortir du champ de saisie")
	t.saisie.text = "so"                                        # Commande sans argument : « soin ».
	t._input(_touche(KEY_TAB))
	egal(t.saisie.text, "soin", "Tab doit compléter « so » en « soin » sans espace inutile")
	t.fermer()
	await arbre().process_frame
	_restaurer_etat()


# Plusieurs possibilités : Tab montre la liste sous la ligne, et un 2e Tab passe à la suivante.
func test_tab_liste_et_cycle() -> void:
	_sauver_etat()
	var t := _creer_terminal()
	t.saisie.text = "a"                                         # 3 commandes commencent par « a » : affinite, aide, aller.
	t._input(_touche(KEY_TAB))
	verifier(t.suggestions.visible, "Plusieurs choix doivent afficher la liste sous la ligne")
	verifier(t.suggestions.get_index() > t.saisie.get_parent().get_index(), "La liste doit se trouver sous la ligne de saisie")
	for mot: String in ["affinite", "aide", "aller"]:
		verifier(t.suggestions.text.contains(mot), "La liste doit contenir « %s »" % mot)
	egal(t.saisie.text, "affinite", "Le 1er Tab doit poser la 1re possibilité")
	t._input(_touche(KEY_TAB))                                  # 2e Tab : suivante.
	egal(t.saisie.text, "aide", "Le 2e Tab doit passer à la possibilité suivante (« aide »)")
	verifier(t.suggestions.text.contains("[aide]"), "La liste doit marquer la possibilité active")
	t._input(_touche(KEY_TAB))                                  # 3e Tab : « aller ».
	egal(t.saisie.text, "aller", "Le 3e Tab doit passer à « aller »")
	t._input(_touche(KEY_TAB))                                  # 4e Tab : boucle au début.
	egal(t.saisie.text, "affinite", "Tab doit revenir au début après la dernière possibilité")
	t.fermer()
	await arbre().process_frame
	_restaurer_etat()


# Tab complète les arguments : temps (meteo), lieux (aller / aller bac), objets (objet), PNJ (affinite), oui/non (drapeau).
func test_tab_arguments_des_commandes() -> void:
	_sauver_etat()
	var t := _creer_terminal()
	# meteo : temps
	t.saisie.text = "meteo "
	t._input(_touche(KEY_TAB))
	verifier(t.suggestions.visible and t.suggestions.text.contains("pluie") and t.suggestions.text.contains("hasard"), "meteo + Tab doit lister les temps")
	egal(t.saisie.text, "meteo clair", "1er Tab sur meteo doit proposer clair")
	t._input(_touche(KEY_TAB))
	egal(t.saisie.text, "meteo nuageux", "2e Tab sur meteo doit passer à nuageux")
	t.saisie.text = "meteo o"
	t._input(_touche(KEY_TAB))
	egal(t.saisie.text, "meteo orage", "meteo o + Tab doit compléter en « meteo orage »")
	# aller : lieux puis noms de bac
	t.saisie.text = "aller "
	t._input(_touche(KEY_TAB))
	verifier(t.suggestions.visible and t.suggestions.text.contains("valcreux") and t.suggestions.text.contains("bac"), "aller + Tab doit lister les lieux")
	t.saisie.text = "aller b"
	t._input(_touche(KEY_TAB))
	egal(t.saisie.text, "aller bac ", "aller b + Tab doit compléter en « aller bac  »")
	t._input(_touche(KEY_TAB))
	verifier(t.suggestions.visible and t.suggestions.text.contains("pousser"), "aller bac + Tab doit lister les bacs à sable")
	t.saisie.text = "aller bac pou"
	t._input(_touche(KEY_TAB))
	egal(t.saisie.text, "aller bac pousser", "aller bac pou + Tab doit compléter en « aller bac pousser »")
	# objet : identifiants du catalogue
	t.saisie.text = "objet potion_s"
	t._input(_touche(KEY_TAB))
	egal(t.saisie.text, "objet potion_soin", "objet potion_s + Tab doit compléter en « objet potion_soin »")
	# affinite : PNJ (y compris noms composés et sans accent)
	t.saisie.text = "affinite Maître Al"
	t._input(_touche(KEY_TAB))
	egal(t.saisie.text, "affinite Maître Aldren ", "affinite doit compléter un nom composé de PNJ")
	t.saisie.text = "affinite lena"
	t._input(_touche(KEY_TAB))
	egal(t.saisie.text, "affinite Léna ", "affinite doit retrouver un PNJ même sans accent")
	# drapeau : oui / non en 2e argument
	t.saisie.text = "drapeau porte_test "
	t._input(_touche(KEY_TAB))
	verifier(t.suggestions.visible and t.suggestions.text.contains("oui") and t.suggestions.text.contains("non"), "drapeau <nom> + Tab doit proposer oui et non")
	egal(t.saisie.text, "drapeau porte_test oui", "1er Tab sur drapeau doit proposer oui")
	t._input(_touche(KEY_TAB))
	egal(t.saisie.text, "drapeau porte_test non", "2e Tab sur drapeau doit passer à non")
	# xp : commande avec espace puis « zero »
	t.saisie.text = "x"
	t._input(_touche(KEY_TAB))
	egal(t.saisie.text, "xp ", "x + Tab doit compléter en « xp  »")
	t.saisie.text = "xp z"
	t._input(_touche(KEY_TAB))
	egal(t.saisie.text, "xp zero", "xp z + Tab doit compléter en « xp zero »")
	# sprint, force, invincible, god : commande sans espace inutile, puis oui/non après espace
	for cmd: String in ["sprint", "force", "invincible", "god"]:
		t.saisie.text = cmd.substr(0, 2)
		t._input(_touche(KEY_TAB))
		egal(t.saisie.text, cmd, "Tab doit compléter « %s » sans espace inutile" % cmd)
		t.saisie.text = cmd + " "
		t._input(_touche(KEY_TAB))
		egal(t.saisie.text, cmd + " oui", "1er Tab après « %s  » doit proposer oui" % cmd)
		t._input(_touche(KEY_TAB))
		egal(t.saisie.text, cmd + " non", "2e Tab après « %s  » doit passer à non" % cmd)
	t.fermer()
	await arbre().process_frame
	_restaurer_etat()
