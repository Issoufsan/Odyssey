# choix_persos_pierrelune_1812.py : maquettes du 18/12 pour « Les gens de Pierrelune » (propositions A, B, C).

from PIL import Image, ImageEnhance                                        # Pour découper et ajuster les vrais sprites du jeu.
import fabriquer_choix as f                                                  # Couleurs, chemins et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "persos_pierrelune"                                # Dossier cible des images copiées pour cette page.
DOSSIER_PNJ = f.LPC / "personnages" / "pnj"                                  # Dossier des vrais sprites LPC de PNJ du jeu.
DOSSIER_DONJONS = f.LPC / "donjons"                                          # Dossier des vrais décors de mine et cristaux.
DOSSIER_ANIMAUX = f.LPC / "animaux"                                          # Dossier des vrais sprites d'animaux du jeu.
DOSSIER_BETES = (                                                            # Dossier des créatures sauvages LPC (pour Biscotte).
	f.LPC / "monstres" / "betes_sauvages" / "lpc_animals_2022_v1.1"
	/ "lpc animals 2022 v1.1" / "individual creature spritesheets"
)
CAPTURE_FOND = f.RACINE / "captures" / "jour_village_essai_sortie_VersCompagnons.png"   # Vraie capture du jeu pour le fond vivant.

PERSOS_VARIANTS = {                                                          # Associe chaque lettre (A, B, C) aux vrais dossiers PNJ.
	"A": {                                                                   # Proposition A : allures sobres de village et carrière.
		"gaspard": ("gaspard", 1.0, 1.0),                                    # Maître Gaspard : sprite réel de Gaspard tel quel.
		"mathurin": ("osric", 1.0, 1.0),                                     # Le vieux Mathurin : ancien soldat digne (Osric).
		"nori": ("lena", 1.0, 1.0),                                          # Nori : marchande souriante (Lena).
		"ren": ("roland", 1.0, 1.0),                                         # Ren : jeune mineur rieur (Roland).
	},
	"B": {                                                                   # Proposition B : tons chauds de forge et d'atelier.
		"gaspard": ("bram", 1.05, 1.15),                                     # Maître Gaspard : carrure de forgeron (Bram réchauffé).
		"mathurin": ("aldric", 1.0, 0.95),                                   # Le vieux Mathurin : manteau sombre d'ancien soldat (Aldric).
		"nori": ("sana", 1.1, 1.2),                                          # Nori : tenue vive aux couleurs de gemmes (Sana).
		"ren": ("willem", 1.05, 1.1),                                        # Ren : gilet simple de jeune carrier (Willem).
	},
	"C": {                                                                   # Proposition C : fort contraste et reflets bleus de mine.
		"gaspard": ("gaspard", 1.25, 0.85),                                  # Maître Gaspard : contraste renforcé, tons ardoise.
		"mathurin": ("osric", 1.2, 0.8),                                     # Le vieux Mathurin : silhouette nette et sobre.
		"nori": ("mira", 1.2, 1.25),                                         # Nori : couleurs vives de cristaux (Mira).
		"ren": ("roland", 1.2, 1.1),                                         # Ren : tenue contrastée de mineur.
	},
}

FICHES_PERSOS = (                                                            # Les 5 habitants de Pierrelune (bible/ch1_personnages.md § 6).
	("gaspard", "Maître Gaspard", "Chef des carriers", True, "Caractère/tic : proposé par Claude"),
	("mathurin", "Le vieux Mathurin", "Ancien soldat, père de Tomas", True, "Caractère/tic : proposé par Claude"),
	("nori", "Nori", "Marchande de minerais & gemmes", True, "Personnage proposé par Claude"),
	("ren", "Ren", "Jeune mineur rieur", True, "Personnage proposé par Claude"),
	("biscotte", "Biscotte", "Taupe géante (lanterne)", True, "Personnage proposé par Claude"),
)


