# choix_foret_calme_1812.py : refonte de la page « La Forêt calme » (propositions A, B, C, caméra proche x3).

import math                                                                  # Pour tracer les formes naturelles de clairière, sentier et étang.
import random                                                                # Pour semer l'herbe, les fleurs et les fougères sans zones vides.
from PIL import Image, ImageDraw, ImageFilter                                # Pour découper les sprites LPC, flouter les rayons et dessiner les animaux.
import fabriquer_choix as f                                                  # Outils et chemins communs du site des choix.

DOSSIER = "foret_calme"                                                      # Sous-dossier des images dans outils/choix_site/images/.
DOSSIER_DEST = f.IMAGES / DOSSIER                                            # Dossier cible des images générées pour cette page.
LPC = f.LPC                                                                  # Raccourci vers les planches graphiques LPC du projet.

LARGEUR_BASE = 640                                                           # Largeur de composition (20 cases de 32 px : caméra proche).
HAUTEUR_BASE = 360                                                           # Hauteur de composition (11,25 cases de 32 px, format 16:9).
FACTEUR_ZOOM = 3                                                             # Agrandissement x3 sans flou (donne 1920 x 1080 pixels nets).

NOIR = "#120f1a"                                                             # Fond sombre du cadre de jeu.
VERT = "#9ee88c"                                                             # Couleur de la ligne « Ce qu'on y voit ».
PROPOSE = "#f0a8d0"                                                          # Couleur de la ligne « Proposé » (ajouts non demandés).
TEXTE = "#ebe6d9"                                                            # Couleur du texte lisible sous chaque scène.

MASQUES_TERRAIN = {                                                          # Correspondance masque de coins -> tuile dans un bloc 3 x 6 (terrain.gd).
	8: (0, 2), 12: (1, 2), 4: (2, 2),                                        # Bords hauts du bloc 3 x 3.
	10: (0, 3), 15: (1, 3), 5: (2, 3),                                       # Côtés et centre plein.
	2: (0, 4), 3: (1, 4), 1: (2, 4),                                         # Bords bas du bloc 3 x 3.
	7: (1, 0), 11: (2, 0), 13: (1, 1), 14: (2, 1),                           # Angles intérieurs.
}
VARIANTES_CENTRE = [(1, 3), (1, 3), (1, 3), (0, 5), (1, 5), (2, 5)]          # Variantes naturelles du centre (ligne 5 du bloc).


# Découpe un rectangle précis dans une planche LPC sans la modifier.
def _decouper(planche: Image.Image, x: int, y: int, l: int, h: int) -> Image.Image:
	return planche.crop((x, y, x + l, y + h))                                # Extrait la sous-image aux coordonnées exactes.


# Retire les pixels gris d'ombre intégrés au pied ou en haut des arbres sur certaines planches LPC.
def _nettoyer_ombre_grise(img: Image.Image) -> Image.Image:
	res = img.copy()                                                         # Copie le sprite pour ne pas modifier l'original.
	px = res.load()                                                          # Accède aux pixels du sprite.
	limite_haut = int(res.height * 0.12)                                     # Cible le bord haut pour ôter d'éventuels traits d'ombre voisins.
	limite_y = int(res.height * 0.56)                                        # Cible la zone basse autour des racines et du pied du tronc.
	for y in range(res.height):                                              # Parcourt chaque ligne du sprite.
		if limite_haut <= y < limite_y:                                      # Préserve intacte la couronne de feuillage centrale.
			continue                                                         # Passe à la ligne suivante.
		for x in range(res.width):                                           # Parcourt chaque colonne.
			r, g, b, a = px[x, y]                                            # Lit les composantes RVBA du pixel.
			if a == 0:                                                       # Ignore les pixels déjà transparents.
				continue                                                     # Passe au pixel suivant.
			ecart = max(r, g, b) - min(r, g, b)                              # Mesure la neutralité grise du pixel.
			if y < limite_haut and a < 215 and ecart < 34:                   # Efface les traits gris semi-transparents en haut du sprite.
				px[x, y] = (0, 0, 0, 0)                                      # Rend le pixel transparent.
			elif y >= limite_y and ecart < 32 and (r > 52 or a < 215):       # Efface l'ombre grise ou bleutée au pied du tronc.
				px[x, y] = (0, 0, 0, 0)                                      # Laisse l'herbe et l'ombre verte apparaître dessous.
	return res                                                               # Retourne le sprite nettoyé.


# Applique une teinte douce sur un sprite en gardant sa transparence.
def _teinter(img: Image.Image, r_m: float, g_m: float, b_m: float) -> Image.Image:
	res = img.copy()                                                         # Copie le sprite pour ne pas modifier l'original.
	px = res.load()                                                          # Accède aux pixels de l'image.
	for y in range(res.height):                                              # Parcourt chaque ligne de pixels.
		for x in range(res.width):                                           # Parcourt chaque colonne de pixels.
			r, g, b, a = px[x, y]                                            # Lit les composantes RVBA du pixel.
			if a > 0:                                                        # Ne modifie que les pixels visibles.
				px[x, y] = (min(255, int(r * r_m)), min(255, int(g * g_m)), min(255, int(b * b_m)), a)   # Applique la teinte.
	return res                                                               # Retourne le sprite teinté.


# Rend un feuillage à moitié transparent pour voir le héros à travers.
def _semi_transparent(img: Image.Image, facteur: float = 0.52) -> Image.Image:
	res = img.copy()                                                         # Copie le sprite d'arbre ou de feuillage.
	r, g, b, a = res.split()                                                 # Sépare les quatre canaux de couleur.
	a = a.point(lambda v: int(v * facteur))                                  # Réduit l'opacité pour laisser deviner le héros dessous.
	return Image.merge("RGBA", (r, g, b, a))                                 # Recompose l'image avec la nouvelle transparence.


# Dessine un petit écureuil roux en pixel art (16 x 16).
def _dessiner_ecureuil() -> Image.Image:
	img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))                          # Toile transparente de 16 x 16 pixels.
	px = img.load()                                                          # Accès direct aux pixels.
	roux = (188, 92, 38, 255)                                                # Pelage roux principal.
	clair = (228, 168, 108, 255)                                             # Ventre et joue clairs.
	ombre = (122, 54, 22, 255)                                               # Contours et ombres du pelage.
	noir = (28, 20, 18, 255)                                                 # Œil et bout du museau.
	points = [                                                               # Coordonnées des pixels de l'écureuil.
		(3, 5, ombre), (4, 4, roux), (5, 4, roux), (3, 6, roux), (4, 5, roux),   # Queue touffue dressée à gauche.
		(4, 6, roux), (3, 7, ombre), (4, 7, roux), (5, 7, ombre), (4, 8, roux),  # Courbe de la queue.
		(5, 8, roux), (5, 9, ombre), (6, 9, roux), (6, 10, roux),                # Base de la queue et dos.
		(7, 8, roux), (8, 8, roux), (7, 9, roux), (8, 9, roux), (9, 9, clair),   # Corps et ventre clair.
		(7, 10, roux), (8, 10, roux), (9, 10, clair), (7, 11, ombre),            # Pattes arrière et ventre.
		(8, 11, ombre), (10, 10, roux), (10, 11, ombre),                         # Patte avant.
		(9, 5, ombre), (10, 5, ombre), (9, 6, roux), (10, 6, roux),              # Oreilles dressées.
		(8, 7, roux), (9, 7, roux), (10, 7, roux), (11, 7, roux),                # Tête.
		(10, 7, noir), (11, 8, roux), (12, 8, noir), (9, 8, clair), (10, 8, clair),   # Œil, museau et joue.
	]
	for x, y, coul in points:                                                # Place chaque pixel sur la toile.
		px[x, y] = coul                                                      # Colorie le pixel.
	return img                                                               # Retourne l'écureuil prêt à poser.


