# choix_scene_breche_gojo_1812.py : maquettes du 18/12 pour « Scène manga : La Brèche de la Carrière et Gojo » (A, B, C).

import fabriquer_choix as f                                                  # Couleurs, sprites et gabarits communs du site des choix.
from PIL import Image                                                        # Prépare les vraies images du jeu (LPC, captures, portraits).

NOIR = "#120f1a"                                                             # Fond sombre des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond semi-transparent pour lire les textes sur la scène.
BORD_OR = "#dab867"                                                          # Bord doré des cases manga et des encadrés principaux.
OR = "#f2cc73"                                                               # Or vif des titres, des choix et de l'éclat de Gojo.
CASE = "#1c1726"                                                             # Fond sombre d'une pastille ou d'une vignette.
BORD = "#3d3350"                                                             # Bord discret des pastilles secondaires.
TEXTE = "#ebe6d9"                                                            # Texte clair principal des dialogues et légendes.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions techniques.
VERT = "#9ee88c"                                                             # Vert des plantes de falaise (règle carte jamais vide).
VIOLET = "#c88cff"                                                           # Violet de la Brèche et du sortilège Ombre/Vide de Gojo.
ROUGE = "#e88c8c"                                                            # Rouge doux pour le Colosse de granit noir et le danger.
CLAUDE = "#f0a8d0"                                                           # Rose doux pour signaler chaque élément « proposé par Claude ».
DOSSIER = "scene_breche_gojo"                                                # Sous-dossier des images dans outils/choix_site/images/.


# Copie ou découpe un portrait de personnage depuis persos_rivaux/ avec repli sur le sprite LPC du projet.
def _charger_perso(nom_rival: str, nom_pnj: str, sortie_fichier) -> None:
	source = f.IMAGES / "persos_rivaux" / nom_rival                          # Cherche d'abord le portrait déjà assemblé dans persos_rivaux/.
	if source.exists():                                                      # Si le portrait existe, on le redimensionne en pixel art.
		Image.open(source).convert("RGBA").resize((128, 128), Image.NEAREST).save(sortie_fichier)
	else:                                                                    # Sinon, repli direct sur la planche LPC du personnage dans assets/.
		f.sprite_dossier(f.LPC / "personnages" / "pnj" / nom_pnj / "standard" / "walk", sortie_fichier, rangee=2, taille=128)


# Assombrit une image RGBA de golem pour lui donner la teinte « granit noir » du Colosse.
def _teinter_granit(img: Image.Image, r_m: float, g_m: float, b_m: float) -> Image.Image:
	pixels = img.load()                                                      # Accès direct aux pixels pour préserver la transparence.
	for y in range(img.height):                                              # Parcourt chaque ligne de l'image.
		for x in range(img.width):                                           # Parcourt chaque colonne de l'image.
			r, g, b, a = pixels[x, y]                                        # Lit les 4 composantes RGBA du pixel.
			if a > 0:                                                        # Ne modifie que les pixels visibles du sprite.
				pixels[x, y] = (int(r * r_m), int(g * g_m), int(b * b_m), a) # Applique le multiplicateur granit noir.
	return img                                                               # Renvoie l'image teintée prête à enregistrer.


