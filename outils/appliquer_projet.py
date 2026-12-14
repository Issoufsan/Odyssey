# appliquer_projet.py : applique les DÉCISIONS prises par Issouf avec les boutons du site principal « Odyssey »
# (onglet Feuille de route ; collection « notes », slug 799ac189-9139-4dc7-903a-2b4129eb99a0).
#   - étapes (cle « etape ») : monter, descendre, mettre en pause, faire maintenant → ordre dans docs/OBJECTIF_V1.md ;
#   - idées (cle « idee ») : à faire (va dans les étapes), plus tard, non, maquettes → marquées dans docs/OBJECTIF_V1.md ;
#   - objectifs (cle « objectif », 10/12) : Issouf valide → « ✅ » dans « ### Objectifs de la version » (Claude ne le met jamais lui-même) ;
#   - suites de discussion (« suite_lu: false », bloc outils/repondre.py) : listées pour que Claude réponde ;
#   - accès (« acces-<prénom> »), mise à jour des testeurs (« maj-testeurs ») : listés pour Claude.
#     (Le bouton « Passer à la version » a été retiré le 10/12 : c'est Claude qui propose de passer, dans le chat.)
#   - RÉPONDRE : en traitant une note, Claude écrit dans le même document « reponse » (texte) et « reponse_date »
#     (« 10/12 19:40 ») en plus de « lu: true » : le site la montre sous la note, avec une pastille « nouvelle réponse ».
# Utilisation, à chaque séance :
#   1. Claude lit les notes non lues (db_list) et les enregistre dans un fichier JSON : liste de {"id": ..., "data": {...}}.
#   2. python outils/appliquer_projet.py --essai notes.json   → montre ce qui changerait, sans rien écrire ;
#   3. python outils/appliquer_projet.py notes.json           → écrit docs/OBJECTIF_V1.md (même format, mêmes fins de ligne) ;
#   4. Claude fait la liste « À FAIRE PAR CLAUDE », met lu: true sur les notes (db_write), refait et republie le site.
import datetime                                    # La date du jour, si une note n'en a pas.
import difflib                                     # Montrer les changements en mode --essai.
import json                                        # Le fichier des notes.
import re                                          # Lire les lignes de la liste.
import sys                                         # Les mots tapés après la commande.
from pathlib import Path                           # Les chemins.
sys.path.insert(0, str(Path(__file__).resolve().parent))
from fabriquer_suivi import MARQUES, RE_MARQUE, cle, texte_pour_cle   # Les mêmes clés et marques que le site (blocs communs).

RACINE = Path(__file__).resolve().parent.parent    # Le dossier du projet.
OBJECTIF = RACINE / "docs" / "OBJECTIF_V1.md"      # Le fichier où sont les étapes et les idées.
TITRE_ETAPES = "## ⏭️ PROCHAINES ÉTAPES"            # Le début de la partie des étapes.
TITRE_IDEES = "## 💡 IDÉES"                         # Le début de la partie des idées.
RE_ELEMENT = re.compile(r"^(?:- |(\d+)\. )")       # Une ligne d'élément : « - » ou « 12. » collé à gauche.
NOMS = {"monter": "⬆ monter", "descendre": "⬇ descendre", "pause": "⏸️ mettre en pause", "maintenant": "▶ faire maintenant",
        "afaire": "✅ à faire", "plustard": "⏸️ plus tard", "non": "❌ non", "maquettes": "🎨 faire des maquettes"}   # Pour l'affichage.


# Découpe une partie du fichier en morceaux : ["fixe", ligne] ou ["el", numéro, [lignes de l'élément]].
# Un élément = sa ligne « - » ou « N. » et ses sous-lignes en retrait qui suivent (une ligne vide le ferme).
def decouper(lignes: list, titre: str) -> tuple:
    debut = next(i for i, l in enumerate(lignes) if l.startswith(titre))          # La ligne du titre de la partie.
    fin = next((i for i in range(debut + 1, len(lignes)) if lignes[i].startswith("## ")), len(lignes))   # Le titre suivant.
    morceaux, ouvert = [], False                   # Les morceaux, et « un élément est en cours ».
    for ligne in lignes[debut + 1:fin]:
        m = RE_ELEMENT.match(ligne)                # Nouvel élément ?
        if m:
            morceaux.append(["el", m.group(1) or "", [ligne]])                     # Son numéro (vide pour « - ») et sa ligne.
            ouvert = True
        elif ouvert and ligne.startswith((" ", "\t")) and ligne.strip():
            morceaux[-1][2].append(ligne)          # Sous-ligne de l'élément en cours.
        else:
            morceaux.append(["fixe", ligne])        # Ligne qui ne bouge pas (titre, citation, ligne vide).
            ouvert = False
    return debut, fin, morceaux


