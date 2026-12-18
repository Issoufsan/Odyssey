# choix_boss_ch1_b_1812.py : maquettes du 18/12 pour « Les boss 4 à 6 (Colosse, Gorn, Vaelor) » (A, B, C mélangeables).

import fabriquer_choix as f                                                  # Couleurs, palettes LPC et gabarits communs du site des choix.
from PIL import Image, ImageDraw, ImageEnhance                             # Découpe, teinte et assemble les vrais sprites et captures du jeu.

DOSSIER_MONSTRES = f.LPC / "monstres"                                        # Dossier des vraies planches de monstres du jeu (donnees_monstres.gd).
DOSSIER_CAPTURES = f.RACINE / "captures"                                     # Dossier des vraies captures du moteur Godot.
DOSSIER_DEST = f.IMAGES / "boss_ch1_b"                                       # Dossier cible des images copiées pour la page boss_ch1_b.
CLAUDE = "#8ec5ff"                                                           # Bleu clair pour signaler tout ce qui est « proposé par Claude ».


# Applique une teinte RVB, un léger contraste et des effets simples sur une vignette RGBA.
def _teinter_et_effets(img: Image.Image, teinte: tuple = None, halo: tuple = None, fissures: tuple = None) -> Image.Image:
	res = img.convert("RGBA")                                                # Copie l'image en RGBA pour travailler sans toucher la source.
	if teinte is not None:                                                   # Applique une teinte colorée si demandée.
		r_t, g_t, b_t = teinte                                               # Extrait les multiplicateurs rouge, vert, bleu.
		px = res.load()                                                      # Accès direct aux pixels de la vignette.
		for y in range(res.height):                                          # Parcourt chaque ligne de pixels.
			for x in range(res.width):                                       # Parcourt chaque colonne de pixels.
				r, g, b, a = px[x, y]                                        # Lit la couleur et l'opacité du pixel.
				if a > 0:                                                    # Ne modifie que les pixels visibles du sprite.
					px[x, y] = (                                             # Recalcule la couleur en bornant entre 0 et 255.
						min(255, int(r * r_t)),
						min(255, int(g * g_t)),
						min(255, int(b * b_t)),
						a,
					)
	if halo is not None:                                                     # Ajoute un halo d'aura ou de sortilège si demandé.
		dessin = ImageDraw.Draw(res)                                         # Prépare le dessin pixel art sur la vignette.
		w, h = res.size                                                      # Lit les dimensions de la vignette.
		dessin.ellipse((6, 6, w - 7, h - 7), outline=halo, width=2)          # Trace un cercle d'aura fin autour du boss.
	if fissures is not None:                                                 # Ajoute des fissures lumineuses pour les phases critiques.
		dessin = ImageDraw.Draw(res)                                         # Prépare le dessin pixel art des fissures.
		cx, cy = res.width // 2, res.height // 2                             # Repère le centre du torse du boss.
		dessin.line((cx - 8, cy - 8, cx - 2, cy, cx - 6, cy + 9), fill=fissures, width=1)   # Fissure gauche sur l'armure ou la roche.
		dessin.line((cx + 7, cy - 6, cx + 1, cy + 2, cx + 8, cy + 8), fill=fissures, width=1) # Fissure droite sur le torse.
	return ImageEnhance.Contrast(res).enhance(1.12)                          # Renforce légèrement la lisibilité sur fond sombre.


# Découpe une case dans une planche de monstre du jeu et l'enregistre en pixel art net.
def _decouper_monstre(chemin_rel: str, boite: tuple, nom_sortie: str, teinte: tuple = None,
					  halo: tuple = None, fissures: tuple = None, couronne: tuple = None) -> None:
	src = DOSSIER_MONSTRES / chemin_rel                                      # Chemin complet vers la planche réelle dans assets/.
	if not src.exists():                                                     # Ignore proprement si la planche est absente.
		return                                                               # Évite d'interrompre la fabrication du site.
	planche = Image.open(src).convert("RGBA")                                # Ouvre la planche de monstre avec sa transparence.
	vignette = planche.crop(boite)                                           # Extrait la pose exacte demandée (boite x0, y0, x1, y1).
	vignette = _teinter_et_effets(vignette, teinte, halo, fissures)          # Applique teinte, halo et fissures éventuelles.
	if couronne is not None:                                                 # Dessine la couronne cabossée de Gorn si demandée.
		couleur_c, de_travers = couronne                                     # Déballe la couleur de couronne et son inclinaison.
		dessin = ImageDraw.Draw(vignette)                                    # Prépare le tracé pixel art sur la tête du gobelin.
		dx = 4 if de_travers else 0                                          # Décale la couronne en phase 3 quand elle glisse de travers.
		dy = 2 if de_travers else 0                                          # Abaisse légèrement la couronne inclinée.
		cx = vignette.width // 2 + dx                                        # Centre horizontal de la couronne.
		top = 12 + dy                                                        # Hauteur au-dessus du crâne de Gorn.
		dessin.rectangle((cx - 6, top + 3, cx + 6, top + 5), fill=couleur_c) # Bandeau de la couronne.
		dessin.point((cx - 5, top + 1), fill=couleur_c)                      # Pointe gauche de la couronne.
		dessin.point((cx, top), fill=couleur_c)                              # Pointe centrale de la couronne.
		dessin.point((cx + 5, top + 1), fill=couleur_c)                      # Pointe droite de la couronne.
	vignette.resize((96, 96), Image.NEAREST).save(DOSSIER_DEST / nom_sortie) # Enregistre en 96x96 pixels nets sans flou.


