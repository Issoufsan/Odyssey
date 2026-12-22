# equipe.gd : l'ÉQUIPE : le héros et les compagnons présents sur la carte, et son CHEF (choisi dans le grand menu, onglet Héros, touche F).
# Une personne est désignée par son nom : "" = le héros, "Lysa" = Lysa.
# Le chef agit en premier au début des combats ; ensuite l'Agilité décide (décision du 08/12). Plus tard, il marchera devant.
# Sauvegarde : le chef et l'état des compagnons (vie, « Attends ici ») sont rangés avec le sac (sac.gd).
class_name Equipe    # Utilisable partout sous le nom « Equipe ».
extends RefCounted   # De simples données.

const TAILLE := 3    # Le héros et 2 compagnons au plus.

static var chef := ""   # Le chef ("" = le héros).
static var etats := {}  # Ce qu'on retient de chaque compagnon : {"Lysa": {"pv", "attend", "carte", "case", "lieu", "voyage"}}.
static var invites := {}   # Les compagnons invités (de passage) : {"Jin": 3} = nom -> niveau donné par l'histoire.


# Début d'une partie : le héros est le chef.
static func reinitialiser() -> void:
	chef = ""
	etats = {}
	invites = {}                                             # Aucun invité au début d'une partie.


# Vrai si ce compagnon est actuellement un invité (niveau fixe donné par l'histoire, sans XP).
static func est_invite(nom_comp: String) -> bool:
	return invites.has(nom_comp)


# Inscrit un compagnon comme invité au niveau de l'histoire (0 XP, points automatiques replacés selon son style).
static func inviter(nom_comp: String, niveau_histoire: int) -> void:
	if not DonneesCompagnons.FICHES.has(nom_comp):           # Nom inconnu : rien, sans planter.
		return
	var niv := maxi(1, niveau_histoire)                      # Un invité a au moins le niveau 1.
	invites[nom_comp] = niv                                  # Inscrit le compagnon dans la liste des invités.
	var c := Progression.compagnon(nom_comp)                 # Crée ou récupère sa fiche de progression.
	c["niveau"] = niv                                        # Prend le niveau donné par l'histoire.
	c["xp"] = 0                                              # Un invité commence sans XP.
	c["auto"] = true                                         # Ses points sont placés automatiquement.
	Progression.reinitialiser_points(nom_comp)               # Replace tous ses points selon son style.


# Fait devenir permanent un invité : il garde son niveau et ses points, et gagne de l'XP à partir de là.
static func devenir_permanent(nom_comp: String) -> void:
	invites.erase(nom_comp)                                  # Retire le statut d'invité sans toucher à sa progression.


# Retient la vie d'un compagnon et s'il attend (et où) : il les retrouve en changeant de carte ou en rechargeant la partie.
static func retenir(c: Compagnon) -> void:
	var ici := c.case_visee if c.en_mouvement else c.case   # Sa case (celle où il arrive, s'il fait un pas).
	var ancien: Dictionary = etats.get(c.nom_compagnon, {})   # Garde les champs existants (lieu, voyage, maison).
	var lieu_actuel := str(ancien.get("lieu", ""))           # Lieu de rendez-vous éventuel.
	var voyage_actuel := bool(ancien.get("voyage", false))   # Vrai s'il suit le héros de carte en carte.
	var carte_maison := c.carte_maison if c.carte_maison != "" else str(ancien.get("carte_maison", ""))   # Carte d'origine (essai).
	var case_m: Array = [c.case_maison.x, c.case_maison.y] if c.carte_maison != "" else ancien.get("case_maison", [0, 0])   # Case d'origine (essai).
	etats[c.nom_compagnon] = {
		"pv": c.pv,
		"attend": c.en_attente,
		"carte": c.zone.scene_file_path if c.zone else "",
		"case": [ici.x, ici.y],
		"lieu": lieu_actuel,
		"voyage": voyage_actuel,
		"carte_maison": carte_maison,
		"case_maison": case_m,
	}


