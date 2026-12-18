# choix_minijeu_sept_couronnes_1812.py : maquettes du 18/12 pour « Mini-jeu : Les Sept Couronnes » (propositions A, B, C).

import html                                                                  # Pour protéger les textes affichés dans les cartes HTML.
import fabriquer_choix as f                                                  # Couleurs, icônes et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "minijeu_sept_couronnes"                           # Dossier cible des images copiées pour cette page.
CAPTURE_FOND = f.RACINE / "captures" / "interieur_auberge.png"               # Vraie capture de l'auberge du jeu utilisée comme fond.
DOSSIER_HEROS = f.LPC / "personnages" / "hero1" / "standard" / "idle"        # Dossier des calques LPC immobiles du héros.
DOSSIER_JIN = f.LPC / "personnages" / "pnj" / "jin" / "standard" / "walk"    # Dossier des calques LPC de Jin (pose 0 de face).

NOIR = "#120f1a"                                                             # Fond opaque des fenêtres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.95)"                                              # Fond légèrement transparent (StyleMenu.FOND).
VOILE = "rgba(10, 7, 16, 0.65)"                                              # Voile sombre posé sur la capture d'auberge.
BORD_OR = "#dab867"                                                          # Bord doré d'une fenêtre (StyleMenu.BORD_OR).
OR = "#f2cc73"                                                               # Or vif des titres et du choix actif (StyleMenu.OR_VIF).
CASE = "#1c1726"                                                             # Fond d'une case ou d'une carte sombre (StyleMenu.CASE).
CASE_VIVE = "#251d33"                                                        # Fond d'une carte sélectionnée (StyleMenu.CASE_VIVE).
BORD = "#3d3350"                                                             # Bord discret d'une case (StyleMenu.BORD).
TEXTE = "#ebe6d9"                                                            # Texte principal (StyleMenu.TEXTE).
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire (StyleMenu.TEXTE_PALE).
VERT = "#9ee88c"                                                             # Vert des repères positifs (StyleMenu.VERT).
ROUGE = "#e05a5a"                                                            # Rouge pour l'élément Feu ou une manche perdue.
BLEU = "#6ec8f5"                                                             # Bleu pour l'élément Eau ou Vent.

ICONES_CARTES = (                                                            # Liste des icônes RPG copiées pour les cartes et jetons.
	"I_GoldCoin",                                                            # Pièce dorée pour les récompenses (10 à 30 pièces).
	"Ac_Medal01",                                                            # Médaille dorée pour le dos de carte A et le titre.
	"E_Gold01",                                                              # Blason doré pour le dos de carte B.
	"I_Crystal01",                                                           # Cristal lumineux pour le dos de carte C.
	"S_Fire01",                                                              # Icône d'élément Feu.
	"S_Water01",                                                             # Icône d'élément Eau.
	"S_Earth01",                                                             # Icône d'élément Terre.
	"S_Wind01",                                                              # Icône d'élément Vent.
	"S_Light01",                                                             # Icône d'élément Lumière.
	"S_Shadow01",                                                            # Icône d'élément Ombre.
	"I_Scroll",                                                              # Parchemin pour les cartes illustrées souvenir.
	"I_Book",                                                                # Livre pour le rappel des règles.
)

CARTES_MAIN = (                                                              # Exemple de 5 cartes en main du héros (1 à 7 ou Élément).
	("5", "Feu", "S_Fire01", "#e05a5a", "Braise V"),                           # Carte chiffrée 5 d'élément Feu.
	("7", "Lumière", "S_Light01", "#f2cc73", "Aube VII"),                    # Carte maîtresse 7 d'élément Lumière.
	("3", "Eau", "S_Water01", "#5299f2", "Source III"),                      # Carte chiffrée 3 d'élément Eau.
	("6", "Terre", "S_Earth01", "#9ee88c", "Roc VI"),                        # Carte chiffrée 6 d'élément Terre.
	("4", "Vent", "S_Wind01", "#6ec8f5", "Brise IV"),                        # Carte chiffrée 4 d'élément Vent.
)

