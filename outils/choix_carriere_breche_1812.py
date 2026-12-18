# choix_carriere_breche_1812.py : maquettes du 18/12 pour « La Carrière de Pierrelune et sa Brèche » (propositions A, B, C).

import fabriquer_choix as f                                                  # Couleurs, sprites et gabarits communs du site des choix.
from PIL import Image                                                        # Découpe et prépare les vraies images LPC et captures du jeu.

NOIR = "#120f1a"                                                             # Fond sombre des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond semi-transparent pour lire les légendes sur le plan.
BORD_OR = "#dab867"                                                          # Bord doré des encadrés principaux.
OR = "#f2cc73"                                                               # Or vif des titres, coffres et repères clés.
CASE = "#1c1726"                                                             # Fond d'une pastille ou d'une fiche.
BORD = "#3d3350"                                                             # Bord discret d'une pastille.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
VIOLET = "#c88cff"                                                           # Violet électrique pour la Brèche et les éclairs de nuit.
VERT = "#9ee88c"                                                             # Vert des plantes et touffes d'herbe (règle carte jamais vide).
ROUGE = "#e88c8c"                                                            # Rouge doux pour le Colosse de granit noir et le danger.
CLAUDE = "#f0a8d0"                                                           # Rose doux pour signaler chaque élément « proposé par Claude ».
DOSSIER = "carriere_breche"                                                  # Sous-dossier des images dans outils/choix_site/images/.


# Prépare toutes les vraies images du jeu (sprites, colosse, brèche, coffre, rochers, plantes) dans carriere_breche/.
def images() -> None:
	sortie = f.IMAGES / DOSSIER                                              # Dossier cible dans outils/choix_site/images/carriere_breche/.
	sortie.mkdir(parents=True, exist_ok=True)                                # Crée le dossier s'il n'existe pas encore.
	pnj = f.LPC / "personnages" / "pnj"                                      # Dossier des vrais personnages LPC du projet.
	f.sprite_dossier(pnj / "jin" / "standard" / "walk", sortie / "heros.png", rangee=2, taille=128)         # Sprite du héros témoin.
	f.sprite_dossier(pnj / "sept" / "standard" / "walk", sortie / "gojo.png", rangee=2, taille=128)         # Sprite de Gojo (Rang S).
	f.sprite_dossier(pnj / "roland" / "standard" / "walk", sortie / "kaelen.png", rangee=2, taille=128)     # Sprite de Kaelen (Rang A).
	f.sprite_dossier(pnj / "aldric" / "standard" / "walk", sortie / "kyo.png", rangee=2, taille=128)        # Sprite de Kyo l'Éclair (Rang A).
	f.sprite_dossier(pnj / "mira" / "standard" / "walk", sortie / "shiori.png", rangee=2, taille=128)       # Sprite de Shiori la Voyante (Rang A).
	golem = Image.open(f.LPC / "monstres" / "golem" / "golem-walk.png").convert("RGBA")                     # Planche du Colosse de granit (448x256).
	golem.crop((0, 128, 64, 192)).resize((96, 96), Image.NEAREST).save(sortie / "colosse.png")              # Découpe le Colosse de face.
	donjons = f.LPC / "donjons"                                              # Dossier des vrais décors de carrière et donjon LPC.
	cristal = Image.open(donjons / "cristal_tournant" / "crystal-qubodup-ccby3-32-pink.png").convert("RGBA") # Cristal violet/rose de la Brèche (256x32).
	cristal.crop((0, 0, 32, 32)).resize((48, 48), Image.NEAREST).save(sortie / "breche_eclat.png")          # Éclat violet pour la faille de la Brèche.
	coffre = Image.open(donjons / "coffres_cles_grille" / "chest_squared.png").convert("RGBA")              # Planche de coffres LPC (128x32).
	coffre.crop((0, 0, 32, 32)).resize((48, 48), Image.NEAREST).save(sortie / "coffre_scelle.png")         # Coffre scellé de la fosse ouest.
	minerai = Image.open(donjons / "minerai_forge" / "ore_0.png").convert("RGBA")                           # Planche de minerais LPC (512x512).
	minerai.crop((0, 0, 32, 32)).resize((44, 44), Image.NEAREST).save(sortie / "pierre_brute.png")          # Pierre brute de Pierrelune.
	wagon = Image.open(donjons / "wagonnets_rails" / "lpc-mine-cart-carts.png").convert("RGBA")             # Planche de wagonnets LPC (192x128).
	wagon.crop((0, 0, 64, 64)).resize((56, 56), Image.NEAREST).save(sortie / "chariot.png")                 # Chariot de pierre pour les grues.
	rochers = Image.open(f.LPC / "nature" / "rochers" / "rocks.png").convert("RGBA")                        # Planche de rochers LPC.
	rochers.crop((0, 0, 64, 64)).resize((52, 52), Image.NEAREST).save(sortie / "rocher.png")                # Bloc de roche blanche de carrière.
	plantes = Image.open(f.LPC / "nature" / "fleurs_plantes_champignons" / "plants.png").convert("RGBA")    # Planche de plantes LPC (512x1024).
	plantes.crop((0, 0, 32, 32)).resize((40, 40), Image.NEAREST).save(sortie / "plante_1.png")              # Touffe d'herbe pour garnir les gradins.
	plantes.crop((32, 0, 64, 32)).resize((40, 40), Image.NEAREST).save(sortie / "plante_2.png")             # Plante de falaise pour les bords.
	valcreux = Image.open(f.RACINE / "captures" / "plan_jour_valcreux.png").convert("RGB")                  # Capture réelle d'une carte pleine du jeu.
	valcreux.crop((0, 0, 640, 360)).resize((280, 158), Image.NEAREST).save(sortie / "ref_carte_pleine.png") # Référence visuelle de densité du décor.


