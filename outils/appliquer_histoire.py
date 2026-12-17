# appliquer_histoire.py : applique les changements envoyés depuis l'onglet « Histoire » (La route de l'histoire).
# Utilisation :
#   python outils/appliquer_histoire.py [--essai] notes.json
#   --essai montre ce qui changerait sans rien écrire dans outils/odyssey_donnees/histoire.json.
import copy                                                              # Pour copier les missions sans partager de référence.
import json                                                              # Pour lire les notes et lire/écrire histoire.json.
import sys                                                               # Pour lire les arguments et configurer la sortie UTF-8.
from pathlib import Path                                                 # Pour manipuler les chemins de fichiers.

RACINE = Path(__file__).resolve().parent.parent                          # Dossier racine du projet Odyssey.
HISTOIRE = RACINE / "outils" / "odyssey_donnees" / "histoire.json"       # Fichier officiel des données de l'histoire.
CHAMPS_MISSION = {                                                       # Champs autorisés sur une mission.
    "type", "genre", "acte", "ordre", "titre", "lieu", "resume",
    "texte", "jeu", "personnages", "ennemis", "recompense", "apres",
    "choix", "source",
}
SORTES_MISSION = {"principale", "secondaire", "annexe"}                  # Sortes autorisées pour une mission.
ORDRE_PHASES = {"mission_ajoutee": 0, "mission_modifiee": 1, "mission_retiree": 2}  # Ordre d'application des ops.


# Lit les notes depuis un fichier JSON (liste de {id, data} ou une note par ligne) et garde les notes « histoire-route » non lues.
def lire_notes_histoire(chemin: Path) -> list:
    brut = chemin.read_text(encoding="utf-8-sig")                        # Lit le fichier en acceptant un éventuel BOM UTF-8.
    try:                                                                 # Essaie de lire une liste JSON classique.
        notes = json.loads(brut)                                         # Analyse le tableau JSON complet.
    except json.JSONDecodeError:                                         # Sinon, lit une note JSON par ligne.
        notes = [json.loads(l) for l in brut.splitlines() if l.strip().startswith("{")]  # Parse chaque ligne non vide.
    normalisees = [n if "data" in n else {"id": n.get("id", "?"), "data": n} for n in notes]  # Uniformise au format {id, data}.
    a_traiter = [n for n in normalisees if not n["data"].get("lu") and n["data"].get("cle") == "histoire-route"]  # Garde seulement « histoire-route » non lues.
    return sorted(a_traiter, key=lambda n: n["data"].get("quand", 0))    # Trie dans l'ordre chronologique d'envoi.


# Cherche une mission par sa clé dans la liste des missions.
def trouver_mission(missions: list, cle: str):
    for m in missions:                                                   # Parcourt chaque mission.
        if m.get("cle") == cle:                                          # Compare la clé de la mission.
            return m                                                     # Retourne la mission trouvée.
    return None                                                          # Retourne None si la clé est absente.


# Vérifie qu'il n'y a ni « apres » inconnu ni boucle dans les missions. Retourne une liste d'erreurs (vide si tout est bon).
def verifier_coherence(donnees: dict) -> list:
    erreurs = []                                                         # Liste des anomalies détectées.
    missions = donnees.get("missions", [])                               # Liste des missions actuelles.
    par_cle = {m.get("cle"): m for m in missions if m.get("cle")}        # Index des clés présentes.
    for m in missions:                                                   # Vérifie que tous les « apres » existent.
        cle = m.get("cle", "?")                                          # Clé de la mission courante.
        for parent in m.get("apres") or []:                              # Parcourt chaque prérequis.
            if parent not in par_cle:                                    # Refuse si le prérequis est inconnu.
                erreurs.append(f"incohérence : « {cle} » dépend d'une mission inconnue « {parent} »")  # Signale l'erreur.
    etat_visite = {}                                                     # 0/absent = non vu, 1 = en cours, 2 = terminé.

    def a_cycle(cle_courante: str) -> bool:                              # Parcours en profondeur pour détecter une boucle.
        etat_visite[cle_courante] = 1                                    # Marque comme en cours d'exploration.
        mission = par_cle.get(cle_courante)                              # Récupère la mission.
        if mission:                                                      # Si la mission existe.
            for parent in mission.get("apres") or []:                    # Parcourt ses parents.
                if parent not in par_cle:                                # Ignore les inconnus déjà signalés.
                    continue                                             # Passe au parent suivant.
                if etat_visite.get(parent) == 1:                         # Si le parent est déjà en cours, c'est une boucle.
                    return True                                          # Boucle détectée.
                if etat_visite.get(parent, 0) == 0 and a_cycle(parent):  # Explore récursivement.
                    return True                                          # Boucle propagée.
        etat_visite[cle_courante] = 2                                    # Marque comme entièrement vérifiée.
        return False                                                     # Pas de cycle depuis ce nœud.

    for cle in par_cle:                                                  # Lance la vérification depuis chaque mission.
        if etat_visite.get(cle, 0) == 0 and a_cycle(cle):                # Si une boucle est trouvée.
            erreurs.append(f"incohérence : boucle détectée autour de « {cle} »")  # Signale la boucle.
            break                                                        # Une boucle suffit pour bloquer.
    return erreurs                                                       # Retourne la liste des erreurs.


