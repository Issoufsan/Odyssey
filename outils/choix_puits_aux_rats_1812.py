# choix_puits_aux_rats_1812.py : maquettes du 18/12 pour « Le Puits aux Rats » (propositions A, B, C mélangeables).

from pathlib import Path                                                     # Gestion des chemins de fichiers.
from PIL import Image                                                        # Découpe et redimensionnement des vraies images du jeu.
import fabriquer_choix as f                                                  # Couleurs, chemins et gabarits communs du site des choix.

NOIR = "#120f1a"                                                             # Fond sombre principal des cartes et des cadres.
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond semi-transparent pour garder les textes lisibles.
CASE = "#1c1726"                                                             # Fond d'une case ou d'une pastille de légende.
BORD = "#3d3350"                                                             # Bordure discrète des blocs.
BORD_OR = "#dab867"                                                          # Bordure dorée des cadres principaux.
OR = "#f2cc73"                                                               # Or vif des titres et des repères importants.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
VERT = "#9ee88c"                                                             # Vert pour les sorties, plantes, mousses et raccourcis.
BLEU = "#8cc8ff"                                                             # Bleu pour l'eau noire des canaux et les vannes.
OMBRE = "#c278ff"                                                            # Violet pour la Reine des Rats (Ombre) et les badges Claude.

DOSSIER_IMG = f.IMAGES / "puits_aux_rats"                                    # Dossier cible des vraies vignettes du jeu.


# Cherche le sous-dossier d'animation disponible pour un personnage (idle sinon walk).
def _dossier_perso(dossier_base: Path) -> Path:
	idle = dossier_base / "standard" / "idle"                                # Pose immobile si elle existe.
	return idle if idle.exists() else dossier_base / "standard" / "walk"     # Repli sur la marche si idle est absent.


# Découpe un rectangle sûr dans une planche LPC et le redimensionne en pixel art net.
def _decoupe_lpc(source: Path, boite: tuple, sortie: Path, taille: tuple) -> None:
	img = Image.open(source).convert("RGBA")                                 # Ouvre la planche source avec transparence.
	x0, y0, x1, y1 = boite                                                   # Coordonnées demandées dans la planche.
	zone = img.crop((min(x0, img.width - 1), min(y0, img.height - 1),        # Borne la découpe à la taille réelle du fichier.
		min(x1, img.width), min(y1, img.height)))
	zone.resize(taille, Image.NEAREST).save(sortie)                          # Redimensionne sans flou et enregistre en PNG.


