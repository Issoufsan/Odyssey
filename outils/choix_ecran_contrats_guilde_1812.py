# choix_ecran_contrats_guilde_1812.py : maquettes du 18/12 pour « Écran : Tableau des contrats de la Guilde et Rang E » (propositions A, B, C).

import html                                                                  # Pour protéger les textes affichés dans les blocs HTML.
from PIL import Image                                                        # Pour découper le vrai sprite du chat roux dans chats.png.
import fabriquer_choix as f                                                  # Couleurs, icônes et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "ecran_contrats_guilde"                            # Dossier cible des images copiées pour cette page.
CAPTURE_FOND = f.RACINE / "captures" / "interieur_auberge.png"               # Vraie capture d'intérieur du jeu utilisée comme fond.
PLANCHE_CHATS = f.LPC / "animaux" / "chats_bluecarrot" / "chats.png"         # Vraie planche LPC des chats du jeu.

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
VERT = "#9ee88c"                                                             # Vert des contrats ouverts au Rang E.
ROUGE = "#e05a5a"                                                            # Rouge pour l'alerte du Puits aux Rats ou un rang bloqué.
BOIS = "#4a3222"                                                             # Brun chaud pour le panneau de bois de la Guilde.
BOIS_CLAIR = "#6e4b32"                                                       # Bordure bois clair pour les cadres de tableau.
PARCHEMIN = "#e7d6b1"                                                        # Teinte parchemin clair pour les contrats épinglés.
ENCRE = "#2b1d14"                                                            # Encre sombre lisible sur parchemin.
CIRE = "#a83232"                                                             # Rouge cire pour le sceau de la Guilde des Arpenteurs.

COULEURS_RANG = {                                                            # Couleurs associées aux badges de rang (E, B, A).
	"E": "#9ee88c",                                                          # Vert novice pour le Rang E (médaillon de départ).
	"B": "#5299f2",                                                          # Bleu pour le Rang B (arpenteur confirmé).
	"A": "#f2cc73",                                                          # Or vif pour le Rang A (élite de la Guilde).
}

BADGES_RANG = (                                                              # Les trois badges de rang montrés sur l'écran (E, B, A).
	("E", "Rang E", "Ac_Medal01", "Novice (actuel)", True, "Obtenu en Scène 5 devant le Cristal Éteint."),
	("B", "Rang B", "Ac_Medal02", "Confirmé (verrouillé)", False, "Débloque les contrats de Brèche moyenne."),
	("A", "Rang A", "Ac_Medal03", "Élite (verrouillé)", False, "Contrats majeurs et missions de Hautegarde."),
)