# Prépare toutes les vraies images du jeu (héros, Équipe Rang A, Gojo, Colosse, Brèche, décor et plantes) dans scene_breche_gojo/.
def images() -> None:
	sortie = f.IMAGES / DOSSIER                                              # Dossier cible dans outils/choix_site/images/scene_breche_gojo/.
	sortie.mkdir(parents=True, exist_ok=True)                                # Crée le dossier s'il n'existe pas encore.
	pnj = f.LPC / "personnages" / "pnj"                                      # Dossier des vrais personnages LPC du projet.
	f.sprite_dossier(pnj / "jin" / "standard" / "walk", sortie / "heros.png", rangee=2, taille=128)     # Vrai sprite du héros témoin.
	_charger_perso("gojo_A.png", "sept", sortie / "gojo.png")                # Gojo (Rang S), mains dans les poches.
	_charger_perso("kaelen_A.png", "roland", sortie / "kaelen.png")          # Kaelen (Rang A), meneur à l'espadon.
	_charger_perso("kyo_A.png", "aldric", sortie / "kyo.png")                # Kyo l'Éclair (Rang A), flanc rapide.
	_charger_perso("shiori_A.png", "mira", sortie / "shiori.png")            # Shiori la Voyante (Rang A), barrière arcanique.
	golem_marche = Image.open(f.LPC / "monstres" / "golem" / "golem-walk.png").convert("RGBA")          # Planche de marche du Colosse.
	colosse = _teinter_granit(golem_marche.crop((0, 128, 64, 192)), 0.42, 0.42, 0.48)                   # Découpe et teinte granit noir.
	colosse.resize((120, 120), Image.NEAREST).save(sortie / "colosse.png")   # Colosse de granit noir debout.
	golem_choc = Image.open(f.LPC / "monstres" / "golem" / "golem-atk.png").convert("RGBA")             # Planche d'impact du Colosse.
	colosse_eclat = _teinter_granit(golem_choc.crop((192, 192, 256, 288)), 0.48, 0.42, 0.62)            # Teinte violette sous l'éclat de Gojo.
	colosse_eclat.resize((110, 128), Image.NEAREST).save(sortie / "colosse_eclat.png")                  # Colosse en train de se désintégrer.
	donjons = f.LPC / "donjons"                                              # Dossier des vrais décors de carrière et donjon LPC.
	cristal_rose = Image.open(donjons / "cristal_tournant" / "crystal-qubodup-ccby3-32-pink.png").convert("RGBA")   # Cristal de Brèche.
	cristal_rose.crop((0, 0, 32, 32)).resize((48, 48), Image.NEAREST).save(sortie / "breche_eclat.png") # Éclat violet de la faille.
	cristal_bleu = Image.open(donjons / "cristal_tournant" / "crystal-qubodup-ccby3-32-blue.png").convert("RGBA")   # Cristal bleu/lumière.
	cristal_bleu.crop((0, 0, 32, 32)).resize((44, 44), Image.NEAREST).save(sortie / "sort_gojo.png")    # Éclat Lumière/Ombre/Vide de Gojo.
	minerai = Image.open(donjons / "minerai_forge" / "ore_0.png").convert("RGBA")                       # Planche de minerais LPC.
	minerai.crop((0, 0, 32, 32)).resize((42, 42), Image.NEAREST).save(sortie / "minerai.png")           # Minerai brut de la carrière.
	rochers = Image.open(f.LPC / "nature" / "rochers" / "rocks.png").convert("RGBA")                    # Planche de rochers LPC.
	rochers.crop((0, 0, 64, 64)).resize((64, 64), Image.NEAREST).save(sortie / "rocher.png")            # Rocher où Gojo apparaît.
	plantes = Image.open(f.LPC / "nature" / "fleurs_plantes_champignons" / "plants.png").convert("RGBA") # Planche de plantes LPC.
	plantes.crop((0, 0, 32, 32)).resize((36, 36), Image.NEAREST).save(sortie / "plante_1.png")          # Touffe d'herbe (carte jamais vide).
	plantes.crop((32, 0, 64, 32)).resize((36, 36), Image.NEAREST).save(sortie / "plante_2.png")         # Plante de falaise (carte jamais vide).
	fond = Image.open(f.RACINE / "captures" / "combats" / "crypte_face.png").convert("RGB")             # Vraie capture de combat rocheux du jeu.
	fond.resize((960, 540), Image.NEAREST).save(sortie / "fond_carriere.png")                           # Fond 960 x 540 pour les maquettes.


# Renvoie une balise <img> positionnée vers une vraie image préparée dans scene_breche_gojo/.
def _img(nom: str, x: int, y: int, w: int, h: int) -> str:
	return (                                                                 # Place un vrai sprite pixel art aux coordonnées exactes.
		f'<img src="images/{DOSSIER}/{nom}" alt="" '
		f'style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:{h}px;'
		f'image-rendering:pixelated;pointer-events:none">'
	)


# Renvoie un badge rose « Proposé par Claude » pour respecter la règle de transparence sur la bible.
def _badge_claude() -> str:
	return (                                                                 # Étiquette explicite demandée par Issouf.
		f'<span style="display:inline-block;margin-left:6px;padding:1px 6px;'
		f'background:rgba(240,168,208,0.16);border:1px solid {CLAUDE};border-radius:4px;'
		f'font-size:10px;font-weight:700;color:{CLAUDE}">Proposé par Claude</span>'
	)


