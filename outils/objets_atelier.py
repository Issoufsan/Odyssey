# objets_atelier.py : met à jour les OBJETS de l'atelier du site Odyssey d'après le jeu (16/12).
# À lancer quand le catalogue des objets change : python outils/objets_atelier.py, puis python outils/fabriquer_suivi.py
# Il écrit : « objets » et « icones » dans outils/odyssey_donnees/atelier.json, et les images (planche des icônes, images à part).
# Un objet créé sur le site mais pas encore dans le jeu est gardé.
import json
import subprocess
import tempfile
from pathlib import Path

from PIL import Image

RACINE = Path(__file__).resolve().parent.parent                                  # Le dossier du projet.
DONNEES = RACINE / "outils" / "odyssey_donnees" / "atelier.json"                 # Les données de l'atelier.
IMAGES = RACINE / "outils" / "suivi_site" / "images" / "atelier"                 # Les images de l'atelier dans le site.
ICONES = RACINE / "assets" / "graphismes" / "lpc" / "objets" / "icones" / "rpg"  # Toutes les icônes d'objets du jeu.
GODOT = Path.home() / "AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
COLONNES, TAILLE = 32, 32                                                        # La planche : 32 icônes par ligne, de 32 pixels.


# Fabrique la planche de toutes les icônes et renvoie leurs noms, dans l'ordre de la planche.
def planche() -> list:
    fichiers = sorted(ICONES.glob("*.png"))                                      # Toutes les icônes, par nom.
    image = Image.new("RGBA", (COLONNES * TAILLE, -(-len(fichiers) // COLONNES) * TAILLE))   # Une grande image transparente.
    for i, f in enumerate(fichiers):
        icone = Image.open(f).convert("RGBA")                                    # L'icône (34 pixels, avec un bord vide)...
        marge = (icone.width - TAILLE) // 2                                      # ... dont on garde le milieu.
        icone = icone.crop((marge, marge, marge + TAILLE, marge + TAILLE))
        image.paste(icone, (i % COLONNES * TAILLE, i // COLONNES * TAILLE))
    image.quantize(256).save(IMAGES / "icones.png", optimize=True)               # 256 couleurs : une image bien plus légère.
    return [f.stem for f in fichiers]


# Demande au jeu la liste de ses objets.
def objets_du_jeu() -> list:
    with tempfile.TemporaryDirectory() as dossier:
        sortie = Path(dossier) / "objets.json"                                   # Le fichier écrit par Godot.
        subprocess.run([str(GODOT), "--headless", "--path", str(RACINE), "-s", "res://outils/exporter_objets.gd", "--", sortie.as_posix(), IMAGES.as_posix()],
                       check=True, capture_output=True, timeout=120)
        return json.loads(sortie.read_text(encoding="utf-8"))


if __name__ == "__main__":
    IMAGES.mkdir(parents=True, exist_ok=True)
    donnees = json.loads(DONNEES.read_text(encoding="utf-8"))
    jeu = objets_du_jeu()
    connus = {o["cle"] for o in jeu}                                             # Les objets qui existent dans le jeu.
    en_attente = [o for o in donnees.get("objets", []) if o["cle"] not in connus and not o.get("source", "").startswith("jeu/")]   # Créés sur le site, pas encore dans le jeu.
    donnees["objets"] = jeu + en_attente
    donnees["icones"] = {"image": "images/atelier/icones.png", "colonnes": COLONNES, "taille": TAILLE, "noms": planche()}
    DONNEES.write_text(json.dumps(donnees, ensure_ascii=False, indent=2), encoding="utf-8", newline="\n")
    print(len(jeu), "objets du jeu,", len(en_attente), "en attente,", len(donnees["icones"]["noms"]), "icônes")