CONTRATS = (                                                                 # Contrats affichés sur le panneau de la Guilde.
	(                                                                        # Contrat urgent de la Scène 5.
		"Le Puits aux Rats",                                                 # Titre du contrat.
		"E",                                                                 # Rang minimum requis.
		"I_Scroll02",                                                        # Icône de parchemin urgent.
		"Urgent · Brèche novice",                                            # Statut affiché.
		"Sous Hautegarde",                                                   # Lieu du contrat.
		"60 pièces + Carte",                                                 # Récompense affichée.
		"Alerte donnée par Garance : une Brèche pour novices s'est ouverte sous la cité. « Rang-E » donne un coup de patte sur cette affiche.",
		True,                                                                # Contrat accessible dès le Rang E.
		True,                                                                # Signalé par le chat « Rang-E ».
	),
	(                                                                        # Deuxième contrat Rang E.
		"Escorte sur la Vieille Route",                                      # Titre du contrat.
		"E",                                                                 # Rang minimum requis.
		"I_Scroll",                                                          # Icône de parchemin simple.
		"Ouvert · Rang E",                                                   # Statut affiché.
		"Vieille Route",                                                     # Lieu du contrat.
		"45 pièces",                                                         # Récompense affichée.
		"Protéger le chariot de Fenouil entre le Relais du Vieux Pont et les faubourgs larges de Hautegarde.",
		True,                                                                # Contrat accessible dès le Rang E.
		False,                                                               # Pas d'alerte spéciale du chat.
	),
	(                                                                        # Troisième contrat Rang E.
		"Poissons pour le chat inspecteur",                                  # Titre du contrat.
		"E",                                                                 # Rang minimum requis.
		"I_C_Fish",                                                          # Icône de poisson frais.
		"Secret · Rang-E",                                                   # Statut affiché.
		"Guilde (Hautegarde)",                                               # Lieu du contrat.
		"Gemme brute du Val",                                                # Récompense cachée.
		"Offrir un poisson du Relais à « Rang-E » (ou venir avec Sept) : il ronronne et fait tomber une Gemme sous le banc.",
		True,                                                                # Accessible dès le Rang E.
		False,                                                               # Interaction secrète directe.
	),
	(                                                                        # Contrat verrouillé de Rang B.
		"Patrouille de Pierrelune",                                          # Titre du contrat.
		"B",                                                                 # Rang minimum requis.
		"I_Map",                                                             # Icône de carte.
		"Verrouillé · Rang B",                                               # Statut verrouillé.
		"Carrière de Pierrelune",                                            # Lieu du contrat.
		"150 pièces",                                                        # Récompense affichée.
		"Surveiller les convois de minerai vers les quartiers hauts de Hautegarde. Nécessite le sceau de Rang B.",
		False,                                                               # Verrouillé pour un Rang E.
		False,                                                               # Pas d'alerte du chat.
	),
	(                                                                        # Contrat verrouillé de Rang A.
		"Enquête sur la Brèche Rouge",                                       # Titre du contrat.
		"A",                                                                 # Rang minimum requis.
		"Ac_Medal04",                                                        # Icône de médaille supérieure.
		"Verrouillé · Rang A",                                               # Statut verrouillé.
		"Frontière du Val",                                                  # Lieu du contrat.
		"400 pièces",                                                        # Récompense affichée.
		"Mission d'élite réservée aux détenteurs du badge Rang A et du grand sceau de la Guilde.",
		False,                                                               # Verrouillé pour un Rang E.
		False,                                                               # Pas d'alerte du chat.
	),
)

NOTES_BIBLE = (                                                              # Repères de la bible et règles d'Issouf affichés sous l'écran.
	("Scène 5 — Hautegarde (bible/ch1_scenes_dialogues.md)", (
		("Plan d'ouverture et intérieur de la Guilde", "proposé par Claude",
			"Contre-plongée sur les hauts remparts de Hautegarde, puis intérieur de la Guilde : grand tableau des contrats où dort « Rang-E », et Cristal d'Éveil éteint sur le comptoir de Garance."),
		("Gestes et dialogues de l'inscription", "proposé par Claude",
			"Silence gêné de 3 secondes sur le cristal muet. Garance remet le Médaillon de Rang E et la Carte en parchemin du Val d'Aube, puis lance l'alerte du Puits aux Rats."),
		("Choix de dialogue devant le tableau", "proposé par Claude",
			"1) « Merci. Je ferai mes preuves. » (+1 Guilde) · 2) « Un chat dort sur les contrats ? » (+1 Garance) · 3) « Qui gère l'équipement ici ? » (renvoie vers Ulric)."),
	)),
	("Secret 3 — « Rang-E », le chat inspecteur (bible/ch1_secrets_minijeux.md)", (
		("Comportement sur le tableau des missions", "base bible · détails proposés par Claude",
			"Parler à « Rang-E » avec un poisson pêché au Relais ou avec Sept dans l'équipe : il ronronne, frappe l'affiche la plus dangereuse et fait tomber une Gemme brute du Val d'Aube sous le banc."),
	)),
	("Règles d'Issouf pour Hautegarde et les cartes", (
		("Grandes villes en 2 ou 3 cartes (quartiers)", "règle d'Issouf",
			"Hautegarde est découpée en quartiers reliés (bas quartier, place de la Guilde, remparts) plutôt qu'une seule carte trop serrée."),
		("Rues larges et cartes jamais vides", "règle d'Issouf",
			"Rues larges pour circuler à l'aise ; plantes, bancs, tonneaux, affiches et décor partout, dehors comme dans la Guilde."),
	)),
)


