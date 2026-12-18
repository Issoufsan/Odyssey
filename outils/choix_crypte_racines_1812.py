# choix_crypte_racines_1812.py : maquettes du 18/12 pour « La Crypte des Racines » (propositions A, B, C).

import fabriquer_choix as f                                                  # Couleurs, sprites et gabarits communs du site des choix.
from PIL import Image                                                        # Découpe et prépare les vraies images LPC et captures du jeu.

NOIR = "#120f1a"                                                             # Fond sombre des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond semi-transparent pour lire les légendes sur le plan.
BORD_OR = "#dab867"                                                          # Bord doré des encadrés principaux.
OR = "#f2cc73"                                                               # Or vif des titres, du chiffre VII et de la lueur du sanctuaire.
CASE = "#1c1726"                                                             # Fond d'une pastille ou d'une salle.
BORD = "#3d3350"                                                             # Bord discret d'une pastille.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
BLEU = "#78c8ff"                                                             # Bleu glacé des racines luminescentes et du sanctuaire de Sept.
VERT = "#9ee88c"                                                             # Vert des mousses, fougères et plantes (règle carte jamais vide).
ROUGE = "#e88c8c"                                                            # Rouge doux pour la trahison de Kael et le Gardien.
CLAUDE = "#f0a8d0"                                                           # Rose doux pour signaler chaque élément « proposé par Claude ».
DOSSIER = "crypte_racines"                                                   # Sous-dossier des images dans outils/choix_site/images/.


# Prépare toutes les vraies images du jeu (sprites, herse, coffres, colonnes, gardien, plantes) dans crypte_racines/.
def images() -> None:
	sortie = f.IMAGES / DOSSIER                                              # Dossier cible dans outils/choix_site/images/crypte_racines/.
	sortie.mkdir(parents=True, exist_ok=True)                                # Crée le dossier s'il n'existe pas encore.
	pnj = f.LPC / "personnages" / "pnj"                                      # Dossier des vrais personnages LPC du projet.
	f.sprite_dossier(pnj / "jin" / "standard" / "walk", sortie / "heros.png", rangee=2, taille=128)         # Sprite du héros.
	f.sprite_dossier(pnj / "roland" / "standard" / "walk", sortie / "kael.png", rangee=2, taille=128)       # Sprite de Kael (porche à herse).
	f.sprite_dossier(pnj / "sept" / "standard" / "walk", sortie / "sept.png", rangee=2, taille=128)         # Sprite de Sept (alcôve VII).
	donjons = f.LPC / "donjons"                                              # Dossier des vrais décors de donjon LPC.
	golem = Image.open(f.LPC / "monstres" / "golem" / "golem-walk.png").convert("RGBA")                     # Planche du Gardien automate (448x256).
	golem.crop((0, 128, 64, 192)).resize((96, 96), Image.NEAREST).save(sortie / "gardien.png")              # Découpe le Gardien de face.
	herse = Image.open(donjons / "coffres_cles_grille" / "gate_0.png").convert("RGBA")                      # Planche de herse LPC (192x128).
	herse.crop((0, 0, 64, 64)).resize((64, 64), Image.NEAREST).save(sortie / "herse.png")                   # Herse du porche d'entrée.
	coffre = Image.open(donjons / "coffres_cles_grille" / "chest_squared.png").convert("RGBA")              # Planche de coffres LPC (128x32).
	coffre.crop((0, 0, 32, 32)).resize((48, 48), Image.NEAREST).save(sortie / "coffre.png")                 # Coffre de garde et coffre caché.
	colonne = Image.open(donjons / "colonnes_basalte" / "BasaltColumns_0.png").convert("RGBA")              # Colonnes de pierre LPC (384x256).
	colonne.crop((0, 0, 64, 96)).resize((48, 72), Image.NEAREST).save(sortie / "pilier.png")                # Pilier de pierre des galeries.
	torche = Image.open(donjons / "torche_animee" / "animated_torch_0.png").convert("RGBA")                 # Torche murale LPC (288x64).
	torche.crop((0, 0, 32, 64)).resize((32, 64), Image.NEAREST).save(sortie / "torche.png")                 # Torche pour les murs du porche.
	minerai = Image.open(donjons / "minerai_forge" / "ore_0.png").convert("RGBA")                           # Planche de minerais LPC (512x512).
	minerai.crop((0, 0, 32, 32)).resize((44, 44), Image.NEAREST).save(sortie / "minerai.png")               # Minerai de fer du Val.
	cristal = Image.open(donjons / "cristal_tournant" / "crystal-qubodup-ccby3-32-blue.png").convert("RGBA") # Lueur bleue (256x32).
	cristal.crop((0, 0, 32, 32)).resize((44, 44), Image.NEAREST).save(sortie / "racine_lum.png")            # Repère de racine luminescente.
	plantes = Image.open(f.LPC / "nature" / "fleurs_plantes_champignons" / "plants.png").convert("RGBA")    # Planche de plantes LPC (512x1024).
	plantes.crop((0, 0, 32, 32)).resize((40, 40), Image.NEAREST).save(sortie / "plante_1.png")              # Touffe de mousse / herbe humide.
	plantes.crop((32, 0, 64, 32)).resize((40, 40), Image.NEAREST).save(sortie / "plante_2.png")             # Fougère souterraine (carte jamais vide).
	chapelle = Image.open(f.RACINE / "captures" / "interieur_chapelle.png").convert("RGB")                  # Vraie capture d'intérieur sombre en pierre.
	chapelle.crop((320, 180, 1600, 900)).resize((480, 270), Image.NEAREST).save(sortie / "ref_pierre.png")  # Aperçu de référence de pierre du jeu.


