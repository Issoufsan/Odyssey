# choix_minijeu_caisses_runes_1812.py : maquettes du 18/12 pour « Mini-jeu : Les Caisses à Runes » (propositions A, B, C).

import html                                                                  # Pour protéger les textes affichés dans les cartes HTML.
import fabriquer_choix as f                                                  # Couleurs, icônes et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "minijeu_caisses_runes"                            # Dossier cible des images copiées pour cette page.
CAPTURE_FOND = f.RACINE / "captures" / "tirer" / "bas_ecran_f20.png"         # Vraie capture du jeu utilisée comme fond d'ambiance.
DOSSIER_HEROS = f.LPC / "personnages" / "hero1" / "standard" / "idle"        # Dossier des calques LPC immobiles du héros.
DOSSIER_DONJON = f.LPC / "donjons" / "coffres_cles_grille"                   # Dossier des vrais sprites de grille, coffre et clé.

NOIR = "#120f1a"                                                             # Fond opaque des fenêtres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.95)"                                              # Fond légèrement transparent (StyleMenu.FOND).
VOILE = "rgba(10, 7, 16, 0.68)"                                              # Voile sombre posé sur la capture du jeu.
BORD_OR = "#dab867"                                                          # Bord doré d'une fenêtre (StyleMenu.BORD_OR).
OR = "#f2cc73"                                                               # Or vif des titres et du choix actif (StyleMenu.OR_VIF).
CASE = "#1c1726"                                                             # Fond d'une case ou d'un panneau (StyleMenu.CASE).
CASE_VIVE = "#251d33"                                                        # Fond d'une case sélectionnée (StyleMenu.CASE_VIVE).
BORD = "#3d3350"                                                             # Bord discret d'un encadré (StyleMenu.BORD).
TEXTE = "#ebe6d9"                                                            # Texte principal (StyleMenu.TEXTE).
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire (StyleMenu.TEXTE_PALE).
VERT = "#9ee88c"                                                             # Vert des repères positifs et runes activées (StyleMenu.VERT).
BLEU = "#6ec8f5"                                                             # Bleu des runes d'eau et de cristal.
ROUGE = "#e05a5a"                                                            # Rouge des grilles fermées et des avertissements.

ICONES_RPG = (                                                               # Icônes RPG du jeu copiées pour les runes, caisses et récompenses.
	"E_Wood01",                                                              # Caisse en bois à pousser ou tirer.
	"S_Earth01",                                                             # Rune de Terre (Crypte des Racines).
	"S_Water01",                                                             # Rune d'Eau (Puits aux Rats).
	"S_Light01",                                                             # Rune de Lumière (Mine Chantante).
	"S_Fire01",                                                              # Rune de Feu (scellement secondaire).
	"I_Rock03",                                                              # Minerai de fer du Val (récompense Crypte).
	"I_Water",                                                               # Eau de source de Pierrelune (récompense Puits).
	"I_Crystal01",                                                           # Poudre de cristal chantant (récompense Mine).
	"I_Leaf",                                                                # Plante / mousse pour décorer les salles (jamais vides).
	"I_C_Mushroom",                                                          # Champignon luminescent des grottes et cryptes.
	"I_Chest01",                                                             # Icône de coffre de récompense.
)

SPRITES_DONJON = (                                                           # Vrais sprites de donjon copiés depuis lpc/donjons/.
	"gate_0.png",                                                            # Grille de donjon qui se débloque quand les runes s'allument.
	"chest_squared.png",                                                     # Coffre carré contenant la récompense derrière la grille.
	"key0.png",                                                              # Clé runique affichée en repère de déblocage.
)

RUNES_SYMBOLES = (                                                           # Les 4 symboles runiques utilisés sur les dalles et caisses.
	("Rune de Terre", "S_Earth01", "#9ee88c", "Crypte des Racines", "S'allume en vert mousse quand la caisse recouvre la dalle."),
	("Rune d'Eau", "S_Water01", "#6ec8f5", "Puits aux Rats", "S'allume en bleu clair et fait vibrer la grille du canal."),
	("Rune de Lumière", "S_Light01", "#f2cc73", "Mine Chantante", "S'allume en or vif avec un tintement de cristal."),
	("Rune de Feu", "S_Fire01", "#e05a5a", "Sceau bonus", "Optionnel : indique une caisse lourde à pousser à deux."),
)

