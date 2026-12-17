# choix_assis_1712.py : maquettes du 17/12 pour « Le héros s'assoit » (propositions A, B, C).

import fabriquer_choix as f                                                  # Couleurs et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "heros_assis"                                      # Dossier cible des images copiées pour cette page.
CAPTURE_DEHORS = f.RACINE / "captures" / "jour_village_essai_sortie_VersCompagnons.png"   # Vraie capture extérieure du jeu.
CAPTURE_AUBERGE = f.RACINE / "captures" / "interieur_auberge.png"            # Vraie capture d'auberge avec bancs et chaises.
DOSSIER_HEROS_ASSIS = f.LPC / "personnages" / "hero1" / "standard" / "sit"   # Planches LPC du héros assis.
DOSSIER_LYSA_ASSISE = f.LPC / "personnages" / "pnj" / "lysa" / "standard" / "sit"   # Planches LPC de Lysa assise.

NOIR = "#120f1a"                                                             # Fond opaque des fenêtres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.96)"                                              # Fond légèrement transparent (StyleMenu.FOND).
VOILE = "rgba(10, 7, 16, 0.52)"                                              # Voile sombre léger posé sur le décor du jeu.
BORD_OR = "#dab867"                                                          # Bord doré d'une fenêtre (StyleMenu.BORD_OR).
OR = "#f2cc73"                                                               # Or vif des titres et du choix actif (StyleMenu.OR_VIF).
CASE = "#1c1726"                                                             # Fond d'une case ou d'un bouton (StyleMenu.CASE).
CASE_VIVE = "#251d33"                                                        # Fond d'une case sélectionnée (StyleMenu.CASE_VIVE).
BORD = "#3d3350"                                                             # Bord discret d'une case (StyleMenu.BORD).
TEXTE = "#ebe6d9"                                                            # Texte principal (StyleMenu.TEXTE).
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire (StyleMenu.TEXTE_PALE).


# Copie les captures du jeu et découpe les vrais sprites assis du héros et de Lysa dans images/heros_assis/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	if CAPTURE_DEHORS.exists():                                              # Vérifie que la capture extérieure existe.
		(DOSSIER_DEST / "fond_dehors.png").write_bytes(CAPTURE_DEHORS.read_bytes())   # Copie le fond extérieur.
	if CAPTURE_AUBERGE.exists():                                             # Vérifie que la capture de l'auberge existe.
		(DOSSIER_DEST / "fond_auberge.png").write_bytes(CAPTURE_AUBERGE.read_bytes())   # Copie le fond intérieur.
	if DOSSIER_HEROS_ASSIS.exists():                                         # Vérifie les calques LPC du héros assis.
		f.sprite_dossier(DOSSIER_HEROS_ASSIS, DOSSIER_DEST / "heros_assis_face.png", rangee=2, taille=128)   # Héros assis de face.
	if DOSSIER_LYSA_ASSISE.exists():                                         # Vérifie les calques LPC de Lysa assise.
		f.sprite_dossier(DOSSIER_LYSA_ASSISE, DOSSIER_DEST / "lysa_assise_face.png", rangee=2, taille=128)   # Lysa assise de face.


# Renvoie un écran 960 x 540 avec une vraie capture du jeu en fond et un voile sombre.
def _decor(nom_fond: str, contenu: str) -> str:
	fond_img = (                                                             # Vraie capture du jeu étirée dans le cadre 960 x 540.
		f'<img src="images/heros_assis/{nom_fond}" alt="Décor du jeu" '
		'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;image-rendering:pixelated">'
	)
	voile = f'<div style="position:absolute;inset:0;background:{VOILE}"></div>'   # Voile sombre pour lire les cadres.
	return f.ecran(fond_img + voile + contenu, NOIR, voile=False)          # Assemble l'écran sans double voile.


# Renvoie un bandeau d'indication en haut à gauche de l'écran.
def _bandeau(texte: str) -> str:
	return (                                                                 # Bandeau discret aux couleurs de StyleMenu.
		f'<div style="position:absolute;left:22px;top:16px;padding:7px 13px;'
		f'background:{FOND};border:1px solid {BORD};border-radius:6px;'
		f'font-size:13px;color:{TEXTE_PALE}">{texte}</div>'
	)


