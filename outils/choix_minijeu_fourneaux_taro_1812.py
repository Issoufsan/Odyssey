# choix_minijeu_fourneaux_taro_1812.py : maquettes du 18/12 pour « Mini-jeu : Les fourneaux de Taro » (propositions A, B, C).

import html                                                                  # Pour protéger les textes affichés dans les cartes HTML.
import fabriquer_choix as f                                                  # Couleurs, sprites LPC, icônes et gabarits du site des choix.

DOSSIER_DEST = f.IMAGES / "minijeu_fourneaux_taro"                           # Dossier cible des images copiées pour cette page.
CAPTURE_FOND = f.RACINE / "captures" / "interieur_auberge.png"               # Vraie capture d'intérieur d'auberge utilisée comme fond.

NOIR = "#120f1a"                                                             # Fond opaque des fenêtres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.94)"                                              # Fond légèrement transparent (StyleMenu.FOND).
VOILE = "rgba(10, 7, 16, 0.62)"                                              # Voile sombre posé sur le décor du jeu (StyleMenu.VOILE).
BORD_OR = "#dab867"                                                          # Bord doré d'une fenêtre (StyleMenu.BORD_OR).
OR = "#f2cc73"                                                               # Or vif des titres et du repère actif (StyleMenu.OR_VIF).
CASE = "#1c1726"                                                             # Fond d'une case ou d'un bouton (StyleMenu.CASE).
CASE_VIVE = "#251d33"                                                        # Fond d'une case sélectionnée (StyleMenu.CASE_VIVE).
BORD = "#3d3350"                                                             # Bord discret d'une case (StyleMenu.BORD).
TEXTE = "#ebe6d9"                                                            # Texte principal (StyleMenu.TEXTE).
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire (StyleMenu.TEXTE_PALE).
VERT = "#9ee88c"                                                             # Vert des repères réussis (StyleMenu.VERT).
ROUGE = "#e05a5a"                                                            # Rouge quand la marmite risque de déborder.
ORANGE = "#f28c38"                                                           # Orange vif pour les flammes des fourneaux.

ICONES_UTILES = (                                                            # Icônes RPG du jeu utilisées dans les maquettes.
	"I_C_Carrot",                                                            # Légume à couper (carotte).
	"I_C_GreenPepper",                                                       # Légume à couper (poivron vert).
	"I_C_Mushroom",                                                          # Champignon pour le bouillon.
	"I_C_RedPepper",                                                         # Piment pour le Ragoût ultra-épicé de Jin.
	"I_Leaf",                                                                # Herbes fraîches de la cuisine.
	"W_Dagger001",                                                           # Couteau de cuisine pour couper au tempo.
	"P_White01",                                                             # Fiole blanche représentant le sel à ajouter.
	"I_Water",                                                               # Eau / bouillon de la marmite.
	"S_Fire01",                                                              # Flamme A : feu doux et régulier.
	"S_Fire02",                                                              # Flamme intermédiaire de cuisson.
	"S_Fire03",                                                              # Flamme B : feu vif et rapide.
	"S_Fire04",                                                              # Flamme trop forte (risque de débordement).
	"I_C_Bread",                                                             # Pain chaud servi avec la soupe.
)

INGREDIENTS = (                                                              # Ingrédients et gestes des 3 étapes du mini-jeu.
	("Carottes", "I_C_Carrot", "Étape 1 · Couper", "Couper en rondelles au bon tempo."),
	("Poivrons", "I_C_GreenPepper", "Étape 1 · Couper", "Trancher net sur chaque battement."),
	("Sel fin", "P_White01", "Étape 2 · Assaisonner", "Jeter une pincée quand Taro l'annonce."),
	("Herbes & bouillon", "I_Leaf", "Étape 3 · Remuer", "Tourner la louche sans faire déborder."),
)

FLAMMES_AB = (                                                               # Les deux allures de flammes proposées (A et B).
	("Flamme A · Feu doux", "S_Fire01", VERT, "Rythme calme (facile), jauge de débordement lente."),
	("Flamme B · Feu vif", "S_Fire03", ORANGE, "Rythme plus rapide, bonus d'affinité avec le Relais."),
)


