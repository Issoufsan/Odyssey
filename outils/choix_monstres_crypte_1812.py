# choix_monstres_crypte_1812.py : maquettes du 18/12 pour « Monstres des Terres Basses et de la Crypte » (A, B, C mélangeables).

import fabriquer_choix as f                                                  # Couleurs, chemins et gabarits communs du site des choix.
from PIL import Image, ImageEnhance                                          # Pour découper et teinter les vraies planches du jeu.

DOSSIER_MONSTRES = f.LPC / "monstres"                                        # Dossier des vraies planches de monstres du jeu.
DOSSIER_CAPTURES = f.RACINE / "captures" / "combats"                         # Dossier des vraies captures de combat du jeu.
DOSSIER_DEST = f.IMAGES / "monstres_crypte"                                  # Dossier cible des images copiées pour cette page.


# Découpe une case d'une planche LPC du jeu, applique une teinte éventuelle et enregistre en pixel art net.
def _decouper_sprite(chemin_rel: str, case: int, col: int, ligne: int, nom_sortie: str, teinte: tuple = None) -> None:
	src = DOSSIER_MONSTRES / chemin_rel                                      # Chemin complet vers la planche du jeu.
	if not src.exists():                                                     # Ignore proprement si la planche est absente.
		return                                                               # Sort sans erreur pour ne pas bloquer le site.
	planche = Image.open(src).convert("RGBA")                                # Ouvre la planche avec sa transparence.
	boite = (col * case, ligne * case, (col + 1) * case, (ligne + 1) * case) # Rectangle exact de la pose de face.
	vignette = planche.crop(boite)                                           # Extrait la case demandée.
	if teinte is not None:                                                   # Applique une teinte légère pour distinguer une variante.
		r_t, g_t, b_t = teinte                                               # Composantes de la teinte (entre 0.0 et 1.5).
		px = vignette.load()                                                 # Accès direct aux pixels de la vignette.
		for y in range(vignette.height):                                     # Parcourt chaque ligne de pixels.
			for x in range(vignette.width):                                  # Parcourt chaque colonne de pixels.
				r, g, b, a = px[x, y]                                        # Lit la couleur et la transparence du pixel.
				if a > 0:                                                    # Ne modifie que les pixels visibles.
					px[x, y] = (                                             # Recalcule la couleur teintée en restant dans 0..255.
						min(255, int(r * r_t)),
						min(255, int(g * g_t)),
						min(255, int(b * b_t)),
						a,
					)
	vignette = ImageEnhance.Contrast(vignette).enhance(1.1)                  # Renforce légèrement la lisibilité sur fond sombre.
	vignette.resize((128, 128), Image.NEAREST).save(DOSSIER_DEST / nom_sortie) # Agrandit en pixels nets (NEAREST) et enregistre.


# Copie et découpe les vraies images du jeu vers images/monstres_crypte/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	crypte = DOSSIER_CAPTURES / "crypte_face.png"                            # Vraie capture de combat dans la Crypte des Racines.
	if crypte.exists():                                                      # Vérifie la présence de la capture de crypte.
		(DOSSIER_DEST / "crypte_fond.png").write_bytes(crypte.read_bytes())  # Copie la capture de crypte comme décor droit.
	# --- Charognard corrompu (propositions A, B, C) ---
	_decouper_sprite("monstres_lpc/bat.png", 64, 1, 2, "charognard_A.png", (0.82, 0.65, 1.15)) # A : chauve-souris LPC teintée Ombre.
	_decouper_sprite("chauve_souris/bat_2.png", 32, 0, 2, "charognard_B.png", (0.90, 0.80, 1.05)) # B : bête ailée trapue des marais.
	_decouper_sprite("monstres_lpc/eyeball.png", 64, 0, 2, "charognard_C.png", (0.85, 0.72, 1.10)) # C : œil rôdeur corrompu d'Ombre.
	# --- Serpent des marais (propositions A, B, C) ---
	_decouper_sprite("monstres_lpc/snake.png", 64, 0, 2, "serpent_A.png")    # A : serpent vert classique LPC (monstres_lpc).
	_decouper_sprite("serpent/lpc-snake-cyan.png", 32, 0, 2, "serpent_B.png") # B : petit serpent cyan vif (serpent/).
	_decouper_sprite("monstres_lpc/small_worm.png", 64, 0, 2, "serpent_C.png", (0.88, 0.95, 0.75)) # C : ver boueux court et dodu.
	# --- Squelette (existant dans donnees_monstres.gd, propositions A, B, C) ---
	_decouper_sprite("squelette/skeleton_3.png", 64, 0, 10, "squelette_A.png") # A : squelette actuel de donnees_monstres.gd.
	_decouper_sprite("squelette/skeleton_3.png", 64, 0, 10, "squelette_B.png", (0.78, 0.88, 1.12)) # B : squelette teinté pierre froide.
	_decouper_sprite("zombie/Zombie_0.png", 64, 0, 10, "squelette_C.png", (0.95, 0.92, 0.82)) # C : mort-vivant décharné de la crypte.
	# --- Feu-follet de pierre (propositions A, B, C) ---
	_decouper_sprite("monstres_lpc/ghost.png", 64, 0, 2, "feufollet_A.png", (1.15, 1.05, 0.68)) # A : spectre pâle à halo doré.
	_decouper_sprite("monstres_lpc/slime.png", 64, 0, 2, "feufollet_B.png", (0.95, 1.12, 1.25)) # B : éclat de cristal blanc lumineux.
	_decouper_sprite("monstres_lpc/bee.png", 32, 0, 2, "feufollet_C.png", (1.20, 1.10, 0.72)) # C : petite lueur ailée vive.


