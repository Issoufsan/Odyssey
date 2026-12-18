# choix_scene_dilemme_vaelor_1812.py : maquettes du 18/12 pour « Scène manga : Le Dilemme Critique et Vaelor le Brisé ».

import fabriquer_choix as f                                                  # Couleurs, sprites et gabarits communs du site des choix.
from PIL import Image, ImageEnhance                                          # Prépare les vraies images LPC, captures et teintes d'orage rouge.

NOIR = "#120f1a"                                                             # Fond opaque des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 12, 22, 0.92)"                                              # Fond sombre semi-transparent pour lire les légendes sur le plan.
BORD_OR = "#dab867"                                                          # Bord doré des encadrés principaux.
OR = "#f2cc73"                                                               # Or vif des titres, choix et reliques.
CASE = "#1c1726"                                                             # Fond d'une pastille ou d'une fiche.
BORD = "#3d3350"                                                             # Bord discret d'une pastille.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
ROUGE = "#ff5c5c"                                                            # Rouge sang pour Vaelor le Brisé, la Brèche Rouge et les choix critiques.
POURPRE = "#c77dff"                                                          # Pourpre de l'élément Feu pourpre de Vaelor.
VERT = "#9ee88c"                                                             # Vert des plantes et des rues larges (règles d'Issouf).
CLAUDE = "#f0a8d0"                                                           # Rose doux pour signaler chaque élément « proposé par Claude ».
DOSSIER = "scene_dilemme_vaelor"                                             # Sous-dossier des images dans outils/choix_site/images/.


# Prépare les vraies images du jeu (plan 84x64, sprites LPC, puits, feu, plantes, relique) dans scene_dilemme_vaelor/.
def images() -> None:
	sortie = f.IMAGES / DOSSIER                                              # Dossier cible dans outils/choix_site/images/scene_dilemme_vaelor/.
	sortie.mkdir(parents=True, exist_ok=True)                                # Crée le dossier s'il n'existe pas encore.
	pnj = f.LPC / "personnages" / "pnj"                                      # Dossier des vrais personnages LPC du projet.
	f.sprite_dossier(pnj / "jin" / "standard" / "walk", sortie / "heros.png", rangee=2, taille=128)         # Sprite du héros de face.
	f.sprite_dossier(pnj / "ysolde" / "standard" / "walk", sortie / "mere_odile.png", rangee=2, taille=128) # Sprite pour Mère Odile près du puits.
	f.sprite_dossier(pnj / "lena" / "standard" / "walk", sortie / "enfant.png", rangee=2, taille=128)       # Sprite pour les petits derrière Odile.
	f.sprite_dossier(pnj / "aldric" / "standard" / "walk", sortie / "aldren.png", rangee=2, taille=128)     # Sprite de Maître Aldren (maison au loin).
	vaelor = Image.open(f.LPC / "monstres" / "minotaure" / "PNG" / "48x64" / "minotaur-red-NESW.png").convert("RGBA")   # Planche de Vaelor le Brisé.
	vaelor.crop((0, 128, 48, 192)).resize((84, 112), Image.NEAREST).save(sortie / "vaelor.png")             # Découpe Vaelor en armure fendue de face.
	puits = Image.open(f.LPC / "ville" / "puits" / "lpc-well.png").convert("RGBA")                          # Planche du puits LPC (256x256).
	puits.crop((0, 0, 96, 96)).resize((72, 72), Image.NEAREST).save(sortie / "puits.png")                   # Découpe le puits du village.
	feu = Image.open(f.LPC / "nature" / "feu_de_camp" / "CampFireFinished.png").convert("RGBA")             # Planche de feu LPC.
	cote_feu = min(64, feu.width, feu.height)                                                               # Taille sûre d'une case de feu.
	feu.crop((0, 0, cote_feu, cote_feu)).resize((48, 48), Image.NEAREST).save(sortie / "feu.png")           # Flammes de Valcreux en feu.
	cristal = Image.open(f.LPC / "donjons" / "cristal_tournant" / "crystal-qubodup-ccby3-32-orange.png").convert("RGBA") # Éclat de Brèche Rouge.
	cristal.crop((0, 0, 32, 32)).resize((40, 40), Image.NEAREST).save(sortie / "cristal_rouge.png")         # Éclat rouge de la Brèche.
	plantes = Image.open(f.LPC / "nature" / "fleurs_plantes_champignons" / "plants.png").convert("RGBA")    # Planche de plantes LPC (512x1024).
	plantes.crop((0, 0, 32, 32)).resize((36, 36), Image.NEAREST).save(sortie / "plante_1.png")              # Touffe d'herbe (carte jamais vide).
	plantes.crop((32, 0, 64, 32)).resize((36, 36), Image.NEAREST).save(sortie / "plante_2.png")             # Buisson pour garnir les ruelles.
	epee = Image.open(f.IMAGES / "nouveau" / "W_Sword001.png").convert("RGBA")                              # Icône de l'épée lourde de Vaelor.
	epee.resize((36, 36), Image.NEAREST).save(sortie / "epee_vaelor.png")                                   # Enregistre l'icône de l'épée.
	relique = Image.open(f.IMAGES / "nouveau" / "I_Crystal01.png").convert("RGBA")                          # Icône de la Relique Légendaire scellée.
	relique.resize((40, 40), Image.NEAREST).save(sortie / "relique_legendaire.png")                         # Enregistre la Relique Légendaire scellée.
	plan = Image.open(f.IMAGES / "nouveau" / "village_A.webp").convert("RGB")                               # Plan actuel 84 x 64 de Valcreux.
	plan_nuit = ImageEnhance.Brightness(plan.resize((960, 540), Image.NEAREST)).enhance(0.50)               # Assombrit le plan pour la nuit en flammes.
	plan_nuit.save(sortie / "valcreux_flammes.png")                                                         # Fond sombre de Valcreux sous la Brèche Rouge.
	capture = Image.open(f.RACINE / "captures" / "plan_jour_valcreux.png").convert("RGB")                   # Capture réelle du village dans le moteur.
	capture.crop((0, 0, 640, 360)).resize((220, 124), Image.NEAREST).save(sortie / "ref_valcreux.png")      # Vignette de référence du village réel.


