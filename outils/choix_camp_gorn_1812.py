# choix_camp_gorn_1812.py : maquettes du 18/12 pour « Le Camp de Gorn » (propositions A, B, C).

from PIL import Image                                                        # Découpe et redimensionne les vraies images du jeu.
import fabriquer_choix as f                                                  # Couleurs, sprites et gabarits communs du site des choix.

NOIR = "#120f1a"                                                             # Fond opaque des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond sombre semi-transparent pour lire les légendes.
BORD_OR = "#dab867"                                                          # Bord doré des encadrés principaux.
OR = "#f2cc73"                                                               # Or vif des titres et des repères du camp.
CASE = "#1c1726"                                                             # Fond d'une pastille de légende.
BORD = "#3d3350"                                                             # Bord discret d'une pastille.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des précisions.
VERT = "#9ee88c"                                                             # Vert des plantes, fourrés et chemins d'infiltration.
ROUGE = "#ff9b85"                                                            # Rouge doux des ennemis, pièges et alertes.
CLAUDE = "#8ec5ff"                                                           # Bleu clair pour signaler tout ce qui est « proposé par Claude ».
DOSSIER = f.IMAGES / "camp_gorn"                                             # Dossier des images préparées pour cette page.


# Prépare toutes les vraies images du jeu (plans, vues en jeu, sprites LPC et décors) dans images/camp_gorn/.
def images() -> None:
	DOSSIER.mkdir(parents=True, exist_ok=True)                               # Crée le dossier cible s'il n'existe pas encore.
	lisiere_jour = f.RACINE / "captures" / "plan_jour_lisiere.png"           # Capture réelle de lisière boisée de jour.
	lisiere_nuit = f.RACINE / "captures" / "plan_nuit_lisiere.png"           # Capture réelle de lisière boisée de nuit.
	colline_route = f.RACINE / "captures" / "plan_jour_provisoire_route.png" # Capture réelle de route dans les collines.
	plans = (                                                                # Trois fonds de cartes convertis en WebP légers.
		(lisiere_jour, "camp_plan_A.webp"),
		(lisiere_nuit, "camp_plan_B.webp"),
		(colline_route, "camp_plan_C.webp"),
	)
	for src, nom in plans:                                                   # Enregistre chaque plan à la largeur d'affichage du site.
		Image.open(src).convert("RGB").resize((1240, 700), Image.LANCZOS).save(DOSSIER / nom, quality=85)
	vues = (                                                                 # Recadrages façon « écran de jeu » (960 x 540).
		(lisiere_jour, "camp_vue_A.webp", 0.52, 0.48),
		(lisiere_nuit, "camp_vue_B.webp", 0.50, 0.52),
		(colline_route, "camp_vue_C.webp", 0.48, 0.50),
	)
	for src, nom, cx, cy in vues:                                            # Découpe une fenêtre 640x360 centrée sur la zone utile.
		img = Image.open(src).convert("RGB")                                 # Ouvre la capture source du jeu.
		cw, ch = min(640, img.width), min(360, img.height)                   # Borne la découpe aux dimensions réelles de l'image.
		x0 = max(0, min(img.width - cw, int(img.width * cx) - cw // 2))      # Calcule le bord gauche sans dépasser.
		y0 = max(0, min(img.height - ch, int(img.height * cy) - ch // 2))    # Calcule le bord haut sans dépasser.
		img.crop((x0, y0, x0 + cw, y0 + ch)).resize((960, 540), Image.NEAREST).save(DOSSIER / nom, quality=85)
	f.sprite_dossier(                                                        # Assemble le sprite de Gorn depuis les calques LPC.
		f.LPC / "personnages" / "pnj" / "bram" / "standard" / "walk",
		DOSSIER / "gorn.png",
		rangee=2,
		taille=128,
	)
	f.sprite_dossier(                                                        # Assemble le sprite de Kuroba depuis les calques LPC.
		f.LPC / "personnages" / "pnj" / "willem" / "standard" / "walk",
		DOSSIER / "kuroba.png",
		rangee=2,
		taille=128,
	)
	f.sprite_dossier(                                                        # Assemble le sprite du héros depuis les calques LPC.
		f.LPC / "personnages" / "hero1" / "standard" / "idle",
		DOSSIER / "heros.png",
		rangee=2,
		taille=128,
	)
	gob_planche = Image.open(                                                # Ouvre la planche du gobelin maraudeur/pyromane.
		f.LPC / "monstres" / "gobelin_complet" / "gobelin_casque_epee.png"
	).convert("RGBA")
	gob = gob_planche.crop((0, 65, 65, 130)).resize((128, 128), Image.NEAREST)   # Garde la pose de face et l'agrandit net.
	px = gob.load()                                                          # Accès aux pixels pour effacer le rose parasite.
	for x in range(gob.width):                                               # Parcourt chaque colonne du sprite.
		for y in range(gob.height):                                          # Parcourt chaque ligne du sprite.
			r, g, b, a = px[x, y]                                            # Lit les quatre composantes du pixel.
			if a and r > 200 and b > 200 and g < 80:                         # Nettoie le fond rose vif de la planche source.
				px[x, y] = (0, 0, 0, 0)
	gob.save(DOSSIER / "gobelin.png")                                        # Sauvegarde le gobelin détouré.
	loup_src = Image.open(f.LPC / "monstres" / "loups" / "wolfsheet2_0.png").convert("RGBA")   # Planche des loups attirés la nuit.
	loup_src.crop((0, 0, min(64, loup_src.width), min(64, loup_src.height))).resize((112, 112), Image.NEAREST).save(DOSSIER / "loup.png")
	feu_src = Image.open(f.LPC / "nature" / "feu_de_camp" / "CampFireFinished.png").convert("RGBA")   # Sprite du feu de camp LPC.
	feu_src.crop((0, 0, min(64, feu_src.width), min(64, feu_src.height))).resize((112, 112), Image.NEAREST).save(DOSSIER / "feu.png")
	coffre_src = Image.open(f.LPC / "donjons" / "coffres_cles_grille" / "chest_rounded.png").convert("RGBA")   # Coffre d'armurerie LPC.
	coffre_src.crop((0, 0, min(32, coffre_src.width), min(32, coffre_src.height))).resize((64, 64), Image.NEAREST).save(DOSSIER / "coffre.png")
	plantes = Image.open(f.LPC / "nature" / "fleurs_plantes_champignons" / "plants.png").convert("RGBA")   # Planche de plantes LPC.
	plantes.crop((0, 0, 32, 32)).resize((56, 56), Image.NEAREST).save(DOSSIER / "plante_1.png")   # Touffe d'herbe pour garnir les bords.
	plantes.crop((32, 0, 64, 32)).resize((56, 56), Image.NEAREST).save(DOSSIER / "plante_2.png")  # Fougère pour cacher le chemin discret.
	rocher = Image.open(f.LPC / "nature" / "rochers" / "rocks.png").convert("RGBA")               # Planche de rochers des collines.
	rocher.crop((0, 0, min(64, rocher.width), min(64, rocher.height))).resize((80, 80), Image.NEAREST).save(DOSSIER / "rocher.png")
	pal = Image.open(f.LPC / "ville" / "decorations_village" / "fence_medieval.png").convert("RGBA")   # Palissade en bois médiévale.
	pal.crop((0, 0, min(96, pal.width), min(64, pal.height))).resize((120, 80), Image.NEAREST).save(DOSSIER / "palissade.png")


# Renvoie une pastille d'annotation posée sur le plan (avec badge « proposé par Claude » si besoin).
def _etiquette(x: float, y: float, ref: str, titre: str, detail: str, claude: bool = False, alerte: bool = False) -> str:
	badge = (                                                                # Badge explicite exigé pour tout ajout proposé par Claude.
		f'<span style="display:inline-block;margin-left:6px;padding:1px 5px;border-radius:4px;'
		f'background:rgba(142,197,255,0.18);border:1px solid {CLAUDE};color:{CLAUDE};font-size:10px">'
		f'proposé par Claude</span>'
		if claude else ""
	)
	couleur_ref = ROUGE if alerte else VERT                                  # Couleur du repère selon danger ou décor/infiltration.
	return (                                                                 # Étiquette centrée en pourcentage sur le plan.
		f'<div style="position:absolute;left:{x:.1f}%;top:{y:.1f}%;transform:translate(-50%,-50%);'
		f'max-width:235px;padding:6px 9px;background:{FOND};border:1px solid {BORD_OR};border-radius:6px;'
		f'box-shadow:0 2px 8px rgba(0,0,0,0.65);line-height:1.28;z-index:4">'
		f'<div style="font-size:10px;font-weight:700;color:{couleur_ref}">{ref}{badge}</div>'
		f'<div style="font-size:12px;font-weight:700;color:{OR}">{titre}</div>'
		f'<div style="font-size:11px;color:{TEXTE}">{detail}</div></div>'
	)


# Renvoie un bloc représentant une tente ou un bâtiment bricolé du camp (tente de Gorn, armurerie, tentes).
def _tente(x: float, y: float, w: int, h: int, titre: str, detail: str, chef: bool = False, claude: bool = False) -> str:
	toit = "#6c2c24" if chef else "#4e3c2c"                                  # Toit rouge fané pour Gorn, toile brune pour les autres.
	corps = "#3b2824" if chef else "#2b231d"                                 # Toile sombre tendue entre piquets de bois.
	badge = f' <span style="color:{CLAUDE};font-size:10px">[proposé par Claude]</span>' if claude else ""
	return (                                                                 # Tente dessinée sur le plan avec bord doré lisible.
		f'<div style="position:absolute;left:{x:.1f}%;top:{y:.1f}%;transform:translate(-50%,-50%);'
		f'width:{w}px;min-height:{h}px;background:linear-gradient(180deg,{toit} 0 38%,{corps} 38% 100%);'
		f'border:2px solid {BORD_OR};border-radius:6px;padding:5px 7px;z-index:2;'
		f'box-shadow:0 3px 10px rgba(0,0,0,0.6);line-height:1.22">'
		f'<div style="font-size:11px;font-weight:700;color:{OR}">{titre}{badge}</div>'
		f'<div style="font-size:10px;color:{TEXTE};margin-top:2px">{detail}</div></div>'
	)


# Renvoie un vrai sprite ou objet du jeu posé directement sur le plan.
def _sprite(x: float, y: float, fichier: str, nom: str, taille: int = 44) -> str:
	return (                                                                 # Sprite pixelisé ancré aux coordonnées en pourcentage.
		f'<img src="images/camp_gorn/{fichier}" alt="{nom}" title="{nom}" '
		f'style="position:absolute;left:{x:.1f}%;top:{y:.1f}%;transform:translate(-50%,-50%);'
		f'width:{taille}px;height:{taille}px;image-rendering:pixelated;z-index:3;'
		f'filter:drop-shadow(0 2px 3px rgba(0,0,0,0.85))">'
	)


# Pose des plantes, rochers et palissades partout sur la carte (règle d'Issouf : jamais de carte vide).
def _decor_camp(points_plantes: tuple, points_rochers: tuple, points_palissades: tuple) -> str:
	plantes = "".join(                                                       # Alterne les deux vraies plantes LPC du projet.
		_sprite(x, y, "plante_1.png" if i % 2 == 0 else "plante_2.png", "Plante et fougère des collines", 34)
		for i, (x, y) in enumerate(points_plantes)
	)
	rochers = "".join(                                                       # Ajoute des rochers de colline le long des bords.
		_sprite(x, y, "rocher.png", "Rocher des collines", 46)
		for x, y in points_rochers
	)
	palissades = "".join(                                                    # Pose des tronçons de palissade bricolée en bois.
		_sprite(x, y, "palissade.png", "Palissade de bois tordue", 62)
		for x, y in points_palissades
	)
	return plantes + rochers + palissades                                    # Réunit tout le décor réel autour du camp.


# Renvoie la légende courte sous le plan avec les éléments clés et les mentions « proposé par Claude ».
def _legende_courte(items: tuple) -> str:
	cases = "".join(                                                         # Construit une case compacte par point clé du plan.
		f'<div style="flex:1;min-width:175px;background:{CASE};border:1px solid {BORD};'
		f'border-radius:6px;padding:7px 9px">'
		f'<div style="font-size:10px;font-weight:700;color:{CLAUDE if claude else VERT}">'
		f'{ref}{" · proposé par Claude" if claude else ""}</div>'
		f'<div style="font-size:12px;font-weight:700;color:{OR};margin:2px 0">{titre}</div>'
		f'<div style="font-size:11px;color:{TEXTE_PALE};line-height:1.3">{info}</div></div>'
		for ref, titre, info, claude in items
	)
	return f'<div style="display:flex;flex-wrap:wrap;gap:8px;margin-top:10px">{cases}</div>'


# Assemble une proposition complète : plan annoté (max 1240px), légende courte et vue en jeu (960x540).
def _bloc_camp(plan_img: str, vue_img: str, alt_plan: str, titre_vue: str, contenu: str, legende: tuple) -> str:
	plan = (                                                                 # Grand plan lisible façon valcreux_plan.
		f'<div style="position:relative;max-width:1240px;border:2px solid {BORD_OR};'
		f'border-radius:8px;overflow:hidden;background:{NOIR}">'
		f'<img src="images/camp_gorn/{plan_img}" alt="{alt_plan}" loading="lazy" '
		f'style="display:block;width:100%;image-rendering:pixelated">{contenu}</div>'
	)
	vue = (                                                                  # Aperçu rapproché « ce que tu verrais en jouant ».
		f'<p style="margin:14px 0 6px"><b>{titre_vue}</b></p>'
		f'<img src="images/camp_gorn/{vue_img}" alt="{titre_vue}" loading="lazy" '
		f'style="display:block;width:100%;max-width:960px;border-radius:8px;'
		f'border:1px solid {BORD_OR};image-rendering:pixelated">'
	)
	return plan + _legende_courte(legende) + vue                             # Combine le plan, sa légende courte et la vue en jeu.


# Construit la proposition A : camp en cuvette fermée par une palissade en arc, avec contournement à l'est.
def _plan_a() -> str:
	chemins = (                                                              # Trace l'allée large centrale et le sentier d'infiltration.
		'<svg viewBox="0 0 1000 560" preserveAspectRatio="none" '
		'style="position:absolute;inset:0;width:100%;height:100%;pointer-events:none;z-index:1">'
		'<path d="M 110 470 Q 330 410 500 300 T 520 135" fill="none" stroke="#dab867" stroke-width="6" stroke-dasharray="10 7" opacity="0.85"/>'
		'<path d="M 150 475 Q 760 470 865 320 T 680 140" fill="none" stroke="#9ee88c" stroke-width="5" stroke-dasharray="7 6" opacity="0.9"/>'
		'</svg>'
	)
	tentes = (                                                               # Tentes du camp et bureau de Gorn adossé à la colline.
		_tente(51, 16, 200, 62, "Tente de Gorn « Roi des Routes »", "Documents des intermédiaires, couronne en fer-blanc, fausses affiches", chef=True, claude=True)
		+ _tente(27, 29, 155, 52, "Armurerie & caisses militaires", "Arc du Faucon d'Aube (coffre) + caisses trop propres")
		+ _tente(68, 33, 145, 48, "Tentes des maraudeurs", "Tambours bancals, viandes et butin de pièces")
	)
	decor = _decor_camp(                                                     # Plantes, rochers et palissade en arc autour du camp.
		((8, 12), (16, 78), (34, 86), (64, 84), (88, 76), (92, 22), (76, 14), (42, 68), (82, 48)),
		((12, 22), (89, 12), (91, 56), (14, 58), (62, 12)),
		((20, 60), (35, 62), (55, 62), (70, 56), (25, 46)),
	)
	sprites = (                                                              # Vrais sprites du jeu sur les zones clés.
		_sprite(51, 29, "gorn.png", "Gorn « Le Roi des Routes »", 50)
		+ _sprite(42, 64, "kuroba.png", "Kuroba « le Monocle » à l'entrée", 46)
		+ _sprite(14, 82, "heros.png", "Arrivée du héros depuis les collines", 44)
		+ _sprite(52, 46, "feu.png", "Feu de camp central", 48)
		+ _sprite(63, 45, "gobelin.png", "Gobelins pyromanes et maraudeurs", 42)
		+ _sprite(27, 41, "coffre.png", "Coffre : Arc du Faucon d'Aube", 34)
	)
	etiquettes = (                                                           # Légendes lisibles des zones, règles et infiltration.
		_etiquette(17, 74, "Entrée sud-ouest", "Porte de la palissade + Kuroba", "Revanche de Kuroba « le Monocle » devant l'arche en bois.", alerte=True)
		+ _etiquette(49, 53, "Allée large (4-5 cases)", "Place du feu de camp & pièges", "Large passage central : combats de phase contre Gorn et ses gobelins.")
		+ _etiquette(82, 60, "Infiltration (est)", "Brèche dans les fourrés", "Contourne Kuroba par les fougères pour prendre le camp à revers.")
		+ _etiquette(20, 15, "CH1 §13 · Complot", "Caisses d'armes militaires", "Matériel neuf caché derrière la palissade tordue.", claude=True)
	)
	legende = (                                                              # Légende courte sous la maquette A.
		("Plan A · Cuvette", "1 seule grande carte", "Tout le camp tient dans un repli de colline entouré d'une palissade en arc.", False),
		("Infiltration", "Sentier vert à l'est", "Permet d'éviter le choc frontal contre Kuroba et les guetteurs.", False),
		("Règles d'Issouf", "Allées larges + décor plein", "Plantes, rochers et caisses remplissent les bords sans gêner la marche.", False),
		("CH1 §13", "Couronne, tambours & complot", "Couronne cabossée, fausses affiches et vraie mise en scène de complot.", True),
	)
	return _bloc_camp(
		"camp_plan_A.webp",
		"camp_vue_A.webp",
		"Proposition A : Camp de Gorn en cuvette fermée",
		"Ce que tu verrais en jouant, devant la palissade et le feu de camp :",
		chemins + decor + tentes + sprites + etiquettes,
		legende,
	)


# Construit la proposition B : grand camp découpé en 2 cartes (avant-poste + cœur du camp), avec faille nord.
def _plan_b() -> str:
	separateur = (                                                           # Coupe visuelle entre Carte 1 (avant-poste) et Carte 2 (cœur).
		'<svg viewBox="0 0 1000 560" preserveAspectRatio="none" '
		'style="position:absolute;inset:0;width:100%;height:100%;pointer-events:none;z-index:1">'
		'<line x1="470" y1="20" x2="470" y2="540" stroke="#f2cc73" stroke-width="4" stroke-dasharray="12 8"/>'
		'<path d="M 90 420 Q 260 390 470 340 T 830 270" fill="none" stroke="#dab867" stroke-width="6" stroke-dasharray="10 7"/>'
		'<path d="M 110 210 Q 320 90 560 95 T 840 165" fill="none" stroke="#9ee88c" stroke-width="5" stroke-dasharray="7 6"/>'
		'</svg>'
	)
	tentes = (                                                               # Avant-poste à gauche, cœur du camp et tente du chef à droite.
		_tente(24, 52, 165, 52, "Tours de guet (Carte 1)", "Guetteurs assoupis le jour, feux et loups la nuit", claude=True)
		+ _tente(78, 22, 190, 60, "Grande tente de Gorn (Carte 2)", "Documents des intermédiaires + couronne cabossée", chef=True, claude=True)
		+ _tente(64, 55, 165, 50, "Armurerie & feu nocturne", "Arc du Faucon d'Aube, Charbon ardent, Gemme brute")
	)
	decor = _decor_camp(                                                     # Plantes, rochers et palissades sur les deux zones.
		((8, 16), (18, 86), (38, 84), (56, 86), (76, 84), (92, 80), (92, 14), (62, 16), (34, 24)),
		((12, 32), (42, 14), (54, 16), (90, 42), (90, 66)),
		((36, 44), (44, 66), (52, 36), (52, 74)),
	)
	sprites = (                                                              # Sprites des personnages, loups nocturnes et coffre.
		_sprite(78, 36, "gorn.png", "Gorn « Le Roi des Routes »", 50)
		+ _sprite(33, 66, "kuroba.png", "Kuroba à la porte de l'avant-poste", 46)
		+ _sprite(12, 74, "heros.png", "Héros à l'approche de l'avant-poste", 44)
		+ _sprite(70, 44, "feu.png", "Feu de camp nocturne", 48)
		+ _sprite(85, 64, "loup.png", "Loup attiré par la viande grillée la nuit", 44)
		+ _sprite(59, 68, "gobelin.png", "Gobelin pyromane", 42)
		+ _sprite(64, 43, "coffre.png", "Coffre de l'armurerie", 34)
	)
	etiquettes = (                                                           # Légendes de la règle 2 cartes et du passage secret nord.
		_etiquette(24, 16, "Règle d'Issouf · 2 cartes", "Carte 1 : Avant-poste du ravin", "Sépare l'embuscade d'entrée (Kuroba) du combat contre Gorn.")
		+ _etiquette(72, 81, "Carte 2 : Cœur du camp", "Tentes, feu et odeur de grillade", "La nuit, les loups rôdent autour des feux de camp.", claude=True)
		+ _etiquette(48, 16, "Infiltration (nord)", "Corniche rocheuse dissimulée", "Relie directement les collines au dos de la tente de Gorn.")
	)
	legende = (                                                              # Légende courte sous la maquette B.
		("Plan B · 2 cartes", "Avant-poste + cœur du camp", "Suit la règle des grands lieux en 2 cartes reliées par un ponton/porte.", False),
		("Jour / Nuit", "Guetteurs puis loups", "Le jour guetteurs endormis ; la nuit feux vifs et loups attirés.", True),
		("Infiltration", "Corniche nord en hauteur", "Évite le goulot de l'avant-poste et mène près du coffre d'armurerie.", False),
		("Règles d'Issouf", "Rues larges & bords garnis", "Chaque carte reste aérée au centre et très fournie sur ses bords.", False),
	)
	return _bloc_camp(
		"camp_plan_B.webp",
		"camp_vue_B.webp",
		"Proposition B : Camp de Gorn en deux cartes (avant-poste et cœur)",
		"Ce que tu verrais en jouant la nuit, autour des feux et des loups :",
		separateur + decor + tentes + sprites + etiquettes,
		legende,
	)


# Construit la proposition C : camp-labyrinthe de tentes et caisses militaires, avec double infiltration.
def _plan_c() -> str:
	chemins = (                                                              # Allées larges sinueuses et deux brèches d'infiltration.
		'<svg viewBox="0 0 1000 560" preserveAspectRatio="none" '
		'style="position:absolute;inset:0;width:100%;height:100%;pointer-events:none;z-index:1">'
		'<path d="M 100 320 Q 290 360 440 280 T 760 210" fill="none" stroke="#dab867" stroke-width="6" stroke-dasharray="10 7"/>'
		'<path d="M 120 140 Q 260 95 450 115 T 730 155" fill="none" stroke="#9ee88c" stroke-width="5" stroke-dasharray="7 6"/>'
		'<path d="M 180 480 Q 470 500 720 430 T 830 290" fill="none" stroke="#9ee88c" stroke-width="5" stroke-dasharray="7 6"/>'
		'</svg>'
	)
	tentes = (                                                               # Plusieurs îlots de tentes et caisses formant des virages.
		_tente(76, 26, 195, 58, "Bureau & tente de Gorn", "Lettres codées + couronne en fer-blanc cabossée", chef=True, claude=True)
		+ _tente(38, 34, 155, 48, "Dépôt de caisses propres", "Armes militaires neuves (complot)", claude=True)
		+ _tente(54, 62, 160, 48, "Tentes des gobelins", "Pyromanes, tambours bancals et pièces")
		+ _tente(76, 68, 150, 46, "Armurerie de bois", "Arc du Faucon d'Aube + Charbon ardent")
	)
	decor = _decor_camp(                                                     # Plantes, rochers et palissades tordues en chicane.
		((8, 12), (10, 82), (28, 86), (48, 86), (68, 86), (90, 84), (92, 16), (56, 14), (24, 16)),
		((14, 46), (26, 18), (90, 44), (88, 72), (62, 18)),
		((24, 52), (26, 70), (46, 48), (64, 42), (82, 48)),
	)
	sprites = (                                                              # Vrais sprites du camp répartis dans les allées.
		_sprite(76, 40, "gorn.png", "Gorn « Le Roi des Routes »", 50)
		+ _sprite(22, 58, "kuroba.png", "Kuroba à la chicane d'entrée", 46)
		+ _sprite(10, 58, "heros.png", "Héros devant la palissade tordue", 44)
		+ _sprite(52, 46, "feu.png", "Feu de camp sous les bannières", 48)
		+ _sprite(42, 48, "gobelin.png", "Gobelin pyromane en patrouille", 42)
		+ _sprite(76, 56, "coffre.png", "Coffre de l'armurerie", 34)
	)
	etiquettes = (                                                           # Légendes de la chicane et des deux chemins discrets.
		_etiquette(22, 24, "Infiltration 1 (nord)", "Fougères derrière le dépôt", "Permet d'espionner les caisses d'armes militaires.", claude=True)
		+ _etiquette(46, 82, "Infiltration 2 (sud-est)", "Palissade cassée au sud", "Mène droit vers l'armurerie et le coffre sans croiser Kuroba.")
		+ _etiquette(52, 18, "Allées larges en S", "Chicane de tentes & fanions", "Rues larges (3-4 cases) mais visibilité coupée par les toiles.")
	)
	legende = (                                                              # Légende courte sous la maquette C.
		("Plan C · Chicane", "Camp-labyrinthe bricolé", "Tentes, fanions déchirés et caisses découpent le camp en petites poches.", False),
		("Double infiltration", "Nord ou sud-est", "Deux chemins discrets selon qu'on vise le bureau ou l'armurerie.", False),
		("CH1 §13", "Complot & tambours", "Caisses militaires trop propres, tambours et fausses affiches.", True),
		("Règles d'Issouf", "Jamais vide, rues larges", "Les allées en S restent larges pour le héros et son compagnon.", False),
	)
	return _bloc_camp(
		"camp_plan_C.webp",
		"camp_vue_C.webp",
		"Proposition C : Camp-labyrinthe de tentes et palissades tordues",
		"Ce que tu verrais en jouant, entre les palissades tordues et les collines :",
		chemins + decor + tentes + sprites + etiquettes,
		legende,
	)


# Renvoie la page « Le Camp de Gorn » pour le site des choix.
def pages() -> list:
	def p(lettre: str, titre: str, texte: str, maquette: str) -> dict:       # Enveloppe une proposition en pleine largeur (libre=True).
		return dict(f.proposition(lettre, titre, texte, maquette), libre=True)
	return [{                                                                # Page unique avec les trois plans A, B, C mélangeables.
		"id": "camp_gorn",                                                   # Identifiant exact demandé pour la page.
		"nom": "Le Camp de Gorn",                                            # Nom court dans le menu du site.
		"titre": "Le Camp de Gorn",                                          # Grand titre affiché en haut de la page.
		"intro": (                                                           # Rappel de la bible (§13), des règles d'Issouf et des propositions mélangeables.
			"Repaire de bois bricolé et de palissades tordues caché dans un repli des collines (bible/ch1_lieux.md §13). "
			"On y affronte Kuroba « le Monocle » à l'entrée, des gobelins pyromanes et maraudeurs, puis Gorn « Le Roi des Routes ». "
			"Règles d'Issouf appliquées : cartes jamais vides (plantes, rochers et décor partout), allées larges, "
			"et option en 2 cartes pour les grands ensembles (plan B). "
			"Tout ce qui est marqué « proposé par Claude » dans la bible est signalé en bleu. "
			"Tu peux choisir un plan ou mélanger A, B et C (ex. : le découpage en 2 cartes de B avec la double infiltration de C)."
		),
		"choisir": [                                                         # Les trois propositions A, B, C mélangeables.
			p(
				"A",
				"Camp en cuvette fermée & palissade en arc (1 carte)",
				"Ce qui est bien : tout le camp est lisible d'un coup, avec une grande place centrale pour le boss Gorn "
				"et un contournement clair par les fourrés à l'est. "
				"Ce qui est moins bien : moins de surprise qu'un camp découpé en zones.",
				_plan_a(),
			),
			p(
				"B",
				"Avant-poste + cœur du camp en 2 cartes (règle grands ensembles)",
				"Ce qui est bien : respecte la règle des grands lieux en 2 cartes (Kuroba puis Gorn), met bien en valeur "
				"l'ambiance jour/nuit (guetteurs endormis puis feux et loups, proposé par Claude) et la corniche d'infiltration. "
				"Ce qui est moins bien : demande un chargement entre l'avant-poste et le cœur du camp.",
				_plan_b(),
			),
			p(
				"C",
				"Camp-labyrinthe de tentes, caisses et palissades tordues",
				"Ce qui est bien : rend très bien le côté bricolé et suspect (caisses militaires trop propres, bannières) "
				"avec deux chemins d'infiltration au choix tout en gardant des allées larges. "
				"Ce qui est moins bien : plus chargé si le joueur veut foncer tout droit.",
				_plan_c(),
			),
		],
	}]
