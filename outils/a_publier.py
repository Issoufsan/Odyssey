# -*- coding: utf-8 -*-
"""Outil pour lister les fichiers modifiés d'un site depuis sa dernière publication."""

import argparse  # Analyse des arguments de la ligne de commande
import hashlib  # Calcul des empreintes sha256 des fichiers
import json  # Lecture et écriture des données JSON
import sys  # Accès à la sortie standard, d'erreur et au code de sortie
from pathlib import Path  # Manipulation simple et portable des chemins

# Configuration UTF-8 pour la sortie standard et la sortie d'erreur sous Windows
if hasattr(sys.stdout, "reconfigure"):
	sys.stdout.reconfigure(encoding="utf-8")  # Force l'encodage UTF-8 sur stdout
if hasattr(sys.stderr, "reconfigure"):
	sys.stderr.reconfigure(encoding="utf-8")  # Force l'encodage UTF-8 sur stderr

# Correspondance entre le nom court du site, son dossier et son identifiant slug
SITES = {
	"choix": ("choix_site", "1db0fe13-4c75-48b6-91e9-091def8c3f32"),
	"odyssey": ("suivi_site", "799ac189-9139-4dc7-903a-2b4129eb99a0"),
	"equipe": ("equipe_site", "69f58b33-5b79-4eed-a015-a2037913ddec"),
}

# Dossier racine par défaut (le dossier contenant ce script)
RACINE_DEFAUT = Path(__file__).resolve().parent
# Chemin par défaut du fichier mémorisant les empreintes publiées
JSON_DEFAUT = RACINE_DEFAUT / "publies.json"


def est_ignore(chemin: Path) -> bool:
	"""Indique si un fichier doit être ignoré lors de l'analyse."""
	# Ignore derniers_tests.json et tout fichier se terminant par .import
	return chemin.name == "derniers_tests.json" or chemin.name.endswith(".import")


def calculer_sha256(chemin: Path) -> str:
	"""Calcule l'empreinte sha256 hexadécimale d'un fichier."""
	hachage = hashlib.sha256()  # Initialise l'objet de hachage sha256
	with chemin.open("rb") as fichier:  # Ouvre le fichier en lecture binaire
		for bloc in iter(lambda: fichier.read(65536), b""):  # Lit par blocs de 64 Ko
			hachage.update(bloc)  # Met à jour le hachage avec le bloc lu
	return hachage.hexdigest()  # Retourne l'empreinte en hexadécimal


def lister_fichiers_site(dossier_site: Path) -> dict[str, tuple[str, Path]]:
	"""Parcourt le dossier du site et retourne {chemin_relatif: (sha256, chemin_absolu)}."""
	fichiers: dict[str, tuple[str, Path]] = {}  # Dictionnaire des fichiers trouvés
	for chemin in sorted(dossier_site.rglob("*")):  # Parcourt récursivement par ordre trié
		if not chemin.is_file() or est_ignore(chemin):  # Ignore les dossiers et fichiers exclus
			continue  # Passe à l'élément suivant
		relatif = chemin.relative_to(dossier_site).as_posix()  # Chemin relatif avec des /
		fichiers[relatif] = (calculer_sha256(chemin), chemin.resolve())  # Stocke empreinte et chemin absolu
	return fichiers  # Retourne la carte complète des fichiers du site


def charger_publies(chemin_json: Path) -> dict[str, dict[str, str]]:
	"""Charge le dictionnaire des empreintes déjà publiées depuis le JSON."""
	if not chemin_json.exists():  # Si le fichier n'existe pas encore
		return {}  # Retourne un dictionnaire vide
	contenu = chemin_json.read_text(encoding="utf-8")  # Lit le contenu en UTF-8
	return json.loads(contenu) if contenu.strip() else {}  # Décode le JSON ou retourne vide


def sauvegarder_publies(chemin_json: Path, donnees: dict[str, dict[str, str]]) -> None:
	"""Enregistre le dictionnaire des empreintes publiées dans le JSON."""
	chemin_json.parent.mkdir(parents=True, exist_ok=True)  # Crée le dossier parent si besoin
	texte = json.dumps(donnees, ensure_ascii=False, indent=2)  # Formate le JSON proprement
	chemin_json.write_text(texte + "\n", encoding="utf-8")  # Écrit le fichier en UTF-8


