# test_points_compagnons.gd : teste les points de stats des compagnons (automatique, manuel,
# réinitialisation, bonus de PV par l'Endurance, sauvegarde/chargement et cas limites).

extends TestBase

const DOSSIER_LYSA := "res://assets/graphismes/lpc/personnages/pnj/lysa/standard"


# Remet à neuf l'état global avant chaque test.
func _raz() -> void:
	Progression.reinitialiser()                                        # Remet héros et compagnons à zéro.
	EtatHeros.reinitialiser()                                          # Remet la vie du héros à zéro.
	Equipement.reinitialiser()                                         # Retire tout équipement pour tester les stats pures.
	Equipe.reinitialiser()                                             # Efface l'état des compagnons sur la carte.


# 1. Au niveau 1, rien ne change pour Lysa, Sept et Jin.
func test_niveau_1_inchange() -> void:
	_raz()
	var attendus := {                                                  # Chiffres d'origine des trois fiches.
		"Lysa": [7, 10, 6, 8, 60],
		"Sept": [3, 6, 4, 7, 38],
		"Jin": [9, 9, 6, 5, 56],
	}
	for nom in attendus:                                               # Vérifie chaque compagnon au niveau 1 :
		var a: Array = attendus[nom]
		egal(Progression.points_gagnes_de(nom), 0, "%s niveau 1 : 0 point gagné" % nom)
		egal(Progression.points_de(nom), 0, "%s niveau 1 : 0 point restant" % nom)
		var c := DonneesCompagnons.creer(nom)                          # Crée le combattant de combat.
		verifier(c != null, "%s doit être créé" % nom)
		egal(c.force, a[0], "%s niveau 1 : Force inchangée" % nom)
		egal(c.vitesse, a[1], "%s niveau 1 : Agilité inchangée" % nom)
		egal(c.defense, a[2], "%s niveau 1 : Endurance inchangée" % nom)
		egal(c.esprit, a[3], "%s niveau 1 : Esprit inchangé" % nom)
		egal(c.pv_max, a[4], "%s niveau 1 : PV max inchangés" % nom)


# 2. En automatique, Lysa niveau 2 gagne +2 Agilité et +1 Esprit ; les noms inconnus ne plantent pas.
func test_auto_niveau_2_et_inconnu() -> void:
	_raz()
	Progression.progres("Lysa", 20)                                    # 20 XP : Lysa passe niveau 2.
	egal(Progression.compagnon("Lysa")["niveau"], 2, "Lysa est niveau 2")
	egal(Progression.points_gagnes_de("Lysa"), 3, "Lysa a gagné 3 points")
	egal(Progression.points_de("Lysa"), 0, "Les 3 points sont placés automatiquement")
	egal(Progression.valeur_de("Lysa", "force"), 7, "Force inchangée")
	egal(Progression.valeur_de("Lysa", "agilite"), 12, "Agilité +2 (10 -> 12)")
	egal(Progression.valeur_de("Lysa", "endurance"), 6, "Endurance inchangée")
	egal(Progression.valeur_de("Lysa", "esprit"), 9, "Esprit +1 (8 -> 9)")
	var lysa := DonneesCompagnons.creer("Lysa")                        # Vérifie sur le Combattant créé.
	egal(lysa.vitesse, 12, "Combattant Lysa : vitesse = 12")
	egal(lysa.esprit, 9, "Combattant Lysa : esprit = 9")
	egal(lysa.pm_max, 18, "Combattant Lysa : PM max = 18")
	egal(Progression.points_gagnes_de("Inconnu"), 0, "Nom inconnu : 0 point gagné sans planter")
	egal(Progression.points_de("Inconnu"), 0, "Nom inconnu : 0 point restant sans planter")
	verifier(not Progression.repartir_de("Inconnu", {"force": 1}), "Nom inconnu : repartir_de refusé sans planter")
	Progression.placer_auto("Inconnu")                                 # Ne doit pas planter.
	Progression.regler_auto("Inconnu", false)                          # Ne doit pas planter.
	Progression.reinitialiser_points("Inconnu")                        # Ne doit pas planter.


