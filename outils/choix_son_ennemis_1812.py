# choix_son_ennemis_1812.py : maquettes du 18/12 pour « Quand un ennemi te repère » (propositions A, B, C, D).

import fabriquer_choix as f                                                  # Couleurs et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "son_ennemis"                                      # Dossier cible des images et sons copiés pour cette page.
CAPTURE_FOND = f.RACINE / "captures" / "jour_lisiere_clairiere.png"          # Vraie capture de la lisière utilisée comme décor.
SON_POKEMON = f.RACINE / "assets" / "sons" / "combat" / "leohpaz_essentials" / "10_Battle_SFX" / "55_Encounter_02.ogg"   # Son court d'alerte combat déjà dans le projet.
SON_TENSION = f.RACINE / "assets" / "sons" / "musiques" / "matthew_pablo" / "Imminent Threat Intro Loop.ogg"   # Musique de tension déjà présente dans le projet.
SON_LOUP = f.RACINE / "assets" / "sons" / "combat" / "artisticdude_armes_monstres" / "misc" / "wolfman.wav"   # Grognement bestial pour le loup déjà dans le projet.
SON_GOBELIN = f.RACINE / "assets" / "sons" / "combat" / "lrsf_creatures_sorts" / "Goblin_00.wav"   # Cri de gobelin déjà présent dans le projet.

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


# Copie la capture de fond et les extraits audio réels vers outils/choix_site/images/son_ennemis/.
def images() -> None:                                                        # Appelé par fabriquer_choix.py lors de la génération du site.
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas.
	copies = [                                                               # Liste des fichiers à copier dans outils/choix_site/images/son_ennemis/.
		(CAPTURE_FOND, "fond_jeu.png"),                                      # Capture de décor de la lisière.
		(SON_POKEMON, "ennemi_repere_pokemon.ogg"),                          # Son court type alerte pour la proposition B.
		(SON_TENSION, "ennemi_repere_tension.ogg"),                          # Musique de tension pour la proposition C.
		(SON_LOUP, "ennemi_repere_loup.wav"),                                # Grognement de loup pour la proposition D.
		(SON_GOBELIN, "ennemi_repere_gobelin.wav"),                          # Cri de gobelin pour la proposition D.
	]                                                                        # Fin de la liste des fichiers à copier.
	for source, nom_cible in copies:                                         # Parcourt chaque couple source / destination.
		if source.exists():                                                  # Vérifie que le fichier source existe bien dans le projet.
			(DOSSIER_DEST / nom_cible).write_bytes(source.read_bytes())      # Copie le fichier vers outils/choix_site/images/son_ennemis/.


# Renvoie le décor du jeu en 960 x 540 recouvert d'un voile sombre.
def _decor(contenu: str) -> str:                                             # Encapsule une maquette complète dans l'écran du jeu.
	fond_img = (                                                             # Vraie capture du jeu étirée dans le cadre 960 x 540.
		'<img src="images/son_ennemis/fond_jeu.png" alt="Décor du jeu" '     # Chemin relatif vers la capture copiée.
		'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;image-rendering:pixelated">'   # Remplit l'écran sans flou.
	)                                                                        # Fin de la balise image de fond.
	voile = f'<div style="position:absolute;inset:0;background:{VOILE}"></div>'   # Voile sombre pour faire ressortir les personnages.
	return f.ecran(fond_img + voile + contenu, NOIR, voile=False)            # Assemble l'écran sans double voile.