# Génère toutes les vraies vignettes du jeu dans outils/choix_site/images/puits_aux_rats/.
def images() -> None:
	DOSSIER_IMG.mkdir(parents=True, exist_ok=True)                           # Crée le dossier des images s'il n'existe pas.
	f.sprite_dossier(_dossier_perso(f.LPC / "personnages" / "hero1"),        # Vrai sprite du héros vu de face.
		DOSSIER_IMG / "hero.png", rangee=2, taille=96)
	f.sprite_dossier(_dossier_perso(f.LPC / "personnages" / "pnj" / "lysa"), # Vrai sprite de Lysa Corvain (capuche bleu marine).
		DOSSIER_IMG / "lysa.png", rangee=2, taille=96)
	_decoupe_lpc(                                                            # Vrai rat depuis la planche LPC des rats/chats/chiens.
		f.LPC / "monstres" / "rat_chat_chien" / "lpccatratdog_0.png",
		(0, 0, 32, 32), DOSSIER_IMG / "rat.png", (64, 64),
	)
	_decoupe_lpc(                                                            # Vignette agrandie pour figurer la Reine des Rats (boss).
		f.LPC / "monstres" / "rat_chat_chien" / "lpccatratdog_0.png",
		(32, 0, 64, 32), DOSSIER_IMG / "reine_rats.png", (96, 96),
	)
	_decoupe_lpc(                                                            # Vraie planche de briques et dalles de donjon.
		f.LPC / "donjons" / "elements_donjon" / "dungeon10.png",
		(0, 0, 320, 200), DOSSIER_IMG / "donjon_fond.png", (320, 200),
	)
	_decoupe_lpc(                                                            # Vraie torche murale du jeu.
		f.LPC / "donjons" / "torche_animee" / "animated_torch_0.png",
		(0, 0, 32, 64), DOSSIER_IMG / "torche.png", (48, 96),
	)
	_decoupe_lpc(                                                            # Vrai coffre du donjon (coffre de l'Antidote des marais).
		f.LPC / "donjons" / "coffres_cles_grille" / "chest_rounded.png",
		(0, 0, 32, 32), DOSSIER_IMG / "coffre.png", (64, 64),
	)
	_decoupe_lpc(                                                            # Vraie grille d'égout (ouverte par les deux caisses).
		f.LPC / "donjons" / "coffres_cles_grille" / "gate_0.png",
		(0, 0, 64, 64), DOSSIER_IMG / "grille.png", (80, 80),
	)
	_decoupe_lpc(                                                            # Vraies caisses et tonneaux de décor médiéval.
		f.LPC / "ville" / "decorations_village" / "decorations-medieval.png",
		(0, 0, 96, 96), DOSSIER_IMG / "decor_caisse.png", (72, 72),
	)
	_decoupe_lpc(                                                            # Vraie flèche silencieuse tirée par l'arc de Lysa.
		f.LPC / "armes" / "arc" / "fleche.png",
		(0, 0, 64, 64), DOSSIER_IMG / "fleche.png", (64, 64),
	)
	Image.open(f.RACINE / "captures" / "plan_jour_valcreux.png").convert("RGB").resize(  # Vraie capture du moteur du jeu pour fond discret.
		(480, 270), Image.NEAREST).save(DOSSIER_IMG / "capture_moteur.png")


# Renvoie un petit badge HTML « proposé par Claude » conforme à bible/ch1_lieux.md.
def _badge_claude() -> str:
	return (                                                                 # Étiquette violette claire pour tracer tout ajout de Claude.
		f'<span style="display:inline-block;padding:1px 6px;margin-left:5px;'
		f'border-radius:4px;background:rgba(194,120,255,0.16);border:1px solid {OMBRE};'
		f'color:{OMBRE};font-size:10px;font-weight:700;vertical-align:middle">'
		f'proposé par Claude</span>'
	)


# Renvoie une vignette d'élément du jeu (personnage, monstre, objet) avec sa légende courte.
def _puce(fichier: str, nom: str, detail: str = "") -> str:
	sous = f'<div style="font-size:10px;color:{TEXTE_PALE}">{detail}</div>' if detail else ""  # Précision optionnelle sous le nom.
	return (                                                                 # Carte compacte avec vraie image pixel art.
		f'<div style="display:inline-flex;align-items:center;gap:6px;padding:4px 8px 4px 5px;'
		f'background:{CASE};border:1px solid {BORD};border-radius:6px;margin:2px">'
		f'<img src="images/puits_aux_rats/{fichier}" alt="{nom}" '
		f'style="width:32px;height:32px;object-fit:contain;image-rendering:pixelated;border-radius:4px;background:#100d17">'
		f'<div><div style="font-size:11px;font-weight:700;color:{OR}">{nom}</div>{sous}</div></div>'
	)