# Renvoie une balise <img> pointant vers une image préparée dans scene_dilemme_vaelor/.
def _img(nom: str, x: int, y: int, w: int, h: int) -> str:
	return (                                                                 # Place un vrai sprite pixel art aux coordonnées exactes.
		f'<img src="images/{DOSSIER}/{nom}" alt="" '
		f'style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:{h}px;'
		f'image-rendering:pixelated;pointer-events:none">'
	)


# Renvoie le bandeau supérieur avec le titre, le lieu Scène 14 et la règle d'Issouf.
def _bandeau(titre: str, sous_titre: str) -> str:
	return (                                                                 # Bandeau fixe en haut de la scène 960 x 540.
		f'<div style="position:absolute;left:16px;right:16px;top:12px;'
		f'padding:7px 14px;background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;gap:12px">'
		f'<b style="font-size:15px;color:{OR}">{titre}</b>'
		f'<span style="font-size:12px;color:{TEXTE_PALE}">{sous_titre}</span></div>'
	)


# Renvoie une pastille de légende posée sur la maquette, avec badge « proposé par Claude » si demandé.
def _etiquette(x: int, y: int, titre: str, detail: str, couleur: str = OR, claude: bool = False, largeur: int = 250) -> str:
	badge = f' <span style="color:{CLAUDE};font-size:10px">(proposé par Claude)</span>' if claude else ""   # Marque explicite si proposé par Claude.
	return (                                                                 # Encadré lisible posé sur un repère précis de la scène.
		f'<div style="position:absolute;left:{x}px;top:{y}px;max-width:{largeur}px;'
		f'padding:6px 10px;background:{FOND};border:1px solid {BORD_OR};border-radius:6px;'
		f'box-shadow:0 2px 8px rgba(0,0,0,0.65);line-height:1.3">'
		f'<div style="font-size:12px;font-weight:700;color:{couleur}">{titre}{badge}</div>'
		f'<div style="font-size:11px;color:{TEXTE};margin-top:2px">{detail}</div></div>'
	)


