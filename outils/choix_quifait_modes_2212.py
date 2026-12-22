# choix_quifait_modes_2212.py : 3 maquettes (A, B, C) pour « Qui fait quoi » réglable mode par mode (22/12).

import json                                                                  # Pour lire le fichier JSON et passer les données au JavaScript.
import fabriquer_choix as f                                                  # Blocs communs et chemins du site des choix.

OUTILS = f.RACINE / "outils"                                                 # Dossier des outils du projet.
DONNEES_JSON = OUTILS / "odyssey_donnees" / "qui_fait_quoi.json"             # Fichier des vraies tâches et couleurs des modèles.

ORDRE_MODELES = ("Gemini", "Haiku", "Sonnet", "Opus")                        # Ordre d'affichage des 4 modèles.
REMPLACANTS = ("aucun", "Haiku", "Sonnet", "Opus")                           # Choix possibles pour le remplaçant.
SUJETS = ("Jeu", "Sites", "Histoire", "Organisation")                        # Ordre des sujets (tableau par sujet du 17/12).

MODES = (                                                                    # Les 3 modes à égalité avec libellé simple.
	{"id": "eco", "nom": "🔋 Éco", "aide": "Économise au maximum les réserves de Claude."},
	{"id": "normal", "nom": "⚖️ Normal", "aide": "Équilibre entre Gemini et Claude au quotidien."},
	{"id": "plein", "nom": "🚀 Plein régime", "aide": "Qualité maximale, avec remplaçant Claude si besoin."},
)

NIVEAUX_GEMINI = {                                                           # Détail des 3 niveaux Gemini (affiché, non modifiable).
	"rapide": {"nom": "rapide", "modele": "Hydrogen low", "aide": "Hydrogen low (rapide) : lire, petites corrections, textes", "couleur": "#7ee081"},
	"precis": {"nom": "précis", "modele": "Hydrogen medium", "aide": "Hydrogen medium (précis) : bug ciblé, tests, maquettes", "couleur": "#6dd472"},
	"gros": {"nom": "gros", "modele": "Hydrogen high", "aide": "Hydrogen high (gros) : grosse fonction", "couleur": "#48b850"},
}

NIVEAU_PAR_TACHE = {                                                         # Niveau Gemini conseillé pour chaque tâche.
	"sites_pages": "rapide",                                                 # Petites retouches sur les sites.
	"maquettes": "precis",                                                   # Création de maquettes.
	"code_petit": "precis",                                                  # Petite fonction ou bug ciblé.
	"code_gros": "gros",                                                     # Grosse fonction ou bloc commun.
	"tests": "precis",                                                       # Tests et chasse aux bugs.
	"captures": "rapide",                                                    # Captures et images simples.
	"histoire_ecrire": "rapide",                                             # Rédaction de textes et dialogues.
	"histoire_drive": "rapide",                                              # Envoi de documents dans le Drive.
	"notes_sites": "rapide",                                                 # Lecture des notes des sites.
	"sites_ligne": "rapide",                                                 # Mise en ligne des sites.
	"chercher_web": "rapide",                                                # Recherche et lecture sur Internet.
	"relire_decider": "gros",                                                # Relecture globale et décisions.
}

