#!/usr/bin/env python3  # Indique l'interpréteur Python 3 pour exécuter le script
# -*- coding: utf-8 -*-  # Définit l'encodage UTF-8 du fichier source

import argparse  # Gère les arguments passés en ligne de commande
import os  # Fournit les fonctions système et chemins de fichiers
import re  # Permet d'analyser les lignes du journal avec des expressions régulières
import shutil  # Sert à connaître la largeur actuelle du terminal
import sys  # Donne accès à la sortie standard et aux codes de sortie
import time  # Permet d'attendre une seconde entre chaque rafraîchissement
from datetime import datetime  # Sert à calculer les durées entre deux heures

RE_TACHE = re.compile(r"^====\s+(\d{2}:\d{2}:\d{2})\s+TÂCHE\b(.*)$")  # Reconnaît le début d'une nouvelle tâche dans le journal
RE_REPERE = re.compile(r"\s+#\d{4}-\d{6}-[a-z0-9]{2}(?=\s|$)")  # Reconnaît le repère de tâche, utile à l'app seulement
RE_HEURE = re.compile(r"^(\d{2}:\d{2}:\d{2})\s+(.*)$")  # Reconnaît une ligne datée par une heure au format HH:MM:SS
RE_QUOTA = re.compile(r"Weekly Limit Remaining:\s*(\d+)%.*?Five Hour Limit Remaining:\s*(\d+)%")  # Extrait les pourcentages de réserve semaine et 5 heures
RE_ANSI = re.compile(r"\x1b\[[0-9;]*[A-Za-z]")  # Sert à retirer les séquences de couleur pour mesurer la largeur visible

RESET = "\x1b[0m"  # Réinitialise toutes les couleurs et styles du terminal
CACHE_CURSEUR = "\x1b[?25l"  # Cache le curseur pour éviter qu'il clignote à l'écran
MONTRE_CURSEUR = "\x1b[?25h"  # Réaffiche le curseur proprement à la sortie du programme
HAUT_ECRAN = "\x1b[H"  # Replace le curseur en haut à gauche sans effacer tout l'écran
EFFACE_LIGNE = "\x1b[K"  # Efface le reste de la ligne courante jusqu'au bord droit
EFFACE_BAS = "\x1b[J"  # Efface tout ce qui reste sous la dernière ligne affichée

FOND_BLEU = "\x1b[48;2;0;70;170;38;2;255;255;255;1m"  # Fond bleu foncé, texte blanc : travail en cours (couleurs fixes : la console ne les change pas)
FOND_VERT = "\x1b[48;2;0;105;50;38;2;255;255;255;1m"  # Fond vert foncé, texte blanc : étape ou tâche réussie (couleurs fixes : la console ne les change pas)
FOND_ROUGE = "\x1b[48;2;170;20;20;38;2;255;255;255;1m"  # Fond rouge foncé, texte blanc : arrêt ou erreur (couleurs fixes : la console ne les change pas)
FOND_JAUNE = "\x1b[48;2;255;205;40;38;2;0;0;0;1m"  # Fond jaune vif, texte noir : étape en cours (couleurs fixes : la console ne les change pas)
FOND_GRIS = "\x1b[48;2;65;65;65;38;2;235;235;235;1m"  # Fond gris foncé, texte clair : attente ou étape à venir (couleurs fixes : la console ne les change pas)

TEXTE_BLEU = "\x1b[94m"  # Couleur bleue pour les lectures et recherches
TEXTE_JAUNE = "\x1b[93m"  # Couleur jaune pour les écritures et modifications
TEXTE_VIOLET = "\x1b[95m"  # Couleur violette pour les lancements de tests
TEXTE_ROUGE = "\x1b[91m"  # Couleur rouge pour les erreurs et arrêts
TEXTE_VERT = "\x1b[92m"  # Couleur verte pour les succès et réserves élevées
TEXTE_CYAN = "\x1b[96m"  # Couleur cyan pour les commandes générales
TEXTE_GRIS = "\x1b[90m"  # Couleur grise pour les textes secondaires
GRAS = "\x1b[1m"  # Style gras pour mettre en valeur les titres

MOTS_TESTS = ("tests_court", "lanceur.tscn", "Godot_v4")  # Mots-clés qui identifient une commande de test
MOTS_RECHERCHE = ("Select-String", "grep", "rg ", "findstr")  # Mots-clés qui identifient une recherche dans le code


def preparer_console():  # Configure le terminal Windows pour les couleurs et l'UTF-8
	os.system("")  # Active le support des codes couleurs ANSI dans la console Windows
	if hasattr(sys.stdout, "reconfigure"):  # Vérifie si stdout permet de changer son encodage
		sys.stdout.reconfigure(encoding="utf-8", errors="replace")  # Force l'affichage en UTF-8 sans planter sur un caractère inconnu


def longueur_visible(texte):  # Calcule la longueur d'un texte sans compter les codes couleurs ANSI
	return len(RE_ANSI.sub("", texte))  # Supprime les codes ANSI puis renvoie le nombre de caractères


def couper_texte(texte, largeur):  # Coupe un texte trop long pour qu'il tienne dans la largeur donnée
	if largeur <= 0:  # Si la largeur demandée est nulle ou négative
		return ""  # Renvoie une chaîne vide par sécurité
	if len(texte) <= largeur:  # Si le texte tient déjà dans la largeur
		return texte  # Renvoie le texte tel quel
	if largeur == 1:  # S'il ne reste la place que pour un caractère
		return "…"  # Renvoie uniquement les points de suspension
	return texte[:largeur - 1] + "…"  # Garde le début et ajoute « … » à la fin


