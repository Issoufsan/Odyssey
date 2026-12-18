# choix_minijeu_peche_pont_1812.py : maquettes du 18/12 pour « Mini-jeu : La Pêche au Vieux Pont » (propositions A, B, C).

import glob                                                                  # Pour trouver les calques du héros LPC.
import html                                                                  # Pour protéger les textes affichés dans les cartes HTML.
from PIL import Image                                                        # Pour assembler le sprite du héros en pixel art.
import fabriquer_choix as f                                                  # Couleurs, icônes et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "minijeu_peche_pont"                               # Dossier cible des images copiées pour cette page.
CAPTURE_FOND = f.RACINE / "captures" / "jour_champs_ponton.png"              # Vraie capture du ponton en bois au bord de l'eau.

NOIR = "#120f1a"                                                             # Fond opaque des fenêtres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.94)"                                              # Fond légèrement transparent (StyleMenu.FOND).
VOILE = "rgba(10, 7, 16, 0.35)"                                              # Voile léger pour garder le décor du ponton bien visible.
BORD_OR = "#dab867"                                                          # Bord doré d'une fenêtre (StyleMenu.BORD_OR).
OR = "#f2cc73"                                                               # Or vif des titres et du choix actif (StyleMenu.OR_VIF).
CASE = "#1c1726"                                                             # Fond d'une case ou d'un bouton (StyleMenu.CASE).
CASE_VIVE = "#251d33"                                                        # Fond d'une case sélectionnée (StyleMenu.CASE_VIVE).
BORD = "#3d3350"                                                             # Bord discret d'une case (StyleMenu.BORD).
TEXTE = "#ebe6d9"                                                            # Texte principal (StyleMenu.TEXTE).
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire (StyleMenu.TEXTE_PALE).
VERT = "#9ee88c"                                                             # Vert de la zone idéale sur la jauge de tension.
ROUGE = "#e05a5a"                                                            # Rouge de surcharge quand la ligne risque de casser.
BLEU_EAU = "#5299f2"                                                         # Bleu clair pour les repères d'eau et du flotteur.
VIOLET = "#b06ce8"                                                           # Violet pour la rareté de la Gemme brute du Val d'Aube.

ICONES_UTILES = (                                                            # Vraies icônes RPG du jeu utilisées sur cette page.
	"I_C_RawFish",                                                           # Poisson frais pêché (à offrir à « Rang-E » ou à Taro).
	"I_C_Fish",                                                              # Variante de poisson pour illustrer le panier.
	"A_Shoes01",                                                             # Vieille botte remontée parfois au bout de la ligne.
	"I_Amethist",                                                            # Gemme brute du Val d'Aube (prise rare).
	"S_Water01",                                                             # Éclaboussure d'eau pour le « plouf ! » du flotteur.
	"I_GoldCoin",                                                            # Pièce dorée de repère visuel.
)

PRISES = (                                                                   # Les 3 prises prévues par la bible (ch1_secrets_minijeux.md).
	("Poissons frais", "I_C_RawFish", "Fréquent", VERT, "À offrir à « Rang-E » ou à Taro."),
	("Vieille botte", "A_Shoes01", "Parfois", TEXTE_PALE, "Une vieille botte trempée accrochée au fond."),
	("Gemme brute du Val d'Aube", "I_Amethist", "Rare", VIOLET, "Pierre précieuse brute cachée dans la rivière."),
)


