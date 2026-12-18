# choix_minijeu_course_ruelles_1812.py : maquettes du 18/12 pour « Mini-jeu : La Course des Ruelles » (propositions A, B, C).

import glob                                                                  # Pour trouver les calques LPC du héros et de Riku.
import html                                                                  # Pour protéger les textes affichés dans les blocs HTML.
from PIL import Image                                                        # Pour assembler les sprites et découper les décors du jeu.
import fabriquer_choix as f                                                  # Couleurs, chemins et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "minijeu_course_ruelles"                           # Dossier cible des images copiées pour cette page.

NOIR = "#120f1a"                                                             # Fond opaque des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.93)"                                              # Fond sombre semi-transparent pour lire le HUD sur la rue.
VOILE = "rgba(12, 10, 18, 0.28)"                                             # Voile léger pour garder la rue large et les plantes visibles.
BORD_OR = "#dab867"                                                          # Bord doré des fenêtres principales (StyleMenu.BORD_OR).
OR = "#f2cc73"                                                               # Or vif des titres, boutons A/B et repères.
CASE = "#1c1726"                                                             # Fond d'une pastille ou d'une touche (StyleMenu.CASE).
BORD = "#3d3350"                                                             # Bord discret d'une pastille (StyleMenu.BORD).
TEXTE = "#ebe6d9"                                                            # Texte clair principal (StyleMenu.TEXTE).
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des légendes (StyleMenu.TEXTE_PALE).
VERT = "#9ee88c"                                                             # Vert de la jauge d'endurance et des plantes de rue.
BLEU_EAU = "#5299f2"                                                         # Bleu pour repérer les flaques d'eau à esquiver.
ORANGE = "#f0a44b"                                                           # Orange pour les caisses de livraison et le sprint.
VIOLET_CLAUDE = "#d896ff"                                                    # Violet doux pour marquer « proposé par Claude ».

ICONES_UTILES = (                                                            # Vraies icônes RPG du jeu utilisées sur cette page.
	"I_GoldCoin",                                                            # 25 pièces d'or de récompense.
	"P_Orange01",                                                            # 1 Fiole de courage liquide de récompense.
	"A_Shoes03",                                                             # Bottes de course pour illustrer le défi de vitesse.
	"S_Water01",                                                             # Éclaboussure pour les flaques d'eau à esquiver.
	"S_Wind01",                                                              # Souffle de vitesse pour le sprint (touche B).
)


# Assemble un sprite LPC depuis un dossier de calques et enregistre une pose nette.
def _assembler_lpc(dossier_calques, rangee: int, sortie, taille: int) -> None:
	calques = sorted(glob.glob(str(dossier_calques / "*.png")))              # Liste triée des calques PNG du personnage.
	if not calques:                                                          # Quitte proprement si le dossier est vide ou absent.
		return                                                               # Évite une erreur si un pack manque.
	img = Image.open(calques[0]).convert("RGBA")                             # Ouvre le premier calque (corps de base).
	for c in calques[1:]:                                                    # Superpose chaque calque suivant (habits, cheveux, ombre).
		img.alpha_composite(Image.open(c).convert("RGBA"))                   # Colle le calque par-dessus le précédent.
	y0 = min(rangee * 64, max(0, img.height - 64))                           # Calcule la rangée demandée sans dépasser la planche.
	pose = img.crop((0, y0, 64, y0 + 64)).resize((taille, taille), Image.NEAREST)   # Découpe la première pose en pixel art net.
	pose.save(sortie)                                                        # Enregistre le sprite PNG dans le dossier du site.