# Renvoie une balise <img> pointant vers une image préparée dans carriere_breche/.
def _img(nom: str, x: int, y: int, w: int, h: int) -> str:
	return (                                                                 # Place un vrai sprite pixel art aux coordonnées exactes.
		f'<img src="images/{DOSSIER}/{nom}" alt="" '
		f'style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:{h}px;'
		f'image-rendering:pixelated;pointer-events:none">'
	)


# Renvoie un bloc zone ou structure sur le plan avec mention éventuelle « proposé par Claude ».
def _zone(x: int, y: int, w: int, h: int, titre: str, detail: str, claude: bool = False, bord: str = BORD_OR) -> str:
	badge = f' <span style="color:{CLAUDE};font-size:10px">[Proposé par Claude]</span>' if claude else ""   # Marque explicite si proposé par Claude.
	return (                                                                 # Zone rocheuse ou ouvrage de la carrière.
		f'<div style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:{h}px;'
		f'background:rgba(30,26,44,0.92);border:2px solid {bord};border-radius:6px;padding:5px 7px;'
		f'box-shadow:0 3px 10px rgba(0,0,0,0.55);line-height:1.25">'
		f'<div style="font-size:12px;font-weight:700;color:{OR}">{titre}{badge}</div>'
		f'<div style="font-size:10px;color:{TEXTE};margin-top:3px">{detail}</div></div>'
	)


# Renvoie une pastille personnage/boss avec son vrai sprite LPC et son rôle.
def _acteur(sprite: str, x: int, y: int, nom: str, role: str, couleur: str = OR, claude: bool = False) -> str:
	tag = f'<span style="color:{CLAUDE}"> (proposé par Claude)</span>' if claude else ""                    # Mention demandée par la règle d'Issouf.
	image_html = (                                                           # Sprite pixel art du combattant ou du boss.
		f'<img src="images/{DOSSIER}/{sprite}" alt="" '
		f'style="width:34px;height:34px;image-rendering:pixelated;flex:none">'
	)
	return (                                                                 # Pastille lisible posée à l'emplacement prévu.
		f'<div style="position:absolute;left:{x}px;top:{y}px;display:flex;align-items:center;gap:6px;'
		f'background:{FOND};border:1px solid {couleur};border-radius:6px;padding:3px 7px;'
		f'box-shadow:0 2px 6px rgba(0,0,0,0.55);max-width:235px">'
		f'{image_html}'
		f'<div style="line-height:1.2">'
		f'<div style="font-size:11px;font-weight:700;color:{couleur}">{nom}{tag}</div>'
		f'<div style="font-size:10px;color:{TEXTE_PALE}">{role}</div></div></div>'
	)


