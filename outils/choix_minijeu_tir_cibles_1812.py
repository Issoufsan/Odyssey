# choix_minijeu_tir_cibles_1812.py : maquettes du 18/12 pour « Mini-jeu : Le Tir sur Cibles de Lysa » (propositions A, B, C).

import html                                                                  # Pour protéger les textes affichés dans les cartes HTML.
import fabriquer_choix as f                                                  # Couleurs, icônes, sprites et gabarits communs du site des choix.

DOSSIER_DEST = f.IMAGES / "minijeu_tir_cibles"                               # Dossier cible des images copiées ou découpées pour cette page.
CAPTURE_FOND = f.RACINE / "captures" / "jour_lisiere_vieux_chene.png"        # Vraie capture forestière du jeu (plantes et arbres partout).

NOIR = "#120f1a"                                                             # Fond opaque des fenêtres (StyleMenu.NOIR).
FOND = "rgba(18, 15, 26, 0.92)"                                              # Fond légèrement transparent (StyleMenu.FOND).
VOILE = "rgba(10, 7, 16, 0.38)"                                              # Voile léger pour garder le sentier forestier bien visible.
BORD_OR = "#dab867"                                                          # Bord doré d'une fenêtre (StyleMenu.BORD_OR).
OR = "#f2cc73"                                                               # Or vif des titres et du choix actif (StyleMenu.OR_VIF).
CASE = "#1c1726"                                                             # Fond d'une case ou d'un bouton (StyleMenu.CASE).
CASE_VIVE = "#251d33"                                                        # Fond d'une case sélectionnée (StyleMenu.CASE_VIVE).
BORD = "#3d3350"                                                             # Bord discret d'une case (StyleMenu.BORD).
TEXTE = "#ebe6d9"                                                            # Texte principal (StyleMenu.TEXTE).
TEXTE_PALE = "#b3a9c2"                                                       # Texte secondaire (StyleMenu.TEXTE_PALE).
VERT = "#9ee88c"                                                             # Vert des repères positifs et cibles touchées (StyleMenu.VERT).
ROUGE = "#e05a5a"                                                            # Rouge pour le viseur actif ou une cible manquée.

ICONES_A_COPIER = (                                                          # Vraies icônes RPG du jeu utilisées dans les maquettes.
	"W_Bow01",                                                               # Arc court de cuir usé de Lysa.
	"I_C_Meat",                                                              # Ration sèche d'éclaireur (récompense du mini-jeu).
	"I_Clock",                                                               # Chrono du tir sur cibles.
	"I_C_Nut",                                                               # Pomme de pin / fruit sec pour représenter les 5 cibles.
)

CIBLES_POSITIONS = (                                                         # Les 5 pommes de pin suspendues à des branches (x, y, touchee, mobile).
	(175, 138, True, "oscille doucement"),                                   # Cible 1 déjà touchée à gauche.
	(325, 108, True, "oscille doucement"),                                   # Cible 2 déjà touchée en haut à gauche.
	(485, 148, False, "viseur dessus"),                                      # Cible 3 en plein milieu, visée en cours.
	(635, 114, False, "glisse à droite"),                                    # Cible 4 mobile vers la droite.
	(765, 152, False, "oscille au vent"),                                    # Cible 5 mobile à droite.
)


# Copie les vraies images du jeu (capture, icônes, flèche) et découpe les sprites LPC de Lysa, Sept et du Héros.
def images() -> None:
	DOSSIER_DEST.mkdir(parents=True, exist_ok=True)                          # Crée le dossier cible s'il n'existe pas encore.
	if CAPTURE_FOND.exists():                                                # Vérifie que la capture du sentier forestier existe.
		(DOSSIER_DEST / "fond_sentier.png").write_bytes(CAPTURE_FOND.read_bytes())   # Copie le fond du jeu vers le site des choix.
	fleche = f.LPC / "armes" / "arc" / "fleche.png"                          # Chemin de la vraie flèche LPC du jeu.
	if fleche.exists():                                                      # Vérifie que le sprite de la flèche existe.
		(DOSSIER_DEST / "fleche.png").write_bytes(fleche.read_bytes())       # Copie la flèche vers images/minijeu_tir_cibles/.
	for nom in ICONES_A_COPIER:                                              # Parcourt les icônes RPG nécessaires à la page.
		src = f.ICONES_JEU / f"{nom}.png"                                    # Chemin source dans le pack d'icônes du jeu.
		if src.exists():                                                     # Vérifie que l'icône existe bien avant copie.
			(DOSSIER_DEST / f"{nom}.png").write_bytes(src.read_bytes())      # Copie l'icône nette vers images/minijeu_tir_cibles/.
	f.sprite_dossier(f.LPC / "personnages" / "hero1" / "standard" / "idle", DOSSIER_DEST / "heros_dos.png", 0, 128)   # Héros de dos (rangée 0).
	f.sprite_dossier(f.LPC / "personnages" / "pnj" / "lysa" / "standard" / "walk", DOSSIER_DEST / "lysa_dos.png", 0, 128)   # Lysa de dos (rangée 0).
	f.sprite_dossier(f.LPC / "personnages" / "pnj" / "lysa" / "standard" / "walk", DOSSIER_DEST / "lysa_cote.png", 3, 128)   # Lysa de profil (rangée 3).
	f.sprite_dossier(f.LPC / "personnages" / "pnj" / "sept" / "standard" / "walk", DOSSIER_DEST / "sept_face.png", 2, 128)   # Sept de face (rangée 2).


