# choix_scene_basilique_seraphin_1812.py : maquettes du 18/12 pour « Scène manga : La Place de la Basilique et Séraphin » (propositions A, B, C).

from pathlib import Path                                                     # Gestion des chemins de fichiers.
from PIL import Image                                                        # Découpe, assemblage et redimensionnement des vraies images du jeu.
import fabriquer_choix as f                                                  # Couleurs, palettes LPC et gabarits communs du site des choix.

NOIR = "#120f1a"                                                             # Fond sombre principal des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond sombre semi-transparent pour lire les légendes sur l'image.
CASE = "#1c1726"                                                             # Fond d'une pastille ou d'une vignette de dialogue.
BORD = "#3d3350"                                                             # Bord discret des pastilles secondaires.
BORD_OR = "#dab867"                                                          # Bord doré des encadrés principaux.
OR = "#f2cc73"                                                               # Or vif des titres, de Séraphin et des repères de scène.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
VERT = "#9ee88c"                                                             # Vert des règles d'Issouf (plantes, décor, rues larges).
ROUGE = "#ff7b7b"                                                            # Rouge vif du grésillement du Système ([ERREUR — RÉSONANCE SOURCE DÉTECTÉE]).
CLAUDE = "#8ec5ff"                                                           # Bleu clair pour signaler tout ce qui est « proposé par Claude ».

DOSSIER_IMG = f.IMAGES / "scene_basilique_seraphin"                          # Dossier cible des vraies images préparées pour cette page.


# Assemble une liste de calques LPC (profondeur, chemin, couleurs) en sprite 192x192 net.
def _assembler_lpc(nom_sortie: str, calques: list, rangee: int = 2) -> None:
	toile = Image.new("RGBA", (64, 64), (0, 0, 0, 0))                        # Toile transparente 64x64 au format standard LPC.
	for _, chemin, couleurs in sorted(calques, key=lambda c: c[0]):          # Trie les calques de l'arrière vers l'avant.
		planche = Image.open(chemin).convert("RGBA")                         # Ouvre la planche LPC réelle du projet.
		vignette = planche.crop((0, rangee * 64, 64, (rangee + 1) * 64))     # Découpe la pose demandée (2 = face, 0 = dos).
		vignette = f._recolorer_vignette(vignette, couleurs)                 # Applique les palettes officielles du jeu.
		toile.alpha_composite(vignette)                                      # Superpose le calque sur la toile.
	sprite = toile.resize((192, 192), Image.NEAREST)                         # Agrandit x3 en pixel art net sans flou.
	sprite.save(DOSSIER_IMG / nom_sortie)                                    # Enregistre le PNG dans images/scene_basilique_seraphin/.


# Découpe une zone sûre dans une planche LPC réelle et l'enregistre en pixel art net.
def _decoupe_lpc(source: Path, boite: tuple, sortie: str, taille: tuple) -> None:
	img = Image.open(source).convert("RGBA")                                 # Ouvre la planche source avec transparence.
	x0, y0, x1, y1 = boite                                                   # Coordonnées demandées dans la planche.
	zone = img.crop((min(x0, img.width - 1), min(y0, img.height - 1),        # Borne la découpe aux dimensions réelles du fichier.
		min(x1, img.width), min(y1, img.height)))
	zone.resize(taille, Image.NEAREST).save(DOSSIER_IMG / sortie)            # Redimensionne sans flou et sauvegarde en PNG.


