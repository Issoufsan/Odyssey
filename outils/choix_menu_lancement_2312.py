# choix_menu_lancement_2312.py : maquettes du 23/12 pour « Le menu de lancement (Paysage vivant) » (propositions A, B, C).

from PIL import Image                                                        # Sert à fabriquer les GIF animés des 3 maquettes.
import fabriquer_choix as f                                                  # Gabarits communs du site des choix.

DOSSIER_CAPTURES = f.RACINE / "captures" / "maquettes_menu"                  # Dossier des vraies captures Godot (1280 x 720).
DOSSIER_DEST = f.IMAGES / "menu_lancement"                                   # Dossier cible des GIF copiés pour cette page.


# Fabrique les 3 GIF animés (A, B, C) à partir des 8 images à 0,25 s d'écart prises dans Godot.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	for lettre in ("a", "b", "c"):                                           # Traite chacune des trois maquettes :
		cadres = []                                                          #   liste des 8 images de la séquence animée.
		for idx in range(1, 9):                                              #   parcourt les 8 captures numérotées 01 à 08 :
			src = DOSSIER_CAPTURES / f"{lettre}_{idx:02d}.png"               #     chemin de l'image source.
			if src.exists():                                                 #     vérifie que l'image existe sur disque.
				im = Image.open(src).convert("RGBA")                         #     ouvre la capture en couleur.
				im = im.resize((960, 540), Image.NEAREST)                    #     met à la taille exacte du site des choix.
				cadres.append(im.convert("P", palette=Image.ADAPTIVE))       #     convertit en palette nette pour le GIF.
		if cadres:                                                           #   si les images animées sont prêtes :
			cadres[0].save(                                                  #     enregistre le GIF animé en boucle infinie.
				DOSSIER_DEST / f"{lettre}.gif",
				save_all=True,
				append_images=cadres[1:],
				duration=250,
				loop=0,
			)


# Affiche le GIF animé d'une maquette dans le cadre standard 960 x 540 du site des choix.
def _maquette(lettre: str) -> str:
	return f.ecran_photo(f"menu_lancement/{lettre}.gif", "", voile=0)        # Affiche l'animation nette sans voile ajouté.


# Renvoie la page « Menu de lancement (Paysage vivant) » pour le site des choix.
def pages() -> list:
	p = lambda *a: f.proposition(*a)                                         # Raccourci pour créer une proposition A, B ou C.
	return [{                                                                # Page unique avec les trois maquettes animées.
		"id": "menu_lancement",                                              # Clé unique de la page dans le site des choix.
		"nom": "Menu de lancement",                                          # Nom affiché dans le menu du site.
		"titre": "Le menu de lancement (Paysage vivant)",                    # Grand titre en haut de la page.
		"intro": (                                                           # Résumé des choix respectés et conseil final.
			"Ambiance choisie : « Paysage vivant » — un décor animé bien visible, le titre ODYSSEY en grand, "
			"les 5 choix (Continuer, Nouvelle partie, Charger une partie, Réglages, Quitter) en petit texte sur un côté "
			"sans grande boîte, et un tout petit « Développeur » dans un coin. "
			"Conseil : choisir la proposition C (« La colline ») ou B (« Feu de camp ») — C pose tout de suite l'ambiance "
			"du jeu (la fissure dans le ciel, le héros face à Valcreux) avec une lisibilité parfaite."
		),
		"choisir": [                                                         # Les trois propositions A, B, C.
			p(
				"A",                                                         # Lettre de la proposition.
				"Matin à Valcreux (place du village, choix à gauche)",       # Titre court.
				"Avantage : chaleureux et vivant dès l'écran titre (fumée des cheminées, fontaine, oiseaux, villageois qui passent). "
				"Défaut : la place du village est très détaillée et contraste un peu plus fort derrière les choix à gauche. "
				"Conseil : très bien si tu veux une ouverture accueillante façon Stardew Valley.",
				_maquette("a"),                                              # GIF animé de la maquette A.
			),
			p(
				"B",                                                         # Lettre de la proposition.
				"Feu de camp (nuit près de la rivière, choix à droite)",     # Titre court.
				"Avantage : l'ambiance la plus intime (le héros et Sept près du feu, la rivière qui brille, le pont et les lucioles) "
				"avec un contraste parfait à droite pour les choix. "
				"Défaut : spoiler léger sur la rencontre avec Sept dès le premier lancement. "
				"Conseil : excellent choix RPG classique (façon Chrono Trigger).",
				_maquette("b"),                                              # GIF animé de la maquette B.
			),
			p(
				"C",                                                         # Lettre de la proposition.
				"La colline (ciel du soir, fissure, choix en bas à gauche)", # Titre court.
				"Avantage : composition la plus marquante (grand ciel du soir, fine fissure lumineuse, Valcreux au loin, "
				"héros de dos dans l'herbe au vent) avec un ciel et une pente très lisibles pour le titre et les choix. "
				"Défaut : on ne voit pas de gros plan sur les villageois ni les maisons. "
				"Conseil : à choisir en priorité pour un écran titre digne de Sea of Stars.",
				_maquette("c"),                                              # GIF animé de la maquette C.
			),
		],
	}]