# Renvoie une pastille personnage ou boss avec son vrai sprite LPC, son émote et son rôle.
def _acteur(sprite: str, x: int, y: int, nom: str, role: str, couleur: str = OR, emote: str = "") -> str:
	image_html = (                                                           # Sprite pixel art du personnage ou du boss.
		f'<img src="images/{DOSSIER}/{sprite}" alt="" '
		f'style="width:38px;height:38px;image-rendering:pixelated;flex:none">'
	)
	bulle = (                                                                # Bulle d'émote [!] ou [...] au-dessus du personnage si fournie.
		f'<span style="margin-left:4px;padding:1px 5px;background:{CASE};border:1px solid {BORD_OR};'
		f'border-radius:4px;font-size:10px;color:{OR}">{emote}</span>'
		if emote else ""
	)
	return (                                                                 # Pastille compacte posée sur la scène.
		f'<div style="position:absolute;left:{x}px;top:{y}px;display:flex;align-items:center;gap:6px;'
		f'padding:4px 8px;background:{FOND};border:1px solid {BORD_OR};border-radius:6px">'
		f'{image_html}<div><div style="font-size:11px;font-weight:700;color:{couleur}">{nom}{bulle}</div>'
		f'<div style="font-size:10px;color:{TEXTE_PALE}">{role}</div></div></div>'
	)


# Renvoie la barre du bas résumant les repères de la Scène 14 et les règles d'Issouf.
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


# Assemble le plan de Valcreux en flammes avec le voile d'orage rouge et les éléments de la scène.
def _scene_valcreux(ciel: str, contenu: str) -> str:
	plan_img = (                                                             # Vrai plan 84 x 64 de Valcreux en flammes étiré sur 960 x 540.
		f'<img src="images/{DOSSIER}/valcreux_flammes.png" alt="" '
		f'style="position:absolute;inset:0;width:960px;height:540px;object-fit:cover;image-rendering:pixelated">'
	)
	return f.ecran(plan_img + ciel + contenu, NOIR, voile=False)             # Renvoie l'écran complet sans voile parasite.


