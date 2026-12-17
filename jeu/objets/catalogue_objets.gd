# catalogue_objets.gd : la LISTE de tous les objets qu'on peut ramasser, ranger dans le sac ou dans un coffre.
# Chaque objet a une « fiche » (un petit dictionnaire). Le sac, les coffres et l'affichage lisent ces fiches.
#
# CE QU'ON PEUT METTRE DANS UNE FICHE :
#   "nom"         : le nom affiché (« Pomme »).
#   "pluriel"     : (facultatif) le nom au pluriel (« Pommes »), pour le petit message « +3 Pommes ».
#   "description" : la phrase de la bulle d'info (au survol de la souris).
#   "icone"       : l'image (une icône LPC / RPG), et "region" : le carré de cette image à montrer.
#   "max"         : combien on peut en empiler dans UNE case (décision du 2026-12-07, comme Minecraft) :
#                   PETIT (99) = nourriture, herbes, matériaux ; POTION (20) = potions, remèdes, torches ;
#                   UNIQUE (1) = armes, armures, habits, outils, livres, trésors. La bulle l'affiche : « 12/99 ».
#   "categorie"   : "nourriture", "potion", "livre", "materiau", "outil", "tresor", "monnaie"...
#   "genre"       : le genre pour le son au ramassage ("nourriture", "plante", "bois", "metal", "papier", "pierre", "verre", "tissu").
#   "soin"        : (facultatif) les PV rendus quand on l'utilise (une potion, une pomme...). La bulle l'écrit
#                   dans les EFFETS (« Rend 10 PV »), pas besoin de le répéter dans la description.
#   "texte"       : (livres seulement) ce qu'on lit en ouvrant le livre.
#   "lpc"         : (équipement) chemin de la planche LPC à poser sur le héros ("" si aucune image).
#   "qualite"     : (facultatif, équipement) "commune", "atypique", "rare" ou "epique" ("commune" par défaut).
#
# Les icônes : « 496 pixel art icons for medieval/fantasy RPG » (CC0) et « [LPC] Foods » (voir assets/CREDITS.txt).

class_name CatalogueObjets  # Utilisable partout sous le nom « CatalogueObjets ».
extends RefCounted          # De simples données.

const RPG := "res://assets/graphismes/lpc/objets/icones/rpg/"                                       # Le dossier des icônes RPG (34 x 34).
const FRUITS := "res://assets/graphismes/lpc/objets/nourriture/lpc-food-v2/lpc-food-v2/fruits-veggies.png"  # La planche LPC des fruits.
const CARRE_RPG := Rect2(1, 1, 32, 32)       # Dans une icône RPG de 34 px : le carré de 32 px du milieu.
const PIECES := "pieces"                     # Les pièces : un objet à part (elles vont dans le compteur, pas dans une case).
const PETIT := 99                            # Le maximum par case des petits objets (nourriture, herbes, matériaux).
const POTION := 20                           # Celui des potions et remèdes (et des torches, qui s'usent).
const UNIQUE := 1                            # Armes, armures, habits, outils, livres, trésors : un par case.
const GENRES: Array[String] = ["nourriture", "plante", "bois", "metal", "papier", "pierre", "verre", "tissu"]   # Les genres sonores pour le ramassage.

# Les qualités des armes et équipements : clé -> nom affiché et couleur.
const QUALITES := {
	"commune": {"nom": "Commune", "couleur": Color("#a0a0a0")},    # Gris.
	"atypique": {"nom": "Atypique", "couleur": Color("#5cc04a")},  # Vert.
	"rare": {"nom": "Rare", "couleur": Color("#4a8fe0")},          # Bleu.
	"epique": {"nom": "Épique", "couleur": Color("#b060f0")},      # Violet.
}