# Copie les vraies images du jeu (fond, sprites LPC et icônes) dans images/minijeu_fourneaux_taro/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	if CAPTURE_FOND.exists():                                                # Vérifie que la capture d'auberge existe dans captures/.
		(DOSSIER_DEST / "fond_jeu.png").write_bytes(CAPTURE_FOND.read_bytes())   # Copie le fond du jeu vers le site des choix.
	heros = f.LPC / "personnages" / "hero1" / "standard" / "idle"            # Calques LPC du héros immobile.
	if heros.exists():                                                       # Vérifie la présence du dossier du héros.
		f.sprite_dossier(heros, DOSSIER_DEST / "heros.png", rangee=2, taille=128)   # Génère le sprite du héros de face.
	taro = f.LPC / "personnages" / "pnj" / "gaspard" / "standard" / "walk"   # Calques LPC utilisés pour représenter Taro.
	if taro.exists():                                                        # Vérifie la présence du dossier PNJ.
		f.sprite_dossier(taro, DOSSIER_DEST / "taro.png", rangee=2, taille=128)   # Génère le sprite de Taro de face.
	jin = f.LPC / "personnages" / "pnj" / "jin" / "standard" / "walk"        # Calques LPC de Jin (bonus équipe).
	if jin.exists():                                                         # Vérifie la présence du dossier de Jin.
		f.sprite_dossier(jin, DOSSIER_DEST / "jin.png", rangee=2, taille=128)   # Génère le sprite de Jin de face.
	for nom in ICONES_UTILES:                                                # Parcourt chaque icône RPG nécessaire.
		src = f.ICONES_JEU / f"{nom}.png"                                    # Chemin source dans le pack d'icônes du jeu.
		if src.exists():                                                     # Vérifie que l'icône existe bien.
			(DOSSIER_DEST / f"{nom}.png").write_bytes(src.read_bytes())      # Copie l'icône nette dans le dossier cible.


# Renvoie une balise image pixelisée vers une icône ou un sprite copié.
def _img(nom: str, taille: int = 32) -> str:
	return (                                                                 # Image pixel art sans flou de mise à l'échelle.
		f'<img src="images/minijeu_fourneaux_taro/{nom}.png" alt="" '
		f'style="width:{taille}px;height:{taille}px;image-rendering:pixelated;flex-shrink:0">'
	)


# Renvoie le fond du jeu en 960 x 540 recouvert du voile sombre.
def _decor(contenu: str) -> str:
	fond_img = (                                                             # Vraie capture du jeu étirée dans le cadre 960 x 540.
		'<img src="images/minijeu_fourneaux_taro/fond_jeu.png" alt="Cuisine du Relais" '
		'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;image-rendering:pixelated">'
	)
	voile = f'<div style="position:absolute;inset:0;background:{VOILE}"></div>'   # Voile sombre pour garder l'interface lisible.
	return f.ecran(fond_img + voile + contenu, NOIR, voile=False)          # Assemble l'écran 960 x 540 sans double voile.


# Dessine l'en-tête commun du mini-jeu avec le badge « proposé par Claude ».
def _entete(sous_titre: str) -> str:
	return (                                                                 # Bandeau haut avec titre, lieu et mention claire.
		f'<div style="display:flex;justify-content:space-between;align-items:center;'
		f'padding-bottom:8px;border-bottom:1px solid {BORD}">'
		f'<div style="display:flex;align-items:center;gap:8px">'
		f'<b style="font-size:17px;color:{OR}">Les fourneaux de Taro « Poêle-Chaude »</b>'
		f'<span style="font-size:11px;padding:2px 7px;border-radius:4px;background:{CASE_VIVE};'
		f'border:1px solid {BORD_OR};color:{OR}">proposé par Claude</span>'
		f'<span style="font-size:12px;color:{TEXTE_PALE}">· {sous_titre}</span></div>'
		f'<div style="font-size:12px;color:{VERT};font-weight:700">'
		f'Relais du Vieux Pont · Facile</div></div>'
	)


# Dessine la barre de touches du bas commune aux trois maquettes.
def _pied(aide: str) -> str:
	return (                                                                 # Bandeau bas discret avec les touches et la récompense.
		f'<div style="display:flex;justify-content:space-between;align-items:center;'
		f'font-size:12px;color:{TEXTE_PALE};padding-top:6px;border-top:1px solid {BORD}">'
		f'<span>{aide}</span>'
		f'<span style="color:{OR}">Récompense : Soupe de Bertille (ou Ragoût de Jin)</span></div>'
	)


