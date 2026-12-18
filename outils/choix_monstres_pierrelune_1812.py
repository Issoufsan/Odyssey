# choix_monstres_pierrelune_1812.py : maquettes du 18/12 pour « Monstres de la Mine et de la Carrière » (A, B, C mélangeables).

from pathlib import Path                                                     # Gestion des chemins vers les vraies planches du jeu.
import fabriquer_choix as f                                                  # Couleurs, chemins et gabarits communs du site des choix.
from PIL import Image, ImageEnhance                                          # Pour découper, teinter et agrandir les vraies planches du jeu.

DOSSIER_MONSTRES = f.LPC / "monstres"                                        # Dossier des vraies planches de monstres du jeu.
DOSSIER_DONJONS = f.LPC / "donjons"                                          # Dossier des vrais décors de mine (cristaux, torches).
DOSSIER_CAPTURES = f.RACINE / "captures" / "combats"                         # Dossier des vraies captures de combat du jeu.
DOSSIER_DEST = f.IMAGES / "monstres_pierrelune"                              # Dossier cible des images copiées pour cette page.


# Découpe une case exacte dans une planche du jeu, applique une teinte éventuelle et sauve en pixel art net.
def _decouper_boite(src: Path, boite: tuple, nom_sortie: str, teinte: tuple = None, taille: int = 128) -> None:
	if not src.exists():                                                     # Ignore proprement si la planche source est absente.
		return                                                               # Sort sans erreur pour ne pas bloquer le site.
	planche = Image.open(src).convert("RGBA")                                # Ouvre la planche avec sa couche transparente.
	x0, y0, x1, y1 = boite                                                   # Coordonnées exactes de la vignette à extraire.
	vignette = planche.crop((                                                # Borne la découpe aux dimensions réelles de l'image.
		min(x0, planche.width - 1),
		min(y0, planche.height - 1),
		min(x1, planche.width),
		min(y1, planche.height),
	))
	if teinte is not None:                                                   # Applique une teinte légère pour distinguer une variante.
		r_t, g_t, b_t = teinte                                               # Multiplicateurs rouge, vert et bleu.
		px = vignette.load()                                                 # Accès direct aux pixels de la vignette.
		for y in range(vignette.height):                                     # Parcourt chaque ligne de pixels.
			for x in range(vignette.width):                                  # Parcourt chaque colonne de pixels.
				r, g, b, a = px[x, y]                                        # Lit la couleur et la transparence du pixel.
				if a > 0:                                                    # Ne modifie que les pixels visibles.
					px[x, y] = (                                             # Recalcule la teinte en restant entre 0 et 255.
						min(255, int(r * r_t)),
						min(255, int(g * g_t)),
						min(255, int(b * b_t)),
						a,
					)
	vignette = ImageEnhance.Contrast(vignette).enhance(1.12)                 # Renforce la lisibilité sur fond sombre de galerie.
	vignette.resize((taille, taille), Image.NEAREST).save(DOSSIER_DEST / nom_sortie) # Agrandit en pixels nets (NEAREST) et enregistre.


