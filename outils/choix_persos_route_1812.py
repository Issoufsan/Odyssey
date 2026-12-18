# choix_persos_route_1812.py : maquettes du 18/12 pour « Les gens de la route et du Relais » (propositions A, B, C).

from PIL import Image                                                        # Manipulation d'images pixel art (PIL).
import math                                                                  # Calcul de distance RGB pour la recoloration.
import fabriquer_choix as f                                                  # Couleurs, chemins et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "persos_route"                                     # Dossier cible des images copiées pour le site.
FOND_SRC = f.RACINE / "captures" / "interieur_auberge.png"                   # Vraie capture de l'auberge utilisée en décor de fond.
OISEAU_SRC = f.LPC / "animaux" / "oiseaux_bluecarrot" / "moineau.png"        # Vraie planche oiseau LPC utilisée pour Pipo.
CLAUDE = "#f0a8d0"                                                           # Rose doux pour marquer tout ce qui est « proposé par Claude ».
TAILLE = 64                                                                  # Taille d'une case LPC standard (64 x 64 px).
RANGEE_FACE = 2                                                              # Rangée 2 = personnage tourné de face.
FACTEUR = 4                                                                  # Agrandissement x4 sans flou (256 x 256 px).
TOLERANCE = 0.035 * 255.0                                                    # Tolérance de recoloration identique au shader du jeu.


# Convertit une couleur hexadécimale (#rrggbb) en triplet RGB entier.
def _rgb(code: str) -> tuple:
	c = code.lstrip("#")                                                     # Retire le dièse en début de chaîne.
	return (int(c[0:2], 16), int(c[2:4], 16), int(c[4:6], 16))               # Retourne les trois composantes 0..255.


# Palettes complémentaires issues de jeu/personnages/catalogue_apparence.gd.
PEAUX_EXTRA = {
	"Olive": [_rgb(c) for c in ("#271920", "#442725", "#7f4c31", "#ae6b3f", "#d38b59", "#e4a47c")],      # Peau olive chaude.
	"Mate": [_rgb(c) for c in ("#271920", "#503734", "#785946", "#936849", "#ba8454", "#c7935f")],       # Peau mate naturelle.
}
CHEVEUX_EXTRA = {
	"Châtains": [_rgb(c) for c in ("#200c0d", "#3a130e", "#63200b", "#81310a", "#b6550e", "#d28102")],   # Cheveux châtains.
	"Brun foncé": [_rgb(c) for c in ("#050100", "#160701", "#290e02", "#421603", "#5f1f04", "#792806")], # Cheveux brun foncé.
	"Auburn": [_rgb(c) for c in ("#260d14", "#3e111a", "#73171e", "#9e1f1f", "#c7341b", "#e74716")],     # Cheveux auburn.
}
TISSUS_EXTRA = {
	"Ardoise": [_rgb(c) for c in ("#1d131e", "#31313e", "#4a5057", "#818b8b", "#b3afa1", "#e5e6c7")],    # Tissu gris ardoise.
	"Ciel": [_rgb(c) for c in ("#1a0d18", "#313148", "#586b90", "#9fbbcb", "#c6eefd", "#ffffff")],       # Tissu bleu ciel.
}
YEUX_EXTRA = {
	"Verts": [_rgb(c) for c in ("#2b4b29", "#53b351", "#84ec50")],           # Yeux verts.
	"Marron": [_rgb(c) for c in ("#232017", "#544c2e", "#7e4e20")],          # Yeux marron.
}


# Retourne la palette demandée en cherchant d'abord dans fabriquer_choix puis dans les extras locaux.
def _palette(categorie: str, nom: str) -> list:
	extras = {"peau": PEAUX_EXTRA, "cheveux": CHEVEUX_EXTRA, "tissu": TISSUS_EXTRA, "yeux": YEUX_EXTRA}
	if nom in extras.get(categorie, {}):                                     # Vérifie d'abord les palettes locales.
		return extras[categorie][nom]                                        # Retourne la liste de triplets RGB.
	for cat in (categorie, *f.PALETTES):                                     # Sinon la palette commune (dans sa catégorie, puis dans les autres)...
		if nom in f.PALETTES.get(cat, {}):
			return f.PALETTES[cat][nom]
	return next(iter(f.PALETTES[categorie].values()))                       # ... et à défaut la première de la catégorie (nom inconnu).