# Découpe une zone d'une vraie planche LPC et l'enregistre sans flou.
def _decoupe_lpc(source, boite: tuple, sortie, taille: tuple) -> None:
	if not source.exists():                                                  # Vérifie que la planche source existe bien.
		return                                                               # Évite un arrêt si une planche est absente.
	img = Image.open(source).convert("RGBA")                                 # Ouvre l'image source avec transparence.
	x0, y0, x1, y1 = boite                                                   # Récupère les coordonnées de découpe.
	zone = img.crop((min(x0, img.width - 1), min(y0, img.height - 1),        # Borne la découpe aux dimensions réelles de l'image.
		min(x1, img.width), min(y1, img.height)))
	zone.resize(taille, Image.NEAREST).save(sortie)                          # Redimensionne au plus proche voisin et sauvegarde.


# Copie et découpe les vraies images du jeu vers outils/choix_site/images/minijeu_course_ruelles/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	_decoupe_lpc(                                                            # Fond de vraie cité LPC (rues pavées, maisons et plantes).
		f.LPC / "batiments" / "ville_exterieur" / "LPC_city_outside_1" / "LPC_city_outside" / "preview1.png",
		(0, 0, 480, 270), DOSSIER_DEST / "fond_cite.png", (960, 540),
	)
	_decoupe_lpc(                                                            # Décors de rue médiévale (plantes, pots, caisses, enseignes).
		f.LPC / "ville" / "decorations_village" / "decorations-medieval.png",
		(0, 0, 128, 128), DOSSIER_DEST / "decor_rue.png", (96, 96),
	)
	_decoupe_lpc(                                                            # Tonneaux et caisses de livraison issus des tuiles LPC.
		f.LPC / "donjons" / "base_assets_lpc" / "tiles" / "barrel.png",
		(0, 0, 64, 64), DOSSIER_DEST / "tonneaux_caisses.png", (64, 64),
	)
	flaque_src = f.RACINE / "captures" / "eau" / "eau_00s.png"               # Capture réelle d'eau du moteur pour représenter une flaque.
	if flaque_src.exists():                                                  # Vérifie l'existence de la capture d'eau.
		Image.open(flaque_src).convert("RGBA").crop((80, 80, 200, 150)).resize(   # Découpe un morceau d'eau du jeu.
			(110, 64), Image.NEAREST).save(DOSSIER_DEST / "flaque_eau.png")  # Enregistre la flaque nette.
	_assembler_lpc(                                                          # Sprite réel du héros en train de courir vers la droite.
		f.LPC / "personnages" / "hero1" / "standard" / "run", 3, DOSSIER_DEST / "heros_court.png", 112,
	)
	_assembler_lpc(                                                          # Sprite réel du héros en train de sauter par-dessus une caisse.
		f.LPC / "personnages" / "hero1" / "standard" / "jump", 3, DOSSIER_DEST / "heros_saute.png", 112,
	)
	_assembler_lpc(                                                          # Sprite réel pour Riku « le Caillou » (base PNJ bram).
		f.LPC / "personnages" / "pnj" / "bram" / "standard" / "walk", 2, DOSSIER_DEST / "riku_caillou.png", 96,
	)
	for nom in ICONES_UTILES:                                                # Copie chaque icône RPG utile depuis le pack du jeu.
		src = f.ICONES_JEU / f"{nom}.png"                                    # Chemin source dans assets/graphismes/lpc/objets/icones/rpg/.
		if src.exists():                                                     # Vérifie que le fichier existe avant de copier.
			(DOSSIER_DEST / f"{nom}.png").write_bytes(src.read_bytes())      # Copie l'icône vers images/minijeu_course_ruelles/.


# Renvoie une balise image pixelisée depuis images/minijeu_course_ruelles/.
def _img(fichier: str, taille: int = 32, extra: str = "") -> str:
	return (                                                                 # Image rendue sans flou pour préserver le pixel art.
		f'<img src="images/minijeu_course_ruelles/{fichier}" alt="" '
		f'style="width:{taille}px;height:{taille}px;image-rendering:pixelated;flex-shrink:0;{extra}">'
	)


