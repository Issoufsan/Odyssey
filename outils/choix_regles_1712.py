# choix_regles_1712.py : 3 maquettes de « Les règles du jeu » pour le site des choix (propositions A, B, C).

import fabriquer_choix as f                                                  # Blocs communs et chemins du site des choix.

OUTILS = f.RACINE / "outils"                                                 # Dossier des outils du projet.

SUJETS = (                                                                   # Les 5 sujets affichés dans l'onglet Règles.
	("races", "Races, familles et groupes", "prévue"),                       # Règles sur les personnages et créatures.
	("elements", "Éléments (forces et faiblesses)", "dans le jeu"),          # Tableau des 7 éléments du combat.
	("xp", "XP et points par niveau", "dans le jeu"),                        # Courbe d'expérience et points de stats.
	("qualite", "Qualité des objets", "prévue"),                             # Les 4 niveaux de qualité d'équipement.
	("maitrise", "Maîtrise des armes", "prévu en v0.2"),                     # Règle à venir en v0.2.
)

RACES = (                                                                    # Les 4 races avec leur état, avantage et défaut.
	{"nom": "Humains", "etat": "prévue", "avantage": "+10 % d'XP gagnée", "defaut": "Aucun élément renforcé", "persos": ("heros", "lysa", "jin")},
	{"nom": "Elfes", "etat": "prévue", "avantage": "Sorts plus forts", "defaut": "Craignent le Feu", "persos": ()},
	{"nom": "Gobelins", "etat": "prévue", "avantage": "Rapides et plus forts en groupe", "defaut": "Moins de vie", "persos": ()},
	{"nom": "Bêtes (plus tard)", "etat": "prévue", "avantage": "Frappent plus fort", "defaut": "Sorts plus faibles", "persos": ()},
)

PORTRAITS = {                                                                # Portraits déjà générés par choix_atelier_1612.py (Humains uniquement).
	"heros": ("Héros", "images/atelier/heros.png"),                          # Le héros du jeu.
	"lysa": ("Lysa", "images/atelier/lysa.png"),                             # La compagne Lysa.
	"jin": ("Jin", "images/atelier/jin.png"),                                # Le compagnon Jin.
}

ELEMENTS = (                                                                 # Vrais chiffres tirés de jeu/combat/elements.gd (Ombre remplace Ténèbres).
	("Feu", "#ff8c33", "Plante", "Eau, Terre, Feu"),                         # Ishkar : fort contre Plante, faible contre Eau/Terre/Feu.
	("Eau", "#4d80ff", "Feu, Terre", "Plante, Eau"),                         # Vaëlis : fort contre Feu/Terre, faible contre Plante/Eau.
	("Plante", "#66d959", "Eau, Terre", "Feu, Plante"),                      # Sylve : fort contre Eau/Terre, faible contre Feu/Plante.
	("Terre", "#bf734d", "Feu, Foudre", "Plante"),                           # Korrun : fort contre Feu/Foudre, faible contre Plante.
	("Foudre", "#ffe64d", "Eau", "Terre, Foudre"),                           # Zéphyrine : fort contre Eau, faible contre Terre/Foudre.
	("Lumière", "#fff2bf", "Ombre", "Lumière"),                              # Aurel : fort contre Ombre, faible contre Lumière.
	("Ombre", "#b373f2", "Lumière", "Ombre"),                                # Nyxa : remplace Ténèbres, fort contre Lumière, faible contre Ombre.
)

PALIERS_XP = (                                                               # Vrais paliers tirés de jeu/systemes/progression.gd : 5 × n × (n + 3).
	("Nv 1 → 2", "20 XP", "20 XP"),                                          # Environ 3 slimes.
	("Nv 2 → 3", "50 XP", "70 XP"),                                          # Total cumulé : 70 XP.
	("Nv 3 → 4", "90 XP", "160 XP"),                                         # Total cumulé : 160 XP.
	("Nv 4 → 5", "140 XP", "300 XP"),                                        # Total cumulé : 300 XP.
	("Nv 5 → 6", "200 XP", "500 XP"),                                        # Total cumulé : 500 XP.
	("Nv 6 → 7", "270 XP", "770 XP"),                                        # Niveau conseillé pour Gorn : 7 à 8.
)

