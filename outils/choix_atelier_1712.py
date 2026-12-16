# choix_atelier_1712.py : 3 maquettes de « L'atelier : qualité et remarques » (propositions A, B, C).

from PIL import Image                                                        # Pour copier les icônes d'objets du jeu.

import fabriquer_choix as f                                                  # Les blocs communs et chemins du site des choix.

OUTILS = f.RACINE / "outils"                                                 # Le dossier des outils du projet.
SORTIE = f.IMAGES / "atelier_qualite"                                        # Le dossier des images de cette page.

QUALITES = (                                                                 # Les 4 qualités possibles d'une arme ou d'un équipement.
	("commun", "Commun", "#9a948c"),                                         # Qualité de base : gris.
	("rare", "Rare", "#5299f2"),                                             # Qualité rare : bleu.
	("epique", "Épique", "#b06ce8"),                                         # Qualité épique : violet.
	("legendaire", "Légendaire", "#f0b84d"),                                 # Qualité légendaire : or.
)
COULEURS = {cle: coul for cle, _, coul in QUALITES}                          # Accès rapide à la couleur d'une qualité.
NOMS_Q = {cle: nom for cle, nom, _ in QUALITES}                              # Accès rapide au nom affiché d'une qualité.

OBJETS = (                                                                   # Les 5 objets affichés dans la liste de l'atelier.
	{"cle": "epee_fer", "nom": "Épée en fer", "type": "Arme", "qualite": "rare", "icone": "W_Sword001", "force_base": 3, "force": 4, "bonus": "Force +4", "desc": "Une lame solide forgée pour la garde de Valcreux.", "remarque": "Trop forte au début du jeu ?"},
	{"cle": "dague_voleur", "nom": "Dague de voleur", "type": "Arme", "qualite": "commun", "icone": "W_Dagger001", "force_base": 2, "force": 2, "bonus": "Force +2", "desc": "Petite lame légère pour frapper vite.", "remarque": ""},
	{"cle": "armure_fer", "nom": "Armure de fer", "type": "Équipement", "qualite": "epique", "icone": "A_Armor04", "force_base": 0, "force": 0, "bonus": "Défense +6", "desc": "Plastron lourd qui protège des grands coups.", "remarque": "Ajouter +2 Défense grâce à Épique."},
	{"cle": "heaume_argent", "nom": "Heaume d'argent", "type": "Équipement", "qualite": "rare", "icone": "C_Elm03", "force_base": 0, "force": 0, "bonus": "Défense +3", "desc": "Casque poli qui renvoie la lumière.", "remarque": ""},
	{"cle": "anneau_ancien", "nom": "Anneau ancien", "type": "Équipement", "qualite": "legendaire", "icone": "Ac_Ring01", "force_base": 1, "force": 4, "bonus": "Force +4", "desc": "Bague gravée d'un signe oublié.", "remarque": "Garder ce bonus très fort pour la fin du jeu."},
)

PROPOSES = (                                                                 # Les 2 nouveaux objets proposés par Claude.
	{"nom": "Arc long", "type": "Arme", "qualite": "rare", "icone": "W_Bow01", "resume": "Force +4 · Tir à distance", "desc": "Un grand arc en frêne pour toucher les ennemis de loin."},
	{"nom": "Cape de voyage", "type": "Équipement", "qualite": "commun", "icone": "A_Clothing01", "resume": "Défense +2 · Vitesse +1", "desc": "Une cape chaude qui protège du vent sur la route."},
)