# Copie les vraies images du jeu (capture, icônes RPG, sprite découpé du chat roux) dans images/ecran_contrats_guilde/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	if CAPTURE_FOND.exists():                                                # Vérifie que la capture d'intérieur existe dans captures/.
		(DOSSIER_DEST / "fond_guilde.png").write_bytes(CAPTURE_FOND.read_bytes())   # Copie le fond de la Guilde vers le site des choix.
	if PLANCHE_CHATS.exists():                                               # Vérifie que la planche LPC des chats existe.
		planche = Image.open(PLANCHE_CHATS).convert("RGBA")                  # Ouvre la planche des chats en RGBA.
		chat_roux = planche.crop((256, 64, 288, 96))                         # Découpe le chat roux de face (colonne0=256, ligne BAS=2, cellule=32).
		chat_roux.resize((96, 96), Image.NEAREST).save(DOSSIER_DEST / "chat_rang_e.png")   # Enregistre le sprite net sans flou.
	icones = {                                                               # Liste des vraies icônes RPG nécessaires à cette page.
		"Ac_Medal01", "Ac_Medal02", "Ac_Medal03", "Ac_Medal04",              # Badges de Rang E, B, A et médaille supérieure.
		"I_Scroll", "I_Scroll02", "I_Map", "I_C_Fish",                       # Parchemins de contrat, carte et poisson.
		"I_GoldCoin", "I_Amethist", "I_Crystal01",                           # Pièce d'or, gemme brute et cristal d'Éveil.
	}
	for nom in sorted(icones):                                               # Parcourt chaque icône à copier.
		src = f.ICONES_JEU / f"{nom}.png"                                    # Chemin source dans le pack d'icônes RPG du jeu.
		if src.exists():                                                     # Vérifie que le fichier existe avant copie.
			(DOSSIER_DEST / f"{nom}.png").write_bytes(src.read_bytes())      # Copie l'icône vers images/ecran_contrats_guilde/.


# Renvoie une balise image pixelisée vers une image copiée dans images/ecran_contrats_guilde/.
def _img(nom_fichier: str, taille: int = 32, alt: str = "") -> str:
	return (                                                                 # Image pixelisée sans flou de mise à l'échelle.
		f'<img src="images/ecran_contrats_guilde/{nom_fichier}" alt="{html.escape(alt)}" '
		f'style="width:{taille}px;height:{taille}px;image-rendering:pixelated;flex-shrink:0">'
	)


# Renvoie le badge de rang (E, B ou A) avec son médaillon du jeu et son état (actif ou verrouillé).
def _badge_rang(lettre: str, titre: str, icone: str, etat: str, actif: bool) -> str:
	coul = COULEURS_RANG[lettre]                                             # Couleur du rang (vert E, bleu B, or A).
	opacite = "1" if actif else "0.52"                                       # Estompe les rangs B et A encore verrouillés.
	fond = CASE_VIVE if actif else CASE                                      # Fond plus vif sur le badge obtenu (Rang E).
	return (                                                                 # Pastille compacte avec médaillon, lettre et statut.
		f'<div style="display:flex;align-items:center;gap:6px;padding:4px 9px;'
		f'background:{fond};border:1px solid {coul};border-radius:6px;opacity:{opacite}">'
		f'{_img(f"{icone}.png", 22, titre)}'
		f'<div style="line-height:1.15"><div style="font-size:12px;font-weight:700;color:{coul}">{html.escape(titre)}</div>'
		f'<div style="font-size:10px;color:{TEXTE_PALE}">{html.escape(etat)}</div></div></div>'
	)


# Renvoie le sceau de cire rouge de la Guilde des Arpenteurs.
def _sceau_guilde(texte: str = "Sceau Guilde") -> str:
	return (                                                                 # Cachet rond rouge cire bordé d'or.
		f'<div style="display:inline-flex;align-items:center;gap:5px;padding:3px 9px;'
		f'background:{CIRE};border:2px solid {OR};border-radius:999px;'
		f'font-size:11px;font-weight:700;color:{TEXTE}">'
		f'<span>✦</span><span>{html.escape(texte)}</span></div>'
	)


