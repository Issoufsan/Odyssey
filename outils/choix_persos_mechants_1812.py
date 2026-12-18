# choix_persos_mechants_1812.py : maquettes du 18/12 pour « Les méchants : Gorn, Kuroba, Vaelor » (propositions A, B, C).

from PIL import Image, ImageDraw                                             # Découpe, assemble et redimensionne les vrais sprites du jeu.
import fabriquer_choix as f                                                  # Couleurs, palettes LPC et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "persos_mechants"                                  # Dossier des images préparées pour cette page.
DOSSIER_GOBELIN = f.LPC / "monstres" / "gobelin_complet" / "calques"         # Dossier des calques du gobelin du jeu.
CLAUDE = "#8ec5ff"                                                           # Bleu clair pour signaler tout ce qui est « proposé par Claude ».
OR = "#f2cc73"                                                               # Or vif pour les titres des personnages.
ROUGE = "#ff9b85"                                                            # Rouge doux pour les éléments de boss et la Brèche.
VERT = "#9ee88c"                                                             # Vert doux pour les repères de route et de bois.


# Assemble une liste de calques LPC (profondeur, chemin, couleurs) en portrait 256x256 de face.
def _assembler_lpc(nom_sortie: str, calques: list) -> None:
	toile = Image.new("RGBA", (64, 64), (0, 0, 0, 0))                        # Toile transparente 64x64 pour la vignette LPC.
	for _, chemin, couleurs in sorted(calques, key=lambda c: c[0]):          # Trie les calques de l'arrière vers l'avant.
		planche = Image.open(chemin).convert("RGBA")                         # Ouvre la planche LPC réelle du projet.
		vignette = planche.crop((0, 2 * 64, 64, 3 * 64))                     # Découpe la pose de face (rangée 2, colonne 0).
		vignette = f._recolorer_vignette(vignette, couleurs)                 # Applique les palettes du jeu si demandées.
		toile.alpha_composite(vignette)                                      # Superpose le calque sur la toile.
	portrait = toile.resize((256, 256), Image.NEAREST)                       # Agrandit x4 sans flou pour garder le pixel art.
	portrait.save(DOSSIER_DEST / nom_sortie)                                 # Enregistre le PNG dans images/persos_mechants/.


# Nettoie le rose vif résiduel des planches gobelins et découpe la pose de face (65x65).
def _vignette_gobelin(nom_fichier: str) -> Image.Image:
	planche = Image.open(DOSSIER_GOBELIN / nom_fichier).convert("RGBA")      # Charge un calque réel du pack gobelin.
	vignette = planche.crop((0, 65, 65, 130))                                # Découpe la case de face (rangée 1, colonne 0).
	pixels = vignette.load()                                                 # Accès direct aux pixels pour nettoyer le fond rose.
	for y in range(vignette.height):                                         # Parcourt chaque ligne de la vignette.
		for x in range(vignette.width):                                      # Parcourt chaque pixel de la ligne.
			r, g, b, a = pixels[x, y]                                        # Lit la couleur RGBA du pixel.
			if a and r > 200 and b > 200 and g < 80:                         # Repère le rose vif parasite des planches gobelins.
				pixels[x, y] = (0, 0, 0, 0)                                  # Rend ce pixel totalement transparent.
	return vignette                                                          # Retourne la vignette nettoyée.


# Assemble Kuroba à partir des calques gobelins du jeu et ajoute un monocle en pixel art.
def _assembler_gobelin(nom_sortie: str, calques: tuple, couleur_monocle: tuple, fele: bool) -> None:
	toile = Image.new("RGBA", (65, 65), (0, 0, 0, 0))                        # Toile transparente 65x65 au format du gobelin.
	for nom in calques:                                                      # Superpose les calques dans l'ordre du corps vers l'armure.
		toile.alpha_composite(_vignette_gobelin(nom))                        # Colle le calque nettoyé sur la toile.
	dessin = ImageDraw.Draw(toile)                                           # Outil de dessin pixel par pixel pour le monocle.
	dessin.rectangle((33, 22, 37, 26), outline=couleur_monocle)              # Cadre du monocle sur l'œil droit du gobelin.
	dessin.point((38, 25), fill=couleur_monocle)                             # Attache latérale de la chaînette du monocle.
	dessin.point((38, 26), fill=couleur_monocle)                             # Suite de la chaînette le long de la joue.
	if fele:                                                                 # Ajoute une fêlure claire si le monocle est fêlé.
		dessin.point((35, 24), fill=(220, 235, 255, 210))                    # Éclat clair au centre du verre fêlé.
	portrait = toile.resize((256, 256), Image.NEAREST)                       # Agrandit x4 sans flou pour l'affichage.
	portrait.save(DOSSIER_DEST / nom_sortie)                                 # Enregistre le PNG dans images/persos_mechants/.


