# paysages_menu.gd : tableau de données et choix du paysage vivant pour le menu de départ.
# Ajouter un écran = ajouter une entrée dans PAYSAGES (lieux, mission facultative, décor, lumière, place du menu).
# Aucune sauvegarde : au hasard entre B (maison d'Aldren) et C (crypte endormie), jamais le héros.
# Avec une sauvegarde : selon le lieu, l'heure et la météo de la plus récente, et 3 variantes (équipe, héros seul, paysage seul).

class_name PaysagesMenu   # Utilisable partout sous le nom « PaysagesMenu ».
extends RefCounted        # Uniquement des données et des fonctions statiques.

# Variantes possibles quand une sauvegarde existe (tirées au hasard).
const VARIANTES_SAUVEGARDE := ["equipe", "heros", "paysage"]   # Équipe complète, héros seul, ou décor seul.

# Tableau des paysages du menu :
#   id                 : nom unique de l'écran ;
#   premier_lancement  : vrai = écran sans sauvegarde (B ou C, jamais le héros) ;
#   lieux              : mots repérés dans le chemin ou le nom de la carte ;
#   mission            : identifiant d'une quête en cours demandée ("" = toujours valable) ;
#   decor              : décor construit par PaysageVivant ;
#   lumiere            : règle de lumière ("horloge" selon l'heure, ou "fixe" avec sa couleur) ;
#   place_menu         : "gauche" ou "droite" pour le titre et les choix ;
#   moment             : "" (toujours), "jour" ou "nuit" ;
#   autorise_heros     : faux pour le tout premier lancement, vrai pour les paysages de partie.
const PAYSAGES: Array[Dictionary] = [
	{
		"id": "maison_aldren",
		"premier_lancement": true,
		"lieux": ["maison_aldren", "premier_b"],
		"mission": "",
		"decor": "maison_aldren",
		"lumiere": {"type": "fixe", "couleur": Color(0.20, 0.26, 0.48), "nuit": true},
		"place_menu": "gauche",
		"moment": "nuit",
		"autorise_heros": false,
	},
	{
		"id": "crypte_endormie",
		"premier_lancement": true,
		"lieux": ["crypte_endormie", "premier_c"],
		"mission": "",
		"decor": "crypte_endormie",
		"lumiere": {"type": "fixe", "couleur": Color(0.16, 0.22, 0.30), "nuit": true},
		"place_menu": "gauche",
		"moment": "nuit",
		"autorise_heros": false,
	},
	{
		"id": "village",
		"premier_lancement": false,
		"lieux": ["valcreux", "village", "maison_aldren", "auberge", "boulangerie", "chapelle", "forge"],
		"mission": "",
		"decor": "village",
		"lumiere": {"type": "horloge"},
		"place_menu": "gauche",
		"moment": "",
		"autorise_heros": true,
	},
	{
		"id": "champs",
		"premier_lancement": false,
		"lieux": ["champs", "moulin"],
		"mission": "",
		"decor": "champs",
		"lumiere": {"type": "horloge"},
		"place_menu": "gauche",
		"moment": "",
		"autorise_heros": true,
	},
	{
		"id": "foret",
		"premier_lancement": false,
		"lieux": ["lisiere", "foret", "provisoire_foret"],
		"mission": "",
		"decor": "foret",
		"lumiere": {"type": "horloge"},
		"place_menu": "gauche",
		"moment": "",
		"autorise_heros": true,
	},
	{
		"id": "camp_nuit",
		"premier_lancement": false,
		"lieux": ["camp", "bivouac", "vieille_route", "lisiere", "champs"],
		"mission": "",
		"decor": "camp_nuit",
		"lumiere": {"type": "fixe", "couleur": Color(0.18, 0.25, 0.52), "nuit": true},
		"place_menu": "droite",
		"moment": "nuit",
		"autorise_heros": true,
	},
]


# Choisit l'écran du menu d'après les sauvegardes présentes (jamais d'erreur si tout est vide ou abîmé).
static func choisir_ecran(hasard: RandomNumberGenerator = null) -> Dictionary:
	var rng := _hasard_valide(hasard)                            # Générateur de tirage prêt à l'emploi.
	var num := Sauvegarde.plus_recente()                         # Numéro de la sauvegarde la plus récente (0 si aucune).
	if num <= 0:                                                 # Aucune sauvegarde valide :
		return choisir_premier_lancement(rng)                    #   tirage entre B (maison d'Aldren) et C (crypte).
	var donnees := Sauvegarde.infos(num)                         # Lit la sauvegarde la plus récente.
	if donnees.is_empty():                                       # Fichier vide ou illisible entre-temps :
		return choisir_premier_lancement(rng)                    #   repli sûr vers le premier lancement.
	return choisir_depuis_sauvegarde(donnees, rng)               # Écran adapté au lieu, à l'heure et à la météo.


