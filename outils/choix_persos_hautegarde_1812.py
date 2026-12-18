# choix_persos_hautegarde_1812.py : maquettes du 18/12 pour « Les gens de Hautegarde » (propositions A, B, C).

from PIL import Image                                                        # Pour découper, recolorer et assembler les vrais sprites du jeu.
import fabriquer_choix as f                                                  # Couleurs, chemins et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "persos_hautegarde"                                # Dossier cible des images préparées pour cette page.
LPC = f.LPC                                                                  # Raccourci vers les planches graphiques LPC du projet.
CREATEUR = f.CREATEUR                                                        # Calques du créateur de personnage (createur/).
COMPLEMENTS = f.COMPLEMENTS                                                  # Calques complémentaires (ulpc_complements/).
CAPTURE_HAUTEGARDE = f.RACINE / "captures" / "jour_valcreux_sortie_VersHautegarde.png"   # Vraie capture vers Hautegarde pour le fond.
CHAT_JEU_PNG = LPC / "monstres" / "rat_chat_chien" / "lpccatratdog_0.png"    # Planche réelle du chat (rangées 0-3, colonnes 3-5).

PALETTES_EXTRA = {                                                           # Palettes de recoloration fidèles à catalogue_apparence.gd.
	"peau": {                                                                # Tons de peau disponibles pour les habitants.
		**f.PALETTES["peau"],                                                # Reprend Claire et Ambrée depuis fabriquer_choix.
		"Mate": f._pal(["#271920", "#503734", "#785946", "#936849", "#ba8454", "#c7935f"]),
	},
	"yeux": {                                                                # Tons d'yeux naturels pour les habitants.
		**f.PALETTES["yeux"],                                                # Reprend Ambre, Dorés et Rouges depuis fabriquer_choix.
		"Bleus": f._pal(["#2a3c49", "#5686ae", "#57cee4"]),                  # Yeux bleus clairs.
		"Verts": f._pal(["#2b4b29", "#53b351", "#84ec50"]),                  # Yeux verts vifs.
		"Marron": f._pal(["#232017", "#544c2e", "#7e4e20"]),                 # Yeux marron chaleureux.
	},
	"cheveux": {                                                             # Tons de cheveux et barbes pour les habitants.
		**f.PALETTES["cheveux"],                                             # Reprend Noirs, Roux, Carotte, Blancs, Gris.
		"Blonds": f._pal(["#331313", "#552b15", "#ac5d1f", "#e09e2b", "#fccf56", "#ffe67d"]),
		"Châtains": f._pal(["#200c0d", "#3a130e", "#63200b", "#81310a", "#b6550e", "#d28102"]),
		"Brun foncé": f._pal(["#050100", "#160701", "#290e02", "#421603", "#5f1f04", "#792806"]),
	},
	"tissu": f.PALETTES["tissu"],                                            # Reprend toutes les couleurs de vêtements du jeu.
}

