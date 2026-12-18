# fabriquer_suivi.py : fabrique le site principal « ODYSSEY » (ancien « Suivi d'Odyssey », renommé le 09/12).
# Onglets : État du jeu (versions cliquables, chiffres, changements, captures), Feuille de route (étapes et idées,
# Issouf ajoute et commente), Histoire et PNJ (résumé, personnages, commentaires) + liens vers les autres sites.
# Il lit les fichiers du projet et écrit tout dans outils/suivi_site/ : index.html + images/ (miniatures JPEG).
# Les commentaires et ajouts d'Issouf vont dans la base du site (collection « notes ») : Claude les lit
# à chaque séance (db_list, slug 799ac189-9139-4dc7-903a-2b4129eb99a0), les range, puis met « lu » à vrai.
# Lancer : python outils/fabriquer_suivi.py   (la mise en page est dans outils/suivi_modele.html)
import sys as _sys; _sys.path.insert(0, str(__import__('pathlib').Path(__file__).resolve().parent))   # (Pour trouver animations.py.)
from animations import animer       # Les animations communes aux 3 sites.
import choix_atelier_1612           # Les images de l'Atelier (16/12).
import datetime                     # La date de fabrication.
import html                         # Pour protéger le texte dans la page (< > &).
import json                         # Pour écrire les données dans la page.
import re                           # Pour lire les tableaux du fichier OBJECTIF_V1.
import subprocess                   # Pour demander l'historique à git.
from pathlib import Path            # Les chemins de fichiers.

import markdown                     # Transforme le texte Markdown (rapports, feuille de route) en HTML.
from PIL import Image               # Pour fabriquer les miniatures des captures.

RACINE = Path(__file__).resolve().parent.parent      # Le dossier du projet.
SORTIE = RACINE / "outils" / "suivi_site"            # Où on écrit le site (ignoré par git).
IMAGES = SORTIE / "images"                           # Les miniatures.
JOURS_NOUVEAU = 3                                    # Une étape reste marquée « Nouveau » pendant 3 jours.
LIEN_CHOIX = "https://claude.ai/artifact/4feq7MSCFqXJjTCBcxVCqP"   # La planche des choix.
LIEN_EQUIPE = "https://claude.ai/artifact/E5tYeLGVPT1y38VLJR1Vzs"                                                   # Le site de l'équipe (vide = pas encore fait).


# Lit un fichier texte du projet (vide s'il n'existe pas).
def lire(chemin: Path) -> str:
    return chemin.read_text(encoding="utf-8") if chemin.exists() else ""


# Les versions (tableau « Les étapes (petites versions) » de OBJECTIF_V1.md) : numéro, nom, contenu.
def lire_versions() -> list:
    texte = lire(RACINE / "docs" / "OBJECTIF_V1.md")
    versions = []
    for num, nom, quoi in re.findall(r"^\| (\d\.\d) \| ([^|]+) \| ([^|]+) \|$", texte, re.M):
        versions.append({"num": num, "nom": nom.strip(), "quoi": quoi.strip()})
    return versions


# La version en cours : celle écrite dans le titre « OÙ ON EN EST (version 0.1 ...) ».
def version_en_cours() -> str:
    m = re.search(r"OÙ ON EN EST \(version (\d\.\d)", lire(RACINE / "docs" / "OBJECTIF_V1.md"))
    return m.group(1) if m else "0.1"


# Le dernier résultat des tests SANS échec : (réussis, total). Un essai partiel ou en échec (pendant qu'on
# travaille) ne remplace pas le dernier bon résultat, gardé dans outils/suivi_site/derniers_tests.json.
def lire_tests() -> tuple:
    garde = SORTIE / "derniers_tests.json"
    m = re.search(r"RÉSULTAT : (\d+) tests, (\d+) réussis, (\d+) échoués", lire(RACINE / "tests" / "resultats.txt"))
    if m and int(m.group(3)) == 0:                        # Série sans échec : c'est le nouveau résultat.
        garde.write_text(json.dumps([int(m.group(2)), int(m.group(1))]), encoding="utf-8")
    if garde.exists():
        return tuple(json.loads(garde.read_text(encoding="utf-8")))
    return (0, 0)


# Les 30 derniers enregistrements git : date, message.
def lire_git() -> list:
    sortie = subprocess.run(["git", "log", "-30", "--date=format:%d/%m %H:%M", "--pretty=%ad\t%s"],
                            cwd=RACINE, capture_output=True, text=True, encoding="utf-8").stdout
    return [dict(zip(("date", "texte"), ligne.split("\t", 1))) for ligne in sortie.splitlines() if "\t" in ligne]


# Le nombre total d'enregistrements et le premier jour du projet.
def compter_git() -> tuple:
    total = subprocess.run(["git", "rev-list", "--count", "HEAD"], cwd=RACINE, capture_output=True, text=True).stdout.strip()
    premier = subprocess.run(["git", "log", "--reverse", "--date=format:%d/%m/%Y", "--pretty=%ad"],
                             cwd=RACINE, capture_output=True, text=True).stdout.split("\n")[0]
    return int(total or 0), premier


# Le temps total (ligne « Temps total : X h YY » de SUIVI_TEMPS.md).
def lire_temps() -> str:
    m = re.search(r"Temps total : ([^*]+)\*\*", lire(RACINE / "docs" / "SUIVI_TEMPS.md"))
    return m.group(1).strip() if m else "?"


# Range une capture dans une famille, d'après son nom (jour_, nuit_, interieur_, sous-dossier).
def famille(chemin: Path) -> str:
    if chemin.name.startswith("plan_"):
        return "Cartes entières"
    if "bac_a_sable" in chemin.name or "village_essai" in chemin.name:
        return "Bacs à sable"
    if chemin.name.startswith("interieur_"):
        return "Intérieurs"
    if chemin.name.startswith("nuit_"):
        return "Cartes de nuit"
    if chemin.name.startswith("jour_"):
        return "Cartes de jour"
    return "Autres"


