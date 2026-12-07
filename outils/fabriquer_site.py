# fabriquer_site.py : prépare le site de suivi d'Odyssey (dossier archives/site/).
# Il lit les fichiers du projet (feuille de route, suivi du temps, tests, captures, tableaux de la bible)
# et écrit tout dans site/donnees.js, que la page site/index.html affiche.
# Il fabrique aussi les petites images (miniatures des captures, visages des personnages).
# Lancer : python outils/fabriquer_site.py   (ou double-clic sur outils/fabriquer_site.bat)
# On peut le relancer autant de fois qu'on veut : il refait seulement ce qui a changé.

import csv          # Pour lire les tableaux .csv de la bible.
import json         # Pour écrire les données au format JavaScript.
import re           # Pour chercher des morceaux de texte (expressions régulières).
import shutil       # Pour copier des fichiers.
import subprocess   # Pour demander l'historique à git.
import datetime     # Pour la date de fabrication.
from pathlib import Path   # Pour manipuler les chemins de fichiers.

from PIL import Image      # Pillow : pour réduire les images.

# ---------------------------------------------------------------------------
#  Les chemins utiles
# ---------------------------------------------------------------------------
RACINE = Path(__file__).resolve().parent.parent          # Le dossier du projet Odyssey.
SITE = RACINE / "archives" / "site"                                   # Le dossier du site.
IMAGES = SITE / "images"                                 # Les images du site.
MINIATURES = IMAGES / "captures"                         # Les miniatures des captures d'écran.
PORTRAITS = IMAGES / "portraits"                         # Les visages des personnages.
CAPTURES = RACINE / "captures"                           # Les captures faites par le jeu.
LARGEUR_MINIATURE = 560                                  # Largeur des miniatures (en pixels).
VERSION_PAR_DEFAUT = "0.1"                               # Version en cours si on ne la trouve pas.

# Personnages de la bible qui existent déjà dans le jeu → dossier de leur sprite LPC.
SPRITES = {
    "heros": "hero1",            # Le héros.
    "aldren": "pnj/aldric",      # Maître Aldren (le sprite s'appelle « aldric »).
}
# Lieux de la bible qui ont une capture d'écran → nom de la capture (sans .png).
IMAGES_LIEUX = {
    "valcreux": "jour_valcreux_porte_34_19",   # Valcreux, devant l'auberge.
}


def lire_texte(chemin):
    """Lit un fichier texte (UTF-8) ; renvoie "" s'il n'existe pas."""
    try:                                                   # On essaie de lire...
        return Path(chemin).read_text(encoding="utf-8-sig")  # ... en enlevant la marque UTF-8 d'Excel.
    except OSError:                                        # Fichier absent ou illisible :
        return ""                                          # on renvoie un texte vide.