# Renvoie le fond du jeu en 960 x 540 recouvert du voile sombre.
def _decor(contenu: str) -> str:
	fond_img = (                                                             # Vraie capture d'intérieur du jeu étirée dans le cadre 960 x 540.
		'<img src="images/ecran_contrats_guilde/fond_guilde.png" alt="Intérieur de la Guilde" '
		'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;image-rendering:pixelated">'
	)
	voile = f'<div style="position:absolute;inset:0;background:{VOILE}"></div>'   # Voile sombre derrière la fenêtre.
	return f.ecran(fond_img + voile + contenu, NOIR, voile=False)          # Assemble l'écran sans double voile.


# Dessine l'en-tête commun du tableau de la Guilde : titre, rang actuel et badges E / B / A.
def _entete_guilde(sous_titre: str) -> str:
	badges = "".join(                                                        # Aligne les trois badges E, B, A en haut à droite.
		_badge_rang(l, t, ic, st, act) for l, t, ic, st, act, _ in BADGES_RANG
	)
	return (                                                                 # Bandeau haut avec titre doré, sceau et rangs E / B / A.
		f'<div style="display:flex;justify-content:space-between;align-items:center;gap:10px;'
		f'padding-bottom:8px;border-bottom:1px solid {BORD}">'
		f'<div style="display:flex;flex-direction:column;gap:2px">'
		f'<div style="display:flex;align-items:center;gap:8px">'
		f'<b style="font-size:17px;color:{OR}">Tableau des contrats — Guilde de Hautegarde</b>'
		f'{_sceau_guilde("Rang E actif")}</div>'
		f'<span style="font-size:12px;color:{TEXTE_PALE}">{html.escape(sous_titre)} · Cristal d\'Éveil : muet</span></div>'
		f'<div style="display:flex;align-items:center;gap:6px">{badges}</div></div>'
	)


# Dessine la barre d'aide du bas de l'écran 960 x 540.
def _pied_guilde(aide: str) -> str:
	return (                                                                 # Bandeau bas avec touches et rappel secret de « Rang-E ».
		f'<div style="display:flex;justify-content:space-between;align-items:center;'
		f'font-size:12px;color:{TEXTE_PALE};padding-top:6px;border-top:1px solid {BORD}">'
		f'<span>{html.escape(aide)}</span>'
		f'<span style="display:inline-flex;align-items:center;gap:5px;color:{OR}">'
		f'{_img("I_C_Fish.png", 16, "Poisson")}Parler à « Rang-E » (poisson ou Sept)</span></div>'
	)


