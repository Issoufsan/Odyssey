# choix_ecran_carte_breches_1812.py : maquettes du 18/12 pour « Écran : Carte des Brèches du chapitre 1 » (propositions A, B, C).

import html                                                                  # Pour protéger les textes affichés dans les cartes HTML.
import fabriquer_choix as f                                                  # Couleurs, icônes et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "ecran_carte_breches"                              # Dossier cible des icônes et captures copiées pour cette page.
CAPTURE_FOND = f.RACINE / "captures" / "jour_valcreux_pont.png"              # Vraie capture de Valcreux utilisée comme fond de l'écran.
CAPTURE_VALCREUX = f.RACINE / "captures" / "jour_valcreux_sortie_VersHautegarde.png"   # Capture réelle de Valcreux pour les fiches.
CAPTURE_FORET = f.RACINE / "captures" / "jour_lisiere_clairiere.png"         # Capture réelle de la forêt dense pour les fiches.

NOIR = "#120f1a"                                                             # Fond opaque des fenêtres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.96)"                                              # Fond légèrement transparent (StyleMenu.FOND).
VOILE = "rgba(10, 7, 16, 0.68)"                                              # Voile sombre posé sur le jeu (StyleMenu.VOILE).
BORD_OR = "#dab867"                                                          # Bord doré d'une fenêtre (StyleMenu.BORD_OR).
OR = "#f2cc73"                                                               # Or vif des titres et du repère actif (StyleMenu.OR_VIF).
CASE = "#1c1726"                                                             # Fond d'une case ou d'une carte (StyleMenu.CASE).
CASE_VIVE = "#251d33"                                                        # Fond d'une case sélectionnée (StyleMenu.CASE_VIVE).
BORD = "#3d3350"                                                             # Bord discret d'une case (StyleMenu.BORD).
TEXTE = "#ebe6d9"                                                            # Texte principal (StyleMenu.TEXTE).
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire (StyleMenu.TEXTE_PALE).
VERT = "#9ee88c"                                                             # Vert des zones sûres et repères positifs.
ROUGE = "#e05a5a"                                                            # Rouge vif pour les Brèches actives et alertes.
VIOLET = "#b06ce8"                                                           # Violet pour les Brèches d'éther et lieux secrets.
BLEU = "#5299f2"                                                             # Bleu pour les routes d'eau et Hautegarde.

# Lieux principaux et Brèches du Chapitre 1 (d'après bible/ch1_lieux.md et bible/ch1_quetes.md).
# Tuple : (id, nom, type_lieu, acte, x_pct, y_pct, icone, statut, propose_claude, detail_regle).
LIEUX_CARTE = (
	("carriere",   "Carrière de Pierrelune",     "Brèche active A", "Acte II",   48, 14, "S_Earth01",  "breche",   False, "Brèche majeure · Colosse de granit & Gojo (Rang S) · décor rocheux dense"),
	("pierrelune", "Pierrelune",                 "Village minier",  "Acte II",   48, 30, "I_Rock01",   "village",  False, "1 carte · rues larges, lanternes bleues, boutique de Nori (proposé par Claude)"),
	("mine",       "Mine Chantante",             "Donjon",          "Acte II",   74, 30, "I_Crystal01","donjon",   False, "1 carte · cristaux bleus et verts, Gardien des Chants"),
	("source",     "Source Chaude des Hauts",    "Lieu secret",     "Acte II+",  74, 44, "I_Amethist", "secret",   True,  "proposé par Claude · halte fumante cachée en montagne"),
	("hautegarde", "Hautegarde (3 quartiers)",   "Grande cité",     "Actes I&III",48, 50, "Ac_Medal01","cite",     False, "2-3 cartes (Quartier haut, Bas-quartier, Remparts) · rues larges & marché vivant"),
	("gorn",       "Camp de Gorn",               "Camp fortifié",   "Acte III",  18, 50, "W_Sword001", "donjon",   False, "1 carte · palissades, fanions et arbres partout"),
	("lavoirs",    "Raccourci des Lavoirs",      "Passage secret",  "Acte I+",   72, 58, "I_Scroll",   "secret",   True,  "proposé par Claude · passage secret d'Hana vers le Puits aux Rats"),
	("relais",     "Relais du Vieux Pont",       "Auberge & pont",  "Actes I&II",48, 68, "E_Wood01",   "village",  False, "1 carte · rivière large, fleurs et arbres autour du pont"),
	("autel",      "L'Autel Brisé du Gué",       "Petite ruine",    "Acte I+",   74, 72, "I_Chest01",  "secret",   True,  "proposé par Claude · énigme de caisse près de la rivière"),
	("valcreux",   "Village de Valcreux",        "Village départ",  "Prol./I/IV",48, 84, "I_Leaf",     "village",  False, "1 carte · rues larges, plantes & décor partout (moulin, forge, chapelle)"),
	("breche_r",   "Brèche Rouge de Valcreux",   "Brèche active B", "Acte IV",   76, 86, "S_Fire01",   "breche",   False, "Brèche critique · Vaelor le Brisé · choix sauver ou poursuivre"),
	("clairiere",  "Clairière des Lucioles",     "Lieu secret",     "Prologue+", 18, 84, "I_Map",      "secret",   True,  "proposé par Claude · refuge paisible caché dans la forêt dense"),
)

