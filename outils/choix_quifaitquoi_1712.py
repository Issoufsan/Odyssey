# choix_quifaitquoi_1712.py : 3 maquettes de « Qui fait quoi » pour le site des choix (propositions A, B, C).

import json                                                                  # Pour passer les données Python au JavaScript.
import fabriquer_choix as f                                                  # Blocs communs et chemins du site des choix.

OUTILS = f.RACINE / "outils"                                                 # Dossier des outils du projet.

ORDRE_MODELES = ("Gemini", "Haiku", "Sonnet", "Opus")                        # Ordre d'affichage des 4 modèles.

MODELES = {                                                                  # Les 4 modèles au choix avec couleur et phrase simple.
	"Gemini": {                                                              # Modèle Gemini (réserve séparée).
		"couleur": "#6dd472",                                                # Vert clair lisible sur fond sombre.
		"fond": "rgba(109, 212, 114, 0.14)",                                 # Fond vert léger pour les pastilles.
		"phrase": "sa propre réserve, n'utilise pas celle de Claude",        # Explication simple pour débutant.
	},
	"Haiku": {                                                               # Modèle Haiku (Claude léger).
		"couleur": "#70c4ff",                                                # Bleu ciel lisible sur fond sombre.
		"fond": "rgba(112, 196, 255, 0.14)",                                 # Fond bleu léger pour les pastilles.
		"phrase": "Claude léger, pour lire et publier",                      # Explication simple pour débutant.
	},
	"Sonnet": {                                                              # Modèle Sonnet (Claude moyen).
		"couleur": "#f0b84d",                                                # Or lisible sur fond sombre.
		"fond": "rgba(240, 184, 77, 0.14)",                                  # Fond or léger pour les pastilles.
		"phrase": "Claude moyen, pour du code borné",                        # Explication simple pour débutant.
	},
	"Opus": {                                                                # Modèle Opus (Claude le plus puissant).
		"couleur": "#d08cff",                                                # Violet clair lisible sur fond sombre.
		"fond": "rgba(208, 140, 255, 0.14)",                                 # Fond violet léger pour les pastilles.
		"phrase": "Claude le plus puissant, le plus cher",                   # Explication simple pour débutant.
	},
}

SUJETS = ("Jeu", "Sites", "Histoire", "Organisation")                        # Ordre des sujets dans la proposition A.

# Liste unique des tâches, utilisée par les trois propositions A, B et C (coûts = chiffres d'exemple).
TACHES = (
	{"id": "sites_pages", "sujet": "Sites", "nom": "Sites : pages, retouches", "qui": "Gemini", "remplacant": "Sonnet", "note": "", "cout": 14, "recents": (("Mise à jour du site des choix", 12), ("Ajout d'un onglet d'aide", 16))},
	{"id": "maquettes", "sujet": "Sites", "nom": "Maquettes", "qui": "Gemini", "remplacant": "Opus", "note": "", "cout": 36, "recents": (("Maquettes des règles du jeu", 38), ("Maquettes des Nains", 34))},
	{"id": "code_petit", "sujet": "Jeu", "nom": "Code du jeu : petite fonction, bug ciblé", "qui": "Gemini", "remplacant": "Sonnet", "note": "", "cout": 16, "recents": (("Correction d'un bouton du menu", 14), ("Petite aide sur l'inventaire", 18))},
	{"id": "code_gros", "sujet": "Jeu", "nom": "Code du jeu : structure, combat, bloc commun", "qui": "Opus", "remplacant": "aucun", "note": "ne dépend pas de Gemini", "cout": 82, "recents": (("Système de combat commun", 85), ("Structure des personnages", 79))},
	{"id": "tests", "sujet": "Jeu", "nom": "Tests et chasse aux bugs", "qui": "Gemini", "remplacant": "Sonnet", "note": "", "cout": 18, "recents": (("Vérification après ajout d'objets", 17), ("Chasse aux bugs sur la carte", 19))},
	{"id": "captures", "sujet": "Jeu", "nom": "Captures et images", "qui": "Gemini", "remplacant": "Sonnet", "note": "", "cout": 12, "recents": (("Captures du village de départ", 11), ("Découpe de portraits", 13))},
	{"id": "histoire_ecrire", "sujet": "Histoire", "nom": "Histoire et dialogues : écrire", "qui": "Gemini", "remplacant": "Sonnet", "note": "", "cout": 22, "recents": (("Dialogues de la place du village", 24), ("Rencontre avec les Nains", 20))},
	{"id": "histoire_drive", "sujet": "Histoire", "nom": "Document de l'histoire : le mettre dans le Drive", "qui": "Haiku", "remplacant": "aucun", "note": "", "cout": 4, "recents": (("Envoi du chapitre 1 dans le Drive", 4), ("Mise à jour des fiches personnages", 4))},
	{"id": "notes_sites", "sujet": "Organisation", "nom": "Lire les notes des sites et y répondre", "qui": "Haiku", "remplacant": "aucun", "note": "", "cout": 6, "recents": (("Lecture des notes du matin", 5), ("Réponse aux remarques sur les menus", 7))},
	{"id": "sites_ligne", "sujet": "Organisation", "nom": "Mettre les sites en ligne", "qui": "Haiku", "remplacant": "aucun", "note": "", "cout": 4, "recents": (("Publication du site des choix", 4), ("Publication de l'atelier", 4))},
	{"id": "chercher_web", "sujet": "Organisation", "nom": "Chercher sur Internet", "qui": "Haiku", "remplacant": "aucun", "note": "", "cout": 8, "recents": (("Vérification d'une fonction Godot", 7), ("Recherche de sons libres", 9))},
	{"id": "relire_decider", "sujet": "Organisation", "nom": "Relire le travail et décider", "qui": "Opus", "remplacant": "aucun", "note": "", "cout": 64, "recents": (("Relecture des maquettes du jour", 62), ("Décision sur la suite du projet", 66))},
)

