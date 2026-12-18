# choix_route_pierrelune_1812.py : maquettes du 18/12 pour « La Route de Pierrelune » (propositions A, B, C mélangeables).

import fabriquer_choix as f                                                  # Couleurs et gabarits communs du site des choix.
from PIL import Image, ImageEnhance                                        # Outils d'image pour assembler les vrais sprites du jeu.

NOIR = "#120f1a"                                                             # Fond opaque des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond sombre semi-transparent pour lire les légendes.
BORD_OR = "#dab867"                                                          # Bord doré des encadrés principaux.
OR = "#f2cc73"                                                               # Or vif des titres et des repères.
CASE = "#1c1726"                                                             # Fond d'une pastille de légende.
BORD = "#3d3350"                                                             # Bord discret d'une pastille.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
VERT = "#9ee88c"                                                             # Vert des repères de nature et récoltes.
CLAUDE = "#9ecbff"                                                           # Bleu clair pour signaler tout ce qui est « proposé par Claude ».

DOSSIER = f.IMAGES / "route_pierrelune"                                      # Dossier des images générées pour cette page.


# Redimensionne un sprite du jeu à la hauteur voulue en gardant les pixels nets.
def _sprite(chemin, hauteur: int) -> Image.Image:
	img = Image.open(chemin).convert("RGBA")                                 # Ouvre le sprite source avec transparence.
	boite = img.getbbox()                                                    # Cherche les bords utiles autour du personnage.
	if boite:                                                                # Recadre si des marges transparentes existent.
		img = img.crop(boite)                                                # Supprime le vide inutile autour du sprite.
	largeur = max(1, round(img.width * hauteur / img.height))                # Calcule la largeur proportionnelle exacte.
	return img.resize((largeur, hauteur), Image.NEAREST)                     # Agrandit ou réduit sans flouter les pixels.


# Fabrique les 3 images de maquette à partir des vrais décors et sprites du jeu.
def images() -> None:
	DOSSIER.mkdir(parents=True, exist_ok=True)                               # Crée le dossier de sortie si absent.
	base_lune = f.IMAGES / "forets" / "foret_ch1_pierrelune.png"             # Fond Pierrelune déjà préparé avec les vrais arbres roux.
	base_secours = f.RACINE / "captures" / "forets" / "foret_murmures.png"   # Capture forêt du jeu en secours si besoin.
	source = base_lune if base_lune.exists() else base_secours               # Choisit la meilleure image de base disponible.
	fond = Image.open(source).convert("RGBA").resize((960, 540), Image.NEAREST)   # Aligne la scène à la taille d'écran 960 x 540.
	heros = _sprite(f.IMAGES / "heros_droite.png", 52)                       # Vrai sprite du héros tourné vers la droite.
	sept = _sprite(f.RACINE / "outils" / "choix_personnages" / "sept_AB1.png", 50)   # Vrai sprite de Sept (allure AB1 choisie).
	gobelin = _sprite(f.IMAGES / "gobelin.png", 50)                          # Vrai sprite de gobelin du jeu.
	herbes = Image.open(f.LPC / "nature" / "fleurs_plantes_champignons" / "herbes_hautes_odyssey.png").convert("RGBA")   # Planche d'herbes du jeu.
	touffe = herbes.crop((0, 0, 24, 24)).resize((40, 40), Image.NEAREST)     # Découpe une touffe d'herbe haute bien nette.
	reglages = (                                                             # Paramètres des 3 variantes A, B, C à assembler.
		("A", 1.05, ((190, 315), (260, 305)), ((590, 240), (650, 255)), ((130, 355), (340, 370), (760, 330))),
		("B", 0.92, ((210, 325), (275, 318)), ((520, 255), (610, 225)), ((150, 280), (410, 360), (790, 275))),
		("C", 1.00, ((160, 300), (225, 295)), ((630, 215), (710, 240)), ((120, 250), (460, 345), (820, 310))),
	)
	for lettre, lumiere, (pos_h, pos_s), gobelins, touffes in reglages:      # Construit une image dédiée par proposition.
		scene = ImageEnhance.Brightness(fond.convert("RGB")).enhance(lumiere).convert("RGBA")   # Ajuste légèrement l'ambiance lumineuse.
		for gx, gy in touffes:                                               # Sème des touffes d'herbe pour ne jamais laisser de vide.
			scene.alpha_composite(touffe, (gx, gy))                          # Pose l'herbe de montagne sur les bords du chemin.
		scene.alpha_composite(heros, pos_h)                                  # Place le héros en progression sur la route.
		scene.alpha_composite(sept, pos_s)                                   # Place Sept à mi-pente avant l'embuscade.
		for gx, gy in gobelins:                                              # Place les gobelins de l'embuscade de Gorn.
			scene.alpha_composite(gobelin, (gx, gy))                         # Pose chaque gobelin sur le relief.
		scene.convert("RGB").save(DOSSIER / f"plan_{lettre}.png")            # Enregistre l'image finale de la maquette.