# Copie et découpe les vraies images du jeu vers outils/choix_site/images/monstres_pierrelune/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	mine = DOSSIER_CAPTURES / "crypte_face.png"                              # Vraie capture souterraine du jeu pour la Mine Chantante.
	if mine.exists():                                                        # Vérifie la présence de la capture souterraine.
		(DOSSIER_DEST / "mine_fond.png").write_bytes(mine.read_bytes())      # Copie la capture comme fond de galerie à gauche.
	carriere = DOSSIER_CAPTURES / "prairie_pokemon.png"                      # Vraie capture extérieure du jeu pour les abords de la Carrière.
	if carriere.exists():                                                    # Vérifie la présence de la capture extérieure.
		(DOSSIER_DEST / "carriere_fond.png").write_bytes(carriere.read_bytes()) # Copie la capture comme fond de carrière à droite.
	_decouper_boite(                                                         # Vrai cristal bleu tournant du jeu pour décorer les parois.
		DOSSIER_DONJONS / "cristal_tournant" / "crystal-qubodup-ccby3-32-blue.png",
		(0, 0, 32, 32), "decor_cristal.png", None, 64,
	)
	# --- 19. Veilleur de cristal (Lumière, propositions A, B, C) ---
	_decouper_boite(                                                         # A : œil géant LPC teinté bleu cristal lumineux.
		DOSSIER_MONSTRES / "monstres_lpc" / "eyeball.png",
		(0, 128, 64, 192), "veilleur_A.png", (0.78, 1.08, 1.35),
	)
	_decouper_boite(                                                         # B : cristal bleu pur des donjons qui ouvre des yeux brillants.
		DOSSIER_DONJONS / "cristal_tournant" / "crystal-qubodup-ccby3-32-blue.png",
		(0, 0, 32, 32), "veilleur_B.png", None,
	)
	_decouper_boite(                                                         # C : cristal doré d'élément Lumière en pleine charge.
		DOSSIER_DONJONS / "cristal_tournant" / "crystal-qubodup-ccby3-32-yellow.png",
		(0, 0, 32, 32), "veilleur_C.png", None,
	)
	# --- 20. Golem d'argile chantant (Terre, propositions A, B, C) ---
	_decouper_boite(                                                         # A : golem LPC massif teinté argile ocre de carrière.
		DOSSIER_MONSTRES / "golem" / "golem-walk.png",
		(0, 128, 64, 192), "golem_A.png", (1.18, 0.92, 0.72),
	)
	_decouper_boite(                                                         # B : golem LPC en posture Poing de carrière (terre cuite).
		DOSSIER_MONSTRES / "golem" / "golem-atk.png",
		(0, 192, 64, 288), "golem_B.png", (1.22, 0.85, 0.68),
	)
	_decouper_boite(                                                         # C : golem LPC gris-bleu chantant aux veines de cristal.
		DOSSIER_MONSTRES / "golem" / "golem-walk.png",
		(0, 128, 64, 192), "golem_C.png", (0.92, 0.98, 1.15),
	)
	# --- 21. Taupe cuirassée des galeries (Terre, propositions A, B, C) ---
	_decouper_boite(                                                         # A : bête trapue (base sanglier de donnees_monstres.gd) teintée cuirasse.
		DOSSIER_MONSTRES / "sanglier" / "Boar" / "Boar Walk.png",
		(0, 128, 64, 192), "taupe_A.png", (0.78, 0.72, 0.68),
	)
	_decouper_boite(                                                         # B : créature fouisseuse annelée des galeries latérales.
		DOSSIER_MONSTRES / "monstres_lpc" / "big_worm.png",
		(0, 128, 64, 192), "taupe_B.png", (0.85, 0.80, 0.78),
	)
	_decouper_boite(                                                         # C : gros rongeur fouisseur à griffes couleur ardoise.
		DOSSIER_MONSTRES / "betes_sauvages" / "lpc_animals_2022_v1.1" / "lpc animals 2022 v1.1" / "combined creature spritesheets" / "giant rat 80x64 (Sevarihk).png",
		(0, 128, 80, 192), "taupe_C.png", (0.72, 0.68, 0.64),
	)


# Construit une carte de monstre avec son sprite réel, son badge Claude et sa légende courte.
def _carte_monstre(img_nom: str, nom: str, meta: str, legende: str, x: int, y: int) -> str:
	tag = (                                                                  # Badge obligatoire : toutes ces fiches sont proposées par Claude.
		f'<span style="display:inline-block;padding:1px 6px;'
		f'border-radius:4px;background:#2f2442;border:1px solid {f.OR};'
		f'font-size:10px;color:{f.OR2}">proposé par Claude</span>'
	)
	return (                                                                 # Boîte sombre lisible posée sur le décor de la maquette.
		f'<div style="position:absolute;left:{x}px;top:{y}px;width:276px;'
		f'padding:10px 12px;background:rgba(16,13,22,.88);border:2px solid {f.BORD};'
		f'border-radius:8px;text-align:center">'
		f'<img src="images/monstres_pierrelune/{img_nom}" alt="{nom}" '
		f'style="width:104px;height:104px;image-rendering:pixelated;display:block;margin:0 auto 6px">'
		f'<div style="font-size:14px;font-weight:700;color:{f.OR2}">{nom}</div>'
		f'<div style="margin:3px 0 5px">{tag}</div>'
		f'<div style="font-size:11px;color:#cfc7b4;margin-bottom:5px">{meta}</div>'
		f'<div style="font-size:12px;line-height:1.3;color:#ece6d8">{legende}</div>'
		f'</div>'
	)