ADVERSAIRES = (                                                              # Les 4 adversaires prévus dans la bible (proposé par Claude).
	("Hugo", "Taverne de Valcreux", "10 à 20 pièces + carte souvenir", "S_Fire01", "#e05a5a"),       # Patron de la taverne.
	("Bertille", "Relais du Vieux Pont", "15 à 25 pièces + carte souvenir", "S_Water01", "#5299f2"), # Aubergiste du Relais.
	("Jin", "Auberge / Route", "20 à 30 pièces + carte souvenir", "S_Wind01", "#6ec8f5"),            # Compagnon joueur.
	("Fenouil", "Vieille Route / Auberge", "25 à 30 pièces + carte souvenir", "S_Shadow01", "#b06ce8"), # Marchand rusé.
)


# Copie les images du jeu (fond d'auberge, icônes RPG, sprites héros et Jin) dans images/minijeu_sept_couronnes/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	if CAPTURE_FOND.exists():                                                # Vérifie que la capture de l'auberge existe.
		(DOSSIER_DEST / "fond_auberge.png").write_bytes(CAPTURE_FOND.read_bytes())   # Copie le fond d'auberge vers le site.
	for nom in ICONES_CARTES:                                                # Parcourt toutes les icônes RPG nécessaires.
		src = f.ICONES_JEU / f"{nom}.png"                                    # Chemin source dans le pack d'icônes du jeu.
		if src.exists():                                                     # Vérifie que l'icône existe bien avant copie.
			(DOSSIER_DEST / f"{nom}.png").write_bytes(src.read_bytes())      # Copie l'icône nette sans flou.
	if DOSSIER_HEROS.exists():                                               # Assemble le sprite de face du héros s'il est présent.
		f.sprite_dossier(DOSSIER_HEROS, DOSSIER_DEST / "heros.png", rangee=2, taille=128)   # Pose de face du héros en 128 px.
	if DOSSIER_JIN.exists():                                                 # Assemble le sprite de face de Jin s'il est présent.
		f.sprite_dossier(DOSSIER_JIN, DOSSIER_DEST / "jin.png", rangee=2, taille=128)       # Pose de face de Jin en 128 px.


# Renvoie une balise image pixelisée vers un fichier de images/minijeu_sept_couronnes/.
def _img(nom: str, taille: int = 32, alt: str = "") -> str:
	return (                                                                 # Image nette sans lissage pixel art.
		f'<img src="images/minijeu_sept_couronnes/{nom}.png" alt="{html.escape(alt)}" '
		f'style="width:{taille}px;height:{taille}px;image-rendering:pixelated;flex-shrink:0">'
	)


# Renvoie le badge obligatoire signalant une idée proposée par Claude dans la bible.
def _badge_claude() -> str:
	return (                                                                 # Pastille discrète mais bien visible pour Issouf.
		f'<span style="font-size:11px;padding:2px 7px;border-radius:10px;'
		f'background:{CASE_VIVE};border:1px solid {BORD_OR};color:{OR};font-weight:700">'
		f'proposé par Claude</span>'
	)


# Renvoie le fond d'auberge 960 x 540 recouvert d'un voile sombre.
def _decor(contenu: str) -> str:
	fond_img = (                                                             # Vraie capture de l'auberge étirée dans le cadre 960 x 540.
		'<img src="images/minijeu_sept_couronnes/fond_auberge.png" alt="Intérieur de l\'auberge" '
		'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;image-rendering:pixelated">'
	)
	voile = f'<div style="position:absolute;inset:0;background:{VOILE}"></div>'   # Voile sombre pour détacher le plateau.
	return f.ecran(fond_img + voile + contenu, NOIR, voile=False)          # Assemble l'écran sans double voile.