QUALITES = (                                                                 # Les 4 qualités d'objets déjà prévues dans l'atelier.
	("Commun", "#9a948c", "Objet simple, aucun bonus spécial."),               # Qualité de base.
	("Rare", "#5299f2", "Objet plus fort avec un meilleur bonus."),          # Qualité bleue.
	("Épique", "#b06ce8", "Objet puissant trouvé plus loin dans l'aventure."), # Qualité violette.
	("Légendaire", "#f0b84d", "Objet unique et très rare."),                 # Qualité or.
)

MAITRISES = (                                                                # Les 3 rangs de maîtrise des armes (prévu en v0.2).
	("Débutant", "Maniement de base de l'arme."),                            # Premier rang.
	("Confirmé", "Meilleurs coups et précision en hausse."),                 # Deuxième rang.
	("Maître", "Coups spéciaux débloqués et dégâts au maximum."),            # Troisième rang.
)

CSS_COMPLEMENT = """
.rg-boite { max-width: 960px; margin: 0 auto; }
.rg-barre-haut { display: flex; align-items: center; justify-content: space-between; gap: 10px; flex-wrap: wrap; background: var(--case, #201c18); border: 1px solid var(--bord, #3a332c); border-radius: 10px; padding: 10px 12px; }
.rg-onglets { display: flex; flex-wrap: wrap; gap: 8px; }
.rg-badge { display: inline-flex; align-items: center; padding: 2px 9px; border-radius: 999px; font-size: 13px; font-weight: 700; border: 1px solid currentColor; }
.rg-badge-jeu { color: #6dd472; background: rgba(109, 212, 114, 0.12); }
.rg-badge-prevu { color: #f0b84d; background: rgba(240, 184, 77, 0.12); }
.rg-badge-modif { color: #8cc4ff; background: rgba(140, 196, 255, 0.14); }
.rg-accordeon { border: 1px solid var(--bord, #3a332c); border-radius: 10px; background: var(--case, #201c18); padding: 6px 12px; }
.rg-accordeon summary { cursor: pointer; padding: 8px 2px; font-weight: 700; font-size: 17px; display: flex; align-items: center; justify-content: space-between; gap: 10px; list-style: none; }
.rg-accordeon-corps { padding: 10px 0 6px; border-top: 1px solid var(--bord, #3a332c); display: flex; flex-direction: column; gap: 12px; }
.rg-trois-cases { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 10px; }
.rg-case-info { background: var(--bg, #161412); border: 1px solid var(--bord, #3a332c); border-radius: 8px; padding: 10px 12px; }
.rg-case-titre { font-weight: 700; color: var(--or, #f0b84d); margin-bottom: 4px; font-size: 14px; }
.rg-grille-races { display: grid; grid-template-columns: repeat(auto-fit, minmax(260px, 1fr)); gap: 10px; }
.rg-carte-race { background: var(--bg, #161412); border: 1px solid var(--bord, #3a332c); border-radius: 10px; padding: 12px; display: flex; flex-direction: column; gap: 8px; }
.rg-portraits { display: flex; flex-wrap: wrap; gap: 8px; margin-top: 4px; }
.rg-portrait-puce { display: inline-flex; align-items: center; gap: 6px; background: var(--case2, #2b2520); border: 1px solid var(--bord, #3a332c); border-radius: 8px; padding: 4px 8px; font-size: 14px; font-weight: 600; }
.rg-portrait-puce img { width: 28px; height: 28px; }
.rg-fiche-sept { display: flex; align-items: center; justify-content: space-between; gap: 10px; flex-wrap: wrap; background: var(--bg, #161412); border: 1px dashed var(--bord, #3a332c); border-radius: 8px; padding: 8px 12px; }
.rg-table { width: 100%; border-collapse: collapse; font-size: 15px; }
.rg-table th, .rg-table td { border: 1px solid var(--bord, #3a332c); padding: 8px 10px; text-align: left; vertical-align: middle; }
.rg-table th { background: var(--case2, #2b2520); color: var(--doux, #b8aea0); font-weight: 700; }
.rg-modif-ligne { display: flex; align-items: center; justify-content: space-between; gap: 10px; flex-wrap: wrap; background: rgba(140, 196, 255, 0.08); border: 1px solid #5299f2; border-radius: 8px; padding: 8px 12px; }
.rg-pied-envoi { background: var(--case, #201c18); border: 1px solid var(--bord, #3a332c); border-radius: 10px; padding: 12px; display: flex; flex-direction: column; gap: 10px; }
.rg-pied-actions { display: flex; justify-content: flex-end; align-items: center; gap: 10px; flex-wrap: wrap; }
.rg-input-cell { width: 100%; min-height: 36px; padding: 4px 8px; border-radius: 6px; border: 1px solid var(--bord, #3a332c); background: var(--bg, #161412); color: var(--ink, #f4efe6); font-family: inherit; font-size: 15px; }
.rg-input-modif { border-color: #5299f2; background: rgba(82, 153, 242, 0.12); color: #8cc4ff; font-weight: 700; }
"""


