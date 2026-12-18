# choix_hautegarde_plans_1812.py : maquettes pour « Hautegarde : la grande cité en plusieurs cartes » (propositions A, B, C).

from pathlib import Path                                                     # Gestion des chemins de fichiers.
from PIL import Image                                                        # Découpe et redimensionnement des vraies images du jeu.
import fabriquer_choix as f                                                  # Couleurs, chemins et gabarits communs du site des choix.

NOIR = "#120f1a"                                                             # Fond sombre principal des cartes et des cadres.
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond semi-transparent pour garder les textes lisibles.
CASE = "#1c1726"                                                             # Fond d'une case ou d'une légende.
BORD = "#3d3350"                                                             # Bordure discrète des blocs.
BORD_OR = "#dab867"                                                          # Bordure dorée des cadres importants.
OR = "#f2cc73"                                                               # Or vif des titres et repères principaux.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
VERT = "#9ee88c"                                                             # Vert pour les plantes, décors et sorties.
BLEU = "#8cc8ff"                                                             # Bleu pour l'eau, les lavoirs et canaux.
BADGE_CLAUDE = "#d896ff"                                                     # Violet doux pour marquer « proposé par Claude ».

DOSSIER_IMG = f.IMAGES / "hautegarde_plans"                                  # Dossier de sortie des vraies vignettes du site.


# Cherche le sous-dossier d'animation disponible pour un PNJ (idle sinon walk).
def _dossier_pnj(nom_pnj: str) -> Path:
	base = f.LPC / "personnages" / "pnj" / nom_pnj / "standard"              # Dossier standard des calques LPC du PNJ.
	idle = base / "idle"                                                     # Pose immobile si elle existe.
	return idle if idle.exists() else base / "walk"                          # Repli sur la marche si idle est absent.


# Découpe un carré sûr dans une planche LPC et le redimensionne en pixel art.
def _decoupe_lpc(source: Path, boite: tuple, sortie: Path, taille: tuple) -> None:
	img = Image.open(source).convert("RGBA")                                 # Ouvre la planche source avec transparence.
	x0, y0, x1, y1 = boite                                                   # Coordonnées demandées dans la planche.
	zone = img.crop((min(x0, img.width - 1), min(y0, img.height - 1),        # Borne la découpe à la taille réelle du fichier.
		min(x1, img.width), min(y1, img.height)))
	zone.resize(taille, Image.NEAREST).save(sortie)                          # Redimensionne net sans flou et enregistre en PNG.


# Génère toutes les vraies vignettes du jeu dans outils/choix_site/images/hautegarde_plans/.
def images() -> None:
	DOSSIER_IMG.mkdir(parents=True, exist_ok=True)                           # Crée le dossier des images s'il n'existe pas.
	_decoupe_lpc(                                                            # Vignette d'ambiance cité fortifiée (vraie planche LPC).
		f.LPC / "batiments" / "ville_exterieur" / "LPC_city_outside_1" / "LPC_city_outside" / "preview1.png",
		(0, 0, 320, 200), DOSSIER_IMG / "apercu_cite.png", (320, 200),
	)
	_decoupe_lpc(                                                            # Vignette des remparts en pierre (vraie planche LPC).
		f.LPC / "batiments" / "murs" / "lpc-walls" / "lpc-walls" / "walls.png",
		(0, 0, 128, 128), DOSSIER_IMG / "remparts.png", (96, 96),
	)
	_decoupe_lpc(                                                            # Vignette monumentale pour la Basilique (château LPC).
		f.LPC / "ville" / "chateau_zabin" / "Castle2_5.png",
		(0, 0, 160, 160), DOSSIER_IMG / "basilique.png", (96, 96),
	)
	_decoupe_lpc(                                                            # Vignette d'étal pour la Place du Marché (vraie planche LPC).
		f.LPC / "ville" / "etal_marchand" / "vendors_table_3.png",
		(0, 0, 96, 96), DOSSIER_IMG / "marche.png", (80, 80),
	)
	_decoupe_lpc(                                                            # Vignette de fontaine / bassin pour les Lavoirs (LPC).
		f.LPC / "ville" / "fontaine_sharm" / "WaterFountain.png",
		(0, 0, 96, 96), DOSSIER_IMG / "lavoirs.png", (80, 80),
	)
	_decoupe_lpc(                                                            # Vignette de plantes et décors médiévaux (jamais vide).
		f.LPC / "ville" / "decorations_village" / "decorations-medieval.png",
		(0, 0, 128, 128), DOSSIER_IMG / "decors.png", (80, 80),
	)
	_decoupe_lpc(                                                            # Vignette du chat « Rang-E » depuis la planche LPC chats.
		f.LPC / "animaux" / "chats_bluecarrot" / "chats.png",
		(0, 0, 32, 32), DOSSIER_IMG / "chat_range.png", (64, 64),
	)
	Image.open(f.RACINE / "captures" / "plan_jour_valcreux.png").convert("RGB").resize(  # Vraie capture du moteur du jeu pour fond.
		(480, 270), Image.NEAREST).save(DOSSIER_IMG / "capture_moteur.png")
	correspondance_pnj = {                                                   # Associe les PNJ de Hautegarde à de vrais dossiers LPC du jeu.
		"garance": "lena",                                                   # Cheffe de la Guilde des Arpenteurs.
		"ulric": "roland",                                                   # Forgeron de la Guilde.
		"kaito": "jin",                                                      # Arpenteur à la Guilde.
		"riku": "bram",                                                      # Arpenteur « le Caillou ».
		"sora": "mira",                                                      # Marchande d'élixirs et rations.
		"seraphin": "aldric",                                                # Prêtre / figure de la Basilique.
		"kenji": "gaspard",                                                  # Personnage à la Place de la Basilique.
		"nell": "sana",                                                      # Habitante près des Lavoirs.
		"hana": "willem",                                                    # Guide vers le Raccourci des Lavoirs.
		"lysa": "lysa",                                                      # Compagne devant les canaux la nuit.
	}
	for cle, dossier_pnj in correspondance_pnj.items():                      # Génère chaque vignette de PNJ en 96x96 pixel art.
		f.sprite_dossier(_dossier_pnj(dossier_pnj), DOSSIER_IMG / f"pnj_{cle}.png", rangee=2, taille=96)