# Dessine le dos de carte selon le style choisi (A, B ou C).
def _dos_carte(style: str, largeur: int = 68, hauteur: int = 94) -> str:
	if style == "A":                                                         # Style A : bleu nuit et médaille dorée.
		bg, bd, ic = "#162038", BORD_OR, "Ac_Medal01"                        # Couleurs sobres façon blason JRPG.
	elif style == "B":                                                       # Style B : bordeaux chaleureux et blason d'auberge.
		bg, bd, ic = "#4a1d2e", "#e6c373", "E_Gold01"                        # Couleurs chaudes de taverne.
	else:                                                                    # Style C : noir obsidienne et cristal.
		bg, bd, ic = NOIR, "#6ec8f5", "I_Crystal01"                          # Couleurs sombres tactiques.
	return (                                                                 # Carte retournée avec double bordure.
		f'<div style="width:{largeur}px;height:{hauteur}px;background:{bg};border:2px solid {bd};'
		f'border-radius:7px;padding:4px;display:flex;align-items:center;justify-content:center;flex-shrink:0">'
		f'<div style="width:100%;height:100%;border:1px dashed {bd};border-radius:4px;'
		f'display:flex;flex-direction:column;align-items:center;justify-content:center;gap:2px">'
		f'{_img(ic, 28)}'
		f'<span style="font-size:9px;color:{bd};letter-spacing:0.5px">7C</span></div></div>'
	)


# Dessine la face d'une carte selon le style choisi (A, B ou C).
def _face_carte(carte: tuple, style: str, actif: bool = False, largeur: int = 78, hauteur: int = 108) -> str:
	val, elem, ic, coul, titre = carte                                       # Dépaquette la valeur, l'élément, l'icône et le nom.
	if style == "B":                                                         # Style B : parchemin clair très contrasté.
		bg = "#efe3c8" if not actif else "#fff5dc"                           # Fond crème clair lisible sur tapis vert.
		txt = "#1c1726"                                                      # Encre sombre sur parchemin.
		bd = OR if actif else coul                                           # Bord doré si active, sinon couleur de l'élément.
	elif style == "C":                                                       # Style C : carte sombre avec bandeau coloré.
		bg = CASE_VIVE if actif else NOIR                                    # Fond très sombre pour faire ressortir l'icône.
		txt = TEXTE                                                          # Texte clair sur fond noir.
		bd = OR if actif else coul                                           # Bord doré brillant sur la carte sélectionnée.
	else:                                                                    # Style A : blason sombre classique du jeu.
		bg = CASE_VIVE if actif else CASE                                    # Fond cohérent avec les menus du jeu.
		txt = TEXTE                                                          # Texte crème clair.
		bd = OR if actif else BORD_OR                                        # Cadre doré façon JRPG.
	ombre = f"box-shadow:0 0 10px {OR};transform:translateY(-4px);" if actif else ""   # Surélève la carte sélectionnée.
	return (                                                                 # Face complète : chiffre, icône élément et nom court.
		f'<div style="width:{largeur}px;height:{hauteur}px;background:{bg};border:2px solid {bd};'
		f'border-radius:7px;padding:5px 6px;display:flex;flex-direction:column;justify-content:space-between;'
		f'flex-shrink:0;{ombre}">'
		f'<div style="display:flex;justify-content:space-between;align-items:center">'
		f'<b style="font-size:15px;color:{coul if style != "B" else "#1c1726"}">{html.escape(val)}</b>'
		f'<span style="font-size:9px;font-weight:700;color:{coul if style != "B" else "#4a2e16"}">{html.escape(elem)}</span></div>'
		f'<div style="display:flex;justify-content:center;align-items:center;flex:1">{_img(ic, 34)}</div>'
		f'<div style="font-size:10px;font-weight:700;color:{txt};text-align:center;'
		f'white-space:nowrap;overflow:hidden;text-overflow:ellipsis">{html.escape(titre)}</div></div>'
	)