# Renvoie le bandeau supérieur rappelant la Scène 10 et les règles d'Issouf.
def _bandeau(titre: str, regle: str) -> str:
	return (                                                                 # Bandeau fixe en haut de la scène 960 x 540.
		f'<div style="position:absolute;left:16px;right:16px;top:10px;'
		f'padding:6px 12px;background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;gap:10px;z-index:6">'
		f'<b style="font-size:14px;color:{OR}">{titre}</b>'
		f'<span style="font-size:11px;color:{TEXTE_PALE}">{regle}</span></div>'
	)


# Renvoie une case manga bordée d'or ou de violet avec son titre et l'éventuel badge Claude.
def _case(x: int, y: int, w: int, h: int, titre: str, claude: bool = False, couleur: str = OR) -> str:
	badge = _badge_claude() if claude else ""                                # Ajoute le badge rose si l'élément vient de Claude.
	return (                                                                 # Cadre de case manga semi-transparent sur le décor de carrière.
		f'<div style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:{h}px;'
		f'background:rgba(18,15,26,0.78);border:2px solid {BORD_OR};border-radius:8px;'
		f'box-shadow:0 3px 12px rgba(0,0,0,0.65);overflow:hidden">'
		f'<div style="padding:5px 9px;background:rgba(28,23,38,0.92);border-bottom:1px solid {BORD};'
		f'font-size:11px;font-weight:700;color:{couleur}">{titre}{badge}</div></div>'
	)


# Renvoie une bulle de dialogue, d'émote ou de choix lisible dans une case manga.
def _bulle(x: int, y: int, w: int, qui: str, texte: str, couleur: str = OR) -> str:
	return (                                                                 # Bulle compacte avec nom/émote en couleur et réplique claire.
		f'<div style="position:absolute;left:{x}px;top:{y}px;width:{w}px;padding:5px 8px;'
		f'background:{FOND};border:1px solid {BORD_OR};border-radius:6px;line-height:1.28;z-index:4">'
		f'<div style="font-size:10px;font-weight:700;color:{couleur}">{qui}</div>'
		f'<div style="font-size:11px;color:{TEXTE}">{texte}</div></div>'
	)


# Renvoie la barre du bas résumant les repères de la scène (Plan, Silence, Musique, Règles d'Issouf).
def _barre_bas(elements: tuple) -> str:
	puces = "".join(                                                         # Construit une puce compacte par repère de mise en scène.
		f'<div style="flex:1;background:{CASE};border:1px solid {BORD};border-radius:5px;padding:4px 8px">'
		f'<div style="font-size:10px;font-weight:700;color:{VIOLET}">{ref}</div>'
		f'<div style="font-size:11px;color:{TEXTE_PALE}">{info}</div></div>'
		for ref, info in elements
	)
	return (                                                                 # Barre fixe en pied d'écran 960 x 540.
		f'<div style="position:absolute;left:16px;right:16px;bottom:10px;'
		f'display:flex;gap:8px;z-index:6">{puces}</div>'
	)


# Assemble le fond de carrière sombre du projet avec un ciel déchiré par la Brèche A/B.
def _scene_carriere(contenu: str) -> str:
	fond = (                                                                 # Vraie capture du jeu teintée pour la carrière et la Brèche.
		f'<img src="images/{DOSSIER}/fond_carriere.png" alt="" '
		f'style="position:absolute;inset:0;width:960px;height:540px;object-fit:cover;'
		f'image-rendering:pixelated;filter:brightness(0.75) contrast(1.08)">'
		f'<div style="position:absolute;inset:0;'
		f'background:radial-gradient(circle at 52% 24%, rgba(200,140,255,0.28) 0%, rgba(18,15,26,0.55) 68%)"></div>'
	)
	return f.ecran(fond + contenu, NOIR, voile=False)                        # Renvoie l'écran complet 960 x 540 sans voile parasite.


