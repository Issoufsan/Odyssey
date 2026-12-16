# Script pour générer les sprites de combat (shoot et hurt) de Lysa par recoloration depuis walk
import os  # Gestion des chemins et dossiers
import shutil  # Copie directe de fichiers sans recoloration
from collections import Counter  # Comptage des correspondances de couleurs
from PIL import Image  # Manipulation d'images PNG avec Pillow

# Dossier racine des sprites de Lysa
DOSSIER_LYSA = "assets/graphismes/lpc/personnages/pnj/lysa/standard"
# Dossier des sprites d'origine non recolorés
DOSSIER_CREATEUR = "assets/graphismes/lpc/personnages/createur"
# Dossier de la marche recolorée de Lysa
DOSSIER_WALK = os.path.join(DOSSIER_LYSA, "walk")
# Dossier de sortie pour le tir à l'arc
DOSSIER_SHOOT = os.path.join(DOSSIER_LYSA, "shoot")
# Dossier de sortie pour la chute
DOSSIER_HURT = os.path.join(DOSSIER_LYSA, "hurt")
# Chemin de l'image de contrôle à générer
CHEMIN_CAPTURE = "captures/lysa_tir.png"

# Correspondance entre chaque fichier de calque et son dossier dans createur/
CORRESPONDANCE = {
	"000 shadow.png": "shadow/adult",
	"010 body.png": "body/bodies/female",
	"020 legs.png": "legs/leggings/thin",
	"025 feet.png": "feet/boots/rimmed/thin",
	"035 torso.png": "torso/clothes/longsleeve/longsleeve/female",
	"060 armour.png": "torso/armour/leather/female",
	"100 head.png": "head/heads/human/female",
	"101 face.png": "head/faces/female/neutral",
	"106 eyebrows.png": "eyes/eyebrows/thin/adult",
	"130 hood.png": "hat/cloth/hood/adult",
}


def choisir_cape(nom_fichier, sous_dossier):
	"""Compare solid et tattered avec le walk de Lysa pour trouver la bonne cape."""
	# Charge l'image de marche recolorée de Lysa
	img_lysa = Image.open(os.path.join(DOSSIER_WALK, nom_fichier)).convert("RGBA")
	# Récupère les pixels de l'image de Lysa
	pix_lysa = img_lysa.load()
	# Initialise le meilleur score et le meilleur dossier
	meilleur_score = -1
	meilleur_dossier = None
	# Teste les deux types de cape possibles
	for type_cape in ("cape/solid", "cape/tattered"):
		# Construit le dossier candidat
		candidat = f"{type_cape}/{sous_dossier}"
		# Charge le walk.png d'origine correspondant
		img_orig = Image.open(os.path.join(DOSSIER_CREATEUR, candidat, "walk.png")).convert("RGBA")
		# Récupère les pixels d'origine
		pix_orig = img_orig.load()
		# Compte les pixels non transparents présents aux mêmes coordonnées
		score = 0
		for y in range(min(img_lysa.height, img_orig.height)):
			for x in range(min(img_lysa.width, img_orig.width)):
				if pix_lysa[x, y][3] > 0 and pix_orig[x, y][3] > 0:
					score += 1
		# Garde le candidat ayant le plus grand recouvrement
		if score > meilleur_score:
			meilleur_score = score
			meilleur_dossier = candidat
	# Retourne le dossier de cape retenu
	return meilleur_dossier


def apprendre_table_couleurs(chemin_orig, chemin_lysa):
	"""Apprend la table couleur RGB d'origine -> couleur RGB de Lysa depuis walk."""
	# Ouvre l'image d'origine en RGBA
	img_orig = Image.open(chemin_orig).convert("RGBA")
	# Ouvre l'image de Lysa en RGBA
	img_lysa = Image.open(chemin_lysa).convert("RGBA")
	# Accède aux pixels des deux images
	pix_orig = img_orig.load()
	pix_lysa = img_lysa.load()
	# Stocke les occurrences de chaque association couleur_orig -> couleur_lysa
	compteurs = {}
	# Parcourt tous les pixels de l'image
	for y in range(min(img_orig.height, img_lysa.height)):
		for x in range(min(img_orig.width, img_lysa.width)):
			r1, g1, b1, a1 = pix_orig[x, y]
			r2, g2, b2, a2 = pix_lysa[x, y]
			# Ignore les pixels transparents
			if a1 == 0 or a2 == 0:
				continue
			# Enregistre l'association RGB
			cle = (r1, g1, b1)
			if cle not in compteurs:
				compteurs[cle] = Counter()
			compteurs[cle][(r2, g2, b2)] += 1
	# Retient la couleur de Lysa la plus fréquente pour chaque couleur d'origine
	table = {}
	for cle, compte in compteurs.items():
		table[cle] = compte.most_common(1)[0][0]
	# Retourne la table apprise
	return table


def couleur_plus_proche(rgb, cles_connues):
	"""Trouve la couleur connue la plus proche par distance euclidienne RGB."""
	# Extrait les composantes de la couleur recherchée
	r, g, b = rgb
	# Initialise la meilleure distance
	meilleure_dist = float("inf")
	meilleure_cle = None
	# Parcourt toutes les couleurs connues
	for kr, kg, kb in cles_connues:
		dist = (r - kr) ** 2 + (g - kg) ** 2 + (b - kb) ** 2
		if dist < meilleure_dist:
			meilleure_dist = dist
			meilleure_cle = (kr, kg, kb)
	# Retourne la clé la plus proche
	return meilleure_cle


