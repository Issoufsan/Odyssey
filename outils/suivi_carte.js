/* Module « Carte » du chapitre 1 pour la partie Histoire du site Odyssey. */
(function () { // Fonction anonyme pour isoler les variables du module.
	"use strict"; // Mode strict pour éviter les erreurs silencieuses.

	const CLE_BROUILLON = "odyssey-carte-brouillon"; // Clé de sauvegarde locale dans localStorage.
	const CHAMPS_TEXTE = ["nom", "region", "role", "details", "remarque"]; // Champs texte comparés d'un lieu.
	const CHAMPS_LISTE = ["quartiers", "pnj"]; // Champs tableaux comparés d'un lieu.

	function copier(obj) { // Renvoie une copie indépendante d'un objet ou tableau.
		return JSON.parse(JSON.stringify(obj)); // Sérialisation JSON simple.
	} // Fin copier.

	function echapper(txt) { // Protège les caractères spéciaux HTML.
		return String(txt === undefined || txt === null ? "" : txt)
			.replace(/&/g, "&amp;")
			.replace(/</g, "&lt;")
			.replace(/>/g, "&gt;")
			.replace(/"/g, "&quot;");
	} // Fin echapper.

	function borner(val, min, max) { // Borne un nombre entre min et max.
		return Math.max(min, Math.min(max, val)); // Clamp simple.
	} // Fin borner.

	function arrondir1(val) { // Arrondit à une décimale pour garder des % propres.
		return Math.round(val * 10) / 10; // Ex. 42.3.
	} // Fin arrondir1.

	function texteVersListe(val) { // Découpe un texte séparé par virgules ou retours à la ligne.
		return String(val || "")
			.split(/[\n,]+/)
			.map(function (s) { return s.trim(); })
			.filter(function (s) { return s.length > 0; });
	} // Fin texteVersListe.

	function normaliserDonnees(src) { // Garantit une structure { titre, lieux, traits } complète.
		const d = src && typeof src === "object" ? copier(src) : {}; // Copie de sécurité.
		const lieux = Array.isArray(d.lieux) ? d.lieux.map(function (l) {
			return {
				id: String(l.id || ""),
				nom: String(l.nom || "Lieu sans nom"),
				x: typeof l.x === "number" ? l.x : 50,
				y: typeof l.y === "number" ? l.y : 50,
				region: String(l.region || ""),
				role: String(l.role || ""),
				details: String(l.details || ""),
				quartiers: Array.isArray(l.quartiers) ? l.quartiers.slice() : [],
				pnj: Array.isArray(l.pnj) ? l.pnj.slice() : [],
				remarque: String(l.remarque || "")
			};
		}) : []; // Liste normalisée des lieux.
		const traits = Array.isArray(d.traits) ? d.traits.map(function (t) {
			return {
				id: String(t.id || ""),
				genre: t.genre === "riviere" ? "riviere" : "route",
				mode: t.mode === "libre" ? "libre" : "cases",
				de: String(t.de || ""),
				vers: String(t.vers || ""),
				points: Array.isArray(t.points) ? t.points.slice() : []
			};
		}) : []; // Liste normalisée des traits.
		return { titre: String(d.titre || "Carte du Chapitre 1"), lieux: lieux, traits: traits };
	} // Fin normaliserDonnees.

	function lireBrouillon() { // Lit le brouillon dans localStorage sans planter.
		try {
			const brut = localStorage.getItem(CLE_BROUILLON);
			if (!brut) return null;
			const parsed = JSON.parse(brut);
			return parsed && Array.isArray(parsed.ops) ? parsed : null;
		} catch (e) {
			return null;
		}
	} // Fin lireBrouillon.

	function ecrireBrouillon(ops) { // Enregistre ou efface le brouillon localStorage.
		try {
			if (!ops || ops.length === 0) localStorage.removeItem(CLE_BROUILLON);
			else localStorage.setItem(CLE_BROUILLON, JSON.stringify({ ops: ops }));
		} catch (e) { /* Ignore si stockage bloqué. */ }
	} // Fin ecrireBrouillon.

	function trouverLieu(etat, id) { // Cherche un lieu par son id.
		return etat.lieux.find(function (l) { return l.id === id; }) || null;
	} // Fin trouverLieu.

	function appliquerOpsSurDonnees(cible, ops) { // Applique une liste d'opérations sur { lieux, traits }.
		if (!cible || !Array.isArray(cible.lieux) || !Array.isArray(ops)) return;
		if (!Array.isArray(cible.traits)) cible.traits = [];

		ops.forEach(function (op) { // Ajouts de lieux.
			if (op && op.type === "lieu_ajoute" && op.lieu && op.lieu.id) {
				if (!cible.lieux.some(function (l) { return l.id === op.lieu.id; })) {
					cible.lieux.push(copier(op.lieu));
				}
			}
		});

		ops.forEach(function (op) { // Modifications de lieux.
			if (op && op.type === "lieu_modifie" && op.id && op.champs) {
				const l = cible.lieux.find(function (x) { return x.id === op.id; });
				if (l) {
					Object.keys(op.champs).forEach(function (c) {
						l[c] = copier(op.champs[c].apres);
					});
				}
			}
		});

		ops.forEach(function (op) { // Retraits de lieux et traits liés.
			if (op && op.type === "lieu_retire" && op.id) {
				cible.lieux = cible.lieux.filter(function (x) { return x.id !== op.id; });
				cible.traits = cible.traits.filter(function (t) { return t.de !== op.id && t.vers !== op.id; });
			}
		});

		ops.forEach(function (op) { // Ajouts de traits.
			if (op && op.type === "trait_ajoute" && op.trait && op.trait.id) {
				if (!cible.traits.some(function (t) { return t.id === op.trait.id; })) {
					cible.traits.push(copier(op.trait));
				}
			}
		});

		ops.forEach(function (op) { // Retraits de traits.
			if (op && op.type === "trait_retire" && op.id) {
				cible.traits = cible.traits.filter(function (t) { return t.id !== op.id; });
			}
		});
	} // Fin appliquerOpsSurDonnees.

	function calculerOps(base, etat) { // Compare base et état courant pour produire les ops.
		const ops = [];
		const baseLieux = {};
		const curLieux = {};
		base.lieux.forEach(function (l) { baseLieux[l.id] = l; });
		etat.lieux.forEach(function (l) { curLieux[l.id] = l; });

		base.lieux.forEach(function (orig) { // Lieux retirés ou modifiés.
			const cur = curLieux[orig.id];
			if (!cur) {
				ops.push({ type: "lieu_retire", id: orig.id, dit: "Lieu « " + orig.nom + " » retiré." });
				return;
			}
			const champs = {};
			CHAMPS_TEXTE.forEach(function (c) {
				if ((cur[c] || "") !== (orig[c] || "")) champs[c] = { avant: orig[c], apres: cur[c] };
			});
			CHAMPS_LISTE.forEach(function (c) {
				if (JSON.stringify(cur[c] || []) !== JSON.stringify(orig[c] || [])) {
					champs[c] = { avant: copier(orig[c] || []), apres: copier(cur[c] || []) };
				}
			});
			if (cur.x !== orig.x) champs.x = { avant: orig.x, apres: cur.x };
			if (cur.y !== orig.y) champs.y = { avant: orig.y, apres: cur.y };

			const cles = Object.keys(champs);
			if (cles.length === 0) return;

			const diffs = [];
			if (champs.x || champs.y) diffs.push("déplacé (" + cur.x + "%, " + cur.y + "%)");
			if (champs.nom) diffs.push("renommé « " + cur.nom + " »");
			if (champs.region) diffs.push("région : " + (cur.region || "aucune"));
			if (champs.role) diffs.push("rôle modifié");
			if (champs.details) diffs.push("détails modifiés");
			if (champs.quartiers) diffs.push("quartiers (" + cur.quartiers.length + ")");
			if (champs.pnj) diffs.push("PNJ (" + cur.pnj.length + ")");
			if (champs.remarque) diffs.push("remarque modifiée");

			ops.push({
				type: "lieu_modifie",
				id: orig.id,
				champs: champs,
				dit: "Lieu « " + orig.nom + " » : " + diffs.join(", ") + "."
			});
		});

		etat.lieux.forEach(function (cur) { // Lieux ajoutés.
			if (!baseLieux[cur.id]) {
				ops.push({
					type: "lieu_ajoute",
					id: cur.id,
					lieu: copier(cur),
					dit: "Lieu « " + cur.nom + " » ajouté (" + cur.x + "%, " + cur.y + "%)."
				});
			}
		});

		const baseTraits = {};
		const curTraits = {};
		base.traits.forEach(function (t) { baseTraits[t.id] = t; });
		etat.traits.forEach(function (t) { curTraits[t.id] = t; });

		base.traits.forEach(function (orig) { // Traits retirés.
			if (!curTraits[orig.id]) {
				const lib = orig.genre === "riviere" ? "Rivière" : "Route";
				ops.push({ type: "trait_retire", id: orig.id, dit: lib + " retirée." });
			}
		});

		etat.traits.forEach(function (cur) { // Traits ajoutés.
			if (!baseTraits[cur.id]) {
				const lib = cur.genre === "riviere" ? "Rivière" : "Route";
				let prec = "à main levée";
				if (cur.mode === "cases") {
					const a = trouverLieu(etat, cur.de);
					const b = trouverLieu(etat, cur.vers);
					prec = (a ? a.nom : cur.de) + " ↔ " + (b ? b.nom : cur.vers);
				}
				ops.push({ type: "trait_ajoute", id: cur.id, trait: copier(cur), dit: lib + " ajoutée (" + prec + ")." });
			}
		});

		return ops;
	} // Fin calculerOps.

	window.monterCarte = function (racine, donnees, options) { // Monte la carte interactive dans racine.
		if (!racine) return null;
		const envoyerFn = options && typeof options.envoyer === "function" ? options.envoyer : null;
		const sourceBrute = normaliserDonnees(donnees); // Données d'origine du JSON.
		let base = copier(sourceBrute); // Base avec notes non lues déjà envoyées.
		let etat = copier(base); // État en cours d'édition.

		const brouillonInitial = lireBrouillon();
		if (brouillonInitial) appliquerOpsSurDonnees(etat, brouillonInitial.ops);

		let selection = etat.lieux.length ? etat.lieux[0].id : ""; // Lieu ouvert dans la fiche.
		let mode = "deplacer"; // deplacer | route_cases | riviere_cases | route_libre | riviere_libre.
		let departTrait = ""; // Id du 1er lieu cliqué en mode 2 cases.
		let ajoutOuvert = false; // Tiroir d'ajout de lieu.
		let confirmLieuId = ""; // Id du lieu en attente de 2e clic pour effacer.
		let confirmTraitId = ""; // Id du trait en attente de 2e clic pour effacer.
		let envoiEnCours = false;
		let messageStatut = "";
		let typeStatut = "";

		racine.innerHTML = '<div class="hc-boite">' +
			'<div class="hc-outils"></div>' +
			'<div class="hc-aide"></div>' +
			'<div class="hc-zone-ajout"></div>' +
			'<div class="hc-split"><div class="hc-zone-plateau"></div><div class="hc-zone-fiche"></div></div>' +
			'<div class="hc-zone-listes"></div>' +
			'<div class="hc-zone-pied"></div>' +
			'</div>';

		const zOutils = racine.querySelector(".hc-outils");
		const zAide = racine.querySelector(".hc-aide");
		const zAjout = racine.querySelector(".hc-zone-ajout");
		const zPlateau = racine.querySelector(".hc-zone-plateau");
		const zFiche = racine.querySelector(".hc-zone-fiche");
		const zListes = racine.querySelector(".hc-zone-listes");
		const zPied = racine.querySelector(".hc-zone-pied");

		function sauvegarder() { // Sauvegarde le brouillon courant dans localStorage.
			ecrireBrouillon(calculerOps(base, etat));
		} // Fin sauvegarder.

		function libelleMode() { // Phrase courte expliquant le mode actif.
			if (mode === "deplacer") return "Glisse une case pour la déplacer, ou touche-la pour ouvrir sa fiche.";
			if (mode === "route_cases") return departTrait ? "Touche le 2e lieu pour tracer la route." : "Touche le 1er lieu de la route.";
			if (mode === "riviere_cases") return departTrait ? "Touche le 2e lieu pour tracer la rivière." : "Touche le 1er lieu de la rivière.";
			if (mode === "route_libre") return "Dessine une route directement sur la carte (glisser).";
			if (mode === "riviere_libre") return "Dessine une rivière directement sur la carte (glisser).";
			return "";
		} // Fin libelleMode.

		function dessinerOutils() { // Barre d'outils en haut de la carte.
			const btns = [
				["deplacer", "✋ Déplacer / Ouvrir"],
				["route_cases", "━ Route (2 lieux)"],
				["riviere_cases", "〰 Rivière (2 lieux)"],
				["route_libre", "✏ Route (libre)"],
				["riviere_libre", "🌊 Rivière (libre)"]
			];
			zOutils.innerHTML = btns.map(function (b) {
				return '<button type="button" class="at-btn" data-mode="' + b[0] + '" aria-pressed="' + (mode === b[0]) + '">' + b[1] + '</button>';
			}).join("") +
				'<button type="button" class="at-btn at-btn-or hc-btn-ajouter" style="margin-left:auto">' + (ajoutOuvert ? "Fermer l'ajout" : "+ Ajouter un lieu") + '</button>';
			zAide.textContent = libelleMode();

			zOutils.querySelectorAll("[data-mode]").forEach(function (b) {
				b.addEventListener("click", function () {
					mode = this.dataset.mode;
					departTrait = "";
					dessinerOutils();
					dessinerPlateau();
				});
			});
			const btnAjout = zOutils.querySelector(".hc-btn-ajouter");
			if (btnAjout) {
				btnAjout.addEventListener("click", function () {
					ajoutOuvert = !ajoutOuvert;
					dessinerOutils();
					dessinerAjout();
				});
			}
		} // Fin dessinerOutils.

		function dessinerAjout() { // Tiroir simple pour ajouter un nouveau lieu.
			if (!ajoutOuvert) { zAjout.innerHTML = ""; return; }
			zAjout.innerHTML = '<form class="hc-tiroir-ajout">' +
				'<div class="hc-champ" style="flex:1;min-width:180px"><label>Nom du nouveau lieu</label><input type="text" class="at-champ hc-ajout-nom" required placeholder="Ex : Tour du Guet"></div>' +
				'<div class="hc-champ" style="min-width:140px"><label>Région</label><input type="text" class="at-champ hc-ajout-region" placeholder="Ex : collines"></div>' +
				'<button type="submit" class="at-btn at-btn-or">Créer le lieu</button>' +
				'</form>';
			const form = zAjout.querySelector("form");
			form.addEventListener("submit", function (e) {
				e.preventDefault();
				const nom = form.querySelector(".hc-ajout-nom").value.trim();
				if (!nom) return;
				const region = form.querySelector(".hc-ajout-region").value.trim();
				const id = "lieu_" + Date.now();
				etat.lieux.push({
					id: id, nom: nom, x: 50, y: 50, region: region,
					role: "", details: "", quartiers: [], pnj: [], remarque: ""
				});
				selection = id;
				ajoutOuvert = false;
				mode = "deplacer";
				sauvegarder();
				dessinerTout();
			});
		} // Fin dessinerAjout.

		function contenuSvgTraits() { // Génère les lignes SVG des routes et rivières.
			return etat.traits.map(function (t) {
				const estRiv = t.genre === "riviere";
				const couleur = estRiv ? "#60a5fa" : "#dab867";
				const tirets = estRiv ? "" : ' stroke-dasharray="2.2 1.4"';
				const epais = estRiv ? "1.3" : "1.1";
				if (t.mode === "cases") {
					const a = trouverLieu(etat, t.de);
					const b = trouverLieu(etat, t.vers);
					if (!a || !b) return "";
					return '<line x1="' + a.x + '" y1="' + a.y + '" x2="' + b.x + '" y2="' + b.y + '" stroke="' + couleur + '" stroke-width="' + epais + '"' + tirets + ' stroke-linecap="round" opacity="0.85"/>';
				}
				if (Array.isArray(t.points) && t.points.length >= 2) {
					const pts = t.points.map(function (p) { return p[0] + "," + p[1]; }).join(" ");
					return '<polyline points="' + pts + '" fill="none" stroke="' + couleur + '" stroke-width="' + epais + '"' + tirets + ' stroke-linecap="round" stroke-linejoin="round" opacity="0.85"/>';
				}
				return "";
			}).join("");
		} // Fin contenuSvgTraits.

		function dessinerPlateau() { // Dessine la carte interactive (SVG + cases déplaçables).
			const clsLibre = (mode === "route_libre" || mode === "riviere_libre") ? " hc-mode-libre" : "";
			const casesHtml = etat.lieux.map(function (l) {
				const clsSel = l.id === selection ? " hc-sel" : "";
				const clsDep = l.id === departTrait ? " hc-depart" : "";
				return '<div class="hc-case' + clsSel + clsDep + '" data-id="' + echapper(l.id) + '" style="left:' + l.x + '%;top:' + l.y + '%">' +
					'<span class="hc-case-nom">' + echapper(l.nom) + '</span>' +
					(l.region ? '<span class="hc-case-reg">' + echapper(l.region) + '</span>' : '') +
					'</div>';
			}).join("");

			zPlateau.innerHTML = '<div class="hc-tableau' + clsLibre + '">' +
				'<svg class="hc-svg" viewBox="0 0 100 100" preserveAspectRatio="none">' + contenuSvgTraits() + '</svg>' +
				casesHtml +
				'</div>';

			const tableau = zPlateau.querySelector(".hc-tableau");
			const svg = tableau.querySelector(".hc-svg");

			// Glisser-déposer et clic sur chaque case lieu.
			tableau.querySelectorAll(".hc-case").forEach(function (el) {
				el.addEventListener("pointerdown", function (e) {
					if (mode === "route_libre" || mode === "riviere_libre") return; // Laisse le dessin libre gérer.
					e.stopPropagation();
					const id = el.dataset.id;
					const lieu = trouverLieu(etat, id);
					if (!lieu) return;

					const rect = tableau.getBoundingClientRect();
					const startX = e.clientX;
					const startY = e.clientY;
					const origX = lieu.x;
					const origY = lieu.y;
					let aBouge = false;
					if (el.setPointerCapture) { try { el.setPointerCapture(e.pointerId); } catch (err) {} }

					function surMove(ev) {
						if (mode !== "deplacer") return; // Glisser uniquement en mode déplacer.
						const dx = ev.clientX - startX;
						const dy = ev.clientY - startY;
						if (!aBouge && Math.hypot(dx, dy) < 5) return;
						aBouge = true;
						lieu.x = arrondir1(borner(origX + (dx / rect.width) * 100, 3, 97));
						lieu.y = arrondir1(borner(origY + (dy / rect.height) * 100, 3, 97));
						el.style.left = lieu.x + "%";
						el.style.top = lieu.y + "%";
						svg.innerHTML = contenuSvgTraits(); // Met à jour les traits reliés en direct.
					}

					function surUp() {
						window.removeEventListener("pointermove", surMove);
						window.removeEventListener("pointerup", surUp);
						if (aBouge) {
							sauvegarder();
							dessinerFiche();
							dessinerPied();
						} else {
							gererClicLieu(id);
						}
					}

					window.addEventListener("pointermove", surMove);
					window.addEventListener("pointerup", surUp);
				});
			});

			// Dessin à main levée sur le plateau.
			if (mode === "route_libre" || mode === "riviere_libre") {
				tableau.addEventListener("pointerdown", function (e) {
					const rect = tableau.getBoundingClientRect();
					const pts = [[
						arrondir1(borner(((e.clientX - rect.left) / rect.width) * 100, 1, 99)),
						arrondir1(borner(((e.clientY - rect.top) / rect.height) * 100, 1, 99))
					]];
					const genre = mode === "riviere_libre" ? "riviere" : "route";
					const couleur = genre === "riviere" ? "#60a5fa" : "#dab867";
					const poly = document.createElementNS("http://www.w3.org/2000/svg", "polyline");
					poly.setAttribute("fill", "none");
					poly.setAttribute("stroke", couleur);
					poly.setAttribute("stroke-width", "1.3");
					if (genre === "route") poly.setAttribute("stroke-dasharray", "2.2 1.4");
					svg.appendChild(poly);

					function surMove(ev) {
						const nx = arrondir1(borner(((ev.clientX - rect.left) / rect.width) * 100, 1, 99));
						const ny = arrondir1(borner(((ev.clientY - rect.top) / rect.height) * 100, 1, 99));
						const dernier = pts[pts.length - 1];
						if (Math.hypot(nx - dernier[0], ny - dernier[1]) >= 1.2) {
							pts.push([nx, ny]);
							poly.setAttribute("points", pts.map(function (p) { return p[0] + "," + p[1]; }).join(" "));
						}
					}

					function surUp() {
						window.removeEventListener("pointermove", surMove);
						window.removeEventListener("pointerup", surUp);
						if (pts.length >= 2) {
							etat.traits.push({
								id: "trait_" + Date.now(),
								genre: genre,
								mode: "libre",
								de: "",
								vers: "",
								points: pts
							});
							sauvegarder();
							dessinerTout();
						} else {
							poly.remove();
						}
					}

					window.addEventListener("pointermove", surMove);
					window.addEventListener("pointerup", surUp);
				});
			}
		} // Fin dessinerPlateau.

		function gererClicLieu(id) { // Traite un clic simple sur une case lieu selon le mode.
			if (mode === "route_cases" || mode === "riviere_cases") {
				if (!departTrait) {
					departTrait = id;
					dessinerOutils();
					dessinerPlateau();
					return;
				}
				if (departTrait !== id) {
					etat.traits.push({
						id: "trait_" + Date.now(),
						genre: mode === "riviere_cases" ? "riviere" : "route",
						mode: "cases",
						de: departTrait,
						vers: id,
						points: []
					});
					sauvegarder();
				}
				departTrait = "";
				dessinerOutils();
				dessinerPlateau();
				dessinerListes();
				dessinerPied();
				return;
			}
			selection = id;
			confirmLieuId = "";
			dessinerPlateau();
			dessinerFiche();
		} // Fin gererClicLieu.

		function dessinerFiche() { // Affiche et édite le lieu sélectionné.
			const l = trouverLieu(etat, selection);
			if (!l) {
				zFiche.innerHTML = '<div class="hc-fiche"><div class="at-doux">Touche une case sur la carte pour la détailler.</div></div>';
				return;
			}
			const enConfirm = confirmLieuId === l.id;
			zFiche.innerHTML = '<div class="hc-fiche">' +
				'<div class="hc-fiche-tete"><strong>' + echapper(l.nom) + '</strong><span class="hc-coords">Position : ' + l.x + '% · ' + l.y + '%</span></div>' +
				'<div class="hc-champ"><label>Nom du lieu</label><input type="text" class="at-champ hc-f-nom" value="' + echapper(l.nom) + '"></div>' +
				'<div class="hc-champ"><label>Région</label><input type="text" class="at-champ hc-f-region" value="' + echapper(l.region) + '" placeholder="vallée, forêt, cité, montagne…"></div>' +
				'<div class="hc-champ"><label>Rôle dans l\'histoire</label><input type="text" class="at-champ hc-f-role" value="' + echapper(l.role) + '"></div>' +
				'<div class="hc-champ"><label>Détails</label><textarea class="at-champ hc-f-details" rows="2">' + echapper(l.details) + '</textarea></div>' +
				'<div class="hc-champ"><label>Quartiers (séparés par des virgules)</label><textarea class="at-champ hc-f-quartiers" rows="2">' + echapper((l.quartiers || []).join(", ")) + '</textarea></div>' +
				'<div class="hc-champ"><label>PNJ présents (séparés par des virgules)</label><input type="text" class="at-champ hc-f-pnj" value="' + echapper((l.pnj || []).join(", ")) + '"></div>' +
				'<div class="hc-champ"><label>Remarque pour Claude</label><textarea class="at-champ hc-f-remarque" rows="2">' + echapper(l.remarque) + '</textarea></div>' +
				'<div class="hc-retrait">' +
				(enConfirm
					? '<button type="button" class="at-btn at-btn-danger hc-btn-conf-effacer">Confirmer l\'effacement</button><button type="button" class="at-btn hc-btn-ann-effacer">Annuler</button>'
					: '<button type="button" class="at-btn at-btn-danger hc-btn-effacer">Effacer ce lieu</button>') +
				'</div></div>';

			function majChamp(sel, fn) {
				const el = zFiche.querySelector(sel);
				if (!el) return;
				el.addEventListener("input", function () {
					fn(this.value);
					sauvegarder();
					dessinerPied();
				});
			}

			majChamp(".hc-f-nom", function (v) {
				l.nom = v;
				const caseDom = zPlateau.querySelector('.hc-case[data-id="' + l.id + '"] .hc-case-nom');
				if (caseDom) caseDom.textContent = v || "Sans nom";
				const titreDom = zFiche.querySelector(".hc-fiche-tete strong");
				if (titreDom) titreDom.textContent = v || "Sans nom";
			});
			majChamp(".hc-f-region", function (v) { l.region = v; dessinerPlateau(); });
			majChamp(".hc-f-role", function (v) { l.role = v; });
			majChamp(".hc-f-details", function (v) { l.details = v; });
			majChamp(".hc-f-quartiers", function (v) { l.quartiers = texteVersListe(v); });
			majChamp(".hc-f-pnj", function (v) { l.pnj = texteVersListe(v); });
			majChamp(".hc-f-remarque", function (v) { l.remarque = v; });

			const bEff = zFiche.querySelector(".hc-btn-effacer");
			if (bEff) bEff.addEventListener("click", function () { confirmLieuId = l.id; dessinerFiche(); });
			const bAnn = zFiche.querySelector(".hc-btn-ann-effacer");
			if (bAnn) bAnn.addEventListener("click", function () { confirmLieuId = ""; dessinerFiche(); });
			const bConf = zFiche.querySelector(".hc-btn-conf-effacer");
			if (bConf) bConf.addEventListener("click", function () {
				etat.lieux = etat.lieux.filter(function (x) { return x.id !== l.id; });
				etat.traits = etat.traits.filter(function (t) { return t.de !== l.id && t.vers !== l.id; });
				confirmLieuId = "";
				selection = etat.lieux.length ? etat.lieux[0].id : "";
				sauvegarder();
				dessinerTout();
			});
		} // Fin dessinerFiche.

		function dessinerListes() { // Listes repliées des lieux et traits + bouton Tout ouvrir.
			const lieuxLi = etat.lieux.map(function (l) {
				return '<li class="hc-liste-item"><span><strong>' + echapper(l.nom) + '</strong>' +
					(l.region ? ' <span class="at-doux">(' + echapper(l.region) + ')</span>' : '') +
					'</span><button type="button" class="at-btn hc-ouvrir-lieu" data-id="' + echapper(l.id) + '">Ouvrir</button></li>';
			}).join("");

			const traitsLi = etat.traits.map(function (t) {
				const lib = t.genre === "riviere" ? "🌊 Rivière" : "━ Route";
				let desc = "à main levée";
				if (t.mode === "cases") {
					const a = trouverLieu(etat, t.de);
					const b = trouverLieu(etat, t.vers);
					desc = (a ? a.nom : t.de) + " ↔ " + (b ? b.nom : t.vers);
				}
				const enConf = confirmTraitId === t.id;
				const btns = enConf
					? '<button type="button" class="at-btn at-btn-danger hc-conf-trait" data-id="' + echapper(t.id) + '">Confirmer</button><button type="button" class="at-btn hc-ann-trait">Annuler</button>'
					: '<button type="button" class="at-btn hc-eff-trait" data-id="' + echapper(t.id) + '">Effacer</button>';
				return '<li class="hc-liste-item"><span>' + lib + ' · ' + echapper(desc) + '</span><span>' + btns + '</span></li>';
			}).join("");

			zListes.innerHTML = '<div class="hc-listes-tete"><button type="button" class="at-btn hc-btn-tout">Tout ouvrir</button></div>' +
				'<details class="hc-pli"><summary>Liste des lieux (' + etat.lieux.length + ')</summary><ul class="hc-liste-items">' + lieuxLi + '</ul></details>' +
				'<details class="hc-pli"><summary>Routes et rivières tracées (' + etat.traits.length + ')</summary><ul class="hc-liste-items">' + (traitsLi || '<li class="at-doux">Aucun trait tracé.</li>') + '</ul></details>';

			const btnTout = zListes.querySelector(".hc-btn-tout");
			btnTout.addEventListener("click", function () {
				const plis = zListes.querySelectorAll("details.hc-pli");
				const ouvrir = Array.from(plis).some(function (p) { return !p.open; });
				plis.forEach(function (p) { p.open = ouvrir; });
				btnTout.textContent = ouvrir ? "Tout fermer" : "Tout ouvrir";
			});

			zListes.querySelectorAll(".hc-ouvrir-lieu").forEach(function (b) {
				b.addEventListener("click", function () {
					selection = this.dataset.id;
					dessinerPlateau();
					dessinerFiche();
					if (zFiche.scrollIntoView) zFiche.scrollIntoView({ behavior: "smooth", block: "start" });
				});
			});
			zListes.querySelectorAll(".hc-eff-trait").forEach(function (b) {
				b.addEventListener("click", function () { confirmTraitId = this.dataset.id; dessinerListes(); });
			});
			zListes.querySelectorAll(".hc-ann-trait").forEach(function () {
				confirmTraitId = "";
				dessinerListes();
			});
			zListes.querySelectorAll(".hc-conf-trait").forEach(function (b) {
				b.addEventListener("click", function () {
					const tid = this.dataset.id;
					etat.traits = etat.traits.filter(function (t) { return t.id !== tid; });
					confirmTraitId = "";
					sauvegarder();
					dessinerPlateau();
					dessinerListes();
					dessinerPied();
				});
			});
		} // Fin dessinerListes.

		function dessinerPied() { // Pied identique à La route de l'histoire : changements, Envoyer, Tout annuler.
			const ops = calculerOps(base, etat);
			const phrases = ops.map(function (o) { return o.dit; }).filter(Boolean);
			const nb = ops.length;
			const texteNb = nb === 0 ? "Aucun changement" : (nb === 1 ? "1 changement" : nb + " changements");
			const listeHtml = phrases.length
				? '<ul class="rh-liste-changements">' + phrases.map(function (c) { return '<li>' + echapper(c) + '</li>'; }).join("") + '</ul>'
				: '<div class="at-doux">Déplace une case, modifie un lieu ou trace une route/rivière pour voir les changements ici.</div>';
			const desactive = (nb === 0 || envoiEnCours) ? " disabled" : "";

			zPied.innerHTML = '<div class="rh-pied">' +
				'<div class="rh-pied-haut"><strong style="font-size:16px">' + texteNb + '</strong>' +
				'<div class="rh-pied-actions">' +
				'<button type="button" class="at-btn at-btn-or hc-btn-envoyer"' + desactive + '>Envoyer à Claude</button>' +
				'<button type="button" class="at-btn hc-btn-annuler"' + desactive + '>Tout annuler</button>' +
				'</div></div>' + listeHtml +
				'<div class="rh-statut' + (typeStatut ? ' ' + typeStatut : '') + '" aria-live="polite">' + echapper(messageStatut) + '</div>' +
				'</div>';

			const bAnn = zPied.querySelector(".hc-btn-annuler");
			if (bAnn) bAnn.addEventListener("click", function () {
				if (envoiEnCours) return;
				etat = copier(base);
				if (!trouverLieu(etat, selection)) selection = etat.lieux.length ? etat.lieux[0].id : "";
				ecrireBrouillon([]);
				messageStatut = "";
				typeStatut = "";
				dessinerTout();
			});

			const bEnv = zPied.querySelector(".hc-btn-envoyer");
			if (bEnv) bEnv.addEventListener("click", function () {
				const opsAEnvoyer = calculerOps(base, etat);
				if (opsAEnvoyer.length === 0 || envoiEnCours) return;
				if (!envoyerFn) {
					messageStatut = "Enregistrement indisponible ici : tes changements sont gardés dans ce navigateur.";
					typeStatut = "rh-err";
					dessinerPied();
					return;
				}
				envoiEnCours = true;
				messageStatut = "Envoi en cours…";
				typeStatut = "";
				dessinerPied();
				Promise.resolve(envoyerFn(opsAEnvoyer)).then(function () {
					envoiEnCours = false;
					appliquerOpsSurDonnees(base, opsAEnvoyer);
					etat = copier(base);
					if (!trouverLieu(etat, selection)) selection = etat.lieux.length ? etat.lieux[0].id : "";
					ecrireBrouillon([]);
					messageStatut = "✓ Envoyé : Claude l'appliquera à sa prochaine séance.";
					typeStatut = "rh-ok";
					dessinerTout();
				}).catch(function () {
					envoiEnCours = false;
					messageStatut = "Envoi impossible : tes changements sont gardés ici sans rien perdre, réessaie plus tard.";
					typeStatut = "rh-err";
					dessinerPied();
				});
			});
		} // Fin dessinerPied.

		function dessinerTout() { // Redessine toute l'interface de la carte.
			dessinerOutils();
			dessinerAjout();
			dessinerPlateau();
			dessinerFiche();
			dessinerListes();
			dessinerPied();
		} // Fin dessinerTout.

		dessinerTout();

		return {
			montrerEnAttente: function (ops) { // Synchronise les notes envoyées non encore lues.
				const brouillon = lireBrouillon();
				const selAvant = selection;
				base = copier(sourceBrute);
				appliquerOpsSurDonnees(base, Array.isArray(ops) ? ops : []);
				etat = copier(base);
				if (brouillon) appliquerOpsSurDonnees(etat, brouillon.ops);
				if (trouverLieu(etat, selAvant)) selection = selAvant;
				else selection = etat.lieux.length ? etat.lieux[0].id : "";
				dessinerTout();
			}
		};
	}; // Fin window.monterCarte.
})();