# Renvoie la barre des vrais sprites et éléments du donjon tirés de la bible (§10).
def _bandeau_assets() -> str:
	puces = (                                                                # Rassemble héros, Lysa, ennemis, énigme et butins.
		_puce("hero.png", "Héros", "Torche en main")
		+ _puce("lysa.png", "Lysa Corvain", f"Binôme {_badge_claude()}")
		+ _puce("fleche.png", "Arc silencieux", f"Détail {_badge_claude()}")
		+ _puce("rat.png", "Rats corrompus", "Ennemis des canaux")
		+ _puce("reine_rats.png", "Reine des Rats", "Boss · Ombre / Lumière")
		+ _puce("decor_caisse.png", "2 caisses & dalles", f"Énigme {_badge_claude()}")
		+ _puce("grille.png", "Grille d'égout", "Raccourci ouvert")
		+ _puce("coffre.png", "Coffre · Antidote", f"Près vanne {_badge_claude()}")
		+ _puce("torche.png", "Torches murales", "Briques humides")
	)
	return (                                                                 # Encadré haut affichant les vrais sprites du jeu.
		f'<div style="background:{FOND};border:1px solid {BORD_OR};border-radius:10px;padding:8px 10px;margin-bottom:10px">'
		f'<div style="font-size:12px;font-weight:700;color:{OR};margin-bottom:4px">'
		f'Vrais éléments du jeu · bible/ch1_lieux.md §10 (sous le Bas-Quartier de Hautegarde)</div>'
		f'<div style="display:flex;flex-wrap:wrap;align-items:center">{puces}</div></div>'
	)


# Renvoie un bloc représentant une zone, un secret ou un obstacle posé sur le plan.
def _bloc(x: int, y: int, w: int, h: int, titre: str, detail: str, couleur: str = OR) -> str:
	return (                                                                 # Zone lisible avec bordure colorée et description courte.
		f'<div style="position:absolute;left:{x}%;top:{y}%;width:{w}%;height:{h}%;'
		f'background:rgba(24,19,34,0.92);border:2px solid {couleur};border-radius:6px;'
		f'padding:5px 7px;box-sizing:border-box;overflow:hidden">'
		f'<div style="font-size:11px;font-weight:700;color:{couleur};line-height:1.15">{titre}</div>'
		f'<div style="font-size:10px;color:{TEXTE};margin-top:2px;line-height:1.2">{detail}</div></div>'
	)


# Renvoie une étiquette de passage ou de sortie (vers Hautegarde, raccourci, salle du boss).
def _sortie(x: int, y: int, libelle: str, couleur: str = VERT) -> str:
	return (                                                                 # Pastille de liaison posée sur les bords ou les ponts.
		f'<div style="position:absolute;left:{x}%;top:{y}%;transform:translate(-50%,-50%);'
		f'padding:2px 7px;background:{NOIR};border:1.5px solid {couleur};border-radius:99px;'
		f'font-size:10px;font-weight:700;color:{couleur};white-space:nowrap;z-index:3">{libelle}</div>'
	)


# Dessine le plan d'ensemble du donjon (liaison Bas-Quartier de Hautegarde -> Canaux -> Reine des Rats).
def _plan_donjon(titre: str, sous_titre: str, svg_canaux: str, blocs: str, sorties: str, legende: str) -> str:
	return (                                                                 # Carte principale 100 % lisible avec vrai fond donjon en transparence.
		f'<div style="background:{CASE};border:2px solid {BORD_OR};border-radius:10px;padding:10px;margin-bottom:10px">'
		f'<div style="display:flex;justify-content:space-between;align-items:center;gap:8px;margin-bottom:6px;flex-wrap:wrap">'
		f'<b style="font-size:14px;color:{OR}">{titre}</b>'
		f'<span style="font-size:11px;color:{VERT}">{sous_titre}</span></div>'
		f'<div style="position:relative;height:270px;background:#10141c;border:2px solid #4a405e;'
		f'border-radius:8px;overflow:hidden;margin-bottom:8px">'
		f'<img src="images/puits_aux_rats/donjon_fond.png" alt="" '
		f'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;opacity:0.22;image-rendering:pixelated">'
		f'<img src="images/puits_aux_rats/capture_moteur.png" alt="" '
		f'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;opacity:0.08;image-rendering:pixelated">'
		f'{svg_canaux}{blocs}{sorties}</div>'
		f'<div style="font-size:11px;color:{TEXTE_PALE};border-top:1px solid {BORD};padding-top:6px">{legende}</div>'
		f'</div>'
	)