CSS_COMPLEMENT = """
.aq-boite { max-width: 960px; margin: 0 auto; }
.aq-badge-q { display: inline-flex; align-items: center; gap: 6px; padding: 2px 10px; border-radius: 999px; font-size: 14px; font-weight: 700; border: 1px solid currentColor; background: rgba(255, 255, 255, 0.04); }
.aq-bandeau { background: var(--case, #201c18); border: 1px solid var(--bord, #3a332c); border-radius: 10px; padding: 12px; display: flex; flex-direction: column; gap: 10px; }
.aq-bandeau-titre { font-weight: 700; font-size: 16px; color: var(--or, #f0b84d); }
.aq-proposes-ligne { display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 10px; }
.aq-prop-carte { background: var(--bg, #161412); border: 1px solid var(--bord, #3a332c); border-radius: 10px; padding: 10px 12px; display: flex; align-items: center; justify-content: space-between; gap: 10px; flex-wrap: wrap; }
.aq-prop-info { display: flex; align-items: center; gap: 10px; }
.aq-actions { display: flex; gap: 8px; flex-wrap: wrap; }
.aq-qualites { display: flex; flex-wrap: wrap; gap: 8px; }
.aq-q-btn { min-height: 44px; padding: 6px 14px; border-radius: 8px; border: 2px solid var(--bord, #3a332c); background: var(--case2, #2b2520); color: var(--ink, #f4efe6); font-family: inherit; font-size: 15px; font-weight: 700; cursor: pointer; display: inline-flex; align-items: center; gap: 8px; }
.aq-calcul { background: var(--bg, #161412); border: 1px solid var(--bord, #3a332c); border-radius: 8px; padding: 10px 12px; display: flex; align-items: center; justify-content: space-between; gap: 12px; flex-wrap: wrap; }
.aq-calcul-txt { color: #8cc4ff; font-weight: 700; }
.aq-groupe-liste { border: 1px solid var(--bord, #3a332c); border-radius: 8px; background: var(--bg, #161412); padding: 4px 6px; }
.aq-groupe-liste summary { cursor: pointer; padding: 8px 6px; font-weight: 700; display: flex; align-items: center; justify-content: space-between; list-style: none; }
.aq-groupe-prop { border: 1px dashed var(--or, #f0b84d); border-radius: 8px; padding: 8px; background: rgba(240, 184, 77, 0.06); display: flex; flex-direction: column; gap: 8px; margin-bottom: 6px; }
.aq-prop-mini { display: flex; flex-direction: column; gap: 6px; padding: 8px; border-radius: 8px; background: var(--bg, #161412); border: 1px solid var(--bord, #3a332c); }
.aq-remarque-toggle summary { list-style: none; display: inline-flex; width: auto; }
.aq-remarque-toggle[open] summary { margin-bottom: 10px; border-color: var(--or, #f0b84d); }
.aq-deux-col { display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 14px; }
.aq-col-bloc { background: var(--bg, #161412); border: 1px solid var(--bord, #3a332c); border-radius: 10px; padding: 14px; display: flex; flex-direction: column; gap: 12px; }
.aq-col-apres { border-color: #5299f2; }
.aq-col-titre { font-weight: 700; font-size: 16px; color: var(--doux, #b8aea0); }
.aq-prop-grand { background: var(--case, #201c18); border: 2px solid var(--or, #f0b84d); border-radius: 12px; padding: 16px; display: flex; flex-direction: column; gap: 12px; }
.aq-prop-grand-corps { display: flex; align-items: center; justify-content: space-between; gap: 16px; flex-wrap: wrap; }
.aq-case-grande { width: 84px; height: 84px; flex: 0 0 84px; border-radius: 10px; background: var(--bg, #161412); display: flex; align-items: center; justify-content: center; }
.aq-case-grande img { width: 64px; height: 64px; }
.aq-barre-objets { display: flex; flex-wrap: wrap; gap: 8px; }
"""


# Copie les icônes d'objets depuis assets/ vers le dossier du site des choix.
def images() -> None:
	SORTIE.mkdir(parents=True, exist_ok=True)                                # Crée le dossier de sortie si besoin.
	for obj in OBJETS + PROPOSES:                                            # Parcourt les 5 objets et les 2 objets proposés.
		nom = obj["icone"]                                                   # Nom du fichier image sans extension.
		Image.open(f.ICONES_JEU / f"{nom}.png").convert("RGBA").save(SORTIE / f"{nom}.png")   # Copie l'icône nette en RGBA.


