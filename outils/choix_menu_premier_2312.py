# choix_menu_premier_2312.py : maquettes du 23/12 pour le menu du TOUT PREMIER lancement (A, B, C),
# planche d'exemples « selon le lieu », et page « menu_paysages » (B, C + D à I à plusieurs choix possibles).

from PIL import Image                                                        # Sert à fabriquer les GIF animés et la planche 2x2.
import fabriquer_choix as f                                                  # Gabarits communs du site des choix.

DOSSIER_CAPTURES = f.RACINE / "captures" / "maquettes_menu_premier"          # Dossier des captures A, B, C (1280 x 720).
DOSSIER_PAYSAGES = f.RACINE / "captures" / "maquettes_menu_paysages"         # Dossier des captures D à I (1280 x 720).
DOSSIER_DEST = f.IMAGES / "menu_premier"                                     # Dossier cible des images du premier lancement.
DOSSIER_DEST_PAYSAGES = f.IMAGES / "menu_paysages"                           # Dossier cible des images des paysages D à I.


# Fabrique un GIF animé 960 x 540 à partir de 8 captures numérotées 01 à 08.
def _fabriquer_gif(dossier_src, nom_base: str, dest) -> None:
	cadres = []                                                              # Liste des 8 images de la séquence animée.
	for idx in range(1, 9):                                                  # Parcourt les 8 captures numérotées 01 à 08 :
		src = dossier_src / f"{nom_base}_{idx:02d}.png"                      #   chemin de l'image source.
		if src.exists():                                                     #   vérifie que l'image existe sur disque.
			im = Image.open(src).convert("RGBA")                             #   ouvre la capture en couleur.
			im = im.resize((960, 540), Image.NEAREST)                        #   met à la taille exacte du site des choix.
			cadres.append(im.convert("P", palette=Image.ADAPTIVE))           #   convertit en palette nette pour le GIF.
	if cadres:                                                               # Si les images animées sont prêtes :
		cadres[0].save(                                                      #   enregistre le GIF animé en boucle infinie.
			dest,
			save_all=True,
			append_images=cadres[1:],
			duration=250,
			loop=0,
		)


# Fabrique les GIF animés (A, B, C et D à I) et la planche 2x2 « selon le lieu » pour le site des choix.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible menu_premier.
	DOSSIER_DEST_PAYSAGES.mkdir(parents=True, exist_ok=True)                 # Crée le dossier cible menu_paysages.
	for lettre in ("a", "b", "c"):                                           # Traite chacune des trois maquettes A, B, C :
		_fabriquer_gif(DOSSIER_CAPTURES, f"premier_{lettre}", DOSSIER_DEST / f"premier_{lettre}.gif")
	for lettre in ("d", "e", "f", "g", "h", "i"):                            # Traite chacun des 6 nouveaux paysages D à I :
		_fabriquer_gif(DOSSIER_PAYSAGES, f"premier_{lettre}", DOSSIER_DEST_PAYSAGES / f"premier_{lettre}.gif")

	planche = Image.new("RGBA", (960, 540), (12, 10, 18, 255))               # Planche 2x2 des 4 lieux avec Continuer.
	lieux = [                                                                # Grille (colonne, ligne, fichier source) :
		(0, 0, "lieu_valcreux.png"),
		(1, 0, "lieu_champs.png"),
		(0, 1, "lieu_lisiere.png"),
		(1, 1, "lieu_feu.png"),
	]
	for col, lig, nom in lieux:                                              # Colle chaque vignette 480 x 270 sur la planche :
		src = DOSSIER_CAPTURES / nom                                         #   chemin de la capture Godot.
		if src.exists():                                                     #   si la capture existe :
			vignette = Image.open(src).convert("RGBA").resize((480, 270), Image.NEAREST)
			planche.paste(vignette, (col * 480, lig * 270))                  #   place dans sa case 2x2.
	planche.save(DOSSIER_DEST / "planche_lieux.png")                         # Enregistre la planche complète.


# Affiche le GIF animé d'une maquette dans le cadre standard 960 x 540 du site des choix.
def _maquette(lettre: str, dossier: str = "menu_premier") -> str:
	return f.ecran_photo(f"{dossier}/premier_{lettre}.gif", "", voile=0)     # Affiche l'animation nette sans voile ajouté.