# Renvoie une balise <img> pointant vers une image préparée dans crypte_racines/.
def _img(nom: str, x: int, y: int, w: int, h: int) -> str:
	return (                                                                 # Place un vrai sprite pixel art aux coordonnées exactes.
		f'<img src="images/{DOSSIER}/{nom}" alt="" '
		f'style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:{h}px;'
		f'image-rendering:pixelated;pointer-events:none">'
	)


# Renvoie le bandeau supérieur avec le titre de la maquette et la règle de conception.
def _bandeau(titre: str, regle: str) -> str:
	return (                                                                 # Bandeau fixe en haut de la scène 960 x 540.
		f'<div style="position:absolute;left:16px;right:16px;top:12px;'
		f'padding:7px 14px;background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;gap:12px;z-index:5">'
		f'<b style="font-size:15px;color:{OR}">{titre}</b>'
		f'<span style="font-size:12px;color:{TEXTE_PALE}">{regle}</span></div>'
	)


# Renvoie une salle du donjon avec bordure, titre, détail et étiquette éventuelle « proposé par Claude ».
def _salle(x: int, y: int, w: int, h: int, titre: str, detail: str, couleur: str = BORD_OR, claude: bool = False) -> str:
	badge = f' <span style="color:{CLAUDE};font-size:10px">[Proposé par Claude]</span>' if claude else ""   # Mention explicite si proposé par Claude.
	return (                                                                 # Cadre sombre de salle en pierre ancienne.
		f'<div style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:{h}px;'
		f'background:rgba(24, 21, 34, 0.90);border:2px solid {couleur};border-radius:8px;'
		f'padding:7px 10px;box-sizing:border-box;box-shadow:0 3px 10px rgba(0,0,0,0.6)">'
		f'<div style="font-size:12px;font-weight:700;color:{OR}">{titre}{badge}</div>'
		f'<div style="font-size:11px;color:{TEXTE};margin-top:2px;line-height:1.25">{detail}</div></div>'
	)


# Renvoie une vignette de personnage ou de boss avec son nom et une précision courte.
def _acteur(img: str, x: int, y: int, nom: str, info: str, couleur: str = OR, taille: int = 44) -> str:
	return (                                                                 # Place le sprite et sa légende lisible juste à côté.
		f'<div style="position:absolute;left:{x}px;top:{y}px;display:flex;align-items:center;gap:6px">'
		f'<img src="images/{DOSSIER}/{img}" alt="" style="width:{taille}px;height:{taille}px;image-rendering:pixelated">'
		f'<div style="background:{FOND};border:1px solid {BORD};border-radius:5px;padding:3px 6px">'
		f'<div style="font-size:11px;font-weight:700;color:{couleur}">{nom}</div>'
		f'<div style="font-size:10px;color:{TEXTE_PALE}">{info}</div></div></div>'
	)


