# test_equipement.gd : ce que le héros porte (8 emplacements), équiper / retirer depuis le sac, bonus en combat, sauvegarde.
extends TestBase

var _avant := {}   # Le sac (et l'équipement) d'avant le test, remis à la fin.


func _preparer() -> void:
	_avant = Sac.vers_donnees()                                 # On garde le vrai sac...
	Sac.reinitialiser()                                         # ... et on part d'un sac vide, rien sur le héros.


func _remettre() -> void:
	Sac.depuis_donnees(_avant)                                  # Tout comme avant.


# Chaque objet qui se porte a un emplacement qui existe, une icône, et reste seul dans sa case.
func test_fiches_des_equipements() -> void:
	for id in CatalogueObjets.OBJETS:
		var place := Equipement.emplacement_de(id)
		if place == "":
			continue
		verifier(place in Equipement.EMPLACEMENTS, "%s : emplacement inconnu « %s »" % [id, place])
		verifier(CatalogueObjets.icone(id) != null, "%s : pas d'icône" % id)
		egal(CatalogueObjets.max_pile(id), 1, "%s : un équipement doit être seul dans sa case" % id)
	for id in ["epee_bois", "tunique", "pantalon", "bottes", "casque_cuir", "armure_cuir"]:   # Les objets décidés le 08/12.
		verifier(Equipement.emplacement_de(id) != "", "%s ne se porte pas" % id)


# Équiper : l'objet quitte le sac ; ce qui était porté à sa place y retourne ; retirer le range dans le sac.
func test_equiper_echanger_retirer() -> void:
	_preparer()
	Sac.ajouter("tunique")
	Sac.ajouter("armure_cuir")
	verifier(Equipement.equiper("tunique"), "La tunique ne s'équipe pas")
	egal(Equipement.porte("corps"), "tunique", "La tunique n'est pas sur le corps")
	egal(Sac.compter("tunique"), 0, "La tunique est encore dans le sac")
	verifier(Equipement.equiper("armure_cuir"), "L'armure ne remplace pas la tunique")
	egal(Equipement.porte("corps"), "armure_cuir", "L'armure n'est pas sur le corps")
	egal(Sac.compter("tunique"), 1, "La tunique n'est pas retournée dans le sac")
	verifier(not Equipement.equiper("pomme"), "Une pomme s'équipe")
	verifier(not Equipement.equiper("casque_cuir"), "On équipe un casque qui n'est pas dans le sac")
	verifier(Equipement.retirer("corps"), "L'armure ne se retire pas")
	egal(Equipement.porte("corps"), "", "L'armure est encore portée")
	egal(Sac.compter("armure_cuir"), 1, "L'armure n'est pas revenue dans le sac")
	verifier(not Equipement.accepte(Equipement.case_de("tete"), "bottes"), "Des bottes vont sur la tête")
	_remettre()


# Sac plein : on ne peut pas retirer (l'objet resterait sans place) ; un échange reste possible (une place se libère).
func test_sac_plein() -> void:
	_preparer()
	Sac.ajouter("casque_cuir")
	Equipement.equiper("casque_cuir")
	for i in Sac.contenu.taille():                              # Le sac rempli de cailloux... de pommes.
		Sac.contenu.mettre(i, Inventaire.pile("pomme", CatalogueObjets.max_pile("pomme")))
	verifier(not Equipement.retirer("tete"), "Le casque se retire alors que le sac est plein (il serait perdu)")
	egal(Equipement.porte("tete"), "casque_cuir", "Le casque a disparu")
	_remettre()


# Les bonus comptent en combat ; un bouclier (bonus « parade ») fait bloquer plus en Parade.
func test_bonus_en_combat() -> void:
	_preparer()
	var nu := Progression.combattant()
	Sac.ajouter("epee_bois")
	Sac.ajouter("armure_cuir")
	Equipement.equiper("epee_bois")
	Equipement.equiper("armure_cuir")
	var equipe := Progression.combattant()
	egal(equipe.force, nu.force + 2, "L'épée en bois ne donne pas Force +2")
	egal(equipe.defense, nu.defense + 2, "L'armure de cuir ne donne pas Défense +2")
	egal(equipe.armure, nu.armure + 2, "L'armure de cuir ne donne pas Armure +2")
	verifier("Force +2" in CatalogueObjets.effets("epee_bois"), "La fiche de l'épée ne montre pas son bonus")
	_remettre()
	var loup := Combattant.ennemi("loup")                       # La Parade : 50 % de base, plus avec un bouclier.
	var a := loup.attaques[0]
	var cible := Progression.combattant()
	cible.en_defense = true
	var sans: int = EcranCombat.calculer_degats(loup, cible, a, {"variation": 1.0, "critique": 100, "precision": 1})["degats"]
	cible.parade = 25
	var avec: int = EcranCombat.calculer_degats(loup, cible, a, {"variation": 1.0, "critique": 100, "precision": 1})["degats"]
	verifier(avec < sans, "Un bouclier (parade +25) ne fait pas bloquer plus (%d puis %d)" % [sans, avec])


# La sauvegarde garde ce qui est porté ; une vieille partie (sans équipement) ne casse rien.
func test_sauvegarde() -> void:
	_preparer()
	Sac.ajouter("bottes")
	Equipement.equiper("bottes")
	var d := Sac.vers_donnees()
	Sac.reinitialiser()
	egal(Equipement.porte("pieds"), "", "reinitialiser() ne retire pas l'équipement")
	Sac.depuis_donnees(d)
	egal(Equipement.porte("pieds"), "bottes", "Les bottes portées sont perdues à la sauvegarde")
	d.erase("equipement")                                       # Une partie d'avant l'équipement :
	Sac.depuis_donnees(d)
	egal(Equipement.cases.taille(), Equipement.EMPLACEMENTS.size(), "Une vieille partie casse les emplacements")
	_remettre()


# Le sac grandit (décision du 08/12) : une sacoche donne 18 cases, un grand sac 30 ; jamais plus petit ; gardé à la sauvegarde.
func test_sac_qui_grandit() -> void:
	_preparer()
	egal(Sac.contenu.taille(), Sac.TAILLE_BESACE, "La besace du début n'a pas 12 cases")
	Sac.ajouter("grand_sac")
	Sac.ajouter("sacoche")
	Sac.utiliser_sac("grand_sac")
	egal(Sac.contenu.taille(), 30, "Le grand sac ne donne pas 30 cases")
	egal(Sac.compter("grand_sac"), 0, "Le grand sac utilisé est encore dans le sac")
	Sac.utiliser_sac("sacoche")
	egal(Sac.contenu.taille(), 30, "Une sacoche (18) a rapetissé le sac")
	egal(Sac.compter("sacoche"), 1, "La sacoche inutile a disparu")
	var d := Sac.vers_donnees()
	Sac.reinitialiser()
	Sac.depuis_donnees(d)
	egal(Sac.contenu.taille(), 30, "La taille du sac est perdue à la sauvegarde")
	_remettre()
