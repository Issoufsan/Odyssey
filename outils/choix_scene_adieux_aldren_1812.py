# choix_scene_adieux_aldren_1812.py : maquettes du 18/12 pour « Scène manga : Les Derniers Mots d'Aldren » (A, B, C).

import fabriquer_choix as f                                                  # Couleurs, sprites et gabarits communs du site des choix.
from PIL import Image, ImageEnhance                                          # Outils d'image pour préparer les sprites et fonds du jeu.

NOIR = "#120f1a"                                                             # Fond sombre des cadres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.90)"                                              # Fond sombre semi-transparent pour lire les dialogues.
BORD_OR = "#dab867"                                                          # Bord doré des encadrés principaux.
OR = "#f2cc73"                                                               # Or vif des titres, reliques et fins de chapitre.
CASE = "#1c1726"                                                             # Fond d'une case ou d'un choix de dialogue.
BORD = "#3d3350"                                                             # Bord discret d'une case.
TEXTE = "#ebe6d9"                                                            # Texte clair principal.
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire des indications.
PLUIE = "#8ec5ff"                                                            # Bleu doux pour la pluie, les silences et l'émotion.
ROUGE_CIEL = "#e06d6d"                                                       # Rouge crépusculaire pour l'horizon de Sana.
VERT = "#9ee88c"                                                             # Vert des plantes (règle d'Issouf : cartes jamais vides).
CLAUDE = "#f0a8d0"                                                           # Rose doux pour signaler tout ce qui est « proposé par Claude ».
DOSSIER = "scene_adieux_aldren"                                              # Sous-dossier des images dans outils/choix_site/images/.


# Découpe un portrait net (tête et épaules) depuis un sprite LPC 128 x 128.
def _creer_portrait(src_png, dest_png) -> None:                              # Fabrique un portrait carré pour les gros plans manga.
	if not src_png.exists():                                                 # Vérifie que le sprite source existe bien sur le disque.
		return                                                               # Sort sans erreur si le fichier est absent.
	img = Image.open(src_png).convert("RGBA")                                # Ouvre le sprite avec transparence.
	buste = img.crop((24, 10, 104, 90))                                      # Cadre la tête et le haut du buste au centre.
	buste.resize((96, 96), Image.NEAREST).save(dest_png)                     # Enregistre le portrait en gardant les pixels nets.