# Dessine la proposition A : dilemme figé sur la place du puits (plan complet 84x64 + minuterie).
def _maquette_a() -> str:
	ciel = (                                                                 # Tourbillon rouge sang de la Brèche Rouge et halos d'incendie.
		'<div style="position:absolute;inset:0;'
		'background:radial-gradient(circle at 52% 14%, rgba(220,38,38,0.48) 0%, rgba(110,20,45,0.34) 46%, rgba(14,10,18,0.52) 86%)"></div>'
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<ellipse cx="500" cy="76" rx="190" ry="42" fill="none" stroke="#ff5c5c" stroke-width="3" stroke-dasharray="10 6"/>'
		'<line x1="360" y1="290" x2="590" y2="275" stroke="#c77dff" stroke-width="2.5" stroke-dasharray="6 4"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Titre et rappel des règles d'Issouf sur le plan 84 x 64.
		"A · Dilemme figé sur la place du puits (plan 84 × 64 + minuterie)",
		"Rues larges · Plantes & débris partout (jamais vide)",
	)
	decors = (                                                               # Puits, flammes, cristaux rouges, plantes et relique posés sur le plan.
		_img("puits.png", 175, 225, 56, 56)
		+ _img("feu.png", 295, 195, 42, 42) + _img("feu.png", 585, 205, 42, 42) + _img("feu.png", 745, 300, 42, 42)
		+ _img("cristal_rouge.png", 495, 110, 38, 38) + _img("epee_vaelor.png", 660, 215, 34, 34)
		+ _img("plante_1.png", 48, 175, 32, 32) + _img("plante_2.png", 865, 175, 32, 32)
		+ _img("plante_1.png", 130, 390, 32, 32) + _img("plante_2.png", 825, 395, 32, 32)
	)
	acteurs = (                                                              # Villageois au puits à gauche, héros au centre, Vaelor à droite.
		_acteur("mere_odile.png", 34, 232, "Mère Odile", "Acculée près du puits", OR, "[!]")
		+ _acteur("enfant.png", 34, 292, "Les petits", "Derrière Mère Odile", TEXTE)
		+ _acteur("heros.png", 365, 265, "Héros", "Écran figé : choix critique", VERT, "[!]")
		+ _acteur("vaelor.png", 620, 235, "Vaelor le Brisé", "Feu pourpre · Armure fendue", POURPRE, "[...]")
		+ _acteur("aldren.png", 52, 110, "Maison d'Aldren", "Frappée si choix Sauver", OR)
	)
	etiquettes = (                                                           # Plan, dialogues et choix marqués « proposé par Claude ».
		_etiquette(300, 70, "Plan figé + minuterie", "D'un côté le puits, de l'autre Vaelor dans la fumée.", CLAUDE, claude=True, largeur=265)
		+ _etiquette(22, 355, "Mère Odile & Choix 1 (Sauver)", "« À l'aide ! Les petits sont derrière nous ! » → Affinité +3.", CLAUDE, claude=True, largeur=285)
		+ _etiquette(620, 330, "Vaelor & Choix 2 (Poursuivre)", "« La flamme réclame la vieille épée... » → Duel & Relique.", CLAUDE, claude=True, largeur=300)
	)
	barre = _barre_bas((                                                     # Synthèse des éléments de Scène 14 dans la proposition A.
		("Émotes Scène 14", "[!] dilemme → [...] tristesse", OR),
		("Choix 1 · Sauver", "choix_sauver_valcreux (+3)", VERT),
		("Choix 2 · Poursuivre", "choix_poursuivre_vaelor (-2)", ROUGE),
		("Musique", "Chœur tragique & violoncelle", POURPRE),
	))
	return _scene_valcreux(ciel, decors + acteurs + etiquettes + barre + bandeau)


# Dessine la proposition B : découpage en 2 cartes / quartiers (Puits à l'Ouest vs Duel à l'Est).
def _maquette_b() -> str:
	separation = (                                                           # Voile d'orage rouge + séparation nette en 2 quartiers jouables.
		'<div style="position:absolute;inset:0;'
		'background:linear-gradient(180deg, rgba(165,24,38,0.44) 0%, rgba(16,12,22,0.54) 100%)"></div>'
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<line x1="480" y1="62" x2="480" y2="462" stroke="#f2cc73" stroke-width="3" stroke-dasharray="10 6"/>'
		'<rect x="24" y="66" width="440" height="390" rx="8" fill="none" stroke="#dab867" stroke-width="2"/>'
		'<rect x="496" y="66" width="440" height="390" rx="8" fill="none" stroke="#ff5c5c" stroke-width="2"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Rappel de la règle d'Issouf : grande zone en 2 ou 3 cartes.
		"B · Scène en 2 cartes / quartiers (Puits Ouest vs Duel Est)",
		"Règle d'Issouf : 2 quartiers · Rues larges · Plantes partout",
	)
	decors = (                                                               # Puits, flammes, plantes, épée et Relique Légendaire scellée répartis.
		_img("puits.png", 205, 215, 58, 58)
		+ _img("feu.png", 125, 195, 38, 38) + _img("feu.png", 785, 195, 40, 40)
		+ _img("cristal_rouge.png", 715, 145, 36, 36) + _img("relique_legendaire.png", 795, 285, 38, 38)
		+ _img("plante_1.png", 40, 392, 32, 32) + _img("plante_2.png", 412, 392, 32, 32)
		+ _img("plante_1.png", 516, 392, 32, 32) + _img("plante_2.png", 884, 392, 32, 32)
	)
	acteurs = (                                                              # Sauvetage près du puits à gauche, duel contre Vaelor à droite.
		_acteur("mere_odile.png", 40, 232, "Mère Odile", "Près du puits + petits", OR, "[!]")
		+ _acteur("enfant.png", 40, 290, "Enfants", "À protéger d'abord", TEXTE)
		+ _acteur("aldren.png", 285, 232, "Maison d'Aldren", "Touchée si Sauver", OR)
		+ _acteur("heros.png", 515, 232, "Héros", "Face-à-face dans la fumée", VERT, "[!]")
		+ _acteur("vaelor.png", 705, 215, "Vaelor le Brisé", "Feu pourpre · Silence (...)", POURPRE, "[...]")
	)
	etiquettes = (                                                           # Légendes des 2 quartiers et gestes marqués « proposé par Claude ».
		_etiquette(38, 76, "Carte 1 · Quartier du Puits (Sauver)", "Choix 1 : sauve Odile et les petits ; le cataclysme frappe chez Aldren.", CLAUDE, claude=True, largeur=410)
		+ _etiquette(510, 76, "Carte 2 · Place en flammes (Poursuivre)", "Choix 2 : Vaelor lève son épée sans haine ; victoire = Relique Légendaire.", CLAUDE, claude=True, largeur=410)
		+ _etiquette(510, 342, "Silences & Gestes en duel", "Entre deux coups, Vaelor baisse la tête (...) comme s'il écoutait le vent.", CLAUDE, claude=True, largeur=410)
	)
	barre = _barre_bas((                                                     # Synthèse du découpage en 2 quartiers.
		("2 cartes liées", "Puits (Ouest) · Duel (Est)", OR),
		("Rues larges", "Espace clair pour esquiver", VERT),
		("Plantes partout", "Aucun recoin vide ni nu", VERT),
		("Relique scellée", "Si Choix 2 (Poursuivre)", ROUGE),
	))
	return _scene_valcreux(separation, decors + acteurs + etiquettes + barre + bandeau)