# Copie la capture du ponton, les icônes RPG et le sprite du héros vers images/minijeu_peche_pont/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	if CAPTURE_FOND.exists():                                                # Vérifie que la capture du ponton existe dans captures/.
		(DOSSIER_DEST / "fond_ponton.png").write_bytes(CAPTURE_FOND.read_bytes())   # Copie le décor du ponton vers le site des choix.
	for nom in ICONES_UTILES:                                                # Parcourt chaque icône RPG nécessaire aux prises.
		src = f.ICONES_JEU / f"{nom}.png"                                    # Chemin source dans le pack d'icônes du jeu.
		if src.exists():                                                     # Vérifie que l'icône existe bien avant de la copier.
			(DOSSIER_DEST / f"{nom}.png").write_bytes(src.read_bytes())      # Copie l'icône nette vers images/minijeu_peche_pont/.
	calques = sorted(glob.glob(str(f.LPC / "personnages" / "hero1" / "standard" / "idle" / "*.png")))   # Calques du héros LPC.
	if calques:                                                              # Assemble le héros tourné vers la droite s'il est trouvé.
		img = Image.open(calques[0]).convert("RGBA")                         # Ouvre le premier calque (corps de base).
		for c in calques[1:]:                                                # Superpose les habits, cheveux et accessoires.
			img.alpha_composite(Image.open(c).convert("RGBA"))               # Colle chaque calque par-dessus le précédent.
		pose = img.crop((0, 3 * 64, 64, 4 * 64)).resize((128, 128), Image.NEAREST)   # Rangée 3 = héros tourné vers la droite.
		pose.save(DOSSIER_DEST / "heros_droite.png")                         # Enregistre le sprite net du héros.


# Renvoie une balise image pixelisée vers une image copiée dans images/minijeu_peche_pont/.
def _img(fichier: str, taille: int = 32) -> str:
	return (                                                                 # Image sans flou de mise à l'échelle.
		f'<img src="images/minijeu_peche_pont/{fichier}" alt="" '
		f'style="width:{taille}px;height:{taille}px;image-rendering:pixelated;flex-shrink:0">'
	)


# Renvoie une icône RPG copiée dans images/minijeu_peche_pont/.
def _icone(nom: str, taille: int = 32) -> str:
	return _img(f"{nom}.png", taille)                                        # Raccourci vers le fichier PNG de l'icône.


# Renvoie le fond du ponton en 960 x 540 recouvert d'un léger voile.
def _decor(contenu: str) -> str:
	fond_img = (                                                             # Vraie capture du ponton étirée dans le cadre 960 x 540.
		'<img src="images/minijeu_peche_pont/fond_ponton.png" alt="Ponton au bord de l\'eau" '
		'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;image-rendering:pixelated">'
	)
	voile = f'<div style="position:absolute;inset:0;background:{VOILE}"></div>'   # Voile léger pour lire l'interface sans cacher l'eau.
	return f.ecran(fond_img + voile + contenu, NOIR, voile=False)          # Assemble l'écran 960 x 540 sans double voile.


# Dessine la scène commune du héros sur le ponton, sa ligne et le flotteur qui fait « plouf ! ».
def _scene_peche(x_heros: int = 230, y_heros: int = 215, x_flotteur: int = 470, y_flotteur: int = 320) -> str:
	ligne = (                                                                # Fil de pêche tendu entre la canne du héros et le flotteur.
		f'<svg viewBox="0 0 960 540" style="position:absolute;inset:0;width:100%;height:100%;pointer-events:none">'
		f'<line x1="{x_heros + 96}" y1="{y_heros + 52}" x2="{x_heros + 132}" y2="{y_heros + 18}" '
		f'stroke="#c7a87b" stroke-width="4" stroke-linecap="round"/>'
		f'<path d="M {x_heros + 132} {y_heros + 18} Q {(x_heros + 132 + x_flotteur) // 2} {y_flotteur - 35} '
		f'{x_flotteur} {y_flotteur}" fill="none" stroke="#ebe6d9" stroke-width="2" stroke-dasharray="4 2"/>'
		f'</svg>'
	)
	heros = (                                                                # Sprite réel du héros posé sur le ponton.
		f'<div style="position:absolute;left:{x_heros}px;top:{y_heros}px">'
		f'{_img("heros_droite.png", 112)}</div>'
	)
	flotteur = (                                                             # Flotteur rouge/blanc dans l'eau avec cercles d'onde et « Plouf ! ».
		f'<div style="position:absolute;left:{x_flotteur - 34}px;top:{y_flotteur - 36}px;'
		f'display:flex;flex-direction:column;align-items:center;gap:2px">'
		f'<div style="padding:2px 8px;border-radius:10px;background:{NOIR};border:1px solid {OR};'
		f'color:{OR};font-size:12px;font-weight:700;white-space:nowrap">Plouf !</div>'
		f'<div style="width:48px;height:26px;border-radius:50%;border:2px solid {BLEU_EAU};'
		f'background:rgba(82,153,242,0.22);display:flex;align-items:center;justify-content:center">'
		f'<div style="width:12px;height:16px;border-radius:6px;border:2px solid {NOIR};'
		f'background:linear-gradient(to bottom, {ROUGE} 55%, {TEXTE} 55%)"></div></div></div>'
	)
	return ligne + heros + flotteur                                          # Superpose le fil, le héros et le flotteur.