# Dessine les 3 pastilles de manches gagnées (ex. 1 gagnée, 1 perdue, 1 à jouer).
def _pastilles_manches(etats: tuple) -> str:
	ronds = []                                                               # Construit les 3 pastilles de manche.
	for e in etats:                                                          # Parcourt l'état de chaque manche.
		c = VERT if e == "V" else (ROUGE if e == "D" else BORD)              # Vert = gagné, rouge = perdu, gris = en attente.
		ronds.append(f'<span style="width:11px;height:11px;border-radius:50%;background:{c};border:1px solid {TEXTE}"></span>')
	return f'<div style="display:flex;gap:5px;align-items:center">{"".join(ronds)}</div>'   # Aligne les 3 pastilles.


# Dessine l'en-tête commun de la table de jeu (titre, badge proposé par Claude, mise).
def _entete_table(sous_titre: str) -> str:
	return (                                                                 # Bandeau haut de la fenêtre de jeu.
		f'<div style="display:flex;justify-content:space-between;align-items:center;'
		f'padding-bottom:6px;border-bottom:1px solid {BORD}">'
		f'<div style="display:flex;align-items:center;gap:8px">'
		f'{_img("Ac_Medal01", 20)}'
		f'<b style="font-size:16px;color:{OR}">Les Sept Couronnes</b>'
		f'{_badge_claude()}'
		f'<span style="font-size:12px;color:{TEXTE_PALE}">· {html.escape(sous_titre)}</span></div>'
		f'<div style="display:flex;align-items:center;gap:6px;padding:3px 10px;'
		f'background:{CASE};border:1px solid {BORD_OR};border-radius:6px;font-size:12px;color:{OR}">'
		f'{_img("I_GoldCoin", 16)}<b>Gain : 25 pièces</b></div></div>'
	)


