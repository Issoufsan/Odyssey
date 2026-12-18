# choix_scene_eveil_sept_1812.py : maquettes du 18/12 pour « Scène manga : L'Éveil et la Rencontre de Sept » (propositions A, B, C).

import fabriquer_choix as f                                                  # Couleurs, sprites et gabarits communs du site des choix.
from PIL import Image                                                        # Prépare les vraies images du jeu (LPC, captures, portraits).

NOIR = "#120f1a"                                                             # Fond sombre des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond semi-transparent pour lire les textes sur la scène.
BORD_OR = "#dab867"                                                          # Bord doré des cases manga et du parchemin Système.
OR = "#f2cc73"                                                               # Or vif des titres, des runes ambrées et de l'encre du Système.
CASE = "#1c1726"                                                             # Fond sombre d'une pastille ou d'une vignette.
BORD = "#3d3350"                                                             # Bord discret des pastilles secondaires.
TEXTE = "#ebe6d9"                                                            # Texte clair principal des dialogues et légendes.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions techniques.
VERT = "#9ee88c"                                                             # Vert des plantes, mousses et feuilles luminescentes (carte jamais vide).
BLEU = "#78c8ff"                                                             # Bleu glacé de l'alcôve souterraine et de la lueur cristalline.
CLAUDE = "#f0a8d0"                                                           # Rose doux pour signaler chaque élément « proposé par Claude ».
DOSSIER = "scene_eveil_sept"                                                 # Sous-dossier des images dans outils/choix_site/images/.


# Prépare toutes les vraies images du jeu (captures, héros, Sept A/B, Gardien, décor et plantes) dans scene_eveil_sept/.
def images() -> None:
	sortie = f.IMAGES / DOSSIER                                              # Dossier cible dans outils/choix_site/images/scene_eveil_sept/.
	sortie.mkdir(parents=True, exist_ok=True)                                # Crée le dossier s'il n'existe pas encore.
	pnj = f.LPC / "personnages" / "pnj"                                      # Dossier des vrais personnages LPC du projet.
	f.sprite_dossier(pnj / "jin" / "standard" / "walk", sortie / "heros.png", rangee=2, taille=128)         # Vrai sprite du héros (Jin).
	f.sprite_dossier(pnj / "sept" / "standard" / "walk", sortie / "sept_jeu.png", rangee=2, taille=128)     # Vrai sprite en jeu de Sept.
	persos = f.RACINE / "outils" / "choix_personnages"                       # Dossier des variantes A et B de Sept déjà générées.
	Image.open(persos / "sept_A.png").convert("RGBA").resize((128, 128), Image.NEAREST).save(sortie / "sept_A.png")   # Variante Sept A.
	Image.open(persos / "sept_B.png").convert("RGBA").resize((128, 128), Image.NEAREST).save(sortie / "sept_B.png")   # Variante Sept B.
	golem = Image.open(f.LPC / "monstres" / "golem" / "golem-walk.png").convert("RGBA")                     # Planche du Gardien automate.
	golem.crop((0, 128, 64, 192)).resize((96, 96), Image.NEAREST).save(sortie / "gardien.png")              # Découpe le Gardien de face.
	donjons = f.LPC / "donjons"                                              # Dossier des vrais décors de donjon LPC.
	colonne = Image.open(donjons / "colonnes_basalte" / "BasaltColumns_0.png").convert("RGBA")              # Colonnes de pierre de la crypte.
	colonne.crop((0, 0, 64, 96)).resize((48, 72), Image.NEAREST).save(sortie / "pilier.png")                # Pilier en pierre ancienne.
	cristal = Image.open(donjons / "cristal_tournant" / "crystal-qubodup-ccby3-32-blue.png").convert("RGBA") # Cristal / feuille luminescente.
	cristal.crop((0, 0, 32, 32)).resize((44, 44), Image.NEAREST).save(sortie / "feuille_lum.png")           # Lueur de l'alcôve de Sept.
	torche = Image.open(donjons / "torche_animee" / "animated_torch_0.png").convert("RGBA")                 # Torche murale du sanctuaire.
	torche.crop((0, 0, 32, 64)).resize((32, 64), Image.NEAREST).save(sortie / "torche.png")                 # Torche d'ambiance souterraine.
	plantes = Image.open(f.LPC / "nature" / "fleurs_plantes_champignons" / "plants.png").convert("RGBA")    # Planche de plantes LPC.
	plantes.crop((0, 0, 32, 32)).resize((40, 40), Image.NEAREST).save(sortie / "plante_1.png")              # Mousse humide (carte jamais vide).
	plantes.crop((32, 0, 64, 32)).resize((40, 40), Image.NEAREST).save(sortie / "plante_2.png")             # Fougère souterraine (carte jamais vide).
	crypte = Image.open(f.RACINE / "captures" / "combats" / "crypte_face.png").convert("RGB")               # Vraie capture de la Crypte des Racines.
	crypte.resize((960, 540), Image.NEAREST).save(sortie / "fond_crypte.png")                               # Fond 960 x 540 fidèle au jeu.
	chapelle = Image.open(f.RACINE / "captures" / "interieur_chapelle.png").convert("RGB")                  # Vraie capture de pierre sombre.
	chapelle.crop((320, 180, 1600, 900)).resize((480, 270), Image.NEAREST).save(sortie / "pierre_autel.png") # Texture pierre pour l'autel.


