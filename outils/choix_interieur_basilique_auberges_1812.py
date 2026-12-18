# choix_interieur_basilique_auberges_1812.py : maquettes du 18/12 pour « Hautegarde & Pierrelune : Basilique et Auberges (intérieurs) ».

from PIL import Image, ImageDraw                                             # Pour composer les plans et coller les vrais sprites du jeu.
import fabriquer_choix as f                                                  # Couleurs et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "interieur_basilique_auberges"                     # Dossier cible des images générées pour cette page.
LPC = f.LPC                                                                  # Raccourci vers les planches graphiques LPC du projet.
CAPTURES = f.RACINE / "captures"                                             # Dossier des vraies captures d'écran du jeu.

NOIR = "#120f1a"                                                             # Fond opaque des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond sombre semi-transparent pour lire les légendes.
BORD_OR = "#dab867"                                                          # Bord doré des encadrés principaux.
OR = "#f2cc73"                                                               # Or vif des titres et des repères.
CASE = "#1c1726"                                                             # Fond d'une pastille de légende.
BORD = "#3d3350"                                                             # Bord discret d'une pastille.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
VERT = "#9ee88c"                                                             # Vert des repères validés et règles d'Issouf.
BLEU = "#8cc8ff"                                                             # Bleu doux pour signaler ce qui est proposé par Claude.


# Découpe un rectangle précis dans une planche LPC.
def _decouper(planche: Image.Image, x: int, y: int, l: int, h: int) -> Image.Image:
	return planche.crop((x, y, x + l, y + h))                                # Extrait la zone demandée sans modifier la planche.