# Dessine la scène double : Mine Chantante (veines bleues, mousses) à gauche + Abords de la Carrière (plantes, roches) à droite.
def _maquette(lettre: str, l_veil: str, l_golem: str, l_taupe: str) -> str:
	fond_mine = (                                                            # Moitié gauche : Mine Chantante aux veines bleues (jamais vide).
		'<div style="position:absolute;left:0;top:0;width:620px;height:540px;overflow:hidden;background:#131a28">'
		'<img src="images/monstres_pierrelune/mine_fond.png" alt="La Mine Chantante" '
		'style="width:100%;height:100%;object-fit:cover;opacity:0.44;image-rendering:pixelated">'
		'<div style="position:absolute;inset:0;background:linear-gradient(180deg,rgba(14,24,46,.42) 0%,rgba(12,18,32,.62) 100%)"></div>'
		'<img src="images/monstres_pierrelune/decor_cristal.png" alt="Cristal bleu" '
		'style="position:absolute;left:20px;top:64px;width:44px;height:44px;image-rendering:pixelated">'
		'<img src="images/monstres_pierrelune/decor_cristal.png" alt="Cristal bleu" '
		'style="position:absolute;left:556px;top:64px;width:44px;height:44px;image-rendering:pixelated">'
		'<svg viewBox="0 0 620 540" width="620" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<path d="M22,520 Q34,455 46,520 M40,520 Q52,468 62,520 M556,518 Q568,455 582,518" '
		'stroke="#3f7348" stroke-width="4" fill="none"/>'
		'</svg></div>'
	)
	fond_carriere = (                                                        # Moitié droite : Abords de la Carrière (roches, herbes, rues larges).
		'<div style="position:absolute;left:620px;top:0;width:340px;height:540px;overflow:hidden;'
		'border-left:3px solid #3d3350;background:#1e261f">'
		'<img src="images/monstres_pierrelune/carriere_fond.png" alt="Abords de la Carrière" '
		'style="width:100%;height:100%;object-fit:cover;opacity:0.46;image-rendering:pixelated">'
		'<svg viewBox="0 0 340 540" width="340" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<path d="M18,520 Q30,455 44,520 M282,516 Q296,450 310,516" '
		'stroke="#4e8542" stroke-width="4" fill="none"/>'
		'</svg></div>'
	)
	titre_g = (                                                              # Bandeau gauche pour les galeries de la Mine Chantante.
		f'<div style="position:absolute;left:16px;top:14px;width:588px;padding:6px 10px;'
		f'background:rgba(18,15,26,.92);border:2px solid {f.OR};border-radius:8px;'
		f'font-size:13px;font-weight:700;color:{f.OR2};text-align:center">'
		f'La Mine Chantante (galeries larges &amp; veines bleues) · Proposition {lettre}</div>'
	)
	titre_d = (                                                              # Bandeau droit pour les abords de la Carrière et Pierrelune.
		f'<div style="position:absolute;left:636px;top:14px;width:308px;padding:6px 8px;'
		f'background:rgba(18,15,26,.92);border:2px solid {f.OR};border-radius:8px;'
		f'font-size:13px;font-weight:700;color:{f.OR2};text-align:center">'
		f'Carrière de Pierrelune · {lettre}</div>'
	)
	c_veil = _carte_monstre(                                                 # Carte du Veilleur de cristal dans les galeries bleues.
		f"veilleur_{lettre}.png", "19. Veilleur de cristal",
		"Nv 6 · Lumière · ~38 PV (faible coups directs)", l_veil, 22, 96,
	)
	c_taupe = _carte_monstre(                                                # Carte de la Taupe cuirassée dans les tunnels latéraux.
		f"taupe_{lettre}.png", "21. Taupe cuirassée des galeries",
		"Nv 7 · Terre · ~55 PV (faible Plante/Eau)", l_taupe, 324, 150,
	)
	c_golem = _carte_monstre(                                                # Carte du Golem d'argile chantant aux abords de la Carrière.
		f"golem_{lettre}.png", "20. Golem d'argile chantant",
		"Nv 7 · Terre · ~65 PV (faible Plante/Eau)", l_golem, 646, 96,
	)
	pied = (                                                                 # Rappel clair en bas : A, B, C mélangeables + règles d'Issouf.
		'<div style="position:absolute;left:16px;right:16px;bottom:10px;padding:6px 10px;'
		'background:rgba(14,11,20,.90);border:1px solid #3d3350;border-radius:6px;'
		'font-size:11px;color:#d6ceb8;text-align:center">'
		'Mélangeable monstre par monstre (ex. A pour le Veilleur, B pour le Golem, C pour la Taupe) · '
		'Pierrelune en 2-3 quartiers à rues larges, galeries et carrière jamais vides (plantes, cristaux et décor partout).'
		'</div>'
	)
	return f.ecran(fond_mine + fond_carriere + titre_g + titre_d + c_veil + c_taupe + c_golem + pied, "#141a26", voile=False)


