# choix_minijeu_pousser_1712.py : maquettes du 17/12 pour « Mini-jeu avec pousser » (propositions A, B, C).

import fabriquer_choix as f                                                  # Couleurs et gabarits communs du site des choix.

NOIR = "#120f1a"                                                             # Fond opaque des fenêtres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.96)"                                              # Fond légèrement transparent (StyleMenu.FOND).
BORD_OR = "#dab867"                                                          # Bord doré d'une fenêtre (StyleMenu.BORD_OR).
OR = "#f2cc73"                                                               # Or vif des titres et des éléments actifs (StyleMenu.OR_VIF).
CASE = "#1c1726"                                                             # Fond d'une case d'interface (StyleMenu.CASE).
CASE_VIVE = "#251d33"                                                        # Fond d'une case mise en avant (StyleMenu.CASE_VIVE).
BORD = "#3d3350"                                                             # Bord discret d'un encadré (StyleMenu.BORD).
TEXTE = "#ebe6d9"                                                            # Texte principal (StyleMenu.TEXTE).
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire (StyleMenu.TEXTE_PALE).
VERT = "#9ee88c"                                                             # Vert des repères positifs (StyleMenu.VERT).
BLEU = "#6ec8f5"                                                             # Bleu des runes lumineuses et de l'eau.


# Aucun fichier à copier : la maquette utilise images/heros.png déjà fabriqué et du HTML/SVG.
def images() -> None:
	pass                                                                     # Garde la fonction attendue par fabriquer_choix.py sans rien copier.