# Dessine un petit bloc flamme A ou B réutilisé dans les maquettes.
def _badge_flamme(titre: str, icone: str, couleur: str, actif: bool) -> str:
	bg = CASE_VIVE if actif else CASE                                        # Fond plus lumineux sur la flamme choisie.
	bd = couleur if actif else BORD                                          # Bord coloré sur la flamme active.
	return (                                                                 # Pastille compacte montrant l'allure de flamme.
		f'<div style="display:flex;align-items:center;gap:6px;padding:5px 9px;'
		f'background:{bg};border:1px solid {bd};border-radius:6px">'
		f'{_img(icone, 22)}'
		f'<span style="font-size:12px;font-weight:700;color:{couleur if actif else TEXTE_PALE}">'
		f'{titre}</span></div>'
	)


# Dessine la proposition A : bandeau de rythme horizontal en bas et cuisine au centre.
def _maquette_a() -> str:
	scene = (                                                                # Zone centrale avec Taro, le héros, les ingrédients et flammes.
		f'<div style="flex:1;display:grid;grid-template-columns:1fr 1.2fr 1fr;gap:12px;align-items:center">'
		f'<div style="background:{CASE};border:1px solid {BORD};border-radius:8px;padding:10px;'
		f'display:flex;flex-direction:column;align-items:center;gap:6px">'
		f'{_img("taro", 72)}'
		f'<b style="font-size:13px;color:{OR}">Taro</b>'
		f'<div style="font-size:12px;color:{TEXTE};background:{NOIR};border:1px solid {BORD_OR};'
		f'border-radius:6px;padding:5px 8px;text-align:center">« Coupe net ! Puis le sel ! »</div></div>'
		f'<div style="background:{CASE};border:2px solid {BORD_OR};border-radius:8px;padding:12px;'
		f'display:flex;flex-direction:column;align-items:center;gap:8px">'
		f'<div style="display:flex;align-items:center;gap:10px">'
		f'{_img("heros", 64)}{_img("W_Dagger001", 34)}{_img("I_C_Carrot", 34)}{_img("I_C_GreenPepper", 34)}</div>'
		f'<div style="font-size:12px;color:{TEXTE_PALE}">Étape 1/3 · Couper les légumes au tempo</div>'
		f'<div style="width:100%;display:flex;align-items:center;gap:8px">'
		f'<span style="font-size:11px;color:{TEXTE_PALE}">Marmite</span>'
		f'<div style="flex:1;height:10px;background:{NOIR};border:1px solid {BORD};border-radius:5px;overflow:hidden">'
		f'<div style="width:58%;height:100%;background:linear-gradient(90deg,{VERT},{ORANGE})"></div></div>'
		f'<span style="font-size:11px;color:{VERT}">Stable</span></div></div>'
		f'<div style="background:{CASE};border:1px solid {BORD};border-radius:8px;padding:10px;'
		f'display:flex;flex-direction:column;gap:6px">'
		f'<div style="font-size:12px;font-weight:700;color:{OR}">Flammes A / B</div>'
		f'{_badge_flamme("Flamme A · Douce", "S_Fire01", VERT, True)}'
		f'{_badge_flamme("Flamme B · Vive", "S_Fire03", ORANGE, False)}</div></div>'
	)
	piste = (                                                                # Bandeau de rythme horizontal en bas de l'écran.
		f'<div style="background:{CASE};border:2px solid {BORD_OR};border-radius:8px;padding:8px 12px;'
		f'display:flex;align-items:center;gap:10px">'
		f'<span style="font-size:12px;font-weight:700;color:{OR};white-space:nowrap">Tempo</span>'
		f'<div style="flex:1;height:44px;background:{NOIR};border:1px solid {BORD};border-radius:6px;'
		f'position:relative;display:flex;align-items:center;justify-content:space-around;padding:0 16px">'
		f'<div style="width:46px;height:46px;border:2px solid {OR};border-radius:6px;background:{CASE_VIVE};'
		f'display:flex;align-items:center;justify-content:center">{_img("I_C_Carrot", 28)}</div>'
		f'{_img("I_C_GreenPepper", 28)}{_img("P_White01", 28)}{_img("I_Leaf", 28)}{_img("I_Water", 28)}'
		f'</div><span style="font-size:12px;color:{VERT};font-weight:700">Combo x4</span></div>'
	)
	fenetre = (                                                              # Fenêtre principale centrée aux couleurs du jeu.
		f'<div style="position:absolute;left:38px;right:38px;top:24px;bottom:24px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:14px 16px;'
		f'display:flex;flex-direction:column;gap:10px">'
		f'{_entete("A : Bandeau rythme en bas")}'
		f'{scene}{piste}'
		f'{_pied("Espace : couper / sel · Flèches : remuer · Tab : flamme A/B")}</div>'
	)
	return _decor(fenetre)                                                   # Renvoie la scène A complète.