# Choisit au hasard entre B (maison d'Aldren) et C (crypte endormie), sans jamais afficher le héros.
static func choisir_premier_lancement(hasard: RandomNumberGenerator = null) -> Dictionary:
	var rng := _hasard_valide(hasard)                            # Générateur de tirage.
	var candidats: Array[Dictionary] = []                        # Liste des écrans de premier lancement.
	for entree in PAYSAGES:                                      # Parcourt le tableau des paysages :
		if bool(entree.get("premier_lancement", false)):         #   garde uniquement les écrans sans héros (B et C).
			candidats.append(entree)
	var choisi: Dictionary = candidats[rng.randi_range(0, candidats.size() - 1)] if not candidats.is_empty() else PAYSAGES[0]   # Tirage sûr.
	return {
		"paysage": choisi,                                       # Entrée complète de PAYSAGES.
		"decor": str(choisi.get("decor", "maison_aldren")),      # Décor à dessiner.
		"place_menu": str(choisi.get("place_menu", "gauche")),   # Place du titre et des choix.
		"variante": "paysage",                                   # Jamais le héros au tout premier lancement.
		"heure": 22.5,                                           # Heure de nuit calme.
		"jour": 1,                                               # Jour 1 par défaut.
		"est_nuit": true,                                        # Toujours nocturne pour B et C.
		"meteo": "clair",                                        # Temps clair par défaut.
		"apparence": null,                                       # Aucune apparence de héros affichée.
		"compagnons": [],                                        # Aucun compagnon affiché.
	}


# Choisit un écran et sa mise en scène d'après les données d'une sauvegarde (même partielle ou abîmée).
static func choisir_depuis_sauvegarde(donnees: Variant, hasard: RandomNumberGenerator = null) -> Dictionary:
	var rng := _hasard_valide(hasard)                            # Générateur de tirage.
	if not (donnees is Dictionary) or (donnees as Dictionary).is_empty():   # Données abîmées ou vides :
		var aucun: Array[String] = []                            # Aucun compagnon pour le repli sûr.
		return _config_secours(8.0, 1, "clair", "paysage", null, aucun)   # Image de secours garantie sans erreur.
	var d: Dictionary = donnees                                  # Données de la sauvegarde.
	var heure := _lire_heure(d)                                  # Heure extraite sans erreur (défaut 8 h).
	var jour := _lire_jour(d)                                    # Numéro du jour (défaut 1).
	var est_nuit := heure >= Horloge.DEBUT_NUIT or heure < Horloge.FIN_NUIT   # Vrai s'il fait nuit.
	var cles_lieu := _cles_lieu(d)                               # Mots-clés du lieu de la sauvegarde.
	var meteo := _lire_meteo(d, jour, cles_lieu)                 # Météo valide pour cette sauvegarde.
	var missions := _missions_actives(d)                         # Quêtes actuellement en cours dans la sauvegarde.
	var choisi := _choisir_entree_sauvegarde(cles_lieu, est_nuit, missions, rng)   # Entrée de PAYSAGES retenue.
	var autorise_heros := bool(choisi.get("autorise_heros", true))   # Peut-on poser le héros sur ce décor ?
	var variante := str(VARIANTES_SAUVEGARDE[rng.randi_range(0, VARIANTES_SAUVEGARDE.size() - 1)]) if autorise_heros else "paysage"   # Tirage des 3 variantes.
	var apparence: Variant = _lire_apparence(d) if variante != "paysage" else null   # Look du héros si montré.
	var compagnons: Array[String] = []                           # Compagnons si variante équipe :
	if variante == "equipe":
		compagnons = _lire_compagnons(d)
	return {
		"paysage": choisi,                                       # Entrée complète de PAYSAGES.
		"decor": str(choisi.get("decor", "village")),            # Décor à construire.
		"place_menu": str(choisi.get("place_menu", "gauche")),   # Place du titre et des choix.
		"variante": variante,                                    # "equipe", "heros" ou "paysage".
		"heure": heure,                                          # Heure exacte de la sauvegarde.
		"jour": jour,                                            # Jour de la sauvegarde.
		"est_nuit": est_nuit,                                    # Indicateur jour / nuit.
		"meteo": meteo,                                          # Temps météorologique de la sauvegarde.
		"apparence": apparence,                                  # ApparenceHeros / chemin LPC / null.
		"compagnons": compagnons,                                # Jusqu'à 2 noms de compagnons.
	}