def couper_ansi(texte, largeur):  # Coupe une ligne contenant des couleurs ANSI sans casser la largeur
	if largeur <= 0:  # Si la largeur disponible est nulle ou négative
		return ""  # Renvoie une chaîne vide
	if longueur_visible(texte) <= largeur:  # Si la ligne visible tient déjà dans l'écran
		return texte  # Renvoie la ligne complète avec ses couleurs
	resultat = []  # Liste des morceaux conservés jusqu'à la limite
	visibles = 0  # Compteur de caractères réellement visibles à l'écran
	index = 0  # Position courante dans la chaîne d'entrée
	limite = max(0, largeur - 1)  # Nombre de caractères visibles avant d'ajouter « … »
	while index < len(texte):  # Parcourt la chaîne caractère par caractère
		correspondance = RE_ANSI.match(texte, index)  # Vérifie si une séquence ANSI commence ici
		if correspondance:  # Si on est sur un code couleur
			resultat.append(correspondance.group(0))  # Conserve le code couleur sans compter sa largeur
			index = correspondance.end()  # Avance juste après la séquence ANSI
			continue  # Passe au caractère suivant
		if visibles >= limite:  # Si on a atteint la limite de caractères visibles
			break  # Arrête la copie pour pouvoir placer « … »
		resultat.append(texte[index])  # Ajoute le caractère visible au résultat
		visibles += 1  # Incrémente le nombre de caractères visibles
		index += 1  # Passe au caractère suivant
	if largeur >= 1:  # S'il y a au moins une colonne disponible
		resultat.append("…")  # Ajoute le symbole de troncature à la fin
	resultat.append(RESET)  # Réinitialise la couleur à la fin de la ligne coupée
	return "".join(resultat)  # Assemble tous les morceaux en une seule chaîne


def secondes_depuis_heure(heure_str):  # Convertit une heure HH:MM:SS en nombre de secondes depuis minuit
	heures, minutes, secondes = heure_str.split(":")  # Découpe la chaîne en heures, minutes et secondes
	return int(heures) * 3600 + int(minutes) * 60 + int(secondes)  # Calcule le total en secondes


def calculer_duree(debut_str, fin_str):  # Calcule la durée en secondes entre deux heures HH:MM:SS
	if not debut_str or not fin_str:  # Si une des deux heures manque
		return 0  # Renvoie zéro seconde par défaut
	debut = secondes_depuis_heure(debut_str)  # Convertit l'heure de début en secondes
	fin = secondes_depuis_heure(fin_str)  # Convertit l'heure de fin en secondes
	if fin < debut:  # Si la tâche a passé minuit
		fin += 86400  # Ajoute vingt-quatre heures pour corriger le calcul
	return max(0, fin - debut)  # Renvoie une durée toujours positive ou nulle


def formater_duree(secondes):  # Formate une durée en secondes sous forme lisible (ex. « 2 min 14 »)
	secondes = max(0, int(secondes))  # S'assure que la durée est un entier positif ou nul
	if secondes < 60:  # Si la durée est inférieure à une minute
		return f"{secondes} s"  # Affiche uniquement les secondes
	minutes, reste = divmod(secondes, 60)  # Sépare les minutes et les secondes restantes
	if minutes < 60:  # Si la durée est inférieure à une heure
		return f"{minutes} min {reste:02d}"  # Affiche les minutes et deux chiffres pour les secondes
	heures, minutes_restantes = divmod(minutes, 60)  # Sépare les heures et les minutes restantes
	return f"{heures} h {minutes_restantes:02d} min"  # Affiche les heures et les minutes


def nom_fichier(chemin):  # Extrait uniquement le nom du fichier depuis un chemin Windows ou Unix
	propre = chemin.strip().strip('"').strip("'")  # Retire les espaces et guillemets éventuels
	propre = propre.replace("\\", "/")  # Uniformise les séparateurs de dossier
	if propre.endswith("/"):  # Si le chemin se termine par un slash
		propre = propre[:-1]  # Retire le slash final pour récupérer le nom du dossier
	nom = os.path.basename(propre)  # Récupère uniquement la dernière partie du chemin
	return nom if nom else propre  # Renvoie le nom trouvé ou la valeur d'origine si vide


def formater_modele_mode(entete):  # Extrait et met en clair le modèle et le mode depuis l'en-tête
	correspondance = re.match(r"^\s*\(([^,)]+)(?:,\s*([^)]+))?\)", entete)  # Cherche les parenthèses au début de l'en-tête
	if not correspondance:  # Si aucune parenthèse n'est trouvée
		return ""  # Renvoie une chaîne vide
	modele_brut = correspondance.group(1).strip()  # Récupère le nom brut du modèle
	mode_brut = (correspondance.group(2) or "").strip()  # Récupère le mode brut s'il existe
	morceaux = modele_brut.split("-")  # Découpe le nom du modèle sur les tirets
	if len(morceaux) >= 2 and morceaux[0].lower() == "gemini":  # Retire le préfixe « gemini- »
		morceaux = morceaux[1:]  # Garde la suite après « gemini »
		if len(morceaux) >= 2 and morceaux[0].replace(".", "", 1).isdigit():  # Retire le numéro de version éventuel
			morceaux = morceaux[1:]  # Garde uniquement le nom du modèle et sa taille
	modele = " ".join([morceaux[0].capitalize()] + morceaux[1:]) if morceaux else modele_brut  # Met la majuscule au nom du modèle
	modes = {"accept-edits": "modifie", "plan": "lecture seule"}  # Table de traduction des modes en français
	mode = modes.get(mode_brut, mode_brut)  # Traduit le mode ou garde le texte brut si inconnu
	if mode:  # Si un mode est présent
		return f"{modele} · {mode}"  # Assemble le modèle et le mode séparés par un point médian
	return modele  # Sinon renvoie uniquement le modèle