# Dessine l'étiquette discrète indiquant l'origine bible (« proposé par Claude »).
def _badge_claude() -> str:
	return (                                                                 # Rappel clair demandé par Issouf sur tout ajout de Claude.
		f'<span style="padding:2px 8px;border-radius:4px;background:{CASE};border:1px solid {BORD_OR};'
		f'font-size:11px;color:{OR};font-weight:700">proposé par Claude · Facile</span>'
	)


# Dessine la proposition A : interface légère au bord du ponton avec jauge verticale.
def _maquette_a() -> str:
	entete = (                                                               # Petit cartel en haut à gauche, sans masquer la rivière.
		f'<div style="position:absolute;left:22px;top:18px;background:{FOND};border:2px solid {BORD_OR};'
		f'border-radius:8px;padding:8px 12px;display:flex;align-items:center;gap:10px">'
		f'<b style="font-size:15px;color:{OR}">La Pêche au Vieux Pont</b>{_badge_claude()}</div>'
	)
	jauge_v = (                                                              # Jauge de tension verticale placée près du flotteur.
		f'<div style="position:absolute;left:560px;top:138px;background:{FOND};border:2px solid {BORD_OR};'
		f'border-radius:8px;padding:10px 10px 8px;display:flex;flex-direction:column;align-items:center;gap:6px">'
		f'<span style="font-size:11px;font-weight:700;color:{OR}">Tension</span>'
		f'<div style="position:relative;width:22px;height:180px;border-radius:6px;border:1px solid {BORD};'
		f'overflow:hidden;background:{NOIR}">'
		f'<div style="position:absolute;top:0;left:0;right:0;height:28%;background:{ROUGE};opacity:0.78"></div>'
		f'<div style="position:absolute;top:28%;left:0;right:0;height:44%;background:{VERT};opacity:0.82"></div>'
		f'<div style="position:absolute;bottom:0;left:0;right:0;height:28%;background:{BLEU_EAU};opacity:0.55"></div>'
		f'<div style="position:absolute;top:44%;left:-3px;right:-3px;height:6px;background:{OR};'
		f'border:1px solid {NOIR};border-radius:2px"></div></div>'
		f'<span style="font-size:11px;color:{VERT};font-weight:700">Zone idéale</span></div>'
	)
	prises_bas = (                                                           # Petit bandeau des prises possibles en bas à droite.
		f'<div style="position:absolute;right:22px;bottom:18px;background:{FOND};border:2px solid {BORD_OR};'
		f'border-radius:8px;padding:8px 12px;display:flex;align-items:center;gap:12px">'
		f'<span style="font-size:12px;color:{TEXTE_PALE};font-weight:700">Prises :</span>'
		f'<span style="display:inline-flex;align-items:center;gap:5px;font-size:12px;color:{VERT}">'
		f'{_icone("I_C_RawFish", 24)}Poisson frais</span>'
		f'<span style="display:inline-flex;align-items:center;gap:5px;font-size:12px;color:{TEXTE_PALE}">'
		f'{_icone("A_Shoes01", 24)}Botte</span>'
		f'<span style="display:inline-flex;align-items:center;gap:5px;font-size:12px;color:{VIOLET}">'
		f'{_icone("I_Amethist", 24)}Gemme brute</span></div>'
	)
	touches = (                                                              # Rappel des touches A et B en bas à gauche.
		f'<div style="position:absolute;left:22px;bottom:18px;background:{FOND};border:1px solid {BORD};'
		f'border-radius:8px;padding:8px 12px;font-size:12px;color:{TEXTE}">'
		f'<b style="color:{OR}">A</b> : Remonter · <b style="color:{OR}">B</b> : Relâcher · '
		f'<span style="color:{TEXTE_PALE}">Échap : Arrêter</span></div>'
	)
	return _decor(_scene_peche() + entete + jauge_v + prises_bas + touches)  # Assemble la maquette A.


