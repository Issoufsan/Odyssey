# choix_petits_lieux_1812.py : maquettes du 18/12 pour « Les petits lieux secrets » (chapitre 1, lieux 15 à 18).

import shutil                                                                # Pour copier les sprites déjà prêts vers le dossier du site.
from PIL import Image                                                        # Pour recadrer et redimensionner les captures du jeu.

import fabriquer_choix as f                                                  # Couleurs, chemins et gabarits communs du site des choix.

NOIR = "#120f1a"                                                             # Fond opaque des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond sombre semi-transparent pour lire les légendes.
BORD_OR = "#dab867"                                                          # Bord doré des encadrés principaux.
OR = "#f2cc73"                                                               # Or vif des titres de lieux.
CASE = "#1c1726"                                                             # Fond d'une carte de lieu secret.
BORD = "#3d3350"                                                             # Bord discret d'une carte.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
VERT = "#9ee88c"                                                             # Vert des repères nature et badges « proposé par Claude ».
DOSSIER_IMAGES = f.IMAGES / "petits_lieux"                                   # Dossier cible des images pour la page petits_lieux.


# Prépare les vraies images du jeu (captures et sprites) dans outils/choix_site/images/petits_lieux/.
def images() -> None:
	DOSSIER_IMAGES.mkdir(parents=True, exist_ok=True)                        # Crée le dossier de sortie s'il n'existe pas encore.
	captures = {                                                             # Vraies captures du moteur et plans déjà générés.
		"clairiere_jour.png": f.RACINE / "captures" / "jour_lisiere_clairiere.png",
		"clairiere_nuit.png": f.RACINE / "captures" / "nuit_lisiere_clairiere.png",
		"autel_jour.png": f.RACINE / "captures" / "jour_lisiere_gue.png",
		"autel_nuit.png": f.RACINE / "captures" / "nuit_lisiere_gue.png",
		"source_foret.png": f.IMAGES / "forets" / "foret_ch1_pierrelune.png",
		"source_plan.png": f.IMAGES / "route_pierrelune" / "plan_A.png",
		"lavoirs_jour.png": f.RACINE / "captures" / "jour_champs_lavoir.png",
		"lavoirs_nuit.png": f.RACINE / "captures" / "nuit_champs_lavoir.png",
		"lavoirs_hautegarde.png": f.IMAGES / "hautegarde_plans" / "lavoirs.png",
	}
	for nom_sortie, source in captures.items():                              # Redimensionne chaque capture en vignette nette pour le site.
		img = Image.open(source).convert("RGB")                              # Ouvre la capture source en couleurs RVB.
		img.resize((420, 236), Image.NEAREST).save(DOSSIER_IMAGES / nom_sortie)
	sprites = {                                                              # Vrais sprites des compagnons, PNJ et coffre du jeu.
		"pnj_sept.png": f.IMAGES / "relais_vieux_pont" / "pnj_sept.png",
		"pnj_jin.png": f.IMAGES / "relais_vieux_pont" / "pnj_jin.png",
		"pnj_hana.png": f.IMAGES / "hautegarde_plans" / "pnj_hana.png",
		"coffre.png": f.IMAGES / "crypte_racines" / "coffre.png",
	}
	for nom_sortie, source in sprites.items():                               # Copie chaque sprite tel quel dans le dossier de la page.
		shutil.copy2(source, DOSSIER_IMAGES / nom_sortie)                    # Conserve la transparence d'origine du sprite.


# Renvoie le bandeau supérieur avec le titre de la variante et le rappel des règles d'Issouf.
def _bandeau(titre: str, regle: str) -> str:
	return (                                                                 # Bandeau fixe en haut de l'écran 960 x 540.
		f'<div style="position:absolute;left:14px;right:14px;top:10px;'
		f'padding:6px 12px;background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;gap:10px">'
		f'<b style="font-size:14px;color:{OR}">{titre}</b>'
		f'<span style="font-size:11px;color:{TEXTE_PALE}">{regle}</span></div>'
	)