def extraire_but(texte_brut):  # Extrait le texte qui suit « BUT : » dans l'en-tête d'une tâche
	sans_modele = re.sub(r"^\s*\([^)]*\)\s*:?\s*", "", texte_brut)  # Retire la parenthèse modèle/mode au début
	position = sans_modele.find("BUT :")  # Cherche le marqueur « BUT : »
	if position != -1:  # Si le marqueur est trouvé
		return sans_modele[position + 5:].strip()  # Renvoie le texte juste après « BUT : »
	position_alt = sans_modele.find("BUT:")  # Cherche la variante sans espace avant les deux-points
	if position_alt != -1:  # Si la variante est trouvée
		return sans_modele[position_alt + 4:].strip()  # Renvoie le texte après « BUT: »
	deux_points = sans_modele.find(":")  # Sinon cherche les deux-points après le modèle
	if deux_points != -1:  # Si des deux-points sont présents
		return sans_modele[deux_points + 1:].strip()  # Renvoie le texte après les deux-points
	return sans_modele.strip()  # Sinon renvoie le texte nettoyé tel quel


def premiere_phrase(texte_but):  # Extrait uniquement la première phrase du BUT pour un affichage court
	propre = " ".join(texte_but.split())  # Remplace les retours à la ligne et doubles espaces par un seul espace
	if not propre:  # Si le texte du BUT est vide
		return "Aucune description"  # Renvoie un libellé par défaut
	coupure = len(propre)  # Initialise la position de coupure à la fin du texte
	for marqueur in (". ", "! ", "? ", " FICHIER :", " LANCEMENT :", " INTERDIT :", " FINI QUAND :"):  # Liste les fins de phrase ou sections suivantes
		pos = propre.find(marqueur)  # Cherche le marqueur dans le texte
		if pos != -1 and pos < coupure:  # Si ce marqueur arrive plus tôt
			coupure = pos + (1 if marqueur in (". ", "! ", "? ") else 0)  # Garde le signe de ponctuation mais coupe avant la suite
	if propre.endswith((".", "!", "?")):  # Si le texte se termine déjà par une ponctuation
		coupure = min(coupure, len(propre))  # Conserve la fin naturelle de la phrase
	return propre[:coupure].strip()  # Renvoie la première phrase nettoyée


def decrire_commande(commande):  # Traduit une commande technique en phrase simple pour un débutant
	for mot in MOTS_TESTS:  # Parcourt les mots-clés indiquant un test
		if mot in commande:  # Si la commande lance un test
			return ("lance les tests", "tester")  # Renvoie le libellé simple et la catégorie violette
	for mot in MOTS_RECHERCHE:  # Parcourt les mots-clés indiquant une recherche
		if mot in commande:  # Si la commande cherche du texte dans le code
			return ("cherche dans le code", "lire")  # Renvoie le libellé simple et la catégorie bleue
	return ("lance une commande", "commande")  # Sinon renvoie un libellé générique sans commande brute


def ajouter_modifie(tache, chemin):  # Ajoute un nom de fichier modifié dans la tâche sans doublon
	nom = nom_fichier(chemin)  # Ne garde que le nom du fichier sans son chemin
	if nom and nom not in tache["modifies"]:  # Si le nom est valide et pas encore enregistré
		tache["modifies"].append(nom)  # L'ajoute à la liste des fichiers modifiés


def nouvelle_tache(heure, entete):  # Crée un dictionnaire vierge pour stocker l'état d'une tâche
	return {  # Retourne la structure complète d'une tâche
		"heure_debut": heure,  # Heure de démarrage de la tâche
		"heure_fin": "",  # Heure de fin lorsque la tâche est terminée
		"modele": formater_modele_mode(entete),  # Modèle et mode en clair extraits de l'en-tête
		"but_lignes": [extraire_but(entete)],  # Lignes composant le texte du BUT
		"statut": "travaille",  # État courant : travaille, fini ou arrete
		"lus": 0,  # Nombre d'opérations de lecture effectuées
		"modifies": [],  # Liste des noms de fichiers écrits ou modifiés (uniques)
		"commandes": 0,  # Nombre de commandes lancées
		"erreurs": 0,  # Nombre d'erreurs ou d'outils refusés
		"a_lu": False,  # Indique si l'étape LIRE a été atteinte
		"a_ecrit": False,  # Indique si l'étape ÉCRIRE a été atteinte
		"a_teste": False,  # Indique si l'étape TESTER a été atteinte
		"est_fini": False,  # Indique si l'étape FINI a été atteinte
		"derniere_action": ("démarrage de la tâche", "lire"),  # Dernière action lisible et sa couleur
	}  # Fin de la création du dictionnaire tâche


