# choix_pierrelune_plan_1812.py : maquettes du 18/12 pour « Pierrelune : le village de mineurs » (propositions A, B, C).

import fabriquer_choix as f                                                  # Couleurs, sprites et gabarits communs du site des choix.
from PIL import Image                                                        # Découpe et prépare les vraies images LPC du projet.

NOIR = "#120f1a"                                                             # Fond sombre des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond semi-transparent pour lire les légendes sur le plan.
BORD_OR = "#dab867"                                                          # Bord doré des encadrés principaux.
OR = "#f2cc73"                                                               # Or vif des titres et des lieux clés.
CASE = "#1c1726"                                                             # Fond d'une fiche ou pastille.
BORD = "#3d3350"                                                             # Bord discret d'une pastille.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
BLEU = "#78c8ff"                                                             # Bleu des lanternes de Pierrelune et des repères miniers.
VERT = "#9ee88c"                                                             # Vert des plantes et des décors de nature.
CLAUDE = "#f0a8d0"                                                           # Rose doux pour signaler chaque élément « proposé par Claude ».
DOSSIER = "pierrelune_plan"                                                  # Sous-dossier des images dans outils/choix_site/images/.


# Prépare toutes les vraies images du jeu (sprites PNJ, mine, wagonnets, lanternes, plantes) dans pierrelune_plan/.
def images() -> None:
	sortie = f.IMAGES / DOSSIER                                              # Dossier cible dans outils/choix_site/images/pierrelune_plan/.
	sortie.mkdir(parents=True, exist_ok=True)                                # Crée le dossier s'il n'existe pas encore.
	pnj = f.LPC / "personnages" / "pnj"                                      # Dossier des vrais personnages LPC du projet.
	f.sprite_dossier(pnj / "gaspard" / "standard" / "walk", sortie / "gaspard.png", rangee=2, taille=128)    # Sprite de Maître Gaspard.
	f.sprite_dossier(pnj / "osric" / "standard" / "walk", sortie / "mathurin.png", rangee=2, taille=128)     # Sprite du vieux Mathurin.
	f.sprite_dossier(pnj / "sana" / "standard" / "walk", sortie / "nori.png", rangee=2, taille=128)          # Sprite de Nori (proposé par Claude).
	f.sprite_dossier(pnj / "bram" / "standard" / "walk", sortie / "ren.png", rangee=2, taille=128)           # Sprite de Ren (proposé par Claude).
	f.sprite_dossier(pnj / "jin" / "standard" / "walk", sortie / "jin.png", rangee=2, taille=128)            # Sprite de Jin (présent à l'Acte II).
	grotte = Image.open(f.LPC / "donjons" / "entree_grotte" / "cave-opening.png").convert("RGBA")            # Vraie entrée de grotte LPC (96x64).
	grotte.resize((144, 96), Image.NEAREST).save(sortie / "mine_entree.png")                                 # Sauve l'entrée de la Mine Chantante.
	cristal = Image.open(f.LPC / "donjons" / "cristal_tournant" / "crystal-qubodup-ccby3-32-blue.png").convert("RGBA")   # Cristal bleu 256x32.
	cristal.crop((0, 0, 32, 32)).resize((48, 48), Image.NEAREST).save(sortie / "lanterne_bleue.png")         # Icône des lanternes bleues.
	feu = Image.open(f.LPC / "nature" / "feu_de_camp" / "NewerCampFire.png").convert("RGBA")                 # Brasero / feu de camp LPC (320x64).
	feu.crop((0, 0, 64, 64)).resize((64, 64), Image.NEAREST).save(sortie / "brasero.png")                    # Brasero de nuit (proposé par Claude).
	wagon = Image.open(f.LPC / "donjons" / "wagonnets_rails" / "lpc-mine-cart-carts.png").convert("RGBA")    # Planche de wagonnets (192x128).
	wagon.crop((0, 0, 64, 64)).resize((64, 64), Image.NEAREST).save(sortie / "wagonnet.png")                 # Chariot de roche (proposé par Claude).
	etal = Image.open(f.LPC / "ville" / "etal_marchand" / "vendors_table_3.png").convert("RGBA")             # Étal marchand LPC (224x96).
	etal.resize((112, 48), Image.NEAREST).save(sortie / "etal_nori.png")                                     # Étal de la boutique de Nori.
	plantes = Image.open(f.LPC / "nature" / "fleurs_plantes_champignons" / "plants.png").convert("RGBA")     # Planche de plantes LPC (512x1024).
	plantes.crop((0, 0, 32, 32)).resize((48, 48), Image.NEAREST).save(sortie / "plante_1.png")               # Touffe d'herbe et fleurs de montagne.
	plantes.crop((32, 0, 64, 32)).resize((48, 48), Image.NEAREST).save(sortie / "plante_2.png")              # Fougère / plante pour garnir les bords.
	valcreux = Image.open(f.RACINE / "captures" / "plan_jour_valcreux.png").convert("RGB")                   # Capture réelle d'un village du jeu.
	valcreux.crop((0, 0, 640, 360)).resize((320, 180), Image.NEAREST).save(sortie / "ref_valcreux.png")      # Aperçu de référence d'une carte pleine.


