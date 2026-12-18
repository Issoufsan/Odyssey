# choix_breche_rouge_1812.py : maquettes du 18/12 pour « Valcreux sous la Brèche Rouge » (propositions A, B, C).

import fabriquer_choix as f                                                  # Couleurs, sprites et gabarits communs du site des choix.
from PIL import Image, ImageEnhance                                          # Prépare les vraies images LPC, captures et teintes d'orage.

NOIR = "#120f1a"                                                             # Fond sombre des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 12, 20, 0.92)"                                              # Fond sombre semi-transparent pour lire les légendes sur le plan.
BORD_OR = "#dab867"                                                          # Bord doré des encadrés principaux.
OR = "#f2cc73"                                                               # Or vif des titres, reliques et repères clés.
CASE = "#1c1726"                                                             # Fond d'une pastille ou d'une fiche.
BORD = "#3d3350"                                                             # Bord discret d'une pastille.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
ROUGE = "#ff5c5c"                                                            # Rouge sang pour le tourbillon de la Brèche Rouge et Vaelor.
VERT = "#9ee88c"                                                             # Vert des plantes (règle d'Issouf : cartes jamais vides).
CLAUDE = "#f0a8d0"                                                           # Rose doux pour signaler chaque élément « proposé par Claude ».
DOSSIER = "breche_rouge"                                                     # Sous-dossier des images dans outils/choix_site/images/.


# Prépare toutes les vraies images du jeu (plan 84x64, sprites LPC, boss, cristaux, flammes, plantes) dans breche_rouge/.
def images() -> None:
	sortie = f.IMAGES / DOSSIER                                              # Dossier cible dans outils/choix_site/images/breche_rouge/.
	sortie.mkdir(parents=True, exist_ok=True)                                # Crée le dossier s'il n'existe pas encore.
	pnj = f.LPC / "personnages" / "pnj"                                      # Dossier des vrais personnages LPC du projet.
	f.sprite_dossier(pnj / "jin" / "standard" / "walk", sortie / "heros.png", rangee=2, taille=128)         # Sprite du héros.
	f.sprite_dossier(pnj / "aldric" / "standard" / "walk", sortie / "aldren.png", rangee=2, taille=128)     # Sprite de Maître Aldren.
	f.sprite_dossier(pnj / "sana" / "standard" / "walk", sortie / "sana.png", rangee=2, taille=128)         # Sprite de Sana.
	f.sprite_dossier(pnj / "ysolde" / "standard" / "walk", sortie / "ysolde.png", rangee=2, taille=128)     # Sprite de Mère Ysolde.
	f.sprite_dossier(pnj / "bram" / "standard" / "walk", sortie / "brunn.png", rangee=2, taille=128)        # Sprite de Brunn le forgeron.
	vaelor = Image.open(f.LPC / "monstres" / "minotaure" / "PNG" / "48x64" / "minotaur-red-NESW.png").convert("RGBA")   # Planche de Vaelor le Brisé.
	vaelor.crop((0, 128, 48, 192)).resize((84, 112), Image.NEAREST).save(sortie / "vaelor.png")             # Découpe Vaelor de face.
	horde = Image.open(f.LPC / "monstres" / "diablotin" / "walk - sword.png").convert("RGBA")               # Planche d'ennemi corrompu LPC.
	horde.crop((0, 128, 64, 192)).resize((64, 64), Image.NEAREST).save(sortie / "corrompu.png")             # Découpe un ennemi de la horde.
	cristal = Image.open(f.LPC / "donjons" / "cristal_tournant" / "crystal-qubodup-ccby3-32-orange.png").convert("RGBA") # Cristal de base LPC.
	cristal.crop((0, 0, 32, 32)).resize((44, 44), Image.NEAREST).save(sortie / "cristal_rouge.png")         # Éclat de la Brèche Rouge.
	feu = Image.open(f.LPC / "nature" / "feu_de_camp" / "CampFireFinished.png").convert("RGBA")             # Planche de feu LPC.
	cote_feu = min(64, feu.width, feu.height)                                                               # Taille sûre d'une case de feu.
	feu.crop((0, 0, cote_feu, cote_feu)).resize((48, 48), Image.NEAREST).save(sortie / "feu.png")           # Flammes et braises d'incendie.
	plantes = Image.open(f.LPC / "nature" / "fleurs_plantes_champignons" / "plants.png").convert("RGBA")    # Planche de plantes LPC (512x1024).
	plantes.crop((0, 0, 32, 32)).resize((36, 36), Image.NEAREST).save(sortie / "plante_1.png")              # Touffe d'herbe pour garnir les bords.
	plantes.crop((32, 0, 64, 32)).resize((36, 36), Image.NEAREST).save(sortie / "plante_2.png")             # Buisson pour garder la carte pleine.
	epee = Image.open(f.IMAGES / "nouveau" / "W_Sword001.png").convert("RGBA")                              # Icône de l'Épée Scellée.
	epee.resize((40, 40), Image.NEAREST).save(sortie / "epee_scellee.png")                                  # Enregistre l'Épée Scellée.
	plan = Image.open(f.IMAGES / "nouveau" / "village_A.webp").convert("RGB")                               # Plan actuel 84 x 64 de Valcreux.
	plan.resize((960, 540), Image.NEAREST).save(sortie / "valcreux_plan.png")                               # Plan net de base (960 x 540).
	plan_nuit = ImageEnhance.Brightness(plan.resize((960, 540), Image.NEAREST)).enhance(0.55)               # Assombrit le plan pour la nuit d'orage.
	plan_nuit.save(sortie / "valcreux_orage.png")                                                           # Version nuit d'orage du plan 84 x 64.
	capture = Image.open(f.RACINE / "captures" / "plan_jour_valcreux.png").convert("RGB")                   # Capture réelle du village dans le moteur.
	capture.crop((0, 0, 640, 360)).resize((240, 135), Image.NEAREST).save(sortie / "ref_valcreux.png")      # Vignette de référence du village réel.


