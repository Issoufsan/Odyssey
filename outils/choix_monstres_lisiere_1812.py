# choix_monstres_lisiere_1812.py : maquettes du 18/12 pour « Monstres de la Lisière et des champs » (propositions A, B, C).

import glob                                                                  # Pour assembler les calques du héros depuis assets/.
import random                                                                # Pour semer l'herbe et les fleurs de la carte de façon stable.
from PIL import Image, ImageDraw, ImageEnhance                             # Pour découper, teinter et assembler les vrais sprites du jeu.
import fabriquer_choix as f                                                  # Couleurs, chemins et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "monstres_lisiere"                                 # Dossier cible des images générées pour cette page.
MONSTRES = f.LPC / "monstres"                                                # Dossier racine des planches de monstres LPC.

# Liste ordonnée des 7 monstres de la section 1 de bible/ch1_bestiaire.md (nom, niveau, proposé par Claude ou non).
FICHES_SECTION_1 = [
	("1. Gelée verte", "Nv 1 · Plante", False),                              # Monstre existant dans donnees_monstres.gd (slime).
	("2. Esprit des bois", "Nv 1 · proposé par Claude", True),               # Monstre proposé par Claude dans la bible.
	("3. Chauve-souris", "Nv 2 · Ombre", False),                             # Monstre existant dans donnees_monstres.gd.
	("4. Raton voleur", "Nv 2 · proposé par Claude", True),                  # Monstre proposé par Claude dans la bible.
	("5. Araignée", "Nv 3 · Plante", False),                                 # Monstre existant dans donnees_monstres.gd (araignee).
	("6. Loup", "Nv 3 · Ombre", False),                                      # Monstre existant dans donnees_monstres.gd.
	("7. Sanglier", "Nv 4 · Terre", False),                                  # Monstre existant dans donnees_monstres.gd.
]


# Découpe un rectangle précis (x, y, largeur, hauteur) dans une planche LPC.
def _decouper(planche: Image.Image, x: int, y: int, l: int, h: int) -> Image.Image:
	return planche.crop((x, y, x + l, y + h))                                # Extrait la vignette demandée sans modifier la planche.


# Assemble le sprite du héros (face ou droite) à partir de ses vrais calques LPC.
def _sprite_heros(rangee: int) -> Image.Image:
	calques = sorted(glob.glob(str(f.LPC / "personnages" / "hero1" / "standard" / "idle" / "*.png")))   # Liste tous les calques du héros.
	img = Image.open(calques[0]).convert("RGBA")                             # Ouvre le premier calque (corps de base).
	for c in calques[1:]:                                                    # Parcourt les calques suivants (cheveux, habits, etc.).
		img.alpha_composite(Image.open(c).convert("RGBA"))                   # Superpose chaque calque proprement.
	return _decouper(img, 0, rangee * 64, 64, 64)                            # Découpe la première pose de la rangée choisie.


# Fabrique un fond de forêt dense et fleurie (480 x 540) avec les vraies plantes du jeu (règle : carte jamais vide).
def _fond_carte_lisiere() -> Image.Image:
	terrain = Image.open(f.LPC / "decors" / "Atlas" / "terrain_atlas.png").convert("RGBA")   # Planche principale des arbres et sols.
	fleurs = Image.open(f.LPC / "decors" / "fleurs" / "fleurs_couleurs.png").convert("RGBA") # Planche des fleurs colorées.
	herbes = Image.open(f.LPC / "nature" / "fleurs_plantes_champignons" / "herbes_hautes_odyssey.png").convert("RGBA")   # Planche des herbes hautes.
	sol = Image.new("RGBA", (480, 540), (76, 118, 56, 255))                  # Base d'herbe verte de la Lisière.
	tuile_herbe = _decouper(terrain, 0, 160, 32, 32)                         # Tuile d'herbe texturée tirée de terrain_atlas.png.
	for y in range(0, 540, 32):                                              # Parcourt la hauteur par pas de 32 px.
		for x in range(0, 480, 32):                                          # Parcourt la largeur par pas de 32 px.
			sol.alpha_composite(tuile_herbe, (x, y))                         # Pose la tuile d'herbe pour un sol naturel.
	elements = [                                                             # Petits éléments végétaux pour garnir toute la carte.
		_decouper(fleurs, 0, 0, 32, 32),                                     # Touffe de fleurs rouges.
		_decouper(fleurs, 0, 32, 32, 32),                                    # Touffe de fleurs jaunes.
		_decouper(fleurs, 0, 64, 32, 32),                                    # Touffe de fleurs bleues.
		_decouper(herbes, 0, 0, 32, 24),                                     # Herbe haute variante 1.
		_decouper(herbes, 32, 0, 32, 24),                                    # Herbe haute variante 2.
		_decouper(terrain, 866, 898, 28, 28),                                # Champignon brun des sous-bois.
	]
	hasard = random.Random(1812)                                             # Graine fixe pour garder toujours le même décor.
	for _ in range(55):                                                      # Sème 55 touffes de fleurs, herbes et champignons.
		el = hasard.choice(elements)                                         # Choisit une plante au hasard.
		sol.alpha_composite(el, (hasard.randint(0, 448), hasard.randint(48, 508)))   # La pose sur la carte.
	chene = _decouper(terrain, 929, 902, 95, 117)                            # Grand chêne feuillu du chapitre 1.
	buisson = _decouper(terrain, 769, 384, 94, 80)                           # Large buisson dense.
	sol.alpha_composite(chene, (-18, 42))                                    # Chêne en bordure haute gauche.
	sol.alpha_composite(chene, (395, 38))                                    # Chêne en bordure haute droite.
	sol.alpha_composite(buisson, (382, 442))                                 # Buisson dense en bas à droite.
	sol.alpha_composite(buisson, (-12, 448))                                 # Buisson dense en bas à gauche.
	return sol                                                               # Renvoie le fond de carte garni.