# Renvoie une pastille de légende courte placée sur la maquette.
def _etiquette(x: int, y: int, repere: str, titre: str, detail: str, par_claude: bool = False) -> str:
	couleur_repere = CLAUDE if par_claude else VERT                          # Met en bleu tout ce qui est « proposé par Claude ».
	mention = f"{repere} · proposé par Claude" if par_claude else repere     # Ajoute la mention explicite demandée par Issouf.
	return (                                                                 # Étiquette compacte lisible sur l'image 960 x 540.
		f'<div style="position:absolute;left:{x}px;top:{y}px;max-width:265px;'
		f'padding:6px 10px;background:{FOND};border:1px solid {BORD_OR};border-radius:6px;'
		f'box-shadow:0 2px 8px rgba(0,0,0,0.65);line-height:1.3">'
		f'<div style="font-size:10px;font-weight:700;color:{couleur_repere}">{mention}</div>'
		f'<div style="font-size:13px;font-weight:700;color:{OR}">{titre}</div>'
		f'<div style="font-size:11px;color:{TEXTE}">{detail}</div></div>'
	)


# Renvoie le bandeau supérieur rappelant le lieu de la bible et les règles d'Issouf.
def _bandeau(titre: str, regle: str) -> str:
	return (                                                                 # Bandeau fixe en haut de la scène 960 x 540.
		f'<div style="position:absolute;left:16px;right:16px;top:12px;'
		f'padding:7px 14px;background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;gap:12px">'
		f'<b style="font-size:15px;color:{OR}">{titre}</b>'
		f'<span style="font-size:11px;color:{TEXTE_PALE}">{regle}</span></div>'
	)


# Renvoie la barre du bas résumant les 5 repères de la Route de Pierrelune.
def _barre_bas(elements: tuple) -> str:
	puces = "".join(                                                         # Construit une puce compacte par repère de carte.
		f'<div style="flex:1;background:{CASE};border:1px solid {BORD};border-radius:5px;padding:5px 8px">'
		f'<div style="font-size:10px;font-weight:700;color:{CLAUDE if claude else VERT}">'
		f'{"proposé par Claude" if claude else ref}</div>'
		f'<div style="font-size:12px;font-weight:700;color:{OR}">{nom}</div>'
		f'<div style="font-size:11px;color:{TEXTE_PALE}">{info}</div></div>'
		for ref, nom, info, claude in elements
	)
	return (                                                                 # Barre fixe en pied de maquette 960 x 540.
		f'<div style="position:absolute;left:16px;right:16px;bottom:12px;'
		f'display:flex;gap:8px">{puces}</div>'
	)


# Assemble le fond réel du jeu avec un tracé SVG léger et les légendes.
def _scene(image: str, superposition: str, contenu: str) -> str:
	fond_img = (                                                             # Vraie image du jeu assemblée dans images().
		f'<img src="images/route_pierrelune/{image}" alt="" '
		f'style="position:absolute;inset:0;width:960px;height:540px;object-fit:cover;image-rendering:pixelated">'
	)
	return f.ecran(fond_img + superposition + contenu, NOIR, voile=False)    # Renvoie l'écran 960 x 540 sans voile gris.