# Découpe la pose de face (64x64, rangée 2) d'une planche de créature et l'agrandit x4 sans flou.
def _decouper_creature(source: Image.Image, rangee: int = 2) -> Image.Image:
	case = source.crop((0, rangee * 64, 64, rangee * 64 + 64))                # Extrait la première image de face (64x64 px).
	return case.resize((256, 256), Image.NEAREST)                            # Agrandit x4 en gardant les pixels nets.


# Applique un léger réglage de contraste et de saturation sur un sprite RGBA sans toucher à la transparence.
def _ajuster_sprite(img: Image.Image, contraste: float, couleur: float) -> Image.Image:
	if contraste == 1.0 and couleur == 1.0:                                  # Aucun réglage demandé :
		return img                                                           # renvoie l'image d'origine telle quelle.
	alpha = img.getchannel("A")                                              # Sauvegarde le canal de transparence exact.
	rvb = img.convert("RGB")                                                 # Passe en RGB pour ajuster contraste et couleurs.
	rvb = ImageEnhance.Contrast(rvb).enhance(contraste)                      # Applique le contraste demandé.
	rvb = ImageEnhance.Color(rvb).enhance(couleur)                           # Applique la saturation demandée.
	res = rvb.convert("RGBA")                                                # Reconvertit en RGBA.
	res.putalpha(alpha)                                                      # Restaure la transparence d'origine au pixel près.
	return res                                                               # Retourne le sprite ajusté.


# Prépare toutes les vraies images du jeu dans outils/choix_site/images/persos_pierrelune/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	if CAPTURE_FOND.exists():                                                # Vérifie la présence de la vraie capture de village.
		(DOSSIER_DEST / "fond_pierrelune.png").write_bytes(CAPTURE_FOND.read_bytes())   # Copie le fond réel du jeu.
	grotte = DOSSIER_DONJONS / "entree_grotte" / "cave-opening.png"          # Chemin de la vraie entrée de grotte LPC.
	if grotte.exists():                                                      # Si le sprite de grotte existe :
		img_grotte = Image.open(grotte).convert("RGBA")                      # ouvre l'entrée de grotte (96x64).
		img_grotte.resize((192, 128), Image.NEAREST).save(DOSSIER_DEST / "entree_mine.png")   # Agrandit x2 en pixel art.
	cristal = DOSSIER_DONJONS / "cristal_tournant" / "crystal-qubodup-ccby3-16-blue.png"   # Chemin du vrai cristal bleu.
	if cristal.exists():                                                     # Si la planche de cristal existe :
		img_cristal = Image.open(cristal).convert("RGBA").crop((0, 0, 16, 16))   # Découpe la première case 16x16.
		img_cristal.resize((48, 48), Image.NEAREST).save(DOSSIER_DEST / "cristal.png")   # Agrandit x3 en pixel art.
	minerai = DOSSIER_DONJONS / "minerai_forge" / "ore_0.png"                # Chemin de la vraie planche de minerais.
	if minerai.exists():                                                     # Si la planche de minerais existe :
		img_minerai = Image.open(minerai).convert("RGBA").crop((0, 0, 32, 32))   # Découpe le premier tas de minerai (32x32).
		img_minerai.resize((64, 64), Image.NEAREST).save(DOSSIER_DEST / "minerai.png")   # Agrandit x2 en pixel art.
	for lettre, persos in PERSOS_VARIANTS.items():                           # Parcourt les 3 propositions A, B, C.
		for cle, (dossier_nom, ctr, coul) in persos.items():                 # Parcourt les 4 personnages humains.
			dossier = DOSSIER_PNJ / dossier_nom / "standard" / "walk"        # Dossier des calques LPC du PNJ.
			if dossier.exists():                                             # Vérifie que le dossier LPC existe.
				sprite = f.sprite_dossier(dossier, rangee=2, taille=256)     # Assemble les calques réels de face (256x256).
				sprite = _ajuster_sprite(sprite, ctr, coul)                  # Applique la nuance de la proposition.
				sprite.save(DOSSIER_DEST / f"{cle}_{lettre}.png")            # Enregistre le portrait final dans le site.
	biscottes = {                                                            # Les 3 propositions réelles pour Biscotte (taupe géante).
		"A": (DOSSIER_BETES / "giant rat (Sevarihk).png", 2),                # A : rongeur gris souterrain (rangée 2).
		"B": (DOSSIER_BETES / "bear, grizzly.png", 2),                       # B : silhouette brune massive et ronde (rangée 2).
		"C": (DOSSIER_ANIMAUX / "cochons" / "PNG" / "64x64" / "boar.png", 2),   # C : créature trapue à museau fouisseur (rangée 2).
	}
	for lettre, (chemin, rangee) in biscottes.items():                       # Parcourt chaque variante de Biscotte.
		if chemin.exists():                                                  # Vérifie que la planche existe bien.
			planche = Image.open(chemin).convert("RGBA")                     # Ouvre la planche de sprites réelle.
			_decouper_creature(planche, rangee).save(DOSSIER_DEST / f"biscotte_{lettre}.png")   # Sauve le portrait 256x256.


