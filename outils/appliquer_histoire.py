# appliquer_histoire.py : applique les changements envoyés depuis les onglets « Histoire » et « Carte ».
# Utilisation :
#   python outils/appliquer_histoire.py [--essai] notes.json
#   --essai montre ce qui changerait sans rien écrire dans histoire.json ni carte.json.
import copy                                                              # Pour copier les données sans partager de référence.
import json                                                              # Pour lire les notes et lire/écrire les fichiers JSON.
import sys                                                               # Pour lire les arguments et configurer la sortie UTF-8.
from pathlib import Path                                                 # Pour manipuler les chemins de fichiers.

RACINE = Path(__file__).resolve().parent.parent                          # Dossier racine du projet Odyssey.
HISTOIRE = RACINE / "outils" / "odyssey_donnees" / "histoire.json"       # Fichier officiel des données de l'histoire.
CARTE = RACINE / "outils" / "odyssey_donnees" / "carte.json"             # Fichier officiel des données de la carte.
CHAMPS_MISSION = {                                                       # Champs autorisés sur une mission.
    "type", "genre", "acte", "ordre", "titre", "lieu", "resume",
    "texte", "jeu", "personnages", "ennemis", "recompense", "apres",
    "choix", "source",
}
SORTES_MISSION = {"principale", "secondaire", "annexe"}                  # Sortes autorisées pour une mission.
ORDRE_PHASES = {"mission_ajoutee": 0, "mission_modifiee": 1, "mission_retiree": 2}  # Ordre d'application des ops histoire.

CHAMPS_LIEU = {                                                          # Champs autorisés sur un lieu de la carte.
    "nom", "x", "y", "region", "role", "details", "quartiers", "pnj", "remarque",
    "surnom",                                                            # Surnom affiché sous le nom du lieu.
}
CHAMPS_LIEU_BIBLE = {"nom", "role", "details", "quartiers", "pnj"}       # Champs de lieu qui demandent un report dans la bible.
CHAMPS_TRAIT = {"id", "genre", "mode", "de", "vers", "points"}           # Champs autorisés sur un trait de la carte.
GENRES_TRAIT = {"route", "riviere"}                                      # Genres autorisés pour un trait.
MODES_TRAIT = {"cases", "libre"}                                         # Modes autorisés pour un trait.
ORDRE_PHASES_CARTE = {                                                   # Ordre d'application des ops carte.
    "lieu_ajoute": 0, "lieu_modifie": 1, "lieu_retire": 2,
    "trait_ajoute": 3, "trait_retire": 4,
}


# Lit les notes depuis un fichier JSON (liste de {id, data} ou une note par ligne) et garde les notes non lues pour une clé.
def lire_notes(chemin: Path, cle: str = "histoire-route") -> list:
    brut = chemin.read_text(encoding="utf-8-sig")                        # Lit le fichier en acceptant un éventuel BOM UTF-8.
    try:                                                                 # Essaie de lire une liste JSON classique.
        notes = json.loads(brut)                                         # Analyse le tableau JSON complet.
    except json.JSONDecodeError:                                         # Sinon, lit une note JSON par ligne.
        notes = [json.loads(l) for l in brut.splitlines() if l.strip().startswith("{")]  # Parse chaque ligne non vide.
    normalisees = [n if "data" in n else {"id": n.get("id", "?"), "data": n} for n in notes]  # Uniformise au format {id, data}.
    a_traiter = [n for n in normalisees if not n["data"].get("lu") and n["data"].get("cle") == cle]  # Garde seulement la clé demandée non lue.
    return sorted(a_traiter, key=lambda n: n["data"].get("quand", 0))    # Trie dans l'ordre chronologique d'envoi.


# Compatibilité : lit les notes « histoire-route » non lues.
def lire_notes_histoire(chemin: Path) -> list:
    return lire_notes(chemin, "histoire-route")                          # Délègue à la lecture générique.