# Dessine la fiche dédiée à la Salle de la Reine des Rats et aux ambiances/règles de la bible.
def _fiche_salle_reine(disposition: str, tactique: str) -> str:
	return (                                                                 # Encadré bas résumant l'arène du boss, le son et les règles d'Issouf.
		f'<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:10px">'
		f'<div style="background:{CASE};border:1px solid {OMBRE};border-radius:8px;padding:9px">'
		f'<div style="font-size:12px;font-weight:700;color:{OMBRE};margin-bottom:4px">'
		f'Salle de la Reine des Rats (Ombre · faible à la Lumière)</div>'
		f'<div style="font-size:11px;color:{TEXTE};line-height:1.35">{disposition}<br>{tactique}</div>'
		f'<div style="font-size:10px;color:{OR};margin-top:5px">'
		f'Butin : Arc de brume des canaux · Écaille d\'ombre des canaux</div></div>'
		f'<div style="background:{CASE};border:1px solid {BORD};border-radius:8px;padding:9px">'
		f'<div style="font-size:12px;font-weight:700;color:{OR};margin-bottom:4px">'
		f'Ambiance, son & règles d\'Issouf</div>'
		f'<div style="font-size:11px;color:{TEXTE};line-height:1.35">'
		f'<b>Sons</b> {_badge_claude()} : basse tendue, clapotis d\'eau sale, grattements dans le noir.<br>'
		f'<b>Jour/Nuit & Pluie</b> : toujours sombre (torches) ; l\'eau monte s\'il pleut en ville.<br>'
		f'<b>Jamais vide</b> : mousses, flaques, tuyaux, tonneaux, caisses et passerelles larges (3-4 cases).</div></div></div>'
	)


# Dessine la proposition A : 2 zones en boucle (Canaux + Salle de la Reine) avec raccourci par la grille.
def _maquette_a() -> str:
	svg = (                                                                  # Canaux sombres (bleu) et quais/passerelles larges (gris pierre).
		'<svg viewBox="0 0 100 100" preserveAspectRatio="none" style="position:absolute;inset:0;width:100%;height:100%">'
		'<rect x="4" y="16" width="52" height="70" fill="#182a3a" opacity="0.82"/>'
		'<rect x="8" y="22" width="44" height="16" fill="#4f4857" opacity="0.92"/>'
		'<rect x="8" y="60" width="44" height="16" fill="#4f4857" opacity="0.92"/>'
		'<rect x="14" y="34" width="12" height="32" fill="#5e5668" opacity="0.92"/>'
		'<rect x="40" y="34" width="12" height="32" fill="#5e5668" opacity="0.92"/>'
		'<rect x="60" y="16" width="36" height="70" rx="8" fill="#231c2e" stroke="#c278ff" stroke-width="0.9"/>'
		'<rect x="50" y="44" width="14" height="12" fill="#6b6175"/>'
		'</svg>'
	)
	blocs = (                                                                # Zones clés placées sur le plan A.
		_bloc(7, 10, 24, 24, "Entrée · Hautegarde", "Descente depuis le Bas-Quartier · Torches", VERT)
		+ _bloc(7, 64, 25, 24, "Vanne & Coffre", f"Antidote des marais {_badge_claude()}", BLEU)
		+ _bloc(35, 64, 22, 24, "2 Caisses / Dalles", f"Énigme {_badge_claude()} · Ouvre la grille", OMBRE)
		+ _bloc(63, 24, 30, 52, "Salle de la Reine", "Bassin noir + 4 torches · Combat avec Lysa", OMBRE)
	)
	sorties = (                                                              # Liaisons entre Hautegarde, la grille et le boss.
		_sortie(14, 6, "↑ Bas-Quartier", VERT)
		+ _sortie(56, 50, "Grille / Raccourci →", OR)
	)
	plan = _plan_donjon(
		"A · Boucle des canaux & raccourci central (2 cartes)",
		"Passerelles 3-4 cases · Canaux jamais vides",
		svg, blocs, sorties,
		"Légende : on fait le tour du canal pour pousser les 2 caisses sur les dalles, puis la grille centrale ouvre un raccourci direct.",
	)
	reine = _fiche_salle_reine(
		"Grande salle rectangulaire à droite : îlot central sec (6×6 cases) entouré d'eau noire et de 4 torches.",
		"Lysa tire depuis l'entrée du quai pendant que le héros attire la Reine sous la lumière des torches.",
	)
	return _bandeau_assets() + plan + reine


