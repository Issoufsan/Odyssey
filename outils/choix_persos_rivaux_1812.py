# choix_persos_rivaux_1812.py : maquettes du 18/12 pour « Les rivaux et l'élite (Kael, Séraphin, rangs A et S) » (propositions A, B, C).

from PIL import Image                                                        # Pour découper et assembler les vrais sprites LPC du jeu.
import fabriquer_choix as f                                                  # Couleurs, chemins et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "persos_rivaux"                                    # Dossier cible des images générées pour cette page.
LPC = f.LPC                                                                  # Raccourci vers les planches graphiques LPC du projet.
CREATEUR = f.CREATEUR                                                        # Calques du créateur de personnage (createur/).
COMPLEMENTS = f.COMPLEMENTS                                                  # Calques complémentaires (ulpc_complements/).

# Couleurs de peau, yeux et cheveux supplémentaires issues de catalogue_apparence.gd.
PALETTES_EXTRA = {
	"peau": {
		**f.PALETTES["peau"],                                                # Reprend les tons de peau déjà définis dans fabriquer_choix.
		"Mate": f._pal(["#271920", "#503734", "#785946", "#936849", "#ba8454", "#c7935f"]),
	},
	"yeux": {
		**f.PALETTES["yeux"],                                                # Reprend les yeux déjà définis dans fabriquer_choix.
		"Bleus": f._pal(["#2a3c49", "#5686ae", "#57cee4"]),                  # Yeux bleus clairs.
		"Verts": f._pal(["#2b4b29", "#53b351", "#84ec50"]),                  # Yeux verts vifs.
		"Violets": f._pal(["#710862", "#b90da0", "#eba0e0"]),                # Yeux violets arcaniques.
		"Marron": f._pal(["#232017", "#544c2e", "#7e4e20"]),                 # Yeux marron naturels.
	},
	"cheveux": {
		**f.PALETTES["cheveux"],                                             # Reprend les cheveux déjà définis dans fabriquer_choix.
		"Blonds": f._pal(["#331313", "#552b15", "#ac5d1f", "#e09e2b", "#fccf56", "#ffe67d"]),
		"Châtains": f._pal(["#200c0d", "#3a130e", "#63200b", "#81310a", "#b6550e", "#d28102"]),
		"Corbeau": f._pal(["#010107", "#040b18", "#061421", "#071f2a", "#0d384d", "#1a5369"]),
		"Brun foncé": f._pal(["#050100", "#160701", "#290e02", "#421603", "#5f1f04", "#792806"]),
	},
	"tissu": f.PALETTES["tissu"],                                            # Toutes les couleurs de tissu sont déjà dans fabriquer_choix.
}

