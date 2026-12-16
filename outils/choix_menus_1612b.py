# choix_menus_1612b.py : maquettes du 16/12 (soir) : l'onglet Héros qui réunit héros, sac et équipe, l'icône de l'Esprit, les objets en combat.

import fabriquer_choix as f                                              # Couleurs, chemins et gabarits communs du site des choix.
import choix_menus_1612 as m                                             # Les pièces déjà dessinées (cases, plaques, portraits).
from PIL import Image                                                    # Copier les icônes.

OR2, CASE, BORD, PALE, VERT = f.OR2, f.CASE, f.BORD, m.PALE, m.VERT      # Les mêmes couleurs que le menu.
ESPRITS = {"A": "S_Buff03", "B": "S_Shadow12", "C": "S_Holy06"}          # Les 3 icônes proposées pour l'Esprit.
SAC = (("A_Armour01", ""), ("W_Dagger001", ""), ("P_Red01", "3"), ("I_C_Bread", "9"), ("I_C_Mushroom", "2"), ("I_Leaf", "7"), ("Ac_Necklace03", ""))   # Les objets du sac.


# Copie les icônes qui manquent dans le dossier des images du menu.
def images() -> None:
	m.DOSSIER.mkdir(parents=True, exist_ok=True)
	for nom in [i for i, _ in SAC] + list(ESPRITS.values()) + ["C_Elm03"]:
		Image.open(f.ICONES_JEU / f"{nom}.png").convert("RGBA").save(m.DOSSIER / f"{nom}.png")
	Image.open(f.NOUVEAU / "bouclier_etoile.png").save(m.DOSSIER / "bouclier_etoile.png")   # La Défense choisie le 16/12.


# Les quatre plaques, avec les icônes choisies (« montree » = celle sur laquelle on passe).
def _plaques(esprit: str = "A", montree: str = "") -> str:
	donnees = (("Force", 7, "W_Sword001"), ("Défense", 5, "bouclier_etoile"), ("Armure", 1, "C_Elm03"), ("Esprit", 5, ESPRITS[esprit]))
	return '<div class="menus16-plaques" style="gap:6px">' + "".join(
		f'<div class="menus16-plaque" style="height:76px;{f"border-color:{OR2};box-shadow:0 0 10px {OR2}66" if n == montree else ""}">{m._img(ic, 28)}'
		f'<b style="font-size:20px;line-height:1.1">{v}</b><span style="font-size:12px;color:#b8ab8c">{n}</span></div>' for n, v, ic in donnees) + "</div>"


# La grille du sac : « colonnes » cases par ligne, « total » cases.
def _sac(colonnes: int, total: int, taille: int) -> str:
	cases = SAC + (("", ""),) * (total - len(SAC))                       # Les objets, puis les cases vides.
	return (f'<div style="display:flex;justify-content:space-between;font-size:16px;margin-bottom:8px"><b style="color:{OR2}">Besace 7 / 25</b><span>60 pièces</span></div>'
	        f'<div style="display:grid;grid-template-columns:repeat({colonnes},{taille}px);gap:6px">' + "".join(
		f'<div class="menus16-case{" menus16-case-active" if k == 0 else ""}" style="width:{taille}px;height:{taille}px">{m._img(i, taille - 16) if i else ""}'
		f'<b style="position:absolute;right:4px;bottom:0;font-size:14px">{n}</b></div>' for k, (i, n) in enumerate(cases)) + "</div>")


