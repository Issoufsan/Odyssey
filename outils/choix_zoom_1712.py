# choix_zoom_1712.py : maquettes du 17/12 pour « Zoom de la caméra » (propositions A, B, C).

import fabriquer_choix as f                                                  # Couleurs et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "zoom_camera"                                      # Dossier cible des captures copiées pour cette page.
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


# Copie la capture de fond du jeu dans images/zoom_camera/.
def images() -> None:                                                        # Fonction appelée par fabriquer_choix.py pour préparer les images.
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	if CAPTURE_FOND.exists():                                                # Vérifie que la capture existe bien dans captures/.
		(DOSSIER_DEST / "fond_jeu.png").write_bytes(CAPTURE_FOND.read_bytes())   # Copie l'image vers le site des choix.


# Renvoie le fond du jeu en 960 x 540 recouvert du voile sombre.
def _decor(contenu: str) -> str:                                             # Place la maquette sur un vrai décor du jeu assombri.
	fond_img = (                                                             # Vraie capture du jeu étirée dans le cadre 960 x 540.
		'<img src="images/zoom_camera/fond_jeu.png" alt="Décor du jeu" '     # Chemin relatif vers l'image copiée.
		'style="position:absolute;inset:0;width:100%;height:100%;'           # Remplit tout l'écran de jeu.
		'object-fit:cover;image-rendering:pixelated">'                       # Garde les pixels nets sans flou.
	)                                                                        # Fin de la balise image de fond.
	voile = f'<div style="position:absolute;inset:0;background:{VOILE}"></div>'   # Voile sombre derrière l'interface.
	return f.ecran(fond_img + voile + contenu, NOIR, voile=False)          # Assemble l'écran sans double voile.


# Dessine une vignette montrant ce que voit le joueur à un cran donné (proche, normal ou large).
def _vignette_cran(nom: str, detail: str, zoom: float, actif: bool) -> str:   # Crée un aperçu visuel du champ de vision.
	bord = OR if actif else BORD                                             # Bord doré pour le cran « Proche » choisi par défaut.
	fond = CASE_VIVE if actif else CASE                                      # Fond légèrement plus vif pour le cran actif.
	couleur_nom = OR if actif else TEXTE                                     # Titre doré pour le cran actif.
	badge = " (défaut)" if actif else ""                                     # Indique le réglage de départ du jeu.
	return (                                                                 # Carte contenant la vignette zoomée et sa légende.
		f'<div style="background:{fond};border:2px solid {bord};'            # Cadre de la vignette.
		f'border-radius:6px;padding:6px 8px;display:flex;gap:10px;'          # Alignement horizontal image + texte.
		f'align-items:center">'                                              # Centre verticalement le texte à côté de l'image.
		f'<div style="width:168px;height:94px;overflow:hidden;'              # Fenêtre fixe 16:9 pour comparer les cadrages.
		f'border:1px solid {BORD};border-radius:4px;flex-shrink:0;'          # Bord discret autour de l'aperçu.
		f'position:relative;background:{NOIR}">'                             # Fond noir si l'image bouge.
		f'<img src="images/zoom_camera/fond_jeu.png" alt="{nom}" '           # Même capture du jeu pour les 3 crans.
		f'style="width:100%;height:100%;object-fit:cover;'                   # Remplit la vignette avant zoom.
		f'image-rendering:pixelated;transform:scale({zoom});'                # Grossit plus ou moins selon le cran de caméra.
		f'transform-origin:50% 54%">'                                        # Centre le zoom sur le personnage au milieu.
		f'</div>'                                                            # Fin de la boîte image.
		f'<div style="display:flex;flex-direction:column;gap:3px">'          # Colonne de texte à droite de l'image.
		f'<b style="font-size:14px;color:{couleur_nom}">{nom}{badge}</b>'    # Nom du cran (Proche, Normal, Large).
		f'<span style="font-size:12px;color:{TEXTE_PALE};line-height:1.35">' # Légende courte de ce qu'on voit.
		f'{detail}</span>'                                                   # Description du champ de vision.
		f'</div></div>'                                                      # Fin de la légende et de la carte.
	)                                                                        # Fin du retour HTML.