PERSONNAGES = [                                                              # Les 8 gens de Hautegarde de la section 5 de bible/ch1_personnages.md.
	{
		"cle": "garance", "nom": "Garance",                                  # Greffière de la Guilde des Arpenteurs.
		"lieu": "Comptoir de la Guilde",                                     # Lieu exact dans la bible.
		"role": "Greffière · Inscriptions & cartes",                         # Rôle principal à Hautegarde.
		"echelle": 1.0,                                                      # Taille adulte standard.
		"claude": "Caractère & tic proposés par Claude",                     # Mention exacte de la bible.
		"styles": {                                                          # Légendes courtes des 3 variantes A, B, C.
			"A": "Veste marine, lunettes, chignon",                          # Variante A : stricte et organisée.
			"B": "Robe bordeaux, carré châtain",                             # Variante B : chaleureuse et posée.
			"C": "Chemise beige, jupe charbon, queue haute",                 # Variante C : pratique et vive.
		},
	},
	{
		"cle": "ulric", "nom": "Ulric",                                      # Forgeron de la Guilde des Arpenteurs.
		"lieu": "Forge de la Guilde",                                        # Lieu exact dans la bible.
		"role": "Forgeron · Amélioration & enchant.",                        # Rôle principal à Hautegarde.
		"echelle": 1.08,                                                     # Carrure imposante de forgeron.
		"claude": "Caractère & tic proposés par Claude",                     # Mention exacte de la bible.
		"styles": {                                                          # Légendes courtes des 3 variantes A, B, C.
			"A": "Tablier cuir, sans manches, barbe brune",                  # Variante A : forgeron classique.
			"B": "Chemise charbon, tablier noir, barbe grise",               # Variante B : maître forgeron aguerri.
			"C": "Plastron cuir, tunique rouge, barbe rousse",               # Variante C : guerrier forgeron.
		},
	},
	{
		"cle": "nell", "nom": "Nell",                                        # Lavandière et membre du réseau la Mèche.
		"lieu": "Bas quartier, lavoirs",                                     # Lieu exact dans la bible.
		"role": "Lavandière · Réseau la Mèche",                              # Rôle principal à Hautegarde.
		"echelle": 0.98,                                                     # Silhouette discrète.
		"claude": "Caractère & tic proposés par Claude",                     # Mention exacte de la bible.
		"styles": {                                                          # Légendes courtes des 3 variantes A, B, C.
			"A": "Tablier blanc, jupe marine, bandana",                      # Variante A : tenue de lavoir nette.
			"B": "Corsage brun, jupe forêt, tresse",                         # Variante B : discrète et rustique.
			"C": "Tunique grise, cape sombre, carré noir",                   # Variante C : prête pour la Mèche.
		},
	},
	{
		"cle": "rang_e", "nom": "« Rang-E »",                                # Chat mascotte qui dort sur le tableau des contrats.
		"lieu": "Tableau des missions",                                      # Lieu exact dans la bible.
		"role": "Chat mascotte de la Guilde",                                # Rôle principal à Hautegarde.
		"echelle": 0.72,                                                     # Gabarit de chat posé au sol.
		"claude": "Rôle, caractère & tic proposés par Claude",               # Mention exacte de la bible.
		"styles": {                                                          # Légendes courtes des 3 variantes A, B, C.
			"A": "Chat roux tigré de face, yeux verts",                      # Variante A : assis de face, paresseux.
			"B": "Chat roux tigré de profil, queue haute",                   # Variante B : en balade près du tableau.
			"C": "Chat roux doré vif de face, yeux ambre",                   # Variante C : pelage plus clair et doré.
		},
	},
	{
		"cle": "sora", "nom": "Sora",                                        # Jeune marchande d'herbes, potions et onguents.
		"lieu": "Place du Marché",                                           # Lieu exact dans la bible.
		"role": "Marchande d'herbes & potions",                              # Rôle principal à Hautegarde.
		"echelle": 0.96,                                                     # Jeune femme vive et souriante.
		"claude": "Personnage entier proposé par Claude",                    # Mention explicite de la bible.
		"styles": {                                                          # Légendes courtes des 3 variantes A, B, C.
			"A": "Panier d'herbes, corsage vert, bandeau",                   # Variante A : herboriste du marché.
			"B": "Tablier clair, robe jaune, cheveux longs",                 # Variante B : lumineuse et souriante.
			"C": "Tunique rouge, panier, jupe brune",                        # Variante C : marchande contrastée.
		},
	},
	{
		"cle": "kaito", "nom": "Kaito",                                      # Jeune archiviste et cartographe de la Guilde.
		"lieu": "Salle des cartes (Guilde)",                                 # Lieu exact dans la bible.
		"role": "Archiviste & cartographe",                                  # Rôle principal à Hautegarde.
		"echelle": 0.98,                                                     # Jeune érudit un peu lunaire.
		"claude": "Personnage entier proposé par Claude",                    # Mention explicite de la bible.
		"styles": {                                                          # Légendes courtes des 3 variantes A, B, C.
			"A": "Veste marine, lunettes, cheveux noirs",                    # Variante A : archiviste classique.
			"B": "Chemise beige, lunettes, cheveux châtains",                # Variante B : tenue claire de bureau.
			"C": "Cape forêt, tunique grise, lunettes",                      # Variante C : cartographe voyageur.
		},
	},
	{
		"cle": "hana", "nom": "Hana",                                        # Petite messagère des lavoirs qui aide Nell.
		"lieu": "Bas quartier",                                              # Lieu exact dans la bible.
		"role": "Petite messagère · Raccourcis",                             # Rôle principal à Hautegarde.
		"echelle": 0.84,                                                     # Plus petite que les adultes.
		"claude": "Personnage entier proposé par Claude",                    # Mention explicite de la bible.
		"styles": {                                                          # Légendes courtes des 3 variantes A, B, C.
			"A": "Tunique verte agile, bandana rouge",                       # Variante A : vive comme un moineau.
			"B": "Gilet cuir, bandeau jaune, pantalon",                      # Variante B : messagère rapide.
			"C": "Chemise beige, jupe bleue, tresse",                        # Variante C : discrète dans les ruelles.
		},
	},
	{
		"cle": "kenji", "nom": "Kenji",                                      # Jeune garde en poste pour l'Église de l'Aube.
		"lieu": "Parvis de la Basilique",                                    # Lieu exact dans la bible.
		"role": "Jeune garde · Église de l'Aube",                            # Rôle principal à Hautegarde.
		"echelle": 0.96,                                                     # Flotte un peu dans son armure trop grande.
		"claude": "Personnage entier proposé par Claude",                    # Mention explicite de la bible.
		"styles": {                                                          # Légendes courtes des 3 variantes A, B, C.
			"A": "Armure de plaques, casque large, tabard",                  # Variante A : armure lourde un peu grande.
			"B": "Cotte de mailles, casque nasal, bleu",                     # Variante B : garde de patrouille.
			"C": "Plastron cuir, casque, tunique blanche",                   # Variante C : novice de l'Aube.
		},
	},
]