CSS_COMPLEMENT = """
.qf-boite { max-width: 960px; margin: 0 auto; }
.qf-haut { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 10px; background: var(--case, #201c18); border: 1px solid var(--bord, #3a332c); border-radius: 10px; padding: 12px; }
.qf-quota { display: inline-flex; align-items: center; gap: 10px; background: var(--bg, #161412); border: 1px solid var(--bord, #3a332c); border-radius: 999px; padding: 6px 14px; cursor: pointer; font-weight: 700; min-height: 44px; user-select: none; }
.qf-quota input { width: 20px; height: 20px; accent-color: #ff8a7a; cursor: pointer; }
.qf-quota.qf-quota-on { border-color: #ff8a7a; background: rgba(255, 138, 122, 0.14); color: #ffb8b0; }
.qf-mention { font-size: 13px; color: var(--doux, #b8aea0); background: var(--bg, #161412); border: 1px dashed var(--bord, #3a332c); border-radius: 8px; padding: 6px 10px; }
.qf-legende { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 8px; }
.qf-legende-item { background: var(--case, #201c18); border: 1px solid var(--bord, #3a332c); border-radius: 8px; padding: 8px 10px; font-size: 13px; }
.qf-pastille { display: inline-flex; align-items: center; gap: 5px; padding: 2px 9px; border-radius: 999px; font-size: 13px; font-weight: 700; border: 1px solid currentColor; white-space: nowrap; flex-shrink: 0; }
.qf-table { width: 100%; border-collapse: collapse; font-size: 14px; }
.qf-table th, .qf-table td { border: 1px solid var(--bord, #3a332c); padding: 8px 10px; text-align: left; vertical-align: middle; }
.qf-table th { background: var(--case2, #2b2520); color: var(--doux, #b8aea0); font-weight: 700; }
.qf-sujet-row td { background: var(--case2, #2b2520); color: var(--or, #f0b84d); font-weight: 700; font-size: 15px; }
.qf-select { min-height: 38px; padding: 4px 8px; border-radius: 8px; border: 1px solid var(--bord, #3a332c); background: var(--bg, #161412); color: var(--ink, #f4efe6); font-family: inherit; font-size: 14px; font-weight: 600; cursor: pointer; }
.qf-barre-wrap { display: flex; align-items: center; gap: 8px; min-width: 120px; }
.qf-barre-fond { flex: 1; height: 10px; background: var(--bg, #161412); border: 1px solid var(--bord, #3a332c); border-radius: 999px; overflow: hidden; }
.qf-barre-val { height: 100%; border-radius: 999px; transition: width 0.2s; }
.qf-colonnes { display: grid; grid-template-columns: repeat(4, 1fr); gap: 10px; }
@container (max-width: 720px) { .qf-colonnes { grid-template-columns: repeat(2, 1fr); } }
@container (max-width: 460px) { .qf-colonnes { grid-template-columns: 1fr; } }
.qf-col { background: var(--case, #201c18); border: 2px solid var(--bord, #3a332c); border-radius: 10px; padding: 10px; display: flex; flex-direction: column; gap: 8px; min-height: 220px; cursor: pointer; transition: border-color 0.15s, background-color 0.15s; }
.qf-col.qf-col-cible { border-style: dashed; border-color: var(--or, #f0b84d); }
.qf-col-tete { display: flex; flex-direction: column; gap: 4px; padding-bottom: 8px; border-bottom: 1px solid var(--bord, #3a332c); }
.qf-carte { background: var(--bg, #161412); border: 1px solid var(--bord, #3a332c); border-radius: 8px; padding: 9px; display: flex; flex-direction: column; gap: 6px; cursor: pointer; transition: border-color 0.15s, transform 0.1s; }
.qf-carte.qf-carte-sel { border: 2px solid var(--or, #f0b84d); background: var(--case2, #2b2520); }
.qf-carte.qf-carte-relais { border-color: #ff8a7a; }
.qf-c-corps { display: grid; grid-template-columns: 290px 1fr; gap: 12px; }
@container (max-width: 700px) { .qf-c-corps { grid-template-columns: 1fr; } }
.qf-c-liste { display: flex; flex-direction: column; gap: 6px; }
.qf-c-item { display: flex; align-items: center; justify-content: space-between; gap: 8px; padding: 9px 10px; border-radius: 8px; background: var(--case, #201c18); border: 1px solid var(--bord, #3a332c); cursor: pointer; text-align: left; color: var(--ink, #f4efe6); font-family: inherit; font-size: 14px; min-height: 44px; width: 100%; min-width: 0; }
.qf-c-item.qf-c-actif { border-color: var(--or, #f0b84d); background: var(--case2, #2b2520); font-weight: 700; }
.qf-c-grille { display: grid; grid-template-columns: repeat(2, 1fr); gap: 8px; }
@container (max-width: 520px) { .qf-c-grille { grid-template-columns: 1fr; } }
.qf-c-modele-btn { display: flex; flex-direction: column; align-items: flex-start; gap: 4px; padding: 10px 12px; border-radius: 10px; border: 2px solid var(--bord, #3a332c); background: var(--bg, #161412); color: var(--ink, #f4efe6); cursor: pointer; text-align: left; font-family: inherit; min-height: 76px; }
.qf-c-modele-btn.qf-m-actif { background: var(--case2, #2b2520); }
.qf-pied { display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 10px; background: var(--case, #201c18); border: 1px solid var(--bord, #3a332c); border-radius: 10px; padding: 12px; }
.qf-resume { background: var(--bg, #161412); border: 1px solid var(--or, #f0b84d); border-radius: 8px; padding: 10px 12px; font-size: 14px; display: none; }
.qf-resume.qf-visible { display: block; }
.qf-tag-relais { font-size: 12px; color: #ffb8b0; font-weight: 700; }
"""