# Prépare toutes les vraies images du jeu dans outils/choix_site/images/scene_basilique_seraphin/.
def images() -> None:
	DOSSIER_IMG.mkdir(parents=True, exist_ok=True)                           # Crée le dossier de sortie s'il n'existe pas encore.

	fond = Image.open(f.RACINE / "captures" / "plan_jour_valcreux.png").convert("RGB")   # Vraie capture du moteur du jeu.
	fond.resize((960, 540), Image.NEAREST).save(DOSSIER_IMG / "fond_place.webp", quality=85)   # Fond 960x540 léger pour la place.

	_decoupe_lpc(                                                            # Façade blanche de la Basilique (vraie planche château LPC).
		f.LPC / "ville" / "chateau_zabin" / "Castle2_5.png",
		(0, 0, 192, 160), "basilique_facade.png", (320, 266),
	)
	_decoupe_lpc(                                                            # Pavés clairs du grand parvis (vraie planche ville LPC).
		f.LPC / "ville" / "paves_objets_ville" / "PathAndObjects_0.png",
		(0, 0, 128, 128), "paves_place.png", (192, 192),
	)
	_decoupe_lpc(                                                            # Fleurs colorées pour garnir la place (règle : jamais vide).
		f.LPC / "decors" / "fleurs" / "fleurs_couleurs.png",
		(0, 0, 128, 96), "fleurs.png", (128, 96),
	)
	_decoupe_lpc(                                                            # Bannières et décors de quartier (règle : décor partout).
		f.LPC / "ville" / "decorations_village" / "decorations-medieval.png",
		(0, 0, 128, 128), "decors_ville.png", (128, 128),
	)

	for dossier, nom_sortie, rangee in [
		(f.LPC / "personnages" / "pnj" / "jin" / "standard" / "walk", "heros_face.png", 2),   # Héros de face.
		(f.LPC / "personnages" / "pnj" / "jin" / "standard" / "walk", "heros_dos.png", 0),    # Héros de dos face à Séraphin.
		(f.LPC / "personnages" / "pnj" / "lysa" / "standard" / "walk", "lysa.png", 2),        # Lysa Corvain.
		(f.LPC / "personnages" / "pnj" / "gaspard" / "standard" / "walk", "crieur.png", 2),   # Crieur public.
	]:
		if list(dossier.glob("*.png")):                                     # Évite IndexError si le dossier est absent ou vide.
			f.sprite_dossier(dossier, DOSSIER_IMG / nom_sortie, rangee=rangee, taille=192)

	_assembler_lpc("seraphin.png", [                                         # Séraphin : grand Hiérophante de l'Aube (robe blanche et cape or).
		f._c("shadow/adult", 0),                                             # Ombre au sol.
		f._c("cape/solid/bg", 5, {"tissu": "Jaune"}),                        # Cape dorée arrière.
		f._c("body/bodies/male", 10, {"peau": "Claire"}),                    # Corps masculin clair.
		f._c("legs/skirts/plain/male", 20, {"tissu": "Blanc"}),              # Longue robe blanche de Hiérophante.
		f._c("feet/shoes/basic/male", 15, {"tissu": "Beige"}),               # Chaussures claires.
		f._c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Blanc"}),   # Tunique blanche solennelle.
		f._c("cape/solid/fg", 85, {"tissu": "Jaune"}),                        # Rabat doré de la cape.
		f._c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Dorés"}),      # Visage solennel aux yeux dorés.
		f._c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Dorés"}),    # Expression calme.
		f._c("eyes/eyebrows/thin/adult", 106, {"cheveux": "Blancs"}),         # Sourcils fins blancs.
		f._c("hair/long_straight/adult", 120, {"cheveux": "Blancs"}),         # Longs cheveux blancs.
	])
	_assembler_lpc("kael.png", [                                             # Kael Dorran : rival paniqué dans la foule.
		f._c("shadow/adult", 0),                                             # Ombre au sol.
		f._c("cape/solid/bg", 5, {"tissu": "Marine"}),                       # Cape bleu marine arrière.
		f._c("body/bodies/male", 10, {"peau": "Claire"}),                    # Corps masculin clair.
		f._c("legs/pants2/male", 20, {"tissu": "Charbon"}),                  # Pantalon sombre.
		f._c("feet/boots/rimmed/male", 25, {"tissu": "Noir"}),               # Bottes noires.
		f._c("torso/clothes/longsleeve/longsleeve2/male", 35, {"tissu": "Marine"}),   # Tunique bleu marine.
		f._c("torso/armour/leather/male", 60),                               # Plastron de cuir.
		f._c("cape/solid/fg", 85, {"tissu": "Marine"}),                       # Rabat avant de la cape.
		f._c("head/heads/human/male", 100, {"peau": "Claire", "yeux": "Bleus"}),      # Visage.
		f._c("head/faces/male/neutral", 101, {"peau": "Claire", "yeux": "Bleus"}),    # Expression.
		f._c("eyes/eyebrows/thick/adult", 106, {"cheveux": "Blonds"}),        # Sourcils blonds.
		f._c("hair/swoop/adult", 120, {"cheveux": "Blonds"}),                 # Cheveux blonds balayés.
	])