def analyser_action(tache, heure, contenu):  # Met à jour la tâche selon le contenu d'une ligne datée
	texte = contenu.strip()  # Supprime les espaces superflus autour du message
	if texte.startswith("❌"):  # Si la ligne signale un outil refusé ou une erreur bloquante
		tache["erreurs"] += 1  # Incrémente le compteur d'erreurs
		tache["derniere_action"] = ("outil refusé ou erreur", "erreur")  # Met à jour la dernière action en rouge
		return  # Termine le traitement de cette ligne
	if texte.startswith("⚠"):  # Si la ligne signale un avertissement
		tache["erreurs"] += 1  # Compte l'avertissement dans les erreurs
		tache["derniere_action"] = ("avertissement détecté", "erreur")  # Affiche l'avertissement en rouge
		return  # Termine le traitement de cette ligne
	if texte.startswith("🛑"):  # Si la ligne signale un arrêt ou un quota épuisé
		tache["erreurs"] += 1  # Incrémente le compteur d'erreurs
		tache["statut"] = "arrete"  # Passe le statut de la tâche à arrêté
		tache["heure_fin"] = heure  # Enregistre l'heure de l'arrêt
		tache["derniere_action"] = ("arrêt ou quota épuisé", "erreur")  # Met à jour l'action en rouge
		return  # Termine le traitement de cette ligne
	if texte.startswith("▶"):  # Si la ligne indique le démarrage effectif de Gemini
		tache["a_lu"] = True  # Marque le début du travail sur la première étape
		tache["derniere_action"] = ("Gemini commence", "lire")  # Indique le démarrage en bleu
		return  # Termine le traitement de cette ligne
	if texte.startswith("📖 lit"):  # Si Gemini lit un fichier
		tache["lus"] += 1  # Incrémente le compteur de lectures
		tache["a_lu"] = True  # Valide le passage par l'étape LIRE
		nom = nom_fichier(texte[5:])  # Récupère uniquement le nom du fichier lu
		tache["derniere_action"] = (f"lit {nom}", "lire")  # Affiche l'action de lecture en bleu
		return  # Termine le traitement de cette ligne
	if texte.startswith("🔎 cherche"):  # Si Gemini effectue une recherche textuelle
		tache["lus"] += 1  # Compte la recherche comme une lecture
		tache["a_lu"] = True  # Valide le passage par l'étape LIRE
		tache["derniere_action"] = ("cherche dans le code", "lire")  # Affiche la recherche en bleu
		return  # Termine le traitement de cette ligne
	if texte.startswith("📂 regarde le dossier"):  # Si Gemini inspecte un dossier
		tache["lus"] += 1  # Compte l'inspection comme une lecture
		tache["a_lu"] = True  # Valide le passage par l'étape LIRE
		tache["derniere_action"] = ("regarde un dossier", "lire")  # Affiche l'action en bleu
		return  # Termine le traitement de cette ligne
	if texte.startswith("✏️ écrit"):  # Si Gemini crée ou réécrit un fichier
		tache["a_ecrit"] = True  # Valide l'entrée dans l'étape ÉCRIRE
		chemin = texte.split("écrit", 1)[1]  # Récupère la partie contenant le chemin du fichier
		ajouter_modifie(tache, chemin)  # Ajoute le nom du fichier à la liste des modifiés
		tache["derniere_action"] = (f"écrit {nom_fichier(chemin)}", "ecrire")  # Affiche l'écriture en jaune
		return  # Termine le traitement de cette ligne
	if texte.startswith("✏️ modifie"):  # Si Gemini modifie un fichier existant
		tache["a_ecrit"] = True  # Valide l'entrée dans l'étape ÉCRIRE
		chemin = texte.split("modifie", 1)[1]  # Récupère la partie contenant le chemin du fichier
		ajouter_modifie(tache, chemin)  # Ajoute le nom du fichier à la liste des modifiés
		tache["derniere_action"] = (f"modifie {nom_fichier(chemin)}", "ecrire")  # Affiche la modification en jaune
		return  # Termine le traitement de cette ligne
	if texte.startswith("⚙️ lance"):  # Si Gemini exécute une commande
		tache["commandes"] += 1  # Incrémente le compteur de commandes
		commande = texte.split("lance", 1)[1].strip()  # Récupère le texte de la commande
		libelle, sorte = decrire_commande(commande)  # Traduit la commande en libellé simple
		if sorte == "tester":  # Si la commande est un test du jeu
			tache["a_teste"] = True  # Valide l'entrée dans l'étape TESTER
		elif sorte == "lire":  # Si la commande est une recherche dans les fichiers
			tache["a_lu"] = True  # Valide l'étape LIRE
		tache["derniere_action"] = (libelle, sorte)  # Enregistre l'action et sa couleur
		return  # Termine le traitement de cette ligne
	if texte.startswith("⏱️"):  # Si la ligne signale une attente ou un délai
		tache["derniere_action"] = ("attend la suite", "lire")  # Affiche un message simple d'attente
		return  # Termine le traitement de cette ligne
	if texte.startswith("💬"):  # Si Gemini écrit une réponse ou un message
		tache["derniere_action"] = ("rédige la réponse", "commande")  # Indique la rédaction sans afficher tout le texte
		return  # Termine le traitement de cette ligne
	if texte.startswith("■ Fini"):  # Si la tâche est terminée
		tache["heure_fin"] = heure  # Enregistre l'heure de fin
		tache["est_fini"] = True  # Marque l'étape FINI comme atteinte
		if "SUCCESS" in texte:  # Si la tâche s'est terminée avec succès
			tache["statut"] = "fini"  # Passe le statut à fini en vert
			tache["derniere_action"] = ("tâche terminée", "fini")  # Affiche la fin réussie
		else:  # Si la tâche s'est terminée sur un échec
			tache["statut"] = "arrete"  # Passe le statut à arrêté en rouge
			tache["derniere_action"] = ("tâche arrêtée en erreur", "erreur")  # Affiche la fin en erreur