# Renvoie une pastille courte pour signaler un coffre, une énigme ou une ressource.
def _pastille(x: int, y: int, titre: str, info: str, couleur: str = VERT, claude: bool = False) -> str:
	badge = f' <span style="color:{CLAUDE}">[Claude]</span>' if claude else ""   # Rappel court si ajouté/proposé par Claude.
	return (                                                                 # Petite étiquette compacte sans surcharger le plan.
		f'<div style="position:absolute;left:{x}px;top:{y}px;background:{FOND};'
		f'border:1px solid {couleur};border-radius:5px;padding:4px 7px;max-width:190px">'
		f'<div style="font-size:10px;font-weight:700;color:{couleur}">{titre}{badge}</div>'
		f'<div style="font-size:10px;color:{TEXTE}">{info}</div></div>'
	)


# Renvoie la barre du bas résumant les 4 repères clés du donjon (salles, énigmes, ambiance, règle d'Issouf).
def _barre_bas(elements: tuple) -> str:
	puces = "".join(                                                         # Construit une case lisible par repère.
		f'<div style="flex:1;background:{CASE};border:1px solid {BORD};border-radius:5px;padding:5px 8px">'
		f'<div style="font-size:10px;font-weight:700;color:{couleur}">{tag}</div>'
		f'<div style="font-size:12px;font-weight:700;color:{OR}">{nom}</div>'
		f'<div style="font-size:10px;color:{TEXTE_PALE}">{info}</div></div>'
		for tag, nom, info, couleur in elements
	)
	return (                                                                 # Barre fixe en bas de la scène 960 x 540.
		f'<div style="position:absolute;left:16px;right:16px;bottom:12px;'
		f'display:flex;gap:8px;z-index:5">{puces}</div>'
	)


# Renvoie le fond souterrain commun avec la vraie capture de pierre du jeu en transparence et des racines pâles.
def _fond_crypte() -> str:
	pierre = (                                                               # Vraie texture de pierre sombre du jeu en arrière-plan.
		f'<img src="images/{DOSSIER}/ref_pierre.png" alt="" '
		'style="position:absolute;inset:0;width:960px;height:540px;object-fit:cover;'
		'opacity:0.24;image-rendering:pixelated">'
	)
	voile = (                                                                # Obscurité froide souterraine et halo bleu-doré vers le sanctuaire.
		'<div style="position:absolute;inset:0;'
		'background:radial-gradient(circle at 78% 48%, rgba(120,200,255,0.16) 0%, rgba(12,10,18,0.86) 72%)"></div>'
	)
	return pierre + voile                                                    # Combine la pierre du jeu et l'ambiance de nuit souterraine.


# Renvoie les plantes, racines et mousses réparties partout pour respecter la règle « carte jamais vide ».
def _decor_racines() -> str:
	poses = (                                                                # Coordonnées des plantes, mousses et racines lumineuses.
		("plante_1.png", 26, 220, 32), ("plante_2.png", 210, 412, 34),
		("racine_lum.png", 248, 128, 30), ("plante_1.png", 448, 410, 32),
		("racine_lum.png", 495, 130, 30), ("plante_2.png", 680, 414, 34),
		("racine_lum.png", 884, 195, 32), ("plante_1.png", 896, 398, 32),
	)
	return "".join(_img(nom, x, y, t, t) for nom, x, y, t in poses)          # Place chaque élément de nature souterraine.