# Dessine la proposition A : plateau bois sombre & cartes blasonnées (style JRPG classique).
def _maquette_a() -> str:
	adversaire = (                                                           # Bandeau de Jin en haut de la table.
		f'<div style="display:flex;justify-content:space-between;align-items:center;'
		f'background:{CASE};border:1px solid {BORD};border-radius:6px;padding:6px 12px">'
		f'<div style="display:flex;align-items:center;gap:10px">'
		f'{_img("jin", 36, "Jin")}'
		f'<div><b style="font-size:13px;color:{TEXTE}">Jin</b>'
		f'<div style="font-size:11px;color:{TEXTE_PALE}">Adversaire · Auberge</div></div></div>'
		f'<div style="display:flex;align-items:center;gap:12px">'
		f'<div style="display:flex;gap:4px">{_dos_carte("A", 28, 38)}{_dos_carte("A", 28, 38)}{_dos_carte("A", 28, 38)}</div>'
		f'{_pastilles_manches(("D", "V", ""))}</div></div>'
	)
	manches = (                                                              # Zone centrale avec les 3 manches côte à côte.
		f'<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:12px;flex:1;align-items:center">'
		f'<div style="background:rgba(42,27,18,0.85);border:1px solid {VERT};border-radius:8px;padding:8px;'
		f'display:flex;flex-direction:column;align-items:center;gap:6px">'
		f'<span style="font-size:11px;font-weight:700;color:{VERT}">Manche 1 · Gagnée</span>'
		f'<div style="display:flex;gap:8px;align-items:center">'
		f'{_face_carte(("4", "Eau", "S_Water01", "#5299f2", "Onde IV"), "A", False, 64, 88)}'
		f'<span style="color:{OR};font-weight:700">vs</span>'
		f'{_face_carte(("6", "Feu", "S_Fire01", "#e05a5a", "Flamme VI"), "A", False, 64, 88)}</div></div>'
		f'<div style="background:rgba(42,27,18,0.85);border:1px solid {ROUGE};border-radius:8px;padding:8px;'
		f'display:flex;flex-direction:column;align-items:center;gap:6px">'
		f'<span style="font-size:11px;font-weight:700;color:{ROUGE}">Manche 2 · Perdue</span>'
		f'<div style="display:flex;gap:8px;align-items:center">'
		f'{_face_carte(("5", "Terre", "S_Earth01", "#9ee88c", "Pierre V"), "A", False, 64, 88)}'
		f'<span style="color:{OR};font-weight:700">vs</span>'
		f'{_face_carte(("2", "Vent", "S_Wind01", "#6ec8f5", "Souffle II"), "A", False, 64, 88)}</div></div>'
		f'<div style="background:rgba(42,27,18,0.85);border:2px dashed {OR};border-radius:8px;padding:8px;'
		f'display:flex;flex-direction:column;align-items:center;gap:6px">'
		f'<span style="font-size:11px;font-weight:700;color:{OR}">Manche 3 · Décisive</span>'
		f'<div style="display:flex;gap:8px;align-items:center">'
		f'{_dos_carte("A", 64, 88)}'
		f'<span style="color:{OR};font-weight:700">vs</span>'
		f'<div style="width:64px;height:88px;border:2px dashed {OR};border-radius:7px;'
		f'display:flex;align-items:center;justify-content:center;font-size:11px;color:{OR};text-align:center">Poser<br>carte</div>'
		f'</div></div></div>'
	)
	main_heros = "".join(                                                    # Main de 5 cartes du héros en bas du plateau.
		_face_carte(c, "A", actif=(i == 1), largeur=74, hauteur=100) for i, c in enumerate(CARTES_MAIN)
	)
	bas = (                                                                  # Bandeau joueur avec portrait du héros et sa main.
		f'<div style="display:flex;justify-content:space-between;align-items:flex-end;gap:12px">'
		f'<div style="display:flex;align-items:center;gap:8px;background:{CASE};border:1px solid {BORD_OR};'
		f'border-radius:6px;padding:6px 10px">'
		f'{_img("heros", 36, "Héros")}'
		f'<div><b style="font-size:13px;color:{OR}">Héros</b>'
		f'<div style="margin-top:3px">{_pastilles_manches(("V", "D", ""))}</div></div></div>'
		f'<div style="display:flex;gap:8px;align-items:flex-end">{main_heros}</div>'
		f'<div style="font-size:11px;color:{TEXTE_PALE};text-align:right">◀ ▶ Choisir<br>E : Poser</div></div>'
	)
	fenetre = (                                                              # Cadre principal centré sur la capture d'auberge.
		f'<div style="position:absolute;left:34px;right:34px;top:22px;bottom:22px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:10px;padding:12px 16px;'
		f'display:flex;flex-direction:column;gap:10px">'
		f'{_entete_table("A : Table bois sombre & cartes blasonnées")}'
		f'{adversaire}{manches}{bas}</div>'
	)
	return _decor(fenetre)                                                   # Renvoie l'écran A complet.