# Cherche un élément dans une liste de dictionnaires selon un champ identifiant.
def trouver_par(elements: list, champ: str, valeur: str):
    for elem in elements:                                                # Parcourt chaque élément de la liste.
        if elem.get(champ) == valeur:                                    # Compare le champ identifiant.
            return elem                                                  # Retourne l'élément trouvé.
    return None                                                          # Retourne None si absent.


# Cherche une mission par sa clé dans la liste des missions.
def trouver_mission(missions: list, cle: str):
    return trouver_par(missions, "cle", cle)                             # Cherche par le champ « cle ».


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


# Applique une opération unique sur les données de la carte et remplit le bilan.
def appliquer_op_carte(donnees: dict, op: dict, bilan: dict) -> None:
    type_op = op.get("type")                                             # Récupère le type de l'opération.
    dit = op.get("dit") or ""                                            # Phrase lisible éventuelle pour Claude.
    lieux = donnees.setdefault("lieux", [])                              # Liste modifiable des lieux.
    traits = donnees.setdefault("traits", [])                            # Liste modifiable des traits.
    lieux_connus = {l.get("id") for l in lieux if l.get("id")}           # Ensemble des identifiants de lieux existants.

    if type_op == "lieu_ajoute":                                         # Cas d'un nouveau lieu ajouté sur la carte.
        lieu = op.get("lieu")                                            # Récupère l'objet lieu complet.
        id_lieu = (lieu or {}).get("id") if isinstance(lieu, dict) else None  # Identifiant du nouveau lieu.
        libelle = dit or f"lieu_ajoute {id_lieu or '?'}"                 # Libellé de rapport.
        if not isinstance(lieu, dict) or not id_lieu:                    # Vérifie le format et la présence de l'id.
            bilan["refuses"].append(f"{libelle} → refusé : lieu ajouté invalide")  # Signale l'erreur.
            return                                                       # Arrête le traitement.
        if trouver_par(lieux, "id", id_lieu):                            # Refuse si l'id existe déjà.
            bilan["refuses"].append(f"{libelle} → refusé : id en double « {id_lieu} »")  # Signale le doublon.
            return                                                       # Arrête le traitement.
        for champ in lieu:                                               # Vérifie chaque champ du lieu.
            if champ != "id" and champ not in CHAMPS_LIEU:               # Refuse tout champ inconnu.
                bilan["refuses"].append(f"{libelle} → refusé : champ inconnu « {champ} »")  # Signale le champ inconnu.
                return                                                   # Arrête le traitement.
        for coord in ("x", "y"):                                         # Vérifie les coordonnées si présentes.
            val = lieu.get(coord)                                        # Récupère la coordonnée.
            if val is not None and (isinstance(val, bool) or not isinstance(val, (int, float))):  # Refuse un type non numérique.
                bilan["refuses"].append(f"{libelle} → refusé : coordonnée « {coord} » invalide")  # Signale l'erreur.
                return                                                   # Arrête le traitement.
        lieux.append(copy.deepcopy(lieu))                                # Ajoute la copie du lieu.
        bilan["fait"].append(libelle)                                    # Enregistre le succès.
        bilan["a_faire"].append(dit or f"Lieu ajouté : {lieu.get('nom', id_lieu)}")  # Toujours à reporter dans la bible.

    elif type_op == "lieu_modifie":                                      # Cas d'une modification d'un lieu existant.
        id_lieu = op.get("id")                                           # Identifiant du lieu visé.
        champs = op.get("champs")                                        # Dictionnaire des champs modifiés.
        libelle = dit or f"lieu_modifie {id_lieu or '?'}"                # Libellé de rapport.
        lieu = trouver_par(lieux, "id", id_lieu)                         # Cherche le lieu par son id.
        if not lieu:                                                     # Refuse si le lieu n'existe pas.
            bilan["refuses"].append(f"{libelle} → refusé : lieu inconnu « {id_lieu} »")  # Signale le lieu inconnu.
            return                                                       # Arrête le traitement.
        if not isinstance(champs, dict) or not champs:                   # Vérifie que champs est un dictionnaire non vide.
            bilan["refuses"].append(f"{libelle} → refusé : aucun champ à modifier")  # Signale l'absence de champs.
            return                                                       # Arrête le traitement.
        for champ, info in champs.items():                               # Valide tous les champs avant d'appliquer.
            if champ not in CHAMPS_LIEU:                                 # Refuse un champ inconnu.
                bilan["refuses"].append(f"{libelle} → refusé : champ inconnu « {champ} »")  # Signale le champ inconnu.
                return                                                   # Arrête le traitement.
            if not isinstance(info, dict) or "avant" not in info or "apres" not in info:  # Vérifie avant/apres.
                bilan["refuses"].append(f"{libelle} → refusé : format invalide pour « {champ} »")  # Signale le format invalide.
                return                                                   # Arrête le traitement.
            actuel = lieu.get(champ)                                     # Valeur actuelle dans carte.json.
            if actuel != info.get("avant"):                              # Refuse si « avant » ne correspond plus.
                bilan["refuses"].append(f"{libelle} → refusé : « {champ} » attendu « {info.get('avant')} », trouvé « {actuel} »")  # Signale le conflit.
                return                                                   # Arrête le traitement.
        for champ, info in champs.items():                               # Applique chaque champ validé.
            lieu[champ] = copy.deepcopy(info.get("apres"))               # Écrit la nouvelle valeur.
        bilan["fait"].append(libelle)                                    # Enregistre le succès.
        if any(c in CHAMPS_LIEU_BIBLE for c in champs):                  # Reporte dans la bible seulement pour nom/rôle/détails/quartiers/PNJ.
            bilan["a_faire"].append(dit or f"Lieu « {lieu.get('nom', id_lieu)} » modifié")  # Ajoute à « À FAIRE PAR CLAUDE ».

    elif type_op == "lieu_retire":                                       # Cas d'un lieu retiré de la carte.
        id_lieu = op.get("id")                                           # Identifiant du lieu à retirer.
        libelle = dit or f"lieu_retire {id_lieu or '?'}"                 # Libellé de rapport.
        lieu = trouver_par(lieux, "id", id_lieu)                         # Cherche le lieu par son id.
        if not lieu:                                                     # Refuse si le lieu n'existe pas.
            bilan["refuses"].append(f"{libelle} → refusé : lieu inconnu « {id_lieu} »")  # Signale le lieu inconnu.
            return                                                       # Arrête le traitement.
        donnees["lieux"] = [x for x in lieux if x.get("id") != id_lieu]  # Supprime le lieu.
        donnees["traits"] = [t for t in traits if t.get("de") != id_lieu and t.get("vers") != id_lieu]  # Supprime aussi les traits reliés.
        bilan["fait"].append(libelle)                                    # Enregistre le succès.
        bilan["a_faire"].append(dit or f"Lieu retiré : {lieu.get('nom', id_lieu)}")  # Toujours à reporter dans la bible.

    elif type_op == "trait_ajoute":                                      # Cas d'un nouveau trait (route ou rivière).
        trait = op.get("trait")                                          # Récupère l'objet trait complet.
        id_trait = (trait or {}).get("id") if isinstance(trait, dict) else None  # Identifiant du nouveau trait.
        libelle = dit or f"trait_ajoute {id_trait or '?'}"               # Libellé de rapport.
        if not isinstance(trait, dict) or not id_trait:                  # Vérifie le format et la présence de l'id.
            bilan["refuses"].append(f"{libelle} → refusé : trait ajouté invalide")  # Signale l'erreur.
            return                                                       # Arrête le traitement.
        if trouver_par(traits, "id", id_trait):                          # Refuse si l'id existe déjà.
            bilan["refuses"].append(f"{libelle} → refusé : id en double « {id_trait} »")  # Signale le doublon.
            return                                                       # Arrête le traitement.
        for champ in trait:                                              # Vérifie chaque champ du trait.
            if champ not in CHAMPS_TRAIT:                                # Refuse tout champ inconnu.
                bilan["refuses"].append(f"{libelle} → refusé : champ inconnu « {champ} »")  # Signale le champ inconnu.
                return                                                   # Arrête le traitement.
        if trait.get("genre") not in GENRES_TRAIT:                       # Refuse un genre inconnu.
            bilan["refuses"].append(f"{libelle} → refusé : genre inconnu « {trait.get('genre')} »")  # Signale le genre inconnu.
            return                                                       # Arrête le traitement.
        if trait.get("mode") not in MODES_TRAIT:                         # Refuse un mode inconnu.
            bilan["refuses"].append(f"{libelle} → refusé : mode inconnu « {trait.get('mode')} »")  # Signale le mode inconnu.
            return                                                       # Arrête le traitement.
        for bout in ("de", "vers"):                                      # Vérifie les extrémités si renseignées.
            ref = trait.get(bout, "")                                    # Identifiant du lieu relié.
            if ref and ref not in lieux_connus:                          # Refuse un lieu inexistant.
                bilan["refuses"].append(f"{libelle} → refusé : lieu inconnu « {ref} »")  # Signale le lieu inconnu.
                return                                                   # Arrête le traitement.
        traits.append(copy.deepcopy(trait))                              # Ajoute la copie du trait.
        bilan["fait"].append(libelle)                                    # Enregistre le succès (pas de report bible pour un trait).

    elif type_op == "trait_retire":                                      # Cas d'un trait retiré de la carte.
        id_trait = op.get("id")                                          # Identifiant du trait à retirer.
        libelle = dit or f"trait_retire {id_trait or '?'}"               # Libellé de rapport.
        if not trouver_par(traits, "id", id_trait):                      # Refuse si le trait n'existe pas.
            bilan["refuses"].append(f"{libelle} → refusé : trait inconnu « {id_trait} »")  # Signale le trait inconnu.
            return                                                       # Arrête le traitement.
        donnees["traits"] = [t for t in traits if t.get("id") != id_trait]  # Supprime le trait.
        bilan["fait"].append(libelle)                                    # Enregistre le succès (pas de report bible pour un trait).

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


