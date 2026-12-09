# fabriquer_equipe.py : fabrique le site « Équipe d'Odyssey » (lecture seule, pour les testeurs) à partir de TABLEAU_EQUIPE.md.
# Il lit les tableaux de TABLEAU_EQUIPE.md (testeurs, qui teste quoi, rotation, à tester, journal des rapports)
# et écrit TABLEAU_EQUIPE.html (à la racine, envoyé aux testeurs avec le jeu ; ils l'ouvrent d'un double-clic). (la mise en page est dans outils/equipe_modele.html).
# outils/mettre_a_jour_stable.sh le relance à chaque version stable.
# Il écrit aussi outils/equipe_site/index.html : le SITE « Équipe » sur claude.ai (pour Issouf seulement), avec en plus
# l'onglet « Rapports par personne » et des boutons « Commenter » (base du site, collection « notes » : Claude les lit
# à chaque séance). Les testeurs n'ont que TABLEAU_EQUIPE.html, sans les rapports des autres.
# Lancer : python outils/fabriquer_equipe.py
import datetime                     # La date de fabrication.
import json                         # Pour mettre les données dans la page.
import re                           # Pour lire les tableaux du fichier.
import subprocess                   # Pour lire la version des testeurs dans git.
from pathlib import Path            # Les chemins de fichiers.

RACINE = Path(__file__).resolve().parent.parent      # Le dossier du projet.
SOURCE = RACINE / "TABLEAU_EQUIPE.md"                      # Le tableau commun : la seule source du site.
MODELE = RACINE / "outils" / "equipe_modele.html"    # La mise en page (HTML + CSS + script).
COPIE = RACINE / "TABLEAU_EQUIPE.html"                # La même page dans le projet : les testeurs l'ouvrent d'un double-clic.
SITE = RACINE / "outils" / "equipe_site" / "index.html"   # La version claude.ai (onglets en plus, commentaires).
LIEN_ODYSSEY = "https://claude.ai/artifact/G1weQPMvvGGK3a1zAsMKgb"   # Le site principal « Odyssey ».
GUIDES = RACINE / "docs" / "zones_de_test.md"         # Markdown → HTML (le texte est d'abord protégé : aucune balise ne passe).
def en_html(md: str) -> str:
    import html, markdown
    return markdown.markdown(html.escape(md, quote=False)) if md else ""


# Le guide détaillé de chaque zone (un « ## » par zone).
HAUT = "<!-- DÉBUT : CE QUE TU DOIS TESTER (écrit par l'équipe, ne pas modifier) -->"   # Bornes du bloc du haut,
HAUT_FIN = "<!-- FIN : CE QUE TU DOIS TESTER -->"
BAS = "<!-- DÉBUT : TES ANCIENS RAPPORTS (déjà traités, ne pas modifier) -->"          # et du bloc du bas.
BAS_FIN = "<!-- FIN : TES ANCIENS RAPPORTS -->"


# Coupe une ligne de tableau Markdown « | a | b | » en cellules ["a", "b"].
def cellules(ligne: str) -> list:
    return [c.strip() for c in ligne.strip().strip("|").split("|")]


# Enlève la mise en forme Markdown simple (**gras**, `code`, [texte](lien)) : la page n'affiche que du texte.
def texte(md: str) -> str:
    md = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", md)   # [texte](lien) -> texte
    return md.replace("**", "").replace("`", "").strip()


# Les lignes d'un tableau qui suit un titre de partie (« ## ... ») : liste de listes de cellules, sans l'en-tête.
def tableau(md: str, titre: str) -> list:
    partie = md.split(titre, 1)[1].split("\n## ", 1)[0]          # Le texte de la partie seulement.
    lignes = [l for l in partie.splitlines() if l.startswith("|")]
    return [cellules(l) for l in lignes[2:]]                      # Saute l'en-tête et la ligne « |---| ».


# Le guide détaillé de chaque zone : {nom de la zone: texte Markdown}.
def lire_guides() -> dict:
    guides = {}
    for bloc in ("\n" + GUIDES.read_text(encoding="utf-8")).split("\n## ")[1:] if GUIDES.exists() else []:
        titre, _, corps = bloc.partition("\n")
        guides[titre.strip()] = corps.strip()
    return guides


