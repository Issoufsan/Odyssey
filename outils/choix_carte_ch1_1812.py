# choix_carte_ch1_1812.py : maquettes du 18/12 pour « La carte complète du chapitre 1 » (propositions A, B, C).

import math                                                                  # Pour tracer les boussoles, courbes et pointillés.
import random                                                                # Pour placer les arbres et reliefs de manière reproductible.
from PIL import Image, ImageDraw, ImageFont, ImageOps                        # Pour composer les 3 grandes cartes (1600 px) en PIL.
import fabriquer_choix as f                                                  # Couleurs, chemins et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "carte_ch1"                                        # Dossier cible des images générées pour cette page.
LPC = f.LPC                                                                  # Raccourci vers les planches graphiques LPC du projet.

LARGEUR = 1600                                                               # Largeur demandée pour les grandes images (1600 px).
HAUTEUR = 1120                                                               # Hauteur confortable pour montrer tout le Val d'Aube + légendes.

# Liste officielle des 18 lieux du chapitre 1 (d'après bible/ch1_lieux.md) avec position normalisée, type, cartes et découverte.
LIEUX = [
	(1,  "Village de Valcreux",       0.56, 0.72, "village",   "1 carte (84×64 cases)",  True,  "Plan A (15/12) · Départ, Aldren"),
	(2,  "Forêt calme & Sentiers",    0.34, 0.72, "foret",     "1 carte",                True,  "À l'ouest par le chemin gauche d'Aldren"),
	(3,  "Les Terres Basses",         0.56, 0.85, "marais",    "1 carte",                True,  "Marais brumeux au sud de Valcreux"),
	(4,  "La Crypte des Racines",     0.56, 0.94, "donjon",    "1 carte",                True,  "Donjon · Éveil du Système (Sept)"),
	(5,  "Vieille Route & Collines",  0.34, 0.56, "route",     "1 carte",                True,  "Nord de la Lisière · Gorn, Fenouil"),
	(6,  "Relais du Vieux Pont",      0.44, 0.45, "auberge",   "1 carte",                True,  "Auberge & pont sur la grande rivière"),
	(7,  "Hautegarde",                0.44, 0.31, "cite",      "2-3 cartes",             False, "Cité fortifiée (Haut, Bas, Remparts)"),
	(8,  "Le Puits aux Rats",         0.64, 0.31, "donjon",    "1 carte",                False, "Canaux sous Hautegarde · Lysa"),
	(9,  "Route de Pierrelune",       0.44, 0.21, "route",     "1 carte",                False, "Route d'automne vers les hauts"),
	(10, "Pierrelune",                0.44, 0.13, "village",   "1 carte",                False, "Village minier · Mathurin, forge"),
	(11, "La Mine Chantante",         0.64, 0.13, "donjon",    "1 carte",                False, "Cristaux musicaux · Biscotte"),
	(12, "Carrière de Pierrelune",    0.44, 0.05, "carriere",  "1 carte",                False, "Carrière & Brèche · Gojo (Rang S)"),
	(13, "Le Camp de Gorn",           0.20, 0.31, "camp",      "1 carte",                False, "Repaire fortifié des brigands"),
	(14, "La Brèche Rouge",           0.73, 0.72, "evenement", "1 carte (Acte IV)",      False, "Cicatrice de Valcreux · Vaelor"),
	(15, "Clairière des Lucioles",    0.16, 0.72, "secret",    "1 petite carte",         True,  "Lieu secret caché à l'ouest"),
	(16, "L'Autel Brisé du Gué",      0.64, 0.45, "secret",    "1 petite carte",         False, "Ruine secrète près de la rivière"),
	(17, "Source Chaude des Hauts",   0.64, 0.21, "secret",    "1 petite carte",         False, "Halte fumante cachée en montagne"),
	(18, "Raccourci des Lavoirs",     0.58, 0.38, "secret",    "1 petite carte",         False, "Passage secret d'Hana (bas-quartier)"),
]

# Liaisons entre les 18 lieux : (numéro_a, numéro_b, distance_en_cartes, style) où style = "route" | "secret" | "acte4".
LIAISONS = [
	(1, 2,   "1 carte (ouest)",     "route"),
	(2, 15,  "1 petite carte",      "secret"),
	(1, 3,   "1 carte (sud)",       "route"),
	(3, 4,   "1 carte (sud)",       "route"),
	(2, 5,   "1 carte (nord)",      "route"),
	(5, 6,   "1 carte",             "route"),
	(6, 16,  "1 petite carte",      "secret"),
	(6, 7,   "1 carte (pont)",      "route"),
	(7, 13,  "1 carte (ouest)",     "route"),
	(7, 8,   "1 carte (est)",       "route"),
	(7, 18,  "Raccourci (Hana)",    "secret"),
	(18, 8,  "Accès canaux",        "secret"),
	(7, 9,   "1 carte (nord)",      "route"),
	(9, 17,  "1 petite carte",      "secret"),
	(9, 10,  "1 carte",             "route"),
	(10, 11, "1 carte (est)",       "route"),
	(10, 12, "1 carte (nord)",      "route"),
	(1, 14,  "Acte IV",             "acte4"),
]

# Dictionnaire rapide numéro -> tuple de lieu pour retrouver les coordonnées facilement.
PAR_ID = {lieu[0]: lieu for lieu in LIEUX}


