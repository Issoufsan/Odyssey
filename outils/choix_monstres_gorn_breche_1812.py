# choix_monstres_gorn_breche_1812.py : maquettes du 18/12 pour « Monstres du Camp de Gorn et de la Brèche Rouge » (A, B, C mélangeables).

import fabriquer_choix as f                                                  # Couleurs, chemins et gabarits communs du site des choix.
from PIL import Image, ImageDraw, ImageEnhance                             # Pour découper, teinter et assembler les vrais sprites du jeu.

DOSSIER_MONSTRES = f.LPC / "monstres"                                        # Dossier des vraies planches de monstres du jeu.
DOSSIER_CAPTURES = f.RACINE / "captures"                                     # Dossier des vraies captures du moteur Godot.
DOSSIER_DEST = f.IMAGES / "monstres_gorn_breche"                             # Dossier cible des images copiées pour cette page.


# Nettoie le rose vif parasite présent sur la planche gobelin_casque_epee.png.
def _nettoyer_rose(img: Image.Image) -> Image.Image:
	copie = img.convert("RGBA")                                              # Copie l'image pour travailler sans modifier la source.
	px = copie.load()                                                        # Accès direct aux pixels de la vignette.
	for y in range(copie.height):                                            # Parcourt chaque ligne de pixels.
		for x in range(copie.width):                                         # Parcourt chaque colonne de pixels.
			r, g, b, a = px[x, y]                                            # Lit la couleur et la transparence du pixel.
			if a and r > 200 and b > 200 and g < 80:                         # Repère les pixels rose vif résiduels.
				px[x, y] = (0, 0, 0, 0)                                      # Rend ces pixels totalement transparents.
	return copie                                                             # Renvoie le sprite propre.


# Applique une teinte légère et un léger contraste sur une vignette RGBA.
def _teinter(img: Image.Image, teinte: tuple = None) -> Image.Image:
	res = img.convert("RGBA")                                                # Copie l'image en RGBA pour la modifier sans risque.
	if teinte is not None:                                                   # Applique la teinte seulement si demandée.
		r_t, g_t, b_t = teinte                                               # Extrait les trois multiplicateurs RVB.
		px = res.load()                                                      # Accès direct aux pixels de la vignette.
		for y in range(res.height):                                          # Parcourt chaque ligne.
			for x in range(res.width):                                       # Parcourt chaque colonne.
				r, g, b, a = px[x, y]                                        # Lit la couleur et l'opacité du pixel.
				if a > 0:                                                    # Ne modifie que les pixels visibles.
					px[x, y] = (                                             # Recalcule la couleur en bornant entre 0 et 255.
						min(255, int(r * r_t)),
						min(255, int(g * g_t)),
						min(255, int(b * b_t)),
						a,
					)
	return ImageEnhance.Contrast(res).enhance(1.1)                           # Renforce légèrement la lisibilité sur fond sombre.


# Découpe une case précise dans une planche LPC du jeu, la teinte si besoin et la sauvegarde en pixel art net.
def _decouper_boite(chemin_rel: str, boite: tuple, nom_sortie: str, teinte: tuple = None,
					nettoyer_rose: bool = False, monocle: bool = False) -> None:
	src = DOSSIER_MONSTRES / chemin_rel                                      # Chemin complet vers la planche du jeu.
	if not src.exists():                                                     # Ignore proprement si la planche est absente.
		return                                                               # Évite de bloquer la génération du site.
	planche = Image.open(src).convert("RGBA")                                # Ouvre la planche avec sa transparence.
	vignette = planche.crop(boite)                                           # Extrait le rectangle exact de la pose de face.
	if nettoyer_rose:                                                        # Nettoie les pixels rose vif si la planche en contient.
		vignette = _nettoyer_rose(vignette)                                  # Supprime le contour rose parasite.
	vignette = _teinter(vignette, teinte)                                    # Applique la teinte et le contraste.
	if monocle:                                                              # Ajoute le monocle doré fêlé pour Kuroba.
		dessin = ImageDraw.Draw(vignette)                                    # Prépare le dessin pixel art sur la vignette.
		cx, cy = vignette.width // 2 + 4, vignette.height // 2 - 6           # Place le monocle sur l'œil droit du gobelin.
		dessin.ellipse((cx - 3, cy - 3, cx + 3, cy + 3), outline=(245, 208, 92, 255), width=1)   # Cercle doré du monocle.
		dessin.point((cx + 1, cy - 1), fill=(210, 240, 255, 255))            # Petit reflet vitré sur le verre du monocle.
	vignette.resize((128, 128), Image.NEAREST).save(DOSSIER_DEST / nom_sortie) # Agrandit en pixels nets (NEAREST) et enregistre.


