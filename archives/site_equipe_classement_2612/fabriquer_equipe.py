# fabriquer_equipe.py : fabrique le site « Équipe d'Odyssey » (lecture seule, pour les testeurs) à partir de TABLEAU_EQUIPE.md.
# Il lit les tableaux de TABLEAU_EQUIPE.md (testeurs, qui teste quoi, rotation, à tester, journal des rapports)
# et écrit TABLEAU_EQUIPE.html (à la racine, envoyé aux testeurs avec le jeu ; ils l'ouvrent d'un double-clic). (la mise en page est dans outils/equipe_modele.html).
# outils/mettre_a_jour_stable.sh le relance à chaque version stable.
# Il écrit aussi outils/equipe_site/index.html : le SITE « Équipe » sur claude.ai (pour Issouf seulement), avec en plus
# l'onglet « Rapports par personne » et des boutons « Commenter » (base du site, collection « notes » : Claude les lit
# à chaque séance). Les testeurs n'ont que TABLEAU_EQUIPE.html, sans les rapports des autres.
# Lancer : python outils/fabriquer_equipe.py
import sys as _sys; _sys.path.insert(0, str(__import__('pathlib').Path(__file__).resolve().parent))   # (Pour trouver animations.py.)
from animations import animer       # Les animations communes aux 3 sites.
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
# Testeurs CACHÉS (10/12) : comptes d'Issouf pour voir ce qu'un testeur voit. Leur fichier de rapport est rempli
# comme celui d'un nouveau testeur, mais ils n'apparaissent ni au tableau, ni au site Équipe, ni au classement.
CACHES = ["Testeur"]
# Le rôle et les droits d'un compte caché (accord d'Issouf, 15/12) : écrits ici et pas dans TABLEAU_EQUIPE.md, que les testeurs lisent.
# Claude applique ces droits en lisant son rapport ; un changement de droits reste toujours validé par Issouf.
DROITS_CACHES = {"Testeur": {"statut": "Chef d'équipe", "droits": ["fermer", "zones+", "acces"]}}
GUIDES = RACINE / "docs" / "zones_de_test.md"         # Markdown → HTML (le texte est d'abord protégé : aucune balise ne passe).
def en_html(md: str) -> str:
    import html, markdown
    return markdown.markdown(html.escape(md, quote=False)) if md else ""


# Les gros changements du cadre « Nouveautés » de l'accueil (11/12) : outils/nouveautes_site.txt, « mise à jour | texte ».
# Chacun reste 10 mises à jour après la sienne, puis disparaît tout seul. La plus récente en haut.
NOUVEAUTES_SITE = RACINE / "outils" / "nouveautes_site.txt"
DUREE_NOUVEAUTE = 10                                               # En mises à jour.
def nouveautes_site() -> list:
    v = dict(l.split("=", 1) for l in (RACINE / "VERSION.txt").read_text(encoding="utf-8").split() if "=" in l)
    maj = int(v.get("maj", 0))                                      # La mise à jour actuelle.
    liste = []
    for l in (NOUVEAUTES_SITE.read_text(encoding="utf-8").splitlines() if NOUVEAUTES_SITE.exists() else []):
        if l.startswith("#") or "|" not in l:                       # Commentaires et lignes vides.
            continue
        n, texte = (x.strip() for x in l.split("|", 1))
        if n.isdigit() and 0 <= maj - int(n) < DUREE_NOUVEAUTE:     # Encore récente (et pas d'avance).
            liste.append({"maj": int(n), "html": en_html(texte).removeprefix("<p>").removesuffix("</p>")})
    return sorted(liste, key=lambda x: -x["maj"])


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


