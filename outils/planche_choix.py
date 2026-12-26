# planche_choix.py : fabrique les planches d'un découpage en images pour la fenêtre de choix de l'app Bureau IA (26/12, choix d'Issouf).
# Usage : python outils/planche_choix.py   →   docs/maquettes/scene_kael/A_1.png, A_2.png, B_1.png...
import sys, textwrap                                                         # Accents sous Windows, coupe des lignes.
from pathlib import Path                                                     # Chemins de fichiers.
from PIL import Image, ImageDraw, ImageFont                                  # Dessin de la planche.

RACINE = Path(__file__).resolve().parent.parent                              # Le dossier du projet.
sys.path.insert(0, str(RACINE / "outils"))                                   # Pour importer les outils voisins.
LARGEUR, HAUTEUR, COLONNES, PAR_PAGE = 620, 349, 3, 5                        # Taille d'une image, colonnes, images par planche.
CASE_X, CASE_Y, BORD = 640, 600, 20                                          # Une case (image + texte) et la marge.


# La police du texte, simple et lisible.
def police(taille: int, gras: bool = False):
    return ImageFont.truetype("C:/Windows/Fonts/" + ("segoeuib.ttf" if gras else "segoeui.ttf"), taille)


# Écrit un texte coupé en lignes et rend la hauteur où continuer.
def ecrire(dessin, x: int, y: int, texte: str, taille: int, couleur: str, gras: bool = False, lettres: int = 56) -> int:
    for ligne in textwrap.wrap(texte, lettres):                              # Une ligne à la fois.
        dessin.text((x, y), ligne, font=police(taille, gras), fill=couleur)
        y += int(taille * 1.3)                                               # L'interligne.
    return y


# Une proposition = une ou deux planches ; la première case dit son nom et son idée.
def planches(lettre: str, titre: str, idee: str, moments: list, images: Path, sortie: Path) -> None:
    sortie.mkdir(parents=True, exist_ok=True)                                # Le dossier de sortie.
    total = sum(m[2] for m in moments)                                       # La durée de toute la scène.
    pages = -(-len(moments) // PAR_PAGE)                                     # Le nombre de planches.
    for page in range(pages):
        planche = Image.new("RGB", (COLONNES * CASE_X + BORD, 2 * CASE_Y + BORD), "#1d1726")   # Le fond sombre du site.
        dessin = ImageDraw.Draw(planche)
        y = ecrire(dessin, BORD, 40, f"{lettre}. {titre}", 40, "#f2cc73", True, 27)            # Le nom de la proposition.
        y = ecrire(dessin, BORD, y + 16, idee, 26, "#ffffff", False, 46)                       # Ce qui la distingue.
        ecrire(dessin, BORD, y + 16, f"Planche {page + 1} sur {pages} · {len(moments)} images, environ {total} secondes", 24, "#b3a9c2", False, 50)
        for i, (image, nom, duree, bouge, camera, son) in enumerate(moments[page * PAR_PAGE:(page + 1) * PAR_PAGE], 1):
            x, haut = BORD + i % COLONNES * CASE_X, BORD + i // COLONNES * CASE_Y              # La case 0 est prise par le titre.
            planche.paste(Image.open(images / f"{image}.png").convert("RGB").resize((LARGEUR, HAUTEUR), Image.LANCZOS), (x, haut))
            y = ecrire(dessin, x, haut + HAUTEUR + 6, f"{page * PAR_PAGE + i}. {nom} · {duree} s", 26, "#f2cc73", True, 46)
            y = ecrire(dessin, x, y, bouge, 22, "#ffffff")                                     # Ce qui bouge.
            y = ecrire(dessin, x, y, "Caméra : " + camera, 22, "#b3a9c2")                      # La caméra.
            ecrire(dessin, x, y, "Son : " + son, 22, "#b3a9c2")                                # Le son.
        planche.save(sortie / f"{lettre}_{page + 1}.png")                                      # La planche finie.


if __name__ == "__main__":
    import choix_scene_kael_2312 as kael                                     # Les trois découpages de la trahison de Kael.
    noms = {"A": ("Le film", "On voit tout le lieu, puis la caméra se resserre. On comprend où chacun se trouve, et la tension monte petit à petit."),
            "B": ("Les regards", "Gros plans et silences. Presque pas d'action : tout passe par les visages et les mains, et Kael disparaît dans l'ombre."),
            "C": ("Dans ses yeux", "La caméra reste avec le héros, et tu gardes la manette pendant la fuite et les vagues. La grille te tombe au nez.")}
    for lettre, (titre, idee) in noms.items():
        planches(lettre, titre, idee, kael.DECOUPAGES[lettre], RACINE / "outils/choix_site/images/scene_kael", RACINE / "docs/maquettes/scene_kael")