# Prépare toutes les vraies images du jeu (sprites LPC, captures, plantes, rochers, épée) dans scene_adieux_aldren/.
def images() -> None:                                                        # Fonction appelée par fabriquer_choix.py avant de bâtir le HTML.
	sortie = f.IMAGES / DOSSIER                                              # Chemin cible dans outils/choix_site/images/scene_adieux_aldren/.
	sortie.mkdir(parents=True, exist_ok=True)                                # Crée le dossier s'il n'existe pas encore.
	pnj = f.LPC / "personnages" / "pnj"                                      # Dossier des vrais personnages LPC du projet.
	persos = (                                                               # Liste des 5 personnages présents dans la scène 15.
		("jin", "heros.png", "heros_portrait.png"),                          # Le héros (modèle Jin).
		("aldric", "aldren.png", "aldren_portrait.png"),                     # Maître Aldren (dossier aldric).
		("lysa", "lysa.png", "lysa_portrait.png"),                           # Lysa Corvain en retrait sous sa capuche.
		("sept", "sept.png", "sept_portrait.png"),                           # Sept qui soutient le héros.
		("sana", "sana.png", "sana_portrait.png"),                           # Sana face au ciel rougeâtre.
	)
	for dossier_pnj, nom_sprite, nom_portrait in persos:                     # Parcourt chaque personnage pour générer sprite et portrait.
		chemin_walk = pnj / dossier_pnj / "standard" / "walk"                # Dossier des calques LPC de marche (pose de face = rangée 2).
		dest_sprite = sortie / nom_sprite                                    # Chemin de sortie du sprite 128 x 128.
		f.sprite_dossier(chemin_walk, dest_sprite, rangee=2, taille=128)     # Assemble les calques LPC en sprite net.
		_creer_portrait(dest_sprite, sortie / nom_portrait)                  # Découpe le portrait manga associé.
	epee_src = f.IMAGES / "nouveau" / "W_Sword001.png"                       # Vraie icône d'épée du projet pour l'Épée Scellée.
	if epee_src.exists():                                                    # Vérifie la présence de l'icône d'épée.
		epee = Image.open(epee_src).convert("RGBA")                          # Charge l'icône en RGBA.
		epee.resize((44, 44), Image.NEAREST).save(sortie / "epee_scellee.png")  # Enregistre l'Épée Scellée en pixel art net.
	feu_src = f.LPC / "nature" / "feu_de_camp" / "CampFireFinished.png"      # Planche de feu et braises LPC.
	if feu_src.exists():                                                     # Vérifie la présence du feu de camp.
		feu = Image.open(feu_src).convert("RGBA")                            # Ouvre la planche de feu.
		cote = min(64, feu.width, feu.height)                                # Prend une case sûre sans dépasser l'image.
		feu.crop((0, 0, cote, cote)).resize((48, 48), Image.NEAREST).save(sortie / "braises.png")  # Sauve les braises encore chaudes.
	plantes_src = f.LPC / "nature" / "fleurs_plantes_champignons" / "plants.png"  # Planche de plantes LPC pour garnir la carte.
	if plantes_src.exists():                                                 # Vérifie la présence des plantes LPC.
		plantes = Image.open(plantes_src).convert("RGBA")                    # Ouvre la planche de plantes.
		plantes.crop((0, 0, 32, 32)).resize((36, 36), Image.NEAREST).save(sortie / "plante_1.png")   # Touffe d'herbe.
		plantes.crop((32, 0, 64, 32)).resize((36, 36), Image.NEAREST).save(sortie / "plante_2.png")  # Buisson de bordure.
	rocs_src = f.LPC / "nature" / "rochers" / "rocks.png"                    # Planche de rochers LPC pour le monticule.
	if rocs_src.exists():                                                    # Vérifie la présence des rochers LPC.
		rocs = Image.open(rocs_src).convert("RGBA")                          # Ouvre la planche de rochers.
		rocs.crop((0, 0, 32, 32)).resize((40, 40), Image.NEAREST).save(sortie / "rocher.png")  # Découpe un rocher du monticule.
	plan_src = f.IMAGES / "nouveau" / "village_A.webp"                       # Vrai plan 84 x 64 de Valcreux.
	if plan_src.exists():                                                    # Vérifie la présence du plan de Valcreux.
		plan = Image.open(plan_src).convert("RGB").resize((960, 540), Image.NEAREST)  # Met le plan au format écran du jeu.
		sombre = ImageEnhance.Brightness(plan).enhance(0.36)                 # Assombrit le village pour la pluie et les cendres.
		sombre.save(sortie / "fond_valcreux_pluie.png")                      # Enregistre le fond de la scène d'adieu.
	foret_src = f.RACINE / "captures" / "forets" / "foret_basses.png"        # Vraie capture boisée du jeu pour le monticule.
	if foret_src.exists():                                                   # Vérifie la présence de la capture de forêt.
		foret = Image.open(foret_src).convert("RGB").resize((960, 540), Image.NEAREST)  # Redimensionne au format 960 x 540.
		ImageEnhance.Brightness(foret).enhance(0.45).save(sortie / "fond_monticule.png")  # Assombrit pour le crépuscule rouge.


# Renvoie une balise <img> vers une image préparée dans images/scene_adieux_aldren/.
def _img(nom: str, style: str) -> str:                                       # Raccourci propre pour afficher un sprite pixel art.
	return f'<img src="images/{DOSSIER}/{nom}" alt="" style="image-rendering:pixelated;{style}">'  # Garde les pixels nets.


# Renvoie un badge rose doux signalant tout élément « proposé par Claude » dans la bible.
def _badge_claude(texte: str = "Proposé par Claude") -> str:                 # Respecte la règle d'Issouf sur les ajouts de Claude.
	return (                                                                 # Petite pastille lisible et discrète.
		f'<span style="display:inline-block;padding:1px 6px;border-radius:4px;'
		f'background:rgba(240,168,208,0.16);border:1px solid {CLAUDE};'
		f'color:{CLAUDE};font-size:10px;font-weight:700;vertical-align:middle">{texte}</span>'
	)


