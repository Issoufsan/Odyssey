# choix_armes_ch1_1812.py : maquettes du 18/12 pour « Les armes du chapitre 1 » (propositions A, B, C).

import html                                                                  # Pour protéger les textes affichés dans les cartes HTML.
import fabriquer_choix as f                                                  # Couleurs, icônes et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "armes_ch1"                                        # Dossier cible des icônes et du fond copiés pour cette page.
CAPTURE_FOND = f.RACINE / "captures" / "interieur_forge.png"                 # Vraie capture de la forge du jeu utilisée comme fond.

NOIR = "#120f1a"                                                             # Fond opaque des fenêtres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.96)"                                              # Fond légèrement transparent (StyleMenu.FOND).
VOILE = "rgba(10, 7, 16, 0.68)"                                              # Voile sombre posé sur le jeu (StyleMenu.VOILE).
BORD_OR = "#dab867"                                                          # Bord doré d'une fenêtre (StyleMenu.BORD_OR).
OR = "#f2cc73"                                                               # Or vif des titres et du choix actif (StyleMenu.OR_VIF).
CASE = "#1c1726"                                                             # Fond d'une case ou d'un bouton (StyleMenu.CASE).
CASE_VIVE = "#251d33"                                                        # Fond d'une case sélectionnée (StyleMenu.CASE_VIVE).
BORD = "#3d3350"                                                             # Bord discret d'une case (StyleMenu.BORD).
TEXTE = "#ebe6d9"                                                            # Texte principal (StyleMenu.TEXTE).
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire (StyleMenu.TEXTE_PALE).
VERT = "#9ee88c"                                                             # Vert des repères positifs (StyleMenu.VERT).

COULEURS_RARETE = {                                                          # Couleurs des 4 raretés du Chapitre 1.
	"Commune": "#9a948c",                                                    # Gris doux pour les armes communes.
	"Atypique": "#9ee88c",                                                   # Vert clair pour les armes atypiques.
	"Rare": "#5299f2",                                                       # Bleu vif pour les armes rares.
	"Épique": "#b06ce8",                                                     # Violet pour les armes épiques.
}