# Dessine un ou plusieurs boutons « ▶ Écouter » reliés à de vrais fichiers audio, ou l'étiquette sans son.
def _controle_audio(sons: list) -> str:                                      # Renvoie le lecteur adapté à la proposition.
	if not sons:                                                             # Cas A : aucun fichier audio, uniquement la bulle visuelle.
		return (                                                             # Encadré vert sobre confirmant l'absence de son.
			f'<div style="padding:10px 16px;border-radius:8px;background:{CASE};'   # Fond sombre cohérent avec le menu du jeu.
			f'border:2px solid {BORD};color:{VERT};font-size:15px;font-weight:700">'   # Texte vert lisible.
			f'Aucun son — bulle « ! » seule</div>'                            # Rappel clair du choix silencieux.
		)                                                                    # Fin du bloc sans son.
	boutons = []                                                             # Liste des boutons d'écoute HTML à assembler.
	for libelle, fichier_son in sons:                                        # Crée un bouton et sa balise audio pour chaque extrait.
		boutons.append(                                                      # Ajoute le bouton cliquable pour cet extrait réel.
			f'<div style="display:flex;align-items:center;gap:8px">'         # Conteneur d'un bouton d'écoute.
			f'<button type="button" '                                        # Bouton standard sans soumission de formulaire.
			f'onclick="var a=this.nextElementSibling;a.currentTime=0;a.play()" '   # Remet au début et joue le son à chaque clic.
			f'style="cursor:pointer;padding:10px 18px;border-radius:8px;'    # Curseur main et marges confortables.
			f'background:{CASE_VIVE};border:2px solid {OR};color:{OR};'      # Couleurs dorées actives du StyleMenu.
			f'font-size:15px;font-weight:700;white-space:nowrap">{libelle}</button>'   # Libellé du bouton sur une seule ligne.
			f'<audio preload="metadata" src="images/son_ennemis/{fichier_son}"></audio>'   # Balise audio pointant vers le son copié.
			f'</div>'                                                        # Fin du conteneur du bouton.
		)                                                                    # Fin de l'ajout du bouton.
	return f'<div style="display:flex;align-items:center;gap:10px;flex-wrap:wrap">{"".join(boutons)}</div>'   # Regroupe les boutons côte à côte.


# Dessine une scène complète : héros repéré par un ennemi avec bulle « ! » et fiche en bas.
def _scene_ennemi(titre: str, detail: str, sons: list, bulle_forte: bool = False) -> str:   # Gabarit commun aux 4 propositions.
	bandeau = (                                                              # Bandeau de contexte en haut à gauche de l'écran.
		f'<div style="position:absolute;left:24px;top:18px;padding:6px 12px;'   # Position et marges du bandeau.
		f'background:{FOND};border:1px solid {BORD};border-radius:6px;'       # Style sombre du menu du jeu.
		f'font-size:13px;color:{TEXTE_PALE}">'                               # Texte discret de rappel.
		f'Déclenchement : <b style="color:{OR}">1 seule fois</b> quand l\'ennemi te repère</div>'   # Règle de déclenchement.
	)                                                                        # Fin du bandeau de contexte.
	zone = (                                                                 # Cercle discret montrant le champ de vision de l'ennemi.
		f'<div style="position:absolute;left:430px;top:198px;width:310px;height:140px;'   # Ellipse centrée sous l'ennemi.
		f'border-radius:50%;border:2px dashed #d23a4a;background:rgba(210,58,74,0.10)"></div>'   # Bordure rouge en pointillés.
	)                                                                        # Fin de la zone de détection.
	heros = (                                                                # Sprite réel du héros tourné vers la droite.
		'<img src="images/heros_droite.png" alt="Héros" '                    # Chemin relatif vers le sprite du héros.
		'style="position:absolute;left:275px;top:160px;width:168px;height:168px;image-rendering:pixelated">'   # Taille nette sans flou.
	)                                                                        # Fin du sprite du héros.
	ennemi = (                                                               # Sprite réel du gobelin tourné vers le héros.
		'<img src="images/gobelin.png" alt="Ennemi" '                        # Chemin relatif vers le sprite du gobelin.
		'style="position:absolute;left:505px;top:160px;width:168px;height:168px;image-rendering:pixelated">'   # Taille nette sans flou.
	)                                                                        # Fin du sprite de l'ennemi.
	bord_bulle = f"3px solid {OR}" if bulle_forte else f"3px solid {NOIR}"   # Met la bulle encore plus en avant pour l'option A.
	ombre_bulle = "box-shadow:0 0 14px rgba(242,204,115,0.7);" if bulle_forte else ""   # Halo doré optionnel quand il n'y a pas de son.
	bulle = (                                                                # Petite bulle « ! » au-dessus de l'ennemi qui repère le héros.
		f'<div style="position:absolute;left:566px;top:106px;width:46px;height:46px;'   # Position juste au-dessus de la tête de l'ennemi.
		f'background:#fffdf2;border:{bord_bulle};border-radius:10px;{ombre_bulle}'   # Fond crème lisible et bord net.
		f'display:flex;align-items:center;justify-content:center;'          # Centre le point d'exclamation.
		f'font-size:28px;font-weight:700;color:#d23a4a">!</div>'             # Point d'exclamation rouge vif.
	)                                                                        # Fin de la bulle d'alerte.
	carte_bas = (                                                            # Boîte récapitulative en bas de l'écran, style StyleMenu.
		f'<div style="position:absolute;left:48px;right:48px;bottom:22px;padding:14px 18px;'   # Position et marges de la carte.
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'   # Bordure dorée du jeu.
		f'display:flex;align-items:center;justify-content:space-between;gap:16px">'   # Texte à gauche, bouton(s) à droite.
		f'<div style="flex:1">'                                              # Colonne de texte.
		f'<div style="font-size:18px;font-weight:700;color:{OR}">{titre}</div>'   # Titre de la proposition audio.
		f'<div style="margin-top:4px;font-size:14px;color:{TEXTE}">{detail}</div></div>'   # Explication courte du ressenti.
		f'{_controle_audio(sons)}'                                           # Bouton(s) « ▶ Écouter » ou mention sans son.
		f'</div>'                                                            # Fin de la carte du bas.
	)                                                                        # Fin de la boîte récapitulative.
	return _decor(bandeau + zone + heros + ennemi + bulle + carte_bas)       # Renvoie l'écran complet 960 x 540.


