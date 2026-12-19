// Emploi : node outils/tester_carte.js
// Scénario de test de la carte de l'histoire (Histoire > Carte) avec captures dans captures/carte/.

const fs = require("fs"); // Vérification des dates de fichiers.
const path = require("path"); // Construction des chemins relatifs au projet.
const { executerScenario } = require("./tester_site.js"); // Moteur de pilotage Chrome sans fenêtre.

const RACINE = path.resolve(__dirname, ".."); // Racine du dépôt Odyssey.
const FICHIER_SITE = path.join(RACINE, "outils", "suivi_site", "index.html"); // Page HTML générée du site de suivi.
const FICHIER_CARTE_JSON = path.join(RACINE, "outils", "odyssey_donnees", "carte.json"); // Données JSON de la carte.
const FICHIER_CARTE_JS = path.join(RACINE, "outils", "suivi_carte.js"); // Source JS de la carte.
const FICHIER_CARTE_CSS = path.join(RACINE, "outils", "suivi_carte.css"); // Source CSS de la carte.
const DOSSIER_CAPTURES = path.join(RACINE, "captures", "carte"); // Dossier de sortie des captures PNG.

// Prépare une copie temporaire de test si index.html est plus ancien que les sources de la carte.
function preparerFichierTest() {
	if (!fs.existsSync(FICHIER_SITE)) {
		throw new Error("Page manquante : outils/suivi_site/index.html. Régénérer avec : python outils/fabriquer_suivi.py"); // Bloque si absente.
	}
	const dateSite = fs.statSync(FICHIER_SITE).mtimeMs; // Date de dernière génération du site.
	const sources = [FICHIER_CARTE_JSON, FICHIER_CARTE_JS, FICHIER_CARTE_CSS]; // Sources pouvant modifier la carte.
	const aInjecter = sources.some((src) => fs.existsSync(src) && fs.statSync(src).mtimeMs > dateSite); // Vrai si une source est plus récente.
	if (!aInjecter) return { fichier: FICHIER_SITE, temporaire: false }; // Utilise directement index.html s'il est à jour.

	console.warn("ATTENTION : outils/suivi_site/index.html n'est pas à jour. Injection temporaire des sources pour le test (sans lancer python)."); // Avertit sans lancer python.
	let html = fs.readFileSync(FICHIER_SITE, "utf8"); // Lit la page générée.
	const css = fs.readFileSync(FICHIER_CARTE_CSS, "utf8"); // Lit le CSS à jour.
	const js = fs.readFileSync(FICHIER_CARTE_JS, "utf8"); // Lit le JS à jour.
	const jsonTxt = fs.readFileSync(FICHIER_CARTE_JSON, "utf8"); // Lit carte.json à jour.

	const debCss = html.indexOf(".hc-boite {"); // Début du bloc CSS de la carte.
	const finCss = html.indexOf("</style>", debCss); // Fin de la balise style.
	if (debCss !== -1 && finCss !== -1) {
		html = html.slice(0, debCss) + css + "\n" + html.slice(finCss); // Remplace le CSS de la carte.
	}

	const debJs = html.indexOf("/* Module « Carte » du chapitre 1 pour la partie Histoire du site Odyssey. */"); // Début du JS de la carte.
	const finJs = html.indexOf("})(); // Fin module.", debJs); // Fin du JS de la carte.
	if (debJs !== -1 && finJs !== -1) {
		const blocDonnees = "D.carte_histoire = " + jsonTxt + ";\n"; // Injecte les dernières données carte.json.
		html = html.slice(0, debJs) + blocDonnees + js + html.slice(finJs + "})(); // Fin module.".length); // Remplace le JS de la carte.
	}

	const tmpFichier = path.join(path.dirname(FICHIER_SITE), "_tmp_test_carte.html"); // Fichier temporaire dans suivi_site/.
	fs.writeFileSync(tmpFichier, html, "utf8"); // Écrit la page temporaire.
	return { fichier: tmpFichier, temporaire: true }; // Retourne le chemin temporaire.
}

