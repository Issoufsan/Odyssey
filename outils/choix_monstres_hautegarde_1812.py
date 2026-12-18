# choix_monstres_hautegarde_1812.py : maquettes du 18/12 pour « Monstres du Puits aux Rats » (propositions A, B, C mélangeables).

from pathlib import Path                                                     # Gestion des chemins vers les planches du jeu.
import fabriquer_choix as f                                                  # Couleurs, chemins et gabarits communs du site des choix.
from PIL import Image, ImageEnhance                                          # Pour découper, teinter et agrandir les vraies planches du jeu.

DOSSIER_MONSTRES = f.LPC / "monstres"                                        # Dossier des vraies planches de monstres du jeu.
DOSSIER_ANIMAUX = f.LPC / "animaux"                                          # Dossier des vraies planches d'animaux (chats) du jeu.
DOSSIER_CAPTURES = f.RACINE / "captures" / "combats"                         # Dossier des vraies captures de combat du jeu.
DOSSIER_DEST = f.IMAGES / "monstres_hautegarde"                              # Dossier cible des images copiées pour cette page.


# Découpe une case exacte dans une planche du jeu, applique une teinte éventuelle et sauve en pixel art net.
def _decouper_boite(src: Path, boite: tuple, nom_sortie: str, teinte: tuple = None, taille: int = 128) -> None:
	if not src.exists():                                                     # Ignore proprement si la planche source est absente.
		return                                                               # Sort sans erreur pour ne pas bloquer la génération.
	planche = Image.open(src).convert("RGBA")                                # Ouvre la planche avec sa couche transparente.
	x0, y0, x1, y1 = boite                                                   # Coordonnées exactes de la vignette à extraire.
	vignette = planche.crop((                                                # Borne la découpe aux dimensions réelles de l'image.
		min(x0, planche.width - 1),
		min(y0, planche.height - 1),
		min(x1, planche.width),
		min(y1, planche.height),
	))
	if teinte is not None:                                                   # Applique une teinte légère pour les variantes élémentaires.
		r_t, g_t, b_t = teinte                                               # Multiplicateurs rouge, vert et bleu.
		px = vignette.load()                                                 # Accès direct aux pixels de la vignette.
		for y in range(vignette.height):                                     # Parcourt chaque ligne de pixels.
			for x in range(vignette.width):                                  # Parcourt chaque colonne de pixels.
				r, g, b, a = px[x, y]                                        # Lit la couleur et l'opacité du pixel.
				if a > 0:                                                    # Ne modifie que les pixels non transparents.
					px[x, y] = (                                             # Recalcule la teinte en restant entre 0 et 255.
						min(255, int(r * r_t)),
						min(255, int(g * g_t)),
						min(255, int(b * b_t)),
						a,
					)
	vignette = ImageEnhance.Contrast(vignette).enhance(1.12)                 # Renforce la lisibilité sur fond sombre d'égout.
	vignette.resize((taille, taille), Image.NEAREST).save(DOSSIER_DEST / nom_sortie) # Agrandit en pixels nets (NEAREST) et enregistre.


