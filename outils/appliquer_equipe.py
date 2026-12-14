# appliquer_equipe.py : applique dans TABLEAU_EQUIPE.md les décisions envoyées par Issouf depuis son site « Équipe d'Odyssey »
# (boutons Statut et droits, Ajouter un testeur, Décider d'un ticket, Gérer ses tâches).
# Claude lit d'abord les notes NON LUES de la base du site (db_list, slug 69f58b33-5b79-4eed-a015-a2037913ddec, collection
# « notes ») et les enregistre dans un fichier JSON : une liste de {"id": ..., "data": {...}}, telle que db_list la rend.
# Le script fait tout ce qui est mécanique (statuts, droits, état / gravité / zone des tickets, « Garder ses zones »),
# affiche ce qu'il a fait, puis la liste de ce que Claude doit faire à la main. Il ne touche jamais à la base :
# c'est Claude qui met ensuite « lu: true » sur chaque note traitée.
# Il lit aussi les documents « bug-<N> » du site des choix (base « reponses », slug 1db0fe13-…) : même format, sans « cle ».
# Priorité (10/12) : champ « priorite » (haute / normale / basse) d'un « ticket-<N> » ou « bug-<N> » → marqueur ⏫ / ⏬ dans la colonne Gravité.
# RÉPONSES VISIBLES (10/12) : en mettant « lu: true », Claude écrit aussi « reponse » (son texte, court) et « reponse_date »
# (« 10/12 19:40 ») sur le document : Issouf la voit sous son envoi, avec une pastille tant qu'il ne l'a pas ouverte.
# Lancer : python outils/appliquer_equipe.py notes.json          (écrit dans TABLEAU_EQUIPE.md)
#          python outils/appliquer_equipe.py --essai notes.json  (montre seulement, n'écrit rien)
import json                         # Pour lire le fichier des notes.
import re                           # Pour retrouver les lignes des tableaux.
import sys                          # Les arguments de la ligne de commande.
sys.path.insert(0, str(__import__("pathlib").Path(__file__).resolve().parent))   # Pour trouver fabriquer_equipe.py (bloc commun).
from pathlib import Path            # Les chemins de fichiers.

sys.stdout.reconfigure(encoding="utf-8")                  # Les émojis s'affichent aussi dans la console Windows.
RACINE = Path(__file__).resolve().parent.parent           # Le dossier du projet.
SOURCE = RACINE / "TABLEAU_EQUIPE.md"                     # Le tableau commun.
TITRE_STATUTS = "## 👥 STATUTS ET DROITS"                 # La section des statuts.
TITRE_JOURNAL = "## 📜 JOURNAL DES RAPPORTS"              # La section du journal.
CODES_DROITS = ["fermer", "zones+", "acces"]              # Les droits, dans l'ordre où on les écrit.
# Les états d'un ticket : code envoyé par la page → texte écrit au journal ({par} = celui qui l'a signalé, {de_par} = « d'Issouf » ou « de Yanis », {n} = doublon).
ETATS = {
    "nouveau": "🆕 nouveau",
    "decider": "✋ en attente de décision",
    "afaire": "⬜ validé, à faire",
    "encours": "🔨 en cours",
    "verifier": "🔍 corrigé, à vérifier par {par}",
    "ferme-avis": "✅ fermé par l'équipe ; avis {de_par} bienvenu",
    "ferme": "✅ fermé par l'équipe",
    "cote": "⏸️ mis de côté",
    "refuse": "❌ refusé (réponse sous le point)",
    "pasbug": "🚫 pas un bug (réponse sous le point)",
    "doublon": "🔁 doublon de #{n}",
}


from fabriquer_equipe import PRIORITES, separer_priorite, separer_gardes   # Bloc commun : la priorité est lue de la même façon partout.


# Le code d'une priorité envoyée par une page (« haute », « ⏫ À faire en premier », « Normal »…) ; "" si inconnue.
def code_priorite(valeur: str) -> str:
    v = str(valeur).lower()
    if "⏫" in v or "haute" in v or "premier" in v:       # À faire en premier.
        return "haute"
    if "⏬" in v or "basse" in v or "après" in v:          # Après.
        return "basse"
    if "normal" in v:                                      # Normal (aucun marqueur).
        return "normale"
    return ""