# ---------------------------------------------------------------------------
#  1. La feuille de route : versions et étapes
# ---------------------------------------------------------------------------
def lire_feuille_de_route():
    """Renvoie (liste des versions, liste des étapes, version en cours)."""
    texte = lire_texte(RACINE / "FEUILLE_DE_ROUTE.md")     # Tout le fichier.
    lignes = texte.splitlines()                            # Ligne par ligne.

    # --- La version en cours : une ligne 🔨 qui dit « Version 0.x ... en cours ».
    version_actuelle = VERSION_PAR_DEFAUT                  # Valeur de secours.
    for ligne in lignes:                                   # On regarde chaque ligne...
        m = re.search(r"🔨.*?[Vv]ersion (\d+\.\d+).*en cours", ligne)   # ... « 🔨 Version 0.1 ... en cours ».
        if m:                                              # Trouvée :
            version_actuelle = m.group(1)                  # on la garde,
            break                                          # et on s'arrête.

    # --- Le tableau « Les étapes (petites versions) jusqu'à la version 1 ».
    versions = []                                          # La liste des versions.
    dans_tableau = False                                   # Est-on dans le bon tableau ?
    for ligne in lignes:                                   # On parcourt le fichier.
        if "Les étapes (petites versions)" in ligne:       # Le titre du tableau :
            dans_tableau = True                            # on y entre.
            continue                                       # Ligne suivante.
        if dans_tableau:                                   # Dans le tableau :
            if not ligne.startswith("|"):                  # Plus de « | » : le tableau est fini.
                if versions:                               # (seulement s'il a commencé)
                    break                                  # On arrête.
                continue                                   # Sinon on attend le début.
            cases = [c.strip() for c in ligne.strip().strip("|").split("|")]   # Les cases de la ligne.
            if len(cases) < 3 or not re.match(r"\d", cases[0]):   # En-tête ou ligne de tirets :
                continue                                   # on saute.
            versions.append({"numero": cases[0], "nom": cases[1], "description": cases[2]})  # Une version.

    # L'état de chaque version : avant la version en cours = fait, elle-même = en cours, après = à faire.
    def valeur(numero):                                    # « 0.1 » → 0.1 (pour comparer).
        try:
            return float(numero)
        except ValueError:
            return 99.0
    for v in versions:                                     # Pour chaque version :
        if valeur(v["numero"]) < valeur(version_actuelle):
            v["etat"] = "fait"                             # Déjà passée.
        elif v["numero"] == version_actuelle:
            v["etat"] = "encours"                          # Celle qu'on construit.
        else:
            v["etat"] = "afaire"                           # Pas encore commencée.

    # --- Les lignes ✅ / 🔨 / ⬜, rangées par titre de section.
    etats = {"✅": "fait", "🔨": "encours", "⬜": "afaire"}   # Symbole → état.
    etapes = []                                            # La liste des étapes.
    section = ""                                           # Le titre de la section en cours.
    for ligne in lignes:                                   # On parcourt le fichier.
        titre = re.match(r"^#{2,3}\s+(.*?)\s*#*\s*$", ligne)   # Un titre « ## ... » ou « ### ... » ?
        if titre:
            section = titre.group(1)                       # On retient le titre.
            continue
        m = re.match(r"^(\s*)(?:[-*]\s*)?(✅|🔨|⬜)\s*(.*)$", ligne)   # Une ligne qui commence par un symbole ?
        if not m:
            continue                                       # Non : ligne suivante.
        contenu = m.group(3).strip()                       # Le texte après le symbole.
        if not contenu:                                    # Ligne vide (« ⬜ » tout seul) :
            continue                                       # on l'ignore.
        etapes.append({
            "etat": etats[m.group(2)],                     # fait / encours / afaire.
            "texte": contenu,                              # Le texte (avec un peu de **gras** markdown).
            "section": section,                            # La section où elle se trouve.
            "sous": len(m.group(1)) > 0,                   # Ligne décalée = sous-étape.
        })
    return versions, etapes, version_actuelle


# ---------------------------------------------------------------------------
#  2. Le temps passé (SUIVI_TEMPS.md)
# ---------------------------------------------------------------------------
def en_minutes(texte):
    """« 6 h 34 » → 394 ; « 45 min » → 45."""
    h = re.search(r"(\d+)\s*h\s*(\d*)", texte)             # Forme « 6 h 34 ».
    if h:
        return int(h.group(1)) * 60 + int(h.group(2) or 0)
    m = re.search(r"(\d+)\s*min", texte)                   # Forme « 45 min ».
    return int(m.group(1)) if m else 0


def lire_temps():
    """Renvoie le temps total et le temps de chaque jour."""
    texte = lire_texte(RACINE / "docs" / "SUIVI_TEMPS.md")          # Le fichier du suivi.
    total = re.search(r"Temps total\s*:\s*([^*\n(]+)", texte)   # « Temps total : 8 h 50 ».
    jours = []                                             # Un élément par jour.
    for ligne in texte.splitlines():                       # Chaque ligne...
        m = re.match(r"^\|\s*(\d\d/\d\d/\d{4})\s*\|([^|]*)\|([^|]*)\|", ligne)   # ... du tableau.
        if m:
            jours.append({
                "jour": m.group(1),                        # La date.
                "seances": m.group(2).strip(),             # Les heures de travail.
                "texte": m.group(3).strip(),               # « 6 h 34 ».
                "minutes": en_minutes(m.group(3)),         # 394.
            })
    texte_total = total.group(1).strip() if total else ""  # « 8 h 50 ».
    minutes = en_minutes(texte_total) if texte_total else sum(j["minutes"] for j in jours)
    return {"total_texte": texte_total or f"{minutes // 60} h {minutes % 60:02d}",
            "total_minutes": minutes, "jours": jours}


