# choix_premier_lancement_1812.py : maquettes du 18/12 pour « Premier lancement : régler avant de jouer » (propositions A, B, C).

import fabriquer_choix as f                                                  # Couleurs et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "premier_lancement"                                # Dossier cible des captures copiées pour cette page.
CAPTURE_FOND = f.RACINE / "captures" / "jour_village_essai_sortie_VersCompagnons.png"   # Vraie capture du jeu utilisée pour le fond et les aperçus.

NOIR = "#120f1a"                                                             # Fond opaque des fenêtres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.96)"                                              # Fond légèrement transparent (StyleMenu.FOND).
VOILE = "rgba(10, 7, 16, 0.68)"                                              # Voile sombre posé sur le jeu (StyleMenu.VOILE).
BORD_OR = "#dab867"                                                          # Bord doré d'une fenêtre (StyleMenu.BORD_OR).
OR = "#f2cc73"                                                               # Or vif des titres et du choix actif (StyleMenu.OR_VIF).
CASE = "#1c1726"                                                             # Fond d'une case ou d'un bouton (StyleMenu.CASE).
CASE_VIVE = "#251d33"                                                        # Fond d'une case sélectionnée (StyleMenu.CASE_VIVE).
BORD = "#3d3350"                                                             # Bord discret d'une case (StyleMenu.BORD).
TEXTE = "#ebe6d9"                                                            # Texte principal (StyleMenu.TEXTE).
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire (StyleMenu.TEXTE_PALE).
ETEINT = "#6b617c"                                                           # Texte d'un repère discret ou inactif (StyleMenu.ETEINT).


# Copie la capture de fond du jeu dans images/premier_lancement/.
def images() -> None:                                                        # Fonction appelée par fabriquer_choix.py pour préparer les images.
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	if CAPTURE_FOND.exists():                                                # Vérifie que la capture existe bien dans captures/.
		(DOSSIER_DEST / "fond_jeu.png").write_bytes(CAPTURE_FOND.read_bytes())   # Copie l'image vers le site des choix.


# Renvoie le fond du jeu en 960 x 540 recouvert du voile sombre.
def _decor(contenu: str) -> str:                                             # Place la maquette sur un vrai décor du jeu assombri.
	fond_img = (                                                             # Vraie capture du jeu étirée dans le cadre 960 x 540.
		'<img src="images/premier_lancement/fond_jeu.png" alt="Décor du jeu" '   # Chemin relatif vers l'image copiée.
		'style="position:absolute;inset:0;width:100%;height:100%;'           # Remplit tout l'écran de jeu.
		'object-fit:cover;image-rendering:pixelated">'                       # Garde les pixels nets sans flou.
	)                                                                        # Fin de la balise image de fond.
	voile = f'<div style="position:absolute;inset:0;background:{VOILE}"></div>'   # Voile sombre derrière l'interface.
	return f.ecran(fond_img + voile + contenu, NOIR, voile=False)          # Assemble l'écran sans double voile.


