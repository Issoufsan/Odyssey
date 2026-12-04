# fabriquer_graphe.py : met une copie des tableaux (noeuds.csv, liens.csv) DANS graphe.html,
# pour que la page s'affiche tout de suite, même sans relier le dossier.
# (Tu n'as pas besoin de le lancer : la page sait aussi lire les tableaux directement.)
import csv, json, pathlib
ici = pathlib.Path(__file__).parent
def lire(nom):
    with open(ici / "tableaux" / nom, encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f, delimiter=";"))
modele = (ici / "modele_graphe.html").read_text(encoding="utf-8")
page = modele.replace("/*NOEUDS*/[]", json.dumps(lire("noeuds.csv"), ensure_ascii=False)) \
             .replace("/*LIENS*/[]", json.dumps(lire("liens.csv"), ensure_ascii=False))
(ici / "graphe.html").write_text(page, encoding="utf-8")
print("graphe.html fabriqué.")