SALLES_BIBLE = (                                                             # Les 3 salles optionnelles de la bible (proposé par Claude).
	("Crypte des Racines", "Moyenne", "2 caisses · 2 dalles Terre", "I_Rock03", "Minerai de fer du Val",
	 "Murs de pierre couverts de racines et champignons, couloirs larges de 2 cases pour contourner les caisses."),
	("Puits aux Rats", "Moyenne à Difficile", "3 caisses · 3 dalles Eau", "I_Water", "Eau de source de Pierrelune",
	 "Dalles humides, flaques et mousses partout autour de la grille ; il faut tirer une caisse coincée près du mur."),
	("Mine Chantante", "Difficile", "3 caisses · 3 dalles Lumière", "I_Crystal01", "2 Poudres de cristal chantant",
	 "Veines de cristal et lanternes : deux caisses doivent être alignées avant d'ouvrir la grande grille."),
)


# Copie les vraies images du jeu (capture, sprite LPC du héros, sprites de donjon et icônes RPG).
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	if CAPTURE_FOND.exists():                                                # Vérifie que la capture du jeu existe dans captures/.
		(DOSSIER_DEST / "fond_jeu.png").write_bytes(CAPTURE_FOND.read_bytes())   # Copie le fond du jeu vers le site des choix.
	if DOSSIER_HEROS.exists():                                               # Vérifie que le dossier LPC du héros existe.
		f.sprite_dossier(DOSSIER_HEROS, DOSSIER_DEST / "heros.png", rangee=2, taille=128)   # Fabrique le sprite net du héros de face.
	for nom in SPRITES_DONJON:                                               # Parcourt les sprites de grille, coffre et clé.
		src = DOSSIER_DONJON / nom                                           # Chemin source dans lpc/donjons/coffres_cles_grille/.
		if src.exists():                                                     # Vérifie que le sprite existe avant de le copier.
			(DOSSIER_DEST / nom).write_bytes(src.read_bytes())               # Copie le sprite vers images/minijeu_caisses_runes/.
	for nom in ICONES_RPG:                                                   # Parcourt chaque icône RPG utilisée dans les maquettes.
		src = f.ICONES_JEU / f"{nom}.png"                                    # Chemin source dans le pack d'icônes du jeu.
		if src.exists():                                                     # Vérifie que l'icône existe bien avant copie.
			(DOSSIER_DEST / f"{nom}.png").write_bytes(src.read_bytes())      # Copie l'icône nette vers le dossier de la page.


# Renvoie une balise image pixelisée vers un fichier copié dans images/minijeu_caisses_runes/.
def _img(nom: str, taille: int = 32, extra: str = "") -> str:
	fichier = nom if nom.endswith(".png") else f"{nom}.png"                  # Ajoute .png si seul le nom de base est donné.
	return (                                                                 # Image nette sans flou de mise à l'échelle.
		f'<img src="images/minijeu_caisses_runes/{fichier}" alt="" '
		f'style="width:{taille}px;height:{taille}px;image-rendering:pixelated;flex-shrink:0;{extra}">'
	)


# Renvoie le fond du jeu en 960 x 540 recouvert du voile sombre.
def _decor(contenu: str) -> str:
	fond_img = (                                                             # Vraie capture du jeu étirée dans le cadre 960 x 540.
		'<img src="images/minijeu_caisses_runes/fond_jeu.png" alt="Décor du jeu" '
		'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;image-rendering:pixelated">'
	)
	voile = f'<div style="position:absolute;inset:0;background:{VOILE}"></div>'   # Voile sombre derrière la fenêtre du mini-jeu.
	return f.ecran(fond_img + voile + contenu, NOIR, voile=False)          # Assemble l'écran sans double voile.


