# choix_mine_chantante_1812.py : maquettes du 18/12 pour « La Mine Chantante » (propositions A, B, C).

import fabriquer_choix as f                                                  # Couleurs, sprites et gabarits communs du site des choix.
from PIL import Image                                                        # Découpe et prépare les vraies images LPC et captures du jeu.

NOIR = "#120f1a"                                                             # Fond sombre des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond semi-transparent pour lire les légendes sur le plan.
BORD_OR = "#dab867"                                                          # Bord doré des encadrés principaux.
OR = "#f2cc73"                                                               # Or vif des titres et des repères du butin.
CASE = "#1c1726"                                                             # Fond d'une pastille ou d'une salle.
BORD = "#3d3350"                                                             # Bord discret d'une pastille.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
BLEU = "#78c8ff"                                                             # Bleu clair des cristaux chantants et de l'écho.
VERT = "#9ee88c"                                                             # Vert tendre des cristaux verts et des plantes (carte jamais vide).
ROUGE = "#e88c8c"                                                            # Rouge doux pour le Gardien des Chants (boss Terre).
CLAUDE = "#f0a8d0"                                                           # Rose doux pour signaler chaque élément « proposé par Claude ».
DOSSIER = "mine_chantante"                                                   # Sous-dossier des images dans outils/choix_site/images/.


# Prépare toutes les vraies images du jeu (sprites, cristaux, piliers, coffres, plantes) dans mine_chantante/.
def images() -> None:
	sortie = f.IMAGES / DOSSIER                                              # Dossier cible dans outils/choix_site/images/mine_chantante/.
	sortie.mkdir(parents=True, exist_ok=True)                                # Crée le dossier s'il n'existe pas encore.
	pnj = f.LPC / "personnages" / "pnj"                                      # Dossier des vrais personnages LPC du projet.
	f.sprite_dossier(pnj / "jin" / "standard" / "walk", sortie / "heros.png", rangee=2, taille=128)         # Sprite du héros.
	f.sprite_dossier(pnj / "bram" / "standard" / "walk", sortie / "ren.png", rangee=2, taille=128)          # Sprite de Ren (jeune mineur).
	f.sprite_dossier(pnj / "sept" / "standard" / "walk", sortie / "sept.png", rangee=2, taille=128)         # Sprite de Sept (énigme).
	taupe = Image.open(f.LPC / "monstres" / "rat_chat_chien" / "lpccatratdog_0.png").convert("RGBA")        # Planche d'animaux LPC (288x256).
	taupe.crop((0, 192, 32, 224)).resize((48, 48), Image.NEAREST).save(sortie / "biscotte.png")             # Biscotte (taupe apprivoisée).
	golem = Image.open(f.LPC / "monstres" / "golem" / "golem-walk.png").convert("RGBA")                     # Planche du Gardien de pierre (448x256).
	golem.crop((0, 128, 64, 192)).resize((96, 96), Image.NEAREST).save(sortie / "gardien.png")              # Gardien des Chants de face.
	donjons = f.LPC / "donjons"                                              # Dossier des vrais décors de donjon LPC.
	c_bleu = Image.open(donjons / "cristal_tournant" / "crystal-qubodup-ccby3-32-blue.png").convert("RGBA") # Cristal bleu (256x32).
	c_bleu.crop((0, 0, 32, 32)).resize((44, 44), Image.NEAREST).save(sortie / "cristal_bleu.png")           # Cristal bleu chantant.
	c_vert = Image.open(donjons / "cristal_tournant" / "crystal-qubodup-ccby3-32-green.png").convert("RGBA")# Cristal vert (256x32).
	c_vert.crop((0, 0, 32, 32)).resize((44, 44), Image.NEAREST).save(sortie / "cristal_vert.png")           # Cristal vert chantant.
	colonne = Image.open(donjons / "colonnes_basalte" / "BasaltColumns_0.png").convert("RGBA")              # Colonnes de pierre LPC (384x256).
	colonne.crop((0, 0, 64, 96)).resize((44, 66), Image.NEAREST).save(sortie / "pilier.png")                # Pilier de l'autel secret (3 piliers).
	coffre_b = Image.open(donjons / "coffres_cles_grille" / "chest_squared.png").convert("RGBA")            # Planche de coffres carrés (128x32).
	coffre_b.crop((0, 0, 32, 32)).resize((44, 44), Image.NEAREST).save(sortie / "coffre_boss.png")          # Coffre du boss (Brise-Roche).
	coffre_a = Image.open(donjons / "coffres_cles_grille" / "chest_rounded.png").convert("RGBA")            # Planche de coffres arrondis (128x32).
	coffre_a.crop((0, 0, 32, 32)).resize((44, 44), Image.NEAREST).save(sortie / "coffre_autel.png")         # Autel secret (Hikari).
	minerai = Image.open(donjons / "minerai_forge" / "ore_0.png").convert("RGBA")                           # Planche de minerais LPC (512x512).
	minerai.crop((0, 0, 32, 32)).resize((40, 40), Image.NEAREST).save(sortie / "gemme.png")                 # Gemme brute du Val d'Aube.
	plantes = Image.open(f.LPC / "nature" / "fleurs_plantes_champignons" / "plants.png").convert("RGBA")    # Planche de plantes LPC (512x1024).
	plantes.crop((0, 0, 32, 32)).resize((36, 36), Image.NEAREST).save(sortie / "plante_1.png")              # Touffe de mousse souterraine.
	plantes.crop((32, 0, 64, 32)).resize((36, 36), Image.NEAREST).save(sortie / "plante_2.png")             # Fougère humide (carte jamais vide).
	caverne = Image.open(donjons / "caverne_ruines" / "cavern_ruins.png").convert("RGB")                    # Planche de caverne LPC (768x512).
	caverne.crop((0, 0, 384, 216)).resize((480, 270), Image.NEAREST).save(sortie / "ref_caverne.png")       # Aperçu de référence de roche du jeu.