# Renvoie le bandeau supérieur avec le titre de la scène et le rappel des règles d'ambiance.
def _bandeau(titre: str, ambiance: str) -> str:                              # En-tête commun aux 3 maquettes 960 x 540.
	return (                                                                 # Barre dorée fixe en haut de l'écran.
		f'<div style="position:absolute;left:14px;right:14px;top:10px;'
		f'padding:6px 12px;background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;gap:10px">'
		f'<span style="font-size:13px;font-weight:700;color:{OR}">{titre}</span>'
		f'<span style="font-size:11px;color:{PLUIE}">{ambiance}</span></div>'
	)


# Dessine des traits de pluie fine en SVG par-dessus la scène d'adieu.
def _pluie_svg() -> str:                                                     # Couche visuelle de pluie fine sans gêner la lecture.
	gouttes = "".join(                                                       # Génère des traits obliques réguliers sur 960 x 540.
		f'<line x1="{x}" y1="{y}" x2="{x - 10}" y2="{y + 26}" '
		f'stroke="rgba(160,205,255,0.28)" stroke-width="1.5"/>'
		for x, y in (
			(70, 55), (145, 95), (220, 60), (310, 110), (410, 65),
			(500, 100), (595, 58), (690, 115), (785, 70), (880, 95),
			(110, 180), (260, 210), (440, 175), (630, 200), (820, 185),
		)
	)
	return (                                                                 # Conteneur SVG non cliquable couvrant tout l'écran.
		f'<svg viewBox="0 0 960 540" width="960" height="540" '
		f'style="position:absolute;inset:0;pointer-events:none">{gouttes}</svg>'
	)


# Ajoute des plantes, rochers et braises autour de la scène (règle d'Issouf : cartes jamais vides).
def _decor_plein() -> str:                                                   # Garnit les bords avec de vrais décors du jeu.
	return (                                                                 # Plantes, rochers et braises répartis sans gêner le centre.
		_img("plante_1.png", "position:absolute;left:28px;top:248px;width:36px;height:36px")
		+ _img("plante_2.png", "position:absolute;left:74px;top:262px;width:36px;height:36px")
		+ _img("rocher.png", "position:absolute;left:120px;top:246px;width:38px;height:38px")
		+ _img("braises.png", "position:absolute;left:220px;top:256px;width:44px;height:44px")
		+ _img("plante_1.png", "position:absolute;right:40px;top:250px;width:36px;height:36px")
		+ _img("rocher.png", "position:absolute;right:92px;top:256px;width:38px;height:38px")
		+ _img("plante_2.png", "position:absolute;right:146px;top:244px;width:36px;height:36px")
	)