# Raccourci vers un calque du dossier createur/.
def _c(sous_chemin: str, profondeur: int, couleurs: dict = None) -> tuple:
	return (profondeur, CREATEUR / sous_chemin / "walk.png", couleurs or {})  # Retourne le triplet (profondeur, chemin, couleurs).


# Raccourci vers un calque du dossier ulpc_complements/.
def _u(sous_chemin: str, profondeur: int, couleurs: dict = None) -> tuple:
	return (profondeur, COMPLEMENTS / sous_chemin / "walk.png", couleurs or {})   # Retourne le triplet (profondeur, chemin, couleurs).


# Recolore une vignette 64x64 selon les palettes du jeu (même tolérance que palette.gdshader).
def _recolorer(image: Image.Image, reglage: dict) -> Image.Image:
	if not reglage:                                                          # Aucun réglage couleur :
		return image                                                         # on conserve les couleurs d'origine.
	sources, cibles = [], []                                                 # Listes parallèles des couleurs source et cible.
	for matiere, base in (                                                   # Parcourt les 4 matières recolorables du jeu.
		("peau", f.BASE_PEAU),                                               # Tons de peau de base.
		("yeux", f.BASE_YEUX),                                               # Tons d'yeux de base.
		("cheveux", f.BASE_CHEVEUX),                                         # Tons de cheveux de base.
		("tissu", f.BASE_TISSU),                                             # Tons de tissu de base.
	):
		if matiere in reglage:                                               # Si cette matière est demandée :
			sources.extend(base)                                             # ajoute ses tons d'origine...
			cibles.extend(PALETTES_EXTRA[matiere][reglage[matiere]])         # ... et les tons de la palette cible.
	seuil_carre = (0.035 * 255.0) ** 2                                       # Tolérance RGB identique à celle du shader Godot.
	pixels = image.load()                                                    # Accès direct aux pixels pour la boucle.
	for y in range(image.height):                                            # Parcourt chaque ligne de la vignette.
		for x in range(image.width):                                         # Parcourt chaque colonne de la vignette.
			r, g, b, a = pixels[x, y]                                        # Lit la couleur RGBA du pixel.
			if a == 0:                                                       # Pixel transparent :
				continue                                                     # on le laisse intact.
			meilleur, trouve = seuil_carre, -1                               # Initialise la recherche du ton le plus proche.
			for i, (sr, sg, sb) in enumerate(sources):                       # Compare avec chaque couleur de base.
				d = (r - sr) ** 2 + (g - sg) ** 2 + (b - sb) ** 2            # Distance quadratique RGB.
				if d < meilleur:                                             # Ton plus proche trouvé :
					meilleur, trouve = d, i                                  # mémorise la distance et l'indice.
			if trouve >= 0:                                                  # Si une correspondance est trouvée :
				tr, tg, tb = cibles[trouve]                                  # récupère la couleur cible...
				pixels[x, y] = (tr, tg, tb, a)                               # ... et l'applique en gardant l'alpha.
	return image                                                             # Renvoie la vignette recolorée.


# Assemble une liste de calques LPC (pose de face, rangée 2) en sprite 256x256 net.
def _assembler_sprite(calques: list, sortie) -> None:
	toile = Image.new("RGBA", (64, 64), (0, 0, 0, 0))                        # Toile transparente 64x64 de la vignette.
	for _, chemin, couleurs in sorted(calques, key=lambda c: c[0]):          # Trie les calques de l'arrière vers l'avant.
		if not chemin.exists():                                              # Ignore proprement un calque absent.
			continue                                                         # Passe au calque suivant.
		planche = Image.open(chemin).convert("RGBA")                         # Charge la planche LPC réelle du jeu.
		vignette = planche.crop((0, 2 * 64, 64, 3 * 64))                     # Découpe la pose de face (colonne 0, rangée 2).
		vignette = _recolorer(vignette, couleurs)                            # Applique les palettes du jeu demandées.
		toile.alpha_composite(vignette)                                      # Superpose le calque sur la toile.
	toile.resize((256, 256), Image.NEAREST).save(sortie)                     # Agrandit x4 sans flou pour garder le pixel art.