# Fiches des 7 personnages de la section 2 de bible/ch1_personnages.md avec leurs 3 styles (A, B, C).
PERSONNAGES = [
	{
		"cle": "kael",                                                       # Identifiant de fichier pour Kael Dorran.
		"nom": "Kael Dorran",                                                # Nom complet affiché sur la carte.
		"sous_titre": "Rival lâche · Foudre",                                # Rôle et élément visible au chapitre 1.
		"claude": "Tic (proposé par Claude) : lustre sa broche de milice.",  # Détail marqué proposé par Claude dans la bible.
		"styles": {
			"A": "Milicien doré, cape bleue",                                # Légende courte du style A.
			"B": "Bourgeois veste bordeaux",                                 # Légende courte du style B.
			"C": "Cape or tape-à-l'œil",                                     # Légende courte du style C.
		},
	},
	{
		"cle": "seraphin",                                                   # Identifiant de fichier pour Séraphin.
		"nom": "Séraphin",                                                   # Nom complet affiché sur la carte.
		"sous_titre": "Chef Église de l'Aube · Lumière",                     # Rôle et élément visible au chapitre 1.
		"claude": "",                                                        # Rien de marqué proposé par Claude pour Séraphin.
		"styles": {
			"A": "Grand prêtre blanc et or",                                 # Légende courte du style A.
			"B": "Capuche solennelle blanche",                               # Légende courte du style B.
			"C": "Tunique formelle et robe",                                 # Légende courte du style C.
		},
	},
	{
		"cle": "kaelen",                                                     # Identifiant de fichier pour Kaelen.
		"nom": "Kaelen (Rang A)",                                            # Nom complet affiché sur la carte.
		"sous_titre": "Meneur espadon · Terre",                              # Rôle et élément visible au chapitre 1.
		"claude": "Tic (proposé par Claude) : s'appuie sur son espadon.",    # Détail marqué proposé par Claude dans la bible.
		"styles": {
			"A": "Plates lourdes, cape forêt",                               # Légende courte du style A.
			"B": "Armure légion, cuir brun",                                 # Légende courte du style B.
			"C": "Veste sombre de vétéran",                                  # Légende courte du style C.
		},
	},
	{
		"cle": "kyo",                                                        # Identifiant de fichier pour Kyo l'Éclair.
		"nom": "Kyo l'Éclair (Rang A)",                                      # Nom complet affiché sur la carte.
		"sous_titre": "Éclaireur dagues · Foudre",                           # Rôle et élément visible au chapitre 1.
		"claude": "Tic (proposé par Claude) : fait tourner une dague.",      # Détail marqué proposé par Claude dans la bible.
		"styles": {
			"A": "Sans manches, foulard jaune",                              # Légende courte du style A.
			"B": "Veste marine, cheveux corbeau",                            # Légende courte du style B.
			"C": "Gilet ouvert, bandeau vif",                                # Légende courte du style C.
		},
	},
	{
		"cle": "shiori",                                                     # Identifiant de fichier pour Shiori.
		"nom": "Shiori la Voyante (Rang A)",                                 # Nom complet affiché sur la carte.
		"sous_titre": "Soutien barrières · Eau",                             # Rôle et élément visible au chapitre 1.
		"claude": "Tic (proposé par Claude) : souffle sur ses doigts.",      # Détail marqué proposé par Claude dans la bible.
		"styles": {
			"A": "Robe azur, longs cheveux",                                 # Légende courte du style A.
			"B": "Tunique blanche, chignon",                                 # Légende courte du style B.
			"C": "Robe lavande et voile",                                    # Légende courte du style C.
		},
	},
	{
		"cle": "gojo",                                                       # Identifiant de fichier pour Gojo.
		"nom": "Gojo (Rang S)",                                              # Nom complet affiché sur la carte.
		"sous_titre": "Élite · Lumière, Ombre, Vide (proposé par Claude)",   # Éléments marqués proposé par Claude dans la bible.
		"claude": "Tic (proposé par Claude) : s'étire en bâillant.",         # Tic marqué proposé par Claude dans la bible.
		"styles": {
			"A": "Bandeau noir, cheveux blancs",                             # Légende courte du style A.
			"B": "Lunettes rondes, veste noire",                             # Légende courte du style B.
			"C": "Manteau clair, lunettes",                                  # Légende courte du style C.
		},
	},
	{
		"cle": "riku",                                                       # Identifiant de fichier pour Riku.
		"nom": "Riku « le Caillou » (proposé par Claude)",                   # Personnage marqué proposé par Claude dans la bible.
		"sous_titre": "Rival Rang E · Terre",                                # Rôle et élément visible au chapitre 1.
		"claude": "Tic (proposé par Claude) : tape son torse puis tousse.",  # Tic marqué proposé par Claude dans la bible.
		"styles": {
			"A": "Bandeau rouge, sans manches",                              # Légende courte du style A.
			"B": "Cuir léger, cheveux roux",                                 # Légende courte du style B.
			"C": "Gilet forêt de la Guilde",                                 # Légende courte du style C.
		},
	},
]


# Raccourci vers un calque du dossier createur/.
def _c(sous_chemin: str, profondeur: int, couleurs: dict = None) -> tuple:
	return (profondeur, CREATEUR / sous_chemin / "walk.png", couleurs or {})   # Retourne le triplet (profondeur, chemin, couleurs).


# Raccourci vers un calque du dossier ulpc_complements/.
def _u(sous_chemin: str, profondeur: int, couleurs: dict = None) -> tuple:
	return (profondeur, COMPLEMENTS / sous_chemin / "walk.png", couleurs or {})   # Retourne le triplet (profondeur, chemin, couleurs).