# Renvoie une balise <img> pointant vers une image préparée dans breche_rouge/.
def _img(nom: str, x: int, y: int, w: int, h: int) -> str:
	return (                                                                 # Place un vrai sprite pixel art aux coordonnées exactes.
		f'<img src="images/{DOSSIER}/{nom}" alt="" '
		f'style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:{h}px;'
		f'image-rendering:pixelated;pointer-events:none">'
	)


# Renvoie le bandeau supérieur avec le titre, le format 84 x 64 et la règle d'Issouf.
def _bandeau(titre: str, sous_titre: str) -> str:
	return (                                                                 # Bandeau fixe en haut de la scène 960 x 540.
		f'<div style="position:absolute;left:16px;right:16px;top:12px;'
		f'padding:7px 14px;background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;gap:12px">'
		f'<b style="font-size:15px;color:{OR}">{titre}</b>'
		f'<span style="font-size:12px;color:{TEXTE_PALE}">{sous_titre}</span></div>'
	)


# Renvoie une pastille de lieu ou d'événement posée sur le plan de Valcreux.
def _etiquette(x: int, y: int, titre: str, detail: str, couleur: str = OR, claude: bool = False) -> str:
	badge = f' <span style="color:{CLAUDE};font-size:10px">(proposé par Claude)</span>' if claude else ""   # Marque explicite si proposé par Claude.
	return (                                                                 # Encadré lisible posé sur un repère précis du village.
		f'<div style="position:absolute;left:{x}px;top:{y}px;max-width:255px;'
		f'padding:6px 10px;background:{FOND};border:1px solid {BORD_OR};border-radius:6px;'
		f'box-shadow:0 2px 8px rgba(0,0,0,0.65);line-height:1.3">'
		f'<div style="font-size:12px;font-weight:700;color:{couleur}">{titre}{badge}</div>'
		f'<div style="font-size:11px;color:{TEXTE};margin-top:2px">{detail}</div></div>'
	)


