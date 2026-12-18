# choix_terres_basses_1812.py : maquettes du 18/12 pour « Les Terres Basses » (propositions A, B, C).

from pathlib import Path                                                     # Gestion des chemins de fichiers.
from PIL import Image                                                        # Découpe et redimensionnement des vraies images du jeu.
import fabriquer_choix as f                                                  # Couleurs, chemins et gabarits communs du site des choix.

DOSSIER_IMG = f.IMAGES / "terres_basses"                                     # Dossier cible des vraies vignettes du jeu pour cette page.
LPC = f.LPC                                                                  # Raccourci vers les planches graphiques LPC du projet.

NOIR = "#120f1a"                                                             # Fond sombre principal des cartes et encadrés.
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond semi-transparent pour garder les légendes lisibles.
CASE = "#1c1726"                                                             # Fond d'une pastille ou d'un bloc de légende.
BORD = "#3d3350"                                                             # Bordure discrète des blocs.
BORD_OR = "#dab867"                                                          # Bordure dorée des cadres principaux.
OR = "#f2cc73"                                                               # Or vif des titres et repères principaux.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
VERT = "#9ee88c"                                                             # Vert pour la végétation et les plantes partout.
BLEU = "#8cc8ff"                                                             # Bleu pâle pour les mares stagnantes et l'eau noire.
ROUGE = "#e87c7c"                                                            # Rouge doux pour les charognards corrompus.
BADGE_CLAUDE = "#d896ff"                                                     # Violet doux pour marquer « proposé par Claude ».


# Découpe un rectangle sûr dans une planche LPC et l'enregistre en pixel art sans flou.
def _decoupe_lpc(source: Path, boite: tuple, sortie: Path, taille: tuple) -> None:
	img = Image.open(source).convert("RGBA")                                 # Ouvre la planche source avec transparence.
	x0, y0, x1, y1 = boite                                                   # Coordonnées demandées dans la planche.
	zone = img.crop((min(x0, img.width - 1), min(y0, img.height - 1),        # Borne la découpe à la taille réelle du fichier.
		min(x1, img.width), min(y1, img.height)))
	zone.resize(taille, Image.NEAREST).save(sortie)                          # Redimensionne net en pixel art et enregistre en PNG.


# Génère toutes les vraies vignettes du jeu dans outils/choix_site/images/terres_basses/.
def images() -> None:
	DOSSIER_IMG.mkdir(parents=True, exist_ok=True)                           # Crée le dossier de sortie s'il n'existe pas encore.
	Image.open(f.RACINE / "captures" / "forets" / "foret_basses.png").convert("RGB").resize(  # Vraie capture du moteur pour les Terres Basses.
		(480, 270), Image.NEAREST).save(DOSSIER_IMG / "capture_basses.png")
	terrain = LPC / "decors" / "Atlas" / "terrain_atlas.png"                 # Planche principale des arbres, souches, rochers et herbes.
	base = LPC / "decors" / "Atlas" / "base_out_atlas.png"                   # Planche des coffres, sacs et objets extérieurs.
	herbes = LPC / "nature" / "fleurs_plantes_champignons" / "herbes_hautes_odyssey.png"  # Planche des herbes hautes du jeu.
	plantes = LPC / "nature" / "fleurs_plantes_champignons" / "plants.png"   # Planche des plantes et roseaux de marais.
	loup = LPC / "monstres" / "loups" / "wolfsheet1_0.png"                   # Planche de bête sauvage pour figurer les charognards.
	potion = LPC / "objets" / "potions" / "potion-7soul1_20201212" / "potion-7Soul1.png"  # Planche des potions du jeu.
	_decoupe_lpc(terrain, (391, 395, 441, 436), DOSSIER_IMG / "souche.png", (48, 48))     # Vraie souche moussue du jeu.
	_decoupe_lpc(terrain, (834, 803, 862, 830), DOSSIER_IMG / "rocher.png", (48, 48))     # Vrai rocher humide du jeu.
	_decoupe_lpc(terrain, (640, 387, 672, 480), DOSSIER_IMG / "pilier.png", (36, 72))     # Vieux pilier brisé couvert de lierre.
	_decoupe_lpc(herbes, (0, 0, 32, 24), DOSSIER_IMG / "herbes.png", (48, 36))            # Touffe d'herbes hautes.
	_decoupe_lpc(plantes, (0, 0, 64, 64), DOSSIER_IMG / "plantes.png", (48, 48))          # Plantes et feuillages de sous-bois.
	_decoupe_lpc(base, (608, 584, 640, 608), DOSSIER_IMG / "sac_coffre.png", (48, 36))    # Sac / coffre abandonné au bout de la planche.
	_decoupe_lpc(loup, (0, 0, 32, 32), DOSSIER_IMG / "charognard.png", (48, 48))          # Charognard corrompu (bête sauvage).
	_decoupe_lpc(potion, (0, 0, 32, 32), DOSSIER_IMG / "potion.png", (40, 40))            # Potion de soin d'Anselme.
	f.sprite_dossier(LPC / "personnages" / "hero1" / "standard" / "idle", rangee=2, taille=64).save(  # Vrai sprite du héros.
		DOSSIER_IMG / "heros.png")
	f.sprite_dossier(LPC / "personnages" / "pnj" / "bram" / "standard" / "walk", rangee=2, taille=64).save(  # Sprite PNJ (ex. Kael / Garin).
		DOSSIER_IMG / "pnj_kael.png")
	f.sprite_dossier(LPC / "personnages" / "pnj" / "mira" / "standard" / "walk", rangee=2, taille=64).save(  # Sprite PNJ (ex. Brenna / Elen).
		DOSSIER_IMG / "pnj_brenna.png")


