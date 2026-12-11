# verifier_pages.py : ouvre les pages de l'équipe dans Chrome (ou Edge), sans écran, et vérifie qu'elles marchent (11/12).
# Né de la mise à jour 87 : une erreur dans le script de TABLEAU_EQUIPE.html cassait tous les onglets, et la version était partie.
# Lancé par mettre_a_jour_stable.sh : s'il trouve un problème, la version ne part pas.
# Usage : python outils/verifier_pages.py   (code 0 = tout va bien, 1 = problème, écrit en clair)
import os, re, subprocess, sys, tempfile
from pathlib import Path

RACINE = Path(__file__).resolve().parent.parent                    # Le dossier du projet.
NAVIGATEURS = [                                                    # Chrome d'abord, sinon Edge.
    Path(os.environ.get("ProgramFiles", "C:/Program Files")) / "Google/Chrome/Application/chrome.exe",
    Path(os.environ.get("ProgramFiles(x86)", "C:/Program Files (x86)")) / "Google/Chrome/Application/chrome.exe",
    Path(os.environ.get("LOCALAPPDATA", "")) / "Google/Chrome/Application/chrome.exe",
    Path(os.environ.get("ProgramFiles(x86)", "C:/Program Files (x86)")) / "Microsoft/Edge/Application/msedge.exe",
]
# Chaque page, et ce qui doit y être une fois le script passé (preuve qu'il a tourné jusqu'au bout).
PAGES = [
    ("TABLEAU_EQUIPE.html", ['id="cartes"><article', 'id="ml-formulaire"']),   # Cartes des testeurs + onglet « Mes rapports » local.
    ("outils/equipe_site/index.html", ['id="cartes"><article']),                # Le site d'Issouf : cartes des testeurs.
]


def verifier(nav: Path, page: str, attendus: list) -> list:
    """Ouvre la page et renvoie la liste de ses problèmes (vide = tout va bien)."""
    fichier = RACINE / page
    if not fichier.exists():
        return [f"{page} : fichier introuvable"]
    with tempfile.TemporaryDirectory() as profil:                  # Un profil vide, jeté après.
        r = subprocess.run([str(nav), "--headless=new", "--disable-gpu", f"--user-data-dir={profil}", "--enable-logging=stderr", "--v=0",
                            "--virtual-time-budget=5000", "--dump-dom", fichier.as_uri()],
                           capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=90)
    erreurs = [m.group(1) for m in re.finditer(r"CONSOLE[^\]]*\] \"(Uncaught[^\"]*)\"", r.stderr)]   # Erreurs du script.
    problemes = [f"{page} : erreur dans la page : {e}" for e in erreurs]
    problemes += [f"{page} : la page ne s'est pas construite ({a} absent)" for a in attendus if a not in r.stdout]
    return problemes


def main() -> int:
    nav = next((n for n in NAVIGATEURS if n.exists()), None)
    if not nav:                                                    # Pas de navigateur : on prévient, sans bloquer.
        print("Pages : pas de Chrome ni d'Edge pour les vérifier (sautée).")
        return 0
    problemes = [p for page, attendus in PAGES for p in verifier(nav, page, attendus)]
    for p in problemes:
        print("❌", p)
    print("Pages de l'équipe :", "OK" if not problemes else f"{len(problemes)} problème(s)")
    return 1 if problemes else 0


if __name__ == "__main__":
    sys.exit(main())
