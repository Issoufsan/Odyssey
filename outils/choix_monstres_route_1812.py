# choix_monstres_route_1812.py : maquettes du 18/12 pour « Monstres de la Vieille Route » (propositions A, B, C).

import glob                                                                  # Pour assembler les calques du héros depuis assets/.
import random                                                                # Pour semer l'herbe et les fleurs de la carte de façon stable.
from PIL import Image, ImageDraw, ImageEnhance                             # Pour découper, teinter et assembler les vrais sprites du jeu.
import fabriquer_choix as f                                                  # Couleurs, chemins et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "monstres_route"                                   # Dossier cible des images générées pour cette page.
MONSTRES = f.LPC / "monstres"                                                # Dossier racine des planches de monstres LPC.

# Liste ordonnée des 4 monstres de la section 3 de bible/ch1_bestiaire.md (nom, info, marqué proposé par Claude).
FICHES_SECTION_3 = [
	("12. Gobelin", "Nv 4 · Plante (notes : proposé par Claude)", True),      # Existant dans donnees_monstres.gd ; comportement/notes proposés par Claude.
	("13. Ondin du Vieux Pont", "Nv 5 · Eau · proposé par Claude", True),    # Fiche entièrement proposée par Claude.
	("14. Brigand de Gorn", "Nv 5 · Neutre · fiche proposée par Claude", True),   # Base scénario 03 ; fiche proposée par Claude.
	("15. Louve blanche des Collines", "Nv 6 · Ombre · mini-boss (proposé par Claude)", True),   # Mini-boss ; fiche proposée par Claude.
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


# Assemble un personnage humain LPC (Brigand de Gorn) dans la rangée demandée (2 = face, 1 = gauche).
def _assembler_brigand(calques: list, rangee: int) -> Image.Image:
	toile = Image.new("RGBA", (64, 64), (0, 0, 0, 0))                        # Toile transparente 64x64 pour le brigand.
	for _, chemin, couleurs in sorted(calques, key=lambda c: c[0]):          # Trie les calques de l'arrière vers l'avant.
		planche = Image.open(chemin).convert("RGBA")                         # Ouvre la planche LPC réelle du projet.
		vignette = _decouper(planche, 0, rangee * 64, 64, 64)                # Découpe la pose de la rangée voulue.
		vignette = f._recolorer_vignette(vignette, couleurs)                 # Applique les palettes du jeu.
		toile.alpha_composite(vignette)                                      # Superpose le calque sur la toile.
	return toile                                                             # Renvoie le sprite 64x64 assemblé.


# Nettoie le rose vif parasite de la planche gobelin_casque_epee.png.
def _nettoyer_rose(img: Image.Image) -> Image.Image:
	copie = img.convert("RGBA")                                              # Copie l'image pour ne pas modifier la source.
	pixels = copie.load()                                                    # Accès direct aux pixels pour effacer le rose.
	for x in range(copie.width):                                             # Parcourt les colonnes.
		for y in range(copie.height):                                        # Parcourt les lignes.
			r, g, b, a = pixels[x, y]                                        # Lit le pixel courant.
			if a and r > 200 and b > 200 and g < 80:                         # Repère le rose vif résiduel.
				pixels[x, y] = (0, 0, 0, 0)                                  # Rend ce pixel transparent.
	return copie                                                             # Renvoie le sprite nettoyé.


# Fabrique un fond de Vieille Route garni (480 x 540) avec les vraies plantes du jeu (règle : carte jamais vide).
def _fond_carte_route() -> Image.Image:
	terrain = Image.open(f.LPC / "decors" / "Atlas" / "terrain_atlas.png").convert("RGBA")   # Planche principale des arbres et sols.
	fleurs = Image.open(f.LPC / "decors" / "fleurs" / "fleurs_couleurs.png").convert("RGBA") # Planche des fleurs colorées.
	herbes = Image.open(f.LPC / "nature" / "fleurs_plantes_champignons" / "herbes_hautes_odyssey.png").convert("RGBA")   # Planche des herbes hautes.
	sol = Image.new("RGBA", (480, 540), (76, 118, 56, 255))                  # Base d'herbe verte des collines.
	tuile_herbe = _decouper(terrain, 0, 160, 32, 32)                         # Tuile d'herbe texturée tirée de terrain_atlas.png.
	for y in range(0, 540, 32):                                              # Parcourt la hauteur par pas de 32 px.
		for x in range(0, 480, 32):                                          # Parcourt la largeur par pas de 32 px.
			sol.alpha_composite(tuile_herbe, (x, y))                         # Pose la tuile d'herbe sur toute la carte.
	elements = [                                                             # Petits éléments végétaux pour garnir toute la carte.
		_decouper(fleurs, 0, 0, 32, 32),                                     # Touffe de fleurs rouges.
		_decouper(fleurs, 0, 32, 32, 32),                                    # Touffe de fleurs jaunes.
		_decouper(fleurs, 0, 64, 32, 32),                                    # Touffe de fleurs bleues.
		_decouper(herbes, 0, 0, 32, 24),                                     # Herbe haute variante 1.
		_decouper(herbes, 32, 0, 32, 24),                                    # Herbe haute variante 2.
		_decouper(terrain, 866, 898, 28, 28),                                # Champignon brun des sous-bois.
	]
	hasard = random.Random(1813)                                             # Graine fixe pour garder toujours le même décor.
	for _ in range(58):                                                      # Sème 58 touffes de fleurs, herbes et champignons.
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
def _fond_combat_route() -> Image.Image:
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


# Construit la liste des calques LPC du Brigand de Gorn selon la variante ("A", "B" ou "C").
def _recette_brigand(style: str) -> list:
	tissu_cape = "Forêt" if style == "A" else ("Bordeaux" if style == "B" else "Brun")   # Couleur de la cape mal cousue exigée par Gorn.
	tissu_pantalon = "Brun" if style == "A" else ("Charbon" if style == "B" else "Cuir") # Couleur du pantalon de route.
	cheveux = "Noirs" if style != "C" else "Roux"                            # Couleur des cheveux et sourcils.
	return [                                                                 # Calques LPC réels du créateur de personnage.
		f._c("cape/solid/bg", 5, {"tissu": tissu_cape}),                     # Arrière de la cape mal cousue.
		f._c("body/bodies/male", 10, {"peau": "Ambrée"}),                    # Corps masculin hâlé.
		f._c("legs/pants2/male", 20, {"tissu": tissu_pantalon}),             # Pantalon de route.
		f._c("feet/boots/fold/male", 25, {"tissu": "Cuir"}),                 # Bottes de cuir usées.
		f._c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Beige"}),   # Chemise simple sous l'armure.
		f._c("torso/armour/leather/male", 55),                               # Plastron de cuir de brigand.
		f._c("torso/waist/belt_leather/male", 70),                           # Ceinture de cuir.
		f._c("cape/solid/fg", 85, {"tissu": tissu_cape}),                    # Rabat avant de la cape de Gorn.
		f._c("head/heads/human/male", 100, {"peau": "Ambrée", "yeux": "Ambre"}),     # Tête humaine.
		f._c("head/faces/male/neutral", 101, {"peau": "Ambrée", "yeux": "Ambre"}),   # Visage neutre.
		f._c("head/nose/straight/adult", 105, {"peau": "Ambrée"}),           # Nez droit.
		f._c("eyes/eyebrows/thick/adult", 106, {"cheveux": cheveux}),        # Sourcils épais.
		f._c("hair/buzzcut/adult", 120, {"cheveux": cheveux}),               # Cheveux courts de brigand.
	]


# Charge les 4 paires de sprites (carte, combat) selon la proposition choisie ("A", "B" ou "C").
def _charger_sprites(style: str) -> list:
	gob_sword_p = Image.open(MONSTRES / "gobelins" / "goblinsword_0.png").convert("RGBA")       # Planche officielle du gobelin (donnees_monstres.gd).
	gob_casque_p = Image.open(MONSTRES / "gobelin_complet" / "gobelin_casque_epee.png").convert("RGBA")   # Planche du gobelin à gros casque.
	gob_nu_p = Image.open(MONSTRES / "gobelins" / "goblin_0.png").convert("RGBA")               # Planche du gobelin variante rapide.
	frog1_p = Image.open(MONSTRES / "homme_grenouille" / "frogman_1.png").convert("RGBA")       # Planche homme-grenouille vert (80x96 par case).
	frog2_p = Image.open(MONSTRES / "homme_grenouille" / "frogman_2.png").convert("RGBA")       # Planche homme-grenouille variante 2.
	louve_p = Image.open(MONSTRES / "loups" / "wolfsheet2_0.png").convert("RGBA")               # Planche officielle de la louve blanche.
	brigand_carte = _assembler_brigand(_recette_brigand(style), 2)           # Brigand de Gorn vu de face (carte).
	brigand_combat = _assembler_brigand(_recette_brigand(style), 1)          # Brigand de Gorn tourné vers la gauche (combat).

	if style == "A":                                                         # Proposition A : sprites fidèles à donnees_monstres.gd et aux planches de base.
		return [
			(_decouper(gob_sword_p, 0, 0, 64, 64), _decouper(gob_sword_p, 448, 192, 64, 64)),   # Gobelin : face repos / gauche attaque.
			(_decouper(frog1_p, 0, 576, 80, 96).resize((58, 70), Image.NEAREST), _decouper(frog1_p, 80, 96, 80, 96).resize((64, 76), Image.NEAREST)),   # Ondin vert au trident.
			(brigand_carte, brigand_combat),                                 # Brigand de Gorn en cape vert forêt.
			(_decouper(louve_p, 0, 192, 32, 64), _decouper(louve_p, 320, 288, 64, 32)),         # Louve blanche : face debout / gauche marche.
		]
	if style == "B":                                                         # Proposition B : poses vives, gros casque, teintes et contraste marqués.
		gob_b_carte = _nettoyer_rose(_decouper(gob_casque_p, 0, 65, 65, 65)) # Gobelin à gros casque (face).
		gob_b_combat = _nettoyer_rose(_decouper(gob_casque_p, 195, 195, 65, 65))   # Gobelin à gros casque (gauche).
		return [
			(_teinter(gob_b_carte, 1.08, 1.02, 0.95, 1.20), _teinter(gob_b_combat, 1.08, 1.02, 0.95, 1.20)),   # Gobelin à gros casque contrasté.
			(_teinter(_decouper(frog1_p, 80, 576, 80, 96).resize((60, 72), Image.NEAREST), 0.78, 1.05, 1.25, 1.20),
			 _teinter(_decouper(frog1_p, 160, 96, 80, 96).resize((66, 78), Image.NEAREST), 0.78, 1.05, 1.25, 1.20)),   # Ondin bleu-vert aquatique.
			(_teinter(brigand_carte, 1.05, 0.98, 0.98, 1.20), _teinter(brigand_combat, 1.05, 0.98, 0.98, 1.20)),     # Brigand en cape bordeaux contrastée.
			(_teinter(_decouper(louve_p, 32, 192, 32, 64), 0.95, 1.02, 1.18, 1.25),
			 _teinter(_decouper(louve_p, 448, 352, 64, 32), 0.95, 1.02, 1.18, 1.25)),           # Louve blanche lunaire gueule ouverte.
		]
	return [                                                                 # Proposition C : variantes alternatives LPC à mélanger.
		(_decouper(gob_nu_p, 0, 0, 64, 64), _decouper(gob_nu_p, 64, 192, 64, 64)),              # Gobelin éclaireur rapide.
		(_decouper(frog2_p, 0, 576, 80, 96).resize((58, 70), Image.NEAREST), _decouper(frog2_p, 80, 96, 80, 96).resize((64, 76), Image.NEAREST)),   # Ondin variante frogman_2.
		(brigand_carte, brigand_combat),                                     # Brigand éclaireur en cape brune.
		(_decouper(louve_p, 320, 192, 64, 32), _decouper(louve_p, 384, 352, 64, 32)),           # Louve blanche aux aguets / attaque.
	]


# Génère les 3 images composées (960 x 540) dans images/monstres_route/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	fond_carte = _fond_carte_route()                                         # Prépare le fond commun de carte (Vieille Route / Collines).
	fond_combat = _fond_combat_route()                                       # Prépare le fond commun de combat (herbe).
	heros_carte = _sprite_heros(2)                                           # Héros vu de face pour l'échelle sur la carte.
	heros_combat = _sprite_heros(3)                                          # Héros tourné à droite pour l'échelle en combat.
	pos_carte = [(165, 200), (345, 200), (165, 365), (345, 365)]             # 4 positions espacées sur la carte.
	pos_combat = [(210, 195), (365, 195), (210, 345), (365, 345)]            # 4 positions espacées en combat.

	for lettre in ("A", "B", "C"):                                           # Génère une image complète par proposition.
		scene = Image.new("RGBA", (960, 540), (18, 15, 26, 255))             # Crée la toile 960 x 540.
		scene.paste(fond_carte, (0, 0))                                      # Pose la carte à gauche (0..480).
		scene.paste(fond_combat, (480, 0))                                   # Pose le combat à droite (480..960).
		draw = ImageDraw.Draw(scene)                                         # Outil pour tracer la séparation centrale.
		draw.rectangle((477, 0, 483, 540), fill=(18, 15, 26, 255))           # Barre verticale sombre séparant carte et combat.
		draw.rectangle((479, 0, 481, 540), fill=(217, 180, 92, 255))         # Liseré doré central.

		_poser_avec_ombre(scene, heros_carte, 62, 118, 1.0, 110)             # Héros témoin en haut à gauche sur la carte.
		_poser_avec_ombre(scene, heros_combat, 545, 295, 1.35, 125)          # Héros témoin à gauche de la scène de combat.

		echelle_carte = 1.0 if lettre == "A" else 1.1                        # Taille sur la carte (naturelle en A, légèrement accrue en B/C).
		echelle_combat = 1.20 if lettre == "A" else (1.42 if lettre == "B" else 1.28)   # Taille en combat (plus grande en B).
		opacite_ombre = 95 if lettre == "A" else (155 if lettre == "B" else 120)        # Ombre plus marquée en B.

		for idx, (spr_carte, spr_combat) in enumerate(_charger_sprites(lettre)):   # Parcourt les 4 monstres de la section 3.
			cx, cy = pos_carte[idx]                                          # Coordonnées sur la moitié carte.
			bx, by = pos_combat[idx]                                         # Coordonnées sur la moitié combat.
			mult = 1.20 if idx == 3 else 1.0                                 # La Louve blanche (mini-boss) est un peu plus imposante.
			_poser_avec_ombre(scene, spr_carte, cx, cy, echelle_carte * mult, opacite_ombre)    # Pose le monstre sur la carte.
			_poser_avec_ombre(scene, spr_combat, 480 + bx, by, echelle_combat * mult, opacite_ombre)   # Pose le monstre en combat.

		scene.save(DOSSIER_DEST / f"monstres_{lettre}.png")                  # Enregistre le PNG final dans images/monstres_route/.


# Fabrique les étiquettes HTML superposées sur la maquette 960 x 540 pour nommer chaque monstre.
def _maquette(lettre: str, sous_titre: str) -> str:
	fond = (                                                                 # Image de fond générée par images().
		f'<img src="images/monstres_route/monstres_{lettre}.png" alt="Monstres {lettre}" '
		f'style="position:absolute;left:0;top:0;width:960px;height:540px;image-rendering:pixelated">'
	)
	bandeau_g = (                                                            # Titre de la moitié gauche (Carte).
		f'<div style="position:absolute;left:12px;top:10px;padding:4px 10px;'
		f'background:rgba(18,15,26,.9);border:2px solid {f.OR};border-radius:6px;'
		f'font-size:13px;font-weight:700;color:{f.OR2}">Carte : Vieille Route et Collines (plantes partout)</div>'
	)
	bandeau_d = (                                                            # Titre de la moitié droite (Combat).
		f'<div style="position:absolute;left:496px;top:10px;padding:4px 10px;'
		f'background:rgba(18,15,26,.9);border:2px solid {f.OR};border-radius:6px;'
		f'font-size:13px;font-weight:700;color:{f.OR2}">Combat : {sous_titre}</div>'
	)
	pos_noms_g = [(165, 244), (345, 244), (165, 412), (345, 412)]            # Positions des noms côté carte.
	pos_noms_d = [(690, 240), (845, 240), (690, 392), (845, 392)]            # Positions des noms côté combat.
	etiquettes = ""                                                          # Accumule les petites pastilles de noms.
	for i, (nom, info, est_claude) in enumerate(FICHES_SECTION_3):           # Parcourt les 4 monstres de la section 3.
		bord = f.OR2 if est_claude else f.BORD                               # Bord doré pour signaler les fiches/notes proposées par Claude.
		couleur = f.OR2 if est_claude else "#ece6d8"                         # Texte doré pour les propositions de Claude.
		gx, gy = pos_noms_g[i]                                               # Position de l'étiquette côté carte.
		dx, dy = pos_noms_d[i]                                               # Position de l'étiquette côté combat.
		etiquettes += (                                                      # Pastille sous le monstre côté carte.
			f'<div style="position:absolute;left:{gx - 74}px;top:{gy}px;width:148px;text-align:center;'
			f'padding:2px 4px;background:rgba(18,15,26,.88);border:1px solid {bord};border-radius:5px;'
			f'font-size:10px;line-height:1.2;color:{couleur}"><b>{nom}</b><br><span style="color:#b8b0c4">{info}</span></div>'
		)
		etiquettes += (                                                      # Pastille courte côté combat.
			f'<div style="position:absolute;left:{dx - 64}px;top:{dy}px;width:128px;text-align:center;'
			f'padding:2px 4px;background:rgba(18,15,26,.88);border:1px solid {bord};border-radius:5px;'
			f'font-size:10px;line-height:1.2;color:{couleur}"><b>{nom}</b></div>'
		)
	temoin_g = (                                                             # Étiquette du héros témoin sur la carte.
		'<div style="position:absolute;left:20px;top:150px;padding:2px 6px;'
		'background:rgba(18,15,26,.85);border-radius:4px;font-size:10px;color:#9ee88c">Héros</div>'
	)
	temoin_d = (                                                             # Étiquette du héros témoin en combat.
		'<div style="position:absolute;left:512px;top:340px;padding:2px 6px;'
		'background:rgba(18,15,26,.85);border-radius:4px;font-size:10px;color:#9ee88c">Héros</div>'
	)
	return f.ecran(fond + bandeau_g + bandeau_d + temoin_g + temoin_d + etiquettes, "#120f1a", voile=False)   # Renvoie l'écran 960 x 540 complet.


# Renvoie la page « Monstres de la Vieille Route » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les 3 propositions A, B, C mélangeables.
		"id": "monstres_route",                                              # Identifiant unique de la page dans le site.
		"nom": "Monstres : Vieille Route",                                   # Titre court dans l'onglet et la liste.
		"titre": "Monstres de la Vieille Route",                             # Grand titre affiché en haut de la page.
		"intro": (                                                           # Résumé du bestiaire (section 3) et des règles d'Issouf.
			"Les 4 monstres de la Vieille Route, des Collines et du Relais du Vieux Pont (section 3 du bestiaire) sur la carte et en combat. "
			"Déjà dans donnees_monstres.gd : Gobelin (comportement, butin et note proposés par Claude). "
			"Proposés par Claude (marqués en doré) : Ondin du Vieux Pont, ainsi que les fiches de combat et notes du Brigand de Gorn et de la Louve blanche des Collines. "
			"Règles d'Issouf respectées : cartes et villages jamais vides (plantes et décor partout), grandes villes en 2 ou 3 cartes (quartiers) à rues larges. "
			"Tu peux mélanger A, B et C (par exemple : Gobelin B à gros casque, Ondin A, Brigand C, Louve B)."
		),
		"choisir": [                                                         # Les trois propositions A, B, C à départager ou mélanger.
			p(
				"A",
				"Style naturel du jeu (sprites LPC d'origine)",
				"Gobelin officiel de donnees_monstres.gd, Ondin du Vieux Pont (proposé par Claude) en homme-grenouille vert au trident, "
				"Brigand de Gorn (fiche proposée par Claude) en cape vert forêt et Louve blanche des Collines (fiche proposée par Claude) en pelage blanc naturel.",
				_maquette("A", "Taille naturelle (style A)"),
			),
			p(
				"B",
				"Style contrasté, agrandi en combat + gros casque",
				"Gobelin avec gros casque (clin d'œil à la note proposée par Claude), Ondin teinté bleu-vert aquatique, "
				"Brigand en cape bordeaux contrastée et Louve blanche lunaire gueule ouverte (×1,42 en combat).",
				_maquette("B", "Agrandis + ombres marquées (style B)"),
			),
			p(
				"C",
				"Variantes LPC alternatives (à mélanger avec A ou B)",
				"Autres vrais sprites de assets/ : Gobelin éclaireur rapide, Ondin variante frogman_2, "
				"Brigand éclaireur en cape brune et Louve blanche aux aguets sur la carte.",
				_maquette("C", "Variantes LPC alternatives (style C)"),
			),
		],
	}]