# Le guide qui va avec une zone du tableau (« 🎒 Grand menu (Tab) : sac… » → « Grand menu (Tab) »).
def guide_de(zone: str, guides: dict) -> tuple:
    for titre, corps in guides.items():
        if titre.lower() in zone.lower():
            return titre, corps
    return zone, ""


# Remplace le texte entre deux bornes (ou l'ajoute là où on le dit s'il n'y est pas encore).
def poser_bloc(md: str, debut: str, fin: str, contenu: str, en_haut: bool) -> str:
    bloc = debut + "\n" + contenu.strip() + "\n" + fin
    if debut in md and fin in md:                                 # Déjà là : on le remplace.
        return md.split(debut)[0] + bloc + md.split(fin, 1)[1]
    if en_haut:                                                   # Juste sous le titre « # Rapport de … ».
        titre, _, reste = md.partition("\n")
        return titre + "\n\n" + bloc + "\n" + reste
    return md.rstrip() + "\n\n" + bloc + "\n"                     # Tout en bas.


# Écrit dans rapports/<prénom>.md : en HAUT ses tâches en détail, en BAS ses anciens rapports (copie des archives).
def mettre_a_jour_rapports(donnees: dict, guides: dict) -> None:
    for qui, zones in donnees["zones"].items():
        fichier = RACINE / "rapports" / (qui.lower() + ".md")
        if not fichier.exists() or qui == "Issouf":               # Issouf n'est pas testeur : ses notes restent telles quelles.
            continue
        nouveau = [x["quoi"] for x in donnees["a_tester"] if qui in x["qui"]]
        haut = ["## 🎯 Ce que tu dois tester", ""]
        haut += ["**Nouveau dans cette version (" + donnees["version"] + ") :**"] + ["- " + q for q in nouveau] + [""] if nouveau else []
        for z in zones:                                           # Chaque zone, avec son guide détaillé.
            titre, corps = guide_de(z["quoi"], guides)
            haut += ["### " + z["quoi"] + (" (" + z["aller"] + ")" if z["aller"] else ""), "", corps or "(Guide détaillé bientôt.)", ""]
        haut += ["## ✍️ Ton rapport", "",
                 "Pour chaque point : où, ce que tu as fait, ce que tu vois, ce que tu attendais, et la **version** (en bas du menu Échap, ex. « v0.1.0 (mise à jour 47) »).",
                 "Un de tes points est marqué 🔍 (corrigé) ? Essaie-le, puis écris dessous « vérifié, c'est réglé » ou « pas réglé ».", ""]
        archive = RACINE / "archives" / "rapports" / (qui.lower() + ".md")
        anciens = archive.read_text(encoding="utf-8").partition("\n")[2].strip() if archive.exists() else ""
        if anciens and not anciens.startswith(("-", "#", ">", "→")):  # 1er paragraphe = l'explication pour l'équipe : on l'enlève.
            anciens = anciens.split("\n\n", 1)[1].strip() if "\n\n" in anciens else ""
        bas = "## 📁 Tes anciens rapports (déjà traités)\n\n" + (anciens or "(Aucun pour l'instant.)")
        md = fichier.read_text(encoding="utf-8")
        md = poser_bloc(md, HAUT, HAUT_FIN, "\n".join(haut), en_haut=True)
        md = poser_bloc(md, BAS, BAS_FIN, bas, en_haut=False)
        fichier.write_text(md, encoding="utf-8")