# Une légende lisible à partir du nom de fichier (« jour_valcreux_porte_12_8 » → « valcreux · porte 12 8 »).
def legende(nom: str) -> str:
    nom = re.sub(r"^(plan_)?(jour|nuit|interieur)_", lambda m: ("de " + m.group(2) + " : ") if m.group(1) else "", nom)
    return nom.replace("_sortie_", " · sortie ").replace("_porte_", " · porte ").replace("_", " ")


# Fabrique les miniatures (JPEG 480 px de large) et renvoie la liste des images par famille.
def fabriquer_miniatures() -> dict:
    IMAGES.mkdir(parents=True, exist_ok=True)
    familles: dict = {}
    for png in sorted((RACINE / "captures").rglob("*.png")):
        if ".reference" in png.parts or ".planches" in png.parts:     # Photos de référence et comparaisons (captures_changees.py) : pas la galerie.
            continue
        if png.parent.name == "villages":                              # Des maquettes (site des choix), pas des images du jeu.
            continue
        if png.parent.name in ("bac_a_sable", "valcreux", "photos") or "_porte_" in png.name or "_sortie_" in png.name:
            continue                                     # Doublons et vérifications techniques (portes, sorties) : pas dans la galerie.
        if re.search(r"_f\d+$", png.stem):
            continue                                     # Images d'un film image par image (ex. tirer_bas_f04) : la planche suffit.
        nom = png.stem if png.parent.name == "captures" else png.parent.name + "_" + png.stem   # Nom unique.
        cible = IMAGES / (nom + ".jpg")
        if not cible.exists() or cible.stat().st_mtime < png.stat().st_mtime:   # Seulement si la capture a changé.
            im = Image.open(png).convert("RGB")
            im.thumbnail((960, 960) if png.name.startswith("plan_") else (480, 480))   # Les cartes entières en plus grand.
            im.save(cible, "JPEG", quality=78)
        familles.setdefault(famille(png), []).append({"src": "images/" + cible.name, "nom": legende(png.stem)})
    gardees = {i["src"].split("/")[-1] for images in familles.values() for i in images}   # Les images de la galerie.
    for vieille in IMAGES.glob("*.jpg"):                 # Une capture disparue : sa miniature ne sert plus, on ne la publie pas.
        if vieille.name not in gardees:
            vieille.unlink()
    return familles


# Transforme un fichier Markdown en HTML ; le texte est d'abord protégé (< > &) pour qu'aucune balise ne passe.
def en_html(texte: str) -> str:
    return markdown.markdown(html.escape(texte, quote=False), extensions=["tables"])


# Une partie d'un fichier Markdown : de la ligne qui commence par « debut » jusqu'au titre suivant de même niveau.
def partie(texte: str, debut: str) -> str:
    lignes, dedans, niveau, garde = texte.splitlines(), False, 0, []
    for ligne in lignes:
        if not dedans and ligne.startswith(debut):                 # Le titre cherché : on commence.
            dedans, niveau = True, len(ligne) - len(ligne.lstrip("#"))
            continue
        if dedans and ligne.startswith("#") and len(ligne) - len(ligne.lstrip("#")) <= niveau:
            break                                                  # Titre suivant de même niveau : on s'arrête.
        if dedans:
            garde.append(ligne)
    return "\n".join(garde)


# Les éléments d'une liste Markdown : chaque ligne « - » ou « 1. » collée à gauche, avec ses sous-lignes.
# Avec numeros=True : des paires (numéro écrit devant, ou "" pour « - » ; texte).
def elements(texte: str, numeros: bool = False) -> list:
    liste = []
    for ligne in texte.splitlines():
        m = re.match(r"^(?:- |(\d+)\. )", ligne)                    # Nouvel élément (avec son numéro s'il en a un).
        if m:
            liste.append([m.group(1) or "", ligne[m.end():]])      # Le numéro et le texte sans « - » ni « 1. ».
        elif liste and ligne.startswith((" ", "\t")) and ligne.strip():
            liste[-1][1] += "\n" + ligne                            # Sous-ligne de l'élément.
    return [tuple(el) for el in liste] if numeros else [el[1] for el in liste]   # Paires, ou textes seuls (comme avant).


# Une clé courte et stable pour un élément (sert à ranger ses commentaires dans la base).
def cle(prefixe: str, texte: str) -> str:
    propre = re.sub(r"[^a-z0-9]+", "-", texte.lower().replace("é", "e").replace("è", "e").replace("à", "a"))
    return prefixe + "-" + propre.strip("-")[:40]


# Les marques posées par les boutons de décision du site (outils/appliquer_projet.py), au début d'une étape ou d'une idée :
# « ⏸️ **En pause** (10/12) : », « ⏸️ **Plus tard** (10/12) : », « ❌ **Non** (10/12) : », « 🎨 **Maquettes demandées** (10/12) : ».
MARQUES = {"pause": "⏸️ **En pause**", "plustard": "⏸️ **Plus tard**", "non": "❌ **Non**", "maquettes": "🎨 **Maquettes demandées**"}
RE_MARQUE = re.compile(r"^(?:" + "|".join(re.escape(m) for m in MARQUES.values()) + r") \(\d\d/\d\d\) : ")   # Une marque et sa date.


# Les étiquettes entre crochets, à la fin d'une étape (15/12, route du jeu) : son type, sa version, l'accord d'Issouf,
# la date où elle a été ajoutée, et « à tester » / « testée » pour une étape finie. Elles ne s'affichent jamais telles quelles.
SORTES_ETIQUETTE = {"type": r"Jeu|Sites|Orga", "version": r"v(\d+\.\d+)", "accord": r"accord (\d\d/\d\d)",
                    "ajoutee": r"ajoutée (\d\d/\d\d)", "test": r"à tester|testée \d\d/\d\d", "refus": r"pas maintenant \d\d/\d\d"}
_UNE_ETIQUETTE = r"\[(?:" + "|".join(m.replace("(", "(?:") for m in SORTES_ETIQUETTE.values()) + r")\]"   # N'importe laquelle.
RE_ETIQUETTE = re.compile(r"(?<=\*\*)" + _UNE_ETIQUETTE + r"[ \t]*|[ \t]*" + _UNE_ETIQUETTE)   # Avec ses espaces (au début d'un titre en gras, ceux d'APRÈS : « ** Titre** » ne serait plus du gras).