# Assemble Vaelor le Brisé à partir des vrais calques LPC du jeu pour ses 3 phases.
def _assembler_vaelor(variante: str, phase: int, nom_sortie: str) -> None:
	tissu_cape = "Charbon" if variante == "A" else ("Rouge" if variante == "B" else "Bordeaux") # Couleur de cape selon A, B, C.
	armure = "torso/armour/legion/male" if variante == "B" else "torso/armour/plate/male"       # Cuirasse ou armure de légion.
	cheveux = "Gris" if variante == "A" else ("Blancs" if variante == "B" else "Noirs")         # Couleur de cheveux selon A, B, C.
	calques = [                                                              # Calques LPC réels tirés de assets/graphismes/lpc/.
		f._c("shadow/adult", 0),                                             # Ombre au sol standard.
		f._c("cape/tattered/bg", 5, {"tissu": tissu_cape}),                  # Cape déchirée arrière.
		f._c("body/bodies/male", 10, {"peau": "Claire"}),                    # Teint pâle de général épuisé.
		f._c("legs/pants2/male", 20, {"tissu": "Noir"}),                     # Pantalon sombre de combat.
		f._c("feet/boots/fold/male", 25, {"tissu": "Charbon"}),              # Bottes sombres.
		f._c("torso/chainmail/male", 35),                                    # Cotte de mailles sous l'armure.
		f._u(armure, 55),                                                    # Plastron lourd de général de la Brèche.
		f._c("cape/tattered/fg", 85, {"tissu": tissu_cape}),                 # Rabat avant de la cape.
		f._c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Rouges"}),   # Visage pâle aux yeux rouges.
		f._c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Rouges"}), # Expression grave et silencieuse.
		f._c("head/nose/straight/adult", 105, {"peau": "Claire"}),           # Nez droit.
		f._c("eyes/eyebrows/thick/adult", 106, {"cheveux": cheveux}),        # Sourcils marqués.
		f._c("hair/curtains/adult", 120, {"cheveux": cheveux}),              # Mèches encadrant le visage.
	]
	toile = Image.new("RGBA", (64, 64), (0, 0, 0, 0))                        # Toile transparente 64x64 pour le sprite LPC de face.
	for _, chemin, couleurs in sorted(calques, key=lambda c: c[0]):          # Trie les calques de l'arrière vers l'avant.
		if not chemin.exists():                                              # Ignore un calque absent sans bloquer.
			continue                                                         # Passe au calque suivant.
		planche = Image.open(chemin).convert("RGBA")                         # Ouvre la planche LPC réelle.
		vignette = planche.crop((0, 128, 64, 192))                           # Découpe la pose de face (rangée 2, colonne 0).
		vignette = f._recolorer_vignette(vignette, couleurs)                 # Applique les palettes du jeu.
		toile.alpha_composite(vignette)                                      # Superpose le calque sur la toile.
	teinte = (0.95, 0.95, 1.0) if phase == 1 else ((1.15, 0.85, 1.08) if phase == 2 else (1.22, 0.82, 0.78)) # Teinte par phase.
	halo = (205, 85, 225, 220) if phase == 2 else ((255, 110, 60, 235) if phase == 3 else None)             # Aura pourpre ou feu.
	fissures = (255, 150, 70, 240) if phase == 3 else None                   # Armure fissurée en phase 3 (Dernière étincelle).
	_teinter_et_effets(toile, teinte, halo, fissures).resize((96, 96), Image.NEAREST).save(DOSSIER_DEST / nom_sortie)