# Écrit dans rapports/<prénom>.md : en HAUT ses tâches en bref (le détail : TABLEAU_EQUIPE.html), en BAS ses anciens rapports (copie des archives).
def mettre_a_jour_rapports(donnees: dict) -> None:
    for qui, zones in donnees["zones"].items():
        fichier = RACINE / "rapports" / (qui.lower() + ".md")
        if not fichier.exists() or qui == "Issouf":               # Issouf n'est pas testeur : ses notes restent telles quelles (10/12, son choix).
            continue
        nouveau = [x["quoi"] for x in donnees["a_tester"] if qui in x["qui"] or "Tous" in x["qui"]]   # Les siens et ceux de « Tous ».
        # Court exprès (demande d'Issouf, 10/12) : trop de texte au-dessus = le testeur écrit tout en bas.
        # Ici : seulement QUOI tester ; le COMMENT (étapes, ce qu'on doit voir) est dans TABLEAU_EQUIPE.html.
        haut = ["## 🎯 Ce que tu dois tester", ""]
        haut += ["**Nouveau dans cette version (" + donnees["version"] + ") :**"] + ["- " + q for q in nouveau] + [""] if nouveau else []
        siens = [r for r in donnees.get("journal", []) if r["par"] == qui]   # Ses tickets, pour la vérification (10/12).
        verif = [r for r in siens if r["etat"].startswith("🔍")]
        bienvenu = [r for r in siens if r["etat"].startswith("✅") and "bienvenu" in r["etat"]]
        if verif:                                                 # Corrigés : à lui de dire si c'est réglé.
            haut += ["**🔍 Corrigé, à vérifier par toi** (écris sous ton point « vérifié, c'est réglé » ou « pas réglé ») :"] + ["- " + r["num"] + " " + r["quoi"] for r in verif] + [""]
        if bienvenu:                                              # Fermés par l'équipe : son avis compte encore.
            haut += ["**✅ Déjà validé par l'équipe, ton avis compte** (essaie si tu veux) :"] + ["- " + r["num"] + " " + r["quoi"] for r in bienvenu] + [""]
        role = DROITS_CACHES.get(qui)                             # Le rôle d'un compte caché : visible seulement dans SON fichier.
        if role:
            haut += [f"🔑 **{role['statut']}** : " + ", ".join(DROITS[d] for d in role["droits"]) + ".", ""]
        act = donnees.get("activite", {}).get(qui)                # Nouveau testeur, ou zones reprises ?
        if act and act.get("pause_forcee"):                       # Mis en pause par l'équipe (10/12).
            haut += ["⏸️ **Tu es en pause** : tes zones sont libres pour l'instant. Tu peux toujours envoyer un rapport.", ""]
        elif act and act.get("libre"):                            # Toutes les zones sont libres (14/12).
            haut += ["🗺️ **Toutes les zones sont libres** : teste ce que tu veux, dans l'ordre que tu veux. La liste, avec « comment tester », est dans le site `EQUIPE`.", ""]
        elif act and act.get("nouveau"):
            haut += ["👋 **Bienvenue !** Tes zones arrivent après ton premier rapport. En attendant, teste ce que tu veux parmi les **zones libres** (liste dans le site `EQUIPE`).", ""]
        elif act and act["retirees"] and act["jours"] >= 7:
            haut += [f"⏸️ **Pas de rapport depuis {act['jours']} jours** : " + ("tu es **en pause**" if act["pause"] else "des zones t'ont été reprises")
                     + " (" + " ; ".join(r["quoi"] + " → " + r["vers"] for r in act["retirees"]) + "). Envoie un rapport : elles reviennent à la prochaine version.", ""]
        if zones:                                                 # Ses zones : une ligne chacune.
            haut += ["**Tes zones :**"] + ["- " + z["quoi"] + (" (" + z["aller"] + ")" if z["aller"] else "") + (" *(" + z["raison"] + ")*" if z.get("raison") else "") for z in zones]
            haut += ["", "Comment tester chaque zone (quoi faire, ce que tu dois voir) : ouvre le site `EQUIPE`.", ""]
        haut += ["## ✍️ Écris ton rapport JUSTE EN DESSOUS",
                 "Le plus simple : site `EQUIPE`, onglet « Mes rapports » (Chrome ou Edge). Ou ici : un point par bug ou idée (où, ce que tu as fait, ce que tu vois, ce que tu attendais) ; images dans `rapports_medias/" + qui.lower() + "/`. Puis lance `Envoyer_rapport`. Les réponses arrivent sous tes points (lignes →)."]
        archive = RACINE / "archives" / "rapports" / (qui.lower() + ".md")
        anciens = archive.read_text(encoding="utf-8").partition("\n")[2].strip() if archive.exists() else ""
        if anciens and not anciens.startswith(("-", "#", ">", "→")):  # 1er paragraphe = l'explication pour l'équipe : on l'enlève.
            anciens = anciens.split("\n\n", 1)[1].strip() if "\n\n" in anciens else ""
        lignes = anciens.splitlines()                             # Au plus 40 lignes ici (10/12) : la suite reste aux archives.
        if len(lignes) > 40:
            anciens = "\n".join(lignes[:40]) + "\n\n(Les plus anciens : `archives/rapports/" + qui.lower() + ".md`.)"
        bas = "## 📁 Tes anciens rapports (déjà traités)\n\n" + (anciens or "(Aucun pour l'instant.)")
        md = fichier.read_text(encoding="utf-8")
        # Compteur des réponses de l'équipe (11/12) : l'écran « Nouveautés » des testeurs dit « ton rapport a été lu »
        # seulement s'il AUGMENTE (avant : n'importe quel changement de ce bloc le disait, même sans réponse).
        milieu = md.split(HAUT_FIN, 1)[-1].split(BAS, 1)[0]       # Ses points (sans ce bloc ni les anciens rapports).
        ecrites = archive.read_text(encoding="utf-8") if archive.exists() else ""   # Ses points archivés gardent leurs réponses.
        nb = sum(1 for l in (milieu + "\n" + ecrites).splitlines() if l.lstrip().startswith("→"))   # Lignes « → ».
        haut = [f"<!-- reponses:{nb} (compteur de l'équipe, ne pas modifier) -->"] + haut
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
        md = re.sub(r"[ \t]*<!-- site:.*?-->", "", md)           # La marque d'un rapport du site : invisible dans le ticket (14/12).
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


