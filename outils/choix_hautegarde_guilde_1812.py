# choix_hautegarde_guilde_1812.py : maquettes du 18/12 pour « Hautegarde : la Guilde des Arpenteurs (intérieur) ».

from PIL import Image, ImageDraw                                             # Pour dessiner les fonds et coller les vrais sprites du jeu.
import fabriquer_choix as f                                                  # Couleurs et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "hautegarde_guilde"                                # Dossier cible des images générées pour cette page.
LPC = f.LPC                                                                  # Raccourci vers les planches graphiques LPC du projet.

NOIR = "#120f1a"                                                             # Fond opaque des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond sombre semi-transparent pour lire les légendes.
BORD_OR = "#dab867"                                                          # Bord doré des encadrés principaux.
OR = "#f2cc73"                                                               # Or vif des titres et des repères.
CASE = "#1c1726"                                                             # Fond d'une pastille de légende.
BORD = "#3d3350"                                                             # Bord discret d'une pastille.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
VERT = "#9ee88c"                                                             # Vert des repères d'éléments validés.
BLEU = "#8cc8ff"                                                             # Bleu doux pour signaler ce qui est proposé par Claude.


# Découpe un rectangle précis dans une planche LPC.
def _decouper(planche: Image.Image, x: int, y: int, l: int, h: int) -> Image.Image:
	return planche.crop((x, y, x + l, y + h))                                # Extrait la zone demandée sans modifier la planche.