# Renvoie un petit badge HTML « proposé par Claude » conforme à la bible.
def _badge_claude() -> str:
	return (                                                                 # Étiquette violette claire pour tracer les ajouts de Claude.
		f'<span style="display:inline-block;padding:1px 6px;margin-left:5px;'
		f'border-radius:4px;background:rgba(216,150,255,0.16);border:1px solid {BADGE_CLAUDE};'
		f'color:{BADGE_CLAUDE};font-size:10px;font-weight:700;vertical-align:middle">'
		f'proposé par Claude</span>'
	)


# Renvoie la vignette d'un PNJ ou du chat avec son nom dessous.
def _puce_pnj(fichier: str, nom: str, note: str = "") -> str:
	detail = f'<div style="font-size:10px;color:{TEXTE_PALE}">{note}</div>' if note else ""  # Précision optionnelle sous le nom.
	return (                                                                 # Petite carte portrait pour placer un PNJ sur un quartier.
		f'<div style="display:inline-flex;align-items:center;gap:6px;padding:3px 8px 3px 4px;'
		f'background:{CASE};border:1px solid {BORD};border-radius:6px;margin:2px">'
		f'<img src="images/hautegarde_plans/{fichier}" alt="{nom}" '
		f'style="width:28px;height:28px;image-rendering:pixelated;border-radius:4px;background:#100d17">'
		f'<div><div style="font-size:11px;font-weight:700;color:{OR}">{nom}</div>{detail}</div></div>'
	)


# Renvoie un bloc représentant un lieu ou secret posé sur une carte.
def _bloc_lieu(x: int, y: int, w: int, h: int, titre: str, detail: str, couleur: str = OR) -> str:
	return (                                                                 # Zone cliquable visuellement avec bordure colorée et titre net.
		f'<div style="position:absolute;left:{x}%;top:{y}%;width:{w}%;height:{h}%;'
		f'background:rgba(28,23,38,0.92);border:2px solid {couleur};border-radius:6px;'
		f'padding:5px 7px;box-sizing:border-box;overflow:hidden">'
		f'<div style="font-size:12px;font-weight:700;color:{couleur};line-height:1.15">{titre}</div>'
		f'<div style="font-size:10px;color:{TEXTE};margin-top:2px;line-height:1.2">{detail}</div></div>'
	)


# Renvoie un marqueur de sortie entre cartes ou vers l'extérieur.
def _sortie(x: int, y: int, libelle: str, couleur: str = VERT) -> str:
	return (                                                                 # Flèche de liaison bien visible sur les bords de la carte.
		f'<div style="position:absolute;left:{x}%;top:{y}%;transform:translate(-50%,-50%);'
		f'padding:2px 7px;background:{NOIR};border:1.5px solid {couleur};border-radius:99px;'
		f'font-size:10px;font-weight:700;color:{couleur};white-space:nowrap;z-index:3">{libelle}</div>'
	)