# Aucune image à copier pour cette page.
def images() -> None:
	pass                                                                     # Tout est dessiné avec les couleurs et blocs HTML.


# Renvoie la légende des 4 modèles avec leur couleur et leur phrase simple.
def _legende_modeles() -> str:
	blocs = []                                                               # Liste des 4 cartes de légende.
	for nom in ORDRE_MODELES:                                                # Parcourt Gemini, Haiku, Sonnet, Opus.
		info = MODELES[nom]                                                  # Récupère couleur et phrase du modèle.
		blocs.append(                                                        # Ajoute la carte de légende.
			'<div class="qf-legende-item">'
			f'<span class="qf-pastille" style="color:{info["couleur"]};background:{info["fond"]}">● {nom}</span>'
			f'<div class="at-doux" style="font-size:13px;margin-top:4px">{info["phrase"]}</div>'
			"</div>"
		)
	return '<div class="qf-legende">' + "".join(blocs) + "</div>"            # Retourne la grille des 4 modèles.


# Renvoie la barre du haut commune : interrupteur quota + mention chiffres d'exemple.
def _barre_haut(prefixe: str) -> str:
	return (                                                                 # Barre commune aux trois maquettes.
		'<div class="qf-haut">'
		f'<label class="qf-quota" id="{prefixe}-quota-label">'
		f'<input type="checkbox" id="{prefixe}-quota">'
		"<span>Gemini n'a plus de quota</span>"
		"</label>"
		'<div class="qf-mention">Coût moyen : <strong>Chiffres d\'exemple</strong> (les vrais viendront du suivi des tâches).</div>'
		"</div>"
	)


# Renvoie le pied de page commun : boutons « Remettre les choix de Claude », « Envoyer mes changements » et zone résumé.
def _pied_actions(prefixe: str) -> str:
	return (                                                                 # Zone d'actions en bas de chaque maquette.
		'<div class="qf-pied">'
		f'<button type="button" class="at-btn" id="{prefixe}-reset">Remettre les choix de Claude</button>'
		f'<button type="button" class="at-btn at-btn-or" id="{prefixe}-envoyer">Envoyer mes changements</button>'
		"</div>"
		f'<div class="qf-resume" id="{prefixe}-resume" aria-live="polite"></div>'
	)


# Renvoie le bloc JS commun (données sérialisées + helpers de résumé) pour une maquette isolée.
def _donnees_js() -> str:
	taches_json = json.dumps(TACHES, ensure_ascii=False)                     # Liste des tâches en JSON.
	modeles_json = json.dumps(MODELES, ensure_ascii=False)                   # Infos des modèles en JSON.
	ordre_json = json.dumps(ORDRE_MODELES, ensure_ascii=False)               # Ordre des 4 modèles en JSON.
	sujets_json = json.dumps(SUJETS, ensure_ascii=False)                     # Ordre des 4 sujets en JSON.
	return (                                                                 # Variables locales de la fonction IIFE.
		f"const BASE_TACHES = {taches_json};"
		f"const MODELES = {modeles_json};"
		f"const ORDRE_MODELES = {ordre_json};"
		f"const SUJETS = {sujets_json};"
	)