def recolorer_image(chemin_src, chemin_dst, table):
	"""Applique la table de couleurs à une image source et sauvegarde le résultat."""
	# Ouvre l'image source en RGBA
	img = Image.open(chemin_src).convert("RGBA")
	# Accède aux pixels
	pix = img.load()
	# Liste des couleurs connues pour la recherche de plus proche voisin
	cles_connues = list(table.keys())
	# Cache pour éviter de recalculer les couleurs absentes déjà rencontrées
	cache_proche = {}
	# Parcourt chaque pixel de l'image
	for y in range(img.height):
		for x in range(img.width):
			r, g, b, a = pix[x, y]
			# Laisse les pixels transparents intacts
			if a == 0:
				continue
			rgb = (r, g, b)
			# Cherche la couleur dans la table ou via le plus proche voisin
			if rgb in table:
				nr, ng, nb = table[rgb]
			else:
				if rgb not in cache_proche:
					proche = couleur_plus_proche(rgb, cles_connues)
					cache_proche[rgb] = table[proche] if proche is not None else rgb
				nr, ng, nb = cache_proche[rgb]
			# Écrit la nouvelle couleur en conservant l'alpha d'origine
			pix[x, y] = (nr, ng, nb, a)
	# Sauvegarde l'image recolorée
	img.save(chemin_dst)


def generer_capture_tir():
	"""Superpose les calques de shoot (ligne vers la droite), agrandit 2x et sauvegarde."""
	# Liste triée des fichiers PNG dans shoot/
	fichiers = sorted(f for f in os.listdir(DOSSIER_SHOOT) if f.endswith(".png"))
	# Crée l'image composite de la taille d'une planche shoot (832x256)
	composite = Image.new("RGBA", (832, 256), (0, 0, 0, 0))
	# Superpose chaque calque dans l'ordre
	for nom in fichiers:
		calque = Image.open(os.path.join(DOSSIER_SHOOT, nom)).convert("RGBA")
		composite = Image.alpha_composite(composite, calque)
	# Découpe la ligne « vers la droite » (4e ligne : y de 192 à 256)
	ligne_droite = composite.crop((0, 192, 832, 256))
	# Agrandit 2 fois en plus proche voisin pour garder le pixel art net
	agrandie = ligne_droite.resize((ligne_droite.width * 2, ligne_droite.height * 2), Image.NEAREST)
	# Crée le dossier captures/ si nécessaire
	os.makedirs(os.path.dirname(CHEMIN_CAPTURE), exist_ok=True)
	# Sauvegarde l'image de contrôle
	agrandie.save(CHEMIN_CAPTURE)


def main():
	"""Point d'entrée : génère shoot/, hurt/ et captures/lysa_tir.png."""
	# Crée les dossiers de sortie s'ils n'existent pas
	os.makedirs(DOSSIER_SHOOT, exist_ok=True)
	os.makedirs(DOSSIER_HURT, exist_ok=True)
	# Détermine les dossiers de cape en comparant avec walk
	correspondance_complete = dict(CORRESPONDANCE)
	correspondance_complete["005 cape_bg.png"] = choisir_cape("005 cape_bg.png", "bg")
	correspondance_complete["085 cape_fg.png"] = choisir_cape("085 cape_fg.png", "fg")
	# Copie le carquois sans recoloration
	shutil.copy2(os.path.join(DOSSIER_CREATEUR, "quiver", "shoot.png"), os.path.join(DOSSIER_SHOOT, "004 quiver.png"))
	shutil.copy2(os.path.join(DOSSIER_CREATEUR, "quiver", "hurt.png"), os.path.join(DOSSIER_HURT, "004 quiver.png"))
	# Traite chaque calque à recolorer
	for nom_fichier, dossier_src in sorted(correspondance_complete.items()):
		# Apprend la table de couleurs depuis walk
		chemin_walk_orig = os.path.join(DOSSIER_CREATEUR, dossier_src, "walk.png")
		chemin_walk_lysa = os.path.join(DOSSIER_WALK, nom_fichier)
		table = apprendre_table_couleurs(chemin_walk_orig, chemin_walk_lysa)
		# Recolore shoot.png
		chemin_shoot_orig = os.path.join(DOSSIER_CREATEUR, dossier_src, "shoot.png")
		recolorer_image(chemin_shoot_orig, os.path.join(DOSSIER_SHOOT, nom_fichier), table)
		# Saute 101 face.png pour hurt (pas de hurt pour le visage)
		if nom_fichier == "101 face.png":
			continue
		# Recolore hurt.png
		chemin_hurt_orig = os.path.join(DOSSIER_CREATEUR, dossier_src, "hurt.png")
		recolorer_image(chemin_hurt_orig, os.path.join(DOSSIER_HURT, nom_fichier), table)
	# Génère l'image de contrôle dans captures/lysa_tir.png
	generer_capture_tir()
	# Affiche un message de confirmation
	print("Terminé : shoot/, hurt/ et captures/lysa_tir.png générés.")


# Lance la fonction principale si le script est exécuté directement
if __name__ == "__main__":
	main()