# Dessine l'en-tête commun du mini-jeu (titre + mention proposé par Claude + badge de salle).
def _entete(sous_titre: str, salle: str, nb_ok: int, nb_total: int) -> str:
	coul_ok = VERT if nb_ok == nb_total else OR                              # Vert si toutes les dalles sont allumées, or sinon.
	return (                                                                 # Bandeau haut avec titre doré et compteur de dalles.
		f'<div style="display:flex;justify-content:space-between;align-items:center;'
		f'padding-bottom:8px;border-bottom:1px solid {BORD}">'
		f'<div><b style="font-size:16px;color:{OR}">Les Caisses à Runes</b> '
		f'<span style="font-size:11px;color:{TEXTE_PALE}">(proposé par Claude) · {html.escape(sous_titre)}</span></div>'
		f'<div style="display:flex;align-items:center;gap:8px">'
		f'<span style="font-size:12px;color:{TEXTE_PALE}">{html.escape(salle)}</span>'
		f'<span style="padding:3px 9px;background:{CASE};border:1px solid {coul_ok};border-radius:6px;'
		f'font-size:12px;font-weight:700;color:{coul_ok}">Runes : {nb_ok}/{nb_total}</span></div></div>'
	)


# Dessine la barre du bas avec les touches de jeu (pousser, tirer, annuler, recommencer).
def _pied(aide: str, etat_grille: str, ouvert: bool) -> str:
	coul = VERT if ouvert else ROUGE                                         # Vert quand la grille est ouverte, rouge sinon.
	return (                                                                 # Bandeau bas discret avec touches et état de la grille.
		f'<div style="display:flex;justify-content:space-between;align-items:center;'
		f'font-size:12px;color:{TEXTE_PALE};padding-top:6px;border-top:1px solid {BORD}">'
		f'<span>{html.escape(aide)}</span>'
		f'<span style="color:{coul};font-weight:700">{html.escape(etat_grille)}</span></div>'
	)


