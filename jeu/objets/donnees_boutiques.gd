# donnees_boutiques.gd : les DONNÉES des boutiques (à modifier ici, sans toucher au code).
#
# 1. PRIX : le prix de base de chaque objet, en pièces (le prix d'achat chez un marchand neutre, amitié 5).
#    - VENTE : le marchand rachète à environ 40 % de ce prix (arrondi en dessous, au moins 1 pièce).
#    - Un objet SANS prix ici ne se vend pas (la gourde d'Aldren, une clé de quête, un livre de famille...).
# 2. MARCHANDS : ce que vend chaque marchand au début de la partie.
#    identifiant -> {"nom": nom affiché du villageois (le même que dans le jeu : l'amitié est rangée sous ce nom),
#                    "titre": le titre de la fenêtre, "stock": [[objet, nombre], ...]}.
#    Le stock est LIMITÉ : ce qu'on achète disparaît du stock ; ce qu'on vend y apparaît (on peut le racheter).
# (Les règles de calcul sont dans boutique.gd ; l'amitié dans jeu/systemes/amitie.gd.)

class_name DonneesBoutiques  # Utilisable partout sous le nom « DonneesBoutiques ».
extends RefCounted           # De simples données.

const PART_VENTE := 0.4      # Le marchand rachète à 40 % du prix de base.
const TAILLE_STOCK := 15     # La grille du marchand : 15 cases (3 rangées de 5).

# Le prix de base de chaque objet (en pièces).
const PRIX := {
	"pomme": 3,              # Nourriture.
	"pain": 6,
	"gateau": 15,
	"champignon": 2,
	"fromage": 8,
	"potion_soin": 30,       # Potions et herbes.
	"sauge": 2,
	"trefle": 20,            # Trésor.
	"plume": 1,              # Matériau.
	"tunique": 12,           # Habit.
	"torche": 8,             # Outils de la forge.
	"couteau": 25,
	"hachette": 40,
}

# Les marchands et leur stock de départ.
const MARCHANDS := {
	"odile": {"nom": "Mère Odile", "titre": "Boulangerie d'Odile",            # La boulangerie de Valcreux.
		"stock": [["pain", 8], ["gateau", 4]]},
	"brunn": {"nom": "Brunn le forgeron", "titre": "Forge de Brunn",          # La forge de Valcreux.
		"stock": [["torche", 5], ["couteau", 2], ["hachette", 1]]},
	"tessa": {"nom": "Tessa", "titre": "Échoppe de Tessa",                      # L'échoppe de Valcreux (objets de tous les jours).
		"stock": [["pain", 6], ["pomme", 12], ["fromage", 5], ["potion_soin", 3], ["torche", 5], ["tunique", 2]]},
	"essai": {"nom": "Marchande d'essai", "titre": "Échoppe d'essai",         # Le bac à sable de la boutique.
		"stock": [["pain", 8], ["gateau", 4], ["pomme", 16], ["potion_soin", 3], ["torche", 5], ["hachette", 1]]},
}