# Renvoie le bandeau supérieur rappelant le titre du plan et les règles appliquées.
def _bandeau(titre: str, regle: str) -> str:
	return (                                                                 # Bandeau fixe en haut de la scène 960 x 540.
		f'<div style="position:absolute;left:16px;right:16px;top:12px;'
		f'padding:7px 14px;background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;gap:12px">'
		f'<b style="font-size:15px;color:{OR}">{titre}</b>'
		f'<span style="font-size:12px;color:{TEXTE_PALE}">{regle}</span></div>'
	)


# Renvoie la barre du bas résumant les points clés et les ajouts « proposé par Claude ».
def _barre_bas(elements: tuple) -> str:
	puces = "".join(                                                         # Construit une puce compacte par règle ou détail.
		f'<div style="flex:1;background:{CASE};border:1px solid {BORD};border-radius:5px;padding:5px 8px">'
		f'<div style="font-size:10px;font-weight:700;color:{CLAUDE if "Claude" in ref else VIOLET}">{ref}</div>'
		f'<div style="font-size:12px;font-weight:700;color:{OR}">{nom}</div>'
		f'<div style="font-size:11px;color:{TEXTE_PALE}">{info}</div></div>'
		for ref, nom, info in elements
	)
	return (                                                                 # Barre fixe en bas de l'écran 960 x 540.
		f'<div style="position:absolute;left:16px;right:16px;bottom:12px;'
		f'display:flex;gap:8px">{puces}</div>'
	)


# Renvoie les rochers blancs, chariots et touffes de plantes pour qu'aucune carte ne soit vide.
def _decor_carriere() -> str:
	positions_plantes = (                                                    # Semis régulier de plantes de falaise sur les bords.
		("plante_1.png", 26, 68), ("plante_2.png", 900, 70), ("plante_1.png", 26, 434),
		("plante_2.png", 900, 434), ("plante_1.png", 458, 438), ("plante_2.png", 688, 438),
	)
	plantes = "".join(_img(n, x, y, 28, 28) for n, x, y in positions_plantes) # Pose chaque plante LPC sur la bordure rocheuse.
	rochers = (                                                              # Blocs de roche blanche et pierre brute de Pierrelune.
		_img("rocher.png", 174, 72, 42, 42)
		+ _img("rocher.png", 748, 72, 42, 42)
		+ _img("pierre_brute.png", 230, 432, 34, 34)
		+ _img("breche_eclat.png", 464, 66, 34, 34)
	)
	return plantes + rochers                                                 # Réunit plantes, rochers et éclat de Brèche.


