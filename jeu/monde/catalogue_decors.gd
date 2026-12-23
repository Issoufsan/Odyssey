# catalogue_decors.gd : la LISTE de tous les objets de décor (arbres, tonneaux, clôtures, lampadaires...).
# Chaque objet est décrit par une « fiche » (un petit dictionnaire) ; decor.gd lit la fiche et construit l'objet.
#
# OÙ EST L'OBJET ? (comme pour les maisons)
#   La position d'un décor est le coin BAS-GAUCHE de sa « case d'ancrage », sur la ligne du sol.
#   Le dessin est donc AU-DESSUS de ce point (y négatif), et son bas touche cette ligne.
#
# CE QU'ON PEUT METTRE DANS UNE FICHE :
#   "image"      : le fichier d'image (une grande planche LPC).
#   "region"     : le rectangle (x, y, largeur, hauteur) de l'objet dans cette image.
#   "variantes"  : (facultatif) d'autres rectangles de la MÊME image (variante 1, 2...). La variante 0 = "region".
#   "cases"      : les cases que l'objet couvre, comptées depuis la case d'ancrage (0, 0).
#                  x positif = vers la droite, y négatif = vers le haut. (Par défaut : juste [(0, 0)].)
#   "bloque"     : les cases où l'on NE PEUT PAS marcher (par défaut : toutes les "cases" ; [] = on marche dessus).
#   "decalage"   : (facultatif) où poser le coin haut-gauche du dessin. Sinon : centré sur les cases, bas sur le sol.
#   "aligne_tuile" : vrai pour les clôtures : le dessin garde sa place dans sa tuile de 32 px (les barres se raccordent).
#   "descente"   : (avec aligne_tuile) combien de pixels on descend le dessin pour que les poteaux touchent le sol.
#   "haut"       : vrai pour un objet HAUT (arbre, puits...) : sa partie haute devient transparente si le héros est derrière.
#   "pied"       : (avec haut) la hauteur, en pixels, du bas de l'objet qui reste toujours opaque (le tronc...).
#   "au_sol"     : vrai pour un objet tout plat (fleurs, cailloux) : toujours dessiné SOUS les personnages.
#   "sol_libre"  : vrai si le bas visible du dessin ne touche pas exactement le sol (exprès : un poteau de clôture...).
#   "lumiere"    : (facultatif) une lumière : {"position", "rayon", "couleur", "puissance", "scintille", "nuit_seulement"}.
#   "images"     : (facultatif) les rectangles d'une animation (ex : les flammes) ; "vitesse" = images par seconde.
#   "calques"    : (facultatif) d'autres morceaux d'image posés par-dessus : [{"region", "position"}] (position : depuis le coin du dessin).
#   "texte"      : (facultatif) l'objet est « interactif » : le texte affiché quand le héros le regarde.
#   "ombre"      : (facultatif) true / false : a-t-il une ombre au soleil ? Sinon : oui s'il est « haut » ou fait au moins
#                  40 px de haut (sauf objets plats, animés ou d'intérieur). Voir ombres.gd.
#   "categorie"  : "vegetation" ou "village" (pour ranger les objets).

class_name CatalogueDecors
extends RefCounted

# Les grandes planches d'images utilisées (toutes en 32 px, licences LPC : voir les fichiers CREDITS près des images).
const TERRAIN := "res://assets/graphismes/lpc/decors/Atlas/terrain_atlas.png"              # Arbres, rochers, plantes, tombes...
const BASE := "res://assets/graphismes/lpc/decors/Atlas/base_out_atlas.png"                # Tonneaux, foin, torches...
const AK := "res://assets/graphismes/lpc/batiments/atlas_divers/ak's_assets_0.png"         # Arbre rond, stèles, jardinières.
const PANNEAUX := "res://assets/graphismes/lpc/batiments/panneaux_tombes_epouvantail/signpost-outsidestuff_0.png"  # Panneaux, épouvantail, linge.
const VILLE := "res://assets/graphismes/lpc/batiments/ville_exterieur/LPC_city_outside_1/LPC_city_outside/city_outside.png"  # Puits, lampadaire, étals.
const DOSSIER_FERME := "res://assets/graphismes/lpc/divers/ferme_magie_interface/submission_daneeklu/submission_daneeklu/tilesets/"  # La ferme.
const FERME := DOSSIER_FERME + "farming_fishing.png"                                        # Sacs, bois, enclume, caisses de légumes.
const PLANTES := DOSSIER_FERME + "plants.png"                                               # Les légumes du potager.
const CLOTURE := DOSSIER_FERME + "fence.png"                                                # Clôture en rondins.
const PALISSADE := DOSSIER_FERME + "fence_alt.png"                                          # Clôture en planches pointues.
const HERBES := "res://assets/graphismes/lpc/nature/fleurs_plantes_champignons/herbes_hautes_odyssey.png"  # Les hautes herbes : 3 touffes (assemblées depuis plants.png de bluecarrot16).
const FLEURS := "res://assets/graphismes/lpc/decors/fleurs/fleurs_couleurs.png"             # Massifs de fleurs (6 couleurs, 3 dessins chacune).
const POMMIER := "res://assets/graphismes/lpc/decors/arbres/pommier.png"                    # Le petit arbre, avec des pommes.
const FEU := "res://assets/graphismes/lpc/interieurs/cheminee/fireplace_0.png"              # Les flammes animées (4 images).
const MENUISIER := "res://assets/graphismes/lpc/metiers/menuisier/lpc-woodshop/lpc-woodshop/woodshop.png"   # Banc, rondins, chevalet.
const FORGERON := "res://assets/graphismes/lpc/metiers/forgeron/lpc-blacksmith/lpc-blacksmith/blacksmith-smelter.png"  # Forge, enclume, abreuvoir.
# Les planches des INTÉRIEURS (meubles, objets accrochés aux murs, tapis...).
const BOIS_SOMBRE := "res://assets/graphismes/lpc/interieurs/meubles_bois/dark-wood_4.png"   # Meubles en bois sombre : lits, tables, chaises, comptoir...
const MAISON := "res://assets/graphismes/lpc/interieurs/maison_decorations/LPC_house_interior_0/LPC_house_interior/interior.png"  # Armes au mur, placards, tonneaux...
const CHATEAU := "res://assets/graphismes/lpc/interieurs/chateau/castle_2.png"               # Candélabre, bougie, tapis rouge, tableaux.
const TAILLEUR := "res://assets/graphismes/lpc/metiers/tailleur/lpc-tailor/lpc-tailor/tailor.png"  # Tissus, paniers de laine, rouet.
const FENETRES := "res://assets/graphismes/lpc/batiments/portes_fenetres/lpc-windows-doors-v2/lpc-windows-doors-v2/windows-doors.png"  # Fenêtres et portes.
const SOLS := "res://assets/graphismes/lpc/interieurs/sols/lpc-floors/lpc-floors/floors.png"  # Les sols (et les tapis).
const PAINS := "res://assets/graphismes/lpc/objets/nourriture/lpc-food-v2/lpc-food-v2/bread-pastry.png"  # Pains et tartes.
const FERME_BC := "res://assets/graphismes/lpc/divers/ferme_bluecarrot/barn.png"              # [LPC] Farm (bluecarrot16) : ruches, poulailler, meule, baratte.
const ROUE := "res://assets/graphismes/lpc/divers/ferme_bluecarrot/water-wheel.png"         # [LPC] Farm : la roue à aubes animée (4 images de 64 x 96).
const CULTURES := "res://assets/graphismes/lpc/divers/cultures_bluecarrot/crops.png"        # [LPC] Crops (bluecarrot16...) : citrouilles, choux.
const BLE := DOSSIER_FERME + "wheat.png"                                                    # Le champ de blé (bloc de 3 x 3 tuiles).
const MEDIEVAL := "res://assets/graphismes/lpc/ville/decorations_village/decorations-medieval.png"  # [LPC] Medieval Village Decorations (bluecarrot16) : charrettes, foin, bois, outils.
const BOUGIE_ANIMEE := "res://assets/graphismes/lpc/interieurs/bougie_animee/animated-candle.png"  # Une bougie animée (3 images de 32 x 32).