# Fabrique un fond de combat propre (480 x 540) à partir de la vraie capture prairie_pokemon.png.
def _fond_combat_prairie() -> Image.Image:
	capture = f.RACINE / "captures" / "combats" / "prairie_pokemon.png"      # Chemin vers la vraie capture de combat du jeu.
	if not capture.exists():                                                 # Secours si la capture n'est pas présente.
		return Image.new("RGBA", (480, 540), (62, 102, 54, 255))             # Renvoie un fond vert simple.
	fond = Image.open(capture).convert("RGBA").resize((640, 360), Image.NEAREST)   # Ouvre et ramène en 640 x 360 net.
	bout = fond.crop((250, 210, 362, 338))                                   # Prélève un morceau d'herbe vierge sans personnage.
	for y in range(137, 360, bout.height):                                   # Recouvre toute la zone d'herbe...
		for x in range(0, 640, bout.width):                                  # ... sur toute la largeur...
			fond.paste(bout, (x, y))                                         # ... pour effacer les anciens combattants.
	fond.paste(fond.crop((0, 0, 320, 137)).transpose(Image.FLIP_LEFT_RIGHT), (320, 0))   # Symétrise le ciel et les collines.
	return fond.crop((80, 0, 560, 360)).resize((480, 540), Image.NEAREST)    # Recadre au centre et adapte en 480 x 540.