# Assemble un arbalétrier renégat humain à partir des vrais calques LPC du créateur de personnage.
def _assembler_renegat(style: str, nom_sortie: str) -> None:
	tissu_cape = "Forêt" if style == "A" else ("Bordeaux" if style == "B" else "Brun")       # Couleur de la cape de renégat.
	tissu_pantalon = "Brun" if style == "A" else ("Charbon" if style == "B" else "Cuir")     # Couleur du pantalon de garde.
	cheveux = "Noirs" if style != "C" else "Roux"                            # Couleur des cheveux et sourcils.
	calques = [                                                              # Calques LPC réels tirés de assets/.
		f._c("cape/solid/bg", 5, {"tissu": tissu_cape}),                     # Arrière de la cape du renégat.
		f._c("body/bodies/male", 10, {"peau": "Ambrée"}),                    # Corps masculin de base.
		f._c("legs/pants2/male", 20, {"tissu": tissu_pantalon}),             # Pantalon renforcé.
		f._c("feet/boots/fold/male", 25, {"tissu": "Cuir"}),                 # Bottes de marche.
		f._c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Beige"}),   # Tunique sous l'armure.
		f._c("torso/armour/leather/male", 55),                               # Plastron de cuir de tour de garde.
		f._c("torso/waist/belt_leather/male", 70),                           # Ceinture à carreaux neufs.
		f._c("cape/solid/fg", 85, {"tissu": tissu_cape}),                    # Rabat avant de la cape.
		f._c("head/heads/human/male", 100, {"peau": "Ambrée", "yeux": "Ambre"}),     # Tête humaine.
		f._c("head/faces/male/neutral", 101, {"peau": "Ambrée", "yeux": "Ambre"}),   # Visage froid de tireur.
		f._c("head/nose/straight/adult", 105, {"peau": "Ambrée"}),           # Nez droit.
		f._c("eyes/eyebrows/thick/adult", 106, {"cheveux": cheveux}),        # Sourcils épais.
		f._c("hair/buzzcut/adult", 120, {"cheveux": cheveux}),               # Cheveux courts sous le guet.
	]
	toile = Image.new("RGBA", (64, 64), (0, 0, 0, 0))                        # Toile transparente 64x64 pour le sprite de face.
	for _, chemin, couleurs in sorted(calques, key=lambda c: c[0]):          # Trie les calques de l'arrière vers l'avant.
		if not chemin.exists():                                              # Ignore un calque absent sans planter.
			continue                                                         # Passe au calque suivant.
		planche = Image.open(chemin).convert("RGBA")                         # Ouvre la planche LPC réelle.
		vignette = planche.crop((0, 128, 64, 192))                           # Découpe la pose de face (rangée 2).
		vignette = f._recolorer_vignette(vignette, couleurs)                 # Applique les palettes du jeu.
		toile.alpha_composite(vignette)                                      # Superpose le calque sur la toile.
	teinte = (1.08, 1.02, 0.92) if style == "B" else ((0.88, 0.90, 0.98) if style == "C" else None) # Teinte foudre ou ombre.
	_teinter(toile, teinte).resize((128, 128), Image.NEAREST).save(DOSSIER_DEST / nom_sortie) # Enregistre en 128x128 net.


