# choix_valcreux_dense_2212.py : maquettes du 22/12 pour « Valcreux plus dense et vivant » (propositions A, B, C).

import fabriquer_choix as f                                                  # Couleurs, sprites et gabarits communs du site des choix.
from PIL import Image                                                        # Découpe et prépare les vraies images LPC du projet.

DOSSIER = "valcreux_dense"                                                   # Sous-dossier des images dans outils/choix_site/images/.
NOIR = "#120f1a"                                                             # Fond sombre principal (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond semi-transparent pour les bandeaux et légendes.
BORD_OR = "#dab867"                                                          # Bord doré des cadres principaux.
OR = "#f2cc73"                                                               # Or vif des titres et des points importants.
CASE = "#1c1726"                                                             # Fond d'une pastille ou d'une fiche.
BORD = "#3d3350"                                                             # Bord discret d'une pastille.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
VERT = "#9ee88c"                                                             # Vert des plantes, vergers et jardins.
BLEU = "#78c8ff"                                                             # Bleu de l'eau (ruisseau, mare, fontaine).
AJOUT = "#f0a8d0"                                                            # Rose doux pour signaler tout ajout non demandé.


# Prépare toutes les vraies images du jeu utilisées dans les 3 plans dans images/valcreux_dense/.
def images() -> None:
	sortie = f.IMAGES / DOSSIER                                              # Dossier cible dans outils/choix_site/images/valcreux_dense/.
	sortie.mkdir(parents=True, exist_ok=True)                                # Crée le dossier s'il n'existe pas encore.
	pnj = f.LPC / "personnages" / "pnj"                                      # Dossier des vrais personnages LPC du projet.
	f.sprite_dossier(pnj / "aldric" / "standard" / "walk", sortie / "aldren.png", rangee=2, taille=96)     # Sprite de Maître Aldren.
	f.sprite_dossier(pnj / "lena" / "standard" / "walk", sortie / "odile.png", rangee=2, taille=96)        # Sprite de Mère Odile (boulangère).
	f.sprite_dossier(pnj / "gaspard" / "standard" / "walk", sortie / "brunn.png", rangee=2, taille=96)     # Sprite de Brunn le forgeron.
	f.sprite_dossier(pnj / "mira" / "standard" / "walk", sortie / "mira.png", rangee=2, taille=96)         # Sprite de Mira.
	f.sprite_dossier(pnj / "sana" / "standard" / "walk", sortie / "tessa.png", rangee=2, taille=96)        # Sprite de Tessa (échoppe).
	f.sprite_dossier(pnj / "bram" / "standard" / "walk", sortie / "bram.png", rangee=2, taille=96)         # Sprite de Bram.
	etal_gros = Image.open(f.LPC / "ville" / "etal_marchand" / "vendors_table_3.png").convert("RGBA")      # Planche de l'étal actuel (224x96).
	etal_gros.crop((0, 0, 122, 94)).resize((122, 94), Image.NEAREST).save(sortie / "etal_actuel.png")      # Étal actuel 4x3 cases (trop grand).
	bazar = f.LPC / "ville" / "bazar_marche" / "PNG" / "32x32"               # Dossier des petits étals LPC déjà présents dans le projet.
	Image.open(bazar / "bazaar_table-ns-blue.png").convert("RGBA").resize((64, 64), Image.NEAREST).save(sortie / "petit_etal_bleu.png")   # Petit étal bleu 2x2 cases.
	Image.open(bazar / "bazaar_table-ns-red.png").convert("RGBA").resize((64, 64), Image.NEAREST).save(sortie / "petit_etal_rouge.png")   # Petit étal rouge 2x2 cases.
	ew_bleu = Image.open(bazar / "bazaar_table-ew-blue.png").convert("RGBA")                               # Planche d'étals horizontaux (128x96).
	ew_bleu.crop((0, 0, 64, 48)).resize((64, 48), Image.NEAREST).save(sortie / "petit_etal_ew.png")        # Petit étal horizontal 2x1.5 cases.
	fontaine = Image.open(f.LPC / "ville" / "fontaine_sharm" / "WaterFountain.png").convert("RGBA")        # Planche de fontaine LPC (128x96).
	fontaine.crop((0, 0, 64, 96)).resize((64, 96), Image.NEAREST).save(sortie / "fontaine.png")            # Fontaine centrale pour le marché C.
	plantes = Image.open(f.LPC / "nature" / "fleurs_plantes_champignons" / "plants.png").convert("RGBA")   # Planche de plantes LPC (512x1024).
	plantes.crop((0, 0, 32, 32)).resize((48, 48), Image.NEAREST).save(sortie / "plante_1.png")             # Touffe d'herbe et fleurs.
	plantes.crop((32, 0, 64, 32)).resize((48, 48), Image.NEAREST).save(sortie / "plante_2.png")            # Fougère / buisson bas.
	plan = f.RACINE / "captures" / "plan_jour_valcreux.png"                  # Capture réelle de Valcreux actuel vue du dessus.
	if plan.exists():                                                        # Vérifie que la capture existe bien avant de la copier.
		Image.open(plan).convert("RGB").resize((320, 240), Image.NEAREST).save(sortie / "valcreux_actuel.png")   # Miniature de référence.