# Renvoie un petit badge violet « proposé par Claude » pour signaler chaque ajout de la bible.
def _badge_claude() -> str:
	return (                                                                 # Pastille discrète mais bien visible sur la maquette.
		f'<span style="display:inline-block;margin-left:4px;padding:1px 6px;border-radius:4px;'
		f'background:rgba(216,150,255,0.18);border:1px solid {BADGE_CLAUDE};'
		f'color:{BADGE_CLAUDE};font-size:10px;font-weight:700">proposé par Claude</span>'
	)


# Renvoie une vignette carrée d'un vrai sprite du jeu avec sa légende courte.
def _vignette(fichier: str, legende: str, couleur: str = TEXTE_PALE) -> str:
	return (                                                                 # Carte miniature montrant un vrai asset du projet.
		f'<div style="display:flex;align-items:center;gap:6px;background:{CASE};'
		f'border:1px solid {BORD};border-radius:6px;padding:4px 8px">'
		f'<img src="images/terres_basses/{fichier}" alt="{legende}" '
		f'style="width:32px;height:32px;object-fit:contain;image-rendering:pixelated">'
		f'<span style="font-size:11px;color:{couleur};font-weight:600">{legende}</span></div>'
	)


# Renvoie la barre d'assets réels du jeu utilisée en tête de chaque proposition.
def _barre_assets() -> str:
	puces = (                                                                # Rassemble les vraies images du jeu utilisées dans la zone.
		_vignette("heros.png", "Héros", OR)
		+ _vignette("pnj_kael.png", "Kael / Tomas / Garin", OR)
		+ _vignette("pnj_brenna.png", "Brenna / Elen", OR)
		+ _vignette("charognard.png", "Charognard corrompu", ROUGE)
		+ _vignette("sac_coffre.png", "Sac abandonné", BADGE_CLAUDE)
		+ _vignette("potion.png", "Potion d'Anselme", BADGE_CLAUDE)
		+ _vignette("herbes.png", "Herbes & plantes partout", VERT)
		+ _vignette("souche.png", "Souches & racines", VERT)
	)
	return (                                                                 # Bandeau horizontal rappelant les vrais sprites + capture du jeu.
		f'<div style="display:flex;flex-wrap:wrap;gap:8px;align-items:center;margin-bottom:12px;'
		f'padding:10px;background:{NOIR};border:1px solid {BORD};border-radius:8px">'
		f'<img src="images/terres_basses/capture_basses.png" alt="Vraie capture des Terres Basses" '
		f'style="width:160px;height:90px;object-fit:cover;border-radius:6px;border:1px solid {BORD_OR};image-rendering:pixelated">'
		f'<div style="display:flex;flex-wrap:wrap;gap:6px;flex:1">{puces}</div></div>'
	)


