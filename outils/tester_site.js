// Emploi : node outils/tester_site.js <scenario.json>
// Outil de test navigateur : pilote Chrome sans fenêtre via DevTools (sans dépendance externe).

const fs = require("fs"); // Accès aux fichiers (lecture du scénario, écriture des PNG).
const path = require("path"); // Gestion des chemins de fichiers.
const os = require("os"); // Dossier temporaire pour le profil Chrome isolé.
const net = require("net"); // Vérification de disponibilité du port DevTools.
const http = require("http"); // Requête HTTP locale vers /json/list de DevTools.
const { spawn } = require("child_process"); // Lancement de Chrome en processus enfant.
const { pathToFileURL } = require("url"); // Conversion d'un chemin local en URL file://.

const CHEMIN_CHROME_DEFAUT = "C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe"; // Chemin standard de Chrome sous Windows.

// Pause asynchrone simple en millisecondes.
function attendreMs(ms) {
	return new Promise((resolve) => setTimeout(resolve, ms)); // Résout la promesse après le délai demandé.
}

// Vérifie si un port TCP local est libre, sinon en demande un libre au système.
function trouverPortLibre(portPrefere = 9222) {
	return new Promise((resolve, reject) => {
		const srv = net.createServer(); // Serveur temporaire de test de port.
		srv.unref(); // N'empêche pas Node de quitter si besoin.
		srv.once("error", (err) => {
			if (err.code === "EADDRINUSE") { // Si le port préféré (ex. 9222) est déjà occupé.
				const srvEphemeral = net.createServer(); // Second serveur sur le port 0.
				srvEphemeral.unref(); // Détaché du cycle de vie.
				srvEphemeral.once("error", reject); // Propage toute autre erreur réseau.
				srvEphemeral.listen(0, "127.0.0.1", () => {
					const portLibre = srvEphemeral.address().port; // Récupère le port attribué par l'OS.
					srvEphemeral.close(() => resolve(portLibre)); // Ferme le test et renvoie le port libre.
				});
			} else {
				reject(err); // Erreur inattendue.
			}
		});
		srv.listen(portPrefere, "127.0.0.1", () => {
			const port = srv.address().port; // Port préféré disponible.
			srv.close(() => resolve(port)); // Ferme le test et renvoie le port.
		});
	});
}

// Interroge une URL HTTP locale et renvoie le JSON analysé.
function lireJsonHttp(url) {
	return new Promise((resolve, reject) => {
		const req = http.get(url, (res) => {
			let corps = ""; // Accumule les morceaux de réponse.
			res.on("data", (chunk) => { corps += chunk; }); // Ajoute chaque morceau reçu.
			res.on("end", () => {
				try {
					resolve(JSON.parse(corps)); // Analyse la réponse JSON.
				} catch (e) {
					reject(e); // JSON incomplet ou invalide.
				}
			});
		});
		req.on("error", reject); // Erreur de connexion (ex. Chrome pas encore prêt).
		req.setTimeout(2000, () => { req.destroy(new Error("Délai HTTP dépassé")); }); // Coupe si bloqué.
	});
}

// Attend que DevTools expose un onglet de page avec son URL WebSocket.
async function attendreDevTools(port, delaiMaxMs = 15000) {
	const debut = Date.now(); // Horodatage de départ.
	while (Date.now() - debut < delaiMaxMs) {
		try {
			const cibles = await lireJsonHttp(`http://127.0.0.1:${port}/json/list`); // Liste les cibles DevTools.
			const page = Array.isArray(cibles) ? cibles.find((c) => c.type === "page" && c.webSocketDebuggerUrl) : null; // Cherche la page.
			if (page) return page.webSocketDebuggerUrl; // Renvoie l'URL WebSocket dès qu'elle existe.
		} catch (_) {
			// Chrome démarre encore, on réessaie juste après.
		}
		await attendreMs(150); // Petite pause avant la tentative suivante.
	}
	throw new Error(`DevTools introuvable sur le port ${port} après ${delaiMaxMs} ms.`); // Échec si trop long.
}