ARMES_CH1 = (                                                                # Les 18 armes du Chapitre 1 (section 1 de bible/ch1_armes_objets.md).
	("Héros (7 armes)", (
		("Épée en bois d'entraînement", "Épée", "Neutre", "W_Epee_Bois", "W_Sword002", "0 pièce", "Commune", "Prologue (maison d'Aldren)", "Lame en chêne polie qui sent l'huile de lin.", "Fait un « toc ! » sonore sur les casques des gobelins.", "base bible"),
		("Lame de milice émoussée", "Épée", "Neutre", "W_Sword001", "W_Sword003", "45 pièces", "Commune", "Crypte des Racines / Brunn", "Épée de fer simple des jeunes recrues du Val d'Aube.", "Porte les initiales rayées d'un ancien milicien.", "proposé par Claude"),
		("Dague de Fenouil", "Dague", "Neutre", "W_Dagger001", "W_Dagger004", "75 pièces", "Atypique", "Vendue par Fenouil (Vieille Route)", "Dague courte et nerveuse pour frapper vite avant l'ennemi.", "Fenouil jure qu'elle a frôlé un dragon (trouvée en tonneau).", "proposé par Claude"),
		("Hachette des Terres Basses", "Hache", "Terre", "W_Axe001", "W_Axe003", "Trouvée", "Atypique", "Coffre caché (Crypte des Racines)", "Hache lourde au tranchant large près d'un pilier.", "Permet de fendre facilement caisses et tonneaux.", "proposé par Claude"),
		("Kaze, la lame du vent", "Épée", "Neutre (enchantable)", "W_Sword015", "W_Sword012", "180 pièces", "Rare", "Forgée chez Ulric (Hautegarde)", "Lame fine et courbée qui fend l'air sans un bruit.", "Léger bonus d'Agilité : agit souvent avant les brigands.", "proposé par Claude"),
		("Brise-Roche, lance de Pierrelune", "Lance", "Eau", "W_Spear005", "W_Spear008", "Butin", "Rare", "Boss de la Mine Chantante (Acte II)", "Lance bleu pâle taillée dans un alliage humide.", "Laisse une fine traînée de gouttelettes en courant.", "proposé par Claude"),
		("Épée d'Aldren", "Épée", "Feu", "W_Sword005", "W_Sword019", "Quête", "Épique", "Quête L'épée d'Aldren (Valcreux, Acte IV)", "Vieille épée d'Aldren reforgée et enchantée par Brunn.", "Feuille de chêne gravée sur la lame en souvenir.", "base bible · détails proposés par Claude"),
	)),
	("Lysa (4 arcs)", (
		("Arc court de cuir usé", "Arc", "Neutre", "W_Bow01", "W_Bow02", "Départ", "Commune", "Équipement de départ de Lysa (Acte I)", "Arc souple enveloppé de lanières sombres.", "La corde ne grince jamais sous la pluie.", "proposé par Claude"),
		("Arc de brume des canaux", "Arc", "Neutre", "W_Bow04", "W_Bow06", "Butin", "Atypique", "Reine des Rats (Puits aux Rats, Acte I)", "Arc léger en bois pâle dont les pointes brillent.", "Les flèches laissent une étincelle pâle dans le noir.", "proposé par Claude"),
		("Tsukikage, l'arc de l'ombre lunaire", "Arc", "Neutre", "W_Bow08", "W_Bow10", "210 pièces", "Rare", "Boutique secrète de la Mèche (Hautegarde)", "Arc noir mat en cornouiller pour les tirs à distance.", "Lysa fait moins de bruit en marchant avec lui.", "proposé par Claude"),
		("Arc du Faucon d'Aube", "Arc", "Neutre", "W_Bow12", "W_Bow14", "Butin", "Épique", "Armurerie du camp de Gorn (Acte III)", "Arc militaire détourné dont les branches vibrent.", "Chance de sonner brièvement un ennemi au premier tir.", "proposé par Claude"),
	)),
	("Jin (4 paires de poings)", (
		("Bandages de cuir du routard", "Poings", "Neutre", "W_Fist001", "W_Fist003", "Départ", "Commune", "Équipement de départ de Jin (Acte I)", "Bandes de cuir serrées autour des phalanges.", "Jin les resserre toujours avec les dents avant le combat.", "proposé par Claude"),
		("Gantelets de fer de Hautegarde", "Poings", "Neutre", "W_Fist002", "W_Fist003", "95 pièces", "Atypique", "Forge d'Ulric (Hautegarde)", "Poings renforcés de plaques d'acier pour briser une garde.", "Font un bruit de casserole quand Jin applaudit.", "proposé par Claude"),
		("Homura, les poings de braise", "Poings", "Neutre", "W_Fist004", "W_Fist005", "190 pièces", "Rare", "Forge de Pierrelune (avec minerai)", "Gantelets rouges cerclés de cuivre chaud.", "Jin s'en sert discrètement pour réchauffer son ragoût.", "proposé par Claude"),
		("Tetsuken, les poings de granit", "Poings", "Neutre", "W_Fist005", "W_Fist002", "Trouvée", "Épique", "Coffre scellé (Carrière de Pierrelune)", "Énormes gantelets sculptés dans une roche sombre polie.", "Permettent d'encaisser un coup sans reculer d'un pas.", "proposé par Claude"),
	)),
	("Sept (3 bâtons)", (
		("Branche luminescente de la Crypte", "Bâton", "Neutre", "W_Staff01", "W_Staff02", "Départ", "Commune", "Équipement de départ de Sept (Prologue)", "Tige souple ornée de trois petites feuilles vertes.", "Les feuilles s'agitent quand une Brèche est proche.", "proposé par Claude"),
		("Konoha, le bâton de sève", "Bâton", "Neutre", "W_Staff03", "W_Staff04", "Quête", "Atypique", "Offert par Bertille au Relais (Acte II)", "Bâton sculpté qui sent la mousse fraîche et le printemps.", "Soigne légèrement mieux quand Sept lance un soutien.", "proposé par Claude"),
		("Hikari, la baguette de rosée", "Bâton", "Neutre", "W_Staff06", "W_Staff07", "Trouvée", "Rare", "Autel secret de la Mine Chantante", "Bâton fin orné d'un cristal blanc qui capte la lueur.", "Chante doucement une note claire près d'un chat.", "proposé par Claude"),
	)),
)