# Renvoie un bloc de zone ou d'événement posé sur la carte schématique en pourcentages.
def _zone(x: float, y: float, l: float, h: float, titre: str, detail: str, couleur: str = BORD_OR) -> str:
	return (                                                                 # Encadré lisible placé directement sur le plan de la carte.
		f'<div style="position:absolute;left:{x}%;top:{y}%;width:{l}%;min-height:{h}%;'
		f'background:{FOND};border:1.5px solid {couleur};border-radius:6px;padding:6px 8px;'
		f'box-sizing:border-box;box-shadow:0 2px 8px rgba(0,0,0,0.65)">'
		f'<div style="font-size:12px;font-weight:700;color:{couleur}">{titre}</div>'
		f'<div style="font-size:11px;color:{TEXTE};line-height:1.3">{detail}</div></div>'
	)


# Renvoie une pastille de sortie vers les cartes voisines (Valcreux / suite du Prologue).
def _sortie(x: float, y: float, texte: str) -> str:
	return (                                                                 # Flèche de liaison en bordure de carte.
		f'<div style="position:absolute;left:{x}%;top:{y}%;transform:translate(-50%,-50%);'
		f'background:{NOIR};border:1px solid {VERT};border-radius:999px;padding:2px 9px;'
		f'font-size:11px;font-weight:700;color:{VERT};white-space:nowrap">{texte}</div>'
	)


# Renvoie des touffes de vraies plantes et décors semées sur la carte pour montrer qu'elle n'est jamais vide.
def _decors_semes(positions: list) -> str:
	imgs = ""                                                                # Accumule les balises img des vrais décors du jeu.
	for x, y, fichier in positions:                                          # Place chaque plante, souche ou rocher aux coordonnées voulues.
		imgs += (
			f'<img src="images/terres_basses/{fichier}" alt="" '
			f'style="position:absolute;left:{x}%;top:{y}%;width:28px;height:28px;'
			f'object-fit:contain;image-rendering:pixelated;opacity:0.9;pointer-events:none">'
		)
	return imgs                                                              # Renvoie la couche de végétation et de racines.


# Renvoie la barre du bas résumant la bible (météo, sons, nuit, détail mémorable).
def _barre_bible(ambiance: str, detail_plan: str) -> str:
	blocs = (                                                                # Quatre cartes courtes sous le plan avec les repères de la bible.
		("Ambiance & Météo", f"{ambiance} Brouillard constant même quand il fait beau à Valcreux."),
		(f"Coffre {_badge_claude()}", "Planche pourrie sur l'eau noire → sac abandonné + Potion de soin d'Anselme."),
		(f"Sons & Nuit {_badge_claude()}", "Cordes basses, coassements, clapotis ; reflets pâles sur les mares la nuit."),
		(f"Détail mémorable {_badge_claude()}", f"{detail_plan} Bottes qui s'enfoncent dans la boue, traces avalées par la brume."),
	)
	html_blocs = "".join(                                                    # Formate chaque bloc dans une grille responsive.
		f'<div style="background:{CASE};border:1px solid {BORD};border-radius:6px;padding:8px 10px">'
		f'<div style="font-size:11px;font-weight:700;color:{OR};margin-bottom:3px">{titre}</div>'
		f'<div style="font-size:11px;color:{TEXTE_PALE};line-height:1.35">{texte}</div></div>'
		for titre, texte in blocs
	)
	return f'<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));gap:8px;margin-top:10px">{html_blocs}</div>'