# Renvoie une balise <img> pointant vers une image préparée dans mine_chantante/.
def _img(nom: str, x: int, y: int, w: int, h: int) -> str:
	return (                                                                 # Place un vrai sprite pixel art aux coordonnées exactes.
		f'<img src="images/{DOSSIER}/{nom}" alt="" '
		f'style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:{h}px;'
		f'image-rendering:pixelated;pointer-events:none">'
	)


# Renvoie le bandeau supérieur avec le titre de la maquette et la règle d'implantation.
def _bandeau(titre: str, regle: str) -> str:
	return (                                                                 # Bandeau fixe en haut de la scène 960 x 540.
		f'<div style="position:absolute;left:16px;right:16px;top:12px;'
		f'padding:7px 14px;background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;gap:12px">'
		f'<b style="font-size:15px;color:{OR}">{titre}</b>'
		f'<span style="font-size:12px;color:{TEXTE_PALE}">{regle}</span></div>'
	)


# Renvoie une pastille de salle sur le plan 960 x 540 avec son contour coloré.
def _salle(x: int, y: int, w: int, h: int, titre: str, info: str, couleur: str = BORD_OR) -> str:
	return (                                                                 # Zone claire représentant une grande salle ou galerie.
		f'<div style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:{h}px;'
		f'background:rgba(24,28,44,0.88);border:2px solid {couleur};border-radius:10px;'
		f'padding:8px 10px;box-sizing:border-box;box-shadow:0 3px 12px rgba(0,0,0,0.55)">'
		f'<div style="font-size:13px;font-weight:700;color:{couleur}">{titre}</div>'
		f'<div style="font-size:11px;color:{TEXTE};line-height:1.3;margin-top:2px">{info}</div></div>'
	)


# Renvoie une étiquette d'acteur ou de butin placée à côté d'un vrai sprite.
def _acteur(sprite: str, x: int, y: int, nom: str, role: str, couleur: str = OR, taille: int = 44) -> str:
	return (                                                                 # Sprite réel accompagné de son nom et rôle.
		_img(sprite, x, y, taille, taille)
		+ f'<div style="position:absolute;left:{x + taille + 6}px;top:{y + 4}px;'
		f'background:{FOND};border:1px solid {couleur};border-radius:5px;padding:3px 7px;line-height:1.25">'
		f'<div style="font-size:11px;font-weight:700;color:{couleur}">{nom}</div>'
		f'<div style="font-size:10px;color:{TEXTE_PALE}">{role}</div></div>'
	)