# Renvoie une petite icône SVG centrée dans une case de la grille.
def _svg_icone(code: str, taille: int) -> str:
	t = taille                                                               # Taille carrée de l'icône en pixels.
	if code == "H":                                                          # Héros : vrai sprite du jeu sur la grande grille, point vert sur la mini.
		if t >= 30:                                                          # Grande grille : affiche le vrai sprite du héros.
			return f'<img src="images/heros.png" alt="Héros" style="width:{t}px;height:{t}px;image-rendering:pixelated">'
		return f'<div style="width:{t - 6}px;height:{t - 6}px;border-radius:50%;background:{VERT};border:1px solid #1a3d14"></div>'
	if code == "B":                                                          # Gros bloc de pierre lourd à pousser.
		return (                                                             # Carré gris sculpté avec biseau.
			f'<svg viewBox="0 0 24 24" width="{t}" height="{t}">'
			'<rect x="2" y="2" width="20" height="20" rx="3" fill="#7a7d8a" stroke="#363842" stroke-width="2"/>'
			'<rect x="5" y="5" width="14" height="14" rx="1" fill="#9498a6" stroke="#5b5e6b" stroke-width="1"/>'
			'<line x1="6" y1="6" x2="18" y2="18" stroke="#686c7a" stroke-width="1.5"/>'
			'</svg>'
		)
	if code == "C":                                                          # Caisse en bois gravée d'une rune (pousser).
		return (                                                             # Caisse marron avec croix et point bleu.
			f'<svg viewBox="0 0 24 24" width="{t}" height="{t}">'
			'<rect x="2" y="2" width="20" height="20" rx="2" fill="#9c6b3b" stroke="#4a2e16" stroke-width="2"/>'
			'<rect x="5" y="5" width="14" height="14" fill="#b8844f" stroke="#6e4722" stroke-width="1"/>'
			'<circle cx="12" cy="12" r="3" fill="#6ec8f5"/>'
			'</svg>'
		)
	if code == "J":                                                          # Jarre en terre cuite légère à porter (touche E).
		return (                                                             # Amphore ronde ocre avec col.
			f'<svg viewBox="0 0 24 24" width="{t}" height="{t}">'
			'<rect x="8" y="3" width="8" height="3" rx="1" fill="#c97a4b" stroke="#592e18" stroke-width="1.5"/>'
			'<ellipse cx="12" cy="14" rx="7" ry="7" fill="#d98c5f" stroke="#592e18" stroke-width="1.8"/>'
			'<path d="M8 12 Q12 15 16 12" fill="none" stroke="#8c4c27" stroke-width="1.5"/>'
			'</svg>'
		)
	if code == "D":                                                          # Dalle lumineuse au sol (interrupteur).
		return (                                                             # Plaque bleue brillante encastrée dans le sol.
			f'<svg viewBox="0 0 24 24" width="{t}" height="{t}">'
			'<rect x="3" y="3" width="18" height="18" rx="3" fill="#213b52" stroke="#6ec8f5" stroke-width="2"/>'
			'<polygon points="12,6 18,12 12,18 6,12" fill="#6ec8f5" opacity="0.85"/>'
			'</svg>'
		)
	if code == "K":                                                          # Clé dorée à ramasser pour ouvrir la porte.
		return (                                                             # Clé en or avec anneau et dents.
			f'<svg viewBox="0 0 24 24" width="{t}" height="{t}">'
			'<circle cx="8" cy="12" r="4.5" fill="none" stroke="#f2cc73" stroke-width="2.5"/>'
			'<line x1="12" y1="12" x2="21" y2="12" stroke="#f2cc73" stroke-width="2.5"/>'
			'<line x1="17" y1="12" x2="17" y2="16" stroke="#f2cc73" stroke-width="2.5"/>'
			'<line x1="20" y1="12" x2="20" y2="16" stroke="#f2cc73" stroke-width="2.5"/>'
			'</svg>'
		)
	if code == "P":                                                          # Porte verrouillée à clé.
		return (                                                             # Porte en bois cerclée avec serrure dorée.
			f'<svg viewBox="0 0 24 24" width="{t}" height="{t}">'
			'<rect x="3" y="2" width="18" height="20" rx="2" fill="#6b4426" stroke="#dab867" stroke-width="2"/>'
			'<line x1="12" y1="2" x2="12" y2="22" stroke="#452a15" stroke-width="1.5"/>'
			'<circle cx="15" cy="12" r="2.2" fill="#f2cc73"/>'
			'</svg>'
		)
	if code == "G":                                                          # Grille métallique liée aux dalles lumineuses.
		return (                                                             # Barreaux de fer bleutés.
			f'<svg viewBox="0 0 24 24" width="{t}" height="{t}">'
			'<rect x="2" y="3" width="20" height="18" fill="#1e2430" stroke="#6ec8f5" stroke-width="1.5"/>'
			'<line x1="7" y1="3" x2="7" y2="21" stroke="#9aa8bd" stroke-width="2"/>'
			'<line x1="12" y1="3" x2="12" y2="21" stroke="#9aa8bd" stroke-width="2"/>'
			'<line x1="17" y1="3" x2="17" y2="21" stroke="#9aa8bd" stroke-width="2"/>'
			'</svg>'
		)
	if code == "T":                                                          # Coffre au trésor (récompense du mini-jeu).
		return (                                                             # Coffre en bois bordé d'or.
			f'<svg viewBox="0 0 24 24" width="{t}" height="{t}">'
			'<rect x="2" y="6" width="20" height="14" rx="2" fill="#8c5425" stroke="#f2cc73" stroke-width="2"/>'
			'<line x1="2" y1="12" x2="22" y2="12" stroke="#f2cc73" stroke-width="2"/>'
			'<rect x="10" y="10" width="4" height="5" rx="1" fill="#f2cc73"/>'
			'</svg>'
		)
	return ""                                                                # Case vide : aucune icône à tracer.


