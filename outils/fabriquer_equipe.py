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
from pathlib import Path            # Les chemins de fichiers.

RACINE = Path(__file__).resolve().parent.parent      # Le dossier du projet.
SOURCE = RACINE / "TABLEAU_EQUIPE.md"                      # Le tableau commun : la seule source du site.
MODELE = RACINE / "outils" / "equipe_modele.html"    # La mise en page (HTML + CSS + script).
COPIE = RACINE / "TABLEAU_EQUIPE.html"                # La même page dans le projet : les testeurs l'ouvrent d'un double-clic.
SITE = RACINE / "outils" / "equipe_site" / "index.html"   # La version claude.ai (onglets en plus, commentaires).
LIEN_ODYSSEY = "https://claude.ai/artifact/G1weQPMvvGGK3a1zAsMKgb"   # Le site principal « Odyssey ».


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
    noms = ["num", "date", "par", "gravite", "quoi", "pris_par", "le", "etat"]
    journal = [dict(zip(noms, [texte(x) for x in c])) for c in tableau(md, "## 📜 JOURNAL DES RAPPORTS") if len(c) == 8]
    return {
        "zones": zones, "rotation": rotation, "a_tester": a_tester,
        "version": version.group(1) if version else "", "journal": journal,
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
    vers_page = lambda d: modele.replace("/*DONNEES*/null", json.dumps(d, ensure_ascii=False).replace("</", "<\\/"))   # « </ » couperait la balise <script>.
    COPIE.write_text(vers_page(donnees), encoding="utf-8")       # Pour les testeurs : ouvert dans leur navigateur.
    SITE.parent.mkdir(parents=True, exist_ok=True)
    SITE.write_text(vers_page(dict(donnees, site=True, odyssey=LIEN_ODYSSEY, rapports=lire_rapports())), encoding="utf-8")
    print("Tableau de l'équipe fabriqué :", COPIE, "et", SITE)


if __name__ == "__main__":
    main()