# Proposition A : plan cinématique plein écran avec boîte manga en bas et les 3 choix du joueur.
def _maquette_a() -> str:                                                    # Mise en scène large sous la pluie avec choix en pied d'écran.
	fond = _img(                                                             # Fond assombri de Valcreux sous les cendres.
		"fond_valcreux_pluie.png",
		"position:absolute;inset:0;width:960px;height:540px;object-fit:cover",
	)
	bandeau = _bandeau(                                                      # Bandeau de scène avec indication des silences et musique.
		"A · Plan cinématique plein écran & choix en bas",
		"Pluie fine · Silence 5 s (...) · Piano seul puis générique",
	)
	personnages = (                                                          # Placement fidèle au plan de la Scène 15.
		_img("lysa.png", "position:absolute;left:140px;top:148px;width:88px;height:88px;opacity:0.9")
		+ f'<div style="position:absolute;left:110px;top:238px;padding:2px 7px;background:{FOND};'
		  f'border:1px solid {BORD};border-radius:5px;font-size:10px;color:{TEXTE_PALE}">Lysa (3 pas en retrait)</div>'
		+ _img("sept.png", "position:absolute;left:368px;top:138px;width:96px;height:96px")
		+ _img("heros.png", "position:absolute;left:432px;top:154px;width:104px;height:104px")
		+ _img("aldren.png", "position:absolute;left:488px;top:172px;width:96px;height:96px;transform:rotate(-16deg)")
		+ _img("epee_scellee.png", "position:absolute;left:462px;top:226px;width:36px;height:36px")
		+ f'<div style="position:absolute;left:380px;top:72px;padding:4px 9px;background:{FOND};'
		  f'border:1px solid {BORD_OR};border-radius:6px;font-size:11px;color:{OR}">'
		  f'Émotes : [...] → [♥] · {_badge_claude("Plan & Gestes : Claude")}</div>'
		+ _img("sana.png", "position:absolute;right:82px;top:154px;width:84px;height:84px")
		+ f'<div style="position:absolute;right:34px;top:240px;padding:2px 7px;background:{FOND};'
		  f'border:1px solid {ROUGE_CIEL};border-radius:5px;font-size:10px;color:{ROUGE_CIEL}">Sana (monticule, caillou blanc)</div>'
	)
	boite_dialogue = (                                                       # Boîte manga en bas avec dialogue d'Aldren et les 3 choix.
		f'<div style="position:absolute;left:16px;right:16px;bottom:12px;padding:10px 14px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:10px">'
		f'<div style="display:flex;align-items:center;gap:12px;margin-bottom:8px">'
		+ _img("aldren_portrait.png", f"width:64px;height:64px;border-radius:8px;border:2px solid {BORD_OR};background:{CASE}")
		+ f'<div style="flex:1">'
		f'<div style="font-size:12px;font-weight:700;color:{OR}">Maître Aldren {_badge_claude("Dialogues : Claude")}</div>'
		f'<div style="font-size:13px;color:{TEXTE};margin-top:2px">'
		f'« Cherche <b>Maëlys</b>. Elle était à l\'Église... Elle seule sait toute la vérité. »</div>'
		f'<div style="font-size:11px;color:{PLUIE};margin-top:2px">'
		f'Geste : glisse l\'<b>Épée Scellée</b>, tapote le pommeau, sa main retombe.</div></div></div>'
		f'<div style="display:flex;gap:8px">'
		f'<div style="flex:1;padding:6px 8px;background:{CASE};border:1px solid {BORD_OR};border-radius:6px;font-size:11px;color:{TEXTE}">'
		f'<b style="color:{OR}">1.</b> « Ne partez pas, Père... » <span style="color:{VERT}">(Sept +1 · adieu_fils)</span></div>'
		f'<div style="flex:1;padding:6px 8px;background:{CASE};border:1px solid {BORD};border-radius:6px;font-size:11px;color:{TEXTE}">'
		f'<b style="color:{OR}">2.</b> « Je la retrouverai. Je le jure. » <span style="color:{PLUIE}">(serment_maelys)</span></div>'
		f'<div style="flex:1;padding:6px 8px;background:{CASE};border:1px solid {BORD};border-radius:6px;font-size:11px;color:{TEXTE}">'
		f'<b style="color:{OR}">3.</b> « (Serrer sa main en silence.) » <span style="color:{CLAUDE}">(Lysa +1)</span></div>'
		f'</div></div>'
	)
	return f.ecran(fond + _pluie_svg() + _decor_plein() + bandeau + personnages + boite_dialogue, NOIR, voile=False)