# Dessine une grille de cases 9 x 7 (grande pour jouer, ou petite pour montrer la solution).
def _grille(lignes: tuple, taille_case: int, sol_fond: str, mur_fond: str, marques: dict = None) -> str:
	marques = marques or {}                                                  # Dictionnaire optionnel {(x, y): "1→"} pour la solution.
	cases_html = []                                                          # Liste des balises HTML de chaque case.
	for y, ligne in enumerate(lignes):                                       # Parcourt les 7 rangées de la salle.
		for x, code in enumerate(ligne.split()):                             # Parcourt les 9 colonnes de chaque rangée.
			fond = sol_fond                                                  # Fond par défaut : sol de la salle.
			bord = "rgba(255,255,255,0.08)"                                  # Quadrillage discret pour bien voir les cases.
			if code == "#":                                                  # Mur infranchissable.
				fond = mur_fond                                              # Couleur de pierre du mur.
				bord = "rgba(0,0,0,0.35)"                                    # Bord sombre autour du bloc de mur.
			elif code == "~":                                                # Rigole d'eau qui bloque le passage au sol.
				fond = "#28587a"                                             # Bleu profond de l'eau souterraine.
				bord = "#4a8ab5"                                             # Reflet bleu clair au bord de l'eau.
			contenu = _svg_icone(code, taille_case - 8) if code not in (".", "#", "~") else ""   # Dessine l'objet sur la case.
			badge = ""                                                       # Pastille numérotée sur la mini-grille de solution.
			if (x, y) in marques:                                            # Si cette case porte une étape de la solution.
				badge = (                                                    # Pastille jaune lisible en haut à gauche de la case.
					f'<span style="position:absolute;inset:0;display:flex;align-items:center;justify-content:center;'
					f'background:rgba(18,15,26,0.72);color:{OR};font-size:10px;font-weight:700">{marques[(x, y)]}</span>'
				)
			cases_html.append(                                               # Ajoute la case carrée à la grille.
				f'<div style="position:relative;width:{taille_case}px;height:{taille_case}px;'
				f'background:{fond};border:1px solid {bord};box-sizing:border-box;'
				f'display:flex;align-items:center;justify-content:center">{contenu}{badge}</div>'
			)
	largeur = 9 * taille_case                                                # Largeur totale exacte de la grille 9 colonnes.
	return (                                                                 # Conteneur CSS grid de 9 colonnes.
		f'<div style="display:grid;grid-template-columns:repeat(9,{taille_case}px);'
		f'width:{largeur}px;border:2px solid {BORD_OR};border-radius:6px;overflow:hidden">'
		+ "".join(cases_html) + "</div>"
	)


# Dessine l'écran complet 960 x 540 d'une proposition (grille à gauche + fiche Chapitre 1 à droite).
def _ecran_minijeu(
	titre: str,
	regle: str,
	lieu_ch1: str,
	lignes: tuple,
	marques_sol: dict,
	etapes_sol: tuple,
	recompense: str,
	legende: tuple,
	sol_fond: str,
	mur_fond: str,
) -> str:
	grille_principale = _grille(lignes, 54, sol_fond, mur_fond)              # Grande grille 9 x 7 (486 x 378 px).
	grille_mini = _grille(lignes, 24, sol_fond, mur_fond, marques_sol)       # Petite grille solution 9 x 7 (216 x 168 px).
	puces_legende = "".join(                                                 # Ligne de légende sous la grande grille.
		f'<span style="display:inline-flex;align-items:center;gap:5px;font-size:12px;color:{TEXTE_PALE}">'
		f'{_svg_icone(code, 16)} {lib}</span>'
		for code, lib in legende
	)
	liste_etapes = "".join(                                                  # Étapes textuelles sous la mini-grille.
		f'<div style="font-size:12px;color:{TEXTE};line-height:1.35">{et}</div>'
		for et in etapes_sol
	)
	col_gauche = (                                                           # Colonne de gauche : titre, règle, grande grille et légende.
		f'<div style="display:flex;flex-direction:column;justify-content:space-between;gap:8px">'
		f'<div><b style="font-size:19px;color:{OR}">{titre}</b>'
		f'<div style="font-size:13px;color:{TEXTE_PALE};margin-top:2px">{regle}</div></div>'
		f'{grille_principale}'
		f'<div style="display:flex;flex-wrap:wrap;gap:12px;padding:6px 10px;'
		f'background:{CASE};border:1px solid {BORD};border-radius:6px">{puces_legende}</div>'
		f'</div>'
	)
	col_droite = (                                                           # Colonne de droite : lieu Ch.1, solution en petit et récompense.
		f'<div style="display:flex;flex-direction:column;gap:10px;justify-content:space-between">'
		f'<div style="background:{CASE};border:1px solid {BORD};border-radius:6px;padding:9px 11px">'
		f'<div style="font-size:11px;color:{OR};font-weight:700;text-transform:uppercase">Où au Chapitre 1</div>'
		f'<div style="font-size:13px;color:{TEXTE};margin-top:3px;line-height:1.35">{lieu_ch1}</div></div>'
		f'<div style="background:{CASE};border:1px solid {BORD};border-radius:6px;padding:9px 11px;'
		f'display:flex;flex-direction:column;gap:6px;align-items:center">'
		f'<div style="width:100%;font-size:11px;color:{OR};font-weight:700;text-transform:uppercase">Solution en petit</div>'
		f'{grille_mini}'
		f'<div style="width:100%;display:flex;flex-direction:column;gap:3px;margin-top:2px">{liste_etapes}</div></div>'
		f'<div style="background:{CASE_VIVE};border:1px solid {BORD_OR};border-radius:6px;padding:9px 11px;'
		f'display:flex;align-items:center;gap:10px">'
		f'{_svg_icone("T", 28)}'
		f'<div><div style="font-size:11px;color:{OR};font-weight:700;text-transform:uppercase">Récompense</div>'
		f'<div style="font-size:13px;color:{VERT};font-weight:700;margin-top:2px">{recompense}</div></div></div>'
		f'</div>'
	)
	cadre = (                                                                # Cadre principal StyleMenu centré dans les 960 x 540.
		f'<div style="position:absolute;left:22px;right:22px;top:16px;bottom:16px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:14px 16px;'
		f'display:grid;grid-template-columns:1fr 370px;gap:16px">{col_gauche}{col_droite}</div>'
	)
	return f'<div class="cadre"><div class="echelle">{f.ecran(cadre, NOIR, voile=False)}</div></div>'