# Renvoie une balise <img> pointant vers une image préparée dans pierrelune_plan/.
def _img(nom: str, x: int, y: int, w: int, h: int) -> str:
	return (                                                                 # Place un vrai sprite pixel art aux coordonnées exactes.
		f'<img src="images/{DOSSIER}/{nom}" alt="" '
		f'style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:{h}px;'
		f'image-rendering:pixelated;pointer-events:none">'
	)


# Renvoie un bloc bâtiment stylisé sur le plan avec son nom et une mention éventuelle « proposé par Claude ».
def _batiment(x: int, y: int, w: int, h: int, titre: str, detail: str, claude: bool = False) -> str:
	badge = f' <span style="color:{CLAUDE};font-size:10px">[Proposé par Claude]</span>' if claude else ""   # Marque explicite si proposé par Claude.
	return (                                                                 # Maison ou bâtiment de pierre grise avec toit d'ardoise.
		f'<div style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:{h}px;'
		f'background:linear-gradient(180deg,#394154 0 38%,#636875 38% 100%);'
		f'border:2px solid {BORD_OR};border-radius:6px;padding:5px 7px;'
		f'box-shadow:0 3px 10px rgba(0,0,0,0.55);line-height:1.25">'
		f'<div style="font-size:12px;font-weight:700;color:{OR}">{titre}{badge}</div>'
		f'<div style="font-size:10px;color:{TEXTE};margin-top:3px">{detail}</div></div>'
	)


# Renvoie une pastille PNJ avec le vrai sprite LPC et sa place dans le village.
def _pnj(sprite: str, x: int, y: int, nom: str, lieu: str, claude: bool = False) -> str:
	tag = f'<span style="color:{CLAUDE}"> (proposé par Claude)</span>' if claude else ""                    # Mention demandée par la règle d'Issouf.
	image_html = (                                                           # Affiche le sprite réel ou la lanterne bleue pour Biscotte.
		f'<img src="images/{DOSSIER}/{sprite}" alt="" '
		f'style="width:32px;height:32px;image-rendering:pixelated;flex:none">'
	)
	return (                                                                 # Pastille lisible posée près du lieu du personnage.
		f'<div style="position:absolute;left:{x}px;top:{y}px;display:flex;align-items:center;gap:6px;'
		f'background:{FOND};border:1px solid {BLEU};border-radius:6px;padding:3px 7px;'
		f'box-shadow:0 2px 6px rgba(0,0,0,0.55);max-width:220px">'
		f'{image_html}'
		f'<div style="line-height:1.2"><div style="font-size:11px;font-weight:700;color:{OR}">{nom}{tag}</div>'
		f'<div style="font-size:10px;color:{TEXTE_PALE}">{lieu}</div></div></div>'
	)


# Renvoie le bandeau supérieur rappelant la taille de carte et le thème minier.
def _bandeau(titre: str, regle: str) -> str:
	return (                                                                 # Bandeau fixe en haut de la scène 960 x 540.
		f'<div style="position:absolute;left:16px;right:16px;top:10px;'
		f'padding:6px 14px;background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;gap:12px">'
		f'<b style="font-size:14px;color:{OR}">{titre}</b>'
		f'<span style="font-size:11px;color:{TEXTE_PALE}">{regle}</span></div>'
	)


# Renvoie la barre du bas résumant les règles respectées (rues larges, décor partout, PNJ, proposé par Claude).
def _barre_bas(elements: tuple) -> str:
	puces = "".join(                                                         # Construit une puce compacte par point clé du plan.
		f'<div style="flex:1;background:{CASE};border:1px solid {BORD};border-radius:5px;padding:5px 8px">'
		f'<div style="font-size:10px;font-weight:700;color:{BLEU}">{ref}</div>'
		f'<div style="font-size:11px;font-weight:700;color:{OR}">{nom}</div>'
		f'<div style="font-size:10px;color:{TEXTE_PALE}">{info}</div></div>'
		for ref, nom, info in elements
	)
	return (                                                                 # Barre fixe en bas de l'écran 960 x 540.
		f'<div style="position:absolute;left:16px;right:16px;bottom:10px;'
		f'display:flex;gap:8px">{puces}</div>'
	)


