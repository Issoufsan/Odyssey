// Module de l'onglet « Qui fait quoi » pour le site Odyssey //
(function () { // Isole les variables et fonctions dans une portée fermée //
	"use strict"; // Active le mode strict pour attraper les erreurs courantes //

	var CLE_BROUILLON = "odyssey-quifait-brouillon"; // Clé de sauvegarde du brouillon dans localStorage //
	var ORDRE_SUJETS = ["Jeu", "Sites", "Histoire", "Organisation"]; // Ordre d'affichage des sujets comme dans la maquette A //

	// Échappe tout texte avant insertion dans du HTML //
	function esc(texte) { // Protège les caractères spéciaux HTML //
		return String(texte === undefined || texte === null ? "" : texte).replace(/[&<>"']/g, function (c) { // Remplace chaque caractère dangereux //
			return ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;" })[c]; // Retourne l'entité HTML correspondante //
		}); // Fin du remplacement //
	} // Fin de esc //

	// Copie une liste de tâches sans partager les objets //
	function copierTaches(liste) { // Clone chaque objet tâche superficiellement //
		return (liste || []).map(function (t) { // Parcourt la liste source //
			return Object.assign({}, t); // Retourne une copie indépendante //
		}); // Fin du map //
	} // Fin de copierTaches //

	// Formate un nombre de jetons avec des espaces insécables pour les milliers //
	function formaterJetons(nombre) { // Affiche par exemple 123 000 //
		var entier = Math.round(Number(nombre) || 0); // Convertit en entier //
		return String(entier).replace(/\B(?=(\d{3})+(?!\d))/g, " "); // Insère un espace tous les trois chiffres //
	} // Fin de formaterJetons //

	// Lit le brouillon sauvegardé dans localStorage sans planter si bloqué //
	function lireBrouillon() { // Retourne un dictionnaire {id: {qui, remplacant}} ou {} //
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

	// Monte l'interface complète « Qui fait quoi » dans le conteneur racine //
	window.monterQuifait = function (racine, donnees, options) { // Point d'entrée appelé par suivi_modele.html //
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
		var quotaEpuise = false; // État de l'interrupteur « Gemini n'a plus de quota » (jamais envoyé) //
		var ouverts = {}; // Mémorise les lignes de coût moyen dépliées par id //
		var envoiEnCours = false; // Empêche deux envois simultanés //
		var messageStatut = ""; // Texte du statut d'envoi affiché en bas //
		var typeStatut = ""; // Classe CSS du statut (qf-ok ou qf-err) //

		// Applique la règle : un remplaçant égal au modèle choisi devient « aucun » //
		function normaliserRemplacant(tache) { // Empêche qu'un modèle se remplace lui-même //
			if (tache.remplacant === tache.qui) { // Vérifie l'égalité //
				tache.remplacant = "aucun"; // Passe le remplaçant à aucun //
			} // Fin de la vérification //
		} // Fin de normaliserRemplacant //

		// Applique une carte de brouillon sur une liste de tâches //
		function appliquerBrouillonSur(liste, carte) { // Restaure les choix non envoyés //
			for (var j = 0; j < liste.length; j++) { // Parcourt chaque tâche //
				var t = liste[j]; // Tâche courante //
				var b = carte[t.id]; // Entrée éventuelle dans le brouillon //
				if (!b) { continue; } // Passe si rien n'est sauvegardé pour cette tâche //
				if (b.qui && nomsModeles.indexOf(b.qui) !== -1) { // Vérifie que le modèle est connu //
					t.qui = b.qui; // Restaure le modèle principal //
				} // Fin du test qui //
				if (b.remplacant && (b.remplacant === "aucun" || nomsModeles.indexOf(b.remplacant) !== -1)) { // Vérifie le remplaçant //
					t.remplacant = b.remplacant; // Restaure le remplaçant //
				} // Fin du test remplaçant //
				normaliserRemplacant(t); // Garantit la cohérence qui / remplaçant //
			} // Fin de la boucle //
		} // Fin de appliquerBrouillonSur //

		// Extrait la carte des différences actuelles pour le brouillon localStorage //
		function extraireBrouillon() { // Construit l'objet à sauvegarder //
			var carte = {}; // Dictionnaire résultat //
			for (var j = 0; j < etat.length; j++) { // Parcourt les tâches //
				var t = etat[j]; // État courant //
				var orig = base[j]; // État de référence //
				if (t.qui !== orig.qui || t.remplacant !== orig.remplacant) { // Si au moins un champ diffère //
					carte[t.id] = { qui: t.qui, remplacant: t.remplacant }; // Enregistre les deux valeurs //
				} // Fin du test de différence //
			} // Fin de la boucle //
			return carte; // Retourne la carte //
		} // Fin de extraireBrouillon //

		// Calcule la liste des opérations prêtes pour l'envoi à Claude //
		function calculerOps() { // Compare etat avec base et génère les ops //
			var ops = []; // Liste des opérations //
			for (var j = 0; j < etat.length; j++) { // Parcourt chaque tâche //
				var t = etat[j]; // Tâche modifiée //
				var orig = base[j]; // Tâche de référence //
				if (t.qui !== orig.qui) { // Changement du modèle principal //
					ops.push({ // Ajoute l'opération pour qui //
						type: "quifait", // Type d'opération attendu par appliquer_quifait.py //
						id: t.id, // Identifiant de la tâche //
						champ: "qui", // Champ modifié //
						avant: orig.qui, // Ancien modèle //
						apres: t.qui, // Nouveau modèle //
						dit: t.nom + " : " + orig.qui + " → " + t.qui // Phrase lisible pour Issouf et Claude //
					}); // Fin de l'objet op //
				} // Fin du test qui //
				if (t.remplacant !== orig.remplacant) { // Changement du remplaçant //
					ops.push({ // Ajoute l'opération pour remplacant //
						type: "quifait", // Type d'opération attendu par appliquer_quifait.py //
						id: t.id, // Identifiant de la tâche //
						champ: "remplacant", // Champ modifié //
						avant: orig.remplacant, // Ancien remplaçant //
						apres: t.remplacant, // Nouveau remplaçant //
						dit: t.nom + " (remplaçant) : " + orig.remplacant + " → " + t.remplacant // Phrase lisible //
					}); // Fin de l'objet op //
				} // Fin du test remplaçant //
			} // Fin de la boucle //
			return ops; // Retourne la liste complète //
		} // Fin de calculerOps //

		// Applique des opérations en attente sur la base de référence //
		function appliquerOpsSurBase(liste, ops) { // Met à jour base avec les notes non lues //
			for (var k = 0; k < ops.length; k++) { // Parcourt chaque opération //
				var op = ops[k]; // Opération courante //
				if (!op || op.type !== "quifait") { continue; } // Ignore ce qui n'est pas quifait //
				for (var j = 0; j < liste.length; j++) { // Cherche la tâche correspondante //
					if (liste[j].id === op.id && (op.champ === "qui" || op.champ === "remplacant")) { // Vérifie id et champ //
						liste[j][op.champ] = op.apres; // Applique la valeur //
						normaliserRemplacant(liste[j]); // Maintient la règle sur remplaçant //
						break; // Passe à l'opération suivante //
					} // Fin du test tâche //
				} // Fin de la boucle tâches //
			} // Fin de la boucle ops //
		} // Fin de appliquerOpsSurBase //

		// Retourne le modèle réellement affiché selon l'interrupteur quota //
		function modeleActif(t) { // Utilise le remplaçant si Gemini n'a plus de quota //
			if (quotaEpuise && t.qui === "Gemini" && t.remplacant !== "aucun") { // Vérifie la bascule //
				return t.remplacant; // Retourne le modèle de secours //
			} // Fin du test quota //
			return t.qui; // Retourne le modèle principal //
		} // Fin de modeleActif //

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

		// Dessine toute l'interface dans racine //
		function dessiner() { // Reconstruit le HTML de la page Qui fait quoi //
			var ops = calculerOps(); // Calcule les changements actuels //
			var maxCout = maxCoutMoyen(); // Calcule l'échelle des barres de coût //
			var sujets = listerSujets(); // Récupère les sujets à afficher //
			var html = "<div class=\"qf-boite\">"; // Ouvre le conteneur principal //

			html += "<div class=\"qf-haut\">"; // Ouvre la barre du haut //
			html += "<label class=\"qf-quota" + (quotaEpuise ? " qf-quota-on" : "") + "\">"; // Étiquette de l'interrupteur //
			html += "<input type=\"checkbox\" class=\"qf-chk-quota\"" + (quotaEpuise ? " checked" : "") + ">"; // Case à cocher //
			html += "<span>Gemini n'a plus de quota</span>"; // Texte de l'interrupteur //
			html += "</label>"; // Ferme l'étiquette //
			html += "<div class=\"qf-mention\">Coût moyen : mesuré sur les vraies tâches, pour Gemini seulement.</div>"; // Mention des vrais coûts //
			html += "</div>"; // Ferme la barre du haut //

			html += "<div class=\"qf-legende\">"; // Ouvre la grille de légende //
			for (var i = 0; i < modeles.length; i++) { // Parcourt chaque modèle //
				var mod = modeles[i]; // Infos du modèle //
				html += "<div class=\"qf-legende-item\">"; // Carte de légende //
				html += "<span class=\"qf-pastille\" style=\"color:" + esc(mod.couleur) + ";background:" + esc(mod.fond) + "\">● " + esc(mod.nom) + "</span>"; // Pastille colorée //
				html += "<div class=\"qf-phrase\">" + esc(mod.phrase) + "</div>"; // Phrase explicative //
				html += "</div>"; // Ferme la carte //
			} // Fin de la boucle modèles //
			html += "</div>"; // Ferme la légende //

			html += "<div class=\"qf-table-wrap\"><table class=\"qf-table\">"; // Ouvre le tableau //
			html += "<thead><tr><th>Tâche</th><th>Qui fait</th><th>Remplaçant si Gemini n'a plus de quota</th><th>Coût moyen</th></tr></thead>"; // En-têtes des colonnes //
			html += "<tbody>"; // Ouvre le corps du tableau //

			for (var s = 0; s < sujets.length; s++) { // Parcourt chaque sujet //
				var sujet = sujets[s]; // Nom du sujet //
				var tachesSujet = []; // Tâches appartenant à ce sujet //
				for (var j = 0; j < etat.length; j++) { // Filtre les tâches du sujet //
					if (etat[j].sujet === sujet) { tachesSujet.push({ t: etat[j], idx: j }); } // Garde tâche et index //
				} // Fin du filtre //
				if (tachesSujet.length === 0) { continue; } // N'affiche pas un sujet vide //

				html += "<tr class=\"qf-sujet-row\"><td colspan=\"4\">" + esc(sujet) + "</td></tr>"; // Ligne de titre du sujet //
				for (var k = 0; k < tachesSujet.length; k++) { // Parcourt les tâches du sujet //
					var t = tachesSujet[k].t; // Tâche courante //
					var orig = base[tachesSujet[k].idx]; // Référence d'origine //
					var modifie = t.qui !== orig.qui || t.remplacant !== orig.remplacant; // Indique si la ligne a changé //
					var actif = modeleActif(t); // Modèle réellement actif //
					var remplace = quotaEpuise && t.qui === "Gemini" && t.remplacant !== "aucun"; // Remplacement actif ou non //
					var info = modelesParNom[actif] || { couleur: "#f2cc73" }; // Couleur du modèle actif //
					var listeRemp = ["aucun"].concat(nomsModeles.filter(function (n) { return n !== "Gemini" && n !== t.qui; })); // Remplaçants possibles //

					html += "<tr class=\"qf-tache-row" + (modifie ? " qf-modifie" : "") + "\">"; // Ouvre la ligne de tâche //
					html += "<td><strong>" + esc(t.nom) + "</strong>"; // Nom de la tâche //
					if (remplace) { // Affiche le relais si quota Gemini coupé //
						html += "<div class=\"qf-tag-relais\">Gemini sans quota → remplacé par " + esc(actif) + "</div>"; // Tag relais //
					} else if (t.note) { // Sinon affiche la note éventuelle //
						html += "<div class=\"qf-note\">" + esc(t.note) + "</div>"; // Note échappée //
					} // Fin de la note //
					html += "</td>"; // Ferme la cellule nom //

					html += "<td data-label=\"Qui fait\">"; // Cellule liste « Qui fait » //
					html += "<select class=\"qf-select qf-sel-qui\" data-id=\"" + esc(t.id) + "\" aria-label=\"Qui fait " + esc(t.nom) + "\" style=\"border-color:" + esc(info.couleur) + ";color:" + esc(info.couleur) + "\">"; // Sélecteur du modèle principal //
					html += optionsSelect(nomsModeles, t.qui) + "</select></td>"; // Options des modèles //

					html += "<td data-label=\"Remplaçant si Gemini n'a plus de quota\">"; // Cellule liste « Remplaçant » //
					html += "<select class=\"qf-select qf-sel-remp\" data-id=\"" + esc(t.id) + "\" aria-label=\"Remplaçant pour " + esc(t.nom) + "\">"; // Sélecteur du remplaçant //
					html += optionsSelect(listeRemp, t.remplacant) + "</select></td>"; // Options de remplaçant //

					html += "<td data-label=\"Coût moyen\">"; // Cellule coût moyen //
					if ((t.nombre || 0) > 0) { // Si au moins une séance a été mesurée //
						var pct = maxCout > 0 ? Math.min(100, Math.round((t.moyenne / maxCout) * 100)) : 0; // Pourcentage de la barre //
						var estOuvert = !!ouverts[t.id]; // Indique si les 3 dernières sont dépliées //
						var libelleTaches = t.nombre > 1 ? "tâches" : "tâche"; // Accord singulier/pluriel //
						html += "<button type=\"button\" class=\"qf-cout-btn\" data-id=\"" + esc(t.id) + "\" aria-expanded=\"" + (estOuvert ? "true" : "false") + "\">"; // Bouton tactile dépliable //
						html += "<span class=\"qf-cout-ligne\"><span>" + esc(formaterJetons(t.moyenne) + " jetons (" + t.nombre + " " + libelleTaches + ")") + "</span><span>" + (estOuvert ? "▾" : "▸") + "</span></span>"; // Texte du coût et flèche //
						html += "<span class=\"qf-barre-fond\"><span class=\"qf-barre-val\" style=\"width:" + pct + "%;background:" + esc(info.couleur) + "\"></span></span>"; // Barre de proportion //
						html += "</button>"; // Ferme le bouton coût //
						if (estOuvert && Array.isArray(t.recents) && t.recents.length > 0) { // Affiche les 3 dernières tâches si déplié //
							html += "<ul class=\"qf-recents\">"; // Liste des dernières mesures //
							for (var r = 0; r < t.recents.length; r++) { // Parcourt chaque mesure récente //
								var rec = t.recents[r]; // Mesure courante //
								html += "<li><span>" + esc(rec.date || "?") + "</span><strong>" + esc(formaterJetons(rec.total) + " jetons") + "</strong></li>"; // Date et total //
							} // Fin de la boucle récents //
							html += "</ul>"; // Ferme la liste //
						} // Fin du test déplié //
					} else { // Aucune mesure dans le CSV //
						html += "<span class=\"qf-pas-mesure\">pas encore mesuré</span>"; // Texte sans chiffre inventé //
					} // Fin du test nombre //
					html += "</td></tr>"; // Ferme la cellule coût et la ligne //
				} // Fin de la boucle tâches //
			} // Fin de la boucle sujets //

			html += "</tbody></table></div>"; // Ferme le tableau //

			html += "<div class=\"qf-bas\">"; // Ouvre la zone des changements et actions //
			if (ops.length > 0) { // Affiche les changements en phrases //
				html += "<div><strong>Changements prêts à envoyer (" + ops.length + ") :</strong></div>"; // Titre du résumé //
				html += "<ul class=\"qf-changements\">"; // Liste à puces des phrases //
				for (var c = 0; c < ops.length; c++) { // Parcourt chaque opération //
					html += "<li>" + esc(ops[c].dit) + "</li>"; // Phrase échappée //
				} // Fin de la boucle ops //
				html += "</ul>"; // Ferme la liste //
			} else { // Aucun changement en cours //
				html += "<div class=\"qf-phrase\" style=\"margin-top:0\">Aucun changement par rapport au tableau actuel.</div>"; // Message neutre //
			} // Fin du test ops //

			html += "<div class=\"qf-actions\">"; // Ouvre la rangée des boutons //
			html += "<button type=\"button\" class=\"bouton or qf-btn-envoyer\"" + (ops.length === 0 || envoiEnCours ? " disabled" : "") + ">Envoyer à Claude</button>"; // Bouton principal grisé si vide //
			html += "<button type=\"button\" class=\"bouton qf-btn-annuler\"" + (ops.length === 0 || envoiEnCours ? " disabled" : "") + ">Tout annuler</button>"; // Bouton pour tout remettre à zéro //
			html += "</div>"; // Ferme la rangée des boutons //
			html += "<div class=\"qf-statut" + (typeStatut ? " " + typeStatut : "") + "\" aria-live=\"polite\">" + esc(messageStatut) + "</div>"; // Zone de statut //
			html += "</div></div>"; // Ferme qf-bas et qf-boite //

			racine.innerHTML = html; // Insère le HTML dans le conteneur //

			// Branche l'interrupteur quota Gemini //
			var chk = racine.querySelector(".qf-chk-quota"); // Récupère la case à cocher //
			if (chk) { // Si présente //
				chk.addEventListener("change", function () { // Sur changement d'état //
					quotaEpuise = !!chk.checked; // Met à jour la simulation locale //
					dessiner(); // Redessine le tableau //
				}); // Fin du listener //
			} // Fin du test chk //

			// Branche les sélecteurs « Qui fait » //
			racine.querySelectorAll(".qf-sel-qui").forEach(function (sel) { // Parcourt chaque select qui //
				sel.addEventListener("change", function () { // Sur choix d'un modèle //
					var tache = etat.find(function (x) { return x.id === sel.dataset.id; }); // Trouve la tâche //
					if (!tache) { return; } // Sécurité si introuvable //
					tache.qui = sel.value; // Applique le nouveau modèle //
					normaliserRemplacant(tache); // Met remplaçant à aucun s'il est égal //
					messageStatut = ""; // Efface l'ancien message de statut //
					typeStatut = ""; // Réinitialise la classe de statut //
					ecrireBrouillon(extraireBrouillon()); // Sauvegarde le brouillon //
					dessiner(); // Redessine l'interface //
				}); // Fin du listener //
			}); // Fin de la boucle sel-qui //

			// Branche les sélecteurs « Remplaçant » //
			racine.querySelectorAll(".qf-sel-remp").forEach(function (sel) { // Parcourt chaque select remplaçant //
				sel.addEventListener("change", function () { // Sur choix d'un remplaçant //
					var tache = etat.find(function (x) { return x.id === sel.dataset.id; }); // Trouve la tâche //
					if (!tache) { return; } // Sécurité si introuvable //
					tache.remplacant = sel.value; // Applique le remplaçant //
					normaliserRemplacant(tache); // Met à aucun si égal à qui //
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
					ouverts[id] = !ouverts[id]; // Inverse l'état ouvert/fermé //
					dessiner(); // Redessine pour afficher ou cacher la liste //
				}); // Fin du listener //
			}); // Fin de la boucle cout-btn //

			// Branche le bouton « Tout annuler » //
			var btnAnnuler = racine.querySelector(".qf-btn-annuler"); // Récupère le bouton annuler //
			if (btnAnnuler) { // Si présent //
				btnAnnuler.addEventListener("click", function () { // Sur clic //
					etat = copierTaches(base); // Remet toutes les tâches à l'état de référence //
					ecrireBrouillon({}); // Efface le brouillon localStorage //
					messageStatut = ""; // Efface le statut //
					typeStatut = ""; // Réinitialise la classe de statut //
					dessiner(); // Redessine l'interface //
				}); // Fin du listener //
			} // Fin du test btnAnnuler //

			// Branche le bouton « Envoyer à Claude » //
			var btnEnvoyer = racine.querySelector(".qf-btn-envoyer"); // Récupère le bouton envoyer //
			if (btnEnvoyer) { // Si présent //
				btnEnvoyer.addEventListener("click", function () { // Sur clic //
					var opsAEnvoyer = calculerOps(); // Calcule les opérations à envoyer //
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
	}; // Fin de window.monterQuifait //
})(); // Fin de la fonction anonyme //