# Renvoie une balise image pixelisée vers un fichier copié dans images/minijeu_tir_cibles/.
def _img(nom_fichier: str, style: str = "") -> str:
	return (                                                                 # Image sans flou de mise à l'échelle.
		f'<img src="images/minijeu_tir_cibles/{nom_fichier}" alt="" '
		f'style="image-rendering:pixelated;{style}">'
	)


# Renvoie une balise image carrée pour une icône RPG copiée dans images/minijeu_tir_cibles/.
def _icone(nom: str, taille: int = 24) -> str:
	return _img(f"{nom}.png", f"width:{taille}px;height:{taille}px;flex-shrink:0")   # Garde l'aspect carré pixelisé.


# Renvoie le fond forestier du jeu en 960 x 540 recouvert d'un voile léger et des éléments de scène.
def _decor(contenu: str) -> str:
	fond_img = (                                                             # Vraie capture forestière étirée dans le cadre 960 x 540.
		'<img src="images/minijeu_tir_cibles/fond_sentier.png" alt="Sentier forestier" '
		'style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;image-rendering:pixelated">'
	)
	voile = f'<div style="position:absolute;inset:0;background:{VOILE}"></div>'   # Voile léger pour faire ressortir cibles et ATH.
	return f.ecran(fond_img + voile + contenu, NOIR, voile=False)          # Assemble l'écran 960 x 540 sans double voile.


# Dessine le bandeau de score, chrono et statut en haut de l'écran.
def _bandeau_score(variante: str, touches: int = 2, total: int = 5, temps: str = "18 s") -> str:
	pastilles = "".join(                                                     # Affiche les 5 pommes de pin (vertes si touchées).
		f'<div style="width:28px;height:28px;border-radius:6px;display:flex;align-items:center;justify-content:center;'
		f'background:{CASE_VIVE if i < touches else NOIR};border:2px solid {VERT if i < touches else BORD}">'
		f'{_icone("I_C_Nut", 20)}</div>'
		for i in range(total)
	)
	return (                                                                 # Barre supérieure façon StyleMenu avec score et chrono.
		f'<div style="position:absolute;left:24px;right:24px;top:16px;padding:8px 14px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;'
		f'display:flex;justify-content:space-between;align-items:center;gap:12px">'
		f'<div style="display:flex;align-items:center;gap:10px">'
		f'{_icone("W_Bow01", 28)}'
		f'<div><b style="font-size:15px;color:{OR}">Le Tir sur Cibles de Lysa</b>'
		f'<div style="font-size:11px;color:{TEXTE_PALE}">{html.escape(variante)} · proposé par Claude</div></div></div>'
		f'<div style="display:flex;align-items:center;gap:6px">{pastilles}'
		f'<span style="margin-left:6px;font-size:14px;font-weight:700;color:{VERT}">{touches} / {total}</span></div>'
		f'<div style="display:flex;align-items:center;gap:6px;padding:4px 10px;'
		f'background:{CASE};border:1px solid {BORD_OR};border-radius:6px;color:{OR};font-size:14px;font-weight:700">'
		f'{_icone("I_Clock", 18)}{html.escape(temps)}</div></div>'
	)