# Transforme la vignette du chat blanc du jeu en chat roux tigré (pour « Rang-E »).
def _teindre_chat_roux(vignette: Image.Image, dore: bool = False) -> Image.Image:
	pixels = vignette.load()                                                 # Accès direct aux pixels 32x32 du chat.
	for y in range(vignette.height):                                         # Parcourt chaque ligne.
		for x in range(vignette.width):                                      # Parcourt chaque colonne.
			r, g, b, a = pixels[x, y]                                        # Lit la couleur RGBA.
			if a == 0:                                                       # Pixel transparent :
				continue                                                     # on le laisse intact.
			if r > 200 and g > 200 and b > 200:                              # Pelage blanc principal du chat :
				rayure = ((x + y) % 4 == 0)                                  # Motif tigré régulier en diagonale.
				if dore:                                                     # Variante C : roux doré plus lumineux.
					pixels[x, y] = (214, 128, 42, a) if rayure else (244, 174, 72, a)
				else:                                                        # Variantes A et B : roux tigré chaud.
					pixels[x, y] = (176, 78, 22, a) if rayure else (228, 124, 44, a)
			elif r > 130 and g > 130 and b > 130:                            # Zones d'ombre grises/crème du pelage :
				pixels[x, y] = (158, 70, 22, a)                              # ombre rousse assortie.
			elif r < 90 and g < 90 and b < 90:                               # Contours sombres :
				pixels[x, y] = (48, 22, 12, a)                               # brun très foncé plus doux que le noir pur.
	return vignette                                                          # Renvoie le chat roux tigré prêt.


# Découpe les 3 variantes de « Rang-E » depuis la vraie planche de chat du jeu.
def _fabriquer_chat() -> None:
	if not CHAT_JEU_PNG.exists():                                            # Vérifie que la planche existe bien.
		return                                                               # Sort proprement si absente.
	planche = Image.open(CHAT_JEU_PNG).convert("RGBA")                       # Ouvre la planche 288x256 (tuiles 32x32).
	face_a = _teindre_chat_roux(planche.crop((3 * 32, 0, 4 * 32, 32)))       # Pose de face (colonne 3, rangée 0).
	face_a.resize((192, 192), Image.NEAREST).save(DOSSIER_DEST / "rang_e_A.png")
	profil_b = _teindre_chat_roux(planche.crop((3 * 32, 32, 4 * 32, 64)))    # Pose de profil (colonne 3, rangée 1).
	profil_b.resize((192, 192), Image.NEAREST).save(DOSSIER_DEST / "rang_e_B.png")
	face_c = _teindre_chat_roux(planche.crop((4 * 32, 0, 5 * 32, 32)), dore=True)   # Pose de face dorée (colonne 4, rangée 0).
	face_c.resize((192, 192), Image.NEAREST).save(DOSSIER_DEST / "rang_e_C.png")


# Prépare le bandeau pavé et fleuri (carte jamais vide) et le fond réel vers Hautegarde.
def _fabriquer_decors() -> None:
	if CAPTURE_HAUTEGARDE.exists():                                          # Vérifie que la capture existe.
		fond = Image.open(CAPTURE_HAUTEGARDE).convert("RGB")                 # Ouvre la vraie capture du jeu.
		fond.resize((960, 540), Image.NEAREST).save(DOSSIER_DEST / "fond_hautegarde.webp", quality=82)
	terrain = Image.open(LPC / "decors" / "Atlas" / "terrain_atlas.png").convert("RGBA")   # Planche des sols du jeu.
	fleurs = Image.open(LPC / "decors" / "fleurs" / "fleurs_couleurs.png").convert("RGBA") # Planche des fleurs du jeu.
	pave = terrain.crop((20 * 32, 3 * 32, 21 * 32, 4 * 32))                  # Tuile pavée/pierre du jeu (32x32).
	herbe = terrain.crop((22 * 32, 3 * 32, 23 * 32, 4 * 32))                 # Tuile d'herbe verte du jeu (32x32).
	bande = Image.new("RGBA", (96, 32), (0, 0, 0, 255))                      # Bande de rue pavée et plantée sous chaque perso.
	bande.paste(herbe, (0, 0))                                               # Bordure verte à gauche.
	bande.paste(pave, (32, 0))                                               # Rue pavée au centre.
	bande.paste(herbe, (64, 0))                                              # Bordure verte à droite.
	fleur_j = fleurs.crop((0, 32, 32, 64))                                   # Touffe de fleurs jaunes du jeu.
	fleur_b = fleurs.crop((0, 64, 32, 96))                                   # Touffe de fleurs bleues du jeu.
	bande.alpha_composite(fleur_j, (0, 0))                                   # Plante des fleurs jaunes à gauche.
	bande.alpha_composite(fleur_b, (64, 0))                                  # Plante des fleurs bleues à droite.
	bande.resize((192, 64), Image.NEAREST).save(DOSSIER_DEST / "sol_hautegarde.png")   # Enregistre le sol x2.