# Aucune nouvelle image à copier : réutilise les portraits de choix_atelier_1612.
def images() -> None:
	pass                                                                     # Les portraits Humains sont déjà dans images/atelier/.


# Renvoie la pastille d'état d'une règle (« dans le jeu », « prévue » ou « prévu en v0.2 »).
def _badge_etat(etat: str) -> str:
	classe = "rg-badge-jeu" if etat == "dans le jeu" else "rg-badge-prevu"   # Vert si déjà dans le jeu, or si à venir.
	return f'<span class="rg-badge {classe}">{etat}</span>'                  # Retourne la pastille HTML.


# Renvoie la barre d'onglets de l'atelier avec l'onglet « Règles » actif.
def _barre_atelier() -> str:
	return (                                                                 # Simule la barre de l'atelier avec le nouvel onglet Règles.
		'<div class="rg-barre-haut">'
		'<div class="rg-onglets">'
		'<span class="at-btn">Personnages</span>'
		'<span class="at-btn">Objets</span>'
		'<span class="at-btn">Monstres</span>'
		'<span class="at-btn at-actif">Règles</span>'
		"</div>"
		'<span class="rg-badge rg-badge-modif">1 règle modifiée : +3 → +4 pts/niv</span>'
		"</div>"
	)


# Renvoie les 3 cases séparées (RACE, FAMILLE, GROUPE) demandées par Issouf.
def _trois_cases() -> str:
	return (                                                                 # Sépare clairement race, famille de monstres et groupe.
		'<div class="rg-trois-cases">'
		'<div class="rg-case-info"><div class="rg-case-titre">RACE (personnages)</div><div>Humains, Elfes, Gobelins · Bêtes plus tard</div></div>'
		'<div class="rg-case-info"><div class="rg-case-titre">FAMILLE (monstres)</div><div>Golems, loups, gelées</div></div>'
		'<div class="rg-case-info"><div class="rg-case-titre">GROUPE (allégeance)</div><div>Guerriers, Guilde, culte d\'assassins</div></div>'
		"</div>"
	)


# Renvoie la liste des portraits Humains (héros, Lysa, Jin uniquement).
def _portraits_race(cles: tuple) -> str:
	if not cles:                                                             # Aucun portrait pour les races sans image dans l'atelier.
		return '<div class="at-doux" style="font-size:14px">Pas encore de portrait dans cette race.</div>'
	puces = []                                                               # Liste des puces portrait + nom.
	for cle in cles:                                                         # Parcourt les personnages de cette race.
		nom, chemin = PORTRAITS[cle]                                         # Récupère le nom affiché et le chemin de l'image.
		puces.append(f'<span class="rg-portrait-puce"><img src="{chemin}" alt="{nom}">{nom}</span>')
	return '<div class="rg-portraits">' + "".join(puces) + "</div>"          # Regroupe les portraits sur une ligne.


# Renvoie les cartes des 4 races + la fiche de Sept (« Race : inconnue »).
def _bloc_races(avec_portraits: bool = True) -> str:
	cartes = []                                                              # Liste des cartes HTML par race.
	for r in RACES:                                                          # Parcourt Humains, Elfes, Gobelins, Bêtes.
		portraits = _portraits_race(r["persos"]) if avec_portraits else ""   # Ajoute les portraits si demandé.
		cartes.append(                                                       # Assemble la carte de cette race.
			'<div class="rg-carte-race">'
			f'<div style="display:flex;justify-content:space-between;align-items:center;gap:8px"><strong>{r["nom"]}</strong>{_badge_etat(r["etat"])}</div>'
			f'<div style="font-size:14px"><strong style="color:#6dd472">Avantage :</strong> {r["avantage"]}</div>'
			f'<div style="font-size:14px"><strong style="color:#ff9e92">Défaut :</strong> {r["defaut"]}</div>'
			+ portraits
			+ "</div>"
		)
	fiche_sept = (                                                           # Fiche spéciale de Sept avec sa race inconnue.
		'<div class="rg-fiche-sept">'
		'<div><strong>Sept</strong> <span class="at-doux">· Fiche personnage</span></div>'
		'<span class="rg-badge rg-badge-prevu">Race : inconnue</span>'
		"</div>"
	)
	return _trois_cases() + '<div class="rg-grille-races">' + "".join(cartes) + "</div>" + fiche_sept