# Proposition A : lacets larges et dégagés avec vue sur le Val d'Aube.
def _maquette_a() -> str:
	traces = (                                                               # Tracé des lacets larges et du sentier secret à droite.
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<path d="M 110 420 Q 290 360 440 315 T 730 220" fill="none" stroke="#f2cc73" stroke-width="4" stroke-dasharray="10 6"/>'
		'<path d="M 620 260 Q 740 285 880 310" fill="none" stroke="#9ecbff" stroke-width="3" stroke-dasharray="6 5"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Titre et rappel des règles de lisibilité.
		"A · Lacets larges & vue sur le Val d'Aube",
		"Chemins larges · Plantes et rochers partout (jamais vide)",
	)
	etiquettes = (                                                           # Légendes courtes avec mention « proposé par Claude ».
		_etiquette(22, 68, "Bible §8 · Ambiance", "Traces de matériel militaire", "Premières caisses sombres près d'un virage caillouteux.", par_claude=True)
		+ _etiquette(340, 70, "Bible §8 · Jour / Nuit", "Vue sur le Val d'Aube", "Le jour : vue large sur la vallée. La nuit : étoiles nettes et froid vif.", par_claude=True)
		+ _etiquette(650, 68, "Bible §8 · Histoire", "Embuscade de Gorn", "Gorn et ses gobelins ; butin : Carreaux et pièces d'armure suspects.")
		+ _etiquette(26, 232, "Bible §8 · Détail clé", "Frisson de Sept à mi-pente", "Sept s'arrête et pose la main sur sa poitrine avant l'embuscade.")
		+ _etiquette(640, 290, "Bible §8 · Secret", "Sentier discret à droite", "Mène vers La Source Chaude des Hauts entre rochers et arbres roux.", par_claude=True)
	)
	barre = _barre_bas((                                                     # Résumé en pied de carte.
		("Bible §8", "Chemin large", "Lacets de cailloux de 3-4 cases", False),
		("Bible §8", "Décor dense", "Arbres roux, rochers, herbes partout", False),
		("Claude", "Récoltes", "Fer du Val, Pierrelune, herbes", True),
		("Claude", "Sons", "Vent, percussions légères, écho", True),
		("Bible §8", "Météo", "Vent vif, feuilles rousses, brume", False),
	))
	return _scene("plan_A.png", traces, bandeau + etiquettes + barre)


# Proposition B : col rocheux en paliers avec embuscade optionnelle de Kuroba.
def _maquette_b() -> str:
	traces = (                                                               # Voile de brume matinale et paliers de montée.
		'<div style="position:absolute;left:0;right:0;bottom:82px;height:80px;'
		'background:linear-gradient(180deg, rgba(210,220,235,0) 0%, rgba(210,220,235,0.25) 100%)"></div>'
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<path d="M 120 400 L 360 340 L 420 265 L 710 215" fill="none" stroke="#dab867" stroke-width="3" stroke-dasharray="8 6"/>'
		'<circle cx="770" cy="185" r="36" fill="none" stroke="#9ecbff" stroke-width="2" stroke-dasharray="5 4"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Titre et rappel des règles.
		"B · Col rocheux en paliers & embuscade de Kuroba",
		"Paliers larges pour combattre · Aucune zone nue",
	)
	etiquettes = (                                                           # Légendes courtes avec mention « proposé par Claude ».
		_etiquette(22, 68, "Bible §8 · Histoire", "Barrage de Gorn & gobelins", "Combat sérieux sur un palier large bordé de rochers et d'arbres roux.")
		+ _etiquette(336, 70, "Bible §8 · Récoltes", "Minerai & herbes de montagne", "Minerai de fer du Val, Pierre brute de Pierrelune et herbes.", par_claude=True)
		+ _etiquette(646, 68, "Bible §8 · Optionnel", "Kuroba « le Monocle »", "Embuscade optionnelle dans un renfoncement (il s'enfuit si vaincu).", par_claude=True)
		+ _etiquette(30, 224, "Bible §8 · Détail clé", "Alerte de Sept", "Sept ressent les frissons de l'éther juste avant chaque embuscade.")
		+ _etiquette(642, 286, "Bible §8 · Ambiance", "Brume & matériel suspect", "Brume matinale dans les virages et caisses militaires sombres.", par_claude=True)
	)
	barre = _barre_bas((                                                     # Résumé en pied de carte.
		("Bible §8", "Paliers larges", "Espace de combat lisible", False),
		("Claude", "Kuroba", "Embuscade optionnelle à l'écart", True),
		("Claude", "Source Chaude", "Sentier discret sur la droite", True),
		("Bible §8", "Décor plein", "Rochers, feuilles rousses, herbes", False),
		("Claude", "Jour / Nuit", "Vallée le jour, froid étoilé la nuit", True),
	))
	return _scene("plan_B.png", traces, bandeau + etiquettes + barre)