# Renvoie une pastille de repère (proposé par Claude ou détail de la bible §11).
def _pastille(x: int, y: int, tag: str, texte: str, couleur: str = CLAUDE) -> str:
	return (                                                                 # Étiquette courte pour repérer un élément clé ou « proposé par Claude ».
		f'<div style="position:absolute;left:{x}px;top:{y}px;max-width:240px;'
		f'background:{FOND};border:1px solid {couleur};border-radius:6px;padding:5px 8px;line-height:1.25">'
		f'<div style="font-size:10px;font-weight:700;color:{couleur}">{tag}</div>'
		f'<div style="font-size:11px;color:{TEXTE}">{texte}</div></div>'
	)


# Renvoie la barre du bas résumant les 4 points clés de la maquette.
def _barre_bas(elements: tuple) -> str:
	puces = "".join(                                                         # Construit une puce compacte par règle ou point clé.
		f'<div style="flex:1;background:{CASE};border:1px solid {BORD};border-radius:5px;padding:5px 8px">'
		f'<div style="font-size:10px;font-weight:700;color:{coul}">{tag}</div>'
		f'<div style="font-size:12px;font-weight:700;color:{OR}">{nom}</div>'
		f'<div style="font-size:11px;color:{TEXTE_PALE}">{info}</div></div>'
		for tag, nom, info, coul in elements
	)
	return f'<div style="position:absolute;left:16px;right:16px;bottom:12px;display:flex;gap:8px">{puces}</div>'


# Dessine le fond souterrain commun avec la texture de caverne du jeu et les halos bleu/vert.
def _fond_mine() -> str:
	return (                                                                 # Fond sombre de galerie souterraine à lueur bleue et verte constante.
		'<div style="position:absolute;inset:0;background:#101420"></div>'
		f'<img src="images/{DOSSIER}/ref_caverne.png" alt="" '
		'style="position:absolute;inset:0;width:960px;height:540px;object-fit:cover;opacity:0.20;image-rendering:pixelated">'
		'<div style="position:absolute;inset:0;'
		'background:radial-gradient(circle at 26% 36%, rgba(120,200,255,0.20) 0%, transparent 45%),'
		'radial-gradient(circle at 74% 66%, rgba(158,232,140,0.18) 0%, transparent 45%)"></div>'
	)


# Dessine les cristaux bleus/verts et plantes humides pour respecter la règle « carte jamais vide ».
def _decor_cristaux() -> str:
	return (                                                                 # Cristaux chantants et plantes d'humidité répartis dans les galeries.
		_img("cristal_bleu.png", 26, 76, 30, 30)
		+ _img("cristal_vert.png", 904, 76, 30, 30)
		+ _img("cristal_bleu.png", 448, 224, 32, 32)
		+ _img("cristal_vert.png", 482, 232, 32, 32)
		+ _img("plante_1.png", 28, 434, 28, 28)
		+ _img("plante_2.png", 464, 434, 28, 28)
		+ _img("plante_1.png", 906, 434, 28, 28)
	)