# Renvoie la barre du bas rappelant le mélange possible et le marquage des idées de Claude.
def _barre_bas(note: str) -> str:
	return (                                                                 # Pied de maquette compact en bas de l'écran.
		f'<div style="position:absolute;left:14px;right:14px;bottom:8px;'
		f'padding:5px 12px;background:{CASE};border:1px solid {BORD};border-radius:6px;'
		f'display:flex;justify-content:space-between;align-items:center;font-size:11px">'
		f'<span style="color:{VERT};font-weight:700">4 lieux proposés par Claude (bible/ch1_lieux.md §15 à §18)</span>'
		f'<span style="color:{TEXTE_PALE}">{note}</span></div>'
	)


# Construit une vignette A ou B avec son étiquette, son filtre éventuel et un sprite posé dessus.
def _vignette(image: str, etiquette: str, filtre: str = "", sprite: str = "") -> str:
	icone = (                                                                # Ajoute un petit sprite du jeu dans le coin bas droit si demandé.
		f'<img src="images/petits_lieux/{sprite}" alt="" '
		f'style="position:absolute;right:4px;bottom:4px;height:36px;image-rendering:pixelated;'
		f'filter:drop-shadow(0 1px 3px rgba(0,0,0,0.85))">'
		if sprite else ""
	)
	return (                                                                 # Boîte vignette 16:9 avec pastille A ou B en haut à gauche.
		f'<div style="position:relative;flex:1;height:112px;overflow:hidden;'
		f'border:1px solid {BORD};border-radius:5px;background:#0c0a12">'
		f'<img src="images/petits_lieux/{image}" alt="" '
		f'style="width:100%;height:100%;object-fit:cover;image-rendering:pixelated;{filtre}">'
		f'<span style="position:absolute;left:4px;top:4px;padding:1px 6px;border-radius:4px;'
		f'background:{FOND};border:1px solid {BORD_OR};font-size:10px;font-weight:700;color:{OR}">{etiquette}</span>'
		f'{icone}</div>'
	)


# Construit la carte complète d'un des 4 petits lieux secrets avec ses vignettes A et B et sa légende.
def _carte_lieu(numero: str, nom: str, vig_a: str, vig_b: str, legende: str) -> str:
	return (                                                                 # Carte d'un lieu dans la grille 2 x 2.
		f'<div style="background:{CASE};border:1px solid {BORD_OR};border-radius:8px;'
		f'padding:8px 10px;display:flex;flex-direction:column;justify-content:space-between;gap:6px">'
		f'<div style="display:flex;justify-content:space-between;align-items:center;gap:6px">'
		f'<b style="font-size:13px;color:{OR}">{numero} · {nom}</b>'
		f'<span style="font-size:10px;font-weight:700;color:{VERT};background:#132417;'
		f'border:1px solid {VERT};border-radius:4px;padding:1px 6px;white-space:nowrap">proposé par Claude</span></div>'
		f'<div style="display:flex;gap:8px">{vig_a}{vig_b}</div>'
		f'<div style="font-size:11px;color:{TEXTE};line-height:1.3">{legende}</div></div>'
	)


# Assemble la grille 2 x 2 des 4 lieux dans un écran de jeu 960 x 540.
def _ecran_lieux(titre: str, regle: str, cartes: list, note_bas: str) -> str:
	grille = (                                                               # Grille 2 colonnes x 2 lignes pour les 4 lieux 15 à 18.
		f'<div style="position:absolute;left:14px;right:14px;top:54px;bottom:40px;'
		f'display:grid;grid-template-columns:1fr 1fr;grid-template-rows:1fr 1fr;gap:10px">'
		f'{"".join(cartes)}</div>'
	)
	return f.ecran(_bandeau(titre, regle) + grille + _barre_bas(note_bas), NOIR, voile=False)