# Renvoie une balise image vers l'icône copiée dans le dossier du site.
def _img(icone: str, alt: str, taille: int = 40) -> str:
	return f'<img src="images/atelier_qualite/{icone}.png" alt="{alt}" width="{taille}" height="{taille}">'   # Image pixelisée nette.


# Renvoie la pastille de qualité avec sa couleur et son nom.
def _badge_qualite(qualite: str) -> str:
	coul = COULEURS[qualite]                                                 # Couleur associée à la qualité.
	return f'<span class="aq-badge-q" style="color:{coul};border-color:{coul}"><span class="at-pastille" style="background:{coul}"></span>{NOMS_Q[qualite]}</span>'


# Renvoie les 4 boutons de qualité avec la qualité choisie mise en avant.
def _boutons_qualite(active: str) -> str:
	boutons = []                                                             # Liste des 4 boutons HTML.
	for cle, nom, coul in QUALITES:                                          # Parcourt Commun, Rare, Épique, Légendaire.
		style = f"border-color:{coul};background:rgba(82,153,242,0.18);" if cle == active else ""   # Met en valeur le bouton actif.
		marque = " ✓" if cle == active else ""                               # Ajoute une coche sur la qualité active.
		boutons.append(f'<button type="button" class="aq-q-btn" style="{style}"><span class="at-pastille" style="background:{coul}"></span>{nom}{marque}</button>')
	return '<div class="aq-qualites">' + "".join(boutons) + "</div>"         # Regroupe les 4 boutons sur une ligne.


# Renvoie le bloc des bonus avec le calcul visible et le réglage à la main.
def _bloc_bonus(epee: dict) -> str:
	return (                                                                 # Affiche le calcul automatique puis les boutons - et +.
		'<div class="aq-calcul">'
		f'<div><div class="at-label">Bonus de l\'objet</div><div class="aq-calcul-txt">Force {epee["force_base"]} → {epee["force"]} grâce à Rare</div></div>'
		'<div class="at-stepper" style="max-width:170px">'
		'<button type="button" class="at-btn">-</button>'
		f'<input class="at-champ" type="text" value="{epee["force"]}" aria-label="Force">'
		'<button type="button" class="at-btn">+</button>'
		"</div></div>"
	)


# Renvoie la fiche de l'Épée en fer selon le mode d'affichage de la remarque.
def _fiche_epee(remarque_repliee: bool = False) -> str:
	epee = OBJETS[0]                                                         # L'Épée en fer (qualité Rare).
	coul = COULEURS[epee["qualite"]]                                         # Couleur bleue de la qualité Rare.
	remarque_champ = (                                                       # Champ « Remarque pour Claude », séparé de la description.
		'<div class="at-groupe-champ">'
		'<label class="at-label">Remarque pour Claude</label>'
		f'<textarea class="at-zone" rows="2">{epee["remarque"]}</textarea>'
		"</div>"
	)
	if remarque_repliee:                                                     # Mode B : un bouton « 💬 Remarque » ouvre le champ au clic.
		bloc_remarque = f'<details class="aq-remarque-toggle"><summary class="at-btn">💬 Remarque</summary>{remarque_champ}</details>'
	else:                                                                    # Mode A : la remarque est toujours visible en bas de la fiche.
		bloc_remarque = remarque_champ
	return (                                                                 # Assemble toute la fiche de l'Épée en fer.
		'<div class="at-fiche">'
		'<div class="at-fiche-entete">'
		f'<div class="at-fiche-img" style="border:2px solid {coul}">{_img(epee["icone"], epee["nom"], 52)}</div>'
		f'<div><h3 class="at-fiche-titre">{epee["nom"]}</h3><div class="at-doux">{epee["type"]} · {_badge_qualite(epee["qualite"])}</div></div>'
		"</div>"
		'<div class="at-groupe-champ"><span class="at-label">Qualité</span>' + _boutons_qualite(epee["qualite"]) + "</div>"
		+ _bloc_bonus(epee)
		+ '<div class="at-groupe-champ"><label class="at-label">Description</label>'
		f'<textarea class="at-zone" rows="2">{epee["desc"]}</textarea></div>'
		+ bloc_remarque
		+ "</div>"
	)