# Construit les deux listes (sources et cibles) pour recolorer un calque LPC selon ses matières.
def _tables_couleurs(reglage: dict) -> tuple:
	sources = []                                                             # Couleurs d'origine à détecter.
	cibles = []                                                              # Couleurs cibles correspondantes.
	corresp = (                                                              # Association clé de réglage -> (base, catégorie).
		("peau", f.BASE_PEAU, "peau"),
		("yeux", f.BASE_YEUX, "yeux"),
		("cheveux", f.BASE_CHEVEUX, "cheveux"),
		("tissu", f.BASE_TISSU, "tissu"),
	)
	for cle, base, cat in corresp:                                           # Parcourt chaque matière possible.
		if cle in reglage:                                                   # Si le calque utilise cette matière :
			sources.extend(base)                                             # ajoute les tons de base...
			cibles.extend(_palette(cat, reglage[cle]))                       # ... et les tons de la palette choisie.
	return sources, cibles                                                   # Retourne la paire de listes.


# Recolore une vignette 64x64 pixel par pixel selon les tables sources/cibles.
def _recolorer(vignette: Image.Image, sources: list, cibles: list) -> None:
	if not sources:                                                          # Rien à recolorer sur ce calque :
		return                                                               # on conserve les couleurs d'origine.
	pixels = vignette.load()                                                 # Accès direct aux pixels RGBA.
	for y in range(vignette.height):                                         # Chaque ligne de la vignette.
		for x in range(vignette.width):                                      # Chaque colonne de la vignette.
			r, g, b, a = pixels[x, y]                                        # Composantes du pixel courant.
			if a == 0:                                                       # Pixel transparent :
				continue                                                     # inutile de le traiter.
			meilleur = TOLERANCE                                             # Plus petite distance RGB trouvée.
			trouve = -1                                                      # Indice de la couleur source la plus proche.
			for i, (sr, sg, sb) in enumerate(sources):                       # Compare aux couleurs de base.
				dist = math.sqrt((r - sr) ** 2 + (g - sg) ** 2 + (b - sb) ** 2)   # Distance euclidienne RGB.
				if dist < meilleur:                                          # Si plus proche que la précédente :
					meilleur = dist                                          # mémorise la distance...
					trouve = i                                               # ... et l'indice retenu.
			if trouve >= 0:                                                  # Correspondance trouvée :
				cr, cg, cb = cibles[trouve]                                  # récupère la couleur cible...
				pixels[x, y] = (cr, cg, cb, a)                               # ... et l'applique en gardant l'alpha.


# Charge un calque LPC, découpe la pose immobile de face (colonne 0, rangée 2) et applique les couleurs.
def _charger_vignette(chemin, reglage: dict) -> Image.Image:
	planche = Image.open(chemin).convert("RGBA")                             # Ouvre la planche LPC en RGBA.
	zone = (0, RANGEE_FACE * TAILLE, TAILLE, (RANGEE_FACE + 1) * TAILLE)     # Case 64x64 de face immobile.
	vignette = planche.crop(zone)                                            # Découpe la vignette.
	sources, cibles = _tables_couleurs(reglage)                              # Prépare les tables de recoloration.
	_recolorer(vignette, sources, cibles)                                    # Applique la recoloration.
	return vignette                                                          # Retourne la vignette prête.


# Assemble une liste de calques triés par profondeur et enregistre le portrait 256x256.
def _fabriquer_perso(nom_fichier: str, calques: list) -> None:
	toile = Image.new("RGBA", (TAILLE, TAILLE), (0, 0, 0, 0))                # Toile transparente 64x64.
	for chemin, _prof, reglage in sorted(calques, key=lambda c: c[1]):       # Empile du plus bas au plus haut.
		vignette = _charger_vignette(chemin, reglage)                        # Prépare le calque recoloré.
		toile.alpha_composite(vignette)                                      # Superpose le calque sur la toile.
	finale = toile.resize((TAILLE * FACTEUR, TAILLE * FACTEUR), Image.NEAREST)   # Agrandit x4 sans flou.
	finale.save(DOSSIER_DEST / nom_fichier)                                  # Enregistre le PNG dans persos_route/.