# Dessine la proposition A : amphithéâtre en gradins blancs (1 grande carte 84 x 64).
def _maquette_a() -> str:
	fond = (                                                                 # Fond minéral clair/sombre + ciel déchiré violet au centre-haut.
		'<div style="position:absolute;inset:0;'
		'background:radial-gradient(circle at 50% 48%, #474159 0%, #2d2a3a 52%, #1a1824 100%)"></div>'
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<ellipse cx="480" cy="272" rx="400" ry="178" fill="none" stroke="#c8c2d6" stroke-width="4" stroke-dasharray="10 6"/>'
		'<ellipse cx="480" cy="272" rx="285" ry="125" fill="none" stroke="#a69fbe" stroke-width="4"/>'
		'<ellipse cx="480" cy="272" rx="165" ry="72" fill="rgba(200,140,255,0.12)" stroke="#c88cff" stroke-width="3"/>'
		'<path d="M 452 54 L 478 128 L 462 146 L 498 214" fill="none" stroke="#c88cff" stroke-width="4"/>'
		'<path d="M 86 272 L 315 272 M 645 272 L 874 272" stroke="#d8cdb4" stroke-width="16" stroke-linecap="round" opacity="0.35"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Titre et rappel des règles pour la proposition A.
		"A · Amphithéâtre en gradins blancs (1 grande carte 84 × 64)",
		"3 gradins concentriques · Rampes larges · Plantes et rochers partout",
	)
	zones = (                                                                # Zones clés de la bible §12 sur les gradins.
		_zone(34, 86, 178, 66, "Grues de bois (haut)", "Dominent le vide, chariot de pierre.")
		+ _zone(746, 86, 180, 66, "Ciel déchiré (Brèche)", "Éclairs violets la nuit, vent fort.", claude=True, bord=VIOLET)
		+ _zone(34, 294, 206, 72, "Fosse ouest : Coffre scellé", "Tetsuken + Charme d'éther pur (Le filon scellé).", claude=True)
		+ _zone(720, 294, 206, 72, "Entrée Est & Pierre brute", "Arrivée du héros, roche blanche éblouissante.", claude=True)
	)
	acteurs = (                                                              # Combattants et Gojo au cœur du gouffre.
		_img("coffre_scelle.png", 104, 248, 38, 38)
		+ _img("chariot.png", 218, 92, 46, 46)
		+ _acteur("colosse.png", 386, 178, "Colosse de granit noir", "Boss au centre de l'arène", ROUGE)
		+ _acteur("kaelen.png", 268, 250, "Kaelen (Rang A)", "Tient le front face au colosse", OR)
		+ _acteur("kyo.png", 514, 250, "Kyo l'Éclair (Rang A)", "Attaque rapide sur le flanc", OR)
		+ _acteur("shiori.png", 274, 330, "Shiori la Voyante", "Soutien Rang A", OR)
		+ _acteur("gojo.png", 514, 330, "Gojo (Rang S)", "Mains dans les poches · 1 coup", VIOLET)
		+ _acteur("heros.png", 718, 378, "Le Héros", "Témoin depuis le gradin est", VERT)
	)
	barre = _barre_bas((                                                     # Synthèse des 4 points clés de la maquette A.
		("Bible §12", "Gradins blancs", "Gouffre taillé à ciel ouvert + grues"),
		("Proposé par Claude", "Mise en scène", "Ciel déchiré, éclairs violets la nuit"),
		("Proposé par Claude", "Coffre & sons", "Fosse ouest (Tetsuken) + thème Gojo"),
		("Règles d'Issouf", "Carte pleine", "Rampes larges, rochers et plantes"),
	))
	return f.ecran(fond + _decor_carriere() + zones + acteurs + bandeau + barre, NOIR, voile=False)


# Dessine la proposition B : fosse à deux niveaux & pont-grue central (1 grande carte 84 x 64).
def _maquette_b() -> str:
	fond = (                                                                 # Fond rocheux divisé en deux rives reliées par un pont-grue.
		'<div style="position:absolute;inset:0;'
		'background:linear-gradient(180deg, #332e44 0%, #242130 55%, #191622 100%)"></div>'
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<rect x="36" y="72" width="275" height="390" rx="14" fill="rgba(220,215,230,0.08)" stroke="#a69fbe" stroke-width="2"/>'
		'<rect x="649" y="72" width="275" height="390" rx="14" fill="rgba(220,215,230,0.08)" stroke="#a69fbe" stroke-width="2"/>'
		'<rect x="295" y="114" width="370" height="38" rx="6" fill="#6d4f37" stroke="#dab867" stroke-width="2"/>'
		'<path d="M 320 385 Q 480 432 640 385" fill="none" stroke="#d8cdb4" stroke-width="18" stroke-linecap="round" opacity="0.4"/>'
		'<polygon points="430,170 530,170 560,340 400,340" fill="rgba(200,140,255,0.14)" stroke="#c88cff" stroke-width="2" stroke-dasharray="6 4"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Titre et rappel des règles pour la proposition B.
		"B · Fosse à deux rives & pont-grue central (1 grande carte 84 × 64)",
		"Fosse ouest isolée · Pont-grue large au nord · Descente en lacet au sud",
	)
	zones = (                                                                # Zones bien séparées entre exploration et combat de boss.
		_zone(46, 84, 240, 68, "Fosse ouest : Le filon scellé", "Coffre scellé : Tetsuken & Charme d'éther pur.", claude=True)
		+ _zone(344, 78, 272, 40, "Pont-grue en bois (passage large)", "Relie les deux rives au-dessus du vide.")
		+ _zone(662, 84, 246, 68, "Rive est : Arrivée & minerai", "Roche blanche éblouissante, Pierre brute.", claude=True)
		+ _zone(344, 166, 272, 54, "Faille de la Brèche (ciel déchiré)", "Grondement sourd puis thème électrique.", claude=True, bord=VIOLET)
	)
	acteurs = (                                                              # Exploration à gauche, arrivée à droite, duel au fond central.
		_img("coffre_scelle.png", 142, 168, 40, 40)
		+ _img("pierre_brute.png", 760, 170, 38, 38)
		+ _img("chariot.png", 706, 164, 48, 48)
		+ _acteur("colosse.png", 388, 232, "Colosse de granit noir", "Émerge au fond de la fosse", ROUGE)
		+ _acteur("kaelen.png", 46, 236, "Kaelen (Rang A)", "Sécurise la rampe ouest", OR)
		+ _acteur("kyo.png", 46, 304, "Kyo l'Éclair (Rang A)", "Surveille les éclairs", OR)
		+ _acteur("shiori.png", 666, 246, "Shiori la Voyante", "Repère la faille depuis l'est", OR)
		+ _acteur("gojo.png", 388, 314, "Gojo (Rang S)", "Pulvérise le colosse en 1 clin d'œil", VIOLET)
		+ _acteur("heros.png", 666, 316, "Le Héros", "Arrive par la rive est", VERT)
	)
	barre = _barre_bas((                                                     # Synthèse des 4 points clés de la maquette B.
		("Séparation nette", "2 rives + pont", "Exploration à l'ouest, boss au centre"),
		("Proposé par Claude", "Fosse ouest", "Coffre scellé & Pierre brute à l'écart"),
		("Proposé par Claude", "Ambiance jour/nuit", "Roche éblouissante / éclairs violets"),
		("Règles d'Issouf", "Passages larges", "Pont-grue + lacet sud sans blocage"),
	))
	return f.ecran(fond + _decor_carriere() + zones + acteurs + bandeau + barre, NOIR, voile=False)


