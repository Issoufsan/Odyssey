# choix_forets_1812.py : exemples en images du 18/12 pour « Forêts denses : exemples » (propositions A, B, C).

import random                                                                # Pour semer l'herbe de fond de manière reproductible.
from PIL import Image                                                        # Pour découper et assembler les vraies images du jeu.
import fabriquer_choix as f                                                  # Couleurs et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "forets_1812"                                      # Dossier cible des images générées pour cette page.
LPC = f.LPC                                                                  # Raccourci vers les planches graphiques LPC du projet.

NOIR = "#120f1a"                                                             # Fond opaque des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond sombre semi-transparent pour lire les légendes.
BORD_OR = "#dab867"                                                          # Bord doré des encadrés principaux.
OR = "#f2cc73"                                                               # Or vif des titres et des repères.
CASE = "#1c1726"                                                             # Fond d'une pastille de légende.
BORD = "#3d3350"                                                             # Bord discret d'une pastille.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
VERT = "#9ee88c"                                                             # Vert des repères de nature et passages.
ROUGE = "#e87c7c"                                                            # Rouge doux pour signaler les massifs bloqués.


# Découpe un rectangle précis dans une planche LPC.
def _decouper(planche: Image.Image, x: int, y: int, l: int, h: int) -> Image.Image:
	return planche.crop((x, y, x + l, y + h))                                # Extrait la zone demandée sans modifier la planche.