# Renvoie le tableau des 7 éléments avec leurs vrais multiplicateurs.
def _bloc_elements() -> str:
	lignes = []                                                              # Lignes HTML du tableau des éléments.
	for nom, coul, fort, faible in ELEMENTS:                                 # Parcourt les 7 éléments de elements.gd.
		lignes.append(                                                       # Ajoute la ligne de l'élément.
			"<tr>"
			f'<td><span style="color:{coul};font-weight:700">● {nom}</span></td>'
			f"<td>{fort}</td><td>{faible}</td>"
			"</tr>"
		)
	return (                                                                 # Tableau complet avec les multiplicateurs du jeu.
		'<div class="at-doux" style="font-size:14px">Fort = ×2 (« Super efficace ! ») · Faible = ×0,5 (« Pas très efficace... ») · Neutre = ×1</div>'
		'<table class="rg-table"><thead><tr><th>Élément</th><th>Fort contre (×2)</th><th>Faible contre (×0,5)</th></tr></thead>'
		"<tbody>" + "".join(lignes) + "</tbody></table>"
	)


# Renvoie les vraies règles d'XP, de stats et le chiffre modifié (3 → 4 points par niveau).
def _bloc_xp() -> str:
	paliers = "".join(f"<tr><td>{nv}</td><td>{xp}</td><td>{tot}</td></tr>" for nv, xp, tot in PALIERS_XP)
	return (                                                                 # Montre la règle modifiée puis les vrais chiffres de progression.gd.
		'<div class="rg-modif-ligne">'
		'<div><strong>Points à répartir par niveau :</strong> <span class="at-doux">3</span> → '
		'<button type="button" class="at-btn" style="padding:2px 10px;min-height:28px">−</button> '
		'<strong style="color:#8cc4ff;margin:0 4px">4</strong> '
		'<button type="button" class="at-btn" style="padding:2px 10px;min-height:28px">+</button></div>'
		'<span class="rg-badge rg-badge-modif">Modifié</span>'
		"</div>"
		'<div class="at-doux" style="font-size:14px">Formule : 5 × niveau × (niveau + 3) · Niveau max : 30 · Stats au départ : 5 partout · Sort : 4 PM · Défaite : -10 % pièces</div>'
		'<table class="rg-table"><thead><tr><th>Palier</th><th>XP demandée</th><th>Total depuis Nv 1</th></tr></thead>'
		"<tbody>" + paliers + "</tbody></table>"
	)


# Renvoie les 4 qualités d'objets.
def _bloc_qualite() -> str:
	lignes = []                                                              # Lignes des 4 qualités.
	for nom, coul, desc in QUALITES:                                         # Parcourt Commun, Rare, Épique, Légendaire.
		lignes.append(f'<tr><td><span style="color:{coul};font-weight:700">● {nom}</span></td><td>{desc}</td></tr>')
	return '<table class="rg-table"><thead><tr><th>Qualité</th><th>Effet</th></tr></thead><tbody>' + "".join(lignes) + "</tbody></table>"


# Renvoie les 3 niveaux de maîtrise des armes (prévu en v0.2).
def _bloc_maitrise() -> str:
	lignes = "".join(f"<tr><td><strong>{nom}</strong></td><td>{desc}</td></tr>" for nom, desc in MAITRISES)
	return (                                                                 # Bloc Maîtrise avec l'étiquette prévu en v0.2.
		'<div style="display:flex;align-items:center;gap:8px"><span class="at-doux">Règle à venir :</span>' + _badge_etat("prévu en v0.2") + "</div>"
		'<table class="rg-table"><thead><tr><th>Rang</th><th>Effet prévu</th></tr></thead><tbody>' + lignes + "</tbody></table>"
	)


# Renvoie le bloc commun « Remarque pour Claude » et bouton « Envoyer à Claude ».
def _pied_envoi(exemple: str) -> str:
	return (                                                                 # Présent dans chacune des 3 propositions.
		'<div class="rg-pied-envoi">'
		'<div class="at-groupe-champ">'
		'<label class="at-label">Remarque pour Claude</label>'
		f'<textarea class="at-zone" rows="2">{exemple}</textarea>'
		"</div>"
		'<div class="rg-pied-actions">'
		'<span class="at-doux" style="font-size:14px">1 chiffre modifié : Points par niveau (3 → 4)</span>'
		'<button type="button" class="at-btn at-btn-or">Envoyer à Claude</button>'
		"</div></div>"
	)