# Renvoie une balise <img> positionnée en absolu dans le plan 960 x 540.
def _img(nom: str, x: int, y: int, w: int, h: int) -> str:
	return (                                                                 # Affiche un sprite pixel art sans lissage flou.
		f'<img src="images/{DOSSIER}/{nom}" alt="" '                         # Chemin vers l'image préparée dans valcreux_dense/.
		f'style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:{h}px;'   # Position et taille exactes sur le plan.
		f'image-rendering:pixelated;pointer-events:none">'                   # Garde les pixels nets.
	)


# Dessine le bandeau du haut commun aux 3 maquettes.
def _bandeau(titre: str, sous_titre: str) -> str:
	return (                                                                 # Barre supérieure avec titre et rappel de taille 84x64.
		f'<div style="position:absolute;left:16px;right:16px;top:10px;'      # Marges en haut de la scène 960 x 540.
		f'padding:6px 14px;background:{FOND};border:2px solid {BORD_OR};'    # Fond sombre et bord doré.
		f'border-radius:8px;display:flex;justify-content:space-between;'     # Écarte titre et sous-titre.
		f'align-items:center;gap:12px">'                                     # Centre verticalement.
		f'<b style="font-size:14px;color:{OR}">{titre}</b>'                  # Titre de la proposition.
		f'<span style="font-size:11px;color:{TEXTE_PALE}">{sous_titre}</span></div>'   # Rappel des contraintes respectées.
	)


# Dessine la barre du bas avec 4 pastilles de synthèse (avantages, inconvénients, sorties, ajouts).
def _barre_bas(elements: tuple) -> str:
	puces = "".join(                                                         # Construit une pastille par point clé.
		f'<div style="flex:1;background:{CASE};border:1px solid {BORD};'     # Boîte sombre uniforme.
		f'border-radius:5px;padding:5px 8px">'                               # Marges internes compactes.
		f'<div style="font-size:10px;font-weight:700;color:{BLEU}">{ref}</div>'   # Étiquette de catégorie.
		f'<div style="font-size:11px;font-weight:700;color:{OR}">{nom}</div>'     # Point clé en or.
		f'<div style="font-size:10px;color:{TEXTE_PALE}">{info}</div></div>'      # Courte explication.
		for ref, nom, info in elements                                       # Boucle sur les 4 blocs du bas.
	)
	return (                                                                 # Conteneur fixé en bas du plan 960 x 540.
		f'<div style="position:absolute;left:16px;right:16px;bottom:10px;'   # Aligné avec le bandeau du haut.
		f'display:flex;gap:8px">{puces}</div>'                               # 4 colonnes égales.
	)


