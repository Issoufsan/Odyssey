# choix_nains_1712.py : maquettes du 17/12 pour « À quoi ressemblent les Nains ? » (propositions A, B, C).

import fabriquer_choix as f                                                  # Couleurs, chemins et gabarits communs du site des choix.

DOSSIER_SRC = f.RACINE / "outils" / "choix_personnages"                      # Dossier source des images générées par Godot.
DOSSIER_DEST = f.IMAGES / "personnages"                                      # Dossier des portraits copiés pour le site.
IMAGES_NAINS = ("nain_humain.png", "nain_A.png", "nain_B.png", "nain_C.png") # Les 4 images LPC nécessaires à cette page.


# Copie les 4 images des Nains et de l'humain témoin vers le dossier images/personnages/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	for nom in IMAGES_NAINS:                                                 # Parcourt chacune des 4 images.
		src = DOSSIER_SRC / nom                                              # Chemin source dans outils/choix_personnages/.
		if src.exists():                                                     # Vérifie que l'image a bien été générée.
			(DOSSIER_DEST / nom).write_bytes(src.read_bytes())               # Copie le PNG tel quel dans le site.


# Dessine le décor de montagne et d'herbe en 960 x 540 avec l'humain à gauche et le Nain à droite.
def _maquette(lettre: str, etiquette_nain: str) -> str:
	montagnes = (                                                            # Silhouette simple de montagnes au fond.
		'<svg viewBox="0 0 960 330" width="960" height="330" '
		'style="position:absolute;left:0;top:0;pointer-events:none">'
		'<polygon points="0,330 140,120 310,330" fill="#4f5d6b"/>'
		'<polygon points="180,330 390,85 610,330" fill="#424e5b"/>'
		'<polygon points="480,330 700,105 920,330" fill="#4f5d6b"/>'
		'<polygon points="730,330 890,145 960,240 960,330" fill="#3a4552"/>'
		'<polygon points="390,85 342,145 375,138 395,152 422,135 438,145" fill="#d9e4ee"/>'
		'<polygon points="700,105 660,152 690,146 710,158 740,148" fill="#d9e4ee"/>'
		'</svg>'
	)
	herbe = (                                                                # Bande d'herbe verte en bas de l'image.
		'<div style="position:absolute;left:0;right:0;top:315px;bottom:0;'
		'background:#3d6b34;border-top:4px solid #2d5226"></div>'
	)
	ligne_sol = (                                                            # Repère discret montrant que les pieds sont à la même hauteur.
		'<div style="position:absolute;left:130px;right:130px;top:358px;'
		'border-top:2px dashed rgba(255,255,255,.28)"></div>'
	)
	badge_g = (                                                              # Étiquette au-dessus de l'humain de référence.
		f'<div style="position:absolute;left:198px;top:34px;width:240px;text-align:center;'
		f'padding:6px 12px;background:rgba(18,15,26,.88);border:2px solid {f.BORD};'
		f'border-radius:8px;font-size:16px;font-weight:700;color:#ece6d8">Humain (témoin)</div>'
	)
	badge_d = (                                                              # Étiquette au-dessus du Nain proposé.
		f'<div style="position:absolute;left:522px;top:34px;width:240px;text-align:center;'
		f'padding:6px 12px;background:rgba(18,15,26,.92);border:2px solid {f.OR};'
		f'border-radius:8px;font-size:16px;font-weight:700;color:{f.OR2}">{etiquette_nain}</div>'
	)
	humain = (                                                               # Image 256x256 de l'humain à gauche.
		'<img src="images/personnages/nain_humain.png" alt="Humain" '
		'style="position:absolute;left:190px;top:114px;width:256px;height:256px;image-rendering:pixelated">'
	)
	nain = (                                                                 # Image 256x256 du Nain à droite sur la même ligne de sol.
		f'<img src="images/personnages/nain_{lettre}.png" alt="Nain {lettre}" '
		f'style="position:absolute;left:514px;top:114px;width:256px;height:256px;image-rendering:pixelated">'
	)
	return f.ecran(montagnes + herbe + ligne_sol + badge_g + badge_d + humain + nain, "#6f97b8", voile=False)


# Renvoie la page « À quoi ressemblent les Nains ? » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Une seule page avec les trois propositions A, B, C.
		"id": "nains",                                                       # Identifiant unique de la page dans le site.
		"nom": "Nains : à quoi ressemblent-ils ?",                           # Titre court dans l'onglet et la liste.
		"titre": "À quoi ressemblent les Nains ?",                           # Grand titre affiché en haut de la page.
		"intro": "Décidé : les Nains sont un peuple des montagnes, forgerons et mineurs. Aucun n'est jouable. "
		         "Issouf n'aime pas les « petits hommes ».",                 # Rappel des décisions déjà prises.
		"choisir": [                                                         # Les trois propositions A, B, C à départager.
			p(
				"A",
				"Trapus (larges et barbus)",
				"Un Nain presque aussi grand qu'un humain mais élargi d'environ 15 %, avec une longue barbe, une peau hâlée et un tablier de forgeron. "
				"Travail : il suffit d'élargir les calques humains et d'ajouter la barbe.",
				_maquette("A", "Nain A : Trapu"),
			),
			p(
				"B",
				"Petits et barbus (style des contes)",
				"Un Nain plus petit (environ 75 % de la hauteur d'un humain), avec une grande barbe rousse et des habits simples. "
				"Travail : il faut réduire la taille des calques humains et ajuster la hauteur de la bulle et de l'ombre.",
				_maquette("B", "Nain B : Petit et barbu"),
			),
			p(
				"C",
				"Peau de pierre et cristaux bleus",
				"Un Nain de taille humaine à la peau grise de pierre, sans barbe, avec quelques pixels de cristal bleu clair et un gilet de mineur. "
				"Travail : il suffit d'ajouter une palette grise et les quelques pixels de cristal sur les calques.",
				_maquette("C", "Nain C : Peau de pierre"),
			),
		],
	}]
