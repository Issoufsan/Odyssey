/* Module « Carte » du chapitre 1 pour la partie Histoire du site Odyssey. */
(function () { // Fonction anonyme pour isoler les variables du module.
	"use strict"; // Mode strict pour éviter les erreurs silencieuses.

	const CLE_BROUILLON = "odyssey-carte-brouillon"; // Clé de sauvegarde locale dans localStorage.
	const CHAMPS_TEXTE = ["nom", "surnom", "region", "type", "lieu_parent", "etat_jeu", "role", "details", "remarque", "icone", "ambiance"]; // Champs texte comparés d'un lieu.
	const ETATS_JEU = [ // États possibles d'un lieu dans l'avancement du projet.
		["fait", "Fait (dans le jeu)"], // Existe déjà dans le jeu.
		["prevu", "Prévu (bible / à faire)"], // Prévu dans la bible ou à venir.
		["secret", "Secret (caché)"] // Lieu secret, coffre ou cachette.
	]; // Fin ETATS_JEU.
	const TYPES_VISIBLES_DEFAUT = { // Visibilité par défaut de chaque catégorie sur la carte parchemin du joueur.
		ville: true, capitale: true, village: true, foret: true, montagne: true, // Lieux majeurs et naturels nommés visibles.
		riviere: true, route: true, pont: true, camp: true, donjon: true, marais: true, // Axes, camps, donjons et marais visibles.
		lieu_dit: false, interieur: false, secret: false, source: false, champs: false, inconnu: false // Petits lieux, intérieurs et secrets masqués par défaut.
	}; // Fin TYPES_VISIBLES_DEFAUT.
	const CHAMPS_LISTE = ["quartiers", "pnj", "evenements", "missions", "a_faire"]; // Champs tableaux comparés d'un lieu.
	const REGION_VIDE = "__sans_region__"; // Identifiant interne pour les lieux sans région.
	const VUE_COMPLETE = "__carte_complete__"; // Identifiant interne pour la vue toute la carte.
	const ID_CONTOUR = "__contour_monde__"; // Identifiant interne pour le contour du monde (côtes/mer).
	const NOUVELLE_REGION_OPT = "__nouvelle_region__"; // Option de liste déroulante pour créer une nouvelle région.
	const COULEURS_REGIONS = ["#d9a441", "#4a90e2", "#7ab858", "#c95b48", "#a66bbe", "#e08b4f", "#38b2ac", "#d46a92"]; // 8 teintes proposées pour les frontières de régions.
	const CONTOUR_DEFAUT = [ // Contour par défaut du continent si absent de carte.json.
		{ x: 3, y: 24 }, { x: 18, y: 5 }, { x: 52, y: 3 }, { x: 95, y: 4 },
		{ x: 98, y: 52 }, { x: 88, y: 80 }, { x: 54, y: 97 }, { x: 15, y: 96 }, { x: 2, y: 78 }
	]; // Fin contour par défaut.
	const SUGGESTIONS_REGIONS_BIBLE = ["Marais", "Montagnes", "Côte", "Terres en ruine"]; // Prochaines régions de la bible proposées en liste de noms.
	const ANCIENS_TYPES_REGION = { // Correspondance des anciens types stockés dans region vers type de lieu.
		"vallée": "village", "vallee": "village", "forêt": "foret", "foret": "foret",
		"marais": "marais", "souterrain": "donjon", "route": "route", "rivière": "riviere",
		"riviere": "riviere", "cité": "ville", "cite": "ville", "collines": "montagne", "montagne": "montagne"
	}; // Fin correspondance anciens types.
	const PCT_PAR_JOUR = 10; // Échelle par défaut : 10 % de la carte vaut 1 jour de marche.
	const MONDE_L = 1400; // Largeur du monde virtuel en pixels (sans zoom).
	const MONDE_H = 950; // Hauteur du monde virtuel en pixels (sans zoom).
	const RAYON_AIMANT_PX = 12; // Distance maximale d'aimantation en pixels de carte pour relier deux rivières.
	const PAS_CLAVIER = 48; // Déplacement de la caméra par appui sur une flèche.
	const ZOOM_MIN = 0.35; // Zoom minimal (vue d'ensemble très large).
	const ZOOM_MIN_ABSOLU = 0.02; // Plancher absolu permettant le cadrage complet même sur un monde très étendu.
	const ZOOM_MAX = 2.6; // Zoom maximal (vue rapprochée).
	const ZOOM_PAS = 1.2; // Facteur de zoom par clic sur + ou −.
	const ZOOM_SEUIL_NIVEAU_2 = 0.45; // Seuil de zoom pour afficher capitales et villes (niveau 2).
	const ZOOM_SEUIL_NIVEAU_3 = 0.75; // Seuil de zoom pour afficher villages, camps, ponts et forts (niveau 3).
	const ZOOM_SEUIL_NIVEAU_4 = 1.1; // Seuil de zoom pour afficher les petits lieux (niveau 4).
	const ZOOM_SEUIL_REGION_DEBUT = 1.0; // Zoom à partir duquel les noms de région commencent à s'estomper.
	const ZOOM_SEUIL_REGION_FIN = 1.2; // Zoom au-delà duquel les noms de région disparaissent (fondu).
	const CONTRE_ECHELLE_MAX = 2.5; // Plafond de contre-échelle en dézoom pour éviter le chevauchement des cases.
	const TAILLE_ECRAN_ZOOM_MAX = 1.5; // Taille maximale à l'écran en très gros zoom (~1,5 fois la taille à 100 %).
	const MARGE_MER_SVG = 12000; // Grande marge en pixels monde autour du SVG parchemin pour couvrir tout l'écran en mer.

	function calculerContreEchelle(zoom) { // Garde noms et icônes lisibles en dézoom et raisonnables (<= 1,5x) en gros zoom.
		if (!zoom || zoom <= 0) return 1; // Taille normale de repli si le zoom est absent.
		if (zoom > 1) return Math.min(TAILLE_ECRAN_ZOOM_MAX, Math.pow(zoom, 0.44)) / zoom; // Plafonne l'agrandissement écran à environ 1,5x.
		return Math.min(CONTRE_ECHELLE_MAX, 1 / zoom); // Agrandit les repères visibles en dézoom sans dépasser le plafond.
	} // Fin calculerContreEchelle.
	const PALETTE = { // Couleurs reprises de jeu/interface/fenetre_carte.gd.
		parcheminCentre: "#e8d5a8", // Crème au centre du parchemin.
		parcheminBord: "#b8965c", // Bord plus sombre du parchemin.
		encre: "#4a3520", // Encre brune des traits et noms.
		riviere: "#5b8fb9", // Bleu des rivières et sources.
		arbres: "#4a7a3a", // Vert des forêts.
		toits: "#a8452e", // Rouge-tuile des toits et pastilles.
		ble: "#d9b04a", // Doré des champs de blé.
		mur: "#c7b58f", // Mur chaud des maisons (parchemin assombri).
		route: "#6b5035", // Brun des routes.
		pierre: "#9c8565", // Pierre des montagnes et donjons.
		types: { // Table unique des couleurs sombres par type de lieu (éditeur et parchemin).
			capitale: "#5c1926", // Bordeaux royal sombre pour les capitales.
			ville: "#7a2b22", // Rouge brique sombre pour les villes et cités.
			village: "#6e4427", // Terre cuite sombre pour les villages.
			foret: "#1e4628", // Vert forêt profond pour les forêts.
			montagne: "#464b54", // Gris ardoise sombre pour les montagnes et collines.
			riviere: "#1b4466", // Bleu rivière profond pour les rivières.
			source: "#165359", // Bleu-sarcelle sombre pour les sources.
			route: "#543c24", // Brun cuir sombre pour les routes.
			pont: "#634a36", // Pierre chaude sombre pour les ponts et relais.
			camp: "#734218", // Ocre brûlé sombre pour les camps.
			champs: "#665619", // Or vieilli sombre pour les champs et moulins.
			marais: "#2f4528", // Vert mousse sombre pour les marais.
			donjon: "#33293d", // Violet-pierre sombre pour les donjons, mines et cryptes.
			secret: "#52234b", // Prune sombre pour les lieux secrets.
			interieur: "#3b3532", // Charbon chaud sombre pour les intérieurs.
			lieu_dit: "#4a3b2c", // Sépia sombre pour les lieux-dits.
			inconnu: "#3a332c" // Brun neutre sombre pour les autres lieux.
		} // Fin table des couleurs par type.
	}; // Fin palette.
	const COULEURS_TYPES_DEFAUT = PALETTE.types; // Alias vers la table unique des couleurs par type.

	function estCouleurHex(val) { // Vérifie qu'une chaîne est une couleur hexadécimale #rrggbb valide.
		return typeof val === "string" && /^#[0-9a-fA-F]{6}$/.test(val.trim()); // Format #rrggbb strict.
	} // Fin estCouleurHex.

	function normaliserCouleursTypes(brut) { // Garantit une table complète de couleurs valides par type de lieu.
		const res = Object.assign({}, COULEURS_TYPES_DEFAUT); // Part des couleurs sombres d'origine.
		if (brut && typeof brut === "object") { // Fusionne les couleurs personnalisées si présentes.
			Object.keys(COULEURS_TYPES_DEFAUT).forEach(function (k) { // Parcourt uniquement les types connus.
				if (estCouleurHex(brut[k])) res[k] = brut[k].trim().toLowerCase(); // Applique la couleur valide.
			}); // Fin boucle types.
		} // Fin test objet.
		return res; // Retourne la table normalisée.
	} // Fin normaliserCouleursTypes.

	function couleurTypeLieu(etatCourant, type) { // Renvoie la couleur active d'un type de lieu.
		const cle = Object.prototype.hasOwnProperty.call(COULEURS_TYPES_DEFAUT, type) ? type : "inconnu"; // Repli sur inconnu.
		const table = etatCourant && etatCourant.couleurs_types ? etatCourant.couleurs_types : COULEURS_TYPES_DEFAUT; // Table active ou défaut.
		return estCouleurHex(table[cle]) ? table[cle] : COULEURS_TYPES_DEFAUT[cle]; // Couleur garantie.
	} // Fin couleurTypeLieu.

	function decomposerHex(hex) { // Extrait les composantes rouge, vert, bleu (0-255) d'une couleur #rrggbb.
		const propre = estCouleurHex(hex) ? hex.trim() : "#3a332c"; // Sécurité sur le format.
		return { // Composantes RVB.
			r: parseInt(propre.slice(1, 3), 16), // Canal rouge.
			g: parseInt(propre.slice(3, 5), 16), // Canal vert.
			b: parseInt(propre.slice(5, 7), 16) // Canal bleu.
		}; // Fin composantes.
	} // Fin decomposerHex.

	function assombrirCouleur(hex, facteur) { // Assombrit une couleur pour obtenir une bordure plus marquée que le remplissage.
		const c = decomposerHex(hex); // Lit les composantes RVB.
		const coef = 1 - (typeof facteur === "number" ? facteur : 0.38); // Coefficient d'assombrissement.
		const hex2 = function (n) { return Math.max(0, Math.min(255, Math.round(n * coef))).toString(16).padStart(2, "0"); }; // Formate un octet en hex.
		return "#" + hex2(c.r) + hex2(c.g) + hex2(c.b); // Retourne la couleur assombrie.
	} // Fin assombrirCouleur.

	function styleCaseTypeLieu(etatCourant, type) { // Génère la variable CSS de bordure pour une case de lieu (fond et texte inchangés).
		const bord = couleurTypeLieu(etatCourant, type); // Couleur sombre propre au type appliquée uniquement à la bordure.
		return "--hc-type-bord:" + bord + ";"; // Variable CSS en ligne pour la bordure seule.
	} // Fin styleCaseTypeLieu.
	const TYPES_LIEUX = [ // Types sélectionnables dans la fiche (taille automatique d'après le type).
		["", "Auto (d'après nom/région)"],
		["village", "Village"],
		["ville", "Ville / Cité"],
		["capitale", "Capitale"],
		["foret", "Forêt"],
		["riviere", "Rivière"],
		["montagne", "Montagne / Collines"],
		["pont", "Pont / Relais"],
		["camp", "Camp"],
		["source", "Source"],
		["champs", "Champs / Moulin"],
		["lieu_dit", "Lieu-dit / petit lieu"],
		["interieur", "Intérieur"],
		["marais", "Marais"],
		["donjon", "Donjon / Mine / Crypte"],
		["route", "Route"],
		["secret", "Lieu secret"],
		["inconnu", "Autre (pastille simple)"]
	]; // Fin TYPES_LIEUX.
	const NIVEAUX_LIEUX = [ // Choix de niveau d'affichage GTA dans la fiche du lieu.
		["", "Automatique (d'après le type)"],
		["2", "Ville (niveau 2)"],
		["3", "Village (niveau 3)"],
		["4", "Petit lieu (niveau 4)"]
	]; // Fin NIVEAUX_LIEUX.
	const COULEUR_EAU_DEFAUT = "#4a90e2"; // Bleu d'eau par défaut pour les lacs et mers.
	const LARGEUR_RIVIERE_MIN = 4; // Épaisseur minimale en pixels monde pour garder la rivière visible.
	const LARGEUR_RIVIERE_MAX = 60; // Épaisseur maximale en pixels monde pour un très grand fleuve.
	const LARGEURS_RIVIERES = [ // Largeurs sélectionnables pour les rivières (éditeur et parchemin).
		{ id: "fine", nom: "Fine", editeur: 7, parchemin: 8 }, // Rivière fine (rétrocompatible par défaut).
		{ id: "moyenne", nom: "Moyenne", editeur: 13, parchemin: 14 }, // Rivière moyenne.
		{ id: "large", nom: "Large", editeur: 20, parchemin: 22 }, // Grande rivière large.
		{ id: "fleuve", nom: "Fleuve", editeur: 30, parchemin: 34 } // Fleuve épais aux bords arrondis.
	]; // Fin LARGEURS_RIVIERES.

	function normaliserLargeurRiviere(val) { // Garantit une largeur de rivière valide (palier ou nombre borné, fine par défaut).
		if (typeof val === "number" && !isNaN(val)) { // Cas d'une largeur continue en pixels monde.
			return Math.max(LARGEUR_RIVIERE_MIN, Math.min(LARGEUR_RIVIERE_MAX, arrondir1(val))); // Borne et arrondit à 0.1 px.
		} // Fin cas numérique.
		const propre = String(val || "").trim().toLowerCase(); // Nettoie la valeur reçue.
		const trouve = LARGEURS_RIVIERES.find(function (l) { return l.id === propre; }); // Cherche dans les 4 paliers.
		if (trouve) return trouve.id; // Retourne le palier reconnu.
		const num = Number(propre); // Tente une conversion numérique si chaîne de nombre.
		if (propre !== "" && !isNaN(num)) { // Si chaîne numérique valide.
			return Math.max(LARGEUR_RIVIERE_MIN, Math.min(LARGEUR_RIVIERE_MAX, arrondir1(num))); // Borne et arrondit.
		} // Fin cas chaîne numérique.
		return "fine"; // Rétrocompatible : fine si absente ou inconnue.
	} // Fin normaliserLargeurRiviere.

	function epaisseurRiviere(trait, pourParchemin) { // Renvoie l'épaisseur SVG d'une rivière selon sa largeur.
		const larg = normaliserLargeurRiviere(trait && trait.largeur); // Normalise la largeur du trait.
		if (typeof larg === "number") { // Cas d'une largeur continue issue de la poignée.
			return pourParchemin ? arrondir1(larg * 1.1) : larg; // Garde un léger renfort sur le parchemin.
		} // Fin cas continu.
		const info = LARGEURS_RIVIERES.find(function (l) { return l.id === larg; }) || LARGEURS_RIVIERES[0]; // Trouve la définition du palier.
		return pourParchemin ? info.parchemin : info.editeur; // Retourne l'épaisseur adaptée à la vue.
	} // Fin epaisseurRiviere.

	function libelleLargeurRiviere(val) { // Formate la largeur d'une rivière pour l'affichage texte.
		const larg = normaliserLargeurRiviere(val); // Normalise la largeur.
		return typeof larg === "number" ? (larg + " px") : larg; // Affiche en px si continue, sinon le nom du palier.
	} // Fin libelleLargeurRiviere.

	function largeurRivierePlusLarge(l1, l2) { // Union de rivières : conserve la plus large des deux (ou celle de la plus ancienne à largeur égale).
		const ep1 = epaisseurRiviere({ largeur: l1 }, false); // Épaisseur de la première rivière.
		const ep2 = epaisseurRiviere({ largeur: l2 }, false); // Épaisseur de la seconde rivière.
		return ep2 > ep1 ? normaliserLargeurRiviere(l2) : normaliserLargeurRiviere(l1); // Garde la plus large, ou l1 (la plus ancienne) si égales.
	} // Fin largeurRivierePlusLarge.
	const IMPORTANCES_ROUTES = [ // Paliers d'importance d'une route (visibilité au zoom et allure).
		{ id: "grande", nom: "Grande route", debut: 0.45, fin: 0.6, bord: 5.4, coeur: 3.5, editeur: 6.5 }, // Axe majeur (au moins 5 px à l'écran de près).
		{ id: "chemin", nom: "Chemin", debut: 0.75, fin: 0.9, bord: 3.9, coeur: 2.35, editeur: 5.0 }, // Chemin ordinaire (valeur par défaut).
		{ id: "sentier", nom: "Sentier", debut: 1.1, fin: 1.25, bord: 2.6, coeur: 1.45, editeur: 3.6 } // Petit sentier en tirets irréguliers au zoom proche.
	]; // Fin IMPORTANCES_ROUTES.
	const TIRETS_SENTIER = "5.5 4.2 2.6 4.8 6.8 3.8"; // Motif de petits tirets irréguliers pour les sentiers.
	const ZOOM_RELIEF_DEBUT = 0.52; // Zoom à partir duquel le relief commence son fondu.
	const ZOOM_RELIEF_FIN = 0.78; // Zoom auquel le relief atteint sa pleine visibilité.
	const DISTANCE_PROLONGEMENT_MER_PX = 78; // Distance maximale en pixels monde pour prolonger l'embouchure d'une rivière jusqu'à la côte.

	function normaliserImportanceRoute(val) { // Garantit une importance de route valide ("grande", "chemin" ou "sentier").
		const propre = String(val || "").trim().toLowerCase(); // Nettoie la valeur reçue.
		if (propre === "grande" || propre === "sentier") return propre; // Garde grande ou sentier si reconnu.
		return "chemin"; // Toute valeur absente ou inconnue devient "chemin".
	} // Fin normaliserImportanceRoute.

	function infoImportanceRoute(val) { // Renvoie la fiche de réglages d'une importance de route.
		const id = normaliserImportanceRoute(val); // Normalise l'identifiant d'importance.
		return IMPORTANCES_ROUTES.find(function (r) { return r.id === id; }) || IMPORTANCES_ROUTES[1]; // Retourne l'entrée ou chemin.
	} // Fin infoImportanceRoute.

	function facteurLargeurRoute(zoom) { // Fait suivre aux routes la même règle d'échelle raisonnable (<= 1,5x) que les icônes et noms.
		const z = (typeof zoom === "number" && zoom > 0) ? zoom : 1; // Sécurise le niveau de zoom.
		if (z >= 1) return Math.min(TAILLE_ECRAN_ZOOM_MAX, Math.pow(z, 0.44)) / z; // Élargit doucement les chemins de près jusqu'à 1,5x.
		return Math.min(1.32, 1 / Math.max(0.35, z)); // En dézoom, garde un trait fin et lisible sans l'épaissir.
	} // Fin facteurLargeurRoute.

	function miseAEchelleTirets(motif, facteur) { // Adapte un motif stroke-dasharray au facteur de contre-échelle.
		if (!motif) return ""; // Renvoie vide s'il n'y a pas de pointillés.
		return String(motif).split(/\s+/).map(function (n) { // Parcourt chaque longueur du motif.
			return (Number(n) * facteur).toFixed(2); // Multiplie par le facteur de contre-échelle.
		}).join(" "); // Réassemble la chaîne SVG.
	} // Fin miseAEchelleTirets.

	function opaciteImportancePureRoute(trait, z) { // Calcule l'opacité d'une route d'après sa seule importance (sans regarder les lieux).
		const info = infoImportanceRoute(trait && trait.importance); // Plage de fondu de l'importance.
		if (z < 0.45 || z <= info.debut) return 0; // Invisible avant le seuil de début de son importance.
		if (z >= info.fin) return 1; // Pleinement visible après la fin du fondu.
		return (z - info.debut) / (info.fin - info.debut); // Fondu linéaire progressif entre début et fin.
	} // Fin opaciteImportancePureRoute.

	function estLieuCacheAuJoueur(lieu) { // Indique si un lieu est secret ou caché sur la carte du joueur.
		if (!lieu) return true; // Un lieu introuvable ne peut pas s'afficher au joueur.
		if (lieu.visible_joueur === false) return true; // Caché explicitement par la case visible_joueur.
		if (lieu.etat_jeu === "secret" || devinerTypeLieu(lieu) === "secret") return true; // Lieu secret toujours caché en mode jeu.
		return false; // Lieu autorisé au joueur.
	} // Fin estLieuCacheAuJoueur.

	function lieuAfficheIconeAuZoom(lieu, z, etatRef, pourParchemin) { // Indique si le lieu affiche réellement son repère à ce zoom.
		if (estLieuCacheAuJoueur(lieu)) return false; // Un lieu caché au joueur n'affiche pas d'icône.
		if (pourParchemin && etatRef && !estTypeVisibleModeJeu(etatRef, devinerTypeLieu(lieu))) return false; // Catégorie masquée sur le parchemin.
		return lieuEstVisibleDetail(lieu, z); // Vrai dès que le lieu a atteint son seuil de niveau.
	} // Fin lieuAfficheIconeAuZoom.

	function opaciteRoute(trait, zoom, contexte) { // Calcule l'opacité d'une route selon son importance et si elle finit dans le vide.
		if (!trait) return 0; // Aucune opacité si le trait n'existe pas.
		if (trait.genre === "riviere") return 1; // Les rivières restent visibles à tous les zooms.
		const z = typeof zoom === "number" && !isNaN(zoom) ? zoom : 0; // Niveau de zoom numérique sûr.
		let enModif = false; // Indique si le mode Modification est actif.
		let pourParchemin = false; // Indique si le calcul concerne le parchemin du joueur.
		let etatRef = null; // État courant éventuel contenant lieux et routes.
		let lieuA = null; // Premier lieu relié par la route.
		let lieuB = null; // Second lieu relié par la route.
		if (typeof contexte === "boolean") { // Permet de passer directement un booléen de modification.
			enModif = contexte; // Enregistre l'état de modification.
		} else if (contexte && typeof contexte === "object") { // Cas d'un état complet ou d'un objet d'options.
			if (Array.isArray(contexte.lieux)) { // L'appelant a passé directement l'objet etat.
				etatRef = contexte; // Utilise cet objet comme état de référence.
			} else { // L'appelant a passé un dictionnaire d'options.
				etatRef = contexte.etat || null; // Récupère l'état éventuel.
				enModif = Boolean(contexte.modeEdition || contexte.enModification); // Récupère le drapeau Modification.
				pourParchemin = Boolean(contexte.pourParchemin); // Récupère le drapeau parchemin.
				lieuA = contexte.lieuDe || null; // Récupère le lieu de départ pré-résolu éventuel.
				lieuB = contexte.lieuVers || null; // Récupère le lieu d'arrivée pré-résolu éventuel.
			} // Fin distinction état / options.
		} // Fin lecture contexte.
		const chercherLieu = function (id) { // Résout un lieu par identifiant via l'état ou l'index interne du trait.
			if (!id) return null; // Identifiant vide.
			if (etatRef) return trouverLieu(etatRef, id); // Cherche dans l'état fourni.
			return trait._lieuxMap ? (trait._lieuxMap[id] || null) : null; // Repli sur l'index attaché à la normalisation.
		}; // Fin chercherLieu.
		const modeTrait = trait.mode || "cases"; // Mode de liaison de la route ("cases" ou "libre").
		if (modeTrait === "cases" && (trait.de || trait.vers)) { // Si la route relie deux lieux identifiés.
			if (!lieuA && trait.de) lieuA = chercherLieu(trait.de); // Résout le lieu de départ.
			if (!lieuB && trait.vers) lieuB = chercherLieu(trait.vers); // Résout le lieu d'arrivée.
		} // Fin résolution des lieux.

		const opImp = opaciteImportancePureRoute(trait, z); // Opacité donnée par l'importance seule de la route.
		let opLecture = opImp; // Valeur de départ en mode lecture / jeu.

		if (modeTrait === "cases" && (trait.de || trait.vers)) { // Vérifie les extrémités d'une route entre lieux.
			if (!lieuA || !lieuB) { // Cas dégradé où un seul lieu a été trouvé.
				const seul = lieuA || lieuB; // Lieu unique disponible.
				if (!seul || estLieuCacheAuJoueur(seul) || !lieuAfficheIconeAuZoom(seul, z, etatRef, pourParchemin)) opLecture = 0; // Attend le lieu s'il est absent ou sous seuil.
			} else if (estLieuCacheAuJoueur(lieuA) || estLieuCacheAuJoueur(lieuB)) { // Un des deux lieux est caché au joueur.
				opLecture = 0; // Les lieux cachés au joueur et leurs sentiers restent cachés.
			} else if (opImp > 0) { // Les deux lieux sont autorisés et l'importance de la route est atteinte.
				const listeTraits = (etatRef && Array.isArray(etatRef.traits)) ? etatRef.traits : (Array.isArray(trait._traitsListe) ? trait._traitsListe : [trait]); // Toutes les routes connues du graphe.
				const aretes = []; // Routes actives du graphe au zoom z.
				for (let i = 0; i < listeTraits.length; i += 1) { // Collecte toutes les routes entre lieux autorisés au joueur.
					const r = listeTraits[i]; // Trait candidat.
					if (!r || r.genre === "riviere" || (r.mode || "cases") !== "cases") continue; // Garde uniquement les routes reliant deux lieux.
					const opR = (r === trait) ? opImp : opaciteImportancePureRoute(r, z); // Opacité d'importance pure de ce tronçon.
					if (opR <= 0) continue; // Ignore les routes pas encore apparues à ce zoom.
					const l1 = (r === trait && lieuA) ? lieuA : chercherLieu(r.de); // Premier lieu du tronçon.
					const l2 = (r === trait && lieuB) ? lieuB : chercherLieu(r.vers); // Second lieu du tronçon.
					if (!l1 || !l2 || estLieuCacheAuJoueur(l1) || estLieuCacheAuJoueur(l2)) continue; // Écarte tout sentier de lieu caché.
					aretes.push({ ref: r, id: r.id, de: l1.id, vers: l2.id, ic1: lieuAfficheIconeAuZoom(l1, z, etatRef, pourParchemin), ic2: lieuAfficheIconeAuZoom(l2, z, etatRef, pourParchemin), op: opR }); // Ajoute au sous-graphe actif.
				} // Fin collecte sous-graphe.
				let modifie = true; // Drapeau d'élagage itératif des routes finissant dans le vide.
				while (modifie) { // Tant qu'un cul-de-sac sans icône fait baisser l'opacité d'une route.
					modifie = false; // Réinitialise pour cette passe.
					for (let i = 0; i < aretes.length; i += 1) { // Vérifie chaque route active.
						const a = aretes[i]; // Route testée.
						if (a.op <= 0) continue; // Déjà éteinte.
						let plafond = a.op; // Opacité maximale permise sans finir dans le vide.
						if (!a.ic1) { // L'extrémité de départ est encore sous son seuil d'affichage.
							let maxAutre1 = 0; // Meilleure autre route repartant de ce point de passage.
							for (let j = 0; j < aretes.length; j += 1) { // Cherche une autre route affichée qui en repart.
								if (j !== i && aretes[j].op > maxAutre1 && (aretes[j].de === a.de || aretes[j].vers === a.de)) maxAutre1 = aretes[j].op; // Retient l'opacité de la suite.
							} // Fin recherche départ.
							if (maxAutre1 < plafond) plafond = maxAutre1; // Si rien n'en repart (0), la route attend ce lieu.
						} // Fin test départ sous seuil.
						if (!a.ic2 && plafond > 0) { // L'extrémité d'arrivée est encore sous son seuil d'affichage.
							let maxAutre2 = 0; // Meilleure autre route repartant de ce second point de passage.
							for (let j = 0; j < aretes.length; j += 1) { // Cherche une autre route affichée qui en repart.
								if (j !== i && aretes[j].op > maxAutre2 && (aretes[j].de === a.vers || aretes[j].vers === a.vers)) maxAutre2 = aretes[j].op; // Retient l'opacité de la suite.
							} // Fin recherche arrivée.
							if (maxAutre2 < plafond) plafond = maxAutre2; // Si rien n'en repart (0), la route attend ce lieu.
						} // Fin test arrivée sous seuil.
						if (plafond < a.op - 1e-6) { // L'opacité doit baisser (ou tomber à 0 si cul-de-sac).
							a.op = plafond; // Applique le plafond.
							modifie = true; // Relance une passe pour propager le long d'une chaîne en cul-de-sac.
						} // Fin mise à jour.
					} // Fin boucle arêtes.
				} // Fin élagage des culs-de-sac.
				const cible = aretes.find(function (a) { return a.ref === trait || (trait.id && a.id === trait.id); }); // Retrouve la route demandée.
				opLecture = cible ? cible.op : 0; // Récupère son opacité après vérification des points de passage.
			} // Fin résolution graphe.
		} // Fin test mode cases.

		opLecture = Math.max(0, Math.min(1, opLecture)); // Borne strictement entre 0 et 1.
		if (enModif) return Math.round(Math.max(0.5, opLecture) * 1000) / 1000; // En Modification : toujours bien visible (minimum 0,5) et cliquable.
		return Math.round(opLecture * 1000) / 1000; // Arrondit à 3 décimales propres en mode jeu / lecture.
	} // Fin opaciteRoute.

	function opaciteRelief(zoom) { // Calcule l'opacité en fondu du relief discret à partir du zoom 0,6.
		const z = typeof zoom === "number" && !isNaN(zoom) ? zoom : 0; // Niveau de zoom sûr.
		if (z <= ZOOM_RELIEF_DEBUT) return 0; // Aucun relief en vue très éloignée (zoom <= 0,6).
		if (z >= ZOOM_RELIEF_FIN) return 1; // Pleine visibilité discrète une fois le fondu terminé.
		return Math.round(((z - ZOOM_RELIEF_DEBUT) / (ZOOM_RELIEF_FIN - ZOOM_RELIEF_DEBUT)) * 1000) / 1000; // Fondu linéaire doux.
	} // Fin opaciteRelief.

	function hacherTexte(texte) { // Calcule une empreinte entière 32 bits fixe à partir d'un texte (FNV-1a).
		const ch = String(texte || ""); // Convertit l'entrée en chaîne sûre.
		let h = 2166136261; // Constante initiale FNV-1a.
		for (let i = 0; i < ch.length; i += 1) { // Parcourt chaque caractère.
			h ^= ch.charCodeAt(i); // Combine le code du caractère courant.
			h = Math.imul(h, 16777619); // Multiplie sur 32 bits de façon déterministe.
		} // Fin boucle caractères.
		return h >>> 0; // Renvoie un entier non signé fixe.
	} // Fin hacherTexte.

	function creerHasardFixe(graine) { // Fabrique un générateur pseudo-aléatoire reproductible (0 à 1) sans Math.random().
		let s = (graine >>> 0) || 1; // État interne initial non nul.
		return function () { // Renvoie la valeur déterministe suivante dans [0, 1[.
			s = (s + 0x6D2B79F5) >>> 0; // Avance le compteur Mulberry32.
			let t = Math.imul(s ^ (s >>> 15), 1 | s); // Premier brassage binaire.
			t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; // Second brassage binaire.
			return ((t ^ (t >>> 14)) >>> 0) / 4294967296; // Normalise sur [0, 1[.
		}; // Fin tirage fixe.
	} // Fin creerHasardFixe.

	function dimensionsIconeLocale(type) { // Renvoie les demi-dimensions exactes (avant échelle) de l'icône dessinée par svgIconeLieuParchemin.
		if (ICONES_LIEU[type]) return { gauche: 17, droite: 17, haut: 20, bas: 13 }; // Dessins choisis à la main : tous à peu près de la même taille.
		if (type === "capitale") return { gauche: 27.5, droite: 27.5, haut: 28.5, bas: 15.5 }; // Château fortifié et deux maisons latérales.
		if (type === "ville") return { gauche: 22.5, droite: 21.5, haut: 21.5, bas: 15.5 }; // Beffroi et quatre maisons autour.
		if (type === "village") return { gauche: 16.5, droite: 20.5, haut: 19.5, bas: 15.5 }; // Trois maisons groupées comme Valcreux.
		if (type === "foret") return { gauche: 18, droite: 20, haut: 18.5, bas: 15.5 }; // Bosquet de cinq arbres.
		if (type === "champs") return { gauche: 19.5, droite: 17.5, haut: 13, bas: 13 }; // Champ ovale et ailes du moulin.
		if (type === "riviere") return { gauche: 20, droite: 20, haut: 15, bas: 15 }; // Méandre d'eau encadré.
		if (type === "montagne") return { gauche: 16.5, droite: 18.5, haut: 15, bas: 12 }; // Trois pics rocheux.
		if (type === "pont") return { gauche: 15.5, droite: 15.5, haut: 9.5, bas: 11.5 }; // Arche de pierre sur l'eau.
		if (type === "camp") return { gauche: 14.5, droite: 16.5, haut: 9.5, bas: 13.5 }; // Deux tentes et feu de camp.
		if (type === "source") return { gauche: 13, droite: 13, haut: 14.5, bas: 11.5 }; // Bassin d'eau et vapeur.
		if (type === "marais") return { gauche: 15.5, droite: 12, haut: 9.5, bas: 9.5 }; // Flaque et roseaux.
		if (type === "donjon") return { gauche: 12, droite: 12, haut: 13.5, bas: 10 }; // Arche de pierre sombre.
		if (type === "route") return { gauche: 12.5, droite: 12.5, haut: 12, bas: 10.5 }; // Poteau indicateur.
		if (type === "secret") return { gauche: 11, droite: 11, haut: 11, bas: 11 }; // Étoile dorée.
		if (type === "interieur") return { gauche: 11.5, droite: 11.5, haut: 11.5, bas: 9.5 }; // Petite maison centrée.
		if (type === "lieu_dit") return { gauche: 7, droite: 7, haut: 7, bas: 7 }; // Petite pastille ronde.
		return { gauche: 8, droite: 8, haut: 8, bas: 8 }; // Pastille par défaut.
	} // Fin dimensionsIconeLocale.

	function boiteIconeLieu(lieu, zoom) { // Calcule l'encombrement réel en pixels monde de l'icône d'un lieu au zoom donné.
		const type = devinerTypeLieu(lieu); // Type réel du lieu.
		const niv = niveauLieu(lieu); // Niveau d'affichage du lieu.
		const infoT = tailleLieu(type); // Échelle de base du type.
		const echelleIcone = echelleLieu(lieu, (niv === 2 && infoT.echelle < 1.2) ? 1.2 : infoT.echelle); // Échelle effective de l'icône sur parchemin.
		const ce = calculerContreEchelle(typeof zoom === "number" ? zoom : 1); // Facteur de contre-échelle au zoom considéré.
		const dims = dimensionsIconeLocale(dessinLieu(lieu)); // Dimensions locales exactes du dessin SVG.
		const fac = echelleIcone * ce; // Facteur global vers les pixels monde.
		const rx = ((dims.gauche + dims.droite) * 0.5) * fac; // Demi-largeur moyenne pour le rognage elliptique.
		const ry = ((dims.haut + dims.bas) * 0.5) * fac; // Demi-hauteur moyenne pour le rognage elliptique.
		return { // Renvoie les demi-axes et les 4 bords exacts.
			echelleIcone: echelleIcone, // Échelle locale appliquée à l'icône.
			gauche: dims.gauche * fac, // Débord gauche en pixels monde.
			droite: dims.droite * fac, // Débord droit en pixels monde.
			haut: dims.haut * fac, // Débord haut en pixels monde.
			bas: dims.bas * fac, // Débord bas en pixels monde.
			rx: rx, // Demi-axe horizontal moyen en pixels monde.
			ry: ry // Demi-axe vertical moyen en pixels monde.
		}; // Fin objet boîte icône.
	} // Fin boiteIconeLieu.

	function filtrerPointsProches(pts, seuilPx) { // Écarte les points consécutifs trop serrés tout en préservant exactement les deux bouts.
		if (!Array.isArray(pts) || pts.length === 0) return []; // Liste vide si entrée invalide.
		if (pts.length === 1) return [[pts[0][0], pts[0][1]]]; // Copie simple si un seul point.
		const seuil = typeof seuilPx === "number" ? seuilPx : 2; // Distance minimale entre points gardés.
		const res = [[pts[0][0], pts[0][1]]]; // Garde toujours le premier point.
		for (let i = 1; i < pts.length - 1; i += 1) { // Parcourt les points intermédiaires.
			const prec = res[res.length - 1]; // Dernier point retenu.
			if (Math.hypot(pts[i][0] - prec[0], pts[i][1] - prec[1]) >= seuil) { // Garde s'il est assez espacé.
				res.push([pts[i][0], pts[i][1]]); // Ajoute le point intermédiaire.
			} // Fin test espacement.
		} // Fin boucle intermédiaires.
		const fin = pts[pts.length - 1]; // Dernier point exact du tracé.
		const avantFin = res[res.length - 1]; // Dernier point actuellement retenu.
		if (res.length > 1 && Math.hypot(fin[0] - avantFin[0], fin[1] - avantFin[1]) < seuil * 0.5) { // Évite un micro-segment final.
			res[res.length - 1] = [fin[0], fin[1]]; // Remplace l'avant-dernier trop proche par la vraie fin.
		} else if (fin[0] !== avantFin[0] || fin[1] !== avantFin[1]) { // Si la fin est distincte du dernier point.
			res.push([fin[0], fin[1]]); // Ajoute le point final exact.
		} // Fin ajout extrémité finale.
		return res; // Renvoie la suite nettoyée.
	} // Fin filtrerPointsProches.

	function catmullRomVersBezier(pts, ferme) { // Convertit une suite de points [x, y] en segments de Bézier cubiques lisses.
		const n = Array.isArray(pts) ? pts.length : 0; // Nombre de points fournis.
		if (ferme ? n < 3 : n < 2) return []; // Exige au moins 3 points si fermé, 2 si ouvert.
		const segments = []; // Liste des segments { p1, c1, c2, p2 }.
		const nbSeg = ferme ? n : (n - 1); // Nombre de segments à construire.
		for (let i = 0; i < nbSeg; i += 1) { // Construit chaque tronçon cubique.
			const p1 = pts[i]; // Début du segment.
			const p2 = pts[(i + 1) % n]; // Fin du segment.
			const p0 = ferme ? pts[(i - 1 + n) % n] : (i === 0 ? [2 * p1[0] - p2[0], 2 * p1[1] - p2[1]] : pts[i - 1]); // Point précédent ou extrapolé.
			const p3 = ferme ? pts[(i + 2) % n] : (i + 2 >= n ? [2 * p2[0] - p1[0], 2 * p2[1] - p1[1]] : pts[i + 2]); // Point suivant ou extrapolé.
			const segLen = Math.hypot(p2[0] - p1[0], p2[1] - p1[1]); // Longueur de la corde du segment.
			let t1x = (p2[0] - p0[0]) / 6; // Tangente de départ X (Catmull-Rom standard).
			let t1y = (p2[1] - p0[1]) / 6; // Tangente de départ Y.
			const len1 = Math.hypot(t1x, t1y); // Longueur de la première poignée.
			if (len1 > segLen * 0.42 && len1 > 0) { // Plafonne la poignée pour empêcher toute boucle parasite.
				const k1 = (segLen * 0.42) / len1; // Facteur de réduction centripète.
				t1x *= k1; // Réduit X1.
				t1y *= k1; // Réduit Y1.
			} // Fin plafonnement poignée 1.
			let t2x = (p3[0] - p1[0]) / 6; // Tangente d'arrivée X.
			let t2y = (p3[1] - p1[1]) / 6; // Tangente d'arrivée Y.
			const len2 = Math.hypot(t2x, t2y); // Longueur de la seconde poignée.
			if (len2 > segLen * 0.42 && len2 > 0) { // Plafonne la seconde poignée de la même façon.
				const k2 = (segLen * 0.42) / len2; // Facteur de réduction.
				t2x *= k2; // Réduit X2.
				t2y *= k2; // Réduit Y2.
			} // Fin plafonnement poignée 2.
			segments.push({ // Ajoute le segment cubique calculé.
				p1: [p1[0], p1[1]], // Point de départ.
				c1: [p1[0] + t1x, p1[1] + t1y], // Premier point de contrôle de Bézier.
				c2: [p2[0] - t2x, p2[1] - t2y], // Second point de contrôle de Bézier.
				p2: [p2[0], p2[1]] // Point d'arrivée.
			}); // Fin push segment.
		} // Fin boucle segments.
		return segments; // Renvoie la liste des segments de Bézier.
	} // Fin catmullRomVersBezier.

	function interpolePoint(a, b, t) { // Interpole linéairement entre deux points [x, y] au paramètre t.
		return [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t]; // Coordonnées interpolées.
	} // Fin interpolePoint.

	function evaluerBezier(seg, t) { // Calcule le point [x, y] d'un segment de Bézier cubique au paramètre t (0..1).
		const u = 1 - t; // Complément à 1.
		const b0 = u * u * u; // Poids de p1.
		const b1 = 3 * u * u * t; // Poids de c1.
		const b2 = 3 * u * t * t; // Poids de c2.
		const b3 = t * t * t; // Poids de p2.
		return [ // Point résultant.
			b0 * seg.p1[0] + b1 * seg.c1[0] + b2 * seg.c2[0] + b3 * seg.p2[0], // Coordonnée X.
			b0 * seg.p1[1] + b1 * seg.c1[1] + b2 * seg.c2[1] + b3 * seg.p2[1] // Coordonnée Y.
		]; // Fin point.
	} // Fin evaluerBezier.

	function couperBezierDebut(seg, t) { // Garde la sous-courbe de Bézier allant de t à 1 (algorithme de De Casteljau).
		const a = interpolePoint(seg.p1, seg.c1, t); // Niveau 1 gauche.
		const b = interpolePoint(seg.c1, seg.c2, t); // Niveau 1 milieu.
		const c = interpolePoint(seg.c2, seg.p2, t); // Niveau 1 droite.
		const d = interpolePoint(a, b, t); // Niveau 2 gauche.
		const e = interpolePoint(b, c, t); // Niveau 2 droite.
		const f = interpolePoint(d, e, t); // Point de coupure exact à t.
		return { p1: f, c1: e, c2: c, p2: [seg.p2[0], seg.p2[1]] }; // Sous-segment exact [t, 1].
	} // Fin couperBezierDebut.

	function couperBezierFin(seg, t) { // Garde la sous-courbe de Bézier allant de 0 à t (algorithme de De Casteljau).
		const a = interpolePoint(seg.p1, seg.c1, t); // Niveau 1 gauche.
		const b = interpolePoint(seg.c1, seg.c2, t); // Niveau 1 milieu.
		const c = interpolePoint(seg.c2, seg.p2, t); // Niveau 1 droite.
		const d = interpolePoint(a, b, t); // Niveau 2 gauche.
		const e = interpolePoint(b, c, t); // Niveau 2 droite.
		const f = interpolePoint(d, e, t); // Point de coupure exact à t.
		return { p1: [seg.p1[0], seg.p1[1]], c1: a, c2: d, p2: f }; // Sous-segment exact [0, t].
	} // Fin couperBezierFin.

	function pointHorsEllipse(pt, cx, cy, rx, ry) { // Indique si un point est sorti de l'ellipse de protection d'une icône.
		if (rx <= 0 || ry <= 0) return true; // Aucun rognage si les rayons sont nuls.
		const nx = (pt[0] - cx) / rx; // Écart horizontal normalisé.
		const ny = (pt[1] - cy) / ry; // Écart vertical normalisé.
		return (nx * nx + ny * ny) >= 1; // Vrai dès le bord ou l'extérieur de l'ellipse.
	} // Fin pointHorsEllipse.

	function rognerBezierAuxIcones(segments, cxA, cyA, rxA, ryA, cxB, cyB, rxB, ryB) { // Arrête les deux bouts d'une route pile au bord de ses icônes.
		if (!Array.isArray(segments) || segments.length === 0) return []; // Rien à rogner si vide.
		let liste = segments.slice(); // Copie superficielle de la liste de segments.
		if (rxA > 0 && ryA > 0) { // Rognage au départ autour de l'icône A.
			let coupeTrouvee = false; // Indique si la sortie de l'icône A a été trouvée.
			for (let i = 0; i < liste.length; i += 1) { // Parcourt depuis le départ.
				const seg = liste[i]; // Segment testé.
				let tPrec = 0; // Paramètre précédent encore dans l'icône.
				for (let k = 0; k <= 16; k += 1) { // Échantillonne le segment en 16 pas.
					const t = k / 16; // Paramètre courant.
					if (pointHorsEllipse(evaluerBezier(seg, t), cxA, cyA, rxA, ryA)) { // Premier point hors de l'icône A.
						let bas = tPrec, haut = t; // Encadrement de la sortie exacte.
						if (k > 0) { // Affine par dichotomie si la sortie est au milieu du pas.
							for (let it = 0; it < 7; it += 1) { // 7 passes = précision < 0,01 px.
								const mil = (bas + haut) * 0.5; // Milieu du sous-intervalle.
								if (pointHorsEllipse(evaluerBezier(seg, mil), cxA, cyA, rxA, ryA)) haut = mil; // Sorti : resserre en haut.
								else bas = mil; // Encore dedans : resserre en bas.
							} // Fin dichotomie départ.
						} // Fin affinage départ.
						liste = [couperBezierDebut(seg, haut)].concat(liste.slice(i + 1)); // Coupe au bord de l'icône A.
						coupeTrouvee = true; // Marque la sortie comme trouvée.
						break; // Sort de la boucle d'échantillonnage.
					} // Fin test sortie A.
					tPrec = t; // Mémorise le dernier paramètre intérieur.
				} // Fin boucle pas A.
				if (coupeTrouvee) break; // Arrête dès la sortie trouvée.
			} // Fin boucle segments A.
			if (!coupeTrouvee) return []; // Toute la route est sous l'icône A.
		} // Fin rognage départ.
		if (rxB > 0 && ryB > 0 && liste.length > 0) { // Rognage à l'arrivée autour de l'icône B.
			let coupeTrouveeB = false; // Indique si l'entrée dans l'icône B a été trouvée.
			for (let i = liste.length - 1; i >= 0; i -= 1) { // Parcourt à rebours depuis l'arrivée.
				const seg = liste[i]; // Segment testé depuis la fin.
				let tSuiv = 1; // Paramètre suivant encore dans l'icône B.
				for (let k = 16; k >= 0; k -= 1) { // Recule de 1 vers 0.
					const t = k / 16; // Paramètre courant.
					if (pointHorsEllipse(evaluerBezier(seg, t), cxB, cyB, rxB, ryB)) { // Dernier point hors de l'icône B.
						let bas = t, haut = tSuiv; // Encadrement de l'entrée exacte dans B.
						if (k < 16) { // Affine par dichotomie.
							for (let it = 0; it < 7; it += 1) { // Précision < 0,01 px.
								const mil = (bas + haut) * 0.5; // Milieu du sous-intervalle.
								if (pointHorsEllipse(evaluerBezier(seg, mil), cxB, cyB, rxB, ryB)) bas = mil; // Hors B : avance bas.
								else haut = mil; // Dans B : recule haut.
							} // Fin dichotomie arrivée.
						} // Fin affinage arrivée.
						liste = liste.slice(0, i).concat([couperBezierFin(seg, bas)]); // Coupe pile au bord de l'icône B.
						coupeTrouveeB = true; // Marque l'entrée comme trouvée.
						break; // Sort de l'échantillonnage B.
					} // Fin test sortie B.
					tSuiv = t; // Mémorise le dernier paramètre intérieur.
				} // Fin boucle pas B.
				if (coupeTrouveeB) break; // Arrête dès la coupe appliquée.
			} // Fin boucle segments B.
			if (!coupeTrouveeB) return []; // Les deux icônes se chevauchent complètement.
		} // Fin rognage arrivée.
		return liste; // Renvoie les segments cubiques arrêtés aux bords des icônes.
	} // Fin rognerBezierAuxIcones.

	function segmentsVersPathD(segments, ferme) { // Génère la chaîne SVG d'un chemin de Bézier cubique ("M ... C ...").
		if (!Array.isArray(segments) || segments.length === 0) return ""; // Chaîne vide si aucun segment.
		const parties = ["M " + segments[0].p1[0].toFixed(1) + "," + segments[0].p1[1].toFixed(1)]; // Point de départ MoveTo.
		for (let i = 0; i < segments.length; i += 1) { // Ajoute chaque commande CurveTo cubique.
			const s = segments[i]; // Segment courant.
			parties.push("C " + s.c1[0].toFixed(1) + "," + s.c1[1].toFixed(1) + " " + s.c2[0].toFixed(1) + "," + s.c2[1].toFixed(1) + " " + s.p2[0].toFixed(1) + "," + s.p2[1].toFixed(1)); // Commande C.
		} // Fin boucle segments.
		if (ferme) parties.push("Z"); // Referme proprement si contour fermé.
		return parties.join(" "); // Retourne le chemin SVG complet.
	} // Fin segmentsVersPathD.

	function echantillonnerBezier(segments, pasPx) { // Échantillonne une suite de Bézier en points réguliers avec abscisse curviligne et normales.
		if (!Array.isArray(segments) || segments.length === 0) return { points: [], normales: [], cumul: [], total: 0 }; // Vide si aucun segment.
		const pas = typeof pasPx === "number" && pasPx > 0 ? pasPx : 7; // Pas cible en pixels monde.
		const points = [[segments[0].p1[0], segments[0].p1[1]]]; // Démarre au tout premier point.
		for (let i = 0; i < segments.length; i += 1) { // Parcourt chaque segment cubique.
			const s = segments[i]; // Segment courant.
			const estLong = Math.hypot(s.c1[0] - s.p1[0], s.c1[1] - s.p1[1]) + Math.hypot(s.c2[0] - s.c1[0], s.c2[1] - s.c1[1]) + Math.hypot(s.p2[0] - s.c2[0], s.p2[1] - s.c2[1]); // Majorant de longueur.
			const nbPas = Math.max(4, Math.min(48, Math.ceil(estLong / pas))); // Nombre de subdivisions adaptatif.
			for (let k = 1; k <= nbPas; k += 1) { // Évalue le segment sans répéter t=0.
				points.push(evaluerBezier(s, k / nbPas)); // Ajoute le point échantillonné.
			} // Fin boucle k.
		} // Fin boucle segments.
		const cumul = [0]; // Longueurs cumulées depuis l'origine.
		for (let i = 1; i < points.length; i += 1) { // Calcule la longueur curviligne cumulée.
			cumul.push(cumul[i - 1] + Math.hypot(points[i][0] - points[i - 1][0], points[i][1] - points[i - 1][1])); // Ajoute la corde.
		} // Fin calcul cumul.
		const normales = []; // Normales unitaires lissées en chaque point.
		for (let i = 0; i < points.length; i += 1) { // Calcule la tangente centrée puis sa normale perpendiculaire.
			const iAv = Math.max(0, i - 1); // Voisin amont.
			const iAp = Math.min(points.length - 1, i + 1); // Voisin aval.
			const dx = points[iAp][0] - points[iAv][0]; // Direction tangente X.
			const dy = points[iAp][1] - points[iAv][1]; // Direction tangente Y.
			const len = Math.hypot(dx, dy) || 1; // Norme non nulle.
			normales.push([-dy / len, dx / len]); // Normale unitaire tournée de 90°.
		} // Fin calcul normales.
		return { points: points, normales: normales, cumul: cumul, total: cumul[cumul.length - 1] || 0 }; // Renvoie l'échantillonnage complet.
	} // Fin echantillonnerBezier.

	function extrairePointEnPct(p) { // Lit un point [x, y] ou {x, y} en pourcentages et renvoie [x, y] en pixels monde.
		if (Array.isArray(p) && p.length >= 2) return [(Number(p[0]) / 100) * MONDE_L, (Number(p[1]) / 100) * MONDE_H]; // Format tableau [x, y].
		if (p && typeof p === "object" && typeof p.x === "number" && typeof p.y === "number") return [(p.x / 100) * MONDE_L, (p.y / 100) * MONDE_H]; // Format objet {x, y}.
		return null; // Point invalide.
	} // Fin extrairePointEnPct.

	function sinuositeFixeSegment(x1, y1, x2, y2, cleFixe, echelleAmp) { // Génère 2 points intermédiaires doux et fixes entre deux extrémités.
		const dx = x2 - x1; // Vecteur directeur X.
		const dy = y2 - y1; // Vecteur directeur Y.
		const dist = Math.hypot(dx, dy); // Distance entre les deux extrémités.
		if (dist < 14) return []; // Trop court pour ajouter une flexion.
		const nx = -dy / dist; // Normale perpendiculaire X.
		const ny = dx / dist; // Normale perpendiculaire Y.
		const rng = creerHasardFixe(hacherTexte(cleFixe)); // Hasard 100 % reproductible d'après l'identifiant.
		const coef = typeof echelleAmp === "number" ? echelleAmp : 1; // Facteur d'amplitude (route ou rivière).
		const amp = Math.min(20 * coef, dist * 0.068 * coef); // Amplitude douce proportionnelle à la longueur.
		const sens = rng() < 0.5 ? -1 : 1; // Côté initial gauche ou droite fixe.
		const t1 = 0.33 + (rng() - 0.5) * 0.06; // Premier tiers légèrement décalé.
		const t2 = 0.67 + (rng() - 0.5) * 0.06; // Second tiers légèrement décalé.
		const d1 = sens * amp * (0.48 + 0.52 * rng()); // Écart latéral au premier tiers.
		const d2 = (rng() < 0.68 ? -sens : sens) * amp * (0.36 + 0.54 * rng()); // Inflexion douce en S ou grand arc léger.
		return [ // Deux points de passage intermédiaires en pixels monde.
			[x1 + dx * t1 + nx * d1, y1 + dy * t1 + ny * d1], // Premier point de passage fixe.
			[x1 + dx * t2 + nx * d2, y1 + dy * t2 + ny * d2] // Second point de passage fixe.
		]; // Fin points intermédiaires.
	} // Fin sinuositeFixeSegment.

	function tracerCourbeRoute(trait, etatCourant, options) { // Fonction unique de tracé courbe des routes (parchemin, éditeur, clic, milieu).
		const vide = { d: "", segments: [], echantillon: { points: [], normales: [], cumul: [], total: 0 } }; // Résultat sûr si invalide.
		if (!trait) return vide; // Sécurité si trait absent.
		const opts = options || {}; // Options { rognerIcones, zoom }.
		const zoomRef = typeof opts.zoom === "number" ? opts.zoom : 1; // Zoom servant à calculer la taille réelle des icônes.
		let ptsControle = []; // Liste ordonnée des points de passage en pixels monde.
		let lieuA = null; // Lieu de départ si mode cases.
		let lieuB = null; // Lieu d'arrivée si mode cases.
		if (trait.mode === "cases") { // Route reliant deux lieux (avec ou sans points intermédiaires).
			lieuA = etatCourant ? trouverLieu(etatCourant, trait.de) : (trait._lieuxMap ? trait._lieuxMap[trait.de] : null); // Lieu départ.
			lieuB = etatCourant ? trouverLieu(etatCourant, trait.vers) : (trait._lieuxMap ? trait._lieuxMap[trait.vers] : null); // Lieu arrivée.
			if (!lieuA || !lieuB) return vide; // Impossible de tracer si un lieu manque.
			const pA = [(lieuA.x / 100) * MONDE_L, (lieuA.y / 100) * MONDE_H]; // Centre de départ en pixels monde.
			const pB = [(lieuB.x / 100) * MONDE_L, (lieuB.y / 100) * MONDE_H]; // Centre d'arrivée en pixels monde.
			const passages = Array.isArray(trait.points) ? trait.points.map(extrairePointEnPct).filter(Boolean) : []; // Points de passage éventuels.
			if (passages.length > 0) { // L'utilisateur ou carte.json a défini des points de passage : de -> points -> vers.
				ptsControle = [pA].concat(passages, [pB]); // Enchaîne départ, points de passage et arrivée.
			} else { // Aucun point de passage : légère sinuosité fixe calculée d'après l'identifiant.
				const cle = String(trait.id || (trait.de + "->" + trait.vers)); // Clé stable de la route.
				ptsControle = [pA].concat(sinuositeFixeSegment(pA[0], pA[1], pB[0], pB[1], cle, 1), [pB]); // Courbe douce jamais droite.
			} // Fin choix passages ou sinuosité fixe.
		} else if (Array.isArray(trait.points) && trait.points.length >= 2) { // Route tracée à main levée.
			ptsControle = filtrerPointsProches(trait.points.map(extrairePointEnPct).filter(Boolean), 6); // Lisse les micro-tremblements souris.
			if (ptsControle.length === 2) { // Si seulement 2 points libres tout droits, ajoute une légère souplesse fixe.
				const cleLibre = String(trait.id || (ptsControle[0][0].toFixed(0) + "_" + ptsControle[1][0].toFixed(0))); // Clé fixe.
				ptsControle = [ptsControle[0]].concat(sinuositeFixeSegment(ptsControle[0][0], ptsControle[0][1], ptsControle[1][0], ptsControle[1][1], cleLibre, 0.75), [ptsControle[1]]); // Légère courbure.
			} // Fin cas 2 points libres.
		} // Fin construction points de contrôle.
		ptsControle = filtrerPointsProches(ptsControle, 1.5); // Retire d'éventuels doublons exacts.
		if (ptsControle.length < 2) return vide; // Impossible de tracer moins de 2 points.
		const segmentsComplets = catmullRomVersBezier(ptsControle, false); // Conversion Catmull-Rom vers Bézier cubiques.
		let segmentsFinaux = segmentsComplets; // Segments utilisés pour l'affichage.
		if (opts.rognerIcones && lieuA && lieuB) { // Sur le parchemin : rogne uniquement autour des icônes réellement affichées à ce zoom.
			const afficherA = opts.idsIconesAffichees ? Boolean(opts.idsIconesAffichees[lieuA.id]) : lieuAfficheIconeAuZoom(lieuA, zoomRef, etatCourant, true); // Vrai si l'icône A est dessinée.
			const afficherB = opts.idsIconesAffichees ? Boolean(opts.idsIconesAffichees[lieuB.id]) : lieuAfficheIconeAuZoom(lieuB, zoomRef, etatCourant, true); // Vrai si l'icône B est dessinée.
			const bA = afficherA ? boiteIconeLieu(lieuA, zoomRef) : null; // Dimensions monde de l'icône A si présente.
			const bB = afficherB ? boiteIconeLieu(lieuB, zoomRef) : null; // Dimensions monde de l'icône B si présente.
			const marge = 2.5; // Petite marge d'air pour ne pas mordre le trait d'encre de l'icône.
			segmentsFinaux = rognerBezierAuxIcones( // Coupe seulement les bouts où une icône est visible (sans trou aux étapes masquées).
				segmentsComplets, // Courbe complète de centre à centre.
				(lieuA.x / 100) * MONDE_L, (lieuA.y / 100) * MONDE_H, bA ? (bA.rx + marge) : 0, bA ? (bA.ry + marge) : 0, // Ellipse icône départ ou 0 si absente.
				(lieuB.x / 100) * MONDE_L, (lieuB.y / 100) * MONDE_H, bB ? (bB.rx + marge) : 0, bB ? (bB.ry + marge) : 0 // Ellipse icône arrivée ou 0 si absente.
			); // Fin rognage aux icônes visibles.
		} // Fin test rognage.
		const d = segmentsVersPathD(segmentsFinaux, false); // Chemin SVG "M ... C ...".
		const echantillon = echantillonnerBezier(segmentsFinaux.length ? segmentsFinaux : segmentsComplets, opts.pasPx || 8); // Échantillon pour milieu et collisions.
		return { d: d, segments: segmentsFinaux, segmentsComplets: segmentsComplets, echantillon: echantillon }; // Résultat complet réutilisable partout.
	} // Fin tracerCourbeRoute.

	function lisserContourPolygone(pointsPct, options) { // Lisse et rend légèrement irrégulier (fixe) un contour de côte ou de région à l'affichage seul.
		const vide = { d: "", echantillon: [], sensExterieur: 1 }; // Résultat sûr si polygone incomplet.
		if (!Array.isArray(pointsPct) || pointsPct.length < 3) return vide; // Un polygone exige au moins 3 sommets.
		const opts = options || {}; // Options { amplitude, pasSub, adoucirCoins, cle }.
		const ampBase = typeof opts.amplitude === "number" ? opts.amplitude : 8; // Amplitude d'irrégularité en pixels monde.
		const pasSub = typeof opts.pasSub === "number" ? opts.pasSub : 44; // Longueur cible des sous-segments côtiers.
		const sommetsPx = pointsPct.map(function (p) { // Convertit les sommets enregistrés en pixels monde sans les modifier.
			return [(p.x / 100) * MONDE_L, (p.y / 100) * MONDE_H]; // Paire [x, y].
		}); // Fin conversion sommets.
		let baseCoins = sommetsPx; // Sommets servant de base à la subdivision.
		if (opts.adoucirCoins !== false && sommetsPx.length >= 3) { // Coupe légèrement les grands angles vifs pour éviter l'effet octogone.
			const coupes = []; // Liste des sommets aux angles adoucis.
			const ratio = typeof opts.ratioCoin === "number" ? opts.ratioCoin : 0.18; // Proportion d'adoucissement des angles.
			for (let i = 0; i < sommetsPx.length; i += 1) { // Parcourt chaque arête fermée.
				const a = sommetsPx[i]; // Sommet courant.
				const b = sommetsPx[(i + 1) % sommetsPx.length]; // Sommet suivant.
				if (Math.hypot(b[0] - a[0], b[1] - a[1]) > 36) { // Adoucit uniquement les bords assez longs.
					coupes.push(interpolePoint(a, b, ratio)); // Premier point après le coin.
					coupes.push(interpolePoint(a, b, 1 - ratio)); // Second point avant le coin suivant.
				} else { // Garde tel quel un sommet sur une toute petite arête.
					coupes.push([a[0], a[1]]); // Conserve le sommet.
				} // Fin test longueur arête.
			} // Fin boucle coupe des angles.
			if (coupes.length >= 3) baseCoins = coupes; // Applique les angles adoucis.
		} // Fin adoucissement des angles.
		let aire2 = 0; // Double de l'aire signée pour connaître l'extérieur (la mer).
		for (let i = 0; i < baseCoins.length; i += 1) { // Formule du lacet sur le polygone fermé.
			const a = baseCoins[i]; // Point i.
			const b = baseCoins[(i + 1) % baseCoins.length]; // Point i+1.
			aire2 += a[0] * b[1] - b[0] * a[1]; // Contribution signée de l'arête.
		} // Fin calcul orientation.
		const sensExterieur = aire2 >= 0 ? 1 : -1; // Sens de la normale pointant vers l'extérieur (mer).
		const ptsIrreguliers = []; // Points du contour enrichis de légères irrégularités fixes.
		for (let i = 0; i < baseCoins.length; i += 1) { // Subdivise chaque arête de façon fixe.
			const a = baseCoins[i]; // Début de l'arête.
			const b = baseCoins[(i + 1) % baseCoins.length]; // Fin de l'arête.
			ptsIrreguliers.push([a[0], a[1]]); // Ajoute l'ancrage de début d'arête.
			const dx = b[0] - a[0]; // Vecteur arête X.
			const dy = b[1] - a[1]; // Vecteur arête Y.
			const dist = Math.hypot(dx, dy); // Longueur de l'arête en pixels.
			const nbSub = Math.max(1, Math.min(18, Math.round(dist / pasSub))); // Nombre de sous-tronçons sur cette arête.
			if (nbSub >= 2 && ampBase > 0) { // Ajoute des ondulations côtières fixes sur les longs bords.
				const nx = -dy / dist; // Normale perpendiculaire X.
				const ny = dx / dist; // Normale perpendiculaire Y.
				const cleArete = (opts.cle || "c") + ":" + Math.round(a[0]) + "," + Math.round(a[1]) + "-" + Math.round(b[0]) + "," + Math.round(b[1]); // Clé fixe liée aux sommets.
				const rng = creerHasardFixe(hacherTexte(cleArete)); // Générateur fixe pour cette arête.
				const phase1 = rng() * Math.PI * 2; // Phase fixe de l'onde principale.
				const phase2 = rng() * Math.PI * 2; // Phase fixe de l'onde secondaire.
				const ampLocale = Math.min(ampBase, dist * 0.055); // Amplitude bornée à la longueur de l'arête.
				for (let k = 1; k < nbSub; k += 1) { // Points intermédiaires le long de l'arête.
					const t = k / nbSub; // Fraction le long de l'arête (0..1).
					const env = Math.sin(t * Math.PI); // Enveloppe douce nulle aux extrémités.
					const onde = (Math.sin(t * Math.PI * 2.2 + phase1) * 0.62 + Math.cos(t * Math.PI * 4.7 + phase2) * 0.38 + (rng() - 0.5) * 0.55) * ampLocale * (0.45 + 0.55 * env); // Petit relief côtier fixe.
					ptsIrreguliers.push([a[0] + dx * t + nx * onde, a[1] + dy * t + ny * onde]); // Point côtier décalé.
				} // Fin sous-segments.
			} // Fin test subdivision.
		} // Fin boucle arêtes.
		const segments = catmullRomVersBezier(ptsIrreguliers, true); // Courbe fermée lisse Catmull-Rom → Bézier.
		const d = segmentsVersPathD(segments, true); // Chemin SVG fermé "M ... C ... Z".
		const ech = echantillonnerBezier(segments, 10).points; // Échantillon du contour lissé pour les vagues et rivières.
		return { d: d, segments: segments, echantillon: ech, sensExterieur: sensExterieur }; // Renvoie le tracé d'affichage lissé.
	} // Fin lisserContourPolygone.

	function construireVaguesCote(contourLisse) { // Génère 3 fines lignes de vagues parallèles à la côte côté mer (façon vieilles cartes).
		if (!contourLisse || !Array.isArray(contourLisse.echantillon) || contourLisse.echantillon.length < 6) return ""; // Sécurité si contour absent.
		const pts = contourLisse.echantillon.slice(0, -1); // Retire le dernier point confondu avec le premier.
		const n = pts.length; // Nombre de points autour du littoral.
		if (n < 6) return ""; // Trop peu de points.
		const sensExt = contourLisse.sensExterieur || 1; // Orientation de la normale pointant vers la mer.
		const normBrutes = []; // Normales extérieures brutes en chaque point.
		for (let i = 0; i < n; i += 1) { // Calcule la normale extérieure locale.
			const av = pts[(i - 1 + n) % n]; // Point précédent sur la côte.
			const ap = pts[(i + 1) % n]; // Point suivant sur la côte.
			const dx = ap[0] - av[0]; // Tangente côtière X.
			const dy = ap[1] - av[1]; // Tangente côtière Y.
			const len = Math.hypot(dx, dy) || 1; // Longueur non nulle.
			normBrutes.push([(dy / len) * sensExt, (-dx / len) * sensExt]); // Vecteur unitaire dirigé vers le large.
		} // Fin normales brutes.
		const normLissees = []; // Normales moyennées pour éviter tout repli dans les petites anses.
		for (let i = 0; i < n; i += 1) { // Moyenne glissante sur 7 voisins.
			let sx = 0, sy = 0; // Sommes des composantes.
			for (let d = -3; d <= 3; d += 1) { // Fenêtre [-3..+3].
				const nb = normBrutes[(i + d + n) % n]; // Normale voisine.
				sx += nb[0]; // Ajoute X.
				sy += nb[1]; // Ajoute Y.
			} // Fin fenêtre.
			const sl = Math.hypot(sx, sy) || 1; // Norme de la moyenne.
			normLissees.push([sx / sl, sy / sl]); // Normale extérieure lissée.
		} // Fin lissage normales.
		const anneaux = [ // Réglages des 3 filets de vagues parallèles au rivage.
			{ dist: 5.5, larg: 1.05, op: 0.42, tirets: "58 7 34 8 74 7" }, // Premier filet proche du rivage.
			{ dist: 11.5, larg: 0.9, op: 0.28, tirets: "36 10 22 11 48 10" }, // Deuxième filet intermédiaire.
			{ dist: 18.5, larg: 0.78, op: 0.17, tirets: "22 14 34 15 16 13" } // Troisième filet estompé vers le large.
		]; // Fin définition des 3 lignes de vagues.
		const pasEch = Math.max(1, Math.round(n / 72)); // Sous-échantillonne pour obtenir une courbe douce et légère.
		return anneaux.map(function (ann, idxAnn) { // Construit chaque ligne parallèle en Bézier fermé.
			const anneauPts = []; // Sommets décalés vers le large.
			for (let i = 0; i < n; i += pasEch) { // Parcourt le littoral.
				const p = pts[i]; // Point côtier.
				const nl = normLissees[i]; // Direction vers la mer.
				const frisottis = Math.sin(i * 0.65 + idxAnn * 1.9) * 0.7; // Infime frémissement d'onde fixe.
				anneauPts.push([p[0] + nl[0] * (ann.dist + frisottis), p[1] + nl[1] * (ann.dist + frisottis)]); // Point sur la ligne de vague.
			} // Fin points anneau.
			const dAnneau = segmentsVersPathD(catmullRomVersBezier(anneauPts, true), true); // Courbe fermée parallèle.
			return '<path d="' + dAnneau + '" fill="none" stroke="' + PALETTE.encre + '" stroke-width="' + ann.larg + '" stroke-dasharray="' + ann.tirets + '" stroke-linecap="round" opacity="' + ann.op + '" pointer-events="none"/>'; // Filet d'encre fin.
		}).join(""); // Assemble les 3 lignes de vagues.
	} // Fin construireVaguesCote.

	function pointPlusProcheSurPolyligneFermee(pt, polyPts) { // Trouve la projection la plus proche d'un point [x, y] sur une boucle de points [x, y].
		if (!Array.isArray(polyPts) || polyPts.length < 3) return null; // Exige au moins 3 points.
		let meilleur = null; // Meilleure projection trouvée.
		for (let i = 0; i < polyPts.length; i += 1) { // Parcourt chaque segment de la boucle.
			const a = polyPts[i]; // Début du segment.
			const b = polyPts[(i + 1) % polyPts.length]; // Fin du segment.
			const abx = b[0] - a[0]; // Vecteur segment X.
			const aby = b[1] - a[1]; // Vecteur segment Y.
			const len2 = abx * abx + aby * aby; // Longueur au carré.
			const u = len2 > 0 ? borner(((pt[0] - a[0]) * abx + (pt[1] - a[1]) * aby) / len2, 0, 1) : 0; // Paramètre projeté.
			const px = a[0] + u * abx; // Coordonnée X projetée.
			const py = a[1] + u * aby; // Coordonnée Y projetée.
			const dist = Math.hypot(pt[0] - px, pt[1] - py); // Distance en pixels monde.
			if (!meilleur || dist < meilleur.distance) { // Retient le point côtier le plus proche.
				meilleur = { point: [px, py], distance: dist }; // Mémorise point et distance.
			} // Fin mise à jour meilleur.
		} // Fin boucle segments.
		return meilleur; // Renvoie { point, distance }.
	} // Fin pointPlusProcheSurPolyligneFermee.

	function boutToucheAutreRiviere(ptPct, traitId, traits) { // Indique si une extrémité [x%, y%] se jette dans une autre rivière (confluence).
		if (!Array.isArray(traits)) return false; // Aucune confluence sans liste de traits.
		const autres = traits.filter(function (t) { return t && t.id !== traitId && t.genre === "riviere"; }); // Autres rivières uniquement.
		return Boolean(chercherAimantRiviere(ptPct, autres, RAYON_AIMANT_PX + 4)); // Vrai si accrochée à une autre rivière.
	} // Fin boutToucheAutreRiviere.

	function boutDansRegionEau(ptPct, regions) { // Indique si un point [x%, y%] se jette dans une étendue d'eau (lac ou mer intérieure).
		if (!Array.isArray(regions)) return false; // Aucune région d'eau.
		return regions.some(function (r) { return estRegionEau(r) && pointDansPolygone(ptPct[0], ptPct[1], r.points); }); // Vrai si dans un lac.
	} // Fin boutDansRegionEau.

	function construireRubanVariable(echantillon, demiDebut, demiFin, inverserSens, debordPx) { // Construit un chemin SVG fermé de largeur progressive (source fine -> embouchure large).
		const pts = echantillon.points; // Points centraux de la rivière.
		const norms = echantillon.normales; // Normales unitaires en chaque point.
		const cumul = echantillon.cumul; // Abscisse curviligne cumulée.
		const total = echantillon.total; // Longueur totale de la rivière.
		if (!pts || pts.length < 2 || total < 1) return ""; // Trop court pour former un ruban.
		const riveG = []; // Points de la berge gauche.
		const riveD = []; // Points de la berge droite.
		const extra = typeof debordPx === "number" ? debordPx : 0; // Surépaisseur pour dessiner le bord foncé dessous.
		for (let i = 0; i < pts.length; i += 1) { // Calcule les deux berges en chaque point échantillonné.
			const frac = total > 0 ? (cumul[i] / total) : 0; // Position relative de 0 à 1 le long du tracé.
			const u = inverserSens ? (1 - frac) : frac; // 0 à la source, 1 à l'embouchure.
			const demi = demiDebut + (demiFin - demiDebut) * Math.pow(u, 0.75) + extra; // Évasement progressif naturel vers l'aval.
			riveG.push([pts[i][0] + norms[i][0] * demi, pts[i][1] + norms[i][1] * demi]); // Point berge gauche.
			riveD.push([pts[i][0] - norms[i][0] * demi, pts[i][1] - norms[i][1] * demi]); // Point berge droite.
		} // Fin calcul des deux berges.
		const r0 = Math.max(0.8, (inverserSens ? demiFin : demiDebut) + extra); // Rayon de l'arrondi au premier bout.
		const r1 = Math.max(0.8, (inverserSens ? demiDebut : demiFin) + extra); // Rayon de l'arrondi au second bout.
		const parties = ["M " + riveG[0][0].toFixed(1) + "," + riveG[0][1].toFixed(1)]; // Départ sur la berge gauche.
		for (let i = 1; i < riveG.length; i += 1) { // Longe toute la berge gauche.
			parties.push("L " + riveG[i][0].toFixed(1) + "," + riveG[i][1].toFixed(1)); // Segment berge gauche.
		} // Fin berge gauche.
		const nFin = riveD.length - 1; // Indice de l'extrémité finale.
		parties.push("A " + r1.toFixed(1) + "," + r1.toFixed(1) + " 0 0 1 " + riveD[nFin][0].toFixed(1) + "," + riveD[nFin][1].toFixed(1)); // Coiffe arrondie au bout final.
		for (let i = nFin - 1; i >= 0; i -= 1) { // Remonte toute la berge droite.
			parties.push("L " + riveD[i][0].toFixed(1) + "," + riveD[i][1].toFixed(1)); // Segment berge droite.
		} // Fin berge droite.
		parties.push("A " + r0.toFixed(1) + "," + r0.toFixed(1) + " 0 0 1 " + riveG[0][0].toFixed(1) + "," + riveG[0][1].toFixed(1) + " Z"); // Coiffe arrondie au départ et fermeture.
		return parties.join(" "); // Chemin fermé complet du ruban.
	} // Fin construireRubanVariable.

	function tracerCourbeRiviere(trait, etatCourant, options) { // Trace une rivière lisse, fine à la source, évasée vers l'embouchure et prolongée jusqu'à la mer si proche.
		const vide = { dCentre: "", dBord: "", dEau: "", dReflet: "", echantillon: { points: [], normales: [], cumul: [], total: 0 } }; // Résultat vide sûr.
		if (!trait) return vide; // Sécurité si trait absent.
		const opts = options || {}; // Options { pourParchemin, contourEchantillon, prolongerMer }.
		const pourParchemin = Boolean(opts.pourParchemin); // Distingue le rendu parchemin du rendu éditeur.
		let ptsBruts = []; // Points d'ancrage en pixels monde.
		let boutDebutPct = null; // Premier bout en % pour détecter mer / lac / confluence.
		let boutFinPct = null; // Second bout en % pour détecter mer / lac / confluence.
		let sourceAuFin = false; // Vrai si la source est au dernier point et l'embouchure au premier.
		if (trait.mode === "cases") { // Rivière reliant deux lieux.
			const a = etatCourant ? trouverLieu(etatCourant, trait.de) : null; // Lieu départ.
			const b = etatCourant ? trouverLieu(etatCourant, trait.vers) : null; // Lieu arrivée.
			if (!a || !b) return vide; // Impossible si un lieu manque.
			boutDebutPct = [a.x, a.y]; // Coordonnées départ en %.
			boutFinPct = [b.x, b.y]; // Coordonnées arrivée en %.
			ptsBruts = [[a.x, a.y]].concat(trait.points || [], [[b.x, b.y]]).map(extrairePointEnPct).filter(Boolean); // Les deux lieux et les points de passage.
			const tA = devinerTypeLieu(a), tB = devinerTypeLieu(b); // Types des deux lieux.
			if ((tB === "source" || tB === "montagne") && tA !== "source" && tA !== "montagne") sourceAuFin = true; // Oriente depuis la source/montagne.
		} else if (Array.isArray(trait.points) && trait.points.length >= 2) { // Rivière dessinée librement.
			boutDebutPct = [Number(trait.points[0][0]) || 0, Number(trait.points[0][1]) || 0]; // Début en %.
			const der = trait.points[trait.points.length - 1]; // Dernier point brut.
			boutFinPct = [Number(der[0]) || 0, Number(der[1]) || 0]; // Fin en %.
			ptsBruts = filtrerPointsProches(trait.points.map(extrairePointEnPct).filter(Boolean), 5); // Nettoie les micro-pas.
		} // Fin lecture points rivière.
		if (ptsBruts.length < 2) return vide; // Exige au moins 2 points.

		const contourPts = opts.contourEchantillon || ((etatCourant && Array.isArray(etatCourant.contour) && etatCourant.contour.length >= 3)
			? lisserContourPolygone(etatCourant.contour, { amplitude: 9, pasSub: 42, cle: "cote" }).echantillon
			: null); // Échantillon de la côte du continent.
		if (opts.prolongerMer !== false && contourPts && contourPts.length >= 6 && etatCourant && Array.isArray(etatCourant.contour)) { // Prolonge SEULEMENT l'embouchure (dernier point) vers la mer ; la source (1er point) reste dans les terres.
			const pN = ptsBruts[ptsBruts.length - 1]; // Dernier point (embouchure) en pixels monde.
			const dedansN = pointDansPolygone(boutFinPct[0], boutFinPct[1], etatCourant.contour); // Embouchure sur le continent ?
			const projN = pointPlusProcheSurPolyligneFermee(pN, contourPts); // Point côtier le plus proche de l'embouchure.
			if (!dedansN || (projN && projN.distance <= DISTANCE_PROLONGEMENT_MER_PX)) { // L'embouchure est hors côte ou tout près de la côte.
				if (dedansN && projN && projN.distance > 1.5) { // Si elle s'arrêtait un peu avant la mer, on la prolonge jusqu'à la côte.
					const dxN = projN.point[0] - pN[0], dyN = projN.point[1] - pN[1]; // Direction vers la côte.
					const lN = Math.hypot(dxN, dyN) || 1; // Distance à la côte.
					ptsBruts.push([projN.point[0] + (dxN / lN) * 5, projN.point[1] + (dyN / lN) * 5]); // Prolonge légèrement sous le trait de côte.
				} // Fin prolongement embouchure.
			} // Fin test côte embouchure.
		} // Fin prolongement côtier de l'embouchure seule.

		const ptsSouples = [ptsBruts[0]]; // Enrichit les très longs segments rectilignes d'un doux méandre fixe.
		for (let i = 0; i < ptsBruts.length - 1; i += 1) { // Parcourt chaque segment entre sommets enregistrés.
			const a = ptsBruts[i]; // Début du tronçon.
			const b = ptsBruts[i + 1]; // Fin du tronçon.
			const dist = Math.hypot(b[0] - a[0], b[1] - a[1]); // Longueur du tronçon.
			if (dist > 95 && ptsBruts.length <= 10) { // Tronçon très raide tracé en peu de points : assouplit sans déplacer les sommets.
				const cleSeg = "riv:" + String(trait.id || "") + ":" + i + ":" + Math.round(a[0]) + "," + Math.round(b[1]); // Clé fixe du tronçon.
				const meandres = sinuositeFixeSegment(a[0], a[1], b[0], b[1], cleSeg, 0.85); // Douce ondulation fixe.
				for (let m = 0; m < meandres.length; m += 1) ptsSouples.push(meandres[m]); // Insère les points de méandre.
			} // Fin assouplissement tronçon raide.
			ptsSouples.push(b); // Passe exactement par le point enregistré suivant (pont, confluence).
		} // Fin boucle assouplissement.

		const segments = catmullRomVersBezier(filtrerPointsProches(ptsSouples, 2), false); // Courbe lisse Catmull-Rom → Bézier.
		const dCentre = segmentsVersPathD(segments, false); // Axe central courbe (sert au clic et à la poignée).
		const ech = echantillonnerBezier(segments, 6); // Échantillonnage fin pour dessiner le ruban à largeur progressive.
		const epaisRef = epaisseurRiviere(trait, pourParchemin); // Largeur choisie pour cette rivière (fine, moyenne, large, fleuve ou px).
		const demiSource = Math.max(1.05, (epaisRef * 0.5) * 0.30); // Fine à la source (~30 % de la largeur nominale).
		const demiEmbouchure = Math.max(2.2, (epaisRef * 0.5) * 1.14); // Plus large vers l'embouchure (~114 % de la largeur nominale).
		const surBord = pourParchemin ? 1.35 : 1.2; // Épaisseur du liseré plus foncé des berges.
		const dBord = construireRubanVariable(ech, demiSource, demiEmbouchure, sourceAuFin, surBord); // Ruban extérieur foncé.
		const dEau = construireRubanVariable(ech, demiSource, demiEmbouchure, sourceAuFin, 0); // Ruban intérieur couleur eau.
		return { dCentre: dCentre, dBord: dBord, dEau: dEau, epaisRef: epaisRef, echantillon: ech }; // Tracé complet de la rivière.
	} // Fin tracerCourbeRiviere.

	function milieuEtNormaleTrait(trait, etatCourant) { // Calcule le milieu (mx, my) et la normale unitaire (nx, ny) sur la courbe réelle du trait.
		if (!trait) return null; // Sécurité si trait absent.
		const trace = trait.genre === "riviere"
			? tracerCourbeRiviere(trait, etatCourant, { prolongerMer: false }) // Courbe centrale de la rivière (sans décaler le milieu vers la mer).
			: tracerCourbeRoute(trait, etatCourant, { rognerIcones: false }); // Courbe unique de la route entre ses extrémités.
		const ech = trace && trace.echantillon; // Échantillon curviligne de la courbe.
		if (!ech || !Array.isArray(ech.points) || ech.points.length < 2) return null; // Retourne null si le tracé est invalide.
		const pts = ech.points; // Points échantillonnés le long de la courbe.
		const cumul = ech.cumul; // Distances cumulées.
		const cible = ech.total * 0.5; // Milieu exact en longueur d'arc.
		for (let i = 1; i < pts.length; i += 1) { // Cherche le sous-segment contenant la moitié de la courbe.
			const seg = cumul[i] - cumul[i - 1]; // Longueur du petit pas courant.
			if (cumul[i] >= cible || i === pts.length - 1) { // Sous-segment du milieu atteint.
				const t = seg > 0 ? Math.max(0, Math.min(1, (cible - cumul[i - 1]) / seg)) : 0.5; // Fraction exacte sur ce pas.
				const mx = pts[i - 1][0] + (pts[i][0] - pts[i - 1][0]) * t; // Coordonnée X du milieu sur la courbe.
				const my = pts[i - 1][1] + (pts[i][1] - pts[i - 1][1]) * t; // Coordonnée Y du milieu sur la courbe.
				const dx = pts[i][0] - pts[i - 1][0]; // Tangente X locale.
				const dy = pts[i][1] - pts[i - 1][1]; // Tangente Y locale.
				const len = Math.hypot(dx, dy); // Norme de la tangente.
				return { mx: mx, my: my, nx: len > 0 ? (-dy / len) : 0, ny: len > 0 ? (dx / len) : -1 }; // Milieu et normale unitaire.
			} // Fin test milieu.
		} // Fin boucle recherche milieu.
		return null; // Repli de sécurité.
	} // Fin milieuEtNormaleTrait.

	function estRegionEau(reg) { // Indique si une région est une étendue d'eau (lac ou mer).
		return Boolean(reg && reg.type === "eau"); // Seul le type "eau" correspond à un lac ou une mer.
	} // Fin estRegionEau.

	function trierRegionsAffichage(regions) { // Place les régions de terre dessous et les étendues d'eau au-dessus.
		if (!Array.isArray(regions)) return []; // Sécurité si liste absente.
		const terres = []; // Régions de terre (ordre conservé).
		const eaux = []; // Lacs et mers dessinés par-dessus les terres.
		regions.forEach(function (r) { // Classe chaque région selon son type.
			if (estRegionEau(r)) eaux.push(r); // Ajoute aux étendues d'eau.
			else terres.push(r); // Ajoute aux régions de terre.
		}); // Fin classement.
		return terres.concat(eaux); // Retourne terres puis eaux.
	} // Fin trierRegionsAffichage.

	function copier(obj) { // Renvoie une copie indépendante d'un objet ou tableau.
		return JSON.parse(JSON.stringify(obj)); // Sérialisation JSON simple.
	} // Fin copier.

	function echapper(txt) { // Protège les caractères spéciaux HTML.
		return String(txt === undefined || txt === null ? "" : txt) // Convertit en texte sûr.
			.replace(/&/g, "&amp;") // Échappe les esperluettes.
			.replace(/</g, "&lt;") // Échappe les chevrons ouvrants.
			.replace(/>/g, "&gt;") // Échappe les chevrons fermants.
			.replace(/"/g, "&quot;"); // Échappe les guillemets doubles.
	} // Fin echapper.

	function borner(val, min, max) { // Borne un nombre entre min et max.
		return Math.max(min, Math.min(max, val)); // Clamp simple.
	} // Fin borner.

	function arrondir1(val) { // Arrondit à une décimale pour garder des % propres.
		return Math.round(val * 10) / 10; // Exemple : 42.3.
	} // Fin arrondir1.

	function texteVersListe(val) { // Découpe un texte séparé par virgules ou retours à la ligne.
		return String(val || "") // Chaîne d'entrée sûre.
			.split(/[\n,]+/) // Coupe sur virgules ou sauts de ligne.
			.map(function (s) { return s.trim(); }) // Nettoie les espaces autour.
			.filter(function (s) { return s.length > 0; }); // Retire les entrées vides.
	} // Fin texteVersListe.

	function nouvelId(prefixe) { // Fabrique un identifiant unique pour un nouvel élément.
		return prefixe + "_" + Date.now() + "_" + Math.random().toString(36).slice(2, 6); // Id horodaté et aléatoire.
	} // Fin nouvelId.

	function pointDansPolygone(x, y, points) { // Teste si un point (x, y) est à l'intérieur d'un polygone.
		if (!Array.isArray(points) || points.length < 3) return false; // Un polygone exige au moins 3 sommets.
		let dedans = false; // Drapeau inversé à chaque traversée d'arête.
		for (let i = 0, j = points.length - 1; i < points.length; j = i++) { // Parcourt chaque segment du contour.
			const xi = points[i].x, yi = points[i].y; // Sommet courant.
			const xj = points[j].x, yj = points[j].y; // Sommet précédent.
			const croiseY = (yi > y) !== (yj > y); // Le segment traverse-t-il la ligne horizontale y ?
			if (croiseY && x < ((xj - xi) * (y - yi)) / (yj - yi) + xi) dedans = !dedans; // Test d'intersection à droite.
		} // Fin boucle segments.
		return dedans; // Renvoie vrai si le point est dedans.
	} // Fin pointDansPolygone.

	function centrePolygone(points) { // Calcule le centre moyen d'un polygone pour y placer son nom.
		if (!Array.isArray(points) || points.length === 0) return { x: 50, y: 50 }; // Centre par défaut.
		let sx = 0, sy = 0; // Sommes des coordonnées.
		points.forEach(function (p) { sx += p.x; sy += p.y; }); // Additionne chaque sommet.
		return { x: arrondir1(sx / points.length), y: arrondir1(sy / points.length) }; // Renvoie la moyenne.
	} // Fin centrePolygone.

	function regionPourPoint(regions, x, y) { // Renvoie le nom de la région qui contient le point (x, y) (eaux prioritaires au-dessus des terres).
		if (!Array.isArray(regions)) return ""; // Sécurité si liste absente.
		const ordonnees = trierRegionsAffichage(regions); // Terres d'abord, eaux ensuite.
		for (let i = ordonnees.length - 1; i >= 0; i--) { // Parcourt du dessus vers le dessous (les lacs priment).
			if (pointDansPolygone(x, y, ordonnees[i].points)) return ordonnees[i].nom; // Retourne la région au sommet.
		} // Fin boucle régions.
		return ""; // Aucune région ne couvre ce point.
	} // Fin regionPourPoint.

	function estTypeVisibleModeJeu(etatCourant, type) { // Indique si un type de lieu est affiché sur le parchemin du joueur.
		const tv = etatCourant && etatCourant.types_visibles ? etatCourant.types_visibles : TYPES_VISIBLES_DEFAUT; // Réglages actifs ou défaut.
		if (Object.prototype.hasOwnProperty.call(tv, type)) return Boolean(tv[type]); // Retourne le réglage enregistré.
		if (Object.prototype.hasOwnProperty.call(TYPES_VISIBLES_DEFAUT, type)) return TYPES_VISIBLES_DEFAUT[type]; // Repli sur le défaut du type.
		return false; // Par sécurité, masque un type inconnu.
	} // Fin estTypeVisibleModeJeu.

	function collecterEnfantsLieu(etatCourant, parentId) { // Collecte récursivement tous les lieux rattachés à un parent par lieu_parent.
		const resultat = []; // Liste des lieux enfants trouvés.
		const vus = {}; // Évite les boucles si un parent pointe sur lui-même.
		vus[parentId] = true; // Marque le parent initial comme déjà visité.
		const file = [parentId]; // File de parcours en largeur.
		while (file.length > 0) { // Tant qu'il reste des parents à explorer.
			const pid = file.shift(); // Identifiant du parent courant.
			(etatCourant.lieux || []).forEach(function (l) { // Parcourt tous les lieux.
				if (l.lieu_parent === pid && !vus[l.id]) { // Enfant direct non encore visité.
					vus[l.id] = true; // Marque comme visité.
					resultat.push({ lieu: l, origX: l.x, origY: l.y }); // Enregistre sa référence et sa position d'origine.
					file.push(l.id); // Explore aussi ses propres enfants éventuels.
				} // Fin test enfant.
			}); // Fin boucle lieux.
		} // Fin file.
		return resultat; // Retourne tous les descendants.
	} // Fin collecterEnfantsLieu.

	function collecterEnfantsRegion(etat, reg, origPoints) { // Repère les lieux et sous-régions entraînés par le déplacement d'une région.
		const pts = Array.isArray(origPoints) ? origPoints : (reg && reg.points ? reg.points : []); // Sommets d'origine de la région.
		const estEau = estRegionEau(reg); // Un lac emmène tout lieu posé dans son polygone.
		const dejas = {}; // Index des lieux déjà collectés pour éviter un double déplacement.
		const lieuxEnfants = (etat.lieux || []).filter(function (l) { // Filtre les lieux rattachés.
			const nomReg = (l.region || "").trim(); // Région actuelle du lieu.
			if (nomReg === reg.nom) return true; // Suit toujours sa région de rattachement.
			if (!pointDansPolygone(l.x, l.y, pts)) return false; // Hors du polygone : ne suit pas.
			return estEau || nomReg === ""; // Un lac entraîne ses lieux dedans même si une terre est dessous.
		}).map(function (l) { // Mémorise la position d'origine de chaque lieu enfant.
			dejas[l.id] = true; // Marque ce lieu comme déjà pris en compte.
			return { lieu: l, origX: l.x, origY: l.y }; // Référence directe + coordonnées initiales.
		}); // Fin liste lieux enfants.
		lieuxEnfants.slice().forEach(function (le) { // Entraîne aussi les intérieurs/secrets rattachés à un parent déplacé.
			collecterEnfantsLieu(etat, le.lieu.id).forEach(function (enf) { // Descendants du lieu.
				if (!dejas[enf.lieu.id]) { // Évite d'ajouter deux fois un même descendant.
					dejas[enf.lieu.id] = true; // Marque comme pris en compte.
					lieuxEnfants.push(enf); // Ajoute à la liste des lieux déplacés.
				} // Fin test doublon.
			}); // Fin boucle descendants.
		}); // Fin propagation aux enfants de lieu_parent.
		const sousRegionsEnfantes = (etat.regions || []).filter(function (sr) { // Repère les éventuelles sous-régions entièrement contenues dedans.
			if (!sr || sr.id === reg.id || !Array.isArray(sr.points) || sr.points.length < 3) return false; // Ignore soi-même ou invalide.
			return sr.points.every(function (p) { return pointDansPolygone(p.x, p.y, pts); }); // Tous les sommets dedans.
		}).map(function (sr) { // Mémorise les sommets d'origine de chaque sous-région.
			return { region: sr, origPoints: copier(sr.points) }; // Référence directe + copie des sommets.
		}); // Fin liste sous-régions.
		return { lieuxEnfants: lieuxEnfants, sousRegionsEnfantes: sousRegionsEnfantes }; // Retourne les enfants collectés.
	} // Fin collecterEnfantsRegion.

	function appliquerDeplacementRegion(reg, origPoints, lieuxEnfants, sousRegionsEnfantes, dxPct, dyPct) { // Applique un décalage en % à une région et ses enfants.
		reg.points = origPoints.map(function (p) { // Décale tous les sommets de la région ensemble.
			return { x: arrondir1(p.x + dxPct), y: arrondir1(p.y + dyPct) }; // Garde la forme exacte.
		}); // Fin map sommets.
		lieuxEnfants.forEach(function (le) { // Décale chaque lieu enfant du même décalage.
			le.lieu.x = arrondir1(le.origX + dxPct); // Nouvelle coordonnée X du lieu.
			le.lieu.y = arrondir1(le.origY + dyPct); // Nouvelle coordonnée Y du lieu.
		}); // Fin boucle lieux enfants.
		sousRegionsEnfantes.forEach(function (sr) { // Décale chaque sous-région enfant du même décalage.
			sr.region.points = sr.origPoints.map(function (p) { // Décale ses sommets.
				return { x: arrondir1(p.x + dxPct), y: arrondir1(p.y + dyPct) }; // Même décalage que le parent.
			}); // Fin map sommets sous-région.
		}); // Fin boucle sous-régions.
	} // Fin appliquerDeplacementRegion.

	function deplacerRegionAvecEnfants(etat, regId, dxPct, dyPct) { // Déplace une région (terre ou lac) avec ses lieux et sous-régions.
		const reg = (etat.regions || []).find(function (r) { return r.id === regId; }); // Cherche la région cible.
		if (!reg || !Array.isArray(reg.points) || reg.points.length < 3) return null; // Sort si introuvable.
		const origPoints = copier(reg.points); // Sommets avant déplacement.
		const enfants = collecterEnfantsRegion(etat, reg, origPoints); // Collecte lieux et sous-régions.
		appliquerDeplacementRegion(reg, origPoints, enfants.lieuxEnfants, enfants.sousRegionsEnfantes, dxPct, dyPct); // Applique le décalage.
		(etat.lieux || []).forEach(function (l) { // Met à jour l'appartenance des lieux après déplacement.
			l.region = regionPourPoint(etat.regions, l.x, l.y); // Recalcule avec priorité aux eaux.
		}); // Fin recalcul lieux.
		return { region: reg, lieuxDeplaces: enfants.lieuxEnfants.length }; // Résumé utile pour les tests.
	} // Fin deplacerRegionAvecEnfants.

	function distancePixelsCarte(p1, p2) { // Calcule la distance en pixels de carte entre deux points en %.
		const dx = ((p1[0] - p2[0]) / 100) * MONDE_L; // Écart horizontal converti en pixels monde.
		const dy = ((p1[1] - p2[1]) / 100) * MONDE_H; // Écart vertical converti en pixels monde.
		return Math.hypot(dx, dy); // Renvoie la distance euclidienne en pixels de carte.
	} // Fin distancePixelsCarte.

	function projeterSurSegmentCarte(point, a, b) { // Projette un point sur un segment [a, b] et renvoie le point et la distance en px.
		const px = (point[0] / 100) * MONDE_L; // Coordonnée X du point en pixels monde.
		const py = (point[1] / 100) * MONDE_H; // Coordonnée Y du point en pixels monde.
		const ax = (a[0] / 100) * MONDE_L; // Coordonnée X de début du segment en pixels.
		const ay = (a[1] / 100) * MONDE_H; // Coordonnée Y de début du segment en pixels.
		const bx = (b[0] / 100) * MONDE_L; // Coordonnée X de fin du segment en pixels.
		const by = (b[1] / 100) * MONDE_H; // Coordonnée Y de fin du segment en pixels.
		const abx = bx - ax; // Vecteur segment en X.
		const aby = by - ay; // Vecteur segment en Y.
		const len2 = abx * abx + aby * aby; // Longueur au carré du segment.
		const u = len2 > 0 ? borner(((px - ax) * abx + (py - ay) * aby) / len2, 0, 1) : 0; // Facteur d'avancement borné sur le segment.
		const projX = ax + u * abx; // X projeté en pixels monde.
		const projY = ay + u * aby; // Y projeté en pixels monde.
		return { // Renvoie la projection et la distance.
			point: [arrondir1((projX / MONDE_L) * 100), arrondir1((projY / MONDE_H) * 100)], // Point projeté en % arrondi.
			distance: Math.hypot(px - projX, py - projY), // Distance en pixels entre le point et sa projection.
			u: u // Position relative sur le segment (0 à 1).
		}; // Fin objet projection.
	} // Fin projeterSurSegmentCarte.

	function chercherAimantRiviere(point, traits, rayonPx) { // Cherche le point d'une rivière libre existante le plus proche dans le rayon d'aimantation.
		const rayon = typeof rayonPx === "number" ? rayonPx : RAYON_AIMANT_PX; // Utilise le rayon par défaut si non précisé.
		if (!Array.isArray(point) || !Array.isArray(traits)) return null; // Sort si les données sont invalides.
		let meilleur = null; // Meilleure cible trouvée jusqu'ici.
		for (let i = 0; i < traits.length; i++) { // Parcourt tous les traits existants.
			const t = traits[i]; // Trait courant.
			if (!t || t.genre !== "riviere" || t.mode !== "libre" || !Array.isArray(t.points) || t.points.length < 2) continue; // Ignore les routes et traits sans points.
			const pts = t.points; // Points de la rivière existante.
			const dDebut = distancePixelsCarte(point, pts[0]); // Distance au point de départ de la rivière.
			const dFin = distancePixelsCarte(point, pts[pts.length - 1]); // Distance au point d'arrivée de la rivière.
			let cibleTrait = null; // Meilleure accroche sur cette rivière.
			if (dDebut <= rayon || dFin <= rayon) { // Privilégie les extrémités pour permettre la fusion bout à bout.
				const prendreDebut = dDebut <= dFin; // Choisit l'extrémité la plus proche.
				const ptExt = prendreDebut ? pts[0] : pts[pts.length - 1]; // Coordonnées exactes de l'extrémité.
				cibleTrait = { // Cible d'extrémité trouvée.
					trait: t, // Rivière cible.
					point: [ptExt[0], ptExt[1]], // Copie exacte du point d'accroche.
					extremite: prendreDebut ? "debut" : "fin", // Indique quel bout est touché.
					distance: prendreDebut ? dDebut : dFin // Distance en pixels.
				}; // Fin cible extrémité.
			} else { // Sinon cherche sur le milieu de la rivière (confluence).
				for (let j = 0; j < pts.length - 1; j++) { // Parcourt chaque segment de la rivière.
					const proj = projeterSurSegmentCarte(point, pts[j], pts[j + 1]); // Projette le point sur le segment.
					if (proj.distance <= rayon && (!cibleTrait || proj.distance < cibleTrait.distance)) { // Retient la projection la plus proche.
						cibleTrait = { // Cible de milieu trouvée.
							trait: t, // Rivière cible.
							point: proj.point, // Point exact sur le tracé de la rivière.
							extremite: "milieu", // Indique une confluence au milieu.
							distance: proj.distance // Distance en pixels.
						}; // Fin cible milieu.
					} // Fin test distance segment.
				} // Fin boucle segments.
			} // Fin test extrémité ou milieu.
			if (cibleTrait && (!meilleur || cibleTrait.distance < meilleur.distance)) { // Compare avec la meilleure cible globale.
				meilleur = cibleTrait; // Met à jour la meilleure cible.
			} // Fin mise à jour meilleur.
		} // Fin boucle traits.
		return meilleur; // Renvoie la cible trouvée ou null.
	} // Fin chercherAimantRiviere.

	function fusionnerListesRiviere(a, boutA, b, boutB) { // Fusionne deux listes de points bout à bout en gardant une continuité de tracé.
		const copieA = a.map(function (p) { return [p[0], p[1]]; }); // Copie indépendante du premier tracé.
		const copieB = b.map(function (p) { return [p[0], p[1]]; }); // Copie indépendante du second tracé.
		if (boutA === "fin" && boutB === "debut") return copieA.concat(copieB.slice(1)); // Fin de A reliée au début de B.
		if (boutA === "debut" && boutB === "fin") return copieB.concat(copieA.slice(1)); // Fin de B reliée au début de A.
		if (boutA === "debut" && boutB === "debut") return copieB.reverse().concat(copieA.slice(1)); // Deux débuts reliés : inverse B.
		return copieA.concat(copieB.reverse().slice(1)); // Deux fins reliées : inverse B.
	} // Fin fusionnerListesRiviere.

	function simplifierPoints(points, ecartPx) { // Garde seulement les points utiles à la forme d'un tracé (méthode Douglas-Peucker).
		if (points.length <= 2) return points.slice(); // Rien à enlever.
		const a = extrairePointEnPct(points[0]), b = extrairePointEnPct(points[points.length - 1]); // Les deux bouts en pixels.
		const ux = b[0] - a[0], uy = b[1] - a[1], carre = ux * ux + uy * uy || 1; // Ligne droite entre les bouts.
		let loin = 0, place = 0; // Point le plus écarté de cette ligne.
		for (let i = 1; i < points.length - 1; i += 1) { // Regarde chaque point du milieu.
			const q = extrairePointEnPct(points[i]); // Point en pixels.
			const k = Math.max(0, Math.min(1, ((q[0] - a[0]) * ux + (q[1] - a[1]) * uy) / carre)); // Projection sur la ligne.
			const d = Math.hypot(q[0] - a[0] - k * ux, q[1] - a[1] - k * uy); // Écart à la ligne.
			if (d > loin) { loin = d; place = i; } // Retient le plus grand écart.
		} // Fin recherche.
		if (loin <= ecartPx) return [points[0], points[points.length - 1]]; // Presque droit : les deux bouts suffisent.
		return simplifierPoints(points.slice(0, place + 1), ecartPx).slice(0, -1).concat(simplifierPoints(points.slice(place), ecartPx)); // Recommence de chaque côté.
	} // Fin simplifierPoints.

	function unirOuAjouterTraitLibre(traits, genre, pointsBruts, options) { // Ajoute un tracé libre, avec aimantation et fusion si c'est une rivière.
		const opts = options || {}; // Options éventuelles (rayon, création d'id, callback de modification).
		const creerId = typeof opts.creerId === "function" ? opts.creerId : function () { return nouvelId("trait"); }; // Générateur d'id.
		const surModif = typeof opts.surModificationTrait === "function" ? opts.surModificationTrait : function () {}; // Hook après modification d'un trait existant.
		const pts = pointsBruts.map(function (p) { return [p[0], p[1]]; }); // Copie des points du nouveau tracé.
		if (genre !== "riviere") { // Les routes ne s'aimantent pas et ne fusionnent jamais.
			const route = { id: creerId(), genre: genre, mode: "libre", de: "", vers: "", points: pts, importance: normaliserImportanceRoute(opts.importance) }; // Crée le trait route avec son importance.
			traits.push(route); // Ajoute la route à la liste.
			return { trait: route, fusionne: false, confluence: false }; // Renvoie le résultat sans fusion.
		} // Fin cas non rivière.
		const cibleDebut = chercherAimantRiviere(pts[0], traits, opts.rayonPx); // Cherche une aimantation au point de départ.
		if (cibleDebut) pts[0] = [cibleDebut.point[0], cibleDebut.point[1]]; // Accroche le début exactement sur la rivière cible.
		const cibleFin = chercherAimantRiviere(pts[pts.length - 1], traits, opts.rayonPx); // Cherche une aimantation au point d'arrivée.
		if (cibleFin) pts[pts.length - 1] = [cibleFin.point[0], cibleFin.point[1]]; // Accroche la fin exactement sur la rivière cible.
		const fusionDebut = Boolean(cibleDebut && (cibleDebut.extremite === "debut" || cibleDebut.extremite === "fin")); // Bout à bout au début.
		const fusionFin = Boolean(cibleFin && (cibleFin.extremite === "debut" || cibleFin.extremite === "fin")); // Bout à bout à la fin.
		if (!fusionDebut && !fusionFin) { // Aucun raccord bout à bout : garde un tracé séparé (ou affluent en confluence).
			const riv = { id: creerId(), genre: "riviere", mode: "libre", de: "", vers: "", points: pts, largeur: normaliserLargeurRiviere(opts.largeur) }; // Crée la nouvelle rivière.
			traits.push(riv); // Ajoute la rivière à la liste.
			return { trait: riv, fusionne: false, confluence: Boolean(cibleDebut || cibleFin) }; // Indique si une confluence a eu lieu.
		} // Fin cas sans fusion.
		if (fusionDebut && fusionFin && cibleDebut.trait !== cibleFin.trait) { // Relie deux rivières distinctes bout à bout.
			const r1 = cibleDebut.trait; // Première rivière touchée.
			const r2 = cibleFin.trait; // Seconde rivière touchée.
			const pts1 = fusionnerListesRiviere(r1.points, cibleDebut.extremite, pts, "debut"); // Fusionne r1 avec le nouveau tracé.
			const boutInter = cibleDebut.extremite === "fin" ? "fin" : "debut"; // Repère où se trouve la fin du nouveau tracé après inversion éventuelle.
			const ptsFinal = fusionnerListesRiviere(pts1, boutInter, r2.points, cibleFin.extremite); // Fusionne le tout avec r2.
			const idx1 = traits.indexOf(r1); // Position de r1 (ancienneté).
			const idx2 = traits.indexOf(r2); // Position de r2 (ancienneté).
			const garde = idx1 <= idx2 ? r1 : r2; // Garde la rivière la plus ancienne (avec son nom éventuel).
			const retire = idx1 <= idx2 ? r2 : r1; // Retire la rivière la plus récente.
			garde.points = ptsFinal; // Met à jour les points de la rivière conservée.
			garde.largeur = largeurRivierePlusLarge(garde.largeur, retire.largeur); // Garde la largeur la plus grande des deux rivières.
			if (opts.largeur) garde.largeur = largeurRivierePlusLarge(garde.largeur, opts.largeur); // Prend aussi en compte le tracé reliant.
			const idxRetire = traits.indexOf(retire); // Index du trait à retirer.
			if (idxRetire >= 0) traits.splice(idxRetire, 1); // Supprime le trait absorbé.
			surModif(garde); // Signale la modification du trait conservé.
			return { trait: garde, fusionne: true, confluence: false }; // Renvoie la rivière unique fusionnée.
		} // Fin cas pont entre deux rivières.
		const cible = fusionDebut ? cibleDebut : cibleFin; // Rivière existante à prolonger.
		const boutNouveau = fusionDebut ? "debut" : "fin"; // Extrémité du nouveau tracé reliée.
		const rCible = cible.trait; // Référence de la rivière existante (la plus ancienne).
		rCible.points = fusionnerListesRiviere(rCible.points, cible.extremite, pts, boutNouveau); // Fusionne dans rCible en gardant son nom.
		rCible.largeur = opts.largeur ? largeurRivierePlusLarge(rCible.largeur, opts.largeur) : normaliserLargeurRiviere(rCible.largeur); // Garde la largeur la plus grande lors du prolongement.
		surModif(rCible); // Signale la modification de la rivière conservée.
		const autreConfluence = Boolean((fusionDebut && cibleFin && !fusionFin) || (fusionFin && cibleDebut && !fusionDebut)); // Confluence sur l'autre bout éventuel.
		return { trait: rCible, fusionne: true, confluence: autreConfluence }; // Renvoie la rivière fusionnée.
	} // Fin unirOuAjouterTraitLibre.

	function normaliserDonnees(src) { // Garantit une structure { titre, regions, lieux, traits } complète.
		const d = src && typeof src === "object" ? copier(src) : {}; // Copie de sécurité.
		const regions = Array.isArray(d.regions) ? d.regions.map(function (r, idx) { // Normalise chaque région.
			const pts = Array.isArray(r.points) ? r.points.map(function (p) { // Normalise chaque sommet.
				if (Array.isArray(p)) return { x: Number(p[0]) || 0, y: Number(p[1]) || 0 }; // Format tableau éventuel.
				return { x: typeof p.x === "number" ? p.x : 50, y: typeof p.y === "number" ? p.y : 50 }; // Format objet {x,y}.
			}) : []; // Fin points.
			const typeReg = r.type === "eau" ? "eau" : "terre"; // Type terre par défaut, ou eau pour lac/mer.
			return { // Objet région complet.
				id: String(r.id || nouvelId("region")), // Identifiant unique.
				nom: String(r.nom || (typeReg === "eau" ? "Étendue d'eau sans nom" : "Région sans nom")), // Nom de la région.
				type: typeReg, // Type terre ou eau.
				couleur: String(r.couleur || (typeReg === "eau" ? COULEUR_EAU_DEFAUT : COULEURS_REGIONS[idx % COULEURS_REGIONS.length])), // Couleur de frontière ou d'eau.
				description: String(r.description || ""), // Texte libre de la région.
				points: pts // Liste des sommets {x, y}.
			}; // Fin objet région.
		}) : []; // Liste normalisée des régions.
		const nomsRegions = {}; // Index des noms et ids de régions réelles.
		regions.forEach(function (r) { nomsRegions[r.nom] = r.nom; nomsRegions[r.id] = r.nom; }); // Enregistre nom et id.
		const lieux = Array.isArray(d.lieux) ? d.lieux.map(function (l) { // Normalise chaque lieu.
			const lx = typeof l.x === "number" ? l.x : 50; // Position horizontale en %.
			const ly = typeof l.y === "number" ? l.y : 50; // Position verticale en %.
			let surnomFinale = String(l.surnom || "").trim(); // Surnom libre éventuel du lieu.
			const regBrut = String(l.region || "").trim(); // Ancienne ou nouvelle valeur de région.
			let typeLieu = String(l.type || "").trim(); // Type explicite éventuel.
			let regFinale = nomsRegions[regBrut] || ""; // Garde si correspond à une vraie région.
			if (!regFinale) { // Si region n'est le nom d'aucune région de regions.
				if (!surnomFinale && regBrut) { // Migration : récupère l'ancien surnom stocké dans region.
					surnomFinale = regBrut; // Préserve le surnom d'origine sans rien perdre.
				} // Fin migration surnom.
				if (regBrut && !typeLieu) { // Préserve l'ancien type sans rien perdre.
					typeLieu = ANCIENS_TYPES_REGION[regBrut.toLowerCase()] || ""; // Convertit en type connu.
				} // Fin préservation type.
				regFinale = regionPourPoint(regions, lx, ly); // Calcule la région d'après la frontière.
			} // Fin calcul région.
			const nivBrut = Number(l.niveau); // Niveau d'affichage forcé éventuel (1 à 4).
			const nivFinale = (nivBrut >= 1 && nivBrut <= 4 && Math.floor(nivBrut) === nivBrut) ? nivBrut : null; // Garde seulement 1..4 entier.
			const etatBrut = String(l.etat_jeu || "").trim().toLowerCase(); // État d'avancement éventuel (fait / prevu / secret).
			const etatFinale = (etatBrut === "fait" || etatBrut === "prevu" || etatBrut === "secret") ? etatBrut : (typeLieu === "secret" ? "secret" : "prevu"); // Normalise l'état.
			const visibleJoueurFinale = typeof l.visible_joueur === "boolean" ? l.visible_joueur : (typeLieu !== "interieur" && typeLieu !== "secret" && etatFinale !== "secret"); // Visibilité sur la carte du joueur.
			return { // Objet lieu complet.
				id: String(l.id || ""), // Identifiant du lieu.
				nom: String(l.nom || "Lieu sans nom"), // Nom affiché.
				surnom: surnomFinale, // Surnom libre affiché sous le nom.
				x: lx, // Position horizontale en %.
				y: ly, // Position verticale en %.
				region: regFinale, // Nom de la région géographique.
				type: typeLieu, // Type explicite éventuel (sinon déduit automatiquement).
				lieu_parent: String(l.lieu_parent || "").trim(), // Id du lieu parent éventuel (pour intérieurs et détails).
				etat_jeu: etatFinale, // État du lieu : fait, prevu ou secret.
				visible_joueur: visibleJoueurFinale, // Indique si le joueur voit ce lieu sur sa carte.
				niveau: nivFinale, // Niveau forcé (1-4) ou null si automatique.
				role: String(l.role || ""), // Rôle dans l'histoire.
				details: String(l.details || ""), // Description détaillée.
				quartiers: Array.isArray(l.quartiers) ? l.quartiers.slice() : [], // Liste des quartiers.
				pnj: Array.isArray(l.pnj) ? l.pnj.slice() : [], // Liste des PNJ.
				evenements: Array.isArray(l.evenements) ? l.evenements.slice() : [], // Liste des événements du lieu.
				missions: Array.isArray(l.missions) ? l.missions.slice() : [], // Liste des missions liées au lieu.
				a_faire: Array.isArray(l.a_faire) ? l.a_faire.slice() : [], // Choses à faire dans le jeu pour ce lieu (« ✔ » devant = fini).
				icone: (ICONES_LIEU[l.icone] || TYPES_ICONES.indexOf(l.icone) !== -1) ? l.icone : "", // Dessin choisi (vide = celui du type).
				taille: (Number(l.taille) >= 0.5 && Number(l.taille) <= 2.5 && Number(l.taille) !== 1) ? Number(l.taille) : null, // Taille du dessin (vide = normale).
				danger: (Number(l.danger) >= 1 && Number(l.danger) <= 5) ? Math.round(Number(l.danger)) : null, // Danger de 1 à 5 (vide = sans danger).
				ambiance: String(l.ambiance || ""), // Ambiance ou climat du lieu.
				remarque: String(l.remarque || "") // Remarque pour Claude.
			}; // Fin objet lieu.
		}) : []; // Liste normalisée des lieux.
		const lieuxParId = {}; // Index interne des lieux par identifiant pour résoudre rapidement les extrémités des routes.
		lieux.forEach(function (l) { if (l.id) lieuxParId[l.id] = l; }); // Remplit l'index des lieux normalisés.
		const traits = Array.isArray(d.traits) ? d.traits.map(function (t) { // Normalise chaque trait.
			const dist = (typeof t.distance === "number" && !isNaN(t.distance) && t.distance >= 0) ? arrondir1(t.distance) : null; // Distance manuelle éventuelle en jours.
			const genre = t.genre === "riviere" ? "riviere" : "route"; // Genre route ou riviere.
			const ptsNorm = Array.isArray(t.points) ? t.points.map(function (p) { // Normalise les points de tracé libre ou points de passage d'une route cases.
				if (Array.isArray(p) && p.length >= 2) return [Number(p[0]) || 0, Number(p[1]) || 0]; // Paire [x, y] en %.
				if (p && typeof p === "object") return [Number(p.x) || 0, Number(p.y) || 0]; // Objet {x, y} converti en paire [x, y].
				return null; // Ignore un point mal formé.
			}).filter(Boolean) : []; // Conserve uniquement les paires valides.
			const obj = { // Objet trait complet.
				id: String(t.id || ""), // Identifiant du trait.
				genre: genre, // Genre route ou riviere.
				mode: t.mode === "libre" ? "libre" : "cases", // Mode cases ou libre.
				de: String(t.de || ""), // Lieu de départ si mode cases.
				vers: String(t.vers || ""), // Lieu d'arrivée si mode cases.
				points: ptsNorm, // Points de tracé libre ou points de passage entre deux lieux.
				distance: dist // Distance manuelle en jours ou null si calculée.
			}; // Fin objet trait.
			if (genre === "riviere") obj.largeur = normaliserLargeurRiviere(t.largeur); // Largeur rétrocompatible (fine par défaut).
			else obj.importance = normaliserImportanceRoute(t.importance); // Importance de la route ("grande", "chemin" ou "sentier").
			Object.defineProperty(obj, "_lieuxMap", { value: lieuxParId, enumerable: false, writable: true, configurable: true }); // Permet à opaciteRoute(trait, zoom) de résoudre ses lieux sans polluer le JSON.
			return obj; // Retourne le trait normalisé.
		}) : []; // Liste normalisée des traits.
		traits.forEach(function (tr) { // Attache la liste des traits sans polluer la sérialisation JSON.
			Object.defineProperty(tr, "_traitsListe", { value: traits, enumerable: false, writable: true, configurable: true }); // Permet à opaciteRoute de vérifier les routes qui repartent d'une étape.
		}); // Fin attachement _traitsListe.
		const contourBrut = Array.isArray(d.contour) && d.contour.length >= 3 ? d.contour : CONTOUR_DEFAUT; // Utilise le contour du JSON ou celui par défaut.
		const contour = contourBrut.map(function (p) { // Normalise chaque sommet du contour du monde.
			if (Array.isArray(p)) return { x: Number(p[0]) || 0, y: Number(p[1]) || 0 }; // Format tableau éventuel.
			return { x: typeof p.x === "number" ? p.x : 50, y: typeof p.y === "number" ? p.y : 50 }; // Format objet {x,y}.
		}); // Fin normalisation contour.
		const typesVisibles = Object.assign({}, TYPES_VISIBLES_DEFAUT); // Part des visibilités par défaut pour le mode jeu.
		if (d.types_visibles && typeof d.types_visibles === "object") { // Fusionne les réglages enregistrés s'ils existent.
			Object.keys(d.types_visibles).forEach(function (k) { // Parcourt chaque type enregistré.
				typesVisibles[k] = Boolean(d.types_visibles[k]); // Force en booléen.
			}); // Fin boucle réglages types.
		} // Fin fusion types_visibles.
		const couleursTypes = normaliserCouleursTypes(d.couleurs_types); // Table des couleurs par type de lieu.
		return { titre: String(d.titre || "Carte du Chapitre 1"), contour: contour, regions: regions, lieux: lieux, traits: traits, types_visibles: typesVisibles, couleurs_types: couleursTypes, decors: normaliserDecors(d.decors) }; // Retourne la structure propre.
	} // Fin normaliserDonnees.

	function devinerTypeLieu(l) { // Détermine le type d'un lieu (explicite ou déduit du nom/région/rôle).
		const explicite = String((l && l.type) || "").trim().toLowerCase(); // Type saisi s'il existe.
		if (explicite) return explicite; // Garde le type explicite.
		const txt = ((l.nom || "") + " " + (l.surnom || "") + " " + (l.region || "") + " " + (l.role || "")).toLowerCase(); // Texte combiné pour deviner.
		if (/capitale|citadelle/.test(txt)) return "capitale"; // Capitale.
		if (/cité|cite|\bville\b|hautegarde/.test(txt)) return "ville"; // Ville ou cité.
		if (/secret|caché|cache|coffre/.test(txt)) return "secret"; // Lieu secret ou coffre.
		if (/auberge|boulangerie|forge|chapelle|échoppe|echoppe|cabane|intérieur|interieur|atelier|guilde|basilique|taverne/.test(txt)) return "interieur"; // Intérieur nommé.
		if (/lieu-dit|lieu dit|ferme|hameau|étang|etang|collines/.test(txt)) return "lieu_dit"; // Petit lieu ou lieu-dit.
		if (/champs|moulin/.test(txt)) return "champs"; // Champs et moulin.
		if (/forêt|foret|bois|clairière|clairiere/.test(txt)) return "foret"; // Forêt ou bois.
		if (/pont|relais/.test(txt)) return "pont"; // Pont ou relais.
		if (/source/.test(txt)) return "source"; // Source.
		if (/camp/.test(txt)) return "camp"; // Camp.
		if (/montagne|colline|carrière|carriere/.test(txt)) return "montagne"; // Montagne ou collines.
		if (/marais|terres basses/.test(txt)) return "marais"; // Marais.
		if (/crypte|donjon|mine|puits|souterrain|catacombe|cachette/.test(txt)) return "donjon"; // Donjon ou souterrain.
		if (/rivière|riviere|gué|gue/.test(txt)) return "riviere"; // Rivière ou gué.
		if (/village|valcreux|pierrelune|vallée|vallee/.test(txt)) return "village"; // Village.
		if (/route|chemin|sentier/.test(txt)) return "route"; // Route.
		if (/secret|caché|cache/.test(txt)) return "secret"; // Lieu secret.
		return "inconnu"; // Type inconnu : pastille simple.
	} // Fin devinerTypeLieu.

	function tailleLieu(type) { // Taille automatique et statut majeur/petit d'après le type (sans réglage manuel).
		if (type === "capitale") return { rayon: 32, echelle: 1.45, majeur: true }; // Plus grande taille : capitale.
		if (type === "ville") return { rayon: 24, echelle: 1.2, majeur: true }; // Grande taille : ville / cité.
		if (type === "foret" || type === "montagne" || type === "champs" || type === "marais") return { rayon: 21, echelle: 1.05, majeur: false }; // Zones naturelles moyennes.
		if (type === "village" || type === "camp" || type === "donjon" || type === "pont") return { rayon: 17, echelle: 0.92, majeur: false }; // Lieux habités / bâtis moyens.
		if (type === "interieur") return { rayon: 8, echelle: 0.65, majeur: false }; // Petite pastille pour les intérieurs.
		return { rayon: 12, echelle: 0.78, majeur: false }; // Petits lieux (lieu_dit, source, rivière, route, secret, inconnu).
	} // Fin tailleLieu.

	function niveauLieu(l) { // Renvoie le niveau GTA (1 à 4) d'un lieu : forcé ou déduit de son type.
		const force = l && Number(l.niveau); // Lit le niveau forcé s'il existe.
		if (force >= 1 && force <= 4 && Math.floor(force) === force) return force; // Applique le niveau forcé (1-4).
		const type = devinerTypeLieu(l); // Détermine le type du lieu.
		if (type === "capitale" || type === "ville") return 2; // Niveau 2 : capitales et villes.
		if (type === "village" || type === "camp" || type === "pont" || type === "donjon") return 3; // Niveau 3 : villages, camps, ponts, forts.
		return 4; // Niveau 4 : petits lieux (forêt, montagne, champs, marais, source, secret, inconnu...).
	} // Fin niveauLieu.

	function seuilZoomNiveau(niveau) { // Renvoie le seuil de zoom minimal pour afficher la case et le nom d'un niveau.
		if (niveau <= 1) return 0; // Niveau 1 : visible dès la vue la plus large.
		if (niveau === 2) return ZOOM_SEUIL_NIVEAU_2; // Niveau 2 : dès zoom ~0,45.
		if (niveau === 3) return ZOOM_SEUIL_NIVEAU_3; // Niveau 3 : dès zoom ~0,75.
		return ZOOM_SEUIL_NIVEAU_4; // Niveau 4 : dès zoom ~1,1.
	} // Fin seuilZoomNiveau.

	function lieuEstVisibleDetail(l, zoom) { // Indique si un lieu affiche sa case et son nom au zoom donné.
		return zoom >= seuilZoomNiveau(niveauLieu(l)); // Vrai si le zoom atteint ou dépasse le seuil du niveau.
	} // Fin lieuEstVisibleDetail.

	function opaciteNomRegion(zoom, opaciteBase) { // Calcule l'opacité du nom de région avec fondu à l'approche.
		const base = typeof opaciteBase === "number" ? opaciteBase : 0.88; // Opacité nominale en vue large.
		if (zoom <= ZOOM_SEUIL_REGION_DEBUT) return base; // Pleinement visible avant le début du fondu.
		if (zoom >= ZOOM_SEUIL_REGION_FIN) return 0; // Invisible au-delà du seuil de disparition.
		const prog = (zoom - ZOOM_SEUIL_REGION_DEBUT) / (ZOOM_SEUIL_REGION_FIN - ZOOM_SEUIL_REGION_DEBUT); // Progression du fondu.
		return Math.max(0, Math.min(base, base * (1 - prog))); // Fondu linéaire jusqu'à 0.
	} // Fin opaciteNomRegion.

	function signatureSeuilsZoom(zoom) { // Résume les paliers de zoom (lieux et routes visibles) pour recalculer noms et rognages.
		return (zoom >= ZOOM_SEUIL_NIVEAU_2 ? "L2" : "") + // Palier villes (0,45).
			(zoom > 0.46 ? "R1" : "") + // Début visibilité grandes routes (> 0,46).
			(zoom >= 0.6 ? "R1F" : "") + // Grandes routes pleinement visibles (0,60).
			(zoom >= ZOOM_SEUIL_NIVEAU_3 ? "L3" : "") + // Palier villages et ponts (0,75).
			(zoom > 0.76 ? "R2" : "") + // Début visibilité chemins (> 0,76).
			(zoom >= 0.9 ? "R2F" : "") + // Chemins pleinement visibles (0,90).
			(zoom >= ZOOM_SEUIL_NIVEAU_4 ? "L4" : "") + // Palier petits lieux (1,10).
			(zoom > 1.11 ? "R3" : "") + // Début visibilité sentiers (> 1,11).
			(zoom >= 1.25 ? "R3F" : ""); // Sentiers pleinement visibles (1,25).
	} // Fin signatureSeuilsZoom.

	function lieuEstDetaille(l) { // Indique si un lieu a déjà des détails (style B : régions sans détails restent discrètes).
		if (!l) return false; // Sécurité.
		return Boolean((l.role || "").trim() || (l.details || "").trim() || (l.quartiers && l.quartiers.length) || (l.pnj && l.pnj.length) || (l.evenements && l.evenements.length)); // Au moins un détail renseigné.
	} // Fin lieuEstDetaille.

	function detecterCollisions(lieux) { // Repère les paires de lieux qui se touchent sur la carte.
		const paires = []; // Liste des paires en collision.
		const ids = {}; // Dictionnaire des ids concernés.
		for (let i = 0; i < lieux.length; i++) { // Parcourt chaque lieu.
			const a = lieux[i]; // Premier lieu.
			if (a.lieu_parent) continue; // Les intérieurs/secrets rattachés à un parent ne déclenchent pas d'alerte de collision.
			const ra = tailleLieu(devinerTypeLieu(a)).rayon; // Rayon automatique de a.
			const ax = (a.x / 100) * MONDE_L; // Position X monde de a.
			const ay = (a.y / 100) * MONDE_H; // Position Y monde de a.
			for (let j = i + 1; j < lieux.length; j++) { // Compare aux suivants.
				const b = lieux[j]; // Second lieu.
				if (b.lieu_parent) continue; // Ignore les lieux rattachés à un parent.
				const rb = tailleLieu(devinerTypeLieu(b)).rayon; // Rayon automatique de b.
				const bx = (b.x / 100) * MONDE_L; // Position X monde de b.
				const by = (b.y / 100) * MONDE_H; // Position Y monde de b.
				if (Math.hypot(ax - bx, ay - by) < ra + rb + 6) { // Se touchent ou se chevauchent.
					paires.push([a, b]); // Enregistre la paire.
					ids[a.id] = true; // Marque a.
					ids[b.id] = true; // Marque b.
				} // Fin test distance.
			} // Fin boucle j.
		} // Fin boucle i.
		return { paires: paires, ids: ids }; // Renvoie paires et index.
	} // Fin detecterCollisions.

	function svgMaison(x, y, coulToit) { // Dessine une petite maison façon fenetre_carte.gd.
		const toit = coulToit || PALETTE.toits; // Couleur du toit.
		return '<rect x="' + (x - 9) + '" y="' + (y - 4) + '" width="18" height="11" fill="' + PALETTE.mur + '" stroke="' + PALETTE.encre + '" stroke-width="1.5"/>' + // Mur.
			'<polygon points="' + (x - 11) + ',' + (y - 4) + ' ' + x + ',' + (y - 13) + ' ' + (x + 11) + ',' + (y - 4) + '" fill="' + toit + '" stroke="' + PALETTE.encre + '" stroke-width="1.5" stroke-linejoin="round"/>'; // Toit.
	} // Fin svgMaison.

	const ECART_POIGNEE_LARGEUR = 24; // Écart à l'écran entre la berge et la poignée de largeur d'une rivière.
	const TRAIT_ICONE = ' stroke="' + PALETTE.encre + '" stroke-width="1.5" stroke-linejoin="round" stroke-linecap="round"'; // Contour à l'encre commun à tous les petits dessins.
	function formeIcone(d, couleur) { return '<path d="' + d + '" fill="' + (couleur || "none") + '"' + TRAIT_ICONE + '/>'; } // Dessine une forme à l'encre, remplie ou non.
	const ICONES_LIEU = { // Dessins que l'on peut choisir pour un lieu, en plus de ceux des types : [nom, dessin centré en (0, 0)].
		temple: ["Temple", formeIcone("M-13,10 H13 V6 H-13 Z", PALETTE.pierre) + formeIcone("M-10,6 V-6 M-3,6 V-6 M4,6 V-6 M10,6 V-6") + formeIcone("M-14,-6 L0,-17 L14,-6 Z", PALETTE.mur)], // Colonnes et fronton.
		academie: ["Académie", formeIcone("M-12,10 V-4 H12 V10 Z", PALETTE.mur) + formeIcone("M-7,-4 A7,8 0 0,1 7,-4 Z", PALETTE.riviere) + formeIcone("M0,-12 V-19 L6,-16.5 L0,-14.5", PALETTE.ble) + formeIcone("M-3,10 V3 H3 V10 Z", PALETTE.encre)], // Dôme bleu et fanion.
		arene: ["Arène", formeIcone("M-16,-4 V5 A16,8 0 0,0 16,5 V-4", PALETTE.mur) + formeIcone("M-16,-4 A16,8 0 1,0 16,-4 A16,8 0 1,0 -16,-4 Z", PALETTE.ble) + formeIcone("M-9,9 V3 M0,11 V5 M9,9 V3")], // Grand cirque ovale.
		port: ["Port", formeIcone("M0,-14 V10 M-6,-8 H6 M-11,2 A11,10 0 0,0 11,2 M-13,5 L-11,1 L-7,4 M13,5 L11,1 L7,4") + formeIcone("M-2.5,-15 a2.5,2.5 0 1,0 5,0 a2.5,2.5 0 1,0 -5,0", PALETTE.mur)], // Ancre.
		tour: ["Tour", formeIcone("M-6,10 L-5,-10 H5 L6,10 Z", PALETTE.pierre) + formeIcone("M-8,-10 L0,-20 L8,-10 Z", PALETTE.toits) + formeIcone("M0,-4 V0")], // Haute tour.
		tour_brisee: ["Tour brisée", formeIcone("M-7,10 L-6,-9 L-2,-5 L1,-13 L4,-6 L5,-8 L7,10 Z", PALETTE.pierre) + formeIcone("M10,10 l4,-3 l3,3 Z", PALETTE.pierre)], // Tour cassée et éboulis.
		fort: ["Fort", formeIcone("M-15,10 V-6 H-11 V-9 H-7 V-6 H-2 V-9 H2 V-6 H7 V-9 H11 V-6 H15 V10 Z", PALETTE.pierre) + formeIcone("M-4,10 V4 A4,4 0 0,1 4,4 V10 Z", PALETTE.encre)], // Muraille crénelée.
		mine: ["Mine", formeIcone("M-15,10 L-5,-12 L3,-5 L8,-11 L16,10 Z", PALETTE.pierre) + formeIcone("M-5,10 V2 H5 V10 Z", PALETTE.encre) + formeIcone("M-7,2 H7")], // Entrée dans la montagne.
		auberge: ["Auberge", formeIcone("M-11,10 V-3 H9 V10 Z", PALETTE.mur) + formeIcone("M-14,-3 L-1,-14 L12,-3 Z", PALETTE.toits) + formeIcone("M9,0 H16 V7 H11", PALETTE.ble)], // Maison à enseigne.
		grotte: ["Grotte", formeIcone("M-15,10 C-15,-8 -7,-13 0,-12 C9,-13 15,-6 15,10 Z", PALETTE.pierre) + formeIcone("M-6,10 C-6,0 -3,-3 0,-3 C4,-3 6,1 6,10 Z", PALETTE.encre)], // Trou sombre dans la roche.
		cimetiere: ["Cimetière", formeIcone("M-13,10 V1 A4,4 0 0,1 -5,1 V10 Z", PALETTE.pierre) + formeIcone("M5,10 V1 A4,4 0 0,1 13,1 V10 Z", PALETTE.pierre) + formeIcone("M0,10 V-13 M-5,-7 H5")], // Tombes et croix.
		cristal: ["Cristaux", formeIcone("M-3,10 L-7,-4 L-1,-18 L5,-4 L3,10 Z", "#8fd0d8") + formeIcone("M4,10 L9,-3 L13,3 L11,10 Z", "#8fd0d8") + formeIcone("M-6,10 L-13,2 L-10,-2 L-5,4 Z", "#8fd0d8")], // Cristaux bleus.
		breche: ["Brèche", formeIcone("M-2,-19 L5,-6 L2,-4 L8,6 L1,15 L-5,5 L-2,3 L-8,-6 Z", "#b3202a") + formeIcone("M-12,-8 L-9,-5 M12,-9 L9,-5 M-13,8 L-9,6 M13,9 L9,7")], // Faille rouge.
		ruines: ["Ruines", formeIcone("M-13,10 V-7 L-8,-10 V10 Z", PALETTE.pierre) + formeIcone("M-2,10 V-1 L3,-4 V10 Z", PALETTE.pierre) + formeIcone("M9,10 V-12 H14 V10 Z", PALETTE.pierre) + formeIcone("M-16,10 H17")], // Colonnes cassées.
		arbre_sacre: ["Arbre sacré", formeIcone("M-3,11 C-1,4 -1,0 -2,-3 H3 C2,0 2,5 5,11 Z", PALETTE.route) + formeIcone("M-14,-5 C-15,-13 -6,-19 0,-18 C8,-20 16,-13 14,-5 C9,0 -9,0 -14,-5 Z", PALETTE.arbres)], // Grand arbre.
		phare: ["Phare", formeIcone("M-5,11 L-3,-9 H3 L5,11 Z", PALETTE.mur) + formeIcone("M-4,-9 V-14 H4 V-9 Z", PALETTE.ble) + formeIcone("M-5,-14 L0,-19 L5,-14 Z", PALETTE.toits) + formeIcone("M8,-13 L16,-16 M8,-10 L16,-8 M-8,-13 L-16,-16 M-8,-10 L-16,-8")], // Phare allumé.
		volcan: ["Volcan", formeIcone("M-17,10 L-5,-9 H5 L17,10 Z", PALETTE.pierre) + formeIcone("M-5,-9 L-2,-2 L0,-6 L3,1 L5,-9 Z", "#d0542c") + formeIcone("M-2,-13 C-6,-17 1,-18 -1,-22")] // Volcan fumant.
	}; // Fin ICONES_LIEU.
	const TYPES_ICONES = ["capitale", "ville", "village", "foret", "montagne", "source", "pont", "camp", "champs", "marais", "donjon", "secret", "interieur", "route", "lieu_dit"]; // Dessins des types que l'on peut aussi choisir à la main.
	const DECORS_CARTE = { // Décors à poser librement sur la carte : [nom, dessin centré en (0, 0)].
		texte: ["Texte libre", ""], // Seulement un texte écrit sur la carte.
		idee: ["📌 Mon idée (privée)", formeIcone("M-9,-10 H9 V5 L4,10 H-9 Z", "#ffe27a") + formeIcone("M4,10 V5 H9") + formeIcone("M-5,-5 H5 M-5,-1 H5 M-5,3 H1")], // Petit papier jaune, visible seulement en Modification.
		dragon: ["Dragon", formeIcone("M-20,6 C-12,10 -6,8 -2,2 C-8,-2 -10,-10 -18,-12 C-10,-16 0,-12 3,-4 C6,-12 12,-17 20,-16 C14,-12 13,-6 10,-1 C16,-3 20,0 22,5 C17,4 14,6 12,10 C6,14 -8,14 -20,6 Z", "#8d3b2c") + '<circle cx="17" cy="3" r="1.2" fill="' + PALETTE.parcheminCentre + '"/>'], // Dragon volant.
		serpent: ["Serpent de mer", formeIcone("M-22,8 C-22,-3 -12,-3 -12,8 M-8,8 C-8,-6 4,-6 4,8 M9,8 V-6 C9,-13 18,-13 20,-7 L13,-6 V8", "#5f8f7a") + formeIcone("M-25,10 H24")], // Deux bosses et une tête.
		navire: ["Navire", formeIcone("M-16,5 H16 L11,13 H-11 Z", PALETTE.route) + formeIcone("M0,5 V-18") + formeIcone("M2,-16 C13,-12 13,-3 2,1 Z", PALETTE.parcheminCentre) + formeIcone("M-2,-13 C-11,-10 -11,-3 -2,1 Z", PALETTE.parcheminCentre)], // Voilier.
		crane: ["Crâne (danger)", formeIcone("M-11,-3 A11,11 0 1,1 11,-3 C11,2 7,3 6,5 V11 H-6 V5 C-7,3 -11,2 -11,-3 Z", PALETTE.parcheminCentre) + '<circle cx="-4.5" cy="-2" r="3" fill="' + PALETTE.encre + '"/><circle cx="4.5" cy="-2" r="3" fill="' + PALETTE.encre + '"/>' + formeIcone("M-2,11 V7 M2,11 V7")], // Tête de mort.
		drapeau: ["Drapeau", formeIcone("M-6,13 V-17") + formeIcone("M-6,-17 C0,-21 6,-12 13,-16 V-5 C6,-1 0,-10 -6,-6 Z", PALETTE.toits)], // Bannière rouge.
		epees: ["Bataille", formeIcone("M-12,-13 L9,9 M12,-13 L-9,9") + formeIcone("M4,12 L12,4 M-4,12 L-12,4") + formeIcone("M9,9 L13,13 M-9,9 L-13,13")], // Épées croisées.
		rose: ["Rose des vents", formeIcone("M0,-22 L5,-5 L22,0 L5,5 L0,22 L-5,5 L-22,0 L-5,-5 Z", PALETTE.ble) + formeIcone("M0,-22 V22 M-22,0 H22") + '<text x="0" y="-25" text-anchor="middle" font-size="10" font-weight="700" fill="' + PALETTE.encre + '">N</text>'], // Points cardinaux.
		troupeau: ["Troupeau", formeIcone("M-14,2 a6,4.5 0 1,0 12,0 a6,4.5 0 1,0 -12,0 M3,6 a6,4.5 0 1,0 12,0 a6,4.5 0 1,0 -12,0", PALETTE.parcheminCentre) + formeIcone("M-12,6 V10 M-5,6 V10 M5,10 V14 M12,10 V14")], // Deux moutons.
		caravane: ["Caravane", formeIcone("M-13,4 V-4 C-13,-13 9,-13 9,-4 V4 Z", PALETTE.parcheminCentre) + formeIcone("M9,2 L17,0") + formeIcone("M-12,7 a4,4 0 1,0 8,0 a4,4 0 1,0 -8,0 M1,7 a4,4 0 1,0 8,0 a4,4 0 1,0 -8,0", PALETTE.route)], // Chariot bâché.
		oeil: ["Œil mystérieux", formeIcone("M-18,0 Q0,-15 18,0 Q0,15 -18,0 Z", PALETTE.parcheminCentre) + formeIcone("M-6,0 a6,6 0 1,0 12,0 a6,6 0 1,0 -12,0", PALETTE.ble) + '<circle r="2.3" fill="' + PALETTE.encre + '"/>'] // Œil doré.
	}; // Fin DECORS_CARTE.
	Object.keys(ICONES_LIEU).forEach(function (k) { if (!DECORS_CARTE[k]) DECORS_CARTE[k] = ICONES_LIEU[k]; }); // Les dessins de lieux servent aussi de décors.

	function normaliserDecors(liste) { // Garde une liste propre de décors posés sur la carte.
		return (Array.isArray(liste) ? liste : []).filter(function (o) { return o && DECORS_CARTE[o.sorte]; }).map(function (o) { // Ignore les décors inconnus.
			return { id: String(o.id || nouvelId("decor")), sorte: o.sorte, x: Number(o.x) || 0, y: Number(o.y) || 0, taille: Math.min(4, Math.max(0.5, Number(o.taille) || 1)), texte: String(o.texte || "") }; // Décor complet.
		}); // Fin map.
	} // Fin normaliserDecors.

	function echelleLieu(l, echelle) { return echelle * (l && l.taille ? l.taille : 1); } // Applique la taille choisie au dessin d'un lieu.
	function dessinLieu(l) { return (l && l.icone) || devinerTypeLieu(l); } // Dessin choisi à la main, sinon celui du type.
	function apercuDessin(svg) { return '<svg viewBox="-27 -27 54 54" width="34" height="34" aria-hidden="true">' + svg + '</svg>'; } // Petite image d'un dessin pour les boutons.

	function svgIconeLieuParchemin(type) { // Renvoie le dessin SVG centré en (0, 0) pour un type de lieu (couleurs parchemin inchangées).
		if (ICONES_LIEU[type]) return ICONES_LIEU[type][1]; // Dessin choisi à la main.
		if (type === "village") { // Trois petites maisons (comme Valcreux).
			return svgMaison(-5, -6) + svgMaison(9, 1) + svgMaison(-4, 8); // Maisons du village.
		} // Fin village.
		if (type === "ville") { // Plusieurs maisons et un beffroi central.
			return svgMaison(-11, -5) + svgMaison(10, -5) + svgMaison(-9, 8) + svgMaison(9, 8) +
				'<rect x="-5" y="-12" width="10" height="20" fill="' + PALETTE.mur + '" stroke="' + PALETTE.encre + '" stroke-width="1.5"/>' +
				'<polygon points="-7,-12 0,-21 7,-12" fill="' + PALETTE.toits + '" stroke="' + PALETTE.encre + '" stroke-width="1.5"/>';
		} // Fin ville.
		if (type === "capitale") { // Château fortifié + maisons autour.
			return svgMaison(-16, 8) + svgMaison(16, 8) +
				'<rect x="-14" y="-6" width="28" height="16" fill="' + PALETTE.mur + '" stroke="' + PALETTE.encre + '" stroke-width="1.6"/>' + // Rempart central.
				'<rect x="-17" y="-13" width="8" height="23" fill="' + PALETTE.mur + '" stroke="' + PALETTE.encre + '" stroke-width="1.5"/>' + // Tour gauche.
				'<polygon points="-19,-13 -13,-22 -7,-13" fill="' + PALETTE.toits + '" stroke="' + PALETTE.encre + '" stroke-width="1.5"/>' + // Toit tour gauche.
				'<rect x="9" y="-13" width="8" height="23" fill="' + PALETTE.mur + '" stroke="' + PALETTE.encre + '" stroke-width="1.5"/>' + // Tour droite.
				'<polygon points="7,-13 13,-22 19,-13" fill="' + PALETTE.toits + '" stroke="' + PALETTE.encre + '" stroke-width="1.5"/>' + // Toit tour droite.
				'<rect x="-6" y="-18" width="12" height="28" fill="' + PALETTE.mur + '" stroke="' + PALETTE.encre + '" stroke-width="1.6"/>' + // Donjon central.
				'<polygon points="-8,-18 0,-28 8,-18" fill="' + PALETTE.toits + '" stroke="' + PALETTE.encre + '" stroke-width="1.6"/>' + // Toit donjon.
				'<path d="M-3,10 L-3,2 A3,3 0 0,1 3,2 L3,10 Z" fill="' + PALETTE.encre + '"/>'; // Porte du château.
		} // Fin capitale.
		if (type === "foret") { // Groupe de grands arbres verts cerclés d'encre (comme La Lisière).
			return [[-10, -4, 7.5], [2, -10, 8], [12, -2, 7.5], [-3, 5, 8], [9, 8, 7]].map(function (a) {
				return '<circle cx="' + a[0] + '" cy="' + a[1] + '" r="' + a[2] + '" fill="' + PALETTE.arbres + '" stroke="' + PALETTE.encre + '" stroke-width="1.5"/>';
			}).join("");
		} // Fin foret.
		if (type === "champs") { // Champ doré et moulin à vent.
			return '<ellipse cx="-5" cy="3" rx="14" ry="9.5" fill="' + PALETTE.ble + '" stroke="' + PALETTE.encre + '" stroke-width="1.3"/>' +
				'<line x1="-11" y1="5" x2="-10" y2="-1" stroke="' + PALETTE.encre + '" stroke-width="1.1"/>' +
				'<line x1="-5" y1="6" x2="-4" y2="0" stroke="' + PALETTE.encre + '" stroke-width="1.1"/>' +
				'<line x1="1" y1="5" x2="2" y2="-1" stroke="' + PALETTE.encre + '" stroke-width="1.1"/>' +
				'<rect x="7" y="-6" width="8" height="11" fill="' + PALETTE.mur + '" stroke="' + PALETTE.encre + '" stroke-width="1.3"/>' +
				'<polygon points="6,-6 11,-12 16,-6" fill="' + PALETTE.toits + '" stroke="' + PALETTE.encre + '" stroke-width="1.2"/>' +
				'<line x1="5" y1="-11" x2="17" y2="1" stroke="' + PALETTE.encre + '" stroke-width="1.4"/>' +
				'<line x1="5" y1="1" x2="17" y2="-11" stroke="' + PALETTE.encre + '" stroke-width="1.4"/>';
		} // Fin champs.
		if (type === "riviere") { // Ruban bleu qui serpente.
			return '<path d="M-16,-10 Q-4,-14 0,-2 T16,10" fill="none" stroke="' + PALETTE.encre + '" stroke-width="9" stroke-linecap="round"/>' +
				'<path d="M-16,-10 Q-4,-14 0,-2 T16,10" fill="none" stroke="' + PALETTE.riviere + '" stroke-width="6" stroke-linecap="round"/>';
		} // Fin riviere.
		if (type === "montagne") { // Trois sommets rocheux.
			return '<polygon points="-16,10 -6,-9 4,10" fill="' + PALETTE.pierre + '" stroke="' + PALETTE.encre + '" stroke-width="1.5" stroke-linejoin="round"/>' +
				'<polygon points="-2,10 9,-7 18,10" fill="' + PALETTE.pierre + '" stroke="' + PALETTE.encre + '" stroke-width="1.5" stroke-linejoin="round"/>' +
				'<polygon points="-9,11 2,-14 13,11" fill="' + PALETTE.pierre + '" stroke="' + PALETTE.encre + '" stroke-width="1.6" stroke-linejoin="round"/>' +
				'<polygon points="-2,-5 2,-14 6,-5 2,-7" fill="' + PALETTE.parcheminCentre + '"/>';
		} // Fin montagne.
		if (type === "pont") { // Pont de pierre sur un filet d'eau.
			return '<path d="M-15,5 Q0,11 15,5" fill="none" stroke="' + PALETTE.riviere + '" stroke-width="6" stroke-linecap="round"/>' +
				'<path d="M-14,3 Q0,-8 14,3 L14,8 Q0,-1 -14,8 Z" fill="' + PALETTE.pierre + '" stroke="' + PALETTE.encre + '" stroke-width="1.5" stroke-linejoin="round"/>';
		} // Fin pont.
		if (type === "camp") { // Tentes et feu de camp.
			return '<polygon points="-14,7 -6,-8 2,7" fill="' + PALETTE.mur + '" stroke="' + PALETTE.encre + '" stroke-width="1.5" stroke-linejoin="round"/>' +
				'<polygon points="0,8 8,-6 16,8" fill="' + PALETTE.toits + '" stroke="' + PALETTE.encre + '" stroke-width="1.5" stroke-linejoin="round"/>' +
				'<circle cx="-1" cy="10" r="3" fill="' + PALETTE.ble + '" stroke="' + PALETTE.encre + '" stroke-width="1"/>';
		} // Fin camp.
		if (type === "source") { // Bassin bleu bordé de pierre et vapeur.
			return '<ellipse cx="0" cy="4" rx="12" ry="7" fill="' + PALETTE.riviere + '" stroke="' + PALETTE.encre + '" stroke-width="1.6"/>' +
				'<path d="M-5,-4 Q-7,-9 -4,-13 M1,-5 Q-1,-10 2,-14 M6,-3 Q4,-8 7,-12" fill="none" stroke="' + PALETTE.encre + '" stroke-width="1.3" stroke-linecap="round" opacity="0.75"/>';
		} // Fin source.
		if (type === "marais") { // Flaques et touffes de roseaux.
			return '<ellipse cx="-4" cy="4" rx="11" ry="5" fill="' + PALETTE.riviere + '" opacity="0.65" stroke="' + PALETTE.encre + '" stroke-width="1.3"/>' +
				'<path d="M-9,2 L-11,-7 M-7,2 L-6,-8 M6,3 L5,-6 M8,3 L11,-5" stroke="' + PALETTE.arbres + '" stroke-width="1.8" stroke-linecap="round"/>';
		} // Fin marais.
		if (type === "donjon") { // Arche sombre de pierre.
			return '<path d="M-11,9 L-11,-2 A11,11 0 0,1 11,-2 L11,9 Z" fill="' + PALETTE.pierre + '" stroke="' + PALETTE.encre + '" stroke-width="1.6"/>' +
				'<path d="M-5,9 L-5,1 A5,5 0 0,1 5,1 L5,9 Z" fill="' + PALETTE.encre + '"/>';
		} // Fin donjon.
		if (type === "route") { // Poteau indicateur au bord d'un chemin.
			return '<path d="M-12,9 Q0,2 12,8" fill="none" stroke="' + PALETTE.route + '" stroke-width="4" stroke-linecap="round"/>' +
				'<line x1="0" y1="6" x2="0" y2="-11" stroke="' + PALETTE.encre + '" stroke-width="2.2"/>' +
				'<polygon points="-8,-9 7,-9 10,-6 7,-3 -8,-3" fill="' + PALETTE.mur + '" stroke="' + PALETTE.encre + '" stroke-width="1.3"/>';
		} // Fin route.
		if (type === "secret") { // Étoile dorée discrète.
			return '<polygon points="0,-10 3,-3 10,-2 4,3 6,10 0,6 -6,10 -4,3 -10,-2 -3,-3" fill="' + PALETTE.ble + '" stroke="' + PALETTE.encre + '" stroke-width="1.4" stroke-linejoin="round"/>';
		} // Fin secret.
		if (type === "interieur") { // Petite maison simple pour un intérieur.
			return svgMaison(0, 2); // Maison centrée.
		} // Fin interieur.
		if (type === "lieu_dit") { // Petit repère discret pour un lieu-dit.
			return '<circle cx="0" cy="0" r="6" fill="' + PALETTE.toits + '" stroke="' + PALETTE.encre + '" stroke-width="1.6"/>'; // Pastille rouge-tuile.
		} // Fin lieu_dit.
		return '<circle cx="0" cy="0" r="7" fill="' + PALETTE.toits + '" stroke="' + PALETTE.encre + '" stroke-width="1.6"/>'; // Pastille simple si type inconnu.
	} // Fin svgIconeLieuParchemin.

	function svgVaguesEau(points, couleurTrait, op) { // Génère de petites vagues décoratives à l'intérieur d'un lac ou d'une mer.
		if (!Array.isArray(points) || points.length < 3) return ""; // Exige un polygone valide.
		let minX = Infinity, maxX = -Infinity, minY = Infinity, maxY = -Infinity; // Bornes du polygone en %.
		points.forEach(function (p) { // Calcule la boîte englobante.
			if (p.x < minX) minX = p.x; // Borne gauche.
			if (p.x > maxX) maxX = p.x; // Borne droite.
			if (p.y < minY) minY = p.y; // Borne haute.
			if (p.y > maxY) maxY = p.y; // Borne basse.
		}); // Fin calcul bornes.
		const pasX = Math.max(3.5, (maxX - minX) / 4); // Espacement horizontal des vagues en %.
		const pasY = Math.max(3, (maxY - minY) / 4); // Espacement vertical des vagues en %.
		const vagues = []; // Liste des chemins SVG de vagues.
		let ligne = 0; // Compteur de rangée pour décaler en quinconce.
		for (let y = minY + pasY * 0.5; y < maxY - pasY * 0.25; y += pasY) { // Parcourt les rangées.
			const decal = (ligne % 2) * (pasX * 0.5); // Décalage alterné d'une ligne sur deux.
			for (let x = minX + pasX * 0.4 + decal; x < maxX - pasX * 0.3; x += pasX) { // Parcourt les colonnes.
				if (!pointDansPolygone(x, y, points)) continue; // Garde uniquement les vagues à l'intérieur du lac.
				const px = (x / 100) * MONDE_L; // Position X en pixels monde.
				const py = (y / 100) * MONDE_H; // Position Y en pixels monde.
				vagues.push('<path d="M' + (px - 12).toFixed(1) + ',' + py.toFixed(1) + // Début de la petite vague.
					' Q' + (px - 6).toFixed(1) + ',' + (py - 4).toFixed(1) + ' ' + px.toFixed(1) + ',' + py.toFixed(1) + // Première crête.
					' Q' + (px + 6).toFixed(1) + ',' + (py + 4).toFixed(1) + ' ' + (px + 12).toFixed(1) + ',' + py.toFixed(1) + // Second creux.
					'" fill="none" stroke="' + couleurTrait + '" stroke-width="1.8" stroke-linecap="round" opacity="' + op + '" pointer-events="none"/>'); // Fin vague.
			} // Fin boucle colonnes.
			ligne++; // Rangée suivante.
		} // Fin boucle rangées.
		return vagues.join(""); // Assemble toutes les vagues.
	} // Fin svgVaguesEau.

	function estimerLargeurTexte(texte, taillePolice, espacementLettres) { // Estime précisément la largeur en pixels d'un libellé SVG.
		const ch = String(texte || ""); // Chaîne à mesurer.
		if (!ch.length) return 0; // Largeur nulle si vide.
		let somme = 0; // Cumul des largeurs de caractères.
		for (let i = 0; i < ch.length; i += 1) { // Parcourt chaque caractère.
			const c = ch.charAt(i); // Caractère courant.
			if ("iljtfI1'.,:;!| ".indexOf(c) !== -1) somme += taillePolice * 0.32; // Caractère étroit ou espace.
			else if ("mwMWOQGDHUNAVŒÆ".indexOf(c) !== -1) somme += taillePolice * 0.72; // Grande capitale ou lettre large.
			else if (c >= "A" && c <= "Z") somme += taillePolice * 0.63; // Autre majuscule.
			else somme += taillePolice * 0.54; // Minuscule courante ou chiffre.
		} // Fin boucle caractères.
		const esp = typeof espacementLettres === "number" ? espacementLettres : 0; // Espacement inter-lettres éventuel.
		return somme + Math.max(0, ch.length - 1) * esp; // Largeur totale estimée.
	} // Fin estimerLargeurTexte.

	function aireChevauchementBoites(a, b) { // Calcule l'aire d'intersection entre deux boîtes [x1, y1, x2, y2].
		const ox = Math.max(0, Math.min(a[2], b[2]) - Math.max(a[0], b[0])); // Recouvrement horizontal.
		const oy = Math.max(0, Math.min(a[3], b[3]) - Math.max(a[1], b[1])); // Recouvrement vertical.
		return ox * oy; // Aire commune (0 si disjointes).
	} // Fin aireChevauchementBoites.

	function compterPointsPolylignesDansBoite(polylignes, boite, margePx) { // Compte les points échantillonnés de routes ou rivières traversant une boîte.
		if (!Array.isArray(polylignes) || !polylignes.length) return 0; // Zéro si aucune polyligne.
		const m = typeof margePx === "number" ? margePx : 2; // Marge supplémentaire autour du texte.
		let total = 0; // Compteur d'impacts.
		for (let i = 0; i < polylignes.length; i += 1) { // Parcourt chaque tracé échantillonné.
			const pl = polylignes[i]; // Objet { points, demiLarg }.
			const pts = pl.points; // Liste des points [x, y].
			const d = (pl.demiLarg || 2) + m; // Demi-épaisseur augmentée de la marge.
			const x1 = boite[0] - d, y1 = boite[1] - d, x2 = boite[2] + d, y2 = boite[3] + d; // Boîte élargie.
			for (let k = 0; k < pts.length; k += 1) { // Teste chaque point échantillonné.
				const p = pts[k]; // Point [x, y].
				if (p[0] >= x1 && p[0] <= x2 && p[1] >= y1 && p[1] <= y2) total += 1; // Point dans la boîte du texte.
			} // Fin boucle points.
		} // Fin boucle polylignes.
		return total; // Nombre d'impacts détectés.
	} // Fin compterPointsPolylignesDansBoite.

	function placerNomsLieuxParchemin(lieuxVisibles, zoom, polylignesRivieres, polylignesRoutes, contourTerre) { // Place chaque nom (droite, gauche, dessous, dessus) sans coller à son icône ni chevaucher le reste.
		const ce = calculerContreEchelle(zoom); // Contre-échelle active pour convertir boîtes locales en boîtes monde.
		const boitesIcones = lieuxVisibles.map(function (l) { // Pré-calcule la boîte monde exacte de chaque icône visible.
			const px = (l.x / 100) * MONDE_L; // Centre X monde du lieu.
			const py = (l.y / 100) * MONDE_H; // Centre Y monde du lieu.
			const b = boiteIconeLieu(l, zoom); // Demi-dimensions réelles de son icône.
			return { id: l.id, boite: [px - b.gauche - 2, py - b.haut - 2, px + b.droite + 2, py + b.bas + 2] }; // Boîte protégée de l'icône.
		}); // Fin boîtes icônes.
		const ordonnes = lieuxVisibles.slice().sort(function (a, b) { // Donne la priorité aux capitales et villes majeures.
			const na = niveauLieu(a), nb = niveauLieu(b); // Niveaux d'importance.
			if (na !== nb) return na - nb; // Villes avant villages avant petits lieux.
			return a.y !== b.y ? (a.y - b.y) : (a.x - b.x); // Puis du nord au sud et d'ouest en est.
		}); // Fin tri par importance.
		const placements = {}; // Résultat indexé par identifiant de lieu.
		const boitesNoms = []; // Boîtes monde des noms déjà posés.
		const aContour = Array.isArray(contourTerre) && contourTerre.length >= 3; // Indique si la mer entoure le continent.

		ordonnes.forEach(function (l) { // Choisit le meilleur côté pour chaque lieu.
			const px = (l.x / 100) * MONDE_L; // Position X monde.
			const py = (l.y / 100) * MONDE_H; // Position Y monde.
			const type = devinerTypeLieu(l); // Type du lieu.
			const niv = niveauLieu(l); // Niveau GTA du lieu.
			const infoT = tailleLieu(type); // Infos d'échelle du type.
			const echelleIcone = echelleLieu(l, (niv === 2 && infoT.echelle < 1.2) ? 1.2 : infoT.echelle); // Échelle locale de l'icône.
			const dims = dimensionsIconeLocale(dessinLieu(l)); // Vraies demi-dimensions locales de l'icône.
			const icG = dims.gauche * echelleIcone; // Vraie largeur gauche de l'icône.
			const icD = dims.droite * echelleIcone; // Vraie largeur droite de l'icône.
			const icH = dims.haut * echelleIcone; // Vraie hauteur haute de l'icône.
			const icB = dims.bas * echelleIcone; // Vraie hauteur basse de l'icône.
			const tailleTxt = type === "capitale" ? 17 : (niv <= 2 ? 15 : 13); // Taille de police du nom.
			const aSurnom = Boolean((l.surnom || "").trim()); // Présence d'un sous-titre / surnom.
			const largNom = estimerLargeurTexte(l.nom, tailleTxt, 0) + 5; // Largeur estimée du nom.
			const largSur = aSurnom ? (estimerLargeurTexte(l.surnom, 10.5, 0) + 4) : 0; // Largeur estimée du surnom.
			const largBloc = Math.max(largNom, largSur); // Largeur totale du bloc texte.
			const marge = 8; // Marge franche pour que le texte ne touche jamais son icône.
			const yMilieu = aSurnom ? -1 : Math.round(tailleTxt * 0.34); // Ligne de base centrée à droite ou à gauche.
			const yDessous = Math.round(icB + marge + tailleTxt * 0.80); // Ligne de base sous l'icône.
			const yDessusBas = -Math.round(icH + marge + 2); // Bas du bloc texte au-dessus de l'icône.
			const yDessusNom = aSurnom ? (yDessusBas - 13.5) : yDessusBas; // Ligne de base du nom au-dessus de l'icône.

			const xDiagD = Math.round(icD * 0.36 + 3); // Léger décalage horizontal pour les coins bas-droite et haut-droite.
			const xDiagG = -Math.round(icG * 0.36 + 3); // Léger décalage horizontal pour les coins bas-gauche et haut-gauche.
			const candidats = [ // Huit placements testés : 4 côtés principaux puis 4 coins diagonaux pour éviter routes et rivières.
				{ // 1. À droite de l'icône (préféré par défaut).
					cote: "droite", pref: 0, anchor: "start", x: Math.round(icD + marge), yNom: yMilieu, ySurnom: yMilieu + 14,
					local: [Math.round(icD + marge) - 1, yMilieu - tailleTxt * 0.84, Math.round(icD + marge) + largBloc, aSurnom ? (yMilieu + 17) : (yMilieu + 4)]
				}, // Fin candidat droite.
				{ // 2. À gauche de l'icône.
					cote: "gauche", pref: 4, anchor: "end", x: -Math.round(icG + marge), yNom: yMilieu, ySurnom: yMilieu + 14,
					local: [-Math.round(icG + marge) - largBloc, yMilieu - tailleTxt * 0.84, -Math.round(icG + marge) + 1, aSurnom ? (yMilieu + 17) : (yMilieu + 4)]
				}, // Fin candidat gauche.
				{ // 3. Dessous l'icône.
					cote: "dessous", pref: 8, anchor: "middle", x: 0, yNom: yDessous, ySurnom: yDessous + 13.5,
					local: [-largBloc * 0.5, yDessous - tailleTxt * 0.84, largBloc * 0.5, aSurnom ? (yDessous + 16.5) : (yDessous + 4)]
				}, // Fin candidat dessous.
				{ // 4. Dessus l'icône.
					cote: "dessus", pref: 12, anchor: "middle", x: 0, yNom: yDessusNom, ySurnom: yDessusBas,
					local: [-largBloc * 0.5, yDessusNom - tailleTxt * 0.84, largBloc * 0.5, yDessusBas + 4]
				}, // Fin candidat dessus.
				{ // 5. En bas à droite de l'icône (dégage une route à l'est et une rivière à l'ouest).
					cote: "dessous_droite", pref: 16, anchor: "start", x: xDiagD, yNom: yDessous, ySurnom: yDessous + 13.5,
					local: [xDiagD - 1, yDessous - tailleTxt * 0.84, xDiagD + largBloc, aSurnom ? (yDessous + 16.5) : (yDessous + 4)]
				}, // Fin candidat dessous-droite.
				{ // 6. En bas à gauche de l'icône.
					cote: "dessous_gauche", pref: 18, anchor: "end", x: xDiagG, yNom: yDessous, ySurnom: yDessous + 13.5,
					local: [xDiagG - largBloc, yDessous - tailleTxt * 0.84, xDiagG + 1, aSurnom ? (yDessous + 16.5) : (yDessous + 4)]
				}, // Fin candidat dessous-gauche.
				{ // 7. En haut à droite de l'icône.
					cote: "dessus_droite", pref: 20, anchor: "start", x: xDiagD, yNom: yDessusNom, ySurnom: yDessusBas,
					local: [xDiagD - 1, yDessusNom - tailleTxt * 0.84, xDiagD + largBloc, yDessusBas + 4]
				}, // Fin candidat dessus-droite.
				{ // 8. En haut à gauche de l'icône.
					cote: "dessus_gauche", pref: 22, anchor: "end", x: xDiagG, yNom: yDessusNom, ySurnom: yDessusBas,
					local: [xDiagG - largBloc, yDessusNom - tailleTxt * 0.84, xDiagG + 1, yDessusBas + 4]
				} // Fin candidat dessus-gauche.
			]; // Fin liste candidats.

			let meilleur = null; // Meilleur candidat retenu pour ce lieu.
			for (let c = 0; c < candidats.length; c += 1) { // Évalue chaque côté candidat.
				const cand = candidats[c]; // Candidat testé.
				const bm = [ // Convertit le rectangle local du texte en coordonnées monde.
					px + cand.local[0] * ce, // Gauche monde.
					py + cand.local[1] * ce, // Haut monde.
					px + cand.local[2] * ce, // Droite monde.
					py + cand.local[3] * ce // Bas monde.
				]; // Fin boîte monde.
				let score = cand.pref; // Démarre avec la légère préférence d'ordre.
				for (let i = 0; i < boitesIcones.length; i += 1) { // Pénalise fortement tout chevauchement avec une autre icône.
					if (boitesIcones[i].id === l.id) continue; // Ignore sa propre icône (déjà à distance marge).
					const aireIc = aireChevauchementBoites(bm, boitesIcones[i].boite); // Aire de collision avec l'icône voisine.
					if (aireIc > 0) score += 2600 + aireIc * 4; // Forte pénalité icône.
				} // Fin test icônes.
				for (let i = 0; i < boitesNoms.length; i += 1) { // Pénalise fortement tout chevauchement avec un autre nom déjà placé.
					const aireNom = aireChevauchementBoites(bm, boitesNoms[i]); // Aire de collision entre deux textes.
					if (aireNom > 0) score += 2100 + aireNom * 3; // Forte pénalité texte.
				} // Fin test autres noms.
				const impactsRiv = compterPointsPolylignesDansBoite(polylignesRivieres, bm, 3.5 * ce); // Points de rivière touchant le texte.
				if (impactsRiv > 0) score += 1050 + impactsRiv * 560; // Évite franchement d'être coupé par une rivière.
				const impactsRte = compterPointsPolylignesDansBoite(polylignesRoutes, bm, 3.2 * ce); // Points de route visible touchant le texte.
				if (impactsRte > 0) score += 950 + impactsRte * 480; // Évite franchement d'être traversé par une route visible.
				if (aContour) { // Évite si possible que le texte déborde dans la mer.
					const mxPct = (((bm[0] + bm[2]) * 0.5) / MONDE_L) * 100; // Milieu X du texte en %.
					const myPct = (((bm[1] + bm[3]) * 0.5) / MONDE_H) * 100; // Milieu Y du texte en %.
					if (!pointDansPolygone(mxPct, myPct, contourTerre)) score += 120; // Légère pénalité si posé sur l'eau.
				} // Fin test mer.
				if (!meilleur || score < meilleur.score) { // Garde le candidat ayant le moins de gêne.
					meilleur = { // Enregistre les paramètres optimaux.
						cote: cand.cote, // Côté retenu.
						anchor: cand.anchor, // Alignement SVG text-anchor.
						x: cand.x, // Coordonnée X locale.
						yNom: cand.yNom, // Coordonnée Y locale du nom.
						ySurnom: cand.ySurnom, // Coordonnée Y locale du surnom.
						tailleTxt: tailleTxt, // Taille de police du nom.
						echelleIcone: echelleIcone, // Échelle de l'icône associée.
						boiteMonde: bm, // Boîte monde occupée par ce texte.
						score: score // Score final.
					}; // Fin objet meilleur.
				} // Fin mise à jour meilleur.
			} // Fin boucle candidats.
			placements[l.id] = meilleur; // Associe le placement optimal au lieu.
			boitesNoms.push(meilleur.boiteMonde); // Réserve cet espace pour les lieux suivants.
		}); // Fin boucle lieux.

		const obstacles = boitesIcones.map(function (b) { return b.boite; }).concat(boitesNoms); // Toutes les boîtes occupées (icônes + noms).
		return { placements: placements, boitesObstacles: obstacles }; // Renvoie placements et obstacles.
	} // Fin placerNomsLieuxParchemin.

	function placerNomRegionParchemin(reg, zoom, polylignesRivieres, polylignesRoutes, boitesObstacles) { // Place le titre d'une région, un peu plus petit s'il ne rentre pas.
		const normal = essayerNomRegionParchemin(reg, zoom, polylignesRivieres, polylignesRoutes, boitesObstacles, 1); // Essaie à la taille normale.
		if (!(normal.score >= 800)) return normal; // Aucune gêne : taille normale.
		return [0.88, 0.76].reduce(function (mieux, reduit) { // Essaie deux tailles plus petites.
			const essai = essayerNomRegionParchemin(reg, zoom, polylignesRivieres, polylignesRoutes, boitesObstacles, reduit); // Même recherche, texte réduit.
			return mieux.score >= 800 && essai.score < mieux.score ? essai : mieux; // Garde la plus grande taille sans gêne.
		}, normal); // Part de la taille normale.
	} // Fin placerNomRegionParchemin.

	function essayerNomRegionParchemin(reg, zoom, polylignesRivieres, polylignesRoutes, boitesObstacles, reduit) { // Cherche la meilleure place du titre à une taille donnée.
		const centre = centrePolygone(reg && reg.points); // Centre géométrique par défaut.
		const cx0 = (centre.x / 100) * MONDE_L; // Centre X en pixels monde.
		const cy0 = (centre.y / 100) * MONDE_H; // Centre Y en pixels monde.
		if (!reg || !Array.isArray(reg.points) || reg.points.length < 3) { // Sécurité si polygone invalide.
			return { cx: cx0, cy: cy0, boiteMonde: [cx0, cy0, cx0, cy0] }; // Retourne le centre brut.
		} // Fin sécurité.
		const ce = calculerContreEchelle(zoom) * reduit; // Contre-échelle appliquée au titre de région.
		const texte = String(reg.nom || "").toUpperCase(); // Texte affiché en capitales espacées.
		const demiL = ((estimerLargeurTexte(texte, 19, 3.5) + 12) * 0.5) * ce; // Demi-largeur monde occupée par le titre.
		const demiH = 13 * ce; // Demi-hauteur monde occupée par le titre.
		let minX = Infinity, maxX = -Infinity, minY = Infinity, maxY = -Infinity; // Bornes de la région en pixels monde.
		reg.points.forEach(function (p) { // Parcourt les sommets de la région.
			const px = (p.x / 100) * MONDE_L, py = (p.y / 100) * MONDE_H; // Sommet en pixels monde.
			if (px < minX) minX = px; // Borne gauche.
			if (px > maxX) maxX = px; // Borne droite.
			if (py < minY) minY = py; // Borne haute.
			if (py > maxY) maxY = py; // Borne basse.
		}); // Fin bornes région.
		const spanX = Math.max(60, maxX - minX); // Largeur totale de la région.
		const spanY = Math.max(60, maxY - minY); // Hauteur totale de la région.
		const pasOff = [0, -0.11, 0.11, -0.22, 0.22, -0.33, 0.33]; // Décalages relatifs testés autour du centre.
		const essais = []; // Liste des positions candidates.
		for (let iy = 0; iy < pasOff.length; iy += 1) { // Combine les décalages Y.
			for (let ix = 0; ix < pasOff.length; ix += 1) { // Combine les décalages X.
				essais.push([cx0 + pasOff[ix] * spanX, cy0 + pasOff[iy] * spanY]); // Position candidate en pixels monde.
			} // Fin boucle X.
		} // Fin boucle Y.
		essais.sort(function (a, b) { // Teste d'abord le centre puis s'éloigne progressivement.
			return Math.hypot(a[0] - cx0, a[1] - cy0) - Math.hypot(b[0] - cx0, b[1] - cy0); // Distance croissante au centre.
		}); // Fin tri des essais.

		let meilleur = null; // Meilleure position trouvée dans la région.
		for (let i = 0; i < essais.length; i += 1) { // Évalue chaque position candidate.
			const tx = essais[i][0]; // Coordonnée X candidate.
			const ty = essais[i][1]; // Coordonnée Y candidate.
			const cPctX = (tx / MONDE_L) * 100, cPctY = (ty / MONDE_H) * 100; // Centre candidat en %.
			if (!pointDansPolygone(cPctX, cPctY, reg.points)) continue; // Le centre du nom doit rester dans la région.
			const gPctX = ((tx - demiL * 0.95) / MONDE_L) * 100; // Bord gauche du titre en %.
			const dPctX = ((tx + demiL * 0.95) / MONDE_L) * 100; // Bord droit du titre en %.
			const deborde = !pointDansPolygone(gPctX, cPctY, reg.points) || !pointDansPolygone(dPctX, cPctY, reg.points); // Vérifie les ailes du titre.
			const bm = [tx - demiL, ty - demiH, tx + demiL, ty + demiH]; // Boîte monde du titre.
			let score = Math.hypot(tx - cx0, ty - cy0) * 0.22; // Préfère rester proche du centre à gêne égale.
			if (deborde) score += 1400; // Évite de mordre hors de la frontière de la région.
			score += compterPointsPolylignesDansBoite(polylignesRivieres, bm, 7) * 950; // Forte pénalité si coupé par une rivière.
			if (Array.isArray(boitesObstacles)) { // Évite les icônes et les noms des lieux.
				for (let k = 0; k < boitesObstacles.length; k += 1) { // Parcourt chaque lieu et son nom.
					const aire = aireChevauchementBoites(bm, boitesObstacles[k]); // Aire de collision.
					if (aire > 0) score += 820 + aire * 2; // Pénalise tout chevauchement avec un lieu.
				} // Fin boucle lieux.
			} // Fin test lieux.
			score += compterPointsPolylignesDansBoite(polylignesRoutes, bm, 3) * 140; // Évite aussi les routes quand un espace libre existe.
			if (!meilleur || score < meilleur.score) { // Conserve le meilleur emplacement.
				meilleur = { cx: tx, cy: ty - 5, boiteMonde: bm, score: score }; // Léger centrage optique vertical.
			} // Fin mise à jour meilleur.
		} // Fin boucle essais.
		if (meilleur) meilleur.reduit = reduit; // Taille utilisée pour ce titre.
		return meilleur || { cx: cx0, cy: cy0, boiteMonde: [cx0 - demiL, cy0 - demiH, cx0 + demiL, cy0 + demiH] }; // Repli sûr sur le centre.
	} // Fin essayerNomRegionParchemin.

	function svgPetitArbreRelief(x, y, ech, variante) { // Dessine un petit arbre à l'encre pour habiller forêts et bosquets.
		const s = ech; // Échelle douce du motif (autour de 1).
		const xf = x.toFixed(1), yf = y.toFixed(1); // Position formatée.
		if (variante % 3 === 0) { // Petit pin/conifère dessiné à la plume.
			return '<g transform="translate(' + xf + ',' + yf + ') scale(' + s.toFixed(2) + ')" opacity="0.47">' + // Groupe conifère bien lisible.
				'<path d="M0,-7.8 L-4.0,-1.5 L-1.7,-1.8 L-4.7,2.6 L4.7,2.6 L1.7,-1.8 L4.0,-1.5 Z" fill="' + PALETTE.arbres + '" fill-opacity="0.23" stroke="' + PALETTE.encre + '" stroke-width="1.05" stroke-linejoin="round"/>' + // Ramure fine.
				'<line x1="0" y1="2.6" x2="0" y2="5.0" stroke="' + PALETTE.encre + '" stroke-width="1.08" stroke-linecap="round"/>' + // Petit tronc.
				'</g>'; // Fin conifère.
		} // Fin cas conifère.
		return '<g transform="translate(' + xf + ',' + yf + ') scale(' + s.toFixed(2) + ')" opacity="0.46">' + // Petit feuillu rond dessiné à la main.
			'<path d="M-3.8,1.2 C-5.4,-1.2 -4.0,-5.4 -0.4,-6.0 C2.8,-6.4 5.4,-2.4 3.8,1.2 Z" fill="' + PALETTE.arbres + '" fill-opacity="0.22" stroke="' + PALETTE.encre + '" stroke-width="1.05" stroke-linejoin="round"/>' + // Houppette à l'encre.
			'<line x1="0" y1="1.2" x2="0" y2="4.4" stroke="' + PALETTE.encre + '" stroke-width="1.08" stroke-linecap="round"/>' + // Tronc court.
			'</g>'; // Fin feuillu.
	} // Fin svgPetitArbreRelief.

	function svgPetiteMontagneRelief(x, y, ech, variante) { // Dessine une petite montagne ou colline à l'encre autour des monts et dans les hautes terres.
		const xf = x.toFixed(1), yf = y.toFixed(1); // Position formatée.
		if (variante % 3 === 2) { // Variante colline ronde adoucie pour varier le relief.
			return '<g transform="translate(' + xf + ',' + yf + ') scale(' + ech.toFixed(2) + ')" opacity="0.45">' + // Groupe colline douce.
				'<path d="M-8.6,3.2 C-5.6,-3.4 5.4,-3.6 8.6,3.2" fill="' + PALETTE.pierre + '" fill-opacity="0.18" stroke="' + PALETTE.encre + '" stroke-width="1.12" stroke-linecap="round"/>' + // Dôme de colline.
				'<path d="M1.2,-1.6 L3.6,2.3 M3.8,-0.5 L5.6,2.5" fill="none" stroke="' + PALETTE.encre + '" stroke-width="0.86" stroke-linecap="round" opacity="0.72"/>' + // Petites hachures du versant.
				'</g>'; // Fin colline.
		} // Fin variante colline.
		const picX = variante % 2 === 0 ? -0.6 : 0.7; // Légère asymétrie naturelle du sommet.
		return '<g transform="translate(' + xf + ',' + yf + ') scale(' + ech.toFixed(2) + ')" opacity="0.48">' + // Groupe montagne.
			'<path d="M-8.6,3.5 Q-3.8,-4.0 ' + picX + ',-6.8 Q4.0,-3.8 8.8,3.5" fill="' + PALETTE.pierre + '" fill-opacity="0.21" stroke="' + PALETTE.encre + '" stroke-width="1.16" stroke-linecap="round" stroke-linejoin="round"/>' + // Silhouette du mont.
			'<path d="M' + picX + ',-6.8 L' + (picX + 2.2).toFixed(1) + ',2.4 M' + (picX + 2.3).toFixed(1) + ',-3.3 L' + (picX + 4.4).toFixed(1) + ',2.7" fill="none" stroke="' + PALETTE.encre + '" stroke-width="0.9" stroke-linecap="round" opacity="0.76"/>' + // Hachures d'ombre du versant.
			'</g>'; // Fin montagne.
	} // Fin svgPetiteMontagneRelief.

	function svgHerbeMaraisRelief(x, y, ech) { // Dessine une touffe de roseaux de marais sur filet d'eau à l'encre.
		const xf = x.toFixed(1), yf = y.toFixed(1); // Position formatée.
		return '<g transform="translate(' + xf + ',' + yf + ') scale(' + ech.toFixed(2) + ')" opacity="0.46">' + // Groupe marais plus visible.
			'<line x1="-6.6" y1="2.3" x2="6.6" y2="2.3" stroke="' + PALETTE.encre + '" stroke-width="0.96" stroke-linecap="round"/>' + // Filet d'eau calme.
			'<line x1="-4.2" y1="3.8" x2="3.8" y2="3.8" stroke="' + PALETTE.riviere + '" stroke-width="0.85" stroke-linecap="round" opacity="0.65"/>' + // Reflet humide sous les joncs.
			'<path d="M-2.8,2.1 L-4.6,-3.9 M-0.3,2.1 L0.2,-5.2 M2.2,2.1 L4.3,-3.6" fill="none" stroke="' + PALETTE.encre + '" stroke-width="1.0" stroke-linecap="round"/>' + // Trois brins de jonc.
			'</g>'; // Fin herbe de marais.
	} // Fin svgHerbeMaraisRelief.

	function svgTouffePlaineRelief(x, y, ech) { // Dessine une petite touffe d'herbe dans les plaines dégagées.
		const xf = x.toFixed(1), yf = y.toFixed(1); // Position formatée.
		return '<g transform="translate(' + xf + ',' + yf + ') scale(' + ech.toFixed(2) + ')" opacity="0.39">' + // Groupe touffe de plaine lisible.
			'<path d="M-2.4,1.6 L-3.9,-2.4 M0,1.6 L0.4,-3.4 M2.3,1.6 L4.0,-2.1" fill="none" stroke="' + PALETTE.encre + '" stroke-width="0.92" stroke-linecap="round"/>' + // Trois brins fins.
			'</g>'; // Fin touffe de plaine.
	} // Fin svgTouffePlaineRelief.

	function genererReliefDiscretParchemin(etatCourant, lieuxParchemin, traitsParchemin, regionsAffichees, contourLisse) { // Génère une seule fois tout le relief à l'encre en évitant mer, icônes, noms, routes et rivières.
		const contour = etatCourant && Array.isArray(etatCourant.contour) && etatCourant.contour.length >= 3 ? etatCourant.contour : null; // Polygone terrestre.
		const contourPts = contourLisse && Array.isArray(contourLisse.echantillon) ? contourLisse.echantillon : []; // Côte lissée échantillonnée.
		const lacs = (etatCourant.regions || []).filter(estRegionEau); // Étendues d'eau intérieures à exclure.
		const polyRivieres = []; // Rivières échantillonnées avec leur demi-largeur.
		const polyRoutes = []; // Routes échantillonnées avec leur demi-largeur.
		traitsParchemin.forEach(function (t) { // Échantillonne chaque rivière et chaque route pour ne jamais poser de relief dessus.
			if (t.genre === "riviere") { // Cas d'une rivière.
				const trRiv = tracerCourbeRiviere(t, etatCourant, { pourParchemin: true, contourEchantillon: contourPts }); // Tracé complet rivière.
				if (trRiv.echantillon.points.length) polyRivieres.push({ points: trRiv.echantillon.points, demiLarg: (trRiv.epaisRef || 8) * 0.62 }); // Garde ses points et sa largeur.
			} else { // Cas d'une route.
				const trRte = tracerCourbeRoute(t, etatCourant, { rognerIcones: false, pasPx: 5 }); // Tracé complet route.
				const imp = infoImportanceRoute(t.importance); // Largeur selon importance.
				if (trRte.echantillon.points.length) polyRoutes.push({ points: trRte.echantillon.points, demiLarg: imp.bord * 0.65 }); // Garde ses points et sa largeur.
			} // Fin distinction rivière / route.
		}); // Fin échantillonnage des traits.

		const placementRef = placerNomsLieuxParchemin(lieuxParchemin, 1, polyRivieres, polyRoutes, contour); // Calcule les boîtes de toutes les icônes et noms à l'échelle nominale.
		const placementDezoom = placerNomsLieuxParchemin(lieuxParchemin.filter(function (l) { return lieuEstVisibleDetail(l, 0.78); }), 0.78, polyRivieres, polyRoutes, contour); // Boîtes en vue intermédiaire.
		const boitesInterdites = []; // Liste complète des rectangles interdits au relief.
		placementRef.boitesObstacles.forEach(function (b) { // Protège toutes les icônes et tous les noms à zoom >= 1.
			boitesInterdites.push([b[0] - 7, b[1] - 7, b[2] + 7, b[3] + 7]); // Ajoute une marge d'air de 7 px.
		}); // Fin obstacles zoom 1.
		placementDezoom.boitesObstacles.forEach(function (b) { // Protège aussi l'emprise contre-échellée des villes et villages à zoom 0,78.
			boitesInterdites.push([b[0] - 5, b[1] - 5, b[2] + 5, b[3] + 5]); // Marge de sécurité.
		}); // Fin obstacles zoom intermédiaire.
		regionsAffichees.forEach(function (r) { // Protège l'emplacement du grand titre de chaque région.
			const posReg = placerNomRegionParchemin(r, 0.85, polyRivieres, polyRoutes, placementRef.boitesObstacles); // Position retenue du titre de région.
			const br = posReg.boiteMonde; // Boîte monde du titre de région.
			boitesInterdites.push([br[0] - 7, br[1] - 7, br[2] + 7, br[3] + 7]); // Empêche tout arbre ou mont sous le nom de région.
		}); // Fin protection titres régions.

		const motifs = []; // Éléments { x, y, esp, svg } acceptés.
		function emplacementValide(x, y, rayon, espacementMin) { // Vérifie les 5 interdictions : mer/lac, icône, nom, route, rivière (+ espacement).
			const xPct = (x / MONDE_L) * 100; // Coordonnée X en %.
			const yPct = (y / MONDE_H) * 100; // Coordonnée Y en %.
			if (contour) { // Si le continent a une côte définie.
				if (!pointDansPolygone(xPct, yPct, contour)) return false; // Jamais dans la mer.
				if (contourPts.length >= 6) { // Garde une marge par rapport au trait de côte lissé.
					const pr = pointPlusProcheSurPolyligneFermee([x, y], contourPts); // Distance à la côte.
					if (pr && pr.distance < rayon + 12) return false; // Trop près du rivage.
				} // Fin marge côtière.
			} // Fin test mer.
			for (let i = 0; i < lacs.length; i += 1) { // Vérifie chaque étendue d'eau intérieure.
				if (pointDansPolygone(xPct, yPct, lacs[i].points)) return false; // Jamais dans un lac.
			} // Fin test lacs.
			const bm = [x - rayon, y - rayon, x + rayon, y + rayon]; // Boîte du petit motif de relief.
			for (let i = 0; i < boitesInterdites.length; i += 1) { // Teste icônes, noms de lieux et noms de régions.
				const bi = boitesInterdites[i]; // Boîte interdite.
				if (bm[2] >= bi[0] && bm[0] <= bi[2] && bm[3] >= bi[1] && bm[1] <= bi[3]) return false; // Chevauchement refusé.
			} // Fin test boîtes.
			if (compterPointsPolylignesDansBoite(polyRivieres, bm, 9) > 0) return false; // Jamais sur ou contre une rivière.
			if (compterPointsPolylignesDansBoite(polyRoutes, bm, 7) > 0) return false; // Jamais sur ou contre une route.
			for (let i = 0; i < motifs.length; i += 1) { // Évite d'empiler deux motifs de relief au même endroit.
				const dMin = Math.max(espacementMin, motifs[i].esp); // Distance minimale requise.
				if (Math.hypot(x - motifs[i].x, y - motifs[i].y) < dMin) return false; // Trop proche d'un autre motif.
			} // Fin test espacement motifs.
			return true; // Emplacement parfaitement dégagé sur terre ferme.
		} // Fin emplacementValide.

		lieuxParchemin.forEach(function (l) { // 1. Couronnes denses de relief autour des forêts, montagnes/mines et marais.
			const type = devinerTypeLieu(l); // Type résolu du lieu.
			const texteLieu = ((l.nom || "") + " " + (l.surnom || "")).toLowerCase(); // Texte pour repérer mines, montagnes, bois et marais.
			const px = (l.x / 100) * MONDE_L; // Position X monde du lieu.
			const py = (l.y / 100) * MONDE_H; // Position Y monde du lieu.
			const estForet = type === "foret" || /\bbois\b|forêt|foret|lisière|lisiere/.test(texteLieu); // Lieu boisé.
			const estMontOuMine = type === "montagne" || /montagne|\bmine\b|carrière|carriere|\bmont\b|\bpic\b|colline|crête|crete/.test(texteLieu); // Montagne, colline ou mine.
			const estMarais = type === "marais" || /marais|tourbière|tourbiere/.test(texteLieu); // Zone marécageuse.

			if (estForet) { // Bosquets denses de petits arbres disséminés autour de la forêt.
				const rng = creerHasardFixe(hacherTexte("relief-foret:" + l.id)); // Graine fixe liée au lieu.
				let poses = 0; // Compteur d'arbres posés autour de cette forêt.
				for (let k = 0; k < 48 && poses < 24; k += 1) { // Essaie 48 positions en deux couronnes autour du bosquet.
					const ang = (k / 24) * Math.PI * 2 + (rng() - 0.5) * 0.42; // Angle réparti tout autour.
					const couronne = k < 24 ? (26 + rng() * 54) : (68 + rng() * 68); // Couronne proche serrée puis lisière étendue.
					const tx = px + Math.cos(ang) * couronne; // X candidat.
					const ty = py + Math.sin(ang) * couronne * 0.82; // Y candidat légèrement aplati en perspective.
					const ech = 0.84 + rng() * 0.34; // Variété naturelle de taille fixe.
					const esp = k < 24 ? 13.5 : 16; // Plus dense près de la forêt.
					if (emplacementValide(tx, ty, 6.5, esp)) { // Si la place est libre.
						motifs.push({ x: tx, y: ty, esp: esp, svg: svgPetitArbreRelief(tx, ty, ech, k) }); // Ajoute le petit arbre.
						poses += 1; // Incrémente le compteur.
					} // Fin validation arbre.
				} // Fin essais forêt.
			} // Fin cas forêt.

			if (estMontOuMine) { // Chaînes plus denses de montagnes et collines autour des montagnes et des mines.
				const rng = creerHasardFixe(hacherTexte("relief-mont:" + l.id)); // Graine fixe liée au lieu.
				let poses = 0; // Compteur de monts posés.
				for (let k = 0; k < 40 && poses < 16; k += 1) { // Essaie 40 emplacements en double chaîne douce.
					const ang = (k / 20) * Math.PI * 2 + (rng() - 0.5) * 0.42; // Angle autour du lieu.
					const distX = (k < 20 ? 30 : 66) + rng() * 64; // Étirement horizontal naturel des chaînes.
					const distY = (k < 20 ? 22 : 48) + rng() * 46; // Étirement vertical plus ramassé.
					const tx = px + Math.cos(ang) * distX; // X candidat.
					const ty = py + Math.sin(ang) * distY; // Y candidat.
					const ech = 0.84 + rng() * 0.36; // Échelle douce fixe.
					if (emplacementValide(tx, ty, 8.5, 18.5)) { // Si la place est libre.
						motifs.push({ x: tx, y: ty, esp: 18.5, svg: svgPetiteMontagneRelief(tx, ty, ech, k) }); // Ajoute la montagne ou colline.
						poses += 1; // Incrémente le compteur.
					} // Fin validation montagne.
				} // Fin essais montagne/mine.
			} // Fin cas montagne ou mine.

			if (estMarais) { // Roseaux plus denses et quelques petits arbres humides autour des marais.
				const rng = creerHasardFixe(hacherTexte("relief-marais:" + l.id)); // Graine fixe liée au marais.
				let poses = 0; // Compteur d'éléments de marais.
				for (let k = 0; k < 38 && poses < 17; k += 1) { // Essaie 38 positions autour du marais.
					const ang = (k / 19) * Math.PI * 2 + (rng() - 0.5) * 0.48; // Angle.
					const dist = (k < 19 ? 24 : 58) + rng() * 54; // Deux couronnes autour du marais.
					const tx = px + Math.cos(ang) * dist; // X candidat.
					const ty = py + Math.sin(ang) * dist * 0.80; // Y candidat.
					const ech = 0.86 + rng() * 0.30; // Échelle fixe.
					if (emplacementValide(tx, ty, 7.5, 16)) { // Si la place est libre.
						const dessin = (k % 5 === 4) ? svgPetitArbreRelief(tx, ty, ech * 0.9, 1) : svgHerbeMaraisRelief(tx, ty, ech); // Mêle quelques arbustes aux roseaux.
						motifs.push({ x: tx, y: ty, esp: 16, svg: dessin }); // Ajoute le motif de marais.
						poses += 1; // Incrémente le compteur.
					} // Fin validation marais.
				} // Fin essais marais.
			} // Fin cas marais.
		}); // Fin relief autour des lieux typés.

		regionsAffichees.forEach(function (r) { // Ajoute aussi des herbes de marais si toute une région est un marais.
			if (estRegionEau(r) || !/marais/i.test(r.nom || "") || !Array.isArray(r.points) || r.points.length < 3) return; // Uniquement régions de marais.
			const c = centrePolygone(r.points); // Centre de la région marécageuse.
			const rng = creerHasardFixe(hacherTexte("reg-marais:" + r.id)); // Graine fixe de la région.
			for (let k = 0; k < 22; k += 1) { // Répartit des roseaux dans la région.
				const tx = ((c.x + (rng() - 0.5) * 28) / 100) * MONDE_L; // X candidat.
				const ty = ((c.y + (rng() - 0.5) * 24) / 100) * MONDE_H; // Y candidat.
				if (pointDansPolygone((tx / MONDE_L) * 100, (ty / MONDE_H) * 100, r.points) && emplacementValide(tx, ty, 7.5, 22)) { // Dans le marais et libre.
					motifs.push({ x: tx, y: ty, esp: 22, svg: svgHerbeMaraisRelief(tx, ty, 0.9 + rng() * 0.24) }); // Pose les herbes de marais.
				} // Fin validation.
			} // Fin boucle région marais.
		}); // Fin régions marais.

		let minX = 40, maxX = MONDE_L - 40, minY = 40, maxY = MONDE_H - 40; // Bornes par défaut sur le continent.
		if (contour && contour.length >= 3) { // Adapte la grille à l'étendue réelle du continent.
			minX = Infinity; maxX = -Infinity; minY = Infinity; maxY = -Infinity; // Réinitialise les bornes.
			contour.forEach(function (p) { // Parcourt les sommets du continent.
				const px = (p.x / 100) * MONDE_L, py = (p.y / 100) * MONDE_H; // Coordonnées monde.
				if (px < minX) minX = px; if (px > maxX) maxX = px; // Bornes X.
				if (py < minY) minY = py; if (py > maxY) maxY = py; // Bornes Y.
			}); // Fin bornes continent.
		} // Fin adaptation continent.

		const centresLieuxPx = lieuxParchemin.map(function (l) { // Positions monde des lieux pour repérer les grands vides.
			return [(l.x / 100) * MONDE_L, (l.y / 100) * MONDE_H]; // Paire [px, py].
		}); // Fin centres lieux.
		function loinDeToutLieu(x, y, distMin) { // Indique si un point se trouve dans un grand vide loin des lieux.
			for (let i = 0; i < centresLieuxPx.length; i += 1) { // Compare à chaque lieu du parchemin.
				if (Math.hypot(x - centresLieuxPx[i][0], y - centresLieuxPx[i][1]) < distMin) return false; // Trop près d'un lieu existant.
			} // Fin boucle lieux.
			return true; // Point situé dans un grand vide.
		} // Fin loinDeToutLieu.

		const pasVideX = 148; // Espacement horizontal pour chercher les grands vides à habiller.
		const pasVideY = 122; // Espacement vertical des zones candidates.
		let idxCelluleVide = 0; // Compteur stable pour alterner bosquets d'arbres et groupes de collines.
		for (let vy = minY + 64; vy < maxY - 52; vy += pasVideY) { // Parcourt le continent du nord au sud.
			const decVide = (idxCelluleVide % 2) * (pasVideX * 0.48); // Quinconce naturel.
			for (let vx = minX + 68 + decVide; vx < maxX - 52; vx += pasVideX) { // Parcourt d'ouest en est.
				const rng = creerHasardFixe(hacherTexte("vide:" + Math.round(vx) + ":" + Math.round(vy))); // Hasard fixe de la cellule.
				const cx = vx + (rng() - 0.5) * 56; // Centre X décalé du petit groupe.
				const cy = vy + (rng() - 0.5) * 44; // Centre Y décalé du petit groupe.
				if (!loinDeToutLieu(cx, cy, 92)) continue; // Réserve ces groupes uniquement aux grands vides entre les lieux.
				const estGroupeCollines = ((Math.round(vx / 90) + Math.round(vy / 90)) % 2 === 0) ? (rng() < 0.58) : (rng() < 0.38); // Alterne bosquets et collines.
				if (estGroupeCollines) { // Pose un petit groupe de 2 à 4 collines / monts en chaîne douce.
					const nbMonts = 3 + (rng() < 0.45 ? 1 : 0); // Taille du groupe de collines.
					for (let m = 0; m < nbMonts; m += 1) { // Place chaque colline du groupe.
						const ox = (m - (nbMonts - 1) * 0.5) * (21 + rng() * 6) + (rng() - 0.5) * 8; // Alignement est-ouest naturel.
						const oy = (rng() - 0.5) * 18; // Léger décalage nord-sud.
						const echM = 0.82 + rng() * 0.28; // Taille douce.
						if (emplacementValide(cx + ox, cy + oy, 8.5, 19)) { // Respecte toutes les règles d'évitement.
							motifs.push({ x: cx + ox, y: cy + oy, esp: 19, svg: svgPetiteMontagneRelief(cx + ox, cy + oy, echM, m + 1) }); // Ajoute la colline.
						} // Fin validation colline du vide.
					} // Fin boucle collines du vide.
				} else { // Pose un petit bosquet de 3 à 5 arbres groupés dans le vide.
					const nbArbres = 4 + (rng() < 0.5 ? 1 : 0); // Taille du petit bosquet.
					for (let a = 0; a < nbArbres; a += 1) { // Place chaque arbre du bosquet.
						const angA = (a / nbArbres) * Math.PI * 2 + rng() * 0.7; // Répartition autour du centre du bosquet.
						const radA = (a === 0 ? 3 : 14) + rng() * 15; // Coeur et bord du bosquet.
						const ax = cx + Math.cos(angA) * radA; // Position X de l'arbre.
						const ay = cy + Math.sin(angA) * radA * 0.82; // Position Y de l'arbre.
						const echA = 0.82 + rng() * 0.28; // Taille douce.
						if (emplacementValide(ax, ay, 6.5, 14.5)) { // Respecte toutes les règles d'évitement.
							motifs.push({ x: ax, y: ay, esp: 14.5, svg: svgPetitArbreRelief(ax, ay, echA, a) }); // Ajoute l'arbre du bosquet.
						} // Fin validation arbre du vide.
					} // Fin boucle arbres du vide.
				} // Fin choix collines ou bosquet.
			} // Fin colonnes grands vides.
			idxCelluleVide += 1; // Rangée suivante.
		} // Fin rangées grands vides.

		const pasPlaineX = 102; // Espacement horizontal modéré pour ponctuer les plaines restantes.
		const pasPlaineY = 86; // Espacement vertical modéré.
		let rangPlaine = 0; // Compteur de rangée pour quinconce.
		for (let gy = minY + 46; gy < maxY - 38; gy += pasPlaineY) { // Parcourt les rangées de plaines.
			const decalX = (rangPlaine % 2) * (pasPlaineX * 0.5); // Quinconce une ligne sur deux.
			for (let gx = minX + 50 + decalX; gx < maxX - 38; gx += pasPlaineX) { // Parcourt les colonnes de plaines.
				const rng = creerHasardFixe(hacherTexte("plaine:" + Math.round(gx) + ":" + Math.round(gy))); // Hasard fixe par cellule.
				if (rng() < 0.22) continue; // Saute quelques cellules pour éviter tout effet de grille régulière.
				const tx = gx + (rng() - 0.5) * 54; // Décalage horizontal naturel fixe.
				const ty = gy + (rng() - 0.5) * 44; // Décalage vertical naturel fixe.
				const ech = 0.86 + rng() * 0.30; // Taille discrète fixe.
				if (emplacementValide(tx, ty, 6, 36)) { // Loin des bosquets, monts, routes, rivières, noms et côtes.
					motifs.push({ x: tx, y: ty, esp: 36, svg: svgTouffePlaineRelief(tx, ty, ech) }); // Ajoute la petite touffe de plaine.
				} // Fin validation touffe.
			} // Fin colonnes plaines.
			rangPlaine += 1; // Rangée suivante.
		} // Fin rangées plaines.

		motifs.sort(function (a, b) { return a.y - b.y; }); // Trie du nord au sud pour un dessin naturel.
		return motifs.map(function (m) { return m.svg; }).join(""); // Assemble tous les motifs SVG à l'encre.
	} // Fin genererReliefDiscretParchemin.

	function svgRoseDesVentsFixe() { // Dessine une rose des vents à l'encre inspirée de fenetre_carte.gd, toujours lisible en bas à gauche.
		return '<svg class="hc-apercu-rose-fixe" viewBox="-32 -40 64 72" aria-hidden="true">' + // Cadre fixe de la rose des vents.
			'<circle cx="0" cy="0" r="18" fill="none" stroke="' + PALETTE.encre + '" stroke-width="1" opacity="0.45"/>' + // Anneau fin extérieur.
			'<circle cx="0" cy="0" r="15" fill="none" stroke="' + PALETTE.encre + '" stroke-width="0.7" stroke-dasharray="2 2.5" opacity="0.4"/>' + // Cercle gradué discret.
			'<line x1="-11" y1="-11" x2="11" y2="11" stroke="' + PALETTE.encre + '" stroke-width="1.2"/>' + // Diagonale NO-SE.
			'<line x1="-11" y1="11" x2="11" y2="-11" stroke="' + PALETTE.encre + '" stroke-width="1.2"/>' + // Diagonale SO-NE.
			'<polygon points="0,-24 -4.2,-4.2 0,0" fill="' + PALETTE.encre + '"/>' + // Moitié sombre pointe Nord.
			'<polygon points="0,-24 4.2,-4.2 0,0" fill="' + PALETTE.parcheminCentre + '" stroke="' + PALETTE.encre + '" stroke-width="1"/>' + // Moitié claire pointe Nord.
			'<polygon points="0,22 -3.6,3.6 3.6,3.6" fill="' + PALETTE.encre + '" opacity="0.82"/>' + // Pointe Sud.
			'<polygon points="-22,0 -3.6,-3.6 -3.6,3.6" fill="' + PALETTE.encre + '" opacity="0.82"/>' + // Pointe Ouest.
			'<polygon points="22,0 3.6,-3.6 3.6,3.6" fill="' + PALETTE.encre + '" opacity="0.82"/>' + // Pointe Est.
			'<circle cx="0" cy="0" r="2.2" fill="' + PALETTE.parcheminCentre + '" stroke="' + PALETTE.encre + '" stroke-width="1.1"/>' + // Moyeu central.
			'<text x="0" y="-27" text-anchor="middle" fill="' + PALETTE.encre + '" font-family="Georgia, serif" font-size="11.5" font-weight="700">N</text>' + // Lettre N à l'encre.
			'</svg>'; // Fin rose des vents fixe.
	} // Fin svgRoseDesVentsFixe.

	function lireBrouillon() { // Lit le brouillon dans localStorage sans planter.
		try { // Protège contre un stockage bloqué ou corrompu.
			const brut = localStorage.getItem(CLE_BROUILLON); // Lit la chaîne brute.
			if (!brut) return null; // Rien à charger.
			const parsed = JSON.parse(brut); // Analyse le JSON.
			return parsed && Array.isArray(parsed.ops) ? parsed : null; // Vérifie le format attendu.
		} catch (e) { // En cas d'erreur de lecture.
			return null; // Ignore le brouillon illisible.
		} // Fin try/catch.
	} // Fin lireBrouillon.

	function ecrireBrouillon(ops) { // Enregistre ou efface le brouillon localStorage.
		try { // Protège si localStorage est indisponible.
			if (!ops || ops.length === 0) localStorage.removeItem(CLE_BROUILLON); // Efface si aucun changement.
			else localStorage.setItem(CLE_BROUILLON, JSON.stringify({ ops: ops })); // Sauvegarde les opérations.
		} catch (e) { /* Ignore si stockage bloqué. */ } // Fin try/catch.
	} // Fin ecrireBrouillon.

	function trouverLieu(etat, id) { // Cherche un lieu par son id.
		return etat.lieux.find(function (l) { return l.id === id; }) || null; // Renvoie le lieu ou null.
	} // Fin trouverLieu.

	function trouverTrait(etat, id) { // Cherche un trait par son id.
		return etat.traits.find(function (t) { return t.id === id; }) || null; // Renvoie le trait ou null.
	} // Fin trouverTrait.

	function distanceAuto(a, b) { // Calcule la distance en jours de marche entre deux lieux selon leur position.
		if (!a || !b) return 0; // Sécurité si un lieu manque.
		return arrondir1(Math.hypot(b.x - a.x, b.y - a.y) / PCT_PAR_JOUR); // Distance euclidienne convertie avec l'échelle.
	} // Fin distanceAuto.

	function distanceRoute(etat, trait) { // Renvoie la distance effective d'une route et si elle est manuelle.
		if (typeof trait.distance === "number" && !isNaN(trait.distance) && trait.distance >= 0) { // Priorité à la distance saisie à la main.
			return { jours: arrondir1(trait.distance), manuelle: true }; // Distance manuelle.
		} // Fin cas manuel.
		const a = trouverLieu(etat, trait.de); // Lieu de départ.
		const b = trouverLieu(etat, trait.vers); // Lieu d'arrivée.
		return { jours: distanceAuto(a, b), manuelle: false }; // Distance calculée depuis les positions.
	} // Fin distanceRoute.

	function calculerDistancesDepuis(etat, idDepart) { // Calcule et trie les distances depuis un lieu vers tous les autres.
		const depart = trouverLieu(etat, idDepart); // Lieu de référence.
		if (!depart) return []; // Retourne vide si introuvable.
		const adj = {}; // Liste d'adjacence des routes par id de lieu.
		etat.lieux.forEach(function (l) { adj[l.id] = []; }); // Initialise les listes.
		etat.traits.forEach(function (t) { // Ajoute chaque route bidirectionnelle au graphe.
			if (t.genre !== "route" || t.mode !== "cases") return; // Ignore rivières et tracés libres.
			if (!adj[t.de] || !adj[t.vers]) return; // Ignore si un lieu manque.
			const d = distanceRoute(etat, t).jours; // Coût en jours de cette route.
			adj[t.de].push({ vers: t.vers, jours: d }); // Sens aller.
			adj[t.vers].push({ vers: t.de, jours: d }); // Sens retour.
		}); // Fin construction graphe.

		const dist = {}; // Plus courte distance connue par route depuis le départ.
		const vus = {}; // Lieux déjà traités par Dijkstra.
		dist[idDepart] = 0; // Distance nulle au départ.
		for (let i = 0; i < etat.lieux.length; i++) { // Parcourt au plus N sommets.
			let u = null; // Sommet non visité le plus proche.
			Object.keys(dist).forEach(function (id) { // Cherche le minimum courant.
				if (!vus[id] && (u === null || dist[id] < dist[u])) u = id; // Retient le plus proche.
			}); // Fin recherche min.
			if (u === null) break; // Plus aucun sommet atteignable.
			vus[u] = true; // Marque u comme traité.
			(adj[u] || []).forEach(function (arete) { // Relâche les voisins de u.
				const cand = dist[u] + arete.jours; // Distance candidate.
				if (dist[arete.vers] === undefined || cand < dist[arete.vers]) dist[arete.vers] = cand; // Met à jour si plus court.
			}); // Fin voisins.
		} // Fin Dijkstra.

		return etat.lieux // Construit la liste triée pour tous les autres lieux.
			.filter(function (l) { return l.id !== idDepart; }) // Exclut le lieu lui-même.
			.map(function (l) { // Calcule l'entrée de distance.
				const parRoute = dist[l.id] !== undefined; // Vrai si un chemin de routes existe.
				return { // Objet résultat.
					lieu: l, // Lieu cible.
					jours: parRoute ? arrondir1(dist[l.id]) : distanceAuto(depart, l), // Distance par route ou à vol d'oiseau.
					parRoute: parRoute // Indique le mode de calcul.
				}; // Fin objet.
			}) // Fin map.
			.sort(function (x, y) { // Trie du plus proche au plus loin.
				if (x.jours !== y.jours) return x.jours - y.jours; // Compare les jours.
				return x.lieu.nom.localeCompare(y.lieu.nom); // Départage par nom.
			}); // Fin tri.
	} // Fin calculerDistancesDepuis.

	function appliquerOpsSurDonnees(cible, ops) { // Applique une liste d'opérations sur { regions, lieux, traits }.
		if (!cible || !Array.isArray(cible.lieux) || !Array.isArray(ops)) return; // Vérifie la validité.
		if (!Array.isArray(cible.regions)) cible.regions = []; // Garantit le tableau regions.
		if (!Array.isArray(cible.traits)) cible.traits = []; // Garantit le tableau traits.

		ops.forEach(function (op) { // Passe 0 : ajouts, modifications et retraits de régions.
			if (!op) return; // Ignore les entrées vides.
			if (op.type === "region_ajoutee" && op.region && op.region.id) { // Ajout de région.
				if (!cible.regions.some(function (r) { return r.id === op.region.id; })) { // Évite les doublons.
					cible.regions.push(copier(op.region)); // Ajoute la région.
				} // Fin test doublon.
			} else if (op.type === "region_modifiee" && op.id && op.region) { // Modification de région.
				const idx = cible.regions.findIndex(function (r) { return r.id === op.id; }); // Cherche la région.
				if (idx !== -1) cible.regions[idx] = copier(op.region); // Remplace par la version modifiée.
			} else if (op.type === "region_retiree" && op.id) { // Retrait de région.
				cible.regions = cible.regions.filter(function (r) { return r.id !== op.id; }); // Retire la région.
			} else if (op.type === "contour_modifie" && Array.isArray(op.contour)) { // Modification du contour du monde.
				cible.contour = copier(op.contour); // Applique les nouveaux sommets du contour.
			} // Fin cas région.
		}); // Fin passe 0.

		ops.forEach(function (op) { // Passe 1 : ajouts de lieux.
			if (op && op.type === "lieu_ajoute" && op.lieu && op.lieu.id) { // Vérifie l'opération d'ajout.
				if (!cible.lieux.some(function (l) { return l.id === op.lieu.id; })) { // Évite les doublons.
					cible.lieux.push(copier(op.lieu)); // Ajoute la copie du lieu.
				} // Fin test doublon.
			} // Fin cas lieu_ajoute.
		}); // Fin passe 1.

		ops.forEach(function (op) { // Passe 2 : modifications de lieux.
			if (op && op.type === "lieu_modifie" && op.id && op.champs) { // Vérifie l'opération de modification.
				const l = cible.lieux.find(function (x) { return x.id === op.id; }); // Cherche le lieu cible.
				if (l) { // Si trouvé.
					Object.keys(op.champs).forEach(function (c) { // Parcourt chaque champ modifié.
						l[c] = copier(op.champs[c].apres); // Applique la nouvelle valeur.
					}); // Fin boucle champs.
				} // Fin si trouvé.
			} // Fin cas lieu_modifie.
		}); // Fin passe 2.

		ops.forEach(function (op) { // Passe 3 : retraits de lieux et traits liés.
			if (op && op.type === "lieu_retire" && op.id) { // Vérifie l'opération de retrait.
				cible.lieux = cible.lieux.filter(function (x) { return x.id !== op.id; }); // Retire le lieu.
				cible.traits = cible.traits.filter(function (t) { return t.de !== op.id && t.vers !== op.id; }); // Retire ses traits reliés.
			} // Fin cas lieu_retire.
		}); // Fin passe 3.

		ops.forEach(function (op) { // Passe 4 : ajouts de traits.
			if (op && op.type === "trait_ajoute" && op.trait && op.trait.id) { // Vérifie l'opération d'ajout de trait.
				if (!cible.traits.some(function (t) { return t.id === op.trait.id; })) { // Évite les doublons.
					cible.traits.push(copier(op.trait)); // Ajoute le trait.
				} // Fin test doublon.
			} // Fin cas trait_ajoute.
		}); // Fin passe 4.

		ops.forEach(function (op) { // Passe 5 : retraits de traits.
			if (op && op.type === "trait_retire" && op.id) { // Vérifie l'opération de retrait de trait.
				cible.traits = cible.traits.filter(function (t) { return t.id !== op.id; }); // Retire le trait.
			} // Fin cas trait_retire.
		}); // Fin passe 5.

		ops.forEach(function (op) { // Passe 6 : couleurs personnalisées des types de lieux.
			if (op && op.type === "couleurs_types_modifiees" && op.couleurs_types && typeof op.couleurs_types === "object") { // Vérifie l'opération.
				cible.couleurs_types = normaliserCouleursTypes(op.couleurs_types); // Applique les couleurs des types.
			} // Fin cas couleurs_types_modifiees.
			if (op && op.type === "types_visibles_modifies" && op.types_visibles && typeof op.types_visibles === "object") { // Vérifie l'opération.
				cible.types_visibles = Object.assign({}, cible.types_visibles, op.types_visibles); // Applique les cases cochées.
			} // Fin cas types_visibles_modifies.
			if (op && op.type === "decors_modifies" && Array.isArray(op.decors)) cible.decors = normaliserDecors(op.decors); // Applique la liste complète des décors posés.
		}); // Fin passe 6.
	} // Fin appliquerOpsSurDonnees.

	function calculerOps(base, etat) { // Compare base et état courant pour produire les ops.
		const ops = []; // Liste des opérations résultantes.
		const baseLieux = {}; // Index des lieux d'origine par id.
		const curLieux = {}; // Index des lieux courants par id.
		base.lieux.forEach(function (l) { baseLieux[l.id] = l; }); // Remplit l'index d'origine.
		etat.lieux.forEach(function (l) { curLieux[l.id] = l; }); // Remplit l'index courant.

		base.lieux.forEach(function (orig) { // Détecte les lieux retirés ou modifiés.
			const cur = curLieux[orig.id]; // Lieu courant correspondant.
			if (!cur) { // S'il n'existe plus.
				ops.push({ type: "lieu_retire", id: orig.id, dit: "Lieu « " + orig.nom + " » retiré." }); // Ajoute op de retrait.
				return; // Passe au lieu suivant.
			} // Fin cas retiré.
			const champs = {}; // Champs modifiés sur ce lieu.
			CHAMPS_TEXTE.forEach(function (c) { // Compare les champs texte.
				if ((cur[c] || "") !== (orig[c] || "")) champs[c] = { avant: orig[c], apres: cur[c] }; // Enregistre la différence.
			}); // Fin champs texte.
			CHAMPS_LISTE.forEach(function (c) { // Compare les champs tableaux.
				if (JSON.stringify(cur[c] || []) !== JSON.stringify(orig[c] || [])) { // Si la liste a changé.
					champs[c] = { avant: copier(orig[c] || []), apres: copier(cur[c] || []) }; // Enregistre avant/après.
				} // Fin test liste.
			}); // Fin champs liste.
			if (cur.x !== orig.x) champs.x = { avant: orig.x, apres: cur.x }; // Compare coordonnée X.
			if (cur.y !== orig.y) champs.y = { avant: orig.y, apres: cur.y }; // Compare coordonnée Y.
			if ((cur.visible_joueur !== false) !== (orig.visible_joueur !== false)) champs.visible_joueur = { avant: orig.visible_joueur !== false, apres: cur.visible_joueur !== false }; // Compare la case « Visible sur la carte du joueur ».
			if ((cur.niveau || null) !== (orig.niveau || null)) champs.niveau = { avant: orig.niveau || null, apres: cur.niveau || null }; // Compare niveau forcé.

			["taille", "danger"].forEach(function (c) { // Compare les nombres facultatifs.
				if ((cur[c] || null) !== (orig[c] || null)) champs[c] = { avant: orig[c] || null, apres: cur[c] || null }; // Enregistre la différence.
			}); // Fin nombres facultatifs.

			const cles = Object.keys(champs); // Liste des champs modifiés.
			if (cles.length === 0) return; // Aucun changement sur ce lieu.

			const diffs = []; // Résumé lisible des changements.
			if (champs.x || champs.y) diffs.push("déplacé (" + cur.x + "%, " + cur.y + "%)"); // Mentionne le déplacement.
			if (champs.nom) diffs.push("renommé « " + cur.nom + " »"); // Mentionne le renommage.
			if (champs.surnom) diffs.push("surnom modifié"); // Mentionne le surnom.
			if (champs.region) diffs.push("région : " + (cur.region || "aucune")); // Mentionne la région.
			if (champs.type) diffs.push("type : " + (cur.type || "auto")); // Mentionne le type.
			if (champs.niveau) diffs.push("niveau : " + (cur.niveau ? "niveau " + cur.niveau : "auto")); // Mentionne le niveau.
			if (champs.visible_joueur) diffs.push(cur.visible_joueur !== false ? "visible par le joueur" : "caché au joueur"); // Mentionne la visibilité.
			if (champs.role) diffs.push("rôle modifié"); // Mentionne le rôle.
			if (champs.details) diffs.push("détails modifiés"); // Mentionne les détails.
			if (champs.quartiers) diffs.push("quartiers (" + cur.quartiers.length + ")"); // Mentionne les quartiers.
			if (champs.pnj) diffs.push("PNJ (" + cur.pnj.length + ")"); // Mentionne les PNJ.
			if (champs.evenements) diffs.push("événements (" + cur.evenements.length + ")"); // Mentionne les événements.
			if (champs.missions) diffs.push("missions (" + cur.missions.length + ")"); // Mentionne les missions.
			if (champs.remarque) diffs.push("remarque modifiée"); // Mentionne la remarque.
			if (champs.icone) diffs.push("dessin changé"); // Mentionne le dessin.
			if (champs.taille) diffs.push("taille du dessin : " + (cur.taille || 1)); // Mentionne la taille.
			if (champs.danger) diffs.push("danger : " + (cur.danger || 0) + "/5"); // Mentionne le danger.
			if (champs.ambiance) diffs.push("ambiance : " + (cur.ambiance || "aucune")); // Mentionne l'ambiance.
			if (champs.a_faire) diffs.push("à faire (" + cur.a_faire.length + ")"); // Mentionne la liste à faire.
			if (champs.etat_jeu) diffs.push("état : " + cur.etat_jeu); // Mentionne l'état.
			if (champs.lieu_parent) diffs.push("lieu parent changé"); // Mentionne le parent.

			ops.push({ // Ajoute l'opération de modification.
				type: "lieu_modifie", // Type reconnu par appliquer_histoire.py.
				id: orig.id, // Identifiant du lieu.
				champs: champs, // Détail avant/après.
				dit: "Lieu « " + orig.nom + " » : " + diffs.join(", ") + "." // Phrase lisible.
			}); // Fin push.
		}); // Fin boucle orig.

		etat.lieux.forEach(function (cur) { // Détecte les lieux ajoutés.
			if (!baseLieux[cur.id]) { // S'il est absent de la base.
				ops.push({ // Ajoute l'opération de création.
					type: "lieu_ajoute", // Type reconnu par appliquer_histoire.py.
					id: cur.id, // Identifiant du nouveau lieu.
					lieu: copier(cur), // Données complètes du lieu.
					dit: "Lieu « " + cur.nom + " » ajouté (" + cur.x + "%, " + cur.y + "%)." // Phrase lisible.
				}); // Fin push.
			} // Fin test ajout.
		}); // Fin boucle cur.

		const baseTraits = {}; // Index des traits d'origine.
		const curTraits = {}; // Index des traits courants.
		base.traits.forEach(function (t) { baseTraits[t.id] = t; }); // Remplit l'index d'origine.
		etat.traits.forEach(function (t) { curTraits[t.id] = t; }); // Remplit l'index courant.

		base.traits.forEach(function (orig) { // Détecte les traits retirés.
			if (!curTraits[orig.id]) { // Si absent de l'état courant.
				const lib = orig.genre === "riviere" ? "Rivière" : "Route"; // Libellé lisible.
				ops.push({ type: "trait_retire", id: orig.id, dit: lib + " retirée." }); // Opération de retrait.
			} // Fin test retrait.
		}); // Fin boucle traits orig.

		etat.traits.forEach(function (cur) { // Détecte les traits ajoutés.
			if (!baseTraits[cur.id]) { // Si absent de la base.
				const lib = cur.genre === "riviere" ? "Rivière" : "Route"; // Libellé lisible.
				let prec = "à main levée"; // Précision par défaut.
				if (cur.mode === "cases") { // Si relié à deux lieux.
					const a = trouverLieu(etat, cur.de); // Lieu de départ.
					const b = trouverLieu(etat, cur.vers); // Lieu d'arrivée.
					prec = (a ? a.nom : cur.de) + " ↔ " + (b ? b.nom : cur.vers); // Noms reliés.
					if (typeof cur.distance === "number") prec += ", " + cur.distance + " j"; // Précise la distance manuelle si définie.
				} // Fin test mode cases.
				const traitCopie = copier(cur); // Copie du trait pour l'opération.
				if (traitCopie.distance === null || traitCopie.distance === undefined) delete traitCopie.distance; // N'envoie distance que si renseignée.
				ops.push({ type: "trait_ajoute", id: cur.id, trait: traitCopie, dit: lib + " ajoutée (" + prec + ")." }); // Opération d'ajout.
			} // Fin test ajout trait.
		}); // Fin boucle traits cur.

		const baseRegions = {}; // Index des régions d'origine par id.
		const curRegions = {}; // Index des régions courantes par id.
		(base.regions || []).forEach(function (r) { baseRegions[r.id] = r; }); // Remplit l'index d'origine.
		(etat.regions || []).forEach(function (r) { curRegions[r.id] = r; }); // Remplit l'index courant.

		(base.regions || []).forEach(function (orig) { // Détecte les régions retirées ou modifiées.
			const cur = curRegions[orig.id]; // Région courante.
			if (!cur) { // Si retirée.
				ops.push({ type: "region_retiree", id: orig.id, dit: "Région « " + orig.nom + " » retirée." }); // Opération de retrait.
				return; // Passe à la suivante.
			} // Fin retrait.
			if (orig.nom !== cur.nom || orig.couleur !== cur.couleur || (orig.type || "terre") !== (cur.type || "terre") || (orig.description || "") !== (cur.description || "") || JSON.stringify(orig.points) !== JSON.stringify(cur.points)) { // Si modifiée.
				ops.push({ type: "region_modifiee", id: orig.id, region: copier(cur), dit: "Région « " + cur.nom + " » modifiée." }); // Opération de modification.
			} // Fin modification.
		}); // Fin boucle régions d'origine.

		(etat.regions || []).forEach(function (cur) { // Détecte les régions ajoutées.
			if (!baseRegions[cur.id]) { // Si absente de la base.
				ops.push({ type: "region_ajoutee", id: cur.id, region: copier(cur), dit: "Région « " + cur.nom + " » ajoutée (" + cur.points.length + " sommets)." }); // Opération d'ajout.
			} // Fin ajout.
		}); // Fin boucle régions courantes.

		if (JSON.stringify(base.contour || []) !== JSON.stringify(etat.contour || [])) { // Détecte une modification du contour du monde.
			ops.push({ // Ajoute l'opération de modification du contour.
				type: "contour_modifie", // Type reconnu pour sauvegarder le contour.
				contour: copier(etat.contour || []), // Nouveaux sommets du contour.
				dit: "Contour du monde modifié (" + (etat.contour ? etat.contour.length : 0) + " sommets)." // Phrase lisible.
			}); // Fin push contour_modifie.
		} // Fin test contour.

		const baseCoul = normaliserCouleursTypes(base.couleurs_types); // Couleurs de types d'origine.
		const etatCoul = normaliserCouleursTypes(etat.couleurs_types); // Couleurs de types courantes.
		if (JSON.stringify(baseCoul) !== JSON.stringify(etatCoul)) { // Détecte un changement de couleur de type.
			ops.push({ // Ajoute l'opération sans casser les autres ops de carte.json.
				type: "couleurs_types_modifiees", // Type d'opération pour les couleurs des types.
				couleurs_types: etatCoul, // Table complète des couleurs choisies.
				dit: "Couleurs des types de lieux modifiées." // Phrase lisible.
			}); // Fin push couleurs_types_modifiees.
		} // Fin test couleurs_types.

		const baseVis = base.types_visibles || {}; // Types visibles en mode jeu à l'origine.
		const etatVis = etat.types_visibles || {}; // Types visibles en mode jeu maintenant.
		const visChange = Object.keys(etatVis).some(function (k) { return Boolean(etatVis[k]) !== Boolean(baseVis[k]); }); // Vrai si une case a changé.
		if (visChange) { // Envoie la table complète des cases cochées.
			ops.push({ type: "types_visibles_modifies", types_visibles: copier(etatVis), dit: "Types de lieux visibles en mode jeu modifiés." }); // Opération reconnue par appliquer_histoire.py.
		} // Fin test types visibles.

		if (JSON.stringify(base.decors || []) !== JSON.stringify(etat.decors || [])) { // Détecte un changement dans les décors posés.
			ops.push({ type: "decors_modifies", decors: copier(etat.decors || []), dit: "Décors de la carte modifiés (" + (etat.decors || []).length + " posés)." }); // Envoie la liste complète.
		} // Fin test décors.

		return ops; // Renvoie toutes les opérations calculées.
	} // Fin calculerOps.

	let compteurInstancesSvg = 0; // Compteur unique pour préfixer les clipPath SVG de chaque instance de carte.

	function monterCarte(racine, donnees, options) { // Monte la carte interactive dans racine.
		if (!racine) return null; // Sort si aucun conteneur fourni.
		const idClipBase = "hc-clip-" + (++compteurInstancesSvg); // Préfixe unique des masques mer/terre de cette carte.
		let cacheReliefCle = ""; // Clé géométrique du dernier relief discret calculé.
		let cacheReliefSvg = ""; // Dessin SVG du relief discret mis en cache pour un zoom et un pan fluides.
		const envoyerFn = options && typeof options.envoyer === "function" ? options.envoyer : null; // Callback d'envoi.
		const sourceBrute = normaliserDonnees(donnees); // Données d'origine du JSON.
		let base = copier(sourceBrute); // Base avec notes non lues déjà envoyées.
		let etat = copier(base); // État en cours d'édition.

		const brouillonInitial = lireBrouillon(); // Charge le brouillon local éventuel.
		if (brouillonInitial) appliquerOpsSurDonnees(etat, brouillonInitial.ops); // Applique le brouillon.

		let regionActive = VUE_COMPLETE; // Vue active par défaut : toute la carte.
		let selection = ""; // Id du lieu sélectionné dans la fiche.
		let selectionTrait = ""; // Id du trait sélectionné dans la fiche.
		let selectionRegion = ""; // Id de la région sélectionnée dans la fiche.
		let selectionDecor = ""; // Id du décor choisi dans la fiche.
		let acteTrajet = ""; // Trajet de l'histoire montré sur la carte : "" (caché), "tout" ou la clé d'un acte.
		const plisOuverts = {}; // Retient les parties ouvertes ou fermées des fiches.
		const histoire = { actes: [], missions: [] }; // Histoire écrite dans « La route de l'histoire ».
		if (options && options.histoire && Array.isArray(options.histoire.missions)) { // Si la page a donné l'histoire.
			histoire.actes = Array.isArray(options.histoire.actes) ? options.histoire.actes : []; // Actes dans l'ordre.
			const rangActe = {}; // Rang de chaque acte.
			histoire.actes.forEach(function (a, i) { rangActe[a.cle] = i; }); // Remplit les rangs.
			const rang = function (m) { return rangActe[m.acte] === undefined ? 99 : rangActe[m.acte]; }; // Acte inconnu : à la fin.
			histoire.missions = options.histoire.missions.slice().sort(function (a, b) { return (rang(a) - rang(b)) || ((a.ordre || 0) - (b.ordre || 0)); }); // Trie par acte puis par numéro.
		} // Fin lecture de l'histoire.
		let mode = "deplacer"; // deplacer | region | route_cases | riviere_cases | route_libre | riviere_libre.
		let departTrait = ""; // Id du 1er lieu cliqué en mode 2 lieux.
		let traceRegionEnCours = []; // Liste des sommets {x, y} pendant le tracé d'une région.
		let typeNouvelleRegion = "terre"; // Type de la prochaine région tracée ("terre" ou "eau").
		let lieuEnAttenteNouvelleRegion = ""; // Id du lieu à ranger dans la prochaine région créée.
		let filtreType = ""; // Filtre secondaire par type ou région (vide = tous).
		let ajoutOuvert = false; // Tiroir d'ajout de lieu.
		let confirmLieuId = ""; // Id du lieu en attente de 2e clic pour effacer.
		let confirmTraitId = ""; // Id du trait en attente de 2e clic pour effacer.
		let confirmRegionId = ""; // Id de la région en attente de 2e clic pour effacer.
		let envoiEnCours = false; // Indique si un envoi est en cours.
		let messageStatut = ""; // Message de statut affiché en bas.
		let typeStatut = ""; // Classe CSS du statut (rh-ok ou rh-err).
		let camX = 0; // Décalage horizontal de la caméra en pixels.
		let camY = 0; // Décalage vertical de la caméra en pixels.
		let camZoom = 1; // Niveau de zoom partagé entre l'éditeur et l'aperçu parchemin.
		let zoomMinAutorise = ZOOM_MIN; // Zoom minimal dynamique permettant toujours le cadrage complet.
		let dernierZoomApercu = 1; // Dernier zoom utilisé pour le niveau de détail de l'aperçu.
		let pleinEcran = false; // Indique si le mode plein écran est actif.
		let modeEdition = false; // Indique si le mode Modification est actif (false = Aperçu lecture seule par défaut).
		let pleinEcranVue = "editeur"; // Vue affichée en plein écran : "editeur" (carte de travail) | "apercu" (Mode jeu parchemin).
		let menuOuvert = false; // Indique si le menu gauche ☰ est ouvert en plein écran.
		let panneauDroitOuvert = false; // Indique si le panneau droit de fiche est ouvert en plein écran.
		let natifFullscreenActif = false; // Indique si l'API Fullscreen du navigateur a réussi.
		let glissementEnCours = null; // Objet { annuler } du glissement en cours pour l'annuler avec Échap.
		const MAX_HISTORIQUE_ANNULATION = 50; // Taille minimale garantie de la pile d'annulation (50 crans).
		let historiqueAnnulation = []; // Pile des états précédents pour « ↩ Annuler la dernière modification ».
		let pileRetablissement = []; // Pile des états annulés pour Ctrl+Y (rétablir).
		let timerToastAnnulation = null; // Minuteur d'effacement du message « Annulé : ... » après 2 s.

		racine.innerHTML = '<div class="hc-boite">' + // Structure principale de la carte.
			'<button type="button" class="hc-pe-btn-menu" aria-label="Ouvrir le menu de la carte" aria-expanded="false"><span></span><span></span><span></span></button>' + // Bouton ☰ en haut à gauche (plein écran).
			'<div class="hc-pe-bandeau-edition" role="status" aria-live="polite">' + // Bandeau permanent en mode modification sur une seule ligne.
			'<span class="hc-pe-bandeau-titre" title="Mode modification">✏️ Modif</span>' + // Rappel court avec icône du mode actif.
			'<button type="button" class="at-btn hc-pe-btn-annuler-haut" disabled title="Annuler la dernière modification (Ctrl+Z)">↩ Annuler</button>' + // Bouton compact d'annulation bien visible en haut.
			'<button type="button" class="at-btn hc-pe-btn-retablir-haut" disabled title="Rétablir la modification annulée (Ctrl+Y)" aria-label="Rétablir la modification annulée">↪</button>' + // Petite icône rétablir à côté.
			'<button type="button" class="at-btn hc-pe-btn-terminer" title="Quitter le mode modification">✓ Terminer</button>' + // Bouton compact pour quitter le mode modification.
			'</div>' + // Fin bandeau permanent.
			'<div class="hc-pe-toast-annulation" role="status" aria-live="polite"></div>' + // Message court « Annulé : ... » affiché 2 s.
			'<aside class="hc-pe-menu" aria-label="Menu de la carte"></aside>' + // Panneau menu gauche déroulant (plein écran).
			'<div class="hc-regions-barre"></div>' + // Barre d'onglets et gestion des régions.
			'<div class="hc-outils"></div>' + // Barre d'outils d'édition.
			'<div class="hc-aide"></div>' + // Phrase d'aide du mode actif.
			'<div class="hc-zone-collision"></div>' + // Alerte quand deux lieux se touchent.
			'<div class="hc-zone-ajout"></div>' + // Formulaire d'ajout de lieu.
			'<div class="hc-split"><div class="hc-zone-plateau"></div><div class="hc-zone-fiche"></div></div>' + // Carte et fiche côte à côte.
			'<div class="hc-zone-apercu"></div>' + // Aperçu parchemin en direct (comme dans le jeu).
			'<div class="hc-zone-listes"></div>' + // Listes repliables dessous.
			'<div class="hc-zone-pied"></div>' + // Pied de page avec changements et envoi.
			'</div>'; // Fin structure.

		const boite = racine.querySelector(".hc-boite"); // Conteneur principal (sert aussi de cible plein écran).
		const btnMenuPe = racine.querySelector(".hc-pe-btn-menu"); // Bouton ☰ en haut à gauche.
		const btnAnnulerHaut = racine.querySelector(".hc-pe-btn-annuler-haut"); // Bouton ↩ Annuler la dernière modification en haut.
		const btnRetablirHaut = racine.querySelector(".hc-pe-btn-retablir-haut"); // Petite icône ↪ Rétablir en haut.
		const btnTerminerEdition = racine.querySelector(".hc-pe-btn-terminer"); // Bouton Terminer du bandeau de modification.
		const toastAnnulation = racine.querySelector(".hc-pe-toast-annulation"); // Bannière courte « Annulé : ... ».
		const zMenuPe = racine.querySelector(".hc-pe-menu"); // Panneau menu gauche du plein écran.
		const zRegions = racine.querySelector(".hc-regions-barre"); // Zone des onglets de régions.
		const zOutils = racine.querySelector(".hc-outils"); // Zone des boutons outils.
		const zAide = racine.querySelector(".hc-aide"); // Zone du texte d'aide.
		const zCollision = racine.querySelector(".hc-zone-collision"); // Zone d'alerte de collision.
		const zAjout = racine.querySelector(".hc-zone-ajout"); // Zone du tiroir d'ajout.
		const zPlateau = racine.querySelector(".hc-zone-plateau"); // Zone du plateau caméra.
		const zFiche = racine.querySelector(".hc-zone-fiche"); // Zone de la fiche détaillée.
		const zApercu = racine.querySelector(".hc-zone-apercu"); // Zone de l'aperçu parchemin.
		const zListes = racine.querySelector(".hc-zone-listes"); // Zone des listes repliées.
		const zPied = racine.querySelector(".hc-zone-pied"); // Zone du pied de page.

		function trouverRegion(id) { // Cherche une région par son id (ou le contour du monde).
			if (id === ID_CONTOUR) { // Cas spécial du contour du monde.
				return { id: ID_CONTOUR, nom: "Contour du monde", couleur: "#4b7b9b", points: etat.contour || [], estContour: true }; // Objet virtuel éditable.
			} // Fin cas contour.
			return (etat.regions || []).find(function (r) { return r.id === id; }) || null; // Renvoie la région ou null.
		} // Fin trouverRegion.

		function lieuEstAffiche(l) { // Filtre unique : indique si un lieu s'affiche selon visible_joueur et le mode Modification.
			if (!l) return false; // Ignore un lieu inexistant.
			if (pleinEcran && modeEdition) return true; // En mode Modification plein écran, tous les lieux restent visibles pour pouvoir les éditer.
			return l.visible_joueur !== false; // En lecture, aperçu ou mode jeu, seuls les lieux visibles au joueur s'affichent.
		} // Fin lieuEstAffiche.

		function traitEstAffiche(t) { // Indique si un trait (route ou rivière) doit s'afficher selon ses extrémités.
			if (!t) return false; // Ignore un trait inexistant.
			if (t.mode !== "cases") return true; // Les tracés libres restent toujours affichés.
			return lieuEstAffiche(trouverLieu(etat, t.de)) && lieuEstAffiche(trouverLieu(etat, t.vers)); // Cache le trait si une extrémité est un lieu caché hors Modification.
		} // Fin traitEstAffiche.

		function correspondAuFiltre(l) { // Indique si un lieu correspond au filtre actif (type, état ou région).
			if (!filtreType) return true; // Aucun filtre actif : tout est affiché.
			if (filtreType.indexOf("type:") === 0) { // Filtre par type de lieu.
				return devinerTypeLieu(l) === filtreType.slice(5); // Compare au type du lieu.
			} // Fin filtre type.
			if (filtreType.indexOf("etat:") === 0) { // Filtre par état (fait / prevu / secret).
				return (l.etat_jeu || "prevu") === filtreType.slice(5); // Compare à l'état du lieu.
			} // Fin filtre état.
			if (filtreType.indexOf("region:") === 0) { // Filtre par région.
				const cibleReg = filtreType.slice(7); // Nom ou marqueur sans région.
				const regLieu = (l.region || "").trim(); // Région du lieu.
				return cibleReg === REGION_VIDE ? !regLieu : regLieu === cibleReg; // Compare à la région cible.
			} // Fin filtre région.
			return devinerTypeLieu(l) === filtreType; // Repli compatibilité simple.
		} // Fin correspondAuFiltre.

		function trouverRegionParNom(nom) { // Cherche une région par son nom.
			return (etat.regions || []).find(function (r) { return r.nom === nom; }) || null; // Renvoie la région ou null.
		} // Fin trouverRegionParNom.

		function regionsVisibles() { // Renvoie les régions à afficher selon la vue active.
			if (regionActive === VUE_COMPLETE) return etat.regions || []; // Toutes les régions sur Toute la carte.
			if (regionActive === REGION_VIDE) return []; // Aucune frontière en Sans région.
			return (etat.regions || []).filter(function (r) { return r.nom === regionActive; }); // Uniquement la région active.
		} // Fin regionsVisibles.

		function recalculerRegionsLieux() { // Met à jour le champ region de chaque lieu selon les frontières.
			etat.lieux.forEach(function (l) { // Parcourt tous les lieux.
				l.region = regionPourPoint(etat.regions, l.x, l.y); // Calcule la région englobante.
			}); // Fin boucle lieux.
		} // Fin recalculerRegionsLieux.

		function listeRegions() { // Construit la liste ordonnée des régions géographiques existantes.
			const vues = (etat.regions || []).map(function (r) { return r.nom; }); // Noms des régions avec frontière.
			const aSansRegion = etat.lieux.some(function (l) { return lieuEstAffiche(l) && !(l.region || "").trim(); }); // Vérifie s'il reste des lieux affichés hors frontière.
			if (aSansRegion || vues.length === 0) vues.push(REGION_VIDE); // Ajoute « Sans région » si besoin.
			return vues; // Retourne la liste complète.
		} // Fin listeRegions.

		function libelleRegion(r) { // Renvoie le nom lisible d'une région.
			return r === REGION_VIDE ? "Sans région" : r; // Remplace le marqueur interne.
		} // Fin libelleRegion.

		function lieuxDeRegion(r) { // Renvoie les lieux affichés appartenant à la région r (ou tous en vue complète).
			const affiches = etat.lieux.filter(lieuEstAffiche); // Applique le filtre unique de visibilité joueur.
			if (r === VUE_COMPLETE) return affiches; // Tous les lieux affichés du chapitre 1.
			return affiches.filter(function (l) { // Filtre les lieux affichés.
				const reg = (l.region || "").trim(); // Région du lieu.
				return r === REGION_VIDE ? !reg : reg === r; // Compare au filtre actif.
			}); // Fin filtre.
		} // Fin lieuxDeRegion.

		function assurerRegionValide() { // Vérifie que regionActive existe encore sans sélectionner de lieu à la place de l'utilisateur.
			const regs = [VUE_COMPLETE].concat(listeRegions()); // Toute la carte + régions existantes.
			if (regs.indexOf(regionActive) === -1) regionActive = regs[0]; // Sélectionne la 1re vue si besoin.
			const dansReg = lieuxDeRegion(regionActive); // Lieux de la région active.
			if (selection && !dansReg.some(function (l) { return l.id === selection; })) { // Si le lieu sélectionné n'est plus dans cette vue.
				selection = ""; // Efface la sélection sans entourer un autre lieu par défaut.
			} // Fin vérification sélection.
		} // Fin assurerRegionValide.

		function tableauActif() { // Renvoie la fenêtre caméra visible (éditeur ou aperçu selon la vue).
			if (!pleinEcran) return zApercu.querySelector(".hc-apercu-tableau"); // En page normale, seul l'aperçu parchemin est visible.
			if (pleinEcran && pleinEcranVue === "apercu") return zApercu.querySelector(".hc-apercu-tableau") || zPlateau.querySelector(".hc-tableau"); // Aperçu en plein écran.
			return zPlateau.querySelector(".hc-tableau") || zApercu.querySelector(".hc-apercu-tableau"); // Éditeur par défaut.
		} // Fin tableauActif.

		function calculerEtendueMonde() { // Calcule la boîte englobante de tout le contenu + grande marge (~60 %, min 600 px).
			let minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity; // Bornes brutes du contenu.
			let aContenu = false; // Indique si au moins un élément est présent.

			function inclure(px, py) { // Étend la boîte pour inclure un point en pixels monde.
				if (!isFinite(px) || !isFinite(py)) return; // Ignore les valeurs invalides.
				aContenu = true; // Marque la boîte comme non vide.
				if (px < minX) minX = px; // Borne gauche.
				if (px > maxX) maxX = px; // Borne droite.
				if (py < minY) minY = py; // Borne haute.
				if (py > maxY) maxY = py; // Borne basse.
			} // Fin inclure.

			etat.lieux.forEach(function (l) { // Inclut tous les lieux.
				inclure((l.x / 100) * MONDE_L, (l.y / 100) * MONDE_H); // Position du lieu.
			}); // Fin boucle lieux.
			etat.regions.forEach(function (r) { // Inclut tous les sommets de régions.
				if (!Array.isArray(r.points)) return; // Sécurité.
				r.points.forEach(function (p) { inclure((p.x / 100) * MONDE_L, (p.y / 100) * MONDE_H); }); // Sommet.
			}); // Fin boucle régions.
			etat.traits.forEach(function (t) { // Inclut toutes les routes et rivières.
				if (t.mode === "cases") { // Trait reliant deux lieux.
					const a = trouverLieu(etat, t.de); // Lieu de départ.
					const b = trouverLieu(etat, t.vers); // Lieu d'arrivée.
					if (a) inclure((a.x / 100) * MONDE_L, (a.y / 100) * MONDE_H); // Point départ.
					if (b) inclure((b.x / 100) * MONDE_L, (b.y / 100) * MONDE_H); // Point arrivée.
				} else if (Array.isArray(t.points)) { // Trait libre.
					t.points.forEach(function (p) { inclure((p[0] / 100) * MONDE_L, (p[1] / 100) * MONDE_H); }); // Point du tracé.
				} // Fin type trait.
			}); // Fin boucle traits.
			if (Array.isArray(etat.contour)) { // Inclut le contour du continent.
				etat.contour.forEach(function (p) { inclure((p.x / 100) * MONDE_L, (p.y / 100) * MONDE_H); }); // Sommet du contour.
			} // Fin contour.
			traceRegionEnCours.forEach(function (p) { // Inclut le tracé de région en cours.
				inclure((p.x / 100) * MONDE_L, (p.y / 100) * MONDE_H); // Coin en cours.
			}); // Fin tracé en cours.

			if (!aContenu) { minX = 0; minY = 0; maxX = MONDE_L; maxY = MONDE_H; } // Repli sur le monde initial si vide.
			const bw = Math.max(400, maxX - minX); // Largeur brute minimale.
			const bh = Math.max(300, maxY - minY); // Hauteur brute minimale.
			const margeX = Math.max(600, Math.round(bw * 0.6)); // Grande marge horizontale (~60 %, au moins 600 px).
			const margeY = Math.max(600, Math.round(bh * 0.6)); // Grande marge verticale (~60 %, au moins 600 px).
			minX = Math.floor(minX - margeX); // Étend à gauche.
			maxX = Math.ceil(maxX + margeX); // Étend à droite.
			minY = Math.floor(minY - margeY); // Étend en haut.
			maxY = Math.ceil(maxY + margeY); // Étend en bas.
			return { // Retourne l'étendue complète et son centre.
				minX: minX, minY: minY, maxX: maxX, maxY: maxY, // Bornes en pixels monde.
				l: maxX - minX, h: maxY - minY, // Largeur et hauteur totales.
				cx: (minX + maxX) / 2, cy: (minY + maxY) / 2 // Centre de l'étendue.
			}; // Fin retour.
		} // Fin calculerEtendueMonde.

		function synchroniserEtendueSvg() { // Met à jour la grille et les calques SVG sur l'étendue courante du monde.
			const etendue = calculerEtendueMonde(); // Étendue actuelle du monde.
			const vb = etendue.minX + " " + etendue.minY + " " + etendue.l + " " + etendue.h; // Attribut viewBox commun.
			const grille = zPlateau.querySelector(".hc-grille"); // Grille de fond de l'éditeur.
			if (grille) { // Aligne la grille sur toute l'étendue.
				grille.style.left = etendue.minX + "px"; // Position gauche.
				grille.style.top = etendue.minY + "px"; // Position haute.
				grille.style.width = etendue.l + "px"; // Largeur.
				grille.style.height = etendue.h + "px"; // Hauteur.
				grille.style.backgroundPosition = (-etendue.minX) + "px " + (-etendue.minY) + "px"; // Garde le pas de 70 px aligné sur (0, 0).
			} // Fin grille.
			const svgEd = zPlateau.querySelector(".hc-svg"); // Calque SVG de l'éditeur.
			if (svgEd) { // Redimensionne le SVG éditeur.
				svgEd.style.left = etendue.minX + "px"; // Position gauche.
				svgEd.style.top = etendue.minY + "px"; // Position haute.
				svgEd.style.width = etendue.l + "px"; // Largeur.
				svgEd.style.height = etendue.h + "px"; // Hauteur.
				svgEd.setAttribute("viewBox", vb); // Met à jour le viewBox.
			} // Fin svg éditeur.
			const svgAp = zApercu.querySelector(".hc-apercu-svg"); // Calque SVG de l'aperçu parchemin.
			if (svgAp) { // Étend largement le SVG parchemin pour que la mer couvre tout l'écran à tous les zooms.
				const apX = etendue.minX - MARGE_MER_SVG; // Bord gauche très large pour la mer.
				const apY = etendue.minY - MARGE_MER_SVG; // Bord haut très large pour la mer.
				const apL = etendue.l + MARGE_MER_SVG * 2; // Largeur couvrant tout l'écran même à 35 %.
				const apH = etendue.h + MARGE_MER_SVG * 2; // Hauteur couvrant tout l'écran même à 35 %.
				svgAp.style.left = apX + "px"; // Position gauche alignée 1:1 avec le monde.
				svgAp.style.top = apY + "px"; // Position haute alignée 1:1 avec le monde.
				svgAp.style.width = apL + "px"; // Largeur étendue.
				svgAp.style.height = apH + "px"; // Hauteur étendue.
				svgAp.setAttribute("viewBox", apX + " " + apY + " " + apL + " " + apH); // Met à jour le viewBox étendu.
			} // Fin svg parchemin.
		} // Fin synchroniserEtendueSvg.

		function bornerCamera(x, y, z, tableauRef) { // Limite la caméra à l'étendue dynamique du monde (+ marge de visibilité).
			const tableau = tableauRef || tableauActif(); // Fenêtre de référence.
			const vw = tableau && tableau.clientWidth ? tableau.clientWidth : 800; // Largeur visible.
			const vh = tableau && tableau.clientHeight ? tableau.clientHeight : 470; // Hauteur visible.
			const zoom = typeof z === "number" ? z : camZoom; // Zoom utilisé.
			const et = calculerEtendueMonde(); // Étendue dynamique du monde.
			const minX = Math.min(vw / 2 - et.cx * zoom, vw - et.maxX * zoom - 80); // Borne gauche selon étendue et zoom.
			const maxX = Math.max(vw / 2 - et.cx * zoom, -et.minX * zoom + 80); // Borne droite selon étendue et zoom.
			const minY = Math.min(vh / 2 - et.cy * zoom, vh - et.maxY * zoom - 80); // Borne haute selon étendue et zoom.
			const maxY = Math.max(vh / 2 - et.cy * zoom, -et.minY * zoom + 80); // Borne basse selon étendue et zoom.
			return { // Renvoie les coordonnées bornées.
				x: Math.round(borner(x, minX, maxX)), // Borne horizontale.
				y: Math.round(borner(y, minY, maxY)) // Borne verticale.
			}; // Fin retour.
		} // Fin bornerCamera.

		function appliquerSeuilsTableau(tableau) { // Met à jour les attributs de visibilité par niveau sur le tableau éditeur.
			if (!tableau) return; // Sort si le tableau est absent.
			tableau.dataset.zoomNiv2 = camZoom >= ZOOM_SEUIL_NIVEAU_2 ? "1" : "0"; // Affiche ou réduit les lieux niveau 2.
			tableau.dataset.zoomNiv3 = camZoom >= ZOOM_SEUIL_NIVEAU_3 ? "1" : "0"; // Affiche ou réduit les lieux niveau 3.
			tableau.dataset.zoomNiv4 = camZoom >= ZOOM_SEUIL_NIVEAU_4 ? "1" : "0"; // Affiche ou réduit les lieux niveau 4.
			rangerCases(tableau); // Évite que les cartons se recouvrent.
		} // Fin appliquerSeuilsTableau.

		function estRangeable(l) { // Un intérieur ou un secret se range dans son lieu parent.
			return Boolean(l && l.lieu_parent && trouverLieu(etat, l.lieu_parent) && (l.etat_jeu === "secret" || ["interieur", "secret"].indexOf(devinerTypeLieu(l)) !== -1)); // Vrai s'il a un parent.
		} // Fin estRangeable.
		function estRange(l) { // Vrai si ce lieu est caché dans son parent en ce moment.
			if (!estRangeable(l)) return false; // Lieu normal : jamais rangé.
			if (filtreType && correspondAuFiltre(l)) return false; // Cherché avec le filtre : on le montre.
			const choisi = selection ? trouverLieu(etat, selection) : null; // Lieu choisi.
			return !choisi || (choisi.id !== l.id && choisi.id !== l.lieu_parent && choisi.lieu_parent !== l.lieu_parent && choisi.lieu_parent !== l.id); // Montré seulement avec sa famille.
		} // Fin estRange.

		function rangerCases(tableau) { // Carte de travail : deux cartons ne se recouvrent jamais, le moins important devient un point.
			const cle = camZoom.toFixed(3); // Le résultat ne dépend que du zoom tant que la carte n'est pas redessinée.
			if (!tableau.clientWidth || tableau.dataset.range === cle) return; // Vue cachée ou déjà rangée.
			tableau.dataset.range = cle; // Retient le zoom traité.
			const ce = calculerContreEchelle(camZoom) * camZoom; // Taille des cartons à l'écran.
			const cases = Array.prototype.slice.call(tableau.querySelectorAll(".hc-case")); // Tous les cartons.
			cases.forEach(function (el) { el.classList.remove("hc-case-point"); }); // Remet leur vraie taille avant de mesurer.
			const infos = cases.map(function (el) { // Mesure chaque carton.
				const l = trouverLieu(etat, el.dataset.id); // Son lieu.
				const niv = Number(el.dataset.niveau) || 4; // Son importance.
				return { el: el, sousSeuil: !lieuEstVisibleDetail(l, camZoom), x: (l.x / 100) * MONDE_L * camZoom, y: (l.y / 100) * MONDE_H * camZoom, dx: el.offsetWidth * ce / 2 + 3, dy: el.offsetHeight * ce / 2 + 3, // Place et demi-taille.
					rang: (l.id === selection || l.id === departTrait ? -100 : 0) + niv * 10 + (estRangeable(l) ? 6 : 0) + (l.visible_joueur === false ? 3 : 0) - (missionsDuLieu(l).length ? 2 : 0) }; // Petit rang = plus important.
			}).sort(function (a, b) { return a.rang - b.rang; }); // Les plus importants d'abord.
			const poses = []; // Cartons gardés en entier.
			infos.forEach(function (c) { // Garde ou réduit chaque carton.
				if (!c.dx || c.el.offsetParent === null) return; // Rangé ou caché : ne prend pas de place.
				const gene = c.sousSeuil || poses.some(function (q) { return Math.abs(q.x - c.x) < q.dx + c.dx && Math.abs(q.y - c.y) < q.dy + c.dy; }); // Trop tôt pour ce zoom, ou recouvre un carton déjà posé.
				if (!gene) { poses.push(c); return; } // Garde le carton entier.
				c.reduit = true; // À réduire en point après toutes les mesures.
			}); // Fin tri.
			infos.forEach(function (c) { if (c.reduit) c.el.classList.add("hc-case-point"); }); // Réduit en une fois.
		} // Fin rangerCases.

		function mettreAJourRoutesEtReliefDirect() { // Met à jour en direct opacité des routes, contre-échelle des traits et fondu du relief.
			const enModif = Boolean(pleinEcran && modeEdition); // Mode Modification actif uniquement en plein écran édition.
			const ce = calculerContreEchelle(camZoom); // Contre-échelle générale des étiquettes.
			const facRoute = facteurLargeurRoute(camZoom); // Contre-échelle d'épaisseur pour que les routes ne grossissent jamais au zoom.
			racine.querySelectorAll("[data-route-id]").forEach(function (el) { // Parcourt toutes les routes (parchemin et éditeur).
				const t = trouverTrait(etat, el.dataset.routeId); // Retrouve l'objet route correspondant.
				const pourParch = el.dataset.vueEditeur !== "1"; // Distingue le parchemin de l'éditeur.
				const op = opaciteRoute(t, camZoom, { etat: etat, modeEdition: enModif, pourParchemin: pourParch }); // Opacité selon zoom, importance et points de passage.
				el.setAttribute("opacity", String(op)); // Applique l'opacité en direct sans redessiner le SVG.
				if (!pourParch) { // Sur l'éditeur, désactive le clic en lecture quand la route est invisible.
					el.style.pointerEvents = (!enModif && op <= 0.001) ? "none" : ""; // En Modification, op >= 0,5 donc toujours cliquable.
				} else { // Sur le parchemin, masque complètement le noeud quand son opacité tombe à 0.
					el.style.display = op <= 0.001 ? "none" : ""; // Évite tout coût de peinture inutile au dézoom.
				} // Fin distinction éditeur / parchemin.
			}); // Fin boucle opacité des routes.
			racine.querySelectorAll("[data-larg-base]").forEach(function (p) { // Ajuste l'épaisseur contre-échellée des tracés de routes.
				const baseLarg = Number(p.dataset.largBase) || 2; // Épaisseur nominale du trait.
				p.setAttribute("stroke-width", (baseLarg * facRoute).toFixed(2)); // Épaisseur monde compensée du zoom.
				if (p.dataset.tiretsBase) { // Adapte aussi les petits tirets irréguliers des sentiers.
					p.setAttribute("stroke-dasharray", miseAEchelleTirets(p.dataset.tiretsBase, facRoute)); // Tirets contre-échellés.
				} // Fin adaptation tirets.
			}); // Fin boucle largeur routes.
			racine.querySelectorAll("[data-etiquette-route]").forEach(function (g) { // Garde les cartouches de jours de marche nets au zoom/dézoom.
				g.setAttribute("transform", "translate(" + g.dataset.mx + "," + g.dataset.my + ") scale(" + facRoute.toFixed(3) + ")"); // Contre-échelle du cartouche.
			}); // Fin boucle étiquettes de marche.
			const opRel = opaciteRelief(camZoom); // Opacité en fondu du relief discret dès le zoom 0,6.
			zApercu.querySelectorAll(".hc-apercu-relief").forEach(function (g) { // Met à jour le calque de relief mis en cache.
				g.setAttribute("opacity", String(opRel)); // Applique le fondu du relief en direct.
				g.style.display = opRel <= 0.001 ? "none" : ""; // Coupe le rendu du relief sous le zoom 0,6.
			}); // Fin boucle relief.
			return ce; // Retourne la contre-échelle déjà calculée.
		} // Fin mettreAJourRoutesEtReliefDirect.

		function appliquerCamera() { // Applique position et zoom sur l'éditeur ET sur l'aperçu parchemin.
			const tr = "translate(" + camX + "px, " + camY + "px) scale(" + camZoom + ")"; // Transformation 2D commune (évite les artefacts de texture GPU en dézoom).
			const contreEchelle = mettreAJourRoutesEtReliefDirect(); // Met à jour routes, étiquettes et relief en direct.
			boite.style.setProperty("--hc-contre-echelle", String(contreEchelle)); // Transmet la contre-échelle aux cases CSS.
			const monde = zPlateau.querySelector(".hc-monde"); // Monde de l'éditeur.
			if (monde) monde.style.transform = tr; // Applique sur l'éditeur.
			const tableau = zPlateau.querySelector(".hc-tableau"); // Fenêtre de l'éditeur.
			appliquerSeuilsTableau(tableau); // Met à jour les paliers de visibilité GTA sur l'éditeur.
			const apercuMonde = zApercu.querySelector(".hc-apercu-monde"); // Monde de l'aperçu parchemin.
			if (apercuMonde) apercuMonde.style.transform = tr; // Applique sur l'aperçu.
			zApercu.querySelectorAll(".hc-apercu-lieu-contenu").forEach(function (g) { // Met à jour la contre-échelle des lieux visibles sur parchemin.
				g.setAttribute("transform", "scale(" + contreEchelle + ")"); // Applique l'échelle autour du centre du lieu.
			}); // Fin boucle contre-échelle parchemin.
			racine.querySelectorAll(".hc-region-label-g").forEach(function (g) { // Met à jour contre-échelle et fondu des noms de région.
				g.setAttribute("transform", "translate(" + g.dataset.cx + "," + g.dataset.cy + ") scale(" + contreEchelle * Number(g.dataset.reduit || 1) + ")"); // Garde le nom de région lisible en dézoom.
				g.setAttribute("opacity", String(opaciteNomRegion(camZoom, Number(g.dataset.opBase || 0.88)))); // Estompe le nom quand on s'approche.
			}); // Fin boucle noms de région.
			const pct = Math.round(camZoom * 100) + "%"; // Pourcentage lisible.
			racine.querySelectorAll(".hc-zoom-val").forEach(function (el) { el.textContent = pct; }); // Met à jour les indicateurs de zoom.
		} // Fin appliquerCamera.

		function zoomerSurPoint(nouveauZoom, clientX, clientY, tableauRef) { // Zoom façon GTA centré sur le curseur ou les doigts.
			const tableau = tableauRef || tableauActif(); // Fenêtre de référence.
			if (!tableau) return; // Sort si absent.
			const rect = tableau.getBoundingClientRect(); // Position de la fenêtre à l'écran.
			const vw = rect.width || tableau.clientWidth || 800; // Largeur utile de la fenêtre.
			const vh = rect.height || tableau.clientHeight || 470; // Hauteur utile de la fenêtre.
			const et = calculerEtendueMonde(); // Étendue courante du monde.
			const zEtendue = Math.min(vw / et.l, vh / et.h); // Zoom permettant de voir toute l'étendue.
			const zMin = Math.max(ZOOM_MIN_ABSOLU, Math.min(zoomMinAutorise, zEtendue)); // Plancher autorisant la vue complète.
			const zCible = borner(nouveauZoom, zMin, ZOOM_MAX); // Borne le zoom en autorisant au moins toute l'étendue.
			const cx = typeof clientX === "number" ? clientX - rect.left : rect.width / 2; // Curseur X relatif (sinon centre).
			const cy = typeof clientY === "number" ? clientY - rect.top : rect.height / 2; // Curseur Y relatif (sinon centre).
			const wx = (cx - camX) / camZoom; // Coordonnée X monde sous le curseur.
			const wy = (cy - camY) / camZoom; // Coordonnée Y monde sous le curseur.
			const sigAvant = signatureSeuilsZoom(dernierZoomApercu); // Paliers de lieux actifs avant le zoom.
			const ceAvant = calculerContreEchelle(dernierZoomApercu); // Contre-échelle lors du dernier placement des noms.
			camZoom = zCible; // Applique le nouveau zoom.
			const b = bornerCamera(cx - wx * camZoom, cy - wy * camZoom, camZoom, tableau); // Garde le point sous le curseur.
			camX = b.x; // Met à jour camX.
			camY = b.y; // Met à jour camY.
			appliquerCamera(); // Met à jour le DOM et les opacités en direct.
			const sigApres = signatureSeuilsZoom(camZoom); // Paliers de lieux et de routes actifs après le zoom.
			if (sigAvant !== sigApres || Math.abs(calculerContreEchelle(camZoom) - ceAvant) >= 0.08) { // Recalcule noms et rognages à chaque palier ou variation sensible d'échelle.
				dernierZoomApercu = camZoom; // Mémorise le zoom de rendu.
				actualiserSvgApercu(); // Recalcule placements des noms et rognages des icônes visibles.
			} // Fin test seuil.
		} // Fin zoomerSurPoint.

		function attacherGestesZoomPan(tableauEl) { // Branche la molette (seule en plein écran, Ctrl hors plein écran) et le pincement 2 doigts.
			if (!tableauEl) return; // Sécurité.
			tableauEl.addEventListener("wheel", function (e) { // Molette souris ou pincement trackpad.
				if (!e.ctrlKey && e.target && e.target.closest && e.target.closest(".hc-pe-menu, .hc-zone-fiche, .hc-fiche")) return; // Un panneau ou menu sous la souris continue de défiler.
				if (!pleinEcran && !e.ctrlKey) return; // Hors plein écran : exige Ctrl pour laisser défiler la page.
				e.preventDefault(); // Empêche le défilement ou le zoom global de la page.
				const deltaPx = e.deltaMode === 1 ? (e.deltaY * 33) : (e.deltaMode === 2 ? (e.deltaY * 300) : e.deltaY); // Normalise les lignes/pages en pixels.
				const facteur = Math.exp(-deltaPx * 0.0045); // Facteur fluide proportionnel au geste.
				zoomerSurPoint(camZoom * facteur, e.clientX, e.clientY, tableauEl); // Zoom centré sur le curseur.
			}, { passive: false }); // passive:false indispensable pour preventDefault.

			let pinchDistInit = 0; // Distance initiale entre deux doigts.
			let pinchZoomInit = 1; // Zoom au début du pincement.
			tableauEl.addEventListener("touchstart", function (e) { // Début d'un contact tactile.
				if (e.touches.length === 2) { // Pincement à deux doigts.
					e.preventDefault(); // Empêche le zoom natif de la page.
					pinchDistInit = Math.hypot(e.touches[0].clientX - e.touches[1].clientX, e.touches[0].clientY - e.touches[1].clientY) || 1; // Écart initial.
					pinchZoomInit = camZoom; // Mémorise le zoom de départ.
				} // Fin test 2 doigts.
			}, { passive: false }); // passive:false pour bloquer le zoom navigateur.

			tableauEl.addEventListener("touchmove", function (e) { // Mouvement tactile.
				if (e.touches.length === 2 && pinchDistInit > 0) { // Pincement en cours.
					e.preventDefault(); // Bloque le zoom page.
					const dist = Math.hypot(e.touches[0].clientX - e.touches[1].clientX, e.touches[0].clientY - e.touches[1].clientY) || 1; // Écart courant.
					const mx = (e.touches[0].clientX + e.touches[1].clientX) / 2; // Milieu X des deux doigts.
					const my = (e.touches[0].clientY + e.touches[1].clientY) / 2; // Milieu Y des deux doigts.
					zoomerSurPoint(pinchZoomInit * (dist / pinchDistInit), mx, my, tableauEl); // Zoom centré entre les doigts.
				} // Fin test 2 doigts.
			}, { passive: false }); // passive:false pour preventDefault.

			tableauEl.addEventListener("touchend", function (e) { // Fin de contact.
				if (e.touches.length < 2) pinchDistInit = 0; // Réinitialise le pincement.
			}); // Fin touchend.
		} // Fin attacherGestesZoomPan.

		function dimensionsCadreCadrage() { // Renvoie { vw, vh, ref } du cadre visible pour le cadrage automatique.
			const tEd = zPlateau.querySelector(".hc-tableau"); // Fenêtre éditeur.
			const tAp = zApercu.querySelector(".hc-apercu-tableau"); // Fenêtre aperçu parchemin.
			if (pleinEcran) { // En plein écran, seule la vue active est visible.
				const actif = tableauActif(); // Fenêtre active.
				const vw = actif && actif.clientWidth ? actif.clientWidth : (window.innerWidth || 1280); // Largeur plein écran.
				const vh = actif && actif.clientHeight ? actif.clientHeight : (window.innerHeight || 720); // Hauteur plein écran.
				return { vw: vw, vh: vh, ref: actif }; // Retourne les dimensions plein écran.
			} // Fin plein écran.
			const wEd = tEd && tEd.clientWidth ? tEd.clientWidth : 0; // Largeur éditeur si mesurable.
			const hEd = tEd && tEd.clientHeight ? tEd.clientHeight : 0; // Hauteur éditeur si mesurable.
			const wAp = tAp && tAp.clientWidth ? tAp.clientWidth : 0; // Largeur aperçu si mesurable.
			const hAp = tAp && tAp.clientHeight ? tAp.clientHeight : 0; // Hauteur aperçu si mesurable.
			if (wEd > 0 && wAp > 0 && hEd > 0 && hAp > 0) { // Les deux vues sont visibles : on cadre sur la plus petite.
				return { vw: Math.min(wEd, wAp), vh: Math.min(hEd, hAp), ref: wAp <= wEd ? tAp : tEd }; // Garantit que rien n'est coupé.
			} // Fin cas deux vues.
			const actif = tableauActif(); // Sinon prend la fenêtre disponible.
			return { // Dimensions mesurées ou repli par défaut.
				vw: (actif && actif.clientWidth) ? actif.clientWidth : 679, // Largeur par défaut de l'aperçu.
				vh: (actif && actif.clientHeight) ? actif.clientHeight : 420, // Hauteur par défaut de l'aperçu.
				ref: actif // Référence DOM.
			}; // Fin retour.
		} // Fin dimensionsCadreCadrage.

		function calculerBoiteCadrage(zoomRef) { // Calcule la boîte englobante (+ 8 % de marge) des lieux, traits et région affichés.
			const dansReg = lieuxDeRegion(regionActive); // Lieux de la vue active.
			const idsRegion = {}; // Index des lieux de la vue active.
			dansReg.forEach(function (l) { idsRegion[l.id] = true; }); // Remplit l'index.
			const traits = traitsVisiblesDansRegion(idsRegion); // Routes et rivières visibles.
			const regions = regionsVisibles(); // Polygones de régions visibles.
			const ce = calculerContreEchelle(zoomRef); // Contre-échelle estimée pour les noms et icônes.
			let minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity; // Bornes initiales.
			let aContenu = false; // Indique si au moins un élément a été mesuré.

			function etendre(x, y, padG, padD, padH, padB) { // Étend la boîte autour d'un point monde.
				aContenu = true; // Marque la boîte comme non vide.
				if (x - padG < minX) minX = x - padG; // Borne gauche.
				if (x + padD > maxX) maxX = x + padD; // Borne droite.
				if (y - padH < minY) minY = y - padH; // Borne haute.
				if (y + padB > maxY) maxY = y + padB; // Borne basse.
			} // Fin etendre.

			dansReg.forEach(function (l) { // Ajoute chaque lieu avec la place de son icône et de son nom.
				const px = (l.x / 100) * MONDE_L; // Position X monde.
				const py = (l.y / 100) * MONDE_H; // Position Y monde.
				const lenNom = String(l.nom || "").length; // Longueur du nom.
				const padG = Math.max(32, 56 * ce); // Marge gauche (icône ou case éditeur).
				const padD = Math.max(32, (30 + Math.min(240, lenNom * 8.5)) * ce); // Marge droite (nom complet sur parchemin).
				const padV = Math.max(28, 28 * ce); // Marge verticale (icône / case).
				etendre(px, py, padG, padD, padV, padV); // Étend la boîte.
			}); // Fin boucle lieux.

			traits.forEach(function (t) { // Ajoute les routes et rivières visibles.
				if (t.mode === "cases") { // Trait reliant deux lieux.
					const a = trouverLieu(etat, t.de); // Lieu de départ.
					const b = trouverLieu(etat, t.vers); // Lieu d'arrivée.
					const pad = t.genre === "riviere" ? 18 : 10; // Marge pour le méandre éventuel.
					if (a) etendre((a.x / 100) * MONDE_L, (a.y / 100) * MONDE_H, pad, pad, pad, pad); // Point départ.
					if (b) etendre((b.x / 100) * MONDE_L, (b.y / 100) * MONDE_H, pad, pad, pad, pad); // Point arrivée.
				} else if (Array.isArray(t.points)) { // Trait libre.
					t.points.forEach(function (p) { // Chaque point du tracé.
						etendre((p[0] / 100) * MONDE_L, (p[1] / 100) * MONDE_H, 12, 12, 12, 12); // Étend la boîte.
					}); // Fin points trait libre.
				} // Fin type trait.
			}); // Fin boucle traits.

			regions.forEach(function (r) { // Ajoute les sommets du polygone de chaque région affichée.
				if (!Array.isArray(r.points)) return; // Sécurité.
				r.points.forEach(function (p) { // Chaque sommet de frontière.
					etendre((p.x / 100) * MONDE_L, (p.y / 100) * MONDE_H, 12, 12, 12, 12); // Étend la boîte.
				}); // Fin sommets.
			}); // Fin boucle régions.

			if (!aContenu) { minX = 0; minY = 0; maxX = MONDE_L; maxY = MONDE_H; } // Repli sur le monde entier si vide.
			const bw = Math.max(80, maxX - minX); // Largeur brute minimale.
			const bh = Math.max(80, maxY - minY); // Hauteur brute minimale.
			const margeX = bw * 0.08; // Marge horizontale de ~8 %.
			const margeY = bh * 0.08; // Marge verticale de ~8 %.
			minX -= margeX; maxX += margeX; // Ajoute la marge horizontale.
			minY -= margeY; maxY += margeY; // Ajoute la marge verticale.
			return { // Retourne la boîte complète et son centre.
				minX: minX, minY: minY, maxX: maxX, maxY: maxY, // Bornes avec marge.
				l: maxX - minX, h: maxY - minY, // Dimensions totales.
				cx: (minX + maxX) / 2, cy: (minY + maxY) / 2 // Centre de la boîte.
			}; // Fin retour.
		} // Fin calculerBoiteCadrage.

		function centrerSurRegion() { // Cadre automatiquement zoom et caméra pour afficher toute la région dans le cadre.
			const cadre = dimensionsCadreCadrage(); // Dimensions du cadre visible.
			const b1 = calculerBoiteCadrage(1); // Première passe sans contre-échelle.
			const z1 = borner(Math.min(cadre.vw / b1.l, cadre.vh / b1.h), ZOOM_MIN_ABSOLU, ZOOM_MAX); // Zoom estimé.
			const b2 = calculerBoiteCadrage(z1); // Deuxième passe avec contre-échelle réelle des noms.
			const zCible = borner(Math.min(cadre.vw / b2.l, cadre.vh / b2.h), ZOOM_MIN_ABSOLU, ZOOM_MAX); // Zoom final ajusté.
			const et = calculerEtendueMonde(); // Étendue courante du monde.
			const zEtendue = Math.min(cadre.vw / et.l, cadre.vh / et.h); // Zoom pour voir toute l'étendue.
			zoomMinAutorise = Math.max(ZOOM_MIN_ABSOLU, Math.min(ZOOM_MIN, zCible, zEtendue)); // Autorise ce zoom minimal.
			const sigAvant = signatureSeuilsZoom(dernierZoomApercu); // Paliers actifs avant cadrage.
			camZoom = zCible; // Applique le zoom de cadrage.
			const b = bornerCamera(cadre.vw / 2 - b2.cx * camZoom, cadre.vh / 2 - b2.cy * camZoom, camZoom, cadre.ref); // Centre la boîte.
			camX = b.x; // Met à jour camX.
			camY = b.y; // Met à jour camY.
			appliquerCamera(); // Met à jour le DOM.
			const sigApres = signatureSeuilsZoom(camZoom); // Paliers actifs après cadrage.
			if (sigAvant !== sigApres || Math.abs(camZoom - dernierZoomApercu) >= 0.08) { // Met à jour les détails SVG si nécessaire.
				dernierZoomApercu = camZoom; // Mémorise le zoom de rendu.
				actualiserSvgApercu(); // Redessine le SVG parchemin avec le bon niveau de détail.
			} // Fin test seuil.
		} // Fin centrerSurRegion.

		function centrerSurPolygone(points) { // Cadre la caméra sur les sommets d'un polygone donné.
			if (!Array.isArray(points) || points.length === 0) { centrerSurRegion(); return; } // Repli si vide.
			const cadre = dimensionsCadreCadrage(); // Dimensions du cadre visible.
			let minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity; // Bornes du polygone.
			points.forEach(function (p) { // Parcourt chaque sommet.
				const px = (p.x / 100) * MONDE_L; // X en pixels monde.
				const py = (p.y / 100) * MONDE_H; // Y en pixels monde.
				if (px < minX) minX = px; if (px > maxX) maxX = px; // Bornes X.
				if (py < minY) minY = py; if (py > maxY) maxY = py; // Bornes Y.
			}); // Fin boucle sommets.
			const bw = Math.max(80, maxX - minX); // Largeur minimale.
			const bh = Math.max(80, maxY - minY); // Hauteur minimale.
			const l = bw * 1.18; // Ajoute 18 % de marge autour.
			const h = bh * 1.18; // Ajoute 18 % de marge autour.
			const cx = (minX + maxX) / 2; // Centre horizontal.
			const cy = (minY + maxY) / 2; // Centre vertical.
			const zCible = borner(Math.min(cadre.vw / l, cadre.vh / h), ZOOM_MIN_ABSOLU, ZOOM_MAX); // Zoom adapté.
			const et = calculerEtendueMonde(); // Étendue courante du monde.
			const zEtendue = Math.min(cadre.vw / et.l, cadre.vh / et.h); // Zoom pour voir toute l'étendue.
			zoomMinAutorise = Math.max(ZOOM_MIN_ABSOLU, Math.min(ZOOM_MIN, zCible, zEtendue)); // Autorise ce zoom minimal.
			camZoom = zCible; // Applique le zoom.
			const b = bornerCamera(cadre.vw / 2 - cx * camZoom, cadre.vh / 2 - cy * camZoom, camZoom, cadre.ref); // Centre la vue.
			camX = b.x; camY = b.y; // Met à jour la caméra.
			appliquerCamera(); // Met à jour le DOM.
		} // Fin centrerSurPolygone.

		function sauvegarder() { // Sauvegarde le brouillon courant dans localStorage.
			ecrireBrouillon(calculerOps(base, etat)); // Enregistre les ops dans localStorage.
		} // Fin sauvegarder.

		function synchroniserClassesPleinEcran() { // Met à jour les classes CSS du mode plein écran et des panneaux.
			boite.classList.toggle("hc-plein-ecran", pleinEcran); // Active ou retire le plein écran.
			boite.classList.toggle("hc-mode-edition", pleinEcran && modeEdition); // Active les styles et le bandeau du mode modification.
			boite.classList.toggle("hc-mode-apercu", pleinEcran && !modeEdition); // Active les curseurs de lecture seule en mode Aperçu.
			boite.classList.toggle("hc-pe-apercu", pleinEcran && pleinEcranVue === "apercu"); // Bascule vers l'aperçu parchemin.
			boite.classList.toggle("hc-pe-menu-ouvert", pleinEcran && menuOuvert); // Ouvre ou ferme le menu gauche.
			boite.classList.toggle("hc-pe-panneau-ouvert", pleinEcran && panneauDroitOuvert); // Ouvre ou ferme le panneau droit.
			if (btnMenuPe) btnMenuPe.setAttribute("aria-expanded", String(Boolean(pleinEcran && menuOuvert))); // Accessibilité bouton ☰.
		} // Fin synchroniserClassesPleinEcran.

		function synchroniserBoutonsAnnulation() { // Met à jour l'état grisé des boutons Annuler et Rétablir.
			const rienAAnnuler = historiqueAnnulation.length === 0; // Vrai s'il n'y a aucune modification à annuler.
			const rienARetablir = pileRetablissement.length === 0; // Vrai s'il n'y a aucune modification à rétablir.
			if (btnAnnulerHaut) btnAnnulerHaut.disabled = rienAAnnuler; // Grise le bouton du haut si la pile est vide.
			if (btnRetablirHaut) btnRetablirHaut.disabled = rienARetablir; // Grise la petite icône ↪ si rien à rétablir.
			const btnMenuAnnuler = zMenuPe ? zMenuPe.querySelector(".hc-pe-annuler-action") : null; // Bouton dans le menu gauche.
			if (btnMenuAnnuler) btnMenuAnnuler.disabled = rienAAnnuler; // Synchronise aussi le bouton du menu.
		} // Fin synchroniserBoutonsAnnulation.

		function afficherMessageAnnulation(texte) { // Affiche un message court « Annulé : <action> » pendant 2 secondes.
			if (!toastAnnulation) return; // Sort si l'élément DOM est absent.
			if (timerToastAnnulation) { // Annule un minuteur précédent encore actif.
				clearTimeout(timerToastAnnulation); // Stoppe l'ancien effacement.
				timerToastAnnulation = null; // Réinitialise le minuteur.
			} // Fin nettoyage minuteur.
			toastAnnulation.textContent = texte || ""; // Inscrit le message court.
			toastAnnulation.classList.add("hc-toast-visible"); // Rend la bannière visible.
			timerToastAnnulation = setTimeout(function () { // Programme la disparition après 2 s.
				toastAnnulation.classList.remove("hc-toast-visible"); // Masque la bannière.
				toastAnnulation.textContent = ""; // Vide le texte.
				timerToastAnnulation = null; // Libère le minuteur.
			}, 2000); // Durée exacte de 2 secondes.
		} // Fin afficherMessageAnnulation.

		function nettoyerEtatsTransitoiresAnnulation() { // Nettoie les états temporaires après annulation ou rétablissement.
			departTrait = ""; // Nettoie un éventuel départ de trait.
			traceRegionEnCours = []; // Nettoie un éventuel tracé de région en cours.
			confirmLieuId = ""; // Réinitialise la confirmation de suppression de lieu.
			confirmTraitId = ""; // Réinitialise la confirmation de suppression de trait.
			confirmRegionId = ""; // Réinitialise la confirmation de suppression de région.
			if (selection && !trouverLieu(etat, selection)) selection = ""; // Retire une sélection de lieu disparu.
			if (selectionTrait && !(etat.traits || []).some(function (t) { return t.id === selectionTrait; })) selectionTrait = ""; // Retire un trait disparu.
			if (selectionRegion && selectionRegion !== ID_CONTOUR && !trouverRegion(selectionRegion)) selectionRegion = ""; // Retire une région disparue.
		} // Fin nettoyerEtatsTransitoiresAnnulation.

		function enregistrerAnnulation(etatAvant, libelle) { // Empile un état précédent pour « ↩ Annuler la dernière modification ».
			historiqueAnnulation.push({ etat: etatAvant, libelle: libelle || "modification" }); // Ajoute l'instantané et le nom de l'action.
			if (historiqueAnnulation.length > MAX_HISTORIQUE_ANNULATION) historiqueAnnulation.shift(); // Limite la pile à 50 actions récentes.
			pileRetablissement = []; // Toute nouvelle modification efface l'historique de rétablissement (Ctrl+Y).
			synchroniserBoutonsAnnulation(); // Met à jour les boutons Annuler / Rétablir.
		} // Fin enregistrerAnnulation.

		function annulerDerniereAction() { // Restaure le dernier état enregistré (déplacement, tracé, ajout...).
			if (!historiqueAnnulation.length) return; // Sort s'il n'y a rien à annuler.
			if (glissementEnCours) glissementEnCours.annuler(); // Annule d'abord tout glissement en cours.
			const entree = historiqueAnnulation.pop(); // Récupère le dernier état avant modification.
			pileRetablissement.push({ etat: copier(etat), libelle: entree.libelle }); // Empile l'état courant pour Ctrl+Y.
			if (pileRetablissement.length > MAX_HISTORIQUE_ANNULATION) pileRetablissement.shift(); // Limite la pile de rétablissement à 50 crans.
			etat = entree.etat; // Restaure l'état précédent.
			nettoyerEtatsTransitoiresAnnulation(); // Nettoie les états temporaires.
			sauvegarder(); // Sauvegarde le brouillon mis à jour.
			dessinerTout(); // Redessine toute l'interface.
			afficherMessageAnnulation("Annulé : " + entree.libelle); // Affiche « Annulé : <action> » pendant 2 s.
		} // Fin annulerDerniereAction.

		function retablirDerniereAction() { // Rétablit la dernière modification annulée (Ctrl+Y ou icône ↪).
			if (!pileRetablissement.length) return; // Sort s'il n'y a rien à rétablir.
			if (glissementEnCours) glissementEnCours.annuler(); // Annule d'abord tout glissement en cours.
			const entree = pileRetablissement.pop(); // Récupère le dernier état annulé.
			historiqueAnnulation.push({ etat: copier(etat), libelle: entree.libelle }); // Remet l'état courant dans la pile d'annulation.
			if (historiqueAnnulation.length > MAX_HISTORIQUE_ANNULATION) historiqueAnnulation.shift(); // Limite la pile d'annulation à 50 crans.
			etat = entree.etat; // Restaure l'état rétabli.
			nettoyerEtatsTransitoiresAnnulation(); // Nettoie les états temporaires.
			sauvegarder(); // Sauvegarde le brouillon rétabli.
			dessinerTout(); // Redessine toute l'interface.
			afficherMessageAnnulation("Rétabli : " + entree.libelle); // Affiche « Rétabli : <action> » pendant 2 s.
		} // Fin retablirDerniereAction.

		function definirModeEdition(actif) { // Bascule entre le mode Aperçu (lecture seule) et le mode Modification.
			const prochain = Boolean(actif); // Normalise la valeur en booléen.
			if (prochain === modeEdition) return; // Ne fait rien si le mode est déjà actif.
			if (glissementEnCours) glissementEnCours.annuler(); // Annule un glissement en cours avant de basculer.
			modeEdition = prochain; // Met à jour le mode actif.
			if (!modeEdition) { // Retour en Aperçu : nettoie tous les états et outils d'édition.
				mode = "deplacer"; // Revient à l'outil neutre.
				departTrait = ""; // Efface le départ d'un trait en cours.
				traceRegionEnCours = []; // Efface un tracé de région inachevé.
				ajoutOuvert = false; // Ferme le tiroir d'ajout de lieu.
				selection = ""; // Aucun lieu entouré de rouge tant qu'on n'a pas cliqué dessus.
				panneauDroitOuvert = false; // Ferme le panneau de fiche à droite.
				selectionTrait = ""; // Aucun trait éditable sélectionné en Aperçu.
				selectionRegion = ""; // Aucune région éditable sélectionnée en Aperçu.
				confirmLieuId = ""; // Réinitialise la confirmation de suppression de lieu.
				confirmTraitId = ""; // Réinitialise la confirmation de suppression de trait.
				confirmRegionId = ""; // Réinitialise la confirmation de suppression de région.
			} // Fin nettoyage retour Aperçu.
			synchroniserClassesPleinEcran(); // Met à jour les classes CSS (bandeau et curseurs).
			dessinerTout(); // Redessine plateau, fiche, collisions et menu.
		} // Fin definirModeEdition.

		function entrerPleinEcran(vueInitiale) { // Passe la carte en plein écran (toujours en mode Aperçu lecture seule au départ).
			pleinEcran = true; // Active l'état plein écran.
			modeEdition = false; // Toujours ouvrir le plein écran en mode Aperçu (lecture seule).
			mode = "deplacer"; // Réinitialise l'outil actif.
			departTrait = ""; // Réinitialise le départ d'un trait.
			traceRegionEnCours = []; // Vide un éventuel tracé de région.
			ajoutOuvert = false; // Referme le tiroir d'ajout.
			selection = ""; // Aucun lieu sélectionné à l'ouverture avant un clic de l'utilisateur.
			selectionTrait = ""; // Aucun trait sélectionné à l'ouverture en Aperçu.
			selectionRegion = ""; // Aucune région sélectionnée à l'ouverture en Aperçu.
			confirmLieuId = ""; // Réinitialise la confirmation de suppression de lieu.
			confirmTraitId = ""; // Réinitialise la confirmation de suppression de trait.
			confirmRegionId = ""; // Réinitialise la confirmation de suppression de région.
			if (vueInitiale === "apercu" || vueInitiale === "editeur") pleinEcranVue = vueInitiale; // Choisit la vue initiale.
			menuOuvert = false; // Menu fermé au départ pour laisser tout l'écran à la carte.
			panneauDroitOuvert = false; // Panneau droit fermé au départ.
			natifFullscreenActif = false; // Sera mis à true si requestFullscreen réussit.
			synchroniserClassesPleinEcran(); // Applique les classes immédiatement (repli CSS actif).
			if (boite.requestFullscreen) { // Tente l'API Fullscreen du navigateur.
				Promise.resolve(boite.requestFullscreen()).then(function () { // Si l'API Fullscreen est acceptée.
					natifFullscreenActif = true; // Mémorise que le plein écran natif est actif.
					centrerSurRegion(); // Recentre avec la taille plein écran réelle.
				}).catch(function () { // Si refusée dans l'iframe : le repli position:fixed;inset:0 reste actif.
					natifFullscreenActif = false; // Reste en mode repli fixe.
				}); // Fin promesse Fullscreen.
			} // Fin test requestFullscreen.
			dessinerTout(); // Met à jour les contrôles et fiches.
			centrerSurRegion(); // Recentre la carte dans le plein écran.
		} // Fin entrerPleinEcran.

		function quitterPleinEcran() { // Quitte le mode plein écran et revient à la page normale.
			if (!pleinEcran) return; // Déjà hors plein écran.
			if (glissementEnCours) glissementEnCours.annuler(); // Annule un éventuel glissement en cours.
			pleinEcran = false; // Désactive l'état plein écran.
			modeEdition = false; // Repasse en mode Aperçu pour la prochaine ouverture du plein écran.
			mode = "deplacer"; // Réinitialise l'outil actif.
			departTrait = ""; // Réinitialise le départ d'un trait.
			traceRegionEnCours = []; // Vide un éventuel tracé de région.
			ajoutOuvert = false; // Referme le tiroir d'ajout.
			selection = ""; // Retire toute sélection au retour sur la page normale.
			selectionTrait = ""; // Nettoie la sélection de trait.
			selectionRegion = ""; // Nettoie la sélection de région.
			menuOuvert = false; // Ferme le menu gauche.
			panneauDroitOuvert = false; // Ferme le panneau droit.
			const etaitNatif = natifFullscreenActif; // Sauvegarde l'état natif avant remise à zéro.
			natifFullscreenActif = false; // Réinitialise le drapeau natif.
			synchroniserClassesPleinEcran(); // Retire les classes plein écran.
			if (etaitNatif && document.fullscreenElement === boite && document.exitFullscreen) { // Sort du plein écran natif si actif.
				Promise.resolve(document.exitFullscreen()).catch(function () {}); // Ignore toute erreur de sortie.
			} // Fin sortie native.
			dessinerTout(); // Redessine l'interface normale.
			centrerSurRegion(); // Recentre dans la taille normale.
		} // Fin quitterPleinEcran.

		if (btnMenuPe) { // Clic sur le bouton ☰ en haut à gauche.
			btnMenuPe.addEventListener("click", function () { // Ouvre ou ferme le menu gauche.
				menuOuvert = !menuOuvert; // Bascule l'état du menu.
				synchroniserClassesPleinEcran(); // Met à jour l'affichage du menu.
				if (menuOuvert) dessinerMenuPleinEcran(); // Remplit le menu à jour.
			}); // Fin clic bouton ☰.
		} // Fin branchement bouton ☰.

		if (btnAnnulerHaut) { // Clic sur « ↩ Annuler la dernière modification » en haut de la carte.
			btnAnnulerHaut.addEventListener("click", annulerDerniereAction); // Annule la dernière modification.
		} // Fin branchement bouton Annuler haut.

		if (btnRetablirHaut) { // Clic sur la petite icône « ↪ » en haut de la carte.
			btnRetablirHaut.addEventListener("click", retablirDerniereAction); // Rétablit la modification annulée.
		} // Fin branchement bouton Rétablir haut.

		if (btnTerminerEdition) { // Clic sur « Terminer » dans le bandeau de modification.
			btnTerminerEdition.addEventListener("click", function () { // Revient en mode Aperçu (lecture seule).
				definirModeEdition(false); // Quitte le mode modification.
			}); // Fin clic Terminer.
		} // Fin branchement bouton Terminer.

		document.addEventListener("fullscreenchange", function () { // Synchronise si Échap quitte le plein écran natif.
			if (pleinEcran && natifFullscreenActif && !document.fullscreenElement) { // L'utilisateur a quitté le plein écran natif.
				quitterPleinEcran(); // Rétablit l'interface normale.
			} // Fin test sortie native.
		}); // Fin fullscreenchange.

		function estChampTexte(cible) { // Indique si la touche est tapée dans un champ texte ou sélecteur.
			if (!cible) return false; // Aucune cible.
			if (cible.isContentEditable) return true; // Zone éditable HTML.
			const tag = (cible.tagName || "").toUpperCase(); // Nom de la balise en majuscules.
			return tag === "INPUT" || tag === "TEXTAREA" || tag === "SELECT"; // Champ de saisie.
		} // Fin estChampTexte.

		window.addEventListener("keydown", function (e) { // Raccourcis clavier : Échap, Ctrl+Z (annuler), Ctrl+Y (rétablir).
			if (e.key === "Escape" && glissementEnCours) { // Si un glissement est en cours, Échap l'annule d'abord.
				e.preventDefault(); // Empêche toute autre action.
				glissementEnCours.annuler(); // Restaure la position d'origine.
				return; // Ne quitte pas le plein écran sur ce Échap.
			} // Fin annulation glissement.
			if (e.key === "Escape" && pleinEcran) { // Si Échap en plein écran sans glissement actif.
				e.preventDefault(); // Empêche un autre comportement par défaut.
				quitterPleinEcran(); // Quitte le plein écran.
				return; // Sort après avoir quitté le plein écran.
			} // Fin test Échap.
			if (modeEdition && (e.ctrlKey || e.metaKey) && !e.altKey && !estChampTexte(e.target)) { // Raccourcis d'annulation hors champ texte.
				const touche = (e.key || "").toLowerCase(); // Lettre pressée en minuscule.
				if (touche === "z" && !e.shiftKey) { // Ctrl+Z : annule la dernière modification.
					e.preventDefault(); // Empêche l'annulation native du navigateur.
					annulerDerniereAction(); // Annule le dernier cran.
					return; // Sort.
				} // Fin Ctrl+Z.
				if ((touche === "y" && !e.shiftKey) || (touche === "z" && e.shiftKey)) { // Ctrl+Y (ou Ctrl+Shift+Z) : rétablit.
					e.preventDefault(); // Empêche l'action native du navigateur.
					retablirDerniereAction(); // Rétablit la modification annulée.
				} // Fin Ctrl+Y.
			} // Fin raccourcis Ctrl+Z / Ctrl+Y.
		}); // Fin écouteur clavier.

		function libelleMode() { // Phrase courte expliquant le mode actif et l'échelle des distances.
			const echelle = " Échelle : " + PCT_PAR_JOUR + " % = 1 jour de marche."; // Rappel de l'échelle des distances.
			if (mode === "deplacer") return "Glisse le fond ou utilise les flèches pour bouger la caméra. Glisse une case, un sommet de région ou une route libre." + echelle; // Aide mode déplacer.
			if (mode === "region") { // Aide tracé de région ou d'étendue d'eau.
				const quoi = typeNouvelleRegion === "eau" ? "de l'étendue d'eau" : "de la nouvelle région"; // Libellé adapté.
				if (traceRegionEnCours.length === 0) return "Clique les coins " + quoi + " un par un sur la carte."; // Début tracé.
				if (traceRegionEnCours.length < 3) return "Continue de cliquer les coins (" + traceRegionEnCours.length + " posé" + (traceRegionEnCours.length > 1 ? "s" : "") + ", au moins 3 pour fermer)."; // Moins de 3 points.
				return "Clique encore un coin, clique le 1er point ou « Fermer la frontière » pour créer."; // Prêt à fermer.
			} // Fin aide région.
			if (mode === "region_rect") return "Glisse un cadre rectangulaire sur la carte pour créer la nouvelle région."; // Aide rectangle rapide.
			if (mode === "route_cases") return (departTrait ? "Touche le 2e lieu pour tracer la route." : "Touche le 1er lieu de la route.") + echelle; // Aide route 2 lieux.
			if (mode === "riviere_cases") return departTrait ? "Touche le 2e lieu pour tracer la rivière." : "Touche le 1er lieu de la rivière."; // Aide rivière 2 lieux.
			if (mode === "route_libre") return "Dessine une route directement sur la carte (glisser)."; // Aide route libre.
			if (mode === "riviere_libre") return "Dessine une rivière directement sur la carte (glisser)."; // Aide rivière libre.
			return ""; // Chaîne vide par défaut.
		} // Fin libelleMode.

		function lancerCreationRegion(modeTrace, lieuIdPourAssigner, typeReg) { // Lance la création d'une nouvelle région ou étendue d'eau.
			regionActive = VUE_COMPLETE; // Affiche toute la carte pour tracer librement.
			mode = modeTrace === "region_rect" ? "region_rect" : "region"; // Active le mode de tracé choisi.
			typeNouvelleRegion = typeReg === "eau" ? "eau" : "terre"; // Mémorise s'il s'agit d'une terre ou d'une étendue d'eau.
			traceRegionEnCours = []; // Vide un éventuel tracé précédent.
			departTrait = ""; // Réinitialise le départ d'un trait.
			lieuEnAttenteNouvelleRegion = lieuIdPourAssigner || ""; // Mémorise le lieu à ranger après création.
			if (pleinEcran && pleinEcranVue !== "editeur") { // Passe en mode modification si on était en mode jeu.
				pleinEcranVue = "editeur"; // Vue éditeur.
				synchroniserClassesPleinEcran(); // Met à jour les classes CSS.
			} // Fin bascule éditeur.
			dessinerTout(); // Redessine toute l'interface.
		} // Fin lancerCreationRegion.

		function finaliserNouvelleRegion(points) { // Crée une région (ou étendue d'eau) à partir de ses sommets et ouvre tout de suite son nom.
			if (!Array.isArray(points) || points.length < 3) return; // Exige au moins 3 sommets.
			enregistrerAnnulation(copier(etat), typeNouvelleRegion === "eau" ? "ajout d'étendue d'eau" : "ajout de région"); // Sauvegarde l'état avant création pour ↩ Annuler.
			const estEau = typeNouvelleRegion === "eau"; // Détermine si l'utilisateur trace un lac ou une mer.
			const idxCouleur = (etat.regions || []).length % COULEURS_REGIONS.length; // Choisit une couleur distincte pour une terre.
			const nomDefaut = (estEau ? "Étendue d'eau " : "Région ") + ((etat.regions || []).length + 1); // Nom provisoire modifiable tout de suite.
			const reg = { // Objet région créé.
				id: nouvelId("region"), // Identifiant unique.
				nom: nomDefaut, // Nom provisoire.
				type: estEau ? "eau" : "terre", // Type terre ou eau.
				couleur: estEau ? COULEUR_EAU_DEFAUT : COULEURS_REGIONS[idxCouleur], // Bleu d'eau pour un lac, couleur de frontière sinon.
				points: points.slice() // Copie des sommets tracés.
			}; // Fin objet région.
			etat.regions.push(reg); // Ajoute la région à l'état.
			typeNouvelleRegion = "terre"; // Réinitialise pour les créations suivantes.
			traceRegionEnCours = []; // Vide le tracé en cours.
			mode = "deplacer"; // Revient au mode déplacer pour ajuster les sommets si besoin.
			selectionRegion = reg.id; // Sélectionne la nouvelle région.
			selection = ""; // Désélectionne tout lieu.
			selectionTrait = ""; // Désélectionne tout trait.
			confirmRegionId = ""; // Réinitialise la confirmation.
			recalculerRegionsLieux(); // Assigne les lieux qui tombent dans cette nouvelle région.
			if (lieuEnAttenteNouvelleRegion) { // Si un lieu a demandé la création de cette région.
				const lieuCible = trouverLieu(etat, lieuEnAttenteNouvelleRegion); // Cherche le lieu en attente.
				if (lieuCible) lieuCible.region = reg.nom; // Range le lieu dans la nouvelle région.
				lieuEnAttenteNouvelleRegion = ""; // Vide l'attente.
			} // Fin assignation lieu en attente.
			if (pleinEcran) { // En plein écran, ouvre le panneau droit pour renommer et choisir la couleur.
				panneauDroitOuvert = true; // Ouvre le panneau droit.
				synchroniserClassesPleinEcran(); // Applique la classe CSS.
			} // Fin test plein écran.
			sauvegarder(); // Sauvegarde dans localStorage.
			dessinerTout(); // Redessine toute l'interface.
			const inpNom = zFiche.querySelector(".hc-r-nom") || (zMenuPe && zMenuPe.querySelector('.hc-pe-reg-nom[data-region-id="' + reg.id + '"]')); // Champ nom à ouvrir tout de suite.
			if (inpNom && inpNom.focus) { // Donne le focus au champ du nom pour renommer immédiatement.
				inpNom.focus(); // Place le curseur dans le champ.
				if (inpNom.select) inpNom.select(); // Sélectionne le texte provisoire.
			} // Fin focus nom.
		} // Fin finaliserNouvelleRegion.

		function terminerTraceRegion() { // Ferme la frontière tracée et crée la nouvelle région.
			finaliserNouvelleRegion(traceRegionEnCours); // Délègue à la création commune.
		} // Fin terminerTraceRegion.

		function renouvelerIdTraitSiBase(trait) { // Renouvelle l'id d'un trait d'origine modifié pour qu'il soit remplacé proprement.
			if (base.traits.some(function (t) { return t.id === trait.id; })) { // Si l'id vient du JSON de base.
				trait.id = nouvelId("trait"); // Donne un nouvel id pour générer retrait + ajout.
			} // Fin test base.
		} // Fin renouvelerIdTraitSiBase.

		function dessinerRegions() { // Dessine la barre d'onglets (Toute la carte + régions géographiques).
			assurerRegionValide(); // S'assure que la vue active est valide.
			const regs = listeRegions(); // Récupère toutes les régions.
			const ongletCompletHtml = '<button type="button" class="hc-region-onglet hc-onglet-complet" data-region="' + VUE_COMPLETE + '" aria-selected="' + (regionActive === VUE_COMPLETE) + '">' + // Onglet Toute la carte.
				'🌍 Toute la carte (' + lieuxDeRegion(VUE_COMPLETE).length + ')</button>'; // Libellé et compteur des lieux affichés.
			const ongletsHtml = ongletCompletHtml + regs.map(function (r) { // Génère un bouton par région.
				const nb = lieuxDeRegion(r).length; // Compte les lieux de la région.
				const regObj = trouverRegionParNom(r); // Cherche la couleur et le type de la région.
				const pastille = regObj ? '<span class="hc-region-pastille" style="background:' + echapper(regObj.couleur) + '"></span>' : ''; // Pastille couleur.
				const iconeEau = estRegionEau(regObj) ? '🌊 ' : ''; // Icône d'eau pour les lacs et mers.
				return '<button type="button" class="hc-region-onglet" data-region="' + echapper(r) + '" aria-selected="' + (r === regionActive) + '">' + // Bouton d'onglet.
					pastille + iconeEau + echapper(libelleRegion(r)) + ' (' + nb + ')</button>'; // Pastille, icône, nom et compteur.
			}).join(""); // Assemble les onglets.

			zRegions.innerHTML = ongletsHtml; // Injecte uniquement les onglets de lecture sur la page normale.

			zRegions.querySelectorAll(".hc-region-onglet").forEach(function (b) { // Branche le clic sur chaque onglet.
				b.addEventListener("click", function () { // Au clic sur une région.
					regionActive = this.dataset.region; // Change la région active.
					selectionTrait = ""; // Désélectionne un éventuel trait.
					selectionRegion = ""; // Pas d'édition de région sur la page normale.
					selection = ""; // Ne sélectionne aucun lieu tant qu'on n'a pas cliqué dessus.
					dessinerTout(); // Redessine tout.
					centrerSurRegion(); // Centre la caméra sur la région choisie.
				}); // Fin clic onglet.
			}); // Fin boucle onglets.
		} // Fin dessinerRegions.

		function htmlSelectFiltre() { // Génère la liste déroulante de filtre (Types + Régions + Nouvelle région).
			const optsTypes = TYPES_LIEUX.filter(function (opt) { return opt[0] !== ""; }).map(function (opt) { // Options des types de lieux.
				const val = "type:" + opt[0]; // Préfixe type:.
				const sel = (filtreType === val || filtreType === opt[0]) ? ' selected' : ''; // Sélection active.
				return '<option value="' + echapper(val) + '"' + sel + '>' + echapper(opt[1]) + '</option>'; // Option type.
			}).join(""); // Assemble les types.
			const optsRegions = (etat.regions || []).map(function (r) { // Options des régions existantes.
				const val = "region:" + r.nom; // Préfixe region:.
				return '<option value="' + echapper(val) + '"' + (filtreType === val ? ' selected' : '') + '>' + echapper(r.nom) + '</option>'; // Option région.
			}).join("") + '<option value="' + echapper("region:" + REGION_VIDE) + '"' + (filtreType === "region:" + REGION_VIDE ? ' selected' : '') + '>Sans région</option>'; // Ajoute Sans région.
			const optsEtats = ETATS_JEU.map(function (opt) { // Options des états (fait / prévu / secret).
				const val = "etat:" + opt[0]; // Préfixe etat:.
				return '<option value="' + echapper(val) + '"' + (filtreType === val ? ' selected' : '') + '>' + echapper(opt[1]) + '</option>'; // Option état.
			}).join(""); // Assemble les états.
			return '<select class="at-champ hc-filtre-type" title="Filtrer les lieux par état, type ou région">' + // Liste déroulante de filtre.
				'<option value="">Tous les lieux</option>' + // Option sans filtre.
				'<optgroup label="État">' + optsEtats + '</optgroup>' + // Groupe État.
				'<optgroup label="Types">' + optsTypes + '</optgroup>' + // Groupe Types.
				'<optgroup label="Régions">' + optsRegions + '</optgroup>' + // Groupe Régions.
				'<option value="' + NOUVELLE_REGION_OPT + '">➕ Nouvelle région…</option>' + // Lance la création de région.
				'</select>'; // Fin select filtre.
		} // Fin htmlSelectFiltre.

		function dessinerOutils() { // Page normale : uniquement le gros bouton plein écran et une aide courte (aucune édition).
			zOutils.innerHTML = '<button type="button" class="at-btn at-btn-or hc-btn-plein-ecran hc-btn-modifier-carte" title="Ouvrir la carte en plein écran (mode Aperçu)">👁️ Ouvrir la carte (plein écran)</button>'; // Gros bouton d'ouverture plein écran en mode Aperçu.
			zAide.innerHTML = 'Aperçu en lecture seule. Choisis une région ci-dessus ou ouvre la carte en plein écran.'; // Aide courte de la page normale.
			const btnPe = zOutils.querySelector(".hc-btn-plein-ecran"); // Bouton plein écran.
			if (btnPe) btnPe.addEventListener("click", function () { entrerPleinEcran("editeur"); }); // Ouvre le plein écran en mode Aperçu (lecture seule).
		} // Fin dessinerOutils.

		function htmlFormulaireAjout() { // Génère le HTML du formulaire d'ajout de lieu (menu plein écran).
			const regOptions = ['<option value="">Sans région (ou auto)</option>'].concat((etat.regions || []).map(function (r) { // Options de régions.
				const sel = r.nom === regionActive ? ' selected' : ''; // Pré-sélectionne la région active.
				return '<option value="' + echapper(r.nom) + '"' + sel + '>' + echapper(r.nom) + '</option>'; // Option région.
			})).concat(['<option value="' + NOUVELLE_REGION_OPT + '">➕ Nouvelle région…</option>']).join(""); // Ajoute Nouvelle région à la fin.
			return '<form class="hc-tiroir-ajout">' + // Formulaire d'ajout compact sur une ligne.
				'<div class="hc-champ"><label>Nom</label><input type="text" class="at-champ hc-ajout-nom" required placeholder="Tour du Guet"></div>' + // Champ court du nom.
				'<div class="hc-champ"><label>Type</label><input type="text" class="at-champ hc-ajout-surnom" placeholder="vallée, forêt…"></div>' + // Champ court du surnom ou type.
				'<div class="hc-champ"><label>Région</label><select class="at-champ hc-ajout-region">' + regOptions + '</select></div>' + // Sélecteur compact de région.
				'<button type="submit" class="at-btn at-btn-or" title="Créer le lieu">+ Créer</button>' + // Bouton court pour créer le lieu.
				'</form>'; // Fin formulaire.
		} // Fin htmlFormulaireAjout.

		function brancherFormulaireAjout(conteneur) { // Branche la soumission du formulaire d'ajout de lieu.
			const form = conteneur ? conteneur.querySelector("form.hc-tiroir-ajout") : null; // Récupère le formulaire.
			if (!form) return; // Sort si absent.
			const selReg = form.querySelector(".hc-ajout-region"); // Sélecteur de région.
			if (selReg) selReg.addEventListener("change", function () { // Si l'utilisateur choisit Nouvelle région.
				if (this.value === NOUVELLE_REGION_OPT) { // Lance tout de suite le tracé de région.
					ajoutOuvert = false; // Referme le tiroir d'ajout.
					lancerCreationRegion("region", ""); // Lance la création de région.
				} // Fin test nouvelle région.
			}); // Fin change région ajout.
			form.addEventListener("submit", function (e) { // À la soumission.
				e.preventDefault(); // Empêche le rechargement.
				const nom = form.querySelector(".hc-ajout-nom").value.trim(); // Nom du nouveau lieu.
				if (!nom) return; // Ignore si vide.
				const elSurnom = form.querySelector(".hc-ajout-surnom"); // Champ surnom éventuel.
				const surnom = elSurnom ? elSurnom.value.trim() : ""; // Surnom saisi pour le lieu.
				const valReg = form.querySelector(".hc-ajout-region").value.trim(); // Région saisie ou auto.
				const regionChoisie = valReg === NOUVELLE_REGION_OPT ? "" : valReg; // Ignore le marqueur spécial.
				const tableau = tableauActif(); // Fenêtre caméra pour placer au centre visible.
				const vw = tableau && tableau.clientWidth ? tableau.clientWidth : 800; // Largeur visible.
				const vh = tableau && tableau.clientHeight ? tableau.clientHeight : 470; // Hauteur visible.
				const cx = arrondir1((((vw / 2 - camX) / camZoom) / MONDE_L) * 100); // Coordonnée X au centre de la vue (sans borne fixe).
				const cy = arrondir1((((vh / 2 - camY) / camZoom) / MONDE_H) * 100); // Coordonnée Y au centre de la vue (sans borne fixe).
				const region = regionChoisie || regionPourPoint(etat.regions, cx, cy); // Calcule la région si auto.
				const id = nouvelId("lieu"); // Nouvel identifiant unique.
				enregistrerAnnulation(copier(etat), "ajout de lieu"); // Sauvegarde l'état avant ajout pour ↩ Annuler.
				etat.lieux.push({ // Ajoute le lieu dans l'état.
					id: id, nom: nom, surnom: surnom, x: cx, y: cy, region: region, type: "", // Position et identité.
					lieu_parent: "", etat_jeu: "prevu", visible_joueur: true, // Rattachement, état et visibilité par défaut.
					role: "", details: "", quartiers: [], pnj: [], evenements: [], missions: [], remarque: "" // Champs vides par défaut.
				}); // Fin push.
				if (regionActive !== VUE_COMPLETE) regionActive = region || REGION_VIDE; // Suit sa région sauf en vue complète.
				selection = id; // Ouvre sa fiche.
				selectionTrait = ""; // Désélectionne tout trait.
				selectionRegion = ""; // Désélectionne toute région.
				ajoutOuvert = false; // Ferme le tiroir.
				mode = "deplacer"; // Revient au mode déplacer.
				if (pleinEcran) { // En plein écran, ouvre le panneau droit sur le nouveau lieu.
					panneauDroitOuvert = true; // Ouvre le panneau droit.
					synchroniserClassesPleinEcran(); // Applique la classe CSS.
				} // Fin test plein écran.
				sauvegarder(); // Sauvegarde dans localStorage.
				dessinerTout(); // Redessine toute l'interface.
			}); // Fin submit.
		} // Fin brancherFormulaireAjout.

		function dessinerAjout() { // Tiroir simple pour ajouter un nouveau lieu.
			if (!ajoutOuvert || pleinEcran) { zAjout.innerHTML = ""; return; } // Masque si fermé ou géré par le menu plein écran.
			zAjout.innerHTML = htmlFormulaireAjout(); // Injecte le formulaire.
			brancherFormulaireAjout(zAjout); // Branche la soumission.
		} // Fin dessinerAjout.

		function traitsVisiblesDansRegion(idsRegion) { // Filtre les traits utiles pour la vue active.
			return etat.traits.filter(function (t) { // Parcourt tous les traits.
				if (!traitEstAffiche(t)) return false; // Cache les traits reliés à un lieu caché hors Modification.
				if (regionActive === VUE_COMPLETE) return true; // En carte complète, tous les traits affichés sont visibles.
				if (t.mode === "libre") return true; // Les traits libres restent visibles sur le monde.
				return idsRegion[t.de] || idsRegion[t.vers]; // Un trait 2 lieux est visible si un bout est dans la région.
			}); // Fin filtre.
		} // Fin traitsVisiblesDansRegion.

		function contenuSvgTraits(idsRegion) { // Génère les courbes SVG des routes et rivières, étiquettes de distance et zones de clic.
			const enModif = Boolean(pleinEcran && modeEdition); // Indique si le mode Modification est actif.
			const facRoute = facteurLargeurRoute(camZoom); // Contre-échelle d'épaisseur pour que les routes ne grossissent pas au zoom.
			return traitsVisiblesDansRegion(idsRegion).map(function (t) { // Parcourt les traits visibles.
				const estRiv = t.genre === "riviere"; // Détermine s'il s'agit d'une rivière.
				const clsSel = t.id === selectionTrait ? " hc-trait-sel" : ""; // Classe de surbrillance si sélectionné.
				if (estRiv) { // Rivière courbe, fine à la source, évasée vers l'embouchure, bord plus foncé.
					const trRiv = tracerCourbeRiviere(t, etat, { pourParchemin: false }); // Tracé courbe de la rivière.
					if (!trRiv.dCentre) return ""; // Ignore si tracé invalide.
					const epaisNum = epaisseurRiviere(t, false); // Épaisseur nominale pour la poignée et la zone de clic.
					const epaisZone = String(Math.max(22, epaisNum + 10)); // Zone cliquable généreuse.
					let poigneeRivHtml = ""; // Poignée d'élargissement au milieu de la rivière sélectionnée.
					if (modeEdition && t.id === selectionTrait) { // Poignée visible uniquement en Modification sur la rivière choisie.
						const rep = milieuEtNormaleTrait(t, etat); // Milieu et normale sur la vraie courbe.
						if (rep) { // Si le repère est valide.
							const ce = calculerContreEchelle(camZoom), ecart = epaisNum / 2 + ECART_POIGNEE_LARGEUR * ce; // Un peu à côté de la berge.
							const px = (rep.mx + rep.nx * ecart).toFixed(1); // Coordonnée X de la poignée.
							const py = (rep.my + rep.ny * ecart).toFixed(1); // Coordonnée Y de la poignée.
							poigneeRivHtml = '<path class="hc-riviere-poignee" data-trait-id="' + echapper(t.id) + '" d="M0,-10 L10,0 L0,10 L-10,0 Z" transform="translate(' + px + ',' + py + ') scale(' + ce.toFixed(3) + ')"><title>Tirer pour élargir ou rétrécir la rivière</title></path>'; // Poignée interactive.
						} // Fin test repère.
					} // Fin test poignée rivière.
					return '<g class="hc-trait-g' + clsSel + '" data-trait-id="' + echapper(t.id) + '">' + // Groupe cliquable rivière.
						(trRiv.dBord ? '<path d="' + trRiv.dBord + '" fill="#1e4d7b" opacity="0.92" pointer-events="none"/>' : '') + // Bord plus foncé des berges.
						(trRiv.dEau ? '<path d="' + trRiv.dEau + '" fill="#60a5fa" opacity="0.92" pointer-events="none"/>' : '<path d="' + trRiv.dCentre + '" fill="none" stroke="#60a5fa" stroke-width="' + epaisNum + '" stroke-linecap="round" pointer-events="none"/>') + // Eau bleue évasée.
						'<path class="hc-trait-zone" d="' + trRiv.dCentre + '" fill="none" stroke="transparent" stroke-width="' + epaisZone + '" stroke-linecap="round" stroke-linejoin="round"/>' + // Zone de clic sur la courbe.
						(modeEdition && t.id === selectionTrait ? poigneesRouteSvg(t, trRiv.dCentre, trRiv.echantillon) : '') + // Points de la rivière choisie.
						poigneeRivHtml + // Poignée éventuelle.
						'</g>'; // Fin groupe rivière.
				} // Fin cas rivière éditeur.

				const trRte = tracerCourbeRoute(t, etat, { rognerIcones: false }); // Fonction unique de tracé courbe de la route.
				if (!trRte.d) return ""; // Ignore si un lieu manque ou tracé vide.
				const imp = infoImportanceRoute(t.importance); // Paramètres visuels selon "grande", "chemin" ou "sentier".
				const opRte = (enModif && t.id === selectionTrait) ? 1 : opaciteRoute(t, camZoom, { etat: etat, modeEdition: enModif }); // Opacité unique selon le zoom.
				const tiretsBase = imp.id === "sentier" ? TIRETS_SENTIER : "10 6"; // Petits tirets irréguliers pour sentier, tirets réguliers sur l'éditeur sinon.
				const tiretsAttr = ' data-tirets-base="' + tiretsBase + '" stroke-dasharray="' + miseAEchelleTirets(tiretsBase, facRoute) + '"'; // Tirets contre-échellés.
				const largBordBase = imp.editeur + 1.8; // Trait brun foncé dessous sur l'éditeur.
				const largCoeurBase = imp.editeur; // Trait clair dessus selon l'importance.
				const stylePtr = (!enModif && opRte <= 0.001) ? ' style="pointer-events:none"' : ''; // Désactive le clic en lecture quand invisible.
				let etiquetteHtml = ""; // Étiquette des jours de marche au milieu de la courbe.
				if (t.mode === "cases") { // Affiche les jours de marche sur les routes reliant deux lieux.
					const infoD = distanceRoute(etat, t); // Distance conservée telle que calculée auparavant.
					const repRte = milieuEtNormaleTrait(t, etat); // Vrai milieu de la courbe de la route.
					if (repRte) { // Si le milieu est défini.
						const texteDist = infoD.jours + " j" + (infoD.manuelle ? " ✎" : ""); // Libellé des jours.
						const larg = Math.max(38, texteDist.length * 7 + 12); // Largeur du cartouche.
						const mxf = repRte.mx.toFixed(1), myf = repRte.my.toFixed(1); // Coordonnées du milieu.
						etiquetteHtml = '<g data-etiquette-route="1" data-mx="' + mxf + '" data-my="' + myf + '" transform="translate(' + mxf + ',' + myf + ') scale(' + facRoute.toFixed(3) + ')" pointer-events="none">' + // Cartouche contre-échellé qui suit l'opacité du groupe route.
							'<rect x="' + (-larg / 2) + '" y="-10" width="' + larg + '" height="20" rx="5" ry="5" fill="#161412" stroke="' + (infoD.manuelle ? "#ffd27a" : "#dab867") + '" stroke-width="1" opacity="0.94"/>' + // Fond sombre.
							'<text x="0" y="0" fill="#ffd27a" font-size="11" font-weight="700" text-anchor="middle" dominant-baseline="central">' + echapper(texteDist) + '</text>' + // Texte des jours.
							'</g>'; // Fin cartouche.
					} // Fin test milieu.
				} // Fin étiquette route.
				return '<g class="hc-trait-g' + clsSel + '" data-trait-id="' + echapper(t.id) + '" data-route-id="' + echapper(t.id) + '" data-vue-editeur="1" opacity="' + opRte + '"' + stylePtr + '>' + // Groupe route suivant le zoom en direct.
					'<path d="' + trRte.d + '" fill="none" stroke="#4a3520" data-larg-base="' + largBordBase + '" stroke-width="' + (largBordBase * facRoute).toFixed(2) + '" stroke-linecap="round" stroke-linejoin="round" opacity="0.85" pointer-events="none"/>' + // Bord brun foncé dessous.
					'<path d="' + trRte.d + '" fill="none" stroke="#dab867" data-larg-base="' + largCoeurBase + '" stroke-width="' + (largCoeurBase * facRoute).toFixed(2) + '"' + tiretsAttr + ' stroke-linecap="round" stroke-linejoin="round" opacity="0.92" pointer-events="none"/>' + // Tracé terre dorée dessus.
					etiquetteHtml + // Étiquette suivant la même règle d'opacité.
					'<path class="hc-trait-zone" d="' + trRte.d + '" fill="none" stroke="transparent" stroke-width="22" stroke-linecap="round" stroke-linejoin="round"/>' + // Zone de clic suivant exactement la courbe.
					(modeEdition && t.id === selectionTrait ? poigneesRouteSvg(t, trRte.d, trRte.echantillon) : '') + // Points de passage à glisser sur la route choisie.
					'</g>'; // Fin groupe route.
			}).join(""); // Assemble tout le SVG.
		} // Fin contenuSvgTraits.

		function poigneesRouteSvg(t, d, echantillon) { // Points à glisser du tracé choisi, points pâles pour en ajouter, et « + » aux bouts d'une rivière.
			const ce = calculerContreEchelle(camZoom); // Même taille à l'écran à tous les zooms.
			const estRiv = t.genre === "riviere"; // Une rivière peut aussi s'allonger.
			const a = t.mode === "cases" ? trouverLieu(etat, t.de) : null, b = t.mode === "cases" ? trouverLieu(etat, t.vers) : null; // Lieux reliés.
			const relie = Boolean(a && b); // Vrai pour un tracé entre deux lieux.
			const suite = (relie ? [[a.x, a.y]].concat(t.points || [], [[b.x, b.y]]) : (t.points || [])).map(extrairePointEnPct); // Tout le tracé en pixels monde.
			const attrs = ' data-trait-id="' + echapper(t.id) + '"'; // Identifiant commun.
			const courbe = (echantillon && echantillon.points) || []; // Points de la courbe dessinée.
			const bleu = estRiv ? "#93c5fd" : "#ffd27a"; // Couleur des poignées.
			let html = '<path class="hc-route-ajout"' + attrs + ' d="' + d + '" fill="none" stroke="transparent" stroke-width="22"><title>Double-clic : ajouter un point</title></path>'; // Zone de double-clic.
			for (let i = 1; i < suite.length; i += 1) { // Un point pâle au milieu de chaque morceau.
				if (Math.hypot(suite[i][0] - suite[i - 1][0], suite[i][1] - suite[i - 1][1]) < 44 * ce) continue; // Pas la place.
				const mx = (suite[i][0] + suite[i - 1][0]) / 2, my = (suite[i][1] + suite[i - 1][1]) / 2; // Milieu en ligne droite.
				const c = courbe.reduce(function (m, q) { const e = Math.hypot(q[0] - mx, q[1] - my); return e < m.e ? { e: e, p: q } : m; }, { e: Infinity, p: [mx, my] }).p; // Point le plus proche sur la vraie courbe.
				html += '<circle class="hc-route-milieu"' + attrs + ' data-place="' + (relie ? i - 1 : i) + '" cx="' + c[0].toFixed(1) + '" cy="' + c[1].toFixed(1) + '" r="' + (5.5 * ce).toFixed(1) + '" fill="' + bleu + '" fill-opacity="0.45" stroke="#161412" stroke-width="' + ce.toFixed(1) + '"><title>Glisser pour ajouter un point ici</title></circle>'; // Point pâle.
			} // Fin milieux.
			html += (t.points || []).map(function (p, idx) { // Une poignée par point enregistré.
				const q = extrairePointEnPct(p); // Place en pixels monde.
				return '<circle class="hc-route-point"' + attrs + ' data-point-idx="' + idx + '" cx="' + q[0].toFixed(1) + '" cy="' + q[1].toFixed(1) + '" r="' + (7 * ce).toFixed(1) + '" fill="#161412" stroke="' + bleu + '" stroke-width="' + (2.5 * ce).toFixed(1) + '"><title>Glisser pour déplacer · Double-clic pour enlever</title></circle>'; // Poignée ronde.
			}).join(""); // Assemble les poignées.
			if (estRiv && suite.length >= 2) { // Un « + » après chaque bout de la rivière.
				[["debut", suite[0], suite[1]], ["fin", suite[suite.length - 1], suite[suite.length - 2]]].forEach(function (x) { // Source puis embouchure.
					const l = Math.hypot(x[1][0] - x[2][0], x[1][1] - x[2][1]) || 1; // Longueur du dernier morceau.
					const px = x[1][0] + ((x[1][0] - x[2][0]) / l) * 30 * ce, py = x[1][1] + ((x[1][1] - x[2][1]) / l) * 30 * ce; // Juste après le bout.
					html += '<g class="hc-riviere-allonger"' + attrs + ' data-bout="' + x[0] + '" data-px="' + px.toFixed(1) + '" data-py="' + py.toFixed(1) + '" transform="translate(' + px.toFixed(1) + ',' + py.toFixed(1) + ') scale(' + ce.toFixed(3) + ')"><circle r="10" fill="#2563eb" stroke="#ffffff" stroke-width="2"/><path d="M-5,0 H5 M0,-5 V5" stroke="#ffffff" stroke-width="2.4"/><title>Glisser pour allonger la rivière</title></g>'; // Bouton « + ».
				}); // Fin bouts.
			} // Fin allongement.
			return html; // Toutes les poignées.
		} // Fin poigneesRouteSvg.

		function svgUneRegionEditeur(r, ce, opLabel, afficherLabel) { // Génère le SVG d'une région (ou du contour du monde) sur l'éditeur.
			if (!r || !Array.isArray(r.points) || r.points.length < 3) return ""; // Ignore les polygones incomplets.
			const pts = r.points.map(function (p) { // Convertit chaque sommet enregistré en pixels monde (pour poignées et bords).
				return ((p.x / 100) * MONDE_L).toFixed(1) + "," + ((p.y / 100) * MONDE_H).toFixed(1); // Paire x,y.
			}).join(" "); // Chaîne des sommets enregistrés.
			const lisse = lisserContourPolygone(r.points, { // Contour lissé et légèrement irrégulier à l'affichage seulement.
				amplitude: r.estContour ? 9 : 6, // Côte un peu plus découpée que les frontières internes.
				pasSub: r.estContour ? 42 : 52, // Pas de subdivision fixe.
				cle: r.estContour ? "cote" : ("reg:" + r.id) // Graine stable.
			}); // Fin lissage d'affichage.
			const estSel = r.id === selectionRegion; // Indique si cette région est sélectionnée.
			const enEditionForme = estSel && mode !== "region" && mode !== "region_rect"; // Poignées actives si sélectionnée hors tracé.
			const centre = centrePolygone(r.points); // Centre de la zone pour écrire le nom.
			const cx = (centre.x / 100) * MONDE_L; // Centre X en pixels.
			const cy = (centre.y / 100) * MONDE_H; // Centre Y en pixels.
			const corpsHtml = (enEditionForme && !r.estContour) // Corps plein déplaçable à la souris quand une région (hors contour du monde) est sélectionnée.
				? '<polygon class="hc-region-corps" data-region-id="' + echapper(r.id) + '" points="' + pts + '" fill="transparent" stroke="none"/>' // Zone intérieure glissable.
				: ''; // Sinon pas de blocage du pan caméra ni de glissement global du contour du monde.
			const guideEditionHtml = enEditionForme // Fin guide reliant les poignées enregistrées pendant l'édition des sommets.
				? '<polygon points="' + pts + '" fill="none" stroke="' + echapper(r.couleur) + '" stroke-width="1.2" stroke-dasharray="4 4" opacity="0.45" pointer-events="none"/>' // Repère léger des arêtes entre poignées.
				: ''; // Caché hors édition de forme.
			const bordsHtml = enEditionForme ? r.points.map(function (p, idx) { // Bords cliquables en double-clic pour ajouter un sommet.
				const p2 = r.points[(idx + 1) % r.points.length]; // Sommet suivant du bord.
				const x1 = ((p.x / 100) * MONDE_L).toFixed(1), y1 = ((p.y / 100) * MONDE_H).toFixed(1); // Début bord.
				const x2 = ((p2.x / 100) * MONDE_L).toFixed(1), y2 = ((p2.y / 100) * MONDE_H).toFixed(1); // Fin bord.
				return '<line class="hc-region-bord" data-region-id="' + echapper(r.id) + '" data-bord-idx="' + idx + '" x1="' + x1 + '" y1="' + y1 + '" x2="' + x2 + '" y2="' + y2 + '" stroke="transparent" stroke-width="20"/>'; // Zone de double-clic.
			}).join("") : ""; // Aucun bord interactif si non sélectionnée.
			const sommetsHtml = enEditionForme ? r.points.map(function (p, idx) { // Poignées des sommets enregistrés si sélectionnée.
				const sx = (p.x / 100) * MONDE_L; // X du sommet enregistré.
				const sy = (p.y / 100) * MONDE_H; // Y du sommet enregistré.
				return '<circle class="hc-region-sommet" data-region-id="' + echapper(r.id) + '" data-sommet-idx="' + idx + '" cx="' + sx.toFixed(1) + '" cy="' + sy.toFixed(1) + '" r="8" fill="#161412" stroke="' + echapper(r.couleur) + '" stroke-width="3"><title>Glisser pour déplacer · Double-clic pour supprimer</title></circle>'; // Poignée ronde.
			}).join("") : ""; // Aucun sommet si non sélectionnée.
			const labelHtml = afficherLabel ? ( // Nom de la région au centre.
				'<g class="hc-region-label-g" data-cx="' + cx.toFixed(1) + '" data-cy="' + cy.toFixed(1) + '" data-op-base="0.88" transform="translate(' + cx.toFixed(1) + ',' + cy.toFixed(1) + ') scale(' + ce + ')" opacity="' + opLabel + '">' + // Conteneur contre-échellé.
				'<text class="hc-region-label" x="0" y="0" fill="' + echapper(r.couleur) + '" stroke="#14101d" stroke-width="5" paint-order="stroke" font-size="20" font-weight="800" letter-spacing="3.5" text-anchor="middle">' + echapper(r.nom.toUpperCase()) + '</text>' + // Nom espacé.
				'</g>' // Fin conteneur label.
			) : ''; // Pas de label pour le contour du monde.
			const estEau = estRegionEau(r); // Distingue une étendue d'eau (lac, mer) d'une région de terre.
			const tiretsContour = r.estContour ? ' stroke-dasharray="10 5"' : (!estEau && !estSel ? ' stroke-dasharray="5 5"' : ''); // Pointillé discret pour les frontières non sélectionnées.
			const opFond = r.estContour ? "0.02" : (estEau ? (estSel ? "0.68" : "0.55") : (estSel ? "0.14" : "0.06")); // Eau plus opaque pour noyer le terrain dessous.
			const vaguesHtml = estEau ? svgVaguesEau(r.points, "#dbeafe", "0.55") : ""; // Petites vagues claires dans le lac sur l'éditeur.
			const largBord = estSel ? "4.2" : (estEau ? "2.2" : (r.estContour ? "2.6" : "2.0")); // Frontière plus fine hors sélection.
			return '<g class="hc-region-g' + (estEau ? ' hc-region-eau' : '') + '" data-region-id="' + echapper(r.id) + '">' + // Groupe de la région.
				'<path d="' + lisse.d + '" fill="' + echapper(r.couleur) + '" fill-opacity="' + opFond + '" stroke="' + echapper(r.couleur) + '" stroke-width="' + largBord + '"' + tiretsContour + ' stroke-linejoin="round" pointer-events="none"/>' + // Contour lissé affiché.
				guideEditionHtml + // Guide fin entre les poignées pendant l'édition.
				vaguesHtml + // Vagues éventuelles si étendue d'eau.
				corpsHtml + // Corps déplaçable si sélectionné.
				'<path class="hc-region-zone" data-region-id="' + echapper(r.id) + '" d="' + lisse.d + '" fill="none" stroke="transparent" stroke-width="20" stroke-linejoin="round"/>' + // Zone cliquable sur la bordure lissée.
				bordsHtml + // Bords enregistrés pour ajout de sommet au double-clic.
				labelHtml + // Nom éventuel.
				sommetsHtml + // Sommets déplaçables enregistrés.
				'</g>'; // Fin groupe région.
		} // Fin svgUneRegionEditeur.

		function contenuSvgRegionsEditeur() { // Génère les frontières, noms et sommets déplaçables des régions sur l'éditeur.
			const ce = calculerContreEchelle(camZoom); // Contre-échelle pour garder les noms de région lisibles en dézoom.
			const opLabel = opaciteNomRegion(camZoom, 0.88); // Opacité du nom de région selon le zoom (fondu à l'approche).
			const contourObj = trouverRegion(ID_CONTOUR); // Contour du monde (côte autour de la carte).
			const contourSvg = (regionActive === VUE_COMPLETE || selectionRegion === ID_CONTOUR) ? svgUneRegionEditeur(contourObj, ce, opLabel, false) : ""; // Affiche le contour en vue complète ou si sélectionné.
			const regsSvg = trierRegionsAffichage(regionsVisibles()).map(function (r) { // Parcourt les terres puis les eaux au-dessus.
				return svgUneRegionEditeur(r, ce, opLabel, true); // Dessine chaque région avec son nom.
			}).join(""); // Assemble les régions.

			let traceHtml = ""; // Tracé en cours si l'outil Région est actif.
			if (mode === "region" && traceRegionEnCours.length > 0) { // S'il y a au moins 1 coin posé.
				const ptsTrace = traceRegionEnCours.map(function (p) { // Convertit en pixels.
					return ((p.x / 100) * MONDE_L).toFixed(1) + "," + ((p.y / 100) * MONDE_H).toFixed(1); // Paire x,y.
				}).join(" "); // Chaîne de points.
				const pointsSvg = traceRegionEnCours.map(function (p, idx) { // Dessine chaque coin posé.
					const px = (p.x / 100) * MONDE_L; // X du coin.
					const py = (p.y / 100) * MONDE_H; // Y du coin.
					const estPremierFermable = idx === 0 && traceRegionEnCours.length >= 3; // 1er point cliquable pour fermer.
					return '<circle cx="' + px.toFixed(1) + '" cy="' + py.toFixed(1) + '" r="' + (estPremierFermable ? "10" : "6") + '" fill="' + (estPremierFermable ? "#ffd27a" : "#ffffff") + '" stroke="#161412" stroke-width="2" pointer-events="none"/>'; // Marqueur du coin.
				}).join(""); // Assemble les marqueurs.
				traceHtml = '<polyline points="' + ptsTrace + '" fill="none" stroke="#ffd27a" stroke-width="3" stroke-dasharray="8 6" pointer-events="none"/>' + pointsSvg; // Ligne et sommets en cours.
			} // Fin tracé en cours.

			return contourSvg + regsSvg + traceHtml; // Retourne contour, régions et tracé en cours.
		} // Fin contenuSvgRegionsEditeur.

		function contenuSvgLiensParents(idsRegion) { // Trace de fins traits pointillés entre les intérieurs/secrets et leur lieu parent.
			if (camZoom < ZOOM_SEUIL_NIVEAU_4) return ""; // N'affiche les liens de rattachement qu'en zoom proche.
			return (etat.lieux || []).map(function (l) { // Parcourt tous les lieux.
				if (!lieuEstAffiche(l) || !l.lieu_parent || !idsRegion[l.id] || estRange(l)) return ""; // Ignore si caché, sans parent ou hors vue.
				const parent = trouverLieu(etat, l.lieu_parent); // Cherche le lieu parent.
				if (!lieuEstAffiche(parent)) return ""; // Ignore si parent introuvable ou caché.
				const x1 = (parent.x / 100) * MONDE_L; // Coordonnée X du parent.
				const y1 = (parent.y / 100) * MONDE_H; // Coordonnée Y du parent.
				const x2 = (l.x / 100) * MONDE_L; // Coordonnée X de l'enfant.
				const y2 = (l.y / 100) * MONDE_H; // Coordonnée Y de l'enfant.
				return '<line x1="' + x1.toFixed(1) + '" y1="' + y1.toFixed(1) + '" x2="' + x2.toFixed(1) + '" y2="' + y2.toFixed(1) + '" stroke="#9ca3af" stroke-width="1.4" stroke-dasharray="3 3" opacity="0.65"/>'; // Lien discret.
			}).join(""); // Assemble les liens.
		} // Fin contenuSvgLiensParents.

		function contenuSvgPlateau(idsRegion) { // Assemble régions, liens parents puis traits dans le calque SVG de l'éditeur.
			return contenuSvgRegionsEditeur() + contenuSvgLiensParents(idsRegion) + contenuSvgTraits(idsRegion) + svgDecors(calculerContreEchelle(camZoom)) + svgTrajetHistoire(calculerContreEchelle(camZoom)); // Régions dessous, liens parents et traits dessus.
		} // Fin contenuSvgPlateau.

		function dessinerPlateau() { // Dessine la carte de la région avec caméra déplaçable.
			assurerRegionValide(); // Vérifie la région active.
			const dansReg = lieuxDeRegion(regionActive); // Lieux de la région affichée.
			const idsRegion = {}; // Dictionnaire des ids de la région active.
			dansReg.forEach(function (l) { idsRegion[l.id] = true; }); // Remplit le dictionnaire.

			const voisinsIds = {}; // Lieux d'autres régions reliés par une route visible.
			etat.traits.forEach(function (t) { // Cherche les voisins reliés.
				if (t.mode !== "cases" || !traitEstAffiche(t)) return; // Seulement les traits visibles entre 2 lieux.
				if (idsRegion[t.de] && !idsRegion[t.vers]) voisinsIds[t.vers] = true; // Ajoute le voisin d'arrivée.
				if (idsRegion[t.vers] && !idsRegion[t.de]) voisinsIds[t.de] = true; // Ajoute le voisin de départ.
			}); // Fin boucle traits.

			const cols = detecterCollisions(dansReg); // Détecte les lieux qui se touchent dans la vue active.
			const clsLibre = (modeEdition && (mode === "route_libre" || mode === "riviere_libre")) ? " hc-mode-libre" : ""; // Classe dessin libre uniquement en modification.
			const clsRegion = (modeEdition && (mode === "region" || mode === "region_rect")) ? " hc-mode-region" : ""; // Classe tracé de région uniquement en modification.
			const attrsZoom = ' data-zoom-niv2="' + (camZoom >= ZOOM_SEUIL_NIVEAU_2 ? "1" : "0") + '"' + // Palier affichage niveau 2.
				' data-zoom-niv3="' + (camZoom >= ZOOM_SEUIL_NIVEAU_3 ? "1" : "0") + '"' + // Palier affichage niveau 3.
				' data-zoom-niv4="' + (camZoom >= ZOOM_SEUIL_NIVEAU_4 ? "1" : "0") + '"'; // Palier affichage niveau 4.
			const nbRanges = {}; // Nombre d'intérieurs et de secrets rangés dans chaque lieu.
			dansReg.forEach(function (l) { if (estRange(l)) nbRanges[l.lieu_parent] = (nbRanges[l.lieu_parent] || 0) + 1; }); // Compte par parent.
			const casesHtml = dansReg.map(function (l) { // Cases interactives de la région.
				const clsRange = estRange(l) ? " hc-case-rangee" : ""; // Caché dans son parent.
				const tLieu = devinerTypeLieu(l); // Type automatique ou choisi.
				const niv = niveauLieu(l); // Niveau d'affichage GTA (1 à 4).
				const infoT = tailleLieu(tLieu); // Taille et statut majeur/petit.
				const clsSel = l.id === selection ? " hc-sel" : ""; // Surbrillance si sélectionné.
				const clsDep = l.id === departTrait ? " hc-depart" : ""; // Surbrillance si 1er lieu d'un trait.
				const clsCol = cols.ids[l.id] ? " hc-case-collision" : ""; // Alerte collision.
				const clsFiltre = !correspondAuFiltre(l) ? " hc-case-filtre-masque" : ""; // Atténue si hors filtre type/région.
				const clsCapitale = tLieu === "capitale" ? " hc-case-capitale" : ""; // Capitale affichée plus grande.
				const clsTaille = (niv <= 2 || infoT.majeur) ? " hc-case-majeur" : " hc-case-petit"; // Classe selon niveau/taille.
				const clsInterieur = tLieu === "interieur" ? " hc-case-interieur" : ""; // Petite pastille pour les intérieurs.
				const clsSecret = (tLieu === "secret" || l.etat_jeu === "secret") ? " hc-case-secret" : ""; // Étoile dorée pour les secrets.
				const etatJeu = l.etat_jeu || "prevu"; // État d'avancement du lieu.
				const clsEtat = " hc-etat-" + etatJeu; // Classe visuelle selon fait / prévu / secret.
				const estCacheJoueur = l.visible_joueur === false; // Indique si ce lieu est caché au joueur (visible uniquement en Modification).
				const clsCache = estCacheJoueur ? " hc-case-cache-joueur" : ""; // Atténuation et bordure pointillée en mode Modification.
				const iconeSecret = clsSecret ? '<span class="hc-case-etoile" title="Secret">★</span>' : ''; // Étoile dorée des secrets.
				const styleType = styleCaseTypeLieu(etat, tLieu); // Variables CSS de couleur, bordure et texte contrasté du type.
				return '<div class="hc-case' + clsSel + clsDep + clsCol + clsFiltre + clsCapitale + clsTaille + clsInterieur + clsSecret + clsEtat + clsCache + clsRange + '" data-id="' + echapper(l.id) + '" data-type="' + echapper(tLieu) + '" data-niveau="' + niv + '" data-etat="' + echapper(etatJeu) + '" data-parent="' + echapper(l.lieu_parent || "") + '" style="left:' + l.x + '%;top:' + l.y + '%;' + styleType + '">' + // Case positionnée avec son niveau et sa couleur de type.
					iconeSecret + // Étoile dorée éventuelle.
					'<span class="hc-case-nom">' + echapper(l.nom) + '</span>' + // Nom du lieu.
					(l.surnom ? '<span class="hc-case-surnom">' + echapper(l.surnom) + '</span>' : '') + // Surnom discret.
					(nbRanges[l.id] ? '<span class="hc-case-plus" title="Clique pour voir les lieux rangés ici">+' + nbRanges[l.id] + '</span>' : '') + // Nombre de lieux rangés dedans.
					'</div>'; // Fin case.
			}).join(""); // Assemble les cases.

			const voisinsHtml = Object.keys(voisinsIds).map(function (vid) { // Repères des lieux voisins d'autres régions.
				const v = trouverLieu(etat, vid); // Récupère le lieu voisin.
				if (!v) return ""; // Ignore si introuvable.
				return '<div class="hc-case-voisin" data-voisin-reg="' + echapper((v.region || "").trim() || REGION_VIDE) + '" style="left:' + v.x + '%;top:' + v.y + '%" title="Aller à sa région">' + // Repère discret.
					'<span class="hc-case-nom">↗ ' + echapper(v.nom) + '</span>' + // Nom avec flèche.
					'<span class="hc-case-reg">' + echapper(v.region || "Sans région") + '</span>' + // Région d'origine.
					'</div>'; // Fin repère voisin.
			}).join(""); // Assemble les voisins.

			const texteTraceCourt = mode === "region_rect" // Texte court adapté à la barre fine du haut.
				? (typeNouvelleRegion === "eau" ? "▭ Glisser un lac" : "▭ Glisser un cadre") // Consigne courte pour rectangle rapide.
				: ((typeNouvelleRegion === "eau" ? "🌊 " : "🗺️ ") + traceRegionEnCours.length + " coin" + (traceRegionEnCours.length > 1 ? "s" : "") + (traceRegionEnCours.length >= 3 ? " · clic 1er pt" : " (3 min)")); // Compteur compact de coins.
			const barreTraceHtml = (pleinEcran && modeEdition && (mode === "region" || mode === "region_rect")) // Barre flottante fine pendant le tracé d'une région.
				? '<div class="hc-pe-trace-barre" title="' + echapper(libelleMode()) + '">' + // Barre fine en haut du plateau sur une ligne.
				  '<span>' + echapper(texteTraceCourt) + '</span>' + // Indication courte du tracé actif.
				  (mode === "region" && traceRegionEnCours.length >= 3 ? '<button type="button" class="at-btn at-btn-or hc-reg-fermer-trace" title="Fermer la frontière">✓ Fermer</button>' : '') + // Bouton compact pour fermer le polygone.
				  '<button type="button" class="at-btn hc-reg-annuler-trace" title="Annuler le tracé">✕ Annuler</button>' + // Bouton compact pour annuler le tracé.
				  '</div>' // Fin barre flottante.
				: ''; // Masquée hors tracé.

			const etendue = calculerEtendueMonde(); // Étendue dynamique du monde pour la grille et le SVG.
			const styleEtendue = 'left:' + etendue.minX + 'px;top:' + etendue.minY + 'px;width:' + etendue.l + 'px;height:' + etendue.h + 'px'; // Style commun grille et SVG.
			const styleGrille = styleEtendue + ';background-position:' + (-etendue.minX) + 'px ' + (-etendue.minY) + 'px'; // Garde la grille alignée sur (0, 0).

			zPlateau.innerHTML = '<div class="hc-tableau' + clsLibre + clsRegion + '"' + attrsZoom + ' tabindex="0" aria-label="Carte de la région, glisser ou utiliser les flèches pour déplacer la caméra, Ctrl+molette pour zoomer">' + // Fenêtre caméra avec paliers de zoom.
				'<div class="hc-monde" style="transform:translate(' + camX + 'px,' + camY + 'px) scale(' + camZoom + ')">' + // Monde déplacé et zoomé en 2D par la caméra.
				'<div class="hc-grille" style="' + styleGrille + '"></div>' + // Grille de fond sur toute l'étendue.
				'<svg class="hc-svg" style="' + styleEtendue + '" viewBox="' + etendue.minX + ' ' + etendue.minY + ' ' + etendue.l + ' ' + etendue.h + '">' + contenuSvgPlateau(idsRegion) + '</svg>' + // Calque SVG des régions et traits.
				voisinsHtml + // Repères voisins cliquables.
				casesHtml + // Cases des lieux de la région.
				'</div>' + // Fin monde.
				barreTraceHtml + // Barre flottante de tracé éventuelle.
				'<div class="hc-cam-info">' + // Contrôle caméra et zoom.
				'<button type="button" class="hc-cam-btn hc-zoom-moins" title="Dézoomer">−</button>' + // Bouton dézoomer.
				'<span class="hc-zoom-val">' + Math.round(camZoom * 100) + '%</span>' + // Zoom courant.
				'<button type="button" class="hc-cam-btn hc-zoom-plus" title="Zoomer">+</button>' + // Bouton zoomer.
				'<button type="button" class="hc-cam-btn hc-btn-centrer">Centrer</button>' + // Bouton centrer.
				'</div>' + // Fin contrôle caméra.
				'</div>'; // Fin tableau.

			const tableau = zPlateau.querySelector(".hc-tableau"); // Fenêtre caméra.
			if (tableau) rangerCases(tableau); // Range les cartons qui se recouvrent dès le dessin.
			const svg = tableau.querySelector(".hc-svg"); // Calque SVG.
			const bFermerTracePl = tableau.querySelector(".hc-reg-fermer-trace"); // Bouton fermer la frontière flottant.
			if (bFermerTracePl) {
				bFermerTracePl.addEventListener("pointerdown", function (e) { e.stopPropagation(); }); // Évite de poser un point.
				bFermerTracePl.addEventListener("click", function (e) { e.stopPropagation(); terminerTraceRegion(); }); // Ferme la frontière.
			} // Fin fermer tracé flottant.
			const bAnnTracePl = tableau.querySelector(".hc-reg-annuler-trace"); // Bouton annuler tracé flottant.
			if (bAnnTracePl) {
				bAnnTracePl.addEventListener("pointerdown", function (e) { e.stopPropagation(); }); // Évite de poser un point.
				bAnnTracePl.addEventListener("click", function (e) { // Annule le tracé et revient au mode déplacer.
					e.stopPropagation(); // Bloque la propagation.
					traceRegionEnCours = []; // Vide le tracé.
					lieuEnAttenteNouvelleRegion = ""; // Annule l'attente éventuelle.
					mode = "deplacer"; // Revient au mode déplacer.
					dessinerTout(); // Redessine tout.
				}); // Fin annuler tracé.
			} // Fin annuler tracé flottant.
			attacherGestesZoomPan(tableau); // Ctrl+molette et pincement tactile.
			const btnCentrer = tableau.querySelector(".hc-btn-centrer"); // Bouton recentrer.
			if (btnCentrer) { // Branche le bouton Centrer.
				btnCentrer.addEventListener("pointerdown", function (e) { e.stopPropagation(); }); // Évite de démarrer un pan.
				btnCentrer.addEventListener("click", function (e) { e.stopPropagation(); centrerSurRegion(); }); // Centre sur la région.
			} // Fin bouton centrer.
			const btnZoomPlus = tableau.querySelector(".hc-zoom-plus"); // Bouton +.
			if (btnZoomPlus) {
				btnZoomPlus.addEventListener("pointerdown", function (e) { e.stopPropagation(); });
				btnZoomPlus.addEventListener("click", function (e) { e.stopPropagation(); zoomerSurPoint(camZoom * ZOOM_PAS, null, null, tableau); });
			} // Fin bouton +.
			const btnZoomMoins = tableau.querySelector(".hc-zoom-moins"); // Bouton −.
			if (btnZoomMoins) {
				btnZoomMoins.addEventListener("pointerdown", function (e) { e.stopPropagation(); });
				btnZoomMoins.addEventListener("click", function (e) { e.stopPropagation(); zoomerSurPoint(camZoom / ZOOM_PAS, null, null, tableau); });
			} // Fin bouton −.

			tableau.addEventListener("keydown", function (e) { // Déplacement de la caméra aux flèches du clavier.
				let dx = 0; // Déplacement horizontal demandé.
				let dy = 0; // Déplacement vertical demandé.
				if (e.key === "ArrowLeft") dx = PAS_CLAVIER; // Flèche gauche déplace la vue vers la gauche.
				else if (e.key === "ArrowRight") dx = -PAS_CLAVIER; // Flèche droite déplace la vue vers la droite.
				else if (e.key === "ArrowUp") dy = PAS_CLAVIER; // Flèche haut déplace la vue vers le haut.
				else if (e.key === "ArrowDown") dy = -PAS_CLAVIER; // Flèche bas déplace la vue vers le bas.
				else return; // Ignore les autres touches.
				e.preventDefault(); // Empêche le défilement de la page.
				const b = bornerCamera(camX + dx, camY + dy); // Borne la nouvelle position.
				camX = b.x; // Applique X.
				camY = b.y; // Applique Y.
				appliquerCamera(); // Met à jour le DOM.
			}); // Fin clavier caméra.

			tableau.querySelectorAll(".hc-case-voisin").forEach(function (el) { // Clic sur un lieu voisin d'une autre région.
				el.addEventListener("pointerdown", function (e) { e.stopPropagation(); }); // Évite de démarrer un pan.
				el.addEventListener("click", function () { // Bascule vers la région du lieu voisin.
					regionActive = this.dataset.voisinReg; // Active sa région.
					selectionTrait = ""; // Efface la sélection de trait.
					const dansCible = lieuxDeRegion(regionActive); // Lieux de la région cible.
					selection = dansCible.length ? dansCible[0].id : ""; // Sélectionne le 1er lieu.
					dessinerTout(); // Redessine.
					centrerSurRegion(); // Centre la caméra sur cette région.
				}); // Fin clic voisin.
			}); // Fin boucle voisins.

			// Glisser-déposer et clic sur chaque case lieu.
			tableau.querySelectorAll(".hc-case").forEach(function (el) { // Parcourt les cases.
				el.addEventListener("pointerdown", function (e) { // Début d'appui sur une case.
					const id = el.dataset.id; // Id du lieu touché.
					if (!modeEdition) { // En mode Aperçu : aucun glissement de lieu possible, un clic ouvre la fiche en lecture.
						const startX = e.clientX; // Position souris départ X.
						const startY = e.clientY; // Position souris départ Y.
						function surUpApercu(ev) { // Fin d'appui en mode Aperçu.
							window.removeEventListener("pointerup", surUpApercu); // Nettoie l'écouteur up.
							if (Math.hypot(ev.clientX - startX, ev.clientY - startY) <= 6) { // Simple clic sans glisser la caméra.
								gererClicLieu(id); // Ouvre la fiche du lieu en lecture seule.
							} // Fin test clic simple.
						} // Fin surUpApercu.
						window.addEventListener("pointerup", surUpApercu); // Écoute le relâchement.
						return; // Laisse le plateau gérer un éventuel pan de la caméra.
					} // Fin garde Aperçu.
					if (mode === "route_libre" || mode === "riviere_libre" || mode === "region" || mode === "region_rect") return; // Laisse le tracé gérer.
					e.stopPropagation(); // Empêche le pan de la caméra.
					const lieu = trouverLieu(etat, id); // Objet lieu.
					if (!lieu) return; // Sécurité.

					const startX = e.clientX; // Position souris départ X.
					const startY = e.clientY; // Position souris départ Y.
					const origX = lieu.x; // Position lieu départ X (%).
					const origY = lieu.y; // Position lieu départ Y (%).
					const enfantsLieu = collecterEnfantsLieu(etat, lieu.id); // Enfants (intérieurs/secrets) qui suivent ce parent.
					const etatAvant = copier(etat); // Instantané avant déplacement pour ↩ Annuler.
					let aBouge = false; // Indique si on a glissé (> 6 px) ou juste cliqué.
					if (el.setPointerCapture) { try { el.setPointerCapture(e.pointerId); } catch (err) {} } // Capture le pointeur.

					function nettoyerGlissement() { // Retire les écouteurs et libère le glissement actif.
						window.removeEventListener("pointermove", surMove); // Nettoie l'écouteur move.
						window.removeEventListener("pointerup", surUp); // Nettoie l'écouteur up.
						glissementEnCours = null; // Libère le glissement actif.
					} // Fin nettoyerGlissement.

					glissementEnCours = { // Permet à Échap d'annuler le déplacement en cours.
						annuler: function () { // Restaure la position d'origine du lieu et de ses enfants.
							nettoyerGlissement(); // Coupe les écouteurs.
							lieu.x = origX; // Restaure X d'origine.
							lieu.y = origY; // Restaure Y d'origine.
							enfantsLieu.forEach(function (enf) { enf.lieu.x = enf.origX; enf.lieu.y = enf.origY; }); // Restaure les enfants.
							dessinerTout(); // Redessine la carte à la position d'origine.
						} // Fin annuler.
					}; // Fin glissementEnCours.

					function surMove(ev) { // Pendant le glisser.
						if (mode !== "deplacer") return; // Glisser uniquement en mode déplacer.
						const dx = ev.clientX - startX; // Écart X en pixels.
						const dy = ev.clientY - startY; // Écart Y en pixels.
						if (!aBouge && Math.hypot(dx, dy) <= 6) return; // Protection anti-déplacement accidentel (seuil > 6 px).
						aBouge = true; // Confirme le glisser.
						const dxPct = (dx / (MONDE_L * camZoom)) * 100; // Décalage X en %.
						const dyPct = (dy / (MONDE_H * camZoom)) * 100; // Décalage Y en %.
						lieu.x = arrondir1(origX + dxPct); // Nouvelle position X (sans borne fixe).
						lieu.y = arrondir1(origY + dyPct); // Nouvelle position Y (sans borne fixe).
						el.style.left = lieu.x + "%"; // Met à jour la case à l'écran.
						el.style.top = lieu.y + "%"; // Met à jour la case à l'écran.
						enfantsLieu.forEach(function (enf) { // Déplace chaque enfant avec son parent.
							enf.lieu.x = arrondir1(enf.origX + dxPct); // Nouvelle X de l'enfant.
							enf.lieu.y = arrondir1(enf.origY + dyPct); // Nouvelle Y de l'enfant.
							const enfDom = tableau.querySelector('.hc-case[data-id="' + enf.lieu.id + '"]'); // Case DOM de l'enfant.
							if (enfDom) { enfDom.style.left = enf.lieu.x + "%"; enfDom.style.top = enf.lieu.y + "%"; } // Met à jour à l'écran.
						}); // Fin déplacement enfants.
						synchroniserEtendueSvg(); // Agrandit la grille et les SVG si le lieu s'éloigne.
						svg.innerHTML = contenuSvgPlateau(idsRegion); // Met à jour régions et traits en direct.
						dessinerCollisions(); // Met à jour l'alerte de collision en direct.
						actualiserSvgApercu(); // Met à jour l'aperçu parchemin en direct.
					} // Fin surMove.

					function surUp() { // Fin de l'appui.
						nettoyerGlissement(); // Nettoie les écouteurs et l'état de glissement.
						if (aBouge) { // Si la case a été déplacée (> 6 px).
							enregistrerAnnulation(etatAvant, "déplacement de lieu"); // Enregistre pour ↩ Annuler.
							lieu.region = regionPourPoint(etat.regions, lieu.x, lieu.y); // Recalcule la région où tombe le lieu.
							enfantsLieu.forEach(function (enf) { // Recalcule aussi la région des enfants déplacés.
								enf.lieu.region = regionPourPoint(etat.regions, enf.lieu.x, enf.lieu.y); // Région de l'enfant.
							}); // Fin recalcul régions enfants.
							sauvegarder(); // Sauvegarde le brouillon.
							dessinerTout(); // Rafraîchit onglets, plateau, fiche et pied.
						} else { // Sinon c'était un clic simple sans mouvement.
							gererClicLieu(id); // Ouvre sa fiche ou lie un trait selon le mode.
						} // Fin test mouvement.
					} // Fin surUp.

					window.addEventListener("pointermove", surMove); // Écoute le déplacement.
					window.addEventListener("pointerup", surUp); // Écoute le relâchement.
				}); // Fin pointerdown case.
			}); // Fin boucle cases.

			// Déplacement des sommets d'une région sélectionnée (uniquement en mode Modification).
			svg.querySelectorAll(".hc-region-sommet").forEach(function (c) { // Parcourt chaque sommet de région.
				c.addEventListener("pointerdown", function (e) { // Début de déplacement d'un sommet.
					if (!modeEdition || mode !== "deplacer") return; // Actif uniquement en mode Modification + déplacer.
					e.stopPropagation(); // Empêche le pan de la caméra.
					const reg = trouverRegion(c.dataset.regionId); // Région propriétaire.
					const idx = parseInt(c.dataset.sommetIdx, 10); // Indice du sommet.
					if (!reg || isNaN(idx) || !reg.points[idx]) return; // Sécurité.
					const startX = e.clientX; // Souris départ X.
					const startY = e.clientY; // Souris départ Y.
					const origX = reg.points[idx].x; // Sommet départ X (%).
					const origY = reg.points[idx].y; // Sommet départ Y (%).
					const etatAvant = copier(etat); // Instantané avant déplacement pour ↩ Annuler.
					let aBouge = false; // Indique si le sommet a bougé.

					function nettoyerGlissementSommet() { // Retire les écouteurs et libère le glissement actif.
						window.removeEventListener("pointermove", surMoveSommet); // Nettoie move.
						window.removeEventListener("pointerup", surUpSommet); // Nettoie up.
						glissementEnCours = null; // Libère le glissement actif.
					} // Fin nettoyerGlissementSommet.

					glissementEnCours = { // Permet à Échap d'annuler le déplacement du sommet.
						annuler: function () { // Restaure les coordonnées d'origine du sommet.
							nettoyerGlissementSommet(); // Coupe les écouteurs.
							reg.points[idx].x = origX; // Restaure X.
							reg.points[idx].y = origY; // Restaure Y.
							dessinerTout(); // Redessine.
						} // Fin annuler.
					}; // Fin glissementEnCours.

					function surMoveSommet(ev) { // Pendant le déplacement du sommet.
						const dx = ev.clientX - startX; // Écart X.
						const dy = ev.clientY - startY; // Écart Y.
						if (!aBouge && Math.hypot(dx, dy) < 3) return; // Seuil anti-tremblement.
						aBouge = true; // Confirme le mouvement.
						reg.points[idx].x = arrondir1(origX + (dx / (MONDE_L * camZoom)) * 100); // Nouvelle coordonnée X (sans borne fixe).
						reg.points[idx].y = arrondir1(origY + (dy / (MONDE_H * camZoom)) * 100); // Nouvelle coordonnée Y (sans borne fixe).
						synchroniserEtendueSvg(); // Agrandit la grille et les SVG si le sommet s'éloigne.
						svg.innerHTML = contenuSvgPlateau(idsRegion); // Met à jour la frontière en direct.
						actualiserSvgApercu(); // Met à jour l'aperçu parchemin en direct.
					} // Fin surMoveSommet.

					function surUpSommet() { // Fin du déplacement du sommet.
						nettoyerGlissementSommet(); // Nettoie les écouteurs.
						if (aBouge) { // Si la frontière a été modifiée.
							enregistrerAnnulation(etatAvant, reg.estContour ? "modification du contour du monde" : "modification de région"); // Enregistre pour ↩ Annuler.
							if (!reg.estContour) recalculerRegionsLieux(); // Met à jour l'appartenance des lieux aux régions.
							sauvegarder(); // Sauvegarde le brouillon.
							dessinerTout(); // Redessine tout avec les nouveaux écouteurs SVG.
						} // Fin test mouvement.
					} // Fin surUpSommet.

					window.addEventListener("pointermove", surMoveSommet); // Écoute move.
					window.addEventListener("pointerup", surUpSommet); // Écoute up.
				}); // Fin pointerdown sommet.

				c.addEventListener("dblclick", function (e) { // Double-clic sur un sommet : le supprimer (3 minimum).
					if (!modeEdition || mode !== "deplacer") return; // Actif uniquement en mode Modification + déplacer.
					e.stopPropagation(); // Bloque la propagation.
					const reg = trouverRegion(c.dataset.regionId); // Région propriétaire.
					const idx = parseInt(c.dataset.sommetIdx, 10); // Indice du sommet.
					if (!reg || isNaN(idx) || reg.points.length <= 3) return; // Garde au moins 3 sommets.
					enregistrerAnnulation(copier(etat), reg.estContour ? "modification du contour du monde" : "modification de région"); // Enregistre pour ↩ Annuler.
					reg.points.splice(idx, 1); // Retire le sommet.
					if (!reg.estContour) recalculerRegionsLieux(); // Recalcule les lieux dedans.
					sauvegarder(); // Sauvegarde le brouillon.
					dessinerTout(); // Redessine tout.
				}); // Fin dblclick sommet.
			}); // Fin boucle sommets.

			// Double-clic sur un bord d'une région sélectionnée : ajouter un sommet à cet endroit.
			svg.querySelectorAll(".hc-region-bord").forEach(function (b) { // Parcourt les bords interactifs.
				b.addEventListener("pointerdown", function (e) { if (modeEdition) e.stopPropagation(); }); // Évite de démarrer un pan caméra en modification.
				b.addEventListener("dblclick", function (e) { // Ajoute un sommet au double-clic sur le bord.
					if (!modeEdition || mode !== "deplacer") return; // Actif uniquement en mode Modification + déplacer.
					e.stopPropagation(); // Bloque la propagation.
					const reg = trouverRegion(b.dataset.regionId); // Région propriétaire.
					const idx = parseInt(b.dataset.bordIdx, 10); // Indice du bord.
					if (!reg || isNaN(idx)) return; // Sécurité.
					const rect = tableau.getBoundingClientRect(); // Rectangle du plateau.
					const px = arrondir1((((e.clientX - rect.left) - camX) / (MONDE_L * camZoom)) * 100); // X en % (sans borne fixe).
					const py = arrondir1((((e.clientY - rect.top) - camY) / (MONDE_H * camZoom)) * 100); // Y en % (sans borne fixe).
					enregistrerAnnulation(copier(etat), reg.estContour ? "modification du contour du monde" : "modification de région"); // Enregistre pour ↩ Annuler.
					reg.points.splice(idx + 1, 0, { x: px, y: py }); // Insère le nouveau sommet sur le bord.
					if (!reg.estContour) recalculerRegionsLieux(); // Recalcule les lieux dedans.
					sauvegarder(); // Sauvegarde le brouillon.
					dessinerTout(); // Redessine tout.
				}); // Fin dblclick bord.
			}); // Fin boucle bords.

			// Glisser toute une région sélectionnée pour la déplacer avec ses enfants (uniquement en mode Modification).
			svg.querySelectorAll(".hc-region-corps").forEach(function (corps) { // Parcourt le corps des régions sélectionnées.
				corps.addEventListener("pointerdown", function (e) { // Début du déplacement de toute la région.
					if (!modeEdition || mode !== "deplacer") return; // Actif uniquement en mode Modification + déplacer.
					e.stopPropagation(); // Empêche le pan de la caméra.
					const reg = trouverRegion(corps.dataset.regionId); // Région déplacée.
					if (!reg || reg.estContour || !Array.isArray(reg.points) || reg.points.length < 3) return; // Interdit de déplacer le contour du monde en entier.
					const startX = e.clientX; // Souris départ X.
					const startY = e.clientY; // Souris départ Y.
					const origPoints = copier(reg.points); // Copie des sommets d'origine de la région.
					const etatAvant = copier(etat); // Instantané avant déplacement pour ↩ Annuler.
					const enfants = collecterEnfantsRegion(etat, reg, origPoints); // Repère lieux et sous-régions entraînés.
					const lieuxEnfants = enfants.lieuxEnfants; // Lieux à déplacer avec la région ou le lac.
					const sousRegionsEnfantes = enfants.sousRegionsEnfantes; // Sous-régions contenues à déplacer.
					const contourMonde = Array.isArray(etat.contour) && etat.contour.length >= 3 ? etat.contour : null; // Contour du monde à ne pas dépasser.
					const pointsSurveilles = []; // Points qui étaient dans le contour du monde au départ et doivent y rester.
					if (contourMonde) { // Collecte uniquement si le contour du monde est défini.
						origPoints.forEach(function (p) { // Sommets de la région déplacée.
							if (pointDansPolygone(p.x, p.y, contourMonde)) pointsSurveilles.push({ x: p.x, y: p.y }); // Ajoute si dedans au départ.
						}); // Fin sommets région.
						lieuxEnfants.forEach(function (le) { // Lieux enfants déplacés.
							if (pointDansPolygone(le.origX, le.origY, contourMonde)) pointsSurveilles.push({ x: le.origX, y: le.origY }); // Ajoute si dedans au départ.
						}); // Fin lieux enfants.
						sousRegionsEnfantes.forEach(function (sr) { // Sommets des sous-régions déplacées.
							sr.origPoints.forEach(function (p) { // Chaque sommet de sous-région.
								if (pointDansPolygone(p.x, p.y, contourMonde)) pointsSurveilles.push({ x: p.x, y: p.y }); // Ajoute si dedans au départ.
							}); // Fin boucle sommets sous-région.
						}); // Fin sous-régions.
					} // Fin collecte points surveillés.
					let aBouge = false; // Indique si la région a bougé.
					let dernierDx = 0; // Dernier décalage horizontal valide (%).
					let dernierDy = 0; // Dernier décalage vertical valide (%).

					function deplacementDansContour(dxPct, dyPct) { // Vérifie qu'aucun point surveillé ne sort du contour du monde.
						if (!contourMonde || pointsSurveilles.length === 0) return true; // Aucune contrainte si pas de point dedans au départ.
						return pointsSurveilles.every(function (pt) { // Chaque point doit rester dans le polygone du monde.
							return pointDansPolygone(arrondir1(pt.x + dxPct), arrondir1(pt.y + dyPct), contourMonde); // Teste la position décalée.
						}); // Fin test points.
					} // Fin deplacementDansContour.

					function bornerDeplacement(dxPct, dyPct) { // Borne le décalage pour rester dans le contour du monde (avec glissement le long du bord).
						if (deplacementDansContour(dxPct, dyPct)) return { dx: dxPct, dy: dyPct }; // Décalage complet valide.
						if (dxPct !== dernierDx && deplacementDansContour(dxPct, dernierDy)) return { dx: dxPct, dy: dernierDy }; // Glissement horizontal le long du bord.
						if (dyPct !== dernierDy && deplacementDansContour(dernierDx, dyPct)) return { dx: dernierDx, dy: dyPct }; // Glissement vertical le long du bord.
						let bas = 0; // Borne inférieure valide (dernier décalage).
						let haut = 1; // Borne supérieure (cible demandée).
						for (let step = 0; step < 10; step++) { // Recherche dichotomique du plus grand pas valide.
							const mil = (bas + haut) / 2; // Milieu de l'intervalle.
							const tx = dernierDx + (dxPct - dernierDx) * mil; // X interpolé.
							const ty = dernierDy + (dyPct - dernierDy) * mil; // Y interpolé.
							if (deplacementDansContour(tx, ty)) bas = mil; // Valide : on approche de la cible.
							else haut = mil; // Hors contour : on réduit le pas.
						} // Fin dichotomie.
						return { dx: dernierDx + (dxPct - dernierDx) * bas, dy: dernierDy + (dyPct - dernierDy) * bas }; // Retourne le décalage borné.
					} // Fin bornerDeplacement.

					function nettoyerGlissementCorps() { // Retire les écouteurs et libère le glissement actif.
						window.removeEventListener("pointermove", surMoveCorps); // Nettoie move.
						window.removeEventListener("pointerup", surUpCorps); // Nettoie up.
						glissementEnCours = null; // Libère le glissement actif.
					} // Fin nettoyerGlissementCorps.

					glissementEnCours = { // Permet à Échap d'annuler le déplacement de la région et de ses enfants.
						annuler: function () { // Restaure la position d'origine de la région et de tous ses enfants.
							nettoyerGlissementCorps(); // Coupe les écouteurs.
							reg.points = origPoints; // Restaure les sommets d'origine de la région.
							lieuxEnfants.forEach(function (le) { // Restaure chaque lieu enfant.
								le.lieu.x = le.origX; // Restaure X.
								le.lieu.y = le.origY; // Restaure Y.
							}); // Fin restauration lieux.
							sousRegionsEnfantes.forEach(function (sr) { // Restaure chaque sous-région enfant.
								sr.region.points = sr.origPoints; // Restaure ses sommets.
							}); // Fin restauration sous-régions.
							dessinerTout(); // Redessine.
						} // Fin annuler.
					}; // Fin glissementEnCours.

					function surMoveCorps(ev) { // Pendant le déplacement de toute la région.
						const dx = ev.clientX - startX; // Écart X pixels.
						const dy = ev.clientY - startY; // Écart Y pixels.
						if (!aBouge && Math.hypot(dx, dy) < 4) return; // Seuil anti-tremblement.
						aBouge = true; // Confirme le mouvement.
						const dxBrut = (dx / (MONDE_L * camZoom)) * 100; // Décalage X demandé en %.
						const dyBrut = (dy / (MONDE_H * camZoom)) * 100; // Décalage Y demandé en %.
						const borne = bornerDeplacement(dxBrut, dyBrut); // Maintient la région et ses enfants dans le contour du monde.
						dernierDx = borne.dx; // Mémorise le dernier décalage X valide.
						dernierDy = borne.dy; // Mémorise le dernier décalage Y valide.
						appliquerDeplacementRegion(reg, origPoints, lieuxEnfants, sousRegionsEnfantes, borne.dx, borne.dy); // Décale région et enfants ensemble.
						synchroniserEtendueSvg(); // Agrandit la grille et les SVG si la région s'éloigne.
						svg.innerHTML = contenuSvgPlateau(idsRegion); // Met à jour la carte en direct.
						actualiserSvgApercu(); // Met à jour l'aperçu parchemin en direct.
					} // Fin surMoveCorps.

					function surUpCorps() { // Fin du déplacement de la région.
						nettoyerGlissementCorps(); // Nettoie les écouteurs.
						if (aBouge && (dernierDx !== 0 || dernierDy !== 0)) { // Si la région a réellement été déplacée.
							enregistrerAnnulation(etatAvant, "déplacement de région"); // Enregistre tout le déplacement groupé pour un seul ↩ Annuler.
							recalculerRegionsLieux(); // Met à jour l'appartenance des lieux aux régions.
							sauvegarder(); // Sauvegarde le brouillon.
							dessinerTout(); // Redessine tout.
						} else if (aBouge) { // Si bloqué au bord sans aucun décalage effectif.
							dessinerTout(); // Redessine proprement.
						} // Fin test mouvement.
					} // Fin surUpCorps.

					window.addEventListener("pointermove", surMoveCorps); // Écoute move.
					window.addEventListener("pointerup", surUpCorps); // Écoute up.
				}); // Fin pointerdown corps.
			}); // Fin boucle corps.

			// Sélection d'une région en cliquant sur sa frontière (uniquement en mode Modification).
			svg.querySelectorAll(".hc-region-zone").forEach(function (z) { // Parcourt les bordures de régions.
				z.addEventListener("pointerdown", function (e) { // Au clic sur une bordure.
					if (!modeEdition || mode !== "deplacer") return; // Actif uniquement en mode Modification + déplacer.
					e.stopPropagation(); // Empêche le pan de la caméra.
					selectionRegion = z.dataset.regionId; // Sélectionne cette région.
					selection = ""; // Désélectionne le lieu.
					selectionTrait = ""; // Désélectionne le trait.
					confirmRegionId = ""; // Réinitialise la confirmation.
					if (pleinEcran) { // En plein écran, ouvre le panneau droit sur la région.
						panneauDroitOuvert = true; // Ouvre le panneau droit.
						synchroniserClassesPleinEcran(); // Applique la classe CSS.
					} // Fin test plein écran.
					dessinerTout(); // Redessine plateau et fiche.
				}); // Fin pointerdown bordure.
			}); // Fin boucle bordures.

			// Clic et déplacement des routes/rivières directement sur le SVG (uniquement en mode Modification).
			svg.querySelectorAll(".hc-trait-g").forEach(function (g) { // Parcourt chaque groupe de trait.
				g.addEventListener("pointerdown", function (e) { // Au clic sur un trait.
					if (!modeEdition || mode !== "deplacer") return; // Actif uniquement en mode Modification + déplacer.
					e.stopPropagation(); // Empêche le pan de la caméra.
					const tid = g.dataset.traitId; // Id du trait touché.
					const trait = trouverTrait(etat, tid); // Objet trait.
					if (!trait) return; // Sécurité.

					const startX = e.clientX; // Position souris départ X.
					const startY = e.clientY; // Position souris départ Y.
					const origPoints = trait.mode === "libre" ? copier(trait.points) : null; // Copie des points si libre.
					const etatAvant = copier(etat); // Instantané avant déplacement pour ↩ Annuler.
					let aBouge = false; // Indique si le trait libre a été déplacé.

					function nettoyerGlissementTrait() { // Retire les écouteurs et libère le glissement actif.
						window.removeEventListener("pointermove", surMove); // Nettoie l'écouteur move.
						window.removeEventListener("pointerup", surUp); // Nettoie l'écouteur up.
						glissementEnCours = null; // Libère le glissement actif.
					} // Fin nettoyerGlissementTrait.

					if (trait.mode === "libre") { // Permet à Échap d'annuler le déplacement d'une route libre.
						glissementEnCours = { // Objet d'annulation.
							annuler: function () { // Restaure les points d'origine.
								nettoyerGlissementTrait(); // Coupe les écouteurs.
								trait.points = origPoints; // Restaure les points.
								dessinerTout(); // Redessine.
							} // Fin annuler.
						}; // Fin glissementEnCours.
					} // Fin test libre.

					function surMove(ev) { // Pendant le glisser d'un trait libre.
						if (trait.mode !== "libre" || trait.genre === "riviere") return; // Une rivière ne se déplace jamais en entier : elle se change par ses points.
						const dx = ev.clientX - startX; // Écart X en pixels.
						const dy = ev.clientY - startY; // Écart Y en pixels.
						if (!aBouge && Math.hypot(dx, dy) < 5) return; // Seuil anti-tremblement.
						aBouge = true; // Confirme le déplacement.
						const dxPct = (dx / (MONDE_L * camZoom)) * 100; // Décalage X en %.
						const dyPct = (dy / (MONDE_H * camZoom)) * 100; // Décalage Y en %.
						trait.points = origPoints.map(function (p) { // Décale chaque point sans borne fixe.
							return [arrondir1(p[0] + dxPct), arrondir1(p[1] + dyPct)]; // Nouvelle position libre.
						}); // Fin map points.
						renouvelerIdTraitSiBase(trait); // Renouvelle l'id si c'était un trait de base.
						synchroniserEtendueSvg(); // Agrandit la grille et les SVG si le trait s'éloigne.
						svg.innerHTML = contenuSvgPlateau(idsRegion); // Met à jour le tracé en direct.
						actualiserSvgApercu(); // Met à jour l'aperçu parchemin en direct.
					} // Fin surMove trait.

					function surUp() { // Fin d'appui sur le trait.
						nettoyerGlissementTrait(); // Nettoie les écouteurs.
						selectionTrait = trait.id; // Sélectionne ce trait dans la fiche.
						selection = ""; // Désélectionne le lieu.
						selectionRegion = ""; // Désélectionne la région.
						confirmTraitId = ""; // Réinitialise la confirmation.
						if (aBouge) { // Si le trait a été déplacé.
							enregistrerAnnulation(etatAvant, "déplacement de tracé"); // Enregistre pour ↩ Annuler.
							sauvegarder(); // Sauvegarde le déplacement.
						} // Fin test déplacement.
						if (pleinEcran) { // En plein écran, ouvre le panneau droit sur le trait cliqué.
							panneauDroitOuvert = true; // Ouvre le panneau droit.
							synchroniserClassesPleinEcran(); // Met à jour les classes CSS.
						} // Fin test plein écran.
						dessinerTout(); // Redessine plateau, fiche et pied.
					} // Fin surUp trait.

					window.addEventListener("pointermove", surMove); // Écoute le déplacement.
					window.addEventListener("pointerup", surUp); // Écoute le relâchement.
				}); // Fin pointerdown trait.
			}); // Fin boucle traits SVG.

			// Points de passage de la route choisie : glisser, double-clic pour ajouter ou enlever.
			function finirChangementRoute(trait, etatAvant, libelle) { // Enregistre un changement de courbe en un seul cran annulable.
				renouvelerIdTraitSiBase(trait); // Renouvelle l'id si la route vient du JSON de base.
				selectionTrait = trait.id; // Garde la route choisie.
				enregistrerAnnulation(etatAvant, libelle); // Enregistre pour ↩ Annuler.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerTout(); // Redessine tout.
			} // Fin finirChangementRoute.
			function pointSousSouris(ev) { // Place de la souris sur la carte, en %.
				const rect = tableau.getBoundingClientRect(); // Place du plateau à l'écran.
				return [arrondir1((((ev.clientX - rect.left) - camX) / (MONDE_L * camZoom)) * 100), arrondir1((((ev.clientY - rect.top) - camY) / (MONDE_H * camZoom)) * 100)]; // X et Y en %.
			} // Fin pointSousSouris.
			function glisserPointTrait(e, trait, preparer, libelle) { // Glisse un point ; preparer() crée ou choisit ce point au premier mouvement et rend son numéro.
				e.stopPropagation(); // Empêche de glisser la carte ou le tracé.
				const etatAvant = copier(etat); // Instantané pour ↩ Annuler.
				const sauve = { mode: trait.mode, de: trait.de, vers: trait.vers, points: copier(trait.points || []) }; // Tracé de départ, pour Échap.
				let idx = -1; // Numéro du point, connu au premier mouvement.
				function nettoyer() { // Retire les écouteurs.
					window.removeEventListener("pointermove", bouger); // Coupe le déplacement.
					window.removeEventListener("pointerup", lacher); // Coupe le relâchement.
					glissementEnCours = null; // Libère le glissement actif.
				} // Fin nettoyer.
				glissementEnCours = { annuler: function () { nettoyer(); Object.assign(trait, sauve); dessinerTout(); } }; // Échap remet le tracé de départ.
				function bouger(ev) { // Pendant le glissement.
					if (idx < 0 && Math.hypot(ev.clientX - e.clientX, ev.clientY - e.clientY) < 3) return; // Seuil anti-tremblement.
					if (idx < 0) idx = preparer(); // Premier vrai mouvement.
					let pt = pointSousSouris(ev); // Le point suit la souris.
					if (trait.genre === "riviere" && trait.mode === "libre" && (idx === 0 || idx === trait.points.length - 1)) { // Bout d'une rivière.
						const aimant = chercherAimantRiviere(pt, etat.traits.filter(function (x) { return x !== trait; })); // Autre rivière toute proche.
						if (aimant) pt = [aimant.point[0], aimant.point[1]]; // Se raccorde exactement.
					} // Fin raccord.
					trait.points[idx] = pt; // Nouvelle place.
					synchroniserEtendueSvg(); // Agrandit la carte si le point s'éloigne.
					svg.innerHTML = contenuSvgPlateau(idsRegion); // Montre la courbe en direct.
					actualiserSvgApercu(); // Met à jour le parchemin en direct.
				} // Fin bouger.
				function lacher() { // Fin du glissement.
					nettoyer(); // Retire les écouteurs.
					if (idx >= 0) finirChangementRoute(trait, etatAvant, libelle); // Enregistre le changement.
				} // Fin lacher.
				window.addEventListener("pointermove", bouger); // Écoute le déplacement.
				window.addEventListener("pointerup", lacher); // Écoute le relâchement.
			} // Fin glisserPointTrait.
			function traitModifiable(el) { return modeEdition && mode === "deplacer" ? trouverTrait(etat, el.dataset.traitId) : null; } // Tracé de la poignée, seulement en Modification.
			svg.querySelectorAll(".hc-route-milieu").forEach(function (c) { // Points pâles : glisser crée un vrai point.
				c.addEventListener("pointerdown", function (e) { // Début du geste.
					const trait = traitModifiable(c), place = Number(c.dataset.place); // Tracé et place du nouveau point.
					if (trait) glisserPointTrait(e, trait, function () { if (!trait.points) trait.points = []; trait.points.splice(place, 0, [0, 0]); return place; }, "point ajouté"); // Ajoute puis déplace.
				}); // Fin pointerdown milieu.
			}); // Fin boucle milieux.
			svg.querySelectorAll(".hc-riviere-allonger").forEach(function (g) { // « + » aux bouts d'une rivière.
				g.addEventListener("pointerdown", function (e) { // Début du geste.
					const trait = traitModifiable(g); // Rivière choisie.
					if (trait) glisserPointTrait(e, trait, function () { // Allonge la rivière.
						let auDebut = g.dataset.bout === "debut"; // Bout tiré.
						const a = trouverLieu(etat, trait.de), b = trouverLieu(etat, trait.vers); // Lieux reliés éventuels.
						if (trait.mode === "cases" && a && b) { // Une rivière entre deux lieux devient libre pour dépasser ces lieux.
							trait.points = [[a.x, a.y]].concat(trait.points || [], [[b.x, b.y]]); // Garde exactement sa forme.
							const sourceB = ["source", "montagne"].indexOf(devinerTypeLieu(b)) !== -1 && ["source", "montagne"].indexOf(devinerTypeLieu(a)) === -1; // La source était à l'arrivée.
							if (sourceB) { trait.points.reverse(); auDebut = !auDebut; } // Une rivière libre part toujours de sa source.
							trait.mode = "libre"; trait.de = ""; trait.vers = ""; // Plus attachée aux lieux.
						} // Fin détachement.
						if (auDebut) trait.points.unshift([0, 0]); else trait.points.push([0, 0]); // Nouveau bout.
						return auDebut ? 0 : trait.points.length - 1; // Numéro du nouveau bout.
					}, "rivière allongée"); // Fin glissement.
				}); // Fin pointerdown « + ».
			}); // Fin boucle « + ».
			svg.querySelectorAll(".hc-route-point").forEach(function (c) { // Parcourt chaque point de passage.
				const idx = parseInt(c.dataset.pointIdx, 10); // Numéro du point.
				c.addEventListener("pointerdown", function (e) { // Début du glissement d'un point.
					const trait = traitModifiable(c); // Tracé du point.
					if (trait && trait.points[idx]) glisserPointTrait(e, trait, function () { return idx; }, "point déplacé"); // Déplace ce point.
				}); // Fin pointerdown point.
				c.addEventListener("dblclick", function (e) { // Double-clic sur un point : l'enlever.
					const trait = trouverTrait(etat, c.dataset.traitId); // Route du point.
					if (!modeEdition || mode !== "deplacer" || !trait || (trait.mode === "libre" && trait.points.length <= 2)) return; // Un tracé libre garde 2 points.
					e.stopPropagation(); // Bloque la propagation.
					const etatAvant = copier(etat); // Instantané pour ↩ Annuler.
					trait.points.splice(idx, 1); // Enlève le point.
					finirChangementRoute(trait, etatAvant, "point enlevé"); // Enregistre le changement.
				}); // Fin dblclick point.
			}); // Fin boucle points de route.
			svg.querySelectorAll(".hc-route-ajout").forEach(function (z) { // Zone de la route choisie.
				z.addEventListener("pointerdown", function (e) { // Appui sur la route déjà choisie.
					const trait = trouverTrait(etat, z.dataset.traitId); // Route concernée.
					if (modeEdition && mode === "deplacer" && trait && (trait.mode !== "libre" || trait.genre === "riviere")) e.stopPropagation(); // Laisse glisser une route libre entière, jamais une rivière.
				}); // Fin pointerdown zone.
				z.addEventListener("dblclick", function (e) { // Double-clic : ajouter un point à cet endroit.
					const trait = trouverTrait(etat, z.dataset.traitId); // Route concernée.
					if (!modeEdition || mode !== "deplacer" || !trait) return; // Seulement en Modification.
					e.stopPropagation(); // Bloque la propagation.
					const rect = tableau.getBoundingClientRect(); // Place du plateau à l'écran.
					const px = arrondir1((((e.clientX - rect.left) - camX) / (MONDE_L * camZoom)) * 100); // X en %.
					const py = arrondir1((((e.clientY - rect.top) - camY) / (MONDE_H * camZoom)) * 100); // Y en %.
					const a = trouverLieu(etat, trait.de), b = trouverLieu(etat, trait.vers); // Les deux lieux reliés.
					const relie = trait.mode === "cases" && a && b; // Vrai pour une route entre deux lieux.
					const suite = relie ? [[a.x, a.y]].concat(trait.points || [], [[b.x, b.y]]) : trait.points; // Toute la route, bouts compris.
					let place = 1, mini = Infinity; // Meilleur morceau de route trouvé.
					for (let i = 1; i < suite.length; i += 1) { // Cherche le morceau le plus proche du clic.
						const ux = suite[i][0] - suite[i - 1][0], uy = suite[i][1] - suite[i - 1][1]; // Direction du morceau.
						const k = Math.max(0, Math.min(1, ((px - suite[i - 1][0]) * ux + (py - suite[i - 1][1]) * uy) / ((ux * ux + uy * uy) || 1))); // Projection sur le morceau.
						const dist = Math.hypot(px - suite[i - 1][0] - k * ux, py - suite[i - 1][1] - k * uy); // Écart au morceau.
						if (dist < mini) { mini = dist; place = i; } // Garde le plus proche.
					} // Fin recherche.
					const etatAvant = copier(etat); // Instantané pour ↩ Annuler.
					if (!Array.isArray(trait.points)) trait.points = []; // Garantit la liste.
					trait.points.splice(relie ? place - 1 : place, 0, [px, py]); // Ajoute le point au bon endroit.
					finirChangementRoute(trait, etatAvant, "point ajouté"); // Enregistre le changement.
				}); // Fin dblclick zone.
			}); // Fin boucle zones de route.

			// Poignée d'élargissement continu au milieu de la rivière sélectionnée (uniquement en mode Modification).
			svg.querySelectorAll(".hc-riviere-poignee").forEach(function (poignee) { // Parcourt la poignée affichée.
				poignee.addEventListener("pointerdown", function (e) { // Au clic sur la poignée.
					if (!modeEdition) return; // Rien ne se modifie en mode Aperçu.
					e.stopPropagation(); // Empêche le pan ou le glissement du trait.
					const tid = poignee.dataset.traitId; // Id de la rivière.
					const trait = trouverTrait(etat, tid); // Objet rivière.
					if (!trait || trait.genre !== "riviere") return; // Sécurité.
					const repere = milieuEtNormaleTrait(trait, etat); // Milieu et normale de référence.
					if (!repere) return; // Sécurité si tracé invalide.

					const etatAvant = copier(etat); // Instantané avant élargissement pour ↩ Annuler.
					const largeurOrig = trait.largeur; // Largeur initiale avant glissement.

					function nettoyerPoignee() { // Retire les écouteurs et libère le glissement actif.
						window.removeEventListener("pointermove", surMovePoignee); // Coupe l'écouteur move.
						window.removeEventListener("pointerup", surUpPoignee); // Coupe l'écouteur up.
						glissementEnCours = null; // Libère le glissement.
					} // Fin nettoyerPoignee.

					glissementEnCours = { // Permet à Échap d'annuler le réglage en cours.
						annuler: function () { // Restaure la largeur d'origine.
							nettoyerPoignee(); // Coupe les écouteurs.
							trait.largeur = largeurOrig; // Rétablit la largeur initiale.
							dessinerTout(); // Redessine.
						} // Fin annuler.
					}; // Fin glissementEnCours.

					function surMovePoignee(ev) { // Pendant le tirage de la poignée.
						const rect = tableau.getBoundingClientRect(); // Rectangle du plateau à l'écran.
						const wx = ((ev.clientX - rect.left) - camX) / camZoom; // Position X souris en pixels monde.
						const wy = ((ev.clientY - rect.top) - camY) / camZoom; // Position Y souris en pixels monde.
						const demi = Math.max(0, (wx - repere.mx) * repere.nx + (wy - repere.my) * repere.ny - ECART_POIGNEE_LARGEUR * calculerContreEchelle(camZoom)); // Distance au centre, sans l'écart de la poignée.
						trait.largeur = normaliserLargeurRiviere(demi * 2); // Largeur continue bornée entre min et max.
						svg.innerHTML = contenuSvgPlateau(idsRegion); // Aperçu en direct sur l'éditeur.
						actualiserSvgApercu(); // Aperçu en direct sur la carte parchemin.
					} // Fin surMovePoignee.

					function surUpPoignee() { // Relâchement de la poignée.
						nettoyerPoignee(); // Nettoie les écouteurs.
						if (trait.largeur !== largeurOrig) { // Si la largeur a changé.
							renouvelerIdTraitSiBase(trait); // Renouvelle l'id si issu du JSON de base.
							selectionTrait = trait.id; // Conserve la sélection sur la rivière.
							enregistrerAnnulation(etatAvant, "élargissement de rivière"); // Un cran annulable pour ↩ Annuler.
							sauvegarder(); // Enregistre dans le brouillon.
						} // Fin test changement.
						dessinerTout(); // Redessine plateau, fiche et pied.
					} // Fin surUpPoignee.

					window.addEventListener("pointermove", surMovePoignee); // Écoute le glissement.
					window.addEventListener("pointerup", surUpPoignee); // Écoute le relâchement.
				}); // Fin pointerdown poignée.
			}); // Fin boucle poignées rivière.

			// Déplacement de la caméra à la souris, tracé de région ou dessin libre sur le plateau.
			tableau.addEventListener("pointerdown", function (e) { // Appui sur le fond du plateau.
				if (tableau.focus) tableau.focus({ preventScroll: true }); // Donne le focus clavier sans scroller.
				if (modeEdition && mode === "region") { // Mode tracé de région (uniquement en Modification).
					const rect = tableau.getBoundingClientRect(); // Rectangle du plateau à l'écran.
					const px = arrondir1((((e.clientX - rect.left) - camX) / (MONDE_L * camZoom)) * 100); // X en % (sans borne fixe).
					const py = arrondir1((((e.clientY - rect.top) - camY) / (MONDE_H * camZoom)) * 100); // Y en % (sans borne fixe).
					if (traceRegionEnCours.length >= 3) { // Teste si on clique sur le 1er coin pour fermer.
						const p0 = traceRegionEnCours[0]; // Premier sommet posé.
						const dxPx = ((px - p0.x) / 100) * MONDE_L * camZoom; // Écart horizontal en pixels écran.
						const dyPx = ((py - p0.y) / 100) * MONDE_H * camZoom; // Écart vertical en pixels écran.
						if (Math.hypot(dxPx, dyPx) <= 18) { // Proche du 1er point : ferme la frontière.
							terminerTraceRegion(); // Crée la région et passe en édition.
							return; // Sort.
						} // Fin test fermeture.
					} // Fin test >= 3 points.
					traceRegionEnCours.push({ x: px, y: py }); // Ajoute le nouveau coin.
					dessinerOutils(); // Met à jour le compteur et le bouton Fermer.
					dessinerPlateau(); // Redessine le polygone en cours.
					if (pleinEcran && menuOuvert) dessinerMenuPleinEcran(); // Met à jour le menu plein écran.
					return; // Sort sans démarrer de pan.
				} // Fin mode région.
				if (modeEdition && mode === "region_rect") { // Mode Rectangle rapide (uniquement en Modification).
					const rect = tableau.getBoundingClientRect(); // Rectangle du plateau à l'écran.
					const sx = arrondir1((((e.clientX - rect.left) - camX) / (MONDE_L * camZoom)) * 100); // Coin départ X (%) libre.
					const sy = arrondir1((((e.clientY - rect.top) - camY) / (MONDE_H * camZoom)) * 100); // Coin départ Y (%) libre.
					let cx = sx, cy = sy; // Coin opposé courant.
					const cadreSvg = document.createElementNS("http://www.w3.org/2000/svg", "rect"); // Rectangle temporaire d'aperçu.
					cadreSvg.setAttribute("fill", "#ffd27a"); // Teinte dorée légère.
					cadreSvg.setAttribute("fill-opacity", "0.18"); // Transparence du cadre.
					cadreSvg.setAttribute("stroke", "#ffd27a"); // Bordure dorée.
					cadreSvg.setAttribute("stroke-width", "3"); // Épaisseur du cadre.
					cadreSvg.setAttribute("stroke-dasharray", "8 6"); // Pointillés.
					svg.appendChild(cadreSvg); // Ajoute au calque SVG.

					function surMoveRect(ev) { // Pendant le glisser du rectangle.
						cx = arrondir1((((ev.clientX - rect.left) - camX) / (MONDE_L * camZoom)) * 100); // X courant (%) libre.
						cy = arrondir1((((ev.clientY - rect.top) - camY) / (MONDE_H * camZoom)) * 100); // Y courant (%) libre.
						const x1 = Math.min(sx, cx), y1 = Math.min(sy, cy); // Coin haut-gauche (%).
						const w = Math.abs(cx - sx), h = Math.abs(cy - sy); // Dimensions (%).
						cadreSvg.setAttribute("x", ((x1 / 100) * MONDE_L).toFixed(1)); // X pixels.
						cadreSvg.setAttribute("y", ((y1 / 100) * MONDE_H).toFixed(1)); // Y pixels.
						cadreSvg.setAttribute("width", ((w / 100) * MONDE_L).toFixed(1)); // Largeur pixels.
						cadreSvg.setAttribute("height", ((h / 100) * MONDE_H).toFixed(1)); // Hauteur pixels.
					} // Fin surMoveRect.

					function surUpRect() { // Fin du glisser du rectangle.
						window.removeEventListener("pointermove", surMoveRect); // Nettoie move.
						window.removeEventListener("pointerup", surUpRect); // Nettoie up.
						cadreSvg.remove(); // Retire l'aperçu temporaire.
						const x1 = Math.min(sx, cx), x2 = Math.max(sx, cx); // Bornes X.
						const y1 = Math.min(sy, cy), y2 = Math.max(sy, cy); // Bornes Y.
						if ((x2 - x1) >= 2 && (y2 - y1) >= 2) { // Crée la région si le rectangle est assez grand.
							finaliserNouvelleRegion([ // 4 sommets du rectangle.
								{ x: x1, y: y1 }, { x: x2, y: y1 }, { x: x2, y: y2 }, { x: x1, y: y2 }
							]); // Crée la région et ouvre son nom.
						} // Fin test taille minimale.
					} // Fin surUpRect.

					window.addEventListener("pointermove", surMoveRect); // Écoute move.
					window.addEventListener("pointerup", surUpRect); // Écoute up.
					return; // Sort sans démarrer de pan.
				} // Fin mode rectangle rapide.
				if (modeEdition && (mode === "route_libre" || mode === "riviere_libre")) { // Mode dessin à main levée (uniquement en Modification).
					const rect = tableau.getBoundingClientRect(); // Rectangle du plateau à l'écran.
					const genre = mode === "riviere_libre" ? "riviere" : "route"; // Genre choisi.
					const x0 = arrondir1((((e.clientX - rect.left) - camX) / (MONDE_L * camZoom)) * 100); // X initial libre.
					const y0 = arrondir1((((e.clientY - rect.top) - camY) / (MONDE_H * camZoom)) * 100); // Y initial libre.
					const aimantDebut = genre === "riviere" ? chercherAimantRiviere([x0, y0], etat.traits) : null; // Cherche une rivière proche au départ.
					const pts = [aimantDebut ? [aimantDebut.point[0], aimantDebut.point[1]] : [x0, y0]]; // Premier point (aimanté si rivière proche).
					const couleur = genre === "riviere" ? "#60a5fa" : "#dab867"; // Couleur du tracé.
					const poly = document.createElementNS("http://www.w3.org/2000/svg", "polyline"); // Polyligne SVG temporaire.
					poly.setAttribute("fill", "none"); // Pas de remplissage.
					poly.setAttribute("stroke", couleur); // Couleur du trait.
					poly.setAttribute("stroke-width", "6"); // Épaisseur du trait.
					if (genre === "route") poly.setAttribute("stroke-dasharray", "12 8"); // Tirets si route.
					svg.appendChild(poly); // Ajoute au calque SVG.

					const creerCercleAimant = function () { // Fabrique un petit cercle repère SVG d'aimantation.
						const c = document.createElementNS("http://www.w3.org/2000/svg", "circle"); // Élément cercle SVG.
						c.setAttribute("class", "hc-aimant-cercle"); // Classe CSS du repère d'aimantation.
						c.setAttribute("r", "7"); // Rayon visible du cercle repère.
						c.style.display = "none"; // Masqué tant qu'aucune cible n'est accrochée.
						svg.appendChild(c); // Ajoute au calque SVG.
						return c; // Renvoie le cercle créé.
					}; // Fin creerCercleAimant.
					const placerCercleAimant = function (cercle, pt) { // Positionne ou masque un cercle d'aimantation.
						if (!pt) { // Si aucune cible active.
							cercle.style.display = "none"; // Cache le cercle.
							return; // Sort.
						} // Fin test absence.
						cercle.setAttribute("cx", String((pt[0] / 100) * MONDE_L)); // Position X en pixels monde.
						cercle.setAttribute("cy", String((pt[1] / 100) * MONDE_H)); // Position Y en pixels monde.
						cercle.style.display = ""; // Affiche le cercle.
					}; // Fin placerCercleAimant.
					const cercleAimantDebut = genre === "riviere" ? creerCercleAimant() : null; // Repère d'accroche au départ.
					const cercleAimantFin = genre === "riviere" ? creerCercleAimant() : null; // Repère d'accroche en cours de tracé.
					if (cercleAimantDebut && aimantDebut) placerCercleAimant(cercleAimantDebut, aimantDebut.point); // Affiche si le départ est aimanté.
					let dernierAimantFin = null; // Mémorise la dernière cible d'aimantation de fin.

					function surMoveLibre(ev) { // Pendant le tracé libre.
						const nx = arrondir1((((ev.clientX - rect.left) - camX) / (MONDE_L * camZoom)) * 100); // X courant libre.
						const ny = arrondir1((((ev.clientY - rect.top) - camY) / (MONDE_H * camZoom)) * 100); // Y courant libre.
						const dernier = pts[pts.length - 1]; // Dernier point enregistré.
						if (Math.hypot(nx - dernier[0], ny - dernier[1]) >= 1) { // Ajoute si suffisamment éloigné.
							pts.push([nx, ny]); // Ajoute le point.
						} // Fin test distance.
						dernierAimantFin = genre === "riviere" ? chercherAimantRiviere([nx, ny], etat.traits) : null; // Teste l'aimantation en fin de tracé.
						if (cercleAimantFin) placerCercleAimant(cercleAimantFin, dernierAimantFin ? dernierAimantFin.point : null); // Met à jour le cercle repère.
						const ptsApercu = dernierAimantFin ? pts.concat([[dernierAimantFin.point[0], dernierAimantFin.point[1]]]) : pts; // Aperçu avec accroche finale.
						poly.setAttribute("points", ptsApercu.map(function (p) { return ((p[0] / 100) * MONDE_L) + "," + ((p[1] / 100) * MONDE_H); }).join(" ")); // Met à jour le SVG.
					} // Fin surMoveLibre.

					function surUpLibre() { // Fin du tracé libre.
						window.removeEventListener("pointermove", surMoveLibre); // Nettoie move.
						window.removeEventListener("pointerup", surUpLibre); // Nettoie up.
						if (cercleAimantDebut) cercleAimantDebut.remove(); // Retire le repère de départ.
						if (cercleAimantFin) cercleAimantFin.remove(); // Retire le repère de fin.
						if (dernierAimantFin && pts.length >= 1) { // Si la fin est aimantée sur une rivière existante.
							const ptCible = dernierAimantFin.point; // Point exact de la rivière cible.
							const precedent = pts[pts.length - 1]; // Dernier point brut enregistré.
							if (pts.length === 1 || precedent[0] !== ptCible[0] || precedent[1] !== ptCible[1]) { // Évite un doublon inutile.
								if (pts.length >= 2) pts[pts.length - 1] = [ptCible[0], ptCible[1]]; // Remplace le dernier point par le point aimanté.
								else pts.push([ptCible[0], ptCible[1]]); // Ajoute le point si un seul point existait.
							} // Fin test doublon.
						} // Fin accroche finale.
						const pointsValides = pts.length >= 2 && pts.some(function (p) { return p[0] !== pts[0][0] || p[1] !== pts[0][1]; }); // Vérifie au moins 2 points distincts.
						if (pointsValides) { // Enregistre si le tracé est valide.
							enregistrerAnnulation(copier(etat), mode === "riviere_libre" ? "tracé de rivière" : "tracé de route"); // Sauvegarde l'état avant union/ajout pour un seul ↩ Annuler.
							const res = unirOuAjouterTraitLibre(etat.traits, genre, simplifierPoints(pts, 9), { // Ajoute ou fusionne si rivière reliée.
								creerId: function () { return nouvelId("trait"); }, // Crée un id de trait.
								surModificationTrait: renouvelerIdTraitSiBase // Renouvelle l'id si un trait de base a été fusionné.
							}); // Fin unirOuAjouterTraitLibre.
							selectionTrait = res.trait.id; // Sélectionne le trait résultant (fusionné ou nouveau).
							selection = ""; // Désélectionne le lieu.
							sauvegarder(); // Sauvegarde le brouillon.
							dessinerTout(); // Redessine tout.
						} else { // Sinon annule le tracé trop court.
							poly.remove(); // Retire l'élément temporaire.
						} // Fin test points.
					} // Fin surUpLibre.

					window.addEventListener("pointermove", surMoveLibre); // Écoute move.
					window.addEventListener("pointerup", surUpLibre); // Écoute up.
					return; // Sort du gestionnaire.
				} // Fin mode dessin libre.

				// Sinon : déplacement (pan) de la caméra à la souris.
				const startX = e.clientX; // Position souris départ X.
				const startY = e.clientY; // Position souris départ Y.
				const origCamX = camX; // Caméra départ X.
				const origCamY = camY; // Caméra départ Y.
				tableau.classList.add("hc-pan-actif"); // Change le curseur en grabbing.

				function surMovePan(ev) { // Pendant le glisser caméra.
					const b = bornerCamera(origCamX + (ev.clientX - startX), origCamY + (ev.clientY - startY)); // Calcule et borne.
					camX = b.x; // Met à jour camX.
					camY = b.y; // Met à jour camY.
					appliquerCamera(); // Déplace le monde.
				} // Fin surMovePan.

				function surUpPan() { // Fin du glisser caméra.
					tableau.classList.remove("hc-pan-actif"); // Rétablit le curseur.
					window.removeEventListener("pointermove", surMovePan); // Nettoie move.
					window.removeEventListener("pointerup", surUpPan); // Nettoie up.
				} // Fin surUpPan.

				window.addEventListener("pointermove", surMovePan); // Écoute move.
				window.addEventListener("pointerup", surUpPan); // Écoute up.
			}); // Fin pointerdown plateau.
		} // Fin dessinerPlateau.

		function dessinerCollisions() { // Affiche un avertissement quand deux lieux se touchent dans la vue active.
			if (pleinEcran && !modeEdition) { zCollision.innerHTML = ""; return; } // Masque l'alerte d'édition en mode Aperçu.
			const dansReg = lieuxDeRegion(regionActive); // Lieux visibles.
			const cols = detecterCollisions(dansReg); // Paires en collision.
			if (!cols.paires.length) { // Aucune collision.
				zCollision.innerHTML = ""; // Masque l'alerte.
				return; // Sort.
			} // Fin test vide.
			const liste = cols.paires.slice(0, 4).map(function (p) { // Limite à 4 paires affichées.
				return echapper(p[0].nom) + " ↔ " + echapper(p[1].nom); // Noms qui se touchent.
			}).join(" · "); // Séparateur.
			const reste = cols.paires.length > 4 ? " (+" + (cols.paires.length - 4) + ")" : ""; // Suite éventuelle.
			zCollision.innerHTML = '<div class="hc-alerte-collision" role="status">⚠️ Lieux qui se touchent : ' + liste + reste + '</div>'; // Bandeau d'alerte.
		} // Fin dessinerCollisions.

		function signatureCacheRelief(lieuxParchemin, traitsParchemin, regionsAffichees) { // Construit une empreinte légère de la géométrie pour mettre le relief en cache.
			const pContour = (etat.contour || []).map(function (p) { return p.x + "," + p.y; }).join(";"); // Empreinte de la côte.
			const pLieux = lieuxParchemin.map(function (l) { return l.id + ":" + l.x + "," + l.y + "," + (l.type || "") + "," + l.nom + "," + (l.surnom || ""); }).join("|"); // Empreinte des lieux.
			const pTraits = traitsParchemin.map(function (t) { return t.id + ":" + t.genre + "," + t.mode + "," + t.de + "," + t.vers + "," + (t.importance || "") + "," + (t.largeur || "") + "," + (t.points ? t.points.length : 0); }).join("|"); // Empreinte des routes et rivières.
			const pRegs = regionsAffichees.map(function (r) { return r.id + ":" + r.nom + ":" + r.type + ":" + (r.points || []).map(function (p) { return p.x + "," + p.y; }).join(","); }).join("|"); // Empreinte des régions.
			return regionActive + "#" + pContour + "#" + pLieux + "#" + pTraits + "#" + pRegs; // Clé complète de cache.
		} // Fin signatureCacheRelief.

		function contenuSvgParchemin() { // Génère le dessin SVG naturel du parchemin dessiné à la main.
			const enModif = Boolean(pleinEcran && modeEdition); // Indique si la carte est en mode Modification.
			const dansReg = lieuxDeRegion(regionActive); // Lieux de la vue active (complète ou région).
			const idsRegion = {}; // Index des lieux de la vue.
			dansReg.forEach(function (l) { idsRegion[l.id] = true; }); // Remplit l'index.
			const cols = detecterCollisions(dansReg); // Détecte les lieux qui se touchent (utile en Modification).
			const ce = calculerContreEchelle(camZoom); // Contre-échelle courante pour garder noms et icônes lisibles.
			const facRoute = facteurLargeurRoute(camZoom); // Contre-échelle de largeur des routes.
			const opRegion = opaciteNomRegion(camZoom, 0.68); // Opacité douce du titre de région avec fondu à l'approche.

			const lieuxParchemin = dansReg.filter(function (l) { // Lieux éligibles sur le parchemin (visibilité joueur + catégorie cochée).
				return lieuEstAffiche(l) && estTypeVisibleModeJeu(etat, devinerTypeLieu(l)); // Filtre mode jeu.
			}); // Fin filtre lieux parchemin.
			const lieuxVisiblesDetail = lieuxParchemin.filter(function (l) { // Lieux ayant atteint leur seuil de zoom GTA.
				return lieuEstVisibleDetail(l, camZoom); // Seuil atteint.
			}); // Fin lieux détaillés.
			const idsIconesVisibles = {}; // Index des lieux dont l'icône est effectivement dessinée à ce zoom.
			lieuxVisiblesDetail.forEach(function (l) { idsIconesVisibles[l.id] = true; }); // Sert à ne jamais rogner autour d'une icône absente.

			const traitsParchemin = traitsVisiblesDansRegion(idsRegion); // Traits non reliés à un lieu caché au joueur (opaciteRoute gère les étapes et culs-de-sac).

			const aContour = Array.isArray(etat.contour) && etat.contour.length >= 3; // Indique si le contour du continent est défini.
			const contourLisse = aContour ? lisserContourPolygone(etat.contour, { amplitude: 9, pasSub: 42, cle: "cote" }) : null; // Côte lissée et légèrement irrégulière.
			const idClipMer = idClipBase + "-mer"; // Identifiant du masque de la mer extérieure.
			const idClipTerre = idClipBase + "-terre"; // Identifiant du masque des terres émergées.

			let defsSvg = ""; // Définitions des masques mer/terre pour clipper proprement vagues et embouchures.
			let merSvg = ""; // Dessin de la mer, des 3 lignes de vagues côtières et du rivage.
			if (contourLisse && contourLisse.d) { // Si le littoral lissé est disponible.
				const et = calculerEtendueMonde(); // Étendue actuelle du monde.
				const margeMer = MARGE_MER_SVG + 1000; // Immense cadre marin dépassant tout écran à tous les zooms et positions.
				const mx1 = et.minX - margeMer, mx2 = et.maxX + margeMer, my1 = et.minY - margeMer, my2 = et.maxY + margeMer; // Coins très éloignés de la mer.
				const dMer = "M " + mx1 + "," + my1 + " H " + mx2 + " V " + my2 + " H " + mx1 + " Z " + contourLisse.d; // Extérieur marin percé par le continent lissé.
				defsSvg = '<defs>' + // Masques vectoriels mer et terre.
					'<clipPath id="' + idClipMer + '"><path d="' + dMer + '" clip-rule="evenodd"/></clipPath>' + // Garde uniquement le côté mer.
					'<clipPath id="' + idClipTerre + '"><path d="' + contourLisse.d + '"/></clipPath>' + // Garde uniquement l'intérieur du continent.
					'</defs>'; // Fin defs.
				const vaguesCoteSvg = construireVaguesCote(contourLisse); // Trois fines lignes de vagues parallèles au rivage.
				merSvg = '<g class="hc-apercu-contour">' + // Groupe mer, vagues côtières et rivage.
					'<path d="' + dMer + '" fill="#789bb0" fill-opacity="0.34" fill-rule="evenodd"/>' + // Teinte marine douce couvrant tout l'écran.
					'<g clip-path="url(#' + idClipMer + ')">' + vaguesCoteSvg + '</g>' + // Filets de vagues strictement côté mer.
					'<g clip-path="url(#' + idClipTerre + ')"><path d="' + contourLisse.d + '" fill="none" stroke="' + PALETTE.parcheminCentre + '" stroke-width="9" stroke-linejoin="round" opacity="0.55"/></g>' + // Halo clair intérieur le long de la plage.
					'<path d="' + contourLisse.d + '" fill="none" stroke="' + PALETTE.encre + '" stroke-width="2.1" stroke-linejoin="round" opacity="0.82"/>' + // Trait de côte fin à l'encre.
					'</g>'; // Fin groupe côte.
			} // Fin dessin côte et mer.

			const taches = [[180, 140, 24], [540, 90, 18], [980, 210, 28], [1210, 680, 22], [310, 740, 26], [790, 810, 19]].map(function (t) { // Taches légères fixes du vieux papier.
				return '<circle cx="' + t[0] + '" cy="' + t[1] + '" r="' + t[2] + '" fill="' + PALETTE.parcheminBord + '" opacity="0.13"/>'; // Tache douce.
			}).join(""); // Assemble les taches.

			const regionsAffichees = trierRegionsAffichage(regionsVisibles()); // Régions de terre dessous, lacs/mers intérieurs dessus.
			const bordsRivieres = []; // Première passe : bords plus foncés de toutes les rivières (fusionne les confluences).
			const eauxRivieres = []; // Seconde passe : eau bleue de toutes les rivières par-dessus les bords.
			const polyRivieres = []; // Échantillons des rivières pour éviter de poser des noms dessus.
			const routesPreparees = []; // Tracés courbes des routes et leurs opacités.
			const polyRoutesVisibles = []; // Échantillons des routes actuellement visibles pour le placement des noms.

			traitsParchemin.forEach(function (t) { // Prépare d'abord toutes les rivières et toutes les routes.
				if (t.genre === "riviere") { // Rivière courbe fine à la source et plus large vers l'embouchure.
					const trRiv = tracerCourbeRiviere(t, etat, { // Trace et prolonge l'embouchure seule jusqu'à la mer si proche.
						pourParchemin: true, // Épaisseur parchemin.
						contourEchantillon: contourLisse ? contourLisse.echantillon : null // Côte lissée de référence.
					}); // Fin tracé rivière.
					if (trRiv.dBord) bordsRivieres.push('<path d="' + trRiv.dBord + '" fill="#355873"/>'); // Berge foncée dessous.
					if (trRiv.dEau) eauxRivieres.push('<path d="' + trRiv.dEau + '" fill="' + PALETTE.riviere + '"/>'); // Eau bleue dessus.
					if (trRiv.echantillon.points.length) { // Conserve l'axe échantillonné pour écarter les noms.
						polyRivieres.push({ points: trRiv.echantillon.points, demiLarg: (trRiv.epaisRef || 8) * 0.55 }); // Obstacle rivière.
					} // Fin obstacle rivière.
				} else { // Route courbe façon chemin de terre du jeu.
					const opRte = opaciteRoute(t, camZoom, { etat: etat, modeEdition: enModif, pourParchemin: true }); // Opacité selon importance et étapes.
					const trRte = tracerCourbeRoute(t, etat, { rognerIcones: true, zoom: camZoom, idsIconesAffichees: idsIconesVisibles, pasPx: 4 }); // Sans rognage sur les étapes non affichées.
					if (!trRte.d) return; // Ignore si les deux icônes se touchent déjà.
					const imp = infoImportanceRoute(t.importance); // Largeurs et style selon l'importance.
					routesPreparees.push({ trait: t, d: trRte.d, imp: imp, op: opRte }); // Garde pour assemblage SVG.
					if (opRte > 0.05 && trRte.echantillon.points.length) { // Les noms évitent toutes les routes visibles à ce palier.
						polyRoutesVisibles.push({ points: trRte.echantillon.points, demiLarg: imp.bord * 0.5 * facRoute }); // Obstacle route visible.
					} // Fin obstacle route.
				} // Fin distinction rivière / route.
			}); // Fin préparation des traits.

			const resultatNoms = placerNomsLieuxParchemin(lieuxVisiblesDetail, camZoom, polyRivieres, polyRoutesVisibles, aContour ? etat.contour : null); // Placement sans collision des noms.

			const regionsFondsSvg = []; // Polygones lissés des régions et lacs.
			const boitesTitres = resultatNoms.boitesObstacles.slice(); // Lieux et titres déjà posés, à éviter.
			const loin = camZoom < ZOOM_SEUIL_NIVEAU_3; // Vue éloignée : les régions se distinguent mieux.
			const epaisFrontiere = Math.max(1.15, 1.2 / Math.max(camZoom, 0.15)); // Frontière visible même dézoomée.
			const regionsTitresSvg = []; // Titres des régions placés à l'écart des rivières et des lieux.
			regionsAffichees.forEach(function (r) { // Prépare chaque région affichée.
				if (!Array.isArray(r.points) || r.points.length < 3) return; // Ignore les polygones incomplets.
				const estEau = estRegionEau(r); // Distingue lac/mer intérieure d'une région de terre.
				const regLisse = lisserContourPolygone(r.points, { // Contour lissé et légèrement irrégulier à l'affichage seul.
					amplitude: estEau ? 7 : 5.5, // Ondulation douce et fixe.
					pasSub: estEau ? 40 : 54, // Subdivision régulière.
					cle: "reg:" + r.id // Graine stable par région.
				}); // Fin lissage région.
				const polySvg = estEau
					? '<path d="' + regLisse.d + '" fill="' + echapper(r.couleur || PALETTE.riviere) + '" fill-opacity="0.72" stroke="#355873" stroke-width="1.6" stroke-linejoin="round"/>' + svgVaguesEau(r.points, "#d8ecfa", "0.46") // Lac aux berges douces.
					: '<path d="' + regLisse.d + '" fill="' + echapper(r.couleur) + '" fill-opacity="' + (loin ? "0.17" : "0.07") + '" stroke="' + PALETTE.encre + '" stroke-width="' + epaisFrontiere.toFixed(2) + '" stroke-dasharray="' + (epaisFrontiere * 2.8).toFixed(1) + ' ' + (epaisFrontiere * 4.6).toFixed(1) + '" stroke-linecap="round" stroke-linejoin="round" opacity="0.38"/>'; // Frontière discrète en pointillé fin.
				regionsFondsSvg.push('<g class="hc-apercu-region' + (estEau ? ' hc-apercu-eau' : '') + '">' + polySvg + '</g>'); // Ajoute le fond/frontière.
				const posTitre = placerNomRegionParchemin(r, camZoom, polyRivieres, polyRoutesVisibles, boitesTitres); // Place le titre loin de la rivière et des lieux.
				boitesTitres.push(posTitre.boiteMonde); // Le titre suivant évitera celui-ci.
				const cxf = posTitre.cx.toFixed(1), cyf = posTitre.cy.toFixed(1), reduitTitre = posTitre.reduit || 1; // Coordonnées retenues du titre.
				regionsTitresSvg.push( // Ajoute le titre calligraphique de la région.
					'<g class="hc-region-label-g" data-cx="' + cxf + '" data-cy="' + cyf + '" data-reduit="' + reduitTitre + '" data-op-base="0.68" transform="translate(' + cxf + ',' + cyf + ') scale(' + (ce * reduitTitre) + ')" opacity="' + opRegion + '">' + // Groupe contre-échellé.
					'<text class="hc-apercu-region-label" x="0" y="0" fill="' + PALETTE.encre + '" stroke="' + PALETTE.parcheminCentre + '" stroke-width="3.5" stroke-opacity="0.75" paint-order="stroke" font-family="Georgia, \'Times New Roman\', serif" font-size="19" font-weight="700" letter-spacing="3.5" text-anchor="middle">' + echapper(r.nom.toUpperCase()) + '</text>' + // Titre de région élégant.
					'</g>' // Fin groupe titre région.
				); // Fin push titre région.
			}); // Fin boucle régions.

			const cleRelief = signatureCacheRelief(lieuxParchemin, traitsParchemin, regionsAffichees); // Empreinte géométrique courante.
			if (cleRelief !== cacheReliefCle) { // Recalcule le relief une seule fois si la carte a été modifiée.
				cacheReliefCle = cleRelief; // Mémorise la nouvelle clé.
				cacheReliefSvg = genererReliefDiscretParchemin(etat, lieuxParchemin, traitsParchemin, regionsAffichees, contourLisse); // Génère et met en cache le relief à l'encre.
			} // Fin mise à jour du cache relief.
			const opRel = opaciteRelief(camZoom); // Opacité actuelle du relief (fondu dès zoom 0,6).
			const styleRel = opRel <= 0.001 ? ' style="display:none"' : ''; // Masque totalement sous 0,6.
			const reliefSvg = '<g class="hc-apercu-relief" opacity="' + opRel + '"' + styleRel + ' pointer-events="none">' + cacheReliefSvg + '</g>'; // Calque de relief en cache.

			const attrClipTerre = (contourLisse && contourLisse.d) ? ' clip-path="url(#' + idClipTerre + ')"' : ''; // Coupe net les embouchures au ras de la côte.
			const rivieresSvg = (bordsRivieres.length || eauxRivieres.length)
				? '<g class="hc-apercu-rivieres"' + attrClipTerre + ' pointer-events="none"><g opacity="0.88">' + bordsRivieres.join("") + '</g><g opacity="0.96">' + eauxRivieres.join("") + '</g></g>' // Double-pass sans couture aux confluences.
				: ''; // Aucune rivière à dessiner.

			const bordsRoutesSvg = []; // Première passe : bords d'encre de toutes les routes dessous.
			const coeursRoutesSvg = []; // Seconde passe : intérieurs clairs dessus pour des jonctions continues sans barre aux étapes.
			routesPreparees.forEach(function (rInfo) { // Assemble chaque route avec double trait chemin de terre contre-échellé.
				const t = rInfo.trait; // Objet route.
				const imp = rInfo.imp; // Importance de la route.
				const estSentier = imp.id === "sentier"; // Sentier en petits tirets irréguliers.
				const tiretsScaled = estSentier ? miseAEchelleTirets(TIRETS_SENTIER, facRoute) : ""; // Tirets adaptés au zoom.
				const attrTirets = estSentier ? (' data-tirets-base="' + TIRETS_SENTIER + '" stroke-dasharray="' + tiretsScaled + '"') : ''; // Attributs de tirets du sentier.
				const styleDisp = rInfo.op <= 0.001 ? ' style="display:none"' : ''; // Cachée quand son opacité est nulle.
				const idEsc = echapper(t.id); // Identifiant protégé pour le pilotage d'opacité en direct.
				bordsRoutesSvg.push('<path class="hc-apercu-route" data-route-id="' + idEsc + '" d="' + rInfo.d + '" fill="none" stroke="' + PALETTE.encre + '" stroke-opacity="0.86" data-larg-base="' + imp.bord + '" stroke-width="' + (imp.bord * facRoute).toFixed(2) + '"' + attrTirets + ' stroke-linecap="round" stroke-linejoin="round" opacity="' + rInfo.op + '"' + styleDisp + ' pointer-events="none"/>'); // Bord brun foncé dessous.
				coeursRoutesSvg.push('<path class="hc-apercu-route" data-route-id="' + idEsc + '" d="' + rInfo.d + '" fill="none" stroke="#a48156" data-larg-base="' + imp.coeur + '" stroke-width="' + (imp.coeur * facRoute).toFixed(2) + '"' + attrTirets + ' stroke-linecap="round" stroke-linejoin="round" opacity="' + rInfo.op + '"' + styleDisp + ' pointer-events="none"/>'); // Coeur terre clair dessus.
			}); // Fin boucle routes.
			const routesSvg = (bordsRoutesSvg.length || coeursRoutesSvg.length)
				? '<g class="hc-apercu-routes" pointer-events="none">' + bordsRoutesSvg.join("") + coeursRoutesSvg.join("") + '</g>' // Double-pass continu aux étapes.
				: ''; // Aucune route à dessiner.

			const lieuxSvg = lieuxParchemin.map(function (l) { // Dessine uniquement les lieux ayant atteint leur seuil de zoom en mode jeu.
				const visible = lieuEstVisibleDetail(l, camZoom); // Vrai si le zoom atteint le seuil de ce lieu.
				if (!visible && !enModif) return ""; // Mode jeu : un lieu sous son seuil n'est PAS dessiné du tout (plus de points rouges sans nom).
				const px = (l.x / 100) * MONDE_L; // Position X monde.
				const py = (l.y / 100) * MONDE_H; // Position Y monde.
				const type = devinerTypeLieu(l); // Type explicite ou déduit.
				const niv = niveauLieu(l); // Niveau d'affichage GTA (1 à 4).
				const infoT = tailleLieu(type); // Échelle automatique et rayon.
				const detaille = lieuEstDetaille(l); // Lieux déjà documentés dans l'histoire.
				const estSel = l.id === selection; // Lieu actuellement sélectionné.
				const estCol = enModif && Boolean(cols.ids[l.id]); // Anneau collision visible seulement en Modification.
				const estCacheJoueur = l.visible_joueur === false; // Lieu caché au joueur (visible seulement en Modification).
				const op = estCacheJoueur ? "0.48" : (detaille ? "1" : "0.78"); // Opacité douce sur le parchemin.
				const anneauCol = estCol ? '<circle cx="0" cy="0" r="' + (infoT.rayon + 4) + '" fill="none" stroke="#c93622" stroke-width="2" stroke-dasharray="5 3"/>' : ''; // Repère collision en Modification.
				const anneauSel = estSel ? '<circle cx="0" cy="0" r="' + (infoT.rayon + 3) + '" fill="none" stroke="' + PALETTE.toits + '" stroke-width="1.8" opacity="0.85"/>' : ''; // Anneau de sélection.

				if (!visible) { // En mode Modification uniquement : tout petit repère discret d'édition à l'encre pâle.
					const repereModif = '<circle cx="0" cy="0" r="3.5" fill="' + PALETTE.parcheminCentre + '" stroke="' + PALETTE.encre + '" stroke-width="1.3" opacity="0.45"/>'; // Petit repère discret.
					return '<g class="hc-apercu-lieu" data-id="' + echapper(l.id) + '" data-niveau="' + niv + '" transform="translate(' + px.toFixed(1) + ',' + py.toFixed(1) + ')">' + anneauCol + anneauSel + repereModif + '</g>'; // Groupe repère Modification.
				} // Fin cas sous seuil en Modification.

				const pl = resultatNoms.placements[l.id]; // Placement anti-collision calculé pour ce lieu.
				const echelleIcone = pl ? pl.echelleIcone : echelleLieu(l, (niv === 2 && infoT.echelle < 1.2) ? 1.2 : infoT.echelle); // Échelle de l'icône.
				const tailleTxt = pl ? pl.tailleTxt : (type === "capitale" ? 17 : (niv <= 2 ? 15 : 13)); // Taille de police du nom.
				const xTxt = pl ? pl.x : Math.round(dimensionsIconeLocale(dessinLieu(l)).droite * echelleIcone + 8); // Décalage tenant compte de la vraie largeur de l'icône.
				const yNom = pl ? pl.yNom : 4; // Ordonnée du nom.
				const ySur = pl ? pl.ySurnom : 18; // Ordonnée du surnom.
				const ancre = pl ? pl.anchor : "start"; // Alignement horizontal du texte.
				const corps = '<g transform="scale(' + echelleIcone + ')">' + svgIconeLieuParchemin(dessinLieu(l)) + '</g>'; // Icône dessinée du lieu.
				const coulNom = estSel ? PALETTE.toits : PALETTE.encre; // Rouge-tuile si sélectionné, sinon encre brune.
				const nomSvg = '<text x="' + xTxt + '" y="' + yNom + '" text-anchor="' + ancre + '" fill="' + coulNom + '" stroke="' + PALETTE.parcheminCentre + '" stroke-width="3.2" stroke-opacity="0.88" paint-order="stroke" font-size="' + tailleTxt + '" font-weight="700">' + echapper(l.nom) + '</text>'; // Nom bien détaché de l'icône.
				const surnomSvg = l.surnom ? '<text class="hc-apercu-surnom" x="' + xTxt + '" y="' + ySur + '" text-anchor="' + ancre + '" fill="' + PALETTE.encre + '" stroke="' + PALETTE.parcheminCentre + '" stroke-width="2.5" stroke-opacity="0.82" paint-order="stroke" font-size="10.5" font-style="italic" opacity="0.82">' + echapper(l.surnom) + '</text>' : ''; // Sous-titre aligné avec le nom.
				const contenuLieu = '<g class="hc-apercu-lieu-contenu" transform="scale(' + ce + ')">' + anneauCol + anneauSel + corps + nomSvg + surnomSvg + '</g>'; // Groupe contre-échellé.

				return '<g class="hc-apercu-lieu" data-id="' + echapper(l.id) + '" data-niveau="' + niv + '" transform="translate(' + px.toFixed(1) + ',' + py.toFixed(1) + ')" opacity="' + op + '">' + // Groupe lieu.
					contenuLieu + '</g>'; // Assemble le lieu.
			}).join(""); // Assemble tous les lieux visibles.

			return defsSvg + taches + regionsFondsSvg.join("") + reliefSvg + rivieresSvg + merSvg + routesSvg + regionsTitresSvg.join("") + svgDecors(ce) + lieuxSvg + svgTrajetHistoire(ce); // Ordre cartographique naturel des couches.
		} // Fin contenuSvgParchemin.

		function actualiserSvgApercu() { // Met à jour le SVG parchemin en direct sans recréer le conteneur zoom/pan.
			const svg = zApercu.querySelector(".hc-apercu-svg"); // SVG de l'aperçu.
			if (!svg) return; // Sort si pas encore monté.
			synchroniserEtendueSvg(); // Ajuste le viewBox et la taille du SVG à l'étendue courante.
			svg.innerHTML = contenuSvgParchemin(); // Met à jour le dessin.
			svg.querySelectorAll(".hc-apercu-lieu").forEach(function (g) { // Rend chaque lieu cliquable (et déplaçable en Modification).
				g.addEventListener("pointerdown", function (e) { // Début d'appui sur un lieu du parchemin.
					const id = g.dataset.id; // Id du lieu touché.
					if (!pleinEcran || !modeEdition) { // En Aperçu ou page normale : aucun glissement possible.
						const startX = e.clientX; // Souris départ X.
						const startY = e.clientY; // Souris départ Y.
						function surUpLieuApercu(ev) { // Fin d'appui en lecture seule.
							window.removeEventListener("pointerup", surUpLieuApercu); // Nettoie l'écouteur.
							if (Math.hypot(ev.clientX - startX, ev.clientY - startY) <= 6) { // Simple clic sans pan caméra.
								gererClicLieu(id); // Ouvre la fiche du lieu en lecture seule.
							} // Fin test clic.
						} // Fin surUpLieuApercu.
						window.addEventListener("pointerup", surUpLieuApercu); // Écoute le relâchement.
						return; // Laisse le fond parchemin gérer un éventuel pan de caméra.
					} // Fin garde lecture seule.
					e.stopPropagation(); // En mode Modification : empêche le pan de la caméra.
					const lieu = trouverLieu(etat, id); // Objet lieu.
					if (!lieu) return; // Sécurité.
					const startX = e.clientX; // Souris départ X.
					const startY = e.clientY; // Souris départ Y.
					const origX = lieu.x; // Coordonnée X d'origine (%).
					const origY = lieu.y; // Coordonnée Y d'origine (%).
					const enfantsLieu = collecterEnfantsLieu(etat, lieu.id); // Enfants (intérieurs/secrets) qui suivent ce parent.
					const etatAvant = copier(etat); // Instantané avant déplacement pour ↩ Annuler.
					let aBouge = false; // Indique si le glissement dépasse 6 px.

					function nettoyerGlissementParchemin() { // Retire les écouteurs et libère le glissement actif.
						window.removeEventListener("pointermove", surMoveParchemin); // Nettoie move.
						window.removeEventListener("pointerup", surUpParchemin); // Nettoie up.
						glissementEnCours = null; // Libère le glissement actif.
					} // Fin nettoyerGlissementParchemin.

					glissementEnCours = { // Permet à Échap d'annuler le déplacement sur le parchemin.
						annuler: function () { // Restaure la position d'origine.
							nettoyerGlissementParchemin(); // Coupe les écouteurs.
							lieu.x = origX; // Restaure X.
							lieu.y = origY; // Restaure Y.
							enfantsLieu.forEach(function (enf) { enf.lieu.x = enf.origX; enf.lieu.y = enf.origY; }); // Restaure les enfants.
							actualiserSvgApercu(); // Redessine le parchemin.
							dessinerPlateau(); // Redessine le plateau.
						} // Fin annuler.
					}; // Fin glissementEnCours.

					function surMoveParchemin(ev) { // Pendant le glisser sur parchemin.
						if (mode !== "deplacer") return; // Déplacement uniquement en mode déplacer.
						const dx = ev.clientX - startX; // Écart X en pixels.
						const dy = ev.clientY - startY; // Écart Y en pixels.
						if (!aBouge && Math.hypot(dx, dy) <= 6) return; // Seuil > 6 px contre le déplacement accidentel.
						aBouge = true; // Confirme le déplacement.
						const dxPct = (dx / (MONDE_L * camZoom)) * 100; // Décalage X en %.
						const dyPct = (dy / (MONDE_H * camZoom)) * 100; // Décalage Y en %.
						lieu.x = arrondir1(origX + dxPct); // Nouvelle position X.
						lieu.y = arrondir1(origY + dyPct); // Nouvelle position Y.
						enfantsLieu.forEach(function (enf) { // Déplace aussi les enfants rattachés au parent.
							enf.lieu.x = arrondir1(enf.origX + dxPct); // Nouvelle X de l'enfant.
							enf.lieu.y = arrondir1(enf.origY + dyPct); // Nouvelle Y de l'enfant.
						}); // Fin déplacement enfants.
						actualiserSvgApercu(); // Met à jour le parchemin en direct.
					} // Fin surMoveParchemin.

					function surUpParchemin() { // Fin d'appui sur le lieu en parchemin.
						nettoyerGlissementParchemin(); // Nettoie les écouteurs.
						if (aBouge) { // Si déplacé (> 6 px).
							enregistrerAnnulation(etatAvant, "déplacement de lieu"); // Enregistre pour ↩ Annuler.
							lieu.region = regionPourPoint(etat.regions, lieu.x, lieu.y); // Recalcule sa région.
							enfantsLieu.forEach(function (enf) { // Recalcule aussi la région des enfants.
								enf.lieu.region = regionPourPoint(etat.regions, enf.lieu.x, enf.lieu.y); // Région de l'enfant.
							}); // Fin recalcul régions enfants.
							sauvegarder(); // Sauvegarde le brouillon.
							dessinerTout(); // Redessine toute l'interface.
						} else { // Simple clic sans mouvement.
							gererClicLieu(id); // Ouvre sa fiche ou lie un trait selon le mode.
						} // Fin test mouvement.
					} // Fin surUpParchemin.

					window.addEventListener("pointermove", surMoveParchemin); // Écoute move.
					window.addEventListener("pointerup", surUpParchemin); // Écoute up.
				}); // Fin pointerdown lieu aperçu.
			}); // Fin boucle lieux aperçu.
		} // Fin actualiserSvgApercu.

		function dessinerApercu() { // Monte l'aperçu parchemin en direct sous l'éditeur.
			dernierZoomApercu = camZoom; // Synchronise le zoom de référence.
			const etendue = calculerEtendueMonde(); // Étendue dynamique du monde pour le SVG parchemin.
			const apX = etendue.minX - MARGE_MER_SVG; // Gauche étendue pour la mer.
			const apY = etendue.minY - MARGE_MER_SVG; // Haut étendu pour la mer.
			const apL = etendue.l + MARGE_MER_SVG * 2; // Largeur couvrant tout l'écran même en fort dézoom.
			const apH = etendue.h + MARGE_MER_SVG * 2; // Hauteur couvrant tout l'écran même en fort dézoom.
			const styleEtendue = 'left:' + apX + 'px;top:' + apY + 'px;width:' + apL + 'px;height:' + apH + 'px'; // Cadre SVG étendu sans coupure rectangulaire.
			zApercu.innerHTML = '<section class="hc-apercu-bloc">' + // Bloc aperçu parchemin.
				'<div class="hc-apercu-tete">' + // En-tête.
				'<strong>📜 Aperçu parchemin (comme dans le jeu)</strong>' + // Titre.
				'<div class="hc-pe-rangee">' + // Sous-conteneur info et bouton plein écran.
				'<span class="at-doux">Style B · Mise à jour en direct · Ctrl+molette / pincement pour zoomer</span>' + // Rappel hors plein écran.
				'<button type="button" class="at-btn hc-btn-plein-ecran-apercu" title="Afficher l\'aperçu parchemin en plein écran">⛶ Plein écran</button>' + // Bouton plein écran aperçu.
				'</div>' + // Fin sous-conteneur.
				'</div>' + // Fin en-tête.
				'<div class="hc-apercu-tableau" tabindex="0" aria-label="Aperçu parchemin de la carte">' + // Fenêtre caméra parchemin.
				'<div class="hc-apercu-monde" style="transform:translate(' + camX + 'px,' + camY + 'px) scale(' + camZoom + ')">' + // Monde parchemin déplacé et zoomé en 2D.
				'<svg class="hc-apercu-svg" style="' + styleEtendue + '" viewBox="' + apX + ' ' + apY + ' ' + apL + ' ' + apH + '"></svg>' + // Calque SVG parchemin étendu.
				'</div>' + // Fin monde.
				svgRoseDesVentsFixe() + // Rose des vents fixe à l'encre en bas à gauche du cadre parchemin.
				'<div class="hc-cam-info">' + // Contrôles zoom/centrer synchronisés.
				'<button type="button" class="hc-cam-btn hc-zoom-moins" title="Dézoomer">−</button>' +
				'<span class="hc-zoom-val">' + Math.round(camZoom * 100) + '%</span>' +
				'<button type="button" class="hc-cam-btn hc-zoom-plus" title="Zoomer">+</button>' +
				'<button type="button" class="hc-cam-btn hc-btn-centrer">Centrer</button>' +
				'</div>' + // Fin contrôles.
				'</div>' + // Fin tableau aperçu.
				'</section>'; // Fin bloc.

			const tableau = zApercu.querySelector(".hc-apercu-tableau"); // Fenêtre aperçu.
			const btnPeApercu = zApercu.querySelector(".hc-btn-plein-ecran-apercu"); // Bouton plein écran de l'aperçu.
			if (btnPeApercu) btnPeApercu.addEventListener("click", function () { entrerPleinEcran("apercu"); }); // Ouvre le plein écran en vue parchemin.
			attacherGestesZoomPan(tableau); // Ctrl+molette et pincement tactile.
			const bCentrer = tableau.querySelector(".hc-btn-centrer"); // Bouton centrer.
			if (bCentrer) {
				bCentrer.addEventListener("pointerdown", function (e) { e.stopPropagation(); });
				bCentrer.addEventListener("click", function (e) { e.stopPropagation(); centrerSurRegion(); });
			} // Fin bouton centrer.
			const bPlus = tableau.querySelector(".hc-zoom-plus"); // Bouton +.
			if (bPlus) {
				bPlus.addEventListener("pointerdown", function (e) { e.stopPropagation(); });
				bPlus.addEventListener("click", function (e) { e.stopPropagation(); zoomerSurPoint(camZoom * ZOOM_PAS, null, null, tableau); });
			} // Fin bouton +.
			const bMoins = tableau.querySelector(".hc-zoom-moins"); // Bouton −.
			if (bMoins) {
				bMoins.addEventListener("pointerdown", function (e) { e.stopPropagation(); });
				bMoins.addEventListener("click", function (e) { e.stopPropagation(); zoomerSurPoint(camZoom / ZOOM_PAS, null, null, tableau); });
			} // Fin bouton −.

			tableau.addEventListener("pointerdown", function (e) { // Pan à la souris sur l'aperçu parchemin.
				const startX = e.clientX; // Départ X.
				const startY = e.clientY; // Départ Y.
				const origCamX = camX; // Caméra X.
				const origCamY = camY; // Caméra Y.
				tableau.classList.add("hc-pan-actif"); // Curseur grabbing.
				function surMovePan(ev) { // Glisser.
					const b = bornerCamera(origCamX + (ev.clientX - startX), origCamY + (ev.clientY - startY), camZoom, tableau); // Borne.
					camX = b.x; // X.
					camY = b.y; // Y.
					appliquerCamera(); // Met à jour les deux vues.
				} // Fin move.
				function surUpPan() { // Fin glisser.
					tableau.classList.remove("hc-pan-actif"); // Curseur normal.
					window.removeEventListener("pointermove", surMovePan); // Nettoie.
					window.removeEventListener("pointerup", surUpPan); // Nettoie.
				} // Fin up.
				window.addEventListener("pointermove", surMovePan); // Écoute move.
				window.addEventListener("pointerup", surUpPan); // Écoute up.
			}); // Fin pointerdown aperçu.

			actualiserSvgApercu(); // Remplit le SVG parchemin.
		} // Fin dessinerApercu.

		function gererClicLieu(id) { // Traite un clic simple sur une case lieu selon le mode.
			if (modeEdition && (mode === "route_cases" || mode === "riviere_cases")) { // En mode liaison 2 lieux (uniquement en Modification).
				if (!departTrait) { // Premier lieu touché.
					departTrait = id; // Mémorise le départ.
					dessinerOutils(); // Met à jour l'aide.
					dessinerPlateau(); // Surligne le départ.
					return; // Attend le 2e lieu.
				} // Fin 1er lieu.
				if (departTrait !== id) { // Deuxième lieu différent.
					enregistrerAnnulation(copier(etat), mode === "riviere_cases" ? "tracé de rivière" : "tracé de route"); // Sauvegarde l'état avant création du trait pour ↩ Annuler.
					const tid = nouvelId("trait"); // Nouvel identifiant.
					const estNouvRiv = mode === "riviere_cases"; // Distingue nouvelle rivière et nouvelle route.
					const nouvTrait = { // Construit le trait entre les 2 lieux.
						id: tid, // Id unique.
						genre: estNouvRiv ? "riviere" : "route", // Route ou rivière.
						mode: "cases", // Mode 2 lieux.
						de: departTrait, // Lieu départ.
						vers: id, // Lieu arrivée.
						points: [], // Points de passage (vide par défaut).
						distance: null // Distance calculée par défaut.
					}; // Fin objet trait.
					if (estNouvRiv) nouvTrait.largeur = "fine"; // Largeur initiale par défaut d'une rivière.
					else nouvTrait.importance = "chemin"; // Importance initiale par défaut d'une route.
					etat.traits.push(nouvTrait); // Ajoute le trait normalisé.
					selectionTrait = tid; // Sélectionne le trait créé.
					selection = ""; // Désélectionne le lieu.
					selectionRegion = ""; // Désélectionne toute région.
					sauvegarder(); // Sauvegarde le brouillon.
				} // Fin test 2 lieux distincts.
				departTrait = ""; // Réinitialise le départ.
				dessinerTout(); // Redessine tout.
				return; // Termine.
			} // Fin mode liaison.
			selection = id; // Sélectionne le lieu cliqué.
			selectionTrait = ""; // Désélectionne tout trait.
			selectionRegion = ""; // Désélectionne toute région.
			confirmLieuId = ""; // Réinitialise la confirmation.
			if (pleinEcran) { // En plein écran, ouvre le panneau droit sur le lieu cliqué.
				panneauDroitOuvert = true; // Ouvre le panneau droit.
				synchroniserClassesPleinEcran(); // Applique la classe CSS.
			} // Fin test plein écran.
			dessinerPlateau(); // Met à jour la surbrillance.
			dessinerFiche(); // Affiche la fiche du lieu.
			actualiserSvgApercu(); // Met à jour la surbrillance sur l'aperçu.
			if (pleinEcran && menuOuvert) dessinerMenuPleinEcran(); // Met à jour les distances dans le menu.
		} // Fin gererClicLieu.

		function dessinerFicheTrait(t) { // Affiche la fiche d'édition d'une route ou rivière sélectionnée.
			const lib = t.genre === "riviere" ? "Rivière" : "Route"; // Nom du genre.
			const enConfirm = confirmTraitId === t.id; // État confirmation effacement.
			const optionsLieux = function (idChoisi) { // Génère les options de sélection de lieu.
				return etat.lieux.map(function (l) { // Parcourt tous les lieux.
					return '<option value="' + echapper(l.id) + '"' + (l.id === idChoisi ? ' selected' : '') + '>' + echapper(l.nom) + '</option>'; // Option HTML.
				}).join(""); // Assemble les options.
			}; // Fin helper options.

			const blocExtremites = t.mode === "cases" // Si relié à 2 lieux, permet de changer départ/arrivée.
				? '<div class="hc-champ"><label>Lieu de départ</label><select class="at-champ hc-t-de">' + optionsLieux(t.de) + '</select></div>' + // Sélecteur départ.
				  '<div class="hc-champ"><label>Lieu d\'arrivée</label><select class="at-champ hc-t-vers">' + optionsLieux(t.vers) + '</select></div>' // Sélecteur arrivée.
				: '<div class="at-doux">Tracé libre (' + t.points.length + ' points).' + (t.genre === "riviere" ? '' : ' Glisse-le sur la carte pour le déplacer.') + '</div>'; // Indication tracé libre.

			let blocDistance = ""; // Champ distance modifiable pour les routes reliant 2 lieux.
			if (t.genre === "route" && t.mode === "cases") { // Seulement pour les routes entre 2 lieux.
				const a = trouverLieu(etat, t.de); // Lieu de départ.
				const b = trouverLieu(etat, t.vers); // Lieu d'arrivée.
				const dAuto = distanceAuto(a, b); // Distance calculée d'après les positions.
				const valDist = (typeof t.distance === "number" && !isNaN(t.distance)) ? String(t.distance) : ""; // Valeur manuelle ou vide.
				blocDistance = '<div class="hc-champ"><label>Distance (jours de marche)</label>' + // Libellé champ distance.
					'<div class="hc-dist-ligne">' + // Ligne champ + bouton auto.
					'<input type="number" step="0.5" min="0" class="at-champ hc-t-distance" value="' + echapper(valDist) + '" placeholder="Auto : ' + dAuto + ' j">' + // Saisie manuelle.
					'<button type="button" class="at-btn hc-t-dist-auto">Auto (' + dAuto + ' j)</button>' + // Bouton réinitialiser en auto.
					'</div>' + // Fin ligne.
					'<span class="hc-coords">Échelle : ' + PCT_PAR_JOUR + ' % = 1 jour (sinon calculée).</span></div>'; // Rappel de l'échelle.
			} // Fin bloc distance.

			let blocImportance = ""; // Sélecteur d'importance affiché pour les routes ("grande", "chemin", "sentier").
			if (t.genre === "route") { // Choix d'importance de la route.
				const impActuelle = normaliserImportanceRoute(t.importance); // Importance active ("chemin" par défaut).
				const optsImp = IMPORTANCES_ROUTES.map(function (ir) { // Génère les 3 options d'importance.
					return '<option value="' + ir.id + '"' + (impActuelle === ir.id ? ' selected' : '') + '>' + echapper(ir.nom) + '</option>'; // Option HTML.
				}).join(""); // Assemble les options.
				blocImportance = '<div class="hc-champ"><label>Importance (visibilité au zoom)</label><select class="at-champ hc-t-importance">' + optsImp + '</select>' +
					'<span class="hc-coords">Courbe : glisse les ronds de la route (un rond pâle ajoute un point). Double-clic sur un rond plein : l\'enlever.</span></div>'; // Sélecteur importance.
			} // Fin bloc importance.

			let blocLargeur = ""; // Champ largeur affiché uniquement pour les rivières.
			if (t.genre === "riviere") { // Sélecteur fine / moyenne / large / fleuve + valeur continue.
				const largActuelle = normaliserLargeurRiviere(t.largeur); // Largeur courante (palier ou nombre).
				const optPerso = typeof largActuelle === "number" // Option dédiée si largeur continue tirée à la poignée.
					? '<option value="__perso__" selected>Continue (' + largActuelle + ' px)</option>' // Affiche la largeur en pixels.
					: ''; // Sinon un des 4 paliers est sélectionné.
				const optsLarg = optPerso + LARGEURS_RIVIERES.map(function (l) { // Génère les 4 options de largeur.
					return '<option value="' + l.id + '"' + (largActuelle === l.id ? ' selected' : '') + '>' + echapper(l.nom) + '</option>'; // Option largeur.
				}).join(""); // Assemble les options.
				blocLargeur = '<div class="hc-champ"><label>Largeur</label><select class="at-champ hc-t-largeur">' + optsLarg + '</select>' + // Champ Largeur.
					'<span class="hc-coords">Ou tire le losange à côté de la rivière.</span></div>' + // Aide largeur.
					'<div class="hc-champ"><label>Changer la forme</label><ul class="hc-aide-forme"><li>Rond plein : glisse-le pour déplacer ce point.</li><li>Rond pâle : glisse-le pour ajouter un point.</li><li>＋ bleu à chaque bout : glisse-le pour allonger.</li><li>Double-clic sur un rond plein : l\'enlever (au bout, la rivière raccourcit).</li></ul>' + // Aide des poignées.
					(t.mode === "libre" && t.points.length > 8 ? '<button type="button" class="at-btn hc-t-simplifier">Moins de points</button>' : '') + '</div>'; // Allège un tracé très détaillé.
			} // Fin bloc largeur.

			zFiche.innerHTML = '<div class="hc-fiche">' + // Conteneur fiche.
				'<div class="hc-fiche-tete"><div class="hc-fiche-tete-infos"><strong>' + lib + '</strong><span class="hc-coords">' + (t.mode === "cases" ? "2 lieux" : "Tracé libre") + '</span></div>' + // En-tête aligné.
				(pleinEcran ? '<button type="button" class="at-btn hc-pe-fermer-fiche" title="Fermer le panneau">✕</button>' : '') + '</div>' + // Bouton fermer en plein écran.
				'<div class="hc-champ"><label>Type de tracé</label><select class="at-champ hc-t-genre">' + // Sélecteur route/rivière.
				'<option value="route"' + (t.genre === "route" ? " selected" : "") + '>Route</option>' + // Option route.
				'<option value="riviere"' + (t.genre === "riviere" ? " selected" : "") + '>Rivière</option>' + // Option rivière.
				'</select></div>' + // Fin select genre.
				blocImportance + // Sélecteur d'importance pour les routes.
				blocLargeur + // Sélecteur de largeur pour les rivières.
				blocExtremites + // Extrémités ou info libre.
				blocDistance + // Champ distance éventuel.
				'<div class="hc-retrait">' + // Zone d'effacement 2 clics.
				(enConfirm // Boutons selon l'état de confirmation.
					? '<button type="button" class="at-btn at-btn-danger hc-t-conf-eff">Confirmer l\'effacement</button><button type="button" class="at-btn hc-t-ann-eff">Annuler</button>' // 2e clic.
					: '<button type="button" class="at-btn at-btn-danger hc-t-eff">Effacer ce tracé</button>') + // 1er clic.
				'</div></div>'; // Fin fiche.

			const selGenre = zFiche.querySelector(".hc-t-genre"); // Sélecteur de genre.
			if (selGenre) selGenre.addEventListener("change", function () { // Quand le genre change.
				enregistrerAnnulation(copier(etat), "modification de tracé"); // Sauvegarde pour ↩ Annuler.
				t.genre = this.value === "riviere" ? "riviere" : "route"; // Met à jour le genre.
				if (t.genre === "riviere") t.largeur = normaliserLargeurRiviere(t.largeur); // Initialise la largeur si rivière.
				else t.importance = normaliserImportanceRoute(t.importance); // Initialise l'importance si route.
				renouvelerIdTraitSiBase(t); // Renouvelle l'id si issu de base.
				selectionTrait = t.id; // Garde la sélection sur le nouvel id.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerTout(); // Redessine tout.
			}); // Fin change genre.

			const selImp = zFiche.querySelector(".hc-t-importance"); // Sélecteur d'importance de route.
			if (selImp) selImp.addEventListener("change", function () { // Quand l'importance de la route change.
				enregistrerAnnulation(copier(etat), "importance de route"); // Une seule opération annulable.
				t.importance = normaliserImportanceRoute(this.value); // Applique "grande", "chemin" ou "sentier".
				renouvelerIdTraitSiBase(t); // Renouvelle l'id si issu du JSON de base.
				selectionTrait = t.id; // Conserve la sélection sur la route.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerTout(); // Redessine plateau, parchemin, fiche et pied.
			}); // Fin change importance.

			const selLarg = zFiche.querySelector(".hc-t-largeur"); // Sélecteur de largeur de rivière.
			if (selLarg) selLarg.addEventListener("change", function () { // Quand la largeur change.
				if (this.value === "__perso__") return; // Ignore l'option informative continue.
				enregistrerAnnulation(copier(etat), "largeur de rivière"); // Une seule opération annulable.
				t.largeur = normaliserLargeurRiviere(this.value); // Applique la nouvelle largeur.
				renouvelerIdTraitSiBase(t); // Renouvelle l'id si issu de base.
				selectionTrait = t.id; // Garde la sélection sur le nouvel id.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerTout(); // Redessine tout.
			}); // Fin change largeur.

			const bSimple = zFiche.querySelector(".hc-t-simplifier"); // Bouton « Moins de points ».
			if (bSimple) bSimple.addEventListener("click", function () { // Enlève les points qui ne changent presque pas la forme.
				let moins = t.points; // Points restants.
				for (let ecart = 8; ecart <= 64 && moins.length >= t.points.length; ecart *= 2) moins = simplifierPoints(t.points, ecart); // Simplifie plus fort jusqu'à en enlever.
				if (moins.length >= t.points.length) return; // Rien à enlever.
				enregistrerAnnulation(copier(etat), "moins de points"); // Un cran annulable.
				t.points = moins; // Garde les points utiles.
				renouvelerIdTraitSiBase(t); // Renouvelle l'id si issu de base.
				selectionTrait = t.id; // Garde la sélection.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerTout(); // Redessine tout.
			}); // Fin « Moins de points ».

			const selDe = zFiche.querySelector(".hc-t-de"); // Sélecteur départ.
			if (selDe) selDe.addEventListener("change", function () { // Quand le départ change.
				if (this.value === t.vers) return; // Évite de relier un lieu à lui-même.
				enregistrerAnnulation(copier(etat), "modification de tracé"); // Sauvegarde avant changement de départ.
				t.de = this.value; // Met à jour le départ.
				renouvelerIdTraitSiBase(t); // Renouvelle l'id si issu de base.
				selectionTrait = t.id; // Garde la sélection.
				sauvegarder(); // Sauvegarde.
				dessinerTout(); // Redessine.
			}); // Fin change de.

			const selVers = zFiche.querySelector(".hc-t-vers"); // Sélecteur arrivée.
			if (selVers) selVers.addEventListener("change", function () { // Quand l'arrivée change.
				if (this.value === t.de) return; // Évite de relier un lieu à lui-même.
				enregistrerAnnulation(copier(etat), "modification de tracé"); // Sauvegarde avant changement d'arrivée.
				t.vers = this.value; // Met à jour l'arrivée.
				renouvelerIdTraitSiBase(t); // Renouvelle l'id si issu de base.
				selectionTrait = t.id; // Garde la sélection.
				sauvegarder(); // Sauvegarde.
				dessinerTout(); // Redessine.
			}); // Fin change vers.

			const inpDist = zFiche.querySelector(".hc-t-distance"); // Champ distance manuelle.
			if (inpDist) { // Si le champ distance existe.
				let distEnregistree = false; // Évite d'empiler un cran à chaque chiffre tapé.
				inpDist.addEventListener("blur", function () { distEnregistree = false; }); // Réinitialise à la sortie du champ.
				inpDist.addEventListener("input", function () { // À la saisie de la distance.
					const brut = this.value.trim(); // Texte saisi.
					let nouvelleDist = null; // Future valeur de distance.
					if (brut !== "") { // Lit le nombre saisi si non vide.
						const v = parseFloat(brut); // Convertit en nombre.
						if (isNaN(v) || v < 0) return; // Ignore une saisie invalide.
						nouvelleDist = arrondir1(v); // Arrondit à 1 décimale.
					} // Fin validation saisie.
					if (!distEnregistree) { // Enregistre un seul cran pour toute la saisie.
						enregistrerAnnulation(copier(etat), "distance de tracé"); // Sauvegarde avant modification.
						distEnregistree = true; // Marque la saisie comme déjà empilée.
					} // Fin enregistrement unique.
					t.distance = nouvelleDist; // Applique la distance calculée ou nulle.
				renouvelerIdTraitSiBase(t); // Renouvelle l'id si issu de base.
				selectionTrait = t.id; // Garde la sélection sur ce trait.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerPlateau(); // Met à jour l'étiquette sur la carte.
				dessinerListes(); // Met à jour les listes repliées.
				dessinerPied(); // Met à jour les changements en attente.
			}); // Fin input distance.
			} // Fin si champ distance présent.

			const btnDistAuto = zFiche.querySelector(".hc-t-dist-auto"); // Bouton réinitialiser distance auto.
			if (btnDistAuto) btnDistAuto.addEventListener("click", function () { // Au clic sur Auto.
				enregistrerAnnulation(copier(etat), "distance de tracé"); // Sauvegarde avant remise en mode auto.
				t.distance = null; // Repasse en calcul d'après la position.
				renouvelerIdTraitSiBase(t); // Renouvelle l'id si issu de base.
				selectionTrait = t.id; // Garde la sélection.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerTout(); // Redessine toute l'interface.
			}); // Fin clic Auto.

			const bEff = zFiche.querySelector(".hc-t-eff"); // Bouton 1er clic effacer.
			if (bEff) bEff.addEventListener("click", function () { confirmTraitId = t.id; dessinerFiche(); }); // Demande confirmation.
			const bAnn = zFiche.querySelector(".hc-t-ann-eff"); // Bouton annuler.
			if (bAnn) bAnn.addEventListener("click", function () { confirmTraitId = ""; dessinerFiche(); }); // Annule.
			const bConf = zFiche.querySelector(".hc-t-conf-eff"); // Bouton 2e clic confirmer.
			if (bConf) bConf.addEventListener("click", function () { // Efface le trait.
				enregistrerAnnulation(copier(etat), "suppression de tracé"); // Sauvegarde avant suppression du trait.
				etat.traits = etat.traits.filter(function (x) { return x.id !== t.id; }); // Retire le trait.
				confirmTraitId = ""; // Réinitialise.
				selectionTrait = ""; // Désélectionne.
				sauvegarder(); // Sauvegarde.
				dessinerTout(); // Redessine tout.
			}); // Fin confirmation effacement.
			brancherFermetureFiche(); // Branche le bouton ✕ si plein écran.
		} // Fin dessinerFicheTrait.

		function brancherFermetureFiche() { // Ferme le panneau droit en mode plein écran.
			const bFermer = zFiche.querySelector(".hc-pe-fermer-fiche"); // Bouton fermer du panneau droit.
			if (bFermer) bFermer.addEventListener("click", function () { // Au clic sur ✕.
				panneauDroitOuvert = false; // Ferme le panneau droit.
				if (!modeEdition || pleinEcranVue === "apercu") { // En Mode jeu / Aperçu, retire aussi l'anneau rouge de sélection.
					selection = ""; // Désélectionne le lieu fermé.
					actualiserSvgApercu(); // Rafraîchit le parchemin.
					dessinerPlateau(); // Rafraîchit le plateau.
				} // Fin nettoyage sélection Mode jeu.
				synchroniserClassesPleinEcran(); // Met à jour les classes CSS.
			}); // Fin clic fermer.
		} // Fin brancherFermetureFiche.

		function renommerRegion(reg, nouveauNom, sansAnnulation) { // Renomme une région et met à jour ses lieux rattachés.
			const ancien = reg.nom; // Ancien nom.
			const propre = String(nouveauNom || "").trim(); // Nouveau nom nettoyé.
			if (!propre || propre === ancien) return; // Rien à changer.
			if (!sansAnnulation) enregistrerAnnulation(copier(etat), "renommage de région"); // Sauvegarde avant renommage.
			reg.nom = propre; // Met à jour le nom de la région.
			etat.lieux.forEach(function (l) { // Met à jour les lieux rattachés.
				if ((l.region || "").trim() === ancien) l.region = propre; // Applique le nouveau nom.
			}); // Fin boucle lieux.
			if (regionActive === ancien) regionActive = propre; // Suit le renommage si la vue est sur cette région.
			sauvegarder(); // Sauvegarde dans localStorage.
			dessinerRegions(); // Met à jour les onglets.
			dessinerPlateau(); // Met à jour le nom dans la zone et sur les cases.
			actualiserSvgApercu(); // Met à jour l'aperçu parchemin.
			dessinerPied(); // Met à jour les changements.
		} // Fin renommerRegion.

		function supprimerRegion(reg) { // Supprime une région et recalcule les appartenances des lieux.
			enregistrerAnnulation(copier(etat), "suppression de région"); // Sauvegarde l'état avant suppression pour ↩ Annuler.
			etat.regions = etat.regions.filter(function (r) { return r.id !== reg.id; }); // Retire la région.
			recalculerRegionsLieux(); // Réattribue les lieux selon les régions restantes.
			if (regionActive === reg.nom) regionActive = VUE_COMPLETE; // Revient à Toute la carte si besoin.
			confirmRegionId = ""; // Réinitialise la confirmation.
			if (selectionRegion === reg.id) selectionRegion = ""; // Désélectionne si c'était elle.
			sauvegarder(); // Sauvegarde.
			dessinerTout(); // Redessine tout.
		} // Fin supprimerRegion.

		function pliFiche(cle, titre, contenu, ouvert) { // Partie repliable d'une fiche, qui reste ouverte ou fermée quand la fiche se redessine.
			const estOuvert = plisOuverts[cle] === undefined ? ouvert : plisOuverts[cle]; // Dernier état connu.
			return '<details class="hc-pli-fiche" data-pli="' + cle + '"' + (estOuvert ? ' open' : '') + '><summary>' + titre + '</summary><div class="hc-pli-corps">' + contenu + '</div></details>'; // Bloc repliable.
		} // Fin pliFiche.
		zFiche.addEventListener("toggle", function (e) { // Quand une partie s'ouvre ou se ferme.
			if (e.target && e.target.dataset && e.target.dataset.pli) plisOuverts[e.target.dataset.pli] = e.target.open; // Retient son état.
		}, true); // Phase de capture : cet événement ne remonte pas tout seul.

		function missionsDuLieu(l) { // Missions écrites pour ce lieu, plus celles liées à la main.
			return histoire.missions.filter(function (m) { return m.lieu === l.id || (l.missions || []).indexOf(m.cle) !== -1; }); // Dans l'ordre de l'histoire.
		} // Fin missionsDuLieu.
		function missionParCle(cle) { return histoire.missions.find(function (m) { return m.cle === cle; }); } // Cherche une mission.
		function ideesMissions(l) { return (l.missions || []).filter(function (x) { return !missionParCle(x); }); } // Missions écrites à la main, pas encore dans l'histoire.
		function nomActe(cle) { // Nom court d'un acte (« Acte I »).
			const a = histoire.actes.find(function (x) { return x.cle === cle; }); // Cherche l'acte.
			return a ? String(a.titre || a.nom || "").split(" — ")[0] : String(cle || ""); // Coupe avant le tiret.
		} // Fin nomActe.
		function signeMission(m) { return m.type === "principale" ? "⭐" : (m.genre === "rêve" ? "💤" : (m.type === "secondaire" ? "📜" : "🔹")); } // Petit signe selon la sorte de mission.

		function htmlHistoireLieu(l, edition) { // Cite ce que l'histoire prévoit dans ce lieu.
			const liste = missionsDuLieu(l); // Missions d'ici.
			const ensemble = function (champ) { // Réunit sans doublon les personnages ou ennemis des missions.
				const vus = []; // Noms déjà vus.
				liste.forEach(function (m) { (m[champ] || []).forEach(function (n) { if (n && n !== "Héros" && vus.indexOf(n) === -1) vus.push(n); }); }); // Ajoute chaque nouveau nom.
				return vus; // Noms uniques.
			}; // Fin ensemble.
			const ligne = function (titre, txt) { return txt ? '<p><b>' + titre + ' :</b> ' + echapper(txt) + '</p>' : ''; }; // Une ligne de détail, ou rien.
			const blocs = liste.map(function (m) { // Une ligne repliée par mission.
				const liee = m.lieu !== l.id; // Vrai si elle est liée à la main.
				return '<details class="hc-mission hc-mission-' + echapper(m.type) + '"><summary>' + signeMission(m) + ' ' + echapper(m.titre) + ' <small>' + echapper(nomActe(m.acte)) + (liee ? " · liée" : "") + (m.propose ? " · proposition" : "") + '</small></summary>' + // Titre et acte.
					ligne("Ce qui se passe", m.resume) + ligne("Dans le jeu", m.jeu) + ligne("Personnages", (m.personnages || []).join(", ")) + ligne("Ennemis", (m.ennemis || []).join(", ")) + ligne("Récompense", m.recompense) + // Détails utiles.
					((m.choix || []).length ? ligne("Choix", m.choix.map(function (c) { return c.nom; }).join(" / ")) : '') + // Choix du joueur.
					'<div class="hc-pe-rangee"><button type="button" class="at-btn hc-mission-ouvrir" data-mission="' + echapper(m.cle) + '">Ouvrir dans la route de l\'histoire</button>' + // Va à la mission.
					(edition && liee ? '<button type="button" class="at-btn hc-mission-delier" data-mission="' + echapper(m.cle) + '">Enlever le lien</button>' : '') + '</div></details>'; // Enlève un lien ajouté à la main.
			}).join(""); // Assemble les missions.
			const dedans = etat.lieux.filter(function (x) { return x.lieu_parent === l.id && missionsDuLieu(x).length; }).map(function (x) { // Lieux rattachés qui ont aussi leur histoire.
				return '<button type="button" class="at-btn hc-vers-lieu" data-lieu-id="' + echapper(x.id) + '">' + echapper(x.nom) + ' (' + missionsDuLieu(x).length + ')</button>'; // Bouton vers ce lieu.
			}).join(""); // Assemble les boutons.
			const contenus = etat.lieux.filter(function (x) { return x.lieu_parent === l.id && lieuEstAffiche(x); }); // Lieux rattachés à celui-ci.
			let html = (blocs ? '<div class="hc-missions-liste">' + blocs + '</div>' : '<div class="at-doux">Aucune mission écrite ici pour le moment.</div>') + // Missions ou message.
				ligne("Personnages croisés", ensemble("personnages").join(", ")) + ligne("Ennemis", ensemble("ennemis").join(", ")) + // Résumés utiles au jeu.
				(dedans ? '<div class="hc-pe-rangee"><span class="at-doux">Aussi dans :</span>' + dedans + '</div>' : ''); // Lieux rattachés.
			if (edition) { // En Modification : lier une autre mission.
				html += '<div class="hc-pe-rangee"><input type="text" class="at-champ hc-mission-cherche" list="hc-liste-missions" placeholder="Chercher une mission à lier…" aria-label="Mission à lier">' + // Recherche.
					'<button type="button" class="at-btn hc-mission-lier">Lier</button></div><datalist id="hc-liste-missions">' + // Bouton de lien.
					histoire.missions.filter(function (m) { return liste.indexOf(m) === -1; }).map(function (m) { return '<option value="' + echapper(m.titre) + '">' + echapper(nomActe(m.acte)) + '</option>'; }).join("") + '</datalist>'; // Missions pas encore ici.
			} // Fin lien.
			return pliFiche("histoire", "📖 L'histoire ici (" + liste.length + ")", html, true) + // Partie ouverte d'office.
				(contenus.length ? pliFiche("contenus", "🚪 Lieux dedans (" + contenus.length + ")", '<div class="hc-pe-rangee">' + contenus.map(function (x) { return '<button type="button" class="at-btn hc-vers-lieu" data-lieu-id="' + echapper(x.id) + '">' + echapper(x.nom) + '</button>'; }).join("") + '</div>', true) : ""); // Intérieurs, secrets et petits lieux.
		} // Fin htmlHistoireLieu.

		function htmlLignes(champ, valeurs, invite, coches) { // Liste modifiable : une ligne par élément, avec ajouter et enlever.
			return '<div class="hc-lignes" data-lignes="' + champ + '">' + valeurs.map(function (v, i) { // Une ligne par élément.
				const fini = coches && v.indexOf("✔ ") === 0; // Élément coché.
				return '<div class="hc-ligne">' + (coches ? '<input type="checkbox" data-ligne-coche="' + i + '"' + (fini ? ' checked' : '') + ' aria-label="Fini">' : '') + // Case à cocher.
					'<input type="text" class="at-champ" data-ligne-texte="' + i + '" value="' + echapper(fini ? v.slice(2) : v) + '" placeholder="' + echapper(invite) + '">' + // Texte.
					'<button type="button" class="at-btn" data-ligne-retirer="' + i + '" title="Enlever" aria-label="Enlever">✕</button></div>'; // Enlever.
			}).join("") + '<button type="button" class="at-btn" data-ligne-ajouter="1">+ Ajouter</button></div>'; // Ajouter.
		} // Fin htmlLignes.

		function brancherLignes(champ, lire, ecrire, libelle) { // Branche une liste modifiable.
			const zone = zFiche.querySelector('[data-lignes="' + champ + '"]'); // Zone de la liste.
			if (!zone) return; // Absente en lecture.
			const changer = function (fn, redessiner) { // Change la liste, en un cran annulable.
				enregistrerAnnulation(copier(etat), libelle); // Sauvegarde avant.
				const liste = lire().slice(); // Copie de travail.
				fn(liste); // Applique le changement.
				ecrire(liste); // Range la liste.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerPied(); // Met à jour le résumé.
				if (redessiner) dessinerFiche(); // Redessine si le nombre de lignes change.
			}; // Fin changer.
			zone.querySelectorAll("[data-ligne-texte]").forEach(function (el) { // Chaque texte.
				el.addEventListener("change", function () { // Quand on a fini d'écrire.
					const i = Number(el.dataset.ligneTexte), v = el.value.trim(); // Numéro et texte.
					changer(function (t) { t[i] = (t[i].indexOf("✔ ") === 0 ? "✔ " : "") + v; }); // Garde la coche.
				}); // Fin change.
			}); // Fin textes.
			zone.querySelectorAll("[data-ligne-coche]").forEach(function (el) { // Chaque case.
				el.addEventListener("change", function () { // Coche ou décoche.
					const i = Number(el.dataset.ligneCoche); // Numéro de ligne.
					changer(function (t) { t[i] = (el.checked ? "✔ " : "") + t[i].replace(/^✔ /, ""); }, true); // Ajoute ou enlève la coche.
				}); // Fin change.
			}); // Fin cases.
			zone.querySelectorAll("[data-ligne-retirer]").forEach(function (el) { // Chaque ✕.
				el.addEventListener("click", function () { changer(function (t) { t.splice(Number(el.dataset.ligneRetirer), 1); }, true); }); // Enlève la ligne.
			}); // Fin retraits.
			zone.querySelector("[data-ligne-ajouter]").addEventListener("click", function () { // Nouvelle ligne.
				changer(function (t) { t.push(""); }, true); // Ajoute une ligne vide.
				const champs = zFiche.querySelectorAll('[data-lignes="' + champ + '"] [data-ligne-texte]'); // Lignes redessinées.
				if (champs.length) champs[champs.length - 1].focus(); // Prêt à écrire.
			}); // Fin ajout.
		} // Fin brancherLignes.

		function htmlOptionsLieu(l) { // Parties créatives de la fiche : apparence, jeu, routes.
			const boutonIcone = function (cle, nom, svg) { // Un bouton de dessin.
				return '<button type="button" class="at-btn hc-dessin" data-icone="' + cle + '" aria-pressed="' + ((l.icone || "") === cle) + '" title="' + echapper(nom) + '">' + svg + '</button>'; // Image cliquable.
			}; // Fin boutonIcone.
			const apparence = '<div class="hc-dessins">' + boutonIcone("", "Automatique (selon le type)", "Auto") + // Retour au dessin du type.
				TYPES_ICONES.map(function (t) { return boutonIcone(t, TYPES_LIEUX.reduce(function (n, o) { return o[0] === t ? o[1] : n; }, t), apercuDessin(svgIconeLieuParchemin(t))); }).join("") + // Dessins des types, avec leur vrai nom.
				Object.keys(ICONES_LIEU).map(function (k) { return boutonIcone(k, ICONES_LIEU[k][0], apercuDessin(ICONES_LIEU[k][1])); }).join("") + '</div>' + // Dessins en plus.
				'<div class="hc-champ"><label>Taille du dessin : <span class="hc-taille-val">' + Math.round((l.taille || 1) * 100) + ' %</span></label><input type="range" class="hc-f-taille" min="0.5" max="2.5" step="0.1" value="' + (l.taille || 1) + '"></div>'; // Glissière de taille.
			const jeu = '<div class="hc-champ"><label>Danger</label><div class="hc-pe-rangee">' + [0, 1, 2, 3, 4, 5].map(function (n) { // Boutons de 0 à 5.
				return '<button type="button" class="at-btn hc-danger" data-danger="' + n + '" aria-pressed="' + ((l.danger || 0) === n) + '">' + (n ? n + " ☠" : "Aucun") + '</button>'; // Niveau.
			}).join("") + '</div></div>' + // Fin danger.
				'<div class="hc-champ"><label>Ambiance, climat</label><input type="text" class="at-champ hc-f-ambiance" list="hc-ambiances" value="' + echapper(l.ambiance || "") + '" placeholder="Ex : brume et silence"><datalist id="hc-ambiances">' + // Texte libre avec idées.
				["Calme et chaleureux", "Brume et silence", "Pluie sans fin", "Neige et vent", "Chaleur étouffante", "Foule et marché", "Magie dans l'air", "Inquiétant la nuit", "Sacré", "En ruine"].map(function (a) { return '<option value="' + echapper(a) + '">'; }).join("") + '</datalist></div>' + // Idées d'ambiance.
				'<div class="hc-champ"><label>À faire dans le jeu (cartes, PNJ, objets, musique…)</label>' + htmlLignes("a_faire", l.a_faire || [], "Ex : dessiner la place du marché", true) + '</div>'; // Liste à cocher.
			const routes = etat.traits.filter(function (t) { return t.mode === "cases" && (t.de === l.id || t.vers === l.id); }).map(function (t) { // Routes et rivières d'ici.
				const autre = trouverLieu(etat, t.de === l.id ? t.vers : t.de); // Autre bout.
				return '<button type="button" class="at-btn hc-vers-trait" data-trait-id="' + echapper(t.id) + '">' + (t.genre === "riviere" ? "〰 " : "━ ") + echapper(autre ? autre.nom : "?") + '</button>'; // Ouvre la fiche de la route.
			}); // Fin routes.
			const chemins = '<div class="hc-pe-rangee">' + (routes.join("") || '<span class="at-doux">Aucune route.</span>') + '</div>' + // Routes existantes.
				'<div class="hc-champ"><label>Ouvrir une nouvelle route vers…</label><select class="at-champ hc-f-relier"><option value="">Choisir un lieu</option>' + // Nouvelle route.
				etat.lieux.filter(function (x) { return x.id !== l.id; }).sort(function (a, b) { return a.nom.localeCompare(b.nom); }).map(function (x) { return '<option value="' + echapper(x.id) + '">' + echapper(x.nom) + '</option>'; }).join("") + '</select></div>'; // Tous les autres lieux.
			return pliFiche("apparence", "🎨 Dessin et taille", apparence, false) + pliFiche("jeu", "🎮 Danger, ambiance, à faire", jeu, false) + pliFiche("routes", "━ Routes d'ici (" + routes.length + ")", chemins, false) + // Trois parties.
				'<button type="button" class="at-btn hc-btn-dupliquer">⧉ Copier ce lieu</button>'; // Copie du lieu.
		} // Fin htmlOptionsLieu.

		function ouvrirLieu(id) { // Montre la fiche d'un autre lieu.
			const cible = trouverLieu(etat, id); // Lieu demandé.
			if (!cible) return; // Introuvable.
			if (regionActive !== VUE_COMPLETE) regionActive = (cible.region || "").trim() || REGION_VIDE; // Suit sa région.
			selection = id; selectionTrait = ""; selectionRegion = ""; selectionDecor = ""; // Choisit ce lieu seulement.
			dessinerTout(); // Redessine.
		} // Fin ouvrirLieu.

		function brancherHistoireLieu(l) { // Boutons de la partie « L'histoire ici » (lecture et modification).
			zFiche.querySelectorAll(".hc-vers-lieu").forEach(function (b) { b.addEventListener("click", function () { ouvrirLieu(b.dataset.lieuId); }); }); // Lieux rattachés.
			zFiche.querySelectorAll(".hc-mission-ouvrir").forEach(function (b) { // Aller à la mission.
				b.addEventListener("click", function () { // Au clic.
					if (!options || typeof options.ouvrirMission !== "function") return; // Pas de page d'histoire.
					quitterPleinEcran(); // Sort du plein écran.
					options.ouvrirMission(b.dataset.mission); // Ouvre la mission.
				}); // Fin clic.
			}); // Fin ouvrir.
			const changerMissions = function (liste) { // Change les missions liées.
				enregistrerAnnulation(copier(etat), "missions du lieu"); // Un cran annulable.
				l.missions = liste; // Nouvelle liste.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerFiche(); // Redessine la fiche.
				dessinerPied(); // Met à jour le résumé.
			}; // Fin changerMissions.
			zFiche.querySelectorAll(".hc-mission-delier").forEach(function (b) { b.addEventListener("click", function () { changerMissions(l.missions.filter(function (c) { return c !== b.dataset.mission; })); }); }); // Enlever un lien.
			const bLier = zFiche.querySelector(".hc-mission-lier"); // Bouton Lier.
			if (bLier) bLier.addEventListener("click", function () { // Lie la mission cherchée.
				const txt = zFiche.querySelector(".hc-mission-cherche").value.trim().toLowerCase(); // Texte cherché.
				const dejaLa = missionsDuLieu(l); // Missions déjà ici.
				const restantes = histoire.missions.filter(function (m) { return dejaLa.indexOf(m) === -1; }); // Pas encore ici.
				const m = txt && (restantes.find(function (x) { return x.titre.toLowerCase() === txt; }) || restantes.find(function (x) { return x.titre.toLowerCase().indexOf(txt) !== -1; })); // Titre exact, sinon qui contient le texte.
				if (m) changerMissions((l.missions || []).concat([m.cle])); // Ajoute le lien.
			}); // Fin lier.
		} // Fin brancherHistoireLieu.

		function brancherOptionsLieu(l) { // Boutons des parties créatives.
			const changer = function (libelle, fn) { // Change le lieu, en un cran annulable.
				enregistrerAnnulation(copier(etat), libelle); // Sauvegarde avant.
				fn(); // Applique.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerTout(); // Redessine tout.
			}; // Fin changer.
			zFiche.querySelectorAll("[data-icone]").forEach(function (b) { b.addEventListener("click", function () { changer("dessin du lieu", function () { l.icone = b.dataset.icone; }); }); }); // Choix du dessin.
			zFiche.querySelectorAll("[data-danger]").forEach(function (b) { b.addEventListener("click", function () { changer("danger du lieu", function () { l.danger = Number(b.dataset.danger) || null; }); }); }); // Choix du danger.
			zFiche.querySelectorAll(".hc-vers-trait").forEach(function (b) { b.addEventListener("click", function () { selection = ""; selectionTrait = b.dataset.traitId; dessinerTout(); }); }); // Ouvre une route.
			const gTaille = zFiche.querySelector(".hc-f-taille"); // Glissière de taille.
			let avantTaille = null; // État avant de glisser.
			gTaille.addEventListener("input", function () { // Pendant le glissement.
				if (!avantTaille) avantTaille = copier(etat); // Un seul cran pour tout le geste.
				const v = Number(gTaille.value); // Taille voulue.
				l.taille = v === 1 ? null : v; // Vide = normale.
				zFiche.querySelector(".hc-taille-val").textContent = Math.round(v * 100) + " %"; // Affiche la valeur.
				actualiserSvgApercu(); // Montre en direct.
			}); // Fin input.
			gTaille.addEventListener("change", function () { // Geste fini.
				if (avantTaille) enregistrerAnnulation(avantTaille, "taille du dessin"); // Rend annulable.
				avantTaille = null; // Prêt pour un autre geste.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerPied(); // Met à jour le résumé.
			}); // Fin change.
			zFiche.querySelector(".hc-f-relier").addEventListener("change", function () { // Nouvelle route.
				const vers = this.value; // Lieu choisi.
				if (!vers) return; // Rien choisi.
				changer("nouvelle route", function () { // Crée la route.
					const id = nouvelId("trait"); // Identifiant.
					etat.traits.push({ id: id, genre: "route", mode: "cases", de: l.id, vers: vers, points: [], distance: null, importance: "chemin" }); // Chemin simple.
					selection = ""; selectionTrait = id; // Ouvre sa fiche pour la régler.
				}); // Fin création.
			}); // Fin relier.
			zFiche.querySelector(".hc-btn-dupliquer").addEventListener("click", function () { // Copie du lieu.
				changer("copie de lieu", function () { // Crée la copie.
					const c = copier(l); // Copie tous les réglages.
					c.id = nouvelId("lieu"); c.nom = l.nom + " (copie)"; c.x = arrondir1(l.x + 4); c.y = arrondir1(l.y + 4); c.missions = []; // Nouveau nom, un peu à côté, sans ses missions.
					etat.lieux.push(c); // Ajoute la copie.
					selection = c.id; // Ouvre sa fiche.
				}); // Fin copie.
			}); // Fin dupliquer.
			brancherLignes("evenements", function () { return l.evenements || []; }, function (v) { l.evenements = v; }, "événements du lieu"); // Événements.
			brancherLignes("a_faire", function () { return l.a_faire || []; }, function (v) { l.a_faire = v; }, "à faire dans le jeu"); // À faire.
			brancherLignes("missions", function () { return ideesMissions(l); }, function (v) { l.missions = (l.missions || []).filter(missionParCle).concat(v); }, "idées de missions"); // Idées de missions, sans toucher aux liens.
		} // Fin brancherOptionsLieu.

		function svgDecors(ce) { // Dessine les décors posés ; les idées privées ne se voient qu'en Modification.
			return (etat.decors || []).filter(function (o) { return o.sorte !== "idee" || (pleinEcran && modeEdition); }).map(function (o) { // Chaque décor visible.
				const estTexte = o.sorte === "texte"; // Décor fait seulement d'un texte.
				const choisi = (modeEdition && o.id === selectionDecor) ? '<circle r="28" fill="none" stroke="' + PALETTE.toits + '" stroke-width="1.6" stroke-dasharray="4 3"/>' : ''; // Repère du décor choisi.
				const texte = o.texte || (estTexte ? "Texte" : ""); // Texte à écrire.
				return '<g class="hc-decor" data-decor-id="' + echapper(o.id) + '" transform="' + transformDecor(o, ce) + '"><circle r="24" fill="transparent"/>' + choisi + DECORS_CARTE[o.sorte][1] + // Zone à saisir et dessin.
					(texte ? '<text x="0" y="' + (estTexte ? 5 : 27) + '" text-anchor="middle" font-size="' + (estTexte ? 16 : 10.5) + '" font-style="italic" font-weight="700" fill="' + PALETTE.encre + '" stroke="' + PALETTE.parcheminCentre + '" stroke-width="3" stroke-opacity="0.8" paint-order="stroke">' + echapper(texte) + '</text>' : '') + '</g>'; // Texte du décor.
			}).join(""); // Assemble les décors.
		} // Fin svgDecors.
		function transformDecor(o, ce) { return 'translate(' + ((o.x / 100) * MONDE_L).toFixed(1) + ',' + ((o.y / 100) * MONDE_H).toFixed(1) + ') scale(' + (o.taille * ce).toFixed(3) + ')'; } // Place et taille d'un décor.

		function svgTrajetHistoire(ce) { // Dessine le trajet des missions principales, avec leurs numéros.
			if (!acteTrajet) return ""; // Caché.
			const etapes = histoire.missions.filter(function (m) { return m.type === "principale" && (acteTrajet === "tout" || m.acte === acteTrajet); }); // Étapes montrées.
			const parLieu = {}; // Numéros d'étape par lieu.
			let dernier = null, traits = ""; // Lieu précédent et tracé.
			etapes.forEach(function (m, i) { // Suit l'histoire dans l'ordre.
				const l = trouverLieu(etat, m.lieu); // Lieu de l'étape.
				if (!l) return; // Lieu absent de la carte.
				(parLieu[l.id] = parLieu[l.id] || []).push(i + 1); // Ajoute le numéro.
				if (dernier && dernier !== l) { // Le héros change de lieu.
					const x1 = (dernier.x / 100) * MONDE_L, y1 = (dernier.y / 100) * MONDE_H, x2 = (l.x / 100) * MONDE_L, y2 = (l.y / 100) * MONDE_H; // Départ et arrivée.
					traits += '<path d="M' + x1.toFixed(1) + ',' + y1.toFixed(1) + ' Q' + ((x1 + x2) / 2 - (y2 - y1) * 0.18).toFixed(1) + ',' + ((y1 + y2) / 2 + (x2 - x1) * 0.18).toFixed(1) + ' ' + x2.toFixed(1) + ',' + y2.toFixed(1) + '"/>'; // Courbe ; l'aller et le retour ne se superposent pas.
				} // Fin déplacement.
				dernier = l; // Retient le lieu.
			}); // Fin étapes.
			const numeros = Object.keys(parLieu).map(function (id) { // Une étiquette par lieu.
				const l = trouverLieu(etat, id), txt = parLieu[id].join(" · "), larg = 12 + txt.length * 6.2; // Texte et largeur.
				return '<g transform="translate(' + ((l.x / 100) * MONDE_L).toFixed(1) + ',' + ((l.y / 100) * MONDE_H).toFixed(1) + ') scale(' + ce + ')"><rect x="' + (-larg / 2).toFixed(1) + '" y="-46" width="' + larg.toFixed(1) + '" height="17" rx="8.5" fill="#b3202a" stroke="' + PALETTE.parcheminCentre + '" stroke-width="1.5"/><text x="0" y="-33.5" text-anchor="middle" font-size="11" font-weight="700" fill="#fff">' + txt + '</text></g>'; // Étiquette rouge.
			}).join(""); // Assemble les étiquettes.
			return '<g class="hc-trajet" pointer-events="none"><g fill="none" stroke="#b3202a" stroke-width="' + (3 * ce).toFixed(2) + '" stroke-dasharray="' + (9 * ce).toFixed(1) + ' ' + (6 * ce).toFixed(1) + '" stroke-linecap="round" opacity="0.85">' + traits + '</g>' + numeros + '</g>'; // Trajet complet.
		} // Fin svgTrajetHistoire.

		racine.addEventListener("pointerdown", function (e) { // Saisir un décor, sur le parchemin ou la carte de travail.
			const g = e.target && e.target.closest ? e.target.closest("[data-decor-id]") : null; // Décor touché.
			const o = g && (etat.decors || []).find(function (x) { return x.id === g.dataset.decorId; }); // Ses données.
			if (!o || !pleinEcran || !modeEdition || mode !== "deplacer") return; // Seulement en Modification.
			e.stopPropagation(); // La carte ne bouge pas en même temps.
			const origX = o.x, origY = o.y, avantGeste = copier(etat); // Place et état de départ.
			let aBouge = false; // Vrai après 4 pixels.
			const placer = function () { // Met le dessin à sa place sans tout redessiner.
				racine.querySelectorAll('[data-decor-id="' + o.id + '"]').forEach(function (n) { n.setAttribute("transform", transformDecor(o, calculerContreEchelle(camZoom))); }); // Dans les deux vues.
			}; // Fin placer.
			const bouger = function (ev) { // Pendant le geste.
				const dx = ev.clientX - e.clientX, dy = ev.clientY - e.clientY; // Écart de la souris.
				if (!aBouge && Math.hypot(dx, dy) < 4) return; // Simple clic pour l'instant.
				aBouge = true; // Vrai glissement.
				o.x = arrondir1(origX + (dx / (MONDE_L * camZoom)) * 100); // Nouvelle place X.
				o.y = arrondir1(origY + (dy / (MONDE_H * camZoom)) * 100); // Nouvelle place Y.
				placer(); // Montre en direct.
			}; // Fin bouger.
			const nettoyer = function () { // Fin du geste.
				window.removeEventListener("pointermove", bouger); // Coupe le déplacement.
				window.removeEventListener("pointerup", lacher); // Coupe le relâchement.
				glissementEnCours = null; // Plus de geste.
			}; // Fin nettoyer.
			const lacher = function () { // Relâchement : range et ouvre la fiche.
				nettoyer(); // Coupe les écouteurs.
				if (aBouge) { enregistrerAnnulation(avantGeste, "déplacement de décor"); sauvegarder(); } // Rend annulable.
				choisirDecor(o.id); // Ouvre sa fiche.
			}; // Fin lacher.
			glissementEnCours = { annuler: function () { nettoyer(); o.x = origX; o.y = origY; placer(); } }; // Échap remet le décor à sa place.
			window.addEventListener("pointermove", bouger); // Écoute le déplacement.
			window.addEventListener("pointerup", lacher); // Écoute le relâchement.
		}, true); // Avant les gestes de la carte.

		function choisirDecor(id) { // Choisit un décor et ouvre sa fiche.
			selection = ""; selectionTrait = ""; selectionRegion = ""; selectionDecor = id; // Plus rien d'autre de choisi.
			panneauDroitOuvert = true; // Ouvre le panneau de droite.
			synchroniserClassesPleinEcran(); // Met à jour l'affichage.
			dessinerTout(); // Redessine tout.
		} // Fin choisirDecor.

		function ajouterDecor(sorte) { // Pose un décor au milieu de l'écran.
			const cadre = dimensionsCadreCadrage(); // Taille visible.
			enregistrerAnnulation(copier(etat), "ajout de décor"); // Rend annulable.
			const o = { id: nouvelId("decor"), sorte: sorte, x: arrondir1((((cadre.vw / 2 - camX) / camZoom) / MONDE_L) * 100), y: arrondir1((((cadre.vh / 2 - camY) / camZoom) / MONDE_H) * 100), taille: 1, texte: "" }; // Nouveau décor au centre.
			etat.decors = (etat.decors || []).concat([o]); // Ajoute à la liste.
			mode = "deplacer"; // Prêt à le glisser.
			sauvegarder(); // Sauvegarde le brouillon.
			choisirDecor(o.id); // Ouvre sa fiche.
		} // Fin ajouterDecor.

		function dessinerFicheDecor(o) { // Fiche d'un décor posé.
			zFiche.innerHTML = '<div class="hc-fiche"><div class="hc-fiche-tete"><div class="hc-fiche-tete-infos"><strong>' + echapper(DECORS_CARTE[o.sorte][0]) + '</strong><span class="hc-coords">Décor : ' + o.x + '% · ' + o.y + '%</span></div>' + // En-tête.
				'<button type="button" class="at-btn hc-pe-fermer-fiche" title="Fermer le panneau">✕</button></div>' + // Fermer.
				(o.sorte === "idee" ? '<div class="at-doux">Cette idée se voit seulement en Modification, jamais sur la carte du joueur.</div>' : '') + // Rappel pour une idée.
				'<div class="hc-champ"><label>' + (o.sorte === "idee" ? "Ton idée" : "Texte écrit avec le décor (facultatif)") + '</label><textarea class="at-champ hc-d-texte" rows="2">' + echapper(o.texte) + '</textarea></div>' + // Texte.
				'<div class="hc-champ"><label>Taille</label><input type="range" class="hc-d-taille" min="0.5" max="4" step="0.1" value="' + o.taille + '"></div>' + // Taille.
				'<div class="hc-champ"><label>Changer le dessin</label>' + htmlPaletteDecors("data-decor-sorte", o.sorte) + '</div>' + // Autre dessin.
				'<div class="at-doux">Glisse le décor sur la carte pour le déplacer.</div>' + // Aide.
				'<div class="hc-pe-rangee"><button type="button" class="at-btn hc-d-copier">⧉ Copier</button><button type="button" class="at-btn at-btn-danger hc-d-effacer">Effacer ce décor</button></div></div>'; // Actions (↩ Annuler les défait).
			const changer = function (libelle, fn) { enregistrerAnnulation(copier(etat), libelle); fn(); sauvegarder(); dessinerTout(); }; // Change, en un cran annulable.
			zFiche.querySelector(".hc-d-texte").addEventListener("change", function () { const v = this.value.trim(); changer("texte du décor", function () { o.texte = v; }); }); // Texte fini.
			zFiche.querySelector(".hc-d-taille").addEventListener("change", function () { const v = Number(this.value); changer("taille du décor", function () { o.taille = v; }); }); // Taille finie.
			zFiche.querySelectorAll("[data-decor-sorte]").forEach(function (b) { b.addEventListener("click", function () { changer("dessin du décor", function () { o.sorte = b.dataset.decorSorte; }); }); }); // Autre dessin.
			zFiche.querySelector(".hc-d-copier").addEventListener("click", function () { changer("copie de décor", function () { const c = copier(o); c.id = nouvelId("decor"); c.x = arrondir1(o.x + 3); c.y = arrondir1(o.y + 3); etat.decors.push(c); selectionDecor = c.id; }); }); // Copie à côté.
			zFiche.querySelector(".hc-d-effacer").addEventListener("click", function () { changer("décor effacé", function () { etat.decors = etat.decors.filter(function (x) { return x.id !== o.id; }); selectionDecor = ""; }); }); // Efface.
			brancherFermetureFiche(); // Bouton ✕.
		} // Fin dessinerFicheDecor.

		function htmlPaletteDecors(attribut, choisi) { // Grille de tous les décors.
			return '<div class="hc-dessins">' + Object.keys(DECORS_CARTE).map(function (k) { // Un bouton par décor.
				return '<button type="button" class="at-btn hc-dessin" ' + attribut + '="' + k + '" aria-pressed="' + (k === choisi) + '" title="' + echapper(DECORS_CARTE[k][0]) + '">' + (k === "texte" ? "Abc" : apercuDessin(DECORS_CARTE[k][1])) + '</button>'; // Image cliquable.
			}).join("") + '</div>'; // Fin grille.
		} // Fin htmlPaletteDecors.

		function dessinerFicheRegion(reg) { // Affiche et édite une région (ou le contour du monde).
			if (reg.estContour) { // Cas spécial du Contour du monde (côte / mer autour de la carte).
				zFiche.innerHTML = '<div class="hc-fiche">' + // Conteneur fiche contour.
					'<div class="hc-fiche-tete"><div class="hc-fiche-tete-infos"><strong>🌊 Contour du monde</strong><span class="hc-coords">' + reg.points.length + ' sommets</span></div>' + // En-tête aligné.
					(pleinEcran ? '<button type="button" class="at-btn hc-pe-fermer-fiche" title="Fermer le panneau">✕</button>' : '') + '</div>' + // Bouton fermer.
					'<div class="at-doux">Définit la côte du continent (la mer est dessinée autour sur le parchemin).</div>' + // Explication.
					'<ul class="hc-aide-forme"><li>Glisse un point rond pour déplacer un sommet.</li><li>Double-clic sur un bord pour ajouter un sommet.</li><li>Double-clic sur un sommet pour le supprimer (3 min).</li><li>Le contour du monde ne se déplace pas en entier : tire ses sommets ou ses bords pour l\'agrandir ou le réduire.</li></ul>' + // Mode d'emploi forme.
					'</div>'; // Fin fiche contour.
				brancherFermetureFiche(); // Branche le bouton ✕ si plein écran.
				return; // Sort.
			} // Fin cas contour.

			const enConfirm = confirmRegionId === reg.id; // État de confirmation d'effacement.
			const lieuxDedans = etat.lieux.filter(function (l) { return (l.region || "").trim() === reg.nom; }); // Lieux rattachés.
			const suggsHtml = SUGGESTIONS_REGIONS_BIBLE.map(function (nomSugg) { // Propositions de noms issus de la bible.
				return '<button type="button" class="at-btn hc-reg-sugg-btn" data-nom="' + echapper(nomSugg) + '">' + echapper(nomSugg) + '</button>'; // Bouton nom suggéré.
			}).join(""); // Assemble les suggestions.
			const couleursHtml = COULEURS_REGIONS.map(function (c) { // Pastilles de couleurs rapides.
				return '<button type="button" class="hc-reg-couleur-btn" data-coul="' + echapper(c) + '" aria-pressed="' + (reg.couleur.toLowerCase() === c.toLowerCase()) + '" style="background:' + echapper(c) + '" title="' + echapper(c) + '"></button>'; // Pastille.
			}).join(""); // Assemble les couleurs.

			const estEau = estRegionEau(reg); // Indique si la région est une étendue d'eau.
			const iconeReg = estEau ? "🌊 " : "🗺️ "; // Icône d'eau pour lac/mer, carte pour terre.
			zFiche.innerHTML = '<div class="hc-fiche">' + // Conteneur fiche région.
				'<div class="hc-fiche-tete"><div class="hc-fiche-tete-infos"><strong>' + iconeReg + echapper(reg.nom) + '</strong><span class="hc-coords">' + reg.points.length + ' sommets · ' + lieuxDedans.length + ' lieu(x)</span></div>' + // En-tête aligné.
				(pleinEcran ? '<button type="button" class="at-btn hc-pe-fermer-fiche" title="Fermer le panneau">✕</button>' : '') + '</div>' + // Bouton fermer en plein écran.
				'<div class="hc-champ"><label>Nom de la région</label><input type="text" class="at-champ hc-r-nom" value="' + echapper(reg.nom) + '"></div>' + // Champ nom.
				'<div class="hc-champ"><label>Type de zone</label><select class="at-champ hc-r-type">' + // Sélecteur terre ou étendue d'eau.
				'<option value="terre"' + (!estEau ? ' selected' : '') + '>Région de terre</option>' + // Option terre.
				'<option value="eau"' + (estEau ? ' selected' : '') + '>🌊 Étendue d\'eau (lac, mer)</option>' + // Option eau.
				'</select></div>' + // Fin select type.
				'<div class="hc-champ"><label>Noms proposés (prochaines régions de la bible)</label><div class="hc-reg-suggestions">' + suggsHtml + '</div></div>' + // Suggestions bible.
				'<div class="hc-champ"><label>' + (estEau ? 'Couleur de l\'eau' : 'Couleur de la frontière') + '</label>' + // Couleur.
				'<div class="hc-reg-couleurs">' + couleursHtml + '<input type="color" class="hc-r-couleur" value="' + echapper(reg.couleur) + '" title="Choisir une autre couleur"></div></div>' + // Sélecteur couleur.
				'<div class="hc-champ"><label>Description (climat, peuples, dangers…)</label><textarea class="at-champ hc-r-description" rows="3">' + echapper(reg.description || "") + '</textarea></div>' + // Description libre.
				'<div class="at-doux">Glisse les sommets pour déformer, double-clic sur un bord pour ajouter un sommet, double-clic sur un sommet pour le supprimer (3 min), glisse la région pour la déplacer.</div>' + // Aide édition forme.
				'<div class="hc-reg-actions-col">' + // Boutons utilitaires alignés sur une colonne homogène.
				'<button type="button" class="at-btn hc-r-recalculer">Recalculer les lieux dedans</button>' + // Recalcule les lieux dans le polygone.
				'<button type="button" class="at-btn hc-r-tracer">+ Tracer une autre région</button>' + // Relance l'outil Région.
				'<button type="button" class="at-btn hc-r-tracer-eau">🌊 + Tracer une étendue d\'eau</button>' + // Relance l'outil Étendue d'eau.
				'</div>' + // Fin colonne actions.
				'<div class="hc-retrait">' + // Zone d'effacement 2 clics.
				(enConfirm // Boutons selon l'état de confirmation.
					? '<button type="button" class="at-btn at-btn-danger hc-r-conf-eff">Confirmer l\'effacement</button><button type="button" class="at-btn hc-r-ann-eff">Annuler</button>' // 2e clic.
					: '<button type="button" class="at-btn at-btn-danger hc-r-eff">Effacer cette région</button>') + // 1er clic.
				'</div></div>'; // Fin fiche région.

			const appliquerNouveauNom = function (nouveauNom, sansAnnulation) { // Renomme la région et met à jour ses lieux.
				renommerRegion(reg, nouveauNom, sansAnnulation); // Délègue au helper partagé.
			}; // Fin helper renommage.

			const inpNom = zFiche.querySelector(".hc-r-nom"); // Champ nom de la région.
			if (inpNom) { // Si le champ nom de la région existe.
				let nomRegEnregistre = false; // Empile un seul cran pour toute la saisie du nom.
				inpNom.addEventListener("blur", function () { nomRegEnregistre = false; }); // Réinitialise à la sortie du champ.
				inpNom.addEventListener("input", function () { // À la frappe.
					appliquerNouveauNom(this.value, nomRegEnregistre); // Applique en direct (empile au 1er caractère).
					nomRegEnregistre = true; // Les frappes suivantes restent dans le même cran.
					const titre = zFiche.querySelector(".hc-fiche-tete strong"); // Titre fiche.
					if (titre) titre.textContent = (estRegionEau(reg) ? "🌊 " : "🗺️ ") + (this.value.trim() || "Région"); // Met à jour le titre.
				}); // Fin input nom.
			} // Fin branchement nom région.

			zFiche.querySelector(".hc-r-description").addEventListener("change", function () { // Description finie.
				enregistrerAnnulation(copier(etat), "description de région"); // Rend annulable.
				reg.description = this.value.trim(); // Range le texte.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerPied(); // Met à jour le résumé.
			}); // Fin description.
			const selTypeReg = zFiche.querySelector(".hc-r-type"); // Sélecteur terre ou étendue d'eau.
			if (selTypeReg) selTypeReg.addEventListener("change", function () { // Quand le type change.
				enregistrerAnnulation(copier(etat), "type de région"); // Une seule opération annulable.
				reg.type = this.value === "eau" ? "eau" : "terre"; // Met à jour le type.
				if (reg.type === "eau" && !reg.couleur) reg.couleur = COULEUR_EAU_DEFAUT; // Couleur d'eau si vide.
				recalculerRegionsLieux(); // Met à jour la priorité des lacs sur les terres.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerTout(); // Redessine toute l'interface.
			}); // Fin change type région.

			zFiche.querySelectorAll(".hc-reg-sugg-btn").forEach(function (b) { // Clic sur un nom proposé de la bible.
				b.addEventListener("click", function () { // Applique le nom proposé.
					const nomSugg = this.dataset.nom; // Nom choisi.
					if (inpNom) inpNom.value = nomSugg; // Remplit le champ.
					appliquerNouveauNom(nomSugg); // Renomme la région.
					dessinerFiche(); // Rafraîchit la fiche.
				}); // Fin clic suggestion.
			}); // Fin boucle suggestions.

			const majCouleur = function (coul) { // Applique une nouvelle couleur à la frontière.
				enregistrerAnnulation(copier(etat), "couleur de région"); // Sauvegarde avant changement de couleur.
				reg.couleur = coul; // Enregistre la couleur.
				sauvegarder(); // Sauvegarde.
				dessinerTout(); // Redessine onglets, plateau, aperçu et fiche.
			}; // Fin helper couleur.

			zFiche.querySelectorAll(".hc-reg-couleur-btn").forEach(function (b) { // Clic sur une pastille couleur.
				b.addEventListener("click", function () { majCouleur(this.dataset.coul); }); // Applique la couleur.
			}); // Fin boucle pastilles.
			const inpCoul = zFiche.querySelector(".hc-r-couleur"); // Sélecteur de couleur libre.
			if (inpCoul) inpCoul.addEventListener("change", function () { majCouleur(this.value); }); // Applique la couleur choisie.

			const bRecalc = zFiche.querySelector(".hc-r-recalculer"); // Bouton recalculer les lieux dedans.
			if (bRecalc) bRecalc.addEventListener("click", function () { // Recalcule tous les lieux selon les frontières.
				enregistrerAnnulation(copier(etat), "recalcul des régions"); // Sauvegarde avant recalcul.
				recalculerRegionsLieux(); // Met à jour chaque lieu.
				sauvegarder(); // Sauvegarde.
				dessinerTout(); // Redessine tout.
			}); // Fin clic recalculer.

			const bTracer = zFiche.querySelector(".hc-r-tracer"); // Bouton tracer une autre région.
			if (bTracer) bTracer.addEventListener("click", function () { // Lance l'outil Région.
				lancerCreationRegion("region", "", "terre"); // Lance la création de région de terre.
			}); // Fin clic tracer.

			const bTracerEau = zFiche.querySelector(".hc-r-tracer-eau"); // Bouton tracer une étendue d'eau.
			if (bTracerEau) bTracerEau.addEventListener("click", function () { // Lance l'outil Étendue d'eau.
				lancerCreationRegion("region", "", "eau"); // Lance la création d'un lac ou d'une mer.
			}); // Fin clic tracer eau.

			const bEff = zFiche.querySelector(".hc-r-eff"); // 1er clic effacer région.
			if (bEff) bEff.addEventListener("click", function () { confirmRegionId = reg.id; dessinerFiche(); }); // Demande confirmation.
			const bAnn = zFiche.querySelector(".hc-r-ann-eff"); // Annuler effacement.
			if (bAnn) bAnn.addEventListener("click", function () { confirmRegionId = ""; dessinerFiche(); }); // Annule.
			const bConf = zFiche.querySelector(".hc-r-conf-eff"); // 2e clic confirmer effacement.
			if (bConf) bConf.addEventListener("click", function () { // Supprime la région.
				supprimerRegion(reg); // Délègue au helper partagé.
			}); // Fin confirmation effacement.
			brancherFermetureFiche(); // Branche le bouton ✕ si plein écran.
		} // Fin dessinerFicheRegion.

		function dessinerFiche() { // Affiche et édite le lieu, la région ou le trait sélectionné.
			const lectureSeule = pleinEcran && !modeEdition; // En mode Aperçu plein écran, la fiche est toujours en lecture seule.
			if (selectionRegion && !lectureSeule) { // Si une région est sélectionnée en mode modification.
				const reg = trouverRegion(selectionRegion); // Cherche la région.
				if (reg) { dessinerFicheRegion(reg); return; } // Affiche sa fiche.
				selectionRegion = ""; // Nettoie si introuvable.
			} // Fin test région.
			if (selectionTrait && !lectureSeule) { // Si un trait est sélectionné en mode modification.
				const t = trouverTrait(etat, selectionTrait); // Cherche le trait.
				if (t) { dessinerFicheTrait(t); return; } // Affiche sa fiche.
				selectionTrait = ""; // Nettoie si introuvable.
			} // Fin test trait.

			if (selection || selectionTrait || selectionRegion) selectionDecor = ""; // Un autre choix remplace le décor.
			const decor = !lectureSeule && (etat.decors || []).find(function (x) { return x.id === selectionDecor; }); // Décor choisi.
			if (decor) { dessinerFicheDecor(decor); return; } // Affiche sa fiche.
			const l = trouverLieu(etat, selection); // Cherche le lieu sélectionné.
			if (!l) { // Si aucun lieu sélectionné.
				zFiche.innerHTML = '<div class="hc-fiche"><div class="at-doux">' + (lectureSeule ? 'Touche un lieu sur la carte pour lire sa fiche.' : 'Touche une case ou un tracé sur la carte pour le modifier.') + '</div></div>'; // Message d'attente.
				return; // Sort.
			} // Fin test lieu.

			const typeResolu = devinerTypeLieu(l); // Type réel du lieu (explicite ou déduit).
			const coulFicheType = couleurTypeLieu(etat, typeResolu); // Couleur active du type.
			const bordFicheType = assombrirCouleur(coulFicheType, 0.38); // Bordure assombrie du type.
			const pastilleTypeHtml = '<span class="hc-type-pastille" style="background:' + echapper(coulFicheType) + ';border-color:' + echapper(bordFicheType) + '" title="' + echapper(typeResolu) + '"></span>'; // Pastille couleur du type.

			if (lectureSeule) { // Mode jeu : fiche complète en lecture seule (aucun champ modifiable).
				const champLecture = function (libelle, val) { // Formate une rubrique en lecture seule.
					const txt = String(val || "").trim(); // Nettoie le texte.
					const contenu = txt ? echapper(txt) : '<span class="hc-lecture-vide">—</span>'; // Affiche un tiret si vide.
					return '<div class="hc-champ"><label>' + echapper(libelle) + '</label><div class="hc-lecture-val">' + contenu + '</div></div>'; // Bloc lecture seule.
				}; // Fin helper champLecture.
				const optType = TYPES_LIEUX.find(function (opt) { return opt[0] === (l.type || ""); }); // Cherche le libellé du type.
				const libType = optType ? optType[1] : (l.type || ""); // Libellé lisible du type.
				const optEtat = ETATS_JEU.find(function (opt) { return opt[0] === (l.etat_jeu || "prevu"); }); // Cherche le libellé de l'état.
				const libEtat = optEtat ? optEtat[1] : (l.etat_jeu || "prevu"); // Libellé lisible de l'état.
				const parentObj = l.lieu_parent ? trouverLieu(etat, l.lieu_parent) : null; // Cherche le lieu parent éventuel.
				const distsLecture = calculerDistancesDepuis(etat, l.id).filter(function (d) { return lieuEstAffiche(d.lieu); }); // Distances vers les lieux affichés uniquement.
				const itemsLecture = distsLecture.map(function (d) { // Ligne pour chaque autre lieu.
					const modeTxt = d.parRoute ? "route" : "vol d'oiseau"; // Précise si relié par route.
					return '<li class="hc-dist-item" data-lieu-id="' + echapper(d.lieu.id) + '">' + // Élément cliquable.
						'<span>' + echapper(d.lieu.nom) + '</span>' + // Nom du lieu cible.
						'<span class="hc-dist-val">' + d.jours + ' j <small>(' + modeTxt + ')</small></span>' + // Distance en jours.
						'</li>'; // Fin ligne.
				}).join(""); // Assemble les lignes.

				zFiche.innerHTML = '<div class="hc-fiche">' + // Conteneur fiche lecture seule.
					'<div class="hc-fiche-tete"><div class="hc-fiche-tete-infos"><strong>' + echapper(l.nom) + '</strong>' + (l.surnom ? '<span class="hc-case-surnom">' + echapper(l.surnom) + '</span>' : '') + '<span class="hc-coords">Aperçu (lecture seule) · ' + l.x + '% · ' + l.y + '%</span></div>' + // En-tête lecture seule aligné.
					'<button type="button" class="at-btn hc-pe-fermer-fiche" title="Fermer le panneau">✕</button></div>' + // Bouton fermer panneau droit.
					champLecture("Surnom / type du lieu", l.surnom) + // Surnom libre.
					htmlHistoireLieu(l, false) + // Missions de l'histoire dans ce lieu.
					(l.danger ? champLecture("Danger", "☠".repeat(l.danger)) : "") + // Danger.
					(l.ambiance ? champLecture("Ambiance", l.ambiance) : "") + // Ambiance.
					champLecture("Région", l.region) + // Région.
					'<div class="hc-champ"><label>Type</label><div class="hc-lecture-val">' + pastilleTypeHtml + echapper(libType) + '</div></div>' + // Type de lieu avec sa pastille couleur.
					champLecture("État", libEtat) + // État d'avancement.
					champLecture("Visible sur la carte du joueur", l.visible_joueur !== false ? "Oui" : "Non") + // Visibilité joueur.
					champLecture("Lieu parent", parentObj ? parentObj.nom : "") + // Parent éventuel.
					champLecture("Rôle dans l'histoire", l.role) + // Rôle.
					champLecture("Détails", l.details) + // Détails.
					champLecture("Quartiers", (l.quartiers || []).join(", ")) + // Quartiers.
					champLecture("PNJ présents", (l.pnj || []).join(", ")) + // PNJ.
					champLecture("Événements", (l.evenements || []).join(" · ")) + // Événements.
					(ideesMissions(l).length ? champLecture("Idées de missions", ideesMissions(l).join(" · ")) : "") + // Idées pas encore écrites.
					((l.a_faire || []).length ? champLecture("À faire dans le jeu", l.a_faire.join(" · ")) : "") + // Reste à faire.
					champLecture("Remarque pour Claude", l.remarque) + // Remarque.
					'<details class="hc-pli-fiche"><summary>Distances depuis ce lieu (' + distsLecture.length + ')</summary>' + // Liste des distances.
					'<ul class="hc-dist-liste">' + (itemsLecture || '<li class="at-doux">Aucun autre lieu.</li>') + '</ul></details>' + // Contenu distances.
					'</div>'; // Fin fiche lecture seule.

				zFiche.querySelectorAll(".hc-dist-item").forEach(function (el) { // Clic sur un lieu dans les distances.
					el.addEventListener("click", function () { // Ouvre le lieu cliqué en lecture seule.
						const cible = trouverLieu(etat, this.dataset.lieuId); // Cherche le lieu cible.
						if (!cible) return; // Sécurité.
						if (regionActive !== VUE_COMPLETE) regionActive = (cible.region || "").trim() || REGION_VIDE; // Suit sa région si vue régionale.
						selection = cible.id; // Sélectionne le lieu cible.
						dessinerTout(); // Redessine l'interface.
					}); // Fin clic distance.
				}); // Fin boucle distances.
				brancherHistoireLieu(l); // Branche les boutons de l'histoire.
				brancherFermetureFiche(); // Branche le bouton ✕ du panneau droit.
				return; // Sort sans afficher les champs d'édition.
			} // Fin mode lecture seule.

			const enConfirm = confirmLieuId === l.id; // Vérifie l'état de confirmation d'effacement.
			zFiche.innerHTML = '<div class="hc-fiche">' + // Conteneur fiche lieu.
				'<div class="hc-fiche-tete"><div class="hc-fiche-tete-infos"><strong>' + echapper(l.nom) + '</strong><span class="hc-coords">Position : ' + l.x + '% · ' + l.y + '%</span></div>' + // En-tête aligné.
				(pleinEcran ? '<button type="button" class="at-btn hc-pe-fermer-fiche" title="Fermer le panneau">✕</button>' : '') + '</div>' + // Bouton fermer en plein écran.
				'<div class="hc-champ"><label>Nom du lieu</label><input type="text" class="at-champ hc-f-nom" value="' + echapper(l.nom) + '"></div>' + // Champ nom.
				'<div class="hc-champ"><label>Surnom / type du lieu</label><input type="text" class="at-champ hc-f-surnom" value="' + echapper(l.surnom || "") + '" placeholder="Ex : vallée, forêt, marais…"></div>' + // Champ surnom libre.
				htmlHistoireLieu(l, true) + // Missions de l'histoire, à lire ou à lier.
				htmlOptionsLieu(l) + // Dessin, danger, ambiance, routes, copie.
				'<div class="hc-champ"><label>Région (calculée d\'après la frontière, modifiable)</label><select class="at-champ hc-f-region">' + // Sélecteur de région.
				'<option value="">Sans région</option>' + // Option sans région.
				(etat.regions || []).map(function (r) { // Options pour chaque région existante.
					return '<option value="' + echapper(r.nom) + '"' + (l.region === r.nom ? ' selected' : '') + '>' + echapper(r.nom) + '</option>'; // Option région.
				}).join("") + '<option value="' + NOUVELLE_REGION_OPT + '">➕ Nouvelle région…</option></select></div>' + // Option création région.
				'<div class="hc-champ"><label>' + pastilleTypeHtml + 'Type (taille auto sur la carte)</label><select class="at-champ hc-f-type">' + TYPES_LIEUX.map(function (opt) { return '<option value="' + echapper(opt[0]) + '"' + ((l.type || "") === opt[0] ? ' selected' : '') + '>' + echapper(opt[1]) + '</option>'; }).join("") + '</select></div>' + // Sélecteur de type avec pastille couleur.
				'<div class="hc-champ"><label>État</label><select class="at-champ hc-f-etat-jeu">' + ETATS_JEU.map(function (opt) { return '<option value="' + echapper(opt[0]) + '"' + ((l.etat_jeu || "prevu") === opt[0] ? ' selected' : '') + '>' + echapper(opt[1]) + '</option>'; }).join("") + '</select></div>' + // Sélecteur fait / prévu / secret.
				'<div class="hc-champ"><label class="hc-case-coche"><input type="checkbox" class="hc-f-visible-joueur"' + (l.visible_joueur !== false ? ' checked' : '') + '> Visible sur la carte du joueur</label></div>' + // Case de visibilité en mode jeu.
				'<div class="hc-champ"><label>Lieu parent (pour intérieurs et secrets)</label><select class="at-champ hc-f-parent">' + // Sélecteur de parent.
				'<option value="">Aucun (lieu indépendant)</option>' + // Option sans parent.
				(etat.lieux || []).filter(function (autre) { return autre.id !== l.id; }).map(function (autre) { // Tous les autres lieux.
					return '<option value="' + echapper(autre.id) + '"' + (l.lieu_parent === autre.id ? ' selected' : '') + '>' + echapper(autre.nom) + '</option>'; // Option parent.
				}).join("") + '</select></div>' + // Fin sélecteur parent.
				'<div class="hc-champ"><label>Niveau d\'affichage (zoom)</label><select class="at-champ hc-f-niveau">' + // Sélecteur de niveau GTA.
				NIVEAUX_LIEUX.map(function (opt) { return '<option value="' + echapper(opt[0]) + '"' + ((l.niveau ? String(l.niveau) : "") === opt[0] ? ' selected' : '') + '>' + echapper(opt[1]) + '</option>'; }).join("") + // Options automatique, ville, village, petit.
				(l.niveau === 1 ? '<option value="1" selected>Toujours visible (niveau 1)</option>' : '') + // Préserve un niveau 1 éventuel venant du JSON.
				'</select></div>' + // Fin sélecteur de niveau.
				'<div class="hc-champ"><label>Rôle dans l\'histoire</label><input type="text" class="at-champ hc-f-role" value="' + echapper(l.role) + '"></div>' + // Champ rôle.
				'<div class="hc-champ"><label>Détails</label><textarea class="at-champ hc-f-details" rows="2">' + echapper(l.details) + '</textarea></div>' + // Champ détails.
				'<div class="hc-champ"><label>Quartiers (séparés par des virgules)</label><textarea class="at-champ hc-f-quartiers" rows="2">' + echapper((l.quartiers || []).join(", ")) + '</textarea></div>' + // Champ quartiers.
				'<div class="hc-champ"><label>PNJ présents (séparés par des virgules)</label><input type="text" class="at-champ hc-f-pnj" value="' + echapper((l.pnj || []).join(", ")) + '"></div>' + // Champ PNJ.
				'<div class="hc-champ"><label>Événements ici (un par ligne)</label>' + htmlLignes("evenements", l.evenements || [], "Ex : la fête des moissons, le soir") + '</div>' + // Événements, un par ligne.
				'<div class="hc-champ"><label>Mes idées de missions ici</label>' + htmlLignes("missions", ideesMissions(l), "Ex : retrouver la cloche volée") + '</div>' + // Idées à ajouter à l'histoire.
				'<div class="hc-champ"><label>Remarque pour Claude</label><textarea class="at-champ hc-f-remarque" rows="2">' + echapper(l.remarque) + '</textarea></div>' + // Champ remarque.
				(function () { // Bloc repliable des distances depuis ce lieu.
					const dists = calculerDistancesDepuis(etat, l.id); // Distances triées du plus proche au plus loin.
					const items = dists.map(function (d) { // Ligne pour chaque autre lieu.
						const modeTxt = d.parRoute ? "route" : "vol d'oiseau"; // Précise si relié par route.
						return '<li class="hc-dist-item" data-lieu-id="' + echapper(d.lieu.id) + '">' + // Élément cliquable.
							'<span>' + echapper(d.lieu.nom) + '</span>' + // Nom du lieu cible.
							'<span class="hc-dist-val">' + d.jours + ' j <small>(' + modeTxt + ')</small></span>' + // Distance en jours.
							'</li>'; // Fin ligne.
					}).join(""); // Assemble les lignes.
					return '<details class="hc-pli-fiche"><summary>Distances depuis ce lieu (' + dists.length + ')</summary>' + // Liste repliée par défaut.
						'<ul class="hc-dist-liste">' + (items || '<li class="at-doux">Aucun autre lieu.</li>') + '</ul></details>'; // Contenu trié.
				})() + // Fin bloc distances.
				'<div class="hc-retrait">' + // Zone d'effacement 2 clics.
				(enConfirm // Boutons selon confirmation.
					? '<button type="button" class="at-btn at-btn-danger hc-btn-conf-effacer">Confirmer l\'effacement</button><button type="button" class="at-btn hc-btn-ann-effacer">Annuler</button>' // 2e clic.
					: '<button type="button" class="at-btn at-btn-danger hc-btn-effacer">Effacer ce lieu</button>') + // 1er clic.
				'</div></div>'; // Fin fiche.

			function majChamp(sel, fn, libelle) { // Branche l'événement input sur un champ de la fiche.
				const el = zFiche.querySelector(sel); // Récupère le champ.
				if (!el) return; // Sort si absent.
				let champEnregistre = false; // Empile un seul cran pour toute la saisie dans ce champ.
				el.addEventListener("blur", function () { champEnregistre = false; }); // Réinitialise à la sortie du champ.
				el.addEventListener("input", function () { // À chaque frappe.
					if (!champEnregistre) { // Au premier caractère modifié.
						enregistrerAnnulation(copier(etat), libelle || "modification de fiche"); // Sauvegarde avant saisie.
						champEnregistre = true; // Évite de créer un cran par lettre tapée.
					} // Fin enregistrement unique.
					fn(this.value); // Applique la mise à jour.
					sauvegarder(); // Sauvegarde le brouillon.
					dessinerCollisions(); // Met à jour les collisions éventuelles.
					actualiserSvgApercu(); // Met à jour l'aperçu parchemin en direct.
					dessinerPied(); // Met à jour le résumé des changements.
				}); // Fin écouteur input.
			} // Fin majChamp.

			majChamp(".hc-f-nom", function (v) { // Met à jour le nom du lieu.
				l.nom = v; // Enregistre le nom.
				const caseDom = zPlateau.querySelector('.hc-case[data-id="' + l.id + '"] .hc-case-nom'); // Libellé sur la carte.
				if (caseDom) caseDom.textContent = v || "Sans nom"; // Met à jour en direct.
				const titreDom = zFiche.querySelector(".hc-fiche-tete strong"); // Titre de la fiche.
				if (titreDom) titreDom.textContent = v || "Sans nom"; // Met à jour en direct.
			}, "renommage de lieu"); // Fin nom.
			majChamp(".hc-f-surnom", function (v) { // Met à jour le surnom du lieu.
				l.surnom = v; // Enregistre le surnom.
				const caseEl = zPlateau.querySelector('.hc-case[data-id="' + l.id + '"]'); // Case sur la carte.
				if (caseEl) { // Met à jour ou crée/retire le surnom sous le nom.
					let surDom = caseEl.querySelector(".hc-case-surnom"); // Élément surnom existant.
					if (v) { // Si surnom non vide.
						if (!surDom) { // Crée l'élément s'il n'existait pas.
							surDom = document.createElement("span"); // Crée le span.
							surDom.className = "hc-case-surnom"; // Classe discrète.
							caseEl.appendChild(surDom); // Ajoute sous le nom.
						} // Fin création span.
						surDom.textContent = v; // Met à jour le texte.
					} else if (surDom) { // Si vidé.
						surDom.remove(); // Retire l'élément vide.
					} // Fin mise à jour case.
				} // Fin si case trouvée.
			}, "surnom de lieu"); // Fin surnom.
			const elRegion = zFiche.querySelector(".hc-f-region"); // Sélecteur de région du lieu.
			if (elRegion) elRegion.addEventListener("change", function () { // Met à jour la région du lieu.
				if (this.value === NOUVELLE_REGION_OPT) { // Si demande de nouvelle région.
					lancerCreationRegion("region", l.id); // Lance la création puis range ce lieu dedans.
					return; // Sort.
				} // Fin cas nouvelle région.
				enregistrerAnnulation(copier(etat), "région du lieu"); // Sauvegarde avant changement de région.
				l.region = this.value; // Enregistre la région choisie pour de bon.
				if (regionActive !== VUE_COMPLETE) regionActive = (l.region || "").trim() || REGION_VIDE; // Suit le lieu si vue régionale.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerTout(); // Redessine onglets, plateau, aperçu et fiche.
				centrerSurRegion(); // Centre la caméra.
			}); // Fin change région.
			const elType = zFiche.querySelector(".hc-f-type"); // Sélecteur de type du lieu.
			if (elType) elType.addEventListener("change", function () { // Met à jour type, taille auto, collisions et aperçu.
				enregistrerAnnulation(copier(etat), "type de lieu"); // Sauvegarde avant changement de type.
				l.type = this.value; // Enregistre le type.
				sauvegarder(); // Sauvegarde.
				dessinerCollisions(); // Recalcule les collisions avec la nouvelle taille.
				dessinerPlateau(); // Met à jour les classes taille/collision sur le plateau.
				actualiserSvgApercu(); // Redessine le lieu sur l'aperçu parchemin.
				dessinerPied(); // Met à jour les changements.
			}); // Fin change type.
			const elEtatJeu = zFiche.querySelector(".hc-f-etat-jeu"); // Sélecteur d'état fait / prévu / secret.
			if (elEtatJeu) elEtatJeu.addEventListener("change", function () { // Met à jour l'état du lieu.
				enregistrerAnnulation(copier(etat), "état du lieu"); // Sauvegarde avant changement d'état.
				l.etat_jeu = this.value; // Enregistre l'état choisi.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerPlateau(); // Met à jour le style sur le plateau éditeur.
				actualiserSvgApercu(); // Met à jour l'aperçu parchemin.
				dessinerPied(); // Met à jour le résumé des changements.
			}); // Fin change état.
			const elVisJoueur = zFiche.querySelector(".hc-f-visible-joueur"); // Case « Visible sur la carte du joueur ».
			if (elVisJoueur) elVisJoueur.addEventListener("change", function () { // Met à jour la visibilité en mode jeu.
				enregistrerAnnulation(copier(etat), "visibilité sur la carte du joueur"); // Sauvegarde avant modification.
				l.visible_joueur = Boolean(this.checked); // Enregistre le choix.
				sauvegarder(); // Sauvegarde le brouillon.
				actualiserSvgApercu(); // Met à jour l'aperçu parchemin en direct.
				dessinerPied(); // Met à jour le résumé des changements.
			}); // Fin change visibilité joueur.
			const elParent = zFiche.querySelector(".hc-f-parent"); // Sélecteur de lieu parent.
			if (elParent) elParent.addEventListener("change", function () { // Met à jour le lieu parent.
				enregistrerAnnulation(copier(etat), "lieu parent"); // Sauvegarde avant changement de parent.
				l.lieu_parent = this.value; // Enregistre l'id du parent.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerCollisions(); // Recalcule les collisions.
				dessinerPlateau(); // Met à jour les liens de rattachement sur le plateau.
				dessinerPied(); // Met à jour le résumé des changements.
			}); // Fin change parent.
			const elNiveau = zFiche.querySelector(".hc-f-niveau"); // Sélecteur de niveau d'affichage du lieu.
			if (elNiveau) elNiveau.addEventListener("change", function () { // Met à jour le niveau forcé ou repasse en automatique.
				enregistrerAnnulation(copier(etat), "niveau du lieu"); // Sauvegarde avant changement de niveau.
				const val = Number(this.value); // Convertit la valeur choisie en nombre.
				l.niveau = (val >= 1 && val <= 4) ? val : null; // Enregistre 1..4 ou null pour automatique.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerPlateau(); // Met à jour la visibilité sur le plateau éditeur.
				actualiserSvgApercu(); // Met à jour l'aperçu parchemin.
				dessinerPied(); // Met à jour le résumé des changements.
			}); // Fin change niveau.
			majChamp(".hc-f-role", function (v) { l.role = v; }); // Met à jour le rôle.
			majChamp(".hc-f-details", function (v) { l.details = v; }); // Met à jour les détails.
			majChamp(".hc-f-quartiers", function (v) { l.quartiers = texteVersListe(v); }); // Met à jour les quartiers.
			majChamp(".hc-f-pnj", function (v) { l.pnj = texteVersListe(v); }); // Met à jour les PNJ.
			majChamp(".hc-f-ambiance", function (v) { l.ambiance = v; }); // Met à jour l'ambiance.
			brancherHistoireLieu(l); // Branche les boutons de l'histoire.
			brancherOptionsLieu(l); // Branche le dessin, le danger, les routes et les listes.
			majChamp(".hc-f-remarque", function (v) { l.remarque = v; }); // Met à jour la remarque.

			zFiche.querySelectorAll(".hc-dist-item").forEach(function (el) { // Clic sur un lieu dans « Distances depuis ce lieu ».
				el.addEventListener("click", function () { // Ouvre le lieu cliqué.
					const cible = trouverLieu(etat, this.dataset.lieuId); // Cherche le lieu cible.
					if (!cible) return; // Sécurité.
					if (regionActive !== VUE_COMPLETE) regionActive = (cible.region || "").trim() || REGION_VIDE; // Suit sa région si vue régionale.
					selection = cible.id; // Sélectionne le lieu cible.
					selectionTrait = ""; // Désélectionne tout trait.
					dessinerTout(); // Redessine l'interface.
				}); // Fin clic distance.
			}); // Fin boucle distances.

			const bEff = zFiche.querySelector(".hc-btn-effacer"); // Bouton 1er clic effacer.
			if (bEff) bEff.addEventListener("click", function () { confirmLieuId = l.id; dessinerFiche(); }); // Passe en attente de 2e clic.
			const bAnn = zFiche.querySelector(".hc-btn-ann-effacer"); // Bouton annuler.
			if (bAnn) bAnn.addEventListener("click", function () { confirmLieuId = ""; dessinerFiche(); }); // Annule.
			const bConf = zFiche.querySelector(".hc-btn-conf-effacer"); // Bouton 2e clic confirmer.
			if (bConf) bConf.addEventListener("click", function () { // Supprime le lieu et ses traits.
				enregistrerAnnulation(copier(etat), "suppression de lieu"); // Sauvegarde l'état avant suppression pour ↩ Annuler.
				etat.lieux = etat.lieux.filter(function (x) { return x.id !== l.id; }); // Retire le lieu.
				etat.traits = etat.traits.filter(function (t) { return t.de !== l.id && t.vers !== l.id; }); // Retire les traits liés.
				confirmLieuId = ""; // Réinitialise la confirmation.
				selection = ""; // Efface la sélection.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerTout(); // Redessine toute l'interface.
			}); // Fin confirmation effacement.
			brancherFermetureFiche(); // Branche le bouton ✕ si plein écran.
		} // Fin dessinerFiche.

		function dessinerListes() { // Listes repliées des régions, lieux et traits + bouton Tout ouvrir.
			const regionsLi = (etat.regions || []).map(function (r) { // Ligne pour chaque région.
				const nb = lieuxDeRegion(r.nom).length; // Nombre de lieux dans la région.
				const iconeEau = estRegionEau(r) ? '🌊 ' : ''; // Icône d'eau pour les lacs et mers.
				return '<li class="hc-liste-item"><span><span class="hc-region-pastille" style="background:' + echapper(r.couleur) + '"></span>' + iconeEau + '<strong>' + echapper(r.nom) + '</strong>' + // Pastille, icône et nom.
					' <span class="at-doux">(' + nb + ' lieu(x) · ' + r.points.length + ' sommets)</span>' + // Compteurs.
					'</span><button type="button" class="at-btn hc-ouvrir-region" data-id="' + echapper(r.id) + '">Ouvrir</button></li>'; // Bouton ouvrir.
			}).join(""); // Assemble la liste des régions.

			const lieuxListe = etat.lieux.filter(lieuEstAffiche); // Lieux visibles selon le filtre unique.
			const lieuxLi = lieuxListe.map(function (l) { // Ligne pour chaque lieu affiché.
				return '<li class="hc-liste-item"><span><strong>' + echapper(l.nom) + '</strong>' + // Nom du lieu.
					(l.region ? ' <span class="at-doux">(' + echapper(l.region) + ')</span>' : '') + // Région éventuelle.
					'</span><button type="button" class="at-btn hc-ouvrir-lieu" data-id="' + echapper(l.id) + '">Ouvrir</button></li>'; // Bouton ouvrir.
			}).join(""); // Assemble la liste des lieux.

			const traitsListe = etat.traits.filter(traitEstAffiche); // Traits visibles selon le filtre unique.
			const traitsLi = traitsListe.map(function (t) { // Ligne pour chaque trait affiché.
				const lib = t.genre === "riviere"
					? ("🌊 Rivière (" + libelleLargeurRiviere(t.largeur) + ")")
					: ("━ " + infoImportanceRoute(t.importance).nom); // Libellé avec largeur ou importance.
				let desc = "à main levée"; // Description par défaut.
				if (t.mode === "cases") { // Si trait entre 2 lieux.
					const a = trouverLieu(etat, t.de); // Lieu de départ.
					const b = trouverLieu(etat, t.vers); // Lieu d'arrivée.
					desc = (a ? a.nom : t.de) + " ↔ " + (b ? b.nom : t.vers); // Noms reliés.
					if (t.genre === "route") { // Ajoute la distance pour les routes.
						const infoD = distanceRoute(etat, t); // Distance manuelle ou calculée.
						desc += " · " + infoD.jours + " j" + (infoD.manuelle ? " (manuelle)" : ""); // Précise la distance.
					} // Fin info distance.
				} // Fin test mode.
				const enConf = confirmTraitId === t.id; // État confirmation.
				const btns = enConf // Boutons d'action sur le trait.
					? '<button type="button" class="at-btn at-btn-danger hc-conf-trait" data-id="' + echapper(t.id) + '">Confirmer</button><button type="button" class="at-btn hc-ann-trait">Annuler</button>' // 2e clic.
					: '<button type="button" class="at-btn hc-ouvrir-trait" data-id="' + echapper(t.id) + '">Modifier</button> <button type="button" class="at-btn hc-eff-trait" data-id="' + echapper(t.id) + '">Effacer</button>'; // Modifier ou 1er clic effacer.
				return '<li class="hc-liste-item"><span>' + lib + ' · ' + echapper(desc) + '</span><span>' + btns + '</span></li>'; // Ligne du trait.
			}).join(""); // Assemble la liste des traits.

			zListes.innerHTML = '<div class="hc-listes-tete"><button type="button" class="at-btn hc-btn-tout">Tout ouvrir</button></div>' + // Bouton Tout ouvrir.
				'<details class="hc-pli"><summary>Régions (' + (etat.regions || []).length + ')</summary><ul class="hc-liste-items">' + (regionsLi || '<li class="at-doux">Aucune région.</li>') + '</ul></details>' + // Pli régions.
				'<details class="hc-pli"><summary>Liste complète des lieux (' + lieuxListe.length + ')</summary><ul class="hc-liste-items">' + (lieuxLi || '<li class="at-doux">Aucun lieu.</li>') + '</ul></details>' + // Pli lieux.
				'<details class="hc-pli"><summary>Routes et rivières tracées (' + traitsListe.length + ')</summary><ul class="hc-liste-items">' + (traitsLi || '<li class="at-doux">Aucun trait tracé.</li>') + '</ul></details>'; // Pli traits.

			zListes.querySelectorAll(".hc-ouvrir-region").forEach(function (b) { // Clic sur Ouvrir une région.
				b.addEventListener("click", function () { // Ouvre la fiche de la région.
					const r = trouverRegion(this.dataset.id); // Trouve la région.
					if (!r) return; // Sécurité.
					selectionRegion = r.id; // Sélectionne la région.
					selection = ""; // Désélectionne le lieu.
					selectionTrait = ""; // Désélectionne le trait.
					dessinerTout(); // Redessine.
					centrerSurRegion(); // Centre la caméra.
					if (zFiche.scrollIntoView) zFiche.scrollIntoView({ behavior: "smooth", block: "nearest" }); // Montre la fiche.
				}); // Fin clic ouvrir région.
			}); // Fin boucle ouvrir région.

			const btnTout = zListes.querySelector(".hc-btn-tout"); // Bouton Tout ouvrir / Tout fermer.
			btnTout.addEventListener("click", function () { // Au clic.
				const plis = zListes.querySelectorAll("details.hc-pli"); // Tous les blocs repliables.
				const ouvrir = Array.from(plis).some(function (p) { return !p.open; }); // Ouvre si au moins un est fermé.
				plis.forEach(function (p) { p.open = ouvrir; }); // Applique à tous.
				btnTout.textContent = ouvrir ? "Tout fermer" : "Tout ouvrir"; // Met à jour le texte.
			}); // Fin clic Tout ouvrir.

			zListes.querySelectorAll(".hc-ouvrir-lieu").forEach(function (b) { // Clic sur Ouvrir un lieu.
				b.addEventListener("click", function () { // Ouvre la fiche du lieu (et sa région sauf si déjà en carte complète).
					const l = trouverLieu(etat, this.dataset.id); // Trouve le lieu.
					if (!l) return; // Sécurité.
					if (regionActive !== VUE_COMPLETE) regionActive = (l.region || "").trim() || REGION_VIDE; // Active sa région.
					selection = l.id; // Sélectionne le lieu.
					selectionTrait = ""; // Désélectionne tout trait.
					dessinerTout(); // Redessine.
					centrerSurRegion(); // Centre la caméra.
					if (zFiche.scrollIntoView) zFiche.scrollIntoView({ behavior: "smooth", block: "nearest" }); // Montre la fiche.
				}); // Fin clic ouvrir lieu.
			}); // Fin boucle ouvrir lieu.

			zListes.querySelectorAll(".hc-ouvrir-trait").forEach(function (b) { // Clic sur Modifier un trait.
				b.addEventListener("click", function () { // Ouvre la fiche du trait.
					selectionTrait = this.dataset.id; // Sélectionne le trait.
					selection = ""; // Désélectionne le lieu.
					dessinerPlateau(); // Met en surbrillance.
					dessinerFiche(); // Affiche la fiche du trait.
					if (zFiche.scrollIntoView) zFiche.scrollIntoView({ behavior: "smooth", block: "nearest" }); // Montre la fiche.
				}); // Fin clic modifier trait.
			}); // Fin boucle modifier trait.

			zListes.querySelectorAll(".hc-eff-trait").forEach(function (b) { // 1er clic effacer trait.
				b.addEventListener("click", function () { confirmTraitId = this.dataset.id; dessinerListes(); }); // Demande confirmation.
			}); // Fin boucle effacer trait.
			zListes.querySelectorAll(".hc-ann-trait").forEach(function (b) { // Annulation effacement trait.
				b.addEventListener("click", function () { confirmTraitId = ""; dessinerListes(); }); // Annule.
			}); // Fin boucle annuler trait.
			zListes.querySelectorAll(".hc-conf-trait").forEach(function (b) { // 2e clic confirmer effacement trait.
				b.addEventListener("click", function () { // Supprime le trait.
					const tid = this.dataset.id; // Id du trait.
					enregistrerAnnulation(copier(etat), "suppression de tracé"); // Sauvegarde avant suppression du trait.
					etat.traits = etat.traits.filter(function (t) { return t.id !== tid; }); // Retire le trait.
					if (selectionTrait === tid) selectionTrait = ""; // Nettoie la sélection si besoin.
					confirmTraitId = ""; // Réinitialise.
					sauvegarder(); // Sauvegarde le brouillon.
					dessinerTout(); // Redessine tout.
				}); // Fin clic confirmer.
			}); // Fin boucle confirmer trait.
		} // Fin dessinerListes.

		function annulerModifications() { // Restaure l'état de base (partagé pied de page et menu plein écran).
			if (envoiEnCours) return; // Bloque pendant un envoi.
			if (glissementEnCours) glissementEnCours.annuler(); // Annule tout glissement en cours.
			etat = copier(base); // Rejette toutes les modifications locales.
			historiqueAnnulation = []; // Vide la pile d'annulation.
			traceRegionEnCours = []; // Vide un éventuel tracé de région en cours.
			selectionRegion = ""; // Désélectionne toute région.
			selectionTrait = ""; // Désélectionne tout trait.
			selection = ""; // Réinitialise la sélection.
			ecrireBrouillon([]); // Efface le brouillon localStorage.
			messageStatut = ""; // Efface le statut.
			typeStatut = ""; // Efface la classe de statut.
			dessinerTout(); // Redessine tout.
			centrerSurRegion(); // Recentre la caméra.
		} // Fin annulerModifications.

		function envoyerModifications() { // Envoie les opérations à Claude (partagé pied de page et menu plein écran).
			const opsAEnvoyer = calculerOps(base, etat); // Recalcule les opérations.
			if (opsAEnvoyer.length === 0 || envoiEnCours) return; // Rien à envoyer.
			if (!envoyerFn) { // Si aucun callback d'envoi fourni.
				messageStatut = "Enregistrement indisponible ici : tes changements sont gardés dans ce navigateur."; // Message d'info.
				typeStatut = "rh-err"; // Style erreur.
				dessinerPied(); // Met à jour le pied.
				if (pleinEcran && menuOuvert) dessinerMenuPleinEcran(); // Met à jour le menu plein écran.
				return; // Sort.
			} // Fin test envoyerFn.
			envoiEnCours = true; // Verrouille pendant l'envoi.
			messageStatut = "Envoi en cours…"; // Message d'attente.
			typeStatut = ""; // Pas de couleur spéciale.
			dessinerPied(); // Affiche le statut.
			if (pleinEcran && menuOuvert) dessinerMenuPleinEcran(); // Affiche le statut dans le menu.
			Promise.resolve(envoyerFn(opsAEnvoyer)).then(function () { // Envoi réussi.
				envoiEnCours = false; // Déverrouille.
				appliquerOpsSurDonnees(base, opsAEnvoyer); // Intègre dans la base locale.
				etat = copier(base); // Aligne l'état sur la base.
				ecrireBrouillon([]); // Efface le brouillon.
				messageStatut = "✓ Envoyé : Claude l'appliquera à sa prochaine séance."; // Message succès.
				typeStatut = "rh-ok"; // Style succès.
				dessinerTout(); // Redessine tout.
			}).catch(function () { // Envoi échoué.
				envoiEnCours = false; // Déverrouille.
				messageStatut = "Envoi impossible : tes changements sont gardés ici sans rien perdre, réessaie plus tard."; // Message d'erreur rassurant.
				typeStatut = "rh-err"; // Style erreur.
				dessinerPied(); // Affiche le statut.
				if (pleinEcran && menuOuvert) dessinerMenuPleinEcran(); // Affiche l'erreur dans le menu.
			}); // Fin promesse.
		} // Fin envoyerModifications.

		function dessinerPied() { // Pied identique à La route de l'histoire : changements, Envoyer, Tout annuler.
			const ops = calculerOps(base, etat); // Calcule les opérations en attente.
			const phrases = ops.map(function (o) { return o.dit; }).filter(Boolean); // Phrases descriptives.
			const nb = ops.length; // Nombre de changements.
			const texteNb = nb === 0 ? "Aucun changement" : (nb === 1 ? "1 changement" : nb + " changements"); // Libellé compteur.
			const listeHtml = phrases.length // Liste HTML des changements.
				? '<ul class="rh-liste-changements">' + phrases.map(function (c) { return '<li>' + echapper(c) + '</li>'; }).join("") + '</ul>' // Liste à puces.
				: '<div class="at-doux">Déplace une case, modifie une région ou trace une route/rivière pour voir les changements ici.</div>'; // Message vide.
			const desactive = (nb === 0 || envoiEnCours) ? " disabled" : ""; // Désactive les boutons si rien à envoyer.

			zPied.innerHTML = '<div class="rh-pied">' + // Conteneur pied de page.
				'<div class="rh-pied-haut"><strong style="font-size:16px">' + texteNb + '</strong>' + // Compteur.
				'<div class="rh-pied-actions">' + // Boutons d'action.
				'<button type="button" class="at-btn at-btn-or hc-btn-envoyer"' + desactive + '>Envoyer à Claude</button>' + // Bouton envoyer.
				'</div></div>' + listeHtml + // Liste des changements.
				'<div class="rh-statut' + (typeStatut ? ' ' + typeStatut : '') + '" aria-live="polite">' + echapper(messageStatut) + '</div>' + // Statut d'envoi.
				'</div>'; // Fin pied.

			const bEnv = zPied.querySelector(".hc-btn-envoyer"); // Bouton Envoyer à Claude.
			if (bEnv) bEnv.addEventListener("click", envoyerModifications); // Branche l'envoi.
		} // Fin dessinerPied.

		function dessinerMenuPleinEcran() { // Remplit le menu gauche ☰ en mode plein écran.
			if (!zMenuPe || !pleinEcran || !menuOuvert) { // Vide si fermé ou hors plein écran.
				if (zMenuPe) zMenuPe.innerHTML = ""; // Nettoie le contenu.
				return; // Sort.
			} // Fin test ouverture.
			assurerRegionValide(); // Vérifie la région active.
			const regs = listeRegions(); // Régions disponibles.
			const ops = calculerOps(base, etat); // Changements en attente.
			const nb = ops.length; // Nombre de changements.
			const desactive = (nb === 0 || envoiEnCours) ? " disabled" : ""; // Désactive si rien à envoyer.
			const lieuSel = trouverLieu(etat, selection); // Lieu actuellement sélectionné.

			const ongletsHtml = '<button type="button" class="hc-region-onglet" data-pe-region="' + VUE_COMPLETE + '" aria-selected="' + (regionActive === VUE_COMPLETE) + '">🌍 Toute la carte (' + lieuxDeRegion(VUE_COMPLETE).length + ')</button>' + // Onglet complet.
				regs.map(function (r) { // Onglets des régions.
					const regObj = trouverRegionParNom(r); // Cherche la couleur et le type de la région.
					const pastille = regObj ? '<span class="hc-region-pastille" style="background:' + echapper(regObj.couleur) + '"></span>' : ''; // Pastille couleur.
					const iconeEau = estRegionEau(regObj) ? '🌊 ' : ''; // Icône d'eau pour les lacs et mers.
					return '<button type="button" class="hc-region-onglet" data-pe-region="' + echapper(r) + '" aria-selected="' + (r === regionActive) + '">' + pastille + iconeEau + echapper(libelleRegion(r)) + ' (' + lieuxDeRegion(r).length + ')</button>'; // Bouton région.
				}).join(""); // Assemble les onglets.

			const outilsBtns = [ // Outils d'édition disponibles.
				["deplacer", "✋ Déplacer"], // Déplacer caméra, lieux et sommets.
				["route_cases", "━ Route"], // Route entre 2 lieux.
				["riviere_cases", "〰 Rivière"], // Rivière entre 2 lieux.
				["route_libre", "✏ Route libre"], // Route dessinée.
				["riviere_libre", "🌊 Rivière libre"] // Rivière dessinée.
			].map(function (b) { // Génère les boutons outils.
				return '<button type="button" class="at-btn" data-pe-mode="' + b[0] + '" aria-pressed="' + (mode === b[0]) + '">' + b[1] + '</button>'; // Bouton outil.
			}).join(""); // Assemble les outils.

			let distHtml = '<div class="at-doux">Sélectionne un lieu pour voir ses distances.</div>'; // Texte par défaut.
			if (lieuSel) { // Si un lieu est sélectionné.
				const dists = calculerDistancesDepuis(etat, lieuSel.id).filter(function (d) { return lieuEstAffiche(d.lieu); }); // Distances triées vers les lieux affichés.
				const items = dists.map(function (d) { // Ligne pour chaque autre lieu.
					return '<li class="hc-dist-item" data-pe-dist-id="' + echapper(d.lieu.id) + '">' + // Élément cliquable.
						'<span>' + echapper(d.lieu.nom) + '</span>' + // Nom cible.
						'<span class="hc-dist-val">' + d.jours + ' j <small>(' + (d.parRoute ? "route" : "vol d'oiseau") + ')</small></span>' + // Valeur.
						'</li>'; // Fin ligne.
				}).join(""); // Assemble les distances.
				distHtml = '<details class="hc-pli-fiche"><summary>Distances de ' + echapper(lieuSel.nom) + ' (' + dists.length + ')</summary>' + // Liste repliée.
					'<ul class="hc-dist-liste">' + (items || '<li class="at-doux">Aucun autre lieu.</li>') + '</ul></details>'; // Contenu.
			} // Fin bloc distances.

			const estModeModification = modeEdition; // Indique si le mode Modification est actif (false = Aperçu lecture seule).
			const annulerDesactive = historiqueAnnulation.length === 0 ? " disabled" : ""; // Désactive ↩ Annuler s'il n'y a pas d'action récente.
			const typesAffiches = {}; // Types présents parmi les lieux actuellement affichés.
			etat.lieux.filter(lieuEstAffiche).forEach(function (l) { typesAffiches[devinerTypeLieu(l)] = true; }); // Recense les types affichés.
			const blocOutilsHtml = estModeModification // Les outils d'édition et le filtre ne s'affichent qu'en mode Modification.
				? '<div class="hc-pe-sec"><span class="hc-pe-titre">Outils et filtre</span>' + // Section outils.
				  '<div class="hc-pe-rangee">' + // Bouton nouveau lieu + annuler + outils.
				  '<button type="button" class="at-btn at-btn-or hc-pe-nouveau-lieu">' + (ajoutOuvert ? "Fermer l'ajout" : "+ Nouveau lieu") + '</button>' + // Nouveau lieu.
				  '<button type="button" class="at-btn hc-pe-annuler-action"' + annulerDesactive + '>↩ Annuler la dernière modification</button>' + // Annule le dernier déplacement ou tracé.
				  outilsBtns + // Modes route / rivière / déplacer.
				  '</div>' + // Fin rangée outils.
				  '<div class="hc-pe-rangee"><label class="hc-pe-filtre-lbl">Filtrer :</label>' + htmlSelectFiltre() + '</div>' + // Liste déroulante de filtre.
				  '<div class="hc-pe-legende" aria-label="Légende des états"><span>● Fait</span><span>○ Prévu</span><span>★ Secret</span><span>▫ Intérieur</span><span>◌ Caché au joueur</span><span>+3 Lieux rangés dedans</span></div>' + // Petite légende éditeur.
				  '<details class="hc-pli-fiche hc-pli-decors"' + (plisOuverts.decors ? ' open' : '') + '><summary>🐉 Décors, textes et idées à poser</summary>' + htmlPaletteDecors("data-decor-ajout", "") + '</details>' + // Décors libres.
				  '<details class="hc-pli-fiche hc-pli-types"><summary>Catégories, couleurs &amp; mode jeu</summary>' + // Panneau des types visibles et couleurs personnalisables.
				  '<div class="hc-types-liste">' + TYPES_LIEUX.filter(function (opt) { return opt[0] !== ""; }).map(function (opt) { // Liste chaque catégorie.
					const tid = opt[0]; // Identifiant du type.
					const coche = estTypeVisibleModeJeu(etat, tid) ? ' checked' : ''; // État coché courant.
					const coul = couleurTypeLieu(etat, tid); // Couleur active du type.
					return '<div class="hc-type-ligne">' + // Ligne sélecteur couleur + visibilité mode jeu.
						'<input type="color" class="hc-type-couleur" data-type-couleur="' + echapper(tid) + '" value="' + echapper(coul) + '" aria-label="Couleur ' + echapper(opt[1]) + '" title="Changer la couleur de ce type">' + // Sélecteur couleur du type.
						'<label class="hc-type-coche"><input type="checkbox" data-type-visible="' + echapper(tid) + '"' + coche + '> ' + echapper(opt[1]) + '</label>' + // Case à cocher mode jeu.
						'</div>'; // Fin ligne type.
				  }).join("") + '</div>' + // Fin grille types.
				  '<div class="hc-types-actions"><button type="button" class="at-btn hc-btn-reset-couleurs">Remettre les couleurs d\'origine</button></div>' + // Bouton réinitialisation couleurs.
				  '</details>' + // Fin panneau catégories.
				  (ajoutOuvert ? '<div class="hc-pe-ajout-zone">' + htmlFormulaireAjout() + '</div>' : '') + // Formulaire ajout si ouvert.
				  '<div class="at-doux">' + echapper(libelleMode()) + '</div>' + // Aide du mode actif.
				  '</div>' // Fin section outils.
				: '<div class="hc-pe-sec"><details class="hc-pli-fiche hc-pli-legende-types"><summary>Légende des types</summary>' + // Légende des couleurs en mode Aperçu.
				  '<div class="hc-types-liste">' + TYPES_LIEUX.filter(function (opt) { return opt[0] !== "" && typesAffiches[opt[0]]; }).map(function (opt) { // Liste uniquement les catégories des lieux affichés.
					const tid = opt[0]; // Identifiant du type.
					const coul = couleurTypeLieu(etat, tid); // Couleur active du type.
					const bord = assombrirCouleur(coul, 0.38); // Bordure assombrie du type.
					return '<div class="hc-type-ligne"><span class="hc-type-pastille" style="background:' + echapper(coul) + ';border-color:' + echapper(bord) + '"></span><span>' + echapper(opt[1]) + '</span></div>'; // Pastille et nom du type.
				  }).join("") + '</div></details></div>'; // Fin légende aperçu.

			const gestionRegionsHtml = estModeModification ? ( // Panneau complet de gestion des régions en mode modification.
				'<div class="hc-pe-rangee">' + // Boutons de création toujours visibles en haut.
				'<button type="button" class="at-btn at-btn-or hc-pe-reg-nouvelle" aria-pressed="' + (mode === "region" && typeNouvelleRegion !== "eau") + '">+ Nouvelle région</button>' + // Tracé coins.
				'<button type="button" class="at-btn hc-pe-reg-rect" aria-pressed="' + (mode === "region_rect") + '">▭ Rectangle rapide</button>' + // Tracé rectangle.
				'<button type="button" class="at-btn hc-pe-reg-eau" aria-pressed="' + (mode === "region" && typeNouvelleRegion === "eau") + '">🌊 + Étendue d\'eau</button>' + // Tracé lac/mer.
				'</div>' + // Fin boutons création.
				'<div class="hc-pe-reg-liste">' + // Liste des régions gérables.
				(etat.regions || []).map(function (r) { // Carte pour chaque région.
					const nbLieux = lieuxDeRegion(r.nom).length; // Nombre de lieux dedans.
					const enConfirm = confirmRegionId === r.id; // Attente 2e clic effacer.
					const iconeEau = estRegionEau(r) ? '<span class="hc-region-icone-eau" title="Étendue d\'eau">🌊</span>' : ''; // Icône d'eau dans le panneau.
					const couleursHtml = COULEURS_REGIONS.map(function (c) { // Pastilles de couleurs.
						return '<button type="button" class="hc-reg-couleur-btn" data-pe-reg-coul="' + echapper(c) + '" data-region-id="' + echapper(r.id) + '" aria-pressed="' + (r.couleur.toLowerCase() === c.toLowerCase()) + '" style="background:' + echapper(c) + '" title="' + echapper(c) + '"></button>'; // Pastille.
					}).join(""); // Assemble les pastilles.
					return '<div class="hc-pe-reg-carte' + (selectionRegion === r.id ? ' hc-pe-reg-sel' : '') + (estRegionEau(r) ? ' hc-pe-reg-eau-carte' : '') + '">' + // Carte région.
						'<div class="hc-pe-reg-tete">' + // En-tête : pastille, icône eau, nom, compteur.
						'<span class="hc-region-pastille" style="background:' + echapper(r.couleur) + '"></span>' + // Pastille.
						iconeEau + // Icône eau éventuelle.
						'<input type="text" class="at-champ hc-pe-reg-nom" data-region-id="' + echapper(r.id) + '" value="' + echapper(r.nom) + '" aria-label="Nom de la région">' + // Champ renommer.
						'<span class="hc-coords">' + nbLieux + ' lieu(x)</span>' + // Compteur de lieux.
						'</div>' + // Fin en-tête.
						'<div class="hc-reg-couleurs">' + couleursHtml + '</div>' + // Choix de couleur.
						'<div class="hc-pe-rangee">' + // Actions sur la région.
						'<button type="button" class="at-btn hc-pe-reg-forme" data-region-id="' + echapper(r.id) + '" aria-pressed="' + (selectionRegion === r.id) + '">Modifier la forme</button>' + // Éditer sommets/bords.
						'<button type="button" class="at-btn hc-pe-reg-centrer" data-region-id="' + echapper(r.id) + '">Centrer dessus</button>' + // Centrer caméra.
						(enConfirm // Bouton effacer en 2 clics (sans confirm()).
							? '<button type="button" class="at-btn at-btn-danger hc-pe-reg-conf-eff" data-region-id="' + echapper(r.id) + '">Confirmer</button><button type="button" class="at-btn hc-pe-reg-ann-eff">Annuler</button>' // 2e clic.
							: '<button type="button" class="at-btn at-btn-danger hc-pe-reg-eff" data-region-id="' + echapper(r.id) + '">Effacer</button>') + // 1er clic.
						'</div></div>'; // Fin carte région.
				}).join("") + // Fin liste régions.
				'<div class="hc-pe-reg-carte' + (selectionRegion === ID_CONTOUR ? ' hc-pe-reg-sel' : '') + '">' + // Carte spéciale Contour du monde.
				'<div class="hc-pe-reg-tete"><strong>🌊 Contour du monde</strong><span class="hc-coords">' + (etat.contour ? etat.contour.length : 0) + ' sommets</span></div>' + // En-tête contour.
				'<div class="hc-pe-rangee">' + // Actions contour.
				'<button type="button" class="at-btn hc-pe-reg-forme" data-region-id="' + ID_CONTOUR + '" aria-pressed="' + (selectionRegion === ID_CONTOUR) + '">Modifier la forme</button>' + // Éditer contour.
				'<button type="button" class="at-btn hc-pe-reg-centrer" data-region-id="' + ID_CONTOUR + '">Centrer dessus</button>' + // Centrer sur contour.
				'</div></div>' + // Fin carte contour.
				'</div>' // Fin liste régions.
			) : ''; // Pas de gestion d'édition en mode jeu.

			const blocEnregistrementHtml = estModeModification // Section d'enregistrement visible uniquement en mode Modification.
				? '<div class="hc-pe-sec"><span class="hc-pe-titre">Enregistrement (' + nb + ')</span>' + // Envoyer à Claude.
				  '<div class="hc-pe-rangee">' + // Bouton d'envoi.
				  '<button type="button" class="at-btn at-btn-or hc-pe-envoyer"' + desactive + '>Envoyer à Claude</button>' + // Envoyer.
				  '</div>' + // Fin rangée envoi.
				  (messageStatut ? '<div class="rh-statut' + (typeStatut ? ' ' + typeStatut : '') + '">' + echapper(messageStatut) + '</div>' : '') + // Statut.
				  '</div>' // Fin section envoi.
				: ''; // Aucun bouton d'enregistrement visible en mode Aperçu.

			zMenuPe.innerHTML = // Construit les sections du menu gauche.
				'<div class="hc-pe-sec">' + // Action quitter plein écran.
				'<div class="hc-pe-rangee">' + // Rangée action principale.
				'<button type="button" class="at-btn hc-pe-quitter">✕ Quitter le plein écran</button>' + // Quitter plein écran.
				'</div></div>' + // Fin section quitter.
				'<div class="hc-pe-sec"><span class="hc-pe-titre">Mode</span>' + // Grand interrupteur Aperçu / Modification en haut du menu.
				'<div class="hc-pe-switch-mode">' + // Deux grands boutons côte à côte.
				'<button type="button" class="at-btn hc-pe-switch-edition" data-pe-edition="0" aria-pressed="' + (!modeEdition) + '">👁️ Aperçu</button>' + // Lecture seule par défaut.
				'<button type="button" class="at-btn hc-pe-switch-edition" data-pe-edition="1" aria-pressed="' + modeEdition + '">✏️ Modification</button>' + // Mode modification volontaire.
				'</div></div>' + // Fin interrupteur mode.
				'<div class="hc-pe-sec"><span class="hc-pe-titre">Affichage</span>' + // Choix d'affichage combinable avec Aperçu ou Modification.
				'<div class="hc-pe-rangee hc-pe-modes">' + // Deux boutons côte à côte pour la vue.
				'<button type="button" class="at-btn hc-pe-mode-carte" data-pe-vue="editeur" aria-pressed="' + (pleinEcranVue === "editeur") + '">🗺️ Carte de travail</button>' + // Vue carte de travail.
				'<button type="button" class="at-btn hc-pe-mode-carte" data-pe-vue="apercu" aria-pressed="' + (pleinEcranVue === "apercu") + '">📜 Mode jeu</button>' + // Vue parchemin.
				'</div><label class="hc-pe-filtre-lbl">📖 Trajet de l\'histoire<select class="at-champ hc-pe-trajet">' + // Choix du trajet montré.
				[["", "Caché"], ["tout", "Toute l'histoire"]].concat(histoire.actes.map(function (a) { return [a.cle, a.titre || a.nom || a.cle]; })).map(function (o) { return '<option value="' + echapper(o[0]) + '"' + (acteTrajet === o[0] ? ' selected' : '') + '>' + echapper(o[1]) + '</option>'; }).join("") + // Un choix par acte.
				'</select></label></div>' + // Fin section affichage.
				'<div class="hc-pe-sec"><span class="hc-pe-titre">Zoom et caméra</span>' + // Zoom + / −.
				'<div class="hc-pe-rangee">' + // Rangée zoom.
				'<button type="button" class="hc-pe-zoom-moins">−</button>' + // Dézoomer.
				'<span class="hc-zoom-val">' + Math.round(camZoom * 100) + '%</span>' + // Valeur zoom.
				'<button type="button" class="hc-pe-zoom-plus">+</button>' + // Zoomer.
				'<button type="button" class="at-btn hc-pe-centrer">Centrer</button>' + // Centrer.
				'</div></div>' + // Fin section zoom.
				blocOutilsHtml + // Section outils (uniquement en mode Modification).
				'<div class="hc-pe-sec"><span class="hc-pe-titre">Régions</span>' + // Gestion des régions (Modification) + vue active.
				gestionRegionsHtml + // Boutons création + liste éditable en mode Modification.
				'<div class="hc-pe-rangee">' + ongletsHtml + '</div></div>' + // Fin section régions.
				'<div class="hc-pe-sec"><span class="hc-pe-titre">Distances du lieu</span>' + distHtml + '</div>' + // Distances du lieu.
				blocEnregistrementHtml; // Section enregistrement (uniquement en mode Modification).

			zMenuPe.querySelector(".hc-pe-trajet").addEventListener("change", function () { // Trajet choisi.
				acteTrajet = this.value; // Retient le choix.
				dessinerPlateau(); // Met à jour la carte de travail.
				actualiserSvgApercu(); // Met à jour le parchemin.
			}); // Fin trajet.
			zMenuPe.querySelectorAll("[data-decor-ajout]").forEach(function (b) { b.addEventListener("click", function () { ajouterDecor(b.dataset.decorAjout); }); }); // Pose un décor.
			const pliDecors = zMenuPe.querySelector(".hc-pli-decors"); // Partie des décors.
			if (pliDecors) pliDecors.addEventListener("toggle", function () { plisOuverts.decors = pliDecors.open; }); // Retient si elle est ouverte.
			const bQuit = zMenuPe.querySelector(".hc-pe-quitter"); // Bouton quitter plein écran.
			if (bQuit) bQuit.addEventListener("click", quitterPleinEcran); // Quitte le plein écran.
			zMenuPe.querySelectorAll(".hc-pe-switch-edition").forEach(function (b) { // Grand interrupteur Aperçu / Modification.
				b.addEventListener("click", function () { // Bascule entre lecture seule et modification.
					definirModeEdition(this.dataset.peEdition === "1"); // Applique le mode choisi.
				}); // Fin clic interrupteur.
			}); // Fin boucle interrupteur.
			zMenuPe.querySelectorAll(".hc-pe-mode-carte").forEach(function (b) { // Boutons Carte de travail / Mode jeu.
				b.addEventListener("click", function () { // Change l'affichage sans perdre le mode Aperçu/Modification.
					const cibleVue = this.dataset.peVue === "apercu" ? "apercu" : "editeur"; // Vue demandée.
					if (cibleVue === pleinEcranVue) return; // Déjà dans cette vue.
					pleinEcranVue = cibleVue; // Met à jour l'affichage actif.
					if (cibleVue === "apercu") { // En passant en Mode jeu, aucun lieu n'est entouré de rouge tant qu'on n'a pas cliqué dessus.
						selection = ""; // Efface la sélection de lieu héritée.
						panneauDroitOuvert = false; // Referme la fiche latérale éventuelle.
					} // Fin nettoyage sélection Mode jeu.
					synchroniserClassesPleinEcran(); // Bascule l'affichage plein écran.
					actualiserSvgApercu(); // Rafraîchit le parchemin sans anneau rouge initial.
					centrerSurRegion(); // Recentre et ajuste le zoom pour la vue choisie.
					dessinerFiche(); // Met à jour la fiche.
					dessinerMenuPleinEcran(); // Met à jour le menu.
				}); // Fin clic affichage.
			}); // Fin boucle affichages.
			const bZm = zMenuPe.querySelector(".hc-pe-zoom-moins"); // Bouton −.
			if (bZm) bZm.addEventListener("click", function () { zoomerSurPoint(camZoom / ZOOM_PAS, null, null, tableauActif()); }); // Dézoome.
			const bZp = zMenuPe.querySelector(".hc-pe-zoom-plus"); // Bouton +.
			if (bZp) bZp.addEventListener("click", function () { zoomerSurPoint(camZoom * ZOOM_PAS, null, null, tableauActif()); }); // Zoome.
			const bCtr = zMenuPe.querySelector(".hc-pe-centrer"); // Bouton centrer.
			if (bCtr) bCtr.addEventListener("click", centrerSurRegion); // Centre la caméra.
			const bNouveau = zMenuPe.querySelector(".hc-pe-nouveau-lieu"); // Bouton + Nouveau lieu.
			if (bNouveau) bNouveau.addEventListener("click", function () { // Ouvre/ferme le formulaire d'ajout.
				ajoutOuvert = !ajoutOuvert; // Bascule le tiroir.
				dessinerMenuPleinEcran(); // Redessine le menu.
			}); // Fin clic nouveau lieu.
			const bAnnAction = zMenuPe.querySelector(".hc-pe-annuler-action"); // Bouton ↩ Annuler dans le menu.
			if (bAnnAction) bAnnAction.addEventListener("click", annulerDerniereAction); // Annule le dernier déplacement ou tracé.
			if (ajoutOuvert) brancherFormulaireAjout(zMenuPe.querySelector(".hc-pe-ajout-zone")); // Branche le formulaire s'il est ouvert.
			zMenuPe.querySelectorAll("[data-pe-mode]").forEach(function (b) { // Branche les outils.
				b.addEventListener("click", function () { // Au clic sur un outil.
					mode = this.dataset.peMode; // Active le mode.
					departTrait = ""; // Réinitialise le départ d'un trait.
					if (mode !== "region") traceRegionEnCours = []; // Nettoie un tracé non terminé.
					if ((mode === "route_libre" || mode === "riviere_libre") && pleinEcranVue === "apercu") { // Le tracé libre utilise la carte de travail.
						pleinEcranVue = "editeur"; // Passe en vue carte de travail.
						synchroniserClassesPleinEcran(); // Met à jour CSS.
					} // Fin bascule carte de travail pour tracé libre.
					dessinerOutils(); // Met à jour la barre normale.
					dessinerPlateau(); // Met à jour le plateau.
					dessinerMenuPleinEcran(); // Met à jour le menu.
				}); // Fin clic outil.
			}); // Fin boucle outils.
			const selFiltrePe = zMenuPe.querySelector(".hc-filtre-type"); // Liste déroulante de filtre.
			if (selFiltrePe) selFiltrePe.addEventListener("change", function () { // Au changement de filtre.
				if (this.value === NOUVELLE_REGION_OPT) { // Si Nouvelle région demandée depuis la liste.
					this.value = filtreType; // Restaure la sélection précédente.
					lancerCreationRegion("region", ""); // Lance le tracé de région tout de suite.
					return; // Sort.
				} // Fin cas nouvelle région.
				filtreType = this.value; // Applique le filtre choisi.
				dessinerPlateau(); // Met à jour les lieux atténués sur le plateau.
			}); // Fin change filtre menu.
			zMenuPe.querySelectorAll("[data-type-visible]").forEach(function (chk) { // Cases « Visible en mode jeu » par catégorie.
				chk.addEventListener("change", function () { // Au cochage/décochage d'une catégorie.
					enregistrerAnnulation(copier(etat), "visibilité de catégorie"); // Sauvegarde pour ↩ Annuler.
					if (!etat.types_visibles || typeof etat.types_visibles !== "object") { // Initialise l'objet si absent.
						etat.types_visibles = Object.assign({}, TYPES_VISIBLES_DEFAUT); // Copie les défauts.
					} // Fin init types_visibles.
					etat.types_visibles[this.dataset.typeVisible] = Boolean(this.checked); // Enregistre le choix.
					sauvegarder(); // Sauvegarde le brouillon.
					actualiserSvgApercu(); // Met à jour le parchemin en direct.
					dessinerPied(); // Met à jour le résumé des changements.
				}); // Fin change catégorie.
			}); // Fin boucle catégories.
			zMenuPe.querySelectorAll("[data-type-couleur]").forEach(function (inp) { // Sélecteurs de couleur par type de lieu.
				let couleurEnregistree = false; // Empile un seul cran d'annulation par changement de couleur.
				inp.addEventListener("input", function () { // Aperçu en direct pendant le choix de la couleur.
					const tid = this.dataset.typeCouleur; // Identifiant du type modifié.
					if (!estCouleurHex(this.value)) return; // Ignore si format invalide.
					if (!couleurEnregistree) { // Au premier mouvement du sélecteur.
						enregistrerAnnulation(copier(etat), "couleur de type de lieu"); // Sauvegarde pour ↩ Annuler.
						couleurEnregistree = true; // Évite de saturer l'historique d'annulation.
					} // Fin enregistrement unique.
					etat.couleurs_types = normaliserCouleursTypes(etat.couleurs_types); // Garantit l'objet couleurs_types.
					etat.couleurs_types[tid] = this.value.toLowerCase(); // Applique la nouvelle couleur du type.
					dessinerPlateau(); // Met à jour toutes les cases de ce type sur l'éditeur.
					actualiserSvgApercu(); // Met à jour toutes les icônes de ce type sur le parchemin.
					dessinerFiche(); // Met à jour la pastille de la fiche éventuelle.
				}); // Fin input couleur.
				inp.addEventListener("change", function () { // Validation finale du sélecteur de couleur.
					couleurEnregistree = false; // Réinitialise pour la prochaine modification.
					sauvegarder(); // Sauvegarde dans localStorage.
					dessinerPied(); // Met à jour le compteur des modifications.
					actualiserOutils(); // Rafraîchit le bouton Annuler sans fermer le sélecteur pendant le drag.
				}); // Fin change couleur.
			}); // Fin boucle sélecteurs de couleur.
			const bResetCoul = zMenuPe.querySelector(".hc-btn-reset-couleurs"); // Bouton « Remettre les couleurs d'origine ».
			if (bResetCoul) bResetCoul.addEventListener("click", function () { // Au clic sur réinitialisation des couleurs.
				enregistrerAnnulation(copier(etat), "remise des couleurs d'origine"); // Sauvegarde pour ↩ Annuler.
				etat.couleurs_types = Object.assign({}, COULEURS_TYPES_DEFAUT); // Restaure toutes les couleurs d'origine.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerTout(); // Redessine plateau, parchemin, fiche, menu et pied.
			}); // Fin clic reset couleurs.
			const bRegNouv = zMenuPe.querySelector(".hc-pe-reg-nouvelle"); // Bouton + Nouvelle région (coins).
			if (bRegNouv) bRegNouv.addEventListener("click", function () { lancerCreationRegion("region", "", "terre"); }); // Lance le tracé coins.
			const bRegRect = zMenuPe.querySelector(".hc-pe-reg-rect"); // Bouton Rectangle rapide.
			if (bRegRect) bRegRect.addEventListener("click", function () { lancerCreationRegion("region_rect", "", "terre"); }); // Lance le tracé rectangle.
			const bRegEau = zMenuPe.querySelector(".hc-pe-reg-eau"); // Bouton 🌊 + Étendue d'eau.
			if (bRegEau) bRegEau.addEventListener("click", function () { lancerCreationRegion("region", "", "eau"); }); // Lance le tracé d'un lac ou d'une mer.
			zMenuPe.querySelectorAll(".hc-pe-reg-nom").forEach(function (inp) { // Renommage en direct depuis le panneau Régions.
				inp.addEventListener("change", function () { // Au changement validé.
					const reg = trouverRegion(this.dataset.regionId); // Cherche la région.
					if (reg) renommerRegion(reg, this.value); // Renomme la région et ses lieux.
				}); // Fin change nom.
			}); // Fin boucle renommage.
			zMenuPe.querySelectorAll("[data-pe-reg-coul]").forEach(function (b) { // Couleur rapide depuis le panneau Régions.
				b.addEventListener("click", function () { // Au clic sur une teinte.
					const reg = trouverRegion(this.dataset.regionId); // Cherche la région.
					if (!reg) return; // Sécurité.
					enregistrerAnnulation(copier(etat), "couleur de région"); // Sauvegarde avant changement de couleur.
					reg.couleur = this.dataset.peRegCoul; // Applique la couleur.
					sauvegarder(); // Sauvegarde le brouillon.
					dessinerTout(); // Redessine tout.
				}); // Fin clic couleur.
			}); // Fin boucle couleurs.
			zMenuPe.querySelectorAll(".hc-pe-reg-forme").forEach(function (b) { // Bouton Modifier la forme.
				b.addEventListener("click", function () { // Active l'édition des sommets, bords et glisser de cette région.
					const reg = trouverRegion(this.dataset.regionId); // Cherche la région ou le contour.
					if (!reg) return; // Sécurité.
					if (!reg.estContour && regionActive !== VUE_COMPLETE && regionActive !== reg.nom) regionActive = reg.nom; // Rend la région visible.
					mode = "deplacer"; // Passe en mode déplacer pour manipuler sommets et bords.
					selectionRegion = reg.id; // Sélectionne la région.
					selection = ""; // Désélectionne tout lieu.
					selectionTrait = ""; // Désélectionne tout trait.
					panneauDroitOuvert = true; // Ouvre la fiche d'aide à droite.
					synchroniserClassesPleinEcran(); // Met à jour les classes CSS.
					dessinerTout(); // Redessine avec les poignées visibles.
					centrerSurPolygone(reg.points); // Cadre la caméra sur cette région.
				}); // Fin clic modifier forme.
			}); // Fin boucle modifier forme.
			zMenuPe.querySelectorAll(".hc-pe-reg-centrer").forEach(function (b) { // Bouton Centrer dessus.
				b.addEventListener("click", function () { // Centre la caméra sur la région ou le contour.
					const reg = trouverRegion(this.dataset.regionId); // Cherche la région.
					if (reg) centrerSurPolygone(reg.points); // Cadre la caméra dessus.
				}); // Fin clic centrer.
			}); // Fin boucle centrer.
			zMenuPe.querySelectorAll(".hc-pe-reg-eff").forEach(function (b) { // 1er clic Effacer région.
				b.addEventListener("click", function () { confirmRegionId = this.dataset.regionId; dessinerMenuPleinEcran(); }); // Demande confirmation.
			}); // Fin boucle 1er clic.
			zMenuPe.querySelectorAll(".hc-pe-reg-ann-eff").forEach(function (b) { // Annuler effacement région.
				b.addEventListener("click", function () { confirmRegionId = ""; dessinerMenuPleinEcran(); }); // Annule.
			}); // Fin boucle annuler.
			zMenuPe.querySelectorAll(".hc-pe-reg-conf-eff").forEach(function (b) { // 2e clic Confirmer effacement région.
				b.addEventListener("click", function () { // Supprime la région.
					const reg = trouverRegion(this.dataset.regionId); // Cherche la région.
					if (reg) supprimerRegion(reg); // Supprime et recalcule les lieux.
				}); // Fin clic confirmer.
			}); // Fin boucle confirmer.
			zMenuPe.querySelectorAll("[data-pe-region]").forEach(function (b) { // Branche les onglets de régions.
				b.addEventListener("click", function () { // Au clic sur une région.
					regionActive = this.dataset.peRegion; // Change la région active.
					selectionTrait = ""; // Désélectionne tout trait.
					const regObj = trouverRegionParNom(regionActive); // Cherche la région correspondante.
					if (modeEdition && regObj) { // En Modification, sélectionne la région choisie dans la fiche.
						selectionRegion = regObj.id; // Sélectionne la région.
						selection = ""; // Ouvre la fiche sur la région.
					} else { // En Mode jeu / Aperçu ou vue globale : aucun lieu sélectionné sans clic direct.
						selectionRegion = ""; // Désélectionne la région.
						selection = ""; // Aucun lieu entouré de rouge par défaut.
					} // Fin test région.
					dessinerTout(); // Redessine tout.
					centrerSurRegion(); // Centre la caméra.
				}); // Fin clic région.
			}); // Fin boucle régions.
			zMenuPe.querySelectorAll("[data-pe-dist-id]").forEach(function (el) { // Clic sur une distance dans le menu.
				el.addEventListener("click", function () { // Sélectionne le lieu cible et ouvre le panneau droit.
					const cible = trouverLieu(etat, this.dataset.peDistId); // Cherche le lieu cible.
					if (!cible) return; // Sécurité.
					if (regionActive !== VUE_COMPLETE) regionActive = (cible.region || "").trim() || REGION_VIDE; // Suit sa région.
					selection = cible.id; // Sélectionne le lieu.
					selectionTrait = ""; // Désélectionne tout trait.
					panneauDroitOuvert = true; // Ouvre le panneau droit sur ce lieu.
					synchroniserClassesPleinEcran(); // Met à jour CSS.
					dessinerTout(); // Redessine tout.
				}); // Fin clic distance.
			}); // Fin boucle distances.
			const bEnv = zMenuPe.querySelector(".hc-pe-envoyer"); // Bouton Envoyer à Claude.
			if (bEnv) bEnv.addEventListener("click", envoyerModifications); // Branche l'envoi.
		} // Fin dessinerMenuPleinEcran.

		function dessinerTout() { // Redessine toute l'interface de la carte.
			synchroniserBoutonsAnnulation(); // Met à jour l'état grisé des boutons Annuler / Rétablir.
			dessinerRegions(); // Barre des régions.
			dessinerOutils(); // Barre d'outils (page normale : bouton plein écran seul).
			if (pleinEcran) { // Les outils d'édition ne s'affichent qu'en plein écran.
				dessinerCollisions(); // Avertissement si deux lieux se touchent.
				dessinerAjout(); // Tiroir d'ajout.
				dessinerPlateau(); // Carte de la région.
				dessinerFiche(); // Fiche détaillée.
			} else { // Page normale : lecture seule, aucune zone d'édition.
				zCollision.innerHTML = ""; // Masque l'alerte collision.
				zAjout.innerHTML = ""; // Masque le tiroir d'ajout.
				zPlateau.innerHTML = ""; // Masque le plateau éditeur.
				zFiche.innerHTML = ""; // Masque la fiche d'édition.
			} // Fin test plein écran.
			dessinerApercu(); // Aperçu parchemin en direct.
			zListes.innerHTML = ""; // Masque les listes d'édition hors plein écran.
			dessinerPied(); // Pied de page (bouton Envoyer s'il y a des modifications).
			if (pleinEcran && menuOuvert) dessinerMenuPleinEcran(); // Met à jour le menu plein écran si ouvert.
		} // Fin dessinerTout.

		dessinerTout(); // Premier affichage complet.
		centrerSurRegion(); // Centre la caméra sur la première région au chargement.

		return { // API publique retournée au modèle HTML.
			montrerEnAttente: function (ops) { // Synchronise les notes envoyées non encore lues.
				const brouillon = lireBrouillon(); // Garde le brouillon local éventuel.
				const selAvant = selection; // Mémorise la sélection.
				base = copier(sourceBrute); // Repart des données du JSON.
				appliquerOpsSurDonnees(base, Array.isArray(ops) ? ops : []); // Applique les notes en attente.
				etat = copier(base); // Copie vers l'état d'édition.
				if (brouillon) appliquerOpsSurDonnees(etat, brouillon.ops); // Réapplique le brouillon.
				if (trouverLieu(etat, selAvant)) selection = selAvant; // Restaure la sélection si valide.
				else selection = ""; // Sinon réinitialise.
				dessinerTout(); // Redessine toute l'interface.
				centrerSurRegion(); // Centre la caméra.
			} // Fin montrerEnAttente.
		}; // Fin retour API.
	} // Fin monterCarte.

	if (typeof window !== "undefined") window.monterCarte = monterCarte; // Expose la fonction principale au navigateur.
	if (typeof module !== "undefined" && module.exports) { // Expose les fonctions pures pour les tests Node.
		module.exports = { // Export des outils testables côté Node.
			chercherAimantRiviere: chercherAimantRiviere, // Détection d'aimantation sur rivière existante.
			unirOuAjouterTraitLibre: unirOuAjouterTraitLibre, // Fusion bout à bout ou ajout d'affluent/route.
			normaliserLargeurRiviere: normaliserLargeurRiviere, // Validation des largeurs de rivière.
			epaisseurRiviere: epaisseurRiviere, // Épaisseur SVG selon la largeur de rivière.
			largeurRivierePlusLarge: largeurRivierePlusLarge, // Largeur conservée lors d'une union de rivières.
			normaliserImportanceRoute: normaliserImportanceRoute, // Validation de l'importance d'une route.
			opaciteRoute: opaciteRoute, // Opacité unique des routes selon zoom, importance et lieux.
			opaciteRelief: opaciteRelief, // Opacité en fondu du relief discret dès le zoom 0,6.
			lieuEstVisibleDetail: lieuEstVisibleDetail, // Seuil de visibilité détaillée d'un lieu selon le zoom.
			tracerCourbeRoute: tracerCourbeRoute, // Fonction unique de tracé courbe des routes.
			tracerCourbeRiviere: tracerCourbeRiviere, // Tracé courbe évasé des rivières et prolongement côtier.
			lisserContourPolygone: lisserContourPolygone, // Lissage fixe d'affichage de la côte et des régions.
			milieuEtNormaleTrait: milieuEtNormaleTrait, // Milieu et normale d'un trait sur sa courbe réelle.
			estRegionEau: estRegionEau, // Test si une région est une étendue d'eau.
			trierRegionsAffichage: trierRegionsAffichage, // Ordre d'affichage terres dessous, eaux dessus.
			regionPourPoint: regionPourPoint, // Détection de région avec priorité aux eaux au-dessus.
			deplacerRegionAvecEnfants: deplacerRegionAvecEnfants, // Déplacement d'une région/lac avec ses lieux.
			normaliserDonnees: normaliserDonnees, // Normalisation complète des données.
			calculerOps: calculerOps, // Calcul des opérations pour carte.json.
			appliquerOpsSurDonnees: appliquerOpsSurDonnees, // Application des opérations.
			monterCarte: monterCarte // Montage complet de la carte (testable sous Node avec un DOM simulé).
		}; // Fin objet exporté.
	} // Fin export Node.
})(); // Fin module.
