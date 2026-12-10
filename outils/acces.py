# acces.py : à chaque nouvelle version du jeu (0.2, 0.3...), la mise à jour des testeurs les moins actifs est en attente
# (décision d'Issouf, 10/12). Moins actif = AUCUN rapport envoyé pendant la version qui se termine.
# Le testeur bloqué voit un message dans la fenêtre de Jouer (outils/partage/<windows|linux>/Acces.*), garde son jeu
# actuel, et demande son fichier à Issouf. Ce fichier = Mettre_a_jour.bat (ou .sh) avec SA clé : il remplace l'ancien.
# La clé n'est jamais sur GitHub : seule son empreinte est dans outils/partage/acces.txt.
#
#   python outils/acces.py version 0.2               → nouvelle version : VERSION.txt passe à 0.2.0 et la liste des bloqués est faite
#   python outils/acces.py version 0.2 --aussi testeur   → bloque aussi un compte caché (pour voir ce que voit un testeur bloqué)
#   python outils/acces.py fichier yanis             → fabrique ses fichiers dans outils/acces_fichiers/yanis/ (à lui envoyer)
#   python outils/acces.py liste                     → qui est en attente
# Après « version » : enregistrer (git commit), puis sh outils/mettre_a_jour_stable.sh.
import datetime                                    # Les dates des rapports.
import hashlib                                     # L'empreinte de la clé (la même que « git hash-object »).
import json                                        # Le fichier des clés.
import re                                          # Lire VERSION.txt.
import secrets                                     # Des clés impossibles à deviner.
import sys                                         # Les mots tapés après la commande.
from pathlib import Path                           # Les chemins.
sys.path.insert(0, str(Path(__file__).resolve().parent))
from fabriquer_equipe import CACHES, DEBUT_COMPTE, git   # Les comptes cachés et la commande git (blocs communs).

RACINE = Path(__file__).resolve().parent.parent    # Le dossier du projet.
LISTE = RACINE / "outils" / "partage" / "acces.txt"      # Prénom, version, empreinte (lu par les boutons des testeurs).
CLES = RACINE / "outils" / "acces_cles.json"             # Les clés elles-mêmes (sur ce PC seulement : .gitignore).
FICHIERS = RACINE / "outils" / "acces_fichiers"          # Les fichiers à envoyer (sur ce PC seulement).
NOUVEAU_TESTEUR = 7                                # Arrivé depuis moins de 7 jours : jamais bloqué.


# L'empreinte d'une clé, calculée comme « git hash-object » (ce que font les boutons des testeurs).
def empreinte(cle: str) -> str:
    donnees = cle.encode("utf-8")
    return hashlib.sha1(b"blob %d\x00" % len(donnees) + donnees).hexdigest()


# Le jour où la version X.Y a commencé : sa première « Version X.Y.N » enregistrée (sinon le début du compte, 09/12).
def debut_version(version: str) -> datetime.date:
    jours = git("log", "--format=%as", "--grep=^Version " + re.escape(version) + r"\.").splitlines()
    return datetime.date.fromisoformat(jours[-1]) if jours else DEBUT_COMPTE


# Les testeurs : un fichier dans rapports/, sauf Issouf et les comptes cachés (sauf ceux demandés avec --aussi).
def testeurs(aussi: list) -> list:
    noms = [f.stem for f in sorted((RACINE / "rapports").glob("*.md"))]
    return [n for n in noms if n != "issouf" and (n.capitalize() not in CACHES or n in aussi)]


# A-t-il envoyé au moins un rapport depuis ce jour ? (ses envois sur sa branche rapports-<prénom>)
def a_envoye(qui: str, depuis: datetime.date) -> bool:
    return bool(git("log", "--since=" + depuis.isoformat(), "--format=%s", "--grep=^Rapport", "origin/rapports-" + qui))


# Arrivé depuis peu ? (jour où son fichier rapports/<prénom>.md a été créé)
def nouveau(qui: str) -> bool:
    jours = git("log", "--diff-filter=A", "--format=%as", "--", "rapports/" + qui + ".md").splitlines()
    return bool(jours) and (datetime.date.today() - datetime.date.fromisoformat(jours[-1])).days < NOUVEAU_TESTEUR


# Nouvelle version X.Y : VERSION.txt, puis la liste des bloqués et leurs clés.
def nouvelle_version(version: str, aussi: list) -> None:
    texte = (RACINE / "VERSION.txt").read_text(encoding="utf-8")
    ancienne = re.search(r"^jeu=(\d+\.\d+)", texte, re.M).group(1)          # La version qui se termine (ex. 0.1).
    depuis = debut_version(ancienne)
    git("fetch", "-q", "origin")                                             # Les derniers envois des testeurs.
    bloques = [q for q in testeurs(aussi) if q in aussi or (not a_envoye(q, depuis) and not nouveau(q))]
    cles = {q: secrets.token_hex(8) for q in bloques}
    CLES.write_text(json.dumps({"version": version, "cles": cles}, indent=1), encoding="utf-8")
    lignes = ["# Mises a jour en attente pour la version " + version + " (outils/acces.py) : prenom, version, empreinte de la cle."]
    LISTE.write_text("\n".join(lignes + [f"{q} {version} {empreinte(c)}" for q, c in cles.items()]) + "\n", encoding="utf-8")
    texte = re.sub(r"^jeu=.*$", "jeu=" + version + ".0", texte, flags=re.M)
    (RACINE / "VERSION.txt").write_text(texte.rstrip("\n") + "\nnouvelle=1\n", encoding="utf-8")
    print(f"Version {version} préparée (la {ancienne} avait commencé le {depuis:%d/%m}).")
    print("En attente :", ", ".join(bloques) or "personne")


# Ses fichiers à envoyer : les boutons Mettre_a_jour de Windows et de Linux, avec sa clé.
def fichier(qui: str) -> None:
    cles = json.loads(CLES.read_text(encoding="utf-8")) if CLES.exists() else {"cles": {}}
    if qui not in cles["cles"]:
        sys.exit(f"{qui} n'est pas en attente (python outils/acces.py liste).")
    dossier = FICHIERS / qui
    dossier.mkdir(parents=True, exist_ok=True)
    for os_, nom, debut, ligne in (("windows", "Mettre_a_jour.bat", "@echo off", "rem CLE="), ("linux", "Mettre_a_jour.sh", "#!/bin/bash", "# CLE=")):
        modele = (RACINE / "outils" / "partage" / os_ / nom).read_bytes().decode("utf-8")
        fin = "\r\n" if "\r\n" in modele else "\n"
        assert modele.startswith(debut)
        (dossier / nom).write_bytes(modele.replace(debut, debut + fin + ligne + cles["cles"][qui], 1).encode("utf-8"))
    print("Fichiers à envoyer à", qui.capitalize(), ":", dossier, "(Mettre_a_jour.bat sous Windows, Mettre_a_jour.sh sous Linux)")


if __name__ == "__main__":
    mots = sys.argv[1:]
    aussi = mots[mots.index("--aussi") + 1:] if "--aussi" in mots else []
    if mots[:1] == ["version"] and len(mots) > 1 and re.fullmatch(r"\d+\.\d+", mots[1]):
        nouvelle_version(mots[1], [a.lower() for a in aussi])
    elif mots[:1] == ["fichier"] and len(mots) > 1:
        fichier(mots[1].lower())
    elif mots[:1] == ["liste"]:
        print(LISTE.read_text(encoding="utf-8") if LISTE.exists() else "Personne en attente.")
    else:
        print(__doc__ or open(__file__, encoding="utf-8").read().split("import")[0])