# Proposition A : grande boucle cristalline en 4 salles sur une seule grande carte.
def _maquette_a() -> str:
	couloirs = (                                                             # Couloirs larges (4 cases mini) reliant les 4 salles en boucle.
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<path d="M 380 155 L 540 155 M 730 225 L 730 270 M 540 350 L 380 350 M 205 270 L 205 225" '
		'fill="none" stroke="#78c8ff" stroke-width="18" stroke-linecap="round" opacity="0.35"/>'
		'<path d="M 380 155 L 540 155 M 730 225 L 730 270 M 540 350 L 380 350 M 205 270 L 205 225" '
		'fill="none" stroke="#dab867" stroke-width="3" stroke-dasharray="7 5"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Rappel du titre et du parcours en boucle.
		"A · Grande boucle cristalline en 4 salles (1 grande carte)",
		"Depuis Pierrelune · Couloirs larges + retour rapide après le boss",
	)
	salles = (                                                               # Les 4 salles décrites dans bible/ch1_lieux.md §11.
		_salle(24, 68, 360, 158, "1. Entrée chantante", "Lueur bleu clair, écho doux aux pas, galeries larges.", BLEU)
		+ _acteur("heros.png", 38, 122, "Héros", "Entre depuis Pierrelune", OR, 40)
		+ _acteur("ren.png", 174, 122, "Ren", "Jeune mineur", BLEU, 40)
		+ _acteur("biscotte.png", 36, 174, "Biscotte", "Taupe au casque · renifle cristaux", VERT, 38)
		+ _salle(538, 68, 398, 158, "2. Salle de résonance (Énigme)", "Alignement de cristaux bleus et verts par résonance.", VERT)
		+ _acteur("sept.png", 554, 122, "Sept", "Aide à l'alignement", BLEU, 40)
		+ _img("cristal_bleu.png", 730, 122, 36, 36)
		+ _img("cristal_vert.png", 772, 122, 36, 36)
		+ _pastille(700, 166, "Butin §11", "Poudre de cristal chantant + Gemme brute.", OR)
		+ _salle(538, 268, 398, 156, "3. Autel secret (3 piliers)", "Passage caché derrière 3 grands piliers de basalte.", OR)
		+ _img("pilier.png", 552, 326, 32, 48)
		+ _img("pilier.png", 588, 326, 32, 48)
		+ _img("pilier.png", 624, 326, 32, 48)
		+ _acteur("coffre_autel.png", 672, 330, "Autel secret", "Hikari, baguette de rosée", OR, 40)
		+ _salle(24, 268, 360, 156, "4. Arène du Gardien des Chants", "Grande salle claire · faible à Plante et Eau.", ROUGE)
		+ _acteur("gardien.png", 36, 318, "Gardien des Chants", "Boss Terre réveillé par la Brèche", ROUGE, 54)
		+ _acteur("coffre_boss.png", 216, 370, "Coffre du boss", "Brise-Roche, lance de Pierrelune", OR, 38)
		+ _pastille(210, 312, "Proposé par Claude", "Réveil par la Brèche + tintements et écho pur.", CLAUDE)
	)
	barre = _barre_bas((                                                     # Synthèse des 4 points de la proposition A.
		("Parcours", "Boucle fluide", "Entrée -> Énigme -> Autel -> Boss -> Sortie", OR),
		("Proposé par Claude", "Mise en scène & sons", "Gardien réveillé par la Brèche + écho musical", CLAUDE),
		("Énigme & secret", "Sept + 3 piliers", "Cristaux bleus/verts et baguette Hikari", BLEU),
		("Règle décor", "Jamais vide", "Cristaux, mousses et fougères partout", VERT),
	))
	return f.ecran(_fond_mine() + couloirs + _decor_cristaux() + salles + bandeau + barre, NOIR, voile=False)