# Dessine la proposition A : panneau de bois de la Guilde avec parchemins épinglés et « Rang-E » perché dessus.
def _maquette_a() -> str:
	affiches = []                                                            # Liste des affiches en parchemin sur le panneau de bois.
	for i, (titre, rang, ic, statut, lieu, recomp, _, ouvert, alerte_chat) in enumerate(CONTRATS[:4]):   # Prend 4 contrats pour la grille 2x2.
		c_rang = COULEURS_RANG[rang]                                         # Couleur du badge de rang.
		bord = ROUGE if alerte_chat else (BORD_OR if ouvert else BORD)       # Met en avant l'affiche touchée par « Rang-E ».
		fond_carte = PARCHEMIN if ouvert else "#3a2e28"                      # Parchemin clair si ouvert, bois sombre si verrouillé.
		c_texte = ENCRE if ouvert else TEXTE_PALE                            # Encre sombre sur parchemin, pâle si verrouillé.
		tag_chat = (                                                         # Pastille montrant le coup de patte de « Rang-E ».
			f'<span style="padding:2px 6px;border-radius:4px;background:{CIRE};color:{TEXTE};font-size:10px;font-weight:700">'
			f'Coup de patte de Rang-E</span>' if alerte_chat else ""
		)
		affiches.append(                                                     # Affiche de contrat avec sceau, rang et récompense.
			f'<div style="background:{fond_carte};border:2px solid {bord};border-radius:6px;padding:9px 11px;'
			f'display:flex;flex-direction:column;justify-content:space-between;gap:5px;opacity:{"1" if ouvert else "0.78"}">'
			f'<div style="display:flex;justify-content:space-between;align-items:center;gap:6px">'
			f'<div style="display:flex;align-items:center;gap:7px">'
			f'{_img(f"{ic}.png", 26, titre)}'
			f'<div><div style="font-size:13px;font-weight:700;color:{c_texte}">{html.escape(titre)}</div>'
			f'<div style="font-size:11px;color:{CIRE if alerte_chat else c_texte}">{html.escape(statut)} · {html.escape(lieu)}</div></div></div>'
			f'<span style="padding:2px 7px;border-radius:4px;background:{NOIR};border:1px solid {c_rang};'
			f'color:{c_rang};font-size:11px;font-weight:700">Rang {rang}</span></div>'
			f'<div style="display:flex;justify-content:space-between;align-items:center;font-size:11px;color:{c_texte}">'
			f'<span style="display:inline-flex;align-items:center;gap:4px;font-weight:700">'
			f'{_img("I_GoldCoin.png", 14, "Pièces")}{html.escape(recomp)}</span>{tag_chat}</div></div>'
		)
	bandeau_chat = (                                                         # Coin du panneau où dort « Rang-E » le chat roux.
		f'<div style="display:flex;align-items:center;gap:10px;padding:6px 10px;background:{CASE};'
		f'border:1px solid {BORD_OR};border-radius:6px">'
		f'{_img("chat_rang_e.png", 44, "Rang-E le chat roux")}'
		f'<div style="font-size:12px;color:{TEXTE};line-height:1.3;flex:1">'
		f'<b style="color:{OR}">« Rang-E », le chat inspecteur</b> (proposé par Claude) : dort sur le panneau. '
		f'Il donne un coup de patte sur l\'affiche du Puits aux Rats pour prévenir les novices.</div>'
		f'{_img("I_Amethist.png", 24, "Gemme brute")}</div>'
	)
	panneau = (                                                              # Panneau en bois encadrant les affiches.
		f'<div style="flex:1;background:{BOIS};border:3px solid {BOIS_CLAIR};border-radius:8px;padding:10px;'
		f'display:flex;flex-direction:column;gap:8px">'
		f'<div style="display:grid;grid-template-columns:repeat(2,1fr);gap:8px;flex:1">{"".join(affiches)}</div>'
		f'{bandeau_chat}</div>'
	)
	fenetre = (                                                              # Fenêtre centrée aux couleurs StyleMenu.
		f'<div style="position:absolute;left:36px;right:36px;top:22px;bottom:22px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:12px 14px;'
		f'display:flex;flex-direction:column;gap:8px">'
		f'{_entete_guilde("A : Panneau de bois et parchemins épinglés")}'
		f'{panneau}'
		f'{_pied_guilde("Flèches : choisir un contrat · E : accepter · C : caresser Rang-E")}</div>'
	)
	return _decor(fenetre)                                                   # Renvoie la scène A complète.