CSS_COMPLEMENT = """
.qm-boite { max-width: 960px; margin: 0 auto; }                              /* Conteneur principal largeur 960 px. */
.qm-haut { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 10px; background: var(--case, #201c18); border: 1px solid var(--bord, #3a332c); border-radius: 10px; padding: 12px; } /* Barre du haut. */
.qm-quota { display: inline-flex; align-items: center; gap: 10px; background: var(--bg, #161412); border: 1px solid var(--bord, #3a332c); border-radius: 999px; padding: 6px 14px; cursor: pointer; font-weight: 700; min-height: 44px; user-select: none; } /* Interrupteur quota. */
.qm-quota input { width: 20px; height: 20px; accent-color: #ff8a7a; cursor: pointer; } /* Case à cocher quota. */
.qm-quota.qm-quota-on { border-color: #ff8a7a; background: rgba(255, 138, 122, 0.14); color: #ffb8b0; } /* État actif quota. */
.qm-legende { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 8px; } /* Grille des 4 modèles. */
.qm-legende-item { background: var(--case, #201c18); border: 1px solid var(--bord, #3a332c); border-radius: 8px; padding: 8px 10px; font-size: 13px; } /* Carte légende modèle. */
.qm-legende-gemini { background: var(--bg, #161412); border: 1px dashed var(--bord, #3a332c); border-radius: 8px; padding: 8px 10px; font-size: 13px; display: flex; flex-wrap: wrap; gap: 8px; align-items: center; } /* Légende des 3 niveaux Gemini. */
.qm-pastille { display: inline-flex; align-items: center; gap: 5px; padding: 2px 9px; border-radius: 999px; font-size: 13px; font-weight: 700; border: 1px solid currentColor; white-space: nowrap; } /* Pastille colorée. */
.qm-niveau { display: inline-flex; align-items: center; gap: 4px; padding: 1px 7px; border-radius: 6px; font-size: 12px; font-weight: 700; background: rgba(109, 212, 114, 0.12); border: 1px solid rgba(109, 212, 114, 0.45); color: #9be89f; cursor: help; white-space: nowrap; } /* Étiquette niveau Gemini. */
.qm-onglets { display: flex; flex-wrap: wrap; gap: 8px; align-items: center; } /* Barre des onglets de mode. */
.qm-onglet { min-height: 44px; padding: 8px 14px; border-radius: 10px; border: 2px solid var(--bord, #3a332c); background: var(--bg, #161412); color: var(--ink, #f4efe6); font-family: inherit; font-size: 14px; font-weight: 700; cursor: pointer; } /* Bouton onglet mode. */
.qm-onglet.qm-actif { border-color: var(--or, #f0b84d); background: var(--case2, #2b2520); color: var(--or, #f0b84d); } /* Onglet mode sélectionné. */
.qm-barre-sujets { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 8px; } /* Barre bouton Tout ouvrir. */
.qm-sujet-bloc { border: 1px solid var(--bord, #3a332c); border-radius: 10px; overflow: hidden; background: var(--case, #201c18); } /* Bloc d'un sujet repliable. */
.qm-sujet-tete { width: 100%; display: flex; align-items: center; justify-content: space-between; gap: 10px; padding: 10px 12px; background: var(--case2, #2b2520); color: var(--or, #f0b84d); border: 0; font-family: inherit; font-size: 15px; font-weight: 700; cursor: pointer; text-align: left; min-height: 44px; } /* Entête cliquable du sujet. */
.qm-table { width: 100%; border-collapse: collapse; font-size: 14px; } /* Tableau par sujet. */
.qm-table th, .qm-table td { border-top: 1px solid var(--bord, #3a332c); border-right: 1px solid var(--bord, #3a332c); padding: 8px 10px; text-align: left; vertical-align: middle; } /* Cellules du tableau. */
.qm-table th:last-child, .qm-table td:last-child { border-right: 0; } /* Pas de bordure droite sur la dernière colonne. */
.qm-table th { background: var(--bg, #161412); color: var(--doux, #b8aea0); font-weight: 700; font-size: 13px; } /* Entêtes colonnes. */
.qm-select { min-height: 36px; padding: 4px 8px; border-radius: 8px; border: 1px solid var(--bord, #3a332c); background: var(--bg, #161412); color: var(--ink, #f4efe6); font-family: inherit; font-size: 13px; font-weight: 700; cursor: pointer; } /* Liste déroulante. */
.qm-cell-mode { display: flex; flex-direction: column; gap: 5px; } /* Pile Qui + Remplaçant dans une cellule. */
.qm-mini-ligne { display: flex; align-items: center; gap: 6px; font-size: 12px; color: var(--doux, #b8aea0); } /* Ligne compacte dans B. */
.qm-mini-badges { display: flex; flex-wrap: wrap; gap: 4px; margin-top: 4px; } /* Résumé des 3 modes dans C. */
.qm-mini-badge { font-size: 12px; padding: 1px 6px; border-radius: 6px; border: 1px solid var(--bord, #3a332c); background: var(--bg, #161412); } /* Pastille d'un mode dans C. */
.qm-ligne-details { background: var(--bg, #161412); } /* Ligne dépliée des 3 modes dans C. */
.qm-grille-3 { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; padding: 6px 0; } /* Grille des 3 modes dans C. */
@container (max-width: 680px) { .qm-grille-3 { grid-template-columns: 1fr; } } /* 1 colonne sur petit écran. */
.qm-carte-mode { background: var(--case, #201c18); border: 1px solid var(--bord, #3a332c); border-radius: 8px; padding: 8px; display: flex; flex-direction: column; gap: 6px; } /* Carte d'un mode dans C. */
.qm-pied { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 10px; background: var(--case, #201c18); border: 1px solid var(--bord, #3a332c); border-radius: 10px; padding: 12px; } /* Pied de maquette. */
.qm-btn-danger { border-color: #ff8a7a; color: #ffb8b0; } /* Bouton au 2e clic de confirmation. */
.qm-resume { background: var(--bg, #161412); border: 1px solid var(--or, #f0b84d); border-radius: 8px; padding: 10px 12px; font-size: 14px; display: none; } /* Zone de résumé. */
.qm-resume.qm-visible { display: block; } /* Affiche le résumé. */
.qm-tag-relais { font-size: 12px; color: #ffb8b0; font-weight: 700; margin-top: 2px; } /* Alerte remplacement quota. */
"""


# Aucune image à copier pour cette page.
def images() -> None:
	pass                                                                     # Tout est dessiné avec les couleurs et blocs HTML.