# Dessine une maison vue du dessus (toit de chaume ou ardoise + façade + porte orientée).
def _maison(x: int, y: int, w: int, h: int, nom: str, toit: str = "#8a5a36") -> str:
	return (                                                                 # Bloc bâtiment lisible sur le plan vu du dessus.
		f'<div style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:{h}px;'   # Position et taille sur la carte.
		f'background:linear-gradient(180deg,{toit} 0 58%,#d9c69e 58% 100%);' # Toit en haut, mur clair en bas.
		f'border:2px solid {BORD_OR};border-radius:4px;padding:2px 4px;'     # Bord doré pour bien ressortir.
		f'box-shadow:0 2px 6px rgba(0,0,0,0.55);display:flex;'               # Ombre portée légère.
		f'align-items:center;justify-content:center;text-align:center">'     # Centre le nom du bâtiment.
		f'<span style="font-size:10px;font-weight:700;color:#120f1a;'        # Texte sombre très contrasté.
		f'background:rgba(255,248,230,0.85);padding:1px 4px;border-radius:3px">{nom}</span></div>'   # Pastille lisible.
	)


# Dessine une zone naturelle ou un lieu annexe autour du village (verger, mare, ruines, moulin...).
def _lieu(x: int, y: int, w: int, h: int, nom: str, detail: str, fond: str, bord: str, ajout: bool = False) -> str:
	tag = f' <span style="color:{AJOUT}">[Ajout non demandé]</span>' if ajout else ""   # Signale explicitement un ajout hors consigne.
	return (                                                                 # Cadre souple de zone sur le plan 84 x 64.
		f'<div style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:{h}px;'   # Emprise de la zone.
		f'background:{fond};border:2px dashed {bord};border-radius:8px;'     # Bord en pointillés pour distinguer des maisons.
		f'padding:4px 7px;line-height:1.2">'                                 # Marges internes.
		f'<div style="font-size:11px;font-weight:700;color:{OR}">{nom}{tag}</div>'   # Titre du lieu.
		f'<div style="font-size:10px;color:{TEXTE}">{detail}</div></div>'    # Contenu du lieu.
	)


# Dessine une étiquette de sortie vers les cartes voisines (Ouest, Nord, Est, Sud).
def _sortie(x: int, y: int, texte: str) -> str:
	return (                                                                 # Pastille jaune/or pour chaque sortie atteignable.
		f'<div style="position:absolute;left:{x}px;top:{y}px;'               # Coordonnées au bord du plan.
		f'background:{NOIR};border:1px solid {OR};border-radius:4px;'        # Fond sombre et bord doré.
		f'padding:2px 6px;font-size:10px;font-weight:700;color:{OR}">{texte}</div>'   # Flèche + nom de destination.
	)