# Liaisons visibles sur la carte régionale (depart, arrivee, style).
LIAISONS = (
	("carriere",   "pierrelune", "breche"),                                  # Sentier de la carrière vers Pierrelune.
	("pierrelune", "mine",       "route"),                                   # Accès est vers la Mine Chantante.
	("pierrelune", "hautegarde", "route"),                                   # Route de Pierrelune (feuilles rousses).
	("hautegarde", "source",     "secret"),                                  # Bifurcation cachée vers la Source Chaude.
	("hautegarde", "gorn",       "route"),                                   # Piste ouest vers le Camp de Gorn.
	("hautegarde", "lavoirs",    "secret"),                                  # Passage secret montré par Hana.
	("hautegarde", "relais",     "route"),                                   # Grande route nord-sud par le Vieux Pont.
	("relais",     "autel",      "secret"),                                  # Sentier caché vers l'Autel Brisé du Gué.
	("relais",     "valcreux",   "route"),                                   # Vieille Route & Collines vers Valcreux.
	("valcreux",   "clairiere",  "secret"),                                  # Fourré épais vers la Clairière des Lucioles.
	("valcreux",   "breche_r",   "breche"),                                  # Éruption de la Brèche Rouge (Acte IV).
)

# Détails des deux Brèches actives et des éléments « proposé par Claude » pour le panneau d'information.
BRECHES_ACTIVES = (
	("A · Brèche de la Carrière (Acte II)", "S_Earth01", ROUGE, "Pierrelune · Carrière à ciel ouvert",
	 "Une Brèche majeure déchire le ciel au-dessus des gradins de pierre blanche. L'équipe Rang A affronte le Colosse de granit noir avant l'intervention éclair de Gojo (Rang S).",
	 "Mise en scène du silence des carriers après la Brèche et filon scellé (sec_charme_carriere) : proposé par Claude."),
	("B · Brèche Rouge de Valcreux (Acte IV)", "S_Fire01", ROUGE, "Valcreux · Place centrale",
	 "Un vortex écarlate fend le ciel au-dessus de Valcreux. Vaelor le Brisé attaque pendant que les villageois sont encerclés : le joueur doit choisir entre protéger ou poursuivre.",
	 "Cendres, silence lourd du deuil et quêtes d'après-Brèche (Ysolde, Brunn) : proposé par Claude."),
)