# Applique une opération unique sur les données de l'histoire et remplit le bilan.
def appliquer_op(donnees: dict, op: dict, bilan: dict) -> None:
    type_op = op.get("type")                                             # Récupère le type de l'opération.
    dit = op.get("dit") or ""                                            # Phrase lisible éventuelle pour Claude.
    actes_connus = {a.get("cle") for a in donnees.get("actes", []) if a.get("cle")}   # Ensemble des clés d'actes valides.
    lieux_connus = {l.get("cle") for l in donnees.get("lieux", []) if l.get("cle")}   # Ensemble des clés de lieux valides.
    missions = donnees.setdefault("missions", [])                        # Liste modifiable des missions.

    if type_op == "mission_ajoutee":                                     # Cas d'une nouvelle mission ajoutée.
        mission = op.get("mission")                                      # Récupère l'objet mission complet.
        cle = (mission or {}).get("cle") if isinstance(mission, dict) else None  # Clé de la nouvelle mission.
        libelle = dit or f"mission_ajoutee {cle or '?'}"                 # Libellé de rapport.
        if not isinstance(mission, dict) or not cle:                     # Vérifie le format et la présence de la clé.
            bilan["refuses"].append(f"{libelle} → refusé : mission ajoutée invalide")  # Signale l'erreur.
            return                                                       # Arrête le traitement.
        if trouver_mission(missions, cle):                               # Refuse si la clé existe déjà.
            bilan["refuses"].append(f"{libelle} → refusé : clé en double « {cle} »")  # Signale le doublon.
            return                                                       # Arrête le traitement.
        for champ in mission:                                            # Vérifie chaque champ de la mission.
            if champ != "cle" and champ not in CHAMPS_MISSION:           # Refuse tout champ inconnu.
                bilan["refuses"].append(f"{libelle} → refusé : champ inconnu « {champ} »")  # Signale le champ inconnu.
                return                                                   # Arrête le traitement.
        if mission.get("acte") not in actes_connus:                      # Refuse un acte inconnu.
            bilan["refuses"].append(f"{libelle} → refusé : acte inconnu « {mission.get('acte')} »")  # Signale l'acte inconnu.
            return                                                       # Arrête le traitement.
        lieu = mission.get("lieu", "")                                   # Récupère le lieu éventuel.
        if lieu and lieu not in lieux_connus:                            # Refuse un lieu non vide inconnu.
            bilan["refuses"].append(f"{libelle} → refusé : lieu inconnu « {lieu} »")  # Signale le lieu inconnu.
            return                                                       # Arrête le traitement.
        if mission.get("type") not in SORTES_MISSION:                    # Refuse une sorte inconnue.
            bilan["refuses"].append(f"{libelle} → refusé : sorte inconnue « {mission.get('type')} »")  # Signale la sorte inconnue.
            return                                                       # Arrête le traitement.
        missions.append(copy.deepcopy(mission))                          # Ajoute la copie de la mission.
        bilan["fait"].append(libelle)                                    # Enregistre le succès.
        if dit:                                                          # Si une phrase pour Claude existe.
            bilan["a_faire"].append(dit)                                 # Ajoute à « À FAIRE PAR CLAUDE ».

    elif type_op == "mission_modifiee":                                  # Cas d'une modification de mission existante.
        cle = op.get("cle")                                              # Clé de la mission visée.
        champs = op.get("champs")                                        # Dictionnaire des champs modifiés.
        libelle = dit or f"mission_modifiee {cle or '?'}"                # Libellé de rapport.
        m = trouver_mission(missions, cle)                               # Cherche la mission par sa clé.
        if not m:                                                        # Refuse si la mission n'existe pas.
            bilan["refuses"].append(f"{libelle} → refusé : mission inconnue « {cle} »")  # Signale la mission inconnue.
            return                                                       # Arrête le traitement.
        if not isinstance(champs, dict) or not champs:                   # Vérifie que champs est un dictionnaire non vide.
            bilan["refuses"].append(f"{libelle} → refusé : aucun champ à modifier")  # Signale l'absence de champs.
            return                                                       # Arrête le traitement.
        for champ, info in champs.items():                               # Valide tous les champs avant d'appliquer.
            if champ not in CHAMPS_MISSION:                              # Refuse un champ inconnu.
                bilan["refuses"].append(f"{libelle} → refusé : champ inconnu « {champ} »")  # Signale le champ inconnu.
                return                                                   # Arrête le traitement.
            if not isinstance(info, dict) or "avant" not in info or "apres" not in info:  # Vérifie avant/apres.
                bilan["refuses"].append(f"{libelle} → refusé : format invalide pour « {champ} »")  # Signale le format invalide.
                return                                                   # Arrête le traitement.
            apres = info.get("apres")                                    # Nouvelle valeur demandée.
            if champ == "acte" and apres not in actes_connus:            # Refuse un acte inconnu.
                bilan["refuses"].append(f"{libelle} → refusé : acte inconnu « {apres} »")  # Signale l'acte inconnu.
                return                                                   # Arrête le traitement.
            if champ == "lieu" and apres and apres not in lieux_connus:  # Refuse un lieu non vide inconnu.
                bilan["refuses"].append(f"{libelle} → refusé : lieu inconnu « {apres} »")  # Signale le lieu inconnu.
                return                                                   # Arrête le traitement.
            if champ == "type" and apres not in SORTES_MISSION:          # Refuse une sorte inconnue.
                bilan["refuses"].append(f"{libelle} → refusé : sorte inconnue « {apres} »")  # Signale la sorte inconnue.
                return                                                   # Arrête le traitement.
            actuel = m.get(champ)                                        # Valeur actuelle dans histoire.json.
            if actuel != info.get("avant"):                              # Refuse si « avant » ne correspond plus.
                bilan["refuses"].append(f"{libelle} → refusé : « {champ} » attendu « {info.get('avant')} », trouvé « {actuel} »")  # Signale le conflit.
                return                                                   # Arrête le traitement.
        for champ, info in champs.items():                               # Applique chaque champ validé.
            m[champ] = copy.deepcopy(info.get("apres"))                  # Écrit la nouvelle valeur.
        bilan["fait"].append(libelle if dit else f"{cle} : ordre/chaîne mis à jour")  # Enregistre le succès.
        if dit:                                                          # Si une phrase non vide pour Claude existe.
            bilan["a_faire"].append(dit)                                 # Ajoute à « À FAIRE PAR CLAUDE ».

    elif type_op == "mission_retiree":                                   # Cas d'une mission retirée.
        cle = op.get("cle")                                              # Clé de la mission à retirer.
        libelle = dit or f"mission_retiree {cle or '?'}"                 # Libellé de rapport.
        m = trouver_mission(missions, cle)                               # Cherche la mission par sa clé.
        if not m:                                                        # Refuse si la mission n'existe pas.
            bilan["refuses"].append(f"{libelle} → refusé : mission inconnue « {cle} »")  # Signale la mission inconnue.
            return                                                       # Arrête le traitement.
        donnees["missions"] = [x for x in missions if x.get("cle") != cle]  # Supprime la mission.
        for autre in donnees["missions"]:                                # Parcourt les missions restantes.
            if isinstance(autre.get("apres"), list):                     # Si elle a des prérequis.
                autre["apres"] = [p for p in autre["apres"] if p != cle]  # Enlève la mission retirée des « apres ».
        bilan["fait"].append(libelle)                                    # Enregistre le succès.
        if dit:                                                          # Si une phrase pour Claude existe.
            bilan["a_faire"].append(dit)                                 # Ajoute à « À FAIRE PAR CLAUDE ».

    else:                                                                # Type d'opération inconnu.
        libelle = dit or f"opération « {type_op} »"                      # Libellé de rapport.
        bilan["refuses"].append(f"{libelle} → refusé : type d'opération inconnu « {type_op} »")  # Signale le type inconnu.