def lire_journal(chemin, limite_lignes=None):  # Lit le journal en UTF-8 en gardant au plus les 4000 dernières lignes
	if not os.path.exists(chemin):  # Si le fichier journal n'existe pas encore
		return []  # Renvoie une liste vide sans erreur
	with open(chemin, "r", encoding="utf-8", errors="replace") as fichier:  # Ouvre le journal en UTF-8
		lignes = fichier.read().splitlines()  # Lit toutes les lignes sans le caractère de fin de ligne
	if limite_lignes is not None:  # Si l'option --lignes N est activée pour les tests
		lignes = lignes[:limite_lignes]  # Ne garde que les N premières lignes demandées
	if len(lignes) > 4000:  # Si le journal dépasse quatre mille lignes
		lignes = lignes[-4000:]  # Ne conserve que les quatre mille dernières lignes
	return lignes  # Renvoie la liste des lignes à analyser


def analyser_journal(lignes):  # Analyse les lignes du journal pour construire l'état du tableau de bord
	tache_courante = None  # Tâche actuellement en cours d'analyse
	taches_finies = []  # Historique des tâches terminées
	quota_semaine = None  # Pourcentage restant de la réserve hebdomadaire
	quota_5h = None  # Pourcentage restant de la réserve des cinq heures
	derniere_heure = ""  # Dernière heure vue dans le journal
	dans_entete_but = False  # Indique si les lignes sans heure complètent le BUT de la tâche
	for ligne in lignes:  # Parcourt chaque ligne retenue du journal
		ligne = RE_REPERE.sub("", ligne)  # Retire le repère avant l'affichage
		match_tache = RE_TACHE.match(ligne)  # Teste si la ligne démarre une nouvelle tâche
		if match_tache:  # Si une nouvelle tâche commence ici
			if tache_courante is not None and tache_courante["statut"] != "travaille":  # Si la précédente est déjà close
				pass  # Elle est déjà ajoutée dans taches_finies au moment du ■ Fini ou 🛑
			heure = match_tache.group(1)  # Récupère l'heure de début de la tâche
			tache_courante = nouvelle_tache(heure, match_tache.group(2))  # Initialise la nouvelle tâche
			derniere_heure = heure  # Mémorise cette heure comme référence la plus récente
			dans_entete_but = True  # Les lignes suivantes sans heure font partie du BUT
			continue  # Passe à la ligne suivante
		match_heure = RE_HEURE.match(ligne)  # Teste si la ligne commence par une heure HH:MM:SS
		if match_heure:  # Si c'est une ligne datée
			dans_entete_but = False  # La suite du BUT est terminée dès qu'une ligne datée apparaît
			heure = match_heure.group(1)  # Récupère l'heure de l'événement
			contenu = match_heure.group(2)  # Récupère le texte qui suit l'heure
			derniere_heure = heure  # Met à jour la dernière heure rencontrée
			match_quota = RE_QUOTA.search(contenu)  # Cherche les informations de quota dans la ligne
			if match_quota:  # Si les pourcentages de réserve sont présents
				quota_semaine = int(match_quota.group(1))  # Enregistre le pourcentage de la semaine
				quota_5h = int(match_quota.group(2))  # Enregistre le pourcentage des cinq heures
			if tache_courante is not None:  # Si une tâche est active
				ancien_statut = tache_courante["statut"]  # Mémorise le statut avant cette ligne
				analyser_action(tache_courante, heure, contenu)  # Met à jour la tâche avec cette action
				if ancien_statut == "travaille" and tache_courante["statut"] in ("fini", "arrete"):  # Si la tâche vient de se clore
					taches_finies.append(tache_courante)  # L'ajoute à la liste des tâches terminées
			continue  # Passe à la ligne suivante
		if dans_entete_but and tache_courante is not None:  # Si la ligne sans heure suit directement l'en-tête BUT
			if ligne.strip():  # Si la ligne contient du texte
				tache_courante["but_lignes"].append(ligne.strip())  # Rattache ce texte au BUT de la tâche
	return {  # Renvoie toutes les données prêtes pour l'affichage
		"tache": tache_courante,  # Dernière tâche connue (en cours ou terminée)
		"finies": taches_finies[-5:],  # Les cinq dernières tâches finies au maximum
		"quota_semaine": quota_semaine,  # Dernière réserve hebdomadaire connue
		"quota_5h": quota_5h,  # Dernière réserve des cinq heures connue
		"derniere_heure": derniere_heure,  # Dernière heure lue dans le journal
	}  # Fin du dictionnaire de résultat


def couleur_reserve(pourcent):  # Choisit la couleur d'une barre de réserve selon le pourcentage restant
	if pourcent is None:  # Si le quota n'est pas encore connu
		return TEXTE_GRIS  # Affiche la barre en gris
	if pourcent > 50:  # Si la réserve dépasse cinquante pour cent
		return TEXTE_VERT  # Affiche la barre en vert
	if pourcent > 20:  # Si la réserve dépasse vingt pour cent
		return TEXTE_JAUNE  # Affiche la barre en jaune
	return TEXTE_ROUGE  # Sinon affiche la barre en rouge