# Dessine la proposition A : parcours en boucle lisible (Porche -> Galeries -> Gardien -> Alcôve de Sept -> Sortie).
def _maquette_a() -> str:
	couloirs = (                                                             # Larges couloirs de 3 cases reliant les 4 salles en boucle.
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<path d="M 145 250 L 315 250 L 315 160 L 580 160 L 760 160 L 760 330 L 490 330" '
		'fill="none" stroke="#4f4566" stroke-width="26" stroke-linecap="round" stroke-linejoin="round"/>'
		'<path d="M 145 250 L 315 250 L 315 160 L 760 160 L 760 330 L 490 330" '
		'fill="none" stroke="#78c8ff" stroke-width="2" stroke-dasharray="7 6"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Titre et règle principale de la proposition A.
		"A · Boucle claire en 4 salles (impossible de se perdre)",
		"Bible §9 · Couloirs larges · Nuit souterraine éclairée par les racines",
	)
	salles = (                                                               # Les 4 zones principales de la Crypte selon bible/ch1_lieux.md §9.
		_salle(24, 72, 215, 165, "1. Porche à herse", "Trahison de Kael · Lame de milice émoussée (coffre de garde).", ROUGE)
		+ _salle(268, 72, 250, 175, "2. Galeries effondrées", "Piliers, minerai de fer, coffre caché (Hachette des Terres Basses).", BORD_OR)
		+ _salle(548, 72, 210, 180, "3. Salle du Gardien", "Combat contre l'Automate de pierre et de métal.", ROUGE)
		+ _salle(558, 272, 374, 152, "4. Alcôve de Sept (VII)", "Cocon de feuilles luminescentes, chiffre VII gravé, Branche luminescente.", BLEU)
	)
	details = (                                                              # Sprites réels des personnages, coffres, herse et énigme proposée.
		_img("herse.png", 174, 128, 52, 52)
		+ _img("torche.png", 34, 132, 26, 52)
		+ _img("coffre.png", 74, 174, 38, 38)
		+ _acteur("kael.png", 104, 174, "Kael", "Ferme la herse", ROUGE, 40)
		+ _img("pilier.png", 282, 138, 36, 54)
		+ _img("coffre.png", 330, 162, 36, 36)
		+ _img("minerai.png", 464, 146, 36, 36)
		+ _pastille(268, 268, "Énigme des racines", "Suivre les racines bleues vers le coffre caché.", CLAUDE, claude=True)
		+ _acteur("gardien.png", 564, 136, "Le Gardien", "Automate pierre/métal", ROUGE, 64)
		+ _acteur("heros.png", 568, 336, "Héros", "Éveil du Système", OR, 42)
		+ _acteur("sept.png", 742, 336, "Sept", "Lit de feuilles · VII", BLEU, 42)
	)
	barre = _barre_bas((                                                     # Synthèse des 4 points de la proposition A.
		("Salles §9", "4 zones en boucle", "Porche -> Galeries -> Gardien -> Sept", OR),
		("Proposé par Claude", "Énigme & sons", "Racines à suivre · Gouttes d'eau + chœur", CLAUDE),
		("Butin §9", "3 coffres / objets", "Lame, Hachette cachée, Branche de Sept", VERT),
		("Règle décor", "Jamais vide", "Mousses, fougères et racines partout", VERT),
	))
	return f.ecran(_fond_crypte() + couloirs + _decor_racines() + salles + details + bandeau + barre, NOIR, voile=False)


