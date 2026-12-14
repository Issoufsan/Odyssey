# Les messages des notifications d'Issouf (mails de GitHub), écrits par .github/workflows/notifications.yml.
# Chaque message = un commentaire sous un commit qui mentionne @Issoufsan : GitHub lui envoie alors un mail.
#   python outils/notifications.py version <commit_avant> <commit_apres>   → nouvelle version, ✋ à décider, 🔴 bloquants
#   python outils/notifications.py semaine                                → le lundi 18 h : nouvelle semaine, testeurs inactifs
# Sortie : une liste JSON de messages (un mail par message).
import datetime                                                   # Les dates (jours sans rapport).
import json                                                       # La sortie lue par le workflow.
import re                                                         # Lire les lignes du journal.
import subprocess                                                 # Lire un fichier à un commit donné (git show).
import sys                                                        # Les arguments.
from pathlib import Path                                          # Les chemins.

RACINE = Path(__file__).resolve().parent.parent                   # Le dossier du projet.
sys.path.insert(0, str(RACINE / "outils"))                        # Pour importer fabriquer_equipe (bloc commun).
MOI = "@Issoufsan"                                                # La mention qui déclenche le mail.
SITE_TICKETS = "https://claude.ai/artifact/E5tYeLGVPT1y38VLJR1Vzs#journal"   # Le journal du site Équipe (pour décider).


# Le journal d'un fichier TABLEAU_EQUIPE.md (texte) : {numéro: {colonne: valeur}}, colonnes lues par leur nom.
def journal(md: str) -> dict:
    points, entetes = {}, []
    for ligne in md.splitlines():
        cases = [c.strip() for c in ligne.strip().strip("|").split("|")]   # Les cases de la ligne.
        if cases and cases[0] == "N°":                            # La ligne des titres du journal.
            entetes = cases
        elif entetes and len(cases) == len(entetes) and re.search(r"#\d+", cases[0]):
            points[re.search(r"#(\d+)", cases[0]).group(1)] = dict(zip(entetes, cases))
    return points


# Le contenu d'un fichier à un commit (vide si le fichier n'existait pas encore).
def fichier_au_commit(commit: str, chemin: str) -> str:
    r = subprocess.run(["git", "show", f"{commit}:{chemin}"], cwd=RACINE, capture_output=True, text=True, encoding="utf-8")
    return r.stdout if r.returncode == 0 else ""


# Après une nouvelle version : ses nouveautés, et les points devenus ✋ (à décider) ou 🔴 (bloquants).
def messages_version(avant: str, apres: str) -> list:
    messages = []
    vieux, neuf = journal(fichier_au_commit(avant, "TABLEAU_EQUIPE.md")), journal(fichier_au_commit(apres, "TABLEAU_EQUIPE.md"))
    titre = subprocess.run(["git", "log", "-1", "--format=%s", apres], cwd=RACINE, capture_output=True, text=True, encoding="utf-8").stdout.strip()
    if titre.startswith("Version"):                               # Une nouvelle version est partie chez les testeurs.
        nouveautes = fichier_au_commit(apres, "outils/partage/NOUVEAUTES.txt").strip()
        messages.append(f"{MOI} 🚀 **{titre}** est partie chez les testeurs.\n\n```\n{nouveautes}\n```")
    for n, p in neuf.items():
        ancien = vieux.get(n, {})
        quoi = f"#{n} ({p.get('Par', '?')}) : {p.get('Ce qui a été signalé', '')}"
        if "✋" in p.get("État", "") and "✋" not in ancien.get("État", ""):
            messages.append(f"{MOI} ✋ **À décider** : {quoi}\n\nTa décision dans le journal du site Équipe : {SITE_TICKETS}")
        if "🔴" in p.get("Gravité", "") and "🔴" not in ancien.get("Gravité", ""):
            messages.append(f"{MOI} 🔴 **Point bloquant** : {quoi}\n\nÉtat : {p.get('État', '')}")
    return messages


# Le lundi 18 h : nouvelle semaine (réserves remises à zéro), testeurs inactifs, zones libres, ce qui attend.
def messages_semaine() -> list:
    import fabriquer_equipe as eq                                 # Le même calcul des zones que le tableau.
    md = (RACINE / "TABLEAU_EQUIPE.md").read_text(encoding="utf-8")
    m = re.search(r"\*\*Garder ses zones :\*\* ?([^\n]*)", md)
    garder = [x.strip() for x in m.group(1).split(",") if x.strip() and x.strip() != "personne"] if m else []
    donnees = eq.lire()
    _, activite, libres = eq.repartir(donnees["zones"], garder)
    lignes = [f"{MOI} 📅 **Nouvelle semaine** (lundi 18 h) : la réserve de la semaine de Claude repart de zéro. "
              "Bon moment pour faire le point et choisir les étapes de la semaine."]
    inactifs = [f"- {q} : pas de rapport depuis {a['jours']} jours" + (" → en pause" if a["pause"] else f" → {len(a['retirees'])} zone(s) en moins")
                for q, a in activite.items() if not a.get("nouveau") and a["jours"] >= 7 and not a["garde"]]
    nouveaux = [q for q, a in activite.items() if a.get("nouveau")]
    if inactifs:
        lignes += ["", "**Testeurs inactifs**"] + inactifs
    if nouveaux:
        lignes += ["", "**Premier rapport attendu** : " + ", ".join(nouveaux)]
    if libres:
        lignes += ["", f"**Zones libres** ({len(libres)}) : " + " · ".join(z["quoi"] for z in libres)]
    num = lambda r: "#" + re.sub(r"\D", "", r["num"])            # « 💡#8 » → « #8 ».
    attente = [num(r) + " " + r["quoi"] for r in donnees["journal"] if "✋" in r["etat"]]
    verifier = [num(r) + " (" + r["par"] + ")" for r in donnees["journal"] if "🔍" in r["etat"]]
    if attente:
        lignes += ["", f"**À décider** ({len(attente)}) : " + " · ".join(attente) + f"\n{SITE_TICKETS}"]
    if verifier:
        lignes += ["", f"**Corrigés, à vérifier par les testeurs** : " + ", ".join(verifier)]
    return ["\n".join(lignes)]


if __name__ == "__main__":
    if len(sys.argv) >= 4 and sys.argv[1] == "version":
        sortie = messages_version(sys.argv[2], sys.argv[3])
    elif len(sys.argv) >= 2 and sys.argv[1] == "semaine":
        sortie = messages_semaine()
    else:
        sys.exit("Usage : notifications.py version <avant> <apres> | semaine")
    print(json.dumps(sortie, ensure_ascii=False))