# Pose des touffes de plantes et lanternes bleues sur les bords pour respecter la règle « jamais de carte vide ».
def _decor_montagne() -> str:
	positions = ((28, 76), (885, 76), (26, 235), (890, 235), (30, 390), (888, 390), (245, 415), (685, 415))  # Points de verdure en bordure.
	plantes = "".join(                                                       # Alterne les deux vraies plantes LPC du projet.
		_img("plante_1.png" if i % 2 == 0 else "plante_2.png", x, y, 36, 36)
		for i, (x, y) in enumerate(positions)
	)
	lanternes = (                                                            # Halo et cristaux bleus le long des façades.
		_img("lanterne_bleue.png", 195, 118, 28, 28)
		+ _img("lanterne_bleue.png", 735, 118, 28, 28)
		+ _img("lanterne_bleue.png", 466, 265, 28, 28)
	)
	return plantes + lanternes                                               # Combine nature de montagne et éclairage bleu.


# Dessine la proposition A : grande rue minière en pente (1 carte 84 x 64 cases).
def _maquette_a() -> str:
	sol = (                                                                  # Falaise nord, large rue pavée centrale et rails de chariots.
		'<div style="position:absolute;inset:0;background:linear-gradient(180deg,#262833 0 26%,#383b46 26% 100%)"></div>'
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<rect x="390" y="135" width="180" height="330" rx="8" fill="#525663" stroke="#7a7f90" stroke-width="2"/>'
		'<line x1="468" y1="145" x2="468" y2="455" stroke="#b89a64" stroke-width="4" stroke-dasharray="10 6"/>'
		'<line x1="492" y1="145" x2="492" y2="455" stroke="#b89a64" stroke-width="4" stroke-dasharray="10 6"/>'
		'<rect x="90" y="255" width="800" height="64" rx="6" fill="#4b4f5c" opacity="0.85"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Titre de la proposition A et taille de la carte.
		"A · Rue minière en pente (1 grande carte · 84 × 64 cases)",
		"Rues larges (5 cases) · De la Mine au nord jusqu'à l'entrée sud",
	)
	lieux = (                                                                # Tous les lieux clés de bible/ch1_lieux.md §3.
		_img("mine_entree.png", 408, 62, 144, 96)
		+ _batiment(175, 86, 195, 68, "Comptoir des carriers", "Plan des galeries et paie des mineurs.")
		+ _batiment(590, 86, 200, 68, "Boutique de Nori", "Minerais, cotte des carriers, Homura.", claude=True)
		+ _img("etal_nori.png", 636, 152, 92, 40)
		+ _batiment(115, 220, 185, 68, "Taverne de pierre", "Chants des mineurs et repos au chaud.")
		+ _batiment(640, 220, 195, 68, "Forge minière", "Outils des carriers et trempe du fer.")
		+ _batiment(120, 342, 205, 66, "Maison du vieux Mathurin", "Au calme à l'ouest · Quête de la lettre.")
		+ _batiment(635, 342, 210, 66, "Balcon du treuil", "Coffre oublié : 2 pierres + 35 pièces.", claude=True)
		+ _img("wagonnet.png", 448, 228, 56, 56)
		+ _img("brasero.png", 345, 280, 48, 48)
	)
	pnjs = (                                                                 # Emplacements des PNJ de ch1_personnages.md §6.
		_pnj("gaspard.png", 172, 156, "Maître Gaspard", "Devant le Comptoir des carriers")
		+ _pnj("nori.png", 585, 192, "Nori", "Échoppe près de la mine", claude=True)
		+ _pnj("ren.png", 362, 156, "Ren & Biscotte", "Entrée de la Mine Chantante", claude=True)
		+ _pnj("jin.png", 315, 326, "Jin (Acte II)", "Sur la place près du brasero")
		+ _pnj("mathurin.png", 120, 410, "Le vieux Mathurin", "Devant sa maison à l'ouest")
	)
	barre = _barre_bas((                                                     # Rappel des 4 points clés de la maquette A.
		("CH1 · §3", "Taille & rues", "84 × 64 cases · grand-rue 5 cases"),
		("Proposé par Claude", "Rails & brasero", "Chariots le jour, braseros la nuit"),
		("PNJ §6", "Tous placés", "Gaspard, Mathurin, Nori, Ren, Biscotte, Jin"),
		("Règle décor", "Jamais vide", "Plantes de montagne et lanternes bleues"),
	))
	return f.ecran(sol + _decor_montagne() + lieux + pnjs + bandeau + barre, NOIR, voile=False)