# Proposition B : diptyque manga en 2 cases (1. Adieu sous la pluie, 2. Monticule & Clôture).
def _maquette_b() -> str:                                                    # Coupe l'écran en deux planches manga successives.
	case_gauche = (                                                          # Case 1 : les derniers mots d'Aldren sous la pluie.
		f'<div style="position:absolute;left:14px;top:52px;width:458px;height:412px;overflow:hidden;'
		f'border:2px solid {BORD_OR};border-radius:10px;background:{CASE}">'
		+ _img("fond_valcreux_pluie.png", "position:absolute;inset:0;width:458px;height:412px;object-fit:cover")
		+ _pluie_svg()
		+ _img("plante_1.png", "position:absolute;left:14px;bottom:136px;width:32px;height:32px")
		+ _img("braises.png", "position:absolute;right:18px;bottom:136px;width:40px;height:40px")
		+ _img("lysa.png", "position:absolute;left:34px;top:116px;width:82px;height:82px")
		+ _img("sept.png", "position:absolute;left:156px;top:106px;width:90px;height:90px")
		+ _img("heros.png", "position:absolute;left:214px;top:120px;width:96px;height:96px")
		+ _img("aldren.png", "position:absolute;left:272px;top:138px;width:90px;height:90px;transform:rotate(-15deg)")
		+ _img("epee_scellee.png", "position:absolute;left:244px;top:192px;width:34px;height:34px")
		+ f'<div style="position:absolute;left:10px;top:10px;padding:3px 8px;background:{FOND};'
		  f'border:1px solid {BORD_OR};border-radius:5px;font-size:11px;color:{OR}">'
		  f'1. L\'Adieu sous la pluie {_badge_claude("Claude")}</div>'
		+ f'<div style="position:absolute;left:10px;right:10px;bottom:10px;padding:8px 10px;'
		  f'background:{FOND};border:1px solid {BORD_OR};border-radius:8px;font-size:11px;color:{TEXTE};line-height:1.35">'
		  f'<b style="color:{OR}">Aldren :</b> « Ne fais pas cette tête... Prends l\'<b>Épée Scellée</b>. '
		  f'Tu as toujours été... mon fils. »<br>'
		  f'<span style="color:{PLUIE}">Silence 5 s (...) · Émotes [...] → [♥] · Traces de Maëlys débloquées.</span></div></div>'
	)
	case_droite = (                                                          # Case 2 : plus tard, au monticule des Arpenteurs.
		f'<div style="position:absolute;right:14px;top:52px;width:458px;height:412px;overflow:hidden;'
		f'border:2px solid {ROUGE_CIEL};border-radius:10px;background:{CASE}">'
		+ _img("fond_monticule.png", "position:absolute;inset:0;width:458px;height:412px;object-fit:cover")
		+ '<div style="position:absolute;inset:0;background:linear-gradient(180deg, rgba(180,50,50,0.34) 0%, rgba(18,15,26,0.22) 65%)"></div>'
		+ _img("rocher.png", "position:absolute;left:18px;bottom:146px;width:36px;height:36px")
		+ _img("plante_2.png", "position:absolute;left:60px;bottom:148px;width:34px;height:34px")
		+ _img("rocher.png", "position:absolute;right:24px;bottom:144px;width:38px;height:38px")
		+ _img("lysa.png", "position:absolute;left:54px;top:128px;width:88px;height:88px")
		+ _img("sept.png", "position:absolute;left:162px;top:124px;width:90px;height:90px")
		+ _img("sana.png", "position:absolute;right:56px;top:116px;width:96px;height:96px")
		+ f'<div style="position:absolute;left:10px;top:10px;padding:3px 8px;background:{FOND};'
		  f'border:1px solid {ROUGE_CIEL};border-radius:5px;font-size:11px;color:{ROUGE_CIEL}">'
		  f'2. Monticule des Arpenteurs {_badge_claude("Claude")}</div>'
		+ f'<div style="position:absolute;left:10px;right:10px;bottom:10px;padding:8px 10px;'
		  f'background:{FOND};border:1px solid {ROUGE_CIEL};border-radius:8px;font-size:11px;color:{TEXTE};line-height:1.35">'
		  f'<b style="color:{OR}">Lysa :</b> « On ne partira que quand tu seras prêt. »<br>'
		  f'<b style="color:{OR}">Sept :</b> « Je suis là, [Prénom]. Tu n\'es plus seul. »<br>'
		  f'<b style="color:{ROUGE_CIEL}">Sana :</b> « Le ciel saignait cette nuit... Il ne sera plus jamais pareil. »</div></div>'
	)
	cloture = (                                                              # Bandeau final de clôture du Chapitre 1.
		f'<div style="position:absolute;left:14px;right:14px;bottom:10px;padding:8px 14px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center">'
		f'<b style="font-size:13px;color:{OR}">FIN DU CHAPITRE 1 — Libre exploration du Val d\'Aube déverrouillée</b>'
		f'<span style="font-size:11px;color:{TEXTE_PALE}">Piano lent → générique d\'espoir fragile</span></div>'
	)
	bandeau = _bandeau(                                                      # Bandeau supérieur du diptyque.
		"B · Diptyque manga en 2 cases : Adieu puis Monticule",
		"2 planches côte à côte · Règle : décor & plantes partout",
	)
	return f.ecran(bandeau + case_gauche + case_droite + cloture, NOIR, voile=False)