# Proposition A : cartes avec case bordée par la qualité, bandeau en haut, remarque toujours visible.
def _maquette_a() -> str:
	bandeau_items = []                                                       # Les 2 objets proposés dans le bandeau du haut.
	for prop in PROPOSES:                                                    # Parcourt Arc long et Cape de voyage.
		coul = COULEURS[prop["qualite"]]                                     # Couleur de la qualité proposée.
		bandeau_items.append(                                                # Carte compacte avec Accepter et Refuser.
			'<div class="aq-prop-carte">'
			f'<div class="aq-prop-info"><div class="at-mini-img" style="border:2px solid {coul}">{_img(prop["icone"], prop["nom"], 32)}</div>'
			f'<div><strong>{prop["nom"]}</strong><div class="at-doux" style="font-size:14px">{prop["resume"]}</div></div></div>'
			'<div class="aq-actions"><button type="button" class="at-btn at-btn-vert">Accepter</button>'
			'<button type="button" class="at-btn at-btn-danger">Refuser</button></div>'
			"</div>"
		)
	cartes = []                                                              # Les 5 cartes d'objets avec leur bordure de qualité.
	for i, obj in enumerate(OBJETS):                                         # Parcourt les 5 objets de la liste.
		coul = COULEURS[obj["qualite"]]                                      # Couleur de la case dans le sac.
		actif = " at-actif" if i == 0 else ""                                # L'Épée en fer est sélectionnée.
		cartes.append(                                                       # Carte de l'objet dans la grille.
			f'<div class="at-carte{actif}">'
			f'<div class="at-carte-img" style="border:3px solid {coul}">{_img(obj["icone"], obj["nom"], 64)}</div>'
			f'<div class="at-carte-titre">{obj["nom"]}</div>'
			f'<div>{_badge_qualite(obj["qualite"])}</div>'
			f'<div class="at-doux" style="font-size:14px">{obj["type"]} · {obj["bonus"]}</div>'
			"</div>"
		)
	return (                                                                 # Assemble la maquette A dans un conteneur de 960 px.
		'<div class="at aq-boite">'
		'<div class="aq-bandeau"><div class="aq-bandeau-titre">Objets proposés par Claude (2)</div>'
		'<div class="aq-proposes-ligne">' + "".join(bandeau_items) + "</div></div>"
		'<div class="at-grille-b">' + "".join(cartes) + "</div>"
		+ _fiche_epee(remarque_repliee=False)
		+ "</div>"
	)