# Remet les morceaux à la place de la partie.
def recoller(lignes: list, debut: int, fin: int, morceaux: list) -> list:
    rang = 0                                       # Le numéro de l'étape (14/12 : toujours 1, 2, 3… dans l'ordre).
    for m in morceaux:
        if m[0] == "el" and m[1]:                  # Un élément numéroté (les idées n'ont pas de numéro).
            rang += 1
            m[1], m[2][0] = str(rang), re.sub(r"^\d+\.", f"{rang}.", m[2][0])
    plat = [l for m in morceaux for l in (m[2] if m[0] == "el" else [m[1]])]       # Toutes les lignes, dans l'ordre.
    return lignes[:debut + 1] + plat + lignes[fin:]


# Le texte d'un élément comme le site le lit (sans « - » ni « N. »), pour calculer sa clé.
def texte_el(morceau: list) -> str:
    return "\n".join([RE_ELEMENT.sub("", morceau[2][0], count=1)] + morceau[2][1:])


# La place de l'élément visé par une note : d'abord par sa clé (celle du site), sinon par son texte exact.
def trouver(morceaux: list, prefixe: str, note: dict):
    for i, m in enumerate(morceaux):
        if m[0] == "el" and cle(prefixe, texte_pour_cle(texte_el(m))) == note.get("element"):
            return i                               # Trouvé par la clé.
    voulu = cle(prefixe, texte_pour_cle(note.get("quoi", "")))   # La clé recalculée depuis le texte exact envoyé.
    for i, m in enumerate(morceaux):
        if m[0] == "el" and cle(prefixe, texte_pour_cle(texte_el(m))) == voulu:
            return i                               # Trouvé par le texte.
    return None                                    # Introuvable (élément changé ou déjà déplacé à la main).


# Pose une marque de décision (« ⏸️ **En pause** (10/12) : ») au début d'un élément, à la place d'une ancienne.
def marquer(morceau: list, sorte, date: str) -> None:
    ligne = morceau[2][0]
    tete = RE_ELEMENT.match(ligne).group(0)        # « - » ou « 12. ».
    reste = RE_MARQUE.sub("", ligne[len(tete):])   # Le texte sans l'ancienne marque.
    morceau[2][0] = tete + (MARQUES[sorte] + f" ({date}) : " if sorte else "") + reste   # Sans sorte : la marque est retirée.


# Le titre court d'un élément, pour l'affichage (sa 1re ligne, sans gras, 70 lettres).
def court(morceau: list) -> str:
    return morceau[2][0].replace("**", "")[:70]


# Applique une décision sur une étape. Renvoie un texte de ce qui a été fait (ou None si introuvable).
def appliquer_etape(lignes: list, note: dict, date: str):
    debut, fin, morceaux = decouper(lignes, TITRE_ETAPES)
    i = trouver(morceaux, "etape", note)
    if i is None:
        return None, lignes
    places = [k for k, m in enumerate(morceaux) if m[0] == "el"]                   # Où sont les éléments (les autres lignes restent).
    ordre = [morceaux[k] for k in places]          # Les éléments, dans l'ordre.
    rang = places.index(i)                         # La place de l'étape visée parmi eux.
    el, action = ordre[rang], note.get("action")
    if action == "monter" and rang > 0:
        ordre[rang - 1], ordre[rang] = ordre[rang], ordre[rang - 1]                 # Échange avec celle du dessus.
    elif action == "descendre" and rang < len(ordre) - 1:
        ordre[rang + 1], ordre[rang] = ordre[rang], ordre[rang + 1]                 # Échange avec celle du dessous.
    elif action == "maintenant":
        marquer(el, None, date)                    # Plus en pause.
        ordre.insert(0, ordre.pop(rang))           # En premier.
    elif action == "pause":
        marquer(el, "pause", date)                 # Marquée « En pause ».
        ordre.append(ordre.pop(rang))              # En dernier.
    else:
        return f"étape {el[1]} : {NOMS.get(action, action)} (rien à changer : déjà au bout)", lignes
    for k, m in zip(places, ordre):
        morceaux[k] = m                            # Les éléments reprennent les places, dans le nouvel ordre.
    return f"étape {el[1]} « {court(el)} » : {NOMS[action]}", recoller(lignes, debut, fin, morceaux)


