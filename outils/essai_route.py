# essai_route.py : essaie la route du jeu (site Odyssey) d'un bout à l'autre, dans Chrome sans écran, avec une fausse base (15/12).
#   1. Il touche les boutons comme Issouf (accord, ordre, version, pause, mot, nouvelle étape, idée, recommandation, test), puis « Envoyer ».
#   2. Il donne la note envoyée à appliquer_projet.py, sur une COPIE de docs/OBJECTIF_V1.md.
#   3. Il vérifie que les étapes du fichier sont dans le même ordre, avec le même accord et la même version que sur la page.
# Lancer : python outils/essai_route.py (après fabriquer_suivi.py). « --photos dossier » garde aussi 2 photos (ordinateur, téléphone).
import html
import io
import json
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import appliquer_projet as ap
import fabriquer_suivi as fs
from essai_discussion import FAUSSE                # La fausse base (bloc commun).
from verifier_pages import NAVIGATEURS

SITE = Path(__file__).resolve().parent / "suivi_site"

# Les clics. « vu » = l'ordre, l'accord et la version montrés par la page juste avant l'envoi.
CLICS = r"""<script>addEventListener("load", async () => {
const P = [], t = ms => new Promise(r => setTimeout(r, ms)), Z = document.getElementById("etapes"), dire = (ok, m) => { if (!ok) P.push(m); };
const b = (a, el, val) => Z.querySelector(`button[data-a="${a}"]` + (el === undefined ? "" : `[data-el="${CSS.escape(el)}"]`) + (val ? `[data-val="${val}"]` : ""));
const clic = async (a, el, val) => { const x = b(a, el, val); if (!x || x.disabled) { P.push("bouton absent ou éteint : " + a + " " + (el || "") + " " + (val || "")); return; } x.click(); await t(20); };
const ecrire = (s, v) => { Z.querySelector(s).value = v; };
let sortie = {};
try {
  await t(600); location.hash = "#route"; await t(200);
  const E = __ETAPES__, F = __FINIES__, A = __FUTURE__;   // A : une étape d'une version future, sans accord (17/12 : seules celles-là ont le bouton).
  dire(Z.querySelectorAll(".lieu").length === __NB_VERSIONS__, "un lieu de la carte manque");
  dire(b("details", "").getAttribute("aria-expanded") === "false" && !Z.querySelector(".barre-route-details"), "la barre devrait être repliée au départ");   // Vérifie l'état replié initial.
  dire(!b("envoyer"), "« Envoyer » devrait être absent sans changement");
  dire(!b("accord", E[1]), "une étape de la version en cours demande encore un accord");
  await clic("accord", A); await clic("accord", A); dire(!b("envoyer"), "accord touché deux fois : il reste un changement");
  Z.querySelector(`details[data-cle="${CSS.escape(E[2])}"] summary`).click(); await t(60);
  await clic("accord", A); dire(Z.querySelector(`details[data-cle="${CSS.escape(E[2])}"]`).open, "la ligne ouverte se referme au redessin");
  await clic("bas", E[1]); await clic("haut", E[4]); await clic("maintenant", E[5]); await clic("pause", E[6]); await clic("version", E[7], "0.3");
  ecrire(`[data-neuf="0.1"]`, "À garder"); ecrire(`[data-mot="${CSS.escape(E[2])}"]`, "Un mot <b>"); await clic("mot", E[2]);
  dire(Z.querySelector(`[data-neuf="0.1"]`).value === "À garder", "un texte pas ajouté est perdu au redessin"); dire(!Z.querySelector(".barre-route li b"), "du HTML passe dans un mot");
  ecrire(`[data-neuf="0.2"]`, "Étape d'essai"); await clic("neuf", "", "0.2");   // (0.2 : la version en cours a d'autres étapes, « haut » est allumé)
  const neuve = [...Z.querySelectorAll("details.el")].find(d => d.textContent.includes("Étape d'essai")).dataset.cle;
  await clic("haut", neuve);
  ecrire(`[data-neuf="0.2"]`, "Idée d'essai"); await clic("idee", "", "0.2");
  Z.querySelector('[data-vue="0.2"]').click(); await t(20); dire(!Z.querySelector('[data-version="0.2"]').hidden && Z.querySelector('[data-version="0.1"]').hidden, "toucher un lieu ne montre pas sa version");
  const C = [...Z.querySelectorAll('[data-version="0.2"] .conseil [data-a="prendre"]')].map(x => x.dataset.el);
  await clic("prendre", C[0], "0.2"); await clic("refuser", C[1], "0.2"); dire(!b("prendre", C[0], "0.2") && !b("prendre", C[1], "0.2"), "une recommandation traitée reste affichée");
  if (F.length) await clic("marche", F[0]);
  await clic("pause", E[8]); await clic("details", ""); await clic("annuler");   // Déplie la barre puis annule : ne doit pas partir.
  const etapes = [...Z.querySelectorAll("details.el")].map(d => ({n: +d.querySelector(".rond").textContent, t: d.querySelector("summary > span:nth-child(2)").firstChild.textContent.trim(),
    ok: d.querySelector(".rond").classList.contains("ok"), v: d.closest("[data-version]").dataset.version})).sort((x, y) => x.n - y.n);
  const nb = JSON.parse(localStorage.getItem("odyssey-route")).length;
  await clic("envoyer"); await t(400);
  const notes = Object.entries(BASE).filter(([k]) => k.startsWith("notes/route-"));
  dire(notes.length === 1 && notes[0][1].ops.length === nb, "la note envoyée n'a pas tous les changements");
  dire(JSON.parse(localStorage.getItem("odyssey-route")).length === 0, "les changements restent après l'envoi");
  dire(Z.querySelector(".barre-route").textContent.includes("envoyé(s) le"), "rien ne dit que l'envoi attend Claude");
  dire(Z.querySelector(".barre-route-resume").textContent.includes("envoi(s) en attente"), "le résumé replié ne montre pas l'envoi en attente");   // Vérifie le résumé même replié.
  const apres = [...Z.querySelectorAll("details.el")].find(d => d.querySelector(".rond").textContent === "1");
  dire(apres.dataset.cle === E[5], "après l'envoi, la page ne montre plus les changements");
  sortie = {etapes, note: notes[0] && notes[0][1]};
} catch (e) { P.push("erreur : " + e.message); }
const r = document.createElement("pre"); r.id = "sortie-essai"; r.textContent = JSON.stringify({P, ...sortie}); document.body.append(r);
});</script>"""