# Renvoie une pastille personnage ou boss avec son vrai sprite LPC et son rôle.
def _acteur(sprite: str, x: int, y: int, nom: str, role: str, couleur: str = OR) -> str:
	image_html = (                                                           # Sprite pixel art du personnage ou du boss.
		f'<img src="images/{DOSSIER}/{sprite}" alt="" '
		f'style="width:36px;height:36px;image-rendering:pixelated;flex:none">'
	)
	return (                                                                 # Pastille compacte posée sur le village.
		f'<div style="position:absolute;left:{x}px;top:{y}px;display:flex;align-items:center;gap:6px;'
		f'padding:4px 8px;background:{FOND};border:1px solid {BORD_OR};border-radius:6px">'
		f'{image_html}<div><div style="font-size:11px;font-weight:700;color:{couleur}">{nom}</div>'
		f'<div style="font-size:10px;color:{TEXTE_PALE}">{role}</div></div></div>'
	)


# Renvoie la barre du bas résumant les repères de la bible et les règles d'Issouf.
def _barre_bas(elements: tuple) -> str:
	puces = "".join(                                                         # Construit une puce par repère clé en pied d'écran.
		f'<div style="flex:1;background:{CASE};border:1px solid {BORD};border-radius:5px;padding:5px 8px">'
		f'<div style="font-size:11px;font-weight:700;color:{couleur}">{nom}</div>'
		f'<div style="font-size:10px;color:{TEXTE_PALE}">{info}</div></div>'
		for nom, info, couleur in elements
	)
	return (                                                                 # Barre fixe en bas de l'écran 960 x 540.
		f'<div style="position:absolute;left:16px;right:16px;bottom:12px;'
		f'display:flex;gap:8px">{puces}</div>'
	)


# Assemble le plan de Valcreux 84 x 64 avec un ciel d'orage rouge sang et les éléments posés dessus.
def _scene_valcreux(fond_plan: str, ciel: str, contenu: str) -> str:
	plan_img = (                                                             # Vrai plan 84 x 64 de Valcreux étiré sur l'écran 960 x 540.
		f'<img src="images/{DOSSIER}/{fond_plan}" alt="" '
		f'style="position:absolute;inset:0;width:960px;height:540px;object-fit:cover;image-rendering:pixelated">'
	)
	return f.ecran(plan_img + ciel + contenu, NOIR, voile=False)             # Renvoie l'écran complet sans voile parasite.