# Applique toutes les notes « histoire-carte » sur les données de carte en mémoire et retourne le bilan.
def appliquer_notes_carte(donnees: dict, notes: list) -> dict:
    bilan = {"fait": [], "refuses": [], "a_faire": [], "ids": []}        # Initialise les listes de suivi.
    toutes_ops = []                                                      # Liste à plat de toutes les opérations.
    for n in notes:                                                      # Parcourt chaque note dans l'ordre chronologique.
        bilan["ids"].append(n.get("id", "?"))                            # Mémorise l'identifiant de la note traitée.
        for op in n.get("data", {}).get("ops") or []:                    # Parcourt chaque opération de la note.
            toutes_ops.append(op)                                        # Ajoute l'opération.
    toutes_ops.sort(key=lambda o: ORDRE_PHASES_CARTE.get(o.get("type"), 5))  # Trie dans l'ordre lieux puis traits.
    for op in toutes_ops:                                                # Applique chaque opération dans cet ordre.
        appliquer_op_carte(donnees, op, bilan)                           # Applique l'opération sur la carte.
    return bilan                                                         # Retourne le bilan complet.


# Lit les notes d'une clé, applique les changements sur le JSON cible et l'écrit sauf si essai=True.
def _appliquer_sur_fichier(chemin_notes: Path, chemin_cible: Path, cle: str, fn_appliquer, essai: bool = False) -> dict:
    notes = lire_notes(chemin_notes, cle)                                # Charge les notes non lues pour cette clé.
    brut = chemin_cible.read_bytes().decode("utf-8")                     # Lit le fichier JSON en conservant les fins de ligne.
    fin_ligne = "\r\n" if "\r\n" in brut else "\n"                       # Détecte le format de fin de ligne existant.
    donnees = json.loads(brut)                                           # Parse le JSON cible.
    avant = json.dumps(donnees, ensure_ascii=False, sort_keys=True)      # Empreinte avant pour savoir si le fichier change.
    bilan = fn_appliquer(donnees, notes)                                 # Applique toutes les opérations sur les données.
    apres = json.dumps(donnees, ensure_ascii=False, sort_keys=True)      # Empreinte après.
    if not essai and apres != avant:                                     # Écrit le fichier seulement s'il a changé.
        texte = json.dumps(donnees, ensure_ascii=False, indent="\t")     # Sérialise le JSON proprement avec tabulations.
        if brut.endswith(("\n", "\r\n")):                                # Conserve un saut de ligne final s'il était présent.
            texte += "\n"                                                # Ajoute le saut de ligne final.
        texte = texte.replace("\n", fin_ligne)                           # Restaure les fins de ligne d'origine.
        chemin_cible.write_bytes(texte.encode("utf-8"))                  # Écrit le fichier mis à jour.
    return bilan                                                         # Retourne le bilan pour l'affichage ou les tests.