# Dessine une pomme de pin suspendue à une branche par une ficelle, avec flèche de mouvement si elle bouge.
def _cible(x: int, y: int, touchee: bool, note: str, avec_fleches_mouvement: bool = True) -> str:
	bord = VERT if touchee else OR                                           # Vert si déjà touchée, or si encore active.
	opacite = "0.55" if touchee else "1"                                     # Légèrement estompée une fois touchée.
	mouv = "" if not avec_fleches_mouvement or touchee else (                # Petites flèches latérales pour montrer le balancement.
		f'<div style="position:absolute;left:-16px;top:14px;font-size:12px;color:{OR};font-weight:700">◀</div>'
		f'<div style="position:absolute;right:-16px;top:14px;font-size:12px;color:{OR};font-weight:700">▶</div>'
	)
	etat_badge = (                                                           # Étiquette discrète sous la cible.
		f'<span style="color:{VERT}">Touchée !</span>' if touchee
		else f'<span style="color:{TEXTE}">{html.escape(note)}</span>'
	)
	return (                                                                 # Cible suspendue à une branche avec ficelle et pomme de pin.
		f'<div style="position:absolute;left:{x - 24}px;top:{y - 44}px;width:48px;opacity:{opacite}">'
		f'<div style="width:2px;height:36px;background:{BORD_OR};margin:0 auto"></div>'
		f'<div style="position:relative;width:44px;height:44px;margin:0 auto;border-radius:50%;'
		f'background:{NOIR};border:2px solid {bord};display:flex;align-items:center;justify-content:center">'
		f'{_icone("I_C_Nut", 28)}{mouv}</div>'
		f'<div style="margin-top:4px;text-align:center;font-size:10px;background:{FOND};'
		f'border:1px solid {BORD};border-radius:4px;padding:1px 4px;white-space:nowrap">{etat_badge}</div></div>'
	)


# Dessine l'encart discret de Sept qui compte les points en bas à droite.
def _sept_compteur(replique: str) -> str:
	return (                                                                 # Portrait de Sept + bulle de décompte des points.
		f'<div style="position:absolute;right:24px;bottom:18px;display:flex;align-items:flex-end;gap:10px;'
		f'background:{FOND};border:2px solid {BORD_OR};border-radius:8px;padding:8px 12px;max-width:320px">'
		f'{_img("sept_face.png", "width:56px;height:56px;flex-shrink:0")}'
		f'<div><div style="font-size:12px;font-weight:700;color:{OR}">Sept (arbitre)</div>'
		f'<div style="font-size:12px;color:{TEXTE};line-height:1.3">{html.escape(replique)}</div></div></div>'
	)


# Dessine la proposition A : viseur libre à la souris sur cibles qui se balancent au vent.
def _maquette_a() -> str:
	cibles = "".join(                                                        # Place les 5 pommes de pin suspendues.
		_cible(x, y, ok, note) for x, y, ok, note in CIBLES_POSITIONS
	)
	viseur = (                                                               # Réticule doré centré sur la cible 3.
		f'<div style="position:absolute;left:453px;top:118px;width:64px;height:64px;'
		f'border:2px dashed {ROUGE};border-radius:50%;display:flex;align-items:center;justify-content:center">'
		f'<div style="width:10px;height:10px;border-radius:50%;background:{ROUGE}"></div></div>'
	)
	tireurs = (                                                              # Héros de dos prêt à tirer et Lysa de profil qui observe.
		f'<div style="position:absolute;left:420px;bottom:22px;display:flex;align-items:flex-end;gap:16px">'
		f'{_img("heros_dos.png", "width:86px;height:86px")}'
		f'{_img("lysa_cote.png", "width:82px;height:82px")}</div>'
	)
	aide = (                                                                 # Rappel des touches en bas à gauche.
		f'<div style="position:absolute;left:24px;bottom:18px;background:{FOND};border:1px solid {BORD};'
		f'border-radius:6px;padding:7px 11px;font-size:12px;color:{TEXTE_PALE}">'
		f'<b style="color:{OR}">Souris</b> : viser · <b style="color:{OR}">Clic</b> : tirer · '
		f'<b style="color:{OR}">Échap</b> : quitter</div>'
	)
	return _decor(_bandeau_score("A : Viseur libre à la souris") + cibles + viseur + tireurs + aide + _sept_compteur("« Deux touchées ! Encore trois avant le bip ! »"))