# Charge une police lisible (Segoe UI sur Windows ou police pixel du projet) avec repli sûr.
def _police(taille: int, gras: bool = False) -> ImageFont.ImageFont:
	candidats = [                                                            # Liste ordonnée des polices testées.
		"C:/Windows/Fonts/segoeuib.ttf" if gras else "C:/Windows/Fonts/segoeui.ttf",
		"C:/Windows/Fonts/arialbd.ttf" if gras else "C:/Windows/Fonts/arial.ttf",
		str(f.RACINE / "assets" / "polices" / "PixelifySans.ttf"),
	]
	for chemin in candidats:                                                 # Essaie chaque fichier de police existant.
		try:
			return ImageFont.truetype(chemin, taille)                        # Charge la police à la taille demandée.
		except OSError:
			continue                                                         # Passe au candidat suivant si introuvable.
	return ImageFont.load_default()                                          # Repli minimal garanti par Pillow.


# Convertit une coordonnée normalisée (0..1) en pixels dans la zone de carte (à gauche de la légende).
def _pt(nx: float, ny: float, zone_l: int = 1120, zone_h: int = 980, ox: int = 30, oy: int = 96) -> tuple:
	return (int(ox + nx * zone_l), int(oy + ny * zone_h))                    # Retourne (x, y) en pixels entiers.


# Dessine un texte centré avec un halo ou contour discret pour rester lisible sur tout fond.
def _texte_contour(draw: ImageDraw.ImageDraw, pos: tuple, texte: str, police: ImageFont.ImageFont, couleur: tuple, contour: tuple, ancre: str = "mm") -> None:
	x, y = pos                                                               # Extrait la position cible.
	for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):                        # Dessine un léger contour de 1 px autour du texte.
		draw.text((x + dx, y + dy), texte, font=police, fill=contour, anchor=ancre)
	draw.text((x, y), texte, font=police, fill=couleur, anchor=ancre)        # Dessine le texte principal par-dessus.