# La fiche d'un objet (E l'équipe), ou l'explication d'un point de force.
def _fiche(explique: bool, style: str = "") -> str:
	if explique:                                                         # On passe sur « Défense » : le jeu explique.
		icone, nom, texte = "bouclier_etoile", "Défense", "Réduit les coups physiques : griffes, épées, flèches. Elle ne protège pas des attaques d'élément."
		bas = f'<b style="color:{OR2}">D\'où elle vient</b><br>Endurance <b>5</b><br>Équipement <b>+0</b>'
		touches = "Passe sur une autre plaque pour la lire"
	else:
		icone, nom, texte = "A_Armour01", "Armure de cuir", "Une veste de cuir épais, cousue de rivets."
		bas = f'<b style="color:{OR2}">Si tu la portes</b><br>Défense <b style="color:{VERT}">+2 ▲</b><br>Armure <b style="color:{VERT}">+2 ▲</b>'
		touches = "E : équiper<br>Espace : barre rapide"
	return (f'<div class="menus16-fiche" style="{style}"><div><div style="display:flex;gap:10px;align-items:center">{m._img(icone, 44)}<b style="font-size:19px;color:#fff">{nom}</b></div>'
	        f'<p style="margin:10px 0;font-size:15px;line-height:1.4;color:#d8d2c4">{texte}</p><div style="font-size:16px;line-height:1.5">{bas}</div></div>'
	        f'<div style="font-size:14px;color:{OR2};line-height:1.5">{touches}</div></div>')


# Les personnages de l'équipe : en ligne de petits portraits (A) ou en liste avec leur vie (B).
def _equipe(en_ligne: bool) -> str:
	gens = (("Héros", "heros_face", "Nv 1", "60 / 60", True), ("Lysa", "lysa_face", "Nv 1", "48 / 48", False))
	if en_ligne:
		cases = "".join(f'<div class="menus16-membre{" menus16-membre-actif" if actif else ""}" style="flex:1;padding:4px 7px;gap:6px">{m._img(image, 40)}'
		                f'<div style="font-size:14px;line-height:1.2"><b>{nom}{" ★" if actif else ""}</b><br>{nv}</div></div>' for nom, image, nv, _, actif in gens)
		return f'<div style="display:flex;gap:6px">{cases}<div class="menus16-membre menus16-membre-vide" style="width:52px;height:auto;font-size:11px;text-align:center;padding:2px">Place libre</div></div>'
	cases = "".join(f'<div class="menus16-membre{" menus16-membre-actif" if actif else ""}" style="flex-direction:column;gap:2px;padding:6px;text-align:center">{m._img(image, 62)}'
	                f'<b style="font-size:16px">{nom}{" ★" if actif else ""}</b><span style="font-size:13px;color:#cfc6b2">{nv}<br>Vie {vie}</span></div>' for nom, image, nv, vie, actif in gens)
	return (f'<div style="display:flex;flex-direction:column;gap:8px"><b style="font-size:15px;color:{OR2}">Équipe</b>{cases}<div class="menus16-membre menus16-membre-vide" style="height:56px;font-size:13px">Place libre</div>'
	        f'<div style="margin-top:auto;font-size:13px;line-height:1.5;color:{PALE}">★ : le chef<br>F : choisir le chef</div></div>')


# Le cadre avec les trois onglets : Héros, Système, Journal.
def _cadre(contenu: str) -> str:
	ecran = m._cadre_menu("Héros", contenu)
	debut = ecran.index('<div class="menus16-onglets">')                 # Remplace la bande d'onglets de l'ancienne maquette.
	fin = ecran.index('<div class="menus16-panneau">')
	bande = "".join(f'<div class="menus16-onglet{" menus16-onglet-actif" if n == "Héros" else ""}">{n}</div>' for n in ("Héros", "Système", "Journal"))
	return ecran[:debut] + f'<div class="menus16-onglets">{bande}</div>' + ecran[fin:]


# A : le sac déjà choisi (héros, besace, fiche), avec l'équipe en petits portraits au-dessus du héros.
def _heros_a(esprit: str = "A", explique: bool = False) -> str:
	gauche = ('<div style="display:flex;flex-direction:column;gap:8px">' + _equipe(True)
	          + m._bloc_equipement("heros_face", m.EMPLACEMENTS_DROITE_HEROS, "", 210) + _plaques(esprit, "Défense" if explique else "") + "</div>")
	milieu = f'<div>{_sac(5, 25, 56)}<div style="margin-top:12px;font-size:14px;color:{PALE}">Q D : changer de personnage<br>Tab : onglet suivant · Échap : fermer</div></div>'
	return _cadre(f'<div style="display:grid;grid-template-columns:340px 304px 1fr;gap:14px;height:100%">{gauche}{milieu}{_fiche(explique)}</div>')