# Assemble un plan complet (bandeau assets + carte 16:9 avec fond de marais, chemins larges, zones et barre bible).
def _plan_carte(titre: str, sous_titre: str, svg_sol: str, zones: str, decors: list, ambiance: str, detail_plan: str) -> str:
	fond_marais = (                                                          # Fond sombre boueux avec brume basse et texture de capture en filigrane.
		'<div style="position:relative;width:100%;aspect-ratio:16/9;min-height:360px;'
		'background:linear-gradient(180deg, #1b241d 0%, #242b21 55%, #161d19 100%);'
		f'border:2px solid {BORD_OR};border-radius:10px;overflow:hidden">'
		'<img src="images/terres_basses/capture_basses.png" alt="" '
		'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;opacity:0.22;filter:saturate(0.7)">'
		'<div style="position:absolute;inset:0;background:radial-gradient(circle at 50% 60%, rgba(160,185,175,0.14), rgba(12,15,18,0.55))"></div>'
		f'{svg_sol}'
		f'{_decors_semes(decors)}'
		f'<div style="position:absolute;left:12px;right:12px;top:10px;padding:6px 12px;background:{FOND};'
		f'border:1px solid {BORD_OR};border-radius:6px;display:flex;justify-content:space-between;align-items:center;gap:8px">'
		f'<b style="font-size:13px;color:{OR}">{titre}</b>'
		f'<span style="font-size:11px;color:{TEXTE_PALE}">{sous_titre}</span></div>'
		f'{zones}'
		'</div>'
	)
	return _barre_assets() + fond_marais + _barre_bible(ambiance, detail_plan)  # Renvoie l'ensemble complet de la proposition.


# Dessine la proposition A : grande boucle boueuse autour d'une vaste mare d'eau noire.
def _maquette_a() -> str:
	svg = (                                                                  # Chemin large en fer à cheval + grande mare centrale + planche pourrie.
		'<svg viewBox="0 0 100 100" preserveAspectRatio="none" style="position:absolute;inset:0;width:100%;height:100%">'
		'<ellipse cx="52" cy="54" rx="22" ry="20" fill="#121e28" stroke="#36556b" stroke-width="1.2"/>'
		'<path d="M 10 34 L 30 34 Q 52 24 76 34 L 78 72 Q 52 84 24 72 L 22 40" '
		'fill="none" stroke="#6c5943" stroke-width="9" stroke-linecap="round" stroke-linejoin="round" opacity="0.88"/>'
		'<rect x="50" y="70" width="5" height="12" fill="#8b6b46" stroke="#3e2c19" stroke-width="0.6"/>'
		'</svg>'
	)
	zones = (                                                                # Repères du Prologue, combat et coffre.
		_sortie(9, 34, "← Valcreux")
		+ _sortie(89, 52, "Suite du Prologue →")
		+ _zone(12, 16, 26, 18, "Entrée & Groupe du Prologue",
			"<b>Kael Dorran</b>, <b>Brenna</b>, <b>Tomas</b>, <b>Garin & Elen</b> au bord du chemin large.", OR)
		+ _zone(62, 16, 26, 18, "Premier danger (Kael)",
			"Brume épaisse sur les racines tordues ; Kael montre sa vraie nature ici.", TEXTE_PALE)
		+ _zone(63, 62, 26, 20, "Meute de charognards",
			"Combat sans Système au Prologue · drop : <i>Cuir de charognard</i>.", ROUGE)
		+ _zone(28, 66, 27, 20, f"Planche pourrie {_badge_claude()}",
			"Au bout de la planche sur l'eau noire : sac avec <i>Potion de soin d'Anselme</i>.", BADGE_CLAUDE)
	)
	decors = [                                                               # Plantes, herbes, souches et rochers partout (carte jamais vide).
		(6, 52, "herbes.png"), (14, 78, "souche.png"), (18, 46, "plantes.png"), (42, 20, "herbes.png"),
		(48, 36, "plantes.png"), (55, 42, "rocher.png"), (82, 22, "souche.png"), (88, 76, "herbes.png"),
		(40, 84, "plantes.png"), (72, 44, "rocher.png"), (8, 84, "pilier.png"),
	]
	return _plan_carte(                                                      # Assemble la proposition A complète.
		"A · La cuvette en boucle autour de la grande mare noire",
		"Chemin large 3-4 cases · Plantes, racines et souches partout · Carte d'un seul tenant",
		svg, zones, decors,
		"Cuvette humide et boueuse, vase et mousse froide.",
		"Un seul tour complet clair ;",
	)