# Dessine un curseur à crans façon proposition A de choix_zoom_1712.py.
def _curseur_crans(titre: str, valeur: str, nb_crans: int, cran_actif: int, gauche: str, centre: str, droite: str, actif: bool = False) -> str:   # Bloc de réglage gros et lisible avec barre à crans.
	bord = f"2px solid {OR}" if actif else f"1px solid {BORD}"               # Bord doré si la ligne est sélectionnée.
	fond = CASE_VIVE if actif else CASE                                      # Fond plus vif si la ligne est sélectionnée.
	couleur_titre = OR if actif else TEXTE                                   # Titre doré si actif, clair sinon.
	prefixe = "▸ " if actif else ""                                          # Petite flèche devant le réglage actif.
	pct = int((cran_actif / max(1, nb_crans - 1)) * 100)                     # Pourcentage de remplissage de la piste dorée.
	points = "".join(                                                        # Dessine chaque encoche ronde sur la piste.
		f'<div style="width:{"16px" if i == cran_actif else "10px"};'        # Le cran actif est plus gros pour bien se voir.
		f'height:{"16px" if i == cran_actif else "10px"};border-radius:50%;' # Forme ronde de chaque cran.
		f'background:{OR if i == cran_actif else BORD};'                     # Couleur dorée sur le cran choisi.
		f'border:2px solid {TEXTE if i == cran_actif else NOIR};z-index:1"></div>'   # Contour net au-dessus de la piste.
		for i in range(nb_crans)                                             # Boucle sur tous les crans du réglage.
	)                                                                        # Fin de la liste des crans.
	return (                                                                 # Carte complète du réglage avec curseur à crans.
		f'<div style="background:{fond};border:{bord};border-radius:6px;'    # Cadre de la carte de réglage.
		f'padding:10px 14px;display:flex;flex-direction:column;gap:8px">'    # Marges internes et empilement vertical.
		f'<div style="display:flex;justify-content:space-between;'           # Ligne du haut : nom et valeur actuelle.
		f'align-items:center">'                                              # Aligne verticalement le nom et la valeur.
		f'<b style="font-size:15px;color:{couleur_titre}">{prefixe}{titre}</b>'   # Libellé gros et lisible.
		f'<b style="font-size:14px;color:{OR if actif else TEXTE_PALE}">{valeur}</b>'   # Valeur actuelle affichée à droite.
		f'</div>'                                                            # Fin de la ligne d'en-tête.
		f'<div style="position:relative;display:flex;align-items:center;'    # Conteneur de la barre horizontale.
		f'justify-content:space-between;padding:4px 6px">'                   # Répartit les crans sur toute la largeur.
		f'<div style="position:absolute;left:12px;right:12px;height:4px;'    # Piste continue en arrière-plan.
		f'background:{BORD};border-radius:2px"></div>'                       # Couleur neutre de la piste.
		f'<div style="position:absolute;left:12px;width:calc((100% - 24px) * {pct} / 100);'   # Partie remplie jusqu'au cran actif.
		f'height:4px;background:{OR};border-radius:2px"></div>'              # Couleur dorée jusqu'au curseur.
		f'{points}</div>'                                                    # Pose les crans ronds sur la piste.
		f'<div style="display:flex;justify-content:space-between;'           # Repères texte sous le curseur.
		f'font-size:12px;color:{TEXTE_PALE}">'                               # Taille lisible pour les repères.
		f'<span>{gauche}</span><span>{centre}</span><span>{droite}</span></div>'   # Trois repères simples.
		f'</div>'                                                            # Fin de la carte de réglage.
	)                                                                        # Fin du retour HTML.


# Dessine un interrupteur à deux choix (ex : Plein écran Activé / Fenêtré).
def _bloc_bascule(titre: str, choix_gauche: str, choix_droite: str, gauche_actif: bool, actif: bool = False) -> str:   # Ligne claire à deux gros boutons.
	bord = f"2px solid {OR}" if actif else f"1px solid {BORD}"               # Bord doré si la ligne est sélectionnée.
	fond = CASE_VIVE if actif else CASE                                      # Fond plus vif si sélectionné.
	prefixe = "▸ " if actif else ""                                          # Flèche devant le libellé actif.
	style_g = (                                                              # Style du bouton de gauche.
		f"background:{CASE_VIVE};border:2px solid {OR};color:{OR};font-weight:700"   # Style actif doré.
		if gauche_actif else                                                 # Sinon style discret.
		f"background:{NOIR};border:1px solid {BORD};color:{TEXTE_PALE}"      # Bouton inactif.
	)                                                                        # Fin style_g.
	style_d = (                                                              # Style du bouton de droite.
		f"background:{CASE_VIVE};border:2px solid {OR};color:{OR};font-weight:700"   # Style actif doré.
		if not gauche_actif else                                             # Sinon style discret.
		f"background:{NOIR};border:1px solid {BORD};color:{TEXTE_PALE}"      # Bouton inactif.
	)                                                                        # Fin style_d.
	return (                                                                 # Carte avec titre à gauche et 2 gros choix à droite.
		f'<div style="background:{fond};border:{bord};border-radius:6px;'    # Cadre de la ligne.
		f'padding:10px 14px;display:flex;justify-content:space-between;'     # Aligne titre et boutons.
		f'align-items:center;gap:12px">'                                     # Centre verticalement.
		f'<b style="font-size:15px;color:{OR if actif else TEXTE}">'         # Nom du réglage.
		f'{prefixe}{titre}</b>'                                              # Libellé affiché.
		f'<div style="display:flex;gap:8px">'                                # Groupe des deux boutons.
		f'<div style="padding:7px 14px;border-radius:5px;font-size:13px;{style_g}">'   # Premier choix.
		f'{choix_gauche}</div>'                                              # Texte du premier choix.
		f'<div style="padding:7px 14px;border-radius:5px;font-size:13px;{style_d}">'   # Deuxième choix.
		f'{choix_droite}</div>'                                              # Texte du deuxième choix.
		f'</div></div>'                                                      # Fin du groupe et de la carte.
	)                                                                        # Fin du retour HTML.