# B : l'équipe en colonne à gauche, le personnage au milieu, la besace à droite et la fiche dessous.
def _heros_b() -> str:
	milieu = ('<div style="display:flex;flex-direction:column;gap:8px">' + m._bloc_equipement("heros_face", m.EMPLACEMENTS_DROITE_HEROS, "", 260) + _plaques() + "</div>")
	droite = f'<div style="display:flex;flex-direction:column;gap:10px"><div>{_sac(7, 28, 46)}</div>{_fiche(False, "flex:1;padding:10px 12px")}</div>'
	return _cadre(f'<div style="display:grid;grid-template-columns:130px 1fr 362px;gap:14px;height:100%">{_equipe(False)}{milieu}{droite}</div>')


# Les trois pages pour le site des choix.
def pages() -> list:
	p = f.proposition
	photo = lambda n, alt: f'<img src="images/nouveau/objets_combat_{n}.png" alt="{alt}" style="width:100%;max-width:960px;border-radius:8px;margin-bottom:10px">'
	cadre = lambda ecran: f'<div class="cadre"><div class="echelle">{ecran}</div></div>'   # Un écran du jeu, réduit à la largeur de la page.
	deux = cadre(_heros_a()) + '<p style="margin:16px 0 8px"><b>Quand on passe sur une plaque :</b></p>' + cadre(_heros_a(explique=True))   # Le menu, puis l'explication.
	esprit = lambda l, titre, texte: dict(p(l, titre, texte, f'<div style="margin:12px 0">{m._img(ESPRITS[l], 102)}</div>' + cadre(_heros_a(l))), libre=True)
	return [
		{"id": "onglet_heros", "nom": "Menu : Héros, sac et équipe", "titre": "Un seul onglet pour le héros, le sac et l'équipe",
		 "intro": "Décidé le 16/12 : un seul onglet pour le héros, le sac et l'équipe ; la plaque Armure sera retirée. Il reste à choisir la disposition, A ou B. "
		          "Il y a trois onglets : Héros, Système, Journal. Dans l'onglet Héros, tu choisis un personnage et tu vois son équipement, avec la même besace pour tous. "
		          "Les stats de base restent dans Système. Sous la A, une 2e image montre l'explication quand on passe sur une plaque (ici la Défense) : elle vaut aussi pour la B. Idée de Claude : elle dit aussi d'où vient le chiffre.",
		 "choisir": [dict(p("A", "L'équipe en petit, au-dessus", "Le sac que tu avais choisi, avec les portraits de l'équipe au-dessus du héros. Les cases du sac restent grandes.", deux), libre=True),
		             p("B", "L'équipe en colonne, à gauche", "On voit la vie de chacun et le personnage est plus grand. Les cases du sac sont plus petites et la fiche est dessous.", _heros_b())]},
		{"id": "esprit_icone", "nom": "Sac : l'icône de l'Esprit", "titre": "L'icône de l'Esprit",
		 "intro": "La Défense a l'icône que tu as choisie. Défense et Armure restent séparées. Il reste l'Esprit (en grand, puis dans le menu).",
		 "choisir": [esprit("A", "Personne qui médite", "Une silhouette entourée d'une lumière bleue."),
		             esprit("B", "Énergie violette", "Deux anneaux d'énergie qui tournent."),
		             esprit("C", "Esprit ailé", "Un petit esprit bleu, avec des ailes.")]},
		{"id": "objets_combat2", "nom": "Combat : les objets, corrigés", "titre": "Les objets en combat, avec la barre de PM (#42)",
		 "intro": "La case du milieu est plus petite : une ligne pour la vie, avec le gain en vert, et une ligne pour les PM. En combat, seulement les potions (mon conseil, à confirmer) : la nourriture se mange hors des combats.",
		 "choisir": [dict(p("A", "La vie et les PM, en deux lignes", "Seul, à deux avec Lysa, puis sans potion. Si quelque chose ne va pas, écris-le dans ta remarque.",
		                    photo("seul_2", "Seul : potion, vie et PM") + photo("deux_2", "À deux : choisir qui reçoit la potion") + photo("vide_2", "Sans potion")), libre=True)]},
	]