# Dessine la proposition B : fiche recette + flammes à gauche, piste verticale à droite.
def _maquette_b() -> str:
	etapes = "".join(                                                        # Liste des 3 étapes de la recette et des ingrédients.
		f'<div style="display:flex;align-items:center;gap:8px;padding:6px 8px;border-radius:6px;'
		f'background:{CASE_VIVE if i == 1 else CASE};border:1px solid {OR if i == 1 else BORD}">'
		f'{_img(ic, 26)}'
		f'<div style="min-width:0;flex:1">'
		f'<div style="font-size:12px;font-weight:700;color:{OR if i == 1 else TEXTE}">{titre}</div>'
		f'<div style="font-size:11px;color:{TEXTE_PALE}">{desc}</div></div></div>'
		for i, (_, ic, titre, desc) in enumerate(INGREDIENTS)
	)
	gauche = (                                                               # Colonne gauche : Taro, étapes et choix des flammes A / B.
		f'<div style="display:flex;flex-direction:column;gap:8px;justify-content:space-between">'
		f'<div style="display:flex;align-items:center;gap:10px;background:{CASE};border:1px solid {BORD};'
		f'border-radius:6px;padding:8px">'
		f'{_img("taro", 48)}{_img("jin", 48)}'
		f'<div style="font-size:12px;color:{TEXTE_PALE};line-height:1.35">'
		f'<b style="color:{TEXTE}">Cuisine de Bertille</b><br>'
		f'Si Jin est là : bonus Ragoût ultra-épicé !</div></div>'
		f'<div style="display:flex;flex-direction:column;gap:5px">{etapes}</div>'
		f'<div style="display:grid;grid-template-columns:1fr 1fr;gap:6px">'
		f'{_badge_flamme("Flamme A · Douce", "S_Fire01", VERT, False)}'
		f'{_badge_flamme("Flamme B · Vive", "S_Fire03", ORANGE, True)}</div></div>'
	)
	notes = "".join(                                                         # Notes qui descendent dans la piste verticale de droite.
		f'<div style="display:flex;align-items:center;justify-content:space-between;padding:7px 10px;'
		f'border-radius:6px;background:{CASE_VIVE if actif else NOIR};'
		f'border:2px solid {OR if actif else BORD}">'
		f'<div style="display:flex;align-items:center;gap:8px">{_img(ic, 28)}'
		f'<span style="font-size:13px;font-weight:700;color:{OR if actif else TEXTE}">{mot}</span></div>'
		f'<span style="font-size:11px;color:{coul}">{touche}</span></div>'
		for ic, mot, touche, coul, actif in (
			("I_Leaf", "Remuer doucement", "← →", TEXTE_PALE, False),
			("P_White01", "AJOUTER LE SEL !", "Espace", OR, True),
			("I_C_GreenPepper", "Couper poivron", "Espace", VERT, False),
			("I_C_Carrot", "Couper carotte", "Réussi !", VERT, False),
		)
	)
	droite = (                                                               # Colonne droite : piste de rythme verticale + jauge feu.
		f'<div style="background:{CASE};border:2px solid {ORANGE};border-radius:8px;padding:10px;'
		f'display:flex;flex-direction:column;justify-content:space-between;gap:8px">'
		f'<div style="display:flex;justify-content:space-between;align-items:center">'
		f'<b style="font-size:13px;color:{ORANGE}">Piste de rythme</b>'
		f'<span style="font-size:12px;color:{VERT}">Score : 420 pts</span></div>'
		f'<div style="display:flex;flex-direction:column;gap:6px">{notes}</div>'
		f'<div style="display:flex;align-items:center;gap:8px;font-size:12px;color:{ORANGE}">'
		f'{_img("S_Fire03", 20)}<span>Chaleur Flamme B : attention au débordement</span></div></div>'
	)
	fenetre = (                                                              # Fenêtre centrée en deux colonnes.
		f'<div style="position:absolute;left:38px;right:38px;top:24px;bottom:24px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:14px 16px;'
		f'display:flex;flex-direction:column;gap:10px">'
		f'{_entete("B : Deux colonnes (recette + piste)")}'
		f'<div style="display:grid;grid-template-columns:1.1fr 1fr;gap:12px;flex:1;min-height:0">'
		f'{gauche}{droite}</div>'
		f'{_pied("Espace : action au tempo · ← → : remuer · Tab : changer flamme")}</div>'
	)
	return _decor(fenetre)                                                   # Renvoie la scène B complète.


