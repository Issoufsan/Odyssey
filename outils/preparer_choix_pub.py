# preparer_choix_pub.py : prépare le site des choix pour la mise en ligne (18/12).
# Le serveur garde au plus 512 fichiers par site : les petites images (moins de 40 Ko) sont mises DANS index.html
# (data:…), les grandes restent des fichiers. Résultat : outils/choix_pub/ (à publier en mode « replace »).
import base64, re, shutil, sys                                               # Copier, chercher, encoder.
from pathlib import Path                                                     # Les chemins.
sys.stdout.reconfigure(encoding="utf-8")                                     # Les accents s'affichent bien.
SRC = Path(__file__).resolve().parent / "choix_site"                         # Le site fabriqué.
PUB = Path(__file__).resolve().parent / "choix_pub"                          # Le site prêt à publier.
PETIT = 40_000                                                               # Sous cette taille, l'image va dans la page.
TYPES = {".png": "image/png", ".webp": "image/webp", ".jpg": "image/jpeg", ".gif": "image/gif", ".svg": "image/svg+xml"}
shutil.rmtree(PUB, ignore_errors=True)                                       # On repart de zéro.
PUB.mkdir()
page = (SRC / "index.html").read_text(encoding="utf-8")                      # La page.
cites = set(re.findall(r"(?:images|sons)/[^\"' )>$`]+", page))               # Les fichiers qu'elle cite en entier.
gardes = set()                                                               # Ceux qui restent des fichiers.
def remplacer(m):                                                            # Un chemin cité dans la page :
	chemin = m.group(0); f = SRC / chemin
	if f.is_file() and f.suffix in TYPES and f.stat().st_size < PETIT and not chemin.startswith("images/nouveau/"):
		return f"data:{TYPES[f.suffix]};base64," + base64.b64encode(f.read_bytes()).decode()   # Mise dans la page.
	gardes.add(chemin); return chemin                                        # Sinon il reste un fichier.
page = re.sub(r"(?:images|sons)/[^\"' )>$`]+", remplacer, page)              # Chaque chemin de la page.
(PUB / "index.html").write_text(page, encoding="utf-8")                      # La page prête.
for dossier in ("images/nouveau",):                                          # Les dossiers lus par un nom construit dans le code : en entier.
	for f in (SRC / dossier).rglob("*"):
		if f.is_file() and f.suffix != ".import": gardes.add(f.relative_to(SRC).as_posix())
for chemin in gardes:                                                        # Copie des fichiers gardés.
	f = SRC / chemin
	if f.is_file():
		(PUB / chemin).parent.mkdir(parents=True, exist_ok=True); shutil.copy2(f, PUB / chemin)
n = sum(1 for f in PUB.rglob("*") if f.is_file())                            # Combien de fichiers.
print(f"choix_pub : {n} fichiers (limite 512), index.html {(PUB / 'index.html').stat().st_size / 1e6:.1f} Mo")
if n > 512: sys.exit("TROP de fichiers : baisser PETIT ou retirer des images")