# Raccourci pour un calque du dossier createur/.
def _c(sous_chemin: str, profondeur: int, couleurs: dict = None) -> tuple:
	return (f.CREATEUR / sous_chemin / "walk.png", profondeur, couleurs or {})   # Chemin complet + profondeur + couleurs.


# Raccourci pour un calque du dossier ulpc_complements/.
def _u(sous_chemin: str, profondeur: int, couleurs: dict = None) -> tuple:
	return (f.COMPLEMENTS / sous_chemin / "walk.png", profondeur, couleurs or {})   # Chemin complet + profondeur + couleurs.


# Découpe et recolore la vraie planche LPC d'oiseau (moineau.png) pour fabriquer les 3 variantes de Pipo le corbeau.
def _fabriquer_pipo() -> None:
	planche = Image.open(OISEAU_SRC).convert("RGBA")                         # Charge la planche 96x256 (cases 32x32).
	base = planche.crop((32, 0, 64, 32))                                     # Prend la pose immobile centrée (32x32).
	variantes = (                                                            # Trois nuances de corbeau pour A, B, C.
		("pipo_A.png", lambda lum, r, g, b: (int(8 + lum * 36), int(14 + lum * 48), int(28 + lum * 76))),
		("pipo_B.png", lambda lum, r, g, b: (int(18 + lum * 64), int(20 + lum * 68), int(24 + lum * 74))),
		("pipo_C.png", lambda lum, r, g, b: (r, g, b) if (r > 170 and g > 100 and b < 90) else (int(6 + lum * 28), int(6 + lum * 28), int(10 + lum * 34))),
	)
	for nom_fichier, teinte in variantes:                                    # Génère chacune des 3 images de Pipo.
		img = base.copy()                                                    # Copie la vignette de base 32x32.
		px = img.load()                                                      # Accès direct aux pixels.
		for y in range(img.height):                                          # Chaque ligne de la vignette.
			for x in range(img.width):                                       # Chaque colonne de la vignette.
				r, g, b, a = px[x, y]                                        # Couleur d'origine.
				if a == 0:                                                   # Pixel transparent :
					continue                                                 # on le laisse transparent.
				lum = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0            # Luminance normalisée 0..1.
				nr, ng, nb = teinte(lum, r, g, b)                            # Calcule la teinte corbeau.
				px[x, y] = (nr, ng, nb, a)                                   # Applique en gardant l'alpha.
		img.resize((128, 128), Image.NEAREST).save(DOSSIER_DEST / nom_fichier)   # Agrandit x4 sans flou (128x128).