# Dessine une carte de personnage avec son vrai sprite et sa légende courte (incluant « proposé par Claude »).
def _carte_perso(lettre: str, cle: str, nom: str, role: str, gauche: int, claude: bool, info_claude: str) -> str:
	badge = (                                                                # Étiquette « proposé par Claude » si la bible le note.
		f'<div style="font-size:10px;color:{f.OR2};background:rgba(18,15,26,.92);'
		f'border:1px solid {f.OR};border-radius:4px;padding:1px 5px;margin-bottom:2px">'
		f'{info_claude}</div>' if claude else ""
	)
	sprite = (                                                               # Vrai sprite LPC 256x256 affiché en net (pixelated).
		f'<img src="images/persos_pierrelune/{cle}_{lettre}.png" alt="{nom}" '
		f'style="width:140px;height:140px;image-rendering:pixelated;display:block;margin:0 auto">'
	)
	legende = (                                                              # Légende courte sous le personnage (nom + rôle).
		f'<div style="background:rgba(18,15,26,.92);border:2px solid {f.BORD};border-radius:6px;'
		f'padding:4px 6px;margin-top:2px;text-align:center">'
		f'<div style="font-size:13px;font-weight:700;color:{f.OR2}">{nom}</div>'
		f'<div style="font-size:11px;color:{f.ENCRE}">{role}</div>'
		f'</div>'
	)
	return (                                                                 # Positionne la carte sur la rue large de Pierrelune.
		f'<div style="position:absolute;left:{gauche}px;top:248px;width:172px;text-align:center">'
		f'{badge}{sprite}{legende}</div>'
	)