# Renvoie un petit badge signalant les éléments marqués « proposé par Claude » dans la bible.
def _badge_claude(label: str = "Proposé par Claude") -> str:
	return (                                                                 # Pastille bleu clair bien visible dans les maquettes.
		f'<span style="display:inline-block;padding:1px 6px;border-radius:4px;'
		f'background:rgba(142,197,255,0.16);border:1px solid {CLAUDE};'
		f'color:{CLAUDE};font-size:10px;font-weight:700">{label}</span>'
	)


# Renvoie le bandeau supérieur d'une maquette 960 x 540.
def _bandeau(titre: str, sous_titre: str) -> str:
	return (                                                                 # Bandeau en haut de l'écran pour situer la scène et les règles.
		f'<div style="position:absolute;left:14px;right:14px;top:10px;'
		f'padding:6px 12px;background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;gap:10px">'
		f'<b style="font-size:14px;color:{OR}">{titre}</b>'
		f'<span style="font-size:11px;color:{TEXTE_PALE}">{sous_titre}</span></div>'
	)


# Renvoie la barre du bas résumant les règles d'Issouf appliquées à la scène.
def _barre_regles() -> str:
	regles = (                                                               # Les 4 repères demandés par Issouf et la bible.
		(VERT, "Quartiers (Haute-Garde)", "Grande ville en 2-3 cartes · Quartier Basilique"),
		(VERT, "Rues larges", "Parvis dégagé + ruelles larges pour la foule"),
		(VERT, "Jamais vide", "Fleurs, jardinières, bannières et pavés partout"),
		(CLAUDE, "Proposé par Claude", "Plan, gestes et dialogues de la Scène 7"),
	)
	puces = "".join(                                                         # Construit une puce par règle.
		f'<div style="flex:1;background:{CASE};border:1px solid {BORD};border-radius:5px;padding:4px 7px">'
		f'<div style="font-size:10px;font-weight:700;color:{coul}">{titre}</div>'
		f'<div style="font-size:10px;color:{TEXTE_PALE}">{info}</div></div>'
		for coul, titre, info in regles
	)
	return f'<div style="position:absolute;left:14px;right:14px;bottom:10px;display:flex;gap:7px">{puces}</div>'


# Renvoie une image réelle du dossier images/scene_basilique_seraphin/ en pixel art net.
def _sprite(nom: str, x: int, y: int, taille: int, extra: str = "") -> str:
	return (                                                                 # Pose un vrai sprite LPC ou décor à la position (x, y).
		f'<img src="images/scene_basilique_seraphin/{nom}" alt="" '
		f'style="position:absolute;left:{x}px;top:{y}px;width:{taille}px;height:{taille}px;'
		f'image-rendering:pixelated;{extra}">'
	)


# Renvoie le bloc rouge du spasme du Système avec les 2 choix du joueur.
def _bloc_systeme(x: int, y: int, largeur: int) -> str:
	return (                                                                 # Fenêtre parchemin brouillée en rouge vif lors du spasme.
		f'<div style="position:absolute;left:{x}px;top:{y}px;width:{largeur}px;'
		f'padding:6px 9px;background:rgba(36,10,16,0.94);border:2px solid {ROUGE};border-radius:6px;'
		f'box-shadow:0 0 12px rgba(255,100,100,0.45);line-height:1.25">'
		f'<div style="font-size:10px;font-weight:700;color:{ROUGE}">[⚡] SYSTÈME · BOURDONNEMENT SOURD</div>'
		f'<div style="font-size:11px;font-weight:700;color:#ffb4b4;margin:2px 0">[ERREUR — RÉSONANCE SOURCE DÉTECTÉE]</div>'
		f'<div style="font-size:10px;color:{TEXTE}">1. Soutenir le regard · 2. Baisser la tête</div></div>'
	)