# Construit le panneau de droite montrant ce que voit le joueur à 3 crans (proche, normal, large).
def _panneau_apercu() -> str:                                                # Colonne droite commune aux trois propositions.
	v_proche = _vignette_cran(                                               # Premier aperçu : caméra proche au départ.
		"Proche",                                                            # Nom du cran proche.
		"Héros grand et détaillé, ambiance immersive (~15 × 8 cases).",       # Ce que voit le joueur.
		1.55,                                                                # Zoom fort sur la capture.
		True,                                                                # Cran actif par défaut.
	)                                                                        # Fin de la vignette proche.
	v_normal = _vignette_cran(                                               # Deuxième aperçu : caméra intermédiaire.
		"Normal",                                                            # Nom du cran normal.
		"Équilibre entre détails et repères autour (~20 × 11 cases).",       # Ce que voit le joueur.
		1.25,                                                                # Zoom moyen sur la capture.
		False,                                                               # Non actif par défaut.
	)                                                                        # Fin de la vignette normale.
	v_large = _vignette_cran(                                                # Troisième aperçu : caméra large.
		"Large",                                                             # Nom du cran large.
		"On voit loin le village et les chemins (~30 × 17 cases).",         # Ce que voit le joueur.
		1.0,                                                                 # Vue entière de la capture.
		False,                                                               # Non actif par défaut.
	)                                                                        # Fin de la vignette large.
	return (                                                                 # Colonne droite complète avec titre et 3 vignettes.
		f'<div style="background:{CASE};border:1px solid {BORD};'            # Panneau sombre aux couleurs du menu.
		f'border-radius:6px;padding:10px 12px;display:flex;'                 # Marges internes et empilement vertical.
		f'flex-direction:column;justify-content:space-between;gap:8px">'     # Répartit les 3 vignettes proprement.
		f'<div style="display:flex;justify-content:space-between;'           # Ligne d'en-tête du panneau droit.
		f'align-items:baseline">'                                            # Aligne le titre et la note.
		f'<b style="font-size:15px;color:{OR}">Ce que voit le joueur</b>'    # Titre du panneau d'aperçu.
		f'<span style="font-size:12px;color:{TEXTE_PALE}">3 crans sur 6</span>'   # Rappel du nombre de crans.
		f'</div>'                                                            # Fin de l'en-tête.
		f'{v_proche}{v_normal}{v_large}'                                     # Les trois aperçus empilés.
		f'</div>'                                                            # Fin du panneau droit.
	)                                                                        # Fin du retour HTML.


# Construit une ligne simple et non sélectionnée du menu Réglages pour situer le contexte.
def _ligne_reglage(nom: str, valeur: str) -> str:                            # Ligne secondaire du menu Réglages.
	return (                                                                 # Boîte discrète imitant les autres réglages.
		f'<div style="background:{CASE};border:1px solid {BORD};'            # Fond et bord d'une case standard.
		f'border-radius:6px;padding:8px 12px;display:flex;'                  # Alignement horizontal libellé / valeur.
		f'justify-content:space-between;align-items:center">'                # Espace entre le nom et la valeur.
		f'<span style="font-size:14px;color:{TEXTE_PALE}">{nom}</span>'      # Nom du réglage secondaire.
		f'<span style="font-size:13px;color:{ETEINT}">{valeur}</span>'       # Valeur actuelle discrète.
		f'</div>'                                                            # Fin de la ligne.
	)                                                                        # Fin du retour HTML.