# Dessine une case de la grille de puzzle (mur, plante, dalle runique, caisse, héros, grille, coffre).
def _case_grille(code: str, taille: int, rune_ic: str, rune_coul: str, fond_sol: str, mur_coul: str) -> str:
	style_base = (                                                           # Gabarit carré centré pour chaque case de la grille.
		f"width:{taille}px;height:{taille}px;display:flex;align-items:center;justify-content:center;"
		f"position:relative;border-radius:4px;box-sizing:border-box;"
	)
	if code == "#":                                                          # Mur de pierre épais du donjon.
		return f'<div style="{style_base}background:{mur_coul};border:1px solid #100d17;box-shadow:inset 0 2px 0 rgba(255,255,255,0.08)"></div>'
	if code == "P":                                                          # Plante ou champignon de décor (jamais de carte vide).
		ic = "I_C_Mushroom" if taille >= 38 else "I_Leaf"                    # Alterne champignon et feuille selon la taille.
		return (                                                             # Sol décoré d'une plante luminescente.
			f'<div style="{style_base}background:{fond_sol};border:1px solid {BORD}">'
			f'{_img(ic, int(taille * 0.62))}</div>'
		)
	if code == "F":                                                          # Touffe d'herbe ou racine sur le bord du passage.
		return (                                                             # Sol décoré de racines et feuilles.
			f'<div style="{style_base}background:{fond_sol};border:1px solid {BORD}">'
			f'{_img("I_Leaf", int(taille * 0.58))}</div>'
		)
	if code == "D":                                                          # Dalle runique éteinte (État A : attend une caisse).
		return (                                                             # Case sombre avec rune discrète en attente.
			f'<div style="{style_base}background:#151a28;border:2px dashed {rune_coul}">'
			f'{_img(rune_ic, int(taille * 0.56), "opacity:0.7")}</div>'
		)
	if code == "O":                                                          # Dalle runique allumée (État B : caisse posée dessus).
		return (                                                             # Caisse posée sur la dalle avec halo lumineux.
			f'<div style="{style_base}background:#1f3324;border:2px solid {VERT};box-shadow:0 0 8px {VERT}">'
			f'{_img("E_Wood01", int(taille * 0.66))}'
			f'<span style="position:absolute;bottom:1px;right:2px;font-size:10px;font-weight:700;color:{VERT}">✓</span></div>'
		)
	if code == "C":                                                          # Caisse en bois à pousser ou tirer.
		return (                                                             # Sol avec caisse en bois bien visible.
			f'<div style="{style_base}background:{fond_sol};border:1px solid {BORD}">'
			f'<div style="width:{int(taille*0.78)}px;height:{int(taille*0.78)}px;background:#4a321d;'
			f'border:2px solid #c79a5b;border-radius:4px;display:flex;align-items:center;justify-content:center">'
			f'{_img("E_Wood01", int(taille * 0.56))}</div></div>'
		)
	if code == "H":                                                          # Héros prêt à pousser ou tirer la caisse.
		return (                                                             # Sol avec vrai sprite LPC du héros centré.
			f'<div style="{style_base}background:{fond_sol};border:1px solid {OR}">'
			f'{_img("heros", int(taille * 0.88))}</div>'
		)
	if code == "G":                                                          # Grille fermée bloquant l'accès au coffre (État A).
		return (                                                             # Vraie grille du jeu teintée rouge discret.
			f'<div style="{style_base}background:#2b161b;border:2px solid {ROUGE}">'
			f'{_img("gate_0", int(taille * 0.78))}</div>'
		)
	if code == "U":                                                          # Grille débloquée et ouverte (État B).
		return (                                                             # Passage ouvert avec repère vert positif.
			f'<div style="{style_base}background:#192b1e;border:2px dashed {VERT}">'
			f'<span style="font-size:11px;font-weight:700;color:{VERT}">OUVERT</span></div>'
		)
	if code == "T":                                                          # Coffre de récompense derrière la grille.
		return (                                                             # Vrai sprite de coffre carré du donjon.
			f'<div style="{style_base}background:{fond_sol};border:1px solid {BORD_OR}">'
			f'{_img("chest_squared", int(taille * 0.76))}</div>'
		)
	return f'<div style="{style_base}background:{fond_sol};border:1px solid {BORD}"></div>'   # Case de sol libre (passage large).


# Dessine une grille complète à partir d'une liste de chaînes (une chaîne par ligne).
def _grille_puzzle(plan: tuple, taille: int, rune_ic: str, rune_coul: str, fond_sol: str = "#221d2d", mur_coul: str = "#383047") -> str:
	lignes_html = []                                                         # Stocke chaque rangée de la grille.
	for rangee in plan:                                                      # Parcourt les rangées du plan.
		cases = "".join(                                                     # Construit toutes les cases de la rangée.
			_case_grille(c, taille, rune_ic, rune_coul, fond_sol, mur_coul) for c in rangee
		)
		lignes_html.append(f'<div style="display:flex;gap:3px">{cases}</div>')   # Aligne les cases horizontalement.
	return (                                                                 # Encadre la grille avec un fond sombre propre.
		f'<div style="display:inline-flex;flex-direction:column;gap:3px;padding:8px;'
		f'background:{NOIR};border:2px solid {BORD};border-radius:8px">{"".join(lignes_html)}</div>'
	)