# Le détail d'un ticket : le paragraphe de rapports/<prénom>.md (ou de ses archives) qui cite son numéro (« #7 »),
# c'est-à-dire le texte du testeur et les réponses (→). Vide si le numéro n'y est pas écrit.
def detail_ticket(num: str, par: str) -> str:
    n = re.sub(r"\D", "", num)                                   # « 💡#7 » → « 7 ».
    for fichier in (RACINE / "rapports" / (par.lower() + ".md"), RACINE / "archives" / "rapports" / (par.lower() + ".md")):
        if not fichier.exists():
            continue
        md = fichier.read_text(encoding="utf-8")
        md = md.split(HAUT_FIN)[-1].split(BAS)[0] if fichier.parent.name == "rapports" and HAUT_FIN in md else md   # Sans les blocs écrits par l'équipe.
        for bloc in re.split(r"\n\s*\n", md):
            if re.search(r"#" + n + r"(?!\d)", bloc) and not bloc.lstrip().startswith((">", "|", "<!--")):
                bloc = re.sub(r"!\[([^\]]*)\]\(([^)]+)\)", lambda m: "(image : " + Path(m.group(2)).name + ")", bloc)   # Image → son nom.
                return en_html(bloc.strip())
    return ""


# La version du jeu (VERSION.txt, écrit par mettre_a_jour_stable.sh) : « v0.1.0 (mise à jour 47) ».
def version_jeu() -> str:
    f = RACINE / "VERSION.txt"
    v = dict(l.split("=", 1) for l in f.read_text(encoding="utf-8").split() if "=" in l) if f.exists() else {}
    return f"v{v['jeu']} (mise à jour {v.get('maj', '?')})" if "jeu" in v else ""


# La version qu'a un testeur : celle écrite par Envoyer_rapport dans son dernier envoi (« Rapport de Abd (v0.1.0, mise à jour 47) »).
# On ne la connaît qu'à son dernier envoi (le jeu n'envoie rien tout seul). "" si on ne sait pas.
def version_testeur(qui: str) -> str:
    try:
        sujet = subprocess.run(["git", "log", "-1", "--format=%s", "origin/rapports-" + qui.lower()], cwd=RACINE,
                               capture_output=True, text=True, encoding="utf-8").stdout
    except OSError:
        return ""
    m = re.search(r"\(v([\d.]+), mise [àa] jour (\d+)\)", sujet)
    return f"v{m.group(1)} (mise à jour {m.group(2)})" if m else ""


# Lance une commande git et rend sa sortie ("" en cas de souci).
def git(*args: str) -> str:
    try:
        return subprocess.run(["git", *args], cwd=RACINE, capture_output=True, text=True, encoding="utf-8").stdout.strip()
    except OSError:
        return ""


# Le jour du dernier envoi d'un testeur (sa branche rapports-<prénom>), ex. « 09/12 ». "" s'il n'a rien envoyé.
def dernier_envoi(qui: str) -> str:
    return git("log", "-1", "--format=%ad", "--date=format:%d/%m", "origin/rapports-" + qui.lower())


# L'historique des versions : chaque « Version 0.1.1 (mise à jour 48) » enregistrée par mettre_a_jour_stable.sh, la plus récente d'abord.
def historique_versions() -> list:
    liste = []
    for ligne in git("log", "--format=%ad|%s", "--date=format:%d/%m à %H:%M", "--grep=^Version ").splitlines():
        quand, _, sujet = ligne.partition("|")
        m = re.match(r"Version ([\d.]+) \(mise à jour (\d+)\)", sujet)
        if m:
            liste.append({"jeu": m.group(1), "maj": m.group(2), "quand": quand})
    return liste


