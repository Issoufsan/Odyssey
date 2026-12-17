# suggestions_images.py : fabrique les images 64x64 proposées pour l'atelier à partir des icônes LPC.

from pathlib import Path                                                       # Pour manipuler les chemins de fichiers.
from PIL import Image                                                        # Pour charger, recolorer et agrandir les icônes.

RACINE = Path(__file__).resolve().parent.parent                              # Le dossier principal du projet Odyssey.
ICONES = RACINE / "assets" / "graphismes" / "lpc" / "objets" / "icones" / "rpg"  # Le dossier des icônes RPG source.
TAILLE_SOURCE = 32                                                           # La taille utile d'une icône sans son bord vide.
TAILLE_SORTIE = 64                                                           # La taille finale demandée pour les vignettes.


def _charger_icone(nom: str) -> Image.Image:
	"""Charge une icône RPG en 32x32 RGBA en retirant sa marge transparente."""
	image = Image.open(ICONES / f"{nom}.png").convert("RGBA")                # Ouvre l'image source en RGBA.
	marge = (image.width - TAILLE_SOURCE) // 2                               # Calcule l'épaisseur du bord vide autour.
	return image.crop((marge, marge, marge + TAILLE_SOURCE, marge + TAILLE_SOURCE))  # Garde le carré central de 32x32.


def _luminance(r: int, g: int, b: int) -> int:
	"""Calcule la luminosité d'un pixel entre 0 et 255."""
	return (r * 299 + g * 587 + b * 114) // 1000                             # Formule standard de luminance perçue.


def _teinter_pixel(lum: int, sombre: tuple, clair: tuple) -> tuple:
	"""Interpole une couleur entre deux tons selon la luminosité du pixel."""
	t = max(0.0, min(1.0, (lum - 55) / 185.0))                               # Ramène la luminosité utile entre 0 et 1.
	r = int(sombre[0] + (clair[0] - sombre[0]) * t)                          # Calcule la composante rouge.
	g = int(sombre[1] + (clair[1] - sombre[1]) * t)                          # Calcule la composante verte.
	b = int(sombre[2] + (clair[2] - sombre[2]) * t)                          # Calcule la composante bleue.
	return (r, g, b)                                                         # Renvoie le nouveau triplet RVB.


def _recolorer(image: Image.Image, transforme) -> Image.Image:
	"""Applique une fonction de recoloration pixel par pixel en gardant la transparence."""
	resultat = image.copy()                                                  # Copie l'image pour ne pas modifier l'originale.
	pixels = resultat.load()                                                 # Accède directement au tableau des pixels.
	for y in range(resultat.height):                                         # Parcourt chaque ligne de l'image.
		for x in range(resultat.width):                                      # Parcourt chaque colonne de l'image.
			r, g, b, a = pixels[x, y]                                        # Lit la couleur et la transparence du pixel.
			if a == 0:                                                       # Ignore les pixels complètement transparents.
				continue                                                     # Passe au pixel suivant.
			lum = _luminance(r, g, b)                                        # Calcule la luminosité du pixel.
			if lum < 45:                                                     # Garde les contours sombres intacts.
				continue                                                     # Passe au pixel suivant.
			nr, ng, nb = transforme(x, y, r, g, b, lum)                      # Calcule la nouvelle couleur du pixel.
			pixels[x, y] = (nr, ng, nb, a)                                   # Écrit le pixel recoloré avec son alpha.
	return resultat                                                          # Renvoie l'image recolorée.


def _casque_cuir() -> Image.Image:
	"""Fabrique le casque de cuir en recolorant C_Elm03 en brun cuir avec bande claire."""
	base = _charger_icone("C_Elm03")                                         # Charge la forme bien lisible de C_Elm03.
	def couleur(x: int, y: int, r: int, g: int, b: int, lum: int) -> tuple:
		if lum > 180:                                                        # Les zones les plus claires deviennent la bande claire.
			return _teinter_pixel(lum, (168, 122, 74), (224, 186, 130))      # Applique un cuir beige clair.
		return _teinter_pixel(lum, (74, 42, 22), (146, 88, 46))              # Applique un brun cuir chaud sur le reste.
	return _recolorer(base, couleur)                                         # Renvoie le casque recoloré.


def _tunique_bleue() -> Image.Image:
	"""Fabrique la tunique de rechange en recolorant A_Clothing01 en bleu de voyage."""
	base = _charger_icone("A_Clothing01")                                    # Charge la forme de tunique A_Clothing01.
	def couleur(x: int, y: int, r: int, g: int, b: int, lum: int) -> tuple:
		return _teinter_pixel(lum, (48, 76, 112), (128, 168, 212))           # Recolore le tissu en bleu-gris doux.
	return _recolorer(base, couleur)                                         # Renvoie la tunique recolorée.