# Dessine une flèche ou une ligne pointillée entre deux points (x1, y1) et (x2, y2).
def _ligne_pointillee(draw: ImageDraw.ImageDraw, p1: tuple, p2: tuple, couleur: tuple, epaisseur: int = 3, pas: int = 14) -> None:
	x1, y1 = p1                                                              # Point de départ.
	x2, y2 = p2                                                              # Point d'arrivée.
	dist = math.hypot(x2 - x1, y2 - y1)                                      # Longueur totale du segment.
	if dist < 1:                                                             # Évite la division par zéro.
		return
	nb = max(1, int(dist // pas))                                            # Nombre de tirets sur la longueur.
	for i in range(0, nb, 2):                                                # Alterne un tiret dessiné et un espace vide.
		t0 = i / nb                                                          # Début du tiret.
		t1 = min(1.0, (i + 1) / nb)                                          # Fin du tiret.
		sx = int(x1 + (x2 - x1) * t0)                                        # Coordonnée X de départ du tiret.
		sy = int(y1 + (y2 - y1) * t0)                                        # Coordonnée Y de départ du tiret.
		ex = int(x1 + (x2 - x1) * t1)                                        # Coordonnée X de fin du tiret.
		ey = int(y1 + (y2 - y1) * t1)                                        # Coordonnée Y de fin du tiret.
		draw.line((sx, sy, ex, ey), fill=couleur, width=epaisseur)           # Trace le tiret.


# Dessine une colonne de légende propre listant les 18 lieux à droite d'une image (x0..LARGEUR-20).
def _dessiner_legende_18(draw: ImageDraw.ImageDraw, x0: int, y0: int, fond_boite: tuple, bord: tuple, titre_col: tuple, texte_col: tuple, sous_col: tuple, gris_col: tuple) -> None:
	p_titre = _police(20, gras=True)                                         # Police du titre de légende.
	p_item = _police(14, gras=True)                                          # Police du nom de chaque lieu.
	p_sub = _police(12, gras=False)                                          # Police du détail et nombre de cartes.
	l_boite = LARGEUR - x0 - 20                                              # Largeur disponible pour le panneau de légende.
	draw.rounded_rectangle((x0, y0, x0 + l_boite, HAUTEUR - 20), radius=12, fill=fond_boite, outline=bord, width=2)
	draw.text((x0 + 16, y0 + 16), "Les 18 lieux du Chapitre 1 (Val d'Aube)", font=p_titre, fill=titre_col)
	draw.line((x0 + 16, y0 + 46, x0 + l_boite - 16, y0 + 46), fill=bord, width=1)
	y = y0 + 56                                                              # Position verticale de départ pour la liste.
	for num, nom, _, _, typ, cartes, decouvert, note in LIEUX:               # Parcourt les 18 lieux dans l'ordre officiel.
		coul_pastille = (110, 175, 95) if decouvert else gris_col            # Vert/couleur si découvert, gris sinon (règle 17/12).
		if typ == "secret":                                                  # Teinte dorée discrète pour les 4 petits lieux secrets.
			coul_pastille = (210, 170, 80) if decouvert else (145, 130, 105)
		elif typ == "evenement":                                             # Teinte rouge pour la Brèche Rouge (Acte IV).
			coul_pastille = (195, 75, 75)
		draw.ellipse((x0 + 16, y + 2, x0 + 38, y + 24), fill=coul_pastille, outline=bord, width=1)
		draw.text((x0 + 27, y + 13), str(num), font=p_sub, fill=(255, 255, 255), anchor="mm")
		coul_nom = texte_col if decouvert or typ in ("secret", "evenement") else gris_col
		draw.text((x0 + 46, y), f"{nom}", font=p_item, fill=coul_nom)       # Nom du lieu.
		draw.text((x0 + 46, y + 17), f"{cartes} · {note}", font=p_sub, fill=sous_col)
		y += 39                                                              # Espace vertical régulier entre deux lieux.
	# Encadré des règles validées tout en bas de la légende.
	draw.line((x0 + 16, y + 4, x0 + l_boite - 16, y + 4), fill=bord, width=1)
	draw.text((x0 + 16, y + 14), "Règles respectées :", font=p_item, fill=titre_col)
	regles = (
		"• Pas de carré jaune autour du village où l'on est (16/12)",
		"• Villages découverts en couleur, les autres en gris (17/12)",
		"• Valcreux = 84×64 cases (plan A 15/12) · Hautegarde = 2-3 cartes",
		"• Forêt calme à l'OUEST (gauche d'Aldren), Lisière N, Champs S",
	)
	ry = y + 36                                                              # Position de départ des 4 lignes de rappel.
	for ligne in regles:                                                     # Affiche chaque règle validée.
		draw.text((x0 + 16, ry), ligne, font=p_sub, fill=texte_col)
		ry += 18


# ------------------------------------------------------------------ PROPOSITION A : CARTE EN VRAIES TUILES DU JEU
def _generer_image_a() -> None:
	terrain = Image.open(LPC / "decors" / "Atlas" / "terrain_atlas.png").convert("RGBA")   # Planche officielle des sols et arbres.
	base = Image.open(LPC / "decors" / "Atlas" / "base_out_atlas.png").convert("RGBA")     # Planche des ponts et objets.
	heros = f.sprite_dossier(LPC / "personnages" / "hero1" / "standard" / "idle", rangee=2, taille=44)   # Sprite du héros.

	# Découpe des vraies tuiles de terrain (32x32) utilisées dans jeu/monde/terrain.gd.
	herbe = terrain.crop((22 * 32, 3 * 32, 23 * 32, 4 * 32))                 # Tuile d'herbe verte standard.
	herbe_var = terrain.crop((21 * 32, 5 * 32, 22 * 32, 6 * 32))             # Variante d'herbe parsemée.
	herbe_sombre = terrain.crop((22 * 32, 1 * 32, 23 * 32, 2 * 32))          # Herbe haute plus foncée (forêts/marais).
	terre = terrain.crop((16 * 32, 3 * 32, 17 * 32, 4 * 32))                 # Tuile de chemin en terre claire.
	eau = terrain.crop((7 * 32, 12 * 32, 8 * 32, 13 * 32))                   # Tuile d'eau bleue animable (EAU + (1,3)).
	roche = terrain.crop((27 * 32, 24 * 32, 28 * 32, 25 * 32))               # Tuile rocheuse pour les collines/carrière.

	# Découpe des vrais décors (arbres, sapins, pont, rochers) de terrain_atlas.png et base_out_atlas.png.
	chene = terrain.crop((929, 902, 929 + 95, 902 + 117)).resize((54, 66), Image.NEAREST)   # Grand chêne feuillu.
	sapin = terrain.crop((961, 5, 961 + 63, 5 + 147)).resize((38, 86), Image.NEAREST)       # Grand sapin sombre.
	rocher = terrain.crop((866, 753, 866 + 61, 753 + 43)).resize((46, 32), Image.NEAREST)   # Gros bloc rocheux.
	pont_centre = base.crop((17 * 32, 0, 18 * 32, 64)).resize((32, 48), Image.NEAREST)      # Morceau de pont en bois.
	maison = base.crop((0, 0, 64, 64)).resize((44, 44), Image.NEAREST)                      # Petite maison / toiture de secours.

	# Tente de charger une vraie maison du pack village si disponible pour enrichir Valcreux/Pierrelune.
	bat_chemin = LPC / "ville" / "atlas2_batiments" / "build_atlas.png"
	if bat_chemin.exists():                                                  # Vérifie que la planche de bâtiments existe.
		build = Image.open(bat_chemin).convert("RGBA")                       # Ouvre la planche des bâtiments du jeu.
		maison = build.crop((0, 0, 96, 96)).resize((56, 56), Image.NEAREST)  # Découpe une maison à toit coloré.

	toile = Image.new("RGBA", (LARGEUR, HAUTEUR), (18, 15, 26, 255))         # Fond sombre encadrant la carte en tuiles.
	rng = random.Random(42)                                                  # Graine fixe pour un rendu reproductible.

	# Remplit la zone carte (0..1150 x 80..1100) avec les vraies tuiles 32x32 du jeu.
	for ty in range(3, 35):                                                  # Lignes de tuiles sur toute la hauteur.
		for tx in range(1, 36):                                              # Colonnes de tuiles sur la largeur carte.
			tuile = herbe if rng.random() > 0.22 else herbe_var              # Choix naturel entre herbe et variante.
			if ty < 10:                                                      # Nord : zone montagneuse et carrière (Pierrelune).
				tuile = roche if (ty < 6 or tx > 24) else herbe_sombre       # Sol rocheux et herbe d'altitude.
			elif ty > 27 and 14 < tx < 25:                                   # Sud : Terres Basses et marais.
				tuile = herbe_sombre                                         # Herbe sombre des bas-fonds.
			toile.paste(tuile, (tx * 32, ty * 32))                           # Pose la tuile sur la toile.

	# Trace la grande rivière d'ouest en est (au niveau du Relais du Vieux Pont, ny ~ 0.48) + petit bras vers les Terres Basses.
	for tx in range(1, 36):                                                  # Traverse toute la largeur de la carte.
		ry = int(17 + math.sin(tx * 0.25) * 1.1)                             # Courbe douce de la rivière.
		toile.paste(eau, (tx * 32, ry * 32))                                 # Rangée haute de l'eau.
		toile.paste(eau, (tx * 32, (ry + 1) * 32))                           # Rangée basse de l'eau.
	for ty in range(24, 33):                                                 # Petit ruisseau vers les Terres Basses au sud.
		toile.paste(eau, (23 * 32, ty * 32))                                 # Ruisseau sud.

	# Trace les chemins en vraies tuiles de terre entre les principaux nœuds.
	for a_id, b_id, _, style in LIAISONS:                                    # Parcourt toutes les liaisons du chapitre 1.
		if style == "acte4":                                                 # La Brèche Rouge est un événement, pas un chemin.
			continue
		p1 = _pt(PAR_ID[a_id][2], PAR_ID[a_id][3])                           # Point de départ en pixels.
		p2 = _pt(PAR_ID[b_id][2], PAR_ID[b_id][3])                           # Point d'arrivée en pixels.
		etapes = max(4, int(math.hypot(p2[0] - p1[0], p2[1] - p1[1]) // 24)) # Pas de pose des tuiles de terre.
		for i in range(etapes + 1):                                          # Pose une tuile de terre tout le long du trajet.
			t = i / etapes                                                   # Avancement entre 0 et 1.
			cx = int((p1[0] + (p2[0] - p1[0]) * t) // 32) * 32               # Aligne sur la grille 32 px.
			cy = int((p1[1] + (p2[1] - p1[1]) * t) // 32) * 32               # Aligne sur la grille 32 px.
			toile.paste(terre, (cx, cy))                                     # Pose la tuile de chemin.

	# Pose les ponts en bois de base_out_atlas.png sur la rivière (Relais du Vieux Pont + petit pont de Valcreux).
	pont_relais = _pt(0.44, 0.49)                                            # Position du Vieux Pont sur la rivière.
	toile.alpha_composite(pont_centre, (pont_relais[0] - 16, pont_relais[1] - 24))
	toile.alpha_composite(pont_centre, (pont_relais[0] + 16, pont_relais[1] - 24))
	pont_val = _pt(0.65, 0.76)                                               # Petit pont à l'est/sud de Valcreux.
	toile.alpha_composite(pont_centre, (pont_val[0] - 16, pont_val[1] - 20))

	# Ajoute les forêts infranchissables (bords serrés) et denses marchables (Forêt calme, Vieille Route, bois de Gorn).
	massifs_bloques = [                                                      # Zones d'arbres très serrés (infranchissables).
		(60, 120, 180, 320), (880, 140, 1080, 340), (50, 740, 160, 990), (880, 720, 1090, 980),
	]
	for x0, y0, x1, y1 in massifs_bloques:                                   # Remplit chaque massif bloqué d'arbres serrés.
		for y in range(y0, y1, 34):                                          # Pas serré en Y.
			for x in range(x0, x1, 34):                                      # Pas serré en X.
				arbre = sapin if y < 520 else chene                          # Sapins au nord, chênes au sud.
				toile.alpha_composite(arbre, (x + rng.randint(-6, 6), y + rng.randint(-4, 4)))

	# Arbres espacés dans les forêts marchables (Forêt calme, Vieille Route, Camp de Gorn).
	zones_marchables = [(270, 720, 480, 860), (290, 520, 460, 680), (190, 350, 340, 470)]
	for x0, y0, x1, y1 in zones_marchables:                                  # Pose des arbres avec espace pour marcher.
		for _ in range(14):                                                  # 14 arbres par zone boisée marchable.
			ax = rng.randint(x0, x1)                                         # Coordonnée X aléatoire dans la zone.
			ay = rng.randint(y0, y1)                                         # Coordonnée Y aléatoire dans la zone.
			toile.alpha_composite(chene if ay > 560 else sapin, (ax, ay))    # Pose l'arbre.

	# Ajoute quelques rochers sur les collines et autour de la Carrière de Pierrelune.
	for rx, ry in ((460, 130), (540, 150), (380, 160), (760, 210), (310, 610), (490, 620)):
		toile.alpha_composite(rocher, (rx, ry))                              # Pose un rocher de colline.

	draw = ImageDraw.Draw(toile)                                             # Outil de dessin pour les bandeaux, repères et légendes.
	p_titre = _police(26, gras=True)                                         # Police du titre principal.
	p_sous = _police(15, gras=False)                                         # Police du sous-titre.
	p_nom = _police(14, gras=True)                                           # Police des noms de lieux sur la carte.
	p_petit = _police(12, gras=False)                                        # Police des précisions sur la carte.

	# Bandeau supérieur rappelant le style de la proposition A.
	draw.rounded_rectangle((20, 14, LARGEUR - 20, 78), radius=10, fill=(24, 20, 34, 240), outline=(218, 184, 103), width=2)
	draw.text((40, 26), "A · Plan « Carte de jeu » en vraies tuiles (herbe, chemins, rivière, forêts et rochers d'assets/)", font=p_titre, fill=(242, 204, 115))
	draw.text((40, 56), "Vue complète du Val d'Aube · Valcreux (84×64 cases) découvert en couleur (sans carré jaune) · Villages non découverts en gris", font=p_sous, fill=(220, 214, 200))

	# Encadre discrètement les repères géographiques autour de la Forêt calme (Lisière N, Champs S) et Forêts bloquées.
	_texte_contour(draw, _pt(0.34, 0.65), "Lisière nord", p_petit, (160, 240, 140), (12, 10, 16))
	_texte_contour(draw, _pt(0.34, 0.80), "Champs au sud", p_petit, (240, 220, 130), (12, 10, 16))
	_texte_contour(draw, (145, 220), "Forêt infranchissable", p_petit, (240, 140, 140), (12, 10, 16))
	_texte_contour(draw, (965, 240), "Forêt infranchissable", p_petit, (240, 140, 140), (12, 10, 16))
	_texte_contour(draw, _pt(0.34, 0.49), "Grande rivière + Vieux Pont", p_petit, (150, 215, 255), (12, 10, 16))

	# Dessine les 18 lieux (vignette en couleur si découvert, en niveaux de gris sinon ; sans carré jaune sur Valcreux).
	maison_grise = ImageOps.grayscale(maison).convert("RGBA")                # Version grise de la maison pour les lieux non découverts.
	for num, nom, nx, ny, typ, cartes, decouvert, _ in LIEUX:                # Parcourt chaque lieu.
		px, py = _pt(nx, ny)                                                 # Position du lieu sur la carte.
		if typ in ("village", "cite", "auberge"):                            # Affiche une miniature de bâtiment.
			spr = maison if decouvert else maison_grise                      # Couleur si découvert, gris sinon (règle 17/12).
			toile.alpha_composite(spr, (px - spr.width // 2, py - spr.height // 2 - 4))
		coul = (110, 200, 100) if decouvert else (130, 130, 140)             # Couleur du badge numéroté.
		if typ == "secret":                                                  # Badge doré pour les secrets.
			coul = (218, 178, 82) if decouvert else (140, 130, 110)
		elif typ == "evenement":                                             # Badge rouge pour la Brèche Rouge.
			coul = (205, 70, 70)
		draw.ellipse((px - 14, py - 14, px + 14, py + 14), fill=coul, outline=(255, 255, 255) if decouvert else (180, 180, 180), width=2)
		draw.text((px, py), str(num), font=p_nom, fill=(18, 15, 26) if decouvert else (240, 240, 240), anchor="mm")
		coul_txt = (255, 245, 210) if decouvert else (195, 195, 205)         # Texte vif si découvert, grisé sinon.
		_texte_contour(draw, (px, py + 23), f"{nom}", p_nom, coul_txt, (12, 10, 18))
		_texte_contour(draw, (px, py + 38), f"[{cartes}]", p_petit, (190, 225, 175) if decouvert else (165, 165, 175), (12, 10, 18))

	# Pose le sprite du héros à Valcreux sans carré jaune autour du village (règle du 16/12).
	vx, vy = _pt(PAR_ID[1][2], PAR_ID[1][3])                                 # Position de Valcreux.
	toile.alpha_composite(heros, (vx + 16, vy - 30))                         # Pose le héros à côté du point 1 sans cadre jaune.

	# Dessine la légende complète des 18 lieux dans la colonne de droite.
	_dessiner_legende_18(draw, 1170, 92, (20, 17, 29), (218, 184, 103), (242, 204, 115), (235, 230, 217), (179, 169, 194), (138, 138, 148))
	toile.convert("RGB").save(DOSSIER_DEST / "carte_A_tuiles.webp", quality=88)


# ------------------------------------------------------------------ PROPOSITION B : CARTE DU MONDE EN PARCHEMIN (TOUCHE M / TAB)
def _generer_image_b() -> None:
	toile = Image.new("RGBA", (LARGEUR, HAUTEUR), (34, 24, 16, 255))         # Fond bois sombre autour du parchemin.
	draw = ImageDraw.Draw(toile)                                             # Outil de dessin principal.
	rng = random.Random(1012)                                                # Graine fixe (10/12 : date du choix parchemin).

	# Bandeau supérieur rappelant l'accès en jeu (Touche M et onglet du menu Tab).
	p_titre = _police(26, gras=True)                                         # Police du titre principal.
	p_sous = _police(15, gras=False)                                         # Police du sous-titre.
	p_nom = _police(15, gras=True)                                           # Police des noms de lieux sur le parchemin.
	p_petit = _police(12, gras=False)                                        # Police des cartes et notes.

	draw.rounded_rectangle((20, 14, LARGEUR - 20, 78), radius=10, fill=(44, 30, 20), outline=(218, 184, 103), width=2)
	draw.text((40, 26), "B · Carte du monde en parchemin dessiné (Touche M & onglet du menu Tab)", font=p_titre, fill=(246, 214, 132))
	draw.text((40, 56), "Choix du 10/12 respecté · Valcreux découvert en couleur (sans carré jaune) · Villages non découverts en gris (17/12)", font=p_sous, fill=(230, 218, 195))

	# Feuille de parchemin principale à gauche (x 28..1148, y 92..1098).
	draw.rounded_rectangle((28, 92, 1148, HAUTEUR - 20), radius=18, fill=(232, 214, 174), outline=(138, 96, 52), width=4)
	draw.rounded_rectangle((40, 104, 1136, HAUTEUR - 32), radius=12, fill=(238, 222, 185), outline=(170, 128, 76), width=2)

	# Grain subtil et taches douces de parchemin vieilli.
	for _ in range(90):                                                      # Ajoute de légères taches d'âge sur le papier.
		tx = rng.randint(55, 1110)                                           # Position X aléatoire sur le parchemin.
		ty = rng.randint(120, HAUTEUR - 50)                                  # Position Y aléatoire.
		tr = rng.randint(12, 48)                                             # Rayon de la tache douce.
		draw.ellipse((tx - tr, ty - tr, tx + tr, ty + tr), fill=(226, 206, 164, 70))

	# Collines dessinées à l'encre sépia au nord (Carrière, Pierrelune, Mine) et autour de la Vieille Route.
	for cx, cy in ((340, 165), (490, 145), (670, 160), (770, 220), (260, 240), (310, 600), (470, 620)):
		draw.arc((cx - 42, cy - 20, cx + 42, cy + 36), start=190, end=350, fill=(135, 98, 60), width=3)
		draw.arc((cx - 28, cy - 12, cx + 28, cy + 28), start=200, end=340, fill=(155, 116, 76), width=2)

	# Rivière dessinée à l'encre bleu délavé traversant le Val d'Aube d'ouest en est + bras sud.
	pts_riv = [(48 + i * 36, int(555 + math.sin(i * 0.5) * 14)) for i in range(30)]
	draw.line(pts_riv, fill=(102, 148, 178), width=16)                       # Lit principal de la rivière.
	draw.line(pts_riv, fill=(76, 118, 148), width=3)                         # Bordure d'encre de la rivière.
	draw.line((760, 560, 790, 820, 765, 990), fill=(102, 148, 178), width=8) # Petit bras vers les Terres Basses.

	# Petits symboles d'arbres dessinés à l'encre pour les forêts (denses marchables vs infranchissables).
	def _arbre_encre(ax: int, ay: int, dense: bool) -> None:
		coul = (86, 108, 68) if dense else (122, 146, 92)                    # Vert sombre pour l'infranchissable, doux pour le marchable.
		draw.ellipse((ax - 11, ay - 16, ax + 11, ay + 4), fill=coul, outline=(74, 54, 34), width=1)
		draw.line((ax, ay + 4, ax, ay + 12), fill=(88, 62, 38), width=2)     # Tronc dessiné à la plume.

	for x0, y0, x1, y1 in ((70, 140, 210, 320), (880, 160, 1080, 350), (70, 740, 180, 990), (890, 730, 1090, 980)):
		for yy in range(y0, y1, 24):                                         # Massifs infranchissables serrés.
			for xx in range(x0, x1, 24):
				_arbre_encre(xx + rng.randint(-4, 4), yy + rng.randint(-3, 3), dense=True)
	for x0, y0, x1, y1 in ((280, 710, 480, 840), (295, 530, 465, 670), (200, 360, 330, 470)):
		for _ in range(12):                                                  # Forêts denses marchables (sentiers visibles).
			_arbre_encre(rng.randint(x0, x1), rng.randint(y0, y1), dense=False)

	# Chemins en pointillés sépia (routes) ou dorés (secrets) reliant les 18 lieux.
	for a_id, b_id, _, style in LIAISONS:                                    # Parcourt toutes les liaisons.
		p1 = _pt(PAR_ID[a_id][2], PAR_ID[a_id][3], zone_l=1020, zone_h=920, ox=55, oy=120)
		p2 = _pt(PAR_ID[b_id][2], PAR_ID[b_id][3], zone_l=1020, zone_h=920, ox=55, oy=120)
		coul = (112, 74, 42) if style == "route" else ((168, 126, 44) if style == "secret" else (175, 54, 54))
		_ligne_pointillee(draw, p1, p2, coul, epaisseur=4 if style == "route" else 3, pas=14)

	# Repères géographiques sur le parchemin.
	draw.text(_pt(0.34, 0.64, 1020, 920, 55, 120), "Lisière (nord)", font=p_petit, fill=(78, 98, 52), anchor="mm")
	draw.text(_pt(0.34, 0.80, 1020, 920, 55, 120), "Champs (sud)", font=p_petit, fill=(128, 98, 42), anchor="mm")
	draw.text((140, 230), "Forêt infranchissable", font=p_petit, fill=(92, 62, 42), anchor="mm")
	draw.text((985, 250), "Forêt infranchissable", font=p_petit, fill=(92, 62, 42), anchor="mm")

	# Dessine les 18 lieux sur le parchemin : découverts en couleur, non découverts en gris (17/12), sans carré jaune (16/12).
	for num, nom, nx, ny, typ, cartes, decouvert, _ in LIEUX:                # Parcourt les 18 lieux.
		px, py = _pt(nx, ny, zone_l=1020, zone_h=920, ox=55, oy=120)         # Position sur le parchemin.
		if decouvert:                                                        # Couleurs chaudes pour les lieux déjà visités.
			fond = (196, 122, 68) if typ in ("village", "cite", "auberge") else ((98, 152, 86) if typ in ("foret", "route", "marais") else (216, 174, 76))
			bord = (88, 52, 24)
			coul_txt = (54, 34, 18)
		else:                                                                # Gris / sépia pâle pour les lieux pas encore découverts.
			fond = (176, 172, 164) if typ != "evenement" else (196, 92, 92)
			bord = (110, 106, 98)
			coul_txt = (112, 108, 100) if typ != "evenement" else (148, 42, 42)
		r = 17 if typ in ("village", "cite") else 14                         # Pastille un peu plus grande pour les villages/cités.
		draw.ellipse((px - r, py - r, px + r, py + r), fill=fond, outline=bord, width=2)
		draw.text((px, py), str(num), font=p_petit, fill=(255, 250, 240), anchor="mm")
		draw.text((px, py + r + 11), nom, font=p_nom, fill=coul_txt, anchor="mm")
		draw.text((px, py + r + 26), f"[{cartes}]", font=p_petit, fill=coul_txt, anchor="mm")

	# Petite boussole dessinée en haut à gauche du parchemin.
	bx, by = 105, 168                                                        # Centre de la rose des vents.
	draw.ellipse((bx - 30, by - 30, bx + 30, by + 30), outline=(120, 84, 48), width=2)
	draw.polygon([(bx, by - 26), (bx - 6, by), (bx + 6, by)], fill=(142, 56, 42))
	draw.polygon([(bx, by + 26), (bx - 6, by), (bx + 6, by)], fill=(158, 134, 102))
	draw.text((bx, by - 39), "N", font=p_nom, fill=(92, 58, 28), anchor="mm")
	draw.text((bx - 40, by), "O", font=p_petit, fill=(92, 58, 28), anchor="mm")
	draw.text((bx + 40, by), "E", font=p_petit, fill=(92, 58, 28), anchor="mm")
	draw.text((bx, by + 40), "S", font=p_petit, fill=(92, 58, 28), anchor="mm")

	# Légende complète des 18 lieux à droite sur fond sombre lisible.
	_dessiner_legende_18(draw, 1170, 92, (42, 29, 19), (218, 184, 103), (246, 214, 132), (240, 232, 214), (196, 182, 156), (156, 152, 145))
	toile.convert("RGB").save(DOSSIER_DEST / "carte_B_parchemin.webp", quality=88)


# ------------------------------------------------------------------ PROPOSITION C : SCHÉMA DES LIAISONS ET DISTANCES
def _generer_image_c() -> None:
	toile = Image.new("RGBA", (LARGEUR, HAUTEUR), (18, 15, 26, 255))         # Fond sombre Odyssey (StyleMenu.NOIR).
	draw = ImageDraw.Draw(toile)                                             # Outil de dessin pour le graphe.

	p_titre = _police(26, gras=True)                                         # Police du titre principal.
	p_sous = _police(15, gras=False)                                         # Police du sous-titre.
	p_nom = _police(14, gras=True)                                           # Police des noms de nœuds.
	p_petit = _police(12, gras=False)                                        # Police des distances et détails.

	# Bandeau supérieur explicatif.
	draw.rounded_rectangle((20, 14, LARGEUR - 20, 78), radius=10, fill=(28, 23, 38), outline=(218, 184, 103), width=2)
	draw.text((40, 26), "C · Schéma clair des liaisons et distances (nombre de cartes à traverser)", font=p_titre, fill=(242, 204, 115))
	draw.text((40, 56), "Chaque nœud indique le nombre de cartes du lieu · Chaque lien indique la distance · Repères : rivière, ponts, Lisière N, Champs S", font=p_sous, fill=(210, 202, 224))

	# Zone de graphe à gauche (x 28..1148, y 92..1098).
	draw.rounded_rectangle((28, 92, 1148, HAUTEUR - 20), radius=12, fill=(23, 19, 32), outline=(61, 51, 80), width=2)

	# Bande horizontale matérialisant la grande rivière au milieu du Val d'Aube (entre Vieille Route et Hautegarde).
	ry = _pt(0.5, 0.46, 1020, 920, 65, 115)[1]                               # Hauteur de la rivière sur le graphe.
	draw.rectangle((36, ry - 12, 1140, ry + 12), fill=(32, 64, 96, 140))     # Bande bleue translucide.
	draw.text((120, ry), "≈ Grande Rivière (Vieux Pont) ≈", font=p_petit, fill=(140, 210, 255), anchor="mm")

	# Trace d'abord toutes les liaisons avec l'étiquette de distance au milieu du segment.
	for a_id, b_id, dist_txt, style in LIAISONS:                             # Parcourt les 18 liaisons.
		p1 = _pt(PAR_ID[a_id][2], PAR_ID[a_id][3], 1020, 920, 65, 115)       # Centre du nœud A.
		p2 = _pt(PAR_ID[b_id][2], PAR_ID[b_id][3], 1020, 920, 65, 115)       # Centre du nœud B.
		if style == "route":                                                 # Route principale en trait plein doré.
			draw.line((p1[0], p1[1], p2[0], p2[1]), fill=(218, 184, 103), width=4)
		elif style == "secret":                                              # Passage secret en pointillés verts/dorés.
			_ligne_pointillee(draw, p1, p2, (158, 232, 140), epaisseur=3, pas=10)
		else:                                                                # Événement Acte IV en rouge pointillé.
			_ligne_pointillee(draw, p1, p2, (232, 105, 105), epaisseur=3, pas=10)
		mx, my = (p1[0] + p2[0]) // 2, (p1[1] + p2[1]) // 2                  # Milieu du lien pour poser la pastille de distance.
		draw.rounded_rectangle((mx - 48, my - 11, mx + 48, my + 11), radius=6, fill=(18, 15, 26), outline=(88, 74, 116), width=1)
		draw.text((mx, my), dist_txt, font=p_petit, fill=(235, 230, 217), anchor="mm")

	# Dessine les 18 nœuds en boîtes lisibles (découverts en couleur, non découverts en gris, secrets en doré).
	for num, nom, nx, ny, typ, cartes, decouvert, _ in LIEUX:                # Parcourt les 18 lieux.
		px, py = _pt(nx, ny, 1020, 920, 65, 115)                             # Position du nœud.
		if typ == "secret":                                                  # Style des 4 lieux secrets.
			fond, bord, txt_c = (44, 38, 24), (218, 184, 103), (242, 216, 136)
		elif typ == "evenement":                                             # Style de la Brèche Rouge.
			fond, bord, txt_c = (54, 22, 26), (220, 90, 90), (255, 185, 185)
		elif decouvert:                                                      # Lieu découvert en couleur.
			fond, bord, txt_c = (32, 48, 36), (132, 210, 118), (235, 245, 230)
		else:                                                                # Lieu non découvert en gris (règle 17/12).
			fond, bord, txt_c = (44, 44, 50), (130, 130, 140), (190, 190, 200)
		bw = 104 if len(nom) > 16 else 92                                    # Demi-largeur adaptée au nom du lieu.
		draw.rounded_rectangle((px - bw, py - 22, px + bw, py + 22), radius=8, fill=fond, outline=bord, width=2)
		draw.text((px, py - 8), f"{num}. {nom}", font=p_nom, fill=txt_c, anchor="mm")
		draw.text((px, py + 10), cartes, font=p_petit, fill=(210, 204, 220) if decouvert else (155, 155, 165), anchor="mm")

	# Encadré récapitulatif des distances depuis Valcreux (en bas à gauche du graphe).
	draw.rounded_rectangle((44, 880, 395, 1082), radius=10, fill=(28, 23, 38), outline=(218, 184, 103), width=2)
	draw.text((60, 894), "Distances depuis Valcreux (en cartes) :", font=p_nom, fill=(242, 204, 115))
	distances = (
		"• Forêt calme (ouest, chez Aldren) : 1 carte",
		"• Terres Basses → Crypte : 1 → 2 cartes",
		"• Relais du Vieux Pont : 3 cartes",
		"• Hautegarde (2-3 cartes) : 4 cartes",
		"• Camp de Gorn / Puits aux Rats : 5 cartes",
		"• Pierrelune → Carrière : 6 → 7 cartes",
	)
	dy = 920                                                                 # Position verticale de la première ligne.
	for ligne in distances:                                                  # Affiche chaque distance clé.
		draw.text((60, dy), ligne, font=p_petit, fill=(235, 230, 217))
		dy += 24

	# Légende complète des 18 lieux dans la colonne de droite.
	_dessiner_legende_18(draw, 1170, 92, (28, 23, 38), (218, 184, 103), (242, 204, 115), (235, 230, 217), (179, 169, 194), (138, 138, 148))
	toile.convert("RGB").save(DOSSIER_DEST / "carte_C_liaisons.webp", quality=88)


# Génère les 3 grandes images (1600 px de large) dans outils/choix_site/images/carte_ch1/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier de destination s'il n'existe pas.
	_generer_image_a()                                                       # Fabrique le plan A en vraies tuiles du jeu.
	_generer_image_b()                                                       # Fabrique le plan B en parchemin dessiné.
	_generer_image_c()                                                       # Fabrique le schéma C des liaisons et distances.


# Construit le bloc HTML d'une grande image libre (zoomable comme dans valcreux_plan).
def _vue_grande(fichier: str, legende: str) -> str:
	return (                                                                 # Affiche l'image 1600 px en pleine largeur lisible.
		f'<div style="max-width:1240px">'
		f'<img src="images/carte_ch1/{fichier}" alt="{legende}" loading="lazy" '
		f'style="display:block;width:100%;border-radius:8px;border:2px solid #dab867">'
		f'<p style="margin:8px 0 0;font-size:14px;color:#b8ab8c">{legende}</p></div>'
	)


# Renvoie la page « La carte complète du chapitre 1 » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	libre = lambda *a: dict(p(*a), libre=True)                               # Permet l'affichage grand format sans cadre 960x540.
	return [{                                                                # Page unique avec les trois propositions A, B, C.
		"id": "carte_ch1",                                                   # Clé unique demandée pour la page.
		"nom": "La carte complète du chapitre 1",                            # Nom court dans le menu du site.
		"titre": "La carte complète du chapitre 1 (Val d'Aube)",             # Grand titre affiché en haut de la page.
		"intro": (                                                           # Rappel des 18 lieux et des choix déjà validés.
			"Vue d'ensemble des 18 lieux du Chapitre 1 (d'après bible/ch1_lieux.md) : chemins, routes, "
			"forêts denses marchables et massifs infranchissables, rivières, ponts, collines, et nombre de cartes "
			"(Valcreux en 84×64 cases, Hautegarde en 2-3 cartes). "
			"Choix déjà faits respectés : carte du monde en parchemin (10/12, touche M et onglet Tab), "
			"pas de carré jaune autour du village actuel (16/12), villages découverts en couleur et les autres en gris (17/12)."
		),
		"choisir": [                                                         # Les trois propositions A, B, C.
			libre(
				"A",
				"Plan « carte de jeu » en vraies tuiles du jeu (herbe, chemins, arbres d'assets/)",
				"Ce qui est bien : montre concrètement l'aspect du Val d'Aube avec les vraies tuiles de terrain, "
				"rivière, ponts et forêts du jeu. Ce qui est moins bien : moins dans l'esprit « carte papier » du menu M/Tab.",
				_vue_grande("carte_A_tuiles.webp", "Proposition A (1600×1120) : plan complet du Val d'Aube en vraies tuiles du jeu."),
			),
			libre(
				"B",
				"Carte du monde en parchemin dessiné (touche M et onglet du menu Tab)",
				"Ce qui est bien : respecte directement le choix du 10/12 (parchemin), distingue clairement les lieux "
				"découverts en couleur des lieux non découverts en gris (17/12), sans carré jaune (16/12). "
				"Ce qui est moins bien : donne moins de repères exacts sur le nombre de cartes à traverser.",
				_vue_grande("carte_B_parchemin.webp", "Proposition B (1600×1120) : carte du monde en parchemin avec les 18 lieux."),
			),
			libre(
				"C",
				"Schéma clair des liaisons avec les distances (nombre de cartes à traverser)",
				"Ce qui est bien : lecture immédiate des 18 lieux, des distances exactes en cartes et des raccourcis "
				"(Aldren à l'ouest, Lisière au nord, Champs au sud, Raccourci des Lavoirs). "
				"Ce qui est moins bien : plus schématique pour l'affichage en jeu (idéal en complément de B).",
				_vue_grande("carte_C_liaisons.webp", "Proposition C (1600×1120) : graphe des liaisons et distances du Val d'Aube."),
			),
		],
	}]