# Copie et découpe les vraies images du jeu vers outils/choix_site/images/monstres_hautegarde/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	puits = DOSSIER_CAPTURES / "crypte_face.png"                             # Vraie capture souterraine du jeu pour les canaux.
	if puits.exists():                                                       # Vérifie la présence de la capture souterraine.
		(DOSSIER_DEST / "puits_fond.png").write_bytes(puits.read_bytes())    # Copie la capture comme décor du Puits aux Rats.
	bas_quartier = f.RACINE / "captures" / "nuit_champs_lavoir.png"          # Vraie capture nocturne avec pierre et eau du jeu.
	if bas_quartier.exists():                                                # Vérifie la présence de la capture nocturne.
		(DOSSIER_DEST / "ruelles_fond.png").write_bytes(bas_quartier.read_bytes()) # Copie la capture comme décor du bas quartier.
	_decouper_boite(                                                         # Vraie torche murale du jeu pour éclairer les canaux.
		f.LPC / "donjons" / "torche_animee" / "animated_torch_0.png",
		(0, 0, 32, 64), "torche.png", None, 64,
	)
	# --- 16. Rat corrompu des canaux (Ombre, propositions A, B, C) ---
	_decouper_boite(                                                         # A : gros rat gris-sombre des canaux (80x64, rangée bas).
		DOSSIER_MONSTRES / "betes_sauvages" / "lpc_animals_2022_v1.1" / "lpc animals 2022 v1.1" / "combined creature spritesheets" / "giant rat 80x64 (Sevarihk).png",
		(0, 128, 80, 192), "rat_A.png", (0.78, 0.68, 1.05),
	)
	_decouper_boite(                                                         # B : rat vif LPC de la planche rat_chat_chien.
		DOSSIER_MONSTRES / "rat_chat_chien" / "lpccatratdog_0.png",
		(0, 0, 32, 32), "rat_B.png", (0.82, 0.72, 1.08),
	)
	_decouper_boite(                                                         # C : petit rongeur nerveux en nuée (32x32, rangée bas).
		DOSSIER_MONSTRES / "betes_sauvages" / "lpc_animals_2022_v1.1" / "lpc animals 2022 v1.1" / "combined creature spritesheets" / "mice 32x32.png",
		(0, 64, 32, 96), "rat_C.png", (0.75, 0.65, 1.12),
	)
	# --- 17. Chat spectral des ruelles (Foudre, propositions A, B, C) ---
	_decouper_boite(                                                         # A : chat noir de chats.png teinté Foudre bleu électrique.
		DOSSIER_ANIMAUX / "chats_bluecarrot" / "chats.png",
		(0, 64, 32, 96), "chat_A.png", (0.75, 1.05, 1.35),
	)
	_decouper_boite(                                                         # B : chat roux de chats.png teinté Foudre dorée vive.
		DOSSIER_ANIMAUX / "chats_bluecarrot" / "chats.png",
		(256, 64, 288, 96), "chat_B.png", (1.22, 1.15, 0.72),
	)
	_decouper_boite(                                                         # C : chat tigré gris de chats.png teinté spectre violet-cyan.
		DOSSIER_ANIMAUX / "chats_bluecarrot" / "chats.png",
		(128, 64, 160, 96), "chat_C.png", (0.92, 0.98, 1.32),
	)
	# --- 18. Limon d'égout (Eau, propositions A, B, C) ---
	_decouper_boite(                                                         # A : slime officiel (donnees_monstres.gd) teinté eau trouble.
		DOSSIER_MONSTRES / "monstres_lpc" / "slime.png",
		(0, 128, 64, 192), "limon_A.png", (0.62, 0.95, 1.18),
	)
	_decouper_boite(                                                         # B : petit limon trapu des donjons teinté vase bleu-vert.
		f.LPC / "donjons" / "base_assets_lpc" / "sprites" / "monsters" / "slime.png",
		(32, 0, 64, 32), "limon_B.png", (0.68, 0.98, 1.08),
	)
	_decouper_boite(                                                         # C : slime en vague bondissante (pose 3) teinté eau sombre.
		DOSSIER_MONSTRES / "monstres_lpc" / "slime.png",
		(192, 128, 256, 192), "limon_C.png", (0.55, 0.85, 1.22),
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
		f'<img src="images/monstres_hautegarde/{img_nom}" alt="{nom}" '
		f'style="width:104px;height:104px;image-rendering:pixelated;display:block;margin:0 auto 6px">'
		f'<div style="font-size:14px;font-weight:700;color:{f.OR2}">{nom}</div>'
		f'<div style="margin:3px 0 5px">{tag}</div>'
		f'<div style="font-size:11px;color:#cfc7b4;margin-bottom:5px">{meta}</div>'
		f'<div style="font-size:12px;line-height:1.3;color:#ece6d8">{legende}</div>'
		f'</div>'
	)