// Crée un client léger pour le protocole Chrome DevTools via WebSocket natif Node.
function creerClientCDP(wsUrl) {
	return new Promise((resolve, reject) => {
		if (typeof WebSocket !== "function") { // Vérifie la présence du WebSocket intégré (Node 22+).
			reject(new Error("WebSocket global absent dans cette version de Node.")); // Signale l'absence.
			return;
		}
		const ws = new WebSocket(wsUrl); // Ouvre la connexion WebSocket vers DevTools.
		let prochainId = 1; // Compteur d'identifiants de commandes CDP.
		const enAttente = new Map(); // Commandes en attente de réponse { resolve, reject }.
		const ecouteurs = new Map(); // Abonnements aux événements CDP par nom de méthode.

		ws.addEventListener("open", () => {
			resolve({
				// Envoie une commande CDP et attend sa réponse.
				send(method, params = {}) {
					return new Promise((resCmd, rejCmd) => {
						const id = prochainId++; // Identifiant unique pour cette commande.
						enAttente.set(id, { resolve: resCmd, reject: rejCmd }); // Enregistre le rappel.
						ws.send(JSON.stringify({ id, method, params })); // Envoie le message JSON.
					});
				},
				// Enregistre un écouteur pour un événement CDP (ex. Runtime.consoleAPICalled).
				on(method, callback) {
					if (!ecouteurs.has(method)) ecouteurs.set(method, []); // Initialise la liste si vide.
					ecouteurs.get(method).push(callback); // Ajoute le rappel.
				},
				// Ferme proprement la connexion WebSocket.
				close() {
					try { ws.close(); } catch (_) {} // Ignore les erreurs de fermeture déjà faite.
				}
			});
		});

		ws.addEventListener("message", (event) => {
			const msg = JSON.parse(String(event.data)); // Décode le message JSON reçu de Chrome.
			if (msg.id && enAttente.has(msg.id)) { // Réponse à une commande envoyée.
				const { resolve: resCmd, reject: rejCmd } = enAttente.get(msg.id); // Récupère la promesse.
				enAttente.delete(msg.id); // Nettoie la file d'attente.
				if (msg.error) {
					rejCmd(new Error(`Erreur CDP (${msg.error.code}): ${msg.error.message}`)); // Rejette sur erreur CDP.
				} else {
					resCmd(msg.result || {}); // Résout avec le résultat.
				}
			} else if (msg.method && ecouteurs.has(msg.method)) { // Événement asynchrone de la page.
				for (const cb of ecouteurs.get(msg.method)) {
					cb(msg.params || {}); // Appelle chaque écouteur inscrit.
				}
			}
		});

		ws.addEventListener("error", (err) => {
			reject(new Error(`Erreur WebSocket DevTools : ${err.message || err}`)); // Signale une erreur de socket.
		});
	});
}

// Convertit un nom de touche lisible en paramètres attendus par Input.dispatchKeyEvent.
function decrireTouche(nom) {
	const table = {
		Enter: { key: "Enter", code: "Enter", windowsVirtualKeyCode: 13 }, // Touche Entrée.
		Escape: { key: "Escape", code: "Escape", windowsVirtualKeyCode: 27 }, // Touche Échap.
		Tab: { key: "Tab", code: "Tab", windowsVirtualKeyCode: 9 }, // Touche Tabulation.
		Backspace: { key: "Backspace", code: "Backspace", windowsVirtualKeyCode: 8 }, // Retour arrière.
		Delete: { key: "Delete", code: "Delete", windowsVirtualKeyCode: 46 }, // Suppr.
		Space: { key: " ", code: "Space", windowsVirtualKeyCode: 32 }, // Espace.
		ArrowLeft: { key: "ArrowLeft", code: "ArrowLeft", windowsVirtualKeyCode: 37 }, // Flèche gauche.
		ArrowUp: { key: "ArrowUp", code: "ArrowUp", windowsVirtualKeyCode: 38 }, // Flèche haut.
		ArrowRight: { key: "ArrowRight", code: "ArrowRight", windowsVirtualKeyCode: 39 }, // Flèche droite.
		ArrowDown: { key: "ArrowDown", code: "ArrowDown", windowsVirtualKeyCode: 40 } // Flèche bas.
	};
	if (table[nom]) return table[nom]; // Renvoie la touche spéciale connue.
	if (typeof nom === "string" && nom.length === 1) { // Cas d'une lettre ou d'un chiffre unique.
		const maj = nom.toUpperCase(); // Majuscule pour calculer le code clavier.
		const codeAscii = maj.charCodeAt(0); // Code ASCII/Windows virtuel.
		const estLettre = codeAscii >= 65 && codeAscii <= 90; // Lettre A-Z.
		const estChiffre = codeAscii >= 48 && codeAscii <= 57; // Chiffre 0-9.
		return {
			key: nom, // Caractère tel que demandé.
			code: estLettre ? `Key${maj}` : (estChiffre ? `Digit${maj}` : nom), // Nom physique de la touche.
			windowsVirtualKeyCode: codeAscii // Code virtuel Windows.
		};
	}
	return { key: nom, code: nom, windowsVirtualKeyCode: 0 }; // Repli générique.
}