# Assemble la toile de fond réelle de la place de la Basilique (pavés, fleurs, façade).
def _decor_place(opacite_fond: float = 0.28) -> str:
	return (                                                                 # Superpose la capture du moteur et les vrais décors LPC.
		f'<img src="images/scene_basilique_seraphin/fond_place.webp" alt="" '
		f'style="position:absolute;inset:0;width:960px;height:540px;object-fit:cover;'
		f'image-rendering:pixelated;opacity:{opacite_fond}">'
		+ _sprite("paves_place.png", 384, 180, 192, "opacity:0.42;")         # Pavés clairs du parvis central.
		+ _sprite("fleurs.png", 20, 360, 88, "opacity:0.85;")                # Fleurs en bas à gauche (carte jamais vide).
		+ _sprite("fleurs.png", 850, 360, 88, "opacity:0.85;")               # Fleurs en bas à droite (carte jamais vide).
		+ _sprite("decors_ville.png", 110, 62, 74, "opacity:0.75;")          # Bannières et décor de rue large à gauche.
		+ _sprite("decors_ville.png", 776, 62, 74, "opacity:0.75;")          # Bannières et décor de rue large à droite.
	)


# Dessine la proposition A : planche manga en 3 cases fidèle au plan de la bible.
def _maquette_a() -> str:
	cases = (                                                                # Trois cases côte à côte racontant toute la Scène 7.
		# --- Case 1 : Parvis blanc, lumière dorée écrasante et silence ---
		f'<div style="position:absolute;left:18px;top:58px;width:296px;height:408px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;overflow:hidden">'
		f'<div style="height:220px;position:relative;'
		f'background:radial-gradient(circle at 50% 25%, rgba(255,220,120,0.45) 0%, rgba(24,18,32,0.92) 78%)">'
		+ _sprite("basilique_facade.png", 28, -10, 240, "opacity:0.9;")      # Marches blanches et arches de la Basilique.
		+ _sprite("seraphin.png", 92, 54, 112)                               # Séraphin en haut des marches.
		+ _sprite("crieur.png", 14, 134, 68)                                 # Crieur public en bas à gauche.
		+ f'<div style="position:absolute;right:8px;top:8px;padding:2px 6px;background:{CASE};'
		  f'border:1px solid {OR};border-radius:4px;font-size:10px;color:{OR}">Silence (...)</div>'
		f'</div>'
		f'<div style="padding:8px 10px;font-size:11px;line-height:1.35;color:{TEXTE}">'
		f'<div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:4px">'
		f'<b style="color:{OR}">1. Plongée sur le parvis</b>{_badge_claude("Plan · Claude")}</div>'
		f'<b>Crieur :</b> « Place à Sa Sainteté Séraphin ! »<br>'
		f'<b>Séraphin :</b> « Que la lumière de l\'Aube protège vos foyers des Brèches. »<br>'
		f'<span style="color:{TEXTE_PALE}">Chœurs graves + orgue · Parvis fleuri et rues larges.</span>'
		f'</div></div>'

		# --- Case 2 : Zoom sur les yeux du héros et spasme du Système ---
		+ f'<div style="position:absolute;left:332px;top:58px;width:296px;height:408px;'
		f'background:{FOND};border:2px solid {ROUGE};border-radius:8px;overflow:hidden">'
		f'<div style="height:220px;position:relative;'
		f'background:radial-gradient(circle at 50% 45%, rgba(255,80,80,0.28) 0%, rgba(16,12,24,0.95) 80%)">'
		+ _sprite("heros_face.png", 86, 20, 124)                             # Gros plan sur le héros (main à la poitrine).
		+ _bloc_systeme(12, 134, 272)                                        # Fenêtre rouge du Système + Choix 1 et Choix 2.
		+ f'</div>'
		f'<div style="padding:8px 10px;font-size:11px;line-height:1.35;color:{TEXTE}">'
		f'<div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:4px">'
		f'<b style="color:{ROUGE}">2. Spasme du Système [⚡]</b>{_badge_claude("Gestes · Claude")}</div>'
		f'Le héros porte la main à sa poitrine.<br>'
		f'<b style="color:{OR}">Choix 1 :</b> Soutenir le regard (<i>regard_seraphin</i>)<br>'
		f'<b style="color:{OR}">Choix 2 :</b> Baisser la tête (<i>discret_seraphin</i>)'
		f'</div></div>'

		# --- Case 3 : Panique de Kael et discrétion de Lysa ---
		+ f'<div style="position:absolute;left:646px;top:58px;width:296px;height:408px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;overflow:hidden">'
		f'<div style="height:220px;position:relative;background:rgba(20,16,30,0.92)">'
		+ _sprite("paves_place.png", 52, 70, 192, "opacity:0.35;")           # Sol pavé de la foule.
		+ _sprite("kael.png", 26, 66, 108)                                   # Kael Dorran livide qui recule.
		+ _sprite("lysa.png", 162, 72, 104)                                  # Lysa Corvain discrète près du héros.
		+ f'<div style="position:absolute;left:18px;top:46px;padding:2px 6px;background:{CASE};'
		  f'border:1px solid {CLAUDE};border-radius:4px;font-size:11px;color:{CLAUDE}">[💧] Broche au sol</div>'
		f'</div>'
		f'<div style="padding:8px 10px;font-size:11px;line-height:1.35;color:{TEXTE}">'
		f'<div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:4px">'
		f'<b style="color:{OR}">3. Fuite de Kael & Lysa</b>{_badge_claude("Dialogues · Claude")}</div>'
		f'<b>Kael :</b> « Non... Il est mort ! Ne m\'approche pas, monstre ! »<br>'
		f'<b>Lysa</b> <i>(discrète)</i> : « Tu as pâli d\'un coup. Partons d\'ici. »'
		f'</div></div>'
	)
	bandeau = _bandeau("A · Planche manga en 3 cases (fidèle au plan)", "Scène 7 — Fin d'Acte I · Place de la Basilique")
	return f.ecran(_decor_place(0.24) + bandeau + cases + _barre_regles(), NOIR, voile=False)