# Proposition A : tableau rangé par sujet, avec 2 listes déroulantes et barre de coût moyen.
def _maquette_a() -> str:
	return (                                                                 # Structure HTML + script isolé de la proposition A.
		'<div class="at qf-boite" id="qa-racine">'
		+ _barre_haut("qa")
		+ _legende_modeles()
		+ '<div style="overflow-x:auto">'
		'<table class="qf-table">'
		'<thead><tr><th>Tâche</th><th>Qui fait</th><th>Remplaçant si Gemini n\'a plus de quota</th><th>Coût moyen (exemple)</th></tr></thead>'
		'<tbody id="qa-corps"></tbody>'
		"</table>"
		"</div>"
		+ _pied_actions("qa")
		+ "<script>(function(){"
		+ _donnees_js()
		+ """
		let etat = BASE_TACHES.map(t => Object.assign({}, t));               // Copie modifiable des choix.
		const corps = document.getElementById('qa-corps');                   // Corps du tableau A.
		const chkQuota = document.getElementById('qa-quota');                // Case à cocher quota Gemini.
		const lblQuota = document.getElementById('qa-quota-label');          // Étiquette du bouton quota.
		const boxResume = document.getElementById('qa-resume');              // Zone d'affichage du résumé.

		function modeleActif(t) {                                            // Retourne le modèle réellement utilisé selon le quota.
			if (chkQuota.checked && t.qui === 'Gemini' && t.remplacant !== 'aucun') return t.remplacant;
			return t.qui;
		}

		function optionsSelect(liste, valeur) {                              // Construit les options HTML d'une liste déroulante.
			return liste.map(v => '<option value="' + v + '"' + (v === valeur ? ' selected' : '') + '>' + v + '</option>').join('');
		}

		function dessiner() {                                                // Redessine tout le tableau rangé par sujet.
			lblQuota.classList.toggle('qf-quota-on', chkQuota.checked);      // Met en évidence l'interrupteur si actif.
			let html = '';                                                   // Chaîne HTML accumulée.
			SUJETS.forEach(sujet => {                                        // Parcourt Jeu, Sites, Histoire, Organisation.
				html += '<tr class="qf-sujet-row"><td colspan="4">' + sujet + '</td></tr>';
				etat.filter(t => t.sujet === sujet).forEach(t => {           // Tâches de ce sujet.
					const actif = modeleActif(t);                            // Modèle affiché selon l'état du quota.
					const remplace = chkQuota.checked && t.qui === 'Gemini' && t.remplacant !== 'aucun';
					const info = MODELES[actif];                             // Couleur du modèle actif.
					const pct = Math.min(100, Math.round(t.cout));           // Largeur de la barre d'exemple.
					html += '<tr>';
					html += '<td><strong>' + t.nom + '</strong>';
					if (remplace) html += '<div class="qf-tag-relais">Gemini sans quota → remplacé par ' + actif + '</div>';
					else if (t.note) html += '<div class="at-doux" style="font-size:12px">' + t.note + '</div>';
					html += '</td>';
					html += '<td><select class="qf-select qa-qui" data-id="' + t.id + '" style="border-color:' + info.couleur + ';color:' + info.couleur + '">' + optionsSelect(ORDRE_MODELES, t.qui) + '</select></td>';
					html += '<td><select class="qf-select qa-remp" data-id="' + t.id + '">' + optionsSelect(['aucun', 'Haiku', 'Sonnet', 'Opus'], t.remplacant) + '</select></td>';
					html += '<td><div class="qf-barre-wrap"><div class="qf-barre-fond"><div class="qf-barre-val" style="width:' + pct + '%;background:' + info.couleur + '"></div></div><span style="min-width:34px;text-align:right">' + t.cout + '</span></div></td>';
					html += '</tr>';
				});
			});
			corps.innerHTML = html;                                          // Met à jour le tableau.
			corps.querySelectorAll('.qa-qui').forEach(sel => {               // Écoute les changements de modèle principal.
				sel.addEventListener('change', function() {
					const t = etat.find(x => x.id === this.dataset.id);      // Trouve la tâche modifiée.
					if (t) { t.qui = this.value; dessiner(); }               // Enregistre et redessine.
				});
			});
			corps.querySelectorAll('.qa-remp').forEach(sel => {              // Écoute les changements de remplaçant.
				sel.addEventListener('change', function() {
					const t = etat.find(x => x.id === this.dataset.id);      // Trouve la tâche modifiée.
					if (t) { t.remplacant = this.value; dessiner(); }        // Enregistre et redessine.
				});
			});
		}

		chkQuota.addEventListener('change', dessiner);                       // Rafraîchit dès qu'on bascule le quota.
		document.getElementById('qa-reset').addEventListener('click', function() {
			etat = BASE_TACHES.map(t => Object.assign({}, t));               // Remet les choix de Claude.
			chkQuota.checked = false;                                        // Désactive la simulation de panne.
			boxResume.classList.remove('qf-visible');                        // Cache l'ancien résumé.
			dessiner();                                                      // Redessine l'écran.
		});
		document.getElementById('qa-envoyer').addEventListener('click', function() {
			const modifs = [];                                               // Liste des différences avec la base.
			etat.forEach((t, i) => {                                         // Compare chaque tâche à l'original.
				const orig = BASE_TACHES[i];
				if (t.qui !== orig.qui || t.remplacant !== orig.remplacant) {
					modifs.push('• <strong>' + t.nom + '</strong> : qui ' + orig.qui + ' → ' + t.qui + ' · remplaçant ' + orig.remplacant + ' → ' + t.remplacant);
				}
			});
			boxResume.innerHTML = modifs.length ? '<strong>Résumé des changements (maquette, rien n\\'est envoyé) :</strong><br>' + modifs.join('<br>') : '<strong>Aucun changement</strong> par rapport aux choix de Claude (maquette, rien n\\'est envoyé).';
			boxResume.classList.add('qf-visible');                           // Affiche le résumé sous les boutons.
		});
		dessiner();                                                          // Premier affichage au chargement.
		})();</script></div>"""
	)