# Copie les icônes RPG et les vraies captures du jeu dans images/ecran_carte_breches/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	copies = (                                                               # Liste des vraies captures du jeu à copier.
		(CAPTURE_FOND, "fond_jeu.png"),                                      # Fond principal de l'écran (pont de Valcreux).
		(CAPTURE_VALCREUX, "vignette_valcreux.png"),                         # Vignette réelle de Valcreux pour la fiche B.
		(CAPTURE_FORET, "vignette_foret.png"),                               # Vignette réelle de la forêt dense pour la fiche C.
	)
	for src, nom_dest in copies:                                             # Parcourt chaque capture réelle du jeu.
		if src.exists():                                                     # Vérifie que la capture existe bien dans captures/.
			(DOSSIER_DEST / nom_dest).write_bytes(src.read_bytes())          # Copie la capture vers le site des choix.
	icones = {                                                               # Ensemble des vraies icônes RPG du jeu utilisées.
		"I_Map", "I_Scroll", "I_Scroll02", "I_Crystal01", "I_Rock01",
		"I_Leaf", "I_Chest01", "I_Amethist", "S_Fire01", "S_Fire03",
		"S_Earth01", "Ac_Medal01", "Ac_Medal04", "W_Sword001", "E_Wood01",
	}
	for nom in sorted(icones):                                               # Copie chaque icône une seule fois depuis rpg/.
		src = f.ICONES_JEU / f"{nom}.png"                                    # Chemin source dans le pack d'icônes du jeu.
		if src.exists():                                                     # Vérifie que le fichier existe bien avant copie.
			(DOSSIER_DEST / f"{nom}.png").write_bytes(src.read_bytes())      # Copie l'icône nette vers images/ecran_carte_breches/.


# Renvoie une balise image pixelisée vers une icône copiée dans images/ecran_carte_breches/.
def _icone(nom: str, taille: int = 24) -> str:
	return (                                                                 # Image sans flou de mise à l'échelle.
		f'<img src="images/ecran_carte_breches/{nom}.png" alt="" '
		f'style="width:{taille}px;height:{taille}px;image-rendering:pixelated;flex-shrink:0">'
	)


# Renvoie le fond du jeu en 960 x 540 recouvert du voile sombre.
def _decor(contenu: str) -> str:
	fond_img = (                                                             # Vraie capture du jeu étirée dans le cadre 960 x 540.
		'<img src="images/ecran_carte_breches/fond_jeu.png" alt="Valcreux dans le jeu" '
		'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;image-rendering:pixelated">'
	)
	voile = f'<div style="position:absolute;inset:0;background:{VOILE}"></div>'   # Voile sombre derrière la fenêtre.
	return f.ecran(fond_img + voile + contenu, NOIR, voile=False)          # Assemble l'écran sans double voile.


# Dessine l'en-tête commun de l'écran Carte des Brèches.
def _entete(sous_titre: str) -> str:
	return (                                                                 # Bandeau haut avec icône de carte, titre et compteur de Brèches.
		f'<div style="display:flex;justify-content:space-between;align-items:center;'
		f'padding-bottom:8px;border-bottom:1px solid {BORD}">'
		f'<div style="display:flex;align-items:center;gap:8px">'
		f'{_icone("I_Map", 22)}'
		f'<b style="font-size:17px;color:{OR}">Carte des Brèches — Val d\'Aube (Chapitre 1)</b>'
		f'<span style="font-size:12px;color:{TEXTE_PALE}">· {html.escape(sous_titre)}</span></div>'
		f'<div style="display:flex;align-items:center;gap:6px;padding:4px 10px;'
		f'background:{CASE};border:1px solid {ROUGE};border-radius:6px;font-size:12px;color:{ROUGE};font-weight:700">'
		f'{_icone("S_Fire01", 16)}<span>2 Brèches actives (A &amp; B)</span></div></div>'
	)


# Dessine la barre du bas avec les raccourcis et le rappel des règles d'Issouf.
def _pied(aide: str) -> str:
	return (                                                                 # Bandeau bas discret avec touches et règle des cartes.
		f'<div style="display:flex;justify-content:space-between;align-items:center;'
		f'font-size:11px;color:{TEXTE_PALE};padding-top:6px;border-top:1px solid {BORD}">'
		f'<span>{html.escape(aide)}</span>'
		f'<span style="color:{OR}">Rues larges · cartes jamais vides · Hautegarde en 3 quartiers</span></div>'
	)