# Assemble la fenêtre Échap > Réglages (à gauche) et l'aperçu 3 crans (à droite).
def _fenetre_reglages(bloc_zoom: str, note_bas: str) -> str:                 # Gabarit commun aux propositions A, B et C.
	col_gauche = (                                                           # Colonne gauche : les réglages du jeu.
		f'<div style="display:flex;flex-direction:column;gap:10px;'          # Empile les lignes de réglages.
		f'justify-content:space-between">'                                   # Répartit la hauteur disponible.
		f'<div style="display:flex;flex-direction:column;gap:10px">'         # Groupe des réglages en haut.
		f'{bloc_zoom}'                                                       # Le réglage « Zoom de la caméra » (A, B ou C).
		f'{_ligne_reglage("Taille du texte", "Normal")}'                     # Autre réglage réel du menu.
		f'{_ligne_reglage("Plein écran", "Activé")}'                         # Autre réglage réel du menu.
		f'{_ligne_reglage("Musique", "80 %")}'                               # Autre réglage réel du menu.
		f'</div>'                                                            # Fin du groupe des réglages.
		f'<div style="font-size:12px;color:{TEXTE_PALE};padding:4px 2px">'   # Petite note d'aide en bas à gauche.
		f'{note_bas}</div>'                                                  # Texte d'aide selon la proposition.
		f'</div>'                                                            # Fin de la colonne gauche.
	)                                                                        # Fin de col_gauche.
	fenetre = (                                                              # Grande fenêtre centrée style StyleMenu.
		f'<div style="position:absolute;left:34px;right:34px;top:24px;'      # Marges extérieures dans le 960 x 540.
		f'bottom:24px;background:{FOND};border:2px solid {BORD_OR};'         # Fond sombre et bord doré du jeu.
		f'border-radius:8px;padding:14px 16px;display:flex;'                 # Padding interne et disposition verticale.
		f'flex-direction:column;gap:12px">'                                  # Espace entre le titre et les deux colonnes.
		f'<div style="display:flex;justify-content:space-between;'           # Barre de titre de la fenêtre Réglages.
		f'align-items:center;border-bottom:1px solid {BORD};'                # Ligne de séparation discrète.
		f'padding-bottom:8px">'                                              # Espace sous le titre.
		f'<b style="font-size:18px;color:{OR}">Échap › Réglages</b>'         # Chemin exact dans le jeu.
		f'<span style="font-size:13px;color:{TEXTE_PALE}">'                  # Rappel de touche à droite.
		f'Échap : retour</span></div>'                                       # Fermeture de l'en-tête.
		f'<div style="display:grid;grid-template-columns:1fr 370px;'         # Deux colonnes : réglages à gauche, aperçus à droite.
		f'gap:14px;flex:1;min-height:0">'                                    # Remplit toute la hauteur restante.
		f'{col_gauche}{_panneau_apercu()}</div></div>'                       # Place les deux colonnes dans la fenêtre.
	)                                                                        # Fin de la fenêtre.
	return _decor(fenetre)                                                   # Pose la fenêtre sur le décor du jeu.