# Définit les 9 recettes LPC (A, B, C pour Bertille, Fenouil et Taro).
def _recettes_humains() -> dict:
	return {
		# --- BERTILLE : tenancière chaleureuse du Relais du Vieux Pont ---
		"bertille_A.png": [
			_c("shadow/adult", 0),                                           # Ombre au sol.
			_c("body/bodies/female", 10, {"peau": "Ambrée"}),                # Corps féminin peau ambrée.
			_c("feet/shoes/basic/thin", 15, {"tissu": "Brun"}),              # Chaussures sobres.
			_c("legs/skirts/plain/thin", 20, {"tissu": "Bordeaux"}),         # Jupe longue bordeaux.
			_c("torso/clothes/longsleeve/longsleeve2/female", 35, {"tissu": "Beige"}),   # Chemisier beige.
			_u("torso/aprons/apron_full/female/white", 50),                  # Grand tablier blanc d'aubergiste.
			_c("head/heads/human/female", 100, {"peau": "Ambrée", "yeux": "Marron"}),    # Tête et yeux marron.
			_c("head/faces/female/neutral", 101, {"peau": "Ambrée", "yeux": "Marron"}),  # Visage serein.
			_c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Châtains"}),    # Sourcils châtains.
			_c("hair/bangs_bun/adult", 120, {"cheveux": "Châtains"}),        # Chignon pratique en cuisine.
		],
		"bertille_B.png": [
			_c("shadow/adult", 0),                                           # Ombre au sol.
			_c("body/bodies/female", 10, {"peau": "Claire"}),                # Corps féminin peau claire.
			_c("feet/shoes/basic/thin", 15, {"tissu": "Brun"}),              # Chaussures brunes.
			_c("legs/skirts/plain/thin", 20, {"tissu": "Marine"}),           # Jupe bleu marine.
			_c("torso/clothes/longsleeve/longsleeve2/female", 35, {"tissu": "Blanc"}),   # Chemisier blanc.
			_u("torso/aprons/apron_full/female/tan", 50),                    # Tablier crème/lin.
			_c("head/heads/human/female", 100, {"peau": "Claire", "yeux": "Verts"}),     # Tête et yeux verts.
			_c("head/faces/female/neutral", 101, {"peau": "Claire", "yeux": "Verts"}),   # Visage serein.
			_c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Gris"}),        # Sourcils gris.
			_c("hair/bob_side_part/adult", 120, {"cheveux": "Gris"}),        # Carré gris argenté.
		],
		"bertille_C.png": [
			_c("shadow/adult", 0),                                           # Ombre au sol.
			_c("body/bodies/female", 10, {"peau": "Mate"}),                  # Corps féminin peau mate.
			_c("feet/shoes/basic/thin", 15, {"tissu": "Charbon"}),           # Chaussures charbon.
			_c("legs/skirts/plain/thin", 20, {"tissu": "Forêt"}),            # Jupe vert forêt.
			_c("torso/clothes/longsleeve/longsleeve2/female", 35, {"tissu": "Beige"}),   # Chemisier beige.
			_u("torso/aprons/apron_full/female/brown", 50),                  # Tablier brun robuste.
			_c("head/heads/human/female", 100, {"peau": "Mate", "yeux": "Ambre"}),       # Tête et yeux ambre.
			_c("head/faces/female/neutral", 101, {"peau": "Mate", "yeux": "Ambre"}),     # Visage serein.
			_c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Blancs"}),      # Sourcils blancs.
			_c("hair/bangs_bun/adult", 120, {"cheveux": "Blancs"}),          # Chignon blanc.
		],
		# --- FENOUIL : colporteur bavard de la Vieille Route ---
		"fenouil_A.png": [
			_c("shadow/adult", 0),                                           # Ombre au sol.
			_u("backpack/basket/bg/square", 4),                              # Grand panier/sac de colporteur.
			_c("body/bodies/male", 10, {"peau": "Olive"}),                   # Corps masculin peau olive.
			_c("legs/pants2/male", 20, {"tissu": "Brun"}),                   # Pantalon brun de marche.
			_c("feet/boots/fold/male", 25, {"tissu": "Cuir"}),               # Bottes de route en cuir.
			_c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Forêt"}),     # Tunique vert forêt.
			_c("torso/clothes/vest_open/male/white", 45, {"tissu": "Beige"}),            # Gilet ouvert beige.
			_c("torso/waist/belt_leather/male", 70),                         # Ceinture en cuir.
			_c("head/heads/human/male", 100, {"peau": "Olive", "yeux": "Ambre"}),        # Tête et yeux ambre.
			_c("head/faces/male/neutral", 101, {"peau": "Olive", "yeux": "Ambre"}),      # Visage expressif.
			_c("beards/mustache/basic", 105, {"cheveux": "Brun foncé"}),     # Moustache fine de baratineur.
			_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Brun foncé"}), # Sourcils brun foncé.
			_c("hair/curtains/adult", 120, {"cheveux": "Brun foncé"}),       # Cheveux mi-longs.
			_c("hat/cloth/bandana/adult", 125, {"tissu": "Bordeaux"}),       # Bandana bordeaux de voyageur.
		],
		"fenouil_B.png": [
			_c("shadow/adult", 0),                                           # Ombre au sol.
			_u("backpack/basket/bg/square", 4),                              # Grand panier/sac de colporteur.
			_c("body/bodies/male", 10, {"peau": "Ambrée"}),                  # Corps masculin peau ambrée.
			_c("legs/cuffed/male", 20, {"tissu": "Ardoise"}),                # Pantalon retroussé ardoise.
			_c("feet/shoes/basic/male", 15, {"tissu": "Cuir"}),              # Chaussures de marche.
			_c("torso/clothes/longsleeve/longsleeve2_vneck/male", 35, {"tissu": "Jaune"}), # Tunique safran vive.
			_c("neck/scarf", 90, {"tissu": "Rouge"}),                        # Écharpe rouge voyante.
			_c("head/heads/human/male", 100, {"peau": "Ambrée", "yeux": "Verts"}),       # Tête et yeux verts.
			_c("head/faces/male/neutral", 101, {"peau": "Ambrée", "yeux": "Verts"}),     # Visage expressif.
			_c("beards/mustache/chevron", 105, {"cheveux": "Roux"}),           # Moustache rousse.
			_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Roux"}),       # Sourcils roux.
			_c("hat/cloth/hood_sack/adult", 125, {"tissu": "Cuir"}),         # Capuchon/bonnet de voyage.
		],
		"fenouil_C.png": [
			_c("shadow/adult", 0),                                           # Ombre au sol.
			_u("backpack/basket/bg/square", 4),                              # Grand panier/sac de colporteur.
			_c("body/bodies/male", 10, {"peau": "Claire"}),                  # Corps masculin peau claire.
			_c("legs/pants/male", 20, {"tissu": "Charbon"}),                 # Pantalon charbon.
			_c("feet/boots/fold/male", 25, {"tissu": "Noir"}),               # Bottes noires.
			_c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Ardoise"}),   # Tunique ardoise.
			_c("torso/clothes/vest_open/male/white", 45, {"tissu": "Cuir"}), # Gilet cuir de colporteur.
			_c("torso/waist/belt_leather/male", 70),                         # Ceinture en cuir.
			_c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Marron"}),      # Tête et yeux marron.
			_c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Marron"}),    # Visage expressif.
			_c("beards/mustache/chevron", 105, {"cheveux": "Noirs"}),          # Moustache chevron noire.
			_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Noirs"}),      # Sourcils noirs.
			_c("hair/messy1/adult", 120, {"cheveux": "Noirs"}),              # Cheveux ébouriffés noirs.
		],
		# --- TARO « POÊLE-CHAUDE » (proposé par Claude) : jeune apprenti cuisinier ---
		"taro_A.png": [
			_c("shadow/adult", 0),                                           # Ombre au sol.
			_c("body/bodies/male", 10, {"peau": "Claire"}),                  # Corps masculin peau claire.
			_c("legs/pants/male", 20, {"tissu": "Charbon"}),                 # Pantalon sombre.
			_c("feet/shoes/basic/male", 15, {"tissu": "Brun"}),              # Chaussures de cuisine.
			_c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Beige"}),     # Chemise beige.
			_u("torso/aprons/overalls/male/white", 50),                      # Grand tablier/salopette blanc.
			_c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Ambre"}),       # Tête et yeux ambre.
			_c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Ambre"}),     # Visage jeune.
			_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Noirs"}),      # Sourcils noirs.
			_c("hair/spiked/adult", 120, {"cheveux": "Noirs"}),              # Cheveux en bataille.
			_c("hat/cloth/bandana/adult", 125, {"tissu": "Blanc"}),          # Bandana blanc de cuistot.
		],
		"taro_B.png": [
			_c("shadow/adult", 0),                                           # Ombre au sol.
			_c("body/bodies/male", 10, {"peau": "Ambrée"}),                  # Corps masculin peau ambrée.
			_c("legs/cuffed/male", 20, {"tissu": "Brun"}),                   # Pantalon retroussé.
			_c("feet/shoes/basic/male", 15, {"tissu": "Cuir"}),              # Chaussures cuir.
			_c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Ciel"}),      # Chemise bleu ciel.
			_u("torso/aprons/overalls/male/slate", 50),                      # Tablier/salopette ardoise.
			_c("head/heads/human/male", 100, {"peau": "Ambrée", "yeux": "Marron"}),      # Tête et yeux marron.
			_c("head/faces/male/neutral", 101, {"peau": "Ambrée", "yeux": "Marron"}),    # Visage jeune.
			_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Châtains"}),   # Sourcils châtains.
			_c("hair/messy1/adult", 120, {"cheveux": "Châtains"}),           # Cheveux châtains.
			_c("hat/headband/tied/adult", 125, {"tissu": "Rouge"}),          # Bandeau rouge noué.
		],
		"taro_C.png": [
			_c("shadow/adult", 0),                                           # Ombre au sol.
			_c("body/bodies/male", 10, {"peau": "Olive"}),                   # Corps masculin peau olive.
			_c("legs/pants2/male", 20, {"tissu": "Brun"}),                   # Pantalon brun.
			_c("feet/shoes/basic/male", 15, {"tissu": "Noir"}),              # Chaussures noires.
			_c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Blanc"}),     # Chemise blanche.
			_u("torso/aprons/overalls/male/leather", 50),                    # Tablier/salopette cuir.
			_c("head/heads/human/male", 100, {"peau": "Olive", "yeux": "Verts"}),        # Tête et yeux verts.
			_c("head/faces/male/neutral", 101, {"peau": "Olive", "yeux": "Verts"}),      # Visage jeune.
			_c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Auburn"}),     # Sourcils auburn.
			_c("hair/spiked/adult", 120, {"cheveux": "Auburn"}),             # Cheveux auburn en bataille.
			_c("hat/cloth/bandana/adult", 125, {"tissu": "Forêt"}),          # Bandana vert forêt.
		],
	}