# Renvoie la couleur associée au statut d'un lieu sur la carte.
def _couleur_statut(statut: str) -> str:
	if statut == "breche":                                                   # Rouge vif pour les Brèches actives.
		return ROUGE
	if statut == "cite":                                                     # Or vif pour la grande cité fortifiée de Hautegarde.
		return OR
	if statut == "secret":                                                   # Violet pour les lieux secrets proposés par Claude.
		return VIOLET
	if statut == "village":                                                  # Vert clair pour les villages et relais sûrs.
		return VERT
	return BLEU                                                              # Bleu pour les donjons et zones d'exploration.


# Dessine le graphe SVG des liaisons entre les lieux de la carte.
def _svg_liaisons() -> str:
	par_id = {lieu[0]: lieu for lieu in LIEUX_CARTE}                         # Indexe chaque lieu par son identifiant.
	lignes = []                                                              # Liste des segments SVG à tracer.
	for dep, arr, style in LIAISONS:                                         # Parcourt toutes les routes et passages secrets.
		_, _, _, _, x1, y1, *_ = par_id[dep]                                 # Coordonnées normalisées du départ.
		_, _, _, _, x2, y2, *_ = par_id[arr]                                 # Coordonnées normalisées de l'arrivée.
		if style == "breche":                                                # Trait rouge vif pour les liaisons de Brèche.
			coul, dash, ep = ROUGE, "6,4", "3"
		elif style == "secret":                                              # Trait violet pointillé pour les passages secrets.
			coul, dash, ep = VIOLET, "4,5", "2"
		else:                                                                # Trait doré continu pour les routes principales.
			coul, dash, ep = BORD_OR, "", "2.5"
		attr_dash = f' stroke-dasharray="{dash}"' if dash else ""            # Attribut SVG de pointillé si nécessaire.
		lignes.append(                                                       # Segment SVG en pourcentage du conteneur.
			f'<line x1="{x1}%" y1="{y1}%" x2="{x2}%" y2="{y2}%" '
			f'stroke="{coul}" stroke-width="{ep}"{attr_dash} stroke-opacity="0.85"/>'
		)
	return (                                                                 # Calque SVG plein cadre derrière les pastilles de lieux.
		f'<svg style="position:absolute;inset:0;width:100%;height:100%;pointer-events:none">'
		f'{"".join(lignes)}</svg>'
	)


# Dessine la proposition A : carte parchemin tactique plein écran avec légende courte.
def _maquette_a() -> str:
	noeuds = []                                                              # Liste des pastilles de lieux posées sur la carte.
	for lid, nom, type_l, acte, x, y, ic, statut, prop, _ in LIEUX_CARTE:    # Parcourt les 12 repères principaux de la carte.
		coul = _couleur_statut(statut)                                       # Couleur du cadre selon le type de lieu.
		actif = lid in ("breche_r", "carriere", "hautegarde")                # Met en valeur les 2 Brèches et Hautegarde.
		bg = CASE_VIVE if actif else CASE                                    # Fond plus lumineux sur les points majeurs.
		badge_prop = (                                                       # Mention claire si l'élément est proposé par Claude.
			f'<span style="color:{VIOLET};font-size:9px"> (proposé par Claude)</span>'
			if prop else ""
		)
		noeuds.append(                                                       # Pastille positionnée en % sur le parchemin sombre.
			f'<div style="position:absolute;left:{x}%;top:{y}%;transform:translate(-50%,-50%);'
			f'background:{bg};border:2px solid {coul};border-radius:6px;padding:3px 7px;'
			f'display:flex;align-items:center;gap:5px;white-space:nowrap;box-shadow:0 2px 6px rgba(0,0,0,0.65)">'
			f'{_icone(ic, 20)}'
			f'<div><div style="font-size:11px;font-weight:700;color:{TEXTE};line-height:1.1">'
			f'{html.escape(nom)}{badge_prop}</div>'
			f'<div style="font-size:9px;color:{coul}">{html.escape(type_l)} · {html.escape(acte)}</div></div></div>'
		)
	legende = (                                                              # Légende courte en bas à gauche de la carte.
		f'<div style="position:absolute;left:10px;bottom:10px;background:{NOIR};border:1px solid {BORD_OR};'
		f'border-radius:6px;padding:6px 10px;font-size:10px;display:flex;gap:12px;align-items:center">'
		f'<span style="color:{ROUGE}">● Brèche active (A, B)</span>'
		f'<span style="color:{OR}">● Grande cité (3 cartes)</span>'
		f'<span style="color:{VERT}">● Village sûr</span>'
		f'<span style="color:{VIOLET}">● Secret (proposé par Claude)</span></div>'
	)
	zone_carte = (                                                           # Zone centrale avec fond parchemin sombre et grille discrète.
		f'<div style="position:relative;flex:1;background:radial-gradient(circle at 50% 45%,#282136,#15111e);'
		f'border:1px solid {BORD};border-radius:6px;overflow:hidden">'
		f'{_svg_liaisons()}{"".join(noeuds)}{legende}</div>'
	)
	fenetre = (                                                              # Fenêtre centrée aux couleurs StyleMenu.
		f'<div style="position:absolute;left:28px;right:28px;top:20px;bottom:20px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:12px 14px;'
		f'display:flex;flex-direction:column;gap:8px">'
		f'{_entete("A : Carte tactique plein écran")}'
		f'{zone_carte}'
		f'{_pied("Flèches : déplacer le curseur · E : voir le lieu · Échap : fermer")}</div>'
	)
	return _decor(fenetre)                                                   # Renvoie la scène A complète.


