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
    ("outils/suivi_site/index.html", ['id="etapes"><details']),                 # Le site de suivi : feuille de route construite.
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


# ESSAI D'ENVOI (14/12) : le 11/12, le texte des rapports d'Issouf n'était plus envoyé, sans aucune erreur visible (22 rapports perdus).
# On ouvre une copie du site avec une fausse base, on remplit le formulaire comme lui, on envoie, et on compare CHAQUE champ.
FAUSSE_BASE = r"""<script>
window.BASE = {"notes/mon-rapport-vide": {cle: "mon-rapport", type: "bug", sujet: "Ancien sans texte", titre: "Ancien", gravite: "🟠", medias: [], quand: 5, date: "12/12", lu: false}};
window.PERD = false;                                              // true : la base perd le texte (pour vérifier que le brouillon reste).
const suivis = [], photo = id => ({id: id.split("/").pop(), exists: id in BASE, data: () => BASE[id]});
const prevenir = () => suivis.forEach(f => f({docs: Object.keys(BASE).map(photo)}));
const fausse = {
  doc: id => ({set: async d => { BASE[id] = JSON.parse(JSON.stringify(d)); if (PERD) delete BASE[id].vu; prevenir(); }, get: async () => photo(id),
               update: async d => { Object.assign(BASE[id], d); prevenir(); }, delete: async () => { delete BASE[id]; prevenir(); }}),
  collection: () => ({onSnapshot: f => { suivis.push(f); f({docs: Object.keys(BASE).map(photo)}); }})};
window.claude = {use: async nom => nom === "db" ? fausse : null};
</script>"""
PILOTE = r"""<script>
(async () => {
  const pause = () => new Promise(r => setTimeout(r, 150)), soucis = [], zone = document.getElementById("brouillons-mr");
  const ecrire = (c, v) => { const e = zone.querySelector(`[data-champ=${c}]`); e.value = v; e.dispatchEvent(new Event("input", {bubbles: true})); };
  const cocher = (c, v) => zone.querySelector(`[data-champ=${c}][value="${v}"]`).click();
  const envoyer = async () => { zone.querySelector("form").requestSubmit(); await pause(); };
  const trouver = s => Object.values(BASE).find(d => d.sujet === s) || {};
  const comparer = (nom, recu, voulu) => Object.entries(voulu).forEach(([k, v]) => { if (recu[k] !== v) soucis.push(`${nom} : « ${k} » pas enregistré`); });
  try {
    await pause();
    for (const type of ["bug", "idee", "ressenti"]) {              // Les 3 sortes de rapport, tous les champs remplis.
      document.getElementById("nouveau-mr").click(); cocher("type", type); cocher("gravite", "🟠");
      const voulu = {sujet: "Essai " + type, vu: "Mon texte\nsur 2 lignes " + type};
      if (type === "bug") Object.assign(voulu, {attendu: "Attendu", fait: "Étapes", frequence: "Parfois"});
      Object.entries(voulu).forEach(([k, v]) => ecrire(k, v)); await envoyer();
      comparer(type, trouver(voulu.sujet), {...voulu, type, gravite: "🟠"});
      if (zone.querySelector("[data-b]")) soucis.push(type + " : le brouillon reste après un envoi réussi");
    }
    document.querySelector('[data-modifier-mr="mon-rapport-vide"]').click();   // Réécrire un rapport arrivé sans texte.
    ecrire("vu", "Texte réécrit"); await envoyer();
    comparer("réécriture", BASE["notes/mon-rapport-vide"], {vu: "Texte réécrit", sujet: "Ancien sans texte", gravite: "🟠", quand: 5});
    PERD = true; document.getElementById("nouveau-mr").click(); cocher("type", "idee"); ecrire("sujet", "Perdu"); ecrire("vu", "À garder"); await envoyer();
    if ((zone.querySelector("[data-champ=vu]") || {}).value !== "À garder") soucis.push("envoi incomplet : le brouillon a été effacé");
    if (!document.getElementById("copies-mr").textContent.includes("Mon texte")) soucis.push("pas de copie de sécurité");
  } catch (e) { soucis.push("l'essai s'est arrêté : " + e.message); }
  const r = document.createElement("p"); r.id = "resultat-essai"; r.textContent = "ESSAI-FINI|" + soucis.join("|"); document.body.append(r);
})();
</script>"""


def essayer_envoi(nav: Path) -> list:
    """Envoie de faux rapports dans une copie du site Équipe ; renvoie les champs perdus (vide = tout arrive)."""
    page = (RACINE / "outils/equipe_site/index.html").read_text(encoding="utf-8")
    i, j = page.index("<head>") + 6, page.rindex("</body>")         # La fausse base au début, le pilote à la fin.
    page = page[:i] + FAUSSE_BASE + page[i:j] + PILOTE + page[j:]
    with tempfile.TemporaryDirectory() as dossier:
        copie = Path(dossier) / "essai.html"; copie.write_text(page, encoding="utf-8")
        r = subprocess.run([str(nav), "--headless=new", "--disable-gpu", f"--user-data-dir={Path(dossier) / 'profil'}",
                            "--virtual-time-budget=15000", "--dump-dom", copie.as_uri() + "#mesrapports"],
                           capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=90)
    m = re.search(r'id="resultat-essai">ESSAI-FINI\|([^<]*)<', r.stdout)
    if not m:
        return ["Mes rapports : l'essai d'envoi n'a pas pu se terminer"]
    return ["Mes rapports, " + s for s in m.group(1).split("|") if s]


def main() -> int:
    nav = next((n for n in NAVIGATEURS if n.exists()), None)
    if not nav:                                                    # Pas de navigateur : on prévient, sans bloquer.
        print("Pages : pas de Chrome ni d'Edge pour les vérifier (sautée).")
        return 0
    problemes = [p for page, attendus in PAGES for p in verifier(nav, page, attendus)]
    problemes += essayer_envoi(nav)                                # Un rapport envoyé arrive-t-il EN ENTIER ?
    for p in problemes:
        print("❌", p)
    print("Pages de l'équipe :", "OK" if not problemes else f"{len(problemes)} problème(s)")
    return 1 if problemes else 0


if __name__ == "__main__":
    sys.exit(main())