# Génère et copie toutes les vraies images du jeu dans images/persos_route/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas.
	if FOND_SRC.exists():                                                    # Vérifie la présence de la capture d'auberge.
		(DOSSIER_DEST / "fond_relais.png").write_bytes(FOND_SRC.read_bytes()) # Copie la vraie capture du jeu.
	for nom_fichier, calques in _recettes_humains().items():                 # Fabrique les 9 portraits LPC humains.
		_fabriquer_perso(nom_fichier, calques)                               # Assemble, recolore et enregistre en x4.
	_fabriquer_pipo()                                                        # Fabrique les 3 variantes du corbeau Pipo.


# Renvoie une vignette personnage (image + badge en haut + légende courte en bas).
def _carte_perso(fichier: str, taille: int, gauche: int, haut_img: int, nom: str, legende: str, claude: bool = False) -> str:
	bord = CLAUDE if claude else f.OR                                        # Couleur de bordure selon l'origine bible/Claude.
	mention = f'<div style="font-size:10px;color:{CLAUDE};font-weight:700">proposé par Claude</div>' if claude else ""
	badge = (                                                                # Étiquette du personnage au-dessus du sprite.
		f'<div style="position:absolute;left:{gauche - 10}px;top:36px;width:{taille + 20}px;text-align:center;'
		f'padding:5px 8px;background:rgba(18,15,26,.92);border:2px solid {bord};border-radius:8px;'
		f'font-size:14px;font-weight:700;color:#ece6d8">{nom}{mention}</div>'
	)
	sprite = (                                                               # Vrai sprite PNG du jeu en pixel art net.
		f'<img src="images/persos_route/{fichier}" alt="{nom}" '
		f'style="position:absolute;left:{gauche}px;top:{haut_img}px;width:{taille}px;height:{taille}px;'
		f'image-rendering:pixelated">'
	)
	bas = (                                                                  # Légende courte sous le personnage.
		f'<div style="position:absolute;left:{gauche - 12}px;top:404px;width:{taille + 24}px;text-align:center;'
		f'padding:6px 8px;background:rgba(18,15,26,.90);border:1px solid {f.BORD};border-radius:6px;'
		f'font-size:12px;line-height:1.35;color:#e6dfd1">{legende}</div>'
	)
	return badge + sprite + bas                                              # Assemble les trois éléments de la carte.


