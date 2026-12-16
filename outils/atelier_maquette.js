// Script interactif des trois maquettes de l'Atelier Odyssey //
(function () { // Démarre une fonction anonyme pour isoler le code du reste de la page //
	"use strict"; // Active le mode strict pour éviter les erreurs silencieuses //

	// Table des couleurs officielles pour chaque élément du jeu //
	var COULEURS_ELEMENTS = { // Associe chaque nom d'élément à sa couleur hexadécimale //
		"Feu": "#ff8a5c", // Couleur orange chaud pour l'élément Feu //
		"Plante": "#7ed06a", // Couleur verte pour l'élément Plante //
		"Eau": "#6ab8ff", // Couleur bleue pour l'élément Eau //
		"Foudre": "#ffe066", // Couleur jaune vif pour l'élément Foudre //
		"Terre": "#d3a06a", // Couleur ocre pour l'élément Terre //
		"Lumière": "#fff0b0", // Couleur dorée claire pour l'élément Lumière //
		"Ténèbres": "#b99aff", // Couleur violette pour l'élément Ténèbres //
		"Neutre": "#c4bba9" // Couleur beige neutre pour l'élément Neutre //
	}; // Fin de la table des couleurs //

	// Liste ordonnée des éléments disponibles dans les menus //
	var LISTE_ELEMENTS = ["Neutre", "Feu", "Eau", "Plante", "Terre", "Foudre", "Lumière", "Ténèbres"]; // Ordre d'affichage des éléments //

	// Définition des trois groupes de personnages pour les onglets de filtre //
	var GROUPES = [ // Liste des filtres disponibles en haut de l'Atelier //
		{ cle: "jouable", label: "Jouables" }, // Premier onglet pour les personnages jouables //
		{ cle: "monstre", label: "Monstres" }, // Deuxième onglet pour les monstres //
		{ cle: "non jouable", label: "Non jouables" } // Troisième onglet pour les personnages non jouables //
	]; // Fin de la liste des groupes //

	// Liste des caractéristiques numériques modifiables sur chaque fiche //
	var STATS = [ // Chaque entrée relie la clé JSON au libellé en français //
		{ cle: "pv", label: "Vie" }, // Points de vie du personnage //
		{ cle: "pm", label: "Magie" }, // Points de magie du personnage //
		{ cle: "force", label: "Force" }, // Puissance des attaques neutres //
		{ cle: "defense", label: "Défense" }, // Réduction des attaques neutres reçues //
		{ cle: "esprit", label: "Esprit" }, // Puissance des attaques élémentaires //
		{ cle: "resistance", label: "Résistance" }, // Réduction des attaques élémentaires reçues //
		{ cle: "vitesse", label: "Vitesse" } // Ordre d'action en combat //
	]; // Fin de la liste des caractéristiques //

	// Liste des effets possibles sur une attaque //
	var EFFETS = [ // Options du menu déroulant d'effet d'attaque //
		{ valeur: "", label: "Aucun" }, // Valeur vide correspondant à null //
		{ valeur: "poison", label: "Poison" }, // Effet d'empoisonnement //
		{ valeur: "brulure", label: "Brûlure" } // Effet de brûlure //
	]; // Fin de la liste des effets //

	// Crée une copie profonde et indépendante d'un objet de données //
	function copierProfond(objet) { // Duplique les données sans partager de référence //
		return JSON.parse(JSON.stringify(objet || { elements: [], attaques: [], personnages: [] })); // Sérialise puis désérialise proprement //
	} // Fin de copierProfond //

	// Raccourci sûr pour créer un élément DOM avec classe et texte //
	function creerEl(balise, classe, texte) { // Fabrique un nœud HTML sans jamais passer par innerHTML //
		var el = document.createElement(balise); // Crée l'élément demandé //
		if (classe) { // Vérifie si une classe CSS est fournie //
			el.className = classe; // Applique la classe CSS //
		} // Fin de la condition sur la classe //
		if (texte !== undefined && texte !== null) { // Vérifie si un texte est fourni //
			el.textContent = String(texte); // Écrit le texte en toute sécurité //
		} // Fin de la condition sur le texte //
		return el; // Retourne l'élément prêt à être inséré //
	} // Fin de creerEl //

	// Retourne la couleur d'un élément ou la couleur Neutre par défaut //
	function couleurElement(nomElem) { // Trouve la couleur associée à un nom d'élément //
		return COULEURS_ELEMENTS[nomElem] || COULEURS_ELEMENTS["Neutre"]; // Renvoie la couleur trouvée ou Neutre //
	} // Fin de couleurElement //

	// Crée une pastille ronde colorée pour un élément //
	function creerPastille(nomElem) { // Fabrique le petit rond de couleur de l'élément //
		var pastille = creerEl("span", "at-pastille"); // Crée le span de la pastille //
		pastille.style.backgroundColor = couleurElement(nomElem); // Applique la couleur de l'élément //
		pastille.setAttribute("aria-hidden", "true"); // Cache la pastille décorative aux lecteurs d'écran //
		return pastille; // Retourne la pastille prête //
	} // Fin de creerPastille //

	// Crée un conteneur d'image pixelisée ou une initiale si l'image est absente //
	function creerBoiteImage(perso, classeBoite) { // Construit le cadre d'image d'un personnage //
		var boite = creerEl("div", classeBoite); // Crée le conteneur de l'image //
		if (perso && perso.img) { // Vérifie si le personnage possède un chemin d'image //
			var img = document.createElement("img"); // Crée la balise image //
			img.src = perso.img; // Assigne le chemin de l'image //
			img.alt = perso.nom || ""; // Ajoute un texte alternatif sûr //
			boite.appendChild(img); // Insère l'image dans son cadre //
		} else { // Cas où aucune image n'est définie //
			var initiale = (perso && perso.nom ? perso.nom.charAt(0).toUpperCase() : "?"); // Prend la première lettre du nom //
			boite.textContent = initiale; // Affiche l'initiale en remplacement //
		} // Fin de la condition sur l'image //
		return boite; // Retourne le cadre prêt //
	} // Fin de creerBoiteImage //

	// Cherche un objet dans un tableau par sa propriété cle //
	function trouverParCle(tableau, cle) { // Recherche un personnage ou une attaque par son identifiant //
		if (!tableau) { // Vérifie que le tableau existe //
			return null; // Retourne null si le tableau est absent //
		} // Fin de la vérification du tableau //
		for (var i = 0; i < tableau.length; i++) { // Parcourt chaque élément du tableau //
			if (tableau[i].cle === cle) { // Compare la clé avec celle recherchée //
				return tableau[i]; // Retourne l'élément trouvé //
			} // Fin de la comparaison //
		} // Fin de la boucle //
		return null; // Retourne null si rien n'a été trouvé //
	} // Fin de trouverParCle //

	// Formate une valeur pour l'affichage lisible dans les changements //
	function formaterValeur(val) { // Transforme une valeur brute en texte compréhensible par Issouf //
		if (val === null || val === undefined || val === "") { // Cas d'une valeur vide ou non définie //
			return "à définir"; // Texte clair pour une case vide //
		} // Fin de la condition vide //
		if (val === true) { // Cas d'un booléen vrai //
			return "oui"; // Texte français pour vrai //
		} // Fin de la condition vrai //
		if (val === false) { // Cas d'un booléen faux //
			return "non"; // Texte français pour faux //
		} // Fin de la condition faux //
		if (val === "brulure") { // Cas de l'effet brûlure sans accent dans les données //
			return "brûlure"; // Texte avec accent pour l'affichage //
		} // Fin de la condition brûlure //
		return String(val); // Convertit tout autre valeur en chaîne //
	} // Fin de formaterValeur //

	// Calcule les dégâts d'une attaque entre deux personnages selon la formule officielle //
	function calculerDegats(attaquant, defenseur, attaque, elements) { // Retourne un objet avec les dégâts et le nombre de coups //
		var elemAtt = attaque.element || "Neutre"; // Utilise Neutre si l'élément de l'attaque est vide //
		var estNeutre = (elemAtt === "Neutre"); // Détermine si l'attaque utilise la Force ou l'Esprit //
		if (attaque.puissance === null || attaque.puissance === undefined) { // Vérifie que la puissance est renseignée //
			return { erreur: "il manque la Puissance" }; // Signale le chiffre manquant //
		} // Fin de la vérification de puissance //
		var statOff = estNeutre ? attaquant.force : attaquant.esprit; // Choisit Force pour Neutre, sinon Esprit //
		var nomOff = estNeutre ? "la Force" : "l'Esprit"; // Libellé du chiffre offensif en cas d'oubli //
		if (statOff === null || statOff === undefined) { // Vérifie que la stat offensive existe //
			return { erreur: "il manque " + nomOff }; // Signale le chiffre manquant //
		} // Fin de la vérification offensive //
		var statDef = estNeutre ? defenseur.defense : defenseur.resistance; // Choisit Défense pour Neutre, sinon Résistance //
		var nomDef = estNeutre ? "la Défense" : "la Résistance"; // Libellé du chiffre défensif en cas d'oubli //
		if (statDef === null || statDef === undefined) { // Vérifie que la stat défensive existe //
			return { erreur: "il manque " + nomDef }; // Signale le chiffre manquant //
		} // Fin de la vérification défensive //
		var base = Number(attaque.puissance) + Number(statOff) - Number(statDef) * 0.5; // Calcule les dégâts de base avant élément //
		var mult = 1; // Initialise le multiplicateur élémentaire à 1 //
		var elemDef = defenseur.element || "Neutre"; // Récupère l'élément du défenseur //
		var infoElem = trouverParCle(elements, elemAtt) || null; // Cherche par nom si pas de clé //
		if (!infoElem && elements) { // Recherche par propriété nom dans le tableau elements //
			for (var i = 0; i < elements.length; i++) { // Parcourt tous les éléments définis //
				if (elements[i].nom === elemAtt) { // Compare le nom de l'élément //
					infoElem = elements[i]; // Mémorise la fiche de l'élément //
					break; // Sort de la boucle dès qu'il est trouvé //
				} // Fin de la comparaison //
			} // Fin de la boucle sur les éléments //
		} // Fin de la recherche d'élément //
		if (infoElem) { // Vérifie si les forces et faiblesses de l'élément existent //
			if (infoElem.fort_contre && infoElem.fort_contre.indexOf(elemDef) !== -1) { // Teste si l'élément est fort contre l'adversaire //
				mult = 2; // Double les dégâts en cas d'avantage //
			} else if (infoElem.faible_contre && infoElem.faible_contre.indexOf(elemDef) !== -1) { // Teste si l'élément est faible contre l'adversaire //
				mult = 0.5; // Divise les dégâts par deux en cas de faiblesse //
			} // Fin du test de faiblesse //
		} // Fin du calcul de multiplicateur //
		var degats = Math.max(1, Math.round(base * mult)); // Arrondit le résultat avec un minimum de 1 dégât //
		var coupsTexte = ""; // Prépare le texte du nombre de coups pour gagner //
		if (defenseur.pv === null || defenseur.pv === undefined || defenseur.pv <= 0) { // Vérifie la présence des points de vie adverses //
			coupsTexte = "il manque la Vie"; // Indique que la Vie manque pour compter les coups //
		} else { // Cas où la Vie adverse est valide //
			var coups = Math.ceil(Number(defenseur.pv) / degats); // Calcule le nombre de coups nécessaires //
			coupsTexte = coups + (coups > 1 ? " coups" : " coup"); // Formate le singulier ou le pluriel //
		} // Fin de la vérification de Vie //
		return { degats: degats, coupsTexte: coupsTexte, mult: mult }; // Retourne le résultat complet du calcul //
	} // Fin de calculerDegats //

	// Génère une clé unique pour un nouveau personnage ou une nouvelle attaque //
	function genererCleUnique(tableau, prefixe) { // Crée un identifiant qui n'existe pas encore //
		var index = 1; // Commence la numérotation à 1 //
		while (trouverParCle(tableau, prefixe + "_" + index)) { // Vérifie si la clé existe déjà //
			index++; // Passe au numéro suivant //
		} // Fin de la boucle de vérification //
		return prefixe + "_" + index; // Retourne la clé disponible //
	} // Fin de genererCleUnique //

	// Compare l'état courant à la copie intacte et liste tous les changements //
	function calculerChangements(initial, etat) { // Construit la liste des différences pour la barre du bas //
		var liste = []; // Prépare le tableau des changements //
		var champsPerso = [ // Champs simples surveillés sur chaque personnage //
			{ cle: "nom", label: "Nom" }, // Nom du personnage //
			{ cle: "histoire", label: "Histoire" }, // Histoire du personnage //
			{ cle: "element", label: "Élément" }, // Élément du personnage //
			{ cle: "pv", label: "Vie" }, // Points de vie //
			{ cle: "pm", label: "Magie" }, // Points de magie //
			{ cle: "force", label: "Force" }, // Statistique Force //
			{ cle: "defense", label: "Défense" }, // Statistique Défense //
			{ cle: "esprit", label: "Esprit" }, // Statistique Esprit //
			{ cle: "resistance", label: "Résistance" }, // Statistique Résistance //
			{ cle: "vitesse", label: "Vitesse" } // Statistique Vitesse //
		]; // Fin de la liste des champs de personnage //

		for (var i = 0; i < etat.personnages.length; i++) { // Parcourt chaque personnage actuel //
			var pAct = etat.personnages[i]; // Personnage dans l'état modifié //
			var pInit = trouverParCle(initial.personnages, pAct.cle); // Personnage correspondant dans la copie intacte //
			if (!pInit) { // Cas d'un personnage créé par l'utilisateur //
				liste.push({ // Ajoute une ligne pour ce nouveau personnage //
					texte: (pAct.nom || "Nouveau personnage") + " : ajouté", // Description simple de l'ajout //
					annuler: (function (clePerso) { // Capture la clé pour le bouton Annuler //
						return function () { // Fonction exécutée au clic sur Annuler //
							etat.personnages = etat.personnages.filter(function (p) { return p.cle !== clePerso; }); // Retire le personnage ajouté //
						}; // Fin de la fonction d'annulation //
					})(pAct.cle) // Passe la clé courante //
				}); // Fin de l'ajout à la liste //
				continue; // Passe au personnage suivant //
			} // Fin du cas nouveau personnage //

			var nomAffiche = pAct.nom || pInit.nom || pAct.cle; // Nom utilisé dans le libellé du changement //
			for (var c = 0; c < champsPerso.length; c++) { // Parcourt chaque champ surveillé //
				var ch = champsPerso[c]; // Descripteur du champ courant //
				var vInit = pInit[ch.cle] === undefined ? null : pInit[ch.cle]; // Normalise la valeur initiale //
				var vAct = pAct[ch.cle] === undefined ? null : pAct[ch.cle]; // Normalise la valeur actuelle //
				if (vInit !== vAct) { // Vérifie si la valeur a changé par rapport au départ //
					liste.push({ // Ajoute ce changement à la liste //
						texte: nomAffiche + " : " + ch.label + " " + formaterValeur(vInit) + " → " + formaterValeur(vAct), // Phrase lisible par Issouf //
						annuler: (function (perso, cleChamp, valOrig) { // Capture les références pour Annuler //
							return function () { // Fonction exécutée au clic sur Annuler //
								perso[cleChamp] = valOrig; // Restaure la valeur d'origine //
							}; // Fin de la fonction d'annulation //
						})(pAct, ch.cle, vInit) // Passe le personnage, le champ et la valeur d'origine //
					}); // Fin de l'ajout du changement //
				} // Fin de la comparaison des valeurs //
			} // Fin de la boucle sur les champs //

			var attInit = pInit.attaques || []; // Liste initiale des attaques du personnage //
			var attAct = pAct.attaques || []; // Liste actuelle des attaques du personnage //
			for (var a1 = 0; a1 < attAct.length; a1++) { // Cherche les attaques ajoutées au personnage //
				var cleAjout = attAct[a1]; // Clé de l'attaque présente actuellement //
				if (attInit.indexOf(cleAjout) === -1) { // Vérifie si elle était absente au départ //
					var objAjout = trouverParCle(etat.attaques, cleAjout); // Cherche les détails de l'attaque //
					var nomAjout = objAjout ? objAjout.nom : cleAjout; // Récupère le nom lisible de l'attaque //
					liste.push({ // Ajoute une ligne pour l'attaque donnée //
						texte: nomAffiche + " : attaque ajoutée (" + nomAjout + ")", // Texte descriptif //
						annuler: (function (perso, cleAtt) { // Capture le personnage et l'attaque //
							return function () { // Fonction exécutée au clic sur Annuler //
								perso.attaques = perso.attaques.filter(function (k) { return k !== cleAtt; }); // Retire l'attaque ajoutée //
							}; // Fin de la fonction d'annulation //
						})(pAct, cleAjout) // Passe les arguments capturés //
					}); // Fin de l'ajout //
				} // Fin de la vérification d'ajout //
			} // Fin de la boucle des ajouts d'attaques //

			for (var a2 = 0; a2 < attInit.length; a2++) { // Cherche les attaques retirées du personnage //
				var cleRetrait = attInit[a2]; // Clé de l'attaque présente au départ //
				if (attAct.indexOf(cleRetrait) === -1) { // Vérifie si elle a été retirée //
					var objRetrait = trouverParCle(initial.attaques, cleRetrait); // Cherche le nom dans la copie initiale //
					var nomRetrait = objRetrait ? objRetrait.nom : cleRetrait; // Nom lisible de l'attaque //
					liste.push({ // Ajoute une ligne pour le retrait //
						texte: nomAffiche + " : attaque retirée (" + nomRetrait + ")", // Texte descriptif //
						annuler: (function (perso, cleAtt) { // Capture le personnage et la clé retirée //
							return function () { // Fonction exécutée au clic sur Annuler //
								if (perso.attaques.indexOf(cleAtt) === -1) { // Évite les doublons //
									perso.attaques.push(cleAtt); // Remet l'attaque sur le personnage //
								} // Fin de la vérification de doublon //
							}; // Fin de la fonction d'annulation //
						})(pAct, cleRetrait) // Passe les arguments capturés //
					}); // Fin de l'ajout //
				} // Fin de la vérification de retrait //
			} // Fin de la boucle des retraits d'attaques //
		} // Fin de la boucle sur les personnages //

		var champsAttaque = [ // Champs surveillés sur chaque attaque //
			{ cle: "nom", label: "Nom" }, // Nom de l'attaque //
			{ cle: "element", label: "Élément" }, // Élément de l'attaque //
			{ cle: "puissance", label: "Puissance" }, // Puissance de l'attaque //
			{ cle: "precision", label: "Précision" }, // Précision en pourcentage //
			{ cle: "cout_pm", label: "Coût en PM" }, // Coût en points de magie //
			{ cle: "effet", label: "Effet" }, // Effet spécial (aucun, poison, brûlure) //
			{ cle: "a_tous", label: "Touche tous les ennemis" }, // Cible multiple ou unique //
			{ cle: "description", label: "Description" } // Texte descriptif de l'attaque //
		]; // Fin de la liste des champs d'attaque //

		for (var j = 0; j < etat.attaques.length; j++) { // Parcourt toutes les attaques actuelles //
			var attA = etat.attaques[j]; // Attaque actuelle //
			var attI = trouverParCle(initial.attaques, attA.cle); // Attaque correspondante dans la copie intacte //
			if (!attI) { // Cas d'une nouvelle attaque créée par l'utilisateur //
				liste.push({ // Ajoute une ligne pour cette nouvelle attaque //
					texte: "Nouvelle attaque : " + (attA.nom || attA.cle), // Libellé simple //
					annuler: (function (cleAtt) { // Capture la clé de l'attaque créée //
						return function () { // Fonction exécutée au clic sur Annuler //
							etat.attaques = etat.attaques.filter(function (a) { return a.cle !== cleAtt; }); // Supprime l'attaque créée //
							for (var k = 0; k < etat.personnages.length; k++) { // Nettoie les références sur tous les personnages //
								etat.personnages[k].attaques = etat.personnages[k].attaques.filter(function (c2) { return c2 !== cleAtt; }); // Retire la clé //
							} // Fin du nettoyage //
						}; // Fin de la fonction d'annulation //
					})(attA.cle) // Passe la clé de l'attaque //
				}); // Fin de l'ajout //
				continue; // Passe à l'attaque suivante //
			} // Fin du cas nouvelle attaque //

			var nomAtt = attA.nom || attI.nom || attA.cle; // Nom affiché pour l'attaque //
			for (var ca = 0; ca < champsAttaque.length; ca++) { // Parcourt chaque champ de l'attaque //
				var cha = champsAttaque[ca]; // Descripteur du champ courant //
				var vaInit = attI[cha.cle] === undefined ? null : attI[cha.cle]; // Normalise la valeur de départ //
				var vaAct = attA[cha.cle] === undefined ? null : attA[cha.cle]; // Normalise la valeur actuelle //
				if (vaInit !== vaAct) { // Compare la valeur actuelle à la valeur initiale //
					liste.push({ // Ajoute la modification d'attaque //
						texte: "Attaque " + nomAtt + " : " + cha.label + " " + formaterValeur(vaInit) + " → " + formaterValeur(vaAct), // Phrase lisible //
						annuler: (function (att, cleChamp, valOrig) { // Capture l'attaque et la valeur de départ //
							return function () { // Fonction exécutée au clic sur Annuler //
								att[cleChamp] = valOrig; // Restaure la valeur initiale //
							}; // Fin de la fonction d'annulation //
						})(attA, cha.cle, vaInit) // Passe les arguments capturés //
					}); // Fin de l'ajout //
				} // Fin de la comparaison //
			} // Fin de la boucle sur les champs d'attaque //
		} // Fin de la boucle sur les attaques //

		return liste; // Retourne la liste complète des changements actifs //
	} // Fin de calculerChangements //

	// Initialise une maquette complète dans un conteneur .at donné //
	function monterAtelier(conteneur) { // Construit l'interface et la logique pour un bloc .at //
		var style = (conteneur.getAttribute("data-style") || "A").toUpperCase(); // Lit le style A, B ou C demandé //
		var source = window.ATELIER; // Lit les données globales fournies par la page //
		if (!source || !source.personnages) { // Vérifie que window.ATELIER est bien chargé //
			conteneur.textContent = "Données de l'Atelier introuvables."; // Affiche un message clair sans planter //
			return; // Arrête l'initialisation pour ce bloc //
		} // Fin de la vérification des données //

		var initial = copierProfond(source); // Conserve une copie intacte pour comparer les changements //
		var etat = copierProfond(source); // Crée une copie modifiable propre à cette maquette //

		// État local de l'interface pour cette maquette //
		var ui = { // Regroupe les choix visuels en cours //
			filtre: "jouable", // Onglet de groupe actif au démarrage //
			recherche: "", // Texte tapé dans la barre de recherche //
			persoCle: null, // Clé du personnage actuellement sélectionné //
			adversaireCle: null, // Clé de l'adversaire sélectionné dans l'arène C //
			adversaireManuel: false, // Indique si l'utilisateur a choisi lui-même l'adversaire //
			attaqueOuverte: null, // Clé de l'attaque dont l'éditeur est déplié //
			ficheOuverteB: false, // Indique si la fiche est ouverte sous une rangée dans la maquette B //
			changementsOuverts: false, // Indique si la liste des changements est dépliée //
			messageEnvoi: "" // Message temporaire affiché près du bouton Envoyer à Claude //
		}; // Fin de l'objet ui //

		// Retourne la liste des personnages correspondant au filtre et à la recherche //
		function personnagesFiltres() { // Filtre les personnages par groupe puis par nom //
			var terme = ui.recherche.trim().toLowerCase(); // Nettoie le texte de recherche //
			return etat.personnages.filter(function (p) { // Parcourt tous les personnages //
				if (p.groupe !== ui.filtre) { // Garde seulement ceux du groupe actif //
					return false; // Exclut les autres groupes //
				} // Fin du filtre de groupe //
				if (terme && (!p.nom || p.nom.toLowerCase().indexOf(terme) === -1)) { // Teste la correspondance du nom //
					return false; // Exclut les noms qui ne contiennent pas le texte //
				} // Fin du filtre de recherche //
				return true; // Conserve le personnage //
			}); // Fin du filtrage //
		} // Fin de personnagesFiltres //

		// Choisit l'adversaire par défaut en fonction du personnage sélectionné //
		function ajusterAdversaireParDefaut(perso) { // Applique la règle slime / heros pour l'arène C //
			if (!perso || ui.adversaireManuel) { // Ne touche rien si l'utilisateur a choisi manuellement //
				return; // Sort de la fonction //
			} // Fin de la vérification //
			var cible = (perso.groupe === "monstre") ? "heros" : "slime"; // Héros contre un monstre, sinon Gelée slime //
			if (trouverParCle(etat.personnages, cible)) { // Vérifie que la cible existe dans les données //
				ui.adversaireCle = cible; // Sélectionne cet adversaire par défaut //
			} else if (etat.personnages.length > 0) { // Sinon prend le premier personnage disponible //
				ui.adversaireCle = etat.personnages[0].cle; // Sélectionne le premier personnage //
			} // Fin du repli //
		} // Fin de ajusterAdversaireParDefaut //

		// Initialise le personnage sélectionné au premier de la liste filtrée //
		var initListe = personnagesFiltres(); // Récupère les personnages jouables au démarrage //
		if (initListe.length > 0) { // Vérifie qu'il y en a au moins un //
			ui.persoCle = initListe[0].cle; // Sélectionne le premier personnage //
			ajusterAdversaireParDefaut(initListe[0]); // Prépare l'adversaire de départ pour la maquette C //
		} else if (etat.personnages.length > 0) { // Sinon prend le premier personnage global //
			ui.persoCle = etat.personnages[0].cle; // Sélectionne ce personnage //
			ajusterAdversaireParDefaut(etat.personnages[0]); // Prépare l'adversaire de départ //
		} // Fin de l'initialisation du personnage //

		// Zones principales du DOM pour éviter de redessiner les champs pendant la frappe //
		var zoneOutils = creerEl("div", "at-outils"); // Barre supérieure des filtres et recherche //
		var zoneContenu = creerEl("div"); // Zone centrale spécifique au style A, B ou C //
		var zoneBarreBas = creerEl("div", "at-barre-bas"); // Barre collée en bas pour les changements //
		conteneur.replaceChildren(zoneOutils, zoneContenu, zoneBarreBas); // Place les trois zones dans le conteneur //

		// Références vers les zones mises à jour en direct sans casser le focus //
		var refAreneCalculs = null; // Conteneur des calculs de l'arène C //
		var observerGrilleB = null; // Observateur de taille pour replacer la fiche en maquette B //

		// Met à jour la barre du bas avec le compteur et la liste des changements //
		function majBarreBas() { // Redessine uniquement la barre collée en bas //
			var changements = calculerChangements(initial, etat); // Calcule les différences actuelles //
			var nb = changements.length; // Nombre total de changements //
			var texteCompteur = nb + (nb > 1 ? " changements" : " changement"); // Accorde le mot changement //

			var ligne = creerEl("div", "at-barre-ligne"); // Ligne principale de la barre du bas //
			var gauche = creerEl("div", "at-barre-gauche"); // Groupe de gauche (compteur et bouton déplier) //
			var droite = creerEl("div", "at-barre-droite"); // Groupe de droite (message et bouton Envoyer) //

			var btnToggle = creerEl("button", "at-btn", texteCompteur + (ui.changementsOuverts ? " ▲" : " ▼")); // Bouton pour ouvrir ou fermer la liste //
			btnToggle.type = "button"; // Évite toute soumission de formulaire //
			btnToggle.setAttribute("aria-expanded", ui.changementsOuverts ? "true" : "false"); // Indique l'état aux lecteurs d'écran //
			btnToggle.addEventListener("click", function () { // Gère le clic sur le compteur //
				ui.changementsOuverts = !ui.changementsOuverts; // Inverse l'état ouvert/fermé //
				majBarreBas(); // Met à jour la barre du bas //
			}); // Fin de l'écouteur //
			gauche.appendChild(btnToggle); // Ajoute le bouton dans la partie gauche //

			if (ui.messageEnvoi) { // Affiche le message d'essai si le bouton Envoyer a été cliqué //
				droite.appendChild(creerEl("span", "at-msg-envoi", ui.messageEnvoi)); // Ajoute le texte d'essai //
			} // Fin de la condition sur le message //

			var btnEnvoyer = creerEl("button", "at-btn at-btn-or", "Envoyer à Claude"); // Bouton principal d'envoi //
			btnEnvoyer.type = "button"; // Type bouton standard //
			btnEnvoyer.addEventListener("click", function () { // Gère le clic sur Envoyer à Claude //
				ui.messageEnvoi = "Essai : rien n'est envoyé"; // Définit le message demandé //
				majBarreBas(); // Affiche le message dans la barre //
			}); // Fin de l'écouteur //
			droite.appendChild(btnEnvoyer); // Ajoute le bouton à droite //

			ligne.appendChild(gauche); // Insère la partie gauche //
			ligne.appendChild(droite); // Insère la partie droite //

			var enfants = [ligne]; // Liste des éléments à placer dans la barre du bas //
			if (ui.changementsOuverts) { // Affiche le détail si la liste est dépliée //
				var blocListe = creerEl("div", "at-changements-liste"); // Conteneur défilant des changements //
				if (nb === 0) { // Cas où aucun changement n'est actif //
					blocListe.appendChild(creerEl("div", "at-doux", "Aucun changement pour le moment.")); // Message informatif //
				} else { // Cas où il y a des changements //
					for (var i = 0; i < changements.length; i++) { // Parcourt chaque changement //
						var ch = changements[i]; // Changement courant //
						var item = creerEl("div", "at-changement-ligne"); // Ligne du changement //
						item.appendChild(creerEl("span", "", ch.texte)); // Texte explicatif du changement //
						var btnAnnuler = creerEl("button", "at-btn", "Annuler"); // Bouton pour annuler ce changement précis //
						btnAnnuler.type = "button"; // Type bouton standard //
						btnAnnuler.addEventListener("click", (function (fnAnnuler) { // Capture la fonction d'annulation //
							return function () { // Exécute l'annulation au clic //
								fnAnnuler(); // Restaure la valeur initiale //
								toutRedessiner(); // Met à jour toute l'interface avec la valeur restaurée //
							}; // Fin du gestionnaire //
						})(ch.annuler)); // Passe la fonction d'annulation //
						item.appendChild(btnAnnuler); // Ajoute le bouton Annuler à la ligne //
						blocListe.appendChild(item); // Ajoute la ligne à la liste //
					} // Fin de la boucle sur les changements //
				} // Fin du cas avec changements //
				enfants.push(blocListe); // Ajoute la liste dépliée sous la barre //
			} // Fin de la condition d'ouverture //

			zoneBarreBas.replaceChildren.apply(zoneBarreBas, enfants); // Remplace le contenu de la barre du bas //
		} // Fin de majBarreBas //

		// Met à jour la barre d'outils supérieure (compteurs et bouton Nouveau personnage) //
		function majOutils(recreerRecherche) { // Construit ou met à jour les filtres en haut //
			if (!recreerRecherche && zoneOutils.firstChild) { // Si seul les compteurs changent, met à jour les libellés //
				var boutons = zoneOutils.querySelectorAll("[data-groupe]"); // Récupère les boutons de groupe //
				for (var b = 0; b < boutons.length; b++) { // Parcourt les trois boutons //
					var gCle = boutons[b].getAttribute("data-groupe"); // Lit la clé du groupe //
					var gLabel = boutons[b].getAttribute("data-label"); // Lit le libellé de base //
					var total = etat.personnages.filter(function (p) { return p.groupe === gCle; }).length; // Compte les personnages du groupe //
					boutons[b].textContent = gLabel + " (" + total + ")"; // Met à jour le texte avec le nombre //
					boutons[b].className = "at-btn" + (ui.filtre === gCle ? " at-actif" : ""); // Met à jour l'état actif //
				} // Fin de la boucle sur les boutons //
				return; // Évite de recréer le champ de recherche pendant la frappe //
			} // Fin de la mise à jour légère //

			var filtresEl = creerEl("div", "at-filtres"); // Conteneur des boutons de filtre //
			for (var i = 0; i < GROUPES.length; i++) { // Parcourt Jouables, Monstres et Non jouables //
				var g = GROUPES[i]; // Groupe courant //
				var nb = etat.personnages.filter(function (p) { return p.groupe === g.cle; }).length; // Compte les personnages de ce groupe //
				var btn = creerEl("button", "at-btn" + (ui.filtre === g.cle ? " at-actif" : ""), g.label + " (" + nb + ")"); // Crée le bouton du filtre //
				btn.type = "button"; // Type bouton standard //
				btn.setAttribute("data-groupe", g.cle); // Mémorise la clé du groupe //
				btn.setAttribute("data-label", g.label); // Mémorise le nom du groupe //
				btn.addEventListener("click", (function (cleGroupe) { // Capture la clé du groupe //
					return function () { // Gère le changement de filtre //
						ui.filtre = cleGroupe; // Active le groupe cliqué //
						ui.ficheOuverteB = false; // Referme la fiche éventuelle en maquette B //
						var liste = personnagesFiltres(); // Récupère les personnages de ce groupe //
						ui.persoCle = liste.length > 0 ? liste[0].cle : null; // Sélectionne le premier personnage trouvé //
						if (liste.length > 0) { // Si un personnage est sélectionné //
							ajusterAdversaireParDefaut(liste[0]); // Adapte l'adversaire par défaut en maquette C //
						} // Fin de l'ajustement //
						majOutils(false); // Met à jour les boutons actifs //
						dessinerContenu(); // Redessine la zone centrale //
					}; // Fin du gestionnaire de clic //
				})(g.cle)); // Passe la clé du groupe //
				filtresEl.appendChild(btn); // Ajoute le bouton au bloc des filtres //
			} // Fin de la boucle sur les groupes //

			var champRech = creerEl("input", "at-champ at-recherche"); // Crée le champ de recherche par nom //
			champRech.type = "search"; // Type recherche pour plus de clarté //
			champRech.placeholder = "Chercher par nom..."; // Texte indicatif //
			champRech.setAttribute("aria-label", "Chercher un personnage par nom"); // Libellé accessible //
			champRech.value = ui.recherche; // Initialise avec la recherche courante //
			champRech.addEventListener("input", function () { // Réagit à chaque lettre tapée sans perdre le focus //
				ui.recherche = champRech.value; // Enregistre la saisie //
				var liste = personnagesFiltres(); // Recalcule la liste filtrée //
				if (liste.length > 0 && !trouverParCle(liste, ui.persoCle)) { // Si le personnage actif n'est plus dans la liste //
					ui.persoCle = liste[0].cle; // Sélectionne le premier résultat visible //
				} // Fin de la vérification //
				dessinerContenu(); // Redessine la liste ou les cartes sans toucher à champRech //
			}); // Fin de l'écouteur de frappe //

			var btnNouveau = creerEl("button", "at-btn at-btn-vert", "+ Nouveau personnage"); // Bouton pour ajouter un personnage //
			btnNouveau.type = "button"; // Type bouton standard //
			btnNouveau.addEventListener("click", function () { // Gère la création d'un nouveau personnage //
				var cle = genererCleUnique(etat.personnages, "perso"); // Génère une clé unique //
				var nouveau = { // Construit la fiche vierge dans le groupe du filtre actif //
					cle: cle, // Identifiant unique //
					nom: "Nouveau personnage", // Nom par défaut modifiable //
					groupe: ui.filtre, // Groupe correspondant à l'onglet actif //
					role: null, // Rôle non défini //
					histoire: "", // Histoire vide //
					niveau: null, // Niveau non défini //
					pv: null, // Vie à définir //
					pm: null, // Magie à définir //
					force: null, // Force à définir //
					defense: null, // Défense à définir //
					esprit: null, // Esprit à définir //
					resistance: null, // Résistance à définir //
					vitesse: null, // Vitesse à définir //
					element: "Neutre", // Élément par défaut //
					arme: null, // Arme non définie //
					attaques: [], // Aucune attaque au départ //
					img: null // Pas d'image au départ //
				}; // Fin de l'objet personnage //
				etat.personnages.push(nouveau); // Ajoute le personnage aux données modifiables //
				ui.recherche = ""; // Réinitialise la recherche pour le voir apparaître //
				champRech.value = ""; // Vide aussi le champ de recherche //
				ui.persoCle = cle; // Sélectionne le nouveau personnage //
				ui.ficheOuverteB = true; // Ouvre sa fiche automatiquement en maquette B //
				ajusterAdversaireParDefaut(nouveau); // Met à jour l'adversaire si on est en maquette C //
				majOutils(false); // Met à jour les compteurs des groupes //
				dessinerContenu(); // Affiche le nouveau personnage et sa fiche //
				majBarreBas(); // Met à jour le compteur de changements //
			}); // Fin de l'écouteur de création //

			zoneOutils.replaceChildren(filtresEl, champRech, btnNouveau); // Insère les trois éléments dans la barre d'outils //
		} // Fin de majOutils //

		// Met à jour les éléments visuels dépendants d'une frappe sans redessiner les champs //
		function apresFrappe(perso) { // Rafraîchit les aperçus et calculs pendant qu'Issouf tape //
			majBarreBas(); // Met à jour le compteur et la liste des changements //
			var titres = zoneContenu.querySelectorAll('[data-nom-perso="' + perso.cle + '"]'); // Trouve les titres affichant ce nom //
			for (var i = 0; i < titres.length; i++) { // Parcourt chaque occurrence du nom //
				titres[i].textContent = perso.nom || "Sans nom"; // Met à jour le texte en direct //
			} // Fin de la boucle //
			if (style === "B") { // Met à jour les valeurs affichées sur la carte en maquette B //
				var carteVie = zoneContenu.querySelector('[data-carte-vie="' + perso.cle + '"]'); // Trouve le texte Vie sur la carte //
				if (carteVie) { // Vérifie sa présence //
					carteVie.textContent = "Vie : " + (perso.pv === null ? "à définir" : perso.pv); // Met à jour la Vie //
				} // Fin de la mise à jour Vie //
				var carteForce = zoneContenu.querySelector('[data-carte-force="' + perso.cle + '"]'); // Trouve le texte Force sur la carte //
				if (carteForce) { // Vérifie sa présence //
					carteForce.textContent = "Force : " + (perso.force === null ? "à définir" : perso.force); // Met à jour la Force //
				} // Fin de la mise à jour Force //
			} // Fin du rafraîchissement de carte B //
			if (style === "C" && refAreneCalculs) { // Recalcule les dégâts en direct dans l'arène C //
				remplirCalculsArene(); // Met à jour les lignes de dégâts et de coups //
			} // Fin du rafraîchissement arène C //
		} // Fin de apresFrappe //

		// Construit la fiche complète modifiable pour un personnage //
		function creerFiche(perso) { // Retourne le bloc DOM de la fiche du personnage //
			var fiche = creerEl("div", "at-fiche"); // Conteneur principal de la fiche //
			if (!perso) { // Cas où aucun personnage n'est sélectionné //
				fiche.appendChild(creerEl("p", "at-doux", "Aucun personnage sélectionné.")); // Message simple //
				return fiche; // Retourne la fiche vide //
			} // Fin de la vérification //

			var entete = creerEl("div", "at-fiche-entete"); // En-tête avec image et nom //
			entete.appendChild(creerBoiteImage(perso, "at-fiche-img")); // Ajoute l'image du personnage //
			var titre = creerEl("h2", "at-fiche-titre", perso.nom || "Sans nom"); // Titre avec le nom actuel //
			titre.setAttribute("data-nom-perso", perso.cle); // Permet la mise à jour en direct //
			entete.appendChild(titre); // Ajoute le titre à l'en-tête //
			fiche.appendChild(entete); // Insère l'en-tête dans la fiche //

			var grilleChamps = creerEl("div", "at-grille-champs"); // Grille pour Nom et Élément //

			var grpNom = creerEl("div", "at-groupe-champ"); // Groupe du champ Nom //
			var idNom = "at-nom-" + style + "-" + perso.cle; // Identifiant unique pour le label //
			var lblNom = creerEl("label", "at-label", "Nom"); // Libellé du champ Nom //
			lblNom.setAttribute("for", idNom); // Lie le label au champ //
			var inpNom = creerEl("input", "at-champ"); // Champ texte du nom //
			inpNom.id = idNom; // Assigne l'identifiant //
			inpNom.type = "text"; // Type texte //
			inpNom.value = perso.nom || ""; // Valeur initiale //
			inpNom.addEventListener("input", function () { // Met à jour sans redessiner le champ //
				perso.nom = inpNom.value; // Enregistre le nouveau nom //
				apresFrappe(perso); // Rafraîchit les affichages liés //
			}); // Fin de l'écouteur //
			grpNom.appendChild(lblNom); // Ajoute le label //
			grpNom.appendChild(inpNom); // Ajoute le champ //
			grilleChamps.appendChild(grpNom); // Ajoute le groupe à la grille //

			var grpElem = creerEl("div", "at-groupe-champ"); // Groupe du menu Élément //
			var idElem = "at-elem-" + style + "-" + perso.cle; // Identifiant unique pour le label //
			var lblElem = creerEl("label", "at-label", "Élément"); // Libellé du menu Élément //
			lblElem.setAttribute("for", idElem); // Lie le label au menu //
			var selElem = creerEl("select", "at-select"); // Liste déroulante des éléments //
			selElem.id = idElem; // Assigne l'identifiant //
			var optVide = creerEl("option", "", "À définir"); // Option pour valeur null //
			optVide.value = ""; // Valeur vide pour null //
			selElem.appendChild(optVide); // Ajoute l'option vide //
			for (var e = 0; e < LISTE_ELEMENTS.length; e++) { // Parcourt les 8 éléments //
				var optE = creerEl("option", "", LISTE_ELEMENTS[e]); // Crée une option par élément //
				optE.value = LISTE_ELEMENTS[e]; // Assigne la valeur exacte //
				selElem.appendChild(optE); // Ajoute l'option au menu //
			} // Fin de la boucle sur les éléments //
			selElem.value = perso.element || ""; // Sélectionne l'élément actuel du personnage //
			selElem.addEventListener("change", function () { // Réagit au changement d'élément //
				perso.element = selElem.value === "" ? null : selElem.value; // Enregistre null ou le nom choisi //
				majBarreBas(); // Met à jour les changements //
				if (style === "B") { // En maquette B, la bordure de la carte dépend de l'élément //
					dessinerContenu(); // Redessine les cartes en conservant l'élément modifié //
				} else if (style === "C" && refAreneCalculs) { // En maquette C, le multiplicateur dépend de l'élément //
					remplirCalculsArene(); // Recalcule les dégâts //
				} // Fin des mises à jour par style //
			}); // Fin de l'écouteur //
			grpElem.appendChild(lblElem); // Ajoute le label //
			grpElem.appendChild(selElem); // Ajoute le menu //
			grilleChamps.appendChild(grpElem); // Ajoute le groupe à la grille //

			fiche.appendChild(grilleChamps); // Ajoute la grille Nom / Élément à la fiche //

			var grpHist = creerEl("div", "at-groupe-champ"); // Groupe de la zone Histoire //
			var idHist = "at-hist-" + style + "-" + perso.cle; // Identifiant unique pour le label //
			var lblHist = creerEl("label", "at-label", "Histoire"); // Libellé de la zone Histoire //
			lblHist.setAttribute("for", idHist); // Lie le label à la zone de texte //
			var txtHist = creerEl("textarea", "at-zone"); // Zone de texte multi-lignes //
			txtHist.id = idHist; // Assigne l'identifiant //
			txtHist.placeholder = "À définir..."; // Texte indicatif si vide //
			txtHist.value = perso.histoire || ""; // Remplit avec l'histoire actuelle //
			txtHist.addEventListener("input", function () { // Met à jour en direct sans perdre le curseur //
				perso.histoire = txtHist.value === "" ? null : txtHist.value; // Enregistre le texte ou null si vide //
				apresFrappe(perso); // Met à jour la barre des changements //
			}); // Fin de l'écouteur //
			grpHist.appendChild(lblHist); // Ajoute le label //
			grpHist.appendChild(txtHist); // Ajoute la zone de texte //
			fiche.appendChild(grpHist); // Insère la zone Histoire dans la fiche //

			var statsGrille = creerEl("div", "at-stats-grille"); // Grille pour les 7 chiffres //
			for (var s = 0; s < STATS.length; s++) { // Parcourt Vie, Magie, Force, Défense, Esprit, Résistance, Vitesse //
				(function (stat) { // Capture la statistique courante //
					var blocStat = creerEl("div", "at-groupe-champ"); // Conteneur de la statistique //
					var idStat = "at-stat-" + style + "-" + perso.cle + "-" + stat.cle; // Identifiant unique //
					var lblStat = creerEl("label", "at-label", stat.label); // Libellé en français //
					lblStat.setAttribute("for", idStat); // Lie le label au champ nombre //
					var stepper = creerEl("div", "at-stepper"); // Boîte avec boutons - et + //

					var btnMoins = creerEl("button", "at-btn", "−"); // Bouton pour diminuer le chiffre //
					btnMoins.type = "button"; // Type bouton standard //
					btnMoins.setAttribute("aria-label", "Diminuer " + stat.label); // Libellé accessible //

					var inpStat = creerEl("input", "at-champ"); // Champ numérique du chiffre //
					inpStat.id = idStat; // Assigne l'identifiant //
					inpStat.type = "number"; // Clavier numérique sur téléphone //
					inpStat.min = "0"; // Empêche les valeurs négatives //
					inpStat.placeholder = "à définir"; // Texte affiché quand la valeur est null //
					inpStat.value = (perso[stat.cle] === null || perso[stat.cle] === undefined) ? "" : String(perso[stat.cle]); // Affiche vide si null //

					var btnPlus = creerEl("button", "at-btn", "+"); // Bouton pour augmenter le chiffre //
					btnPlus.type = "button"; // Type bouton standard //
					btnPlus.setAttribute("aria-label", "Augmenter " + stat.label); // Libellé accessible //

					btnMoins.addEventListener("click", function () { // Gère le clic sur le bouton − //
						var val = perso[stat.cle]; // Lit la valeur actuelle //
						var nouv = (val === null || val === undefined) ? 0 : Math.max(0, Number(val) - 1); // Descend de 1 jusqu'à 0 //
						perso[stat.cle] = nouv; // Enregistre la nouvelle valeur //
						inpStat.value = String(nouv); // Met à jour le champ sans le recréer //
						apresFrappe(perso); // Met à jour les cartes, l'arène et la barre du bas //
					}); // Fin de l'écouteur − //

					btnPlus.addEventListener("click", function () { // Gère le clic sur le bouton + //
						var val = perso[stat.cle]; // Lit la valeur actuelle //
						var nouv = (val === null || val === undefined) ? 1 : Number(val) + 1; // Passe à 1 si null, sinon +1 //
						perso[stat.cle] = nouv; // Enregistre la nouvelle valeur //
						inpStat.value = String(nouv); // Met à jour le champ sans le recréer //
						apresFrappe(perso); // Met à jour les cartes, l'arène et la barre du bas //
					}); // Fin de l'écouteur + //

					inpStat.addEventListener("input", function () { // Gère la frappe directe dans le champ nombre //
						if (inpStat.value === "") { // Si l'utilisateur vide la case //
							perso[stat.cle] = null; // Enregistre null pour « à définir » //
						} else { // Si un nombre est saisi //
							var num = Number(inpStat.value); // Convertit en nombre //
							if (!isNaN(num)) { // Vérifie que la saisie est un nombre valide //
								perso[stat.cle] = Math.max(0, Math.round(num)); // Enregistre l'entier positif //
							} // Fin de la validation numérique //
						} // Fin du test vide //
						apresFrappe(perso); // Met à jour sans perdre le curseur //
					}); // Fin de l'écouteur de saisie //

					stepper.appendChild(btnMoins); // Ajoute le bouton − //
					stepper.appendChild(inpStat); // Ajoute le champ nombre //
					stepper.appendChild(btnPlus); // Ajoute le bouton + //
					blocStat.appendChild(lblStat); // Ajoute le libellé //
					blocStat.appendChild(stepper); // Ajoute le stepper //
					statsGrille.appendChild(blocStat); // Ajoute la statistique à la grille //
				})(STATS[s]); // Passe la statistique courante //
			} // Fin de la boucle sur les 7 statistiques //
			fiche.appendChild(statsGrille); // Insère la grille des chiffres dans la fiche //

			// Section des attaques du personnage //
			var secAtt = creerEl("div", "at-section-attaques"); // Conteneur de la liste des attaques //
			var enteteAtt = creerEl("div", "at-attaques-entete"); // En-tête avec titre et boutons d'ajout //
			enteteAtt.appendChild(creerEl("h3", "at-fiche-titre", "Attaques")); // Titre de la section //

			var actionsAtt = creerEl("div", "at-attaques-actions"); // Groupe des boutons d'ajout d'attaque //
			var btnNouvAtt = creerEl("button", "at-btn", "+ Nouvelle attaque"); // Bouton pour créer une attaque neuve //
			btnNouvAtt.type = "button"; // Type bouton standard //
			btnNouvAtt.addEventListener("click", function () { // Gère la création d'une nouvelle attaque //
				var cleAtt = genererCleUnique(etat.attaques, "attaque"); // Génère une clé unique //
				var nouvAtt = { // Crée l'objet attaque avec des valeurs de départ simples //
					cle: cleAtt, // Identifiant unique //
					nom: "Nouvelle attaque", // Nom par défaut //
					element: "Neutre", // Élément par défaut //
					puissance: 5, // Puissance initiale //
					precision: 95, // Précision initiale //
					cout_pm: 0, // Gratuite par défaut //
					effet: null, // Aucun effet spécial //
					a_tous: false, // Touche un seul ennemi par défaut //
					description: "" // Description vide //
				}; // Fin de l'objet attaque //
				etat.attaques.push(nouvAtt); // Ajoute l'attaque au catalogue //
				perso.attaques.push(cleAtt); // Donne l'attaque au personnage //
				ui.attaqueOuverte = cleAtt; // Ouvre son éditeur immédiatement //
				dessinerContenu(); // Met à jour l'affichage //
				majBarreBas(); // Met à jour les changements //
			}); // Fin de l'écouteur //
			actionsAtt.appendChild(btnNouvAtt); // Ajoute le bouton Nouvelle attaque //

			var selExistant = creerEl("select", "at-select"); // Liste déroulante pour donner une attaque existante //
			selExistant.setAttribute("aria-label", "Donner une attaque qui existe"); // Libellé accessible //
			var optTitre = creerEl("option", "", "Donner une attaque qui existe..."); // Première ligne d'invite //
			optTitre.value = ""; // Valeur vide //
			selExistant.appendChild(optTitre); // Ajoute l'invite //
			for (var ea = 0; ea < etat.attaques.length; ea++) { // Parcourt toutes les attaques connues //
				var attDispo = etat.attaques[ea]; // Attaque du catalogue //
				if (perso.attaques.indexOf(attDispo.cle) === -1) { // N'affiche que celles que le personnage n'a pas encore //
					var optA = creerEl("option", "", attDispo.nom + " (" + (attDispo.element || "Neutre") + ")"); // Option lisible //
					optA.value = attDispo.cle; // Assigne la clé de l'attaque //
					selExistant.appendChild(optA); // Ajoute l'option //
				} // Fin du filtre des attaques déjà possédées //
			} // Fin de la boucle //
			selExistant.addEventListener("change", function () { // Donne l'attaque choisie dès la sélection //
				if (selExistant.value) { // Vérifie qu'une attaque a été choisie //
					perso.attaques.push(selExistant.value); // Ajoute la clé au personnage //
					ui.attaqueOuverte = selExistant.value; // Ouvre l'attaque ajoutée //
					dessinerContenu(); // Rafraîchit la fiche et les vues //
					majBarreBas(); // Met à jour les changements //
				} // Fin de la vérification //
			}); // Fin de l'écouteur //
			actionsAtt.appendChild(selExistant); // Ajoute la liste déroulante //
			enteteAtt.appendChild(actionsAtt); // Place les boutons dans l'en-tête //
			secAtt.appendChild(enteteAtt); // Ajoute l'en-tête à la section attaques //

			if (!perso.attaques || perso.attaques.length === 0) { // Affiche un message si le personnage n'a pas d'attaque //
				secAtt.appendChild(creerEl("p", "at-doux", "Aucune attaque pour le moment.")); // Texte d'information //
			} else { // Sinon affiche chaque attaque en ligne dépliable //
				for (var a = 0; a < perso.attaques.length; a++) { // Parcourt les attaques du personnage //
					(function (cleAtt) { // Capture la clé de l'attaque //
						var att = trouverParCle(etat.attaques, cleAtt); // Cherche l'objet attaque complet //
						if (!att) { // Ignore si l'attaque est introuvable //
							return; // Passe à la suivante //
						} // Fin de la vérification //
						var blocAtt = creerEl("div", "at-attaque-bloc"); // Conteneur de la ligne et de son éditeur //
						var estOuverte = (ui.attaqueOuverte === cleAtt); // Teste si cette attaque est dépliée //

						var ligneAtt = creerEl("button", "at-attaque-ligne"); // Ligne cliquable pour ouvrir/fermer l'attaque //
						ligneAtt.type = "button"; // Type bouton standard //
						ligneAtt.setAttribute("aria-expanded", estOuverte ? "true" : "false"); // État accessible //

						var resumeAtt = creerEl("span", "at-attaque-resume"); // Partie gauche : pastille et nom //
						var pastilleAtt = creerPastille(att.element || "Neutre"); // Pastille de couleur de l'élément //
						var spanNomAtt = creerEl("span", "", att.nom || "Sans nom"); // Nom de l'attaque //
						resumeAtt.appendChild(pastilleAtt); // Insère la pastille //
						resumeAtt.appendChild(spanNomAtt); // Insère le nom //

						var infosAtt = creerEl("span", "at-attaque-infos"); // Partie droite : puissance et PM //
						var spanPuiss = creerEl("span", "", "Puiss. " + (att.puissance === null ? "—" : att.puissance)); // Affiche la puissance //
						var spanPm = creerEl("span", "", (att.cout_pm === null ? "0" : att.cout_pm) + " PM"); // Affiche le coût en PM //
						infosAtt.appendChild(spanPuiss); // Ajoute la puissance //
						infosAtt.appendChild(spanPm); // Ajoute le coût en PM //

						ligneAtt.appendChild(resumeAtt); // Ajoute la partie gauche //
						ligneAtt.appendChild(infosAtt); // Ajoute la partie droite //
						ligneAtt.addEventListener("click", function () { // Ouvre ou ferme l'éditeur d'attaque au clic //
							ui.attaqueOuverte = estOuverte ? null : cleAtt; // Bascule l'état ouvert //
							dessinerContenu(); // Redessine pour afficher ou masquer l'éditeur //
						}); // Fin de l'écouteur //
						blocAtt.appendChild(ligneAtt); // Ajoute la ligne cliquable //

						if (estOuverte) { // Affiche le formulaire complet si l'attaque est ouverte //
							var editeur = creerEl("div", "at-attaque-editeur"); // Conteneur de l'éditeur d'attaque //
							var grilleAtt = creerEl("div", "at-grille-champs"); // Grille des champs de l'attaque //

							// Champ Nom de l'attaque //
							var gNomA = creerEl("div", "at-groupe-champ"); // Groupe du nom d'attaque //
							gNomA.appendChild(creerEl("label", "at-label", "Nom de l'attaque")); // Libellé //
							var inNomA = creerEl("input", "at-champ"); // Champ texte //
							inNomA.type = "text"; // Type texte //
							inNomA.value = att.nom || ""; // Valeur initiale //
							inNomA.addEventListener("input", function () { // Met à jour sans redessiner //
								att.nom = inNomA.value; // Enregistre le nouveau nom //
								spanNomAtt.textContent = att.nom || "Sans nom"; // Met à jour la ligne de résumé //
								apresFrappe(perso); // Met à jour les calculs et la barre du bas //
							}); // Fin de l'écouteur //
							gNomA.appendChild(inNomA); // Ajoute le champ //
							grilleAtt.appendChild(gNomA); // Ajoute le groupe //

							// Menu Élément de l'attaque //
							var gElemA = creerEl("div", "at-groupe-champ"); // Groupe de l'élément //
							gElemA.appendChild(creerEl("label", "at-label", "Élément")); // Libellé //
							var selElemA = creerEl("select", "at-select"); // Menu déroulant //
							for (var le = 0; le < LISTE_ELEMENTS.length; le++) { // Parcourt les 8 éléments //
								var opE = creerEl("option", "", LISTE_ELEMENTS[le]); // Option d'élément //
								opE.value = LISTE_ELEMENTS[le]; // Valeur exacte //
								selElemA.appendChild(opE); // Ajoute l'option //
							} // Fin de la boucle //
							selElemA.value = att.element || "Neutre"; // Sélectionne l'élément actuel //
							selElemA.addEventListener("change", function () { // Met à jour la pastille et les calculs //
								att.element = selElemA.value; // Enregistre le nouvel élément //
								pastilleAtt.style.backgroundColor = couleurElement(att.element); // Met à jour la couleur de pastille //
								apresFrappe(perso); // Met à jour l'arène et la barre du bas //
							}); // Fin de l'écouteur //
							gElemA.appendChild(selElemA); // Ajoute le menu //
							grilleAtt.appendChild(gElemA); // Ajoute le groupe //

							// Champ Puissance //
							var gPuiss = creerEl("div", "at-groupe-champ"); // Groupe de la puissance //
							gPuiss.appendChild(creerEl("label", "at-label", "Puissance")); // Libellé //
							var inPuiss = creerEl("input", "at-champ"); // Champ nombre //
							inPuiss.type = "number"; // Type numérique //
							inPuiss.min = "0"; // Minimum 0 //
							inPuiss.value = (att.puissance === null || att.puissance === undefined) ? "" : String(att.puissance); // Valeur initiale //
							inPuiss.addEventListener("input", function () { // Met à jour en direct //
								att.puissance = inPuiss.value === "" ? null : Math.max(0, Math.round(Number(inPuiss.value))); // Enregistre //
								spanPuiss.textContent = "Puiss. " + (att.puissance === null ? "—" : att.puissance); // Met à jour la ligne //
								apresFrappe(perso); // Recalcule l'arène et les changements //
							}); // Fin de l'écouteur //
							gPuiss.appendChild(inPuiss); // Ajoute le champ //
							grilleAtt.appendChild(gPuiss); // Ajoute le groupe //

							// Champ Précision % //
							var gPrec = creerEl("div", "at-groupe-champ"); // Groupe de la précision //
							gPrec.appendChild(creerEl("label", "at-label", "Précision (%)")); // Libellé //
							var inPrec = creerEl("input", "at-champ"); // Champ nombre //
							inPrec.type = "number"; // Type numérique //
							inPrec.min = "0"; // Minimum 0 % //
							inPrec.max = "100"; // Maximum 100 % //
							inPrec.value = (att.precision === null || att.precision === undefined) ? "" : String(att.precision); // Valeur initiale //
							inPrec.addEventListener("input", function () { // Met à jour en direct //
								att.precision = inPrec.value === "" ? null : Math.min(100, Math.max(0, Math.round(Number(inPrec.value)))); // Enregistre //
								apresFrappe(perso); // Met à jour la barre du bas //
							}); // Fin de l'écouteur //
							gPrec.appendChild(inPrec); // Ajoute le champ //
							grilleAtt.appendChild(gPrec); // Ajoute le groupe //

							// Champ Coût en PM //
							var gPm = creerEl("div", "at-groupe-champ"); // Groupe du coût en PM //
							gPm.appendChild(creerEl("label", "at-label", "Coût en PM")); // Libellé //
							var inPm = creerEl("input", "at-champ"); // Champ nombre //
							inPm.type = "number"; // Type numérique //
							inPm.min = "0"; // Minimum 0 //
							inPm.value = (att.cout_pm === null || att.cout_pm === undefined) ? "" : String(att.cout_pm); // Valeur initiale //
							inPm.addEventListener("input", function () { // Met à jour en direct //
								att.cout_pm = inPm.value === "" ? null : Math.max(0, Math.round(Number(inPm.value))); // Enregistre //
								spanPm.textContent = (att.cout_pm === null ? "0" : att.cout_pm) + " PM"; // Met à jour la ligne //
								apresFrappe(perso); // Met à jour la barre du bas //
							}); // Fin de l'écouteur //
							gPm.appendChild(inPm); // Ajoute le champ //
							grilleAtt.appendChild(gPm); // Ajoute le groupe //

							// Menu Effet (aucun, poison, brûlure) //
							var gEffet = creerEl("div", "at-groupe-champ"); // Groupe de l'effet //
							gEffet.appendChild(creerEl("label", "at-label", "Effet")); // Libellé //
							var selEffet = creerEl("select", "at-select"); // Menu déroulant des effets //
							for (var ef = 0; ef < EFFETS.length; ef++) { // Parcourt aucun, poison, brûlure //
								var opEf = creerEl("option", "", EFFETS[ef].label); // Option d'effet //
								opEf.value = EFFETS[ef].valeur; // Valeur associée //
								selEffet.appendChild(opEf); // Ajoute l'option //
							} // Fin de la boucle //
							selEffet.value = att.effet || ""; // Sélectionne l'effet actuel //
							selEffet.addEventListener("change", function () { // Met à jour au changement //
								att.effet = selEffet.value === "" ? null : selEffet.value; // Enregistre null ou l'effet //
								majBarreBas(); // Met à jour la barre du bas //
							}); // Fin de l'écouteur //
							gEffet.appendChild(selEffet); // Ajoute le menu //
							grilleAtt.appendChild(gEffet); // Ajoute le groupe //

							editeur.appendChild(grilleAtt); // Insère la grille dans l'éditeur //

							// Case à cocher « Touche tous les ennemis » //
							var lblTous = creerEl("label", "at-case-coche"); // Label englobant pour une grande zone cliquable //
							var chkTous = document.createElement("input"); // Case à cocher //
							chkTous.type = "checkbox"; // Type case à cocher //
							chkTous.checked = Boolean(att.a_tous); // État initial //
							chkTous.addEventListener("change", function () { // Met à jour au clic //
								att.a_tous = chkTous.checked; // Enregistre vrai ou faux //
								majBarreBas(); // Met à jour la barre du bas //
							}); // Fin de l'écouteur //
							lblTous.appendChild(chkTous); // Ajoute la case //
							lblTous.appendChild(creerEl("span", "", "Touche tous les ennemis")); // Texte explicatif //
							editeur.appendChild(lblTous); // Ajoute la case à l'éditeur //

							// Description de l'attaque //
							var gDesc = creerEl("div", "at-groupe-champ"); // Groupe de la description //
							gDesc.appendChild(creerEl("label", "at-label", "Description")); // Libellé //
							var txtDesc = creerEl("textarea", "at-zone"); // Zone de texte //
							txtDesc.value = att.description || ""; // Texte initial //
							txtDesc.addEventListener("input", function () { // Met à jour sans perdre le curseur //
								att.description = txtDesc.value; // Enregistre la description //
								apresFrappe(perso); // Met à jour la barre du bas //
							}); // Fin de l'écouteur //
							gDesc.appendChild(txtDesc); // Ajoute la zone //
							editeur.appendChild(gDesc); // Ajoute le groupe à l'éditeur //

							// Bouton Retirer en bas de l'éditeur d'attaque //
							var piedAtt = creerEl("div", "at-attaque-pied"); // Conteneur aligné à droite //
							var btnRetirer = creerEl("button", "at-btn at-btn-danger", "Retirer"); // Bouton pour retirer l'attaque du personnage //
							btnRetirer.type = "button"; // Type bouton standard //
							btnRetirer.addEventListener("click", function () { // Retire l'attaque du personnage //
								perso.attaques = perso.attaques.filter(function (k) { return k !== cleAtt; }); // Enlève la clé //
								ui.attaqueOuverte = null; // Ferme l'éditeur //
								dessinerContenu(); // Rafraîchit la fiche et les cartes //
								majBarreBas(); // Met à jour les changements //
							}); // Fin de l'écouteur //
							piedAtt.appendChild(btnRetirer); // Ajoute le bouton Retirer //
							editeur.appendChild(piedAtt); // Insère le pied dans l'éditeur //

							blocAtt.appendChild(editeur); // Ajoute l'éditeur sous la ligne d'attaque //
						} // Fin de la condition d'ouverture //

						secAtt.appendChild(blocAtt); // Ajoute le bloc attaque à la section //
					})(perso.attaques[a]); // Passe la clé de l'attaque //
				} // Fin de la boucle sur les attaques //
			} // Fin du cas avec attaques //
			fiche.appendChild(secAtt); // Insère la section attaques dans la fiche //

			return fiche; // Retourne la fiche complète //
		} // Fin de creerFiche //

		// Remplit la zone centrale selon la maquette A : liste à gauche, fiche à droite //
		function dessinerA() { // Construit la vue « La liste et la fiche » //
			var liste = personnagesFiltres(); // Récupère les personnages filtrés //
			var corps = creerEl("div", "at-corps-a"); // Grille à deux colonnes //
			var colListe = creerEl("div", "at-liste"); // Colonne de gauche pour la liste //

			if (liste.length === 0) { // Cas où aucun personnage ne correspond //
				colListe.appendChild(creerEl("div", "at-doux", "Aucun personnage trouvé.")); // Message simple //
			} else { // Sinon affiche chaque personnage //
				for (var i = 0; i < liste.length; i++) { // Parcourt les personnages filtrés //
					(function (p) { // Capture le personnage //
						var item = creerEl("button", "at-liste-item" + (ui.persoCle === p.cle ? " at-actif" : "")); // Bouton de ligne //
						item.type = "button"; // Type bouton standard //
						item.appendChild(creerBoiteImage(p, "at-mini-img")); // Petite image de 40 px //
						var nomSpan = creerEl("span", "", p.nom || "Sans nom"); // Nom du personnage //
						nomSpan.setAttribute("data-nom-perso", p.cle); // Permet la mise à jour en direct //
						item.appendChild(nomSpan); // Ajoute le nom //
						item.addEventListener("click", function () { // Sélectionne ce personnage au clic //
							ui.persoCle = p.cle; // Mémorise la sélection //
							ui.attaqueOuverte = null; // Referme une éventuelle attaque ouverte //
							dessinerA(); // Met à jour la liste et la fiche //
						}); // Fin de l'écouteur //
						colListe.appendChild(item); // Ajoute la ligne à la liste //
					})(liste[i]); // Passe le personnage courant //
				} // Fin de la boucle //
			} // Fin du cas avec personnages //

			var persoActif = trouverParCle(etat.personnages, ui.persoCle); // Cherche le personnage sélectionné //
			var colFiche = creerFiche(persoActif); // Construit la fiche à droite //
			corps.appendChild(colListe); // Insère la liste //
			corps.appendChild(colFiche); // Insère la fiche //
			zoneContenu.replaceChildren(corps); // Affiche la maquette A //
		} // Fin de dessinerA //

		// Place la fiche pleine largeur juste après la dernière carte de la même rangée //
		function placerFicheSousRangee(grille, carteActive, blocFiche) { // Calcule la fin de rangée visuelle //
			if (!grille || !carteActive || !blocFiche) { // Vérifie que tous les éléments existent //
				return; // Sort si un élément manque //
			} // Fin de la vérification //
			var hautLigne = carteActive.offsetTop; // Position verticale de la rangée cliquée //
			var cartes = grille.querySelectorAll(".at-carte"); // Récupère toutes les cartes de la grille //
			var derniereDeRangee = carteActive; // Commence par la carte cliquée //
			for (var i = 0; i < cartes.length; i++) { // Parcourt les cartes dans l'ordre //
				if (cartes[i].offsetTop === hautLigne) { // Vérifie si la carte est sur la même rangée //
					derniereDeRangee = cartes[i]; // Avance jusqu'à la dernière carte de la rangée //
				} // Fin du test de hauteur //
			} // Fin de la boucle //
			if (derniereDeRangee.nextSibling !== blocFiche) { // Évite de déplacer inutilement si déjà bien placé //
				grille.insertBefore(blocFiche, derniereDeRangee.nextSibling); // Insère la fiche juste après la rangée //
			} // Fin du déplacement //
		} // Fin de placerFicheSousRangee //

		// Remplit la zone centrale selon la maquette B : grille de cartes à jouer //
		function dessinerB() { // Construit la vue « Les cartes » //
			if (observerGrilleB) { // Déconnecte l'ancien observateur si présent //
				observerGrilleB.disconnect(); // Libère l'observateur //
				observerGrilleB = null; // Réinitialise la référence //
			} // Fin du nettoyage //

			var liste = personnagesFiltres(); // Récupère les personnages filtrés //
			var grille = creerEl("div", "at-grille-b"); // Grille responsive des cartes //

			if (liste.length === 0) { // Cas où aucun personnage ne correspond //
				zoneContenu.replaceChildren(creerEl("p", "at-doux", "Aucun personnage trouvé.")); // Message simple //
				return; // Arrête le rendu //
			} // Fin de la vérification //

			var carteSelectionneeEl = null; // Référence vers la carte ouverte //
			for (var i = 0; i < liste.length; i++) { // Parcourt chaque personnage //
				(function (p) { // Capture le personnage //
					var estActive = ui.ficheOuverteB && ui.persoCle === p.cle; // Teste si sa fiche est ouverte //
					var carte = creerEl("button", "at-carte" + (estActive ? " at-actif" : "")); // Bouton carte //
					carte.type = "button"; // Type bouton standard //
					carte.style.borderColor = couleurElement(p.element || "Neutre"); // Bordure de la couleur de l'élément //

					carte.appendChild(creerBoiteImage(p, "at-carte-img")); // Grande image du personnage //

					var titreC = creerEl("div", "at-carte-titre", p.nom || "Sans nom"); // Nom sur la carte //
					titreC.setAttribute("data-nom-perso", p.cle); // Mise à jour en direct //
					carte.appendChild(titreC); // Ajoute le nom //

					var badge = creerEl("div", "at-badge-elem"); // Badge avec pastille et nom d'élément //
					badge.appendChild(creerPastille(p.element || "Neutre")); // Pastille de couleur //
					badge.appendChild(creerEl("span", "", p.element || "À définir")); // Nom de l'élément //
					carte.appendChild(badge); // Ajoute le badge //

					var statsC = creerEl("div", "at-carte-stats"); // Ligne Vie et Force //
					var sVie = creerEl("span", "", "Vie : " + (p.pv === null ? "à définir" : p.pv)); // Affiche la Vie //
					sVie.setAttribute("data-carte-vie", p.cle); // Permet la mise à jour en direct //
					var sForce = creerEl("span", "", "Force : " + (p.force === null ? "à définir" : p.force)); // Affiche la Force //
					sForce.setAttribute("data-carte-force", p.cle); // Permet la mise à jour en direct //
					statsC.appendChild(sVie); // Ajoute la Vie //
					statsC.appendChild(sForce); // Ajoute la Force //
					carte.appendChild(statsC); // Ajoute les chiffres //

					var attC = creerEl("div", "at-carte-attaques"); // Liste des noms d'attaques //
					if (!p.attaques || p.attaques.length === 0) { // Cas sans attaque //
						attC.appendChild(creerEl("span", "at-doux", "Aucune attaque")); // Texte discret //
					} else { // Sinon affiche chaque nom d'attaque //
						for (var k = 0; k < p.attaques.length; k++) { // Parcourt les clés d'attaques //
							var objA = trouverParCle(etat.attaques, p.attaques[k]); // Cherche l'attaque //
							attC.appendChild(creerEl("span", "at-carte-tag", objA ? objA.nom : p.attaques[k])); // Étiquette du nom //
						} // Fin de la boucle //
					} // Fin du cas avec attaques //
					carte.appendChild(attC); // Ajoute les attaques à la carte //

					carte.addEventListener("click", function () { // Ouvre ou referme la fiche sous la rangée //
						if (ui.ficheOuverteB && ui.persoCle === p.cle) { // Si déjà ouverte sur cette carte //
							ui.ficheOuverteB = false; // Referme la fiche //
						} else { // Sinon ouvre la fiche de cette carte //
							ui.persoCle = p.cle; // Sélectionne ce personnage //
							ui.ficheOuverteB = true; // Active l'ouverture //
							ui.attaqueOuverte = null; // Réinitialise l'attaque ouverte //
						} // Fin de la bascule //
						dessinerB(); // Redessine la grille et place la fiche //
					}); // Fin de l'écouteur //

					if (estActive) { // Mémorise la carte active pour y accrocher la fiche //
						carteSelectionneeEl = carte; // Garde la référence DOM //
					} // Fin de la mémorisation //
					grille.appendChild(carte); // Ajoute la carte à la grille //
				})(liste[i]); // Passe le personnage courant //
			} // Fin de la boucle sur les cartes //

			zoneContenu.replaceChildren(grille); // Place la grille dans la page pour calculer les rangées //

			if (ui.ficheOuverteB && carteSelectionneeEl) { // Si une fiche doit être affichée sous sa rangée //
				var persoActif = trouverParCle(etat.personnages, ui.persoCle); // Cherche le personnage actif //
				var blocFiche = creerEl("div", "at-fiche-rangee"); // Conteneur pleine largeur dans la grille //
				blocFiche.appendChild(creerFiche(persoActif)); // Ajoute la fiche dedans //
				grille.appendChild(blocFiche); // Ajoute temporairement à la grille //
				placerFicheSousRangee(grille, carteSelectionneeEl, blocFiche); // Déplace juste après la fin de la rangée //
				if (typeof ResizeObserver === "function") { // Observe les changements de largeur pour garder la bonne rangée //
					observerGrilleB = new ResizeObserver(function () { // Recalcule la position si le nombre de colonnes change //
						placerFicheSousRangee(grille, carteSelectionneeEl, blocFiche); // Replace la fiche sous la rangée //
					}); // Fin de l'observateur //
					observerGrilleB.observe(grille); // Lance l'observation sur la grille //
				} // Fin de la vérification ResizeObserver //
			} // Fin de l'affichage de la fiche //
		} // Fin de dessinerB //

		// Remplit les lignes de dégâts et coups pour l'arène C //
		function remplirCalculsArene() { // Met à jour les calculs face à face sans recréer la fiche //
			if (!refAreneCalculs) { // Vérifie que le conteneur de calculs est monté //
				return; // Sort si absent //
			} // Fin de la vérification //
			var gaucheP = trouverParCle(etat.personnages, ui.persoCle); // Personnage choisi à gauche //
			var droiteP = trouverParCle(etat.personnages, ui.adversaireCle); // Adversaire choisi à droite //
			if (!gaucheP || !droiteP) { // Vérifie que les deux combattants existent //
				refAreneCalculs.replaceChildren(creerEl("p", "at-doux", "Choisissez deux personnages.")); // Message d'attente //
				return; // Sort de la fonction //
			} // Fin de la vérification //

			// Sous-fonction pour afficher les attaques d'un combattant contre l'autre //
			function construireBlocCamp(attaquant, defenseur, titreTexte) { // Crée la liste des calculs d'un camp //
				var bloc = creerEl("div", "at-calculs"); // Conteneur de la liste //
				bloc.appendChild(creerEl("div", "at-calcul-titre", titreTexte)); // Titre du camp //
				if (!attaquant.attaques || attaquant.attaques.length === 0) { // Cas sans attaque //
					bloc.appendChild(creerEl("div", "at-doux", "Aucune attaque.")); // Message discret //
					return bloc; // Retourne le bloc //
				} // Fin du cas sans attaque //
				for (var i = 0; i < attaquant.attaques.length; i++) { // Parcourt chaque attaque du combattant //
					var att = trouverParCle(etat.attaques, attaquant.attaques[i]); // Récupère l'attaque //
					if (!att) { // Ignore si introuvable //
						continue; // Passe à la suivante //
					} // Fin de la vérification //
					var ligne = creerEl("div", "at-calcul-ligne"); // Ligne de résultat //
					var nomBloc = creerEl("span", "at-calcul-nom"); // Nom et pastille de l'attaque //
					nomBloc.appendChild(creerPastille(att.element || "Neutre")); // Pastille d'élément //
					nomBloc.appendChild(creerEl("span", "", att.nom)); // Nom de l'attaque //
					ligne.appendChild(nomBloc); // Ajoute le nom //

					var res = calculerDegats(attaquant, defenseur, att, etat.elements); // Calcule les dégâts //
					if (res.erreur) { // Cas d'un chiffre manquant //
						ligne.appendChild(creerEl("span", "at-calcul-manque", res.erreur)); // Affiche quel chiffre manque //
					} else { // Cas d'un calcul complet //
						var texteRes = res.degats + (res.degats > 1 ? " dégâts" : " dégât") + " (" + res.coupsTexte + ")"; // Résumé lisible //
						ligne.appendChild(creerEl("span", "at-calcul-res", texteRes)); // Affiche le résultat //
					} // Fin du test d'erreur //
					bloc.appendChild(ligne); // Ajoute la ligne au bloc //
				} // Fin de la boucle //
				return bloc; // Retourne le bloc rempli //
			} // Fin de construireBlocCamp //

			var titreG = (gaucheP.nom || "Personnage") + " attaque " + (droiteP.nom || "Adversaire"); // Titre du duel aller //
			var titreD = (droiteP.nom || "Adversaire") + " attaque " + (gaucheP.nom || "Personnage"); // Titre du duel retour //
			refAreneCalculs.replaceChildren( // Met à jour les deux blocs de calcul //
				construireBlocCamp(gaucheP, droiteP, titreG), // Attaques du personnage choisi //
				construireBlocCamp(droiteP, gaucheP, titreD) // Attaques de l'adversaire //
			); // Fin du remplacement //
		} // Fin de remplirCalculsArene //

		// Remplit la zone centrale selon la maquette C : l'arène face à face puis la fiche //
		function dessinerC() { // Construit la vue « L'arène » //
			var liste = personnagesFiltres(); // Personnages du filtre actif pour choisir à gauche //
			var selecteur = creerEl("div", "at-selecteur-c"); // Barre de choix rapide du personnage de gauche //
			for (var i = 0; i < liste.length; i++) { // Parcourt les personnages filtrés //
				(function (p) { // Capture le personnage //
					var btnP = creerEl("button", "at-btn" + (ui.persoCle === p.cle ? " at-actif" : ""), p.nom || "Sans nom"); // Bouton de sélection //
					btnP.type = "button"; // Type bouton standard //
					btnP.addEventListener("click", function () { // Change le personnage de gauche au clic //
						ui.persoCle = p.cle; // Mémorise la sélection //
						ui.attaqueOuverte = null; // Referme l'éditeur d'attaque //
						ajusterAdversaireParDefaut(p); // Adapte l'adversaire par défaut si non forcé //
						dessinerC(); // Redessine l'arène et la fiche //
					}); // Fin de l'écouteur //
					selecteur.appendChild(btnP); // Ajoute le bouton //
				})(liste[i]); // Passe le personnage courant //
			} // Fin de la boucle //

			var gaucheP = trouverParCle(etat.personnages, ui.persoCle); // Personnage de gauche //
			if (gaucheP && !ui.adversaireCle) { // S'assure qu'un adversaire est choisi //
				ajusterAdversaireParDefaut(gaucheP); // Choisit slime ou heros //
			} // Fin de la vérification //
			var droiteP = trouverParCle(etat.personnages, ui.adversaireCle); // Adversaire de droite //

			var arene = creerEl("div", "at-arene"); // Boîte principale de l'arène //
			var duel = creerEl("div", "at-arene-duel"); // Grille gauche / centre / droite //

			// Combattant de gauche //
			var campG = creerEl("div", "at-combattant"); // Cadre du personnage choisi //
			campG.appendChild(creerBoiteImage(gaucheP, "at-combattant-img")); // Image du personnage //
			var nomG = creerEl("strong", "", gaucheP ? (gaucheP.nom || "Sans nom") : "Aucun"); // Nom du personnage //
			if (gaucheP) { // Ajoute l'attribut de mise à jour en direct //
				nomG.setAttribute("data-nom-perso", gaucheP.cle); // Cible pour apresFrappe //
			} // Fin de la vérification //
			campG.appendChild(nomG); // Ajoute le nom //

			// Colonne centrale réservée aux calculs //
			refAreneCalculs = creerEl("div", "at-calculs"); // Initialise la référence pour les recalculs en direct //

			// Combattant de droite (adversaire choisi dans une liste) //
			var campD = creerEl("div", "at-combattant at-combattant-droite"); // Cadre de l'adversaire retourné face à gauche //
			campD.appendChild(creerBoiteImage(droiteP, "at-combattant-img")); // Image de l'adversaire //
			var selAdv = creerEl("select", "at-select"); // Liste déroulante de tous les adversaires possibles //
			selAdv.setAttribute("aria-label", "Choisir l'adversaire"); // Libellé accessible //
			for (var j = 0; j < etat.personnages.length; j++) { // Parcourt tous les personnages disponibles //
				var adv = etat.personnages[j]; // Candidat adversaire //
				var optAdv = creerEl("option", "", adv.nom || adv.cle); // Option avec le nom //
				optAdv.value = adv.cle; // Valeur égale à la clé //
				selAdv.appendChild(optAdv); // Ajoute l'option //
			} // Fin de la boucle //
			if (droiteP) { // Sélectionne l'adversaire courant //
				selAdv.value = droiteP.cle; // Assigne la valeur //
			} // Fin de la sélection //
			selAdv.addEventListener("change", function () { // Change d'adversaire au choix dans la liste //
				ui.adversaireCle = selAdv.value; // Mémorise la clé choisie //
				ui.adversaireManuel = true; // Note que l'utilisateur a choisi manuellement //
				dessinerC(); // Met à jour l'image et les calculs //
			}); // Fin de l'écouteur //
			campD.appendChild(selAdv); // Ajoute le menu sous l'image de droite //

			duel.appendChild(campG); // Insère le combattant de gauche //
			duel.appendChild(refAreneCalculs); // Insère les calculs au milieu //
			duel.appendChild(campD); // Insère l'adversaire à droite //
			arene.appendChild(duel); // Place le duel dans l'arène //

			remplirCalculsArene(); // Calcule immédiatement les dégâts et les coups //

			var ficheC = creerFiche(gaucheP); // Fiche modifiable du personnage choisi en dessous //
			zoneContenu.replaceChildren(selecteur, arene, ficheC); // Assemble la maquette C //
		} // Fin de dessinerC //

		// Aiguille le dessin central vers A, B ou C //
		function dessinerContenu() { // Appelle la fonction de rendu correspondant au data-style //
			if (style === "B") { // Cas de la maquette B (cartes) //
				dessinerB(); // Dessine la grille de cartes //
			} else if (style === "C") { // Cas de la maquette C (arène) //
				dessinerC(); // Dessine l'arène et la fiche //
			} else { // Par défaut maquette A (liste et fiche) //
				dessinerA(); // Dessine la liste à gauche et la fiche à droite //
			} // Fin du choix de style //
		} // Fin de dessinerContenu //

		// Redessine l'ensemble de la maquette (après Annuler par exemple) //
		function toutRedessiner() { // Rafraîchit outils, contenu et barre du bas //
			var liste = personnagesFiltres(); // Vérifie que le personnage sélectionné existe encore //
			if (liste.length > 0 && !trouverParCle(liste, ui.persoCle)) { // Si le personnage a été supprimé par Annuler //
				ui.persoCle = liste[0].cle; // Revient sur le premier personnage disponible //
			} else if (liste.length === 0) { // Si la liste est vide //
				ui.persoCle = null; // Aucun personnage sélectionné //
			} // Fin de la vérification //
			majOutils(false); // Met à jour les compteurs //
			dessinerContenu(); // Redessine la vue centrale //
			majBarreBas(); // Met à jour la barre du bas //
		} // Fin de toutRedessiner //

		majOutils(true); // Monte la barre d'outils initiale //
		dessinerContenu(); // Monte la vue centrale initiale //
		majBarreBas(); // Monte la barre du bas initiale //
	} // Fin de monterAtelier //

	// Lance l'initialisation sur chaque conteneur .at de la page //
	function demarrer() { // Point d'entrée appelé au chargement du document //
		var blocs = document.querySelectorAll(".at[data-style]"); // Trouve toutes les maquettes de la page //
		for (var i = 0; i < blocs.length; i++) { // Parcourt chaque maquette trouvée //
			monterAtelier(blocs[i]); // Construit la maquette avec ses propres données //
		} // Fin de la boucle //
	} // Fin de demarrer //

	if (document.readyState === "loading") { // Vérifie si le DOM est encore en cours de chargement //
		document.addEventListener("DOMContentLoaded", demarrer); // Attend que le DOM soit prêt //
	} else { // Si le DOM est déjà prêt //
		demarrer(); // Lance immédiatement //
	} // Fin du test de chargement //
})(); // Fin de la fonction anonyme //
