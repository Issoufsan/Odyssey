# Outil de comparaison des captures d'écran du jeu par rapport à une référence.
import argparse  # Analyse des arguments de la ligne de commande.
import shutil  # Copie et suppression de fichiers.
import sys  # Accès à la sortie standard et aux codes de retour.
from pathlib import Path  # Manipulation simple des chemins de fichiers.

from PIL import Image, ImageChops, ImageDraw, ImageFont  # Traitement d'images avec Pillow.

# Dossiers techniques ignorés lors du parcours des captures.
DOSSIERS_IGNORES = {".reference", ".planches"}
# Écart minimal sur un canal (R, G, B ou A) pour considérer un pixel différent.
ECART_CANAL_MIN = 12
# Largeur maximale d'une miniature dans les planches de comparaison.
LARGEUR_MAX_IMAGE = 640
# Nombre maximal de lignes (photos) par planche générée.
LIGNES_PAR_PLANCHE = 4


def configurer_sortie_utf8():
	"""Force l'encodage UTF-8 sur la sortie standard."""
	# Vérifie si stdout propose la méthode reconfigure (Python 3.7+).
	if hasattr(sys.stdout, "reconfigure"):
		# Passe l'encodage en UTF-8 en remplaçant les caractères invalides.
		sys.stdout.reconfigure(encoding="utf-8", errors="replace")


def lister_photos(dossier):
	"""Retourne un dictionnaire {chemin_relatif: Path} des PNG d'un dossier."""
	# Convertit le chemin reçu en objet Path.
	racine = Path(dossier)
	# Prépare le dictionnaire des photos trouvées.
	photos = {}
	# Si le dossier n'existe pas encore, retourne un dictionnaire vide.
	if not racine.exists():
		return photos
	# Parcourt tous les fichiers du dossier et de ses sous-dossiers.
	for chemin in sorted(racine.rglob("*")):
		# Ignore tout ce qui n'est pas un fichier PNG.
		if not chemin.is_file() or chemin.suffix.lower() != ".png":
			continue
		# Calcule le chemin relatif par rapport à la racine donnée.
		relatif = chemin.relative_to(racine)
		# Ignore les fichiers situés dans .reference ou .planches.
		if any(part in DOSSIERS_IGNORES for part in relatif.parts):
			continue
		# Enregistre la photo avec sa clé relative normalisée en POSIX.
		photos[relatif.as_posix()] = chemin
	# Retourne l'ensemble des photos trouvées.
	return photos


def calculer_pourcentage_difference(chemin_ref, chemin_act):
	"""Compare deux images PNG et retourne (pourcentage_diff, taille_changee)."""
	# Ouvre l'image de référence et la convertit en RGBA.
	with Image.open(chemin_ref) as img_ref, Image.open(chemin_act) as img_act:
		# Si les dimensions diffèrent, la photo est considérée changée à 100 %.
		if img_ref.size != img_act.size:
			return 100.0, True
		# Harmonise les deux images en RGBA pour comparer les 4 canaux.
		ref_rgba = img_ref.convert("RGBA")
		act_rgba = img_act.convert("RGBA")
	# Calcule la différence absolue canal par canal avec Pillow.
	diff = ImageChops.difference(ref_rgba, act_rgba)
	# Table de correspondance : 0 si l'écart <= 12, sinon 255.
	table_seuil = [0] * (ECART_CANAL_MIN + 1) + [255] * (255 - ECART_CANAL_MIN)
	# Sépare les canaux R, G, B, A de l'image de différence.
	canaux = diff.split()
	# Applique le seuil sur le premier canal pour créer le masque initial.
	masque = canaux[0].point(table_seuil)
	# Combine les autres canaux : un pixel suffit s'il dépasse 12 sur un seul canal.
	for canal in canaux[1:]:
		masque = ImageChops.lighter(masque, canal.point(table_seuil))
	# Compte les pixels marqués à 255 grâce à l'histogramme (aucune boucle Python).
	nb_differents = masque.histogram()[255]
	# Calcule le nombre total de pixels de l'image.
	total_pixels = act_rgba.width * act_rgba.height
	# Évite toute division par zéro sur une image vide.
	if total_pixels == 0:
		return 0.0, False
	# Retourne le pourcentage de pixels différents et l'absence de changement de taille.
	return (nb_differents * 100.0) / total_pixels, False