# 3. Mode manuel, refus des répartitions invalides, puis retour en automatique.
func test_manuel_et_retour_auto() -> void:
	_raz()
	Progression.regler_auto("Lysa", false)                             # Passe Lysa en répartition manuelle.
	Progression.progres("Lysa", 20)                                    # Passe niveau 2 (+3 points).
	egal(Progression.points_de("Lysa"), 3, "À la main : 3 points restants")
	egal(Progression.valeur_de("Lysa", "agilite"), 10, "À la main : rien n'est placé tout seul")
	verifier(not Progression.repartir_de("Lysa", {"force": 4}), "Refus si trop de points demandés")
	verifier(not Progression.repartir_de("Lysa", {"charisme": 1}), "Refus si stat inconnue")
	verifier(not Progression.repartir_de("Lysa", {"force": -1}), "Refus si nombre négatif")
	verifier(Progression.repartir_de("Lysa", {"force": 1}), "Accepte 1 point en Force")
	egal(Progression.points_de("Lysa"), 2, "Il reste 2 points après en avoir placé 1")
	egal(Progression.valeur_de("Lysa", "force"), 8, "Force passe à 8")
	Progression.regler_auto("Lysa", true)                              # Repasse en automatique :
	egal(Progression.valeur_de("Lysa", "force"), 8, "Le point déjà placé en Force reste")
	egal(Progression.valeur_de("Lysa", "agilite"), 11, "Les 2 points restants suivent le style (rang 1 : Agilité)")
	egal(Progression.valeur_de("Lysa", "esprit"), 9, "Les 2 points restants suivent le style (rang 2 : Esprit)")
	egal(Progression.points_de("Lysa"), 0, "Plus aucun point restant après retour en auto")


# 4. Réinitialisation des points en mode automatique et en mode manuel.
func test_reinitialiser_dans_les_deux_reglages() -> void:
	_raz()
	Progression.regler_auto("Lysa", false)                             # Mode manuel.
	Progression.progres("Lysa", 20)                                    # Niveau 2.
	verifier(Progression.repartir_de("Lysa", {"force": 2, "endurance": 1}), "Place 3 points à la main")
	Progression.reinitialiser_points("Lysa")                           # Réinitialise en manuel :
	egal(Progression.valeur_de("Lysa", "force"), 7, "En manuel : Force revient à la fiche")
	egal(Progression.valeur_de("Lysa", "endurance"), 6, "En manuel : Endurance revient à la fiche")
	egal(Progression.points_de("Lysa"), 3, "En manuel : les 3 points sont à replacer")
	Progression.regler_auto("Lysa", true)                              # Passe en auto (place +2 Agi, +1 Esp).
	Progression.reinitialiser_points("Lysa")                           # Réinitialise en automatique :
	egal(Progression.valeur_de("Lysa", "agilite"), 12, "En auto : Agilité replacée selon le style")
	egal(Progression.valeur_de("Lysa", "esprit"), 9, "En auto : Esprit replacé selon le style")
	egal(Progression.points_de("Lysa"), 0, "En auto : 0 point restant après réinitialisation")