# Proposition B : 4 colonnes par modèle, cartes déplaçables en touchant la carte puis la colonne.
def _maquette_b() -> str:
	return (                                                                 # Structure HTML + script isolé de la proposition B.
		'<div class="at qf-boite" id="qb-racine">'
		+ _barre_haut("qb")
		+ '<div class="at-doux" id="qb-aide" style="font-size:14px">Touche une carte pour la choisir, puis touche une colonne pour la déplacer.</div>'
		'<div class="qf-colonnes" id="qb-colonnes"></div>'
		+ _pied_actions("qb")
		+ "<script>(function(){"
		+ _donnees_js()
		+ """
		let etat = BASE_TACHES.map(t => Object.assign({}, t));               // Copie modifiable des tâches.
		let selectionId = null;                                              // Identifiant de la carte sélectionnée.
		const zoneCols = document.getElementById('qb-colonnes');             // Conteneur des 4 colonnes.
		const aide = document.getElementById('qb-aide');                     // Ligne d'aide tactile.
		const chkQuota = document.getElementById('qb-quota');                // Interrupteur quota Gemini.
		const lblQuota = document.getElementById('qb-quota-label');          // Étiquette de l'interrupteur.
		const boxResume = document.getElementById('qb-resume');              // Zone du résumé en bas.

		function modeleActif(t) {                                            // Retourne la colonne où la tâche s'affiche.
			if (chkQuota.checked && t.qui === 'Gemini' && t.remplacant !== 'aucun') return t.remplacant;
			return t.qui;
		}

		function optionsRemp(valeur) {                                       // Options de remplaçant dans chaque carte.
			return ['aucun', 'Haiku', 'Sonnet', 'Opus'].map(v => '<option value="' + v + '"' + (v === valeur ? ' selected' : '') + '>' + v + '</option>').join('');
		}

		function dessiner() {                                                // Redessine les 4 colonnes et leurs cartes.
			lblQuota.classList.toggle('qf-quota-on', chkQuota.checked);      // Style actif sur le bouton quota.
			if (selectionId) {                                               // Met à jour le message d'aide.
				const sel = etat.find(x => x.id === selectionId);
				aide.innerHTML = 'Carte choisie : <strong>' + (sel ? sel.nom : '') + '</strong> — touche maintenant une colonne pour la déplacer (ou retouche la carte pour annuler).';
			} else {
				aide.textContent = 'Touche une carte pour la choisir, puis touche une colonne pour la déplacer.';
			}
			let html = '';                                                   // HTML des 4 colonnes.
			ORDRE_MODELES.forEach(mod => {                                   // Gemini, Haiku, Sonnet, Opus.
				const info = MODELES[mod];                                   // Couleur et phrase du modèle.
				const cartes = etat.filter(t => modeleActif(t) === mod);     // Tâches actuellement dans cette colonne.
				const total = cartes.reduce((s, t) => s + t.cout, 0);        // Coût total d'exemple en haut de colonne.
				const cible = selectionId ? ' qf-col-cible' : '';            // Met en avant les colonnes quand une carte est prête.
				html += '<div class="qf-col' + cible + '" data-col="' + mod + '" style="border-color:' + (selectionId ? info.couleur : 'var(--bord, #3a332c)') + '">';
				html += '<div class="qf-col-tete">';
				html += '<div style="display:flex;justify-content:space-between;align-items:center;gap:6px"><span class="qf-pastille" style="color:' + info.couleur + ';background:' + info.fond + '">● ' + mod + '</span><span style="font-weight:700;font-size:13px">Total : ' + total + ' (ex.)</span></div>';
				html += '<div class="at-doux" style="font-size:12px">' + info.phrase + '</div>';
				html += '</div>';
				cartes.forEach(t => {                                        // Dessine chaque carte de tâche.
					const selCls = selectionId === t.id ? ' qf-carte-sel' : '';
					const rel = chkQuota.checked && t.qui === 'Gemini' && t.remplacant !== 'aucun';
					const relCls = rel ? ' qf-carte-relais' : '';
					html += '<div class="qf-carte' + selCls + relCls + '" data-id="' + t.id + '">';
					html += '<div style="font-weight:700;font-size:13px">' + t.nom + '</div>';
					if (rel) html += '<div class="qf-tag-relais">Remplace Gemini</div>';
					html += '<div style="display:flex;align-items:center;justify-content:space-between;gap:6px;font-size:12px">';
					html += '<span class="at-doux" style="font-size:12px;white-space:nowrap">Remplaçant :</span>';
					html += '<select class="qf-select qb-remp" data-id="' + t.id + '" style="min-height:30px;font-size:12px;padding:2px 6px">' + optionsRemp(t.remplacant) + '</select>';
					html += '</div>';
					html += '<div class="at-doux" style="font-size:12px">Coût moyen : ' + t.cout + ' (exemple)</div>';
					html += '</div>';
				});
				html += '</div>';
			});
			zoneCols.innerHTML = html;                                       // Injecte les 4 colonnes.

			zoneCols.querySelectorAll('.qb-remp').forEach(sel => {           // Empêche le clic sur le select de sélectionner la carte.
				sel.addEventListener('click', function(e) { e.stopPropagation(); });
				sel.addEventListener('change', function(e) {
					e.stopPropagation();                                     // Garde le changement local.
					const t = etat.find(x => x.id === this.dataset.id);
					if (t) { t.remplacant = this.value; dessiner(); }
				});
			});
			zoneCols.querySelectorAll('.qf-carte').forEach(carte => {        // Sélectionne ou désélectionne une carte au clic/toucher.
				carte.addEventListener('click', function(e) {
					const choisie = etat.find(x => x.id === selectionId);     // La carte déjà choisie, s'il y en a une.
					if (choisie && modeleActif(choisie) !== this.parentElement.dataset.col) return;   // Autre colonne : le clic y déplace la carte choisie.
					e.stopPropagation();                                     // Évite de déclencher le clic de la colonne parente.
					const id = this.dataset.id;
					selectionId = (selectionId === id) ? null : id;          // Bascule la sélection.
					dessiner();
				});
			});
			zoneCols.querySelectorAll('.qf-col').forEach(col => {            // Déplace la carte choisie dans la colonne touchée.
				col.addEventListener('click', function() {
					if (!selectionId) return;                                // Rien à déplacer si aucune carte choisie.
					const t = etat.find(x => x.id === selectionId);
					if (t) { t.qui = this.dataset.col; }                     // Change le modèle principal de la tâche.
					selectionId = null;                                      // Libère la sélection après déplacement.
					dessiner();
				});
			});
		}

		chkQuota.addEventListener('change', dessiner);                       // Met à jour les colonnes quand le quota change.
		document.getElementById('qb-reset').addEventListener('click', function() {
			etat = BASE_TACHES.map(t => Object.assign({}, t));               // Remet les choix de Claude.
			selectionId = null;                                              // Annule toute sélection en cours.
			chkQuota.checked = false;                                        // Désactive la panne Gemini.
			boxResume.classList.remove('qf-visible');                        // Cache le résumé.
			dessiner();
		});
		document.getElementById('qb-envoyer').addEventListener('click', function() {
			const modifs = [];                                               // Liste des changements effectués.
			etat.forEach((t, i) => {
				const orig = BASE_TACHES[i];
				if (t.qui !== orig.qui || t.remplacant !== orig.remplacant) {
					modifs.push('• <strong>' + t.nom + '</strong> : qui ' + orig.qui + ' → ' + t.qui + ' · remplaçant ' + orig.remplacant + ' → ' + t.remplacant);
				}
			});
			boxResume.innerHTML = modifs.length ? '<strong>Résumé des changements (maquette, rien n\\'est envoyé) :</strong><br>' + modifs.join('<br>') : '<strong>Aucun changement</strong> par rapport aux choix de Claude (maquette, rien n\\'est envoyé).';
			boxResume.classList.add('qf-visible');                           // Affiche le résumé.
		});
		dessiner();                                                          // Premier rendu au chargement.
		})();</script></div>"""
	)


