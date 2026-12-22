# choix_points_compagnons_2212.py : maquettes du 22/12 pour « Points des compagnons » (propositions A, B, C).

import fabriquer_choix as f                                                  # Gabarits communs du site des choix.
import choix_compagnon_lieu_1712 as cl                                       # Réutilise _decor, _portrait et les couleurs du jeu.

BLEU_SYS = "#7fb8ff"                                                         # Couleur du Système pour les niveaux 1 à 24 (fenetre_stats.gd).
BLEU_BORD = "#5a96e0"                                                        # Bord légèrement plus sombre pour le cadre du Système.
FOND_SYS = "rgba(18, 15, 26, 0.96)"                                          # Fond sombre de la fenêtre du Système.

COMPAGNONS = [                                                               # Vrais chiffres de départ (donnees_compagnons.gd) + héros niveau 1.
	("Héros", "menus_1612/heros_face.png", 1, "12 / 20", 60, (5, 5, 5, 5)),  # Le héros au niveau 1 avec ses stats de base.
	("Lysa", "menus_1612/lysa_face.png", 2, "12 / 50", 60, (7, 10, 6, 8)),   # Lysa au niveau 2 (seul son élément Feu est visible).
	("Sept", "personnages/sept_AB1.png", 1, "10 / 20", 38, (3, 6, 4, 7)),    # Sept au niveau 1 avec ses vrais chiffres.
	("Jin", "personnages/jin_A.png", 1, "8 / 20", 56, (9, 9, 6, 5)),         # Jin au niveau 1 avec ses vrais chiffres (56 PV).
]

ICONES_STATS = [                                                             # Icônes des 4 stats déjà présentes dans images/menus_1612/.
	("Force", "W_Sword001"),                                                 # Épée pour la Force.
	("Agilité", "A_Shoes01"),                                                # Bottes pour l'Agilité.
	("Endurance", "S_Holy06"),                                               # Bouclier sacré pour l'Endurance.
	("Esprit", "S_Buff03"),                                                  # Symbole magique pour l'Esprit.
]


# Pose la maquette sur le fond du jeu avec la police lisible du jeu (sans écriture pixel).
def _decor(contenu: str) -> str:
	enveloppe = f'<div style="position:absolute;inset:0;font-family:system-ui,\'Segoe UI\',sans-serif;font-size:14px">{contenu}</div>'
	return cl._decor(enveloppe)                                              # Applique la police lisible à toute la maquette.


# Dessine la barre des 4 onglets du grand menu (Héros, Système, Journal, Carte).
def _onglets(actif: str) -> str:
	noms = ("Héros", "Système", "Journal", "Carte")                          # Les 4 onglets décidés par Issouf.
	return "".join(                                                          # Fabrique un onglet après l'autre.
		f'<div style="padding:7px 20px;border-radius:6px 6px 0 0;font-size:15px;font-weight:700;'
		f'background:{cl.NOIR if n == actif else cl.CASE};'                  # Onglet actif plus sombre et relié au cadre.
		f'border:2px solid {BLEU_SYS if n == actif and actif == "Système" else (cl.BORD_OR if n == actif else cl.BORD)};'
		f'border-bottom:0;color:{BLEU_SYS if n == actif and actif == "Système" else (cl.OR if n == actif else cl.TEXTE_PALE)}">'
		f'{n}</div>'                                                         # Nom de l'onglet en gros caractères lisibles.
		for n in noms                                                        # Boucle sur les 4 onglets.
	)