# Dessine le panneau comparatif État A (avant) et État B (après) avec légende claire.
def _panneau_etats_ab(rune_ic: str, rune_nom: str, rune_coul: str, recompense_ic: str, recompense_nom: str) -> str:
	etat_a = (                                                               # Bloc État A : dalle éteinte et grille verrouillée.
		f'<div style="background:{CASE};border:1px solid {ROUGE};border-radius:6px;padding:8px 10px;'
		f'display:flex;flex-direction:column;gap:6px">'
		f'<div style="display:flex;justify-content:space-between;align-items:center">'
		f'<b style="font-size:12px;color:{ROUGE}">ÉTAT A · Avant</b>'
		f'<span style="font-size:11px;color:{TEXTE_PALE}">Grille fermée</span></div>'
		f'<div style="display:flex;align-items:center;gap:8px">'
		f'<div style="width:34px;height:34px;background:#151a28;border:2px dashed {rune_coul};border-radius:5px;'
		f'display:flex;align-items:center;justify-content:center">{_img(rune_ic, 22, "opacity:0.7")}</div>'
		f'<span style="color:{TEXTE_PALE}">→</span>'
		f'<div style="width:34px;height:34px;background:#2b161b;border:1px solid {ROUGE};border-radius:5px;'
		f'display:flex;align-items:center;justify-content:center">{_img("gate_0", 24)}</div>'
		f'<div style="font-size:11px;color:{TEXTE_PALE};line-height:1.3">Dalle {html.escape(rune_nom)} éteinte :<br>la grille bloque le coffre.</div>'
		f'</div></div>'
	)
	etat_b = (                                                               # Bloc État B : caisse posée, rune allumée, grille ouverte.
		f'<div style="background:{CASE_VIVE};border:1px solid {VERT};border-radius:6px;padding:8px 10px;'
		f'display:flex;flex-direction:column;gap:6px">'
		f'<div style="display:flex;justify-content:space-between;align-items:center">'
		f'<b style="font-size:12px;color:{VERT}">ÉTAT B · Caisse posée</b>'
		f'<span style="font-size:11px;color:{VERT}">Grille ouverte !</span></div>'
		f'<div style="display:flex;align-items:center;gap:8px">'
		f'<div style="width:34px;height:34px;background:#1f3324;border:2px solid {VERT};border-radius:5px;'
		f'display:flex;align-items:center;justify-content:center">{_img("E_Wood01", 24)}</div>'
		f'<span style="color:{VERT}">→</span>'
		f'<div style="width:34px;height:34px;background:#192b1e;border:1px solid {VERT};border-radius:5px;'
		f'display:flex;align-items:center;justify-content:center">{_img("chest_squared", 24)}</div>'
		f'<div style="font-size:11px;color:{TEXTE};line-height:1.3">Rune allumée :<br>accès à {html.escape(recompense_nom)}.</div>'
		f'</div></div>'
	)
	recompense = (                                                           # Encart rappelant la récompense de la salle.
		f'<div style="background:{CASE};border:1px solid {BORD_OR};border-radius:6px;padding:7px 10px;'
		f'display:flex;align-items:center;gap:8px">'
		f'{_img(recompense_ic, 26)}'
		f'<div style="font-size:11px;line-height:1.3"><b style="color:{OR}">Récompense</b><br>'
		f'<span style="color:{TEXTE}">{html.escape(recompense_nom)}</span></div></div>'
	)
	return f'<div style="display:flex;flex-direction:column;gap:8px">{etat_a}{etat_b}{recompense}</div>'   # Empile État A, État B et récompense.


# Dessine la proposition A : grille pierre & mousse (Crypte des Racines) + États A / B côte à côte.
def _maquette_a() -> str:
	plan_a = (                                                               # Salle de la Crypte : passages larges, plantes partout, 1 rune déjà posée.
		"#PF#T#P#",                                                          # Haut : coffre protégé et bordure de plantes.
		"#..#G#.#",                                                          # Grille fermée devant le coffre.
		"#P.O.D.#",                                                          # Dalle O déjà allumée (État B) et dalle D libre (État A).
		"#..C.H.#",                                                          # Héros devant la deuxième caisse à pousser.
		"#F....P#",                                                          # Large couloir de contournement avec racines.
		"########",                                                          # Mur sud de la salle.
	)
	grille = _grille_puzzle(plan_a, 44, "S_Earth01", VERT, "#212620", "#3b3a36")   # Grille aux tons pierre et mousse.
	panneau = _panneau_etats_ab("S_Earth01", "Terre", VERT, "I_Rock03", "Minerai de fer du Val")   # Panneau États A / B à droite.
	fenetre = (                                                              # Fenêtre centrée aux couleurs StyleMenu.
		f'<div style="position:absolute;left:36px;right:36px;top:24px;bottom:24px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:14px 16px;'
		f'display:flex;flex-direction:column;gap:10px">'
		f'{_entete("A : Grille pierre & mousse + États A / B", "Crypte des Racines", 1, 2)}'
		f'<div style="display:grid;grid-template-columns:auto 1fr;gap:16px;align-items:center;flex:1">'
		f'{grille}{panneau}</div>'
		f'{_pied("Flèches : bouger · Maintenir E : pousser / tirer · R : recommencer", "Grille : fermée (1 rune restante)", False)}</div>'
	)
	return _decor(fenetre)                                                   # Renvoie la scène A complète.