# Dessine une ombre ovale douce sous un sprite.
def _poser_avec_ombre(fond: Image.Image, spr: Image.Image, cx: int, cy: int, echelle: float = 1.0, ombre_opacite: int = 110) -> None:
	l = max(1, int(round(spr.width * echelle)))                              # Calcule la largeur finale du sprite.
	h = max(1, int(round(spr.height * echelle)))                             # Calcule la hauteur finale du sprite.
	img = spr.resize((l, h), Image.NEAREST) if echelle != 1.0 else spr       # Redimensionne en pixels nets (NEAREST).
	ombre = Image.new("RGBA", (l, h), (0, 0, 0, 0))                          # Calque temporaire pour l'ombre portée.
	dessin = ImageDraw.Draw(ombre)                                           # Outil de dessin sur le calque d'ombre.
	rx = max(10, int(l * 0.34))                                              # Demi-largeur de l'ellipse d'ombre.
	ry = max(4, int(h * 0.11))                                               # Demi-hauteur de l'ellipse d'ombre.
	dessin.ellipse((l // 2 - rx, h - ry * 2 - 2, l // 2 + rx, h - 2), fill=(10, 8, 16, ombre_opacite))   # Trace l'ombre au sol.
	fond.alpha_composite(ombre, (cx - l // 2, cy - h // 2))                  # Pose l'ombre sur le fond.
	fond.alpha_composite(img, (cx - l // 2, cy - h // 2))                    # Pose le sprite par-dessus l'ombre.


# Applique une teinte légère sur un sprite sans toucher à sa transparence.
def _teinter(spr: Image.Image, r_mul: float, g_mul: float, b_mul: float, contraste: float = 1.0) -> Image.Image:
	img = spr.convert("RGBA")                                                # Copie en RGBA.
	r, g, b, a = img.split()                                                 # Sépare les canaux rouge, vert, bleu et alpha.
	r = r.point(lambda v: min(255, int(v * r_mul)))                          # Ajuste le canal rouge.
	g = g.point(lambda v: min(255, int(v * g_mul)))                          # Ajuste le canal vert.
	b = b.point(lambda v: min(255, int(v * b_mul)))                          # Ajuste le canal bleu.
	sortie = Image.merge("RGBA", (r, g, b, a))                               # Recompose l'image avec son alpha d'origine.
	if contraste != 1.0:                                                     # Si un renforcement de contraste est demandé...
		sortie = ImageEnhance.Contrast(sortie).enhance(contraste)          # ... applique le contraste demandé.
	return sortie                                                            # Renvoie le sprite teinté.


# Charge les 7 paires de sprites (carte, combat) selon la proposition choisie ("A", "B" ou "C").
def _charger_sprites(style: str) -> list:
	slime_p = Image.open(MONSTRES / "monstres_lpc" / "slime.png").convert("RGBA")       # Planche officielle du slime (64x64).
	ghost_p = Image.open(MONSTRES / "monstres_lpc" / "ghost.png").convert("RGBA")       # Planche de l'esprit blanc (64x64).
	bat_p = Image.open(MONSTRES / "monstres_lpc" / "bat.png").convert("RGBA")           # Planche officielle de la chauve-souris (64x64).
	fox_p = Image.open(MONSTRES / "betes_sauvages" / "lpc_animals_2022_v1.1" / "lpc animals 2022 v1.1" / "combined creature spritesheets" / "fox 64x64.png").convert("RGBA")   # Planche renard/raton (64x64).
	rat_p = Image.open(MONSTRES / "betes_sauvages" / "lpc_animals_2022_v1.1" / "lpc animals 2022 v1.1" / "combined creature spritesheets" / "giant rat 80x64 (Sevarihk).png").convert("RGBA")   # Planche gros rat chapardeur (80x64).
	mush_p = Image.open(MONSTRES / "betes_sauvages" / "lpc_animals_2022_v1.1" / "lpc animals 2022 v1.1" / "combined creature spritesheets" / "mushroom man 32x32 (Sevarihk).png").convert("RGBA")   # Planche lutin champignon (32x32).
	spi1_p = Image.open(MONSTRES / "araignees" / "spider01.png").convert("RGBA")        # Planche officielle de l'araignée (64x64).
	spi2_p = Image.open(MONSTRES / "araignees" / "spider02.png").convert("RGBA")        # Planche variante de l'araignée (64x64).
	wolf6_p = Image.open(MONSTRES / "loups" / "wolfsheet6_0.png").convert("RGBA")       # Planche officielle du loup (donnees_monstres.gd).
	wolf1_p = Image.open(MONSTRES / "loups" / "wolfsheet1_0.png").convert("RGBA")       # Planche variante pelage loup gris-brun.
	boar_s = Image.open(MONSTRES / "sanglier" / "Boar" / "Boar Stand.png").convert("RGBA")   # Planche officielle du sanglier debout.
	boar_a = Image.open(MONSTRES / "sanglier" / "Boar" / "Boar Attack.png").convert("RGBA")  # Planche officielle du sanglier en attaque.
	boar_w = Image.open(MONSTRES / "sanglier" / "Boar" / "Boar Walk.png").convert("RGBA")    # Planche officielle du sanglier en marche.

	if style == "A":                                                         # Proposition A : sprites fidèles à donnees_monstres.gd.
		return [
			(_decouper(slime_p, 0, 128, 64, 64), _decouper(slime_p, 256, 64, 64, 64)),     # Gelée : bas repos / gauche attaque.
			(_decouper(ghost_p, 0, 128, 64, 64), _decouper(ghost_p, 192, 64, 64, 64)),     # Esprit (proposé par Claude) : esprit blanc.
			(_decouper(bat_p, 64, 128, 64, 64), _decouper(bat_p, 320, 64, 64, 64)),        # Chauve-souris : bas vol / gauche attaque.
			(_teinter(_decouper(fox_p, 0, 128, 64, 64), 0.72, 0.70, 0.68), _teinter(_decouper(fox_p, 64, 64, 64, 64), 0.72, 0.70, 0.68)),   # Raton voleur (proposé par Claude) : pelage gris-brun.
			(_decouper(spi1_p, 256, 128, 64, 64), _decouper(spi1_p, 128, 64, 64, 64)),     # Araignée : bas attente / gauche attaque.
			(_decouper(wolf6_p, 0, 192, 32, 64), _decouper(wolf6_p, 320, 288, 64, 32)),    # Loup : face debout / gauche marche.
			(_decouper(boar_s, 128, 0, 64, 64), _decouper(boar_a, 128, 64, 64, 64)),       # Sanglier : bas debout / gauche attaque.
		]
	if style == "B":                                                         # Proposition B : poses vives, contraste et teintes marquées.
		return [
			(_teinter(_decouper(slime_p, 128, 128, 64, 64), 0.85, 1.20, 0.85, 1.25), _teinter(_decouper(slime_p, 320, 64, 64, 64), 0.85, 1.20, 0.85, 1.25)),   # Gelée vert vif.
			(_teinter(_decouper(ghost_p, 64, 128, 64, 64), 0.85, 1.15, 0.95, 1.20), _teinter(_decouper(ghost_p, 256, 64, 64, 64), 0.85, 1.15, 0.95, 1.20)),   # Esprit pâle luisant.
			(_teinter(_decouper(bat_p, 192, 128, 64, 64), 1.05, 0.90, 1.15, 1.20), _teinter(_decouper(bat_p, 384, 64, 64, 64), 1.05, 0.90, 1.15, 1.20)),      # Chauve-souris contrastée.
			(_teinter(_decouper(fox_p, 64, 128, 64, 64), 0.62, 0.58, 0.56, 1.25), _teinter(_decouper(fox_p, 192, 64, 64, 64), 0.62, 0.58, 0.56, 1.25)),       # Raton voleur sombre.
			(_teinter(_decouper(spi1_p, 320, 128, 64, 64), 1.10, 0.95, 0.95, 1.25), _teinter(_decouper(spi1_p, 192, 64, 64, 64), 1.10, 0.95, 0.95, 1.25)),    # Araignée marquée.
			(_teinter(_decouper(wolf6_p, 32, 192, 32, 64), 0.92, 0.92, 1.05, 1.20), _teinter(_decouper(wolf6_p, 448, 352, 64, 32), 0.92, 0.92, 1.05, 1.20)),  # Loup gueule ouverte.
			(_teinter(_decouper(boar_w, 64, 128, 64, 64), 1.12, 0.95, 0.85, 1.25), _teinter(_decouper(boar_a, 192, 64, 64, 64), 1.12, 0.95, 0.85, 1.25)),     # Sanglier en charge.
		]
	return [                                                                 # Proposition C : variantes alternatives LPC à mélanger.
		(_decouper(slime_p, 192, 128, 64, 64), _decouper(slime_p, 320, 64, 64, 64)),       # Gelée bondissante.
		(_decouper(mush_p, 0, 64, 32, 32).resize((52, 52), Image.NEAREST), _decouper(mush_p, 64, 32, 32, 32).resize((56, 56), Image.NEAREST)),   # Esprit des bois en lutin champignon.
		(_decouper(bat_p, 128, 128, 64, 64), _decouper(bat_p, 384, 64, 64, 64)),           # Chauve-souris ailes déployées.
		(_decouper(rat_p, 0, 128, 80, 64), _decouper(rat_p, 160, 64, 80, 64)),             # Raton voleur en gros rongeur chapardeur.
		(_decouper(spi2_p, 256, 128, 64, 64), _decouper(spi2_p, 128, 64, 64, 64)),         # Araignée variante spider02.
		(_decouper(wolf1_p, 0, 192, 32, 64), _decouper(wolf1_p, 320, 288, 64, 32)),        # Loup pelage gris-brun wolfsheet1_0.
		(_decouper(boar_w, 0, 128, 64, 64), _decouper(boar_w, 128, 64, 64, 64)),           # Sanglier en marche.
	]


# Génère les 3 images composées (960 x 540) dans images/monstres_lisiere/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	fond_carte = _fond_carte_lisiere()                                       # Prépare le fond commun de carte (Lisière / Valcreux).
	fond_combat = _fond_combat_prairie()                                     # Prépare le fond commun de combat (herbe).
	heros_carte = _sprite_heros(2)                                           # Héros vu de face pour l'échelle sur la carte.
	heros_combat = _sprite_heros(3)                                          # Héros tourné à droite pour l'échelle en combat.
	pos_carte = [(140, 190), (265, 190), (390, 190), (110, 315), (245, 315), (380, 315), (245, 435)]   # 7 positions espacées sur la carte.
	pos_combat = [(175, 175), (305, 175), (415, 175), (175, 295), (310, 295), (415, 295), (295, 425)]  # 7 positions espacées en combat.

	for lettre in ("A", "B", "C"):                                           # Génère une image complète par proposition.
		scene = Image.new("RGBA", (960, 540), (18, 15, 26, 255))             # Crée la toile 960 x 540.
		scene.paste(fond_carte, (0, 0))                                      # Pose la carte à gauche (0..480).
		scene.paste(fond_combat, (480, 0))                                   # Pose le combat à droite (480..960).
		draw = ImageDraw.Draw(scene)                                         # Outil pour tracer la séparation centrale.
		draw.rectangle((477, 0, 483, 540), fill=(18, 15, 26, 255))           # Barre verticale sombre séparant carte et combat.
		draw.rectangle((479, 0, 481, 540), fill=(217, 180, 92, 255))         # Liseré doré central.

		_poser_avec_ombre(scene, heros_carte, 60, 118, 1.0, 110)             # Héros témoin en haut à gauche sur la carte.
		_poser_avec_ombre(scene, heros_combat, 540, 305, 1.35, 125)          # Héros témoin à gauche de la scène de combat.

		echelle_carte = 1.0 if lettre == "A" else 1.1                        # Taille sur la carte (naturelle en A, légèrement accrue en B/C).
		echelle_combat = 1.15 if lettre == "A" else (1.40 if lettre == "B" else 1.25)   # Taille en combat (plus grande en B).
		opacite_ombre = 95 if lettre == "A" else (155 if lettre == "B" else 120)        # Ombre plus marquée en B.

		for idx, (spr_carte, spr_combat) in enumerate(_charger_sprites(lettre)):   # Parcourt les 7 monstres.
			cx, cy = pos_carte[idx]                                          # Coordonnées sur la moitié carte.
			bx, by = pos_combat[idx]                                         # Coordonnées sur la moitié combat.
			_poser_avec_ombre(scene, spr_carte, cx, cy, echelle_carte, opacite_ombre)    # Pose le monstre sur la carte.
			_poser_avec_ombre(scene, spr_combat, 480 + bx, by, echelle_combat, opacite_ombre)   # Pose le monstre en combat.

		scene.save(DOSSIER_DEST / f"monstres_{lettre}.png")                  # Enregistre le PNG final dans images/monstres_lisiere/.


# Fabrique les étiquettes HTML superposées sur la maquette 960 x 540 pour nommer chaque monstre.
def _maquette(lettre: str, sous_titre: str) -> str:
	fond = (                                                                 # Image de fond générée par images().
		f'<img src="images/monstres_lisiere/monstres_{lettre}.png" alt="Monstres {lettre}" '
		f'style="position:absolute;left:0;top:0;width:960px;height:540px;image-rendering:pixelated">'
	)
	bandeau_g = (                                                            # Titre de la moitié gauche (Carte).
		f'<div style="position:absolute;left:12px;top:10px;padding:4px 10px;'
		f'background:rgba(18,15,26,.9);border:2px solid {f.OR};border-radius:6px;'
		f'font-size:13px;font-weight:700;color:{f.OR2}">Carte : Lisière et champs (herbes et fleurs partout)</div>'
	)
	bandeau_d = (                                                            # Titre de la moitié droite (Combat).
		f'<div style="position:absolute;left:496px;top:10px;padding:4px 10px;'
		f'background:rgba(18,15,26,.9);border:2px solid {f.OR};border-radius:6px;'
		f'font-size:13px;font-weight:700;color:{f.OR2}">Combat : {sous_titre}</div>'
	)
	pos_noms_g = [(140, 228), (265, 228), (390, 228), (110, 352), (245, 352), (380, 352), (245, 474)]   # Positions des noms côté carte.
	pos_noms_d = [(655, 218), (785, 218), (895, 218), (655, 338), (790, 338), (895, 338), (775, 468)]   # Positions des noms côté combat.
	etiquettes = ""                                                          # Accumule les petites pastilles de noms.
	for i, (nom, info, est_claude) in enumerate(FICHES_SECTION_1):           # Parcourt les 7 monstres de la section 1.
		bord = f.OR2 if est_claude else f.BORD                               # Bord doré pour signaler les monstres proposés par Claude.
		couleur = f.OR2 if est_claude else "#ece6d8"                         # Texte doré pour les propositions de Claude.
		gx, gy = pos_noms_g[i]                                               # Position de l'étiquette côté carte.
		dx, dy = pos_noms_d[i]                                               # Position de l'étiquette côté combat.
		etiquettes += (                                                      # Pastille sous le monstre côté carte.
			f'<div style="position:absolute;left:{gx - 62}px;top:{gy}px;width:124px;text-align:center;'
			f'padding:2px 4px;background:rgba(18,15,26,.88);border:1px solid {bord};border-radius:5px;'
			f'font-size:10px;line-height:1.2;color:{couleur}"><b>{nom}</b><br><span style="color:#b8b0c4">{info}</span></div>'
		)
		etiquettes += (                                                      # Pastille courte côté combat.
			f'<div style="position:absolute;left:{dx - 52}px;top:{dy}px;width:104px;text-align:center;'
			f'padding:2px 4px;background:rgba(18,15,26,.88);border:1px solid {bord};border-radius:5px;'
			f'font-size:10px;line-height:1.2;color:{couleur}"><b>{nom}</b></div>'
		)
	temoin_g = (                                                             # Étiquette du héros témoin sur la carte.
		'<div style="position:absolute;left:18px;top:150px;padding:2px 6px;'
		'background:rgba(18,15,26,.85);border-radius:4px;font-size:10px;color:#9ee88c">Héros</div>'
	)
	temoin_d = (                                                             # Étiquette du héros témoin en combat.
		'<div style="position:absolute;left:506px;top:350px;padding:2px 6px;'
		'background:rgba(18,15,26,.85);border-radius:4px;font-size:10px;color:#9ee88c">Héros</div>'
	)
	return f.ecran(fond + bandeau_g + bandeau_d + temoin_g + temoin_d + etiquettes, "#120f1a", voile=False)   # Renvoie l'écran 960 x 540 complet.


# Renvoie la page « Monstres de la Lisière et des champs » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les 3 propositions A, B, C mélangeables.
		"id": "monstres_lisiere",                                            # Identifiant unique de la page dans le site.
		"nom": "Monstres : Lisière et champs",                               # Titre court dans l'onglet et la liste.
		"titre": "Monstres de la Lisière et des champs",                     # Grand titre affiché en haut de la page.
		"intro": (                                                           # Résumé du bestiaire (section 1) et des règles d'Issouf.
			"Les 7 monstres du début (Lisière, Bois des Murmures, Champs de Valcreux) sur la carte et en combat. "
			"Déjà dans le jeu (donnees_monstres.gd) : Gelée verte, Chauve-souris, Araignée des bois, Loup, Sanglier. "
			"Proposés par Claude dans la bible (marqués en doré) : Esprit des bois farceur et Raton voleur (ainsi que les notes et comportements). "
			"Règles d'Issouf respectées : cartes et villages jamais vides (plantes et décor partout), grandes villes en 2 ou 3 cartes (quartiers) à rues larges. "
			"Tu peux mélanger A, B et C (par exemple : style A sur la carte, taille B en combat, raton C)."
		),
		"choisir": [                                                         # Les trois propositions A, B, C à départager ou mélanger.
			p(
				"A",
				"Style naturel du jeu (sprites LPC d'origine)",
				"Sprites LPC actuels de donnees_monstres.gd à taille naturelle sur la carte et nets en combat ; "
				"Esprit des bois (proposé par Claude) en esprit blanc et Raton voleur (proposé par Claude) en petit renard gris-brun.",
				_maquette("A", "Taille naturelle (style A)"),
			),
			p(
				"B",
				"Style contrasté et agrandi en combat",
				"Mêmes sprites LPC, mais agrandis en combat (×1,4) avec ombres marquées et couleurs renforcées pour bien ressortir ; "
				"poses plus vives sur la carte (ailes ouvertes, charge).",
				_maquette("B", "Agrandis + ombres marquées (style B)"),
			),
			p(
				"C",
				"Variantes LPC alternatives (à mélanger avec A ou B)",
				"Autres vrais sprites du dossier assets/ : Esprit des bois (proposé par Claude) en lutin champignon, "
				"Raton voleur (proposé par Claude) en gros rongeur chapardeur, araignée et loup alternatifs.",
				_maquette("C", "Variantes LPC alternatives (style C)"),
			),
		],
	}]
