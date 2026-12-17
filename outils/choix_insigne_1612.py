# choix_insigne_1612.py : maquettes du 16/12 pour l'insigne de maîtrise d'une arme (propositions A, B, C).

import fabriquer_choix as f                                              # Couleurs, chemins et gabarits communs du site des choix.
import choix_menus_1612 as m                                             # Pièces visuelles, dossier d'images et styles menus16-*.
from PIL import Image                                                    # Copier les icônes du jeu vers le dossier du site.

OR2, CASE, BORD = f.OR2, f.CASE, f.BORD                                  # Couleurs dorées, fond de case et bordure du menu.
ICONES = (                                                               # Armes et médailles copiées depuis assets/.
	"W_Sword001", "W_Dagger001", "W_Bow01", "W_Sword005",
	"Ac_Medal01", "Ac_Medal02", "Ac_Medal03",
)
ETATS = (                                                                # Les quatre états affichés dans la rangée de grandes cases.
	("Débutant", 1, False),
	("Prêt pour Confirmé", 2, True),
	("Confirmé", 2, False),
	("Maître", 3, False),
)
ARMES_QUALITES = (                                                       # Les quatre lignes qualité / arme pour la page insigne_v2.
	("W_Sword001", "Commune"),
	("W_Dagger001", "Atypique"),
	("W_Bow01", "Rare"),
	("W_Sword005", "Épique"),
)
CADRES_C = {                                                             # Couleurs de cadre et de gemme par niveau pour la proposition C.
	1: ("#b87333", "#e39d5c", "rgba(184,115,51,.35)"),                   # Niveau 1 : bronze chaud.
	2: ("#c4ccd8", "#eef4ff", "rgba(196,204,216,.35)"),                  # Niveau 2 : argent clair.
	3: ("#e8b948", "#fff0a8", "rgba(232,185,72,.42)"),                   # Niveau 3 : or brillant.
}


# Recolore une image pixel art selon un dégradé métallique (argent, bronze ou gris éteint) en gardant les contours noirs.
def _recolorer_figure(src: Image.Image, palette: str) -> Image.Image:
	img = src.copy()                                                     # Copie l'image source pour ne pas la modifier en place.
	px = img.load()                                                      # Accès direct aux pixels RGBA.
	w, h = img.size                                                      # Dimensions de la grille pixel art.
	for y in range(h):                                                   # Parcourt chaque ligne de pixels.
		for x in range(w):                                               # Parcourt chaque colonne de pixels.
			r, g, b, a = px[x, y]                                        # Lit la couleur et l'opacité du pixel.
			if a == 0:                                                   # Ignore les pixels transparents.
				continue
			if max(r, g, b) < 55:                                        # Conserve les contours sombres très nets.
				px[x, y] = (18, 18, 24, 255) if palette != "bronze" else (26, 15, 10, 255)
				continue
			lum = (0.299 * r + 0.587 * g + 0.114 * b - 40.0) / 215.0     # Calcule la luminosité normalisée du pixel doré.
			t = max(0.0, min(1.0, lum))                                  # Borne le facteur entre 0 et 1.
			if palette == "bronze":                                      # Bronze chaud pour le niveau Débutant.
				px[x, y] = (int(115 + 130 * t), int(60 + 105 * t), int(28 + 65 * t), 255)
			elif palette == "argent":                                    # Argent clair bleuté pour le niveau Confirmé.
				px[x, y] = (int(95 + 160 * t), int(105 + 150 * t), int(125 + 130 * t), 255)
			else:                                                        # Gris moyen (#8a8794 en clair) à opacité pleine pour l'état éteint.
				px[x, y] = (int(82 + 56 * t), int(80 + 55 * t), int(90 + 58 * t), 255)
	return img                                                           # Renvoie l'image recolorée.