# Proposition C : gros plans portraits manga avec bulles, choix du joueur et carte de clôture.
def _maquette_c() -> str:                                                    # Met l'accent sur les visages et les répliques clés.
	fond = _img(                                                             # Fond sombre du Val d'Aube sous l'orage passé.
		"fond_valcreux_pluie.png",
		"position:absolute;inset:0;width:960px;height:540px;object-fit:cover",
	)
	bandeau = _bandeau(                                                      # Bandeau supérieur de la maquette C.
		"C · Gros plans portraits manga, 3 choix & Écran Fin de Chapitre",
		"Émotes [...] → [♥] · Feuille d'Enquête / Traces de Maëlys",
	)
	vignettes = (                                                            # Rangée de 4 portraits manga avec leurs répliques.
		f'<div style="position:absolute;left:16px;top:56px;right:16px;display:flex;gap:10px">'
		+ "".join(
			f'<div style="flex:1;background:{FOND};border:2px solid {couleur};border-radius:10px;padding:8px">'
			f'<div style="display:flex;align-items:center;gap:8px;margin-bottom:6px">'
			+ _img(portrait, f"width:58px;height:58px;border-radius:8px;border:1px solid {couleur};background:{CASE}")
			+ f'<div><div style="font-size:12px;font-weight:700;color:{couleur}">{nom}</div>'
			f'<div style="font-size:10px;color:{TEXTE_PALE}">{role}</div></div></div>'
			f'<div style="font-size:11px;color:{TEXTE};line-height:1.35">{replique}</div></div>'
			for portrait, nom, role, couleur, replique in (
				("aldren_portrait.png", "Maître Aldren", "Dernier souffle", OR,
				 "« Prends l'Épée Scellée... Cherche <b>Maëlys</b> à l'Église. Tu as toujours été... mon fils. »"),
				("lysa_portrait.png", "Lysa Corvain", "En retrait (capuche)", PLUIE,
				 "« Prends ton temps. On ne partira que quand tu seras prêt. »"),
				("sept_portrait.png", "Sept", "Main sur le dos", VERT,
				 "« Je suis là, [Prénom]. Tu n'es plus seul. »"),
				("sana_portrait.png", "Sana", "Caillou blanc · ciel rouge", ROUGE_CIEL,
				 "« Le ciel saignait cette nuit... Il ne sera plus jamais pareil. »"),
			)
		)
		+ '</div>'
	)
	milieu = (                                                               # Bloc central : choix du joueur et relique remise.
		f'<div style="position:absolute;left:16px;right:16px;top:222px;padding:10px 14px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:10px">'
		f'<div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px">'
		f'<span style="font-size:12px;font-weight:700;color:{OR}">Choix du joueur au moment de l\'adieu {_badge_claude("Plan, Gestes & Dialogues : Claude")}</span>'
		f'<span style="font-size:11px;color:{PLUIE}">Silence 5 s + Épée Scellée</span></div>'
		f'<div style="display:flex;gap:10px">'
		f'<div style="flex:1;padding:7px 9px;background:{CASE};border:1px solid {BORD_OR};border-radius:6px;font-size:11px;color:{TEXTE}">'
		f'<b style="color:{OR}">1.</b> « Ne partez pas, Père... »<br><span style="color:{VERT}">Affinité Sept +1 · adieu_fils</span></div>'
		f'<div style="flex:1;padding:7px 9px;background:{CASE};border:1px solid {BORD};border-radius:6px;font-size:11px;color:{TEXTE}">'
		f'<b style="color:{OR}">2.</b> « Je la retrouverai. Je le jure. »<br><span style="color:{PLUIE}">Drapeau : serment_maelys</span></div>'
		f'<div style="flex:1;padding:7px 9px;background:{CASE};border:1px solid {BORD};border-radius:6px;font-size:11px;color:{TEXTE}">'
		f'<b style="color:{OR}">3.</b> « (Serrer sa main en silence.) »<br><span style="color:{CLAUDE}">Affinité Lysa +1</span></div>'
		f'</div></div>'
	)
	cloture = (                                                              # Encart final imitant l'écran titre de fin du Chapitre 1.
		f'<div style="position:absolute;left:16px;right:16px;bottom:14px;padding:12px 16px;'
		f'background:rgba(12,9,18,0.95);border:2px solid {BORD_OR};border-radius:10px;text-align:center">'
		+ _img("epee_scellee.png", "position:absolute;left:22px;top:18px;width:40px;height:40px")
		+ _img("plante_1.png", "position:absolute;right:64px;top:20px;width:32px;height:32px")
		+ _img("rocher.png", "position:absolute;right:22px;top:18px;width:34px;height:34px")
		+ f'<div style="font-size:17px;font-weight:700;color:{OR};letter-spacing:1px">FIN DU CHAPITRE 1</div>'
		f'<div style="font-size:12px;color:{TEXTE};margin-top:3px">'
		f'Libre exploration du Val d\'Aube déverrouillée · Déblocage : <b>Feuille d\'Enquête / Traces de Maëlys</b></div>'
		f'<div style="font-size:11px;color:{TEXTE_PALE};margin-top:2px">'
		f'Rappel carte : villages et lieux jamais vides (plantes/décor), grandes villes en 2-3 quartiers, rues larges.</div></div>'
	)
	return f.ecran(fond + _pluie_svg() + bandeau + vignettes + milieu + cloture, NOIR, voile=False)