# Dessine la proposition C : deux cartes liées (Haut-Gradin de la Carrière + Fosse de la Brèche).
def _maquette_c() -> str:
	fond = (                                                                 # Sépare l'écran en 2 cartes distinctes reliées par une rampe.
		'<div style="position:absolute;inset:0;background:#181523"></div>'
		'<div style="position:absolute;left:22px;top:58px;width:448px;height:404px;'
		'background:linear-gradient(180deg,#3d384d 0%,#2b2838 100%);border:2px solid #dab867;border-radius:8px"></div>'
		'<div style="position:absolute;left:490px;top:58px;width:448px;height:404px;'
		'background:radial-gradient(circle at 50% 45%, #3b2a4f 0%, #1d1828 100%);border:2px solid #c88cff;border-radius:8px"></div>'
	)
	bandeau = _bandeau(                                                      # Titre et rappel des règles pour la proposition C.
		"C · Carrière en 2 cartes liées : Haut-Gradin + Fosse de la Brèche",
		"2 quartiers séparés · Transition large entre le haut et le gouffre",
	)
	carte_1 = (                                                              # Carte 1 à gauche : Haut-Gradin (grues, chariots, fosse ouest).
		'<div style="position:absolute;left:34px;top:66px;font-size:12px;font-weight:700;color:#f2cc73">'
		'Carte 1 · Haut-Gradin (Carrière & Filon scellé)</div>'
		+ _zone(36, 94, 200, 68, "Grues de bois & Chariots", "Exploitation de roche blanche à ciel ouvert.")
		+ _zone(248, 94, 206, 68, "Pierre brute & Rochers", "Récoltes et plantes sur tout le palier.", claude=True)
		+ _zone(36, 178, 224, 72, "Fosse ouest : Coffre scellé", "Tetsuken + Charme d'éther pur (Le filon scellé).", claude=True)
		+ _zone(36, 366, 418, 46, "Large rampe vers Carte 2 (Fosse de la Brèche)", "Descente sécurisée de 4 cases de large.")
		+ _img("coffre_scelle.png", 282, 190, 42, 42)
		+ _img("chariot.png", 346, 186, 52, 52)
		+ _img("pierre_brute.png", 408, 192, 38, 38)
		+ _acteur("heros.png", 44, 278, "Le Héros", "Explore la carrière puis descend", VERT)
	)
	carte_2 = (                                                              # Carte 2 à droite : Fosse de la Brèche (Rang A, Colosse, Gojo).
		'<div style="position:absolute;left:502px;top:66px;font-size:12px;font-weight:700;color:#c88cff">'
		'Carte 2 · Fosse de la Brèche (Combat & Rang S)</div>'
		+ _zone(504, 94, 418, 56, "Ciel déchiré & Éclairs violets", "Mise en scène Rang S, silence tendu puis thème Gojo.", claude=True, bord=VIOLET)
		+ _acteur("colosse.png", 614, 166, "Colosse de granit noir", "Boss géant de la fosse", ROUGE)
		+ _acteur("kaelen.png", 504, 244, "Kaelen (Rang A)", "Mène l'assaut Rang A", OR)
		+ _acteur("kyo.png", 718, 244, "Kyo l'Éclair (Rang A)", "Frappe rapide", OR)
		+ _acteur("shiori.png", 504, 316, "Shiori la Voyante", "Analyse la Brèche", OR)
		+ _acteur("gojo.png", 718, 316, "Gojo (Rang S)", "Détruit le colosse puis part", VIOLET)
		+ _zone(504, 380, 418, 36, "Vent fort & poussière de pierre", "Météo typique pendant l'ouverture de la Brèche.")
	)
	barre = _barre_bas((                                                     # Synthèse des 4 points clés de la maquette C.
		("Règle quartiers", "2 cartes liées", "Exploration en haut · Brèche au fond"),
		("Proposé par Claude", "Coffres & sons", "Filon scellé en haut · Thème Gojo en bas"),
		("Proposé par Claude", "Jour / Nuit", "Roche blanche éblouissante / éclairs violets"),
		("Règles d'Issouf", "Jamais vide", "Plantes, rochers et rampes larges partout"),
	))
	return f.ecran(fond + _decor_carriere() + carte_1 + carte_2 + bandeau + barre, NOIR, voile=False)