# Dessine la barre du bas avec un bouton secondaire à gauche et un gros bouton doré à droite.
def _barre_bas(texte_gauche: str, texte_droit: str, aide: str = "") -> str:   # Pied de fenêtre commun aux maquettes.
	btn_g = (                                                                # Bouton discret à gauche (Passer ou Défaut).
		f'<div style="padding:9px 16px;border-radius:6px;background:{CASE};' # Fond sombre du bouton secondaire.
		f'border:1px solid {BORD};color:{TEXTE_PALE};font-size:13px">'       # Texte secondaire lisible.
		f'{texte_gauche}</div>'                                              # Libellé du bouton gauche.
	)                                                                        # Fin btn_g.
	btn_d = (                                                                # Gros bouton doré principal (Suivant / Jouer).
		f'<div style="padding:9px 20px;border-radius:6px;background:{OR};'   # Fond doré bien visible.
		f'border:2px solid {TEXTE};color:{NOIR};font-size:14px;'             # Texte noir très contrasté.
		f'font-weight:700">{texte_droit}</div>'                              # Libellé en gras.
	)                                                                        # Fin btn_d.
	milieu = f'<span style="font-size:12px;color:{TEXTE_PALE}">{aide}</span>' if aide else ""   # Aide optionnelle au centre.
	return (                                                                 # Conteneur de la barre du bas.
		f'<div style="display:flex;justify-content:space-between;'           # Écarte gauche, milieu et droite.
		f'align-items:center;border-top:1px solid {BORD};padding-top:10px">' # Séparation nette au-dessus des boutons.
		f'{btn_g}{milieu}{btn_d}</div>'                                      # Place les éléments.
	)                                                                        # Fin du retour HTML.


# Enveloppe un contenu dans la grande fenêtre StyleMenu centrée sur 960 x 540.
def _fenetre(titre: str, droite_titre: str, corps: str, bas: str) -> str:    # Gabarit de fenêtre commune aux 3 propositions.
	boite = (                                                                # Grande fenêtre centrée aux couleurs du sac.
		f'<div style="position:absolute;left:34px;right:34px;top:24px;'      # Marges extérieures dans le 960 x 540.
		f'bottom:24px;background:{FOND};border:2px solid {BORD_OR};'         # Fond sombre et bord doré.
		f'border-radius:8px;padding:14px 18px;display:flex;'                 # Padding interne et disposition verticale.
		f'flex-direction:column;justify-content:space-between;gap:10px">'    # Répartit titre, corps et barre du bas.
		f'<div style="display:flex;justify-content:space-between;'           # Barre d'en-tête de la fenêtre.
		f'align-items:center;border-bottom:1px solid {BORD};'                # Ligne de séparation sous le titre.
		f'padding-bottom:8px">'                                              # Espace sous le titre.
		f'<b style="font-size:18px;color:{OR}">{titre}</b>'                  # Titre doré bien visible.
		f'<span style="font-size:13px;color:{TEXTE_PALE}">{droite_titre}</span>'   # Indication de droite.
		f'</div>'                                                            # Fin de l'en-tête.
		f'<div style="flex:1;min-height:0;display:flex;'                     # Zone centrale qui occupe l'espace libre.
		f'flex-direction:column;justify-content:center;gap:10px">'           # Centre verticalement les réglages.
		f'{corps}</div>'                                                     # Contenu propre à chaque proposition.
		f'{bas}</div>'                                                       # Barre du bas avec les boutons.
	)                                                                        # Fin de la fenêtre.
	return _decor(boite)                                                     # Pose la fenêtre sur le décor du jeu.