# Construit une carte de monstre avec son sprite réel, son titre, la marque Claude si besoin et sa légende courte.
def _carte_monstre(img_nom: str, nom: str, meta: str, legende: str, claude: bool, x: int, y: int) -> str:
	tag = (                                                                  # Badge discret pour tout ce qui est proposé par Claude.
		f'<span style="display:inline-block;margin-left:6px;padding:1px 6px;'
		f'border-radius:4px;background:#2f2442;border:1px solid {f.OR};'
		f'font-size:10px;color:{f.OR2}">proposé par Claude</span>'
	) if claude else (                                                       # Badge vert pour le monstre déjà présent dans le jeu.
		'<span style="display:inline-block;margin-left:6px;padding:1px 6px;'
		'border-radius:4px;background:#1e3a28;border:1px solid #59a66b;'
		'font-size:10px;color:#b7efc5">déjà dans le jeu</span>'
	)
	return (                                                                 # Boîte semi-transparente avec sprite agrandi et légende.
		f'<div style="position:absolute;left:{x}px;top:{y}px;width:205px;'
		f'padding:8px 10px;background:rgba(16,13,22,.86);border:2px solid {f.BORD};'
		f'border-radius:8px;text-align:center">'
		f'<img src="images/monstres_crypte/{img_nom}" alt="{nom}" '
		f'style="width:96px;height:96px;image-rendering:pixelated;display:block;margin:0 auto 4px">'
		f'<div style="font-size:13px;font-weight:700;color:{f.OR2}">{nom}</div>'
		f'<div style="margin:2px 0 4px">{tag}</div>'
		f'<div style="font-size:11px;color:#cfc7b4;margin-bottom:4px">{meta}</div>'
		f'<div style="font-size:11px;line-height:1.28;color:#ece6d8">{legende}</div>'
		f'</div>'
	)


# Dessine le décor double (Terres Basses riches en plantes à gauche + Crypte des Racines à droite) en 960 x 540.
def _maquette(lettre: str, l_char: str, l_serp: str, l_sque: str, l_feu: str) -> str:
	fond_marais = (                                                          # Moitié gauche : Terres Basses (herbes, flaques, roseaux, jamais vide).
		'<div style="position:absolute;left:0;top:0;width:480px;height:540px;'
		'background:linear-gradient(180deg,#1c2a24 0%,#243a2a 55%,#1d2e22 100%)">'
		'<svg viewBox="0 0 480 540" width="480" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<ellipse cx="140" cy="430" rx="115" ry="34" fill="#18313a" opacity="0.85"/>'
		'<ellipse cx="355" cy="475" rx="95" ry="26" fill="#18313a" opacity="0.8"/>'
		'<path d="M25,520 Q35,440 48,520 M42,520 Q55,430 66,520 M400,515 Q412,435 424,515" '
		'stroke="#3f6e3a" stroke-width="4" fill="none"/>'
		'<circle cx="90" cy="110" r="90" fill="#5e6b78" opacity="0.16"/>'
		'<circle cx="310" cy="130" r="110" fill="#5e6b78" opacity="0.14"/>'
		'</svg></div>'
	)
	fond_crypte = (                                                          # Moitié droite : Crypte des Racines avec vraie capture du jeu.
		'<div style="position:absolute;left:480px;top:0;width:480px;height:540px;overflow:hidden;'
		'border-left:3px solid #3d3350;background:#16121f">'
		'<img src="images/monstres_crypte/crypte_fond.png" alt="Crypte des Racines" '
		'style="width:100%;height:100%;object-fit:cover;opacity:0.48;image-rendering:pixelated">'
		'<div style="position:absolute;inset:0;background:rgba(12,10,18,.38)"></div>'
		'</div>'
	)
	titre_g = (                                                              # Bandeau de titre pour les Terres Basses.
		f'<div style="position:absolute;left:18px;top:14px;width:444px;padding:6px 10px;'
		f'background:rgba(18,15,26,.90);border:2px solid {f.OR};border-radius:8px;'
		f'font-size:14px;font-weight:700;color:{f.OR2};text-align:center">'
		f'Les Terres Basses (marais &amp; roseaux) · Proposition {lettre}</div>'
	)
	titre_d = (                                                              # Bandeau de titre pour la Crypte des Racines.
		f'<div style="position:absolute;left:498px;top:14px;width:444px;padding:6px 10px;'
		f'background:rgba(18,15,26,.90);border:2px solid {f.OR};border-radius:8px;'
		f'font-size:14px;font-weight:700;color:{f.OR2};text-align:center">'
		f'La Crypte des Racines (Prologue) · Proposition {lettre}</div>'
	)
	c1 = _carte_monstre(                                                     # Carte 1 : Charognard corrompu (Terres Basses).
		f"charognard_{lettre}.png", "8. Charognard corrompu",
		"Nv 3 · Ombre · ~25 PV", l_char, True, 20, 68,
	)
	c2 = _carte_monstre(                                                     # Carte 2 : Serpent des marais (Terres Basses).
		f"serpent_{lettre}.png", "9. Serpent des marais",
		"Nv 4 · Eau · ~30 PV", l_serp, True, 245, 255,
	)
	c3 = _carte_monstre(                                                     # Carte 3 : Squelette (Crypte des Racines).
		f"squelette_{lettre}.png", "10. Squelette",
		"Nv 5 · Ombre · 40 PV", l_sque, False, 500, 68,
	)
	c4 = _carte_monstre(                                                     # Carte 4 : Feu-follet de pierre (Crypte des Racines).
		f"feufollet_{lettre}.png", "11. Feu-follet de pierre",
		"Nv 5 · Lumière · ~28 PV", l_feu, True, 725, 255,
	)
	pied = (                                                                 # Rappel discret en bas de la maquette.
		'<div style="position:absolute;left:18px;right:18px;bottom:10px;padding:5px 10px;'
		'background:rgba(14,11,20,.88);border:1px solid #3d3350;border-radius:6px;'
		'font-size:11px;color:#d6ceb8;text-align:center">'
		'On peut mélanger A, B et C monstre par monstre (ex. A pour le Charognard, B pour le Serpent, C pour le Feu-follet).'
		'</div>'
	)
	return f.ecran(fond_marais + fond_crypte + titre_g + titre_d + c1 + c2 + c3 + c4 + pied, "#18241d", voile=False)