MOTIF_AILE = (                                                           # Motif pixel par pixel de l'aile gauche (3 plumes, 14 x 9).
	".####.........",
	"#CCGG###......",
	"#CGGGGGG####..",
	".#OOGGGGGGGG##",
	"..##OOOGGGGOOG",
	"...#CGOOOOOODD",
	"....###OODDDD#",
	"......#GOD###.",
	".......###....",
)
COULEURS_AILE = {                                                        # Palette or et contour sombre reprise d'Ac_Medal01.
	"#": (18, 18, 24, 255),                                              # Contour sombre.
	"C": (255, 248, 200, 255),                                           # Reflet crème clair.
	"G": (255, 212, 36, 255),                                            # Or vif.
	"O": (235, 148, 16, 255),                                            # Or orangé moyen.
	"D": (190, 96, 12, 255),                                             # Ambre foncé sous les plumes.
}
HAUTEURS_NATIVES = {1: 12, 2: 26, 3: 32}                                 # Hauteur recadrée (en pixels d'origine) de chaque figure.


# Recadre une figure sur ses pixels visibles (getbbox) puis l'enregistre agrandie 3x sans flou.
def _sauver_figure(img: Image.Image, nom: str) -> None:
	cadree = img.crop(img.getbbox())                                     # Enlève les marges transparentes autour de la figure.
	w, h = cadree.size                                                   # Dimensions exactes en pixels d'origine.
	cadree.resize((w * 3, h * 3), Image.NEAREST).save(m.DOSSIER / f"{nom}.png")


# Pose de grandes ailes à 3 plumes de chaque côté du haut de la croix d'or (Maître).
def _ajouter_grandes_ailes(src: Image.Image) -> Image.Image:
	toile = Image.new("RGBA", (40, 35), (0, 0, 0, 0))                    # Toile élargie pour loger des ailes deux fois plus larges.
	toile.paste(src, (4, 3))                                             # Colle la croix d'origine centrée horizontalement.
	px = toile.load()                                                    # Accès direct aux pixels de la toile.
	for y in range(3, 10):                                               # Efface les petites ailes d'origine de part et d'autre du haut.
		for x in range(4, 18):                                           # Côté gauche de la gemme centrale.
			px[x, y] = (0, 0, 0, 0)
		for x in range(22, 36):                                          # Côté droit de la gemme centrale.
			px[x, y] = (0, 0, 0, 0)
	for dy, ligne in enumerate(MOTIF_AILE):                              # Dessine chaque ligne des deux grandes ailes symétriques.
		for dx, ch in enumerate(ligne):                                  # Parcourt chaque pixel du motif de l'aile gauche.
			if ch == ".":                                                # Ignore les pixels transparents du motif.
				continue
			coul = COULEURS_AILE[ch]                                     # Couleur or ou contour sombre du pixel.
			px[4 + dx, 2 + dy] = coul                                    # Pose le pixel sur l'aile gauche.
			px[35 - dx, 2 + dy] = coul                                   # Pose le pixel symétrique sur l'aile droite.
	return toile                                                         # Renvoie la croix munie de ses grandes ailes.