# Ce que dit une étiquette (« version » → « 0.2 »), ou "" si l'élément ne l'a pas.
def etiquette(el: str, sorte: str) -> str:
    m = re.search(r"\[(?:" + SORTES_ETIQUETTE[sorte] + r")\]", el)
    return "" if not m else next((g for g in m.groups() if g), m.group(0)[1:-1])   # Sa partie utile, sinon son texte entier.


# Vrai si une date « 15/12 » est aujourd'hui ou dans les « jours » derniers jours (l'année n'est pas écrite).
def date_recente(date: str, jours: int) -> bool:
    if not date:
        return False
    passe = [(datetime.date.today() - datetime.timedelta(days=n)).strftime("%d/%m") for n in range(jours + 1)]
    return date in passe


# Le texte d'un élément sans ses marques de décision, ses étiquettes ni ses signes d'état : sa clé ne change pas quand on le décide.
def texte_pour_cle(el: str) -> str:
    return re.sub(r"[*✅🔨⬜💬]", "", RE_ETIQUETTE.sub("", RE_MARQUE.sub("", el.lstrip())))


# L'état d'un élément d'après son début : fait, en cours, en pause / plus tard, refusé, maquettes, ou à faire.
def etat_de(el: str) -> str:
    m = RE_MARQUE.match(el.lstrip())                               # Une décision prise sur le site ?
    if m:
        return next(n for n, marque in MARQUES.items() if m.group(0).startswith(marque))
    return "fait" if el.lstrip().startswith("✅") else "encours" if el.lstrip().startswith("🔨") else "afaire"


# Le type d'une étape ou d'une idée (11/12, demande d'Issouf) : « sites », « orga » (équipe, testeurs, outils) ou « jeu ».
# Claude peut le forcer en écrivant [Jeu], [Sites] ou [Orga] dans le texte.
def type_de(el: str) -> str:
    force = re.search(r"\[(Jeu|Sites|Orga)\]", el)                 # Type écrit à la main ?
    if force:
        return force.group(1).lower()
    bas = el.lower()                                               # Sinon, d'après les mots.
    if re.search(r"\bsites?\b|page web|planche", bas):
        return "sites"
    if re.search(r"testeur|équipe d'odyssey|gemini|outil|github|rapport", bas):
        return "orga"
    return "jeu"


# Étapes et idées de OBJECTIF_V1.md, prêtes pour la page (clé, numéro, état, titre court, texte en HTML).
def lire_route() -> dict:
    texte = lire(RACINE / "docs" / "OBJECTIF_V1.md")
    def ranger(prefixe, liste):
        sortie = []
        for rang, (num, el) in enumerate(liste, 1):
            prio = re.search(r"\*\*Priorit[eé]\s+(haute|moyenne|basse)\*\*", el, re.I)   # Lit la priorité si présente.
            texte_html = RE_ETIQUETTE.sub("", el)                  # Sans les étiquettes, pour l'affichage.
            sortie.append({"cle": cle(prefixe, texte_pour_cle(el)), "etat": etat_de(el), "html": en_html(texte_html),
                           "numero": rang,                             # La place dans la liste : toujours 1, 2, 3… (14/12).
                           "type": type_de(el),                        # Jeu, sites ou organisation (11/12).
                           "version": etiquette(el, "version") or version_en_cours(),   # Sa version sur la route (15/12) ; sans étiquette : celle en cours.
                           "accord": bool(etiquette(el, "accord")),     # Issouf a donné son accord d'avance.
                           "nouveau": date_recente(etiquette(el, "ajoutee"), JOURS_NOUVEAU),   # Ajoutée ces derniers jours.
                           "tester": etiquette(el, "test") == "à tester",   # Étape finie qu'Issouf n'a pas encore testée.
                           "priorite": prio.group(1).lower() if prio else ""})   # Haute, moyenne, basse ou vide.
        return sortie
    # Tes notes importantes « #* » (10/12 : en tête de la feuille de route) : les lignes qui en ont, sans réponse « ✅ » de Claude.
    importants = []
    for nom in ("FEUILLE_DE_ROUTE.md", "docs/OBJECTIF_V1.md"):
        for ligne in lire(RACINE / nom).splitlines():
            if "#*" in ligne and "`#*`" not in ligne and "✅" not in ligne.split("#*", 1)[1]:   # Pas l'explication de « #* », pas déjà traitée.
                importants.append(en_html(ligne.split("#*", 1)[1].strip(" :-") or ligne))
    return {"etapes": ranger("etape", elements(partie(texte, "## ⏭️ PROCHAINES ÉTAPES"), numeros=True)),
            "terminees": ranger("etape", elements(partie(texte, "## ✅ ÉTAPES TERMINÉES"), numeros=True)),   # Finies (14/12).
            "idees": ranger("idee", elements(partie(texte, "## 💡 IDÉES"), numeros=True)),
            "prevu": lire_prevu(),
            "importants": importants}


# Ce que le plan prévoit encore pour chaque version, sans être déjà une étape (OBJECTIF_V1.md, « ### Reste à prévoir ») :
# une ligne « - 0.2 · Ouverture animée » ; « [pas maintenant 15/12] » à la fin = Issouf l'a laissée de côté.
def lire_prevu() -> list:
    texte = partie(lire(RACINE / "docs" / "OBJECTIF_V1.md"), "### Reste à prévoir")
    return [{"version": v, "texte": t.strip()} for v, t in re.findall(r"^- (\d+\.\d+) · (.+)$", texte, re.M) if not etiquette(t, "refus")]


# Les images de la carte (une par version, et le héros) : copiées dans le site. Renvoie {numéro de version: image}.
def images_route() -> dict:
    images = {}
    for png in sorted((RACINE / "outils" / "odyssey_donnees" / "route").glob("*.png")):
        (IMAGES / ("route_" + png.name)).write_bytes(png.read_bytes())
        images[png.stem.replace("version_", "")] = "images/route_" + png.name
    return images