# Dessine la proposition C : gros plan manga cinématique sur le duel, les silences et les dialogues.
def _maquette_c() -> str:
	ambiance = (                                                             # Halo pourpre autour de Vaelor + vignette réelle de Valcreux en repère.
		'<div style="position:absolute;inset:0;'
		'background:radial-gradient(circle at 68% 45%, rgba(199,125,255,0.28) 0%, rgba(18,12,24,0.68) 76%)"></div>'
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<rect x="28" y="295" width="904" height="160" rx="10" fill="rgba(18,12,22,0.90)" stroke="#dab867" stroke-width="2"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Titre du gros plan manga et musique tragique.
		"C · Gros plan manga : silences, dialogues & issue du duel",
		"Chœur tragique & violoncelle · Combinaison libre avec A ou B",
	)
	decors = (                                                               # Référence réelle de Valcreux, épée lourde, relique et plantes en bordure.
		_img("ref_valcreux.png", 34, 70, 210, 118)
		+ _img("epee_vaelor.png", 580, 175, 42, 42) + _img("relique_legendaire.png", 785, 195, 44, 44)
		+ _img("cristal_rouge.png", 865, 130, 36, 36) + _img("feu.png", 445, 210, 42, 42)
		+ _img("plante_1.png", 34, 245, 32, 32) + _img("plante_2.png", 890, 245, 32, 32)
	)
	acteurs = (                                                              # Face-à-face resserré entre le héros et Vaelor le Brisé.
		_acteur("heros.png", 275, 190, "Héros", "Face au dilemme", VERT, "[!]")
		+ _acteur("vaelor.png", 625, 145, "Vaelor le Brisé", "Baisse la tête (...)", POURPRE, "[...]")
	)
	etiquettes = (                                                           # Boîte de dialogue manga et deux répliques clés (proposé par Claude).
		_etiquette(265, 70, "Silence de Vaelor (dans le vent)", "Entre deux coups d'épée, Vaelor baisse la tête (...) sans un mot de haine.", OR, largeur=340)
		+ _etiquette(42, 308, "Dialogues clés de Vaelor & Odile", "Odile : « À l'aide ! » · Vaelor : « La flamme réclame la vieille épée... »", CLAUDE, claude=True, largeur=425)
		+ _etiquette(490, 308, "En duel & si vaincu", "« ... Tu te bats comme quelqu'un qui a encore quelque chose à perdre. » / « Finis-en. Le bruit s'arrêtera peut-être... »", CLAUDE, claude=True, largeur=425)
		+ _etiquette(42, 392, "Choix 1 🔴 Sauver le village", "« Je sauve les habitants d'abord ! » (Drapeau choix_sauver_valcreux, +3)", CLAUDE, claude=True, largeur=425)
		+ _etiquette(490, 392, "Choix 2 🔴 Poursuivre Vaelor", "« Je t'arrête ici, monstre ! » (Drapeau choix_poursuivre_vaelor, -2 → Relique)", CLAUDE, claude=True, largeur=425)
	)
	barre = _barre_bas((                                                     # Synthèse des points forts de C.
		("Ref. Valcreux", "Rues larges & plantes gardées", VERT),
		("Émotes & Silence", "[!] → [...] (voix dans le vent)", OR),
		("Relique Légendaire", "Lâchée si Vaelor vaincu", POURPRE),
		("Musique", "Chœur tragique & violoncelle", ROUGE),
	))
	return _scene_valcreux(ambiance, decors + acteurs + etiquettes + barre + bandeau)