# Envoie un compagnon attendre sur une autre carte (« Attends-moi à… »).
static func envoyer(c: Compagnon, lieu: String) -> void:
	if c == null or not Decouvertes.LIEUX.has(lieu):         # Lieu inconnu : rien à faire.
		return
	var info: Dictionary = Decouvertes.LIEUX[lieu]           # Données du lieu choisi.
	var scene := str(info.get("scene", ""))                  # Chemin de sa carte.
	if scene == "":                                          # Lieu sans carte jouable : on ignore.
		return
	var attente: Vector2i = info.get("attente", Vector2i.ZERO)   # Case d'attente prévue dans ce lieu.
	retenir(c)                                               # Met à jour pv et infos de maison.
	etats[c.nom_compagnon]["attend"] = true                  # Il attend sur place.
	etats[c.nom_compagnon]["carte"] = scene                  # Carte de destination.
	etats[c.nom_compagnon]["case"] = [attente.x, attente.y]  # Case de rendez-vous.
	etats[c.nom_compagnon]["lieu"] = lieu                    # Identifiant du lieu de rendez-vous.
	etats[c.nom_compagnon]["voyage"] = false                 # Il n'est plus en train de suivre.


# Renvoie un compagnon chez lui (« Rentre »).
# Son lieu à lui n'est pas encore décidé dans l'histoire : pour l'essai, c'est la carte et la case où il a été posé au départ (carte_maison et case_maison).
static func renvoyer(c: Compagnon) -> void:
	if c == null:                                            # Sécurité si aucun compagnon.
		return
	retenir(c)                                               # Met à jour pv et infos de maison.
	var d: Dictionary = etats[c.nom_compagnon]               # État mémorisé du compagnon.
	var carte_m := c.carte_maison if c.carte_maison != "" else str(d.get("carte_maison", ""))   # Carte maison.
	var case_m: Array = [c.case_maison.x, c.case_maison.y] if c.carte_maison != "" else d.get("case_maison", [0, 0])   # Case maison.
	d["attend"] = true                                       # Il attend chez lui.
	d["carte"] = carte_m                                     # Carte de départ.
	d["case"] = case_m                                       # Case de départ.
	d["lieu"] = "maison"                                     # Marqueur de rendez-vous chez lui.
	d["voyage"] = false                                      # Ne suit plus le héros.


# Pose sur la carte les compagnons qui y attendent un rendez-vous et ceux qui voyagent avec le héros.
static func poser_sur(zone: Zone) -> void:
	if zone == null:                                         # Sans carte : rien à poser.
		return
	var chemin := zone.scene_file_path                       # Chemin de la carte actuelle.
	var heros := zone.get_tree().get_first_node_in_group("heros") as Heros if zone.is_inside_tree() else null   # Le héros sur la carte.
	for nom_comp in etats.keys():                            # Parcourt tous les compagnons mémorisés.
		if not DonneesCompagnons.FICHES.has(nom_comp):       # Ignore un compagnon inconnu.
			continue
		if _deja_present(zone, nom_comp):                    # Évite les doublons sur la carte.
			continue
		var d: Dictionary = etats[nom_comp]                  # État sauvegardé du compagnon.
		var lieu := str(d.get("lieu", ""))                   # Lieu de rendez-vous éventuel.
		var voyage := bool(d.get("voyage", false))           # Vrai s'il suit le héros de carte en carte.
		var attendu_ici := lieu != "" and str(d.get("carte", "")) == chemin   # Attend un rendez-vous ici.
		if not attendu_ici and not voyage:                   # Ni attendu ici ni en voyage : ne pas le créer.
			continue
		var c := Compagnon.new()                             # Crée le compagnon sur la carte.
		c.name = nom_comp                                    # Nom du nœud.
		c.nom_compagnon = nom_comp                           # Identifiant du compagnon.
		c.nom_affiche = nom_comp                             # Nom affiché.
		c.dossier_apparence = str(DonneesCompagnons.FICHES[nom_comp]["dossier"])   # Planches LPC.
		c.regard = Vector2i.DOWN                             # Regard par défaut.
		var coords: Array = d.get("case", [0, 0])            # Case mémorisée (attente ou ancienne case).
		var cible := Vector2i(int(coords[0]), int(coords[1]))   # Case visée par défaut.
		if voyage and heros != null:                         # En voyage : près du héros.
			cible = heros.case - heros.regard                # Juste derrière le héros.
		var libre := Horaire.case_libre_pres_de(zone, cible, c)   # Cherche une case libre autour.
		c.position = Vector2(libre) * Personnage.TAILLE_CASE # Positionne avant l'ajout à l'arbre.
		zone.add_child(c)                                    # Ajoute le compagnon à la carte.


