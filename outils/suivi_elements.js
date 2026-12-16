// Module d'affichage de la section « Les éléments » dans l'onglet Histoire //
(function () { // Isole les variables et fonctions du module dans une portée fermée //
	"use strict"; // Active le mode strict pour éviter les erreurs silencieuses //

	// Couleurs officielles des éléments, identiques à celles de l'Atelier //
	var COULEURS_ELEMENTS = { // Associe chaque nom d'élément à sa couleur hexadécimale //
		"Feu": "#ff8a5c", // Couleur de l'élément Feu //
		"Eau": "#6ab8ff", // Couleur de l'élément Eau //
		"Plante": "#7ed06a", // Couleur de l'élément Plante //
		"Terre": "#d3a06a", // Couleur de l'élément Terre //
		"Foudre": "#ffe066", // Couleur de l'élément Foudre //
		"Lumière": "#fff0b0", // Couleur de l'élément Lumière //
		"Ténèbres": "#b99aff", // Couleur de l'élément Ténèbres //
		"Neutre": "#c4bba9" // Couleur de l'élément Neutre //
	}; // Fin de la table des couleurs //

	// Ordre exact d'affichage demandé pour les cartes et le tableau //
	var ORDRE_ELEMENTS = ["Feu", "Eau", "Plante", "Terre", "Foudre", "Lumière", "Ténèbres", "Neutre"]; // Ordre fixe des 8 éléments //

	// Règle de répartition des éléments en 4 lignes simples //
	var LIGNES_REGLE = [ // Textes exacts de la règle affichée en haut du bloc //
		"Un élément = commun ;", // Première ligne de la règle //
		"Deux = rare, en général de haut rang ;", // Deuxième ligne de la règle //
		"Trois = très rare, réservé au rang S ou Nation ;", // Troisième ligne de la règle //
		"Au chapitre 1, un seul élément par personnage est montré, en avoir plusieurs est présenté au chapitre 2." // Quatrième ligne de la règle //
	]; // Fin des lignes de la règle //

	// Crée un nœud DOM avec une classe et un texte éventuel sans utiliser innerHTML //
	function creerEl(balise, classe, texte) { // Fabrique un élément HTML sûr //
		var el = document.createElement(balise); // Crée l'élément demandé //
		if (classe) { // Vérifie qu'une classe est fournie //
			el.className = classe; // Applique la classe CSS //
		} // Fin de la vérification de classe //
		if (texte !== undefined && texte !== null) { // Vérifie qu'un texte est fourni //
			el.textContent = String(texte); // Renseigne le texte de manière sûre //
		} // Fin de la vérification de texte //
		return el; // Retourne le nœud créé //
	} // Fin de creerEl //

	// Retourne la couleur d'un élément (ou celle de Neutre par défaut) //
	function couleurElement(nomElem) { // Cherche la couleur correspondant au nom //
		return COULEURS_ELEMENTS[nomElem] || COULEURS_ELEMENTS["Neutre"]; // Retourne la couleur trouvée //
	} // Fin de couleurElement //

	// Fabrique une pastille ronde colorée pour un élément //
	function creerPastille(nomElem, petite) { // Crée le rond de couleur décoratif //
		var classe = petite ? "elem-pastille elem-pastille-petite" : "elem-pastille"; // Choisit la taille de pastille //
		var pastille = creerEl("span", classe); // Crée le span de la pastille //
		pastille.style.backgroundColor = couleurElement(nomElem); // Applique la couleur de l'élément //
		pastille.setAttribute("aria-hidden", "true"); // Masque la pastille décorative aux lecteurs d'écran //
		return pastille; // Retourne la pastille prête //
	} // Fin de creerPastille //

	// Extrait la liste normalisée des éléments possédés par un personnage //
	function elementsDuPerso(perso) { // Gère une chaîne, un tableau ou une valeur absente //
		if (!perso || !perso.element) { // Vérifie si le champ element est vide ou nul //
			return []; // Retourne un tableau vide //
		} // Fin du cas vide //
		if (Array.isArray(perso.element)) { // Vérifie si le personnage a plusieurs éléments //
			return perso.element.filter(Boolean); // Filtre les valeurs vides éventuelles //
		} // Fin du cas tableau //
		return [perso.element]; // Retourne le nom unique dans un tableau //
	} // Fin de elementsDuPerso //

	// Ordonne les éléments selon ORDRE_ELEMENTS puis ajoute les éventuels autres //
	function trierElements(listeElements) { // Trie les objets éléments dans l'ordre demandé //
		var parNom = {}; // Dictionnaire temporaire par nom d'élément //
		var resultat = []; // Tableau final ordonné //
		var vus = {}; // Mémorise les noms déjà ajoutés //
		for (var i = 0; i < listeElements.length; i++) { // Parcourt les éléments reçus //
			var el = listeElements[i]; // Élément courant //
			if (el && el.nom) { // Vérifie la présence du nom //
				parNom[el.nom] = el; // Enregistre l'élément par son nom //
			} // Fin de la vérification //
		} // Fin de l'indexation //
		for (var j = 0; j < ORDRE_ELEMENTS.length; j++) { // Parcourt l'ordre officiel //
			var nom = ORDRE_ELEMENTS[j]; // Nom attendu //
			if (parNom[nom]) { // Vérifie que l'élément existe dans les données //
				resultat.push(parNom[nom]); // Ajoute l'élément dans l'ordre //
				vus[nom] = true; // Marque ce nom comme traité //
			} // Fin de l'ajout ordonné //
		} // Fin de la boucle sur l'ordre fixe //
		for (var k = 0; k < listeElements.length; k++) { // Ajoute d'éventuels éléments non listés //
			var autre = listeElements[k]; // Élément courant //
			if (autre && autre.nom && !vus[autre.nom]) { // Vérifie qu'il n'a pas déjà été ajouté //
				resultat.push(autre); // Ajoute l'élément supplémentaire à la fin //
			} // Fin de la vérification //
		} // Fin de la boucle complémentaire //
		return resultat; // Retourne la liste ordonnée //
	} // Fin de trierElements //

	// Construit le bloc des 4 lignes de règle //
	function construireRegle() { // Fabrique l'encadré de règle en haut du module //
		var boite = creerEl("div", "elem-regle"); // Conteneur de la règle //
		boite.appendChild(creerEl("p", "elem-regle-titre", "Règle des éléments")); // Titre de l'encadré //
		var liste = creerEl("ul", "elem-regle-liste"); // Liste des 4 lignes //
		for (var i = 0; i < LIGNES_REGLE.length; i++) { // Parcourt les 4 lignes //
			liste.appendChild(creerEl("li", null, LIGNES_REGLE[i])); // Ajoute chaque ligne //
		} // Fin de la boucle //
		boite.appendChild(liste); // Insère la liste dans l'encadré //
		return boite; // Retourne l'encadré complet //
	} // Fin de construireRegle //

	// Fabrique une ligne « label + badges d'éléments » dans une carte //
	function creerLigneBadges(titre, nomsElements) { // Affiche une liste d'éléments sous forme de pastilles //
		var ligne = creerEl("div", "elem-ligne"); // Conteneur de la ligne //
		ligne.appendChild(creerEl("span", "elem-label", titre)); // Libellé de la ligne //
		if (!nomsElements || nomsElements.length === 0) { // Cas où la liste est vide //
			ligne.appendChild(creerEl("span", "elem-vide", "Aucun")); // Indique explicitement Aucun //
			return ligne; // Retourne la ligne vide //
		} // Fin du cas vide //
		var zone = creerEl("div", "elem-badges"); // Conteneur des badges //
		for (var i = 0; i < nomsElements.length; i++) { // Parcourt chaque élément lié //
			var badge = creerEl("span", "elem-badge"); // Crée le badge //
			badge.appendChild(creerPastille(nomsElements[i], true)); // Ajoute la petite pastille //
			badge.appendChild(document.createTextNode(nomsElements[i])); // Ajoute le nom de l'élément //
			zone.appendChild(badge); // Insère le badge //
		} // Fin de la boucle //
		ligne.appendChild(zone); // Ajoute les badges à la ligne //
		return ligne; // Retourne la ligne complète //
	} // Fin de creerLigneBadges //

	// Fabrique une ligne « label + texte simple » dans une carte //
	function creerLigneTexte(titre, texte, estVide) { // Affiche une valeur textuelle dans la carte //
		var ligne = creerEl("div", "elem-ligne"); // Conteneur de la ligne //
		ligne.appendChild(creerEl("span", "elem-label", titre)); // Libellé de la ligne //
		ligne.appendChild(creerEl("span", estVide ? "elem-vide" : "elem-valeur", texte)); // Valeur ou style vide //
		return ligne; // Retourne la ligne complète //
	} // Fin de creerLigneTexte //

	// Construit la carte complète d'un élément //
	function construireCarteElement(elem, tousElements, personnages, attaques) { // Assemble toutes les infos d'un élément //
		var carte = creerEl("article", "elem-carte"); // Conteneur sémantique de la carte //
		var tete = creerEl("div", "elem-carte-tete"); // En-tête de la carte //
		tete.appendChild(creerPastille(elem.nom, false)); // Pastille de couleur de l'élément //
		tete.appendChild(creerEl("h4", "elem-carte-nom", elem.nom)); // Nom de l'élément //
		carte.appendChild(tete); // Ajoute l'en-tête //

		// 1. Fort contre (dégâts x2) //
		carte.appendChild(creerLigneBadges("Fort contre (dégâts x2)", elem.fort_contre || [])); // Relations de force //

		// 2. Faible contre (dégâts x0,5) //
		carte.appendChild(creerLigneBadges("Faible contre (dégâts x0,5)", elem.faible_contre || [])); // Relations de faiblesse //

		// 3. Craint (calculé : les éléments qui sont forts contre lui) //
		var craint = []; // Liste des éléments qui font x2 contre celui-ci //
		for (var i = 0; i < tousElements.length; i++) { // Parcourt tous les éléments //
			var autre = tousElements[i]; // Élément candidat //
			var forts = autre.fort_contre || []; // Ses cibles fortes //
			if (forts.indexOf(elem.nom) !== -1) { // Vérifie s'il est fort contre l'élément courant //
				craint.push(autre.nom); // Ajoute cet élément à la liste « Craint » //
			} // Fin de la vérification //
		} // Fin du calcul de « Craint » //
		carte.appendChild(creerLigneBadges("Craint", craint)); // Affiche les éléments craints //

		// 4. Personnages (hors monstres) et Monstres qui ont cet élément //
		var nomsPersos = []; // Noms des personnages (jouables et non jouables) //
		var nomsMonstres = []; // Noms des monstres //
		for (var pIdx = 0; pIdx < personnages.length; pIdx++) { // Parcourt tous les personnages //
			var perso = personnages[pIdx]; // Personnage courant //
			if (elementsDuPerso(perso).indexOf(elem.nom) !== -1) { // Vérifie s'il possède cet élément //
				if (perso.groupe === "monstre") { // Distingue les monstres des autres personnages //
					nomsMonstres.push(perso.nom); // Ajoute aux monstres //
				} else { // Cas des personnages jouables et non jouables //
					nomsPersos.push(perso.nom); // Ajoute aux personnages //
				} // Fin de la séparation par groupe //
			} // Fin de la vérification d'élément //
		} // Fin du parcours des personnages //

		carte.appendChild(creerLigneTexte( // Affiche la ligne des personnages //
			"Personnages", // Libellé //
			nomsPersos.length ? nomsPersos.join(", ") : "Aucun", // Noms séparés par des virgules //
			nomsPersos.length === 0 // Style atténué si aucun //
		)); // Fin de l'ajout de la ligne Personnages //

		carte.appendChild(creerLigneTexte( // Affiche la ligne des monstres //
			"Monstres", // Libellé //
			nomsMonstres.length ? nomsMonstres.join(", ") : "Aucun", // Noms séparés par des virgules //
			nomsMonstres.length === 0 // Style atténué si aucun //
		)); // Fin de l'ajout de la ligne Monstres //

		// 5. Nombre d'attaques liées à cet élément //
		var nbAttaques = 0; // Compteur d'attaques //
		for (var aIdx = 0; aIdx < attaques.length; aIdx++) { // Parcourt toutes les attaques //
			if (attaques[aIdx].element === elem.nom) { // Vérifie l'élément de l'attaque //
				nbAttaques++; // Incrémente le compteur //
			} // Fin de la vérification //
		} // Fin du comptage des attaques //
		carte.appendChild(creerLigneTexte("Attaques", String(nbAttaques), false)); // Affiche le nombre d'attaques //

		return carte; // Retourne la carte complète //
	} // Fin de construireCarteElement //

	// Construit le tableau récapitulatif des personnages jouables par élément //
	function construireTableauJouables(elementsOrdonnes, personnages) { // Permet de repérer les trous chez les jouables //
		var bloc = creerEl("div", "elem-bilan"); // Conteneur du tableau //
		bloc.appendChild(creerEl("h4", "elem-bilan-titre", "Personnages jouables par élément")); // Titre du tableau //

		var jouables = []; // Liste des personnages jouables uniquement //
		var sansElement = []; // Liste des jouables sans élément attribué //
		for (var i = 0; i < personnages.length; i++) { // Parcourt tous les personnages //
			if (personnages[i].groupe === "jouable") { // Ne garde que le groupe « jouable » //
				jouables.push(personnages[i]); // Ajoute le personnage jouable //
				if (elementsDuPerso(personnages[i]).length === 0) { // Vérifie s'il n'a aucun élément //
					sansElement.push(personnages[i].nom); // Mémorise son nom pour l'indiquer en note //
				} // Fin de la vérification sans élément //
			} // Fin du filtre jouable //
		} // Fin de la collecte des jouables //

		var wrap = creerEl("div", "elem-tableau-wrap"); // Conteneur scrollable sur petit écran //
		var table = creerEl("table", "elem-tableau"); // Tableau récapitulatif //
		var thead = creerEl("thead"); // En-tête du tableau //
		var trHead = creerEl("tr"); // Ligne d'en-tête //
		trHead.appendChild(creerEl("th", null, "Élément")); // Colonne 1 //
		trHead.appendChild(creerEl("th", null, "Jouables")); // Colonne 2 //
		trHead.appendChild(creerEl("th", null, "Personnages")); // Colonne 3 //
		thead.appendChild(trHead); // Ajoute la ligne à l'en-tête //
		table.appendChild(thead); // Ajoute l'en-tête au tableau //

		var tbody = creerEl("tbody"); // Corps du tableau //
		for (var eIdx = 0; eIdx < elementsOrdonnes.length; eIdx++) { // Une ligne par élément //
			var elem = elementsOrdonnes[eIdx]; // Élément courant //
			var noms = []; // Jouables ayant cet élément //
			for (var jIdx = 0; jIdx < jouables.length; jIdx++) { // Parcourt les jouables //
				if (elementsDuPerso(jouables[jIdx]).indexOf(elem.nom) !== -1) { // Vérifie l'élément //
					noms.push(jouables[jIdx].nom); // Ajoute le nom du personnage //
				} // Fin de la vérification //
			} // Fin du parcours des jouables //

			var tr = creerEl("tr", noms.length === 0 ? "elem-trou" : null); // Met en avant les trous (0) //
			var tdElem = creerEl("td"); // Cellule de l'élément //
			var cellWrap = creerEl("span", "elem-cell-elem"); // Conteneur pastille + nom //
			cellWrap.appendChild(creerPastille(elem.nom, true)); // Petite pastille //
			cellWrap.appendChild(document.createTextNode(elem.nom)); // Nom de l'élément //
			tdElem.appendChild(cellWrap); // Insère dans la cellule //
			tr.appendChild(tdElem); // Ajoute la cellule 1 //

			tr.appendChild(creerEl("td", "elem-compte", String(noms.length))); // Cellule 2 : nombre //
			tr.appendChild(creerEl( // Cellule 3 : liste des noms ou mention de trou //
				"td", // Balise //
				noms.length === 0 ? "elem-vide" : null, // Classe atténuée si vide //
				noms.length === 0 ? "Aucun (trou)" : noms.join(", ") // Texte //
			)); // Fin de la cellule 3 //

			tbody.appendChild(tr); // Ajoute la ligne au corps //
		} // Fin de la boucle sur les éléments //

		table.appendChild(tbody); // Ajoute le corps au tableau //
		wrap.appendChild(table); // Place le tableau dans son conteneur //
		bloc.appendChild(wrap); // Ajoute le tableau au bloc bilan //

		if (sansElement.length > 0) { // Affiche une note si des jouables n'ont pas d'élément //
			bloc.appendChild(creerEl("p", "elem-note-sans", "Sans élément attribué : " + sansElement.join(", ") + ".")); // Note factuelle //
		} // Fin de la note sans élément //

		return bloc; // Retourne le bloc bilan complet //
	} // Fin de construireTableauJouables //

	// Point d'entrée exposé sur window pour monter « Les éléments » dans le conteneur cible //
	window.monterElements = function (conteneur, donnees) { // Initialise et affiche la section //
		if (!conteneur) { // Vérifie la présence du conteneur DOM //
			return; // Sort proprement si le conteneur est absent //
		} // Fin de la vérification du conteneur //
		conteneur.textContent = ""; // Vide le conteneur avant rendu //
		if (!donnees || !Array.isArray(donnees.elements)) { // Vérifie la présence des données //
			conteneur.textContent = "Données des éléments introuvables."; // Message d'erreur clair //
			return; // Sort proprement //
		} // Fin de la vérification des données //

		var racine = creerEl("div", "elem"); // Conteneur racine du module //
		var elementsOrdonnes = trierElements(donnees.elements); // Trie les éléments dans l'ordre voulu //
		var personnages = Array.isArray(donnees.personnages) ? donnees.personnages : []; // Sécurise le tableau personnages //
		var attaques = Array.isArray(donnees.attaques) ? donnees.attaques : []; // Sécurise le tableau attaques //

		// 1) La règle en 4 lignes simples //
		racine.appendChild(construireRegle()); // Ajoute l'encadré de règle //

		// 2) Une carte par élément //
		var grille = creerEl("div", "elem-grille"); // Grille des cartes //
		for (var i = 0; i < elementsOrdonnes.length; i++) { // Parcourt chaque élément ordonné //
			grille.appendChild(construireCarteElement(elementsOrdonnes[i], elementsOrdonnes, personnages, attaques)); // Ajoute la carte //
		} // Fin de la boucle des cartes //
		racine.appendChild(grille); // Ajoute la grille //

		// 3) Le tableau récapitulatif des personnages jouables //
		racine.appendChild(construireTableauJouables(elementsOrdonnes, personnages)); // Ajoute le tableau //

		conteneur.appendChild(racine); // Insère le tout dans la page //
	}; // Fin de window.monterElements //
})(); // Exécute immédiatement la fonction englobante //