# Proposition A : labyrinthe de blocs à pousser (Crypte des Racines, Prologue).
def _maquette_a() -> str:
	grille = (                                                               # Salle 9 x 7 avec 2 blocs à pousser, clé et porte.
		"# # # # # # # # #",
		"# K . # . . # T #",
		"# # . # . . P . #",
		"# . B . # . # # #",
		"# . . . B . . . #",
		"# H . . # . . . #",
		"# # # # # # # # #",
	)
	marques = {                                                              # Repères numériques de la solution sur la mini-grille.
		(2, 3): "1→",
		(1, 1): "2★",
		(4, 4): "3→",
		(5, 4): "4→",
		(6, 2): "5🔑",
	}
	etapes = (                                                               # Explication courte des 4 coups.
		"1. Pousser le bloc du haut d'une case à droite.",
		"2. Monter prendre la clé, puis pousser le bloc du bas 2 fois à droite.",
		"3. Passer derrière lui, ouvrir la porte avec la clé et prendre le coffre.",
	)
	legende = (("H", "Héros"), ("B", "Bloc (pousser 1 case)"), ("K", "Clé"), ("P", "Porte à clé"), ("T", "Coffre"))
	return _ecran_minijeu(                                                   # Assemble la maquette A complète.
		"A — Labyrinthe de blocs",
		"Marcher contre un bloc le fait glisser d'1 case (style Zelda). Trouve la clé pour ouvrir la porte.",
		"<b>Crypte des Racines (Prologue)</b> — petite salle optionnelle avant le Gardien (bible/ch1_secrets_minijeux.md).",
		grille,
		marques,
		etapes,
		"2 Minerais de fer du Val + 15 pièces",
		legende,
		"#322d27",
		"#524a3e",
	)


# Proposition B : puzzle de dalles « Les Caisses à Runes » (Puits aux Rats, Acte I).
def _maquette_b() -> str:
	grille = (                                                               # Salle 9 x 7 avec 2 caisses à runes et 2 dalles lumineuses.
		"# # # # # # # # #",
		"# D . . # . # T #",
		"# . C . . . G . #",
		"# # . # . . # # #",
		"# . C . D . . . #",
		"# H . . . . . . #",
		"# # # # # # # # #",
	)
	marques = {                                                              # Repères numériques de la solution sur la mini-grille.
		(2, 4): "1→",
		(4, 4): "1★",
		(2, 2): "2↑",
		(1, 1): "3★",
		(6, 2): "4✓",
	}
	etapes = (                                                               # Explication courte pour éviter de coincer la caisse du haut.
		"1. Pousser la caisse du bas 2 fois à droite sur sa dalle.",
		"2. Passer par-dessous la caisse du haut : la pousser 1 case en haut, puis 1 à gauche.",
		"3. Les 2 dalles brillent : la grille s'ouvre vers le coffre.",
	)
	legende = (("H", "Héros"), ("C", "Caisse à runes"), ("D", "Dalle lumineuse"), ("G", "Grille liée"), ("T", "Coffre"))
	return _ecran_minijeu(                                                   # Assemble la maquette B complète.
		"B — Puzzle de dalles (Caisses à Runes)",
		"Place chaque caisse sur une dalle lumineuse sans la bloquer contre un mur (R : replacer).",
		"<b>Puits aux Rats (Hautegarde, Acte I)</b> — galerie sèche avant la Reine des Rats (bible/ch1_secrets_minijeux.md).",
		grille,
		marques,
		etapes,
		"1 Eau de source de Pierrelune + 1 Gemme brute",
		legende,
		"#262b33",
		"#454d59",
	)