# Renvoie le duo héros + Lysa assis côte à côte à la position demandée.
def _duo_assis(gauche: int, haut: int, taille: int = 92) -> str:
	heros = (                                                                # Vrai sprite LPC du héros assis.
		f'<img src="images/heros_assis/heros_assis_face.png" alt="Héros assis" '
		f'style="width:{taille}px;height:{taille}px;image-rendering:pixelated">'
	)
	lysa = (                                                                 # Vrai sprite LPC de Lysa assise à côté.
		f'<img src="images/heros_assis/lysa_assise_face.png" alt="Lysa assise" '
		f'style="width:{taille}px;height:{taille}px;image-rendering:pixelated">'
	)
	return (                                                                 # Conteneur qui place les deux personnages ensemble.
		f'<div style="position:absolute;left:{gauche}px;top:{haut}px;display:flex;align-items:flex-end;gap:6px">'
		f'{heros}{lysa}</div>'
	)


# Renvoie un petit badge de touche flottant (ex. Ctrl ou E) au-dessus d'un personnage ou d'un siège.
def _badge_touche(gauche: int, haut: int, texte: str) -> str:
	return (                                                                 # Étiquette dorée lisible sur le décor.
		f'<div style="position:absolute;left:{gauche}px;top:{haut}px;padding:4px 10px;'
		f'background:{FOND};border:2px solid {OR};border-radius:6px;'
		f'font-size:13px;font-weight:700;color:{OR}">{texte}</div>'
	)


# Renvoie le petit cadre des touches et options débloquées une fois le héros assis.
def _cadre_touches_assis(touche_relever: str, droite: int = 24, bas: int = 20) -> str:
	lignes = (                                                               # Options débloquées quand on est assis.
		("R", "Se reposer", True),
		("C", "Regarder le ciel", False),
		("E", "Parler à Lysa", False),
		(touche_relever, "Se relever", False),
	)
	items = "".join(                                                         # Construit chaque ligne touche + action.
		f'<div style="display:flex;align-items:center;gap:10px;padding:6px 9px;border-radius:5px;'
		f'background:{CASE_VIVE if actif else CASE};border:1px solid {OR if actif else BORD}">'
		f'<span style="min-width:38px;text-align:center;padding:2px 6px;border-radius:4px;'
		f'background:{NOIR};border:1px solid {OR if actif else BORD};'
		f'font-size:12px;font-weight:700;color:{OR}">{touche}</span>'
		f'<span style="font-size:13px;color:{TEXTE};font-weight:{"700" if actif else "400"}">{libelle}</span></div>'
		for touche, libelle, actif in lignes
	)
	return (                                                                 # Cadre StyleMenu en bas de l'écran.
		f'<div style="position:absolute;right:{droite}px;bottom:{bas}px;width:270px;padding:12px 14px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;display:flex;flex-direction:column;gap:7px">'
		f'<div style="display:flex;justify-content:space-between;align-items:center">'
		f'<b style="font-size:14px;color:{OR}">Assis — options</b>'
		f'<span style="font-size:11px;color:{TEXTE_PALE}">à détailler</span></div>'
		f'{items}</div>'
	)


# Dessine la proposition A : s'asseoir par terre n'importe où avec Ctrl.
def _maquette_a() -> str:
	bandeau = _bandeau("<b>Ctrl</b> : s'asseoir par terre n'importe où · Lysa s'assoit près de toi")
	badge = _badge_touche(340, 212, "Ctrl · Assis par terre")                # Rappel de la touche choisie.
	duo = _duo_assis(344, 248, 96)                                           # Héros et Lysa assis sur l'herbe.
	cadre = _cadre_touches_assis("Ctrl")                                     # Cadre des touches débloquées une fois assis.
	return _decor("fond_dehors.png", bandeau + badge + duo + cadre)          # Renvoie la scène A complète.


# Dessine la proposition B : s'asseoir seulement sur un banc ou une chaise avec E.
def _maquette_b() -> str:
	bandeau = _bandeau("Près d'un banc ou d'une chaise : <b>E</b> pour s'asseoir (idée à confirmer)")
	badge = _badge_touche(310, 178, "[E] S'asseoir sur le siège")            # Invite contextuelle près d'un siège.
	duo = _duo_assis(332, 222, 92)                                           # Héros et Lysa assis dans l'auberge.
	cadre = _cadre_touches_assis("E")                                        # Cadre des touches débloquées (E pour se relever).
	return _decor("fond_auberge.png", bandeau + badge + duo + cadre)         # Renvoie la scène B complète.