# LA LISTE DES OBJETS : identifiant -> fiche.
const OBJETS := {
	# ============================================================ NOURRITURE
	"pomme": {"nom": "Pomme", "pluriel": "Pommes", "categorie": "nourriture", "genre": "nourriture", "max": PETIT, "soin": 5,
		"icone": FRUITS, "region": Rect2(136, 966, 16, 16),                                     # La pomme rouge LPC (agrandie 2 fois dans le sac).
		"description": "Une pomme rouge du verger des champs. Croquante et sucrée."},
	"pain": {"nom": "Miche de pain", "pluriel": "Miches de pain", "categorie": "nourriture", "genre": "nourriture", "max": PETIT, "soin": 10,
		"icone": RPG + "I_C_Bread.png", "region": CARRE_RPG,
		"description": "Une miche encore tiède de la boulangerie d'Odile."},
	"champignon": {"nom": "Cèpe", "pluriel": "Cèpes", "categorie": "nourriture", "genre": "nourriture", "max": PETIT, "soin": 3,
		"icone": RPG + "I_C_Mushroom.png", "region": CARRE_RPG,                                 # Le cèpe.
		"description": "Un cèpe ramassé à la Lisière. Ysolde dit qu'il se mange... cuit."},
	"fromage": {"nom": "Fromage", "pluriel": "Fromages", "categorie": "nourriture", "genre": "nourriture", "max": PETIT, "soin": 8,
		"icone": RPG + "I_C_Cheese.png", "region": CARRE_RPG,
		"description": "Un morceau de fromage de la ferme des Gaudin. Il sent fort."},
	"gateau": {"nom": "Gâteau au miel", "pluriel": "Gâteaux au miel", "categorie": "nourriture", "genre": "nourriture", "max": PETIT, "soin": 25,
		"icone": RPG + "I_C_Pie.png", "region": CARRE_RPG,                                       # Vendu à la boulangerie d'Odile.
		"description": "Un gâteau doré au miel, la fierté de Mère Odile."},
	# ============================================================ POTIONS ET HERBES
	"potion_soin": {"nom": "Potion de soin", "pluriel": "Potions de soin", "categorie": "potion", "genre": "verre", "max": POTION, "soin": 20,
		"icone": RPG + "P_Red01.png", "region": CARRE_RPG,
		"description": "Une fiole rouge préparée par Ysolde. Rend 20 PV."},
	"potion_releve": {"nom": "Potion de relève", "pluriel": "Potions de relève", "categorie": "potion", "genre": "verre", "max": POTION, "releve": 20,   # Relève un allié à terre en combat.
		"icone": RPG + "P_Green01.png", "region": CARRE_RPG,                                                                                                    # Fiole verte distincte de la potion de soin.
		"description": "Une fiole rare. En combat, relève un compagnon à terre avec 20 PV."},
	"sauge": {"nom": "Feuille de sauge", "pluriel": "Feuilles de sauge", "categorie": "materiau", "genre": "plante", "max": PETIT,
		"icone": RPG + "I_Leaf.png", "region": CARRE_RPG,
		"description": "Une feuille de sauge du jardin d'Ysolde. Elle entre dans les remèdes."},
	"trefle": {"nom": "Trèfle à quatre feuilles", "categorie": "tresor", "genre": "plante", "max": UNIQUE,
		"icone": RPG + "I_Clover.png", "region": CARRE_RPG,
		"description": "Un trèfle à quatre feuilles. Pia dirait que ça porte bonheur."},
	# ============================================================ OBJETS DIVERS
	"plume": {"nom": "Plume", "pluriel": "Plumes", "categorie": "materiau", "genre": "tissu", "max": PETIT,
		"icone": RPG + "I_Feather01.png", "region": CARRE_RPG,
		"description": "Une longue plume blanche. Une poule de Margot l'a perdue."},
	"cle_rouillee": {"nom": "Vieille clé", "categorie": "outil", "genre": "metal", "max": UNIQUE,
		"icone": RPG + "I_Key01.png", "region": CARRE_RPG,
		"description": "Une petite clé rouillée. Elle n'ouvre rien... pour l'instant."},
	"gourde": {"nom": "Gourde", "categorie": "outil", "genre": "tissu", "max": UNIQUE,
		"icone": RPG + "I_Water.png", "region": CARRE_RPG,
		"description": "Ta vieille gourde de cuir. Aldren te l'a donnée pour ton premier voyage."},
	"tunique": {"nom": "Tunique de rechange", "categorie": "habit", "genre": "tissu", "max": UNIQUE, "emplacement": "corps", "qualite": "commune",
		"icone": RPG + "A_Clothing01.png", "region": CARRE_RPG,
		"description": "Une tunique propre, raccommodée aux coudes par Aldren."},
	# ============================================================ ÉQUIPEMENT (grand menu : le héros et ses 8 emplacements)
	# Note : « epee_bois » = la planche LPC de l'épée et son icône, recolorées en bois (#59, 16/12). Seule l'ARME portée se voit (16/12).
	"epee_bois": {"nom": "Épée en bois", "categorie": "arme", "genre": "bois", "max": UNIQUE, "emplacement": "arme", "type_arme": "epee", "qualite": "commune",
		"lpc": "res://assets/graphismes/lpc/armes/epee_bois",
		"bonus": {"force": 3}, "icone": RPG + "W_Epee_Bois.png", "region": CARRE_RPG,
		"description": "L'épée d'entraînement qu'Aldren a taillée pour toi. Elle ne coupe pas, mais elle cogne."},
	"pantalon": {"nom": "Pantalon de toile", "categorie": "habit", "genre": "tissu", "max": UNIQUE, "emplacement": "jambes", "qualite": "commune",
		"icone": RPG + "A_Pantalon.png", "region": CARRE_RPG,
		"description": "Un pantalon de toile solide, fait pour les chemins."},
	"bottes": {"nom": "Bottes de marche", "categorie": "habit", "genre": "tissu", "max": UNIQUE, "emplacement": "pieds", "qualite": "commune",
		"icone": RPG + "A_Shoes01.png", "region": CARRE_RPG,
		"description": "De vieilles bottes de cuir, faites à ton pied."},
	"casque_cuir": {"nom": "Casque de cuir", "categorie": "armure", "genre": "tissu", "max": UNIQUE, "emplacement": "tete", "qualite": "commune",
		"bonus": {"defense": 3}, "icone": RPG + "C_Elm01.png", "region": CARRE_RPG,
		"description": "Un casque de cuir bouilli. Il a déjà pris quelques coups."},
	"armure_cuir": {"nom": "Armure de cuir", "categorie": "armure", "genre": "tissu", "max": UNIQUE, "emplacement": "corps", "qualite": "commune",
		"bonus": {"defense": 5}, "icone": RPG + "A_Armour01.png", "region": CARRE_RPG,
		"description": "Une veste de cuir épais, cousue de rivets. Lourde, mais rassurante."},
	# ============================================================ SACS (décision du 08/12 : le sac grandit ; on utilise un meilleur sac)
	"sacoche": {"nom": "Sacoche", "categorie": "outil", "genre": "tissu", "max": UNIQUE, "taille_sac": 20,
		"icone": CatalogueDecors.FERME, "region": Rect2(0, 81, 32, 31),
		"description": "Une sacoche de toile, plus grande que ta besace."},
	"sac_voyage": {"nom": "Sac de voyage", "categorie": "outil", "genre": "tissu", "max": UNIQUE, "taille_sac": 25,
		"icone": CatalogueDecors.FERME, "region": Rect2(0, 81, 32, 31),
		"description": "Un vrai sac de voyageur, avec des sangles de cuir."},
	"grand_sac": {"nom": "Grand sac d'aventurier", "categorie": "outil", "genre": "tissu", "max": UNIQUE, "taille_sac": 30,
		"icone": CatalogueDecors.FERME, "region": Rect2(0, 81, 32, 31),
		"description": "Le sac des Arpenteurs : on y range une maison entière."},
	"torche": {"nom": "Torche", "pluriel": "Torches", "categorie": "outil", "genre": "bois", "max": POTION,               # Les outils de la forge de Brunn.
		"icone": RPG + "I_Torch01.png", "region": CARRE_RPG,
		"description": "Une torche de résine. Elle éclaire les caves et les cryptes."},
	"couteau": {"nom": "Couteau", "pluriel": "Couteaux", "categorie": "outil", "genre": "metal", "max": UNIQUE,
		"icone": RPG + "W_Dagger001.png", "region": CARRE_RPG,
		"description": "Un couteau solide forgé par Brunn. Pour couper les cordes... et le pain."},
	"hachette": {"nom": "Hachette", "pluriel": "Hachettes", "categorie": "outil", "genre": "metal", "max": UNIQUE,
		"icone": RPG + "W_Axe001.png", "region": CARRE_RPG,
		"description": "Une hachette de bûcheron. Brunn dit qu'elle coupe une bûche d'un coup."},
	PIECES: {"nom": "Pièces", "pluriel": "pièces", "categorie": "monnaie", "genre": "metal", "max": 999,
		"icone": RPG + "I_GoldCoin.png", "region": CARRE_RPG,
		"description": "Des pièces de cuivre du royaume de Valtheris."},
	# ============================================================ LIVRES (on peut les LIRE depuis le sac)
	"livre_primordiaux": {"nom": "Les Sept Primordiaux", "categorie": "livre", "genre": "papier", "max": UNIQUE,
		"icone": RPG + "W_Book02.png", "region": CARRE_RPG,
		"description": "Un livre d'images pour enfants, aux coins usés.",
		"texte": "Il y a très longtemps, sept dieux veillaient sur Eryndor. On les appelait les Primordiaux.\n\nAurel, la Lumière, qui fait la loi. Sylve, la Vie, qui fait pousser les forêts. Nyxa, la Nuit, qui donne les rêves. Korrun, la Pierre, qui aime la forge. Ishkar, la Flamme, qui donne le courage. Vaëlis, les Eaux, qui garde la mémoire. Et le septième, dont le nom est effacé de la page.\n\nUn jour, le ciel s'est fendu : c'était la Grande Rupture. Les dieux sont partis.\n\nL'Église de l'Aube enseigne qu'ils reviendront quand le monde sera pur. Sois sage, et prie bien."},
	"livre_guilde": {"nom": "La Guilde des Arpenteurs", "categorie": "livre", "genre": "papier", "max": UNIQUE,
		"icone": RPG + "W_Book04.png", "region": CARRE_RPG,
		"description": "Un petit guide pour les jeunes qui rêvent d'aventure.",
		"texte": "La Guilde des Arpenteurs fut fondée il y a sept cents ans pour fermer les Brèches.\n\nSes membres portent un rang, une lettre comme à l'école : E, D, C, B, A, et enfin S. Un « + » veut dire « en haut du rang » (B+ : presque A). Au-dessus du S, il n'y a qu'une distinction : le « Rang Nation », pour ceux dont la puissance rivalise avec l'armée d'un pays entier. Ce sont des légendes.\n\nLes Brèches portent les mêmes rangs, selon l'énergie mesurée. On entre dans une Brèche de son rang, ou d'un rang au-dessus en équipe.\n\n(Quelqu'un a écrit au crayon, dans la marge : « Et les autres ? »)"},
	"livre_breches": {"nom": "Petit traité des Brèches", "categorie": "livre", "genre": "papier", "max": UNIQUE,
		"icone": RPG + "W_Book06.png", "region": CARRE_RPG,
		"description": "Un vieux traité couvert de notes. L'encre a pâli.",
		"texte": "Une Brèche est une déchirure dans le monde. Derrière, on trouve un donjon, des monstres, et parfois les ruines d'un pays qui n'existe plus.\n\nOn ne sait pas d'où elles viennent. Certains savants disent qu'elles « ressemblent à des rêves ». L'Église interdit ce genre de phrase.\n\nRègle d'or de l'Arpenteur : on n'entre jamais seul dans une Brèche, et on n'y entre jamais la nuit."},
	"livre_val_aube": {"nom": "Histoire du Val d'Aube", "categorie": "livre", "genre": "papier", "max": UNIQUE,
		"icone": RPG + "W_Book01.png", "region": CARRE_RPG,
		"description": "Un gros livre d'histoire, plein de cartes dessinées à la main.",
		"texte": "Le Val d'Aube est la terre de Sylve : des plaines vertes, des champs, des rivières et des forêts si vieilles que leurs arbres ont des noms.\n\nValcreux n'était d'abord qu'une ferme, au bord du Bois des Murmures. Le moulin fut bâti plus tard, quand le blé du val devint le meilleur du royaume.\n\nÀ l'est, Pierrelune garde ses pierres levées. Au nord-est, Hautegarde abrite le siège de la Guilde.\n\nLes anciens disent que le Bois des Murmures parle, les nuits sans vent. Les sages répondent que ce sont les racines qui bougent. Ce qui n'est pas plus rassurant."},
	"carnet_arpenteur": {"nom": "Carnet d'un Arpenteur", "categorie": "livre", "genre": "papier", "max": UNIQUE,
		"icone": RPG + "W_Book05.png", "region": CARRE_RPG,
		"description": "Un carnet de cuir sombre. Les initiales « A. » sont gravées sur la couverture.",
		"texte": "Jour 3. Brèche fermée près de la Vieille Route. Deux loups d'Ombre, un gobelin. Rien de grave.\n\nJour 9. Le rang D m'a été donné. Je ne m'en sens pas plus sage.\n\nJour 40. Les Brèches s'ouvrent plus souvent qu'avant. Personne à Hautegarde ne veut l'entendre.\n\n(Les pages suivantes ont été arrachées. Il ne reste que ces mots, au bas d'une feuille : « ... le petit doit rester à Valcreux. »)"},
	"contes_lisiere": {"nom": "Contes de la Lisière", "categorie": "livre", "genre": "papier", "max": UNIQUE,
		"icone": RPG + "W_Book03.png", "region": CARRE_RPG,
		"description": "Un recueil de contes qu'on raconte aux enfants du village.",
		"texte": "LE ROND DE SYLVE\n\nQuand les champignons poussent en cercle parfait, c'est que Sylve s'est assise là pour se reposer.\n\nIl ne faut jamais marcher dans le cercle. Il ne faut jamais cueillir ses champignons. Et si l'on entend chanter la vieille pierre, il faut saluer, et passer son chemin.\n\nLes enfants qui obéissent grandissent forts. Les autres... grandissent quand même, mais ils font de drôles de rêves."},
	"herbier_ysolde": {"nom": "Herbier de la Lisière", "categorie": "livre", "genre": "papier", "max": UNIQUE,
		"icone": RPG + "W_Book07.png", "region": CARRE_RPG,
		"description": "Un herbier épais, des feuilles séchées collées entre les pages.",
		"texte": "SAUGE : contre la toux et la fatigue. Cueillir le matin, quand la rosée est partie.\n\nTHYM : contre les maux de ventre. Se marie bien avec le lapin.\n\nCÈPE : bon à manger, s'il est cuit. Le chapeau doit être brun, jamais rouge.\n\nAMANITE (rouge à points blancs) : NE PAS MANGER. Même pas un peu. Surtout pas Tobias.\n\nRACINE DE LUNE : JAMAIS après le coucher du soleil. (Ysolde a souligné trois fois.)"},
	"remedes_ysolde": {"nom": "Remèdes de grand-mère", "categorie": "livre", "genre": "papier", "max": UNIQUE,
		"icone": RPG + "W_Book02.png", "region": CARRE_RPG,
		"description": "Un cahier de recettes, d'une écriture penchée.",
		"texte": "POTION DE SOIN (la rouge) : trois feuilles de sauge, une pincée de mousse de Sylve, l'eau qui vient du Bois. Faire chauffer sans bouillir. Chanter doucement (ça ne sert à rien, mais ça passe le temps).\n\nPOUR SANA, CONTRE LA TOUX : miel, thym, et une histoire avant de dormir.\n\nPOUR LES GENS DU VILLAGE QUI ONT PEUR DE MOI : rien. Ça leur passera."},
	# ============================================================ BUTIN DES MONSTRES (voir jeu/combat/donnees_monstres.gd)
	"gelee_verte": {"nom": "Gelée verte", "pluriel": "Gelées vertes", "categorie": "materiau", "genre": "verre", "max": PETIT,
		"icone": RPG + "P_Green01.png", "region": CARRE_RPG,
		"description": "Un morceau de gelée tiède et collante. Ysolde s'en sert dans ses onguents."},
	"aile_chauve_souris": {"nom": "Aile de chauve-souris", "pluriel": "Ailes de chauve-souris", "categorie": "materiau", "genre": "tissu", "max": PETIT,
		"icone": RPG + "I_BatWing.png", "region": CARRE_RPG,
		"description": "Une aile fine comme du parchemin. Elle sent la cave."},
	"soie_araignee": {"nom": "Soie d'araignée", "pluriel": "Soies d'araignée", "categorie": "materiau", "genre": "tissu", "max": PETIT,
		"icone": RPG + "I_Fabric.png", "region": CARRE_RPG,
		"description": "Une pelote de soie solide, tirée d'une araignée des bois."},
	"croc_loup": {"nom": "Croc de loup", "pluriel": "Crocs de loup", "categorie": "materiau", "genre": "pierre", "max": PETIT,
		"icone": RPG + "I_Fang.png", "region": CARRE_RPG,
		"description": "Un croc long et pointu. Brunn le forgeron en fait des pointes de flèche."},
	"fourrure_loup": {"nom": "Fourrure de loup", "pluriel": "Fourrures de loup", "categorie": "materiau", "genre": "tissu", "max": PETIT,
		"icone": RPG + "I_WolfFur.png", "region": CARRE_RPG,
		"description": "Une fourrure grise et chaude. Elle se vend bien avant l'hiver."},
	"viande_crue": {"nom": "Viande crue", "pluriel": "Viandes crues", "categorie": "materiau", "genre": "nourriture", "max": PETIT,
		"icone": RPG + "I_C_RawMeat.png", "region": CARRE_RPG,
		"description": "Un beau morceau de sanglier. À faire cuire avant de le manger."},
	"defense_sanglier": {"nom": "Défense de sanglier", "pluriel": "Défenses de sanglier", "categorie": "materiau", "genre": "pierre", "max": PETIT,
		"icone": RPG + "E_Bones02.png", "region": CARRE_RPG,
		"description": "Une défense recourbée, dure comme la pierre."},
	"dague_rouillee": {"nom": "Dague rouillée", "pluriel": "Dagues rouillées", "categorie": "materiau", "genre": "metal", "max": PETIT,
		"icone": RPG + "W_Dagger001.png", "region": CARRE_RPG,
		"description": "Une dague de gobelin, plus rouillée que tranchante. Le forgeron la rachète pour le métal."},
	"os": {"nom": "Os", "pluriel": "Os", "categorie": "materiau", "genre": "pierre", "max": PETIT,
		"icone": RPG + "I_Bone.png", "region": CARRE_RPG,
		"description": "Un vieil os jauni. Il vient de la Crypte... mieux vaut ne pas y penser."},
	"insigne_gorn": {"nom": "Insigne de Gorn", "categorie": "tresor", "genre": "metal", "max": UNIQUE,
		"icone": RPG + "Ac_Medal01.png", "region": CARRE_RPG,
		"description": "L'insigne cabossé du chef gobelin Gorn. La preuve de ta victoire."},
}