# Dessine la proposition A : planche manga en 3 cases verticales (triangle Rang A → Gojo sur rocher → éclat & choix).
def _maquette_a() -> str:
	bandeau = _bandeau(                                                      # Titre et rappel des règles d'Issouf.
		"A · Planche en 3 cases verticales (tension → silence → éclat)",
		"Scène 10 Fin Acte II · Carrière garnie de rochers et plantes · Grandes villes 2-3 quartiers",
	)
	case1 = (                                                                # Case 1 : Colosse de granit noir face au triangle du Rang A.
		_case(18, 52, 298, 412, "Case 1 · Équipe Rang A en triangle", claude=True, couleur=ROUGE)
		+ _img("breche_eclat.png", 260, 88, 40, 40)
		+ _img("colosse.png", 106, 94, 114, 114)
		+ _img("kaelen.png", 122, 224, 82, 82)
		+ _img("kyo.png", 34, 242, 74, 74)
		+ _img("shiori.png", 214, 242, 74, 74)
		+ _img("plante_1.png", 28, 320, 32, 32)
		+ _img("minerai.png", 256, 320, 34, 34)
		+ _bulle(28, 358, 278, "[💢] Kaelen, Kyo & Shiori", "« Tiens la barrière ! » · Kyo sourit, Shiori souffle sur ses doigts.", ROUGE)
	)
	case2 = (                                                                # Case 2 : Silence d'1s et apparition de Gojo sur un rocher.
		_case(330, 52, 300, 412, "Case 2 · Silence (1s) & Gojo Rang S", claude=True, couleur=VIOLET)
		+ _img("rocher.png", 442, 232, 76, 76)
		+ _img("gojo.png", 434, 146, 92, 92)
		+ _img("sort_gojo.png", 542, 160, 40, 40)
		+ _img("plante_2.png", 348, 286, 34, 34)
		+ _img("plante_1.png", 574, 286, 34, 34)
		+ _bulle(342, 90, 276, "Silence · Note claire", "Un silence total d'une seconde coupe l'orchestre épique.", VIOLET)
		+ _bulle(342, 338, 276, "[⚡] Gojo (bâille, mains en poches)", "« Oups. Juste à temps pour le dessert ? Allez, du balai, gros caillou. »", OR)
	)
	case3 = (                                                                # Case 3 : Désintégration Lumière/Ombre/Vide + 2 choix du héros.
		_case(644, 52, 298, 412, "Case 3 · Poussière & Choix du héros", claude=True)
		+ _img("colosse_eclat.png", 662, 106, 96, 112)
		+ _img("sort_gojo.png", 760, 128, 44, 44)
		+ _img("gojo.png", 826, 124, 86, 86)
		+ _img("heros.png", 672, 232, 78, 78)
		+ _img("plante_2.png", 884, 282, 32, 32)
		+ _bulle(656, 316, 274, "[!] Regard vers le héros", "« Pas mal, ton regard, petit. »", OR)
		+ _bulle(656, 386, 274, "Choix 1 / Choix 2", "1. Rester sans voix (admiration_gojo) · 2. Atteindre ce niveau (ambition_gojo)", VERT)
	)
	barre = _barre_bas((                                                     # Synthèse des repères bible et règles d'Issouf.
		("Plan [Claude]", "Ciel déchiré, triangle Rang A, Gojo sur rocher"),
		("Gestes [Claude]", "Espadon planté, dague, souffle, bâillement"),
		("Musique & Émotes", "Orchestre → silence 1s → [💢] [⚡] [!]"),
		("Règles Issouf", "Sol garni de rochers/plantes, rues larges"),
	))
	return _scene_carriere(bandeau + case1 + case2 + case3 + barre)