# Quelques formes de cases qui reviennent souvent.
const UNE := [Vector2i(0, 0)]                                                      # 1 case.
const DEUX := [Vector2i(0, 0), Vector2i(1, 0)]                                     # 2 cases côte à côte.
const TROIS := [Vector2i(-1, 0), Vector2i(0, 0), Vector2i(1, 0)]                   # 3 cases, centrées sur l'ancrage.
const CARRE := [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(1, -1)]  # 2 x 2 cases.
const LIGNE_TROIS := [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)]              # 3 cases vers la droite.
const RIEN := []                                                                   # Aucune case bloquée.
const LUEUR_FLAMME := Color(1.0, 0.7, 0.38)                                        # La couleur d'une flamme.
const DEBOUT := [Vector2i(0, 0), Vector2i(0, -1)]                                  # 1 case de large, 2 de haut (un lit).
const DEUX_HAUT := [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, -1), Vector2i(1, -1), Vector2i(2, -1)]  # 3 x 2 cases.

# LA LISTE DES DÉCORS : nom -> fiche.
const DECORS := {
	# ============================================================ VÉGÉTATION
	"chene": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(929, 902, 95, 117),   # Grand chêne feuillu (3 cases de large).
		"cases": TROIS, "bloque": UNE, "haut": true, "pied": 28},                                 # Seul le tronc bloque ; le feuillage s'efface.
	"jeune_arbre": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(867, 931, 60, 90),  # Petit arbre fin.
		"haut": true, "pied": 24},                                                                # Le tronc bloque sa case.
	"pommier": {"categorie": "vegetation", "image": POMMIER, "region": Rect2(0, 0, 60, 90),       # Le petit arbre, avec des pommes rouges.
		"haut": true, "pied": 24},                                                                # Comme le jeune arbre.
	"sapin": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(961, 5, 63, 147),      # Grand sapin (presque 5 cases de haut).
		"haut": true, "pied": 24},                                                                # Le tronc bloque sa case.
	"arbre_rond": {"categorie": "vegetation", "image": AK, "region": Rect2(257, 496, 94, 153),    # Arbre au feuillage rond et doré, avec son ombre.
		"cases": TROIS, "bloque": UNE, "haut": true, "pied": 32},                                 # Seul le tronc bloque.
	"buisson": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(769, 384, 94, 80),   # Gros buisson (3 x 2 cases).
		"variantes": [Rect2(865, 400, 94, 80)],                                                   # Variante 1 : un autre gros buisson.
		"cases": [Vector2i(-1, 0), Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1)]},  # Tout bloque.
	"buisson_rond": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(289, 448, 31, 30)},   # Petite boule de feuillage.
	"buisson_feuillu": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(355, 449, 47, 58)},  # Buisson sombre et touffu.
	"fleurs_rouges": {"categorie": "vegetation", "image": FLEURS, "region": Rect2(0, 0, 32, 32),        # Massif de fleurs rouges.
		"variantes": [Rect2(32, 0, 32, 32), Rect2(64, 0, 32, 32)], "bloque": RIEN, "au_sol": true},     # 3 dessins ; on marche dessus.
	"fleurs_jaunes": {"categorie": "vegetation", "image": FLEURS, "region": Rect2(0, 32, 32, 32),       # Fleurs jaunes.
		"variantes": [Rect2(32, 32, 32, 32), Rect2(64, 32, 32, 32)], "bloque": RIEN, "au_sol": true},   # (pareil)
	"fleurs_bleues": {"categorie": "vegetation", "image": FLEURS, "region": Rect2(0, 64, 32, 32),       # Fleurs bleues.
		"variantes": [Rect2(32, 64, 32, 32), Rect2(64, 64, 32, 32)], "bloque": RIEN, "au_sol": true},   # (pareil)
	"fleurs_blanches": {"categorie": "vegetation", "image": FLEURS, "region": Rect2(0, 96, 32, 32),     # Fleurs blanches.
		"variantes": [Rect2(32, 96, 32, 32), Rect2(64, 96, 32, 32)], "bloque": RIEN, "au_sol": true},   # (pareil)
	"fleurs_violettes": {"categorie": "vegetation", "image": FLEURS, "region": Rect2(0, 128, 32, 32),   # Fleurs violettes.
		"variantes": [Rect2(32, 128, 32, 32), Rect2(64, 128, 32, 32)], "bloque": RIEN, "au_sol": true}, # (pareil)
	"fleurs_roses": {"categorie": "vegetation", "image": FLEURS, "region": Rect2(0, 160, 32, 32),       # Fleurs roses.
		"variantes": [Rect2(32, 160, 32, 32), Rect2(64, 160, 32, 32)], "bloque": RIEN, "au_sol": true}, # (pareil)
	"herbe_haute": {"categorie": "vegetation", "image": HERBES, "region": Rect2(0, 0, 32, 24),          # Touffe de hautes herbes (1 touffe claire).
		"variantes": [Rect2(32, 0, 32, 24), Rect2(64, 0, 32, 24)],                                # 2 touffes claires ; 1 foncée + 1 claire.
		"melange": true,                                                                          # Le dessin change d'une case à l'autre (choix du 2026-12-07).
		"bloque": RIEN, "ecarte": true},                                                          # On marche dedans (elle cache les pieds) ; elle s'écarte au passage.
	"herbe_dense": {"categorie": "vegetation", "image": HERBES, "region": Rect2(64, 0, 32, 24),       # Herbe très haute et dense : bloque le passage, ne s'écarte pas.
		"variantes": [Rect2(32, 0, 32, 24), Rect2(0, 0, 32, 24)],                                # Variantes issues de la même planche d'herbes.
		"melange": true,                                                                          # Change de dessin d'une case à l'autre.
		"calques": [{"region": Rect2(64, 0, 32, 24), "position": Vector2(-3, -7)},                # Deuxième touffe plus haute pour l'effet mur végétal.
			{"region": Rect2(32, 0, 32, 24), "position": Vector2(4, -5)}]},                       # Troisième touffe décalée : garde la collision par défaut.
	"souche": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(391, 395, 50, 41)},   # Grosse souche avec ses racines.
	"souche_petite": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(740, 582, 25, 19)},  # Petite souche.
	"rondins": {"categorie": "vegetation", "image": MENUISIER, "region": Rect2(1, 388, 30, 24), "ombre": true},  # Deux rondins couchés (en biais : ombre de leur forme, pas une tache plate qui les ferait flotter).
	"tas_de_rondins": {"categorie": "vegetation", "image": MENUISIER, "region": Rect2(70, 385, 53, 28), "cases": DEUX, "ombre": true},  # Tas de rondins (2 cases ; en biais : ombre de sa forme).
	"rocher": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(834, 803, 28, 27), "ombre_large": 1.25,    # Rocher gris moyen.
		"variantes": [Rect2(930, 846, 29, 44)]},                                                  # Variante 1 : rocher dressé.
	"rocher_gros": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(866, 753, 61, 43),  # Gros rocher gris (2 cases).
		"variantes": [Rect2(866, 852, 58, 41)], "cases": DEUX},                                   # Variante 1 : rocher plat.
	"rocher_sable": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(834, 689, 61, 45), "cases": DEUX},  # Rocher couleur sable.
	"menhir": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(995, 675, 24, 59)},   # Pierre levée.
	"cailloux": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(864, 803, 95, 27),  # Petits cailloux éparpillés (3 cases).
		"cases": TROIS, "bloque": RIEN, "au_sol": true},                                          # On marche dessus.
	"champignons": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(866, 898, 28, 28),  # Champignons bruns.
		"variantes": [Rect2(834, 994, 28, 28)], "bloque": RIEN},                                  # Variante 1 : amanite rouge. On marche à côté.
	"quenouilles": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(836, 929, 24, 53), "bloque": RIEN},  # Roseaux (bord de l'eau).
	"nenuphars": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(192, 960, 96, 62),  # Nénuphars en fleurs (sur l'eau).
		"cases": TROIS, "bloque": RIEN, "au_sol": true},                                          # Tout plat.
	"pierres_cassees": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(422, 739, 82, 26),  # Débris de pierre.
		"cases": TROIS, "bloque": RIEN, "au_sol": true},                                          # Tout plat.

	# ============================================================ VILLAGE : RÉSERVES
	"tonneau": {"categorie": "village", "image": BASE, "region": Rect2(578, 458, 28, 38)},        # Un tonneau debout.
	"tonneaux": {"categorie": "village", "image": BASE, "region": Rect2(608, 514, 48, 61), "cases": DEUX},  # Trois tonneaux entassés.
	"seau": {"categorie": "village", "image": BASE, "region": Rect2(485, 453, 21, 24)},           # Un seau d'eau.
	"caisse": {"categorie": "village", "image": FERME, "region": Rect2(160, 262, 32, 36)},        # Une caisse en bois.
	"caisses_cerclees": {"categorie": "village", "image": BASE, "region": Rect2(672, 544, 64, 64), "cases": DEUX},  # Grosses caisses cerclées de fer.
	"coffre": {"categorie": "village", "image": BASE, "region": Rect2(608, 584, 32, 24)},         # Un coffre bas.
	"sac": {"categorie": "village", "image": FERME, "region": Rect2(0, 81, 32, 31),               # Un sac de toile.
		"variantes": [Rect2(0, 151, 32, 25)]},                                                    # Variante 1 : sac de grain ouvert.
	"sacs": {"categorie": "village", "image": FERME, "region": Rect2(96, 65, 64, 63),             # Pile de sacs (2 cases).
		"variantes": [Rect2(96, 135, 60, 51)], "cases": DEUX},                                    # Variante 1 : sacs de grain ouverts.
	"caisse_legumes": {"categorie": "village", "image": FERME, "region": Rect2(256, 320, 32, 42),  # Caisse de légumes (7 sortes).
		"variantes": [Rect2(288, 320, 32, 42), Rect2(320, 320, 32, 42), Rect2(352, 320, 32, 42),  # Carottes, choux, concombres,
			Rect2(384, 320, 32, 42), Rect2(416, 320, 32, 42), Rect2(448, 320, 32, 42)]},          # pommes de terre, tomates, maïs.
	"botte_de_foin": {"categorie": "village", "image": BASE, "region": Rect2(355, 658, 57, 78), "cases": CARRE},  # Grosse botte de foin carrée.
	"botte_ronde": {"categorie": "village", "image": TERRAIN, "region": Rect2(0, 848, 32, 47)},  # Botte de paille ronde.
	"bois_de_chauffage": {"categorie": "village", "image": FERME, "region": Rect2(2, 16, 30, 32)},  # Petite pile de bûches.
	"tas_de_bois": {"categorie": "village", "image": FERME, "region": Rect2(103, 5, 52, 55), "cases": DEUX},  # Grand tas de bûches.

	# ============================================================ VILLAGE : PLACE ET MARCHÉ
	"puits": {"categorie": "village", "image": VILLE, "region": Rect2(672, 224, 64, 96),          # Le puits (avec son toit de bois).
		"cases": CARRE, "haut": true, "pied": 40},                                                # 2 x 2 cases ; la poutre du haut s'efface.
	"etal": {"categorie": "village", "image": VILLE, "region": Rect2(0, 390, 128, 184),           # Grand étal sous une toile (4 x 4 cases).
		"cases": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0),                 # Rangée du bas...
			Vector2i(0, -1), Vector2i(1, -1), Vector2i(2, -1), Vector2i(3, -1),                   # ... 2e rangée...
			Vector2i(0, -2), Vector2i(1, -2), Vector2i(2, -2), Vector2i(3, -2),                   # ... 3e rangée...
			Vector2i(0, -3), Vector2i(1, -3), Vector2i(2, -3), Vector2i(3, -3)],                  # ... 4e rangée.
		"haut": true, "pied": 64},                                                                # La toile s'efface quand on passe derrière.
	"etal_marchand": {"categorie": "village", "image": VILLE, "region": Rect2(131, 384, 122, 94),  # Étal de marchand garni (4 x 3 cases).
		"variantes": [Rect2(131, 480, 122, 94)],                                                  # 0 = nourriture, 1 = outils et tissus.
		"cases": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0),                 # Rangée du bas...
			Vector2i(0, -1), Vector2i(1, -1), Vector2i(2, -1), Vector2i(3, -1),                   # ... du milieu...
			Vector2i(0, -2), Vector2i(1, -2), Vector2i(2, -2), Vector2i(3, -2)],                  # ... du haut.
		"haut": true, "pied": 32},                                                                # Le haut s'efface.
	"banc": {"categorie": "village", "image": MENUISIER, "region": Rect2(289, 11, 62, 21), "cases": DEUX},  # Banc de bois (2 cases).
	"panneau": {"categorie": "village", "image": PANNEAUX, "region": Rect2(1, 0, 30, 32),         # Poteau indicateur.
		"variantes": [Rect2(33, 0, 30, 32)], "texte": "Valcreux"},                                # Variante 1 : panneau large. On peut le lire.
	"tableau_quetes": {"categorie": "village", "image": PANNEAUX, "region": Rect2(33, 32, 30, 32),  # Tableau des quêtes (avec des affiches).
		"texte": "Tableau des quêtes"},                                                           # Interactif.
	"panneau_affichage": {"categorie": "village", "image": PANNEAUX, "region": Rect2(1, 32, 30, 32),  # Panneau d'affichage vide.
		"texte": "Rien d'affiché pour l'instant."},                                               # Interactif.
	"lampadaire": {"categorie": "village", "image": VILLE, "region": Rect2(679, 320, 18, 96),     # Lampadaire de fer (3 cases de haut).
		"haut": true, "pied": 32,                                                                 # Le haut s'efface derrière.
		"lumiere": {"position": Vector2(16, -80), "rayon": 120.0, "couleur": Color(1.0, 0.62, 0.32), "puissance": 0.85, "scintille": false, "nuit_seulement": true}},  # Centré sur la vitre, allumé la nuit.
	"torche": {"categorie": "village", "image": BASE, "region": Rect2(988, 719, 8, 74),           # Torche plantée sur un piquet.
		"haut": true, "pied": 32,                                                                 # Le haut s'efface derrière.
		"lumiere": {"position": Vector2(4, -68), "rayon": 90.0, "couleur": LUEUR_FLAMME, "puissance": 1.0, "scintille": true, "nuit_seulement": true}},  # Flamme la nuit.
	"brasero": {"categorie": "village", "image": FEU, "region": Rect2(0, 0, 32, 32),              # Feu de bois sur une grille (animé).
		"images": [Rect2(0, 0, 32, 32), Rect2(32, 0, 32, 32), Rect2(64, 0, 32, 32), Rect2(96, 0, 32, 32)], "vitesse": 8.0,  # 4 images, 8 par seconde.
		"lumiere": {"position": Vector2(16, -14), "rayon": 110.0, "couleur": LUEUR_FLAMME, "puissance": 1.1, "scintille": true, "nuit_seulement": false}},  # Toujours allumé.
	"corde_a_linge": {"categorie": "village", "image": PANNEAUX, "region": Rect2(12, 64, 77, 32),  # Deux poteaux et une corde (3 cases).
		"calques": [{"region": Rect2(28, 102, 50, 20), "position": Vector2(16, 6)}],              # Le linge, accroché sur la corde.
		"cases": TROIS},                                                                          # Tout bloque : le linge et la barre du bas se traversaient (rapport du 12/12).
	"jardiniere": {"categorie": "village", "image": AK, "region": Rect2(160, 426, 32, 22),        # Jardinière fleurie (roses).
		"variantes": [Rect2(192, 426, 32, 22), Rect2(160, 458, 32, 14)]},                         # 1 = orange, 2 = bleue (basse).
	"bac_a_fleurs": {"categorie": "village", "image": VILLE, "region": Rect2(448, 388, 32, 28),   # Bac rond en pierre, herbe.
		"variantes": [Rect2(480, 385, 32, 31)]},                                                  # Variante 1 : avec une plante.
	"pompe": {"categorie": "village", "image": BASE, "region": Rect2(576, 416, 32, 28)},          # Pompe à eau et sa bassine.
	"vasque": {"categorie": "village", "image": BASE, "region": Rect2(544, 416, 32, 32)},         # Petite fontaine de pierre.
	"statue": {"categorie": "village", "image": VILLE, "region": Rect2(608, 128, 32, 66),         # Statue de pierre (un sage encapuchonné).
		"haut": true, "pied": 32},                                                                # Le haut s'efface derrière.
	"colonne": {"categorie": "village", "image": VILLE, "region": Rect2(740, 234, 27, 54)},       # Colonne de pierre (ancienne).

	# ============================================================ VILLAGE : FORGE ET ATELIER
	"enclume": {"categorie": "village", "image": FERME, "region": Rect2(194, 0, 29, 30)},         # Enclume sur sa souche.
	"enclume_forge": {"categorie": "village", "image": FORGERON, "region": Rect2(331, 419, 46, 27)},  # Grosse enclume de forgeron.
	"forge": {"categorie": "village", "image": FORGERON, "region": Rect2(64, 6, 64, 122),         # Four de forge allumé (2 cases, 4 de haut).
		"cases": CARRE, "haut": true, "pied": 48,                                                 # La cheminée s'efface derrière.
		"lumiere": {"position": Vector2(32, -28), "rayon": 100.0, "couleur": LUEUR_FLAMME, "puissance": 1.0, "scintille": true, "nuit_seulement": false}},  # Toujours allumé.
	"abreuvoir": {"categorie": "village", "image": FORGERON, "region": Rect2(646, 432, 57, 38), "cases": DEUX},  # Bac d'eau en bois.
	"etabli": {"categorie": "village", "image": FORGERON, "region": Rect2(258, 482, 61, 38), "cases": DEUX},  # Établi avec ses outils.
	"chevalet": {"categorie": "village", "image": MENUISIER, "region": Rect2(197, 74, 27, 32)},   # Chevalet de menuisier.

	# ============================================================ VILLAGE : POTAGER ET CHAMPS
	"culture": {"categorie": "village", "image": PLANTES, "region": Rect2(2, 217, 26, 36),        # Plant de tomates.
		"variantes": [Rect2(66, 231, 24, 23), Rect2(129, 221, 31, 33), Rect2(164, 228, 27, 25),   # 1 chou, 2 poivrons, 3 courgette,
			Rect2(96, 225, 31, 28), Rect2(33, 226, 31, 27)],                                      # 4 artichaut, 5 haricots.
		"bloque": RIEN},                                                                          # On marche entre les plants.
	"mais": {"categorie": "village", "image": PLANTES, "region": Rect2(194, 193, 28, 62), "bloque": RIEN},  # Grand pied de maïs.
	"semis": {"categorie": "village", "image": PLANTES, "region": Rect2(35, 299, 26, 18),         # Petite butte de terre semée.
		"bloque": RIEN, "au_sol": true},                                                          # Tout plat.
	# --- Champs et moulin (ajoutés le 2026-12-05) ---
	"ble": {"categorie": "village", "image": BLE, "region": Rect2(0, 64, 32, 32),                # Champ de blé : 9 morceaux (0 = coin haut-gauche...
		"variantes": [Rect2(32, 64, 32, 32), Rect2(64, 64, 32, 32), Rect2(0, 96, 32, 32), Rect2(32, 96, 32, 32),  # ... 1 haut, 2 coin haut-droit, 3 gauche, 4 milieu,
			Rect2(64, 96, 32, 32), Rect2(0, 128, 32, 32), Rect2(32, 128, 32, 32), Rect2(64, 128, 32, 32)],  # 5 droite, 6 coin bas-gauche, 7 bas, 8 coin bas-droit).
		"au_sol": true, "bloque": RIEN},                                                          # Plat (la clôture du champ empêche d'y entrer).
	"citrouille": {"categorie": "village", "image": CULTURES, "region": Rect2(864, 224, 32, 32),  # Grosse citrouille sur sa tige.
		"variantes": [Rect2(864, 161, 32, 27)], "bloque": RIEN},                                  # Variante 1 : plus petite. On marche entre.
	"chou": {"categorie": "village", "image": CULTURES, "region": Rect2(98, 550, 30, 22),         # Un chou vert.
		"variantes": [Rect2(160, 553, 31, 20), Rect2(65, 549, 31, 23)], "bloque": RIEN},          # 1 = chou rouge, 2 = salade.
	"roue_a_aubes": {"categorie": "village", "image": ROUE, "region": Rect2(0, 0, 64, 96),        # La roue à aubes du moulin (animée).
		"images": [Rect2(0, 0, 64, 96), Rect2(0, 96, 64, 96), Rect2(0, 192, 64, 96), Rect2(0, 288, 64, 96)], "vitesse": 5.0,  # 4 images.
		"cases": DEUX, "texte": "La grande roue tourne, poussée par l'eau de l'étang. Ploc... ploc... ploc..."},  # 2 cases ; on peut la regarder.
	"ruche": {"categorie": "village", "image": FERME_BC, "region": Rect2(225, 1017, 31, 39),     # Ruche de paille tressée.
		"variantes": [Rect2(193, 1025, 31, 31), Rect2(257, 1012, 31, 44)],                        # 1 = petite, 2 = haute.
		"texte": "Des ruches de paille. Ça bourdonne... Mieux vaut ne pas y mettre la main."},     # On peut la regarder.
	"poulailler": {"categorie": "village", "image": FERME_BC, "region": Rect2(200, 1060, 47, 88),  # Petit poulailler de bois sur pattes.
		"cases": DEUX, "haut": true, "pied": 40,                                                  # 2 cases ; le toit s'efface derrière.
		"texte": "Le poulailler des Gaudin. Ça caquette à l'intérieur."},                         # On peut le regarder.
	"meule_de_foin": {"categorie": "village", "image": FERME_BC, "region": Rect2(230, 1167, 51, 69),  # Grande meule de foin.
		"cases": DEUX, "haut": true, "pied": 32},                                                 # 2 cases ; le haut s'efface derrière.
	"baratte": {"categorie": "interieur", "image": FERME_BC, "region": Rect2(99, 1254, 25, 46)},  # Baratte à beurre.
	"presse_fromage": {"categorie": "interieur", "image": FERME_BC, "region": Rect2(192, 1251, 32, 49)},  # Presse à fromage.
	# (La poule n'est plus un décor immobile : c'est un vrai animal qui se promène, voir monde/animal.gd.)
	"ponton": {"categorie": "village", "image": BASE, "region": Rect2(704, 608, 96, 64),          # Ponton de pêche (planches + pieux, 3 cases).
		"cases": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, -1), Vector2i(1, -1), Vector2i(2, -1)],  # Le plancher (haut) et les pieux (bas).
		"bloque": RIEN, "au_sol": true, "decalage": Vector2(0, -64)},                             # Plat : on marche sur le plancher.
	"lavoir": {"categorie": "village", "image": BASE, "region": Rect2(544, 384, 32, 32),          # Bassin de pierre (le lavoir).
		"texte": "Le lavoir. L'eau est fraîche ; on y lave le linge du hameau."},                 # On peut le regarder.
	"meule_pierre": {"categorie": "interieur", "image": FORGERON, "region": Rect2(256, 368, 32, 26)},  # Meule de pierre ronde (posée à plat).
	"meule_a_aiguiser": {"categorie": "interieur", "image": MENUISIER, "region": Rect2(128, 192, 32, 32)},  # Grosse meule sur son bâti.
	"epouvantail": {"categorie": "village", "image": PANNEAUX, "region": Rect2(96, 3, 32, 61)},   # Épouvantail au chapeau rouge.

	# ============================================================ VILLAGE : CIMETIÈRE
	"tombe": {"categorie": "village", "image": AK, "region": Rect2(2, 385, 61, 94),               # Tombe avec sa stèle et sa terre (2 x 3 cases).
		"cases": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(1, -1), Vector2i(0, -2), Vector2i(1, -2)],  # Tout bloque.
		"ombre": false},                                                                          # Surtout de la terre à plat : pas d'ombre de silhouette.
	"stele": {"categorie": "village", "image": AK, "region": Rect2(64, 384, 32, 32),              # Pierre tombale arrondie.
		"variantes": [Rect2(98, 386, 28, 27), Rect2(128, 384, 32, 64), Rect2(74, 436, 47, 44)]},  # 1 sombre, 2 haute, 3 ornée.
	"stele_ancienne": {"categorie": "village", "image": TERRAIN, "region": Rect2(449, 678, 30, 46),  # Vieille pierre tombale grise.
		"variantes": [Rect2(515, 674, 26, 49)]},                                                  # Variante 1 : stèle à plaque.
	"croix": {"categorie": "village", "image": TERRAIN, "region": Rect2(481, 678, 30, 45)},       # Croix de pierre.
	"croix_tombe": {"categorie": "village", "image": PANNEAUX, "region": Rect2(69, 0, 22, 32),    # Petite croix de bois sur un tertre.
		"variantes": [Rect2(69, 32, 22, 32)]},                                                    # Variante 1 : croix de fer.

	# ============================================================ CLÔTURES ET MURETS (à poser en ligne avec Decor.poser_ligne)
	"cloture_h": {"categorie": "village", "image": CLOTURE, "region": Rect2(0, 0, 32, 32),        # Clôture horizontale : 0 = bout gauche,
		"variantes": [Rect2(32, 0, 32, 32), Rect2(64, 0, 32, 32)],                                # 1 = milieu, 2 = bout droit.
		"aligne_tuile": true, "descente": 6},                                                     # Les barres se raccordent d'une case à l'autre.
	"cloture_v": {"categorie": "village", "image": CLOTURE, "region": Rect2(64, 32, 32, 32),      # Clôture verticale : 0 = haut,
		"variantes": [Rect2(32, 32, 32, 32), Rect2(0, 32, 32, 32)],                               # 1 = milieu, 2 = bas.
		"aligne_tuile": true, "descente": 6, "sol_libre": true},                                  # La barre descend dans la case du dessous (exprès).
	"cloture_coin": {"categorie": "village", "image": CLOTURE, "region": Rect2(0, 64, 32, 32),    # Coins : 0 = haut-gauche, 1 = haut-droit,
		"variantes": [Rect2(64, 64, 32, 32), Rect2(0, 128, 32, 32), Rect2(64, 128, 32, 32)],      # 2 = bas-gauche, 3 = bas-droit.
		"aligne_tuile": true, "descente": 6, "sol_libre": true},                                  # (les coins du haut ont une barre qui descend)
	"portail": {"categorie": "village", "image": CLOTURE, "region": Rect2(0, 160, 96, 32),        # Portail de clôture (3 cases).
		"cases": LIGNE_TROIS, "bloque": [Vector2i(0, 0), Vector2i(2, 0)],                         # On passe par le milieu.
		"aligne_tuile": true, "descente": 6,                                                      # Se raccorde aux clôtures horizontales.
		"battant": Rect2(32, 0, 32, 32)},                                                        # Le battant (dans le dessin) : il s'ouvre quand le héros arrive (rapport du 08/12).
	"palissade_h": {"categorie": "village", "image": PALISSADE, "region": Rect2(0, 0, 32, 32),    # Palissade de planches : 0 = gauche,
		"variantes": [Rect2(32, 0, 32, 32), Rect2(64, 0, 32, 32)],                                # 1 = milieu, 2 = droite.
		"aligne_tuile": true, "descente": 6},                                                     # Comme la clôture.
	"palissade_v": {"categorie": "village", "image": PALISSADE, "region": Rect2(64, 32, 32, 32),  # Palissade verticale : 0 = haut,
		"variantes": [Rect2(32, 32, 32, 32), Rect2(0, 32, 32, 32)],                               # 1 = milieu, 2 = bas.
		"aligne_tuile": true, "descente": 6, "sol_libre": true},                                  # Comme la clôture verticale.
	"muret": {"categorie": "village", "image": TERRAIN, "region": Rect2(640, 896, 32, 32),        # Muret de pierre : 0 = bout gauche,
		"variantes": [Rect2(672, 896, 32, 32), Rect2(704, 896, 32, 32)]},                         # 1 = milieu, 2 = bout droit.

	# ============================================================ INTÉRIEURS : CHAMBRE ET SALLE
	"lit": {"categorie": "interieur", "image": BOIS_SOMBRE, "region": Rect2(448, 417, 32, 63),    # Lit d'une place (couverture brune).
		"variantes": [Rect2(416, 417, 32, 63), Rect2(480, 417, 32, 63)], "cases": DEBOUT},       # 1 = couverture rouge, 2 = draps blancs. 1 x 2 cases.
	"table_longue": {"categorie": "interieur", "image": BOIS_SOMBRE, "region": Rect2(0, 233, 96, 43), "cases": LIGNE_TROIS},  # Longue table (3 cases).
	"table_ronde": {"categorie": "interieur", "image": BOIS_SOMBRE, "region": Rect2(225, 227, 63, 54), "cases": CARRE},   # Table ronde (2 x 2 cases).
	"grande_table": {"categorie": "interieur", "image": BOIS_SOMBRE, "region": Rect2(136, 176, 80, 80), "cases": CARRE},  # Grande table carrée (2 x 2 cases).
	"petite_table": {"categorie": "interieur", "image": MAISON, "region": Rect2(416, 64, 32, 32)},   # Petit guéridon (1 case).
	"banc_long": {"categorie": "interieur", "image": BOIS_SOMBRE, "region": Rect2(328, 258, 80, 25), "cases": LIGNE_TROIS},  # Banc de taverne (3 cases).
	"tabouret": {"categorie": "interieur", "image": BOIS_SOMBRE, "region": Rect2(451, 232, 25, 20),  # Tabouret rond.
		"variantes": [Rect2(484, 229, 25, 26)]},                                                  # Variante 1 : tabouret plus haut.
	"chaise": {"categorie": "interieur", "image": BOIS_SOMBRE, "region": Rect2(387, 480, 26, 32),  # Chaise : 0 = tournée vers le bas,
		"variantes": [Rect2(419, 488, 26, 24), Rect2(389, 512, 22, 32), Rect2(421, 512, 22, 32)]},  # 1 = vers le haut, 2 = vers la droite, 3 = vers la gauche.
	"commode": {"categorie": "interieur", "image": BOIS_SOMBRE, "region": Rect2(64, 306, 64, 46),  # Commode à tiroirs (2 cases).
		"variantes": [Rect2(0, 304, 64, 48)], "cases": DEUX},                                     # Variante 1 : à étagères.
	"horloge": {"categorie": "interieur", "image": BOIS_SOMBRE, "region": Rect2(263, 748, 18, 71)},  # Grande horloge à balancier.
	"placard": {"categorie": "interieur", "image": MAISON, "region": Rect2(0, 192, 32, 64),       # Meuble haut contre le mur : 0 = placard,
		"variantes": [Rect2(32, 192, 32, 64), Rect2(64, 192, 32, 64), Rect2(96, 192, 32, 64)]},  # 1 = livres, 2 = vaisselle, 3 = tiroirs.
	"coffre_bois": {"categorie": "interieur", "image": MAISON, "region": Rect2(420, 32, 27, 32)},   # Petit coffre de bois.
	"tonneau_debout": {"categorie": "interieur", "image": MAISON, "region": Rect2(421, 1, 26, 31)},  # Tonneau cerclé, debout.
	"tonneaux_couches": {"categorie": "interieur", "image": MAISON, "region": Rect2(35, 267, 60, 44), "cases": DEUX},  # Tonneaux couchés en pile (2 cases).
	"grande_caisse": {"categorie": "interieur", "image": MAISON, "region": Rect2(96, 261, 32, 56)},  # Haute caisse cerclée.
	"armures": {"categorie": "interieur", "image": MAISON, "region": Rect2(288, 96, 64, 32), "cases": DEUX},  # Armures et casques sur un banc (2 cases).
	"ratelier_lances": {"categorie": "interieur", "image": MAISON, "region": Rect2(192, 258, 32, 62)},  # Râtelier de lances.
	"comptoir": {"categorie": "interieur", "image": BOIS_SOMBRE, "region": Rect2(96, 12, 32, 46),  # Morceau de comptoir : 0 = bout gauche, 1 = milieu,
		"variantes": [Rect2(112, 12, 32, 46), Rect2(128, 12, 32, 46), Rect2(192, 7, 32, 51),      # 1 = milieu (centre du comptoir 96..160, sans bord), 2 = bout droit (son bord droit), 3 = évier,
			Rect2(224, 12, 32, 46), Rect2(256, 12, 32, 46), Rect2(288, 0, 32, 58)]},              # 4 = fourneau, 5 = planche à herbes, 6 = boîte à pain. 1 case (le dessus dépasse un peu au-dessus).
	"four_fonte": {"categorie": "interieur", "image": MAISON, "region": Rect2(192, 160, 32, 26),  # Petit four de fonte allumé.
		"variantes": [Rect2(224, 160, 32, 26)]},                                                  # Variante 1 : un autre feu.
	"cheminee": {"categorie": "interieur", "image": FEU, "region": Rect2(44, 42, 72, 70), "cases": DEUX},  # Cheminée de briques (vide : on y pose les flammes).
	"flammes_cheminee": {"categorie": "interieur", "image": FEU, "region": Rect2(0, 0, 32, 32),   # Le feu DANS la cheminée (à poser sur la même case).
		"images": [Rect2(0, 0, 32, 32), Rect2(32, 0, 32, 32), Rect2(64, 0, 32, 32), Rect2(96, 0, 32, 32)], "vitesse": 8.0,  # 4 images, 8 par seconde.
		"decalage": Vector2(16, -48), "sol_libre": true, "bloque": RIEN,                          # Placé dans l'ouverture (la cheminée bloque déjà).
		"lumiere": {"position": Vector2(32, -30), "rayon": 150.0, "couleur": LUEUR_FLAMME, "puissance": 1.2, "scintille": true, "nuit_seulement": false}},  # Toujours allumé.
	"candelabre": {"categorie": "interieur", "image": CHATEAU, "region": Rect2(64, 455, 32, 71),  # Grand chandelier de fer (5 bougies).
		"lumiere": {"position": Vector2(16, -64), "rayon": 120.0, "couleur": Color(1.0, 0.8, 0.5), "puissance": 1.0, "scintille": true, "nuit_seulement": false}},  # Toujours allumé.
	"bougie": {"categorie": "interieur", "image": CHATEAU, "region": Rect2(171, 545, 10, 21), "bloque": RIEN,  # Une bougie (à poser sur une table).
		"lumiere": {"position": Vector2(16, -20), "rayon": 80.0, "couleur": Color(1.0, 0.78, 0.48), "puissance": 0.9, "scintille": true, "nuit_seulement": false}},  # Toujours allumée.

	# ============================================================ INTÉRIEURS : SUR LES TABLES (ne bloquent rien : la table bloque déjà)
	"pain": {"categorie": "interieur", "image": PAINS, "region": Rect2(71, 7, 21, 20), "bloque": RIEN,  # Une baguette.
		"variantes": [Rect2(196, 10, 23, 17), Rect2(227, 9, 26, 19), Rect2(225, 35, 31, 27),      # 1 = miche ronde, 2 = pain long, 3 = trois pains,
			Rect2(160, 65, 31, 31), Rect2(388, 8, 24, 19)]},                                      # 4 = pains croisés, 5 = tarte.
	"bouteilles": {"categorie": "interieur", "image": MAISON, "region": Rect2(202, 1, 16, 15), "bloque": RIEN,  # Deux bouteilles.
		"variantes": [Rect2(172, 1, 8, 14)]},                                                     # Variante 1 : une seule bouteille.

	# ============================================================ INTÉRIEURS : AU MUR (plats, dessinés sous les personnages, ne bloquent rien)
	"epees_murales": {"categorie": "interieur", "image": MAISON, "region": Rect2(226, 3, 30, 26), "bloque": RIEN, "au_sol": true,  # Deux épées croisées au mur.
		"variantes": [Rect2(256, 5, 32, 14), Rect2(226, 34, 29, 26)]},                            # 1 = hache et épée, 2 = deux arcs.
	"bouclier": {"categorie": "interieur", "image": MAISON, "region": Rect2(263, 36, 18, 22), "bloque": RIEN, "au_sol": true},  # Un vieux bouclier.
	"cordes": {"categorie": "interieur", "image": MAISON, "region": Rect2(288, 2, 32, 29), "bloque": RIEN, "au_sol": true},    # Cordes enroulées.
	"carte_murale": {"categorie": "interieur", "image": MAISON, "region": Rect2(289, 66, 31, 30), "bloque": RIEN, "au_sol": true},  # Cartes et papiers épinglés.
	"sacs_suspendus": {"categorie": "interieur", "image": MAISON, "region": Rect2(321, 64, 30, 30), "bloque": RIEN, "au_sol": true},  # Gourdes et sacs pendus.
	"horloge_murale": {"categorie": "interieur", "image": MAISON, "region": Rect2(40, 320, 17, 32), "bloque": RIEN, "au_sol": true},  # Petite horloge.
	"tableau": {"categorie": "interieur", "image": CHATEAU, "region": Rect2(168, 328, 80, 24), "bloque": RIEN, "au_sol": true,  # Paysage encadré.
		"cases": LIGNE_TROIS},                                                                    # (3 cases de large)
	"fenetre": {"categorie": "interieur", "image": FENETRES, "region": Rect2(225, 289, 30, 44), "bloque": RIEN, "au_sol": true},  # Fenêtre à rideaux.
	"vitrail": {"categorie": "interieur", "image": CHATEAU, "region": Rect2(128, 485, 32, 59), "bloque": RIEN, "au_sol": true},  # Haute fenêtre en arc (chapelle).
	"porte_close": {"categorie": "interieur", "image": FENETRES, "region": Rect2(0, 832, 32, 48), "bloque": RIEN, "au_sol": true,  # Porte fermée (vers une chambre).
		"variantes": [Rect2(129, 833, 30, 47)]},                                                  # Variante 1 : porte cloutée.
	"planche_outils": {"categorie": "interieur", "image": MENUISIER, "region": Rect2(2, 225, 60, 30), "bloque": RIEN, "au_sol": true,  # Planche d'outils (2 cases).
		"variantes": [Rect2(66, 225, 60, 30)], "cases": DEUX},                                    # Variante 1 : pinces et ciseaux.
	"outils_muraux": {"categorie": "interieur", "image": FORGERON, "region": Rect2(515, 626, 58, 14), "bloque": RIEN, "au_sol": true,  # Fers et pinces sur une barre.
		"variantes": [Rect2(579, 630, 58, 10)], "cases": DEUX},                                   # Variante 1 : marteaux.
	"tissus": {"categorie": "interieur", "image": TAILLEUR, "region": Rect2(7, 323, 25, 61)},     # Étagère de rouleaux de tissu (contre le mur).

	# ============================================================ INTÉRIEURS : PAR TERRE (tapis, taches : on marche dessus)
	"tapis": {"categorie": "interieur", "image": SOLS, "region": Rect2(694, 86, 52, 52), "bloque": RIEN, "au_sol": true,  # Petit tapis rouge (2 x 2).
		"variantes": [Rect2(880, 82, 64, 60), Rect2(880, 242, 64, 60)], "cases": DEUX},           # 1 = tapis doré, 2 = tapis violet.
	"tapis_long": {"categorie": "interieur", "image": SOLS, "region": Rect2(0, 866, 96, 30), "bloque": RIEN, "au_sol": true,  # Long tapis (3 cases).
		"variantes": [Rect2(0, 834, 96, 31), Rect2(0, 897, 95, 31)], "cases": LIGNE_TROIS},       # 1 = vert, 2 = bleu.
	"tapis_rouge": {"categorie": "interieur", "image": CHATEAU, "region": Rect2(0, 128, 96, 96), "bloque": RIEN, "au_sol": true,  # Grand tapis rouge (3 x 3).
		"cases": LIGNE_TROIS},                                                                    # (centré sur 3 cases)
	"tache": {"categorie": "interieur", "image": SOLS, "region": Rect2(384, 2018, 31, 30), "bloque": RIEN, "au_sol": true},  # Tache sur le plancher.

	# ============================================================ INTÉRIEURS : MÉTIERS
	"foyer_forge": {"categorie": "interieur", "image": FORGERON, "region": Rect2(64, 352, 64, 64),  # Foyer de forge : braises qui rougeoient (animé).
		"images": [Rect2(64, 352, 64, 64), Rect2(128, 352, 64, 64), Rect2(192, 352, 64, 64)], "vitesse": 4.0, "cases": CARRE,  # 3 images ; 2 x 2 cases.
		"lumiere": {"position": Vector2(32, -30), "rayon": 170.0, "couleur": Color(1.0, 0.55, 0.25), "puissance": 1.3, "scintille": true, "nuit_seulement": false}},  # Toujours allumé.
	"bac_trempe": {"categorie": "interieur", "image": FORGERON, "region": Rect2(513, 416, 62, 32), "cases": DEUX},  # Bac d'eau pour tremper le fer.
	"table_outils": {"categorie": "interieur", "image": FORGERON, "region": Rect2(322, 480, 61, 64), "cases": CARRE},  # Établi couvert d'outils (2 x 2).
	"ratelier_armes": {"categorie": "interieur", "image": FORGERON, "region": Rect2(384, 483, 63, 61), "cases": CARRE,  # Chevalet d'armes (2 x 2).
		"variantes": [Rect2(449, 483, 63, 61)]},                                                  # Variante 1 : un autre chargement.
	"ratelier_fers": {"categorie": "interieur", "image": FORGERON, "region": Rect2(513, 492, 60, 50), "cases": DEUX,  # Râtelier de fers et pinces.
		"variantes": [Rect2(579, 492, 58, 50)]},                                                  # Variante 1 : marteaux.
	"charbon": {"categorie": "interieur", "image": FORGERON, "region": Rect2(263, 195, 113, 52), "cases": LIGNE_TROIS},  # Tas de charbon (tout le tas : avant, il était coupé en deux).
	"orgue": {"categorie": "interieur", "image": BOIS_SOMBRE, "region": Rect2(161, 832, 95, 85), "cases": DEUX_HAUT},  # Orgue à tuyaux (3 x 2).
	"banc_eglise": {"categorie": "interieur", "image": BOIS_SOMBRE, "region": Rect2(3, 800, 92, 32), "cases": LIGNE_TROIS,  # Banc de chapelle, vu de dos.
		"variantes": [Rect2(99, 803, 92, 29)]},                                                   # Variante 1 : plus simple.
	"chaise_haute": {"categorie": "interieur", "image": BOIS_SOMBRE, "region": Rect2(326, 962, 24, 49)},  # Chaise gothique à haut dossier.
	"panier_laine": {"categorie": "interieur", "image": TAILLEUR, "region": Rect2(192, 288, 32, 26),  # Panier de pelotes.
		"variantes": [Rect2(224, 288, 32, 32), Rect2(256, 288, 32, 26)]},                         # D'autres couleurs.
	"table_couture": {"categorie": "interieur", "image": TAILLEUR, "region": Rect2(384, 334, 64, 50), "cases": DEUX},  # Table de couture (2 cases).
	"rouet": {"categorie": "interieur", "image": TAILLEUR, "region": Rect2(32, 2, 30, 30)},       # Rouet à filer.

	# ============================================================ LA LISIÈRE (forêt, cabane d'Ysolde, oratoire) : ajoutés le 2026-12-05
	"vieux_chene": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(929, 902, 95, 117),   # Le Vieux Chêne : le dessin du chêne, que la carte AGRANDIT 2 fois (scale).
		"decalage": Vector2(-40, -117),                                                           # Recentré pour qu'une fois agrandi, le tronc soit sur la case d'ancrage.
		"cases": [Vector2i(-1, 0), Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, -1)],              # Le gros tronc (une fois agrandi)...
		"haut": true, "pied": 28},                                                                # ... bloque ; le feuillage s'efface.
	"pilier_lierre": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(640, 387, 32, 93),  # Vieux pilier de pierre couvert de lierre.
		"haut": true, "pied": 32},                                                                # Le haut s'efface si le héros passe derrière.
	"pilier_brise": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(608, 485, 32, 91),   # Pilier de pierre fendu (l'oratoire de Sylve).
		"haut": true, "pied": 32},                                                                # (pareil)
	"simples": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(295, 839, 19, 21),   # Herbes médicinales (jardin de simples).
		"variantes": [Rect2(357, 809, 18, 21), Rect2(328, 842, 12, 20)], "bloque": RIEN},         # 3 sortes ; on marche à côté sans être gêné.
	"buisson_baies": {"categorie": "vegetation", "image": TERRAIN, "region": Rect2(417, 864, 31, 30),  # Buisson couvert de baies rouges.
		"texte": "Des baies bien mûres. Ysolde dit qu'il ne faut manger que les rouges... ou était-ce les noires ?"},  # On peut le regarder.
	"herbes_sechees": {"categorie": "interieur", "image": TERRAIN, "region": Rect2(357, 809, 18, 21), "bloque": RIEN, "au_sol": true,  # Bouquet d'herbes qui sèche, pendu au mur.
		"variantes": [Rect2(295, 839, 19, 21), Rect2(384, 873, 31, 20)]},                         # 3 bouquets différents (herbes du terrain LPC).
	"fioles": {"categorie": "interieur", "image": MAISON, "region": Rect2(289, 128, 31, 16), "bloque": RIEN,  # Fioles vertes, bleues et bocaux (sur une table).
		"variantes": [Rect2(225, 128, 30, 17)]},                                                  # Variante 1 : un sac d'herbes et des bocaux.
	"marmite": {"categorie": "interieur", "image": MAISON, "region": Rect2(257, 128, 15, 17), "bloque": RIEN},  # Petite marmite de fonte (le « chaudron »).
	"alambic": {"categorie": "interieur", "image": MAISON, "region": Rect2(0, 354, 64, 60), "cases": DEUX},  # Table d'herboriste avec alambic et brûleur.
	"table_bougie": {"categorie": "interieur", "image": MAISON, "region": Rect2(64, 352, 32, 30),  # Petite table avec une coupelle allumée.
		"lumiere": {"position": Vector2(16, -24), "rayon": 70.0, "couleur": LUEUR_FLAMME, "puissance": 0.8, "scintille": true, "nuit_seulement": false}},  # Toujours allumée.
	"mortier": {"categorie": "interieur", "image": MAISON, "region": Rect2(96, 399, 18, 17), "bloque": RIEN},  # Mortier et pilon (sur une table).

	# ============================================================ VILLAGE PLUS VIVANT (ajoutés le 2026-12-06 : fin d'été, début d'automne)
	# (Planche « decorations-medieval » : son fond vert olive n'est QUE dans les cases vides ; les rectangles ci-dessous l'évitent.)
	"brouette": {"categorie": "village", "image": MEDIEVAL, "region": Rect2(196, 514, 82, 62), "cases": DEUX,  # Une brouette de bois (2 cases).
		"texte": "Une brouette pleine de terre. Quelqu'un a laissé le travail en plan."},       # On peut la regarder.
	"charrette": {"categorie": "village", "image": MEDIEVAL, "region": Rect2(224, 708, 64, 55), "cases": DEUX,  # Une charrette à bras, vide (2 cases).
		"texte": "Une vieille charrette. Une roue est fendue : elle attend le charron de Hautegarde."},  # On peut la regarder.
	"charrette_foin": {"categorie": "village", "image": MEDIEVAL, "region": Rect2(136, 739, 80, 55), "cases": DEUX,  # Une charrette pleine de foin, et sa fourche.
		"texte": "Une charrette chargée de foin. L'automne approche : on remplit les granges."},   # On peut la regarder.
	"bottes_empilees": {"categorie": "village", "image": MEDIEVAL, "region": Rect2(128, 702, 96, 34),  # Trois bottes de foin en bas...
		"calques": [{"region": Rect2(143, 686, 32, 16), "position": Vector2(15, -16)}],          # ... et le haut de la 4e, posée dessus.
		"cases": TROIS, "ombre": true,                                                            # 3 cases (centrées sur l'ancrage), avec une ombre.
		"texte": "Des bottes de foin bien serrées. Ça sent la fin de l'été."},                   # On peut les regarder.
	"botte_longue": {"categorie": "village", "image": MEDIEVAL, "region": Rect2(4, 738, 52, 28), "cases": DEUX},  # Une botte de foin couchée (2 cases).
	"tas_de_foin": {"categorie": "village", "image": MEDIEVAL, "region": Rect2(70, 646, 51, 45), "cases": DEUX},  # Un tas de foin en vrac (2 cases).
	"bois_empile": {"categorie": "village", "image": MEDIEVAL, "region": Rect2(455, 646, 52, 55), "cases": DEUX,  # Grosse pile de bûches (2 cases).
		"texte": "Du bois bien rangé pour l'hiver. Ici, on n'attend pas les premiers froids."},  # On peut le regarder.
	"billot": {"categorie": "village", "image": MEDIEVAL, "region": Rect2(448, 705, 32, 31),     # Un billot, une hache plantée dedans.
		"texte": "Un billot, avec une hache plantée dedans. Fendre du bois, c'est le travail de tous les matins."},  # On peut le regarder.
	"mangeoire": {"categorie": "village", "image": MEDIEVAL, "region": Rect2(426, 536, 74, 40), "cases": DEUX,  # Mangeoire de bois pleine de foin.
		"texte": "Une mangeoire pleine de foin et d'épluchures. Les cochons ont déjà tout fouillé."},  # On peut la regarder.
	"outils_mur": {"categorie": "village", "image": MEDIEVAL, "region": Rect2(200, 586, 46, 53),  # Outils appuyés contre un mur : 0 = pelle et râteau,
		"variantes": [Rect2(259, 582, 52, 57)],                                                   # 1 = houe et fourche.
		"texte": "Des outils appuyés contre le mur. Le manche est usé par les mains."},          # On peut les regarder.
	"bougie_animee": {"categorie": "interieur", "image": BOUGIE_ANIMEE, "region": Rect2(0, 0, 32, 32), "bloque": RIEN,  # Bougie dont la flamme bouge (à poser sur une table).
		"images": [Rect2(0, 0, 32, 32), Rect2(32, 0, 32, 32), Rect2(64, 0, 32, 32)], "vitesse": 6.0,  # 3 images, 6 par seconde.
		"lumiere": {"position": Vector2(16, -24), "rayon": 80.0, "couleur": Color(1.0, 0.78, 0.48), "puissance": 0.9, "scintille": true, "nuit_seulement": false}},  # Toujours allumée.
}


# La fiche d'un décor (ou une fiche vide si ce nom n'existe pas).
static func fiche(nom: String) -> Dictionary:
	return DECORS.get(nom, {})                                                    # Le dictionnaire de l'objet.


# Tous les noms de décors, dans l'ordre de la liste.
static func noms() -> Array:
	return DECORS.keys()                                                          # Les clés du dictionnaire.


# Combien de variantes (dessins différents) a ce décor (au moins 1).
static func nombre_variantes(nom: String) -> int:
	return 1 + fiche(nom).get("variantes", []).size()                             # La région principale + les variantes.


# Le rectangle d'image d'une variante (la variante 0 = la région principale).
static func region_de(nom: String, variante: int) -> Rect2:
	var f := fiche(nom)                                                           # La fiche de l'objet.
	var autres: Array = f.get("variantes", [])                                    # Les autres dessins.
	if variante <= 0 or variante > autres.size():                                 # Variante 0 (ou numéro inconnu) :
		return f.get("region", Rect2())                                           #   la région principale.
	return autres[variante - 1]                                                   # Sinon : la variante demandée.