# ------------------------------------------------------------------ Objectifs de la version en cours (10/12)
# CONVENTION tenue par Claude dans docs/OBJECTIF_V1.md, partie « 🔨 5. OÙ ON EN EST » :
#   ### Objectifs de la version 0.1
#   - ✅ Valcreux complet (3 zones)        (✅ fait · 🟡 presque fait · 🔨 en cours · ⬜ à faire)
# Sans cette partie : les objectifs viennent de la ligne de la version (tableau des étapes), avec l'état « ❔ pas encore noté ».
ETATS_OBJECTIF = ("✅", "🟡", "🔨", "⬜")                    # Les 4 états possibles, en tête de ligne.


# Coupe « a, b (c, d), e » en ["a", "b (c, d)", "e"] : les virgules entre parenthèses ne coupent pas.
def couper_virgules(texte: str) -> list:
    morceaux, profondeur, courant = [], 0, ""                # Les morceaux, le niveau de parenthèses, le morceau en cours.
    for lettre in texte.rstrip(". "):                        # (Sans le point final.)
        profondeur += {"(": 1, ")": -1}.get(lettre, 0)       # On entre ou on sort d'une parenthèse.
        if lettre == "," and profondeur == 0:                # Une virgule « libre » : fin d'un morceau.
            morceaux.append(courant.strip()); courant = ""
        else:
            courant += lettre                                # Sinon, la lettre va dans le morceau en cours.
    return [m for m in morceaux + [courant.strip()] if m]    # Le dernier morceau aussi, sans les vides.


# Les objectifs de la version en cours, leur état, et la recommandation de Claude (passer à la suivante ?).
def lire_objectifs() -> dict:
    texte = lire(RACINE / "docs" / "OBJECTIF_V1.md")
    num, versions = version_en_cours(), lire_versions()
    rang = next((i for i, v in enumerate(versions) if v["num"] == num), -1)   # La place de la version en cours.
    suivante = versions[rang + 1]["num"] if 0 <= rang < len(versions) - 1 else ""   # La version d'après (tableau des étapes).
    liste = []
    for ligne in partie(texte, "### Objectifs de la version " + num).splitlines():   # La partie tenue par Claude (convention).
        m = re.match(r"^- (✅|🟡|🔨|⬜)\s*(.+)", ligne)          # « - ✅ texte ».
        if m:
            liste.append({"etat": m.group(1), "texte": m.group(2).replace("**", "").strip()})
    note = bool(liste)                                         # Vrai si Claude a noté les états.
    if not note and rang >= 0:                                 # Pas encore de partie : la ligne du tableau, sans état.
        liste = [{"etat": "❔", "texte": o} for o in couper_virgules(versions[rang]["quoi"])]
    pret = note and all(o["etat"] == "✅" for o in liste)   # Tout coché par Issouf (✅ = lui seul, 10/12) : on peut passer.
    return {"version": num, "nom": versions[rang]["nom"] if rang >= 0 else "", "liste": liste,
            "note": note, "suivante": suivante, "recommande": pret and bool(suivante)}


# ------------------------------------------------------------------ « Ce qui t'attend » (10/12)
# Le journal de TABLEAU_EQUIPE.md : [{"n", "quoi", "etat"}], colonnes trouvées par leur nom (l'ordre peut changer).
def lire_journal() -> list:
    lignes = partie(lire(RACINE / "TABLEAU_EQUIPE.md"), "## 📜 JOURNAL").splitlines()
    tete, points = None, []
    for ligne in lignes:
        if not ligne.startswith("|") or set(ligne) <= set("|-: "):
            continue                                           # Pas une ligne de tableau, ou la ligne de séparation.
        cases = [c.strip() for c in ligne.strip().strip("|").split("|")]
        if tete is None:                                       # La 1re ligne : les noms des colonnes.
            tete = cases
            continue
        ligne_d = dict(zip(tete, cases))                       # Nom de colonne → case.
        points.append({"n": ligne_d.get("N°", ""), "quoi": ligne_d.get("Ce qui a été signalé", ""), "etat": ligne_d.get("État", "")})
    return points


# Les pages du site des choix qui attendent encore un choix : lues dans la page fabriquée (nav, liens marqués « ● »).
def maquettes_en_attente() -> list:
    page = lire(RACINE / "outils" / "choix_site" / "index.html")
    nav = re.search(r'<nav id="pages".*?</nav>', page, re.S)  # Les onglets du site des choix.
    liens = re.findall(r'<a href="#([\w-]+)">([^<]*?)\s*●</a>', nav.group(0) if nav else "")   # « Nom ● » = choix en attente.
    return [{"id": i, "nom": html.unescape(n)} for i, n in liens]


# Les questions pour Issouf (FEUILLE_DE_ROUTE.md, partie 2) : un élément « - » sans réponse (pas de « → ») ni « ✅ ».
def questions_ouvertes() -> list:
    texte = partie(lire(RACINE / "FEUILLE_DE_ROUTE.md"), "## ❓ 2.")
    return [re.sub(r"[*`]", "", q.split("\n")[0])[:160] for q in elements(texte)
            if "→" not in q and not q.lstrip().startswith("✅")]


# Les nouvelles des autres sites (11/12) : Claude les écrit à chaque séance dans outils/odyssey_donnees/notifications.json
# (une liste de {"site": "choix" | "equipe" | "odyssey", "urgence": 1 à 9, "nombre", "texte", "lien", "details"}),
# car une page ne peut pas lire la base d'un autre site.
def notifications() -> list:
    fichier = RACINE / "outils" / "odyssey_donnees" / "notifications.json"
    return json.loads(lire(fichier) or "[]")