# ---------------------------------------------------------------------------
#  3. Les derniers changements (git) et les tests
# ---------------------------------------------------------------------------
def lire_git():
    """Les 10 derniers enregistrements git : date + message."""
    try:
        sortie = subprocess.run(
            ["git", "log", "-10", "--format=%ad|%s", "--date=format:%d/%m/%Y %H:%M"],
            cwd=RACINE, capture_output=True, text=True, encoding="utf-8", check=True).stdout
    except (OSError, subprocess.CalledProcessError):       # git absent ou pas de dépôt :
        return []                                          # pas d'historique.
    commits = []
    for ligne in sortie.splitlines():                      # Une ligne par enregistrement.
        if "|" in ligne:
            date, message = ligne.split("|", 1)            # Coupe au premier « | ».
            commits.append({"date": date, "message": message})
    return commits


def lire_tests():
    """Le résultat des tests automatiques (tests/resultats.txt), ou None."""
    texte = lire_texte(RACINE / "tests" / "resultats.txt")  # Le dernier résultat.
    m = re.search(r"RÉSULTAT\s*:\s*(\d+)\s*tests?,\s*(\d+)\s*réussis?,\s*(\d+)\s*échoués?", texte)
    if not m:
        return None                                        # Pas encore lancé.
    fichier = RACINE / "tests" / "resultats.txt"
    date = datetime.datetime.fromtimestamp(fichier.stat().st_mtime).strftime("%d/%m/%Y %H:%M")
    rates = []                                             # Les tests ratés, avec l'explication.
    for nom, details in re.findall(r"ÉCHEC\s+(\S+)((?:\n\s+- .*)*)", texte):   # « ÉCHEC nom » + lignes « - ... ».
        rates.append({"nom": nom, "details": [d.strip(" -") for d in details.strip().splitlines()]})
    return {"total": int(m.group(1)), "reussis": int(m.group(2)), "echoues": int(m.group(3)),
            "date": date, "rates": rates}


# ---------------------------------------------------------------------------
#  4. Les captures d'écran : miniatures et légendes en français
# ---------------------------------------------------------------------------
def noms_des_lieux():
    """Lit les noms affichés dans le jeu (nom_de_la_zone, destinations des sorties, maisons)."""
    zones = {}                                             # fichier .gd → nom affiché.
    sorties = {}                                           # « VersChamps » → « Champs et moulin ».
    portes = {}                                            # « valcreux_21_16 » → « Boulangerie... ».
    for gd in (RACINE / "jeu").rglob("*.gd"):              # Tous les scripts du jeu.
        texte = lire_texte(gd)
        z = re.search(r'nom_de_la_zone\s*=\s*"([^"]+)"', texte)   # Nom de la zone.
        if z:
            zones[gd.stem] = z.group(1)
        for nom, dest in re.findall(r'_sortie\("(\w+)".*?"([^"]+)"\)', texte):   # _sortie("VersX", ..., "Nom")
            sorties[nom] = dest
        for nom, dest in re.findall(r'\.name\s*=\s*"(Vers\w+)".*?nom_destination\s*=\s*"([^"]+)"', texte, re.S):
            if dest != "Sortir":                           # (« Sortir » = porte d'un intérieur, pas un lieu)
                sorties.setdefault(nom, dest)              # s.name = "VersX" ... s.nom_destination = "Nom"
        carte = "bac_a_sable" if gd.stem == "bac_a_sable" else gd.stem   # Nom de la carte (= début des captures).
        for x, bas, porte, reste in re.findall(r"_maison\((\d+),\s*(\d+),\s*\d+,\s*(\d+),?(.*)\)", texte):
            n = re.search(r'"nom":\s*"([^"]+)"', reste)    # La maison a-t-elle un nom ?
            cle = f"{carte}_{int(x) + int(porte)}_{bas}"   # La case de la porte.
            portes[cle] = n.group(1) if n else ("Maison ouverte (test)" if reste.strip() == "true" else "")
    return zones, sorties, portes


GROUPES = [   # L'ordre et le titre des groupes de la galerie.
    ("valcreux", "🏡 Valcreux (le village)", "Le village de départ, vu dehors."),
    ("interieurs", "🕯️ Les intérieurs", "Les 6 bâtiments où l'on peut entrer."),
    ("provisoire", "🚧 Zones provisoires", "Champs, lisière et route : pas encore construites, juste des cartes d'attente."),
    ("bac_a_sable", "🧪 Bac à sable (carte de test)", "La carte où chaque nouvelle fonction est essayée avant d'aller dans le jeu."),
]