# Lit tout ce que le site affiche.
def lire() -> dict:
    md = SOURCE.read_text(encoding="utf-8").replace("\r\n", "\n")
    # 1) Qui teste quoi : la 1re colonne est vide quand la ligne continue le testeur du dessus.
    zones, qui = {}, ""
    for c in tableau(md, "## 🗺️ QUI TESTE QUOI"):
        if c[0]:
            qui = texte(c[0])
        zones.setdefault(qui, []).append({"quoi": texte(c[1]), "aller": texte(c[2]) if len(c) > 2 else ""})
    # 2) La rotation en cours.
    m = re.search(r"\*\*Rotation n° (\d+)\*\* : ([^\n]+)", md)
    rotation = {"num": m.group(1), "jusqua": texte(m.group(2)).rstrip(".")} if m else {"num": "1", "jusqua": ""}
    # 3) À tester : « - **Prénom** : ce qu'il faut faire » (un même point peut viser deux prénoms : « Denis et Nassim »).
    partie = md.split("## 🧪 À TESTER", 1)[1].split("\n## ", 1)[0]
    version = re.search(r"\(([^)]+)\)", partie.splitlines()[0])
    a_tester = []
    for qui_md, quoi in re.findall(r"^- \*\*([^*]+)\*\* : (.+)$", partie, re.M):
        a_tester.append({"qui": [p.strip() for p in re.split(r" et |, ", qui_md)], "quoi": texte(quoi)})
    # 4) Le journal des rapports.
    noms = ["num", "date", "version", "zone", "par", "gravite", "quoi", "pris_par", "le", "etat"]
    journal = [dict(zip(noms, [texte(x) for x in c])) for c in tableau(md, "## 📜 JOURNAL DES RAPPORTS") if len(c) == 10]
    for r in journal:
        r["detail"] = detail_ticket(r["num"], r["par"])           # Le texte complet du ticket, s'il est retrouvé.
    return {
        "zones": zones, "rotation": rotation, "a_tester": a_tester,
        "version": version.group(1) if version else "", "journal": journal,
        "version_jeu": version_jeu(), "versions_testeurs": {q: version_testeur(q) for q in zones},
        "envois": {q: dernier_envoi(q) for q in zones}, "historique": historique_versions(),
        "nouveautes": (RACINE / "outils" / "partage" / "NOUVEAUTES.txt").read_text(encoding="utf-8") if (RACINE / "outils" / "partage" / "NOUVEAUTES.txt").exists() else "",
        "fabrique": datetime.datetime.fromtimestamp(SOURCE.stat().st_mtime).strftime("%d/%m à %H:%M"),   # Date du tableau (pas de la fabrication : sinon la page changerait à chaque fois).
    }


# Le rapport de chaque testeur (rapports/<prénom>.md) en HTML. Les images restent dans le projet : on écrit leur nom.
def lire_rapports() -> dict:
    import html, markdown                                        # Seulement pour le site (les testeurs n'en ont pas besoin).
    rapports = {}
    for fichier in sorted((RACINE / "rapports").glob("*.md")):
        md = fichier.read_text(encoding="utf-8")
        md = re.sub(r"!\[([^\]]*)\]\(([^)]+)\)", lambda m: "(image : " + Path(m.group(2)).name + ")", md)   # Image → son nom.
        md = re.sub(r"^# .*\n", "", md)                            # Le titre : déjà écrit par la page.
        md = re.sub(r"^>.*\n", "", md, flags=re.M)                 # Les consignes pour le testeur (lignes « > ») : inutiles ici.
        rapports[fichier.stem.capitalize()] = markdown.markdown(html.escape(md, quote=False), extensions=["tables"])
    return rapports


# Met les données dans le modèle et écrit la page des testeurs, puis le site claude.ai.
def main() -> None:
    modele = MODELE.read_text(encoding="utf-8")
    donnees = lire()
    guides = lire_guides()
    mettre_a_jour_rapports(donnees, guides)                       # Le détail des tâches dans le fichier de chaque testeur.
    for zones in donnees["zones"].values():                       # Et sur les cartes des pages (dépliable).
        for z in zones:
            z["guide"] = en_html(guide_de(z["quoi"], guides)[1])
    vers_page = lambda d: modele.replace("/*DONNEES*/null", json.dumps(d, ensure_ascii=False).replace("</", "<\\/"))   # « </ » couperait la balise <script>.
    COPIE.write_text(vers_page(donnees), encoding="utf-8")       # Pour les testeurs : ouvert dans leur navigateur.
    SITE.parent.mkdir(parents=True, exist_ok=True)
    SITE.write_text(vers_page(dict(donnees, site=True, odyssey=LIEN_ODYSSEY, rapports=lire_rapports())), encoding="utf-8")
    print("Tableau de l'équipe fabriqué :", COPIE, "et", SITE)


if __name__ == "__main__":
    main()