# Renvoie une icône RPG copiée dans images/minijeu_course_ruelles/.
def _icone(nom: str, taille: int = 24) -> str:
	return _img(f"{nom}.png", taille)                                        # Raccourci vers le fichier PNG de l'icône.


# Renvoie l'étiquette discrète rappelant l'origine bible (« proposé par Claude »).
def _badge_claude() -> str:
	return (                                                                 # Rappel demandé par Issouf sur tout élément proposé par Claude.
		f'<span style="padding:2px 8px;border-radius:4px;background:{CASE};'
		f'border:1px solid {VIOLET_CLAUDE};font-size:11px;color:{VIOLET_CLAUDE};font-weight:700">'
		f'proposé par Claude · Moyenne</span>'
	)


# Dessine le bloc directionnel (flèches) + touches A et B pour la maquette.
def _touches_ab(compact: bool = False) -> str:
	pad = "4px 8px" if compact else "6px 11px"                               # Adapte la taille des touches selon l'espace du HUD.
	return (                                                                 # Flèches d'esquive et boutons d'action A / B bien visibles.
		f'<div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap">'
		f'<span style="padding:{pad};border-radius:5px;background:{CASE};border:1px solid {BORD};'
		f'font-size:12px;color:{TEXTE}"><b>← ↑ ↓ →</b> Esquiver</span>'
		f'<span style="padding:{pad};border-radius:5px;background:{CASE};border:1px solid {OR};'
		f'font-size:12px;color:{OR}"><b>A</b> Sauter</span>'
		f'<span style="padding:{pad};border-radius:5px;background:{CASE};border:1px solid {ORANGE};'
		f'font-size:12px;color:{ORANGE}"><b>B</b> Sprinter</span></div>'
	)


# Dessine le décor commun de la large rue d'Hautegarde : plantes, caisses, flaques, héros et Riku.
def _scene_course(heros_en_saut: bool = False, x_heros: int = 235, y_heros: int = 250, decale_droite: int = 0) -> str:
	fond_img = (                                                             # Vraie planche de cité LPC étirée dans l'écran 960 x 540.
		'<img src="images/minijeu_course_ruelles/fond_cite.png" alt="Rue large de Hautegarde" '
		'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;image-rendering:pixelated">'
	)
	voile = f'<div style="position:absolute;inset:0;background:{VOILE}"></div>'   # Assombrit légèrement le fond pour lire le HUD.
	bande_rue = (                                                            # Couloir pavé large matérialisant la piste du Bas quartier à la Guilde.
		f'<div style="position:absolute;left:0;right:{decale_droite}px;top:248px;height:158px;'
		f'background:rgba(46,40,56,0.52);border-top:2px dashed rgba(242,204,115,0.45);'
		f'border-bottom:2px dashed rgba(242,204,115,0.45)"></div>'
	)
	decors = (                                                               # Plantes et décors de rue pour ne jamais laisser la carte vide.
		f'<div style="position:absolute;left:26px;top:178px">{_img("decor_rue.png", 76)}</div>'
		f'<div style="position:absolute;left:495px;top:176px">{_img("decor_rue.png", 76)}</div>'
	)
	flaque = (                                                               # Flaque d'eau réelle à esquiver avec les flèches.
		f'<div style="position:absolute;left:{380 - decale_droite // 3}px;top:338px;'
		f'display:flex;flex-direction:column;align-items:center">'
		f'<img src="images/minijeu_course_ruelles/flaque_eau.png" alt="Flaque d\'eau" '
		f'style="width:94px;height:50px;border-radius:50%;border:2px solid {BLEU_EAU};'
		f'object-fit:cover;image-rendering:pixelated">'
		f'<span style="margin-top:2px;padding:1px 6px;border-radius:4px;background:{NOIR};'
		f'font-size:10px;color:{BLEU_EAU};font-weight:700">Flaque (← ↑ ↓)</span></div>'
	)
	caisse = (                                                               # Caisses et tonneaux de livraison à sauter avec A.
		f'<div style="position:absolute;left:{515 - decale_droite // 2}px;top:262px;'
		f'display:flex;flex-direction:column;align-items:center">'
		f'{_img("tonneaux_caisses.png", 64)}'
		f'<span style="margin-top:2px;padding:1px 6px;border-radius:4px;background:{NOIR};'
		f'font-size:10px;color:{ORANGE};font-weight:700">Caisses (A : sauter)</span></div>'
	)
	riku = (                                                                 # Riku « le Caillou » au bord de la rue avec sa réplique.
		f'<div style="position:absolute;left:92px;top:206px;display:flex;flex-direction:column;align-items:center">'
		f'<div style="padding:2px 7px;border-radius:6px;background:{FOND};border:1px solid {BORD_OR};'
		f'font-size:10px;color:{OR};white-space:nowrap;margin-bottom:2px">Riku : « Allez, plus vite ! »</div>'
		f'{_img("riku_caillou.png", 86)}</div>'
	)
	sprite_heros = "heros_saute.png" if heros_en_saut else "heros_court.png"   # Choisit la pose course ou saut du héros.
	heros = (                                                                # Sprite réel du héros en pleine course dans la ruelle.
		f'<div style="position:absolute;left:{x_heros}px;top:{y_heros}px">'
		f'{_img(sprite_heros, 108)}</div>'
	)
	return fond_img + voile + bande_rue + decors + flaque + caisse + riku + heros   # Superpose tous les éléments de la scène.