# Dessine la proposition B : grille tactique + sélecteur des 4 symboles runiques et États A / B.
def _maquette_b() -> str:
	plan_b = (                                                               # Salle du Puits aux Rats : 3 dalles d'Eau, flaques et champignons.
		"###T###",                                                           # Coffre derrière le passage central.
		"#P.U.P#",                                                           # Grille ouverte (État B complet) encadrée de mousse.
		"#..O..#",                                                           # Dalle centrale allumée.
		"#O.H.O#",                                                           # Héros entre deux caisses déjà placées sur les dalles.
		"#F...F#",                                                           # Large passage sud décoré de plantes.
		"#######",                                                           # Mur sud du Puits aux Rats.
	)
	grille = _grille_puzzle(plan_b, 42, "S_Water01", BLEU, "#18222d", "#2c3645")   # Grille ardoise humide du Puits aux Rats.
	cartes_runes = []                                                        # Liste des 4 symboles runiques affichés à droite.
	for i, (nom, ic, coul, lieu, desc) in enumerate(RUNES_SYMBOLES):         # Parcourt les 4 runes du jeu.
		actif = i == 1                                                       # Met en avant la Rune d'Eau du Puits aux Rats.
		cartes_runes.append(                                                 # Carte compacte pour chaque symbole runique.
			f'<div style="display:flex;align-items:center;gap:8px;padding:6px 8px;border-radius:6px;'
			f'background:{CASE_VIVE if actif else CASE};border:1px solid {coul if actif else BORD}">'
			f'{_img(ic, 26)}'
			f'<div style="min-width:0;flex:1">'
			f'<div style="font-size:12px;font-weight:700;color:{coul}">{html.escape(nom)} · {html.escape(lieu)}</div>'
			f'<div style="font-size:11px;color:{TEXTE_PALE}">{html.escape(desc)}</div></div></div>'
		)
	bandeau_ab = (                                                           # Barre résumant la bascule État A -> État B.
		f'<div style="display:flex;justify-content:space-between;align-items:center;padding:6px 10px;'
		f'background:{CASE};border:1px solid {VERT};border-radius:6px;font-size:11px">'
		f'<span style="color:{ROUGE}">État A : 0/3 dalles → grille fermée</span>'
		f'<span style="color:{VERT};font-weight:700">État B : 3/3 dalles → grille ouverte !</span></div>'
	)
	droite = f'<div style="display:flex;flex-direction:column;gap:6px">{"".join(cartes_runes)}{bandeau_ab}</div>'   # Colonne droite complète.
	fenetre = (                                                              # Fenêtre centrée avec grille à gauche et runes à droite.
		f'<div style="position:absolute;left:36px;right:36px;top:24px;bottom:24px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:14px 16px;'
		f'display:flex;flex-direction:column;gap:10px">'
		f'{_entete("B : Dalles runiques & États A / B", "Puits aux Rats", 3, 3)}'
		f'<div style="display:grid;grid-template-columns:auto 1fr;gap:16px;align-items:center;flex:1">'
		f'{grille}{droite}</div>'
		f'{_pied("E : tirer / pousser · Z : annuler un coup · R : recommencer", "Grille : OUVERTE (coffre accessible)", True)}</div>'
	)
	return _decor(fenetre)                                                   # Renvoie la scène B complète.


