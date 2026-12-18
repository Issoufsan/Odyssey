/* Module « Carte » du chapitre 1 pour la partie Histoire du site Odyssey. */
(function () { // Fonction anonyme pour isoler les variables du module.
	"use strict"; // Mode strict pour éviter les erreurs silencieuses.

	const CLE_BROUILLON = "odyssey-carte-brouillon"; // Clé de sauvegarde locale dans localStorage.
	const CHAMPS_TEXTE = ["nom", "region", "type", "role", "details", "remarque"]; // Champs texte comparés d'un lieu.
	const CHAMPS_LISTE = ["quartiers", "pnj", "evenements", "missions"]; // Champs tableaux comparés d'un lieu.
	const REGION_VIDE = "__sans_region__"; // Identifiant interne pour les lieux sans région.
	const VUE_COMPLETE = "__carte_complete__"; // Identifiant interne pour la vue toute la carte.
	const COULEURS_REGIONS = ["#d9a441", "#4a90e2", "#7ab858", "#c95b48", "#a66bbe", "#e08b4f"]; // Couleurs proposées pour les frontières de régions.
	const SUGGESTIONS_REGIONS_BIBLE = ["Marais", "Montagnes", "Côte", "Terres en ruine"]; // Prochaines régions de la bible proposées en liste de noms.
	const ANCIENS_TYPES_REGION = { // Correspondance des anciens types stockés dans region vers type de lieu.
		"vallée": "village", "vallee": "village", "forêt": "foret", "foret": "foret",
		"marais": "marais", "souterrain": "donjon", "route": "route", "rivière": "riviere",
		"riviere": "riviere", "cité": "ville", "cite": "ville", "collines": "montagne", "montagne": "montagne"
	}; // Fin correspondance anciens types.
	const PCT_PAR_JOUR = 10; // Échelle par défaut : 10 % de la carte vaut 1 jour de marche.
	const MONDE_L = 1400; // Largeur du monde virtuel en pixels (sans zoom).
	const MONDE_H = 950; // Hauteur du monde virtuel en pixels (sans zoom).
	const PAS_CLAVIER = 48; // Déplacement de la caméra par appui sur une flèche.
	const ZOOM_MIN = 0.35; // Zoom minimal (vue d'ensemble très large).
	const ZOOM_MAX = 2.6; // Zoom maximal (vue rapprochée).
	const ZOOM_PAS = 1.2; // Facteur de zoom par clic sur + ou −.
	const ZOOM_SEUIL_PETITS = 0.72; // En dessous, les petits lieux deviennent des points sans nom.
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
		pierre: "#9c8565" // Pierre des montagnes et donjons.
	}; // Fin palette.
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
		["marais", "Marais"],
		["donjon", "Donjon / Mine / Crypte"],
		["route", "Route"],
		["secret", "Lieu secret"],
		["inconnu", "Autre (pastille simple)"]
	]; // Fin TYPES_LIEUX.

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

	function regionPourPoint(regions, x, y) { // Renvoie le nom de la région qui contient le point (x, y).
		if (!Array.isArray(regions)) return ""; // Sécurité si liste absente.
		for (let i = 0; i < regions.length; i++) { // Parcourt les régions dans l'ordre.
			if (pointDansPolygone(x, y, regions[i].points)) return regions[i].nom; // Retourne la première correspondance.
		} // Fin boucle régions.
		return ""; // Aucune région ne couvre ce point.
	} // Fin regionPourPoint.

	function normaliserDonnees(src) { // Garantit une structure { titre, regions, lieux, traits } complète.
		const d = src && typeof src === "object" ? copier(src) : {}; // Copie de sécurité.
		const regions = Array.isArray(d.regions) ? d.regions.map(function (r, idx) { // Normalise chaque région.
			const pts = Array.isArray(r.points) ? r.points.map(function (p) { // Normalise chaque sommet.
				if (Array.isArray(p)) return { x: Number(p[0]) || 0, y: Number(p[1]) || 0 }; // Format tableau éventuel.
				return { x: typeof p.x === "number" ? p.x : 50, y: typeof p.y === "number" ? p.y : 50 }; // Format objet {x,y}.
			}) : []; // Fin points.
			return { // Objet région complet.
				id: String(r.id || nouvelId("region")), // Identifiant unique.
				nom: String(r.nom || "Région sans nom"), // Nom de la région.
				couleur: String(r.couleur || COULEURS_REGIONS[idx % COULEURS_REGIONS.length]), // Couleur de frontière.
				points: pts // Liste des sommets {x, y}.
			}; // Fin objet région.
		}) : []; // Liste normalisée des régions.
		const nomsRegions = {}; // Index des noms et ids de régions réelles.
		regions.forEach(function (r) { nomsRegions[r.nom] = r.nom; nomsRegions[r.id] = r.nom; }); // Enregistre nom et id.
		const lieux = Array.isArray(d.lieux) ? d.lieux.map(function (l) { // Normalise chaque lieu.
			const lx = typeof l.x === "number" ? l.x : 50; // Position horizontale en %.
			const ly = typeof l.y === "number" ? l.y : 50; // Position verticale en %.
			const regBrut = String(l.region || "").trim(); // Ancienne ou nouvelle valeur de région.
			let typeLieu = String(l.type || "").trim(); // Type explicite éventuel.
			let regFinale = nomsRegions[regBrut] || ""; // Garde si correspond à une vraie région.
			if (!regFinale) { // Si l'ancien champ contenait un type ou rien.
				if (regBrut && !typeLieu) { // Préserve l'ancien type sans rien perdre.
					typeLieu = ANCIENS_TYPES_REGION[regBrut.toLowerCase()] || ""; // Convertit en type connu.
				} // Fin préservation type.
				regFinale = regionPourPoint(regions, lx, ly); // Calcule la région d'après la frontière.
			} // Fin calcul région.
			return { // Objet lieu complet.
				id: String(l.id || ""), // Identifiant du lieu.
				nom: String(l.nom || "Lieu sans nom"), // Nom affiché.
				x: lx, // Position horizontale en %.
				y: ly, // Position verticale en %.
				region: regFinale, // Nom de la région géographique.
				type: typeLieu, // Type explicite éventuel (sinon déduit automatiquement).
				role: String(l.role || ""), // Rôle dans l'histoire.
				details: String(l.details || ""), // Description détaillée.
				quartiers: Array.isArray(l.quartiers) ? l.quartiers.slice() : [], // Liste des quartiers.
				pnj: Array.isArray(l.pnj) ? l.pnj.slice() : [], // Liste des PNJ.
				evenements: Array.isArray(l.evenements) ? l.evenements.slice() : [], // Liste des événements du lieu.
				missions: Array.isArray(l.missions) ? l.missions.slice() : [], // Liste des missions liées au lieu.
				remarque: String(l.remarque || "") // Remarque pour Claude.
			}; // Fin objet lieu.
		}) : []; // Liste normalisée des lieux.
		const traits = Array.isArray(d.traits) ? d.traits.map(function (t) { // Normalise chaque trait.
			const dist = (typeof t.distance === "number" && !isNaN(t.distance) && t.distance >= 0) ? arrondir1(t.distance) : null; // Distance manuelle éventuelle en jours.
			return { // Objet trait complet.
				id: String(t.id || ""), // Identifiant du trait.
				genre: t.genre === "riviere" ? "riviere" : "route", // Genre route ou riviere.
				mode: t.mode === "libre" ? "libre" : "cases", // Mode cases ou libre.
				de: String(t.de || ""), // Lieu de départ si mode cases.
				vers: String(t.vers || ""), // Lieu d'arrivée si mode cases.
				points: Array.isArray(t.points) ? t.points.slice() : [], // Points si mode libre.
				distance: dist // Distance manuelle en jours ou null si calculée.
			}; // Fin objet trait.
		}) : []; // Liste normalisée des traits.
		return { titre: String(d.titre || "Carte du Chapitre 1"), regions: regions, lieux: lieux, traits: traits }; // Retourne la structure propre.
	} // Fin normaliserDonnees.

	function devinerTypeLieu(l) { // Détermine le type d'un lieu (explicite ou déduit du nom/région/rôle).
		const explicite = String((l && l.type) || "").trim().toLowerCase(); // Type saisi s'il existe.
		if (explicite) return explicite; // Garde le type explicite.
		const txt = ((l.nom || "") + " " + (l.region || "") + " " + (l.role || "")).toLowerCase(); // Texte combiné pour deviner.
		if (/capitale|citadelle/.test(txt)) return "capitale"; // Capitale.
		if (/cité|cite|\bville\b|hautegarde/.test(txt)) return "ville"; // Ville ou cité.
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
		return { rayon: 12, echelle: 0.78, majeur: false }; // Petits lieux (source, rivière, route, secret, inconnu).
	} // Fin tailleLieu.

	function lieuEstDetaille(l) { // Indique si un lieu a déjà des détails (style B : régions sans détails restent discrètes).
		if (!l) return false; // Sécurité.
		return Boolean((l.role || "").trim() || (l.details || "").trim() || (l.quartiers && l.quartiers.length) || (l.pnj && l.pnj.length) || (l.evenements && l.evenements.length)); // Au moins un détail renseigné.
	} // Fin lieuEstDetaille.

	function detecterCollisions(lieux) { // Repère les paires de lieux qui se touchent sur la carte.
		const paires = []; // Liste des paires en collision.
		const ids = {}; // Dictionnaire des ids concernés.
		for (let i = 0; i < lieux.length; i++) { // Parcourt chaque lieu.
			const a = lieux[i]; // Premier lieu.
			const ra = tailleLieu(devinerTypeLieu(a)).rayon; // Rayon automatique de a.
			const ax = (a.x / 100) * MONDE_L; // Position X monde de a.
			const ay = (a.y / 100) * MONDE_H; // Position Y monde de a.
			for (let j = i + 1; j < lieux.length; j++) { // Compare aux suivants.
				const b = lieux[j]; // Second lieu.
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

	function svgMaison(x, y) { // Dessine une petite maison façon fenetre_carte.gd.
		return '<rect x="' + (x - 9) + '" y="' + (y - 4) + '" width="18" height="11" fill="' + PALETTE.mur + '" stroke="' + PALETTE.encre + '" stroke-width="1.5"/>' + // Mur.
			'<polygon points="' + (x - 11) + ',' + (y - 4) + ' ' + x + ',' + (y - 13) + ' ' + (x + 11) + ',' + (y - 4) + '" fill="' + PALETTE.toits + '" stroke="' + PALETTE.encre + '" stroke-width="1.5" stroke-linejoin="round"/>'; // Toit rouge.
	} // Fin svgMaison.

	function svgIconeLieuParchemin(type) { // Renvoie le dessin SVG centré en (0, 0) pour un type de lieu.
		if (type === "village") { // Trois petites maisons (comme Valcreux).
			return svgMaison(-5, -6) + svgMaison(9, 1) + svgMaison(-4, 8);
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
				'<path d="M-14,3 Q0,-8 14,3 L14,8 Q0,-1 -14,8 Z" fill="' + PALETTE.mur + '" stroke="' + PALETTE.encre + '" stroke-width="1.5" stroke-linejoin="round"/>';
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
			return '<ellipse cx="-4" cy="4" rx="11" ry="5" fill="' + PALETTE.riviere + '" opacity="0.85" stroke="' + PALETTE.encre + '" stroke-width="1.2"/>' +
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
		return '<circle cx="0" cy="0" r="7" fill="' + PALETTE.toits + '" stroke="' + PALETTE.encre + '" stroke-width="1.5"/>'; // Pastille simple si type inconnu.
	} // Fin svgIconeLieuParchemin.

	function svgRiviereSerpente(x1, y1, x2, y2) { // Trace une rivière sinueuse entre deux points.
		const dx = x2 - x1; // Écart horizontal.
		const dy = y2 - y1; // Écart vertical.
		const dist = Math.hypot(dx, dy) || 1; // Longueur du segment.
		const nx = -dy / dist; // Normale X.
		const ny = dx / dist; // Normale Y.
		const amp = Math.min(26, dist * 0.14); // Amplitude de méandre.
		const pts = []; // Liste des points de la polyligne.
		for (let i = 0; i <= 14; i++) { // 14 tronçons fluides.
			const t = i / 14; // Progression de 0 à 1.
			const onde = Math.sin(t * Math.PI * 2.5) * amp * Math.sin(t * Math.PI); // S'annule aux extrémités.
			pts.push((x1 + dx * t + nx * onde).toFixed(1) + "," + (y1 + dy * t + ny * onde).toFixed(1)); // Point calculé.
		} // Fin boucle segments.
		return pts.join(" "); // Chaîne de points SVG.
	} // Fin svgRiviereSerpente.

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

			const cles = Object.keys(champs); // Liste des champs modifiés.
			if (cles.length === 0) return; // Aucun changement sur ce lieu.

			const diffs = []; // Résumé lisible des changements.
			if (champs.x || champs.y) diffs.push("déplacé (" + cur.x + "%, " + cur.y + "%)"); // Mentionne le déplacement.
			if (champs.nom) diffs.push("renommé « " + cur.nom + " »"); // Mentionne le renommage.
			if (champs.region) diffs.push("région : " + (cur.region || "aucune")); // Mentionne la région.
			if (champs.type) diffs.push("type : " + (cur.type || "auto")); // Mentionne le type.
			if (champs.role) diffs.push("rôle modifié"); // Mentionne le rôle.
			if (champs.details) diffs.push("détails modifiés"); // Mentionne les détails.
			if (champs.quartiers) diffs.push("quartiers (" + cur.quartiers.length + ")"); // Mentionne les quartiers.
			if (champs.pnj) diffs.push("PNJ (" + cur.pnj.length + ")"); // Mentionne les PNJ.
			if (champs.evenements) diffs.push("événements (" + cur.evenements.length + ")"); // Mentionne les événements.
			if (champs.missions) diffs.push("missions (" + cur.missions.length + ")"); // Mentionne les missions.
			if (champs.remarque) diffs.push("remarque modifiée"); // Mentionne la remarque.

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
			if (orig.nom !== cur.nom || orig.couleur !== cur.couleur || JSON.stringify(orig.points) !== JSON.stringify(cur.points)) { // Si modifiée.
				ops.push({ type: "region_modifiee", id: orig.id, region: copier(cur), dit: "Région « " + cur.nom + " » modifiée." }); // Opération de modification.
			} // Fin modification.
		}); // Fin boucle régions d'origine.

		(etat.regions || []).forEach(function (cur) { // Détecte les régions ajoutées.
			if (!baseRegions[cur.id]) { // Si absente de la base.
				ops.push({ type: "region_ajoutee", id: cur.id, region: copier(cur), dit: "Région « " + cur.nom + " » ajoutée (" + cur.points.length + " sommets)." }); // Opération d'ajout.
			} // Fin ajout.
		}); // Fin boucle régions courantes.

		return ops; // Renvoie toutes les opérations calculées.
	} // Fin calculerOps.

	window.monterCarte = function (racine, donnees, options) { // Monte la carte interactive dans racine.
		if (!racine) return null; // Sort si aucun conteneur fourni.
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
		let mode = "deplacer"; // deplacer | region | route_cases | riviere_cases | route_libre | riviere_libre.
		let departTrait = ""; // Id du 1er lieu cliqué en mode 2 lieux.
		let traceRegionEnCours = []; // Liste des sommets {x, y} pendant le tracé d'une région.
		let filtreType = ""; // Filtre secondaire par type de lieu (vide = tous).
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
		let dernierZoomApercu = 1; // Dernier zoom utilisé pour le niveau de détail de l'aperçu.
		let pleinEcran = false; // Indique si le mode plein écran est actif.
		let pleinEcranVue = "editeur"; // Vue affichée en plein écran : "editeur" | "apercu".
		let menuOuvert = false; // Indique si le menu gauche ☰ est ouvert en plein écran.
		let panneauDroitOuvert = false; // Indique si le panneau droit de fiche est ouvert en plein écran.
		let natifFullscreenActif = false; // Indique si l'API Fullscreen du navigateur a réussi.

		racine.innerHTML = '<div class="hc-boite">' + // Structure principale de la carte.
			'<button type="button" class="hc-pe-btn-menu" aria-label="Ouvrir le menu de la carte" aria-expanded="false"><span></span><span></span><span></span></button>' + // Bouton ☰ en haut à gauche (plein écran).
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

		function trouverRegion(id) { // Cherche une région par son id.
			return (etat.regions || []).find(function (r) { return r.id === id; }) || null; // Renvoie la région ou null.
		} // Fin trouverRegion.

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
			const aSansRegion = etat.lieux.some(function (l) { return !(l.region || "").trim(); }); // Vérifie s'il reste des lieux hors frontière.
			if (aSansRegion || vues.length === 0) vues.push(REGION_VIDE); // Ajoute « Sans région » si besoin.
			return vues; // Retourne la liste complète.
		} // Fin listeRegions.

		function libelleRegion(r) { // Renvoie le nom lisible d'une région.
			return r === REGION_VIDE ? "Sans région" : r; // Remplace le marqueur interne.
		} // Fin libelleRegion.

		function lieuxDeRegion(r) { // Renvoie les lieux appartenant à la région r (ou tous en vue complète).
			if (r === VUE_COMPLETE) return etat.lieux.slice(); // Tous les lieux du chapitre 1.
			return etat.lieux.filter(function (l) { // Filtre les lieux.
				const reg = (l.region || "").trim(); // Région du lieu.
				return r === REGION_VIDE ? !reg : reg === r; // Compare au filtre actif.
			}); // Fin filtre.
		} // Fin lieuxDeRegion.

		function assurerRegionValide() { // Vérifie que regionActive existe encore.
			const regs = [VUE_COMPLETE].concat(listeRegions()); // Toute la carte + régions existantes.
			if (regs.indexOf(regionActive) === -1) regionActive = regs[0]; // Sélectionne la 1re vue si besoin.
			const dansReg = lieuxDeRegion(regionActive); // Lieux de la région active.
			if (selection && !dansReg.some(function (l) { return l.id === selection; })) { // Si le lieu sélectionné n'est plus là.
				selection = dansReg.length ? dansReg[0].id : ""; // Prend le 1er lieu de la région.
			} else if (!selection && !selectionTrait && !selectionRegion && dansReg.length) { // Si rien n'est sélectionné.
				selection = dansReg[0].id; // Sélectionne le 1er lieu par défaut.
			} // Fin vérification sélection.
		} // Fin assurerRegionValide.

		function tableauActif() { // Renvoie la fenêtre caméra visible (éditeur ou aperçu selon la vue).
			if (pleinEcran && pleinEcranVue === "apercu") return zApercu.querySelector(".hc-apercu-tableau") || zPlateau.querySelector(".hc-tableau"); // Aperçu en plein écran.
			return zPlateau.querySelector(".hc-tableau") || zApercu.querySelector(".hc-apercu-tableau"); // Éditeur par défaut.
		} // Fin tableauActif.

		function bornerCamera(x, y, z, tableauRef) { // Limite la caméra pour garder la carte accessible quel que soit le zoom.
			const tableau = tableauRef || tableauActif(); // Fenêtre de référence.
			const vw = tableau && tableau.clientWidth ? tableau.clientWidth : 800; // Largeur visible.
			const vh = tableau && tableau.clientHeight ? tableau.clientHeight : 470; // Hauteur visible.
			const zoom = typeof z === "number" ? z : camZoom; // Zoom utilisé.
			const minX = Math.min(80, vw - MONDE_L * zoom - 80); // Borne gauche selon zoom.
			const maxX = Math.max(80, vw - 80); // Borne droite.
			const minY = Math.min(80, vh - MONDE_H * zoom - 80); // Borne haute selon zoom.
			const maxY = Math.max(80, vh - 80); // Borne basse.
			return { // Renvoie les coordonnées bornées.
				x: Math.round(borner(x, minX, maxX)), // Borne horizontale.
				y: Math.round(borner(y, minY, maxY)) // Borne verticale.
			}; // Fin retour.
		} // Fin bornerCamera.

		function appliquerCamera() { // Applique position et zoom sur l'éditeur ET sur l'aperçu parchemin.
			const tr = "translate3d(" + camX + "px, " + camY + "px, 0) scale(" + camZoom + ")"; // Transformation commune.
			const monde = zPlateau.querySelector(".hc-monde"); // Monde de l'éditeur.
			if (monde) monde.style.transform = tr; // Applique sur l'éditeur.
			const tableau = zPlateau.querySelector(".hc-tableau"); // Fenêtre de l'éditeur.
			if (tableau) tableau.classList.toggle("hc-dezoome", camZoom < ZOOM_SEUIL_PETITS); // Masque noms/détails des petits villages si dézoomé.
			const apercuMonde = zApercu.querySelector(".hc-apercu-monde"); // Monde de l'aperçu parchemin.
			if (apercuMonde) apercuMonde.style.transform = tr; // Applique sur l'aperçu.
			const pct = Math.round(camZoom * 100) + "%"; // Pourcentage lisible.
			racine.querySelectorAll(".hc-zoom-val").forEach(function (el) { el.textContent = pct; }); // Met à jour les indicateurs de zoom.
		} // Fin appliquerCamera.

		function zoomerSurPoint(nouveauZoom, clientX, clientY, tableauRef) { // Zoom façon GTA centré sur le curseur ou les doigts.
			const tableau = tableauRef || tableauActif(); // Fenêtre de référence.
			if (!tableau) return; // Sort si absent.
			const zCible = borner(nouveauZoom, ZOOM_MIN, ZOOM_MAX); // Borne le zoom.
			const rect = tableau.getBoundingClientRect(); // Position de la fenêtre à l'écran.
			const cx = typeof clientX === "number" ? clientX - rect.left : rect.width / 2; // Curseur X relatif (sinon centre).
			const cy = typeof clientY === "number" ? clientY - rect.top : rect.height / 2; // Curseur Y relatif (sinon centre).
			const wx = (cx - camX) / camZoom; // Coordonnée X monde sous le curseur.
			const wy = (cy - camY) / camZoom; // Coordonnée Y monde sous le curseur.
			const seuilAvant = dernierZoomApercu < ZOOM_SEUIL_PETITS; // Était-on sous le seuil petits lieux ?
			camZoom = zCible; // Applique le nouveau zoom.
			const b = bornerCamera(cx - wx * camZoom, cy - wy * camZoom, camZoom, tableau); // Garde le point sous le curseur.
			camX = b.x; // Met à jour camX.
			camY = b.y; // Met à jour camY.
			appliquerCamera(); // Met à jour le DOM.
			const seuilApres = camZoom < ZOOM_SEUIL_PETITS; // Est-on maintenant sous le seuil ?
			if (seuilAvant !== seuilApres || Math.abs(camZoom - dernierZoomApercu) >= 0.15) { // Met à jour les détails de l'aperçu si seuil franchi.
				dernierZoomApercu = camZoom; // Mémorise le zoom de rendu.
				actualiserSvgApercu(); // Redessine le SVG parchemin avec le bon niveau de détail.
			} // Fin test seuil.
		} // Fin zoomerSurPoint.

		function attacherGestesZoomPan(tableauEl) { // Branche Ctrl+molette, pincement pavé tactile (wheel+ctrlKey) et pincement 2 doigts.
			if (!tableauEl) return; // Sécurité.
			tableauEl.addEventListener("wheel", function (e) { // Molette ou pincement trackpad.
				if (!e.ctrlKey) return; // Laisse le défilement normal sans Ctrl.
				e.preventDefault(); // Empêche le navigateur de zoomer toute la page.
				const facteur = Math.exp(-e.deltaY * 0.0045); // Facteur fluide proportionnel au geste.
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

		function centrerSurRegion() { // Centre la caméra sur le barycentre des lieux de la région active.
			const tableau = tableauActif(); // Fenêtre d'affichage.
			const vw = tableau && tableau.clientWidth ? tableau.clientWidth : 800; // Largeur estimée ou réelle.
			const vh = tableau && tableau.clientHeight ? tableau.clientHeight : 470; // Hauteur estimée ou réelle.
			const dansReg = lieuxDeRegion(regionActive); // Lieux de la région active.
			let mx = 50; // Centre X par défaut en %.
			let my = 50; // Centre Y par défaut en %.
			if (dansReg.length > 0) { // Calcule la moyenne des positions.
				mx = dansReg.reduce(function (s, l) { return s + l.x; }, 0) / dansReg.length; // Moyenne X.
				my = dansReg.reduce(function (s, l) { return s + l.y; }, 0) / dansReg.length; // Moyenne Y.
			} else { // Sinon utilise le centre du polygone de la région.
				const regObj = trouverRegionParNom(regionActive); // Cherche la région active.
				if (regObj && regObj.points.length) { // Si elle a des sommets.
					const c = centrePolygone(regObj.points); // Centre du polygone.
					mx = c.x; // Centre X.
					my = c.y; // Centre Y.
				} // Fin test polygone.
			} // Fin calcul moyenne.
			const px = (mx / 100) * MONDE_L * camZoom; // Position X zoomée.
			const py = (my / 100) * MONDE_H * camZoom; // Position Y zoomée.
			const b = bornerCamera(vw / 2 - px, vh / 2 - py, camZoom, tableau); // Calcule le décalage centré.
			camX = b.x; // Met à jour camX.
			camY = b.y; // Met à jour camY.
			appliquerCamera(); // Met à jour le DOM si déjà monté.
		} // Fin centrerSurRegion.

		function sauvegarder() { // Sauvegarde le brouillon courant dans localStorage.
			ecrireBrouillon(calculerOps(base, etat)); // Enregistre les ops dans localStorage.
		} // Fin sauvegarder.

		function synchroniserClassesPleinEcran() { // Met à jour les classes CSS du mode plein écran et des panneaux.
			boite.classList.toggle("hc-plein-ecran", pleinEcran); // Active ou retire le plein écran.
			boite.classList.toggle("hc-pe-apercu", pleinEcran && pleinEcranVue === "apercu"); // Bascule vers l'aperçu parchemin.
			boite.classList.toggle("hc-pe-menu-ouvert", pleinEcran && menuOuvert); // Ouvre ou ferme le menu gauche.
			boite.classList.toggle("hc-pe-panneau-ouvert", pleinEcran && panneauDroitOuvert); // Ouvre ou ferme le panneau droit.
			if (btnMenuPe) btnMenuPe.setAttribute("aria-expanded", String(Boolean(pleinEcran && menuOuvert))); // Accessibilité bouton ☰.
		} // Fin synchroniserClassesPleinEcran.

		function entrerPleinEcran(vueInitiale) { // Passe la carte en plein écran (API Fullscreen ou repli fixed).
			pleinEcran = true; // Active l'état plein écran.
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
			pleinEcran = false; // Désactive l'état plein écran.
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

		document.addEventListener("fullscreenchange", function () { // Synchronise si Échap quitte le plein écran natif.
			if (pleinEcran && natifFullscreenActif && !document.fullscreenElement) { // L'utilisateur a quitté le plein écran natif.
				quitterPleinEcran(); // Rétablit l'interface normale.
			} // Fin test sortie native.
		}); // Fin fullscreenchange.

		window.addEventListener("keydown", function (e) { // Touche Échap pour quitter le plein écran (y compris repli iframe).
			if (e.key === "Escape" && pleinEcran) { // Si Échap en plein écran.
				e.preventDefault(); // Empêche un autre comportement par défaut.
				quitterPleinEcran(); // Quitte le plein écran.
			} // Fin test Échap.
		}); // Fin écouteur clavier.

		function libelleMode() { // Phrase courte expliquant le mode actif et l'échelle des distances.
			const echelle = " Échelle : " + PCT_PAR_JOUR + " % = 1 jour de marche."; // Rappel de l'échelle des distances.
			if (mode === "deplacer") return "Glisse le fond ou utilise les flèches pour bouger la caméra. Glisse une case, un sommet de région ou une route libre." + echelle; // Aide mode déplacer.
			if (mode === "region") { // Aide tracé de région.
				if (traceRegionEnCours.length === 0) return "Clique les coins de la nouvelle région un par un sur la carte."; // Début tracé.
				if (traceRegionEnCours.length < 3) return "Continue de cliquer les coins (" + traceRegionEnCours.length + " posé" + (traceRegionEnCours.length > 1 ? "s" : "") + ", au moins 3 pour fermer)."; // Moins de 3 points.
				return "Clique encore un coin, clique le 1er point ou « Fermer la frontière » pour créer la région."; // Prêt à fermer.
			} // Fin aide région.
			if (mode === "route_cases") return (departTrait ? "Touche le 2e lieu pour tracer la route." : "Touche le 1er lieu de la route.") + echelle; // Aide route 2 lieux.
			if (mode === "riviere_cases") return departTrait ? "Touche le 2e lieu pour tracer la rivière." : "Touche le 1er lieu de la rivière."; // Aide rivière 2 lieux.
			if (mode === "route_libre") return "Dessine une route directement sur la carte (glisser)."; // Aide route libre.
			if (mode === "riviere_libre") return "Dessine une rivière directement sur la carte (glisser)."; // Aide rivière libre.
			return ""; // Chaîne vide par défaut.
		} // Fin libelleMode.

		function terminerTraceRegion() { // Ferme la frontière tracée et crée la nouvelle région.
			if (traceRegionEnCours.length < 3) return; // Exige au moins 3 sommets.
			const idxCouleur = (etat.regions || []).length % COULEURS_REGIONS.length; // Choisit une couleur distincte.
			const nomDefaut = "Région " + ((etat.regions || []).length + 1); // Nom provisoire modifiable dans la fiche.
			const reg = { // Objet région créé.
				id: nouvelId("region"), // Identifiant unique.
				nom: nomDefaut, // Nom provisoire.
				couleur: COULEURS_REGIONS[idxCouleur], // Couleur de frontière.
				points: traceRegionEnCours.slice() // Copie des sommets tracés.
			}; // Fin objet région.
			etat.regions.push(reg); // Ajoute la région à l'état.
			traceRegionEnCours = []; // Vide le tracé en cours.
			mode = "deplacer"; // Revient au mode déplacer pour ajuster les points si besoin.
			selectionRegion = reg.id; // Ouvre la fiche de la nouvelle région.
			selection = ""; // Désélectionne tout lieu.
			selectionTrait = ""; // Désélectionne tout trait.
			confirmRegionId = ""; // Réinitialise la confirmation.
			etat.lieux.forEach(function (l) { // Assigne les lieux qui tombent dans cette nouvelle région.
				if (pointDansPolygone(l.x, l.y, reg.points)) l.region = reg.nom; // Met à jour la région du lieu.
			}); // Fin boucle lieux.
			if (pleinEcran) { // En plein écran, ouvre le panneau droit pour renommer et choisir la couleur.
				panneauDroitOuvert = true; // Ouvre le panneau droit.
				synchroniserClassesPleinEcran(); // Applique la classe CSS.
			} // Fin test plein écran.
			sauvegarder(); // Sauvegarde dans localStorage.
			dessinerTout(); // Redessine toute l'interface.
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
				'🌍 Toute la carte (' + etat.lieux.length + ')</button>'; // Libellé et compteur total.
			const ongletsHtml = ongletCompletHtml + regs.map(function (r) { // Génère un bouton par région.
				const nb = lieuxDeRegion(r).length; // Compte les lieux de la région.
				const regObj = trouverRegionParNom(r); // Cherche la couleur de la région.
				const pastille = regObj ? '<span class="hc-region-pastille" style="background:' + echapper(regObj.couleur) + '"></span>' : ''; // Pastille couleur.
				return '<button type="button" class="hc-region-onglet" data-region="' + echapper(r) + '" aria-selected="' + (r === regionActive) + '">' + // Bouton d'onglet.
					pastille + echapper(libelleRegion(r)) + ' (' + nb + ')</button>'; // Pastille, nom et compteur.
			}).join(""); // Assemble les onglets.

			const regActiveObj = trouverRegionParNom(regionActive); // Objet région si une région seule est affichée.
			const actionsHtml = '<div class="hc-region-actions">' + // Conteneur des actions de région.
				'<button type="button" class="at-btn hc-reg-btn-tracer">+ Tracer une région</button>' + // Lance l'outil Région.
				(regActiveObj ? '<button type="button" class="at-btn hc-reg-btn-fiche">Modifier la région</button>' : '') + // Ouvre la fiche de la région active.
				'</div>'; // Fin actions.

			zRegions.innerHTML = ongletsHtml + actionsHtml; // Injecte le HTML dans la barre.

			zRegions.querySelectorAll(".hc-region-onglet").forEach(function (b) { // Branche le clic sur chaque onglet.
				b.addEventListener("click", function () { // Au clic sur une région.
					regionActive = this.dataset.region; // Change la région active.
					selectionTrait = ""; // Désélectionne un éventuel trait.
					const regObj = trouverRegionParNom(regionActive); // Cherche la région correspondante.
					if (regObj) { // Si on entre dans une région précise.
						selectionRegion = regObj.id; // Sélectionne cette région.
						selection = ""; // Laisse la fiche sur la région.
					} else { // En Toute la carte ou Sans région.
						selectionRegion = ""; // Désélectionne la région.
						const dansReg = lieuxDeRegion(regionActive); // Lieux de la vue.
						selection = dansReg.length ? dansReg[0].id : ""; // Sélectionne le 1er lieu.
					} // Fin test région.
					dessinerTout(); // Redessine tout.
					centrerSurRegion(); // Centre la caméra sur la région choisie.
				}); // Fin clic onglet.
			}); // Fin boucle onglets.

			const bTracer = zRegions.querySelector(".hc-reg-btn-tracer"); // Bouton + Tracer une région.
			if (bTracer) bTracer.addEventListener("click", function () { // Active l'outil Région sur Toute la carte.
				regionActive = VUE_COMPLETE; // Affiche toute la carte pour tracer librement.
				mode = "region"; // Active le mode tracé de région.
				traceRegionEnCours = []; // Vide un éventuel tracé précédent.
				departTrait = ""; // Réinitialise le départ d'un trait.
				dessinerTout(); // Redessine tout.
			}); // Fin clic tracer.

			const bFicheReg = zRegions.querySelector(".hc-reg-btn-fiche"); // Bouton Modifier la région.
			if (bFicheReg && regActiveObj) bFicheReg.addEventListener("click", function () { // Ouvre la fiche de la région active.
				selectionRegion = regActiveObj.id; // Sélectionne la région.
				selection = ""; // Désélectionne tout lieu.
				selectionTrait = ""; // Désélectionne tout trait.
				dessinerTout(); // Redessine plateau et fiche.
			}); // Fin clic fiche région.
		} // Fin dessinerRegions.

		function dessinerOutils() { // Barre d'outils en haut de la carte.
			const btns = [ // Modes disponibles.
				["deplacer", "✋ Déplacer / Ouvrir"], // Déplacer caméra, lieux, sommets et traits.
				["region", "🗺️ Région"], // Tracer les coins d'une nouvelle région.
				["route_cases", "━ Route (2 lieux)"], // Relier 2 lieux par une route.
				["riviere_cases", "〰 Rivière (2 lieux)"], // Relier 2 lieux par une rivière.
				["route_libre", "✏ Route (libre)"], // Dessiner une route libre.
				["riviere_libre", "🌊 Rivière (libre)"] // Dessiner une rivière libre.
			]; // Fin liste boutons.
			const filtreHtml = '<select class="at-champ hc-filtre-type" title="Filtre secondaire par type de lieu">' + // Filtre secondaire par type.
				'<option value="">Tous les types</option>' + // Option sans filtre.
				TYPES_LIEUX.filter(function (opt) { return opt[0] !== ""; }).map(function (opt) { // Liste les types de lieux.
					return '<option value="' + echapper(opt[0]) + '"' + (filtreType === opt[0] ? ' selected' : '') + '>' + echapper(opt[1]) + '</option>'; // Option type.
				}).join("") + '</select>'; // Fin select filtre.

			zOutils.innerHTML = btns.map(function (b) { // Génère les boutons de mode.
				return '<button type="button" class="at-btn" data-mode="' + b[0] + '" aria-pressed="' + (mode === b[0]) + '">' + b[1] + '</button>'; // Bouton mode.
			}).join("") + // Assemble les boutons.
				filtreHtml + // Ajoute le filtre secondaire par type.
				'<button type="button" class="at-btn at-btn-or hc-btn-ajouter" style="margin-left:auto">' + (ajoutOuvert ? "Fermer l'ajout" : "+ Ajouter un lieu") + '</button>' + // Bouton ajouter lieu.
				'<button type="button" class="at-btn hc-btn-plein-ecran" title="Afficher la carte en plein écran">⛶ Plein écran</button>'; // Bouton plein écran éditeur.

			let aideActions = ""; // Boutons d'action inline pendant le tracé d'une région.
			if (mode === "region" && traceRegionEnCours.length > 0) { // Si des points sont déjà posés.
				aideActions = (traceRegionEnCours.length >= 3 ? ' <button type="button" class="at-btn at-btn-or hc-reg-fermer-trace" style="min-height:28px;padding:3px 10px;font-size:13px">Fermer la frontière</button>' : '') + // Fermer le polygone.
					' <button type="button" class="at-btn hc-reg-annuler-trace" style="min-height:28px;padding:3px 10px;font-size:13px">Annuler le tracé</button>'; // Annuler le tracé.
			} // Fin test tracé en cours.
			zAide.innerHTML = echapper(libelleMode()) + aideActions; // Met à jour la ligne d'aide.

			const bFermerTrace = zAide.querySelector(".hc-reg-fermer-trace"); // Bouton fermer la frontière.
			if (bFermerTrace) bFermerTrace.addEventListener("click", terminerTraceRegion); // Ferme et crée la région.
			const bAnnTrace = zAide.querySelector(".hc-reg-annuler-trace"); // Bouton annuler le tracé.
			if (bAnnTrace) bAnnTrace.addEventListener("click", function () { // Vide le tracé en cours.
				traceRegionEnCours = []; // Réinitialise les points.
				dessinerOutils(); // Met à jour l'aide.
				dessinerPlateau(); // Efface le tracé temporaire.
			}); // Fin clic annuler tracé.

			const selFiltre = zOutils.querySelector(".hc-filtre-type"); // Sélecteur de filtre par type.
			if (selFiltre) selFiltre.addEventListener("change", function () { // Au changement de filtre.
				filtreType = this.value; // Met à jour le filtre actif.
				dessinerPlateau(); // Atténue les lieux hors filtre.
			}); // Fin change filtre.

			zOutils.querySelectorAll("[data-mode]").forEach(function (b) { // Branche les clics de mode.
				b.addEventListener("click", function () { // Au clic sur un outil.
					mode = this.dataset.mode; // Active le mode choisi.
					departTrait = ""; // Réinitialise le départ d'un trait.
					if (mode !== "region") traceRegionEnCours = []; // Nettoie un tracé non terminé.
					dessinerOutils(); // Met à jour l'état actif des boutons.
					dessinerPlateau(); // Met à jour le curseur du plateau.
				}); // Fin clic mode.
			}); // Fin boucle modes.
			const btnAjout = zOutils.querySelector(".hc-btn-ajouter"); // Bouton d'ouverture du tiroir d'ajout.
			if (btnAjout) { // Si présent.
				btnAjout.addEventListener("click", function () { // Au clic.
					ajoutOuvert = !ajoutOuvert; // Bascule le tiroir.
					dessinerOutils(); // Met à jour le libellé.
					dessinerAjout(); // Affiche ou masque le tiroir.
				}); // Fin clic ajout.
			} // Fin test bouton ajout.
			const btnPe = zOutils.querySelector(".hc-btn-plein-ecran"); // Bouton Plein écran de l'éditeur.
			if (btnPe) btnPe.addEventListener("click", function () { entrerPleinEcran("editeur"); }); // Ouvre le plein écran sur l'éditeur.
		} // Fin dessinerOutils.

		function htmlFormulaireAjout() { // Génère le HTML du formulaire d'ajout de lieu (partagé normal/plein écran).
			const regOptions = ['<option value="">Auto (d\'après la frontière)</option>'].concat((etat.regions || []).map(function (r) { // Options de régions.
				const sel = r.nom === regionActive ? ' selected' : ''; // Pré-sélectionne la région active.
				return '<option value="' + echapper(r.nom) + '"' + sel + '>' + echapper(r.nom) + '</option>'; // Option région.
			})).join(""); // Assemble les options.
			return '<form class="hc-tiroir-ajout">' + // Formulaire d'ajout.
				'<div class="hc-champ" style="flex:1;min-width:160px"><label>Nom du nouveau lieu</label><input type="text" class="at-champ hc-ajout-nom" required placeholder="Ex : Tour du Guet"></div>' + // Champ nom.
				'<div class="hc-champ" style="min-width:160px"><label>Région</label><select class="at-champ hc-ajout-region">' + regOptions + '</select></div>' + // Sélecteur région.
				'<button type="submit" class="at-btn at-btn-or">Créer le lieu</button>' + // Bouton créer.
				'</form>'; // Fin formulaire.
		} // Fin htmlFormulaireAjout.

		function brancherFormulaireAjout(conteneur) { // Branche la soumission du formulaire d'ajout de lieu.
			const form = conteneur ? conteneur.querySelector("form.hc-tiroir-ajout") : null; // Récupère le formulaire.
			if (!form) return; // Sort si absent.
			form.addEventListener("submit", function (e) { // À la soumission.
				e.preventDefault(); // Empêche le rechargement.
				const nom = form.querySelector(".hc-ajout-nom").value.trim(); // Nom du nouveau lieu.
				if (!nom) return; // Ignore si vide.
				const regionChoisie = form.querySelector(".hc-ajout-region").value.trim(); // Région saisie ou auto.
				const tableau = tableauActif(); // Fenêtre caméra pour placer au centre visible.
				const vw = tableau && tableau.clientWidth ? tableau.clientWidth : 800; // Largeur visible.
				const vh = tableau && tableau.clientHeight ? tableau.clientHeight : 470; // Hauteur visible.
				const cx = arrondir1(borner((((vw / 2 - camX) / camZoom) / MONDE_L) * 100, 3, 97)); // Coordonnée X au centre de la vue.
				const cy = arrondir1(borner((((vh / 2 - camY) / camZoom) / MONDE_H) * 100, 3, 97)); // Coordonnée Y au centre de la vue.
				const region = regionChoisie || regionPourPoint(etat.regions, cx, cy); // Calcule la région si auto.
				const id = nouvelId("lieu"); // Nouvel identifiant unique.
				etat.lieux.push({ // Ajoute le lieu dans l'état.
					id: id, nom: nom, x: cx, y: cy, region: region, type: "", // Position et identité.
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
			if (regionActive === VUE_COMPLETE) return etat.traits; // En carte complète, tous les traits sont visibles.
			return etat.traits.filter(function (t) { // Parcourt tous les traits.
				if (t.mode === "libre") return true; // Les traits libres restent visibles sur le monde.
				return idsRegion[t.de] || idsRegion[t.vers]; // Un trait 2 lieux est visible si un bout est dans la région.
			}); // Fin filtre.
		} // Fin traitsVisiblesDansRegion.

		function contenuSvgTraits(idsRegion) { // Génère les lignes SVG, étiquettes de distance et zones de clic.
			return traitsVisiblesDansRegion(idsRegion).map(function (t) { // Parcourt les traits visibles.
				const estRiv = t.genre === "riviere"; // Détermine si rivière.
				const couleur = estRiv ? "#60a5fa" : "#dab867"; // Bleu pour rivière, doré pour route.
				const tirets = estRiv ? "" : ' stroke-dasharray="12 8"'; // Tirets pour les routes.
				const epais = estRiv ? "7" : "6"; // Épaisseur du trait en pixels monde.
				const clsSel = t.id === selectionTrait ? " hc-trait-sel" : ""; // Classe si sélectionné.
				if (t.mode === "cases") { // Trait reliant deux lieux.
					const a = trouverLieu(etat, t.de); // Lieu de départ.
					const b = trouverLieu(etat, t.vers); // Lieu d'arrivée.
					if (!a || !b) return ""; // Ignore si un lieu manque.
					const x1 = (a.x / 100) * MONDE_L; // Coordonnée X1 en pixels.
					const y1 = (a.y / 100) * MONDE_H; // Coordonnée Y1 en pixels.
					const x2 = (b.x / 100) * MONDE_L; // Coordonnée X2 en pixels.
					const y2 = (b.y / 100) * MONDE_H; // Coordonnée Y2 en pixels.
					let etiquetteHtml = ""; // Étiquette de distance affichée sur les routes.
					if (!estRiv) { // Affiche les jours de marche sur chaque route.
						const infoD = distanceRoute(etat, t); // Distance manuelle ou calculée.
						const mx = (x1 + x2) / 2; // Milieu horizontal de la route.
						const my = (y1 + y2) / 2; // Milieu vertical de la route.
						const texteDist = infoD.jours + " j" + (infoD.manuelle ? " ✎" : ""); // Texte lisible.
						const larg = Math.max(38, texteDist.length * 7 + 12); // Largeur du cartouche.
						etiquetteHtml = '<rect x="' + (mx - larg / 2) + '" y="' + (my - 10) + '" width="' + larg + '" height="20" rx="5" ry="5" fill="#161412" stroke="' + (infoD.manuelle ? "#ffd27a" : "#dab867") + '" stroke-width="1" opacity="0.92" pointer-events="none"/>' + // Fond du cartouche.
							'<text x="' + mx + '" y="' + my + '" fill="#ffd27a" font-size="11" font-weight="700" text-anchor="middle" dominant-baseline="central" pointer-events="none">' + echapper(texteDist) + '</text>'; // Distance en jours.
					} // Fin étiquette route.
					return '<g class="hc-trait-g' + clsSel + '" data-trait-id="' + echapper(t.id) + '">' + // Groupe cliquable.
						'<line x1="' + x1 + '" y1="' + y1 + '" x2="' + x2 + '" y2="' + y2 + '" stroke="' + couleur + '" stroke-width="' + epais + '"' + tirets + ' stroke-linecap="round" opacity="0.88" pointer-events="none"/>' + // Ligne visible.
						etiquetteHtml + // Étiquette de distance éventuelle.
						'<line class="hc-trait-zone" x1="' + x1 + '" y1="' + y1 + '" x2="' + x2 + '" y2="' + y2 + '" stroke="transparent" stroke-width="22" stroke-linecap="round"/>' + // Zone large de clic.
						'</g>'; // Fin groupe.
				} // Fin mode cases.
				if (Array.isArray(t.points) && t.points.length >= 2) { // Trait dessiné à main levée.
					const pts = t.points.map(function (p) { return ((p[0] / 100) * MONDE_L) + "," + ((p[1] / 100) * MONDE_H); }).join(" "); // Convertit en pixels.
					return '<g class="hc-trait-g' + clsSel + '" data-trait-id="' + echapper(t.id) + '">' + // Groupe cliquable.
						'<polyline points="' + pts + '" fill="none" stroke="' + couleur + '" stroke-width="' + epais + '"' + tirets + ' stroke-linecap="round" stroke-linejoin="round" opacity="0.88" pointer-events="none"/>' + // Polyligne visible.
						'<polyline class="hc-trait-zone" points="' + pts + '" fill="none" stroke="transparent" stroke-width="22" stroke-linecap="round" stroke-linejoin="round"/>' + // Zone large de clic.
						'</g>'; // Fin groupe.
				} // Fin mode libre.
				return ""; // Cas vide.
			}).join(""); // Assemble tout le SVG.
		} // Fin contenuSvgTraits.

		function contenuSvgRegionsEditeur() { // Génère les frontières, noms et sommets déplaçables des régions sur l'éditeur.
			const regsSvg = regionsVisibles().map(function (r) { // Parcourt les régions visibles.
				if (!Array.isArray(r.points) || r.points.length < 3) return ""; // Ignore les polygones incomplets.
				const pts = r.points.map(function (p) { // Convertit chaque sommet en pixels monde.
					return ((p.x / 100) * MONDE_L).toFixed(1) + "," + ((p.y / 100) * MONDE_H).toFixed(1); // Paire x,y.
				}).join(" "); // Chaîne de points SVG.
				const estSel = r.id === selectionRegion; // Indique si cette région est sélectionnée.
				const centre = centrePolygone(r.points); // Centre de la zone pour écrire le nom.
				const cx = (centre.x / 100) * MONDE_L; // Centre X en pixels.
				const cy = (centre.y / 100) * MONDE_H; // Centre Y en pixels.
				const sommetsHtml = (estSel && mode !== "region") ? r.points.map(function (p, idx) { // Poignées des sommets si sélectionnée.
					const sx = (p.x / 100) * MONDE_L; // X du sommet.
					const sy = (p.y / 100) * MONDE_H; // Y du sommet.
					return '<circle class="hc-region-sommet" data-region-id="' + echapper(r.id) + '" data-sommet-idx="' + idx + '" cx="' + sx.toFixed(1) + '" cy="' + sy.toFixed(1) + '" r="8" fill="#161412" stroke="' + echapper(r.couleur) + '" stroke-width="3"/>'; // Poignée ronde.
				}).join("") : ""; // Aucun sommet si non sélectionnée.
				return '<g class="hc-region-g" data-region-id="' + echapper(r.id) + '">' + // Groupe de la région.
					'<polygon points="' + pts + '" fill="' + echapper(r.couleur) + '" fill-opacity="' + (estSel ? "0.16" : "0.08") + '" stroke="' + echapper(r.couleur) + '" stroke-width="' + (estSel ? "5" : "4") + '" stroke-linejoin="round" pointer-events="none"/>' + // Zone et frontière épaisse.
					'<polygon class="hc-region-zone" data-region-id="' + echapper(r.id) + '" points="' + pts + '" fill="none" stroke="transparent" stroke-width="20" stroke-linejoin="round"/>' + // Zone cliquable sur la bordure.
					'<text class="hc-region-label" x="' + cx.toFixed(1) + '" y="' + cy.toFixed(1) + '" fill="' + echapper(r.couleur) + '" stroke="#14101d" stroke-width="5" paint-order="stroke" font-size="22" font-weight="800" text-anchor="middle" opacity="0.88">' + echapper(r.nom.toUpperCase()) + '</text>' + // Nom écrit dans la zone.
					sommetsHtml + // Sommets déplaçables éventuels.
					'</g>'; // Fin groupe région.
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

			return regsSvg + traceHtml; // Retourne les régions et le tracé en cours.
		} // Fin contenuSvgRegionsEditeur.

		function contenuSvgPlateau(idsRegion) { // Assemble régions puis traits dans le calque SVG de l'éditeur.
			return contenuSvgRegionsEditeur() + contenuSvgTraits(idsRegion); // Régions dessous, traits dessus.
		} // Fin contenuSvgPlateau.

		function dessinerPlateau() { // Dessine la carte de la région avec caméra déplaçable.
			assurerRegionValide(); // Vérifie la région active.
			const dansReg = lieuxDeRegion(regionActive); // Lieux de la région affichée.
			const idsRegion = {}; // Dictionnaire des ids de la région active.
			dansReg.forEach(function (l) { idsRegion[l.id] = true; }); // Remplit le dictionnaire.

			const voisinsIds = {}; // Lieux d'autres régions reliés par une route visible.
			etat.traits.forEach(function (t) { // Cherche les voisins reliés.
				if (t.mode !== "cases") return; // Seulement les traits entre 2 lieux.
				if (idsRegion[t.de] && !idsRegion[t.vers]) voisinsIds[t.vers] = true; // Ajoute le voisin d'arrivée.
				if (idsRegion[t.vers] && !idsRegion[t.de]) voisinsIds[t.de] = true; // Ajoute le voisin de départ.
			}); // Fin boucle traits.

			const cols = detecterCollisions(dansReg); // Détecte les lieux qui se touchent dans la vue active.
			const clsLibre = (mode === "route_libre" || mode === "riviere_libre") ? " hc-mode-libre" : ""; // Classe dessin libre.
			const clsRegion = mode === "region" ? " hc-mode-region" : ""; // Classe tracé de région.
			const clsDezoome = camZoom < ZOOM_SEUIL_PETITS ? " hc-dezoome" : ""; // Réduit les petits villages en points.
			const casesHtml = dansReg.map(function (l) { // Cases interactives de la région.
				const tLieu = devinerTypeLieu(l); // Type automatique ou choisi.
				const infoT = tailleLieu(tLieu); // Taille et statut majeur/petit.
				const clsSel = l.id === selection ? " hc-sel" : ""; // Surbrillance si sélectionné.
				const clsDep = l.id === departTrait ? " hc-depart" : ""; // Surbrillance si 1er lieu d'un trait.
				const clsCol = cols.ids[l.id] ? " hc-case-collision" : ""; // Alerte collision.
				const clsFiltre = (filtreType && tLieu !== filtreType) ? " hc-case-filtre-masque" : ""; // Atténue si hors filtre type.
				const clsTaille = infoT.majeur ? " hc-case-majeur" : " hc-case-petit"; // Classe selon taille.
				return '<div class="hc-case' + clsSel + clsDep + clsCol + clsFiltre + clsTaille + '" data-id="' + echapper(l.id) + '" style="left:' + l.x + '%;top:' + l.y + '%">' + // Case positionnée.
					'<span class="hc-case-nom">' + echapper(l.nom) + '</span>' + // Nom du lieu.
					(l.region ? '<span class="hc-case-reg">' + echapper(l.region) + '</span>' : '') + // Région discrète.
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

			zPlateau.innerHTML = '<div class="hc-tableau' + clsLibre + clsRegion + clsDezoome + '" tabindex="0" aria-label="Carte de la région, glisser ou utiliser les flèches pour déplacer la caméra, Ctrl+molette pour zoomer">' + // Fenêtre caméra.
				'<div class="hc-monde" style="transform:translate3d(' + camX + 'px,' + camY + 'px,0) scale(' + camZoom + ')">' + // Monde déplacé et zoomé par la caméra.
				'<svg class="hc-svg" viewBox="0 0 ' + MONDE_L + ' ' + MONDE_H + '">' + contenuSvgPlateau(idsRegion) + '</svg>' + // Calque SVG des régions et traits.
				voisinsHtml + // Repères voisins cliquables.
				casesHtml + // Cases des lieux de la région.
				'</div>' + // Fin monde.
				'<div class="hc-cam-info">' + // Contrôle caméra et zoom.
				'<button type="button" class="hc-cam-btn hc-zoom-moins" title="Dézoomer">−</button>' + // Bouton dézoomer.
				'<span class="hc-zoom-val">' + Math.round(camZoom * 100) + '%</span>' + // Zoom courant.
				'<button type="button" class="hc-cam-btn hc-zoom-plus" title="Zoomer">+</button>' + // Bouton zoomer.
				'<button type="button" class="hc-cam-btn hc-btn-centrer">Centrer</button>' + // Bouton centrer.
				'</div>' + // Fin contrôle caméra.
				'</div>'; // Fin tableau.

			const tableau = zPlateau.querySelector(".hc-tableau"); // Fenêtre caméra.
			const svg = tableau.querySelector(".hc-svg"); // Calque SVG.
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
					if (mode === "route_libre" || mode === "riviere_libre" || mode === "region") return; // Laisse le tracé gérer.
					e.stopPropagation(); // Empêche le pan de la caméra.
					const id = el.dataset.id; // Id du lieu touché.
					const lieu = trouverLieu(etat, id); // Objet lieu.
					if (!lieu) return; // Sécurité.

					const startX = e.clientX; // Position souris départ X.
					const startY = e.clientY; // Position souris départ Y.
					const origX = lieu.x; // Position lieu départ X (%).
					const origY = lieu.y; // Position lieu départ Y (%).
					let aBouge = false; // Indique si on a glissé ou juste cliqué.
					if (el.setPointerCapture) { try { el.setPointerCapture(e.pointerId); } catch (err) {} } // Capture le pointeur.

					function surMove(ev) { // Pendant le glisser.
						if (mode !== "deplacer") return; // Glisser uniquement en mode déplacer.
						const dx = ev.clientX - startX; // Écart X en pixels.
						const dy = ev.clientY - startY; // Écart Y en pixels.
						if (!aBouge && Math.hypot(dx, dy) < 5) return; // Seuil anti-tremblement.
						aBouge = true; // Confirme le glisser.
						lieu.x = arrondir1(borner(origX + (dx / (MONDE_L * camZoom)) * 100, 2, 98)); // Nouvelle position X.
						lieu.y = arrondir1(borner(origY + (dy / (MONDE_H * camZoom)) * 100, 2, 98)); // Nouvelle position Y.
						el.style.left = lieu.x + "%"; // Met à jour la case à l'écran.
						el.style.top = lieu.y + "%"; // Met à jour la case à l'écran.
						svg.innerHTML = contenuSvgPlateau(idsRegion); // Met à jour régions et traits en direct.
						dessinerCollisions(); // Met à jour l'alerte de collision en direct.
						actualiserSvgApercu(); // Met à jour l'aperçu parchemin en direct.
					} // Fin surMove.

					function surUp() { // Fin de l'appui.
						window.removeEventListener("pointermove", surMove); // Nettoie l'écouteur move.
						window.removeEventListener("pointerup", surUp); // Nettoie l'écouteur up.
						if (aBouge) { // Si la case a été déplacée.
							lieu.region = regionPourPoint(etat.regions, lieu.x, lieu.y); // Recalcule la région où tombe le lieu.
							sauvegarder(); // Sauvegarde le brouillon.
							dessinerTout(); // Rafraîchit onglets, plateau, fiche et pied.
						} else { // Sinon c'était un clic simple.
							gererClicLieu(id); // Traite le clic selon le mode.
						} // Fin test mouvement.
					} // Fin surUp.

					window.addEventListener("pointermove", surMove); // Écoute le déplacement.
					window.addEventListener("pointerup", surUp); // Écoute le relâchement.
				}); // Fin pointerdown case.
			}); // Fin boucle cases.

			// Déplacement des sommets d'une région sélectionnée.
			svg.querySelectorAll(".hc-region-sommet").forEach(function (c) { // Parcourt chaque sommet de région.
				c.addEventListener("pointerdown", function (e) { // Début de déplacement d'un sommet.
					if (mode !== "deplacer") return; // Actif uniquement en mode déplacer.
					e.stopPropagation(); // Empêche le pan de la caméra.
					const reg = trouverRegion(c.dataset.regionId); // Région propriétaire.
					const idx = parseInt(c.dataset.sommetIdx, 10); // Indice du sommet.
					if (!reg || isNaN(idx) || !reg.points[idx]) return; // Sécurité.
					const startX = e.clientX; // Souris départ X.
					const startY = e.clientY; // Souris départ Y.
					const origX = reg.points[idx].x; // Sommet départ X (%).
					const origY = reg.points[idx].y; // Sommet départ Y (%).
					let aBouge = false; // Indique si le sommet a bougé.

					function surMoveSommet(ev) { // Pendant le déplacement du sommet.
						const dx = ev.clientX - startX; // Écart X.
						const dy = ev.clientY - startY; // Écart Y.
						if (!aBouge && Math.hypot(dx, dy) < 3) return; // Seuil anti-tremblement.
						aBouge = true; // Confirme le mouvement.
						reg.points[idx].x = arrondir1(borner(origX + (dx / (MONDE_L * camZoom)) * 100, 1, 99)); // Nouvelle coordonnée X.
						reg.points[idx].y = arrondir1(borner(origY + (dy / (MONDE_H * camZoom)) * 100, 1, 99)); // Nouvelle coordonnée Y.
						svg.innerHTML = contenuSvgPlateau(idsRegion); // Met à jour la frontière en direct.
						actualiserSvgApercu(); // Met à jour l'aperçu parchemin en direct.
					} // Fin surMoveSommet.

					function surUpSommet() { // Fin du déplacement du sommet.
						window.removeEventListener("pointermove", surMoveSommet); // Nettoie move.
						window.removeEventListener("pointerup", surUpSommet); // Nettoie up.
						if (aBouge) { // Si la frontière a été modifiée.
							recalculerRegionsLieux(); // Met à jour l'appartenance des lieux à la frontière.
							sauvegarder(); // Sauvegarde le brouillon.
							dessinerTout(); // Redessine tout avec les nouveaux écouteurs SVG.
						} // Fin test mouvement.
					} // Fin surUpSommet.

					window.addEventListener("pointermove", surMoveSommet); // Écoute move.
					window.addEventListener("pointerup", surUpSommet); // Écoute up.
				}); // Fin pointerdown sommet.
			}); // Fin boucle sommets.

			// Sélection d'une région en cliquant sur sa frontière.
			svg.querySelectorAll(".hc-region-zone").forEach(function (z) { // Parcourt les bordures de régions.
				z.addEventListener("pointerdown", function (e) { // Au clic sur une bordure.
					if (mode !== "deplacer") return; // Actif uniquement en mode déplacer.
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

			// Clic et déplacement des routes/rivières directement sur le SVG.
			svg.querySelectorAll(".hc-trait-g").forEach(function (g) { // Parcourt chaque groupe de trait.
				g.addEventListener("pointerdown", function (e) { // Au clic sur un trait.
					if (mode !== "deplacer") return; // Actif uniquement en mode déplacer.
					e.stopPropagation(); // Empêche le pan de la caméra.
					const tid = g.dataset.traitId; // Id du trait touché.
					const trait = trouverTrait(etat, tid); // Objet trait.
					if (!trait) return; // Sécurité.

					const startX = e.clientX; // Position souris départ X.
					const startY = e.clientY; // Position souris départ Y.
					const origPoints = trait.mode === "libre" ? copier(trait.points) : null; // Copie des points si libre.
					let aBouge = false; // Indique si le trait libre a été déplacé.

					function surMove(ev) { // Pendant le glisser d'un trait libre.
						if (trait.mode !== "libre") return; // Seuls les traits libres se déplacent directement.
						const dx = ev.clientX - startX; // Écart X en pixels.
						const dy = ev.clientY - startY; // Écart Y en pixels.
						if (!aBouge && Math.hypot(dx, dy) < 5) return; // Seuil anti-tremblement.
						aBouge = true; // Confirme le déplacement.
						const dxPct = (dx / (MONDE_L * camZoom)) * 100; // Décalage X en %.
						const dyPct = (dy / (MONDE_H * camZoom)) * 100; // Décalage Y en %.
						trait.points = origPoints.map(function (p) { // Décale chaque point.
							return [arrondir1(borner(p[0] + dxPct, 1, 99)), arrondir1(borner(p[1] + dyPct, 1, 99))]; // Borne dans le monde.
						}); // Fin map points.
						renouvelerIdTraitSiBase(trait); // Renouvelle l'id si c'était un trait de base.
						svg.innerHTML = contenuSvgPlateau(idsRegion); // Met à jour le tracé en direct.
						actualiserSvgApercu(); // Met à jour l'aperçu parchemin en direct.
					} // Fin surMove trait.

					function surUp() { // Fin d'appui sur le trait.
						window.removeEventListener("pointermove", surMove); // Nettoie l'écouteur move.
						window.removeEventListener("pointerup", surUp); // Nettoie l'écouteur up.
						selectionTrait = trait.id; // Sélectionne ce trait dans la fiche.
						selection = ""; // Désélectionne le lieu.
						selectionRegion = ""; // Désélectionne la région.
						confirmTraitId = ""; // Réinitialise la confirmation.
						if (aBouge) sauvegarder(); // Sauvegarde si déplacé.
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

			// Déplacement de la caméra à la souris, tracé de région ou dessin libre sur le plateau.
			tableau.addEventListener("pointerdown", function (e) { // Appui sur le fond du plateau.
				if (tableau.focus) tableau.focus({ preventScroll: true }); // Donne le focus clavier sans scroller.
				if (mode === "region") { // Mode tracé de région : ajoute un coin ou ferme sur le 1er point.
					const rect = tableau.getBoundingClientRect(); // Rectangle du plateau à l'écran.
					const px = arrondir1(borner((((e.clientX - rect.left) - camX) / (MONDE_L * camZoom)) * 100, 1, 99)); // X en %.
					const py = arrondir1(borner((((e.clientY - rect.top) - camY) / (MONDE_H * camZoom)) * 100, 1, 99)); // Y en %.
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
				if (mode === "route_libre" || mode === "riviere_libre") { // Mode dessin à main levée.
					const rect = tableau.getBoundingClientRect(); // Rectangle du plateau à l'écran.
					const pts = [[ // Premier point converti en % du monde.
						arrondir1(borner((((e.clientX - rect.left) - camX) / (MONDE_L * camZoom)) * 100, 1, 99)), // X initial.
						arrondir1(borner((((e.clientY - rect.top) - camY) / (MONDE_H * camZoom)) * 100, 1, 99)) // Y initial.
					]]; // Fin premier point.
					const genre = mode === "riviere_libre" ? "riviere" : "route"; // Genre choisi.
					const couleur = genre === "riviere" ? "#60a5fa" : "#dab867"; // Couleur du tracé.
					const poly = document.createElementNS("http://www.w3.org/2000/svg", "polyline"); // Polyligne SVG temporaire.
					poly.setAttribute("fill", "none"); // Pas de remplissage.
					poly.setAttribute("stroke", couleur); // Couleur du trait.
					poly.setAttribute("stroke-width", "6"); // Épaisseur du trait.
					if (genre === "route") poly.setAttribute("stroke-dasharray", "12 8"); // Tirets si route.
					svg.appendChild(poly); // Ajoute au calque SVG.

					function surMoveLibre(ev) { // Pendant le tracé libre.
						const nx = arrondir1(borner((((ev.clientX - rect.left) - camX) / (MONDE_L * camZoom)) * 100, 1, 99)); // X courant.
						const ny = arrondir1(borner((((ev.clientY - rect.top) - camY) / (MONDE_H * camZoom)) * 100, 1, 99)); // Y courant.
						const dernier = pts[pts.length - 1]; // Dernier point enregistré.
						if (Math.hypot(nx - dernier[0], ny - dernier[1]) >= 1) { // Ajoute si suffisamment éloigné.
							pts.push([nx, ny]); // Ajoute le point.
							poly.setAttribute("points", pts.map(function (p) { return ((p[0] / 100) * MONDE_L) + "," + ((p[1] / 100) * MONDE_H); }).join(" ")); // Met à jour le SVG.
						} // Fin test distance.
					} // Fin surMoveLibre.

					function surUpLibre() { // Fin du tracé libre.
						window.removeEventListener("pointermove", surMoveLibre); // Nettoie move.
						window.removeEventListener("pointerup", surUpLibre); // Nettoie up.
						if (pts.length >= 2) { // Enregistre si au moins 2 points.
							const tid = nouvelId("trait"); // Nouvel id du trait.
							etat.traits.push({ id: tid, genre: genre, mode: "libre", de: "", vers: "", points: pts }); // Ajoute à l'état.
							selectionTrait = tid; // Sélectionne le nouveau trait.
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

		function contenuSvgParchemin() { // Génère tout le dessin SVG du parchemin (style B : régions sans détails discrètes).
			const dansReg = lieuxDeRegion(regionActive); // Lieux de la vue active (complète ou région).
			const idsRegion = {}; // Index des lieux de la vue.
			dansReg.forEach(function (l) { idsRegion[l.id] = true; }); // Remplit l'index.
			const cols = detecterCollisions(dansReg); // Détecte les lieux qui se touchent.
			const dezoome = camZoom < ZOOM_SEUIL_PETITS; // Mode dézoomé : petits lieux en points sans nom.

			const fond = '<defs><radialGradient id="hc-grad-parch" cx="50%" cy="50%" r="65%">' + // Dégradé crème du parchemin.
				'<stop offset="0%" stop-color="' + PALETTE.parcheminCentre + '"/>' +
				'<stop offset="100%" stop-color="' + PALETTE.parcheminBord + '"/>' +
				'</radialGradient></defs>' +
				'<rect x="0" y="0" width="' + MONDE_L + '" height="' + MONDE_H + '" fill="url(#hc-grad-parch)"/>' + // Fond parchemin.
				'<rect x="10" y="10" width="' + (MONDE_L - 20) + '" height="' + (MONDE_H - 20) + '" fill="none" stroke="' + PALETTE.encre + '" stroke-width="2" stroke-dasharray="18 4 8 3" opacity="0.55"/>'; // Bordure irrégulière à l'encre.

			const taches = [[180, 140, 24], [540, 90, 18], [980, 210, 28], [1210, 680, 22], [310, 740, 26], [790, 810, 19]].map(function (t) { // Taches légères fixes.
				return '<circle cx="' + t[0] + '" cy="' + t[1] + '" r="' + t[2] + '" fill="' + PALETTE.parcheminBord + '" opacity="0.16"/>';
			}).join(""); // Assemble les taches.

			const regionsSvg = regionsVisibles().map(function (r) { // Frontières sobres en pointillés et nom de chaque région.
				if (!Array.isArray(r.points) || r.points.length < 3) return ""; // Ignore les polygones incomplets.
				const pts = r.points.map(function (p) { // Convertit chaque sommet en pixels.
					return ((p.x / 100) * MONDE_L).toFixed(1) + "," + ((p.y / 100) * MONDE_H).toFixed(1); // Paire x,y.
				}).join(" "); // Chaîne de points.
				const centre = centrePolygone(r.points); // Centre de la zone pour le titre.
				const cx = (centre.x / 100) * MONDE_L; // Centre X.
				const cy = (centre.y / 100) * MONDE_H; // Centre Y.
				return '<g class="hc-apercu-region">' + // Groupe région sur parchemin.
					'<polygon points="' + pts + '" fill="' + echapper(r.couleur) + '" fill-opacity="0.06" stroke="' + PALETTE.encre + '" stroke-width="2.5" stroke-dasharray="10 6" stroke-linejoin="round" opacity="0.72"/>' + // Frontière sobre pointillée.
					'<text x="' + cx.toFixed(1) + '" y="' + cy.toFixed(1) + '" fill="' + PALETTE.encre + '" stroke="' + PALETTE.parcheminCentre + '" stroke-width="4" paint-order="stroke" font-size="20" font-weight="700" letter-spacing="2" text-anchor="middle" opacity="0.62">' + echapper(r.nom.toUpperCase()) + '</text>' + // Nom de la région dans la zone.
					'</g>'; // Fin groupe région.
			}).join(""); // Assemble les régions.

			const traitsSvg = traitsVisiblesDansRegion(idsRegion).map(function (t) { // Dessine rivières et routes façon jeu.
				const estRiv = t.genre === "riviere"; // Rivière ou route.
				if (t.mode === "cases") { // Trait entre deux lieux.
					const a = trouverLieu(etat, t.de); // Lieu de départ.
					const b = trouverLieu(etat, t.vers); // Lieu d'arrivée.
					if (!a || !b) return ""; // Sécurité.
					const x1 = (a.x / 100) * MONDE_L; // X1.
					const y1 = (a.y / 100) * MONDE_H; // Y1.
					const x2 = (b.x / 100) * MONDE_L; // X2.
					const y2 = (b.y / 100) * MONDE_H; // Y2.
					if (estRiv) { // Rivière bleue qui serpente.
						return '<polyline points="' + svgRiviereSerpente(x1, y1, x2, y2) + '" fill="none" stroke="' + PALETTE.riviere + '" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/>';
					} // Fin rivière.
					const complet = lieuEstDetaille(a) && lieuEstDetaille(b); // Route pleine si les deux lieux ont des détails, pointillés sinon (style B).
					return '<line x1="' + x1 + '" y1="' + y1 + '" x2="' + x2 + '" y2="' + y2 + '" stroke="' + PALETTE.route + '" stroke-width="3.8" stroke-linecap="round"' + (complet ? '' : ' stroke-dasharray="7 7"') + ' opacity="0.88"/>';
				} // Fin mode cases.
				if (Array.isArray(t.points) && t.points.length >= 2) { // Trait libre.
					const pts = t.points.map(function (p) { return ((p[0] / 100) * MONDE_L).toFixed(1) + "," + ((p[1] / 100) * MONDE_H).toFixed(1); }).join(" "); // Points en pixels.
					return '<polyline points="' + pts + '" fill="none" stroke="' + (estRiv ? PALETTE.riviere : PALETTE.route) + '" stroke-width="' + (estRiv ? 8 : 3.8) + '"' + (estRiv ? '' : ' stroke-dasharray="8 6"') + ' stroke-linecap="round" stroke-linejoin="round"/>';
				} // Fin mode libre.
				return ""; // Vide.
			}).join(""); // Assemble les traits.

			const lieuxSvg = dansReg.map(function (l) { // Dessine chaque lieu selon son type et le niveau de zoom.
				const px = (l.x / 100) * MONDE_L; // X monde.
				const py = (l.y / 100) * MONDE_H; // Y monde.
				const type = devinerTypeLieu(l); // Type explicite ou déduit.
				const infoT = tailleLieu(type); // Échelle automatique et statut majeur.
				const detaille = lieuEstDetaille(l); // Style B : lieux/régions sans détails restent plus discrets.
				const estSel = l.id === selection; // Lieu sélectionné.
				const estCol = Boolean(cols.ids[l.id]); // Lieu qui touche un autre lieu.
				const op = detaille ? "1" : "0.62"; // Opacité réduite tant que les détails ne sont pas faits.

				let corps = ""; // Dessin du lieu.
				let nomSvg = ""; // Libellé du lieu.
				if (dezoome && !infoT.majeur) { // En dézoom : les petits villages deviennent des points et leur nom disparaît.
					corps = '<circle cx="0" cy="0" r="5" fill="' + (estSel ? PALETTE.toits : PALETTE.encre) + '" stroke="' + PALETTE.parcheminCentre + '" stroke-width="1.5"/>'; // Point simple.
				} else { // Zoom proche ou lieu majeur : dessin complet + nom.
					corps = '<g transform="scale(' + infoT.echelle + ')">' + svgIconeLieuParchemin(type) + '</g>'; // Icône dessinée à l'échelle du type.
					const coulNom = estSel ? PALETTE.toits : PALETTE.encre; // Rouge-tuile si sélectionné, sinon encre.
					const tailleTxt = infoT.majeur ? 15 : 13; // Taille de texte proportionnelle.
					const decalX = Math.round(22 * infoT.echelle); // Décalage à droite de l'icône.
					nomSvg = '<text x="' + decalX + '" y="4" fill="' + coulNom + '" stroke="' + PALETTE.parcheminCentre + '" stroke-width="3" paint-order="stroke" font-size="' + tailleTxt + '" font-weight="700">' + echapper(l.nom) + '</text>'; // Nom lisible sur parchemin.
				} // Fin test LOD.

				const anneauCol = estCol ? '<circle cx="0" cy="0" r="' + (infoT.rayon + 4) + '" fill="none" stroke="#c93622" stroke-width="2" stroke-dasharray="5 3"/>' : ''; // Anneau d'alerte collision.
				const anneauSel = estSel ? '<circle cx="0" cy="0" r="' + (infoT.rayon + 2) + '" fill="none" stroke="' + PALETTE.toits + '" stroke-width="2"/>' : ''; // Anneau sélection.
				return '<g class="hc-apercu-lieu" data-id="' + echapper(l.id) + '" transform="translate(' + px.toFixed(1) + ',' + py.toFixed(1) + ')" opacity="' + op + '">' + // Groupe lieu.
					anneauCol + anneauSel + corps + nomSvg + '</g>'; // Assemble.
			}).join(""); // Assemble tous les lieux.

			const rx = 56; // Position X rose des vents.
			const ry = MONDE_H - 52; // Position Y rose des vents.
			const rose = '<g transform="translate(' + rx + ',' + ry + ')" opacity="0.85">' + // Rose des vents en bas à gauche (comme fenetre_carte.gd).
				'<line x1="0" y1="-22" x2="0" y2="22" stroke="' + PALETTE.encre + '" stroke-width="2"/>' +
				'<line x1="-22" y1="0" x2="22" y2="0" stroke="' + PALETTE.encre + '" stroke-width="2"/>' +
				'<line x1="-11" y1="-11" x2="11" y2="11" stroke="' + PALETTE.encre + '" stroke-width="1.3"/>' +
				'<line x1="-11" y1="11" x2="11" y2="-11" stroke="' + PALETTE.encre + '" stroke-width="1.3"/>' +
				'<polygon points="0,-27 -5,-15 5,-15" fill="' + PALETTE.encre + '"/>' +
				'<text x="0" y="-31" text-anchor="middle" fill="' + PALETTE.encre + '" font-size="13" font-weight="700">N</text>' +
				'</g>'; // Fin rose des vents.

			return fond + taches + regionsSvg + traitsSvg + lieuxSvg + rose; // Retourne tout le SVG parchemin.
		} // Fin contenuSvgParchemin.

		function actualiserSvgApercu() { // Met à jour le SVG parchemin en direct sans recréer le conteneur zoom/pan.
			const svg = zApercu.querySelector(".hc-apercu-svg"); // SVG de l'aperçu.
			if (!svg) return; // Sort si pas encore monté.
			svg.innerHTML = contenuSvgParchemin(); // Met à jour le dessin.
			svg.querySelectorAll(".hc-apercu-lieu").forEach(function (g) { // Rend chaque lieu cliquable dans l'aperçu.
				g.addEventListener("pointerdown", function (e) { e.stopPropagation(); }); // Évite de démarrer un pan.
				g.addEventListener("click", function () { // Sélectionne ce lieu dans l'éditeur.
					selection = this.dataset.id; // Sélectionne le lieu.
					selectionTrait = ""; // Désélectionne tout trait.
					selectionRegion = ""; // Désélectionne toute région.
					if (pleinEcran) { // En plein écran, ouvre le panneau droit sur ce lieu.
						panneauDroitOuvert = true; // Ouvre le panneau droit.
						synchroniserClassesPleinEcran(); // Applique la classe CSS.
					} // Fin test plein écran.
					dessinerPlateau(); // Met à jour l'éditeur.
					dessinerFiche(); // Affiche la fiche.
					actualiserSvgApercu(); // Met à jour la surbrillance parchemin.
					if (pleinEcran && menuOuvert) dessinerMenuPleinEcran(); // Met à jour les distances dans le menu.
				}); // Fin clic lieu.
			}); // Fin boucle lieux aperçu.
		} // Fin actualiserSvgApercu.

		function dessinerApercu() { // Monte l'aperçu parchemin en direct sous l'éditeur.
			dernierZoomApercu = camZoom; // Synchronise le zoom de référence.
			zApercu.innerHTML = '<section class="hc-apercu-bloc">' + // Bloc aperçu parchemin.
				'<div class="hc-apercu-tete">' + // En-tête.
				'<strong>📜 Aperçu parchemin (comme dans le jeu)</strong>' + // Titre.
				'<div class="hc-pe-rangee">' + // Sous-conteneur info et bouton plein écran.
				'<span class="at-doux">Style B · Mise à jour en direct · Ctrl+molette / pincement pour zoomer</span>' + // Rappel.
				'<button type="button" class="at-btn hc-btn-plein-ecran-apercu" title="Afficher l\'aperçu parchemin en plein écran">⛶ Plein écran</button>' + // Bouton plein écran aperçu.
				'</div>' + // Fin sous-conteneur.
				'</div>' + // Fin en-tête.
				'<div class="hc-apercu-tableau" tabindex="0" aria-label="Aperçu parchemin de la carte">' + // Fenêtre caméra parchemin.
				'<div class="hc-apercu-monde" style="transform:translate3d(' + camX + 'px,' + camY + 'px,0) scale(' + camZoom + ')">' + // Monde parchemin.
				'<svg class="hc-apercu-svg" viewBox="0 0 ' + MONDE_L + ' ' + MONDE_H + '"></svg>' + // Calque SVG parchemin.
				'</div>' + // Fin monde.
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
			if (mode === "route_cases" || mode === "riviere_cases") { // En mode liaison 2 lieux.
				if (!departTrait) { // Premier lieu touché.
					departTrait = id; // Mémorise le départ.
					dessinerOutils(); // Met à jour l'aide.
					dessinerPlateau(); // Surligne le départ.
					return; // Attend le 2e lieu.
				} // Fin 1er lieu.
				if (departTrait !== id) { // Deuxième lieu différent.
					const tid = nouvelId("trait"); // Nouvel identifiant.
					etat.traits.push({ // Ajoute le trait entre les 2 lieux.
						id: tid, // Id unique.
						genre: mode === "riviere_cases" ? "riviere" : "route", // Route ou rivière.
						mode: "cases", // Mode 2 lieux.
						de: departTrait, // Lieu départ.
						vers: id, // Lieu arrivée.
						points: [], // Pas de points libres.
						distance: null // Distance calculée par défaut.
					}); // Fin push.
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
				: '<div class="at-doux">Tracé libre (' + t.points.length + ' points). Glisse-le sur la carte pour le déplacer.</div>'; // Indication tracé libre.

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

			zFiche.innerHTML = '<div class="hc-fiche">' + // Conteneur fiche.
				'<div class="hc-fiche-tete"><strong>' + lib + '</strong><span class="hc-coords">' + (t.mode === "cases" ? "2 lieux" : "Tracé libre") + '</span>' + // En-tête.
				(pleinEcran ? '<button type="button" class="at-btn hc-pe-fermer-fiche" title="Fermer le panneau">✕</button>' : '') + '</div>' + // Bouton fermer en plein écran.
				'<div class="hc-champ"><label>Type de tracé</label><select class="at-champ hc-t-genre">' + // Sélecteur route/rivière.
				'<option value="route"' + (t.genre === "route" ? " selected" : "") + '>Route</option>' + // Option route.
				'<option value="riviere"' + (t.genre === "riviere" ? " selected" : "") + '>Rivière</option>' + // Option rivière.
				'</select></div>' + // Fin select genre.
				blocExtremites + // Extrémités ou info libre.
				blocDistance + // Champ distance éventuel.
				'<div class="hc-retrait">' + // Zone d'effacement 2 clics.
				(enConfirm // Boutons selon l'état de confirmation.
					? '<button type="button" class="at-btn at-btn-danger hc-t-conf-eff">Confirmer l\'effacement</button><button type="button" class="at-btn hc-t-ann-eff">Annuler</button>' // 2e clic.
					: '<button type="button" class="at-btn at-btn-danger hc-t-eff">Effacer ce tracé</button>') + // 1er clic.
				'</div></div>'; // Fin fiche.

			const selGenre = zFiche.querySelector(".hc-t-genre"); // Sélecteur de genre.
			if (selGenre) selGenre.addEventListener("change", function () { // Quand le genre change.
				t.genre = this.value === "riviere" ? "riviere" : "route"; // Met à jour le genre.
				renouvelerIdTraitSiBase(t); // Renouvelle l'id si issu de base.
				selectionTrait = t.id; // Garde la sélection sur le nouvel id.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerTout(); // Redessine tout.
			}); // Fin change genre.

			const selDe = zFiche.querySelector(".hc-t-de"); // Sélecteur départ.
			if (selDe) selDe.addEventListener("change", function () { // Quand le départ change.
				if (this.value === t.vers) return; // Évite de relier un lieu à lui-même.
				t.de = this.value; // Met à jour le départ.
				renouvelerIdTraitSiBase(t); // Renouvelle l'id si issu de base.
				selectionTrait = t.id; // Garde la sélection.
				sauvegarder(); // Sauvegarde.
				dessinerTout(); // Redessine.
			}); // Fin change de.

			const selVers = zFiche.querySelector(".hc-t-vers"); // Sélecteur arrivée.
			if (selVers) selVers.addEventListener("change", function () { // Quand l'arrivée change.
				if (this.value === t.de) return; // Évite de relier un lieu à lui-même.
				t.vers = this.value; // Met à jour l'arrivée.
				renouvelerIdTraitSiBase(t); // Renouvelle l'id si issu de base.
				selectionTrait = t.id; // Garde la sélection.
				sauvegarder(); // Sauvegarde.
				dessinerTout(); // Redessine.
			}); // Fin change vers.

			const inpDist = zFiche.querySelector(".hc-t-distance"); // Champ distance manuelle.
			if (inpDist) inpDist.addEventListener("input", function () { // À la saisie de la distance.
				const brut = this.value.trim(); // Texte saisi.
				if (brut === "") { // Champ vidé : repasse en calcul automatique.
					t.distance = null; // Efface la distance manuelle.
				} else { // Sinon lit le nombre saisi.
					const v = parseFloat(brut); // Convertit en nombre.
					if (isNaN(v) || v < 0) return; // Ignore une saisie invalide.
					t.distance = arrondir1(v); // Arrondit à 1 décimale.
				} // Fin test saisie.
				renouvelerIdTraitSiBase(t); // Renouvelle l'id si issu de base.
				selectionTrait = t.id; // Garde la sélection sur ce trait.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerPlateau(); // Met à jour l'étiquette sur la carte.
				dessinerListes(); // Met à jour les listes repliées.
				dessinerPied(); // Met à jour les changements en attente.
			}); // Fin input distance.

			const btnDistAuto = zFiche.querySelector(".hc-t-dist-auto"); // Bouton réinitialiser distance auto.
			if (btnDistAuto) btnDistAuto.addEventListener("click", function () { // Au clic sur Auto.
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
				synchroniserClassesPleinEcran(); // Met à jour les classes CSS.
			}); // Fin clic fermer.
		} // Fin brancherFermetureFiche.

		function dessinerFicheRegion(reg) { // Affiche et édite une région (nom, couleur, sommets, suggestions bible, suppression).
			const enConfirm = confirmRegionId === reg.id; // État de confirmation d'effacement.
			const lieuxDedans = etat.lieux.filter(function (l) { return (l.region || "").trim() === reg.nom; }); // Lieux rattachés.
			const suggsHtml = SUGGESTIONS_REGIONS_BIBLE.map(function (nomSugg) { // Propositions de noms issus de la bible.
				return '<button type="button" class="at-btn hc-reg-sugg-btn" data-nom="' + echapper(nomSugg) + '">' + echapper(nomSugg) + '</button>'; // Bouton nom suggéré.
			}).join(""); // Assemble les suggestions.
			const couleursHtml = COULEURS_REGIONS.map(function (c) { // Pastilles de couleurs rapides.
				return '<button type="button" class="hc-reg-couleur-btn" data-coul="' + echapper(c) + '" aria-pressed="' + (reg.couleur.toLowerCase() === c.toLowerCase()) + '" style="background:' + echapper(c) + '" title="' + echapper(c) + '"></button>'; // Pastille.
			}).join(""); // Assemble les couleurs.

			zFiche.innerHTML = '<div class="hc-fiche">' + // Conteneur fiche région.
				'<div class="hc-fiche-tete"><strong>🗺️ ' + echapper(reg.nom) + '</strong><span class="hc-coords">' + reg.points.length + ' sommets · ' + lieuxDedans.length + ' lieu(x)</span>' + // En-tête.
				(pleinEcran ? '<button type="button" class="at-btn hc-pe-fermer-fiche" title="Fermer le panneau">✕</button>' : '') + '</div>' + // Bouton fermer en plein écran.
				'<div class="hc-champ"><label>Nom de la région</label><input type="text" class="at-champ hc-r-nom" value="' + echapper(reg.nom) + '"></div>' + // Champ nom.
				'<div class="hc-champ"><label>Noms proposés (prochaines régions de la bible)</label><div class="hc-reg-suggestions">' + suggsHtml + '</div></div>' + // Suggestions bible.
				'<div class="hc-champ"><label>Couleur de la frontière</label>' + // Couleur.
				'<div class="hc-reg-couleurs">' + couleursHtml + '<input type="color" class="hc-r-couleur" value="' + echapper(reg.couleur) + '" title="Choisir une autre couleur"></div></div>' + // Sélecteur couleur.
				'<div class="at-doux">Glisse les points ronds sur la carte pour déplacer les coins de la frontière.</div>' + // Aide.
				'<div class="hc-pe-rangee">' + // Boutons utilitaires.
				'<button type="button" class="at-btn hc-r-recalculer">Recalculer les lieux dedans</button>' + // Recalcule les lieux dans le polygone.
				'<button type="button" class="at-btn hc-r-tracer">+ Tracer une autre région</button>' + // Relance l'outil Région.
				'</div>' + // Fin rangée.
				'<div class="hc-retrait">' + // Zone d'effacement 2 clics.
				(enConfirm // Boutons selon l'état de confirmation.
					? '<button type="button" class="at-btn at-btn-danger hc-r-conf-eff">Confirmer l\'effacement</button><button type="button" class="at-btn hc-r-ann-eff">Annuler</button>' // 2e clic.
					: '<button type="button" class="at-btn at-btn-danger hc-r-eff">Effacer cette région</button>') + // 1er clic.
				'</div></div>'; // Fin fiche région.

			const appliquerNouveauNom = function (nouveauNom) { // Renomme la région et met à jour ses lieux.
				const ancien = reg.nom; // Ancien nom.
				const propre = nouveauNom.trim(); // Nouveau nom nettoyé.
				if (!propre || propre === ancien) return; // Rien à changer.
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
			}; // Fin helper renommage.

			const inpNom = zFiche.querySelector(".hc-r-nom"); // Champ nom de la région.
			if (inpNom) inpNom.addEventListener("input", function () { // À la frappe.
				appliquerNouveauNom(this.value); // Applique en direct.
				const titre = zFiche.querySelector(".hc-fiche-tete strong"); // Titre fiche.
				if (titre) titre.textContent = "🗺️ " + (this.value.trim() || "Région"); // Met à jour le titre.
			}); // Fin input nom.

			zFiche.querySelectorAll(".hc-reg-sugg-btn").forEach(function (b) { // Clic sur un nom proposé de la bible.
				b.addEventListener("click", function () { // Applique le nom proposé.
					const nomSugg = this.dataset.nom; // Nom choisi.
					if (inpNom) inpNom.value = nomSugg; // Remplit le champ.
					appliquerNouveauNom(nomSugg); // Renomme la région.
					dessinerFiche(); // Rafraîchit la fiche.
				}); // Fin clic suggestion.
			}); // Fin boucle suggestions.

			const majCouleur = function (coul) { // Applique une nouvelle couleur à la frontière.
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
				recalculerRegionsLieux(); // Met à jour chaque lieu.
				sauvegarder(); // Sauvegarde.
				dessinerTout(); // Redessine tout.
			}); // Fin clic recalculer.

			const bTracer = zFiche.querySelector(".hc-r-tracer"); // Bouton tracer une autre région.
			if (bTracer) bTracer.addEventListener("click", function () { // Lance l'outil Région.
				regionActive = VUE_COMPLETE; // Affiche toute la carte.
				mode = "region"; // Active le mode tracé de région.
				traceRegionEnCours = []; // Vide le tracé en cours.
				dessinerTout(); // Redessine tout.
			}); // Fin clic tracer.

			const bEff = zFiche.querySelector(".hc-r-eff"); // 1er clic effacer région.
			if (bEff) bEff.addEventListener("click", function () { confirmRegionId = reg.id; dessinerFiche(); }); // Demande confirmation.
			const bAnn = zFiche.querySelector(".hc-r-ann-eff"); // Annuler effacement.
			if (bAnn) bAnn.addEventListener("click", function () { confirmRegionId = ""; dessinerFiche(); }); // Annule.
			const bConf = zFiche.querySelector(".hc-r-conf-eff"); // 2e clic confirmer effacement.
			if (bConf) bConf.addEventListener("click", function () { // Supprime la région.
				etat.regions = etat.regions.filter(function (r) { return r.id !== reg.id; }); // Retire la région.
				recalculerRegionsLieux(); // Réattribue les lieux selon les régions restantes.
				if (regionActive === reg.nom) regionActive = VUE_COMPLETE; // Revient à Toute la carte si besoin.
				confirmRegionId = ""; // Réinitialise.
				selectionRegion = ""; // Désélectionne.
				sauvegarder(); // Sauvegarde.
				dessinerTout(); // Redessine tout.
			}); // Fin confirmation effacement.
			brancherFermetureFiche(); // Branche le bouton ✕ si plein écran.
		} // Fin dessinerFicheRegion.

		function dessinerFiche() { // Affiche et édite le lieu, la région ou le trait sélectionné.
			const lectureSeule = pleinEcran && pleinEcranVue === "apercu"; // En mode jeu plein écran, la fiche est en lecture seule.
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

			const l = trouverLieu(etat, selection); // Cherche le lieu sélectionné.
			if (!l) { // Si aucun lieu sélectionné.
				zFiche.innerHTML = '<div class="hc-fiche"><div class="at-doux">' + (lectureSeule ? 'Touche un lieu sur la carte pour lire sa fiche.' : 'Touche une case ou un tracé sur la carte pour le modifier.') + '</div></div>'; // Message d'attente.
				return; // Sort.
			} // Fin test lieu.

			if (lectureSeule) { // Mode jeu : fiche complète en lecture seule (aucun champ modifiable).
				const champLecture = function (libelle, val) { // Formate une rubrique en lecture seule.
					const txt = String(val || "").trim(); // Nettoie le texte.
					const contenu = txt ? echapper(txt) : '<span class="hc-lecture-vide">—</span>'; // Affiche un tiret si vide.
					return '<div class="hc-champ"><label>' + echapper(libelle) + '</label><div class="hc-lecture-val">' + contenu + '</div></div>'; // Bloc lecture seule.
				}; // Fin helper champLecture.
				const optType = TYPES_LIEUX.find(function (opt) { return opt[0] === (l.type || ""); }); // Cherche le libellé du type.
				const libType = optType ? optType[1] : (l.type || ""); // Libellé lisible du type.
				const distsLecture = calculerDistancesDepuis(etat, l.id); // Distances depuis ce lieu.
				const itemsLecture = distsLecture.map(function (d) { // Ligne pour chaque autre lieu.
					const modeTxt = d.parRoute ? "route" : "vol d'oiseau"; // Précise si relié par route.
					return '<li class="hc-dist-item" data-lieu-id="' + echapper(d.lieu.id) + '">' + // Élément cliquable.
						'<span>' + echapper(d.lieu.nom) + '</span>' + // Nom du lieu cible.
						'<span class="hc-dist-val">' + d.jours + ' j <small>(' + modeTxt + ')</small></span>' + // Distance en jours.
						'</li>'; // Fin ligne.
				}).join(""); // Assemble les lignes.

				zFiche.innerHTML = '<div class="hc-fiche">' + // Conteneur fiche lecture seule.
					'<div class="hc-fiche-tete"><strong>' + echapper(l.nom) + '</strong><span class="hc-coords">Mode jeu (lecture) · ' + l.x + '% · ' + l.y + '%</span>' + // En-tête lecture seule.
					'<button type="button" class="at-btn hc-pe-fermer-fiche" title="Fermer le panneau">✕</button></div>' + // Bouton fermer panneau droit.
					champLecture("Région", l.region) + // Région.
					champLecture("Type", libType) + // Type de lieu.
					champLecture("Rôle dans l'histoire", l.role) + // Rôle.
					champLecture("Détails", l.details) + // Détails.
					champLecture("Quartiers", (l.quartiers || []).join(", ")) + // Quartiers.
					champLecture("PNJ présents", (l.pnj || []).join(", ")) + // PNJ.
					champLecture("Événements", (l.evenements || []).join(", ")) + // Événements.
					champLecture("Missions", (l.missions || []).join(", ")) + // Missions.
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
				brancherFermetureFiche(); // Branche le bouton ✕ du panneau droit.
				return; // Sort sans afficher les champs d'édition.
			} // Fin mode lecture seule.

			const enConfirm = confirmLieuId === l.id; // Vérifie l'état de confirmation d'effacement.
			zFiche.innerHTML = '<div class="hc-fiche">' + // Conteneur fiche lieu.
				'<div class="hc-fiche-tete"><strong>' + echapper(l.nom) + '</strong><span class="hc-coords">Position : ' + l.x + '% · ' + l.y + '%</span>' + // En-tête.
				(pleinEcran ? '<button type="button" class="at-btn hc-pe-fermer-fiche" title="Fermer le panneau">✕</button>' : '') + '</div>' + // Bouton fermer en plein écran.
				'<div class="hc-champ"><label>Nom du lieu</label><input type="text" class="at-champ hc-f-nom" value="' + echapper(l.nom) + '"></div>' + // Champ nom.
				'<div class="hc-champ"><label>Région (calculée d\'après la frontière, modifiable)</label><select class="at-champ hc-f-region">' + // Sélecteur de région.
				'<option value="">Sans région</option>' + // Option sans région.
				(etat.regions || []).map(function (r) { // Options pour chaque région existante.
					return '<option value="' + echapper(r.nom) + '"' + (l.region === r.nom ? ' selected' : '') + '>' + echapper(r.nom) + '</option>'; // Option région.
				}).join("") + '</select></div>' + // Fin sélecteur région.
				'<div class="hc-champ"><label>Type (taille auto sur la carte)</label><select class="at-champ hc-f-type">' + TYPES_LIEUX.map(function (opt) { return '<option value="' + echapper(opt[0]) + '"' + ((l.type || "") === opt[0] ? ' selected' : '') + '>' + echapper(opt[1]) + '</option>'; }).join("") + '</select></div>' + // Sélecteur de type.
				'<div class="hc-champ"><label>Rôle dans l\'histoire</label><input type="text" class="at-champ hc-f-role" value="' + echapper(l.role) + '"></div>' + // Champ rôle.
				'<div class="hc-champ"><label>Détails</label><textarea class="at-champ hc-f-details" rows="2">' + echapper(l.details) + '</textarea></div>' + // Champ détails.
				'<div class="hc-champ"><label>Quartiers (séparés par des virgules)</label><textarea class="at-champ hc-f-quartiers" rows="2">' + echapper((l.quartiers || []).join(", ")) + '</textarea></div>' + // Champ quartiers.
				'<div class="hc-champ"><label>PNJ présents (séparés par des virgules)</label><input type="text" class="at-champ hc-f-pnj" value="' + echapper((l.pnj || []).join(", ")) + '"></div>' + // Champ PNJ.
				'<div class="hc-champ"><label>Événements (séparés par des virgules)</label><textarea class="at-champ hc-f-evenements" rows="2">' + echapper((l.evenements || []).join(", ")) + '</textarea></div>' + // Champ événements.
				'<div class="hc-champ"><label>Missions (séparées par des virgules)</label><textarea class="at-champ hc-f-missions" rows="2">' + echapper((l.missions || []).join(", ")) + '</textarea></div>' + // Champ missions.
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

			function majChamp(sel, fn) { // Branche l'événement input sur un champ de la fiche.
				const el = zFiche.querySelector(sel); // Récupère le champ.
				if (!el) return; // Sort si absent.
				el.addEventListener("input", function () { // À chaque frappe.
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
			}); // Fin nom.
			const elRegion = zFiche.querySelector(".hc-f-region"); // Sélecteur de région du lieu.
			if (elRegion) elRegion.addEventListener("change", function () { // Met à jour la région du lieu.
				l.region = this.value; // Enregistre la région choisie.
				if (regionActive !== VUE_COMPLETE) regionActive = (l.region || "").trim() || REGION_VIDE; // Suit le lieu si vue régionale.
				sauvegarder(); // Sauvegarde le brouillon.
				dessinerTout(); // Redessine onglets, plateau, aperçu et fiche.
				centrerSurRegion(); // Centre la caméra.
			}); // Fin change région.
			const elType = zFiche.querySelector(".hc-f-type"); // Sélecteur de type du lieu.
			if (elType) elType.addEventListener("change", function () { // Met à jour type, taille auto, collisions et aperçu.
				l.type = this.value; // Enregistre le type.
				sauvegarder(); // Sauvegarde.
				dessinerCollisions(); // Recalcule les collisions avec la nouvelle taille.
				dessinerPlateau(); // Met à jour les classes taille/collision sur le plateau.
				actualiserSvgApercu(); // Redessine le lieu sur l'aperçu parchemin.
				dessinerPied(); // Met à jour les changements.
			}); // Fin change type.
			majChamp(".hc-f-role", function (v) { l.role = v; }); // Met à jour le rôle.
			majChamp(".hc-f-details", function (v) { l.details = v; }); // Met à jour les détails.
			majChamp(".hc-f-quartiers", function (v) { l.quartiers = texteVersListe(v); }); // Met à jour les quartiers.
			majChamp(".hc-f-pnj", function (v) { l.pnj = texteVersListe(v); }); // Met à jour les PNJ.
			majChamp(".hc-f-evenements", function (v) { l.evenements = texteVersListe(v); }); // Met à jour les événements.
			majChamp(".hc-f-missions", function (v) { l.missions = texteVersListe(v); }); // Met à jour les missions.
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
				return '<li class="hc-liste-item"><span><span class="hc-region-pastille" style="background:' + echapper(r.couleur) + '"></span><strong>' + echapper(r.nom) + '</strong>' + // Pastille et nom.
					' <span class="at-doux">(' + nb + ' lieu(x) · ' + r.points.length + ' sommets)</span>' + // Compteurs.
					'</span><button type="button" class="at-btn hc-ouvrir-region" data-id="' + echapper(r.id) + '">Ouvrir</button></li>'; // Bouton ouvrir.
			}).join(""); // Assemble la liste des régions.

			const lieuxLi = etat.lieux.map(function (l) { // Ligne pour chaque lieu.
				return '<li class="hc-liste-item"><span><strong>' + echapper(l.nom) + '</strong>' + // Nom du lieu.
					(l.region ? ' <span class="at-doux">(' + echapper(l.region) + ')</span>' : '') + // Région éventuelle.
					'</span><button type="button" class="at-btn hc-ouvrir-lieu" data-id="' + echapper(l.id) + '">Ouvrir</button></li>'; // Bouton ouvrir.
			}).join(""); // Assemble la liste des lieux.

			const traitsLi = etat.traits.map(function (t) { // Ligne pour chaque trait.
				const lib = t.genre === "riviere" ? "🌊 Rivière" : "━ Route"; // Libellé.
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
				'<details class="hc-pli"><summary>Liste complète des lieux (' + etat.lieux.length + ')</summary><ul class="hc-liste-items">' + (lieuxLi || '<li class="at-doux">Aucun lieu.</li>') + '</ul></details>' + // Pli lieux.
				'<details class="hc-pli"><summary>Routes et rivières tracées (' + etat.traits.length + ')</summary><ul class="hc-liste-items">' + (traitsLi || '<li class="at-doux">Aucun trait tracé.</li>') + '</ul></details>'; // Pli traits.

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
			etat = copier(base); // Rejette toutes les modifications locales.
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
				'<button type="button" class="at-btn hc-btn-annuler"' + desactive + '>Tout annuler</button>' + // Bouton annuler.
				'</div></div>' + listeHtml + // Liste des changements.
				'<div class="rh-statut' + (typeStatut ? ' ' + typeStatut : '') + '" aria-live="polite">' + echapper(messageStatut) + '</div>' + // Statut d'envoi.
				'</div>'; // Fin pied.

			const bAnn = zPied.querySelector(".hc-btn-annuler"); // Bouton Tout annuler.
			if (bAnn) bAnn.addEventListener("click", annulerModifications); // Branche l'annulation.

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

			const ongletsHtml = '<button type="button" class="hc-region-onglet" data-pe-region="' + VUE_COMPLETE + '" aria-selected="' + (regionActive === VUE_COMPLETE) + '">🌍 Toute la carte (' + etat.lieux.length + ')</button>' + // Onglet complet.
				regs.map(function (r) { // Onglets des régions.
					const regObj = trouverRegionParNom(r); // Cherche la couleur de la région.
					const pastille = regObj ? '<span class="hc-region-pastille" style="background:' + echapper(regObj.couleur) + '"></span>' : ''; // Pastille couleur.
					return '<button type="button" class="hc-region-onglet" data-pe-region="' + echapper(r) + '" aria-selected="' + (r === regionActive) + '">' + pastille + echapper(libelleRegion(r)) + ' (' + lieuxDeRegion(r).length + ')</button>'; // Bouton région.
				}).join(""); // Assemble les onglets.

			const outilsBtns = [ // Outils d'édition disponibles.
				["deplacer", "✋ Déplacer"], // Déplacer caméra, lieux et sommets.
				["region", "🗺️ Région"], // Tracer une nouvelle région.
				["route_cases", "━ Route"], // Route entre 2 lieux.
				["riviere_cases", "〰 Rivière"], // Rivière entre 2 lieux.
				["route_libre", "✏ Route libre"], // Route dessinée.
				["riviere_libre", "🌊 Rivière libre"] // Rivière dessinée.
			].map(function (b) { // Génère les boutons outils.
				return '<button type="button" class="at-btn" data-pe-mode="' + b[0] + '" aria-pressed="' + (mode === b[0]) + '">' + b[1] + '</button>'; // Bouton outil.
			}).join(""); // Assemble les outils.

			let distHtml = '<div class="at-doux">Sélectionne un lieu pour voir ses distances.</div>'; // Texte par défaut.
			if (lieuSel) { // Si un lieu est sélectionné.
				const dists = calculerDistancesDepuis(etat, lieuSel.id); // Distances triées.
				const items = dists.map(function (d) { // Ligne pour chaque autre lieu.
					return '<li class="hc-dist-item" data-pe-dist-id="' + echapper(d.lieu.id) + '">' + // Élément cliquable.
						'<span>' + echapper(d.lieu.nom) + '</span>' + // Nom cible.
						'<span class="hc-dist-val">' + d.jours + ' j <small>(' + (d.parRoute ? "route" : "vol d'oiseau") + ')</small></span>' + // Valeur.
						'</li>'; // Fin ligne.
				}).join(""); // Assemble les distances.
				distHtml = '<details class="hc-pli-fiche"><summary>Distances de ' + echapper(lieuSel.nom) + ' (' + dists.length + ')</summary>' + // Liste repliée.
					'<ul class="hc-dist-liste">' + (items || '<li class="at-doux">Aucun autre lieu.</li>') + '</ul></details>'; // Contenu.
			} // Fin bloc distances.

			const estModeModification = pleinEcranVue === "editeur"; // Indique si le mode modification est actif.
			const blocOutilsHtml = estModeModification // Les outils de dessin ne s'affichent qu'en mode modification.
				? '<div class="hc-pe-sec"><span class="hc-pe-titre">Outils</span>' + // Section outils.
				  '<div class="hc-pe-rangee">' + // Bouton nouveau lieu + outils.
				  '<button type="button" class="at-btn at-btn-or hc-pe-nouveau-lieu">' + (ajoutOuvert ? "Fermer l'ajout" : "+ Nouveau lieu") + '</button>' + // Nouveau lieu.
				  outilsBtns + // Modes route / rivière / déplacer.
				  '</div>' + // Fin rangée outils.
				  (ajoutOuvert ? '<div class="hc-pe-ajout-zone">' + htmlFormulaireAjout() + '</div>' : '') + // Formulaire ajout si ouvert.
				  '<div class="at-doux">' + echapper(libelleMode()) + '</div>' + // Aide du mode actif.
				  '</div>' // Fin section outils.
				: ''; // En mode jeu, aucun outil de dessin affiché.

			zMenuPe.innerHTML = // Construit les sections du menu gauche.
				'<div class="hc-pe-sec">' + // Action quitter plein écran.
				'<div class="hc-pe-rangee">' + // Rangée action principale.
				'<button type="button" class="at-btn hc-pe-quitter">✕ Quitter le plein écran</button>' + // Quitter plein écran.
				'</div></div>' + // Fin section quitter.
				'<div class="hc-pe-sec"><span class="hc-pe-titre">Mode de carte</span>' + // Choix du mode de carte.
				'<div class="hc-pe-rangee hc-pe-modes">' + // Deux boutons côte à côte montrant le mode actuel.
				'<button type="button" class="at-btn hc-pe-mode-carte" data-pe-vue="apercu" aria-pressed="' + (pleinEcranVue === "apercu") + '">📜 Mode jeu</button>' + // Mode jeu (parchemin lecture).
				'<button type="button" class="at-btn hc-pe-mode-carte" data-pe-vue="editeur" aria-pressed="' + (pleinEcranVue === "editeur") + '">✏ Mode modification</button>' + // Mode modification (éditeur).
				'</div></div>' + // Fin section mode de carte.
				'<div class="hc-pe-sec"><span class="hc-pe-titre">Zoom et caméra</span>' + // Zoom + / −.
				'<div class="hc-pe-rangee">' + // Rangée zoom.
				'<button type="button" class="at-btn hc-pe-zoom-moins">−</button>' + // Dézoomer.
				'<span class="hc-zoom-val">' + Math.round(camZoom * 100) + '%</span>' + // Valeur zoom.
				'<button type="button" class="at-btn hc-pe-zoom-plus">+</button>' + // Zoomer.
				'<button type="button" class="at-btn hc-pe-centrer">Centrer</button>' + // Centrer.
				'</div></div>' + // Fin section zoom.
				blocOutilsHtml + // Section outils (uniquement en mode modification).
				'<div class="hc-pe-sec"><span class="hc-pe-titre">Régions</span>' + // Onglets régions + carte complète.
				'<div class="hc-pe-rangee">' + ongletsHtml + '</div></div>' + // Fin section régions.
				'<div class="hc-pe-sec"><span class="hc-pe-titre">Distances du lieu</span>' + distHtml + '</div>' + // Distances du lieu.
				'<div class="hc-pe-sec"><span class="hc-pe-titre">Enregistrement (' + nb + ')</span>' + // Envoyer à Claude.
				'<div class="hc-pe-rangee">' + // Boutons envoi / annuler.
				'<button type="button" class="at-btn at-btn-or hc-pe-envoyer"' + desactive + '>Envoyer à Claude</button>' + // Envoyer.
				'<button type="button" class="at-btn hc-pe-annuler"' + desactive + '>Tout annuler</button>' + // Annuler.
				'</div>' + // Fin rangée envoi.
				(messageStatut ? '<div class="rh-statut' + (typeStatut ? ' ' + typeStatut : '') + '">' + echapper(messageStatut) + '</div>' : '') + // Statut.
				'</div>'; // Fin section envoi.

			const bQuit = zMenuPe.querySelector(".hc-pe-quitter"); // Bouton quitter plein écran.
			if (bQuit) bQuit.addEventListener("click", quitterPleinEcran); // Quitte le plein écran.
			zMenuPe.querySelectorAll(".hc-pe-mode-carte").forEach(function (b) { // Boutons Mode jeu / Mode modification.
				b.addEventListener("click", function () { // Change le mode de carte sans perdre région, caméra ni zoom.
					const cibleVue = this.dataset.peVue === "apercu" ? "apercu" : "editeur"; // Vue demandée.
					if (cibleVue === pleinEcranVue) return; // Déjà dans ce mode.
					pleinEcranVue = cibleVue; // Met à jour le mode actif.
					if (pleinEcranVue === "apercu") { // En passant en mode jeu : nettoie la sélection d'édition.
						selectionTrait = ""; // Aucun trait éditable en mode jeu.
						selectionRegion = ""; // Aucune région éditable en mode jeu.
						ajoutOuvert = false; // Referme l'éventuel tiroir d'ajout.
					} // Fin nettoyage passage mode jeu.
					synchroniserClassesPleinEcran(); // Bascule l'affichage plein écran.
					const borne = bornerCamera(camX, camY, camZoom, tableauActif()); // Garde caméra et zoom actuels dans les bornes.
					camX = borne.x; // Conserve X.
					camY = borne.y; // Conserve Y.
					appliquerCamera(); // Applique la même caméra sur la nouvelle vue.
					if (pleinEcranVue === "apercu") actualiserSvgApercu(); // Met à jour le rendu parchemin si besoin.
					dessinerFiche(); // Passe le panneau droit en lecture seule ou modifiable.
					dessinerMenuPleinEcran(); // Met à jour le menu (bouton actif + outils).
				}); // Fin clic mode de carte.
			}); // Fin boucle modes de carte.
			const bZm = zMenuPe.querySelector(".hc-pe-zoom-moins"); // Bouton −.
			if (bZm) bZm.addEventListener("click", function () { zoomerSurPoint(camZoom / ZOOM_PAS, null, null, tableauActif()); }); // Dézoome.
			const bZp = zMenuPe.querySelector(".hc-pe-zoom-plus"); // Bouton +.
			if (bZp) bZp.addEventListener("click", function () { zoomerSurPoint(camZoom * ZOOM_PAS, null, null, tableauActif()); }); // Zoome.
			const bCtr = zMenuPe.querySelector(".hc-pe-centrer"); // Bouton centrer.
			if (bCtr) bCtr.addEventListener("click", centrerSurRegion); // Centre la caméra.
			const bNouveau = zMenuPe.querySelector(".hc-pe-nouveau-lieu"); // Bouton + Nouveau lieu.
			if (bNouveau) bNouveau.addEventListener("click", function () { // Ouvre/ferme le formulaire d'ajout.
				ajoutOuvert = !ajoutOuvert; // Bascule le tiroir.
				if (ajoutOuvert && pleinEcranVue === "apercu") { // Passe en éditeur pour placer le nouveau lieu.
					pleinEcranVue = "editeur"; // Vue éditeur.
					synchroniserClassesPleinEcran(); // Met à jour CSS.
				} // Fin bascule éditeur.
				dessinerMenuPleinEcran(); // Redessine le menu.
			}); // Fin clic nouveau lieu.
			if (ajoutOuvert) brancherFormulaireAjout(zMenuPe.querySelector(".hc-pe-ajout-zone")); // Branche le formulaire s'il est ouvert.
			zMenuPe.querySelectorAll("[data-pe-mode]").forEach(function (b) { // Branche les outils.
				b.addEventListener("click", function () { // Au clic sur un outil.
					mode = this.dataset.peMode; // Active le mode.
					departTrait = ""; // Réinitialise le départ d'un trait.
					if (mode !== "region") traceRegionEnCours = []; // Nettoie un tracé non terminé.
					if (pleinEcranVue === "apercu") { // Passe en éditeur si l'aperçu était affiché.
						pleinEcranVue = "editeur"; // Vue éditeur.
						synchroniserClassesPleinEcran(); // Met à jour CSS.
					} // Fin bascule éditeur.
					dessinerOutils(); // Met à jour la barre normale.
					dessinerPlateau(); // Met à jour le plateau.
					dessinerMenuPleinEcran(); // Met à jour le menu.
				}); // Fin clic outil.
			}); // Fin boucle outils.
			zMenuPe.querySelectorAll("[data-pe-region]").forEach(function (b) { // Branche les onglets de régions.
				b.addEventListener("click", function () { // Au clic sur une région.
					regionActive = this.dataset.peRegion; // Change la région active.
					selectionTrait = ""; // Désélectionne tout trait.
					const regObj = trouverRegionParNom(regionActive); // Cherche la région correspondante.
					if (regObj) { // Si une région est choisie.
						selectionRegion = regObj.id; // Sélectionne la région.
						selection = ""; // Ouvre la fiche sur la région.
					} else { // Sinon Toute la carte ou Sans région.
						selectionRegion = ""; // Désélectionne la région.
						const dansReg = lieuxDeRegion(regionActive); // Lieux de la région.
						selection = dansReg.length ? dansReg[0].id : ""; // Sélectionne le 1er lieu.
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
			const bAnn = zMenuPe.querySelector(".hc-pe-annuler"); // Bouton Tout annuler.
			if (bAnn) bAnn.addEventListener("click", annulerModifications); // Branche l'annulation.
		} // Fin dessinerMenuPleinEcran.

		function dessinerTout() { // Redessine toute l'interface de la carte.
			dessinerRegions(); // Barre des régions.
			dessinerOutils(); // Barre d'outils.
			dessinerCollisions(); // Avertissement si deux lieux se touchent.
			dessinerAjout(); // Tiroir d'ajout.
			dessinerPlateau(); // Carte de la région.
			dessinerFiche(); // Fiche détaillée.
			dessinerApercu(); // Aperçu parchemin en direct.
			dessinerListes(); // Listes repliées.
			dessinerPied(); // Pied de page.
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
	}; // Fin window.monterCarte.
})(); // Fin module.
