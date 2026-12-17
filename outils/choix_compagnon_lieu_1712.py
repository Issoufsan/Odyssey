# choix_compagnon_lieu_1712.py : maquettes du 17/12 pour « Où un compagnon t'attend » (propositions A, B, C).

import fabriquer_choix as f                                                  # Couleurs et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "compagnon_lieu"                                   # Dossier cible des captures copiées pour cette page.
CAPTURE_FOND = f.RACINE / "captures" / "jour_village_essai_sortie_VersCompagnons.png"   # Vraie capture du jeu utilisée comme fond.

NOIR = "#120f1a"                                                             # Fond opaque des fenêtres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.96)"                                              # Fond légèrement transparent (StyleMenu.FOND).
VOILE = "rgba(10, 7, 16, 0.68)"                                              # Voile sombre posé sur le jeu (StyleMenu.VOILE).
BORD_OR = "#dab867"                                                          # Bord doré d'une fenêtre (StyleMenu.BORD_OR).
OR = "#f2cc73"                                                               # Or vif des titres et du choix actif (StyleMenu.OR_VIF).
CASE = "#1c1726"                                                             # Fond d'une case ou d'un bouton (StyleMenu.CASE).
CASE_VIVE = "#251d33"                                                        # Fond d'une case sélectionnée (StyleMenu.CASE_VIVE).
BORD = "#3d3350"                                                             # Bord discret d'une case (StyleMenu.BORD).
TEXTE = "#ebe6d9"                                                            # Texte principal (StyleMenu.TEXTE).
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire (StyleMenu.TEXTE_PALE).
ETEINT = "#6b617c"                                                           # Texte d'un élément grisé ou verrouillé (StyleMenu.ETEINT).
VERT = "#9ee88c"                                                             # Vert des repères positifs (StyleMenu.VERT).


# Copie la capture de fond du jeu dans images/compagnon_lieu/.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	if CAPTURE_FOND.exists():                                                # Vérifie que la capture existe bien dans captures/.
		(DOSSIER_DEST / "fond_jeu.png").write_bytes(CAPTURE_FOND.read_bytes())   # Copie l'image vers le site des choix.


# Renvoie le fond du jeu en 960 x 540 recouvert du voile sombre.
def _decor(contenu: str) -> str:
	fond_img = (                                                             # Vraie capture du jeu étirée dans le cadre 960 x 540.
		'<img src="images/compagnon_lieu/fond_jeu.png" alt="Décor du jeu" '
		'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;image-rendering:pixelated">'
	)
	voile = f'<div style="position:absolute;inset:0;background:{VOILE}"></div>'   # Voile sombre derrière l'interface.
	return f.ecran(fond_img + voile + contenu, NOIR, voile=False)          # Assemble l'écran sans double voile.


# Renvoie un portrait pixélisé à la taille demandée.
def _portrait(chemin: str, taille: int, grise: bool = False) -> str:
	filtre = "filter:grayscale(75%) opacity(0.75);" if grise else ""         # Atténue le portrait quand le compagnon est absent.
	return (                                                                 # Balise image sans flou de mise à l'échelle.
		f'<img src="images/{chemin}" alt="" '
		f'style="width:{taille}px;height:{taille}px;image-rendering:pixelated;{filtre}">'
	)


# Dessine le bandeau de contexte en haut de l'image pour rappeler le menu du compagnon.
def _bandeau_contexte(texte: str) -> str:
	return (                                                                 # Bandeau discret en haut à gauche de l'écran.
		f'<div style="position:absolute;left:24px;top:18px;padding:6px 12px;'
		f'background:{FOND};border:1px solid {BORD};border-radius:6px;'
		f'font-size:13px;color:{TEXTE_PALE}">{texte}</div>'
	)