# Dessine le plan d'ensemble (liaisons entre les 2 ou 3 cartes + remparts + sorties).
def _plan_ensemble(titre: str, sous_titre: str, svg_liens: str, noeuds_html: str) -> str:
	return (                                                                 # Encadré haut montrant toute la cité découpée en quartiers.
		f'<div style="background:{CASE};border:2px solid {BORD_OR};border-radius:10px;padding:12px;margin-bottom:12px">'
		f'<div style="display:flex;justify-content:space-between;align-items:center;gap:10px;margin-bottom:8px;flex-wrap:wrap">'
		f'<b style="font-size:15px;color:{OR}">Plan d\'ensemble · {titre}</b>'
		f'<span style="font-size:12px;color:{TEXTE_PALE}">{sous_titre}</span></div>'
		f'<div style="position:relative;height:210px;background:linear-gradient(180deg,#201b2e 0%,#15121f 100%);'
		f'border:2px dashed #5d5075;border-radius:8px;overflow:hidden">'
		f'<img src="images/hautegarde_plans/apercu_cite.png" alt="" '
		f'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;opacity:0.16;image-rendering:pixelated">'
		f'<div style="position:absolute;left:8px;top:6px;font-size:10px;color:{TEXTE_PALE}">'
		f'Remparts fortifiés tout autour · Rues larges (3-4 cases) · Plantes et décor dans chaque rue</div>'
		f'{svg_liens}{noeuds_html}</div></div>'
	)


# Dessine le plan détaillé d'une carte individuelle (rues larges, lieux, sorties, PNJ, décors).
def _plan_carte(numero: str, titre: str, taille: str, rues_svg: str, blocs: str, sorties: str, pnjs: str, legende: str) -> str:
	return (                                                                 # Fiche complète d'une des cartes composant Hautegarde.
		f'<div style="background:{CASE};border:1px solid {BORD};border-radius:10px;padding:10px">'
		f'<div style="display:flex;justify-content:space-between;align-items:center;gap:8px;margin-bottom:6px">'
		f'<b style="font-size:14px;color:{OR}">{numero} · {titre}</b>'
		f'<span style="font-size:11px;color:{VERT}">{taille}</span></div>'
		f'<div style="position:relative;height:245px;background:#1a221c;border:2px solid #4a405e;'
		f'border-radius:8px;overflow:hidden;margin-bottom:8px">'
		f'<img src="images/hautegarde_plans/capture_moteur.png" alt="" '
		f'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;opacity:0.20;image-rendering:pixelated">'
		f'{rues_svg}{blocs}{sorties}</div>'
		f'<div style="display:flex;flex-wrap:wrap;align-items:center;margin-bottom:6px">{pnjs}</div>'
		f'<div style="font-size:11px;color:{TEXTE_PALE};border-top:1px solid {BORD};padding-top:5px">{legende}</div>'
		f'</div>'
	)


# Bandeau d'aperçu des vraies briques visuelles du jeu (remparts, basilique, marché, lavoirs, plantes).
def _bandeau_assets() -> str:
	elements = (                                                             # Liste des 5 vraies vignettes découpées depuis assets/.
		("remparts.png", "Remparts pierre"),
		("basilique.png", "Basilique & Guilde"),
		("marche.png", "Étals du Marché"),
		("lavoirs.png", "Lavoirs & fontaines"),
		("decors.png", "Plantes & décor"),
	)
	tuiles = "".join(                                                        # Fabrique une petite tuile par asset du projet.
		f'<div style="display:flex;align-items:center;gap:6px;background:{CASE};'
		f'border:1px solid {BORD};border-radius:6px;padding:4px 8px">'
		f'<img src="images/hautegarde_plans/{img}" alt="{nom}" '
		f'style="width:34px;height:34px;image-rendering:pixelated;border-radius:4px;background:#0e0b14">'
		f'<span style="font-size:11px;color:{TEXTE}">{nom}</span></div>'
		for img, nom in elements
	)
	return f'<div style="display:flex;flex-wrap:wrap;gap:8px;margin-bottom:10px">{tuiles}</div>'