# Dessine la proposition B : bandeau HUD en haut + jauge horizontale en bas (classique RPG).
def _maquette_b() -> str:
	bandeau_haut = (                                                         # Barre supérieure avec titre, statut et panier rapide.
		f'<div style="position:absolute;left:24px;right:24px;top:18px;background:{FOND};border:2px solid {BORD_OR};'
		f'border-radius:8px;padding:8px 14px;display:flex;justify-content:space-between;align-items:center">'
		f'<div style="display:flex;align-items:center;gap:10px">'
		f'<b style="font-size:16px;color:{OR}">La Pêche au Vieux Pont</b>{_badge_claude()}</div>'
		f'<div style="display:flex;align-items:center;gap:14px;font-size:12px;color:{TEXTE}">'
		f'<span style="display:inline-flex;align-items:center;gap:4px">{_icone("I_C_RawFish", 22)}<b>2</b></span>'
		f'<span style="display:inline-flex;align-items:center;gap:4px">{_icone("A_Shoes01", 22)}<b>1</b></span>'
		f'<span style="display:inline-flex;align-items:center;gap:4px;color:{VIOLET}">'
		f'{_icone("I_Amethist", 22)}<b>0</b></span></div></div>'
	)
	bandeau_bas = (                                                          # Barre inférieure avec jauge horizontale de tension et boutons A / B.
		f'<div style="position:absolute;left:24px;right:24px;bottom:18px;background:{FOND};border:2px solid {BORD_OR};'
		f'border-radius:8px;padding:10px 14px;display:flex;flex-direction:column;gap:8px">'
		f'<div style="display:flex;justify-content:space-between;align-items:center;font-size:12px">'
		f'<span style="color:{OR};font-weight:700">Jauge de tension de la ligne</span>'
		f'<span style="color:{VERT}">Maintiens dans le vert quand le flotteur plonge !</span></div>'
		f'<div style="position:relative;height:20px;border-radius:6px;border:1px solid {BORD};'
		f'background:{NOIR};overflow:hidden">'
		f'<div style="position:absolute;left:0;top:0;bottom:0;width:28%;background:{BLEU_EAU};opacity:0.55"></div>'
		f'<div style="position:absolute;left:28%;top:0;bottom:0;width:44%;background:{VERT};opacity:0.82"></div>'
		f'<div style="position:absolute;right:0;top:0;bottom:0;width:28%;background:{ROUGE};opacity:0.78"></div>'
		f'<div style="position:absolute;left:52%;top:-2px;bottom:-2px;width:8px;background:{OR};'
		f'border:1px solid {NOIR};border-radius:2px"></div></div>'
		f'<div style="display:flex;justify-content:space-between;align-items:center;font-size:12px">'
		f'<div style="display:flex;gap:10px">'
		f'<span style="padding:3px 10px;border-radius:5px;background:{CASE_VIVE};border:1px solid {OR};'
		f'color:{OR};font-weight:700">A · Remonter</span>'
		f'<span style="padding:3px 10px;border-radius:5px;background:{CASE};border:1px solid {BORD};'
		f'color:{TEXTE}">B · Relâcher</span></div>'
		f'<span style="color:{TEXTE_PALE}">Échap : Quitter le ponton</span></div></div>'
	)
	return _decor(_scene_peche(210, 195, 470, 290) + bandeau_haut + bandeau_bas)   # Assemble la maquette B.


