# apercus_graphismes.py : fabrique une planche-aperçu (image PNG réduite) pour chaque pack de graphismes.
# Un « pack » = un dossier assets/graphismes/lpc/<catégorie>/<pack>/ (catégories : ville, interieurs,
# nature, donjons, monstres, packs_personnages, animaux). Les planches vont dans recherche/apercus/<catégorie>__<pack>.png
# et servent à l'inventaire (recherche/inventaire_graphismes.md) : on voit d'un coup d'œil ce que contient un pack.
# Lancer depuis la racine du projet :   python outils/apercus_graphismes.py            (tous les packs)
#                                       python outils/apercus_graphismes.py taverne    (seulement les packs dont le nom contient « taverne »)
# Il faut la bibliothèque Pillow (pip install pillow).

import os                                   # Pour parcourir les dossiers.
import sys                                  # Pour lire le filtre donné en argument.
from PIL import Image, ImageDraw, ImageFont  # Pour ouvrir, réduire et coller les images, et écrire les noms.

Image.MAX_IMAGE_PIXELS = None               # Certaines planches sont très grandes : on accepte quand même de les ouvrir.

RACINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")          # La racine du projet.
LPC = os.path.join(RACINE, "assets", "graphismes", "lpc")                          # Où sont les graphismes.
SORTIE = os.path.join(RACINE, "recherche", "apercus")                              # Où ranger les planches-aperçus.
CATEGORIES = ["ville", "interieurs", "nature", "donjons", "monstres", "packs_personnages", "animaux"]   # Les catégories à parcourir.
LARGEUR_PLANCHE = 1600                      # Largeur maximale d'une planche-aperçu, en pixels.
TAILLE_VIGNETTE = 384                       # Côté maximal d'une vignette (une image du pack, réduite si plus grande).
MAX_IMAGES = 40                             # Nombre maximal d'images montrées par pack (les gros packs sont coupés).
HAUTEUR_NOM = 12                            # Hauteur de la bande où l'on écrit le nom du fichier sous la vignette.
MARGE = 6                                   # Espace entre deux vignettes.
FOND_A = (40, 40, 48, 255)                  # Couleur 1 du damier de fond (pour voir la transparence).
FOND_B = (56, 56, 66, 255)                  # Couleur 2 du damier de fond.
try:
    POLICE = ImageFont.load_default(11)     # Police avec accents (Pillow 10.1 et plus).
except TypeError:
    POLICE = ImageFont.load_default()       # Anciennes versions de Pillow : police simple, sans accents.


# Renvoie la liste des dossiers de packs : (catégorie, nom du pack, chemin complet).
def lister_packs(filtre):
    packs = []                                                         # La liste à remplir.
    for categorie in CATEGORIES:                                       # Chaque catégorie...
        dossier = os.path.join(LPC, categorie)                         # ... a son dossier.
        if not os.path.isdir(dossier):                                 # Catégorie absente : on passe.
            continue
        for pack in sorted(os.listdir(dossier)):                       # Chaque sous-dossier est un pack.
            chemin = os.path.join(dossier, pack)                       # Le chemin complet du pack.
            if os.path.isdir(chemin) and (not filtre or filtre in pack):   # Un dossier, et qui passe le filtre.
                packs.append((categorie, pack, chemin))                # On le garde.
    return packs


# Renvoie les images .png d'un pack (chemins relatifs au pack), triées, au plus MAX_IMAGES.
def lister_images(chemin_pack):
    images = []                                                        # La liste à remplir.
    for dossier, _sous, fichiers in os.walk(chemin_pack):              # On descend dans tous les sous-dossiers.
        for f in fichiers:                                             # Chaque fichier...
            if f.lower().endswith(".png"):                             # ... s'il est en .png ...
                images.append(os.path.relpath(os.path.join(dossier, f), chemin_pack))   # ... est ajouté (chemin relatif).
    images.sort()                                                      # Ordre alphabétique : planche stable d'une fois sur l'autre.
    if len(images) > MAX_IMAGES:                                       # Trop d'images (ex. 400 tuiles séparées) :
        pas = len(images) / MAX_IMAGES                                 # on en prend une régulièrement, pour voir un peu de tout.
        images = [images[int(i * pas)] for i in range(MAX_IMAGES)]
    return images


# Réduit une image pour qu'elle tienne dans un carré TAILLE_VIGNETTE (sans l'agrandir), en gardant les pixels nets.
def vignette(image):
    largeur, hauteur = image.size                                      # Taille d'origine.
    echelle = min(1.0, TAILLE_VIGNETTE / max(largeur, hauteur))        # Facteur de réduction (1 = taille réelle).
    if echelle < 1.0:                                                  # Trop grande : on réduit.
        image = image.resize((max(1, int(largeur * echelle)), max(1, int(hauteur * echelle))), Image.NEAREST)
    return image, echelle                                              # On renvoie aussi l'échelle, pour l'écrire sous l'image.