# Recolore une vignette 64x64 selon les palettes du jeu (même tolérance que palette.gdshader).
def _recolorer(image: Image.Image, reglage: dict) -> Image.Image:
	if not reglage:                                                          # Aucun réglage couleur :
		return image                                                         # on garde le calque tel quel.
	sources, cibles = [], []                                                 # Listes parallèles des couleurs d'origine et cibles.
	for matiere, base in (                                                   # Parcourt les 4 matières recolorables.
		("peau", f.BASE_PEAU),                                               # Tons de peau d'origine.
		("yeux", f.BASE_YEUX),                                               # Tons d'yeux d'origine.
		("cheveux", f.BASE_CHEVEUX),                                         # Tons de cheveux d'origine.
		("tissu", f.BASE_TISSU),                                             # Tons de tissu d'origine.
	):
		if matiere in reglage:                                               # Si cette matière est demandée :
			sources.extend(base)                                             # ajoute les 3 ou 6 tons source...
			cibles.extend(PALETTES_EXTRA[matiere][reglage[matiere]])         # ... et les tons de la palette choisie.
	seuil_carre = (0.035 * 255.0) ** 2                                       # Même seuil de distance RGB que le shader du jeu.
	pixels = image.load()                                                    # Accès direct aux pixels de la vignette.
	for y in range(image.height):                                            # Parcourt chaque ligne.
		for x in range(image.width):                                         # Parcourt chaque colonne.
			r, g, b, a = pixels[x, y]                                        # Lit la couleur RGBA du pixel.
			if a == 0:                                                       # Pixel transparent :
				continue                                                     # on le laisse vide.
			meilleur, trouve = seuil_carre, -1                               # Initialise la recherche de correspondance.
			for i, (sr, sg, sb) in enumerate(sources):                       # Compare aux couleurs source.
				d = (r - sr) ** 2 + (g - sg) ** 2 + (b - sb) ** 2            # Distance quadratique RGB.
				if d < meilleur:                                             # Couleur plus proche trouvée :
					meilleur, trouve = d, i                                  # mémorise la distance et l'indice.
			if trouve >= 0:                                                  # Si une couleur correspond :
				tr, tg, tb = cibles[trouve]                                  # récupère la couleur cible...
				pixels[x, y] = (tr, tg, tb, a)                               # ... et l'applique en gardant la transparence.
	return image                                                             # Renvoie la vignette recolorée.


# Assemble les calques LPC triés par profondeur (pose de face, rangée 2) en 256 x 256 pixels nets.
def _assembler_sprite(calques: list, sortie) -> None:
	toile = Image.new("RGBA", (64, 64), (0, 0, 0, 0))                        # Toile transparente 64x64 de la vignette.
	for _, chemin, couleurs in sorted(calques, key=lambda c: c[0]):          # Trie les calques du plus bas au plus haut.
		if not chemin.exists():                                              # Ignore proprement si un calque manque.
			continue                                                         # Passe au calque suivant.
		planche = Image.open(chemin).convert("RGBA")                         # Charge la planche LPC complète.
		vignette = planche.crop((0, 2 * 64, 64, 3 * 64))                     # Découpe colonne 0, rangée 2 (pose de face).
		vignette = _recolorer(vignette, couleurs)                            # Applique les palettes demandées.
		toile.alpha_composite(vignette)                                      # Superpose le calque sur la toile.
	toile.resize((256, 256), Image.NEAREST).save(sortie)                     # Agrandit x4 sans flou et enregistre le PNG.


# Fabrique un petit bandeau de sol herbeux et fleuri (220 x 72) depuis les vraies planches du jeu.
def _fabriquer_decor_sol() -> None:
	terrain = Image.open(LPC / "decors" / "Atlas" / "terrain_atlas.png").convert("RGBA")   # Planche des sols et buissons du jeu.
	fleurs = Image.open(LPC / "decors" / "fleurs" / "fleurs_couleurs.png").convert("RGBA") # Planche des fleurs du jeu.
	herbe = terrain.crop((22 * 32, 3 * 32, 23 * 32, 4 * 32))                 # Tuile d'herbe verte du jeu (32 x 32).
	bande = Image.new("RGBA", (224, 64), (0, 0, 0, 255))                     # Bande de sol de la largeur d'une carte.
	for tx in range(7):                                                      # Répète la tuile sur 7 colonnes.
		for ty in range(2):                                                  # Répète la tuile sur 2 lignes.
			bande.paste(herbe, (tx * 32, ty * 32))                           # Pose l'herbe du jeu.
	buisson = terrain.crop((417, 864, 448, 894))                             # Petit buisson à baies du jeu.
	fleur_j = fleurs.crop((0, 32, 32, 64))                                   # Touffe de fleurs jaunes du jeu.
	fleur_b = fleurs.crop((0, 64, 32, 96))                                   # Touffe de fleurs bleues du jeu.
	bande.alpha_composite(buisson, (6, 20))                                  # Plante un buisson à gauche (carte jamais vide).
	bande.alpha_composite(fleur_j, (168, 28))                                # Plante des fleurs jaunes à droite.
	bande.alpha_composite(fleur_b, (28, 30))                                 # Plante des fleurs bleues devant.
	bande.resize((448, 128), Image.NEAREST).save(DOSSIER_DEST / "sol_vivant.png")   # Enregistre le sol fleuri x2.