# Dessine une maquette 960 x 540 sur la vraie capture du Relais avec les 4 personnages alignés.
def _maquette(lettre: str, l_bertille: str, l_fenouil: str, l_taro: str, l_pipo: str) -> str:
	fond = (                                                                 # Vraie capture du Relais en arrière-plan.
		'<img src="images/persos_route/fond_relais.png" alt="Relais du Vieux Pont" '
		'style="position:absolute;inset:0;width:960px;height:540px;object-fit:cover;image-rendering:pixelated">'
	)
	voile = '<div style="position:absolute;inset:0;background:rgba(12,10,16,.48)"></div>'   # Voile léger pour la lisibilité.
	sol = (                                                                  # Ligne de sol commune pour aligner les pieds.
		'<div style="position:absolute;left:45px;right:45px;top:372px;'
		'border-top:2px dashed rgba(255,255,255,.30)"></div>'
	)
	note_mix = (                                                             # Rappel discret qu'on peut mélanger A, B, C.
		f'<div style="position:absolute;left:40px;right:40px;bottom:14px;text-align:center;'
		f'font-size:12px;color:#d6ceb8;background:rgba(18,15,26,.82);padding:4px 10px;border-radius:6px">'
		f'Propositions A, B, C mélangeables librement (ex. Bertille A + Fenouil B + Taro C + Pipo A) · '
		f'<span style="color:{CLAUDE}">rose = proposé par Claude dans la bible</span></div>'
	)
	c1 = _carte_perso(f"bertille_{lettre}.png", 256, 20, 128, f"Bertille {lettre}", l_bertille, claude=False)
	c2 = _carte_perso(f"fenouil_{lettre}.png", 256, 260, 128, f"Fenouil {lettre}", l_fenouil, claude=False)
	c3 = _carte_perso(f"taro_{lettre}.png", 256, 500, 128, f"Taro {lettre}", l_taro, claude=True)
	c4 = _carte_perso(f"pipo_{lettre}.png", 128, 775, 240, f"Pipo {lettre}", l_pipo, claude=True)
	return f.ecran(fond + voile + sol + c1 + c2 + c3 + c4 + note_mix, "#1f1a16", voile=False)