# Dessine la proposition B : descente linéaire en 3 bassins progressifs.
def _maquette_b() -> str:
	svg = (                                                                  # Trois salles enchaînées d'ouest en est reliées par de larges ponts.
		'<svg viewBox="0 0 100 100" preserveAspectRatio="none" style="position:absolute;inset:0;width:100%;height:100%">'
		'<rect x="4" y="18" width="26" height="64" rx="4" fill="#2a2736" stroke="#8cc8ff" stroke-width="0.7"/>'
		'<rect x="36" y="14" width="28" height="72" rx="4" fill="#182a3a" stroke="#dab867" stroke-width="0.7"/>'
		'<rect x="40" y="38" width="20" height="24" fill="#4f4857"/>'
		'<rect x="70" y="16" width="26" height="68" rx="10" fill="#231c2e" stroke="#c278ff" stroke-width="0.9"/>'
		'<rect x="29" y="44" width="8" height="12" fill="#6b6175"/>'
		'<rect x="63" y="44" width="8" height="12" fill="#6b6175"/>'
		'</svg>'
	)
	blocs = (                                                                # Trois étapes claires du donjon B.
		_bloc(6, 22, 22, 54, "1 · Sas & Écluse", f"Binôme Lysa {_badge_claude()} · Rats corrompus", VERT)
		+ _bloc(38, 17, 24, 26, "2 · Vanne & Coffre", f"Antidote des marais {_badge_claude()}", BLEU)
		+ _bloc(38, 57, 24, 26, "2 · 2 Caisses", f"Énigme {_badge_claude()} + grille d'égout", OMBRE)
		+ _bloc(72, 22, 22, 54, "3 · Reine des Rats", "Salle circulaire · Boss Ombre", OMBRE)
	)
	sorties = (                                                              # Flèches de progression d'ouest en est.
		_sortie(17, 10, "↑ Hautegarde", VERT)
		+ _sortie(33, 50, "→", OR)
		+ _sortie(67, 50, "Grille →", OR)
	)
	plan = _plan_donjon(
		"B · Descente linéaire en 3 bassins (3 cartes reliées)",
		"Progression guidée · Passerelles larges 4 cases",
		svg, blocs, sorties,
		"Légende : 1) Sas d'entrée pour apprendre le binôme avec Lysa, 2) Bassin central (vanne + énigme), 3) Antre circulaire du boss.",
	)
	reine = _fiche_salle_reine(
		"Arène circulaire (diamètre 14 cases) avec deux braseros allumés et des mousses glissantes sur les bords.",
		"La Reine surgit du bassin nord ; les rats corrompus arrivent par deux petits conduits latéraux.",
	)
	return _bandeau_assets() + plan + reine


