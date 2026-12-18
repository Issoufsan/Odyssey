# choix_relais_vieux_pont_1812.py : maquettes du 18/12 pour « Le Relais du Vieux Pont » (propositions A, B, C).

from PIL import Image                                                        # Pour découper et assembler les vraies images du jeu.
import fabriquer_choix as f                                                  # Couleurs et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "relais_vieux_pont"                                # Dossier cible des images générées pour cette page.
CAPTURES = f.RACINE / "captures"                                             # Dossier des vraies captures d'écran du jeu.
PNJ_LPC = f.LPC / "personnages" / "pnj"                                      # Dossier des sprites LPC des personnages non joueurs.

NOIR = "#120f1a"                                                             # Fond opaque des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond sombre semi-transparent pour lire les légendes.
BORD_OR = "#dab867"                                                          # Bord doré des encadrés principaux.
OR = "#f2cc73"                                                               # Or vif des titres et des repères.
CASE = "#1c1726"                                                             # Fond d'une pastille de légende ou fiche PNJ.
BORD = "#3d3350"                                                             # Bord discret d'une carte.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
VERT = "#9ee88c"                                                             # Vert des repères de nature et décor.
AMBRE = "#f5b864"                                                            # Ambre doux pour signaler ce qui est proposé par Claude.


# Redimensionne et enregistre une vraie capture du jeu au format 960 x 540 dans le dossier de la page.
def _copier_capture(nom_source: str, nom_dest: str) -> None:
	img = Image.open(CAPTURES / nom_source).convert("RGB")                   # Ouvre la capture d'écran réelle du jeu.
	img = img.resize((960, 540), Image.LANCZOS)                              # Met l'image à la taille standard d'écran du site.
	img.save(DOSSIER_DEST / nom_dest, quality=88)                            # Enregistre l'image prête pour la page HTML.


# Génère toutes les vraies images du jeu utilisées sur la page dans images/relais_vieux_pont/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	_copier_capture("jour_valcreux_pont.png", "pont_a.webp")                 # Plan A : vraie capture de pont en bois et village vert.
	_copier_capture("jour_lisiere_pont.png", "pont_b.webp")                  # Plan B : vraie capture de pont entouré de forêt dense.
	_copier_capture("nuit_valcreux_pont.png", "pont_c.webp")                 # Plan C : vraie capture d'ambiance nocturne près du pont.
	_copier_capture("interieur_auberge.png", "interieur_auberge.webp")       # Vraie capture de l'intérieur de l'auberge du jeu.

	f.sprite_dossier(PNJ_LPC / "ysolde" / "standard" / "walk", DOSSIER_DEST / "pnj_bertille.png", 2, 128)   # Sprite réel pour Bertille.
	f.sprite_dossier(PNJ_LPC / "bram" / "standard" / "walk", DOSSIER_DEST / "pnj_taro.png", 2, 128)         # Sprite réel pour Taro.
	f.sprite_dossier(PNJ_LPC / "jin" / "standard" / "walk", DOSSIER_DEST / "pnj_jin.png", 2, 128)           # Vrai sprite de Jin.
	f.sprite_dossier(PNJ_LPC / "sept" / "standard" / "walk", DOSSIER_DEST / "pnj_sept.png", 2, 128)         # Vrai sprite de Sept.
	f.sprite_dossier(PNJ_LPC / "willem" / "standard" / "walk", DOSSIER_DEST / "pnj_fenouil.png", 2, 128)    # Sprite réel pour Fenouil.

	oiseau = Image.open(f.LPC / "animaux" / "oiseaux_bluecarrot" / "moineau.png").convert("RGBA")   # Planche réelle d'oiseau LPC.
	case = min(32, oiseau.width, oiseau.height)                              # Taille d'une vignette sans dépasser la planche.
	pipo = oiseau.crop((0, 0, case, case)).resize((96, 96), Image.NEAREST)   # Agrandit la vignette en gardant le pixel art net.
	pipo.save(DOSSIER_DEST / "pnj_pipo.png")                                 # Enregistre l'image de Pipo le corbeau.