# Dessine la proposition B : carte régionale à gauche et fiche détaillée de la Brèche à droite.
def _maquette_b() -> str:
	selection = ("carriere", "hautegarde", "pierrelune", "valcreux", "breche_r")   # Lieux clés affichés sur la mini-carte gauche.
	noeuds = []                                                              # Pastilles compactes pour la colonne de gauche.
	for lid, nom, _, acte, x, y, ic, statut, _, _ in LIEUX_CARTE:            # Parcourt tous les lieux de la carte.
		if lid not in selection and statut != "secret":                      # Garde les lieux majeurs et les secrets visibles.
			continue
		coul = _couleur_statut(statut)                                       # Couleur selon le statut.
		sel = lid == "breche_r"                                              # Sélectionne la Brèche Rouge comme exemple actif.
		noeuds.append(                                                       # Pastille compacte pour tenir dans la moitié gauche.
			f'<div style="position:absolute;left:{x}%;top:{y}%;transform:translate(-50%,-50%);'
			f'background:{CASE_VIVE if sel else CASE};border:2px solid {OR if sel else coul};'
			f'border-radius:5px;padding:2px 6px;display:flex;align-items:center;gap:4px;white-space:nowrap">'
			f'{_icone(ic, 16)}'
			f'<span style="font-size:10px;font-weight:700;color:{OR if sel else TEXTE}">'
			f'{html.escape(nom.split(" (")[0])}</span></div>'
		)
	carte_gauche = (                                                         # Colonne gauche : carte interactive compacte.
		f'<div style="position:relative;background:radial-gradient(circle at 50% 50%,#261f33,#15111e);'
		f'border:1px solid {BORD};border-radius:6px;overflow:hidden">'
		f'{_svg_liaisons()}{"".join(noeuds)}'
		f'<div style="position:absolute;left:8px;bottom:8px;background:{NOIR};border:1px solid {BORD};'
		f'border-radius:4px;padding:3px 7px;font-size:9px;color:{TEXTE_PALE}">'
		f'Pointillés violets = secrets (proposé par Claude)</div></div>'
	)
	fiche_droite = (                                                         # Colonne droite : fiche complète de la Brèche sélectionnée.
		f'<div style="background:{CASE};border:2px solid {ROUGE};border-radius:6px;padding:10px 12px;'
		f'display:flex;flex-direction:column;justify-content:space-between;gap:6px">'
		f'<div style="display:flex;align-items:center;gap:10px">'
		f'<div style="width:44px;height:44px;background:{NOIR};border:2px solid {ROUGE};border-radius:6px;'
		f'display:flex;align-items:center;justify-content:center">{_icone("S_Fire01", 32)}</div>'
		f'<div><b style="font-size:15px;color:{ROUGE}">Brèche Rouge de Valcreux</b>'
		f'<div style="font-size:11px;color:{OR}">Brèche active B · Acte IV · Boss : Vaelor le Brisé</div></div></div>'
		f'<div style="height:112px;border-radius:5px;overflow:hidden;border:1px solid {BORD};position:relative">'
		f'<img src="images/ecran_carte_breches/vignette_valcreux.png" alt="Valcreux dans le jeu" '
		f'style="width:100%;height:100%;object-fit:cover;image-rendering:pixelated">'
		f'<div style="position:absolute;right:6px;bottom:6px;background:{NOIR};padding:2px 6px;border-radius:4px;'
		f'font-size:9px;color:{VERT}">Vraie capture · décor dense</div></div>'
		f'<div style="font-size:11px;color:{TEXTE_PALE};line-height:1.35">'
		f'Le ciel de Valcreux se fend d\'un vortex écarlate. Deux urgences : sauver les habitants ou poursuivre Vaelor. '
		f'<span style="color:{VIOLET}">(Mise en scène des cendres : proposé par Claude)</span></div>'
		f'<div style="background:{NOIR};border:1px solid {BORD};border-radius:5px;padding:6px 8px;font-size:10px;color:{TEXTE}">'
		f'<b style="color:{OR}">Hautegarde :</b> 3 quartiers reliés (Guilde, Lavoirs, Remparts) · rues larges.<br>'
		f'<b style="color:{ROUGE}">Autre Brèche A :</b> Carrière de Pierrelune (Acte II · Gojo Rang S).</div></div>'
	)
	fenetre = (                                                              # Fenêtre centrée à deux colonnes (carte + fiche).
		f'<div style="position:absolute;left:28px;right:28px;top:20px;bottom:20px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:12px 14px;'
		f'display:flex;flex-direction:column;gap:8px">'
		f'{_entete("B : Carte + Fiche de Brèche")}'
		f'<div style="display:grid;grid-template-columns:1.15fr 1fr;gap:10px;flex:1;min-height:0">'
		f'{carte_gauche}{fiche_droite}</div>'
		f'{_pied("↑ ↓ ← → : choisir un lieu · Entrée : centrer · Échap : fermer")}</div>'
	)
	return _decor(fenetre)                                                   # Renvoie la scène B complète.