# Dessine la scène 960x540 de Pierrelune (fond réel du jeu, entrée de la Mine Chantante, décors et 5 personnages).
def _maquette(lettre: str, titre_bandeau: str) -> str:
	fond = (                                                                 # Vraie capture du jeu en fond (village vivant, jamais vide).
		'<img src="images/persos_pierrelune/fond_pierrelune.png" alt="Pierrelune" '
		'style="position:absolute;inset:0;width:960px;height:540px;object-fit:cover;image-rendering:pixelated">'
	)
	voile_leger = '<div style="position:absolute;inset:0;background:rgba(12,10,18,.28)"></div>'   # Voile léger pour lire les légendes.
	mine = (                                                                 # Entrée réelle de la Mine Chantante en haut à droite.
		'<img src="images/persos_pierrelune/entree_mine.png" alt="Mine Chantante" '
		'style="position:absolute;left:710px;top:64px;width:192px;height:128px;image-rendering:pixelated">'
	)
	cristaux = (                                                             # Cristaux et minerais réels autour de la mine (décor dense).
		'<img src="images/persos_pierrelune/cristal.png" alt="Cristal" '
		'style="position:absolute;left:670px;top:148px;width:48px;height:48px;image-rendering:pixelated">'
		'<img src="images/persos_pierrelune/cristal.png" alt="Cristal" '
		'style="position:absolute;left:896px;top:150px;width:48px;height:48px;image-rendering:pixelated">'
		'<img src="images/persos_pierrelune/minerai.png" alt="Minerai" '
		'style="position:absolute;left:624px;top:154px;width:56px;height:56px;image-rendering:pixelated">'
	)
	bandeau = (                                                              # Bandeau haut résumant la proposition et les règles d'Issouf.
		f'<div style="position:absolute;left:18px;top:14px;padding:8px 14px;background:rgba(18,15,26,.92);'
		f'border:2px solid {f.OR};border-radius:8px;max-width:650px">'
		f'<div style="font-size:15px;font-weight:700;color:{f.OR2}">{titre_bandeau}</div>'
		f'<div style="font-size:12px;color:{f.ENCRE}">Rue large devant la Mine Chantante — décor dense, jamais vide (on peut mélanger A, B, C)</div>'
		f'</div>'
	)
	positions = (24, 206, 388, 570, 752)                                     # Cinq emplacements espacés sur la largeur de 960 px.
	cartes = ""                                                              # Chaîne HTML des 5 personnages.
	for idx, (cle, nom, role, claude, info_claude) in enumerate(FICHES_PERSOS):   # Parcourt les 5 habitants de Pierrelune.
		cartes += _carte_perso(lettre, cle, nom, role, positions[idx], claude, info_claude)   # Ajoute chaque personnage.
	return f.ecran(fond + voile_leger + mine + cristaux + bandeau + cartes, "#2a3529", voile=False)   # Assemble l'écran 960x540.


# Renvoie la page « Les gens de Pierrelune » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Une seule page avec les trois propositions A, B, C.
		"id": "persos_pierrelune",                                           # Identifiant unique de la page dans le site.
		"nom": "Les gens de Pierrelune",                                     # Titre court dans l'onglet et la liste.
		"titre": "Les gens de Pierrelune",                                   # Grand titre affiché en haut de la page.
		"intro": (                                                           # Rappel de la bible (§ 6) et des règles d'Issouf.
			"Pierrelune & la Mine Chantante (bible § 6) : Maître Gaspard (caractère/tic proposés par Claude), "
			"Le vieux Mathurin (caractère/tic proposés par Claude), Nori (proposée par Claude), "
			"Ren (proposé par Claude) et Biscotte (proposée par Claude). "
			"Règles d'Issouf appliquées : villages et cartes jamais vides (plantes et décor partout), "
			"rues larges, grandes villes en 2 ou 3 quartiers. Tu peux mélanger les propositions A, B et C !"
		),
		"choisir": [                                                         # Les trois propositions A, B, C qu'on peut mélanger.
			p(
				"A",
				"Allures sobres de village & carrière (sprites PNJ d'origine)",
				"Gaspard en tablier de carrier, Mathurin en ancien soldat (Osric), Nori (Lena), Ren (Roland) "
				"et Biscotte en petit rongeur souterrain. Facile à mélanger avec B ou C.",
				_maquette("A", "Proposition A : Allures sobres de village"),
			),
			p(
				"B",
				"Couleurs chaudes de forge & d'atelier",
				"Gaspard en carrure de forgeron (Bram), Mathurin en manteau sombre (Aldric), Nori aux tons gemmes (Sana), "
				"Ren en gilet clair (Willem) et Biscotte en grosse taupe brune trapue.",
				_maquette("B", "Proposition B : Couleurs chaudes de forge"),
			),
			p(
				"C",
				"Contraste fort & reflets bleus de la Mine Chantante",
				"Silhouettes très lisibles devant la roche : Gaspard et Mathurin en tons ardoise, Nori vive (Mira), "
				"Ren contrasté et Biscotte trapue prête à porter sa lanterne.",
				_maquette("C", "Proposition C : Reflets de la Mine Chantante"),
			),
		],
	}]