# Construit rapidement une recette humaine masculine avec calques de base.
def _homme(peau: str, yeux: str, cheveux: str, coif: str, bas: tuple, haut: tuple, pieds: tuple, extras: list = None) -> list:
	calques = [                                                              # Calques de base communs à un habitant masculin.
		_c("shadow/adult", 0),                                               # Ombre au sol.
		_c("body/bodies/male", 10, {"peau": peau}),                          # Corps masculin recoloré.
		_c(bas[0], 20, bas[1]),                                              # Pantalon recoloré.
		_c(pieds[0], 25, pieds[1]),                                          # Chaussures ou bottes.
		_c(haut[0], 35, haut[1]),                                            # Haut ou chemise.
		_c("head/heads/human/male", 100, {"peau": peau, "yeux": yeux}),      # Tête humaine.
		_c("head/faces/male/neutral", 101, {"peau": peau, "yeux": yeux}),    # Visage neutre.
		_c("eyes/eyebrows/thick/adult", 106, {"cheveux": cheveux}),          # Sourcils assortis aux cheveux.
		_c(f"hair/{coif}/adult", 120, {"cheveux": cheveux}),                 # Coiffure choisie.
	]
	if extras:                                                               # Ajoute les accessoires (armure, lunettes, barbe...).
		calques.extend(extras)                                               # Empile les calques supplémentaires.
	return calques                                                           # Renvoie la liste complète des calques.


# Construit rapidement une recette humaine féminine avec calques de base.
def _femme(peau: str, yeux: str, cheveux: str, coif: str, bas: tuple, haut: tuple, pieds: tuple, extras: list = None) -> list:
	calques = [                                                              # Calques de base communs à une habitante.
		_c("shadow/adult", 0),                                               # Ombre au sol.
		_c("body/bodies/female", 10, {"peau": peau}),                        # Corps féminin recoloré.
		_c(bas[0], 20, bas[1]),                                              # Jupe ou pantalon thin.
		_c(pieds[0], 25, pieds[1]),                                          # Chaussures ou bottes thin.
		_c(haut[0], 35, haut[1]),                                            # Haut ou corsage.
		_c("head/heads/human/female", 100, {"peau": peau, "yeux": yeux}),    # Tête féminine.
		_c("head/faces/female/neutral", 101, {"peau": peau, "yeux": yeux}),  # Visage neutre féminin.
		_c("eyes/eyebrows/thin/adult", 106, {"cheveux": cheveux}),           # Sourcils fins assortis aux cheveux.
		_c(f"hair/{coif}/adult", 120, {"cheveux": cheveux}),                 # Coiffure choisie.
	]
	if extras:                                                               # Ajoute les accessoires (tablier, lunettes, panier...).
		calques.extend(extras)                                               # Empile les calques supplémentaires.
	return calques                                                           # Renvoie la liste complète des calques.


