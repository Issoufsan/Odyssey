# comparer_maquette.py : met la maquette choisie (site des choix) et la photo du jeu côte à côte (règle d'Issouf, 16/12).
# À lancer à la fin de CHAQUE étape qui se voit, puis regarder l'image et corriger les écarts avant de dire « teste ».
# Usage : python outils/comparer_maquette.py <page du site des choix> <lettre> <photo du jeu>
# Maquette choisie dans l'app (26/12) : python outils/comparer_maquette.py <maquette.png> <lettre> <photo du jeu>
# Exemple : python outils/comparer_maquette.py onglet_heros B captures/menu_heros/1_heros.png
# Résultat : captures/.planches/comparer_<page>_<lettre>.png (la maquette à gauche, le jeu à droite).
import re, subprocess, sys, tempfile
from pathlib import Path
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))                 # Pour importer les outils voisins.
from verifier_pages import NAVIGATEURS                                   # Chrome ou Edge, déjà cherchés là.

RACINE = Path(__file__).resolve().parent.parent                          # Le dossier du projet.
SITE = RACINE / "outils" / "choix_site"                                  # Le site des choix fabriqué.


# Photographie la maquette seule (960 x 540), sans le reste de la page.
def photo_maquette(page: str, lettre: str) -> Image.Image:
    html = (SITE / "index.html").read_text(encoding="utf-8")
    debut = html.index(f'id="v-{page}"')                                 # La page demandée...
    morceau = html[debut:html.find('<section class="vue"', debut)]
    propositions = re.split(r'(?=<details class="prop)', morceau)[1:]    # ... et ses propositions.
    choisie = next((p for p in propositions if f'<span class="lettre">{lettre}</span>' in p), None)
    if choisie is None:
        sys.exit(f"Proposition {lettre} introuvable dans la page {page}.")
    styles = "".join(re.findall(r"<style>.*?</style>", html[:html.index("</head>")] + morceau, re.S))   # Les styles du site et de la page.
    if '<div class="jeu' in choisie:                                     # Un écran dessiné en HTML :
        contenu = choisie[choisie.index('<div class="jeu'):]
    else:                                                                # ou une image toute faite.
        contenu = re.search(r"<img[^>]*>", choisie).group(0)
    seule = (f'<!DOCTYPE html><meta charset="utf-8">{styles}<style>html,body{{margin:0!important;padding:0!important;overflow:hidden;background:#000}}'
             f'body>.jeu{{position:absolute!important;left:0;top:0;transform:none!important}}body>img{{width:960px;display:block}}</style>{contenu}')
    essai = SITE / "_comparer.html"                                      # (à côté des images du site)
    navigateur = next(n for n in NAVIGATEURS if n.exists())
    try:
        essai.write_text(seule, encoding="utf-8")
        with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as d:
            sortie = Path(d) / "maquette.png"
            subprocess.run([str(navigateur), "--headless=new", "--disable-gpu", "--hide-scrollbars", "--window-size=960,540", f"--user-data-dir={d}/profil",
                            "--virtual-time-budget=3000", f"--screenshot={sortie}", essai.as_uri()], capture_output=True, timeout=90)
            return Image.open(sortie).convert("RGB").copy()
    finally:
        essai.unlink(missing_ok=True)                                    # Rien ne reste dans le site.


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")                             # Les accents, sous Windows.
    if len(sys.argv) != 4:
        sys.exit("Usage : python outils/comparer_maquette.py <page> <lettre> <photo du jeu>")
    page, lettre, photo = sys.argv[1:]
    planche = Image.new("RGB", (1930, 540), "#f2cc73")                   # Un trait doré entre les deux.
    maquette = Image.open(RACINE / page).convert("RGB") if page.endswith(".png") else photo_maquette(page, lettre)   # Une image de l'app, ou une page du site.
    page = Path(page).parent.name if page.endswith(".png") else page    # Le nom du sujet, pour le fichier de sortie.
    planche.paste(maquette.resize((960, 540)), (0, 0))
    planche.paste(Image.open(RACINE / photo).convert("RGB").resize((960, 540)), (970, 0))
    sortie = RACINE / "captures" / ".planches" / f"comparer_{page}_{lettre}.png"
    sortie.parent.mkdir(parents=True, exist_ok=True)
    planche.save(sortie)
    print("À regarder (maquette à gauche, jeu à droite) :", sortie)