# 5. Endurance +3 donne +10 PV en combat et sur la carte (vie gagnée pleine, bornée après réinitialisation).
func test_endurance_et_pv_compagnon() -> void:
	_raz()
	var z := creer_zone(10, 10)                                        # Petite zone pour poser le compagnon.
	var lysa_carte := Compagnon.new()                                  # Compagnon sur la carte.
	lysa_carte.nom_compagnon = "Lysa"
	ajouter(z, lysa_carte, Vector2i(3, 3), DOSSIER_LYSA)
	egal(lysa_carte.pv_max, 60, "Carte : PV max initiaux = 60")
	egal(lysa_carte.pv, 60, "Carte : PV initiaux = 60")
	Progression.regler_auto("Lysa", false)                             # Passe en manuel.
	Progression.progres("Lysa", 20)                                    # Niveau 2 (+3 points).
	verifier(Progression.repartir_de("Lysa", {"endurance": 3}), "+3 Endurance sur Lysa")
	var lysa_combat := DonneesCompagnons.creer("Lysa")                 # Vérifie en combat :
	egal(lysa_combat.pv_max, 70, "Combat : Endurance +3 donne +10 PV max (60 -> 70)")
	lysa_carte.actualiser_pv_max()                                     # Met à jour le compagnon sur la carte :
	egal(lysa_carte.pv_max, 70, "Carte : Endurance +3 donne +10 PV max")
	egal(lysa_carte.pv, 70, "Carte : la vie gagnée arrive pleine (70/70)")
	Progression.reinitialiser_points("Lysa")                           # Réinitialise l'Endurance :
	lysa_carte.actualiser_pv_max()
	egal(lysa_carte.pv_max, 60, "Carte : PV max revient à 60 après réinitialisation")
	verifier(lysa_carte.pv <= lysa_carte.pv_max, "Carte : PV ne dépasse jamais pv_max après réinitialisation")


# 6. Sauvegarde, chargement, vieille sauvegarde, fichier abîmé, et isolation du héros.
func test_sauvegarde_et_heros_intact() -> void:
	_raz()
	var heros_pv_avant := EtatHeros.pv_max()                           # État initial du héros.
	Progression.regler_auto("Lysa", false)                             # Lysa en manuel avec 2 points placés.
	Progression.progres("Lysa", 20)
	verifier(Progression.repartir_de("Lysa", {"force": 2}), "Place 2 points en Force")
	var donnees := Progression.vers_donnees()                          # Sauvegarde.
	_raz()
	Progression.depuis_donnees(donnees)                                # Chargement.
	egal(Progression.compagnon("Lysa")["auto"], false, "Chargement : mode manuel conservé")
	egal(Progression.valeur_de("Lysa", "force"), 9, "Chargement : points répartis conservés")
	egal(Progression.points_de("Lysa"), 1, "Chargement : points restants recalculés (1)")

	# Vieille sauvegarde (sans "auto" ni "repartis") : passe en auto et place selon le style.
	_raz()
	Progression.depuis_donnees({"compagnons": {"Lysa": {"niveau": 2, "xp": 5}}})
	egal(Progression.compagnon("Lysa")["auto"], true, "Vieille sauvegarde : auto = true")
	egal(Progression.valeur_de("Lysa", "agilite"), 12, "Vieille sauvegarde : Agilité placée selon le style")
	egal(Progression.valeur_de("Lysa", "esprit"), 9, "Vieille sauvegarde : Esprit placé selon le style")

	# Fichier abîmé (total de points supérieur au maximum du niveau) : réinitialise.
	_raz()
	Progression.depuis_donnees({
		"compagnons": {
			"Lysa": {"niveau": 2, "xp": 0, "auto": false, "repartis": {"force": 10, "agilite": 0, "endurance": 0, "esprit": 0}},
		},
	})
	egal(Progression.valeur_de("Lysa", "force"), 7, "Fichier abîmé : points réinitialisés")
	egal(Progression.points_de("Lysa"), 3, "Fichier abîmé : les 3 points redeviennent disponibles")

	# Le héros n'a jamais été modifié par toutes ces opérations sur Lysa.
	egal(Progression.niveau, 1, "Le niveau du héros n'a pas bougé")
	egal(Progression.points, 0, "Les points du héros n'ont pas bougé")
	egal(Progression.valeur("force"), 5, "La Force du héros n'a pas bougé")
	egal(EtatHeros.pv_max(), heros_pv_avant, "La vie max du héros n'a pas bougé")
