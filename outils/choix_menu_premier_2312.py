# choix_menu_premier_2312.py : maquettes du 23/12 pour le menu du TOUT PREMIER lancement (A, B, C)
# et planche d'exemples « selon le lieu » (Valcreux matin, Champs soleil, Lisière pluie, Feu de camp nuit).

from PIL import Image                                                        # Sert à fabriquer les GIF animés et la planche 2x2.
import fabriquer_choix as f                                                  # Gabarits communs du site des choix.

DOSSIER_CAPTURES = f.RACINE / "captures" / "maquettes_menu_premier"          # Dossier des captures Godot (1280 x 720).
DOSSIER_DEST = f.IMAGES / "menu_premier"                                     # Dossier cible des images du site des choix.


# Fabrique les 3 GIF animés (A, B, C) et la planche 2x2 « selon le lieu » pour la page menu_premier.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	for lettre in ("a", "b", "c"):                                           # Traite chacune des trois maquettes A, B, C :
		cadres = []                                                          #   liste des 8 images de la séquence animée.
		for idx in range(1, 9):                                              #   parcourt les 8 captures numérotées 01 à 08 :
			src = DOSSIER_CAPTURES / f"premier_{lettre}_{idx:02d}.png"       #     chemin de l'image source.
			if src.exists():                                                 #     vérifie que l'image existe sur disque.
				im = Image.open(src).convert("RGBA")                         #     ouvre la capture en couleur.
				im = im.resize((960, 540), Image.NEAREST)                    #     met à la taille exacte du site des choix.
				cadres.append(im.convert("P", palette=Image.ADAPTIVE))       #     convertit en palette nette pour le GIF.
		if cadres:                                                           #   si les images animées sont prêtes :
			cadres[0].save(                                                  #     enregistre le GIF animé en boucle infinie.
				DOSSIER_DEST / f"premier_{lettre}.gif",
				save_all=True,
				append_images=cadres[1:],
				duration=250,
				loop=0,
			)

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
def _maquette(lettre: str) -> str:
	return f.ecran_photo(f"menu_premier/premier_{lettre}.gif", "", voile=0)  # Affiche l'animation nette sans voile ajouté.


# Renvoie la page « Menu du premier lancement » pour le site des choix.
def pages() -> list:
	p = lambda *a: f.proposition(*a)                                         # Raccourci pour créer une proposition A, B ou C.
	planche_html = (                                                         # Aperçu de la planche « selon le lieu » dans l'intro.
		'<div style="margin-top:12px">'
		'<strong>Exemples du menu avec sauvegarde (« selon le lieu, l\'heure et la météo ») :</strong>'
		'<div style="margin-top:6px">'
		+ f.ecran_photo("menu_premier/planche_lieux.png", "", voile=0)
		+ '</div></div>'
	)
	return [{                                                                # Page unique avec les trois maquettes A, B, C.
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
				"A",                                                         # Lettre de la proposition.
				"La route de Valcreux (aube, voyageur à la lanterne, corbeaux)",
				"Avantage : lance tout de suite l'invitation au voyage (la route qui descend vers le village dans la brume de l'aube, "
				"la lanterne chaude qui éclaire le héros, les corbeaux qui s'envolent). "
				"Défaut : on ne voit pas encore la maison familiale ni l'aspect mystérieux des ruines. "
				"Conseil : meilleur choix d'ouverture, sobre, lisible et fidèle au début de l'histoire.",
				_maquette("a"),                                              # GIF animé de la maquette A.
			),
			p(
				"B",                                                         # Lettre de la proposition.
				"La maison d'Aldren (nuit, fenêtre allumée, fumée et lucioles)",
				"Avantage : ambiance intime et rassurante avant l'aventure (seule fenêtre dorée dans la nuit, fumée de cheminée, "
				"feuilles d'automne et lucioles). "
				"Défaut : très calme et statique par rapport à une scène de route ou de mystère. "
				"Conseil : parfait si tu veux un premier écran chaleureux centré sur le foyer d'Aldren.",
				_maquette("b"),                                              # GIF animé de la maquette B.
			),
			p(
				"C",                                                         # Lettre de la proposition.
				"La crypte endormie (ruines, racines, lueur verte qui bat)",
				"Avantage : intrigue immédiatement grâce au contraste entre la forêt sombre et le battement vert au fond des ruines. "
				"Défaut : donne un ton plus sombre/donjon dès le premier lancement que l'ambiance village de Valcreux. "
				"Conseil : à retenir si tu veux installer le mystère du monde avant même le prologue.",
				_maquette("c"),                                              # GIF animé de la maquette C.
			),
		],
	}]