# Proposition A : village RESSERRÉ au centre + autres lieux autour (84 x 64 cases), piste d'Issouf.
def _maquette_a() -> str:
	sol = (                                                                  # Fond d'herbe + ruisseau à l'ouest + rues resserrées au centre.
		'<div style="position:absolute;inset:0;background:#355e32"></div>'   # Herbe de la carte 84 x 64.
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<path d="M 165 45 C 140 160, 185 280, 150 480" stroke="#3c82b8" stroke-width="24" fill="none"/>'   # Ruisseau à l'ouest.
		'<rect x="135" y="218" width="52" height="22" rx="3" fill="#7a5430" stroke="#dab867" stroke-width="1.5"/>'   # Pont vers Aldren.
		'<rect x="40" y="220" width="820" height="24" rx="5" fill="#9c7e54"/>'   # Grand-rue est-ouest (praticable, 3-4 cases).
		'<rect x="450" y="65" width="24" height="405" rx="5" fill="#9c7e54"/>'   # Axe nord-sud Lisière <-> Champs.
		'<rect x="330" y="165" width="260" height="145" rx="10" fill="#a8885c"/>'   # Cœur resserré du village.
		'<rect x="320" y="155" width="280" height="165" rx="12" fill="none" stroke="#f2cc73" stroke-width="2" stroke-dasharray="6 4"/>'   # Limite du bourg resserré.
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Titre de la proposition A.
		"A · Village RESSERRÉ au centre + nouveaux lieux autour (piste d'Issouf)",
		"Carte 84 × 64 conservée · Rues de 3-4 cases · 4 sorties gardées",
	)
	coeur = (                                                                # Toutes les maisons regroupées dans le cœur central.
		_maison(55, 178, 72, 34, "Chez Aldren", "#6c5442")                   # Maison d'Aldren à gauche du pont.
		+ _maison(338, 134, 62, 30, "Boulangerie")                           # Boulangerie proche de la place.
		+ _maison(406, 134, 52, 30, "Bram")                                  # Chez Bram collé à la boulangerie.
		+ _maison(482, 134, 72, 30, "Auberge", "#6e6878")                    # Auberge en face de la place.
		+ _maison(562, 134, 56, 30, "Chapelle", "#636875")                   # Chapelle juste à côté.
		+ _maison(338, 256, 58, 30, "Échoppe")                               # Échoppe de Tessa au sud-ouest de la place.
		+ _maison(404, 256, 62, 30, "Forge", "#5c5966")                      # Forge de Brunn.
		+ _maison(482, 256, 52, 30, "Mira / Léna")                           # Maisons resserrées.
		+ _maison(542, 256, 56, 30, "Doyen / Sana")                          # Maisons sud rapprochées.
		+ _img("petit_etal_bleu.png", 412, 194, 34, 34)                      # Petit étal sur la place resserrée.
		+ _img("petit_etal_rouge.png", 470, 194, 34, 34)                     # Second petit étal face à face.
		+ _img("odile.png", 358, 196, 36, 36)                                # Mère Odile près de la place.
		+ _img("tessa.png", 442, 224, 36, 36)                                # Tessa au marché central.
		+ _img("aldren.png", 86, 222, 36, 36)                                # Aldren devant sa maison.
	)
	autour = (                                                               # Les nouveaux décors autour du village resserré.
		_lieu(205, 68, 125, 86, "Bois calme", "Arbres serrés, sentier et fleurs.", "rgba(25,58,28,0.82)", VERT, ajout=True)
		+ _lieu(636, 68, 145, 86, "Vergers", "Pommiers en rangs, paniers.", "rgba(44,78,34,0.82)", VERT, ajout=True)
		+ _lieu(645, 168, 145, 78, "Cimetière & Ruines", "Muret de pierre, vieilles stèles.", "rgba(56,58,66,0.82)", BORD_OR, ajout=True)
		+ _lieu(198, 308, 125, 86, "Mare & roseaux", "Étang paisible près du ruisseau.", "rgba(32,68,94,0.82)", BLEU, ajout=True)
		+ _lieu(628, 306, 155, 88, "Champs clos & Moulin", "Blé, enclos, moulin à vent.", "rgba(88,74,36,0.82)", OR, ajout=True)
		+ _img("plante_1.png", 295, 105, 28, 28)                             # Plantes autour des bois.
		+ _img("plante_2.png", 605, 345, 28, 28)                             # Plantes près des champs.
	)
	sorties = (                                                              # Les 4 sorties restent aux mêmes bords.
		_sortie(18, 224, "◀ Forêt calme")
		+ _sortie(418, 56, "▲ Lisière")
		+ _sortie(835, 224, "Vieille Route ▶")
		+ _sortie(418, 456, "▼ Champs")
	)
	barre = _barre_bas((
		("Ce qui est bien", "Zéro sensation de vide", "Maisons proches, vraies rues de village + 5 lieux autour."),
		("Ce qui est moins bien", "Gros remaniement", "Il faut déplacer les maisons et routes dans valcreux.gd."),
		("Ajouts signalés", "Lieux autour [rose]", "Vergers, mare, ruines, moulin proposés autour du bourg."),
		("Règles gardées", "4 sorties + routes", "Portes, PNJ et routes libres sans raccourcis gardés."),
	))
	return f.ecran(sol + autour + coeur + sorties + bandeau + barre, NOIR, voile=False)