# Proposition C : route en 2 cartes reliées (Bas des Lacets + Col du Camp) pour garder de l'air et du décor partout.
def _maquette_c() -> str:
	separation = (                                                           # Ligne de séparation montrant les 2 cartes reliées.
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<line x1="480" y1="60" x2="480" y2="455" stroke="#dab867" stroke-width="3" stroke-dasharray="10 6"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Titre et rappel du découpage en 2 cartes.
		"C · Deux cartes reliées : Bas des Lacets + Col du Camp",
		"Découpage en cartes (comme les quartiers) · Chemins larges et denses",
	)
	etiquettes = (                                                           # Légendes des deux cartes et mentions « proposé par Claude ».
		_etiquette(22, 68, "Carte 1 · Bas des Lacets", "Montée boisée & indices", "Arbres roux serrés, herbes partout et traces militaires sombres.", par_claude=True)
		+ _etiquette(22, 224, "Carte 1 · Détail clé", "Pressentiment de Sept", "Sept s'arrête à mi-pente avant l'entrée vers le col.")
		+ _etiquette(504, 68, "Carte 2 · Col du Camp", "Embuscade de Gorn + Kuroba", "Gorn au centre ; Kuroba « le Monocle » sur un replat optionnel.", par_claude=True)
		+ _etiquette(504, 224, "Carte 2 · Secret & Récoltes", "Source Chaude & minerais", "Sentier discret à droite + Fer du Val et Pierre brute de Pierrelune.", par_claude=True)
		+ _etiquette(260, 344, "Règle d'Issouf", "Passage large entre 2 cartes", "Rues/chemins larges, zéro vide, transition fluide vers les hauteurs.")
	)
	barre = _barre_bas((                                                     # Résumé en pied de carte.
		("Règle", "2 cartes", "Bas des Lacets + Col du Camp", False),
		("Bible §8", "Chemins larges", "Circulation et combats aisés", False),
		("Bible §8", "Décor partout", "Plantes, rochers, arbres roux", False),
		("Claude", "Secrets & buts", "Kuroba + Source Chaude à droite", True),
		("Claude", "Sons & météo", "Vent sifflant, brume, feuilles rousses", True),
	))
	return _scene("plan_C.png", separation, bandeau + etiquettes + barre)


# Enveloppe une scène 960 x 540 dans le cadre responsive du site des choix.
def _cadre(ecran: str) -> str:
	return f'<div class="cadre"><div class="echelle">{ecran}</div></div>'   # Réduit l'écran 960 x 540 à la largeur du site.


# Renvoie la page « La Route de Pierrelune » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C mélangeables.
		"id": "route_pierrelune",                                            # Clé unique demandée pour la page.
		"nom": "La Route de Pierrelune",                                     # Nom court dans le menu du site.
		"titre": "La Route de Pierrelune (Acte II)",                         # Grand titre affiché en haut de la page.
		"intro": (                                                           # Rappel de la bible §8, des règles d'Issouf et du marquage Claude.
			"D'après bible/ch1_lieux.md (§8 Route de Pierrelune) : chemin de cailloux en lacets vers les hauteurs, "
			"arbres roux, vent vif, embuscade de Gorn (Carreaux et pièces d'armure suspects) et signe de Sept avant le danger. "
			"Règles d'Issouf appliquées : chemins larges, cartes jamais vides (plantes et décor partout), et option en 2 cartes "
			"sur le modèle des quartiers de grandes villes. Tout ce qui est « proposé par Claude » dans la bible est indiqué en bleu "
			"(traces militaires, Kuroba « le Monocle », récoltes, sentier vers La Source Chaude des Hauts, sons, jour/nuit). "
			"Tu peux mélanger les idées de A, B et C."
		),
		"choisir": [                                                         # Les trois propositions A, B, C mélangeables.
			p(
				"A",
				"Lacets larges et dégagés avec vue sur le Val d'Aube",
				"Ce qui est bien : chemin très lisible, vue dégagée le jour sur la vallée (proposé par Claude) "
				"et bifurcation claire à droite vers La Source Chaude des Hauts (proposé par Claude). "
				"Ce qui est moins bien : sensation de col moins étouffante.",
				_cadre(_maquette_a()),
			),
			p(
				"B",
				"Col rocheux en paliers et embuscade optionnelle de Kuroba",
				"Ce qui est bien : met en valeur le combat contre Gorn, l'embuscade optionnelle de Kuroba « le Monocle » "
				"(proposé par Claude), la brume dans les virages et les récoltes de montagne (proposé par Claude). "
				"Ce qui est moins bien : plus chargé si le joueur enchaîne tout sur une seule carte.",
				_cadre(_maquette_b()),
			),
			p(
				"C",
				"Route en deux cartes reliées (Bas des Lacets + Col du Camp)",
				"Ce qui est bien : applique la règle des 2-3 cartes pour garder des chemins larges, un décor plein partout "
				"et bien séparer le pressentiment de Sept de l'embuscade de Gorn. "
				"Ce qui est moins bien : ajoute un changement de carte à mi-parcours.",
				_cadre(_maquette_c()),
			),
		],
	}]