# Renvoie une pastille de légende courte posée sur un élément précis de la scène.
def _etiquette(x: int, y: int, ref: str, titre: str, detail: str) -> str:
	return (                                                                 # Étiquette lisible avec bord doré.
		f'<div style="position:absolute;left:{x}px;top:{y}px;max-width:255px;'
		f'padding:6px 10px;background:{FOND};border:1px solid {BORD_OR};border-radius:6px;'
		f'box-shadow:0 2px 8px rgba(0,0,0,0.6);line-height:1.3">'
		f'<div style="font-size:11px;font-weight:700;color:{VERT}">{ref}</div>'
		f'<div style="font-size:13px;font-weight:700;color:{OR}">{titre}</div>'
		f'<div style="font-size:11px;color:{TEXTE}">{detail}</div></div>'
	)


# Renvoie le bandeau supérieur rappelant le nom du plan et les règles d'Issouf.
def _bandeau(titre: str, regle: str) -> str:
	return (                                                                 # Bandeau en haut de l'écran 960 x 540.
		f'<div style="position:absolute;left:16px;right:16px;top:12px;'
		f'padding:7px 14px;background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;gap:12px">'
		f'<b style="font-size:15px;color:{OR}">{titre}</b>'
		f'<span style="font-size:12px;color:{TEXTE_PALE}">{regle}</span></div>'
	)


# Renvoie la barre du bas résumant les repères du lieu en légendes courtes.
def _barre_bas(elements: tuple) -> str:
	puces = "".join(                                                         # Construit une puce compacte par zone du relais.
		f'<div style="flex:1;background:{CASE};border:1px solid {BORD};border-radius:5px;padding:5px 8px">'
		f'<div style="font-size:10px;font-weight:700;color:{VERT}">{ref}</div>'
		f'<div style="font-size:12px;font-weight:700;color:{OR}">{nom}</div>'
		f'<div style="font-size:11px;color:{TEXTE_PALE}">{info}</div></div>'
		for ref, nom, info in elements
	)
	return (                                                                 # Barre fixe en bas de l'écran 960 x 540.
		f'<div style="position:absolute;left:16px;right:16px;bottom:12px;'
		f'display:flex;gap:8px">{puces}</div>'
	)


# Enveloppe une scène 960 x 540 dans le cadre responsive du site des choix.
def _cadre(ecran: str) -> str:
	return f'<div class="cadre"><div class="echelle">{ecran}</div></div>'   # Réduit l'écran 960 x 540 à la largeur du site.


# Assemble une scène 960 x 540 sur une vraie image du dossier relais_vieux_pont.
def _scene(image: str, superposition: str, contenu: str) -> str:
	fond_img = (                                                             # Vraie image du jeu étirée sur l'écran 960 x 540.
		f'<img src="images/relais_vieux_pont/{image}" alt="" '
		f'style="position:absolute;inset:0;width:960px;height:540px;object-fit:cover;image-rendering:pixelated">'
	)
	return f.ecran(fond_img + superposition + contenu, NOIR, voile=False)    # Renvoie l'écran complet sans voile parasite.