# Proposition A : découpage en 2 grandes cartes (Quartier Haut + Quartier Bas en palier).
def _maquette_a() -> str:
	ensemble = _plan_ensemble(                                               # Schéma global de A : 2 cartes empilées nord/sud.
		"Découpage A en 2 cartes (Quartier Haut + Quartier Bas)",
		"Simple à parcourir : 1 escalier large relie le Haut et le Bas",
		'<svg viewBox="0 0 100 100" preserveAspectRatio="none" style="position:absolute;inset:0;width:100%;height:100%">'
		'<rect x="16" y="18" width="68" height="30" rx="3" fill="rgba(242,204,115,0.14)" stroke="#f2cc73" stroke-width="1"/>'
		'<rect x="16" y="58" width="68" height="28" rx="3" fill="rgba(140,200,255,0.14)" stroke="#8cc8ff" stroke-width="1"/>'
		'<line x1="50" y1="48" x2="50" y2="58" stroke="#9ee88c" stroke-width="2" stroke-dasharray="2 1"/>'
		'</svg>',
		'<div style="position:absolute;left:20%;top:23%;font-size:12px;color:#f2cc73"><b>Carte 1 : Quartier Haut</b> · Guilde, Marché, Basilique, Remparts Nord</div>'
		'<div style="position:absolute;left:20%;top:64%;font-size:12px;color:#8cc8ff"><b>Carte 2 : Quartier Bas</b> · Lavoirs, Ruelles, Puits aux Rats, Remparts Sud</div>'
		+ _sortie(12, 33, "← Terres Basses")
		+ _sortie(50, 53, "↕ Grand Escalier (4 cases)")
		+ _sortie(88, 72, "Puits aux Rats →", BLEU),
	)
	carte1 = _plan_carte(                                                    # Détail de la Carte 1 : Quartier Haut.
		"Carte 1", "Quartier Haut (Guilde, Marché, Basilique)", "96 × 68 cases · Rues 4 cases",
		'<svg viewBox="0 0 100 100" preserveAspectRatio="none" style="position:absolute;inset:0;width:100%;height:100%">'
		'<rect x="0" y="42" width="100" height="16" fill="#4f4857" opacity="0.88"/>'
		'<rect x="44" y="18" width="14" height="82" fill="#4f4857" opacity="0.88"/>'
		'</svg>',
		_bloc_lieu(6, 10, 27, 30, "Guilde des Arpenteurs", "Tableau des contrats, Forge d'Ulric, hall bruyant")
		+ _bloc_lieu(36, 12, 28, 28, "Place du Marché", f"Étal de Sora · Caisse secrète {_badge_claude()}")
		+ _bloc_lieu(68, 10, 26, 30, "Place de la Basilique", "Bannières blanches, cloches et gardes")
		+ _bloc_lieu(8, 64, 30, 24, "Remparts & Jardin", "Arbres, bancs, lanternes et fleurs (jamais vide)", VERT),
		_sortie(8, 50, "← Route Terres Basses") + _sortie(51, 92, "↓ Vers Quartier Bas"),
		_puce_pnj("pnj_garance.png", "Garance", "Guilde")
		+ _puce_pnj("pnj_ulric.png", "Ulric", "Forge")
		+ _puce_pnj("pnj_kaito.png", "Kaito", "Guilde")
		+ _puce_pnj("pnj_riku.png", "Riku", "Guilde")
		+ _puce_pnj("chat_range.png", "Rang-E", "Tableau")
		+ _puce_pnj("pnj_sora.png", "Sora", "Marché")
		+ _puce_pnj("pnj_seraphin.png", "Séraphin", "Basilique")
		+ _puce_pnj("pnj_kenji.png", "Kenji", "Basilique"),
		"Légende : grande avenue horizontale de 4 cases entre Guilde, Marché et Basilique ; plantes, caisses et lanternes partout.",
	)
	carte2 = _plan_carte(                                                    # Détail de la Carte 2 : Quartier Bas.
		"Carte 2", "Quartier Bas (Lavoirs, Ruelles & Canaux)", "96 × 64 cases · Rues 3-4 cases",
		'<svg viewBox="0 0 100 100" preserveAspectRatio="none" style="position:absolute;inset:0;width:100%;height:100%">'
		'<rect x="44" y="0" width="14" height="72" fill="#4f4857" opacity="0.88"/>'
		'<rect x="12" y="45" width="76" height="14" fill="#4f4857" opacity="0.88"/>'
		'<rect x="6" y="74" width="88" height="14" fill="#274c6b" opacity="0.85"/>'
		'</svg>',
		_bloc_lieu(7, 14, 32, 28, "Grand Lavoir", "Bassins d'eau froide, étendoirs à linge", BLEU)
		+ _bloc_lieu(62, 14, 31, 28, "Boutique de la Mèche", "Secrète si Nell aidée · Ruelles fleuries")
		+ _bloc_lieu(8, 62, 34, 24, "Raccourci des Lavoirs", f"Planche amovible & craie {_badge_claude()}", BADGE_CLAUDE)
		+ _bloc_lieu(60, 62, 32, 24, "Entrée Puits aux Rats", f"Torches la nuit · Lysa {_badge_claude()}", BLEU),
		_sortie(51, 8, "↑ Vers Quartier Haut") + _sortie(90, 74, "Puits aux Rats →", BLEU),
		_puce_pnj("pnj_nell.png", "Nell", "Lavoirs")
		+ _puce_pnj("pnj_hana.png", "Hana", "Raccourci")
		+ _puce_pnj("pnj_lysa.png", "Lysa", "Nuit / Canaux"),
		"Légende : rue en T de 3-4 cases, canal au sud avec ponts, étendoirs et tonneaux pour habiller chaque recoin.",
	)
	grille = f'<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(360px,1fr));gap:12px">{carte1}{carte2}</div>'
	return _bandeau_assets() + ensemble + grille