# La fiche d'un objet (vide si l'identifiant est inconnu).
static func fiche(id: String) -> Dictionary:
	return OBJETS.get(id, {})                                    # Le dictionnaire de l'objet.


# Vrai si cet objet existe dans le catalogue.
static func existe(id: String) -> bool:
	return OBJETS.has(id)                                        # Présent dans la liste ?


# Le nom affiché d'un objet (au pluriel si n > 1 et qu'un pluriel est connu).
static func nom(id: String, n := 1) -> String:
	var f := fiche(id)                                           # Sa fiche.
	if n > 1 and f.has("pluriel"):                               # Plusieurs, et un pluriel existe :
		return f["pluriel"]                                      #   le pluriel.
	return f.get("nom", id)                                      # Sinon le nom (ou l'identifiant, s'il est inconnu).


# La phrase de la bulle d'info.
static func description(id: String) -> String:
	return fiche(id).get("description", "")                      # Sa description.


# Combien on peut en empiler dans une seule case (au moins 1).
static func max_pile(id: String) -> int:
	return maxi(1, int(fiche(id).get("max", 1)))                 # Le maximum par pile.


# Les EFFETS d'un objet, pour la bulle (« Rend 10 PV »), ou "" s'il n'en a pas.
static func effets(id: String) -> String:
	var lignes: Array = []                                       # Les effets, un par ligne.
	if soin(id) > 0:                                             # Il soigne :
		lignes.append("Rend %d PV" % soin(id))                   #   « Rend 10 PV ».
	if int(fiche(id).get("taille_sac", 0)) > 0:                  # Un sac : combien de cases il donne.
		lignes.append("Sac de %d cases" % int(fiche(id)["taille_sac"]))
	var place := Equipement.emplacement_de(id)                   # Un équipement :
	if place != "":
		var b := Equipement.texte_bonus(id)                      #   ses bonus (« Défense +2 »)...
		lignes.append(("Se porte : %s" % Equipement.NOMS[place]) + ("  ·  " + b if b != "" else ""))   #   ... et où il se porte.
	return "