# Dessine la proposition C : vue par pôles et Brèches actives avec frise des Actes.
def _maquette_c() -> str:
	frise = (                                                                # Frise chronologique des 5 moments du Chapitre 1 en haut.
		f'<div style="display:grid;grid-template-columns:repeat(5,1fr);gap:6px">'
		f'<div style="background:{CASE};border:1px solid {VERT};border-radius:5px;padding:4px 6px;font-size:10px">'
		f'<b style="color:{VERT}">Prologue</b><div style="color:{TEXTE_PALE}">Valcreux &amp; Forêt</div></div>'
		f'<div style="background:{CASE};border:1px solid {OR};border-radius:5px;padding:4px 6px;font-size:10px">'
		f'<b style="color:{OR}">Acte I</b><div style="color:{TEXTE_PALE}">Hautegarde (3 cartes)</div></div>'
		f'<div style="background:{CASE_VIVE};border:2px solid {ROUGE};border-radius:5px;padding:4px 6px;font-size:10px">'
		f'<b style="color:{ROUGE}">Acte II · Brèche A</b><div style="color:{TEXTE}">Pierrelune &amp; Carrière</div></div>'
		f'<div style="background:{CASE};border:1px solid {BLEU};border-radius:5px;padding:4px 6px;font-size:10px">'
		f'<b style="color:{BLEU}">Acte III</b><div style="color:{TEXTE_PALE}">Camp de Gorn</div></div>'
		f'<div style="background:{CASE_VIVE};border:2px solid {ROUGE};border-radius:5px;padding:4px 6px;font-size:10px">'
		f'<b style="color:{ROUGE}">Acte IV · Brèche B</b><div style="color:{TEXTE}">Brèche Rouge</div></div></div>'
	)
	poles = (                                                                # 3 grandes cartes pour les 3 pôles demandés (Valcreux, Hautegarde, Pierrelune).
		("Village de Valcreux", "I_Leaf", VERT, "1 carte · rues larges & plantes partout",
		 "Départ du héros (Aldren, moulin, forge). Lieu touché par la Brèche Rouge (Acte IV).",
		 "Clairière des Lucioles (proposé par Claude)"),
		("Cité de Hautegarde", "Ac_Medal01", OR, "2-3 cartes (quartiers) · rues larges",
		 "Quartier haut (Guilde, Basilique), Quartier bas (Lavoirs), Remparts. Marché animé.",
		 "Raccourci des Lavoirs (proposé par Claude)"),
		("Village de Pierrelune", "I_Rock01", BLEU, "1 carte · roche blanche & lanternes bleues",
		 "Village des carriers, entrée de la Mine Chantante et sentier vers la Carrière.",
		 "Boutique de Nori & Source Chaude (proposé par Claude)"),
	)
	cartes_poles = []                                                        # Construit les 3 cartes des pôles du Val d'Aube.
	for titre, ic, coul, sous, desc, secret in poles:                        # Parcourt les 3 pôles principaux.
		cartes_poles.append(                                                 # Carte de pôle claire avec icône et mention Claude.
			f'<div style="background:{CASE};border:1px solid {coul};border-radius:6px;padding:8px 10px;'
			f'display:flex;flex-direction:column;justify-content:space-between;gap:4px">'
			f'<div style="display:flex;align-items:center;gap:8px">'
			f'{_icone(ic, 24)}<div><b style="font-size:12px;color:{coul}">{html.escape(titre)}</b>'
			f'<div style="font-size:10px;color:{TEXTE}">{html.escape(sous)}</div></div></div>'
			f'<div style="font-size:10px;color:{TEXTE_PALE};line-height:1.3">{html.escape(desc)}</div>'
			f'<div style="font-size:9px;color:{VIOLET};border-top:1px solid {BORD};padding-top:4px">'
			f'★ {html.escape(secret)}</div></div>'
		)
	cartes_breches = []                                                      # Construit les 2 bandeaux des Brèches actives A et B.
	for titre, ic, coul, lieu, desc, note_c in BRECHES_ACTIVES:              # Parcourt les 2 Brèches actives du Chapitre 1.
		cartes_breches.append(                                               # Encart rouge vif pour chaque Brèche active.
			f'<div style="background:{CASE_VIVE};border:2px solid {coul};border-radius:6px;padding:8px 10px;'
			f'display:flex;gap:10px;align-items:center">'
			f'<div style="width:42px;height:42px;background:{NOIR};border:1px solid {coul};border-radius:6px;'
			f'display:flex;align-items:center;justify-content:center;flex-shrink:0">{_icone(ic, 30)}</div>'
			f'<div style="min-width:0"><b style="font-size:12px;color:{coul}">{html.escape(titre)}</b>'
			f'<div style="font-size:10px;color:{OR}">{html.escape(lieu)}</div>'
			f'<div style="font-size:10px;color:{TEXTE_PALE};line-height:1.25">{html.escape(desc)}</div>'
			f'<div style="font-size:9px;color:{VIOLET};margin-top:2px">{html.escape(note_c)}</div></div></div>'
		)
	fenetre = (                                                              # Fenêtre centrée avec frise + 3 pôles + 2 Brèches actives.
		f'<div style="position:absolute;left:28px;right:28px;top:20px;bottom:20px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:12px 14px;'
		f'display:flex;flex-direction:column;gap:8px">'
		f'{_entete("C : Pôles & Brèches par actes")}'
		f'{frise}'
		f'<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:8px;flex:1">{"".join(cartes_poles)}</div>'
		f'<div style="display:grid;grid-template-columns:repeat(2,1fr);gap:8px">{"".join(cartes_breches)}</div>'
		f'{_pied("◀ ▶ : changer d\'acte · E : ouvrir le secteur · Échap : fermer")}</div>'
	)
	return _decor(fenetre)                                                   # Renvoie la scène C complète.