# Enveloppe la scène 960 x 540 dans le cadre du site sans voile parasite.
def _ecran_rue(contenu: str) -> str:
	return f.ecran(contenu, NOIR, voile=False)                               # Utilise le gabarit commun 960 x 540.


# Dessine la proposition A : bandeau chrono en haut + jauge d'endurance sous le héros.
def _maquette_a() -> str:
	entete = (                                                               # Cartel en haut à gauche avec le nom et le badge Claude.
		f'<div style="position:absolute;left:18px;top:16px;background:{FOND};border:2px solid {BORD_OR};'
		f'border-radius:8px;padding:8px 12px;display:flex;align-items:center;gap:10px">'
		f'{_icone("A_Shoes03", 24)}<b style="font-size:15px;color:{OR}">La Course des Ruelles</b>'
		f'{_badge_claude()}</div>'
	)
	chrono = (                                                               # Chronomètre net en haut à droite + rappel des quartiers.
		f'<div style="position:absolute;right:18px;top:16px;background:{FOND};border:2px solid {BORD_OR};'
		f'border-radius:8px;padding:8px 14px;text-align:right">'
		f'<div style="font-size:11px;color:{TEXTE_PALE}">Hautegarde · Bas quartier → Guilde</div>'
		f'<div style="font-size:20px;font-weight:700;color:{OR}">00:18.4 <span style="font-size:12px;color:{TEXTE_PALE}">/ 00:35.0</span></div></div>'
	)
	endurance = (                                                            # Jauge d'endurance placée juste sous le héros pour ne pas quitter la piste des yeux.
		f'<div style="position:absolute;left:220px;top:372px;width:136px;background:{FOND};'
		f'border:1px solid {BORD_OR};border-radius:6px;padding:4px 7px">'
		f'<div style="display:flex;justify-content:space-between;font-size:10px;color:{VERT};font-weight:700;margin-bottom:2px">'
		f'<span>Endurance</span><span>72%</span></div>'
		f'<div style="height:8px;background:{NOIR};border-radius:4px;overflow:hidden;border:1px solid {BORD}">'
		f'<div style="width:72%;height:100%;background:{VERT}"></div></div></div>'
	)
	pied = (                                                                 # Barre du bas : flèches + A/B à gauche, récompenses à droite.
		f'<div style="position:absolute;left:18px;right:18px;bottom:16px;background:{FOND};'
		f'border:2px solid {BORD_OR};border-radius:8px;padding:8px 12px;display:flex;'
		f'justify-content:space-between;align-items:center;gap:12px">'
		f'{_touches_ab(compact=True)}'
		f'<div style="display:flex;align-items:center;gap:10px;font-size:12px;color:{TEXTE}">'
		f'<span style="display:inline-flex;align-items:center;gap:4px">{_icone("I_GoldCoin", 20)}25 pièces</span>'
		f'<span style="display:inline-flex;align-items:center;gap:4px">{_icone("P_Orange01", 20)}Fiole de courage</span></div></div>'
	)
	return _ecran_rue(_scene_course(heros_en_saut=False) + entete + chrono + endurance + pied)


