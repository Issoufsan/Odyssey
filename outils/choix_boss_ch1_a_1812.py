# choix_boss_ch1_a_1812.py : maquettes du 18/12 pour « Les boss 1 à 3 (Automate, Reine des Rats, Gardien des Chants) » (A, B, C mélangeables).

import fabriquer_choix as f                                                  # Couleurs, chemins et gabarits communs du site des choix.
from PIL import Image, ImageDraw, ImageEnhance                               # Pour découper, teinter et annoter les vrais sprites du jeu.

DOSSIER_MONSTRES = f.LPC / "monstres"                                        # Dossier des vraies planches de monstres du jeu.
DOSSIER_CAPTURES = f.RACINE / "captures" / "combats"                         # Dossier des vraies captures de combat du jeu.
DOSSIER_PERSOS = f.IMAGES / "personnages"                                    # Dossier des portraits déjà découpés (Lysa).
DOSSIER_DEST = f.IMAGES / "boss_ch1_a"                                       # Dossier cible des images générées pour cette page.


# Découpe une case (large x haut) d'une planche du jeu, applique une teinte et un halo éventuels, puis sauve en 128x128 net.
def _decouper_boss(
	chemin_rel: str,                                                         # Chemin relatif depuis assets/graphismes/lpc/monstres/.
	large: int,                                                              # Largeur d'une case en pixels sur la planche.
	haut: int,                                                               # Hauteur d'une case en pixels sur la planche.
	col: int,                                                                # Numéro de colonne à découper.
	ligne: int,                                                              # Numéro de ligne à découper.
	nom_sortie: str,                                                         # Nom du PNG final dans images/boss_ch1_a/.
	teinte: tuple = None,                                                    # Multiplicateur RVB optionnel pour distinguer A, B, C ou une phase.
	yeux_bleus: bool = False,                                                # Ajoute deux points lumineux bleus (surcharge des glyphes).
	aura_couleur: tuple = None,                                              # Ajoute un anneau/éclat de vibration ou de fissure (RVBA).
	fissure: bool = False,                                                   # Ajoute des traits de fissure lumineux (Phase 3 du Gardien).
) -> None:
	src = DOSSIER_MONSTRES / chemin_rel                                      # Chemin complet vers la vraie planche du jeu.
	if not src.exists():                                                     # Ignore proprement si le fichier est absent.
		return                                                               # Sort sans bloquer la génération du site.
	planche = Image.open(src).convert("RGBA")                                # Ouvre la planche avec sa couche de transparence.
	boite = (col * large, ligne * haut, (col + 1) * large, (ligne + 1) * haut) # Rectangle exact de la pose demandée.
	vignette = planche.crop(boite)                                           # Extrait la case du sprite.
	if teinte is not None:                                                   # Applique la teinte de variante ou de phase si demandée.
		r_t, g_t, b_t = teinte                                               # Décompose les trois facteurs rouge, vert, bleu.
		px = vignette.load()                                                 # Accède directement aux pixels de l'image.
		for y in range(vignette.height):                                     # Parcourt chaque ligne de pixels.
			for x in range(vignette.width):                                  # Parcourt chaque colonne de pixels.
				r, g, b, a = px[x, y]                                        # Lit la couleur et l'opacité du pixel.
				if a > 0:                                                    # Ne modifie que les pixels visibles du sprite.
					px[x, y] = (                                             # Recalcule la couleur teintée entre 0 et 255.
						min(255, int(r * r_t)),                              # Composante rouge teintée.
						min(255, int(g * g_t)),                              # Composante verte teintée.
						min(255, int(b * b_t)),                              # Composante bleue teintée.
						a,                                                   # Conserve l'opacité d'origine.
					)
	vignette = ImageEnhance.Contrast(vignette).enhance(1.12)                 # Renforce le contraste pour bien détacher le boss du décor.
	taille_finale = max(large, haut)                                         # Prend le plus grand côté pour centrer dans un carré.
	carre = Image.new("RGBA", (taille_finale, taille_finale), (0, 0, 0, 0))  # Crée un fond transparent carré.
	carre.paste(vignette, ((taille_finale - large) // 2, taille_finale - haut), vignette) # Aligne le bas du sprite sur le sol.
	dessin = ImageDraw.Draw(carre)                                           # Outil de dessin pour les effets de phase en pixel art.
	if aura_couleur is not None:                                             # Dessine un halo discret autour du boss (chant / rage).
		dessin.ellipse((4, 4, taille_finale - 5, taille_finale - 5), outline=aura_couleur, width=2) # Cercle d'onde sonore ou d'aura.
	if yeux_bleus:                                                           # Dessine les yeux bleus allumés (Automate Phase 2).
		cx = taille_finale // 2                                              # Centre horizontal du visage.
		cy = int(taille_finale * 0.34)                                       # Hauteur approximative des yeux du golem.
		dessin.rectangle((cx - 5, cy, cx - 3, cy + 2), fill=(90, 220, 255, 255)) # Œil gauche bleu vif.
		dessin.rectangle((cx + 3, cy, cx + 5, cy + 2), fill=(90, 220, 255, 255)) # Œil droit bleu vif.
	if fissure:                                                              # Dessine des éclats de fissure (Gardien Phase 3).
		cx = taille_finale // 2                                              # Centre horizontal du torse.
		cy = int(taille_finale * 0.52)                                       # Centre vertical du torse.
		dessin.line((cx - 10, cy - 8, cx, cy, cx + 9, cy - 6), fill=(255, 190, 80, 255), width=2) # Fissure lumineuse en V.
		dessin.line((cx, cy, cx - 4, cy + 12), fill=(255, 130, 60, 255), width=2) # Fissure descendante vers la base.
	carre.resize((128, 128), Image.NEAREST).save(DOSSIER_DEST / nom_sortie)  # Agrandit en pixels nets et sauvegarde le PNG.


# Découpe et copie toutes les vraies images du jeu nécessaires aux 3 boss et à leurs phases.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	crypte = DOSSIER_CAPTURES / "crypte_face.png"                            # Vraie capture de combat dans la Crypte des Racines.
	if crypte.exists():                                                      # Vérifie la présence de la capture de la crypte.
		(DOSSIER_DEST / "crypte_fond.png").write_bytes(crypte.read_bytes())  # Copie la capture de crypte comme fond du Boss 1.
	lysa = DOSSIER_PERSOS / "lysa_C.png"                                     # Vrai sprite de Lysa (tenue C choisie) pour le Boss 2.
	if lysa.exists():                                                        # Vérifie la présence du portrait de Lysa.
		(DOSSIER_DEST / "lysa_alliee.png").write_bytes(lysa.read_bytes())    # Copie Lysa pour l'afficher en binôme face à la Reine.
	# --- Boss 1 : L'Automate Gardien (golem LPC, 2 phases : Épreuve du seuil / Surcharge des glyphes) ---
	teintes_auto = {"A": (0.95, 0.95, 1.00), "B": (1.18, 0.98, 0.72), "C": (0.80, 0.95, 1.15)} # A: pierre, B: bronze, C: cristal froid.
	for lettre, t in teintes_auto.items():                                   # Génère les deux phases pour chaque proposition A, B, C.
		_decouper_boss("golem/golem-walk.png", 64, 64, 0, 2, f"automate_{lettre}_p1.png", t) # Phase 1 : garde lourde de face.
		_decouper_boss("golem/golem-atk.png", 64, 96, 3, 2, f"automate_{lettre}_p2.png", t, yeux_bleus=True, aura_couleur=(90, 210, 255, 220)) # Phase 2 : yeux bleus + coup vif.
	# --- Boss 2 : La Reine des Rats (rat géant + 2 rats corrompus, 2 phases : Trône d'ordures / Rage des canaux) ---
	_decouper_boss("rat_chat_chien/lpccatratdog_0.png", 32, 32, 3, 2, "rat_sbire.png", (0.82, 0.76, 0.88)) # Petit rat corrompu des canaux (sbire P1).
	teintes_reine = {"A": (0.98, 0.92, 0.88), "B": (0.82, 0.65, 1.18), "C": (1.22, 1.18, 1.25)} # A: égout brun, B: ombre violette, C: albinos pâle.
	rat_geant = "betes_sauvages/lpc_animals_2022_v1.1/lpc animals 2022 v1.1/combined creature spritesheets/giant rat 80x64 (Sevarihk).png" # Planche du rat géant.
	for lettre, t in teintes_reine.items():                                  # Génère les deux phases pour chaque proposition A, B, C.
		_decouper_boss(rat_geant, 80, 64, 0, 2, f"reine_{lettre}_p1.png", t) # Phase 1 : sur son trône d'ordures.
		_decouper_boss(rat_geant, 80, 64, 6, 2, f"reine_{lettre}_p2.png", t, aura_couleur=(180, 90, 235, 220)) # Phase 2 : bondit devant, rage et poison.
	# --- Boss 3 : Le Gardien des Chants (golem minéral, 3 phases : Murmure / Chant dissonant / Fissure finale) ---
	teintes_chant = {"A": (0.88, 1.08, 1.25), "B": (1.18, 0.92, 1.05), "C": (0.68, 0.88, 0.96)} # A: cristal bleu, B: argile rose, C: obsidienne cyan.
	for lettre, t in teintes_chant.items():                                  # Génère les trois phases pour chaque proposition A, B, C.
		_decouper_boss("golem/golem-walk.png", 64, 64, 1, 2, f"gardien_{lettre}_p1.png", t) # Phase 1 : coque cristalline intacte.
		_decouper_boss("golem/golem-atk.png", 64, 96, 2, 2, f"gardien_{lettre}_p2.png", t, aura_couleur=(120, 230, 255, 230)) # Phase 2 : vibration sonore.
		_decouper_boss("golem/golem-atk.png", 64, 96, 5, 2, f"gardien_{lettre}_p3.png", t, aura_couleur=(255, 160, 70, 230), fissure=True) # Phase 3 : coque fissurée.


# Fabrique une petite vignette de phase (image + numéro de phase + légende courte).
def _vignette_phase(src_img: str, phase: str, legende: str, largeur: int = 212, extras: str = "") -> str:
	return (                                                                 # Carte compacte affichant une phase du boss.
		f'<div style="width:{largeur}px;height:126px;background:rgba(14,12,20,.88);'
		f'border:1px solid {f.BORD};border-radius:8px;padding:6px 8px;display:flex;gap:8px;align-items:center;position:relative">'
		f'<div style="position:relative;width:78px;height:78px;flex-shrink:0;background:rgba(255,255,255,.04);border-radius:6px">'
		f'<img src="images/boss_ch1_a/{src_img}" alt="{phase}" style="width:78px;height:78px;image-rendering:pixelated">'
		f'{extras}'
		f'</div>'
		f'<div style="display:flex;flex-direction:column;gap:3px;min-width:0">'
		f'<span style="font-size:11px;font-weight:700;color:{f.OR2}">{phase}</span>'
		f'<span style="font-size:11px;line-height:1.28;color:#e6e0d2">{legende}</span>'
		f'</div>'
		f'</div>'
	)


# Dessine de petites plantes/mousses/cristaux en SVG pour qu'aucune carte ne soit jamais vide (règle d'Issouf).
def _decor_plantes(couleur_feuille: str, couleur_accent: str) -> str:
	return (                                                                 # Touffes de plantes et cailloux posés aux bords du décor.
		'<svg viewBox="0 0 928 148" width="928" height="148" style="position:absolute;inset:0;pointer-events:none;opacity:.65">'
		f'<circle cx="24" cy="134" r="14" fill="{couleur_feuille}"/>'
		f'<circle cx="42" cy="138" r="10" fill="{couleur_accent}"/>'
		f'<circle cx="892" cy="134" r="15" fill="{couleur_feuille}"/>'
		f'<circle cx="910" cy="128" r="10" fill="{couleur_accent}"/>'
		f'<rect x="12" y="14" width="16" height="8" rx="3" fill="{couleur_accent}" opacity=".5"/>'
		f'<rect x="898" y="16" width="18" height="9" rx="3" fill="{couleur_feuille}" opacity=".5"/>'
		'</svg>'
	)


# Dessine la maquette 960 x 540 montrant les 3 boss et toutes leurs phases pour une proposition A, B ou C.
def _maquette(lettre: str, leg_b1: tuple, leg_b2: tuple, leg_b3: tuple) -> str:
	entete = (                                                               # Bandeau du haut résumant les règles et l'origine des phases.
		f'<div style="position:absolute;left:16px;right:16px;top:10px;height:34px;'
		f'background:rgba(16,14,22,.92);border:1px solid {f.OR};border-radius:8px;'
		f'display:flex;align-items:center;justify-content:space-between;padding:0 12px;font-size:12px">'
		f'<span style="color:{f.OR2};font-weight:700">Boss 1 à 3 — Variante {lettre} (A, B, C mélangeables)</span>'
		f'<span style="color:#d8d2c4">Phases &amp; notes : <b>proposé par Claude</b> · Décors garnis de plantes (règle d\'Issouf)</span>'
		f'</div>'
	)
	# --- Bandeau Boss 1 : L'Automate Gardien (Crypte des Racines, 2 phases) ---
	fond_b1 = (                                                              # Fond utilisant la vraie capture de combat de la Crypte.
		'<img src="images/boss_ch1_a/crypte_fond.png" alt="Crypte" '
		'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;opacity:.38">'
	) + _decor_plantes("#2e5739", "#4f8a5b")                                 # Racines et fougères de crypte (jamais vide).
	info_b1 = (                                                              # Fiche courte du Boss 1 à gauche.
		f'<div style="width:230px;flex-shrink:0">'
		f'<div style="font-size:13px;font-weight:700;color:{f.OR2}">1. L\'Automate Gardien</div>'
		f'<div style="font-size:11px;color:#d6d0c4;margin-top:2px">Crypte des Racines · Nv 5 · Terre · ~105 PV</div>'
		f'<div style="font-size:10px;color:#b8b0a0;margin-top:3px">Base 03_scenario · <b>Phases : proposé par Claude</b></div>'
		f'</div>'
	)
	v_b1_p1 = _vignette_phase(f"automate_{lettre}_p1.png", "Phase 1 (100→50%)", leg_b1[0], 295) # Vignette Phase 1 Automate.
	v_b1_p2 = _vignette_phase(f"automate_{lettre}_p2.png", "Phase 2 (50→0%)", leg_b1[1], 295)  # Vignette Phase 2 Automate.
	ligne_b1 = (                                                             # Conteneur horizontal du Boss 1.
		f'<div style="position:absolute;left:16px;right:16px;top:52px;height:148px;'
		f'background:#232825;border:1px solid {f.BORD};border-radius:10px;overflow:hidden;'
		f'display:flex;align-items:center;justify-content:space-between;padding:0 14px">'
		f'{fond_b1}<div style="position:relative;display:flex;align-items:center;gap:14px;width:100%">{info_b1}{v_b1_p1}{v_b1_p2}</div>'
		f'</div>'
	)
	# --- Bandeau Boss 2 : La Reine des Rats (Le Puits aux Rats, 2 phases, avec Lysa) ---
	fond_b2 = _decor_plantes("#385b32", "#6a8e4e")                           # Mousses, herbes d'égout et flaques (jamais vide).
	sbires = (                                                               # Deux petits rats corrompus + Lysa en miniature sur la vignette P1.
		'<img src="images/boss_ch1_a/rat_sbire.png" alt="Sbire 1" style="position:absolute;left:-6px;bottom:0;width:30px;height:30px;image-rendering:pixelated">'
		'<img src="images/boss_ch1_a/rat_sbire.png" alt="Sbire 2" style="position:absolute;right:-6px;bottom:0;width:30px;height:30px;image-rendering:pixelated">'
	)
	lysa_min = (                                                             # Affiche Lysa en binôme sur la fiche du Boss 2.
		'<img src="images/boss_ch1_a/lysa_alliee.png" alt="Lysa" style="width:36px;height:36px;image-rendering:pixelated;vertical-align:middle;margin-right:6px">'
	)
	info_b2 = (                                                              # Fiche courte du Boss 2 à gauche.
		f'<div style="width:230px;flex-shrink:0">'
		f'<div style="font-size:13px;font-weight:700;color:{f.OR2}">2. La Reine des Rats</div>'
		f'<div style="font-size:11px;color:#d6d0c4;margin-top:2px">{lysa_min}Puits aux Rats · avec Lysa · Nv 6 · Ombre · ~130 PV</div>'
		f'<div style="font-size:10px;color:#b8b0a0;margin-top:2px">Base 03_scenario · <b>Phases : proposé par Claude</b></div>'
		f'</div>'
	)
	v_b2_p1 = _vignette_phase(f"reine_{lettre}_p1.png", "Phase 1 (100→50%)", leg_b2[0], 295, sbires) # Vignette Phase 1 Reine.
	v_b2_p2 = _vignette_phase(f"reine_{lettre}_p2.png", "Phase 2 (50→0%)", leg_b2[1], 295)          # Vignette Phase 2 Reine.
	ligne_b2 = (                                                             # Conteneur horizontal du Boss 2.
		f'<div style="position:absolute;left:16px;right:16px;top:208px;height:148px;'
		f'background:#261f2b;border:1px solid {f.BORD};border-radius:10px;overflow:hidden;'
		f'display:flex;align-items:center;justify-content:space-between;padding:0 14px">'
		f'{fond_b2}<div style="position:relative;display:flex;align-items:center;gap:14px;width:100%">{info_b2}{v_b2_p1}{v_b2_p2}</div>'
		f'</div>'
	)
	# --- Bandeau Boss 3 : Le Gardien des Chants (La Mine Chantante, 3 phases, avec Sept) ---
	fond_b3 = _decor_plantes("#2c5452", "#5ec4d6")                           # Mousses minérales et cristaux bleus (jamais vide).
	info_b3 = (                                                              # Fiche courte du Boss 3 à gauche.
		f'<div style="width:196px;flex-shrink:0">'
		f'<div style="font-size:13px;font-weight:700;color:{f.OR2}">3. Gardien des Chants</div>'
		f'<div style="font-size:11px;color:#d6d0c4;margin-top:2px">Mine Chantante · avec Sept · Nv 8 · Terre · ~175 PV</div>'
		f'<div style="font-size:10px;color:#b8b0a0;margin-top:3px">Base 03_scenario · <b>Phases : proposé par Claude</b></div>'
		f'</div>'
	)
	v_b3_p1 = _vignette_phase(f"gardien_{lettre}_p1.png", "Phase 1 (100→65%)", leg_b3[0], 218) # Vignette Phase 1 Gardien.
	v_b3_p2 = _vignette_phase(f"gardien_{lettre}_p2.png", "Phase 2 (65→30%)", leg_b3[1], 218)  # Vignette Phase 2 Gardien.
	v_b3_p3 = _vignette_phase(f"gardien_{lettre}_p3.png", "Phase 3 (30→0%)", leg_b3[2], 218)   # Vignette Phase 3 Gardien.
	ligne_b3 = (                                                             # Conteneur horizontal du Boss 3.
		f'<div style="position:absolute;left:16px;right:16px;top:364px;height:152px;'
		f'background:#1f2833;border:1px solid {f.BORD};border-radius:10px;overflow:hidden;'
		f'display:flex;align-items:center;justify-content:space-between;padding:0 14px">'
		f'{fond_b3}<div style="position:relative;display:flex;align-items:center;gap:10px;width:100%">{info_b3}{v_b3_p1}{v_b3_p2}{v_b3_p3}</div>'
		f'</div>'
	)
	pied = (                                                                 # Rappel discret en bas de la maquette.
		'<div style="position:absolute;left:16px;right:16px;bottom:4px;text-align:center;font-size:11px;color:#a89c80">'
		'Règles d\'Issouf : cartes jamais vides (plantes et décor partout) · grandes villes en 2-3 quartiers · rues larges'
		'</div>'
	)
	return f.ecran(entete + ligne_b1 + ligne_b2 + ligne_b3 + pied, "#14121c", voile=False) # Assemble l'écran 960 x 540.


# Renvoie la page « Les boss 1 à 3 (Automate, Reine des Rats, Gardien des Chants) » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Une seule page avec trois propositions A, B, C mélangeables.
		"id": "boss_ch1_a",                                                  # Identifiant unique de la page dans le site des choix.
		"nom": "Boss 1 à 3 (Ch. 1)",                                         # Titre court dans l'onglet et la liste.
		"titre": "Les boss 1 à 3 (Automate, Reine des Rats, Gardien des Chants)", # Grand titre affiché en haut de la page.
		"intro": (                                                           # Résumé fidèle à bible/ch1_bestiaire.md section 8 et aux règles d'Issouf.
			"Section 8 du bestiaire : les 3 premiers boss du Chapitre 1 et toutes leurs phases en images (vrais sprites LPC et capture de la Crypte). "
			"Proposé par Claude : les phases de combat (2 pour l'Automate et la Reine, 3 pour le Gardien) et les notes de mise en scène. "
			"Règles d'Issouf appliquées : villages et cartes jamais vides (plantes et décor partout), grandes villes (Hautegarde, Pierrelune) "
			"découpées en 2 ou 3 quartiers aux rues larges, et propositions A, B, C qu'on peut mélanger boss par boss."
		),
		"choisir": [                                                         # Les trois propositions A, B, C à départager ou mélanger.
			p(
				"A",
				"Piste A : Fidèle aux tons naturels du bestiaire",
				"Automate en pierre grise puis yeux bleus, Reine des Rats brun-gris sur son trône avec 2 sbires, "
				"et Gardien des Chants en cristal bleu-blanc qui vibre puis se fissure. Phases et notes : proposé par Claude.",
				_maquette(
					"A",
					(
						"Épreuve du seuil : rythme régulier, coups lourds télégraphiés (Parade).",
						"Surcharge des glyphes : yeux bleus, 2 coups vifs puis s'essouffle 1 tour.",
					),
					(
						"Trône d'ordures : 2 Rats corrompus devant, nuées à distance (tirs de Lysa).",
						"Rage des canaux : bondit devant, coups rapides et poison fréquent.",
					),
					(
						"Murmure minéral : coque cristal, faible Eau/Plante.",
						"Chant dissonant : salle vibre, Défense utile.",
						"Fissure finale : coque éclate, frappe fort.",
					),
				),
			),
			p(
				"B",
				"Piste B : Contrastes forts et éléments bien visibles",
				"Automate en bronze doré très lisible sur la Crypte sombre, Reine des Rats teintée Ombre violette "
				"pour rappeler sa faiblesse Lumière, et Gardien en argile et quartz rose de Pierrelune. Phases : proposé par Claude.",
				_maquette(
					"B",
					(
						"Bronze antique : garde haute, apprend Défense et Parade.",
						"Surcharge cyan vif : double frappe rapide avant pause.",
					),
					(
						"Ombre des canaux : protégée par 2 sbires, faible Lumière.",
						"Rage violette : bondit en avant, morsures empoisonnées.",
					),
					(
						"Argile & quartz : réduit coups physiques.",
						"Onde dorée : dégâts en fin de tour.",
						"Cœur brisé : défense basse, coup ultime.",
					),
				),
			),
			p(
				"C",
				"Piste C : Ambiance minérale sombre et créatures pâles",
				"Automate de pierre froide bleutée, Reine albinos pâle très visible dans le Puits aux Rats, "
				"et Gardien d'obsidienne sombre à veines turquoise. Phases et notes : proposé par Claude.",
				_maquette(
					"C",
					(
						"Pierre froide : teste le porteur du Système sans haine.",
						"Glyphes bleus : enchaîne deux coups puis s'ouvre.",
					),
					(
						"Reine pâle : très lisible dans le noir, nuées à distance.",
						"Fureur pâle : bondit devant, achevée par Lysa.",
					),
					(
						"Obsidienne : coque sombre très dure.",
						"Veines cyan : résonance sur tout le groupe.",
						"Fissure ardente : éclate puis s'effondre.",
					),
				),
			),
		],
	}]