# Copie les captures de décor et prépare les sprites A, B, C vers images/monstres_gorn_breche/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	camp = DOSSIER_CAPTURES / "plan_jour_provisoire_route.png"               # Capture réelle des collines menant au Camp de Gorn.
	if camp.exists():                                                        # Vérifie que la capture existe bien.
		(DOSSIER_DEST / "camp_gorn_fond.png").write_bytes(camp.read_bytes()) # Copie le décor de gauche pour le Camp de Gorn.
	valcreux = DOSSIER_CAPTURES / "plan_jour_valcreux.png"                   # Capture réelle du village de Valcreux.
	if valcreux.exists():                                                    # Vérifie que la capture existe bien.
		(DOSSIER_DEST / "valcreux_fond.png").write_bytes(valcreux.read_bytes()) # Copie le décor de droite pour Valcreux.
	# --- 22. Gobelin pyromane (Feu, propositions A, B, C) ---
	_decouper_boite("gobelins/goblinsword_0.png", (0, 0, 64, 64), "pyromane_A.png", (1.25, 0.85, 0.65))       # A : gobelin LPC teinté braise.
	_decouper_boite("gobelin_complet/gobelin_casque_epee.png", (0, 65, 65, 130), "pyromane_B.png", (1.18, 0.82, 0.72), nettoyer_rose=True) # B : gobelin casqué suie et feu.
	_decouper_boite("diablotin2/LPC Imp 2/red/walk - pitchfork.png", (0, 128, 64, 192), "pyromane_C.png")     # C : diablotin rouge vif à fourche.
	# --- 23. Arbalétrier renégat (Foudre, propositions A, B, C) ---
	_assembler_renegat("A", "arbaletrier_A.png")                             # A : tireur en cape forêt et cuir sombre.
	_assembler_renegat("B", "arbaletrier_B.png")                             # B : renégat d'élite en cape bordeaux et reflets foudre.
	_assembler_renegat("C", "arbaletrier_C.png")                             # C : déserteur en cape brune et tenue sombre.
	# --- 24. Kuroba « le Monocle » (Mini-boss Ombre, propositions A, B, C) ---
	_decouper_boite("gobelin_complet/gobelin_casque_epee.png", (0, 65, 65, 130), "kuroba_A.png", (0.78, 0.74, 0.96), nettoyer_rose=True, monocle=True) # A : lieutenant casqué + monocle.
	_decouper_boite("gobelins/goblinsword_0.png", (0, 0, 64, 64), "kuroba_B.png", (0.72, 0.72, 0.98), monocle=True) # B : gobelin sombre à l'épée + monocle.
	_decouper_boite("gobelins/goblin_0.png", (0, 0, 64, 64), "kuroba_C.png", (0.75, 0.80, 0.95), monocle=True)      # C : gobelin sec d'Ombre + monocle.
	# --- 25. Démon de cendre de la Brèche (Feu, propositions A, B, C) ---
	_decouper_boite("minotaure/PNG/48x64/minotaur-red-NESW.png", (0, 128, 48, 192), "demon_A.png", (1.15, 0.72, 0.65)) # A : colosse cornu rouge de braise.
	_decouper_boite("golem/golem-walk.png", (0, 128, 64, 192), "demon_B.png", (1.28, 0.62, 0.55))             # B : golem de pierre fissurée rouge sombre.
	_decouper_boite("diablotin/walk - sword.png", (0, 128, 64, 192), "demon_C.png", (1.15, 0.58, 0.58))       # C : démon armé né des cendres.
	# --- 26. Ombre hurlante (Ombre, propositions A, B, C) ---
	_decouper_boite("monstres_lpc/ghost.png", (0, 128, 64, 192), "ombre_A.png", (0.75, 0.68, 1.22))           # A : spectre flottant violet d'Ombre.
	_decouper_boite("monstres_lpc/bat.png", (64, 128, 128, 192), "ombre_B.png", (0.88, 0.55, 1.15))           # B : forme ailée hurlante d'Ombre.
	_decouper_boite("zombie/Zombie_0.png", (0, 640, 64, 704), "ombre_C.png", (0.72, 0.70, 1.10))              # C : silhouette perdue couleur cendre.


# Construit une carte de monstre avec son sprite réel, le badge « proposé par Claude » et sa légende courte.
def _carte_monstre(img_nom: str, nom: str, meta: str, legende: str, x: int, y: int, largeur: int = 218) -> str:
	tag = (                                                                  # Badge obligatoire pour tout ce qui est proposé par Claude.
		f'<span style="display:inline-block;padding:1px 6px;border-radius:4px;'
		f'background:#2f2442;border:1px solid {f.OR};font-size:10px;color:{f.OR2}">'
		f'proposé par Claude</span>'
	)
	return (                                                                 # Boîte semi-transparente avec sprite agrandi et légende courte.
		f'<div style="position:absolute;left:{x}px;top:{y}px;width:{largeur}px;'
		f'padding:6px 8px;background:rgba(16,13,22,.88);border:2px solid {f.BORD};'
		f'border-radius:8px;text-align:center">'
		f'<img src="images/monstres_gorn_breche/{img_nom}" alt="{nom}" '
		f'style="width:84px;height:84px;image-rendering:pixelated;display:block;margin:0 auto 3px">'
		f'<div style="font-size:12px;font-weight:700;color:{f.OR2}">{nom}</div>'
		f'<div style="margin:2px 0 3px">{tag}</div>'
		f'<div style="font-size:10px;color:#cfc7b4;margin-bottom:3px">{meta}</div>'
		f'<div style="font-size:10px;line-height:1.25;color:#ece6d8">{legende}</div>'
		f'</div>'
	)