# Proposition B : carrefour central chantant avec 3 galeries distinctes (1 grande carte).
def _maquette_b() -> str:
	couloirs = (                                                             # Carrefour central rayonnant largement vers les 3 galeries.
		'<svg viewBox="0 0 960 540" width="960" height="540" style="position:absolute;inset:0;pointer-events:none">'
		'<path d="M 480 220 L 210 150 M 480 220 L 750 150 M 480 265 L 480 310" '
		'fill="none" stroke="#9ee88c" stroke-width="18" stroke-linecap="round" opacity="0.32"/>'
		'<path d="M 480 220 L 210 150 M 480 220 L 750 150 M 480 265 L 480 310" '
		'fill="none" stroke="#dab867" stroke-width="3" stroke-dasharray="7 5"/>'
		'</svg>'
	)
	bandeau = _bandeau(                                                      # Rappel du titre et du carrefour en étoile.
		"B · Carrefour central chantant à 3 galeries (1 grande carte)",
		"Choix libre de l'ordre d'exploration · Salles très lisibles",
	)
	salles = (                                                               # Carrefour au centre et 3 galeries thématiques autour.
		_salle(320, 160, 320, 114, "Carrefour d'entrée (Ren & Biscotte)", "Cristaux géants qui vibrent · air frais et humide.", BLEU)
		+ _acteur("ren.png", 334, 214, "Ren", "Guide du carrefour", BLEU, 38)
		+ _acteur("biscotte.png", 494, 214, "Biscotte", "Renifle les filons", VERT, 38)
		+ _salle(24, 68, 280, 160, "Galerie Ouest : Résonance", "Aligner les cristaux bleus et verts avec Sept.", VERT)
		+ _acteur("sept.png", 36, 122, "Sept", "Énigme sonore", BLEU, 40)
		+ _img("cristal_bleu.png", 180, 124, 34, 34)
		+ _img("cristal_vert.png", 220, 124, 34, 34)
		+ _acteur("gemme.png", 36, 174, "Poudre & Gemme", "Butin du Val d'Aube", OR, 36)
		+ _salle(656, 68, 280, 160, "Galerie Est : Les 3 Piliers", "Autel caché derrière les 3 piliers de pierre.", OR)
		+ _img("pilier.png", 670, 122, 30, 44)
		+ _img("pilier.png", 704, 122, 30, 44)
		+ _img("pilier.png", 738, 122, 30, 44)
		+ _acteur("coffre_autel.png", 670, 172, "Autel Hikari", "Baguette de rosée", OR, 38)
		+ _salle(230, 294, 500, 134, "Galerie Sud : Caverne du Gardien des Chants", "Grande arène souterraine · boss Terre faible à Plante/Eau.", ROUGE)
		+ _acteur("gardien.png", 248, 344, "Gardien des Chants", "Boss réveillé par la Brèche", ROUGE, 54)
		+ _acteur("coffre_boss.png", 494, 356, "Coffre du boss", "Brise-Roche (lance)", OR, 38)
		+ _pastille(24, 294, "Proposé par Claude", "Mise en scène du Gardien + tintements et écho doux.", CLAUDE)
	)
	barre = _barre_bas((                                                     # Synthèse des 4 points de la proposition B.
		("Exploration", "3 ailes au choix", "Résonance, 3 Piliers et Boss depuis le centre", OR),
		("Proposé par Claude", "Brèche & ambiance", "Gardien réveillé + notes cristallines en écho", CLAUDE),
		("Repères", "Biscotte au centre", "Aide à repérer l'autel secret et les gemmes", VERT),
		("Règle décor", "Couloirs larges", "Passages dégagés et plantes humides partout", BLEU),
	))
	return f.ecran(_fond_mine() + couloirs + _decor_cristaux() + salles + bandeau + barre, NOIR, voile=False)


# Proposition C : deux cartes liées (Galeries d'écho puis Caverne du Gardien).
def _maquette_c() -> str:
	separation = (                                                           # Séparation nette entre Carte 1 (haut) et Carte 2 (bas).
		'<div style="position:absolute;left:16px;right:16px;top:256px;height:2px;background:#dab867;opacity:0.65"></div>'
		'<div style="position:absolute;left:402px;top:244px;background:#120f1a;border:1px solid #dab867;'
		'border-radius:12px;padding:2px 10px;font-size:11px;font-weight:700;color:#f2cc73">'
		'Pont souterrain -> Carte 2</div>'
	)
	bandeau = _bandeau(                                                      # Rappel du titre et du découpage en 2 cartes liées.
		"C · Deux cartes liées : Galeries d'écho + Caverne du Gardien",
		"Sépare l'exploration musicale et le grand combat de boss",
	)
	carte1 = (                                                               # Carte 1 (moitié haute) : entrée, énigme de Sept et secret.
		_salle(24, 68, 290, 166, "Carte 1A · Entrée chantante", "Cristaux bleu clair · Ren et Biscotte accueillent le héros.", BLEU)
		+ _acteur("heros.png", 36, 124, "Héros", "Explore la galerie", OR, 38)
		+ _acteur("ren.png", 36, 174, "Ren & Biscotte", "Mineur et taupe", VERT, 38)
		+ _img("biscotte.png", 262, 174, 38, 38)
		+ _salle(334, 68, 300, 166, "Carte 1B · Salle de résonance", "Aligner les cristaux bleus et verts avec Sept.", VERT)
		+ _acteur("sept.png", 346, 124, "Sept", "Accord des cristaux", BLEU, 38)
		+ _img("cristal_bleu.png", 522, 124, 34, 34)
		+ _img("cristal_vert.png", 564, 124, 34, 34)
		+ _acteur("gemme.png", 346, 174, "Butin §11", "Poudre + Gemme brute", OR, 36)
		+ _salle(654, 68, 282, 166, "Carte 1C · Autel secret", "Derrière les 3 piliers : baguette Hikari.", OR)
		+ _img("pilier.png", 668, 124, 30, 44)
		+ _img("pilier.png", 702, 124, 30, 44)
		+ _img("pilier.png", 736, 124, 30, 44)
		+ _acteur("coffre_autel.png", 668, 176, "Autel secret", "Hikari (baguette)", OR, 38)
	)
	carte2 = (                                                               # Carte 2 (moitié basse) : grande salle du boss et ambiance verte.
		_salle(24, 272, 540, 154, "Carte 2 · Caverne du Gardien des Chants", "Grande arène verte · boss Terre faible à Plante et Eau.", ROUGE)
		+ _acteur("gardien.png", 42, 326, "Gardien des Chants", "Réveillé par la Brèche", ROUGE, 54)
		+ _acteur("coffre_boss.png", 296, 338, "Coffre du boss", "Brise-Roche, lance de Pierrelune", OR, 40)
		+ _salle(584, 272, 352, 154, "Ambiance & propositions Claude", "Lueur bleu clair -> vert tendre ; pas de météo.", CLAUDE)
		+ _pastille(598, 324, "Proposé par Claude", "Mise en scène du Gardien + tintements purs et écho doux.", CLAUDE)
	)
	barre = _barre_bas((                                                     # Synthèse des 4 points de la proposition C.
		("2 cartes liées", "Écho -> Boss", "Transition nette du bleu clair vers le vert tendre", OR),
		("Proposé par Claude", "Mise en scène & sons", "Gardien réveillé par la Brèche + écho musical", CLAUDE),
		("Combat", "Grande arène", "Espace large pour esquiver le Gardien des Chants", ROUGE),
		("Règle décor", "Jamais vide", "Cristaux, piliers et plantes sur les 2 cartes", VERT),
	))
	return f.ecran(_fond_mine() + separation + _decor_cristaux() + carte1 + carte2 + bandeau + barre, NOIR, voile=False)