# Copie les icônes A et B utilisées et le fond du jeu dans images/armes_ch1/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	if CAPTURE_FOND.exists():                                                # Vérifie que la capture de la forge existe dans captures/.
		(DOSSIER_DEST / "fond_jeu.png").write_bytes(CAPTURE_FOND.read_bytes())   # Copie le fond du jeu vers le site des choix.
	icones = {"I_GoldCoin"}                                                  # Ajoute l'icône de pièce dorée pour les prix.
	for _, armes in ARMES_CH1:                                               # Parcourt chaque personnage et ses armes.
		for _, _, _, ic_a, ic_b, *_ in armes:                                # Récupère les deux icônes proposées A et B.
			icones.add(ic_a)                                                 # Ajoute l'icône A à la liste à copier.
			icones.add(ic_b)                                                 # Ajoute l'icône B à la liste à copier.
	for nom in sorted(icones):                                               # Copie chaque icône une seule fois depuis rpg/.
		src = f.ICONES_JEU / f"{nom}.png"                                    # Chemin source dans le pack d'icônes du jeu.
		if src.exists():                                                     # Vérifie que le fichier existe bien avant copie.
			(DOSSIER_DEST / f"{nom}.png").write_bytes(src.read_bytes())      # Copie l'icône nette vers images/armes_ch1/.


# Renvoie une balise image pixelisée vers une icône copiée dans images/armes_ch1/.
def _icone(nom: str, taille: int = 28) -> str:
	return (                                                                 # Image sans flou de mise à l'échelle.
		f'<img src="images/armes_ch1/{nom}.png" alt="" '
		f'style="width:{taille}px;height:{taille}px;image-rendering:pixelated;flex-shrink:0">'
	)


# Renvoie le fond du jeu en 960 x 540 recouvert du voile sombre.
def _decor(contenu: str) -> str:
	fond_img = (                                                             # Vraie capture du jeu étirée dans le cadre 960 x 540.
		'<img src="images/armes_ch1/fond_jeu.png" alt="Forge du jeu" '
		'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;image-rendering:pixelated">'
	)
	voile = f'<div style="position:absolute;inset:0;background:{VOILE}"></div>'   # Voile sombre derrière la fenêtre.
	return f.ecran(fond_img + voile + contenu, NOIR, voile=False)          # Assemble l'écran sans double voile.


# Dessine l'en-tête commun de l'écran d'armurerie 960 x 540.
def _entete_ecran(sous_titre: str) -> str:
	return (                                                                 # Bandeau haut avec titre doré et rappel du nombre d'armes.
		f'<div style="display:flex;justify-content:space-between;align-items:center;'
		f'padding-bottom:6px;border-bottom:1px solid {BORD}">'
		f'<div><b style="font-size:16px;color:{OR}">Les 18 armes du Chapitre 1</b> '
		f'<span style="font-size:12px;color:{TEXTE_PALE}">· {sous_titre}</span></div>'
		f'<div style="padding:3px 9px;background:{CASE};border:1px solid {BORD_OR};'
		f'border-radius:6px;font-size:12px;color:{OR}">Héros · Lysa · Jin · Sept</div></div>'
	)


# Dessine une vignette d'arme compacte dans l'écran 960 x 540 (mode A, B ou comparatif).
def _tuile_arme_ecran(arme: tuple, mode: str) -> str:
	nom, _, _, ic_a, ic_b, prix, rarete, *_ = arme                           # Dépaquette les champs utiles pour la tuile.
	c_rar = COULEURS_RARETE.get(rarete, TEXTE_PALE)                          # Couleur du cadre selon la rareté.
	if mode == "A":                                                          # Mode A : montre uniquement l'icône A.
		visuel = _icone(ic_a, 28)                                            # Icône A nette.
	elif mode == "B":                                                        # Mode B : montre uniquement l'icône B.
		visuel = _icone(ic_b, 28)                                            # Icône B nette.
	else:                                                                    # Mode C : montre les deux icônes A et B côte à côte.
		visuel = (                                                           # Double vignette A / B pour comparer d'un coup d'œil.
			f'<div style="display:flex;align-items:center;gap:4px">'
			f'<span style="font-size:9px;color:{OR}">A</span>{_icone(ic_a, 22)}'
			f'<span style="font-size:9px;color:{VERT}">B</span>{_icone(ic_b, 22)}</div>'
		)
	return (                                                                 # Case compacte adaptée au format 960 x 540.
		f'<div style="background:{CASE};border:1px solid {c_rar};border-radius:5px;'
		f'padding:4px 6px;display:flex;align-items:center;gap:6px;min-width:0">'
		f'<div style="background:{NOIR};border:1px solid {BORD};border-radius:4px;'
		f'padding:2px 4px;display:flex;align-items:center;justify-content:center">{visuel}</div>'
		f'<div style="min-width:0;flex:1">'
		f'<div style="font-size:10px;font-weight:700;color:{TEXTE};white-space:nowrap;'
		f'overflow:hidden;text-overflow:ellipsis">{html.escape(nom)}</div>'
		f'<div style="font-size:9px;color:{c_rar}">{html.escape(rarete)} · {html.escape(prix)}</div>'
		f'</div></div>'
	)