# Définit les 21 recettes LPC humaines (7 humains x 3 styles A, B, C) toutes uniques.
def _recettes_humaines() -> dict:
	m_l2 = "torso/clothes/longsleeve/longsleeve2/male"                       # Raccourci haut manches longues homme.
	f_l2 = "torso/clothes/longsleeve/longsleeve2/female"                     # Raccourci haut manches longues femme.
	m_ts = "torso/clothes/shortsleeve/tshirt/male"                           # Raccourci t-shirt homme.
	f_ts = "torso/clothes/shortsleeve/tshirt/female"                         # Raccourci t-shirt femme.
	m_sl = "torso/clothes/sleeveless/sleeveless2/male"                       # Raccourci sans manches homme.
	m_pa = "legs/pants/male"                                                 # Raccourci pantalon homme.
	f_pa = "legs/pants/thin"                                                 # Raccourci pantalon femme.
	f_ju = "legs/skirts/plain/thin"                                          # Raccourci jupe femme.
	f_jd = "legs/skirts/straight/thin"                                       # Raccourci jupe droite femme.
	m_bt = "feet/boots/basic/male"                                           # Raccourci bottes homme.
	f_bt = "feet/boots/basic/thin"                                           # Raccourci bottes femme.
	m_ch = "feet/shoes/basic/male"                                           # Raccourci chaussures homme.
	f_ch = "feet/shoes/basic/thin"                                           # Raccourci chaussures femme.
	return {
		# 1. GARANCE : greffière efficace et pince-sans-rire du Comptoir de la Guilde.
		"garance_A.png": _femme("Claire", "Bleus", "Brun foncé", "bangs_bun", (f_jd, {"tissu": "Charbon"}), (f_l2, {"tissu": "Marine"}), (f_ch, {"tissu": "Noir"}), [_c("facial/glasses/round/adult", 115)]),
		"garance_B.png": _femme("Ambrée", "Marron", "Châtains", "bob", (f_jd, {"tissu": "Brun"}), (f_l2, {"tissu": "Bordeaux"}), (f_bt, {"tissu": "Cuir"})),
		"garance_C.png": _femme("Claire", "Verts", "Noirs", "high_ponytail", (f_ju, {"tissu": "Charbon"}), (f_l2, {"tissu": "Beige"}), (f_ch, {"tissu": "Cuir"}), [_c("facial/glasses/round/adult", 115)]),
		# 2. ULRIC : forgeron bourru et fier de la Forge de la Guilde.
		"ulric_A.png": _homme("Ambrée", "Marron", "Brun foncé", "parted", (m_pa, {"tissu": "Charbon"}), (m_sl, {"tissu": "Beige"}), (m_bt, {"tissu": "Cuir"}), [_c("torso/aprons/suspenders/male/white", 65, {"tissu": "Cuir"}), _c("beards/beard/medium", 110, {"cheveux": "Brun foncé"})]),
		"ulric_B.png": _homme("Claire", "Ambre", "Gris", "curly_short", (m_pa, {"tissu": "Noir"}), (m_l2, {"tissu": "Charbon"}), (m_bt, {"tissu": "Noir"}), [_c("torso/aprons/suspenders/male/white", 65, {"tissu": "Charbon"}), _c("beards/beard/medium", 110, {"cheveux": "Gris"})]),
		"ulric_C.png": _homme("Mate", "Marron", "Roux", "messy1", (m_pa, {"tissu": "Brun"}), (m_ts, {"tissu": "Rouge"}), (m_bt, {"tissu": "Cuir"}), [_c("torso/armour/leather/male", 55), _c("beards/beard/trimmed", 110, {"cheveux": "Roux"})]),
		# 3. NELL : lavandière discrète et membre du réseau clandestin la Mèche.
		"nell_A.png": _femme("Claire", "Bleus", "Châtains", "braid", (f_ju, {"tissu": "Marine"}), (f_l2, {"tissu": "Beige"}), (f_ch, {"tissu": "Brun"}), [_c("torso/aprons/suspenders/female/white", 65, {"tissu": "Blanc"}), _c("hat/cloth/bandana/adult", 130, {"tissu": "Marine"})]),
		"nell_B.png": _femme("Ambrée", "Marron", "Brun foncé", "braid", (f_ju, {"tissu": "Forêt"}), (f_l2, {"tissu": "Brun"}), (f_ch, {"tissu": "Cuir"})),
		"nell_C.png": _femme("Claire", "Verts", "Noirs", "bob", (f_pa, {"tissu": "Charbon"}), (f_l2, {"tissu": "Charbon"}), (f_bt, {"tissu": "Noir"}), [_c("cape/solid/bg", 5, {"tissu": "Noir"}), _c("cape/solid/fg", 85, {"tissu": "Noir"})]),
		# 5. SORA : jeune marchande d'herbes, de potions et d'onguents (proposée par Claude).
		"sora_A.png": _femme("Claire", "Verts", "Châtains", "long", (f_ju, {"tissu": "Brun"}), (f_l2, {"tissu": "Vert"}), (f_ch, {"tissu": "Cuir"}), [_c("hat/headband/tied/adult", 130, {"tissu": "Jaune"}), _u("backpack/basket/bg", 4), _u("backpack/basket/fg", 88)]),
		"sora_B.png": _femme("Ambrée", "Ambre", "Blonds", "long", (f_ju, {"tissu": "Jaune"}), (f_ts, {"tissu": "Beige"}), (f_ch, {"tissu": "Cuir"}), [_c("torso/aprons/suspenders/female/white", 65, {"tissu": "Blanc"})]),
		"sora_C.png": _femme("Claire", "Marron", "Noirs", "high_ponytail", (f_ju, {"tissu": "Brun"}), (f_l2, {"tissu": "Rouge"}), (f_bt, {"tissu": "Cuir"}), [_u("backpack/basket/bg", 4), _u("backpack/basket/fg", 88)]),
		# 6. KAITO : jeune archiviste et cartographe un peu lunaire (proposé par Claude).
		"kaito_A.png": _homme("Claire", "Marron", "Noirs", "messy1", (m_pa, {"tissu": "Charbon"}), (m_l2, {"tissu": "Beige"}), (m_ch, {"tissu": "Cuir"}), [_u("torso/jacket/collared/male/navy", 45), _c("facial/glasses/round/adult", 115)]),
		"kaito_B.png": _homme("Claire", "Bleus", "Châtains", "curtains", (m_pa, {"tissu": "Brun"}), (m_l2, {"tissu": "Beige"}), (m_ch, {"tissu": "Brun"}), [_c("facial/glasses/round/adult", 115)]),
		"kaito_C.png": _homme("Ambrée", "Ambre", "Noirs", "parted", (m_pa, {"tissu": "Charbon"}), (m_l2, {"tissu": "Charbon"}), (m_bt, {"tissu": "Noir"}), [_c("cape/solid/bg", 5, {"tissu": "Forêt"}), _c("cape/solid/fg", 85, {"tissu": "Forêt"}), _c("facial/glasses/round/adult", 115)]),
		# 7. HANA : petite messagère vive des lavoirs (proposée par Claude).
		"hana_A.png": _femme("Claire", "Verts", "Brun foncé", "bob", (f_pa, {"tissu": "Brun"}), (f_ts, {"tissu": "Vert"}), (f_bt, {"tissu": "Cuir"}), [_c("hat/cloth/bandana/adult", 130, {"tissu": "Rouge"})]),
		"hana_B.png": _femme("Ambrée", "Ambre", "Noirs", "high_ponytail", (f_pa, {"tissu": "Charbon"}), (f_l2, {"tissu": "Beige"}), (f_bt, {"tissu": "Cuir"}), [_c("hat/headband/tied/adult", 130, {"tissu": "Jaune"})]),
		"hana_C.png": _femme("Claire", "Bleus", "Châtains", "braid", (f_ju, {"tissu": "Marine"}), (f_ts, {"tissu": "Beige"}), (f_ch, {"tissu": "Cuir"})),
		# 8. KENJI : jeune garde nerveux dans son armure trop grande (proposé par Claude).
		"kenji_A.png": _homme("Claire", "Marron", "Noirs", "parted", (m_pa, {"tissu": "Charbon"}), (m_l2, {"tissu": "Blanc"}), (m_bt, {"tissu": "Noir"}), [_u("torso/armour/plate/male", 55), _u("torso/jacket/tabard/male/white", 60, {"tissu": "Blanc"}), _u("hat/helmet/kettle/adult", 135)]),
		"kenji_B.png": _homme("Ambrée", "Marron", "Brun foncé", "curly_short", (m_pa, {"tissu": "Marine"}), (m_l2, {"tissu": "Marine"}), (m_bt, {"tissu": "Cuir"}), [_c("torso/chainmail/male", 55), _u("hat/helmet/nasal/adult", 135)]),
		"kenji_C.png": _homme("Claire", "Bleus", "Châtains", "messy1", (m_pa, {"tissu": "Beige"}), (m_l2, {"tissu": "Blanc"}), (m_bt, {"tissu": "Cuir"}), [_c("torso/armour/leather/male", 55), _u("hat/helmet/kettle/adult", 135)]),
	}