# Dessine la proposition C : grande salle immersive (Mine Chantante) avec mini-vignette État A / B.
def _maquette_c() -> str:
	plan_c = (                                                               # Grande salle de la Mine Chantante avec larges couloirs.
		"#PF#T#FP#",                                                         # Haut : coffre et plantes autour des piliers.
		"#..#G#..#",                                                         # Grille fermée au centre.
		"#P.O.D.P#",                                                         # Une rune allumée (O) et deux dalles en attente (D).
		"#..C.H.D#",                                                         # Héros entre une caisse à pousser et la 3e dalle.
		"#F.C...P#",                                                         # Large espace pour tirer sans se coincer contre un mur.
		"#########",                                                         # Mur sud de la mine.
	)
	grille = _grille_puzzle(plan_c, 46, "S_Light01", OR, "#1f1a2b", "#3a314d")   # Grande grille centrée de la Mine Chantante.
	mini_ab = (                                                              # Encart compact en bas à droite montrant État A vs État B.
		f'<div style="display:flex;flex-direction:column;gap:6px;width:230px">'
		f'<div style="background:{CASE};border:1px solid {BORD};border-radius:6px;padding:8px">'
		f'<div style="font-size:12px;font-weight:700;color:{OR};margin-bottom:4px">Règle simple</div>'
		f'<div style="font-size:11px;color:{TEXTE_PALE};line-height:1.35">'
		f'Pousse ou tire les caisses sur les dalles lumineuses. Passages larges pour contourner.</div></div>'
		f'<div style="background:{CASE};border:1px solid {ROUGE};border-radius:6px;padding:7px 9px;font-size:11px">'
		f'<b style="color:{ROUGE}">État A</b> : dalle éteinte → {_img("gate_0", 16)} fermée</div>'
		f'<div style="background:{CASE_VIVE};border:1px solid {VERT};border-radius:6px;padding:7px 9px;font-size:11px">'
		f'<b style="color:{VERT}">État B</b> : rune allumée → {_img("I_Crystal01", 16)} ouvert</div></div>'
	)
	fenetre = (                                                              # Fenêtre centrée mettant la grande grille en avant.
		f'<div style="position:absolute;left:36px;right:36px;top:24px;bottom:24px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:14px 16px;'
		f'display:flex;flex-direction:column;gap:10px">'
		f'{_entete("C : Grande grille immersive + mini État A / B", "Mine Chantante", 1, 3)}'
		f'<div style="display:flex;justify-content:center;align-items:center;gap:18px;flex:1">'
		f'{grille}{mini_ab}</div>'
		f'{_pied("Flèches : pousser / tirer · Z : annuler · R : réinitialiser la salle", "Grille : fermée (2 runes restantes)", False)}</div>'
	)
	return _decor(fenetre)                                                   # Renvoie la scène C complète.