# Dessine la proposition C : scène de pêche à gauche et panneau des prises + tension à droite.
def _maquette_c() -> str:
	lignes_prises = "".join(                                                 # Liste des 3 prises avec leur icône et leur rareté.
		f'<div style="display:flex;align-items:center;gap:10px;padding:7px 9px;background:{CASE};'
		f'border:1px solid {coul};border-radius:6px">'
		f'<div style="width:36px;height:36px;background:{NOIR};border:1px solid {coul};border-radius:5px;'
		f'display:flex;align-items:center;justify-content:center">{_icone(ic, 28)}</div>'
		f'<div style="min-width:0;flex:1">'
		f'<div style="font-size:13px;font-weight:700;color:{TEXTE};line-height:1.2">{html.escape(nom)}</div>'
		f'<div style="font-size:11px;color:{coul}">{html.escape(rar)} · {html.escape(note)}</div></div></div>'
		for nom, ic, rar, coul, note in PRISES
	)
	panneau_droit = (                                                        # Panneau latéral droit façon fenêtre StyleMenu.
		f'<div style="position:absolute;right:20px;top:20px;bottom:20px;width:340px;background:{FOND};'
		f'border:2px solid {BORD_OR};border-radius:8px;padding:12px 14px;display:flex;flex-direction:column;gap:10px">'
		f'<div style="display:flex;justify-content:space-between;align-items:center;gap:8px;'
		f'padding-bottom:8px;border-bottom:1px solid {BORD}">'
		f'<b style="font-size:15px;color:{OR}">La Pêche au Vieux Pont</b>{_badge_claude()}</div>'
		f'<div style="background:{CASE};border:1px solid {BORD};border-radius:6px;padding:9px 10px;'
		f'display:flex;flex-direction:column;gap:6px">'
		f'<div style="display:flex;justify-content:space-between;font-size:12px">'
		f'<span style="color:{OR};font-weight:700">Tension de ligne</span>'
		f'<span style="color:{VERT};font-weight:700">Bonne prise !</span></div>'
		f'<div style="position:relative;height:14px;border-radius:5px;border:1px solid {BORD};'
		f'background:{NOIR};overflow:hidden">'
		f'<div style="position:absolute;left:28%;top:0;bottom:0;width:44%;background:{VERT};opacity:0.8"></div>'
		f'<div style="position:absolute;right:0;top:0;bottom:0;width:28%;background:{ROUGE};opacity:0.75"></div>'
		f'<div style="position:absolute;left:49%;top:-2px;bottom:-2px;width:6px;background:{OR};'
		f'border-radius:2px"></div></div></div>'
		f'<div style="font-size:12px;font-weight:700;color:{TEXTE_PALE}">Prises possibles au Relais :</div>'
		f'<div style="display:flex;flex-direction:column;gap:7px;flex:1">{lignes_prises}</div>'
		f'<div style="padding-top:7px;border-top:1px solid {BORD};font-size:12px;color:{TEXTE};'
		f'display:flex;justify-content:space-between">'
		f'<span><b style="color:{OR}">A</b> Ferrer · <b style="color:{OR}">B</b> Relâcher</span>'
		f'<span style="color:{TEXTE_PALE}">Échap</span></div></div>'
	)
	return _decor(_scene_peche(110, 210, 355, 315) + panneau_droit)         # Décale la scène à gauche pour laisser le panneau libre.