# Construit l'écran 960 x 540 complet pour un mode d'affichage (A, B ou C).
def _maquette_ecran(mode: str, sous_titre: str, legende_pied: str) -> str:
	colonnes = []                                                            # Une ligne/bloc par personnage (Héros, Lysa, Jin, Sept).
	for titre_perso, armes in ARMES_CH1:                                     # Parcourt les 4 groupes d'armes.
		tuiles = "".join(_tuile_arme_ecran(a, mode) for a in armes)          # Construit les tuiles de chaque arme du personnage.
		colonnes.append(                                                     # Bloc personnage avec grille de 4 colonnes.
			f'<div><div style="font-size:11px;font-weight:700;color:{OR};margin-bottom:3px">'
			f'{html.escape(titre_perso)}</div>'
			f'<div style="display:grid;grid-template-columns:repeat(4,1fr);gap:5px">{tuiles}</div></div>'
		)
	fenetre = (                                                              # Fenêtre centrée aux couleurs StyleMenu sur la capture de forge.
		f'<div style="position:absolute;left:28px;right:28px;top:18px;bottom:18px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:10px 14px;'
		f'display:flex;flex-direction:column;justify-content:space-between;gap:6px">'
		f'{_entete_ecran(sous_titre)}'
		f'<div style="display:flex;flex-direction:column;gap:6px;flex:1;justify-content:center">'
		f'{"".join(colonnes)}</div>'
		f'<div style="display:flex;justify-content:space-between;font-size:11px;color:{TEXTE_PALE};'
		f'padding-top:4px;border-top:1px solid {BORD}">'
		f'<span>{html.escape(legende_pied)}</span>'
		f'<span style="color:{OR}">Tu peux mélanger A et B arme par arme</span></div></div>'
	)
	return _decor(fenetre)                                                   # Renvoie la scène 960 x 540 complète.


# Construit une carte détaillée pour une arme avec ses deux icônes A et B et le badge Claude.
def _carte_arme_catalogue(arme: tuple) -> str:
	nom, type_arme, elem, ic_a, ic_b, prix, rar, lieu, desc, part, statut = arme   # Dépaquette tous les champs de l'arme.
	c_rar = COULEURS_RARETE.get(rar, TEXTE_PALE)                             # Couleur de rareté de l'arme.
	c_statut = OR if "Claude" in statut else VERT                            # Met en évidence tout ce qui est proposé par Claude.
	if "pièce" in prix:                                                      # Ajoute la pièce dorée devant le prix en pièces.
		prix_html = (                                                        # Affiche la pièce dorée et le montant.
			f'<span style="display:inline-flex;align-items:center;gap:4px;color:{OR};font-weight:700">'
			f'{_icone("I_GoldCoin", 14)}{html.escape(prix)}</span>'
		)
	else:                                                                    # Sinon affiche simplement la provenance (Départ, Butin, Quête...).
		prix_html = f'<span style="color:{TEXTE_PALE}">{html.escape(prix)}</span>'   # Texte sobre pour la provenance.
	return (                                                                 # Carte HTML claire avec icônes A et B côte à côte.
		f'<div style="background:{CASE};border:1px solid {c_rar};border-radius:8px;padding:10px;'
		f'display:flex;flex-direction:column;justify-content:space-between;gap:6px">'
		f'<div style="display:flex;align-items:center;justify-content:space-between;gap:8px">'
		f'<div style="min-width:0">'
		f'<div style="font-size:14px;font-weight:700;color:{TEXTE};line-height:1.2">{html.escape(nom)}</div>'
		f'<div style="font-size:11px;color:{c_rar}">{html.escape(type_arme)} · {html.escape(elem)} · {html.escape(rar)}</div>'
		f'</div>'
		f'<span style="font-size:10px;font-weight:700;color:{c_statut};background:{NOIR};'
		f'border:1px solid {c_statut};border-radius:4px;padding:2px 6px;white-space:nowrap">'
		f'{html.escape(statut)}</span></div>'
		f'<div style="display:grid;grid-template-columns:1fr 1fr;gap:8px">'
		f'<div style="display:flex;align-items:center;gap:8px;background:{NOIR};border:1px solid {BORD};'
		f'border-radius:6px;padding:6px 8px">'
		f'<b style="font-size:12px;color:{OR}">A</b>{_icone(ic_a, 32)}'
		f'<span style="font-size:10px;color:{TEXTE_PALE}">{html.escape(ic_a)}</span></div>'
		f'<div style="display:flex;align-items:center;gap:8px;background:{NOIR};border:1px solid {BORD};'
		f'border-radius:6px;padding:6px 8px">'
		f'<b style="font-size:12px;color:{VERT}">B</b>{_icone(ic_b, 32)}'
		f'<span style="font-size:10px;color:{TEXTE_PALE}">{html.escape(ic_b)}</span></div></div>'
		f'<div style="font-size:12px;color:{TEXTE_PALE};line-height:1.35">{html.escape(desc)}</div>'
		f'<div style="font-size:11px;color:{VERT};line-height:1.3">Astuce : {html.escape(part)}</div>'
		f'<div style="display:flex;justify-content:space-between;align-items:center;gap:8px;'
		f'font-size:11px;padding-top:6px;border-top:1px solid {BORD}">'
		f'<span style="color:{TEXTE_PALE}">{html.escape(lieu)}</span>{prix_html}</div></div>'
	)