# Pose un sprite centré sur une case (cx, cy) dans une toile 640 x 360 (cases de 32 px).
def _poser(toile: Image.Image, sprite: Image.Image, cx: float, cy: float) -> None:
	px = int(cx * 32 - sprite.width // 2)                                    # Centre horizontalement le sprite sur la case.
	py = int(cy * 32 - sprite.height)                                        # Aligne le bas du sprite sur la ligne de sol de la case.
	toile.alpha_composite(sprite, (px, py))                                  # Colle le sprite avec sa transparence.


# Pose un tapis ou un décor plat à partir de son coin haut-gauche en cases.
def _poser_sol(toile: Image.Image, sprite: Image.Image, cx: float, cy: float) -> None:
	toile.alpha_composite(sprite, (int(cx * 32), int(cy * 32)))              # Colle l'élément plat directement sur le sol ou le mur.


# Dessine le parquet en bois chaud et les murs de pierre de la Guilde (toile 640 x 360).
def _fond_guilde(pierre_forge: tuple = None) -> Image.Image:
	toile = Image.new("RGBA", (640, 360), (58, 40, 28, 255))                 # Fond bois sombre de base.
	dessin = ImageDraw.Draw(toile)                                           # Outil de dessin pour tracer les lattes et les murs.
	for y in range(64, 360, 16):                                             # Trace des lattes de parquet horizontales régulières.
		teinte = (88, 60, 40, 255) if (y // 16) % 2 == 0 else (78, 52, 34, 255)   # Alterne deux nuances de bois chaud.
		dessin.rectangle([0, y, 640, y + 15], fill=teinte)                   # Remplit la bande de parquet.
		dessin.line([(0, y), (640, y)], fill=(52, 34, 22, 255), width=1)     # Joint fin entre deux lattes.
	for y in range(64, 360, 32):                                             # Ajoute des joints verticaux décalés sur le parquet.
		decal = 24 if (y // 32) % 2 == 0 else 0                              # Décale d'une rangée sur deux.
		for x in range(decal, 640, 48):                                      # Espacement régulier des planches.
			dessin.line([(x, y), (x, y + 16)], fill=(56, 37, 24, 255), width=1)   # Trait vertical discret.
	if pierre_forge:                                                         # Si un coin forge est défini, dalle ce coin en pierre grise.
		x0, y0, x1, y1 = pierre_forge                                        # Coordonnées en pixels de la zone de forge.
		dessin.rectangle([x0, y0, x1, y1], fill=(74, 72, 78, 255))           # Fond pierre grise anti-feu.
		for py in range(y0, y1, 16):                                         # Quadrillage des dalles de pierre.
			dessin.line([(x0, py), (x1, py)], fill=(52, 50, 56, 255), width=1)   # Joint horizontal.
		for px in range(x0, x1, 24):                                         # Joints verticaux des dalles.
			dessin.line([(px, y0), (px, y1)], fill=(52, 50, 56, 255), width=1)   # Joint vertical.
	dessin.rectangle([0, 0, 640, 54], fill=(64, 58, 70, 255))                # Mur du fond en pierre de Hautegarde.
	dessin.rectangle([0, 54, 640, 64], fill=(48, 32, 22, 255))               # Plinthe en bois sombre le long du mur.
	dessin.rectangle([0, 0, 12, 360], fill=(48, 32, 22, 255))                # Bordure murale gauche.
	dessin.rectangle([628, 0, 640, 360], fill=(48, 32, 22, 255))             # Bordure murale droite.
	dessin.rectangle([280, 336, 360, 360], fill=(96, 68, 44, 255))           # Seuil de la grande porte d'entrée en bas au centre.
	return toile                                                             # Renvoie la toile prête à recevoir les meubles et PNJ.


# Assemble un comptoir horizontal de N cases en bois sombre (bout gauche, milieux, bout droit).
def _comptoir(toile: Image.Image, morceaux: tuple, cx: float, cy: float, largeur: int) -> None:
	g, m, d = morceaux                                                       # Bout gauche, morceau central, bout droit.
	for i in range(largeur):                                                 # Pose chaque tronçon côte à côte.
		morceau = g if i == 0 else (d if i == largeur - 1 else m)            # Choisit le bon morceau selon la position.
		_poser(toile, morceau, cx + i + 0.5, cy)                             # Pose le tronçon sur sa case.


# Pose des fleurs en pot sur un guéridon ou au sol pour garder la salle vivante.
def _plante(toile: Image.Image, pot: Image.Image, fleur: Image.Image, cx: float, cy: float) -> None:
	_poser(toile, pot, cx, cy)                                               # Pose le support ou guéridon.
	_poser(toile, fleur, cx, cy - 0.35)                                      # Pose les fleurs juste au-dessus.


# Génère les 3 plans de la Guilde (960 x 540) dans images/hautegarde_guilde/ avec les vrais sprites.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	bois = Image.open(LPC / "interieurs" / "meubles_bois" / "dark-wood_4.png").convert("RGBA")   # Planche des meubles en bois sombre.
	maison = Image.open(LPC / "interieurs" / "maison_decorations" / "LPC_house_interior_0" / "LPC_house_interior" / "interior.png").convert("RGBA")   # Décorations murales et placards.
	chateau = Image.open(LPC / "interieurs" / "chateau" / "castle_2.png").convert("RGBA")        # Tapis rouge, candélabre, bougie, tableau.
	forgeron = Image.open(LPC / "metiers" / "forgeron" / "lpc-blacksmith" / "lpc-blacksmith" / "blacksmith-smelter.png").convert("RGBA")   # Forge, enclume, établi, armes.
	sols = Image.open(LPC / "interieurs" / "sols" / "lpc-floors" / "lpc-floors" / "floors.png").convert("RGBA")   # Tapis variés.
	panneaux = Image.open(LPC / "batiments" / "panneaux_tombes_epouvantail" / "signpost-outsidestuff_0.png").convert("RGBA")   # Tableau des quêtes.
	fenetres = Image.open(LPC / "batiments" / "portes_fenetres" / "lpc-windows-doors-v2" / "lpc-windows-doors-v2" / "windows-doors.png").convert("RGBA")   # Fenêtres.
	fleurs = Image.open(LPC / "decors" / "fleurs" / "fleurs_couleurs.png").convert("RGBA")       # Fleurs pour garnir les coins.
	chats = Image.open(LPC / "animaux" / "chats_bluecarrot" / "chats.png").convert("RGBA")       # Planche des chats (roux à x=256).

	decors = {                                                               # Dictionnaire des vrais décors découpés d'après catalogue_decors.gd.
		"comptoir": (_decouper(bois, 96, 12, 32, 46), _decouper(bois, 112, 12, 32, 46), _decouper(bois, 128, 12, 32, 46)),   # Comptoir de Garance.
		"table_longue": _decouper(bois, 0, 233, 96, 43),                     # Grande table de briefing.
		"table_ronde": _decouper(bois, 225, 227, 63, 54),                    # Table ronde d'archives.
		"banc": _decouper(bois, 328, 258, 80, 25),                           # Banc en bois sombre.
		"chaise": _decouper(bois, 387, 480, 26, 32),                         # Chaise en bois.
		"placard_livres": _decouper(maison, 32, 192, 32, 64),                # Bibliothèque contre le mur.
		"placard": _decouper(maison, 0, 192, 32, 64),                        # Placard d'archives.
		"gueridon": _decouper(maison, 416, 64, 32, 32),                      # Petit guéridon pour les plantes.
		"carte_murale": _decouper(maison, 289, 66, 31, 30),                  # Cartes épinglées au mur.
		"epees": _decouper(maison, 226, 3, 30, 26),                          # Épées croisées au mur.
		"bouclier": _decouper(maison, 263, 36, 18, 22),                      # Bouclier mural.
		"tonneau": _decouper(maison, 421, 1, 26, 31),                        # Tonneau debout.
		"caisse": _decouper(maison, 96, 261, 32, 56),                        # Haute caisse cerclée.
		"tapis_rouge": _decouper(chateau, 0, 128, 96, 96),                   # Grand tapis rouge d'accueil.
		"tapis_dore": _decouper(sols, 880, 82, 64, 60),                      # Tapis doré.
		"tapis_bleu": _decouper(sols, 0, 897, 95, 31),                       # Long tapis bleu.
		"candelabre": _decouper(chateau, 64, 455, 32, 71),                   # Grand candélabre.
		"bougie": _decouper(chateau, 171, 545, 10, 21),                      # Bougie de table.
		"fenetre": _decouper(fenetres, 225, 289, 30, 44),                    # Fenêtre à rideaux.
		"tableau_contrats": _decouper(panneaux, 33, 32, 30, 32).resize((46, 48), Image.NEAREST),   # Grand tableau des contrats.
		"forge": _decouper(forgeron, 64, 6, 64, 122),                        # Four de forge d'Ulric.
		"foyer": _decouper(forgeron, 64, 352, 64, 64),                       # Braises allumées de la forge.
		"enclume": _decouper(forgeron, 331, 419, 46, 27),                    # Enclume d'Ulric.
		"bac_trempe": _decouper(forgeron, 513, 416, 62, 32),                 # Bac d'eau de trempe.
		"etabli": _decouper(forgeron, 322, 480, 61, 64),                     # Établi couvert d'outils.
		"ratelier": _decouper(forgeron, 384, 483, 63, 61),                   # Râtelier d'armes.
		"fleur_r": _decouper(fleurs, 0, 0, 32, 32),                          # Fleurs rouges.
		"fleur_j": _decouper(fleurs, 0, 32, 32, 32),                         # Fleurs jaunes.
		"fleur_b": _decouper(fleurs, 0, 64, 32, 32),                         # Fleurs bleues.
		"chat_range": _decouper(chats, 256, 64, 32, 32),                     # Vrai chat roux « Rang-E » (proposé par Claude).
	}

	pnj = {                                                                  # Vrais sprites des personnages du jeu (64 x 64).
		"heros": f.sprite_dossier(LPC / "personnages" / "hero1" / "standard" / "idle", rangee=2, taille=64),   # Le héros.
		"garance": f.sprite_dossier(LPC / "personnages" / "pnj" / "mira" / "standard" / "walk", rangee=2, taille=64),   # Garance (greffière).
		"ulric": f.sprite_dossier(LPC / "personnages" / "pnj" / "bram" / "standard" / "walk", rangee=2, taille=64),     # Ulric (forgeron).
		"kaito": f.sprite_dossier(LPC / "personnages" / "pnj" / "jin" / "standard" / "walk", rangee=2, taille=64),      # Kaito (proposé par Claude).
		"riku": f.sprite_dossier(LPC / "personnages" / "pnj" / "sept" / "standard" / "walk", rangee=2, taille=64),      # Riku (proposé par Claude).
	}

	# --- Plan A : Trois pôles symétriques (Garance à gauche, Tableau + Rang-E au centre, Ulric à droite) ---
	a = _fond_guilde(pierre_forge=(420, 56, 628, 224))                       # Coin pierre pour la forge d'Ulric en haut à droite.
	_poser_sol(a, decors["tapis_rouge"], 8.5, 4.2)                           # Grand tapis central devant l'accueil.
	_poser_sol(a, decors["tapis_bleu"], 8.5, 7.6)                            # Tapis bleu vers la porte d'entrée.
	for fx in (3.0, 7.5, 12.5, 17.0):                                        # Fenêtres le long du mur du fond.
		_poser(a, decors["fenetre"], fx, 1.7)
	_poser(a, decors["placard_livres"], 1.5, 2.2)                            # Archives derrière Garance.
	_poser(a, decors["placard"], 2.6, 2.2)
	_poser(a, decors["carte_murale"], 5.2, 1.6)                              # Carte du monde derrière le comptoir.
	_poser(a, pnj["garance"], 4.0, 3.3)                                      # Garance derrière son comptoir.
	_comptoir(a, decors["comptoir"], 2.0, 4.2, 4)                            # Comptoir de Garance.
	_poser(a, decors["tableau_contrats"], 10.0, 2.8)                         # Grand tableau des contrats au centre.
	_poser(a, decors["chat_range"], 10.0, 1.8)                               # Le chat Rang-E dort tout en haut du tableau.
	_poser(a, decors["epees"], 8.4, 1.5)                                     # Armes décoratives autour du tableau.
	_poser(a, decors["bouclier"], 11.6, 1.5)
	_poser(a, decors["forge"], 15.0, 3.5)                                    # Forge allumée d'Ulric.
	_poser(a, decors["foyer"], 15.0, 3.5)
	_poser(a, decors["enclume"], 17.2, 3.8)                                  # Enclume d'Ulric.
	_poser(a, pnj["ulric"], 16.0, 4.1)                                       # Ulric au travail.
	_poser(a, decors["bac_trempe"], 18.4, 3.1)                               # Bac de trempe.
	_poser(a, decors["etabli"], 17.8, 5.8)                                   # Établi d'outils.
	_poser(a, decors["ratelier"], 14.3, 6.0)                                 # Râtelier d'armes.
	_poser(a, decors["table_ronde"], 3.5, 8.2)                               # Coin des cartes de Kaito en bas à gauche.
	_poser(a, decors["bougie"], 3.5, 7.2)
	_poser(a, pnj["kaito"], 2.0, 8.0)                                        # Kaito devant ses cartes.
	_poser(a, decors["table_longue"], 15.8, 8.6)                             # Table des novices en bas à droite.
	_poser(a, decors["banc"], 15.8, 9.4)
	_poser(a, pnj["riku"], 14.0, 8.8)                                        # Riku « le Caillou ».
	_poser(a, pnj["heros"], 10.0, 9.2)                                       # Le héros qui entre dans la Guilde.
	_plante(a, decors["gueridon"], decors["fleur_r"], 1.3, 6.2)              # Plantes pour ne laisser aucun coin vide.
	_plante(a, decors["gueridon"], decors["fleur_j"], 18.7, 9.8)
	_plante(a, decors["gueridon"], decors["fleur_b"], 7.2, 3.1)
	_poser(a, decors["candelabre"], 12.8, 3.2)                               # Candélabre près du tableau.
	a.resize((960, 540), Image.NEAREST).save(DOSSIER_DEST / "plan_a.png")    # Sauvegarde le plan A en 960 x 540.

	# --- Plan B : Comptoir central d'accueil et deux ailes (Archives à gauche, Forge à droite) ---
	b = _fond_guilde(pierre_forge=(430, 56, 628, 330))                       # Toute l'aile droite est dallée pour la forge.
	_poser_sol(b, decors["tapis_dore"], 9.0, 4.8)                            # Tapis doré sous le comptoir central.
	_poser_sol(b, decors["tapis_bleu"], 8.5, 7.8)                            # Tapis d'entrée.
	for fx in (3.0, 8.0, 12.0, 17.0):                                        # Fenêtres du mur nord.
		_poser(b, decors["fenetre"], fx, 1.7)
	_poser(b, pnj["garance"], 10.0, 4.2)                                     # Garance au centre de la salle.
	_comptoir(b, decors["comptoir"], 8.0, 5.2, 4)                            # Comptoir central face à l'entrée.
	_poser(b, decors["tableau_contrats"], 10.0, 2.7)                         # Tableau des contrats juste derrière elle.
	_poser(b, decors["chat_range"], 10.0, 1.7)                               # Chat Rang-E en haut du tableau.
	_poser(b, decors["placard_livres"], 1.5, 2.2)                            # Aile gauche : archives de Kaito.
	_poser(b, decors["placard_livres"], 2.7, 2.2)
	_poser(b, decors["carte_murale"], 4.3, 1.6)
	_poser(b, decors["table_ronde"], 3.5, 5.4)                               # Table des cartes.
	_poser(b, decors["bougie"], 3.5, 4.4)
	_poser(b, pnj["kaito"], 2.0, 5.2)                                        # Kaito dans son aile d'archives.
	_poser(b, decors["table_longue"], 3.6, 8.8)                              # Table des novices à gauche.
	_poser(b, pnj["riku"], 5.8, 8.7)                                         # Riku qui attend un contrat.
	_poser(b, decors["forge"], 16.0, 3.6)                                    # Aile droite : forge d'Ulric.
	_poser(b, decors["foyer"], 16.0, 3.6)
	_poser(b, decors["enclume"], 16.2, 5.8)                                  # Enclume au centre de l'aile droite.
	_poser(b, pnj["ulric"], 14.8, 5.6)                                       # Ulric près de son enclume.
	_poser(b, decors["etabli"], 18.2, 5.2)                                   # Établi d'outils.
	_poser(b, decors["ratelier"], 14.6, 8.4)                                 # Râtelier d'armes en bas à droite.
	_poser(b, decors["tonneau"], 18.4, 8.2)                                  # Tonneau de trempe / réserve.
	_poser(b, pnj["heros"], 10.0, 9.2)                                       # Le héros devant le comptoir central.
	_plante(b, decors["gueridon"], decors["fleur_b"], 1.4, 9.6)              # Plantes dans les coins.
	_plante(b, decors["gueridon"], decors["fleur_r"], 7.0, 3.0)
	_plante(b, decors["gueridon"], decors["fleur_j"], 12.8, 3.0)
	b.resize((960, 540), Image.NEAREST).save(DOSSIER_DEST / "plan_b.png")    # Sauvegarde le plan B en 960 x 540.

	# --- Plan C : Hall vivant en L (Accueil + Tableau à gauche, Grande table au centre, Forge en retrait) ---
	c = _fond_guilde(pierre_forge=(435, 56, 628, 235))                       # Alcôve de forge en retrait en haut à droite.
	_poser_sol(c, decors["tapis_rouge"], 8.6, 5.2)                           # Grand tapis sous la salle commune.
	for fx in (3.0, 8.5, 13.0, 17.5):                                        # Fenêtres du mur nord.
		_poser(c, decors["fenetre"], fx, 1.7)
	_poser(c, decors["tableau_contrats"], 2.3, 2.8)                          # Tableau des contrats dès l'entrée à gauche.
	_poser(c, decors["chat_range"], 2.3, 1.8)                                # Chat Rang-E tout en haut du tableau.
	_poser(c, decors["carte_murale"], 4.2, 1.6)                              # Cartes près du comptoir.
	_poser(c, pnj["garance"], 5.2, 3.3)                                      # Garance à son comptoir.
	_comptoir(c, decors["comptoir"], 3.5, 4.2, 4)                            # Comptoir le long du côté gauche.
	_poser(c, decors["placard_livres"], 1.6, 7.2)                            # Coin de Kaito en bas à gauche.
	_poser(c, decors["table_ronde"], 3.6, 8.6)
	_poser(c, decors["bougie"], 3.6, 7.6)
	_poser(c, pnj["kaito"], 2.0, 8.6)
	_poser(c, decors["table_longue"], 10.2, 6.2)                             # Grande table de guilde au centre.
	_poser(c, decors["banc"], 10.2, 7.1)
	_poser(c, decors["bougie"], 10.2, 5.2)
	_poser(c, pnj["riku"], 12.2, 6.2)                                        # Riku assis/debout près de la grande table.
	_poser(c, decors["epees"], 10.2, 1.5)                                    # Trophées muraux au centre.
	_poser(c, decors["candelabre"], 8.4, 2.8)
	_poser(c, decors["forge"], 15.8, 3.5)                                    # Alcôve d'Ulric en retrait en haut à droite.
	_poser(c, decors["foyer"], 15.8, 3.5)
	_poser(c, decors["enclume"], 17.8, 4.1)
	_poser(c, pnj["ulric"], 16.5, 4.3)
	_poser(c, decors["etabli"], 18.0, 6.4)
	_poser(c, decors["ratelier"], 15.2, 6.5)
	_poser(c, decors["caisse"], 18.4, 9.2)                                   # Caisses et tonneaux en bas à droite.
	_poser(c, decors["tonneau"], 17.3, 9.3)
	_poser(c, pnj["heros"], 10.0, 9.4)                                       # Le héros dans le hall.
	_plante(c, decors["gueridon"], decors["fleur_j"], 6.8, 3.0)              # Plantes pour habiller tout le hall.
	_plante(c, decors["gueridon"], decors["fleur_r"], 13.6, 9.6)
	_plante(c, decors["gueridon"], decors["fleur_b"], 1.3, 4.6)
	c.resize((960, 540), Image.NEAREST).save(DOSSIER_DEST / "plan_c.png")    # Sauvegarde le plan C en 960 x 540.


# Renvoie une pastille de légende courte placée sur le plan de la Guilde.
def _etiquette(x: int, y: int, ref: str, titre: str, detail: str, couleur: str = OR) -> str:
	return (                                                                 # Étiquette lisible posée près de la zone décrite.
		f'<div style="position:absolute;left:{x}px;top:{y}px;max-width:245px;'
		f'padding:5px 9px;background:{FOND};border:1px solid {BORD_OR};border-radius:6px;'
		f'box-shadow:0 2px 8px rgba(0,0,0,0.65);line-height:1.25">'
		f'<div style="font-size:10px;font-weight:700;color:{couleur}">{ref}</div>'
		f'<div style="font-size:12px;font-weight:700;color:{OR}">{titre}</div>'
		f'<div style="font-size:10.5px;color:{TEXTE}">{detail}</div></div>'
	)


# Renvoie le bandeau supérieur rappelant le nom de la proposition et la règle de carte.
def _bandeau(titre: str, regle: str) -> str:
	return (                                                                 # Bandeau fixe en haut de la scène 960 x 540.
		f'<div style="position:absolute;left:14px;right:14px;top:10px;'
		f'padding:6px 12px;background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;gap:12px">'
		f'<b style="font-size:14px;color:{OR}">{titre}</b>'
		f'<span style="font-size:11.5px;color:{TEXTE_PALE}">{regle}</span></div>'
	)


# Assemble une image générée de la Guilde avec son bandeau et ses étiquettes courtes.
def _scene(image: str, contenu: str) -> str:
	fond = (                                                                 # Affiche le plan généré en 960 x 540 net en pixel art.
		f'<img src="images/hautegarde_guilde/{image}" alt="" '
		f'style="position:absolute;inset:0;width:960px;height:540px;image-rendering:pixelated">'
	)
	return f.ecran(fond + contenu, NOIR, voile=False)                        # Retourne l'écran sans voile sombre.


# Enveloppe une scène 960 x 540 dans le cadre responsive du site des choix.
def _cadre(ecran: str) -> str:
	return f'<div class="cadre"><div class="echelle">{ecran}</div></div>'   # Réduit l'écran 960 x 540 à la largeur du site.


# Dessine la maquette A : trois pôles symétriques.
def _maquette_a() -> str:
	bandeau = _bandeau(                                                      # Bandeau de la proposition A.
		"A · Hall en trois pôles symétriques",
		"Quartier haut de Hautegarde · Allée large au centre, plantes partout",
	)
	etiquettes = (                                                           # Légendes courtes des 5 zones du plan A.
		_etiquette(18, 62, "Bible · Garance", "Comptoir d'accueil", "Inscriptions Rang E, carte du monde et contrats.", VERT)
		+ _etiquette(358, 62, "Proposé par Claude", "Tableau + chat « Rang-E »", "Dort tout en haut : donne un coup de patte sur les contrats durs.", BLEU)
		+ _etiquette(695, 62, "Bible · Ulric", "Coin forge d'Ulric", "Forge allumée, enclume, améliorations et enchantements.", VERT)
		+ _etiquette(18, 430, "Proposé par Claude", "Coin cartes (Kaito)", "Vieux récits, cartes et plantes en pot.", BLEU)
		+ _etiquette(695, 430, "Proposé par Claude", "Table des novices (Riku)", "Point de rencontre devant le hall, jamais vide.", BLEU)
	)
	return _scene("plan_a.png", bandeau + etiquettes)                        # Renvoie la scène A complète.


# Dessine la maquette B : comptoir central et deux ailes.
def _maquette_b() -> str:
	bandeau = _bandeau(                                                      # Bandeau de la proposition B.
		"B · Comptoir central et deux ailes séparées",
		"Accueil au milieu · Archives calmes à gauche, forge bruyante à droite",
	)
	etiquettes = (                                                           # Légendes courtes des 5 zones du plan B.
		_etiquette(356, 62, "Bible + Proposé par Claude", "Garance, Tableau & « Rang-E »", "Accueil direct au centre en entrant dans le hall.", BLEU)
		+ _etiquette(18, 62, "Proposé par Claude", "Aile des cartes (Kaito)", "Bibliothèques, cartes murales et table ronde au calme.", BLEU)
		+ _etiquette(695, 62, "Bible · Ulric", "Aile forge d'Ulric", "Sol en pierre, four, enclume et râtelier d'armes.", VERT)
		+ _etiquette(18, 430, "Proposé par Claude", "Bancs des novices (Riku)", "Espace large pour circuler sans bloquer l'entrée.", BLEU)
		+ _etiquette(695, 430, "Règle d'Issouf", "Décor & plantes partout", "Râteliers, tonneaux, fleurs et tapis habillent les bords.", VERT)
	)
	return _scene("plan_b.png", bandeau + etiquettes)                        # Renvoie la scène B complète.


# Dessine la maquette C : hall vivant en L avec forge en retrait.
def _maquette_c() -> str:
	bandeau = _bandeau(                                                      # Bandeau de la proposition C.
		"C · Hall vivant en L et forge en retrait",
		"Grande table commune au centre · Forge d'Ulric isolée au fond à droite",
	)
	etiquettes = (                                                           # Légendes courtes des 5 zones du plan C.
		_etiquette(18, 62, "Bible + Proposé par Claude", "Tableau & « Rang-E » + Garance", "Tableau dès l'entrée, comptoir juste à côté.", BLEU)
		+ _etiquette(358, 222, "Règle d'Issouf", "Grande table commune", "Centre vivant avec bougies, trophées et Riku (proposé par Claude).", BLEU)
		+ _etiquette(695, 62, "Bible · Ulric", "Alcôve forge en retrait", "Chaleur et étincelles séparées des parchemins.", VERT)
		+ _etiquette(18, 430, "Proposé par Claude", "Coin cartes de Kaito", "Bibliothèque et table ronde au fond à gauche.", BLEU)
		+ _etiquette(695, 430, "Règle d'Issouf", "Réserves & fleurs", "Caisses, tonneaux et pots fleuris : aucun coin vide.", VERT)
	)
	return _scene("plan_c.png", bandeau + etiquettes)                        # Renvoie la scène C complète.


# Renvoie la page « Hautegarde : la Guilde des Arpenteurs (intérieur) » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C mélangeables.
		"id": "hautegarde_guilde",                                           # Identifiant unique demandé pour la page.
		"nom": "Hautegarde : Guilde des Arpenteurs",                         # Nom court affiché dans le menu du site.
		"titre": "Hautegarde : la Guilde des Arpenteurs (intérieur)",        # Grand titre affiché en haut de la page.
		"intro": (                                                           # Rappel des règles d'Issouf et des mentions « proposé par Claude ».
			"Règles déjà validées : les grandes villes comme Hautegarde sont découpées en 2 ou 3 cartes (quartiers) "
			"avec des rues larges ; ici la Guilde des Arpenteurs est l'intérieur principal du Quartier haut. "
			"Aucune carte n'est jamais vide : plantes, tapis, armes et meubles garnissent chaque coin tout en laissant "
			"des allées larges. Note : dans la bible, le chat « Rang-E », Kaito, Riku « le Caillou », la mise en scène "
			"bruyante de la Guilde ainsi que les traits de caractère de Garance et Ulric sont proposés par Claude. "
			"Voici 3 plans (mélangeables) faits avec les vrais sprites du jeu."
		),
		"choisir": [                                                         # Les trois propositions A, B, C.
			p(
				"A",
				"Hall en trois pôles symétriques (Garance · Tableau + Rang-E · Ulric)",
				"Ce qui est bien : tout se repère au premier coup d'œil dès la porte (Garance à gauche, le tableau "
				"et le chat Rang-E droit devant, Ulric à droite) avec une très large allée centrale. "
				"Ce qui est moins bien : les zones de Kaito et des novices sont plus près de la sortie.",
				_cadre(_maquette_a()),
			),
			p(
				"B",
				"Comptoir central d'accueil et deux ailes (Archives à gauche · Forge à droite)",
				"Ce qui est bien : Garance accueille directement au milieu de la salle, et la forge d'Ulric a sa "
				"propre aile en pierre loin des cartes de Kaito. "
				"Ce qui est moins bien : la circulation contourne le comptoir central.",
				_cadre(_maquette_b()),
			),
			p(
				"C",
				"Hall vivant en L avec grande table commune et forge en retrait",
				"Ce qui est bien : ambiance chaleureuse de hall de guilde (grande table centrale, trophées, "
				"bougies), tableau des contrats juste à l'entrée et forge d'Ulric bien isolée en alcôve. "
				"Ce qui est moins bien : il faut marcher un peu plus pour atteindre la forge.",
				_cadre(_maquette_c()),
			),
		],
	}]