# Dessine la colonne « Équipe » à gauche (même place et mêmes cartes que l'onglet Héros).
def _col_equipe(selection: str, compact: bool = False) -> str:
	taille_img = 42 if compact else 50                                       # Taille du portrait selon la place disponible.
	cartes = ""                                                              # Texte HTML qui va contenir les 4 cartes.
	for nom, img, nv, _xp, pv, _stats in COMPAGNONS:                         # Parcourt le héros et les 3 compagnons.
		actif = nom == selection                                             # Vrai si cette personne est actuellement affichée.
		bord = BLEU_SYS if actif and compact else (cl.OR if actif else cl.BORD)   # Couleur du bord de la carte.
		fond = cl.CASE_VIVE if actif else cl.CASE                            # Fond plus clair pour la carte choisie.
		couleur_nom = BLEU_SYS if actif and compact else (cl.OR if actif else cl.TEXTE)   # Couleur du nom.
		cartes += (                                                          # Ajoute la carte du personnage.
			f'<div style="background:{fond};border:{"2px" if actif else "1px"} solid {bord};'
			f'border-radius:6px;padding:5px 6px;display:flex;align-items:center;gap:8px">'
			f'{cl._portrait(img, taille_img)}'                               # Portrait pixélisé du personnage.
			f'<div style="text-align:left;line-height:1.25">'                # Nom et niveau à droite du portrait.
			f'<div style="font-size:14px;font-weight:700;color:{couleur_nom}">{nom}{" ★" if nom == "Héros" else ""}</div>'
			f'<div style="font-size:14px;color:{cl.TEXTE_PALE}">Nv {nv} · {pv} PV</div>'
			f'</div></div>'                                                  # Ferme la carte du personnage.
		)
	return (                                                                 # Renvoie la colonne complète avec son titre.
		f'<div style="display:flex;flex-direction:column;gap:7px">'          # Pile verticale des cartes.
		f'<b style="font-size:15px;color:{cl.OR}">Équipe</b>'                # Titre de la colonne.
		f'{cartes}'                                                          # Les 4 cartes empilées.
		f'</div>'                                                            # Ferme la colonne.
	)


# Dessine le réglage « automatiques / à la main » (avec « Points : » hors du tableau C).
def _reglage_points(manuel: bool, petit: bool = False) -> str:
	pad = "3px 8px" if petit else "4px 10px"                                 # Marge interne des deux choix.
	style_auto = (                                                           # Style du bouton « automatiques ».
		f'background:{cl.CASE if manuel else BLEU_SYS};'                     # Bleu plein quand automatique est actif.
		f'color:{cl.TEXTE_PALE if manuel else cl.NOIR};'                     # Texte sombre sur bleu, pâle sinon.
		f'border:1px solid {cl.BORD if manuel else BLEU_SYS};font-weight:{"400" if manuel else "700"}'
	)
	style_main = (                                                           # Style du bouton « à la main ».
		f'background:{BLEU_SYS if manuel else cl.CASE};'                     # Bleu plein quand « à la main » est actif.
		f'color:{cl.NOIR if manuel else cl.TEXTE_PALE};'                     # Texte sombre sur bleu, pâle sinon.
		f'border:1px solid {BLEU_SYS if manuel else cl.BORD};font-weight:{"700" if manuel else "400"}'
	)
	titre = "" if petit else f'<span style="color:{cl.TEXTE_PALE};font-weight:700">Points :</span>'   # Sans « Points : » dans C (colonne Réglage).
	return (                                                                 # Barre horizontale du réglage sans retour à la ligne.
		f'<div style="display:inline-flex;align-items:center;gap:6px;font-size:14px;white-space:nowrap">'
		f'{titre}'
		f'<span style="padding:{pad};border-radius:4px;{style_auto}">automatiques</span>'
		f'<span style="padding:{pad};border-radius:4px;{style_main}">à la main</span>'
		f'</div>'                                                            # Ferme le bloc du réglage.
	)