# Construit le catalogue complet des 18 armes avec leurs icônes A et B et la mention « proposé par Claude ».
def _catalogue_html(ouvert: bool = False) -> str:
	sections = []                                                            # Liste des blocs par personnage.
	for titre_perso, armes in ARMES_CH1:                                     # Parcourt Héros, Lysa, Jin et Sept.
		cartes = "".join(_carte_arme_catalogue(a) for a in armes)            # Construit les cartes détaillées des armes.
		sections.append(                                                     # Titre du personnage suivi d'une grille souple.
			f'<h4 style="margin:14px 0 8px;font-size:15px;color:{OR}">{html.escape(titre_perso)}</h4>'
			f'<div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(300px,1fr));gap:10px">'
			f'{cartes}</div>'
		)
	etat = " open" if ouvert else ""                                         # Ouvre d'office le détail sur la proposition A.
	return (                                                                 # Bloc dépliable sous l'écran 960 x 540.
		f'<details{etat} style="margin-top:12px;background:{NOIR};border:1px solid {BORD_OR};'
		f'border-radius:8px;padding:10px 14px">'
		f'<summary style="cursor:pointer;font-size:14px;font-weight:700;color:{OR}">'
		f'Les 18 armes du Chapitre 1 en détail : icônes A et B + mention « proposé par Claude »</summary>'
		f'<div style="margin-top:8px;font-size:12px;color:{TEXTE_PALE}">'
		f'Note bible : le système d\'éléments des armes de Lysa, Jin et Sept est encore à décider '
		f'<b style="color:{OR}">(proposé par Claude)</b>.</div>'
		f'{"".join(sections)}</details>'
	)


# Assemble la maquette 960 x 540 puis le catalogue détaillé des 18 armes.
def _vue_complete(maquette: str, ouvert: bool = False) -> str:
	cadre = f'<div class="cadre"><div class="echelle">{maquette}</div></div>'   # Réduit l'écran 960 x 540 à la page.
	return cadre + _catalogue_html(ouvert=ouvert)                            # Place le catalogue juste en dessous.


# Renvoie la page « Les armes du chapitre 1 » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C.
		"id": "armes_ch1",                                                   # Clé unique de la page dans le site des choix.
		"nom": "Les armes du chapitre 1",                                    # Nom court dans la liste du site.
		"titre": "Les armes du chapitre 1",                                  # Grand titre en haut de la page.
		"intro": (                                                           # Explication claire du choix pour Issouf.
			"Voici les 18 armes du Chapitre 1 (Héros, Lysa, Jin et Sept) avec deux icônes du jeu "
			"proposées pour chacune (A et B). Tout ce qui vient des suggestions est marqué "
			"« proposé par Claude ». Tu peux choisir A, B, ou mélanger en prenant C."
		),
		"choisir": [                                                         # Les trois propositions comparables A, B, C.
			p(
				"A",
				"Jeu d'icônes A (classiques)",
				"Icônes A sobres et directes, fidèles aux premiers essais d'armes.",
				_vue_complete(
					_maquette_ecran("A", "Proposition A : icônes classiques", "Fond : vraie capture de la forge"),
					ouvert=True,
				),
			),
			p(
				"B",
				"Jeu d'icônes B (variantes)",
				"Icônes B alternatives, parfois plus travaillées ou plus colorées.",
				_vue_complete(
					_maquette_ecran("B", "Proposition B : icônes variantes", "Fond : vraie capture de la forge"),
				),
			),
			p(
				"C",
				"Comparatif A / B (mélange)",
				"Affiche A et B côte à côte sur chaque arme pour piocher et mélanger librement.",
				_vue_complete(
					_maquette_ecran("C", "Proposition C : comparatif A et B côte à côte", "Fond : vraie capture de la forge"),
				),
			),
		],
	}]