# Proposition B : on garde la taille du village et on remplit CHAQUE vide entre les maisons.
def _maquette_b() -> str:
	sol = (                                                                  # Plan actuel 84 x 64 conservé avec toutes les zones intercalaires remplies.
		'<div style="position:absolute;inset:0;background:#355e32"></div>'   # Herbe de fond.
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<path d="M 155 45 C 125 160, 175 280, 130 480" stroke="#3c82b8" stroke-width="24" fill="none"/>'   # Ruisseau actuel.
		'<rect x="122" y="156" width="52" height="20" rx="3" fill="#7a5430" stroke="#dab867" stroke-width="1.5"/>'   # Pont actuel.
		'<rect x="28" y="158" width="110" height="18" rx="4" fill="#9c7e54"/>'   # Chemin chez Aldren -> Forêt.
		'<rect x="172" y="198" width="710" height="26" rx="5" fill="#9c7e54"/>'  # Grande-rue large actuelle.
		'<rect x="330" y="60" width="24" height="410" rx="5" fill="#9c7e54"/>'   # Axe nord-sud actuel.
		'<rect x="230" y="370" width="530" height="22" rx="4" fill="#9c7e54"/>'  # Grande rue du sud actuelle.
		'<rect x="738" y="210" width="22" height="180" rx="4" fill="#9c7e54"/>' # Avenue est actuelle.
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Titre de la proposition B.
		"B · Garder le plan actuel et REMPLIR chaque vide entre les maisons",
		"0 maison déplacée · Décors existants du jeu · Haies ferment les raccourcis",
	)
	maisons = (                                                              # Emplacements actuels de valcreux.gd.
		_maison(42, 118, 66, 30, "Aldren", "#6c5442")
		+ _maison(215, 118, 56, 28, "Boulangerie")
		+ _maison(302, 118, 48, 28, "Bram")
		+ _maison(410, 146, 68, 28, "Auberge", "#6e6878")
		+ _maison(530, 96, 54, 28, "Chapelle", "#636875")
		+ _maison(622, 146, 50, 28, "Mira")
		+ _maison(718, 146, 50, 28, "Léna")
		+ _maison(410, 256, 64, 28, "Forge", "#5c5966")
		+ _maison(522, 256, 50, 28, "Sana")
		+ _maison(215, 256, 56, 28, "Échoppe")
		+ _maison(305, 330, 56, 28, "Doyen")
		+ _maison(468, 330, 50, 28, "Roland")
		+ _maison(620, 330, 50, 28, "Joren")
	)
	remplissage = (                                                          # Blocs de vie placés dans CHAQUE espace libre entre maisons.
		_lieu(274, 118, 26, 28, "Bois", "Tas", "rgba(74,56,34,0.88)", BORD_OR)
		+ _lieu(356, 122, 48, 52, "Jardin", "Puits, banc, fleurs", "rgba(44,86,40,0.85)", VERT)
		+ _lieu(484, 134, 42, 46, "Linge", "Cordes + tonneaux", "rgba(72,62,48,0.85)", BORD_OR)
		+ _lieu(588, 102, 30, 44, "Muret", "Tombes", "rgba(58,62,70,0.85)", BORD_OR)
		+ _lieu(676, 142, 38, 42, "Potager", "Clôture", "rgba(44,86,40,0.85)", VERT)
		+ _lieu(278, 248, 124, 42, "Cour du marché", "Charrette, caisses, bancs, haie", "rgba(84,68,42,0.85)", OR)
		+ _lieu(478, 248, 40, 44, "Forge", "Bois + eau", "rgba(70,58,46,0.85)", BORD_OR)
		+ _lieu(578, 248, 146, 44, "Verger & clôtures", "Arbres, puits, tas de bois", "rgba(44,86,40,0.85)", VERT)
		+ _lieu(366, 326, 96, 38, "Potagers sud", "Linge, charrette, bancs", "rgba(44,86,40,0.85)", VERT)
		+ _lieu(524, 326, 90, 38, "Enclos & bois", "Moutons, foin, haies", "rgba(76,66,38,0.85)", BORD_OR)
		+ _img("plante_1.png", 190, 224, 28, 28)                             # Plantes en bordure de chemin.
		+ _img("plante_2.png", 772, 248, 28, 28)                             # Plantes côté avenue est.
		+ _img("bram.png", 554, 405, 34, 34)                                 # Bram près de ses moutons au sud.
		+ _img("brunn.png", 426, 290, 34, 34)                                # Brunn devant sa forge.
	)
	sorties = (                                                              # Sorties inchangées.
		_sortie(18, 182, "◀ Forêt calme")
		+ _sortie(302, 54, "▲ Lisière")
		+ _sortie(835, 198, "Vieille Route ▶")
		+ _sortie(302, 456, "▼ Champs")
	)
	barre = _barre_bas((
		("Ce qui est bien", "Très rapide à coder", "On garde tout valcreux.gd ; on ajoute juste des groupes d'objets."),
		("Ce qui est moins bien", "Distances inchangées", "Le village reste grand : on marche toujours autant entre quartiers."),
		("Ajouts signalés", "Aucun ajout", "Uniquement des décors déjà présents (puits, linge, charrettes, haies)."),
		("Règles gardées", "Raccourcis fermés", "Rues larges libres, aucune grande herbe vide, 4 sorties OK."),
	))
	return f.ecran(sol + remplissage + maisons + sorties + bandeau + barre, NOIR, voile=False)