def _dague_rouillee() -> Image.Image:
	"""Fabrique la dague rouillée en recolorant la lame de W_Dagger001 en rouille."""
	base = _charger_icone("W_Dagger001")                                     # Charge la dague de base W_Dagger001.
	def couleur(x: int, y: int, r: int, g: int, b: int, lum: int) -> tuple:
		est_gris = lum > 45 and b >= r - 12                                  # Repère toute la lame (grise et bleutée), sans le contour noir ni le manche brun.
		if not est_gris:                                                     # Garde le manche en bois tel quel.
			return (r, g, b)                                                 # Conserve la couleur d'origine.
		return _teinter_pixel(lum, (138, 74, 42), (196, 122, 69))            # Applique un brun rouille sur toute la lame.
	return _recolorer(base, couleur)                                         # Renvoie la dague rouillée.


def _remedes_ysolde() -> Image.Image:
	"""Fabrique le cahier de recettes en teintant I_Book en parchemin chaud."""
	base = _charger_icone("I_Book")                                          # Charge le livre ouvert I_Book.
	def couleur(x: int, y: int, r: int, g: int, b: int, lum: int) -> tuple:
		return _teinter_pixel(lum, (132, 92, 56), (244, 228, 192))           # Donne une teinte de vieux cahier parchemin.
	return _recolorer(base, couleur)                                         # Renvoie le cahier recoloré.


def _insigne_gorn() -> Image.Image:
	"""Fabrique l'insigne de Gorn en recolorant Ac_Medal03 en bronze terne de gobelin."""
	base = _charger_icone("Ac_Medal03")                                      # Charge la médaille Ac_Medal03.
	def couleur(x: int, y: int, r: int, g: int, b: int, lum: int) -> tuple:
		return _teinter_pixel(lum, (122, 90, 42), (201, 160, 90))            # Applique un bronze plus clair et lisible.
	return _recolorer(base, couleur)                                         # Renvoie l'insigne recoloré.


def _sauver(image: Image.Image, sortie: Path, fichier: str) -> None:
	"""Agrandit l'icône 32x32 en 64x64 au pixel près et l'enregistre."""
	grande = image.resize((TAILLE_SORTIE, TAILLE_SORTIE), Image.NEAREST)     # Agrandit sans flou (NEAREST).
	grande.save(sortie / fichier)                                            # Enregistre le fichier PNG dans le dossier.


def images(dossier) -> None:
	"""Fabrique toutes les images PNG proposées par suggestions.json dans dossier."""
	sortie = Path(dossier)                                                   # Convertit le chemin cible en objet Path.
	sortie.mkdir(parents=True, exist_ok=True)                                # Crée le dossier de sortie s'il manque.
	directes = {                                                             # Images reprises directement d'une autre icône.
		"couteau.png": "W_Dagger004",                                        # Couteau à lame nette.
		"gelee_verte.png": "S_Poison05",                                     # Flaque de gelée verte.
		"arc_simple.png": "W_Bow02",                                         # Arc simple en bois brun.
		"arc_long.png": "W_Bow03",                                           # Grand arc renforcé.
		"fleche.png": "W_Bow17",                                             # Flèche unique en bois.
		"epee_fer.png": "W_Sword001",                                        # Épée classique en fer.
		"casque_fer.png": "C_Elm03",                                         # Casque de fer ouvert (17/12 : le heaume fermé n'était pas reconnaissable).
		"armure_fer.png": "A_Armour02",                                      # Plastron gris en métal.
	}
	for fichier, nom_icone in directes.items():                              # Parcourt chaque image directe.
		_sauver(_charger_icone(nom_icone), sortie, fichier)                  # Charge, agrandit en 64x64 et enregistre.
	recolorees = {                                                           # Images fabriquées par recoloration.
		"casque_cuir.png": _casque_cuir(),                                   # Casque C_Elm03 en brun cuir.
		"tunique.png": _tunique_bleue(),                                     # Tunique A_Clothing01 en bleu doux.
		"dague_rouillee.png": _dague_rouillee(),                             # Dague W_Dagger001 rouillée.
		"remedes_ysolde.png": _remedes_ysolde(),                             # Cahier I_Book teinté parchemin.
		"insigne_gorn.png": _insigne_gorn(),                                 # Médaille Ac_Medal03 en bronze clair.
	}
	for fichier, img in recolorees.items():                                  # Parcourt chaque image recolorée.
		_sauver(img, sortie, fichier)                                        # Agrandit en 64x64 et enregistre.