# Dessine la proposition A : accès discrets de jour, repères visuels doux et décors naturels.
def _maquette_a() -> str:
	cartes = [                                                               # Les 4 lieux en version A (lisibilité de jour et repères).
		_carte_lieu(
			"15", "Clairière des Lucioles",
			_vignette("clairiere_jour.png", "A · Rayon sur la souche"),
			_vignette("clairiere_nuit.png", "B · Poussière dorée"),
			"Cercle d'herbe derrière des ronces : souche moussue, 2 racines luminescentes et coffre (grenouille).",
		),
		_carte_lieu(
			"16", "Autel Brisé du Gué",
			_vignette("autel_jour.png", "A · Gué en pierre blanche"),
			_vignette("autel_nuit.png", "B · Runes bleutées"),
			"Ruine noyée sous le Relais du Vieux Pont : arches cassées, mousse, 2 caisses à pousser sur dalles.",
		),
		_carte_lieu(
			"17", "Source Chaude des Hauts",
			_vignette("source_foret.png", "A · Bassin sous roche rouge"),
			_vignette("source_plan.png", "B · Recoin de Pierrelune"),
			"Bassin fumant hors du chemin : rend PV, PM et endurance, avec sac caché derrière un rocher plat.",
		),
		_carte_lieu(
			"18", "Raccourci des Lavoirs",
			_vignette("lavoirs_jour.png", "A · Derrière les étendoirs"),
			_vignette("lavoirs_hautegarde.png", "B · Bas quartier large"),
			"Planche amovible au bas quartier de Hautegarde : marques à la craie pour éviter les patrouilles.",
		),
	]
	return _ecran_lieux(
		"A · Découverte paisible & repères clairs",
		"Cartes jamais vides · Rues larges · Hautegarde en quartiers",
		cartes,
		"Chaque vignette A ou B peut être choisie séparément par lieu.",
	)


# Dessine la proposition B : ambiance secrète, pénombre, énigmes et cachettes bien dissimulées.
def _maquette_b() -> str:
	cartes = [                                                               # Les 4 lieux en version B (mystère, nuit et énigmes).
		_carte_lieu(
			"15", "Clairière des Lucioles",
			_vignette("clairiere_nuit.png", "A · Lucioles de nuit"),
			_vignette("clairiere_jour.png", "B · Mur de ronces", "filter:contrast(1.1) brightness(0.85)"),
			"Silence coupé par des clochettes douces : abri calme sous la pluie, graine d'endurance dorée.",
		),
		_carte_lieu(
			"16", "Autel Brisé du Gué",
			_vignette("autel_nuit.png", "A · Dalles à runes", "", "coffre.png"),
			_vignette("autel_jour.png", "B · Feuilles d'automne"),
			"Brume légère au ras de l'eau : énigme des 2 caisses ouvrant le coffre (gemme brute, 30 pièces).",
		),
		_carte_lieu(
			"17", "Source Chaude des Hauts",
			_vignette("source_plan.png", "A · Vapeur & falaises"),
			_vignette("source_foret.png", "B · Nuit étoilée", "filter:brightness(0.75) saturate(1.15)", "coffre.png"),
			"Air vif autour, chaleur à 3 pas : 2 eaux de source de Pierrelune et infusion cachées sous la roche.",
		),
		_carte_lieu(
			"18", "Raccourci des Lavoirs",
			_vignette("lavoirs_nuit.png", "A · Bougie sur tonneau", "", "coffre.png"),
			_vignette("lavoirs_hautegarde.png", "B · Arche du canal", "filter:brightness(0.8)"),
			"Grotte humide sous l'arche murée : note de la Mèche, 40 pièces, écaille d'ombre et chat au charbon.",
		),
	]
	return _ecran_lieux(
		"B · Ambiance secrète, nuit & énigmes",
		"Plantes et décor partout · Aucune zone vide",
		cartes,
		"On peut garder la version nuit B sur certains lieux et jour A sur d'autres.",
	)