# Définit les 21 recettes de sprites (7 personnages x 3 styles A, B, C) avec les vrais calques LPC.
def _recettes() -> dict:
	return {
		# --- 1. KAEL DORRAN : rival lâche, foudre tape-à-l'œil ---
		"kael_A.png": [
			_c("shadow/adult", 0), _c("cape/solid/bg", 5, {"tissu": "Marine"}),
			_c("body/bodies/male", 10, {"peau": "Claire"}),
			_c("legs/pants2/male", 20, {"tissu": "Charbon"}), _c("feet/boots/rimmed/male", 25, {"tissu": "Noir"}),
			_c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Marine"}),
			_c("torso/armour/leather/male", 60), _c("cape/solid/fg", 85, {"tissu": "Marine"}),
			_c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Bleus"}),
			_c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Bleus"}),
			_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Blonds"}), _c("hair/swoop/adult", 120, {"cheveux": "Blonds"}),
		],
		"kael_B.png": [
			_c("shadow/adult", 0), _c("body/bodies/male", 10, {"peau": "Claire"}),
			_c("legs/pants/male", 20, {"tissu": "Noir"}), _c("feet/boots/fold/male", 25, {"tissu": "Cuir"}),
			_c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Beige"}),
			_u("torso/jacket/collared/male/maroon", 45), _c("torso/waist/belt_leather/male", 70),
			_c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Ambre"}),
			_c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Ambre"}),
			_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Châtains"}), _c("hair/parted/adult", 120, {"cheveux": "Châtains"}),
		],
		"kael_C.png": [
			_c("shadow/adult", 0), _c("cape/solid/bg", 5, {"tissu": "Jaune"}),
			_c("body/bodies/male", 10, {"peau": "Ambrée"}),
			_c("legs/pants2/male", 20, {"tissu": "Charbon"}), _c("feet/boots/rimmed/male", 25, {"tissu": "Noir"}),
			_c("torso/clothes/longsleeve/longsleeve2_vneck/male", 35, {"tissu": "Charbon"}),
			_c("torso/clothes/vest_open/male/white", 45, {"tissu": "Jaune"}), _c("cape/solid/fg", 85, {"tissu": "Jaune"}),
			_c("head/heads/human/male", 100, {"peau": "Ambrée", "yeux": "Dorés"}),
			_c("head/faces/male/neutral", 101, {"peau": "Ambrée", "yeux": "Dorés"}),
			_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Roux"}), _c("hair/spiked/adult", 120, {"cheveux": "Roux"}),
		],
		# --- 2. SÉRAPHIN : chef de l'Église de l'Aube, lumière solennelle ---
		"seraphin_A.png": [
			_c("shadow/adult", 0), _c("cape/solid/bg", 5, {"tissu": "Jaune"}),
			_c("body/bodies/male", 10, {"peau": "Claire"}),
			_c("legs/skirts/plain/male", 20, {"tissu": "Blanc"}), _c("feet/shoes/basic/male", 15, {"tissu": "Beige"}),
			_c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Blanc"}),
			_c("cape/solid/fg", 85, {"tissu": "Jaune"}),
			_c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Dorés"}),
			_c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Dorés"}),
			_c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Blancs"}), _c("hair/long_straight/adult", 120, {"cheveux": "Blancs"}),
		],
		"seraphin_B.png": [
			_c("shadow/adult", 0), _c("cape/solid/bg", 5, {"tissu": "Charbon"}),
			_c("body/bodies/male", 10, {"peau": "Claire"}),
			_c("legs/skirts/plain/male", 20, {"tissu": "Blanc"}), _c("feet/shoes/basic/male", 15, {"tissu": "Noir"}),
			_c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Blanc"}),
			_c("cape/solid/fg", 85, {"tissu": "Blanc"}),
			_c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Dorés"}),
			_c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Dorés"}),
			_c("hat/cloth/hood/adult", 125, {"tissu": "Blanc"}),
		],
		"seraphin_C.png": [
			_c("shadow/adult", 0), _c("body/bodies/male", 10, {"peau": "Claire"}),
			_c("legs/skirts/plain/male", 20, {"tissu": "Marine"}), _c("feet/boots/fold/male", 25, {"tissu": "Beige"}),
			_u("torso/clothes/longsleeve/formal/male/white", 35), _c("torso/waist/belt_leather/male", 70),
			_c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Bleus"}),
			_c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Bleus"}),
			_c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Gris"}), _c("hair/parted/adult", 120, {"cheveux": "Gris"}),
		],
		# --- 3. KAELEN (RANG A) : meneur d'escouade stoïque, espadon, terre ---
		"kaelen_A.png": [
			_c("shadow/adult", 0), _c("cape/solid/bg", 5, {"tissu": "Forêt"}),
			_c("body/bodies/male", 10, {"peau": "Mate"}),
			_c("legs/pants/male", 20, {"tissu": "Charbon"}), _c("feet/boots/rimmed/male", 25, {"tissu": "Noir"}),
			_c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Brun"}),
			_u("torso/armour/plate/male", 60), _c("cape/solid/fg", 85, {"tissu": "Forêt"}),
			_c("head/heads/human/male", 100, {"peau": "Mate", "yeux": "Marron"}),
			_c("head/faces/male/neutral", 101, {"peau": "Mate", "yeux": "Marron"}),
			_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Gris"}), _c("hair/curtains/adult", 120, {"cheveux": "Gris"}),
		],
		"kaelen_B.png": [
			_c("shadow/adult", 0), _c("body/bodies/male", 10, {"peau": "Ambrée"}),
			_c("legs/pants2/male", 20, {"tissu": "Brun"}), _c("feet/boots/fold/male", 25, {"tissu": "Cuir"}),
			_c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Beige"}),
			_u("torso/armour/legion/male", 60),
			_c("head/heads/human/male", 100, {"peau": "Ambrée", "yeux": "Ambre"}),
			_c("head/faces/male/neutral", 101, {"peau": "Ambrée", "yeux": "Ambre"}),
			_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Noirs"}), _c("hair/buzzcut/adult", 120, {"cheveux": "Noirs"}),
		],
		"kaelen_C.png": [
			_c("shadow/adult", 0), _c("cape/solid/bg", 5, {"tissu": "Charbon"}),
			_c("body/bodies/male", 10, {"peau": "Claire"}),
			_c("legs/pants/male", 20, {"tissu": "Brun"}), _c("feet/boots/rimmed/male", 25, {"tissu": "Cuir"}),
			_u("torso/jacket/collared/male/brown", 45), _c("torso/waist/belt_leather/male", 70),
			_c("cape/solid/fg", 85, {"tissu": "Charbon"}),
			_c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Verts"}),
			_c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Verts"}),
			_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Châtains"}), _c("hair/halfmessy/adult", 120, {"cheveux": "Châtains"}),
		],
		# --- 4. KYO L'ÉCLAIR (RANG A) : éclaireur rapide, dagues, foudre ---
		"kyo_A.png": [
			_c("shadow/adult", 0), _c("body/bodies/male", 10, {"peau": "Claire"}),
			_c("legs/pants2/male", 20, {"tissu": "Noir"}), _c("feet/boots/fold/male", 25, {"tissu": "Noir"}),
			_c("torso/clothes/sleeveless/sleeveless2_vneck/male", 35, {"tissu": "Charbon"}),
			_c("neck/scarf", 90, {"tissu": "Jaune"}),
			_c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Dorés"}),
			_c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Dorés"}),
			_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Noirs"}), _c("hair/spiked/adult", 120, {"cheveux": "Noirs"}),
		],
		"kyo_B.png": [
			_c("shadow/adult", 0), _c("body/bodies/male", 10, {"peau": "Ambrée"}),
			_c("legs/cuffed/male", 20, {"tissu": "Charbon"}), _c("feet/shoes/basic/male", 15, {"tissu": "Noir"}),
			_u("torso/jacket/collared/male/navy", 45), _c("neck/scarf", 90, {"tissu": "Jaune"}),
			_c("head/heads/human/male", 100, {"peau": "Ambrée", "yeux": "Ambre"}),
			_c("head/faces/male/neutral", 101, {"peau": "Ambrée", "yeux": "Ambre"}),
			_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Corbeau"}), _c("hair/messy1/adult", 120, {"cheveux": "Corbeau"}),
		],
		"kyo_C.png": [
			_c("shadow/adult", 0), _c("body/bodies/male", 10, {"peau": "Claire"}),
			_c("legs/pants/male", 20, {"tissu": "Charbon"}), _c("feet/boots/basic/thin", 25, {"tissu": "Cuir"}),
			_c("torso/clothes/longsleeve/longsleeve2_vneck/male", 35, {"tissu": "Charbon"}),
			_c("torso/clothes/vest_open/male/white", 45, {"tissu": "Blanc"}),
			_c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Bleus"}),
			_c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Bleus"}),
			_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Blonds"}), _c("hair/spiked/adult", 120, {"cheveux": "Blonds"}),
			_c("hat/headband/tied/adult", 125, {"tissu": "Rouge"}),
		],
		# --- 5. SHIORI LA VOYANTE (RANG A) : soutien arcanique, barrières, eau ---
		"shiori_A.png": [
			_c("shadow/adult", 0), _c("cape/solid/bg", 5, {"tissu": "Marine"}),
			_c("body/bodies/female", 10, {"peau": "Claire"}),
			_c("legs/skirts/plain/thin", 20, {"tissu": "Marine"}), _c("feet/boots/basic/thin", 25, {"tissu": "Noir"}),
			_u("dress/bodice/female/blue", 35), _c("cape/solid/fg", 85, {"tissu": "Marine"}),
			_c("head/heads/human/female", 100, {"peau": "Claire", "yeux": "Bleus"}),
			_c("head/faces/female/neutral", 101, {"peau": "Claire", "yeux": "Bleus"}),
			_c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Noirs"}), _c("hair/long_straight/adult", 120, {"cheveux": "Noirs"}),
		],
		"shiori_B.png": [
			_c("shadow/adult", 0), _c("body/bodies/female", 10, {"peau": "Claire"}),
			_c("legs/skirts/straight/thin", 20, {"tissu": "Marine"}), _c("feet/boots/basic/thin", 25, {"tissu": "Beige"}),
			_c("torso/clothes/longsleeve/longsleeve2/female", 35, {"tissu": "Blanc"}),
			_u("shoulders/mantal/thin", 84, {"tissu": "Marine"}),
			_c("head/heads/human/female", 100, {"peau": "Claire", "yeux": "Violets"}),
			_c("head/faces/female/neutral", 101, {"peau": "Claire", "yeux": "Violets"}),
			_c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Gris"}), _c("hair/bangs_bun/adult", 120, {"cheveux": "Gris"}),
		],
		"shiori_C.png": [
			_c("shadow/adult", 0), _c("body/bodies/female", 10, {"peau": "Ambrée"}),
			_c("legs/skirts/plain/thin", 20, {"tissu": "Marine"}), _c("feet/boots/basic/thin", 25, {"tissu": "Cuir"}),
			_u("dress/bodice/female/lavender", 35),
			_c("head/heads/human/female", 100, {"peau": "Ambrée", "yeux": "Bleus"}),
			_c("head/faces/female/neutral", 101, {"peau": "Ambrée", "yeux": "Bleus"}),
			_c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Châtains"}),
			_c("hair/long_tied/adult/bg", 8, {"cheveux": "Châtains"}), _c("hair/long_tied/adult/fg", 120, {"cheveux": "Châtains"}),
			_u("hat/cloth/hijab/thin", 125, {"tissu": "Marine"}),
		],
		# --- 6. GOJO (RANG S) : élite désinvolte, Lumière/Ombre/Vide (proposé par Claude) ---
		"gojo_A.png": [
			_c("shadow/adult", 0), _c("body/bodies/male", 10, {"peau": "Claire"}),
			_c("legs/pants/male", 20, {"tissu": "Noir"}), _c("feet/boots/rimmed/male", 25, {"tissu": "Noir"}),
			_u("torso/jacket/collared/male/black", 45),
			_c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Bleus"}),
			_c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Bleus"}),
			_c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Blancs"}), _c("hair/spiked/adult", 120, {"cheveux": "Blancs"}),
			_c("hat/headband/tied/adult", 125, {"tissu": "Noir"}),
		],
		"gojo_B.png": [
			_c("shadow/adult", 0), _c("body/bodies/male", 10, {"peau": "Claire"}),
			_c("legs/pants2/male", 20, {"tissu": "Charbon"}), _c("feet/shoes/basic/male", 15, {"tissu": "Noir"}),
			_u("torso/jacket/collared/male/navy", 45),
			_c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Bleus"}),
			_c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Bleus"}),
			_c("facial/glasses/round/adult", 112),
			_c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Blancs"}), _c("hair/messy2/adult", 120, {"cheveux": "Blancs"}),
		],
		"gojo_C.png": [
			_c("shadow/adult", 0), _c("cape/solid/bg", 5, {"tissu": "Charbon"}),
			_c("body/bodies/male", 10, {"peau": "Claire"}),
			_c("legs/pants/male", 20, {"tissu": "Noir"}), _c("feet/boots/fold/male", 25, {"tissu": "Noir"}),
			_u("torso/clothes/longsleeve/formal/male/white", 35), _c("cape/solid/fg", 85, {"tissu": "Charbon"}),
			_c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Violets"}),
			_c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Violets"}),
			_c("facial/glasses/round/adult", 112),
			_c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Blancs"}), _c("hair/curtains/adult", 120, {"cheveux": "Blancs"}),
		],
		# --- 7. RIKU « LE CAILLOU » (proposé par Claude) : rival Rang E têtu, terre ---
		"riku_A.png": [
			_c("shadow/adult", 0), _c("body/bodies/male", 10, {"peau": "Ambrée"}),
			_c("legs/cuffed/male", 20, {"tissu": "Brun"}), _c("feet/shoes/basic/male", 15, {"tissu": "Cuir"}),
			_c("torso/clothes/sleeveless/sleeveless2_vneck/male", 35, {"tissu": "Beige"}),
			_c("torso/waist/belt_leather/male", 70),
			_c("head/heads/human/male", 100, {"peau": "Ambrée", "yeux": "Marron"}),
			_c("head/faces/male/neutral", 101, {"peau": "Ambrée", "yeux": "Marron"}),
			_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Brun foncé"}), _c("hair/messy1/adult", 120, {"cheveux": "Brun foncé"}),
			_c("hat/headband/tied/adult", 125, {"tissu": "Rouge"}),
		],
		"riku_B.png": [
			_c("shadow/adult", 0), _c("body/bodies/male", 10, {"peau": "Mate"}),
			_c("legs/cuffed/male", 20, {"tissu": "Charbon"}), _c("feet/boots/fold/male", 25, {"tissu": "Cuir"}),
			_c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Brun"}),
			_c("torso/armour/leather/male", 60),
			_c("head/heads/human/male", 100, {"peau": "Mate", "yeux": "Ambre"}),
			_c("head/faces/male/neutral", 101, {"peau": "Mate", "yeux": "Ambre"}),
			_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Roux"}), _c("hair/spiked/adult", 120, {"cheveux": "Roux"}),
		],
		"riku_C.png": [
			_c("shadow/adult", 0), _c("body/bodies/male", 10, {"peau": "Claire"}),
			_c("legs/pants2/male", 20, {"tissu": "Brun"}), _c("feet/boots/rimmed/male", 25, {"tissu": "Cuir"}),
			_c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Beige"}),
			_c("torso/clothes/vest_open/male/white", 45, {"tissu": "Forêt"}), _c("torso/waist/belt_leather/male", 70),
			_c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Verts"}),
			_c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Verts"}),
			_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Noirs"}), _c("hair/mop/adult", 120, {"cheveux": "Noirs"}),
		],
	}