# Enveloppe une scène 960 x 540 dans le cadre responsive du site des choix.
def _cadre(ecran: str) -> str:
	return f'<div class="cadre"><div class="echelle">{ecran}</div></div>'   # Réduit l'écran 960 x 540 à la largeur du site.


# Renvoie la page « La Carrière de Pierrelune et sa Brèche » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C mélangeables.
		"id": "carriere_breche",                                             # Identifiant unique demandé pour cette page.
		"nom": "La Carrière de Pierrelune et sa Brèche",                     # Nom court dans le menu du site.
		"titre": "La Carrière de Pierrelune et sa Brèche",                   # Grand titre affiché en haut de la page.
		"intro": (                                                           # Résumé des sources de la bible et des règles d'Issouf.
			"Plan de la Carrière de Pierrelune et de sa Brèche (bible/ch1_lieux.md §12) avec les vrais "
			"sprites et décors LPC du jeu. Règles respectées : chemins et rampes larges, cartes jamais vides "
			"(plantes, rochers blancs et chariots partout), et tout ce qui vient des ajouts « proposé par Claude » "
			"dans la bible est indiqué en rose. Tu peux mélanger les idées de A, B et C."
		),
		"choisir": [                                                         # Les trois propositions A, B, C mélangeables.
			p(
				"A",
				"Amphithéâtre en gradins blancs (1 grande carte 84 × 64)",
				"Légende : lisible comme une arène naturelle où l'on voit Gojo pulvériser le Colosse dès l'entrée ; "
				"le coffre scellé de la fosse ouest reste assez proche de la zone du combat.",
				_cadre(_maquette_a()),
			),
			p(
				"B",
				"Fosse à deux rives & pont-grue central (1 grande carte 84 × 64)",
				"Légende : sépare nettement l'exploration du filon scellé (fosse ouest) et le spectacle du Rang S ; "
				"les déplacements d'un bord à l'autre sont un peu plus longs.",
				_cadre(_maquette_b()),
			),
			p(
				"C",
				"Carrière en deux cartes liées : Haut-Gradin + Fosse de la Brèche (2 cartes)",
				"Légende : suit l'idée des 2 cartes séparées pour garder une vraie profondeur de gouffre et isoler "
				"la mise en scène de Gojo ; demande une transition d'écran entre les deux paliers.",
				_cadre(_maquette_c()),
			),
		],
	}]