# Renvoie la page « Monstres de la Mine et de la Carrière » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Une seule page avec trois propositions A, B, C mélangeables.
		"id": "monstres_pierrelune",                                         # Identifiant unique demandé pour cette page.
		"nom": "Monstres : Mine et Carrière",                                # Titre court dans l'onglet et la liste.
		"titre": "Monstres de la Mine et de la Carrière (Pierrelune)",       # Grand titre affiché en haut de la page.
		"intro": (                                                           # Résumé fidèle à bible/ch1_bestiaire.md section 5 et aux règles d'Issouf.
			"Acte II — section 5 du bestiaire : 3 monstres avec les vrais sprites LPC et captures du jeu. "
			"Proposé par Claude : fiches complètes, comportements en combat, notes et butins des trois monstres "
			"(Veilleur de cristal, Golem d'argile chantant, Taupe cuirassée des galeries). "
			"Règles d'Issouf appliquées : Pierrelune découpée en 2-3 quartiers à rues larges, "
			"cartes jamais vides (cristaux, mousses, fougères et décor partout), "
			"et propositions A, B, C mélangeables monstre par monstre."
		),
		"choisir": [                                                         # Les trois propositions A, B, C à départager ou mélanger.
			p(
				"A",
				"Piste A : Fidèle et lisible (œil cristal + golem ocre + bête cuirassée)",
				"Œil géant bleu sur les parois, golem massif d'argile ocre fidèle à la carrière, "
				"et taupe cuirassée basée sur le sanglier de donnees_monstres.gd teinté fer.",
				_maquette(
					"A",
					"Œil de cristal bleu : s'ouvre en silence puis lance un rayon après un tour.",
					"Golem d'argile ocre : très haute défense, résonne comme une cloche.",
					"Bête cuirassée (base sanglier) : s'enfouit blessée et jaillit sur le plus fragile.",
				),
			),
			p(
				"B",
				"Piste B : Minérale et fouisseuse (cristal bleu + golem combat + ver foreur)",
				"Cristal bleu pur des galeries, golem en posture Poing de carrière terre cuite, "
				"et créature souterraine annelée qui perce les tunnels latéraux.",
				_maquette(
					"B",
					"Cristal bleu vivant : écho cristallin sur tout le groupe depuis les murs.",
					"Golem en posture d'attaque : secousse sourde sur tout le groupe.",
					"Ver cuirassé des tunnels : plongeon souterrain puis frappe au tour suivant.",
				),
			),
			p(
				"C",
				"Piste C : Lumineuse et sombre (cristal doré + golem chantant + rongeur ardoise)",
				"Cristal doré d'élément Lumière, golem aux reflets bleutés de cristal chantant, "
				"et gros rongeur fouisseur aux griffes de galerie couleur ardoise.",
				_maquette(
					"C",
					"Cristal doré Lumière : regard perçant, résiste à Lumière, faible aux coups directs.",
					"Golem gris-bleu chantant : argile mêlée de veines bleues de Pierrelune.",
					"Gros rongeur ardoise : griffes foreuses rapides, creuse plus vite que quatre apprentis.",
				),
			),
		],
	}]