# Dessine un renard roux bien visible en pixel art (30 x 22).
def _dessiner_renard() -> Image.Image:
	img = Image.new("RGBA", (30, 22), (0, 0, 0, 0))                          # Toile transparente de 30 x 22 pixels.
	d = ImageDraw.Draw(img)                                                  # Crayon pixel pour tracer le renard.
	roux = (228, 104, 34, 255)                                               # Pelage roux vif bien lisible sur l'herbe.
	sombre = (144, 54, 18, 255)                                              # Ombre du dos et pointe des oreilles.
	blanc = (248, 240, 228, 255)                                             # Bout de la queue et gorge blanche.
	noir = (30, 22, 20, 255)                                                 # Pattes, nez et œil.
	d.rectangle((2, 12, 9, 16), fill=roux)                                   # Queue touffue à gauche.
	d.rectangle((1, 13, 4, 16), fill=blanc)                                  # Bout blanc bien net de la queue.
	d.rectangle((9, 10, 19, 15), fill=roux)                                  # Corps du renard.
	d.line((10, 10, 18, 10), fill=sombre)                                    # Ligne sombre sur le dos.
	d.rectangle((17, 6, 23, 11), fill=roux)                                  # Tête du renard.
	d.rectangle((23, 8, 26, 11), fill=roux)                                  # Museau fin.
	d.point((26, 8), fill=noir)                                              # Truffe noire.
	d.point((21, 7), fill=noir)                                              # Œil vif.
	d.rectangle((17, 3, 19, 6), fill=sombre)                                 # Oreille gauche.
	d.rectangle((21, 3, 23, 6), fill=sombre)                                 # Oreille droite.
	d.rectangle((17, 11, 20, 14), fill=blanc)                                # Poitrail blanc.
	for xp in (10, 12, 17, 19):                                              # Quatre pattes fines.
		d.line((xp, 15, xp, 19), fill=noir)                                  # Patte sombre.
	return img                                                               # Retourne le renard prêt à poser.


# Dessine un grand cerf forestier à l'échelle (46 x 50, nettement plus grand que le lapin).
def _dessiner_cerf() -> Image.Image:
	img = Image.new("RGBA", (46, 50), (0, 0, 0, 0))                          # Toile transparente de 46 x 50 pixels.
	d = ImageDraw.Draw(img)                                                  # Crayon pixel pour tracer le cerf.
	brun = (146, 92, 48, 255)                                                # Pelage brun chaud du cerf.
	dos = (112, 68, 34, 255)                                                 # Dos un peu plus sombre.
	clair = (206, 166, 118, 255)                                             # Poitrail et ventre plus clairs.
	bois = (224, 198, 150, 255)                                              # Grands bois ramifiés clairs.
	ombre = (68, 40, 22, 255)                                                # Sabots et contours sombres.
	noir = (24, 18, 16, 255)                                                 # Œil et museau.
	d.rectangle((8, 22, 27, 31), fill=brun)                                  # Corps massif du cerf.
	d.line((9, 22, 26, 22), fill=dos)                                        # Ligne du dos.
	d.rectangle((11, 29, 24, 31), fill=clair)                                # Ventre clair.
	d.rectangle((6, 23, 8, 26), fill=clair)                                  # Petite queue claire.
	d.rectangle((24, 14, 30, 25), fill=brun)                                 # Long cou dressé.
	d.rectangle((27, 18, 30, 25), fill=clair)                                # Gorge claire.
	d.rectangle((27, 11, 35, 17), fill=brun)                                 # Tête noble.
	d.rectangle((35, 14, 38, 17), fill=brun)                                 # Museau allongé.
	d.rectangle((37, 14, 38, 15), fill=noir)                                 # Nez noir.
	d.point((32, 13), fill=noir)                                             # Œil attentif.
	d.line((27, 11, 24, 3), fill=bois, width=1)                              # Branche arrière des bois.
	d.line((25, 7, 29, 3), fill=bois, width=1)                               # Andouiller arrière.
	d.line((30, 11, 33, 2), fill=bois, width=1)                              # Branche avant des bois.
	d.line((31, 6, 36, 3), fill=bois, width=1)                               # Andouiller avant.
	for x_p in (10, 14, 23, 26):                                             # Quatre longues pattes fines.
		d.rectangle((x_p, 31, x_p + 1, 44), fill=brun)                       # Jambe du cerf.
		d.rectangle((x_p, 45, x_p + 1, 46), fill=ombre)                      # Sabot sombre.
	return img                                                               # Retourne le cerf à la bonne taille.


# Dessine une grenouille verte posée sur un nénuphar (16 x 14).
def _dessiner_grenouille() -> Image.Image:
	img = Image.new("RGBA", (16, 14), (0, 0, 0, 0))                          # Toile transparente de 16 x 14 pixels.
	d = ImageDraw.Draw(img)                                                  # Crayon pixel pour tracer nénuphar et grenouille.
	d.ellipse((1, 5, 14, 12), fill=(52, 132, 62, 255), outline=(32, 86, 40, 255))   # Feuille de nénuphar.
	d.polygon([(8, 9), (14, 7), (14, 10)], fill=(0, 0, 0, 0))                # Encoche du nénuphar.
	d.ellipse((4, 3, 11, 9), fill=(92, 188, 68, 255))                        # Corps vert de la grenouille.
	d.rectangle((5, 7, 10, 9), fill=(176, 226, 118, 255))                    # Ventre vert clair.
	d.point((5, 3), fill=(24, 24, 24, 255))                                  # Œil gauche.
	d.point((10, 3), fill=(24, 24, 24, 255))                                 # Œil droit.
	return img                                                               # Retourne la grenouille sur son nénuphar.


# Dessine un petit poisson sous l'eau claire (14 x 8).
def _dessiner_poisson(coul: tuple) -> Image.Image:
	img = Image.new("RGBA", (14, 8), (0, 0, 0, 0))                           # Toile transparente de 14 x 8 pixels.
	d = ImageDraw.Draw(img)                                                  # Crayon pixel pour le poisson.
	d.ellipse((3, 1, 11, 6), fill=coul)                                      # Corps du poisson.
	d.polygon([(0, 1), (3, 4), (0, 6)], fill=coul)                           # Nageoire caudale.
	d.point((9, 3), fill=(24, 36, 48, 210))                                  # Petit œil.
	return img                                                               # Retourne le poisson prêt à poser dans l'étang.


# Dessine un papillon en pixel art pour les animations CSS (10 x 8).
def _dessiner_papillon(coul_aile: tuple, coul_bord: tuple) -> Image.Image:
	img = Image.new("RGBA", (10, 8), (0, 0, 0, 0))                           # Toile transparente de 10 x 8 pixels.
	d = ImageDraw.Draw(img)                                                  # Crayon pixel pour les ailes.
	d.ellipse((0, 0, 4, 5), fill=coul_aile, outline=coul_bord)               # Aile gauche.
	d.ellipse((5, 0, 9, 5), fill=coul_aile, outline=coul_bord)               # Aile droite.
	d.line((4, 2, 4, 6), fill=(36, 28, 28, 255))                             # Corps central du papillon.
	return img                                                               # Retourne le papillon.


# Dessine un nymphéa / nénuphar fleuri sur l'eau (18 x 12).
def _dessiner_nenuphar_rose() -> Image.Image:
	img = Image.new("RGBA", (18, 12), (0, 0, 0, 0))                          # Toile transparente de 18 x 12 pixels.
	d = ImageDraw.Draw(img)                                                  # Crayon pixel.
	d.ellipse((1, 3, 16, 10), fill=(58, 144, 68, 255), outline=(34, 92, 42, 255))   # Feuille ronde flottante.
	d.ellipse((6, 1, 11, 5), fill=(248, 156, 180, 255))                      # Fleur rose posée dessus.
	d.point((8, 3), fill=(255, 232, 148, 255))                               # Cœur doré.
	return img                                                               # Retourne le nénuphar fleuri.