# Pose un sprite centré sur une case (cx, cy) dans une toile 320 x 360 (cases de 32 px).
def _poser(toile: Image.Image, sprite: Image.Image, cx: float, cy: float) -> None:
	px = int(cx * 32 - sprite.width // 2)                                    # Centre horizontalement le sprite sur la case.
	py = int(cy * 32 - sprite.height)                                        # Aligne le bas du sprite sur la ligne de sol de la case.
	toile.alpha_composite(sprite, (px, py))                                  # Colle le sprite avec sa transparence.


# Pose un tapis ou un décor plat à partir de son coin haut-gauche en cases.
def _poser_sol(toile: Image.Image, sprite: Image.Image, cx: float, cy: float) -> None:
	toile.alpha_composite(sprite, (int(cx * 32), int(cy * 32)))              # Colle l'élément plat directement sur le sol ou le mur.


# Pose des fleurs en pot sur un guéridon pour ne laisser aucune salle vide (règle d'Issouf).
def _plante(toile: Image.Image, pot: Image.Image, fleur: Image.Image, cx: float, cy: float) -> None:
	_poser(toile, pot, cx, cy)                                               # Pose le support en bois.
	_poser(toile, fleur, cx, cy - 0.35)                                      # Pose les fleurs juste au-dessus du guéridon.


# Assemble un comptoir horizontal de N cases en bois sombre (bout gauche, milieux, bout droit).
def _comptoir(toile: Image.Image, morceaux: tuple, cx: float, cy: float, largeur: int) -> None:
	g, m, d = morceaux                                                       # Bout gauche, morceau central, bout droit.
	for i in range(largeur):                                                 # Pose chaque tronçon côte à côte.
		morceau = g if i == 0 else (d if i == largeur - 1 else m)            # Choisit le bon morceau selon la position.
		_poser(toile, morceau, cx + i + 0.5, cy)                             # Pose le tronçon sur sa case.


# Dessine le sol en dalles de pierre claire et les murs blancs/dorés de la nef de la Basilique (320 x 360).
def _fond_basilique(sol_choeur: tuple = (212, 206, 198, 255)) -> Image.Image:
	toile = Image.new("RGBA", (320, 360), (168, 162, 156, 255))              # Base pierre claire de la nef.
	dessin = ImageDraw.Draw(toile)                                           # Outil de dessin pour tracer les dalles et les murs.
	for y in range(64, 360, 24):                                             # Quadrillage régulier des dalles de la nef.
		teinte = (176, 170, 164, 255) if (y // 24) % 2 == 0 else (164, 158, 152, 255)   # Alterne deux nuances de pierre claire.
		dessin.rectangle([0, y, 320, y + 23], fill=teinte)                   # Remplit la rangée de dalles.
		dessin.line([(0, y), (320, y)], fill=(128, 122, 116, 255), width=1)  # Joint horizontal discret.
	for x in range(0, 320, 32):                                              # Joints verticaux des dalles.
		dessin.line([(x, 64), (x, 360)], fill=(128, 122, 116, 255), width=1) # Trait vertical de séparation.
	dessin.rectangle([64, 68, 256, 136], fill=sol_choeur)                    # Chœur surélevé en pierre claire devant l'autel.
	dessin.rectangle([64, 68, 256, 136], outline=(218, 184, 103, 255), width=2)   # Bordure dorée du chœur.
	dessin.rectangle([0, 0, 320, 56], fill=(214, 208, 196, 255))             # Mur du fond clair de la Basilique.
	dessin.rectangle([0, 56, 320, 64], fill=(138, 114, 72, 255))             # Frise dorée le long du mur nord.
	dessin.rectangle([28, 8, 52, 48], fill=(244, 240, 232, 255), outline=(218, 184, 103, 255), width=2)   # Bannière blanche gauche.
	dessin.rectangle([268, 8, 292, 48], fill=(244, 240, 232, 255), outline=(218, 184, 103, 255), width=2) # Bannière blanche droite.
	dessin.rectangle([0, 0, 10, 360], fill=(112, 104, 98, 255))              # Mur latéral gauche.
	dessin.rectangle([310, 0, 320, 360], fill=(112, 104, 98, 255))           # Mur latéral droit.
	dessin.rectangle([128, 338, 192, 360], fill=(136, 98, 62, 255))          # Seuil large de l'entrée en bas au centre.
	return toile                                                             # Renvoie la toile de la nef prête à meubler.


# Dessine le sol en pierre et bois sombre de la salle commune des auberges (320 x 360).
def _fond_auberge(pierre_pierrelune: bool = True) -> Image.Image:
	toile = Image.new("RGBA", (320, 360), (62, 44, 32, 255))                 # Fond chaud de salle commune.
	dessin = ImageDraw.Draw(toile)                                           # Outil de dessin pour tracer le sol et les murs.
	for y in range(64, 360, 16):                                             # Bandes horizontales de sol (pierre grise ou bois chaud).
		if pierre_pierrelune:                                                # Pierrelune : dalles de pierre grise de montagne.
			teinte = (88, 90, 98, 255) if (y // 16) % 2 == 0 else (78, 80, 88, 255)
			joint = (56, 58, 64, 255)
		else:                                                                # Hautegarde : parquet en bois sombre chaleureux.
			teinte = (92, 62, 42, 255) if (y // 16) % 2 == 0 else (80, 54, 36, 255)
			joint = (52, 34, 22, 255)
		dessin.rectangle([0, y, 320, y + 15], fill=teinte)                   # Remplit la bande de sol.
		dessin.line([(0, y), (320, y)], fill=joint, width=1)                 # Joint horizontal entre deux rangées.
	for y in range(64, 360, 32):                                             # Joints verticaux décalés sur le sol.
		decal = 20 if (y // 32) % 2 == 0 else 0                              # Décale d'une rangée sur deux.
		for x in range(decal, 320, 40):                                      # Espacement régulier des dalles ou planches.
			dessin.line([(x, y), (x, y + 16)], fill=(48, 44, 48, 255), width=1)   # Trait vertical discret.
	dessin.rectangle([0, 0, 320, 54], fill=(68, 66, 76, 255))                # Mur du fond en pierre de taverne.
	dessin.rectangle([0, 54, 320, 64], fill=(50, 34, 22, 255))               # Plinthe en bois sombre le long du mur.
	dessin.rectangle([0, 0, 10, 360], fill=(48, 32, 22, 255))                # Bordure murale gauche.
	dessin.rectangle([310, 0, 320, 360], fill=(48, 32, 22, 255))             # Bordure murale droite.
	dessin.rectangle([128, 338, 192, 360], fill=(104, 72, 46, 255))          # Grande porte d'entrée en bas au centre.
	return toile                                                             # Renvoie la toile de l'auberge prête à meubler.


# Assemble côte à côte la nef de la Basilique (gauche) et la salle commune d'auberge (droite) en 960 x 540.
def _assembler_duo(basilique: Image.Image, auberge: Image.Image, nom_fichier: str) -> None:
	cadre = Image.new("RGBA", (960, 540), (18, 15, 26, 255))                 # Toile finale au format d'écran du site 960 x 540.
	gauche = basilique.resize((476, 540), Image.NEAREST)                     # Agrandit la nef en gardant le pixel art net.
	droite = auberge.resize((476, 540), Image.NEAREST)                       # Agrandit la salle commune en gardant le pixel art net.
	cadre.alpha_composite(gauche, (0, 0))                                    # Pose la Basilique dans la moitié gauche.
	cadre.alpha_composite(droite, (484, 0))                                  # Pose l'auberge dans la moitié droite.
	dessin = ImageDraw.Draw(cadre)                                           # Trace un séparateur doré net entre les deux lieux.
	dessin.rectangle([476, 0, 484, 540], fill=(218, 184, 103, 255))          # Barre verticale dorée au centre.
	cadre.save(DOSSIER_DEST / nom_fichier)                                   # Enregistre la maquette prête pour la page HTML.


# Génère toutes les vraies images du jeu utilisées sur la page dans images/interieur_basilique_auberges/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	bois = Image.open(LPC / "interieurs" / "meubles_bois" / "dark-wood_4.png").convert("RGBA")   # Planche des meubles en bois sombre.
	maison = Image.open(LPC / "interieurs" / "maison_decorations" / "LPC_house_interior_0" / "LPC_house_interior" / "interior.png").convert("RGBA")   # Décorations murales et placards.
	chateau = Image.open(LPC / "interieurs" / "chateau" / "castle_2.png").convert("RGBA")        # Tapis rouge, candélabre, bougie.
	sols = Image.open(LPC / "interieurs" / "sols" / "lpc-floors" / "lpc-floors" / "floors.png").convert("RGBA")   # Tapis variés.
	fenetres = Image.open(LPC / "batiments" / "portes_fenetres" / "lpc-windows-doors-v2" / "lpc-windows-doors-v2" / "windows-doors.png").convert("RGBA")   # Fenêtres / vitraux.
	fleurs = Image.open(LPC / "decors" / "fleurs" / "fleurs_couleurs.png").convert("RGBA")       # Fleurs pour garnir les coins.

	cap_chapelle = Image.open(CAPTURES / "interieur_chapelle.png").convert("RGB").resize((480, 270), Image.LANCZOS)   # Vraie capture de la chapelle actuelle.
	cap_chapelle.save(DOSSIER_DEST / "ref_chapelle.webp", quality=85)        # Sauvegarde la référence du jeu existant.
	cap_auberge = Image.open(CAPTURES / "interieur_auberge.png").convert("RGB").resize((480, 270), Image.LANCZOS)     # Vraie capture de l'auberge actuelle.
	cap_auberge.save(DOSSIER_DEST / "ref_auberge.webp", quality=85)          # Sauvegarde la référence du jeu existant.

	decors = {                                                               # Dictionnaire des vrais décors découpés depuis les planches LPC.
		"comptoir": (_decouper(bois, 96, 12, 32, 46), _decouper(bois, 112, 12, 32, 46), _decouper(bois, 128, 12, 32, 46)),   # Comptoir d'auberge ou d'accueil.
		"table_longue": _decouper(bois, 0, 233, 96, 43),                     # Grande table commune de taverne.
		"table_ronde": _decouper(bois, 225, 227, 63, 54),                    # Table ronde des carriers.
		"banc": _decouper(bois, 328, 258, 80, 25),                           # Banc de nef ou de taverne.
		"chaise": _decouper(bois, 387, 480, 26, 32),                         # Chaise en bois.
		"placard_livres": _decouper(maison, 32, 192, 32, 64),                # Bibliothèque / lutrin d'archives.
		"gueridon": _decouper(maison, 416, 64, 32, 32),                      # Petit guéridon pour les plantes.
		"tonneau": _decouper(maison, 421, 1, 26, 31),                        # Tonneau de taverne.
		"caisse": _decouper(maison, 96, 261, 32, 56),                        # Caisse de boutique (Nori).
		"tapis_rouge": _decouper(chateau, 0, 128, 96, 96),                   # Grand tapis rouge solennel.
		"tapis_dore": _decouper(sols, 880, 82, 64, 60),                      # Tapis doré.
		"tapis_bleu": _decouper(sols, 0, 897, 95, 31),                       # Long tapis bleu (lanternes bleues / chœur).
		"candelabre": _decouper(chateau, 64, 455, 32, 71),                   # Grand candélabre doré.
		"bougie": _decouper(chateau, 171, 545, 10, 21),                      # Bougie d'autel ou de table.
		"fenetre": _decouper(fenetres, 225, 289, 30, 44),                    # Haute fenêtre / vitrail.
		"fleur_r": _decouper(fleurs, 0, 0, 32, 32),                          # Fleurs rouges.
		"fleur_j": _decouper(fleurs, 0, 32, 32, 32),                         # Fleurs jaunes.
		"fleur_b": _decouper(fleurs, 0, 64, 32, 32),                         # Fleurs bleues.
	}

	pnj = {                                                                  # Vrais sprites des personnages du jeu (64 x 64).
		"heros": f.sprite_dossier(LPC / "personnages" / "hero1" / "standard" / "idle", rangee=2, taille=64),    # Le héros.
		"seraphin": f.sprite_dossier(LPC / "personnages" / "pnj" / "osric" / "standard" / "walk", rangee=2, taille=64),   # Séraphin (Basilique).
		"kenji": f.sprite_dossier(LPC / "personnages" / "pnj" / "sept" / "standard" / "walk", rangee=2, taille=64),       # Kenji (Basilique).
		"gaspard": f.sprite_dossier(LPC / "personnages" / "pnj" / "gaspard" / "standard" / "walk", rangee=2, taille=64),  # Maître Gaspard (Pierrelune).
		"mathurin": f.sprite_dossier(LPC / "personnages" / "pnj" / "aldric" / "standard" / "walk", rangee=2, taille=64),  # Le vieux Mathurin (Pierrelune).
		"nori": f.sprite_dossier(LPC / "personnages" / "pnj" / "sana" / "standard" / "walk", rangee=2, taille=64),        # Nori (boutique proposée par Claude).
		"jin": f.sprite_dossier(LPC / "personnages" / "pnj" / "jin" / "standard" / "walk", rangee=2, taille=64),          # Jin (Acte II, Pierrelune).
	}

	# --- Proposition A : Nef royale à allée centrale & Taverne de pierre en grande tablée ---
	ba = _fond_basilique()                                                   # Nef solennelle de Hautegarde.
	_poser_sol(ba, decors["tapis_rouge"], 3.5, 4.2)                          # Tapis rouge royal dans l'allée centrale.
	_poser_sol(ba, decors["tapis_rouge"], 3.5, 6.8)                          # Prolonge le tapis jusqu'à l'entrée.
	for fx in (2.5, 5.0, 7.5):                                               # Trois hauts vitraux le long du mur nord.
		_poser(ba, decors["fenetre"], fx, 1.7)
	_comptoir(ba, decors["comptoir"], 3.5, 3.3, 3)                           # Autel de la Basilique en haut du chœur.
	_poser(ba, decors["bougie"], 4.0, 2.3)                                   # Bougies sur l'autel.
	_poser(ba, decors["bougie"], 6.0, 2.3)
	_poser(ba, decors["candelabre"], 2.3, 3.8)                               # Candélabres encadrant le chœur.
	_poser(ba, decors["candelabre"], 7.7, 3.8)
	_poser(ba, pnj["seraphin"], 5.0, 2.8)                                    # Séraphin devant l'autel.
	_poser(ba, pnj["kenji"], 3.2, 4.6)                                       # Kenji près de la rampe du chœur.
	for by in (5.6, 7.2, 8.8):                                               # Deux colonnes de bancs avec allée centrale large.
		_poser(ba, decors["banc"], 2.0, by)
		_poser(ba, decors["banc"], 8.0, by)
	_plante(ba, decors["gueridon"], decors["fleur_j"], 1.2, 3.4)             # Fleurs pour garnir tous les coins.
	_plante(ba, decors["gueridon"], decors["fleur_j"], 8.8, 3.4)
	_plante(ba, decors["gueridon"], decors["fleur_b"], 1.2, 9.8)
	_plante(ba, decors["gueridon"], decors["fleur_b"], 8.8, 9.8)
	_poser(ba, pnj["heros"], 5.0, 9.6)                                       # Le héros qui entre dans la nef.

	aa = _fond_auberge(pierre_pierrelune=True)                               # Taverne de pierre de Pierrelune.
	_poser_sol(aa, decors["tapis_bleu"], 3.5, 5.2)                           # Tapis bleu rappelant les lanternes bleues.
	_poser_sol(aa, decors["tapis_dore"], 4.0, 7.8)                           # Tapis devant l'entrée.
	for fx in (2.5, 7.5):                                                    # Fenêtres de pierre.
		_poser(aa, decors["fenetre"], fx, 1.7)
	_poser(aa, pnj["gaspard"], 6.8, 2.8)                                     # Maître Gaspard derrière le comptoir.
	_comptoir(aa, decors["comptoir"], 5.3, 3.7, 3)                           # Comptoir de la taverne en haut à droite.
	_poser(aa, decors["tonneau"], 8.8, 2.8)                                  # Tonneaux de réserve le long du mur.
	_poser(aa, decors["tonneau"], 8.8, 3.8)
	_poser(aa, decors["table_longue"], 5.0, 6.2)                             # Grande tablée commune des carriers.
	_poser(aa, decors["banc"], 5.0, 7.0)
	_poser(aa, decors["bougie"], 5.0, 5.2)
	_poser(aa, pnj["mathurin"], 3.2, 6.4)                                    # Le vieux Mathurin à la grande table.
	_poser(aa, pnj["jin"], 6.8, 6.4)                                         # Jin (Acte II) près de la tablée.
	_poser(aa, decors["caisse"], 1.5, 3.4)                                   # Coin boutique de Nori (proposé par Claude).
	_poser(aa, pnj["nori"], 2.7, 3.5)
	_plante(aa, decors["gueridon"], decors["fleur_r"], 1.3, 9.6)             # Plantes et tonneaux pour remplir les coins.
	_plante(aa, decors["gueridon"], decors["fleur_j"], 8.7, 9.6)
	_poser(aa, pnj["heros"], 5.0, 9.6)                                       # Le héros qui entre dans la salle commune.
	_assembler_duo(ba, aa, "plan_a.png")                                     # Sauvegarde le plan A en 960 x 540.

	# --- Proposition B : Nef à chapelles latérales & Auberge à alcôves et boutique de Nori ---
	bb = _fond_basilique(sol_choeur=(222, 214, 198, 255))                    # Nef aérée à chapelles latérales.
	_poser_sol(bb, decors["tapis_dore"], 4.0, 4.4)                           # Tapis doré central.
	_poser_sol(bb, decors["tapis_bleu"], 3.5, 7.8)                           # Tapis bleu vers l'entrée.
	for fx in (3.0, 7.0):                                                    # Vitraux de part et d'autre de l'autel.
		_poser(bb, decors["fenetre"], fx, 1.7)
	_comptoir(bb, decors["comptoir"], 3.5, 3.1, 3)                           # Autel central.
	_poser(bb, decors["candelabre"], 5.0, 2.3)                               # Grand candélabre derrière l'autel.
	_poser(bb, pnj["seraphin"], 5.0, 3.7)                                    # Séraphin accueille au centre.
	_poser(bb, decors["placard_livres"], 1.4, 3.0)                           # Chapelle latérale gauche (archives sacrées).
	_poser(bb, decors["table_ronde"], 2.0, 5.4)
	_poser(bb, decors["bougie"], 2.0, 4.4)
	_poser(bb, pnj["kenji"], 2.2, 6.8)                                       # Kenji près de l'alcôve de lecture.
	_poser(bb, decors["banc"], 7.9, 5.6)                                     # Bancs de prière à droite.
	_poser(bb, decors["banc"], 7.9, 7.4)
	_plante(bb, decors["gueridon"], decors["fleur_r"], 8.6, 3.3)             # Offrandes florales dans l'alcôve droite.
	_plante(bb, decors["gueridon"], decors["fleur_j"], 1.3, 9.6)
	_plante(bb, decors["gueridon"], decors["fleur_b"], 8.7, 9.6)
	_poser(bb, pnj["heros"], 5.0, 9.6)                                       # Le héros dans la large allée.

	ab = _fond_auberge(pierre_pierrelune=False)                              # Variante bois chaleureux (type Hautegarde / Relais).
	_poser_sol(ab, decors["tapis_rouge"], 3.5, 4.6)                          # Tapis central devant le comptoir.
	for fx in (2.5, 5.0, 7.5):                                               # Trois fenêtres au mur nord.
		_poser(ab, decors["fenetre"], fx, 1.7)
	_poser(ab, pnj["gaspard"], 5.0, 2.8)                                     # Tenancier au comptoir central.
	_comptoir(ab, decors["comptoir"], 3.5, 3.7, 3)                           # Comptoir central d'accueil.
	_poser(ab, decors["table_ronde"], 2.2, 6.6)                              # Alcôve gauche pour les habitués.
	_poser(ab, decors["chaise"], 1.2, 6.6)
	_poser(ab, decors["bougie"], 2.2, 5.6)
	_poser(ab, pnj["mathurin"], 3.4, 6.8)                                    # Mathurin à sa table ronde.
	_poser(ab, decors["table_ronde"], 7.8, 6.6)                              # Alcôve droite pour les voyageurs.
	_poser(ab, decors["chaise"], 8.8, 6.6)
	_poser(ab, pnj["jin"], 6.6, 6.8)                                         # Jin dans l'alcôve droite.
	_poser(ab, decors["caisse"], 8.5, 3.4)                                   # Étal de Nori en haut à droite (proposé par Claude).
	_poser(ab, pnj["nori"], 7.4, 3.4)
	_poser(ab, decors["tonneau"], 1.4, 3.1)                                  # Tonneaux à gauche du comptoir.
	_plante(ab, decors["gueridon"], decors["fleur_j"], 1.3, 9.6)             # Plantes en pot près de la porte.
	_plante(ab, decors["gueridon"], decors["fleur_r"], 8.7, 9.6)
	_poser(ab, pnj["heros"], 5.0, 9.6)                                       # Le héros devant le comptoir central.
	_assembler_duo(bb, ab, "plan_b.png")                                     # Sauvegarde le plan B en 960 x 540.

	# --- Proposition C : Nef en croix lumineuse & Taverne vivante autour du foyer ---
	bc = _fond_basilique(sol_choeur=(204, 214, 224, 255))                    # Chœur bleuté très lumineux.
	_poser_sol(bc, decors["tapis_bleu"], 3.5, 4.6)                           # Tapis bleu solennel.
	_poser_sol(bc, decors["tapis_dore"], 4.0, 6.8)                           # Tapis doré devant l'entrée.
	for fx in (2.0, 5.0, 8.0):                                               # Grands vitraux.
		_poser(bc, decors["fenetre"], fx, 1.7)
	_comptoir(bc, decors["comptoir"], 3.5, 3.0, 3)                           # Autel.
	_poser(bc, pnj["seraphin"], 5.0, 2.5)                                    # Séraphin derrière l'autel.
	_poser(bc, pnj["kenji"], 6.6, 4.6)                                       # Kenji sur les marches du chœur.
	_poser(bc, decors["candelabre"], 2.2, 4.4)                               # Candélabres disposés en cercle autour du chœur.
	_poser(bc, decors["candelabre"], 7.8, 4.4)
	_poser(bc, decors["banc"], 2.1, 7.6)                                     # Bancs reculés pour dégager la croisée.
	_poser(bc, decors["banc"], 7.9, 7.6)
	_plante(bc, decors["gueridon"], decors["fleur_b"], 1.3, 3.2)             # Fleurs bleues et dorées partout le long des murs.
	_plante(bc, decors["gueridon"], decors["fleur_b"], 8.7, 3.2)
	_plante(bc, decors["gueridon"], decors["fleur_j"], 1.3, 9.8)
	_plante(bc, decors["gueridon"], decors["fleur_j"], 8.7, 9.8)
	_poser(bc, pnj["heros"], 5.0, 9.6)                                       # Le héros au centre de la croisée.

	ac = _fond_auberge(pierre_pierrelune=True)                               # Taverne de Pierrelune autour d'un foyer central.
	_poser_sol(ac, decors["tapis_dore"], 4.0, 5.2)                           # Grand tapis chaud au centre de la salle.
	for fx in (3.5, 7.5):                                                    # Fenêtres du mur nord.
		_poser(ac, decors["fenetre"], fx, 1.7)
	_poser(ac, pnj["gaspard"], 2.2, 3.0)                                     # Comptoir en L à gauche avec Maître Gaspard.
	_comptoir(ac, decors["comptoir"], 1.2, 4.0, 3)
	_poser(ac, decors["candelabre"], 5.0, 5.8)                               # Grand candélabre / brasero de veillée au centre.
	_poser(ac, decors["table_ronde"], 7.8, 4.6)                              # Table des carriers chanteurs à droite.
	_poser(ac, decors["bougie"], 7.8, 3.6)
	_poser(ac, pnj["mathurin"], 7.8, 5.8)                                    # Mathurin près du coin chant.
	_poser(ac, decors["table_longue"], 3.0, 8.0)                             # Table commune devant le foyer.
	_poser(ac, pnj["jin"], 1.8, 8.2)                                         # Jin assis/debout près de la table.
	_poser(ac, decors["caisse"], 8.4, 8.0)                                   # Coin de Nori avec caisses et marchandises (proposé par Claude).
	_poser(ac, pnj["nori"], 7.2, 8.2)
	_plante(ac, decors["gueridon"], decors["fleur_r"], 1.3, 9.8)             # Plantes pour ne laisser aucun recoin vide.
	_plante(ac, decors["gueridon"], decors["fleur_b"], 8.7, 9.8)
	_poser(ac, pnj["heros"], 5.0, 9.6)                                       # Le héros qui rejoint le foyer.
	_assembler_duo(bc, ac, "plan_c.png")                                     # Sauvegarde le plan C en 960 x 540.


# Renvoie une pastille de légende courte posée sur la maquette 960 x 540.
def _etiquette(x: int, y: int, ref: str, titre: str, detail: str, couleur_ref: str = VERT) -> str:
	return (                                                                 # Étiquette lisible avec bord doré.
		f'<div style="position:absolute;left:{x}px;top:{y}px;max-width:225px;'
		f'padding:6px 10px;background:{FOND};border:1px solid {BORD_OR};border-radius:6px;'
		f'box-shadow:0 2px 8px rgba(0,0,0,0.6);line-height:1.3">'
		f'<div style="font-size:11px;font-weight:700;color:{couleur_ref}">{ref}</div>'
		f'<div style="font-size:13px;font-weight:700;color:{OR}">{titre}</div>'
		f'<div style="font-size:11px;color:{TEXTE}">{detail}</div></div>'
	)


# Renvoie le bandeau supérieur rappelant le nom de la proposition et la règle d'Issouf.
def _bandeau(titre: str, regle: str) -> str:
	return (                                                                 # Bandeau en haut de la scène 960 x 540.
		f'<div style="position:absolute;left:14px;right:14px;top:10px;'
		f'padding:7px 14px;background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;gap:12px">'
		f'<b style="font-size:14px;color:{OR}">{titre}</b>'
		f'<span style="font-size:11px;color:{TEXTE_PALE}">{regle}</span></div>'
	)


# Renvoie la barre du bas résumant les deux intérieurs et les mentions « proposé par Claude ».
def _barre_bas(elements: tuple) -> str:
	puces = "".join(                                                         # Construit une puce compacte par repère clé.
		f'<div style="flex:1;background:{CASE};border:1px solid {BORD};border-radius:5px;padding:5px 8px">'
		f'<div style="font-size:10px;font-weight:700;color:{coul}">{ref}</div>'
		f'<div style="font-size:12px;font-weight:700;color:{OR}">{nom}</div>'
		f'<div style="font-size:11px;color:{TEXTE_PALE}">{info}</div></div>'
		for ref, nom, info, coul in elements
	)
	return (                                                                 # Barre fixe en bas de l'écran 960 x 540.
		f'<div style="position:absolute;left:14px;right:14px;bottom:10px;'
		f'display:flex;gap:8px">{puces}</div>'
	)


# Assemble la vraie image générée avec les légendes superposées.
def _scene(image: str, contenu: str) -> str:
	fond_img = (                                                             # Vraie image 960 x 540 générée à partir des sprites LPC du jeu.
		f'<img src="images/interieur_basilique_auberges/{image}" alt="" '
		f'style="position:absolute;inset:0;width:960px;height:540px;object-fit:cover;image-rendering:pixelated">'
	)
	return f.ecran(fond_img + contenu, NOIR, voile=False)                    # Renvoie l'écran complet sans voile parasite.


# Dessine la proposition A : nef royale symétrique & taverne de pierre en grande tablée.
def _maquette_a() -> str:
	bandeau = _bandeau(                                                      # Bandeau de la proposition A.
		"A · Nef royale à allée large & Taverne de pierre en grande tablée",
		"Gauche : Basilique (Hautegarde) · Droite : Auberge (Pierrelune / Hautegarde)",
	)
	etiquettes = (                                                           # Légendes courtes des deux intérieurs du plan A.
		_etiquette(16, 62, "Bible · Hautegarde", "Nef de la Basilique", "Bannières blanches, tapis rouge royal, Séraphin et Kenji.", VERT)
		+ _etiquette(245, 220, "Règle d'Issouf", "Allée centrale large", "Bancs espacés et fleurs dans chaque coin : jamais vide.", VERT)
		+ _etiquette(500, 62, "Bible · Pierrelune", "Taverne de pierre", "Maître Gaspard au comptoir, Mathurin et Jin à la grande tablée.", VERT)
		+ _etiquette(715, 220, "Proposé par Claude", "Boutique de Nori & Ambiance", "Coin de Nori, lanternes bleues et chants des carriers.", BLEU)
	)
	barre = _barre_bas((                                                     # Synthèse en pied d'image.
		("Bible · Hautegarde", "Basilique (Quartier haut)", "Chœur surélevé, Séraphin & Kenji", VERT),
		("Proposé par Claude", "Sons Basilique", "Cuivres fiers et cloches solennelles", BLEU),
		("Bible · Pierrelune", "Salle commune Auberge", "Grande tablée, Gaspard, Mathurin, Jin", VERT),
		("Proposé par Claude", "Boutique de Nori", "Équipement des carriers + lanternes bleues", BLEU),
	))
	return _scene("plan_a.png", bandeau + etiquettes + barre)                # Renvoie la scène A complète.


# Dessine la proposition B : nef à chapelles latérales & auberge à alcôves et coin de Nori.
def _maquette_b() -> str:
	bandeau = _bandeau(                                                      # Bandeau de la proposition B.
		"B · Nef à chapelles latérales & Auberge chaleureuse en alcôves",
		"Circulation très large · Tables rondes séparées pour les groupes",
	)
	etiquettes = (                                                           # Légendes courtes des deux intérieurs du plan B.
		_etiquette(16, 62, "Bible · Hautegarde", "Chœur & Chapelles", "Archives sacrées à gauche, offrandes fleuries à droite.", VERT)
		+ _etiquette(245, 220, "Règle d'Issouf", "Espace fluide", "Grande allée dégagée entre les bancs et le lutrin de Kenji.", VERT)
		+ _etiquette(500, 62, "Bible · Auberges", "Comptoir central & Alcôves", "Tables rondes séparées pour Mathurin, Jin et les voyageurs.", VERT)
		+ _etiquette(715, 220, "Proposé par Claude", "Étal de Nori & Soirée", "Vente de cotte de mailles, eau de source et mise en scène.", BLEU)
	)
	barre = _barre_bas((                                                     # Synthèse en pied d'image.
		("Bible · Hautegarde", "Nef à chapelles", "Bibliothèque, offrandes, Séraphin", VERT),
		("Règle d'Issouf", "Villes en 2-3 cartes", "Hautegarde coupée en Quartier haut / bas", VERT),
		("Bible · Pierrelune", "Auberge en alcôves", "Comptoir central et tables rondes", VERT),
		("Proposé par Claude", "Boutique de Nori", "Caisse et étal intégrés en haut à droite", BLEU),
	))
	return _scene("plan_b.png", bandeau + etiquettes + barre)                # Renvoie la scène B complète.


# Dessine la proposition C : nef en croix lumineuse & taverne vivante autour du foyer.
def _maquette_c() -> str:
	bandeau = _bandeau(                                                      # Bandeau de la proposition C.
		"C · Nef en croix lumineuse & Taverne vivante autour du foyer",
		"Chœur bleuté dégagé · Grande veillée conviviale au centre de l'auberge",
	)
	etiquettes = (                                                           # Légendes courtes des deux intérieurs du plan C.
		_etiquette(16, 62, "Bible · Hautegarde", "Croisée lumineuse", "Candélabres en cercle, double tapis bleu/or, Séraphin et Kenji.", VERT)
		+ _etiquette(245, 220, "Règle d'Issouf", "Murs garnis", "Fleurs bleues et dorées partout : aucun recoin nu.", VERT)
		+ _etiquette(500, 62, "Proposé par Claude", "Veillée autour du foyer", "Brasero central, chants graves des carriers et récits du soir.", BLEU)
		+ _etiquette(715, 220, "Bible + Claude", "Comptoir en L & Nori", "Gaspard à gauche, Mathurin au chant, coin de Nori en bas.", BLEU)
	)
	barre = _barre_bas((                                                     # Synthèse en pied d'image.
		("Bible · Hautegarde", "Nef en croix", "Chœur bleuté et bancs reculés", VERT),
		("Proposé par Claude", "Mise en scène cité", "Bannières blanches en haut, cloches", BLEU),
		("Proposé par Claude", "Jour / Nuit Pierrelune", "Chariots le jour, braseros la nuit", BLEU),
		("Règle d'Issouf", "Jamais de carte vide", "Plantes, tonneaux et bougies partout", VERT),
	))
	return _scene("plan_c.png", bandeau + etiquettes + barre)                # Renvoie la scène C complète.


# Enveloppe une scène 960 x 540 dans le cadre responsive du site des choix.
def _cadre(ecran: str) -> str:
	return f'<div class="cadre"><div class="echelle">{ecran}</div></div>'   # Réduit l'écran 960 x 540 à la largeur du site.


# Renvoie la page « Hautegarde & Pierrelune : Basilique et Auberges (intérieurs) » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C mélangeables.
		"id": "interieur_basilique_auberges",                                # Identifiant unique demandé pour la page.
		"nom": "Hautegarde & Pierrelune : Basilique et Auberges",            # Nom court affiché dans le menu du site.
		"titre": "Hautegarde & Pierrelune : Basilique et Auberges (intérieurs)",   # Grand titre affiché en haut de la page.
		"intro": (                                                           # Rappel de la bible, des règles d'Issouf et des mentions « proposé par Claude ».
			"D'après bible/ch1_lieux.md (« 2. Hautegarde » et « 3. Pierrelune ») : à gauche la nef de la Basilique "
			"(Quartier haut de Hautegarde, bannières blanches, Séraphin et Kenji) ; à droite la salle commune de "
			"l'auberge (Taverne de pierre de Pierrelune avec Maître Gaspard, le vieux Mathurin, Jin à l'Acte II et "
			"les carriers chanteurs). Règles d'Issouf respectées : grandes villes découpées en 2 ou 3 cartes "
			"(quartiers), rues et allées larges, et aucune carte jamais vide (plantes, tapis et décor partout). "
			"Marqué « proposé par Claude » dans la bible : la boutique de Nori, la mise en scène de Hautegarde et "
			"Pierrelune, les cuivres/cloches près de la Basilique, les chants/braseros nocturnes et les coffres secrets. "
			"Propositions A, B, C mélangeables (ex. Basilique A + Auberge B)."
		),
		"choisir": [                                                         # Les trois propositions A, B, C.
			p(
				"A",
				"Nef royale à allée large & Taverne de pierre en grande tablée",
				"Ce qui est bien : lecture immédiate dès l'entrée dans les deux lieux, grande tablée conviviale pour "
				"les carriers et coin de Nori bien séparé. "
				"Ce qui est moins bien : disposition classique très symétrique.",
				_cadre(_maquette_a()),
			),
			p(
				"B",
				"Nef à chapelles latérales & Auberge chaleureuse en alcôves",
				"Ce qui est bien : beaucoup de place pour circuler dans la nef, alcôves calmes pour parler à "
				"Mathurin ou Jin, et étal de Nori bien visible près du comptoir. "
				"Ce qui est moins bien : moins d'ambiance de grande tablée collective.",
				_cadre(_maquette_b()),
			),
			p(
				"C",
				"Nef en croix lumineuse & Taverne vivante autour du foyer",
				"Ce qui est bien : chœur très lumineux et dégagé dans la Basilique, et vraie ambiance de veillée "
				"autour du brasero à Pierrelune (chants et histoires de nuit). "
				"Ce qui est moins bien : le comptoir en L sur le côté attire un peu moins l'œil au premier pas.",
				_cadre(_maquette_c()),
			),
		],
	}]