# Dessine la proposition A : Valcreux 84 x 64 attaqué d'un seul tenant sous un ciel rouge fendu.
def _maquette_a() -> str:
	ciel_rouge = (                                                           # Tourbillon rouge sang au sommet, éclairs et braises volantes.
		'<div style="position:absolute;inset:0;'
		'background:radial-gradient(circle at 52% 14%, rgba(220,38,38,0.52) 0%, rgba(120,18,28,0.34) 42%, rgba(14,10,18,0.48) 85%)"></div>'
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<ellipse cx="500" cy="78" rx="185" ry="44" fill="none" stroke="#ff5c5c" stroke-width="3" stroke-dasharray="10 6"/>'
		'<polyline points="235,0 210,72 238,82 195,168" fill="none" stroke="#ffd8d8" stroke-width="2.5"/>'
		'<polyline points="742,0 715,64 745,74 704,155" fill="none" stroke="#ffd8d8" stroke-width="2.5"/>'
		'<circle cx="160" cy="140" r="3" fill="#ff944d"/><circle cx="340" cy="195" r="2.5" fill="#ff5c5c"/>'
		'<circle cx="625" cy="175" r="3" fill="#ff944d"/><circle cx="810" cy="230" r="2.5" fill="#ff5c5c"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Titre et rappel du plan 84 x 64 et des rues larges.
		"A · Assaut complet sur le plan 84 × 64 (nuit d'orage & ciel rouge)",
		"Rues larges · Plantes & débris partout (jamais vide)",
	)
	decors = (                                                               # Flammes, cristaux rouges, plantes et Épée Scellée posés sur le plan.
		_img("feu.png", 265, 190, 42, 42) + _img("feu.png", 560, 215, 42, 42) + _img("feu.png", 715, 310, 42, 42)
		+ _img("cristal_rouge.png", 475, 115, 40, 40) + _img("cristal_rouge.png", 615, 295, 36, 36)
		+ _img("plante_1.png", 58, 175, 32, 32) + _img("plante_2.png", 860, 185, 32, 32)
		+ _img("plante_1.png", 145, 385, 32, 32) + _img("plante_2.png", 815, 390, 32, 32)
		+ _img("epee_scellee.png", 215, 290, 36, 36)
	)
	acteurs = (                                                              # Boss, horde et personnages clés placés sur le village attaqué.
		_acteur("vaelor.png", 435, 175, "Vaelor le Brisé", "Boss · Général Brèche Rouge", ROUGE)
		+ _acteur("corrompu.png", 650, 225, "Hordes corrompues", "Envahissent les ruelles", ROUGE)
		+ _acteur("aldren.png", 110, 250, "Maître Aldren", "Adieux & Épée Scellée", OR)
		+ _acteur("heros.png", 275, 295, "Héros", "Toit brisé sous la pluie", VERT)
	)
	etiquettes = (                                                           # Légendes de l'attaque et mention « proposé par Claude ».
		_etiquette(32, 68, "Maison d'Aldren (toit brisé)", "Derniers instants d'Aldren, Épée Scellée sous la pluie battante.", OR)
		+ _etiquette(670, 68, "Ciel fendu & Orage (Acte IV)", "Tourbillon rouge sang, éclairs, braises et rues larges bien lisibles.", ROUGE)
		+ _etiquette(665, 355, "Sons : orage, feu, violon", "Orage grondant, flammes, puis violon seul aux adieux d'Aldren.", CLAUDE, claude=True)
	)
	barre = _barre_bas((                                                     # Synthèse des points clés de A.
		("Plan 84 × 64 abîmé", "Mêmes repères que Valcreux jour", OR),
		("Rues larges", "Combat fluide contre les hordes", VERT),
		("Choix Poursuivre", "Débloque la Relique Légendaire", ROUGE),
		("Musique / sons", "Proposé par Claude (violon seul)", CLAUDE),
	))
	return _scene_valcreux("valcreux_orage.png", ciel_rouge, decors + acteurs + etiquettes + barre + bandeau)