def barre_reserve(libelle, pourcent):  # Construit une ligne avec une barre de vingt blocs █ et ░
	if pourcent is None:  # Si aucune donnée de quota n'a encore été lue
		blocs = "░" * 20  # Dessine vingt blocs vides
		texte_pct = "---%"  # Indique que le pourcentage est inconnu
	else:  # Si un pourcentage valide est disponible
		remplis = max(0, min(20, round(pourcent * 20 / 100)))  # Calcule le nombre de blocs pleins sur vingt
		blocs = ("█" * remplis) + ("░" * (20 - remplis))  # Assemble les blocs pleins et vides
		texte_pct = f"{pourcent:3d}%"  # Formate le pourcentage sur trois caractères
	couleur = couleur_reserve(pourcent)  # Détermine la couleur de la barre
	return f"{libelle:<16} {couleur}{blocs}{RESET} {GRAS}{texte_pct}{RESET}"  # Renvoie la ligne formatée


def construire_bandeau(tache, largeur, utiliser_heure_journal, derniere_heure):  # Construit le bandeau pleine largeur du haut de l'écran
	if tache is None:  # Si aucune tâche n'existe encore dans le journal
		fond = FOND_GRIS  # Utilise le fond gris pour l'attente
		titre = "GEMINI ATTEND"  # Affiche le message d'attente
		duree_str = ""  # Pas de durée à afficher
	else:  # Si une tâche existe
		statut = tache["statut"]  # Récupère le statut de la tâche courante
		if statut == "travaille":  # Si Gemini est en train de travailler
			fond = FOND_BLEU  # Utilise le fond bleu
			titre = "GEMINI TRAVAILLE"  # Affiche le titre de travail en cours
			heure_ref = derniere_heure if utiliser_heure_journal else datetime.now().strftime("%H:%M:%S")  # Prend l'heure du journal en test ou l'heure actuelle en direct
			fin = heure_ref if heure_ref else tache["heure_debut"]  # Évite une heure vide si le journal n'a pas encore d'événement daté
			duree_sec = calculer_duree(tache["heure_debut"], fin)  # Calcule la durée écoulée depuis le début
		elif statut == "fini":  # Si Gemini a terminé avec succès
			fond = FOND_VERT  # Utilise le fond vert
			titre = "GEMINI A FINI"  # Affiche le titre de réussite
			duree_sec = calculer_duree(tache["heure_debut"], tache["heure_fin"])  # Calcule la durée totale de la tâche
		else:  # Si Gemini s'est arrêté sur une erreur ou un quota épuisé
			fond = FOND_ROUGE  # Utilise le fond rouge
			titre = "GEMINI EST ARRÊTÉ"  # Affiche le titre d'arrêt
			duree_sec = calculer_duree(tache["heure_debut"], tache["heure_fin"])  # Calcule la durée jusqu'à l'arrêt
		duree_str = formater_duree(duree_sec)  # Formate la durée en texte lisible
		modele_brut = tache.get("modele", "")  # Récupère le champ modèle de la tâche s'il existe
		modele = modele_brut.split(" · ")[0].strip() if modele_brut else ""  # Garde uniquement le nom du modèle avant « · »
		if modele:  # Si un nom de modèle est présent
			titre = f"{titre} · {modele}"  # Ajoute le modèle après le titre dans le bandeau
	gauche = f" ● {titre}"  # Prépare le texte à gauche du bandeau avec le point ●
	droite = f"{duree_str} " if duree_str else ""  # Prépare la durée à droite du bandeau
	espace = max(1, largeur - len(gauche) - len(droite))  # Calcule les espaces pour remplir toute la largeur
	contenu = couper_texte(gauche + (" " * espace) + droite, largeur)  # Assemble et ajuste à la largeur exacte
	if len(contenu) < largeur:  # Si la ligne est plus courte que le terminal
		contenu = contenu + (" " * (largeur - len(contenu)))  # Complète avec des espaces pour colorer toute la largeur
	return f"{fond}{contenu}{RESET}"  # Renvoie le bandeau coloré pleine largeur


def construire_etapes(tache):  # Construit la ligne des quatre étapes reliées : LIRE, ÉCRIRE, TESTER, FINI
	etats = ["avenir", "avenir", "avenir", "avenir"]  # Initialise les quatre étapes comme à venir
	if tache is not None:  # Si une tâche est présente
		if tache["est_fini"] and tache["statut"] == "fini":  # Si la tâche est complètement terminée avec succès
			etats = ["fait", "fait", "fait", "fait"]  # Toutes les étapes passent au vert
		elif tache["a_teste"]:  # Si la tâche a atteint l'étape des tests
			etats = ["fait", "fait", "encours", "avenir"]  # LIRE et ÉCRIRE sont faits, TESTER est en cours
		elif tache["a_ecrit"]:  # Si la tâche a atteint l'étape d'écriture
			etats = ["fait", "encours", "avenir", "avenir"]  # LIRE est fait, ÉCRIRE est en cours
		else:  # Si la tâche débute dans l'étape de lecture
			etats = ["encours", "avenir", "avenir", "avenir"]  # LIRE est en cours
	noms = ("LIRE", "ÉCRIRE", "TESTER", "FINI")  # Libellés des quatre étapes dans l'ordre
	couleurs = {"fait": FOND_VERT, "encours": FOND_JAUNE, "avenir": FOND_GRIS}  # Associe chaque état à son fond coloré
	signes = {"fait": "✓ ", "encours": "● ", "avenir": ""}  # Un signe devant le nom : compris aussi sans la couleur
	blocs = []  # Liste des pastilles d'étapes prêtes à être reliées
	for nom, etat in zip(noms, etats):  # Parcourt chaque étape et son état
		blocs.append(f"{couleurs[etat]} {signes[etat]}{nom} {RESET}")  # Formate la pastille colorée de l'étape
	lien = f" {TEXTE_GRIS}━━{RESET} "  # Trait de liaison gris entre les étapes
	return "Étapes : " + lien.join(blocs)  # Assemble les quatre étapes reliées