# Dessine la proposition B : liste des contrats à gauche et fiche détaillée + sceau + Rang-E à droite.
def _maquette_b() -> str:
	lignes = []                                                              # Liste des 5 contrats à gauche (E, B, A).
	for i, (titre, rang, ic, statut, _, recomp, _, ouvert, _) in enumerate(CONTRATS):   # Parcourt les 5 contrats.
		actif = i == 0                                                       # Sélectionne « Le Puits aux Rats » par défaut.
		c_rang = COULEURS_RANG[rang]                                         # Couleur du badge de rang.
		lignes.append(                                                       # Ligne compacte avec icône, titre et pastille de rang.
			f'<div style="display:flex;align-items:center;gap:8px;padding:6px 9px;border-radius:6px;'
			f'background:{CASE_VIVE if actif else CASE};border:1px solid {OR if actif else BORD};'
			f'opacity:{"1" if ouvert else "0.62"}">'
			f'{_img(f"{ic}.png", 24, titre)}'
			f'<div style="flex:1;min-width:0">'
			f'<div style="font-size:12px;font-weight:700;color:{OR if actif else TEXTE}">{html.escape(titre)}</div>'
			f'<div style="font-size:10px;color:{TEXTE_PALE}">{html.escape(statut)} · {html.escape(recomp)}</div></div>'
			f'<span style="padding:2px 6px;border-radius:4px;background:{NOIR};border:1px solid {c_rang};'
			f'color:{c_rang};font-size:11px;font-weight:700">{rang}</span></div>'
		)
	fiche = (                                                                # Fiche détaillée à droite avec sceau, Cristal Éteint et chat.
		f'<div style="background:{CASE};border:2px solid {OR};border-radius:8px;padding:12px;'
		f'display:flex;flex-direction:column;justify-content:space-between;gap:8px">'
		f'<div style="display:flex;flex-direction:column;gap:7px">'
		f'<div style="display:flex;justify-content:space-between;align-items:center">'
		f'<div style="display:flex;align-items:center;gap:8px">'
		f'{_img("I_Scroll02.png", 34, "Contrat urgent")}'
		f'<div><b style="font-size:15px;color:{OR}">Le Puits aux Rats</b>'
		f'<div style="font-size:11px;color:{ROUGE}">Alerte Scène 5 · Rang E requis</div></div></div>'
		f'{_sceau_guilde("Validé Garance")}</div>'
		f'<div style="font-size:12px;color:{TEXTE};line-height:1.38">'
		f'Brèche pour novices ouverte sous Hautegarde. Garance remet le Médaillon de Rang E et la Carte du Val d\'Aube.</div>'
		f'<div style="display:flex;align-items:center;gap:8px;padding:6px 8px;background:{NOIR};'
		f'border:1px solid {BORD};border-radius:6px">'
		f'{_img("I_Crystal01.png", 26, "Cristal éteint")}'
		f'<span style="font-size:11px;color:{TEXTE_PALE}">Cristal d\'Éveil : aucune lueur (Scène 5, proposé par Claude).</span></div>'
		f'<div style="display:flex;align-items:center;gap:8px;padding:6px 8px;background:{NOIR};'
		f'border:1px solid {BORD_OR};border-radius:6px">'
		f'{_img("chat_rang_e.png", 36, "Rang-E")}'
		f'<span style="font-size:11px;color:{TEXTE}">« Rang-E » pose la patte sur ce contrat. (Poisson ou Sept → Gemme brute).</span></div></div>'
		f'<div style="display:flex;justify-content:space-between;align-items:center;padding-top:6px;border-top:1px solid {BORD}">'
		f'<span style="display:inline-flex;align-items:center;gap:5px;font-size:12px;color:{OR};font-weight:700">'
		f'{_img("I_GoldCoin.png", 16, "Pièces")}60 pièces + {_img("I_Map.png", 16, "Carte")}Carte</span>'
		f'<span style="padding:5px 12px;border-radius:5px;background:{CASE_VIVE};border:2px solid {VERT};'
		f'color:{VERT};font-size:12px;font-weight:700">Accepter (E)</span></div></div>'
	)
	fenetre = (                                                              # Fenêtre centrée à deux colonnes (liste + fiche).
		f'<div style="position:absolute;left:36px;right:36px;top:22px;bottom:22px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:12px 14px;'
		f'display:flex;flex-direction:column;gap:8px">'
		f'{_entete_guilde("B : Liste des contrats + fiche détaillée et sceau")}'
		f'<div style="display:grid;grid-template-columns:1.05fr 1.15fr;gap:10px;flex:1;min-height:0">'
		f'<div style="display:flex;flex-direction:column;gap:5px;justify-content:center">{"".join(lignes)}</div>'
		f'{fiche}</div>'
		f'{_pied_guilde("↑ ↓ : parcourir · E : accepter le contrat · Échap : fermer")}</div>'
	)
	return _decor(fenetre)                                                   # Renvoie la scène B complète.