# Lit les vraies données (modèles et tâches) depuis outils/odyssey_donnees/qui_fait_quoi.json.
def _charger_donnees() -> tuple:
	brut = json.loads(DONNEES_JSON.read_text(encoding="utf-8"))              # Charge le fichier JSON officiel.
	modeles = {m["nom"]: m for m in brut["modeles"]}                         # Indexe les 4 modèles par leur nom.
	taches = []                                                              # Liste normalisée avec les 3 modes à égalité.
	for t in brut["taches"]:                                                 # Parcourt chaque vraie tâche du projet.
		modes_brut = t.get("modes", {})                                      # Récupère les modes déjà enregistrés.
		taches.append({                                                      # Construit l'objet tâche complet pour les maquettes.
			"id": t["id"],                                                   # Identifiant unique de la tâche.
			"sujet": t["sujet"],                                             # Sujet (Jeu, Sites, Histoire, Organisation).
			"nom": t["nom"],                                                 # Nom lisible de la tâche.
			"note": t.get("note", ""),                                       # Note éventuelle (ex: ne dépend pas de Gemini).
			"niveau": NIVEAU_PAR_TACHE.get(t["id"], "rapide"),               # Niveau Gemini (rapide, précis, gros).
			"modes": {                                                       # Les 3 modes à égalité : Éco, Normal, Plein régime.
				"eco": dict(modes_brut.get("eco", {"qui": t["qui"], "remplacant": t["remplacant"]})),
				"normal": {"qui": t["qui"], "remplacant": t["remplacant"]},  # Le mode Normal reçoit sa vraie colonne.
				"plein": dict(modes_brut.get("plein", {"qui": t["qui"], "remplacant": t["remplacant"]})),
			},
		})
	return modeles, taches                                                   # Retourne modèles et tâches normalisées.


# Renvoie la légende des 4 modèles et celle des 3 niveaux de Gemini.
def _legende_complete(modeles: dict) -> str:
	blocs = []                                                               # Cartes des 4 modèles principaux.
	for nom in ORDRE_MODELES:                                                # Parcourt Gemini, Haiku, Sonnet, Opus.
		info = modeles[nom]                                                  # Couleur, fond et phrase simple du modèle.
		blocs.append(                                                        # Ajoute la carte du modèle.
			'<div class="qm-legende-item">'
			f'<span class="qm-pastille" style="color:{info["couleur"]};background:{info["fond"]}">● {nom}</span>'
			f'<div class="at-doux" style="font-size:13px;margin-top:4px">{info["phrase"]}</div>'
			"</div>"
		)
	niveaux_html = " ".join(                                                 # Étiquettes des 3 niveaux Gemini.
		f'<span class="qm-niveau" title="{v["aide"]}">● {v["nom"]} ({v["modele"]})</span>'
		for v in NIVEAUX_GEMINI.values()
	)
	return (                                                                 # Retourne les 4 modèles + l'encadré niveaux Gemini.
		'<div class="qm-legende">' + "".join(blocs) + "</div>"
		'<div class="qm-legende-gemini">'
		'<strong>Détail Gemini (visible sur chaque tâche) :</strong> '
		+ niveaux_html
		+ "</div>"
	)


# Renvoie la barre du haut : simulation panne de quota + info simple.
def _barre_haut(prefixe: str) -> str:
	return (                                                                 # Barre commune aux trois maquettes.
		'<div class="qm-haut">'
		f'<label class="qm-quota" id="{prefixe}-quota-label">'
		f'<input type="checkbox" id="{prefixe}-quota">'
		"<span>Simuler : Gemini n'a plus de quota</span>"
		"</label>"
		'<div class="at-doux" style="font-size:13px">Les 3 modes (🔋 Éco, ⚖️ Normal, 🚀 Plein régime) sont réglables séparément.</div>'
		"</div>"
	)


# Renvoie la barre d'actions sous la maquette (bouton Tout ouvrir + reset en 2 clics + envoyer).
def _pied_actions(prefixe: str) -> str:
	return (                                                                 # Zone d'actions en bas de chaque maquette.
		'<div class="qm-pied">'
		f'<button type="button" class="at-btn" id="{prefixe}-reset">Remettre les choix de Claude</button>'
		f'<button type="button" class="at-btn at-btn-or" id="{prefixe}-envoyer">Voir le résumé des changements</button>'
		"</div>"
		f'<div class="qm-resume" id="{prefixe}-resume" aria-live="polite"></div>'
	)


# Sérialise les données communes pour le script isolé d'une maquette.
def _donnees_js(modeles: dict, taches: list) -> str:
	return (                                                                 # Constantes JS locales à chaque maquette.
		f"const BASE_TACHES = {json.dumps(taches, ensure_ascii=False)};"
		f"const MODELES = {json.dumps(modeles, ensure_ascii=False)};"
		f"const MODES = {json.dumps(MODES, ensure_ascii=False)};"
		f"const NIVEAUX = {json.dumps(NIVEAUX_GEMINI, ensure_ascii=False)};"
		f"const ORDRE_MODELES = {json.dumps(ORDRE_MODELES, ensure_ascii=False)};"
		f"const REMPLACANTS = {json.dumps(REMPLACANTS, ensure_ascii=False)};"
		f"const SUJETS = {json.dumps(SUJETS, ensure_ascii=False)};"
	)