# Proposition A : une page à la fois (Écran -> Texte & Luminosité -> Son & Caméra) avec Suivant.
def _maquette_a() -> str:                                                    # Étape 1 affichée en exemple avec fil d'étapes en haut.
	etapes = (                                                               # Barre des 3 étapes en haut du corps.
		f'<div style="display:grid;grid-template-columns:repeat(3,1fr);'     # 3 pastilles de largeur égale.
		f'gap:8px">'                                                         # Écart entre les étapes.
		f'<div style="padding:7px 10px;border-radius:6px;text-align:center;' # Étape 1 active.
		f'background:{CASE_VIVE};border:2px solid {OR};color:{OR};'          # Mise en valeur dorée.
		f'font-size:13px;font-weight:700">1. Écran</div>'                    # Libellé étape 1.
		f'<div style="padding:7px 10px;border-radius:6px;text-align:center;' # Étape 2 à venir.
		f'background:{CASE};border:1px solid {BORD};color:{TEXTE_PALE};'     # Aspect discret.
		f'font-size:13px">2. Texte &amp; Luminosité</div>'                   # Libellé étape 2.
		f'<div style="padding:7px 10px;border-radius:6px;text-align:center;' # Étape 3 à venir.
		f'background:{CASE};border:1px solid {BORD};color:{TEXTE_PALE};'     # Aspect discret.
		f'font-size:13px">3. Son &amp; Caméra</div>'                         # Libellé étape 3.
		f'</div>'                                                            # Fin de la barre d'étapes.
	)                                                                        # Fin etapes.
	reglage_1 = _bloc_bascule(                                               # Premier réglage d'écran : plein écran ou fenêtre.
		"Mode d'affichage",                                                  # Titre du réglage.
		"Plein écran",                                                       # Choix 1.
		"Fenêtré",                                                           # Choix 2.
		True,                                                                # Plein écran sélectionné.
		actif=False,                                                         # Ligne non focalisée ici.
	)                                                                        # Fin reglage_1.
	reglage_2 = _curseur_crans(                                              # Deuxième réglage : taille de l'écran.
		"Taille de l'écran",                                                 # Titre du réglage.
		"1920 × 1080 (cran 4 / 5)",                                          # Valeur actuelle.
		5,                                                                   # 5 tailles proposées.
		3,                                                                   # 4e cran sélectionné.
		"1280 × 720",                                                        # Borne gauche.
		"1600 × 900",                                                        # Repère central.
		"2560 × 1440",                                                       # Borne droite.
		actif=True,                                                          # Réglage actuellement sélectionné.
	)                                                                        # Fin reglage_2.
	reglage_3 = _curseur_crans(                                              # Troisième réglage : hauteur / marge de l'écran.
		"Hauteur de l'image",                                                # Titre du réglage.
		"100 % (plein cadre)",                                               # Valeur actuelle.
		5,                                                                   # 5 crans de hauteur.
		4,                                                                   # Plein cadre par défaut.
		"90 %",                                                              # Borne gauche.
		"95 %",                                                              # Repère central.
		"100 %",                                                             # Borne droite.
		actif=False,                                                         # Ligne secondaire.
	)                                                                        # Fin reglage_3.
	corps = f"{etapes}{reglage_1}{reglage_2}{reglage_3}"                     # Empile les étapes et les 3 gros réglages.
	bas = _barre_bas(                                                        # Barre de navigation en bas.
		"Passer les réglages",                                               # Permet d'aller vite au menu.
		"Suivant : Texte & Luminosité ▶",                                    # Passe à la page 2.
		"Étape 1 sur 3 · modifiable plus tard dans Échap › Réglages",        # Rappel rassurant.
	)                                                                        # Fin bas.
	return _fenetre("Premier lancement · Bienvenue dans Odyssey", "Page 1 / 3", corps, bas)   # Assemble la maquette A.