# Dessine la proposition C : grande carte centrale de contrat + barre des badges Rang E / B / A en bas.
def _maquette_c() -> str:
	vitrine = (                                                              # Grande carte centrale mettant le contrat et le chat en vedette.
		f'<div style="flex:1;display:flex;align-items:center;justify-content:center;gap:14px">'
		f'<div style="padding:9px 13px;background:{CASE};border:1px solid {BORD};border-radius:6px;'
		f'font-size:18px;color:{OR}">◀</div>'
		f'<div style="width:620px;background:{PARCHEMIN};border:3px solid {CIRE};border-radius:8px;padding:14px 16px;'
		f'display:grid;grid-template-columns:116px 1fr;gap:14px;align-items:center">'
		f'<div style="display:flex;flex-direction:column;align-items:center;gap:6px;background:{NOIR};'
		f'border:2px solid {OR};border-radius:8px;padding:8px">'
		f'{_img("chat_rang_e.png", 68, "Rang-E")}'
		f'<span style="font-size:11px;font-weight:700;color:{OR}">« Rang-E »</span></div>'
		f'<div style="display:flex;flex-direction:column;gap:6px">'
		f'<div style="display:flex;justify-content:space-between;align-items:center;gap:8px">'
		f'<b style="font-size:18px;color:{ENCRE}">Contrat #1 : Le Puits aux Rats</b>'
		f'{_sceau_guilde("Rang E")}</div>'
		f'<div style="font-size:12px;color:{CIRE};font-weight:700">Brèche novice sous Hautegarde · Scène 5</div>'
		f'<div style="font-size:12px;color:{ENCRE};line-height:1.4">'
		f'Le Cristal d\'Éveil est resté éteint, mais Garance te remet le Médaillon de Rang E. '
		f'« Rang-E » tapote cette affiche pour t\'avertir du danger.</div>'
		f'<div style="display:flex;justify-content:space-between;align-items:center;margin-top:2px">'
		f'<span style="display:inline-flex;align-items:center;gap:6px;font-size:13px;font-weight:700;color:{ENCRE}">'
		f'{_img("I_GoldCoin.png", 16, "Pièces")}60 pièces · {_img("I_Amethist.png", 16, "Gemme")}Gemme si poisson</span>'
		f'<span style="padding:5px 12px;border-radius:5px;background:{NOIR};border:2px solid {OR};'
		f'color:{OR};font-size:12px;font-weight:700">Prendre (E)</span></div></div></div>'
		f'<div style="padding:9px 13px;background:{CASE};border:1px solid {BORD};border-radius:6px;'
		f'font-size:18px;color:{OR}">▶</div></div>'
	)
	barre_rangs = "".join(                                                   # Barre du bas montrant les 3 paliers E, B, A.
		f'<div style="display:flex;align-items:center;gap:8px;padding:6px 12px;border-radius:6px;'
		f'background:{CASE_VIVE if act else CASE};border:2px solid {COULEURS_RANG[l] if act else BORD};'
		f'opacity:{"1" if act else "0.65"}">'
		f'{_img(f"{ic}.png", 26, t)}'
		f'<div><div style="font-size:12px;font-weight:700;color:{COULEURS_RANG[l]}">{html.escape(t)}</div>'
		f'<div style="font-size:10px;color:{TEXTE_PALE}">{html.escape(desc)}</div></div></div>'
		for l, t, ic, _, act, desc in BADGES_RANG
	)
	fenetre = (                                                              # Fenêtre centrée avec vitrine parchemin + paliers E / B / A.
		f'<div style="position:absolute;left:36px;right:36px;top:22px;bottom:22px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:12px 14px;'
		f'display:flex;flex-direction:column;gap:8px">'
		f'{_entete_guilde("C : Grande affiche parchemin + barre des badges E / B / A")}'
		f'{vitrine}'
		f'<div style="display:flex;justify-content:center;gap:10px">{barre_rangs}</div>'
		f'{_pied_guilde("◀ ▶ : contrat suivant · E : prendre · Échap : fermer")}</div>'
	)
	return _decor(fenetre)                                                   # Renvoie la scène C complète.