# Renvoie une balise <img> positionnée vers une vraie image préparée dans scene_eveil_sept/.
def _img(nom: str, x: int, y: int, w: int, h: int) -> str:
	return (                                                                 # Place un sprite ou un décor pixel art aux coordonnées exactes.
		f'<img src="images/{DOSSIER}/{nom}" alt="" '
		f'style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:{h}px;'
		f'image-rendering:pixelated;pointer-events:none">'
	)


# Renvoie un badge rose « Proposé par Claude » pour respecter la règle de transparence sur la bible.
def _badge_claude() -> str:
	return (                                                                 # Étiquette explicite demandée par Issouf.
		f'<span style="display:inline-block;margin-left:6px;padding:1px 6px;'
		f'background:rgba(240,168,208,0.16);border:1px solid {CLAUDE};border-radius:4px;'
		f'font-size:10px;font-weight:700;color:{CLAUDE}">Proposé par Claude</span>'
	)


# Renvoie le bandeau supérieur rappelant le nom de la proposition et les règles d'Issouf.
def _bandeau(titre: str, regle: str) -> str:
	return (                                                                 # Bandeau fixe en haut de la scène 960 x 540.
		f'<div style="position:absolute;left:16px;right:16px;top:10px;'
		f'padding:6px 12px;background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;gap:10px;z-index:6">'
		f'<b style="font-size:14px;color:{OR}">{titre}</b>'
		f'<span style="font-size:11px;color:{TEXTE_PALE}">{regle}</span></div>'
	)


# Renvoie le parchemin ancien à l'encre d'or pour l'éveil du Système.
def _parchemin_systeme(x: int, y: int, w: int) -> str:
	return (                                                                 # Fenêtre parchemin doré du réveil du Système.
		f'<div style="position:absolute;left:{x}px;top:{y}px;width:{w}px;padding:6px 10px;'
		f'background:linear-gradient(180deg, rgba(46,35,20,0.96) 0%, rgba(28,21,12,0.96) 100%);'
		f'border:2px solid {OR};border-radius:6px;box-shadow:0 2px 10px rgba(0,0,0,0.7);z-index:4">'
		f'<div style="font-size:10px;font-weight:700;color:{OR}">SYSTÈME · Parchemin ancien{_badge_claude()}</div>'
		f'<div style="font-size:12px;font-weight:700;color:#ffe69b;margin-top:2px">[Lien établi. Bienvenue, Joueur.]</div></div>'
	)