# Proposition B : tout sur une seule page en grosses lignes (2 colonnes lisibles).
def _maquette_b() -> str:                                                    # Tous les réglages visibles d'un seul coup.
	col_g = (                                                                # Colonne de gauche : écran et luminosité.
		f'<div style="display:flex;flex-direction:column;gap:8px">'          # Empile 3 gros blocs à gauche.
		f'{_bloc_bascule("Plein écran", "Activé", "Fenêtré", True)}'         # Plein écran Activé / Fenêtré.
		f'{_curseur_crans("Taille & hauteur d\'écran", "1920 × 1080", 5, 3, "1280×720", "1600×900", "2560×1440")}'   # Taille écran.
		f'{_curseur_crans("Luminosité", "Normal (3 / 5)", 5, 2, "Sombre", "Normal", "Clair")}'   # Luminosité à 5 crans.
		f'</div>'                                                            # Fin colonne gauche.
	)                                                                        # Fin col_g.
	col_d = (                                                                # Colonne de droite : texte, son et zoom caméra.
		f'<div style="display:flex;flex-direction:column;gap:8px">'          # Empile 3 gros blocs à droite.
		f'{_curseur_crans("Taille du texte", "Grand (3 / 5)", 5, 2, "Petit", "Normal", "Très grand")}'   # Taille texte.
		f'{_curseur_crans("Volume général (son)", "80 % (4 / 5)", 6, 4, "Muet", "50 %", "100 %")}'   # Son principal.
		f'{_curseur_crans("Zoom de la caméra", "Proche (2 / 6)", 6, 1, "Très proche", "Normal", "Large", actif=True)}'   # Zoom A.
		f'</div>'                                                            # Fin colonne droite.
	)                                                                        # Fin col_d.
	corps = (                                                                # Grille 2 colonnes de grosses lignes lisibles.
		f'<div style="display:grid;grid-template-columns:1fr 1fr;gap:12px">' # Deux colonnes égales.
		f'{col_g}{col_d}</div>'                                              # Place les 6 réglages d'un coup.
	)                                                                        # Fin corps.
	bas = _barre_bas(                                                        # Barre du bas avec action finale directe.
		"Tout par défaut",                                                   # Remet les réglages d'origine.
		"Valider et commencer ▶",                                            # Lance directement le jeu.
		"Modifiable à tout moment dans Échap › Réglages",                    # Rappel discret.
	)                                                                        # Fin bas.
	return _fenetre("Premier lancement · Tous les réglages", "1 seule page", corps, bas)   # Assemble la maquette B.


