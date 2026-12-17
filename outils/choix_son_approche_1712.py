# choix_son_approche_1712.py : maquettes du 17/12 pour « Son quand on approche d'un PNJ » (propositions A, B, C).

import fabriquer_choix as f                                                  # Couleurs et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "son_approche"                                     # Dossier cible de l'image de fond copiée pour cette page.
CAPTURE_FOND = f.RACINE / "captures" / "jour_village_essai_sortie_VersCompagnons.png"   # Vraie capture du jeu utilisée comme décor.
SON_BIP = f.RACINE / "assets" / "sons" / "interface" / "kenney_interface" / "pluck_001.ogg"   # Petit bip doux déjà présent dans le projet.
SON_SOUFFLE = f.RACINE / "assets" / "sons" / "combat" / "leohpaz_essentials" / "10_Battle_SFX" / "35_Miss_Evade_02.wav"   # Souffle léger déjà présent dans le projet.

NOIR = "#120f1a"                                                             # Fond opaque des fenêtres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.96)"                                              # Fond légèrement transparent (StyleMenu.FOND).
VOILE = "rgba(10, 7, 16, 0.56)"                                              # Voile sombre posé sur le décor du jeu.
BORD_OR = "#dab867"                                                          # Bord doré des cadres principaux (StyleMenu.BORD_OR).
OR = "#f2cc73"                                                               # Or vif des titres et boutons actifs (StyleMenu.OR_VIF).
CASE = "#1c1726"                                                             # Fond d'une case ou d'un bouton neutre (StyleMenu.CASE).
CASE_VIVE = "#251d33"                                                        # Fond d'un bouton mis en valeur (StyleMenu.CASE_VIVE).
BORD = "#3d3350"                                                             # Bord discret d'une case (StyleMenu.BORD).
TEXTE = "#ebe6d9"                                                            # Texte principal lisible (StyleMenu.TEXTE).
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire (StyleMenu.TEXTE_PALE).
VERT = "#9ee88c"                                                             # Vert des repères positifs (StyleMenu.VERT).


# Copie la capture de fond et les deux extraits audio réels vers outils/choix_site/.
def images() -> None:                                                        # Appelé par fabriquer_choix.py lors de la génération du site.
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible des images s'il n'existe pas.
	f.SONS.mkdir(parents=True, exist_ok=True)                                # Crée le dossier cible des sons s'il n'existe pas.
	if CAPTURE_FOND.exists():                                                # Vérifie que la capture de décor existe dans captures/.
		(DOSSIER_DEST / "fond_jeu.png").write_bytes(CAPTURE_FOND.read_bytes())   # Copie l'image de fond vers le site des choix.
	if SON_BIP.exists():                                                     # Vérifie que le son « bip » existe bien dans assets/sons/.
		(f.SONS / "pnj_approche_bip.ogg").write_bytes(SON_BIP.read_bytes())   # Copie le bip doux dans outils/choix_site/sons/.
	if SON_SOUFFLE.exists():                                                 # Vérifie que le son « souffle » existe bien dans assets/sons/.
		(f.SONS / "pnj_approche_souffle.wav").write_bytes(SON_SOUFFLE.read_bytes())   # Copie le souffle dans outils/choix_site/sons/.


# Renvoie le décor du jeu en 960 x 540 recouvert d'un voile sombre.
def _decor(contenu: str) -> str:                                             # Encapsule une maquette complète dans l'écran du jeu.
	fond_img = (                                                             # Vraie capture du jeu étirée dans le cadre 960 x 540.
		'<img src="images/son_approche/fond_jeu.png" alt="Décor du jeu" '   # Chemin relatif vers la capture copiée.
		'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;image-rendering:pixelated">'   # Remplit l'écran sans flou.
	)                                                                        # Fin de la balise image de fond.
	voile = f'<div style="position:absolute;inset:0;background:{VOILE}"></div>'   # Voile sombre pour faire ressortir les personnages.
	return f.ecran(fond_img + voile + contenu, NOIR, voile=False)            # Assemble l'écran sans double voile.