# Enveloppe une scène 960 x 540 dans le cadre responsive du site des choix.
def _cadre(ecran: str) -> str:
	return f'<div class="cadre"><div class="echelle">{ecran}</div></div>'   # Réduit l'écran 960 x 540 à la largeur du site.


# Renvoie la page « Scène manga : Le Dilemme Critique et Vaelor le Brisé » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C mélangeables.
		"id": "scene_dilemme_vaelor",                                        # Clé unique demandée pour la page.
		"nom": "Scène manga : Le Dilemme Critique et Vaelor le Brisé",       # Nom court dans le menu du site.
		"titre": "Scène manga : Le Dilemme Critique et Vaelor le Brisé",     # Grand titre affiché en haut de la page.
		"intro": (                                                           # Résumé fidèle à bible/ch1_scenes_dialogues.md (Scène 14) et aux règles d'Issouf.
			"Scène 14 de bible/ch1_scenes_dialogues.md (Acte IV) : Valcreux sous la Brèche Rouge en flammes, "
			"face-à-face avec Vaelor le Brisé (Feu pourpre), Mère Odile et les petits acculés près du puits, "
			"choix critique Sauver / Poursuivre, silences (...) et Relique Légendaire scellée. "
			"Règles d'Issouf : cartes jamais vides (plantes et décor partout), rues larges, grandes zones en 2 ou 3 cartes. "
			"Tu peux mélanger A, B et C (par exemple A ou B pour la carte + C pour le gros plan des dialogues). "
			"Tout ce qui vient de Claude dans la bible (plan, gestes, dialogues) est marqué « proposé par Claude »."
		),
		"choisir": [                                                         # Les trois propositions A, B, C mélangeables.
			p(
				"A",
				"Dilemme figé sur la place du puits (plan 84 × 64 + minuterie)",
				"Ce qui est bien : montre d'un coup Valcreux en flammes, le puits avec Mère Odile à gauche et Vaelor dans la fumée à droite. "
				"Ce qui est moins bien : tout le face-à-face tient sur une seule vue d'ensemble.",
				_cadre(_maquette_a()),
			),
			p(
				"B",
				"Scène en 2 cartes / quartiers (Puits Ouest vs Duel Est)",
				"Ce qui est bien : applique la règle des grandes zones en 2 quartiers, garde des rues larges et sépare bien le sauvetage du duel. "
				"Ce qui est moins bien : demande un changement de carte si on poursuit Vaelor.",
				_cadre(_maquette_b()),
			),
			p(
				"C",
				"Gros plan manga : silences, dialogues & issue du duel",
				"Ce qui est bien : met en valeur les regards, le silence (...) de Vaelor dans le vent, les 2 choix moraux et la Relique Légendaire. "
				"Ce qui est moins bien : ne montre pas toute la géographie du village (à combiner avec A ou B).",
				_cadre(_maquette_c()),
			),
		],
	}]