# Dessine la proposition B : îlots de boue ferme reliés par de larges planches sur l'eau noire.
def _maquette_b() -> str:
	svg = (                                                                  # Grande nappe d'eau noire + 4 îlots de terre + pontons de planches larges.
		'<svg viewBox="0 0 100 100" preserveAspectRatio="none" style="position:absolute;inset:0;width:100%;height:100%">'
		'<rect x="8" y="24" width="84" height="62" rx="14" fill="#111d26" opacity="0.88"/>'
		'<ellipse cx="22" cy="44" rx="14" ry="15" fill="#5e4d3a"/>'
		'<ellipse cx="52" cy="46" rx="15" ry="16" fill="#5e4d3a"/>'
		'<ellipse cx="80" cy="48" rx="13" ry="15" fill="#5e4d3a"/>'
		'<ellipse cx="48" cy="76" rx="13" ry="10" fill="#5e4d3a"/>'
		'<rect x="33" y="42" width="10" height="7" fill="#8b6b46" stroke="#3e2c19" stroke-width="0.6"/>'
		'<rect x="64" y="43" width="10" height="7" fill="#8b6b46" stroke="#3e2c19" stroke-width="0.6"/>'
		'<rect x="46" y="59" width="6" height="11" fill="#8b6b46" stroke="#3e2c19" stroke-width="0.6"/>'
		'</svg>'
	)
	zones = (                                                                # Repères posés sur les îlots.
		_sortie(8, 44, "← Valcreux")
		+ _sortie(92, 48, "Suite →")
		+ _zone(8, 15, 27, 18, "Îlot d'entrée (PNJ)",
			"<b>Kael</b>, <b>Brenna</b>, <b>Tomas</b>, <b>Garin & Elen</b> avant le premier ponton.", OR)
		+ _zone(38, 15, 27, 18, "Îlot central (Combats)",
			"Meute de charognards corrompus (drop : <i>Cuir de charognard</i>) dans la brume.", ROUGE)
		+ _zone(68, 15, 25, 18, "Îlot Est (Sortie)",
			"Racines tordues, vase et sortie large vers la suite du chapitre.", VERT)
		+ _zone(59, 68, 30, 20, f"Îlot Sud & Planche {_badge_claude()}",
			"Planche pourrie sur l'eau noire → sac avec <i>Potion de soin d'Anselme</i>.", BADGE_CLAUDE)
	)
	decors = [                                                               # Végétation sur chaque îlot et dans l'eau.
		(14, 52, "herbes.png"), (24, 34, "plantes.png"), (44, 50, "souche.png"), (56, 36, "herbes.png"),
		(76, 54, "rocher.png"), (83, 36, "plantes.png"), (38, 72, "herbes.png"), (20, 76, "pilier.png"),
		(70, 76, "souche.png"), (30, 62, "plantes.png"),
	]
	return _plan_carte(                                                      # Assemble la proposition B complète.
		"B · Les îlots de boue reliés par des planches larges",
		"Pontons de 3 cases sur l'eau noire · Plantes et roseaux sur chaque berge",
		svg, zones, decors,
		"Mares stagnantes partout et pontons glissants.",
		"Chaque îlot crée un combat net ;",
	)