# Dessine le décor double (Camp de Gorn boisé à gauche + Valcreux sous la Brèche Rouge à droite) en 960 x 540.
def _maquette(lettre: str, l_pyro: str, l_arba: str, l_kuro: str, l_demo: str, l_ombr: str) -> str:
	fond_camp = (                                                            # Moitié gauche : vraie capture de route boisée + plantes (jamais vide).
		'<div style="position:absolute;left:0;top:0;width:480px;height:540px;overflow:hidden;background:#202b1c">'
		'<img src="images/monstres_gorn_breche/camp_gorn_fond.png" alt="Camp de Gorn" '
		'style="width:100%;height:100%;object-fit:cover;opacity:0.55;image-rendering:pixelated">'
		'<div style="position:absolute;inset:0;background:linear-gradient(180deg,rgba(24,20,16,.45),rgba(18,28,16,.55))"></div>'
		'<svg viewBox="0 0 480 540" width="480" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<rect x="195" y="54" width="90" height="440" fill="#6b543b" opacity="0.28"/>'
		'<circle cx="42" cy="485" r="24" fill="#2f5c28" opacity="0.7"/>'
		'<circle cx="436" cy="480" r="26" fill="#2f5c28" opacity="0.7"/>'
		'</svg></div>'
	)
	fond_breche = (                                                          # Moitié droite : vraie capture de Valcreux sous lueur rouge de Brèche.
		'<div style="position:absolute;left:480px;top:0;width:480px;height:540px;overflow:hidden;'
		'border-left:3px solid #6b2525;background:#231114">'
		'<img src="images/monstres_gorn_breche/valcreux_fond.png" alt="Valcreux sous la Brèche Rouge" '
		'style="width:100%;height:100%;object-fit:cover;opacity:0.46;filter:sepia(0.45) saturate(1.4);image-rendering:pixelated">'
		'<div style="position:absolute;inset:0;background:radial-gradient(circle at 75% 20%,rgba(210,55,40,.38),rgba(16,10,14,.62))"></div>'
		'</div>'
	)
	titre_g = (                                                              # Bandeau gauche : Camp de Gorn + rappel d'allée large.
		f'<div style="position:absolute;left:14px;top:12px;width:452px;padding:5px 8px;'
		f'background:rgba(18,15,26,.92);border:2px solid {f.OR};border-radius:8px;'
		f'font-size:13px;font-weight:700;color:{f.OR2};text-align:center">'
		f'6. Camp de Gorn (Acte III · allée large &amp; fourrés) · {lettre}</div>'
	)
	titre_d = (                                                              # Bandeau droit : Valcreux en quartiers / rues larges sous la Brèche Rouge.
		f'<div style="position:absolute;left:494px;top:12px;width:452px;padding:5px 8px;'
		f'background:rgba(18,15,26,.92);border:2px solid {f.OR};border-radius:8px;'
		f'font-size:13px;font-weight:700;color:{f.OR2};text-align:center">'
		f'7. Valcreux sous la Brèche Rouge (Acte IV · rues larges) · {lettre}</div>'
	)
	c1 = _carte_monstre(                                                     # Carte 22 : Gobelin pyromane (Camp de Gorn).
		f"pyromane_{lettre}.png", "22. Gobelin pyromane",
		"Nv 7 · Feu · ~44 PV", l_pyro, 14, 54,
	)
	c2 = _carte_monstre(                                                     # Carte 23 : Arbalétrier renégat (Camp de Gorn).
		f"arbaletrier_{lettre}.png", "23. Arbalétrier renégat",
		"Nv 8 · Foudre · ~52 PV", l_arba, 248, 54,
	)
	c3 = _carte_monstre(                                                     # Carte 24 : Kuroba « le Monocle » (mini-boss).
		f"kuroba_{lettre}.png", "24. Kuroba « le Monocle »",
		"Mini-boss · Nv 7/8 · Ombre · ~95/115 PV", l_kuro, 118, 276, largeur=244,
	)
	c4 = _carte_monstre(                                                     # Carte 25 : Démon de cendre de la Brèche.
		f"demon_{lettre}.png", "25. Démon de cendre",
		"Nv 10 · Feu · ~75 PV", l_demo, 502, 130,
	)
	c5 = _carte_monstre(                                                     # Carte 26 : Ombre hurlante.
		f"ombre_{lettre}.png", "26. Ombre hurlante",
		"Nv 10 · Ombre · ~65 PV", l_ombr, 730, 180,
	)
	pied = (                                                                 # Rappel des règles d'Issouf et du mélange A/B/C en bas.
		'<div style="position:absolute;left:14px;right:14px;bottom:8px;padding:4px 10px;'
		'background:rgba(14,11,20,.90);border:1px solid #3d3350;border-radius:6px;'
		'font-size:10px;color:#d6ceb8;text-align:center">'
		'Mélange possible monstre par monstre (A, B ou C). Décors garnis de plantes ; grandes villes en 2–3 quartiers à rues larges.'
		'</div>'
	)
	return f.ecran(fond_camp + fond_breche + titre_g + titre_d + c1 + c2 + c3 + c4 + c5 + pied, "#18141c", voile=False)