# Dessine la proposition B : duel de regards vertical (Séraphin en haut, foule et héros en bas).
def _maquette_b() -> str:
	haut = (                                                                 # Moitié haute : Séraphin monumental dans la lumière dorée.
		f'<div style="position:absolute;left:18px;right:18px;top:56px;height:184px;'
		f'background:radial-gradient(circle at 50% 25%, rgba(255,220,120,0.48) 0%, rgba(20,15,28,0.92) 76%);'
		f'border:2px solid {BORD_OR};border-radius:8px;overflow:hidden">'
		+ _sprite("basilique_facade.png", 336, -24, 248, "opacity:0.88;")    # Grande façade blanche centrée.
		+ _sprite("seraphin.png", 408, 22, 112)                              # Séraphin au centre, dominant la place.
		+ _sprite("crieur.png", 260, 74, 82)                                 # Crieur public sur les marches.
		+ f'<div style="position:absolute;left:14px;top:12px;width:240px;padding:7px 9px;background:{FOND};'
		  f'border:1px solid {BORD_OR};border-radius:6px;font-size:11px;color:{TEXTE};line-height:1.35">'
		  f'<b style="color:{OR}">Séraphin</b> (voix calme) :<br>'
		  f'« Que la lumière de l\'Aube protège vos foyers des Brèches. »<br>'
		  f'<span style="color:{TEXTE_PALE}">Main levée → silence total (...)</span></div>'
		+ f'<div style="position:absolute;right:14px;top:12px;width:230px;padding:7px 9px;background:{FOND};'
		  f'border:1px solid {CLAUDE};border-radius:6px;font-size:11px;color:{TEXTE};line-height:1.35">'
		  f'{_badge_claude("Plan · Claude")}<br>'
		  f'Contre-plongée écrasante depuis les marches blanches.<br>'
		  f'<span style="color:{VERT}">Rues larges + plantes en bordure.</span></div>'
		f'</div>'
	)
	bas = (                                                                  # Moitié basse : le héros de dos face à Séraphin, Kael et Lysa.
		f'<div style="position:absolute;left:18px;right:18px;top:276px;height:190px;'
		f'background:rgba(18,15,26,0.90);border:2px solid {BORD_OR};border-radius:8px;overflow:hidden">'
		+ _sprite("paves_place.png", 360, 12, 192, "opacity:0.35;")          # Pavés de la foule.
		+ _sprite("fleurs.png", 16, 86, 88, "opacity:0.85;")                 # Jardinières fleuries à gauche.
		+ _sprite("fleurs.png", 820, 86, 88, "opacity:0.85;")                # Jardinières fleuries à droite.
		+ _sprite("kael.png", 130, 56, 108)                                  # Kael qui blêmit et fuit à gauche.
		+ _sprite("heros_dos.png", 408, 52, 114)                             # Le héros de dos face à Séraphin.
		+ _sprite("lysa.png", 522, 58, 106)                                  # Lysa pose deux doigts sur son épaule.
		+ f'<div style="position:absolute;left:14px;top:10px;width:240px;padding:6px 8px;background:{CASE};'
		  f'border:1px solid {BORD};border-radius:6px;font-size:11px;color:{TEXTE};line-height:1.3">'
		  f'<b style="color:{CLAUDE}">Kael [💧]</b> : « Il est mort ! Monstre ! »<br>'
		  f'<span style="color:{TEXTE_PALE}">Laisse tomber sa broche et fuit dans les ruelles.</span></div>'
		+ f'<div style="position:absolute;right:14px;top:10px;width:240px;padding:6px 8px;background:{CASE};'
		  f'border:1px solid {BORD};border-radius:6px;font-size:11px;color:{TEXTE};line-height:1.3">'
		  f'<b style="color:{OR}">Lysa Corvain</b> {_badge_claude("Gestes · Claude")}<br>'
		  f'« Tu as pâli d\'un coup. Partons d\'ici. »</div>'
		f'</div>'
	)
	bandeau_sys = (                                                          # Bandeau rouge horizontal coupant l'écran entre haut et bas.
		f'<div style="position:absolute;left:120px;right:120px;top:232px;padding:6px 14px;'
		f'background:rgba(44,10,18,0.97);border:2px solid {ROUGE};border-radius:6px;'
		f'display:flex;justify-content:space-between;align-items:center;z-index:3">'
		f'<b style="font-size:11px;color:{ROUGE}">[⚡] [ERREUR — RÉSONANCE SOURCE DÉTECTÉE]</b>'
		f'<span style="font-size:11px;color:{TEXTE}">Choix 1 : Soutenir · Choix 2 : Baisser la tête</span></div>'
	)
	bandeau = _bandeau("B · Duel de regards vertical (Séraphin haut / Héros bas)", "Orgue coupé par le grésillement rouge")
	return f.ecran(_decor_place(0.28) + bandeau + haut + bas + bandeau_sys + _barre_regles(), NOIR, voile=False)


