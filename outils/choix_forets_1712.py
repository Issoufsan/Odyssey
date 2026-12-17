# choix_forets_1712.py : maquettes du 17/12 pour « Forêts denses du chapitre 1 » (propositions A, B, C).

import fabriquer_choix as f                                                  # Couleurs et gabarits communs du site des choix.

NOIR = "#120f1a"                                                             # Fond opaque des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond sombre semi-transparent pour lire les légendes.
BORD_OR = "#dab867"                                                          # Bord doré des encadrés principaux.
OR = "#f2cc73"                                                               # Or vif des titres et des repères CH1 / H1.
CASE = "#1c1726"                                                             # Fond d'une pastille de légende.
BORD = "#3d3350"                                                             # Bord discret d'une pastille.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
VERT = "#9ee88c"                                                             # Vert des repères de nature et sous-bois.


# Renvoie une pastille de légende CH1 / H1 placée sur la maquette de forêt.
def _etiquette(x: int, y: int, ref: str, titre: str, detail: str) -> str:
	return (                                                                 # Étiquette lisible posée sur un élément précis du décor.
		f'<div style="position:absolute;left:{x}px;top:{y}px;max-width:255px;'
		f'padding:6px 10px;background:{FOND};border:1px solid {BORD_OR};border-radius:6px;'
		f'box-shadow:0 2px 8px rgba(0,0,0,0.6);line-height:1.3">'
		f'<div style="font-size:11px;font-weight:700;color:{VERT}">{ref}</div>'
		f'<div style="font-size:13px;font-weight:700;color:{OR}">{titre}</div>'
		f'<div style="font-size:11px;color:{TEXTE}">{detail}</div></div>'
	)


# Renvoie le bandeau supérieur rappelant le nom du lieu et la règle d'implantation.
def _bandeau(titre: str, regle: str) -> str:
	return (                                                                 # Bandeau en haut de la scène 960 x 540.
		f'<div style="position:absolute;left:16px;right:16px;top:12px;'
		f'padding:7px 14px;background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;gap:12px">'
		f'<b style="font-size:15px;color:{OR}">{titre}</b>'
		f'<span style="font-size:12px;color:{TEXTE_PALE}">{regle}</span></div>'
	)


