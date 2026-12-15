# etape_finie.py : range une étape finie, en une seule commande (15/12, pour économiser la réserve de Claude).
#   1. docs/OBJECTIF_V1.md : l'étape quitte « PROCHAINES ÉTAPES », va en haut de « ÉTAPES TERMINÉES », les autres sont renumérotées ;
#   2. TABLEAU_EQUIPE.md : les tickets donnés passent en « 🔍 corrigé, à vérifier par celui qui l'a signalé » ;
#   3. docs/REPRISE.md : une ligne datée, tout en haut.
# Utilisation : python outils/etape_finie.py [--essai] 5 "Agrandir Valcreux" "ce qui a été fait" [--tickets 36=où vérifier 33] [--suite "la suite"]
#   Le 2e mot = un morceau du titre de l'étape : si le numéro ne correspond pas à ce titre, rien n'est écrit.
#   Étape faite en partie, ou travail hors liste : mettre 0 comme numéro (seuls les tickets et la reprise changent).
import argparse                                    # Les mots tapés après la commande.
import datetime                                    # La date du jour.
import difflib                                     # Montrer les changements en mode --essai.
import re                                          # Lire les titres en gras.
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from appliquer_equipe import cellules, ligne_de    # Lire et refaire une ligne du tableau (bloc commun).
from appliquer_projet import TITRE_ETAPES, decouper, recoller   # Découper la liste des étapes (bloc commun).

RACINE = Path(__file__).resolve().parent.parent    # Le dossier du projet.
TITRE_FINIES = "## ✅ ÉTAPES TERMINÉES"             # La partie où vont les étapes finies.


# Sort l'étape de la liste, la met en haut des étapes finies et renumérote les autres. Renvoie (lignes, son vrai titre).
def ranger_etape(lignes: list, numero: int, titre: str, resume: str, date: str) -> tuple:
    debut, fin, morceaux = decouper(lignes, TITRE_ETAPES)
    i = next((k for k, m in enumerate(morceaux) if m[0] == "el" and m[1] == str(numero)), None)   # L'étape de ce numéro.
    if i is None:
        sys.exit(f"Étape {numero} introuvable : rien n'est écrit.")
    gras = re.search(r"\*\*(.+?)\*\*", morceaux[i][2][0])                           # Son titre, en gras.
    vrai = gras.group(1) if gras else morceaux[i][2][0]
    if titre.lower() not in vrai.lower():          # Sécurité : les numéros changent souvent.
        sys.exit(f"L'étape {numero} s'appelle « {vrai} », pas « {titre} » : rien n'est écrit.")
    del morceaux[i]
    lignes = recoller(lignes, debut, fin, morceaux)                                 # Les autres avancent d'une place.
    place = next((k for k, l in enumerate(lignes) if l.startswith(TITRE_FINIES)), None)
    if place is None:
        sys.exit("Partie « ÉTAPES TERMINÉES » introuvable : rien n'est écrit.")
    while place + 1 < len(lignes) and not lignes[place + 1].startswith(("- ", "## ")):
        place += 1                                 # Saute la ligne vide sous le titre.
    return lignes[:place + 1] + [f"- ✅ **{vrai}** ({date}) : {resume} [à tester]"] + lignes[place + 1:], vrai


# Passe un ticket en 🔍 dans le journal. « ou » = où vérifier (facultatif).
def corriger_ticket(lignes: list, numero: str, ou: str) -> None:
    for k, ligne in enumerate(lignes):
        cases = cellules(ligne) if ligne.startswith("|") else []
        if len(cases) == 10 and re.fullmatch(rf"\D*#{numero}", cases[0]):           # « #36 » ou « 💡#36 ».
            if cases[9].startswith(("✅", "❌", "🚫", "🔁")):
                sys.exit(f"Le ticket #{numero} est déjà fermé : rien n'est écrit.")
            cases[9] = f"🔍 corrigé, à vérifier par {cases[4]}" + (f" ({ou})" if ou else "")
            lignes[k] = ligne_de(cases)
            return
    sys.exit(f"Ticket #{numero} introuvable : rien n'est écrit.")


# Ajoute la ligne de la reprise sous le titre du fichier.
def noter_reprise(lignes: list, texte: str) -> list:
    place = next((k for k, l in enumerate(lignes) if l.startswith("- ")), len(lignes))   # Avant la note la plus récente.
    return lignes[:place] + texte.split("\n") + [""] + lignes[place:]


# Fait tout en mémoire d'abord ; n'écrit que si TOUT a marché. Renvoie les changements, pour les montrer.
def ranger(racine: Path, numero: int, titre: str, resume: str, tickets: list, suite: str, maintenant, essai: bool) -> list:
    date = maintenant.strftime("%d/%m")
    noms = ["docs/OBJECTIF_V1.md", "TABLEAU_EQUIPE.md", "docs/REPRISE.md"]
    bruts = {n: (racine / n).read_bytes().decode("utf-8") for n in noms}
    fins = {n: "\r\n" if "\r\n" in b else "\n" for n, b in bruts.items()}           # Garder les fins de ligne de chaque fichier.
    textes = {n: b.split(fins[n]) for n, b in bruts.items()}
    if numero:
        textes[noms[0]], titre = ranger_etape(textes[noms[0]], numero, titre, resume, date)
    for t in tickets:
        n, _, ou = t.lstrip("#").partition("=")    # « 36=au village » → 36, « au village ».
        corriger_ticket(textes[noms[1]], n, ou)
    liste = " ".join("#" + t.lstrip("#").partition("=")[0] for t in tickets)
    note = f"- **{date} {maintenant.strftime('%H h %M')}** : ✅ **{titre}** : {resume}" + (f" (en 🔍 : {liste})" if liste else "")
    textes[noms[2]] = noter_reprise(textes[noms[2]], note + (f"\n  **Ensuite** : {suite}" if suite else ""))
    changements = []
    for n in noms:
        diff = [l for l in difflib.unified_diff(bruts[n].split(fins[n]), textes[n], n, n, n=0, lineterm="") if not l.startswith("@@")]
        sans = [re.sub(r"^[-+]\d+\. ", "", l) for l in diff]                        # Les lignes sans leur numéro…
        changements += [l for l, s in zip(diff, sans) if l == s or sans.count(s) == 1]   # … pour ne pas montrer celles seulement renumérotées.
    if not essai:
        for n in noms:
            (racine / n).write_bytes(fins[n].join(textes[n]).encode("utf-8"))
    return changements


def main() -> None:
    sys.stdout.reconfigure(encoding="utf-8")      # Les signes (✅, 🔍…) dans la fenêtre de Windows.
    sys.stderr.reconfigure(encoding="utf-8")
    p = argparse.ArgumentParser(description="Range une étape finie (étapes, tickets, reprise).")
    p.add_argument("numero", type=int, help="numéro de l'étape (0 = hors liste)")
    p.add_argument("titre", help="un morceau du titre de l'étape")
    p.add_argument("resume", help="ce qui a été fait, en une phrase")
    p.add_argument("--tickets", nargs="*", default=[], help="36 ou 36=où vérifier")
    p.add_argument("--suite", default="", help="ce qui vient ensuite")
    p.add_argument("--essai", action="store_true", help="montrer sans écrire")
    a = p.parse_args()
    changements = ranger(RACINE, a.numero, a.titre, a.resume, a.tickets, a.suite, datetime.datetime.now(), a.essai)
    print("=== ESSAI : rien n'est écrit ===" if a.essai else "=== Étape rangée ===")
    for l in changements:
        print(l[:170])


if __name__ == "__main__":
    main()
