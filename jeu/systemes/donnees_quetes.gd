# donnees_quetes.gd : la LISTE DES QUÊTES (à modifier ici ; les règles sont dans quetes.gd).
#
# CE QU'ON PEUT METTRE DANS UNE QUÊTE :
#   "titre"      : le titre dans le journal (« Le chapeau de Léna »).
#   "donneur"    : qui l'a donnée (nom affiché du villageois).
#   "recompense" : (facultatif) la récompense ANNONCÉE, écrite dans le journal (« 10 pièces »). Absente : rien d'écrit.
#   "gain"       : (facultatif) ce qu'on reçoit VRAIMENT à la fin : {"pieces": 10, "amitie": {"Nom": 1}}.
#   "avant"      : (facultatif) les marqueurs AVANT la quête : {"Nom": "mission"} (« ! » doré), "plus_tard" (« ! » gris).
#   "accepter"   : (facultatif) parler à ce villageois COMMENCE la quête : {"parler_a": "Nom", "paroles": [...]}.
#   "etapes"     : la liste des étapes, dans l'ordre. Chaque étape :
#       "objectif"      : la phrase du journal et du bandeau en haut de l'écran ;
#       "marqueurs"     : les marqueurs posés en ARRIVANT à cette étape : {"Léna": "rendre"} (« ? » doré), "" = enlever ;
#       "parler_a"      : (facultatif) parler à ce villageois FINIT l'étape (il dit "paroles") ;
#       "donner"        : (facultatif) l'objet qu'il faut lui donner (pris dans le sac ; sans lui, il dit "paroles_sans") ;
#       "avoir_objet"   : (facultatif) l'étape est finie dès que cet objet est dans le sac (ex : acheté en boutique).
#   "fin"        : les marqueurs posés quand la quête est TERMINÉE (souvent "" pour tout enlever).
#
# La quête « Le chapeau de Léna » garde ses répliques dans jeu/personnages/emotes.gd (elle existait avant) :
# ici, seulement son titre, ses étapes et ses marqueurs.

class_name DonneesQuetes  # Utilisable partout sous le nom « DonneesQuetes ».
extends RefCounted        # De simples données.

const QUETES := {
	# ------------------------------------------------------------ VALCREUX : la petite quête de démonstration
	"chapeau_lena": {
		"titre": "Le chapeau de Léna",
		"donneur": "Maître Aldren",
		"avant": {"Maître Aldren": "mission", "Léna": "plus_tard"},     # Aldren : « ! » doré ; Léna : « ! » gris.
		"etapes": [
			{"objectif": "Va voir Léna dans la grand-rue, à l'est de la place.",
				"marqueurs": {"Léna": "mission"}},                        # Léna : « ! » doré.
			{"objectif": "Cherche le chapeau rouge de Léna : le vent l'a emporté vers les champs, au sud.",
				"marqueurs": {"Léna": ""}},                               # Plus de marqueur : on cherche.
			{"objectif": "Retourne voir Léna et dis-lui où est son chapeau.",
				"marqueurs": {"Léna": "rendre"}},                         # Léna : « ? » doré.
		],
		"fin": {"Léna": "", "Maître Aldren": ""},                         # Fini : plus aucun marqueur.
	},
	# ------------------------------------------------------------ BAC À SABLE (boutique et journal) : quête d'essai en 3 étapes
	"essai_gateau": {
		"titre": "Un gâteau pour Maëlle",
		"donneur": "Maëlle",
		"recompense": "10 pièces, et l'amitié de la marchande",
		"gain": {"pieces": 10, "amitie": {"Marchande d'essai": 1}},
		"avant": {"Maëlle": "mission"},
		"accepter": {"parler_a": "Maëlle", "paroles": [
			"Bonjour ! J'ai une faim de loup, mais je ne peux pas quitter mon poste.",
			"Tu veux bien m'acheter un gâteau au miel chez la marchande, juste à côté ?",
		]},
		"etapes": [
			{"objectif": "Achète un gâteau au miel chez la Marchande d'essai.",
				"marqueurs": {"Maëlle": ""}, "avoir_objet": "gateau"},
			{"objectif": "Apporte le gâteau au miel à Maëlle.",
				"marqueurs": {"Maëlle": "rendre"}, "parler_a": "Maëlle", "donner": "gateau",
				"paroles": ["Un gâteau au miel ! Merci, merci !", "Va dire à la marchande que son gâteau est délicieux, ça lui fera plaisir."],
				"paroles_sans": ["Tu n'as plus le gâteau ? Retourne en acheter un chez la marchande."]},
			{"objectif": "Va dire à la Marchande d'essai que son gâteau a plu à Maëlle.",
				"marqueurs": {"Marchande d'essai": "rendre"}, "parler_a": "Marchande d'essai",
				"paroles": ["Elle a aimé mon gâteau ? Ça me fait chaud au cœur !", "Tiens, voilà pour ta peine. Et reviens me voir : je te ferai un prix."]},
		],
		"fin": {"Maëlle": "", "Marchande d'essai": ""},
	},
}