# Bloc JS commun pour copier l'état, gérer le 2e clic de réinitialisation et résumer les changements.
def _helpers_js(prefixe: str) -> str:
	return f"""
		function clonerEtat() {{                                            // Copie propre des tâches et de leurs 3 modes.
			return BASE_TACHES.map(t => ({{
				id: t.id, sujet: t.sujet, nom: t.nom, note: t.note, niveau: t.niveau,
				modes: {{
					eco: Object.assign({{}}, t.modes.eco),
					normal: Object.assign({{}}, t.modes.normal),
					plein: Object.assign({{}}, t.modes.plein)
				}}
			}}));
		}}
		function modeleActif(cfg) {{                                         // Renvoie le modèle utilisé selon la simulation quota.
			if (chkQuota.checked && cfg.qui === 'Gemini' && cfg.remplacant !== 'aucun') return cfg.remplacant;
			return cfg.qui;
		}}
		function estRemplace(cfg) {{                                         // Indique si le remplaçant a pris le relais.
			return chkQuota.checked && cfg.qui === 'Gemini' && cfg.remplacant !== 'aucun';
		}}
		function optionsHtml(liste, val) {{                                  // Fabrique les options d'une liste déroulante.
			return liste.map(v => '<option value="' + v + '"' + (v === val ? ' selected' : '') + '>' + v + '</option>').join('');
		}}
		function badgeNiveau(nivId) {{                                       // Étiquette du niveau Gemini avec info-bulle.
			const n = NIVEAUX[nivId] || NIVEAUX.rapide;
			return '<span class="qm-niveau" title="' + n.aide + '">' + n.nom + ' · ' + n.modele + '</span>';
		}}
		function listerModifs() {{                                           // Compare chaque tâche et chaque mode avec l'original.
			const modifs = [];
			etat.forEach((t, i) => {{
				const orig = BASE_TACHES[i];
				MODES.forEach(m => {{
					const a = orig.modes[m.id];
					const b = t.modes[m.id];
					if (a.qui !== b.qui || a.remplacant !== b.remplacant) {{
						modifs.push('• <strong>' + t.nom + '</strong> (' + m.nom + ') : ' + a.qui + '/' + a.remplacant + ' → ' + b.qui + '/' + b.remplacant);
					}}
				}});
			}});
			return modifs;
		}}
		let confirmReset = false;                                            // État du 2e clic (jamais confirm()).
		let timerReset = null;                                               // Délai pour annuler le 1er clic.
		const btnReset = document.getElementById('{prefixe}-reset');         // Bouton réinitialiser.
		btnReset.addEventListener('click', function() {{
			if (!confirmReset) {{                                            // Premier clic : demande confirmation sur le bouton.
				confirmReset = true;
				btnReset.textContent = 'Cliquer encore pour confirmer';
				btnReset.classList.add('qm-btn-danger');
				clearTimeout(timerReset);
				timerReset = setTimeout(function() {{
					confirmReset = false;
					btnReset.textContent = 'Remettre les choix de Claude';
					btnReset.classList.remove('qm-btn-danger');
				}}, 3500);
				return;
			}}
			clearTimeout(timerReset);                                        // Deuxième clic : réinitialise vraiment.
			confirmReset = false;
			btnReset.textContent = 'Remettre les choix de Claude';
			btnReset.classList.remove('qm-btn-danger');
			etat = clonerEtat();
			chkQuota.checked = false;
			boxResume.classList.remove('qm-visible');
			dessiner();
		}});
		document.getElementById('{prefixe}-envoyer').addEventListener('click', function() {{
			const modifs = listerModifs();                                   // Liste les changements mode par mode.
			boxResume.innerHTML = modifs.length
				? '<strong>Résumé des changements (maquette, rien n\\'est envoyé) :</strong><br>' + modifs.join('<br>')
				: '<strong>Aucun changement</strong> par rapport aux choix de Claude (maquette, rien n\\'est envoyé).';
			boxResume.classList.add('qm-visible');
		}});
	"""