# Applique une décision sur une idée. Renvoie (ce qui a été fait, lignes) ; None si introuvable.
def appliquer_idee(lignes: list, note: dict, date: str):
    debut, fin, morceaux = decouper(lignes, TITRE_IDEES)
    i = trouver(morceaux, "idee", note)
    if i is None:
        return None, lignes
    el, action = morceaux[i], note.get("action")
    if action in ("plustard", "non", "maquettes"):
        marquer(el, action, date)                  # Marquée sur place.
        return f"idée « {court(el)} » : {NOMS[action]}", recoller(lignes, debut, fin, morceaux)
    if action != "afaire":
        return f"idée « {court(el)} » : action inconnue « {action} »", lignes
    del morceaux[i]                                # Retirée des idées…
    lignes = recoller(lignes, debut, fin, morceaux)
    debut, fin, etapes = decouper(lignes, TITRE_ETAPES)                             # … et ajoutée aux étapes, en dernier.
    num = max([int(m[1]) for m in etapes if m[0] == "el" and m[1]] or [0]) + 1      # Le numéro suivant.
    texte = RE_MARQUE.sub("", RE_ELEMENT.sub("", el[2][0], count=1))                # Sa 1re ligne, sans « - » ni marque.
    nouvelle = ["el", str(num), [f"{num}. ⬜ (idée choisie le {date}) {texte}"] + el[2][1:]]
    dernier = max([k for k, m in enumerate(etapes) if m[0] == "el" and not texte_el(m).startswith(MARQUES["pause"])] or [-1])   # Après la dernière étape (avant celles en pause).
    etapes.insert(dernier + 1, nouvelle)
    return f"idée « {court(el)} » : ✅ à faire → étape {num}", recoller(lignes, debut, fin, etapes)


# Lit le fichier des notes : liste de {id, data} (comme db_list), ou une note JSON par ligne.
def lire_notes(chemin: Path) -> list:
    brut = chemin.read_text(encoding="utf-8-sig")
    try:
        notes = json.loads(brut)                   # Une liste JSON.
    except json.JSONDecodeError:
        notes = [json.loads(l) for l in brut.splitlines() if l.strip().startswith("{")]   # Une note par ligne.
    notes = [n if "data" in n else {"id": n.get("id", "?"), "data": n} for n in notes]  # Toujours {id, data}.
    return sorted([n for n in notes if not n["data"].get("lu")], key=lambda n: n["data"].get("quand", 0))   # Non lues, dans l'ordre d'envoi.


# Met « ✅ » devant l'objectif validé par Issouf (partie « ### Objectifs de la version »). Renvoie le bilan, ou None si introuvable.
def appliquer_objectif(lignes: list, note: dict):
    voulu = note.get("quoi", "").strip()
    dans = False                                   # Vrai entre « ### Objectifs de la version » et le titre suivant.
    for i, l in enumerate(lignes):
        if l.startswith("#"):
            dans = l.startswith("### Objectifs de la version")
            continue
        m = re.match(r"^- (✅|🟡|🔨|⬜)\s*(.+)", l) if dans else None
        if m and m.group(2).replace("**", "").strip() == voulu:
            lignes[i] = l.replace(m.group(1), "✅", 1)   # Seul l'état change.
            return f"objectif validé par Issouf : ✅ {voulu[:70]}"
    return None


# Les discussions où Issouf a répondu (« suite_lu » faux) : [« id : son dernier message »].
def lire_suites(chemin: Path) -> list:
    brut = chemin.read_text(encoding="utf-8-sig")
    try:
        notes = json.loads(brut)
    except json.JSONDecodeError:
        notes = [json.loads(l) for l in brut.splitlines() if l.strip().startswith("{")]
    sortie = []
    for n in notes:
        d = n.get("data", n)
        if d.get("suite_lu") is False and d.get("suite"):
            m = d["suite"][-1]                     # Son dernier message.
            sortie.append(f"{n.get('id', '?')} : {('choix ' + m['choix'] + ' ; ') if m.get('choix') else ''}{m.get('texte', '')[:120]}")
    return sortie


