# choix_interieur_forge_ulric_1812.py : maquettes du 18/12 pour « Hautegarde : La Forge d'Ulric (intérieur) ».

from PIL import Image, ImageDraw                                             # Pour dessiner les sols/murs et coller les vrais sprites du jeu.
import fabriquer_choix as f                                                  # Couleurs et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "interieur_forge_ulric"                            # Dossier cible des images générées pour cette page.
LPC = f.LPC                                                                  # Raccourci vers les planches graphiques LPC du projet.

NOIR = "#120f1a"                                                             # Fond opaque des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond sombre semi-transparent pour lire les légendes.
BORD_OR = "#dab867"                                                          # Bord doré des encadrés principaux.
OR = "#f2cc73"                                                               # Or vif des titres et des repères.
CASE = "#1c1726"                                                             # Fond d'une pastille de légende.
BORD = "#3d3350"                                                             # Bord discret d'une pastille.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
VERT = "#9ee88c"                                                             # Vert des repères validés de la bible et des règles d'Issouf.
BLEU = "#8cc8ff"                                                             # Bleu doux pour signaler ce qui est proposé par Claude.


# Découpe un rectangle précis dans une planche LPC sans la modifier.
def _decouper(planche: Image.Image, x: int, y: int, l: int, h: int) -> Image.Image:
	return planche.crop((x, y, x + l, y + h))                                # Extrait la zone demandée aux coordonnées en pixels.


