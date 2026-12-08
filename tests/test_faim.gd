# test_faim.gd : le système de FAIM (jeu/systemes/faim.gd), le bac à sable (bac_a_sable_faim.gd)
# et la liaison avec le village d'essai (village_essai.gd).

extends TestBase

const Faim := preload("res://jeu/systemes/faim.gd")
const BAC := "res://jeu/essai/bac_a_sable_faim.tscn"
const HEROS := "res://assets/graphismes/lpc/personnages/hero1/standard"


# Remet à neuf l'état global partagé avant/après un test.
func _raz() -> void:
	Faim.reinitialiser()                                               # Jauges à 100.
	Sac.reinitialiser()                                                # Sac vide.
	EtatHeros.reinitialiser()                                          # PV pleins.


# 1. La faim du héros et de Sept baisse lentement avec le temps du jeu (jamais sous 0).
func test_baisse_avec_le_temps_du_jeu() -> void:
	_raz()
	egal(Faim.faim_heros, 100.0, "Au départ, le héros est à 100")
	egal(Faim.faim_sept, 100.0, "Au départ, Sept est à 100")
	Faim.avancer(2.0)                                                  # 2 heures du jeu passent :
	verifier(Faim.faim_heros < 100.0, "La faim du héros doit baisser avec le temps du jeu")
	verifier(Faim.faim_sept < 100.0, "La faim de Sept doit baisser avec le temps du jeu")
	egal(Faim.faim_heros, 100.0 - 2.0 * Faim.BAISSE_HEROS_PAR_HEURE, "Baisse attendue pour le héros après 2 h")
	egal(Faim.faim_sept, 100.0 - 2.0 * Faim.BAISSE_SEPT_PAR_HEURE, "Baisse attendue pour Sept après 2 h")
	var avant := Faim.faim_heros
	Faim.avancer_secondes(30.0)                                        # 30 s réelles (= 0,5 h du jeu) :
	verifier(Faim.faim_heros < avant, "avancer_secondes() doit aussi faire baisser la faim")
	Faim.avancer(50.0)                                                 # Longue durée :
	egal(Faim.faim_heros, 0.0, "La faim du héros ne descend jamais sous 0")
	egal(Faim.faim_sept, 0.0, "La faim de Sept ne descend jamais sous 0")
	_raz()


# 2. Manger un aliment du sac (pomme, pain...) remonte la jauge ; les objets non mangeables sont refusés.
func test_manger_objet_du_sac() -> void:
	_raz()
	verifier(not Faim.manger_heros("pomme"), "Sans pomme dans le sac, on ne peut pas manger")
	Sac.ajouter("pomme", 1)
	Sac.ajouter("pain", 1)
	Sac.ajouter("plume", 1)
	verifier(not Faim.manger_heros("plume"), "Une plume ne se mange pas")
	egal(Sac.compter("plume"), 1, "La plume reste dans le sac")
	verifier(not Faim.manger_heros("pomme"), "À 100 de faim, on ne gaspille pas une pomme")
	egal(Sac.compter("pomme"), 1, "La pomme non mangée reste dans le sac")
	Faim.faim_heros = 40.0
	verifier(Faim.manger_heros("pomme"), "Manger une pomme du sac réussit")
	egal(Faim.faim_heros, 40.0 + Faim.apport("pomme"), "La pomme remonte la faim de son apport")
	egal(Sac.compter("pomme"), 0, "La pomme mangée est retirée du sac")
	verifier(Faim.manger_heros("pain"), "Manger du pain du sac réussit")
	egal(Faim.faim_heros, 40.0 + Faim.apport("pomme") + Faim.apport("pain"), "Le pain remonte encore la faim")
	egal(Sac.compter("pain"), 0, "Le pain mangé est retiré du sac")
	Sac.ajouter("gateau", 1)
	verifier(Faim.manger_heros("gateau"), "Le gâteau finit de remplir la jauge")
	egal(Faim.faim_heros, 100.0, "La faim ne dépasse jamais 100")
	_raz()