# Dessine la proposition B : découpage en 2 cartes (quartiers Ouest et Est) selon la règle des grandes villes.
def _maquette_b() -> str:
	separation = (                                                           # Voile rouge d'orage + ligne de coupe claire entre 2 quartiers.
		'<div style="position:absolute;inset:0;'
		'background:linear-gradient(180deg, rgba(165,24,32,0.44) 0%, rgba(16,12,22,0.52) 100%)"></div>'
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<line x1="480" y1="62" x2="480" y2="465" stroke="#f2cc73" stroke-width="3" stroke-dasharray="10 6"/>'
		'<rect x="24" y="66" width="440" height="390" rx="8" fill="none" stroke="#dab867" stroke-width="2"/>'
		'<rect x="496" y="66" width="440" height="390" rx="8" fill="none" stroke="#ff5c5c" stroke-width="2"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Rappel de la règle des grandes zones en 2 ou 3 cartes.
		"B · Attaque en 2 cartes (quartiers Ouest & Est) · Choix Sauver / Poursuivre",
		"Règle d'Issouf : grande zone en 2 quartiers · Plantes & rues larges",
	)
	decors = (                                                               # Flammes, cristaux, plantes et Épée Scellée répartis dans les 2 quartiers.
		_img("feu.png", 185, 215, 40, 40) + _img("feu.png", 760, 195, 40, 40)
		+ _img("cristal_rouge.png", 705, 130, 38, 38) + _img("cristal_rouge.png", 865, 285, 34, 34)
		+ _img("plante_1.png", 44, 390, 32, 32) + _img("plante_2.png", 410, 395, 32, 32)
		+ _img("plante_1.png", 520, 395, 32, 32) + _img("plante_2.png", 880, 390, 32, 32)
		+ _img("epee_scellee.png", 260, 330, 36, 36)
	)
	acteurs = (                                                              # Personnages à sauver à l'Ouest, Vaelor et combats à l'Est.
		_acteur("aldren.png", 45, 240, "Maître Aldren", "Adieux & Épée Scellée", OR)
		+ _acteur("ysolde.png", 265, 240, "Mère Ysolde", "Voisins à sauver", VERT)
		+ _acteur("vaelor.png", 515, 200, "Vaelor le Brisé", "Boss · Quartier Est", ROUGE)
		+ _acteur("corrompu.png", 730, 270, "Hordes corrompues", "Barrage sur la place", ROUGE)
	)
	etiquettes = (                                                           # Légendes de chaque quartier et du choix narratif.
		_etiquette(38, 78, "Carte 1 · Quartier Ouest (Sauver)", "Maison d'Aldren au toit brisé, Épée Scellée, voisins et Mère Ysolde.", OR)
		+ _etiquette(510, 78, "Carte 2 · Place & Forge (Poursuivre)", "Vaelor le Brisé, hordes et Relique Légendaire scellée si poursuite.", ROUGE)
		+ _etiquette(510, 348, "Bandeau sonore de l'assaut", "Orage, flammes, violon seul aux adieux d'Aldren.", CLAUDE, claude=True)
	)
	barre = _barre_bas((                                                     # Synthèse des avantages du découpage en 2 cartes.
		("2 cartes liées", "Ouest = sauvetage · Est = boss", OR),
		("Rues larges", "Moins chargé à l'écran", VERT),
		("Plantes partout", "Aucun recoin vide ni nu", VERT),
		("Proposé par Claude", "Orage + flammes + violon seul", CLAUDE),
	))
	return _scene_valcreux("valcreux_orage.png", separation, decors + acteurs + etiquettes + barre + bandeau)


# Dessine la proposition C : l'après-Acte IV sur le plan 84 x 64 (ciel gris, cicatrice de la Brèche, quêtes).
def _maquette_c() -> str:
	ciel_gris = (                                                            # Ciel gris d'après-orage et cicatrice rouge éteinte au centre.
		'<div style="position:absolute;inset:0;'
		'background:linear-gradient(180deg, rgba(110,118,132,0.42) 0%, rgba(28,24,34,0.30) 100%)"></div>'
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<path d="M 380 185 Q 485 240 595 215" fill="none" stroke="#b84a4a" stroke-width="5" stroke-dasharray="8 5"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Titre de l'état après victoire sur le même plan 84 x 64.
		"C · Après l'Acte IV : la « cicatrice de la Brèche » (jour gris)",
		"Plan 84 × 64 conservé · Plantes qui repoussent · Rues larges",
	)
	decors = (                                                               # Cristaux rouges éteints, plantes nombreuses et vignette de référence jour.
		_img("cristal_rouge.png", 390, 170, 36, 36) + _img("cristal_rouge.png", 470, 205, 40, 40)
		+ _img("cristal_rouge.png", 550, 185, 36, 36)
		+ _img("plante_1.png", 56, 170, 34, 34) + _img("plante_2.png", 105, 385, 34, 34)
		+ _img("plante_1.png", 440, 385, 34, 34) + _img("plante_2.png", 865, 220, 34, 34)
		+ _img("ref_valcreux.png", 698, 72, 236, 132)
	)
	acteurs = (                                                              # Les trois PNJ clés d'après l'Acte IV : Sana, Mère Ysolde et Brunn.
		_acteur("sana.png", 60, 240, "Sana (changée)", "Marquée par la Brèche", ROUGE)
		+ _acteur("ysolde.png", 295, 290, "Mère Ysolde", "Quête des disparus", OR)
		+ _acteur("brunn.png", 560, 285, "Brunn", "Reconstruction de la forge", VERT)
	)
	etiquettes = (                                                           # Légendes de la cicatrice, de la référence réelle et du son.
		_etiquette(320, 74, "Cicatrice de la Brèche", "Cristaux rouges éteints sur la place, au milieu des herbes et fleurs.", ROUGE)
		+ _etiquette(698, 210, "Référence : Valcreux actuel", "Même densité de plantes et rues larges que la capture du jeu.", VERT)
		+ _etiquette(36, 355, "Ambiance sonore (après l'orage)", "Fin du grondement, retour lent du jour sur un ciel gris.", CLAUDE, claude=True)
	)
	barre = _barre_bas((                                                     # Synthèse de l'après-Acte IV.
		("Cicatrice rouge", "Cristaux éteints au centre", ROUGE),
		("Sana & Ysolde", "Sana changée · Quête disparus", OR),
		("Forge de Brunn", "Reconstruction du village", VERT),
		("Proposé par Claude", "Orage -> violon -> calme gris", CLAUDE),
	))
	return _scene_valcreux("valcreux_plan.png", ciel_gris, decors + acteurs + etiquettes + barre + bandeau)