# Charge tous les sprites vérifiés dans catalogue_decors.gd et les planches LPC.
def _charger_elements() -> dict:
	terrain = Image.open(LPC / "decors" / "Atlas" / "terrain_atlas.png").convert("RGBA")   # Planche principale des tuiles, eau et chênes.
	foret_rm = Image.open(LPC / "nature" / "foret_reemax" / "forest_tiles.png").convert("RGBA")   # Planche forêt Reemax.
	arbres_bc = Image.open(LPC / "nature" / "arbres_bluecarrot" / "trees-green.png").convert("RGBA")   # Grands arbres Bluecarrot.
	arbres_rc = Image.open(LPC / "nature" / "arbres_recolores" / "green trees_1.png").convert("RGBA")   # Arbres recolorés.
	fleurs = Image.open(LPC / "decors" / "fleurs" / "fleurs_couleurs.png").convert("RGBA") # Planche exacte de fleurs du jeu.
	herbes = Image.open(LPC / "nature" / "fleurs_plantes_champignons" / "herbes_hautes_odyssey.png").convert("RGBA")   # Hautes herbes du jeu.
	rocs = Image.open(LPC / "nature" / "rochers" / "rocks.png").convert("RGBA")   # Planche de rochers.
	lapins = Image.open(LPC / "animaux" / "lapin" / "lapin_grille.png").convert("RGBA")   # Planche du lapin LPC (grille 40 px).
	oiseaux = Image.open(LPC / "animaux" / "oiseaux_bluecarrot" / "moineau.png").convert("RGBA")   # Planche du moineau LPC (grille 32 px).

	chene = _decouper(terrain, 929, 902, 95, 117)                            # Grand chêne exact de catalogue_decors.gd.
	jeune = _decouper(terrain, 867, 931, 60, 90)                             # Jeune arbre exact de catalogue_decors.gd.
	sapin = _decouper(terrain, 961, 5, 63, 147)                              # Grand sapin exact de catalogue_decors.gd.
	sapin_bc = _nettoyer_ombre_grise(_decouper(arbres_bc, 64, 340, 68, 165)) # Sapin élancé nettoyé de son ombre grise.
	grand_chene = _nettoyer_ombre_grise(_decouper(arbres_bc, 268, 710, 262, 308))   # Arbre géant à grand tronc visible.
	geant_sombre = _nettoyer_ombre_grise(_decouper(arbres_bc, 530, 720, 263, 296))  # Arbre géant feuillu sans pixel du dessus.
	chene_moyen = _nettoyer_ombre_grise(_decouper(arbres_bc, 301, 508, 165, 197))   # Grand arbre sans pixel parasite en haut.
	haut_tronc_g = _nettoyer_ombre_grise(_decouper(arbres_bc, 424, 340, 112, 164))  # Arbre à long tronc bien visible (gauche).
	haut_tronc_d = _nettoyer_ombre_grise(_decouper(arbres_bc, 544, 340, 104, 164))  # Arbre à long tronc bien visible (droite).
	chene_clair_g = _nettoyer_ombre_grise(_decouper(arbres_rc, 7, 0, 107, 128))     # Arbre clair nettoyé de son ombre grise.
	chene_clair_d = _nettoyer_ombre_grise(_decouper(arbres_rc, 132, 0, 89, 128))    # Arbre clair droit nettoyé de son ombre grise.
	ft_sapin = _nettoyer_ombre_grise(_decouper(foret_rm, 1, 192, 61, 64))    # Sapin Reemax recalé à y=192 (sans trait blanc).
	ft_chene = _nettoyer_ombre_grise(_decouper(foret_rm, 0, 256, 64, 63))    # Chêne rond Reemax nettoyé de son ombre grise.

	lapin = _teinter(_decouper(lapins, 0, 80, 40, 40), 0.82, 0.68, 0.54).resize((30, 30), Image.NEAREST)   # Lapin à l'échelle du cerf.
	lapin_assis = _teinter(_decouper(lapins, 160, 80, 40, 40), 0.82, 0.68, 0.54).resize((30, 30), Image.NEAREST)   # Lapin assis réduit.

	return {                                                                 # Dictionnaire complet des sprites propres prêts à poser.
		"terrain": terrain,                                                  # Atlas conservé pour l'auto-tiling d'herbe, terre et eau.
		"tuiles_herbe": [_decouper(terrain, 22 * 32, 3 * 32, 32, 32)] * 4 + [
			_decouper(terrain, 21 * 32, 5 * 32, 32, 32),                     # Variante d'herbe 1.
			_decouper(terrain, 22 * 32, 5 * 32, 32, 32),                     # Variante d'herbe 2.
			_decouper(terrain, 23 * 32, 5 * 32, 32, 32),                     # Variante d'herbe 3.
		],
		"chene": chene,                                                      # Grand chêne du jeu.
		"chene_sombre": _teinter(chene, 0.64, 0.74, 0.66),                   # Chêne assombri pour les rangées du fond.
		"jeune": jeune,                                                      # Jeune chêne du jeu.
		"sapin": sapin,                                                      # Grand sapin du jeu.
		"sapin_bc": sapin_bc,                                                # Sapin élancé nettoyé.
		"grand_chene": grand_chene,                                          # Arbre géant à large tronc.
		"geant_sombre": geant_sombre,                                        # Arbre géant très feuillu.
		"chene_moyen": chene_moyen,                                          # Grand arbre intermédiaire.
		"chene_moyen_sombre": _teinter(chene_moyen, 0.64, 0.74, 0.66),       # Arbre de fond assombri.
		"haut_tronc_g": haut_tronc_g,                                        # Arbre à grand tronc visible (scène B).
		"haut_tronc_d": haut_tronc_d,                                        # Arbre à grand tronc visible (scène B).
		"chene_clair_g": chene_clair_g,                                      # Arbre clair gauche nettoyé.
		"chene_clair_d": chene_clair_d,                                      # Arbre clair droit nettoyé.
		"ft_sapin": ft_sapin,                                                # Sapin compact sans trait au-dessus.
		"ft_chene": ft_chene,                                                # Chêne rond sans ombre grise.
		"ft_souche": _decouper(foret_rm, 192, 96, 32, 31),                   # Souche Reemax recalée à y=96 (sans trait noir).
		"ft_tronc": _decouper(foret_rm, 289, 96, 61, 32),                    # Tronc couché recalé à y=96 (sans trait noir).
		"ft_baies": _decouper(foret_rm, 160, 97, 32, 30),                    # Buisson de baies recalé à y=97 (sans trait noir).
		"souche": _decouper(terrain, 391, 395, 50, 41),                      # Grosse souche avec racines de catalogue_decors.gd.
		"souche_petite": _decouper(terrain, 740, 582, 25, 19),               # Petite souche de catalogue_decors.gd.
		"buisson": _decouper(terrain, 769, 384, 94, 80),                     # Large buisson dense de catalogue_decors.gd.
		"buisson_var": _decouper(terrain, 865, 400, 94, 80),                 # Variante 1 du gros buisson de catalogue_decors.gd.
		"buisson_rond": _decouper(terrain, 289, 448, 31, 30),                # Petite boule de feuillage (remplace le buisson cactus).
		"rocher": _decouper(terrain, 834, 803, 28, 27),                      # Petit rocher de catalogue_decors.gd.
		"rocher_gros": _decouper(terrain, 866, 753, 61, 43),                 # Gros rocher moussu de catalogue_decors.gd.
		"rocher_colline": _decouper(rocs, 0, 0, 64, 64),                     # Bloc rocheux du premier plan.
		"champ_brun": _decouper(terrain, 866, 898, 28, 28),                  # Champignon brun de catalogue_decors.gd.
		"champ_rouge": _decouper(terrain, 834, 994, 28, 28).resize((14, 14), Image.NEAREST),   # Champignon rouge réduit de moitié.
		"simples": _decouper(terrain, 295, 839, 19, 21),                     # Herbes médicinales de catalogue_decors.gd.
		"quenouilles": _decouper(terrain, 836, 929, 24, 53),                 # Roseaux de berge de catalogue_decors.gd.
		"fleur_r0": _decouper(fleurs, 0, 0, 32, 32),                         # Massif de fleurs rouges (variante 0).
		"fleur_r1": _decouper(fleurs, 32, 0, 32, 32),                        # Massif de fleurs rouges (variante 1).
		"fleur_j0": _decouper(fleurs, 0, 32, 32, 32),                        # Massif de fleurs jaunes (variante 0).
		"fleur_j1": _decouper(fleurs, 32, 32, 32, 32),                       # Massif de fleurs jaunes (variante 1).
		"fleur_b0": _decouper(fleurs, 0, 64, 32, 32),                        # Massif de fleurs bleues (variante 0).
		"fleur_b1": _decouper(fleurs, 32, 64, 32, 32),                       # Massif de fleurs bleues (variante 1).
		"fleur_w0": _decouper(fleurs, 0, 96, 32, 32),                        # Massif de fleurs blanches (variante 0).
		"fleur_v0": _decouper(fleurs, 0, 128, 32, 32),                       # Massif de fleurs violettes (variante 0).
		"fleur_rose0": _decouper(fleurs, 0, 160, 32, 32),                    # Massif de fleurs roses (variante 0).
		"fleur_rose1": _decouper(fleurs, 32, 160, 32, 32),                   # Massif de fleurs roses (variante 1).
		"fleur_rose2": _decouper(fleurs, 64, 160, 32, 32),                   # Massif de fleurs roses (variante 2).
		"herbe_0": _decouper(herbes, 0, 0, 32, 24),                          # Touffe de hautes herbes 1.
		"herbe_1": _decouper(herbes, 32, 0, 32, 24),                         # Touffe de hautes herbes 2.
		"herbe_2": _decouper(herbes, 64, 0, 32, 24),                         # Touffe de hautes herbes 3 (catalogue_decors.gd).
		"nenuphar": _dessiner_nenuphar_rose(),                               # Nénuphar fleuri sur l'eau.
		"heros": f.sprite_dossier(LPC / "personnages" / "hero1" / "standard" / "idle", rangee=2, taille=64),   # Sprite du héros.
		"lapin": lapin,                                                      # Lapin LPC proportionné.
		"lapin_assis": lapin_assis,                                          # Lapin assis proportionné.
		"moineau": _decouper(oiseaux, 0, 192, 32, 32),                       # Moineau LPC posé.
		"moineau_vol": _decouper(oiseaux, 32, 96, 32, 32),                   # Moineau LPC en vol.
		"ecureuil": _dessiner_ecureuil(),                                    # Écureuil roux pixel art.
		"renard": _dessiner_renard(),                                        # Renard roux bien visible.
		"cerf": _dessiner_cerf(),                                            # Grand cerf à l'échelle.
		"grenouille": _dessiner_grenouille(),                                # Grenouille sur nénuphar pixel art.
		"poisson_o": _dessiner_poisson((236, 138, 62, 200)),                 # Poisson doré sous l'eau.
		"poisson_b": _dessiner_poisson((136, 206, 232, 195)),                # Poisson argenté sous l'eau.
	}


