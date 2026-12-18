# choix_foret_calme_1812.py : maquettes du 18/12 pour « La Forêt calme et les sentiers de Valcreux » (propositions A, B, C).

import random                                                                # Pour semer les plantes et l'herbe de façon reproductible.
from PIL import Image                                                        # Pour découper et assembler les vraies images du jeu.
import fabriquer_choix as f                                                  # Couleurs, sprites et gabarits communs du site des choix.

DOSSIER = "foret_calme"                                                      # Sous-dossier des images dans outils/choix_site/images/.
DOSSIER_DEST = f.IMAGES / DOSSIER                                            # Dossier cible des images générées pour cette page.
LPC = f.LPC                                                                  # Raccourci vers les planches graphiques LPC du projet.

NOIR = "#120f1a"                                                             # Fond opaque des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond sombre semi-transparent pour lire les légendes.
BORD_OR = "#dab867"                                                          # Bord doré des encadrés principaux.
OR = "#f2cc73"                                                               # Or vif des titres et des repères de carte.
CASE = "#1c1726"                                                             # Fond d'une pastille de légende.
BORD = "#3d3350"                                                             # Bord discret d'une pastille.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
VERT = "#9ee88c"                                                             # Vert des repères de nature, récoltes et passages.
ROUGE = "#e87c7c"                                                            # Rouge doux pour les coins infranchissables.
CLAUDE = "#f0a8d0"                                                           # Rose doux pour signaler chaque élément « proposé par Claude ».


# Découpe un rectangle précis dans une planche LPC sans la modifier.
def _decouper(planche: Image.Image, x: int, y: int, l: int, h: int) -> Image.Image:
	return planche.crop((x, y, x + l, y + h))                                # Retourne la sous-image aux coordonnées demandées.