# Génère les 21 portraits LPC et le sol fleuri dans images/persos_rivaux/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	_fabriquer_decor_sol()                                                   # Prépare le bandeau d'herbe et fleurs du jeu.
	for nom_fichier, calques in _recettes().items():                         # Parcourt chaque portrait A, B, C des 7 personnages.
		_assembler_sprite(calques, DOSSIER_DEST / nom_fichier)               # Assemble et enregistre le PNG 256 x 256.


# Dessine une carte personnage (220 x 222) avec vrai sprite LPC, sol fleuri et légende courte.
def _carte_perso(perso: dict, lettre: str, gauche: int, haut: int) -> str:
	nom_img = f"{perso['cle']}_{lettre}.png"                                 # Nom du fichier PNG généré pour ce style.
	legende = perso["styles"][lettre]                                        # Légende courte décrivant le style choisi.
	ligne_claude = (                                                         # Affiche l'annotation « proposé par Claude » si présente.
		f'<div style="font-size:10px;color:{f.OR};line-height:1.2;margin-top:2px">{perso["claude"]}</div>'
		if perso["claude"] else ""
	)
	return (                                                                 # Carte sombre bordée d'or discret, posée sur la grille.
		f'<div style="position:absolute;left:{gauche}px;top:{haut}px;width:220px;height:222px;'
		f'background:rgba(18,15,26,.92);border:2px solid {f.BORD};border-radius:8px;overflow:hidden">'
		f'<img src="images/persos_rivaux/sol_vivant.png" alt="" '
		f'style="position:absolute;left:0;top:76px;width:220px;height:64px;image-rendering:pixelated;opacity:0.92">'
		f'<img src="images/persos_rivaux/{nom_img}" alt="{perso["nom"]} {lettre}" '
		f'style="position:absolute;left:46px;top:6px;width:128px;height:128px;image-rendering:pixelated">'
		f'<div style="position:absolute;left:8px;top:8px;padding:2px 7px;background:#120f1a;'
		f'border:1px solid {f.OR};border-radius:5px;font-size:11px;font-weight:700;color:{f.OR2}">{lettre}</div>'
		f'<div style="position:absolute;left:8px;right:8px;top:142px;text-align:center">'
		f'<div style="font-size:12px;font-weight:700;color:#ece6d8;line-height:1.2">{perso["nom"]}</div>'
		f'<div style="font-size:10px;color:#b3a9c2;line-height:1.2;margin-top:2px">{perso["sous_titre"]}</div>'
		f'<div style="font-size:11px;color:#9ee88c;font-weight:700;margin-top:4px">{legende}</div>'
		f'{ligne_claude}'
		f'</div></div>'
	)