# Applique toutes les notes « histoire-route » sur les données en mémoire et retourne le bilan.
def appliquer_notes(donnees: dict, notes: list) -> dict:
    bilan = {"fait": [], "refuses": [], "a_faire": [], "ids": []}        # Initialise les listes de suivi.
    sauvegarde_missions = copy.deepcopy(donnees.get("missions", []))     # Sauvegarde avant modification en cas d'incohérence.
    toutes_ops = []                                                      # Liste à plat de toutes les opérations.
    for n in notes:                                                      # Parcourt chaque note dans l'ordre chronologique.
        bilan["ids"].append(n.get("id", "?"))                            # Mémorise l'identifiant de la note traitée.
        for op in n.get("data", {}).get("ops") or []:                    # Parcourt chaque opération de la note.
            toutes_ops.append(op)                                        # Ajoute l'opération.
    toutes_ops.sort(key=lambda o: ORDRE_PHASES.get(o.get("type"), 3))    # Trie : ajoutées, puis modifiées, puis retirées.
    for op in toutes_ops:                                                # Applique chaque opération dans cet ordre.
        appliquer_op(donnees, op, bilan)                                 # Applique l'opération sur les données.
    erreurs_coherence = verifier_coherence(donnees)                      # Vérifie l'absence de boucle et d'« apres » inconnu.
    if erreurs_coherence:                                                # Si une incohérence est détectée à la fin.
        donnees["missions"] = sauvegarde_missions                        # Restaure l'état de départ pour ne rien écrire.
        bilan["fait"] = []                                               # Annule les succès rapportés.
        bilan["a_faire"] = []                                            # Annule la liste à faire.
        bilan["refuses"].extend(erreurs_coherence)                       # Ajoute les erreurs de cohérence dans REFUSÉ.
    return bilan                                                         # Retourne le bilan complet.


