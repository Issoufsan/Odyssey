# donnees_compagnons.gd : les FICHES des compagnons jouables en combat (Lysa, Sept, Jin). Mêmes chiffres que l'atelier du site Odyssey.
# Chaque fiche contient son nom, son dossier d'apparence, son arme, ses 4 stats, ses PV max et ses attaques.

class_name DonneesCompagnons  # Utilisable partout sous le nom « DonneesCompagnons ».
extends RefCounted            # De simples données (rien à afficher).

# Les fiches des compagnons disponibles : nom → dictionnaire de caractéristiques et d'attaques.
const FICHES := {
	"Lysa": {
		"nom": "Lysa",                                                                      # Nom affiché en combat.
		"dossier": "res://assets/graphismes/lpc/personnages/pnj/lysa/standard",             # Dossier des planches LPC de Lysa.
		"arme": "arc",                                                                      # Elle tire à distance avec son arc.
		"element": Elements.FEU,                                                            # L'élément qu'elle MONTRE (choix d'Issouf, 17/12 ; ses vrais éléments sont un secret).
		"style": ["agilite", "agilite", "esprit"],                                          # Style de progression automatique : vitesse et magie.
		"force": 7,                                                                         # Force : dégâts des tirs physiques.
		"agilite": 10,                                                                      # Agilité : vitesse, esquive et critique.
		"endurance": 6,                                                                     # Endurance : défense physique.
		"esprit": 8,                                                                        # Esprit : magie, résistance et PM max.
		"pv": 60,                                                                           # Points de vie maximum.
		"attaques": [
			{
				"nom": "Tir",                                                               # Attaque de base à l'arc.
				"element": Elements.NEUTRE,                                                 # Sans élément particulier.
				"puissance": 7,                                                             # Puissance de base.
				"precision": 97,                                                            # Très précise.
				"critique": 15,                                                             # Bonne chance de coup critique.
				"pm": 0,                                                                    # Gratuite en PM.
				"description": "Un tir simple et précis (Force). Gratuit.",                 # Texte d'aide dans le menu.
			},
			{
				"nom": "Flèche perçante",                                                   # Attaque pour casser la garde ennemie.
				"element": Elements.NEUTRE,                                                 # Sans élément.
				"puissance": 4,                                                             # Faibles dégâts...
				"precision": 95,                                                            # ... mais très fiable...
				"critique": 5,                                                              # ... peu de critiques...
				"pm": 0,                                                                    # ... gratuite en PM...
				"brise_garde": 1,                                                           # ... et retire 1 bouclier de garde.
				"description": "Peu de dégâts, mais retire un bouclier de garde.",          # Texte d'aide dans le menu.
			},
			{
				"nom": "Flèche de feu",                                                     # Tir élémentaire de feu.
				"element": Elements.FEU,                                                    # Élément Feu (fort contre Plante).
				"puissance": 8,                                                             # Bonne puissance magique.
				"precision": 92,                                                            # Légèrement moins précise.
				"critique": 10,                                                             # Critique standard.
				"pm": 4,                                                                    # Coûte 4 PM.
				"description": "La pointe s'enflamme (Esprit). Forte contre Plante.",       # Texte d'aide dans le menu.
			},
			{
				"nom": "Flèches jumelles",                                                  # Nom dans le menu.
				"element": Elements.NEUTRE,                                                 # Élément.
				"puissance": 4,                                                             # Puissance de base.
				"precision": 92,                                                            # Chance de toucher (%).
				"critique": 8,                                                              # Chance de critique (%).
				"pm": 0,                                                                    # Coût en PM.
				"cibles": 2,                                                                # On choisit deux ennemis, un par un.
				"description": "Deux flèches : tu choisis deux ennemis, un par un (A : revenir en arrière).",# Texte d'aide.
			},
			{
				"nom": "Flèches ardentes",                                                  # Nom dans le menu.
				"element": Elements.FEU,                                                    # Élément.
				"puissance": 7,                                                             # Puissance de base.
				"precision": 90,                                                            # Chance de toucher (%).
				"critique": 8,                                                              # Chance de critique (%).
				"pm": 6,                                                                    # Coût en PM.
				"cibles": 2,                                                                # On choisit deux ennemis, un par un.
				"description": "Comme les Flèches jumelles, mais enflammées : deux ennemis, plus de dégâts (Esprit).",# Texte d'aide.
			},
			{
				"nom": "Pluie de feu",                                                      # Attaque spéciale de zone.
				"element": Elements.FEU,                                                    # Élément Feu.
				"puissance": 2,                                                             # Dégâts modérés sur tout le groupe.
				"precision": 100,                                                           # Touche à coup sûr.
				"critique": 0,                                                              # Pas de coup critique.
				"pm": 8,                                                                    # Coûte 8 PM.
				"effet": "brulure",                                                         # Inflige l'état brûlure.
				"chance_effet": 100,                                                        # Brûle à 100 % de chance.
				"a_tous": true,                                                             # Touche tous les ennemis debout.
				"speciale": true,                                                           # Placée dans la case Spéciale.
				"description": "Touche tous les ennemis et les brûle 2 tours.",             # Texte d'aide dans le menu.
			},
		],
	},
	"Sept": {
		"nom": "Sept",                                                                      # Nom affiché en combat.
		"dossier": "res://assets/graphismes/lpc/personnages/pnj/sept/standard",             # Ses planches LPC.
		"arme": "magie",                                                                    # Sans arme : elle lance ses sorts de sa place.
		"element": Elements.PLANTE,                                                         # Son élément (ses faiblesses en dépendent).
		"style": ["esprit", "esprit", "endurance"],                                         # Style de progression automatique : magie et endurance.
		"force": 3,                                                                         # Force : dégâts physiques.
		"agilite": 6,                                                                       # Agilité : vitesse, esquive et critique.
		"endurance": 4,                                                                     # Endurance : défense physique.
		"esprit": 7,                                                                        # Esprit : magie, résistance et PM max.
		"pv": 38,                                                                           # Points de vie maximum.
		"attaques": [
			{
				"nom": "Frappe de liane",                                                   # Nom dans le menu.
				"element": Elements.PLANTE,                                                 # Élément.
				"puissance": 4,                                                             # Puissance de base.
				"precision": 95,                                                            # Chance de toucher (%).
				"critique": 5,                                                              # Chance de critique (%).
				"pm": 0,                                                                    # Coût en PM.
				"description": "Une petite liane fouette l'ennemi sans grand danger.",      # Texte d'aide.
			},
			{
				"nom": "Épines nouées",                                                     # Nom dans le menu.
				"element": Elements.PLANTE,                                                 # Élément.
				"puissance": 7,                                                             # Puissance de base.
				"precision": 90,                                                            # Chance de toucher (%).
				"critique": 5,                                                              # Chance de critique (%).
				"pm": 4,                                                                    # Coût en PM.
				"effet": "poison",                                                          # Effet posé.
				"chance_effet": 35,                                                         # Chance de poser l'effet (%).
				"description": "Des ronces surgissent sous la cible et peuvent l'empoisonner.",# Texte d'aide.
			},
			{
				"nom": "Éveil du sanctuaire",                                               # Nom dans le menu.
				"element": Elements.PLANTE,                                                 # Élément.
				"puissance": 2,                                                             # Puissance de base.
				"precision": 100,                                                           # Chance de toucher (%).
				"critique": 0,                                                              # Chance de critique (%).
				"pm": 8,                                                                    # Coût en PM.
				"effet": "poison",                                                          # Effet posé.
				"chance_effet": 60,                                                         # Chance de poser l'effet (%).
				"a_tous": true,                                                             # Touche tous les ennemis debout.
				"speciale": true,                                                           # Placée dans la case Spéciale.
				"description": "Une vague de racines luminescentes balaie tous les ennemis.",# Texte d'aide.
			},
		],
	},
	"Jin": {
		"nom": "Jin",                                                                       # Nom affiché en combat.
		"dossier": "res://assets/graphismes/lpc/personnages/pnj/jin/standard",              # Ses planches LPC.
		"arme": "poing",                                                                    # Sans arme : il court frapper avec ses poings.
		"element": Elements.FEU,                                                            # Son élément (ses faiblesses en dépendent).
		"style": ["force", "agilite", "force"],                                             # Style de progression automatique : force et vitesse.
		"force": 9,                                                                         # Force : dégâts physiques.
		"agilite": 9,                                                                       # Agilité : vitesse, esquive et critique.
		"endurance": 6,                                                                     # Endurance : défense physique.
		"esprit": 5,                                                                        # Esprit : magie, résistance et PM max.
		"pv": 56,                                                                           # Points de vie maximum.
		"attaques": [
			{
				"nom": "Coup de poing sec",                                                 # Nom dans le menu.
				"element": Elements.NEUTRE,                                                 # Élément.
				"puissance": 7,                                                             # Puissance de base.
				"precision": 95,                                                            # Chance de toucher (%).
				"critique": 10,                                                             # Chance de critique (%).
				"pm": 0,                                                                    # Coût en PM.
				"description": "Un coup direct et franc, sans fioriture.",                  # Texte d'aide.
			},
			{
				"nom": "Charge ardente",                                                    # Nom dans le menu.
				"element": Elements.FEU,                                                    # Élément.
				"puissance": 9,                                                             # Puissance de base.
				"precision": 90,                                                            # Chance de toucher (%).
				"critique": 10,                                                             # Chance de critique (%).
				"pm": 4,                                                                    # Coût en PM.
				"effet": "brulure",                                                         # Effet posé.
				"chance_effet": 25,                                                         # Chance de poser l'effet (%).
				"description": "Jin fonce sur l'ennemi avec une frappe brûlante.",          # Texte d'aide.
			},
			{
				"nom": "Fureur du routard",                                                 # Nom dans le menu.
				"element": Elements.FEU,                                                    # Élément.
				"puissance": 11,                                                            # Puissance de base.
				"precision": 90,                                                            # Chance de toucher (%).
				"critique": 20,                                                             # Chance de critique (%).
				"pm": 8,                                                                    # Coût en PM.
				"effet": "brulure",                                                         # Effet posé.
				"chance_effet": 50,                                                         # Chance de poser l'effet (%).
				"speciale": true,                                                           # Placée dans la case Spéciale.
				"brise_garde": 1,                                                           # Boucliers de garde retirés.
				"description": "Un enchaînement fougueux qui perce la garde et brûle la cible.",# Texte d'aide.
			},
		],
	},
}