# Renvoie la barre du bas résumant les 5 éléments de densité (arbres, sentiers, clairières, sous-bois, lumière).
def _barre_bas(elements: tuple) -> str:
	puces = "".join(                                                         # Construit une puce compacte par élément de densité.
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


# Assemble le fond de vraie forêt LPC du projet avec les effets de lumière et les légendes.
def _scene_foret(image: str, superposition: str, contenu: str) -> str:
	fond_img = (                                                             # Vraie image de forêt du CH1 étirée sur toute la carte.
		f'<img src="images/forets/{image}" alt="" '
		f'style="position:absolute;inset:0;width:960px;height:540px;object-fit:cover;image-rendering:pixelated">'
	)
	return f.ecran(fond_img + superposition + contenu, NOIR, voile=False)    # Renvoie l'écran complet sans voile parasite.


# Dessine la proposition A : forêt claire à percées de soleil et clairière secrète (style Valcreux).
def _maquette_a() -> str:
	lumiere = (                                                              # Rayons de soleil obliques et contour ombré des sous-bois.
		'<div style="position:absolute;inset:0;'
		'background:radial-gradient(circle at 48% 42%, rgba(255,232,140,0.22) 0%, rgba(18,28,14,0.38) 78%)"></div>'
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<polygon points="180,0 320,0 470,420 290,420" fill="rgba(255,235,150,0.16)"/>'
		'<polygon points="510,0 640,0 780,420 620,420" fill="rgba(255,235,150,0.14)"/>'
		'<ellipse cx="475" cy="245" rx="125" ry="62" fill="none" stroke="#f2cc73" stroke-width="2" stroke-dasharray="6 5"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Rappel du lieu CH1 et du lien à gauche de chez Aldren.
		"A · Lisière lumineuse & clairières (Forêt de Valcreux)",
		"Carte à gauche de chez Maître Aldren · Toute la taille possible",
	)
	etiquettes = (                                                           # Légendes CH1 / H1 posées sur les 5 composantes de densité.
		_etiquette(24, 70, "CH1 · H1 §2.4", "Arbres serrés (2-3 rangs)", "Grands chênes en bordure pour bloquer la vue hors sentier.")
		+ _etiquette(355, 195, "CH1 · H1 §3.15", "Clairière des Lucioles", "Trouée d'herbe tendre au nord, cachée derrière un fourré.")
		+ _etiquette(670, 74, "CH1 · H1 §2.4", "Lumière en rayons", "Percées dorées le jour, lueur de lucioles près des ruisseaux la nuit.")
		+ _etiquette(36, 295, "CH1 · H1 §2.4", "Sentier étroit & panneau", "Chemin de 2 cases depuis Valcreux, panneau réparé par Corin.")
		+ _etiquette(640, 292, "CH1 · H1 §2.4", "Sous-bois & récoltes", "Fougères, herbes médicinales, racine luminescente et tronc creux.")
	)
	barre = _barre_bas((                                                     # Synthèse des 5 éléments de densité en pied d'image.
		("CH1 · H1 §2.4", "Arbres serrés", "Chênes en lisière continue"),
		("CH1 · H1 §2.4", "Sentiers étroits", "2 cases + panneau de Corin"),
		("CH1 · H1 §3.15", "Clairières", "Clairière des Lucioles au nord"),
		("CH1 · H1 §2.4", "Sous-bois", "Fougères, herbes, tronc creux"),
		("CH1 · H1 §2.4", "Lumière", "Rayons dorés sur les trouées"),
	))
	return _scene_foret("foret_ch1_valcreux.png", lumiere, bandeau + etiquettes + barre)


# Dessine la proposition B : couvert sombre à double haie de sapins et goulets (style Vieille Route).
def _maquette_b() -> str:
	couvert = (                                                              # Voile vert profond sur les bords pour simuler une voûte fermée.
		'<div style="position:absolute;inset:0;'
		'background:linear-gradient(90deg, rgba(8,18,10,0.58) 0%, rgba(8,18,10,0.12) 32%, rgba(8,18,10,0.12) 68%, rgba(8,18,10,0.58) 100%)"></div>'
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<path d="M 110 380 Q 340 280 480 250 T 850 165" fill="none" stroke="#dab867" stroke-width="3" stroke-dasharray="8 6"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Rappel du lieu CH1 Acte I et de la densité par couvert fermé.
		"B · Couvert sombre & goulets sinueux (Vieille Route)",
		"Forêt dense réutilisable CH1 · Toute la carte exploitée",
	)
	etiquettes = (                                                           # Légendes CH1 / H1 des 5 composantes de densité.
		_etiquette(24, 70, "CH1 · H1 §2.6", "Double haie de sapins", "Troncs serrés en quinconce et ronces qui ferment les côtés.")
		+ _etiquette(345, 72, "CH1 · H1 §2.6", "Lumière filtrée", "Voûte sombre au-dessus des bords, éclaircie nette sur la piste.")
		+ _etiquette(668, 74, "CH1 · H1 §2.6", "Sous-bois épais", "Ronces, muret écroulé (coffre caché) et souches moussues.")
		+ _etiquette(34, 286, "CH1 · H1 §2.6", "Sentier sinueux étroit", "Ruban de terre battue à virages courts cachant les embuscades.")
		+ _etiquette(632, 288, "CH1 · H1 §2.6", "Clairière d'embuscade", "Poche élargie pour le barrage de Gorn ou le chariot de Fenouil.")
	)
	barre = _barre_bas((                                                     # Synthèse des 5 éléments de densité en pied d'image.
		("CH1 · H1 §2.6", "Arbres serrés", "Sapins en quinconce + ronces"),
		("CH1 · H1 §2.6", "Sentiers étroits", "Virages courts et goulets"),
		("CH1 · H1 §2.6", "Clairières", "Poches d'embuscade / halte"),
		("CH1 · H1 §2.6", "Sous-bois", "Haies de ronces, muret écroulé"),
		("CH1 · H1 §2.6", "Lumière", "Contraste ombre / piste claire"),
	))
	return _scene_foret("foret_ch1_route.png", couvert, bandeau + etiquettes + barre)


# Dessine la proposition C : sous-bois d'automne étagé, brume et clairière fortifiée (style Pierrelune / Gorn).
def _maquette_c() -> str:
	ambiance = (                                                             # Brume froide en bordure et halo chaud autour du camp central.
		'<div style="position:absolute;inset:0;'
		'background:radial-gradient(circle at 52% 48%, rgba(255,168,76,0.22) 0%, rgba(22,16,28,0.42) 82%)"></div>'
		'<div style="position:absolute;left:0;right:0;bottom:82px;height:75px;'
		'background:linear-gradient(180deg, rgba(220,225,235,0) 0%, rgba(210,218,228,0.24) 100%)"></div>'
	)
	bandeau = _bandeau(                                                      # Rappel du lieu CH1 Actes II-III et du mélange possible.
		"C · Sous-bois d'automne, brume & clairière fortifiée (Pierrelune / Gorn)",
		"Relie les zones boisées CH1 · Taille maximale de carte",
	)
	etiquettes = (                                                           # Légendes CH1 / H1 des 5 composantes de densité.
		_etiquette(24, 70, "CH1 · H1 §2.8", "Arbres roux en paliers", "Feuillages d'automne serrés contre les parois rocheuses.")
		+ _etiquette(352, 72, "CH1 · H1 §3.13", "Clairière fortifiée", "Zone centrale dégagée pour palissades, tentes et feu de Gorn.")
		+ _etiquette(670, 74, "CH1 · H1 §2.8", "Lumière rasante & feu", "Brume matinale dans les virages et halo orangé près du camp.")
		+ _etiquette(34, 286, "CH1 · H1 §2.8", "Sentier en lacets", "Passage resserré entre rochers, racines et caisses suspectes.")
		+ _etiquette(635, 288, "CH1 · H1 §2.8-3.13", "Sous-bois & butin", "Fougères rousses, minerai du Val et matériel militaire caché.")
	)
	barre = _barre_bas((                                                     # Synthèse des 5 éléments de densité en pied d'image.
		("CH1 · H1 §2.8", "Arbres serrés", "Feuilles rousses + rochers"),
		("CH1 · H1 §2.8", "Sentiers étroits", "Lacets caillouteux étroits"),
		("CH1 · H1 §3.13", "Clairières", "Camp fortifié / source chaude"),
		("CH1 · H1 §2.8", "Sous-bois", "Fougères rousses, minerai, caisses"),
		("CH1 · H1 §3.13", "Lumière", "Brume basse + lueur de feu"),
	))
	return _scene_foret("foret_ch1_pierrelune.png", ambiance, bandeau + etiquettes + barre)


# Enveloppe une scène 960 x 540 dans le cadre responsive du site des choix.
def _cadre(ecran: str) -> str:
	return f'<div class="cadre"><div class="echelle">{ecran}</div></div>'   # Réduit l'écran 960 x 540 à la largeur du site.


# Renvoie la page « Forêts denses du chapitre 1 » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C mélangeables.
		"id": "forets_denses",                                               # Clé unique demandée pour la page.
		"nom": "Forêts denses du chapitre 1",                                # Nom court dans le menu du site.
		"titre": "Forêts denses du chapitre 1",                              # Grand titre affiché en haut de la page.
		"intro": (                                                           # Rappel des choix déjà validés et de la légende CH1 / H1.
			"Choix déjà validés à respecter : les 3 forêts du CH1 (Forêt de Valcreux, Vieille Route, "
			"Pierrelune et camp de Gorn) sont réutilisables ; la forêt du début est à gauche de la maison "
			"de Maître Aldren dans une autre carte ; chaque carte utilise toute la taille possible. "
			"Voici 3 façons (mélangeables) de rendre une forêt dense avec zones et objets. "
			"Légende : CH1 = Chapitre 1, H1 = référence de l'histoire dans bible/ch1_lieux.md."
		),
		"choisir": [                                                         # Les trois propositions A, B, C.
			p(
				"A",
				"Lisière lumineuse et clairières percées de soleil (style Valcreux)",
				"Ce qui est bien : lisible dès le Prologue à gauche de chez Aldren, met en valeur les herbes, "
				"les panneaux de Corin et la Clairière des Lucioles. "
				"Ce qui est moins bien : sensation moins étouffante que des bois profonds.",
				_cadre(_maquette_a()),
			),
			p(
				"B",
				"Couvert sombre à double haie de sapins et sentier sinueux (style Vieille Route)",
				"Ce qui est bien : vraie sensation de forêt épaisse qui cache les embuscades de Gorn et "
				"guide le joueur sur toute la carte. "
				"Ce qui est moins bien : demande plus de contraste au sol pour garder le chemin bien lisible.",
				_cadre(_maquette_b()),
			),
			p(
				"C",
				"Sous-bois d'automne étagé, brume basse et clairière fortifiée (style Pierrelune / Gorn)",
				"Ce qui est bien : marie relief, lacets étroits, brume et zones de combat ou de halte "
				"pour les Actes II et III. "
				"Ce qui est moins bien : plus chargée visuellement si on met trop d'objets au même endroit.",
				_cadre(_maquette_c()),
			),
		],
	}]