# Proposition A : Un onglet par mode + tableau par sujet repliable.
def _maquette_a(modeles: dict, taches: list) -> str:
	return (                                                                 # Maquette A complète et autonome.
		'<div class="at qm-boite" id="qma-racine">'
		+ _barre_haut("qma")
		+ _legende_complete(modeles)
		+ '<div class="qm-onglets" id="qma-onglets"></div>'
		'<div class="qm-barre-sujets">'
		'<span class="at-doux" id="qma-aide-mode" style="font-size:13px"></span>'
		'<button type="button" class="at-btn" id="qma-tout-ouvrir">Tout ouvrir</button>'
		"</div>"
		'<div id="qma-sujets" style="display:flex;flex-direction:column;gap:8px"></div>'
		+ _pied_actions("qma")
		+ "<script>(function(){"
		+ _donnees_js(modeles, taches)
		+ """
		const chkQuota = document.getElementById('qma-quota');               // Case quota Gemini.
		const lblQuota = document.getElementById('qma-quota-label');         // Libellé quota.
		const boxResume = document.getElementById('qma-resume');             // Zone résumé.
		const zoneOnglets = document.getElementById('qma-onglets');          // Barre des 3 modes.
		const zoneAide = document.getElementById('qma-aide-mode');           // Phrase d'aide du mode actif.
		const zoneSujets = document.getElementById('qma-sujets');            // Liste des blocs sujets.
		const btnTout = document.getElementById('qma-tout-ouvrir');          // Bouton Tout ouvrir / Tout fermer.
		let modeActif = 'normal';                                            // Mode affiché par défaut.
		let ouverts = {};                                                    // Sujets ouverts (tous repliés au départ).
		"""
		+ _helpers_js("qma")
		+ """
		let etat = clonerEtat();                                             // État modifiable des 3 modes.

		function tousOuverts() {                                             // Vérifie si tous les sujets sont dépliés.
			return SUJETS.every(s => !!ouverts[s]);
		}

		function dessiner() {                                                // Redessine onglets et tableaux par sujet.
			lblQuota.classList.toggle('qm-quota-on', chkQuota.checked);
			zoneOnglets.innerHTML = MODES.map(m =>
				'<button type="button" class="qm-onglet' + (m.id === modeActif ? ' qm-actif' : '') + '" data-mode="' + m.id + '">' + m.nom + '</button>'
			).join('');
			const infoMode = MODES.find(m => m.id === modeActif);
			zoneAide.textContent = infoMode ? infoMode.aide : '';
			btnTout.textContent = tousOuverts() ? 'Tout replier' : 'Tout ouvrir';

			zoneSujets.innerHTML = SUJETS.map(sujet => {                     // Un bloc repliable par sujet.
				const liste = etat.filter(t => t.sujet === sujet);
				const estOuvert = !!ouverts[sujet];
				let bloc = '<div class="qm-sujet-bloc">';
				bloc += '<button type="button" class="qm-sujet-tete qma-toggle" data-sujet="' + sujet + '">';
				bloc += '<span>' + (estOuvert ? '▾ ' : '▸ ') + sujet + '</span>';
				bloc += '<span class="at-doux" style="font-size:13px">' + liste.length + ' tâches</span>';
				bloc += '</button>';
				if (estOuvert) {                                             // Affiche le tableau si le sujet est ouvert.
					bloc += '<div style="overflow-x:auto"><table class="qm-table">';
					bloc += '<thead><tr><th>Tâche</th><th>Qui fait</th><th>Remplaçant si Gemini sans quota</th></tr></thead><tbody>';
					liste.forEach(t => {
						const cfg = t.modes[modeActif];
						const actif = modeleActif(cfg);
						const info = MODELES[actif];
						bloc += '<tr>';
						bloc += '<td><strong>' + t.nom + '</strong> ' + badgeNiveau(t.niveau);
						if (estRemplace(cfg)) bloc += '<div class="qm-tag-relais">Gemini sans quota → ' + actif + '</div>';
						else if (t.note) bloc += '<div class="at-doux" style="font-size:12px">' + t.note + '</div>';
						bloc += '</td>';
						bloc += '<td><select class="qm-select qma-qui" data-id="' + t.id + '" style="border-color:' + info.couleur + ';color:' + info.couleur + '">' + optionsHtml(ORDRE_MODELES, cfg.qui) + '</select></td>';
						bloc += '<td><select class="qm-select qma-remp" data-id="' + t.id + '">' + optionsHtml(REMPLACANTS, cfg.remplacant) + '</select></td>';
						bloc += '</tr>';
					});
					bloc += '</tbody></table></div>';
				}
				bloc += '</div>';
				return bloc;
			}).join('');

			zoneOnglets.querySelectorAll('.qm-onglet').forEach(btn => {        // Changement d'onglet mode.
				btn.addEventListener('click', function() { modeActif = this.dataset.mode; dessiner(); });
			});
			zoneSujets.querySelectorAll('.qma-toggle').forEach(btn => {      // Ouverture/fermeture d'un sujet.
				btn.addEventListener('click', function() {
					const s = this.dataset.sujet;
					ouverts[s] = !ouverts[s];
					dessiner();
				});
			});
			zoneSujets.querySelectorAll('.qma-qui').forEach(sel => {         // Changement du modèle principal.
				sel.addEventListener('change', function() {
					const t = etat.find(x => x.id === this.dataset.id);
					if (t) { t.modes[modeActif].qui = this.value; dessiner(); }
				});
			});
			zoneSujets.querySelectorAll('.qma-remp').forEach(sel => {        // Changement du remplaçant.
				sel.addEventListener('change', function() {
					const t = etat.find(x => x.id === this.dataset.id);
					if (t) { t.modes[modeActif].remplacant = this.value; dessiner(); }
				});
			});
		}

		btnTout.addEventListener('click', function() {                       // Bouton Tout ouvrir / Tout replier.
			const cible = !tousOuverts();
			SUJETS.forEach(s => { ouverts[s] = cible; });
			dessiner();
		});
		chkQuota.addEventListener('change', dessiner);
		dessiner();
		})();</script></div>"""
	)