# Renvoie une case de planche manga sombre avec bord doré, titre et mention éventuelle « Proposé par Claude ».
def _case(x: int, y: int, w: int, h: int, titre: str, claude: bool = False, couleur: str = BORD_OR) -> str:
	tag = _badge_claude() if claude else ""                                  # Ajoute le badge si l'élément vient d'une proposition de Claude.
	return (                                                                 # Cadre manga sur fond de crypte assombrie.
		f'<div style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:{h}px;'
		f'background:rgba(16, 13, 24, 0.84);border:3px solid {couleur};border-radius:8px;'
		f'box-shadow:0 4px 14px rgba(0,0,0,0.7);overflow:hidden">'
		f'<div style="padding:5px 9px;background:rgba(18,15,26,0.95);border-bottom:1px solid {BORD};'
		f'font-size:12px;font-weight:700;color:{OR}">{titre}{tag}</div></div>'
	)


# Renvoie un bloc d'affichage comparatif pour Sept A et Sept B dans l'alcôve.
def _sept_ab(x: int, y: int) -> str:
	return (                                                                 # Affiche les deux variantes A et B côte à côte avec leur légende.
		f'<div style="position:absolute;left:{x}px;top:{y}px;display:flex;gap:8px;align-items:flex-end;z-index:4">'
		f'<div style="text-align:center;background:{FOND};border:1px solid {BLEU};border-radius:6px;padding:4px 6px">'
		f'<img src="images/{DOSSIER}/sept_A.png" alt="Sept A" style="width:68px;height:68px;image-rendering:pixelated;display:block">'
		f'<div style="font-size:10px;font-weight:700;color:{OR}">Sept A</div></div>'
		f'<div style="text-align:center;background:{FOND};border:1px solid {BLEU};border-radius:6px;padding:4px 6px">'
		f'<img src="images/{DOSSIER}/sept_B.png" alt="Sept B" style="width:68px;height:68px;image-rendering:pixelated;display:block">'
		f'<div style="font-size:10px;font-weight:700;color:{OR}">Sept B</div></div></div>'
	)


# Renvoie une bulle de dialogue courte avec émote et mention « Proposé par Claude ».
def _bulle(x: int, y: int, w: int, emote: str, texte: str) -> str:
	return (                                                                 # Bulle de dialogue lisible dans une case manga.
		f'<div style="position:absolute;left:{x}px;top:{y}px;width:{w}px;padding:6px 8px;'
		f'background:{FOND};border:1px solid {BORD_OR};border-radius:6px;z-index:4">'
		f'<div style="font-size:10px;font-weight:700;color:{VERT}">Émote {emote}{_badge_claude()}</div>'
		f'<div style="font-size:11px;color:{TEXTE};line-height:1.28;margin-top:2px">{texte}</div></div>'
	)


# Renvoie la barre inférieure résumant l'ambiance sonore, les silences, les émotes et les 3 choix.
def _barre_bas(items: tuple) -> str:
	puces = "".join(                                                         # Construit une puce compacte par repère de scène.
		f'<div style="flex:1;background:{CASE};border:1px solid {BORD};border-radius:5px;padding:4px 7px">'
		f'<div style="font-size:10px;font-weight:700;color:{OR}">{titre}</div>'
		f'<div style="font-size:10px;color:{TEXTE_PALE};line-height:1.2">{info}</div></div>'
		for titre, info in items
	)
	return (                                                                 # Barre fixe en bas de l'écran 960 x 540.
		f'<div style="position:absolute;left:16px;right:16px;bottom:10px;'
		f'display:flex;gap:7px;z-index:6">{puces}</div>'
	)


# Assemble la vraie capture de la Crypte des Racines avec un voile sombre pour faire ressortir les cases manga.
def _scene_crypte(contenu: str) -> str:
	fond = (                                                                 # Vraie capture de la crypte du projet en arrière-plan.
		f'<img src="images/{DOSSIER}/fond_crypte.png" alt="" '
		f'style="position:absolute;inset:0;width:960px;height:540px;object-fit:cover;image-rendering:pixelated">'
		'<div style="position:absolute;inset:0;background:rgba(12,10,20,0.48)"></div>'
	)
	return f.ecran(fond + contenu, NOIR, voile=False)                        # Renvoie l'écran complet 960 x 540.