# Proposition C : liste des tâches à gauche avec pastille, fiche détaillée de la tâche à droite.
def _maquette_c() -> str:
	return (                                                                 # Structure HTML + script isolé de la proposition C.
		'<div class="at qf-boite" id="qc-racine">'
		+ _barre_haut("qc")
		+ '<div class="qf-c-corps">'
		'<div class="qf-c-liste" id="qc-liste"></div>'
		'<div class="at-fiche" id="qc-fiche"></div>'
		"</div>"
		+ _pied_actions("qc")
		+ "<script>(function(){"
		+ _donnees_js()
		+ """
		let etat = BASE_TACHES.map(t => Object.assign({}, t));               // Copie modifiable des tâches.
		let actifId = etat[0].id;                                            // Tâche affichée dans la fiche de droite.
		const zoneListe = document.getElementById('qc-liste');               // Liste des tâches à gauche.
		const zoneFiche = document.getElementById('qc-fiche');               // Fiche détaillée à droite.
		const chkQuota = document.getElementById('qc-quota');                // Interrupteur quota Gemini.
		const lblQuota = document.getElementById('qc-quota-label');          // Étiquette de l'interrupteur.
		const boxResume = document.getElementById('qc-resume');              // Zone de résumé en bas.

		function modeleActif(t) {                                            // Retourne le modèle actif selon le quota Gemini.
			if (chkQuota.checked && t.qui === 'Gemini' && t.remplacant !== 'aucun') return t.remplacant;
			return t.qui;
		}

		function dessiner() {                                                // Redessine la liste à gauche et la fiche à droite.
			lblQuota.classList.toggle('qf-quota-on', chkQuota.checked);      // Met en relief l'interrupteur si coché.
			let htmlListe = '';                                              // HTML de la colonne de gauche.
			etat.forEach(t => {                                              // Parcourt les 12 tâches.
				const mod = modeleActif(t);                                  // Modèle actif pour la pastille.
				const info = MODELES[mod];                                   // Couleur du modèle actif.
				const cls = t.id === actifId ? ' qf-c-actif' : '';           // Surbrillance de la tâche choisie.
				htmlListe += '<button type="button" class="qf-c-item' + cls + '" data-id="' + t.id + '">';
				htmlListe += '<span>' + t.nom + '</span>';
				htmlListe += '<span class="qf-pastille" style="color:' + info.couleur + ';background:' + info.fond + '">● ' + mod + '</span>';
				htmlListe += '</button>';
			});
			zoneListe.innerHTML = htmlListe;                                 // Met à jour la liste de gauche.

			const t = etat.find(x => x.id === actifId) || etat[0];           // Tâche courante à droite.
			const orig = BASE_TACHES.find(x => x.id === t.id);               // Conseil de départ de Claude.
			const actif = modeleActif(t);                                    // Modèle actif (ou remplaçant).
			const remplace = chkQuota.checked && t.qui === 'Gemini' && t.remplacant !== 'aucun';
			let htmlFiche = '<div style="display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap">';
			htmlFiche += '<h3 class="at-fiche-titre" style="margin:0">' + t.nom + '</h3>';
			htmlFiche += '<span class="qf-pastille" style="color:' + MODELES[actif].couleur + ';background:' + MODELES[actif].fond + '">● ' + actif + '</span>';
			htmlFiche += '</div>';
			if (remplace) {                                                  // Préviens si le remplaçant a pris le relais.
				htmlFiche += '<div class="qf-tag-relais">Gemini n\\'a plus de quota → cette tâche passe à ' + actif + '.</div>';
			}
			htmlFiche += '<div><strong>Qui fait cette tâche ?</strong></div>';
			htmlFiche += '<div class="qf-c-grille">';
			ORDRE_MODELES.forEach(mod => {                                   // 4 gros boutons avec leur phrase simple.
				const info = MODELES[mod];
				const estChoisi = t.qui === mod;
				htmlFiche += '<button type="button" class="qf-c-modele-btn' + (estChoisi ? ' qf-m-actif' : '') + '" data-mod="' + mod + '" style="border-color:' + (estChoisi ? info.couleur : 'var(--bord, #3a332c)') + '">';
				htmlFiche += '<span class="qf-pastille" style="color:' + info.couleur + ';background:' + info.fond + '">● ' + mod + '</span>';
				htmlFiche += '<span class="at-doux" style="font-size:13px">' + info.phrase + '</span>';
				htmlFiche += '</button>';
			});
			htmlFiche += '</div>';
			htmlFiche += '<div style="display:flex;align-items:center;justify-content:space-between;gap:10px;flex-wrap:wrap;background:var(--bg, #161412);border:1px solid var(--bord, #3a332c);border-radius:8px;padding:10px">';
			htmlFiche += '<div><strong>Remplaçant si Gemini n\\'a plus de quota :</strong>' + (t.note ? ' <span class="at-doux" style="font-size:13px">(' + t.note + ')</span>' : '') + '</div>';
			htmlFiche += '<select class="qf-select" id="qc-remp">' + ['aucun', 'Haiku', 'Sonnet', 'Opus'].map(v => '<option value="' + v + '"' + (v === t.remplacant ? ' selected' : '') + '>' + v + '</option>').join('') + '</select>';
			htmlFiche += '</div>';
			htmlFiche += '<div style="background:var(--bg, #161412);border:1px solid var(--bord, #3a332c);border-radius:8px;padding:10px;font-size:14px">';
			htmlFiche += '<strong>Conseil de Claude (choix de départ) :</strong> ' + orig.qui + ' · remplaçant : ' + orig.remplacant + (orig.note ? ' (' + orig.note + ')' : '');
			htmlFiche += '</div>';
			const pct = Math.min(100, Math.round(t.cout));                   // Barre de coût moyen d'exemple.
			htmlFiche += '<div style="background:var(--bg, #161412);border:1px solid var(--bord, #3a332c);border-radius:8px;padding:10px;display:flex;flex-direction:column;gap:6px">';
			htmlFiche += '<div style="display:flex;justify-content:space-between;align-items:center"><strong>Coût moyen (Chiffres d\\'exemple)</strong><span>' + t.cout + '</span></div>';
			htmlFiche += '<div class="qf-barre-fond"><div class="qf-barre-val" style="width:' + pct + '%;background:' + MODELES[actif].couleur + '"></div></div>';
			htmlFiche += '<div class="at-doux" style="font-size:13px;margin-top:4px"><strong>Dernières tâches faites (exemples) :</strong></div>';
			t.recents.forEach(r => {                                         // Affiche les 2 exemples récents.
				htmlFiche += '<div style="display:flex;justify-content:space-between;font-size:13px"><span>• ' + r[0] + '</span><span class="at-doux">' + r[1] + ' (ex.)</span></div>';
			});
			htmlFiche += '</div>';
			zoneFiche.innerHTML = htmlFiche;                                 // Met à jour la fiche à droite.

			zoneListe.querySelectorAll('.qf-c-item').forEach(btn => {        // Clic sur une tâche à gauche.
				btn.addEventListener('click', function() {
					actifId = this.dataset.id;                               // Sélectionne la tâche.
					dessiner();
				});
			});
			zoneFiche.querySelectorAll('.qf-c-modele-btn').forEach(btn => {  // Clic sur un des 4 gros boutons de modèle.
				btn.addEventListener('click', function() {
					t.qui = this.dataset.mod;                                // Change le modèle de la tâche.
					dessiner();
				});
			});
			const selRemp = document.getElementById('qc-remp');              // Liste déroulante du remplaçant.
			if (selRemp) {
				selRemp.addEventListener('change', function() {
					t.remplacant = this.value;                               // Enregistre le nouveau remplaçant.
					dessiner();
				});
			}
		}

		chkQuota.addEventListener('change', dessiner);                       // Met à jour dès qu'on bascule l'interrupteur.
		document.getElementById('qc-reset').addEventListener('click', function() {
			etat = BASE_TACHES.map(t => Object.assign({}, t));               // Remet les choix de Claude.
			chkQuota.checked = false;                                        // Désactive la panne Gemini.
			boxResume.classList.remove('qf-visible');                        // Cache le résumé.
			dessiner();
		});
		document.getElementById('qc-envoyer').addEventListener('click', function() {
			const modifs = [];                                               // Liste des changements effectués.
			etat.forEach((t, i) => {
				const orig = BASE_TACHES[i];
				if (t.qui !== orig.qui || t.remplacant !== orig.remplacant) {
					modifs.push('• <strong>' + t.nom + '</strong> : qui ' + orig.qui + ' → ' + t.qui + ' · remplaçant ' + orig.remplacant + ' → ' + t.remplacant);
				}
			});
			boxResume.innerHTML = modifs.length ? '<strong>Résumé des changements (maquette, rien n\\'est envoyé) :</strong><br>' + modifs.join('<br>') : '<strong>Aucun changement</strong> par rapport aux choix de Claude (maquette, rien n\\'est envoyé).';
			boxResume.classList.add('qf-visible');                           // Affiche le résumé.
		});
		dessiner();                                                          // Premier affichage au chargement.
		})();</script></div>"""
	)


