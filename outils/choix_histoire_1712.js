/* Script partagé des 3 maquettes « La route de l'histoire » (propositions A, B, C). */
(function () { // Fonction anonyme pour ne pas polluer la page hôte.
	"use strict"; // Mode strict pour éviter les erreurs silencieuses.

	const DONNEES_BASE = window.RH_DONNEES || { actes: [], lieux: [], missions: [] }; // Données JSON injectées par Python.

	const SORTES = { // Définition visuelle et simple des 3 sortes de missions.
		principale: { nom: "Principale", phrase: "l'histoire, obligatoire", couleur: "#f0b84d", fond: "rgba(240, 184, 77, 0.14)", forme: "rond" }, // Principale : or, gros rond.
		secondaire: { nom: "Secondaire", phrase: "une vraie petite histoire, au choix", couleur: "#60a5fa", fond: "rgba(96, 165, 250, 0.14)", forme: "losange" }, // Secondaire : bleu, losange.
		annexe: { nom: "Annexe", phrase: "un petit moment : rêve, détail vivant", couleur: "#6dd472", fond: "rgba(109, 212, 114, 0.14)", forme: "point" } // Annexe : vert, petit point.
	}; // Fin des sortes.

	function copier(obj) { // Crée une copie indépendante d'un objet ou tableau.
		return JSON.parse(JSON.stringify(obj)); // Sérialisation JSON pour cloner proprement.
	} // Fin copier.

	function echapper(txt) { // Protège les caractères spéciaux HTML.
		return String(txt === undefined || txt === null ? "" : txt) // Convertit en texte sûr.
			.replace(/&/g, "&amp;") // Échappe les esperluettes.
			.replace(/</g, "&lt;") // Échappe les chevrons ouvrants.
			.replace(/>/g, "&gt;") // Échappe les chevrons fermants.
			.replace(/"/g, "&quot;"); // Échappe les guillemets.
	} // Fin echapper.

	function creerEtat(mode) { // Initialise l'état indépendant d'une maquette.
		const copie = copier(DONNEES_BASE); // Copie propre des données de départ.
		const ouverts = {}; // Carte des panneaux d'actes ouverts.
		copie.actes.forEach(function (a) { // Ouvre seulement le prologue et l'acte IV au départ.
			const cleBas = (a.cle || "").toLowerCase(); // Clé en minuscules.
			const nomBas = (a.nom || "").toLowerCase(); // Nom en minuscules.
			const estPrologue = cleBas === "prologue" || nomBas.indexOf("prologue") !== -1; // Détecte le prologue.
			const estActe4 = cleBas === "acte4" || cleBas === "acte_4" || /\bacte\s*(iv|4)\b/i.test(a.nom || ""); // Détecte l'acte IV.
			ouverts[a.cle] = estPrologue || estActe4; // Seuls ces deux actes sont ouverts.
		}); // Fin boucle actes.
		const defautA = copie.missions.find(function (m) { return m.cle === "ch1_14"; }); // Cherche « Le Dilemme de Valcreux ».
		const selectionInit = (mode === "A" && defautA) ? defautA.cle : (copie.missions.length ? copie.missions[0].cle : ""); // Mission choisie au départ.
		return { // Renvoie l'objet d'état complet.
			actes: copie.actes, // Liste des actes.
			lieux: copie.lieux, // Liste des lieux.
			missions: copie.missions, // Liste modifiable des missions.
			selection: selectionInit, // Mission sélectionnée par défaut.
			actesOuverts: ouverts, // État replié ou ouvert de chaque acte.
			ajoutOuvert: false, // Formulaire d'ajout fermé au départ.
			confirmRetrait: null, // Clé en attente de confirmation de retrait.
			messageErreur: "", // Message d'erreur simple (ex. boucle).
			messageEnvoi: false, // Indique si l'encadré d'envoi maquette est visible.
			filtreSorte: "toutes", // Filtre de sorte pour la proposition C.
			filtreLieu: "tous", // Filtre de lieu pour la proposition C.
			deplaceesParUtilisateur: {}, // Clés des missions déplacées par Issouf.
			compteurNouveau: 1 // Compteur pour nommer les nouvelles clés.
		}; // Fin de l'objet d'état.
	} // Fin creerEtat.

	function trouverMission(etat, cle) { // Cherche une mission par sa clé.
		return etat.missions.find(function (m) { return m.cle === cle; }) || null; // Renvoie la mission ou null.
	} // Fin trouverMission.

	function nomLieu(etat, cleLieu) { // Renvoie le nom lisible d'un lieu.
		const l = etat.lieux.find(function (x) { return x.cle === cleLieu; }); // Cherche le lieu.
		return l ? l.nom : (cleLieu || "Lieu non précisé"); // Renvoie son nom ou un texte simple.
	} // Fin nomLieu.

	function nomActe(etat, cleActe) { // Renvoie le nom lisible d'un acte.
		const a = etat.actes.find(function (x) { return x.cle === cleActe; }); // Cherche l'acte.
		return a ? a.nom : (cleActe || "Acte"); // Renvoie son nom.
	} // Fin nomActe.

	function indexActe(etat, cleActe) { // Renvoie la position d'un acte pour le tri.
		const idx = etat.actes.findIndex(function (a) { return a.cle === cleActe; }); // Cherche l'indice.
		return idx === -1 ? 999 : idx; // Place à la fin si inconnu.
	} // Fin indexActe.

	function missionsTriees(etat) { // Trie les missions par acte puis par ordre.
		return etat.missions.slice().sort(function (a, b) { // Copie et trie sans modifier l'original.
			const ia = indexActe(etat, a.acte); // Indice de l'acte de a.
			const ib = indexActe(etat, b.acte); // Indice de l'acte de b.
			if (ia !== ib) return ia - ib; // Trie d'abord par acte.
			return (a.ordre || 0) - (b.ordre || 0); // Puis par numéro d'ordre.
		}); // Fin du tri.
	} // Fin missionsTriees.

	function creeBoucle(etat, cleMission, cleCible) { // Vérifie si mettre cleMission après cleCible crée une boucle.
		if (!cleCible) return false; // Aucune cible ne crée jamais de boucle.
		if (cleCible === cleMission) return true; // Une mission après elle-même est une boucle.
		const vus = {}; // Ensemble des missions déjà visitées.
		let pile = [cleCible]; // File des parents à remonter.
		while (pile.length > 0) { // Parcourt tous les ancêtres de la cible.
			const courante = pile.pop(); // Prend la mission suivante à vérifier.
			if (courante === cleMission) return true; // Si on retrouve la mission, c'est une boucle.
			if (vus[courante]) continue; // Évite de tourner en rond sur d'éventuels liens.
			vus[courante] = true; // Marque comme visitée.
			const m = trouverMission(etat, courante); // Récupère l'objet mission.
			if (m && Array.isArray(m.apres)) { // Si elle a des prérequis.
				m.apres.forEach(function (parentCle) { pile.push(parentCle); }); // Ajoute ses parents à la pile.
			} // Fin vérification parents.
		} // Fin boucle while.
		return false; // Aucune boucle détectée.
	} // Fin creeBoucle.

	function iconeSorte(type, taille) { // Renvoie un petit SVG (rond, losange ou point) selon la sorte.
		const info = SORTES[type] || SORTES.principale; // Récupère la couleur de la sorte.
		const t = taille || 18; // Taille par défaut de l'icône.
		if (type === "secondaire") { // Losange bleu pour les missions secondaires.
			return '<svg width="' + t + '" height="' + t + '" viewBox="0 0 20 20" aria-hidden="true"><polygon points="10,2 18,10 10,18 2,10" fill="' + info.couleur + '"/></svg>'; // SVG du losange.
		} // Fin cas secondaire.
		if (type === "annexe") { // Petit point vert pour les annexes.
			return '<svg width="' + t + '" height="' + t + '" viewBox="0 0 20 20" aria-hidden="true"><circle cx="10" cy="10" r="5" fill="' + info.couleur + '"/></svg>'; // SVG du petit point.
		} // Fin cas annexe.
		return '<svg width="' + t + '" height="' + t + '" viewBox="0 0 20 20" aria-hidden="true"><circle cx="10" cy="10" r="8" fill="' + info.couleur + '"/></svg>'; // Gros rond or pour principale.
	} // Fin iconeSorte.

	function renumeroterActe(etat, cleActe) { // Réattribue des ordres propres 1..N dans un acte.
		const liste = missionsTriees(etat).filter(function (x) { return x.acte === cleActe; }); // Missions triées de l'acte.
		liste.forEach(function (item, i) { item.ordre = i + 1; }); // Numérote de 1 à N.
	} // Fin renumeroterActe.

	function refaireChainePrincipales(etat) { // Recalcule le « apres » de chaque principale dans l'ordre des actes.
		const principales = missionsTriees(etat).filter(function (m) { return m.type === "principale"; }); // Principales triées.
		principales.forEach(function (p, i) { // Parcourt chaque principale.
			p.apres = i === 0 ? [] : [principales[i - 1].cle]; // Chaîne sur la principale juste avant.
		}); // Fin boucle principales.
	} // Fin refaireChainePrincipales.

	function deplacerOrdre(etat, cleMission, sens) { // Monte (-1) ou descend (+1) une mission parmi sa sorte.
		const m = trouverMission(etat, cleMission); // Trouve la mission.
		if (!m) return; // Sort si introuvable.
		renumeroterActe(etat, m.acte); // Assure des ordres distincts 1..N dans l'acte.
		const listeSorte = missionsTriees(etat).filter(function (x) { return x.acte === m.acte && x.type === m.type; }); // Missions de la même sorte dans l'acte.
		const pos = listeSorte.findIndex(function (x) { return x.cle === cleMission; }); // Position actuelle dans sa sorte.
		const cible = pos + sens; // Position souhaitée dans sa sorte.
		if (cible >= 0 && cible < listeSorte.length) { // Si la voisine de même sorte est dans le même acte.
			const voisine = listeSorte[cible]; // Mission voisine de même sorte.
			const tmpOrdre = m.ordre; // Sauvegarde l'ordre courant.
			m.ordre = voisine.ordre; // Prend la place de la voisine.
			voisine.ordre = tmpOrdre; // Met la voisine à l'ancienne place.
			etat.deplaceesParUtilisateur[m.cle] = true; // Enregistre que cette mission a été déplacée par Issouf.
		} else if (m.type === "principale") { // Si principale au bout de son acte, passe dans l'acte voisin.
			const idxA = indexActe(etat, m.acte); // Indice de l'acte courant.
			const nouvelIdxA = idxA + sens; // Indice de l'acte voisin.
			if (nouvelIdxA >= 0 && nouvelIdxA < etat.actes.length) { // Si l'acte voisin existe.
				const ancienActe = m.acte; // Mémorise l'ancien acte.
				const nouvelActe = etat.actes[nouvelIdxA].cle; // Clé du nouvel acte.
				m.acte = nouvelActe; // Change d'acte.
				m.ordre = sens < 0 ? 999999 : -1; // Fin de l'acte précédent ou début du suivant.
				renumeroterActe(etat, ancienActe); // Réordonne l'ancien acte.
				renumeroterActe(etat, nouvelActe); // Réordonne le nouvel acte.
				etat.actesOuverts[nouvelActe] = true; // Ouvre le nouvel acte.
				etat.deplaceesParUtilisateur[m.cle] = true; // Enregistre le déplacement par Issouf.
			} // Fin si acte voisin existe.
		} // Fin cas changement d'acte.
		if (m.type === "principale") refaireChainePrincipales(etat); // Refait la chaîne des principales.
		etat.messageErreur = ""; // Efface une éventuelle ancienne erreur.
	} // Fin deplacerOrdre.

	function mettreApres(etat, cleMission, cleCible) { // Change le prérequis « apres », l'acte et la position.
		const m = trouverMission(etat, cleMission); // Trouve la mission à modifier.
		if (!m) return false; // Sort si introuvable.
		let cibleReelle = cleCible; // Cible effective après résolution éventuelle.
		let cibleObj = cibleReelle ? trouverMission(etat, cibleReelle) : null; // Récupère la mission cible.
		if (m.type === "principale" && cibleObj && cibleObj.type !== "principale") { // Si une principale est mise après une secondaire ou annexe.
			const vus = {}; // Évite toute boucle infinie en remontant.
			let curseur = cibleObj; // Commence depuis la cible.
			while (curseur && curseur.type !== "principale" && !vus[curseur.cle]) { // Remonte jusqu'à une principale.
				vus[curseur.cle] = true; // Marque comme visitée.
				const parentCle = curseur.apres && curseur.apres.length ? curseur.apres[0] : ""; // Clé du parent.
				curseur = parentCle ? trouverMission(etat, parentCle) : null; // Passe au parent.
			} // Fin remontée.
			if (curseur && curseur.type === "principale") { // Si une principale parente est trouvée.
				cibleObj = curseur; // Utilise cette principale comme cible.
				cibleReelle = curseur.cle; // Met à jour la clé cible.
			} // Fin si principale trouvée.
		} // Fin résolution cible pour principale.
		const estPrincipaleSurPrincipale = m.type === "principale" && cibleObj && cibleObj.type === "principale"; // Changement d'ordre entre principales.
		if (!estPrincipaleSurPrincipale && cibleReelle && creeBoucle(etat, cleMission, cibleReelle)) { // Vérifie s'il y a une boucle hors principales.
			const nomCible = cibleObj ? cibleObj.titre : cibleReelle; // Nom lisible de la cible.
			etat.messageErreur = "Impossible de mettre « " + m.titre + " » après « " + nomCible + " » : cela créerait une boucle !"; // Message clair sans alert().
			return false; // Refuse le changement.
		} // Fin contrôle boucle.
		if (cibleObj) { // Si une mission cible est choisie.
			const ancienActe = m.acte; // Sauvegarde l'ancien acte.
			m.acte = cibleObj.acte; // Prend l'acte de la mission cible.
			m.ordre = (cibleObj.ordre || 0) + 0.5; // Se place juste après elle.
			renumeroterActe(etat, ancienActe); // Réordonne l'ancien acte.
			renumeroterActe(etat, m.acte); // Réordonne le nouvel acte.
			etat.actesOuverts[m.acte] = true; // Ouvre l'acte cible.
		} // Fin si cible choisie.
		m.apres = cibleReelle ? [cibleReelle] : []; // Enregistre le nouveau parent.
		etat.deplaceesParUtilisateur[m.cle] = true; // Enregistre le déplacement par Issouf.
		if (m.type === "principale") refaireChainePrincipales(etat); // Refait la chaîne des principales.
		etat.messageErreur = ""; // Efface l'erreur.
		return true; // Changement accepté.
	} // Fin mettreApres.

	function ajouterMission(etat, titre, type, apresCle) { // Ajoute une nouvelle mission dans l'état.
		const titrePropre = (titre || "").trim() || "Nouvelle mission"; // Titre par défaut si vide.
		const parent = apresCle ? trouverMission(etat, apresCle) : null; // Cherche la mission précédente.
		const acteChoisi = parent ? parent.acte : (etat.actes[0] ? etat.actes[0].cle : "prologue"); // Même acte que le parent.
		const memesActe = etat.missions.filter(function (x) { return x.acte === acteChoisi; }); // Missions de cet acte.
		const ordreMax = memesActe.reduce(function (mx, x) { return Math.max(mx, x.ordre || 0); }, 0); // Plus grand ordre actuel.
		const nouvelOrdre = parent ? (parent.ordre || ordreMax) + 0.5 : ordreMax + 1; // Place juste après le parent.
		const nouvelleCle = "nouv_" + etat.compteurNouveau++; // Génère une clé unique.
		etat.missions.push({ // Ajoute la nouvelle fiche complète.
			cle: nouvelleCle, // Clé unique.
			type: SORTES[type] ? type : "secondaire", // Sorte choisie.
			genre: "", // Genre vide par défaut.
			acte: acteChoisi, // Acte déduit.
			ordre: nouvelOrdre, // Ordre de placement.
			titre: titrePropre, // Titre saisi.
			lieu: parent ? parent.lieu : (etat.lieux[0] ? etat.lieux[0].cle : ""), // Lieu hérité ou premier lieu.
			resume: "", // Résumé vide.
			texte: "", // Déroulement vide.
			jeu: "", // Ce qu'on joue vide.
			personnages: [], // Aucun personnage au départ.
			ennemis: [], // Aucun ennemi au départ.
			recompense: "", // Récompense vide.
			apres: apresCle ? [apresCle] : [], // Lien vers la mission précédente.
			choix: [], // Aucun choix au départ.
			source: "ajout_maquette" // Marque comme ajoutée dans la maquette.
		}); // Fin push.
		renumeroterActe(etat, acteChoisi); // Renumérote proprement 1..N.
		if (type === "principale") refaireChainePrincipales(etat); // Insère la nouvelle principale dans la chaîne.
		etat.selection = nouvelleCle; // Ouvre la fiche de la nouvelle mission.
		etat.actesOuverts[acteChoisi] = true; // Ouvre le panneau de son acte.
		etat.ajoutOuvert = false; // Ferme le tiroir d'ajout.
		etat.messageErreur = ""; // Efface toute erreur.
	} // Fin ajouterMission.

	function retirerMission(etat, cleMission) { // Retire une mission et raccorde ses suivantes.
		const m = trouverMission(etat, cleMission); // Trouve la mission à retirer.
		if (!m) return; // Sort si introuvable.
		const anciensParents = Array.isArray(m.apres) ? m.apres.slice() : []; // Sauvegarde ses parents.
		etat.missions.forEach(function (autre) { // Parcourt les autres missions.
			if (Array.isArray(autre.apres) && autre.apres.indexOf(cleMission) !== -1) { // Si elle dépendait de la mission retirée.
				autre.apres = anciensParents.slice(); // La raccorde aux anciens parents.
			} // Fin raccordement.
		}); // Fin boucle missions.
		etat.missions = etat.missions.filter(function (x) { return x.cle !== cleMission; }); // Supprime la mission.
		if (m.type === "principale") refaireChainePrincipales(etat); // Refait la chaîne des principales après retrait.
		etat.confirmRetrait = null; // Réinitialise la confirmation.
		etat.messageErreur = ""; // Efface toute erreur.
		if (etat.selection === cleMission) { // Si la mission affichée vient d'être retirée.
			const restantes = missionsTriees(etat); // Cherche une autre mission à afficher.
			etat.selection = restantes.length ? restantes[0].cle : ""; // Sélectionne la première restante.
		} // Fin mise à jour sélection.
	} // Fin retirerMission.

	function calculerChangements(etat) { // Compare l'état courant aux données de départ et liste en français.
		const liste = []; // Tableau des phrases simples.
		const baseParCle = {}; // Index des missions d'origine.
		DONNEES_BASE.missions.forEach(function (m) { baseParCle[m.cle] = m; }); // Remplit l'index d'origine.
		const courantParCle = {}; // Index des missions actuelles.
		etat.missions.forEach(function (m) { courantParCle[m.cle] = m; }); // Remplit l'index courant.
		DONNEES_BASE.missions.forEach(function (orig) { // Vérifie les retraits et modifications.
			const cur = courantParCle[orig.cle]; // Cherche la mission dans l'état actuel.
			if (!cur) { // Si elle a été retirée.
				liste.push("« " + orig.titre + " » retirée."); // Phrase simple de retrait.
				return; // Passe à la suivante.
			} // Fin cas retrait.
			const diffs = []; // Liste des champs modifiés pour cette mission.
			if (cur.titre !== orig.titre) diffs.push("titre changé en « " + cur.titre + " »"); // Titre modifié.
			if (cur.type !== orig.type) diffs.push("sorte changée en " + SORTES[cur.type].nom); // Sorte modifiée.
			if (cur.lieu !== orig.lieu) diffs.push("lieu changé en " + nomLieu(etat, cur.lieu)); // Lieu modifié.
			const deplacee = !!etat.deplaceesParUtilisateur[orig.cle]; // Vrai seulement si déplacée par Issouf.
			const aChangePosition = cur.acte !== orig.acte || (deplacee && ((cur.ordre || 0) !== (orig.ordre || 0) || JSON.stringify(cur.apres || []) !== JSON.stringify(orig.apres || []))); // Vrai si déplacée.
			if (aChangePosition) { // Si la mission a été déplacée.
				const p = cur.apres && cur.apres.length ? trouverMission(etat, cur.apres[0]) : null; // Trouve le nouveau parent.
				const ou = p ? ("maintenant après « " + p.titre + " » (" + nomActe(etat, cur.acte) + ")") : "maintenant au tout début"; // Phrase simple de position.
				liste.push("« " + orig.titre + " » déplacée : " + ou + "."); // Ajoute la phrase de déplacement.
			} // Fin cas déplacement.
			if (cur.resume !== orig.resume) diffs.push("résumé modifié"); // Résumé modifié.
			if (cur.texte !== orig.texte) diffs.push("déroulement modifié"); // Déroulement modifié.
			if (cur.jeu !== orig.jeu) diffs.push("ce qu'on joue modifié"); // Gameplay modifié.
			if ((cur.personnages || []).join(", ") !== (orig.personnages || []).join(", ")) diffs.push("personnages modifiés"); // Personnages modifiés.
			if ((cur.ennemis || []).join(", ") !== (orig.ennemis || []).join(", ")) diffs.push("ennemis modifiés"); // Ennemis modifiés.
			if (cur.recompense !== orig.recompense) diffs.push("récompense modifiée"); // Récompense modifiée.
			if (JSON.stringify(cur.choix || []) !== JSON.stringify(orig.choix || [])) diffs.push("choix modifiés (" + (cur.choix || []).length + ")"); // Choix modifiés.
			if (diffs.length) { // S'il y a au moins une modification.
				liste.push("« " + orig.titre + " » : " + diffs.join(", ") + "."); // Ajoute la phrase récapitulative.
			} // Fin ajout modifications.
		}); // Fin boucle origine.
		etat.missions.forEach(function (cur) { // Vérifie les missions ajoutées.
			if (!baseParCle[cur.cle]) { // Si absente à l'origine.
				const p = cur.apres && cur.apres.length ? trouverMission(etat, cur.apres[0]) : null; // Cherche son parent.
				liste.push("« " + cur.titre + " » ajoutée (" + SORTES[cur.type].nom + (p ? ", après « " + p.titre + " »" : "") + ")."); // Phrase d'ajout.
			} // Fin cas ajout.
		}); // Fin boucle courant.
		return liste; // Renvoie toutes les phrases simples.
	} // Fin calculerChangements.

	function rendreLegende() { // Construit le bandeau de légende commun en haut.
		const cles = ["principale", "secondaire", "annexe"]; // Ordre des 3 sortes.
		const items = cles.map(function (c) { // Génère une carte par sorte.
			const info = SORTES[c]; // Récupère couleur, forme et phrase.
			return '<div class="rh-legende-item" style="border-color:' + info.couleur + ';background:' + info.fond + '">' + // Boîte colorée.
				'<div class="rh-legende-tete">' + iconeSorte(c, 20) + '<span style="color:' + info.couleur + '">' + info.nom + '</span></div>' + // Icône + nom.
				'<div>' + echapper(info.phrase) + '</div>' + // Phrase simple explicative.
				'</div>'; // Fin carte de légende.
		}).join(""); // Assemble les 3 cartes.
		return '<div class="rh-legende">' + items + '</div>'; // Renvoie la grille de légende.
	} // Fin rendreLegende.

	function optionsMissions(etat, cleExclue, valeurCourante) { // Génère les <option> de la liste des missions.
		const liste = missionsTriees(etat); // Missions triées proprement.
		let html = '<option value=""' + (!valeurCourante ? ' selected' : '') + '>Aucune (tout début)</option>'; // Option vide.
		liste.forEach(function (m) { // Parcourt chaque mission.
			if (m.cle === cleExclue) return; // Exclut la mission elle-même si demandé.
			const sel = m.cle === valeurCourante ? ' selected' : ''; // Marque l'option active.
			html += '<option value="' + echapper(m.cle) + '"' + sel + '>' + echapper(m.titre) + ' (' + SORTES[m.type].nom + ')</option>'; // Ajoute l'option.
		}); // Fin boucle.
		return html; // Renvoie le HTML des options.
	} // Fin optionsMissions.

	function rendreBarreAjout(etat) { // Construit la barre d'action et le tiroir « Ajouter une mission ».
		let html = '<div class="rh-barre-outils">' + // Barre du haut.
			'<div style="font-weight:700;font-size:16px">' + etat.missions.length + ' missions</div>' + // Compteur simple.
			'<button type="button" class="at-btn at-btn-or rh-btn-ouvrir-ajout">' + (etat.ajoutOuvert ? 'Fermer' : '+ Ajouter une mission') + '</button>' + // Gros bouton d'ouverture.
			'</div>'; // Fin barre du haut.
		if (etat.ajoutOuvert) { // Si le tiroir d'ajout est ouvert.
			html += '<div class="rh-tiroir-ajout">' + // Panneau du formulaire.
				'<div style="font-weight:700;font-size:16px">Nouvelle mission</div>' + // Titre du panneau.
				'<div class="rh-grille-ajout">' + // Grille des champs.
				'<div class="rh-champ-bloc"><label class="rh-label">Titre</label><input type="text" class="at-champ rh-input-15" id="rh-ajout-titre" placeholder="Ex. Le secret du moulin"></div>' + // Champ titre.
				'<div class="rh-champ-bloc"><label class="rh-label">Sorte</label><select class="at-select rh-input-15" id="rh-ajout-sorte">' + // Sélecteur de sorte.
				'<option value="principale">Principale (or, gros rond)</option>' + // Option principale.
				'<option value="secondaire" selected>Secondaire (bleu, losange)</option>' + // Option secondaire.
				'<option value="annexe">Annexe (vert, petit point)</option>' + // Option annexe.
				'</select></div>' + // Fin select sorte.
				'<div class="rh-champ-bloc"><label class="rh-label">Après quelle mission ?</label><select class="at-select rh-input-15" id="rh-ajout-apres">' + optionsMissions(etat, "", etat.selection) + '</select></div>' + // Sélecteur du parent.
				'</div>' + // Fin grille ajout.
				'<div style="display:flex;gap:10px;flex-wrap:wrap">' + // Boutons de validation.
				'<button type="button" class="at-btn at-btn-vert rh-btn-creer-mission">Créer la mission</button>' + // Bouton créer.
				'<button type="button" class="at-btn rh-btn-annuler-ajout">Annuler</button>' + // Bouton annuler.
				'</div></div>'; // Fin panneau ajout.
		} // Fin si tiroir ouvert.
		return html; // Renvoie le HTML complet.
	} // Fin rendreBarreAjout.

	function attacherBarreAjout(racine, etat, redessiner) { // Branche les événements du tiroir d'ajout.
		const btnOuvrir = racine.querySelector(".rh-btn-ouvrir-ajout"); // Bouton ouvrir/fermer.
		if (btnOuvrir) { // Si présent.
			btnOuvrir.addEventListener("click", function () { // Au clic.
				etat.ajoutOuvert = !etat.ajoutOuvert; // Bascule l'ouverture.
				redessiner(); // Met à jour l'affichage.
			}); // Fin listener.
		} // Fin si btnOuvrir.
		const btnCreer = racine.querySelector(".rh-btn-creer-mission"); // Bouton créer.
		if (btnCreer) { // Si présent.
			btnCreer.addEventListener("click", function () { // Au clic.
				const titre = racine.querySelector("#rh-ajout-titre").value; // Lit le titre saisi.
				const sorte = racine.querySelector("#rh-ajout-sorte").value; // Lit la sorte choisie.
				const apres = racine.querySelector("#rh-ajout-apres").value; // Lit le parent choisi.
				ajouterMission(etat, titre, sorte, apres); // Ajoute la mission.
				redessiner(); // Redessine toute la maquette.
			}); // Fin listener.
		} // Fin si btnCreer.
		const btnAnnuler = racine.querySelector(".rh-btn-annuler-ajout"); // Bouton annuler.
		if (btnAnnuler) { // Si présent.
			btnAnnuler.addEventListener("click", function () { // Au clic.
				etat.ajoutOuvert = false; // Ferme le tiroir.
				redessiner(); // Redessine.
			}); // Fin listener.
		} // Fin si btnAnnuler.
	} // Fin attacherBarreAjout.

	function rendreFiche(etat, mode) { // Génère le HTML de la fiche d'édition commune.
		const m = trouverMission(etat, etat.selection); // Cherche la mission sélectionnée.
		if (!m) { // Si aucune mission n'est sélectionnée.
			return '<div class="rh-fiche"><p>Choisis une mission pour voir et modifier sa fiche.</p></div>'; // Message d'attente.
		} // Fin si vide.
		const info = SORTES[m.type] || SORTES.principale; // Info visuelle de la sorte.
		const apresCle = (m.apres && m.apres.length) ? m.apres[0] : ""; // Clé de la mission précédente.
		const boutonsSortes = ["principale", "secondaire", "annexe"].map(function (c) { // Trois gros boutons pour changer la sorte.
			const s = SORTES[c]; // Détails de la sorte.
			const actif = m.type === c ? " rh-actif" : ""; // Classe active si sélectionnée.
			return '<button type="button" class="rh-btn-sorte' + actif + '" data-sorte="' + c + '" style="color:' + s.couleur + '">' + iconeSorte(c, 18) + '<span>' + s.nom + '</span></button>'; // Bouton de sorte.
		}).join(""); // Fin boutons sortes.
		const optionsActes = etat.actes.map(function (a) { // Options des actes.
			return '<option value="' + echapper(a.cle) + '"' + (a.cle === m.acte ? ' selected' : '') + '>' + echapper(a.nom) + '</option>'; // Option d'acte.
		}).join(""); // Fin options actes.
		const optionsLieux = '<option value="">Non précisé</option>' + etat.lieux.map(function (l) { // Options des lieux.
			return '<option value="' + echapper(l.cle) + '"' + (l.cle === m.lieu ? ' selected' : '') + '>' + echapper(l.nom) + '</option>'; // Option de lieu.
		}).join(""); // Fin options lieux.
		const blocChoix = (m.choix || []).map(function (ch, idx) { // Blocs pour chaque choix de la mission.
			return '<div class="rh-choix-carte" data-idx="' + idx + '">' + // Carte du choix.
				'<div style="display:flex;justify-content:space-between;align-items:center;gap:8px">' + // En-tête du choix.
				'<strong>Choix ' + (idx + 1) + '</strong>' + // Numéro du choix.
				'<button type="button" class="at-btn at-btn-danger rh-retirer-choix" data-idx="' + idx + '">Retirer ce choix</button>' + // Bouton retirer ce choix.
				'</div>' + // Fin en-tête.
				'<div class="rh-champ-bloc"><label class="rh-label">Nom du choix</label><input type="text" class="at-champ rh-input-15 rh-choix-nom" data-idx="' + idx + '" value="' + echapper(ch.nom) + '"></div>' + // Champ nom du choix.
				'<div class="rh-champ-bloc"><label class="rh-label">Suite et conséquence</label><textarea class="at-zone rh-input-15 rh-choix-suite" data-idx="' + idx + '">' + echapper(ch.suite) + '</textarea></div>' + // Champ suite.
				'</div>'; // Fin carte choix.
		}).join(""); // Fin liste des choix.
		const zoneRetrait = etat.confirmRetrait === m.cle // Vérifie si le 1er clic de retrait a été fait.
			? '<button type="button" class="at-btn at-btn-danger rh-confirmer-retrait">Confirmer le retrait</button><button type="button" class="at-btn rh-annuler-retrait">Annuler le retrait</button>' // Deux boutons de confirmation.
			: '<button type="button" class="at-btn at-btn-danger rh-demander-retrait">Retirer cette mission</button>'; // Premier bouton retirer.
		const btnRetourFrise = mode === "B" // Bouton pour remonter à la frise dans la proposition B.
			? '<button type="button" class="at-btn rh-btn-retour-frise">↑ Revenir à la frise</button>' // Bouton retour frise.
			: ""; // Pas de bouton dans A et C.
		const noteUnChoix = (m.choix && m.choix.length === 1) // Aide si un seul choix est saisi.
			? '<div class="rh-note-choix">Ajoute un 2e choix pour diviser la route</div>' // Message d'aide.
			: ""; // Vide sinon.
		return '<div class="rh-fiche">' + // Conteneur de la fiche.
			'<div class="rh-fiche-tete">' + // En-tête avec icône et sorte.
			'<div style="display:flex;align-items:center;gap:8px;font-weight:700;font-size:17px">' + iconeSorte(m.type, 22) + '<span style="color:' + info.couleur + '">' + info.nom + '</span></div>' + // Pastille sorte.
			'<div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap">' + btnRetourFrise + '<span class="at-doux" style="font-size:15px">Ordre ' + (m.ordre || 1) + '</span></div>' + // Retour frise + ordre.
			'</div>' + // Fin en-tête.
			'<div class="rh-champ-bloc"><label class="rh-label">Titre</label><input type="text" class="at-champ rh-input-15 rh-champ-titre" value="' + echapper(m.titre) + '"></div>' + // Champ titre.
			'<div class="rh-champ-bloc"><span class="rh-label">Sorte</span><div class="rh-sortes-btns">' + boutonsSortes + '</div></div>' + // Trois boutons de sorte.
			'<div class="rh-deplacer-bloc">' + // Bloc Déplacer.
			'<span class="rh-label">Déplacer cette mission</span>' + // Titre du bloc.
			'<div class="rh-deplacer-ligne">' + // Ligne de boutons.
			'<button type="button" class="at-btn rh-btn-monter">▲ Monter</button>' + // Bouton monter.
			'<button type="button" class="at-btn rh-btn-descendre">▼ Descendre</button>' + // Bouton descendre.
			'</div>' + // Fin ligne boutons.
			'<div class="rh-champ-bloc"><label class="rh-label">Se débloque après</label><select class="at-select rh-input-15 rh-select-apres">' + optionsMissions(etat, m.cle, apresCle) + '</select></div>' + // Liste des missions parentes.
			(etat.messageErreur ? '<div class="rh-erreur">' + echapper(etat.messageErreur) + '</div>' : '') + // Message simple en cas de boucle.
			'</div>' + // Fin bloc déplacer.
			'<div class="rh-grille-2">' + // Grille Acte et Lieu.
			'<div class="rh-champ-bloc"><label class="rh-label">Acte</label><select class="at-select rh-input-15 rh-select-acte">' + optionsActes + '</select></div>' + // Sélecteur acte.
			'<div class="rh-champ-bloc"><label class="rh-label">Lieu</label><select class="at-select rh-input-15 rh-select-lieu">' + optionsLieux + '</select></div>' + // Sélecteur lieu.
			'</div>' + // Fin grille 2.
			'<div class="rh-champ-bloc"><label class="rh-label">Résumé</label><textarea class="at-zone rh-input-15 rh-champ-resume">' + echapper(m.resume) + '</textarea></div>' + // Champ résumé.
			'<div class="rh-champ-bloc"><label class="rh-label">Déroulement</label><textarea class="at-zone rh-input-15 rh-champ-texte">' + echapper(m.texte) + '</textarea></div>' + // Champ déroulement.
			'<div class="rh-champ-bloc"><label class="rh-label">Ce qu\'on joue</label><textarea class="at-zone rh-input-15 rh-champ-jeu">' + echapper(m.jeu) + '</textarea></div>' + // Champ gameplay.
			'<div class="rh-grille-2">' + // Grille Personnages et Ennemis.
			'<div class="rh-champ-bloc"><label class="rh-label">Personnages (séparés par des virgules)</label><input type="text" class="at-champ rh-input-15 rh-champ-persos" value="' + echapper((m.personnages || []).join(", ")) + '"></div>' + // Champ personnages.
			'<div class="rh-champ-bloc"><label class="rh-label">Ennemis (séparés par des virgules)</label><input type="text" class="at-champ rh-input-15 rh-champ-ennemis" value="' + echapper((m.ennemis || []).join(", ")) + '"></div>' + // Champ ennemis.
			'</div>' + // Fin grille 2.
			'<div class="rh-champ-bloc"><label class="rh-label">Récompense</label><input type="text" class="at-champ rh-input-15 rh-champ-recompense" value="' + echapper(m.recompense) + '"></div>' + // Champ récompense.
			'<div class="rh-champ-bloc">' + // Section des choix.
			'<div style="display:flex;justify-content:space-between;align-items:center;gap:8px;flex-wrap:wrap">' + // En-tête des choix.
			'<span class="rh-label">Choix et leurs suites</span>' + // Titre section choix.
			'<button type="button" class="at-btn at-btn-or rh-ajouter-choix">+ Ajouter un choix</button>' + // Bouton ajouter un choix.
			'</div>' + // Fin en-tête choix.
			noteUnChoix + // Message si un seul choix.
			blocChoix + // Cartes des choix existants.
			'</div>' + // Fin section choix.
			'<div class="rh-retrait-zone">' + zoneRetrait + '</div>' + // Zone du retrait sécurisé en 2 clics.
			'</div>'; // Fin fiche.
	} // Fin rendreFiche.

	function attacherFiche(zoneFiche, etat, redessinerTout, redessinerSansFiche, surRetourFrise) { // Branche tous les événements de la fiche.
		const m = trouverMission(etat, etat.selection); // Mission en cours d'édition.
		if (!m) return; // Sort si aucune mission.
		function texteVersListe(val) { // Transforme un texte séparé par des virgules en tableau propre.
			return val.split(",").map(function (s) { return s.trim(); }).filter(function (s) { return s.length > 0; }); // Nettoie les éléments vides.
		} // Fin texteVersListe.
		const champTitre = zoneFiche.querySelector(".rh-champ-titre"); // Champ titre.
		if (champTitre) champTitre.addEventListener("input", function () { m.titre = this.value; redessinerSansFiche(); }); // Met à jour sans perdre le focus.
		const champResume = zoneFiche.querySelector(".rh-champ-resume"); // Champ résumé.
		if (champResume) champResume.addEventListener("input", function () { m.resume = this.value; redessinerSansFiche(); }); // Met à jour le résumé.
		const champTexte = zoneFiche.querySelector(".rh-champ-texte"); // Champ déroulement.
		if (champTexte) champTexte.addEventListener("input", function () { m.texte = this.value; redessinerSansFiche(); }); // Met à jour le déroulement.
		const champJeu = zoneFiche.querySelector(".rh-champ-jeu"); // Champ ce qu'on joue.
		if (champJeu) champJeu.addEventListener("input", function () { m.jeu = this.value; redessinerSansFiche(); }); // Met à jour le jeu.
		const champPersos = zoneFiche.querySelector(".rh-champ-persos"); // Champ personnages.
		if (champPersos) champPersos.addEventListener("input", function () { m.personnages = texteVersListe(this.value); redessinerSansFiche(); }); // Met à jour les personnages.
		const champEnnemis = zoneFiche.querySelector(".rh-champ-ennemis"); // Champ ennemis.
		if (champEnnemis) champEnnemis.addEventListener("input", function () { m.ennemis = texteVersListe(this.value); redessinerSansFiche(); }); // Met à jour les ennemis.
		const champRec = zoneFiche.querySelector(".rh-champ-recompense"); // Champ récompense.
		if (champRec) champRec.addEventListener("input", function () { m.recompense = this.value; redessinerSansFiche(); }); // Met à jour la récompense.
		const btnRetour = zoneFiche.querySelector(".rh-btn-retour-frise"); // Bouton Revenir à la frise (B).
		if (btnRetour && surRetourFrise) btnRetour.addEventListener("click", surRetourFrise); // Remonte doucement vers la frise.
		zoneFiche.querySelectorAll(".rh-btn-sorte").forEach(function (btn) { // Boutons de sorte.
			btn.addEventListener("click", function () { // Au clic.
				m.type = this.dataset.sorte; // Change la sorte.
				refaireChainePrincipales(etat); // Met à jour la chaîne des principales.
				redessinerTout(); // Met à jour dessin, fiche et pied.
			}); // Fin listener.
		}); // Fin boutons sorte.
		const btnMonter = zoneFiche.querySelector(".rh-btn-monter"); // Bouton Monter.
		if (btnMonter) btnMonter.addEventListener("click", function () { deplacerOrdre(etat, m.cle, -1); redessinerTout(); }); // Monte la mission.
		const btnDescendre = zoneFiche.querySelector(".rh-btn-descendre"); // Bouton Descendre.
		if (btnDescendre) btnDescendre.addEventListener("click", function () { deplacerOrdre(etat, m.cle, 1); redessinerTout(); }); // Descend la mission.
		const selApres = zoneFiche.querySelector(".rh-select-apres"); // Liste déroulante Mettre après.
		if (selApres) selApres.addEventListener("change", function () { mettreApres(etat, m.cle, this.value); redessinerTout(); }); // Met à jour le prérequis.
		const selActe = zoneFiche.querySelector(".rh-select-acte"); // Liste déroulante Acte.
		if (selActe) selActe.addEventListener("change", function () { // Change l'acte de la mission.
			const ancienActe = m.acte; // Sauvegarde l'ancien acte.
			m.acte = this.value; // Applique le nouvel acte.
			m.ordre = 999999; // Place en fin du nouvel acte.
			renumeroterActe(etat, ancienActe); // Réordonne l'ancien acte.
			renumeroterActe(etat, m.acte); // Réordonne le nouvel acte.
			etat.actesOuverts[m.acte] = true; // Ouvre le nouvel acte.
			etat.deplaceesParUtilisateur[m.cle] = true; // Enregistre le déplacement par Issouf.
			if (m.type === "principale") refaireChainePrincipales(etat); // Refait la chaîne des principales.
			redessinerTout(); // Redessine toute la maquette.
		}); // Fin changement d'acte.
		const selLieu = zoneFiche.querySelector(".rh-select-lieu"); // Liste déroulante Lieu.
		if (selLieu) selLieu.addEventListener("change", function () { m.lieu = this.value; redessinerTout(); }); // Change le lieu.
		const btnAjChoix = zoneFiche.querySelector(".rh-ajouter-choix"); // Bouton Ajouter un choix.
		if (btnAjChoix) btnAjChoix.addEventListener("click", function () { // Au clic.
			if (!Array.isArray(m.choix)) m.choix = []; // Initialise le tableau si besoin.
			m.choix.push({ nom: "Choix " + (m.choix.length + 1), suite: "" }); // Ajoute un nouveau choix.
			redessinerTout(); // Redessine (divise aussitôt la route dans A).
		}); // Fin ajout choix.
		zoneFiche.querySelectorAll(".rh-retirer-choix").forEach(function (btn) { // Boutons retirer un choix.
			btn.addEventListener("click", function () { // Au clic.
				m.choix.splice(Number(this.dataset.idx), 1); // Supprime ce choix.
				redessinerTout(); // Redessine.
			}); // Fin listener.
		}); // Fin retrait choix.
		zoneFiche.querySelectorAll(".rh-choix-nom").forEach(function (inp) { // Champs nom de choix.
			inp.addEventListener("input", function () { m.choix[Number(this.dataset.idx)].nom = this.value; redessinerSansFiche(); }); // Met à jour le nom du choix.
		}); // Fin noms choix.
		zoneFiche.querySelectorAll(".rh-choix-suite").forEach(function (inp) { // Champs suite de choix.
			inp.addEventListener("input", function () { m.choix[Number(this.dataset.idx)].suite = this.value; redessinerSansFiche(); }); // Met à jour la suite.
		}); // Fin suites choix.
		const btnDemRetrait = zoneFiche.querySelector(".rh-demander-retrait"); // 1er bouton Retirer.
		if (btnDemRetrait) btnDemRetrait.addEventListener("click", function () { etat.confirmRetrait = m.cle; redessinerTout(); }); // Demande confirmation au 2e clic.
		const btnAnnRetrait = zoneFiche.querySelector(".rh-annuler-retrait"); // Bouton Annuler le retrait.
		if (btnAnnRetrait) btnAnnRetrait.addEventListener("click", function () { etat.confirmRetrait = null; redessinerTout(); }); // Annule le retrait.
		const btnConfRetrait = zoneFiche.querySelector(".rh-confirmer-retrait"); // 2e bouton Confirmer le retrait.
		if (btnConfRetrait) btnConfRetrait.addEventListener("click", function () { retirerMission(etat, m.cle); redessinerTout(); }); // Retire la mission.
	} // Fin attacherFiche.

	function rendrePied(etat) { // Construit le pied commun avec compteur, liste et boutons.
		const changements = calculerChangements(etat); // Calcule les phrases simples.
		const nb = changements.length; // Nombre de changements.
		const texteNb = nb === 0 ? "Aucun changement" : (nb === 1 ? "1 changement" : nb + " changements"); // Libellé grammatical.
		const listeHtml = nb ? '<ul class="rh-liste-changements">' + changements.map(function (c) { return '<li>' + echapper(c) + '</li>'; }).join("") + '</ul>' : '<div class="at-doux">Modifie une fiche, déplace ou ajoute une mission pour voir les changements ici.</div>'; // Liste ou aide.
		const encadreEnvoi = etat.messageEnvoi // Encadré affiché après clic sur Envoyer.
			? '<div class="rh-envoi-ok"><strong>Essai :</strong> ' + (nb ? texteNb + ' prêt(s) à être envoyé(s).' : 'aucun changement à envoyer.') + '</div>' // Texte maquette sans doublon.
			: ""; // Caché sinon.
		return '<div class="rh-pied">' + // Conteneur du pied.
			'<div class="rh-pied-haut">' + // Ligne supérieure.
			'<strong style="font-size:16px">' + texteNb + '</strong>' + // Compteur.
			'<div style="display:flex;gap:8px;flex-wrap:wrap">' + // Groupe des 2 boutons.
			'<button type="button" class="at-btn at-btn-or rh-btn-envoyer">Envoyer mes changements</button>' + // Bouton envoyer maquette.
			'<button type="button" class="at-btn rh-btn-tout-annuler">Tout annuler</button>' + // Bouton tout annuler.
			'</div></div>' + // Fin ligne supérieure.
			listeHtml + encadreEnvoi + // Liste et encadré éventuel.
			'</div>'; // Fin pied.
	} // Fin rendrePied.

	function attacherPied(zonePied, etat, reinitialiser, redessinerPied) { // Branche les boutons du pied commun.
		const btnEnvoyer = zonePied.querySelector(".rh-btn-envoyer"); // Bouton Envoyer.
		if (btnEnvoyer) btnEnvoyer.addEventListener("click", function () { etat.messageEnvoi = true; redessinerPied(); }); // Affiche l'encadré maquette.
		const btnAnnuler = zonePied.querySelector(".rh-btn-tout-annuler"); // Bouton Tout annuler.
		if (btnAnnuler) btnAnnuler.addEventListener("click", function () { reinitialiser(); }); // Remet cette maquette à zéro.
	} // Fin attacherPied.

	function dessinerSvgActe(etat, acte, missionsActe) { // Dessine le plan de métro vertical SVG d'un acte (Proposition A).
		const principales = missionsActe.filter(function (m) { return m.type === "principale"; }); // Scènes de la route dorée.
		const secondaires = missionsActe.filter(function (m) { return m.type === "secondaire"; }); // Missions secondaires (droite).
		const annexes = missionsActe.filter(function (m) { return m.type === "annexe"; }); // Annexes (gauche).
		const estPrincipaleDansActe = {}; // Index rapide des principales de cet acte.
		principales.forEach(function (p) { estPrincipaleDansActe[p.cle] = p; }); // Remplit l'index.
		const secParParent = {}; // Secondaires rattachées à une principale de l'acte.
		const secOrphelines = []; // Secondaires dont le parent est ailleurs ou vide.
		secondaires.forEach(function (s) { // Classe chaque secondaire.
			const p = s.apres && s.apres.length ? s.apres[0] : ""; // Parent direct.
			if (estPrincipaleDansActe[p]) { // Si le parent est dans cet acte.
				if (!secParParent[p]) secParParent[p] = []; // Initialise le tableau.
				secParParent[p].push(s); // Rattache à la scène principale.
			} else { // Sinon parent hors acte ou vide.
				secOrphelines.push(s); // Met dans la liste d'entrée de l'acte.
			} // Fin classement secondaire.
		}); // Fin boucle secondaires.
		const annParParent = {}; // Annexes rattachées à une principale de l'acte.
		const annOrphelines = []; // Annexes dont le parent est ailleurs ou vide.
		annexes.forEach(function (a) { // Classe chaque annexe.
			const p = a.apres && a.apres.length ? a.apres[0] : ""; // Parent direct.
			if (estPrincipaleDansActe[p]) { // Si parent dans l'acte.
				if (!annParParent[p]) annParParent[p] = []; // Initialise le tableau.
				annParParent[p].push(a); // Rattache à la scène principale.
			} else { // Sinon.
				annOrphelines.push(a); // Met dans la liste d'entrée de l'acte.
			} // Fin classement annexe.
		}); // Fin boucle annexes.
		const H_BOITE = 62; // Hauteur maximale d'une boîte mission.
		const ECART_Y = 16; // Espace vertical minimal entre deux boîtes.
		const xMid = 260; // Axe central de la route dorée (largeur 520).
		const yTrait = 18; // Hauteur du petit trait doré en haut de l'acte.
		let y = 44; // Position verticale courante sous le trait d'entrée.
		let formes = ""; // Couche des lignes et courbes SVG.
		let noeuds = ""; // Couche des boîtes cliquables par-dessus.
		const txtEntree = indexActe(etat, acte.cle) === 0 ? "début de l'histoire" : "suite de l'acte d'avant"; // Libellé du haut.
		formes += '<line x1="230" y1="' + yTrait + '" x2="290" y2="' + yTrait + '" stroke="#f0b84d" stroke-width="4" stroke-linecap="round"/>'; // Petit trait doré d'entrée.
		noeuds += '<text x="298" y="' + (yTrait + 4) + '" class="rh-svg-trait-txt">' + echapper(txtEntree) + '</text>'; // Texte à droite du trait.
		function dessinerBoite(x, yBoite, w, h, bord, mission, titreAffiche, extraBas) { // Dessine une boîte opaque cliquable.
			const sel = etat.selection === mission.cle; // Vérifie si cette mission est sélectionnée.
			const stroke = sel ? "#ffffff" : bord; // Contour blanc si sélectionnée.
			const sw = sel ? 3 : 2; // Épaisseur du contour.
			const sous = extraBas ? '<text x="' + (x + w / 2) + '" y="' + (yBoite + h + 15) + '" text-anchor="middle" class="rh-svg-sous-txt">' + echapper(extraBas) + '</text>' : ""; // Libellé éventuel dessous.
			noeuds += '<g class="rh-station" data-cle="' + echapper(mission.cle) + '">' + // Groupe cliquable.
				'<rect x="' + x + '" y="' + yBoite + '" width="' + w + '" height="' + h + '" rx="8" fill="#2b2520" stroke="' + stroke + '" stroke-width="' + sw + '"/>' + // Boîte opaque.
				'<foreignObject x="' + x + '" y="' + yBoite + '" width="' + w + '" height="' + h + '">' + // Conteneur HTML pour retour à la ligne.
				'<div xmlns="http://www.w3.org/1999/xhtml" class="rh-svg-boite-txt">' + // Texte 14px sur 2-3 lignes.
				'<span class="rh-svg-ico">' + iconeSorte(mission.type, 14) + '</span>' + // Icône de sorte dans la boîte.
				'<span>' + echapper(titreAffiche) + '</span>' + // Titre entier.
				'</div></foreignObject>' + // Fin foreignObject.
				sous + // Texte éventuel sous la boîte.
				'</g>'; // Fin groupe cliquable.
		} // Fin dessinerBoite.
		function texteSousSecondaire(m) { // Renvoie le libellé si la secondaire a au moins 2 choix.
			return (m && Array.isArray(m.choix) && m.choix.length >= 2) ? ("se divise en " + m.choix.length) : ""; // Libellé court.
		} // Fin texteSousSecondaire.
		const nbOrphelines = Math.max(secOrphelines.length, annOrphelines.length); // Nombre de rangées sans parent dans l'acte.
		if (nbOrphelines > 0) { // Affiche les missions rattachées à l'acte précédent ou sans parent.
			for (let k = 0; k < nbOrphelines; k++) { // Parcourt chaque rangée d'entrée.
				const cyLat = y + H_BOITE / 2; // Milieu vertical de la boîte latérale.
				let sousSec = 0; // Espace supplémentaire sous une secondaire à choix.
				if (annOrphelines[k]) { // Annexe en haut à gauche.
					formes += '<path d="M ' + xMid + ' ' + yTrait + ' C ' + xMid + ' ' + cyLat + ', 164 ' + cyLat + ', 148 ' + cyLat + '" fill="none" stroke="#6dd472" stroke-width="2.5" stroke-dasharray="4 4"/>'; // Pointillé partant du trait doré.
					dessinerBoite(0, y, 148, H_BOITE, "#6dd472", annOrphelines[k], annOrphelines[k].titre, ""); // Boîte annexe à gauche.
				} // Fin annexe orpheline.
				if (secOrphelines[k]) { // Secondaire en haut à droite.
					const extra = texteSousSecondaire(secOrphelines[k]); // Texte si secondaire à choix.
					if (extra) sousSec = 18; // Réserve la place pour le texte dessous.
					formes += '<path d="M ' + xMid + ' ' + yTrait + ' C ' + xMid + ' ' + cyLat + ', 356 ' + cyLat + ', 372 ' + cyLat + '" fill="none" stroke="#60a5fa" stroke-width="2.5" stroke-dasharray="4 4"/>'; // Pointillé partant du trait doré.
					dessinerBoite(372, y, 148, H_BOITE, "#60a5fa", secOrphelines[k], secOrphelines[k].titre, extra); // Boîte secondaire à droite.
				} // Fin secondaire orpheline.
				y += H_BOITE + ECART_Y + sousSec; // Avance sous la rangée sans jamais toucher.
			} // Fin boucle orphelines.
			y += 8; // Petite marge avant la première scène principale.
		} // Fin cas orphelines.
		let precedentBasY = yTrait; // Relie la 1re scène au trait doré d'entrée.
		let precedentEtaitDivise = false; // Indique si la précédente avait des branches.
		let branchesX = []; // Positions X des branches à rejoindre.
		principales.forEach(function (p) { // Parcourt chaque scène principale de la route dorée.
			if (precedentEtaitDivise) { // Rejoint les branches côte à côte vers la scène suivante.
				branchesX.forEach(function (bx) { // Pour chaque branche.
					formes += '<path d="M ' + bx + ' ' + precedentBasY + ' C ' + bx + ' ' + (y - 14) + ', ' + xMid + ' ' + (y - 14) + ', ' + xMid + ' ' + y + '" fill="none" stroke="#f0b84d" stroke-width="4"/>'; // Courbe dorée de jonction.
				}); // Fin jonction.
			} else { // Ligne dorée droite classique depuis le trait ou la scène d'avant.
				formes += '<line x1="' + xMid + '" y1="' + precedentBasY + '" x2="' + xMid + '" y2="' + y + '" stroke="#f0b84d" stroke-width="5"/>'; // Ligne dorée verticale.
			} // Fin liaison.
			const yStation = y; // Haut de la boîte principale.
			dessinerBoite(172, yStation, 176, H_BOITE, "#f0b84d", p, p.titre, ""); // Boîte principale centrée sur la route.
			const secs = secParParent[p.cle] || []; // Secondaires débloquées ici.
			const anns = annParParent[p.cle] || []; // Annexes débloquées ici.
			const nbEnfants = Math.max(secs.length, anns.length); // Nombre de rangées latérales à placer.
			let basZone = yStation + H_BOITE; // Bas le plus profond atteint par la scène ou ses latérales.
			let yLat = yStation; // Position Y de la rangée latérale courante.
			for (let i = 0; i < nbEnfants; i++) { // Place les latérales AVANT toute division.
				const cyP = yStation + H_BOITE / 2; // Milieu vertical de la boîte principale.
				const cyLat = yLat + H_BOITE / 2; // Milieu vertical de la boîte latérale.
				let sousSec = 0; // Marge si secondaire à choix.
				if (anns[i]) { // Annexe à gauche (x 0 à 148).
					formes += '<path d="M 172 ' + cyP + ' C 158 ' + cyP + ', 162 ' + cyLat + ', 148 ' + cyLat + '" fill="none" stroke="#6dd472" stroke-width="3"/>'; // Branche bord à bord.
					dessinerBoite(0, yLat, 148, H_BOITE, "#6dd472", anns[i], anns[i].titre, ""); // Boîte annexe.
				} // Fin annexe.
				if (secs[i]) { // Secondaire à droite (x 372 à 520).
					const extra = texteSousSecondaire(secs[i]); // Texte si secondaire à choix.
					if (extra) sousSec = 18; // Espace réservé sous la boîte.
					formes += '<path d="M 348 ' + cyP + ' C 362 ' + cyP + ', 358 ' + cyLat + ', 372 ' + cyLat + '" fill="none" stroke="#60a5fa" stroke-width="3"/>'; // Branche bord à bord.
					dessinerBoite(372, yLat, 148, H_BOITE, "#60a5fa", secs[i], secs[i].titre, extra); // Boîte secondaire.
				} // Fin secondaire.
				basZone = Math.max(basZone, yLat + H_BOITE + sousSec); // Met à jour le bas occupé.
				yLat += H_BOITE + ECART_Y + sousSec; // Avance à la rangée suivante sans collision.
			} // Fin boucle enfants.
			const aDivision = Array.isArray(p.choix) && p.choix.length >= 2; // Division uniquement à partir de 2 choix.
			if (aDivision) { // Dessine les boîtes de choix côte à côte sous les latérales.
				const n = p.choix.length; // Nombre de choix.
				const ySplit = basZone + 12; // Point où la route dorée se sépare.
				const yDiv = ySplit + 26; // Haut des boîtes de choix.
				formes += '<line x1="' + xMid + '" y1="' + (yStation + H_BOITE) + '" x2="' + xMid + '" y2="' + ySplit + '" stroke="#f0b84d" stroke-width="5"/>'; // Tronc doré avant la séparation.
				const boitesChoix = []; // Géométrie de chaque boîte de choix.
				if (n === 2) { // Deux choix : x 90 à 250 et 270 à 430.
					boitesChoix.push({ x: 90, w: 160 }); // Branche gauche.
					boitesChoix.push({ x: 270, w: 160 }); // Branche droite.
				} else { // Plus de 2 choix : autant de branches plus étroites.
					const gap = 12; // Écart horizontal entre les boîtes.
					const w = Math.floor((500 - (n - 1) * gap) / n); // Largeur adaptée.
					const x0 = Math.round((520 - (n * w + (n - 1) * gap)) / 2); // Décalage pour centrer.
					for (let k = 0; k < n; k++) boitesChoix.push({ x: x0 + k * (w + gap), w: w }); // Enregistre chaque boîte.
				} // Fin calcul géométrie choix.
				branchesX = []; // Réinitialise les centres des branches.
				p.choix.forEach(function (ch, idx) { // Dessine chaque branche et sa boîte.
					const b = boitesChoix[idx]; // Dimensions de cette branche.
					const cx = b.x + b.w / 2; // Centre X de la boîte.
					formes += '<path d="M ' + xMid + ' ' + ySplit + ' C ' + xMid + ' ' + (ySplit + 14) + ', ' + cx + ' ' + (yDiv - 14) + ', ' + cx + ' ' + yDiv + '" fill="none" stroke="#f0b84d" stroke-width="4"/>'; // Vraie branche dorée.
					dessinerBoite(b.x, yDiv, b.w, H_BOITE, "#f0b84d", p, ch.nom || ("Choix " + (idx + 1)), ""); // Boîte de choix avec nom entier.
					branchesX.push(cx); // Mémorise le centre pour la jonction suivante.
				}); // Fin boucle choix.
				precedentBasY = yDiv + H_BOITE; // Bas des boîtes de choix.
				precedentEtaitDivise = true; // Active la jonction au tour suivant.
				y = yDiv + H_BOITE + 28; // Espace avant la scène suivante.
			} else { // Route normale non divisée.
				precedentBasY = yStation + H_BOITE; // Bas de la boîte principale.
				precedentEtaitDivise = false; // Pas de jonction multiple.
				branchesX = []; // Vide.
				y = basZone + 24; // Scène suivante placée sous la dernière boîte latérale.
			} // Fin cas choix.
		}); // Fin boucle principales.
		if (precedentEtaitDivise && precedentBasY !== null) { // Si la dernière scène de l'acte est divisée, referme proprement.
			const yFin = precedentBasY + 28; // Point de jonction final.
			branchesX.forEach(function (bx) { // Rejoint toutes les branches.
				formes += '<path d="M ' + bx + ' ' + precedentBasY + ' C ' + bx + ' ' + (yFin - 10) + ', ' + xMid + ' ' + (yFin - 10) + ', ' + xMid + ' ' + yFin + '" fill="none" stroke="#f0b84d" stroke-width="4"/>'; // Courbe de fin.
			}); // Fin boucle branches.
			y = Math.max(y, yFin + 20); // Ajuste la hauteur totale.
		} // Fin fermeture dernière division.
		const hauteur = Math.max(110, y); // Hauteur minimale propre.
		return '<svg class="rh-svg" viewBox="-3 0 526 ' + hauteur + '" role="img" aria-label="Route de ' + echapper(acte.nom) + '">' + formes + noeuds + '</svg>'; // Renvoie le SVG complet avec marge de 3 de chaque côté.
	} // Fin dessinerSvgActe.

	function rendreBarreActes(etat) { // Bouton Tout ouvrir / Tout fermer pour A et C.
		const tousOuverts = etat.actes.every(function (a) { return !!etat.actesOuverts[a.cle]; }); // Vrai si tous sont ouverts.
		return '<div class="rh-barre-actes"><button type="button" class="at-btn rh-btn-tout-actes">' + (tousOuverts ? "Tout fermer" : "Tout ouvrir") + '</button></div>'; // Bouton bascule.
	} // Fin rendreBarreActes.

	function rendreVueA(etat) { // Construit la colonne gauche de la proposition A (plan de métro SVG par acte).
		const tries = missionsTriees(etat); // Missions triées.
		return rendreBarreActes(etat) + etat.actes.map(function (acte) { // Un panneau repliable par acte.
			const missionsActe = tries.filter(function (m) { return m.acte === acte.cle; }); // Missions de cet acte.
			const ouvert = !!etat.actesOuverts[acte.cle]; // État ouvert/replié.
			return '<div class="rh-acte-boite">' + // Boîte d'acte.
				'<button type="button" class="rh-acte-btn" data-acte="' + echapper(acte.cle) + '">' + // Bouton d'en-tête.
				'<span>' + (ouvert ? '▼ ' : '▶ ') + echapper(acte.nom) + '</span>' + // Flèche et titre.
				'<span class="at-doux" style="font-size:15px">' + missionsActe.length + '</span>' + // Compteur de missions.
				'</button>' + // Fin bouton acte.
				(ouvert ? '<div class="rh-acte-corps">' + (missionsActe.length ? dessinerSvgActe(etat, acte, missionsActe) : '<div class="at-doux">Aucune mission dans cet acte.</div>') + '</div>' : '') + // SVG si ouvert.
				'</div>'; // Fin boîte d'acte.
		}).join(""); // Assemble tous les actes.
	} // Fin rendreVueA.

	function rendreVueB(etat) { // Construit la frise horizontale « Trois rangées » en vraie grille alignée (Proposition B).
		const tries = missionsTriees(etat); // Missions triées.
		const entetes = etat.actes.map(function (acte) { // Rangée 1 : titres des actes.
			return '<div class="rh-col-titre">' + echapper(acte.nom) + '</div>'; // Cellule titre d'acte.
		}).join(""); // Fin entêtes.
		const rangeesHtml = ["principale", "secondaire", "annexe"].map(function (sorte) { // Rangées 2, 3, 4 : une par sorte.
			const info = SORTES[sorte]; // Info couleur/forme.
			return etat.actes.map(function (acte) { // Une cellule par acte sur cette rangée.
				const liste = tries.filter(function (m) { return m.acte === acte.cle && m.type === sorte; }); // Missions de cette sorte.
				const cartes = liste.length ? liste.map(function (m) { // Cartes cliquables.
					const sel = etat.selection === m.cle ? " rh-sel" : ""; // Surbrillance si sélectionnée.
					const badgeChoix = (m.choix && m.choix.length) ? '<div class="at-doux" style="font-size:15px;color:#ffd27a">⑂ ' + m.choix.length + ' choix</div>' : ""; // Badge si choix.
					return '<button type="button" class="rh-carte' + sel + '" data-cle="' + echapper(m.cle) + '">' + // Carte cliquable.
						'<div style="font-weight:700">' + echapper(m.titre) + '</div>' + // Titre de la mission.
						'<div class="at-doux" style="font-size:15px">' + echapper(nomLieu(etat, m.lieu)) + '</div>' + // Lieu lisible.
						badgeChoix + // Badge éventuel.
						'</button>'; // Fin carte.
				}).join("") : '<div class="at-doux" style="font-size:15px">Aucune</div>'; // Si rangée vide.
				return '<div class="rh-rangee">' + // Cellule de rangée.
					'<div class="rh-rangee-titre" style="color:' + info.couleur + '">' + iconeSorte(sorte, 16) + '<span>' + info.nom + 's (' + liste.length + ')</span></div>' + // Titre de rangée.
					cartes + // Cartes empilées.
					'</div>'; // Fin cellule.
			}).join(""); // Fin colonnes de cette rangée.
		}).join(""); // Fin des 3 rangées.
		return '<div class="rh-frise-grille" style="grid-template-columns: repeat(' + etat.actes.length + ', minmax(260px, 1fr))">' + entetes + rangeesHtml + '</div>'; // Grille alignée.
	} // Fin rendreVueB.

	function rendreVueC(etat) { // Construit la colonne gauche « Le plan du livre » avec filtres (Proposition C).
		const tries = missionsTriees(etat); // Missions triées.
		const btnsFiltre = [ // Boutons de filtre par sorte.
			{ cle: "toutes", label: "Toutes" }, // Option toutes.
			{ cle: "principale", label: "Principales" }, // Option principales.
			{ cle: "secondaire", label: "Secondaires" }, // Option secondaires.
			{ cle: "annexe", label: "Annexes" } // Option annexes.
		].map(function (f) { // Génère chaque bouton.
			const actif = etat.filtreSorte === f.cle ? " at-actif" : ""; // Classe active.
			return '<button type="button" class="at-btn' + actif + ' rh-c-filtre-sorte" data-sorte="' + f.cle + '">' + f.label + '</button>'; // Bouton de filtre.
		}).join(""); // Fin boutons filtres.
		const optsLieu = '<option value="tous"' + (etat.filtreLieu === "tous" ? ' selected' : '') + '>Tous les lieux</option>' + // Option tous les lieux.
			etat.lieux.map(function (l) { // Une option par lieu.
				return '<option value="' + echapper(l.cle) + '"' + (etat.filtreLieu === l.cle ? ' selected' : '') + '>' + echapper(l.nom) + '</option>'; // Option lieu.
			}).join(""); // Fin options lieu.
		function passeFiltre(m) { // Teste si une mission correspond aux filtres actifs.
			const okSorte = etat.filtreSorte === "toutes" || m.type === etat.filtreSorte; // Filtre de sorte.
			const okLieu = etat.filtreLieu === "tous" || m.lieu === etat.filtreLieu; // Filtre de lieu.
			return okSorte && okLieu; // Les deux doivent correspondre.
		} // Fin passeFiltre.
		const actesHtml = etat.actes.map(function (acte) { // Panneau repliable par acte.
			const missionsActe = tries.filter(function (m) { return m.acte === acte.cle; }); // Missions de cet acte.
			const principales = missionsActe.filter(function (m) { return m.type === "principale"; }); // Scènes principales de l'acte.
			const enfants = missionsActe.filter(function (m) { return m.type !== "principale"; }); // Secondaires et annexes.
			const estPrincipaleIci = {}; // Index des principales de l'acte.
			principales.forEach(function (p) { estPrincipaleIci[p.cle] = true; }); // Remplit l'index.
			let contenu = ""; // HTML interne de l'acte.
			principales.forEach(function (p) { // Affiche chaque scène principale puis ses enfants décalés.
				const sesEnfants = enfants.filter(function (e) { return e.apres && e.apres[0] === p.cle && passeFiltre(e); }); // Enfants filtrés.
				if (passeFiltre(p) || sesEnfants.length > 0) { // Affiche la scène si elle ou un enfant passe le filtre.
					const sel = etat.selection === p.cle ? " rh-sel" : ""; // Surbrillance.
					contenu += '<button type="button" class="rh-arbre-item' + sel + '" data-cle="' + echapper(p.cle) + '">' + iconeSorte(p.type, 18) + '<span>' + echapper(p.titre) + '</span></button>'; // Ligne principale.
					if (sesEnfants.length > 0) { // Sous-missions décalées dessous.
						contenu += '<div class="rh-arbre-decale">' + sesEnfants.map(function (e) { // Liste décalée.
							const selE = etat.selection === e.cle ? " rh-sel" : ""; // Surbrillance enfant.
							return '<button type="button" class="rh-arbre-item' + selE + '" data-cle="' + echapper(e.cle) + '">' + iconeSorte(e.type, 16) + '<span>' + echapper(e.titre) + '</span></button>'; // Ligne enfant.
						}).join("") + '</div>'; // Fin bloc décalé.
					} // Fin si enfants.
				} // Fin si visible.
			}); // Fin boucle principales.
			const orphelins = enfants.filter(function (e) { return !(e.apres && e.apres[0] && estPrincipaleIci[e.apres[0]]) && passeFiltre(e); }); // Secondaires/annexes sans parent dans cet acte.
			if (orphelins.length > 0) { // Les affiche en fin d'acte pour ne rien perdre.
				contenu += '<div class="rh-arbre-decale">' + orphelins.map(function (e) { // Liste décalée.
					const selE = etat.selection === e.cle ? " rh-sel" : ""; // Surbrillance.
					return '<button type="button" class="rh-arbre-item' + selE + '" data-cle="' + echapper(e.cle) + '">' + iconeSorte(e.type, 16) + '<span>' + echapper(e.titre) + '</span></button>'; // Ligne orpheline.
				}).join("") + '</div>'; // Fin bloc décalé.
			} // Fin si orphelins.
			const ouvert = !!etat.actesOuverts[acte.cle]; // État ouvert/replié.
			return '<div class="rh-acte-boite">' + // Panneau d'acte.
				'<button type="button" class="rh-acte-btn" data-acte="' + echapper(acte.cle) + '"><span>' + (ouvert ? '▼ ' : '▶ ') + echapper(acte.nom) + '</span><span class="at-doux" style="font-size:15px">' + missionsActe.length + '</span></button>' + // Bouton d'acte.
				(ouvert ? '<div class="rh-acte-corps">' + (contenu || '<div class="at-doux">Aucune mission avec ces filtres.</div>') + '</div>' : '') + // Contenu si ouvert.
				'</div>'; // Fin panneau d'acte.
		}).join(""); // Fin liste des actes.
		return '<div class="rh-filtres-c">' + // Panneau de filtres.
			'<div class="at-filtres">' + btnsFiltre + '</div>' + // Filtres par sorte.
			'<select class="at-select rh-input-15 rh-c-filtre-lieu">' + optsLieu + '</select>' + // Filtre par lieu.
			'</div>' + rendreBarreActes(etat) + actesHtml; // Renvoie filtres, bouton tout ouvrir/fermer et arbre.
	} // Fin rendreVueC.

	function monterMaquette(idConteneur, mode) { // Initialise et gère une maquette complète (A, B ou C).
		const conteneur = document.getElementById(idConteneur); // Trouve le cadre cible dans la page.
		if (!conteneur) return; // Sort si le cadre n'existe pas.
		let etat = creerEtat(mode); // Crée sa propre copie indépendante des données.
		conteneur.innerHTML = '<div class="at rh-boite">' + // Enveloppe principale atelier.
			rendreLegende() + // Légende commune en haut.
			'<div class="rh-zone-ajout"></div>' + // Zone du tiroir d'ajout.
			'<div class="rh-zone-corps"></div>' + // Zone du contenu principal.
			'<div class="rh-zone-pied"></div>' + // Zone du pied commun.
			'</div>'; // Fin enveloppe.
		const zoneAjout = conteneur.querySelector(".rh-zone-ajout"); // Référence zone ajout.
		const zoneCorps = conteneur.querySelector(".rh-zone-corps"); // Référence zone corps.
		const zonePied = conteneur.querySelector(".rh-zone-pied"); // Référence zone pied.

		function attacherNavigation(zoneVue) { // Branche les clics sur les actes et les missions.
			const btnTout = zoneVue.querySelector(".rh-btn-tout-actes"); // Bouton Tout ouvrir / Tout fermer.
			if (btnTout) { // Si présent (A et C).
				btnTout.addEventListener("click", function () { // Au clic.
					const tousOuverts = etat.actes.every(function (a) { return !!etat.actesOuverts[a.cle]; }); // État global.
					etat.actes.forEach(function (a) { etat.actesOuverts[a.cle] = !tousOuverts; }); // Ouvre ou ferme tout.
					dessinerTout(); // Redessine.
				}); // Fin listener.
			} // Fin si btnTout.
			zoneVue.querySelectorAll(".rh-acte-btn").forEach(function (btn) { // Clic sur un panneau d'acte.
				btn.addEventListener("click", function () { // Bascule ouvert/fermé.
					const cle = this.dataset.acte; // Clé de l'acte.
					etat.actesOuverts[cle] = !etat.actesOuverts[cle]; // Inverse l'état.
					dessinerTout(); // Redessine.
				}); // Fin listener.
			}); // Fin actes.
			zoneVue.querySelectorAll("[data-cle]").forEach(function (el) { // Clic sur une station, carte ou ligne.
				el.addEventListener("click", function () { // Sélectionne la mission.
					etat.selection = this.dataset.cle; // Enregistre la sélection.
					etat.confirmRetrait = null; // Annule un retrait en cours.
					etat.messageErreur = ""; // Efface une erreur éventuelle.
					dessinerTout(); // Redessine pour afficher sa fiche.
					if (mode === "B") { // Dans B, fait défiler doucement jusqu'à la fiche.
						const cibleFiche = zoneCorps.querySelector(".rh-panneau-fiche"); // Panneau de la fiche.
						if (cibleFiche && cibleFiche.scrollIntoView) cibleFiche.scrollIntoView({ behavior: "smooth", block: "start" }); // Défilement doux.
					} // Fin défilement B.
				}); // Fin listener.
			}); // Fin sélection mission.
			const btnsFiltre = zoneVue.querySelectorAll(".rh-c-filtre-sorte"); // Boutons de filtre (C).
			btnsFiltre.forEach(function (btn) { // Au clic sur un filtre de sorte.
				btn.addEventListener("click", function () { etat.filtreSorte = this.dataset.sorte; dessinerTout(); }); // Met à jour le filtre.
			}); // Fin filtres sorte.
			const selLieu = zoneVue.querySelector(".rh-c-filtre-lieu"); // Liste déroulante lieu (C).
			if (selLieu) selLieu.addEventListener("change", function () { etat.filtreLieu = this.value; dessinerTout(); }); // Met à jour le filtre lieu.
		} // Fin attacherNavigation.

		function dessinerAjout() { // Met à jour le tiroir d'ajout.
			zoneAjout.innerHTML = rendreBarreAjout(etat); // Injecte le HTML.
			attacherBarreAjout(zoneAjout, etat, dessinerTout); // Branche les clics.
		} // Fin dessinerAjout.

		function dessinerVueSeule(zoneVue) { // Met à jour uniquement la vue (A, B ou C) sans toucher à la fiche.
			if (mode === "A") zoneVue.innerHTML = rendreVueA(etat); // Dessin SVG A.
			else if (mode === "B") zoneVue.innerHTML = rendreVueB(etat); // Frise B.
			else zoneVue.innerHTML = rendreVueC(etat); // Plan C.
			attacherNavigation(zoneVue); // Rebranche les clics.
		} // Fin dessinerVueSeule.

		function dessinerPied() { // Met à jour uniquement le pied commun.
			zonePied.innerHTML = rendrePied(etat); // Injecte le HTML du pied.
			attacherPied(zonePied, etat, function () { // Callback Tout annuler.
				const actesOuverts = etat.actesOuverts; // Sauvegarde l'état d'ouverture des actes.
				const filtreSorte = etat.filtreSorte; // Sauvegarde le filtre de sorte de C.
				const filtreLieu = etat.filtreLieu; // Sauvegarde le filtre de lieu de C.
				etat = creerEtat(mode); // Recharge une copie neuve.
				etat.actesOuverts = actesOuverts; // Restaure l'état d'ouverture des actes.
				etat.filtreSorte = filtreSorte; // Restaure le filtre de sorte de C.
				etat.filtreLieu = filtreLieu; // Restaure le filtre de lieu de C.
				dessinerTout(); // Redessine toute la maquette.
			}, dessinerPied); // Fin attacherPied.
		} // Fin dessinerPied.

		function dessinerTout() { // Redessine toute la maquette proprement.
			dessinerAjout(); // Met à jour le haut.
			if (mode === "A" || mode === "C") { // Disposition 2 colonnes pour A et C.
				zoneCorps.innerHTML = '<div class="rh-split-ac"><div class="rh-panneau-gauche"></div><div class="rh-panneau-fiche"></div></div>'; // Structure 2 colonnes.
			} else { // Disposition empilée pour B (frise en haut, fiche en bas).
				zoneCorps.innerHTML = '<div style="display:flex;flex-direction:column;gap:14px"><div class="rh-panneau-gauche"></div><div class="rh-panneau-fiche"></div></div>'; // Structure empilée.
			} // Fin structure corps.
			const zoneVue = zoneCorps.querySelector(".rh-panneau-gauche"); // Zone de la vue.
			const zoneFiche = zoneCorps.querySelector(".rh-panneau-fiche"); // Zone de la fiche.
			dessinerVueSeule(zoneVue); // Dessine A, B ou C.
			zoneFiche.innerHTML = rendreFiche(etat, mode); // Dessine la fiche commune.
			attacherFiche(zoneFiche, etat, dessinerTout, function () { // Callback lors de la saisie au clavier.
				dessinerVueSeule(zoneVue); // Met à jour le dessin aussitôt sans perdre le focus.
				dessinerPied(); // Met à jour le compteur de changements.
			}, function () { // Callback Revenir à la frise (B).
				const cibleFrise = zoneCorps.querySelector(".rh-panneau-gauche"); // Zone de la frise.
				if (cibleFrise && cibleFrise.scrollIntoView) cibleFrise.scrollIntoView({ behavior: "smooth", block: "start" }); // Remonte doucement.
			}); // Fin attacherFiche.
			dessinerPied(); // Dessine le pied commun.
		} // Fin dessinerTout.

		dessinerTout(); // Premier affichage au chargement.
	} // Fin monterMaquette.

	function demarrer() { // Lance les 3 maquettes dans leurs cadres respectifs.
		monterMaquette("rh-a", "A"); // Monte la proposition A.
		monterMaquette("rh-b", "B"); // Monte la proposition B.
		monterMaquette("rh-c", "C"); // Monte la proposition C.
	} // Fin demarrer.

	if (document.readyState === "loading") { // Si le document est encore en cours de chargement.
		document.addEventListener("DOMContentLoaded", demarrer); // Attend que la page soit prête.
	} else { // Sinon la page est déjà chargée.
		demarrer(); // Démarre immédiatement.
	} // Fin détection chargement.
})(); // Fin de la fonction anonyme.
