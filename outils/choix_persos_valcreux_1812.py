# choix_persos_valcreux_1812.py : maquettes du 18/12 pour « Les villageois de Valcreux » (propositions A, B, C).

from PIL import Image                                                        # Pour découper, recolorer et assembler les vrais sprites du jeu.
import fabriquer_choix as f                                                  # Couleurs, chemins et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "persos_valcreux"                                  # Dossier cible des images préparées pour cette page.
LPC = f.LPC                                                                  # Raccourci vers les planches graphiques LPC du projet.
CREATEUR = f.CREATEUR                                                        # Calques du créateur de personnage (createur/).
COMPLEMENTS = f.COMPLEMENTS                                                  # Calques complémentaires (ulpc_complements/).
CAPTURE_VALCREUX = f.RACINE / "captures" / "jour_valcreux_pont.png"          # Vraie capture de Valcreux pour le fond vivant.
SHIBA_PNG = (                                                                # Planche du shiba rondouillard pour Mochi (assets/).
	LPC / "monstres" / "betes_sauvages" / "lpc_animals_2022_v1.1"
	/ "lpc animals 2022 v1.1" / "combined creature spritesheets"
	/ "dog, shiba 48x48 (Sevarihk).png"
)
CHIEN_JEU_PNG = LPC / "monstres" / "rat_chat_chien" / "lpccatratdog_0.png"   # Planche du chien brun classique déjà dans le jeu.

PALETTES_EXTRA = {                                                           # Palettes de recoloration fidèles à catalogue_apparence.gd.
	"peau": {                                                                # Tons de peau disponibles pour les villageois.
		**f.PALETTES["peau"],                                                # Reprend Claire et Ambrée depuis fabriquer_choix.
		"Mate": f._pal(["#271920", "#503734", "#785946", "#936849", "#ba8454", "#c7935f"]),
	},
	"yeux": {                                                                # Tons d'yeux naturels pour les villageois.
		**f.PALETTES["yeux"],                                                # Reprend Ambre, Dorés et Rouges depuis fabriquer_choix.
		"Bleus": f._pal(["#2a3c49", "#5686ae", "#57cee4"]),                  # Yeux bleus clairs.
		"Verts": f._pal(["#2b4b29", "#53b351", "#84ec50"]),                  # Yeux verts vifs.
		"Marron": f._pal(["#232017", "#544c2e", "#7e4e20"]),                 # Yeux marron chaleureux.
	},
	"cheveux": {                                                             # Tons de cheveux et barbes pour les villageois.
		**f.PALETTES["cheveux"],                                             # Reprend Noirs, Roux, Carotte, Blancs, Gris.
		"Blonds": f._pal(["#331313", "#552b15", "#ac5d1f", "#e09e2b", "#fccf56", "#ffe67d"]),
		"Châtains": f._pal(["#200c0d", "#3a130e", "#63200b", "#81310a", "#b6550e", "#d28102"]),
		"Brun foncé": f._pal(["#050100", "#160701", "#290e02", "#421603", "#5f1f04", "#792806"]),
	},
	"tissu": f.PALETTES["tissu"],                                            # Reprend toutes les couleurs de vêtements du jeu.
}