# Dessine la proposition B : barre de visée glissante au clavier (E / Espace) avec cibles mobiles.
def _maquette_b() -> str:
	cibles = "".join(                                                        # Place les 5 pommes de pin sur une ligne de tir claire.
		_cible(x, 155, ok, note) for x, _, ok, note in CIBLES_POSITIONS
	)
	rail = (                                                                 # Rail horizontal gradué avec curseur de visée qui glisse.
		f'<div style="position:absolute;left:130px;right:130px;top:258px;height:22px;'
		f'background:{NOIR};border:2px solid {BORD_OR};border-radius:11px;display:flex;align-items:center">'
		f'<div style="position:absolute;left:46%;width:14%;height:100%;background:rgba(158,232,140,0.28);'
		f'border-left:2px solid {VERT};border-right:2px solid {VERT}"></div>'
		f'<div style="position:absolute;left:50%;top:-7px;width:6px;height:32px;background:{ROUGE};border-radius:3px"></div>'
		f'</div>'
		f'<div style="position:absolute;left:340px;top:288px;background:{FOND};border:1px solid {BORD_OR};'
		f'border-radius:6px;padding:4px 10px;font-size:12px;color:{OR}">'
		f'Appuie sur <b>E</b> ou <b>Espace</b> quand le curseur est dans la zone verte !</div>'
	)
	lysa_tireuse = (                                                         # Lysa de dos (chef d'équipe) qui tire à l'arc.
		f'<div style="position:absolute;left:436px;bottom:22px;display:flex;align-items:flex-end;gap:10px">'
		f'{_img("lysa_dos.png", "width:88px;height:88px")}'
		f'{_img("fleche.png", "width:34px;height:34px;transform:rotate(-90deg)")}</div>'
	)
	aide = (                                                                 # Rappel des touches clavier en bas à gauche.
		f'<div style="position:absolute;left:24px;bottom:18px;background:{FOND};border:1px solid {BORD};'
		f'border-radius:6px;padding:7px 11px;font-size:12px;color:{TEXTE_PALE}">'
		f'<b style="color:{OR}">E / Espace</b> : décocher au bon moment · <b style="color:{OR}">1 bouton</b></div>'
	)
	return _decor(_bandeau_score("B : Barre glissante au clavier", touches=3, temps="14 s") + cibles + rail + lysa_tireuse + aide + _sept_compteur("« Trois sur cinq, Lysa ! Continue comme ça ! »"))


# Dessine la proposition C : vue de tir avec flèche en vol et encart final de score et récompense.
def _maquette_c() -> str:
	cibles = "".join(                                                        # Les 5 cibles toutes touchées sauf la dernière en vol.
		_cible(x, y, i < 4, "dernier tir", avec_fleches_mouvement=False)
		for i, (x, y, _, _) in enumerate(CIBLES_POSITIONS)
	)
	fleche_vol = (                                                           # Vraie flèche LPC qui file vers la 5e cible.
		f'<div style="position:absolute;left:640px;top:220px;transform:rotate(-35deg)">'
		f'{_img("fleche.png", "width:42px;height:42px")}</div>'
	)
	bilan = (                                                                # Encart compact de score final et récompense (Ration + Affinité Lysa).
		f'<div style="position:absolute;left:275px;top:255px;width:410px;background:{FOND};'
		f'border:2px solid {BORD_OR};border-radius:8px;padding:14px 16px;display:flex;flex-direction:column;gap:8px">'
		f'<div style="display:flex;justify-content:space-between;align-items:center">'
		f'<b style="font-size:16px;color:{OR}">Halte réussie : 5 / 5 cibles !</b>'
		f'<span style="font-size:12px;color:{VERT};font-weight:700">Chrono : 11 s</span></div>'
		f'<div style="display:flex;align-items:center;gap:10px;background:{CASE};border:1px solid {BORD};'
		f'border-radius:6px;padding:8px 10px">'
		f'{_icone("I_C_Meat", 32)}'
		f'<div><div style="font-size:13px;font-weight:700;color:{TEXTE}">+1 Ration sèche d\'éclaireur</div>'
		f'<div style="font-size:12px;color:{VERT}">+ Affinité avec Lysa ↑</div></div></div></div>'
	)
	tireurs = (                                                              # Héros et Lysa en bas à gauche devant l'encart.
		f'<div style="position:absolute;left:28px;bottom:18px;display:flex;align-items:flex-end;gap:10px">'
		f'{_img("heros_dos.png", "width:80px;height:80px")}'
		f'{_img("lysa_cote.png", "width:78px;height:78px")}</div>'
	)
	return _decor(_bandeau_score("C : Score final et récompense", touches=5, temps="11 s") + cibles + fleche_vol + bilan + tireurs + _sept_compteur("« Cinq sur cinq ! Pas mal du tout ! »"))