# Renvoie la page « Monstres des Terres Basses et de la Crypte » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Une seule page avec trois propositions A, B, C mélangeables.
		"id": "monstres_crypte",                                             # Identifiant unique de la page dans le site des choix.
		"nom": "Monstres : Terres Basses & Crypte",                          # Titre court dans l'onglet et la liste.
		"titre": "Monstres des Terres Basses et de la Crypte",               # Grand titre affiché en haut de la page.
		"intro": (                                                           # Résumé fidèle à bible/ch1_bestiaire.md section 2 et règles d'Issouf.
			"Prologue (section 2 du bestiaire) : 4 monstres avec les vrais sprites LPC et la capture de la crypte. "
			"Déjà dans le jeu (donnees_monstres.gd) : le Squelette. "
			"Proposé par Claude : les fiches complètes du Serpent des marais et du Feu-follet de pierre, "
			"la fiche du Charognard corrompu (base 03_scenario.md), ainsi que les comportements, notes et butins rares. "
			"Règles d'Issouf appliquées : décors jamais vides (plantes, roseaux, flaques, piliers partout) "
			"et propositions A, B, C mélangeables monstre par monstre."
		),
		"choisir": [                                                         # Les trois ensembles A, B, C à départager ou mélanger.
			p(
				"A",
				"Piste A : Fidèle aux planches LPC actuelles",
				"Charognard en chauve-souris d'Ombre, Serpent vert classique, Squelette déjà en jeu tel quel, "
				"et Feu-follet en spectre doré. Rappel : Charognard, Serpent, Feu-follet et leurs comportements sont proposés par Claude.",
				_maquette(
					"A",
					"Ailes sombres : rôde dans le brouillard, attaque par surprise.",
					"Vipère verte : glisse dans les herbes humides, roule et fuit vite.",
					"Squelette actuel du jeu (comportement & note proposés par Claude).",
					"Spectre pâle à halo doré : éclaire les alliés puis lance des éclairs.",
				),
			),
			p(
				"B",
				"Piste B : Silhouettes très contrastées sur le décor",
				"Charognard plus trapu et menaçant, Serpent cyan très lisible sur la boue, "
				"Squelette teinté pierre froide, et Feu-follet en éclat de cristal blanc lumineux.",
				_maquette(
					"B",
					"Bête ailée trapue : crocs visibles, parade conseillée au Prologue.",
					"Serpent cyan vif : très lisible dans les roseaux, avale les pièces.",
					"Squelette teinté pierre froide (faible à la Lumière).",
					"Éclat de cristal blanc : résiste à la Lumière, sensible aux coups.",
				),
			),
			p(
				"C",
				"Piste C : Créatures plus étranges et rapides",
				"Charognard en œil rôdeur d'Ombre, Serpent en ver boueux dodu (idéal pour « Roulade boueuse »), "
				"Squelette plus décharné, et Feu-follet en petite lueur ailée très mobile.",
				_maquette(
					"C",
					"Œil rôdeur corrompu : guette dans la brume, bond d'Ombre.",
					"Ver boueux court et dodu : roule comme un tonneau.",
					"Squelette décharné : boucles rouillées qui tintent dans le noir.",
					"Petite lueur ailée : virevolte autour des piliers de la crypte.",
				),
			),
		],
	}]