# Construit la fiche dépliable sous la maquette avec les notes de la bible et les règles d'Issouf.
def _notes_html(ouvert: bool = False) -> str:
	blocs = []                                                               # Liste des sections de notes.
	for titre_section, entrees in NOTES_BIBLE:                               # Parcourt Scène 5, Secret 3 et Règles d'Issouf.
		cartes = []                                                          # Cartes de la section.
		for titre, etiquette, desc in entrees:                               # Parcourt chaque point de la section.
			est_claude = "Claude" in etiquette                               # Met en évidence tout ce qui est « proposé par Claude ».
			bord = OR if est_claude else VERT                                # Or pour « proposé par Claude », vert pour les règles d'Issouf.
			cartes.append(                                                   # Carte lisible avec étiquette explicite.
				f'<div style="background:{CASE};border:1px solid {bord};border-radius:8px;padding:10px;'
				f'display:flex;flex-direction:column;gap:5px">'
				f'<div style="display:flex;justify-content:space-between;align-items:center;gap:8px">'
				f'<b style="font-size:13px;color:{TEXTE}">{html.escape(titre)}</b>'
				f'<span style="font-size:11px;font-weight:700;color:{bord}">{html.escape(etiquette)}</span></div>'
				f'<div style="font-size:12px;color:{TEXTE_PALE};line-height:1.4">{html.escape(desc)}</div></div>'
			)
		blocs.append(                                                        # Titre de section suivi d'une grille souple.
			f'<h4 style="margin:12px 0 6px;font-size:14px;color:{OR}">{html.escape(titre_section)}</h4>'
			f'<div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(260px,1fr));gap:10px">'
			f'{"".join(cartes)}</div>'
		)
	etat = " open" if ouvert else ""                                         # Ouvre d'office sur la proposition A.
	return (                                                                 # Bloc dépliable sous l'écran 960 x 540.
		f'<details{etat} style="margin-top:12px;background:{NOIR};border:1px solid {BORD_OR};'
		f'border-radius:8px;padding:10px 14px">'
		f'<summary style="cursor:pointer;font-size:14px;font-weight:700;color:{OR}">'
		f'Repères de la bible (éléments proposés par Claude) et règles d\'Issouf pour Hautegarde</summary>'
		f'{"".join(blocs)}</details>'
	)


# Assemble l'écran 960 x 540 puis la fiche des repères de la bible et règles d'Issouf.
def _vue_complete(maquette: str, ouvert: bool = False) -> str:
	cadre = f'<div class="cadre"><div class="echelle">{maquette}</div></div>'   # Réduit l'écran 960 x 540 à la page.
	return cadre + _notes_html(ouvert=ouvert)                                # Place les notes juste en dessous.


# Renvoie la page « Écran : Tableau des contrats de la Guilde et Rang E » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C.
		"id": "ecran_contrats_guilde",                                       # Clé unique de la page dans le site des choix.
		"nom": "Écran : Tableau des contrats de la Guilde et Rang E",         # Nom court dans la liste du site.
		"titre": "Écran : Tableau des contrats de la Guilde et Rang E",       # Grand titre en haut de la page.
		"intro": (                                                           # Explication claire des maquettes A, B, C pour Issouf.
			"Voici 3 propositions (A, B, C) pour le Tableau des contrats de la Guilde des Arpenteurs à Hautegarde "
			"(Scène 5, Cristal Éteint, badge et sceau Rang E / B / A, et le chat inspecteur « Rang-E »). "
			"Tu peux mélanger les éléments de A, B et C. Tout ce qui vient d'une proposition de Claude dans la bible "
			"est marqué « proposé par Claude »."
		),
		"choisir": [                                                         # Les trois façons de présenter le tableau des contrats.
			p(
				"A",
				"Panneau de bois et parchemins épinglés",
				"Ce qui est bien : vrai look de tableau de guilde avec affiches en parchemin et « Rang-E » posé dessous. "
				"Ce qui est moins bien : moins de place pour le texte long de chaque contrat.",
				_vue_complete(_maquette_a(), ouvert=True),
			),
			p(
				"B",
				"Liste des contrats + fiche détaillée et sceau",
				"Ce qui est bien : on voit tous les rangs (E, B, A) à gauche et tout le détail + le Cristal Éteint à droite. "
				"Ce qui est moins bien : ambiance plus proche d'un menu classique que d'un panneau en bois.",
				_vue_complete(_maquette_b()),
			),
			p(
				"C",
				"Grande affiche parchemin + barre des badges E / B / A",
				"Ce qui est bien : met en valeur le chat « Rang-E », le sceau rouge et la progression E → B → A en bas. "
				"Ce qui est moins bien : oblige à défiler les contrats un par un.",
				_vue_complete(_maquette_c()),
			),
		],
	}]