// Construit et exécute le scénario complet de la carte de l'histoire.
async function lancer() {
	const prep = preparerFichierTest(); // Prépare la page (ou copie temporaire avec sources à jour).

	const scenario = {
		fichier: prep.fichier, // Ouvre la page locale (ou temporaire).
		largeur: 1400, // Largeur de fenêtre confortable pour le plein écran.
		hauteur: 900, // Hauteur de fenêtre.
		actions: [
			{ type: "cliquer", selecteur: 'a[href="#histoire"]' }, // Ouvre l'onglet Histoire.
			{ type: "attendre", ms: 200 }, // Laisse l'onglet s'afficher.
			{ type: "cliquer", selecteur: 'button[data-sous-histoire="carte"]' }, // Ouvre le sous-onglet Carte.
			{ type: "attendre", ms: 300 }, // Laisse la carte se dessiner.
			{ type: "cliquer", selecteur: ".hc-btn-plein-ecran" }, // Passe la carte en plein écran.
			{ type: "attendre", ms: 300 }, // Laisse le plein écran se stabiliser.
			{ type: "molette", x: 700, y: 450, deltaY: 120, repetitions: 25 }, // Dézoome au minimum avec la molette.
			{ type: "attendre", ms: 250 }, // Laisse le zoom minimal se rendre.
			{ type: "photo", fichier: path.join(DOSSIER_CAPTURES, "01_dezoom_min.png") }, // Photo 1 : vue dézoomée au minimum.
			{ type: "cliquer", selecteur: ".hc-pe-btn-menu" }, // Ouvre le menu ☰ du plein écran.
			{ type: "attendre", ms: 150 }, // Laisse le menu s'ouvrir.
			{ type: "cliquer", selecteur: '.hc-pe-switch-edition[data-pe-edition="1"]' }, // Active le mode Modification.
			{ type: "attendre", ms: 200 }, // Laisse le bandeau et les contrôles d'édition apparaître.
			{ type: "cliquer", selecteur: ".hc-pe-btn-menu" }, // Referme le menu ☰ pour dégager la carte.
			{ type: "attendre", ms: 200 }, // Laisse le menu se fermer.
			{ type: "photo", fichier: path.join(DOSSIER_CAPTURES, "02_avant_glisser_region.png") }, // Photo 2 : avant déplacement d'une région.
			// Cause de l'échec précédent : .hc-region-zone est un <polygon fill="none"> dont seule la bordure
			// (stroke 20 px) capte les clics ; cliquer au centre de sa boîte englobante tombe dans le vide intérieur,
			// donc selectionRegion reste vide et .hc-region-corps n'est jamais créé dans le SVG.
			{ type: "cliquer", selecteur: ".hc-pe-btn-menu" }, // Rouvre le menu ☰ pour sélectionner la région via la liste Régions.
			{ type: "attendre", ms: 150 }, // Laisse le menu s'ouvrir.
			{ type: "cliquer", selecteur: '.hc-pe-reg-forme[data-region-id="hautes_terres"]' }, // Clique sur « Modifier la forme » de la région (sélectionne la région et crée .hc-region-corps).
			{ type: "attendre", ms: 200 }, // Laisse le corps de la région sélectionnée et le recentrage s'afficher.
			{ type: "cliquer", selecteur: ".hc-pe-btn-menu" }, // Referme le menu ☰ pour dégager le plateau avant de glisser.
			{ type: "attendre", ms: 200 }, // Laisse le menu se fermer.
			{ type: "glisser", selecteur: ".hc-region-corps", decalageX: 80, decalageY: 50, etapes: 12 }, // Glisse une région de (80, 50) px.
			{ type: "attendre", ms: 250 }, // Laisse la région se replacer.
			{ type: "photo", fichier: path.join(DOSSIER_CAPTURES, "03_apres_glisser_region.png") }, // Photo 3 : après déplacement de la région.
			{ type: "cliquer", selecteur: ".hc-pe-btn-menu" }, // Rouvre le menu ☰ pour choisir l'outil rivière.
			{ type: "attendre", ms: 150 }, // Laisse le menu s'ouvrir.
			{ type: "cliquer", selecteur: '[data-pe-mode="riviere_libre"]' }, // Sélectionne l'outil « Rivière libre ».
			{ type: "attendre", ms: 150 }, // Laisse l'outil s'activer.
			{ type: "cliquer", selecteur: ".hc-pe-btn-menu" }, // Referme le menu ☰.
			{ type: "attendre", ms: 150 }, // Laisse le menu se fermer.
			{ type: "glisser", deX: 450, deY: 360, versX: 780, versY: 500, etapes: 15 }, // Trace une rivière à main levée sur la carte.
			{ type: "attendre", ms: 250 }, // Laisse le tracé de rivière s'enregistrer.
			{ type: "touche", touche: "z", ctrl: true }, // Envoie Ctrl+Z pour annuler la dernière action.
			{ type: "attendre", ms: 250 }, // Laisse l'annulation se rafraîchir.
			{ type: "photo", fichier: path.join(DOSSIER_CAPTURES, "04_apres_ctrl_z.png") }, // Photo 4 : après Ctrl+Z.
			{ type: "cliquer", selecteur: ".hc-pe-btn-menu" }, // Ouvre le menu ☰ pour passer en Mode jeu.
			{ type: "attendre", ms: 150 }, // Laisse le menu s'ouvrir.
			{ type: "cliquer", selecteur: '[data-pe-vue="apercu"]' }, // Passe en Mode jeu (parchemin sans secrets ni intérieurs).
			{ type: "attendre", ms: 250 }, // Laisse le parchemin se dessiner.
			{ type: "cliquer", selecteur: ".hc-pe-btn-menu" }, // Referme le menu ☰ pour dégager le parchemin.
			{ type: "attendre", ms: 200 }, // Laisse le menu se fermer.
			{ type: "photo", fichier: path.join(DOSSIER_CAPTURES, "05_mode_jeu_sans_secrets.png") }, // Photo 5 : mode jeu sans secrets.
			{ type: "cliquer", selecteur: ".hc-pe-btn-menu" }, // Rouvre le menu ☰ pour revenir à l'éditeur.
			{ type: "attendre", ms: 150 }, // Laisse le menu s'ouvrir.
			{ type: "cliquer", selecteur: '[data-pe-vue="editeur"]' }, // Repasse en vue Éditeur (carte de travail avec secrets).
			{ type: "attendre", ms: 200 }, // Laisse la carte de travail se dessiner.
			{ type: "cliquer", selecteur: ".hc-pe-btn-menu" }, // Referme le menu ☰.
			{ type: "attendre", ms: 200 }, // Laisse le menu se fermer.
			{ type: "molette", x: 700, y: 450, deltaY: -120, repetitions: 10 }, // Zoome pour voir les secrets et intérieurs.
			{ type: "attendre", ms: 250 }, // Laisse le zoom se stabiliser.
			{ type: "photo", fichier: path.join(DOSSIER_CAPTURES, "06_editeur_avec_secrets.png") } // Photo 6 : éditeur avec secrets.
		]
	};

	const exprLireZoom = '(() => { const el = document.querySelector(".hc-apercu-tableau .hc-zoom-val, .hc-zoom-val"); return el ? el.textContent.trim() : "inconnu"; })()'; // Lit le pourcentage de zoom affiché dans la page.

	const scenarioJoueur = {
		fichier: prep.fichier, // Recharge la page proprement (sans mode Modification actif).
		largeur: 1400, // Largeur de fenêtre identique au premier scénario.
		hauteur: 900, // Hauteur de fenêtre identique au premier scénario.
		actions: [
			{ type: "cliquer", selecteur: 'a[href="#histoire"]' }, // Ouvre l'onglet Histoire.
			{ type: "attendre", ms: 200 }, // Laisse l'onglet s'afficher.
			{ type: "cliquer", selecteur: 'button[data-sous-histoire="carte"]' }, // Ouvre le sous-onglet Carte.
			{ type: "attendre", ms: 300 }, // Laisse la carte se dessiner hors plein écran.
			{ type: "photo", fichier: path.join(DOSSIER_CAPTURES, "00_page_normale.png") }, // Photo 0 : la carte hors plein écran.
			{ type: "evaluer", js: exprLireZoom }, // Relève le zoom affiché hors plein écran.
			{ type: "cliquer", selecteur: ".hc-btn-plein-ecran" }, // Passe la carte en plein écran.
			{ type: "attendre", ms: 300 }, // Laisse le plein écran se stabiliser.
			{ type: "cliquer", selecteur: ".hc-pe-btn-menu" }, // Ouvre le menu ☰ du plein écran.
			{ type: "attendre", ms: 150 }, // Laisse le menu s'ouvrir.
			{ type: "cliquer", selecteur: '[data-pe-vue="apercu"]' }, // Passe en Mode jeu (sans panneau d'édition).
			{ type: "attendre", ms: 250 }, // Laisse le parchemin du mode jeu se dessiner.
			{ type: "cliquer", selecteur: ".hc-pe-btn-menu" }, // Referme le menu ☰ pour dégager la carte.
			{ type: "attendre", ms: 200 }, // Laisse le menu se fermer.
			{ type: "molette", x: 700, y: 450, deltaY: 120, repetitions: 25 }, // Dézoome au minimum (25 crans de molette).
			{ type: "attendre", ms: 250 }, // Laisse le dézoom minimal se stabiliser.
			{ type: "photo", fichier: path.join(DOSSIER_CAPTURES, "07_jeu_dezoom_min.png") }, // Photo 7 : vue joueur au zoom minimal.
			{ type: "evaluer", js: exprLireZoom }, // Relève le zoom minimal dans la page.
			{ type: "molette", x: 210, y: 650, deltaY: -120, repetitions: 2 }, // Zoome vers le niveau moyen en pointant vers Valcreux (bas gauche).
			{ type: "attendre", ms: 250 }, // Laisse le zoom moyen se stabiliser.
			{ type: "photo", fichier: path.join(DOSSIER_CAPTURES, "08_jeu_zoom_moyen.png") }, // Photo 8 : vue joueur au zoom moyen.
			{ type: "evaluer", js: exprLireZoom }, // Relève le zoom moyen dans la page.
			{ type: "molette", x: 210, y: 650, deltaY: -120, repetitions: 1 }, // Zoome vers le niveau proche sur Valcreux.
			{ type: "attendre", ms: 250 }, // Laisse le zoom proche se stabiliser.
			{ type: "photo", fichier: path.join(DOSSIER_CAPTURES, "09_jeu_zoom_proche.png") }, // Photo 9 : vue joueur au zoom proche.
			{ type: "evaluer", js: exprLireZoom }, // Relève le zoom proche dans la page.
			{ type: "molette", x: 210, y: 650, deltaY: -120, repetitions: 2 }, // Zoome au maximum sur Valcreux.
			{ type: "attendre", ms: 250 }, // Laisse le zoom maximal se stabiliser.
			{ type: "photo", fichier: path.join(DOSSIER_CAPTURES, "10_jeu_zoom_max.png") }, // Photo 10 : vue joueur au zoom maximal.
			{ type: "evaluer", js: exprLireZoom } // Relève le zoom maximal dans la page.
		]
	};

	try {
		const { erreurs } = await executerScenario(scenario); // Exécute le premier scénario dans Chrome sans fenêtre.
		if (erreurs.length > 0) {
			console.error(`Échec du test carte (scénario 1) : ${erreurs.length} erreur(s) dans la page.`); // Signale les erreurs console/JS.
			process.exit(1); // Code de sortie en erreur.
		}
		const resJoueur = await executerScenario(scenarioJoueur); // Exécute le second scénario (vue joueur) sur page rechargée.
		if (resJoueur.erreurs.length > 0) {
			console.error(`Échec du test carte (scénario 2) : ${resJoueur.erreurs.length} erreur(s) dans la page.`); // Signale les erreurs console/JS.
			process.exit(1); // Code de sortie en erreur.
		}
		const libellesPhotos = [
			"00_page_normale.png", // Capture hors plein écran.
			"07_jeu_dezoom_min.png", // Capture zoom minimal.
			"08_jeu_zoom_moyen.png", // Capture zoom moyen.
			"09_jeu_zoom_proche.png", // Capture zoom proche.
			"10_jeu_zoom_max.png" // Capture zoom maximal.
		];
		const zoomsLus = resJoueur.resultats.filter((val) => typeof val === "string"); // Extrait les retours des actions evaluer.
		libellesPhotos.forEach((nom, idx) => {
			console.log(`Zoom lu pour ${nom} : ${zoomsLus[idx] || "inconnu"}`); // Affiche le zoom relevé dans la page pour chaque photo.
		});
		console.log("Test de la carte terminé avec succès."); // Confirme la réussite complète.
	} finally {
		if (prep.temporaire && fs.existsSync(prep.fichier)) {
			fs.unlinkSync(prep.fichier); // Supprime le fichier HTML temporaire après le test.
		}
	}
}

lancer().catch((err) => {
	console.error("Erreur lors du test de la carte :", err.message || err); // Affiche toute erreur d'exécution.
	process.exit(1); // Sort avec un code d'erreur.
});