# Proposition A : planche manga en 3 cases verticales côte à côte (rythme chronologique).
def _maquette_a() -> str:
	bandeau = _bandeau(                                                      # Titre et rappel des règles d'implantation.
		"A · Planche 3 cases côte à côte (Éveil → Gardien → Sept A/B)",
		"Crypte jamais vide (mousses, fougères, racines) · Rues larges & villes en 2-3 quartiers ailleurs",
	)
	case1 = (                                                                # Case 1 : écran noir, main sur l'autel fissuré, runes ambrées et Système.
		_case(18, 56, 296, 404, "1. Écran noir & Autel fissuré", claude=True)
		+ _img("pierre_autel.png", 32, 96, 268, 120)
		+ _img("torche.png", 36, 98, 28, 56)
		+ _img("plante_1.png", 254, 174, 34, 34)
		+ _parchemin_systeme(32, 224, 268)
		+ _bulle(32, 298, 268, "[!]", "Battement de cœur. Main couverte de poussière : les runes ambrées s'allument une à une.")
		+ _bulle(32, 376, 268, "[...]", "Silence souterrain + goutte d'eau au loin (...). Le héros serre son Épée en bois.")
	)
	case2 = (                                                                # Case 2 : combat contre l'Automate Gardien dans la crypte végétalisée.
		_case(332, 56, 296, 404, "2. Automate Gardien & Couloir", claude=True)
		+ _img("pilier.png", 346, 102, 42, 64)
		+ _img("pilier.png", 572, 102, 42, 64)
		+ _img("heros.png", 374, 170, 76, 76)
		+ _img("gardien.png", 494, 154, 88, 88)
		+ _img("plante_1.png", 348, 232, 34, 34)
		+ _img("plante_2.png", 448, 238, 34, 34)
		+ _img("plante_2.png", 576, 232, 34, 34)
		+ _bulle(346, 282, 268, "[...]", "Gestes : l'Épée en bois tremble encore. La caméra glisse ensuite vers l'alcôve verte.")
		+ _bulle(346, 366, 268, "[♪]", "Musique : nappe cristalline et douce (écho d'un sanctuaire oublié).")
	)
	case3 = (                                                                # Case 3 : alcôve luminescente, chiffre VII, Sept A & B et les 3 choix.
		_case(646, 56, 296, 404, "3. Alcôve VII & Sept A / B", claude=True, couleur=BLEU)
		+ _img("feuille_lum.png", 662, 102, 38, 38)
		+ _img("feuille_lum.png", 888, 102, 38, 38)
		+ _img("plante_2.png", 660, 214, 36, 36)
		+ _img("plante_1.png", 888, 214, 36, 36)
		+ _sept_ab(706, 108)
		+ f'<div style="position:absolute;left:764px;top:96px;font-size:12px;font-weight:700;color:{OR}">VII</div>'
		+ _bulle(660, 246, 268, "[?]", "Sept penche la tête : « Appelle-moi Sept. Et toi... comment tu t'appelles ? »")
		+ _bulle(660, 330, 268, "Choix", "1. Viens (+2) · 2. Reste derrière (+1) · 3. Pas le temps (-1). Branche luminescente.")
	)
	barre = _barre_bas((                                                     # Légende de lecture en bas de la planche A.
		("Plan [Claude]", "Écran noir → Autel → Gardien → Alcôve"),
		("Système", "Parchemin ancien à l'encre d'or"),
		("Sept A / B", "Yeux dorés, cheveux blancs, VII"),
		("Décor vivant", "Plantes, mousses et piliers partout"),
	))
	return _scene_crypte(bandeau + case1 + case2 + case3 + barre)