# La liste « Ce qui t'attend » : [{"site", "urgence", "nombre", "texte", "lien", "details": [...]}], la plus urgente en haut.
# Urgence (11/12) : 1 = bloque la version, 2 = bloque le développement (maquettes), 3 = décisions, 4 = vérifications, 5 = le reste.
def ce_qui_attend(objectifs: dict) -> list:
    journal = lire_journal()
    a_decider = [p for p in journal if "✋" in p["etat"]]          # Bugs et idées en attente de décision.
    a_fermer = [p for p in journal if p["etat"].startswith("🔍")]  # Corrigés, à vérifier (Issouf peut les fermer).
    maquettes, questions = maquettes_en_attente(), questions_ouvertes()
    sortie = []
    if a_decider:
        sortie.append({"site": "equipe", "urgence": 3, "nombre": len(a_decider), "texte": "bug(s) ou idée(s) ✋ à décider", "lien": LIEN_EQUIPE + "#journal",
                       "details": [f"{p['n']} : {p['quoi']}" for p in a_decider]})
    if a_fermer:
        sortie.append({"site": "equipe", "urgence": 4, "nombre": len(a_fermer), "texte": "bug(s) 🔍 corrigé(s), à fermer", "lien": LIEN_EQUIPE + "#journal",
                       "details": [f"{p['n']} : {p['quoi']}" for p in a_fermer]})
    if maquettes:
        sortie.append({"site": "choix", "urgence": 2, "nombre": len(maquettes), "texte": "page(s) de maquettes à choisir", "lien": LIEN_CHOIX,
                       "details": [m["nom"] for m in maquettes]})
    if questions:
        sortie.append({"site": "odyssey", "urgence": 5, "nombre": len(questions), "texte": "question(s) de Claude (FEUILLE_DE_ROUTE.md, partie 2)", "lien": "",
                       "details": questions})
    a_valider = [o for o in objectifs.get("liste", []) if o.get("etat") == "🟡"]   # Faits selon Claude, à cocher par Issouf.
    if a_valider:
        sortie.append({"site": "odyssey", "urgence": 1, "nombre": len(a_valider), "texte": "objectif(s) de la version fait(s) selon Claude, à valider par toi", "lien": "#objectifs",
                       "details": [o.get("texte", "") for o in a_valider]})
    if objectifs["recommande"]:
        sortie.append({"site": "odyssey", "urgence": 1, "nombre": 1, "texte": f"Claude recommande de passer à la version {objectifs['suivante']}", "lien": "#objectifs",
                       "details": ["Dis-le à Claude dans le chat : c'est lui qui passe à la version suivante."]})
    sortie += notifications()                                      # Les nouvelles des autres sites.
    return sorted(sortie, key=lambda a: a.get("urgence", 5))      # La plus urgente en haut (tri stable).


# Une liste Markdown en lignes repliables (11/12, onglets Décisions et Archives) : [{"titre", "groupe", "html"}].
# Titre = le gras du début (« **10/12 — sites** »), sinon les 90 premières lettres ; groupe = le dernier titre ### ou ## vu.
def lignes_repliables(texte: str) -> list:
    sortie, groupe, courant = [], "", None
    for ligne in texte.splitlines():
        if ligne.startswith("#"):                                  # Un titre : nouveau groupe.
            groupe = ligne.lstrip("# ").strip()
            courant = None
        elif ligne.startswith("- "):                               # Un nouvel élément.
            gras = re.match(r"- \*\*(.+?)\*\*", ligne)
            titre = gras.group(1) if gras else re.sub(r"[*`]", "", ligne[2:])[:90]
            courant = {"titre": titre, "groupe": groupe, "md": ligne[2:]}
            sortie.append(courant)
        elif courant and ligne.strip():                             # Sa suite (sous-lignes).
            courant["md"] += "\n" + ligne
    return [{"titre": e["titre"], "groupe": e["groupe"], "html": en_html(e["md"])} for e in sortie]


# Les bacs à sable (docs/BACS_A_SABLE.md, 11/12) : [{"nom", "acces", "etat", "quoi", "cle"}].
def lire_bacs() -> list:
    bacs = []
    for ligne in lire(RACINE / "docs" / "BACS_A_SABLE.md").splitlines():
        cases = [c.strip() for c in ligne.strip().strip("|").split("|")]
        if len(cases) == 4 and ligne.startswith("|") and cases[0] not in ("Bac à sable", "---"):
            bacs.append({"nom": cases[0], "acces": cases[1].replace("`", ""), "etat": cases[2], "quoi": cases[3], "cle": cle("bac", cases[0])})
    return bacs


# Les prénoms des testeurs (rapports/<prénom>.md), sans Issouf ni le compte caché « testeur ».
def prenoms_testeurs() -> list:
    return [f.stem.capitalize() for f in sorted((RACINE / "rapports").glob("*.md")) if f.stem not in ("issouf", "testeur")]


# Le détail de la version en cours (« En ce moment ») et les règles pour passer à la suivante.
def lire_details_versions() -> dict:
    texte = lire(RACINE / "docs" / "OBJECTIF_V1.md")
    regles = re.search(r"\*\*Pour passer à la version suivante, il faut :\*\*\n((?:\d\..*\n)+)", texte)
    return {"en_ce_moment": en_html(partie(texte, "### En ce moment")),
            "regles": en_html(regles.group(1)) if regles else ""}


# Les personnages de la bible : les tableaux à 3 colonnes (nom en gras, rôle, description), rangés par partie.
def lire_personnages() -> list:
    groupes, titre = [], ""
    for ligne in lire(RACINE / "bible" / "02_personnages.md").splitlines():
        if ligne.startswith("## "):                                 # Nouvelle partie de la bible.
            titre = re.sub(r"^## \d+\.\s*", "", ligne).strip()
        cases = [c.strip() for c in ligne.strip().strip("|").split("|")] if ligne.startswith("| **") else []
        if len(cases) == 3:                                         # Une ligne de personnage.
            if not groupes or groupes[-1]["titre"] != titre:
                groupes.append({"titre": titre, "persos": []})
            nom = cases[0].replace("**", "")
            groupes[-1]["persos"].append({"cle": cle("perso", nom), "nom": nom, "role": en_html(cases[1]), "texte": en_html(cases[2])})
    return groupes