# Le programme : lit les notes, applique, affiche le bilan ; écrit seulement sans --essai.
def main() -> None:
    sys.stdout.reconfigure(encoding="utf-8")      # Les signes (⬆, ✅…) dans la fenêtre de Windows.
    mots = sys.argv[1:]
    essai = "--essai" in mots                      # Montrer sans écrire.
    fichiers = [m for m in mots if not m.startswith("--")]
    if not fichiers:
        sys.exit("Utilisation : python outils/appliquer_projet.py [--essai] notes.json")
    notes = lire_notes(Path(fichiers[0]))
    suites = lire_suites(Path(fichiers[0]))         # Les réponses d'Issouf sous les réponses de Claude.
    brut = OBJECTIF.read_bytes().decode("utf-8")
    fin_ligne = "\r\n" if "\r\n" in brut else "\n"                                  # Garder les fins de ligne du fichier.
    lignes = brut.split(fin_ligne)
    fait, a_la_main, autres, vus = [], [], [], set()   # Ce qui a été appliqué, ce que Claude doit faire, les autres notes, les doublons.
    for n in notes:
        d = n["data"]
        c = d.get("cle", "")
        date = (d.get("date") or datetime.date.today().strftime("%d/%m"))[:5]        # « 10/12 ».
        mot = f" (mot d'Issouf : « {d['texte']} »)" if d.get("texte") else ""             # Le mot facultatif envoyé avec le bouton.
        if c == "objectif":
            bilan = appliquer_objectif(lignes, d)
            (fait if bilan else a_la_main).append((bilan or f"Objectif « {d.get('quoi', '')[:70]} » introuvable : le cocher ✅ à la main") + mot)
        elif c in ("etape", "idee"):
            bilan, lignes = (appliquer_etape if c == "etape" else appliquer_idee)(lignes, d, date)
            if bilan is None:
                a_la_main.append(f"{c} n° {d.get('numero')} « {d.get('quoi', '')[:70]} » : {NOMS.get(d.get('action'), d.get('action'))} → INTROUVABLE, à faire à la main{mot}")
            else:
                fait.append(bilan + mot)
                if d.get("action") == "maquettes":
                    a_la_main.append(f"Maquettes A/B/C sur le site des choix (fabriquer_choix.py) pour l'idée « {d.get('quoi', '')[:70]} »{mot}")
                if d.get("action") == "non":
                    a_la_main.append(f"Idée refusée « {d.get('quoi', '')[:70]} » : la ranger dans archives/ARCHIVES.md{mot}")
                if mot and d.get("action") not in ("maquettes", "non"):
                    a_la_main.append(f"Lire le mot d'Issouf sur {c} n° {d.get('numero')} :{mot}")
        elif c.startswith("acces-") and c not in vus:
            vus.add(c)
            qui = (d.get("prenom") or c[6:]).lower()
            a_la_main.append(f"Accès pour {qui.capitalize()} : python outils/acces.py fichier {qui} ; donner à Issouf le dossier outils/acces_fichiers/{qui}/{mot}")
        elif c == "maj-testeurs" and c not in vus:
            vus.add(c)
            a_la_main.append(f"Mise à jour des testeurs : sh outils/mettre_a_jour_stable.sh (tests réussis d'abord){mot}")
        elif c in vus:
            fait.append(f"{c} : en double (déjà compté)")
        else:
            autres.append(f"[{c}] {d.get('titre', '')} : {d.get('texte', '')[:100]}")   # Commentaires, ajouts : rangés comme d'habitude.
    print("=== ESSAI : rien n'est écrit ===" if essai else "=== docs/OBJECTIF_V1.md mis à jour ===")
    print(f"{len(notes)} note(s) non lue(s).")
    print("\nAPPLIQUÉ DANS docs/OBJECTIF_V1.md :" if fait else "\nRien à changer dans docs/OBJECTIF_V1.md.")
    for f in fait:
        print("  -", f)
    if a_la_main:
        print("\nÀ FAIRE PAR CLAUDE :")
        for f in a_la_main:
            print("  -", f)
    if autres:
        print("\nAUTRES NOTES (commentaires, ajouts : à ranger comme d'habitude) :")
        for f in autres:
            print("  -", f)
    if suites:
        print("\nRÉPONSES D'ISSOUF À TES RÉPONSES (bouton « Répondre ») : répondre en ajoutant {qui: 'claude', texte, date} à « suite »,")
        print("   vider « choix_proposes », mettre suite_lu: true (jamais lu: false) :")
        for f in suites:
            print("  -", f)
    print("\nENSUITE : ranger les décisions dans docs/DECISIONS.md ; sur chaque note (db_write) : lu: true,")
    print("   reponse (ta réponse, courte) et reponse_date (« jj/mm hh:mm ») : Issouf la voit sous sa note sur le site :")
    print("  ", ", ".join(n["id"] for n in notes) or "aucune")
    print("   puis python outils/fabriquer_suivi.py et republier outils/suivi_site/.")
    nouveau = fin_ligne.join(lignes)
    if essai:
        avant = brut.split(fin_ligne)              # Montrer les lignes changées (comme un petit diff).
        diff = list(difflib.unified_diff(avant, lignes, "avant", "après", n=0, lineterm=""))
        print("\nCHANGEMENTS QUI SERAIENT FAITS :" if diff else "\nAucun changement dans le fichier.")
        for l in diff[2:]:
            print("  ", l[:160])
    elif nouveau != brut:
        OBJECTIF.write_bytes(nouveau.encode("utf-8"))   # Même encodage et mêmes fins de ligne.


if __name__ == "__main__":
    main()