# La page du site des choix « Qui fait quoi ».
def pages() -> list:
	style = "<style>" + (OUTILS / "atelier_maquette.css").read_text(encoding="utf-8") + CSS_COMPLEMENT + "</style>"   # Styles atelier + compléments.
	p = lambda *a: dict(f.proposition(*a), libre=True)                       # « libre » : pleine largeur de 960 px.
	return [{                                                                # Renvoie la page unique avec les 3 propositions A, B, C.
		"id": "qui_fait_quoi",
		"nom": "Qui fait quoi",
		"titre": "Qui fait quoi : choisir quel modèle d'IA fait chaque tâche",
		"intro": "Trois façons d'organiser les tâches entre Gemini, Haiku, Sonnet et Opus, avec un remplaçant si Gemini n'a plus de quota et un aperçu du coût (chiffres d'exemple).",
		"choisir": [
			p("A", "Tableau par sujet", "Toutes les tâches en tableau, rangées par sujet, avec deux listes déroulantes et une barre de coût moyen.", style + _maquette_a()),
			p("B", "Colonnes par modèle", "4 colonnes (Gemini, Haiku, Sonnet, Opus) : tu touches une carte puis une colonne pour la déplacer, avec le coût total en haut.", _maquette_b()),
			p("C", "Liste et fiche", "La liste des tâches à gauche avec la pastille du modèle, et à droite la fiche complète avec 4 gros boutons et le conseil de Claude.", _maquette_c()),
		],
	}]