# La version qu'a un testeur, d'après son DERNIER ENVOI (le jeu n'envoie rien tout seul) : la dernière version
# stable comprise dans sa branche rapports-<prénom>. {"texte", "jeu", "maj", "retard" (versions manquées), "grande"
# (vrai s'il a la dernière version du JEU : « grande » mise à jour)}. None si on ne sait pas (rien envoyé).
MOTIF_VERSION = r"^Version ([\d.]+) \(mise [àa] jour (\d+)\)"
def version_testeur(qui: str) -> dict | None:
    branche = "origin/rapports-" + qui.lower()
    base = git("merge-base", branche, "origin/stable")        # Le dernier état stable qu'il a reçu.
    if not base:
        return None                                            # Pas de branche : jamais envoyé.
    titres = git("log", "--format=%s", "origin/stable").splitlines()   # Toutes les versions, de la plus récente.
    siennes = git("log", "--format=%s", base).splitlines()
    versions = [re.match(MOTIF_VERSION, s) for s in titres]
    versions = [m for m in versions if m]
    sienne = next((m for m in (re.match(MOTIF_VERSION, s) for s in siennes) if m), None)
    retard = sum(1 for s in git("log", "--format=%s", base + "..origin/stable").splitlines() if re.match(MOTIF_VERSION, s))
    if not sienne:                                             # D'avant la numérotation des versions.
        return {"texte": "une ancienne version (avant la v0.1.0)", "jeu": "", "maj": 0, "retard": retard, "grande": False}
    return {"texte": f"la v{sienne.group(1)} (mise à jour {sienne.group(2)})", "jeu": sienne.group(1), "maj": int(sienne.group(2)),
            "retard": retard, "grande": bool(versions) and sienne.group(1) == versions[0].group(1)}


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