// Exécute une action unitaire sur la page via CDP.
async function executerAction(cdp, action, erreurs, tailleVue) {
	const type = action.type || action.action; // Accepte "type" ou "action" dans le JSON.

	if (type === "cliquer" || type === "click") {
		let x = action.x; // Coordonnée X éventuelle.
		let y = action.y; // Coordonnée Y éventuelle.
		if (action.selecteur || action.selector || action.texte) { // Recherche d'un élément dans le DOM.
			const sel = JSON.stringify(action.selecteur || action.selector || ""); // Sélecteur CSS sécurisé.
			const txt = JSON.stringify(action.texte || ""); // Texte éventuel à trouver.
			const res = await cdp.send("Runtime.evaluate", {
				expression: `(() => {
					const sel = ${sel};
					const txt = ${txt};
					let el = null;
					if (sel && txt) {
						el = Array.from(document.querySelectorAll(sel)).find((n) => (n.textContent || "").includes(txt));
					} else if (sel) {
						el = document.querySelector(sel);
					} else if (txt) {
						el = Array.from(document.querySelectorAll("button, a, [role='tab'], [role='button']")).find((n) => (n.textContent || "").includes(txt));
					}
					if (!el) return { ok: false, raison: "Élément introuvable" };
					el.scrollIntoView({ block: "center", inline: "center" });
					const r = el.getBoundingClientRect();
					if (r.width === 0 || r.height === 0) return { ok: false, raison: "Élément invisible (0x0)" };
					return { ok: true, x: r.left + r.width / 2, y: r.top + r.height / 2 };
				})()`,
				returnByValue: true
			});
			const val = res.result && res.result.value; // Résultat de la localisation.
			if (!val || !val.ok) {
				throw new Error(`Clic impossible (${action.selecteur || action.texte}) : ${val ? val.raison : "inconnu"}`); // Signale l'échec.
			}
			x = val.x; // Centre X de l'élément.
			y = val.y; // Centre Y de l'élément.
		}
		if (typeof x !== "number" || typeof y !== "number") {
			throw new Error("Action cliquer sans coordonnées (x, y) ni sélecteur valide."); // Paramètres manquants.
		}
		await cdp.send("Input.dispatchMouseEvent", { type: "mouseMoved", x, y }); // Déplace la souris sur la cible.
		await cdp.send("Input.dispatchMouseEvent", { type: "mousePressed", x, y, button: "left", clickCount: 1 }); // Enfonce le bouton gauche.
		await cdp.send("Input.dispatchMouseEvent", { type: "mouseReleased", x, y, button: "left", clickCount: 1 }); // Relâche le bouton gauche.
		return;
	}

	if (type === "glisser" || type === "drag") {
		let x1 = action.deX ?? action.x1; // Point de départ X.
		let y1 = action.deY ?? action.y1; // Point de départ Y.
		if (action.selecteur || action.selector) { // Permet de partir du centre d'un élément ciblé.
			const sel = JSON.stringify(action.selecteur || action.selector); // Sélecteur CSS sécurisé.
			const res = await cdp.send("Runtime.evaluate", {
				expression: `(() => {
					const el = document.querySelector(${sel});
					if (!el) return { ok: false, raison: "Élément introuvable" };
					const r = el.getBoundingClientRect();
					if (r.width === 0 || r.height === 0) return { ok: false, raison: "Élément invisible (0x0)" };
					return { ok: true, x: r.left + r.width / 2, y: r.top + r.height / 2 };
				})()`,
				returnByValue: true
			});
			const val = res.result && res.result.value; // Position de l'élément trouvé.
			if (!val || !val.ok) {
				throw new Error(`Glissement impossible (${action.selecteur}) : ${val ? val.raison : "inconnu"}`); // Signale l'échec.
			}
			x1 = val.x; // Centre X de départ.
			y1 = val.y; // Centre Y de départ.
		}
		const x2 = action.versX ?? action.x2 ?? (x1 + (action.decalageX ?? 0)); // Point d'arrivée X (absolu ou décalage).
		const y2 = action.versY ?? action.y2 ?? (y1 + (action.decalageY ?? 0)); // Point d'arrivée Y (absolu ou décalage).
		const etapes = action.etapes || 12; // Nombre d'étapes intermédiaires pour un glissement fluide.
		await cdp.send("Input.dispatchMouseEvent", { type: "mouseMoved", x: x1, y: y1 }); // Positionne au départ.
		await cdp.send("Input.dispatchMouseEvent", { type: "mousePressed", x: x1, y: y1, button: "left", clickCount: 1 }); // Appuie.
		for (let i = 1; i <= etapes; i++) {
			const t = i / etapes; // Progression linéaire entre 0 et 1.
			const cx = x1 + (x2 - x1) * t; // X intermédiaire.
			const cy = y1 + (y2 - y1) * t; // Y intermédiaire.
			await cdp.send("Input.dispatchMouseEvent", { type: "mouseMoved", x: cx, y: cy, buttons: 1 }); // Déplace avec bouton maintenu.
			await attendreMs(16); // Petite pause pour laisser le navigateur traiter les événements pointermove.
		}
		await cdp.send("Input.dispatchMouseEvent", { type: "mouseReleased", x: x2, y: y2, button: "left", clickCount: 1 }); // Relâche à l'arrivée.
		return;
	}

	if (type === "molette" || type === "wheel" || type === "zoom") {
		const x = action.x ?? tailleVue.largeur / 2; // Centre horizontal par défaut.
		const y = action.y ?? tailleVue.hauteur / 2; // Centre vertical par défaut.
		const deltaX = action.deltaX ?? 0; // Défilement horizontal.
		const deltaY = action.deltaY ?? 120; // Défilement vertical (>0 dézoome sur la plupart des cartes).
		const repetitions = action.repetitions || 1; // Nombre de crans de molette à envoyer.
		for (let i = 0; i < repetitions; i++) {
			await cdp.send("Input.dispatchMouseEvent", { type: "mouseWheel", x, y, deltaX, deltaY }); // Envoie un cran de molette.
			await attendreMs(40); // Laisse l'animation/rendu réagir entre deux crans.
		}
		return;
	}

	if (type === "touche" || type === "key") {
		const info = decrireTouche(action.touche || action.key); // Traduit le nom de la touche.
		let modifiers = 0; // Masque de modificateurs CDP (Alt=1, Ctrl=2, Meta=4, Shift=8).
		if (action.alt || action.altKey) modifiers |= 1; // Ajoute Alt.
		if (action.ctrl || action.ctrlKey) modifiers |= 2; // Ajoute Ctrl.
		if (action.meta || action.metaKey) modifiers |= 4; // Ajoute Meta.
		if (action.shift || action.shiftKey) modifiers |= 8; // Ajoute Shift.
		await cdp.send("Input.dispatchKeyEvent", {
			type: "keyDown", // Pression de la touche.
			key: info.key, // Nom DOM de la touche.
			code: info.code, // Code physique.
			windowsVirtualKeyCode: info.windowsVirtualKeyCode, // Code virtuel Windows.
			modifiers // Touches modificatrices actives.
		});
		await cdp.send("Input.dispatchKeyEvent", {
			type: "keyUp", // Relâchement de la touche.
			key: info.key, // Nom DOM de la touche.
			code: info.code, // Code physique.
			windowsVirtualKeyCode: info.windowsVirtualKeyCode, // Code virtuel Windows.
			modifiers // Touches modificatrices actives.
		});
		return;
	}

	if (type === "attendre" || type === "wait") {
		await attendreMs(action.ms ?? 500); // Pause demandée.
		return;
	}

	if (type === "evaluer" || type === "eval") {
		const expr = action.js || action.expression; // Code JS à exécuter dans la page.
		const res = await cdp.send("Runtime.evaluate", {
			expression: expr, // Expression JavaScript.
			awaitPromise: true, // Attend les promesses éventuelles.
			returnByValue: true // Récupère la valeur sérialisée.
		});
		if (res.exceptionDetails) {
			const msg = res.exceptionDetails.text || "Exception JS"; // Texte de l'erreur.
			erreurs.push(`evaluer: ${msg}`); // Enregistre l'erreur.
			throw new Error(`Erreur dans evaluer : ${msg}`); // Interrompt l'action.
		}
		return res.result ? res.result.value : undefined; // Renvoie la valeur évaluée.
	}

	if (type === "photo" || type === "screenshot") {
		const cible = path.resolve(action.fichier || action.chemin || action.path); // Chemin complet du PNG.
		fs.mkdirSync(path.dirname(cible), { recursive: true }); // Crée le dossier parent si nécessaire.
		const capture = await cdp.send("Page.captureScreenshot", { format: "png" }); // Capture l'écran en PNG base64.
		fs.writeFileSync(cible, Buffer.from(capture.data, "base64")); // Écrit le fichier PNG sur le disque.
		console.log(`Photo enregistrée : ${cible}`); // Confirme l'écriture.
		return;
	}

	throw new Error(`Type d'action inconnu : ${type}`); // Protège contre une faute de frappe dans le scénario.
}