# Proposition B : découpage en 3 cartes (Cœur Marché+Guilde / Basilique+Remparts / Quartier Bas).
def _maquette_b() -> str:
	ensemble = _plan_ensemble(                                               # Schéma global de B : 3 cartes en L clair.
		"Découpage B en 3 cartes (Place & Guilde / Basilique / Quartier Bas)",
		"Chaque ambiance a sa propre carte respirante",
		'<svg viewBox="0 0 100 100" preserveAspectRatio="none" style="position:absolute;inset:0;width:100%;height:100%">'
		'<rect x="10" y="18" width="38" height="32" rx="3" fill="rgba(242,204,115,0.14)" stroke="#f2cc73" stroke-width="1"/>'
		'<rect x="54" y="18" width="38" height="32" rx="3" fill="rgba(242,204,115,0.18)" stroke="#dab867" stroke-width="1"/>'
		'<rect x="10" y="58" width="38" height="28" rx="3" fill="rgba(140,200,255,0.14)" stroke="#8cc8ff" stroke-width="1"/>'
		'<line x1="48" y1="34" x2="54" y2="34" stroke="#9ee88c" stroke-width="2"/>'
		'<line x1="29" y1="50" x2="29" y2="58" stroke="#9ee88c" stroke-width="2"/>'
		'</svg>',
		'<div style="position:absolute;left:12%;top:24%;font-size:11px;color:#f2cc73"><b>Carte 1 : Marché & Guilde</b><br>Carrefour central</div>'
		'<div style="position:absolute;left:56%;top:24%;font-size:11px;color:#f2cc73"><b>Carte 2 : Basilique</b><br>& Remparts Est</div>'
		'<div style="position:absolute;left:12%;top:64%;font-size:11px;color:#8cc8ff"><b>Carte 3 : Quartier Bas</b><br>Lavoirs & Puits aux Rats</div>'
		+ _sortie(6, 34, "← Route")
		+ _sortie(51, 34, "↔ Arche")
		+ _sortie(29, 54, "↕ Escaliers")
		+ _sortie(53, 72, "Puits aux Rats →", BLEU),
	)
	carte1 = _plan_carte(                                                    # Détail Carte 1 : Cœur de cité (Marché + Guilde).
		"Carte 1", "Cœur de Cité (Place du Marché & Guilde)", "84 × 64 cases · Rues 4 cases",
		'<svg viewBox="0 0 100 100" preserveAspectRatio="none" style="position:absolute;inset:0;width:100%;height:100%">'
		'<rect x="0" y="42" width="100" height="16" fill="#4f4857" opacity="0.88"/>'
		'<rect x="42" y="0" width="16" height="100" fill="#4f4857" opacity="0.88"/>'
		'</svg>',
		_bloc_lieu(8, 10, 32, 28, "Guilde des Arpenteurs", "Hall, tableau du chat Rang-E, Forge d'Ulric")
		+ _bloc_lieu(60, 10, 32, 28, "Place du Marché", f"Étal de Sora, fontaine centrale")
		+ _bloc_lieu(60, 64, 32, 24, "Entrepôts du Marché", f"Caisse à pousser → Gemme {_badge_claude()}", BADGE_CLAUDE),
		_sortie(8, 50, "← Terres Basses") + _sortie(90, 50, "Basilique →") + _sortie(50, 92, "↓ Quartier Bas"),
		_puce_pnj("pnj_garance.png", "Garance")
		+ _puce_pnj("pnj_ulric.png", "Ulric")
		+ _puce_pnj("pnj_kaito.png", "Kaito")
		+ _puce_pnj("pnj_riku.png", "Riku")
		+ _puce_pnj("chat_range.png", "Rang-E")
		+ _puce_pnj("pnj_sora.png", "Sora"),
		"Légende : carrefour en croix très lisible ; étals, tonneaux et arbres sur la place.",
	)
	carte2 = _plan_carte(                                                    # Détail Carte 2 : Esplanade de la Basilique & Remparts.
		"Carte 2", "Terrasse de la Basilique & Remparts", "76 × 60 cases · Parvis large",
		'<svg viewBox="0 0 100 100" preserveAspectRatio="none" style="position:absolute;inset:0;width:100%;height:100%">'
		'<rect x="0" y="42" width="76" height="18" fill="#4f4857" opacity="0.88"/>'
		'<rect x="78" y="8" width="14" height="84" fill="#686170" opacity="0.90"/>'
		'</svg>',
		_bloc_lieu(16, 10, 52, 28, "Basilique de Hautegarde", f"Cloches solennelles {_badge_claude()} · Parvis fleuri")
		+ _bloc_lieu(72, 14, 22, 72, "Remparts Est", f"Chemin de ronde, vent frais, gardes {_badge_claude()}")
		+ _bloc_lieu(16, 65, 50, 22, "Jardin du Cloître", "Haies, fleurs et bancs (zéro zone vide)", VERT),
		_sortie(8, 51, "← Marché & Guilde"),
		_puce_pnj("pnj_seraphin.png", "Séraphin", "Basilique")
		+ _puce_pnj("pnj_kenji.png", "Kenji", "Parvis"),
		"Légende : grande allée de 4 cases vers la Basilique, remparts visitables à l'est.",
	)
	carte3 = _plan_carte(                                                    # Détail Carte 3 : Quartier Bas des Lavoirs.
		"Carte 3", "Quartier Bas (Lavoirs, Ruelles & Canaux)", "84 × 60 cases · Rues 3-4 cases",
		'<svg viewBox="0 0 100 100" preserveAspectRatio="none" style="position:absolute;inset:0;width:100%;height:100%">'
		'<rect x="42" y="0" width="15" height="72" fill="#4f4857" opacity="0.88"/>'
		'<rect x="14" y="42" width="72" height="14" fill="#4f4857" opacity="0.88"/>'
		'<rect x="6" y="74" width="88" height="14" fill="#274c6b" opacity="0.85"/>'
		'</svg>',
		_bloc_lieu(8, 12, 30, 26, "Lavoirs", "Bassins, mousse, linge étendu", BLEU)
		+ _bloc_lieu(62, 12, 30, 26, "Échoppe de la Mèche", "Cachée derrière les ruelles")
		+ _bloc_lieu(8, 60, 34, 24, "Raccourci des Lavoirs", f"Marques à la craie {_badge_claude()}", BADGE_CLAUDE)
		+ _bloc_lieu(60, 60, 32, 24, "Accès Puits aux Rats", f"Torches la nuit {_badge_claude()}", BLEU),
		_sortie(50, 8, "↑ Marché & Guilde") + _sortie(90, 74, "Puits aux Rats →", BLEU),
		_puce_pnj("pnj_nell.png", "Nell") + _puce_pnj("pnj_hana.png", "Hana") + _puce_pnj("pnj_lysa.png", "Lysa (nuit)"),
		"Légende : boucle complète autour des lavoirs, aucune ruelle vide.",
	)
	grille = f'<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(300px,1fr));gap:12px">{carte1}{carte2}{carte3}</div>'
	return _bandeau_assets() + ensemble + grille