# Renvoie les pages « Premier lancement » et « Paysages premier lancement » pour le site des choix.
def pages() -> list:
	p = lambda *a: f.proposition(*a)                                         # Raccourci pour créer une proposition.
	planche_html = (                                                         # Aperçu de la planche « selon le lieu » dans l'intro.
		'<div style="margin-top:12px">'
		'<strong>Exemples du menu avec sauvegarde (« selon le lieu, l\'heure et la météo ») :</strong>'
		'<div style="margin-top:6px">'
		+ f.ecran_photo("menu_premier/planche_lieux.png", "", voile=0)
		+ '</div></div>'
	)
	page_premier = {                                                         # Page historique A, B, C (conservée).
		"id": "menu_premier",                                                # Clé unique de la page dans le site des choix.
		"nom": "Premier lancement",                                          # Nom affiché dans le menu du site.
		"titre": "Menu du tout premier lancement (sans sauvegarde)",         # Grand titre en haut de la page.
		"intro": (                                                           # Résumé des règles et conseil final + planche lieux.
			"Premier lancement (aucune sauvegarde) : seulement Nouvelle partie, Réglages, Quitter et un petit Développeur, "
			"sans rien dévoiler de Sept ni de la suite. Style cinéma calme : premier plan sombre, sujet éclairé, un mouvement fort. "
			"Conseil : choisir A (« La route de Valcreux ») qui pose le voyage dès la première seconde sans rien révéler."
			+ planche_html
		),
		"choisir": [                                                         # Les trois propositions A, B, C.
			p(
				"A",
				"La route de Valcreux (aube, voyageur à la lanterne, corbeaux)",
				"Avantage : lance tout de suite l'invitation au voyage (la route qui descend vers le village dans la brume de l'aube, "
				"la lanterne chaude qui éclaire le héros, les corbeaux qui s'envolent). "
				"Défaut : on ne voit pas encore la maison familiale ni l'aspect mystérieux des ruines. "
				"Conseil : meilleur choix d'ouverture, sobre, lisible et fidèle au début de l'histoire.",
				_maquette("a"),
			),
			p(
				"B",
				"La maison d'Aldren (nuit, fenêtre allumée, fumée et lucioles)",
				"Avantage : ambiance intime et rassurante avant l'aventure (seule fenêtre dorée dans la nuit, fumée de cheminée, "
				"feuilles d'automne et lucioles). "
				"Défaut : très calme et statique par rapport à une scène de route ou de mystère. "
				"Conseil : parfait si tu veux un premier écran chaleureux centré sur le foyer d'Aldren.",
				_maquette("b"),
			),
			p(
				"C",
				"La crypte endormie (ruines, racines, lueur verte qui bat)",
				"Avantage : intrigue immédiatement grâce au contraste entre la forêt sombre et le battement vert au fond des ruines. "
				"Défaut : donne un ton plus sombre/donjon dès le premier lancement que l'ambiance village de Valcreux. "
				"Conseil : à retenir si tu veux installer le mystère du monde avant même le prologue.",
				_maquette("c"),
			),
		],
	}
	page_paysages = {                                                        # Nouvelle page à plusieurs choix possibles (B, C + D à I).
		"id": "menu_paysages",                                               # Clé unique inscrite dans fabriquer_choix.py.
		"nom": "Paysages premier lancement",                                 # Nom affiché dans le menu du site.
		"titre": "Paysages du tout premier lancement (tirés au hasard)",     # Grand titre en haut de la page.
		"multi": True,                                                       # Permet de cocher plusieurs paysages à la fois.
		"intro": (                                                           # Explication de la décision du 23/12 et consigne multi-choix.
			"Décision du 23/12 : B (maison d'Aldren) et C (crypte endormie) sont gardées ; A est retirée car le héros n'est pas encore créé "
			"(jamais le héros, ni Sept, ni aucun personnage principal). Voici 6 nouveaux paysages (D à I), chacun avec une heure, une couleur "
			"et un mouvement fort différents, tirés au hasard au premier lancement. Tu peux en choisir plusieurs ci-dessous."
		),
		"choisir": [                                                         # Les 8 paysages disponibles (B, C + D..I).
			p(
				"B",
				"La maison d'Aldren (nuit bleue, fenêtre dorée, fumée et lucioles)",
				"Gardée du 23/12 : foyer chaleureux et intime dans la nuit bleue, feuilles d'automne et lucioles.",
				_maquette("b"),
			),
			p(
				"C",
				"La crypte endormie (sous-bois sombre, racines, lueur verte qui bat)",
				"Gardée du 23/12 : ruines envahies de racines et battement émeraude mystérieux au fond de l'arche.",
				_maquette("c"),
			),
			p(
				"D",
				"Le pont de Valcreux à l'aube (brume sur la rivière, moineaux)",
				"Aube rose et dorée : pont de bois au-dessus de la rivière embrumée et volée de moineaux qui s'envolent.",
				_maquette("d", "menu_paysages"),
			),
			p(
				"E",
				"Les champs de blé au soleil couchant (vagues de vent, épouvantail)",
				"Soleil couchant ambre et cuivré : vagues de vent qui traversent les épis dorés autour d'un épouvantail.",
				_maquette("e", "menu_paysages"),
			),
			p(
				"F",
				"Un lac la nuit (pleine lune reflétée, nénuphars et lucioles)",
				"Nuit argentée : pleine lune qui scintille sur l'eau calme entre les nénuphars et les lucioles.",
				_maquette("f", "menu_paysages"),
			),
			p(
				"G",
				"La place du marché sous l'orage (pluie, éclairs, lanternes, personne)",
				"Nuit d'orage bleu-ardoise : place déserte sous l'averse, éclairs brefs et lanternes qui se balancent.",
				_maquette("g", "menu_paysages"),
			),
			p(
				"H",
				"Un camp abandonné en forêt (braises, tente, épée plantée, yeux)",
				"Nuit noire de sous-bois : braises rougeoyantes, tente en toile, épée plantée et yeux brillants dans l'ombre.",
				_maquette("h", "menu_paysages"),
			),
			p(
				"I",
				"Un loup seul sur un rocher devant la lune",
				"Nuit glaciale bleu-indigo : silhouette de loup perchée sur un rocher devant une grande pleine lune.",
				_maquette("i", "menu_paysages"),
			),
		],
	}
	return [page_premier]                                                    # Remettre page_paysages quand D à I seront retouchés (outils/g_paysages_retouches.txt).