# Dessine la proposition C : les deux (Ctrl par terre n'importe où + E sur un banc ou une chaise).
def _maquette_c() -> str:
	volet_gauche = (                                                         # Moitié gauche : dehors, assis par terre avec Ctrl.
		f'<div style="position:absolute;left:0;top:0;width:50%;height:100%;overflow:hidden;'
		f'border-right:2px solid {BORD_OR}">'
		f'<img src="images/heros_assis/fond_dehors.png" alt="Dehors" '
		f'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;image-rendering:pixelated">'
		f'<div style="position:absolute;inset:0;background:{VOILE}"></div>'
		f'<div style="position:absolute;left:16px;top:16px;padding:6px 11px;background:{FOND};'
		f'border:1px solid {OR};border-radius:6px;font-size:13px;color:{OR};font-weight:700">'
		f'Ctrl · Par terre partout</div>'
		f'{_duo_assis(146, 206, 90)}</div>'
	)
	volet_droite = (                                                         # Moitié droite : auberge, assis sur siège avec E.
		f'<div style="position:absolute;right:0;top:0;width:50%;height:100%;overflow:hidden">'
		f'<img src="images/heros_assis/fond_auberge.png" alt="Auberge" '
		f'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;image-rendering:pixelated">'
		f'<div style="position:absolute;inset:0;background:{VOILE}"></div>'
		f'<div style="position:absolute;left:16px;top:16px;padding:6px 11px;background:{FOND};'
		f'border:1px solid {OR};border-radius:6px;font-size:13px;color:{OR};font-weight:700">'
		f'E · Sur banc ou chaise</div>'
		f'{_duo_assis(146, 206, 90)}</div>'
	)
	cadre = _cadre_touches_assis("Ctrl / E", droite=20, bas=16)              # Cadre commun des touches une fois assis.
	return f.ecran(volet_gauche + volet_droite + cadre, NOIR, voile=False)   # Assemble les deux moitiés et le cadre commun.


# Renvoie la page « Le héros s'assoit » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	cadre = lambda e: f'<div class="cadre"><div class="echelle">{e}</div></div>'   # Met l'écran 960 x 540 à l'échelle de la page.
	return [{                                                                # Page unique avec les trois propositions A, B, C.
		"id": "heros_assis",                                                 # Clé unique de la page dans le site des choix.
		"nom": "Le héros s'assoit",                                          # Nom court dans la liste du site.
		"titre": "Le héros s'assoit",                                        # Grand titre en haut de la page.
		"intro": (                                                           # Rappel des anciens choix et des sprites disponibles.
			"Anciens choix : touche Ctrl pour s'asseoir ; une fois assis, des touches et des options se débloquent "
			"(à détailler plus tard) ; Lysa s'assoit avec le héros. Idée de Claude à confirmer : pouvoir aussi "
			"s'asseoir sur un siège avec E. Les planches LPC assises existent déjà (139 habits sur 154)."
		),
		"choisir": [                                                         # Les trois façons de gérer la pose assise.
			p(
				"A",
				"Assis par terre n'importe où (Ctrl)",
				"Ce qui est bien : simple, fonctionne partout dehors comme dedans, respecte directement le choix de Ctrl. "
				"Ce qui est moins bien : ne fait pas de différence avec un banc ou une chaise.",
				cadre(_maquette_a()),
			),
			p(
				"B",
				"Seulement sur bancs et chaises (E)",
				"Ce qui est bien : naturel près des meubles d'auberge ou des bancs du village, invite [E] claire. "
				"Ce qui est moins bien : impossible de s'asseoir dans l'herbe ou en voyage.",
				cadre(_maquette_b()),
			),
			p(
				"C",
				"Les deux : par terre (Ctrl) et sur siège (E)",
				"Ce qui est bien : liberté totale dehors avec Ctrl et pose propre sur les bancs et chaises avec E, "
				"avec le même petit cadre d'options une fois assis. "
				"Ce qui est moins bien : demande deux déclencheurs au lieu d'un.",
				cadre(_maquette_c()),
			),
		],
	}]