# Proposition C : découpage en 3 cartes en anneau (Porte & Marché / Guilde & Basilique / Bas-Quartier).
def _maquette_c() -> str:
	ensemble = _plan_ensemble(                                               # Schéma global de C : 3 cartes reliées en boucle.
		"Découpage C en 3 cartes en anneau (Porte & Marché / Guilde & Basilique / Bas-Quartier)",
		"Les 3 quartiers forment une boucle sans jamais revenir sur ses pas",
		'<svg viewBox="0 0 100 100" preserveAspectRatio="none" style="position:absolute;inset:0;width:100%;height:100%">'
		'<rect x="10" y="34" width="32" height="34" rx="3" fill="rgba(242,204,115,0.14)" stroke="#f2cc73" stroke-width="1"/>'
		'<rect x="54" y="14" width="36" height="30" rx="3" fill="rgba(242,204,115,0.18)" stroke="#dab867" stroke-width="1"/>'
		'<rect x="54" y="56" width="36" height="30" rx="3" fill="rgba(140,200,255,0.14)" stroke="#8cc8ff" stroke-width="1"/>'
		'<line x1="42" y1="42" x2="54" y2="30" stroke="#9ee88c" stroke-width="2"/>'
		'<line x1="42" y1="58" x2="54" y2="70" stroke="#9ee88c" stroke-width="2"/>'
		'<line x1="72" y1="44" x2="72" y2="56" stroke="#9ee88c" stroke-width="2"/>'
		'</svg>',
		'<div style="position:absolute;left:12%;top:41%;font-size:11px;color:#f2cc73"><b>Carte 1 : Porte & Marché</b><br>Grande avenue d\'entrée</div>'
		'<div style="position:absolute;left:56%;top:20%;font-size:11px;color:#f2cc73"><b>Carte 2 : Hauts Quartiers</b><br>Guilde + Basilique</div>'
		'<div style="position:absolute;left:56%;top:62%;font-size:11px;color:#8cc8ff"><b>Carte 3 : Bas-Quartier</b><br>Lavoirs + Puits aux Rats</div>'
		+ _sortie(6, 51, "← Route")
		+ _sortie(48, 35, "↗")
		+ _sortie(48, 65, "↘")
		+ _sortie(72, 50, "↕ Escaliers")
		+ _sortie(92, 74, "Puits →", BLEU),
	)
	carte1 = _plan_carte(                                                    # Détail Carte 1 : Porte Principale & Place du Marché.
		"Carte 1", "Porte de Hautegarde & Place du Marché", "80 × 64 cases · Avenue 4 cases",
		'<svg viewBox="0 0 100 100" preserveAspectRatio="none" style="position:absolute;inset:0;width:100%;height:100%">'
		'<rect x="0" y="42" width="84" height="16" fill="#4f4857" opacity="0.88"/>'
		'<rect x="70" y="14" width="14" height="72" fill="#4f4857" opacity="0.88"/>'
		'</svg>',
		_bloc_lieu(6, 12, 22, 26, "Remparts Ouest", "Herse, tours de garde et bannières")
		+ _bloc_lieu(34, 14, 32, 24, "Place du Marché", "Étal de Sora, fontaine, arbres")
		+ _bloc_lieu(34, 64, 32, 24, "Entrepôts", f"Caisse à pousser {_badge_claude()}", BADGE_CLAUDE),
		_sortie(8, 50, "← Terres Basses") + _sortie(77, 10, "↑ Guilde & Basilique") + _sortie(77, 90, "↓ Bas-Quartier"),
		_puce_pnj("pnj_sora.png", "Sora", "Marché"),
		"Légende : arrivée spectaculaire par la porte fortifiée puis choix direct vers le Haut ou le Bas.",
	)
	carte2 = _plan_carte(                                                    # Détail Carte 2 : Guilde & Basilique réunies.
		"Carte 2", "Guilde des Arpenteurs & Basilique", "88 × 64 cases · Promenade 4 cases",
		'<svg viewBox="0 0 100 100" preserveAspectRatio="none" style="position:absolute;inset:0;width:100%;height:100%">'
		'<rect x="12" y="42" width="76" height="16" fill="#4f4857" opacity="0.88"/>'
		'<rect x="44" y="58" width="14" height="42" fill="#4f4857" opacity="0.88"/>'
		'</svg>',
		_bloc_lieu(8, 12, 36, 26, "Guilde des Arpenteurs", "Forge d'Ulric, chat Rang-E, hall")
		+ _bloc_lieu(54, 12, 38, 26, "Place de la Basilique", f"Cuivres & cloches {_badge_claude()}")
		+ _bloc_lieu(8, 64, 32, 24, "Promenade Fleurie", "Jardins, statues et lanternes", VERT),
		_sortie(10, 50, "← Marché") + _sortie(51, 92, "↓ Escaliers Bas-Quartier"),
		_puce_pnj("pnj_garance.png", "Garance")
		+ _puce_pnj("pnj_ulric.png", "Ulric")
		+ _puce_pnj("pnj_kaito.png", "Kaito")
		+ _puce_pnj("pnj_riku.png", "Riku")
		+ _puce_pnj("chat_range.png", "Rang-E")
		+ _puce_pnj("pnj_seraphin.png", "Séraphin")
		+ _puce_pnj("pnj_kenji.png", "Kenji"),
		"Légende : les deux grands monuments du Quartier Haut face à face sur une large promenade.",
	)
	carte3 = _plan_carte(                                                    # Détail Carte 3 : Bas-Quartier & Canaux.
		"Carte 3", "Bas-Quartier (Lavoirs, Ruelles & Canaux)", "84 × 62 cases · Rues 3-4 cases",
		'<svg viewBox="0 0 100 100" preserveAspectRatio="none" style="position:absolute;inset:0;width:100%;height:100%">'
		'<rect x="12" y="42" width="76" height="14" fill="#4f4857" opacity="0.88"/>'
		'<rect x="44" y="0" width="14" height="72" fill="#4f4857" opacity="0.88"/>'
		'<rect x="6" y="74" width="88" height="14" fill="#274c6b" opacity="0.85"/>'
		'</svg>',
		_bloc_lieu(8, 12, 32, 26, "Lavoirs & Étendoirs", "Nell, Hana, savon froid", BLEU)
		+ _bloc_lieu(62, 12, 30, 26, "Boutique de la Mèche", "Passage discret si Nell aidée")
		+ _bloc_lieu(8, 60, 34, 24, "Raccourci des Lavoirs", f"Cachette du Passeur {_badge_claude()}", BADGE_CLAUDE)
		+ _bloc_lieu(60, 60, 32, 24, "Puits aux Rats", f"Entrée canaux · Lysa la nuit {_badge_claude()}", BLEU),
		_sortie(10, 49, "← Marché") + _sortie(51, 8, "↑ Basilique") + _sortie(90, 74, "Puits aux Rats →", BLEU),
		_puce_pnj("pnj_nell.png", "Nell") + _puce_pnj("pnj_hana.png", "Hana") + _puce_pnj("pnj_lysa.png", "Lysa (nuit)"),
		"Légende : 2 sorties remontent vers la ville haute, 1 sortie descend vers le Puits aux Rats.",
	)
	grille = f'<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(300px,1fr));gap:12px">{carte1}{carte2}{carte3}</div>'
	return _bandeau_assets() + ensemble + grille