# Dessine la proposition B : carrefour central en croix avec 3 ailes à explorer et énigme de dalles au centre.
def _maquette_b() -> str:
	couloirs = (                                                             # Grande croix de couloirs larges depuis le centre.
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<line x1="480" y1="95" x2="480" y2="420" stroke="#4f4566" stroke-width="34"/>'
		'<line x1="160" y1="255" x2="800" y2="255" stroke="#4f4566" stroke-width="30"/>'
		'<circle cx="480" cy="255" r="56" fill="#252035" stroke="#dab867" stroke-width="2" stroke-dasharray="6 4"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Titre et règle principale de la proposition B.
		"B · Carrefour central en croix (exploration libre des ailes)",
		"Bible §9 · Piliers centraux · Choix de l'ordre d'exploration",
	)
	salles = (                                                               # Salles réparties aux 4 points cardinaux du donjon.
		_salle(352, 338, 256, 94, "Sud · Porche à herse", "Kael trahit ici · Coffre de garde (Lame).", ROUGE)
		+ _salle(24, 154, 240, 186, "Ouest · Galeries effondrées", "Piliers, coffre caché (Hachette des Terres Basses).", BORD_OR)
		+ _salle(696, 154, 240, 186, "Est · Veine & Racines", "Minerai de fer du Val et racines luminescentes.", VERT)
		+ _salle(340, 62, 280, 114, "Nord · Gardien puis Alcôve VII", "Automate de pierre, puis cocon de Sept.", BLEU)
	)
	details = (                                                              # Acteurs, coffres, piliers et énigme centrale proposée par Claude.
		_img("herse.png", 456, 392, 46, 46)
		+ _acteur("kael.png", 360, 384, "Kael", "Porche fermé", ROUGE, 38)
		+ _img("coffre.png", 564, 386, 36, 36)
		+ _img("pilier.png", 40, 224, 38, 58)
		+ _img("coffre.png", 92, 248, 38, 38)
		+ _img("minerai.png", 714, 232, 40, 40)
		+ _img("racine_lum.png", 784, 232, 40, 40)
		+ _pastille(384, 214, "Carrefour des 3 dalles", "Activer 3 racines pour ouvrir la salle Nord.", CLAUDE, claude=True)
		+ _acteur("gardien.png", 346, 108, "Gardien", "Salle du boss", ROUGE, 56)
		+ _acteur("sept.png", 498, 112, "Sept", "Alcôve VII", BLEU, 42)
	)
	barre = _barre_bas((                                                     # Synthèse des 4 points de la proposition B.
		("Structure", "Carrefour en croix", "Ouest = coffre · Est = minerai · Nord = boss", OR),
		("Proposé par Claude", "Énigme centrale", "3 dalles de racines pour ouvrir le Nord", CLAUDE),
		("Proposé par Claude", "Sons §9", "Herse lourde puis chœur cristallin", CLAUDE),
		("Règle décor", "Jamais vide", "Piliers, fougères et lueurs bleues", VERT),
	))
	return f.ecran(_fond_crypte() + couloirs + _decor_racines() + salles + details + bandeau + barre, NOIR, voile=False)


# Dessine la proposition C : deux cartes liées (Catacombes hautes + Sanctuaire profond de Sept).
def _maquette_c() -> str:
	separation = (                                                           # Ligne verticale séparant les deux cartes reliées par escalier.
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<line x1="480" y1="58" x2="480" y2="442" stroke="#dab867" stroke-width="2" stroke-dasharray="7 5"/>'
		'<path d="M 435 250 L 515 250" stroke="#78c8ff" stroke-width="4"/>'
		'<polygon points="515,243 530,250 515,257" fill="#78c8ff"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Titre et règle principale de la proposition C.
		"C · Deux cartes reliées : Catacombes + Sanctuaire profond",
		"Règle grandes zones en 2 cartes · Sépare trahison et éveil de Sept",
	)
	carte1 = (                                                               # Carte 1 à gauche : entrée, Kael et galeries effondrées.
		'<div style="position:absolute;left:24px;top:62px;font-size:12px;font-weight:700;color:#f2cc73">'
		'Carte 1 · Catacombes hautes (Entrée & Galeries)</div>'
		+ _salle(24, 86, 428, 136, "Porche à herse", "Trahison de Kael · Coffre de garde (Lame de milice).", ROUGE)
		+ _img("herse.png", 386, 136, 52, 52)
		+ _img("torche.png", 34, 146, 24, 48)
		+ _acteur("kael.png", 72, 152, "Kael", "Bloque le retour", ROUGE, 42)
		+ _img("coffre.png", 268, 154, 38, 38)
		+ _salle(24, 242, 428, 182, "Galeries effondrées", "Piliers, minerai de fer, coffre caché (Hachette) et descente.", BORD_OR)
		+ _img("pilier.png", 38, 314, 40, 60)
		+ _img("coffre.png", 98, 326, 38, 38)
		+ _img("minerai.png", 162, 326, 38, 38)
		+ _pastille(236, 316, "Passage secret", "Racine à couper pour révéler l'escalier.", CLAUDE, claude=True)
	)
	carte2 = (                                                               # Carte 2 à droite : Salle du Gardien et Alcôve de Sept.
		'<div style="position:absolute;left:502px;top:62px;font-size:12px;font-weight:700;color:#78c8ff">'
		'Carte 2 · Sanctuaire profond (Gardien & Sept)</div>'
		+ _salle(502, 86, 434, 162, "Salle du Gardien", "Grande arène circulaire : Automate de pierre et de métal.", ROUGE)
		+ _acteur("gardien.png", 522, 150, "Le Gardien", "Boss du Prologue", ROUGE, 66)
		+ _acteur("heros.png", 748, 162, "Héros", "Affronte l'automate", OR, 44)
		+ _salle(502, 268, 434, 156, "Alcôve de Sept (Chiffre VII)", "Lueur bleue et dorée, cocon de feuilles, Branche luminescente.", BLEU)
		+ _acteur("sept.png", 524, 336, "Sept", "Éveil du Système", BLEU, 44)
		+ _pastille(718, 334, "Détail mémorable §9", "Chiffre VII gravé dans la pierre ancienne.", OR)
	)
	barre = _barre_bas((                                                     # Synthèse des 4 points de la proposition C.
		("2 cartes liées", "Catacombes -> Sanctuaire", "Transition nette vers l'ambiance bleue/dorée", OR),
		("Proposé par Claude", "Passage & sons", "Racine à couper + chœur cristallin final", CLAUDE),
		("Boss & Héros", "Arène dégagée", "Salle du Gardien spacieuse pour esquiver", ROUGE),
		("Règle décor", "Jamais vide", "Plantes, mousses et racines sur les 2 cartes", VERT),
	))
	return f.ecran(_fond_crypte() + separation + _decor_racines() + carte1 + carte2 + bandeau + barre, NOIR, voile=False)