# Construit le bloc récapitulatif sous la maquette (règles d'Issouf + éléments proposés par Claude).
def _details_html(ouvert: bool = False) -> str:
	lignes = []                                                              # Liste des cartes récapitulatives des 12 points.
	for _, nom, type_l, acte, _, _, ic, statut, prop, detail in LIEUX_CARTE:   # Parcourt chaque lieu de la carte.
		coul = _couleur_statut(statut)                                       # Couleur de bordure selon le type.
		badge = "proposé par Claude" if prop else "base bible"               # Distingue clairement les ajouts de la bible.
		lignes.append(                                                       # Carte HTML lisible pour validation par Issouf.
			f'<div style="background:{CASE};border:1px solid {coul};border-radius:6px;padding:8px 10px;'
			f'display:flex;align-items:flex-start;gap:8px">'
			f'{_icone(ic, 26)}'
			f'<div style="min-width:0"><div style="font-size:13px;font-weight:700;color:{TEXTE}">{html.escape(nom)}</div>'
			f'<div style="font-size:11px;color:{coul}">{html.escape(type_l)} · {html.escape(acte)} · {badge}</div>'
			f'<div style="font-size:11px;color:{TEXTE_PALE};margin-top:2px">{html.escape(detail)}</div></div></div>'
		)
	etat = " open" if ouvert else ""                                         # Ouvre d'office le détail sur la proposition A.
	return (                                                                 # Bloc dépliable sous l'écran 960 x 540.
		f'<details{etat} style="margin-top:12px;background:{NOIR};border:1px solid {BORD_OR};'
		f'border-radius:8px;padding:10px 14px">'
		f'<summary style="cursor:pointer;font-size:14px;font-weight:700;color:{OR}">'
		f'Repères de la carte, règles d\'Issouf et ajouts « proposé par Claude » (12 points)</summary>'
		f'<div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(260px,1fr));gap:8px;margin-top:10px">'
		f'{"".join(lignes)}</div></details>'
	)