# Renvoie la page « Hautegarde : la grande cité en plusieurs cartes » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	libre = lambda *a: dict(p(*a), libre=True)                               # Affichage pleine largeur comme Valcreux (lisible avec les cartes).
	return [{                                                                # Page unique avec les trois découpages A, B, C mélangeables.
		"id": "hautegarde_plans",                                            # Clé unique demandée pour la page.
		"nom": "Hautegarde : plans des quartiers",                           # Nom court dans l'onglet du site.
		"titre": "Hautegarde : la grande cité en plusieurs cartes",          # Titre principal affiché en haut de la page.
		"intro": (                                                           # Rappel des règles d'Issouf et des repères de la bible.
			"Règles appliquées : grandes villes découpées en 2 ou 3 cartes (quartiers), rues larges (3 à 4 cases), "
			"cartes jamais vides (plantes, arbres, lanternes et décors partout). "
			"Tu peux mélanger A, B et C (par exemple : le Haut en B et le Bas en C). "
			"Les éléments marqués « proposé par Claude » viennent directement de bible/ch1_lieux.md (§2 Hautegarde)."
		),
		"choisir": [                                                         # Les trois propositions A, B, C.
			libre(
				"A",
				"2 cartes : Quartier Haut (Guilde, Marché, Basilique) + Quartier Bas (Lavoirs, Puits aux Rats)",
				"Ce qui est bien : très simple à comprendre (1 seul grand escalier entre le Haut et le Bas). "
				"Ce qui est moins bien : la carte du Quartier Haut rassemble 3 gros lieux d'un coup.",
				_maquette_a(),
			),
			libre(
				"B",
				"3 cartes : Marché & Guilde / Basilique & Remparts / Quartier Bas des Lavoirs",
				"Ce qui est bien : la Basilique a sa grande esplanade solennelle et ses remparts dédiés. "
				"Ce qui est moins bien : le Quartier Bas reste un cul-de-sac relié au seul Marché.",
				_maquette_b(),
			),
			libre(
				"C",
				"3 cartes en anneau : Porte & Marché / Guilde & Basilique / Bas-Quartier",
				"Ce qui est bien : vraie boucle fluide entre les 3 cartes et arrivée forte par la Porte Ouest. "
				"Ce qui est moins bien : il faut traverser une carte pour passer du Marché aux Lavoirs ou à la Basilique.",
				_maquette_c(),
			),
		],
	}]