# Coupe une ligne « | a | b | » en cellules ["a", "b"].
def cellules(ligne: str) -> list:
    return [c.strip() for c in ligne.strip().strip("|").split("|")]


# Refait une ligne de tableau au même format que les autres : « | a | b | ».
def ligne_de(cases: list) -> str:
    return "| " + " | ".join(cases) + " |"


# Les lignes (avec leur position dans le fichier) du tableau d'une section, sans l'en-tête ni « |---| ».
def lignes_tableau(lignes: list, titre: str) -> list:
    debut = next((i for i, l in enumerate(lignes) if l.startswith(titre)), None)
    if debut is None:                                      # Section absente.
        return []
    trouvees = []
    for i in range(debut + 1, len(lignes)):
        if lignes[i].startswith("## "):                    # Section suivante : fin.
            break
        if lignes[i].startswith("|"):
            trouvees.append(i)
    return trouvees[2:]                                    # Saute l'en-tête et la ligne « |---| ».


# Le prénom sans gras ni espaces (« **Yanis** » → « Yanis »).
def prenom(cellule: str) -> str:
    return cellule.replace("**", "").strip()


class Tableau:
    """TABLEAU_EQUIPE.md en mémoire : on change les lignes, on note ce qui a été fait et ce qui reste à faire."""

    def __init__(self, texte: str):
        self.lignes = texte.split("\n")                    # Le fichier, ligne par ligne.
        self.fait = []                                     # Ce que le script a changé (affiché à la fin).
        self.a_faire = []                                  # Ce que Claude doit faire lui-même.

    # La ligne des statuts d'un testeur : (position, cellules). Si elle manque, on l'ajoute (Testeur, –, –).
    def statut(self, qui: str) -> tuple:
        pos = lignes_tableau(self.lignes, TITRE_STATUTS)
        for i in pos:
            c = cellules(self.lignes[i])
            if prenom(c[0]).lower() == qui.lower():
                return i, c
        if not pos:                                        # Pas de tableau des statuts : on ne peut rien faire.
            raise ValueError("section « 👥 STATUTS ET DROITS » introuvable dans TABLEAU_EQUIPE.md")
        i = pos[-1] + 1                                    # Juste après la dernière ligne du tableau.
        self.lignes.insert(i, ligne_de([qui, "Testeur", "–", "–"]))
        self.fait.append(f"Statuts : ligne ajoutée pour {qui}")
        return i, cellules(self.lignes[i])

    # Change une case de la ligne des statuts, et le note.
    def changer_statut(self, qui: str, colonne: int, valeur: str, nom: str) -> None:
        i, c = self.statut(qui)
        if c[colonne] != valeur:
            self.fait.append(f"{qui} : {nom} « {c[colonne]} » → « {valeur} »")
            c[colonne] = valeur
            self.lignes[i] = ligne_de(c)

    # --- Les sortes de notes ---

    # Statut : chef d'équipe (un seul), confirmé forcé, pause, reprise, retrait.
    def note_statut(self, d: dict) -> None:
        qui, action = d.get("qui", ""), d.get("action", "")
        if action == "chef":                               # Un seul chef d'équipe : l'ancien redevient testeur.
            for i in lignes_tableau(self.lignes, TITRE_STATUTS):
                autre = prenom(cellules(self.lignes[i])[0])
                if autre != qui and cellules(self.lignes[i])[1] == "Chef d'équipe":
                    self.changer_statut(autre, 1, "Testeur", "statut")
                    self.a_faire.append(f"Prévenir {autre} (sous ses points) : il n'est plus chef d'équipe, {qui} prend le relais.")
            self.changer_statut(qui, 1, "Chef d'équipe", "statut")
            self.a_faire.append(f"Prévenir {qui} en haut de rapports/{qui.lower()}.md : il est chef d'équipe (aider les nouveaux, repérer les doublons).")
        elif action in ("chef-non", "reprendre"):          # Retour au statut normal (la page recalcule Nouveau / Confirmé).
            self.changer_statut(qui, 1, "Testeur", "statut")
            if action == "reprendre":
                self.a_faire.append(f"{qui} reprend : ses zones reviennent toutes seules (fabriquer_equipe.py) ; le lui dire dans son rapport.")
        elif action == "confirme":                         # Confirmé sans attendre les 5 points.
            self.changer_statut(qui, 2, "oui", "confirmé forcé")
        elif action == "auto":                             # Retour au calcul automatique (5 points).
            self.changer_statut(qui, 2, "–", "confirmé forcé")
        elif action == "pause":                            # Ses zones partent (repartir dans fabriquer_equipe.py).
            self.changer_statut(qui, 1, "En pause", "statut")
        elif action == "retirer":                          # Archivé, jamais supprimé : ses fichiers et ses tickets restent.
            self.changer_statut(qui, 1, "Retiré", "statut")
            self.a_faire.append(f"{qui} retiré : ne rien supprimer (rapports/{qui.lower()}.md, ses tickets restent). Le retirer de ROUE (outils/equipe_modele.html) et de la phrase de rotation de TABLEAU_EQUIPE.md ; voir s'il faut retirer son accès GitHub (à demander à Issouf).")
        else:
            self.a_faire.append(f"Statut de {qui} : action inconnue « {action} » (à lire à la main).")

    # Droits : la colonne « Droits » reçoit les cases cochées.
    def note_droits(self, d: dict) -> None:
        qui = d.get("qui", "")
        droits = [k for k in CODES_DROITS if k in (d.get("droits") or [])]   # Seulement les codes connus, dans l'ordre.
        _, avant = self.statut(qui)
        self.changer_statut(qui, 3, ", ".join(droits) or "–", "droits")
        if "acces" in droits and "acces" not in avant[3]:  # Nouveau droit d'accès : le fichier personnel de mise à jour.
            self.a_faire.append(f"Accès de {qui} à la nouvelle version : python outils/acces.py fichier {qui.lower()} (puis donner à Issouf le dossier outils/acces_fichiers/{qui.lower()}/).")

    # Ticket : état, gravité, zone dans la ligne du journal (les autres colonnes ne bougent pas).
    def note_ticket(self, d: dict) -> None:
        n = re.sub(r"\D", "", str(d.get("point") or d.get("cle", "")))   # « 💡#7 » ou « ticket-7 » → « 7 ».
        for i in lignes_tableau(self.lignes, TITRE_JOURNAL):
            c = cellules(self.lignes[i])
            if len(c) != 10 or re.sub(r"\D", "", c[0]) != n:
                continue
            par = c[4]                                     # Celui qui l'a signalé.
            changes = []
            if d.get("etat") in ETATS:                     # L'état, écrit comme les autres lignes.
                if d["etat"] == "doublon" and not d.get("doublon"):
                    self.a_faire.append(f"#{n} : « doublon » sans numéro d'origine (à demander).")
                else:
                    changes.append((9, ETATS[d["etat"]].format(par=par, n=d.get("doublon", ""), de_par=("d'" if par[:1] in "AEIOUYÉ" else "de ") + par)))
            elif d.get("etat"):
                self.a_faire.append(f"#{n} : état inconnu « {d['etat']} » (à lire à la main).")
            grav, prio = separer_priorite(c[5])            # La case « Gravité » garde aussi la priorité (« 🟠 ⏫ »).
            grav, garde = separer_gardes(grav)             # Et les points gardés (« 🟠 (points 🔴) », 11/12).
            ancienne = grav                                # La gravité avant la décision.
            if d.get("gravite") in ("🔴", "🟠", "🟢"):     # La gravité.
                grav = d["gravite"]
            if grav != ancienne and not c[9].startswith(("🆕", "✋")):   # Ticket déjà validé : ses points ne baissent jamais (11/12).
                rang = {"🟢": 0, "🟠": 1, "🔴": 2}
                haute = max([g for g in (ancienne, garde) if g in rang], key=rang.get, default="")
                garde = haute if haute and rang[haute] > rang.get(grav, 0) else ""
            if d.get("priorite"):                          # La priorité (10/12) : code, ou texte du bouton.
                p = code_priorite(d["priorite"])
                if p:
                    prio = p
                else:
                    self.a_faire.append(f"#{n} : priorité inconnue « {d['priorite']} » (à lire à la main).")
            case = (grav + (f" (points {garde})" if garde else "") + (" " + PRIORITES[prio] if prio in PRIORITES else "")).strip()   # « 🟠 (points 🔴) ⏫ », ou « 🟠 » si normale.
            grav_change = grav != ancienne                 # La gravité elle-même a-t-elle changé ?
            if case != c[5]:
                changes.append((5, case))
            if d.get("zone"):                              # La zone.
                changes.append((3, d["zone"]))
            for col, valeur in changes:
                if c[col] != valeur:
                    self.fait.append(f"Journal {c[0]} : « {c[col]} » → « {valeur} »")
                    c[col] = valeur
            self.lignes[i] = ligne_de(c)
            if any(col != 5 for col, _ in changes) or grav_change:   # Le testeur doit savoir (pas pour la priorité seule) ce que devient son point.
                self.a_faire.append(f"{c[0]} : répondre à {par} sous son point (rapports/{par.lower()}.md) ; mettre à jour A_VALIDER.md et docs/DECISIONS.md si c'est une décision.")
            if d.get("commentaire") or d.get("remarque"):  # (« remarque » : document bug-<N> du site des choix.)
                self.a_faire.append(f"{c[0]} : commentaire d'Issouf à traiter : « {d.get('commentaire') or d.get('remarque')} »")
            if d.get("choix"):                             # Décision prise sur la page « Bugs et idées » : à ranger par Claude.
                self.a_faire.append(f"{c[0]} : décision d'Issouf « {d['choix']} » (A_VALIDER.md, état au journal, réponse au testeur).")
            return
        self.a_faire.append(f"Ticket #{n} introuvable dans le journal (note à lire à la main).")

    # Nouveau testeur : la ligne des statuts (Nouveau) et celle du tableau du haut ; le reste suit PARTAGE.md.
    def note_ajout(self, d: dict) -> None:
        qui = (d.get("prenom") or "").strip().capitalize()
        if not qui:
            self.a_faire.append("Ajout d'un testeur sans prénom (note à lire à la main).")
            return
        self.changer_statut(qui, 1, "Nouveau", "statut")
        haut = next((i for i, l in enumerate(self.lignes) if l.startswith("| Testeur | Son fichier de rapport")), None)
        if haut is not None:                               # Le tableau du haut : une ligne par testeur.
            fin = haut + 2
            while fin < len(self.lignes) and self.lignes[fin].startswith("|"):
                fin += 1
            if not any(prenom(cellules(l)[0]).lower() == qui.lower() for l in self.lignes[haut + 2:fin]):
                p = qui.lower()
                self.lignes.insert(fin, f"| {qui} | [`rapports/{p}.md`](rapports/{p}.md) | `rapports_medias/{p}/` |")
                self.fait.append(f"Tableau du haut : ligne ajoutée pour {qui}")
        systeme = d.get("systeme") or "Windows"
        bouton = "linux/Installer.sh" if systeme == "Linux" else "windows/Installer.bat"
        self.a_faire.append(f"Nouveau testeur {qui} ({systeme}, GitHub : {d.get('github') or '?'}) : suivre la liste complète de outils/partage/PARTAGE.md "
                            f"(points 1 à 10 ; les lignes « statuts » et « tableau du haut » sont déjà faites). Dire à Issouf : l'inviter sur GitHub "
                            f"(Settings > Collaborators : {d.get('github') or 'son compte'}), lui envoyer outils/partage/{bouton} et LISEZ-MOI_TESTEUR.md."
                            + (f" Remarque d'Issouf : « {d['remarque']} »" if d.get("remarque") else ""))

    # Gérer ses tâches (09/12) : garder / règle normale = ligne « Garder ses zones » ; retirer / donner = à la main.
    def note_taches(self, d: dict) -> None:
        qui = d.get("cle", "").replace("taches-", "", 1)
        action = d.get("action", "")
        if action in ("garder", "regle"):
            i = next((k for k, l in enumerate(self.lignes) if l.startswith("**Garder ses zones :**")), None)
            if i is None:
                self.a_faire.append(f"Tâches de {qui} : ligne « Garder ses zones » introuvable.")
                return
            liste = [x.strip() for x in self.lignes[i].split(":**", 1)[1].split(",") if x.strip() and x.strip() != "personne"]
            liste = [x for x in liste if x != qui] + ([qui] if action == "garder" else [])
            nouvelle = "**Garder ses zones :** " + (", ".join(liste) or "personne")
            if nouvelle != self.lignes[i]:
                self.fait.append(f"« {self.lignes[i]} » → « {nouvelle} »")
                self.lignes[i] = nouvelle
        else:                                              # Déplacer une zone dans « QUI TESTE QUOI » : à la main.
            self.a_faire.append(f"Tâches de {qui} : {d.get('texte') or action} (déplacer la zone dans « QUI TESTE QUOI »).")