def envelopper_but(phrase, largeur):  # Découpe la première phrase du BUT sur deux lignes maximum
	prefixe = "Tâche : "  # Libellé affiché devant la phrase
	dispo_ligne1 = max(10, largeur - len(prefixe))  # Place disponible sur la première ligne
	if len(phrase) <= dispo_ligne1:  # Si toute la phrase tient sur la première ligne
		return [f"{GRAS}{prefixe}{RESET}{phrase}"]  # Renvoie une seule ligne
	coupure = phrase.rfind(" ", 0, dispo_ligne1 + 1)  # Cherche le dernier espace avant la limite
	if coupure <= 0:  # S'il n'y a pas d'espace pour couper proprement
		coupure = dispo_ligne1  # Coupe directement à la largeur maximale
	ligne1 = f"{GRAS}{prefixe}{RESET}{phrase[:coupure].rstrip()}"  # Construit la première ligne
	reste = phrase[coupure:].lstrip()  # Récupère le reste de la phrase pour la deuxième ligne
	ligne2 = "        " + couper_texte(reste, max(1, largeur - 8))  # Indente la deuxième ligne et coupe avec « … » si besoin
	return [ligne1, ligne2]  # Renvoie les deux lignes du BUT


def couleur_action(sorte):  # Associe une couleur de texte à la sorte de la dernière action
	if sorte == "lire":  # Pour les lectures et recherches
		return TEXTE_BLEU  # Couleur bleue
	if sorte == "ecrire":  # Pour les écritures et modifications
		return TEXTE_JAUNE  # Couleur jaune
	if sorte == "tester":  # Pour les lancements de tests
		return TEXTE_VIOLET  # Couleur violette
	if sorte == "erreur":  # Pour les erreurs et arrêts
		return TEXTE_ROUGE  # Couleur rouge
	if sorte == "fini":  # Pour une fin réussie
		return TEXTE_VERT  # Couleur verte
	return TEXTE_CYAN  # Couleur cyan pour les autres commandes


def construire_lignes_ecran(etat, largeur, utiliser_heure_journal):  # Prépare toutes les lignes du tableau de bord
	tache = etat["tache"]  # Récupère la tâche principale à afficher
	lignes = []  # Liste des lignes à dessiner à l'écran
	lignes.append(construire_bandeau(tache, largeur, utiliser_heure_journal, etat["derniere_heure"]))  # 1. Bandeau de couleur pleine largeur
	lignes.append("")  # Ligne vide pour aérer sous le bandeau
	but_brut = " ".join(tache["but_lignes"]) if tache else "En attente d'une tâche dans le journal."  # Texte du BUT ou attente
	modele_txt = f"[{tache['modele']}] " if tache and tache["modele"] else ""  # Préfixe modèle/mode pour la tâche en cours
	lignes.extend(envelopper_but(modele_txt + premiere_phrase(but_brut), largeur))  # 2. « Tâche : » sur deux lignes au plus
	lignes.append("")  # Ligne vide de séparation
	lignes.append(construire_etapes(tache))  # 3. Les quatre étapes reliées
	if tache is not None:  # Si une tâche est présente
		libelle_act, sorte_act = tache["derniere_action"]  # Récupère la dernière action et sa catégorie
		coul_act = couleur_action(sorte_act)  # Choisit la couleur adaptée à cette action
		lignes.append(f"{GRAS}En ce moment :{RESET} {coul_act}{libelle_act}{RESET}")  # 4. Dernière action en mots simples
		compteurs = (  # 5. Quatre compteurs en couleur
			f"{TEXTE_BLEU}Lus : {tache['lus']}{RESET}   "  # Compteur des lectures en bleu
			f"{TEXTE_JAUNE}Modifiés : {len(tache['modifies'])}{RESET}   "  # Compteur des fichiers différents modifiés en jaune
			f"{TEXTE_CYAN}Commandes : {tache['commandes']}{RESET}   "  # Compteur des commandes en cyan
			f"{TEXTE_ROUGE}Erreurs : {tache['erreurs']}{RESET}"  # Compteur des erreurs en rouge
		)  # Fin de la chaîne des compteurs
	else:  # Si aucune tâche n'a encore démarré
		lignes.append(f"{GRAS}En ce moment :{RESET} {TEXTE_GRIS}aucune activité{RESET}")  # Affiche un état inactif
		compteurs = f"{TEXTE_BLEU}Lus : 0{RESET}   {TEXTE_JAUNE}Modifiés : 0{RESET}   {TEXTE_CYAN}Commandes : 0{RESET}   {TEXTE_ROUGE}Erreurs : 0{RESET}"  # Compteurs à zéro
	lignes.append(compteurs)  # Ajoute la ligne des quatre compteurs
	lignes.append("")  # Ligne vide de séparation
	lignes.append(barre_reserve("Réserve semaine :", etat["quota_semaine"]))  # 6a. Barre de réserve de la semaine
	lignes.append(barre_reserve("Réserve 5 heures :", etat["quota_5h"]))  # 6b. Barre de réserve des cinq heures
	lignes.append("")  # Ligne vide de séparation
	modifies = tache["modifies"][:6] if tache else []  # 7. Six noms de fichiers modifiés au plus
	liste_modifies = ", ".join(modifies) if modifies else "aucun"  # Formate les noms séparés par des virgules
	lignes.append(f"{GRAS}Fichiers modifiés :{RESET} {TEXTE_JAUNE}{liste_modifies}{RESET}")  # Ajoute la ligne des fichiers modifiés
	lignes.append("")  # Ligne vide de séparation
	lignes.append(f"{GRAS}5 dernières tâches finies :{RESET}")  # 8. Titre de l'historique court
	finies = etat["finies"]  # Récupère les cinq dernières tâches terminées
	if not finies:  # S'il n'y a aucune tâche finie dans la fenêtre lue
		lignes.append(f"  {TEXTE_GRIS}aucune tâche terminée pour le moment{RESET}")  # Affiche un message discret
	else:  # S'il y a au moins une tâche terminée
		for item in reversed(finies):  # Affiche la plus récente en premier
			symbole = f"{TEXTE_VERT}✓{RESET}" if item["statut"] == "fini" else f"{TEXTE_ROUGE}✗{RESET}"  # Symbole vert ou rouge
			duree_t = formater_duree(calculer_duree(item["heure_debut"], item["heure_fin"]))  # Calcule la durée de cette tâche
			debut_but = premiere_phrase(" ".join(item["but_lignes"]))  # Prend le début du BUT de la tâche
			modele_item = f" {TEXTE_CYAN}[{item['modele']}]{RESET}" if item["modele"] else ""  # Affiche le modèle/mode en cyan s'il existe
			lignes.append(f"  {symbole} {TEXTE_GRIS}{item['heure_debut']}{RESET} ({duree_t}){modele_item} {debut_but}")  # Ajoute la ligne résumée
	return [couper_ansi(ligne, largeur) for ligne in lignes]  # Coupe chaque ligne à la largeur du terminal