# 3. À 0 de faim, le héros perd de l'endurance jusqu'à l'épuisement (marche forcée).
func test_faim_a_zero_perd_endurance() -> void:
	_raz()
	var zone := creer_zone(12, 8)
	var h := ajouter(zone, Heros.new(), Vector2i(3, 3), HEROS) as Heros
	if h.endurance == null:
		h.endurance = Endurance.new(h)
		h.add_child(h.endurance)
	egal(h.endurance.valeur, Endurance.MAXI, "Endurance pleine au départ")
	Faim.faim_heros = 0.0                                              # Faim à zéro :
	Faim.avancer(0.02, h)                                              #   un court instant (1,2 s) -> perte d'endurance.
	verifier(h.endurance.valeur < Endurance.MAXI, "À 0 de faim, le héros perd de l'endurance")
	Faim.avancer(0.2, h)                                               # Plus longtemps -> épuisé.
	egal(h.endurance.valeur, 0.0, "À 0 de faim prolongé, l'endurance tombe à 0")
	verifier(h.endurance.epuise and not h.endurance.peut_courir(), "Épuisé par la faim : plus de course")
	Sac.ajouter("pain", 1)                                             # On mange du pain :
	verifier(Faim.manger_heros("pain"), "Le héros affamé peut manger du pain")
	verifier(Faim.faim_heros > 0.0, "Sa faim remonte au-dessus de 0")
	h.endurance.avancer(2.0, "repos")                                  # L'endurance peut remonter de nouveau.
	verifier(h.endurance.valeur > 0.0, "Une fois nourri, le héros récupère son endurance")
	_raz()


# 4. Parler à Sept avec E : choix « Donner à manger », nourriture prise du sac, jauge de Sept remontée.
func test_nourrir_sept_avec_e() -> void:
	_raz()
	var sauve := [Horloge.heure, Horloge.jour, Horloge.en_pause]
	Horloge.en_pause = true
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, Vector2i(15, 10), Vector2i.UP, HEROS)          # Juste devant Sept, tourné vers elle.
	var bac := monde.zone
	var sept: Pnj = bac.get("sept")
	verifier(sept != null, "Sept est présente dans le bac à sable")
	if sept == null:
		Horloge.heure = sauve[0]
		Horloge.jour = sauve[1]
		Horloge.en_pause = sauve[2]
		_raz()
		return
	Faim.faim_sept = 50.0                                              # Sept a faim.
	Sac.ajouter("pomme", 1)                                            # Le héros a 1 pomme.
	var cible := monde.heros.cible_devant()
	egal(cible, sept, "Le héros est bien face à Sept")
	egal(monde.heros.verbe_action(cible), "Parler", "Le verbe sur Sept est Parler")
	verifier(monde.heros.interagir(), "E sur Sept ouvre le dialogue")
	verifier(monde.dialogue.ouverte, "La boîte de dialogue est ouverte")
	egal(monde.dialogue.nom.text, "Sept", "C'est bien Sept qui parle")
	verifier("Donner à manger" in monde.dialogue.choix, "Le choix « Donner à manger » est proposé")
	monde.dialogue.texte.visible_characters = -1
	monde.dialogue._montrer_choix()
	monde.dialogue._choisir(0)                                         # Choix 0 : « Donner à manger ».
	var sac := arbre().get_first_node_in_group("fenetre_inventaire") as FenetreInventaire
	verifier(sac != null and sac.mode_cadeau(), "Rapport du 08/12 : le SAC (images + fiches) s'ouvre pour nourrir Sept")
	if sac == null:
		monde.free()
		_raz()
		return
	var case_pomme := -1
	for k in Sac.contenu.taille():                                     # (la case de la pomme)
		var p = Sac.contenu.pile_a(k)
		if p != null and p["id"] == "pomme":
			case_pomme = k
	sac.cliquer(FenetreInventaire.BAS, case_pomme)                     # Donne la pomme.
	egal(Faim.faim_sept, 50.0 + Faim.apport("pomme"), "La faim de Sept remonte après le repas")
	egal(Sac.compter("pomme"), 0, "La pomme donnée est retirée du sac")
	verifier(monde.dialogue.ouverte, "Sept remercie le héros")
	monde.dialogue.fermer()
	verifier(not sept.en_discussion, "Après la discussion, Sept n'est plus bloquée")
	Horloge.heure = sauve[0]
	Horloge.jour = sauve[1]
	Horloge.en_pause = sauve[2]
	_raz()