PERSONNAGES = [                                                              # Les 20 villageois de la section 3 de bible/ch1_personnages.md.
	{
		"cle": "corin", "nom": "Corin", "role": "Garde-chasse · Sentiers",    # Garde-chasse qui entretient les panneaux.
		"echelle": 1.0, "claude": "Caractère & tic proposés par Claude",     # Mention exacte de la bible.
		"styles": {"A": "Tunique forêt, barbe brune", "B": "Cuir de chasse, cheveux roux", "C": "Cape verte, châtain"},
	},
	{
		"cle": "garin", "nom": "Garin", "role": "Porteur grand · Crypte",    # Jeune porteur grand et maladroit.
		"echelle": 1.08, "claude": "Caractère & tic proposés par Claude",    # Légèrement plus grand pour se démarquer d'Elen.
		"styles": {"A": "Grand sac panier, chemise beige", "B": "Gilet cuir, pantalon brun", "C": "Veste bordeaux, sac"},
	},
	{
		"cle": "elen", "nom": "Elen", "role": "Porteuse vive · Crypte",      # Jeune porteuse petite et vive.
		"echelle": 0.90, "claude": "Caractère & tic proposés par Claude",    # Silhouette plus petite que Garin.
		"styles": {"A": "Petite, sac panier, tunique bleue", "B": "Bandeau rouge, chemise claire", "C": "Veste verte, jupe"},
	},
	{
		"cle": "brenna", "nom": "Brenna", "role": "Archère milice · Crypte", # Archère honteuse d'avoir fui devant la Crypte.
		"echelle": 1.0, "claude": "Caractère, tic & don proposés par Claude",# Caractère, tic et don viennent de Claude.
		"styles": {"A": "Plastron cuir, capuche forêt", "B": "Tunique bordeaux, queue basse", "C": "Gilet sombre, bandeau"},
	},
	{
		"cle": "tomas", "nom": "Tomas", "role": "Milicien bouclier · Crypte",# Fils du vieux Mathurin, silencieux et costaud.
		"echelle": 1.06, "claude": "Caractère & tic proposés par Claude",    # Carrure solide et sérieuse.
		"styles": {"A": "Cuir de milice, bleu marine", "B": "Gilet charbon, manches beiges", "C": "Tunique rouge, bottes"},
	},
	{
		"cle": "ysolde", "nom": "Mère Ysolde", "role": "Doyenne · Valcreux", # Grand-mère de Sana, mémoire du village.
		"echelle": 0.95, "claude": "Caractère & tic proposés par Claude",    # Légèrement voûtée.
		"styles": {"A": "Châle brun, cheveux blancs", "B": "Robe bleue douce, chignon", "C": "Tunique beige, jupe grise"},
	},
	{
		"cle": "sana", "nom": "Sana", "role": "Enfant (unique ≠ Tessa)",     # Dessin unique : plus d'apparence partagée avec Tessa.
		"echelle": 0.82, "claude": "Caractère & tic proposés par Claude",    # Enfant petite taille.
		"styles": {"A": "Robe jaune gaie, tresses", "B": "Jupe verte, ruban clair", "C": "Tunique bleue, cheveux longs"},
	},
	{
		"cle": "odile", "nom": "Mère Odile", "role": "Boulangère (≠ Léna)",  # Dessin unique : tablier de farine, distinct de Léna.
		"echelle": 1.0, "claude": "Caractère & tic proposés par Claude",     # Boulangère généreuse et maternelle.
		"styles": {"A": "Tablier blanc fariné, robe rouge", "B": "Tablier sur corsage brun", "C": "Jupe bordeaux, chignon"},
	},
	{
		"cle": "brunn", "nom": "Brunn", "role": "Forgeron · Forge",          # Bras noueux, fidèle à Maître Aldren.
		"echelle": 1.08, "claude": "Caractère & tic proposés par Claude",    # Carrure imposante de forgeron.
		"styles": {"A": "Tablier cuir, barbe noire", "B": "Sans manches, barbe grise", "C": "Chemise charbon, tablier"},
	},
	{
		"cle": "osric", "nom": "Osric", "role": "Chasseur · Collines",       # Chasseur solitaire pragmatique.
		"echelle": 1.0, "claude": "Caractère & tic proposés par Claude",     # Quête Le loup blanc.
		"styles": {"A": "Capuche forêt, barbe châtaine", "B": "Cuir brun, cheveux gris", "C": "Bandana noir, veste"},
	},
	{
		"cle": "margot", "nom": "Margot Gaudin", "role": "Fermière · Champs",# Maîtresse de Mochi et des moutons.
		"echelle": 1.0, "claude": "Caractère & tic proposés par Claude",     # Quête Les moutons qui comptent.
		"styles": {"A": "Corsage vert, foulard jaune", "B": "Robe brune, cheveux roux", "C": "Tablier blanc, jupe bleue"},
	},
	{
		"cle": "hugo", "nom": "Hugo", "role": "Aubergiste (≠ Joren)",        # Dessin unique : distinct de Joren l'apprenti.
		"echelle": 1.02, "claude": "Caractère & tic proposés par Claude",    # Accueillant et calme.
		"styles": {"A": "Tablier d'aubergiste, moustache", "B": "Veste bordeaux, chemise", "C": "Gilet cuir, barbe courte"},
	},
	{
		"cle": "anselme", "nom": "Frère Anselme", "role": "Soigneur (≠ Roland)", # Dessin unique : lunettes rondes, distinct de Roland.
		"echelle": 1.0, "claude": "Caractère & tic proposés par Claude",     # Soigneur doux de la Chapelle.
		"styles": {"A": "Tunique blanche, lunettes rondes", "B": "Robe bleue calme, lunettes", "C": "Capuche claire, lunettes"},
	},
	{
		"cle": "lena", "nom": "Léna", "role": "Habitante (≠ Odile)",         # Dessin unique : grand chapeau de paille, distinct d'Odile.
		"echelle": 1.0, "claude": "Caractère & tic proposés par Claude",     # Coquette et fière de son chapeau.
		"styles": {"A": "Grand chapeau paille, robe bleue", "B": "Chapeau jaune, corsage vert", "C": "Chapeau brun, jupe rouge"},
	},
	{
		"cle": "pia", "nom": "Pia", "role": "Petite curieuse · Valcreux",    # Enfant qui pose dix questions à la suite.
		"echelle": 0.80, "claude": "Caractère & tic proposés par Claude",    # Plus jeune encore que Sana.
		"styles": {"A": "Petite robe rouge, cheveux courts", "B": "Tunique jaune, couettes", "C": "Jupe bleue, cheveux roux"},
	},
	{
		"cle": "roland", "nom": "Roland", "role": "Vieil homme (≠ Anselme)", # Dessin unique : vieux râleur, distinct d'Anselme.
		"echelle": 0.98, "claude": "Caractère & tic proposés par Claude",    # Barbe blanche, sans lunettes.
		"styles": {"A": "Veste grise, barbe blanche", "B": "Pull brun, crâne dégarni", "C": "Gilet charbon, moustache"},
	},
	{
		"cle": "willem", "nom": "Willem", "role": "Menuisier · Valcreux",    # Menuisier taciturne qui répare les toits.
		"echelle": 1.0, "claude": "Caractère & tic proposés par Claude",     # Tenue de charpentier pratique.
		"styles": {"A": "Chemise beige retroussée", "B": "Tablier de menuisier, brun", "C": "Veste cuir, bandana gris"},
	},
	{
		"cle": "haru", "nom": "Haru", "role": "Apprenti cueilleur · Orée",   # Personnage créé dans la section 3 par Claude.
		"echelle": 0.95, "claude": "Personnage entier proposé par Claude",   # Mention explicite de la bible.
		"styles": {"A": "Panier d'herbes, tunique verte", "B": "Bandeau jaune, sac panier", "C": "Chemise beige, cheveux noirs"},
	},
	{
		"cle": "mirei", "nom": "Mirei", "role": "Tisserande · Moulin",       # Personnage créé dans la section 3 par Claude.
		"echelle": 0.98, "claude": "Personnage entier proposé par Claude",   # Mention explicite de la bible.
		"styles": {"A": "Robe douce bleue, chignon", "B": "Tablier clair, jupe forêt", "C": "Corsage bordeaux, longs cheveux"},
	},
	{
		"cle": "mochi", "nom": "Mochi", "role": "Chien de Margot · Champs",  # Chien de berger rondouillard créé par Claude.
		"echelle": 0.85, "claude": "Personnage entier proposé par Claude",   # Mention explicite de la bible.
		"styles": {"A": "Shiba doré rondouillard (face)", "B": "Shiba doré vif (profil)", "C": "Chien brun classique du jeu"},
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
			nom_couleur = reglage[matiere]                                   # Nom de la couleur demandée.
			palette = PALETTES_EXTRA.get(matiere, {}).get(nom_couleur)       # Cherche d'abord dans PALETTES_EXTRA...
			if palette is None:                                              # ... puis dans f.PALETTES.
				palette = f.PALETTES[matiere][nom_couleur]                   # Récupère la palette commune.
			sources.extend(base)                                             # ajoute ses tons d'origine...
			cibles.extend(palette)                                           # ... et les tons de la palette cible.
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


# Découpe les 3 variantes de Mochi depuis les vraies planches d'animaux du jeu.
def _fabriquer_mochi() -> None:
	if SHIBA_PNG.exists():                                                   # Vérifie que la planche du shiba existe.
		shiba = Image.open(SHIBA_PNG).convert("RGBA")                        # Ouvre la planche 48x48 du shiba.
		face = shiba.crop((0, 0, 48, 48))                                    # Pose de face souriante (colonne 0, rangée 0).
		face.resize((192, 192), Image.NEAREST).save(DOSSIER_DEST / "mochi_A.png")   # Enregistre la variante A (face).
		profil = shiba.crop((0, 48, 48, 96))                                 # Pose de profil dynamique (colonne 0, rangée 1).
		profil.resize((192, 192), Image.NEAREST).save(DOSSIER_DEST / "mochi_B.png") # Enregistre la variante B (profil).
	if CHIEN_JEU_PNG.exists():                                               # Vérifie que la planche du chien du jeu existe.
		chien = Image.open(CHIEN_JEU_PNG).convert("RGBA")                    # Ouvre la planche 32x32 du chien brun.
		brun = chien.crop((0, 128, 32, 160))                                 # Pose de face du chien brun (colonne 0, rangée 4).
		brun.resize((192, 192), Image.NEAREST).save(DOSSIER_DEST / "mochi_C.png")   # Enregistre la variante C (chien du jeu).


# Prépare le bandeau d'herbe fleurie (carte jamais vide) et le fond réel de Valcreux.
def _fabriquer_decors() -> None:
	if CAPTURE_VALCREUX.exists():                                            # Vérifie que la capture de Valcreux existe.
		fond = Image.open(CAPTURE_VALCREUX).convert("RGB")                   # Ouvre la vraie capture du village.
		fond.resize((960, 540), Image.NEAREST).save(DOSSIER_DEST / "fond_valcreux.webp", quality=82)
	terrain = Image.open(LPC / "decors" / "Atlas" / "terrain_atlas.png").convert("RGBA")   # Planche des sols du jeu.
	fleurs = Image.open(LPC / "decors" / "fleurs" / "fleurs_couleurs.png").convert("RGBA") # Planche des fleurs du jeu.
	herbe = terrain.crop((22 * 32, 3 * 32, 23 * 32, 4 * 32))                 # Tuile d'herbe verte du jeu (32x32).
	bande = Image.new("RGBA", (96, 32), (0, 0, 0, 255))                      # Bande de sol sous chaque villageois.
	for tx in range(3):                                                      # Répète la tuile sur 3 colonnes.
		bande.paste(herbe, (tx * 32, 0))                                     # Pose l'herbe verte.
	fleur_j = fleurs.crop((0, 32, 32, 64))                                   # Touffe de fleurs jaunes du jeu.
	fleur_b = fleurs.crop((0, 64, 32, 96))                                   # Touffe de fleurs bleues du jeu.
	bande.alpha_composite(fleur_j, (0, 0))                                   # Plante des fleurs jaunes à gauche.
	bande.alpha_composite(fleur_b, (64, 0))                                  # Plante des fleurs bleues à droite.
	bande.resize((192, 64), Image.NEAREST).save(DOSSIER_DEST / "sol_vivant.png")   # Enregistre le sol fleuri x2.


# Construit rapidement une recette humaine masculine ou féminine avec calques de base.
def _homme(peau: str, yeux: str, cheveux: str, coif: str, bas: str, haut: str, pieds: str, extras: list = None) -> list:
	calques = [                                                              # Calques de base communs à un villageois masculin.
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
	if extras:                                                               # Ajoute les accessoires (tablier, barbe, chapeau...).
		calques.extend(extras)                                               # Empile les calques supplémentaires.
	return calques                                                           # Renvoie la liste complète des calques.


# Construit rapidement une recette humaine féminine avec calques de base.
def _femme(peau: str, yeux: str, cheveux: str, coif: str, bas: str, haut: str, pieds: str, extras: list = None) -> list:
	calques = [                                                              # Calques de base communs à une villageoise.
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
	if extras:                                                               # Ajoute les accessoires (tablier, chapeau, panier...).
		calques.extend(extras)                                               # Empile les calques supplémentaires.
	return calques                                                           # Renvoie la liste complète des calques.


# Définit les 57 recettes LPC humaines (19 humains x 3 styles A, B, C) toutes uniques.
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
		# 1. CORIN : garde-chasse des sentiers autour de Valcreux.
		"corin_A.png": _homme("Ambrée", "Marron", "Brun foncé", "parted", (m_pa, {"tissu": "Brun"}), (m_l2, {"tissu": "Forêt"}), (m_bt, {"tissu": "Cuir"}), [_c("beards/beard/trimmed", 110, {"cheveux": "Brun foncé"}), _c("torso/waist/belt_leather/male", 70)]),
		"corin_B.png": _homme("Claire", "Verts", "Roux", "messy1", (m_pa, {"tissu": "Charbon"}), (m_l2, {"tissu": "Beige"}), (m_bt, {"tissu": "Cuir"}), [_c("torso/armour/leather/male", 55), _c("beards/mustache/basic", 110, {"cheveux": "Roux"})]),
		"corin_C.png": _homme("Ambrée", "Ambre", "Châtains", "curtains", (m_pa, {"tissu": "Brun"}), (m_l2, {"tissu": "Vert"}), (m_bt, {"tissu": "Noir"}), [_c("cape/solid/bg", 5, {"tissu": "Forêt"}), _c("cape/solid/fg", 85, {"tissu": "Forêt"})]),
		# 2. GARIN : jeune porteur grand et maladroit (Crypte).
		"garin_A.png": _homme("Claire", "Bleus", "Blonds", "messy1", (m_pa, {"tissu": "Brun"}), (m_l2, {"tissu": "Beige"}), (m_bt, {"tissu": "Cuir"}), [_u("backpack/basket/bg", 4), _u("backpack/basket/fg", 88)]),
		"garin_B.png": _homme("Ambrée", "Marron", "Châtains", "curly_short", (m_pa, {"tissu": "Charbon"}), (m_ts, {"tissu": "Beige"}), (m_bt, {"tissu": "Brun"}), [_c("torso/armour/leather/male", 55), _c("torso/waist/belt_leather/male", 70)]),
		"garin_C.png": _homme("Claire", "Ambre", "Brun foncé", "parted", (m_pa, {"tissu": "Noir"}), (m_l2, {"tissu": "Bordeaux"}), (m_ch, {"tissu": "Cuir"}), [_u("backpack/basket/bg", 4), _u("backpack/basket/fg", 88)]),
		# 3. ELEN : jeune porteuse petite et vive (Crypte).
		"elen_A.png": _femme("Claire", "Bleus", "Châtains", "bob", (f_pa, {"tissu": "Brun"}), (f_l2, {"tissu": "Marine"}), (f_bt, {"tissu": "Cuir"}), [_u("backpack/basket/bg", 4), _u("backpack/basket/fg", 88)]),
		"elen_B.png": _femme("Ambrée", "Verts", "Noirs", "messy1", (f_pa, {"tissu": "Charbon"}), (f_ts, {"tissu": "Blanc"}), (f_ch, {"tissu": "Noir"}), [_c("hat/headband/tied/adult", 130, {"tissu": "Rouge"})]),
		"elen_C.png": _femme("Claire", "Ambre", "Roux", "curtains", (f_ju, {"tissu": "Brun"}), (f_l2, {"tissu": "Vert"}), (f_bt, {"tissu": "Cuir"}), [_c("torso/waist/belt_leather/female", 70)]),
		# 4. BRENNA : archère de la milice.
		"brenna_A.png": _femme("Claire", "Verts", "Brun foncé", "long_straight", (f_pa, {"tissu": "Charbon"}), (f_l2, {"tissu": "Forêt"}), (f_bt, {"tissu": "Cuir"}), [_c("torso/armour/leather/female", 55), _c("hat/cloth/hood/adult", 130, {"tissu": "Forêt"})]),
		"brenna_B.png": _femme("Ambrée", "Marron", "Noirs", "bangs_bun", (f_pa, {"tissu": "Noir"}), (f_l2, {"tissu": "Bordeaux"}), (f_bt, {"tissu": "Noir"}), [_c("torso/waist/belt_leather/female", 70)]),
		"brenna_C.png": _femme("Claire", "Bleus", "Blonds", "bob", (f_pa, {"tissu": "Marine"}), (f_ts, {"tissu": "Charbon"}), (f_bt, {"tissu": "Cuir"}), [_c("hat/headband/tied/adult", 130, {"tissu": "Bordeaux"}), _c("torso/armour/leather/female", 55)]),
		# 5. TOMAS : porteur de bouclier de la milice.
		"tomas_A.png": _homme("Claire", "Marron", "Châtains", "parted", (m_pa, {"tissu": "Charbon"}), (m_l2, {"tissu": "Marine"}), (m_bt, {"tissu": "Cuir"}), [_c("torso/armour/leather/male", 55), _c("torso/waist/belt_leather/male", 70)]),
		"tomas_B.png": _homme("Ambrée", "Ambre", "Noirs", "curly_short", (m_pa, {"tissu": "Noir"}), (m_l2, {"tissu": "Beige"}), (m_bt, {"tissu": "Noir"}), [_c("beards/beard/5oclock_shadow", 110, {"cheveux": "Noirs"})]),
		"tomas_C.png": _homme("Claire", "Bleus", "Brun foncé", "parted", (m_pa, {"tissu": "Brun"}), (m_l2, {"tissu": "Rouge"}), (m_bt, {"tissu": "Cuir"}), [_c("torso/waist/belt_leather/male", 70)]),
		# 6. MÈRE YSOLDE : doyenne du village, grand-mère de Sana.
		"ysolde_A.png": _femme("Claire", "Bleus", "Blancs", "bangs_bun", (f_jd, {"tissu": "Brun"}), (f_l2, {"tissu": "Beige"}), (f_ch, {"tissu": "Brun"}), [_c("cape/solid/bg", 5, {"tissu": "Brun"}), _c("cape/solid/fg", 85, {"tissu": "Brun"})]),
		"ysolde_B.png": _femme("Claire", "Marron", "Gris", "bangs_bun", (f_ju, {"tissu": "Marine"}), (f_l2, {"tissu": "Blanc"}), (f_ch, {"tissu": "Noir"}), []),
		"ysolde_C.png": _femme("Ambrée", "Ambre", "Blancs", "bob", (f_jd, {"tissu": "Charbon"}), (f_l2, {"tissu": "Beige"}), (f_ch, {"tissu": "Cuir"}), [_c("torso/aprons/suspenders/female/white", 65, {"tissu": "Beige"})]),
		# 7. SANA : petite-fille d'Ysolde (dessin unique, distinct de Tessa).
		"sana_A.png": _femme("Claire", "Marron", "Châtains", "long_straight", (f_ju, {"tissu": "Jaune"}), (f_ts, {"tissu": "Blanc"}), (f_ch, {"tissu": "Brun"}), [_c("hat/headband/tied/adult", 130, {"tissu": "Jaune"})]),
		"sana_B.png": _femme("Claire", "Verts", "Blonds", "bob", (f_ju, {"tissu": "Vert"}), (f_l2, {"tissu": "Blanc"}), (f_ch, {"tissu": "Cuir"}), []),
		"sana_C.png": _femme("Ambrée", "Bleus", "Brun foncé", "long_straight", (f_ju, {"tissu": "Marine"}), (f_ts, {"tissu": "Jaune"}), (f_ch, {"tissu": "Noir"}), []),
		# 8. MÈRE ODILE : boulangère au tablier fariné (dessin unique, distinct de Léna).
		"odile_A.png": _femme("Ambrée", "Marron", "Châtains", "bangs_bun", (f_ju, {"tissu": "Rouge"}), (f_l2, {"tissu": "Beige"}), (f_ch, {"tissu": "Brun"}), [_c("torso/aprons/suspenders/female/white", 65, {"tissu": "Blanc"})]),
		"odile_B.png": _femme("Claire", "Ambre", "Roux", "bangs_bun", (f_jd, {"tissu": "Brun"}), (f_l2, {"tissu": "Blanc"}), (f_ch, {"tissu": "Cuir"}), [_c("torso/aprons/suspenders/female/white", 65, {"tissu": "Beige"})]),
		"odile_C.png": _femme("Ambrée", "Verts", "Brun foncé", "bob", (f_ju, {"tissu": "Bordeaux"}), (f_ts, {"tissu": "Blanc"}), (f_ch, {"tissu": "Noir"}), [_c("torso/aprons/suspenders/female/white", 65, {"tissu": "Blanc"})]),
		# 9. BRUNN : forgeron du village.
		"brunn_A.png": _homme("Ambrée", "Marron", "Noirs", "curly_short", (m_pa, {"tissu": "Charbon"}), (m_sl, {"tissu": "Beige"}), (m_bt, {"tissu": "Cuir"}), [_c("torso/aprons/suspenders/male/white", 65, {"tissu": "Cuir"}), _c("beards/beard/medium", 110, {"cheveux": "Noirs"})]),
		"brunn_B.png": _homme("Claire", "Ambre", "Gris", "balding", (m_pa, {"tissu": "Noir"}), (m_sl, {"tissu": "Charbon"}), (m_bt, {"tissu": "Noir"}), [_c("beards/beard/basic", 110, {"cheveux": "Gris"})]),
		"brunn_C.png": _homme("Mate", "Marron", "Brun foncé", "parted", (m_pa, {"tissu": "Brun"}), (m_ts, {"tissu": "Charbon"}), (m_bt, {"tissu": "Cuir"}), [_c("torso/aprons/suspenders/male/white", 65, {"tissu": "Brun"}), _c("beards/beard/trimmed", 110, {"cheveux": "Brun foncé"})]),
		# 10. OSRIC : chasseur solitaire.
		"osric_A.png": _homme("Ambrée", "Verts", "Châtains", "messy1", (m_pa, {"tissu": "Brun"}), (m_l2, {"tissu": "Forêt"}), (m_bt, {"tissu": "Cuir"}), [_c("hat/cloth/hood/adult", 130, {"tissu": "Forêt"}), _c("beards/beard/trimmed", 110, {"cheveux": "Châtains"})]),
		"osric_B.png": _homme("Claire", "Bleus", "Gris", "curtains", (m_pa, {"tissu": "Charbon"}), (m_l2, {"tissu": "Brun"}), (m_bt, {"tissu": "Noir"}), [_c("torso/armour/leather/male", 55), _c("beards/beard/5oclock_shadow", 110, {"cheveux": "Gris"})]),
		"osric_C.png": _homme("Ambrée", "Ambre", "Noirs", "parted", (m_pa, {"tissu": "Noir"}), (m_l2, {"tissu": "Beige"}), (m_bt, {"tissu": "Cuir"}), [_c("hat/cloth/bandana/adult", 130, {"tissu": "Charbon"})]),
		# 11. MARGOT GAUDIN : fermière des champs.
		"margot_A.png": _femme("Claire", "Verts", "Châtains", "curtains", (f_ju, {"tissu": "Vert"}), (f_l2, {"tissu": "Beige"}), (f_bt, {"tissu": "Cuir"}), [_u("hat/pirate/kerchief/adult", 130, {"tissu": "Jaune"})]),
		"margot_B.png": _femme("Ambrée", "Marron", "Roux", "bob", (f_jd, {"tissu": "Brun"}), (f_l2, {"tissu": "Blanc"}), (f_ch, {"tissu": "Cuir"}), [_c("torso/aprons/suspenders/female/white", 65, {"tissu": "Beige"})]),
		"margot_C.png": _femme("Claire", "Bleus", "Blonds", "bangs_bun", (f_ju, {"tissu": "Marine"}), (f_ts, {"tissu": "Blanc"}), (f_ch, {"tissu": "Brun"}), [_c("torso/aprons/suspenders/female/white", 65, {"tissu": "Blanc"})]),
		# 12. HUGO : aubergiste du village (dessin unique, distinct de Joren).
		"hugo_A.png": _homme("Claire", "Marron", "Châtains", "parted", (m_pa, {"tissu": "Charbon"}), (m_l2, {"tissu": "Blanc"}), (m_ch, {"tissu": "Noir"}), [_c("torso/aprons/suspenders/male/white", 65, {"tissu": "Bordeaux"}), _c("beards/mustache/basic", 110, {"cheveux": "Châtains"})]),
		"hugo_B.png": _homme("Ambrée", "Ambre", "Brun foncé", "curly_short", (m_pa, {"tissu": "Noir"}), (m_l2, {"tissu": "Beige"}), (m_ch, {"tissu": "Cuir"}), [_u("torso/jacket/collared/male/maroon", 45)]),
		"hugo_C.png": _homme("Claire", "Verts", "Roux", "curtains", (m_pa, {"tissu": "Brun"}), (m_l2, {"tissu": "Vert"}), (m_bt, {"tissu": "Cuir"}), [_c("beards/beard/trimmed", 110, {"cheveux": "Roux"})]),
		# 13. FRÈRE ANSELME : soigneur à lunettes rondes (dessin unique, distinct de Roland).
		"anselme_A.png": _homme("Claire", "Bleus", "Gris", "parted", (m_pa, {"tissu": "Beige"}), (m_l2, {"tissu": "Blanc"}), (m_ch, {"tissu": "Brun"}), [_c("facial/glasses/round/adult", 115)]),
		"anselme_B.png": _homme("Claire", "Marron", "Blancs", "balding", (m_pa, {"tissu": "Marine"}), (m_l2, {"tissu": "Marine"}), (m_ch, {"tissu": "Noir"}), [_c("facial/glasses/round/adult", 115)]),
		"anselme_C.png": _homme("Ambrée", "Verts", "Châtains", "curtains", (m_pa, {"tissu": "Beige"}), (m_l2, {"tissu": "Blanc"}), (m_ch, {"tissu": "Cuir"}), [_c("hat/cloth/hood/adult", 130, {"tissu": "Beige"}), _c("facial/glasses/round/adult", 115)]),
		# 14. LÉNA : habitante au grand chapeau de paille (dessin unique, distinct d'Odile).
		"lena_A.png": _femme("Claire", "Bleus", "Blonds", "long_straight", (f_ju, {"tissu": "Marine"}), (f_ts, {"tissu": "Blanc"}), (f_ch, {"tissu": "Cuir"}), [_u("hat/pirate/bonnie/adult/tan", 130)]),
		"lena_B.png": _femme("Ambrée", "Verts", "Châtains", "bob", (f_ju, {"tissu": "Vert"}), (f_l2, {"tissu": "Jaune"}), (f_ch, {"tissu": "Brun"}), [_u("hat/pirate/bonnie/adult/yellow", 130)]),
		"lena_C.png": _femme("Claire", "Ambre", "Roux", "long_straight", (f_jd, {"tissu": "Rouge"}), (f_ts, {"tissu": "Beige"}), (f_ch, {"tissu": "Noir"}), [_u("hat/pirate/bonnie/adult/brown", 130)]),
		# 15. PIA : petite curieuse du village.
		"pia_A.png": _femme("Claire", "Ambre", "Noirs", "bob", (f_ju, {"tissu": "Rouge"}), (f_ts, {"tissu": "Blanc"}), (f_ch, {"tissu": "Noir"}), []),
		"pia_B.png": _femme("Ambrée", "Marron", "Châtains", "curtains", (f_ju, {"tissu": "Jaune"}), (f_ts, {"tissu": "Beige"}), (f_ch, {"tissu": "Brun"}), [_c("hat/headband/tied/adult", 130, {"tissu": "Rouge"})]),
		"pia_C.png": _femme("Claire", "Bleus", "Carotte", "bob", (f_ju, {"tissu": "Marine"}), (f_l2, {"tissu": "Blanc"}), (f_ch, {"tissu": "Cuir"}), []),
		# 16. ROLAND : vieil homme râleur (dessin unique, distinct d'Anselme).
		"roland_A.png": _homme("Claire", "Marron", "Blancs", "balding", (m_pa, {"tissu": "Charbon"}), (m_l2, {"tissu": "Charbon"}), (m_ch, {"tissu": "Noir"}), [_c("beards/beard/medium", 110, {"cheveux": "Blancs"})]),
		"roland_B.png": _homme("Ambrée", "Ambre", "Gris", "balding", (m_pa, {"tissu": "Brun"}), (m_l2, {"tissu": "Brun"}), (m_ch, {"tissu": "Cuir"}), [_c("beards/beard/basic", 110, {"cheveux": "Gris"})]),
		"roland_C.png": _homme("Claire", "Bleus", "Blancs", "parted", (m_pa, {"tissu": "Noir"}), (m_l2, {"tissu": "Beige"}), (m_ch, {"tissu": "Brun"}), [_c("beards/mustache/basic", 110, {"cheveux": "Blancs"})]),
		# 17. WILLEM : menuisier taciturne.
		"willem_A.png": _homme("Claire", "Bleus", "Châtains", "parted", (m_pa, {"tissu": "Brun"}), (m_ts, {"tissu": "Beige"}), (m_bt, {"tissu": "Cuir"}), [_c("torso/waist/belt_leather/male", 70)]),
		"willem_B.png": _homme("Ambrée", "Marron", "Brun foncé", "curly_short", (m_pa, {"tissu": "Charbon"}), (m_l2, {"tissu": "Blanc"}), (m_bt, {"tissu": "Brun"}), [_c("torso/aprons/suspenders/male/white", 65, {"tissu": "Brun"})]),
		"willem_C.png": _homme("Claire", "Verts", "Noirs", "messy1", (m_pa, {"tissu": "Noir"}), (m_l2, {"tissu": "Beige"}), (m_bt, {"tissu": "Cuir"}), [_c("hat/cloth/bandana/adult", 130, {"tissu": "Charbon"})]),
		# 18. HARU : apprenti cueilleur d'herbes (proposé par Claude).
		"haru_A.png": _homme("Claire", "Verts", "Brun foncé", "messy1", (m_pa, {"tissu": "Brun"}), (m_l2, {"tissu": "Vert"}), (m_ch, {"tissu": "Cuir"}), [_u("backpack/basket/bg", 4), _u("backpack/basket/fg", 88)]),
		"haru_B.png": _homme("Ambrée", "Ambre", "Châtains", "curtains", (m_pa, {"tissu": "Beige"}), (m_ts, {"tissu": "Forêt"}), (m_ch, {"tissu": "Brun"}), [_c("hat/headband/tied/adult", 130, {"tissu": "Jaune"}), _u("backpack/basket/bg", 4), _u("backpack/basket/fg", 88)]),
		"haru_C.png": _homme("Claire", "Marron", "Noirs", "messy1", (m_pa, {"tissu": "Charbon"}), (m_l2, {"tissu": "Beige"}), (m_bt, {"tissu": "Cuir"}), [_c("torso/waist/belt_leather/male", 70)]),
		# 19. MIREI : tisserande du village (proposé par Claude).
		"mirei_A.png": _femme("Claire", "Bleus", "Noirs", "bangs_bun", (f_jd, {"tissu": "Marine"}), (f_l2, {"tissu": "Blanc"}), (f_ch, {"tissu": "Noir"}), [_u("dress/bodice/female/blue", 45)]),
		"mirei_B.png": _femme("Ambrée", "Marron", "Brun foncé", "bob", (f_ju, {"tissu": "Forêt"}), (f_l2, {"tissu": "Beige"}), (f_ch, {"tissu": "Cuir"}), [_c("torso/aprons/suspenders/female/white", 65, {"tissu": "Blanc"})]),
		"mirei_C.png": _femme("Claire", "Ambre", "Châtains", "long_straight", (f_jd, {"tissu": "Bordeaux"}), (f_l2, {"tissu": "Beige"}), (f_ch, {"tissu": "Brun"}), [_u("dress/bodice/female/maroon", 45)]),
	}


# Copie et fabrique toutes les vraies images (sprites LPC, Mochi, décor de Valcreux) dans images/persos_valcreux/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	_fabriquer_decors()                                                      # Prépare le fond de Valcreux et le sol fleuri.
	_fabriquer_mochi()                                                       # Découpe les 3 variantes du chien Mochi.
	for nom_fichier, calques in _recettes_humaines().items():                # Parcourt chacun des 57 sprites humains (19 x 3).
		_assembler_sprite(calques, DOSSIER_DEST / nom_fichier)               # Assemble et enregistre le PNG 256x256.


# Dessine une carte villageois (180 x 116) avec sol fleuri, sprite unique, légende et mention Claude.
def _carte_perso(perso: dict, lettre: str, gauche: int, haut: int) -> str:
	nom_img = f"{perso['cle']}_{lettre}.png"                                 # Fichier image correspondant au personnage et à la lettre.
	taille = int(74 * perso["echelle"])                                      # Ajuste la taille visuelle (enfants plus petits, costauds plus grands).
	marge_x = (76 - taille) // 2                                             # Centre horizontalement le sprite dans la zone de 76 px.
	marge_y = 92 - taille                                                    # Aligne les pieds sur le sol fleuri en bas de zone.
	bord = f.OR if "entier" in perso["claude"] else f.BORD                   # Met en valeur les personnages créés en entier par Claude.
	return (                                                                 # Carte compacte posée sur la grille 5 x 4.
		f'<div style="position:absolute;left:{gauche}px;top:{haut}px;width:180px;height:116px;'
		f'background:rgba(18,15,26,.90);border:1px solid {bord};border-radius:7px;overflow:hidden">'
		f'<img src="images/persos_valcreux/sol_vivant.png" alt="" '
		f'style="position:absolute;left:2px;top:68px;width:74px;height:25px;image-rendering:pixelated;opacity:0.95">'
		f'<img src="images/persos_valcreux/{nom_img}" alt="{perso["nom"]} {lettre}" '
		f'style="position:absolute;left:{marge_x}px;top:{marge_y}px;width:{taille}px;height:{taille}px;image-rendering:pixelated">'
		f'<div style="position:absolute;left:4px;top:4px;padding:1px 5px;background:#120f1a;'
		f'border:1px solid {f.OR};border-radius:4px;font-size:10px;font-weight:700;color:{f.OR2}">{lettre}</div>'
		f'<div style="position:absolute;left:78px;right:5px;top:5px">'
		f'<div style="font-size:11px;font-weight:700;color:#ece6d8;line-height:1.15">{perso["nom"]}</div>'
		f'<div style="font-size:9px;color:#b3a9c2;line-height:1.15;margin-top:2px">{perso["role"]}</div>'
		f'<div style="font-size:9.5px;color:#9ee88c;font-weight:700;line-height:1.15;margin-top:4px">'
		f'{perso["styles"][lettre]}</div>'
		f'<div style="font-size:8.5px;color:{f.OR2};line-height:1.15;margin-top:4px">{perso["claude"]}</div>'
		f'</div></div>'
	)


# Assemble l'écran 960 x 540 complet pour une lettre de proposition (A, B ou C).
def _maquette(lettre: str, titre_style: str) -> str:
	fond = (                                                                 # Vraie capture de Valcreux en fond discret derrière la grille.
		'<img src="images/persos_valcreux/fond_valcreux.webp" alt="" '
		'style="position:absolute;left:0;top:0;width:960px;height:540px;opacity:0.25;pointer-events:none">'
	)
	bandeau = (                                                              # Bandeau supérieur rappelant les règles d'Issouf et le mélange.
		f'<div style="position:absolute;left:16px;right:16px;top:8px;height:34px;'
		f'background:rgba(18,15,26,.94);border:2px solid {f.OR};border-radius:7px;'
		f'display:flex;align-items:center;justify-content:space-between;padding:0 12px">'
		f'<span style="font-size:13px;font-weight:700;color:{f.OR2}">'
		f'Proposition {lettre} — {titre_style} (20 villageois uniques)</span>'
		f'<span style="font-size:10px;color:#ece6d8">'
		f'Mélange A/B/C libre · Cartes jamais vides (plantes/décor) · Villes en 2-3 quartiers · Rues larges</span>'
		f'</div>'
	)
	cartes = ""                                                              # Accumule les 20 cartes sur une grille 5 colonnes x 4 lignes.
	for i, perso in enumerate(PERSONNAGES):                                  # Parcourt les 20 villageois dans l'ordre de la bible.
		col = i % 5                                                          # Numéro de colonne (0 à 4).
		lig = i // 5                                                         # Numéro de ligne (0 à 3).
		cartes += _carte_perso(perso, lettre, 16 + col * 187, 48 + lig * 122)
	return f.ecran(fond + bandeau + cartes, "#1f3322", voile=False)          # Renvoie l'écran 960 x 540 sur fond vert village.


# Renvoie la page « Les villageois de Valcreux » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Une seule page avec les trois propositions A, B, C.
		"id": "persos_valcreux",                                             # Identifiant unique demandé pour cette page.
		"nom": "Les villageois de Valcreux",                                 # Titre court dans l'onglet et la liste.
		"titre": "Les villageois de Valcreux",                               # Grand titre affiché en haut de la page.
		"intro": (                                                           # Rappel de la bible, des doublons corrigés et des règles d'Issouf.
			"Les 20 villageois de la section 3 de bible/ch1_personnages.md (Corin, Garin, Elen, Brenna, Tomas, "
			"Mère Ysolde, Sana, Mère Odile, Brunn, Osric, Margot Gaudin, Hugo, Frère Anselme, Léna, Pia, Roland, "
			"Willem, Haru, Mirei, Mochi). Chacun reçoit un dessin unique (fin des doublons Odile/Léna, Sana/Tessa, "
			"Hugo/Joren, Anselme/Roland). Vous pouvez mélanger A, B et C librement par personnage. "
			"Règles d'Issouf : cartes et villages jamais vides (plantes et décor partout), grandes villes en 2 ou 3 "
			"cartes (quartiers) et rues larges. Tout ce qui vient de Claude dans la bible est marqué « proposé par Claude »."
		),
		"choisir": [                                                         # Les trois propositions A, B, C à départager ou mélanger.
			p(
				"A",                                                         # Lettre de la proposition A.
				"Panoplie A — Fidèle aux métiers du village",                # Titre de la proposition A.
				"Tenues lisibles dès le premier coup d'œil (tablier blanc d'Odile, chapeau de paille de Léna, "
				"lunettes d'Anselme, panier d'Haru, shiba doré pour Mochi). Mélange possible avec B et C.",
				_maquette("A", "Fidèle aux métiers"),
			),
			p(
				"B",                                                         # Lettre de la proposition B.
				"Panoplie B — Quotidien chaleureux & varié",                 # Titre de la proposition B.
				"Couleurs douces et variantes du quotidien (chapeau jaune pour Léna, veste bordeaux pour Hugo, "
				"tablier de menuisier pour Willem, shiba de profil pour Mochi). Mélange possible avec A et C.",
				_maquette("B", "Quotidien chaleureux"),
			),
			p(
				"C",                                                         # Lettre de la proposition C.
				"Panoplie C — Contrastée & silhouettes marquées",            # Titre de la proposition C.
				"Couleurs plus tranchées pour distinguer vite chaque habitant dans les rues larges de Valcreux "
				"(cape de Corin, capuche d'Anselme, chien brun du jeu pour Mochi). Mélange possible avec A et B.",
				_maquette("C", "Contrastée"),
			),
		],
	}]