".join(lignes)                                     # (rien = pas d'effet)


# La catégorie de l'objet ("livre", "potion"...).
static func categorie(id: String) -> String:
	return fiche(id).get("categorie", "")                        # Sa catégorie.


# Le genre de l'objet pour le son au ramassage (fiche explicite, ou déduit de la catégorie).
static func genre(id: String) -> String:
	var f: Dictionary = fiche(id)                                # La fiche de l'objet.
	if f.has("genre"):                                           # Genre renseigné directement dans la fiche :
		return str(f["genre"])                                   #   on le renvoie tel quel.
	match str(f.get("categorie", "")):                           # Sinon, on le déduit depuis la catégorie :
		"nourriture":                                            #   aliments...
			return "nourriture"                                  #     -> son nourriture.
		"potion":                                                #   potions et fioles...
			return "verre"                                       #     -> son verre.
		"livre":                                                 #   livres et carnets...
			return "papier"                                      #     -> son papier.
		"habit":                                                 #   vêtements...
			return "tissu"                                       #     -> son tissu.
		"outil", "monnaie":                                      #   outils et pièces...
			return "metal"                                       #     -> son métal.
	return ""                                                    # Aucun genre trouvé : son par défaut.


# Vrai si c'est un livre (on peut le lire).
static func est_livre(id: String) -> bool:
	return categorie(id) == "livre" and fiche(id).has("texte")   # Un livre, avec du texte.