# Dessine la scène double : Bas quartier de Hautegarde (nuit, rues larges, plantes) à gauche + Puits aux Rats à droite.
def _maquette(lettre: str, l_rat: str, l_chat: str, l_limon: str) -> str:
	fond_ruelles = (                                                         # Moitié gauche : Bas quartier de Hautegarde (nuit, rues larges, jamais vide).
		'<div style="position:absolute;left:0;top:0;width:340px;height:540px;overflow:hidden;background:#151824">'
		'<img src="images/monstres_hautegarde/ruelles_fond.png" alt="Bas quartier de Hautegarde" '
		'style="width:100%;height:100%;object-fit:cover;opacity:0.42;image-rendering:pixelated">'
		'<svg viewBox="0 0 340 540" width="340" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<rect x="70" y="90" width="200" height="450" fill="#252836" opacity="0.55"/>'
		'<path d="M18,520 Q30,455 44,520 M36,520 Q48,465 58,520 M285,515 Q298,450 312,515" '
		'stroke="#467a3e" stroke-width="4" fill="none"/>'
		'</svg></div>'
	)
	fond_puits = (                                                           # Moitié droite : Le Puits aux Rats (canaux, mousses, torches).
		'<div style="position:absolute;left:340px;top:0;width:620px;height:540px;overflow:hidden;'
		'border-left:3px solid #3d3350;background:#12141c">'
		'<img src="images/monstres_hautegarde/puits_fond.png" alt="Le Puits aux Rats" '
		'style="width:100%;height:100%;object-fit:cover;opacity:0.46;image-rendering:pixelated">'
		'<div style="position:absolute;inset:0;background:linear-gradient(180deg,rgba(12,16,24,.35) 0%,rgba(14,34,42,.55) 100%)"></div>'
		'<img src="images/monstres_hautegarde/torche.png" alt="Torche" '
		'style="position:absolute;left:24px;top:72px;width:32px;height:64px;image-rendering:pixelated">'
		'<img src="images/monstres_hautegarde/torche.png" alt="Torche" '
		'style="position:absolute;right:24px;top:72px;width:32px;height:64px;image-rendering:pixelated">'
		'</div>'
	)
	titre_g = (                                                              # Bandeau pour le quartier bas de Hautegarde (ville en quartiers, rues larges).
		f'<div style="position:absolute;left:16px;top:14px;width:308px;padding:6px 8px;'
		f'background:rgba(18,15,26,.92);border:2px solid {f.OR};border-radius:8px;'
		f'font-size:13px;font-weight:700;color:{f.OR2};text-align:center">'
		f'Bas quartier de Hautegarde (nuit) · {lettre}</div>'
	)
	titre_d = (                                                              # Bandeau pour le Puits aux Rats (canaux et basses fosses).
		f'<div style="position:absolute;left:356px;top:14px;width:588px;padding:6px 10px;'
		f'background:rgba(18,15,26,.92);border:2px solid {f.OR};border-radius:8px;'
		f'font-size:13px;font-weight:700;color:{f.OR2};text-align:center">'
		f'Le Puits aux Rats (canaux &amp; basses fosses) · Proposition {lettre}</div>'
	)
	c_chat = _carte_monstre(                                                 # Carte du Chat spectral dans le bas quartier à gauche.
		f"chat_{lettre}.png", "17. Chat spectral des ruelles",
		"Nv 5 · Foudre · ~32 PV (faible à Terre)", l_chat, 32, 96,
	)
	c_rat = _carte_monstre(                                                  # Carte du Rat corrompu dans les canaux au centre-droit.
		f"rat_{lettre}.png", "16. Rat corrompu des canaux",
		"Nv 5 · Ombre · ~28 PV (faible à Lumière)", l_rat, 368, 96,
	)
	c_limon = _carte_monstre(                                                # Carte du Limon d'égout dans les basses fosses à droite.
		f"limon_{lettre}.png", "18. Limon d'égout",
		"Nv 6 · Eau · ~50 PV (faible à Plante/Foudre)", l_limon, 660, 150,
	)
	pied = (                                                                 # Rappel clair en bas : A, B, C mélangeables + règles d'Issouf.
		'<div style="position:absolute;left:16px;right:16px;bottom:10px;padding:6px 10px;'
		'background:rgba(14,11,20,.90);border:1px solid #3d3350;border-radius:6px;'
		'font-size:11px;color:#d6ceb8;text-align:center">'
		'Mélangeable monstre par monstre (ex. A pour le Rat, B pour le Chat, C pour le Limon) · '
		'Hautegarde en quartiers à rues larges, décors et mousses partout.'
		'</div>'
	)
	return f.ecran(fond_ruelles + fond_puits + titre_g + titre_d + c_chat + c_rat + c_limon + pied, "#141822", voile=False)