def comparer_captures(dossier_captures, seuil=2.0):
	"""Compare les captures actuelles à .reference et retourne le bilan."""
	# Convertit le chemin du dossier de captures en Path.
	racine = Path(dossier_captures)
	# Localise le dossier de référence.
	dossier_ref = racine / ".reference"
	# Vérifie si une référence existe déjà.
	if not dossier_ref.exists():
		return {"reference_existe": False}
	# Liste les photos actuelles et les photos de référence.
	photos_act = lister_photos(racine)
	photos_ref = lister_photos(dossier_ref)
	# Prépare les listes de résultats.
	changees = []
	petites = []  # Écarts sous le seuil : cités sans planche (un PNJ disparu fait environ 0,2 %).
	nouvelles = []
	disparues = []
	nb_comparees = 0
	# Parcourt chaque photo actuelle triée par nom relatif.
	for nom, chemin_act in photos_act.items():
		# Si la photo est absente de la référence, elle est nouvelle.
		if nom not in photos_ref:
			nouvelles.append({"nom": nom, "apres": chemin_act})
			continue
		# Compte cette photo parmi les photos comparées.
		nb_comparees += 1
		# Calcule l'écart avec la photo de référence.
		pourcentage, taille_changee = calculer_pourcentage_difference(photos_ref[nom], chemin_act)
		# Retient la photo si sa taille a changé ou si l'écart dépasse le seuil.
		if taille_changee or pourcentage > seuil:
			changees.append({
				"nom": nom,
				"avant": photos_ref[nom],
				"apres": chemin_act,
				"pourcentage": pourcentage,
				"taille_changee": taille_changee,
			})
		# Un petit écart n'est pas caché : il sera cité dans le bilan.
		elif pourcentage > 0:
			petites.append({"nom": nom, "pourcentage": pourcentage})
	# Repère les photos présentes dans la référence mais absentes des captures actuelles.
	for nom in photos_ref:
		if nom not in photos_act:
			disparues.append(nom)
	# Retourne le bilan complet de la comparaison.
	return {
		"reference_existe": True,
		"comparees": nb_comparees,
		"changees": changees,
		"petites": petites,
		"nouvelles": nouvelles,
		"disparues": disparues,
	}


def redimensionner_image(chemin_image, largeur_max=LARGEUR_MAX_IMAGE):
	"""Ouvre une image et la réduit si sa largeur dépasse largeur_max."""
	# Ouvre l'image et la convertit en RGBA pour l'assemblage sur planche.
	with Image.open(chemin_image) as img:
		image = img.convert("RGBA")
	# Si l'image tient déjà dans la largeur maximale, la retourne telle quelle.
	if image.width <= largeur_max:
		return image
	# Calcule la nouvelle hauteur en conservant les proportions.
	nouvelle_hauteur = max(1, round(image.height * largeur_max / image.width))
	# Sélectionne le rééchantillonnage au plus proche pour garder le pixel art net.
	filtre = getattr(Image, "Resampling", Image).NEAREST
	# Retourne l'image réduite.
	return image.resize((largeur_max, nouvelle_hauteur), filtre)


def effacer_anciennes_planches(dossier_planches):
	"""Crée le dossier des planches et supprime les anciennes images."""
	# Crée le dossier .planches s'il n'existe pas.
	dossier_planches.mkdir(parents=True, exist_ok=True)
	# Supprime chaque fichier PNG déjà présent dans .planches.
	for fichier in dossier_planches.glob("*.png"):
		fichier.unlink()


