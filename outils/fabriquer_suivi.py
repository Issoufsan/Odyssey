# fabriquer_suivi.py : fabrique la partie « Suivi du projet » du site des choix (une page web en lecture seule).
# Il lit les fichiers du projet (objectif v1, feuille de route, rapports, tests, git, captures)
# et écrit tout dans outils/suivi_site/ : index.html + images/ (miniatures des captures en JPEG).
# Claude publie ensuite ce dossier comme page claude.ai (lien dans l'accueil de la planche « Choix d'Odyssey »).
# Lancer : python outils/fabriquer_suivi.py   (la mise en page est dans outils/suivi_modele.html)
import datetime                     # La date de fabrication.
import html                         # Pour protéger le texte dans la page (< > &).
import json                         # Pour écrire les données dans la page.
import re                           # Pour lire les tableaux du fichier OBJECTIF_V1.
import subprocess                   # Pour demander l'historique à git.
from pathlib import Path            # Les chemins de fichiers.

import markdown                     # Transforme le texte Markdown (rapports, feuille de route) en HTML.
from PIL import Image               # Pour fabriquer les miniatures des captures.

RACINE = Path(__file__).resolve().parent.parent      # Le dossier du projet.
SORTIE = RACINE / "outils" / "suivi_site"            # Où on écrit le site (ignoré par git).
IMAGES = SORTIE / "images"                           # Les miniatures.
LIEN_CHOIX = "https://claude.ai/artifact/4feq7MSCFqXJjTCBcxVCqP"   # La planche des choix.


# Lit un fichier texte du projet (vide s'il n'existe pas).
def lire(chemin: Path) -> str:
    return chemin.read_text(encoding="utf-8") if chemin.exists() else ""


# Les versions (tableau « Les étapes (petites versions) » de OBJECTIF_V1.md) : numéro, nom, contenu.
def lire_versions() -> list:
    texte = lire(RACINE / "docs" / "OBJECTIF_V1.md")
    versions = []
    for num, nom, quoi in re.findall(r"^\| (\d\.\d) \| ([^|]+) \| ([^|]+) \|$", texte, re.M):
        versions.append({"num": num, "nom": nom.strip(), "quoi": quoi.strip()})
    return versions


# La version en cours : celle écrite dans le titre « OÙ ON EN EST (version 0.1 ...) ».
def version_en_cours() -> str:
    m = re.search(r"OÙ ON EN EST \(version (\d\.\d)", lire(RACINE / "docs" / "OBJECTIF_V1.md"))
    return m.group(1) if m else "0.1"


# Le dernier résultat des tests SANS échec : (réussis, total). Un essai partiel ou en échec (pendant qu'on
# travaille) ne remplace pas le dernier bon résultat, gardé dans outils/suivi_site/derniers_tests.json.
def lire_tests() -> tuple:
    garde = SORTIE / "derniers_tests.json"
    m = re.search(r"RÉSULTAT : (\d+) tests, (\d+) réussis, (\d+) échoués", lire(RACINE / "tests" / "resultats.txt"))
    if m and int(m.group(3)) == 0:                        # Série sans échec : c'est le nouveau résultat.
        garde.write_text(json.dumps([int(m.group(2)), int(m.group(1))]), encoding="utf-8")
    if garde.exists():
        return tuple(json.loads(garde.read_text(encoding="utf-8")))
    return (0, 0)


# Les 30 derniers enregistrements git : date, message.
def lire_git() -> list:
    sortie = subprocess.run(["git", "log", "-30", "--date=format:%d/%m %H:%M", "--pretty=%ad\t%s"],
                            cwd=RACINE, capture_output=True, text=True, encoding="utf-8").stdout
    return [dict(zip(("date", "texte"), ligne.split("\t", 1))) for ligne in sortie.splitlines() if "\t" in ligne]


# Le nombre total d'enregistrements et le premier jour du projet.
def compter_git() -> tuple:
    total = subprocess.run(["git", "rev-list", "--count", "HEAD"], cwd=RACINE, capture_output=True, text=True).stdout.strip()
    premier = subprocess.run(["git", "log", "--reverse", "--date=format:%d/%m/%Y", "--pretty=%ad"],
                             cwd=RACINE, capture_output=True, text=True).stdout.split("\n")[0]
    return int(total or 0), premier