# Enveloppe une scène 960 x 540 dans le cadre responsive du site des choix.
def _cadre(ecran: str) -> str:
	return f'<div class="cadre"><div class="echelle">{ecran}</div></div>'   # Réduit l'écran 960 x 540 à la largeur du site.


# Renvoie la page « La Mine Chantante » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C mélangeables.
		"id": "mine_chantante",                                              # Identifiant unique demandé pour cette page.
		"nom": "La Mine Chantante",                                          # Nom court dans le menu du site.
		"titre": "La Mine Chantante : plan du donjon",                       # Grand titre affiché en haut de la page.
		"intro": (                                                           # Résumé de la bible §11 et des règles d'Issouf.
			"Plan de La Mine Chantante (bible/ch1_lieux.md §11) avec les vrais sprites LPC et décors du jeu : "
			"galerie de cristaux bleus et verts, Ren et sa taupe Biscotte, énigme de résonance avec Sept, "
			"autel secret derrière les 3 piliers (baguette Hikari) et Gardien des Chants (lance Brise-Roche). "
			"Règles respectées : couloirs larges, cartes jamais vides (cristaux et plantes partout), et tout ce qui "
			"est « proposé par Claude » est indiqué en rose. Tu peux mélanger les idées de A, B et C."
		),
		"choisir": [                                                         # Les trois propositions A, B, C mélangeables.
			p(
				"A",
				"Grande boucle cristalline en 4 salles (1 grande carte)",
				"Légende : parcours fluide de l'entrée jusqu'au Gardien des Chants avec retour rapide ; "
				"peu de détours optionnels.",
				_cadre(_maquette_a()),
			),
			p(
				"B",
				"Carrefour central chantant à 3 galeries (1 grande carte)",
				"Légende : permet de choisir l'ordre entre l'énigme de Sept, les 3 piliers et le boss ; "
				"demande un peu plus d'allers-retours.",
				_cadre(_maquette_b()),
			),
			p(
				"C",
				"Deux cartes liées : Galeries d'écho + Caverne du Gardien",
				"Légende : sépare bien l'exploration bleue et la grande arène verte du boss ; "
				"ajoute une transition de carte.",
				_cadre(_maquette_c()),
			),
		],
	}]