# Sélectionne la meilleure entrée de PAYSAGES selon le lieu, l'heure (jour/nuit) et les missions en cours.
static func _choisir_entree_sauvegarde(cles_lieu: Array[String], est_nuit: bool, missions: Array[String], rng: RandomNumberGenerator) -> Dictionary:
	var eligibles: Array[Dictionary] = []                        # Toutes les entrées compatibles avec le moment.
	for entree in PAYSAGES:                                      # Parcourt le tableau :
		if bool(entree.get("premier_lancement", false)):         #   ignore les écrans de tout premier lancement.
			continue
		var moment := str(entree.get("moment", ""))              #   moment demandé ("", "jour" ou "nuit").
		if moment == "nuit" and not est_nuit:                    #   écran réservé à la nuit mais il fait jour :
			continue
		if moment == "jour" and est_nuit:                        #   écran réservé au jour mais il fait nuit :
			continue
		var mission := str(entree.get("mission", ""))            #   mission facultative requise par cet écran.
		if mission != "" and not (mission in missions):          #   mission pas active dans la sauvegarde :
			continue
		if _lieu_correspond(entree, cles_lieu):                  #   le lieu de la sauvegarde correspond :
			eligibles.append(entree)
	var avec_mission := eligibles.filter(func(e: Dictionary): return str(e.get("mission", "")) != "")   # Priorité aux écrans liés à une mission active.
	var pool := avec_mission if not avec_mission.is_empty() else eligibles   # Liste finale où tirer au hasard.
	if not pool.is_empty():                                      # Au moins une entrée correspond :
		return pool[rng.randi_range(0, pool.size() - 1)]         #   tirage parmi les entrées adaptées.
	return _entree_par_id("village")                             # Lieu inconnu : repli sûr sur le village.


# Vrai si au moins un mot-clé de lieu de la sauvegarde correspond à cette entrée du tableau.
static func _lieu_correspond(entree: Dictionary, cles_lieu: Array[String]) -> bool:
	var lieux_entree: Array = entree.get("lieux", [])            # Mots-clés déclarés sur l'entrée.
	for cle in cles_lieu:                                        # Compare chaque identifiant du lieu sauvegardé :
		for mot in lieux_entree:                                 #   avec chaque mot accepté par l'entrée :
			var m := str(mot).to_lower()
			if m != "" and (cle == m or m in cle or cle in m):   #   correspondance exacte ou partielle.
				return true
	return false                                                 # Aucun recoupement.


# Extrait des mots-clés en minuscules depuis la zone de la sauvegarde (chemin et nom).
static func _cles_lieu(d: Dictionary) -> Array[String]:
	var cles: Array[String] = []                                 # Liste des mots-clés trouvés.
	var zone_raw: Variant = d.get("zone", {})                    # Sous-dictionnaire "zone".
	if not (zone_raw is Dictionary):                             # Zone abîmée :
		return cles                                              #   liste vide (repli automatique).
	var z: Dictionary = zone_raw
	var chemin := str(z.get("chemin", ""))                       # Chemin de la scène (ex : ".../valcreux.tscn").
	if chemin != "":                                             # Ne garde que le nom du fichier (pas le dossier parent "valcreux").
		cles.append(chemin.get_file().get_basename().to_lower()) #   ex : "valcreux", "champs", "lisiere".
	var nom := str(z.get("nom", "")).to_lower()                  # Nom affiché (ex : "Champs et moulin").
	if nom != "":                                                # Si le nom est renseigné :
		cles.append(nom)                                         #   ajoute le nom normalisé.
	return cles                                                  # Renvoie les mots-clés.


# Lit l'heure dans la sauvegarde avec repli sûr sur 8 h si le champ manque ou est invalide.
static func _lire_heure(d: Dictionary) -> float:
	var h_raw: Variant = d.get("horloge", {})                    # Sous-dictionnaire "horloge".
	if h_raw is Dictionary:                                      # Si le format est correct :
		var val: Variant = (h_raw as Dictionary).get("heure", 8.0)   # Valeur brute de l'heure.
		if (val is float or val is int) and is_finite(float(val)):   # Nombre fini :
			return fposmod(float(val), 24.0)                     #   ramène entre 0 et 24 h.
	return 8.0                                                   # Heure de secours (matin clair).