# Proposition C : mire de réglage de l'écran (cadre à ajuster + image test de luminosité façon GTA) puis le reste.
def _maquette_c() -> str:                                                    # Étape visuelle façon GTA avant le jeu.
	mire_ecran = (                                                           # Colonne gauche : cadre ajustable sur vraie image du jeu.
		f'<div style="background:{CASE};border:1px solid {BORD_OR};'         # Panneau de la mire d'écran.
		f'border-radius:6px;padding:10px 12px;display:flex;'                 # Marges internes et empilement.
		f'flex-direction:column;gap:8px">'                                   # Écart entre titre, mire et curseur.
		f'<div style="display:flex;justify-content:space-between;'           # En-tête du bloc mire.
		f'align-items:center">'                                              # Alignement vertical.
		f'<b style="font-size:15px;color:{OR}">1. Cadre de l\'écran</b>'     # Titre du bloc mire.
		f'<span style="font-size:12px;color:{TEXTE_PALE}">Plein écran : Activé</span>'   # Rappel du mode.
		f'</div>'                                                            # Fin en-tête mire.
		f'<div style="position:relative;height:155px;border-radius:4px;'     # Zone 16:9 montrant le cadre de zone sûre.
		f'overflow:hidden;border:1px solid {BORD};background:{NOIR}">'       # Cadre de l'aperçu.
		f'<img src="images/premier_lancement/fond_jeu.png" alt="Mire écran" '   # Vraie capture du jeu.
		f'style="width:100%;height:100%;object-fit:cover;image-rendering:pixelated">'   # Pixels nets.
		f'<div style="position:absolute;inset:10px;border:2px dashed {OR};'  # Cadre doré à ajuster aux bords de l'écran.
		f'border-radius:3px;display:flex;align-items:center;'                # Centre les repères d'ajustement.
		f'justify-content:center;background:rgba(18,15,26,0.35)">'           # Léger voile pour lire la consigne.
		f'<span style="background:{NOIR};border:1px solid {BORD_OR};'        # Étiquette centrale de la mire.
		f'padding:5px 10px;border-radius:4px;font-size:12px;color:{OR}">'   # Texte lisible au centre.
		f'◀ ▶ ▲ ▼ Ajuster les bords au cadre de votre écran</span>'          # Explication directe façon console/GTA.
		f'</div>'                                                            # Fin du cadre de zone sûre.
		f'<div style="position:absolute;top:6px;left:6px;width:12px;height:12px;'   # Coin haut-gauche doré.
		f'border-top:3px solid {OR};border-left:3px solid {OR}"></div>'      # Équerre haut-gauche.
		f'<div style="position:absolute;top:6px;right:6px;width:12px;height:12px;'   # Coin haut-droite doré.
		f'border-top:3px solid {OR};border-right:3px solid {OR}"></div>'     # Équerre haut-droite.
		f'<div style="position:absolute;bottom:6px;left:6px;width:12px;height:12px;'   # Coin bas-gauche doré.
		f'border-bottom:3px solid {OR};border-left:3px solid {OR}"></div>'   # Équerre bas-gauche.
		f'<div style="position:absolute;bottom:6px;right:6px;width:12px;height:12px;'   # Coin bas-droite doré.
		f'border-bottom:3px solid {OR};border-right:3px solid {OR}"></div>'  # Équerre bas-droite.
		f'</div>'                                                            # Fin de l'aperçu mire.
		f'{_curseur_crans("Taille & hauteur", "1920 × 1080 · 100 %", 5, 4, "90 %", "95 %", "100 %", actif=True)}'   # Curseur lié.
		f'</div>'                                                            # Fin du panneau gauche.
	)                                                                        # Fin mire_ecran.
	mire_lumi = (                                                            # Colonne droite : image test luminosité + suite.
		f'<div style="background:{CASE};border:1px solid {BORD};'            # Panneau droit de luminosité.
		f'border-radius:6px;padding:10px 12px;display:flex;'                 # Marges internes et empilement.
		f'flex-direction:column;gap:8px">'                                   # Écart entre image test, curseur et note.
		f'<b style="font-size:15px;color:{OR}">2. Test de luminosité</b>'    # Titre du bloc luminosité.
		f'<div style="display:grid;grid-template-columns:repeat(3,1fr);'     # 3 bandes de luminosité sur la même capture.
		f'height:96px;border-radius:4px;overflow:hidden;border:1px solid {BORD}">'   # Boîte des 3 niveaux.
		f'<div style="position:relative;overflow:hidden">'                   # Bande 1 : trop sombre.
		f'<img src="images/premier_lancement/fond_jeu.png" alt="Sombre" '    # Capture assombrie.
		f'style="width:100%;height:100%;object-fit:cover;filter:brightness(0.35)">'   # Luminosité faible.
		f'<span style="position:absolute;bottom:4px;left:6px;font-size:11px;color:{TEXTE_PALE}">Sombre</span></div>'   # Légende.
		f'<div style="position:relative;overflow:hidden;border-left:2px solid {OR};border-right:2px solid {OR}">'   # Bande 2 : idéale.
		f'<img src="images/premier_lancement/fond_jeu.png" alt="Idéal" '     # Capture juste visible.
		f'style="width:100%;height:100%;object-fit:cover;filter:brightness(0.85)">'   # Luminosité conseillée.
		f'<span style="position:absolute;bottom:4px;left:6px;font-size:11px;color:{OR};font-weight:700">Idéal ★</span></div>'   # Légende.
		f'<div style="position:relative;overflow:hidden">'                   # Bande 3 : trop claire.
		f'<img src="images/premier_lancement/fond_jeu.png" alt="Clair" '     # Capture trop claire.
		f'style="width:100%;height:100%;object-fit:cover;filter:brightness(1.35)">'   # Luminosité forte.
		f'<span style="position:absolute;bottom:4px;left:6px;font-size:11px;color:{TEXTE_PALE}">Clair</span></div>'   # Légende.
		f'</div>'                                                            # Fin des 3 bandes.
		f'<span style="font-size:12px;color:{TEXTE_PALE}">'                  # Consigne façon GTA.
		f'Réglez jusqu\'à bien voir le héros dans l\'ombre.</span>'          # Explication simple.
		f'{_curseur_crans("Luminosité", "Normal (3 / 5)", 5, 2, "Sombre", "Normal", "Clair")}'   # Curseur luminosité.
		f'<div style="background:{NOIR};border:1px solid {BORD};border-radius:5px;'   # Rappel de l'étape suivante.
		f'padding:6px 10px;font-size:12px;color:{TEXTE_PALE}">'              # Style discret.
		f'Ensuite : <b style="color:{TEXTE}">Texte, Son &amp; Zoom caméra</b></div>'   # Annonce la suite.
		f'</div>'                                                            # Fin du panneau droit.
	)                                                                        # Fin mire_lumi.
	corps = (                                                                # Grille 2 colonnes : mire d'écran + test luminosité.
		f'<div style="display:grid;grid-template-columns:1.15fr 1fr;gap:12px">'   # Colonne mire un peu plus large.
		f'{mire_ecran}{mire_lumi}</div>'                                     # Assemble les deux mires.
	)                                                                        # Fin corps.
	bas = _barre_bas(                                                        # Barre du bas.
		"Passer la mire",                                                    # Permet de sauter la mire.
		"Valider l'écran · Suivant ▶",                                       # Passe au reste (texte, son, zoom).
		"Mire visuelle d'écran et de luminosité avant la suite des réglages",   # Résumé en bas.
	)                                                                        # Fin bas.
	return _fenetre("Premier lancement · Réglage visuel de l'écran", "Mire + Suite", corps, bas)   # Assemble la maquette C.