def legende(situation, carte, sorties, portes):
    """Transforme « porte_21_16 » en « Devant la porte : Boulangerie... »."""
    if situation == "pont":
        return "Sur le pont"
    p = re.match(r"porte_(\d+)_(\d+)", situation)          # Une porte ?
    if p:
        nom = portes.get(f"{carte}_{p.group(1)}_{p.group(2)}", "")
        if nom:
            return f"Devant la porte : {nom}"
        return f"Devant une porte fermée ({p.group(1)}, {p.group(2)})"
    s = re.match(r"sortie_(\w+)", situation)               # Une sortie de la carte ?
    if s:
        nom = s.group(1)
        dest = sorties.get(nom) or nom.replace("Vers", "")   # Nom lisible de la destination.
        return f"Sortie vers : {dest}"
    return situation.replace("_", " ").capitalize()       # Sinon : le nom tel quel.


def lire_captures():
    """Fabrique les miniatures et renvoie la liste des captures avec leur légende."""
    zones, sorties, portes = noms_des_lieux()              # Les vrais noms du jeu.
    MINIATURES.mkdir(parents=True, exist_ok=True)          # Le dossier des miniatures.
    liste = []                                             # Les captures pour la page.
    gardees = set()                                        # Les miniatures encore utiles.
    noms_cartes = {"provisoire_champs": "Champs (provisoire)", "provisoire_lisiere": "Lisière (provisoire)",
                   "provisoire_route": "Vieille Route (provisoire)", "valcreux": "Valcreux",
                   "bac_a_sable": "Bac à sable"}           # Nom lisible de chaque carte.
    for png in sorted(CAPTURES.glob("*.png")):             # Chaque capture, dans l'ordre.
        nom = png.stem                                     # Ex. « jour_valcreux_pont ».
        if nom.startswith("interieur_"):                   # Un intérieur :
            lieu = nom[len("interieur_"):]                 # « maison_aldren ».
            titre = zones.get(lieu, lieu.replace("_", " ").capitalize())   # « Chez Maître Aldren ».
            groupe = "bac_a_sable" if lieu.startswith("bac_a_sable") else "interieurs"
            moment, carte, cle = "", lieu, lieu            # Pas de jour/nuit dedans (lumière fixe).
            texte = f"Intérieur : {titre}"
        else:
            m = re.match(r"(jour|nuit)_(valcreux|bac_a_sable|provisoire_[a-z]+)_(.+)", nom)
            if not m:                                      # Nom inconnu :
                continue                                   # on ignore.
            moment, carte, situation = m.groups()          # « jour », « valcreux », « pont ».
            groupe = "provisoire" if carte.startswith("provisoire") else carte
            texte = legende(situation, carte, sorties, portes)
            if groupe == "provisoire":                     # On précise de quelle zone il s'agit.
                texte = f"{noms_cartes.get(carte, carte)} — {texte}"
            cle = f"{carte}_{situation}"                   # Même clé pour le jour et la nuit.
        mini = MINIATURES / (nom + ".jpg")                 # La miniature correspondante.
        gardees.add(mini.name)
        if not mini.exists() or mini.stat().st_mtime < png.stat().st_mtime:   # À (re)faire ?
            with Image.open(png) as im:                    # On ouvre la capture...
                hauteur = round(im.height * LARGEUR_MINIATURE / im.width)    # ... on garde les proportions,
                petite = im.convert("RGB").resize((LARGEUR_MINIATURE, hauteur), Image.LANCZOS)
                petite.save(mini, "JPEG", quality=80, optimize=True)         # ... et on l'enregistre.
        liste.append({"nom": nom, "miniature": f"images/captures/{mini.name}",
                      "grande": f"../captures/{png.name}", "groupe": groupe,
                      "moment": moment, "cle": cle, "legende": texte})
    for vieille in MINIATURES.glob("*.jpg"):               # Miniatures dont la capture a disparu :
        if vieille.name not in gardees:
            vieille.unlink()                               # on les supprime.
    groupes = [{"id": g, "titre": t, "aide": a} for g, t, a in GROUPES]
    return liste, groupes