def verifier_site(site: str, dossier_racine: Path) -> tuple[Path, str]:
	"""Vérifie que le site existe et que son dossier est présent."""
	if site not in SITES:  # Contrôle le nom du site demandé
		raise ValueError(f"Site inconnu : '{site}'. Choix possibles : {', '.join(SITES)}.")
	nom_dossier, slug = SITES[site]  # Récupère le dossier et le slug associés
	dossier_site = Path(dossier_racine) / nom_dossier  # Construit le chemin du dossier du site
	if not dossier_site.is_dir():  # Vérifie la présence physique du dossier
		raise FileNotFoundError(f"Dossier absent pour le site '{site}' : {dossier_site}")
	return dossier_site, slug  # Retourne le chemin valide et le slug


def analyser_site(
	site: str,
	dossier_racine: Path = RACINE_DEFAUT,
	chemin_json: Path = JSON_DEFAUT,
) -> dict:
	"""Compare l'état actuel du site avec la dernière publication enregistrée."""
	dossier_site, slug = verifier_site(site, Path(dossier_racine))  # Valide le site et le dossier
	actuels = lister_fichiers_site(dossier_site)  # Liste les fichiers actuels et leurs empreintes
	tous_publies = charger_publies(Path(chemin_json))  # Charge toutes les publications connues
	precedents = tous_publies.get(site, {})  # Récupère les empreintes précédentes pour ce site
	changes = []  # Liste des fichiers nouveaux ou modifiés
	for relatif in sorted(actuels):  # Parcourt les fichiers actuels dans l'ordre alphabétique
		empreinte, chemin_absolu = actuels[relatif]  # Extrait empreinte et chemin absolu
		if precedents.get(relatif) != empreinte:  # Si absent avant ou empreinte différente
			changes.append({"as": relatif, "path": str(chemin_absolu)})  # Ajoute au résultat
	retires = [rel for rel in sorted(precedents) if rel not in actuels]  # Fichiers supprimés depuis
	return {"site": site, "slug": slug, "changes": changes, "retires": retires}  # Structure attendue


def marquer_publie(
	site: str,
	dossier_racine: Path = RACINE_DEFAUT,
	chemin_json: Path = JSON_DEFAUT,
) -> int:
	"""Enregistre l'état actuel du site comme publié et retourne le nombre de fichiers."""
	dossier_site, _ = verifier_site(site, Path(dossier_racine))  # Valide le site et le dossier
	actuels = lister_fichiers_site(dossier_site)  # Liste les fichiers actuels du site
	chemin_cible = Path(chemin_json)  # Convertit en Path par sécurité
	tous_publies = charger_publies(chemin_cible)  # Charge l'historique existant
	tous_publies[site] = {rel: sha for rel, (sha, _) in actuels.items()}  # Met à jour le site
	sauvegarder_publies(chemin_cible, tous_publies)  # Sauvegarde le fichier JSON
	return len(actuels)  # Retourne le nombre de fichiers enregistrés


def main() -> int:
	"""Point d'entrée en ligne de commande."""
	analyseur = argparse.ArgumentParser(description="Liste les fichiers à publier pour un site.")
	analyseur.add_argument("site", help="Nom du site (choix, odyssey ou equipe)")  # Argument site
	analyseur.add_argument("--fait", action="store_true", help="Marque l'état actuel comme publié")
	args = analyseur.parse_args()  # Analyse les arguments fournis
	try:
		if args.fait:  # Si l'option --fait est passée
			total = marquer_publie(args.site, RACINE_DEFAUT, JSON_DEFAUT)  # Enregistre l'état
			print(f"Publication enregistrée pour {args.site} ({total} fichiers).")  # Ligne de confirmation
		else:
			resultat = analyser_site(args.site, RACINE_DEFAUT, JSON_DEFAUT)  # Calcule les changements
			print(json.dumps(resultat, ensure_ascii=False))  # Affiche le JSON sur stdout
	except (ValueError, FileNotFoundError) as erreur:  # Intercepte site inconnu ou dossier absent
		print(f"Erreur : {erreur}", file=sys.stderr)  # Affiche un message clair en français
		return 1  # Retourne le code d'erreur 1
	return 0  # Tout s'est bien passé


if __name__ == "__main__":
	sys.exit(main())  # Exécute le script avec le code de retour approprié