# Pose l'herbe de base sur toute la toile 640 x 360 (20 x 11,25 cases de 32 px).
def _toile_herbe(el: dict, graine: int) -> Image.Image:
	rng = random.Random(graine)                                              # Graine fixe pour une composition reproductible.
	sol = Image.new("RGBA", (LARGEUR_BASE, HAUTEUR_BASE), (0, 0, 0, 255))    # Toile de 640 x 360 pixels.
	for tx in range(20):                                                     # Parcourt les 20 colonnes de 32 px.
		for ty in range(12):                                                 # Parcourt les 12 lignes de 32 px.
			sol.paste(rng.choice(el["tuiles_herbe"]), (tx * 32, ty * 32))    # Pose une tuile d'herbe naturelle.
	return sol                                                               # Retourne le sol tapissé d'herbe.


# Répare les coins diagonaux impossibles dans terrain_atlas.png (comme Terrain.nettoyer).
def _nettoyer_coins(coins: set) -> None:
	change = True                                                            # Boucle jusqu'à ce que toutes les diagonales soient réparées.
	while change:                                                            # Répète tant qu'on ajoute un coin.
		change = False                                                       # Réinitialise le drapeau.
		cases = set()                                                        # Cases touchées par au moins un coin.
		for px, py in coins:                                                 # Parcourt les coins marqués.
			for dx, dy in ((0, 0), (-1, 0), (0, -1), (-1, -1)):              # Les 4 cases autour du coin.
				cases.add((px + dx, py + dy))                                # Ajoute la case candidate.
		for cx, cy in cases:                                                 # Vérifie chaque case candidate.
			m = (                                                            # Calcule le masque binaire des 4 coins.
				(1 if (cx, cy) in coins else 0)
				| (2 if (cx + 1, cy) in coins else 0)
				| (4 if (cx, cy + 1) in coins else 0)
				| (8 if (cx + 1, cy + 1) in coins else 0)
			)
			if m in (9, 6):                                                  # Diagonale pure (HG|BD ou HD|BG) : remplit la case entière.
				for dx, dy in ((0, 0), (1, 0), (0, 1), (1, 1)):              # Les 4 coins de la case.
					coins.add((cx + dx, cy + dy))                            # Ajoute le coin manquant.
				change = True                                                # Un coin a été ajouté : on revérifie.


# Peint un bloc auto-tilé de terrain_atlas.png (HERBE_HAUTE ou EAU) selon ses coins.
def _peindre_bloc_terrain(sol: Image.Image, el: dict, coins: set, bloc: tuple, variantes: list = None) -> None:
	_nettoyer_coins(coins)                                                   # Évite toute tuile diagonale invalide.
	terrain = el["terrain"]                                                  # Référence à terrain_atlas.png.
	bx, by = bloc                                                            # Coin haut-gauche du bloc 3 x 6 dans l'atlas.
	liste_centre = variantes if variantes else VARIANTES_CENTRE              # Choisit la liste de tuiles centrales à utiliser.
	for tx in range(20):                                                     # Parcourt les 20 colonnes visibles.
		for ty in range(12):                                                 # Parcourt les 12 lignes visibles.
			m = (                                                            # Masque binaire des 4 coins de la case.
				(1 if (tx, ty) in coins else 0)
				| (2 if (tx + 1, ty) in coins else 0)
				| (4 if (tx, ty + 1) in coins else 0)
				| (8 if (tx + 1, ty + 1) in coins else 0)
			)
			if not m:                                                        # Aucun coin marqué : on garde le fond dessous.
				continue                                                     # Passe à la case suivante.
			if m == 15:                                                      # Centre plein : choisit une variante déterministe.
				col, row = liste_centre[(tx * 7 + ty * 13) % len(liste_centre)]
			else:                                                            # Bord ou coin : prend la tuile exacte de terrain.gd.
				col, row = MASQUES_TERRAIN.get(m, (1, 3))                    # Tuile de transition correspondante.
			tuile = _decouper(terrain, (bx + col) * 32, (by + row) * 32, 32, 32)   # Découpe la tuile exacte du jeu.
			sol.paste(tuile, (tx * 32, ty * 32), tuile)                      # Colle la tuile avec sa transparence.