# Lit une constante numérique (« const NOM := valeur » ou « a / b ») dans un fichier .gd.
def _lire_const_gd(texte: str, nom_const: str, fichier: str):
    motif = rf"^\s*const\s+{re.escape(nom_const)}\s*:=\s*([^\r\n#]+)"                  # Motif sur une déclaration const GDScript.
    m = re.search(motif, texte, re.MULTILINE)                                          # Cherche la constante dans le fichier.
    if not m:                                                                          # Erreur claire si la constante manque.
        raise ValueError(f"Constante {nom_const} introuvable dans {fichier}")          # Signale le fichier et le nom attendu.
    brut = m.group(1).strip()                                                          # Nettoie les espaces autour de la valeur.
    if "/" in brut:                                                                    # Gère une division simple comme « 10.0 / 3.0 ».
        gauche, droite = brut.split("/", 1)                                            # Sépare numérateur et dénominateur.
        return round(float(gauche.strip()) / float(droite.strip()), 4)                 # Calcule la division avec 4 décimales.
    return float(brut) if "." in brut else int(brut)                                   # Retourne un entier ou un flottant selon l'écriture.


# Lit les dictionnaires FORT_CONTRE et FAIBLE_CONTRE de elements.gd pour bâtir le tableau 7x7.
def _lire_tableau_elements_gd(texte: str, fichier: str) -> dict:
    noms_const = {}                                                                    # Associe le nom de constante (FEU) au libellé ("Feu").
    for m in re.finditer(r'^\s*const\s+([A-Z_]+)\s*:=\s*"([^"]+)"', texte, re.MULTILINE):  # Lit les constantes de noms d'éléments.
        noms_const[m.group(1)] = m.group(2)                                            # Enregistre la correspondance constante → nom.
    ordre = ["Feu", "Eau", "Plante", "Terre", "Foudre", "Lumière", "Ombre"]            # Les 7 éléments du tableau.
    fort_val = _lire_const_gd(texte, "FORT", fichier)                                  # Lit le multiplicateur fort.
    faible_val = _lire_const_gd(texte, "FAIBLE", fichier)                              # Lit le multiplicateur faible.

    def lire_dict(nom_dict: str) -> dict:                                              # Extrait un dictionnaire {attaquant: [cibles]} du .gd.
        m_dict = re.search(rf"const\s+{re.escape(nom_dict)}\s*:=\s*\{{(.*?)\}}", texte, re.DOTALL)  # Repère le bloc entre accolades.
        if not m_dict:                                                                 # Erreur claire si le dictionnaire est absent.
            raise ValueError(f"Constante {nom_dict} introuvable dans {fichier}")       # Signale le nom et le fichier.
        res = {}                                                                       # Dictionnaire résultat {nom_elem: [noms_cibles]}.
        for ligne in m_dict.group(1).splitlines():                                     # Parcourt chaque ligne du bloc.
            ligne_propre = ligne.split("#", 1)[0].strip()                              # Retire le commentaire éventuel.
            m_entree = re.match(r"([A-Z_]+)\s*:\s*\[([^\]]*)\]", ligne_propre)         # Lit « CLE: [A, B] ».
            if m_entree:                                                               # Si la ligne décrit un élément.
                att = noms_const.get(m_entree.group(1), m_entree.group(1))             # Traduit la constante d'attaque en nom.
                cibles = [noms_const.get(c.strip(), c.strip()) for c in m_entree.group(2).split(",") if c.strip()]  # Traduit les cibles.
                res[att] = cibles                                                      # Stocke la liste des cibles.
        return res                                                                     # Retourne le dictionnaire extrait.

    forts = lire_dict("FORT_CONTRE")                                                   # Lit les avantages ×2.
    faibles = lire_dict("FAIBLE_CONTRE")                                               # Lit les faiblesses ×0,5.
    tableau = {}                                                                       # Construit le tableau complet attaquant × cible.
    for att in ordre:                                                                  # Parcourt chaque attaquant.
        tableau[att] = {}                                                              # Initialise sa ligne.
        for cib in ordre:                                                              # Parcourt chaque cible.
            if cib in forts.get(att, []):                                              # Cas fort contre la cible.
                tableau[att][cib] = fort_val                                           # Inscrit le multiplicateur fort.
            elif cib in faibles.get(att, []):                                          # Cas faible contre la cible.
                tableau[att][cib] = faible_val                                         # Inscrit le multiplicateur faible.
            else:                                                                      # Cas neutre.
                tableau[att][cib] = 1                                                  # Inscrit ×1.
    return tableau                                                                     # Retourne la matrice 7x7.


# Prépare les données de l'Atelier et copie ses images depuis choix_atelier_1612 (16/12).
def lire_atelier() -> dict:
    import suggestions_images                                                            # Pour fabriquer les images des suggestions de Claude.
    choix_atelier_1612.images()                                                        # Fabrique les images dans choix_site.
    dossier_images = IMAGES / "atelier"                                                # Dossier des images de l'Atelier dans le site.
    dossier_images.mkdir(parents=True, exist_ok=True)                                  # Crée le dossier s'il n'existe pas encore.
    for png in choix_atelier_1612.SORTIE.glob("*.png"):                                # Parcourt chaque image fabriquée.
        (dossier_images / png.name).write_bytes(png.read_bytes())                      # Copie l'image dans outils/suivi_site/images/atelier/.
    dossier_suggestions = dossier_images / "suggestions"                               # Dossier des images proposées par Claude.
    suggestions_images.images(dossier_suggestions)                                     # Fabrique les images de suggestions dans le site.
    donnees_atelier = json.loads(lire(RACINE / "outils" / "odyssey_donnees" / "atelier.json") or "{}")   # Lit les données JSON de l'Atelier.
    for p in donnees_atelier.get("personnages", []):                                   # Parcourt chaque personnage de l'Atelier.
        p["img"] = f"images/atelier/{p['cle']}.png" if (dossier_images / f"{p['cle']}.png").exists() else None   # Chemin relatif si le dessin existe.
    suggestions = json.loads(lire(RACINE / "outils" / "odyssey_donnees" / "suggestions.json") or "[]")   # Lit la liste des suggestions de Claude.
    for s in suggestions:                                                              # Parcourt chaque suggestion.
        nom_img = s.get("image") or ""                                                 # Récupère le nom du fichier image proposé.
        s["img"] = f"images/atelier/suggestions/{nom_img}" if nom_img and (dossier_suggestions / nom_img).exists() else None   # Chemin relatif de l'image.
    donnees_atelier["suggestions"] = suggestions                                       # Ajoute les suggestions aux données de l'Atelier.
    regles = json.loads(lire(RACINE / "outils" / "odyssey_donnees" / "regles.json") or "{}")   # Lit les règles du jeu.
    textes_gd = {}                                                                     # Cache des fichiers .gd déjà lus.
    for sujet in regles.get("sujets", []):                                             # Parcourt chaque sujet de règles.
        for regle in sujet.get("regles", []):                                          # Parcourt chaque règle du sujet.
            src = regle.get("source")                                                  # Récupère la source éventuelle dans le code du jeu.
            if not src:                                                                # Ignore les règles sans source .gd.
                continue                                                               # Passe à la règle suivante.
            fichier = src.get("fichier", "")                                           # Chemin relatif du fichier .gd.
            const_nom = src.get("const", "")                                           # Nom de la constante à relire.
            if fichier not in textes_gd:                                               # Lit le fichier .gd une seule fois.
                chemin_gd = RACINE / fichier                                           # Chemin absolu du fichier .gd.
                if not chemin_gd.exists():                                             # Erreur claire si le fichier n'existe pas.
                    raise FileNotFoundError(f"Fichier source introuvable : {fichier}") # Signale le fichier manquant.
                textes_gd[fichier] = lire(chemin_gd)                                   # Stocke le contenu en cache.
            if regle.get("type") == "tableau" or "FORT_CONTRE" in const_nom:           # Cas particulier du tableau des éléments.
                regle["valeur"] = _lire_tableau_elements_gd(textes_gd[fichier], fichier)   # Relit FORT_CONTRE et FAIBLE_CONTRE.
            else:                                                                      # Cas d'une constante simple.
                regle["valeur"] = _lire_const_gd(textes_gd[fichier], const_nom, fichier)   # Relit la vraie valeur dans le .gd.
    donnees_atelier["regles"] = regles                                                 # Ajoute les règles aux données de l'Atelier.
    return donnees_atelier