# Proposition B : Les 3 modes côte à côte dans le tableau par sujet (3 colonnes).
def _maquette_b(modeles: dict, taches: list) -> str:
	return (                                                                 # Maquette B complète et autonome.
		'<div class="at qm-boite" id="qmb-racine">'
		+ _barre_haut("qmb")
		+ _legende_complete(modeles)
		+ '<div class="qm-barre-sujets">'
		'<span class="at-doux" style="font-size:13px">Les 3 modes sont affichés côte à côte sur chaque ligne pour comparer d\'un coup d\'œil.</span>'
		'<button type="button" class="at-btn" id="qmb-tout-ouvrir">Tout ouvrir</button>'
		"</div>"
		'<div id="qmb-sujets" style="display:flex;flex-direction:column;gap:8px"></div>'
		+ _pied_actions("qmb")
		+ "<script>(function(){"
		+ _donnees_js(modeles, taches)
		+ """
		const chkQuota = document.getElementById('qmb-quota');               // Case quota Gemini.
		const lblQuota = document.getElementById('qmb-quota-label');         // Libellé quota.
		const boxResume = document.getElementById('qmb-resume');             // Zone résumé.
		const zoneSujets = document.getElementById('qmb-sujets');            // Liste des blocs sujets.
		const btnTout = document.getElementById('qmb-tout-ouvrir');          // Bouton Tout ouvrir / Tout replier.
		let ouverts = {};                                                    // Sujets repliés au départ.
		"""
		+ _helpers_js("qmb")
		+ """
		let etat = clonerEtat();                                             // État modifiable des 3 modes.

		function tousOuverts() {
			return SUJETS.every(s => !!ouverts[s]);
		}

		function celluleMode(t, mId) {                                       // Fabrique la cellule d'un mode (Qui + Remplaçant).
			const cfg = t.modes[mId];
			const actif = modeleActif(cfg);
			const info = MODELES[actif];
			let h = '<div class="qm-cell-mode">';
			h += '<div class="qm-mini-ligne"><span>Qui :</span><select class="qm-select qmb-qui" data-id="' + t.id + '" data-mode="' + mId + '" style="border-color:' + info.couleur + ';color:' + info.couleur + '">' + optionsHtml(ORDRE_MODELES, cfg.qui) + '</select></div>';
			h += '<div class="qm-mini-ligne"><span>Rempl. :</span><select class="qm-select qmb-remp" data-id="' + t.id + '" data-mode="' + mId + '">' + optionsHtml(REMPLACANTS, cfg.remplacant) + '</select></div>';
			if (estRemplace(cfg)) h += '<div class="qm-tag-relais">→ ' + actif + '</div>';
			h += '</div>';
			return h;
		}

		function dessiner() {                                                // Redessine les sujets et les 3 colonnes de modes.
			lblQuota.classList.toggle('qm-quota-on', chkQuota.checked);
			btnTout.textContent = tousOuverts() ? 'Tout replier' : 'Tout ouvrir';

			zoneSujets.innerHTML = SUJETS.map(sujet => {
				const liste = etat.filter(t => t.sujet === sujet);
				const estOuvert = !!ouverts[sujet];
				let bloc = '<div class="qm-sujet-bloc">';
				bloc += '<button type="button" class="qm-sujet-tete qmb-toggle" data-sujet="' + sujet + '">';
				bloc += '<span>' + (estOuvert ? '▾ ' : '▸ ') + sujet + '</span>';
				bloc += '<span class="at-doux" style="font-size:13px">' + liste.length + ' tâches</span>';
				bloc += '</button>';
				if (estOuvert) {
					bloc += '<div style="overflow-x:auto"><table class="qm-table">';
					bloc += '<thead><tr><th>Tâche</th>' + MODES.map(m => '<th>' + m.nom + '</th>').join('') + '</tr></thead><tbody>';
					liste.forEach(t => {
						bloc += '<tr>';
						bloc += '<td><strong>' + t.nom + '</strong><div style="margin-top:4px">' + badgeNiveau(t.niveau) + '</div>';
						if (t.note) bloc += '<div class="at-doux" style="font-size:12px;margin-top:2px">' + t.note + '</div>';
						bloc += '</td>';
						MODES.forEach(m => { bloc += '<td>' + celluleMode(t, m.id) + '</td>'; });
						bloc += '</tr>';
					});
					bloc += '</tbody></table></div>';
				}
				bloc += '</div>';
				return bloc;
			}).join('');

			zoneSujets.querySelectorAll('.qmb-toggle').forEach(btn => {
				btn.addEventListener('click', function() {
					const s = this.dataset.sujet;
					ouverts[s] = !ouverts[s];
					dessiner();
				});
			});
			zoneSujets.querySelectorAll('.qmb-qui').forEach(sel => {
				sel.addEventListener('change', function() {
					const t = etat.find(x => x.id === this.dataset.id);
					if (t) { t.modes[this.dataset.mode].qui = this.value; dessiner(); }
				});
			});
			zoneSujets.querySelectorAll('.qmb-remp').forEach(sel => {
				sel.addEventListener('change', function() {
					const t = etat.find(x => x.id === this.dataset.id);
					if (t) { t.modes[this.dataset.mode].remplacant = this.value; dessiner(); }
				});
			});
		}

		btnTout.addEventListener('click', function() {
			const cible = !tousOuverts();
			SUJETS.forEach(s => { ouverts[s] = cible; });
			dessiner();
		});
		chkQuota.addEventListener('change', dessiner);
		dessiner();
		})();</script></div>"""
	)