# Dessine le bouton « ▶ Écouter » relié à un vrai fichier audio, ou l'étiquette sans son.
def _controle_audio(fichier_son: str) -> str:                                # Renvoie le lecteur adapté à la proposition.
	if not fichier_son:                                                      # Cas C : aucun fichier audio, uniquement la bulle visuelle.
		return (                                                             # Encadré vert sobre confirmant l'absence de son.
			f'<div style="padding:10px 16px;border-radius:8px;background:{CASE};'   # Fond sombre cohérent avec le menu du jeu.
			f'border:2px solid {BORD};color:{VERT};font-size:15px;font-weight:700">'   # Texte vert lisible.
			f'Aucun son — bulle « ! » seule</div>'                            # Rappel clair du choix silencieux.
		)                                                                    # Fin du bloc sans son.
	return (                                                                 # Cas A et B : bouton cliquable pour écouter l'extrait réel.
		f'<div style="display:flex;align-items:center;gap:10px">'            # Conteneur du bouton d'écoute.
		f'<button type="button" '                                            # Bouton standard sans soumission de formulaire.
		f'onclick="var a=this.nextElementSibling;a.currentTime=0;a.play()" '   # Remet au début et joue le son à chaque clic.
		f'style="cursor:pointer;padding:11px 22px;border-radius:8px;'        # Curseur main et marges confortables.
		f'background:{CASE_VIVE};border:2px solid {OR};color:{OR};'          # Couleurs dorées actives du StyleMenu.
		f'font-size:16px;font-weight:700">▶ Écouter</button>'                # Libellé demandé pour tester le son.
		f'<audio preload="metadata" src="sons/{fichier_son}"></audio>'       # Balise audio pointant vers le vrai son copié.
		f'</div>'                                                            # Fin du conteneur du bouton d'écoute.
	)                                                                        # Fin du retour avec lecteur audio.


# Dessine une scène complète : héros entrant dans la zone d'un PNJ avec bulle et fiche en bas.
def _scene_pnj(titre: str, detail: str, fichier_son: str, bulle_forte: bool = False) -> str:   # Gabarit commun aux 3 propositions.
	bandeau = (                                                              # Bandeau de contexte en haut à gauche de l'écran.
		f'<div style="position:absolute;left:24px;top:18px;padding:6px 12px;'   # Position et marges du bandeau.
		f'background:{FOND};border:1px solid {BORD};border-radius:6px;'       # Style sombre du menu du jeu.
		f'font-size:13px;color:{TEXTE_PALE}">'                               # Texte discret de rappel.
		f'Déclenchement : <b style="color:{OR}">1 seule fois</b> en entrant dans la zone du PNJ (jamais en boucle)</div>'   # Règle de lecture.
	)                                                                        # Fin du bandeau de contexte.
	zone = (                                                                 # Cercle discret montrant la zone d'approche autour du PNJ.
		f'<div style="position:absolute;left:430px;top:198px;width:310px;height:140px;'   # Ellipse centrée sous le PNJ.
		f'border-radius:50%;border:2px dashed {OR};background:rgba(242,204,115,0.08)"></div>'   # Bordure dorée en pointillés.
	)                                                                        # Fin de la zone d'approche.
	heros = (                                                                # Sprite réel du héros tourné vers la droite.
		'<img src="images/heros_droite.png" alt="Héros" '                    # Chemin relatif vers le sprite du héros.
		'style="position:absolute;left:275px;top:160px;width:168px;height:168px;image-rendering:pixelated">'   # Taille nette sans flou.
	)                                                                        # Fin du sprite du héros.
	pnj = (                                                                  # Sprite réel d'un PNJ du village (Roland).
		'<img src="images/divers/roland.png" alt="PNJ" '                    # Chemin relatif vers le sprite du PNJ.
		'style="position:absolute;left:505px;top:160px;width:168px;height:168px;image-rendering:pixelated">'   # Taille nette sans flou.
	)                                                                        # Fin du sprite du PNJ.
	bord_bulle = f"3px solid {OR}" if bulle_forte else f"3px solid {NOIR}"   # Met la bulle encore plus en avant pour l'option C.
	ombre_bulle = "box-shadow:0 0 14px rgba(242,204,115,0.7);" if bulle_forte else ""   # Halo doré optionnel quand il n'y a pas de son.
	bulle = (                                                                # Petite bulle « ! » au-dessus du PNJ à qui on peut parler.
		f'<div style="position:absolute;left:566px;top:106px;width:46px;height:46px;'   # Position juste au-dessus de la tête du PNJ.
		f'background:#fffdf2;border:{bord_bulle};border-radius:10px;{ombre_bulle}'   # Fond crème lisible et bord net.
		f'display:flex;align-items:center;justify-content:center;'          # Centre le point d'exclamation.
		f'font-size:28px;font-weight:700;color:#d23a4a">!</div>'             # Point d'exclamation rouge vif.
	)                                                                        # Fin de la bulle d'approche.
	carte_bas = (                                                            # Boîte récapitulative en bas de l'écran, style StyleMenu.
		f'<div style="position:absolute;left:48px;right:48px;bottom:22px;padding:14px 18px;'   # Position et marges de la carte.
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'   # Bordure dorée du jeu.
		f'display:flex;align-items:center;justify-content:space-between;gap:16px">'   # Texte à gauche, bouton à droite.
		f'<div style="flex:1">'                                              # Colonne de texte.
		f'<div style="font-size:18px;font-weight:700;color:{OR}">{titre}</div>'   # Titre de la proposition audio.
		f'<div style="margin-top:4px;font-size:14px;color:{TEXTE}">{detail}</div></div>'   # Explication courte du ressenti.
		f'{_controle_audio(fichier_son)}'                                    # Bouton « ▶ Écouter » ou mention sans son.
		f'</div>'                                                            # Fin de la carte du bas.
	)                                                                        # Fin de la boîte récapitulative.
	return _decor(bandeau + zone + heros + pnj + bulle + carte_bas)          # Renvoie l'écran complet 960 x 540.