# CE QUI A FAIT CHANGER CHAQUE VERSION DU JEU (10/12, Issouf ne savait pas pourquoi 0.1.1 → 0.1.2) :
# mettre_a_jour_stable.sh passe 0.1.x à 0.1.x+1 quand le code du jeu (dossier jeu/) a changé depuis la mise à jour d'avant.
# Pour chaque version : les enregistrements qui ont touché jeu/ entre la dernière mise à jour de la version d'avant
# et la 1re de celle-ci (leur titre). Seulement pour le site d'Issouf (titres écrits pour lui, pas pour les testeurs).
def changements_jeu() -> dict:
    lignes = git("log", "--reverse", "--format=%H|%s", "--grep=^Version ").splitlines()   # Les mises à jour, de la plus ancienne à la plus récente.
    premiere, derniere, ordre = {}, {}, []                           # 1re et dernière mise à jour de chaque version du jeu.
    for ligne in lignes:
        h, _, sujet = ligne.partition("|")
        m = re.match(r"Version ([\d.]+) ", sujet)
        if not m:
            continue
        v = m.group(1)
        if v not in premiere:
            premiere[v] = h; ordre.append(v)
        derniere[v] = h
    sortie = {}
    for avant, v in zip(ordre, ordre[1:]):                           # Chaque version et celle d'avant.
        titres = git("log", "--format=%ad · %s", "--date=format:%d/%m %H:%M", derniere[avant] + ".." + premiere[v], "--", "jeu/").splitlines()
        sortie[v] = [t.split("\n")[0][:220] for t in titres]
    return sortie


# --- Moins de zones pour qui n'envoie plus de rapports (décision du 09/12) ---
# Chaque semaine (7 jours) sans rapport : une zone en moins (il en garde au moins une) ; 21 jours : plus aucune (« en pause »).
# Les zones retirées vont au testeur le plus actif (envoi le plus récent ; à égalité, celui qui a le moins de zones).
# On compte à partir du 09/12 pour tout le monde (même les nouveaux). Issouf peut l'empêcher pour quelqu'un :
# ligne « **Garder ses zones :** Prénom, Prénom » de TABLEAU_EQUIPE.md (réglée depuis son site Équipe).
DEBUT_COMPTE = datetime.date(2026, 12, 9)
MAX_ZONES = 3                                       # Au plus 3 zones par testeur (Issouf à part), décision du 09/12.
# Un NOUVEAU testeur (aucun rapport envoyé) n'a pas de zone : il les reçoit après son 1er rapport (qui vérifie aussi que tout marche chez lui).


# Le jour (date) du dernier envoi d'un testeur, ou None s'il n'a jamais rien envoyé.
def date_envoi(qui: str):
    iso = git("log", "-1", "--format=%as", "origin/rapports-" + qui.lower())
    return datetime.date.fromisoformat(iso) if iso else None


# --- Statuts et droits (10/12) : section « 👥 STATUTS ET DROITS » de TABLEAU_EQUIPE.md, réglée depuis le site d'Issouf ---
DROITS = {"fermer": "Peut fermer les bugs des autres", "zones+": "Plus de 3 zones", "acces": "Nouvelle version même sans rapport"}   # Code → nom lisible.
ZONES_SANS_LIMITE = 99                              # Droit « zones+ » : plus de limite de 3 zones.


# Lit le tableau des statuts : {prénom: {"statut", "force" (confirmé forcé), "droits": [codes]}}.
def lire_statuts(md: str) -> dict:
    if "## 👥 STATUTS ET DROITS" not in md:                         # Pas encore de section : tout le monde au calcul automatique.
        return {}
    statuts = {}
    for c in tableau(md, "## 👥 STATUTS ET DROITS"):
        if len(c) >= 4 and texte(c[0]):                              # Une ligne complète : Prénom | Statut | Confirmé forcé | Droits.
            droits = [d.strip() for d in texte(c[3]).split(",") if d.strip() in DROITS]   # Seulement les codes connus.
            statuts[texte(c[0])] = {"statut": texte(c[1]) or "Testeur", "force": texte(c[2]).lower() == "oui", "droits": droits}
    return statuts