# Dessine la proposition B : grande place centrale en étoile (1 carte 84 x 64 cases).
def _maquette_b() -> str:
	sol = (                                                                  # Grande place ronde au centre et 4 larges avenues en croix.
		'<div style="position:absolute;inset:0;background:linear-gradient(180deg,#252834 0 24%,#343845 24% 100%)"></div>'
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<rect x="405" y="120" width="150" height="350" fill="#4f5463"/>'
		'<rect x="110" y="238" width="740" height="90" fill="#4f5463"/>'
		'<circle cx="480" cy="282" r="112" fill="#5c6173" stroke="#dab867" stroke-width="2" stroke-dasharray="6 5"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Titre de la proposition B et logique d'orientation.
		"B · Grande place centrale en étoile (1 grande carte · 84 × 64 cases)",
		"4 rues larges partent du brasero central · Repérage immédiat",
	)
	lieux = (                                                                # Bâtiments répartis autour de la place en étoile.
		_img("mine_entree.png", 408, 56, 144, 96)
		+ _batiment(170, 74, 200, 66, "Comptoir des carriers", "À gauche de la Mine Chantante.")
		+ _batiment(590, 74, 200, 66, "Balcon du treuil", "Coffre caché près des poulies.", claude=True)
		+ _batiment(78, 182, 195, 66, "Maison du vieux Mathurin", "Quartier ouest bordé de fougères.")
		+ _batiment(685, 182, 195, 66, "Boutique de Nori", "Étal et gemmes à l'est.", claude=True)
		+ _batiment(90, 336, 195, 64, "Taverne de pierre", "Sud-ouest de la grand-place.")
		+ _batiment(675, 336, 195, 64, "Forge minière", "Sud-est · Homura & outils.")
		+ _img("brasero.png", 448, 250, 64, 64)
		+ _img("wagonnet.png", 452, 152, 52, 52)
	)
	pnjs = (                                                                 # PNJ placés autour de la place et de la mine.
		_pnj("gaspard.png", 170, 142, "Maître Gaspard", "Entre Comptoir et Mine")
		+ _pnj("ren.png", 565, 142, "Ren & Biscotte", "Devant la Mine Chantante", claude=True)
		+ _pnj("mathurin.png", 78, 252, "Le vieux Mathurin", "Devant sa porte à l'ouest")
		+ _pnj("nori.png", 685, 252, "Nori", "Devant son étal à l'est", claude=True)
		+ _pnj("jin.png", 365, 332, "Jin (Acte II)", "Au brasero sur la place")
	)
	barre = _barre_bas((                                                     # Rappel des 4 points clés de la maquette B.
		("CH1 · §3", "Place centrale", "84 × 64 cases · 4 rues de 4-5 cases"),
		("Proposé par Claude", "Vie du village", "Brasero central + chants en chœur"),
		("PNJ §6", "Visibles vite", "Tous autour de la place et du nord"),
		("Règle décor", "Jamais vide", "Rochers, plantes et lanternes bleues"),
	))
	return f.ecran(sol + _decor_montagne() + lieux + pnjs + bandeau + barre, NOIR, voile=False)