def afficher_ecran(lignes):  # Dessine tout l'écran sans clignotement avec les séquences ANSI demandées
	sortie = [HAUT_ECRAN]  # Replace le curseur en haut à gauche
	for ligne in lignes:  # Parcourt chaque ligne préparée
		sortie.append(ligne + EFFACE_LIGNE + "\n")  # Ajoute la fin de ligne propre sans résidu à droite
	sortie.append(EFFACE_BAS)  # Efface tout ancien texte restant sous la dernière ligne
	sys.stdout.write("".join(sortie))  # Envoie tout le bloc en une seule écriture pour éviter le clignotement
	sys.stdout.flush()  # Force l'affichage immédiat dans la console


def analyser_arguments():  # Lit les arguments de la ligne de commande
	analyseur = argparse.ArgumentParser(description="Tableau de bord en couleurs du suivi Gemini.")  # Crée le parseur d'options
	analyseur.add_argument("journal", nargs="?", default="outils/gemini_journal.txt", help="Chemin du fichier journal UTF-8.")  # Chemin du journal à suivre
	analyseur.add_argument("--une-fois", action="store_true", help="Dessine l'écran une seule fois et quitte.")  # Option d'exécution unique
	analyseur.add_argument("--lignes", type=int, default=None, help="Ne lit que les N premières lignes du journal.")  # Option pour tester sur un extrait
	return analyseur.parse_args()  # Renvoie les options analysées


def main():  # Point d'entrée principal du tableau de bord
	args = analyser_arguments()  # Récupère les arguments passés au script
	preparer_console()  # Active les couleurs Windows et l'encodage UTF-8
	sys.stdout.write(CACHE_CURSEUR)  # Cache le curseur au démarrage du tableau de bord
	sys.stdout.flush()  # Applique immédiatement le masquage du curseur
	try:  # Protège la boucle pour toujours restaurer le curseur à la sortie
		while True:  # Boucle de rafraîchissement toutes les secondes
			largeur = shutil.get_terminal_size(fallback=(80, 24)).columns  # Mesure la largeur actuelle du terminal
			lignes_journal = lire_journal(args.journal, args.lignes)  # Relit au plus les 4000 dernières lignes du journal
			etat = analyser_journal(lignes_journal)  # Analyse les événements du journal
			utiliser_heure_journal = args.lignes is not None  # Utilise l'heure du journal si on teste un extrait figé
			lignes_ecran = construire_lignes_ecran(etat, largeur, utiliser_heure_journal)  # Prépare les lignes de l'écran
			afficher_ecran(lignes_ecran)  # Dessine le tableau de bord sans clignoter
			if args.une_fois:  # Si l'utilisateur veut un seul affichage
				break  # Sort de la boucle immédiatement
			time.sleep(1)  # Attend une seconde avant le prochain rafraîchissement
	except KeyboardInterrupt:  # Intercepte Ctrl+C pour quitter proprement
		pass  # Laisse le bloc finally restaurer le terminal
	finally:  # Exécuté dans tous les cas à la fermeture du script
		sys.stdout.write(RESET + MONTRE_CURSEUR + "\n")  # Rétablit les couleurs par défaut et réaffiche le curseur
		sys.stdout.flush()  # Force l'écriture finale avant de rendre la main


if __name__ == "__main__":  # Vérifie si le fichier est lancé directement comme programme
	main()  # Appelle la fonction principale