# Renvoie la page « Les gens de la route et du Relais » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les propositions A, B, C mélangeables.
		"id": "persos_route",                                                # Identifiant unique de la page dans le site.
		"nom": "Gens de la route et du Relais",                              # Titre court dans l'onglet et la liste.
		"titre": "Les gens de la route et du Relais",                        # Grand titre affiché en haut de la page.
		"intro": (
			"Section 4 de bible/ch1_personnages.md : Bertille (aubergiste, caractère/tic proposés par Claude), "
			"Fenouil (colporteur, caractère/tic proposés par Claude), Taro « Poêle-Chaude » (proposé par Claude) "
			"et Pipo le corbeau (proposé par Claude). Tu peux choisir A, B ou C, ou mélanger un personnage de chaque ! "
			"Règles d'Issouf appliquées : cartes et villages jamais vides (plantes et décor partout), "
			"grandes villes en 2 ou 3 cartes (quartiers), rues larges, et tout ce qui est « proposé par Claude » marqué ainsi."
		),                                                                   # Rappel de la bible et des règles d'Issouf.
		"choisir": [                                                         # Les trois propositions A, B, C à départager ou mélanger.
			p(
				"A",
				"Chaleureux et rustiques (couleurs d'auberge)",
				"Bertille en jupe bordeaux et tablier blanc, Fenouil en vert forêt avec bandana bordeaux et grand panier, "
				"Taro (proposé par Claude) en tablier blanc et bandana de cuistot, Pipo (proposé par Claude) en corbeau noir bleuté.",
				_maquette(
					"A",
					"Jupe bordeaux, tablier blanc, chignon châtain (tic : proposé par Claude).",
					"Tunique forêt, panier dorsal, bandana bordeaux (tic : proposé par Claude).",
					"Chemise beige, tablier et bandana blancs de cuisine.",
					"Corbeau noir à reflets bleutés (« Pièce ? Pièce ! »).",
				),
			),
			p(
				"B",
				"Contrastés et voyageurs (couleurs de route)",
				"Bertille en marine et tablier crème aux cheveux gris, Fenouil en tunique safran et écharpe rouge vif, "
				"Taro (proposé par Claude) en chemise ciel et bandeau rouge, Pipo (proposé par Claude) en corbeau charbon et argent.",
				_maquette(
					"B",
					"Jupe marine, tablier crème, carré gris argenté (tic : proposé par Claude).",
					"Tunique safran, écharpe rouge, capuchon cuir (tic : proposé par Claude).",
					"Chemise ciel, tablier ardoise, bandeau rouge noué.",
					"Corbeau charbon à reflets gris-argent sur les ailes.",
				),
			),
			p(
				"C",
				"Sobres et terreux (tons naturels)",
				"Bertille en jupe forêt et tablier brun aux cheveux blancs, Fenouil en ardoise et gilet cuir, "
				"Taro (proposé par Claude) en tablier cuir et bandana forêt, Pipo (proposé par Claude) en corbeau noir profond à bec doré.",
				_maquette(
					"C",
					"Jupe forêt, tablier brun, chignon blanc (tic : proposé par Claude).",
					"Tunique ardoise, gilet cuir, moustache noire (tic : proposé par Claude).",
					"Chemise blanche, tablier cuir, bandana vert forêt.",
					"Corbeau noir profond à bec doré très lisible.",
				),
			),
		],
	}]