RAPPORT_ISSOUF = RACINE / "rapports" / "issouf.md"         # Le fichier des rapports d'Issouf.


# Le texte Markdown d'un rapport écrit sur l'onglet « Mes rapports » du site Équipe (10/12) : un point « - », détails en dessous.
def point_mon_rapport(d: dict, ident: str) -> str:
    nom_type = {"bug": "🐞 Bug", "idee": "💡 Idée", "ressenti": "💬 Ressenti"}.get(d.get("type"), "📝")
    infos = ", ".join(x for x in [d.get("zone"), d.get("gravite"), d.get("frequence"), d.get("version")] if x)   # Où, gravité, fréquence, version.
    lignes = [f"- {nom_type} **{d.get('sujet', '').strip()}**{' (' + infos + ')' if infos else ''} *(ton rapport du site, {d.get('date', '')})* <!-- site:{ident} -->"]
    titres = [("fait", "Ce que j'ai fait"), ("vu", "Ce que j'ai vu" if d.get("type") == "bug" else "Texte"), ("attendu", "Ce que j'attendais")]
    for cle, titre in titres:                              # Chaque partie remplie, en retrait sous le point.
        texte = str(d.get(cle, "")).strip()
        if texte:
            lignes.append(f"  - *{titre}* : " + texte.replace("\n", "\n    "))
    for m in d.get("medias") or []:                        # Images : affichées sur le site (fichiers du site) ; vidéos et liens : un lien.
        if m.get("genre") == "image" and m.get("id"):
            lignes.append(f"  - ![{m.get('nom', 'image')}](/_blob/{m['id']})")
        elif m.get("id"):
            lignes.append(f"  - [🎬 {m.get('nom', 'vidéo')}](/_blob/{m['id']})")
        elif str(m.get("url", "")).startswith("https://"):
            lignes.append(f"  - [🔗 {m.get('nom', 'lien')}]({m['url']})")
    return "\n".join(lignes)