# Dessine la proposition C : accent sur les compagnons, les petits détails vivants et les récompenses.
def _maquette_c() -> str:
	cartes = [                                                               # Les 4 lieux en version C (scènes de compagnons et vie du décor).
		_carte_lieu(
			"15", "Clairière des Lucioles",
			_vignette("clairiere_nuit.png", "A · Sourire de Sept", "", "pnj_sept.png"),
			_vignette("clairiere_jour.png", "B · Grenouille & coffre", "", "coffre.png"),
			"Moment spécial avec Sept (entrée dans « Les découvertes de Sept ») + herbe médicinale.",
		),
		_carte_lieu(
			"16", "Autel Brisé du Gué",
			_vignette("autel_jour.png", "A · Ricochets de Jin", "", "pnj_jin.png"),
			_vignette("autel_nuit.png", "B · Trésor du gué", "", "coffre.png"),
			"Jin essaie de faire des ricochets et grogne quand son caillou coule ; goutte de rosée figée.",
		),
		_carte_lieu(
			"17", "Source Chaude des Hauts",
			_vignette("source_foret.png", "A · Jin & Sept au bain", "", "pnj_jin.png"),
			_vignette("source_plan.png", "B · Oiseaux / singes", "", "pnj_sept.png"),
			"Scène comique Jin (« l'eau est tiède », rouge écrevisse) et Sept ; 3 animaux guettent de la falaise.",
		),
		_carte_lieu(
			"18", "Raccourci des Lavoirs",
			_vignette("lavoirs_hautegarde.png", "A · Indice de Hana", "", "pnj_hana.png"),
			_vignette("lavoirs_nuit.png", "B · Dessin « Rang-E »", "", "coffre.png"),
			"Hana montre le passage si on l'aide aux lavoirs ; dessin du chat « Rang-E » au charbon sur le mur.",
		),
	]
	return _ecran_lieux(
		"C · Compagnons, humour & détails mémorables",
		"Rues larges · Hautegarde en quartiers · Décor dense",
		cartes,
		"Mélange libre : par exemple C pour Sept/Jin/Hana avec les visuels A ou B.",
	)


# Enveloppe une scène 960 x 540 dans le cadre responsive du site des choix.
def _cadre(ecran: str) -> str:
	return f'<div class="cadre"><div class="echelle">{ecran}</div></div>'   # Réduit l'écran 960 x 540 à la largeur du site.


# Renvoie la page « Les petits lieux secrets » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C mélangeables.
		"id": "petits_lieux",                                                # Identifiant unique demandé pour la page.
		"nom": "Les petits lieux secrets",                                   # Nom court affiché dans le menu du site.
		"titre": "Les petits lieux secrets",                                 # Grand titre affiché en haut de la page.
		"intro": (                                                           # Rappel des 4 lieux proposés par Claude et des règles d'Issouf.
			"Ces 4 petits lieux secrets du chapitre 1 (bible/ch1_lieux.md §15 à §18) sont tous « proposés par Claude » : "
			"15. La Clairière des Lucioles, 16. L'Autel Brisé du Gué, 17. La Source Chaude des Hauts et "
			"18. Le Raccourci des Lavoirs (Cachette du Passeur). "
			"Règles d'Issouf respectées partout : villages et cartes jamais vides (plantes et décor partout), "
			"grandes villes en 2 ou 3 cartes (quartiers), et rues larges. "
			"Chaque carte montre une vignette A et B par lieu : tu peux mélanger A, B et C lieu par lieu."
		),
		"choisir": [                                                         # Les trois propositions A, B, C mélangeables.
			p(
				"A",
				"Découverte paisible et repères clairs de jour",
				"Ce qui est bien : on repère vite chaque cachette (ronces, gué, roche rouge, étendoirs larges) "
				"avec un décor bien rempli et lisible. "
				"Ce qui est moins bien : côté mystère plus discret que dans la proposition B.",
				_cadre(_maquette_a()),
			),
			p(
				"B",
				"Ambiance secrète, pénombre et énigmes",
				"Ce qui est bien : met l'accent sur la magie et le secret (lucioles, runes bleues, vapeur, "
				"bougie sur tonneau et note de la Mèche). "
				"Ce qui est moins bien : demande de bien garder le passage lisible dans les zones sombres.",
				_cadre(_maquette_b()),
			),
			p(
				"C",
				"Scènes de compagnons, humour et détails mémorables",
				"Ce qui est bien : met en avant les réactions de Sept, Jin et Hana, la grenouille sur le coffre "
				"et le dessin de « Rang-E ». "
				"Ce qui est moins bien : plus riche en clins d'œil, à doser avec les ambiances A ou B.",
				_cadre(_maquette_c()),
			),
		],
	}]