# Calcule les PV maximum d'un compagnon selon sa fiche et son Endurance actuelle.
static func pv_max_de(nom: String) -> int:
	if not FICHES.has(nom):                                                                 # Nom inconnu :
		return 0                                                                            # ... aucun PV.
	var fiche: Dictionary = FICHES[nom]                                                     # Récupère la fiche du compagnon.
	var endu_actuelle := Progression.valeur_de(nom, "endurance")                            # Endurance totale (fiche + points placés).
	return int(fiche["pv"]) + Progression.bonus_pv_pour(endu_actuelle) - Progression.bonus_pv_pour(int(fiche["endurance"]))   # Bonus d'Endurance gagnée depuis le niveau 1.


# Fabrique un Combattant allié à partir du nom du compagnon (renvoie null si le nom est inconnu).
static func creer(nom: String, pv := -1) -> Combattant:
	if not FICHES.has(nom):                                                                 # Nom inconnu :
		return null                                                                         # ... on renvoie null.
	var fiche: Dictionary = FICHES[nom]                                                     # Récupère la fiche du compagnon.
	var c := Combattant.new()                                                               # Crée le combattant.
	c.nom = fiche["nom"]                                                                    # Nom affiché.
	c.est_allie = true                                                                      # Dans le camp des alliés (à gauche).
	c.dessin = "heros"                                                                      # Dessiné avec des calques LPC.
	c.niveau = Progression.compagnon(nom)["niveau"]                                         # Son propre niveau.
	Progression.appliquer_stats(                                                            # Applique les 4 stats (fiche + points placés) :
		c,
		Progression.valeur_de(nom, "force"),                                                # Force actuelle.
		Progression.valeur_de(nom, "agilite"),                                              # Agilité actuelle.
		Progression.valeur_de(nom, "endurance"),                                            # Endurance actuelle.
		Progression.valeur_de(nom, "esprit")                                                # Esprit actuel.
	)
	Progression.appliquer_equipement(c, nom)                                                # Les bonus de ce qu'il porte (16/12).
	c.pv_max = pv_max_de(nom)                                                               # PV max : fiche + bonus d'Endurance gagnée.
	c.pv = c.pv_max if pv == -1 else clampi(pv, 0, c.pv_max)                                # PV pleins si -1, sinon bornés.
	c.pm = c.pm_max                                                                         # PM pleins au départ.
	c.arme = fiche["arme"]                                                                  # "arc", "epee", "magie" (sorts de loin) ou "poing".
	c.element = fiche.get("element", Elements.NEUTRE)# Son élément.
	c.dossier = fiche["dossier"]                                                            # Dossier des planches LPC.
	for ad: Dictionary in fiche["attaques"]:                                                # Construit chaque attaque du compagnon :
		var a := Attaque.creer(
			ad["nom"],
			ad["element"],
			ad["puissance"],
			ad["precision"],
			ad["critique"],
			ad.get("effet", ""),
			ad.get("chance_effet", 0),
			ad["description"]
		)
		a.cout_pm = ad.get("pm", 0)                                                         # Coût en PM.
		a.brise_garde = ad.get("brise_garde", 0)                                            # Nombre de boucliers retirés.
		a.a_tous = ad.get("a_tous", false)                                                  # Vrai si attaque de zone.
		a.cibles = ad.get("cibles", 1)                                                      # Combien d'ennemis on choisit.
		a.speciale = ad.get("speciale", false)                                              # Vrai si attaque spéciale.
		c.attaques.append(a)                                                                # Ajoute l'attaque au combattant.
	return c                                                                                # Renvoie le compagnon prêt au combat.


# Les éléments montrés au joueur pour ce compagnon (liste "elements_montres" ou [son "element"], sans Neutre ; [] si inconnu).
static func elements_montres(nom: String) -> Array:
	if nom == "" or not FICHES.has(nom):                                                    # Nom vide ou inconnu :
		return []                                                                           # ... aucun élément à montrer.
	var fiche: Dictionary = FICHES[nom]                                                     # Récupère la fiche du compagnon.
	var brut: Array = fiche["elements_montres"] if fiche.has("elements_montres") else [fiche.get("element", Elements.NEUTRE)]   # Liste dédiée ou élément unique.
	var resultat: Array = []                                                                # Liste filtrée sans Neutre.
	for e in brut:                                                                          # Parcourt chaque élément prévu.
		if e != Elements.NEUTRE:                                                            # Ignore l'élément Neutre.
			resultat.append(e)                                                              # Ajoute l'élément à montrer.
	return resultat                                                                         # Renvoie la liste des éléments montrés.