# Dessine la proposition C : grande marmite centrale façon arcade avec bulle de Taro.
def _maquette_c() -> str:
	barre_ingredients = "".join(                                             # Barre d'ingrédients alignés en bas façon Minecraft.
		f'<div style="width:60px;height:56px;background:{CASE_VIVE if i == 2 else CASE};'
		f'border:2px solid {OR if i == 2 else BORD};border-radius:6px;display:flex;flex-direction:column;'
		f'align-items:center;justify-content:center;gap:2px">'
		f'{_img(ic, 28)}'
		f'<span style="font-size:10px;color:{OR if i == 2 else TEXTE_PALE}">{nom}</span></div>'
		for i, (nom, ic, _, _) in enumerate(INGREDIENTS)
	)
	centre = (                                                               # Grande zone centrale : Taro annonce le sel autour du feu.
		f'<div style="flex:1;display:flex;align-items:center;justify-content:center;gap:18px">'
		f'<div style="display:flex;flex-direction:column;align-items:center;gap:6px">'
		f'{_img("taro", 88)}'
		f'<div style="background:{CASE_VIVE};border:2px solid {OR};border-radius:8px;padding:6px 10px;'
		f'font-size:13px;font-weight:700;color:{OR}">« DU SEL ! »</div></div>'
		f'<div style="width:360px;background:{CASE};border:2px solid {ORANGE};border-radius:10px;padding:14px 18px;'
		f'display:flex;flex-direction:column;align-items:center;gap:10px">'
		f'<div style="display:flex;align-items:center;gap:12px">'
		f'{_img("S_Fire01", 32)}{_img("I_Water", 44)}{_img("P_White01", 44)}{_img("S_Fire03", 32)}</div>'
		f'<div style="font-size:14px;font-weight:700;color:{TEXTE}">Étape 2 : Ajouter le sel dans la marmite</div>'
		f'<div style="width:100%;height:14px;background:{NOIR};border:1px solid {BORD_OR};border-radius:7px;'
		f'position:relative;overflow:hidden">'
		f'<div style="position:absolute;left:42%;width:16%;top:0;bottom:0;background:{VERT}"></div>'
		f'<div style="position:absolute;left:49%;width:4px;top:0;bottom:0;background:{OR}"></div></div>'
		f'<div style="display:flex;gap:10px">'
		f'{_badge_flamme("Flamme A", "S_Fire01", VERT, True)}'
		f'{_badge_flamme("Flamme B", "S_Fire03", ORANGE, False)}</div></div>'
		f'<div style="display:flex;flex-direction:column;align-items:center;gap:6px">'
		f'{_img("heros", 88)}'
		f'<span style="font-size:12px;color:{VERT};font-weight:700">Au tempo !</span></div></div>'
	)
	fenetre = (                                                              # Fenêtre centrée style arcade avec barre d'ingrédients.
		f'<div style="position:absolute;left:38px;right:38px;top:24px;bottom:24px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:14px 16px;'
		f'display:flex;flex-direction:column;gap:10px">'
		f'{_entete("C : Grande marmite centrale (arcade)")}'
		f'{centre}'
		f'<div style="display:flex;justify-content:center;gap:8px">{barre_ingredients}</div>'
		f'{_pied("Espace : taper dans la zone verte · Tab : Flamme A/B")}</div>'
	)
	return _decor(fenetre)                                                   # Renvoie la scène C complète.