# Construit la fiche récapitulative de la bible sous la maquette (avec mention « proposé par Claude »).
def _fiche_bible() -> str:
	return (                                                                 # Encart déplié rappelant la section exacte de la bible.
		f'<details open style="margin-top:12px;background:{NOIR};border:1px solid {BORD_OR};'
		f'border-radius:8px;padding:10px 14px;color:{TEXTE}">'
		f'<summary style="cursor:pointer;font-size:14px;font-weight:700;color:{OR}">'
		f'Fiche bible : 6. Le Tir sur Cibles de Lysa (proposé par Claude)</summary>'
		f'<div style="margin-top:8px;display:grid;grid-template-columns:repeat(auto-fit,minmax(210px,1fr));gap:10px;font-size:13px">'
		f'<div style="background:{CASE};border:1px solid {BORD};border-radius:6px;padding:8px 10px">'
		f'<b style="color:{OR}">Lieu</b><div style="color:{TEXTE_PALE}">Sentier forestier entre Hautegarde et Valcreux (Acte III, avec Lysa et Sept).</div></div>'
		f'<div style="background:{CASE};border:1px solid {BORD};border-radius:6px;padding:8px 10px">'
		f'<b style="color:{OR}">Règle (proposé par Claude)</b><div style="color:{TEXTE_PALE}">5 pommes de pin suspendues à des branches, à toucher avant la fin du chrono pendant que Sept compte les points.</div></div>'
		f'<div style="background:{CASE};border:1px solid {BORD};border-radius:6px;padding:8px 10px">'
		f'<b style="color:{OR}">Récompense (proposé par Claude)</b><div style="color:{TEXTE_PALE}">1 Ration sèche d\'éclaireur + gain d\'affinité avec Lysa. Difficulté : Facile.</div></div>'
		f'</div></details>'
	)


# Assemble la maquette 960 x 540 et la fiche récapitulative de la bible.
def _vue_complete(maquette: str) -> str:
	cadre = f'<div class="cadre"><div class="echelle">{maquette}</div></div>'   # Réduit l'écran 960 x 540 à la page.
	return cadre + _fiche_bible()                                            # Place la fiche bible juste en dessous.


# Renvoie la page « Mini-jeu : Le Tir sur Cibles de Lysa » pour le site des choix.
def pages() -> list:
	p = f.proposition                                                        # Raccourci vers le gabarit commun d'une proposition.
	return [{                                                                # Page unique avec les trois propositions A, B, C.
		"id": "minijeu_tir_cibles",                                          # Clé unique de la page dans le site des choix.
		"nom": "Mini-jeu : Tir sur cibles",                                  # Nom court dans la liste du site.
		"titre": "Mini-jeu : Le Tir sur Cibles de Lysa",                     # Grand titre en haut de la page.
		"intro": (                                                           # Explication claire du mini-jeu et de son origine.
			"Mini-jeu de l'Acte III (proposé par Claude dans bible/ch1_secrets_minijeux.md) : "
			"sur un sentier forestier dense entre Hautegarde et Valcreux, Lysa suspend 5 pommes de pin "
			"mobiles à des branches. Le héros (ou Lysa si elle est chef d'équipe) tire avant la fin du chrono "
			"pendant que Sept compte les points. Tu peux mélanger les propositions A, B et C."
		),
		"choisir": [                                                         # Les trois façons de jouer et d'afficher le tir sur cibles.
			p(
				"A",
				"Viseur libre à la souris + cibles mobiles",
				"Ce qui est bien : viser directement chaque pomme de pin qui se balance donne de vraies sensations d'arc. "
				"Ce qui est moins bien : demande d'utiliser la souris (ou un curseur au clavier).",
				_vue_complete(_maquette_a()),
			),
			p(
				"B",
				"Barre glissante au clavier (un seul bouton)",
				"Ce qui est bien : ultra simple à jouer au clavier (E ou Espace quand le curseur passe dans le vert). "
				"Ce qui est moins bien : moins libre qu'un vrai viseur sur les branches.",
				_vue_complete(_maquette_b()),
			),
			p(
				"C",
				"Tir direct + encart de score et récompense",
				"Ce qui est bien : montre clairement la flèche qui part, le score final 5/5 et la récompense (Ration + Affinité Lysa). "
				"Ce qui est moins bien : l'encart de bilan prend du centre de l'écran à la fin.",
				_vue_complete(_maquette_c()),
			),
		],
	}]