# Proposition C : Tableau unique avec sélecteur de mode en haut + bouton par tâche pour régler les 3 modes ensemble.
def _maquette_c(modeles: dict, taches: list) -> str:
	return (                                                                 # Maquette C complète et autonome.
		'<div class="at qm-boite" id="qmc-racine">'
		+ _barre_haut("qmc")
		+ _legende_complete(modeles)
		+ '<div class="qm-barre-sujets">'
		'<label style="display:inline-flex;align-items:center;gap:8px;font-weight:700">'
		'<span>Mode affiché :</span>'
		'<select class="qm-select" id="qmc-mode-select">'
		+ "".join(f'<option value="{m["id"]}">{m["nom"]}</option>' for m in MODES)
		+ "</select></label>"
		'<button type="button" class="at-btn" id="qmc-tout-ouvrir">Tout ouvrir</button>'
		"</div>"
		'<div id="qmc-sujets" style="display:flex;flex-direction:column;gap:8px"></div>'
		+ _pied_actions("qmc")
		+ "<script>(function(){"
		+ _donnees_js(modeles, taches)
		+ """
		const chkQuota = document.getElementById('qmc-quota');               // Case quota Gemini.
		const lblQuota = document.getElementById('qmc-quota-label');         // Libellé quota.
		const boxResume = document.getElementById('qmc-resume');             // Zone résumé.
		const selMode = document.getElementById('qmc-mode-select');          // Sélecteur du mode principal.
		const zoneSujets = document.getElementById('qmc-sujets');            // Liste des blocs sujets.
		const btnTout = document.getElementById('qmc-tout-ouvrir');          // Bouton Tout ouvrir / Tout replier.
		let modeActif = 'normal';                                            // Mode sélectionné par défaut.
		selMode.value = modeActif;                                           // Synchronise la liste déroulante.
		let ouverts = {};                                                    // Sujets repliés au départ.
		let detailsTache = {};                                               // Tâches dont le panneau 3 modes est ouvert.
		"""
		+ _helpers_js("qmc")
		+ """
		let etat = clonerEtat();                                             // État modifiable des 3 modes.

		function tousOuverts() {
			return SUJETS.every(s => !!ouverts[s]);
		}

		function apercuModes(t) {                                            // Petites pastilles résumant les 3 modes sur la ligne.
			return '<div class="qm-mini-badges">' + MODES.map(m => {
				const cfg = t.modes[m.id];
				const actif = modeleActif(cfg);
				const col = MODELES[actif].couleur;
				return '<span class="qm-mini-badge" style="color:' + col + '">' + m.nom.split(' ')[0] + ' ' + actif + '</span>';
			}).join('') + '</div>';
		}

		function dessiner() {                                                // Redessine le tableau unique + fiches 3 modes.
			lblQuota.classList.toggle('qm-quota-on', chkQuota.checked);
			btnTout.textContent = tousOuverts() ? 'Tout replier' : 'Tout ouvrir';

			zoneSujets.innerHTML = SUJETS.map(sujet => {
				const liste = etat.filter(t => t.sujet === sujet);
				const estOuvert = !!ouverts[sujet];
				let bloc = '<div class="qm-sujet-bloc">';
				bloc += '<button type="button" class="qm-sujet-tete qmc-toggle" data-sujet="' + sujet + '">';
				bloc += '<span>' + (estOuvert ? '▾ ' : '▸ ') + sujet + '</span>';
				bloc += '<span class="at-doux" style="font-size:13px">' + liste.length + ' tâches</span>';
				bloc += '</button>';
				if (estOuvert) {
					bloc += '<div style="overflow-x:auto"><table class="qm-table">';
					bloc += '<thead><tr><th>Tâche</th><th>Qui fait</th><th>Remplaçant</th><th>3 modes</th></tr></thead><tbody>';
					liste.forEach(t => {
						const cfg = t.modes[modeActif];
						const actif = modeleActif(cfg);
						const info = MODELES[actif];
						const ouvert3 = !!detailsTache[t.id];
						bloc += '<tr>';
						bloc += '<td><strong>' + t.nom + '</strong> ' + badgeNiveau(t.niveau) + apercuModes(t);
						if (estRemplace(cfg)) bloc += '<div class="qm-tag-relais">Gemini sans quota → ' + actif + '</div>';
						bloc += '</td>';
						bloc += '<td><select class="qm-select qmc-qui" data-id="' + t.id + '" data-mode="' + modeActif + '" style="border-color:' + info.couleur + ';color:' + info.couleur + '">' + optionsHtml(ORDRE_MODELES, cfg.qui) + '</select></td>';
						bloc += '<td><select class="qm-select qmc-remp" data-id="' + t.id + '" data-mode="' + modeActif + '">' + optionsHtml(REMPLACANTS, cfg.remplacant) + '</select></td>';
						bloc += '<td><button type="button" class="at-btn qmc-detail-btn" data-id="' + t.id + '">' + (ouvert3 ? 'Fermer' : 'Régler 3 modes') + '</button></td>';
						bloc += '</tr>';
						if (ouvert3) {                                       // Panneau déplié pour régler les 3 modes côte à côte.
							bloc += '<tr class="qm-ligne-details"><td colspan="4"><div class="qm-grille-3">';
							MODES.forEach(m => {
								const c = t.modes[m.id];
								const a = modeleActif(c);
								const inf = MODELES[a];
								bloc += '<div class="qm-carte-mode">';
								bloc += '<strong>' + m.nom + '</strong>';
								bloc += '<div class="qm-mini-ligne"><span>Qui :</span><select class="qm-select qmc-qui" data-id="' + t.id + '" data-mode="' + m.id + '" style="border-color:' + inf.couleur + ';color:' + inf.couleur + '">' + optionsHtml(ORDRE_MODELES, c.qui) + '</select></div>';
								bloc += '<div class="qm-mini-ligne"><span>Rempl. :</span><select class="qm-select qmc-remp" data-id="' + t.id + '" data-mode="' + m.id + '">' + optionsHtml(REMPLACANTS, c.remplacant) + '</select></div>';
								bloc += '</div>';
							});
							bloc += '</div></td></tr>';
						}
					});
					bloc += '</tbody></table></div>';
				}
				bloc += '</div>';
				return bloc;
			}).join('');

			zoneSujets.querySelectorAll('.qmc-toggle').forEach(btn => {
				btn.addEventListener('click', function() {
					const s = this.dataset.sujet;
					ouverts[s] = !ouverts[s];
					dessiner();
				});
			});
			zoneSujets.querySelectorAll('.qmc-detail-btn').forEach(btn => {
				btn.addEventListener('click', function() {
					const id = this.dataset.id;
					detailsTache[id] = !detailsTache[id];
					dessiner();
				});
			});
			zoneSujets.querySelectorAll('.qmc-qui').forEach(sel => {
				sel.addEventListener('change', function() {
					const t = etat.find(x => x.id === this.dataset.id);
					if (t) { t.modes[this.dataset.mode].qui = this.value; dessiner(); }
				});
			});
			zoneSujets.querySelectorAll('.qmc-remp').forEach(sel => {
				sel.addEventListener('change', function() {
					const t = etat.find(x => x.id === this.dataset.id);
					if (t) { t.modes[this.dataset.mode].remplacant = this.value; dessiner(); }
				});
			});
		}

		selMode.addEventListener('change', function() { modeActif = this.value; dessiner(); });
		btnTout.addEventListener('click', function() {
			const cible = !tousOuverts();
			SUJETS.forEach(s => { ouverts[s] = cible; });
			dessiner();
		});
		chkQuota.addEventListener('change', dessiner);
		dessiner();
		})();</script></div>"""
	)