# Dessine le plan A : grande auberge de bois et pierre juste devant le vieux pont moussue.
def _plan_a() -> str:
	traces = (                                                               # Schéma léger du pont, de l'auberge et de la cour large.
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<rect x="285" y="135" width="215" height="120" rx="8" fill="rgba(218,184,103,0.16)" stroke="#f2cc73" stroke-width="2" stroke-dasharray="6 4"/>'
		'<rect x="430" y="295" width="150" height="82" rx="6" fill="rgba(158,232,140,0.16)" stroke="#9ee88c" stroke-width="2"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Bandeau supérieur du plan A.
		"A · Auberge devant le vieux pont de mousse",
		"Rues larges · Plantes et décor partout · Relais d'étape (1 carte ext. + 1 int.)",
	)
	etiquettes = (                                                           # Légendes courtes des zones du plan A.
		_etiquette(24, 72, "CH1 §7 · Auberge", "Auberge de Bertille", "Grande façade bois et pierre, odeur chaude de bouillon dès la porte.")
		+ _etiquette(640, 72, "CH1 §7 · Cour", "Cour large & mules", "Allée large pour attacher les mules (jour : Taro cueille des herbes, proposé par Claude).")
		+ _etiquette(34, 290, "CH1 §7 · Rive", "Herbes & rosée", "Goutte de rosée figée dans les herbes du bord de l'eau quand il pleut.")
		+ _etiquette(620, 290, "CH1 §7 · Pont", "Vieux pont de mousse", "Pont large devant l'entrée : rencontre et duel avec Jin à l'Acte I.")
	)
	barre = _barre_bas((                                                     # Résumé des points clés en pied d'image.
		("Plan A", "Auberge collée au pont", "Repère immédiat en arrivant"),
		("Règle Issouf", "Rues et cour larges", "Place pour mules et chariot"),
		("Règle Issouf", "Jamais vide", "Fleurs, buissons, flaques d'automne"),
		("Histoire", "Duel avec Jin", "Sur les planches du vieux pont"),
	))
	return _scene("pont_a.webp", traces, bandeau + etiquettes + barre)


# Dessine le plan B : pont de pierre moussue en avant, auberge en retrait et halte de Fenouil.
def _plan_b() -> str:
	traces = (                                                               # Schéma léger du pont en pierre et du chemin large.
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<path d="M 100 320 Q 340 275 515 270 T 860 220" fill="none" stroke="#f2cc73" stroke-width="3" stroke-dasharray="7 5"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Bandeau supérieur du plan B.
		"B · Pont de pierre moussue & esplanade d'auberge",
		"Rues larges · Plantes et décor partout · Visibilité claire pour le duel",
	)
	etiquettes = (                                                           # Légendes courtes des zones du plan B.
		_etiquette(24, 72, "CH1 §7 · Esplanade", "Auberge en retrait", "Grande auberge au nord de la place, éclairée de lanternes chaudes.")
		+ _etiquette(640, 72, "CH1 §7 · Vieille Route", "Halte de Fenouil", "Espace large pour le chariot de Fenouil et son corbeau Pipo (proposé par Claude).")
		+ _etiquette(34, 290, "CH1 §7 · Pont", "Arches & parapets", "Pont large en pierre moussue : idéal pour le duel d'amitié avec Jin.")
		+ _etiquette(620, 290, "CH1 §7 · Bord d'eau", "Pluie & flaques", "Pluie douce d'automne, flaques autour des sabots et herbes hautes.")
	)
	barre = _barre_bas((                                                     # Résumé des points clés en pied d'image.
		("Plan B", "Pont dégagé au centre", "Arches larges sur la rivière"),
		("Règle Issouf", "Chemin large", "Passage fluide sans goulet"),
		("Règle Issouf", "Décor dense", "Arbres d'automne, murets, roseaux"),
		("Histoire", "Bruit de rivière", "Sous les arches (proposé par Claude)"),
	))
	return _scene("pont_b.webp", traces, bandeau + etiquettes + barre)


