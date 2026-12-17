// Module principal de l'Atelier Odyssey pour le site de suivi //
(function () { // Démarre une fonction anonyme pour isoler le module du reste de la page //
	"use strict"; // Active le mode strict pour attraper les erreurs courantes //

	// Table des couleurs officielles pour chaque élément du jeu //
	var COULEURS_ELEMENTS = { // Associe chaque nom d'élément à sa couleur hexadécimale //
		"Feu": "#ff8a5c", // Couleur orange chaud pour l'élément Feu //
		"Plante": "#7ed06a", // Couleur verte pour l'élément Plante //
		"Eau": "#6ab8ff", // Couleur bleue pour l'élément Eau //
		"Foudre": "#ffe066", // Couleur jaune vif pour l'élément Foudre //
		"Terre": "#d3a06a", // Couleur ocre pour l'élément Terre //
		"Lumière": "#fff0b0", // Couleur dorée claire pour l'élément Lumière //
		"Ombre": "#b99aff", // Couleur violette pour l'élément Ombre //
		"Neutre": "#c4bba9" // Couleur beige neutre pour l'élément Neutre //
	}; // Fin de la table des couleurs //

	// Liste ordonnée des éléments disponibles dans les menus //
	var LISTE_ELEMENTS = ["Neutre", "Feu", "Eau", "Plante", "Terre", "Foudre", "Lumière", "Ombre"]; // Ordre d'affichage des éléments //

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

	// Liste complète des chiffres affichés pour le héros (non modifiables) //
	var STATS_HEROS = [{ cle: "niveau", label: "Niveau" }].concat(STATS); // Ajoute le niveau devant les sept statistiques //

	// Liste des effets possibles sur une attaque //
	var EFFETS = [ // Options du menu déroulant d'effet d'attaque //
		{ valeur: "", label: "Aucun" }, // Valeur vide correspondant à null //
		{ valeur: "poison", label: "Poison" }, // Effet d'empoisonnement //
		{ valeur: "brulure", label: "Brûlure" } // Effet de brûlure //
	]; // Fin de la liste des effets //

	// Liste des emplacements d'équipement possibles pour un objet //
	var EMPLACEMENTS_OBJET = [ // Associe chaque clé JSON à son libellé en français //
		{ valeur: "", label: "Ne se porte pas" }, // Objet non équipable //
		{ valeur: "tete", label: "Tête" }, // Emplacement de la tête //
		{ valeur: "corps", label: "Corps" }, // Emplacement du torse //
		{ valeur: "jambes", label: "Jambes" }, // Emplacement des jambes //
		{ valeur: "pieds", label: "Pieds" }, // Emplacement des pieds //
		{ valeur: "arme", label: "Arme" }, // Emplacement de l'arme principale //
		{ valeur: "main_gauche", label: "Main gauche" }, // Emplacement du bouclier ou main gauche //
		{ valeur: "bague", label: "Bague" }, // Emplacement de la bague //
		{ valeur: "collier", label: "Collier" } // Emplacement du collier //
	]; // Fin de la liste des emplacements //

	// Liste des bonus chiffrés modifiables sur un objet //
	var BONUS_OBJET = [ // Associe chaque clé de bonus à son libellé en français //
		{ cle: "force", label: "Force" }, // Bonus de Force //
		{ cle: "defense", label: "Défense" }, // Bonus de Défense //
		{ cle: "esprit", label: "Esprit" }, // Bonus d'Esprit //
		{ cle: "vitesse", label: "Vitesse" }, // Bonus de Vitesse //
		{ cle: "parade", label: "Parade" } // Bonus de Parade //
	]; // Fin de la liste des bonus //

	// Définition des quatre qualités officielles d'un objet équipable //
	var QUALITES_OBJET = [ // Ordre croissant de rang pour le calcul des bonus //
		{ cle: "commune", label: "Commune", couleur: "#a0a0a0", rang: 0 }, // Qualité de base : gris //
		{ cle: "atypique", label: "Atypique", couleur: "#5cc04a", rang: 1 }, // Qualité atypique : vert //
		{ cle: "rare", label: "Rare", couleur: "#4a8fe0", rang: 2 }, // Qualité rare : bleu //
		{ cle: "epique", label: "Épique", couleur: "#b060f0", rang: 3 } // Qualité épique : violet //
	]; // Fin de la liste des qualités //

	// Table d'accès rapide aux qualités par clé //
	var QUALITES_PAR_CLE = {}; // Dictionnaire clé -> descripteur de qualité //
	for (var qi = 0; qi < QUALITES_OBJET.length; qi++) { // Parcourt les quatre qualités //
		QUALITES_PAR_CLE[QUALITES_OBJET[qi].cle] = QUALITES_OBJET[qi]; // Enregistre l'entrée //
	} // Fin de l'indexation des qualités //

	// Indique si un objet possède une qualité (équipable ou catégorie d'équipement) //
	function objetAQualite(obj) { // Vérifie emplacement ou catégorie arme/armure/habit/bijou //
		if (!obj) { return false; } // Refuse un objet absent //
		if (obj.emplacement) { return true; } // Tout objet avec un emplacement a une qualité //
		var cat = (obj.categorie || "").toLowerCase(); // Normalise la catégorie //
		return cat === "arme" || cat === "armure" || cat === "habit" || cat === "bijou"; // Catégories équipables //
	} // Fin de objetAQualite //

	// Retourne la clé de qualité normalisée d'un objet (commune par défaut) //
	function qualiteObjet(obj) { // Retourne une des quatre clés valides //
		if (obj && obj.qualite && QUALITES_PAR_CLE[obj.qualite]) { // Vérifie si la qualité est connue //
			return obj.qualite; // Retourne la qualité enregistrée //
		} // Fin de la vérification //
		return "commune"; // Qualité par défaut si absente //
	} // Fin de qualiteObjet //

	// Retourne le libellé français d'une qualité //
	function libelleQualite(cleQ) { // Convertit la clé de qualité en nom lisible //
		return QUALITES_PAR_CLE[cleQ] ? QUALITES_PAR_CLE[cleQ].label : "Commune"; // Retourne le nom ou Commune //
	} // Fin de libelleQualite //

	// Retourne le dégradé radial de fond pour teinter une case selon la qualité //
	function fondQualite(cleQ) { // Jamais de bordure colorée : uniquement le fond teinté //
		var q = QUALITES_PAR_CLE[cleQ] || QUALITES_PAR_CLE.commune; // Récupère la couleur de qualité //
		return "radial-gradient(circle, " + q.couleur + "88, " + q.couleur + "22 70%, var(--bg, #161412))"; // Dégradé demandé //
	} // Fin de fondQualite //

	// Applique la teinte de fond sur une case d'image si l'objet a une qualité //
	function appliquerFondQualite(boite, obj) { // Teinte le fond de la case sans toucher au bord //
		if (boite && objetAQualite(obj)) { // Vérifie que la boîte et la qualité existent //
			boite.style.background = fondQualite(qualiteObjet(obj)); // Applique le dégradé radial //
		} // Fin de la condition //
	} // Fin de appliquerFondQualite //

	// Retourne le libellé lisible d'un emplacement d'objet //
	function libelleEmplacement(val) { // Convertit la clé d'emplacement en texte français //
		var v = val || ""; // Normalise une valeur absente en chaîne vide //
		for (var i = 0; i < EMPLACEMENTS_OBJET.length; i++) { // Parcourt la liste des emplacements //
			if (EMPLACEMENTS_OBJET[i].valeur === v) { // Vérifie la correspondance //
				return EMPLACEMENTS_OBJET[i].label; // Retourne le libellé trouvé //
			} // Fin de la comparaison //
		} // Fin de la boucle //
		return v || "Ne se porte pas"; // Retourne la valeur brute ou le texte par défaut //
	} // Fin de libelleEmplacement //

	// Retourne le libellé lisible d'un groupe de personnage //
	function libelleGroupe(val) { // Convertit la clé de groupe en libellé français //
		for (var i = 0; i < GROUPES.length; i++) { // Parcourt les trois groupes définis //
			if (GROUPES[i].cle === val) { // Vérifie la correspondance //
				return GROUPES[i].label; // Retourne le libellé trouvé //
			} // Fin de la comparaison //
		} // Fin de la boucle //
		return formaterValeur(val); // Retourne la valeur formatée par défaut //
	} // Fin de libelleGroupe //

	// Crée une copie profonde et indépendante d'un objet ou tableau JSON //
	function copierProfond(objet) { // Duplique les données sans partager de référence //
		return JSON.parse(JSON.stringify(objet === undefined ? null : objet)); // Sérialise puis désérialise proprement //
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

	// Crée le visuel d'une icône depuis la planche ou une image de repli //
	function creerVisuelIcone(nomIcone, cleObjet, nomObjet, iconesConfig) { // Retourne un nœud DOM représentant l'icône //
		var noms = iconesConfig && Array.isArray(iconesConfig.noms) ? iconesConfig.noms : null; // Liste des noms de la planche //
		var index = (noms && nomIcone) ? noms.indexOf(nomIcone) : -1; // Cherche la position de l'icône dans la planche //
		if (index !== -1 && iconesConfig.image) { // Cas où l'icône existe dans la planche //
			var colonnes = iconesConfig.colonnes || 32; // Nombre de colonnes de la planche //
			var taille = iconesConfig.taille || 32; // Taille d'une case carrée en pixels //
			var col = index % colonnes; // Calcule la colonne de l'icône //
			var lig = Math.floor(index / colonnes); // Calcule la ligne de l'icône //
			var sprite = creerEl("div", "at-icone-sprite"); // Crée le carré découpé dans la planche //
			sprite.style.width = taille + "px"; // Fixe la largeur de la case //
			sprite.style.height = taille + "px"; // Fixe la hauteur de la case //
			sprite.style.backgroundImage = 'url("' + iconesConfig.image + '")'; // Applique l'image de la planche //
			sprite.style.backgroundPosition = (-col * taille) + "px " + (-lig * taille) + "px"; // Positionne sur la bonne case //
			sprite.setAttribute("role", "img"); // Rôle accessible d'image //
			sprite.setAttribute("aria-label", nomObjet || nomIcone); // Texte alternatif accessible //
			return sprite; // Retourne le sprite prêt //
		} // Fin du cas planche //
		var img = document.createElement("img"); // Crée une balise image de repli //
		img.src = "images/atelier/objet_" + (cleObjet || "inconnu") + ".png"; // Chemin de repli demandé //
		img.alt = nomObjet || ""; // Texte alternatif sûr //
		img.addEventListener("error", function () { // Remplace par l'initiale si le fichier n'existe pas //
			var parent = img.parentNode; // Récupère le conteneur parent //
			if (parent) { // Vérifie que le parent existe encore //
				var initiale = nomObjet ? nomObjet.charAt(0).toUpperCase() : "?"; // Prend la première lettre du nom //
				parent.textContent = initiale; // Affiche l'initiale en remplacement //
			} // Fin de la vérification du parent //
		}); // Fin de l'écouteur d'erreur //
		return img; // Retourne la balise image //
	} // Fin de creerVisuelIcone //

	// Crée un conteneur d'image pour un objet //
	function creerBoiteIcone(obj, classeBoite, iconesConfig) { // Construit le cadre d'image d'un objet //
		var boite = creerEl("div", classeBoite); // Crée le conteneur de l'image //
		if (obj) { // Vérifie que l'objet est défini //
			boite.appendChild(creerVisuelIcone(obj.icone, obj.cle, obj.nom, iconesConfig)); // Insère le visuel de l'icône //
		} else { // Cas où l'objet est absent //
			boite.textContent = "?"; // Affiche un point d'interrogation //
		} // Fin de la vérification //
		return boite; // Retourne le cadre prêt //
	} // Fin de creerBoiteIcone //

	// Résume l'effet d'un objet en une seule ligne lisible //
	function resumerEffetObjet(obj) { // Construit la phrase courte affichée sur la carte d'objet //
		var morceaux = []; // Liste des morceaux de texte à assembler //
		if (obj.soin && Number(obj.soin) > 0) { // Vérifie si l'objet rend des PV //
			morceaux.push("Rend " + obj.soin + " PV"); // Ajoute le soin en PV //
		} // Fin du test de soin //
		if (obj.releve) { // Vérifie si l'objet relève un allié KO //
			morceaux.push("Relève"); // Ajoute l'effet de réanimation //
		} // Fin du test de réanimation //
		var bonus = obj.bonus || {}; // Récupère les bonus de l'objet //
		for (var i = 0; i < BONUS_OBJET.length; i++) { // Parcourt les cinq bonus possibles //
			var val = Number(bonus[BONUS_OBJET[i].cle] || 0); // Lit la valeur numérique du bonus //
			if (val !== 0) { // Garde seulement les bonus non nuls //
				morceaux.push((val > 0 ? "+" : "") + val + " " + BONUS_OBJET[i].label); // Ajoute le bonus formaté //
			} // Fin du test non nul //
		} // Fin de la boucle des bonus //
		if (morceaux.length > 0) { // Si au moins un effet chiffré existe //
			return morceaux.join(" · "); // Assemble les effets sur une ligne //
		} // Fin de la vérification //
		if (obj.emplacement) { // Si l'objet se porte sans bonus chiffré //
			return "Équipement : " + libelleEmplacement(obj.emplacement); // Affiche l'emplacement //
		} // Fin du test d'emplacement //
		return obj.description || "Aucun effet"; // Sinon affiche la description ou un texte simple //
	} // Fin de resumerEffetObjet //

	// Fabrique la clé unique d'une réponse à une suggestion //
	function cleSuggestion(genre, cle) { // Associe le genre et la clé de l'élément //
		return String(genre || "objet") + ":" + String(cle || ""); // Retourne l'identifiant composé //
	} // Fin de cleSuggestion //

	// Traduit le code d'une réponse de suggestion en libellé français //
	function libelleReponseSuggestion(rep) { // Convertit garder, changer ou remplacer en texte lisible //
		if (rep === "garder") { return "Garder la suggestion"; } // Choix d'accepter tel quel //
		if (rep === "changer") { return "Garder, mais changer"; } // Choix d'accepter avec précision //
		if (rep === "remplacer") { return "Remplacer"; } // Choix de remplacer //
		return String(rep || ""); // Repli sûr //
	} // Fin de libelleReponseSuggestion //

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

	// Formate une valeur pour l'affichage lisible dans les fiches et les changements //
	function formaterValeur(val) { // Transforme une valeur brute en texte compréhensible //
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

	// Retourne un sujet de règles par sa clé //
	function trouverSujetRegle(sourceRegles, cleSujet) { // Cherche dans la liste des sujets //
		var sujets = (sourceRegles && Array.isArray(sourceRegles.sujets)) ? sourceRegles.sujets : []; // Liste des sujets //
		return trouverParCle(sujets, cleSujet); // Retourne le sujet ou null //
	} // Fin de trouverSujetRegle //

	// Retourne une règle précise dans un sujet //
	function trouverRegle(sourceRegles, cleSujet, cleRegle) { // Cherche la règle par sujet et clé //
		var sujet = trouverSujetRegle(sourceRegles, cleSujet); // Cherche le sujet //
		var regles = (sujet && Array.isArray(sujet.regles)) ? sujet.regles : []; // Liste des règles du sujet //
		return trouverParCle(regles, cleRegle); // Retourne la règle ou null //
	} // Fin de trouverRegle //

	// Lit une règle numérique avec une valeur de repli //
	function lireRegleNombre(sourceRegles, cleSujet, cleRegle, defaut) { // Garantit un nombre valide //
		var regle = trouverRegle(sourceRegles, cleSujet, cleRegle); // Cherche la règle //
		if (regle && regle.valeur !== null && regle.valeur !== undefined && !isNaN(Number(regle.valeur))) { // Vérifie le nombre //
			return Number(regle.valeur); // Retourne la valeur numérique //
		} // Fin de la vérification //
		return defaut; // Valeur par défaut si absente //
	} // Fin de lireRegleNombre //

	// Calcule la vie de référence au niveau n selon la règle Vie, défense et qualité //
	function vieReferenceNiveau(sourceRegles, niveau) { // Formule : VIE_REFERENCE + VIE_REFERENCE_PAR_NIVEAU * (n - 1) //
		var vie1 = lireRegleNombre(sourceRegles, "vie", "vie_reference", 60); // Vie de référence au niveau 1 //
		var parNiv = lireRegleNombre(sourceRegles, "vie", "vie_reference_par_niveau", 10 / 3); // Gain par niveau //
		var n = Math.max(1, Number(niveau || 1)); // Niveau borné à 1 minimum //
		return vie1 + parNiv * (n - 1); // Retourne la vie de référence //
	} // Fin de vieReferenceNiveau //

	// Retourne la part de vie (en fraction, ex. 0.05) pour une qualité donnée //
	function partQualiteRegle(sourceRegles, cleQ) { // Lit les pourcentages depuis les règles //
		var correspondance = { commune: ["part_commune", 5], atypique: ["part_atypique", 8], rare: ["part_rare", 11], epique: ["part_epique", 15] }; // Défauts officiels //
		var info = correspondance[cleQ] || correspondance.commune; // Prend Commune par défaut //
		return lireRegleNombre(sourceRegles, "vie", info[0], info[1]) / 100; // Convertit en fraction //
	} // Fin de partQualiteRegle //

	// Recalcule les bonus déjà > 0 d'un objet selon sa qualité, son niveau et son emplacement //
	function recalculerBonusObjet(obj, sourceRegles) { // Suit la règle : arrondi(vie(niveau) * part * (1,5 si corps)) //
		if (!obj || !objetAQualite(obj)) { return; } // Ignore les objets non équipables //
		var niv = Math.max(1, Math.min(30, Math.round(Number(obj.niveau || 1)))); // Niveau borné de 1 à 30 //
		var vie = vieReferenceNiveau(sourceRegles, niv); // Vie de référence de ce niveau //
		var part = partQualiteRegle(sourceRegles, qualiteObjet(obj)); // Part de la qualité //
		var multCorps = (obj.emplacement === "corps") ? lireRegleNombre(sourceRegles, "vie", "mult_armure_corps", 1.5) : 1; // Fois 1,5 si armure du corps //
		var valeur = Math.max(1, Math.round(vie * part * multCorps)); // Arrondi à l'entier le plus proche, au moins 1 //
		if (!obj.bonus || typeof obj.bonus !== "object") { // Initialise les bonus si absents //
			obj.bonus = {}; // Crée l'objet bonus //
		} // Fin de l'initialisation //
		for (var ib = 0; ib < BONUS_OBJET.length; ib++) { // Parcourt les 5 bonus //
			var cleB = BONUS_OBJET[ib].cle; // Clé du bonus //
			if (Number(obj.bonus[cleB] || 0) > 0) { // Recalcule uniquement les bonus déjà supérieurs à 0 //
				obj.bonus[cleB] = valeur; // Applique le nouveau bonus //
			} // Fin du test > 0 //
		} // Fin de la boucle sur les bonus //
	} // Fin de recalculerBonusObjet //

	// Calcule les dégâts d'une attaque entre deux personnages selon la formule officielle //
	function calculerDegats(attaquant, defenseur, attaque, elements, regles) { // Retourne un objet avec les dégâts et le nombre de coups //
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
		var brut = Number(attaque.puissance) + Number(statOff); // Dégâts bruts avant défense de la cible //
		var vieCible = vieReferenceNiveau(regles, defenseur.niveau || 1); // Vie de référence du niveau de la cible //
		var poidsDef = lireRegleNombre(regles, "vie", "poids_defense", 3); // Poids de la défense //
		var partRecue = vieCible / (vieCible + poidsDef * Math.max(0, Number(statDef))); // Part reçue comme Progression.part_recue //
		var base = brut * partRecue; // Dégâts après défense avant élément //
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

	// Fabrique une clé unique sans accent ni espace à partir d'un nom d'objet //
	function fabriquerCleObjet(nom, tableau) { // Crée une clé propre et unique pour un nouvel objet //
		var baseCle = String(nom || "objet") // Convertit le nom en chaîne //
			.normalize("NFD") // Décompose les lettres accentuées //
			.replace(/[\u0300-\u036f]/g, "") // Supprime les accents //
			.toLowerCase() // Passe tout en minuscules //
			.replace(/[^a-z0-9]+/g, "_") // Remplace les caractères spéciaux par des underscores //
			.replace(/^_+|_+$/g, "") || "objet"; // Retire les underscores aux extrémités //
		if (!trouverParCle(tableau, baseCle)) { // Vérifie si la clé de base est libre //
			return baseCle; // Retourne la clé directe si disponible //
		} // Fin du test d'unicité //
		var index = 2; // Commence le suffixe numérique à 2 //
		while (trouverParCle(tableau, baseCle + "_" + index)) { // Cherche le premier numéro libre //
			index++; // Passe au numéro suivant //
		} // Fin de la boucle //
		return baseCle + "_" + index; // Retourne la clé unique //
	} // Fin de fabriquerCleObjet //

	// Applique une liste d'opérations JSON sur un objet de données cible //
	function appliquerOps(cible, ops) { // Rejoue des changements enregistrés sur une copie de données //
		if (!cible || !Array.isArray(ops)) { // Vérifie que la cible et la liste sont valides //
			return; // Sort sans rien faire si invalide //
		} // Fin de la vérification //
		for (var i = 0; i < ops.length; i++) { // Parcourt chaque opération dans l'ordre //
			var op = ops[i]; // Opération courante //
			if (!op || !op.type) { // Ignore une entrée vide ou mal formée //
				continue; // Passe à l'opération suivante //
			} // Fin de la vérification de l'opération //
			if (op.type === "perso_neuf" && op.apres) { // Cas d'un nouveau personnage ajouté //
				if (!trouverParCle(cible.personnages, op.apres.cle)) { // Évite les doublons //
					cible.personnages.push(copierProfond(op.apres)); // Ajoute le personnage complet //
				} // Fin du test de doublon //
			} else if (op.type === "perso" && op.champ) { // Cas d'un champ modifié sur un personnage //
				var pMod = trouverParCle(cible.personnages, op.cle); // Cherche le personnage ciblé //
				if (pMod) { // Vérifie qu'il existe //
					pMod[op.champ] = op.apres; // Applique la nouvelle valeur //
				} // Fin du test d'existence //
			} else if (op.type === "attaque_neuve" && op.apres) { // Cas d'une nouvelle attaque ajoutée //
				if (!trouverParCle(cible.attaques, op.apres.cle)) { // Évite les doublons //
					cible.attaques.push(copierProfond(op.apres)); // Ajoute l'attaque complète //
				} // Fin du test de doublon //
			} else if (op.type === "attaque" && op.champ) { // Cas d'un champ modifié sur une attaque //
				var aMod = trouverParCle(cible.attaques, op.cle); // Cherche l'attaque ciblée //
				if (aMod) { // Vérifie qu'elle existe //
					aMod[op.champ] = op.apres; // Applique la nouvelle valeur //
				} // Fin du test d'existence //
			} else if (op.type === "donner_attaque") { // Cas d'une attaque donnée à un personnage //
				var pDon = trouverParCle(cible.personnages, op.cle); // Cherche le personnage //
				if (pDon) { // Vérifie qu'il existe //
					if (!Array.isArray(pDon.attaques)) { // Initialise le tableau si absent //
						pDon.attaques = []; // Crée une liste vide //
					} // Fin de l'initialisation //
					if (pDon.attaques.indexOf(op.apres) === -1) { // Évite les doublons //
						pDon.attaques.push(op.apres); // Ajoute la clé de l'attaque //
					} // Fin du test de doublon //
				} // Fin du test d'existence //
			} else if (op.type === "retirer_attaque") { // Cas d'une attaque retirée d'un personnage //
				var pRet = trouverParCle(cible.personnages, op.cle); // Cherche le personnage //
				if (pRet && Array.isArray(pRet.attaques)) { // Vérifie qu'il possède des attaques //
					pRet.attaques = pRet.attaques.filter(function (k) { return k !== op.avant; }); // Retire la clé d'attaque //
				} // Fin du test d'existence //
			} else if (op.type === "objet_neuf" && op.apres) { // Cas d'un nouvel objet ajouté //
				if (!Array.isArray(cible.objets)) { // Initialise le tableau d'objets si absent //
					cible.objets = []; // Crée la liste vide //
				} // Fin de l'initialisation //
				if (!trouverParCle(cible.objets, op.apres.cle)) { // Évite les doublons //
					cible.objets.push(copierProfond(op.apres)); // Ajoute l'objet complet //
				} // Fin du test de doublon //
			} else if (op.type === "objet" && op.champ) { // Cas d'un champ modifié sur un objet //
				var oMod = trouverParCle(cible.objets, op.cle); // Cherche l'objet ciblé //
				if (oMod) { // Vérifie qu'il existe //
					if (op.champ.indexOf("bonus.") === 0) { // Cas d'un bonus chiffré //
						var cleBonus = op.champ.slice(6); // Extrait le nom du bonus //
						if (!oMod.bonus || typeof oMod.bonus !== "object") { // Initialise l'objet bonus si absent //
							oMod.bonus = {}; // Crée le dictionnaire des bonus //
						} // Fin de l'initialisation //
						oMod.bonus[cleBonus] = op.apres; // Applique le nouveau bonus //
					} else { // Cas d'un champ simple de l'objet //
						oMod[op.champ] = op.apres; // Applique la nouvelle valeur //
					} // Fin de l'aiguillage bonus / champ simple //
				} // Fin du test d'existence //
			} else if (op.type === "retirer_objet") { // Cas d'un objet retiré //
				if (Array.isArray(cible.objets)) { // Vérifie que la liste d'objets existe //
					cible.objets = cible.objets.filter(function (o) { return o.cle !== op.cle; }); // Retire l'objet ciblé //
				} // Fin de la vérification //
			} else if ((op.type === "suggestion" || op.op === "suggestion") && op.cle && op.genre && op.reponse) { // Cas d'une réponse à une suggestion //
				if (!cible.reponsesSuggestions || typeof cible.reponsesSuggestions !== "object") { // Initialise le dictionnaire des réponses //
					cible.reponsesSuggestions = {}; // Crée l'objet vide //
				} // Fin de l'initialisation //
				cible.reponsesSuggestions[cleSuggestion(op.genre, op.cle)] = { // Enregistre la réponse sur l'état //
					reponse: op.reponse, // Réponse choisie //
					commentaire: op.commentaire || "" // Commentaire éventuel //
				}; // Fin de la réponse //
			} else if ((op.type === "remarque" || op.op === "remarque") && op.cle && op.genre) { // Cas d'une remarque pour Claude //
				if (!cible.remarques || typeof cible.remarques !== "object") { // Initialise le dictionnaire des remarques //
					cible.remarques = {}; // Crée l'objet vide //
				} // Fin de l'initialisation //
				var txtRemOp = (op.texte || "").trim(); // Nettoie le texte de la remarque //
				if (txtRemOp) { // Enregistre la remarque si non vide //
					cible.remarques[cleSuggestion(op.genre, op.cle)] = txtRemOp; // Stocke le texte par genre:cle //
				} else { // Sinon supprime une éventuelle remarque //
					delete cible.remarques[cleSuggestion(op.genre, op.cle)]; // Retire la clé //
				} // Fin du test de texte //
			} else if (op.type === "regle" && op.sujet && op.cle) { // Cas d'une modification de règle //
				var rCible = trouverRegle(cible.regles, op.sujet, op.cle); // Cherche la règle ciblée //
				if (rCible) { // Vérifie qu'elle existe //
					if (Array.isArray(op.cases) && rCible.type === "tableau") { // Cas d'un tableau modifié case par case //
						if (!rCible.valeur || typeof rCible.valeur !== "object") { rCible.valeur = {}; } // Initialise si absent //
						for (var ic = 0; ic < op.cases.length; ic++) { // Parcourt chaque case modifiée //
							var cMod = op.cases[ic]; // Case courante //
							if (!rCible.valeur[cMod.attaquant]) { rCible.valeur[cMod.attaquant] = {}; } // Initialise la ligne //
							rCible.valeur[cMod.attaquant][cMod.cible] = cMod.apres; // Applique le multiplicateur //
						} // Fin de la boucle sur les cases //
					} else { // Cas d'une règle simple //
						rCible.valeur = copierProfond(op.apres); // Applique la nouvelle valeur //
					} // Fin du test tableau / simple //
				} // Fin du test d'existence //
			} // Fin de l'aiguillage par type //
		} // Fin de la boucle sur les opérations //
	} // Fin de appliquerOps //

	// Compare l'état courant à la base et produit la liste des opérations JSON + annulations //
	function calculerChangements(base, etat) { // Construit les opérations pour l'envoi, le brouillon et la barre du bas //
		var liste = []; // Prépare le tableau des changements //
		var champsPerso = [ // Champs simples surveillés sur chaque personnage //
			{ cle: "nom", label: "Nom" }, // Nom du personnage //
			{ cle: "groupe", label: "Type" }, // Groupe de filtre du personnage //
			{ cle: "race", label: "Race" }, // Race du personnage //
			{ cle: "famille", label: "Famille" }, // Famille de monstre //
			{ cle: "clan", label: "Groupe" }, // Groupe ou clan du personnage //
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
			var pBase = trouverParCle(base.personnages, pAct.cle); // Personnage correspondant dans la base //
			if (!pBase) { // Cas d'un personnage créé par l'utilisateur //
				liste.push({ // Ajoute une opération perso_neuf //
					op: { // Objet simple destiné au JSON //
						type: "perso_neuf", // Type création de personnage //
						cle: pAct.cle, // Clé du nouveau personnage //
						champ: null, // Aucun champ unique //
						avant: null, // Rien avant la création //
						apres: copierProfond(pAct), // Objet personnage complet //
						dit: (pAct.nom || "Nouveau personnage") + " : ajouté" // Phrase courte en français //
					}, // Fin de l'objet op //
					annuler: (function (clePerso) { // Capture la clé pour le bouton Annuler //
						return function () { // Fonction exécutée au clic sur Annuler //
							etat.personnages = etat.personnages.filter(function (p) { return p.cle !== clePerso; }); // Retire le personnage ajouté //
						}; // Fin de la fonction d'annulation //
					})(pAct.cle) // Passe la clé courante //
				}); // Fin de l'ajout à la liste //
				continue; // Passe au personnage suivant //
			} // Fin du cas nouveau personnage //

			var nomAffiche = pAct.nom || pBase.nom || pAct.cle; // Nom utilisé dans le libellé du changement //
			for (var c = 0; c < champsPerso.length; c++) { // Parcourt chaque champ surveillé //
				var ch = champsPerso[c]; // Descripteur du champ courant //
				var estClassif = (ch.cle === "race" || ch.cle === "famille" || ch.cle === "clan"); // Teste si c'est une case texte/liste de classement //
				var vBase = pBase[ch.cle] === undefined ? (estClassif ? "" : null) : pBase[ch.cle]; // Normalise la valeur de base //
				var vAct = pAct[ch.cle] === undefined ? (estClassif ? "" : null) : pAct[ch.cle]; // Normalise la valeur actuelle //
				if (estClassif) { // Uniformise null et chaîne vide pour éviter de faux écarts //
					vBase = vBase === null ? "" : vBase; // Chaîne vide si null //
					vAct = vAct === null ? "" : vAct; // Chaîne vide si null //
				} // Fin de la normalisation //
				if (vBase !== vAct) { // Vérifie si la valeur a changé par rapport à la base //
					var txtAv = ch.cle === "groupe" ? libelleGroupe(vBase) : formaterValeur(vBase); // Formate la valeur avant //
					var txtAp = ch.cle === "groupe" ? libelleGroupe(vAct) : formaterValeur(vAct); // Formate la valeur après //
					var ditPerso = nomAffiche + " : " + ch.label + " " + txtAv + " → " + txtAp; // Phrase lisible //
					liste.push({ // Ajoute ce changement à la liste //
						op: { // Objet simple destiné au JSON //
							type: "perso", // Type modification de personnage //
							cle: pAct.cle, // Clé du personnage //
							champ: ch.cle, // Nom du champ modifié //
							avant: vBase, // Valeur avant modification //
							apres: vAct, // Valeur après modification //
							dit: ditPerso // Phrase courte en français //
						}, // Fin de l'objet op //
						annuler: (function (perso, cleChamp, valOrig) { // Capture les références pour Annuler //
							return function () { // Fonction exécutée au clic sur Annuler //
								perso[cleChamp] = valOrig; // Restaure la valeur d'origine //
							}; // Fin de la fonction d'annulation //
						})(pAct, ch.cle, vBase) // Passe le personnage, le champ et la valeur d'origine //
					}); // Fin de l'ajout du changement //
				} // Fin de la comparaison des valeurs //
			} // Fin de la boucle sur les champs //

			var attBase = pBase.attaques || []; // Liste de base des attaques du personnage //
			var attAct = pAct.attaques || []; // Liste actuelle des attaques du personnage //
			for (var a1 = 0; a1 < attAct.length; a1++) { // Cherche les attaques ajoutées au personnage //
				var cleAjout = attAct[a1]; // Clé de l'attaque présente actuellement //
				if (attBase.indexOf(cleAjout) === -1) { // Vérifie si elle était absente de la base //
					var objAjout = trouverParCle(etat.attaques, cleAjout); // Cherche les détails de l'attaque //
					var nomAjout = objAjout ? objAjout.nom : cleAjout; // Récupère le nom lisible de l'attaque //
					liste.push({ // Ajoute une ligne pour l'attaque donnée //
						op: { // Objet simple destiné au JSON //
							type: "donner_attaque", // Type ajout d'attaque à un personnage //
							cle: pAct.cle, // Clé du personnage //
							champ: "attaques", // Champ concerné //
							avant: null, // Rien avant //
							apres: cleAjout, // Clé de l'attaque ajoutée //
							dit: nomAffiche + " : attaque ajoutée (" + nomAjout + ")" // Phrase descriptive //
						}, // Fin de l'objet op //
						annuler: (function (perso, cleAtt) { // Capture le personnage et l'attaque //
							return function () { // Fonction exécutée au clic sur Annuler //
								perso.attaques = perso.attaques.filter(function (k) { return k !== cleAtt; }); // Retire l'attaque ajoutée //
							}; // Fin de la fonction d'annulation //
						})(pAct, cleAjout) // Passe les arguments capturés //
					}); // Fin de l'ajout //
				} // Fin de la vérification d'ajout //
			} // Fin de la boucle des ajouts d'attaques //

			for (var a2 = 0; a2 < attBase.length; a2++) { // Cherche les attaques retirées du personnage //
				var cleRetrait = attBase[a2]; // Clé de l'attaque présente dans la base //
				if (attAct.indexOf(cleRetrait) === -1) { // Vérifie si elle a été retirée //
					var objRetrait = trouverParCle(base.attaques, cleRetrait); // Cherche le nom dans la base //
					var nomRetrait = objRetrait ? objRetrait.nom : cleRetrait; // Nom lisible de l'attaque //
					liste.push({ // Ajoute une ligne pour le retrait //
						op: { // Objet simple destiné au JSON //
							type: "retirer_attaque", // Type retrait d'attaque d'un personnage //
							cle: pAct.cle, // Clé du personnage //
							champ: "attaques", // Champ concerné //
							avant: cleRetrait, // Clé de l'attaque retirée //
							apres: null, // Rien après //
							dit: nomAffiche + " : attaque retirée (" + nomRetrait + ")" // Phrase descriptive //
						}, // Fin de l'objet op //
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
			var attB = trouverParCle(base.attaques, attA.cle); // Attaque correspondante dans la base //
			if (!attB) { // Cas d'une nouvelle attaque créée par l'utilisateur //
				liste.push({ // Ajoute une ligne pour cette nouvelle attaque //
					op: { // Objet simple destiné au JSON //
						type: "attaque_neuve", // Type création d'attaque //
						cle: attA.cle, // Clé de l'attaque //
						champ: null, // Aucun champ unique //
						avant: null, // Rien avant //
						apres: copierProfond(attA), // Objet attaque complet //
						dit: "Nouvelle attaque : " + (attA.nom || attA.cle) // Libellé simple //
					}, // Fin de l'objet op //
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

			var nomAtt = attA.nom || attB.nom || attA.cle; // Nom affiché pour l'attaque //
			for (var ca = 0; ca < champsAttaque.length; ca++) { // Parcourt chaque champ de l'attaque //
				var cha = champsAttaque[ca]; // Descripteur du champ courant //
				var vaBase = attB[cha.cle] === undefined ? null : attB[cha.cle]; // Normalise la valeur de base //
				var vaAct = attA[cha.cle] === undefined ? null : attA[cha.cle]; // Normalise la valeur actuelle //
				if (vaBase !== vaAct) { // Compare la valeur actuelle à la valeur de base //
					var ditAtt = "Attaque " + nomAtt + " : " + cha.label + " " + formaterValeur(vaBase) + " → " + formaterValeur(vaAct); // Phrase lisible //
					liste.push({ // Ajoute la modification d'attaque //
						op: { // Objet simple destiné au JSON //
							type: "attaque", // Type modification d'attaque //
							cle: attA.cle, // Clé de l'attaque //
							champ: cha.cle, // Champ modifié //
							avant: vaBase, // Valeur avant //
							apres: vaAct, // Valeur après //
							dit: ditAtt // Phrase courte en français //
						}, // Fin de l'objet op //
						annuler: (function (att, cleChamp, valOrig) { // Capture l'attaque et la valeur de départ //
							return function () { // Fonction exécutée au clic sur Annuler //
								att[cleChamp] = valOrig; // Restaure la valeur initiale //
							}; // Fin de la fonction d'annulation //
						})(attA, cha.cle, vaBase) // Passe les arguments capturés //
					}); // Fin de l'ajout //
				} // Fin de la comparaison //
			} // Fin de la boucle sur les champs d'attaque //
		} // Fin de la boucle sur les attaques //

		if (Array.isArray(base.objets) && Array.isArray(etat.objets)) { // Compare les objets seulement s'ils sont présents //
			var champsObjet = [ // Champs simples surveillés sur chaque objet //
				{ cle: "nom", label: "Nom", defaut: "" }, // Nom de l'objet //
				{ cle: "description", label: "Description", defaut: "" }, // Description de l'objet //
				{ cle: "categorie", label: "Catégorie", defaut: "" }, // Catégorie de l'objet //
				{ cle: "icone", label: "Image", defaut: "" }, // Nom de l'icône //
				{ cle: "soin", label: "Soin (PV)", defaut: 0 }, // Points de vie rendus //
				{ cle: "emplacement", label: "Emplacement", defaut: "" }, // Emplacement d'équipement //
				{ cle: "qualite", label: "Qualité", defaut: "commune" }, // Qualité de l'objet //
				{ cle: "niveau", label: "Niveau", defaut: 1 } // Niveau de l'objet //
			]; // Fin de la liste des champs d'objet //

			for (var o = 0; o < etat.objets.length; o++) { // Parcourt chaque objet actuel //
				var objAct = etat.objets[o]; // Objet dans l'état modifié //
				var objBase = trouverParCle(base.objets, objAct.cle); // Objet correspondant dans la base //
				if (!objBase) { // Cas d'un nouvel objet créé par l'utilisateur //
					liste.push({ // Ajoute une opération objet_neuf //
						op: { // Objet simple destiné au JSON //
							type: "objet_neuf", // Type création d'objet //
							cle: objAct.cle, // Clé du nouvel objet //
							champ: null, // Aucun champ unique //
							avant: null, // Rien avant //
							apres: copierProfond(objAct), // Objet complet //
							dit: "Nouvel objet : " + (objAct.nom || objAct.cle) // Libellé lisible //
						}, // Fin de l'objet op //
						annuler: (function (cleObj) { // Capture la clé pour le bouton Annuler //
							return function () { // Fonction exécutée au clic sur Annuler //
								etat.objets = etat.objets.filter(function (item) { return item.cle !== cleObj; }); // Retire l'objet créé //
							}; // Fin de la fonction d'annulation //
						})(objAct.cle) // Passe la clé courante //
					}); // Fin de l'ajout à la liste //
					continue; // Passe à l'objet suivant //
				} // Fin du cas nouvel objet //

				var nomObj = objAct.nom || objBase.nom || objAct.cle; // Nom lisible de l'objet //
				for (var co = 0; co < champsObjet.length; co++) { // Parcourt chaque champ simple de l'objet //
					var cho = champsObjet[co]; // Descripteur du champ courant //
					var voBase = (objBase[cho.cle] === undefined || objBase[cho.cle] === null) ? cho.defaut : objBase[cho.cle]; // Normalise la valeur de base //
					var voAct = (objAct[cho.cle] === undefined || objAct[cho.cle] === null) ? cho.defaut : objAct[cho.cle]; // Normalise la valeur actuelle //
					if (voBase !== voAct) { // Vérifie si la valeur a changé //
						var txtAv = cho.cle === "emplacement" ? libelleEmplacement(voBase) : (cho.cle === "qualite" ? libelleQualite(voBase) : formaterValeur(voBase)); // Formate la valeur avant //
						var txtAp = cho.cle === "emplacement" ? libelleEmplacement(voAct) : (cho.cle === "qualite" ? libelleQualite(voAct) : formaterValeur(voAct)); // Formate la valeur après //
						liste.push({ // Ajoute le changement de champ d'objet //
							op: { // Objet simple destiné au JSON //
								type: "objet", // Type modification d'objet //
								cle: objAct.cle, // Clé de l'objet //
								champ: cho.cle, // Nom du champ modifié //
								avant: voBase, // Valeur avant //
								apres: voAct, // Valeur après //
								dit: nomObj + " : " + cho.label + " " + txtAv + " → " + txtAp // Phrase courte en français //
							}, // Fin de l'objet op //
							annuler: (function (objetRef, cleChamp, valOrig) { // Capture les références pour Annuler //
								return function () { // Fonction exécutée au clic sur Annuler //
									objetRef[cleChamp] = valOrig; // Restaure la valeur d'origine //
								}; // Fin de la fonction d'annulation //
							})(objAct, cho.cle, voBase) // Passe les arguments capturés //
						}); // Fin de l'ajout //
					} // Fin de la comparaison //
				} // Fin de la boucle sur les champs simples //

				var bonusBase = objBase.bonus || {}; // Bonus d'origine de l'objet //
				var bonusAct = objAct.bonus || {}; // Bonus actuels de l'objet //
				for (var bo = 0; bo < BONUS_OBJET.length; bo++) { // Parcourt les cinq bonus //
					var statB = BONUS_OBJET[bo]; // Descripteur du bonus courant //
					var vbBase = (bonusBase[statB.cle] === undefined || bonusBase[statB.cle] === null) ? 0 : Number(bonusBase[statB.cle]); // Valeur de base normalisée //
					var vbAct = (bonusAct[statB.cle] === undefined || bonusAct[statB.cle] === null) ? 0 : Number(bonusAct[statB.cle]); // Valeur actuelle normalisée //
					if (vbBase !== vbAct) { // Vérifie si le bonus a changé //
						liste.push({ // Ajoute le changement de bonus //
							op: { // Objet simple destiné au JSON //
								type: "objet", // Type modification d'objet //
								cle: objAct.cle, // Clé de l'objet //
								champ: "bonus." + statB.cle, // Champ bonus ciblé //
								avant: vbBase, // Valeur avant //
								apres: vbAct, // Valeur après //
								dit: nomObj + " : Bonus " + statB.label + " " + vbBase + " → " + vbAct // Phrase courte en français //
							}, // Fin de l'objet op //
							annuler: (function (objetRef, cleStat, valOrig) { // Capture les références pour Annuler //
								return function () { // Fonction exécutée au clic sur Annuler //
									if (!objetRef.bonus || typeof objetRef.bonus !== "object") { // Initialise si absent //
										objetRef.bonus = {}; // Crée l'objet bonus //
									} // Fin de la vérification //
									objetRef.bonus[cleStat] = valOrig; // Restaure le bonus d'origine //
								}; // Fin de la fonction d'annulation //
							})(objAct, statB.cle, vbBase) // Passe les arguments capturés //
						}); // Fin de l'ajout //
					} // Fin de la comparaison //
				} // Fin de la boucle sur les bonus //
			} // Fin de la boucle sur les objets actuels //

			for (var ob = 0; ob < base.objets.length; ob++) { // Cherche les objets retirés de l'état //
				var objB = base.objets[ob]; // Objet présent dans la base //
				if (!trouverParCle(etat.objets, objB.cle)) { // Vérifie s'il a été retiré //
					liste.push({ // Ajoute une opération retirer_objet //
						op: { // Objet simple destiné au JSON //
							type: "retirer_objet", // Type retrait d'objet //
							cle: objB.cle, // Clé de l'objet retiré //
							champ: null, // Aucun champ unique //
							avant: copierProfond(objB), // Copie de l'objet avant retrait //
							apres: null, // Rien après //
							dit: "Retirer l'objet : " + (objB.nom || objB.cle) // Phrase descriptive //
						}, // Fin de l'objet op //
						annuler: (function (copieObj) { // Capture la copie de l'objet //
							return function () { // Fonction exécutée au clic sur Annuler //
								if (!trouverParCle(etat.objets, copieObj.cle)) { // Évite les doublons //
									etat.objets.push(copierProfond(copieObj)); // Remet l'objet dans la liste //
								} // Fin de la vérification //
							}; // Fin de la fonction d'annulation //
						})(objB) // Passe l'objet d'origine //
					}); // Fin de l'ajout //
				} // Fin de la vérification de retrait //
			} // Fin de la boucle des retraits //
		} // Fin de la gestion des objets //

		var repBaseMap = (base && base.reponsesSuggestions) ? base.reponsesSuggestions : {}; // Réponses déjà enregistrées dans la base //
		var repEtatMap = (etat && etat.reponsesSuggestions) ? etat.reponsesSuggestions : {}; // Réponses actuelles dans l'état modifiable //
		var sugsListe = Array.isArray(etat.suggestions) ? etat.suggestions : (Array.isArray(base.suggestions) ? base.suggestions : []); // Liste des suggestions disponibles //
		var idKeys = Object.keys(repEtatMap); // Identifiants des réponses saisies //
		for (var rs = 0; rs < idKeys.length; rs++) { // Parcourt chaque réponse actuelle //
			var idSug = idKeys[rs]; // Identifiant genre:cle //
			var repAct = repEtatMap[idSug]; // Réponse actuelle //
			var repBase = repBaseMap[idSug] || null; // Réponse de référence //
			if (!repAct || !repAct.reponse) { continue; } // Ignore les entrées vides //
			var comAct = repAct.commentaire || ""; // Commentaire actuel normalisé //
			var comBase = repBase ? (repBase.commentaire || "") : ""; // Commentaire de base normalisé //
			if (!repBase || repBase.reponse !== repAct.reponse || comBase !== comAct) { // Vérifie si la réponse a changé //
				var sep = idSug.indexOf(":"); // Sépare genre et clé //
				var genreSug = sep !== -1 ? idSug.slice(0, sep) : "objet"; // Genre de la suggestion //
				var cleSug = sep !== -1 ? idSug.slice(sep + 1) : idSug; // Clé de l'élément //
				var nomSug = cleSug; // Nom par défaut //
				for (var sg = 0; sg < sugsListe.length; sg++) { // Cherche le titre lisible //
					if (sugsListe[sg].genre === genreSug && sugsListe[sg].cle === cleSug) { // Correspondance trouvée //
						nomSug = sugsListe[sg].titre || cleSug; // Utilise le titre de la suggestion //
						break; // Sort de la boucle //
					} // Fin du test //
				} // Fin de la recherche //
				var avTxt = repBase ? libelleReponseSuggestion(repBase.reponse) : "sans réponse"; // Libellé avant //
				var apTxt = libelleReponseSuggestion(repAct.reponse) + (comAct ? " (« " + comAct + " »)" : ""); // Libellé après //
				liste.push({ // Ajoute l'opération suggestion à la liste //
					op: { // Objet simple destiné au JSON //
						op: "suggestion", // Type d'opération demandé //
						type: "suggestion", // Alias de type pour l'application et l'attente //
						cle: cleSug, // Clé de l'élément //
						genre: genreSug, // "objet" ou "personnage" //
						reponse: repAct.reponse, // Réponse retenue //
						commentaire: comAct, // Commentaire saisi //
						dit: nomSug + " : " + avTxt + " → " + apTxt // Ligne avant → après //
					}, // Fin de l'objet op //
					annuler: (function (idCopie, valOrig) { // Capture l'identifiant et l'ancienne valeur //
						return function () { // Fonction exécutée au clic sur Annuler //
							if (!etat.reponsesSuggestions || typeof etat.reponsesSuggestions !== "object") { // Initialise si absent //
								etat.reponsesSuggestions = {}; // Crée le dictionnaire //
							} // Fin de la vérification //
							if (valOrig) { // Restaure l'ancienne réponse si elle existait //
								etat.reponsesSuggestions[idCopie] = copierProfond(valOrig); // Restaure la copie //
							} else { // Sinon supprime la réponse ajoutée //
								delete etat.reponsesSuggestions[idCopie]; // Retire la clé //
							} // Fin du test //
						}; // Fin de l'annulation //
					})(idSug, repBase) // Passe les arguments capturés //
				}); // Fin de l'ajout //
			} // Fin de la comparaison //
		} // Fin de la boucle sur les réponses //

		var remBaseMap = (base && base.remarques) ? base.remarques : {}; // Remarques déjà enregistrées dans la base //
		var remEtatMap = (etat && etat.remarques) ? etat.remarques : {}; // Remarques actuelles dans l'état modifiable //
		var remKeys = Object.keys(remEtatMap); // Identifiants des remarques saisies //
		for (var rk = 0; rk < remKeys.length; rk++) { // Parcourt chaque remarque actuelle //
			var idRem = remKeys[rk]; // Identifiant genre:cle //
			var txtRemAct = (remEtatMap[idRem] || "").trim(); // Texte actuel nettoyé //
			var txtRemBase = (remBaseMap[idRem] || "").trim(); // Texte de base nettoyé //
			if (!txtRemAct || txtRemAct === txtRemBase) { continue; } // Vide ou inchangé : rien à envoyer //
			var sepR = idRem.indexOf(":"); // Sépare genre et clé //
			var genreRem = sepR !== -1 ? idRem.slice(0, sepR) : "objet"; // Genre de l'élément //
			var cleRem = sepR !== -1 ? idRem.slice(sepR + 1) : idRem; // Clé de l'élément //
			var nomRem = cleRem; // Nom par défaut si introuvable //
			var cibleRem = null; // Élément correspondant pour lire son nom //
			if (genreRem === "personnage") { cibleRem = trouverParCle(etat.personnages, cleRem); } // Cherche dans les personnages //
			else if (genreRem === "attaque") { cibleRem = trouverParCle(etat.attaques, cleRem); } // Cherche dans les attaques //
			else if (genreRem === "objet") { cibleRem = trouverParCle(etat.objets, cleRem); } // Cherche dans les objets //
			else if (genreRem === "regle" && etat.regles && Array.isArray(etat.regles.sujets)) { cibleRem = trouverParCle(etat.regles.sujets, cleRem); } // Cherche dans les sujets de règles //
			if (cibleRem && cibleRem.nom) { nomRem = cibleRem.nom; } // Utilise le nom lisible //
			liste.push({ // Ajoute l'opération remarque à la liste //
				op: { // Objet simple destiné au JSON //
					op: "remarque", // Type d'opération demandé //
					type: "remarque", // Alias de type pour l'application et l'attente //
					genre: genreRem, // "objet", "personnage" ou "attaque" //
					cle: cleRem, // Clé de l'élément //
					texte: txtRemAct, // Texte de la remarque //
					dit: "Remarque sur " + nomRem + " : " + txtRemAct // Ligne lisible dans la barre du bas //
				}, // Fin de l'objet op //
				annuler: (function (idCopie, valOrig) { // Capture l'identifiant et l'ancienne valeur //
					return function () { // Fonction exécutée au clic sur Annuler //
						if (!etat.remarques || typeof etat.remarques !== "object") { // Initialise si absent //
							etat.remarques = {}; // Crée le dictionnaire //
						} // Fin de la vérification //
						if (valOrig) { // Restaure l'ancienne remarque si elle existait //
							etat.remarques[idCopie] = valOrig; // Restaure le texte //
						} else { // Sinon supprime la remarque ajoutée //
							delete etat.remarques[idCopie]; // Retire la clé //
						} // Fin du test //
					}; // Fin de l'annulation //
				})(idRem, txtRemBase) // Passe les arguments capturés //
			}); // Fin de l'ajout //
		} // Fin de la boucle sur les remarques //

		if (base.regles && Array.isArray(base.regles.sujets) && etat.regles && Array.isArray(etat.regles.sujets)) { // Compare les règles du jeu //
			for (var sr = 0; sr < etat.regles.sujets.length; sr++) { // Parcourt chaque sujet de règles //
				var sujetAct = etat.regles.sujets[sr]; // Sujet actuel //
				var sujetBase = trouverSujetRegle(base.regles, sujetAct.cle); // Sujet d'origine //
				if (!sujetBase || !Array.isArray(sujetAct.regles)) { continue; } // Ignore si absent //
				for (var rr = 0; rr < sujetAct.regles.length; rr++) { // Parcourt chaque règle du sujet //
					var rAct = sujetAct.regles[rr]; // Règle actuelle //
					var rBase = trouverParCle(sujetBase.regles, rAct.cle); // Règle d'origine //
					if (!rBase) { continue; } // Ignore si introuvable //
					var jsonAv = JSON.stringify(rBase.valeur); // Empreinte avant //
					var jsonAp = JSON.stringify(rAct.valeur); // Empreinte après //
					if (jsonAv !== jsonAp) { // Vérifie si la règle a changé //
						if (rAct.type === "tableau") { // Détaille chaque case changée pour le tableau des éléments //
							var elemsOrdre = ["Feu", "Eau", "Plante", "Terre", "Foudre", "Lumière", "Ombre"]; // Ordre des éléments //
							var casesMod = []; // Liste des cases modifiées //
							var libellesCases = []; // Textes lisibles par case //
							var formaterMult = function (v) { return "×" + String(Number(v)).replace(".", ","); }; // Formate un multiplicateur //
							for (var ia2 = 0; ia2 < elemsOrdre.length; ia2++) { // Parcourt les attaquants //
								var attN = elemsOrdre[ia2]; // Élément attaquant //
								for (var jc2 = 0; jc2 < elemsOrdre.length; jc2++) { // Parcourt les cibles //
									var cibN = elemsOrdre[jc2]; // Élément cible //
									var vAvC = (rBase.valeur && rBase.valeur[attN] && rBase.valeur[attN][cibN] !== undefined) ? Number(rBase.valeur[attN][cibN]) : 1; // Valeur avant //
									var vApC = (rAct.valeur && rAct.valeur[attN] && rAct.valeur[attN][cibN] !== undefined) ? Number(rAct.valeur[attN][cibN]) : 1; // Valeur après //
									if (vAvC !== vApC) { // Garde uniquement les cases modifiées //
										casesMod.push({ attaquant: attN, cible: cibN, avant: vAvC, apres: vApC }); // Enregistre la case //
										libellesCases.push(attN + " contre " + cibN + " : " + formaterMult(vAvC) + " → " + formaterMult(vApC)); // Libellé de la case //
									} // Fin du test de changement //
								} // Fin de la boucle cible //
							} // Fin de la boucle attaquant //
							if (casesMod.length > 0) { // Ajoute l'opération si au moins une case a changé //
								liste.push({ // Ajoute l'opération tableau à la liste //
									op: { // Objet simple destiné au JSON //
										type: "regle", // Type modification de règle //
										sujet: sujetAct.cle, // Clé du sujet //
										cle: rAct.cle, // Clé de la règle //
										cases: casesMod, // Uniquement les cases changées //
										dit: libellesCases.join(" ; ") // Chaque case changée lisiblement //
									}, // Fin de l'objet op //
									annuler: (function (regleRef, valOrig) { // Capture la règle et son ancienne valeur //
										return function () { // Fonction exécutée au clic sur Annuler //
											regleRef.valeur = copierProfond(valOrig); // Restaure la valeur d'origine //
										}; // Fin de l'annulation //
									})(rAct, rBase.valeur) // Passe les arguments capturés //
								}); // Fin de l'ajout //
							} // Fin du test casesMod //
						} else { // Cas d'une règle simple (nombre ou texte) //
							var formaterPourDit = function (val) { // Formate en % pour la part perdue en défaite //
								if (rAct.cle === "part_perdue_defaite") { // Affiche en pourcentage lisible //
									return String(Math.round(Number(val) * 10000) / 100).replace(".", ",") + " %"; // Ex. 10 % //
								} // Fin du cas pourcentage //
								return formaterValeur(val); // Format standard //
							}; // Fin de formaterPourDit //
							var txtAvR = formaterPourDit(rBase.valeur); // Texte avant //
							var txtApR = formaterPourDit(rAct.valeur); // Texte après //
							liste.push({ // Ajoute l'opération regle à la liste //
								op: { // Objet simple destiné au JSON //
									type: "regle", // Type modification de règle //
									sujet: sujetAct.cle, // Clé du sujet //
									cle: rAct.cle, // Clé de la règle //
									avant: copierProfond(rBase.valeur), // Valeur avant //
									apres: copierProfond(rAct.valeur), // Valeur après //
									dit: "Règle « " + rAct.nom + " » : " + txtAvR + " → " + txtApR // Phrase lisible //
								}, // Fin de l'objet op //
								annuler: (function (regleRef, valOrig) { // Capture la règle et son ancienne valeur //
									return function () { // Fonction exécutée au clic sur Annuler //
										regleRef.valeur = copierProfond(valOrig); // Restaure la valeur d'origine //
									}; // Fin de l'annulation //
								})(rAct, rBase.valeur) // Passe les arguments capturés //
							}); // Fin de l'ajout //
						} // Fin du test tableau / simple //
					} // Fin de la comparaison //
				} // Fin de la boucle sur les règles //
			} // Fin de la boucle sur les sujets //
		} // Fin de la gestion des règles //

		return liste; // Retourne la liste complète des changements actifs //
	} // Fin de calculerChangements //

	// Point d'entrée principal exposé sur window pour monter l'Atelier dans un conteneur //
	window.monterAtelier = function (conteneur, donnees, options) { // Initialise l'Atelier avec ses données et options //
		if (!conteneur) { // Vérifie que le conteneur DOM est bien fourni //
			return null; // Retourne null si aucun conteneur //
		} // Fin de la vérification du conteneur //
		if (conteneur.classList && !conteneur.classList.contains("at")) { // S'assure que la classe CSS principale est présente //
			conteneur.classList.add("at"); // Ajoute la classe .at au conteneur //
		} // Fin de l'ajout de classe //
		if (!donnees || !donnees.personnages) { // Vérifie que les données sont bien chargées //
			conteneur.textContent = "Données de l'Atelier introuvables."; // Affiche un message clair sans planter //
			return null; // Arrête l'initialisation //
		} // Fin de la vérification des données //

		var opts = options || {}; // Options par défaut si absentes //
		var cleBrouillon = opts.cleBrouillon || "odyssey_atelier_brouillon"; // Clé utilisée dans localStorage //
		var aObjets = Array.isArray(donnees.objets); // Indique si la section Objets est active dans les données //
		var aRegles = !!(donnees.regles && Array.isArray(donnees.regles.sujets)); // Indique si la section Règles est active //

		var source = copierProfond(donnees); // Conserve les données brutes d'origine intactes //
		if (!source.reponsesSuggestions || typeof source.reponsesSuggestions !== "object") { // Initialise les réponses aux suggestions //
			source.reponsesSuggestions = {}; // Dictionnaire vide par défaut //
		} // Fin de l'initialisation //
		if (!source.remarques || typeof source.remarques !== "object") { // Initialise les remarques pour Claude //
			source.remarques = {}; // Dictionnaire vide par défaut //
		} // Fin de l'initialisation //
		var opsEnAttente = []; // Changements déjà envoyés à Claude mais pas encore appliqués //
		var base = copierProfond(source); // Base courante (source + en attente) //
		var etat = copierProfond(base); // État modifiable affiché dans l'interface //

		// Recharge un éventuel brouillon depuis localStorage en protégeant l'accès //
		function chargerBrouillon() { // Lit les changements non envoyés sauvegardés localement //
			try { // Protège contre les blocages de stockage //
				var brut = window.localStorage.getItem(cleBrouillon); // Lit la chaîne JSON //
				if (!brut) { // Rien à restaurer si vide //
					return; // Sort de la fonction //
				} // Fin de la vérification //
				var ops = JSON.parse(brut); // Analyse le JSON du brouillon //
				appliquerOps(etat, ops); // Rejoue les changements sur l'état modifiable //
			} catch (e) { // Ignore silencieusement si localStorage est indisponible ou corrompu //
			} // Fin du try/catch //
		} // Fin de chargerBrouillon //

		// Enregistre les changements en cours dans localStorage en protégeant l'accès //
		function sauverBrouillon(ops) { // Sauvegarde ou nettoie le brouillon local //
			try { // Protège contre les blocages de stockage //
				if (ops && ops.length > 0) { // Vérifie s'il y a des changements à garder //
					window.localStorage.setItem(cleBrouillon, JSON.stringify(ops)); // Enregistre la liste JSON //
				} else { // Si aucun changement actif //
					window.localStorage.removeItem(cleBrouillon); // Supprime le brouillon devenu vide //
				} // Fin du test de longueur //
			} catch (e) { // Ignore silencieusement si localStorage est bloqué //
			} // Fin du try/catch //
		} // Fin de sauverBrouillon //

		chargerBrouillon(); // Restaure le brouillon éventuel dès le montage //

		// État local partagé entre les sous-onglets Les cartes, L'arène et Objets //
		var ui = { // Regroupe les choix visuels en cours //
			vue: "cartes", // Sous-onglet actif : "cartes", "arene" ou "objets" //
			filtre: "jouable", // Onglet de groupe actif au démarrage //
			triCartes: "role", // Mode de rangement des cartes : "role", "race", "famille" ou "clan" //
			recherche: "", // Texte tapé dans la barre de recherche //
			persoCle: null, // Clé du personnage actuellement sélectionné //
			adversaireCle: null, // Clé de l'adversaire sélectionné dans l'arène //
			adversaireManuel: false, // Indique si l'utilisateur a choisi lui-même l'adversaire //
			attaqueOuverte: null, // Clé de l'attaque dont l'éditeur est déplié //
			ficheOuverteB: false, // Indique si la fiche est ouverte sous une rangée dans Les cartes //
			filtreObjet: "toutes", // Catégorie d'objet sélectionnée //
			rechercheObjet: "", // Texte tapé dans la recherche d'objets //
			objetCle: null, // Clé de l'objet actuellement ouvert //
			groupesObjetsOuverts: {}, // Mémorise l'ouverture des groupes de qualité dans Objets //
			selecteurIconeOuvert: false, // Indique si la planche d'icônes est dépliée //
			rechercheIcone: "", // Filtre texte dans la planche d'icônes //
			confirmRetirerObjet: null, // Clé de l'objet en attente de deuxième clic pour retrait //
			timerRetirerObjet: null, // Minuteur de 5 secondes pour confirmer le retrait d'objet //
			changementsOuverts: false, // Indique si la liste des changements est dépliée //
			envoiEnCours: false, // Indique si une promesse d'envoi est en attente //
			messageEnvoi: "", // Message affiché près du bouton Envoyer à Claude //
			envoiErreur: false, // Indique si le message d'envoi est une erreur //
			confirmToutAnnuler: false, // Indique le premier appui sur Tout annuler //
			timerToutAnnuler: null, // Identifiant du minuteur de 5 secondes //
			sugOuverte: {}, // Mémorise les suggestions dont la zone de commentaire est ouverte //
			remarqueOuverte: {}, // Mémorise les zones de remarque ouvertes par genre:cle //
			sujetRegleCle: (etat.regles && Array.isArray(etat.regles.sujets) && etat.regles.sujets.length > 0) ? etat.regles.sujets[0].cle : null // Sujet actif dans Règles //
		}; // Fin de l'objet ui //

		// Vérifie si un objet a au moins un changement en attente chez Claude //
		function objetEnAttente(cleObjet) { // Sert à afficher l'étiquette ⏳ envoyé sur la carte d'objet //
			for (var i = 0; i < opsEnAttente.length; i++) { // Parcourt les opérations en attente //
				var op = opsEnAttente[i]; // Opération courante //
				if (op && (op.type === "objet" || op.type === "objet_neuf" || op.type === "retirer_objet") && op.cle === cleObjet) { // Teste la correspondance //
					return true; // L'objet est en attente //
				} // Fin du test //
			} // Fin de la boucle //
			return false; // Aucun changement en attente pour cet objet //
		} // Fin de objetEnAttente //

		// Cherche une suggestion de Claude correspondant à un genre et une clé //
		function trouverSuggestion(genre, cle) { // Retourne la suggestion ou null //
			var listeSug = Array.isArray(etat.suggestions) ? etat.suggestions : (Array.isArray(source.suggestions) ? source.suggestions : []); // Liste des suggestions //
			for (var i = 0; i < listeSug.length; i++) { // Parcourt chaque suggestion //
				if (listeSug[i] && listeSug[i].genre === genre && listeSug[i].cle === cle) { // Vérifie genre et clé //
					return listeSug[i]; // Retourne la suggestion trouvée //
				} // Fin du test //
			} // Fin de la boucle //
			return null; // Aucune suggestion trouvée //
		} // Fin de trouverSuggestion //

		// Retourne la liste des nouveaux objets proposés par Claude //
		function suggestionsNouveauxObjets() { // Filtre les suggestions d'objets de type nouveau //
			var listeSug = Array.isArray(etat.suggestions) ? etat.suggestions : (Array.isArray(source.suggestions) ? source.suggestions : []); // Liste des suggestions //
			return listeSug.filter(function (s) { // Ne garde que les nouveaux objets //
				return s && s.genre === "objet" && s.type === "nouveau"; // Teste le genre et le type //
			}); // Fin du filtrage //
		} // Fin de suggestionsNouveauxObjets //

		// Vérifie si une réponse à une suggestion a déjà été envoyée à Claude //
		function suggestionEnAttente(genre, cle) { // Sert à afficher ⏳ envoyé sur une suggestion //
			for (var i = 0; i < opsEnAttente.length; i++) { // Parcourt les opérations envoyées //
				var op = opsEnAttente[i]; // Opération courante //
				if (op && (op.type === "suggestion" || op.op === "suggestion") && op.genre === genre && op.cle === cle) { // Teste la correspondance //
					return true; // Une réponse est déjà en attente //
				} // Fin du test //
			} // Fin de la boucle //
			return false; // Aucune réponse en attente //
		} // Fin de suggestionEnAttente //

		// Construit le cadre d'image d'une suggestion de Claude //
		function creerBoiteSuggestionImage(sug, classeBoite) { // Affiche la vignette proposée ou une initiale //
			var boite = creerEl("div", classeBoite); // Conteneur de l'image //
			if (sug && sug.img) { // Cas où l'image existe //
				var img = document.createElement("img"); // Balise image //
				img.src = sug.img; // Chemin relatif de l'image proposée //
				img.alt = sug.titre || sug.cle || ""; // Texte alternatif //
				img.loading = "lazy"; // Chargement paresseux //
				boite.appendChild(img); // Insère l'image dans la boîte //
			} else { // Repli sans image //
				var texteIni = (sug && (sug.titre || sug.cle)) ? (sug.titre || sug.cle).charAt(0).toUpperCase() : "?"; // Initiale //
				boite.appendChild(creerEl("span", "at-initiale", texteIni)); // Affiche l'initiale //
			} // Fin du test d'image //
			return boite; // Retourne le cadre prêt //
		} // Fin de creerBoiteSuggestionImage //

		// Construit le cadre « 💡 Suggestion de Claude » avec ses trois boutons de réponse //
		function creerBlocSuggestion(sug, noeudActuel) { // Retourne le bloc DOM interactif de la suggestion //
			var idSug = cleSuggestion(sug.genre, sug.cle); // Identifiant unique genre:cle //
			var bloc = creerEl("div", "at-suggestion-bloc"); // Cadre principal de la suggestion //
			var enteteS = creerEl("div", "at-suggestion-entete"); // Ligne de titre //
			enteteS.appendChild(creerEl("span", "at-suggestion-titre-cadre", "💡 Suggestion de Claude")); // Titre du cadre //
			if (suggestionEnAttente(sug.genre, sug.cle)) { // Badge si déjà envoyé //
				enteteS.appendChild(creerEl("span", "at-badge-attente", "⏳ envoyé")); // Étiquette d'attente //
			} // Fin du badge attente //
			bloc.appendChild(enteteS); // Ajoute l'en-tête //

			var corpsS = creerEl("div", "at-suggestion-corps"); // Zone visuelle + texte //
			var visuelS = creerEl("div", "at-suggestion-visuel"); // Comparaison avant → après //
			if (noeudActuel) { // Si l'élément existe déjà, montre son image actuelle //
				visuelS.appendChild(noeudActuel); // Image d'aujourd'hui //
				visuelS.appendChild(creerEl("span", "at-suggestion-fleche", "→")); // Flèche de transition //
			} // Fin de l'image actuelle //
			visuelS.appendChild(creerBoiteSuggestionImage(sug, "at-sug-img")); // Image proposée par Claude //
			corpsS.appendChild(visuelS); // Ajoute le comparatif visuel //

			var texteS = creerEl("div", "at-suggestion-texte"); // Colonne titre + pourquoi //
			texteS.appendChild(creerEl("div", "at-suggestion-nom", sug.titre || sug.cle)); // Titre court de la suggestion //
			if (sug.pourquoi) { // Explication de Claude //
				texteS.appendChild(creerEl("p", "at-suggestion-pourquoi", sug.pourquoi)); // Texte explicatif //
			} // Fin du pourquoi //
			corpsS.appendChild(texteS); // Ajoute la colonne texte //
			bloc.appendChild(corpsS); // Ajoute le corps au bloc //

			var repCourante = (etat.reponsesSuggestions && etat.reponsesSuggestions[idSug]) ? etat.reponsesSuggestions[idSug] : null; // Réponse enregistrée //
			var choixOuvert = ui.sugOuverte[idSug] || (repCourante && (repCourante.reponse === "changer" || repCourante.reponse === "remplacer") ? repCourante.reponse : null); // Mode commentaire ouvert //

			var actionsS = creerEl("div", "at-suggestion-actions"); // Barre des trois boutons //
			var boutons = [ // Liste des trois réponses possibles //
				{ code: "garder", label: "Garder la suggestion" }, // Valide la proposition telle quelle //
				{ code: "changer", label: "Garder, mais changer…" }, // Valide avec commentaire obligatoire //
				{ code: "remplacer", label: "Remplacer" } // Demande autre chose avec commentaire optionnel //
			]; // Fin des boutons //

			var zoneCommentaire = creerEl("div", "at-suggestion-commentaire"); // Conteneur du champ commentaire //
			var lblCom = creerEl("label", "at-label", ""); // Libellé adapté au bouton choisi //
			var txtCom = creerEl("textarea", "at-zone"); // Zone de texte du commentaire //
			txtCom.placeholder = "Écris ta précision pour Claude..."; // Texte indicatif //
			var msgObligatoire = creerEl("div", "at-suggestion-alerte", "Commentaire obligatoire pour « Garder, mais changer… »."); // Rappel sans alert() //

			// Met à jour les classes actives des boutons et l'affichage de la zone commentaire //
			function rafraichirEtatSuggestion() { // Actualise le bloc sans perdre le focus //
				var rep = (etat.reponsesSuggestions && etat.reponsesSuggestions[idSug]) ? etat.reponsesSuggestions[idSug] : null; // Lit la réponse actuelle //
				var btnsDom = actionsS.querySelectorAll("button"); // Récupère les trois boutons //
				for (var b = 0; b < btnsDom.length; b++) { // Parcourt chaque bouton //
					var codeB = btnsDom[b].getAttribute("data-sug-rep"); // Code du bouton //
					var estActif = (rep && rep.reponse === codeB) || (!rep && choixOuvert === codeB); // Actif si choisi ou en cours //
					if (estActif) { btnsDom[b].classList.add("at-actif"); } // Met en évidence //
					else { btnsDom[b].classList.remove("at-actif"); } // Retire la mise en évidence //
				} // Fin de la boucle //
				if (choixOuvert === "changer" || choixOuvert === "remplacer") { // Affiche le champ pour ces deux choix //
					zoneCommentaire.style.display = "flex"; // Rend visible //
					lblCom.textContent = choixOuvert === "changer" ? "Ce qu'il faut changer (obligatoire)" : "Précision ou idée de remplacement (optionnel)"; // Libellé clair //
					var texteActuel = txtCom.value.trim(); // Texte saisi //
					msgObligatoire.style.display = (choixOuvert === "changer" && !texteActuel) ? "block" : "none"; // Montre l'alerte si vide //
				} else { // Cache le champ pour « Garder la suggestion » ou sans choix //
					zoneCommentaire.style.display = "none"; // Masque la zone //
					msgObligatoire.style.display = "none"; // Masque l'alerte //
				} // Fin du test d'affichage //
			} // Fin de rafraichirEtatSuggestion //

			for (var i = 0; i < boutons.length; i++) { // Crée les trois boutons //
				(function (bInfo) { // Capture les informations du bouton //
					var btnS = creerEl("button", "at-btn", bInfo.label); // Bouton standard de l'Atelier //
					btnS.type = "button"; // Type bouton standard //
					btnS.setAttribute("data-sug-rep", bInfo.code); // Attribut utile pour le ciblage //
					btnS.addEventListener("click", function () { // Gère le clic sur une réponse //
						if (!etat.reponsesSuggestions || typeof etat.reponsesSuggestions !== "object") { // Initialise si absent //
							etat.reponsesSuggestions = {}; // Crée le dictionnaire //
						} // Fin de la vérification //
						if (bInfo.code === "garder") { // Choix direct sans commentaire //
							delete ui.sugOuverte[idSug]; // Ferme un éventuel champ ouvert //
							choixOuvert = null; // Réinitialise le mode commentaire //
							etat.reponsesSuggestions[idSug] = { reponse: "garder", commentaire: "" }; // Enregistre la réponse //
							rafraichirEtatSuggestion(); // Met à jour les boutons //
							majBarreBas(); // Met à jour la barre des changements //
						} else if (bInfo.code === "changer") { // Ouvre le commentaire obligatoire //
							ui.sugOuverte[idSug] = "changer"; // Mémorise l'ouverture //
							choixOuvert = "changer"; // Passe en mode changer //
							var valTxt = txtCom.value.trim(); // Lit le commentaire déjà saisi //
							if (valTxt) { // Enregistre seulement si le commentaire est rempli //
								etat.reponsesSuggestions[idSug] = { reponse: "changer", commentaire: valTxt }; // Enregistre la réponse //
							} else if (etat.reponsesSuggestions[idSug] && etat.reponsesSuggestions[idSug].reponse !== "changer") { // Retire un autre choix précédent tant que vide //
								delete etat.reponsesSuggestions[idSug]; // Attend le commentaire obligatoire //
							} // Fin du test de saisie //
							rafraichirEtatSuggestion(); // Met à jour la zone commentaire //
							majBarreBas(); // Met à jour la barre des changements //
							txtCom.focus(); // Place le curseur dans le champ //
						} else { // Cas « Remplacer » avec commentaire optionnel //
							ui.sugOuverte[idSug] = "remplacer"; // Mémorise l'ouverture //
							choixOuvert = "remplacer"; // Passe en mode remplacer //
							etat.reponsesSuggestions[idSug] = { reponse: "remplacer", commentaire: txtCom.value.trim() }; // Enregistre immédiatement //
							rafraichirEtatSuggestion(); // Met à jour la zone commentaire //
							majBarreBas(); // Met à jour la barre des changements //
							txtCom.focus(); // Place le curseur dans le champ //
						} // Fin des trois cas //
					}); // Fin de l'écouteur //
					actionsS.appendChild(btnS); // Ajoute le bouton à la barre //
				})(boutons[i]); // Passe le descripteur du bouton //
			} // Fin de la boucle sur les boutons //
			bloc.appendChild(actionsS); // Ajoute les boutons au bloc //

			txtCom.value = repCourante ? (repCourante.commentaire || "") : ""; // Restaure le commentaire existant //
			txtCom.addEventListener("input", function () { // Enregistre le commentaire au fil de la frappe //
				if (!etat.reponsesSuggestions || typeof etat.reponsesSuggestions !== "object") { // Initialise si absent //
					etat.reponsesSuggestions = {}; // Crée le dictionnaire //
				} // Fin de la vérification //
				var texte = txtCom.value.trim(); // Texte nettoyé //
				if (choixOuvert === "changer") { // Pour changer, le commentaire est obligatoire //
					if (texte) { // Enregistre dès qu'il y a du texte //
						etat.reponsesSuggestions[idSug] = { reponse: "changer", commentaire: texte }; // Enregistre la réponse //
					} else { // Si l'utilisateur vide le champ, retire la réponse incomplète //
						delete etat.reponsesSuggestions[idSug]; // Empêche un envoi sans commentaire //
					} // Fin du test //
				} else if (choixOuvert === "remplacer") { // Pour remplacer, le commentaire est optionnel //
					etat.reponsesSuggestions[idSug] = { reponse: "remplacer", commentaire: texte }; // Met à jour le commentaire //
				} // Fin des modes //
				rafraichirEtatSuggestion(); // Met à jour l'alerte obligatoire //
				majBarreBas(); // Met à jour la barre du bas //
			}); // Fin de l'écouteur de frappe //

			zoneCommentaire.appendChild(lblCom); // Ajoute le label //
			zoneCommentaire.appendChild(txtCom); // Ajoute le champ texte //
			zoneCommentaire.appendChild(msgObligatoire); // Ajoute le message d'obligation //
			bloc.appendChild(zoneCommentaire); // Ajoute la zone commentaire au bloc //

			rafraichirEtatSuggestion(); // Initialise l'affichage des boutons et du champ //
			return bloc; // Retourne le bloc suggestion complet //
		} // Fin de creerBlocSuggestion //

		// Construit la fiche d'un nouvel objet proposé par Claude //
		function creerFicheNouvelObjetPropose(sug) { // Affiche les caractéristiques prévues et les 3 réponses //
			var fiche = creerEl("div", "at-fiche"); // Conteneur principal de la fiche //
			var objProp = (sug && sug.objet) ? sug.objet : {}; // Données de l'objet proposé //
			var entete = creerEl("div", "at-fiche-entete"); // En-tête avec image et titre //
			entete.appendChild(creerBoiteSuggestionImage(sug, "at-fiche-img")); // Image proposée //
			entete.appendChild(creerEl("h2", "at-fiche-titre", objProp.nom || sug.titre || sug.cle)); // Nom de l'objet proposé //
			entete.appendChild(creerEl("span", "at-badge-propose", "nouvel objet proposé")); // Badge distinctif //
			if (suggestionEnAttente("objet", sug.cle)) { // Badge si déjà envoyé //
				entete.appendChild(creerEl("span", "at-badge-attente", "⏳ envoyé")); // Étiquette d'attente //
			} // Fin du badge attente //
			fiche.appendChild(entete); // Insère l'en-tête //

			var details = []; // Liste des propriétés à résumer //
			if (objProp.categorie) { details.push("Catégorie : " + libelleCategorie(objProp.categorie)); } // Catégorie prévue //
			if (objProp.emplacement) { details.push("Emplacement : " + libelleEmplacement(objProp.emplacement)); } // Emplacement prévu //
			if (objProp.qualite) { details.push("Qualité : " + objProp.qualite); } // Qualité prévue //
			var effetTxt = resumerEffetObjet(objProp); // Résumé des bonus ou de l'effet //
			if (effetTxt) { details.push("Effet : " + effetTxt); } // Ajoute le résumé d'effet //
			if (details.length > 0) { // Affiche la ligne de résumé si non vide //
				fiche.appendChild(creerEl("p", "at-doux", details.join(" · "))); // Texte de synthèse //
			} // Fin du résumé //
			if (objProp.description) { // Affiche la description prévue //
				fiche.appendChild(creerEl("p", "", objProp.description)); // Description de l'objet //
			} // Fin de la description //

			fiche.appendChild(creerBlocSuggestion(sug, null)); // Ajoute le cadre Suggestion de Claude //
			return fiche; // Retourne la fiche complète //
		} // Fin de creerFicheNouvelObjetPropose //

		// Construit le bouton « 💬 Remarque » qui déplie le champ « Remarque pour Claude » //
		function creerBlocRemarque(genre, cle) { // Réutilisé sur les fiches objet, personnage et attaque //
			var idRem = cleSuggestion(genre, cle); // Identifiant unique genre:cle //
			var detailsRem = creerEl("details", "at-remarque-toggle"); // Conteneur repliable natif //
			var valActuelle = (etat.remarques && etat.remarques[idRem]) ? etat.remarques[idRem] : ""; // Texte déjà saisi //
			if (ui.remarqueOuverte[idRem] || valActuelle.trim() !== "") { // Garde ouvert si déjà déplié ou rempli //
				detailsRem.open = true; // Ouvre le champ //
			} // Fin du test d'ouverture //
			var btnRem = creerEl("summary", "at-btn", "💬 Remarque"); // Bouton d'ouverture //
			btnRem.setAttribute("data-remarque", idRem); // Attribut de ciblage demandé //
			detailsRem.appendChild(btnRem); // Ajoute le bouton au details //

			var grpRem = creerEl("div", "at-groupe-champ"); // Groupe du champ de remarque //
			var idChampRem = "at-remarque-" + genre + "-" + cle; // Identifiant unique pour le label //
			var lblRem = creerEl("label", "at-label", "Remarque pour Claude"); // Libellé demandé //
			lblRem.setAttribute("for", idChampRem); // Lie le label à la zone //
			var txtRem = creerEl("textarea", "at-zone"); // Zone de texte multi-lignes //
			txtRem.id = idChampRem; // Assigne l'identifiant //
			txtRem.rows = 2; // Deux lignes par défaut //
			txtRem.placeholder = "Écris une remarque pour Claude..."; // Texte indicatif //
			txtRem.value = valActuelle; // Restaure la valeur actuelle //
			txtRem.addEventListener("input", function () { // Enregistre en direct sans perdre le focus //
				if (!etat.remarques || typeof etat.remarques !== "object") { // Initialise si absent //
					etat.remarques = {}; // Crée le dictionnaire //
				} // Fin de l'initialisation //
				if (txtRem.value.trim() !== "") { // Enregistre si non vide //
					etat.remarques[idRem] = txtRem.value; // Stocke le texte saisi //
				} else { // Vide : rien à envoyer //
					delete etat.remarques[idRem]; // Retire la clé //
				} // Fin du test //
				majBarreBas(); // Met à jour le compteur et le brouillon //
			}); // Fin de l'écouteur de saisie //
			grpRem.appendChild(lblRem); // Ajoute le label //
			grpRem.appendChild(txtRem); // Ajoute la zone de texte //
			detailsRem.appendChild(grpRem); // Ajoute le groupe au details //

			detailsRem.addEventListener("toggle", function () { // Mémorise l'état ouvert ou fermé //
				ui.remarqueOuverte[idRem] = detailsRem.open; // Sauvegarde dans ui //
			}); // Fin de l'écouteur toggle //

			return detailsRem; // Retourne le bloc remarque //
		} // Fin de creerBlocRemarque //

		// Formate un nom de catégorie d'objet pour l'affichage //
		function libelleCategorie(cat) { // Retourne le libellé lisible d'une catégorie //
			var table = { // Correspondances connues avec accents et majuscule //
				materiau: "Matériau", tresor: "Trésor", nourriture: "Nourriture", potion: "Potion", // Catégories courantes //
				outil: "Outil", habit: "Habit", arme: "Arme", armure: "Armure", monnaie: "Monnaie", livre: "Livre" // Autres catégories //
			}; // Fin de la table //
			if (!cat) { return ""; } // Retourne vide si aucune catégorie //
			if (table[cat]) { return table[cat]; } // Retourne le libellé exact si connu //
			return cat.charAt(0).toUpperCase() + cat.slice(1); // Sinon met une majuscule au début //
		} // Fin de libelleCategorie //

		// Retourne la liste des catégories d'objets présentes avec leurs compteurs //
		function categoriesObjets() { // Construit les boutons de filtre de la partie Objets //
			var listeObj = Array.isArray(etat.objets) ? etat.objets : []; // Sécurise la liste des objets //
			var vues = {}; // Mémorise les catégories déjà rencontrées //
			var resultat = [{ cle: "toutes", label: "Toutes", nb: listeObj.length }]; // Commence par le bouton Toutes //
			var nbSug = 0; // Compte les objets concernés par une suggestion et les nouveaux objets proposés //
			for (var s0 = 0; s0 < listeObj.length; s0++) { // Compte les objets existants avec suggestion //
				if (trouverSuggestion("objet", listeObj[s0].cle)) { nbSug++; } // Incrémente si une suggestion existe //
			} // Fin du comptage existants //
			nbSug += suggestionsNouveauxObjets().length; // Ajoute les nouveaux objets proposés //
			if (nbSug > 0) { // Affiche le filtre seulement s'il y a au moins une suggestion //
				resultat.push({ cle: "__suggestions__", label: "💡 Suggestions", nb: nbSug }); // Ajoute le filtre Suggestions //
			} // Fin du test //
			for (var i = 0; i < listeObj.length; i++) { // Parcourt tous les objets //
				var cat = listeObj[i].categorie || ""; // Récupère la catégorie de l'objet //
				if (cat && !vues[cat]) { // Ajoute chaque catégorie non vide une seule fois //
					vues[cat] = true; // Marque la catégorie comme vue //
					var nbCat = listeObj.filter(function (o) { return (o.categorie || "") === cat; }).length; // Compte les objets de cette catégorie //
					resultat.push({ cle: cat, label: libelleCategorie(cat), nb: nbCat }); // Ajoute l'entrée de catégorie //
				} // Fin du test d'unicité //
			} // Fin de la boucle //
			return resultat; // Retourne la liste des filtres //
		} // Fin de categoriesObjets //

		// Retourne les objets correspondant au filtre de catégorie et à la recherche //
		function objetsFiltres() { // Filtre les objets par catégorie puis par nom //
			var listeObj = Array.isArray(etat.objets) ? etat.objets : []; // Sécurise la liste des objets //
			var terme = ui.rechercheObjet.trim().toLowerCase(); // Nettoie le texte de recherche //
			if (ui.filtreObjet === "__suggestions__") { // Cas du filtre « 💡 Suggestions (N) » //
				var resSug = listeObj.filter(function (o) { // Garde les objets existants ayant une suggestion //
					if (!trouverSuggestion("objet", o.cle)) { return false; } // Exclut les objets sans suggestion //
					if (terme && (!o.nom || o.nom.toLowerCase().indexOf(terme) === -1)) { return false; } // Applique la recherche //
					return true; // Conserve l'objet //
				}); // Fin du filtrage des existants //
				var nouvSugs = suggestionsNouveauxObjets(); // Récupère les nouveaux objets proposés //
				for (var ns = 0; ns < nouvSugs.length; ns++) { // Parcourt chaque suggestion nouveau //
					var sNouv = nouvSugs[ns]; // Suggestion courante //
					var nomNouv = (sNouv.objet && sNouv.objet.nom) ? sNouv.objet.nom : (sNouv.titre || sNouv.cle); // Nom affiché //
					if (!terme || nomNouv.toLowerCase().indexOf(terme) !== -1) { // Applique la recherche texte //
						resSug.push({ estNouvelleSuggestion: true, cle: sNouv.cle, nom: nomNouv, sug: sNouv }); // Ajoute la fiche proposée //
					} // Fin du test de recherche //
				} // Fin de la boucle //
				return resSug; // Retourne la liste mixte pour le filtre Suggestions //
			} // Fin du cas filtre Suggestions //
			return listeObj.filter(function (o) { // Parcourt tous les objets //
				if (ui.filtreObjet !== "toutes" && (o.categorie || "") !== ui.filtreObjet) { // Filtre par catégorie si ce n'est pas Toutes //
					return false; // Exclut les autres catégories //
				} // Fin du filtre de catégorie //
				if (terme && (!o.nom || o.nom.toLowerCase().indexOf(terme) === -1)) { // Teste la correspondance du nom //
					return false; // Exclut les noms qui ne contiennent pas le texte //
				} // Fin du filtre de recherche //
				return true; // Conserve l'objet //
			}); // Fin du filtrage //
		} // Fin de objetsFiltres //

		// Vérifie si un personnage a au moins un changement en attente chez Claude //
		function persoEnAttente(clePerso) { // Sert à afficher l'étiquette ⏳ envoyé sur la carte //
			var perso = trouverParCle(etat.personnages, clePerso); // Récupère le personnage //
			for (var i = 0; i < opsEnAttente.length; i++) { // Parcourt les opérations en attente //
				var op = opsEnAttente[i]; // Opération courante //
				if (!op) { // Ignore une entrée vide //
					continue; // Passe à la suivante //
				} // Fin de la vérification //
				if ((op.type === "perso" || op.type === "perso_neuf" || op.type === "donner_attaque" || op.type === "retirer_attaque") && op.cle === clePerso) { // Opération directe sur ce personnage //
					return true; // Le personnage est en attente //
				} // Fin du test direct //
				if ((op.type === "attaque" || op.type === "attaque_neuve") && perso && Array.isArray(perso.attaques) && perso.attaques.indexOf(op.cle) !== -1) { // Opération sur une attaque portée par ce personnage //
					return true; // Le personnage est concerné //
				} // Fin du test d'attaque //
			} // Fin de la boucle //
			return false; // Aucun changement en attente pour ce personnage //
		} // Fin de persoEnAttente //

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
		function ajusterAdversaireParDefaut(perso) { // Applique la règle slime / heros pour l'arène //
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
			ajusterAdversaireParDefaut(initListe[0]); // Prépare l'adversaire de départ pour l'arène //
		} else if (etat.personnages.length > 0) { // Sinon prend le premier personnage global //
			ui.persoCle = etat.personnages[0].cle; // Sélectionne ce personnage //
			ajusterAdversaireParDefaut(etat.personnages[0]); // Prépare l'adversaire de départ //
		} // Fin de l'initialisation du personnage //

		// Zones principales du DOM pour éviter de redessiner les champs pendant la frappe //
		var zoneOnglets = creerEl("div", "at-onglets"); // Barre des deux sous-onglets en haut //
		zoneOnglets.setAttribute("role", "tablist"); // Rôle accessible de barre d'onglets //
		var zoneOutils = creerEl("div", "at-outils"); // Barre des filtres et recherche //
		var zoneContenu = creerEl("div"); // Zone centrale pour Les cartes ou L'arène //
		var zoneBarreBas = creerEl("div", "at-barre-bas"); // Barre collée en bas pour les changements //
		conteneur.replaceChildren(zoneOnglets, zoneOutils, zoneContenu, zoneBarreBas); // Place les quatre zones dans le conteneur //

		// Références vers les zones mises à jour en direct sans casser le focus //
		var refAreneCalculs = null; // Conteneur des calculs de l'arène //
		var observerGrilleB = null; // Observateur de taille pour replacer la fiche en vue cartes //

		// Met à jour la barre des sous-onglets en haut //
		function majOnglets() { // Dessine « Les cartes », « L'arène » et éventuellement « Objets » //
			var onglets = [ // Définition des vues de base //
				{ cle: "cartes", label: "Les cartes" }, // Vue en grille de cartes //
				{ cle: "arene", label: "L'arène" } // Vue duel face à face //
			]; // Fin des vues de base //
			if (aObjets) { // Ajoute la partie Objets seulement si D.atelier.objets est présent //
				onglets.push({ cle: "objets", label: "Objets" }); // Troisième onglet pour les objets //
			} // Fin de la condition sur les objets //
			if (aRegles) { // Ajoute la partie Règles après Objets si les règles sont présentes //
				onglets.push({ cle: "regles", label: "Règles" }); // Quatrième onglet pour les règles du jeu //
			} // Fin de la condition sur les règles //
			var boutons = []; // Liste des boutons à insérer //
			for (var i = 0; i < onglets.length; i++) { // Parcourt les onglets disponibles //
				(function (ong) { // Capture l'onglet courant //
					var actif = (ui.vue === ong.cle); // Teste si cet onglet est actif //
					var btn = creerEl("button", "at-btn" + (actif ? " at-actif" : ""), ong.label); // Crée le bouton d'onglet //
					btn.type = "button"; // Évite toute soumission //
					btn.setAttribute("role", "tab"); // Rôle accessible d'onglet //
					btn.setAttribute("aria-selected", actif ? "true" : "false"); // État de sélection //
					btn.addEventListener("click", function () { // Bascule d'un onglet à l'autre //
						if (ui.vue === ong.cle) { // Ne fait rien si déjà actif //
							return; // Sort de l'écouteur //
						} // Fin de la vérification //
						var etaitObjets = (ui.vue === "objets"); // Mémorise si on quitte l'onglet Objets //
						var etaitRegles = (ui.vue === "regles"); // Mémorise si on quitte l'onglet Règles //
						ui.vue = ong.cle; // Change la vue active en gardant le même état //
						majOnglets(); // Met à jour l'état visuel des onglets //
						if (etaitObjets !== (ui.vue === "objets") || etaitRegles !== (ui.vue === "regles")) { // Met à jour la barre d'outils selon la vue //
							majOutils(true); // Adapte les filtres et le bouton de création //
						} // Fin de la mise à jour d'outils //
						dessinerContenu(); // Affiche la nouvelle vue avec l'état partagé //
					}); // Fin de l'écouteur //
					boutons.push(btn); // Ajoute le bouton //
				})(onglets[i]); // Passe l'onglet courant //
			} // Fin de la boucle //
			zoneOnglets.replaceChildren.apply(zoneOnglets, boutons); // Insère les onglets //
		} // Fin de majOnglets //

		// Annule la confirmation en deux touches du bouton Tout annuler //
		function reinitialiserConfirmToutAnnuler() { // Remet le bouton Tout annuler à son état normal //
			if (ui.timerToutAnnuler) { // Vérifie s'il y a un minuteur actif //
				clearTimeout(ui.timerToutAnnuler); // Annule le minuteur //
				ui.timerToutAnnuler = null; // Efface la référence //
			} // Fin du nettoyage du minuteur //
			ui.confirmToutAnnuler = false; // Repasse à l'état initial //
		} // Fin de reinitialiserConfirmToutAnnuler //

		// Met à jour la barre du bas avec le compteur, la liste, Tout annuler et Envoyer //
		function majBarreBas() { // Redessine la barre collée en bas et sauvegarde le brouillon //
			var changements = calculerChangements(base, etat); // Calcule les différences actuelles //
			var ops = []; // Extrait la liste pure des opérations JSON //
			for (var k = 0; k < changements.length; k++) { // Parcourt chaque changement //
				ops.push(changements[k].op); // Ajoute l'objet op //
			} // Fin de l'extraction //
			sauverBrouillon(ops); // Sauvegarde le brouillon dans localStorage //

			var nb = changements.length; // Nombre total de changements non envoyés //
			if (nb === 0 && ui.confirmToutAnnuler) { // Si plus aucun changement, annule la confirmation //
				reinitialiserConfirmToutAnnuler(); // Remet le bouton à zéro //
			} // Fin de la vérification //

			var texteCompteur = nb + (nb > 1 ? " changements" : " changement"); // Accorde le mot changement //

			var ligne = creerEl("div", "at-barre-ligne"); // Ligne principale de la barre du bas //
			var gauche = creerEl("div", "at-barre-gauche"); // Groupe de gauche //
			var droite = creerEl("div", "at-barre-droite"); // Groupe de droite //

			var btnToggle = creerEl("button", "at-btn", texteCompteur + (ui.changementsOuverts ? " ▲" : " ▼")); // Bouton pour ouvrir ou fermer la liste //
			btnToggle.type = "button"; // Type bouton standard //
			btnToggle.setAttribute("aria-expanded", ui.changementsOuverts ? "true" : "false"); // État accessible //
			btnToggle.addEventListener("click", function () { // Gère le clic sur le compteur //
				ui.changementsOuverts = !ui.changementsOuverts; // Inverse l'état ouvert/fermé //
				majBarreBas(); // Met à jour la barre du bas //
			}); // Fin de l'écouteur //
			gauche.appendChild(btnToggle); // Ajoute le bouton à gauche //

			if (nb > 0) { // Affiche Tout annuler seulement s'il y a des changements //
				var libelleTout = ui.confirmToutAnnuler ? "Sûr ? Touche encore" : "Tout annuler"; // Libellé selon l'étape //
				var btnToutAnnuler = creerEl("button", "at-btn at-btn-danger", libelleTout); // Bouton en deux touches //
				btnToutAnnuler.type = "button"; // Type bouton standard //
				btnToutAnnuler.disabled = ui.envoiEnCours; // Désactivé pendant l'envoi //
				btnToutAnnuler.addEventListener("click", function () { // Gère les deux appuis successifs //
					if (!ui.confirmToutAnnuler) { // Premier appui //
						ui.confirmToutAnnuler = true; // Passe à l'étape de confirmation //
						ui.timerToutAnnuler = setTimeout(function () { // Lance le retour normal après 5 secondes //
							ui.confirmToutAnnuler = false; // Revient à l'état normal //
							ui.timerToutAnnuler = null; // Efface l'identifiant //
							majBarreBas(); // Rafraîchit le bouton //
						}, 5000); // Délai de 5 secondes //
						majBarreBas(); // Affiche « Sûr ? Touche encore » //
					} else { // Deuxième appui dans les 5 secondes //
						reinitialiserConfirmToutAnnuler(); // Coupe le minuteur //
						etat = copierProfond(base); // Restaure tout à l'état de base //
						ui.sugOuverte = {}; // Referme les zones de commentaire ouvertes //
						ui.remarqueOuverte = {}; // Referme les zones de remarque ouvertes //
						ui.messageEnvoi = ""; // Efface un éventuel ancien message //
						ui.envoiErreur = false; // Réinitialise l'état d'erreur //
						sauverBrouillon([]); // Vide le brouillon //
						toutRedessiner(); // Met à jour toute l'interface //
					} // Fin du test de confirmation //
				}); // Fin de l'écouteur //
				gauche.appendChild(btnToutAnnuler); // Ajoute le bouton à gauche //
			} // Fin de la condition nb > 0 //

			if (ui.messageEnvoi) { // Affiche le message de résultat d'envoi //
				var classeMsg = ui.envoiErreur ? "at-msg-erreur" : "at-msg-envoi"; // Couleur adaptée au succès ou à l'échec //
				droite.appendChild(creerEl("span", classeMsg, ui.messageEnvoi)); // Ajoute le message //
			} // Fin de la condition sur le message //

			var btnEnvoyer = creerEl("button", "at-btn at-btn-or", ui.envoiEnCours ? "Envoi..." : "Envoyer à Claude"); // Bouton principal d'envoi //
			btnEnvoyer.type = "button"; // Type bouton standard //
			btnEnvoyer.disabled = ui.envoiEnCours || nb === 0; // Désactivé pendant l'envoi ou s'il n'y a rien à envoyer //
			btnEnvoyer.addEventListener("click", function () { // Gère l'envoi des opérations //
				if (ui.envoiEnCours || nb === 0) { // Sécurité contre les doubles clics //
					return; // Sort sans rien faire //
				} // Fin de la sécurité //
				if (typeof opts.envoyer !== "function") { // Vérifie qu'une fonction d'envoi est fournie //
					ui.messageEnvoi = "Envoi impossible : tes changements sont gardés ici."; // Message d'échec clair //
					ui.envoiErreur = true; // Marque comme erreur //
					majBarreBas(); // Met à jour la barre //
					return; // Sort de la fonction //
				} // Fin de la vérification //

				ui.envoiEnCours = true; // Verrouille le bouton pendant l'appel //
				ui.messageEnvoi = ""; // Efface le message précédent //
				ui.envoiErreur = false; // Réinitialise l'erreur //
				majBarreBas(); // Rafraîchit pour désactiver le bouton //

				var opsEnvoyees = copierProfond(ops); // Fige la liste envoyée //
				Promise.resolve().then(function () { // Lance l'appel asynchrone en capturant une éventuelle erreur synchrone //
					return opts.envoyer(opsEnvoyees); // Appelle le connecteur fourni par la page //
				}).then(function () { // Cas où l'envoi a réussi //
					opsEnAttente = opsEnAttente.concat(opsEnvoyees); // Ajoute aux changements en attente //
					base = copierProfond(source); // Repart des données brutes //
					appliquerOps(base, opsEnAttente); // Applique les changements en attente //
					etat = copierProfond(base); // Aligne l'état modifiable pour vider la liste //
					ui.sugOuverte = {}; // Referme les zones de commentaire envoyées //
					sauverBrouillon([]); // Vide le brouillon local //
					ui.envoiEnCours = false; // Déverrouille l'interface //
					ui.messageEnvoi = "✓ Envoyé"; // Affiche la confirmation //
					ui.envoiErreur = false; // Succès //
					toutRedessiner(); // Met à jour les cartes et la barre du bas //
				}).catch(function () { // Cas où l'envoi a échoué //
					ui.envoiEnCours = false; // Réactive le bouton //
					ui.messageEnvoi = "Envoi impossible : tes changements sont gardés ici."; // Message d'échec demandé //
					ui.envoiErreur = true; // Marque en erreur //
					majBarreBas(); // Met à jour sans rien perdre //
				}); // Fin du traitement de la promesse //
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
						item.appendChild(creerEl("span", "", ch.op.dit)); // Phrase courte en français //
						var btnAnnuler = creerEl("button", "at-btn", "Annuler"); // Bouton pour annuler ce changement précis //
						btnAnnuler.type = "button"; // Type bouton standard //
						btnAnnuler.disabled = ui.envoiEnCours; // Désactivé pendant l'envoi //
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

		// Met à jour la barre d'outils supérieure (filtres et bouton Nouveau personnage ou Nouvel objet) //
		function majOutils(recreerRecherche) { // Construit ou met à jour les filtres en haut //
			if (ui.vue === "regles" && aRegles) { // Masque la barre de filtres dans la vue Règles //
				zoneOutils.style.display = "none"; // Cache le bandeau d'outils //
				zoneOutils.replaceChildren(); // Vide son contenu //
				return; // Sort de la fonction //
			} // Fin du cas Règles //
			zoneOutils.style.display = ""; // Réaffiche le bandeau d'outils pour les autres vues //
			if (ui.vue === "objets" && aObjets) { // Cas de la vue Objets //
				var cats = categoriesObjets(); // Récupère toutes les catégories et leurs compteurs //
				if (!recreerRecherche && zoneOutils.querySelector("[data-cat-objet]")) { // Met à jour les boutons sans casser le focus de recherche //
					var filtresExistants = zoneOutils.querySelector(".at-filtres"); // Conteneur des filtres //
					if (filtresExistants) { // Vérifie que le conteneur existe //
						var btnsCat = []; // Prépare les boutons mis à jour //
						for (var c0 = 0; c0 < cats.length; c0++) { // Parcourt chaque catégorie //
							var cat0 = cats[c0]; // Catégorie courante //
							var btnC0 = creerEl("button", "at-btn" + (ui.filtreObjet === cat0.cle ? " at-actif" : ""), cat0.label + " (" + cat0.nb + ")"); // Bouton de catégorie //
							btnC0.type = "button"; // Type bouton standard //
							btnC0.setAttribute("data-cat-objet", cat0.cle); // Mémorise la catégorie //
							btnC0.addEventListener("click", (function (cleCat) { // Capture la catégorie //
								return function () { // Gère le clic sur un filtre de catégorie //
									ui.filtreObjet = cleCat; // Active la catégorie choisie //
									majOutils(false); // Met à jour l'état actif des boutons //
									dessinerContenu(); // Redessine la liste et la fiche d'objet //
								}; // Fin du gestionnaire //
							})(cat0.cle)); // Passe la clé de catégorie //
							btnsCat.push(btnC0); // Ajoute le bouton //
						} // Fin de la boucle //
						filtresExistants.replaceChildren.apply(filtresExistants, btnsCat); // Remplace uniquement les boutons de filtre //
						return; // Garde le champ de recherche intact //
					} // Fin de la vérification //
				} // Fin de la mise à jour légère //

				var filtresObjEl = creerEl("div", "at-filtres"); // Conteneur des boutons de catégorie //
				for (var c1 = 0; c1 < cats.length; c1++) { // Parcourt chaque catégorie //
					var cat1 = cats[c1]; // Catégorie courante //
					var btnC1 = creerEl("button", "at-btn" + (ui.filtreObjet === cat1.cle ? " at-actif" : ""), cat1.label + " (" + cat1.nb + ")"); // Bouton de filtre //
					btnC1.type = "button"; // Type bouton standard //
					btnC1.setAttribute("data-cat-objet", cat1.cle); // Mémorise la catégorie //
					btnC1.addEventListener("click", (function (cleCat) { // Capture la catégorie //
						return function () { // Gère le changement de catégorie //
							ui.filtreObjet = cleCat; // Active la catégorie //
							majOutils(false); // Met à jour les boutons actifs //
							dessinerContenu(); // Redessine la liste et la fiche d'objet //
						}; // Fin du gestionnaire //
					})(cat1.cle)); // Passe la clé de catégorie //
					filtresObjEl.appendChild(btnC1); // Ajoute le bouton //
				} // Fin de la boucle //

				var champRechObj = creerEl("input", "at-champ at-recherche"); // Champ de recherche par nom d'objet //
				champRechObj.type = "search"; // Type recherche //
				champRechObj.placeholder = "Chercher un objet..."; // Texte indicatif //
				champRechObj.setAttribute("aria-label", "Chercher un objet par nom"); // Libellé accessible //
				champRechObj.value = ui.rechercheObjet; // Valeur initiale //
				champRechObj.addEventListener("input", function () { // Filtre en direct pendant la frappe //
					ui.rechercheObjet = champRechObj.value; // Enregistre la saisie //
					dessinerContenu(); // Redessine la grille sans toucher au champ //
				}); // Fin de l'écouteur //

				var btnNouvObj = creerEl("button", "at-btn at-btn-vert", "+ Nouvel objet"); // Bouton pour créer un objet //
				btnNouvObj.type = "button"; // Type bouton standard //
				btnNouvObj.addEventListener("click", function () { // Gère la création d'un nouvel objet //
					var nomDefaut = "Nouvel objet"; // Nom de départ de l'objet //
					var cleObj = fabriquerCleObjet(nomDefaut, etat.objets); // Fabrique une clé unique sans accent //
					var nouvObj = { // Construit la fiche vierge de l'objet //
						cle: cleObj, // Clé unique //
						nom: nomDefaut, // Nom modifiable //
						categorie: (ui.filtreObjet !== "toutes" && ui.filtreObjet !== "__suggestions__") ? ui.filtreObjet : "", // Catégorie du filtre actif ou vide //
						description: "", // Description vide //
						icone: "", // Aucune icône au départ //
						soin: 0, // Aucun soin au départ //
						releve: false, // Ne relève pas par défaut //
						taille_sac: 0, // Taille de sac par défaut //
						emplacement: "", // Ne se porte pas par défaut //
						bonus: { force: 0, defense: 0, esprit: 0, vitesse: 0, parade: 0 }, // Tous les bonus à 0 //
						max: 0 // Quantité max par défaut //
					}; // Fin de l'objet //
					etat.objets.push(nouvObj); // Ajoute l'objet à l'état modifiable //
					ui.rechercheObjet = ""; // Vide la recherche pour le voir apparaître //
					champRechObj.value = ""; // Vide aussi le champ visuel //
					ui.objetCle = cleObj; // Sélectionne le nouvel objet //
					ui.selecteurIconeOuvert = false; // Garde la planche d'icônes repliée par défaut //
					majOutils(false); // Met à jour les compteurs de catégories //
					dessinerContenu(); // Affiche le nouvel objet et sa fiche //
					majBarreBas(); // Met à jour la barre des changements //
				}); // Fin de l'écouteur //

				zoneOutils.replaceChildren(filtresObjEl, champRechObj, btnNouvObj); // Insère les trois éléments dans la barre d'outils //
				return; // Termine le rendu de la barre d'outils Objets //
			} // Fin du cas vue Objets //

			if (!recreerRecherche && zoneOutils.firstChild && zoneOutils.querySelector("[data-groupe]")) { // Si seuls les compteurs changent, met à jour les libellés //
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
						ui.ficheOuverteB = false; // Referme la fiche éventuelle en vue cartes //
						var liste = personnagesFiltres(); // Récupère les personnages de ce groupe //
						ui.persoCle = liste.length > 0 ? liste[0].cle : null; // Sélectionne le premier personnage trouvé //
						if (liste.length > 0) { // Si un personnage est sélectionné //
							ajusterAdversaireParDefaut(liste[0]); // Adapte l'adversaire par défaut en vue arène //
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
				dessinerContenu(); // Redessine les cartes ou l'arène sans toucher à champRech //
			}); // Fin de l'écouteur de frappe //

			var btnNouveau = creerEl("button", "at-btn at-btn-vert", "+ Nouveau personnage"); // Bouton pour ajouter un personnage //
			btnNouveau.type = "button"; // Type bouton standard //
			btnNouveau.addEventListener("click", function () { // Gère la création d'un nouveau personnage //
				var cle = genererCleUnique(etat.personnages, "perso"); // Génère une clé unique //
				var nouveau = { // Construit la fiche vierge dans le groupe du filtre actif //
					cle: cle, // Identifiant unique //
					nom: "Nouveau personnage", // Nom par défaut modifiable //
					groupe: ui.filtre, // Groupe correspondant à l'onglet actif //
					race: "", // Race vide au départ //
					famille: "", // Famille vide au départ //
					clan: "", // Groupe (clan) vide au départ //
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
				ui.ficheOuverteB = true; // Ouvre sa fiche automatiquement en vue cartes //
				ajusterAdversaireParDefaut(nouveau); // Met à jour l'adversaire si on est en vue arène //
				majOutils(false); // Met à jour les compteurs des groupes //
				dessinerContenu(); // Affiche le nouveau personnage et sa fiche //
				majBarreBas(); // Met à jour le compteur de changements //
			}); // Fin de l'écouteur de création //

			zoneOutils.replaceChildren(filtresEl, champRech, btnNouveau); // Insère les trois éléments dans la barre d'outils //
		} // Fin de majOutils //

		// Met à jour les éléments visuels dépendants d'une frappe sans redessiner les champs //
		function apresFrappe(perso) { // Rafraîchit les aperçus et calculs pendant la frappe //
			majBarreBas(); // Met à jour le compteur et la liste des changements //
			var titres = zoneContenu.querySelectorAll('[data-nom-perso="' + perso.cle + '"]'); // Trouve les titres affichant ce nom //
			for (var i = 0; i < titres.length; i++) { // Parcourt chaque occurrence du nom //
				titres[i].textContent = perso.nom || "Sans nom"; // Met à jour le texte en direct //
			} // Fin de la boucle //
			if (ui.vue === "cartes") { // Met à jour les valeurs affichées sur la carte //
				var carteVie = zoneContenu.querySelector('[data-carte-vie="' + perso.cle + '"]'); // Trouve le texte Vie sur la carte //
				if (carteVie) { // Vérifie sa présence //
					carteVie.textContent = "Vie : " + (perso.pv === null || perso.pv === undefined ? "à définir" : perso.pv); // Met à jour la Vie //
				} // Fin de la mise à jour Vie //
				var carteForce = zoneContenu.querySelector('[data-carte-force="' + perso.cle + '"]'); // Trouve le texte Force sur la carte //
				if (carteForce) { // Vérifie sa présence //
					carteForce.textContent = "Force : " + (perso.force === null || perso.force === undefined ? "à définir" : perso.force); // Met à jour la Force //
				} // Fin de la mise à jour Force //
			} // Fin du rafraîchissement de carte //
			if (ui.vue === "arene" && refAreneCalculs) { // Recalcule les dégâts en direct dans l'arène //
				remplirCalculsArene(); // Met à jour les lignes de dégâts et de coups //
			} // Fin du rafraîchissement arène //
		} // Fin de apresFrappe //

		// Construit la fiche complète modifiable pour un personnage //
		function creerFiche(perso) { // Retourne le bloc DOM de la fiche du personnage //
			var fiche = creerEl("div", "at-fiche"); // Conteneur principal de la fiche //
			if (!perso) { // Cas où aucun personnage n'est sélectionné //
				fiche.appendChild(creerEl("p", "at-doux", "Aucun personnage sélectionné.")); // Message simple //
				return fiche; // Retourne la fiche vide //
			} // Fin de la vérification //

			var estHeros = (perso.cle === "heros"); // Détecte si la fiche est celle du héros //
			var entete = creerEl("div", "at-fiche-entete"); // En-tête avec image, nom et étiquettes //
			entete.appendChild(creerBoiteImage(perso, "at-fiche-img")); // Ajoute l'image du personnage //
			var titre = creerEl("h2", "at-fiche-titre", perso.nom || "Sans nom"); // Titre avec le nom actuel //
			titre.setAttribute("data-nom-perso", perso.cle); // Permet la mise à jour en direct //
			entete.appendChild(titre); // Ajoute le titre à l'en-tête //
			if (perso.propose === true) { // Affiche l'étiquette si proposé par Claude //
				entete.appendChild(creerEl("span", "at-badge-propose", "proposé par Claude")); // Badge de proposition //
			} // Fin de l'étiquette proposé //
			if (persoEnAttente(perso.cle)) { // Affiche l'étiquette si des changements sont en attente //
				entete.appendChild(creerEl("span", "at-badge-attente", "⏳ envoyé")); // Badge en attente //
			} // Fin de l'étiquette en attente //
			fiche.appendChild(entete); // Insère l'en-tête dans la fiche //

			var grilleChamps = creerEl("div", "at-grille-champs"); // Grille pour Nom et Élément //

			var grpNom = creerEl("div", "at-groupe-champ"); // Groupe du champ Nom //
			var idNom = "at-nom-" + ui.vue + "-" + perso.cle; // Identifiant unique pour le label //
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
			var idElem = "at-elem-" + ui.vue + "-" + perso.cle; // Identifiant unique pour le label //
			var lblElem = creerEl("label", "at-label", "Élément"); // Libellé du menu Élément //
			lblElem.setAttribute("for", idElem); // Lie le label au menu //
			var selElem = creerEl("select", "at-select"); // Liste déroulante des éléments //
			selElem.id = idElem; // Assigne l'identifiant //
			var optVide = creerEl("option", "", "à définir"); // Option pour valeur null //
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
				if (ui.vue === "cartes") { // En vue cartes, la bordure de la carte dépend de l'élément //
					dessinerContenu(); // Redessine les cartes en conservant l'élément modifié //
				} else if (ui.vue === "arene" && refAreneCalculs) { // En vue arène, le multiplicateur dépend de l'élément //
					remplirCalculsArene(); // Recalcule les dégâts //
				} // Fin des mises à jour par vue //
			}); // Fin de l'écouteur //
			grpElem.appendChild(lblElem); // Ajoute le label //
			grpElem.appendChild(selElem); // Ajoute le menu //
			grilleChamps.appendChild(grpElem); // Ajoute le groupe à la grille //

			var grpGroupe = creerEl("div", "at-groupe-champ"); // Groupe du menu Groupe //
			var idGroupe = "at-groupe-" + ui.vue + "-" + perso.cle; // Identifiant unique pour le label //
			var lblGroupe = creerEl("label", "at-label", "Type"); // Libellé du menu Type (jouable, monstre, non jouable) //
			lblGroupe.setAttribute("for", idGroupe); // Lie le label au menu //
			var selGroupe = creerEl("select", "at-select"); // Liste déroulante des groupes //
			selGroupe.id = idGroupe; // Assigne l'identifiant //
			selGroupe.disabled = estHeros; // Le héros ne change pas de groupe //
			for (var gIdx = 0; gIdx < GROUPES.length; gIdx++) { // Parcourt les trois groupes définis //
				var optG = creerEl("option", "", GROUPES[gIdx].label); // Crée une option par groupe //
				optG.value = GROUPES[gIdx].cle; // Assigne la clé du groupe //
				selGroupe.appendChild(optG); // Ajoute l'option au menu //
			} // Fin de la boucle sur les groupes //
			selGroupe.value = perso.groupe || "non jouable"; // Sélectionne le groupe actuel du personnage //
			selGroupe.addEventListener("change", function () { // Réagit au changement de groupe //
				if (estHeros) { // Empêche toute modification du groupe du héros //
					selGroupe.value = perso.groupe || "jouable"; // Restaure la valeur d'origine //
					return; // Sort sans rien modifier //
				} // Fin de la protection du héros //
				perso.groupe = selGroupe.value; // Enregistre le nouveau groupe //
				ui.filtre = perso.groupe; // Bascule sur l'onglet du nouveau groupe //
				ui.persoCle = perso.cle; // Garde le personnage sélectionné dans son nouvel onglet //
				if (ui.vue === "arene") { // Adapte l'adversaire par défaut en vue arène //
					ajusterAdversaireParDefaut(perso); // Met à jour l'adversaire si nécessaire //
				} // Fin du cas arène //
				majOutils(false); // Met à jour les compteurs des onglets //
				dessinerContenu(); // Affiche le personnage dans son nouvel onglet //
				majBarreBas(); // Met à jour la barre des changements //
			}); // Fin de l'écouteur //
			grpGroupe.appendChild(lblGroupe); // Ajoute le label //
			grpGroupe.appendChild(selGroupe); // Ajoute le menu //
			grilleChamps.appendChild(grpGroupe); // Ajoute le groupe à la grille //

			fiche.appendChild(grilleChamps); // Ajoute la grille Nom / Élément / Groupe à la fiche //

			var grilleClassif = creerEl("div", "at-grille-champs-3"); // Ligne de 3 champs : Race, Famille et Groupe //

			// Liste les races définies dans regles.json (sujet "races") sans les précisions entre parenthèses //
			var racesDispos = []; // Tableau des noms de races //
			var sujetRaces = trouverSujetRegle(etat.regles, "races"); // Cherche le sujet des races //
			if (sujetRaces && Array.isArray(sujetRaces.regles)) { // Parcourt les règles du sujet //
				for (var ir0 = 0; ir0 < sujetRaces.regles.length; ir0++) { // Parcourt chaque règle de race //
					var nomR0 = String(sujetRaces.regles[ir0].nom || "").split(" — ")[0].replace(/\s*\([^)]*\)\s*/g, "").trim(); // Extrait le nom court //
					if (nomR0 && racesDispos.indexOf(nomR0) === -1) { racesDispos.push(nomR0); } // Ajoute sans doublon //
				} // Fin de la boucle sur les règles //
			} // Fin du test sujetRaces //
			if (racesDispos.length === 0) { racesDispos = ["Humains", "Elfes", "Gobelins", "Nains", "Bêtes"]; } // Valeurs de secours //

			var grpRace = creerEl("div", "at-groupe-champ"); // Conteneur du champ Race //
			var idRace = "at-race-" + ui.vue + "-" + perso.cle; // Identifiant unique //
			var lblRace = creerEl("label", "at-label", "Race"); // Libellé Race //
			lblRace.setAttribute("for", idRace); // Lie le label au menu //
			var selRace = creerEl("select", "at-select"); // Liste déroulante des races //
			selRace.id = idRace; // Assigne l'identifiant //
			var optRaceVide = creerEl("option", "", ""); // Option vide //
			optRaceVide.value = ""; // Valeur vide //
			selRace.appendChild(optRaceVide); // Ajoute l'option vide //
			for (var ir1 = 0; ir1 < racesDispos.length; ir1++) { // Parcourt les races de regles.json //
				var optR = creerEl("option", "", racesDispos[ir1]); // Option de race //
				optR.value = racesDispos[ir1]; // Assigne la valeur //
				selRace.appendChild(optR); // Ajoute au menu //
			} // Fin de la boucle //
			var optInconnu = creerEl("option", "", "Inconnu"); // Option Inconnu (ex. Sept) //
			optInconnu.value = "Inconnu"; // Valeur Inconnu //
			selRace.appendChild(optInconnu); // Ajoute l'option Inconnu //
			selRace.value = perso.race || ""; // Sélectionne la race actuelle //
			selRace.addEventListener("change", function () { // Enregistre le changement de race //
				perso.race = selRace.value; // Met à jour la race //
				majBarreBas(); // Met à jour la barre des changements //
			}); // Fin de l'écouteur //
			grpRace.appendChild(lblRace); // Ajoute le label //
			grpRace.appendChild(selRace); // Ajoute le menu //
			grilleClassif.appendChild(grpRace); // Ajoute à la ligne //

			// Crée un champ texte avec propositions déjà utilisées (Famille ou Groupe) //
			var ajouterChampPropose = function (cleChamp, titreChamp) { // Fabrique Famille ou Groupe //
				var grpC = creerEl("div", "at-groupe-champ"); // Conteneur du champ //
				var idC = "at-" + cleChamp + "-" + ui.vue + "-" + perso.cle; // Identifiant unique //
				var idList = idC + "-list"; // Identifiant de la liste de propositions //
				var lblC = creerEl("label", "at-label", titreChamp); // Libellé //
				lblC.setAttribute("for", idC); // Lie au champ //
				var inpC = creerEl("input", "at-champ"); // Champ texte //
				inpC.id = idC; // Assigne l'identifiant //
				inpC.type = "text"; // Type texte //
				inpC.setAttribute("list", idList); // Lie aux propositions existantes //
				inpC.value = perso[cleChamp] || ""; // Valeur actuelle //
				var dlC = creerEl("datalist", ""); // Liste des propositions déjà utilisées //
				dlC.id = idList; // Assigne l'identifiant de datalist //
				var vus = []; // Évite les doublons //
				for (var ip = 0; ip < etat.personnages.length; ip++) { // Parcourt tous les personnages //
					var valP = String(etat.personnages[ip][cleChamp] || "").trim(); // Lit la valeur //
					if (valP && vus.indexOf(valP) === -1) { vus.push(valP); } // Mémorise si non vide et unique //
				} // Fin de la boucle //
				vus.sort(function (a, b) { return a.localeCompare(b, "fr"); }); // Trie par ordre alphabétique //
				for (var iv = 0; iv < vus.length; iv++) { // Remplit la datalist //
					var optD = creerEl("option", "", ""); // Option de suggestion //
					optD.value = vus[iv]; // Valeur proposée //
					dlC.appendChild(optD); // Ajoute à la datalist //
				} // Fin de la boucle //
				inpC.addEventListener("input", function () { // Enregistre pendant la frappe //
					perso[cleChamp] = inpC.value; // Met à jour le champ //
					majBarreBas(); // Met à jour la barre des changements //
				}); // Fin de l'écouteur //
				grpC.appendChild(lblC); // Ajoute le label //
				grpC.appendChild(inpC); // Ajoute le champ //
				grpC.appendChild(dlC); // Ajoute la datalist //
				grilleClassif.appendChild(grpC); // Ajoute à la ligne //
			}; // Fin de ajouterChampPropose //

			ajouterChampPropose("famille", "Famille"); // Champ Famille avec propositions //
			ajouterChampPropose("clan", "Groupe"); // Champ Groupe (clan) avec propositions //
			fiche.appendChild(grilleClassif); // Insère la ligne Race / Famille / Groupe dans la fiche //

			var grpHist = creerEl("div", "at-groupe-champ"); // Groupe de la zone Histoire //
			var idHist = "at-hist-" + ui.vue + "-" + perso.cle; // Identifiant unique pour le label //
			var lblHist = creerEl("label", "at-label", "Histoire"); // Libellé de la zone Histoire //
			lblHist.setAttribute("for", idHist); // Lie le label à la zone de texte //
			var txtHist = creerEl("textarea", "at-zone"); // Zone de texte multi-lignes //
			txtHist.id = idHist; // Assigne l'identifiant //
			txtHist.placeholder = "à définir"; // Texte indicatif si vide //
			txtHist.value = perso.histoire || ""; // Remplit avec l'histoire actuelle //
			txtHist.addEventListener("input", function () { // Met à jour en direct sans perdre le curseur //
				perso.histoire = txtHist.value === "" ? null : txtHist.value; // Enregistre le texte ou null si vide //
				apresFrappe(perso); // Met à jour la barre des changements //
			}); // Fin de l'écouteur //
			grpHist.appendChild(lblHist); // Ajoute le label //
			grpHist.appendChild(txtHist); // Ajoute la zone de texte //
			fiche.appendChild(grpHist); // Insère la zone Histoire dans la fiche //

			if (estHeros) { // Affiche la phrase explicative quand il s'agit du héros //
				fiche.appendChild(creerEl("p", "at-info-heros", "Les chiffres du héros viennent de sa progression dans le jeu.")); // Note non modifiable //
			} // Fin du message spécifique au héros //

			var listeStats = estHeros ? STATS_HEROS : STATS; // Choisit les 8 chiffres pour le héros, sinon les 7 modifiables //
			var statsGrille = creerEl("div", "at-stats-grille"); // Grille pour les chiffres //
			for (var s = 0; s < listeStats.length; s++) { // Parcourt chaque statistique à afficher //
				(function (stat) { // Capture la statistique courante //
					var blocStat = creerEl("div", "at-groupe-champ"); // Conteneur de la statistique //
					var idStat = "at-stat-" + ui.vue + "-" + perso.cle + "-" + stat.cle; // Identifiant unique //
					var lblStat = creerEl("label", "at-label", stat.label); // Libellé en français //
					lblStat.setAttribute("for", idStat); // Lie le label au champ nombre //
					blocStat.appendChild(lblStat); // Ajoute le libellé //

					var inpStat = creerEl("input", "at-champ"); // Champ numérique du chiffre //
					inpStat.id = idStat; // Assigne l'identifiant //
					inpStat.type = "number"; // Clavier numérique sur téléphone //
					inpStat.min = "0"; // Empêche les valeurs négatives //
					inpStat.placeholder = "à définir"; // Texte affiché quand la valeur est null //
					inpStat.value = (perso[stat.cle] === null || perso[stat.cle] === undefined) ? "" : String(perso[stat.cle]); // Affiche vide si null //
					inpStat.setAttribute("data-stat-champ", stat.cle); // Attribut pratique pour le ciblage //

					if (estHeros) { // Cas du héros : champ désactivé sans boutons - et + //
						inpStat.disabled = true; // Empêche toute modification //
						blocStat.appendChild(inpStat); // Ajoute le champ en lecture seule //
					} else { // Cas normal : boutons - et + autour du champ //
						var stepper = creerEl("div", "at-stepper"); // Boîte avec boutons - et + //
						var btnMoins = creerEl("button", "at-btn", "−"); // Bouton pour diminuer le chiffre //
						btnMoins.type = "button"; // Type bouton standard //
						btnMoins.setAttribute("aria-label", "Diminuer " + stat.label); // Libellé accessible //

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
						blocStat.appendChild(stepper); // Ajoute le stepper //
					} // Fin du cas modifiable //

					statsGrille.appendChild(blocStat); // Ajoute la statistique à la grille //
				})(listeStats[s]); // Passe la statistique courante //
			} // Fin de la boucle sur les statistiques //
			fiche.appendChild(statsGrille); // Insère la grille des chiffres dans la fiche //

			// Section des attaques du personnage (toujours modifiable même pour le héros) //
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
				if (!Array.isArray(perso.attaques)) { // S'assure que le tableau existe //
					perso.attaques = []; // Initialise le tableau //
				} // Fin de la vérification //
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
				if (!perso.attaques || perso.attaques.indexOf(attDispo.cle) === -1) { // N'affiche que celles que le personnage n'a pas encore //
					var optA = creerEl("option", "", (attDispo.nom || attDispo.cle) + " (" + (attDispo.element || "Neutre") + ")"); // Option lisible //
					optA.value = attDispo.cle; // Assigne la clé de l'attaque //
					selExistant.appendChild(optA); // Ajoute l'option //
				} // Fin du filtre des attaques déjà possédées //
			} // Fin de la boucle //
			selExistant.addEventListener("change", function () { // Donne l'attaque choisie dès la sélection //
				if (selExistant.value) { // Vérifie qu'une attaque a été choisie //
					if (!Array.isArray(perso.attaques)) { // S'assure que le tableau existe //
						perso.attaques = []; // Initialise le tableau //
					} // Fin de la vérification //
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

						var resumeAtt = creerEl("span", "at-attaque-resume"); // Partie gauche : pastille, nom et badge éventuel //
						var pastilleAtt = creerPastille(att.element || "Neutre"); // Pastille de couleur de l'élément //
						var spanNomAtt = creerEl("span", "", att.nom || "Sans nom"); // Nom de l'attaque //
						resumeAtt.appendChild(pastilleAtt); // Insère la pastille //
						resumeAtt.appendChild(spanNomAtt); // Insère le nom //
						if (att.propose === true) { // Affiche l'étiquette si l'attaque est proposée par Claude //
							resumeAtt.appendChild(creerEl("span", "at-badge-propose", "proposé par Claude")); // Badge de proposition //
						} // Fin de l'étiquette proposé //

						var infosAtt = creerEl("span", "at-attaque-infos"); // Partie droite : puissance et PM //
						var spanPuiss = creerEl("span", "", "Puiss. " + (att.puissance === null || att.puissance === undefined ? "à définir" : att.puissance)); // Affiche la puissance //
						var spanPm = creerEl("span", "", (att.cout_pm === null || att.cout_pm === undefined ? "0" : att.cout_pm) + " PM"); // Affiche le coût en PM //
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
							inPuiss.placeholder = "à définir"; // Texte indicatif si null //
							inPuiss.value = (att.puissance === null || att.puissance === undefined) ? "" : String(att.puissance); // Valeur initiale //
							inPuiss.addEventListener("input", function () { // Met à jour en direct //
								att.puissance = inPuiss.value === "" ? null : Math.max(0, Math.round(Number(inPuiss.value))); // Enregistre //
								spanPuiss.textContent = "Puiss. " + (att.puissance === null ? "à définir" : att.puissance); // Met à jour la ligne //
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
							inPrec.placeholder = "à définir"; // Texte indicatif si null //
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
							inPm.placeholder = "à définir"; // Texte indicatif si null //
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
							txtDesc.placeholder = "à définir"; // Texte indicatif si vide //
							txtDesc.value = att.description || ""; // Texte initial //
							txtDesc.addEventListener("input", function () { // Met à jour sans perdre le curseur //
								att.description = txtDesc.value === "" ? null : txtDesc.value; // Enregistre la description ou null //
								apresFrappe(perso); // Met à jour la barre du bas //
							}); // Fin de l'écouteur //
							gDesc.appendChild(txtDesc); // Ajoute la zone //
							editeur.appendChild(gDesc); // Ajoute le groupe à l'éditeur //
							editeur.appendChild(creerBlocRemarque("attaque", cleAtt)); // Bouton 💬 Remarque pour cette attaque //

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

		if (Array.isArray(base.objets) && Array.isArray(etat.objets)) { // Compare les objets seulement s'ils sont présents //
			var champsObjet = [ // Champs simples surveillés sur chaque objet //
				{ cle: "nom", label: "Nom", defaut: "" }, // Nom de l'objet //
				{ cle: "description", label: "Description", defaut: "" }, // Description de l'objet //
				{ cle: "categorie", label: "Catégorie", defaut: "" }, // Catégorie de l'objet //
				{ cle: "icone", label: "Image", defaut: "" }, // Nom de l'icône //
				{ cle: "soin", label: "Soin (PV)", defaut: 0 }, // Points de vie rendus //
				{ cle: "emplacement", label: "Emplacement", defaut: "" }, // Emplacement d'équipement //
				{ cle: "qualite", label: "Qualité", defaut: "commune" }, // Qualité de l'objet //
				{ cle: "niveau", label: "Niveau", defaut: 1 } // Niveau de l'objet //
			]; // Fin de la liste des champs d'objet //

			for (var o = 0; o < etat.objets.length; o++) { // Parcourt chaque objet actuel //
				var objAct = etat.objets[o]; // Objet dans l'état modifié //
				var objBase = trouverParCle(base.objets, objAct.cle); // Objet correspondant dans la base //
				if (!objBase) { // Cas d'un nouvel objet créé par l'utilisateur //
					liste.push({ // Ajoute une opération objet_neuf //
						op: { // Objet simple destiné au JSON //
							type: "objet_neuf", // Type création d'objet //
							cle: objAct.cle, // Clé du nouvel objet //
							champ: null, // Aucun champ unique //
							avant: null, // Rien avant //
							apres: copierProfond(objAct), // Objet complet //
							dit: "Nouvel objet : " + (objAct.nom || objAct.cle) // Libellé lisible //
						}, // Fin de l'objet op //
						annuler: (function (cleObj) { // Capture la clé pour le bouton Annuler //
							return function () { // Fonction exécutée au clic sur Annuler //
								etat.objets = etat.objets.filter(function (item) { return item.cle !== cleObj; }); // Retire l'objet créé //
							}; // Fin de la fonction d'annulation //
						})(objAct.cle) // Passe la clé courante //
					}); // Fin de l'ajout à la liste //
					continue; // Passe à l'objet suivant //
				} // Fin du cas nouvel objet //

				var nomObj = objAct.nom || objBase.nom || objAct.cle; // Nom lisible de l'objet //
				for (var co = 0; co < champsObjet.length; co++) { // Parcourt chaque champ simple de l'objet //
					var cho = champsObjet[co]; // Descripteur du champ courant //
					var voBase = (objBase[cho.cle] === undefined || objBase[cho.cle] === null) ? cho.defaut : objBase[cho.cle]; // Normalise la valeur de base //
					var voAct = (objAct[cho.cle] === undefined || objAct[cho.cle] === null) ? cho.defaut : objAct[cho.cle]; // Normalise la valeur actuelle //
					if (voBase !== voAct) { // Vérifie si la valeur a changé //
						var txtAv = cho.cle === "emplacement" ? libelleEmplacement(voBase) : (cho.cle === "qualite" ? libelleQualite(voBase) : formaterValeur(voBase)); // Formate la valeur avant //
						var txtAp = cho.cle === "emplacement" ? libelleEmplacement(voAct) : (cho.cle === "qualite" ? libelleQualite(voAct) : formaterValeur(voAct)); // Formate la valeur après //
						liste.push({ // Ajoute le changement de champ d'objet //
							op: { // Objet simple destiné au JSON //
								type: "objet", // Type modification d'objet //
								cle: objAct.cle, // Clé de l'objet //
								champ: cho.cle, // Nom du champ modifié //
								avant: voBase, // Valeur avant //
								apres: voAct, // Valeur après //
								dit: nomObj + " : " + cho.label + " " + txtAv + " → " + txtAp // Phrase courte en français //
							}, // Fin de l'objet op //
							annuler: (function (objetRef, cleChamp, valOrig) { // Capture les références pour Annuler //
								return function () { // Fonction exécutée au clic sur Annuler //
									objetRef[cleChamp] = valOrig; // Restaure la valeur d'origine //
								}; // Fin de la fonction d'annulation //
							})(objAct, cho.cle, voBase) // Passe les arguments capturés //
						}); // Fin de l'ajout //
					} // Fin de la comparaison //
				} // Fin de la boucle sur les champs simples //

				var bonusBase = objBase.bonus || {}; // Bonus d'origine de l'objet //
				var bonusAct = objAct.bonus || {}; // Bonus actuels de l'objet //
				for (var bo = 0; bo < BONUS_OBJET.length; bo++) { // Parcourt les cinq bonus //
					var statB = BONUS_OBJET[bo]; // Descripteur du bonus courant //
					var vbBase = (bonusBase[statB.cle] === undefined || bonusBase[statB.cle] === null) ? 0 : Number(bonusBase[statB.cle]); // Valeur de base normalisée //
					var vbAct = (bonusAct[statB.cle] === undefined || bonusAct[statB.cle] === null) ? 0 : Number(bonusAct[statB.cle]); // Valeur actuelle normalisée //
					if (vbBase !== vbAct) { // Vérifie si le bonus a changé //
						liste.push({ // Ajoute le changement de bonus //
							op: { // Objet simple destiné au JSON //
								type: "objet", // Type modification d'objet //
								cle: objAct.cle, // Clé de l'objet //
								champ: "bonus." + statB.cle, // Champ bonus ciblé //
								avant: vbBase, // Valeur avant //
								apres: vbAct, // Valeur après //
								dit: nomObj + " : Bonus " + statB.label + " " + vbBase + " → " + vbAct // Phrase courte en français //
							}, // Fin de l'objet op //
							annuler: (function (objetRef, cleStat, valOrig) { // Capture les références pour Annuler //
								return function () { // Fonction exécutée au clic sur Annuler //
									if (!objetRef.bonus || typeof objetRef.bonus !== "object") { // Initialise si absent //
										objetRef.bonus = {}; // Crée l'objet bonus //
									} // Fin de la vérification //
									objetRef.bonus[cleStat] = valOrig; // Restaure le bonus d'origine //
								}; // Fin de la fonction d'annulation //
							})(objAct, statB.cle, vbBase) // Passe les arguments capturés //
						}); // Fin de l'ajout //
					} // Fin de la comparaison //
				} // Fin de la boucle sur les bonus //
			} // Fin de la boucle sur les objets actuels //

			for (var ob = 0; ob < base.objets.length; ob++) { // Cherche les objets retirés de l'état //
				var objB = base.objets[ob]; // Objet présent dans la base //
				if (!trouverParCle(etat.objets, objB.cle)) { // Vérifie s'il a été retiré //
					liste.push({ // Ajoute une opération retirer_objet //
						op: { // Objet simple destiné au JSON //
							type: "retirer_objet", // Type retrait d'objet //
							cle: objB.cle, // Clé de l'objet retiré //
							champ: null, // Aucun champ unique //
							avant: copierProfond(objB), // Copie de l'objet avant retrait //
							apres: null, // Rien après //
							dit: "Retirer l'objet : " + (objB.nom || objB.cle) // Phrase descriptive //
						}, // Fin de l'objet op //
						annuler: (function (copieObj) { // Capture la copie de l'objet //
							return function () { // Fonction exécutée au clic sur Annuler //
								if (!trouverParCle(etat.objets, copieObj.cle)) { // Évite les doublons //
									etat.objets.push(copierProfond(copieObj)); // Remet l'objet dans la liste //
								} // Fin de la vérification //
							}; // Fin de la fonction d'annulation //
						})(objB) // Passe l'objet d'origine //
					}); // Fin de l'ajout //
				} // Fin de la vérification de retrait //
			} // Fin de la boucle des retraits //
		} // Fin de la gestion des objets //
			} // Fin du cas avec attaques //
			fiche.appendChild(secAtt); // Insère la section attaques dans la fiche //

			var sugPerso = trouverSuggestion("personnage", perso.cle); // Cherche une suggestion de Claude pour ce personnage //
			if (sugPerso) { // Affiche le cadre si une suggestion existe //
				fiche.appendChild(creerBlocSuggestion(sugPerso, creerBoiteImage(perso, "at-sug-img"))); // Ajoute le bloc suggestion //
			} // Fin du bloc suggestion //
			fiche.appendChild(creerBlocRemarque("personnage", perso.cle)); // Bouton 💬 Remarque pour ce personnage //

			return fiche; // Retourne la fiche complète //
		} // Fin de creerFiche //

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

		// Remplit la zone centrale selon la vue « Les cartes » //
		function dessinerCartes() { // Construit la grille de cartes à jouer //
			if (observerGrilleB) { // Déconnecte l'ancien observateur si présent //
				observerGrilleB.disconnect(); // Libère l'observateur //
				observerGrilleB = null; // Réinitialise la référence //
			} // Fin du nettoyage //

			var barreTri = creerEl("div", "at-tri-cartes"); // Barre de choix du classement des cartes //
			barreTri.appendChild(creerEl("span", "at-label", "Ranger par :")); // Libellé du choix //
			var modesTri = [ // Modes de rangement disponibles //
				{ cle: "role", label: "Rôle" }, // Affichage par défaut //
				{ cle: "race", label: "Race" }, // Regroupement par race //
				{ cle: "famille", label: "Famille" }, // Regroupement par famille de monstre //
				{ cle: "clan", label: "Groupe" } // Regroupement par groupe/clan //
			]; // Fin des modes de tri //
			for (var mt = 0; mt < modesTri.length; mt++) { // Construit les 4 boutons de tri //
				(function (mode) { // Capture le mode courant //
					var btnTri = creerEl("button", "at-btn" + (ui.triCartes === mode.cle ? " at-actif" : ""), mode.label); // Bouton de tri //
					btnTri.type = "button"; // Type bouton standard //
					btnTri.addEventListener("click", function () { // Change le mode de rangement //
						ui.triCartes = mode.cle; // Mémorise le choix //
						dessinerCartes(); // Redessine la vue cartes //
					}); // Fin du clic //
					barreTri.appendChild(btnTri); // Ajoute le bouton à la barre //
				})(modesTri[mt]); // Passe le mode courant //
			} // Fin de la boucle des modes //

			var liste = personnagesFiltres(); // Récupère les personnages filtrés //
			if (liste.length === 0) { // Cas où aucun personnage ne correspond //
				zoneContenu.replaceChildren(barreTri, creerEl("p", "at-doux", "Aucun personnage trouvé.")); // Message simple //
				return; // Arrête le rendu //
			} // Fin de la vérification //

			var carteSelectionneeEl = null; // Référence vers la carte ouverte //
			var grilleSelectionneeEl = null; // Référence vers la grille contenant la carte ouverte //

			var construireCarte = function (p) { // Fabrique le bouton carte d'un personnage //
				var estActive = ui.ficheOuverteB && ui.persoCle === p.cle; // Teste si sa fiche est ouverte //
				var carte = creerEl("button", "at-carte" + (estActive ? " at-actif" : "")); // Bouton carte //
				carte.type = "button"; // Type bouton standard //
				carte.setAttribute("data-carte-perso", p.cle); // Identifiant pratique sur la carte //
				carte.style.borderColor = couleurElement(p.element || "Neutre"); // Bordure de la couleur de l'élément //

				carte.appendChild(creerBoiteImage(p, "at-carte-img")); // Grande image du personnage //

				var titreC = creerEl("div", "at-carte-titre", p.nom || "Sans nom"); // Nom sur la carte //
				titreC.setAttribute("data-nom-perso", p.cle); // Mise à jour en direct //
				carte.appendChild(titreC); // Ajoute le nom //

				var badgesC = creerEl("div", "at-carte-badges"); // Conteneur des badges élément, attente et proposition //
				var badge = creerEl("div", "at-badge-elem"); // Badge avec pastille et nom d'élément //
				badge.appendChild(creerPastille(p.element || "Neutre")); // Pastille de couleur //
				badge.appendChild(creerEl("span", "", p.element || "à définir")); // Nom de l'élément //
				badgesC.appendChild(badge); // Ajoute le badge élément //

				if (persoEnAttente(p.cle)) { // Affiche l'étiquette si envoyé et en attente //
					badgesC.appendChild(creerEl("span", "at-badge-attente", "⏳ envoyé")); // Étiquette d'attente //
				} // Fin de l'étiquette d'attente //
				if (p.propose === true) { // Affiche l'étiquette si proposé par Claude //
					badgesC.appendChild(creerEl("span", "at-badge-propose", "proposé par Claude")); // Étiquette proposé //
				} // Fin de l'étiquette proposé //
				carte.appendChild(badgesC); // Ajoute les badges à la carte //

				var statsC = creerEl("div", "at-carte-stats"); // Ligne Vie et Force //
				var sVie = creerEl("span", "", "Vie : " + (p.pv === null || p.pv === undefined ? "à définir" : p.pv)); // Affiche la Vie //
				sVie.setAttribute("data-carte-vie", p.cle); // Permet la mise à jour en direct //
				var sForce = creerEl("span", "", "Force : " + (p.force === null || p.force === undefined ? "à définir" : p.force)); // Affiche la Force //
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
					dessinerCartes(); // Redessine la grille et place la fiche //
				}); // Fin de l'écouteur //

				return carte; // Retourne le bouton carte //
			}; // Fin de construireCarte //

			var noeudsContenu = [barreTri]; // Éléments à insérer dans la page //
			if (ui.triCartes === "role") { // Mode par défaut : une seule grille sans titres //
				var grille = creerEl("div", "at-grille-b"); // Grille responsive des cartes //
				for (var i = 0; i < liste.length; i++) { // Parcourt chaque personnage //
					var carteR = construireCarte(liste[i]); // Construit la carte //
					if (ui.ficheOuverteB && ui.persoCle === liste[i].cle) { // Mémorise la carte active //
						carteSelectionneeEl = carteR; // Garde la référence DOM //
						grilleSelectionneeEl = grille; // Garde la grille parente //
					} // Fin de la mémorisation //
					grille.appendChild(carteR); // Ajoute la carte à la grille //
				} // Fin de la boucle //
				noeudsContenu.push(grille); // Ajoute la grille //
			} else { // Mode regroupé par Race, Famille ou Groupe //
				var groupesMap = {}; // Dictionnaire valeur -> liste de personnages //
				for (var ig = 0; ig < liste.length; ig++) { // Répartit chaque personnage dans son groupe //
					var valG = String(liste[ig][ui.triCartes] || "").trim() || "Non précisé"; // Valeur ou Non précisé //
					if (!groupesMap[valG]) { groupesMap[valG] = []; } // Initialise le tableau du groupe //
					groupesMap[valG].push(liste[ig]); // Ajoute le personnage //
				} // Fin de la répartition //
				var clesG = Object.keys(groupesMap).sort(function (a, b) { // Trie alphabétiquement avec Non précisé à la fin //
					if (a === "Non précisé") { return 1; } // Non précisé toujours en dernier //
					if (b === "Non précisé") { return -1; } // Non précisé toujours en dernier //
					return a.localeCompare(b, "fr"); // Tri français standard //
				}); // Fin du tri //
				for (var ig2 = 0; ig2 < clesG.length; ig2++) { // Construit chaque section //
					var nomG = clesG[ig2]; // Nom du groupe //
					var membresG = groupesMap[nomG]; // Personnages de ce groupe //
					noeudsContenu.push(creerEl("h3", "at-cartes-groupe-titre", nomG + " (" + membresG.length + ")")); // Titre avec compteur //
					var grilleG = creerEl("div", "at-grille-b"); // Grille de cette section //
					for (var im = 0; im < membresG.length; im++) { // Ajoute chaque carte de la section //
						var carteG = construireCarte(membresG[im]); // Construit la carte //
						if (ui.ficheOuverteB && ui.persoCle === membresG[im].cle) { // Mémorise la carte active //
							carteSelectionneeEl = carteG; // Garde la référence DOM //
							grilleSelectionneeEl = grilleG; // Garde la grille parente //
						} // Fin de la mémorisation //
						grilleG.appendChild(carteG); // Ajoute à la grille de section //
					} // Fin de la boucle membres //
					noeudsContenu.push(grilleG); // Ajoute la grille de section //
				} // Fin de la boucle sections //
			} // Fin de l'aiguillage mode de tri //

			zoneContenu.replaceChildren.apply(zoneContenu, noeudsContenu); // Place le contenu dans la page pour calculer les rangées //

			if (ui.ficheOuverteB && carteSelectionneeEl && grilleSelectionneeEl) { // Si une fiche doit être affichée sous sa rangée //
				var persoActif = trouverParCle(etat.personnages, ui.persoCle); // Cherche le personnage actif //
				var blocFiche = creerEl("div", "at-fiche-rangee"); // Conteneur pleine largeur dans la grille //
				blocFiche.appendChild(creerFiche(persoActif)); // Ajoute la fiche dedans //
				grilleSelectionneeEl.appendChild(blocFiche); // Ajoute temporairement à la grille //
				placerFicheSousRangee(grilleSelectionneeEl, carteSelectionneeEl, blocFiche); // Déplace juste après la fin de la rangée //
				if (typeof ResizeObserver === "function") { // Observe les changements de largeur pour garder la bonne rangée //
					observerGrilleB = new ResizeObserver(function () { // Recalcule la position si le nombre de colonnes change //
						placerFicheSousRangee(grilleSelectionneeEl, carteSelectionneeEl, blocFiche); // Replace la fiche sous la rangée //
					}); // Fin de l'observateur //
					observerGrilleB.observe(grilleSelectionneeEl); // Lance l'observation sur la grille //
				} // Fin de la vérification ResizeObserver //
			} // Fin de l'affichage de la fiche //
		} // Fin de dessinerCartes //

		// Remplit les lignes de dégâts et coups pour l'arène //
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

					var res = calculerDegats(attaquant, defenseur, att, etat.elements, etat.regles); // Calcule les dégâts //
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

		// Remplit la zone centrale selon la vue « L'arène » //
		function dessinerArene() { // Construit la vue duel face à face puis la fiche //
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
						dessinerArene(); // Redessine l'arène et la fiche //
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
				dessinerArene(); // Met à jour l'image et les calculs //
			}); // Fin de l'écouteur //
			campD.appendChild(selAdv); // Ajoute le menu sous l'image de droite //

			duel.appendChild(campG); // Insère le combattant de gauche //
			duel.appendChild(refAreneCalculs); // Insère les calculs au milieu //
			duel.appendChild(campD); // Insère l'adversaire à droite //
			arene.appendChild(duel); // Place le duel dans l'arène //

			remplirCalculsArene(); // Calcule immédiatement les dégâts et les coups //

			var ficheC = creerFiche(gaucheP); // Fiche modifiable du personnage choisi en dessous //
			zoneContenu.replaceChildren(selecteur, arene, ficheC); // Assemble la vue arène //
		} // Fin de dessinerArene //

		// Met à jour les éléments visuels d'un objet pendant la frappe sans redessiner les champs //
		function apresFrappeObjet(obj) { // Rafraîchit les aperçus de carte et la barre du bas //
			majBarreBas(); // Met à jour le compteur et la liste des changements //
			var titres = zoneContenu.querySelectorAll('[data-nom-objet="' + obj.cle + '"]'); // Trouve les titres affichant ce nom //
			for (var i = 0; i < titres.length; i++) { // Parcourt chaque occurrence du nom //
				titres[i].textContent = obj.nom || "Sans nom"; // Met à jour le texte en direct //
			} // Fin de la boucle //
			var cats = zoneContenu.querySelectorAll('[data-cat-carte-objet="' + obj.cle + '"]'); // Trouve le badge catégorie sur la carte //
			for (var c = 0; c < cats.length; c++) { // Parcourt les occurrences //
				cats[c].textContent = obj.categorie ? libelleCategorie(obj.categorie) : "sans catégorie"; // Met à jour la catégorie //
			} // Fin de la boucle //
			var effets = zoneContenu.querySelectorAll('[data-effet-objet="' + obj.cle + '"]'); // Trouve le résumé d'effet sur la carte //
			for (var e = 0; e < effets.length; e++) { // Parcourt les occurrences //
				effets[e].textContent = resumerEffetObjet(obj); // Met à jour la ligne d'effet //
			} // Fin de la boucle //
		} // Fin de apresFrappeObjet //

		// Réinitialise la confirmation en deux clics du bouton Retirer l'objet //
		function reinitialiserConfirmRetirerObjet() { // Annule l'attente de deuxième clic pour retirer un objet //
			if (ui.timerRetirerObjet) { // Vérifie si un minuteur est actif //
				clearTimeout(ui.timerRetirerObjet); // Coupe le minuteur //
				ui.timerRetirerObjet = null; // Efface la référence //
			} // Fin du nettoyage //
			ui.confirmRetirerObjet = null; // Remet la clé de confirmation à zéro //
		} // Fin de reinitialiserConfirmRetirerObjet //

		// Construit la fiche complète modifiable pour un objet //
		function creerFicheObjet(obj) { // Retourne le bloc DOM de la fiche de l'objet //
			var fiche = creerEl("div", "at-fiche"); // Conteneur principal de la fiche //
			if (!obj) { // Cas où aucun objet n'est sélectionné //
				fiche.appendChild(creerEl("p", "at-doux", "Aucun objet sélectionné.")); // Message simple //
				return fiche; // Retourne la fiche vide //
			} // Fin de la vérification //

			var iconesCfg = etat.icones || source.icones || null; // Configuration de la planche d'icônes //
			var entete = creerEl("div", "at-fiche-entete"); // En-tête avec icône, nom et étiquettes //
			var boiteImgFiche = creerBoiteIcone(obj, "at-fiche-img", iconesCfg); // Cadre de l'icône //
			boiteImgFiche.setAttribute("data-icone-objet", obj.cle); // Permet la mise à jour en direct //
			appliquerFondQualite(boiteImgFiche, obj); // Teinte le fond selon la qualité sans toucher au bord //
			entete.appendChild(boiteImgFiche); // Ajoute l'icône à l'en-tête //
			var titre = creerEl("h2", "at-fiche-titre", obj.nom || "Sans nom"); // Titre avec le nom actuel //
			titre.setAttribute("data-nom-objet", obj.cle); // Permet la mise à jour en direct //
			entete.appendChild(titre); // Ajoute le titre //
			if (obj.propose === true) { // Affiche l'étiquette si proposé par Claude //
				entete.appendChild(creerEl("span", "at-badge-propose", "proposé par Claude")); // Badge de proposition //
			} // Fin de l'étiquette proposé //
			if (objetEnAttente(obj.cle)) { // Affiche l'étiquette si des changements sont en attente //
				entete.appendChild(creerEl("span", "at-badge-attente", "⏳ envoyé")); // Badge en attente //
			} // Fin de l'étiquette en attente //
			fiche.appendChild(entete); // Insère l'en-tête dans la fiche //

			if (objetAQualite(obj)) { // Affiche le choix de qualité uniquement sur les objets équipables //
				var grpQual = creerEl("div", "at-groupe-champ"); // Groupe des boutons de qualité //
				grpQual.appendChild(creerEl("span", "at-label", "Qualité")); // Libellé de la section //
				var ligneQual = creerEl("div", "at-qualites"); // Ligne des 4 boutons //
				var qualActuelle = qualiteObjet(obj); // Clé de qualité courante //
				for (var iq = 0; iq < QUALITES_OBJET.length; iq++) { // Parcourt les 4 qualités //
					(function (qInfo) { // Capture la qualité courante //
						var estChoisie = (qualActuelle === qInfo.cle); // Teste si cette qualité est active //
						var btnQ = creerEl("button", "at-q-btn" + (estChoisie ? " at-actif" : "")); // Bouton de qualité //
						btnQ.type = "button"; // Type bouton standard //
						btnQ.setAttribute("data-objet-qualite", qInfo.cle); // Attribut demandé //
						var pastilleQ = creerEl("span", "at-pastille"); // Pastille colorée //
						pastilleQ.style.backgroundColor = qInfo.couleur; // Couleur de la qualité //
						pastilleQ.setAttribute("aria-hidden", "true"); // Décoratif //
						btnQ.appendChild(pastilleQ); // Ajoute la pastille //
						btnQ.appendChild(document.createTextNode(qInfo.label + (estChoisie ? " ✓" : ""))); // Nom + coche //
						btnQ.addEventListener("click", function () { // Change la qualité et recalcule les bonus > 0 //
							var ancQ = qualiteObjet(obj); // Lit l'ancienne qualité //
							if (ancQ === qInfo.cle) { return; } // Rien à faire si identique //
							obj.qualite = qInfo.cle; // Enregistre la nouvelle qualité //
							recalculerBonusObjet(obj, etat.regles); // Recalcule selon la vie de référence du niveau //
							ui.groupesObjetsOuverts[qInfo.cle] = true; // Garde le nouveau groupe déplié //
							dessinerContenu(); // Met à jour liste, boutons, teinte et bonus //
							majBarreBas(); // Met à jour le compteur et le brouillon //
						}); // Fin de l'écouteur //
						ligneQual.appendChild(btnQ); // Ajoute le bouton à la ligne //
					})(QUALITES_OBJET[iq]); // Passe la qualité courante //
				} // Fin de la boucle sur les qualités //
				grpQual.appendChild(ligneQual); // Ajoute la ligne des boutons //
				fiche.appendChild(grpQual); // Insère le groupe dans la fiche //
			} // Fin du bloc qualité //

			var grilleChamps = creerEl("div", "at-grille-champs"); // Grille pour Nom, Catégorie, Emplacement et Soin //

			// Champ Nom de l'objet //
			var grpNom = creerEl("div", "at-groupe-champ"); // Groupe du champ Nom //
			var idNom = "at-obj-nom-" + obj.cle; // Identifiant unique pour le label //
			var lblNom = creerEl("label", "at-label", "Nom"); // Libellé //
			lblNom.setAttribute("for", idNom); // Lie le label au champ //
			var inpNom = creerEl("input", "at-champ"); // Champ texte du nom //
			inpNom.id = idNom; // Assigne l'identifiant //
			inpNom.type = "text"; // Type texte //
			inpNom.value = obj.nom || ""; // Valeur initiale //
			inpNom.setAttribute("data-objet-champ", "nom"); // Attribut pour le ciblage //
			inpNom.addEventListener("input", function () { // Met à jour sans redessiner //
				obj.nom = inpNom.value; // Enregistre le nouveau nom //
				apresFrappeObjet(obj); // Rafraîchit les affichages liés //
			}); // Fin de l'écouteur //
			grpNom.appendChild(lblNom); // Ajoute le label //
			grpNom.appendChild(inpNom); // Ajoute le champ //
			grilleChamps.appendChild(grpNom); // Ajoute le groupe à la grille //

			// Champ Catégorie avec suggestions des catégories existantes //
			var grpCat = creerEl("div", "at-groupe-champ"); // Groupe du champ Catégorie //
			var idCat = "at-obj-cat-" + obj.cle; // Identifiant unique //
			var idDatalist = "at-obj-cats-liste-" + obj.cle; // Identifiant de la liste de suggestions //
			var lblCat = creerEl("label", "at-label", "Catégorie"); // Libellé //
			lblCat.setAttribute("for", idCat); // Lie le label au champ //
			var inpCat = creerEl("input", "at-champ"); // Champ texte de catégorie //
			inpCat.id = idCat; // Assigne l'identifiant //
			inpCat.type = "text"; // Type texte //
			inpCat.setAttribute("list", idDatalist); // Associe la liste des catégories existantes //
			inpCat.placeholder = "ex. consommable, arme..."; // Texte indicatif //
			inpCat.value = obj.categorie || ""; // Valeur initiale //
			inpCat.setAttribute("data-objet-champ", "categorie"); // Attribut pour le ciblage //
			inpCat.addEventListener("input", function () { // Met à jour en direct //
				obj.categorie = inpCat.value; // Enregistre la catégorie //
				majOutils(false); // Met à jour les boutons de filtre //
				apresFrappeObjet(obj); // Rafraîchit la carte et la barre du bas //
			}); // Fin de l'écouteur //
			var datalistCat = creerEl("datalist"); // Liste des suggestions de catégories //
			datalistCat.id = idDatalist; // Assigne l'identifiant //
			var catsDispo = categoriesObjets(); // Récupère les catégories connues //
			for (var dc = 1; dc < catsDispo.length; dc++) { // Ignore "Toutes" à l'index 0 //
				var optDc = creerEl("option"); // Crée une option de suggestion //
				optDc.value = catsDispo[dc].cle; // Assigne le nom de la catégorie //
				datalistCat.appendChild(optDc); // Ajoute à la datalist //
			} // Fin de la boucle //
			grpCat.appendChild(lblCat); // Ajoute le label //
			grpCat.appendChild(inpCat); // Ajoute le champ //
			grpCat.appendChild(datalistCat); // Ajoute la datalist //
			grilleChamps.appendChild(grpCat); // Ajoute le groupe à la grille //

			// Menu Emplacement //
			var grpEmp = creerEl("div", "at-groupe-champ"); // Groupe du menu Emplacement //
			var idEmp = "at-obj-emp-" + obj.cle; // Identifiant unique //
			var lblEmp = creerEl("label", "at-label", "Emplacement"); // Libellé //
			lblEmp.setAttribute("for", idEmp); // Lie le label au menu //
			var selEmp = creerEl("select", "at-select"); // Liste déroulante des emplacements //
			selEmp.id = idEmp; // Assigne l'identifiant //
			selEmp.setAttribute("data-objet-champ", "emplacement"); // Attribut pour le ciblage //
			for (var em = 0; em < EMPLACEMENTS_OBJET.length; em++) { // Parcourt tous les emplacements //
				var optEm = creerEl("option", "", EMPLACEMENTS_OBJET[em].label); // Option lisible //
				optEm.value = EMPLACEMENTS_OBJET[em].valeur; // Clé exacte //
				selEmp.appendChild(optEm); // Ajoute l'option //
			} // Fin de la boucle //
			selEmp.value = obj.emplacement || ""; // Sélectionne l'emplacement actuel //
			selEmp.addEventListener("change", function () { // Met à jour au changement //
				obj.emplacement = selEmp.value; // Enregistre l'emplacement choisi //
				dessinerContenu(); // Met à jour l'affichage qualité et le groupe dans la liste //
				majBarreBas(); // Met à jour la barre du bas //
			}); // Fin de l'écouteur //
			grpEmp.appendChild(lblEmp); // Ajoute le label //
			grpEmp.appendChild(selEmp); // Ajoute le menu //
			grilleChamps.appendChild(grpEmp); // Ajoute le groupe à la grille //

			if (objetAQualite(obj)) { // Champ Niveau de l'objet (1 à 30) pour les équipements //
				var grpNivObj = creerEl("div", "at-groupe-champ"); // Groupe du champ Niveau //
				var idNivObj = "at-obj-niveau-" + obj.cle; // Identifiant unique //
				var lblNivObj = creerEl("label", "at-label", "Niveau de l'objet"); // Libellé //
				lblNivObj.setAttribute("for", idNivObj); // Lie le label au champ //
				var stepperNiv = creerEl("div", "at-stepper"); // Boîte avec boutons − et + //
				var btnNivM = creerEl("button", "at-btn", "−"); // Bouton pour diminuer //
				btnNivM.type = "button"; // Type bouton standard //
				btnNivM.setAttribute("aria-label", "Diminuer le niveau de l'objet"); // Libellé accessible //
				var inpNivObj = creerEl("input", "at-champ"); // Champ numérique du niveau //
				inpNivObj.id = idNivObj; // Assigne l'identifiant //
				inpNivObj.type = "number"; // Type numérique //
				inpNivObj.min = "1"; // Minimum 1 //
				inpNivObj.max = "30"; // Maximum 30 //
				inpNivObj.value = String(obj.niveau || 1); // Valeur initiale (1 par défaut) //
				inpNivObj.setAttribute("data-objet-champ", "niveau"); // Attribut pour le ciblage //
				var btnNivP = creerEl("button", "at-btn", "+"); // Bouton pour augmenter //
				btnNivP.type = "button"; // Type bouton standard //
				btnNivP.setAttribute("aria-label", "Augmenter le niveau de l'objet"); // Libellé accessible //
				var appliquerNiveauObjet = function (nouvNiv) { // Met à jour le niveau et les champs bonus affichés //
					obj.niveau = Math.max(1, Math.min(30, Math.round(nouvNiv))); // Borne entre 1 et 30 //
					inpNivObj.value = String(obj.niveau); // Synchronise la saisie //
					recalculerBonusObjet(obj, etat.regles); // Recalcule les bonus > 0 //
					var champsBonus = fiche.querySelectorAll("[data-objet-bonus]"); // Met à jour les champs bonus sans recréer la fiche //
					for (var cb = 0; cb < champsBonus.length; cb++) { // Parcourt les champs bonus //
						var cleCb = champsBonus[cb].getAttribute("data-objet-bonus"); // Lit la clé du bonus //
						champsBonus[cb].value = String((obj.bonus && obj.bonus[cleCb]) || 0); // Met à jour la valeur affichée //
					} // Fin de la mise à jour des bonus //
					apresFrappeObjet(obj); // Met à jour la carte et la barre du bas //
				}; // Fin de appliquerNiveauObjet //
				btnNivM.addEventListener("click", function () { // Diminue de 1 jusqu'à 1 //
					appliquerNiveauObjet(Number(obj.niveau || 1) - 1); // Applique le niveau précédent //
				}); // Fin de l'écouteur − //
				btnNivP.addEventListener("click", function () { // Augmente de 1 jusqu'à 30 //
					appliquerNiveauObjet(Number(obj.niveau || 1) + 1); // Applique le niveau suivant //
				}); // Fin de l'écouteur + //
				inpNivObj.addEventListener("input", function () { // Gère la saisie directe //
					var num = Number(inpNivObj.value); // Convertit en nombre //
					if (inpNivObj.value !== "" && !isNaN(num)) { // Recalcule seulement si un nombre valide est saisi //
						appliquerNiveauObjet(num); // Applique le niveau saisi //
					} // Fin du test de validité //
				}); // Fin de l'écouteur de saisie //
				stepperNiv.appendChild(btnNivM); // Ajoute le bouton − //
				stepperNiv.appendChild(inpNivObj); // Ajoute le champ //
				stepperNiv.appendChild(btnNivP); // Ajoute le bouton + //
				grpNivObj.appendChild(lblNivObj); // Ajoute le label //
				grpNivObj.appendChild(stepperNiv); // Ajoute le stepper //
				grilleChamps.appendChild(grpNivObj); // Ajoute le groupe à la grille //
			} // Fin du champ Niveau de l'objet //

			// Champ Soin (PV rendus) avec boutons − et + //
			var grpSoin = creerEl("div", "at-groupe-champ"); // Groupe du champ Soin //
			var idSoin = "at-obj-soin-" + obj.cle; // Identifiant unique //
			var lblSoin = creerEl("label", "at-label", "Soin (PV rendus)"); // Libellé //
			lblSoin.setAttribute("for", idSoin); // Lie le label au champ //
			var stepperSoin = creerEl("div", "at-stepper"); // Boîte avec boutons − et + //
			var btnSoinM = creerEl("button", "at-btn", "−"); // Bouton pour diminuer //
			btnSoinM.type = "button"; // Type bouton standard //
			btnSoinM.setAttribute("aria-label", "Diminuer le soin"); // Libellé accessible //
			var inpSoin = creerEl("input", "at-champ"); // Champ numérique du soin //
			inpSoin.id = idSoin; // Assigne l'identifiant //
			inpSoin.type = "number"; // Type numérique //
			inpSoin.min = "0"; // Minimum 0 //
			inpSoin.value = String(obj.soin || 0); // Valeur initiale //
			inpSoin.setAttribute("data-objet-champ", "soin"); // Attribut pour le ciblage //
			var btnSoinP = creerEl("button", "at-btn", "+"); // Bouton pour augmenter //
			btnSoinP.type = "button"; // Type bouton standard //
			btnSoinP.setAttribute("aria-label", "Augmenter le soin"); // Libellé accessible //
			btnSoinM.addEventListener("click", function () { // Diminue de 1 jusqu'à 0 //
				obj.soin = Math.max(0, Number(obj.soin || 0) - 1); // Calcule la nouvelle valeur //
				inpSoin.value = String(obj.soin); // Met à jour le champ //
				apresFrappeObjet(obj); // Met à jour la carte et la barre du bas //
			}); // Fin de l'écouteur − //
			btnSoinP.addEventListener("click", function () { // Augmente de 1 //
				obj.soin = Math.max(0, Number(obj.soin || 0) + 1); // Calcule la nouvelle valeur //
				inpSoin.value = String(obj.soin); // Met à jour le champ //
				apresFrappeObjet(obj); // Met à jour la carte et la barre du bas //
			}); // Fin de l'écouteur + //
			inpSoin.addEventListener("input", function () { // Gère la saisie directe //
				var num = Number(inpSoin.value); // Convertit en nombre //
				obj.soin = (inpSoin.value === "" || isNaN(num)) ? 0 : Math.max(0, Math.round(num)); // Enregistre l'entier positif //
				apresFrappeObjet(obj); // Met à jour la carte et la barre du bas //
			}); // Fin de l'écouteur de saisie //
			stepperSoin.appendChild(btnSoinM); // Ajoute le bouton − //
			stepperSoin.appendChild(inpSoin); // Ajoute le champ //
			stepperSoin.appendChild(btnSoinP); // Ajoute le bouton + //
			grpSoin.appendChild(lblSoin); // Ajoute le label //
			grpSoin.appendChild(stepperSoin); // Ajoute le stepper //
			grilleChamps.appendChild(grpSoin); // Ajoute le groupe à la grille //

			fiche.appendChild(grilleChamps); // Insère la grille des champs dans la fiche //

			// Zone Description //
			var grpDesc = creerEl("div", "at-groupe-champ"); // Groupe de la description //
			var idDesc = "at-obj-desc-" + obj.cle; // Identifiant unique //
			var lblDesc = creerEl("label", "at-label", "Description"); // Libellé //
			lblDesc.setAttribute("for", idDesc); // Lie le label à la zone //
			var txtDesc = creerEl("textarea", "at-zone"); // Zone de texte multi-lignes //
			txtDesc.id = idDesc; // Assigne l'identifiant //
			txtDesc.placeholder = "Description de l'objet..."; // Texte indicatif //
			txtDesc.value = obj.description || ""; // Valeur initiale //
			txtDesc.setAttribute("data-objet-champ", "description"); // Attribut pour le ciblage //
			txtDesc.addEventListener("input", function () { // Met à jour en direct //
				obj.description = txtDesc.value; // Enregistre la description //
				apresFrappeObjet(obj); // Met à jour la carte et la barre du bas //
			}); // Fin de l'écouteur //
			grpDesc.appendChild(lblDesc); // Ajoute le label //
			grpDesc.appendChild(txtDesc); // Ajoute la zone //
			fiche.appendChild(grpDesc); // Insère la description dans la fiche //

			// Sélecteur repliable et filtré de la planche d'icônes //
			var blocIcones = creerEl("div", "at-icones-bloc"); // Conteneur du sélecteur d'icône //
			var enteteIcones = creerEl("div", "at-icones-entete"); // Ligne bouton + nom actuel //
			var btnChoisirIcone = creerEl("button", "at-btn", (ui.selecteurIconeOuvert ? "Fermer la planche d'icônes" : "Choisir une icône")); // Bouton pour déplier ou replier //
			btnChoisirIcone.type = "button"; // Type bouton standard //
			btnChoisirIcone.setAttribute("aria-expanded", ui.selecteurIconeOuvert ? "true" : "false"); // État accessible //
			btnChoisirIcone.addEventListener("click", function () { // Bascule l'ouverture du sélecteur //
				ui.selecteurIconeOuvert = !ui.selecteurIconeOuvert; // Inverse l'état //
				dessinerContenu(); // Redessine pour afficher ou masquer la planche //
			}); // Fin de l'écouteur //
			var spanNomIcone = creerEl("span", "at-doux", "Icône : " + (obj.icone || "aucune")); // Affiche le nom de l'icône choisie //
			enteteIcones.appendChild(btnChoisirIcone); // Ajoute le bouton //
			enteteIcones.appendChild(spanNomIcone); // Ajoute le texte de l'icône //
			blocIcones.appendChild(enteteIcones); // Ajoute l'en-tête //

			if (ui.selecteurIconeOuvert) { // Affiche la planche filtrée seulement quand elle est dépliée //
				var panneauIcones = creerEl("div", "at-icones-panneau"); // Panneau repliable //
				if (!iconesCfg || !Array.isArray(iconesCfg.noms) || iconesCfg.noms.length === 0) { // Cas sans planche d'icônes //
					panneauIcones.appendChild(creerEl("p", "at-doux", "Aucune planche d'icônes disponible.")); // Message informatif //
				} else { // Cas normal avec planche d'icônes //
					var inpFiltreIcone = creerEl("input", "at-champ"); // Champ de filtre des icônes //
					inpFiltreIcone.type = "search"; // Type recherche //
					inpFiltreIcone.placeholder = "Filtrer les icônes par nom..."; // Texte indicatif //
					inpFiltreIcone.setAttribute("aria-label", "Filtrer les icônes par nom"); // Libellé accessible //
					inpFiltreIcone.value = ui.rechercheIcone; // Valeur actuelle du filtre //
					var grilleIcones = creerEl("div", "at-icones-grille"); // Grille défilante des icônes //

					var remplirGrilleIcones = function () { // Remplit la grille selon le filtre texte //
						var termeIc = ui.rechercheIcone.trim().toLowerCase(); // Texte recherché //
						var boutonsIc = []; // Liste des boutons d'icône //
						for (var ni = 0; ni < iconesCfg.noms.length; ni++) { // Parcourt tous les noms de la planche //
							var nomIc = iconesCfg.noms[ni]; // Nom courant //
							if (termeIc && nomIc.toLowerCase().indexOf(termeIc) === -1) { // Filtre par nom //
								continue; // Passe à l'icône suivante //
							} // Fin du filtre //
							var btnIc = creerEl("button", "at-icone-choix" + (obj.icone === nomIc ? " at-actif" : "")); // Bouton d'une icône //
							btnIc.type = "button"; // Type bouton standard //
							btnIc.title = nomIc; // Info-bulle avec le nom //
							btnIc.setAttribute("aria-label", nomIc); // Libellé accessible //
							btnIc.setAttribute("data-icone-nom", nomIc); // Attribut utile pour le ciblage //
							btnIc.appendChild(creerVisuelIcone(nomIc, obj.cle, nomIc, iconesCfg)); // Découpe l'icône dans la planche //
							btnIc.addEventListener("click", (function (icChoisie) { // Capture le nom de l'icône //
								return function () { // Sélectionne l'icône au clic //
									obj.icone = icChoisie; // Enregistre l'icône choisie //
									ui.selecteurIconeOuvert = false; // Referme la planche après le choix //
									dessinerContenu(); // Met à jour les icônes sur la carte et la fiche //
									majBarreBas(); // Met à jour les changements //
								}; // Fin du gestionnaire //
							})(nomIc)); // Passe le nom d'icône //
							boutonsIc.push(btnIc); // Ajoute le bouton à la liste //
						} // Fin de la boucle //
						if (boutonsIc.length === 0) { // Cas où aucune icône ne correspond au filtre //
							grilleIcones.replaceChildren(creerEl("span", "at-doux", "Aucune icône trouvée.")); // Message discret //
						} else { // Sinon affiche les icônes trouvées //
							grilleIcones.replaceChildren.apply(grilleIcones, boutonsIc); // Insère les boutons //
						} // Fin du test de résultat //
					}; // Fin de remplirGrilleIcones //

					inpFiltreIcone.addEventListener("input", function () { // Filtre en direct pendant la frappe //
						ui.rechercheIcone = inpFiltreIcone.value; // Sauvegarde le texte saisi //
						remplirGrilleIcones(); // Met à jour la grille sans perdre le focus //
					}); // Fin de l'écouteur //

					remplirGrilleIcones(); // Remplit la grille à l'ouverture //
					panneauIcones.appendChild(inpFiltreIcone); // Ajoute le champ de filtre //
					panneauIcones.appendChild(grilleIcones); // Ajoute la grille //
				} // Fin du cas avec planche //
				blocIcones.appendChild(panneauIcones); // Insère le panneau dans le bloc //
			} // Fin du cas ouvert //
			fiche.appendChild(blocIcones); // Insère le sélecteur d'icônes dans la fiche //

			if (objetAQualite(obj)) { // Petite phrase explicative au-dessus des bonus //
				fiche.appendChild(creerEl("p", "at-doux", "Les bonus suivent la qualité et le niveau, par rapport à la vie. Tu peux les corriger.")); // Info bonus //
			} // Fin de la phrase bonus //

			// Grille des 5 bonus : Force, Défense, Esprit, Vitesse, Parade //
			var grilleBonus = creerEl("div", "at-stats-grille"); // Grille des bonus //
			if (!obj.bonus || typeof obj.bonus !== "object") { // Initialise l'objet bonus si absent //
				obj.bonus = {}; // Crée le dictionnaire des bonus //
			} // Fin de l'initialisation //
			for (var b = 0; b < BONUS_OBJET.length; b++) { // Parcourt les cinq bonus //
				(function (statB) { // Capture le bonus courant //
					var blocB = creerEl("div", "at-groupe-champ"); // Conteneur du bonus //
					var idB = "at-obj-bonus-" + obj.cle + "-" + statB.cle; // Identifiant unique //
					var lblB = creerEl("label", "at-label", "Bonus " + statB.label); // Libellé //
					lblB.setAttribute("for", idB); // Lie le label au champ //
					var stepperB = creerEl("div", "at-stepper"); // Boîte avec boutons − et + //
					var btnBM = creerEl("button", "at-btn", "−"); // Bouton pour diminuer //
					btnBM.type = "button"; // Type bouton standard //
					btnBM.setAttribute("aria-label", "Diminuer Bonus " + statB.label); // Libellé accessible //
					var inpB = creerEl("input", "at-champ"); // Champ numérique du bonus //
					inpB.id = idB; // Assigne l'identifiant //
					inpB.type = "number"; // Type numérique //
					inpB.min = "0"; // Minimum 0 //
					inpB.value = String(obj.bonus[statB.cle] || 0); // Valeur initiale //
					inpB.setAttribute("data-objet-bonus", statB.cle); // Attribut pour le ciblage //
					var btnBP = creerEl("button", "at-btn", "+"); // Bouton pour augmenter //
					btnBP.type = "button"; // Type bouton standard //
					btnBP.setAttribute("aria-label", "Augmenter Bonus " + statB.label); // Libellé accessible //
					btnBM.addEventListener("click", function () { // Diminue de 1 jusqu'à 0 //
						obj.bonus[statB.cle] = Math.max(0, Number(obj.bonus[statB.cle] || 0) - 1); // Calcule la nouvelle valeur //
						inpB.value = String(obj.bonus[statB.cle]); // Met à jour le champ //
						apresFrappeObjet(obj); // Met à jour la carte et la barre du bas //
					}); // Fin de l'écouteur − //
					btnBP.addEventListener("click", function () { // Augmente de 1 //
						obj.bonus[statB.cle] = Math.max(0, Number(obj.bonus[statB.cle] || 0) + 1); // Calcule la nouvelle valeur //
						inpB.value = String(obj.bonus[statB.cle]); // Met à jour le champ //
						apresFrappeObjet(obj); // Met à jour la carte et la barre du bas //
					}); // Fin de l'écouteur + //
					inpB.addEventListener("input", function () { // Gère la saisie directe //
						var num = Number(inpB.value); // Convertit en nombre //
						obj.bonus[statB.cle] = (inpB.value === "" || isNaN(num)) ? 0 : Math.max(0, Math.round(num)); // Enregistre l'entier positif //
						apresFrappeObjet(obj); // Met à jour la carte et la barre du bas //
					}); // Fin de l'écouteur de saisie //
					stepperB.appendChild(btnBM); // Ajoute le bouton − //
					stepperB.appendChild(inpB); // Ajoute le champ //
					stepperB.appendChild(btnBP); // Ajoute le bouton + //
					blocB.appendChild(lblB); // Ajoute le label //
					blocB.appendChild(stepperB); // Ajoute le stepper //
					grilleBonus.appendChild(blocB); // Ajoute le bloc à la grille //
				})(BONUS_OBJET[b]); // Passe le bonus courant //
			} // Fin de la boucle sur les bonus //
			fiche.appendChild(grilleBonus); // Insère les bonus dans la fiche //

			var sugObj = trouverSuggestion("objet", obj.cle); // Cherche une suggestion de Claude pour cet objet //
			if (sugObj) { // Affiche le cadre si une suggestion existe //
				fiche.appendChild(creerBlocSuggestion(sugObj, creerBoiteIcone(obj, "at-sug-img", iconesCfg))); // Ajoute le bloc suggestion //
			} // Fin du bloc suggestion //
			fiche.appendChild(creerBlocRemarque("objet", obj.cle)); // Bouton 💬 Remarque pour cet objet //

			// Pied de fiche avec bouton de retrait en deux clics (jamais confirm()) //
			var piedObj = creerEl("div", "at-objet-pied"); // Conteneur aligné à droite //
			var enConfirm = (ui.confirmRetirerObjet === obj.cle); // Teste si le premier clic a déjà eu lieu //
			var btnRetirerObj = creerEl("button", "at-btn at-btn-danger", enConfirm ? "Sûr ? Cliquer encore" : "Retirer l'objet"); // Bouton de retrait //
			btnRetirerObj.type = "button"; // Type bouton standard //
			btnRetirerObj.setAttribute("data-retirer-objet", obj.cle); // Attribut pour le ciblage //
			btnRetirerObj.addEventListener("click", function () { // Gère les deux clics successifs //
				if (ui.confirmRetirerObjet !== obj.cle) { // Premier clic : demande confirmation //
					reinitialiserConfirmRetirerObjet(); // Nettoie un éventuel ancien minuteur //
					ui.confirmRetirerObjet = obj.cle; // Mémorise l'objet en attente de confirmation //
					ui.timerRetirerObjet = setTimeout(function () { // Annule après 5 secondes //
						ui.confirmRetirerObjet = null; // Réinitialise la confirmation //
						ui.timerRetirerObjet = null; // Efface la référence //
						dessinerContenu(); // Remet le libellé normal //
					}, 5000); // Délai de 5 secondes //
					dessinerContenu(); // Affiche « Sûr ? Cliquer encore » //
				} else { // Deuxième clic : retire l'objet //
					reinitialiserConfirmRetirerObjet(); // Coupe le minuteur //
					etat.objets = etat.objets.filter(function (item) { return item.cle !== obj.cle; }); // Retire l'objet de l'état //
					ui.objetCle = null; // Désélectionne l'objet //
					ui.selecteurIconeOuvert = false; // Referme la planche d'icônes //
					majOutils(false); // Met à jour les compteurs de catégories //
					dessinerContenu(); // Met à jour la grille d'objets //
					majBarreBas(); // Met à jour la barre des changements //
				} // Fin du test de confirmation //
			}); // Fin de l'écouteur //
			piedObj.appendChild(btnRetirerObj); // Ajoute le bouton au pied //
			fiche.appendChild(piedObj); // Insère le pied dans la fiche //

			return fiche; // Retourne la fiche complète //
		} // Fin de creerFicheObjet //

		// Remplit la zone centrale selon la vue « Objets » (liste par qualité à gauche, fiche à droite) //
		function dessinerObjets() { // Construit la maquette B : proposés en haut, qualités repliables, fiche à droite //
			if (observerGrilleB) { // Déconnecte l'ancien observateur de la vue cartes si présent //
				observerGrilleB.disconnect(); // Libère l'observateur //
				observerGrilleB = null; // Réinitialise la référence //
			} // Fin du nettoyage //

			var terme = ui.rechercheObjet.trim().toLowerCase(); // Texte de recherche nettoyé //
			var filtreActif = (terme !== "" || ui.filtreObjet !== "toutes"); // Indique si un filtre ou une recherche est actif //
			var iconesCfg = etat.icones || source.icones || null; // Configuration de la planche d'icônes //

			// Filtre les nouveaux objets proposés par Claude //
			var proposes = suggestionsNouveauxObjets().filter(function (s) { // Parcourt les suggestions de type nouveau //
				var objP = s.objet || {}; // Données de l'objet proposé //
				if (ui.filtreObjet !== "toutes" && ui.filtreObjet !== "__suggestions__" && (objP.categorie || "") !== ui.filtreObjet) { // Filtre de catégorie //
					return false; // Exclut les autres catégories //
				} // Fin du filtre catégorie //
				var nomP = objP.nom || s.titre || s.cle || ""; // Nom affiché //
				if (terme && nomP.toLowerCase().indexOf(terme) === -1) { // Filtre par recherche //
					return false; // Exclut si non trouvé //
				} // Fin du filtre recherche //
				return true; // Conserve la proposition //
			}); // Fin du filtrage des propositions //

			// Filtre les objets existants (hors nouvelles suggestions déjà placées en haut) //
			var objetsExistants = objetsFiltres().filter(function (o) { // Récupère les objets filtrés //
				return !o.estNouvelleSuggestion; // Évite les doublons avec le groupe du haut //
			}); // Fin du filtrage //

			// Rassemble toutes les clés visibles pour vérifier ou choisir la sélection courante //
			var clesVisibles = []; // Liste des clés affichées //
			for (var vp = 0; vp < proposes.length; vp++) { clesVisibles.push(proposes[vp].cle); } // Ajoute les proposés //
			for (var vo = 0; vo < objetsExistants.length; vo++) { clesVisibles.push(objetsExistants[vo].cle); } // Ajoute les existants //

			if (clesVisibles.length === 0) { // Cas où aucun objet ne correspond //
				zoneContenu.replaceChildren(creerEl("p", "at-doux", "Aucun objet trouvé.")); // Message simple //
				return; // Arrête le rendu //
			} // Fin du test vide //

			if (!ui.objetCle || clesVisibles.indexOf(ui.objetCle) === -1) { // Sélectionne le premier visible si besoin //
				ui.objetCle = clesVisibles[0]; // Sélection automatique //
			} // Fin de l'ajustement de sélection //

			var listeEl = creerEl("div", "at-liste"); // Colonne de gauche : liste des objets //

			// Fabrique une ligne cliquable pour un objet existant //
			function creerLigneObjet(obj) { // Retourne le bouton de ligne dans la liste //
				var estActive = (ui.objetCle === obj.cle); // Teste si cet objet est sélectionné //
				var ligne = creerEl("button", "at-liste-item" + (estActive ? " at-actif" : "")); // Bouton de ligne //
				ligne.type = "button"; // Type bouton standard //
				ligne.setAttribute("data-carte-objet", obj.cle); // Attribut conservé //

				var miniImg = creerBoiteIcone(obj, "at-mini-img", iconesCfg); // Mini-case d'icône //
				appliquerFondQualite(miniImg, obj); // Teinte le fond selon la qualité //
				ligne.appendChild(miniImg); // Ajoute l'icône //

				var texte = creerEl("div", "at-liste-item-texte"); // Colonne nom + badges //
				var titreL = creerEl("div", "at-liste-item-nom", obj.nom || "Sans nom"); // Nom de l'objet //
				titreL.setAttribute("data-nom-objet", obj.cle); // Mise à jour en direct //
				texte.appendChild(titreL); // Ajoute le nom //

				var badges = creerEl("div", "at-liste-item-badges"); // Ligne catégorie et badges //
				var catSpan = creerEl("span", "at-doux", obj.categorie ? libelleCategorie(obj.categorie) : "sans catégorie"); // Catégorie //
				catSpan.setAttribute("data-cat-carte-objet", obj.cle); // Mise à jour en direct //
				badges.appendChild(catSpan); // Ajoute la catégorie //
				if (trouverSuggestion("objet", obj.cle)) { // Badge 💡 si suggestion existante //
					badges.appendChild(creerEl("span", "at-badge-suggestion", "💡")); // Petit badge 💡 //
				} // Fin du badge suggestion //
				if (objetEnAttente(obj.cle) || suggestionEnAttente("objet", obj.cle)) { // Badge ⏳ envoyé si en attente //
					badges.appendChild(creerEl("span", "at-badge-attente", "⏳ envoyé")); // Étiquette d'attente //
				} // Fin du badge attente //
				if (obj.propose === true) { // Badge proposé par Claude //
					badges.appendChild(creerEl("span", "at-badge-propose", "proposé par Claude")); // Étiquette proposé //
				} // Fin du badge proposé //
				texte.appendChild(badges); // Ajoute les badges //
				ligne.appendChild(texte); // Ajoute le bloc texte à la ligne //

				ligne.addEventListener("click", function () { // Sélectionne l'objet et affiche sa fiche à droite //
					reinitialiserConfirmRetirerObjet(); // Annule une confirmation en cours ailleurs //
					ui.objetCle = obj.cle; // Mémorise la sélection //
					ui.selecteurIconeOuvert = false; // Replie la planche d'icônes à l'ouverture //
					dessinerObjets(); // Met à jour la sélection et la fiche //
				}); // Fin de l'écouteur //

				return ligne; // Retourne la ligne prête //
			} // Fin de creerLigneObjet //

			// 1. Tout en haut : groupe « Proposés par Claude (N) » //
			if (proposes.length > 0) { // Affiche le groupe seulement s'il contient des propositions //
				var grpProp = creerEl("div", "at-groupe-prop"); // Cadre pointillé or //
				grpProp.appendChild(creerEl("div", "at-groupe-prop-titre", "Proposés par Claude (" + proposes.length + ")")); // Titre avec compteur //
				for (var ip = 0; ip < proposes.length; ip++) { // Parcourt chaque nouvel objet proposé //
					(function (sug) { // Capture la suggestion //
						var objP = sug.objet || {}; // Données prévues de l'objet //
						var estActive = (ui.objetCle === sug.cle); // Teste si cette proposition est sélectionnée //
						var ligneP = creerEl("button", "at-liste-item" + (estActive ? " at-actif" : "")); // Bouton de ligne //
						ligneP.type = "button"; // Type bouton standard //
						ligneP.setAttribute("data-carte-objet", sug.cle); // Attribut conservé //

						var miniImgP = creerBoiteSuggestionImage(sug, "at-mini-img"); // Mini-case d'icône //
						appliquerFondQualite(miniImgP, objP); // Teinte le fond si qualité prévue //
						ligneP.appendChild(miniImgP); // Ajoute l'icône //

						var texteP = creerEl("div", "at-liste-item-texte"); // Colonne nom + badges //
						texteP.appendChild(creerEl("div", "at-liste-item-nom", objP.nom || sug.titre || sug.cle)); // Nom proposé //
						var badgesP = creerEl("div", "at-liste-item-badges"); // Ligne catégorie et badges //
						if (objP.categorie) { // Affiche la catégorie prévue si renseignée //
							badgesP.appendChild(creerEl("span", "at-doux", libelleCategorie(objP.categorie))); // Catégorie //
						} // Fin de la catégorie //
						badgesP.appendChild(creerEl("span", "at-badge-suggestion", "💡")); // Badge suggestion //
						badgesP.appendChild(creerEl("span", "at-badge-propose", "proposé par Claude")); // Badge proposé //
						if (suggestionEnAttente("objet", sug.cle)) { // Badge si réponse déjà envoyée //
							badgesP.appendChild(creerEl("span", "at-badge-attente", "⏳ envoyé")); // Étiquette d'attente //
						} // Fin du badge attente //
						texteP.appendChild(badgesP); // Ajoute les badges //
						ligneP.appendChild(texteP); // Ajoute le bloc texte //

						ligneP.addEventListener("click", function () { // Ouvre la fiche proposée à droite //
							reinitialiserConfirmRetirerObjet(); // Annule une confirmation en cours //
							ui.objetCle = sug.cle; // Mémorise la sélection //
							ui.selecteurIconeOuvert = false; // Replie la planche d'icônes //
							dessinerObjets(); // Redessine liste et fiche //
						}); // Fin de l'écouteur //

						grpProp.appendChild(ligneP); // Ajoute la ligne au groupe //
					})(proposes[ip]); // Passe la suggestion courante //
				} // Fin de la boucle sur les propositions //
				listeEl.appendChild(grpProp); // Insère le groupe tout en haut de la liste //
			} // Fin du groupe Proposés par Claude //

			// Fabrique un groupe repliable <details> en conservant son état d'ouverture //
			function creerGroupeRepliable(cleGroupe, libelleNoeud, items) { // Retourne le details prêt //
				var det = creerEl("details", "at-groupe-liste"); // Groupe repliable //
				var contientSelection = items.some(function (o) { return o.cle === ui.objetCle; }); // Teste si l'objet actif est dedans //
				if (filtreActif && items.length > 0) { // Ouvre automatiquement si recherche ou filtre avec résultat //
					det.open = true; // Déplie le groupe //
				} else if (ui.groupesObjetsOuverts[cleGroupe] !== undefined) { // Restaure l'état mémorisé //
					det.open = ui.groupesObjetsOuverts[cleGroupe]; // Applique l'état gardé //
				} else if (contientSelection) { // Sinon ouvre le groupe qui contient l'objet actif //
					det.open = true; // Déplie ce groupe //
				} // Fin des conditions d'ouverture //

				det.addEventListener("toggle", function () { // Mémorise les ouvertures/fermetures manuelles //
					ui.groupesObjetsOuverts[cleGroupe] = det.open; // Sauvegarde dans ui //
				}); // Fin de l'écouteur //

				var som = creerEl("summary"); // En-tête cliquable du groupe //
				som.appendChild(libelleNoeud); // Titre coloré ou texte //
				som.appendChild(creerEl("span", "at-doux", String(items.length))); // Nombre d'objets //
				det.appendChild(som); // Ajoute le summary //

				var corpsG = creerEl("div", "at-groupe-liste-corps"); // Conteneur des lignes //
				for (var ii = 0; ii < items.length; ii++) { // Parcourt les objets du groupe //
					corpsG.appendChild(creerLigneObjet(items[ii])); // Ajoute la ligne //
				} // Fin de la boucle //
				det.appendChild(corpsG); // Ajoute les lignes au groupe //
				return det; // Retourne le details //
			} // Fin de creerGroupeRepliable //

			// 2. Groupes repliables par qualité, d'Épique à Commune //
			for (var iq = QUALITES_OBJET.length - 1; iq >= 0; iq--) { // Parcourt de Épique (3) à Commune (0) //
				var qInfo = QUALITES_OBJET[iq]; // Descripteur de la qualité //
				var itemsQ = objetsExistants.filter(function (o) { // Filtre les objets de cette qualité //
					return objetAQualite(o) && qualiteObjet(o) === qInfo.cle; // Teste qualité applicable et correspondante //
				}); // Fin du filtrage //
				var titreQ = creerEl("span", "", "● " + qInfo.label); // Libellé avec pastille //
				titreQ.style.color = qInfo.couleur; // Couleur de la qualité //
				listeEl.appendChild(creerGroupeRepliable(qInfo.cle, titreQ, itemsQ)); // Ajoute le groupe à la liste //
			} // Fin de la boucle sur les qualités //

			// 3. Dernier groupe : « Autres objets » (nourriture, potions, matériaux...) //
			var itemsAutres = objetsExistants.filter(function (o) { // Filtre les objets sans qualité //
				return !objetAQualite(o); // Exclut les objets équipables //
			}); // Fin du filtrage //
			listeEl.appendChild(creerGroupeRepliable("autres", creerEl("span", "", "Autres objets"), itemsAutres)); // Ajoute le groupe Autres objets //

			// Fiche de l'objet sélectionné à droite //
			var objActif = trouverParCle(etat.objets, ui.objetCle); // Cherche dans les objets existants //
			var sugActif = !objActif ? trouverSuggestion("objet", ui.objetCle) : null; // Sinon cherche dans les propositions //
			var ficheDroite = objActif ? creerFicheObjet(objActif) : creerFicheNouvelObjetPropose(sugActif); // Construit la fiche //

			var corpsObj = creerEl("div", "at-corps-a"); // Mise en page liste à gauche + fiche à droite //
			corpsObj.appendChild(listeEl); // Colonne de gauche //
			corpsObj.appendChild(ficheDroite); // Colonne de droite //
			zoneContenu.replaceChildren(corpsObj); // Affiche la vue complète //
		} // Fin de dessinerObjets //

		// Remplit la zone centrale selon la vue « Règles » (menu des sujets à gauche, fiche en grand à droite) //
		function dessinerRegles() { // Construit la maquette B des règles du jeu //
			if (observerGrilleB) { // Déconnecte l'observateur de la vue cartes si présent //
				observerGrilleB.disconnect(); // Stoppe l'observation //
				observerGrilleB = null; // Efface la référence //
			} // Fin du nettoyage //
			var sujets = (etat.regles && Array.isArray(etat.regles.sujets)) ? etat.regles.sujets : []; // Liste des sujets //
			if (sujets.length === 0) { // Cas sans aucune règle //
				zoneContenu.replaceChildren(creerEl("div", "at-vide", "Aucune règle chargée.")); // Message discret //
				return; // Sort de la fonction //
			} // Fin du cas vide //
			if (!ui.sujetRegleCle || !trouverSujetRegle(etat.regles, ui.sujetRegleCle)) { // Assure un sujet sélectionné valide //
				ui.sujetRegleCle = sujets[0].cle; // Sélectionne le premier sujet //
			} // Fin de la vérification //

			var corps = creerEl("div", "at-corps-a"); // Disposition deux colonnes : menu à gauche, fiche à droite //
			var menuEl = creerEl("div", "at-liste"); // Colonne de gauche //

			var creerBadgeEtat = function (etatTxt) { // Fabrique l'étiquette « dans le jeu » ou « prévue » //
				var estJeu = (etatTxt === "dans le jeu"); // Teste l'état //
				return creerEl("span", "at-rg-badge " + (estJeu ? "at-rg-badge-jeu" : "at-rg-badge-prevu"), etatTxt || "prévue"); // Retourne la pastille //
			}; // Fin de creerBadgeEtat //

			var sujetEstModifie = function (s) { // Vérifie si au moins une règle du sujet diffère de la base //
				var sBase = trouverSujetRegle(base.regles, s.cle); // Sujet d'origine //
				if (!sBase) { return false; } // Faux si absent //
				for (var i = 0; i < (s.regles || []).length; i++) { // Parcourt les règles //
					var rB = trouverParCle(sBase.regles, s.regles[i].cle); // Règle d'origine //
					if (rB && JSON.stringify(rB.valeur) !== JSON.stringify(s.regles[i].valeur)) { // Compare les valeurs //
						return true; // Au moins une règle modifiée //
					} // Fin du test //
				} // Fin de la boucle //
				return false; // Aucune modification //
			}; // Fin de sujetEstModifie //

			for (var is = 0; is < sujets.length; is++) { // Construit chaque bouton du menu de gauche //
				(function (suj) { // Capture le sujet courant //
					var actif = (ui.sujetRegleCle === suj.cle); // Teste s'il est sélectionné //
					var item = creerEl("button", "at-liste-item at-rg-menu-item" + (actif ? " at-actif" : "")); // Bouton du menu //
					item.type = "button"; // Type bouton standard //
					item.setAttribute("data-regle-sujet", suj.cle); // Attribut pour le ciblage //
					var ligneTitre = creerEl("span", ""); // Titre du sujet //
					ligneTitre.appendChild(creerEl("strong", "", suj.nom)); // Nom en gras //
					if (sujetEstModifie(suj)) { // Indique si le sujet contient des modifications //
						ligneTitre.appendChild(document.createTextNode(" • modifié")); // Mention discrète //
					} // Fin de la mention //
					item.appendChild(ligneTitre); // Ajoute le titre //
					item.appendChild(creerBadgeEtat(suj.etat)); // Ajoute l'étiquette d'état sous le titre //
					item.addEventListener("click", function () { // Change de sujet //
						ui.sujetRegleCle = suj.cle; // Mémorise le sujet choisi //
						dessinerRegles(); // Redessine la vue Règles //
					}); // Fin du clic //
					menuEl.appendChild(item); // Ajoute au menu //
				})(sujets[is]); // Passe le sujet courant //
			} // Fin de la boucle menu //

			var sujetActif = trouverSujetRegle(etat.regles, ui.sujetRegleCle); // Sujet affiché à droite //
			var sujetBaseActif = trouverSujetRegle(base.regles, ui.sujetRegleCle); // Sujet de référence //
			var fiche = creerEl("div", "at-fiche"); // Panneau droit en grand //

			var entete = creerEl("div", "at-rg-fiche-entete"); // En-tête titre + état //
			entete.appendChild(creerEl("h3", "at-fiche-titre", sujetActif.nom)); // Titre du sujet //
			entete.appendChild(creerBadgeEtat(sujetActif.etat)); // Badge d'état //
			fiche.appendChild(entete); // Ajoute l'en-tête //
			if (sujetActif.intro) { // Phrase d'introduction du sujet //
				fiche.appendChild(creerEl("p", "at-doux", sujetActif.intro)); // Affiche l'intro //
			} // Fin de l'intro //

			var zoneTableauxDirect = creerEl("div", "at-rg-liste-regles"); // Conteneur des tableaux recalculés en direct //
			var majTableauxDirect = function () { // Recalcule les tableaux XP ou Vie en direct sans casser le focus //
				if (sujetActif.cle === "xp") { // Tableaux des 9 premiers niveaux //
					var facteur = lireRegleNombre(etat.regles, "xp", "facteur_xp", 5); // Facteur de la formule XP //
					var encXp = creerEl("div", "at-rg-encadre"); // Encadré du tableau XP //
					encXp.appendChild(creerEl("h4", "at-rg-encadre-titre", "Aperçu des 9 premiers niveaux (XP = " + facteur + " × n × (n + 3))")); // Titre //
					var wrapXp = creerEl("div", "at-rg-table-wrap"); // Conteneur défilable //
					var tblXp = creerEl("table", "at-rg-table"); // Tableau XP //
					tblXp.innerHTML = "<thead><tr><th>Passage</th><th>XP pour ce niveau</th><th>XP totale</th></tr></thead>"; // En-tête //
					var tbodyXp = creerEl("tbody"); // Corps du tableau //
					var totalXp = 0; // Cumul depuis le niveau 1 //
					for (var n = 1; n <= 9; n++) { // Parcourt les 9 premiers niveaux //
						var marche = Math.round(facteur * n * (n + 3)); // XP pour passer de n à n + 1 //
						totalXp += marche; // Ajoute au cumul //
						var trXp = creerEl("tr"); // Ligne du niveau //
						trXp.appendChild(creerEl("td", "", "Niveau " + n + " → " + (n + 1))); // Passage //
						trXp.appendChild(creerEl("td", "", String(marche) + " XP")); // Marche //
						trXp.appendChild(creerEl("td", "", String(totalXp) + " XP")); // Cumul //
						tbodyXp.appendChild(trXp); // Ajoute la ligne //
					} // Fin de la boucle niveaux //
					tblXp.appendChild(tbodyXp); // Ajoute le corps //
					wrapXp.appendChild(tblXp); // Enveloppe //
					encXp.appendChild(wrapXp); // Ajoute à l'encadré //
					zoneTableauxDirect.replaceChildren(encXp); // Met à jour la zone en direct //
				} else if (sujetActif.cle === "vie") { // Tableaux Vie, défense et qualité //
					var multCorps = lireRegleNombre(etat.regles, "vie", "mult_armure_corps", 1.5); // Multiplicateur armure du corps //
					var poidsDef = lireRegleNombre(etat.regles, "vie", "poids_defense", 3); // Poids de la défense //
					var niveauxEx = [1, 10, 20, 30]; // Niveaux affichés //

					var encQual = creerEl("div", "at-rg-encadre"); // Encadré 1 : bonus par qualité //
					encQual.appendChild(creerEl("h4", "at-rg-encadre-titre", "Bonus des objets selon le niveau (ordinaire / armure du corps)")); // Titre //
					var wrapQ = creerEl("div", "at-rg-table-wrap"); // Conteneur défilable //
					var tblQ = creerEl("table", "at-rg-table"); // Tableau des bonus //
					var headQ = "<thead><tr><th>Qualité</th>"; // Prépare l'en-tête //
					for (var ni = 0; ni < niveauxEx.length; ni++) { // Colonnes des niveaux //
						headQ += "<th>Niv. " + niveauxEx[ni] + "</th>"; // Ajoute la colonne //
					} // Fin de l'en-tête //
					tblQ.innerHTML = headQ + "</tr></thead>"; // Applique l'en-tête //
					var tbodyQ = creerEl("tbody"); // Corps du tableau //
					for (var iq = 0; iq < QUALITES_OBJET.length; iq++) { // Parcourt les 4 qualités //
						var q = QUALITES_OBJET[iq]; // Descripteur de qualité //
						var partQ = partQualiteRegle(etat.regles, q.cle); // Part de vie //
						var trQ = creerEl("tr"); // Ligne de la qualité //
						trQ.appendChild(creerEl("td", "", q.label + " (" + Math.round(partQ * 100) + " %)")); // Nom + % //
						for (var nj = 0; nj < niveauxEx.length; nj++) { // Parcourt les 4 niveaux //
							var vieN = vieReferenceNiveau(etat.regles, niveauxEx[nj]); // Vie de référence du niveau //
							var bOrd = Math.max(1, Math.round(vieN * partQ)); // Pièce ordinaire //
							var bCorps = Math.max(1, Math.round(vieN * partQ * multCorps)); // Armure du corps //
							trQ.appendChild(creerEl("td", "", "+" + bOrd + " / +" + bCorps)); // Affiche les deux chiffres //
						} // Fin des niveaux //
						tbodyQ.appendChild(trQ); // Ajoute la ligne //
					} // Fin des qualités //
					tblQ.appendChild(tbodyQ); // Ajoute le corps //
					wrapQ.appendChild(tblQ); // Enveloppe //
					encQual.appendChild(wrapQ); // Ajoute à l'encadré //

					var encDef = creerEl("div", "at-rg-encadre"); // Encadré 2 : part des dégâts reçue au niveau 1 //
					var vie1 = vieReferenceNiveau(etat.regles, 1); // Vie de référence au niveau 1 //
					encDef.appendChild(creerEl("h4", "at-rg-encadre-titre", "Part des dégâts reçue au niveau 1 (vie = " + Math.round(vie1) + " PV)")); // Titre //
					var wrapD = creerEl("div", "at-rg-table-wrap"); // Conteneur défilable //
					var tblD = creerEl("table", "at-rg-table"); // Tableau de défense //
					tblD.innerHTML = "<thead><tr><th>Défense de la cible</th><th>Part reçue</th><th>Dégâts pour 20 bruts</th></tr></thead>"; // En-tête //
					var tbodyD = creerEl("tbody"); // Corps du tableau //
					var defsEx = [5, 10, 20, 30]; // Défenses d'exemple //
					for (var di = 0; di < defsEx.length; di++) { // Parcourt chaque valeur de défense //
						var dVal = defsEx[di]; // Défense //
						var partR = vie1 / (vie1 + poidsDef * dVal); // Formule Progression.part_recue //
						var trD = creerEl("tr"); // Ligne //
						trD.appendChild(creerEl("td", "", String(dVal) + " défense")); // Défense //
						trD.appendChild(creerEl("td", "", String(Math.round(partR * 100)) + " %")); // Pourcentage reçu //
						trD.appendChild(creerEl("td", "", String(Math.max(1, Math.round(20 * partR))) + " dégâts")); // Exemple sur 20 //
						tbodyD.appendChild(trD); // Ajoute la ligne //
					} // Fin de la boucle défense //
					tblD.appendChild(tbodyD); // Ajoute le corps //
					wrapD.appendChild(tblD); // Enveloppe //
					encDef.appendChild(wrapD); // Ajoute à l'encadré //

					zoneTableauxDirect.replaceChildren(encQual, encDef); // Met à jour les deux encadrés //
				} // Fin du cas vie //
			}; // Fin de majTableauxDirect //

			var creerLigneModif = function (rAct, rBase, formaterFn, surRemettre) { // Crée la barre « ancienne → nouvelle » + bouton Remettre //
				var barre = creerEl("div", "at-rg-modif-barre"); // Barre bleue d'information //
				var txtAv = formaterFn(rBase.valeur); // Ancienne valeur //
				var txtAp = formaterFn(rAct.valeur); // Nouvelle valeur //
				barre.appendChild(creerEl("span", "", txtAv + " → " + txtAp)); // Résumé avant → après //
				var btnRem = creerEl("button", "at-btn at-rg-btn-remettre", "Remettre"); // Bouton de remise à zéro //
				btnRem.type = "button"; // Type bouton standard //
				btnRem.addEventListener("click", surRemettre); // Restaure la valeur d'origine //
				barre.appendChild(btnRem); // Ajoute le bouton //
				return barre; // Retourne la barre //
			}; // Fin de creerLigneModif //

			if (sujetActif.cle === "races") { // Affichage en cartes par race //
				var racesDef = [ // Liste des 5 cartes de race dans l'ordre //
					{ prefixe: "humains", titre: "Humains", raceNom: "Humains" }, // Carte Humains //
					{ prefixe: "elfes", titre: "Elfes", raceNom: "Elfes" }, // Carte Elfes //
					{ prefixe: "gobelins", titre: "Gobelins", raceNom: "Gobelins" }, // Carte Gobelins //
					{ prefixe: "nains", titre: "Nains (forgerons et mineurs des montagnes)", raceNom: "Nains" }, // Carte Nains //
					{ prefixe: "betes", titre: "Bêtes (plus tard)", raceNom: "Bêtes" } // Carte Bêtes //
				]; // Fin des cartes de race //

				// Ouvre la fiche d'un personnage dans la vue Les cartes //
				var ouvrirFicheDepuisRegles = function (persoCible) { // Redirige vers la fiche cliquée //
					ui.vue = "cartes"; // Bascule sur l'onglet Les cartes //
					ui.filtre = persoCible.groupe || "jouable"; // Active l'onglet du groupe du personnage //
					ui.recherche = ""; // Réinitialise la recherche pour qu'il soit visible //
					ui.persoCle = persoCible.cle; // Sélectionne le personnage //
					ui.ficheOuverteB = true; // Ouvre sa fiche //
					ui.attaqueOuverte = null; // Referme toute attaque ouverte //
					toutRedessiner(); // Met à jour toute l'interface //
				}; // Fin de ouvrirFicheDepuisRegles //

				// Construit une rangée de petits portraits + noms cliquables (max 8 par défaut) //
				var creerListeMembres = function (membres, maxAff) { // Crée la liste des membres //
					var wrapM = creerEl("div", "at-rg-membres"); // Conteneur des pastilles membres //
					if (!membres || membres.length === 0) { // Cas sans aucun membre //
						wrapM.appendChild(creerEl("span", "at-doux", "Aucun personnage")); // Texte discret //
						return wrapM; // Retourne la zone vide //
					} // Fin du cas vide //
					var limite = maxAff ? Math.min(membres.length, maxAff) : membres.length; // Borne à maxAff si fourni //
					for (var im = 0; im < limite; im++) { // Parcourt les membres affichés //
						(function (pMembre) { // Capture le personnage courant //
							var btnM = creerEl("button", "at-rg-membre-btn"); // Bouton portrait + nom //
							btnM.type = "button"; // Type bouton standard //
							btnM.appendChild(creerBoiteImage(pMembre, "at-rg-membre-img")); // Petit portrait //
							btnM.appendChild(creerEl("span", "", pMembre.nom || pMembre.cle)); // Nom du personnage //
							btnM.addEventListener("click", function () { // Ouvre la fiche au clic //
								ouvrirFicheDepuisRegles(pMembre); // Ouvre la fiche //
							}); // Fin du clic //
							wrapM.appendChild(btnM); // Ajoute le bouton //
						})(membres[im]); // Passe le personnage courant //
					} // Fin de la boucle //
					if (maxAff && membres.length > maxAff) { // Indique le surplus si > 8 //
						wrapM.appendChild(creerEl("span", "at-doux", "+ " + (membres.length - maxAff) + " autres")); // Compteur restant //
					} // Fin du surplus //
					return wrapM; // Retourne la liste //
				}; // Fin de creerListeMembres //

				var grilleRaces = creerEl("div", "at-rg-races-grille"); // Grille de cartes //
				for (var ir = 0; ir < racesDef.length; ir++) { // Parcourt chaque race //
					(function (raceInfo) { // Capture la race courante //
						var rAv = trouverParCle(sujetActif.regles, raceInfo.prefixe + "_avantage"); // Règle Avantage //
						var rAvBase = sujetBaseActif ? trouverParCle(sujetBaseActif.regles, raceInfo.prefixe + "_avantage") : null; // Base Avantage //
						var rDef = trouverParCle(sujetActif.regles, raceInfo.prefixe + "_defaut"); // Règle Défaut //
						var rDefBase = sujetBaseActif ? trouverParCle(sujetBaseActif.regles, raceInfo.prefixe + "_defaut") : null; // Base Défaut //
						var modAv = !!(rAv && rAvBase && rAv.valeur !== rAvBase.valeur); // Avantage modifié //
						var modDef = !!(rDef && rDefBase && rDef.valeur !== rDefBase.valeur); // Défaut modifié //
						var carte = creerEl("div", "at-rg-race-carte" + ((modAv || modDef) ? " at-rg-modif" : "")); // Carte de race //
						carte.appendChild(creerEl("h4", "at-rg-race-titre", raceInfo.titre)); // Titre de la race //

						var membresRace = etat.personnages.filter(function (p) { return (p.race || "") === raceInfo.raceNom; }); // Personnages de cette race //
						carte.appendChild(creerListeMembres(membresRace, 8)); // 8 au plus + « + N autres » //

						var ajouterChampRace = function (lblTxt, rObj, rOrig, estMod) { // Crée un champ texte pour Avantage ou Défaut //
							if (!rObj) { return; } // Ignore si absent //
							var grp = creerEl("div", "at-groupe-champ"); // Conteneur du champ //
							var idR = "at-rg-" + rObj.cle; // Identifiant unique //
							var lbl = creerEl("label", "at-label", lblTxt); // Libellé //
							lbl.setAttribute("for", idR); // Lie au champ //
							var inp = creerEl("input", "at-champ"); // Champ texte //
							inp.id = idR; // Assigne l'identifiant //
							inp.type = "text"; // Type texte //
							inp.value = rObj.valeur || ""; // Valeur actuelle //
							inp.setAttribute("data-regle-cle", rObj.cle); // Attribut pour le ciblage //
							var zoneModif = creerEl("div"); // Emplacement pour la barre de modification //
							var majZoneModif = function () { // Met à jour l'indicateur sans recréer le champ //
								var mod = !!(rOrig && rObj.valeur !== rOrig.valeur); // Teste le changement //
								carte.classList.toggle("at-rg-modif", (rAv && rAvBase && rAv.valeur !== rAvBase.valeur) || (rDef && rDefBase && rDef.valeur !== rDefBase.valeur)); // Bordure bleue //
								if (mod) { // Affiche l'ancienne valeur et Remettre //
									zoneModif.replaceChildren(creerLigneModif(rObj, rOrig, function (v) { return String(v || ""); }, function () {
										rObj.valeur = rOrig.valeur; // Restaure la valeur d'origine //
										inp.value = rObj.valeur; // Synchronise le champ //
										majZoneModif(); // Met à jour l'indicateur //
										majBarreBas(); // Met à jour la barre du bas //
									})); // Insère la barre //
								} else { // Vide si revenu à l'origine //
									zoneModif.replaceChildren(); // Nettoie //
								} // Fin du test //
							}; // Fin de majZoneModif //
							inp.addEventListener("input", function () { // Enregistre pendant la frappe //
								rObj.valeur = inp.value; // Met à jour la valeur //
								majZoneModif(); // Met à jour la barre de modification //
								majBarreBas(); // Met à jour la barre du bas //
							}); // Fin de l'écouteur //
							grp.appendChild(lbl); // Ajoute le label //
							grp.appendChild(inp); // Ajoute le champ //
							grp.appendChild(zoneModif); // Ajoute la zone de modification //
							carte.appendChild(grp); // Ajoute à la carte //
							if (estMod) { majZoneModif(); } // Affiche l'état modifié initial si besoin //
						}; // Fin de ajouterChampRace //

						ajouterChampRace("Avantage", rAv, rAvBase, modAv); // Champ Avantage //
						ajouterChampRace("Défaut", rDef, rDefBase, modDef); // Champ Défaut //
						grilleRaces.appendChild(carte); // Ajoute la carte à la grille //
					})(racesDef[ir]); // Passe la race courante //
				} // Fin de la boucle sur les races //
				fiche.appendChild(grilleRaces); // Insère les cartes de races //

				// Construit un bloc simple regroupant les personnages selon un champ (famille ou clan) //
				var creerBlocRegroupement = function (titreBloc, cleChamp) { // Fabrique Familles de monstres ou Groupes //
					var bloc = creerEl("div", "at-rg-encadre"); // Encadré simple //
					bloc.appendChild(creerEl("h4", "at-rg-encadre-titre", titreBloc)); // Titre du bloc //
					var mapG = {}; // Dictionnaire valeur -> membres //
					for (var ip = 0; ip < etat.personnages.length; ip++) { // Parcourt les personnages //
						var valG = String(etat.personnages[ip][cleChamp] || "").trim(); // Lit la valeur non vide //
						if (!valG) { continue; } // Ignore ceux sans valeur //
						if (!mapG[valG]) { mapG[valG] = []; } // Initialise la liste //
						mapG[valG].push(etat.personnages[ip]); // Ajoute le personnage //
					} // Fin de la boucle //
					var cles = Object.keys(mapG).sort(function (a, b) { return a.localeCompare(b, "fr"); }); // Trie par ordre alphabétique //
					if (cles.length === 0) { // Cas sans aucun membre //
						bloc.appendChild(creerEl("p", "at-doux", "Aucun personnage renseigné.")); // Texte discret //
						return bloc; // Retourne le bloc //
					} // Fin du cas vide //
					for (var ic = 0; ic < cles.length; ic++) { // Parcourt chaque famille ou groupe //
						var nomC = cles[ic]; // Nom de la famille ou du groupe //
						var sous = creerEl("div", "at-rg-sous-groupe"); // Ligne du sous-groupe //
						sous.appendChild(creerEl("div", "at-label", nomC + " (" + mapG[nomC].length + ")")); // Nom et effectif //
						sous.appendChild(creerListeMembres(mapG[nomC], 0)); // Tous les membres cliquables //
						bloc.appendChild(sous); // Ajoute au bloc //
					} // Fin de la boucle //
					return bloc; // Retourne l'encadré //
				}; // Fin de creerBlocRegroupement //

				fiche.appendChild(creerBlocRegroupement("Familles de monstres", "famille")); // Bloc Familles de monstres //
				fiche.appendChild(creerBlocRegroupement("Groupes", "clan")); // Bloc Groupes //
			} else { // Affichage standard des règles du sujet //
				var listeRegles = creerEl("div", "at-rg-liste-regles"); // Conteneur vertical des règles //
				for (var irg = 0; irg < (sujetActif.regles || []).length; irg++) { // Parcourt chaque règle //
					(function (rAct) { // Capture la règle courante //
						var rBase = sujetBaseActif ? trouverParCle(sujetBaseActif.regles, rAct.cle) : null; // Règle d'origine //
						var estModifie = function () { // Teste si la règle diffère de la base //
							return !!(rBase && JSON.stringify(rBase.valeur) !== JSON.stringify(rAct.valeur)); // Compare en JSON //
						}; // Fin de estModifie //
						var ligne = creerEl("div", "at-rg-ligne" + (estModifie() ? " at-rg-modif" : "")); // Bloc de la règle //
						var zoneModifR = creerEl("div"); // Emplacement pour la barre ancienne → nouvelle //

						var estPourcent = (rAct.cle === "part_perdue_defaite"); // Saisie et affichage en % pour la part perdue en défaite //
						var versPourcent = function (frac) { return Math.round(Number(frac) * 10000) / 100; }; // Convertit fraction en % //
						var formaterR = function (v) { // Formate une valeur pour l'affichage //
							if (rAct.type === "tableau") { return "tableau"; } // Cas tableau //
							if (estPourcent) { return String(versPourcent(v)).replace(".", ",") + " %"; } // Cas pourcentage //
							if (rAct.type === "nombre") { return String(v).replace(".", ",") + (rAct.unite ? " " + rAct.unite : ""); } // Cas nombre //
							return String(v || ""); // Cas texte //
						}; // Fin de formaterR //

						var rafraichirEtatModif = function (apresReset) { // Met à jour le marquage de modification //
							ligne.classList.toggle("at-rg-modif", estModifie()); // Applique ou retire la classe //
							if (estModifie()) { // Affiche la barre ancienne → nouvelle + Remettre //
								zoneModifR.replaceChildren(creerLigneModif(rAct, rBase, formaterR, function () {
									rAct.valeur = copierProfond(rBase.valeur); // Restaure la valeur d'origine //
									if (apresReset) { apresReset(); } // Met à jour le contrôle visuel //
									rafraichirEtatModif(apresReset); // Met à jour le marquage //
									majTableauxDirect(); // Met à jour les tableaux en direct //
									majBarreBas(); // Met à jour la barre du bas //
								})); // Insère la barre //
							} else { // Nettoie si revenu à la valeur d'origine //
								zoneModifR.replaceChildren(); // Vide la zone //
							} // Fin du test //
						}; // Fin de rafraichirEtatModif //

						if (rAct.type === "nombre") { // Contrôle numérique avec −, saisie et + bornés à min/max //
							var haut = creerEl("div", "at-rg-ligne-haut"); // Ligne titre + contrôle //
							var gauche = creerEl("div", ""); // Bloc titre + aide //
							var idN = "at-rg-" + rAct.cle; // Identifiant unique //
							var lblN = creerEl("label", "at-label", rAct.nom); // Libellé de la règle //
							lblN.setAttribute("for", idN); // Lie au champ //
							gauche.appendChild(lblN); // Ajoute le libellé //
							if (rAct.aide) { // Aide en une phrase simple //
								gauche.appendChild(creerEl("div", "at-doux", rAct.aide)); // Affiche l'aide //
							} // Fin de l'aide //
							haut.appendChild(gauche); // Ajoute à gauche //

							var minV = estPourcent ? 0 : ((rAct.min !== null && rAct.min !== undefined) ? Number(rAct.min) : 0); // Borne min affichée //
							var maxV = estPourcent ? 100 : ((rAct.max !== null && rAct.max !== undefined) ? Number(rAct.max) : 9999); // Borne max affichée //
							var pas = estPourcent ? 5 : ((Math.floor(minV) !== minV || rAct.unite === "×" || rAct.cle === "vie_reference_par_niveau") ? 0.1 : 1); // Pas adapté //
							var valeurAffichee = function () { return estPourcent ? versPourcent(rAct.valeur) : Number(rAct.valeur); }; // Valeur dans le champ //

							var ctrl = creerEl("div", "at-rg-controle"); // Conteneur stepper + unité //
							var stepper = creerEl("div", "at-stepper"); // Boîte − / saisie / + //
							var btnM = creerEl("button", "at-btn", "−"); // Bouton diminuer //
							btnM.type = "button"; // Type bouton //
							btnM.setAttribute("aria-label", "Diminuer " + rAct.nom); // Libellé accessible //
							var inpN = creerEl("input", "at-champ"); // Champ numérique //
							inpN.id = idN; // Assigne l'identifiant //
							inpN.type = "number"; // Type numérique //
							inpN.min = String(minV); // Borne min //
							inpN.max = String(maxV); // Borne max //
							inpN.step = String(pas); // Pas //
							inpN.value = String(valeurAffichee()); // Valeur actuelle //
							inpN.setAttribute("data-regle-cle", rAct.cle); // Attribut pour le ciblage //
							var btnP = creerEl("button", "at-btn", "+"); // Bouton augmenter //
							btnP.type = "button"; // Type bouton //
							btnP.setAttribute("aria-label", "Augmenter " + rAct.nom); // Libellé accessible //

							var appliquerNombre = function (valBrute) { // Borne et enregistre la valeur numérique //
								var bornee = Math.max(minV, Math.min(maxV, valBrute)); // Applique min et max //
								bornee = Math.round(bornee * 10000) / 10000; // Évite les erreurs d'arrondi flottant //
								rAct.valeur = estPourcent ? Math.round((bornee / 100) * 10000) / 10000 : bornee; // Stocke en fraction si % //
								inpN.value = String(bornee); // Met à jour le champ //
								rafraichirEtatModif(function () { inpN.value = String(valeurAffichee()); }); // Met à jour le marquage //
								majTableauxDirect(); // Recalcule les tableaux XP / Vie en direct //
								majBarreBas(); // Met à jour la barre du bas //
							}; // Fin de appliquerNombre //

							btnM.addEventListener("click", function () { // Diminue d'un pas //
								appliquerNombre(valeurAffichee() - pas); // Applique la valeur diminuée //
							}); // Fin de l'écouteur − //
							btnP.addEventListener("click", function () { // Augmente d'un pas //
								appliquerNombre(valeurAffichee() + pas); // Applique la valeur augmentée //
							}); // Fin de l'écouteur + //
							inpN.addEventListener("input", function () { // Saisie directe //
								var num = Number(inpN.value); // Convertit en nombre //
								if (inpN.value !== "" && !isNaN(num)) { // Vérifie que c'est un nombre //
									var bornee = Math.max(minV, Math.min(maxV, num)); // Borne à min/max //
									rAct.valeur = estPourcent ? Math.round((bornee / 100) * 10000) / 10000 : Math.round(bornee * 10000) / 10000; // Enregistre //
									rafraichirEtatModif(function () { inpN.value = String(valeurAffichee()); }); // Met à jour le marquage //
									majTableauxDirect(); // Recalcule les tableaux en direct //
									majBarreBas(); // Met à jour la barre du bas //
								} // Fin du test //
							}); // Fin de la saisie //
							inpN.addEventListener("blur", function () { // Recadre visuellement si hors bornes à la sortie //
								appliquerNombre(isNaN(Number(inpN.value)) || inpN.value === "" ? valeurAffichee() : Number(inpN.value)); // Borne à la sortie //
							}); // Fin du blur //

							stepper.appendChild(btnM); // Ajoute − //
							stepper.appendChild(inpN); // Ajoute la saisie //
							stepper.appendChild(btnP); // Ajoute + //
							ctrl.appendChild(stepper); // Ajoute le stepper //
							var uniteAffichee = estPourcent ? "%" : rAct.unite; // Affiche % pour la part perdue en défaite //
							if (uniteAffichee) { // Affiche l'unité si présente //
								ctrl.appendChild(creerEl("span", "at-rg-unite", uniteAffichee)); // Unité //
							} // Fin de l'unité //
							haut.appendChild(ctrl); // Ajoute le contrôle //
							ligne.appendChild(haut); // Ajoute la ligne haute //
							if (estModifie()) { rafraichirEtatModif(function () { inpN.value = String(valeurAffichee()); }); } // Affiche le marquage initial //
						} else if (rAct.type === "texte") { // Contrôle texte modifiable (ex. Maîtrise des armes) //
							var idT = "at-rg-" + rAct.cle; // Identifiant unique //
							var lblT = creerEl("label", "at-label", rAct.nom); // Libellé //
							lblT.setAttribute("for", idT); // Lie au champ //
							ligne.appendChild(lblT); // Ajoute le libellé //
							if (rAct.aide) { // Aide en une phrase //
								ligne.appendChild(creerEl("div", "at-doux", rAct.aide)); // Affiche l'aide //
							} // Fin de l'aide //
							var inpT = creerEl("input", "at-champ"); // Champ texte //
							inpT.id = idT; // Assigne l'identifiant //
							inpT.type = "text"; // Type texte //
							inpT.value = rAct.valeur || ""; // Valeur actuelle //
							inpT.setAttribute("data-regle-cle", rAct.cle); // Attribut pour le ciblage //
							inpT.addEventListener("input", function () { // Enregistre pendant la frappe //
								rAct.valeur = inpT.value; // Met à jour la valeur //
								rafraichirEtatModif(function () { inpT.value = rAct.valeur || ""; }); // Met à jour le marquage //
								majBarreBas(); // Met à jour la barre du bas //
							}); // Fin de l'écouteur //
							ligne.appendChild(inpT); // Ajoute le champ //
							if (estModifie()) { rafraichirEtatModif(function () { inpT.value = rAct.valeur || ""; }); } // Marquage initial //
						} else if (rAct.type === "tableau") { // Tableau attaquant × cible cliquable (×2, ×1, ×0,5) //
							ligne.appendChild(creerEl("div", "at-label", rAct.nom)); // Titre du tableau //
							if (rAct.aide) { // Aide en une phrase //
								ligne.appendChild(creerEl("div", "at-doux", rAct.aide)); // Affiche l'aide //
							} // Fin de l'aide //
							var elemsTab = ["Feu", "Eau", "Plante", "Terre", "Foudre", "Lumière", "Ombre"]; // Les 7 éléments //
							var wrapTab = creerEl("div", "at-rg-table-wrap"); // Conteneur défilable //
							var tblEl = creerEl("table", "at-rg-table"); // Tableau //
							var theadEl = creerEl("thead"); // En-tête //
							var trHead = creerEl("tr"); // Ligne d'en-tête //
							trHead.appendChild(creerEl("th", "", "Att \\ Cible")); // Coin haut-gauche //
							for (var ic = 0; ic < elemsTab.length; ic++) { // Colonnes des cibles //
								var thC = creerEl("th", ""); // Cellule d'en-tête //
								thC.appendChild(creerPastille(elemsTab[ic])); // Pastille de couleur //
								thC.appendChild(document.createTextNode(elemsTab[ic])); // Nom de l'élément //
								trHead.appendChild(thC); // Ajoute la colonne //
							} // Fin de l'en-tête //
							theadEl.appendChild(trHead); // Ajoute la ligne //
							tblEl.appendChild(theadEl); // Ajoute l'en-tête //

							var tbodyEl = creerEl("tbody"); // Corps du tableau //
							var majTableauCellules = null; // Référence pour rafraîchir les boutons après remise //
							var construireCellulesTableau = function () { // Construit ou reconstruit les lignes du tableau //
								var lignesT = []; // Lignes à insérer //
								for (var ia = 0; ia < elemsTab.length; ia++) { // Parcourt chaque attaquant //
									var attNom = elemsTab[ia]; // Nom de l'attaquant //
									var trA = creerEl("tr"); // Ligne de l'attaquant //
									var tdNom = creerEl("td", ""); // Première cellule //
									tdNom.appendChild(creerPastille(attNom)); // Pastille //
									tdNom.appendChild(document.createTextNode(attNom)); // Nom //
									trA.appendChild(tdNom); // Ajoute la cellule //
									for (var jc = 0; jc < elemsTab.length; jc++) { // Parcourt chaque cible //
										(function (aN, cN) { // Capture attaquant et cible //
											var valC = (rAct.valeur && rAct.valeur[aN] && rAct.valeur[aN][cN] !== undefined) ? Number(rAct.valeur[aN][cN]) : 1; // Multiplicateur //
											var clsC = valC > 1 ? "at-rg-fort" : (valC < 1 ? "at-rg-faible" : "at-rg-neutre"); // Classe de couleur //
											var txtC = valC > 1 ? "×2" : (valC < 1 ? "×0,5" : "×1"); // Texte lisible //
											var tdC = creerEl("td", ""); // Cellule //
											var btnC = creerEl("button", "at-rg-cell-btn " + clsC, txtC); // Bouton cliquable //
											btnC.type = "button"; // Type bouton //
											btnC.setAttribute("aria-label", aN + " contre " + cN + " : " + txtC); // Libellé accessible //
											btnC.addEventListener("click", function () { // Fait tourner entre ×2, ×1 et ×0,5 //
												var cur = (rAct.valeur && rAct.valeur[aN] && rAct.valeur[aN][cN] !== undefined) ? Number(rAct.valeur[aN][cN]) : 1; // Valeur actuelle //
												var suiv = cur > 1 ? 1 : (cur === 1 ? 0.5 : 2); // Cycle ×2 → ×1 → ×0,5 → ×2 //
												if (!rAct.valeur[aN]) { rAct.valeur[aN] = {}; } // Initialise la ligne si besoin //
												rAct.valeur[aN][cN] = suiv; // Enregistre la nouvelle valeur //
												construireCellulesTableau(); // Met à jour les cases //
												rafraichirEtatModif(majTableauCellules); // Met à jour le marquage //
												majBarreBas(); // Met à jour la barre du bas //
											}); // Fin du clic //
											tdC.appendChild(btnC); // Ajoute le bouton //
											trA.appendChild(tdC); // Ajoute la cellule //
										})(attNom, elemsTab[jc]); // Passe attaquant et cible //
									} // Fin des cibles //
									lignesT.push(trA); // Ajoute la ligne //
								} // Fin des attaquants //
								tbodyEl.replaceChildren.apply(tbodyEl, lignesT); // Insère les lignes //
							}; // Fin de construireCellulesTableau //
							majTableauCellules = construireCellulesTableau; // Lie la fonction de rafraîchissement //
							construireCellulesTableau(); // Remplit le tableau initial //
							tblEl.appendChild(tbodyEl); // Ajoute le corps //
							wrapTab.appendChild(tblEl); // Enveloppe //
							ligne.appendChild(wrapTab); // Ajoute au bloc //
							if (estModifie()) { rafraichirEtatModif(majTableauCellules); } // Marquage initial //
						} // Fin des types de règles //

						ligne.appendChild(zoneModifR); // Insère la zone de modification //
						listeRegles.appendChild(ligne); // Ajoute la règle à la liste //
					})(sujetActif.regles[irg]); // Passe la règle courante //
				} // Fin de la boucle sur les règles //
				fiche.appendChild(listeRegles); // Ajoute la liste des règles //
			} // Fin de l'aiguillage races / standard //

			majTableauxDirect(); // Remplit les tableaux recalculés en direct pour XP et Vie //
			if (zoneTableauxDirect.childNodes.length > 0) { // Ajoute la zone si elle contient des tableaux //
				fiche.appendChild(zoneTableauxDirect); // Insère dans la fiche //
			} // Fin du test tableaux //

			fiche.appendChild(creerBlocRemarque("regle", sujetActif.cle)); // Bouton 💬 Remarque par sujet //

			corps.appendChild(menuEl); // Ajoute le menu de gauche //
			corps.appendChild(fiche); // Ajoute la fiche de droite //
			zoneContenu.replaceChildren(corps); // Affiche la vue Règles //
		} // Fin de dessinerRegles //

		// Aiguille le dessin central vers Les cartes, L'arène, Objets ou Règles //
		function dessinerContenu() { // Appelle la fonction de rendu correspondant à ui.vue //
			if (ui.vue === "arene") { // Cas du sous-onglet L'arène //
				dessinerArene(); // Dessine l'arène et la fiche //
			} else if (ui.vue === "objets" && aObjets) { // Cas du sous-onglet Objets //
				dessinerObjets(); // Dessine la grille d'objets //
			} else if (ui.vue === "regles" && aRegles) { // Cas du sous-onglet Règles //
				dessinerRegles(); // Dessine les règles du jeu //
			} else { // Par défaut sous-onglet Les cartes //
				dessinerCartes(); // Dessine la grille de cartes //
			} // Fin du choix de vue //
		} // Fin de dessinerContenu //

		// Redessine l'ensemble de l'Atelier (après Annuler, Tout annuler, Envoi ou montrerEnAttente) //
		function toutRedessiner() { // Rafraîchit onglets, outils, contenu et barre du bas //
			var liste = personnagesFiltres(); // Vérifie que le personnage sélectionné existe encore //
			if (liste.length > 0 && !trouverParCle(liste, ui.persoCle)) { // Si le personnage a été supprimé par Annuler //
				ui.persoCle = liste[0].cle; // Revient sur le premier personnage disponible //
			} else if (liste.length === 0) { // Si la liste est vide //
				ui.persoCle = null; // Aucun personnage sélectionné //
			} // Fin de la vérification //
			if (aObjets && ui.objetCle && !trouverParCle(etat.objets, ui.objetCle)) { // Vérifie si l'objet ou la proposition existe encore //
				var sugExist = trouverSuggestion("objet", ui.objetCle); // Cherche si c'est un nouvel objet proposé //
				if (!sugExist || sugExist.type !== "nouveau") { // Désélectionne seulement si introuvable //
					ui.objetCle = null; // Désélectionne l'objet //
				} // Fin du test suggestion //
			} // Fin de la vérification objet //
			majOnglets(); // Met à jour les sous-onglets //
			majOutils(false); // Met à jour les compteurs //
			dessinerContenu(); // Redessine la vue centrale //
			majBarreBas(); // Met à jour la barre du bas //
		} // Fin de toutRedessiner //

		majOnglets(); // Monte les sous-onglets initiaux //
		majOutils(true); // Monte la barre d'outils initiale //
		dessinerContenu(); // Monte la vue centrale initiale //
		majBarreBas(); // Monte la barre du bas initiale //

		// Retourne l'interface de pilotage externe pour la page hôte //
		return { // Objet retourné par monterAtelier //
			montrerEnAttente: function (ops) { // Applique les changements déjà envoyés sans les compter comme nouveaux //
				var brouillonActuel = calculerChangements(base, etat).map(function (c) { return c.op; }); // Sauve les changements en cours //
				opsEnAttente = copierProfond(Array.isArray(ops) ? ops : []); // Remplace la liste des opérations en attente //
				base = copierProfond(source); // Repart des données brutes d'origine //
				appliquerOps(base, opsEnAttente); // Applique les changements en attente par-dessus //
				etat = copierProfond(base); // Prépare le nouvel état modifiable //
				appliquerOps(etat, brouillonActuel); // Réapplique les changements pas encore envoyés //
				toutRedessiner(); // Met à jour toute l'interface //
			} // Fin de montrerEnAttente //
		}; // Fin de l'objet retourné //
	}; // Fin de window.monterAtelier //
})(); // Fin de la fonction anonyme //