# Dessine la proposition A : choix du village directement dans la boîte de dialogue.
def _maquette_a() -> str:
	contexte = _bandeau_contexte("Menu compagnon (E) : Parler · Donner un objet · Attends ici · <b>Attends-moi à…</b> · Rentre · Au revoir")
	boutons = (                                                              # Liste des villages découverts sous forme de boutons de choix.
		("Valcreux", True),
		("La Lisière", False),
		("Champs et moulin", False),
		("Annuler", False),
	)
	liste = "".join(                                                         # Construit chaque bouton avec les couleurs du sac.
		f'<div style="padding:7px 12px;border-radius:5px;font-size:14px;'
		f'background:{CASE_VIVE if actif else CASE};'
		f'border:1px solid {OR if actif else BORD};'
		f'color:{OR if actif else TEXTE};font-weight:{"700" if actif else "400"}">'
		f'{"▸ " if actif else ""}{nom}</div>'
		for nom, actif in boutons
	)
	boite = (                                                                # Boîte de dialogue en bas de l'écran, style sac.
		f'<div style="position:absolute;left:48px;right:48px;bottom:24px;height:184px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:14px 18px;'
		f'display:grid;grid-template-columns:110px 1fr 240px;gap:16px;align-items:center">'
		f'<div style="display:flex;flex-direction:column;align-items:center;gap:4px;'
		f'background:{CASE};border:1px solid {BORD};border-radius:6px;padding:8px">'
		f'{_portrait("menus_1612/lysa_face.png", 80)}'
		f'<b style="font-size:14px;color:{OR}">Lysa</b></div>'
		f'<div><div style="font-size:17px;font-weight:700;color:{TEXTE};margin-bottom:8px">'
		f'« Où est-ce qu\'on se retrouve ? »</div>'
		f'<div style="font-size:13px;color:{TEXTE_PALE};line-height:1.45">'
		f'Seuls les villages déjà découverts apparaissent.<br>'
		f'Après ton choix, Lysa dit : <span style="color:{OR}">« On se retrouve là-bas. »</span></div></div>'
		f'<div style="display:flex;flex-direction:column;gap:6px">{liste}</div>'
		f'</div>'
	)
	return _decor(contexte + boite)                                          # Renvoie la scène A complète.


# Dessine un petit aperçu SVG du village de Valcreux pour la fiche de droite (maquette B).
def _dessin_valcreux() -> str:
	return (                                                                 # Petit dessin simple : puits en pierre et toits du village.
		'<svg viewBox="0 0 260 110" width="260" height="110" '
		'style="display:block;border-radius:6px;border:1px solid #3d3350;background:#3a5c32">'
		'<rect x="0" y="72" width="260" height="38" fill="#4f4232"/>'
		'<polygon points="24,52 60,24 96,52" fill="#a8452e"/>'
		'<rect x="32" y="52" width="56" height="26" fill="#d8c7a3"/>'
		'<polygon points="168,50 206,22 244,50" fill="#a8452e"/>'
		'<rect x="176" y="50" width="60" height="28" fill="#d8c7a3"/>'
		'<rect x="116" y="64" width="28" height="18" rx="3" fill="#8b8b96" stroke="#4a4a52" stroke-width="2"/>'
		'<line x1="120" y1="64" x2="120" y2="44" stroke="#6b4b2b" stroke-width="3"/>'
		'<line x1="140" y1="64" x2="140" y2="44" stroke="#6b4b2b" stroke-width="3"/>'
		'<polygon points="112,46 130,34 148,46" fill="#7a4e2d"/>'
		'</svg>'
	)


# Dessine la proposition B : petite fenêtre avec liste à gauche et fiche du lieu à droite.
def _maquette_b() -> str:
	contexte = _bandeau_contexte("Menu compagnon (E) · <b>Attends-moi à…</b>")
	lieux = (                                                                # Lieux déjà découverts affichés dans la colonne de gauche.
		("Valcreux", True),
		("La Lisière", False),
		("Champs et moulin", False),
	)
	liste = "".join(                                                         # Boutons de la liste de gauche.
		f'<div style="padding:10px 12px;border-radius:6px;font-size:15px;'
		f'background:{CASE_VIVE if actif else CASE};'
		f'border:1px solid {OR if actif else BORD};'
		f'color:{OR if actif else TEXTE};font-weight:{"700" if actif else "400"}">{nom}</div>'
		for nom, actif in lieux
	)
	fenetre = (                                                              # Petite fenêtre centrée aux couleurs du sac.
		f'<div style="position:absolute;left:150px;right:150px;top:92px;bottom:76px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:16px 18px;'
		f'display:flex;flex-direction:column;gap:12px">'
		f'<div style="display:flex;justify-content:space-between;align-items:center">'
		f'<b style="font-size:18px;color:{OR}">Attends-moi à…</b>'
		f'<span style="font-size:13px;color:{TEXTE_PALE}">Échap : annuler</span></div>'
		f'<div style="display:grid;grid-template-columns:220px 1fr;gap:14px;flex:1;min-height:0">'
		f'<div style="display:flex;flex-direction:column;gap:8px">{liste}</div>'
		f'<div style="background:{CASE};border:1px solid {BORD};border-radius:6px;padding:12px 14px;'
		f'display:flex;flex-direction:column;justify-content:space-between">'
		f'<div style="display:flex;flex-direction:column;gap:8px">'
		f'<b style="font-size:16px;color:{OR}">Valcreux</b>'
		f'{_dessin_valcreux()}'
		f'<div style="font-size:14px;color:{TEXTE}">Lysa t\'attendra près du puits.</div>'
		f'<div style="font-size:13px;color:{TEXTE_PALE}">Temps de marche : environ 1 min</div></div>'
		f'<div style="padding:9px 14px;text-align:center;border-radius:6px;'
		f'background:{CASE_VIVE};border:2px solid {OR};color:{OR};font-weight:700;font-size:14px">'
		f'On se retrouve là-bas</div>'
		f'</div></div></div>'
	)
	return _decor(contexte + fenetre)                                        # Renvoie la scène B complète.