# Enveloppe une scène 960 x 540 dans le cadre responsive du site des choix.
def _cadre(ecran: str) -> str:
	return f'<div class="cadre"><div class="echelle">{ecran}</div></div>'   # Réduit l'écran 960 x 540 à la largeur du site.


# Renvoie la page « La Crypte des Racines » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C mélangeables.
		"id": "crypte_racines",                                              # Identifiant unique demandé pour cette page.
		"nom": "La Crypte des Racines",                                      # Nom court dans le menu du site.
		"titre": "La Crypte des Racines : plan du donjon",                   # Grand titre affiché en haut de la page.
		"intro": (                                                           # Résumé de la bible §9 et des règles d'Issouf.
			"Plan de La Crypte des Racines (bible/ch1_lieux.md §9) avec les vrais sprites LPC et décors du jeu : "
			"Porche à herse (trahison de Kael), Galeries effondrées (coffres et minerai), Salle du Gardien (Automate) "
			"et Alcôve de Sept (chiffre VII gravé). Règles respectées : couloirs larges, cartes jamais vides (plantes, "
			"mousses et racines partout), et tout ce qui est « proposé par Claude » est indiqué en rose. "
			"Tu peux mélanger les idées de A, B et C."
		),
		"choisir": [                                                         # Les trois propositions A, B, C mélangeables.
			p(
				"A",
				"Boucle claire en 4 salles (1 grande carte)",
				"Légende : parcours fluide impossible à rater du Porche de Kael jusqu'à Sept avec raccourci de sortie ; "
				"moins de détours optionnels.",
				_cadre(_maquette_a()),
			),
			p(
				"B",
				"Carrefour central en croix avec 3 ailes (1 grande carte)",
				"Légende : vrai sentiment d'exploration en choisissant l'aile des coffres ou du minerai avant le Gardien ; "
				"demande un peu plus d'allers-retours.",
				_cadre(_maquette_b()),
			),
			p(
				"C",
				"Deux cartes reliées : Catacombes hautes + Sanctuaire profond",
				"Légende : sépare bien l'ambiance sombre de la trahison et la lueur bleue/dorée de Sept, avec une grande "
				"arène pour le Gardien ; ajoute un changement d'écran.",
				_cadre(_maquette_c()),
			),
		],
	}]
