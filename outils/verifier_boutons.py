# Vérifie les boutons des testeurs AVANT de les leur donner (appelé par mettre_a_jour_stable.sh ; bloque la version si erreur).
# Né du bug du 09/12 : « (e-mail) » dans un message, à l'intérieur d'un bloc ( ... ), fermait le bloc trop tôt :
# Windows lisait la suite comme une commande (« et était inattendu ») et Installer.bat se fermait tout de suite.
#   Windows (.bat) : dans un bloc ( ... ), un message (echo) ne doit contenir aucune parenthèse non protégée (^( ^)).
#   Linux (.sh)    : « bash -n » relit chaque script sans le lancer (erreur de syntaxe = refus).
# Usage : python outils/verifier_boutons.py [fichiers...]   → code 0 si tout va bien, 1 sinon (et la liste des erreurs).
import subprocess                                                 # bash -n pour les scripts Linux.
import sys                                                        # Les arguments et le code de sortie.
from pathlib import Path                                          # Les chemins.

RACINE = Path(__file__).resolve().parent.parent                   # Le dossier du projet.
DOSSIER = RACINE / "outils" / "partage"                           # Les boutons des testeurs.


# Les erreurs d'un fichier .bat : une parenthèse dans le texte d'un echo, à l'intérieur d'un bloc ( ... ).
def erreurs_bat(chemin: Path) -> list:
    erreurs, profondeur = [], 0                                   # profondeur = combien de blocs ( ... ) sont ouverts.
    for n, ligne in enumerate(chemin.read_text(encoding="utf-8", errors="replace").splitlines(), 1):
        if ligne.strip().lower().startswith(("rem ", "rem\t", "::")) or ligne.strip().lower() == "rem":
            continue                                              # Une ligne de commentaire : rien n'y compte.
        i, debut_commande = 0, True                               # debut_commande : on attend le nom d'une commande.
        while i < len(ligne):
            c = ligne[i]
            if c == "^":                                          # ^( ou ^) : caractère protégé, on le saute.
                i += 2
                continue
            if c == '"':                                          # Un texte entre guillemets : les parenthèses n'y comptent pas.
                fin = ligne.find('"', i + 1)
                i = len(ligne) if fin < 0 else fin + 1
                debut_commande = False
                continue
            if debut_commande and ligne[i:i + 4].lower() == "echo" and (i + 4 == len(ligne) or ligne[i + 4] in " .:("):
                j = i + 4                                         # Le texte du message, jusqu'au prochain & (ou la fin).
                while j < len(ligne) and ligne[j] != "&":
                    if ligne[j] == "^":
                        j += 2
                        continue
                    if ligne[j] in "()" and profondeur > 0:       # Parenthèse dans un message, DANS un bloc : le bug du 09/12.
                        if not (ligne[j] == ")" and ligne[j + 1:].strip() in ("", ")") or ligne[j:].strip(") ") == ""):
                            erreurs.append(f"{chemin.name}:{n} : parenthèse « {ligne[j]} » dans un message, à l'intérieur d'un bloc ( ... ) : écrire ^{ligne[j]} ou l'enlever")
                            break
                        if ligne[j] == ")":                       # La parenthèse finale ferme le bloc (normal).
                            profondeur -= 1
                    j += 1
                i = j
                continue
            if c == "(":
                profondeur += 1
                debut_commande = True
            elif c == ")":
                profondeur = max(0, profondeur - 1)
            elif c in "&|":
                debut_commande = True
            elif not c.isspace():
                debut_commande = debut_commande and c == "@"      # Un autre mot : ce n'est plus le début d'une commande.
            i += 1
    return erreurs


# Les erreurs d'un script .sh : bash -n (relit sans lancer).
def erreurs_sh(chemin: Path) -> list:
    try:
        r = subprocess.run(["bash", "-n", str(chemin)], capture_output=True, text=True, encoding="utf-8", errors="replace")
    except OSError:
        return []                                                 # Pas de bash ici : on ne peut pas vérifier (rare).
    return [f"{chemin.name} : {l}" for l in r.stderr.splitlines() if l.strip()] if r.returncode else []


def main(fichiers: list) -> int:
    fichiers = [Path(f) for f in fichiers] or sorted(DOSSIER.rglob("*.bat")) + sorted(DOSSIER.rglob("*.sh"))
    erreurs = [e for f in fichiers for e in (erreurs_bat(f) if f.suffix == ".bat" else erreurs_sh(f))]
    for e in erreurs:
        print("❌", e)
    print(f"Boutons des testeurs : {len(fichiers)} fichiers vérifiés, {len(erreurs)} erreur(s).")
    return 1 if erreurs else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