# Lit qui_fait_quoi.json et ajoute à chaque tâche son vrai coût moyen lu dans gemini_couts.csv.
def lire_quifait() -> dict:
    donnees_qf = json.loads(lire(RACINE / "outils" / "odyssey_donnees" / "qui_fait_quoi.json") or "{}")   # Lit le tableau Qui fait quoi.
    csv_brut = lire(RACINE / "outils" / "gemini_couts.csv")                            # Lit le journal des coûts Gemini (vide si absent).
    par_sorte: dict = {}                                                               # Regroupe les mesures par identifiant de tâche.
    for ligne in csv_brut.splitlines():                                                # Parcourt chaque ligne du fichier CSV.
        if not ligne.strip():                                                          # Ignore les lignes vides.
            continue                                                                   # Passe à la ligne suivante.
        cols = ligne.split(";")                                                        # Découpe les colonnes séparées par des points-virgules.
        if len(cols) < 8:                                                              # Ignore les vieilles lignes sans 8e colonne sorte.
            continue                                                                   # Passe à la ligne suivante.
        date_txt = cols[0].strip()                                                     # Lit la date de la mesure.
        total_txt = cols[6].strip()                                                    # Lit le coût total de la séance.
        sorte = cols[7].strip()                                                        # Lit l'identifiant de la tâche (8e colonne).
        if not sorte or sorte == "?" or total_txt == "?":                              # Ignore les valeurs manquantes ou marquées « ? ».
            continue                                                                   # Passe à la ligne suivante.
        try:                                                                           # Tente de convertir le total en entier.
            total = int(total_txt)                                                     # Convertit le nombre de jetons.
        except ValueError:                                                             # Ignore une valeur non numérique.
            continue                                                                   # Passe à la ligne suivante.
        par_sorte.setdefault(sorte, []).append({"date": date_txt, "total": total})     # Enregistre la mesure pour cette tâche.
    for tache in donnees_qf.get("taches", []):                                         # Parcourt les tâches du tableau.
        mesures = par_sorte.get(tache.get("id", ""), [])                               # Récupère les mesures associées à cette tâche.
        tache["nombre"] = len(mesures)                                                 # Nombre total de séances mesurées.
        tache["moyenne"] = round(sum(m["total"] for m in mesures) / len(mesures)) if mesures else 0   # Moyenne des coûts en jetons.
        tache["recents"] = list(reversed(mesures[-3:]))                                # Les 3 dernières mesures (plus récente en premier).
    return donnees_qf                                                                  # Retourne les données prêtes pour la page.


# Lit les noms des onglets du site Équipe depuis outils/equipe_modele.html.
def lire_onglets_equipe() -> list:
    html_equipe = lire(RACINE / "outils" / "equipe_modele.html")   # Lit le modèle HTML du site Équipe.
    nav = re.search(r'<nav class="onglets"[^>]*>(.*?)</nav>', html_equipe, re.S)   # Repère la barre de navigation des onglets.
    if not nav:                                                    # Vérifie que la barre de navigation existe.
        return []                                                  # Retourne une liste vide si elle est absente.
    onglets = []                                                   # Initialise la liste des noms d'onglets.
    for attrs, texte in re.findall(r'<a([^>]*)>(.*?)</a>', nav.group(1), re.S):   # Parcourt chaque lien de la barre.
        if "lien" in attrs:                                        # Ignore le lien de retour vers Odyssey.
            continue                                               # Passe au lien suivant.
        propre = re.sub(r"<[^>]+>", "", texte).strip()             # Retire les balises internes et les espaces inutiles.
        if propre:                                                 # Vérifie que le texte de l'onglet n'est pas vide.
            onglets.append(propre)                                 # Ajoute le nom de l'onglet à la liste.
    return onglets                                                 # Retourne la liste des onglets du site Équipe.


# Lit les titres des pages du site des choix depuis fabriquer_choix.py (sans fabriquer d'images).
def lire_pages_choix() -> list:
    import fabriquer_choix                                           # Importe le générateur du site des choix.
    titres = ["Accueil", "Choix passés"]                           # Ajoute les deux pages fixes du site des choix.
    for page in fabriquer_choix.pages():                           # Parcourt chaque page réelle retournée par pages().
        titre = (page.get("titre") or page.get("nom") or "").strip()   # Prend le titre complet de la page, sinon son nom court.
        if titre and titre not in titres:                          # Évite les titres vides ou en double.
            titres.append(titre)                                   # Ajoute le titre à la liste.
    return titres                                                  # Retourne la liste des titres des pages de Choix.