# Dessine la proposition B : grand cadrage vertical sur la hauteur du Colosse et Gojo en surplomb.
def _maquette_b() -> str:
	bandeau = _bandeau(                                                      # Titre et rappel des règles d'Issouf.
		"B · Grand cadrage vertical (hauteur du Colosse vs Gojo en surplomb)",
		"Bible Scène 10 · Ciel déchiré de la Brèche A/B · Carte jamais vide",
	)
	case_haut = (                                                            # Bandeau haut : ciel déchiré et Gojo apparu sur le rocher.
		_case(18, 52, 924, 138, "Plan haut · Ciel déchiré & claquement de doigts de Gojo (Rang S)", claude=True, couleur=VIOLET)
		+ _img("breche_eclat.png", 44, 102, 46, 46)
		+ _img("breche_eclat.png", 104, 96, 38, 38)
		+ _img("rocher.png", 448, 120, 64, 64)
		+ _img("gojo.png", 436, 68, 88, 88)
		+ _img("sort_gojo.png", 538, 96, 44, 44)
		+ _bulle(168, 94, 248, "[⚡] Gojo (s'étire en bâillant)", "« Oups. J'arrive trop tard pour le spectacle, ou juste à temps ? »", VIOLET)
		+ _bulle(596, 94, 330, "Silence d'une seconde", "Orchestre épique coupé net par une note claire.", OR)
	)
	case_milieu = (                                                          # Grande case centrale : Colosse géant face au triangle Rang A.
		_case(18, 198, 592, 266, "Centre · Le Colosse domine l'écran face au triangle Rang A", claude=True, couleur=ROUGE)
		+ _img("colosse.png", 242, 224, 132, 132)
		+ _img("kaelen.png", 142, 304, 84, 84)
		+ _img("kyo.png", 48, 326, 76, 76)
		+ _img("shiori.png", 386, 326, 76, 76)
		+ _img("plante_1.png", 28, 418, 34, 34)
		+ _img("minerai.png", 554, 416, 38, 38)
		+ _img("plante_2.png", 506, 418, 34, 34)
		+ _bulle(28, 232, 206, "[💢] Kaelen & Kyo", "Espadon planté, dague qui tourne.", ROUGE)
		+ _bulle(392, 232, 206, "Shiori la Voyante", "« La barrière va céder... Trop d'énergie ! »", VIOLET)
	)
	case_droite = (                                                          # Volet droit : désintégration et dialogue final avec le héros.
		_case(622, 198, 320, 266, "Droite · Désintégration & 2 Choix", claude=True)
		+ _img("colosse_eclat.png", 638, 234, 96, 112)
		+ _img("heros.png", 844, 246, 82, 82)
		+ _img("sort_gojo.png", 748, 266, 42, 42)
		+ _bulle(634, 348, 296, "[!] Gojo au héros", "« Du balai, gros caillou. On se recroisera quand tu auras monté quelques marches. »", OR)
		+ _bulle(634, 414, 296, "Drapeaux", "admiration_gojo / ambition_gojo", VERT)
	)
	barre = _barre_bas((                                                     # Synthèse des repères bible et règles d'Issouf.
		("Plan [Claude]", "Colosse géant au centre, Gojo en haut du rocher"),
		("Dialogues [Claude]", "Répliques Rang A + réplique finale de Gojo"),
		("Émotes & Son", "[💢] → [⚡] → [!] + note claire sur l'attaque"),
		("Règles Issouf", "Minerai, rochers et plantes sur les gradins"),
	))
	return _scene_carriere(bandeau + case_haut + case_milieu + case_droite + barre)


# Dessine la proposition C : 3 bandes manga horizontales plein cadre (rythme cinématographique).
def _maquette_c() -> str:
	bandeau = _bandeau(                                                      # Titre et rappel des règles d'Issouf.
		"C · Bandes manga horizontales (rythme cinématographique)",
		"Scène 10 Fin Acte II · Tous les ajouts marqués Proposé par Claude",
	)
	bande1 = (                                                               # Bande 1 : Effort désespéré du Rang A face au Colosse.
		_case(18, 52, 924, 128, "Bande 1 · Le Colosse de granit noir écrase la barrière du Rang A", claude=True, couleur=ROUGE)
		+ _img("breche_eclat.png", 32, 92, 42, 42)
		+ _img("colosse.png", 86, 76, 100, 100)
		+ _img("kaelen.png", 204, 92, 78, 78)
		+ _img("kyo.png", 292, 94, 74, 74)
		+ _img("shiori.png", 374, 94, 74, 74)
		+ _img("plante_1.png", 456, 134, 34, 34)
		+ _bulle(504, 88, 424, "[💢] Kaelen, Kyo & Shiori", "« Shiori, tiens la barrière ! » · « Attendre ? Pas mon genre ! » · « Trop d'énergie ! »", ROUGE)
	)
	bande2 = (                                                               # Bande 2 : Claquement de doigts, silence d'1s et arrivée de Gojo.
		_case(18, 188, 924, 124, "Bande 2 · Claquement de doigts : silence total d'une seconde", claude=True, couleur=VIOLET)
		+ _img("rocher.png", 42, 240, 62, 62)
		+ _img("gojo.png", 34, 210, 82, 82)
		+ _img("sort_gojo.png", 132, 232, 44, 44)
		+ _img("minerai.png", 190, 260, 38, 38)
		+ _img("plante_2.png", 238, 262, 34, 34)
		+ _bulle(288, 224, 640, "[⚡] Gojo (mains dans les poches, bâille)", "« Oups. J'arrive trop tard pour le spectacle, ou juste à temps pour le dessert ? Allez, du balai, gros caillou. »", VIOLET)
	)
	bande3 = (                                                               # Bande 3 : Colosse effacé, regard amusé vers le héros et 2 choix.
		_case(18, 320, 924, 142, "Bande 3 · Lumière, Ombre et Vide : poussière brillante & 2 choix", claude=True)
		+ _img("colosse_eclat.png", 36, 346, 94, 108)
		+ _img("sort_gojo.png", 142, 378, 44, 44)
		+ _img("gojo.png", 204, 362, 84, 84)
		+ _img("heros.png", 306, 366, 82, 82)
		+ _img("plante_1.png", 400, 412, 34, 34)
		+ _bulle(448, 356, 480, "[!] Gojo → Choix 1 & Choix 2", "« Oh ? Pas mal, ton regard, petit. » → Choix 1 : sans voix (admiration_gojo) · Choix 2 : atteindre ce niveau (ambition_gojo).", OR)
	)
	barre = _barre_bas((                                                     # Synthèse des repères bible et règles d'Issouf.
		("Plan [Claude]", "3 bandes pleines de gauche à droite"),
		("Gestes [Claude]", "Triangle tendu → bâillement → claquement de doigts"),
		("Musique", "Tension coupée net par 1 note claire"),
		("Règles Issouf", "Décor dense partout, grandes villes en quartiers"),
	))
	return _scene_carriere(bandeau + bande1 + bande2 + bande3 + barre)