# Pose un sprite centré horizontalement et posé au sol sur la case (cx, cy) d'une toile 640 x 360.
def _poser(toile: Image.Image, sprite: Image.Image, cx: float, cy: float) -> None:
	px = int(cx * 32 - sprite.width // 2)                                    # Calcule le bord gauche centré sur la case.
	py = int(cy * 32 - sprite.height)                                        # Aligne le bas du sprite sur le sol de la case.
	toile.alpha_composite(sprite, (px, py))                                  # Colle le sprite avec sa transparence.


# Pose un tapis ou un objet plat depuis son coin haut-gauche en cases.
def _poser_sol(toile: Image.Image, sprite: Image.Image, cx: float, cy: float) -> None:
	toile.alpha_composite(sprite, (int(cx * 32), int(cy * 32)))              # Colle l'élément plat directement sur le sol.


# Dessine le sol (bois chaud + dallage pierre anti-feu) et les murs de pierre de la forge (640 x 360).
def _fond_forge(zones_pierre: tuple) -> Image.Image:
	toile = Image.new("RGBA", (640, 360), (58, 40, 28, 255))                 # Toile de base en bois sombre.
	dessin = ImageDraw.Draw(toile)                                           # Outil de tracé pour les lattes et les dalles.
	for y in range(64, 360, 16):                                             # Trace des lattes de parquet horizontales régulières.
		teinte = (86, 58, 38, 255) if (y // 16) % 2 == 0 else (76, 50, 32, 255)   # Alterne deux nuances de bois chaud.
		dessin.rectangle([0, y, 640, y + 15], fill=teinte)                   # Remplit la bande de parquet.
		dessin.line([(0, y), (640, y)], fill=(50, 33, 21, 255), width=1)     # Joint horizontal discret entre deux lattes.
	for y in range(64, 360, 32):                                             # Ajoute des joints verticaux décalés sur le parquet.
		decal = 24 if (y // 32) % 2 == 0 else 0                              # Décale une rangée sur deux pour un rendu naturel.
		for x in range(decal, 640, 48):                                      # Espacement régulier des planches.
			dessin.line([(x, y), (x, y + 16)], fill=(54, 36, 23, 255), width=1)   # Trait vertical entre deux planches.
	for x0, y0, x1, y1 in zones_pierre:                                      # Dalle en pierre grise chaque zone chaude définie.
		dessin.rectangle([x0, y0, x1, y1], fill=(74, 72, 78, 255))           # Fond pierre grise anti-feu.
		for py in range(y0, y1, 16):                                         # Trace les joints horizontaux des dalles.
			dessin.line([(x0, py), (x1, py)], fill=(52, 50, 56, 255), width=1)   # Joint horizontal sombre.
		for px in range(x0, x1, 24):                                         # Trace les joints verticaux des dalles.
			dessin.line([(px, y0), (px, y1)], fill=(52, 50, 56, 255), width=1)   # Joint vertical sombre.
		dessin.rectangle([x0, y0, x1, y1], outline=(46, 42, 48, 255), width=2)   # Bordure nette autour du dallage en pierre.
	dessin.rectangle([0, 0, 640, 54], fill=(64, 58, 70, 255))                # Mur du fond en pierre fortifiée de Hautegarde.
	dessin.rectangle([0, 54, 640, 64], fill=(48, 32, 22, 255))               # Plinthe en bois sombre le long du mur nord.
	dessin.rectangle([0, 0, 12, 360], fill=(48, 32, 22, 255))                # Bordure murale gauche.
	dessin.rectangle([628, 0, 640, 360], fill=(48, 32, 22, 255))             # Bordure murale droite.
	dessin.rectangle([280, 336, 360, 360], fill=(96, 68, 44, 255))           # Seuil large de la porte d'entrée en bas au centre.
	return toile                                                             # Renvoie la toile prête à recevoir les meubles et personnages.


# Assemble un comptoir horizontal de N cases en bois sombre (gauche, milieu, droite).
def _comptoir(toile: Image.Image, morceaux: tuple, cx: float, cy: float, largeur: int) -> None:
	g, m, d = morceaux                                                       # Récupère les trois morceaux du comptoir.
	for i in range(largeur):                                                 # Pose chaque tronçon côte à côte.
		morceau = g if i == 0 else (d if i == largeur - 1 else m)            # Choisit le bout gauche, le centre ou le bout droit.
		_poser(toile, morceau, cx + i + 0.5, cy)                             # Colle le tronçon sur sa case.


# Pose un pot de fleurs sur un guéridon pour garder la forge vivante sans coin vide.
def _plante(toile: Image.Image, pot: Image.Image, fleur: Image.Image, cx: float, cy: float) -> None:
	_poser(toile, pot, cx, cy)                                               # Pose le guéridon en bois.
	_poser(toile, fleur, cx, cy - 0.35)                                      # Pose les fleurs juste au-dessus du plateau.


# Génère les 3 plans de la Forge d'Ulric (960 x 540) dans images/interieur_forge_ulric/ avec les vrais sprites.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier de destination s'il n'existe pas encore.
	bois = Image.open(LPC / "interieurs" / "meubles_bois" / "dark-wood_4.png").convert("RGBA")   # Planche des meubles en bois sombre.
	maison = Image.open(LPC / "interieurs" / "maison_decorations" / "LPC_house_interior_0" / "LPC_house_interior" / "interior.png").convert("RGBA")   # Caisses, tonneaux, armes murales.
	chateau = Image.open(LPC / "interieurs" / "chateau" / "castle_2.png").convert("RGBA")        # Tapis rouge et candélabres.
	forgeron = Image.open(LPC / "metiers" / "forgeron" / "lpc-blacksmith" / "lpc-blacksmith" / "blacksmith-smelter.png").convert("RGBA")   # Forge, foyer, enclume, établi, râteliers.
	sols = Image.open(LPC / "interieurs" / "sols" / "lpc-floors" / "lpc-floors" / "floors.png").convert("RGBA")   # Tapis de sol variés.
	fenetres = Image.open(LPC / "batiments" / "portes_fenetres" / "lpc-windows-doors-v2" / "lpc-windows-doors-v2" / "windows-doors.png").convert("RGBA")   # Fenêtres du mur nord.
	fleurs = Image.open(LPC / "decors" / "fleurs" / "fleurs_couleurs.png").convert("RGBA")       # Fleurs pour garnir les coins.

	decors = {                                                               # Dictionnaire des vrais décors découpés d'après les planches LPC.
		"comptoir": (_decouper(bois, 96, 12, 32, 46), _decouper(bois, 112, 12, 32, 46), _decouper(bois, 128, 12, 32, 46)),   # Comptoir de vente d'équipement.
		"table_ronde": _decouper(bois, 225, 227, 63, 54),                    # Table de présentation des pièces d'armure.
		"banc": _decouper(bois, 328, 258, 80, 25),                           # Banc d'attente pour les Arpenteurs.
		"placard": _decouper(maison, 0, 192, 32, 64),                        # Placard à minerais et parchemins d'enchantement.
		"gueridon": _decouper(maison, 416, 64, 32, 32),                      # Petit guéridon pour poser les plantes.
		"epees": _decouper(maison, 226, 3, 30, 26),                          # Épées croisées accrochées au mur.
		"bouclier": _decouper(maison, 263, 36, 18, 22),                      # Bouclier mural de Hautegarde.
		"tonneau": _decouper(maison, 421, 1, 26, 31),                        # Tonneau d'eau ou de charbon.
		"caisse": _decouper(maison, 96, 261, 32, 56),                        # Haute caisse de minerais du Val.
		"tapis_rouge": _decouper(chateau, 0, 128, 96, 96),                   # Tapis rouge d'accueil.
		"tapis_dore": _decouper(sols, 880, 82, 64, 60),                      # Tapis doré devant le comptoir.
		"tapis_bleu": _decouper(sols, 0, 897, 95, 31),                       # Tapis d'entrée.
		"candelabre": _decouper(chateau, 64, 455, 32, 71),                   # Candélabre pour éclairer les établis.
		"fenetre": _decouper(fenetres, 225, 289, 30, 44),                    # Fenêtre du mur de pierre.
		"forge": _decouper(forgeron, 64, 6, 64, 122),                        # Grand four de forge d'Ulric.
		"foyer": _decouper(forgeron, 64, 352, 64, 64),                       # Foyer de braises allumées.
		"enclume": _decouper(forgeron, 331, 419, 46, 27),                    # Enclume d'Ulric.
		"bac_trempe": _decouper(forgeron, 513, 416, 62, 32),                 # Bac d'eau de trempe.
		"etabli": _decouper(forgeron, 322, 480, 61, 64),                     # Établi d'Ulric couvert d'outils et gemmes.
		"ratelier": _decouper(forgeron, 384, 483, 63, 61),                   # Râtelier d'armes prêtes à l'essai.
		"fleur_r": _decouper(fleurs, 0, 0, 32, 32),                          # Fleurs rouges.
		"fleur_j": _decouper(fleurs, 0, 32, 32, 32),                         # Fleurs jaunes.
		"fleur_b": _decouper(fleurs, 0, 64, 32, 32),                         # Fleurs bleues.
	}

	pnj = {                                                                  # Vrais sprites du héros et d'Ulric (64 x 64).
		"heros": f.sprite_dossier(LPC / "personnages" / "hero1" / "standard" / "idle", rangee=2, taille=64),   # Le héros qui entre.
		"ulric": f.sprite_dossier(LPC / "personnages" / "pnj" / "bram" / "standard" / "walk", rangee=2, taille=64),     # Ulric (forgeron de la Guilde).
	}

	# --- Plan A : Atelier ouvert symétrique (Foyer au fond · Enclume au centre · Râteliers & Établi sur les flancs) ---
	a = _fond_forge(((192, 56, 448, 228),))                                  # Grand tapis de pierre centrale pour le foyer et l'enclume.
	_poser_sol(a, decors["tapis_bleu"], 8.5, 8.2)                            # Tapis bleu devant la porte d'entrée.
	_poser_sol(a, decors["tapis_dore"], 2.3, 6.2)                            # Tapis doré côté exposition d'armures.
	for fx in (3.0, 7.2, 12.8, 17.0):                                        # Fenêtres réparties sur le mur nord.
		_poser(a, decors["fenetre"], fx, 1.7)
	_poser(a, decors["epees"], 5.2, 1.5)                                     # Trophées d'armes accrochés au mur.
	_poser(a, decors["bouclier"], 14.8, 1.5)                                 # Bouclier mural de Hautegarde.
	_poser(a, decors["forge"], 10.0, 3.6)                                    # Grand four de forge centré au fond.
	_poser(a, decors["foyer"], 10.0, 3.6)                                    # Braises allumées du foyer.
	_poser(a, decors["bac_trempe"], 12.5, 3.3)                               # Bac de trempe juste à droite du foyer.
	_poser(a, decors["enclume"], 10.0, 5.5)                                  # Enclume d'Ulric au cœur de l'atelier.
	_poser(a, pnj["ulric"], 8.5, 5.5)                                        # Ulric près de son enclume (allée large tout autour).
	_poser(a, decors["ratelier"], 2.7, 4.4)                                  # Premier râtelier d'armes à gauche.
	_poser(a, decors["ratelier"], 2.7, 7.2)                                  # Second râtelier d'armes le long du mur gauche.
	_poser(a, decors["placard"], 1.5, 2.2)                                   # Placard à minerais et cuirs.
	_comptoir(a, decors["comptoir"], 1.8, 9.6, 4)                            # Comptoir de vente (Cuirasse, Gantelets, Kaze).
	_poser(a, decors["etabli"], 17.0, 4.7)                                   # Établi d'Ulric à droite pour les enchantements.
	_poser(a, decors["table_ronde"], 16.8, 7.8)                              # Table de contrôle des lames à droite.
	_poser(a, decors["candelabre"], 14.6, 2.8)                               # Candélabre près de l'établi.
	_poser(a, decors["caisse"], 18.4, 9.5)                                   # Caisses de minerais et charbon.
	_poser(a, decors["tonneau"], 17.2, 9.6)                                  # Tonneau de trempe.
	_poser(a, decors["tonneau"], 7.4, 2.7)                                   # Tonneau d'eau près du foyer.
	_poser(a, pnj["heros"], 10.0, 9.4)                                       # Le héros dans la large allée d'entrée.
	_plante(a, decors["gueridon"], decors["fleur_r"], 5.6, 3.0)              # Plantes pour habiller chaque recoin.
	_plante(a, decors["gueridon"], decors["fleur_j"], 14.4, 9.8)
	_plante(a, decors["gueridon"], decors["fleur_b"], 1.3, 5.4)
	a.resize((960, 540), Image.NEAREST).save(DOSSIER_DEST / "plan_a.png")    # Sauvegarde la maquette A en 960 x 540 net.

	# --- Plan B : Deux zones (Boutique & Râteliers à gauche · Atelier chaud Foyer/Enclume/Établi à droite) ---
	b = _fond_forge(((340, 56, 628, 336),))                                  # Toute la moitié droite est dallée en pierre anti-feu.
	_poser_sol(b, decors["tapis_rouge"], 3.5, 4.4)                           # Tapis rouge côté boutique à gauche.
	_poser_sol(b, decors["tapis_bleu"], 8.5, 8.2)                            # Tapis d'entrée.
	for fx in (3.0, 7.5, 13.0, 17.5):                                        # Fenêtres du mur nord.
		_poser(b, decors["fenetre"], fx, 1.7)
	_poser(b, decors["placard"], 1.5, 2.2)                                   # Rangement des pièces d'armure.
	_poser(b, decors["ratelier"], 3.5, 3.8)                                  # Râtelier d'exposition face à l'entrée gauche.
	_poser(b, decors["ratelier"], 6.1, 3.8)                                  # Second râtelier d'armes.
	_poser(b, decors["epees"], 4.8, 1.5)                                     # Épées murales au-dessus des râteliers.
	_comptoir(b, decors["comptoir"], 2.4, 6.4, 4)                            # Comptoir d'achat et d'amélioration.
	_poser(b, decors["banc"], 3.6, 9.2)                                      # Banc en bois pour les clients.
	_poser(b, decors["forge"], 14.5, 3.6)                                    # Four de forge au fond à droite.
	_poser(b, decors["foyer"], 14.5, 3.6)                                    # Foyer ardent.
	_poser(b, decors["bac_trempe"], 17.4, 3.3)                               # Bac de trempe.
	_poser(b, decors["enclume"], 14.6, 6.1)                                  # Enclume d'Ulric au centre de l'aile droite.
	_poser(b, pnj["ulric"], 13.1, 6.1)                                       # Ulric au marteau près de l'enclume.
	_poser(b, decors["etabli"], 17.8, 6.2)                                   # Établi d'outils et d'enchantement à droite.
	_poser(b, decors["caisse"], 18.2, 9.4)                                   # Caisses de minerais et charbon.
	_poser(b, decors["tonneau"], 17.0, 9.5)                                  # Tonneau d'eau.
	_poser(b, decors["candelabre"], 11.4, 3.1)                               # Candélabre marquant la séparation des deux zones.
	_poser(b, pnj["heros"], 10.0, 9.4)                                       # Le héros dans la large allée centrale.
	_plante(b, decors["gueridon"], decors["fleur_b"], 1.3, 9.6)              # Plantes dans les coins.
	_plante(b, decors["gueridon"], decors["fleur_r"], 8.4, 3.0)
	_plante(b, decors["gueridon"], decors["fleur_j"], 12.2, 9.6)
	b.resize((960, 540), Image.NEAREST).save(DOSSIER_DEST / "plan_b.png")    # Sauvegarde la maquette B en 960 x 540 net.

	# --- Plan C : Îlot central d'enclume + large allée circulaire (Foyer au nord · Râteliers sur les deux murs) ---
	c = _fond_forge(((216, 56, 424, 260),))                                  # Îlot central en pierre du foyer jusqu'à l'enclume.
	_poser_sol(c, decors["tapis_dore"], 1.8, 4.6)                            # Tapis doré à gauche.
	_poser_sol(c, decors["tapis_dore"], 16.2, 4.6)                           # Tapis doré à droite.
	for fx in (3.0, 7.5, 12.5, 17.0):                                        # Fenêtres du mur nord.
		_poser(c, decors["fenetre"], fx, 1.7)
	_poser(c, decors["forge"], 10.0, 3.5)                                    # Grand four de forge au nord de l'îlot.
	_poser(c, decors["foyer"], 10.0, 3.5)                                    # Foyer incandescent.
	_poser(c, decors["enclume"], 10.0, 6.2)                                  # Enclume posée au centre de la pièce.
	_poser(c, pnj["ulric"], 8.6, 6.2)                                        # Ulric au travail face au joueur.
	_poser(c, decors["bac_trempe"], 11.8, 5.9)                               # Bac de trempe sur l'îlot central.
	_poser(c, decors["etabli"], 17.2, 3.8)                                   # Établi d'Ulric en haut à droite.
	_poser(c, decors["placard"], 18.6, 2.3)                                  # Armoire à gemmes et minerais.
	_poser(c, decors["ratelier"], 2.5, 4.4)                                  # Râtelier d'armes côté gauche.
	_poser(c, decors["ratelier"], 17.5, 7.2)                                 # Râtelier d'armes côté droit.
	_poser(c, decors["epees"], 5.2, 1.5)                                     # Trophées muraux à gauche.
	_poser(c, decors["bouclier"], 14.8, 1.5)                                 # Bouclier mural à droite.
	_comptoir(c, decors["comptoir"], 1.8, 8.8, 3)                            # Petit comptoir d'accueil en bas à gauche.
	_poser(c, decors["caisse"], 1.6, 6.4)                                    # Caisses de minerais.
	_poser(c, decors["tonneau"], 18.4, 9.4)                                  # Tonneau de réserve.
	_poser(c, decors["candelabre"], 6.3, 3.0)                                # Candélabres encadrant l'îlot.
	_poser(c, decors["candelabre"], 13.7, 3.0)
	_poser(c, pnj["heros"], 10.0, 9.6)                                       # Le héros dans la large allée périphérique.
	_plante(c, decors["gueridon"], decors["fleur_r"], 1.3, 2.8)              # Plantes dans les quatre zones de bordure.
	_plante(c, decors["gueridon"], decors["fleur_j"], 15.0, 9.6)
	_plante(c, decors["gueridon"], decors["fleur_b"], 5.5, 9.6)
	c.resize((960, 540), Image.NEAREST).save(DOSSIER_DEST / "plan_c.png")    # Sauvegarde la maquette C en 960 x 540 net.


# Renvoie une pastille de légende courte placée sur la maquette de la forge.
def _etiquette(x: int, y: int, ref: str, titre: str, detail: str, couleur: str = OR) -> str:
	return (                                                                 # Étiquette lisible posée près de l'élément décrit.
		f'<div style="position:absolute;left:{x}px;top:{y}px;max-width:245px;'
		f'padding:5px 9px;background:{FOND};border:1px solid {BORD_OR};border-radius:6px;'
		f'box-shadow:0 2px 8px rgba(0,0,0,0.65);line-height:1.25">'
		f'<div style="font-size:10px;font-weight:700;color:{couleur}">{ref}</div>'
		f'<div style="font-size:12px;font-weight:700;color:{OR}">{titre}</div>'
		f'<div style="font-size:10.5px;color:{TEXTE}">{detail}</div></div>'
	)


# Renvoie le bandeau supérieur rappelant le nom de la proposition et les règles de carte.
def _bandeau(titre: str, regle: str) -> str:
	return (                                                                 # Bandeau fixe en haut de la scène 960 x 540.
		f'<div style="position:absolute;left:14px;right:14px;top:10px;'
		f'padding:6px 12px;background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;gap:12px">'
		f'<b style="font-size:14px;color:{OR}">{titre}</b>'
		f'<span style="font-size:11.5px;color:{TEXTE_PALE}">{regle}</span></div>'
	)


# Assemble une image générée de la Forge d'Ulric avec son bandeau et ses étiquettes courtes.
def _scene(image: str, contenu: str) -> str:
	fond = (                                                                 # Affiche le plan généré en 960 x 540 net en pixel art.
		f'<img src="images/interieur_forge_ulric/{image}" alt="" '
		f'style="position:absolute;inset:0;width:960px;height:540px;image-rendering:pixelated">'
	)
	return f.ecran(fond + contenu, NOIR, voile=False)                        # Retourne l'écran sans voile sombre.


# Enveloppe une scène 960 x 540 dans le cadre responsive du site des choix.
def _cadre(ecran: str) -> str:
	return f'<div class="cadre"><div class="echelle">{ecran}</div></div>'   # Réduit l'écran 960 x 540 à la largeur du site.


# Dessine la maquette A : atelier ouvert symétrique.
def _maquette_a() -> str:
	bandeau = _bandeau(                                                      # Bandeau de la proposition A.
		"A · Atelier ouvert symétrique (Foyer · Enclume · Râteliers & Établi)",
		"Quartier haut de Hautegarde · Allées larges, plantes et décor partout",
	)
	etiquettes = (                                                           # Légendes courtes des 5 zones du plan A.
		_etiquette(18, 62, "Bible · Ulric", "Râteliers d'armes", "Lames prêtes à l'essai et comptoir (Cuirasse, Gantelets, Kaze).", VERT)
		+ _etiquette(355, 62, "Bible · Foyer & Enclume", "Cœur de forge d'Ulric", "Foyer ardent, bac de trempe et enclume au centre de l'atelier.", VERT)
		+ _etiquette(695, 62, "Bible · Ulric", "Établi d'Ulric", "Outils, améliorations et enchantements avec minerais/gemmes.", VERT)
		+ _etiquette(18, 430, "Proposé par Claude", "Boutique & caractère", "Ulric (bourru) tâte le fil d'une lame en grognant « Pas mal ».", BLEU)
		+ _etiquette(695, 430, "Règle d'Issouf", "Jamais vide", "Caisses, tonneaux, table et fleurs en pot garnissent chaque coin.", VERT)
	)
	return _scene("plan_a.png", bandeau + etiquettes)                        # Renvoie la scène A complète.


# Dessine la maquette B : boutique à gauche et atelier chaud à droite.
def _maquette_b() -> str:
	bandeau = _bandeau(                                                      # Bandeau de la proposition B.
		"B · Boutique à gauche et atelier chaud à droite",
		"Séparation nette · Large allée centrale, sol pierre côté feu",
	)
	etiquettes = (                                                           # Légendes courtes des 5 zones du plan B.
		_etiquette(18, 62, "Bible · Boutique d'Ulric", "Râteliers & Comptoir", "Cuirasse (80 p.), Gantelets (95 p.) et forge de Kaze exposés.", VERT)
		+ _etiquette(355, 62, "Règle d'Issouf", "Grande allée centrale", "Passage large pour circuler sans être bloqué par les clients.", VERT)
		+ _etiquette(695, 62, "Bible · Ulric", "Foyer & Bac de trempe", "Zone pierre anti-feu au fond à droite avec brasier allumé.", VERT)
		+ _etiquette(18, 430, "Proposé par Claude", "Ambiance Hautegarde", "Bruit de marteau sur l'enclume entendu jusque près de la Guilde.", BLEU)
		+ _etiquette(695, 430, "Bible · Ulric", "Enclume & Établi", "Enclume face à Ulric et établi d'enchantement à portée de main.", VERT)
	)
	return _scene("plan_b.png", bandeau + etiquettes)                        # Renvoie la scène B complète.


# Dessine la maquette C : îlot central d'enclume et allée circulaire.
def _maquette_c() -> str:
	bandeau = _bandeau(                                                      # Bandeau de la proposition C.
		"C · Îlot central d'enclume et allée circulaire",
		"Enclume au milieu · On tourne librement autour des râteliers et de l'établi",
	)
	etiquettes = (                                                           # Légendes courtes des 5 zones du plan C.
		_etiquette(18, 62, "Bible · Ulric", "Râtelier & Accueil", "Armes exposées sur les flancs et comptoir près de l'entrée.", VERT)
		+ _etiquette(355, 62, "Bible · Foyer & Enclume", "Îlot central d'Ulric", "Foyer au nord et enclume au centre entourée d'une allée large.", VERT)
		+ _etiquette(695, 62, "Bible · Ulric", "Établi & Armoire", "Établi d'Ulric et réserve de minerais/gemmes d'enchantement.", VERT)
		+ _etiquette(18, 430, "Proposé par Claude", "Caractère d'Ulric", "Allergique aux armes mal entretenues, respecte les lames solides.", BLEU)
		+ _etiquette(695, 430, "Règle d'Issouf", "Décor & plantes partout", "Tapis, tonneaux, candélabres et fleurs habillent les bordures.", VERT)
	)
	return _scene("plan_c.png", bandeau + etiquettes)                        # Renvoie la scène C complète.


# Renvoie la page « Hautegarde : La Forge d'Ulric (intérieur) » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C mélangeables.
		"id": "interieur_forge_ulric",                                       # Identifiant unique demandé pour la page.
		"nom": "Hautegarde : La Forge d'Ulric",                              # Nom court affiché dans le menu du site.
		"titre": "Hautegarde : La Forge d'Ulric (intérieur)",                # Grand titre affiché en haut de la page.
		"intro": (                                                           # Rappel des règles d'Issouf, de la bible et des mentions « proposé par Claude ».
			"Règles déjà validées : les grandes villes comme Hautegarde sont découpées en 2 ou 3 cartes (quartiers) "
			"avec des rues larges ; la Forge d'Ulric est un intérieur du Quartier haut (côté Guilde des Arpenteurs). "
			"Aucune carte n'est jamais vide : plantes, râteliers, caisses et tapis garnissent les coins tout en gardant "
			"des allées larges. Dans la bible, Ulric tient la forge (Cuirasse de cuir du novice à 80 pièces, Gantelets de fer "
			"de Hautegarde à 95 pièces, forge de Kaze, améliorations et enchantements). Note : la mise en scène de Hautegarde, "
			"le bruit de marteau près de la Guilde ainsi que le caractère bourru et le tic d'Ulric sont proposés par Claude. "
			"Voici 3 plans (mélangeables) faits avec les vrais sprites du jeu."
		),
		"choisir": [                                                         # Les trois propositions A, B, C.
			p(
				"A",
				"Atelier ouvert symétrique (Foyer au fond · Enclume au centre · Râteliers & Établi sur les côtés)",
				"Ce qui est bien : on voit tout dès l'entrée (le foyer et l'enclume d'Ulric droit devant, les râteliers "
				"d'armes à gauche, l'établi d'enchantement à droite) avec des allées très larges. "
				"Ce qui est moins bien : le comptoir de vente est un peu décalé en bas à gauche.",
				_cadre(_maquette_a()),
			),
			p(
				"B",
				"Deux zones séparées (Boutique & Râteliers à gauche · Foyer, Enclume & Établi à droite)",
				"Ce qui est bien : séparation claire entre l'espace client en bois (râteliers, comptoir) et l'atelier "
				"chaud en pierre (foyer, enclume d'Ulric, établi). "
				"Ce qui est moins bien : la forge est décentrée sur le côté droit.",
				_cadre(_maquette_b()),
			),
			p(
				"C",
				"Îlot central d'enclume et large allée circulaire autour des râteliers et de l'établi",
				"Ce qui est bien : Ulric et son enclume trônent au milieu de la pièce, et le joueur peut faire le tour "
				"complet entre le foyer, les deux râteliers d'armes et l'établi. "
				"Ce qui est moins bien : l'établi d'enchantement est un peu plus haut dans le coin droit.",
				_cadre(_maquette_c()),
			),
		],
	}]