# Vrai si ce compagnon est déjà présent dans la carte.
static func _deja_present(zone: Node, nom_comp: String) -> bool:
	for enfant in zone.get_children():                       # Parcourt les enfants de la zone.
		if enfant is Compagnon and enfant.nom_compagnon == nom_comp:
			return true                                      # Déjà posé ici.
	return false


# Les compagnons présents sur cette carte (2 au plus), connus de DonneesCompagnons.
static func compagnons(zone: Node) -> Array:
	if zone == null:
		return []
	var tous := zone.get_children().filter(func(n): return n is Compagnon and DonneesCompagnons.FICHES.has(n.nom_compagnon))
	var suivent := tous.filter(func(n): return not n.en_attente)   # Ceux qui suivent passent avant ceux qui attendent.
	return (suivent + tous.filter(func(n): return n.en_attente)).slice(0, TAILLE - 1)


# Crée l'apparence immobile de face d'une personne de l'équipe ("" = le héros avec son équipement, sinon un compagnon).
static func apparence_de(qui: String, heros: Node = null) -> Apparence:
	var a := Apparence.new()                                 # Le nœud d'apparence LPC.
	if qui != "":                                            # Un compagnon : ses propres habits.
		a.charger(str(DonneesCompagnons.FICHES[qui]["dossier"]))   # Charge sa planche.
	else:                                                    # Le héros : avec équipement et apparence actuelle.
		a.avec_equipement = true                             # Montre aussi ce qu'il porte.
		if heros and heros.get("look"):                      # Le look choisi au créateur...
			a.charger_heros(heros.look)                      # ... est appliqué.
		elif heros and str(heros.get("dossier_apparence")) != "":   # Sinon ses calques...
			a.charger(str(heros.dossier_apparence))          # ... sont chargés.
		else:                                                # Repli (tests sans carte) : look par défaut.
			a.charger_heros(ApparenceHeros.par_defaut())     # Toujours un visage visible.
	a.arreter(Vector2i.DOWN)                                 # Immobile, tourné vers le joueur.
	return a                                                 # Renvoie l'apparence prête.


# Les compagnons absents de cette carte (qui attendent ailleurs), dans l'ordre de FICHES.
static func absents(zone: Node) -> Array:
	var resultat: Array = []                                 # Liste des absents : [{"nom", "texte"}].
	for nom_comp in DonneesCompagnons.FICHES.keys():         # Parcourt les compagnons dans l'ordre des fiches.
		if not etats.has(nom_comp):                          # Pas encore mémorisé : pas absent.
			continue
		var d: Dictionary = etats[nom_comp]                  # État mémorisé du compagnon.
		if not bool(d.get("attend", false)):                 # N'attend pas (ex. en voyage) : pas dans la liste.
			continue
		if zone != null and _deja_present(zone, nom_comp):   # Déjà présent sur cette carte : pas absent.
			continue
		resultat.append({"nom": nom_comp, "texte": _texte_absence(d)})
	return resultat


# Le texte qui indique où attend un compagnon absent.
static func _texte_absence(d: Dictionary) -> String:
	var lieu := str(d.get("lieu", ""))                       # Identifiant du lieu mémorisé.
	if lieu == "maison":                                     # Renvoyé à la maison (« Rentre »).
		return "À la maison"
	if lieu == "":                                           # Lieu vide : cherche la carte dans LIEUX.
		var carte := str(d.get("carte", ""))                 # Chemin de la scène mémorisée.
		if carte != "":
			for id_lieu in Decouvertes.LIEUX:                # Parcourt les lieux connus du monde.
				if str(Decouvertes.LIEUX[id_lieu].get("scene", "")) == carte:
					lieu = id_lieu
					break
	if Decouvertes.LIEUX.has(lieu):                          # Lieu trouvé dans LIEUX.
		return "Attend " + str(Decouvertes.LIEUX[lieu]["ou"])   # « Attend à la Lisière », « Attend près du moulin ».
	return "Attend ailleurs"                                 # Carte inconnue ou sans lieu.


# Le nom affiché d'une personne.
static func nom(qui: String) -> String:
	return "Héros" if qui == "" else qui


# La personne avec ses chiffres de combat (stats et équipement).
static func combattant(qui: String) -> Combattant:
	return Progression.combattant() if qui == "" else DonneesCompagnons.creer(qui)