# Le temps total (ligne « Temps total : X h YY » de SUIVI_TEMPS.md).
def lire_temps() -> str:
    m = re.search(r"Temps total : ([^*]+)\*\*", lire(RACINE / "docs" / "SUIVI_TEMPS.md"))
    return m.group(1).strip() if m else "?"


# Range une capture dans une famille, d'après son nom (jour_, nuit_, interieur_, sous-dossier).
def famille(chemin: Path) -> str:
    if chemin.name.startswith("plan_"):
        return "Cartes entières"
    if "bac_a_sable" in chemin.name or "village_essai" in chemin.name:
        return "Bacs à sable"
    if chemin.name.startswith("interieur_"):
        return "Intérieurs"
    if chemin.name.startswith("nuit_"):
        return "Cartes de nuit"
    if chemin.name.startswith("jour_"):
        return "Cartes de jour"
    return "Autres"


# Une légende lisible à partir du nom de fichier (« jour_valcreux_porte_12_8 » → « valcreux · porte 12 8 »).
def legende(nom: str) -> str:
    nom = re.sub(r"^(plan_)?(jour|nuit|interieur)_", lambda m: ("de " + m.group(2) + " : ") if m.group(1) else "", nom)
    return nom.replace("_sortie_", " · sortie ").replace("_porte_", " · porte ").replace("_", " ")


# Fabrique les miniatures (JPEG 480 px de large) et renvoie la liste des images par famille.
def fabriquer_miniatures() -> dict:
    IMAGES.mkdir(parents=True, exist_ok=True)
    familles: dict = {}
    for png in sorted((RACINE / "captures").rglob("*.png")):
        if png.parent.name == "bac_a_sable" or "_porte_" in png.name or "_sortie_" in png.name:
            continue                                     # Doublons et vérifications techniques (portes, sorties) : pas dans la galerie.
        nom = png.stem if png.parent.name == "captures" else png.parent.name + "_" + png.stem   # Nom unique.
        cible = IMAGES / (nom + ".jpg")
        if not cible.exists() or cible.stat().st_mtime < png.stat().st_mtime:   # Seulement si la capture a changé.
            im = Image.open(png).convert("RGB")
            im.thumbnail((960, 960) if png.name.startswith("plan_") else (480, 480))   # Les cartes entières en plus grand.
            im.save(cible, "JPEG", quality=78)
        familles.setdefault(famille(png), []).append({"src": "images/" + cible.name, "nom": legende(png.stem)})
    return familles


# Transforme un fichier Markdown en HTML ; le texte est d'abord protégé (< > &) pour qu'aucune balise ne passe.
def en_html(texte: str) -> str:
    return markdown.markdown(html.escape(texte, quote=False), extensions=["tables"])


# Assemble toutes les données et écrit la page.
def fabriquer() -> None:
    SORTIE.mkdir(parents=True, exist_ok=True)
    reussis, total = lire_tests()
    nb_commits, premier_jour = compter_git()
    feuille = lire(RACINE / "FEUILLE_DE_ROUTE.md")
    donnees = {
        "fabrique": datetime.datetime.now().strftime("%d/%m/%Y à %H:%M"),
        "version": version_en_cours(),
        "versions": lire_versions(),
        "tests": [reussis, total],
        "commits": nb_commits,
        "premier": premier_jour,
        "temps": lire_temps(),
        "git": lire_git(),
        "images": fabriquer_miniatures(),
        "rapports": en_html(lire(RACINE / "TABLEAU_EQUIPE.md")),
        "feuille": en_html(feuille),
        "choix": LIEN_CHOIX,
    }
    modele = lire(Path(__file__).resolve().parent / "suivi_modele.html")          # La mise en page.
    page = modele.replace("/*DONNEES*/null", json.dumps(donnees, ensure_ascii=False).replace("</", "<\\/"))
    (SORTIE / "index.html").write_text(page, encoding="utf-8")
    print("Site fabriqué :", SORTIE, "|", sum(len(v) for v in donnees["images"].values()), "images")


if __name__ == "__main__":
    fabriquer()
