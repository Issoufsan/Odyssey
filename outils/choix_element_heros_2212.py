# choix_element_heros_2212.py : maquettes du 22/12 pour « L'élément de chaque personne dans l'onglet Héros » (propositions A, B, C).

import fabriquer_choix as f                                                  # Gabarits communs du site des choix.
import choix_compagnon_lieu_1712 as cl                                       # Couleurs officielles de l'interface du jeu.

DOSSIER_DEST = f.IMAGES / "element_heros"                                    # Dossier cible des images copiées pour cette page.
CAPTURE_FOND = f.RACINE / "captures" / "invites_1.png"                       # Vraie photo de l'onglet Héros (Jin affiché).
DOSSIER_ICONES = f.LPC / "objets" / "icones" / "rpg"                         # Dossier des vraies icônes RPG du jeu.
ICONE_DEFENSE = f.RACINE / "assets" / "graphismes" / "menu" / "bouclier_etoile.png"   # Icône Défense (bouclier bleu et or de fenetre_inventaire.gd).

COULEUR_FEU = "#ff8c33"                                                      # Couleur Feu dans elements.gd : Color(1.0, 0.55, 0.2).
COULEUR_EAU = "#4d80ff"                                                      # Couleur Eau dans elements.gd : Color(0.3, 0.5, 1.0).
COULEUR_PLANTE = "#66d959"                                                   # Couleur Plante dans elements.gd : Color(0.4, 0.85, 0.35).
COULEUR_TERRE = "#bf734d"                                                    # Couleur Terre dans elements.gd : Color(0.75, 0.45, 0.3).

ICONES_A_COPIER = (                                                          # Icônes RPG nécessaires aux maquettes.
	"S_Fire01.png",                                                          # Icône Feu (elements.gd).
	"I_Leaf.png",                                                            # Icône Plante (elements.gd).
	"S_Sword01.png",                                                         # Icône Neutre (elements.gd).
	"W_Sword001.png",                                                        # Icône Force.
	"S_Buff03.png",                                                          # Icône Esprit.
)


# Copie la vraie photo du jeu et les icônes d'éléments vers images/element_heros/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	if CAPTURE_FOND.exists():                                                # Vérifie que la capture du jeu existe.
		(DOSSIER_DEST / "fond_jeu.png").write_bytes(CAPTURE_FOND.read_bytes())   # Copie la photo de l'onglet Héros.
	for nom in ICONES_A_COPIER:                                              # Parcourt chaque icône utile.
		src = DOSSIER_ICONES / nom                                           # Chemin de l'icône source dans le jeu.
		if src.exists():                                                     # Vérifie que le fichier existe.
			(DOSSIER_DEST / nom).write_bytes(src.read_bytes())               # Copie l'icône vers le site des choix.
	if ICONE_DEFENSE.exists():                                               # Vérifie que l'icône Défense existe.
		(DOSSIER_DEST / "bouclier_etoile.png").write_bytes(ICONE_DEFENSE.read_bytes())   # Copie le bouclier bleu et or.


# Pose les ajouts par-dessus la vraie photo du jeu avec la police lisible du jeu.
def _decor(contenu: str) -> str:
	enveloppe = f'<div style="position:absolute;inset:0;font-family:system-ui,\'Segoe UI\',sans-serif;font-size:14px">{contenu}</div>'
	return f.ecran_photo("element_heros/fond_jeu.png", enveloppe, voile=0)   # Affiche la photo nette sans voile sombre.


# Dessine la proposition A : une 4e plaque « Élément » à côté de Force, Défense et Esprit.
def _maquette_a() -> str:
	plaques = (                                                              # Les 4 plaques alignées sous le grand portrait de Jin.
		("W_Sword001.png", "13", "Force", cl.TEXTE),                         # Plaque Force existante.
		("bouclier_etoile.png", "6", "Défense", cl.TEXTE),                   # Plaque Défense (bouclier bleu et or).
		("S_Buff03.png", "5", "Esprit", cl.TEXTE),                           # Plaque Esprit existante.
		("S_Fire01.png", "Feu", "Élément", COULEUR_FEU),                     # Nouvelle 4e plaque Élément (Jin = Feu).
	)
	cases = "".join(                                                         # Construit chaque plaque à la même hauteur.
		f'<div style="background:{cl.CASE};border:1px solid #3a3048;box-sizing:border-box;'
		f'border-radius:6px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:2px">'
		f'<img src="images/element_heros/{ic}" alt="" style="width:22px;height:22px;image-rendering:pixelated">'
		f'<b style="font-size:15px;color:{coul};line-height:1.1">{val}</b>'   # Valeur ou nom de l'élément.
		f'<span style="font-size:12px;color:{cl.TEXTE_PALE};line-height:1.1">{nom}</span>'
		f'</div>'                                                            # Ferme une plaque.
		for ic, val, nom, coul in plaques                                    # Boucle sur les 4 plaques.
	)
	barre = (                                                                # Fond opaque (x=171..609, y=432..514) cachant les 3 vraies plaques, sans toucher le portrait (y<=428).
		f'<div style="position:absolute;left:171px;top:432px;width:438px;height:82px;box-sizing:border-box;'
		f'padding:2px 0;background:#14111c;display:grid;grid-template-columns:repeat(4,1fr);gap:8px">'
		f'{cases}</div>'                                                     # Les 4 plaques vont de y=434 à 512 avec 3 espaces de 8 px.
	)
	return _decor(barre)                                                     # Pose la barre à 4 plaques sur la photo du jeu.