# ---------------------------------------------------------------------------
#  5. Les visages des personnages (pour le graphe de l'histoire)
# ---------------------------------------------------------------------------
def fabriquer_portrait(identifiant, dossier):
    """Assemble les calques LPC (corps, tête, cheveux...) et découpe le visage de face."""
    marche = RACINE / "assets" / "graphismes" / "lpc" / "personnages" / dossier / "standard" / "walk"
    calques = sorted(p for p in marche.glob("*.png") if "shadow" not in p.name)   # Calques dans l'ordre (sans l'ombre).
    if not calques:
        return None                                        # Pas de sprite : on laissera l'émoji.
    sortie = PORTRAITS / f"{identifiant}.png"              # Le fichier du visage.
    plus_recent = max(p.stat().st_mtime for p in calques)
    if sortie.exists() and sortie.stat().st_mtime >= plus_recent:   # Déjà à jour :
        return f"images/portraits/{sortie.name}"
    image = Image.new("RGBA", (64, 64), (0, 0, 0, 0))      # Une case vide de 64 × 64.
    for calque in calques:                                 # On empile les calques...
        with Image.open(calque) as c:
            case = c.convert("RGBA").crop((0, 128, 64, 192))   # ... ligne 2 (de face), colonne 0.
            image.alpha_composite(case)
    visage = image.crop((16, 6, 48, 38))                   # Le haut du corps (32 × 32).
    visage = visage.resize((96, 96), Image.NEAREST)        # Agrandi sans flou (pixel art).
    PORTRAITS.mkdir(parents=True, exist_ok=True)
    visage.save(sortie)
    return f"images/portraits/{sortie.name}"


# ---------------------------------------------------------------------------
#  6. Les tableaux de la bible (graphe de l'histoire)
# ---------------------------------------------------------------------------
def lire_csv(nom):
    """Lit un tableau de bible/tableaux (séparateur « ; » comme Excel en français)."""
    chemin = RACINE / "bible" / "tableaux" / nom
    try:
        with open(chemin, encoding="utf-8-sig", newline="") as f:
            return [{k.strip(): (v or "").strip() for k, v in ligne.items() if k}
                    for ligne in csv.DictReader(f, delimiter=";")]
    except OSError:
        return []


# ---------------------------------------------------------------------------
#  Programme principal
# ---------------------------------------------------------------------------
def principal():
    SITE.mkdir(exist_ok=True)                              # Le dossier du site existe.
    versions, etapes, version_actuelle = lire_feuille_de_route()
    captures, groupes = lire_captures()
    images_noeuds = {}                                     # Identifiant du graphe → image.
    for ident, dossier in SPRITES.items():                 # Les personnages déjà dans le jeu.
        chemin = fabriquer_portrait(ident, dossier)
        if chemin:
            images_noeuds[ident] = chemin
    for ident, capture in IMAGES_LIEUX.items():            # Les lieux déjà dans le jeu.
        if (MINIATURES / f"{capture}.jpg").exists():
            images_noeuds[ident] = f"images/captures/{capture}.jpg"

    donnees = {
        "fabrique_le": datetime.datetime.now().strftime("%d/%m/%Y à %H:%M"),
        "version_actuelle": version_actuelle,
        "versions": versions,
        "etapes": etapes,
        "temps": lire_temps(),
        "commits": lire_git(),
        "tests": lire_tests(),
        "captures": captures,
        "groupes": groupes,
        "noeuds": lire_csv("noeuds.csv"),
        "liens": lire_csv("liens.csv"),
        "images_noeuds": images_noeuds,
    }
    texte = ("// Fichier fabriqué par outils/fabriquer_site.py : ne pas modifier à la main (il sera remplacé).\n"
             "const DONNEES = " + json.dumps(donnees, ensure_ascii=False, indent=1) + ";\n")
    (SITE / "donnees.js").write_text(texte, encoding="utf-8")   # On écrit les données.

    vis_source = RACINE / "bible" / "vis-network.min.js"   # La bibliothèque du graphe (déjà dans le projet).
    vis_site = SITE / "vis-network.min.js"
    if vis_source.exists() and (not vis_site.exists() or vis_site.stat().st_size != vis_source.stat().st_size):
        shutil.copyfile(vis_source, vis_site)              # Copiée seulement si besoin.

    print(f"Site fabriqué : {len(captures)} captures, {len(etapes)} étapes, "
          f"{len(donnees['noeuds'])} éléments d'histoire, {len(donnees['commits'])} changements.")
    print(f"Ouvre : {SITE / 'index.html'}")


if __name__ == "__main__":   # Seulement quand on lance ce fichier directement.
    principal()
