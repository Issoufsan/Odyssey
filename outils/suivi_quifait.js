// Module de l'onglet « Qui fait quoi » pour le site Odyssey (maquette C : sélecteur + fiche 3 modes) //
(function () { // Isole les variables et fonctions dans une portée fermée //
	"use strict"; // Active le mode strict pour attraper les erreurs courantes //

	var CLE_BROUILLON = "odyssey-quifait-brouillon"; // Clé de sauvegarde du brouillon dans localStorage //
	var ORDRE_SUJETS = ["Jeu", "Sites", "Histoire", "Organisation"]; // Ordre d'affichage des sujets //
	var MODES = [ // Liste officielle des trois modes de travail à égalité //
		{ id: "eco", nom: "🔋 Éco" }, // Mode économique : économise au maximum les réserves de Claude //
		{ id: "normal", nom: "⚖️ Normal" }, // Mode équilibré par défaut //
		{ id: "plein", nom: "🚀 Plein régime" } // Mode qualité maximale avec remplaçant Claude si besoin //
	]; // Fin de la liste des modes //
	var NIVEAUX_GEMINI = { // Détail des 3 niveaux Hydrogen de Gemini (lecture seule, non modifiable) //
		rapide: { nom: "rapide", modele: "Hydrogen low", aide: "Hydrogen low (rapide) : lire, petites corrections, textes" }, // Niveau léger //
		precis: { nom: "précis", modele: "Hydrogen medium", aide: "Hydrogen medium (précis) : bug ciblé, tests, maquettes" }, // Niveau intermédiaire //
		gros: { nom: "gros", modele: "Hydrogen high", aide: "Hydrogen high (gros) : grosse fonction" } // Niveau avancé //
	}; // Fin des niveaux Gemini //
	var NIVEAU_PAR_TACHE = { // Niveau Hydrogen conseillé pour chaque tâche (lecture seule) //
		sites_pages: "rapide", // Petites retouches sur les sites //
		maquettes: "precis", // Création de maquettes //
		code_petit: "precis", // Petite fonction ou bug ciblé //
		code_gros: "gros", // Grosse fonction ou bloc commun //
		tests: "precis", // Tests et chasse aux bugs //
		captures: "rapide", // Captures et images simples //
		histoire_ecrire: "rapide", // Rédaction de textes et dialogues //
		histoire_drive: "rapide", // Envoi de documents dans le Drive //
		notes_sites: "rapide", // Lecture des notes des sites //
		sites_ligne: "rapide", // Mise en ligne des sites //
		chercher_web: "rapide", // Recherche sur Internet //
		relire_decider: "gros" // Relecture globale et décisions //
	}; // Fin de la correspondance tâche -> niveau //

	// Échappe tout texte avant insertion dans du HTML //
	function esc(texte) { // Protège les caractères spéciaux HTML //
		return String(texte === undefined || texte === null ? "" : texte).replace(/[&<>"']/g, function (c) { // Remplace chaque caractère dangereux //
			return ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;" })[c]; // Retourne l'entité HTML correspondante //
		}); // Fin du remplacement //
	} // Fin de esc //

	// Indique si un identifiant de mode est connu //
	function estModeValide(modeId) { // Vérifie la présence dans MODES //
		for (var i = 0; i < MODES.length; i++) { // Parcourt les modes autorisés //
			if (MODES[i].id === modeId) { return true; } // Retourne vrai si trouvé //
		} // Fin de la boucle //
		return false; // Retourne faux sinon //
	} // Fin de estModeValide //

	// Retourne le libellé lisible d'un mode //
	function libelleMode(modeId) { // Cherche le nom affiché du mode //
		for (var i = 0; i < MODES.length; i++) { // Parcourt les modes //
			if (MODES[i].id === modeId) { return MODES[i].nom; } // Retourne le libellé trouvé //
		} // Fin de la boucle //
		return modeId; // Repli sur l'identifiant brut //
	} // Fin de libelleMode //

	// Copie une liste de tâches et ses sous-objets modes sans rien partager //
	function copierTaches(liste) { // Clone chaque objet tâche et ses modes //
		return (liste || []).map(function (t) { // Parcourt la liste source //
			var copie = Object.assign({}, t); // Copie les champs principaux //
			if (t.modes && typeof t.modes === "object") { // Si la tâche contient des modes //
				copie.modes = {}; // Crée un nouvel objet modes //
				var cles = Object.keys(t.modes); // Liste les clés de modes //
				for (var i = 0; i < cles.length; i++) { // Parcourt chaque mode présent //
					var cle = cles[i]; // Nom du mode //
					if (t.modes[cle] && typeof t.modes[cle] === "object") { // Vérifie que c'est un objet //
						copie.modes[cle] = Object.assign({}, t.modes[cle]); // Clone { qui, remplacant } //
					} // Fin du test objet //
				} // Fin de la boucle modes //
			} // Fin du test modes //
			return copie; // Retourne la copie indépendante //
		}); // Fin du map //
	} // Fin de copierTaches //

	// Formate un nombre de jetons avec des espaces pour les milliers //
	function formaterJetons(nombre) { // Affiche par exemple 123 000 //
		var entier = Math.round(Number(nombre) || 0); // Convertit en entier //
		return String(entier).replace(/\B(?=(\d{3})+(?!\d))/g, " "); // Insère un espace tous les trois chiffres //
	} // Fin de formaterJetons //

	// Lit le brouillon sauvegardé dans localStorage sans planter si bloqué //
	function lireBrouillon() { // Retourne un dictionnaire de brouillon ou {} //
		try { // Protège l'accès à localStorage //
			var brut = localStorage.getItem(CLE_BROUILLON); // Lit la chaîne enregistrée //
			if (!brut) { return {}; } // Retourne vide s'il n'y a rien //
			var parse = JSON.parse(brut); // Analyse le JSON //
			return parse && typeof parse === "object" ? parse : {}; // Vérifie que c'est un objet //
		} catch (e) { // Si localStorage est indisponible ou corrompu //
			return {}; // Retourne un brouillon vide //
		} // Fin du try/catch //
	} // Fin de lireBrouillon //

	// Enregistre ou efface le brouillon dans localStorage sans planter //
	function ecrireBrouillon(carte) { // Sauvegarde les différences actuelles //
		try { // Protège l'accès à localStorage //
			if (!carte || Object.keys(carte).length === 0) { // S'il n'y a plus de modification //
				localStorage.removeItem(CLE_BROUILLON); // Supprime l'entrée du stockage //
			} else { // Sinon enregistre l'objet JSON //
				localStorage.setItem(CLE_BROUILLON, JSON.stringify(carte)); // Écrit la sauvegarde //
			} // Fin du test vide //
		} catch (e) { // Ignore silencieusement si le navigateur refuse //
		} // Fin du try/catch //
	} // Fin de ecrireBrouillon //

	// Lit le mode actuellement actif dans le bloc #mode-travail de la page //
	function lireModeDom() { // Cherche le bouton doré dans #mode-travail //
		if (typeof document === "undefined") { return null; } // Ignore hors navigateur //
		var btn = document.querySelector("#mode-travail button.or[data-mode]"); // Trouve le bouton actif //
		var val = btn && btn.dataset ? btn.dataset.mode : null; // Lit son attribut data-mode //
		return val && estModeValide(val) ? val : null; // Retourne le mode s'il est valide //
	} // Fin de lireModeDom //

	// Monte l'interface complète « Qui fait quoi » dans le conteneur racine //
	function monterQuifait(racine, donnees, options) { // Point d'entrée appelé par suivi_modele.html //
		if (!racine || !donnees) { return null; } // Ne fait rien si la cible ou les données manquent //
		var envoyerFn = options && typeof options.envoyer === "function" ? options.envoyer : null; // Fonction d'envoi fournie par la page //
		var modeles = Array.isArray(donnees.modeles) ? donnees.modeles : []; // Liste des modèles disponibles //
		var nomsModeles = modeles.map(function (m) { return m.nom; }); // Noms des modèles dans l'ordre //
		var modelesParNom = {}; // Dictionnaire nom -> infos couleur/fond/phrase //
		for (var i = 0; i < modeles.length; i++) { // Indexe chaque modèle par son nom //
			modelesParNom[modeles[i].nom] = modeles[i]; // Stocke les propriétés du modèle //
		} // Fin de l'indexation //

		var sourceTaches = copierTaches(donnees.taches); // Référence d'origine lue dans le JSON //
		var base = copierTaches(sourceTaches); // Base incluant les éventuelles notes déjà envoyées //
		var etat = copierTaches(sourceTaches); // État modifiable affiché à l'écran //
		var modeInitial = lireModeDom() || (donnees.mode && estModeValide(donnees.mode) ? donnees.mode : "normal"); // Mode en cours au départ //
		var modeEnCours = modeInitial; // Mode de travail actuellement suivi par Claude //
		var modeOuvert = modeInitial; // Mode sélectionné dans le sélecteur du haut //
		var modeChoisiManuellement = false; // Indique si l'utilisateur a changé le sélecteur //
		var quotaEpuise = false; // État de l'interrupteur « Simuler : Gemini n'a plus de quota » (jamais envoyé) //
		var sujetsOuverts = {}; // État ouvert/fermé des blocs sujets //
		var detailsTaches = {}; // Tâches dont le panneau « Régler 3 modes » est déplié //
		var coutsOuverts = {}; // Mémorise les lignes de coût moyen dépliées par id //
		var resumeVisible = false; // Indique si le résumé des changements est affiché //
		var confirmationAnnuler = false; // État du 2e clic de confirmation pour Tout annuler //
		var minuteurAnnuler = null; // Délai pour annuler le 1er clic de confirmation //
		var envoiEnCours = false; // Empêche deux envois simultanés //
		var messageStatut = ""; // Texte du statut d'envoi affiché en bas //
		var typeStatut = ""; // Classe CSS du statut (qf-ok ou qf-err) //

		// Applique la règle : un remplaçant égal au modèle choisi devient « aucun » //
		function normaliserCouple(couple) { // Empêche qu'un modèle se remplace lui-même //
			if (couple.remplacant === couple.qui) { // Vérifie l'égalité //
				couple.remplacant = "aucun"; // Passe le remplaçant à aucun //
			} // Fin de la vérification //
		} // Fin de normaliserCouple //

		// Lit { qui, remplacant } d'une tâche pour un mode donné //
		function lireCoupleMode(tache, modeId) { // Retourne le couple actif dans ce mode //
			if (modeId === "normal" || !tache.modes || !tache.modes[modeId]) { // Mode normal (champs racine) ou repli si absent //
				return { qui: tache.qui, remplacant: tache.remplacant }; // Retourne les champs principaux //
			} // Fin du test normal //
			var sous = tache.modes[modeId]; // Lit l'objet du mode demandé //
			return { // Retourne les valeurs du mode avec repli //
				qui: sous.qui || tache.qui, // Modèle principal du mode //
				remplacant: sous.remplacant || tache.remplacant // Remplaçant du mode //
			}; // Fin du retour //
		} // Fin de lireCoupleMode //

		// Écrit { qui, remplacant } d'une tâche dans un mode donné //
		function ecrireCoupleMode(tache, modeId, qui, remplacant) { // Met à jour le mode ciblé //
			if (modeId === "normal") { // Mode normal : champs racine de la tâche //
				tache.qui = qui; // Met à jour le modèle principal //
				tache.remplacant = remplacant; // Met à jour le remplaçant //
				normaliserCouple(tache); // Garantit qui != remplacant //
				return; // Termine ici //
			} // Fin du cas normal //
			if (!tache.modes || typeof tache.modes !== "object") { // Crée modes si absent //
				tache.modes = {}; // Initialise le dictionnaire des modes //
			} // Fin du test modes //
			if (!tache.modes[modeId] || typeof tache.modes[modeId] !== "object") { // Crée l'entrée du mode si absente //
				tache.modes[modeId] = { qui: tache.qui, remplacant: tache.remplacant }; // Initialise depuis le mode normal //
			} // Fin du test entrée mode //
			tache.modes[modeId].qui = qui; // Met à jour le modèle principal du mode //
			tache.modes[modeId].remplacant = remplacant; // Met à jour le remplaçant du mode //
			normaliserCouple(tache.modes[modeId]); // Garantit qui != remplacant //
		} // Fin de ecrireCoupleMode //

		// Applique une sous-carte de brouillon sur un mode précis //
		function appliquerSousBrouillon(liste, sousCarte, modeId) { // Restaure les choix d'un mode //
			for (var j = 0; j < liste.length; j++) { // Parcourt chaque tâche //
				var t = liste[j]; // Tâche courante //
				var b = sousCarte[t.id]; // Entrée éventuelle pour cette tâche //
				if (!b || typeof b !== "object") { continue; } // Passe si absent //
				var cur = lireCoupleMode(t, modeId); // Lit le couple actuel du mode //
				var nouvQui = b.qui && nomsModeles.indexOf(b.qui) !== -1 ? b.qui : cur.qui; // Vérifie le modèle principal //
				var nouvRemp = b.remplacant && (b.remplacant === "aucun" || nomsModeles.indexOf(b.remplacant) !== -1) ? b.remplacant : cur.remplacant; // Vérifie le remplaçant //
				ecrireCoupleMode(t, modeId, nouvQui, nouvRemp); // Applique dans le mode //
			} // Fin de la boucle //
		} // Fin de appliquerSousBrouillon //

		// Applique une carte de brouillon (par mode ou ancien format) sur une liste de tâches //
		function appliquerBrouillonSur(liste, carte) { // Restaure les choix non envoyés //
			if (!carte || typeof carte !== "object") { return; } // Ignore si vide //
			for (var m = 0; m < MODES.length; m++) { // Parcourt les modes connus //
				var modeId = MODES[m].id; // Identifiant du mode //
				if (carte[modeId] && typeof carte[modeId] === "object") { // Format par mode //
					appliquerSousBrouillon(liste, carte[modeId], modeId); // Applique sur ce mode //
				} // Fin du test mode //
			} // Fin de la boucle modes //
			var cles = Object.keys(carte); // Vérifie l'éventuel ancien format plat //
			var ancien = {}; // Dictionnaire pour les anciennes entrées sans mode //
			for (var k = 0; k < cles.length; k++) { // Parcourt les clés racines //
				var c = cles[k]; // Clé courante //
				if (!estModeValide(c) && carte[c] && (carte[c].qui || carte[c].remplacant)) { // Ancienne entrée de tâche //
					ancien[c] = carte[c]; // Conserve l'entrée //
				} // Fin du test ancien format //
			} // Fin de la boucle clés //
			if (Object.keys(ancien).length > 0) { // Si d'anciennes entrées existent //
				appliquerSousBrouillon(liste, ancien, "normal"); // Les applique sur le mode normal //
			} // Fin du test ancien //
		} // Fin de appliquerBrouillonSur //

		// Extrait la carte des différences actuelles par mode pour le brouillon localStorage //
		function extraireBrouillon() { // Construit l'objet à sauvegarder //
			var carte = {}; // Dictionnaire résultat //
			for (var m = 0; m < MODES.length; m++) { // Parcourt chaque mode //
				var modeId = MODES[m].id; // Identifiant du mode //
				var sous = {}; // Différences pour ce mode //
				for (var j = 0; j < etat.length; j++) { // Parcourt les tâches //
					var cur = lireCoupleMode(etat[j], modeId); // État courant dans ce mode //
					var orig = lireCoupleMode(base[j], modeId); // Référence dans ce mode //
					if (cur.qui !== orig.qui || cur.remplacant !== orig.remplacant) { // Si au moins un champ diffère //
						sous[etat[j].id] = { qui: cur.qui, remplacant: cur.remplacant }; // Enregistre les deux valeurs //
					} // Fin du test différence //
				} // Fin de la boucle tâches //
				if (Object.keys(sous).length > 0) { // N'ajoute le mode que s'il a des différences //
					carte[modeId] = sous; // Stocke le sous-dictionnaire //
				} // Fin du test sous //
			} // Fin de la boucle modes //
			return carte; // Retourne la carte //
		} // Fin de extraireBrouillon //

		// Calcule la liste des opérations prêtes pour l'envoi à Claude (tous modes confondus) //
		function calculerOps() { // Compare etat avec base et génère les ops avec leur mode //
			var ops = []; // Liste des opérations //
			for (var m = 0; m < MODES.length; m++) { // Parcourt chaque mode dans l'ordre //
				var modeId = MODES[m].id; // Identifiant du mode //
				var nomM = MODES[m].nom; // Libellé lisible du mode //
				for (var j = 0; j < etat.length; j++) { // Parcourt chaque tâche //
					var t = etat[j]; // Tâche modifiée //
					var cur = lireCoupleMode(t, modeId); // Couple courant dans ce mode //
					var orig = lireCoupleMode(base[j], modeId); // Couple de référence dans ce mode //
					if (cur.qui !== orig.qui) { // Changement du modèle principal //
						ops.push({ // Ajoute l'opération pour qui //
							type: "quifait", // Type d'opération attendu par appliquer_quifait.py //
							mode: modeId, // Mode concerné par ce changement //
							id: t.id, // Identifiant de la tâche //
							champ: "qui", // Champ modifié //
							avant: orig.qui, // Ancien modèle //
							apres: cur.qui, // Nouveau modèle //
							dit: "[" + nomM + "] " + t.nom + " : " + orig.qui + " → " + cur.qui // Phrase lisible avec le mode //
						}); // Fin de l'objet op //
					} // Fin du test qui //
					if (cur.remplacant !== orig.remplacant) { // Changement du remplaçant //
						ops.push({ // Ajoute l'opération pour remplacant //
							type: "quifait", // Type d'opération attendu par appliquer_quifait.py //
							mode: modeId, // Mode concerné par ce changement //
							id: t.id, // Identifiant de la tâche //
							champ: "remplacant", // Champ modifié //
							avant: orig.remplacant, // Ancien remplaçant //
							apres: cur.remplacant, // Nouveau remplaçant //
							dit: "[" + nomM + "] " + t.nom + " (remplaçant) : " + orig.remplacant + " → " + cur.remplacant // Phrase lisible avec le mode //
						}); // Fin de l'objet op //
					} // Fin du test remplaçant //
				} // Fin de la boucle tâches //
			} // Fin de la boucle modes //
			return ops; // Retourne la liste complète //
		} // Fin de calculerOps //

		// Applique des opérations en attente sur la base de référence //
		function appliquerOpsSurBase(liste, ops) { // Met à jour base avec les notes non lues //
			for (var k = 0; k < ops.length; k++) { // Parcourt chaque opération //
				var op = ops[k]; // Opération courante //
				if (!op || op.type !== "quifait") { continue; } // Ignore ce qui n'est pas quifait //
				var modeId = op.mode && estModeValide(op.mode) ? op.mode : "normal"; // Mode ciblé (absent = normal) //
				for (var j = 0; j < liste.length; j++) { // Cherche la tâche correspondante //
					if (liste[j].id === op.id && (op.champ === "qui" || op.champ === "remplacant")) { // Vérifie id et champ //
						var cur = lireCoupleMode(liste[j], modeId); // Lit le couple actuel //
						var qui = op.champ === "qui" ? op.apres : cur.qui; // Nouvelle valeur de qui //
						var remp = op.champ === "remplacant" ? op.apres : cur.remplacant; // Nouvelle valeur de remplacant //
						ecrireCoupleMode(liste[j], modeId, qui, remp); // Applique et normalise dans le bon mode //
						break; // Passe à l'opération suivante //
					} // Fin du test tâche //
				} // Fin de la boucle tâches //
			} // Fin de la boucle ops //
		} // Fin de appliquerOpsSurBase //

		// Retourne le modèle réellement affiché selon l'interrupteur quota //
		function modeleActif(couple) { // Utilise le remplaçant si Gemini n'a plus de quota //
			if (quotaEpuise && couple.qui === "Gemini" && couple.remplacant !== "aucun") { // Vérifie la bascule //
				return couple.remplacant; // Retourne le modèle de secours //
			} // Fin du test quota //
			return couple.qui; // Retourne le modèle principal //
		} // Fin de modeleActif //

		// Indique si la tâche est actuellement remplacée par la simulation quota //
		function estRemplace(couple) { // Sert à afficher la mention de relais //
			return quotaEpuise && couple.qui === "Gemini" && couple.remplacant !== "aucun"; // Vrai si Gemini est remplacé //
		} // Fin de estRemplace //

		// Construit les options HTML d'une liste déroulante //
		function optionsSelect(liste, valeur) { // Génère chaque balise option échappée //
			return liste.map(function (v) { // Parcourt les valeurs permises //
				return "<option value=\"" + esc(v) + "\"" + (v === valeur ? " selected" : "") + ">" + esc(v) + "</option>"; // Option sélectionnée si égale //
			}).join(""); // Assemble les options //
		} // Fin de optionsSelect //

		// Calcule le coût moyen maximal pour dimensionner les barres //
		function maxCoutMoyen() { // Cherche la plus grande moyenne parmi les tâches //
			var max = 0; // Valeur maximale initiale //
			for (var j = 0; j < etat.length; j++) { // Parcourt toutes les tâches //
				var m = Number(etat[j].moyenne) || 0; // Lit la moyenne de la tâche //
				if (m > max) { max = m; } // Met à jour le maximum //
			} // Fin de la boucle //
			return max; // Retourne le maximum trouvé //
		} // Fin de maxCoutMoyen //

		// Construit la liste des sujets dans l'ordre attendu //
		function listerSujets() { // Commence par ORDRE_SUJETS puis ajoute d'éventuels autres sujets //
			var sujets = ORDRE_SUJETS.slice(); // Copie l'ordre officiel //
			for (var j = 0; j < etat.length; j++) { // Vérifie si une tâche a un autre sujet //
				if (sujets.indexOf(etat[j].sujet) === -1) { // Sujet non encore listé //
					sujets.push(etat[j].sujet); // L'ajoute à la fin //
				} // Fin du test //
			} // Fin de la boucle //
			return sujets; // Retourne la liste ordonnée //
		} // Fin de listerSujets //

		// Initialise les sujets ouverts par défaut pour voir les badges dès l'arrivée //
		var sujetsInit = listerSujets(); // Récupère tous les sujets //
		for (var sInit = 0; sInit < sujetsInit.length; sInit++) { // Parcourt chaque sujet //
			sujetsOuverts[sujetsInit[sInit]] = true; // Ouvre le bloc sujet par défaut //
		} // Fin de l'initialisation //

		// Indique si tous les blocs sujets non vides sont ouverts //
		function tousSujetsOuverts(sujetsPresents) { // Sert au texte du bouton Tout replier / Tout ouvrir //
			for (var i = 0; i < sujetsPresents.length; i++) { // Parcourt les sujets visibles //
				if (!sujetsOuverts[sujetsPresents[i]]) { return false; } // Faux dès qu'un sujet est replié //
			} // Fin de la boucle //
			return sujetsPresents.length > 0; // Vrai si tous sont ouverts //
		} // Fin de tousSujetsOuverts //

		// Construit l'étiquette lecture seule du niveau Hydrogen de Gemini pour une tâche //
		function badgeNiveau(tache) { // Retourne le badge HTML du niveau Gemini //
			var nivId = tache.niveau || NIVEAU_PAR_TACHE[tache.id] || "rapide"; // Cherche le niveau de la tâche //
			var n = NIVEAUX_GEMINI[nivId] || NIVEAUX_GEMINI.rapide; // Récupère son libellé Hydrogen //
			return "<span class=\"qf-niveau\" title=\"" + esc(n.aide) + "\">" + esc(n.nom + " · " + n.modele) + "</span>"; // Badge informatif non modifiable //
		} // Fin de badgeNiveau //

		// Construit les 3 mini-badges résumant les 3 modes sur la ligne de tâche //
		function apercuModes(tache) { // Affiche Éco, Normal et Plein régime côte à côte //
			var html = "<div class=\"qf-mini-badges\">"; // Ouvre la rangée de mini-badges //
			for (var m = 0; m < MODES.length; m++) { // Parcourt les 3 modes //
				var mode = MODES[m]; // Mode courant //
				var cfg = lireCoupleMode(tache, mode.id); // Couple du mode //
				var actif = modeleActif(cfg); // Modèle actif (tient compte de la simulation quota) //
				var info = modelesParNom[actif] || { couleur: "#f2cc73" }; // Couleur du modèle //
				var icone = mode.nom.split(" ")[0]; // Icône du mode (🔋, ⚖️, 🚀) //
				html += "<span class=\"qf-mini-badge\" style=\"color:" + esc(info.couleur) + "\" title=\"" + esc(mode.nom + " : " + actif) + "\">" + esc(icone + " " + actif) + "</span>"; // Mini-badge coloré //
			} // Fin de la boucle modes //
			html += "</div>"; // Ferme la rangée //
			return html; // Retourne le HTML des badges //
		} // Fin de apercuModes //

		// Dessine toute l'interface de la maquette C dans racine //
		function dessiner() { // Reconstruit le HTML de la page Qui fait quoi //
			var ops = calculerOps(); // Calcule les changements actuels sur tous les modes //
			var maxCout = maxCoutMoyen(); // Calcule l'échelle des barres de coût //
			var sujets = listerSujets(); // Récupère les sujets à afficher //
			var sujetsPresents = []; // Liste des sujets contenant au moins une tâche //
			for (var sp = 0; sp < sujets.length; sp++) { // Filtre les sujets non vides //
				for (var jt = 0; jt < etat.length; jt++) { // Cherche une tâche du sujet //
					if (etat[jt].sujet === sujets[sp]) { sujetsPresents.push(sujets[sp]); break; } // Ajoute le sujet //
				} // Fin de la boucle tâches //
			} // Fin du filtre sujets //

			var html = "<div class=\"qf-boite\">"; // Ouvre le conteneur principal //

			html += "<div class=\"qf-haut\">"; // Ouvre la barre du haut //
			html += "<label class=\"qf-quota" + (quotaEpuise ? " qf-quota-on" : "") + "\">"; // Étiquette de l'interrupteur simulation //
			html += "<input type=\"checkbox\" class=\"qf-chk-quota\"" + (quotaEpuise ? " checked" : "") + ">"; // Case à cocher //
			html += "<span>Simuler : Gemini n'a plus de quota</span>"; // Libellé exact de la maquette //
			html += "</label>"; // Ferme l'étiquette //
			html += "<div class=\"qf-mention\">Les 3 modes (🔋 Éco, ⚖️ Normal, 🚀 Plein régime) sont réglables séparément.</div>"; // Rappel des 3 modes //
			html += "</div>"; // Ferme la barre du haut //

			html += "<div class=\"qf-legende\">"; // Ouvre la grille de légende des 4 modèles //
			for (var i = 0; i < modeles.length; i++) { // Parcourt chaque modèle //
				var mod = modeles[i]; // Infos du modèle //
				html += "<div class=\"qf-legende-item\">"; // Carte de légende //
				html += "<span class=\"qf-pastille\" style=\"color:" + esc(mod.couleur) + ";background:" + esc(mod.fond) + "\">● " + esc(mod.nom) + "</span>"; // Pastille colorée //
				html += "<div class=\"qf-phrase\">" + esc(mod.phrase) + "</div>"; // Phrase explicative //
				html += "</div>"; // Ferme la carte //
			} // Fin de la boucle modèles //
			html += "</div>"; // Ferme la légende des modèles //

			html += "<div class=\"qf-legende-gemini\">"; // Ouvre l'encadré lecture seule des niveaux Gemini //
			html += "<strong>Détail Gemini (Hydrogen, lecture seule) :</strong>"; // Titre de l'encadré //
			var clesNiv = Object.keys(NIVEAUX_GEMINI); // Liste des clés de niveaux //
			for (var nv = 0; nv < clesNiv.length; nv++) { // Parcourt rapide, précis, gros //
				var niv = NIVEAUX_GEMINI[clesNiv[nv]]; // Infos du niveau //
				html += "<span class=\"qf-niveau\" title=\"" + esc(niv.aide) + "\">● " + esc(niv.nom + " (" + niv.modele + ")") + "</span>"; // Étiquette Hydrogen //
			} // Fin de la boucle niveaux //
			html += "</div>"; // Ferme l'encadré Gemini //

			html += "<div class=\"qf-barre-sujets\">"; // Ouvre la barre avec le sélecteur de mode en haut //
			html += "<label class=\"qf-mode-select-label\">"; // Étiquette du sélecteur de mode //
			html += "<span>Mode affiché :</span>"; // Texte devant la liste //
			html += "<select class=\"qf-select qf-mode-select\" aria-label=\"Mode affiché\">"; // Liste déroulante des 3 modes //
			for (var m = 0; m < MODES.length; m++) { // Parcourt les 3 modes //
				var mode = MODES[m]; // Mode courant //
				var texteOpt = mode.nom + (mode.id === modeEnCours ? " (en cours)" : ""); // Indique le mode suivi par Claude //
				html += "<option value=\"" + esc(mode.id) + "\"" + (mode.id === modeOuvert ? " selected" : "") + ">" + esc(texteOpt) + "</option>"; // Option du mode //
			} // Fin de la boucle modes //
			html += "</select></label>"; // Ferme la liste déroulante et son label //
			html += "<button type=\"button\" class=\"bouton qf-tout-ouvrir\">" + (tousSujetsOuverts(sujetsPresents) ? "Tout replier" : "Tout ouvrir") + "</button>"; // Bouton Tout ouvrir / Tout replier //
			html += "</div>"; // Ferme la barre des sujets //

			html += "<div class=\"qf-sujets-liste\">"; // Ouvre la liste des blocs sujets //
			for (var s = 0; s < sujetsPresents.length; s++) { // Parcourt chaque sujet non vide //
				var sujet = sujetsPresents[s]; // Nom du sujet //
				var tachesSujet = []; // Tâches appartenant à ce sujet //
				for (var j = 0; j < etat.length; j++) { // Filtre les tâches du sujet //
					if (etat[j].sujet === sujet) { tachesSujet.push({ t: etat[j], idx: j }); } // Garde tâche et index //
				} // Fin du filtre //
				var estSujetOuvert = !!sujetsOuverts[sujet]; // Indique si le bloc sujet est déplié //
				var libelleNb = tachesSujet.length > 1 ? "tâches" : "tâche"; // Accord singulier/pluriel //

				html += "<div class=\"qf-sujet-bloc\">"; // Ouvre le bloc du sujet //
				html += "<button type=\"button\" class=\"qf-sujet-tete\" data-sujet=\"" + esc(sujet) + "\" aria-expanded=\"" + (estSujetOuvert ? "true" : "false") + "\">"; // En-tête cliquable du sujet //
				html += "<span>" + (estSujetOuvert ? "▾ " : "▸ ") + esc(sujet) + "</span>"; // Flèche et titre du sujet //
				html += "<span style=\"font-size:13px;color:var(--doux,#b9b0a0)\">" + esc(tachesSujet.length + " " + libelleNb) + "</span>"; // Nombre de tâches //
				html += "</button>"; // Ferme le bouton d'en-tête //

				if (estSujetOuvert) { // Affiche le tableau si le sujet est ouvert //
					html += "<div class=\"qf-table-wrap\"><table class=\"qf-table\">"; // Ouvre le tableau du sujet //
					html += "<thead><tr><th>Tâche</th><th>Qui fait</th><th>Remplaçant</th><th>3 modes</th></tr></thead><tbody>"; // En-têtes des 4 colonnes //

					for (var k = 0; k < tachesSujet.length; k++) { // Parcourt chaque tâche du sujet //
						var t = tachesSujet[k].t; // Tâche courante //
						var idxOrig = tachesSujet[k].idx; // Index dans base //
						var cur = lireCoupleMode(t, modeOuvert); // Répartition courante dans le mode sélectionné //
						var modifie = false; // Indique si la tâche a été modifiée dans au moins un mode //
						for (var cm = 0; cm < MODES.length; cm++) { // Vérifie les 3 modes //
							var cMod = lireCoupleMode(t, MODES[cm].id); // Valeur actuelle du mode //
							var oMod = lireCoupleMode(base[idxOrig], MODES[cm].id); // Valeur d'origine du mode //
							if (cMod.qui !== oMod.qui || cMod.remplacant !== oMod.remplacant) { modifie = true; break; } // Marque modifiée //
						} // Fin de la vérification //
						var actif = modeleActif(cur); // Modèle réellement actif dans le mode affiché //
						var remplace = estRemplace(cur); // Indique si le remplaçant prend le relais //
						var info = modelesParNom[actif] || { couleur: "#f2cc73" }; // Couleur du modèle actif //
						var listeRemp = ["aucun"].concat(nomsModeles.filter(function (n) { return n !== "Gemini" && n !== cur.qui; })); // Remplaçants possibles //
						var ouvert3 = !!detailsTaches[t.id]; // Indique si la fiche 3 modes est dépliée //

						html += "<tr class=\"qf-tache-row" + (modifie ? " qf-modifie" : "") + "\">"; // Ouvre la ligne de tâche //
						html += "<td><strong>" + esc(t.nom) + "</strong> " + badgeNiveau(t) + apercuModes(t); // Nom, niveau Hydrogen et 3 mini-badges //
						if (remplace) { // Affiche le relais si quota Gemini coupé //
							html += "<div class=\"qf-tag-relais\">Gemini sans quota → " + esc(actif) + "</div>"; // Tag relais //
						} else if (t.note) { // Sinon affiche la note éventuelle //
							html += "<div class=\"qf-note\">" + esc(t.note) + "</div>"; // Note échappée //
						} // Fin de la note //
						if ((t.nombre || 0) > 0) { // Affiche le coût moyen réel s'il existe //
							var pct = maxCout > 0 ? Math.min(100, Math.round((t.moyenne / maxCout) * 100)) : 0; // Pourcentage de la barre //
							var estCoutOuvert = !!coutsOuverts[t.id]; // État déplié du détail //
							var libTaches = t.nombre > 1 ? "tâches" : "tâche"; // Accord singulier/pluriel //
							html += "<button type=\"button\" class=\"qf-cout-btn\" style=\"margin-top:6px\" data-id=\"" + esc(t.id) + "\" aria-expanded=\"" + (estCoutOuvert ? "true" : "false") + "\">"; // Bouton coût //
							html += "<span class=\"qf-cout-ligne\"><span>" + esc(formaterJetons(t.moyenne) + " jetons (" + t.nombre + " " + libTaches + ")") + "</span><span>" + (estCoutOuvert ? "▾" : "▸") + "</span></span>"; // Résumé coût //
							html += "<span class=\"qf-barre-fond\"><span class=\"qf-barre-val\" style=\"width:" + pct + "%;background:" + esc(info.couleur) + "\"></span></span>"; // Barre //
							html += "</button>"; // Ferme le bouton coût //
							if (estCoutOuvert && Array.isArray(t.recents) && t.recents.length > 0) { // Détail des 3 dernières mesures //
								html += "<ul class=\"qf-recents\">"; // Liste des mesures //
								for (var r = 0; r < t.recents.length; r++) { // Parcourt les mesures récentes //
									var rec = t.recents[r]; // Mesure courante //
									html += "<li><span>" + esc(rec.date || "?") + "</span><strong>" + esc(formaterJetons(rec.total) + " jetons") + "</strong></li>"; // Date et jetons //
								} // Fin de la boucle //
								html += "</ul>"; // Ferme la liste //
							} // Fin du test coût déplié //
						} // Fin du test nombre //
						html += "</td>"; // Ferme la cellule Tâche //

						html += "<td data-label=\"Qui fait\">"; // Cellule liste « Qui fait » //
						html += "<select class=\"qf-select qf-sel-qui\" data-id=\"" + esc(t.id) + "\" data-mode=\"" + esc(modeOuvert) + "\" aria-label=\"Qui fait " + esc(t.nom) + " (" + esc(libelleMode(modeOuvert)) + ")\" style=\"border-color:" + esc(info.couleur) + ";color:" + esc(info.couleur) + "\">"; // Sélecteur du modèle principal //
						html += optionsSelect(nomsModeles, cur.qui) + "</select></td>"; // Options des modèles //

						html += "<td data-label=\"Remplaçant\">"; // Cellule liste « Remplaçant » //
						html += "<select class=\"qf-select qf-sel-remp\" data-id=\"" + esc(t.id) + "\" data-mode=\"" + esc(modeOuvert) + "\" aria-label=\"Remplaçant pour " + esc(t.nom) + " (" + esc(libelleMode(modeOuvert)) + ")\">"; // Sélecteur du remplaçant //
						html += optionsSelect(listeRemp, cur.remplacant) + "</select></td>"; // Options de remplaçant //

						html += "<td data-label=\"3 modes\">"; // Cellule bouton « Régler 3 modes » //
						html += "<button type=\"button\" class=\"bouton qf-detail-btn\" data-id=\"" + esc(t.id) + "\" aria-expanded=\"" + (ouvert3 ? "true" : "false") + "\">" + (ouvert3 ? "Fermer" : "Régler 3 modes") + "</button>"; // Bouton pour déplier les 3 réglages //
						html += "</td></tr>"; // Ferme la cellule et la ligne //

						if (ouvert3) { // Panneau déplié pour régler les 3 modes côte à côte //
							html += "<tr class=\"qf-ligne-details\"><td colspan=\"4\"><div class=\"qf-grille-3\">"; // Ouvre la grille des 3 modes //
							for (var dm = 0; dm < MODES.length; dm++) { // Parcourt Éco, Normal, Plein régime //
								var mObj = MODES[dm]; // Infos du mode //
								var cMode = lireCoupleMode(t, mObj.id); // Couple actuel dans ce mode //
								var aMode = modeleActif(cMode); // Modèle actif dans ce mode //
								var infMode = modelesParNom[aMode] || { couleur: "#f2cc73" }; // Couleur du modèle actif //
								var rempMode = ["aucun"].concat(nomsModeles.filter(function (n) { return n !== "Gemini" && n !== cMode.qui; })); // Remplaçants permis pour ce mode //
								html += "<div class=\"qf-carte-mode\">"; // Ouvre la carte du mode //
								html += "<strong>" + esc(mObj.nom) + "</strong>"; // Titre du mode //
								html += "<div class=\"qf-mini-ligne\"><span>Qui :</span><select class=\"qf-select qf-sel-qui\" data-id=\"" + esc(t.id) + "\" data-mode=\"" + esc(mObj.id) + "\" aria-label=\"Qui fait " + esc(t.nom) + " en " + esc(mObj.nom) + "\" style=\"border-color:" + esc(infMode.couleur) + ";color:" + esc(infMode.couleur) + "\">" + optionsSelect(nomsModeles, cMode.qui) + "</select></div>"; // Select Qui du mode //
								html += "<div class=\"qf-mini-ligne\"><span>Rempl. :</span><select class=\"qf-select qf-sel-remp\" data-id=\"" + esc(t.id) + "\" data-mode=\"" + esc(mObj.id) + "\" aria-label=\"Remplaçant pour " + esc(t.nom) + " en " + esc(mObj.nom) + "\">" + optionsSelect(rempMode, cMode.remplacant) + "</select></div>"; // Select Remplaçant du mode //
								html += "</div>"; // Ferme la carte du mode //
							} // Fin de la boucle 3 modes //
							html += "</div></td></tr>"; // Ferme la grille et la ligne dépliée //
						} // Fin du panneau 3 modes //
					} // Fin de la boucle tâches //
					html += "</tbody></table></div>"; // Ferme le tableau //
				} // Fin du test sujet ouvert //
				html += "</div>"; // Ferme le bloc sujet //
			} // Fin de la boucle sujets //
			html += "</div>"; // Ferme la liste des sujets //

			html += "<div class=\"qf-bas\">"; // Ouvre la zone des changements et actions //
			if (ops.length > 0) { // Affiche les changements en phrases //
				html += "<div><strong>Changements prêts à envoyer (" + ops.length + ") :</strong></div>"; // Titre du résumé //
				html += "<ul class=\"qf-changements\">"; // Liste à puces des phrases //
				for (var c = 0; c < ops.length; c++) { // Parcourt chaque opération //
					html += "<li>" + esc(ops[c].dit) + "</li>"; // Phrase échappée avec son mode //
				} // Fin de la boucle ops //
				html += "</ul>"; // Ferme la liste //
			} else { // Aucun changement en cours //
				html += "<div class=\"qf-phrase\" style=\"margin-top:0\">Aucun changement par rapport au tableau actuel.</div>"; // Message neutre //
			} // Fin du test ops //

			html += "<div class=\"qf-actions\">"; // Ouvre la rangée des boutons //
			html += "<button type=\"button\" class=\"bouton qf-btn-resume\">Voir le résumé des changements</button>"; // Bouton pour afficher le résumé avant envoi //
			html += "<button type=\"button\" class=\"bouton or qf-btn-envoyer\"" + (ops.length === 0 || envoiEnCours ? " disabled" : "") + ">Envoyer à Claude</button>"; // Bouton principal grisé si vide //
			html += "<button type=\"button\" class=\"bouton qf-btn-annuler" + (confirmationAnnuler ? " qf-btn-danger" : "") + "\"" + (ops.length === 0 || envoiEnCours ? " disabled" : "") + ">" + (confirmationAnnuler ? "Cliquer encore pour confirmer" : "Tout annuler") + "</button>"; // Bouton de réinitialisation avec confirmation en 2 clics //
			html += "</div>"; // Ferme la rangée des boutons //

			html += "<div class=\"qf-resume" + (resumeVisible ? " qf-visible" : "") + "\" aria-live=\"polite\">"; // Zone de résumé pliable //
			if (ops.length > 0) { // Contenu quand il y a des modifications //
				html += "<strong>Résumé des changements avant envoi (" + ops.length + ") :</strong><br>"; // Titre du résumé //
				html += ops.map(function (o) { return "• " + esc(o.dit); }).join("<br>"); // Liste des changements //
			} else { // Contenu quand il n'y a aucune modification //
				html += "<strong>Aucun changement</strong> par rapport au tableau actuel."; // Message neutre //
			} // Fin du test résumé //
			html += "</div>"; // Ferme la zone de résumé //

			html += "<div class=\"qf-statut" + (typeStatut ? " " + typeStatut : "") + "\" aria-live=\"polite\">" + esc(messageStatut) + "</div>"; // Zone de statut //
			html += "</div></div>"; // Ferme qf-bas et qf-boite //

			racine.innerHTML = html; // Insère le HTML dans le conteneur //

			// Branche l'interrupteur simulation quota Gemini //
			var chk = racine.querySelector(".qf-chk-quota"); // Récupère la case à cocher //
			if (chk) { // Si présente //
				chk.addEventListener("change", function () { // Sur changement d'état //
					quotaEpuise = !!chk.checked; // Met à jour la simulation locale (rien n'est envoyé) //
					dessiner(); // Redessine le tableau et les badges //
				}); // Fin du listener //
			} // Fin du test chk //

			// Branche le sélecteur de mode en haut //
			var selMode = racine.querySelector(".qf-mode-select"); // Récupère le select du mode affiché //
			if (selMode) { // Si présent //
				selMode.addEventListener("change", function () { // Sur changement de mode //
					var cible = selMode.value; // Lit le mode choisi //
					if (!estModeValide(cible) || cible === modeOuvert) { return; } // Ignore si invalide ou identique //
					modeChoisiManuellement = true; // Mémorise le choix manuel //
					modeOuvert = cible; // Change le mode affiché //
					dessiner(); // Redessine le tableau //
				}); // Fin du listener //
			} // Fin du test selMode //

			// Branche le bouton « Tout ouvrir » / « Tout replier » //
			var btnTout = racine.querySelector(".qf-tout-ouvrir"); // Récupère le bouton //
			if (btnTout) { // Si présent //
				btnTout.addEventListener("click", function () { // Sur clic //
					var cible = !tousSujetsOuverts(sujetsPresents); // Inverse l'état global //
					for (var i = 0; i < sujetsPresents.length; i++) { // Parcourt les sujets //
						sujetsOuverts[sujetsPresents[i]] = cible; // Ouvre ou replie chaque sujet //
					} // Fin de la boucle //
					dessiner(); // Redessine l'interface //
				}); // Fin du listener //
			} // Fin du test btnTout //

			// Branche les en-têtes cliquables des sujets //
			racine.querySelectorAll(".qf-sujet-tete").forEach(function (btn) { // Parcourt chaque en-tête de sujet //
				btn.addEventListener("click", function () { // Sur clic //
					var sujetClique = btn.dataset.sujet; // Lit le nom du sujet //
					sujetsOuverts[sujetClique] = !sujetsOuverts[sujetClique]; // Inverse l'état ouvert/fermé //
					dessiner(); // Redessine l'interface //
				}); // Fin du listener //
			}); // Fin de la boucle sujets //

			// Branche les boutons « Régler 3 modes » //
			racine.querySelectorAll(".qf-detail-btn").forEach(function (btn) { // Parcourt chaque bouton 3 modes //
				btn.addEventListener("click", function () { // Sur clic //
					var id = btn.dataset.id; // Identifiant de la tâche //
					detailsTaches[id] = !detailsTaches[id]; // Ouvre ou ferme la fiche 3 modes //
					dessiner(); // Redessine l'interface //
				}); // Fin du listener //
			}); // Fin de la boucle detail-btn //

			// Branche les sélecteurs « Qui fait » (ligne principale et fiche 3 modes) //
			racine.querySelectorAll(".qf-sel-qui").forEach(function (sel) { // Parcourt chaque select qui //
				sel.addEventListener("change", function () { // Sur choix d'un modèle //
					var tache = etat.find(function (x) { return x.id === sel.dataset.id; }); // Trouve la tâche //
					var modeCible = sel.dataset.mode || modeOuvert; // Lit le mode ciblé //
					if (!tache || !estModeValide(modeCible)) { return; } // Sécurité si introuvable //
					var cur = lireCoupleMode(tache, modeCible); // Lit le remplaçant actuel de ce mode //
					ecrireCoupleMode(tache, modeCible, sel.value, cur.remplacant); // Applique le nouveau modèle dans le mode //
					messageStatut = ""; // Efface l'ancien message de statut //
					typeStatut = ""; // Réinitialise la classe de statut //
					ecrireBrouillon(extraireBrouillon()); // Sauvegarde le brouillon //
					dessiner(); // Redessine l'interface //
				}); // Fin du listener //
			}); // Fin de la boucle sel-qui //

			// Branche les sélecteurs « Remplaçant » (ligne principale et fiche 3 modes) //
			racine.querySelectorAll(".qf-sel-remp").forEach(function (sel) { // Parcourt chaque select remplaçant //
				sel.addEventListener("change", function () { // Sur choix d'un remplaçant //
					var tache = etat.find(function (x) { return x.id === sel.dataset.id; }); // Trouve la tâche //
					var modeCible = sel.dataset.mode || modeOuvert; // Lit le mode ciblé //
					if (!tache || !estModeValide(modeCible)) { return; } // Sécurité si introuvable //
					var cur = lireCoupleMode(tache, modeCible); // Lit le modèle principal actuel de ce mode //
					ecrireCoupleMode(tache, modeCible, cur.qui, sel.value); // Applique le remplaçant dans le mode //
					messageStatut = ""; // Efface l'ancien message de statut //
					typeStatut = ""; // Réinitialise la classe de statut //
					ecrireBrouillon(extraireBrouillon()); // Sauvegarde le brouillon //
					dessiner(); // Redessine l'interface //
				}); // Fin du listener //
			}); // Fin de la boucle sel-remp //

			// Branche les boutons de coût moyen pour déplier les 3 dernières tâches //
			racine.querySelectorAll(".qf-cout-btn").forEach(function (btn) { // Parcourt chaque bouton coût //
				btn.addEventListener("click", function () { // Sur clic ou toucher //
					var id = btn.dataset.id; // Identifiant de la tâche //
					coutsOuverts[id] = !coutsOuverts[id]; // Inverse l'état ouvert/fermé //
					dessiner(); // Redessine pour afficher ou cacher la liste //
				}); // Fin du listener //
			}); // Fin de la boucle cout-btn //

			// Branche le bouton « Voir le résumé des changements » //
			var btnResume = racine.querySelector(".qf-btn-resume"); // Récupère le bouton résumé //
			if (btnResume) { // Si présent //
				btnResume.addEventListener("click", function () { // Sur clic //
					resumeVisible = !resumeVisible; // Bascule l'affichage du résumé //
					dessiner(); // Redessine pour montrer ou masquer la zone //
				}); // Fin du listener //
			} // Fin du test btnResume //

			// Branche le bouton « Tout annuler » avec confirmation en 2 clics (sans confirm()) //
			var btnAnnuler = racine.querySelector(".qf-btn-annuler"); // Récupère le bouton annuler //
			if (btnAnnuler) { // Si présent //
				btnAnnuler.addEventListener("click", function () { // Sur clic //
					if (!confirmationAnnuler) { // Premier clic : demande une confirmation sur le bouton //
						confirmationAnnuler = true; // Active l'attente du second clic //
						clearTimeout(minuteurAnnuler); // Nettoie un éventuel ancien minuteur //
						minuteurAnnuler = setTimeout(function () { // Annule la demande après 3,5 secondes //
							confirmationAnnuler = false; // Revient à l'état normal //
							dessiner(); // Met à jour le texte du bouton //
						}, 3500); // Délai de 3,5 s //
						dessiner(); // Affiche « Cliquer encore pour confirmer » //
						return; // Attend le deuxième clic //
					} // Fin du premier clic //
					clearTimeout(minuteurAnnuler); // Deuxième clic : annule le minuteur //
					confirmationAnnuler = false; // Réinitialise l'état de confirmation //
					etat = copierTaches(base); // Remet toutes les tâches à l'état de référence //
					ecrireBrouillon({}); // Efface le brouillon localStorage //
					resumeVisible = false; // Masque le résumé //
					messageStatut = ""; // Efface le statut //
					typeStatut = ""; // Réinitialise la classe de statut //
					dessiner(); // Redessine l'interface //
				}); // Fin du listener //
			} // Fin du test btnAnnuler //

			// Branche le bouton « Envoyer à Claude » //
			var btnEnvoyer = racine.querySelector(".qf-btn-envoyer"); // Récupère le bouton envoyer //
			if (btnEnvoyer) { // Si présent //
				btnEnvoyer.addEventListener("click", function () { // Sur clic //
					var opsAEnvoyer = calculerOps(); // Calcule les opérations à envoyer avec leur mode //
					if (opsAEnvoyer.length === 0 || envoiEnCours) { return; } // Ignore si vide ou déjà en cours //
					if (!envoyerFn) { // Si aucune fonction d'envoi n'est branchée //
						messageStatut = "Enregistrement indisponible ici : tes choix restent gardés dans ce navigateur."; // Message clair //
						typeStatut = "qf-err"; // Couleur d'erreur //
						dessiner(); // Met à jour le message //
						return; // Arrête ici //
					} // Fin du test envoyerFn //
					envoiEnCours = true; // Verrouille pendant l'envoi //
					messageStatut = "Envoi en cours…"; // Indique la progression //
					typeStatut = ""; // Classe neutre //
					dessiner(); // Met à jour l'interface //
					Promise.resolve(envoyerFn(opsAEnvoyer)).then(function () { // Envoie et attend la confirmation //
						envoiEnCours = false; // Déverrouille //
						appliquerOpsSurBase(base, opsAEnvoyer); // Considère ces choix comme envoyés en attendant la synchro //
						etat = copierTaches(base); // Aligne l'état affiché //
						ecrireBrouillon({}); // Efface le brouillon seulement après succès //
						resumeVisible = false; // Masque le résumé //
						confirmationAnnuler = false; // Réinitialise le bouton annuler //
						messageStatut = "✓ Envoyé : Claude suivra ce tableau à partir de sa prochaine séance."; // Message de succès //
						typeStatut = "qf-ok"; // Couleur verte //
						dessiner(); // Redessine l'interface //
					}).catch(function () { // En cas d'échec réseau ou base absente //
						envoiEnCours = false; // Déverrouille //
						messageStatut = "Envoi impossible : tes changements sont gardés ici sans rien perdre, réessaie plus tard."; // Message d'échec clair //
						typeStatut = "qf-err"; // Couleur d'erreur //
						dessiner(); // Redessine en gardant tout l'état et le brouillon //
					}); // Fin de la promesse //
				}); // Fin du listener //
			} // Fin du test btnEnvoyer //
		} // Fin de dessiner //

		// Synchronise modeEnCours avec #mode-travail (peuplé juste après monterQuifait ou lors d'un clic) //
		function synchroniserModeDom() { // Met à jour le mode en cours depuis la page //
			var nouveau = lireModeDom(); // Lit le mode actif dans #mode-travail //
			if (!nouveau || nouveau === modeEnCours) { return; } // Ne fait rien si inchangé //
			modeEnCours = nouveau; // Enregistre le nouveau mode en cours //
			if (!modeChoisiManuellement) { // Si l'utilisateur n'a pas encore changé le sélecteur //
				modeOuvert = nouveau; // Ouvre le mode en cours //
			} // Fin du test manuel //
			dessiner(); // Met à jour le sélecteur //
		} // Fin de synchroniserModeDom //

		if (typeof document !== "undefined") { // Si exécuté dans un navigateur //
			var blocModeDom = document.getElementById("mode-travail"); // Repère le bloc des boutons de mode //
			if (blocModeDom && typeof MutationObserver !== "undefined") { // Observe les changements de #mode-travail //
				var observateur = new MutationObserver(synchroniserModeDom); // Crée l'observateur DOM //
				observateur.observe(blocModeDom, { childList: true, subtree: true, attributes: true, attributeFilter: ["class"] }); // Surveille création et changement de classe //
			} // Fin du test observateur //
			if (typeof setTimeout === "function") { // Vérification différée après le montage synchrone de la page //
				setTimeout(synchroniserModeDom, 0); // Lit #mode-travail dès la fin du script initial //
			} // Fin du test setTimeout //
		} // Fin du test document //

		appliquerBrouillonSur(etat, lireBrouillon()); // Restaure un éventuel brouillon au montage //
		dessiner(); // Premier affichage au chargement //

		// Retourne l'API externe pour synchroniser les notes en attente //
		return { // Objet retourné par monterQuifait //
			montrerEnAttente: function (ops) { // Applique les opérations déjà envoyées non lues //
				var brouillon = extraireBrouillon(); // Sauve les changements locaux pas encore envoyés //
				base = copierTaches(sourceTaches); // Repart des données brutes du JSON //
				appliquerOpsSurBase(base, Array.isArray(ops) ? ops : []); // Applique les opérations en attente //
				etat = copierTaches(base); // Prépare le nouvel état modifiable //
				appliquerBrouillonSur(etat, brouillon); // Réapplique le brouillon local par-dessus //
				dessiner(); // Met à jour l'affichage //
			} // Fin de montrerEnAttente //
		}; // Fin de l'objet retourné //
	} // Fin de monterQuifait //

	if (typeof window !== "undefined") { // Expose dans le navigateur sur window //
		window.monterQuifait = monterQuifait; // Attache la fonction publique //
	} // Fin du test window //
	if (typeof module !== "undefined" && module.exports) { // Expose pour les vérifications Node.js //
		module.exports = { monterQuifait: monterQuifait }; // Exporte la fonction //
	} // Fin du test module //
})(); // Fin de la fonction anonyme //
