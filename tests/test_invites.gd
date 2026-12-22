# test_invites.gd : teste les compagnons invités (niveau donné par l'histoire, sans XP),
# le passage à permanent, la sauvegarde / rechargement, la vieille sauvegarde et les données abîmées.

extends TestBase


# Remet à neuf Equipe, Progression, Sac et Dialogues avant et après chaque test.
func _raz() -> void:
	Progression.reinitialiser()                                        # Remet héros et compagnons à zéro.
	EtatHeros.reinitialiser()                                          # Remet la vie et les pièces à zéro.
	Equipement.reinitialiser()                                         # Retire tout équipement.
	Sac.reinitialiser()                                                # Vide le sac et réinitialise Equipe.
	Dialogues.reinitialiser()                                          # Efface les drapeaux et dialogues vus.


# 1. Invité : prend le niveau de l'histoire, 0 XP, points automatiques placés ; nom inconnu ignoré.
func test_invite_niveau_et_points_places() -> void:
	_raz()
	Equipe.inviter("Inconnu", 5)                                       # Nom inconnu : rien, sans planter.
	verifier(not Equipe.est_invite("Inconnu"), "Nom inconnu n'est pas inscrit comme invité")
	Equipe.inviter("Jin", 3)                                           # Jin est invité au niveau 3.
	verifier(Equipe.est_invite("Jin"), "Jin est bien invité")
	var c := Progression.compagnon("Jin")
	egal(c["niveau"], 3, "Jin invité prend le niveau 3 de l'histoire")
	egal(c["xp"], 0, "Jin invité commence avec 0 XP")
	egal(Progression.points_gagnes_de("Jin"), 6, "Jin niveau 3 a 6 points au total")
	egal(Progression.points_de("Jin"), 0, "Les 6 points de Jin invité sont placés automatiquement")
	var jin := DonneesCompagnons.creer("Jin")                          # Vérifie que les stats placées sont actives.
	verifier(jin.force > 9 or jin.vitesse > 9, "Les points de Jin invité augmentent ses stats de combat")
	_raz()


# 2. Invité : pas d'XP ni de montée de niveau même après 500 XP ; le héros et Lysa ne changent pas.
func test_invite_pas_dxp_et_heros_lysa_normaux() -> void:
	_raz()
	Equipe.inviter("Jin", 3)                                           # Jin invité niveau 3.
	var r := Progression.progres("Jin", 500)                           # 500 XP reçus : aucun effet sur un invité.
	egal(r.get("invite", false), true, "progres() signale que Jin est invité")
	egal(r["niveau_avant"], 3, "Niveau avant = 3")
	egal(r["niveau"], 3, "Niveau après = 3 (inchangé)")
	egal(r["xp_avant"], 0, "XP avant = 0")
	egal(r["xp"], 0, "XP après = 0 (inchangé)")
	egal(Progression.compagnon("Jin")["niveau"], 3, "Progression garde Jin au niveau 3")
	egal(Progression.compagnon("Jin")["xp"], 0, "Progression garde Jin à 0 XP")
	var h := Progression.progres("", 50)                               # Le héros gagne normalement son XP.
	verifier(not h.has("invite"), "Le héros n'est pas marqué invité")
	egal(h["niveau"], 2, "Le héros passe niveau 2 avec 50 XP")
	var l := Progression.progres("Lysa", 20)                           # Lysa (permanente) gagne normalement son XP.
	verifier(not l.has("invite"), "Lysa n'est pas marquée invitée")
	egal(l["niveau"], 2, "Lysa passe niveau 2 avec 20 XP")
	_raz()


# 3. Devenir permanent : garde son niveau et ses points, puis gagne de l'XP normalement.
func test_devenir_permanent_garde_niveau_et_gagne_xp() -> void:
	_raz()
	Equipe.inviter("Jin", 3)                                           # Jin invité niveau 3 (6 points placés).
	var force_avant := Progression.valeur_de("Jin", "force")
	var agilite_avant := Progression.valeur_de("Jin", "agilite")
	Equipe.devenir_permanent("Jin")                                    # Jin devient permanent.
	verifier(not Equipe.est_invite("Jin"), "Jin n'est plus invité")
	egal(Progression.compagnon("Jin")["niveau"], 3, "Jin garde son niveau 3")
	egal(Progression.valeur_de("Jin", "force"), force_avant, "Jin garde sa Force")
	egal(Progression.valeur_de("Jin", "agilite"), agilite_avant, "Jin garde son Agilité")
	var r := Progression.progres("Jin", 90)                            # Marche 3 -> 4 = 90 XP.
	verifier(not r.has("invite"), "Jin permanent n'a plus la clé invite")
	egal(r["niveau"], 4, "Jin permanent passe niveau 4 avec 90 XP")
	egal(Progression.points_de("Jin"), 0, "Les 3 nouveaux points du niveau 4 sont placés")
	_raz()