# Assemble toutes les données et écrit la page.
def fabriquer() -> None:
    SORTIE.mkdir(parents=True, exist_ok=True)
    reussis, total = lire_tests()
    nb_commits, premier_jour = compter_git()
    objectifs = lire_objectifs()                                   # Les objectifs de la version en cours et leur état.
    mode_donnees = json.loads(lire(RACINE / "outils" / "odyssey_donnees" / "mode.json") or "{}")   # Lit le fichier du mode de travail.
    donnees = {
        "fabrique": datetime.datetime.now().strftime("%d/%m/%Y à %H:%M"),
        "version": version_en_cours(),
        "mode": mode_donnees.get("mode") or "eco",                 # Mode de travail actuel (défaut : eco).
        "versions": lire_versions(),
        "tests": [reussis, total],
        "commits": nb_commits,
        "premier": premier_jour,
        "temps": lire_temps(),
        "git": lire_git(),
        "images": fabriquer_miniatures(),
        "reprise": en_html(lire(RACINE / "docs" / "REPRISE.md")),
        "route": lire_route(),
        "carte": images_route(),                                   # Les images de la carte des versions (15/12).
        "details": lire_details_versions(),
        "persos": lire_personnages(),
        "resume": en_html(lire(RACINE / "outils" / "odyssey_donnees" / "resume_histoire.md")),
        "histoire": json.loads(lire(RACINE / "outils" / "odyssey_donnees" / "histoire.json") or "{}"),   # Onglet Histoire : actes, lieux et missions.
        "carte_histoire": json.loads(lire(RACINE / "outils" / "odyssey_donnees" / "carte.json") or "{}"),   # Onglet Histoire -> Carte : lieux et traits du chapitre 1.
        "carte_histoire": json.loads(lire(RACINE / "outils" / "odyssey_donnees" / "carte.json") or "{}"),   # Onglet Carte dans Histoire : lieux et tracés du chapitre 1.
        "atelier": lire_atelier(),                                 # Onglet Histoire : données et images de l'Atelier.
        "quifait": lire_quifait(),                                 # Onglet Qui fait quoi : modèles, tâches et coûts réels.
        "objectifs": objectifs,                                    # Onglet État du jeu : objectifs de la version en cours.
        "attend": ce_qui_attend(objectifs),                        # « Ce qui t'attend » en haut de l'accueil.
        "decisions": lignes_repliables(lire(RACINE / "docs" / "DECISIONS.md")),   # Onglet Décisions (11/12).
        "archives": lignes_repliables(lire(RACINE / "archives" / "ARCHIVES.md")),  # Onglet Archives (11/12).
        "bacs": lire_bacs(),                                       # « ④ Bacs à sable » (11/12).
        "prenoms": prenoms_testeurs(),                             # Pour le bouton « Accorder l'accès à … ».
        "choix": LIEN_CHOIX,
        "equipe": LIEN_EQUIPE,
        "onglets_equipe": lire_onglets_equipe(),                   # Noms réels des onglets du site Équipe.
        "pages_choix": lire_pages_choix(),                         # Titres réels des pages du site Choix.
    }
    modele = lire(Path(__file__).resolve().parent / "suivi_modele.html")          # La mise en page.
    modele = modele.replace("/*ROUTE*/", lire(Path(__file__).resolve().parent / "suivi_route.js"))   # Le script de la route du jeu.
    modele = modele.replace("/*ATELIER_CSS*/", lire(Path(__file__).resolve().parent / "suivi_atelier.css"))   # Les styles de l'Atelier.
    modele = modele.replace("/*ATELIER_JS*/", lire(Path(__file__).resolve().parent / "suivi_atelier.js"))     # Le script de l'Atelier.
    modele = modele.replace("/*ELEMENTS_CSS*/", lire(Path(__file__).resolve().parent / "suivi_elements.css")) # Les styles des éléments.
    modele = modele.replace("/*ELEMENTS_JS*/", lire(Path(__file__).resolve().parent / "suivi_elements.js"))   # Le script des éléments.
    modele = modele.replace("/*QUIFAIT_CSS*/", lire(Path(__file__).resolve().parent / "suivi_quifait.css"))   # Les styles de Qui fait quoi.
    modele = modele.replace("/*QUIFAIT_JS*/", lire(Path(__file__).resolve().parent / "suivi_quifait.js"))     # Le script de Qui fait quoi.
    modele = modele.replace("/*HISTOIRE_CSS*/", lire(Path(__file__).resolve().parent / "suivi_histoire.css")) # Les styles de La route de l'histoire.
    modele = modele.replace("/*HISTOIRE_JS*/", lire(Path(__file__).resolve().parent / "suivi_histoire.js"))   # Le script de La route de l'histoire.
    modele = modele.replace("/*CARTE_CSS*/", lire(Path(__file__).resolve().parent / "suivi_carte.css"))       # Les styles de la Carte d'histoire.
    modele = modele.replace("/*CARTE_JS*/", lire(Path(__file__).resolve().parent / "suivi_carte.js"))         # Le script de la Carte d'histoire.
    modele = modele.replace("/*CARTE_CSS*/", lire(Path(__file__).resolve().parent / "suivi_carte.css"))       # Les styles de l'onglet Carte.
    modele = modele.replace("/*CARTE_JS*/", lire(Path(__file__).resolve().parent / "suivi_carte.js"))         # Le script de l'onglet Carte.
    page = modele.replace("/*DONNEES*/null", json.dumps(donnees, ensure_ascii=False).replace("</", "<\\/"))
    (SORTIE / "index.html").write_text(animer(page), encoding="utf-8")   # (Avec les animations communes.)
    print("Site fabriqué :", SORTIE, "|", sum(len(v) for v in donnees["images"].values()), "images")


if __name__ == "__main__":
    fabriquer()