# Lit le numéro de jour dans la sauvegarde avec repli sûr sur 1.
static func _lire_jour(d: Dictionary) -> int:
	var h_raw: Variant = d.get("horloge", {})                    # Sous-dictionnaire "horloge".
	if h_raw is Dictionary:                                      # Si le format est correct :
		var val: Variant = (h_raw as Dictionary).get("jour", 1)  # Valeur brute du jour.
		if val is int or val is float:                           # Nombre valide :
			return maxi(1, int(val))                             #   au moins le jour 1.
	return 1                                                     # Jour de secours.


# Détermine la météo de la sauvegarde (forcée valide, sinon tirage du jour selon saison et lieu).
static func _lire_meteo(d: Dictionary, jour: int, cles_lieu: Array[String]) -> String:
	var m_raw: Variant = d.get("meteo", {})                      # Sous-dictionnaire "meteo".
	var saison_sauve := Meteo.saison                             # Saison par défaut.
	if m_raw is Dictionary:                                      # Si le format est valide :
		var m: Dictionary = m_raw
		var forcee := str(m.get("forcee", ""))                   # Temps forcé enregistré (ex : "pluie").
		if forcee in Meteo.TEMPS:                                # S'il fait partie des 5 temps connus :
			return forcee                                        #   on l'applique directement.
		var s := str(m.get("saison", ""))                        # Saison enregistrée.
		if s in Meteo.SAISONS:                                   # Si elle est connue :
			saison_sauve = s                                     #   on l'utilise pour le tirage.
	var lieu_meteo := "village"                                  # Lieu pour le tirage météo par défaut.
	for cle in cles_lieu:                                        # Repère champs ou lisière si présents :
		if "lisiere" in cle or "foret" in cle:
			lieu_meteo = "lisiere"
			break
		if "champs" in cle:
			lieu_meteo = "champs"
			break
	var temps := Meteo.temps_du_jour(jour, lieu_meteo, saison_sauve)   # Tirage cohérent avec le jeu.
	return temps if temps in Meteo.TEMPS else "clair"            # Vérifie que le résultat est valide.


# Liste les identifiants de quêtes actuellement en cours dans la sauvegarde.
static func _missions_actives(d: Dictionary) -> Array[String]:
	var actives: Array[String] = []                              # Liste des quêtes non terminées.
	var q_raw: Variant = d.get("quetes", {})                     # Sous-dictionnaire "quetes".
	if not (q_raw is Dictionary):                                # Champ absent ou abîmé :
		return actives                                           #   aucune mission active.
	var etats_raw: Variant = (q_raw as Dictionary).get("etats", {})   # États des quêtes.
	if etats_raw is Dictionary:                                  # Si c'est un dictionnaire :
		for id in etats_raw:                                     #   parcourt chaque quête :
			var info: Variant = etats_raw[id]
			if info is Dictionary and not bool((info as Dictionary).get("terminee", false)):
				actives.append(str(id))                          #   ajoute si la quête est encore en cours.
	return actives                                               # Renvoie les missions actives.


# Lit l'apparence du héros enregistrée dans la sauvegarde (sans jamais planter si elle est abîmée).
static func _lire_apparence(d: Dictionary) -> Variant:
	var a_raw: Variant = d.get("apparence", {})                  # Sous-dictionnaire "apparence".
	if a_raw is Dictionary:                                      # Si le champ est un dictionnaire :
		var a: Dictionary = a_raw
		if a.has("choix") and a["choix"] is Dictionary:          #   look du créateur :
			var look := ApparenceHeros.new()                     #   crée une apparence propre.
			var brut: Dictionary = a["choix"]
			for cle in brut:                                     #   copie seulement les choix numériques valides :
				if brut[cle] is int or brut[cle] is float:
					look.choix[str(cle)] = int(brut[cle])
			look.construire()                                    #   valide et fabrique les calques.
			return look                                          #   renvoie le look reconstruit.
		var dossier := str(a.get("dossier", ""))                 #   sinon un dossier de calques LPC :
		if dossier != "" and ResourceLoader.exists(dossier + "/walk"):   # si le dossier existe :
			return dossier                                       #   renvoie le dossier.
	return ApparenceHeros.par_defaut()                           # Repli sûr : apparence par défaut du héros.