# Dessine l'encadré de rappel des règles d'Issouf et des éléments « proposés par Claude » (8e case).
def _carte_regles(gauche: int, haut: int) -> str:
	return (                                                                 # Encadré en bas à droite pour équilibrer la grille 4 x 2.
		f'<div style="position:absolute;left:{gauche}px;top:{haut}px;width:220px;height:222px;'
		f'background:rgba(18,15,26,.94);border:2px solid {f.OR};border-radius:8px;padding:10px 12px;box-sizing:border-box">'
		f'<div style="font-size:12px;font-weight:700;color:{f.OR2};margin-bottom:6px">Règles &amp; repères</div>'
		f'<div style="font-size:11px;color:#ece6d8;line-height:1.35">'
		f'• <b>Mélange libre</b> : on peut choisir un style différent par personnage (ex. Kael A + Gojo B).<br>'
		f'• <b>Cartes jamais vides</b> : plantes, fleurs et décor partout.<br>'
		f'• <b>Grandes villes</b> : 2 ou 3 cartes (quartiers) et rues larges.<br>'
		f'• <span style="color:{f.OR}"><b>Proposé par Claude</b></span> : tics des persos, éléments de Gojo, et Riku en entier.'
		f'</div></div>'
	)


# Assemble l'écran 960 x 540 complet pour une lettre de proposition (A, B ou C).
def _maquette(lettre: str, titre_style: str) -> str:
	bandeau = (                                                              # Bandeau titre en haut de l'écran.
		f'<div style="position:absolute;left:22px;right:22px;top:12px;height:36px;'
		f'background:rgba(18,15,26,.92);border:2px solid {f.OR};border-radius:8px;'
		f'display:flex;align-items:center;justify-content:space-between;padding:0 14px">'
		f'<span style="font-size:14px;font-weight:700;color:{f.OR2}">Proposition {lettre} — {titre_style}</span>'
		f'<span style="font-size:12px;color:#b3a9c2">7 personnages · Styles A, B, C mélangeables</span>'
		f'</div>'
	)
	cartes = ""                                                              # Accumule le HTML des 7 cartes personnages.
	for i, perso in enumerate(PERSONNAGES):                                  # Place 4 cartes en haut, 3 cartes en bas.
		col = i % 4                                                          # Numéro de colonne (0 à 3).
		lig = i // 4                                                         # Numéro de ligne (0 ou 1).
		cartes += _carte_perso(perso, lettre, 22 + col * 232, 58 + lig * 234)   # Ajoute la carte positionnée sur la grille.
	cartes += _carte_regles(22 + 3 * 232, 58 + 234)                          # Ajoute l'encadré des règles dans la 8e case.
	return f.ecran(bandeau + cartes, "#27402a", voile=False)                 # Retourne l'écran 960 x 540 sur fond vert forêt.