# Construit l'encadré récapitulatif fidèle à la bible sous chaque maquette.
def _fiche_bible_html(ouvert: bool = False) -> str:
	cartes_ing = "".join(                                                    # Cartes des ingrédients et étapes du mini-jeu.
		f'<div style="background:{CASE};border:1px solid {BORD};border-radius:8px;padding:9px;'
		f'display:flex;align-items:center;gap:10px">'
		f'{_img(ic, 34)}'
		f'<div><div style="font-size:13px;font-weight:700;color:{TEXTE}">{html.escape(nom)}</div>'
		f'<div style="font-size:11px;color:{OR}">{html.escape(etape)}</div>'
		f'<div style="font-size:12px;color:{TEXTE_PALE}">{html.escape(desc)}</div></div></div>'
		for nom, ic, etape, desc in INGREDIENTS
	)
	cartes_flammes = "".join(                                                # Cartes des flammes A et B.
		f'<div style="background:{CASE};border:1px solid {coul};border-radius:8px;padding:9px;'
		f'display:flex;align-items:center;gap:10px">'
		f'{_img(ic, 34)}'
		f'<div><div style="font-size:13px;font-weight:700;color:{coul}">{html.escape(titre)}</div>'
		f'<div style="font-size:12px;color:{TEXTE_PALE}">{html.escape(desc)}</div></div></div>'
		for titre, ic, coul, desc in FLAMMES_AB
	)
	etat = " open" if ouvert else ""                                         # Ouvre d'office sur la proposition A.
	return (                                                                 # Bloc dépliable rappelant la bible et les récompenses.
		f'<details{etat} style="margin-top:12px;background:{NOIR};border:1px solid {BORD_OR};'
		f'border-radius:8px;padding:10px 14px">'
		f'<summary style="cursor:pointer;font-size:14px;font-weight:700;color:{OR}">'
		f'Détails de la bible : Les fourneaux de Taro « Poêle-Chaude » (proposé par Claude)</summary>'
		f'<p style="margin:8px 0;font-size:13px;color:{TEXTE_PALE};line-height:1.45">'
		f'<b style="color:{TEXTE}">Lieu :</b> Relais du Vieux Pont (cuisine vivante de Bertille, décorée de plantes, herbes et marmites). · '
		f'<b style="color:{TEXTE}">Difficulté :</b> Facile. · '
		f'<b style="color:{TEXTE}">Récompense :</b> 1 Soupe « un bol de plus » de Bertille gratuite '
		f'(ou 1 Ragoût ultra-épicé de Jin si Jin est dans l\'équipe) + affinité avec le Relais.</p>'
		f'<div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(220px,1fr));gap:8px;margin-top:8px">'
		f'{cartes_ing}{cartes_flammes}</div></details>'
	)


# Assemble la maquette 960 x 540 puis la fiche bible en dessous.
def _vue_complete(maquette: str, ouvert: bool = False) -> str:
	cadre = f'<div class="cadre"><div class="echelle">{maquette}</div></div>'   # Réduit l'écran 960 x 540 à la page.
	return cadre + _fiche_bible_html(ouvert=ouvert)                          # Ajoute le récapitulatif juste en dessous.


# Renvoie la page « Mini-jeu : Les fourneaux de Taro » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C.
		"id": "minijeu_fourneaux_taro",                                      # Clé unique de la page dans le site des choix.
		"nom": "Mini-jeu : Les fourneaux de Taro",                           # Nom court dans la liste du site.
		"titre": "Mini-jeu : Les fourneaux de Taro (proposé par Claude)",    # Grand titre avec mention explicite.
		"intro": (                                                           # Explication claire du mini-jeu et du choix A/B/C.
			"Mini-jeu de rythme proposé par Claude dans la bible (Relais du Vieux Pont, cuisine de Bertille) : "
			"1) couper les légumes au tempo, 2) ajouter le sel quand Taro l'annonce, "
			"3) remuer la marmite sans la faire déborder, avec deux allures de flammes (A douce, B vive). "
			"Tu peux choisir A, B ou C — ou les mélanger."
		),
		"choisir": [                                                         # Les trois propositions d'interface de cuisine.
			p(
				"A",
				"Bandeau rythme en bas",
				"Ce qui est bien : on voit bien Taro, le héros, la marmite et les deux flammes A/B au centre. "
				"Ce qui est moins bien : les touches défilent sur une seule petite ligne en bas.",
				_vue_complete(_maquette_a(), ouvert=True),
			),
			p(
				"B",
				"Deux colonnes (recette + piste)",
				"Ce qui est bien : les 3 étapes et les flammes A/B restent lisibles à gauche pendant qu'on joue à droite. "
				"Ce qui est moins bien : fenêtre plus chargée.",
				_vue_complete(_maquette_b()),
			),
			p(
				"C",
				"Grande marmite centrale (arcade)",
				"Ce qui est bien : très lisible, Taro crie « DU SEL ! » et la barre de tempo est grosse au milieu. "
				"Ce qui est moins bien : on voit moins le détail des étapes suivantes.",
				_vue_complete(_maquette_c()),
			),
		],
	}]