# Copie et fabrique toutes les vraies images (sprites LPC, Rang-E, décor de Hautegarde) dans images/persos_hautegarde/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	_fabriquer_decors()                                                      # Prépare le fond vers Hautegarde et le sol pavé fleuri.
	_fabriquer_chat()                                                        # Découpe et teint les 3 variantes du chat « Rang-E ».
	for nom_fichier, calques in _recettes_humaines().items():                # Parcourt chacun des 21 sprites humains (7 x 3).
		_assembler_sprite(calques, DOSSIER_DEST / nom_fichier)               # Assemble et enregistre le PNG 256x256.


# Dessine une carte d'habitant (220 x 216) avec sol pavé fleuri, sprite unique, légende et mention Claude.
def _carte_perso(perso: dict, lettre: str, gauche: int, haut: int) -> str:
	nom_img = f"{perso['cle']}_{lettre}.png"                                 # Fichier image correspondant au personnage et à la lettre.
	taille = int(112 * perso["echelle"])                                     # Ajuste la taille visuelle (Hana plus petite, Ulric plus grand).
	marge_x = (220 - taille) // 2                                            # Centre horizontalement le sprite dans la carte de 220 px.
	marge_y = 120 - taille                                                   # Aligne les pieds sur le sol pavé fleuri.
	bord = f.OR if "entier" in perso["claude"] else f.BORD                   # Met en valeur les personnages créés en entier par Claude.
	return (                                                                 # Carte claire posée sur la grille 4 x 2.
		f'<div style="position:absolute;left:{gauche}px;top:{haut}px;width:220px;height:216px;'
		f'background:rgba(18,15,26,.92);border:1px solid {bord};border-radius:8px;overflow:hidden">'
		f'<img src="images/persos_hautegarde/sol_hautegarde.png" alt="" '
		f'style="position:absolute;left:24px;top:92px;width:172px;height:36px;image-rendering:pixelated;opacity:0.95">'
		f'<img src="images/persos_hautegarde/{nom_img}" alt="{perso["nom"]} {lettre}" '
		f'style="position:absolute;left:{marge_x}px;top:{marge_y}px;width:{taille}px;height:{taille}px;image-rendering:pixelated">'
		f'<div style="position:absolute;left:7px;top:6px;padding:2px 7px;background:#120f1a;'
		f'border:1px solid {f.OR};border-radius:5px;font-size:11px;font-weight:700;color:{f.OR2}">{lettre}</div>'
		f'<div style="position:absolute;left:8px;right:8px;top:130px;text-align:center">'
		f'<div style="font-size:13px;font-weight:700;color:#ece6d8;line-height:1.15">{perso["nom"]}</div>'
		f'<div style="font-size:10px;color:#b3a9c2;line-height:1.2;margin-top:2px">{perso["lieu"]} · {perso["role"]}</div>'
		f'<div style="font-size:10.5px;color:#9ee88c;font-weight:700;line-height:1.2;margin-top:4px">'
		f'{perso["styles"][lettre]}</div>'
		f'<div style="font-size:9.5px;color:{f.OR2};line-height:1.15;margin-top:4px">{perso["claude"]}</div>'
		f'</div></div>'
	)