# Calcule les zones de chacun cette semaine. Rend (zones, activite, libres) :
#   zones    = {prénom: [zones]} (une zone reçue porte « recue_de » et « raison ») ;
#   activite = {prénom: {"jours": sans rapport, "retirees": [{"quoi", "vers"}], "pause": bool, "garde": bool}}.
# statuts (10/12) : « En pause » ou « Retiré » = toutes ses zones partent ; droit « zones+ » = plus de limite de 3.
def repartir(zones: dict, garder: list, aujourdhui=None, statuts=None) -> tuple:
    aujourdhui = aujourdhui or datetime.date.today()
    statuts = statuts or {}                                          # Sans tableau des statuts : la règle normale.
    testeurs = [q for q in zones if q != "Issouf"]                  # Issouf organise : il ne perd ni ne reçoit rien.
    envoi = {q: date_envoi(q) for q in testeurs}                     # Le jour de son dernier rapport (None : jamais).
    jours = {q: (aujourdhui - max(envoi[q] or DEBUT_COMPTE, DEBUT_COMPTE)).days for q in testeurs}
    statut = {q: statuts.get(q, {}).get("statut", "") for q in testeurs}   # « En pause », « Retiré »… (vide = rien de forcé).
    maxi = {q: ZONES_SANS_LIMITE if "zones+" in statuts.get(q, {}).get("droits", []) else MAX_ZONES for q in testeurs}   # Sa limite de zones.
    activite, nouvelles, a_donner, libres = {}, {q: [dict(z) for z in zs] for q, zs in zones.items()}, [], []
    if re.search(r"\*\*Toutes les zones sont libres :\*\* oui", SOURCE.read_text(encoding="utf-8")):   # Décision d'Issouf (14/12) : plus aucune zone attribuée.
        for q in testeurs:
            libres += [dict(z, recue_de="", raison="") for z in nouvelles[q]]
            nouvelles[q] = []
            activite[q] = {"jours": jours[q], "retirees": [], "pause": statut[q] in ("Retiré", "En pause"), "garde": False, "nouveau": envoi[q] is None and not statut[q] in ("Retiré", "En pause"),
                           "pause_forcee": statut[q] == "En pause", "retire": statut[q] == "Retiré", "libre": True}
        return nouvelles, activite, libres
    for q in testeurs:
        garde, nouveau = q in garder, envoi[q] is None               # Nouveau = jamais envoyé de rapport (09/12).
        n = len(nouvelles[q])
        if statut[q] in ("Retiré", "En pause"):                      # Décision de l'équipe : toutes ses zones partent.
            perte = n
            raison = f"{q} a quitté l'équipe" if statut[q] == "Retiré" else f"{q} est en pause"
        elif nouveau:                                                # Ses zones arrivent après son 1er rapport.
            perte, raison = n, f"{q} n'a pas encore envoyé son premier rapport"
        else:
            perte = 0 if garde else (n if jours[q] >= 21 else min(jours[q] // 7, max(n - 1, 0)))   # Combien il en perd.
            raison = f"pas de rapport de {q} depuis {jours[q]} jours"
        trop = max(0, n - perte - maxi[q])                           # Au plus 3 zones par testeur (sauf droit « zones+ »).
        retirees = nouvelles[q][n - perte - trop:]                   # Les dernières de sa liste.
        nouvelles[q] = nouvelles[q][:n - perte - trop]
        forcee = statut[q] in ("Retiré", "En pause")                 # Pause ou retrait décidés par l'équipe.
        activite[q] = {"jours": jours[q], "retirees": [], "pause": forcee or (not nouveau and perte > 0 and perte == n), "garde": garde,
                       "nouveau": nouveau and not forcee, "pause_forcee": statut[q] == "En pause", "retire": statut[q] == "Retiré"}
        a_donner += [(q, z, raison if k < perte else f"{q} a déjà {MAX_ZONES} zones") for k, z in enumerate(reversed(retirees))]
    for de, z, raison in a_donner:                                   # Chaque zone retirée va au plus actif qui a de la place.
        actifs = [q for q in testeurs if jours[q] < 7 and not activite[q]["nouveau"] and not activite[q]["pause"] and len(nouvelles[q]) < maxi[q] and q != de]
        vers = min(actifs, key=lambda q: (jours[q], len(nouvelles[q]))) if actifs else ""
        activite[de]["retirees"].append({"quoi": z["quoi"], "vers": vers or "libre"})
        if vers:
            nouvelles[vers].append(dict(z, recue_de=de, raison="reprise : " + raison))
        else:
            libres.append(dict(z, recue_de=de, raison=raison + " ; personne n'a de place : chacun peut la tester"))
    return nouvelles, activite, libres


# Où en est le jeu (pour les testeurs) : les versions prévues (0.1 → 1.0, docs/OBJECTIF_V1.md), celle en cours,
# et ses étapes (« PROCHAINES ÉTAPES ») avec leur état. Les étapes de travail interne (Gemini, rapports, partage,
# sites) ne sont pas montrées : seulement ce qui change dans le jeu.
def avancement() -> dict:
    import fabriquer_suivi as suivi                               # Les mêmes lectures que le site Odyssey.
    etapes = []
    route = suivi.lire_route()
    for e in route["terminees"] + route["etapes"]:                # Les finies, puis les prochaines dans l'ordre.
        m = re.search(r"<strong>(.*?)</strong>", e["html"])
        if m and not re.search(r"Gemini|Rapport|Partage|site", m.group(1)):
            etapes.append({"titre": re.sub(r"<[^>]+>", "", m.group(1)), "etat": e["etat"]})
    return {"versions": suivi.lire_versions(), "en_cours": suivi.version_en_cours(), "etapes": etapes}


# Lit tout ce que le site affiche.
# Le temps de jeu de chacun (compté par le jeu : temps_jeu.gd ; seulement quand il joue vraiment), en secondes :
# {"total", "semaine" (depuis lundi), "zones"}. Testeurs : le fichier joint à leur rapport ; Issouf : celui de ce PC.
def temps_de_jeu(qui: str) -> dict:
    import os                                                  # (Le dossier du joueur sous Windows.)
    chemin = RACINE / "rapports_medias" / qui.lower() / "temps_jeu.json"
    if qui == "Issouf":
        chemin = Path(os.environ.get("APPDATA", "")) / "Godot" / "app_userdata" / "Odyssey" / "temps_jeu.json"
    try:
        d = json.loads(chemin.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return {"total": 0, "semaine": 0, "zones": {}, "jours": {}}   # Pas encore de fichier (ou abîmé) : zéro.
    maintenant = datetime.datetime.now()
    debut = maintenant - datetime.timedelta(days=maintenant.weekday())   # Le lundi de cette semaine...
    if maintenant.weekday() == 0 and maintenant.hour < 18:
        debut -= datetime.timedelta(days=7)                    # ... ou celui d'avant : la semaine change le lundi à 18 h.
    lundi = debut.date().isoformat()                           # Début de la semaine (jour du lundi 18 h).
    jours = d.get("jours", {}) if isinstance(d.get("jours"), dict) else {}
    return {"total": int(sum(jours.values())), "semaine": int(sum(s for j, s in jours.items() if j >= lundi)),
            "zones": d.get("zones", {}) if isinstance(d.get("zones"), dict) else {},
            "jours": {j: int(v) for j, v in jours.items()}}       # Jour par jour : pour le classement de la semaine et du mois.


# --- Priorité d'un point (10/12, choisie par Issouf) : un marqueur dans la colonne « Gravité » du journal ---
# « 🟠 ⏫ » = à faire en premier, « 🟢 ⏬ » = après, sans marqueur = normal. Les autres colonnes ne bougent pas.
PRIORITES = {"haute": "⏫", "basse": "⏬"}                  # Code de la priorité → son marqueur (« normale » : aucun).


# Sépare la gravité et la priorité d'une case « Gravité » : (« 🟠 », « haute » / « basse » / « normale »).
# « 🟠 (points 🔴) » → (« 🟠 », « 🔴 ») : la gravité, et celle qui compte pour les points quand elle a baissé après
# la validation (règle d'Issouf du 11/12 : les points gagnés grâce à un ticket validé ne sont jamais retirés).
def separer_gardes(case: str) -> tuple:
    m = re.search(r"\s*\(points ([🔴🟠🟢])\)", case)
    return (case[:m.start()] + case[m.end():]).strip() if m else case.strip(), m.group(1) if m else ""


def separer_priorite(case: str) -> tuple:
    prio = next((code for code, signe in PRIORITES.items() if signe in case), "normale")   # Le marqueur trouvé, sinon normal.
    for signe in PRIORITES.values():                          # La gravité seule, sans marqueur.
        case = case.replace(signe, "")
    return case.strip(), prio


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
        qui = [p.strip() for p in re.split(r" et |, ", qui_md)]
        if re.search(r"premi[èe]re partie", quoi, re.I):                  # « Première partie ! » : seulement pour qui n'a
            qui = [q for q in qui if not date_envoi(q)]                    # encore rien envoyé (sinon : oublié chez Abd, 09/12).
        if qui:
            a_tester.append({"qui": qui, "quoi": texte(quoi)})
    # 4) Le journal des rapports.
    noms = ["num", "date", "version", "zone", "par", "gravite", "quoi", "pris_par", "le", "etat"]
    journal = [dict(zip(noms, [texte(x) for x in c])) for c in tableau(md, "## 📜 JOURNAL DES RAPPORTS") if len(c) == 10]
    for r in journal:
        r["detail"] = detail_ticket(r["num"], r["par"])           # Le texte complet du ticket, s'il est retrouvé.
        r["gravite"], r["priorite"] = separer_priorite(r["gravite"])   # « 🟠 ⏫ » → gravité « 🟠 », priorité « haute » (10/12).
        r["gravite"], r["gardes"] = separer_gardes(r["gravite"])   # « 🟠 (points 🔴) » → points gardés (11/12).
    return {
        "statuts": lire_statuts(md),                               # Statuts et droits (10/12).
        "zones": zones, "rotation": rotation, "a_tester": a_tester, "temps": {q: temps_de_jeu(q) for q in [*zones, "Issouf"]},
        "version": version.group(1) if version else "", "journal": journal,
        "version_jeu": version_jeu(), "versions_testeurs": {q: version_testeur(q) for q in zones},
        "envois": {q: dernier_envoi(q) for q in zones}, "avancement": avancement(), "historique": historique_versions(),
        "nouveautes": (RACINE / "outils" / "partage" / "NOUVEAUTES.txt").read_text(encoding="utf-8") if (RACINE / "outils" / "partage" / "NOUVEAUTES.txt").exists() else "",
        "fabrique": datetime.datetime.fromtimestamp(SOURCE.stat().st_mtime).strftime("%d/%m à %H:%M"),   # Date du tableau (pas de la fabrication : sinon la page changerait à chaque fois).
    }


# Ce que Claude propose pour chaque point ✋ (A_VALIDER.md), montré au-dessus des boutons de décision (14/12, ancienne page
# « Bugs et idées » du site des choix). Seulement pour le site d'Issouf : {numéro: {"propose": texte, "lettres": ["A", "B"]}}.
def propositions() -> dict:
    sortie = {}
    for bloc in (RACINE / "A_VALIDER.md").read_text(encoding="utf-8").split("\n### #")[1:]:   # Un bloc par point.
        m = re.match(r"(\d+)", bloc)                              # Son numéro (le modèle « #N » du haut n'en a pas).
        if not m:
            continue
        prop = bloc.split("Ce que Claude propose", 1)[-1].split("Issouf :", 1)[0] if "Ce que Claude propose" in bloc else ""
        verifie = bloc.split("Ce que Claude a vérifié :", 1)[-1].split("\n", 1)[0].strip() if "Ce que Claude a vérifié" in bloc else ""
        texte_prop = (verifie + "\n" + prop.lstrip(" (au choix):\n")).strip()
        sortie[m.group(1)] = {"propose": texte_prop.replace("**", ""), "lettres": re.findall(r"\*\*([A-Z])\. ", texte_prop)}
    return sortie


# Le rapport de chaque testeur (rapports/<prénom>.md) en HTML. Les images restent dans le projet : on écrit leur nom.
def lire_rapports() -> dict:
    rapports = {}
    for fichier in sorted((RACINE / "rapports").glob("*.md")):
        if fichier.stem.capitalize() in CACHES:                    # Les comptes cachés d'Issouf : pas sur le site.
            continue
        rapports[fichier.stem.capitalize()] = rapport_html(fichier.read_text(encoding="utf-8"))
    return rapports


# Un fichier de rapport (Markdown) en HTML pour le site.
def rapport_html(md: str) -> str:
    import html, markdown                                        # Seulement pour le site.
    md = re.sub(r"!\[([^\]]*)\]\(((?!/_blob/)[^)]+)\)", lambda m: "(image : " + Path(m.group(2)).name + ")", md)   # Image du projet → son nom ; image envoyée sur le site (/_blob/) : affichée.
    md = re.sub(r"^# .*\n", "", md)                            # Le titre : déjà écrit par la page.
    md = re.sub(r"^>.*\n", "", md, flags=re.M)                 # Les consignes pour le testeur (lignes « > ») : inutiles ici.
    md = re.sub(r"<!--.*?-->", "", md, flags=re.S)             # Les bornes des blocs (commentaires) : invisibles.
    md = re.sub(r"^(Pour chaque point|Un de tes points).*\n", "", md, flags=re.M)   # Les consignes d'écriture du testeur.
    return markdown.markdown(html.escape(md, quote=False), extensions=["tables", "nl2br"])   # nl2br : une ligne = une ligne.


# « Tous mes rapports d'avant » d'Issouf (11/12, onglet Mes rapports) : son fichier puis ses archives.
def mes_anciens() -> str:
    morceaux = []
    for fichier, titre in ((RACINE / "rapports" / "issouf.md", "Mon fichier de rapports"), (RACINE / "archives" / "rapports" / "issouf.md", "Mes rapports archivés (points fermés)")):
        if fichier.exists():
            morceaux.append(f"<h3>{titre}</h3>" + rapport_html(fichier.read_text(encoding="utf-8")))
    return "".join(morceaux)


# Met les données dans le modèle et écrit la page des testeurs, puis le site claude.ai.
def main() -> None:
    modele = MODELE.read_text(encoding="utf-8")
    donnees = lire()
    md = SOURCE.read_text(encoding="utf-8")
    m = re.search(r"\*\*Garder ses zones :\*\* ?([^\n]*)", md)
    garder = [x.strip() for x in m.group(1).split(",") if x.strip() and x.strip() != "personne"] if m else []
    donnees["zones_prevues"] = donnees["zones"]                    # La répartition écrite (avant les retraits).
    donnees["zones"], donnees["activite"], donnees["libres"] = repartir(donnees["zones"], garder, statuts=donnees["statuts"])   # Celle de cette semaine.
    for qui, st in donnees["statuts"].items():                     # Un testeur Retiré disparaît des cartes (ses tickets restent au journal).
        if st["statut"] == "Retiré":
            donnees["zones"].pop(qui, None)
    donnees["garder"] = garder
    donnees["droits_noms"] = DROITS                                # Les noms lisibles des droits, pour la page.
    donnees["nouv_accueil"] = nouveautes_site()                       # Le cadre « Nouveautés » de l'accueil.
    guides = lire_guides()
    mettre_a_jour_rapports(donnees)                       # Le détail des tâches dans le fichier de chaque testeur.
    mettre_a_jour_rapports(dict(donnees, zones={c: [] for c in CACHES}, activite={c: {"libre": True} if c in DROITS_CACHES else {"nouveau": True} for c in CACHES}))   # Les cachés : vus comme un nouveau testeur.
    for zones in list(donnees["zones"].values()) + [donnees["libres"]]:   # Et sur les cartes des pages (dépliable).
        for z in zones:
            z["guide"] = en_html(guide_de(z["quoi"], guides)[1])
    vers_page = lambda d: animer(modele.replace("/*DONNEES*/null", json.dumps(d, ensure_ascii=False).replace("</", "<\\/")))   # « </ » couperait la balise <script>.
    COPIE.write_text(vers_page(donnees), encoding="utf-8")       # Pour les testeurs : ouvert dans leur navigateur.
    SITE.parent.mkdir(parents=True, exist_ok=True)
    props = propositions()                                           # Les propositions de Claude, sur les tickets du site d'Issouf seulement.
    journal_site = [dict(r, **props.get(re.sub(r"\D", "", r["num"]), {})) if "✋" in r["etat"] else r for r in donnees["journal"]]
    SITE.write_text(vers_page(dict(donnees, journal=journal_site, site=True, odyssey=LIEN_ODYSSEY, rapports=lire_rapports(), mes_anciens=mes_anciens(), changements_jeu=changements_jeu())), encoding="utf-8")
    print("Tableau de l'équipe fabriqué :", COPIE, "et", SITE)


if __name__ == "__main__":
    main()