# Ouvre une page dans le navigateur sans écran ; renvoie ce qu'elle contient à la fin.
def ouvrir(nav: Path, adresse: str, *plus: str) -> str:
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as d:
        return subprocess.run([str(nav), "--headless=new", "--disable-gpu", "--hide-scrollbars", f"--user-data-dir={d}", "--virtual-time-budget=40000", *plus, adresse],
                              capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=90).stdout


# La page, avec la fausse base au début et un script à la fin.
def preparer(fin: str) -> str:
    page = (SITE / "index.html").read_text(encoding="utf-8").replace("<head>", "<head>" + FAUSSE.replace("__B__", "{}"), 1)
    i = page.rindex("</body>")
    return page[:i] + fin + page[i:]


def main() -> None:
    sys.stdout.reconfigure(encoding="utf-8")
    nav = next((n for n in NAVIGATEURS if n.exists()), None)
    if not nav:
        sys.exit("Route : pas de navigateur pour l'essayer.")
    route = fs.lire_route()
    en_01 = [e["cle"] for e in route["etapes"] if e["version"] == fs.version_en_cours() and e["etat"] != "pause"]   # Celles de la version en cours.
    en_01 += [e["cle"] for e in route["etapes"] if e["cle"] not in en_01 and e["etat"] != "pause"]   # Puis les autres : l'essai en touche 9, la version en cours peut en avoir moins (17/12).
    future = next(e["cle"] for e in reversed(route["etapes"]) if e["version"] not in ("", None, fs.version_en_cours()) and not e["accord"] and e["etat"] != "pause" and e["cle"] not in en_01[:9])   # Une étape future, que les autres clics ne touchent pas.
    clics = (CLICS.replace("__ETAPES__", json.dumps(en_01)).replace("__FUTURE__", json.dumps(future)).replace("__NB_VERSIONS__", str(len(fs.lire_versions())))
             .replace("__FINIES__", json.dumps([e["cle"] for e in route["terminees"] if e["tester"]])))
    essai = SITE / "essai_route.html"              # À côté des images, effacé à la fin.
    try:
        essai.write_text(preparer(clics), encoding="utf-8")
        m = re.search(r'<pre id="sortie-essai"[^>]*>(.*?)</pre>', ouvrir(nav, essai.as_uri(), "--dump-dom"), re.S)
        if "--photos" in sys.argv:
            dossier = Path(sys.argv[sys.argv.index("--photos") + 1])
            essai.write_text(preparer('<script>location.hash = "#route";</script>'), encoding="utf-8")
            for nom, taille in (("ordinateur", "1280,2600"), ("telephone", "500,3200")):
                ouvrir(nav, essai.as_uri() + "#route", f"--window-size={taille}", f"--screenshot={dossier / ('route_' + nom + '.png')}")
    finally:
        essai.unlink(missing_ok=True)
    vu = json.loads(html.unescape(m.group(1))) if m else {"P": ["la page n'a pas répondu"]}
    problemes = vu["P"]
    if not problemes:                              # La même note, appliquée sur une copie du fichier.
        with tempfile.TemporaryDirectory() as d:
            copie, notes = Path(d) / "docs" / "OBJECTIF_V1.md", Path(d) / "notes.json"
            copie.parent.mkdir()
            shutil.copy(ap.OBJECTIF, copie)
            notes.write_text(json.dumps([{"id": "route-1", "data": vu["note"]}], ensure_ascii=False), encoding="utf-8")
            vrais = ap.OBJECTIF, fs.RACINE, sys.argv
            ap.OBJECTIF, fs.RACINE, sys.argv = copie, Path(d), ["appliquer_projet.py", str(notes)]
            sys.stdout, ecran = io.TextIOWrapper(io.BytesIO(), encoding="utf-8"), sys.stdout
            try:
                ap.main()
                sys.stdout.seek(0)
                bilan, apres, texte = sys.stdout.read(), fs.lire_route(), copie.read_text(encoding="utf-8")
            finally:
                sys.stdout = ecran
                ap.OBJECTIF, fs.RACINE, sys.argv = vrais
        titre = lambda h: html.unescape(re.sub(r"<[^>]+>", "", re.search(r"<strong>(.*?)</strong>", h).group(1))).rstrip(" :") if "<strong>" in h else ""
        fichier = [(e["numero"], e["version"], e["etat"] != "pause" and (bool(e["accord"]) or e["version"] == fs.version_en_cours())) for e in apres["etapes"]]
        page = [(e["n"], e["v"], e["ok"]) for e in vu["etapes"]]
        if fichier != page:
            problemes.append(f"le fichier ne suit pas la page : {[x for x in zip(page, fichier) if x[0] != x[1]]}")
        for e, p in zip(apres["etapes"], vu["etapes"]):
            if titre(e["html"]) and e["etat"] != "pause" and titre(e["html"]) != p["t"]:
                problemes.append(f"étape {p['n']} : « {p['t']} » sur la page, « {titre(e['html'])} » dans le fichier")
        if "INTROUVABLE" in bilan:
            problemes.append("un changement n'a pas trouvé son étape : " + bilan)
        for voulu in ("Idée d'essai (idée d'Issouf pour la 0.2", "[pas maintenant "):
            if voulu not in texte:
                problemes.append(f"absent du fichier : {voulu}")
        if "Un mot <b>" not in bilan:
            problemes.append("le mot d'Issouf n'est pas donné à Claude")
    print("Route du jeu :", "OK" if not problemes else " | ".join(problemes))
    sys.exit(1 if problemes else 0)


if __name__ == "__main__":
    main()