# La page du site des choix « Qui fait quoi par mode ».
def pages() -> list:
	modeles, taches = _charger_donnees()                                     # Lit les vraies tâches et couleurs du JSON.
	style = "<style>" + (OUTILS / "atelier_maquette.css").read_text(encoding="utf-8") + CSS_COMPLEMENT + "</style>"   # Styles atelier + compléments.
	p = lambda *a: dict(f.proposition(*a), libre=True)                       # « libre » : pleine largeur de 960 px.
	return [{                                                                # Renvoie la page unique avec les 3 propositions A, B, C.
		"id": "qui_fait_modes",
		"nom": "Qui fait quoi (par mode)",
		"titre": "Qui fait quoi : régler chaque tâche mode par mode (Éco, Normal, Plein régime)",
		"intro": "Trois façons de régler Qui fait chaque tâche et son remplaçant pour les 3 modes (🔋 Éco, ⚖️ Normal, 🚀 Plein régime), en gardant le tableau par sujet et le détail des niveaux Gemini.",
		"choisir": [
			p("A", "Un onglet par mode", "3 onglets (🔋 Éco, ⚖️ Normal, 🚀 Plein régime) au-dessus du tableau par sujet repliable. (+) Très aéré et lisible sur téléphone. (−) Un seul mode visible à la fois.", style + _maquette_a(modeles, taches)),
			p("B", "Les 3 modes côte à côte", "3 colonnes (Éco, Normal, Plein régime) dans le tableau par sujet. (+) Comparaison directe des 3 modes sur chaque ligne. (−) Tableau plus large et dense sur petit écran.", _maquette_b(modeles, taches)),
			p("C", "Sélecteur + fiche 3 modes", "Un sélecteur de mode en haut, un résumé des 3 modes sur chaque ligne et un bouton « Régler 3 modes » pour ouvrir les 3 d'un coup. (+) Compact par défaut, complet au clic. (−) Demande un clic de plus par tâche.", _maquette_c(modeles, taches)),
		],
	}]