// Lance Chrome sans fenêtre, exécute un scénario complet, et ferme toujours Chrome à la fin.
async function executerScenario(scenario) {
	const chromePath = process.env.CHROME_PATH || CHEMIN_CHROME_DEFAUT; // Chemin vers l'exécutable Chrome.
	if (!fs.existsSync(chromePath)) {
		throw new Error(`Chrome introuvable à : ${chromePath}`); // Vérifie la présence de Chrome.
	}

	const port = await trouverPortLibre(9222); // Prend 9222 s'il est libre, sinon un autre port libre.
	const profilTemp = fs.mkdtempSync(path.join(os.tmpdir(), "odyssey-chrome-")); // Profil isolé pour ne toucher aucun Chrome ouvert.
	const largeur = scenario.largeur || 1400; // Largeur de fenêtre par défaut.
	const hauteur = scenario.hauteur || 900; // Hauteur de fenêtre par défaut.

	const chromeProc = spawn(chromePath, [
		"--headless=new", // Mode sans fenêtre moderne de Chrome.
		`--remote-debugging-port=${port}`, // Port DevTools dédié.
		`--user-data-dir=${profilTemp}`, // Dossier de profil temporaire isolé.
		"--no-first-run", // Évite l'assistant de premier lancement.
		"--no-default-browser-check", // Évite la demande de navigateur par défaut.
		`--window-size=${largeur},${hauteur}`, // Taille initiale de la fenêtre.
		"about:blank" // Démarre sur une page vierge.
	], { stdio: "ignore" }); // Ignore la sortie verbeuse de Chrome.

	const erreurs = []; // Liste des erreurs console et exceptions capturées sur la page.
	let cdp = null; // Client DevTools à fermer en fin d'exécution.

	try {
		const wsUrl = await attendreDevTools(port); // Attend que DevTools soit prêt.
		cdp = await creerClientCDP(wsUrl); // Branche le client WebSocket.

		await cdp.send("Page.enable"); // Active les événements de navigation de la page.
		await cdp.send("Runtime.enable"); // Active la remontée console et exceptions JS.
		await cdp.send("Emulation.setDeviceMetricsOverride", {
			width: largeur, // Largeur de la zone visible.
			height: hauteur, // Hauteur de la zone visible.
			deviceScaleFactor: 1, // Échelle standard 1:1.
			mobile: false // Mode ordinateur.
		});

		// Écoute les exceptions JavaScript non interceptées de la page.
		cdp.on("Runtime.exceptionThrown", (params) => {
			const detail = params.exceptionDetails || {}; // Détails de l'exception.
			const texte = (detail.exception && detail.exception.description) || detail.text || "Exception inconnue"; // Message lisible.
			console.error(`[Page Exception] ${texte}`); // Affiche l'erreur en console.
			erreurs.push(texte); // Mémorise pour le code de sortie.
		});

		// Écoute les appels console.error de la page.
		cdp.on("Runtime.consoleAPICalled", (params) => {
			if (params.type === "error") { // Ne retient que les erreurs console.
				const texte = (params.args || []).map((a) => a.value ?? a.description ?? "").join(" "); // Assemble les arguments.
				console.error(`[Console Error] ${texte}`); // Affiche l'erreur en console.
				erreurs.push(texte); // Mémorise pour le code de sortie.
			}
		});

		const urlCible = scenario.url || pathToFileURL(path.resolve(scenario.fichier)).href; // URL locale ou distante à ouvrir.
		const attenteChargement = new Promise((resolve) => {
			cdp.on("Page.loadEventFired", resolve); // Résout dès que la page a fini de charger.
			setTimeout(resolve, 15000); // Sécurité si l'événement ne se déclenche pas.
		});
		await cdp.send("Page.navigate", { url: urlCible }); // Ouvre la page dans Chrome.
		await attenteChargement; // Attend la fin du chargement.
		await attendreMs(300); // Laisse les scripts d'initialisation s'exécuter.

		const resultats = []; // Stocke les retours éventuels des actions evaluer.
		for (const action of (scenario.actions || [])) {
			const res = await executerAction(cdp, action, erreurs, { largeur, hauteur }); // Exécute l'action courante.
			resultats.push(res); // Conserve le résultat.
		}

		return { erreurs, resultats }; // Renvoie le bilan du scénario.
	} finally {
		if (cdp) cdp.close(); // Ferme le WebSocket DevTools.
		if (chromeProc && !chromeProc.killed) {
			chromeProc.kill(); // Ferme uniquement le Chrome sans fenêtre lancé par ce script.
		}
		await attendreMs(300); // Laisse le temps à Chrome de libérer les fichiers du profil.
		try {
			fs.rmSync(profilTemp, { recursive: true, force: true }); // Supprime le profil temporaire.
		} catch (_) {
			// Ignore si Windows retient encore un verrou transitoire.
		}
	}
}

// Point d'entrée en ligne de commande : node outils/tester_site.js scenario.json
if (require.main === module) {
	const cheminScenario = process.argv[2]; // Premier argument : chemin du fichier JSON.
	if (!cheminScenario) {
		console.error("Emploi : node outils/tester_site.js <scenario.json>"); // Rappel d'usage.
		process.exit(2); // Code d'erreur d'arguments.
	}
	const contenu = fs.readFileSync(path.resolve(cheminScenario), "utf8"); // Lit le fichier scénario.
	const scenario = JSON.parse(contenu); // Analyse le JSON.
	executerScenario(scenario)
		.then(({ erreurs }) => {
			if (erreurs.length > 0) {
				console.error(`Échec : ${erreurs.length} erreur(s) détectée(s) dans la page.`); // Résume les erreurs.
				process.exit(1); // Sort avec un code d'erreur.
			}
			console.log("Scénario terminé sans erreur."); // Succès complet.
		})
		.catch((err) => {
			console.error("Erreur fatale :", err.message || err); // Affiche l'erreur d'exécution.
			process.exit(1); // Sort avec un code d'erreur.
		});
}

module.exports = { executerScenario }; // Exporte la fonction pour les scénarios scriptés (ex. tester_carte.js).