# Renvoie la page « Les rivaux et l'élite (Kael, Séraphin, rangs A et S) » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Une seule page avec les trois propositions A, B, C.
		"id": "persos_rivaux",                                               # Identifiant unique de la page dans le site.
		"nom": "Les rivaux et l'élite",                                      # Titre court dans l'onglet et la liste.
		"titre": "Les rivaux et l'élite (Kael, Séraphin, rangs A et S)",     # Grand titre affiché en haut de la page.
		"intro": (                                                           # Rappel de la bible et des règles d'Issouf.
			"Les 7 personnages de la section 2 de la bible (Kael Dorran, Séraphin, Kaelen, Kyo l'Éclair, Shiori, Gojo, Riku). "
			"Vous pouvez mélanger A, B et C librement d'un personnage à l'autre. "
			"Règles d'Issouf : cartes et villages jamais vides (plantes et décor partout), grandes villes en 2 ou 3 cartes (quartiers) avec rues larges. "
			"Tout ce qui vient de Claude dans la bible (tics, éléments de Gojo, Riku) est marqué « proposé par Claude »."
		),
		"choisir": [                                                         # Les trois propositions A, B, C à départager ou mélanger.
			p(
				"A",
				"Panoplie A — Classique épique & fidèle aux rôles",
				"Tenues marquées par le rôle (cape de milicien pour Kael, blanc et or pour Séraphin, plates pour Kaelen, bandeau noir pour Gojo). "
				"Mélange possible avec B et C par personnage.",
				_maquette("A", "Classique épique"),
			),
			p(
				"B",
				"Panoplie B — Sobre, réaliste & lunettes",
				"Allures plus terre-à-terre (veste bordeaux pour Kael, capuche pour Séraphin, légion pour Kaelen, lunettes rondes pour Gojo). "
				"Mélange possible avec A et C par personnage.",
				_maquette("B", "Sobre et réaliste"),
			),
			p(
				"C",
				"Panoplie C — Contrastée & originale",
				"Silhouettes très distinctes (cape or pour Kael, tunique formelle pour Séraphin, voile pour Shiori, manteau clair pour Gojo). "
				"Mélange possible avec A et B par personnage.",
				_maquette("C", "Contrastée et originale"),
			),
		],
	}]