# Peint des zones de terre unie sans pavés, avec grain léger au pixel et brins d'herbe sur les bords.
def _peindre_terre_unie(sol: Image.Image, est_terre_fn, graine: int) -> None:
	rng = random.Random(graine)                                              # Graine fixe pour un grain de terre reproductible.
	px = sol.load()                                                          # Accès direct aux pixels de la toile.
	masque = [[False] * HAUTEUR_BASE for _ in range(LARGEUR_BASE)]           # Grille mémorisant les pixels de terre.
	for y in range(HAUTEUR_BASE):                                            # Parcourt chaque ligne de la toile.
		for x in range(LARGEUR_BASE):                                        # Parcourt chaque colonne de la toile.
			if est_terre_fn(x, y):                                           # Vérifie si le pixel appartient à la terre.
				masque[x][y] = True                                          # Marque le pixel comme terre.
	for y in range(HAUTEUR_BASE):                                            # Deuxième passe pour peindre la terre et ses bords.
		for x in range(LARGEUR_BASE):                                        # Parcourt chaque colonne.
			if not masque[x][y]:                                             # Ignore les pixels hors de la terre.
				continue                                                     # Passe au pixel suivant.
			bord = (                                                         # Détecte si le pixel touche l'herbe autour.
				x == 0 or x == LARGEUR_BASE - 1 or y == 0 or y == HAUTEUR_BASE - 1
				or not masque[x - 1][y] or not masque[x + 1][y]
				or not masque[x][y - 1] or not masque[x][y + 1]
			)
			if bord and rng.random() < 0.28:                                 # Fait déborder quelques brins d'herbe sur le bord.
				px[x, y] = (68, 124, 52, 255) if rng.random() < 0.6 else (54, 104, 44, 255)   # Brin d'herbe vert.
				continue                                                     # Passe au pixel suivant.
			delta = rng.randint(-7, 7)                                       # Grain léger au pixel sans pavés.
			base_r, base_g, base_b = (114, 82, 54) if bord else (128, 94, 62)   # Bord légèrement plus sombre, centre terre unie.
			px[x, y] = (                                                     # Pose le pixel de terre avec son grain léger.
				max(0, min(255, base_r + delta)),
				max(0, min(255, base_g + delta)),
				max(0, min(255, base_b + delta // 2)),
				255,
			)


# Ajoute des plaques d'herbe haute (21, 0) sur les côtés pour éviter l'herbe unie.
def _ajouter_herbe_foncee(sol: Image.Image, el: dict, zone_fn) -> None:
	coins = set()                                                            # Ensemble des coins couverts par l'herbe foncée.
	for cx in range(21):                                                     # Parcourt la grille des coins en X.
		for cy in range(13):                                                 # Parcourt la grille des coins en Y.
			if zone_fn(cx, cy):                                              # Si le coin est dans la zone boisée.
				coins.add((cx, cy))                                          # Marque le coin.
	_peindre_bloc_terrain(sol, el, coins, (21, 0))                           # Peint le bloc HERBE_HAUTE de terrain.gd.


# Sème un tapis très dense en petits paquets serrés (pas d'herbe unie sur plus de 2 cases).
def _semer_tapis(sol: Image.Image, el: dict, cles: list, nb_paquets: int, graine: int, zone_eviter=None) -> None:
	rng = random.Random(graine)                                              # Graine fixe pour un tapis reproductible.
	poses = []                                                               # Liste des touffes triées en Y.
	for _ in range(nb_paquets):                                              # Crée des paquets serrés de 2 à 3 plantes.
		cx = rng.randint(14, LARGEUR_BASE - 14)                              # Centre du paquet en X.
		cy = rng.randint(26, HAUTEUR_BASE - 4)                               # Centre du paquet en Y.
		for _ in range(rng.randint(2, 3)):                                   # Groupe plusieurs touffes côte à côte.
			x = max(8, min(LARGEUR_BASE - 8, cx + rng.randint(-16, 16)))     # Léger décalage horizontal.
			y = max(20, min(HAUTEUR_BASE - 2, cy + rng.randint(-10, 10)))    # Léger décalage vertical.
			if zone_eviter and zone_eviter(x, y):                            # Évite le cœur de l'étang ou du sentier.
				continue                                                     # Passe à la plante suivante.
			poses.append((y, x, el[rng.choice(cles)]))                       # Enregistre la plante pour le tri vertical.
	for y, x, img in sorted(poses, key=lambda o: o[0]):                      # Pose du haut vers le bas.
		sol.paste(img, (x - img.width // 2, y - img.height), img)            # Colle la plante centrée sur sa base.


# Pose tous les objets triés en Y avec une ombre vert foncé douce sous les arbres.
def _poser_y_sort(sol: Image.Image, el: dict, poses: list) -> None:
	ombres = Image.new("RGBA", (LARGEUR_BASE, HAUTEUR_BASE), (0, 0, 0, 0))   # Calque séparé pour les ombres vert foncé douces.
	do = ImageDraw.Draw(ombres)                                              # Crayon pour tracer les ellipses d'ombre au sol.
	objets = []                                                              # Liste des sprites à trier du haut vers le bas.
	for item in poses:                                                       # Parcourt chaque élément demandé.
		cle, x, y = item[0], item[1], item[2]                                # Extrait la clé, X et Y.
		alpha = item[3] if len(item) > 3 else 1.0                            # Opacité optionnelle (feuillage devant le héros).
		img = el[cle] if isinstance(cle, str) else cle                       # Récupère le sprite dans le dictionnaire.
		if isinstance(cle, str) and ("chene" in cle or "sapin" in cle or "geant" in cle or "tronc_" in cle or cle == "jeune"):
			rx = max(14, min(42, img.width // 3))                            # Rayon horizontal adapté à l'arbre.
			ry = max(6, rx // 3)                                             # Rayon vertical doux au pied du tronc.
			do.ellipse((x - rx, y - ry, x + rx, y + ry), fill=(18, 46, 22, 68))   # Ombre vert foncé douce (sans tache grise).
		if alpha < 1.0:                                                      # Si le feuillage doit laisser deviner le héros.
			img = _semi_transparent(img, alpha)                              # Applique la transparence demandée.
		objets.append((y, x, img))                                           # Ajoute l'objet à trier.
	ombres = ombres.filter(ImageFilter.GaussianBlur(radius=3))               # Adoucit les bords des ombres vert foncé.
	sol.alpha_composite(ombres)                                              # Pose les ombres douces sous tous les sprites.
	for y, x, img in sorted(objets, key=lambda o: o[0]):                     # Trie du haut vers le bas.
		sol.paste(img, (x - img.width // 2, y - img.height), img)            # Colle l'objet en gérant la transparence.


# Applique la lumière d'aube (teinte verte et dorée) et assombrit doucement les coins.
def _lumiere_aube_et_coins(sol: Image.Image, force_verte: int = 24, force_or: int = 24, force_coins: int = 88) -> None:
	teinte = Image.new("RGBA", (LARGEUR_BASE, HAUTEUR_BASE), (210, 232, 154, force_verte))   # Voile vert-doré d'aube.
	sol.alpha_composite(teinte)                                              # Applique la teinte d'aube générale.
	halo = Image.new("RGBA", (LARGEUR_BASE, HAUTEUR_BASE), (0, 0, 0, 0))     # Calque du halo doré central.
	dh = ImageDraw.Draw(halo)                                                # Crayon pour la lueur matinale.
	dh.ellipse((110, -40, 530, 260), fill=(255, 228, 146, force_or))         # Douce lueur dorée du soleil levant.
	halo = halo.filter(ImageFilter.GaussianBlur(radius=36))                  # Fond complètement les bords du halo.
	sol.alpha_composite(halo)                                                # Fusionne le halo doré.
	vignette = Image.new("RGBA", (LARGEUR_BASE, HAUTEUR_BASE), (10, 24, 16, force_coins))   # Masque sombre pour les coins.
	masque = Image.new("L", (LARGEUR_BASE, HAUTEUR_BASE), 255)               # Masque de transparence du centre.
	dm = ImageDraw.Draw(masque)                                              # Crayon pour ouvrir le centre lumineux.
	dm.ellipse((64, 24, LARGEUR_BASE - 64, HAUTEUR_BASE - 24), fill=0)       # Laisse le cœur de la scène clair.
	masque = masque.filter(ImageFilter.GaussianBlur(radius=54))              # Dégradé très doux vers les coins sombres.
	vignette.putalpha(Image.eval(masque, lambda v: int(v * force_coins / 255)))   # Applique l'opacité dégradée.
	sol.alpha_composite(vignette)                                            # Assombrit les quatre coins naturellement.


# Enregistre la scène finale agrandie x3 sans flou (1920 x 1080 pixels nets).
def _sauver_scene(sol: Image.Image, nom_fichier: str) -> None:
	taille = (LARGEUR_BASE * FACTEUR_ZOOM, HAUTEUR_BASE * FACTEUR_ZOOM)      # Dimensions exactes x3 (1920 x 1080).
	sol.resize(taille, Image.NEAREST).save(DOSSIER_DEST / nom_fichier)       # Sauvegarde en pixels nets sans aucun flou.


# Construit la scène A : « La clairière fleurie » (modèle 1).
def _construire_scene_a(el: dict) -> None:
	sol = _toile_herbe(el, 101)                                              # Fond d'herbe naturelle.
	_ajouter_herbe_foncee(                                                   # Anneau d'herbe foncée sous les arbres autour de la clairière.
		sol, el,                                                             # Toile et dictionnaire des sprites.
		lambda cx, cy: ((cx - 10.0) / 4.2) ** 2 + ((cy - 6.4) / 2.6) ** 2 > 1.0,   # Limite la clairière ouverte à 8 x 5 cases au plus.
	)
	taches = [                                                               # 5 petites taches de terre nue aux bords irréguliers (sans pavés).
		(242, 168, 22, 14, 0.3),                                             # Tache haut gauche.
		(372, 166, 24, 15, 1.7),                                             # Tache haut droite.
		(308, 212, 18, 12, 2.9),                                             # Petite tache centrale sous le héros.
		(386, 246, 22, 14, 4.1),                                             # Tache bas droite.
		(222, 248, 20, 13, 5.2),                                             # Tache bas gauche.
	]

	def _tache_a(x: int, y: int) -> bool:                                    # Calcule une forme organique irrégulière (pas un rectangle).
		for tx, ty, rx, ry, ph in taches:                                    # Teste chaque tache de terre.
			dx, dy = (x - tx) / rx, (y - ty) / ry                            # Coordonnées normalisées par rapport au centre.
			ang = math.atan2(dy, dx)                                         # Angle polaire pour onduler le contour.
			onde = 0.24 * math.sin(ang * 3 + ph) + 0.14 * math.cos(ang * 5 - ph)   # Bord irrégulier naturel.
			if dx * dx + dy * dy <= (1.0 + onde) ** 2:                       # Vérifie l'appartenance à la tache.
				return True                                                  # Ce pixel reçoit de la terre unie.
		return False                                                         # Hors des taches, on garde l'herbe.

	_peindre_terre_unie(sol, _tache_a, 107)                                  # Peint les taches de terre unie sans pavés.
	_semer_tapis(                                                            # Sous-bois serré de fougères, herbes hautes et fleurs tout autour.
		sol, el,                                                             # Toile et sprites.
		["fleur_j0", "fleur_j1", "fleur_b0", "fleur_b1", "fleur_r0", "fleur_w0", "fleur_v0", "herbe_0", "herbe_1", "herbe_2", "simples"],   # Variété végétale dense.
		230, 202,                                                            # 230 paquets serrés pour supprimer l'herbe nue.
		lambda x, y: ((x - 310) / 86) ** 2 + ((y - 208) / 44) ** 2 < 1.0 and (x + y) % 3 != 0,   # Laisse la clairière respirer au centre.
	)
	poses = [                                                                # Arbres serrés qui se chevauchent sur les 4 bords + premier plan coupé.
		("chene_moyen_sombre", 18, 86), ("chene_sombre", 92, 74), ("chene_moyen_sombre", 182, 72),   # Rangée du fond gauche.
		("chene_sombre", 276, 68), ("chene_moyen_sombre", 374, 70), ("chene_sombre", 472, 74),       # Rangée du fond centre.
		("chene_moyen_sombre", 564, 78), ("chene_sombre", 626, 90),          # Rangée du fond droite.
		("chene_moyen", 56, 126), ("chene", 148, 110), ("chene_clair_g", 252, 112),                  # Deuxième rangée gauche-centre.
		("chene", 362, 108), ("chene_moyen", 472, 118), ("chene", 574, 122), # Deuxième rangée centre-droite.
		("jeune", 108, 146), ("buisson", 212, 134), ("buisson_var", 426, 134), ("buisson_rond", 316, 122),   # Fourrés au bord haut de la clairière.
		("chene_sombre", 12, 154), ("chene_clair_d", 42, 198), ("sapin", 16, 238), ("chene", 54, 268), ("chene_moyen", 24, 316),   # Mur d'arbres serrés à gauche.
		("buisson", 150, 212), ("jeune", 154, 268), ("buisson", 36, 294),    # Sous-bois refermant le côté gauche de la clairière.
		("chene_sombre", 626, 156), ("chene_clair_g", 598, 198), ("sapin", 622, 240), ("chene", 590, 266), ("chene_moyen", 614, 318),   # Mur d'arbres serrés à droite.
		("buisson_var", 480, 216), ("jeune", 474, 268), ("buisson_var", 604, 294),   # Sous-bois refermant le côté droit de la clairière.
		("ft_tronc", 184, 158), ("souche", 460, 154), ("souche_petite", 214, 264),   # Souches et tronc couché en lisière.
		("champ_rouge", 168, 168), ("champ_brun", 464, 174),                 # Petit champignon rouge réduit et champignon brun.
		("simples", 316, 208), ("simples", 336, 214),                        # Simples cueillis par le héros à l'aube.
		("heros", 296, 212),                                                 # Le héros cueille des herbes à l'aube.
		("chene", 282, 248, 0.50),                                           # Feuillage devant le héros à moitié transparent.
		("lapin", 228, 224), ("renard", 174, 216),                           # Lapin LPC et renard roux bien visible.
		("ecureuil", 186, 146), ("moineau", 412, 196),                       # Écureuil sur le tronc et moineau LPC.
		("buisson_rond", 236, 318), ("buisson_rond", 398, 322), ("ft_baies", 316, 328),   # Fourrés au bord bas de la clairière.
		("buisson", 262, 366), ("buisson_var", 374, 368),                    # Buissons fermant le bas de la clairière.
		("sapin_bc", 36, 358), ("sapin", 104, 362), ("ft_sapin", 168, 362),  # Sapins au premier plan en bas à gauche.
		("rocher_colline", 582, 356), ("rocher_gros", 516, 358), ("sapin_bc", 554, 332), ("rocher", 464, 350),   # Rochers et sapin en bas à droite.
		("chene", 14, 412), ("sapin_bc", 76, 408), ("chene_clair_g", 198, 418),   # Arbres de premier plan coupés par le bord bas gauche.
		("chene_moyen", 326, 428), ("chene_clair_d", 448, 416), ("sapin", 598, 406),   # Arbres de premier plan coupés par le bord bas droit.
	]
	_poser_y_sort(sol, el, poses)                                            # Assemble tous les éléments triés par profondeur Y.
	_lumiere_aube_et_coins(sol, force_verte=22, force_or=26, force_coins=78) # Teinte verte et dorée d'aube et coins sombres.
	_sauver_scene(sol, "scene_a.png")                                        # Enregistre la scène A en 1920 x 1080 nets.


# Renvoie le centre horizontal du sentier en S de la scène B pour une hauteur Y donnée.
def _centre_sentier_b(y: int) -> float:
	return 316.0 + 44.0 * math.sin((y - 95.0) * 0.022)                       # Courbe en S douce entre les grands troncs.


# Construit la scène B : « Le sentier sous les grands arbres » (modèle 2).
def _construire_scene_b(el: dict) -> None:
	sol = _toile_herbe(el, 303)                                              # Fond d'herbe forestière.
	_ajouter_herbe_foncee(                                                   # Sous-bois sombre des deux côtés du sentier étroit.
		sol, el,                                                             # Toile et sprites.
		lambda cx, cy: abs(cx * 32.0 - _centre_sentier_b(int(cy * 32))) > 26,   # Laisse seulement la bande du sentier plus claire.
	)

	def _sur_sentier_terre(x: int, y: int) -> bool:                          # Masque du sentier en S de terre unie d'une case de large.
		if y < 88:                                                           # Arrête le sentier derrière les troncs du fond.
			return False                                                     # Le sentier disparaît derrière les arbres du fond.
		cx = _centre_sentier_b(y)                                            # Centre du S à cette hauteur.
		demi = 8.5 + 1.6 * math.sin(y * 0.19) + 1.1 * math.cos(y * 0.37)     # Largeur ~17 px (environ 51 px à x3 = largeur du héros).
		return abs(x - cx) <= demi                                           # Vrai uniquement sur l'étroit ruban de terre.

	_peindre_terre_unie(sol, _sur_sentier_terre, 307)                        # Peint le sentier étroit en terre unie sans pavés.

	def _sur_sentier(x: int, y: int) -> bool:                                # Évite de planter des herbes au milieu du sentier étroit.
		return y >= 88 and abs(x - _centre_sentier_b(y)) < 16                # Dégage la bande de marche d'une case de large.

	_semer_tapis(                                                            # Sous-bois très dense tout autour du sentier étroit.
		sol, el,                                                             # Toile et sprites.
		["herbe_0", "herbe_1", "herbe_2", "champ_brun", "ft_baies", "simples", "fleur_w0"],   # Fougères, herbes hautes et fleurs blanches.
		240, 404,                                                            # 240 paquets serrés pour combler toute l'herbe nue.
		_sur_sentier,                                                        # Préserve uniquement le tracé du sentier en S.
	)
	poses = [                                                                # Grands troncs serrés sur les 4 bords + premier plan coupé.
		("chene_sombre", 16, 98), ("chene_moyen_sombre", 136, 92), ("chene_sombre", 204, 86),   # Fond boisé gauche.
		("chene_sombre", 316, 102), ("chene_moyen_sombre", 428, 88), ("chene_moyen_sombre", 496, 94), ("chene_sombre", 624, 98),   # Fond boisé masquant le bout du sentier.
		("chene_sombre", 72, 96), ("chene_sombre", 564, 98),                 # Coins supérieurs fermés par le fond boisé.
		("sapin", 18, 128), ("chene_moyen", 24, 172), ("chene", 14, 294),    # Mur d'arbres serrés sur le bord gauche.
		("sapin", 622, 130), ("chene_moyen", 612, 174), ("chene", 624, 296), # Mur d'arbres serrés sur le bord droit.
		("haut_tronc_g", 168, 178), ("haut_tronc_d", 464, 182),              # Grands troncs élancés encadrant le haut du S.
		("grand_chene", 84, 246), ("grand_chene", 548, 252),                 # Énormes troncs encadrant le sentier en S.
		("jeune", 136, 298), ("jeune", 502, 298),                            # Jeunes arbres épaississant le sous-bois latéral.
		("rocher_gros", 196, 232), ("rocher", 412, 266), ("ft_souche", 236, 278), ("souche", 436, 212),   # Rochers et souches en lisière.
		("champ_rouge", 218, 242), ("champ_rouge", 426, 282),                # Deux petits champignons rouges réduits de moitié.
		("cerf", 414, 198),                                                  # Grand cerf bien à l'échelle entre les troncs.
		("ecureuil", 118, 238),                                              # Écureuil sur la racine du grand tronc gauche.
		("lapin_assis", 392, 298), ("moineau", 246, 218),                    # Lapin LPC proportionné et moineau LPC.
		("simples", 322, 224),                                               # Simples au bord du sentier.
		("heros", 302, 228),                                                 # Héros sur le sentier étroit.
		("chene", 294, 272, 0.48),                                           # Feuillage semi-transparent devant le héros.
		("buisson", 156, 356), ("buisson_var", 484, 358),                    # Fourrés denses en bas.
		("buisson_rond", 244, 344), ("buisson_rond", 396, 348),              # Petits buissons fermant le bas.
		("haut_tronc_g", 44, 366), ("haut_tronc_d", 596, 368),               # Grands troncs au premier plan bas gauche et droite.
		("chene_moyen", 20, 424), ("chene", 104, 418), ("sapin_bc", 192, 416),   # Arbres de premier plan coupés par le bord bas gauche.
		("chene_clair_d", 448, 418), ("sapin_bc", 536, 414), ("chene_moyen", 620, 424),   # Arbres de premier plan coupés par le bord bas droit.
	]
	_poser_y_sort(sol, el, poses)                                            # Assemble les éléments en respectant la profondeur.
	_lumiere_aube_et_coins(sol, force_verte=34, force_or=20, force_coins=96) # Ambiance verte et dorée de sous-bois.
	_sauver_scene(sol, "scene_b.png")                                        # Enregistre la scène B en 1920 x 1080 nets.


# Construit la scène C : « L'étang caché » (modèle 3).
def _construire_scene_c(el: dict) -> None:
	sol = _toile_herbe(el, 505)                                              # Fond d'herbe autour de l'étang.
	_ajouter_herbe_foncee(                                                   # Anneau d'herbe foncée sous les grands arbres autour.
		sol, el,                                                             # Toile et sprites.
		lambda cx, cy: ((cx - 10.0) / 5.5) ** 2 + ((cy - 6.3) / 3.1) ** 2 > 1.0,   # Resserré autour de l'étang.
	)
	coins_eau = set()                                                        # Coins de la vraie eau du jeu (bloc EAU = (6, 9) dans terrain.gd).
	for cx in range(21):                                                     # Parcourt la grille des coins en X.
		for cy in range(13):                                                 # Parcourt la grille des coins en Y.
			d = ((cx - 10.0) / 4.3) ** 2 + ((cy - 6.4) / 2.2) ** 2           # Ovale naturel au centre de l'écran.
			onde = 0.10 * math.sin(cx * 1.1) + 0.08 * math.cos(cy * 1.3)     # Rivage légèrement irrégulier.
			if d + onde <= 1.0:                                              # Intérieur de l'étang.
				coins_eau.add((cx, cy))                                      # Marque le coin comme immergé.
	_peindre_bloc_terrain(sol, el, coins_eau, (6, 9), variantes=[(1, 3)])    # Peint l'étang en eau pure sans les gros rochers aléatoires de l'atlas.

	def _dans_eau(x: int, y: int) -> bool:                                   # Empêche de semer des fleurs terrestres dans l'eau.
		return ((x - 320) / 148) ** 2 + ((y - 205) / 78) ** 2 < 1.0          # Marge autour de la berge.

	_semer_tapis(                                                            # Sous-bois très serré de fleurs roses, herbes et fougères autour.
		sol, el,                                                             # Toile et sprites.
		["fleur_rose0", "fleur_rose1", "fleur_rose2", "herbe_0", "herbe_1", "herbe_2", "fleur_j0", "simples"],   # Tapis fleuri et herbes hautes.
		240, 606,                                                            # 240 paquets serrés tout autour de l'étang.
		_dans_eau,                                                           # Garde le miroir d'eau dégagé.
	)
	poses = [                                                                # Grands arbres serrés sur les 4 bords + premier plan coupé.
		("chene_moyen_sombre", 48, 92), ("chene_sombre", 148, 80), ("chene_moyen_sombre", 256, 74),   # Rangée du fond gauche.
		("chene_sombre", 376, 74), ("chene_moyen_sombre", 486, 80), ("chene_sombre", 590, 92),       # Rangée du fond droite.
		("chene_sombre", 18, 118), ("chene_clair_g", 96, 128), ("chene_moyen", 204, 114),            # Deuxième rangée gauche.
		("chene_moyen", 434, 114), ("chene_clair_d", 544, 128), ("chene_sombre", 622, 118),          # Deuxième rangée droite.
		("jeune", 142, 128), ("jeune", 498, 128),                            # Jeunes arbres en haut des berges.
		("chene", 36, 198), ("sapin", 16, 244), ("buisson", 52, 248), ("chene_moyen", 26, 314),      # Mur d'arbres à gauche.
		("chene", 604, 198), ("sapin", 624, 246), ("buisson_var", 592, 248), ("chene_moyen", 614, 316),   # Mur d'arbres à droite.
		("buisson_rond", 142, 162), ("buisson_rond", 494, 162),              # Fourrés sur les rives hautes.
		("quenouilles", 196, 178), ("quenouilles", 446, 176), ("quenouilles", 464, 232),   # Roseaux sur les berges.
		("rocher_gros", 162, 184), ("rocher", 462, 194),                     # Rochers sur la berge.
		("rocher", 346, 214),                                                # Un seul rocher dans l'eau (les 2 autres retirés).
		("nenuphar", 272, 202), ("nenuphar", 374, 224),                      # Nénuphars fleuris sur l'eau.
		("grenouille", 248, 222),                                            # Grenouille pixel art sur son nénuphar.
		("poisson_o", 316, 212), ("poisson_b", 350, 196),                    # Poissons visibles sous l'eau claire.
		("moineau_vol", 214, 136),                                           # Moineau LPC en vol au-dessus de l'eau.
		("lapin", 486, 256),                                                 # Lapin LPC dans les fleurs roses.
		("simples", 174, 266), ("heros", 156, 268),                          # Héros cueillant des simples au bord de l'étang.
		("buisson_rond", 144, 286, 0.52), ("chene", 136, 304, 0.45),         # Feuillage semi-transparent devant le héros.
		("buisson", 216, 362), ("buisson_var", 428, 362),                    # Berges basses bien garnies.
		("chene", 108, 416), ("sapin_bc", 214, 418), ("chene_clair_g", 322, 424),   # Arbres de premier plan coupés par le bord bas gauche-centre.
		("sapin_bc", 432, 418), ("chene", 534, 416),                         # Arbres de premier plan coupés par le bord bas droite.
	]
	_poser_y_sort(sol, el, poses)                                            # Assemble la scène triée en Y.

	rayons = Image.new("RGBA", (LARGEUR_BASE, HAUTEUR_BASE), (0, 0, 0, 0))   # Calque des rayons de lumière d'aube.
	dr = ImageDraw.Draw(rayons)                                              # Crayon pour les faisceaux obliques.
	dr.polygon([(220, -10), (282, -10), (344, 238), (268, 238)], fill=(255, 244, 186, 48))   # Faisceau gauche.
	dr.polygon([(334, -10), (398, -10), (432, 232), (368, 232)], fill=(255, 244, 186, 40))   # Faisceau droit.
	rayons = rayons.filter(ImageFilter.GaussianBlur(radius=14))              # Bords fondus doux (plus de bandes nettes).
	sol.alpha_composite(rayons)                                              # Fusionne les rayons sur l'étang.
	_lumiere_aube_et_coins(sol, force_verte=20, force_or=22, force_coins=86) # Lumière d'aube verte/dorée et coins assombris.

	# Feuillages entiers sombres au premier plan dans les 4 coins (seul le bord de l'écran les coupe).
	branche_hg = _teinter(el["buisson"], 0.30, 0.38, 0.36)                   # Feuillage entier sombre coin haut gauche.
	branche_hd = _teinter(el["buisson_var"].transpose(Image.FLIP_LEFT_RIGHT), 0.30, 0.38, 0.36)   # Feuillage entier sombre coin haut droit.
	sol.paste(branche_hg, (-22, -20), branche_hg)                            # Seuls les bords haut et gauche de l'écran le coupent.
	sol.paste(branche_hd, (LARGEUR_BASE - 72, -20), branche_hd)              # Seuls les bords haut et droit de l'écran le coupent.
	sol.paste(branche_hg, (-22, HAUTEUR_BASE - 52), branche_hg)              # Feuillage entier sombre en bas à gauche.
	sol.paste(branche_hd, (LARGEUR_BASE - 72, HAUTEUR_BASE - 52), branche_hd)   # Feuillage entier sombre en bas à droite.
	_sauver_scene(sol, "scene_c.png")                                        # Enregistre la scène C en 1920 x 1080 nets.


# Prépare les 3 scènes et les petits sprites animés (papillons) dans images/foret_calme/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	el = _charger_elements()                                                 # Charge les planches LPC et les animaux dessinés.
	_construire_scene_a(el)                                                  # Génère la scène A (clairière fleurie).
	_construire_scene_b(el)                                                  # Génère la scène B (sentier sous grands arbres).
	_construire_scene_c(el)                                                  # Génère la scène C (étang caché).
	_dessiner_papillon((252, 198, 86, 255), (146, 92, 24, 255)).resize((24, 18), Image.NEAREST).save(DOSSIER_DEST / "papillon_or.png")   # Papillon doré x3.
	_dessiner_papillon((142, 212, 252, 255), (48, 96, 152, 255)).resize((24, 18), Image.NEAREST).save(DOSSIER_DEST / "papillon_bleu.png")   # Papillon bleu x3.


# Renvoie les animations CSS simples partagées par les scènes (papillons, lucioles, feuilles, reflets).
def _css_animations() -> str:
	return (                                                                 # Feuille de style légère pour animer les scènes.
		"<style>"
		"@keyframes fc-vol{"
		"0%,100%{transform:translate(0px,0px) scaleX(1)}"
		"25%{transform:translate(16px,-10px) scaleX(.72)}"
		"50%{transform:translate(30px,4px) scaleX(1)}"
		"75%{transform:translate(12px,10px) scaleX(.75)}}"
		"@keyframes fc-luciole{"
		"0%,100%{opacity:.22;transform:translate(0px,0px) scale(.85)}"
		"50%{opacity:.95;transform:translate(8px,-10px) scale(1.25)}}"
		"@keyframes fc-feuille{"
		"0%{opacity:0;transform:translate(0px,-12px) rotate(0deg)}"
		"15%{opacity:.85}"
		"85%{opacity:.85}"
		"100%{opacity:0;transform:translate(28px,110px) rotate(140deg)}}"
		"@keyframes fc-reflet{"
		"0%,100%{opacity:.28;transform:scaleX(.92)}"
		"50%{opacity:.62;transform:scaleX(1.08)}}"
		".fc-papillon{position:absolute;width:24px;height:18px;image-rendering:pixelated;"
		"animation:fc-vol 4.2s ease-in-out infinite;pointer-events:none}"
		".fc-luciole{position:absolute;width:7px;height:7px;border-radius:50%;"
		"background:#e8ff8c;box-shadow:0 0 8px 3px rgba(232,255,140,.75);"
		"animation:fc-luciole 3.1s ease-in-out infinite;pointer-events:none}"
		".fc-feuille{position:absolute;width:8px;height:5px;border-radius:60% 0;"
		"background:#7dc454;animation:fc-feuille 6.5s linear infinite;pointer-events:none}"
		".fc-reflet{position:absolute;height:3px;border-radius:3px;"
		"background:rgba(255,250,220,.72);animation:fc-reflet 2.8s ease-in-out infinite;pointer-events:none}"
		"</style>"
	)


# Assemble une grande scène 960 x 540 avec ses animations CSS et ses 2 lignes de légende dessous.
def _scene_avec_legende(image: str, anims: str, ce_qu_on_voit: str, propose: str, style_inclus: bool = False) -> str:
	fond = (                                                                 # Image rendue x3 sans flou affichée dans le cadre 16:9.
		f'<img src="images/{DOSSIER}/{image}" alt="" '
		f'style="position:absolute;inset:0;width:960px;height:540px;image-rendering:pixelated">'
	)
	ecran = f.ecran(fond + anims, NOIR, voile=False)                         # Écran de jeu complet sans texte par-dessus.
	css = _css_animations() if style_inclus else ""                          # N'ajoute le bloc <style> qu'une seule fois.
	legende = (                                                              # Exactement 2 lignes sous chaque scène.
		'<div style="margin-top:8px;font-size:13px;line-height:1.48">'
		f'<div style="color:{TEXTE}"><strong style="color:{VERT}">Ce qu\'on y voit :</strong> {ce_qu_on_voit}</div>'
		f'<div style="color:{TEXTE}"><strong style="color:{PROPOSE}">Proposé :</strong> {propose}</div>'
		'</div>'
	)
	return f'{css}<div class="cadre"><div class="echelle">{ecran}</div></div>{legende}'   # Retourne cadre + 2 lignes.


# Renvoie les animations CSS superposées à la scène A (papillons et feuilles qui tombent).
def _anims_a() -> str:
	return (                                                                 # Papillons sur les fleurs et feuilles d'aube.
		'<img src="images/foret_calme/papillon_or.png" alt="" class="fc-papillon" style="left:318px;top:246px">'
		'<img src="images/foret_calme/papillon_bleu.png" alt="" class="fc-papillon" style="left:552px;top:292px;animation-delay:-1.7s">'
		'<div class="fc-feuille" style="left:220px;top:72px"></div>'
		'<div class="fc-feuille" style="left:660px;top:88px;animation-delay:-2.9s"></div>'
	)


# Renvoie les animations CSS superposées à la scène B (lucioles et feuilles en sous-bois).
def _anims_b() -> str:
	return (                                                                 # Lucioles de sous-bois et feuilles qui tombent.
		'<div class="fc-luciole" style="left:272px;top:220px"></div>'
		'<div class="fc-luciole" style="left:638px;top:254px;animation-delay:-1.1s"></div>'
		'<div class="fc-luciole" style="left:412px;top:164px;animation-delay:-2.2s"></div>'
		'<div class="fc-luciole" style="left:538px;top:376px;animation-delay:-.7s"></div>'
		'<div class="fc-feuille" style="left:340px;top:64px"></div>'
		'<div class="fc-feuille" style="left:580px;top:92px;animation-delay:-3.4s"></div>'
	)


# Renvoie les animations CSS superposées à la scène C (papillons, lucioles et reflets sur l'étang).
def _anims_c() -> str:
	return (                                                                 # Papillons, lucioles et reflets scintillants sur l'eau.
		'<img src="images/foret_calme/papillon_or.png" alt="" class="fc-papillon" style="left:310px;top:368px">'
		'<img src="images/foret_calme/papillon_bleu.png" alt="" class="fc-papillon" style="left:652px;top:350px;animation-delay:-2.1s">'
		'<div class="fc-luciole" style="left:212px;top:272px"></div>'
		'<div class="fc-luciole" style="left:722px;top:258px;animation-delay:-1.4s"></div>'
		'<div class="fc-reflet" style="left:410px;top:292px;width:54px"></div>'
		'<div class="fc-reflet" style="left:488px;top:324px;width:72px;animation-delay:-1.2s"></div>'
		'<div class="fc-reflet" style="left:442px;top:352px;width:44px;animation-delay:-2.0s"></div>'
	)


# Renvoie la page « La Forêt calme » pour le site des choix.
def pages() -> list:
	def prop(lettre: str, titre: str, maquette: str) -> dict:                # Enveloppe une scène en pleine largeur (libre=True).
		return dict(f.proposition(lettre, titre, "", maquette), libre=True)  # Utilise le gabarit commun sans texte au-dessus.

	return [{                                                                # Page unique conservant l'id "foret_calme".
		"id": "foret_calme",                                                 # Identifiant unique gardé pour les votes.
		"nom": "La Forêt calme",                                             # Nom dans le menu du site des choix.
		"titre": "La Forêt calme",                                           # Grand titre de la page.
		"intro": (                                                           # Rappel des décisions précédentes et du prologue.
			"À l'OUEST de Valcreux (à gauche de la maison du maître, dans une autre carte). "
			"Forêt dense sans routes, caméra proche (environ 20 x 12 cases visibles) : on voit le héros à travers "
			"les feuillages semi-transparents, sans PNJ, à l'aube pendant qu'il cueille des herbes. "
			"Mélange 18/12 gardé : des coins denses où l'on marche et d'autres trop serrés, infranchissables. "
			"Les 3 scènes A, B, C ci-dessous sont mélangeables."
		),
		"choisir": [                                                         # Les trois propositions A, B, C mélangeables.
			prop(
				"A",
				"La clairière fleurie",
				_scene_avec_legende(
					"scene_a.png",
					_anims_a(),
					"Clairière entourée d'arbres serrés, sapins et rochers au premier plan, tapis dense de fleurs, "
					"taches de terre irrégulières, héros à l'aube sous un feuillage semi-transparent, lapin, moineau, renard, écureuil et papillons.",
					"Feuilles qui tombent doucement et papillons qui voltigent sur les fleurs au lever du jour.",
					style_inclus=True,
				),
			),
			prop(
				"B",
				"Le sentier sous les grands arbres",
				_scene_avec_legende(
					"scene_b.png",
					_anims_b(),
					"Troncs énormes, sentier de terre étroit qui serpente, sous-bois sombre et dense, héros à moitié caché "
					"par un feuillage semi-transparent, cerf, écureuil, lapin, moineau et lucioles.",
					"Percée de lumière d'aube au bout du sentier et feuilles qui dérivent lentement entre les troncs.",
				),
			),
			prop(
				"C",
				"L'étang caché",
				_scene_avec_legende(
					"scene_c.png",
					_anims_c(),
					"Eau claire au centre avec nénuphars, rayons de lumière, fleurs roses sur les berges, branches sombres "
					"au premier plan sur les bords, héros sous le feuillage, grenouille, poissons, moineau, papillons et lucioles.",
					"Reflets scintillants sur l'eau claire et petits poissons visibles sous la surface.",
				),
			),
		],
	}]
