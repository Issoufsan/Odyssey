# appliquer_quifait.py : applique les changements envoyés depuis l'onglet « Qui fait quoi ».
# Utilisation :
#   python outils/appliquer_quifait.py [--essai] notes.json
#   --essai montre ce qui changerait sans rien écrire dans outils/odyssey_donnees/qui_fait_quoi.json.
import json                                                              # Pour lire les notes et lire/écrire qui_fait_quoi.json.
import sys                                                               # Pour lire les arguments et configurer la sortie UTF-8.
from pathlib import Path                                                 # Pour manipuler les chemins de fichiers.

RACINE = Path(__file__).resolve().parent.parent                          # Dossier racine du projet Odyssey.
QUIFAIT = RACINE / "outils" / "odyssey_donnees" / "qui_fait_quoi.json"   # Fichier officiel du tableau Qui fait quoi.
CHAMPS_AUTORISES = {"qui", "remplacant"}                                 # Seuls champs modifiables sur une tâche.
MODES_AUTORISES = {"eco", "normal", "plein"}                             # Modes de travail acceptés pour la répartition.


# Lit les notes depuis un fichier JSON (liste de {id, data} ou une note par ligne) et garde les notes « qui-fait-quoi » non lues.
def lire_notes_quifait(chemin: Path) -> list:
    brut = chemin.read_text(encoding="utf-8-sig")                        # Lit le fichier en acceptant un éventuel BOM UTF-8.
    try:                                                                 # Essaie de lire une liste JSON classique.
        notes = json.loads(brut)                                         # Analyse le tableau JSON complet.
    except json.JSONDecodeError:                                         # Sinon, lit une note JSON par ligne.
        notes = [json.loads(l) for l in brut.splitlines() if l.strip().startswith("{")]  # Parse chaque ligne non vide.
    normalisees = [n if "data" in n else {"id": n.get("id", "?"), "data": n} for n in notes]  # Uniformise au format {id, data}.
    a_traiter = [n for n in normalisees if not n["data"].get("lu") and n["data"].get("cle") == "qui-fait-quoi"]  # Garde seulement « qui-fait-quoi » non lues.
    return sorted(a_traiter, key=lambda n: n["data"].get("quand", 0))    # Trie dans l'ordre chronologique d'envoi.


# Cherche une tâche par son identifiant dans la liste des tâches.
def trouver_tache(taches: list, id_tache: str):
    for t in taches:                                                     # Parcourt chaque tâche.
        if t.get("id") == id_tache:                                      # Compare l'identifiant de la tâche.
            return t                                                     # Retourne la tâche trouvée.
    return None                                                          # Retourne None si l'identifiant est absent.


# Applique une opération unique sur les données Qui fait quoi et remplit le bilan.
def appliquer_op(donnees: dict, op: dict, bilan: dict) -> None:
    type_op = op.get("type")                                             # Récupère le type de l'opération.
    id_tache = op.get("id")                                              # Récupère l'identifiant de la tâche visée.
    champ = op.get("champ")                                              # Récupère le nom du champ modifié.
    dit = op.get("dit") or f"{id_tache or '?'} : {champ or '?'}"         # Prépare un libellé lisible pour le rapport.

    if type_op != "quifait":                                             # Refuse tout type autre que quifait.
        bilan["refuses"].append(f"{dit} → refusé : type inconnu « {type_op} »")  # Signale le type inconnu.
        return                                                           # Arrête le traitement de cette opération.

    tache = trouver_tache(donnees.get("taches", []), id_tache)          # Cherche la tâche par son id.
    if not tache:                                                        # Refuse si la tâche n'existe pas.
        bilan["refuses"].append(f"{dit} → refusé : id inconnu « {id_tache} »")  # Signale l'id inconnu.
        return                                                           # Arrête le traitement.

    if champ not in CHAMPS_AUTORISES:                                    # Refuse si le champ n'est pas qui ou remplacant.
        bilan["refuses"].append(f"{dit} → refusé : champ inconnu « {champ} »")  # Signale le champ inconnu.
        return                                                           # Arrête le traitement.

    mode = op.get("mode") or "normal"                                    # Lit le mode ciblé (absent = normal comme avant).
    if mode not in MODES_AUTORISES:                                      # Refuse si le mode demandé est inconnu.
        bilan["refuses"].append(f"{dit} → refusé : mode inconnu « {mode} »")  # Signale le mode inconnu.
        return                                                           # Arrête le traitement.

    modeles_connus = {m.get("nom") for m in donnees.get("modeles", []) if m.get("nom")}  # Ensemble des noms de modèles autorisés.
    apres = op.get("apres")                                              # Récupère la nouvelle valeur demandée.
    if champ == "qui" and apres not in modeles_connus:                   # Pour qui, seul un modèle connu est accepté.
        bilan["refuses"].append(f"{dit} → refusé : modèle inconnu « {apres} »")  # Signale le modèle inconnu.
        return                                                           # Arrête le traitement.
    if champ == "remplacant" and apres != "aucun" and apres not in modeles_connus:  # Pour remplacant, aucun ou un modèle connu.
        bilan["refuses"].append(f"{dit} → refusé : remplaçant inconnu « {apres} »")  # Signale le remplaçant inconnu.
        return                                                           # Arrête le traitement.

    if mode == "normal":                                                 # En mode normal, on lit et modifie la tâche directement.
        cible = tache                                                    # La cible est l'objet tâche principal.
    else:                                                                # Pour eco ou plein, on vise le sous-objet du mode.
        modes = tache.setdefault("modes", {})                            # Garantit la présence du dictionnaire modes.
        cible = modes.setdefault(mode, {"qui": tache.get("qui"), "remplacant": tache.get("remplacant")})  # Récupère ou initialise le mode.

    actuel = cible.get(champ)                                            # Lit la valeur actuelle dans le mode ciblé.
    if actuel != op.get("avant"):                                        # Refuse si la valeur actuelle ne correspond plus à « avant ».
        bilan["refuses"].append(f"{dit} → refusé : attendu « {op.get('avant')} », trouvé « {actuel} »")  # Signale le conflit.
        return                                                           # Arrête le traitement.

    cible[champ] = apres                                                 # Applique la nouvelle valeur sur le mode ciblé.
    if champ == "qui" and cible.get("remplacant") == apres:              # Évite qu'un modèle soit son propre remplaçant.
        cible["remplacant"] = "aucun"                                    # Passe le remplaçant à aucun.
    bilan["fait"].append(dit)                                            # Enregistre le succès dans le bilan.


