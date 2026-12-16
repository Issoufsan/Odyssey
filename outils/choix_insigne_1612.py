# choix_insigne_1612.py : maquettes du 16/12 pour l'insigne de maîtrise d'une arme (propositions A, B, C).

import fabriquer_choix as f                                              # Couleurs, chemins et gabarits communs du site des choix.
import choix_menus_1612 as m                                             # Pièces visuelles, dossier d'images et styles menus16-*.
from PIL import Image                                                    # Copier les icônes du jeu vers le dossier du site.

OR2, CASE, BORD = f.OR2, f.CASE, f.BORD                                  # Couleurs dorées, fond de case et bordure du menu.
ICONES = ("W_Sword001", "Ac_Medal01", "Ac_Medal02", "Ac_Medal03")        # Épée et trois médailles de maîtrise issues du jeu.
ETATS = (                                                                # Les quatre états affichés dans la rangée de grandes cases.
	("Débutant", 1, False),
	("Prêt pour Confirmé", 2, True),
	("Confirmé", 2, False),
	("Maître", 3, False),
)
CADRES_C = {                                                             # Couleurs de cadre et de gemme par niveau pour la proposition C.
	1: ("#b87333", "#e39d5c", "rgba(184,115,51,.35)"),                   # Niveau 1 : bronze chaud.
	2: ("#c4ccd8", "#eef4ff", "rgba(196,204,216,.35)"),                  # Niveau 2 : argent clair.
	3: ("#e8b948", "#fff0a8", "rgba(232,185,72,.42)"),                   # Niveau 3 : or brillant.
}


# Copie l'épée et les trois médailles depuis assets/ vers le dossier images/menus_1612.
def images() -> None:
	m.DOSSIER.mkdir(parents=True, exist_ok=True)                           # Crée le dossier de sortie s'il n'existe pas encore.
	for nom in ICONES:                                                   # Parcourt chaque icône utile à cette page.
		Image.open(f.ICONES_JEU / f"{nom}.png").convert("RGBA").save(m.DOSSIER / f"{nom}.png")   # Copie l'icône en RGBA net.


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


# Renvoie la page « L'insigne de maîtrise d'une arme » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                    # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                            # Une seule page avec les trois propositions A, B, C.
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
	}]