# Proposition C : un vrai MARCHÉ serré au centre avec petits étals, fontaine, caisses et commerçants groupés.
def _maquette_c() -> str:
	sol = (                                                                  # Vue centrée sur la place du marché et les rues qui y mènent.
		'<div style="position:absolute;inset:0;background:#355e32"></div>'   # Herbe autour de la place.
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<rect x="30" y="232" width="900" height="52" fill="#9c7e54"/>'      # Grand-rue est-ouest.
		'<rect x="444" y="50" width="52" height="440" fill="#9c7e54"/>'      # Rue nord-sud.
		'<rect x="265" y="130" width="430" height="260" rx="18" fill="#b49566" stroke="#dab867" stroke-width="2.5"/>'   # Place pavée/terre du marché.
		'<circle cx="480" cy="258" r="56" fill="#9c7e54" stroke="#7a5e3b" stroke-width="2"/>'   # Rond central autour de la fontaine.
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Titre de la proposition C.
		"C · Un vrai MARCHÉ serré au centre (petits étals 2×2, fontaine, commerçants groupés)",
		"Remplace les 2 gros étals 4×3 · Pack déjà présent : lpc/ville/bazar_marche (CC-BY-SA)",
	)
	batiments_tour = (                                                       # Les 4 bâtiments qui encadrent la place du marché.
		_maison(200, 76, 136, 44, "Boulangerie de Mère Odile")
		+ _maison(618, 76, 136, 44, "Auberge « La Lanterne Basse »", "#6e6878")
		+ _maison(200, 404, 136, 44, "Échoppe de Tessa")
		+ _maison(618, 404, 136, 44, "Forge de Brunn", "#5c5966")
	)
	marche = (                                                               # Petits étals serrés + fontaine + caisses + marchands.
		_img("fontaine.png", 450, 206, 60, 90)                               # Fontaine centrale (remplace le puits sur la place).
		+ _img("petit_etal_bleu.png", 322, 166, 56, 56)                      # Petit étal bleu nord-ouest (2x2 cases).
		+ _img("petit_etal_rouge.png", 582, 166, 56, 56)                     # Petit étal rouge nord-est (2x2 cases).
		+ _img("petit_etal_ew.png", 318, 294, 62, 46)                        # Petit étal horizontal sud-ouest.
		+ _img("petit_etal_rouge.png", 582, 292, 56, 56)                     # Petit étal rouge sud-est.
		+ _img("odile.png", 292, 174, 42, 42)                                # Mère Odile derrière son petit étal.
		+ _img("mira.png", 636, 174, 42, 42)                                 # Mira à son étal.
		+ _img("tessa.png", 292, 300, 42, 42)                                # Tessa près de ses poteries.
		+ _img("brunn.png", 636, 300, 42, 42)                                # Brunn près des outils.
		+ _lieu(392, 146, 176, 38, "Caisses, tonneaux & sacs", "Serrés entre les 4 petits stands.", "rgba(80,62,38,0.85)", BORD_OR)
		+ _lieu(714, 198, 210, 74, "Comparaison taille d'étal", "Avant : 1 gros étal (4×3) · Maintenant : 4 petits (2×2).", "rgba(18,15,26,0.92)", OR)
		+ _img("etal_actuel.png", 760, 282, 108, 82)                         # Montre l'ancien étal 4x3 à côté pour comparer.
		+ _lieu(36, 192, 206, 86, "Source des petits étals", "Déjà dans le jeu : bazar_marche (CC-BY-SA 3.0/4.0). Sans GPL : packs CC0 sur OpenGameArt (non téléchargés).", "rgba(18,15,26,0.92)", AJOUT, ajout=True)
	)
	barre = _barre_bas((
		("Ce qui est bien", "Vrai coin vivant", "4 petits étals serrés, fontaine, caisses et marchands groupés."),
		("Ce qui est moins bien", "Ne règle que le centre", "Ne rapproche pas les maisons éloignées (à combiner avec A ou B)."),
		("Ajouts signalés", "Fontaine [rose]", "Fontaine au lieu du puits ; petits étals déjà dans lpc/ville/bazar_marche."),
		("Règles gardées", "Rues libres autour", "On circule facilement autour de la place vers les 4 sorties."),
	))
	return f.ecran(sol + batiments_tour + marche + bandeau + barre, NOIR, voile=False)