# Génère les 3 scènes en images (960 x 540) dans images/forets_1812/ avec les vrais sprites du jeu.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	terrain = Image.open(LPC / "decors" / "Atlas" / "terrain_atlas.png").convert("RGBA")   # Planche principale des arbres et sols.
	base = Image.open(LPC / "decors" / "Atlas" / "base_out_atlas.png").convert("RGBA")     # Planche des coffres et objets extérieurs.
	panneaux = Image.open(LPC / "batiments" / "panneaux_tombes_epouvantail" / "signpost-outsidestuff_0.png").convert("RGBA")   # Planche des panneaux.
	fleurs = Image.open(LPC / "decors" / "fleurs" / "fleurs_couleurs.png").convert("RGBA") # Planche des fleurs colorées.
	herbes = Image.open(LPC / "nature" / "fleurs_plantes_champignons" / "herbes_hautes_odyssey.png").convert("RGBA")   # Planche des herbes hautes.

	decors = {                                                               # Dictionnaire des vrais éléments découpés du jeu.
		"chene": _decouper(terrain, 929, 902, 95, 117),                      # Grand chêne feuillu.
		"jeune": _decouper(terrain, 867, 931, 60, 90),                       # Jeune arbre de taille moyenne.
		"sapin": _decouper(terrain, 961, 5, 63, 147),                        # Grand sapin sombre.
		"buisson": _decouper(terrain, 769, 384, 94, 80),                     # Large buisson dense.
		"buisson_feuillu": _decouper(terrain, 355, 449, 47, 58),             # Buisson haut qui cache le bas du corps.
		"buisson_baies": _decouper(terrain, 417, 864, 31, 30),               # Petit buisson à baies.
		"souche": _decouper(terrain, 391, 395, 50, 41),                      # Souche d'arbre coupée.
		"souche_petite": _decouper(terrain, 740, 582, 25, 19),               # Petite souche moussue.
		"rocher": _decouper(terrain, 834, 803, 28, 27),                      # Petit rocher de sous-bois.
		"rocher_gros": _decouper(terrain, 866, 753, 61, 43),                 # Gros bloc rocheux infranchissable.
		"champ_brun": _decouper(terrain, 866, 898, 28, 28),                  # Champignon brun.
		"champ_rouge": _decouper(terrain, 834, 994, 28, 28),                 # Champignon rouge.
		"simples": _decouper(terrain, 295, 839, 19, 21),                     # Herbes médicinales à récolter.
		"pilier_lierre": _decouper(terrain, 640, 387, 32, 93),               # Ancien pilier couvert de lierre.
		"panneau": _decouper(panneaux, 33, 0, 30, 32),                       # Panneau directionnel en bois.
		"fleur_j": _decouper(fleurs, 0, 32, 32, 32),                         # Touffe de fleurs jaunes.
		"fleur_b": _decouper(fleurs, 0, 64, 32, 32),                         # Touffe de fleurs bleues.
		"fleur_r": _decouper(fleurs, 0, 0, 32, 32),                          # Touffe de fleurs rouges.
		"herbe_0": _decouper(herbes, 0, 0, 32, 24),                          # Herbes hautes (variante 1).
		"herbe_1": _decouper(herbes, 32, 0, 32, 24),                         # Herbes hautes (variante 2).
		"coffre": _decouper(base, 608, 584, 32, 24),                         # Coffre en bois pour le coin secret.
	}
	heros_spr = f.sprite_dossier(LPC / "personnages" / "hero1" / "standard" / "idle", rangee=2, taille=64)   # Vrai sprite du héros vu de face.

	tuiles_herbe = [_decouper(terrain, 22 * 32, 3 * 32, 32, 32)] * 4 + [      # Tuiles d'herbe du jeu pour tapisser le sol.
		_decouper(terrain, 21 * 32, 5 * 32, 32, 32),                         # Variante d'herbe parsemée 1.
		_decouper(terrain, 22 * 32, 5 * 32, 32, 32),                         # Variante d'herbe parsemée 2.
		_decouper(terrain, 23 * 32, 5 * 32, 32, 32),                         # Variante d'herbe parsemée 3.
	]
	masques_terre = {                                                        # Correspondance auto-tiling des bords de sentier en terre.
		8: (0, 2), 12: (1, 2), 4: (2, 2),                                    # Bords hauts du chemin.
		10: (0, 3), 15: (1, 3), 5: (2, 3),                                   # Côtés et centre du chemin.
		2: (0, 4), 3: (1, 4), 1: (2, 4),                                     # Bords bas du chemin.
		7: (1, 0), 11: (2, 0), 13: (1, 1), 14: (2, 1),                       # Angles intérieurs du chemin.
	}

	# Assemble une scène 480 x 270 triée en profondeur (Y-sort) puis l'agrandit en 960 x 540 pixels nets.
	def composer(nom_fichier: str, chemin_cases: list, poses: list, herbes_auto: list, teinte: tuple = None) -> None:
		rng = random.Random(18)                                              # Graine fixe pour un sol toujours identique.
		sol = Image.new("RGBA", (480, 288), (0, 0, 0, 255))                  # Toile de 15 x 9 cases de 32 px.
		for tx in range(15):                                                 # Parcourt les colonnes de la carte.
			for ty in range(9):                                              # Parcourt les lignes de la carte.
				sol.paste(rng.choice(tuiles_herbe), (tx * 32, ty * 32))      # Pose une tuile d'herbe naturelle.
		coins = set()                                                        # Ensemble des coins recouverts par le sentier.
		for cx, cy in chemin_cases:                                          # Parcourt chaque case du sentier.
			for dx in (0, 1):                                                # Coin gauche / droit de la case.
				for dy in (0, 1):                                            # Coin haut / bas de la case.
					coins.add((cx + dx, cy + dy))                            # Enregistre le coin pour l'auto-tiling.
		for tx in range(15):                                                 # Parcourt à nouveau les colonnes pour tracer la terre.
			for ty in range(9):                                              # Parcourt les lignes pour tracer la terre.
				m = (                                                        # Calcule le masque binaire des 4 coins de la tuile.
					(1 if (tx, ty) in coins else 0)
					| (2 if (tx + 1, ty) in coins else 0)
					| (4 if (tx, ty + 1) in coins else 0)
					| (8 if (tx + 1, ty + 1) in coins else 0)
				)
				if m:                                                        # Si la tuile touche le sentier, pose la terre adaptée.
					col, row = masques_terre.get(m, (1, 3))                  # Récupère la tuile de terre correspondante.
					tuile = _decouper(terrain, (15 + col) * 32, row * 32, 32, 32)   # Découpe la tuile de terre dans l'atlas.
					sol.paste(tuile, (tx * 32, ty * 32), tuile)              # Colle la terre par-dessus l'herbe.
		for cle, x, y in herbes_auto:                                         # Pose d'abord les plantes basses au sol.
			img = decors[cle]                                                # Récupère l'image de la plante ou fleur.
			sol.paste(img, (x - img.width // 2, y - img.height), img)        # Colle la plante centrée sur sa base.
		objets = []                                                          # Liste des éléments triés par coordonnée Y (profondeur).
		for item in poses:                                                   # Prépare chaque arbre, buisson, coffre ou héros.
			if isinstance(item[0], str):                                     # Si c'est un nom d'objet du dictionnaire.
				img, x, y = decors[item[0]], item[1], item[2]                # Récupère son image et sa position au sol.
			else:                                                            # Sinon c'est un sprite déjà chargé (le héros).
				img, x, y = item                                             # Récupère le sprite et sa position.
			objets.append((y, x, img))                                       # Ajoute l'objet avec sa hauteur Y de tri.
		for y, x, img in sorted(objets, key=lambda o: o[0]):                 # Dessine du haut vers le bas pour cacher ce qui est derrière.
			sol.paste(img, (x - img.width // 2, y - img.height), img)        # Colle l'objet en respectant la transparence.
		scene = sol.crop((0, 0, 480, 270))                                   # Recadre exactement au format 16:9 du jeu.
		if teinte:                                                           # Ajoute un léger voile d'ambiance si demandé.
			voile = Image.new("RGBA", (480, 270), teinte)                    # Voile coloré semi-transparent.
			scene.alpha_composite(voile)                                     # Fusionne le voile sur la scène.
		scene.resize((960, 540), Image.NEAREST).save(DOSSIER_DEST / nom_fichier)   # Enregistre en 960 x 540 sans flouter les pixels.

	# A. Forêt dense praticable : le héros marche dans les bois et reste à moitié caché par le feuillage.
	chemin_a = [(x, 5) for x in range(0, 6)] + [(5, 4), (6, 4), (7, 4), (8, 4), (9, 4), (9, 5), (10, 5)] + [(x, 5) for x in range(11, 15)]   # Sentier étroit traversant le sous-bois.
	herbes_a = [                                                             # Tapis dense de fougères, fleurs et plantes partout.
		("herbe_0", 48, 162), ("herbe_1", 92, 138), ("fleur_j", 125, 168), ("herbe_0", 155, 222),
		("fleur_b", 198, 132), ("herbe_1", 220, 228), ("fleur_r", 285, 135), ("herbe_0", 315, 215),
		("herbe_1", 358, 145), ("fleur_j", 392, 218), ("herbe_0", 435, 165), ("fleur_b", 82, 225),
	]
	poses_a = [                                                              # Arbres serrés, sous-bois dense et héros à moitié caché.
		("chene", 44, 108), ("sapin", 112, 112), ("jeune", 178, 98), ("chene", 242, 104), ("sapin", 312, 110), ("chene", 384, 102), ("jeune", 448, 108),
		("buisson", 65, 142), ("simples", 140, 152), ("champ_brun", 168, 148), ("souche", 295, 148), ("simples", 342, 158), ("buisson_baies", 412, 142),
		("buisson_feuillu", 195, 198),                                       # Buisson devant le chemin (le héros passe derrière).
		(heros_spr, 240, 174),                                               # Héros au milieu du sous-bois (pieds cachés, tête visible).
		("buisson_feuillu", 240, 196),                                       # Buisson feuillu juste devant ses jambes pour le cacher à moitié.
		("chene", 282, 194),                                                 # Feuillage latéral qui borde le passage du héros.
		("champ_rouge", 120, 224), ("souche_petite", 205, 232), ("simples", 268, 226), ("rocher", 352, 228),
		("chene", 52, 265), ("buisson", 128, 266), ("jeune", 215, 268), ("sapin", 308, 268), ("chene", 388, 265), ("buisson_feuillu", 450, 264),
	]
	composer("exemple_a_marche.png", chemin_a, poses_a, herbes_a)            # Fabrique l'image A.

	# B. Mélange : passages praticables entre deux grands massifs infranchissables.
	chemin_b = [(x, 6) for x in range(0, 6)] + [(5, 5), (6, 5), (6, 4), (7, 4), (8, 4), (9, 4), (9, 3), (10, 3)] + [(x, 3) for x in range(11, 15)]   # Goulet sinueux entre les deux massifs.
	herbes_b = [                                                             # Plantes et fleurs sur toutes les zones ouvertes.
		("herbe_0", 45, 185), ("fleur_j", 92, 235), ("herbe_1", 138, 172), ("fleur_b", 185, 232),
		("herbe_0", 248, 118), ("fleur_r", 295, 165), ("herbe_1", 342, 92), ("herbe_0", 412, 145),
		("fleur_j", 448, 95), ("herbe_1", 210, 128),
	]
	poses_b = [                                                              # Deux massifs compacts (haut-gauche et bas-droite) + passage au centre.
		("sapin", 34, 96), ("chene", 88, 98), ("sapin", 142, 94), ("chene", 196, 100),   # Massif infranchissable haut-gauche (rang 1).
		("chene", 52, 145), ("rocher_gros", 110, 142), ("sapin", 162, 148), ("buisson", 205, 138),   # Massif infranchissable haut-gauche (rang 2).
		("buisson_baies", 44, 168), ("rocher", 132, 162),                    # Bordure du massif haut-gauche.
		("jeune", 278, 86), ("chene", 365, 82), ("sapin", 445, 86),          # Bordure nord praticable autour du passage haut.
		("simples", 172, 214), ("souche", 202, 205), ("simples", 268, 132), ("champ_brun", 322, 138), ("panneau", 376, 125),   # Repères le long du passage.
		(heros_spr, 238, 172),                                               # Héros bien visible dans le goulet praticable central.
		("buisson_feuillu", 275, 202), ("rocher_gros", 325, 208), ("sapin", 385, 205), ("chene", 442, 208),   # Massif infranchissable bas-droite (rang 1).
		("chene", 288, 264), ("sapin", 348, 268), ("buisson", 408, 262), ("sapin", 458, 266),   # Massif infranchissable bas-droite (rang 2).
		("jeune", 48, 265), ("buisson_feuillu", 112, 262), ("champ_rouge", 162, 252), ("souche_petite", 225, 255),   # Décor de lisière bas-gauche.
	]
	composer("exemple_b_melange.png", chemin_b, poses_b, herbes_b, teinte=(6, 20, 10, 26))   # Fabrique l'image B.

	# C. Forêt du chapitre 1 avec un coin secret caché derrière un rideau d'arbres.
	chemin_c = [(x, 6) for x in range(0, 15)]                                # Grand sentier principal du CH1 en bas de la scène.
	herbes_c = [                                                             # Plantes partout, y compris dans la clairière secrète.
		("herbe_0", 48, 178), ("fleur_j", 112, 235), ("herbe_1", 178, 238), ("fleur_r", 232, 185),
		("herbe_0", 315, 236), ("fleur_b", 388, 235), ("herbe_1", 442, 182),
		("fleur_b", 332, 106), ("herbe_0", 392, 108),                        # Fleurs et herbes dans le coin secret au nord-est.
	]
	poses_c = [                                                              # Rideau d'arbres au milieu et coin secret avec coffre derrière.
		("sapin", 38, 86), ("chene", 108, 84), ("sapin", 178, 82), ("chene", 248, 80), ("sapin", 312, 74), ("chene", 382, 76), ("sapin", 448, 82),   # Fond boisé tout au nord.
		("champ_rouge", 334, 98), ("coffre", 362, 102), ("simples", 392, 102), ("buisson_baies", 422, 104),   # Trésor du coin secret derrière les arbres.
		("pilier_lierre", 88, 162), ("rocher", 132, 154), ("souche", 182, 156),   # Vestiges CH1 le long du rideau d'arbres.
		("chene", 64, 154), ("chene", 214, 154), ("chene", 318, 152), ("sapin", 376, 156), ("chene", 438, 154),   # Rideau d'arbres (ouverture discrète en x=265).
		("panneau", 148, 198), ("simples", 224, 212), ("champ_brun", 345, 214), ("fleur_j", 412, 216),   # Objets et repères du sentier CH1.
		(heros_spr, 266, 206),                                               # Héros face à l'ouverture discrète menant derrière les arbres.
		("buisson", 52, 264), ("jeune", 128, 266), ("buisson_feuillu", 205, 264), ("chene", 295, 266), ("buisson_baies", 365, 262), ("sapin", 438, 266),   # Lisière sud.
	]
	composer("exemple_c_secret.png", chemin_c, poses_c, herbes_c)            # Fabrique l'image C.


# Renvoie une pastille de légende placée sur un point précis de la maquette.
def _etiquette(x: int, y: int, titre: str, detail: str, couleur: str = OR) -> str:
	return (                                                                 # Encadré sombre lisible posé par-dessus l'image du jeu.
		f'<div style="position:absolute;left:{x}px;top:{y}px;max-width:255px;'
		f'padding:7px 11px;background:{FOND};border:1px solid {BORD_OR};border-radius:6px;'
		f'box-shadow:0 2px 8px rgba(0,0,0,0.65);line-height:1.3">'
		f'<div style="font-size:13px;font-weight:700;color:{couleur}">{titre}</div>'
		f'<div style="font-size:11px;color:{TEXTE}">{detail}</div></div>'
	)


# Renvoie le bandeau supérieur rappelant le titre visuel de l'exemple.
def _bandeau(titre: str, sous_titre: str) -> str:
	return (                                                                 # Bandeau fixe en haut de la scène 960 x 540.
		f'<div style="position:absolute;left:16px;right:16px;top:12px;'
		f'padding:7px 14px;background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;gap:12px">'
		f'<b style="font-size:15px;color:{OR}">{titre}</b>'
		f'<span style="font-size:12px;color:{TEXTE_PALE}">{sous_titre}</span></div>'
	)


# Assemble la vraie image générée dans images/forets_1812/ avec ses repères SVG et légendes.
def _scene(image: str, superposition: str, contenu: str) -> str:
	fond_img = (                                                             # Vraie image composée depuis les sprites du jeu.
		f'<img src="images/forets_1812/{image}" alt="" '
		f'style="position:absolute;inset:0;width:960px;height:540px;object-fit:cover;image-rendering:pixelated">'
	)
	return f.ecran(fond_img + superposition + contenu, NOIR, voile=False)    # Renvoie l'écran complet sans voile sombre.


# Dessine l'exemple A : forêt dense où l'on marche, le héros à moitié caché par le feuillage.
def _maquette_a() -> str:
	repere = (                                                               # Cercle doré pointant sur le héros à moitié caché derrière le buisson.
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<circle cx="480" cy="306" r="46" fill="none" stroke="#f2cc73" stroke-width="3" stroke-dasharray="7 5"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Bandeau de l'exemple A.
		"A · Forêt dense praticable : le héros à moitié caché",
		"Vue du dessus comme dans le jeu · Feuillage devant le joueur",
	)
	etiquettes = (                                                           # Légendes explicatives placées sans masquer le héros.
		_etiquette(24, 68, "Héros à moitié caché", "On voit sa tête au-dessus du buisson (ou ses pieds sous une branche) : il avance dans le feuillage.", OR)
		+ _etiquette(675, 68, "Arbres serrés mais ouverts", "Les troncs restent espacés pour laisser le joueur se faufiler entre les arbres.", VERT)
		+ _etiquette(24, 438, "Sous-bois vivant partout", "Herbes hautes, fleurs, champignons et simples tapissent toute la carte.", VERT)
	)
	return _scene("exemple_a_marche.png", repere, bandeau + etiquettes)      # Assemble la scène A complète.


# Dessine l'exemple B : mélange de passages praticables et de massifs infranchissables avec flèches.
def _maquette_b() -> str:
	fleches = (                                                              # Flèches dorées du chemin praticable et zones rouges infranchissables.
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<defs>'
		'<marker id="fleche_or" markerWidth="10" markerHeight="10" refX="7" refY="3.5" orient="auto">'
		'<polygon points="0 0, 9 3.5, 0 7" fill="#f2cc73"/>'
		'</marker>'
		'</defs>'
		'<rect x="20" y="70" width="405" height="245" rx="18" fill="rgba(232,124,124,0.12)" stroke="#e87c7c" stroke-width="2.5" stroke-dasharray="8 6"/>'
		'<rect x="520" y="330" width="420" height="190" rx="18" fill="rgba(232,124,124,0.12)" stroke="#e87c7c" stroke-width="2.5" stroke-dasharray="8 6"/>'
		'<path d="M 55 415 Q 290 415 395 345 T 560 245 T 895 215" fill="none" stroke="#f2cc73" stroke-width="4" stroke-dasharray="10 6" marker-end="url(#fleche_or)"/>'
		'<path d="M 505 275 Q 585 170 760 155" fill="none" stroke="#9ee88c" stroke-width="3" stroke-dasharray="7 5" marker-end="url(#fleche_or)"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Bandeau de l'exemple B.
		"B · Mélange : passages praticables entre massifs infranchissables",
		"Les flèches montrent par où l'on passe · Zones bloquées en rouge",
	)
	etiquettes = (                                                           # Légendes placées près des deux types de zones.
		_etiquette(36, 84, "Massif infranchissable", "Arbres et rochers collés : le joueur ne peut pas entrer ici.", ROUGE)
		+ _etiquette(550, 72, "Passages praticables", "Goulets entre les massifs : les flèches montrent les chemins ouverts.", OR)
		+ _etiquette(548, 434, "Carte non accessible partout", "Certains coins restent bloqués par la forêt épaisse (choix du 18/12).", ROUGE)
	)
	return _scene("exemple_b_melange.png", fleches, bandeau + etiquettes)    # Assemble la scène B complète.


# Dessine l'exemple C : forêt du chapitre 1 avec un coin secret derrière les arbres.
def _maquette_c() -> str:
	secret = (                                                               # Tracé discret montrant le passage caché et le coffre derrière les arbres.
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<defs>'
		'<marker id="fleche_sec" markerWidth="10" markerHeight="10" refX="7" refY="3.5" orient="auto">'
		'<polygon points="0 0, 9 3.5, 0 7" fill="#f2cc73"/>'
		'</marker>'
		'</defs>'
		'<circle cx="724" cy="182" r="52" fill="rgba(242,204,115,0.14)" stroke="#f2cc73" stroke-width="2.5" stroke-dasharray="7 5"/>'
		'<path d="M 532 340 L 532 230 Q 532 185 658 182" fill="none" stroke="#f2cc73" stroke-width="3.5" stroke-dasharray="8 5" marker-end="url(#fleche_sec)"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Bandeau de l'exemple C.
		"C · Forêt du chapitre 1 avec coin secret derrière les arbres",
		"Sentier visible en bas · Trésor caché derrière le rideau de chênes",
	)
	etiquettes = (                                                           # Légendes de l'exemple C.
		_etiquette(24, 68, "Rideau d'arbres du CH1", "Chênes, sapins et pilier couvert de lierre cachent ce qu'il y a derrière.", VERT)
		+ _etiquette(640, 66, "Coin secret derrière les arbres", "Coffre, simples et champignons rares cachés au bout d'un passage discret.", OR)
		+ _etiquette(24, 438, "Sentier principal du CH1", "Chemin principal avec panneau et plantes partout autour.", VERT)
	)
	return _scene("exemple_c_secret.png", secret, bandeau + etiquettes)      # Assemble la scène C complète.


# Enveloppe une scène 960 x 540 dans le cadre responsive du site des choix.
def _cadre(ecran: str) -> str:
	return f'<div class="cadre"><div class="echelle">{ecran}</div></div>'   # Réduit l'écran 960 x 540 à la largeur du site.


# Renvoie la page « Forêts denses : exemples » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique présentant les 3 exemples visuels A, B, C.
		"id": "forets_exemples",                                             # Identifiant unique demandé pour la page.
		"nom": "Forêts denses : exemples",                                   # Nom court affiché dans le menu du site.
		"titre": "Forêts denses : exemples",                                 # Grand titre affiché en haut de la page.
		"intro": (                                                           # Rappel des choix déjà validés le 18/12.
			"Choix déjà faits à respecter : forêts denses où l'on marche avec le héros à moitié caché, "
			"d'autres coins trop denses infranchissables (une carte n'est pas forcément accessible partout, 18/12) ; "
			"villages et cartes jamais vides, plantes et décor partout. "
			"Voici 3 exemples en images avec les vrais arbres, buissons, plantes et le héros vus de dessus."
		),
		"choisir": [                                                         # Les 3 exemples visuels A, B et C.
			p(
				"A",
				"Forêt dense praticable : on marche sous le feuillage (héros à moitié caché)",
				"Ce que montre l'image : des arbres et buissons serrés avec des plantes partout, "
				"mais le joueur peut marcher au milieu en étant à moitié caché par les feuilles.",
				_cadre(_maquette_a()),
			),
			p(
				"B",
				"Mélange : passages praticables entre des massifs infranchissables",
				"Ce que montre l'image : des massifs compacts infranchissables (en rouge) et des goulets "
				"praticables entre eux (flèches dorées) pour guider le joueur.",
				_cadre(_maquette_b()),
			),
			p(
				"C",
				"Forêt du chapitre 1 avec coin secret derrière les arbres",
				"Ce que montre l'image : un sentier normal du CH1 en bas, et un passage discret entre deux "
				"arbres menant à un coffre caché derrière le feuillage.",
				_cadre(_maquette_c()),
			),
		],
	}]