# Proposition A : une page avec une section repliée par sujet, Races ouverte au départ.
def _maquette_a() -> str:
	contenus = {                                                             # Associe chaque clé de sujet à son contenu HTML.
		"races": _bloc_races(avec_portraits=True),                           # Races + portraits + Sept.
		"elements": _bloc_elements(),                                        # Tableau des 7 éléments.
		"xp": _bloc_xp(),                                                    # XP et points par niveau.
		"qualite": _bloc_qualite(),                                          # Qualité des objets.
		"maitrise": _bloc_maitrise(),                                        # Maîtrise des armes (v0.2).
	}
	sections = []                                                            # Les 5 blocs <details> empilés.
	for cle, titre, etat in SUJETS:                                          # Parcourt les 5 sujets dans l'ordre.
		ouvert = " open" if cle in ("races", "xp") else ""                   # Races et XP sont ouverts au départ.
		sections.append(                                                     # Crée la section repliable.
			f'<details class="rg-accordeon"{ouvert}>'
			f'<summary><span>{titre}</span>{_badge_etat(etat)}</summary>'
			f'<div class="rg-accordeon-corps">{contenus[cle]}</div>'
			"</details>"
		)
	return (                                                                 # Assemble la maquette A dans 960 px.
		'<div class="at rg-boite">'
		+ _barre_atelier()
		+ "".join(sections)
		+ _pied_envoi("Passer à 4 points par niveau et garder +10 % d'XP pour les Humains.")
		+ "</div>"
	)


# Proposition B : menu des sujets à gauche, sujet choisi à droite en grand (cartes de races avec portraits).
def _maquette_b() -> str:
	menu = []                                                                # Boutons du menu de gauche.
	for i, (_, titre, etat) in enumerate(SUJETS):                            # Parcourt les 5 sujets.
		actif = " at-actif" if i == 0 else ""                                # « Races » est sélectionné à gauche.
		menu.append(                                                         # Item de menu avec son étiquette d'état sous le titre.
			f'<div class="at-liste-item{actif}" style="flex-direction:column;align-items:flex-start;gap:4px">'
			f'<span><strong>{titre}</strong></span>'
			f'<span class="rg-badge {"rg-badge-jeu" if etat == "dans le jeu" else "rg-badge-prevu"}" style="font-size:11px;padding:1px 7px;white-space:nowrap">{etat}</span>'
			"</div>"
		)
	apercu_autres = (                                                        # Rappelle les autres sujets avec les vrais chiffres en dessous.
		'<div class="rg-case-info">'
		'<div class="rg-case-titre">Aperçu rapide des autres onglets</div>'
		'<div style="font-size:14px"><strong>Éléments :</strong> 7 éléments · Fort ×2, Faible ×0,5 · ' + _badge_etat("dans le jeu") + "</div>"
		'<div style="font-size:14px"><strong>XP :</strong> 5×n×(n+3), points/niv 3 → <strong style="color:#8cc4ff">4</strong> · ' + _badge_etat("dans le jeu") + "</div>"
		'<div style="font-size:14px"><strong>Qualité :</strong> Commun, Rare, Épique, Légendaire · ' + _badge_etat("prévue") + "</div>"
		'<div style="font-size:14px"><strong>Maîtrise :</strong> Débutant, Confirmé, Maître · ' + _badge_etat("prévu en v0.2") + "</div>"
		"</div>"
	)
	fiche_droite = (                                                         # Panneau droit en grand pour le sujet Races.
		'<div class="at-fiche">'
		'<div style="display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap">'
		'<h3 class="at-fiche-titre">Races, familles et groupes</h3>' + _badge_etat("prévue") + "</div>"
		+ _bloc_races(avec_portraits=True)
		+ apercu_autres
		+ "</div>"
	)
	return (                                                                 # Assemble la maquette B (menu gauche + fiche droite).
		'<div class="at rg-boite">'
		+ _barre_atelier()
		+ '<div class="at-corps-a"><div class="at-liste">' + "".join(menu) + "</div>" + fiche_droite + "</div>"
		+ _pied_envoi("J'aime bien voir les portraits dans chaque carte de race.")
		+ "</div>"
	)