# Dessine la proposition C : village en deux paliers / 2 cartes reliées (Bas-Pierrelune + Haut-Pierrelune).
def _maquette_c() -> str:
	fond = (                                                                 # Sépare visuellement les 2 cartes côte à côte (Bas et Haut).
		'<div style="position:absolute;inset:0;background:#1a1c26"></div>'
		'<div style="position:absolute;left:20px;top:58px;width:448px;height:408px;'
		'background:#323643;border:2px solid #7a7f90;border-radius:10px"></div>'
		'<div style="position:absolute;left:492px;top:58px;width:448px;height:408px;'
		'background:#292c38;border:2px solid #dab867;border-radius:10px"></div>'
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<rect x="44" y="242" width="400" height="52" rx="6" fill="#4f5463"/>'
		'<rect x="516" y="220" width="400" height="56" rx="6" fill="#4f5463"/>'
		'<path d="M 442 268 L 518 248" stroke="#f2cc73" stroke-width="5" stroke-dasharray="7 4"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Titre de la proposition C (2 quartiers reliés).
		"C · Deux paliers / 2 cartes reliées (Bas-Pierrelune + Haut-Pierrelune)",
		"Règle des grands bourgs en quartiers · 2 cartes de 64 × 48 cases",
	)
	bas = (                                                                  # Carte 1 à gauche : Bas-Pierrelune (vie quotidienne et calme).
		'<div style="position:absolute;left:32px;top:64px;font-size:12px;font-weight:700;color:#78c8ff">'
		'Carte 1 · Bas-Pierrelune (Arrivée, commerces & maisons)</div>'
		+ _batiment(36, 94, 195, 66, "Taverne de pierre", "Accueil des voyageurs et chants.")
		+ _batiment(252, 94, 195, 66, "Forge minière", "Équipement des carriers.")
		+ _batiment(40, 310, 210, 66, "Maison du vieux Mathurin", "Coin paisible avec fleurs et banc.")
		+ _img("brasero.png", 332, 312, 52, 52)
		+ _pnj("mathurin.png", 40, 382, "Le vieux Mathurin", "Au calme en bas du village")
		+ _pnj("jin.png", 268, 378, "Jin (Acte II)", "Près du brasero du bas")
	)
	haut = (                                                                 # Carte 2 à droite : Haut-Pierrelune (mine, carrière et treuil).
		'<div style="position:absolute;left:504px;top:64px;font-size:12px;font-weight:700;color:#f2cc73">'
		'Carte 2 · Haut-Pierrelune (Mine Chantante & Carrière)</div>'
		+ _img("mine_entree.png", 644, 84, 144, 96)
		+ _batiment(506, 94, 134, 72, "Comptoir", "Maître Gaspard.")
		+ _batiment(792, 94, 136, 72, "Boutique Nori", "Minerais.", claude=True)
		+ _batiment(736, 306, 190, 66, "Balcon du treuil", "Coffre caché + rails.", claude=True)
		+ _img("wagonnet.png", 600, 286, 56, 56)
		+ _pnj("gaspard.png", 506, 174, "Maître Gaspard", "Devant le Comptoir")
		+ _pnj("nori.png", 726, 174, "Nori", "Échoppe du haut", claude=True)
		+ _pnj("ren.png", 514, 368, "Ren & Biscotte", "Entrée de la Mine", claude=True)
	)
	barre = _barre_bas((                                                     # Rappel des 4 points clés de la maquette C.
		("Règle quartiers", "2 cartes liées", "Bas calme + Haut minier en terrasse"),
		("Proposé par Claude", "Escalier & treuil", "Rampe large entre les 2 cartes"),
		("PNJ §6", "Par quartier", "Mathurin & Jin en bas · Mineurs en haut"),
		("Règle décor", "Jamais vide", "Plantes et lanternes sur les 2 cartes"),
	))
	return f.ecran(fond + _decor_montagne() + bas + haut + bandeau + barre, NOIR, voile=False)


# Enveloppe une scène 960 x 540 dans le cadre responsive du site des choix.
def _cadre(ecran: str) -> str:
	return f'<div class="cadre"><div class="echelle">{ecran}</div></div>'   # Réduit l'écran 960 x 540 à la largeur du site.


# Renvoie la page « Pierrelune : le village de mineurs » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C mélangeables.
		"id": "pierrelune_plan",                                             # Identifiant unique demandé pour cette page.
		"nom": "Pierrelune : le village de mineurs",                         # Nom court dans le menu du site.
		"titre": "Pierrelune : le village de mineurs",                       # Grand titre affiché en haut de la page.
		"intro": (                                                           # Résumé des sources de la bible et des règles d'Issouf.
			"Plan de Pierrelune (bible/ch1_lieux.md §3 et ch1_personnages.md §6) avec les vrais sprites "
			"et décors LPC du jeu. Règles respectées : rues larges, cartes jamais vides (plantes, rochers "
			"et lanternes bleues partout), et tout ce qui vient des ajouts « proposé par Claude » dans la "
			"bible est indiqué en rose. Tu peux mélanger les idées de A, B et C."
		),
		"choisir": [                                                         # Les trois propositions A, B, C mélangeables.
			p(
				"A",
				"Rue minière en pente (1 grande carte 84 × 64)",
				"Légende : lisible d'un coup d'œil du bas vers la Mine Chantante grâce aux rails ; "
				"moins de séparation entre la maison calme de Mathurin et la zone de travail.",
				_cadre(_maquette_a()),
			),
			p(
				"B",
				"Grande place centrale en étoile (1 grande carte 84 × 64)",
				"Légende : impossible de se perdre autour du grand brasero central ; "
				"forme plus carrée et moins « village accroché à la montagne ».",
				_cadre(_maquette_b()),
			),
			p(
				"C",
				"Village en deux paliers reliés (2 cartes : Bas + Haut)",
				"Légende : suit l'idée des quartiers séparés (calme en bas, mine et treuil en haut) ; "
				"demande une transition d'écran entre les deux moitiés du village.",
				_cadre(_maquette_c()),
			),
		],
	}]
