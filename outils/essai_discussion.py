# Essaie les discussions des 3 sites dans Chrome sans écran, avec une fausse base : modifier, supprimer, choisir, notes qui remontent.
# Lancer : python outils/essai_discussion.py (après avoir fabriqué les sites). Écrit « OK » ou la liste des problèmes.
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from verifier_pages import NAVIGATEURS

RACINE = Path(__file__).parent
MSG = lambda qui, texte, date: {"qui": qui, "texte": texte, "choix": "", "date": date}   # Un message de la discussion.
NOTE = {"page": "jeu", "cle": "demande", "titre": "T", "texte": "note ancienne", "quand": 1, "date": "01/12 10:00", "lu": True, "reponse": "R", "reponse_date": "01/12",
        "suite": [MSG("issouf", "vieux", "01/12"), MSG("claude", "réponse", "02/12"), MSG("issouf", "AAA", "03/12"), MSG("issouf", "BBB", "04/12")], "suite_lu": False, "choix_proposes": ["OUI"]}
LUE = {"page": "jeu", "cle": "demande", "titre": "T2", "texte": "note recente", "quand": 9, "date": "05/12 10:00", "lu": True, "reponse": "R", "reponse_date": "05/12"}
NEUVE = {"page": "jeu", "cle": "demande", "titre": "T3", "texte": "pas lue", "quand": 5, "date": "04/12 10:00", "lu": False}
MR = {"cle": "mon-rapport", "page": "equipe", "type": "bug", "sujet": "S", "vu": "v"}
SITES = {   # Le dossier du site, ses documents, et le document dont on essaie la discussion.
    "suivi_site": ({"notes/a": NOTE, "notes/b": LUE, "notes/c": NEUVE}, "notes/a"),
    "equipe_site": ({"notes/a": {**NOTE, **MR}, "notes/b": {**LUE, **MR}}, "notes/a"),
    "choix_site": ({"reponses/carte": {**NOTE, "choix": "A"}}, "reponses/carte"),
}

# La fausse base : elle garde les documents et prévient la page à chaque écriture, comme la vraie.
FAUSSE = """<script>{const B=__B__,A=[],ph=k=>({id:k.split("/").pop(),exists:!!B[k],data:()=>B[k]}),dire=()=>A.forEach(f=>f({docs:Object.keys(B).map(ph)}));
const doc=k=>({get:async()=>ph(k),update:async d=>{Object.assign(B[k],d);dire()},set:async d=>{B[k]=Object.assign(B[k]||{},d);dire()},delete:async()=>{delete B[k];dire()}});
window.BASE=B;window.claude={use:async n=>n==="db"?{doc,collection:()=>({onSnapshot:f=>{A.push(f);f({docs:Object.keys(B).map(ph)})}})}:null}}</script>"""

# Les clics : supprimer BBB, modifier AAA, puis (Claude répond entre-temps) essayer de supprimer quand même.
CLICS = """<script>addEventListener("load",async()=>{const P=[],t=ms=>new Promise(r=>setTimeout(r,ms)),K="__K__";
const rep=()=>document.querySelector('details.rep[data-doc="'+K+'"]'),clic=async s=>{const b=rep()?.querySelector(s);if(!b){P.push("introuvable : "+s);return}b.click();await t(150)};
const dire=(ok,m)=>{if(!ok)P.push(m)};
try{await t(900);dire(rep(),"pas de réponse affichée");
dire(rep().querySelector("summary .att-fil"),"pas de « attend Claude » sur la ligne repliée");
dire(!rep().querySelector('[data-suppr-msg="0"]'),"un vieux message déjà répondu ne doit pas se supprimer");
if(K==="notes/a"){const l=[...document.querySelectorAll('details.rep[data-doc]')].map(x=>x.dataset.doc);dire(l.indexOf("notes/a")<l.indexOf("notes/b"),"la note relancée ne remonte pas : "+l);
 dire(!rep().closest(".anciennes, .pli-anciens"),"la note relancée est encore rangée")}
await clic('[data-suppr-msg="3"]');dire(BASE[K].suite.length===4,"supprimé au 1er clic");await clic('[data-suppr-msg="3"]');dire(BASE[K].suite.length===3,"pas supprimé au 2e clic");
await clic('[data-modif-msg="2"]');rep().querySelector(".msg textarea").value="CCC";await clic("[data-garder-msg]");dire(BASE[K].suite[2]?.texte==="CCC","pas modifié");dire(BASE[K].suite_lu===false,"suite_lu doit rester faux");
await clic("[data-choix-rep]");dire(BASE[K].suite.at(-1).choix==="OUI","choix pas envoyé");dire(!rep().querySelector("[data-choix-rep]"),"les choix restent après avoir choisi");
await clic('[data-suppr-msg="3"]');BASE[K].suite=BASE[K].suite.concat([{qui:"claude",texte:"z",date:"x",choix:""}]);await clic('[data-suppr-msg="3"]');dire(BASE[K].suite.length===5,"supprimé alors que Claude avait répondu");
const m=document.querySelector('[data-modif-doc="notes/c"]');if(BASE["notes/c"]){dire(m,"pas de bouton Modifier sur une note");m?.click();await t(150);const z=document.querySelector(".modif-doc textarea");if(z){z.value="NOUVEAU";z.parentNode.querySelector("button").click();await t(150)}dire(BASE["notes/c"].texte==="NOUVEAU","note pas modifiée")}
const p=document.getElementById("pli-attend");if(p)dire(p.tagName==="DETAILS"&&p.querySelector("#nb-attend")?.textContent,"« Ce qui t'attend » : pas de compteur sur la ligne");
}catch(e){P.push("erreur : "+e.message)}
document.title="RESULTAT["+(P.join(" | ")||"OK")+"]"})</script>"""


def main() -> None:
    nav = next((n for n in NAVIGATEURS if n.exists()), None)                 # Chrome ou Edge.
    rate = False
    for site, (docs, cle) in SITES.items():
        page = (RACINE / site / "index.html").read_text(encoding="utf-8")
        page = page.replace("<head>", "<head>" + FAUSSE.replace("__B__", json.dumps(docs)), 1)
        page = page.replace("</body>", CLICS.replace("__K__", cle) + "</body>", 1) if page.count("</body>") == 1 else page + CLICS.replace("__K__", cle)
        with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as d:
            f = Path(d) / "i.html"
            f.write_text(page, encoding="utf-8")
            r = subprocess.run([str(nav), "--headless=new", "--disable-gpu", f"--user-data-dir={d}/p", "--virtual-time-budget=9000", "--dump-dom", f.as_uri()],
                               capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=90)
        vu = re.findall(r"<title>RESULTAT\[(.*?)\]</title>", r.stdout, flags=re.S)
        print(site, ":", vu[0] if vu else "la page n'a pas répondu")
        rate = rate or vu != ["OK"]
    sys.exit(1 if rate else 0)


if __name__ == "__main__":
    main()