# Dessine la proposition A : un curseur à 6 crans du plus proche au plus large.
def _maquette_a() -> str:                                                    # Proposition A : barre à crans manipulable.
	crans = ("Très proche", "Proche", "Moyen", "Normal", "Éloigné", "Large") # 6 crans du plus proche au plus large.
	points = "".join(                                                        # Dessine les 6 encoches sur la piste du curseur.
		f'<div style="display:flex;flex-direction:column;align-items:center;'# Colonne verticale encoche + tiret.
		f'gap:4px">'                                                         # Petit écart entre le point et la barre.
		f'<div style="width:{"16px" if i == 1 else "10px"};'                 # Le cran actif (Proche, index 1) est plus gros.
		f'height:{"16px" if i == 1 else "10px"};border-radius:50%;'          # Forme ronde pour chaque cran.
		f'background:{OR if i == 1 else BORD};'                              # Couleur dorée pour le cran sélectionné.
		f'border:2px solid {TEXTE if i == 1 else NOIR}"></div>'              # Contour net autour du curseur actif.
		f'</div>'                                                            # Fin du point de cran.
		for i, _ in enumerate(crans)                                         # Boucle sur les 6 crans.
	)                                                                        # Fin des points du curseur.
	bloc = (                                                                 # Bloc complet du réglage Zoom en mode A.
		f'<div style="background:{CASE_VIVE};border:2px solid {OR};'         # Case sélectionnée avec bord doré.
		f'border-radius:6px;padding:12px 14px;display:flex;'                 # Padding et empilement vertical.
		f'flex-direction:column;gap:10px">'                                  # Espace entre le titre et le curseur.
		f'<div style="display:flex;justify-content:space-between;'           # Ligne du titre du réglage.
		f'align-items:center">'                                              # Aligne le titre et le nom du cran actif.
		f'<b style="font-size:15px;color:{OR}">▸ Zoom de la caméra</b>'      # Libellé actif du menu.
		f'<b style="font-size:14px;color:{TEXTE}">Proche (cran 2 / 6)</b>'   # Indique le cran actuel.
		f'</div>'                                                            # Fin de la ligne de titre.
		f'<div style="position:relative;display:flex;align-items:center;'    # Conteneur de la barre horizontale.
		f'justify-content:space-between;padding:4px 6px">'                   # Répartit les 6 points sur la largeur.
		f'<div style="position:absolute;left:12px;right:12px;height:4px;'    # Piste continue derrière les crans.
		f'background:{BORD};border-radius:2px"></div>'                       # Couleur de fond de la piste.
		f'<div style="position:absolute;left:12px;width:20%;height:4px;'     # Partie remplie jusqu'au cran 2.
		f'background:{OR};border-radius:2px"></div>'                         # Couleur dorée jusqu'au curseur.
		f'{points}</div>'                                                    # Pose les 6 crans par-dessus la piste.
		f'<div style="display:flex;justify-content:space-between;'           # Étiquettes aux deux bouts et au milieu.
		f'font-size:12px;color:{TEXTE_PALE}">'                               # Texte secondaire lisible.
		f'<span>Proche</span><span>Normal</span><span>Large</span></div>'    # Repères simples sous le curseur.
		f'</div>'                                                            # Fin du bloc zoom A.
	)                                                                        # Fin de bloc.
	return _fenetre_reglages(                                                # Renvoie l'écran complet A.
		bloc,                                                                # Passe le bloc curseur à crans.
		"Glisser avec la souris ou utiliser ◀ ▶ pour changer de cran.",      # Aide au clavier et à la souris.
	)                                                                        # Fin du retour A.


