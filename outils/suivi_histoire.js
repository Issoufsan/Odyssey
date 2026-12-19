/* Module « La route de l'histoire » (mode A : la route qui se divise) pour le site Odyssey. */
(function () { // Fonction anonyme pour ne pas polluer la page hôte.
	"use strict"; // Mode strict pour attraper les erreurs silencieuses.

	const CLE_BROUILLON = "odyssey-histoire-brouillon"; // Clé de sauvegarde du brouillon dans localStorage.

	const SORTES = { // Définition visuelle et simple des 3 sortes de missions.
		principale: { nom: "Principale", phrase: "l'histoire, obligatoire", couleur: "#f0b84d", fond: "rgba(240, 184, 77, 0.14)" }, // Principale : or, gros rond.
		secondaire: { nom: "Secondaire", phrase: "une vraie petite histoire, au choix", couleur: "#60a5fa", fond: "rgba(96, 165, 250, 0.14)" }, // Secondaire : bleu, losange.
		annexe: { nom: "Annexe", phrase: "un petit moment ou une petite mission facile", couleur: "#6dd472", fond: "rgba(109, 212, 114, 0.14)" } // Annexe : vert, petit point.
	}; // Fin des sortes.

	const OBJECTIFS_ACTES = { // Tableau des objectifs du chapitre 1 par acte.
		prologue: { principales: 8, secondairesMin: 0 }, // Prologue : 8 principales, sans secondaires.
		acte1: { principales: 5, secondairesMin: 3 }, // Acte I : 5 principales, au moins 3 secondaires.
		acte2: { principales: 5, secondairesMin: 3 }, // Acte II : 5 principales, au moins 3 secondaires.
		acte3: { principales: 5, secondairesMin: 3 }, // Acte III : 5 principales, au moins 3 secondaires.
		acte4: { principales: 5, secondairesMin: 3 } // Acte IV : 5 principales, au moins 3 secondaires.
	}; // Fin des objectifs par acte.

	const CHAMPS_TEXTE = ["titre", "type", "acte", "lieu", "resume", "texte", "jeu", "recompense"]; // Champs scalaires texte à comparer.
	const CHAMPS_LISTE = ["personnages", "ennemis", "apres", "choix"]; // Champs tableaux à comparer.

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

	function normaliserNom(txt) { // Normalise un nom pour le retrouver dans l'Atelier.
		return String(txt || "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").trim(); // Minuscules sans accents.
	} // Fin normaliserNom.

	function construireIndexAtelier(atelier) { // Liste les noms et clés des personnages de l'Atelier.
		const liste = []; // Tableau des entrées normalisées.
		const persos = (atelier && Array.isArray(atelier.personnages)) ? atelier.personnages : []; // Récupère les personnages.
		persos.forEach(function (p) { // Parcourt chaque personnage ou monstre.
			const nom = normaliserNom(p.nom); // Nom normalisé.
			const cle = normaliserNom(p.cle); // Clé normalisée.
			if (nom || cle) liste.push({ nom: nom, cle: cle }); // Enregistre l'entrée.
		}); // Fin boucle personnages.
		return liste; // Retourne l'index.
	} // Fin construireIndexAtelier.

	function existeDansAtelier(indexAtelier, nomSaisi) { // Vérifie si un nom existe dans l'Atelier.
		const cible = normaliserNom(nomSaisi); // Normalise le nom saisi.
		if (!cible) return false; // Ignore les noms vides.
		return indexAtelier.some(function (entree) { // Cherche une correspondance directe ou par prénom.
			if (entree.nom === cible || entree.cle === cible) return true; // Correspondance exacte.
			if (entree.nom && entree.nom.indexOf(cible + " ") === 0) return true; // Ex. Lysa -> Lysa Corvain.
			if (entree.nom && cible.length > entree.nom.length && cible.slice(cible.length - entree.nom.length - 1) === " " + entree.nom) return true; // Ex. Maître Aldren -> Aldren.
			return false; // Pas de correspondance.
		}); // Fin recherche.
	} // Fin existeDansAtelier.

	function lireBrouillon() { // Lit le brouillon sauvegardé dans localStorage sans planter.
		try { // Protège l'accès à localStorage.
			const brut = localStorage.getItem(CLE_BROUILLON); // Lit la chaîne enregistrée.
			if (!brut) return null; // Retourne null si aucun brouillon.
			const parse = JSON.parse(brut); // Analyse le JSON.
			return (parse && typeof parse === "object" && Array.isArray(parse.ops)) ? parse : null; // Vérifie la forme attendue.
		} catch (e) { // Si localStorage est bloqué ou corrompu.
			return null; // Ignore silencieusement.
		} // Fin try/catch.
	} // Fin lireBrouillon.

	function ecrireBrouillon(ops, deplacees) { // Enregistre ou efface le brouillon dans localStorage sans planter.
		try { // Protège l'accès à localStorage.
			if (!ops || ops.length === 0) { // S'il n'y a plus aucune modification.
				localStorage.removeItem(CLE_BROUILLON); // Supprime l'entrée du stockage.
			} else { // Sinon enregistre les opérations et les déplacements volontaires.
				localStorage.setItem(CLE_BROUILLON, JSON.stringify({ ops: ops, deplacees: deplacees || {} })); // Écrit le brouillon.
			} // Fin test vide.
		} catch (e) { // Ignore silencieusement si le navigateur refuse.
		} // Fin try/catch.
	} // Fin ecrireBrouillon.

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

	function compterActe(missions) { // Compte séparément les 5 catégories d'une liste de missions.
		const comptes = { principales: 0, secondaires: 0, petitesMissions: 0, details: 0, reves: 0 }; // Compteurs initialisés à zéro.
		missions.forEach(function (m) { // Parcourt chaque entrée de la liste.
			if (m.type === "principale") { // Cas d'une mission principale.
				comptes.principales += 1; // Incrémente les principales.
			} else if (m.type === "secondaire") { // Cas d'une mission secondaire.
				comptes.secondaires += 1; // Incrémente les secondaires.
			} else if (m.type === "annexe") { // Cas d'une annexe (petite mission, détail ou rêve).
				if (m.genre === "détail") { // Genre détail.
					comptes.details += 1; // Incrémente les détails.
				} else if (m.genre === "rêve") { // Genre rêve.
					comptes.reves += 1; // Incrémente les rêves.
				} else { // Genre mission (ou vide par défaut).
					comptes.petitesMissions += 1; // Incrémente les petites missions.
				} // Fin tri par genre.
			} // Fin tri par type.
		}); // Fin boucle missions.
		return comptes; // Renvoie les 5 compteurs.
	} // Fin compterActe.

	function classeCompteur(valeur, objectif) { // Choisit la classe couleur (vert atteint, orange manquant).
		return valeur >= objectif ? "rh-compteur-ok" : "rh-compteur-manque"; // Vert si objectif atteint, orange sinon.
	} // Fin classeCompteur.

	function rendreCompteursActe(cleActe, missionsActe) { // Construit les compteurs HTML d'un acte.
		const c = compterActe(missionsActe); // Calcule les 5 compteurs depuis les données.
		const obj = OBJECTIFS_ACTES[cleActe] || null; // Cherche l'objectif de cet acte (null pour Après).
		const morceaux = []; // Liste des pastilles de compteurs.
		if (obj) { // Acte du chapitre 1 avec objectifs.
			morceaux.push('<span class="rh-compteur ' + classeCompteur(c.principales, obj.principales) + '">Principales ' + c.principales + ' / ' + obj.principales + '</span>'); // Compteur des principales avec objectif.
			if (obj.secondairesMin > 0) { // Actes avec objectif de secondaires (Acte I à IV).
				morceaux.push('<span class="rh-compteur ' + classeCompteur(c.secondaires, obj.secondairesMin) + '">Secondaires ' + c.secondaires + ' (' + obj.secondairesMin + ' au moins)</span>'); // Compteur des secondaires avec minimum.
			} else if (c.secondaires > 0) { // Prologue : signale en orange si une secondaire s'y glisse.
				morceaux.push('<span class="rh-compteur rh-compteur-manque">Secondaires ' + c.secondaires + ' (0 voulue)</span>'); // Alerte orange si secondaire au prologue.
			} // Fin test secondaires.
		} else { // Acte sans objectif (ex. Après le chapitre 1).
			morceaux.push('<span class="rh-compteur rh-compteur-neutre">Principales ' + c.principales + '</span>'); // Principales sans objectif.
			morceaux.push('<span class="rh-compteur rh-compteur-neutre">Secondaires ' + c.secondaires + '</span>'); // Secondaires sans objectif.
		} // Fin test objectif.
		morceaux.push('<span class="rh-compteur rh-compteur-neutre">Petites missions ' + c.petitesMissions + '</span>'); // Compteur des petites missions.
		morceaux.push('<span class="rh-compteur rh-compteur-neutre">Détails ' + c.details + '</span>'); // Compteur des détails.
		morceaux.push('<span class="rh-compteur rh-compteur-neutre">Rêves ' + c.reves + '</span>'); // Compteur des rêves.
		return '<span class="rh-acte-compteurs">' + morceaux.join('<span class="rh-compteur-sep" aria-hidden="true">·</span>') + '</span>'; // Assemble avec des points séparateurs.
	} // Fin rendreCompteursActe.

	function rendreCompteurChapitre(etat) { // Construit le compteur global des principales du chapitre 1.
		let faites = 0; // Nombre de principales dans les actes du chapitre 1.
		let objectif = 0; // Total des principales attendues au chapitre 1.
		Object.keys(OBJECTIFS_ACTES).forEach(function (cleActe) { // Parcourt les actes ayant un objectif.
			objectif += OBJECTIFS_ACTES[cleActe].principales; // Additionne les objectifs de principales.
		}); // Fin somme objectifs.
		etat.missions.forEach(function (m) { // Parcourt toutes les missions actuelles.
			if (m.type === "principale" && Object.prototype.hasOwnProperty.call(OBJECTIFS_ACTES, m.acte)) { // Compte les principales du chapitre 1.
				faites += 1; // Incrémente le total du chapitre.
			} // Fin filtre chapitre 1.
		}); // Fin boucle missions.
		return '<span class="rh-compteur rh-compteur-chapitre ' + classeCompteur(faites, objectif) + '">Principales ' + faites + ' / ' + objectif + '</span>'; // Renvoie le compteur du chapitre.
	} // Fin rendreCompteurChapitre.

	function creeBoucle(etat, cleMission, cleCible) { // Vérifie si mettre cleMission après cleCible crée une boucle.
		if (!cleCible) return false; // Aucune cible ne crée jamais de boucle.
		if (cleCible === cleMission) return true; // Une mission après elle-même est une boucle.
		const vus = {}; // Ensemble des missions déjà visitées.
		const pile = [cleCible]; // File des parents à remonter.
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

	function ajouterMission(etat, base, titre, type, apresCle) { // Ajoute une nouvelle mission dans l'état.
		const titrePropre = (titre || "").trim() || "Nouvelle mission"; // Titre par défaut si vide.
		const parent = apresCle ? trouverMission(etat, apresCle) : null; // Cherche la mission précédente.
		const acteChoisi = parent ? parent.acte : (etat.actes[0] ? etat.actes[0].cle : "prologue"); // Même acte que le parent.
		const memesActe = etat.missions.filter(function (x) { return x.acte === acteChoisi; }); // Missions de cet acte.
		const ordreMax = memesActe.reduce(function (mx, x) { return Math.max(mx, x.ordre || 0); }, 0); // Plus grand ordre actuel.
		const nouvelOrdre = parent ? (parent.ordre || ordreMax) + 0.5 : ordreMax + 1; // Place juste après le parent.
		let nouvelleCle = "nouv_" + etat.compteurNouveau++; // Génère une clé candidate.
		while (trouverMission(etat, nouvelleCle) || (base && base.missions.some(function (x) { return x.cle === nouvelleCle; }))) { // Évite toute collision avec l'existant.
			nouvelleCle = "nouv_" + etat.compteurNouveau++; // Incrémente jusqu'à trouver une clé libre.
		} // Fin boucle unicité clé.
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
			source: "ajout_site" // Marque comme ajoutée depuis le site.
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

	function appliquerOpsSurDonnees(cible, ops) { // Applique une liste d'opérations sur un objet { missions }.
		if (!cible || !Array.isArray(cible.missions) || !Array.isArray(ops)) return; // Sécurité si arguments invalides.
		ops.forEach(function (op) { // Parcourt d'abord les ajouts.
			if (op && op.type === "mission_ajoutee" && op.mission && op.mission.cle) { // Cas mission ajoutée.
				if (!cible.missions.some(function (m) { return m.cle === op.mission.cle; })) { // Évite les doublons.
					cible.missions.push(copier(op.mission)); // Ajoute la copie de la mission.
				} // Fin test doublon.
			} // Fin cas ajout.
		}); // Fin boucle ajouts.
		ops.forEach(function (op) { // Parcourt ensuite les modifications.
			if (op && op.type === "mission_modifiee" && op.cle && op.champs) { // Cas mission modifiée.
				const m = cible.missions.find(function (x) { return x.cle === op.cle; }); // Trouve la mission visée.
				if (m) { // Si trouvée.
					Object.keys(op.champs).forEach(function (champ) { // Applique chaque champ modifié.
						m[champ] = copier(op.champs[champ].apres); // Écrit la valeur après.
					}); // Fin boucle champs.
				} // Fin si trouvée.
			} // Fin cas modification.
		}); // Fin boucle modifications.
		ops.forEach(function (op) { // Parcourt enfin les retraits.
			if (op && op.type === "mission_retiree" && op.cle) { // Cas mission retirée.
				cible.missions = cible.missions.filter(function (x) { return x.cle !== op.cle; }); // Retire la mission.
				cible.missions.forEach(function (autre) { // Nettoie ses références dans apres.
					if (Array.isArray(autre.apres)) { // Si la mission a des prérequis.
						autre.apres = autre.apres.filter(function (p) { return p !== op.cle; }); // Enlève la clé retirée.
					} // Fin nettoyage apres.
				}); // Fin boucle missions.
			} // Fin cas retrait.
		}); // Fin boucle retraits.
	} // Fin appliquerOpsSurDonnees.

	function calculerOps(base, etat) { // Compare l'état de départ (base) et l'état actuel (etat) pour produire les ops.
		const ops = []; // Liste des opérations à envoyer.
		const baseParCle = {}; // Index des missions de base.
		const courantParCle = {}; // Index des missions courantes.
		base.missions.forEach(function (m) { baseParCle[m.cle] = m; }); // Remplit l'index de base.
		etat.missions.forEach(function (m) { courantParCle[m.cle] = m; }); // Remplit l'index courant.

		base.missions.forEach(function (orig) { // Vérifie les retraits et modifications.
			const cur = courantParCle[orig.cle]; // Cherche la mission dans l'état actuel.
			if (!cur) { // Si elle a été retirée.
				ops.push({ type: "mission_retiree", cle: orig.cle, dit: "« " + orig.titre + " » retirée." }); // Opération de retrait.
				return; // Passe à la suivante.
			} // Fin cas retrait.

			const champs = {}; // Dictionnaire des champs modifiés.
			CHAMPS_TEXTE.forEach(function (c) { // Compare chaque champ texte.
				const vOrig = orig[c] === undefined || orig[c] === null ? "" : orig[c]; // Valeur d'origine.
				const vCur = cur[c] === undefined || cur[c] === null ? "" : cur[c]; // Valeur actuelle.
				if (vCur !== vOrig) champs[c] = { avant: orig[c], apres: cur[c] }; // Enregistre le changement.
			}); // Fin boucle champs texte.
			if ((cur.ordre || 0) !== (orig.ordre || 0)) { // Compare l'ordre numérique.
				champs.ordre = { avant: orig.ordre, apres: cur.ordre }; // Enregistre le changement d'ordre.
			} // Fin comparaison ordre.
			CHAMPS_LISTE.forEach(function (c) { // Compare chaque champ tableau.
				const vOrig = Array.isArray(orig[c]) ? orig[c] : []; // Liste d'origine.
				const vCur = Array.isArray(cur[c]) ? cur[c] : []; // Liste actuelle.
				if (JSON.stringify(vCur) !== JSON.stringify(vOrig)) champs[c] = { avant: copier(orig[c]), apres: copier(cur[c]) }; // Enregistre le changement.
			}); // Fin boucle champs liste.

			const clesModifiees = Object.keys(champs); // Liste des champs changés.
			if (clesModifiees.length === 0) return; // Rien n'a changé sur cette mission.

			const diffs = []; // Morceaux de phrase lisible pour Issouf et Claude.
			if (champs.titre) diffs.push("titre changé en « " + cur.titre + " »"); // Titre modifié.
			if (champs.type) diffs.push("sorte changée en " + (SORTES[cur.type] ? SORTES[cur.type].nom : cur.type)); // Sorte modifiée.
			if (champs.lieu) diffs.push("lieu changé en " + nomLieu(etat, cur.lieu)); // Lieu modifié.
			if (champs.resume) diffs.push("résumé modifié"); // Résumé modifié.
			if (champs.texte) diffs.push("déroulement modifié"); // Déroulement modifié.
			if (champs.jeu) diffs.push("ce qu'on joue modifié"); // Gameplay modifié.
			if (champs.personnages) diffs.push("personnages modifiés"); // Personnages modifiés.
			if (champs.ennemis) diffs.push("ennemis modifiés"); // Ennemis modifiés.
			if (champs.recompense) diffs.push("récompense modifiée"); // Récompense modifiée.
			if (champs.choix) diffs.push("choix modifiés (" + (cur.choix || []).length + ")"); // Choix modifiés.

			const deplacee = !!etat.deplaceesParUtilisateur[orig.cle]; // Vrai si déplacée volontairement.
			const deplaceeVolontaire = !!champs.acte || (deplacee && (!!champs.ordre || !!champs.apres)); // Déplacement explicite par Issouf.
			const phrases = []; // Phrases éventuelles pour cette mission.
			if (deplaceeVolontaire) { // Ajoute la phrase de déplacement si volontaire.
				const p = cur.apres && cur.apres.length ? trouverMission(etat, cur.apres[0]) : null; // Trouve le nouveau parent.
				const ou = p ? ("maintenant après « " + p.titre + " » (" + nomActe(etat, cur.acte) + ")") : ("maintenant au tout début (" + nomActe(etat, cur.acte) + ")"); // Position lisible.
				phrases.push("« " + orig.titre + " » déplacée : " + ou + "."); // Phrase de déplacement.
			} // Fin phrase déplacement.
			if (diffs.length > 0) { // Ajoute la phrase des autres champs modifiés.
				phrases.push("« " + orig.titre + " » : " + diffs.join(", ") + "."); // Phrase récapitulative.
			} // Fin phrase autres champs.

			const dit = phrases.join(" "); // Vide pour les voisines dont seul l'ordre ou apres a suivi.
			ops.push({ type: "mission_modifiee", cle: orig.cle, champs: champs, dit: dit }); // Enregistre l'op de modification.
		}); // Fin boucle origine.

		etat.missions.forEach(function (cur) { // Vérifie les missions ajoutées.
			if (!baseParCle[cur.cle]) { // Si absente à l'origine.
				const p = cur.apres && cur.apres.length ? trouverMission(etat, cur.apres[0]) : null; // Cherche son parent.
				const dit = "« " + cur.titre + " » ajoutée (" + (SORTES[cur.type] ? SORTES[cur.type].nom : cur.type) + (p ? ", après « " + p.titre + " »" : "") + ")."; // Phrase d'ajout.
				ops.push({ type: "mission_ajoutee", mission: copier(cur), dit: dit }); // Enregistre l'op d'ajout.
			} // Fin cas ajout.
		}); // Fin boucle courant.

		return ops; // Retourne la liste complète des opérations.
	} // Fin calculerOps.

	function rendreLegende() { // Construit le bandeau de légende en haut.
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
			html += '<option value="' + echapper(m.cle) + '"' + sel + '>' + echapper(m.titre) + ' (' + (SORTES[m.type] ? SORTES[m.type].nom : m.type) + ')</option>'; // Ajoute l'option.
		}); // Fin boucle.
		return html; // Renvoie le HTML des options.
	} // Fin optionsMissions.

	function rendreBarreAjout(etat) { // Construit la barre d'action et le tiroir « Ajouter une mission ».
		let html = '<div class="rh-barre-outils">' + // Barre du haut.
			'<div class="rh-chapitre-resume">' + rendreCompteurChapitre(etat) + '</div>' + // Compteur global du chapitre 1.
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

	function rendreLiensAtelier(indexAtelier, listeNoms) { // Génère les petits liens « Voir dans l'Atelier » pour les noms connus.
		if (!indexAtelier || indexAtelier.length === 0 || !Array.isArray(listeNoms)) return ""; // Rien si pas d'index ou liste vide.
		const liens = []; // Liste des liens trouvés.
		listeNoms.forEach(function (nom) { // Parcourt chaque nom saisi.
			if (existeDansAtelier(indexAtelier, nom)) { // Si ce personnage ou ennemi existe dans l'Atelier.
				liens.push('<span>' + echapper(nom) + ' : <a href="#atelier-jeu" class="rh-lien-atelier">Voir dans l\'Atelier</a></span>'); // Ajoute le lien.
			} // Fin test existence.
		}); // Fin boucle noms.
		return liens.join(""); // Retourne les liens assemblés.
	} // Fin rendreLiensAtelier.

	function rendreFiche(etat, indexAtelier) { // Génère le HTML de la fiche d'édition.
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
		const noteUnChoix = (m.choix && m.choix.length === 1) // Aide si un seul choix est saisi.
			? '<div class="rh-note-choix">Ajoute un 2e choix pour diviser la route</div>' // Message d'aide.
			: ""; // Vide sinon.
		const liensPersos = rendreLiensAtelier(indexAtelier, m.personnages); // Liens vers l'Atelier pour les personnages.
		const liensEnnemis = rendreLiensAtelier(indexAtelier, m.ennemis); // Liens vers l'Atelier pour les ennemis.
		return '<div class="rh-fiche">' + // Conteneur de la fiche.
			'<div class="rh-fiche-tete">' + // En-tête avec icône et sorte.
			'<div style="display:flex;align-items:center;gap:8px;font-weight:700;font-size:17px">' + iconeSorte(m.type, 22) + '<span style="color:' + info.couleur + '">' + info.nom + '</span></div>' + // Pastille sorte.
			'<div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap">' + // Groupe bouton retour téléphone + ordre.
			'<button type="button" class="at-btn rh-btn-retour-route">↑ Revenir à la route</button>' + // Bouton visible sur téléphone (< 900 px).
			'<span class="at-doux" style="font-size:15px">Ordre ' + (m.ordre || 1) + '</span>' + // Numéro d'ordre.
			'</div>' + // Fin groupe droite.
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
			'<div class="rh-champ-bloc"><label class="rh-label">Acte</label><select class="at-select rh-input-15 rh-select-acte">' + optionsActes + '</select></div>' + // Sélecteur acte pleine largeur.
			'<div class="rh-champ-bloc"><label class="rh-label">Lieu</label><select class="at-select rh-input-15 rh-select-lieu">' + optionsLieux + '</select></div>' + // Sélecteur lieu pleine largeur dessous.
			'<div class="rh-champ-bloc"><label class="rh-label">Résumé</label><textarea class="at-zone rh-input-15 rh-champ-resume">' + echapper(m.resume) + '</textarea></div>' + // Champ résumé.
			'<div class="rh-champ-bloc"><label class="rh-label">Déroulement</label><textarea class="at-zone rh-input-15 rh-champ-texte">' + echapper(m.texte) + '</textarea></div>' + // Champ déroulement.
			'<div class="rh-champ-bloc"><label class="rh-label">Ce qu\'on joue</label><textarea class="at-zone rh-input-15 rh-champ-jeu">' + echapper(m.jeu) + '</textarea></div>' + // Champ gameplay.
			'<div class="rh-champ-bloc">' + // Bloc Personnages pleine largeur.
			'<label class="rh-label">Personnages (séparés par des virgules)</label>' + // Libellé personnages.
			'<input type="text" class="at-champ rh-input-15 rh-champ-persos" value="' + echapper((m.personnages || []).join(", ")) + '">' + // Champ personnages.
			'<div class="rh-liens-atelier rh-liens-persos">' + liensPersos + '</div>' + // Liens Voir dans l'Atelier.
			'</div>' + // Fin bloc personnages.
			'<div class="rh-champ-bloc">' + // Bloc Ennemis pleine largeur dessous.
			'<label class="rh-label">Ennemis (séparés par des virgules)</label>' + // Libellé ennemis.
			'<input type="text" class="at-champ rh-input-15 rh-champ-ennemis" value="' + echapper((m.ennemis || []).join(", ")) + '">' + // Champ ennemis.
			'<div class="rh-liens-atelier rh-liens-ennemis">' + liensEnnemis + '</div>' + // Liens Voir dans l'Atelier.
			'</div>' + // Fin bloc ennemis.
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

	function dessinerSvgActe(etat, acte, missionsActe) { // Dessine le plan de métro vertical SVG d'un acte (mode A).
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
				'<div xmlns="http://www.w3.org/1999/xhtml" class="rh-svg-boite-txt">' + // Texte 14 px sur 2-3 lignes.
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

	function rendreVueA(etat) { // Construit la colonne gauche de la route (plan SVG par acte).
		const tries = missionsTriees(etat); // Missions triées.
		const tousOuverts = etat.actes.every(function (a) { return !!etat.actesOuverts[a.cle]; }); // Vrai si tous sont ouverts.
		const barreActes = '<div class="rh-barre-actes"><button type="button" class="at-btn rh-btn-tout-actes">' + (tousOuverts ? "Tout fermer" : "Tout ouvrir") + '</button></div>'; // Bouton bascule.
		return barreActes + etat.actes.map(function (acte) { // Un panneau repliable par acte.
			const missionsActe = tries.filter(function (m) { return m.acte === acte.cle; }); // Missions de cet acte.
			const ouvert = !!etat.actesOuverts[acte.cle]; // État ouvert/replié.
			return '<div class="rh-acte-boite">' + // Boîte d'acte.
				'<button type="button" class="rh-acte-btn" data-acte="' + echapper(acte.cle) + '">' + // Bouton d'en-tête.
				'<span class="rh-acte-titre">' + (ouvert ? '▼ ' : '▶ ') + echapper(acte.nom) + '</span>' + // Flèche et titre.
				rendreCompteursActe(acte.cle, missionsActe) + // Compteurs détaillés de l'acte.
				'</button>' + // Fin bouton acte.
				(ouvert ? '<div class="rh-acte-corps">' + (missionsActe.length ? dessinerSvgActe(etat, acte, missionsActe) : '<div class="at-doux">Aucune mission dans cet acte.</div>') + '</div>' : '') + // SVG si ouvert.
				'</div>'; // Fin boîte d'acte.
		}).join(""); // Assemble tous les actes.
	} // Fin rendreVueA.

	// Point d'entrée principal appelé depuis suivi_modele.html.
	window.monterHistoire = function (racine, donnees, options) { // Monte « La route de l'histoire » dans racine.
		if (!racine || !donnees) return null; // Sort si le conteneur ou les données manquent.
		const envoyerFn = options && typeof options.envoyer === "function" ? options.envoyer : null; // Fonction d'envoi fournie par la page.
		const indexAtelier = construireIndexAtelier(options && options.atelier); // Index des noms présents dans l'Atelier.
		const sourceDonnees = copier({ // Copie propre des données de départ du JSON.
			actes: donnees.actes || [], // Liste des actes.
			lieux: donnees.lieux || [], // Liste des lieux.
			missions: donnees.missions || [] // Liste des missions.
		}); // Fin sourceDonnees.

		function creerEtatDepuis(modeleDonnees, anciensOuverts) { // Crée un état modifiable à partir d'une base.
			const copie = copier(modeleDonnees); // Copie indépendante.
			const ouverts = {}; // Carte des panneaux d'actes ouverts.
			copie.actes.forEach(function (a) { // Ouvre seulement le prologue et l'acte IV au départ.
				if (anciensOuverts && Object.prototype.hasOwnProperty.call(anciensOuverts, a.cle)) { // Conserve l'ouverture existante si fournie.
					ouverts[a.cle] = !!anciensOuverts[a.cle]; // Restaure l'état ouvert/fermé.
				} else { // Sinon applique l'ouverture par défaut.
					const cleBas = (a.cle || "").toLowerCase(); // Clé en minuscules.
					const nomBas = (a.nom || "").toLowerCase(); // Nom en minuscules.
					const estPrologue = cleBas === "prologue" || nomBas.indexOf("prologue") !== -1; // Détecte le prologue.
					const estActe4 = cleBas === "acte4" || cleBas === "acte_4" || /\bacte\s*(iv|4)\b/i.test(a.nom || ""); // Détecte l'acte IV.
					ouverts[a.cle] = estPrologue || estActe4; // Seuls ces deux actes sont ouverts.
				} // Fin test anciensOuverts.
			}); // Fin boucle actes.
			const defautA = copie.missions.find(function (m) { return m.cle === "ch1_14"; }); // Cherche « Le Dilemme de Valcreux ».
			const selectionInit = defautA ? defautA.cle : (copie.missions.length ? copie.missions[0].cle : ""); // Mission choisie au départ.
			return { // Renvoie l'objet d'état complet.
				actes: copie.actes, // Liste des actes.
				lieux: copie.lieux, // Liste des lieux.
				missions: copie.missions, // Liste modifiable des missions.
				selection: selectionInit, // Mission sélectionnée par défaut.
				actesOuverts: ouverts, // État replié ou ouvert de chaque acte.
				ajoutOuvert: false, // Formulaire d'ajout fermé au départ.
				confirmRetrait: null, // Clé en attente de confirmation de retrait.
				messageErreur: "", // Message d'erreur simple (ex. boucle).
				deplaceesParUtilisateur: {}, // Clés des missions déplacées par Issouf.
				compteurNouveau: 1 // Compteur pour nommer les nouvelles clés.
			}; // Fin objet d'état.
		} // Fin creerEtatDepuis.

		let base = copier(sourceDonnees); // Base incluant les éventuelles notes déjà envoyées non lues.
		let etat = creerEtatDepuis(base, null); // État modifiable affiché à l'écran.
		let envoiEnCours = false; // Empêche deux envois simultanés.
		let messageStatut = ""; // Message de résultat d'envoi affiché dans le pied.
		let typeStatut = ""; // Classe CSS du statut (rh-ok ou rh-err).

		const brouillonInit = lireBrouillon(); // Lit un éventuel brouillon sauvegardé.
		if (brouillonInit) { // Si un brouillon existe dans localStorage.
			appliquerOpsSurDonnees(etat, brouillonInit.ops); // Réapplique les modifications non envoyées.
			etat.deplaceesParUtilisateur = Object.assign({}, brouillonInit.deplacees || {}); // Restaure les déplacements volontaires.
			if (!trouverMission(etat, etat.selection) && etat.missions.length > 0) { // Vérifie que la sélection existe encore.
				etat.selection = etat.missions[0].cle; // Sélectionne la première mission disponible.
			} // Fin vérification sélection.
		} // Fin restauration brouillon.

		racine.innerHTML = '<div class="at rh-boite">' + // Enveloppe principale atelier.
			rendreLegende() + // Légende commune en haut.
			'<div class="rh-zone-ajout"></div>' + // Zone du tiroir d'ajout.
			'<div class="rh-zone-corps"></div>' + // Zone du contenu principal.
			'<div class="rh-zone-pied"></div>' + // Zone du pied commun.
			'</div>'; // Fin enveloppe.
		const zoneAjout = racine.querySelector(".rh-zone-ajout"); // Référence zone ajout.
		const zoneCorps = racine.querySelector(".rh-zone-corps"); // Référence zone corps.
		const zonePied = racine.querySelector(".rh-zone-pied"); // Référence zone pied.

		function sauvegarderBrouillon() { // Calcule les ops et met à jour le brouillon localStorage.
			const ops = calculerOps(base, etat); // Calcule les différences actuelles.
			ecrireBrouillon(ops, etat.deplaceesParUtilisateur); // Écrit ou efface dans localStorage.
			return ops; // Retourne les ops calculées.
		} // Fin sauvegarderBrouillon.

		function dessinerAjout() { // Met à jour le tiroir d'ajout.
			zoneAjout.innerHTML = rendreBarreAjout(etat); // Injecte le HTML.
			const btnOuvrir = zoneAjout.querySelector(".rh-btn-ouvrir-ajout"); // Bouton ouvrir/fermer.
			if (btnOuvrir) { // Si présent.
				btnOuvrir.addEventListener("click", function () { // Au clic.
					etat.ajoutOuvert = !etat.ajoutOuvert; // Bascule l'ouverture.
					dessinerTout(); // Met à jour l'affichage.
				}); // Fin listener.
			} // Fin si btnOuvrir.
			const btnCreer = zoneAjout.querySelector(".rh-btn-creer-mission"); // Bouton créer.
			if (btnCreer) { // Si présent.
				btnCreer.addEventListener("click", function () { // Au clic.
					const titre = zoneAjout.querySelector("#rh-ajout-titre").value; // Lit le titre saisi.
					const sorte = zoneAjout.querySelector("#rh-ajout-sorte").value; // Lit la sorte choisie.
					const apres = zoneAjout.querySelector("#rh-ajout-apres").value; // Lit le parent choisi.
					ajouterMission(etat, base, titre, sorte, apres); // Ajoute la mission.
					messageStatut = ""; // Efface l'ancien statut.
					typeStatut = ""; // Réinitialise la classe de statut.
					sauvegarderBrouillon(); // Sauvegarde le brouillon.
					dessinerTout(); // Redessine toute l'interface.
				}); // Fin listener.
			} // Fin si btnCreer.
			const btnAnnuler = zoneAjout.querySelector(".rh-btn-annuler-ajout"); // Bouton annuler.
			if (btnAnnuler) { // Si présent.
				btnAnnuler.addEventListener("click", function () { // Au clic.
					etat.ajoutOuvert = false; // Ferme le tiroir.
					dessinerTout(); // Redessine.
				}); // Fin listener.
			} // Fin si btnAnnuler.
		} // Fin dessinerAjout.

		function dessinerVueSeule(zoneVue) { // Met à jour uniquement la route SVG sans toucher à la fiche.
			zoneVue.innerHTML = rendreVueA(etat); // Dessin SVG de tous les actes.
			const btnTout = zoneVue.querySelector(".rh-btn-tout-actes"); // Bouton Tout ouvrir / Tout fermer.
			if (btnTout) { // Si présent.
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
			zoneVue.querySelectorAll("[data-cle]").forEach(function (el) { // Clic sur une station du plan.
				el.addEventListener("click", function () { // Sélectionne la mission.
					etat.selection = this.dataset.cle; // Enregistre la sélection.
					etat.confirmRetrait = null; // Annule un retrait en cours.
					etat.messageErreur = ""; // Efface une erreur éventuelle.
					dessinerTout(); // Redessine pour afficher sa fiche.
					if (window.innerWidth < 900) { // Sur téléphone, fait défiler jusqu'à la fiche dessous.
						const cibleFiche = zoneCorps.querySelector(".rh-panneau-fiche"); // Panneau de la fiche.
						if (cibleFiche && cibleFiche.scrollIntoView) cibleFiche.scrollIntoView({ behavior: "smooth", block: "start" }); // Défilement doux.
					} // Fin défilement téléphone.
				}); // Fin listener.
			}); // Fin sélection mission.
		} // Fin dessinerVueSeule.

		function dessinerPied() { // Met à jour le pied avec changements, Envoyer à Claude et Tout annuler.
			const ops = calculerOps(base, etat); // Calcule les opérations actuelles.
			const phrases = ops.map(function (o) { return o.dit; }).filter(function (d) { return !!d; }); // Garde les phrases non vides.
			const nb = ops.length; // Nombre total d'opérations.
			const texteNb = nb === 0 ? "Aucun changement" : (phrases.length === 1 ? "1 changement" : phrases.length + " changements"); // Libellé lisible.
			const listeHtml = phrases.length // Liste à puces si des phrases existent.
				? '<ul class="rh-liste-changements">' + phrases.map(function (c) { return '<li>' + echapper(c) + '</li>'; }).join("") + '</ul>' // Puces.
				: '<div class="at-doux">Modifie une fiche, déplace ou ajoute une mission pour voir les changements ici.</div>'; // Texte d'aide.
			const desactive = (nb === 0 || envoiEnCours) ? " disabled" : ""; // Grise les boutons sans changement ou pendant l'envoi.
			zonePied.innerHTML = '<div class="rh-pied">' + // Conteneur du pied.
				'<div class="rh-pied-haut">' + // Ligne supérieure.
				'<strong style="font-size:16px">' + texteNb + '</strong>' + // Compteur.
				'<div class="rh-pied-actions">' + // Groupe des 2 boutons.
				'<button type="button" class="at-btn at-btn-or rh-btn-envoyer"' + desactive + '>Envoyer à Claude</button>' + // Bouton d'envoi.
				'<button type="button" class="at-btn rh-btn-tout-annuler"' + desactive + '>Tout annuler</button>' + // Bouton tout annuler.
				'</div></div>' + // Fin ligne supérieure.
				listeHtml + // Liste des changements.
				'<div class="rh-statut' + (typeStatut ? ' ' + typeStatut : '') + '" aria-live="polite">' + echapper(messageStatut) + '</div>' + // Statut d'envoi.
				'</div>'; // Fin pied.

			const btnAnnuler = zonePied.querySelector(".rh-btn-tout-annuler"); // Bouton Tout annuler.
			if (btnAnnuler) { // Si présent.
				btnAnnuler.addEventListener("click", function () { // Sur clic.
					if (envoiEnCours) return; // Ignore pendant un envoi.
					const anciensOuverts = etat.actesOuverts; // Conserve l'ouverture des actes.
					etat = creerEtatDepuis(base, anciensOuverts); // Remet l'état à la base.
					ecrireBrouillon([], {}); // Efface le brouillon localStorage.
					messageStatut = ""; // Efface le statut.
					typeStatut = ""; // Réinitialise la classe de statut.
					dessinerTout(); // Redessine toute l'interface.
				}); // Fin listener.
			} // Fin si btnAnnuler.

			const btnEnvoyer = zonePied.querySelector(".rh-btn-envoyer"); // Bouton Envoyer à Claude.
			if (btnEnvoyer) { // Si présent.
				btnEnvoyer.addEventListener("click", function () { // Sur clic.
					const opsAEnvoyer = calculerOps(base, etat); // Calcule les opérations à envoyer.
					if (opsAEnvoyer.length === 0 || envoiEnCours) return; // Ignore si vide ou déjà en cours.
					if (!envoyerFn) { // Si aucune fonction d'envoi n'est branchée.
						messageStatut = "Enregistrement indisponible ici : tes changements sont gardés dans ce navigateur."; // Message clair.
						typeStatut = "rh-err"; // Couleur d'erreur.
						dessinerPied(); // Met à jour le message.
						return; // Arrête ici sans effacer le brouillon.
					} // Fin test envoyerFn.
					envoiEnCours = true; // Verrouille pendant l'envoi.
					messageStatut = "Envoi en cours…"; // Indique la progression.
					typeStatut = ""; // Classe neutre.
					dessinerPied(); // Met à jour le pied.
					Promise.resolve(envoyerFn(opsAEnvoyer)).then(function () { // Envoie et attend la confirmation.
						envoiEnCours = false; // Déverrouille.
						appliquerOpsSurDonnees(base, opsAEnvoyer); // Considère ces changements comme envoyés.
						const selectionAvant = etat.selection; // Conserve la mission ouverte.
						const ouvertsAvant = etat.actesOuverts; // Conserve l'ouverture des actes.
						etat = creerEtatDepuis(base, ouvertsAvant); // Aligne l'état affiché sur la nouvelle base.
						if (trouverMission(etat, selectionAvant)) etat.selection = selectionAvant; // Restaure la fiche sélectionnée.
						ecrireBrouillon([], {}); // Efface le brouillon seulement après succès.
						messageStatut = "✓ Envoyé : Claude l'appliquera à sa prochaine séance."; // Message de succès clair.
						typeStatut = "rh-ok"; // Couleur verte.
						dessinerTout(); // Redessine l'interface.
					}).catch(function () { // En cas d'échec réseau ou base absente.
						envoiEnCours = false; // Déverrouille.
						messageStatut = "Envoi impossible : tes changements sont gardés ici sans rien perdre, réessaie plus tard."; // Message d'échec clair.
						typeStatut = "rh-err"; // Couleur d'erreur.
						dessinerPied(); // Redessine en gardant tout l'état et le brouillon.
					}); // Fin promesse.
				}); // Fin listener.
			} // Fin si btnEnvoyer.
		} // Fin dessinerPied.

		function attacherFiche(zoneFiche, zoneVue) { // Branche tous les événements de la fiche.
			const m = trouverMission(etat, etat.selection); // Mission en cours d'édition.
			if (!m) return; // Sort si aucune mission.
			function texteVersListe(val) { // Transforme un texte séparé par des virgules en tableau propre.
				return val.split(",").map(function (s) { return s.trim(); }).filter(function (s) { return s.length > 0; }); // Nettoie les éléments vides.
			} // Fin texteVersListe.
			function apresSaisie() { // Met à jour le SVG, le brouillon et le pied sans perdre le focus.
				messageStatut = ""; // Efface l'ancien statut.
				typeStatut = ""; // Réinitialise la classe de statut.
				sauvegarderBrouillon(); // Sauvegarde le brouillon.
				dessinerVueSeule(zoneVue); // Met à jour la route SVG.
				dessinerPied(); // Met à jour le pied.
			} // Fin apresSaisie.
			const champTitre = zoneFiche.querySelector(".rh-champ-titre"); // Champ titre.
			if (champTitre) champTitre.addEventListener("input", function () { m.titre = this.value; apresSaisie(); }); // Met à jour le titre.
			const champResume = zoneFiche.querySelector(".rh-champ-resume"); // Champ résumé.
			if (champResume) champResume.addEventListener("input", function () { m.resume = this.value; apresSaisie(); }); // Met à jour le résumé.
			const champTexte = zoneFiche.querySelector(".rh-champ-texte"); // Champ déroulement.
			if (champTexte) champTexte.addEventListener("input", function () { m.texte = this.value; apresSaisie(); }); // Met à jour le déroulement.
			const champJeu = zoneFiche.querySelector(".rh-champ-jeu"); // Champ ce qu'on joue.
			if (champJeu) champJeu.addEventListener("input", function () { m.jeu = this.value; apresSaisie(); }); // Met à jour le jeu.
			const champPersos = zoneFiche.querySelector(".rh-champ-persos"); // Champ personnages.
			if (champPersos) champPersos.addEventListener("input", function () { // Sur saisie dans personnages.
				m.personnages = texteVersListe(this.value); // Met à jour la liste.
				const zoneLiens = zoneFiche.querySelector(".rh-liens-persos"); // Zone des liens dessous.
				if (zoneLiens) zoneLiens.innerHTML = rendreLiensAtelier(indexAtelier, m.personnages); // Actualise les liens vers l'Atelier.
				apresSaisie(); // Sauvegarde et redessine vue + pied.
			}); // Fin input personnages.
			const champEnnemis = zoneFiche.querySelector(".rh-champ-ennemis"); // Champ ennemis.
			if (champEnnemis) champEnnemis.addEventListener("input", function () { // Sur saisie dans ennemis.
				m.ennemis = texteVersListe(this.value); // Met à jour la liste.
				const zoneLiens = zoneFiche.querySelector(".rh-liens-ennemis"); // Zone des liens dessous.
				if (zoneLiens) zoneLiens.innerHTML = rendreLiensAtelier(indexAtelier, m.ennemis); // Actualise les liens vers l'Atelier.
				apresSaisie(); // Sauvegarde et redessine vue + pied.
			}); // Fin input ennemis.
			const champRec = zoneFiche.querySelector(".rh-champ-recompense"); // Champ récompense.
			if (champRec) champRec.addEventListener("input", function () { m.recompense = this.value; apresSaisie(); }); // Met à jour la récompense.
			const btnRetourRoute = zoneFiche.querySelector(".rh-btn-retour-route"); // Bouton Revenir à la route sur téléphone.
			if (btnRetourRoute) btnRetourRoute.addEventListener("click", function () { // Au clic.
				if (zoneVue && zoneVue.scrollIntoView) zoneVue.scrollIntoView({ behavior: "smooth", block: "start" }); // Remonte doucement vers la route.
			}); // Fin retour route.
			zoneFiche.querySelectorAll(".rh-btn-sorte").forEach(function (btn) { // Boutons de sorte.
				btn.addEventListener("click", function () { // Au clic.
					m.type = this.dataset.sorte; // Change la sorte.
					refaireChainePrincipales(etat); // Met à jour la chaîne des principales.
					messageStatut = ""; // Efface l'ancien statut.
					typeStatut = ""; // Réinitialise la classe de statut.
					sauvegarderBrouillon(); // Sauvegarde le brouillon.
					dessinerTout(); // Met à jour dessin, fiche et pied.
				}); // Fin listener.
			}); // Fin boutons sorte.
			const btnMonter = zoneFiche.querySelector(".rh-btn-monter"); // Bouton Monter.
			if (btnMonter) btnMonter.addEventListener("click", function () { // Au clic.
				deplacerOrdre(etat, m.cle, -1); // Monte la mission.
				messageStatut = ""; // Efface l'ancien statut.
				typeStatut = ""; // Réinitialise la classe de statut.
				sauvegarderBrouillon(); // Sauvegarde le brouillon.
				dessinerTout(); // Redessine.
			}); // Fin monter.
			const btnDescendre = zoneFiche.querySelector(".rh-btn-descendre"); // Bouton Descendre.
			if (btnDescendre) btnDescendre.addEventListener("click", function () { // Au clic.
				deplacerOrdre(etat, m.cle, 1); // Descend la mission.
				messageStatut = ""; // Efface l'ancien statut.
				typeStatut = ""; // Réinitialise la classe de statut.
				sauvegarderBrouillon(); // Sauvegarde le brouillon.
				dessinerTout(); // Redessine.
			}); // Fin descendre.
			const selApres = zoneFiche.querySelector(".rh-select-apres"); // Liste déroulante Se débloque après.
			if (selApres) selApres.addEventListener("change", function () { // Au changement.
				mettreApres(etat, m.cle, this.value); // Met à jour le prérequis.
				messageStatut = ""; // Efface l'ancien statut.
				typeStatut = ""; // Réinitialise la classe de statut.
				sauvegarderBrouillon(); // Sauvegarde le brouillon.
				dessinerTout(); // Redessine.
			}); // Fin apres.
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
				messageStatut = ""; // Efface l'ancien statut.
				typeStatut = ""; // Réinitialise la classe de statut.
				sauvegarderBrouillon(); // Sauvegarde le brouillon.
				dessinerTout(); // Redessine toute la route.
			}); // Fin changement d'acte.
			const selLieu = zoneFiche.querySelector(".rh-select-lieu"); // Liste déroulante Lieu.
			if (selLieu) selLieu.addEventListener("change", function () { // Au changement de lieu.
				m.lieu = this.value; // Met à jour le lieu.
				messageStatut = ""; // Efface l'ancien statut.
				typeStatut = ""; // Réinitialise la classe de statut.
				sauvegarderBrouillon(); // Sauvegarde le brouillon.
				dessinerTout(); // Redessine.
			}); // Fin changement lieu.
			const btnAjChoix = zoneFiche.querySelector(".rh-ajouter-choix"); // Bouton Ajouter un choix.
			if (btnAjChoix) btnAjChoix.addEventListener("click", function () { // Au clic.
				if (!Array.isArray(m.choix)) m.choix = []; // Initialise le tableau si besoin.
				m.choix.push({ nom: "Choix " + (m.choix.length + 1), suite: "" }); // Ajoute un nouveau choix.
				messageStatut = ""; // Efface l'ancien statut.
				typeStatut = ""; // Réinitialise la classe de statut.
				sauvegarderBrouillon(); // Sauvegarde le brouillon.
				dessinerTout(); // Redessine (divise aussitôt la route).
			}); // Fin ajout choix.
			zoneFiche.querySelectorAll(".rh-retirer-choix").forEach(function (btn) { // Boutons retirer un choix.
				btn.addEventListener("click", function () { // Au clic.
					m.choix.splice(Number(this.dataset.idx), 1); // Supprime ce choix.
					messageStatut = ""; // Efface l'ancien statut.
					typeStatut = ""; // Réinitialise la classe de statut.
					sauvegarderBrouillon(); // Sauvegarde le brouillon.
					dessinerTout(); // Redessine.
				}); // Fin listener.
			}); // Fin retrait choix.
			zoneFiche.querySelectorAll(".rh-choix-nom").forEach(function (inp) { // Champs nom de choix.
				inp.addEventListener("input", function () { m.choix[Number(this.dataset.idx)].nom = this.value; apresSaisie(); }); // Met à jour le nom du choix.
			}); // Fin noms choix.
			zoneFiche.querySelectorAll(".rh-choix-suite").forEach(function (inp) { // Champs suite de choix.
				inp.addEventListener("input", function () { m.choix[Number(this.dataset.idx)].suite = this.value; apresSaisie(); }); // Met à jour la suite.
			}); // Fin suites choix.
			const btnDemRetrait = zoneFiche.querySelector(".rh-demander-retrait"); // 1er bouton Retirer.
			if (btnDemRetrait) btnDemRetrait.addEventListener("click", function () { etat.confirmRetrait = m.cle; dessinerTout(); }); // Demande confirmation au 2e clic.
			const btnAnnRetrait = zoneFiche.querySelector(".rh-annuler-retrait"); // Bouton Annuler le retrait.
			if (btnAnnRetrait) btnAnnRetrait.addEventListener("click", function () { etat.confirmRetrait = null; dessinerTout(); }); // Annule le retrait.
			const btnConfRetrait = zoneFiche.querySelector(".rh-confirmer-retrait"); // 2e bouton Confirmer le retrait.
			if (btnConfRetrait) btnConfRetrait.addEventListener("click", function () { // Au clic de confirmation.
				retirerMission(etat, m.cle); // Retire la mission.
				messageStatut = ""; // Efface l'ancien statut.
				typeStatut = ""; // Réinitialise la classe de statut.
				sauvegarderBrouillon(); // Sauvegarde le brouillon.
				dessinerTout(); // Redessine.
			}); // Fin confirmation retrait.
		} // Fin attacherFiche.

		function dessinerTout() { // Redessine toute l'interface proprement.
			dessinerAjout(); // Met à jour le haut.
			zoneCorps.innerHTML = '<div class="rh-split-ac"><div class="rh-panneau-gauche"></div><div class="rh-panneau-fiche"></div></div>'; // Structure 2 colonnes.
			const zoneVue = zoneCorps.querySelector(".rh-panneau-gauche"); // Zone de la vue.
			const zoneFiche = zoneCorps.querySelector(".rh-panneau-fiche"); // Zone de la fiche.
			dessinerVueSeule(zoneVue); // Dessine la route SVG.
			zoneFiche.innerHTML = rendreFiche(etat, indexAtelier); // Dessine la fiche.
			attacherFiche(zoneFiche, zoneVue); // Branche les événements de la fiche.
			dessinerPied(); // Dessine le pied commun.
		} // Fin dessinerTout.

		dessinerTout(); // Premier affichage au chargement.

		return { // API externe pour synchroniser les notes en attente.
			ouvrir: function (cle) { // Ouvre la fiche d'une mission (depuis la carte).
				const mission = trouverMission(etat, cle); // Cherche la mission.
				if (!mission) return; // Introuvable.
				etat.selection = cle; // Choisit la mission.
				etat.actesOuverts[mission.acte] = true; // Ouvre son acte.
				dessinerTout(); // Affiche sa fiche.
				const fiche = zoneCorps.querySelector(".rh-panneau-fiche"); // Panneau de la fiche.
				if (fiche) fiche.scrollIntoView({ block: "center" }); // L'amène à l'écran.
			}, // Fin ouvrir.
			montrerEnAttente: function (ops) { // Applique les opérations déjà envoyées non lues.
				const brouillon = lireBrouillon(); // Sauve un éventuel brouillon local non encore envoyé.
				const selectionAvant = etat.selection; // Conserve la sélection actuelle.
				const ouvertsAvant = etat.actesOuverts; // Conserve l'ouverture des actes.
				base = copier(sourceDonnees); // Repart des données brutes du JSON.
				appliquerOpsSurDonnees(base, Array.isArray(ops) ? ops : []); // Applique les opérations en attente.
				etat = creerEtatDepuis(base, ouvertsAvant); // Prépare le nouvel état modifiable.
				if (brouillon) { // Si un brouillon local existe.
					appliquerOpsSurDonnees(etat, brouillon.ops); // Réapplique le brouillon par-dessus.
					etat.deplaceesParUtilisateur = Object.assign({}, brouillon.deplacees || {}); // Restaure les déplacements.
				} // Fin restauration brouillon.
				if (trouverMission(etat, selectionAvant)) etat.selection = selectionAvant; // Restaure la sélection si présente.
				dessinerTout(); // Met à jour l'affichage.
			} // Fin montrerEnAttente.
		}; // Fin objet retourné.
	}; // Fin window.monterHistoire.
})(); // Fin de la fonction anonyme.