# 4. Sauvegarde, rechargement, vieille sauvegarde sans clé « invites » et données abîmées.
func test_sauvegarde_vieille_et_abimee() -> void:
	_raz()
	Equipe.inviter("Jin", 3)                                           # Jin invité niveau 3.
	var donnees_sac := Sac.vers_donnees()                              # Sauve les données du sac / équipe.
	var donnees_prog := Progression.vers_donnees()                     # Sauve la progression.
	verifier(donnees_sac.has("invites"), "vers_donnees() inclut la clé invites")
	egal(donnees_sac["invites"].get("Jin", 0), 3, "Jin niveau 3 est sauvé dans invites")
	_raz()                                                             # Simule une nouvelle session vide.
	Progression.depuis_donnees(donnees_prog)                           # Recharge la progression...
	Sac.depuis_donnees(donnees_sac)                                    # ... et les données du sac / équipe.
	verifier(Equipe.est_invite("Jin"), "Après chargement, Jin est toujours invité")
	egal(Equipe.invites.get("Jin", 0), 3, "Après chargement, le niveau d'histoire de Jin est 3")
	egal(Progression.progres("Jin", 500)["niveau"], 3, "Après chargement, Jin invité ne gagne toujours pas d'XP")

	var vieille := donnees_sac.duplicate(true)                         # Vieille sauvegarde :
	vieille.erase("invites")                                           # sans la clé invites.
	Sac.depuis_donnees(vieille)
	egal(Equipe.invites, {}, "Vieille sauvegarde sans clé invites : aucun invité")

	var abimee := donnees_sac.duplicate(true)                          # Données abîmées (type invalide).
	abimee["invites"] = "pas_un_dictionnaire"
	Sac.depuis_donnees(abimee)
	egal(Equipe.invites, {}, "Données abîmées (non-dictionnaire) : ignorées")

	var entree_abimee := donnees_sac.duplicate(true)                   # Entrées invalides mélangées.
	entree_abimee["invites"] = {"Inconnu": 3, "Jin": "trois", "Lysa": -2, "Sept": 2}
	Sac.depuis_donnees(entree_abimee)
	verifier(not Equipe.est_invite("Inconnu") and not Equipe.est_invite("Jin") and not Equipe.est_invite("Lysa"),
		"Entrées abîmées ou inconnues ignorées")
	egal(Equipe.invites.get("Sept", 0), 2, "Entrée valide conservée malgré les entrées abîmées")
	_raz()


# 5. Bac à sable compagnons : Jin invité niveau 3 par défaut, bascule permanent / invité avec drapeau.
func test_bac_a_sable_jin_invite_et_bascule() -> void:
	_raz()
	var bac: Node = load("res://jeu/essai/bac_a_sable_compagnons.tscn").instantiate()
	arbre().root.add_child(bac)
	await arbre().process_frame
	verifier(Equipe.est_invite("Jin"), "Dans le bac à sable, Jin est invité au départ")
	egal(Progression.compagnon("Jin")["niveau"], 3, "Dans le bac à sable, Jin est niveau 3")
	var msg1: String = bac.essai(4)                                    # Essai 4 : Jin devient permanent.
	verifier("permanent" in msg1, "essai(4) passe Jin en permanent")
	verifier(not Equipe.est_invite("Jin"), "Jin n'est plus invité après essai(4)")
	verifier(Dialogues.drapeaux.get("jin_permanent", false), "Le drapeau jin_permanent est levé pour la sauvegarde")
	var msg2: String = bac.essai(4)                                    # Essai 4 encore : Jin redevient invité.
	verifier("redevient invité" in msg2, "essai(4) refait passer Jin en invité")
	verifier(Equipe.est_invite("Jin"), "Jin est de nouveau invité")
	bac.queue_free()
	await arbre().process_frame
	_raz()