# Encapsule une maquette dans le cadre responsive du site des choix.
def _cadre(maquette: str) -> str:                                            # Réduit l'écran 960 x 540 à la largeur de la carte.
	return f'<div class="cadre"><div class="echelle">{maquette}</div></div>'   # Gabarit CSS commun de fabriquer_choix.py.


# Renvoie la page « Son quand on approche d'un PNJ » pour le site des choix.
def pages() -> list:                                                         # Point d'entrée appelé par fabriquer_choix.py.
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C.
		"id": "son_approche",                                                # Clé unique demandée pour cette page.
		"nom": "Son quand on approche d'un PNJ",                             # Nom affiché dans la navigation du site.
		"titre": "Son quand on approche d'un PNJ",                           # Grand titre en haut de la page.
		"intro": (                                                           # Contexte et rappel des anciens choix déjà actés.
			"Quand tu t'approches d'un PNJ à qui tu peux parler, une bulle « ! » apparaît. "   # Rôle du signal d'approche.
			"Le son se joue une seule fois au moment où tu entres dans sa zone, jamais en boucle. "   # Règle de déclenchement.
			"Rappel : pour la fatigue, tu as déjà choisi « aucun son (goutte 💧 seule) »."   # Ancien choix respecté.
		),                                                                   # Fin du texte d'introduction.
		"choisir": [                                                         # Les trois propositions A, B, C pouvant être mélangées.
			p(                                                               # Proposition A : petit bip doux.
				"A",                                                         # Lettre de la proposition A.
				"Petit « bip » doux",                                        # Titre court du choix A.
				"Ce qui est bien : discret, chaleureux, attire l'attention sans surprendre (son pluck_001.ogg déjà dans le projet). "   # Point fort.
				"Ce qui est moins bien : reste un petit bruit d'interface si beaucoup de PNJ sont côte à côte.",   # Limite possible.
				_cadre(_scene_pnj(                                           # Maquette visuelle + bouton d'écoute pour A.
					"Petit « bip » doux (pluck_001.ogg)",                    # Titre dans la carte de la scène.
					"Joue une note pincée très douce une seule fois quand tu entres dans la zone.",   # Détail dans la carte.
					"pnj_approche_bip.ogg",                                  # Fichier audio copié dans outils/choix_site/sons/.
				)),                                                          # Fin de l'appel à _cadre pour A.
			),                                                               # Fin de la proposition A.
			p(                                                               # Proposition B : souffle léger.
				"B",                                                         # Lettre de la proposition B.
				"Souffle léger",                                             # Titre court du choix B.
				"Ce qui est bien : très naturel et organique, zéro côté « menu » (son 35_Miss_Evade_02.wav déjà dans le projet). "   # Point fort.
				"Ce qui est moins bien : plus discret dans un village animé avec vent ou rivière.",   # Limite possible.
				_cadre(_scene_pnj(                                           # Maquette visuelle + bouton d'écoute pour B.
					"Souffle léger (35_Miss_Evade_02.wav)",                  # Titre dans la carte de la scène.
					"Joue un léger souffle une seule fois à l'entrée dans la zone du PNJ.",   # Détail dans la carte.
					"pnj_approche_souffle.wav",                              # Fichier audio copié dans outils/choix_site/sons/.
				)),                                                          # Fin de l'appel à _cadre pour B.
			),                                                               # Fin de la proposition B.
			p(                                                               # Proposition C : aucun son, seulement la bulle.
				"C",                                                         # Lettre de la proposition C.
				"Aucun son, mais une bulle",                                 # Titre court du choix C.
				"Ce qui est bien : calme total en balade, la bulle « ! » dorée suffit pour savoir à qui parler. "   # Point fort.
				"Ce qui est moins bien : si on regarde ailleurs sur l'écran, aucun repère sonore ne prévient.",   # Limite possible.
				_cadre(_scene_pnj(                                           # Maquette visuelle sans lecteur audio pour C.
					"Aucun son — bulle « ! » visible seule",                 # Titre dans la carte de la scène.
					"La bulle apparaît au-dessus du PNJ quand tu entres dans sa zone, en silence.",   # Détail dans la carte.
					"",                                                      # Chaîne vide : pas de bouton audio.
					bulle_forte=True,                                        # Met la bulle en valeur avec un halo doré.
				)),                                                          # Fin de l'appel à _cadre pour C.
			),                                                               # Fin de la proposition C.
		],                                                                   # Fin de la liste des propositions.
	}]                                                                       # Fin de la liste de pages retournée.