# Proposition B : liste à gauche rangée par qualité, proposés en haut, fiche à droite avec bouton 💬 Remarque.
def _maquette_b() -> str:
	groupe_prop = ['<div class="aq-groupe-prop"><div class="aq-bandeau-titre" style="font-size:14px">Proposés par Claude (2)</div>']
	for prop in PROPOSES:                                                    # Les 2 objets proposés en haut de la liste.
		coul = COULEURS[prop["qualite"]]                                     # Couleur de la qualité proposée.
		groupe_prop.append(                                                  # Ligne proposée avec Accepter et Refuser.
			'<div class="aq-prop-mini">'
			f'<div class="aq-prop-info"><div class="at-mini-img" style="border:2px solid {coul}">{_img(prop["icone"], prop["nom"], 28)}</div>'
			f'<div><strong>{prop["nom"]}</strong><div class="at-doux" style="font-size:13px">{prop["resume"]}</div></div></div>'
			'<div class="aq-actions"><button type="button" class="at-btn at-btn-vert" style="min-height:36px;padding:4px 10px">Accepter</button>'
			'<button type="button" class="at-btn at-btn-danger" style="min-height:36px;padding:4px 10px">Refuser</button></div>'
			"</div>"
		)
	groupe_prop.append("</div>")                                             # Ferme le groupe des objets proposés.

	groupes_q = []                                                           # Les groupes d'objets rangés par qualité.
	for cle, nom, coul in reversed(QUALITES):                                # De Légendaire à Commun.
		items_q = [o for o in OBJETS if o["qualite"] == cle]                 # Objets de cette qualité.
		ouvert = " open" if cle == "rare" else ""                            # Seul le groupe Rare (Épée en fer) est déplié au départ.
		lignes = []                                                          # Lignes de ce groupe.
		for obj in items_q:                                                  # Parcourt les objets du groupe.
			actif = " at-actif" if obj["cle"] == "epee_fer" else ""          # Sélectionne l'Épée en fer.
			lignes.append(                                                   # Ligne d'objet dans la liste.
				f'<div class="at-liste-item{actif}">'
				f'<div class="at-mini-img" style="border:2px solid {coul}">{_img(obj["icone"], obj["nom"], 30)}</div>'
				f'<div><strong>{obj["nom"]}</strong><div class="at-doux" style="font-size:13px">{obj["type"]}</div></div>'
				"</div>"
			)
		groupes_q.append(                                                    # Groupe repliable par qualité.
			f'<details class="aq-groupe-liste"{ouvert}>'
			f'<summary><span style="color:{coul}">● {nom}</span><span class="at-doux">{len(items_q)}</span></summary>'
			+ "".join(lignes) + "</details>"
		)
	return (                                                                 # Assemble la maquette B (liste à gauche, fiche à droite).
		'<div class="at aq-boite">'
		'<div class="at-corps-a">'
		'<div class="at-liste">' + "".join(groupe_prop) + "".join(groupes_q) + "</div>"
		+ _fiche_epee(remarque_repliee=True)
		+ "</div></div>"
	)