# Enveloppe une scène 960 x 540 dans le cadre responsive du site des choix.
def _cadre(ecran: str) -> str:
	return f'<div class="cadre"><div class="echelle">{ecran}</div></div>'   # Réduit l'écran à la largeur de la page du site.


# Renvoie la page « Valcreux : rendre le village dense et vivant » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C.
		"id": "valcreux_dense",                                              # Identifiant unique demandé pour la page.
		"nom": "Valcreux plus dense",                                        # Nom court affiché dans l'onglet du site.
		"titre": "Valcreux : corriger la sensation de vide et le marché",    # Grand titre en haut de la page.
		"intro": (                                                           # Rappel de la remarque d'Issouf et des contraintes.
			"Remarque d'Issouf (22/12) : « la carte est grande mais on la sent vide ; "
			"le coin des commerçants est mal organisé ; il n'y a pas des planches de boutique plus petites ? ». "
			"Les 3 plans respectent les 84 × 64 cases, les routes libres sans raccourcis, et gardent toutes les "
			"portes, les PNJ et les 4 sorties atteignables (Forêt calme à l'ouest, Lisière, Vieille Route, Champs). "
			"Note sur les petits étals : le dossier assets/graphismes/lpc/ville/bazar_marche/ contient déjà des "
			"étals 2×2 cases (bazaar_table-ns-blue/red, CC-BY-SA 3.0/4.0, OpenGameArt node/81369). "
			"Propositions A, B et C combinables (ex : A + C ou B + C)."
		),
		"choisir": [                                                         # Les trois propositions A, B, C.
			p(
				"A",
				"Village resserré au centre + nouveaux lieux autour",
				"Ce qui est bien : supprime le vide entre les maisons et donne d'autres lieux à explorer autour "
				"(vergers, bois, mare, ruines, moulin). Ce qui est moins bien : demande de déplacer maisons et routes. "
				"Ajout non demandé signalé : les 5 nouveaux lieux autour (piste proposée par Issouf).",
				_cadre(_maquette_a()),
			),
			p(
				"B",
				"Garder la taille actuelle et remplir chaque vide",
				"Ce qui est bien : aucun déplacement de maison, très rapide à faire avec les décors existants "
				"(jardins, potagers, puits, bois, charrettes, linge, bancs). Ce qui est moins bien : les distances "
				"entre les quartiers restent grandes.",
				_cadre(_maquette_b()),
			),
			p(
				"C",
				"Un vrai marché serré au centre avec petits étals",
				"Ce qui est bien : réorganise le coin des commerçants autour d'une place serrée avec 4 petits étals "
				"(2×2 au lieu de 4×3), fontaine, caisses et tonneaux. Ce qui est moins bien : ne règle que le centre "
				"(idéal combiné avec A ou B). Ajout non demandé signalé : la fontaine à la place du puits.",
				_cadre(_maquette_c()),
			),
		],
	}]