# Dessine la proposition B : barre de parcours Hautegarde en haut + grandes touches A / B en bas.
def _maquette_b() -> str:
	barre_haut = (                                                           # Bandeau complet montrant les 2-3 cartes (quartiers) et le chrono.
		f'<div style="position:absolute;left:16px;right:16px;top:14px;background:{FOND};'
		f'border:2px solid {BORD_OR};border-radius:8px;padding:8px 14px;display:flex;'
		f'justify-content:space-between;align-items:center;gap:14px">'
		f'<div style="display:flex;align-items:center;gap:8px">'
		f'<b style="font-size:14px;color:{OR}">La Course des Ruelles</b>{_badge_claude()}</div>'
		f'<div style="flex:1;display:flex;align-items:center;gap:6px;font-size:11px;color:{TEXTE_PALE}">'
		f'<span style="color:{VERT};font-weight:700">Bas quartier</span>'
		f'<div style="flex:1;height:8px;background:{NOIR};border-radius:4px;border:1px solid {BORD};position:relative">'
		f'<div style="width:54%;height:100%;background:{OR};border-radius:4px"></div></div>'
		f'<span style="color:{OR};font-weight:700">Guilde</span></div>'
		f'<div style="font-size:18px;font-weight:700;color:{OR}">00:18.4</div></div>'
	)
	endurance_haut = (                                                       # Jauge d'endurance fixe sous le bandeau à gauche.
		f'<div style="position:absolute;left:16px;top:68px;width:230px;background:{FOND};'
		f'border:1px solid {BORD};border-radius:8px;padding:7px 10px">'
		f'<div style="display:flex;justify-content:space-between;font-size:11px;color:{TEXTE};margin-bottom:4px">'
		f'<b>Endurance (B : sprint)</b><span style="color:{VERT}">72%</span></div>'
		f'<div style="height:10px;background:{NOIR};border-radius:5px;overflow:hidden;border:1px solid {BORD}">'
		f'<div style="width:72%;height:100%;background:{VERT}"></div></div></div>'
	)
	pad_arcade = (                                                           # Gros bloc flèches + touches A et B bien lisible en bas à droite.
		f'<div style="position:absolute;right:16px;bottom:14px;background:{FOND};border:2px solid {BORD_OR};'
		f'border-radius:8px;padding:10px 14px;display:flex;align-items:center;gap:14px">'
		f'{_touches_ab(compact=False)}</div>'
	)
	info_decor = (                                                           # Rappel discret de la rue large et garnie en bas à gauche.
		f'<div style="position:absolute;left:16px;bottom:14px;background:{FOND};border:1px solid {BORD};'
		f'border-radius:8px;padding:8px 12px;font-size:12px;color:{TEXTE_PALE}">'
		f'Rues larges · Plantes & décors partout · <b style="color:{TEXTE}">Évite flaques et caisses</b></div>'
	)
	return _ecran_rue(_scene_course(heros_en_saut=True, x_heros=440, y_heros=215) + barre_haut + endurance_haut + pad_arcade + info_decor)