# Dessine la proposition C : vallon en deux paliers (halte brumeuse en haut, bas-fonds des charognards en bas).
def _maquette_c() -> str:
	svg = (                                                                  # Deux paliers reliés par un large goulet boueux au centre.
		'<svg viewBox="0 0 100 100" preserveAspectRatio="none" style="position:absolute;inset:0;width:100%;height:100%">'
		'<path d="M 10 34 L 84 34" fill="none" stroke="#6c5943" stroke-width="9" stroke-linecap="round"/>'
		'<path d="M 50 34 L 50 72" fill="none" stroke="#6c5943" stroke-width="9" stroke-linecap="round"/>'
		'<path d="M 18 72 L 82 72" fill="none" stroke="#6c5943" stroke-width="8" stroke-linecap="round"/>'
		'<ellipse cx="22" cy="78" rx="14" ry="12" fill="#111d26" stroke="#36556b" stroke-width="1"/>'
		'<rect x="20" y="64" width="5" height="10" fill="#8b6b46" stroke="#3e2c19" stroke-width="0.6"/>'
		'</svg>'
	)
	zones = (                                                                # Repères répartis entre palier haut et cuvette basse.
		_sortie(9, 34, "← Valcreux")
		+ _sortie(90, 34, "Suite →")
		+ _zone(12, 14, 30, 17, "Palier haut : Halte brumeuse",
			"<b>Kael Dorran</b>, <b>Brenna</b>, <b>Tomas</b>, <b>Garin & Elen</b> au bord du chemin large.", OR)
		+ _zone(56, 14, 31, 17, "Descente vers la cuvette",
			"Le brouillard rampe au ras du sol et cache les racines tordues.", TEXTE_PALE)
		+ _zone(56, 62, 31, 20, "Bas-fonds des charognards",
			"Meute de charognards corrompus (drop : <i>Cuir de charognard</i>) dans la vase.", ROUGE)
		+ _zone(8, 56, 30, 20, f"Mare noire & Sac {_badge_claude()}",
			"Planche pourrie sur l'eau noire : <i>Potion de soin d'Anselme</i> à récupérer.", BADGE_CLAUDE)
	)
	decors = [                                                               # Plantes et décors sur les deux paliers.
		(42, 22, "herbes.png"), (44, 48, "plantes.png"), (55, 48, "souche.png"), (84, 52, "herbes.png"),
		(12, 46, "rocher.png"), (36, 82, "plantes.png"), (68, 84, "herbes.png"), (78, 44, "pilier.png"),
		(28, 42, "souche.png"), (88, 76, "rocher.png"),
	]
	return _plan_carte(                                                      # Assemble la proposition C complète.
		"C · Le vallon en deux paliers (halte haute + cuvette basse)",
		"Chemins larges en T · Combat optionnel ou obligé dans la cuvette sud",
		svg, zones, decors,
		"Contraste net entre le sentier haut et la cuvette noyée de brume.",
		"La descente vers les bas-fonds renforce la tension ;",
	)


# Renvoie la page « Les Terres Basses » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	libre = lambda *a: dict(p(*a), libre=True)                               # Affichage pleine largeur lisible pour les plans et vraies images.
	return [{                                                                # Page unique avec les trois plans A, B, C mélangeables.
		"id": "terres_basses",                                               # Identifiant unique demandé pour la page.
		"nom": "Les Terres Basses",                                          # Nom court affiché dans le menu du site.
		"titre": "Les Terres Basses : plan A, B, C",                         # Grand titre affiché en haut de la page.
		"intro": (                                                           # Rappel de la bible (5. Les Terres Basses) et des règles d'Issouf.
			"Lieu du Prologue (bible/ch1_lieux.md, §5 Les Terres Basses) : une cuvette humide et boueuse où Kael "
			"montre sa vraie nature dès le premier danger, face à une meute de charognards corrompus (drop : Cuir de charognard). "
			"Règles appliquées : cartes jamais vides (plantes, racines et décor partout), passages larges pour rester lisible "
			"(comme les rues larges des villages, et les grandes villes découpées en 2 ou 3 cartes). "
			"Tu peux mélanger A, B et C (par exemple le tour de A avec les planches de B). "
			"Tout ce qui est marqué « proposé par Claude » vient directement des ajouts de la bible."
		),
		"choisir": [                                                         # Les trois propositions A, B, C mélangeables.
			libre(
				"A",
				"La cuvette en boucle autour de la grande mare noire",
				"Ce qui est bien : boucle simple à parcourir, la grande mare centrale attire l'œil et la planche "
				"pourrie (proposé par Claude) se voit tout de suite. "
				"Ce qui est moins bien : une seule grande zone ouverte, moins de découpage entre calme et danger.",
				_maquette_a(),
			),
			libre(
				"B",
				"Les îlots de boue reliés par des planches larges",
				"Ce qui est bien : ambiance marais très marquée avec reflets sur l'eau noire et combats bien "
				"séparés sur chaque îlot. "
				"Ce qui est moins bien : les pontons obligent à suivre un ordre précis.",
				_maquette_b(),
			),
			libre(
				"C",
				"Le vallon en deux paliers (halte haute + cuvette basse)",
				"Ce qui est bien : on voit d'abord Kael, Brenna, Tomas, Garin & Elen sur le palier haut avant de "
				"descendre dans la boue et le brouillard des charognards. "
				"Ce qui est moins bien : la cuvette du bas forme un cul-de-sac où il faut revenir sur ses pas.",
				_maquette_c(),
			),
		],
	}]