# Fabrique les 5 variantes pixel art (insigne_1, 2, 3 et _eteint) à partir des pixels de Ac_Medal01.
def _fabriquer_insignes() -> None:
	src = Image.open(f.ICONES_JEU / "Ac_Medal01.png").convert("RGBA")    # Charge la croix en or ailée d'origine.
	w, h = src.size                                                      # Taille native de l'icône (32 x 32).

	f3 = _ajouter_grandes_ailes(src)                                     # Niveau 3 (Maître) : croix en or avec grandes ailes à 3 plumes.
	_sauver_figure(f3, "insigne_3")                                      # Enregistre Maître recadré et agrandi 3x.
	_sauver_figure(_recolorer_figure(f3, "eteint"), "insigne_3_eteint")  # Enregistre Maître éteint en gris moyen.

	f2 = _recolorer_figure(src, "argent")                                # Niveau 2 (Confirmé) : croix en argent sans ailes.
	px2 = f2.load()                                                      # Accès aux pixels pour retirer les ailes du haut.
	for y in range(6):                                                   # Parcourt le haut de l'image jusqu'au bout de la branche haute.
		for x in range(w):                                               # Parcourt toute la largeur.
			if y < 5 or x < 14 or x > 17:                                # Efface les ailes et la gemme supérieure.
				px2[x, y] = (0, 0, 0, 0)
			elif px2[x, y][3] > 0:                                       # Ferme le sommet de la branche haute par un contour sombre.
				px2[x, y] = (18, 18, 24, 255)
	_sauver_figure(f2, "insigne_2")                                      # Enregistre Confirmé recadré et agrandi 3x.
	_sauver_figure(_recolorer_figure(f2, "eteint"), "insigne_2_eteint")  # Enregistre Confirmé éteint en gris moyen.

	f1 = _recolorer_figure(src, "bronze")                                # Niveau 1 (Débutant) : disque central en bronze sans branches.
	px1 = f1.load()                                                      # Accès aux pixels pour ne garder que le disque central.
	for y in range(h):                                                   # Parcourt toute la hauteur.
		for x in range(w):                                               # Parcourt toute la largeur.
			if (x - 15.5) ** 2 + (y - 17.5) ** 2 > 36.5:                 # Efface les quatre branches et les ailes hors du disque.
				px1[x, y] = (0, 0, 0, 0)
	copie1 = f1.copy().load()                                            # Copie pour tester les voisins avant de fermer le contour.
	for y in range(1, h - 1):                                            # Parcourt l'intérieur de la grille.
		for x in range(1, w - 1):                                        # Parcourt chaque colonne intérieure.
			if copie1[x, y][3] == 0:                                     # Ignore les pixels déjà transparents.
				continue
			if any(copie1[x + dx, y + dy][3] == 0 for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
				px1[x, y] = (26, 15, 10, 255)                            # Ferme le bord du disque par un contour bronze sombre.
	_sauver_figure(f1, "insigne_1")                                      # Enregistre Débutant recadré et agrandi 3x.


# Copie les icônes du jeu et fabrique les figures d'insigne dans images/menus_1612.
def images() -> None:
	m.DOSSIER.mkdir(parents=True, exist_ok=True)                           # Crée le dossier de sortie s'il n'existe pas encore.
	for nom in ICONES:                                                   # Parcourt chaque icône utile aux deux pages.
		Image.open(f.ICONES_JEU / f"{nom}.png").convert("RGBA").save(m.DOSSIER / f"{nom}.png")   # Copie l'icône en RGBA net.
	_fabriquer_insignes()                                                # Génère les cinq figures pixel art à partir d'Ac_Medal01.


# Dessine un petit écusson SVG avec deux épées croisées (proposition B).
def _ecusson_svg(niveau: int, eteint: bool, taille: int = 34) -> str:
	palettes = {                                                         # Couleurs bronze, argent et or de l'écusson.
		1: ("#c97e3b", "#6e3d14", "#f0b478"),                            # Bronze.
		2: ("#cfd7e3", "#5d6778", "#ffffff"),                            # Argent.
		3: ("#f0c24b", "#8a6212", "#fff5b8"),                            # Or.
	}
	fond, bord, lame = palettes[niveau]                                  # Choisit les couleurs selon le niveau.
	filtre = "filter:grayscale(1);opacity:.45;" if eteint else ""        # Grise et atténue l'écusson quand l'évolution est prête.
	return (                                                             # Renvoie le SVG compact posé dans le coin de la case.
		f'<svg width="{taille}" height="{taille}" viewBox="0 0 32 32" '
		f'style="position:absolute;right:4px;bottom:4px;{filtre}pointer-events:none">'
		f'<path d="M5 4h22v12c0 7-11 12-11 12S5 23 5 16z" fill="{fond}" stroke="{bord}" stroke-width="2.2"/>'
		f'<path d="M10 21L22 9M22 21L10 9" stroke="{lame}" stroke-width="2.4" stroke-linecap="round"/>'
		f'<path d="M9 18l3 3M23 18l-3 3" stroke="{bord}" stroke-width="2" stroke-linecap="round"/>'
		f'</svg>'
	)


# Dessine une case d'arme avec l'insigne correspondant à la proposition (A, B ou C).
def _case_arme(mode: str, niveau: int, eteint: bool, taille_case: int = 112, taille_icone: int = 74) -> str:
	style_case = f"width:{taille_case}px;height:{taille_case}px;overflow:visible;"   # Dimensions de la grande case d'arme.
	insigne = ""                                                         # Élément visuel posé sur la case (médaille, écusson ou gemme).
	if mode == "A":                                                      # Proposition A : médaille du jeu en bas à droite.
		filtre = "filter:grayscale(1);opacity:.42;" if eteint else ""    # État prêt : médaille grisée et semi-transparente.
		taille_med = max(24, taille_case // 3)                           # Taille proportionnelle de la médaille.
		insigne = (                                                      # Place la médaille Ac_Medal03 (bronze), 02 (argent) ou 01 (or) en bas à droite.
			f'<div style="position:absolute;right:4px;bottom:4px;{filtre}pointer-events:none">'
			f'{m._img(f"Ac_Medal0{4 - niveau}", taille_med)}</div>'
		)
	elif mode == "B":                                                    # Proposition B : écusson SVG à deux épées croisées.
		insigne = _ecusson_svg(niveau, eteint, max(24, taille_case // 3))   # Pose l'écusson dans le coin inférieur droit.
	else:                                                                # Proposition C : cadre en métal et petite gemme en haut.
		niveau_cadre = max(1, niveau - 1) if eteint else niveau          # Garde le métal déjà acquis tant que le niveau suivant n'est pas validé.
		bord, gemme, halo = CADRES_C[niveau_cadre]                       # Récupère la couleur du métal et de la gemme.
		style_case += f"border:3px solid {bord};box-shadow:0 0 12px {halo};"   # Applique le cadre métallique autour de la case.
		c_gemme = "#5c5766" if eteint else gemme                         # Gemme éteinte en gris quand on attend le maître.
		bord_g = "#2a2633" if eteint else bord                           # Bordure discrète sur la gemme éteinte.
		ombre_g = "" if eteint else f"box-shadow:0 0 8px {gemme};"       # Petit éclat lumineux quand la gemme est allumée.
		insigne = (                                                      # Gemme losange centrée sur le bord supérieur de la case.
			f'<div style="position:absolute;top:-7px;left:50%;transform:translateX(-50%) rotate(45deg);'
			f'width:12px;height:12px;background:{c_gemme};border:2px solid {bord_g};border-radius:2px;{ombre_g}"></div>'
		)
	return f'<div class="menus16-case" style="{style_case}">{m._img("W_Sword001", taille_icone)}{insigne}</div>'   # Case complète.


# Construit la rangée des 4 grandes cases (Débutant, Prêt pour Confirmé, Confirmé, Maître).
def _rangee_cases(mode: str) -> str:
	cartes = ""                                                          # Chaîne HTML des quatre cases alignées.
	for libelle, niveau, eteint in ETATS:                                # Boucle sur les quatre états demandés.
		couleur = "#b8ab8c" if eteint else "#ece6d8"                     # Légende un peu plus douce pour l'état en attente.
		cartes += (                                                      # Une colonne par état : la case puis son nom dessous.
			f'<div style="display:flex;flex-direction:column;align-items:center;gap:8px;flex:1">'
			f'{_case_arme(mode, niveau, eteint)}'
			f'<b style="font-size:15px;color:{couleur};text-align:center">{libelle}</b></div>'
		)
	return f'<div class="menus16-bloc" style="padding:14px 16px"><div style="display:flex;gap:14px;align-items:flex-start">{cartes}</div></div>'


# Construit la fiche détaillée de l'arme à droite (image avec insigne, nom, maîtrise, prochaine attaque).
def _fiche_arme(mode: str) -> str:
	entete = (                                                           # Case de l'épée en niveau Débutant à côté de son nom.
		f'<div style="display:flex;gap:14px;align-items:center">'
		f'{_case_arme(mode, 1, False, 76, 52)}'
		f'<div><b style="font-size:20px;color:#fff">Épée simple</b>'
		f'<div style="font-size:14px;color:{OR2};margin-top:4px">Arme équipée</div></div></div>'
	)
	infos = (                                                            # Lignes de maîtrise et de prochaine attaque.
		f'<div style="font-size:16px;line-height:1.7;margin-top:14px">'
		f'<div>Maîtrise : <b style="color:#fff">Débutant</b></div>'
		f'<div>Prochaine attaque : <b style="color:{OR2}">Frappe tournante</b></div></div>'
	)
	pied = '<div style="font-size:13px;color:#b8ab8c">Un seul insigne sur l\'arme : pas de barre ni d\'étoiles.</div>'   # Rappel sobre.
	return f'<div class="menus16-fiche" style="padding:16px"><div>{entete}{infos}</div>{pied}</div>'   # Fiche complète.


# Construit la colonne de gauche en bas : message après le combat et deux petites lignes d'exemple.
def _colonne_bas() -> str:
	message = (                                                          # Encadré du message affiché après un combat.
		f'<div class="menus16-bloc" style="border-color:{OR2};padding:14px 16px">'
		f'<div style="font-size:13px;color:{OR2};font-weight:700;margin-bottom:6px">Après le combat</div>'
		f'<div style="font-size:18px;color:#fff;font-weight:700">Tu es prêt : va voir un maître d\'épée.</div></div>'
	)
	exemples = (                                                         # Deux petites lignes montrant d'autres armes et alliés.
		f'<div class="menus16-bloc" style="padding:12px 16px;display:flex;flex-direction:column;gap:6px;flex:1;justify-content:center">'
		f'<div style="font-size:13px;color:{OR2};font-weight:700">Autres armes de l\'équipe</div>'
		f'<div style="font-size:15px;color:#ece6d8">Jin : Poings</div>'
		f'<div style="font-size:15px;color:#ece6d8">Lysa : Arc</div>'
		f'<div style="font-size:12px;color:#b8ab8c;margin-top:2px">La deuxième arme reste une surprise.</div></div>'
	)
	return f'<div style="display:flex;flex-direction:column;gap:12px">{message}{exemples}</div>'   # Colonne gauche du bas.


# Assemble l'écran complet 960 x 540 dans le style des menus du jeu pour la proposition demandée.
def _maquette(mode: str) -> str:
	bas = f'<div style="display:grid;grid-template-columns:1fr 340px;gap:14px;flex:1">{_colonne_bas()}{_fiche_arme(mode)}</div>'   # Partie basse.
	contenu = f'<div style="display:flex;flex-direction:column;gap:14px;height:100%">{_rangee_cases(mode)}{bas}</div>'   # Tout le panneau.
	return m._cadre_menu("Héros", contenu)                               # Enveloppe dans le cadre 16/9 du grand menu.


# Renvoie la balise <img> d'une figure en largeur auto, pixelisée, à l'échelle demandée (2x ou 3x).
def _img_figure(nom: str, niveau: int, echelle: int = 2) -> str:
	h = HAUTEURS_NATIVES[niveau] * echelle                               # Calcule la hauteur à l'écran (même taille de pixel pour les 3).
	return f'<img src="images/menus_1612/{nom}.png" alt="" style="width:auto;height:{h}px;image-rendering:pixelated">'


# Dessine une case avec fond teinté selon la rareté et la figure de maîtrise (A : à cheval, B : dedans).
def _case_v2(mode: str, arme: str, rarete: str, niveau: int, eteint: bool, taille_case: int = 76) -> str:
	c = f.RARETES[rarete]                                                # Couleur officielle de la qualité (fond uniquement).
	fond = f"radial-gradient(circle,{c}88,{c}22 70%,{CASE})"             # Même formule de halo teinté que f._case_rarete(..., "B").
	nom_fig = f"insigne_{niveau}{'_eteint' if eteint else ''}"           # Choisit la figure allumée ou éteinte en gris moyen.
	if mode == "A":                                                      # Proposition A : figure à cheval (au moins la moitié dans la case).
		style = f"width:{taille_case}px;height:{taille_case}px;background:{fond};border-color:{BORD};overflow:visible;"
		decalage = {1: -6, 2: -13, 3: -17}[niveau]                      # Dépassement haut inférieur à la moitié de chaque figure.
		fig = (                                                          # Place la figure centrée sur le bord supérieur de la case.
			f'<div style="position:absolute;top:{decalage}px;left:50%;transform:translateX(-50%);pointer-events:none">'
			f'{_img_figure(nom_fig, niveau, 1)}</div>'
		)
		return f'<div class="menus16-case" style="{style}">{m._img(arme, 50)}{fig}</div>'
	style = f"width:{taille_case}px;height:{taille_case}px;background:{fond};border-color:{BORD};"
	fig = (                                                              # Proposition B : figure en haut à l'intérieur de la case.
		f'<div style="position:absolute;top:2px;left:50%;transform:translateX(-50%);pointer-events:none">'
		f'{_img_figure(nom_fig, niveau, 1)}</div>'
	)
	arme_html = (                                                        # Arme plus petite placée dessous dans la case.
		f'<div style="position:absolute;bottom:3px;left:50%;transform:translateX(-50%);pointer-events:none">'
		f'{m._img(arme, 42)}</div>'
	)
	return f'<div class="menus16-case" style="{style}">{arme_html}{fig}</div>'


# Construit le tableau 4 qualités x 4 états de maîtrise pour la proposition demandée.
def _tableau_v2(mode: str) -> str:
	taille_case = 70 if mode == "A" else 76                              # Réduit à 70 px en A pour garder un grand écart entre lignes.
	ecart_lignes = 28 if mode == "A" else 14                             # Évite tout contact avec la case du dessus ou le titre.
	entetes = "<div></div>"                                              # Première cellule vide au-dessus des noms de qualités.
	for libelle, _, eteint in ETATS:                                     # Titres des quatre colonnes d'état.
		couleur = "#b8ab8c" if eteint else "#ece6d8"                     # Légende adoucie pour l'état en attente du maître.
		entetes += f'<div style="font-size:13px;font-weight:700;color:{couleur};line-height:1.15">{libelle}</div>'
	grille = f'<div style="display:grid;grid-template-columns:82px repeat(4,1fr);gap:10px;align-items:end;text-align:center">{entetes}</div>'
	lignes = ""                                                          # Chaîne HTML des quatre rangées d'armes.
	for arme, rarete in ARMES_QUALITES:                                  # Une ligne par qualité avec son arme dédiée.
		c = f.RARETES[rarete]                                            # Couleur du libellé de qualité à gauche.
		cases = f'<div style="font-size:14px;font-weight:700;color:{c}">{rarete}</div>'
		for _, niveau, eteint in ETATS:                                  # Quatre états de maîtrise sur cette qualité.
			cases += f'<div style="display:flex;justify-content:center">{_case_v2(mode, arme, rarete, niveau, eteint, taille_case)}</div>'
		lignes += f'<div style="display:grid;grid-template-columns:82px repeat(4,1fr);gap:10px;align-items:center">{cases}</div>'
	return f'<div class="menus16-bloc" style="padding:10px 16px;display:flex;flex-direction:column;justify-content:center;gap:{ecart_lignes}px">{grille}{lignes}</div>'


# Construit la fiche de droite pour l'Épée simple (Commune, Débutant, légende des 3 figures, message).
def _fiche_v2(mode: str) -> str:
	c_commune = f.RARETES["Commune"]                                     # Couleur grise officielle de la qualité Commune.
	entete = (                                                           # Case de l'Épée simple à côté de son nom et sa qualité.
		f'<div style="display:flex;gap:12px;align-items:center">'
		f'{_case_v2(mode, "W_Sword001", "Commune", 1, False)}'
		f'<div><b style="font-size:19px;color:#fff">Épée simple</b>'
		f'<div style="font-size:14px;color:{c_commune};margin-top:4px;font-weight:700">◆ Commune</div></div></div>'
	)
	infos = (                                                            # Maîtrise actuelle et prochaine attaque débloquée.
		f'<div style="font-size:15px;line-height:1.65;margin-top:10px">'
		f'<div>Maîtrise : <b style="color:#fff">Débutant</b></div>'
		f'<div>Prochaine attaque : <b style="color:{OR2}">Frappe tournante</b></div></div>'
	)
	legende = ""                                                         # Petite ligne montrant les 3 figures en grand (3x) et leur nom.
	for niveau, nom in ((1, "Débutant"), (2, "Confirmé"), (3, "Maître")):
		legende += (                                                     # Une colonne par niveau : figure 3x puis libellé dessous.
			f'<div style="display:flex;flex-direction:column;align-items:center;gap:4px">'
			f'{_img_figure(f"insigne_{niveau}", niveau, 3)}'
			f'<span style="font-size:11px;color:#ece6d8;font-weight:700">{nom}</span></div>'
		)
	ligne_figures = f'<div style="display:flex;justify-content:space-around;align-items:flex-end;gap:8px;margin-top:10px">{legende}</div>'
	message = (                                                          # Encadré du message affiché quand la maîtrise est prête.
		f'<div style="margin-top:10px;padding:10px 12px;background:#161120;border:2px solid {OR2};border-radius:6px">'
		f'<div style="font-size:12px;color:{OR2};font-weight:700;margin-bottom:4px">Après le combat</div>'
		f'<div style="font-size:15px;color:#fff;font-weight:700;line-height:1.3">Tu es prêt : va voir un maître d\'épée.</div></div>'
	)
	pied = '<div style="font-size:12px;color:#b8ab8c">Qualité = fond de case teinté · Maîtrise = figure en haut.</div>'
	return f'<div class="menus16-fiche" style="padding:14px 16px"><div>{entete}{infos}{ligne_figures}{message}</div>{pied}</div>'


# Assemble l'écran complet 960 x 540 pour la 2e maquette (A ou B).
def _maquette_v2(mode: str) -> str:
	contenu = f'<div style="display:grid;grid-template-columns:1fr 296px;gap:14px;height:100%">{_tableau_v2(mode)}{_fiche_v2(mode)}</div>'
	return m._cadre_menu("Héros", contenu)                               # Enveloppe dans le cadre 16/9 du grand menu.


# Renvoie les deux pages d'insigne de maîtrise pour le site des choix.
def pages() -> list:
	p = f.proposition                                                    # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                            # Page 1 : maquette initiale (A, B, C) conservée à l'identique.
		"id": "insigne_maitrise",                                        # Identifiant unique de la page dans le site.
		"nom": "Armes : insigne de maîtrise",                            # Titre court dans l'onglet et la liste.
		"titre": "L'insigne de maîtrise d'une arme",                     # Grand titre affiché en haut de la page.
		"intro": "Décidé : il y a 3 niveaux de maîtrise (Débutant, Confirmé, Maître). "
		         "Elle monte en se battant, puis le jeu te prévient après le combat : il faut aller voir le maître de cette arme pour passer au niveau suivant. "
		         "Pas de barre ni d'étoiles : un seul insigne sur l'image de l'arme (éteint en gris quand on est prêt).",   # Résumé clair.
		"choisir": [                                                     # Les trois propositions A, B, C à départager.
			p("A", "Médaille du jeu dans le coin", "Une médaille du jeu en bas à droite de la case. Quand tu es prêt, la médaille suivante apparaît éteinte en gris.", _maquette("A")),
			p("B", "Écusson avec deux épées", "Un petit écusson bronze, argent ou or avec deux épées croisées, posé dans le coin de la case.", _maquette("B")),
			p("C", "Cadre en métal et gemme en haut", "Le cadre de la case change de métal (bronze, argent, or) avec une petite gemme en haut, éteinte quand tu es prêt.", _maquette("C")),
		],
	}, {                                                                 # Page 2 : 2e maquette d'après la réponse d'Issouf.
		"id": "insigne_v2",                                              # Identifiant unique de la nouvelle page.
		"nom": "Armes : insigne de maîtrise (2)",                        # Titre court dans l'onglet et la liste.
		"titre": "L'insigne de maîtrise, d'après ta réponse",            # Grand titre affiché en haut de la page.
		"intro": "D'après ton choix : croix ailée en haut de la case, sans contour coloré (la qualité reste le fond teinté). "
		         "Disque de bronze (Débutant), croix d'argent sans ailes (Confirmé), croix d'or à grandes ailes (Maître), et gris moyen quand le niveau suivant est prêt.",
		"choisir": [                                                     # Les deux placements proposés en haut de la case.
			p("A", "À cheval sur le bord du haut", "La figure dépasse un peu au-dessus de la case, centrée. L'arme garde toute sa place au milieu.", _maquette_v2("A")),
			p("B", "Dans la case, en haut", "La figure est entièrement dans la case, en haut au centre ; l'arme est descendue un peu pour rester bien visible.", _maquette_v2("B")),
		],
	}]