# Dessine la proposition C : la carte du monde s'ouvre, les lieux découverts brillent et un cadre confirme.
def _maquette_c() -> str:
	fond_carte = (                                                           # Parchemin de la carte du monde dans le cadre StyleMenu.
		f'<div style="position:absolute;left:42px;right:42px;top:30px;bottom:30px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:12px;'
		f'display:flex;flex-direction:column;gap:8px">'
		f'<div style="display:flex;justify-content:space-between;align-items:center">'
		f'<b style="font-size:17px;color:{OR}">Carte du monde — Choisis où Lysa t\'attend</b>'
		f'<span style="font-size:13px;color:{TEXTE_PALE}">Cliquer un lieu brillant · Échap : retour</span></div>'
		f'<div style="position:relative;flex:1;border-radius:6px;border:2px solid #b8965c;'
		f'background:radial-gradient(circle at 50% 50%, #e8d5a8 55%, #b8965c 100%);overflow:hidden">'
	)
	routes = (                                                               # Traits de routes en pointillés sur le parchemin.
		'<svg viewBox="0 0 848 416" width="848" height="416" style="position:absolute;inset:0">'
		'<line x1="424" y1="78" x2="424" y2="332" stroke="#4a3520" stroke-width="3" stroke-dasharray="7 6"/>'
		'<line x1="424" y1="196" x2="710" y2="196" stroke="#8a7c66" stroke-width="3" stroke-dasharray="5 7"/>'
		'<path d="M 140 30 Q 220 180 185 390" fill="none" stroke="#5b8fb9" stroke-width="10" opacity="0.75"/>'
		'</svg>'
	)
	# Lieux sur la carte : les 3 découverts brillent en doré, le dernier est gris et non cliquable.
	rep_lisiere = (
		f'<div style="position:absolute;left:354px;top:44px;width:140px;text-align:center;'
		f'padding:6px 8px;background:{CASE};border:2px solid {OR};border-radius:6px;'
		f'box-shadow:0 0 12px rgba(242,204,115,0.6);color:{OR};font-size:13px;font-weight:700">La Lisière</div>'
	)
	rep_valcreux = (
		f'<div style="position:absolute;left:348px;top:174px;width:152px;text-align:center;'
		f'padding:8px 10px;background:{CASE_VIVE};border:2px solid {OR};border-radius:6px;'
		f'box-shadow:0 0 16px rgba(242,204,115,0.85);color:{OR};font-size:15px;font-weight:700">★ Valcreux</div>'
	)
	rep_champs = (
		f'<div style="position:absolute;left:338px;top:314px;width:172px;text-align:center;'
		f'padding:6px 8px;background:{CASE};border:2px solid {OR};border-radius:6px;'
		f'box-shadow:0 0 12px rgba(242,204,115,0.6);color:{OR};font-size:13px;font-weight:700">Champs et moulin</div>'
	)
	rep_inconnu = (
		f'<div style="position:absolute;left:640px;top:176px;width:140px;text-align:center;'
		f'padding:6px 8px;background:#3a3542;border:1px solid {ETEINT};border-radius:6px;'
		f'color:{TEXTE_PALE};font-size:13px">? ? ? (non découvert)</div>'
	)
	cadre_confirm = (                                                        # Petit cadre de confirmation aux couleurs du sac.
		f'<div style="position:absolute;right:24px;bottom:20px;width:270px;padding:12px 14px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;display:flex;flex-direction:column;gap:8px">'
		f'<b style="font-size:15px;color:{OR}">Envoyer Lysa à Valcreux ?</b>'
		f'<span style="font-size:13px;color:{TEXTE}">Elle t\'attendra sur la place du village.</span>'
		f'<div style="display:flex;gap:8px">'
		f'<div style="flex:1;padding:6px 8px;text-align:center;border-radius:5px;background:{CASE_VIVE};'
		f'border:1px solid {OR};color:{OR};font-size:13px;font-weight:700">On se retrouve là-bas</div>'
		f'<div style="padding:6px 10px;text-align:center;border-radius:5px;background:{CASE};'
		f'border:1px solid {BORD};color:{TEXTE_PALE};font-size:13px">Annuler</div>'
		f'</div></div>'
	)
	fin_carte = '</div></div>'                                               # Ferme la zone parchemin et le cadre principal.
	return _decor(fond_carte + routes + rep_lisiere + rep_valcreux + rep_champs + rep_inconnu + cadre_confirm + fin_carte)


