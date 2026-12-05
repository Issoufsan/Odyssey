# combattant.gd : les CHIFFRES d'un combattant (le héros, un gobelin, un loup...) : nom, niveau, vie,
# force, défense, vitesse, élément, attaques, effets (poison...).
# Ce script ne dessine rien : le dessin est dans combattant_visuel.gd. Comme ça, les tests peuvent
# vérifier les calculs (dégâts, ordre des tours...) sans rien afficher.
# Idée reprise de l'ancienne version (archives/version_1) : la liste des ennemis (gobelin, chef gobelin, loup),
# avec leur vie, leurs pièces, leur taille et leur teinte (le chef est plus grand et plus rouge).

class_name Combattant  # Utilisable partout sous le nom « Combattant ».
extends RefCounted     # De simples données.

var nom := "?"                     # Le nom affiché (« Gobelin »).
var niveau := 1                    # Le niveau affiché (« Nv 3 »).
var pv := 10                       # Points de vie actuels.
var pv_max := 10                   # Points de vie maximum.
var force := 5                     # Ajoutée à la puissance de ses attaques.
var defense := 3                   # Retire la moitié de sa valeur aux dégâts reçus.
var armure := 0                    # Points d'armure : chacun retire 4 % des dégâts (voir EtatHeros, comme Minecraft).
var vitesse := 5                   # Le plus rapide joue en premier.
var element := Elements.NEUTRE     # Son élément (ses faiblesses en dépendent).
var attaques: Array[Attaque] = []  # Ses attaques (le héros choisit, les ennemis tirent au hasard).
var effets := {}                   # Effets en cours : nom → tours restants (ex : {"poison": 3}).
var en_defense := false            # Vrai s'il se défend : dégâts reçus divisés par 2 jusqu'à son prochain tour.
var est_allie := false             # Vrai pour le héros et ses compagnons (à gauche de l'écran).
var dessin := "heros"              # Son dessin : "heros", "gobelin" ou "loup".
var taille := 1.0                  # Taille du dessin (le chef est plus grand).
var teinte := Color.WHITE          # Couleur du dessin (le chef est plus rouge).
var xp := 0                        # Expérience gagnée en le battant.
var pieces := 0                    # Pièces gagnées en le battant.

# La liste des ENNEMIS (reprise et complétée de l'ancienne version : donnees/tableaux/ennemis.csv).
# Les loups sont de Ténèbres (créatures de la nuit) : la Lumière les blesse ×2.
# Les gobelins du Val d'Aube sont de Plante (la forêt) : la Flamme les blesse ×2.
const ENNEMIS := {
	"gobelin": {"nom": "Gobelin", "niveau": 2, "pv": 24, "force": 4, "defense": 4, "vitesse": 6,
		"element": Elements.PLANTE, "dessin": "gobelin", "xp": 12, "pieces": 5,
		"attaques": [["Coup de lance", Elements.NEUTRE, 8, 90, 10], ["Jet de ronces", Elements.PLANTE, 6, 85, 5, "poison", 35]]},
	"loup": {"nom": "Loup", "niveau": 2, "pv": 18, "force": 4, "defense": 3, "vitesse": 11,
		"element": Elements.TENEBRES, "dessin": "loup", "xp": 10, "pieces": 3,
		"attaques": [["Morsure", Elements.NEUTRE, 8, 90, 15], ["Croc d'ombre", Elements.TENEBRES, 7, 85, 10]]},
	"chef_gobelin": {"nom": "Chef gobelin", "niveau": 6, "pv": 75, "force": 7, "defense": 6, "vitesse": 5,
		"element": Elements.PLANTE, "dessin": "gobelin", "xp": 60, "pieces": 40, "taille": 1.3, "teinte": Color(1.0, 0.75, 0.65),
		"attaques": [["Grand coup", Elements.NEUTRE, 12, 85, 10], ["Racines", Elements.PLANTE, 9, 90, 5, "poison", 40]]},
}


# Un ennemi de la liste (ex : Combattant.ennemi("loup")). Identifiant inconnu : un gobelin.
static func ennemi(identifiant: String) -> Combattant:
	var fiche: Dictionary = ENNEMIS.get(identifiant, ENNEMIS["gobelin"])   # Sa fiche.
	var c := Combattant.new()
	c.nom = fiche["nom"]
	c.niveau = fiche["niveau"]
	c.pv_max = fiche["pv"]
	c.pv = c.pv_max                         # Il commence en pleine forme.
	c.force = fiche["force"]
	c.defense = fiche["defense"]
	c.vitesse = fiche["vitesse"]
	c.element = fiche["element"]
	c.dessin = fiche["dessin"]
	c.xp = fiche["xp"]
	c.pieces = fiche["pieces"]
	c.taille = fiche.get("taille", 1.0)
	c.teinte = fiche.get("teinte", Color.WHITE)
	for a in fiche["attaques"]:             # Chaque attaque : [nom, élément, puissance, précision, critique, effet, chance].
		c.attaques.append(Attaque.creer(a[0], a[1], a[2], a[3], a[4], a[5] if a.size() > 5 else "", a[6] if a.size() > 6 else 0))
	return c


# Le héros pour l'arène d'entraînement, en pleine forme (plus tard : ses vrais chiffres, son niveau, son arme...).
# Sa vie suit la règle des cœurs : 3 cœurs = 60 PV. En jeu, EcranCombat.lancer reprend ses PV actuels (EtatHeros).
static func heros_de_test() -> Combattant:
	var c := Combattant.new()
	c.nom = "Héros"
	c.niveau = 5
	c.pv_max = EtatHeros.COEURS_DEPART * EtatHeros.PV_PAR_COEUR   # 3 cœurs = 60 PV (1 cœur = 20 PV).
	c.pv = c.pv_max
	c.force = 9
	c.defense = 6
	c.vitesse = 8
	c.est_allie = true
	c.dessin = "heros"
	c.attaques.append(Attaque.creer("Coup d'épée", Elements.NEUTRE, 10, 95, 10, "", 0, "Un coup simple et sûr."))
	c.attaques.append(Attaque.creer("Lame ardente", Elements.FEU, 9, 90, 10, "", 0, "La lame s'enflamme. Forte contre Plante."))
	c.attaques.append(Attaque.creer("Éclat d'aube", Elements.LUMIERE, 9, 90, 10, "", 0, "Un éclair de lumière. Fort contre Ténèbres."))
	return c


# Vrai s'il est encore debout.
func est_vivant() -> bool:
	return pv > 0


# Perd des points de vie (jamais en dessous de 0). Renvoie les PV perdus pour de vrai.
func perdre_pv(degats: int) -> int:
	var avant := pv
	pv = maxi(0, pv - degats)
	return avant - pv


# Regagne des points de vie (jamais au-dessus du maximum). Renvoie les PV regagnés pour de vrai.
func soigner(soin: int) -> int:
	var avant := pv
	pv = mini(pv_max, pv + soin)
	return pv - avant