# Renvoie la page « Monstres du Camp de Gorn et de la Brèche Rouge » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Une seule page avec trois propositions A, B, C mélangeables.
		"id": "monstres_gorn_breche",                                        # Identifiant unique de la page dans le site des choix.
		"nom": "Monstres : Gorn & Brèche Rouge",                             # Titre court dans l'onglet et la liste.
		"titre": "Monstres du Camp de Gorn et de la Brèche Rouge",           # Grand titre affiché en haut de la page.
		"intro": (                                                           # Résumé fidèle à bible/ch1_bestiaire.md sections 6 et 7.
			"Actes III et IV (sections 6 et 7 du bestiaire) : 5 monstres avec les vraies planches LPC et captures du jeu. "
			"Proposé par Claude : toutes les fiches, comportements et notes de cette page (22. Gobelin pyromane, "
			"23. Arbalétrier renégat, 24. Kuroba « le Monocle », 25. Démon de cendre et 26. Ombre hurlante). "
			"Règles d'Issouf : cartes jamais vides (plantes et décor partout), grandes villes en 2 à 3 quartiers à rues larges, "
			"et propositions A, B, C mélangeables monstre par monstre."
		),
		"choisir": [                                                         # Les trois ensembles A, B, C à départager ou mélanger.
			p(
				"A",
				"Piste A : Silhouettes classiques LPC & monstres massifs",
				"Gobelin pyromane teinté braise, Arbalétrier en cape forêt, Kuroba casqué à monocle doré, "
				"Démon de cendre cornu rouge et Ombre hurlante en spectre violet (tous proposés par Claude).",
				_maquette(
					"A",
					"Sourcils au charbon : lance des flasques, l'Eau éteint sa torche.",
					"Vise Sept ou le soigneur ; carreaux militaires neufs suspects.",
					"Essuie son monocle fêlé ; garde deux sbires et lance des fumigènes.",
					"Peau craquelée rouge sombre ; prépare ses gros coups un tour avant.",
					"Flotte sur les cendres ; baisse la défense du groupe en gémissant.",
				),
			),
			p(
				"B",
				"Piste B : Contrastes forts sur les décors de feu et de camp",
				"Pyromane casqué suie/feu, Arbalétrier d'élite en cape bordeaux, Kuroba indigo sombre à monocle, "
				"Démon en golem de magma fissuré et Ombre hurlante ailée (tous proposés par Claude).",
				_maquette(
					"B",
					"Casqué et suie : rit fort quand il brûle, faible à l'Eau.",
					"Cape bordeaux et foudre : tire en deuxième ligne, peut étourdir.",
					"Garde l'entrée du camp : fuit à l'Acte II, résiste à l'Acte III.",
					"Colosse fissuré de magma : souffle écarlate sur tout le groupe.",
					"Forme ailée rapide : griffe glacée et cris qui affaiblissent.",
				),
			),
			p(
				"C",
				"Piste C : Variantes plus vives et inquiétantes",
				"Pyromane en diablotin rouge à fourche, Arbalétrier déserteur sombre, Kuroba d'Ombre gris-ardoise, "
				"Démon armé des cendres et Ombre hurlante à silhouette perdue (tous proposés par Claude).",
				_maquette(
					"C",
					"Petit diablotin vif : torche folle qui risque de brûler.",
					"Déserteur en cape brune : perce une partie de la défense.",
					"Râle pour son inventaire ; ordonne à un allié d'attaquer vite.",
					"Démon armé né de la Brèche : piétinement et massue de braise.",
					"Voix humaines perdues : très rapide malgré sa fragilité.",
				),
			),
		],
	}]