# Calcule les valeurs de Lysa selon le mode (automatique ou à la main) et dessine la fenêtre du Système.
def _contenu_systeme_lysa(manuel: bool, avec_reglage: bool = True) -> str:
	stats = (7, 10, 6, 8) if manuel else (7, 12, 6, 9)                       # En auto : +2 Agilité et +1 Esprit selon son style.
	auto_plus = (0, 2, 0, 1) if not manuel else (0, 0, 0, 0)                 # Points placés automatiquement au niveau 2.
	force, agilite, endurance, esprit = stats                                # Déballe les 4 valeurs de stats.
	pv_total = 60 + ((max(0, endurance - 5) // 3) * 10)                      # PV de Lysa : 60 + 10 par palier de 3 Endurance au-dessus de 5.
	pm_total = esprit * 2                                                    # PM max = 2 x Esprit (comme progression.gd).
	critique = agilite // 2                                                  # Critique = 1 % tous les 2 points d'Agilité.
	pastille = (                                                             # Pastille des points à répartir (cachée en mode automatique).
		f'<div style="padding:3px 10px;border-radius:4px;background:{BLEU_SYS};color:{cl.NOIR};'
		f'font-size:14px;font-weight:700;opacity:{"1" if manuel else "0"}">3 points à répartir</div>'
	)
	ligne_titre = (                                                          # Titre entre deux traits bleus comme dans fenetre_stats.gd.
		f'<div style="display:flex;align-items:center;gap:10px">'
		f'<div style="flex:1;height:1px;background:{BLEU_BORD}"></div>'       # Trait fin gauche.
		f'<b style="font-size:17px;color:{BLEU_SYS}">ᛟ  Système — Lysa  ᛟ</b>'
		f'<div style="flex:1;height:1px;background:{BLEU_BORD}"></div>'       # Trait fin droit.
		f'</div>'                                                            # Ferme la ligne de titre.
	)
	entete_xp = (                                                            # Ligne Niveau 2, barre d'XP, texte XP et pastille.
		f'<div style="display:flex;align-items:center;gap:10px">'
		f'<b style="font-size:14px;color:{BLEU_SYS}">Niveau 2</b>'           # Niveau actuel de Lysa.
		f'<div style="flex:1;height:9px;background:{cl.NOIR};border-radius:4px;overflow:hidden">'
		f'<div style="width:24%;height:100%;background:{BLEU_SYS}"></div></div>'   # 12 / 50 XP = 24 % de la barre.
		f'<span style="font-size:14px;color:{cl.TEXTE}">XP 12 / 50</span>'   # Texte exact d'XP.
		f'{pastille}</div>'                                                  # Pastille « 3 points à répartir ».
	)
	reglage_haut = (                                                         # Bandeau du réglage en haut de la fiche (demandé pour A).
		f'<div style="display:flex;justify-content:space-between;align-items:center;'
		f'background:{cl.CASE};border:1px solid {cl.BORD};border-radius:5px;padding:5px 10px">'
		f'{_reglage_points(manuel)}'                                         # Boutons automatiques / à la main.
		f'<span style="font-size:14px;color:{cl.TEXTE_PALE}">'
		f'{"Place ses 3 points toi-même" if manuel else "Style : Agilité et Esprit (auto)"}</span>'
		f'</div>'                                                            # Ferme le bandeau de réglage.
	) if avec_reglage else ""                                                # Vide si on n'affiche pas le réglage ici.
	cartes_stats = ""                                                        # Colonne gauche : les 4 cartes de stats.
	for i, ((nom_s, ic), val, bonus_a) in enumerate(zip(ICONES_STATS, stats, auto_plus)):   # Boucle sur les 4 stats.
		choisie = i == 1                                                     # Agilité sélectionnée par défaut pour l'exemple.
		bord = BLEU_SYS if choisie else cl.BORD                              # Bord bleu sur la stat sélectionnée.
		fond = cl.CASE_VIVE if choisie else cl.CASE                          # Fond vif sur la stat sélectionnée.
		repere = f'<span style="font-size:14px;color:{cl.VERT}">(+{bonus_a} auto)</span>' if bonus_a else ""   # Gain auto en vert.
		boutons_pm = (                                                       # Boutons − et + actifs en mode manuel, grisés en auto.
			f'<span style="width:22px;height:22px;line-height:20px;text-align:center;border-radius:3px;'
			f'background:{cl.CASE_VIVE if manuel else cl.NOIR};border:1px solid {BLEU_SYS if manuel else cl.BORD};'
			f'color:{cl.TEXTE if manuel else cl.ETEINT};font-weight:700">−</span>'
			f'<span style="width:22px;height:22px;line-height:20px;text-align:center;border-radius:3px;'
			f'background:{cl.CASE_VIVE if manuel else cl.NOIR};border:1px solid {BLEU_SYS if manuel else cl.BORD};'
			f'color:{cl.TEXTE if manuel else cl.ETEINT};font-weight:700">+</span>'
		)
		cartes_stats += (                                                    # Carte d'une statistique.
			f'<div style="flex:1;display:flex;align-items:center;gap:8px;padding:6px 10px;'
			f'background:{fond};border:1px solid {bord};border-radius:5px">'
			f'<img src="images/menus_1612/{ic}.png" alt="" style="width:22px;height:22px;image-rendering:pixelated">'
			f'<b style="flex:1;font-size:14px;color:{BLEU_SYS}">{nom_s}</b>' # Nom de la stat en bleu Système.
			f'{repere}'                                                      # Repère (+2 auto) si mode automatique.
			f'<b style="font-size:15px;color:{cl.TEXTE};min-width:24px;text-align:right">{val}</b>'
			f'{boutons_pm}</div>'                                            # Boutons − et +.
		)
	totaux = (                                                               # Les 8 totaux à droite, copiés sur fenetre_stats.gd.
		("Vie", pv_total, f"{pv_total}", 30),                                # Vie en PV.
		("PM", pm_total, f"{pm_total}", 32),                                 # Points de magie.
		("Coups", force, f"+{force}", 28),                                   # Dégâts physiques.
		("Sorts", esprit, f"+{esprit}", 30),                                 # Dégâts des sorts.
		("Défense", endurance, f"{endurance}", 22),                          # Défense physique.
		("Éléments", esprit, f"{esprit}", 30),                               # Défense élémentaire.
		("Vitesse", agilite, f"{agilite}", 42),                              # Vitesse d'action.
		("Critique", critique, f"{critique} %", 14),                         # Pourcentage de critique.
	)
	lignes_totaux = "".join(                                                 # Chaque ligne de total avec petite barre et chiffre.
		f'<div style="display:flex;align-items:center;gap:8px;font-size:14px">'
		f'<span style="width:74px;color:{cl.TEXTE_PALE}">{nom_t}</span>'     # Nom du total à gauche.
		f'<div style="flex:1;height:6px;background:{cl.NOIR};border-radius:3px;overflow:hidden">'
		f'<div style="width:{pct}%;height:100%;background:{BLEU_SYS}"></div></div>'   # Petite barre bleue.
		f'<b style="width:40px;text-align:right;color:{cl.TEXTE}">{txt}</b>' # Valeur à droite.
		f'</div>'                                                            # Ferme la ligne de total.
		for nom_t, _v, txt, pct in totaux                                    # Boucle sur les 8 totaux.
	)
	corps = (                                                                # Deux colonnes côte à côte : stats à gauche, totaux à droite.
		f'<div style="flex:1;display:grid;grid-template-columns:1.15fr 1fr;gap:12px;min-height:0">'
		f'<div style="display:flex;flex-direction:column;gap:5px">{cartes_stats}</div>'
		f'<div style="background:{cl.CASE};border:1px solid {cl.BORD};border-radius:5px;padding:8px 10px;'
		f'display:flex;flex-direction:column;justify-content:space-between">{lignes_totaux}</div>'
		f'</div>'                                                            # Ferme le corps en deux colonnes.
	)
	explication = (                                                          # Texte d'aide de la stat choisie (exactement comme progression.gd).
		f'<div style="font-size:14px;color:{cl.TEXTE};line-height:1.35">'
		f'<b style="color:{BLEU_SYS}">Agilité :</b> Agir plus tôt, esquiver (+2 % par point d\'avance), '
		f'critiques (+1 % / 2 points).</div>'
	)
	boutons_bas = (                                                          # Boutons Valider / Fermer et rappels de touches.
		f'<div style="display:flex;justify-content:center;gap:16px">'
		f'<div style="padding:4px 18px;border-radius:4px;background:{cl.CASE};border:1px solid {BLEU_SYS if manuel else cl.BORD};'
		f'color:{cl.TEXTE if manuel else cl.ETEINT};font-size:14px;font-weight:700">Valider</div>'
		f'<div style="padding:4px 18px;border-radius:4px;background:{cl.CASE};border:1px solid {BLEU_SYS};'
		f'color:{cl.TEXTE};font-size:14px;font-weight:700">Fermer</div>'
		f'</div>'
		f'<div style="display:flex;justify-content:space-between;font-size:14px;color:{cl.TEXTE_PALE}">'
		f'<span>↑ ↓ : choisir · ← → : enlever, ajouter</span>'
		f'<span>E : valider · Tab : fermer</span></div>'
	)
	return (                                                                 # Assemble toute la fiche Système de Lysa.
		f'<div style="flex:1;display:flex;flex-direction:column;gap:7px;min-height:0">'
		f'{ligne_titre}{entete_xp}{reglage_haut}{corps}{explication}{boutons_bas}'
		f'</div>'                                                            # Ferme la colonne de la fiche.
	)


# Dessine la proposition A : colonne « Équipe » à gauche dans l'onglet Système, fiche de Lysa à droite.
def _maquette_a(manuel: bool) -> str:
	fenetre = (                                                              # Grand menu centré avec les 4 onglets en haut.
		f'<div style="position:absolute;left:22px;right:22px;top:14px;bottom:14px;display:flex;flex-direction:column">'
		f'<div style="display:flex;justify-content:center;gap:6px">{_onglets("Système")}</div>'
		f'<div style="flex:1;background:{FOND_SYS};border:2px solid {BLEU_SYS};border-radius:8px;padding:12px 14px;'
		f'display:grid;grid-template-columns:168px 1fr;gap:14px;min-height:0;box-shadow:0 0 14px rgba(127,184,255,0.28)">'
		f'{_col_equipe("Lysa", compact=True)}'                               # Colonne Équipe à gauche (même place que l'onglet Héros).
		f'{_contenu_systeme_lysa(manuel, avec_reglage=True)}'                # Fiche Système complète de Lysa à droite.
		f'</div></div>'                                                      # Ferme le cadre et le grand menu.
	)
	return _decor(fenetre)                                                   # Pose le tout sur le fond du jeu assombri.


# Dessine la proposition B : onglet Héros avec petit bouton « Points » sous le portrait qui ouvre une petite fenêtre.
def _maquette_b(manuel: bool) -> str:
	col_milieu = (                                                           # Milieu de l'onglet Héros : portrait de Lysa + bouton « Points ».
		f'<div style="display:flex;flex-direction:column;gap:8px">'
		f'<div style="flex:1;background:{cl.CASE};border:1px solid {cl.BORD};border-radius:6px;'
		f'display:flex;flex-direction:column;align-items:center;justify-content:center;gap:8px;padding:10px">'
		f'{cl._portrait("menus_1612/lysa_face.png", 148)}'                   # Portrait de Lysa.
		f'<div style="display:flex;align-items:center;gap:6px;font-size:14px;color:{cl.TEXTE}">'
		f'<img src="images/menus_1612/S_Fire01.png" alt="" style="width:18px;height:18px;image-rendering:pixelated">'
		f'<span>Élément : <b style="color:{cl.OR}">Feu</b></span></div>'     # Seul le Feu est montré (jamais ses secrets).
		f'<div style="padding:6px 18px;border-radius:5px;background:{cl.CASE_VIVE};border:2px solid {BLEU_SYS};'
		f'color:{BLEU_SYS};font-size:14px;font-weight:700">Points</div>'     # Petit bouton « Points » sous le portrait.
		f'</div></div>'                                                      # Ferme la colonne centrale.
	)
	col_droite = (                                                           # Colonne de droite : résumé de la besace pour garder l'allure du menu Héros.
		f'<div style="display:flex;flex-direction:column;gap:8px">'
		f'<b style="font-size:14px;color:{cl.OR}">Équipement et sac</b>'
		f'<div style="flex:1;background:{cl.CASE};border:1px solid {cl.BORD};border-radius:6px;padding:10px;'
		f'font-size:14px;color:{cl.TEXTE_PALE};line-height:1.45">'
		f'Lysa porte son arc.<br>Tu vois ici son niveau et son élément sans quitter l\'onglet Héros.</div>'
		f'</div>'                                                            # Ferme la colonne droite.
	)
	fond_heros = (                                                           # Onglet Héros en arrière-plan.
		f'<div style="position:absolute;left:24px;right:24px;top:14px;bottom:14px;display:flex;flex-direction:column">'
		f'<div style="display:flex;justify-content:center;gap:6px">{_onglets("Héros")}</div>'
		f'<div style="flex:1;background:{cl.FOND};border:2px solid {cl.BORD_OR};border-radius:8px;padding:14px;'
		f'display:grid;grid-template-columns:168px 1fr 220px;gap:12px;min-height:0">'
		f'{_col_equipe("Lysa")}{col_milieu}{col_droite}</div></div>'
	)
	stats = (7, 10, 6, 8) if manuel else (7, 12, 6, 9)                       # Stats affichées dans la petite fenêtre ouverte.
	lignes_popup = "".join(                                                  # Les 4 lignes de stats de la petite fenêtre.
		f'<div style="display:flex;align-items:center;gap:8px;padding:6px 10px;'
		f'background:{cl.CASE};border:1px solid {cl.BORD};border-radius:5px">'
		f'<img src="images/menus_1612/{ic}.png" alt="" style="width:20px;height:20px;image-rendering:pixelated">'
		f'<b style="flex:1;font-size:14px;color:{BLEU_SYS}">{nom_s}</b>'     # Nom de la stat.
		f'<b style="font-size:15px;color:{cl.TEXTE};min-width:24px;text-align:right">{val}</b>'
		f'<span style="width:22px;height:22px;line-height:20px;text-align:center;border-radius:3px;'
		f'background:{cl.CASE_VIVE if manuel else cl.NOIR};border:1px solid {BLEU_SYS if manuel else cl.BORD};'
		f'color:{cl.TEXTE if manuel else cl.ETEINT};font-weight:700">−</span>'
		f'<span style="width:22px;height:22px;line-height:20px;text-align:center;border-radius:3px;'
		f'background:{cl.CASE_VIVE if manuel else cl.NOIR};border:1px solid {BLEU_SYS if manuel else cl.BORD};'
		f'color:{cl.TEXTE if manuel else cl.ETEINT};font-weight:700">+</span>'
		f'</div>'                                                            # Ferme une ligne de stat.
		for (nom_s, ic), val in zip(ICONES_STATS, stats)                     # Boucle sur les 4 stats.
	)
	popup = (                                                                # Petite fenêtre « Points de Lysa » resserrée et centrée sur l'onglet Héros.
		f'<div style="position:absolute;inset:0;background:rgba(10,7,16,0.55);'
		f'display:flex;align-items:center;justify-content:center">'
		f'<div style="width:520px;background:{FOND_SYS};border:2px solid {BLEU_SYS};border-radius:8px;padding:14px 18px;'
		f'display:flex;flex-direction:column;gap:8px;box-shadow:0 0 18px rgba(127,184,255,0.4)">'
		f'<div style="display:flex;justify-content:space-between;align-items:center">'
		f'<b style="font-size:17px;color:{BLEU_SYS}">Points de Lysa</b>'     # Titre de la petite fenêtre.
		f'<span style="font-size:14px;color:{cl.TEXTE}">Niveau 2 · XP 12 / 50</span></div>'
		f'<div style="display:flex;justify-content:space-between;align-items:center">'
		f'{_reglage_points(manuel)}'                                         # Réglage automatiques / à la main.
		f'<span style="padding:3px 9px;border-radius:4px;background:{BLEU_SYS};color:{cl.NOIR};'
		f'font-size:14px;font-weight:700;opacity:{"1" if manuel else "0"}">3 points à répartir</span></div>'
		f'<div style="display:flex;flex-direction:column;gap:5px">{lignes_popup}</div>'
		f'<div style="display:flex;justify-content:center;gap:14px">'
		f'<div style="padding:5px 18px;border-radius:4px;background:{cl.CASE};border:1px solid {BLEU_SYS if manuel else cl.BORD};'
		f'color:{cl.TEXTE if manuel else cl.ETEINT};font-size:14px;font-weight:700">Valider</div>'
		f'<div style="padding:5px 18px;border-radius:4px;background:{cl.CASE};border:1px solid {BLEU_SYS};'
		f'color:{cl.TEXTE};font-size:14px;font-weight:700">Fermer</div></div>'
		f'</div></div>'                                                      # Ferme la petite fenêtre et son voile.
	)
	return _decor(fond_heros + popup)                                        # Superpose la petite fenêtre sur l'onglet Héros.


# Dessine la proposition C : un tableau de toute l'équipe d'un seul coup d'œil dans l'onglet Système.
def _maquette_c(manuel: bool) -> str:
	cols = "178px repeat(4,1fr) 66px 226px"                                  # Colonnes du tableau : Réglage élargi pour éviter tout débordement.
	entete = (                                                               # Ligne d'en-tête des colonnes du tableau.
		f'<div style="display:grid;grid-template-columns:{cols};gap:8px;'
		f'padding:4px 10px;font-size:14px;font-weight:700;color:{BLEU_SYS};border-bottom:1px solid {BLEU_BORD}">'
		f'<span>Personne</span>'                                             # Colonne portrait + nom + niveau/XP.
		f'<span style="text-align:center">Force</span>'                      # Colonne Force.
		f'<span style="text-align:center">Agilité</span>'                    # Colonne Agilité.
		f'<span style="text-align:center">Endurance</span>'                  # Colonne Endurance.
		f'<span style="text-align:center">Esprit</span>'                     # Colonne Esprit.
		f'<span style="text-align:center">Points</span>'                     # Colonne points restants.
		f'<span style="text-align:center">Réglage</span>'                    # Colonne automatiques / à la main.
		f'</div>'                                                            # Ferme l'en-tête du tableau.
	)
	lignes = ""                                                              # Va contenir une ligne par personnage.
	for nom, img, nv, xp, _pv, stats_base in COMPAGNONS:                     # Parcourt Héros, Lysa, Sept, Jin.
		est_lysa = nom == "Lysa"                                             # Lysa est la ligne active de l'exemple.
		stats = ((7, 10, 6, 8) if manuel else (7, 12, 6, 9)) if est_lysa else stats_base   # Stats de Lysa selon le mode.
		pts = 3 if (est_lysa and manuel) else 0                              # Points à répartir visibles pour Lysa à la main.
		bord = BLEU_SYS if est_lysa else cl.BORD                             # Met la ligne de Lysa en valeur.
		fond = cl.CASE_VIVE if est_lysa else cl.CASE                         # Fond légèrement plus clair pour Lysa.
		cellules_stats = ""                                                  # Les 4 cases de stats de la ligne.
		for val in stats:                                                    # Pour chacune des 4 stats :
			if est_lysa and manuel:                                          # Si Lysa est en mode à la main : boutons − et +.
				cellules_stats += (                                          # Case avec valeur et petits boutons − / +.
					f'<div style="display:flex;align-items:center;justify-content:center;gap:4px">'
					f'<span style="width:18px;height:18px;line-height:16px;text-align:center;border-radius:3px;'
					f'background:{cl.NOIR};border:1px solid {BLEU_SYS};color:{cl.TEXTE};font-size:14px">−</span>'
					f'<b style="font-size:15px;color:{cl.TEXTE};min-width:20px;text-align:center">{val}</b>'
					f'<span style="width:18px;height:18px;line-height:16px;text-align:center;border-radius:3px;'
					f'background:{cl.NOIR};border:1px solid {BLEU_SYS};color:{cl.TEXTE};font-size:14px">+</span></div>'
				)
			else:                                                            # Sinon : simple chiffre lisible.
				cellules_stats += f'<b style="font-size:15px;color:{cl.TEXTE};text-align:center">{val}</b>'
		if nom == "Héros":                                                   # Le héros n'a pas de mode automatique : toujours à la main.
			reglage = f'<span style="font-size:14px;color:{cl.TEXTE_PALE};text-align:center;white-space:nowrap">Toujours à la main</span>'
		else:                                                                # Pour les compagnons : bouton automatiques / à la main.
			reglage = _reglage_points(manuel if est_lysa else False, petit=True)
		badge_pts = (                                                        # Pastille bleue s'il reste des points à répartir.
			f'<span style="padding:2px 8px;border-radius:4px;background:{BLEU_SYS};color:{cl.NOIR};'
			f'font-size:14px;font-weight:700">{pts} pts</span>'
			if pts > 0 else f'<span style="font-size:14px;color:{cl.TEXTE_PALE}">0</span>'
		)
		lignes += (                                                          # Assemble la ligne complète du personnage.
			f'<div style="flex:1;display:grid;grid-template-columns:{cols};gap:8px;'
			f'align-items:center;padding:6px 10px;background:{fond};border:1px solid {bord};border-radius:6px">'
			f'<div style="display:flex;align-items:center;gap:8px">'          # Portrait, nom, niveau et XP.
			f'{cl._portrait(img, 44)}'                                       # Portrait pixélisé.
			f'<div><b style="font-size:14px;color:{BLEU_SYS if est_lysa else cl.OR}">{nom}</b>'
			f'<div style="font-size:14px;color:{cl.TEXTE_PALE}">Nv {nv} · XP {xp}</div></div></div>'
			f'{cellules_stats}'                                              # Les 4 colonnes de stats.
			f'<div style="text-align:center">{badge_pts}</div>'              # Colonne points restants.
			f'<div style="display:flex;justify-content:center">{reglage}</div>'
			f'</div>'                                                        # Ferme la ligne du personnage.
		)
	fenetre = (                                                              # Cadre du Système contenant le tableau complet.
		f'<div style="position:absolute;left:22px;right:22px;top:14px;bottom:14px;display:flex;flex-direction:column">'
		f'<div style="display:flex;justify-content:center;gap:6px">{_onglets("Système")}</div>'
		f'<div style="flex:1;background:{FOND_SYS};border:2px solid {BLEU_SYS};border-radius:8px;padding:14px 16px;'
		f'display:flex;flex-direction:column;gap:10px;min-height:0;box-shadow:0 0 14px rgba(127,184,255,0.28)">'
		f'<div style="display:flex;align-items:center;gap:10px">'
		f'<div style="flex:1;height:1px;background:{BLEU_BORD}"></div>'
		f'<b style="font-size:17px;color:{BLEU_SYS}">ᛟ  Système — Équipe  ᛟ</b>'
		f'<div style="flex:1;height:1px;background:{BLEU_BORD}"></div></div>'
		f'{entete}'                                                          # En-tête des colonnes.
		f'<div style="flex:1;display:flex;flex-direction:column;gap:7px">{lignes}</div>'
		f'<div style="display:flex;justify-content:space-between;align-items:center;font-size:14px;color:{cl.TEXTE_PALE}">'
		f'<span>Chiffres de départ : Lysa 7/10/6/8 · Sept 3/6/4/7 · Jin 9/9/6/5</span>'
		f'<span style="padding:4px 16px;border-radius:4px;background:{cl.CASE};border:1px solid {BLEU_SYS};'
		f'color:{cl.TEXTE};font-weight:700">Valider</span></div>'
		f'</div></div>'                                                      # Ferme le cadre et le grand menu.
	)
	return _decor(fenetre)                                                   # Pose le tableau sur le fond du jeu assombri.


# Assemble les deux images (en automatique, puis à la main) pour une proposition.
def _deux_images(maquette_auto: str, maquette_manuel: str) -> str:
	cadre = lambda e: f'<div class="cadre"><div class="echelle">{e}</div></div>'   # Réduit l'écran 960 x 540 au format du site.
	return (                                                                 # Affiche les deux états l'un sous l'autre.
		'<p style="margin:6px 0;font-size:14px"><b>1. Réglage automatique :</b></p>'
		+ cadre(maquette_auto)
		+ '<p style="margin:12px 0 6px;font-size:14px"><b>2. Réglage à la main (3 points à répartir) :</b></p>'
		+ cadre(maquette_manuel)
	)


# Renvoie la page « Points des compagnons » pour le site des choix.
def pages() -> list:
	p = lambda *a: {**f.proposition(*a), "libre": True}                      # Chaque proposition garde ses deux cadres séparés (sans cadre commun).
	return [{                                                                # Page unique avec les propositions A, B, C.
		"id": "points_compagnons",                                           # Clé unique de la page dans le site des choix.
		"nom": "Points des compagnons",                                      # Nom affiché dans le menu du site.
		"titre": "Points des compagnons",                                    # Grand titre en haut de la page.
		"intro": (                                                           # Rappel de la décision du 16/12 et des vrais chiffres.
			"Décision du 16/12 : les compagnons permanents gagnent de l'XP, montent de niveau et reçoivent "
			"3 points par niveau, comme le héros. Par défaut leurs points se placent tout seuls selon leur style, "
			"mais un réglage permet de les répartir à la main. Exemple ci-dessous avec Lysa au niveau 2."
		),
		"choisir": [                                                         # Les trois propositions A, B, C.
			p(
				"A",                                                         # Lettre de la proposition.
				"Colonne Équipe dans l'onglet Système",                      # Titre court.
				"Ce qui est bien (+) : garde toute la fenêtre du Système (les 8 totaux, les barres et les explications) "
				"et réutilise exactement la colonne Équipe de l'onglet Héros. "
				"Ce qui est moins bien (−) : il faut changer de personne à gauche pour voir les stats de chacun.",
				_deux_images(_maquette_a(False), _maquette_a(True)),         # Image auto puis à la main.
			),
			p(
				"B",                                                         # Lettre de la proposition.
				"Bouton Points sous le portrait dans l'onglet Héros",        # Titre court.
				"Ce qui est bien (+) : tout reste dans l'onglet Héros, on ouvre la petite fenêtre seulement quand on veut toucher aux points. "
				"Ce qui est moins bien (−) : la petite fenêtre cache les 8 totaux détaillés du Système (Vie, PM, Critique…).",
				_deux_images(_maquette_b(False), _maquette_b(True)),         # Image auto puis à la main.
			),
			p(
				"C",                                                         # Lettre de la proposition.
				"Tableau de toute l'équipe d'un seul coup d'œil",            # Titre court.
				"Ce qui est bien (+) : on compare Force, Agilité, Endurance et Esprit de tout le monde sur un seul écran, "
				"avec le réglage au bout de chaque ligne. "
				"Ce qui est moins bien (−) : plus de place prise par les lignes, on ne voit plus les 8 totaux ni les explications.",
				_deux_images(_maquette_c(False), _maquette_c(True)),         # Image auto puis à la main.
			),
		],
	}]
