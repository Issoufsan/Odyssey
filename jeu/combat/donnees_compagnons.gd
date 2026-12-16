# donnees_compagnons.gd : les FICHES des compagnons jouables en combat (pour l'instant, Lysa).
# Chaque fiche contient son nom, son dossier d'apparence, son arme, ses 4 stats, ses PV max et ses attaques.

class_name DonneesCompagnons  # Utilisable partout sous le nom « DonneesCompagnons ».
extends RefCounted            # De simples données (rien à afficher).

# Les fiches des compagnons disponibles : nom → dictionnaire de caractéristiques et d'attaques.
const FICHES := {
	"Lysa": {
		"nom": "Lysa",                                                                      # Nom affiché en combat.
		"dossier": "res://assets/graphismes/lpc/personnages/pnj/lysa/standard",             # Dossier des planches LPC de Lysa.
		"arme": "arc",                                                                      # Elle tire à distance avec son arc.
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
}


# Fabrique un Combattant allié à partir du nom du compagnon (renvoie null si le nom est inconnu).
static func creer(nom: String, pv := -1) -> Combattant:
	if not FICHES.has(nom):                                                                 # Nom inconnu :
		return null                                                                         # ... on renvoie null.
	var fiche: Dictionary = FICHES[nom]                                                     # Récupère la fiche du compagnon.
	var c := Combattant.new()                                                               # Crée le combattant.
	c.nom = fiche["nom"]                                                                    # Nom affiché.
	c.est_allie = true                                                                      # Dans le camp des alliés (à gauche).
	c.dessin = "heros"                                                                      # Dessiné avec des calques LPC.
	c.niveau = Progression.compagnon(nom)["niveau"]                                                           # Son propre niveau.
	Progression.appliquer_stats(c, fiche["force"], fiche["agilite"], fiche["endurance"], fiche["esprit"])   # Applique les 4 stats.
	Progression.appliquer_equipement(c, nom)                                                 # Les bonus de ce qu'il porte (16/12).
	c.pv_max = fiche["pv"]                                                                  # PV max fixés par la fiche.
	c.pv = c.pv_max if pv == -1 else clampi(pv, 0, c.pv_max)                                # PV pleins si -1, sinon bornés.
	c.pm = c.pm_max                                                                         # PM pleins au départ.
	c.arme = fiche["arme"]                                                                  # Type d'arme (arc ou épée).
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
		a.speciale = ad.get("speciale", false)                                              # Vrai si attaque spéciale.
		c.attaques.append(a)                                                                # Ajoute l'attaque au combattant.
	return c                                                                                # Renvoie le compagnon prêt au combat.