# Dessine la proposition C : panneau latéral complet à droite (chrono, endurance, flèches A B, récompenses).
def _maquette_c() -> str:
	panneau = (                                                              # Panneau droit regroupant toutes les infos du mini-jeu.
		f'<div style="position:absolute;right:14px;top:14px;bottom:14px;width:288px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:12px;'
		f'display:flex;flex-direction:column;justify-content:space-between;gap:8px">'
		f'<div><div style="font-size:15px;font-weight:700;color:{OR};margin-bottom:4px">La Course des Ruelles</div>'
		f'{_badge_claude()}'
		f'<div style="margin-top:8px;padding:8px;background:{CASE};border:1px solid {BORD};border-radius:6px;'
		f'display:flex;justify-content:space-between;align-items:center">'
		f'<span style="font-size:11px;color:{TEXTE_PALE}">Chronomètre</span>'
		f'<b style="font-size:18px;color:{OR}">00:18.4</b></div>'
		f'<div style="margin-top:6px;padding:8px;background:{CASE};border:1px solid {BORD};border-radius:6px">'
		f'<div style="display:flex;justify-content:space-between;font-size:11px;color:{VERT};margin-bottom:4px">'
		f'<b>Endurance</b><span>72%</span></div>'
		f'<div style="height:10px;background:{NOIR};border-radius:5px;overflow:hidden;border:1px solid {BORD}">'
		f'<div style="width:72%;height:100%;background:{VERT}"></div></div></div></div>'
		f'<div style="padding:8px;background:{CASE};border:1px solid {BORD};border-radius:6px">'
		f'<div style="font-size:11px;font-weight:700;color:{OR};margin-bottom:5px">Commandes (Flèches + A B)</div>'
		f'<div style="font-size:11px;color:{TEXTE};line-height:1.5">'
		f'<b>← ↑ ↓ →</b> : Esquiver les flaques<br>'
		f'<b style="color:{OR}">A</b> : Sauter les caisses<br>'
		f'<b style="color:{ORANGE}">B</b> : Sprinter (consomme l\'endurance)</div></div>'
		f'<div style="padding:8px;background:{CASE};border:1px solid {BORD};border-radius:6px">'
		f'<div style="font-size:11px;font-weight:700;color:{OR};margin-bottom:4px">Récompense (Riku)</div>'
		f'<div style="display:flex;align-items:center;gap:8px;font-size:11px;color:{TEXTE}">'
		f'{_icone("I_GoldCoin", 20)}<span>25 pièces</span>'
		f'{_icone("P_Orange01", 20)}<span>Fiole courage</span></div></div></div>'
	)
	bandeau_gauche = (                                                       # Petit repère sur la rue à gauche du panneau.
		f'<div style="position:absolute;left:16px;top:16px;background:{FOND};border:1px solid {BORD_OR};'
		f'border-radius:8px;padding:6px 12px;font-size:12px;color:{TEXTE}">'
		f'Hautegarde (2-3 cartes) · <b style="color:{OR}">Bas quartier → Entrée de la Guilde</b></div>'
	)
	return _ecran_rue(_scene_course(heros_en_saut=True, x_heros=290, y_heros=220, decale_droite=300) + bandeau_gauche + panneau)