# Dessine la proposition B : un petit rond avec l'icône dans un coin de chaque carte Équipe, sans mot.
def _maquette_b() -> str:
	pastilles = (                                                            # Coordonnées du coin haut droit des cartes qui ont un élément.
		(132, 214, "S_Fire01.png", COULEUR_FEU),                             # Lysa = Feu (bord orange, flamme).
		(132, 322, "S_Fire01.png", COULEUR_FEU),                             # Jin = Feu (bord orange, flamme).
	)                                                                        # Le héros (carte du haut) n'a pas de rond car il est Neutre.
	ronds = "".join(                                                         # Fabrique chaque petit rond sans mot.
		f'<div style="position:absolute;left:{x}px;top:{y}px;width:24px;height:24px;'
		f'border-radius:50%;background:{cl.NOIR};border:2px solid {coul};'
		f'display:flex;align-items:center;justify-content:center">'
		f'<img src="images/element_heros/{ic}" alt="" style="width:16px;height:16px;image-rendering:pixelated">'
		f'</div>'                                                            # Ferme le rond de la carte.
		for x, y, ic, coul in pastilles                                      # Boucle sur les compagnons affichés.
	)
	return _decor(ronds)                                                     # Pose les ronds dans le coin vide de chaque carte.


# Dessine la proposition C : icône et mot en haut à gauche du grand portrait, avec Fort contre / Craint.
def _maquette_c() -> str:
	encart = (                                                               # Bloc placé dans le vide en haut à gauche du cadre portrait (x=260, y=88).
		f'<div style="position:absolute;left:260px;top:88px;padding:5px 9px;'
		f'background:rgba(18,15,26,0.88);border:1px solid {COULEUR_FEU};border-radius:6px;'
		f'display:flex;flex-direction:column;gap:3px">'
		f'<div style="display:flex;align-items:center;gap:6px">'             # Ligne 1 : icône + nom de l'élément.
		f'<img src="images/element_heros/S_Fire01.png" alt="" style="width:18px;height:18px;image-rendering:pixelated">'
		f'<b style="font-size:14px;color:{COULEUR_FEU};line-height:1">Feu</b></div>'
		f'<div style="font-size:12px;color:{cl.TEXTE_PALE};line-height:1.25">'   # Ligne 2 : vrai tableau de elements.gd pour Feu.
		f'Fort contre : <b style="color:{COULEUR_PLANTE}">Plante</b><br>'    # FORT_CONTRE[FEU] = [PLANTE].
		f'Craint : <b style="color:{COULEUR_EAU}">Eau</b>, <b style="color:{COULEUR_TERRE}">Terre</b></div>'
		f'</div>'                                                            # Ferme l'encart sans toucher les cheveux de Jin.
	)
	return _decor(encart)                                                    # Pose l'encart sur le grand portrait.


# Renvoie la page « L'élément dans l'onglet Héros » pour le site des choix.
def pages() -> list:
	p = lambda *a: f.proposition(*a)                                         # Raccourci pour créer une proposition A, B ou C.
	return [{                                                                # Page unique avec les trois maquettes.
		"id": "element_heros",                                               # Clé unique de la page dans le site des choix.
		"nom": "Élément dans l'onglet Héros",                                # Nom affiché dans le menu du site.
		"titre": "L'élément de chaque personne dans l'onglet Héros",         # Grand titre en haut de la page.
		"intro": (                                                           # Explication honnête des éléments montrés et du conseil.
			"Décisions du 22/12 : l'onglet Héros montre seulement ceux qui nous suivent, et un invité (Jin) "
			"a un bord turquoise sans le mot « Invité ». Éléments montrés : Lysa = Feu, Sept = Plante, Jin = Feu. "
			"Le héros n'a pas d'élément dans le code du combat (Neutre) : il affiche « aucun » en pâle (ou rien en B). "
			"Conseil : choisir la proposition A, car elle met l'élément juste à côté de Force, Défense et Esprit comme demandé."
		),
		"choisir": [                                                         # Les trois propositions A, B, C.
			p(
				"A",                                                         # Lettre de la proposition.
				"Une 4e plaque Élément à côté des stats",                    # Titre court.
				"Avantage : l'élément est aligné juste à côté de Force, Défense et Esprit, à la place la plus naturelle. "
				"Défaut : on ne voit l'élément que de la personne sélectionnée, pas de toute l'équipe d'un coup. "
				"Conseil : à choisir en priorité (répond exactement à la demande).",
				_maquette_a(),                                               # Maquette A sur la vraie capture.
			),
			p(
				"B",                                                         # Lettre de la proposition.
				"Un petit rond sur chaque carte Équipe",                     # Titre court.
				"Avantage : on voit l'élément de toute l'équipe d'un seul coup d'œil sans cliquer. "
				"Défaut : sans mot écrit, un nouveau joueur doit deviner ou déjà connaître les icônes. "
				"Conseil : utile en complément de A, mais moins clair tout seul.",
				_maquette_b(),                                               # Maquette B sur la vraie capture.
			),
			p(
				"C",                                                         # Lettre de la proposition.
				"Icône et forces en haut à gauche du portrait",              # Titre court.
				"Avantage : rappelle tout de suite les forces et faiblesses (Fort contre / Craint) tirées du jeu. "
				"Défaut : ajoute du texte dans le cadre du portrait et s'éloigne de Force, Défense et Esprit. "
				"Conseil : moins adapté ici, le rappel des faiblesses sert surtout en combat.",
				_maquette_c(),                                               # Maquette C sur la vraie capture.
			),
		],
	}]