# Dessine un damier (fond) de la taille donnée.
def damier(largeur, hauteur):
    fond = Image.new("RGBA", (largeur, hauteur), FOND_A)               # Fond uni, couleur 1.
    dessin = ImageDraw.Draw(fond)                                      # Pour dessiner les cases.
    for y in range(0, hauteur, 16):                                    # Une rangée de cases tous les 16 px...
        for x in range((y // 16) % 2 * 16, largeur, 32):               # ... une case sur deux, décalée d'une rangée à l'autre.
            dessin.rectangle([x, y, x + 15, y + 15], fill=FOND_B)      # La case de couleur 2.
    return fond


# Fabrique la planche-aperçu d'un pack et l'enregistre. Renvoie le chemin de la planche (ou None si le pack n'a pas d'image).
def planche(categorie, pack, chemin_pack):
    noms = lister_images(chemin_pack)                                  # Les images à montrer.
    if not noms:                                                       # Aucune image : pas de planche.
        return None
    vignettes = []                                                     # (image réduite, texte à écrire dessous)
    for nom in noms:                                                   # Chaque image du pack...
        try:
            image = Image.open(os.path.join(chemin_pack, nom)).convert("RGBA")   # ... ouverte en couleurs + transparence.
        except OSError:                                                # Image illisible : on la saute.
            continue
        taille = image.size                                            # Taille réelle, pour l'écrire.
        petite, echelle = vignette(image)                              # Version réduite.
        texte = "%s %dx%d%s" % (os.path.basename(nom)[:40], taille[0], taille[1], "" if echelle == 1 else " (x%.2f)" % echelle)
        vignettes.append((petite, texte))                              # On la garde avec sa légende.
    # Rangement en lignes : on remplit une ligne jusqu'à LARGEUR_PLANCHE, puis on passe à la suivante.
    lignes, ligne, largeur_ligne = [], [], 0                           # Les lignes finies, la ligne en cours, sa largeur.
    for petite, texte in vignettes:
        largeur_case = max(petite.width, min(len(texte) * 6, 240)) + MARGE   # Une case = l'image ou sa légende, la plus large.
        if ligne and largeur_ligne + largeur_case > LARGEUR_PLANCHE:   # Plus de place : nouvelle ligne.
            lignes.append(ligne)
            ligne, largeur_ligne = [], 0
        ligne.append((petite, texte, largeur_case))                    # On ajoute la case à la ligne.
        largeur_ligne += largeur_case
    if ligne:                                                          # La dernière ligne commencée.
        lignes.append(ligne)
    # Taille de la planche : la ligne la plus large, et la somme des hauteurs des lignes.
    largeur = max(max(sum(c[2] for c in l) for l in lignes) + MARGE, 7 * (len(categorie) + len(pack)) + 160)   # Assez large aussi pour le titre.
    hauteurs = [max(c[0].height for c in l) + HAUTEUR_NOM + MARGE for l in lignes]
    titre = 18                                                         # Bande du titre en haut.
    feuille = damier(largeur, titre + sum(hauteurs) + MARGE)           # Le fond.
    dessin = ImageDraw.Draw(feuille)                                   # Pour écrire.
    dessin.text((MARGE, 3), "%s / %s  (%d images montrées)" % (categorie, pack, len(vignettes)), fill=(255, 230, 120, 255), font=POLICE)
    y = titre                                                          # Hauteur de la ligne en cours.
    for l, h in zip(lignes, hauteurs):                                 # Chaque ligne...
        x = MARGE                                                      # ... commence à gauche.
        for petite, texte, largeur_case in l:                          # Chaque case de la ligne :
            feuille.alpha_composite(petite, (x, y))                    # on colle l'image,
            dessin.text((x, y + petite.height + 1), texte, fill=(200, 200, 210, 255), font=POLICE)   # et on écrit sa légende dessous.
            x += largeur_case                                          # Case suivante, à droite.
        y += h                                                         # Ligne suivante, en dessous.
    os.makedirs(SORTIE, exist_ok=True)                                 # Le dossier de sortie existe.
    fichier = os.path.join(SORTIE, "%s__%s.png" % (categorie, pack))   # Nom de la planche.
    feuille.convert("RGB").save(fichier, optimize=True)                # On l'enregistre (sans transparence : plus léger).
    return fichier


# Programme principal : une planche par pack.
def main():
    filtre = sys.argv[1] if len(sys.argv) > 1 else None                # Filtre facultatif sur le nom du pack.
    os.makedirs(SORTIE, exist_ok=True)                                 # Le dossier de sortie existe.
    ignore = os.path.join(SORTIE, ".gdignore")                         # Fichier qui dit à Godot de ne pas importer ces planches.
    if not os.path.exists(ignore):
        open(ignore, "w").close()
    total = 0                                                          # Nombre de planches faites.
    for categorie, pack, chemin in lister_packs(filtre):               # Chaque pack...
        fichier = planche(categorie, pack, chemin)                     # ... reçoit sa planche.
        if fichier:
            total += 1
            print("Planche :", os.path.relpath(fichier, RACINE))       # On affiche ce qui a été fait.
    print(total, "planches dans", os.path.relpath(SORTIE, RACINE))


main()