# Enveloppe une scène 960 x 540 dans le cadre responsive du site des choix.
def _cadre(ecran: str) -> str:
	return f'<div class="cadre"><div class="echelle">{ecran}</div></div>'   # Réduit l'écran 960 x 540 à la largeur du site.


# Renvoie la page « Valcreux sous la Brèche Rouge » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C mélangeables.
		"id": "breche_rouge",                                                # Identifiant demandé pour la page.
		"nom": "Valcreux sous la Brèche Rouge",                              # Nom court dans le menu du site.
		"titre": "Valcreux sous la Brèche Rouge",                            # Grand titre affiché en haut de la page.
		"intro": (                                                           # Résumé fidèle à bible/ch1_lieux.md §14 et aux règles d'Issouf.
			"Lieu 14 de bible/ch1_lieux.md (Acte IV) sur le plan actuel 84 × 64 de Valcreux : "
			"ciel fendu par un tourbillon rouge sang, nuit d'orage, braises, Vaelor le Brisé et hordes corrompues, "
			"adieux de Maître Aldren (Épée Scellée sur le toit brisé) et Relique Légendaire si choix « Poursuivre ». "
			"Règles d'Issouf : cartes jamais vides (plantes et décor partout), rues larges, grandes zones en 2 ou 3 cartes. "
			"Tu peux mélanger A, B et C (par exemple A ou B pour l'attaque + C pour l'après-Acte IV). "
			"Les sons (orage, flammes, violon seul aux adieux d'Aldren) sont marqués « proposé par Claude »."
		),
		"choisir": [                                                         # Les trois propositions A, B, C mélangeables.
			p(
				"A",
				"Assaut complet sur le plan 84 × 64 (nuit d'orage & ciel rouge)",
				"Ce qui est bien : on reconnaît tout de suite chaque rue familière de Valcreux sous la pluie rouge et les braises. "
				"Ce qui est moins bien : tout l'assaut tient sur une seule grande carte très animée.",
				_cadre(_maquette_a()),
			),
			p(
				"B",
				"Attaque en 2 cartes (quartiers Ouest & Est) avec choix Sauver / Poursuivre",
				"Ce qui est bien : suit la règle des grandes zones en 2 quartiers, garde des rues larges et sépare bien "
				"les adieux d'Aldren (Ouest) du duel contre Vaelor (Est). "
				"Ce qui est moins bien : ajoute un passage d'un quartier à l'autre pendant l'assaut.",
				_cadre(_maquette_b()),
			),
			p(
				"C",
				"Après l'Acte IV : la « cicatrice de la Brèche » et la reconstruction",
				"Ce qui est bien : montre comment le même plan 84 × 64 reste marqué après la bataille (cristaux rouges éteints, "
				"Sana changée, quête des disparus de Mère Ysolde et forge de Brunn). "
				"Ce qui est moins bien : nécessite une deuxième variante du village après l'Acte IV.",
				_cadre(_maquette_c()),
			),
		],
	}]