# Renvoie la fiche fidèle à bible/ch1_secrets_minijeux.md et aux règles d'Issouf.
def _fiche_bible(ouvert: bool = False) -> str:
	etat = " open" if ouvert else ""                                         # Ouvre la fiche sur la proposition A par défaut.
	return (                                                                 # Bloc dépliable rappelant la bible et les règles d'Issouf.
		f'<details{etat} style="margin-top:12px;background:{NOIR};border:1px solid {BORD_OR};'
		f'border-radius:8px;padding:10px 14px">'
		f'<summary style="cursor:pointer;font-size:14px;font-weight:700;color:{OR}">'
		f'Détails de la bible · La Course des Ruelles (proposé par Claude)</summary>'
		f'<div style="margin-top:10px;font-size:13px;color:{TEXTE_PALE};line-height:1.45">'
		f'<p style="margin:0 0 6px"><b style="color:{TEXTE}">Lieu :</b> {html.escape("Hautegarde (du Bas quartier jusqu'à l'entrée de la Guilde).")}</p>'
		f'<p style="margin:0 0 6px"><b style="color:{TEXTE}">Comment on y joue :</b> '
		f'{html.escape("Riku « le Caillou » lance un défi de vitesse au héros. Il faut courir en gérant sa jauge d'endurance, esquiver les flaques d'eau et sauter par-dessus les caisses de livraison.")}</p>'
		f'<p style="margin:0 0 6px"><b style="color:{TEXTE}">Récompense :</b> '
		f'{html.escape("25 pièces, 1 Fiole de courage liquide et le respect très bruyant de Riku.")}</p>'
		f'<p style="margin:0 0 6px"><b style="color:{TEXTE}">Difficulté :</b> Moyenne.</p>'
		f'<p style="margin:0"><b style="color:{VERT}">Règles d\'Issouf respectées :</b> '
		f'Hautegarde découpée en 2 à 3 cartes (quartiers), rues larges pour courir et esquiver, '
		f'plantes et décor partout pour qu\'aucune carte ne paraisse vide.</p></div></details>'
	)


# Assemble l'écran 960 x 540 réduit et la fiche de la bible en dessous.
def _vue_complete(maquette: str, ouvert: bool = False) -> str:
	cadre = f'<div class="cadre"><div class="echelle">{maquette}</div></div>'   # Met l'écran à l'échelle de la page.
	return cadre + _fiche_bible(ouvert=ouvert)                               # Ajoute la fiche bible sous la maquette.


# Renvoie la page « Mini-jeu : La Course des Ruelles » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C mélangeables.
		"id": "minijeu_course_ruelles",                                      # Identifiant unique demandé pour le site des choix.
		"nom": "Mini-jeu : La Course des Ruelles",                           # Nom court affiché dans le menu du site.
		"titre": "Mini-jeu : La Course des Ruelles (proposé par Claude)",    # Grand titre précisant « proposé par Claude ».
		"intro": (                                                           # Explication claire pour Issouf et rappel des règles.
			"Maquettes du mini-jeu « La Course des Ruelles » (proposé par Claude dans la bible) : "
			"parcours d'obstacles à Hautegarde, du Bas quartier jusqu'à l'entrée de la Guilde, lancé par Riku « le Caillou ». "
			"Respecte tes règles : grande ville en 2 ou 3 cartes (quartiers), rues larges, et plantes + décor partout (jamais vide). "
			"Tu peux choisir A, B ou C, ou demander à mélanger (par exemple la barre de parcours de B avec l'endurance sous le héros de A)."
		),
		"choisir": [                                                         # Les trois propositions A, B, C avec légende courte.
			p(
				"A",
				"Chrono en haut + endurance sous le héros (vue dégagée)",
				"Ce qui est bien : la rue reste bien visible, on suit l'endurance sans quitter le héros des yeux. "
				"Ce qui est moins bien : pas de barre de progression entre les quartiers.",
				_vue_complete(_maquette_a(), ouvert=True),
			),
			p(
				"B",
				"Barre de parcours Hautegarde + grandes touches A B (style arcade)",
				"Ce qui est bien : on voit tout de suite l'avancée du Bas quartier à la Guilde et les touches flèches + A B. "
				"Ce qui est moins bien : l'interface prend un peu plus de place en haut et en bas.",
				_vue_complete(_maquette_b()),
			),
			p(
				"C",
				"Panneau latéral complet à droite (chrono, endurance, commandes, lots)",
				"Ce qui est bien : toutes les infos (chrono, endurance, A/B, 25 pièces, Fiole) sont rangées au même endroit. "
				"Ce qui est moins bien : le panneau droit couvre un tiers de la largeur de la rue.",
				_vue_complete(_maquette_c()),
			),
		],
	}]