# Assemble l'écran 960 x 540 complet pour une lettre de proposition (A, B ou C).
def _maquette(lettre: str, titre_style: str) -> str:
	fond = (                                                                 # Vraie capture du jeu en fond discret derrière la grille.
		'<img src="images/persos_hautegarde/fond_hautegarde.webp" alt="" '
		'style="position:absolute;left:0;top:0;width:960px;height:540px;opacity:0.24;pointer-events:none">'
	)
	bandeau = (                                                              # Bandeau supérieur avec le titre du style et le rappel du mélange.
		f'<div style="position:absolute;left:16px;right:16px;top:10px;height:38px;'
		f'background:rgba(18,15,26,.94);border:2px solid {f.OR};border-radius:8px;'
		f'display:flex;align-items:center;justify-content:space-between;padding:0 14px">'
		f'<span style="font-size:14px;font-weight:700;color:{f.OR2}">'
		f'Proposition {lettre} — {titre_style} (8 gens de Hautegarde)</span>'
		f'<span style="font-size:11px;color:#ece6d8">'
		f'Mélange A / B / C libre par personnage</span>'
		f'</div>'
	)
	cartes = ""                                                              # Accumule les 8 cartes sur une grille 4 colonnes x 2 lignes.
	for i, perso in enumerate(PERSONNAGES):                                  # Parcourt les 8 habitants dans l'ordre de la bible.
		col = i % 4                                                          # Numéro de colonne (0 à 3).
		lig = i // 4                                                         # Numéro de ligne (0 à 1).
		cartes += _carte_perso(perso, lettre, 16 + col * 236, 58 + lig * 224)
	pied = (                                                                 # Bandeau inférieur rappelant les règles d'Issouf.
		f'<div style="position:absolute;left:16px;right:16px;bottom:8px;height:24px;'
		f'background:rgba(18,15,26,.92);border:1px solid {f.BORD};border-radius:6px;'
		f'display:flex;align-items:center;justify-content:center;font-size:10.5px;color:#ece6d8">'
		f'Règles d\'Issouf : Hautegarde en 2-3 quartiers · Rues larges · Cartes jamais vides (plantes et décor partout) · Tout ce qui vient de Claude est marqué « proposé par Claude »'
		f'</div>'
	)
	return f.ecran(fond + bandeau + cartes + pied, "#222938", voile=False)   # Renvoie l'écran 960 x 540 sur fond pierre de ville.


# Renvoie la page « Les gens de Hautegarde » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Une seule page avec les trois propositions A, B, C.
		"id": "persos_hautegarde",                                           # Identifiant unique demandé pour cette page.
		"nom": "Les gens de Hautegarde",                                     # Titre court dans l'onglet et la liste.
		"titre": "Les gens de Hautegarde",                                   # Grand titre affiché en haut de la page.
		"intro": (                                                           # Rappel de la bible, des personnages et des règles d'Issouf.
			"Les 8 personnages de la section 5 de bible/ch1_personnages.md : Garance, Ulric, Nell, « Rang-E » (le chat), "
			"Sora, Kaito, Hana et Kenji. Vous pouvez mélanger les propositions A, B et C librement par personnage. "
			"Règles d'Issouf : les cartes et villages ne sont jamais vides (plantes et décor partout), les grandes villes "
			"comme Hautegarde sont découpées en 2 ou 3 cartes (quartiers) avec des rues larges. Tout ce qui est "
			"« proposé par Claude » dans la bible est marqué ainsi sur chaque fiche."
		),
		"choisir": [                                                         # Les trois propositions A, B, C à départager ou mélanger.
			p(
				"A",                                                         # Lettre de la proposition A.
				"Panoplie A — Fidèle aux postes & métiers",                  # Titre de la proposition A.
				"Tenues marquées par chaque métier : veste marine et lunettes de Garance, tablier cuir d'Ulric, "
				"tablier blanc de Nell, Rang-E roux tigré de face, panier d'herbes de Sora, armure large de Kenji. "
				"Mélange libre avec B et C.",
				_maquette("A", "Fidèle aux métiers"),
			),
			p(
				"B",                                                         # Lettre de la proposition B.
				"Panoplie B — Quotidien urbain chaleureux",                  # Titre de la proposition B.
				"Variantes douces de ville : robe bordeaux pour Garance, tablier sombre d'Ulric, "
				"Rang-E roux tigré de profil, robe jaune de Sora, cotte de mailles de Kenji. "
				"Mélange libre avec A et C.",
				_maquette("B", "Quotidien urbain"),
			),
			p(
				"C",                                                         # Lettre de la proposition C.
				"Panoplie C — Contrastée & silhouettes nettes",              # Titre de la proposition C.
				"Couleurs franches pour repérer vite chaque personnage dans les rues larges de Hautegarde : "
				"cape sombre de Nell, Rang-E doré vif, cape de Kaito, novice blanc de Kenji. "
				"Mélange libre avec A et B.",
				_maquette("C", "Silhouettes contrastées"),
			),
		],
	}]