# Dessine la proposition B : tapis de taverne vert émeraude & cartes parchemin clair.
def _maquette_b() -> str:
	tapis = (                                                                # Tapis vert bordé de bois chaud façon table d'auberge.
		f'<div style="flex:1;background:#193826;border:4px solid #7a4b25;border-radius:10px;padding:10px 14px;'
		f'display:flex;flex-direction:column;justify-content:space-between;gap:8px">'
		f'<div style="display:flex;justify-content:space-between;align-items:center">'
		f'<div style="display:flex;align-items:center;gap:8px;background:rgba(18,15,26,0.75);'
		f'padding:4px 10px;border-radius:6px;border:1px solid {BORD_OR}">'
		f'{_img("jin", 32, "Jin")}<b style="font-size:13px;color:{TEXTE}">Jin</b>{_pastilles_manches(("D", "V", ""))}</div>'
		f'<div style="display:flex;gap:5px">{_dos_carte("B", 34, 46)}{_dos_carte("B", 34, 46)}{_dos_carte("B", 34, 46)}</div></div>'
		f'<div style="display:flex;align-items:center;justify-content:space-between;gap:14px;padding:0 12px">'
		f'<div style="display:flex;flex-direction:column;align-items:center;gap:4px">'
		f'{_dos_carte("B", 66, 92)}<span style="font-size:10px;color:{OR}">Pioche (6)</span></div>'
		f'<div style="flex:1;background:rgba(18,15,26,0.45);border:1px solid #2f5e42;border-radius:8px;padding:10px;'
		f'display:flex;align-items:center;justify-content:center;gap:18px">'
		f'{_face_carte(("6", "Feu", "S_Fire01", "#e05a5a", "Braise VI"), "B", False, 74, 102)}'
		f'<div style="text-align:center"><b style="font-size:14px;color:{OR}">Manche 2</b>'
		f'<div style="font-size:11px;color:{VERT}">Avantage Eau !</div></div>'
		f'{_face_carte(("5", "Eau", "S_Water01", "#5299f2", "Torrent V"), "B", True, 74, 102)}</div>'
		f'<div style="background:rgba(18,15,26,0.75);border:1px solid {BORD_OR};border-radius:6px;padding:8px;text-align:center">'
		f'{_img("I_Scroll", 26)}<div style="font-size:10px;color:{OR};margin-top:3px">Carte<br>souvenir</div></div></div>'
		f'<div style="display:flex;justify-content:space-between;align-items:flex-end;gap:10px">'
		f'<div style="display:flex;align-items:center;gap:8px;background:rgba(18,15,26,0.75);'
		f'padding:4px 10px;border-radius:6px;border:1px solid {OR}">'
		f'{_img("heros", 32, "Héros")}<b style="font-size:13px;color:{OR}">Héros</b>{_pastilles_manches(("V", "D", ""))}</div>'
		f'<div style="display:flex;gap:8px">{"".join(_face_carte(c, "B", actif=(i == 1), largeur=70, hauteur=96) for i, c in enumerate(CARTES_MAIN))}</div>'
		f'</div></div>'
	)
	fenetre = (                                                              # Fenêtre de jeu enveloppant le tapis vert.
		f'<div style="position:absolute;left:34px;right:34px;top:22px;bottom:22px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:10px;padding:12px 16px;'
		f'display:flex;flex-direction:column;gap:8px">'
		f'{_entete_table("B : Tapis vert de taverne & cartes parchemin clair")}'
		f'{tapis}</div>'
	)
	return _decor(fenetre)                                                   # Renvoie l'écran B complet.