# Prépare toutes les vraies images du jeu (3 plans A/B/C et vignette de Valcreux) dans images/foret_calme/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	terrain = Image.open(LPC / "decors" / "Atlas" / "terrain_atlas.png").convert("RGBA")   # Planche principale des chênes, sols et rochers.
	base = Image.open(LPC / "decors" / "Atlas" / "base_out_atlas.png").convert("RGBA")     # Planche des objets extérieurs et coffres.
	panneaux = Image.open(LPC / "batiments" / "panneaux_tombes_epouvantail" / "signpost-outsidestuff_0.png").convert("RGBA")   # Planche des panneaux.
	fleurs = Image.open(LPC / "decors" / "fleurs" / "fleurs_couleurs.png").convert("RGBA") # Planche des fleurs colorées.
	herbes = Image.open(LPC / "nature" / "fleurs_plantes_champignons" / "herbes_hautes_odyssey.png").convert("RGBA")   # Planche des herbes hautes.

	decors = {                                                               # Dictionnaire des vrais éléments découpés du projet.
		"chene": _decouper(terrain, 929, 902, 95, 117),                      # Grand chêne doré de Valcreux.
		"jeune": _decouper(terrain, 867, 931, 60, 90),                       # Jeune chêne pour varier la silhouette des bois.
		"buisson": _decouper(terrain, 769, 384, 94, 80),                     # Large buisson dense infranchissable.
		"buisson_feuillu": _decouper(terrain, 355, 449, 47, 58),             # Fourré haut qui cache la moitié du héros.
		"buisson_baies": _decouper(terrain, 417, 864, 31, 30),               # Petit buisson bas pour garnir les bords.
		"souche": _decouper(terrain, 391, 395, 50, 41),                      # Tronc creux / vieille souche (secret des 15 pièces).
		"souche_petite": _decouper(terrain, 740, 582, 25, 19),               # Petite souche moussue de sous-bois.
		"rocher": _decouper(terrain, 834, 803, 28, 27),                      # Petit rocher de bordure.
		"rocher_gros": _decouper(terrain, 866, 753, 61, 43),                 # Gros bloc rocheux fermant un coin infranchissable.
		"champ_brun": _decouper(terrain, 866, 898, 28, 28),                  # Champignon brun de sous-bois.
		"champ_rouge": _decouper(terrain, 834, 994, 28, 28),                 # Champignon rouge de sous-bois.
		"simples": _decouper(terrain, 295, 839, 19, 21),                     # Herbes et fleurs médicinales à récolter.
		"panneau": _decouper(panneaux, 33, 0, 30, 32),                       # Panneau indicateur réparé par Corin.
		"fleur_j": _decouper(fleurs, 0, 32, 32, 32),                         # Touffe de fleurs jaunes.
		"fleur_b": _decouper(fleurs, 0, 64, 32, 32),                         # Touffe de fleurs bleues.
		"fleur_r": _decouper(fleurs, 0, 0, 32, 32),                          # Touffe de fleurs rouges.
		"herbe_0": _decouper(herbes, 0, 0, 32, 24),                          # Herbes hautes / fougères (variante 1).
		"herbe_1": _decouper(herbes, 32, 0, 32, 24),                         # Herbes hautes / fougères (variante 2).
		"tas_bois": _decouper(base, 608, 584, 32, 24),                       # Coffre / cachette près du vieux tronc.
	}

	heros_spr = f.sprite_dossier(LPC / "personnages" / "hero1" / "standard" / "idle", rangee=2, taille=64)   # Vrai sprite du héros vu de face.
	corin_spr = f.sprite_dossier(LPC / "personnages" / "pnj" / "roland" / "standard" / "walk", rangee=2, taille=64)   # Vrai sprite utilisé pour Corin.
	haru_spr = f.sprite_dossier(LPC / "personnages" / "pnj" / "lena" / "standard" / "walk", rangee=2, taille=64)      # Vrai sprite utilisé pour Haru.

	valcreux = Image.open(f.RACINE / "captures" / "plan_jour_valcreux.png").convert("RGB")   # Capture réelle du village de Valcreux.
	valcreux.crop((0, 0, 640, 360)).resize((280, 158), Image.NEAREST).save(DOSSIER_DEST / "lien_valcreux.png")   # Aperçu du côté ouest de Valcreux (chez Aldren).

	tuiles_herbe = [_decouper(terrain, 22 * 32, 3 * 32, 32, 32)] * 4 + [      # Tuiles d'herbe du jeu pour tapisser tout le sol.
		_decouper(terrain, 21 * 32, 5 * 32, 32, 32),                         # Variante d'herbe claire 1.
		_decouper(terrain, 22 * 32, 5 * 32, 32, 32),                         # Variante d'herbe claire 2.
		_decouper(terrain, 23 * 32, 5 * 32, 32, 32),                         # Variante d'herbe claire 3.
	]
	masques_terre = {                                                        # Correspondance auto-tiling des bords de sentier en terre.
		8: (0, 2), 12: (1, 2), 4: (2, 2),                                    # Bords supérieurs du sentier.
		10: (0, 3), 15: (1, 3), 5: (2, 3),                                   # Côtés et centre du sentier.
		2: (0, 4), 3: (1, 4), 1: (2, 4),                                     # Bords inférieurs du sentier.
		7: (1, 0), 11: (2, 0), 13: (1, 1), 14: (2, 1),                       # Angles intérieurs du sentier.
	}

	# Assemble une scène 480 x 270 triée par profondeur Y puis l'agrandit en 960 x 540 pixels nets.
	def composer(nom_fichier: str, chemin_cases: list, poses: list, herbes_auto: list, eau_cases: list = None) -> None:
		rng = random.Random(42)                                              # Graine fixe pour obtenir un sol toujours identique.
		sol = Image.new("RGBA", (480, 288), (0, 0, 0, 255))                  # Toile de 15 x 9 cases de 32 pixels.
		for tx in range(15):                                                 # Parcourt chaque colonne de la carte.
			for ty in range(9):                                              # Parcourt chaque ligne de la carte.
				sol.paste(rng.choice(tuiles_herbe), (tx * 32, ty * 32))      # Pose une tuile d'herbe naturelle.
		if eau_cases:                                                        # Dessine un petit ruisseau clair si la variante en possède un.
			tuile_eau = _decouper(terrain, 10 * 32, 4 * 32, 32, 32)          # Tuile d'eau bleue issue de l'atlas du jeu.
			for ex, ey in eau_cases:                                         # Parcourt les cases du ruisseau.
				sol.paste(tuile_eau, (ex * 32, ey * 32))                     # Pose la tuile d'eau sur l'herbe.
		coins = set()                                                        # Ensemble des coins recouverts par les sentiers en terre.
		for cx, cy in chemin_cases:                                          # Parcourt chaque case du sentier.
			for dx in (0, 1):                                                # Coin gauche ou droit de la case.
				for dy in (0, 1):                                            # Coin haut ou bas de la case.
					coins.add((cx + dx, cy + dy))                            # Ajoute ce coin à l'auto-tiling.
		for tx in range(15):                                                 # Parcourt les colonnes pour tracer la terre battue.
			for ty in range(9):                                              # Parcourt les lignes pour tracer la terre battue.
				m = (                                                        # Calcule le masque binaire des 4 coins de la tuile.
					(1 if (tx, ty) in coins else 0)
					| (2 if (tx + 1, ty) in coins else 0)
					| (4 if (tx, ty + 1) in coins else 0)
					| (8 if (tx + 1, ty + 1) in coins else 0)
				)
				if m:                                                        # Si la tuile touche le sentier, applique le bord de terre.
					col, row = masques_terre.get(m, (1, 3))                  # Récupère la tuile de terre adaptée.
					tuile = _decouper(terrain, (15 + col) * 32, row * 32, 32, 32)   # Découpe la tuile de terre dans l'atlas.
					sol.paste(tuile, (tx * 32, ty * 32), tuile)              # Colle la terre par-dessus l'herbe.
		for cle, x, y in herbes_auto:                                         # Pose d'abord les plantes basses (cartes jamais vides).
			img = decors[cle]                                                # Récupère le sprite de plante ou fleur.
			sol.paste(img, (x - img.width // 2, y - img.height), img)        # Colle la plante centrée sur sa base.
		objets = []                                                          # Liste des éléments triés par coordonnée Y (Y-sort).
		for item in poses:                                                   # Prépare chaque arbre, buisson, panneau ou personnage.
			if isinstance(item[0], str):                                     # Si c'est une clé du dictionnaire decors.
				img, x, y = decors[item[0]], item[1], item[2]                # Récupère l'image et sa position au sol.
			else:                                                            # Sinon c'est un sprite de personnage déjà chargé.
				img, x, y = item                                             # Récupère le sprite et sa position.
			objets.append((y, x, img))                                       # Enregistre l'élément avec sa hauteur Y de tri.
		for y, x, img in sorted(objets, key=lambda o: o[0]):                 # Dessine du haut vers le bas pour cacher ce qui est derrière.
			sol.paste(img, (x - img.width // 2, y - img.height), img)        # Colle l'objet en gérant la transparence.
		scene = sol.crop((0, 0, 480, 270))                                   # Recadre au format 16:9 exact du jeu.
		voile_matin = Image.new("RGBA", (480, 270), (255, 224, 140, 20))     # Douce lumière dorée du matin sur la forêt calme.
		scene.alpha_composite(voile_matin)                                   # Applique ce léger voile chaleureux.
		scene.resize((960, 540), Image.NEAREST).save(DOSSIER_DEST / nom_fichier)   # Enregistre l'image finale en pixels nets.

	plantes_communes = [                                                     # Plantes et fleurs partout (règle d'Issouf : jamais vide).
		("herbe_0", 42, 138), ("herbe_1", 86, 226), ("fleur_j", 118, 128), ("herbe_0", 148, 240),
		("fleur_b", 192, 118), ("herbe_1", 232, 232), ("fleur_r", 278, 126), ("herbe_0", 318, 234),
		("herbe_1", 362, 132), ("fleur_j", 408, 224), ("herbe_0", 446, 138), ("fleur_b", 62, 198),
		("herbe_1", 174, 192), ("fleur_j", 254, 186), ("herbe_0", 342, 196), ("fleur_r", 428, 192),
		("simples", 104, 184), ("simples", 296, 162), ("champ_brun", 136, 212), ("champ_rouge", 376, 214),
	]

	# Plan A : sentier direct depuis Valcreux (est, à gauche de chez Aldren) vers la clairière ouest, avec bois praticables.
	chemin_a = (                                                             # Sentier principal de 2 cases de large reliant l'est et l'ouest.
		[(x, 4) for x in range(4, 15)] + [(x, 5) for x in range(5, 15)]
		+ [(1, 3), (2, 3), (3, 3), (1, 4), (2, 4), (3, 4), (2, 5), (3, 5)]   # Clairière ouest dégagée pour respirer et s'orienter.
	)
	poses_a = [                                                              # Décors et personnages du plan A.
		("chene", 44, 88), ("chene", 118, 86), ("jeune", 184, 92), ("chene", 262, 86), ("chene", 346, 90), ("chene", 428, 88),
		("buisson", 392, 112), ("rocher_gros", 446, 122),                    # Coin infranchissable au nord-est.
		("panneau", 364, 152), ("souche", 326, 136),                         # Vieux panneau de Corin et tronc creux aux 15 pièces.
		(corin_spr, 348, 160),                                               # Corin qui répare son panneau près de l'entrée est.
		("chene", 214, 188), ("buisson_feuillu", 196, 206), (heros_spr, 214, 198),   # Héros marchant sous les chênes (à moitié caché).
		("jeune", 142, 186), (haru_spr, 112, 186),                           # Haru près des fougères à l'entrée de la clairière ouest.
		("souche_petite", 76, 166), ("simples", 56, 156),                    # Récoltes dans la clairière ouest.
		("chene", 52, 264), ("buisson", 130, 266), ("chene", 224, 268), ("jeune", 304, 264), ("chene", 396, 266), ("rocher", 454, 250),
	]
	composer("plan_a.png", chemin_a, poses_a, plantes_communes)              # Génère la maquette du plan A.

	# Plan B : double boucle autour d'un massif central infranchissable, ruisseau à lucioles et passage praticable.
	chemin_b = (                                                             # Sentier qui contourne un îlot dense par le nord et le sud.
		[(11, 4), (12, 4), (13, 4), (14, 4), (11, 5), (12, 5), (13, 5), (14, 5)]   # Entrée depuis Valcreux (à gauche de chez Aldren).
		+ [(x, 2) for x in range(4, 12)] + [(4, 3), (4, 4), (11, 3)]         # Boucle nord longeant le fourré.
		+ [(x, 6) for x in range(4, 12)] + [(4, 5)]                          # Boucle sud près du ruisseau.
		+ [(1, 3), (2, 3), (3, 3), (1, 4), (2, 4), (3, 4), (2, 5), (3, 5)]   # Clairière ouest.
	)
	eau_b = [(9, 7), (10, 7), (11, 7), (12, 7)]                              # Petit ruisseau sud pour les lucioles nocturnes (proposé par Claude).
	poses_b = [                                                              # Décors et personnages du plan B.
		("chene", 46, 86), ("chene", 126, 82), ("buisson", 206, 88), ("chene", 288, 84), ("chene", 374, 86), ("jeune", 442, 90),
		("chene", 232, 162), ("buisson", 268, 174), ("rocher_gros", 292, 176), ("chene", 318, 164),   # Massif central infranchissable.
		("jeune", 204, 176), ("buisson_feuillu", 184, 188), (heros_spr, 198, 182),   # Passage praticable où le héros est à moitié caché.
		("panneau", 376, 152), (corin_spr, 396, 160), ("souche", 344, 126),   # Corin au carrefour et tronc creux aux 15 pièces.
		(haru_spr, 102, 164), ("simples", 66, 146), ("buisson_baies", 132, 144),   # Haru et récoltes côté clairière ouest.
		("chene", 48, 266), ("jeune", 136, 266), ("chene", 236, 268), ("chene", 436, 266),
	]
	composer("plan_b.png", chemin_b, poses_b, plantes_communes, eau_b)       # Génère la maquette du plan B.

	# Plan C : grande clairière ouest, passage secret au nord vers la Clairière des Lucioles et coins infranchissables.
	chemin_c = (                                                             # Sentier sinueux vers la grande clairière ouest et bifurcation nord.
		[(11, 5), (12, 5), (13, 5), (14, 5), (9, 4), (10, 4), (11, 4), (7, 4), (8, 4)]   # Entrée est depuis Valcreux.
		+ [(7, 1), (7, 2), (7, 3)]                                           # Passage discret au nord vers la Clairière des Lucioles.
		+ [(x, 3) for x in range(1, 6)] + [(x, 4) for x in range(1, 7)] + [(x, 5) for x in range(1, 6)]   # Grande clairière ouest.
	)
	poses_c = [                                                              # Décors et personnages du plan C.
		("chene", 48, 86), ("chene", 132, 86), ("buisson_feuillu", 206, 98), ("buisson_feuillu", 268, 98),   # Fourré épais au nord.
		("chene", 336, 86), ("buisson", 408, 104), ("rocher_gros", 448, 114), # Coin infranchissable nord-est.
		("tas_bois", 236, 92),                                               # Coffre / repère vers la Clairière des Lucioles (proposé par Claude).
		("panneau", 358, 152), (corin_spr, 378, 160), ("souche", 316, 140),   # Corin au panneau et tronc creux aux 15 pièces.
		("chene", 268, 198), ("buisson_feuillu", 252, 212), (heros_spr, 266, 206),   # Héros à moitié caché sous le feuillage.
		(haru_spr, 112, 170), ("simples", 74, 152), ("souche_petite", 156, 164),   # Haru et récoltes dans la clairière ouest.
		("chene", 46, 264), ("buisson", 122, 266), ("chene", 202, 268), ("jeune", 316, 266), ("chene", 412, 266),
	]
	composer("plan_c.png", chemin_c, poses_c, plantes_communes)              # Génère la maquette du plan C.


# Renvoie une pastille de légende courte placée directement sur le plan.
def _etiquette(x: int, y: int, titre: str, detail: str, couleur: str = OR, claude: bool = False) -> str:
	badge = f' <span style="color:{CLAUDE};font-size:10px">[Proposé par Claude]</span>' if claude else ""   # Ajoute le repère si proposé par Claude.
	return (                                                                 # Encadré compact lisible par-dessus le décor.
		f'<div style="position:absolute;left:{x}px;top:{y}px;max-width:238px;'
		f'padding:5px 8px;background:{FOND};border:1px solid {couleur};border-radius:6px;'
		f'box-shadow:0 2px 8px rgba(0,0,0,0.65);line-height:1.28">'
		f'<div style="font-size:12px;font-weight:700;color:{couleur}">{titre}{badge}</div>'
		f'<div style="font-size:11px;color:{TEXTE}">{detail}</div></div>'
	)


# Renvoie le bandeau supérieur rappelant le lien avec Valcreux (à gauche de chez Maître Aldren).
def _bandeau(titre: str, sous_titre: str) -> str:
	return (                                                                 # Bandeau fixe en haut de la scène 960 x 540.
		f'<div style="position:absolute;left:14px;right:14px;top:10px;'
		f'padding:6px 12px;background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;gap:10px">'
		f'<b style="font-size:14px;color:{OR}">{titre}</b>'
		f'<span style="font-size:11px;color:{TEXTE_PALE}">{sous_titre}</span></div>'
	)


# Renvoie la barre du bas résumant les repères de la bible et les éléments proposés par Claude.
def _barre_bas(items: tuple) -> str:
	puces = "".join(                                                         # Construit une puce par repère clé de la carte.
		f'<div style="flex:1;background:{CASE};border:1px solid {BORD};border-radius:5px;padding:4px 7px">'
		f'<div style="font-size:11px;font-weight:700;color:{coul}">{titre}</div>'
		f'<div style="font-size:10px;color:{TEXTE_PALE}">{info}</div></div>'
		for titre, info, coul in items
	)
	return (                                                                 # Barre fixe en pied d'écran 960 x 540.
		f'<div style="position:absolute;left:14px;right:14px;bottom:10px;'
		f'display:flex;gap:7px">{puces}</div>'
	)


# Assemble l'image réelle 960 x 540 de la forêt calme avec son tracé, son bandeau et ses légendes.
def _scene(image: str, superposition: str, contenu: str) -> str:
	fond = (                                                                 # Vraie scène composée avec les sprites et tuiles du jeu.
		f'<img src="images/{DOSSIER}/{image}" alt="" '
		f'style="position:absolute;inset:0;width:960px;height:540px;image-rendering:pixelated">'
	)
	return f.ecran(fond + superposition + contenu, NOIR, voile=False)        # Retourne l'écran complet sans voile parasite.


# Dessine le plan A : sentier direct vers la clairière ouest, bois praticables et panneau de Corin.
def _plan_a() -> str:
	trace = (                                                                # Repères discrets : sortie Valcreux à l'est et clairière à l'ouest.
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<ellipse cx="170" cy="248" rx="120" ry="62" fill="none" stroke="#9ee88c" stroke-width="2" stroke-dasharray="7 5"/>'
		'<rect x="742" y="130" width="196" height="96" rx="10" fill="rgba(232,124,124,0.14)" stroke="#e87c7c" stroke-width="2" stroke-dasharray="6 4"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Titre et rappel du lien exact avec Valcreux.
		"Plan A · Sentier direct vers la clairière ouest",
		"Entrée à l'est ← depuis le chemin à gauche de chez Maître Aldren (Valcreux)",
	)
	etiquettes = (                                                           # Légendes courtes posées sur les zones clés du plan A.
		_etiquette(24, 62, "Clairière ouest & Haru", "Zone ouverte pour s'orienter sans carte magique. Récoltes : simples, bois, racine.", VERT)
		+ _etiquette(322, 232, "Héros à moitié caché", "Chênes dorés et buissons praticables : on marche sous le feuillage.", VERT)
		+ _etiquette(560, 62, "Tronc creux (15 pièces)", "Cachette près du vieux panneau.", CLAUDE, claude=True)
		+ _etiquette(690, 232, "Corin & sortie Valcreux →", "Corin répare le panneau. Au nord-est : coin infranchissable.", OR)
	)
	barre = _barre_bas((                                                     # Synthèse en bas d'écran.
		("Accès Valcreux (Est)", "Chemin à gauche de chez Aldren", OR),
		("Héros à moitié caché", "Chênes praticables au centre", VERT),
		("Coin infranchissable", "Fourré + rocher au nord-est", ROUGE),
		("Rayons dorés / Lucioles", "Ambiance jour & nuit [Proposé par Claude]", CLAUDE),
	))
	return _scene("plan_a.png", trace, bandeau + etiquettes + barre)         # Assemble la maquette A complète.


# Dessine le plan B : double boucle autour d'un massif central infranchissable et ruisseau à lucioles.
def _plan_b() -> str:
	trace = (                                                                # Contour du massif central bloqué et de la clairière ouest.
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<ellipse cx="556" cy="276" rx="112" ry="60" fill="rgba(232,124,124,0.14)" stroke="#e87c7c" stroke-width="2" stroke-dasharray="6 4"/>'
		'<ellipse cx="164" cy="242" rx="112" ry="58" fill="none" stroke="#9ee88c" stroke-width="2" stroke-dasharray="7 5"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Titre et rappel du lien avec Valcreux.
		"Plan B · Double boucle & massif central infranchissable",
		"Deux chemins autour du cœur dense · Entrée est depuis chez Aldren",
	)
	etiquettes = (                                                           # Légendes courtes du plan B.
		_etiquette(24, 62, "Clairière ouest & Haru", "Rejoint les deux boucles à l'ouest ; herbes et fleurs partout.", VERT)
		+ _etiquette(322, 62, "Massif infranchissable", "Cœur trop serré (chênes + rochers) : contourne ou passe en lisière.", ROUGE)
		+ _etiquette(672, 62, "Corin & tronc creux", "Corin répare le panneau. Tronc creux aux 15 pièces [Proposé par Claude].", CLAUDE)
		+ _etiquette(556, 368, "Ruisseau & lucioles la nuit", "Quelques lucioles près de l'eau.", CLAUDE, claude=True)
	)
	barre = _barre_bas((                                                     # Synthèse en bas d'écran.
		("Double sentier", "Boucle nord + boucle sud", OR),
		("Héros à moitié caché", "Lisière praticable à gauche du massif", VERT),
		("Sons de forêt", "Feuilles, mésanges, branches [Proposé par Claude]", CLAUDE),
		("Cartes jamais vides", "Fougères, fleurs et champignons partout", VERT),
	))
	return _scene("plan_b.png", trace, bandeau + etiquettes + barre)         # Assemble la maquette B complète.


# Dessine le plan C : grande clairière ouest et fourré épais au nord vers la Clairière des Lucioles.
def _plan_c() -> str:
	trace = (                                                                # Flèche vers le passage secret du nord et contour de la clairière ouest.
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<ellipse cx="204" cy="252" rx="136" ry="70" fill="none" stroke="#9ee88c" stroke-width="2" stroke-dasharray="7 5"/>'
		'<rect x="394" y="64" width="152" height="104" rx="10" fill="rgba(240,168,208,0.14)" stroke="#f0a8d0" stroke-width="2" stroke-dasharray="6 4"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Titre et rappel du passage secret nord.
		"Plan C · Grande clairière ouest & passage secret nord",
		"Clairière élargie à l'ouest · Fourré secret au nord vers les Lucioles",
	)
	etiquettes = (                                                           # Légendes courtes du plan C.
		_etiquette(24, 62, "Grande clairière ouest", "Haru, simples et bois de chêne. Repère visuel sans carte magique.", VERT)
		+ _etiquette(344, 62, "Clairière des Lucioles (Nord)", "Fourré épais à traverser.", CLAUDE, claude=True)
		+ _etiquette(688, 62, "Coin infranchissable", "Chênes serrés et gros rocher à l'angle nord-est.", ROUGE)
		+ _etiquette(630, 344, "Corin & héros sous feuillage", "Panneau à l'est (chez Aldren) et tronc creux [Proposé par Claude].", OR)
	)
	barre = _barre_bas((                                                     # Synthèse en bas d'écran.
		("Grande clairière ouest", "Idéale pour l'annexe de Haru", VERT),
		("Passage secret nord", "Clairière des Lucioles [Proposé par Claude]", CLAUDE),
		("Héros à moitié caché", "Sous les chênes au sud-est", VERT),
		("Lien Valcreux", "Sortie est → gauche de chez Aldren", OR),
	))
	return _scene("plan_c.png", trace, bandeau + etiquettes + barre)         # Assemble la maquette C complète.


# Enveloppe une scène 960 x 540 dans le cadre responsive du site des choix.
def _cadre(ecran: str) -> str:
	return f'<div class="cadre"><div class="echelle">{ecran}</div></div>'   # Met l'écran 960 x 540 à l'échelle du navigateur.


# Renvoie la page « La Forêt calme et les sentiers de Valcreux » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois plans A, B, C mélangeables.
		"id": "foret_calme",                                                 # Identifiant unique demandé pour la page.
		"nom": "La Forêt calme et les sentiers de Valcreux",                 # Nom affiché dans le menu du site des choix.
		"titre": "La Forêt calme et les sentiers de Valcreux",               # Grand titre affiché en haut de la page.
		"intro": (                                                           # Rappel de la bible, des règles d'Issouf et des ajouts de Claude.
			"À l'OUEST de Valcreux, accessible par le chemin à gauche de la maison de Maître Aldren "
			"(dans une autre carte). Forêt lumineuse aux grands chênes dorés : on y apprend à marcher seul "
			"sans carte magique, avec Corin (panneaux), Haru (panier perdu) et les récoltes (simples, bois de chêne, racine luminescente). "
			"Règles d'Issouf respectées : cartes jamais vides (plantes et décor partout), zones denses où le héros marche à moitié caché "
			"et coins infranchissables (et pour les futures grandes villes : 2 ou 3 cartes en quartiers et rues larges). "
			"Les 3 plans A, B, C ci-dessous sont mélangeables. "
			"Mention « Proposé par Claude » : tronc creux aux 15 pièces, fourré nord vers la Clairière des Lucioles, "
			"sons (feuilles, mésanges, branches) et rayons dorés / lucioles près des ruisseaux."
		),
		"choisir": [                                                         # Les trois propositions A, B, C mélangeables.
			p(
				"A",
				"Sentier direct vers la clairière ouest et bois praticables",
				"Un chemin lisible de 2 cases depuis la sortie de Valcreux (chez Aldren) jusqu'à la clairière ouest, "
				"avec des chênes praticables au centre où le héros est à moitié caché, Corin au panneau et un coin infranchissable au nord-est.",
				_cadre(_plan_a()),
			),
			p(
				"B",
				"Double boucle autour d'un massif central infranchissable",
				"Deux sentiers contournent un cœur de forêt infranchissable, avec une lisière praticable où le héros "
				"disparaît à moitié, le tronc creux aux 15 pièces [Proposé par Claude] et un ruisseau à lucioles [Proposé par Claude].",
				_cadre(_plan_b()),
			),
			p(
				"C",
				"Grande clairière ouest et fourré secret au nord (Clairière des Lucioles)",
				"Une clairière ouest élargie pour respirer et cueillir les simples avec Haru, des coins infranchissables "
				"en bordure et un fourré épais au nord ouvrant vers la Clairière des Lucioles [Proposé par Claude].",
				_cadre(_plan_c()),
			),
		],
	}]
