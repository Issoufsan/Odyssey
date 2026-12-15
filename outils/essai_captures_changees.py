# Essai automatique de outils/captures_changees.py dans un dossier temporaire.
import sys  # Accès aux chemins d'import et au code de sortie.
import tempfile  # Création d'un dossier temporaire isolé.
from pathlib import Path  # Manipulation simple des chemins.

from PIL import Image  # Création de petites images de test.

# Ajoute le dossier outils au chemin Python pour importer captures_changees.
sys.path.insert(0, str(Path(__file__).resolve().parent))
import captures_changees as cc  # Module testé.


def creer_image_unie(chemin, largeur, hauteur, couleur):
	"""Crée une petite image PNG unie à l'emplacement donné."""
	# Crée les dossiers parents si nécessaire.
	chemin.parent.mkdir(parents=True, exist_ok=True)
	# Crée l'image RGBA et l'enregistre sur disque.
	img = Image.new("RGBA", (largeur, hauteur), couleur)
	img.save(chemin)


def modifier_pixels(chemin, nb_pixels, nouvelle_couleur):
	"""Modifie les nb_pixels premiers pixels d'une image existante."""
	# Ouvre l'image existante en RGBA.
	with Image.open(chemin) as img:
		copie = img.convert("RGBA")
	# Récupère la largeur pour convertir l'index en coordonnées (x, y).
	largeur = copie.width
	# Modifie uniquement le nombre demandé de pixels.
	for i in range(nb_pixels):
		copie.putpixel((i % largeur, i // largeur), nouvelle_couleur)
	# Enregistre l'image modifiée.
	copie.save(chemin)


def verifier_tout():
	"""Exécute tous les scénarios de test et retourne la liste des problèmes."""
	# Prépare la liste des erreurs détectées.
	problemes = []
	# Travaille uniquement dans un dossier temporaire nettoyé à la fin.
	with tempfile.TemporaryDirectory() as tmp:
		dossier = Path(tmp)
		# Prépare 5 images initiales de 10x10 pixels (100 pixels chacune).
		creer_image_unie(dossier / "identique.png", 10, 10, (100, 100, 100, 255))
		creer_image_unie(dossier / "petit_ecart.png", 10, 10, (100, 100, 100, 255))
		creer_image_unie(dossier / "grand_ecart.png", 10, 10, (100, 100, 100, 255))
		creer_image_unie(dossier / "taille.png", 10, 10, (100, 100, 100, 255))
		creer_image_unie(dossier / "sous" / "disparue.png", 10, 10, (100, 100, 100, 255))

		# 1. Sans référence : doit retourner 0 et ne créer aucune planche.
		code_sans_ref = cc.main(["--dossier", str(dossier)])
		if code_sans_ref != 0:
			problemes.append(f"Sans référence : code {code_sans_ref} au lieu de 0.")
		if (dossier / ".planches").exists():
			problemes.append("Sans référence : le dossier .planches ne doit pas être créé.")

		# 2. Accepte les images initiales pour créer la référence.
		code_accepter_1 = cc.main(["--dossier", str(dossier), "--accepter"])
		if code_accepter_1 != 0:
			problemes.append(f"--accepter initial : code {code_accepter_1} au lieu de 0.")
		if not (dossier / ".reference" / "sous" / "disparue.png").exists():
			problemes.append("--accepter initial : sous/disparue.png absent de .reference.")

		# 3. Crée une fausse ancienne planche pour vérifier sa suppression.
		dossier_planches = dossier / ".planches"
		dossier_planches.mkdir(parents=True, exist_ok=True)
		ancienne_planche = dossier_planches / "ancienne.png"
		creer_image_unie(ancienne_planche, 10, 10, (0, 0, 0, 255))

		# 4. Applique les différents cas de modification sur les captures actuelles.
		# Petit écart : 1 pixel sur 100 modifié de +30 -> 1 % (< 2 %).
		modifier_pixels(dossier / "petit_ecart.png", 1, (130, 100, 100, 255))
		# Grand écart : 10 pixels sur 100 modifiés de +50 -> 10 % (> 2 %).
		modifier_pixels(dossier / "grand_ecart.png", 10, (150, 100, 100, 255))
		# Taille changée : passe de 10x10 à 12x10.
		creer_image_unie(dossier / "taille.png", 12, 10, (100, 100, 100, 255))
		# Nouvelle image absente de la référence.
		creer_image_unie(dossier / "nouvelle.png", 10, 10, (50, 200, 50, 255))
		# Image disparue : supprimée des captures actuelles.
		(dossier / "sous" / "disparue.png").unlink()

		# 5. Lance la comparaison et vérifie le bilan.
		bilan = cc.comparer_captures(dossier, seuil=2.0)
		noms_changees = [c["nom"] for c in bilan["changees"]]
		noms_nouvelles = [n["nom"] for n in bilan["nouvelles"]]
		noms_disparues = bilan["disparues"]

		# Vérifie le nombre de photos comparées (identique, petit_ecart, grand_ecart, taille).
		if bilan["comparees"] != 4:
			problemes.append(f"Comparées : attendu 4, obtenu {bilan['comparees']}.")
		# Vérifie que identique et petit_ecart ne sont pas marquées changées.
		if "identique.png" in noms_changees:
			problemes.append("identique.png ne doit pas être marquée changée.")
		if "petit_ecart.png" in noms_changees:
			problemes.append("petit_ecart.png (1 %) ne doit pas être marquée changée.")
		# Mais le petit écart doit être cité dans le bilan (et lui seul).
		if [p["nom"] for p in bilan["petites"]] != ["petit_ecart.png"]:
			problemes.append("petit_ecart.png (1 %) doit être citée dans les petits écarts.")
		# Vérifie que grand_ecart et taille sont bien marquées changées.
		if "grand_ecart.png" not in noms_changees:
			problemes.append("grand_ecart.png (10 %) doit être marquée changée.")
		if "taille.png" not in noms_changees:
			problemes.append("taille.png doit être marquée changée.")
		# Vérifie les nouvelles et les disparues.
		if noms_nouvelles != ["nouvelle.png"]:
			problemes.append(f"Nouvelles : attendu ['nouvelle.png'], obtenu {noms_nouvelles}.")
		if noms_disparues != ["sous/disparue.png"]:
			problemes.append(f"Disparues : attendu ['sous/disparue.png'], obtenu {noms_disparues}.")

		# 6. Génère les planches et vérifie nettoyage + création.
		planches = cc.creer_planches(dossier, bilan["changees"], bilan["nouvelles"])
		if ancienne_planche.exists():
			problemes.append("L'ancienne planche n'a pas été effacée.")
		if len(planches) != 1 or not (dossier_planches / "planche_1.png").exists():
			problemes.append(f"Planches : attendu [planche_1.png], obtenu {planches}.")

		# 7. Teste --accepter : met à jour .reference et retire la photo disparue.
		code_accepter_2 = cc.main(["--dossier", str(dossier), "--accepter"])
		if code_accepter_2 != 0:
			problemes.append(f"--accepter final : code {code_accepter_2} au lieu de 0.")
		if (dossier / ".reference" / "sous" / "disparue.png").exists():
			problemes.append("--accepter doit retirer sous/disparue.png de .reference.")
		if not (dossier / ".reference" / "nouvelle.png").exists():
			problemes.append("--accepter doit copier nouvelle.png dans .reference.")

		# 8. Vérifie qu'après --accepter il n'y a plus aucune différence.
		bilan_final = cc.comparer_captures(dossier, seuil=2.0)
		if bilan_final["changees"] or bilan_final["nouvelles"] or bilan_final["disparues"]:
			problemes.append(f"Après --accepter, des écarts persistent : {bilan_final}.")

	# Retourne la liste des problèmes rencontrés.
	return problemes


def main():
	"""Point d'entrée de l'essai."""
	# Assure une sortie console en UTF-8.
	cc.configurer_sortie_utf8()
	# Exécute les vérifications.
	problemes = verifier_tout()
	# Si un problème existe, affiche les détails et retourne 1.
	if problemes:
		for probleme in problemes:
			print(f"PROBLÈME : {probleme}")
		return 1
	# Tout est valide : affiche OK et retourne 0.
	print("OK")
	return 0


# Exécute l'essai si le script est lancé directement.
if __name__ == "__main__":
	sys.exit(main())