# Dessine la proposition B : deux boutons − / + avec barre de 6 crans au milieu.
def _maquette_b() -> str:                                                    # Proposition B : boutons − et +.
	jauges = "".join(                                                        # Petits rectangles montrant les 6 crans.
		f'<div style="flex:1;height:8px;border-radius:3px;'                 # Barre segmentée sur toute la largeur.
		f'background:{OR if i <= 1 else BORD}"></div>'                       # Doré jusqu'au cran 2 (Proche).
		for i in range(6)                                                    # 6 crans de zoom.
	)                                                                        # Fin des segments.
	btn = lambda signe: (                                                    # Fabrique un bouton − ou + au style du jeu.
		f'<div style="width:36px;height:34px;border-radius:6px;'             # Taille carrée facile à cliquer.
		f'background:{CASE};border:1px solid {BORD_OR};color:{OR};'          # Fond sombre et bord doré.
		f'display:flex;align-items:center;justify-content:center;'           # Centre le symbole.
		f'font-size:20px;font-weight:700">{signe}</div>'                     # Symbole − ou + bien lisible.
	)                                                                        # Fin du gabarit de bouton.
	bloc = (                                                                 # Bloc complet du réglage Zoom en mode B.
		f'<div style="background:{CASE_VIVE};border:2px solid {OR};'         # Case sélectionnée avec bord doré.
		f'border-radius:6px;padding:12px 14px;display:flex;'                 # Padding et empilement vertical.
		f'flex-direction:column;gap:10px">'                                  # Espace entre le titre et les boutons.
		f'<b style="font-size:15px;color:{OR}">▸ Zoom de la caméra</b>'      # Libellé actif du menu.
		f'<div style="display:flex;align-items:center;gap:10px">'            # Ligne avec −, valeur au centre, +.
		f'{btn("−")}'                                                        # Bouton pour rapprocher la caméra.
		f'<div style="flex:1;display:flex;flex-direction:column;gap:6px;'    # Zone centrale avec nom et segments.
		f'align-items:center">'                                              # Centre le nom du cran.
		f'<b style="font-size:15px;color:{TEXTE}">Proche (2 / 6)</b>'        # Nom du cran actif.
		f'<div style="width:100%;display:flex;gap:4px">{jauges}</div>'       # Les 6 segments sous le nom.
		f'</div>'                                                            # Fin de la zone centrale.
		f'{btn("+")}'                                                        # Bouton pour élargir la caméra.
		f'</div>'                                                            # Fin de la ligne de contrôle.
		f'<div style="display:flex;justify-content:space-between;'           # Rappel des deux sens sous les boutons.
		f'font-size:12px;color:{TEXTE_PALE}">'                               # Texte secondaire discret.
		f'<span>− Plus proche</span><span>+ Plus large</span></div>'         # Explique le sens de − et +.
		f'</div>'                                                            # Fin du bloc zoom B.
	)                                                                        # Fin de bloc.
	return _fenetre_reglages(                                                # Renvoie l'écran complet B.
		bloc,                                                                # Passe le bloc boutons − / +.
		"Cliquer − ou + (ou flèches ◀ ▶) pour passer d'un cran à l'autre.",  # Aide au clavier et à la souris.
	)                                                                        # Fin du retour B.


# Dessine la proposition C : une liste de noms cliquables (du plus proche au plus large).
def _maquette_c() -> str:                                                    # Proposition C : liste directe de noms.
	noms = (                                                                 # 6 crans nommés dans l'ordre croissant de champ.
		("Très proche", False),                                              # Cran 1 : très près du héros.
		("Proche", True),                                                    # Cran 2 : choix de départ.
		("Moyen", False),                                                    # Cran 3 : entre proche et normal.
		("Normal", False),                                                   # Cran 4 : vue classique.
		("Éloigné", False),                                                  # Cran 5 : vue reculée.
		("Large", False),                                                    # Cran 6 : vue la plus large.
	)                                                                        # Fin de la liste des crans.
	grille = "".join(                                                        # Grille 3 × 2 de boutons nommés.
		f'<div style="padding:8px 6px;border-radius:5px;text-align:center;'  # Bouton compact et centré.
		f'font-size:13px;background:{CASE_VIVE if actif else CASE};'         # Fond vif pour le choix actif.
		f'border:1px solid {OR if actif else BORD};'                         # Bord doré pour le choix actif.
		f'color:{OR if actif else TEXTE};'                                   # Texte doré pour le choix actif.
		f'font-weight:{"700" if actif else "400"}">'                         # Texte en gras si sélectionné.
		f'{"★ " if actif else ""}{nom}</div>'                                # Petite étoile sur le réglage choisi.
		for nom, actif in noms                                               # Boucle sur les 6 noms.
	)                                                                        # Fin de la grille de boutons.
	bloc = (                                                                 # Bloc complet du réglage Zoom en mode C.
		f'<div style="background:{CASE_VIVE};border:2px solid {OR};'         # Case sélectionnée avec bord doré.
		f'border-radius:6px;padding:12px 14px;display:flex;'                 # Padding et empilement vertical.
		f'flex-direction:column;gap:10px">'                                  # Espace entre le titre et la grille.
		f'<div style="display:flex;justify-content:space-between;'           # Ligne de titre du réglage.
		f'align-items:center">'                                              # Aligne titre et précision.
		f'<b style="font-size:15px;color:{OR}">▸ Zoom de la caméra</b>'      # Libellé actif du menu.
		f'<span style="font-size:12px;color:{TEXTE_PALE}">'                  # Indication de l'ordre des boutons.
		f'Du plus proche au plus large</span></div>'                         # Fin de l'en-tête.
		f'<div style="display:grid;grid-template-columns:repeat(3,1fr);'     # 3 colonnes × 2 lignes pour les 6 noms.
		f'gap:6px">{grille}</div>'                                           # Espace régulier entre les choix.
		f'</div>'                                                            # Fin du bloc zoom C.
	)                                                                        # Fin de bloc.
	return _fenetre_reglages(                                                # Renvoie l'écran complet C.
		bloc,                                                                # Passe le bloc liste de noms.
		"Cliquer directement le nom voulu (ou naviguer avec les flèches).",   # Aide au clavier et à la souris.
	)                                                                        # Fin du retour C.