# Dessine le plan C : deux rives animées jour/nuit, sentier vers les ruines en aval.
def _plan_c() -> str:
	halo = (                                                                 # Halo orangé doux sur l'auberge la nuit (proposé par Claude).
		'<div style="position:absolute;inset:0;'
		'background:radial-gradient(circle at 36% 42%, rgba(255,172,72,0.28) 0%, rgba(16,14,28,0.18) 60%)"></div>'
	)
	bandeau = _bandeau(                                                      # Bandeau supérieur du plan C.
		"C · Relais des deux rives (ambiance jour / nuit)",
		"Rues larges · Plantes et décor partout · Lumière douce la nuit (proposé par Claude)",
	)
	etiquettes = (                                                           # Légendes courtes des zones du plan C.
		_etiquette(24, 72, "CH1 §7 · Nuit", "Salle orange très douce", "La nuit, la grande salle brille d'une lueur chaude (proposé par Claude).")
		+ _etiquette(640, 72, "CH1 §7 · Rive est", "Jardin d'herbes de Taro", "Le jour, Taro cueille des herbes près du mur (proposé par Claude).")
		+ _etiquette(34, 290, "CH1 §7 · Pont", "Passage des voyageurs", "Rivière qui clapote sous le pont, mules attachées à l'entrée.")
		+ _etiquette(620, 290, "CH1 §16 · Aval", "Vers l'Autel Brisé du Gué", "Sentier fleuri en aval vers les ruines noyées de pierre blanche.")
	)
	barre = _barre_bas((                                                     # Résumé des points clés en pied d'image.
		("Plan C", "Deux rives reliées", "Auberge à l'ouest, route à l'est"),
		("Jour / Nuit", "Cycle vivant", "Herbes le jour, lueur orange la nuit"),
		("Règle Issouf", "Jamais vide", "Buissons, lanternes, bancs, tonneaux"),
		("Lien carte", "Aval de la rivière", "Sortie vers l'Autel Brisé du Gué"),
	))
	return _scene("pont_c.webp", halo, bandeau + etiquettes + barre)


# Construit le bloc commun montrant l'intérieur de l'auberge et les PNJ du chapitre 1 §4 et §7.
def _interieur_et_pnj() -> str:
	interieur = _cadre(_scene(                                               # Vraie capture de l'intérieur annotée avec les éléments de la bible.
		"interieur_auberge.webp",
		"",
		_bandeau(
			"Intérieur de l'auberge de Bertille (vraie capture du jeu)",
			"Refuge de paix · Grande table, cuisine, coin repos",
		)
		+ _etiquette(24, 72, "CH1 §7 · Comptoir", "Bertille & récompenses", "Soupe « un bol de plus » (25 p.), Bague de cuivre, Konoha (Acte II pour Sept).")
		+ _etiquette(355, 72, "CH1 §7 · Cheminée", "Crépitement & rires", "Cheminée chaude et rires chaleureux (proposé par Claude).")
		+ _etiquette(665, 72, "CH1 §7 · Cuisine", "Coin de Taro", "Marmites et odeur de bouillon pour les plats d'endurance.")
		+ _etiquette(24, 295, "CH1 §7 · Détail", "Le bol de soupe de plus", "Sur la grande table en bois, un bol fumant attend toujours un voyageur.")
		+ _etiquette(640, 295, "CH1 §7 · Repos", "Chambre calme de Sept", "Repos gratuit pour Sept entre l'Acte I et l'Acte II."),
	))

	fiches_pnj = (                                                           # Liste des PNJ tirés de ch1_personnages.md §4 et ch1_lieux.md §7.
		("pnj_bertille.png", "Bertille", "Tenancière · ch1_personnages §4", "Chaleureuse et solide (caractère et tic proposés par Claude). Offre repos à Sept, soupe, Bague de cuivre et Konoha."),
		("pnj_taro.png", "Taro « Poêle-Chaude »", "Apprenti cuisinier (proposé par Claude)", "Cuillère en bois derrière l'oreille. Quête des 3 champignons et repas d'endurance."),
		("pnj_jin.png", "Jin", "Rencontre & duel · ch1_lieux §7", "Rencontré sur le vieux pont à l'Acte I : duel puis naissance de l'amitié avec le héros."),
		("pnj_sept.png", "Sept", "Compagnon · ch1_lieux §7", "Se repose à l'auberge entre l'Acte I et l'Acte II ; reçoit Konoha, le bâton de sève."),
		("pnj_fenouil.png", "Fenouil", "Colporteur · ch1_personnages §4", "Baratineur au cœur tendre (caractère proposé par Claude). Vend potions et fausse dent de dragon."),
		("pnj_pipo.png", "Pipo", "Corbeau mascotte (proposé par Claude)", "Compagnon de Fenouil (« Pièce ? Pièce ! »). Échange boutons ou baies contre une petite gemme."),
	)
	cartes = "".join(                                                        # Fabrique une carte par personnage avec son vrai sprite LPC.
		f'<div style="display:flex;gap:10px;align-items:center;background:{CASE};border:1px solid {BORD};'
		f'border-radius:8px;padding:8px 10px">'
		f'<img src="images/relais_vieux_pont/{img}" alt="{nom}" loading="lazy" '
		f'style="width:56px;height:56px;object-fit:contain;image-rendering:pixelated;flex:none;background:#120f1a;border-radius:6px">'
		f'<div style="line-height:1.35">'
		f'<div style="font-size:14px;font-weight:700;color:{OR}">{nom}</div>'
		f'<div style="font-size:11px;font-weight:700;color:{AMBRE}">{role}</div>'
		f'<div style="font-size:12px;color:{TEXTE_PALE}">{desc}</div>'
		f'</div></div>'
		for img, nom, role, desc in fiches_pnj
	)
	return (                                                                 # Retourne l'intérieur puis la grille des PNJ.
		f'<p style="margin:14px 0 6px"><b>Intérieur de l\'auberge (commun aux 3 plans) :</b></p>'
		f'{interieur}'
		f'<p style="margin:14px 0 6px"><b>PNJ du Relais et de la Vieille Route (ch1_personnages.md §4 &amp; ch1_lieux.md §7) :</b></p>'
		f'<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:10px">{cartes}</div>'
	)