# Applique toutes les notes « qui-fait-quoi » sur les données en mémoire et retourne le bilan.
def appliquer_notes(donnees: dict, notes: list) -> dict:
    bilan = {"fait": [], "refuses": [], "ids": []}                       # Initialise les listes de suivi.
    for n in notes:                                                      # Parcourt chaque note dans l'ordre chronologique.
        bilan["ids"].append(n.get("id", "?"))                            # Mémorise l'identifiant de la note traitée.
        for op in n.get("data", {}).get("ops") or []:                    # Parcourt chaque opération de la note.
            appliquer_op(donnees, op, bilan)                             # Applique l'opération sur les données.
    return bilan                                                         # Retourne le bilan complet.


# Lit les fichiers, applique les changements et écrit qui_fait_quoi.json sauf si essai=True.
def appliquer_fichier(chemin_notes: Path, chemin_quifait: Path = QUIFAIT, essai: bool = False) -> dict:
    notes = lire_notes_quifait(chemin_notes)                             # Charge les notes « qui-fait-quoi » non lues.
    brut = chemin_quifait.read_bytes().decode("utf-8")                   # Lit qui_fait_quoi.json en conservant les fins de ligne.
    fin_ligne = "\r\n" if "\r\n" in brut else "\n"                       # Détecte le format de fin de ligne existant.
    donnees = json.loads(brut)                                           # Parse le JSON Qui fait quoi.
    avant = json.dumps(donnees, ensure_ascii=False, sort_keys=True)      # Empreinte avant pour savoir si le fichier change.
    bilan = appliquer_notes(donnees, notes)                              # Applique toutes les opérations sur les données.
    apres = json.dumps(donnees, ensure_ascii=False, sort_keys=True)      # Empreinte après.
    if not essai and apres != avant:                                     # Écrit qui_fait_quoi.json seulement s'il a changé.
        texte = json.dumps(donnees, ensure_ascii=False, indent=2)        # Sérialise le JSON proprement en UTF-8.
        if brut.endswith(("\n", "\r\n")):                                # Conserve un saut de ligne final s'il était présent.
            texte += "\n"                                                # Ajoute le saut de ligne final.
        texte = texte.replace("\n", fin_ligne)                           # Restaure les fins de ligne d'origine.
        chemin_quifait.write_bytes(texte.encode("utf-8"))                # Écrit le fichier qui_fait_quoi.json mis à jour.
    return bilan                                                         # Retourne le bilan pour l'affichage ou les tests.


# Point d'entrée en ligne de commande : affiche le bilan en UTF-8.
def main() -> None:
    sys.stdout.reconfigure(encoding="utf-8")                             # Force la sortie UTF-8 sous Windows.
    mots = sys.argv[1:]                                                  # Récupère les arguments passés au script.
    essai = "--essai" in mots                                            # Active le mode simulation si --essai est présent.
    fichiers = [m for m in mots if not m.startswith("--")]               # Récupère le chemin du fichier de notes.
    if not fichiers:                                                     # Vérifie qu'un fichier de notes a été fourni.
        sys.exit("Utilisation : python outils/appliquer_quifait.py [--essai] fichier.json")  # Affiche l'aide et quitte.
    bilan = appliquer_fichier(Path(fichiers[0]), QUIFAIT, essai=essai)   # Exécute l'application des notes.
    print("=== ESSAI : rien n'est écrit ===" if essai else f"=== {QUIFAIT} mis à jour ===")  # Affiche l'en-tête.
    print(f"{len(bilan['ids'])} note(s) « qui-fait-quoi » non lue(s).")  # Indique le nombre de notes traitées.
    print("\nAPPLIQUÉ :" if bilan["fait"] else "\nRien appliqué.")       # Titre des changements appliqués.
    for ligne in bilan["fait"]:                                          # Parcourt chaque changement appliqué.
        print("  -", ligne)                                              # Affiche le changement.
    if bilan["refuses"]:                                                 # Affiche la section des refus si nécessaire.
        print("\nREFUSÉ :")                                              # Titre de la section.
        for ligne in bilan["refuses"]:                                   # Parcourt chaque opération refusée.
            print("  -", ligne)                                          # Affiche la raison du refus.
    print("\nNotes traitées :", ", ".join(bilan["ids"]) or "aucune")     # Affiche les identifiants des notes traitées.


if __name__ == "__main__":                                               # Lance main() uniquement en exécution directe.
    main()                                                               # Appelle la fonction principale.