# Enveloppe une maquette 960 x 540 dans le cadre réduit du site des choix.
def _cadre(maquette: str) -> str:                                            # Applique la mise à l'échelle CSS du site.
	return f'<div class="cadre"><div class="echelle">{maquette}</div></div>' # Même classe que les autres pages du site.


# Renvoie la page « Zoom de la caméra » pour le site des choix.
def pages() -> list:                                                         # Point d'entrée lu par fabriquer_choix.py.
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C.
		"id": "zoom_camera",                                                 # Clé unique demandée pour la page.
		"nom": "Zoom de la caméra",                                          # Nom court dans l'onglet du site.
		"titre": "Zoom de la caméra",                                        # Grand titre en haut de la page.
		"intro": (                                                           # Rappel des anciens choix déjà validés.
			"Décidé : caméra « proche » au départ pour plus d'immersion ; " # Premier choix rappelé.
			"zoom réglable à la main dans Échap › Réglages sur 5 ou 6 crans, "   # Deuxième choix rappelé.
			"du plus proche au plus large. À droite de chaque maquette : "    # Explique les 3 vignettes de droite.
			"ce que voit le joueur aux crans Proche, Normal et Large."       # Fin de l'introduction.
		),                                                                   # Fin du champ intro.
		"choisir": [                                                         # Les trois façons de régler le zoom.
			p(                                                               # Proposition A.
				"A",                                                         # Lettre A.
				"Curseur à crans",                                           # Titre court A.
				"Ce qui est bien : on voit d'un coup où on se situe entre Proche et Large, "   # Point fort A.
				"comme un curseur de volume. "                               # Suite point fort A.
				"Ce qui est moins bien : demande un clic précis sur le petit rond ou de glisser.",   # Point faible A.
				_cadre(_maquette_a()),                                       # Maquette HTML A.
			),                                                               # Fin proposition A.
			p(                                                               # Proposition B.
				"B",                                                         # Lettre B.
				"Boutons − / +",                                             # Titre court B.
				"Ce qui est bien : gros boutons faciles à cliquer, impossible de rater un cran, "   # Point fort B.
				"et la petite barre montre la progression. "                 # Suite point fort B.
				"Ce qui est moins bien : il faut cliquer plusieurs fois pour traverser tous les crans.",   # Point faible B.
				_cadre(_maquette_b()),                                       # Maquette HTML B.
			),                                                               # Fin proposition B.
			p(                                                               # Proposition C.
				"C",                                                         # Lettre C.
				"Liste de noms",                                             # Titre court C.
				"Ce qui est bien : tous les crans sont visibles et accessibles en un seul clic. "   # Point fort C.
				"Ce qui est moins bien : prend un peu plus de hauteur dans la fenêtre Réglages.",   # Point faible C.
				_cadre(_maquette_c()),                                       # Maquette HTML C.
			),                                                               # Fin proposition C.
		],                                                                   # Fin de la liste choisir.
	}]                                                                       # Fin de la page unique.