# Enveloppe une maquette 960 x 540 dans le cadre réduit du site des choix.
def _cadre(maquette: str) -> str:                                            # Applique la mise à l'échelle CSS du site.
	return f'<div class="cadre"><div class="echelle">{maquette}</div></div>' # Même classe que les autres pages du site.


# Renvoie la page « Premier lancement : régler avant de jouer » pour le site des choix.
def pages() -> list:                                                         # Point d'entrée lu par fabriquer_choix.py.
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C.
		"id": "premier_lancement",                                           # Clé unique demandée pour la page.
		"nom": "Premier lancement",                                          # Nom court dans l'onglet du site.
		"titre": "Premier lancement : régler avant de jouer",                # Grand titre en haut de la page.
		"intro": (                                                           # Rappel de la demande et des choix déjà validés.
			"Demande d'Issouf (18/12) : au tout premier lancement, régler l'écran "   # Demande de départ.
			"(taille, hauteur, plein écran), la taille du texte, le son, la luminosité "   # Tous les réglages demandés.
			"et le zoom de la caméra avant de commencer. Tous les curseurs reprennent "   # Rappel du choix zoom A.
			"le style « curseur à crans » (proposition A) dans les couleurs du sac."   # Rappel StyleMenu.
		),                                                                   # Fin du champ intro.
		"choisir": [                                                         # Les trois façons de présenter ce premier lancement.
			p(                                                               # Proposition A.
				"A",                                                         # Lettre A.
				"Une page à la fois avec Suivant",                           # Titre court A.
				"Ce qui est bien : très aéré, gros et facile à lire ; on règle un thème "   # Point fort A.
				"à la fois (Écran, puis Texte & Luminosité, puis Son & Caméra). "   # Suite point fort A.
				"Ce qui est moins bien : demande trois clics « Suivant » avant de jouer.",   # Point faible A.
				_cadre(_maquette_a()),                                       # Maquette HTML A.
			),                                                               # Fin proposition A.
			p(                                                               # Proposition B.
				"B",                                                         # Lettre B.
				"Tout sur une seule page en grosses lignes",                 # Titre court B.
				"Ce qui est bien : tous les réglages sont visibles d'un seul coup, "   # Point fort B.
				"un seul clic « Valider et commencer » suffit. "             # Suite point fort B.
				"Ce qui est moins bien : écran plus rempli avec 6 gros blocs à la fois.",   # Point faible B.
				_cadre(_maquette_b()),                                       # Maquette HTML B.
			),                                                               # Fin proposition B.
			p(                                                               # Proposition C.
				"C",                                                         # Lettre C.
				"Mire d'écran et luminosité (façon GTA) puis le reste",      # Titre court C.
				"Ce qui est bien : on voit en direct le cadre de l'écran et la luminosité "   # Point fort C.
				"sur le vrai jeu avant de régler Texte, Son et Caméra. "     # Suite point fort C.
				"Ce qui est moins bien : ajoute une étape visuelle en plus pour l'écran.",   # Point faible C.
				_cadre(_maquette_c()),                                       # Maquette HTML C.
			),                                                               # Fin proposition C.
		],                                                                   # Fin de la liste choisir.
	}]                                                                       # Fin de la page unique.