# Proposition C : autre idée mêlant Pousser + Porter + Porte à clé (Mine Chantante, Acte II).
def _maquette_c() -> str:
	grille = (                                                               # Salle 9 x 7 avec bloc lourd, jarre à porter, ruisseau, clé et porte.
		"# # # # # # # # #",
		"# K . # . . # T #",
		"# # G # D . P . #",
		"# . . . B . # # #",
		"# . J . . . . . #",
		"# H ~ ~ . . D . #",
		"# # # # # # # # #",
	)
	marques = {                                                              # Repères numériques de la solution sur la mini-grille.
		(2, 4): "1✋",
		(6, 5): "1★",
		(4, 3): "2↑",
		(4, 2): "2★",
		(1, 1): "3🔑",
		(6, 2): "4✓",
	}
	etapes = (                                                               # Explication courte combinant porter, pousser et clé.
		"1. Porter (E) la jarre légère et la poser sur la dalle de droite.",
		"2. Pousser le gros bloc vers le haut sur la dalle centrale : la grille s'ouvre.",
		"3. Prendre la clé à gauche, puis ouvrir la porte du coffre à droite.",
	)
	legende = (("H", "Héros"), ("J", "Jarre (porter E)"), ("B", "Bloc (pousser)"), ("D", "Dalle"), ("K", "Clé"), ("P", "Porte"))
	return _ecran_minijeu(                                                   # Assemble la maquette C complète.
		"C — L'écluse aux deux poids (Pousser + Porter)",
		"Combine ce qui marche déjà : porte la jarre légère sur une dalle et pousse le bloc lourd sur l'autre.",
		"<b>Mine Chantante de Pierrelune (Acte II)</b> — recoin de la Brèche de la Carrière (bible/ch1_secrets_minijeux.md).",
		grille,
		marques,
		etapes,
		"Charme d'éther pur (Rare) + 2 Poudres de cristal",
		legende,
		"#2b2638",
		"#4c4461",
	)


# Renvoie la page « Mini-jeu avec pousser » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois mini-jeux A, B, C.
		"id": "minijeu_pousser",                                             # Clé unique demandée pour la page dans le site des choix.
		"nom": "Mini-jeu avec pousser",                                      # Nom court dans la navigation du site.
		"titre": "Mini-jeu avec pousser",                                    # Grand titre affiché en haut de la page.
		"intro": (                                                           # Rappel des choix déjà validés et de l'objectif au Chapitre 1.
			"Rappel des anciens choix : pousser = marcher contre l'objet pour le faire glisser d'1 case (style Zelda) ; "
			"pousser et porter marchent déjà, avec des portes et coffres à clé. "
			"Voici 3 idées jouables pour le Chapitre 1 (qu'on peut garder séparées ou mélanger)."
		),
		"choisir": [                                                         # Les trois propositions A, B, C.
			p(
				"A",
				"Labyrinthe de blocs (Crypte des Racines)",
				"Ce qui est bien : très simple à comprendre dès le Prologue, apprend le glissement d'1 case sans bloquer la suite. "
				"Ce qui est moins bien : énigme courte si on cherche un vrai casse-tête.",
				_maquette_a(),
			),
			p(
				"B",
				"Puzzle de dalles — Caisses à Runes (Puits aux Rats)",
				"Ce qui est bien : vrai puzzle de donjon (on peut se coincer contre un mur si on pousse mal), colle pile à « Les Caisses à Runes » de la bible. "
				"Ce qui est moins bien : demande un bouton rapide « R : replacer les caisses ».",
				_maquette_b(),
			),
			p(
				"C",
				"Pousser + Porter + Clé (Mine Chantante)",
				"Ce qui est bien : réutilise tout ce qui existe déjà (porter une jarre, pousser un gros bloc, ouvrir une porte à clé) dans une même salle. "
				"Ce qui est moins bien : un peu plus long à lire au premier coup d'œil.",
				_maquette_c(),
			),
		],
	}]