# Dessine la proposition C : bandeau cinéma en 4 vignettes horizontales rapides.
def _maquette_c() -> str:
	temps = [                                                                # Les 4 temps clés de la scène en bande dessinée.
		("1. Crieur & foule", "crieur.png", "« Place à Sa Sainteté Séraphin ! »", "Place pavée, fleurs et bannières · Rues larges.", BORD_OR, "Plan · Claude"),
		("2. Lumière & silence", "seraphin.png", "« Que l'Aube protège vos foyers. »", "Séraphin lève la main : silence (...) d'un coup.", BORD_OR, "Silence"),
		("3. Spasme [⚡]", "heros_face.png", "[ERREUR — RÉSONANCE SOURCE]", "Main à la poitrine · Choix 1 (regard) / 2 (discret).", ROUGE, "Gestes · Claude"),
		("4. Kael [💧] & Lysa", "kael.png", "« Espèce de monstre ! » · « Partons. »", "Broche au sol, Kael fuit · Lysa touche l'épaule.", BORD_OR, "Dialogues · Claude"),
	]
	vignettes = ""                                                           # Chaîne HTML des 4 colonnes.
	for i, (titre, sprite_nom, replique, detail, bord, badge) in enumerate(temps):
		x = 18 + i * 234                                                     # Calcule la position horizontale régulière.
		vignettes += (                                                       # Construit une vignette 222 x 408.
			f'<div style="position:absolute;left:{x}px;top:58px;width:222px;height:408px;'
			f'background:{FOND};border:2px solid {bord};border-radius:8px;overflow:hidden">'
			f'<div style="height:220px;position:relative;background:rgba(24,18,34,0.92)">'
			+ _sprite("basilique_facade.png", 12, -14, 196, "opacity:0.30;") # Rappel discret de la Basilique derrière chaque temps.
			+ _sprite(sprite_nom, 46, 48, 128)                               # Vrai sprite centré dans la vignette.
			+ f'<div style="position:absolute;left:8px;top:8px">{_badge_claude(badge)}</div>'
			f'</div>'
			f'<div style="padding:8px 9px;font-size:11px;line-height:1.35;color:{TEXTE}">'
			f'<div style="font-size:12px;font-weight:700;color:{OR};margin-bottom:4px">{titre}</div>'
			f'<div style="font-weight:700;margin-bottom:4px">{replique}</div>'
			f'<div style="color:{TEXTE_PALE}">{detail}</div></div></div>'
		)
	bandeau = _bandeau("C · Bandeau cinéma en 4 temps (rythme rapide)", "Chaque moment clé isolé en une vignette lisible")
	return f.ecran(_decor_place(0.22) + bandeau + vignettes + _barre_regles(), NOIR, voile=False)