# Renvoie la page « Le Relais du Vieux Pont » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	libre = lambda *a: dict(p(*a), libre=True)                               # Permet d'afficher le plan, l'intérieur et les PNJ sans couper.
	commun = _interieur_et_pnj()                                             # Bloc partagé : intérieur de l'auberge et fiches des PNJ.
	return [{                                                                # Page unique avec les trois propositions A, B, C mélangeables.
		"id": "relais_vieux_pont",                                           # Identifiant unique demandé pour la page.
		"nom": "Le Relais du Vieux Pont",                                    # Nom court affiché dans le menu du site.
		"titre": "Le Relais du Vieux Pont",                                  # Grand titre affiché en haut de la page.
		"intro": (                                                           # Résumé des règles d'Issouf et du contenu de la bible (CH1 §7 et §4).
			"Règles d'Issouf respectées : cartes jamais vides (plantes, herbes et décor partout), rues et abords "
			"larges pour les mules et les chariots, et rappel de la règle des grandes villes en 2 ou 3 quartiers "
			"(ici, le Relais est une étape de route en 1 carte extérieure + 1 intérieur d'auberge). "
			"Les 3 plans A, B, C sont mélangeables ; tout ce qui vient de « proposé par Claude » dans la bible est signalé."
		),
		"choisir": [                                                         # Les trois propositions A, B, C avec légendes courtes.
			libre(
				"A",
				"Auberge collée au vieux pont de bois moussu",
				"Auberge juste devant le pont, large cour pour les mules et herbes à rosée au bord de l'eau.",
				_cadre(_plan_a()) + commun,
			),
			libre(
				"B",
				"Pont de pierre moussue & grande esplanade",
				"Pont dégagé au centre pour le duel avec Jin, auberge en retrait et place pour le chariot de Fenouil.",
				_cadre(_plan_b()) + commun,
			),
			libre(
				"C",
				"Relais des deux rives (cycle jour / nuit)",
				"Rivière en travers, jardin d'herbes de Taro le jour, lumière orange douce la nuit (proposé par Claude).",
				_cadre(_plan_c()) + commun,
			),
		],
	}]