# Dessine la 2e image commune : l'onglet Héros avec l'équipe en colonne à gauche et les compagnons absents marqués.
def _maquette_onglet_heros() -> str:
	onglets = "".join(                                                       # Bande d'onglets en haut, identique au jeu.
		f'<div style="padding:7px 20px;border-radius:6px 6px 0 0;font-size:15px;font-weight:700;'
		f'background:{NOIR if n == "Héros" else CASE};'
		f'border:2px solid {BORD_OR if n == "Héros" else BORD};border-bottom:0;'
		f'color:{OR if n == "Héros" else TEXTE_PALE}">{n}</div>'
		for n in ("Héros", "Système", "Journal", "Carte")
	)
	# Colonne de gauche : le chef actif + les compagnons absents marqués avec leur lieu.
	col_equipe = (
		f'<div style="display:flex;flex-direction:column;gap:8px">'
		f'<b style="font-size:14px;color:{OR}">Équipe</b>'
		f'<div style="background:{CASE_VIVE};border:2px solid {OR};border-radius:6px;padding:6px;text-align:center">'
		f'{_portrait("menus_1612/heros_face.png", 54)}'
		f'<div style="font-size:13px;font-weight:700;color:{OR}">Héros ★</div>'
		f'<div style="font-size:11px;color:{TEXTE_PALE}">Nv 1 · 60 / 60</div></div>'
		f'<div style="background:{CASE};border:1px solid {BORD};border-radius:6px;padding:6px;text-align:center">'
		f'{_portrait("menus_1612/lysa_face.png", 54, grise=True)}'
		f'<div style="font-size:13px;font-weight:700;color:{TEXTE_PALE}">Lysa</div>'
		f'<div style="font-size:11px;color:{OR}">Attend à Valcreux</div></div>'
		f'<div style="background:{CASE};border:1px solid {BORD};border-radius:6px;padding:6px;text-align:center">'
		f'{_portrait("personnages/sept_AB1.png", 54, grise=True)}'
		f'<div style="font-size:13px;font-weight:700;color:{TEXTE_PALE}">Sept</div>'
		f'<div style="font-size:11px;color:{TEXTE_PALE}">Rentré chez lui</div></div>'
		f'</div>'
	)
	# Zone centrale : portrait du héros, emplacements d'équipement et 3 plaques (Force, Défense, Esprit).
	plaques = "".join(
		f'<div style="background:{CASE};border:1px solid {BORD};border-radius:6px;padding:6px;text-align:center">'
		f'<img src="images/menus_1612/{ic}.png" alt="" style="width:22px;height:22px;image-rendering:pixelated">'
		f'<div style="font-size:16px;font-weight:700;color:{TEXTE}">{val}</div>'
		f'<div style="font-size:11px;color:{TEXTE_PALE}">{nom}</div></div>'
		for nom, val, ic in (("Force", 7, "W_Sword001"), ("Défense", 6, "bouclier_etoile"), ("Esprit", 5, "S_Buff03"))
	)
	col_milieu = (
		f'<div style="display:flex;flex-direction:column;gap:8px">'
		f'<div style="flex:1;background:{CASE};border:1px solid {BORD};border-radius:6px;display:flex;'
		f'flex-direction:column;align-items:center;justify-content:center;gap:6px">'
		f'{_portrait("menus_1612/heros_face.png", 160)}'
		f'<span style="font-size:12px;color:{TEXTE_PALE}">2 compagnons max peuvent suivre</span></div>'
		f'<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:6px">{plaques}</div>'
		f'</div>'
	)
	# Colonne de droite : besace 5 x 2 et fiche de l'état des compagnons.
	cases_sac = (
		("A_Armour01", ""), ("P_Red01", "3"), ("I_C_Bread", "9"), ("I_Leaf", "7"), ("", ""),
		("W_Dagger001", ""), ("", ""), ("", ""), ("", ""), ("", ""),
	)
	grille_sac = "".join(
		f'<div style="height:48px;position:relative;background:{CASE};border:1px solid {BORD};border-radius:5px;'
		f'display:flex;align-items:center;justify-content:center">'
		f'{f"<img src=images/menus_1612/{ic}.png alt= style=width:32px;height:32px;image-rendering:pixelated>" if ic else ""}'
		f'{f"<b style=position:absolute;right:4px;bottom:1px;font-size:11px;color:{TEXTE}>{nb}</b>" if nb else ""}</div>'
		for ic, nb in cases_sac
	)
	col_droite = (
		f'<div style="display:flex;flex-direction:column;gap:10px">'
		f'<div style="display:flex;justify-content:space-between;font-size:14px">'
		f'<b style="color:{OR}">Besace 4 / 10</b><span style="color:{OR}">0 pièces</span></div>'
		f'<div style="display:grid;grid-template-columns:repeat(5,1fr);gap:5px">{grille_sac}</div>'
		f'<div style="flex:1;background:{CASE};border:1px solid {BORD};border-radius:6px;padding:12px;'
		f'display:flex;flex-direction:column;justify-content:space-between;font-size:13px;line-height:1.45">'
		f'<div><b style="color:{OR};font-size:14px">Compagnons absents</b><br>'
		f'<span style="color:{TEXTE}">• Lysa : <b style="color:{OR}">Attend à Valcreux</b><br>'
		f'• Sept : <b style="color:{TEXTE_PALE}">Rentré chez lui</b></span></div>'
		f'<div style="color:{TEXTE_PALE}">Jamais de chiffre d\'affinité ni de secret ici.</div>'
		f'</div></div>'
	)
	fenetre = (                                                              # Cadre principal de l'onglet Héros.
		f'<div style="position:absolute;left:28px;right:28px;top:16px;bottom:18px;display:flex;flex-direction:column">'
		f'<div style="display:flex;justify-content:center;gap:6px">{onglets}</div>'
		f'<div style="flex:1;background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:14px;'
		f'display:grid;grid-template-columns:136px 1fr 296px;gap:12px;min-height:0">'
		f'{col_equipe}{col_milieu}{col_droite}</div></div>'
	)
	return _decor(fenetre)                                                   # Renvoie la vue complète de l'onglet Héros.