# Renvoie la page « Monstres du Puits aux Rats » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Une seule page avec trois propositions A, B, C mélangeables.
		"id": "monstres_hautegarde",                                         # Identifiant unique demandé pour cette page.
		"nom": "Monstres : Puits aux Rats",                                  # Titre court dans l'onglet et la liste.
		"titre": "Monstres du Puits aux Rats (Hautegarde)",                  # Grand titre affiché en haut de la page.
		"intro": (                                                           # Résumé fidèle à bible/ch1_bestiaire.md section 4 et aux règles d'Issouf.
			"Acte I — section 4 du bestiaire : 3 monstres avec les vrais sprites LPC et captures du jeu. "
			"Proposé par Claude : fiche complète du Rat corrompu (base 03_scenario.md), "
			"fiches complètes du Chat spectral des ruelles et du Limon d'égout, comportements en combat, notes et butins. "
			"Règles d'Issouf appliquées : Hautegarde en 2-3 quartiers à rues larges, cartes jamais vides "
			"(plantes, mousses, torches et décor partout), et propositions A, B, C mélangeables monstre par monstre."
		),
		"choisir": [                                                         # Les trois propositions A, B, C à départager ou mélanger.
			p(
				"A",
				"Piste A : Fidèle et imposante (gros rat + chat sombre + slime du jeu)",
				"Gros rat sombre très lisible dans les canaux, chat noir à lueur électrique, "
				"et limon basé sur le slime officiel (donnees_monstres.gd) teinté eau trouble.",
				_maquette(
					"A",
					"Gros rat d'égout : attaque par 2 ou 3, morsure infecte avec poison.",
					"Chat noir électrique : esquive le premier coup sans étourdissement ni sort.",
					"Slime officiel teinté égout : encaisse les coups, fond sous Foudre et Plante.",
				),
			),
			p(
				"B",
				"Piste B : Vive et contrastée (rat agile + chat doré + petit limon)",
				"Rat agile des égouts, chat roux doré très visible la nuit dans les larges ruelles, "
				"et limon trapu des basses fosses.",
				_maquette(
					"B",
					"Rat rapide des canaux : cherche à empoisonner avant les flèches de Lysa.",
					"Chat doré de Foudre : griffe crépitante et queue fourchue étourdissante.",
					"Limon trapu de vase : vague trouble sur tout le groupe et étreinte lente.",
				),
			),
			p(
				"C",
				"Piste C : Spectrale et nerveuse (nuée de rats + chat fantôme + limon bondissant)",
				"Petit rongeur nerveux en nuée grise, chat tigré à aura spectrale cyan-violet, "
				"et limon en vague d'eau sombre prête à bondir.",
				_maquette(
					"C",
					"Petit rat nerveux : évoque la nuée grise rapide dans le noir.",
					"Chat spectral cyan-violet : silhouette fantomatique à deux queues.",
					"Limon en vague sombre : pose bondissante pour illustrer Vague trouble.",
				),
			),
		],
	}]