# Dessine la proposition C : carrefour inondable à 3 bras autour d'un quai central.
def _maquette_c() -> str:
	svg = (                                                                  # Quai central en croix desservant l'aile ouest, l'aile est et le trône nord.
		'<svg viewBox="0 0 100 100" preserveAspectRatio="none" style="position:absolute;inset:0;width:100%;height:100%">'
		'<rect x="6" y="14" width="88" height="74" fill="#152433" opacity="0.86"/>'
		'<rect x="42" y="34" width="16" height="48" fill="#5b5266"/>'
		'<rect x="14" y="50" width="72" height="16" fill="#5b5266"/>'
		'<rect x="34" y="12" width="32" height="26" rx="6" fill="#231c2e" stroke="#c278ff" stroke-width="0.9"/>'
		'</svg>'
	)
	blocs = (                                                                # Trois bras distincts autour du carrefour central.
		_bloc(8, 34, 24, 34, "Bras Ouest · Vanne", f"Coffre Antidote {_badge_claude()} · Eau haute si pluie", BLEU)
		+ _bloc(68, 34, 24, 34, "Bras Est · Énigme", f"2 caisses sur dalles {_badge_claude()} · Grille", OMBRE)
		+ _bloc(35, 13, 30, 24, "Nord · Reine des Rats", "Salle du trône · Combat final", OMBRE)
		+ _bloc(38, 66, 24, 20, "Quai Central", "4 cases de large · Torches & tonneaux", OR)
	)
	sorties = (                                                              # Entrée sud depuis Hautegarde et accès nord au boss.
		_sortie(50, 91, "↓ Entrée Bas-Quartier (Hautegarde)", VERT)
		+ _sortie(50, 39, "↑ Grille vers la Reine", OR)
	)
	plan = _plan_donjon(
		"C · Carrefour inondable à 3 bras (1 grande carte + salle du boss)",
		"Choix libre gauche/droite · Décors partout",
		svg, blocs, sorties,
		"Légende : depuis le quai central, le joueur choisit la vanne (ouest) ou l'énigme des caisses (est) avant d'ouvrir la grille nord.",
	)
	reine = _fiche_salle_reine(
		"Salle du trône au nord du carrefour, surélevée de 2 marches au-dessus du canal qui monte quand il pleut.",
		"Lysa couvre depuis la passerelle sud pendant que le héros contourne les flaques et frappe à la Lumière.",
	)
	return _bandeau_assets() + plan + reine


# Renvoie la page « Le Puits aux Rats » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	libre = lambda *a: dict(p(*a), libre=True)                               # Affichage pleine largeur lisible sur le modèle de valcreux_plan.
	return [{                                                                # Page unique avec les trois plans A, B, C mélangeables.
		"id": "puits_aux_rats",                                              # Clé unique demandée pour la page.
		"nom": "Le Puits aux Rats",                                          # Nom court dans le menu du site.
		"titre": "10. Le Puits aux Rats (canaux sous Hautegarde)",           # Grand titre affiché en haut de la page.
		"intro": (                                                           # Rappel des règles d'Issouf, de la bible et du mélange A/B/C.
			"Donjon sous le Bas-Quartier de Hautegarde (bible/ch1_lieux.md §10) : premier vrai binôme avec Lysa Corvain "
			"(proposé par Claude), énigme des 2 caisses et coffre près de la vanne (proposés par Claude), boss Reine des Rats "
			"(Ombre, faible à la Lumière). Règles d'Issouf appliquées : passerelles larges (3-4 cases), canaux jamais vides "
			"(torches, briques, mousses, caisses, grilles), relié aux quartiers de Hautegarde. "
			"Tu peux mélanger A, B et C (ex. : carrefour C + salle du boss B)."
		),
		"choisir": [                                                         # Les trois propositions A, B, C avec légende courte.
			libre(
				"A",
				"Boucle des canaux & raccourci central (2 cartes)",
				"Ce qui est bien : boucle très fluide, la grille centrale donne un vrai raccourci satisfaisant. "
				"Ce qui est moins bien : moins de séparation avant d'arriver chez la Reine des Rats.",
				_maquette_a(),
			),
			libre(
				"B",
				"Descente linéaire en 3 bassins progressifs (3 cartes)",
				"Ce qui est bien : rythme clair en 3 temps (sas avec Lysa, énigme/vanne, arène du boss). "
				"Ce qui est moins bien : trajet plus linéaire avec peu de choix de chemin.",
				_maquette_b(),
			),
			libre(
				"C",
				"Carrefour inondable à 3 bras (quai central + salle du boss)",
				"Ce qui est bien : le joueur choisit l'ordre (vanne ou caisses) et sent l'eau monter s'il pleut en ville. "
				"Ce qui est moins bien : demande une bonne visibilité des torches pour ne pas se perdre au centre.",
				_maquette_c(),
			),
		],
	}]