# Enveloppe une maquette 960 x 540 dans le cadre responsive du site des choix.
def _cadre(ecran: str) -> str:
	return f'<div class="cadre"><div class="echelle">{ecran}</div></div>'   # Réduit l'écran 960 x 540 à la largeur du site.


# Renvoie la page « Scène manga : La Brèche de la Carrière et Gojo » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C mélangeables.
		"id": "scene_breche_gojo",                                           # Clé unique demandée pour la page.
		"nom": "Scène manga : La Brèche de la Carrière et Gojo",             # Nom dans le menu du site des choix.
		"titre": "Scène manga : La Brèche de la Carrière et Gojo",           # Grand titre affiché en haut de la page.
		"intro": (                                                           # Contexte bible Scène 10 et règles d'Issouf.
			"Fin d'Acte II devant la Brèche A/B de la Carrière (bible/ch1_scenes_dialogues.md, Scène 10) : "
			"l'Équipe Rang A (Kaelen, Kyo l'Éclair, Shiori la Voyante) forme un triangle devant le Colosse de granit noir, "
			"puis Gojo (Rang S) apparaît sur un rocher et l'efface en un claquement de doigts. "
			"Règles d'Issouf appliquées : cartes et villages jamais vides (plantes, minerai et rochers partout), "
			"grandes villes en 2 ou 3 quartiers à rues larges, et chaque élément marqué [Proposé par Claude] "
			"(Plan, Gestes, Dialogues) est signalé ainsi. Tu peux mélanger A, B et C."
		),
		"choisir": [                                                         # Les trois propositions A, B, C mélangeables.
			p(
				"A",
				"Planche en 3 cases verticales (triangle Rang A → Gojo sur rocher → éclat)",
				"Ce qui est bien : découpe clairement les 3 temps (effort [💢], silence + apparition [⚡], désintégration + choix [!]). "
				"Ce qui est moins bien : laisse moins de largeur au Colosse de granit noir.",
				_cadre(_maquette_a()),
			),
			p(
				"B",
				"Grand cadrage vertical sur le Colosse et Gojo en surplomb",
				"Ce qui est bien : met en valeur toute la hauteur du Colosse de granit noir et l'arrivée de Gojo au-dessus de la mêlée. "
				"Ce qui est moins bien : les bulles du triangle Rang A sont plus serrées.",
				_cadre(_maquette_b()),
			),
			p(
				"C",
				"Bandes manga horizontales cinématographiques (rythme large)",
				"Ce qui est bien : donne toute la largeur aux répliques de Kaelen, Kyo, Shiori et Gojo sans couper les dialogues. "
				"Ce qui est moins bien : moins de hauteur pour montrer l'écart vertical entre le Colosse et le rocher.",
				_cadre(_maquette_c()),
			),
		],
	}]