# Construit la fiche détaillée sous la maquette (3 salles de la bible, symboles, règles d'Issouf).
def _fiche_bible_html(ouvert: bool = False) -> str:
	cartes_salles = []                                                       # Construit une carte pour chacune des 3 salles optionnelles.
	for lieu, diff, nb, ic, rec, desc in SALLES_BIBLE:                       # Parcourt les 3 salles de bible/ch1_secrets_minijeux.md.
		cartes_salles.append(                                                # Carte claire avec icône de récompense et difficulté.
			f'<div style="background:{CASE};border:1px solid {BORD_OR};border-radius:8px;padding:10px;'
			f'display:flex;flex-direction:column;gap:6px">'
			f'<div style="display:flex;align-items:center;gap:8px">'
			f'{_img(ic, 28)}'
			f'<div><div style="font-size:14px;font-weight:700;color:{OR}">{html.escape(lieu)}</div>'
			f'<div style="font-size:11px;color:{TEXTE_PALE}">{html.escape(diff)} · {html.escape(nb)} · proposé par Claude</div></div></div>'
			f'<div style="font-size:12px;color:{TEXTE};line-height:1.35">{html.escape(desc)}</div>'
			f'<div style="font-size:12px;color:{VERT};font-weight:700">Récompense : {html.escape(rec)}</div></div>'
		)
	regles = (                                                               # Rappel explicite des règles d'Issouf appliquées aux salles.
		f'<div style="margin-top:10px;padding:8px 10px;background:{CASE};border:1px solid {BORD};'
		f'border-radius:6px;font-size:12px;color:{TEXTE_PALE};line-height:1.4">'
		f'<b style="color:{OR}">Règles d\'Issouf respectées :</b> cartes et salles jamais vides (plantes, champignons et décor partout), '
		f'passages larges pour contourner les caisses (comme les rues larges des quartiers), '
		f'et mention explicite « proposé par Claude » sur tout ce qui vient de la bible.</div>'
	)
	etat = " open" if ouvert else ""                                         # Ouvre d'office sur la proposition A.
	return (                                                                 # Bloc dépliable sous l'écran 960 x 540.
		f'<details{etat} style="margin-top:12px;background:{NOIR};border:1px solid {BORD_OR};'
		f'border-radius:8px;padding:10px 14px">'
		f'<summary style="cursor:pointer;font-size:14px;font-weight:700;color:{OR}">'
		f'Les 3 salles de Caisses à Runes (proposé par Claude) — bible/ch1_secrets_minijeux.md</summary>'
		f'<div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(250px,1fr));gap:10px;margin-top:10px">'
		f'{"".join(cartes_salles)}</div>{regles}</details>'
	)


# Assemble la maquette 960 x 540 puis la fiche des 3 salles de la bible.
def _vue_complete(maquette: str, ouvert: bool = False) -> str:
	cadre = f'<div class="cadre"><div class="echelle">{maquette}</div></div>'   # Réduit l'écran 960 x 540 à la page.
	return cadre + _fiche_bible_html(ouvert=ouvert)                          # Place la fiche des salles juste en dessous.


# Renvoie la page « Mini-jeu : Les Caisses à Runes » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C.
		"id": "minijeu_caisses_runes",                                       # Clé unique de la page dans le site des choix.
		"nom": "Mini-jeu : Les Caisses à Runes",                             # Nom court dans la liste du site.
		"titre": "Mini-jeu : Les Caisses à Runes (proposé par Claude)",      # Grand titre précisant l'origine dans la bible.
		"intro": (                                                           # Explication courte pour Issouf (peut tout mélanger).
			"Énigmes optionnelles (proposées par Claude dans la bible) : pousser et tirer des caisses "
			"case par case sur des dalles lumineuses pour passer de l'État A (grille fermée) à l'État B "
			"(grille débloquée) dans 3 salles décorées de plantes et aux passages larges. "
			"Choisis A, B ou C — ou mélange les éléments qui te plaisent."
		),
		"choisir": [                                                         # Les trois propositions A, B, C à comparer.
			p(
				"A",
				"Grille pierre & mousse + États A / B",
				"Ce qui est bien : on voit d'un coup la grille avec le vrai héros et les États A (fermé) / B (ouvert) à droite. "
				"Ce qui est moins bien : les symboles des autres salles ne sont pas affichés ici.",
				_vue_complete(_maquette_a(), ouvert=True),
			),
			p(
				"B",
				"Dalles runiques & États A / B",
				"Ce qui est bien : montre les 4 symboles runiques (Terre, Eau, Lumière, Feu) et le passage État A → État B. "
				"Ce qui est moins bien : panneau de droite plus dense pendant qu'on réfléchit.",
				_vue_complete(_maquette_b()),
			),
			p(
				"C",
				"Grande grille immersive + mini État A / B",
				"Ce qui est bien : grande grille bien lisible au centre avec beaucoup d'air et rappel court des états A / B. "
				"Ce qui est moins bien : moins d'explications visuelles sur les récompenses.",
				_vue_complete(_maquette_c()),
			),
		],
	}]