# Lit les fichiers, applique les changements « histoire-route » et écrit histoire.json sauf si essai=True.
def appliquer_fichier(chemin_notes: Path, chemin_histoire: Path = HISTOIRE, essai: bool = False) -> dict:
    return _appliquer_sur_fichier(chemin_notes, chemin_histoire, "histoire-route", appliquer_notes, essai=essai)  # Applique sur histoire.json.


# Lit les fichiers, applique les changements « histoire-carte » et écrit carte.json sauf si essai=True.
def appliquer_fichier_carte(chemin_notes: Path, chemin_carte: Path = CARTE, essai: bool = False) -> dict:
    return _appliquer_sur_fichier(chemin_notes, chemin_carte, "histoire-carte", appliquer_notes_carte, essai=essai)  # Applique sur carte.json.


# Affiche le bilan d'application pour une clé de notes donnée.
def afficher_bilan(bilan: dict, chemin_cible: Path, cle: str, essai: bool) -> None:
    print("=== ESSAI : rien n'est écrit ===" if essai else f"=== {chemin_cible} mis à jour ===")  # Affiche l'en-tête.
    print(f"{len(bilan['ids'])} note(s) « {cle} » non lue(s).")          # Indique le nombre de notes traitées.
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


# Point d'entrée en ligne de commande : affiche le bilan en UTF-8.
def main() -> None:
    sys.stdout.reconfigure(encoding="utf-8")                             # Force la sortie UTF-8 sous Windows.
    mots = sys.argv[1:]                                                  # Récupère les arguments passés au script.
    essai = "--essai" in mots                                            # Active le mode simulation si --essai est présent.
    fichiers = [m for m in mots if not m.startswith("--")]               # Récupère le chemin du fichier de notes.
    if not fichiers:                                                     # Vérifie qu'un fichier de notes a été fourni.
        sys.exit("Utilisation : python outils/appliquer_histoire.py [--essai] fichier.json")  # Affiche l'aide et quitte.
    chemin_notes = Path(fichiers[0])                                     # Chemin vers le fichier de notes.
    notes_route = lire_notes(chemin_notes, "histoire-route")             # Vérifie la présence de notes histoire-route.
    notes_carte = lire_notes(chemin_notes, "histoire-carte")             # Vérifie la présence de notes histoire-carte.
    if notes_route or not notes_carte:                                   # Traite histoire-route si présent ou par défaut.
        bilan_route = appliquer_fichier(chemin_notes, HISTOIRE, essai=essai)  # Applique les notes histoire-route.
        afficher_bilan(bilan_route, HISTOIRE, "histoire-route", essai)   # Affiche le bilan histoire-route.
    if notes_carte:                                                      # Traite histoire-carte si des notes sont présentes.
        if notes_route:                                                  # Ajoute une ligne vide entre les deux bilans.
            print()                                                      # Sépare visuellement les deux sections.
        bilan_carte = appliquer_fichier_carte(chemin_notes, CARTE, essai=essai)  # Applique les notes histoire-carte.
        afficher_bilan(bilan_carte, CARTE, "histoire-carte", essai)      # Affiche le bilan histoire-carte.


if __name__ == "__main__":                                               # Lance main() uniquement en exécution directe.
    main()                                                               # Appelle la fonction principale.
