# choix_vieille_route_1812.py : maquettes du 18/12 pour « La Vieille Route et les Collines » (propositions A, B, C).

from pathlib import Path                                                     # Gestion des chemins de fichiers.
from PIL import Image                                                        # Découpe et redimensionnement des vraies images du jeu.
import fabriquer_choix as f                                                  # Couleurs, chemins et gabarits communs du site des choix.

NOIR = "#120f1a"                                                             # Fond opaque des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond sombre semi-transparent pour lire les légendes.
BORD_OR = "#dab867"                                                          # Bord doré des encadrés principaux.
OR = "#f2cc73"                                                               # Or vif des titres et des repères.
CASE = "#1c1726"                                                             # Fond d'une pastille de légende.
BORD = "#3d3350"                                                             # Bord discret d'une pastille.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
VERT = "#9ee88c"                                                             # Vert des repères de nature et de sorties.
CLAUDE = "#8ec5ff"                                                           # Bleu clair pour signaler tout ce qui est « proposé par Claude ».
DOSSIER = f.IMAGES / "vieille_route"                                         # Dossier des images générées pour cette page.


# Prépare toutes les vraies images (plans, vues en jeu et sprites LPC) dans images/vieille_route/.
def images() -> None:
	DOSSIER.mkdir(parents=True, exist_ok=True)                               # Crée le dossier de sortie s'il n'existe pas encore.
	route_jour = f.RACINE / "captures" / "plan_jour_provisoire_route.png"    # Capture réelle de la Vieille Route de jour.
	route_nuit = f.RACINE / "captures" / "plan_nuit_provisoire_route.png"    # Capture réelle de la Vieille Route de nuit.
	lisiere = f.RACINE / "captures" / "plan_jour_lisiere.png"                # Capture réelle de lisière boisée pour les Collines.
	plans = (                                                                # Plans complets convertis en WebP légers.
		(route_jour, "route_plan_jour.webp"),
		(route_nuit, "route_plan_nuit.webp"),
		(lisiere, "collines_plan.webp"),
	)
	for src, nom in plans:                                                   # Enregistre chaque plan à la largeur d'affichage.
		Image.open(src).convert("RGB").resize((1240, 700), Image.LANCZOS).save(DOSSIER / nom, quality=85)
	vues = (                                                                 # Recadrages façon « écran de jeu » (20 x 11 cases).
		(route_jour, "route_vue_A.webp", 0.50, 0.52),
		(route_nuit, "route_vue_B.webp", 0.55, 0.45),
		(lisiere, "route_vue_C.webp", 0.48, 0.50),
	)
	for src, nom, cx, cy in vues:                                            # Découpe une fenêtre 640x360 centrée sur la zone utile.
		img = Image.open(src).convert("RGB")                                 # Ouvre la capture source.
		cw, ch = min(640, img.width), min(360, img.height)                   # Borne la découpe aux dimensions réelles de l'image.
		x0 = max(0, min(img.width - cw, int(img.width * cx) - cw // 2))      # Calcule le bord gauche sans dépasser.
		y0 = max(0, min(img.height - ch, int(img.height * cy) - ch // 2))    # Calcule le bord haut sans dépasser.
		img.crop((x0, y0, x0 + cw, y0 + ch)).resize((960, 540), Image.NEAREST).save(DOSSIER / nom, quality=85)
	f.sprite_dossier(                                                        # Assemble le sprite d'Osric depuis ses calques LPC.
		f.LPC / "personnages" / "pnj" / "osric" / "standard" / "walk",
		DOSSIER / "osric.png",
		rangee=2,
		taille=128,
	)
	f.sprite_dossier(                                                        # Assemble le sprite du héros depuis ses calques LPC.
		f.LPC / "personnages" / "hero1" / "standard" / "idle",
		DOSSIER / "heros.png",
		rangee=2,
		taille=128,
	)
	gob_planche = Image.open(                                                # Ouvre la planche du gobelin maraudeur de Gorn.
		f.LPC / "monstres" / "gobelin_complet" / "gobelin_casque_epee.png"
	).convert("RGBA")
	gob = gob_planche.crop((0, 65, 65, 130)).resize((128, 128), Image.NEAREST)   # Garde la pose face et l'agrandit net.
	px = gob.load()                                                          # Accès aux pixels pour nettoyer le rose parasite.
	for x in range(gob.width):                                               # Parcourt les colonnes du sprite.
		for y in range(gob.height):                                          # Parcourt les lignes du sprite.
			r, g, b, a = px[x, y]                                            # Lit les composantes du pixel courant.
			if a and r > 200 and b > 200 and g < 80:                         # Efface les pixels rose vif de la planche source.
				px[x, y] = (0, 0, 0, 0)
	gob.save(DOSSIER / "gobelin.png")                                        # Sauvegarde le gobelin détouré.
	loup_src = Image.open(f.LPC / "monstres" / "loups" / "wolfsheet2_0.png").convert("RGBA")   # Planche de la louve blanche.
	loup_src.crop((0, 0, min(64, loup_src.width), min(64, loup_src.height))).resize((128, 128), Image.NEAREST).save(DOSSIER / "loup.png")
	pipo_src = Image.open(f.LPC / "animaux" / "oiseaux_bluecarrot" / "moineau.png").convert("RGBA")   # Planche d'oiseau pour Pipo.
	pipo_src.crop((0, 0, min(32, pipo_src.width), min(32, pipo_src.height))).resize((96, 96), Image.NEAREST).save(DOSSIER / "pipo.png")
	feu_src = Image.open(f.LPC / "nature" / "feu_de_camp" / "CampFireFinished.png").convert("RGBA")   # Sprite du feu de camp nocturne.
	feu_src.crop((0, 0, min(64, feu_src.width), min(64, feu_src.height))).resize((112, 112), Image.NEAREST).save(DOSSIER / "feu.png")


# Renvoie une étiquette de zone posée sur le plan (avec badge optionnel « proposé par Claude »).
def _etiquette(x: float, y: float, ref: str, titre: str, detail: str, par_claude: bool = False) -> str:
	badge = (                                                                # Mention obligatoire pour tout ajout proposé par Claude.
		f'<span style="display:inline-block;margin-left:6px;padding:1px 5px;border-radius:4px;'
		f'background:rgba(142,197,255,0.18);border:1px solid {CLAUDE};color:{CLAUDE};font-size:10px">'
		f'proposé par Claude</span>'
		if par_claude else ""
	)
	return (                                                                 # Pastille positionnée en pourcentage sur la carte.
		f'<div style="position:absolute;left:{x:.1f}%;top:{y:.1f}%;transform:translate(-50%,-50%);'
		f'max-width:235px;padding:6px 9px;background:{FOND};border:1px solid {BORD_OR};border-radius:6px;'
		f'box-shadow:0 2px 8px rgba(0,0,0,0.65);line-height:1.28;z-index:3">'
		f'<div style="font-size:10px;font-weight:700;color:{VERT}">{ref}{badge}</div>'
		f'<div style="font-size:12px;font-weight:700;color:{OR}">{titre}</div>'
		f'<div style="font-size:11px;color:{TEXTE}">{detail}</div></div>'
	)


# Renvoie un sprite LPC posé directement sur le plan pour montrer qui s'y trouve.
def _sprite(x: float, y: float, fichier: str, nom: str, taille: int = 44) -> str:
	return (                                                                 # Sprite pixelisé ancré sur une zone du plan.
		f'<img src="images/vieille_route/{fichier}" alt="{nom}" title="{nom}" '
		f'style="position:absolute;left:{x:.1f}%;top:{y:.1f}%;transform:translate(-50%,-50%);'
		f'width:{taille}px;height:{taille}px;image-rendering:pixelated;z-index:2;'
		f'filter:drop-shadow(0 2px 3px rgba(0,0,0,0.85))">'
	)


# Renvoie une barre de légende courte résumant les zones, règles d'Issouf et éléments « proposé par Claude ».
def _legende_courte(items: tuple) -> str:
	cases = "".join(                                                         # Construit une case par point clé de la proposition.
		f'<div style="flex:1;min-width:170px;background:{CASE};border:1px solid {BORD};'
		f'border-radius:6px;padding:7px 9px">'
		f'<div style="font-size:10px;font-weight:700;color:{CLAUDE if claude else VERT}">'
		f'{ref}{" · proposé par Claude" if claude else ""}</div>'
		f'<div style="font-size:12px;font-weight:700;color:{OR};margin:2px 0">{titre}</div>'
		f'<div style="font-size:11px;color:{TEXTE_PALE};line-height:1.3">{info}</div></div>'
		for ref, titre, info, claude in items
	)
	return f'<div style="display:flex;flex-wrap:wrap;gap:8px;margin-top:10px">{cases}</div>'   # Ligne souple sous le plan.


# Assemble une proposition complète : grand plan multi-zones annoté, légende courte et vue en jeu.
def _bloc_plan(plan_img: str, vue_img: str, alt_plan: str, titre_vue: str, contenu: str, legende: tuple) -> str:
	plan = (                                                                 # Plan principal façon valcreux_plan (large et lisible).
		f'<div style="position:relative;max-width:1240px;border:2px solid {BORD_OR};'
		f'border-radius:8px;overflow:hidden;background:{NOIR}">'
		f'<img src="images/vieille_route/{plan_img}" alt="{alt_plan}" loading="lazy" '
		f'style="display:block;width:100%;image-rendering:pixelated">'
		f'{contenu}</div>'
	)
	apercu = (                                                               # Aperçu réel en jeu sous le plan, comme sur valcreux_plan.
		f'<p style="margin:12px 0 6px;color:{OR}"><b>{titre_vue}</b></p>'
		f'<img src="images/vieille_route/{vue_img}" alt="{titre_vue}" loading="lazy" '
		f'style="display:block;width:100%;max-width:960px;border-radius:8px;border:1px solid {BORD};'
		f'image-rendering:pixelated">'
	)
	return plan + _legende_courte(legende) + apercu                          # Retourne l'ensemble du bloc libre.


# Proposition A : ruban sinueux en 2 cartes reliées (La Vieille Route + Les Collines) vers le Relais.
def _plan_a() -> str:
	contenu = (                                                              # Étiquettes de zones et sprites LPC posés sur la carte.
		_etiquette(16, 56, "Zone 1 · Ouest", "Entrée depuis Valcreux", "Chemin large (4 cases), haies de ronces, fleurs et flaques d'averse.")
		+ _etiquette(36, 28, "Zone 2 · Halte", "Chariot de Fenouil & Pipo", "Dague (75→55 p.), dent en sucre (15 p.), antidote (25 p.).")
		+ _etiquette(56, 62, "Zone 3 · Barrage", "Péage de Gorn & gobelins", "2 tonneaux vides + pancarte « PÉAGE DU ROI DES ROUTES ».")
		+ _etiquette(42, 82, "Secret · Muret écroulé", "Coffre caché", "2 Rations sèches d'éclaireur + Minerai de fer du Val.", par_claude=True)
		+ _etiquette(73, 22, "Carte 2 · Nord", "Les Collines (Osric & louve)", "Crêtes dorées, rochers, plantes partout ; feux de camp la nuit.", par_claude=True)
		+ _etiquette(87, 54, "Sortie · Est", "→ Le Relais du Vieux Pont", "Route large vers l'auberge de Bertille et le vieux pont.")
		+ _sprite(16, 70, "heros.png", "Héros", 42)
		+ _sprite(36, 43, "pipo.png", "Pipo le corbeau", 36)
		+ _sprite(56, 47, "gobelin.png", "Gobelin de Gorn", 44)
		+ _sprite(73, 36, "osric.png", "Osric", 42)
		+ _sprite(81, 34, "loup.png", "Louve blanche", 44)
	)
	legende = (                                                              # Légende courte de la proposition A.
		("Découpage", "2 cartes reliées", "Carte 1 : La Vieille Route. Carte 2 : Les Collines au nord.", False),
		("Règles d'Issouf", "Chemins larges & décor dense", "Ruban de terre battue de 4 cases, herbes, ronces et rochers partout.", False),
		("Ambiance & sons", "Accordéon, violon & Pipo", "Mélodie guillerette ; croassements de Pipo et cris de gobelins.", True),
		("Jour / Nuit", "Collines dorées → feux", "Marchands le jour ; feux de camp et loups qui hurlent la nuit.", True),
	)
	return _bloc_plan(
		"route_plan_jour.webp",
		"route_vue_A.webp",
		"Plan A de La Vieille Route et les Collines",
		"Ce que tu verrais en jouant sur la Vieille Route (jour) :",
		contenu,
		legende,
	)


# Proposition B : grande vallée d'un seul tenant en 3 zones continues, vue au crépuscule/nuit.
def _plan_b() -> str:
	contenu = (                                                              # Étiquettes des 3 zones continues sur une seule grande carte.
		_etiquette(18, 30, "Zone 1 · Ouest", "Clairière de Fenouil & muret", "Chariot de Fenouil, Pipo, herbes et coffre derrière le muret.", par_claude=True)
		+ _etiquette(49, 52, "Zone 2 · Centre", "Goulet du Péage de Gorn", "Barrage des 2 tonneaux, gobelins faibles au Feu et flaques de pluie.")
		+ _etiquette(76, 24, "Zone 3 · Nord-Est", "Crête d'Osric & louve blanche", "Feux de camp visibles depuis la route ; hurlements la nuit.", par_claude=True)
		+ _etiquette(87, 68, "Sortie · Est", "→ Le Relais du Vieux Pont", "Descente large bordée de lanternes et de buissons fleuris.")
		+ _sprite(20, 46, "pipo.png", "Pipo le corbeau", 36)
		+ _sprite(48, 66, "gobelin.png", "Gobelin de Gorn", 44)
		+ _sprite(71, 37, "feu.png", "Feu de camp nocturne", 44)
		+ _sprite(81, 38, "loup.png", "Louve blanche", 44)
		+ _sprite(76, 42, "osric.png", "Osric", 42)
	)
	legende = (                                                              # Légende courte de la proposition B.
		("Découpage", "1 grande carte en 3 zones", "Route marchande, Péage de Gorn et Collines visibles sans transition.", False),
		("Règles d'Issouf", "Aucune zone vide", "Ronces, fleurs, rochers et souches remplissent chaque versant.", False),
		("Secret", "Coffre du muret écroulé", "2 Rations sèches d'éclaireur + Minerai de fer du Val.", True),
		("Jour / Nuit", "Feux sur les crêtes", "Feux de camp allumés la nuit pour repérer les Collines de loin.", True),
	)
	return _bloc_plan(
		"route_plan_nuit.webp",
		"route_vue_B.webp",
		"Plan B de La Vieille Route et les Collines",
		"Ce que tu verrais en jouant la nuit (feux de camp et collines) :",
		contenu,
		legende,
	)


# Proposition C : 3 cartes façon « quartiers » reliées par des chemins larges jusqu'au Relais.
def _plan_c() -> str:
	contenu = (                                                              # Découpage en 3 cartes séparées, sur le principe des quartiers.
		_etiquette(20, 26, "Carte 1 · Route marchande", "Chariot de Fenouil & Péage", "Large route (4-5 cases), chariot de Fenouil/Pipo et barrage de Gorn.")
		+ _etiquette(22, 74, "Secret · Carte 1", "Muret écroulé & coffre", "Rations sèches + Minerai de fer caché derrière les ronces.", par_claude=True)
		+ _etiquette(53, 30, "Carte 2 · Les Collines", "Osric & la louve blanche", "Sentiers verts entre rochers ; feux de camp la nuit sur les crêtes.", par_claude=True)
		+ _etiquette(82, 54, "Carte 3 · Vers le Relais", "Approche du Relais du Vieux Pont", "Averse soudaine, flaques sur le chemin, bois vers l'auberge.")
		+ _sprite(16, 42, "heros.png", "Héros", 42)
		+ _sprite(27, 42, "pipo.png", "Pipo le corbeau", 34)
		+ _sprite(36, 56, "gobelin.png", "Gobelin de Gorn", 44)
		+ _sprite(54, 46, "osric.png", "Osric", 42)
		+ _sprite(63, 45, "loup.png", "Louve blanche", 44)
		+ _sprite(58, 62, "feu.png", "Feu de camp", 40)
	)
	legende = (                                                              # Légende courte de la proposition C.
		("Découpage", "3 cartes façon quartiers", "1. Vieille Route · 2. Collines · 3. Descente vers le Relais.", False),
		("Règles d'Issouf", "Rues larges & plantes partout", "Chaque carte reste dense (buissons, fleurs, rochers, flaques).", False),
		("Musique & sons", "Accordéon, violon & gobelins", "Ambiance guillerette coupée par les embuscades de Gorn.", True),
		("Météo", "Soleil d'automne & averses", "Grands nuages blancs et flaques soudaines près du Relais.", False),
	)
	return _bloc_plan(
		"collines_plan.webp",
		"route_vue_C.webp",
		"Plan C de La Vieille Route et les Collines",
		"Ce que tu verrais en jouant vers les Collines et le Relais :",
		contenu,
		legende,
	)


# Renvoie la page « La Vieille Route et les Collines » pour le site des choix.
def pages() -> list:
	def libre(lettre: str, titre: str, texte: str, maquette: str) -> dict:   # Enveloppe une maquette libre comme valcreux_plan.
		return dict(f.proposition(lettre, titre, texte, maquette), libre=True)

	return [{                                                                # Page unique avec les trois plans A, B, C mélangeables.
		"id": "vieille_route",                                               # Identifiant demandé pour l'onglet du site.
		"nom": "La Vieille Route et les Collines",                           # Nom court affiché dans le menu.
		"titre": "La Vieille Route et les Collines (CH1 · 6.)",               # Grand titre en haut de la page.
		"intro": (                                                           # Rappel des règles d'Issouf et des ajouts proposés par Claude.
			"D'après bible/ch1_lieux.md (section 6) : la route entre Valcreux et le Relais du Vieux Pont, "
			"avec Fenouil et Pipo, le péage de Gorn et ses gobelins, Osric et la louve blanche dans les Collines. "
			"Règles d'Issouf respectées : cartes jamais vides (plantes et décor partout), chemins larges, "
			"découpage en plusieurs zones reliées. Tu peux mélanger A, B et C (ex. plan C pour les zones + "
			"ambiance nuit B). Tout ce qui vient de « proposé par Claude » dans la bible est marqué en bleu."
		),
		"choisir": [                                                         # Les trois propositions A, B, C.
			libre(
				"A",
				"Ruban sinueux en 2 cartes (Route + Collines)",
				"Ce qui est bien : sépare clairement la route marchande (Fenouil, péage de Gorn) des Collines "
				"d'Osric et de la louve blanche, avec une sortie directe à l'est vers le Relais. "
				"Ce qui est moins bien : demande un changement de carte pour monter dans les Collines.",
				_plan_a(),
			),
			libre(
				"B",
				"Grande vallée continue en 3 zones (jour / nuit)",
				"Ce qui est bien : aucune coupure entre le chariot, le barrage de Gorn et les crêtes où "
				"brillent les feux de camp la nuit. "
				"Ce qui est moins bien : carte plus vaste à traverser d'un seul trait.",
				_plan_b(),
			),
			libre(
				"C",
				"Carrefour du Péage en 3 cartes (façon quartiers)",
				"Ce qui est bien : chaque ambiance a sa carte (Route, Collines, Approche du Relais), très "
				"facile à remplir de plantes et de décors sans jamais paraître vide. "
				"Ce qui est moins bien : deux transitions de plus avant d'atteindre le Relais du Vieux Pont.",
				_plan_c(),
			),
		],
	}]