def creer_planches(dossier_captures, changees, nouvelles):
	"""Génère les planches PNG (4 lignes max) pour les photos changées et nouvelles."""
	# Localise le dossier des planches.
	dossier_planches = Path(dossier_captures) / ".planches"
	# Efface toujours les anciennes planches au début.
	effacer_anciennes_planches(dossier_planches)
	# Regroupe les éléments à afficher : d'abord les changées, puis les nouvelles.
	elements = [("changee", item) for item in changees] + [("nouvelle", item) for item in nouvelles]
	# S'il n'y a rien à montrer, ne crée aucune planche.
	if not elements:
		return []
	# Charge la police par défaut de Pillow pour les légendes.
	police = ImageFont.load_default()
	# Définit les marges et hauteurs de texte de la mise en page.
	marge = 16
	haut_titre = 24
	chemins_planches = []
	# Découpe la liste par paquets de 4 lignes par planche.
	for index_planche in range(0, len(elements), LIGNES_PAR_PLANCHE):
		lot = elements[index_planche:index_planche + LIGNES_PAR_PLANCHE]
		lignes_preparees = []
		# Prépare les miniatures et titres de chaque ligne du lot.
		for type_elem, item in lot:
			if type_elem == "changee":
				img_avant = redimensionner_image(item["avant"])
				img_apres = redimensionner_image(item["apres"])
				detail = "taille changée" if item["taille_changee"] else f"{item['pourcentage']:.2f} %"
				titre = f"{item['nom']} ({detail})"
				hauteur_ligne = max(img_avant.height, img_apres.height)
			else:
				img_avant = None
				img_apres = redimensionner_image(item["apres"])
				titre = f"{item['nom']} — NOUVELLE"
				hauteur_ligne = img_apres.height
			lignes_preparees.append((titre, img_avant, img_apres, hauteur_ligne))
		# Calcule les dimensions totales de la planche (2 colonnes de 640 px max).
		largeur_totale = marge * 3 + LARGEUR_MAX_IMAGE * 2
		hauteur_totale = marge + sum(haut_titre + h + marge for _, _, _, h in lignes_preparees)
		# Crée le canevas de la planche avec un fond gris foncé lisible.
		planche = Image.new("RGBA", (largeur_totale, hauteur_totale), (32, 34, 40, 255))
		dessin = ImageDraw.Draw(planche)
		# Position verticale courante pour dessiner les lignes.
		y_courant = marge
		for titre, img_avant, img_apres, hauteur_ligne in lignes_preparees:
			# Écrit le nom et le pourcentage (ou NOUVELLE) au-dessus de la ligne.
			dessin.text((marge, y_courant), titre, fill=(240, 240, 240, 255), font=police)
			y_images = y_courant + haut_titre
			# Colle l'image avant à gauche si elle existe.
			if img_avant is not None:
				planche.paste(img_avant, (marge, y_images))
			# Colle l'image après à droite dans la deuxième colonne.
			x_droite = marge * 2 + LARGEUR_MAX_IMAGE
			planche.paste(img_apres, (x_droite, y_images))
			# Avance à la ligne suivante.
			y_courant = y_images + hauteur_ligne + marge
		# Numérote la planche à partir de 1.
		numero = (index_planche // LIGNES_PAR_PLANCHE) + 1
		chemin_planche = dossier_planches / f"planche_{numero}.png"
		# Enregistre la planche sur disque.
		planche.save(chemin_planche)
		chemins_planches.append(chemin_planche)
	# Retourne la liste des planches créées.
	return chemins_planches


def accepter_captures(dossier_captures):
	"""Copie les captures actuelles dans .reference et y supprime les disparues."""
	# Convertit le chemin du dossier de captures en Path.
	racine = Path(dossier_captures)
	# Localise et crée le dossier de référence si nécessaire.
	dossier_ref = racine / ".reference"
	dossier_ref.mkdir(parents=True, exist_ok=True)
	# Liste les photos actuelles et celles déjà en référence.
	photos_act = lister_photos(racine)
	photos_ref = lister_photos(dossier_ref)
	# Supprime de la référence les photos qui ont disparu.
	nb_supprimees = 0
	for nom, chemin_ref in photos_ref.items():
		if nom not in photos_act:
			chemin_ref.unlink()
			nb_supprimees += 1
	# Copie chaque photo actuelle vers le dossier de référence.
	nb_copiees = 0
	for nom, chemin_act in photos_act.items():
		destination = dossier_ref / nom
		# Crée les sous-dossiers manquants dans .reference.
		destination.parent.mkdir(parents=True, exist_ok=True)
		shutil.copy2(chemin_act, destination)
		nb_copiees += 1
	# Retourne le nombre de photos acceptées et retirées.
	return nb_copiees, nb_supprimees


def afficher_bilan(bilan, planches):
	"""Affiche le résumé de la comparaison dans la console."""
	# Affiche les compteurs principaux.
	print(f"Photos comparées : {bilan['comparees']}")
	print(f"Photos changées : {len(bilan['changees'])}")
	# Liste chaque photo changée avec son pourcentage d'écart.
	for item in bilan["changees"]:
		detail = "taille changée" if item["taille_changee"] else f"{item['pourcentage']:.2f} %"
		print(f"  - {item['nom']} : {detail}")
	# Cite les petits écarts, du plus grand au plus petit : à regarder à la main s'ils surprennent.
	if bilan["petites"]:
		petites = sorted(bilan["petites"], key=lambda item: -item["pourcentage"])
		print(f"Petits écarts sous le seuil (sans planche) : {len(petites)}")
		print("  " + ", ".join(f"{item['nom']} {item['pourcentage']:.2f} %" for item in petites))
	print(f"Photos nouvelles : {len(bilan['nouvelles'])}")
	# Liste chaque nouvelle photo.
	for item in bilan["nouvelles"]:
		print(f"  + {item['nom']} (NOUVELLE)")
	print(f"Photos disparues : {len(bilan['disparues'])}")
	# Liste chaque photo disparue.
	for nom in bilan["disparues"]:
		print(f"  x {nom}")
	# Indique le nombre de planches générées.
	print(f"Planches générées : {len(planches)}")


def main(argv=None):
	"""Point d'entrée du script en ligne de commande."""
	# Assure une sortie console en UTF-8.
	configurer_sortie_utf8()
	# Définit les options du script.
	analyseur = argparse.ArgumentParser(description="Compare les captures à la référence.")
	analyseur.add_argument("--dossier", default="captures", help="Dossier des captures.")
	analyseur.add_argument("--seuil", type=float, default=2.0, help="Seuil de changement en %.")
	analyseur.add_argument("--accepter", action="store_true", help="Met à jour .reference.")
	args = analyseur.parse_args(argv)
	# Si --accepter est demandé, met à jour la référence et s'arrête.
	if args.accepter:
		nb_copiees, nb_supprimees = accepter_captures(args.dossier)
		print(f"Référence mise à jour : {nb_copiees} copiée(s), {nb_supprimees} retirée(s).")
		return 0
	# Compare les captures actuelles à la référence.
	bilan = comparer_captures(args.dossier, seuil=args.seuil)
	# Si aucune référence n'existe encore, informe l'utilisateur sans créer de planche.
	if not bilan["reference_existe"]:
		print("Aucune référence trouvée dans .reference/. Lancez avec --accepter pour créer la référence.")
		return 0
	# Crée les planches de comparaison pour les photos changées et nouvelles.
	planches = creer_planches(args.dossier, bilan["changees"], bilan["nouvelles"])
	# Affiche le bilan détaillé.
	afficher_bilan(bilan, planches)
	# Retourne 0 en fonctionnement normal.
	return 0


# Exécute main uniquement lorsque le fichier est lancé directement.
if __name__ == "__main__":
	sys.exit(main())