# Dessine la proposition C : plateau ardoise tactique avec aide élémentaire et cartes souvenir.
def _maquette_c() -> str:
	col_aide = (                                                             # Colonne de droite : mémo des éléments et récompense.
		f'<div style="width:205px;background:{CASE};border:1px solid {BORD};border-radius:8px;padding:10px;'
		f'display:flex;flex-direction:column;justify-content:space-between;gap:8px">'
		f'<div><b style="font-size:12px;color:{OR}">Avantages Éléments</b>'
		f'<div style="font-size:11px;color:{TEXTE_PALE};margin-top:5px;line-height:1.5">'
		f'Feu &gt; Vent &gt; Terre &gt; Eau &gt; Feu<br>Lumière ↔ Ombre</div></div>'
		f'<div style="border-top:1px solid {BORD};padding-top:8px">'
		f'<b style="font-size:12px;color:{OR}">Cartes souvenir</b>'
		f'<div style="font-size:11px;color:{TEXTE_PALE};margin-top:4px;line-height:1.4">'
		f'1ère victoire contre Hugo, Bertille, Jin ou Fenouil = 1 carte illustrée.</div></div>'
		f'<div style="display:flex;align-items:center;gap:6px;background:{NOIR};border:1px solid {BORD_OR};'
		f'border-radius:6px;padding:6px 8px">'
		f'{_img("I_Book", 20)}<span style="font-size:11px;color:{TEXTE}">3 manches · 1 à 7</span></div></div>'
	)
	zone_jeu = (                                                             # Zone gauche : duel en cours et main du héros.
		f'<div style="flex:1;display:flex;flex-direction:column;justify-content:space-between;gap:8px">'
		f'<div style="display:flex;justify-content:space-between;align-items:center;'
		f'background:{CASE};border:1px solid {BORD};border-radius:6px;padding:6px 10px">'
		f'<div style="display:flex;align-items:center;gap:8px">{_img("jin", 32, "Jin")}'
		f'<b style="font-size:13px;color:{TEXTE}">Jin</b>{_pastilles_manches(("D", "V", ""))}</div>'
		f'<div style="display:flex;gap:5px">{_dos_carte("C", 30, 42)}{_dos_carte("C", 30, 42)}</div></div>'
		f'<div style="flex:1;background:{NOIR};border:1px solid {BORD_OR};border-radius:8px;padding:10px;'
		f'display:flex;align-items:center;justify-content:space-around">'
		f'{_face_carte(("4", "Ombre", "S_Shadow01", "#b06ce8", "Ombre IV"), "C", False, 76, 106)}'
		f'<div style="text-align:center"><b style="font-size:16px;color:{OR}">VS</b>'
		f'<div style="font-size:11px;color:{VERT}">Manche 3</div></div>'
		f'{_face_carte(("7", "Lumière", "S_Light01", "#f2cc73", "Aube VII"), "C", True, 76, 106)}</div>'
		f'<div style="display:flex;justify-content:space-between;align-items:center;gap:8px">'
		f'{_img("heros", 32, "Héros")}'
		f'<div style="display:flex;gap:6px">{"".join(_face_carte(c, "C", actif=(i == 1), largeur=68, hauteur=94) for i, c in enumerate(CARTES_MAIN))}</div>'
		f'</div></div>'
	)
	fenetre = (                                                              # Fenêtre principale divisée en plateau + colonne aide.
		f'<div style="position:absolute;left:34px;right:34px;top:22px;bottom:22px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:10px;padding:12px 16px;'
		f'display:flex;flex-direction:column;gap:8px">'
		f'{_entete_table("C : Plateau ardoise tactique & aide élémentaire")}'
		f'<div style="display:flex;gap:12px;flex:1;min-height:0">{zone_jeu}{col_aide}</div></div>'
	)
	return _decor(fenetre)                                                   # Renvoie l'écran C complet.


# Construit le comparatif dos/faces A, B, C et la fiche des règles sous l'écran 960 x 540.
def _comparatif_html(ouvert: bool = False) -> str:
	blocs_styles = []                                                        # Comparaison directe des dos et faces A, B, C.
	for code, titre, legende in (                                            # Les trois styles qu'Issouf peut mélanger.
		("A", "Style A — Blason sombre", "Dos bleu nuit + faces sombres sobres."),
		("B", "Style B — Parchemin taverne", "Dos bordeaux + faces parchemin clair."),
		("C", "Style C — Ardoise tactique", "Dos cristal noir + faces bordées d'élément."),
	):
		blocs_styles.append(                                                 # Carte de comparaison avec un dos et une face.
			f'<div style="background:{CASE};border:1px solid {BORD_OR};border-radius:8px;padding:10px;'
			f'display:flex;flex-direction:column;gap:8px">'
			f'<b style="font-size:13px;color:{OR}">{html.escape(titre)}</b>'
			f'<div style="display:flex;align-items:center;justify-content:center;gap:12px">'
			f'{_dos_carte(code, 68, 96)}{_face_carte(CARTES_MAIN[1], code, False, 68, 96)}</div>'
			f'<span style="font-size:12px;color:{TEXTE_PALE}">{html.escape(legende)}</span></div>'
		)
	cartes_adv = "".join(                                                    # Fiches des 4 adversaires prévus dans la bible.
		f'<div style="background:{CASE};border:1px solid {coul};border-radius:8px;padding:8px 10px;'
		f'display:flex;align-items:center;gap:10px">'
		f'{_img(ic, 28)}<div><b style="font-size:13px;color:{TEXTE}">{html.escape(nom)}</b> '
		f'<span style="font-size:11px;color:{TEXTE_PALE}">· {html.escape(lieu)}</span>'
		f'<div style="font-size:12px;color:{OR}">{html.escape(gain)}</div></div></div>'
		for nom, lieu, gain, ic, coul in ADVERSAIRES
	)
	etat = " open" if ouvert else ""                                         # Ouvre d'office sur la proposition A.
	return (                                                                 # Bloc dépliable sous la maquette.
		f'<details{etat} style="margin-top:12px;background:{NOIR};border:1px solid {BORD_OR};'
		f'border-radius:8px;padding:10px 14px">'
		f'<summary style="cursor:pointer;font-size:14px;font-weight:700;color:{OR}">'
		f'Dos et faces des cartes (A, B, C à mélanger) + règles du mini-jeu (proposé par Claude)</summary>'
		f'<div style="margin-top:10px;font-size:12px;color:{TEXTE_PALE};line-height:1.5">'
		f'{_badge_claude()} Jeu de cartes simple en 3 manches (cartes chiffrées 1 à 7 ou Élément), '
		f'jouable à la taverne de <b>Hugo</b> (Valcreux) et à l\'auberge de <b>Bertille</b> (Relais du Vieux Pont). '
		f'Difficulté : <b>Moyenne</b> · Récompense : <b>10 à 30 pièces</b> + 1 carte illustrée souvenir à la 1ère victoire.</div>'
		f'<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:10px;margin-top:10px">{"".join(blocs_styles)}</div>'
		f'<h4 style="margin:12px 0 6px;font-size:14px;color:{OR}">Les 4 adversaires (proposé par Claude)</h4>'
		f'<div style="display:grid;grid-template-columns:repeat(2,1fr);gap:8px">{cartes_adv}</div></details>'
	)