# Construit l'encadré récapitulatif de la bible sous la maquette 960 x 540.
def _fiche_bible(ouvert: bool = False) -> str:
	cartes = "".join(                                                        # Affiche les 3 prises avec leurs vraies icônes du jeu.
		f'<div style="background:{CASE};border:1px solid {coul};border-radius:7px;padding:9px 10px;'
		f'display:flex;align-items:center;gap:10px">'
		f'<div style="width:40px;height:40px;background:{NOIR};border:1px solid {coul};border-radius:5px;'
		f'display:flex;align-items:center;justify-content:center">{_icone(ic, 30)}</div>'
		f'<div><div style="font-size:13px;font-weight:700;color:{TEXTE}">{html.escape(nom)}</div>'
		f'<div style="font-size:12px;color:{coul}">{html.escape(rar)} · {html.escape(note)}</div></div></div>'
		for nom, ic, rar, coul, note in PRISES
	)
	etat = " open" if ouvert else ""                                         # Ouvre la fiche d'office sur la proposition A.
	return (                                                                 # Bloc dépliable fidèle à bible/ch1_secrets_minijeux.md.
		f'<details{etat} style="margin-top:12px;background:{NOIR};border:1px solid {BORD_OR};'
		f'border-radius:8px;padding:10px 14px">'
		f'<summary style="cursor:pointer;font-size:14px;font-weight:700;color:{OR}">'
		f'Détails de la bible · La Pêche au Vieux Pont (proposé par Claude)</summary>'
		f'<div style="margin-top:10px;font-size:13px;color:{TEXTE_PALE};line-height:1.45">'
		f'<p style="margin:0 0 6px"><b style="color:{TEXTE}">Lieu :</b> Relais du Vieux Pont '
		f'(ponton en bois au bord de la rivière, berges garnies de plantes et de décor).</p>'
		f'<p style="margin:0 0 6px"><b style="color:{TEXTE}">Comment on y joue :</b> Le héros lance une ligne simple. '
		f'Quand le bouchon plonge sous l\'eau avec un petit <i>« plouf ! »</i>, il faut appuyer au bon moment '
		f'et garder la jauge de tension dans la zone verte pour remonter la prise.</p>'
		f'<p style="margin:0 0 10px"><b style="color:{TEXTE}">Difficulté :</b> Facile.</p>'
		f'<div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(250px,1fr));gap:10px">'
		f'{cartes}</div></div></details>'
	)


# Assemble la maquette 960 x 540 puis la fiche de la bible en dessous.
def _vue_complete(maquette: str, ouvert: bool = False) -> str:
	cadre = f'<div class="cadre"><div class="echelle">{maquette}</div></div>'   # Réduit l'écran 960 x 540 à la page.
	return cadre + _fiche_bible(ouvert=ouvert)                               # Place la fiche de la bible juste en dessous.


# Renvoie la page « Mini-jeu : La Pêche au Vieux Pont » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C.
		"id": "minijeu_peche_pont",                                          # Clé unique de la page dans le site des choix.
		"nom": "Mini-jeu : La Pêche au Vieux Pont",                          # Nom court dans la liste du site.
		"titre": "Mini-jeu : La Pêche au Vieux Pont (proposé par Claude)",   # Grand titre précisant l'origine bible.
		"intro": (                                                           # Explication courte pour Issouf (possibilité de mélanger A, B, C).
			"Maquettes du mini-jeu « La Pêche au Vieux Pont » (proposé par Claude dans la bible, "
			"au Relais du Vieux Pont) avec le vrai décor du ponton, le héros LPC et les vraies icônes de prises. "
			"Tu peux choisir A, B ou C, ou demander à mélanger (par exemple la jauge de A avec le bandeau de B)."
		),
		"choisir": [                                                         # Les trois façons de présenter l'interface du mini-jeu.
			p(
				"A",
				"Jauge verticale près du flotteur (épuré)",
				"Ce qui est bien : la rivière et le ponton restent bien dégagés, on garde les yeux sur le flotteur. "
				"Ce qui est moins bien : moins de détails textuels sur les prises à l'écran.",
				_vue_complete(_maquette_a(), ouvert=True),
			),
			p(
				"B",
				"Bandeau haut + jauge horizontale en bas (classique RPG)",
				"Ce qui est bien : jauge large très lisible et compteur de prises en haut. "
				"Ce qui est moins bien : les deux bandeaux prennent un peu plus de hauteur sur la scène.",
				_vue_complete(_maquette_b()),
			),
			p(
				"C",
				"Panneau latéral complet à droite (prises + tension)",
				"Ce qui est bien : on voit toutes les prises possibles, leur rareté et la tension d'un seul coup d'œil. "
				"Ce qui est moins bien : le panneau droit couvre un tiers de la largeur de l'écran.",
				_vue_complete(_maquette_c()),
			),
		],
	}]