# Ajoute (ou remplace, s'il a été modifié) le rapport dans rapports/issouf.md, en haut des points (juste sous les consignes « > »).
def ajouter_mon_rapport(md: str, d: dict, ident: str) -> str:
    point = point_mon_rapport(d, ident)
    deja = re.search(r"^- .*<!-- site:" + re.escape(ident) + r" -->\n(?:  (?!→).*\n?)*", md, flags=re.M)   # Déjà ajouté (puis modifié sur le site) ?
    if deja:
        return md[:deja.start()] + point + "\n" + md[deja.end():]
    lignes = md.split("\n")
    i = 0
    while i < len(lignes) and (lignes[i].startswith("#") or lignes[i].startswith(">") or not lignes[i].strip()):   # Titre, consignes, lignes vides.
        i += 1
    return "\n".join(lignes[:i] + [point, ""] + lignes[i:])


def main() -> None:
    args = [a for a in sys.argv[1:] if a != "--essai"]     # Le fichier des notes.
    essai = "--essai" in sys.argv                          # Mode essai : on montre, on n'écrit pas.
    if len(args) != 1:
        print("Usage : python outils/appliquer_equipe.py [--essai] notes.json")
        sys.exit(1)
    notes = json.loads(Path(args[0]).read_text(encoding="utf-8"))
    notes = [n for n in notes if not n.get("data", {}).get("lu")]   # Seulement les non lues.
    notes.sort(key=lambda n: n.get("data", {}).get("quand", 0))     # Dans l'ordre d'envoi : la plus récente gagne.
    brut = SOURCE.read_text(encoding="utf-8", newline="")   # Tel quel, pour garder ses fins de ligne.
    fin_ligne = "\r\n" if "\r\n" in brut else "\n"        # Le tableau est en fins de ligne Windows : on les garde.
    t = Tableau(brut.replace("\r\n", "\n"))
    traitees = []                                          # Les ids que Claude passera à « lu: true ».
    for n in notes:
        d = n.get("data", {})
        cle = d.get("cle") or str(n.get("id", ""))          # Les documents du site des choix n'ont pas de « cle » : leur id (« bug-9 »).
        try:
            if cle.startswith("statut-"):
                t.note_statut(d)
            elif cle.startswith("droits-"):
                t.note_droits(d)
            elif cle.startswith("ticket-"):
                t.note_ticket(d)
            elif cle.startswith("bug-"):                   # Site des choix, page « Bugs et idées » (base « reponses ») : même traitement.
                t.note_ticket(dict(d, cle=cle))
            elif cle == "equipe-ajout":
                t.note_ajout(d)
            elif cle.startswith("taches-"):
                t.note_taches(d)
            elif cle == "mon-rapport":                     # Onglet « Mes rapports » : le rapport va dans rapports/issouf.md.
                ident = str(n.get("id", ""))
                if not str(d.get("vu", "")).strip():       # Texte jamais arrivé (14/12) : on le laisse modifiable, surtout pas « lu ».
                    t.a_faire.append(f"⚠️ Rapport « {d.get('sujet', '')} » ({ident}) SANS TEXTE : ne pas mettre lu: true, Issouf doit pouvoir le réécrire.")
                    continue
                if not essai:
                    RAPPORT_ISSOUF.write_text(ajouter_mon_rapport(RAPPORT_ISSOUF.read_text(encoding="utf-8"), d, ident), encoding="utf-8")
                t.fait.append(f"Rapport du site ajouté à rapports/issouf.md : « {d.get('sujet', '')} » ({len(d.get('medias') or [])} fichier(s))")
                t.a_faire.append(f"Rapport du site « {d.get('sujet', '')} » ({ident}) : le traiter comme un rapport (regarder ses images avec read_asset, numéro au journal, réponse → sous le point), puis écrire « point » (#N) sur la note.")
            else:                                          # Commentaires (zones-, rapport-, journal…) : Claude les lit et répond.
                t.a_faire.append(f"Commentaire « {cle} »{' (' + d['point'] + ')' if d.get('point') else ''} : « {d.get('texte', '')} »")
        except ValueError as e:
            t.a_faire.append(f"Note {n.get('id')} non appliquée : {e}")
        traitees.append(n.get("id"))
    print(("ESSAI (rien n'est écrit)" if essai else "Appliqué dans TABLEAU_EQUIPE.md") + f" : {len(notes)} note(s).")
    print("\nFAIT :" if t.fait else "\nFAIT : rien de mécanique.")
    for x in t.fait:
        print("  ✓", x)
    if t.a_faire:
        print("\nÀ FAIRE PAR CLAUDE :")
        for x in t.a_faire:
            print("  •", x)
    print("\nPuis : python outils/fabriquer_equipe.py, republier le site Équipe, et mettre « lu: true » + « reponse » (texte court) + « reponse_date » (« jj/mm hh:mm ») sur :", ", ".join(map(str, traitees)) or "(aucune)")
    if not essai and t.fait:
        SOURCE.write_bytes(fin_ligne.join(t.lignes).encode("utf-8"))   # Écrit tel quel (pas de conversion des fins de ligne).


if __name__ == "__main__":
    main()