# Prépare toutes les images (3 vrais fonds du jeu + phases A, B, C des boss 4 à 6) dans images/boss_ch1_b/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	fonds = (                                                                # Trois vraies captures du moteur Godot (jamais vides).
		("fond_A.webp", DOSSIER_CAPTURES / "plan_jour_provisoire_route.png"),
		("fond_B.webp", DOSSIER_CAPTURES / "plan_jour_lisiere.png"),
		("fond_C.webp", DOSSIER_CAPTURES / "plan_nuit_valcreux.png"),
	)
	for nom_fond, src in fonds:                                              # Convertit chaque capture en fond 960x540 net.
		if not src.exists():                                                 # Ignore proprement si une capture manque.
			continue                                                         # Passe au fond suivant.
		img = Image.open(src).convert("RGB")                                 # Ouvre la capture réelle du jeu.
		cw, ch = min(960, img.width), min(540, img.height)                   # Borne la découpe à la taille de l'écran du jeu.
		x0 = max(0, (img.width - cw) // 2)                                   # Centre horizontalement la découpe.
		y0 = max(0, (img.height - ch) // 2)                                  # Centre verticalement la découpe.
		img.crop((x0, y0, x0 + cw, y0 + ch)).resize((960, 540), Image.NEAREST).save(DOSSIER_DEST / nom_fond, quality=85)

	teintes_colosse = {                                                      # Teintes granit noir pour les 3 propositions du Colosse.
		"A": (0.42, 0.42, 0.48),                                             # A : granit noir mat d'obsidienne.
		"B": (0.50, 0.45, 0.38),                                             # B : granit sombre veiné de terre dorée.
		"C": (0.36, 0.42, 0.58),                                             # C : granit noir aux reflets bleus de carrière.
	}
	couleurs_couronne = {                                                    # Couronnes de Gorn selon A, B, C.
		"A": (175, 182, 192, 255),                                           # A : fer-blanc cabossé.
		"B": (212, 175, 85, 255),                                            # B : laiton terni.
		"C": (248, 212, 92, 255),                                            # C : or de « Roi des Routes ».
	}
	teintes_gorn = {                                                         # Teinte de base de Gorn issue de donnees_monstres.gd.
		"A": (1.0, 0.70, 0.55),                                              # A : teinte exacte de donnees_monstres.gd.
		"B": (1.08, 0.68, 0.52),                                             # B : teinte un peu plus chaude.
		"C": (0.95, 0.78, 0.58),                                             # C : teinte ambrée de chef aguerri.
	}

	for v in ("A", "B", "C"):                                                # Génère les sprites de chaque phase pour A, B et C.
		# --- BOSS 4 : Le Colosse de granit noir (2 phases) ---
		_decouper_monstre("golem/golem-walk.png", (0, 128, 64, 192), f"colosse_p1_{v}.png",
						  teinte=teintes_colosse[v])                         # Phase 1 : Pression écrasante (marche lourde de face).
		_decouper_monstre("golem/golem-atk.png", (192, 192, 256, 288), f"colosse_p2_{v}.png",
						  teinte=teintes_colosse[v], halo=(190, 210, 255, 235), fissures=(225, 190, 255, 240)) # Phase 2 : Désintégration Gojo.

		# --- BOSS 5 : Gorn, « Le Roi des Routes » (3 phases, planche gobelins/goblinsword_0.png de donnees_monstres.gd) ---
		_decouper_monstre("gobelins/goblinsword_0.png", (0, 0, 64, 64), f"gorn_p1_{v}.png",
						  teinte=teintes_gorn[v], couronne=(couleurs_couronne[v], False)) # Phase 1 : « Place au Roi ! ».
		_decouper_monstre("gobelins/goblinsword_0.png", (512, 0, 576, 64), f"gorn_p2_{v}.png",
						  teinte=(1.12, 0.62, 0.48), halo=(110, 200, 95, 220), couronne=(couleurs_couronne[v], False)) # Phase 2 : Terrain piégé.
		_decouper_monstre("gobelins/goblinsword_0.png", (640, 0, 704, 64), f"gorn_p3_{v}.png",
						  teinte=(1.15, 0.58, 0.45), fissures=(255, 130, 90, 230), couronne=(couleurs_couronne[v], True)) # Phase 3 : Dernier coup de bluff.

		# --- BOSS 6 : Vaelor le Brisé (3 phases, calques LPC du jeu) ---
		_assembler_vaelor(v, 1, f"vaelor_p1_{v}.png")                        # Phase 1 : Duel silencieux.
		_assembler_vaelor(v, 2, f"vaelor_p2_{v}.png")                        # Phase 2 : Flammes du deuil.
		_assembler_vaelor(v, 3, f"vaelor_p3_{v}.png")                        # Phase 3 : Dernière étincelle.


# Construit une ligne horizontale affichant toutes les phases d'un boss pour la variante donnée.
def _ligne_boss(x: int, y: int, largeur: int, titre: str, meta: str, etiquette_claude: str,
				phases: list, variante: str) -> str:
	vignettes = ""                                                           # HTML des vignettes de phases côte à côte.
	for cle_img, nom_phase, legende in phases:                               # Parcourt chaque phase du boss dans l'ordre.
		vignettes += (                                                       # Boîte compacte : image 80x80 + titre + légende courte.
			f'<div style="flex:1;display:flex;flex-direction:column;align-items:center;'
			f'background:rgba(10,8,16,.72);border:1px solid #4a4258;border-radius:6px;padding:6px 5px">'
			f'<img src="images/boss_ch1_b/{cle_img}_{variante}.png" alt="{nom_phase}" '
			f'style="width:76px;height:76px;image-rendering:pixelated">'
			f'<div style="font-size:11px;font-weight:700;color:{f.OR2};margin-top:3px;text-align:center">{nom_phase}</div>'
			f'<div style="font-size:10px;line-height:1.25;color:#ded6c8;text-align:center;margin-top:2px">{legende}</div>'
			f'</div>'
		)
	return (                                                                 # Bloc complet du boss avec badge « proposé par Claude ».
		f'<div style="position:absolute;left:{x}px;top:{y}px;width:{largeur}px;'
		f'background:rgba(18,15,26,.88);border:2px solid {f.BORD};border-radius:10px;padding:8px 10px;box-sizing:border-box">'
		f'<div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:6px">'
		f'<span style="font-size:13px;font-weight:700;color:{f.OR2}">{titre} <span style="font-weight:400;color:#b8ae9e">({meta})</span></span>'
		f'<span style="font-size:10px;padding:2px 7px;border-radius:99px;background:rgba(142,197,255,.14);'
		f'border:1px solid {CLAUDE};color:{CLAUDE}">{etiquette_claude}</span>'
		f'</div>'
		f'<div style="display:flex;gap:6px">{vignettes}</div>'
		f'</div>'
	)


# Dessine la maquette 960 x 540 montrant chaque phase des boss 4 à 6 sur un vrai décor du jeu.
def _maquette(variante: str, leg_colosse: tuple, leg_gorn: tuple, leg_vaelor: tuple) -> str:
	fond = (                                                                 # Vraie capture du jeu en arrière-plan (cartes jamais vides).
		f'<img src="images/boss_ch1_b/fond_{variante}.webp" alt="Décor du jeu" '
		f'style="position:absolute;left:0;top:0;width:960px;height:540px;object-fit:cover;image-rendering:pixelated">'
	)
	voile = (                                                                # Voile léger pour garder les textes bien lisibles.
		'<div style="position:absolute;inset:0;background:rgba(10,8,16,.46)"></div>'
	)
	bandeau = (                                                              # Bandeau haut rappelant le mélange A/B/C et les repères.
		f'<div style="position:absolute;left:18px;right:18px;top:10px;padding:5px 12px;'
		f'background:rgba(18,15,26,.92);border:2px solid {f.BORD};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;font-size:12px;color:#ece6d8">'
		f'<span><b style="color:{f.OR2}">Variante {variante}</b> — Propositions A, B, C mélangeables par boss</span>'
		f'<span style="color:{CLAUDE}">Bleu = proposé par Claude dans la bible</span>'
		f'</div>'
	)
	bloc_colosse = _ligne_boss(                                              # Boss 4 en haut à gauche (2 phases).
		18, 48, 454,
		"Boss 4 • Colosse de granit noir",
		"Nv 12 • ~400 PV • Terre",
		"Phases + Gojo : proposé par Claude",
		[
			("colosse_p1", "Phase 1 : Pression écrasante", leg_colosse[0]),
			("colosse_p2", "Phase 2 : Désintégration (Gojo)", leg_colosse[1]),
		],
		variante,
	)
	bloc_gorn = _ligne_boss(                                                 # Boss 5 en haut à droite (3 phases).
		488, 48, 454,
		"Boss 5 • Gorn « Le Roi des Routes »",
		"Nv 9 • ~190 PV • Plante",
		"Phases Acte III + piège : proposé par Claude",
		[
			("gorn_p1", "Ph. 1 : Place au Roi !", leg_gorn[0]),
			("gorn_p2", "Ph. 2 : Terrain piégé", leg_gorn[1]),
			("gorn_p3", "Ph. 3 : Coup de bluff", leg_gorn[2]),
		],
		variante,
	)
	bloc_vaelor = _ligne_boss(                                               # Boss 6 sur toute la largeur en bas (3 phases).
		18, 286, 924,
		"Boss 6 • Vaelor le Brisé (Boss final Chapitre 1)",
		"Nv 12 • ~260 PV • Feu",
		"Phases + note : proposé par Claude",
		[
			("vaelor_p1", "Phase 1 (100→65 %) : Duel silencieux", leg_vaelor[0]),
			("vaelor_p2", "Phase 2 (65→30 %) : Flammes du deuil", leg_vaelor[1]),
			("vaelor_p3", "Phase 3 (30→0 %) : Dernière étincelle", leg_vaelor[2]),
		],
		variante,
	)
	return f.ecran(fond + voile + bandeau + bloc_colosse + bloc_gorn + bloc_vaelor, "#120f1a", voile=False)


# Renvoie la page « Les boss 4 à 6 (Colosse, Gorn, Vaelor) » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Une seule page avec les trois propositions A, B, C.
		"id": "boss_ch1_b",                                                  # Identifiant unique de la page dans le site des choix.
		"nom": "Les boss 4 à 6 (Colosse, Gorn, Vaelor)",                     # Titre court dans l'onglet et la liste.
		"titre": "Les boss 4 à 6 (Colosse, Gorn, Vaelor)",                   # Grand titre affiché en haut de la page.
		"intro": "Bible Ch. 1 (section 8, Boss 4 à 6) : chaque phase en image avec les vrais sprites du jeu. "
		         "Les phases des trois boss, la scène d'entrée de Gojo, le piège à ronces de Gorn et les notes de fin sont marqués « proposé par Claude ». "
		         "Tu peux garder une variante entière ou mélanger A, B, C par boss. "
		         "Rappel Issouf : cartes jamais vides (plantes et décor partout), grandes villes en 2–3 quartiers, rues larges.",
		"choisir": [                                                         # Les trois propositions A, B, C à départager ou mélanger.
			p(
				"A",
				"Fidèle et sobre (couleurs du jeu)",
				"Colosse granit noir mat + halo bleu/violet de Gojo ; Gorn teinte exacte de donnees_monstres.gd et couronne fer-blanc ; "
				"Vaelor cape cendre, flammes pourpres en phase 2 et fissures orange en phase 3.",
				_maquette(
					"A",
					("3 tours de survie avec Rang A", "Poings levés, pulvérisé par Gojo"),
					("Massue + 2 gobelins", "Ronces et tonneaux", "Couronne de travers"),
					("Épée baissée, frappes précises", "Feu pourpre ×2/tour (Sept + Lysa)", "Armure fissurée, Jugement de la Brèche"),
				),
			),
			p(
				"B",
				"Contrasté et théâtral (auras marquées)",
				"Colosse veiné de terre dorée avant le choc ; Gorn teinte chaude, ronces vives et couronne laiton ; "
				"Vaelor en armure de légion rouge de la Brèche avec aura pourpre plus intense.",
				_maquette(
					"B",
					("Terre sombre veinée, onde sismique", "Éclat Lumière/Ombre/Vide de Gojo"),
					("Parade fanfaronne", "Cour piégée, faible au Feu", "Coups désespérés"),
					("Avance lente et lourde", "Brèche Rouge élargie derrière lui", "Charge télégraphiée à briser"),
				),
			),
			p(
				"C",
				"Dramatique de fin d'acte (sombre et vif)",
				"Colosse granit bleu-noir de carrière ; Gorn ambré avec couronne dorée de « Roi des Routes » ; "
				"Vaelor en cuirasse sombre et cape bordeaux sous la Brèche Rouge nocturne.",
				_maquette(
					"C",
					("Mur infranchissable 400 PV", "Désintégration en un sortilège"),
					("Renforts gobelins en ligne", "Pièges à ronces Acte III", "À genoux mais négocie encore"),
					("Duel muet dans les cendres", "Lame de cendre + Vague pourpre", "Murmure un prénom avant de tomber"),
				),
			),
		],
	}]