# Proposition C : tableau à cases modifiables par sujet, façon tableur (valeur du jeu vs nouvelle valeur).
def _maquette_c() -> str:
	lignes = (                                                               # Lignes du tableur couvrant les 5 sujets avec les vrais chiffres.
		("Races · Humains (bonus XP)", "prévue", "+10 % d'XP", "+10 % d'XP", False),
		("Races · Elfes", "prévue", "Sorts forts / craint Feu", "Sorts forts / craint Feu", False),
		("Races · Gobelins", "prévue", "Rapides / moins de vie", "Rapides / moins de vie", False),
		("Races · Bêtes (plus tard)", "prévue", "Frappent fort / sorts faibles", "Frappent fort / sorts faibles", False),
		("Personnage · Sept", "prévue", "Race : inconnue", "Race : inconnue", False),
		("Éléments · Ombre", "dans le jeu", "×2 Lumière / ×0,5 Ombre", "×2 Lumière / ×0,5 Ombre", False),
		("Éléments · Feu", "dans le jeu", "×2 Plante / ×0,5 Eau, Terre, Feu", "×2 Plante / ×0,5 Eau, Terre, Feu", False),
		("XP · Points par niveau", "dans le jeu", "3 points", "4 points", True),
		("XP · Palier Nv 1 → 2 (5×n×(n+3))", "dans le jeu", "20 XP", "20 XP", False),
		("Qualité des objets", "prévue", "Commun, Rare, Épique, Légendaire", "Commun, Rare, Épique, Légendaire", False),
		("Maîtrise des armes", "prévu en v0.2", "Débutant, Confirmé, Maître", "Débutant, Confirmé, Maître", False),
	)
	corps_table = []                                                         # Construit chaque ligne du tableur.
	for regle, etat, val_jeu, val_nouv, modif in lignes:                     # Parcourt les règles modifiables.
		classe_in = "rg-input-cell rg-input-modif" if modif else "rg-input-cell"   # Met en bleu les cases modifiées.
		corps_table.append(                                                  # Ajoute la ligne avec valeur du jeu et champ éditable.
			"<tr>"
			f"<td><strong>{regle}</strong></td>"
			f"<td>{_badge_etat(etat)}</td>"
			f'<td class="at-doux">{val_jeu}</td>'
			f'<td><input class="{classe_in}" type="text" value="{val_nouv}" aria-label="{regle}"></td>'
			"</tr>"
		)
	return (                                                                 # Assemble la maquette C façon tableur dans 960 px.
		'<div class="at rg-boite">'
		+ _barre_atelier()
		+ _trois_cases()
		+ '<div class="at-fiche">'
		'<table class="rg-table">'
		'<thead><tr><th>Sujet et règle</th><th>État</th><th>Valeur du jeu</th><th>Nouvelle valeur</th></tr></thead>'
		"<tbody>" + "".join(corps_table) + "</tbody></table>"
		'<div style="margin-top:8px">' + _portraits_race(("heros", "lysa", "jin")) + "</div>"
		"</div>"
		+ _pied_envoi("J'ai changé les points par niveau (3 → 4).")
		+ "</div>"
	)


# La page du site des choix pour l'onglet « Règles » de l'atelier.
def pages() -> list:
	style = "<style>" + (OUTILS / "atelier_maquette.css").read_text(encoding="utf-8") + CSS_COMPLEMENT + "</style>"   # Styles atelier + compléments.
	p = lambda *a: dict(f.proposition(*a), libre=True)                       # « libre » : pleine largeur de 960 px.
	return [{                                                                # Renvoie la page unique avec les 3 propositions A, B, C.
		"id": "regles_jeu",
		"nom": "Les règles du jeu",
		"titre": "Les règles du jeu",
		"intro": "Un nouvel onglet « Règles » dans l'atelier pour lire et modifier toutes les règles du jeu (races, éléments, XP, qualité, maîtrise) avec les vrais chiffres actuels.",
		"choisir": [
			p("A", "Sections repliées par sujet", "Chaque sujet a sa section repliée (Races ouverte au départ) avec les portraits Humains, la fiche de Sept et les vrais chiffres du jeu.", style + _maquette_a()),
			p("B", "Menu à gauche et fiches à droite", "Tu choisis le sujet à gauche et tu le vois en grand à droite, avec une carte par race et ses portraits.", _maquette_b()),
			p("C", "Tableau façon tableur", "Toutes les règles en tableau avec la valeur du jeu à gauche et la nouvelle valeur modifiable juste à côté.", _maquette_c()),
		],
	}]