# Proposition B : grande scène centrale dédiée à la rencontre de Sept A / B, encadrée par l'éveil en haut et les choix en bas.
def _maquette_b() -> str:
	bandeau = _bandeau(                                                      # Titre et rappel des règles d'implantation.
		"B · Grande scène centrale sur Sept A / B (Éveil en haut, Choix en bas)",
		"Lecture directe des émotions et gestes · Crypte densément décorée",
	)
	haut_g = (                                                               # Vignette haut-gauche : autel fissuré et réveil du Système.
		_case(18, 56, 452, 128, "1. Réveil du Système sur l'autel", claude=True)
		+ _img("pierre_autel.png", 28, 92, 150, 80)
		+ _img("plante_1.png", 30, 142, 32, 32)
		+ _parchemin_systeme(186, 94, 272)
	)
	haut_d = (                                                               # Vignette haut-droite : combat contre l'Automate Gardien.
		_case(490, 56, 452, 128, "2. Automate Gardien & Épée en bois", claude=True)
		+ _img("heros.png", 516, 94, 72, 72)
		+ _img("gardien.png", 614, 88, 82, 82)
		+ _img("plante_2.png", 500, 142, 32, 32)
		+ _bulle(708, 92, 222, "[!]", "L'épée en bois tremble ; puis la caméra glisse vers l'alcôve.")
	)
	centre = (                                                               # Grande case centrale : alcôve verte, VII, Sept A & B, héros, feuilles luminescentes.
		_case(18, 194, 924, 256, "3. L'Alcôve verte de feuilles luminescentes — Rencontre de Sept A / B", claude=True, couleur=BLEU)
		+ _img("pilier.png", 34, 240, 48, 72)
		+ _img("pilier.png", 878, 240, 48, 72)
		+ _img("feuille_lum.png", 94, 244, 42, 42)
		+ _img("feuille_lum.png", 820, 244, 42, 42)
		+ _img("plante_1.png", 40, 392, 40, 40)
		+ _img("plante_2.png", 140, 398, 40, 40)
		+ _img("plante_1.png", 780, 398, 40, 40)
		+ _img("plante_2.png", 876, 392, 40, 40)
		+ _img("heros.png", 210, 290, 96, 96)
		+ _sept_ab(388, 258)
		+ f'<div style="position:absolute;left:456px;top:234px;font-size:14px;font-weight:700;color:{OR}">Chiffre VII gravé</div>'
		+ _bulle(574, 244, 342, "[?]", "Gestes : yeux dorés qui s'ouvrent, tête penchée, touche le bout de sa manche.")
		+ _bulle(574, 336, 342, "[...]", "« ... Qui est là ? Il fait froid ici. Appelle-moi Sept. Et toi ? »")
	)
	barre = _barre_bas((                                                     # Les 3 choix de dialogue et la musique en pied d'écran.
		("Choix 1 [Claude]", "« Moi c'est [Prénom]. Viens. » (Affinité +2)"),
		("Choix 2 [Claude]", "« [Prénom]. Reste derrière moi. » (+1)"),
		("Choix 3 [Claude]", "« Pas le temps, je dois sortir. » (-1)"),
		("Musique & Silence", "Nappe cristalline + goutte d'eau (...)"),
	))
	return _scene_crypte(bandeau + haut_g + haut_d + centre + barre)


# Proposition C : découpage manga dynamique en bandes horizontales superposées (gros plans et profondeur).
def _maquette_c() -> str:
	bandeau = _bandeau(                                                      # Titre et rappel des règles d'implantation.
		"C · Bandes manga superposées & gros plans (Rythme dramatique)",
		"Gros plan sur l'autel puis sur l'apparition de Sept A / B · Décors fournis",
	)
	bande1 = (                                                               # Bande supérieure : gros plan autel, runes ambrées et parchemin Système.
		_case(18, 56, 924, 118, "Bande 1 · Écran noir → Main poussiéreuse sur l'autel de pierre", claude=True)
		+ _img("pierre_autel.png", 30, 88, 190, 78)
		+ _img("torche.png", 230, 96, 32, 64)
		+ _img("plante_1.png", 272, 130, 34, 34)
		+ _parchemin_systeme(318, 92, 320)
		+ _bulle(652, 92, 276, "[!]", "Runes ambrées allumées une à une · Goutte d'eau au loin (...).")
	)
	bande2 = (                                                               # Bande médiane : combat contre l'Automate Gardien + glissement vers l'alcôve.
		_case(18, 184, 924, 118, "Bande 2 · Combat contre l'Automate Gardien → Glissement vers l'alcôve", claude=True)
		+ _img("pilier.png", 34, 222, 42, 64)
		+ _img("heros.png", 104, 218, 76, 76)
		+ _img("gardien.png", 214, 210, 86, 86)
		+ _img("plante_2.png", 322, 254, 36, 36)
		+ _img("plante_1.png", 374, 254, 36, 36)
		+ _bulle(430, 218, 498, "[...]", "Le héros serre son Épée en bois d'entraînement. Nappe cristalline douce en fond sonore.")
	)
	bande3 = (                                                               # Bande inférieure : gros plan sur Sept A et B, branche luminescente et choix.
		_case(18, 312, 924, 148, "Bande 3 · Alcôve lumineuse — Éveil de Sept A / B devant le chiffre VII", claude=True, couleur=BLEU)
		+ _img("feuille_lum.png", 32, 352, 40, 40)
		+ _img("plante_2.png", 34, 412, 36, 36)
		+ _sept_ab(84, 352)
		+ _img("sept_jeu.png", 268, 364, 76, 76)
		+ _bulle(360, 346, 276, "[?]", "Yeux dorés, tête penchée, serre sa Branche luminescente : « Appelle-moi Sept. »")
		+ _bulle(648, 346, 280, "3 Choix", "Doux (+2) · Protecteur (+1) · Pressé (-1) : « D'accord, je te suis / Pardon... »")
	)
	barre = _barre_bas((                                                     # Rappel synthétique des éléments en bas de la planche C.
		("Plan [Claude]", "3 bandes horizontales cinématographiques"),
		("Gestes [Claude]", "Épée tremblante, yeux dorés, manche"),
		("Dialogues [Claude]", "Système or + Sept VII + 3 réponses"),
		("Règles Issouf", "Sol végétalisé, rien de vide"),
	))
	return _scene_crypte(bandeau + bande1 + bande2 + bande3 + barre)