# Vrai si c'est un objet important : il sert à l'histoire, il ne se jette pas.
static func important(id: String) -> bool:
	return id in ["pieces", "cle_rouillee", "carnet_arpenteur", "insigne_gorn"]


# Le texte d'un livre ("" si ce n'est pas un livre).
static func texte_livre(id: String) -> String:
	return fiche(id).get("texte", "")                            # Son texte.


# Les PV rendus quand on l'utilise (0 = ne soigne pas).
static func soin(id: String) -> int:
	return int(fiche(id).get("soin", 0))                         # Le soin.


# Le chemin LPC de l'objet à poser sur le héros ("" s'il n'en a pas).
static func lpc(id: String) -> String:
	return str(fiche(id).get("lpc", ""))                         # Le chemin LPC (ou vide).


# La qualité d'un équipement ("commune", "atypique", "rare", "epique"), ou "" si ce n'est pas un équipement.
static func qualite(id: String) -> String:
	if Equipement.emplacement_de(id) == "":                       # Pas un équipement :
		return ""                                                #   aucune qualité.
	return str(fiche(id).get("qualite", "commune"))              # Sa qualité, ou "commune" par défaut.


# La couleur associée à la qualité de l'objet (transparente s'il n'en a pas).
static func couleur_qualite(id: String) -> Color:
	var q := qualite(id)                                         # Sa qualité.
	if q == "" or not QUALITES.has(q):                           # Aucune (ou inconnue) :
		return Color.TRANSPARENT                                 #   transparente.
	return QUALITES[q]["couleur"]                                # La couleur de cette qualité.


static var _icones := {}   # Les icônes déjà fabriquées (identifiant -> texture), pour ne pas les refaire.


# L'icône d'un objet : le carré de l'image (une petite texture « atlas »), ou null s'il est inconnu.
static func icone(id: String) -> Texture2D:
	if _icones.has(id):                                          # Déjà fabriquée :
		return _icones[id]                                       #   on la reprend.
	var f := fiche(id)                                           # Sa fiche.
	if f.is_empty():                                             # Objet inconnu :
		return null                                              #   pas d'icône.
	var image: Texture2D = load(f["icone"])                      # La planche (ou l'icône seule).
	var t := AtlasTexture.new()                                  # Une texture qui ne montre qu'un morceau...
	t.atlas = image                                              # ... de cette image,
	t.region = f.get("region", Rect2(Vector2.ZERO, image.get_size()))   # ... ce carré-là.
	_icones[id] = t                                              # Gardée pour la prochaine fois.
	return t                                                     # L'icône.