# Enveloppe une scène 960 x 540 dans le cadre responsive du site des choix.
def _cadre(ecran: str) -> str:                                               # Garde le même ratio écran du jeu sur le site web.
	return f'<div class="cadre"><div class="echelle">{ecran}</div></div>'   # Utilise les classes CSS communes de fabriquer_choix.


# Renvoie la page « Scène manga : Les Derniers Mots d'Aldren » pour le site des choix.
def pages() -> list:                                                         # Point d'entrée appelé par fabriquer_choix.py.
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C mélangeables.
		"id": "scene_adieux_aldren",                                         # Identifiant unique demandé pour la page.
		"nom": "Scène manga : Les Derniers Mots d'Aldren",                   # Nom court dans le menu du site des choix.
		"titre": "Scène manga : Les Derniers Mots d'Aldren (Fin d'Acte IV & Clôture)",  # Grand titre en haut de la page.
		"intro": (                                                           # Résumé de la Scène 15 et rappel des règles d'Issouf.
			"Bible ch1_scenes_dialogues.md — Scène 15 (Fin d'Acte IV & Clôture) : adieu à Maître Aldren sous la pluie, "
			"remise de l'Épée Scellée, 3 choix du joueur, puis le monticule des Arpenteurs avec Lysa, Sept et Sana "
			"avant « FIN DU CHAPITRE 1 ». Tout ce qui vient des ajouts de Claude (Plan, Gestes, Dialogues) est marqué "
			"« Proposé par Claude ». Règles d'Issouf respectées : décors et plantes partout (jamais de carte vide), "
			"grandes villes en 2 ou 3 quartiers et rues larges. Les 3 propositions A, B, C sont mélangeables."
		),
		"choisir": [                                                         # Les trois propositions A, B, C avec légende courte.
			p(
				"A",
				"Plan cinématique plein écran & choix du joueur en bas",
				"Légende : toute la troupe est visible sous la pluie sur le terrain ; les 3 choix et l'Épée Scellée "
				"restent lisibles en bas. Facile à mélanger avec les portraits de C.",
				_cadre(_maquette_a()),
			),
			p(
				"B",
				"Diptyque manga en 2 cases : l'Adieu puis le Monticule des Arpenteurs",
				"Légende : sépare clairement le moment de la mort d'Aldren (gauche) et l'après-coup au monticule "
				"avec Sana face au ciel rouge (droite), puis la bannière Fin du Chapitre 1.",
				_cadre(_maquette_b()),
			),
			p(
				"C",
				"Gros plans portraits manga, répliques clés & écran Fin du Chapitre 1",
				"Légende : met l'émotion sur les visages d'Aldren, Lysa, Sept et Sana, avec les effets exacts des "
				"3 choix (adieu_fils, serment_maelys, Lysa +1) et le déblocage des Traces de Maëlys.",
				_cadre(_maquette_c()),
			),
		],
	}]