# Enveloppe une scène 960 x 540 dans le cadre responsive du site des choix.
def _cadre(ecran: str) -> str:
	return f'<div class="cadre"><div class="echelle">{ecran}</div></div>'   # Réduit l'écran 960 x 540 à la largeur du site.


# Renvoie la page « Scène manga : La Place de la Basilique et Séraphin » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les 3 propositions A, B, C mélangeables.
		"id": "scene_basilique_seraphin",                                    # Clé unique demandée pour la page.
		"nom": "Scène manga : La Place de la Basilique et Séraphin",         # Nom affiché dans le menu du site.
		"titre": "Scène manga : La Place de la Basilique et Séraphin",       # Grand titre affiché en haut de la page.
		"intro": (                                                           # Résumé fidèle de la Scène 7 et rappel des règles d'Issouf.
			"Bible (ch1_scenes_dialogues.md, Scène 7 — Fin d'Acte I) : confrontation face à Séraphin sur le "
			"parvis de la Basilique. Ce qui est marqué « Proposé par Claude » (plan, gestes, dialogues) est "
			"signalé en bleu pour être validé ou modifié. Règles d'Issouf respectées : Haute-Garde en 2-3 "
			"quartiers, rues larges pour la foule, places jamais vides (plantes et décor partout). "
			"Les 3 propositions A, B, C peuvent être mélangées."
		),
		"choisir": [                                                         # Les trois propositions A, B, C.
			p(
				"A",
				"Planche manga en 3 cases (fidèle au plan de la bible)",
				"Ce qui est bien : suit exactement les 3 temps du plan (plongée sur Séraphin, zoom Système, "
				"fuite de Kael et discrétion de Lysa) sans rien cacher. "
				"Ce qui est moins bien : demande de lire 3 cases côte à côte.",
				_cadre(_maquette_a()),
			),
			p(
				"B",
				"Duel de regards vertical (Séraphin en haut, héros en bas)",
				"Ce qui est bien : met la hauteur écrasante de Séraphin au centre, avec le bandeau rouge du "
				"Système qui coupe l'écran au moment du spasme. "
				"Ce qui est moins bien : le héros est vu de dos (on voit moins l'émote sur son visage).",
				_cadre(_maquette_b()),
			),
			p(
				"C",
				"Bandeau cinéma en 4 temps (rythme rapide & émotes)",
				"Ce qui est bien : isole chaque réplique et chaque émote ([⚡] puis [💧]) dans un rythme "
				"nerveux très facile à suivre. "
				"Ce qui est moins bien : moins de place pour montrer la foule autour.",
				_cadre(_maquette_c()),
			),
		],
	}]