# Lit les fichiers, applique les changements et écrit histoire.json sauf si essai=True ou incohérence.
def appliquer_fichier(chemin_notes: Path, chemin_histoire: Path = HISTOIRE, essai: bool = False) -> dict:
    notes = lire_notes_histoire(chemin_notes)                            # Charge les notes « histoire-route » non lues.
    brut = chemin_histoire.read_bytes().decode("utf-8")                  # Lit histoire.json en conservant les fins de ligne.
    fin_ligne = "\r\n" if "\r\n" in brut else "\n"                       # Détecte le format de fin de ligne existant.
    donnees = json.loads(brut)                                           # Parse le JSON de l'histoire.
    avant = json.dumps(donnees, ensure_ascii=False, sort_keys=True)      # Empreinte avant pour savoir si le fichier change.
    bilan = appliquer_notes(donnees, notes)                              # Applique toutes les opérations sur les données.
    apres = json.dumps(donnees, ensure_ascii=False, sort_keys=True)      # Empreinte après.
    if not essai and apres != avant:                                     # Écrit histoire.json seulement s'il a changé.
        texte = json.dumps(donnees, ensure_ascii=False, indent="\t")     # Sérialise le JSON proprement avec tabulations.
        if brut.endswith(("\n", "\r\n")):                                # Conserve un saut de ligne final s'il était présent.
            texte += "\n"                                                # Ajoute le saut de ligne final.
        texte = texte.replace("\n", fin_ligne)                           # Restaure les fins de ligne d'origine.
        chemin_histoire.write_bytes(texte.encode("utf-8"))               # Écrit le fichier histoire.json mis à jour.
    return bilan                                                         # Retourne le bilan pour l'affichage ou les tests.


# Point d'entrée en ligne de commande : affiche le bilan en UTF-8.
def main() -> None:
    sys.stdout.reconfigure(encoding="utf-8")                             # Force la sortie UTF-8 sous Windows.
    mots = sys.argv[1:]                                                  # Récupère les arguments passés au script.
    essai = "--essai" in mots                                            # Active le mode simulation si --essai est présent.
    fichiers = [m for m in mots if not m.startswith("--")]               # Récupère le chemin du fichier de notes.
    if not fichiers:                                                     # Vérifie qu'un fichier de notes a été fourni.
        sys.exit("Utilisation : python outils/appliquer_histoire.py [--essai] fichier.json")  # Affiche l'aide et quitte.
    bilan = appliquer_fichier(Path(fichiers[0]), HISTOIRE, essai=essai)  # Exécute l'application des notes.
    print("=== ESSAI : rien n'est écrit ===" if essai else f"=== {HISTOIRE} mis à jour ===")  # Affiche l'en-tête.
    print(f"{len(bilan['ids'])} note(s) « histoire-route » non lue(s).")  # Indique le nombre de notes traitées.
    print("\nAPPLIQUÉ :" if bilan["fait"] else "\nRien appliqué.")       # Titre des changements appliqués.
    for ligne in bilan["fait"]:                                          # Parcourt chaque changement appliqué.
        print("  -", ligne)                                              # Affiche le changement.
    if bilan["refuses"]:                                                 # Affiche la section des refus si nécessaire.
        print("\nREFUSÉ :")                                              # Titre de la section.
        for ligne in bilan["refuses"]:                                   # Parcourt chaque opération refusée.
            print("  -", ligne)                                          # Affiche la raison du refus.
    if bilan["a_faire"]:                                                 # Affiche la liste des actions pour Claude.
        print("\nÀ FAIRE PAR CLAUDE (bible et jeu) :")                   # Titre de la section Claude.
        for ligne in bilan["a_faire"]:                                   # Parcourt chaque phrase « dit ».
            print("  -", ligne)                                          # Affiche la phrase.
    print("\nNotes traitées :", ", ".join(bilan["ids"]) or "aucune")     # Affiche les identifiants des notes traitées.


if __name__ == "__main__":                                               # Lance main() uniquement en exécution directe.
    main()                                                               # Appelle la fonction principale.
