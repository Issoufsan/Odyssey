# -*- coding: utf-8 -*-
"""Essai automatisé pour outils/a_publier.py dans un dossier temporaire."""

import sys  # Accès à la sortie standard, au chemin d'import et au code de sortie
import tempfile  # Création d'un dossier temporaire isolé
from pathlib import Path  # Manipulation des chemins

# Configuration UTF-8 pour la sortie standard sous Windows
if hasattr(sys.stdout, "reconfigure"):
	sys.stdout.reconfigure(encoding="utf-8")  # Force l'encodage UTF-8 sur stdout

# Ajoute le dossier outils/ pour importer a_publier directement
sys.path.insert(0, str(Path(__file__).resolve().parent))
from a_publier import SITES, analyser_site, marquer_publie  # Fonctions à tester


def verifier(condition: bool, message: str, problemes: list[str]) -> None:
	"""Ajoute le message d'erreur à la liste si la condition est fausse."""
	if not condition:  # Vérifie le résultat attendu
		problemes.append(message)  # Enregistre le problème détecté


def lancer_essais() -> list[str]:
	"""Exécute tous les scénarios de test dans un dossier temporaire."""
	problemes: list[str] = []  # Liste des échecs éventuels
	with tempfile.TemporaryDirectory() as dossier_tmp:  # Crée un bac à sable temporaire
		racine = Path(dossier_tmp)  # Racine simulée remplaçant outils/
		chemin_json = racine / "publies.json"  # Fichier JSON temporaire
		dossier_choix = racine / SITES["choix"][0]  # Dossier du site choix simulé
		(dossier_choix / "images").mkdir(parents=True)  # Crée l'arborescence de test
		fichier_html = dossier_choix / "index.html"  # Fichier HTML de test
		fichier_image = dossier_choix / "images" / "x.png"  # Image de test
		fichier_html.write_text("<h1>Accueil</h1>", encoding="utf-8")  # Écrit le HTML initial
		fichier_image.write_bytes(b"PNG1")  # Écrit l'image initiale

		# 1. Vérifie la détection des nouveaux fichiers
		res1 = analyser_site("choix", racine, chemin_json)  # Analyse avant toute publication
		chemins_as = [entree["as"] for entree in res1["changes"]]  # Chemins relatifs détectés
		verifier(res1["site"] == "choix", "Site incorrect dans le JSON.", problemes)
		verifier(res1["slug"] == SITES["choix"][1], "Slug incorrect dans le JSON.", problemes)
		verifier(
			chemins_as == ["images/x.png", "index.html"],
			f"Nouveaux fichiers attendus ['images/x.png', 'index.html'], obtenu {chemins_as}.",
			problemes,
		)
		verifier(
			res1["changes"][0]["path"] == str(fichier_image.resolve()),
			"Chemin absolu incorrect pour images/x.png.",
			problemes,
		)
		verifier(res1["retires"] == [], f"Aucun retiré attendu, obtenu {res1['retires']}.", problemes)

		# 2. Vérifie que rien n'est changé juste après --fait
		marquer_publie("choix", racine, chemin_json)  # Enregistre la publication
		res2 = analyser_site("choix", racine, chemin_json)  # Réanalyse aussitôt
		verifier(res2["changes"] == [], f"Aucun changement attendu après --fait, obtenu {res2['changes']}.", problemes)
		verifier(res2["retires"] == [], f"Aucun retiré attendu après --fait, obtenu {res2['retires']}.", problemes)

		# 3. Vérifie la détection d'un fichier modifié
		fichier_html.write_text("<h1>Accueil v2</h1>", encoding="utf-8")  # Modifie index.html
		res3 = analyser_site("choix", racine, chemin_json)  # Analyse après modification
		modifies = [entree["as"] for entree in res3["changes"]]  # Chemins modifiés
		verifier(modifies == ["index.html"], f"Seul index.html attendu modifié, obtenu {modifies}.", problemes)
		marquer_publie("choix", racine, chemin_json)  # Met à jour l'état publié

		# 4. Vérifie la détection d'un fichier retiré
		fichier_image.unlink()  # Supprime images/x.png
		res4 = analyser_site("choix", racine, chemin_json)  # Analyse après suppression
		verifier(res4["changes"] == [], f"Aucun ajout attendu lors d'un retrait, obtenu {res4['changes']}.", problemes)
		verifier(res4["retires"] == ["images/x.png"], f"Retiré ['images/x.png'] attendu, obtenu {res4['retires']}.", problemes)
		marquer_publie("choix", racine, chemin_json)  # Met à jour l'état publié

		# 5. Vérifie que derniers_tests.json et les fichiers .import sont ignorés
		(dossier_choix / "derniers_tests.json").write_text("{}", encoding="utf-8")  # Fichier ignoré
		(dossier_choix / "images" / "y.png.import").write_text("import", encoding="utf-8")  # Fichier .import ignoré
		res5 = analyser_site("choix", racine, chemin_json)  # Analyse avec fichiers ignorés
		verifier(res5["changes"] == [], f"Les fichiers ignorés ne doivent pas apparaître : {res5['changes']}.", problemes)

	return problemes  # Retourne la liste des problèmes rencontrés


def main() -> int:
	"""Lance les essais et affiche OK ou les problèmes."""
	problemes = lancer_essais()  # Exécute la batterie de vérifications
	if problemes:  # Si au moins une vérification a échoué
		for probleme in problemes:  # Affiche chaque erreur détectée
			print(f"PROBLÈME : {probleme}")
		return 1  # Code de sortie 1 en cas d'échec
	print("OK")  # Affiche OK si tout est conforme
	return 0  # Code de sortie 0 en cas de succès


if __name__ == "__main__":
	sys.exit(main())  # Exécute l'essai et renvoie le code de sortie