# Encapsule une maquette dans le cadre responsive du site des choix.
def _cadre(maquette: str) -> str:                                            # Réduit l'écran 960 x 540 à la largeur de la carte.
	return f'<div class="cadre"><div class="echelle">{maquette}</div></div>'   # Gabarit CSS commun de fabriquer_choix.py.


# Renvoie la page « Quand un ennemi te repère » pour le site des choix.
def pages() -> list:                                                         # Point d'entrée appelé par fabriquer_choix.py.
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les quatre propositions A, B, C, D.
		"id": "son_ennemis",                                                 # Clé unique demandée pour cette page.
		"nom": "Quand un ennemi te repère",                                  # Nom affiché dans la navigation du site.
		"titre": "Quand un ennemi te repère",                                # Grand titre en haut de la page.
		"intro": (                                                           # État actuel dans le jeu et rappel Pokémon.
			"Aujourd'hui dans le jeu (jeu/combat/monstre_carte.gd → alerter() et _s_affoler()), "   # Localisation exacte dans le code.
			"quand un ennemi te repère, il affiche « ! » et joue le son « emote_exclamation » "   # Effet appelé actuellement.
			"(assets/sons/interface/kenney_interface/bong_001.ogg, un « bong » d'interface dans jeu/systemes/sons.gd). "   # Fichier réel joué aujourd'hui.
			"Rappel : dans Pokémon, un « ! » apparaît avec une petite musique."   # Rappel déjà donné à Issouf.
		),                                                                   # Fin du texte d'introduction.
		"choisir": [                                                         # Les quatre propositions A, B, C, D.
			p(                                                               # Proposition A : aucun son, seulement « ! ».
				"A",                                                         # Lettre de la proposition A.
				"Aucun son, seulement un « ! »",                             # Titre court du choix A.
				"Ce qui est bien : zéro bruit répétitif quand plusieurs ennemis te repèrent, la bulle « ! » rouge suffit. "   # Point fort.
				"Ce qui est moins bien : si l'ennemi est au bord de l'écran, aucun son ne prévient du danger.",   # Limite possible.
				_cadre(_scene_ennemi(                                        # Maquette visuelle sans lecteur audio pour A.
					"Aucun son — bulle « ! » visible seule",                 # Titre dans la carte de la scène.
					"La bulle « ! » apparaît au-dessus de l'ennemi en silence quand il te repère.",   # Détail dans la carte.
					[],                                                      # Liste vide : pas de bouton audio.
					bulle_forte=True,                                        # Met la bulle en valeur avec un halo doré.
				)),                                                          # Fin de l'appel à _cadre pour A.
			),                                                               # Fin de la proposition A.
			p(                                                               # Proposition B : petit « ! » sonore court comme Pokémon.
				"B",                                                         # Lettre de la proposition B.
				"Petit « ! » sonore court (comme Pokémon)",                  # Titre court du choix B.
				"Ce qui est bien : alerte nette et immédiate dès qu'on est repéré (son 55_Encounter_02.ogg déjà dans le projet). "   # Point fort.
				"Ce qui est moins bien : ce son d'alerte reste un peu moins mélodique qu'un vrai jingle 2 notes style Pokémon.",   # Limite honnête.
				_cadre(_scene_ennemi(                                        # Maquette visuelle + bouton d'écoute pour B.
					"Petit « ! » sonore court (55_Encounter_02.ogg)",        # Titre dans la carte de la scène.
					"Joue un signal d'alerte court une seule fois quand l'ennemi te repère.",   # Détail dans la carte.
					[("▶ Écouter", "ennemi_repere_pokemon.ogg")],            # Bouton unique pour écouter l'alerte courte.
				)),                                                          # Fin de l'appel à _cadre pour B.
			),                                                               # Fin de la proposition B.
			p(                                                               # Proposition C : la musique change doucement (tension) sans bruit.
				"C",                                                         # Lettre de la proposition C.
				"La musique change doucement (tension)",                     # Titre court du choix C.
				"Ce qui est bien : pas de bip brutal, la musique bascule en fondu vers un thème tendu (Imminent Threat Intro Loop.ogg). "   # Point fort.
				"Ce qui est moins bien : moins instantané si le joueur ne fait pas attention à la musique.",   # Limite possible.
				_cadre(_scene_ennemi(                                        # Maquette visuelle + bouton d'écoute pour C.
					"Musique de tension sans bruitage (Imminent Threat)",    # Titre dans la carte de la scène.
					"Aucun bruit d'alerte : la musique passe doucement en mode tension pendant la poursuite.",   # Détail dans la carte.
					[("▶ Écouter", "ennemi_repere_tension.ogg")],            # Bouton unique pour écouter la musique de tension.
				)),                                                          # Fin de l'appel à _cadre pour C.
			),                                                               # Fin de la proposition C.
			p(                                                               # Proposition D : un son différent selon l'ennemi.
				"D",                                                         # Lettre de la proposition D.
				"Un son différent selon l'ennemi",                           # Titre court du choix D.
				"Ce qui est bien : vivant et parlant, on reconnaît l'ennemi à l'oreille (loup : wolfman.wav, gobelin : Goblin_00.wav). "   # Point fort.
				"Ce qui est moins bien : plus bruyant en meute si plusieurs monstres crient en même temps.",   # Limite possible.
				_cadre(_scene_ennemi(                                        # Maquette visuelle + deux boutons d'écoute pour D.
					"Cri propre à chaque ennemi (loup / gobelin)",           # Titre dans la carte de la scène.
					"Le loup grogne et le gobelin pousse un cri dès qu'il te repère.",   # Détail dans la carte.
					[                                                        # Deux boutons pour écouter les deux ennemis.
						("▶ Écouter (Loup)", "ennemi_repere_loup.wav"),      # Extrait du grognement de loup.
						("▶ Écouter (Gobelin)", "ennemi_repere_gobelin.wav"),   # Extrait du cri de gobelin.
					],                                                       # Fin de la liste des deux extraits.
				)),                                                          # Fin de l'appel à _cadre pour D.
			),                                                               # Fin de la proposition D.
		],                                                                   # Fin de la liste des propositions.
	}]                                                                       # Fin de la liste de pages retournée.