# Lit les compagnons actuellement avec le héros dans la sauvegarde (2 au plus, tous valides).
static func _lire_compagnons(d: Dictionary) -> Array[String]:
	var resultat: Array[String] = []                             # Liste des noms de compagnons valides.
	var obj_raw: Variant = d.get("objets", {})                   # Données d'équipe rangées dans "objets" (sac.gd).
	if obj_raw is Dictionary:                                    # Si le dictionnaire existe :
		var obj: Dictionary = obj_raw
		var comp_raw: Variant = obj.get("compagnons", {})        # États des compagnons (voyage, attend...).
		if comp_raw is Dictionary:                               # Parcourt d'abord ceux qui accompagnent le héros :
			for nom in comp_raw:
				var nom_s := str(nom)
				if not DonneesCompagnons.FICHES.has(nom_s):      #   ignore tout nom inconnu.
					continue
				var info: Variant = comp_raw[nom]
				if not (info is Dictionary):                     #   ignore une entrée abîmée.
					continue
				var inf: Dictionary = info
				var suit := bool(inf.get("voyage", false)) or not bool(inf.get("attend", false))   # Suit le héros ?
				if suit and not (nom_s in resultat):
					resultat.append(nom_s)
				if resultat.size() >= Equipe.TAILLE - 1:         #   plafond à 2 compagnons.
					return resultat
		var inv_raw: Variant = obj.get("invites", {})            # Compagnons invités de passage :
		if inv_raw is Dictionary:
			for nom in inv_raw:
				var nom_s := str(nom)
				if DonneesCompagnons.FICHES.has(nom_s) and not (nom_s in resultat):
					resultat.append(nom_s)
				if resultat.size() >= Equipe.TAILLE - 1:
					return resultat
	if resultat.is_empty():                                      # Repli sur Progression.compagnons si besoin :
		var etat_raw: Variant = d.get("etat_heros", {})
		if etat_raw is Dictionary:
			var sys_raw: Variant = (etat_raw as Dictionary).get("systemes", {})
			if sys_raw is Dictionary:
				var prog_raw: Variant = (sys_raw as Dictionary).get("Progression", {})
				if prog_raw is Dictionary:
					var amis_raw: Variant = (prog_raw as Dictionary).get("compagnons", {})
					if amis_raw is Dictionary:
						for nom in amis_raw:
							var nom_s := str(nom)
							if DonneesCompagnons.FICHES.has(nom_s) and not (nom_s in resultat):
								resultat.append(nom_s)
							if resultat.size() >= Equipe.TAILLE - 1:
								break
	return resultat                                              # Renvoie la liste propre (0 à 2 noms).


# Construit une configuration de secours garantie valide (sans jamais lever d'erreur).
static func _config_secours(heure: float, jour: int, meteo: String, variante: String, apparence: Variant, compagnons: Array[String]) -> Dictionary:
	var entree := _entree_par_id("village")                      # Le village est toujours un repli sûr.
	return {
		"paysage": entree,
		"decor": str(entree.get("decor", "village")),
		"place_menu": str(entree.get("place_menu", "gauche")),
		"variante": variante,
		"heure": heure,
		"jour": jour,
		"est_nuit": heure >= Horloge.DEBUT_NUIT or heure < Horloge.FIN_NUIT,
		"meteo": meteo,
		"apparence": apparence,
		"compagnons": compagnons,
	}


# Cherche une entrée du tableau PAYSAGES par son identifiant (ou la première entrée de sauvegarde).
static func _entree_par_id(id: String) -> Dictionary:
	for entree in PAYSAGES:                                      # Parcourt le tableau des paysages :
		if str(entree.get("id", "")) == id:                      #   trouvée :
			return entree
	return PAYSAGES[0]                                           # Repli ultime.


# Renvoie un RandomNumberGenerator prêt (crée et mélange un neuf si aucun n'est fourni).
static func _hasard_valide(hasard: RandomNumberGenerator) -> RandomNumberGenerator:
	if hasard != null:                                           # Un générateur fourni (ex : par les tests) :
		return hasard                                            #   on l'utilise tel quel.
	var rng := RandomNumberGenerator.new()                       # Sinon : tirage neuf véritablement aléatoire.
	rng.randomize()
	return rng