# Proposition C : fiche en deux colonnes (avant / après) et objets proposés un par un en grand.
def _maquette_c() -> str:
	epee = OBJETS[0]                                                         # L'Épée en fer.
	prop = PROPOSES[0]                                                       # Le premier objet proposé affiché en grand.
	coul_prop = COULEURS[prop["qualite"]]                                    # Couleur de qualité de l'objet proposé.
	coul_rare = COULEURS["rare"]                                             # Couleur bleue de la qualité Rare.
	coul_comm = COULEURS["commun"]                                           # Couleur grise de la qualité Commun (avant).

	bloc_propose = (                                                         # Grande carte de l'objet proposé, un par un.
		'<div class="aq-prop-grand">'
		'<div style="display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap">'
		'<span class="aq-bandeau-titre">Objet proposé par Claude (1 sur 2)</span>'
		f'<span class="at-doux" style="font-size:14px">Suivant : {PROPOSES[1]["nom"]}</span></div>'
		'<div class="aq-prop-grand-corps">'
		'<div style="display:flex;align-items:center;gap:14px">'
		f'<div class="aq-case-grande" style="border:3px solid {coul_prop}">{_img(prop["icone"], prop["nom"], 64)}</div>'
		f'<div><h3 class="at-fiche-titre">{prop["nom"]}</h3><div class="at-doux">{prop["resume"]} · {_badge_qualite(prop["qualite"])}</div>'
		f'<div style="margin-top:4px">{prop["desc"]}</div></div></div>'
		'<div class="aq-actions"><button type="button" class="at-btn at-btn-vert">Accepter</button>'
		'<button type="button" class="at-btn at-btn-danger">Refuser</button></div>'
		"</div></div>"
	)

	puces_objets = []                                                        # Les 5 objets affichés en barre de sélection rapide.
	for i, obj in enumerate(OBJETS):                                         # Parcourt les 5 objets.
		coul = COULEURS[obj["qualite"]]                                      # Couleur de la qualité.
		actif = " at-actif" if i == 0 else ""                                # L'Épée en fer est active.
		puces_objets.append(                                                 # Bouton compact avec icône bordée.
			f'<div class="at-btn{actif}" style="padding:6px 10px">'
			f'<span class="at-mini-img" style="width:28px;height:28px;flex:0 0 28px;border:2px solid {coul}">{_img(obj["icone"], obj["nom"], 22)}</span>'
			f'<span>{obj["nom"]}</span></div>'
		)

	col_avant = (                                                            # Colonne gauche : état actuel dans le jeu.
		'<div class="aq-col-bloc">'
		'<div class="aq-col-titre">Avant (dans le jeu)</div>'
		'<div class="at-fiche-entete">'
		f'<div class="at-fiche-img" style="border:2px solid {coul_comm}">{_img(epee["icone"], epee["nom"], 48)}</div>'
		f'<div><strong>{epee["nom"]}</strong><div>{_badge_qualite("commun")}</div></div></div>'
		f'<div><span class="at-label">Bonus :</span> Force {epee["force_base"]}</div>'
		f'<div class="at-doux">{epee["desc"]}</div>'
		"</div>"
	)

	col_apres = (                                                            # Colonne droite : après les changements dans l'atelier.
		'<div class="aq-col-bloc aq-col-apres">'
		'<div class="aq-col-titre" style="color:#8cc4ff">Après tes changements</div>'
		'<div class="at-fiche-entete">'
		f'<div class="at-fiche-img" style="border:2px solid {coul_rare}">{_img(epee["icone"], epee["nom"], 48)}</div>'
		f'<div><strong>{epee["nom"]}</strong><div>{_badge_qualite("rare")}</div></div></div>'
		+ _boutons_qualite("rare")
		+ _bloc_bonus(epee)
		+ '<div class="at-groupe-champ"><label class="at-label">Remarque pour Claude</label>'
		f'<textarea class="at-zone" rows="2">{epee["remarque"]}</textarea></div>'
		"</div>"
	)

	return (                                                                 # Assemble la maquette C.
		'<div class="at aq-boite">'
		+ bloc_propose
		+ '<div class="aq-barre-objets">' + "".join(puces_objets) + "</div>"
		'<div class="at-fiche"><div class="aq-deux-col">' + col_avant + col_apres + "</div></div>"
		"</div>"
	)


# La page du site des choix pour la qualité et les remarques de l'atelier.
def pages() -> list:
	style = "<style>" + (OUTILS / "atelier_maquette.css").read_text(encoding="utf-8") + CSS_COMPLEMENT + "</style>"   # Styles de l'atelier + compléments.
	p = lambda *a: dict(f.proposition(*a), libre=True)                       # « libre » : pleine largeur sans cadre réduit.
	return [{                                                                # Renvoie la page unique avec les 3 propositions.
		"id": "atelier_qualite",
		"nom": "L'atelier : qualité et remarques",
		"titre": "L'atelier : qualité et remarques",
		"intro": "Tu peux maintenant choisir une qualité pour chaque objet, voir le bonus calculé tout seul, laisser une remarque pour Claude et accepter ou refuser ses nouveaux objets.",
		"choisir": [
			p("A", "Cartes et bandeau en haut", "Les objets proposés sont dans un bandeau en haut. Chaque objet a sa case bordée de sa qualité. La remarque est toujours visible en bas de la fiche.", style + _maquette_a()),
			p("B", "Liste rangée par qualité", "Les objets proposés sont tout en haut de la liste à gauche, puis les objets rangés par qualité (repliables). Le bouton 💬 Remarque ouvre le champ à la demande.", _maquette_b()),
			p("C", "Fiche avant / après", "Les objets proposés passent un par un en grand. La fiche montre l'état actuel à gauche et tes changements à droite.", _maquette_c()),
		],
	}]