# Assemble l'écran 960 x 540 et le comparatif dos/faces en dessous.
def _vue_complete(maquette: str, ouvert: bool = False) -> str:
	cadre = f'<div class="cadre"><div class="echelle">{maquette}</div></div>'   # Met l'écran à l'échelle de la page.
	return cadre + _comparatif_html(ouvert=ouvert)                           # Ajoute le comparatif dos/faces dessous.


# Renvoie la page « Mini-jeu : Les Sept Couronnes » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C.
		"id": "minijeu_sept_couronnes",                                      # Clé unique de la page dans le site des choix.
		"nom": "Mini-jeu : Les Sept Couronnes",                              # Nom court dans la liste du site.
		"titre": "Mini-jeu : Les Sept Couronnes (proposé par Claude)",       # Grand titre en haut de la page.
		"intro": (                                                           # Explication claire du mini-jeu et du choix pour Issouf.
			"Jeu de cartes de l'auberge en 3 manches (proposé par Claude dans la bible) : "
			"cartes chiffrées de 1 à 7 ou cartes Élément contre Hugo, Bertille, Jin et Fenouil. "
			"Voici 3 styles de plateau, de dos et de faces de cartes (A, B, C) — tu peux les mélanger "
			"(par exemple : plateau A + dos B + faces C)."
		),
		"choisir": [                                                         # Les trois propositions de plateau et cartes.
			p(
				"A",
				"Table bois sombre & cartes blasonnées",
				"Ce qui est bien : très lisible, on voit d'un coup d'œil les 3 manches, les chiffres et les éléments. "
				"Ce qui est moins bien : plateau un peu sobre.",
				_vue_complete(_maquette_a(), ouvert=True),
			),
			p(
				"B",
				"Tapis vert de taverne & cartes parchemin clair",
				"Ce qui est bien : ambiance taverne très chaleureuse, cartes claires très contrastées et pioche visible. "
				"Ce qui est moins bien : les cartes claires tranchent avec les menus sombres du jeu.",
				_vue_complete(_maquette_b()),
			),
			p(
				"C",
				"Plateau ardoise tactique & aide élémentaire",
				"Ce qui est bien : mémo des avantages élémentaires toujours visible et rappel des cartes souvenir. "
				"Ce qui est moins bien : écran un peu plus chargé.",
				_vue_complete(_maquette_c()),
			),
		],
	}]