# Assemble les deux images (choix du lieu puis onglet Héros) pour une proposition.
def _deux_images(maquette_choix: str) -> str:
	cadre = lambda e: f'<div class="cadre"><div class="echelle">{e}</div></div>'   # Réduit chaque écran 960 x 540 à la largeur de la page.
	return (                                                                 # Affiche les deux maquettes l'une sous l'autre.
		cadre(maquette_choix)
		+ '<p style="margin:12px 0 6px;font-size:14px"><b>Ensuite dans l\'onglet Héros :</b></p>'
		+ cadre(_maquette_onglet_heros())
	)


# Renvoie la page « Où un compagnon t'attend » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C.
		"id": "compagnon_lieu",                                              # Clé unique de la page dans le site des choix.
		"nom": "Où un compagnon t'attend",                                   # Nom court dans la liste du site.
		"titre": "Où un compagnon t'attend",                                 # Grand titre en haut de la page.
		"intro": (                                                           # Rappel court du contexte et des règles déjà décidées.
			"Quand tu parles à un compagnon (E), le menu propose : Parler, Donner un objet, Attends ici, "
			"Attends-moi à…, Rentre, Au revoir. « Rentre » le renvoie chez lui sans rien choisir. "
			"Pour « Attends-moi à… », seuls les villages déjà découverts sont proposés (2 compagnons max te suivent)."
		),
		"choisir": [                                                         # Les trois façons de choisir le lieu.
			p(
				"A",
				"Dans la boîte de dialogue",
				"Ce qui est bien : le plus simple, rien de nouveau à ouvrir, les boutons ressemblent aux dialogues du jeu. "
				"Ce qui est moins bien : la liste s'allonge quand beaucoup de villages sont découverts.",
				_deux_images(_maquette_a()),
			),
			p(
				"B",
				"Une petite fenêtre avec fiche du lieu",
				"Ce qui est bien : clair et joli, montre un aperçu du village, l'endroit exact (« près du puits ») et le temps de marche. "
				"Ce qui est moins bien : une fenêtre de plus à entretenir, séparée de la carte.",
				_deux_images(_maquette_b()),
			),
			p(
				"C",
				"Sur la carte du monde",
				"Issouf a demandé le 16/12 de pouvoir choisir le lieu depuis la carte. "
				"Ce qui est bien : on voit tout de suite où est chaque village découvert (les autres restent gris) et on confirme dans un petit cadre. "
				"Ce qui est moins bien : ouvre toute la carte, un clic de plus pour confirmer.",
				_deux_images(_maquette_c()),
			),
		],
	}]