# Enveloppe une maquette 960 x 540 dans le cadre responsive du site des choix.
def _cadre(ecran: str) -> str:
	return f'<div class="cadre"><div class="echelle">{ecran}</div></div>'   # Réduit l'écran 960 x 540 à la largeur du site.


# Renvoie la page « Scène manga : L'Éveil et la Rencontre de Sept » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C mélangeables.
		"id": "scene_eveil_sept",                                            # Clé unique demandée pour la page.
		"nom": "Scène manga : L'Éveil et la Rencontre de Sept",              # Nom dans le menu du site des choix.
		"titre": "Scène manga : L'Éveil et la Rencontre de Sept",            # Grand titre affiché en haut de la page.
		"intro": (                                                           # Contexte bible Scène 1 et règles d'Issouf.
			"Prologue dans la Crypte des Racines (bible/ch1_scenes_dialogues.md, Scène 1 — Ouverture) : "
			"cadrage manga du réveil du Système (parchemin à l'encre d'or) et de l'apparition de Sept (variantes A et B). "
			"Règles d'Issouf appliquées : cartes jamais vides (plantes, mousses et décor partout), "
			"grandes villes prévues en 2 ou 3 quartiers à rues larges, et chaque élément marqué [Proposé par Claude] "
			"(Plan, Gestes, Dialogues) est signalé comme tel. Tu peux mélanger A, B et C."
		),
		"choisir": [                                                         # Les trois propositions A, B, C mélangeables.
			p(
				"A",
				"Planche en 3 cases verticales côte à côte (progression chronologique)",
				"Ce qui est bien : suit pas à pas l'écran noir, l'autel avec le Système, le combat contre le Gardien et l'alcôve de Sept A/B. "
				"Ce qui est moins bien : chaque case est plus étroite pour les longs dialogues.",
				_cadre(_maquette_a()),
			),
			p(
				"B",
				"Grande case centrale sur Sept A / B (éveil en haut, choix en bas)",
				"Ce qui est bien : met en valeur l'alcôve de feuilles luminescentes, le chiffre VII et la comparaison directe entre Sept A et Sept B. "
				"Ce qui est moins bien : résume plus vite l'autel et le combat en haut.",
				_cadre(_maquette_b()),
			),
			p(
				"C",
				"Bandes manga horizontales & gros plans (rythme dramatique)",
				"Ce qui est bien : donne de la largeur à chaque temps fort (autel, Gardien, Sept A/B) et garde les dialogues très lisibles. "
				"Ce qui est moins bien : moins de hauteur libre pour les décors verticaux.",
				_cadre(_maquette_c()),
			),
		],
	}]