# Prépare toutes les images (fonds réels du jeu + 9 portraits A, B, C) dans images/persos_mechants/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	fonds = (                                                                # Trois vraies captures du jeu pour situer les méchants.
		("fond_A.webp", f.RACINE / "captures" / "plan_jour_provisoire_route.png"),
		("fond_B.webp", f.RACINE / "captures" / "plan_jour_lisiere.png"),
		("fond_C.webp", f.RACINE / "captures" / "plan_nuit_valcreux.png"),
	)
	for nom_fond, src in fonds:                                              # Convertit chaque capture en fond 960x540 léger.
		img = Image.open(src).convert("RGB")                                 # Ouvre la capture réelle du jeu.
		cw, ch = min(960, img.width), min(540, img.height)                   # Borne la découpe aux dimensions disponibles.
		x0 = max(0, (img.width - cw) // 2)                                   # Centre horizontalement la fenêtre de capture.
		y0 = max(0, (img.height - ch) // 2)                                  # Centre verticalement la fenêtre de capture.
		img.crop((x0, y0, x0 + cw, y0 + ch)).resize((960, 540), Image.NEAREST).save(DOSSIER_DEST / nom_fond, quality=85)

	recettes_lpc = {                                                         # Recettes LPC de Gorn et Vaelor (propositions A, B, C).
		# --- GORN « Le Roi des Routes » : brigand des bois, couronne cabossée en fer-blanc ---
		"gorn_A.png": [
			f._c("shadow/adult", 0),                                         # Ombre au sol standard.
			f._c("cape/solid/bg", 5, {"tissu": "Forêt"}),                    # Cape vert forêt (élément Plante).
			f._c("body/bodies/male", 10, {"peau": "Ambrée"}),                # Corps masculin hâlé.
			f._c("legs/pants2/male", 20, {"tissu": "Brun"}),                 # Pantalon de route brun.
			f._c("feet/boots/fold/male", 25, {"tissu": "Cuir"}),             # Bottes de cuir usées.
			f._c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Beige"}),
			f._c("torso/armour/leather/male", 55),                           # Plastron de cuir de brigand.
			f._c("torso/waist/belt_leather/male", 70),                       # Ceinture de cuir.
			f._c("cape/solid/fg", 85, {"tissu": "Forêt"}),                   # Rabat avant de la cape verte.
			f._c("head/heads/human/male", 100, {"peau": "Ambrée", "yeux": "Ambre"}),
			f._c("head/faces/male/neutral", 101, {"peau": "Ambrée", "yeux": "Ambre"}),
			f._c("head/nose/straight/adult", 105, {"peau": "Ambrée"}),       # Nez droit.
			f._c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Noirs"}),    # Sourcils épais.
			f._c("beards/beard/trimmed", 110, {"cheveux": "Noirs"}),                # Barbe taillée noire de brigand.
			f._c("hair/buzzcut/adult", 120, {"cheveux": "Noirs"}),           # Cheveux courts sous la couronne.
			f._u("hat/formal/crown/adult/gray", 130),                        # Couronne cabossée en fer-blanc (proposé par Claude).
		],
		"gorn_B.png": [
			f._c("shadow/adult", 0),                                         # Ombre au sol.
			f._c("body/bodies/male", 10, {"peau": "Ambrée"}),                # Corps masculin hâlé.
			f._c("legs/pants2/male", 20, {"tissu": "Charbon"}),              # Pantalon sombre.
			f._c("feet/boots/fold/male", 25, {"tissu": "Cuir"}),             # Bottes de cuir.
			f._c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Beige"}),
			f._u("torso/jacket/frock/male/red", 45),                         # Veste rouge voyante de chef vantard.
			f._c("torso/waist/belt_leather/male", 70),                       # Ceinture de cuir.
			f._c("neck/scarf", 90, {"tissu": "Forêt"}),                      # Écharpe verte (rappel élément Plante).
			f._c("head/heads/human/male", 100, {"peau": "Ambrée", "yeux": "Ambre"}),
			f._c("head/faces/male/neutral", 101, {"peau": "Ambrée", "yeux": "Ambre"}),
			f._c("head/nose/straight/adult", 105, {"peau": "Ambrée"}),       # Nez droit.
			f._c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Roux"}),     # Sourcils roux marqués.
			f._c("beards/beard/medium", 110, {"cheveux": "Roux"}),           # Grosse barbe rousse de maraudeur.
			f._c("hair/bedhead/adult", 120, {"cheveux": "Roux"}),            # Cheveux en bataille.
			f._u("hat/formal/crown/adult/brass", 130),                       # Couronne en laiton terni.
		],
		"gorn_C.png": [
			f._c("shadow/adult", 0),                                         # Ombre au sol.
			f._c("cape/tattered/bg", 5, {"tissu": "Bordeaux"}),              # Grande cape bordeaux déchirée (roi théâtral).
			f._c("body/bodies/male", 10, {"peau": "Ambrée"}),                # Corps masculin.
			f._c("legs/pants2/male", 20, {"tissu": "Noir"}),                 # Pantalon noir.
			f._c("feet/boots/fold/male", 25, {"tissu": "Cuir"}),             # Bottes de cuir.
			f._c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Blanc"}),
			f._c("torso/armour/leather/male", 55),                           # Armure de cuir renforcée (matériel d'Acte III).
			f._u("shoulders/pauldrons/male", 82, {"tissu": "Forêt"}),        # Épaulières vertes de chef de bande.
			f._c("cape/tattered/fg", 85, {"tissu": "Bordeaux"}),             # Rabat de cape bordeaux.
			f._c("head/heads/human/male", 100, {"peau": "Ambrée", "yeux": "Dorés"}),
			f._c("head/faces/male/neutral", 101, {"peau": "Ambrée", "yeux": "Dorés"}),
			f._c("head/nose/straight/adult", 105, {"peau": "Ambrée"}),       # Nez droit.
			f._c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Noirs"}),    # Sourcils épais.
			f._c("beards/beard/basic", 110, {"cheveux": "Noirs"}),           # Barbe noire courte.
			f._c("hair/curtains/adult", 120, {"cheveux": "Noirs"}),          # Mèches encadrant le visage.
			f._u("hat/formal/crown/adult/gold", 130),                        # Couronne dorée de « Roi des Routes ».
		],
		# --- VAELOR LE BRISÉ *(proposé par Claude)* : général de la Brèche Rouge (Feu / flammes pourpres) ---
		"vaelor_A.png": [
			f._c("shadow/adult", 0),                                         # Ombre au sol.
			f._c("cape/tattered/bg", 5, {"tissu": "Charbon"}),               # Cape déchirée couleur cendre.
			f._c("body/bodies/male", 10, {"peau": "Claire"}),                # Teint pâle de guerrier épuisé.
			f._c("legs/pants2/male", 20, {"tissu": "Noir"}),                 # Pantalon noir.
			f._c("feet/boots/fold/male", 25, {"tissu": "Charbon"}),          # Bottes sombres.
			f._c("torso/chainmail/male", 35),                                # Cotte de mailles sombre.
			f._u("torso/armour/plate/male", 55),                             # Cuirasse de plaques de général.
			f._c("cape/tattered/fg", 85, {"tissu": "Charbon"}),              # Rabat de cape en lambeaux.
			f._c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Rouges"}),
			f._c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Rouges"}),
			f._c("head/nose/straight/adult", 105, {"peau": "Claire"}),       # Nez droit.
			f._c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Gris"}),     # Sourcils gris.
			f._c("hair/curtains/adult", 120, {"cheveux": "Gris"}),           # Cheveux gris fatigués.
		],
		"vaelor_B.png": [
			f._c("shadow/adult", 0),                                         # Ombre au sol.
			f._c("cape/tattered/bg", 5, {"tissu": "Rouge"}),                 # Cape rouge Brèche en lambeaux.
			f._c("body/bodies/male", 10, {"peau": "Claire"}),                # Teint pâle.
			f._c("legs/pants2/male", 20, {"tissu": "Charbon"}),              # Pantalon charbon.
			f._c("feet/boots/fold/male", 25, {"tissu": "Noir"}),             # Bottes noires.
			f._c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Charbon"}),
			f._u("torso/armour/legion/male", 55),                            # Armure de légion de la Brèche.
			f._c("cape/tattered/fg", 85, {"tissu": "Rouge"}),                # Rabat de cape rouge.
			f._c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Rouges"}),
			f._c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Rouges"}),
			f._c("head/nose/straight/adult", 105, {"peau": "Claire"}),       # Nez droit.
			f._c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Blancs"}),   # Sourcils blancs.
			f._c("facial/patches/eyepatch/left/adult/white", 112, {"tissu": "Noir"}),
			f._c("hair/bedhead/adult", 120, {"cheveux": "Blancs"}),          # Cheveux blancs marqués par la Brèche.
		],
		"vaelor_C.png": [
			f._c("shadow/adult", 0),                                         # Ombre au sol.
			f._c("cape/solid/bg", 5, {"tissu": "Bordeaux"}),                 # Cape bordeaux sombre de boss final.
			f._c("body/bodies/male", 10, {"peau": "Claire"}),                # Teint pâle.
			f._c("legs/pants2/male", 20, {"tissu": "Noir"}),                 # Pantalon noir.
			f._c("feet/boots/fold/male", 25, {"tissu": "Noir"}),             # Bottes noires.
			f._c("torso/chainmail/male", 35),                                # Cotte de mailles.
			f._u("torso/armour/plate/male", 55),                             # Armure de plaques lourde.
			f._u("shoulders/pauldrons/male", 82, {"tissu": "Rouge"}),        # Épaulières rouges de général.
			f._c("cape/solid/fg", 85, {"tissu": "Bordeaux"}),                # Rabat avant bordeaux.
			f._c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Rouges"}),
			f._c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Rouges"}),
			f._c("head/nose/straight/adult", 105, {"peau": "Claire"}),       # Nez droit.
			f._c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Noirs"}),    # Sourcils noirs.
			f._c("hair/curtains/adult", 120, {"cheveux": "Noirs"}),          # Cheveux sombres.
		],
	}
	for nom_png, calques in recettes_lpc.items():                            # Fabrique chacun des 6 portraits humains/armures.
		_assembler_lpc(nom_png, calques)                                     # Exécute l'assemblage LPC et sauve le PNG.

	# --- KUROBA « le Monocle » *(proposé par Claude)* : lieutenant gobelin tacticien ---
	_assembler_gobelin(                                                      # Proposition A : cuirasse légère et monocle argenté fêlé.
		"kuroba_A.png",
		("Goblin_Base.png", "Curiass.png", "goblinsword.png"),
		(215, 225, 235, 255),
		True,
	)
	_assembler_gobelin(                                                      # Proposition B : armure à bandes, épaulières et monocle doré.
		"kuroba_B.png",
		("Goblin_Base.png", "BandedArmor.png", "pauldrons.png", "goblinsword.png"),
		(242, 204, 115, 255),
		True,
	)
	_assembler_gobelin(                                                      # Proposition C : casque léger, queue de cheval et monocle vif.
		"kuroba_C.png",
		("Goblin_Base.png", "Curiass.png", "pauldrons.png", "Helmet1.png", "Ponytail.png", "goblinsword.png"),
		(255, 230, 140, 255),
		False,
	)


# Dessine la maquette 960 x 540 réunissant Gorn, Kuroba et Vaelor sur un vrai fond du jeu.
def _maquette(lettre: str, legende_gorn: str, legende_kuroba: str, legende_vaelor: str) -> str:
	fond = (                                                                 # Vraie capture du jeu en arrière-plan (jamais vide).
		f'<img src="images/persos_mechants/fond_{lettre}.webp" alt="Décor du jeu" '
		f'style="position:absolute;left:0;top:0;width:960px;height:540px;object-fit:cover;image-rendering:pixelated">'
	)
	voile = (                                                                # Légère ombre en bas pour rendre les légendes bien lisibles.
		'<div style="position:absolute;left:0;right:0;top:0;bottom:0;'
		'background:linear-gradient(180deg,rgba(18,15,26,.28) 0%,rgba(18,15,26,.18) 55%,rgba(18,15,26,.82) 100%)"></div>'
	)
	bandeau = (                                                              # Bandeau haut rappelant la règle : on peut mélanger A, B, C.
		f'<div style="position:absolute;left:28px;right:28px;top:16px;padding:8px 14px;'
		f'background:rgba(18,15,26,.90);border:2px solid {f.BORD};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;font-size:13px;color:#ece6d8">'
		f'<span><b style="color:{OR}">Variante {lettre}</b> — Propositions A, B, C mélangeables par personnage</span>'
		f'<span style="color:{CLAUDE}">Bleu = proposé par Claude dans la bible</span>'
		f'</div>'
	)
	cartes = ""                                                              # HTML des trois fiches personnages côte à côte.
	fiches = (                                                               # Coordonnées et contenus pour Gorn, Kuroba et Vaelor.
		(36, "gorn", "Gorn « Le Roi des Routes »", "Plante • Acte III", OR, legende_gorn, "Tic couronne : proposé par Claude"),
		(342, "kuroba", "Kuroba « le Monocle »", "Ombre • Acte II–III", CLAUDE, legende_kuroba, "Personnage : proposé par Claude"),
		(648, "vaelor", "Vaelor le Brisé", "Feu • Boss Acte IV", CLAUDE, legende_vaelor, "Personnage : proposé par Claude"),
	)
	for x, cle, nom, sous_titre, couleur_titre, legende, mention_claude in fiches:
		cartes += (                                                          # Carte semi-transparente avec le vrai sprite 220x220.
			f'<div style="position:absolute;left:{x}px;top:72px;width:276px;height:444px;'
			f'background:rgba(18,15,26,.84);border:2px solid {f.BORD};border-radius:10px;'
			f'display:flex;flex-direction:column;align-items:center;padding:10px 12px;box-sizing:border-box">'
			f'<div style="font-size:15px;font-weight:700;color:{couleur_titre};text-align:center">{nom}</div>'
			f'<div style="font-size:12px;color:#b8ae9e;margin-top:2px">{sous_titre}</div>'
			f'<img src="images/persos_mechants/{cle}_{lettre}.png" alt="{nom} {lettre}" '
			f'style="width:210px;height:210px;margin:8px 0;image-rendering:pixelated">'
			f'<div style="font-size:12px;line-height:1.35;color:#ece6d8;text-align:center">{legende}</div>'
			f'<div style="margin-top:auto;font-size:11px;padding:3px 8px;border-radius:99px;'
			f'background:rgba(142,197,255,.14);border:1px solid {CLAUDE};color:{CLAUDE}">{mention_claude}</div>'
			f'</div>'
		)
	return f.ecran(fond + voile + bandeau + cartes, "#120f1a", voile=False)  # Assemble l'écran 960x540 final.


# Renvoie la page « Les méchants : Gorn, Kuroba, Vaelor » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Une page unique avec les trois propositions A, B, C.
		"id": "persos_mechants",                                             # Identifiant unique de la page dans le site.
		"nom": "Les méchants : Gorn, Kuroba, Vaelor",                        # Titre court dans l'onglet et la liste.
		"titre": "Les méchants : Gorn, Kuroba, Vaelor",                      # Grand titre affiché en haut de la page.
		"intro": "Bible Ch. 1 (section 2) : Gorn « Le Roi des Routes » (complété ; motivation et tic couronne proposés par Claude), "
		         "Kuroba « le Monocle » (proposé par Claude) et Vaelor le Brisé (proposé par Claude). "
		         "Tu peux garder une ligne complète ou mélanger A, B, C selon chaque méchant. "
		         "Rappel Issouf : décors et plantes partout, grandes villes en 2–3 quartiers et rues larges.",
		"choisir": [                                                         # Les trois propositions A, B, C à départager ou mélanger.
			p(
				"A",
				"Sobriété et réalisme de terrain",
				"Des silhouettes crédibles et lisibles dès la première rencontre : Gorn en cuir de brigand des bois avec sa couronne de fer-blanc, "
				"Kuroba en cuirasse légère avec monocle argenté fêlé, Vaelor en plaques sombres et cape cendre.",
				_maquette(
					"A",
					"Cuir de brigand, cape vert forêt (Plante) et couronne fer-blanc.",
					"Gobelin en cuirasse légère, épée courte et monocle argenté fêlé.",
					"Armure de plaques sombres, cape en lambeaux cendre et regard rouge.",
				),
			),
			p(
				"B",
				"Contraste fort et rôles immédiats",
				"Chaque méchant affiche son caractère au premier coup d'œil : Gorn en veste rouge vantarde et barbe rousse, "
				"Kuroba en armure à bandes avec monocle doré de comptable, Vaelor en légionnaire pâle au bandeau sombre.",
				_maquette(
					"B",
					"Veste rouge théâtrale, barbe rousse et couronne de laiton.",
					"Armure à bandes, épaulières et monocle doré de tacticien.",
					"Armure de légion, bandeau sur l'œil, cheveux blancs et cape rouge.",
				),
			),
			p(
				"C",
				"Présence de boss et couleurs marquées",
				"Des tenues plus imposantes pour les actes III et IV : Gorn en roi des routes à grande cape bordeaux, "
				"Kuroba casqué prêt pour sa revanche, Vaelor en général massif aux épaulières rouges de la Brèche.",
				_maquette(
					"C",
					"Grande cape bordeaux, épaulières vertes et couronne dorée.",
					"Casque léger, queue de cheval, épaulières et monocle brillant.",
					"Plaques lourdes, épaulières rouges et cape bordeaux de boss final.",
				),
			),
		],
	}]