# 5. Le petit cadre parchemin dans le bac à sable affiche les deux jauges et suit l'horloge.
func test_cadre_parchemin_et_horloge() -> void:
	_raz()
	var sauve := [Horloge.heure, Horloge.jour, Horloge.en_pause]
	Horloge.en_pause = false
	Horloge.regler(10.0)
	var monde := Monde.new()
	lanceur.add_child(monde)
	monde.demarrer(BAC, Vector2i(1, 11), Vector2i.RIGHT, HEROS)
	var bac := monde.zone
	verifier(AideEssai.est_bac_a_sable(bac), "Le bac à sable faim est reconnu comme bac à sable")
	var cadre = bac.get("cadre_faim")
	verifier(cadre != null and cadre.visible, "Le cadre parchemin des jauges de faim est visible")
	if cadre:
		egal(cadre.valeur_heros.text, "100/100", "Le cadre affiche 100/100 pour le héros au départ")
		egal(cadre.valeur_sept.text, "100/100", "Le cadre affiche 100/100 pour Sept au départ")
		Horloge.avancer(2.0)                                           # +2 heures du jeu (comme F12) :
		await arbre().process_frame
		verifier(Faim.faim_heros < 100.0, "Le bac à sable fait baisser la faim avec Horloge")
		cadre._maj()
		egal(cadre.valeur_heros.text, "%d/100" % Faim.afficher_valeur(Faim.faim_heros), "Le cadre met à jour la jauge du héros")
		egal(cadre.valeur_sept.text, "%d/100" % Faim.afficher_valeur(Faim.faim_sept), "Le cadre met à jour la jauge de Sept")
		Faim.faim_heros = 0.0
		cadre._maj()
		verifier(cadre.alerte.visible, "L'alerte d'épuisement s'affiche quand la faim est à 0")
	Horloge.heure = sauve[0]
	Horloge.jour = sauve[1]
	Horloge.en_pause = sauve[2]
	_raz()


# 6. Le bac à sable est relié au village d'essai (aller + retour à gauche + météo + ombres + arrivées libres).
func test_relie_au_village_essai() -> void:
	var village := load(VillageEssai.CHEMIN).instantiate() as VillageEssai
	lanceur.add_child(village)
	var sortie := village.get_node_or_null("VersFaim") as Sortie
	verifier(sortie != null and sortie.zone_cible == BAC, "Le village d'essai a une sortie « VersFaim » vers le bac à sable")
	verifier(village.est_libre(VillageEssai.RETOUR_FAIM), "La case de retour depuis Faim est libre dans le village")
	if sortie:
		var pres := sortie.cases.grow(1).has_point(VillageEssai.RETOUR_FAIM) and not sortie.contient(VillageEssai.RETOUR_FAIM)
		verifier(pres, "La case de retour est juste à côté de la sortie (pas dessus)")
	verifier(VillageEssai.NOM_FAIM in village.texte_accueil(), "Le panneau d'accueil cite le bac à sable Faim")
	village.free()

	var bac := load(BAC).instantiate() as Zone
	lanceur.add_child(bac)
	var retour := bac.get_node_or_null("VersVillageEssai") as Sortie
	verifier(retour != null, "Le bac à sable a une sortie de retour « VersVillageEssai »")
	if retour:
		egal(retour.zone_cible, VillageEssai.CHEMIN, "La sortie de retour mène au village d'essai")
		egal(retour.case_arrivee, VillageEssai.RETOUR_FAIM, "La sortie de retour arrive à la bonne case")
		egal(retour.cases.position.x, 0, "La sortie de retour est au bord gauche du bac à sable")
	verifier(bac.est_libre(Vector2i(1, 11)) and bac.est_libre(Vector2i(2, 11)), "L'arrivée dans le bac est libre")
	verifier(bac.meteo == "village" and bac.get_node_or_null("Meteo") != null, "La météo est active dans le bac à sable")
	verifier(bac.get_node_or_null("Ombres") != null, "Les ombres sont actives dans le bac à sable")
	bac.free()