# Assemble la maquette 960 x 540 puis le détail des repères et mentions « proposé par Claude ».
def _vue_complete(maquette: str, ouvert: bool = False) -> str:
	cadre = f'<div class="cadre"><div class="echelle">{maquette}</div></div>'   # Réduit l'écran 960 x 540 à la page.
	return cadre + _details_html(ouvert=ouvert)                              # Place le détail juste en dessous.


# Renvoie la page « Écran : Carte des Brèches du chapitre 1 » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C.
		"id": "ecran_carte_breches",                                         # Clé unique de la page dans le site des choix.
		"nom": "Écran : Carte des Brèches du chapitre 1",                    # Nom court dans la liste du site.
		"titre": "Écran : Carte des Brèches du chapitre 1",                  # Grand titre en haut de la page.
		"intro": (                                                           # Explication claire du choix pour Issouf.
			"Voici 3 façons (A, B, C) d'afficher la carte régionale du Val d'Aube dans le jeu "
			"avec Valcreux, Hautegarde (en 2-3 quartiers), Pierrelune et les Brèches actives A et B "
			"(Carrière de Pierrelune et Brèche Rouge). Tu peux les mélanger."
		),
		"choisir": [                                                         # Les trois propositions mixables.
			p(
				"A",
				"Carte tactique plein écran",
				"Légende : toute la région d'un seul coup d'œil avec les liaisons et les secrets « proposé par Claude » en violet. "
				"Moins de texte descriptif sur chaque point.",
				_vue_complete(_maquette_a(), ouvert=True),
			),
			p(
				"B",
				"Carte + Fiche de Brèche active",
				"Légende : carte interactive à gauche, et à droite la vraie capture du jeu, les détails de la Brèche et la note sur les rues larges. "
				"On ne lit qu'un lieu à la fois.",
				_vue_complete(_maquette_b()),
			),
			p(
				"C",
				"Pôles et Brèches par actes",
				"Légende : frise des Actes en haut, les 3 pôles (Valcreux, Hautegarde en 3 quartiers, Pierrelune) au milieu, et les 2 Brèches actives en bas. "
				"Moins géographique qu'une carte reliée.",
				_vue_complete(_maquette_c()),
			),
		],
	}]
