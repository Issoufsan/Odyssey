# appliquer_histoire.py : applique les changements envoyés depuis les onglets « Histoire » et « Carte ».
# Utilisation :
#   python outils/appliquer_histoire.py [--essai] notes.json
#   --essai montre ce qui changerait sans rien écrire dans histoire.json ni carte.json.
import copy                                                              # Pour copier les données sans partager de référence.
import json                                                              # Pour lire les notes et lire/écrire les fichiers JSON.
import math                                                              # Pour vérifier que les coordonnées sont des nombres finis.
import re                                                                # Pour vérifier le format des couleurs hexadécimales #rrggbb.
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

CHAMPS_LIEU_TEXTE = {                                                    # Champs texte autorisés sur un lieu de la carte.
    "nom", "surnom", "region", "type", "lieu_parent", "etat_jeu",
    "role", "details", "remarque", "icone", "ambiance",
}
CHAMPS_LIEU_LISTE = {"quartiers", "pnj", "evenements", "missions", "a_faire"}       # Champs listes de textes autorisés sur un lieu.
CHAMPS_LIEU = CHAMPS_LIEU_TEXTE | CHAMPS_LIEU_LISTE | {                  # Ensemble complet des champs autorisés sur un lieu.
    "x", "y", "niveau", "visible_joueur", "taille", "danger",
}
CHAMPS_LIEU_BIBLE = {"nom", "role", "details", "quartiers", "pnj", "evenements", "missions", "a_faire"}       # Champs de lieu qui demandent un report dans la bible.
TYPES_LIEU_CONNUS = {                                                    # Catégories connues de lieux (couleurs et visibilité mode jeu).
    "capitale", "ville", "village", "foret", "montagne", "riviere",
    "source", "route", "pont", "camp", "champs", "marais",
    "donjon", "secret", "interieur", "lieu_dit", "inconnu",
}
TYPES_LIEU_VALIDES = TYPES_LIEU_CONNUS | {""}                            # Valeurs acceptées pour le champ « type » d'un lieu (vide = auto).
ETATS_JEU_LIEU = {"fait", "prevu", "secret"}                             # États d'avancement autorisés sur un lieu.
CHAMPS_TRAIT = {                                                         # Champs autorisés sur un trait de la carte.
    "id", "genre", "mode", "de", "vers", "points",
    "importance", "largeur", "distance",
}
GENRES_TRAIT = {"route", "riviere"}                                      # Genres autorisés pour un trait.
MODES_TRAIT = {"cases", "libre"}                                         # Modes autorisés pour un trait.
IMPORTANCES_TRAIT = {"grande", "chemin", "sentier"}                      # Paliers d'importance autorisés pour une route.
LARGEURS_RIVIERES = {"fine", "moyenne", "large", "fleuve"}               # Paliers de largeur autorisés pour une rivière (comme LARGEURS_RIVIERES).
CHAMPS_REGION = {"id", "nom", "type", "couleur", "points", "description"}  # Champs autorisés sur une région de la carte.
TYPES_REGION = {"terre", "eau"}                                          # Types autorisés pour une région.
MOTIF_COULEUR_HEX = re.compile(r"^#[0-9a-fA-F]{6}$")                     # Motif strict d'une couleur hexadécimale #rrggbb.
ORDRE_PHASES_CARTE = {                                                   # Ordre d'application des ops carte (retrait de trait avant ajout).
    "region_retiree": 0, "region_ajoutee": 1, "region_modifiee": 2,
    "contour_modifie": 3,
    "lieu_ajoute": 4, "lieu_modifie": 5,
    "trait_retire": 6, "lieu_retire": 7, "trait_ajoute": 8,
    "couleurs_types_modifiees": 9,
    "types_visibles_modifies": 10, "types_visibles_modifiees": 10,
    "decors_modifies": 11,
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


# Vérifie qu'une valeur est un nombre fini (entier ou flottant, hors booléen, NaN et infini).
def _est_nombre_fini(val) -> bool:
    return not isinstance(val, bool) and isinstance(val, (int, float)) and math.isfinite(val)  # Exclut bool, NaN et infinis.


# Vérifie qu'une valeur est une couleur hexadécimale au format #rrggbb.
def _est_couleur_hex(val) -> bool:
    return isinstance(val, str) and bool(MOTIF_COULEUR_HEX.fullmatch(val.strip()))  # Valide strictement #rrggbb.


# Vérifie qu'un sommet ou point de tracé possède deux coordonnées numériques finies ({x, y} ou [x, y]).
def _est_point_valide(pt) -> bool:
    if isinstance(pt, dict):                                             # Cas d'un point objet {x, y}.
        return _est_nombre_fini(pt.get("x")) and _est_nombre_fini(pt.get("y"))  # Vérifie x et y finis.
    if isinstance(pt, (list, tuple)) and len(pt) == 2:                   # Cas d'un point paire [x, y].
        return _est_nombre_fini(pt[0]) and _est_nombre_fini(pt[1])      # Vérifie les deux coordonnées finies.
    return False                                                         # Tout autre format est invalide.


# Vérifie qu'une valeur est une liste de chaînes de caractères.
def _est_liste_chaines(val) -> bool:
    return isinstance(val, list) and all(isinstance(x, str) for x in val)  # Chaque élément doit être une chaîne.


# Valide la valeur d'un champ de lieu et retourne un message d'erreur en français, ou None si valide.
def _valider_champ_lieu(champ: str, val):
    if champ in ("x", "y"):                                              # Cas des coordonnées du lieu.
        if not _est_nombre_fini(val):                                    # Exige un nombre fini.
            return f"coordonnée « {champ} » invalide"                    # Signale la coordonnée invalide.
    elif champ == "niveau":                                              # Cas du niveau d'affichage (1 à 4 ou null).
        if val is not None and (isinstance(val, bool) or not isinstance(val, int) or not 1 <= val <= 4):  # Entier 1..4 ou None.
            return f"niveau invalide « {val} »"                          # Signale le niveau invalide.
    elif champ in ("taille", "danger"):                                  # Cas des nombres facultatifs (dessin, danger).
        mini, maxi = (0.5, 2.5) if champ == "taille" else (1, 5)         # Limites de chaque nombre.
        if val is not None and (not _est_nombre_fini(val) or not mini <= val <= maxi):  # Vide ou dans les limites.
            return f"{champ} invalide « {val} »"                         # Signale le nombre invalide.
    elif champ == "visible_joueur":                                      # Cas de la visibilité sur la carte du joueur.
        if not isinstance(val, bool):                                    # Exige un booléen.
            return f"visible_joueur invalide « {val} »"                  # Signale la valeur invalide.
    elif champ == "etat_jeu":                                            # Cas de l'état d'avancement du lieu.
        if not isinstance(val, str) or val not in ETATS_JEU_LIEU:        # Exige fait, prevu ou secret.
            return f"état du jeu inconnu « {val} »"                      # Signale l'état inconnu.
    elif champ == "type":                                                # Cas du type explicite du lieu.
        if not isinstance(val, str) or val not in TYPES_LIEU_VALIDES:    # Exige un type connu ou chaîne vide.
            return f"type de lieu inconnu « {val} »"                     # Signale le type inconnu.
    elif champ in CHAMPS_LIEU_LISTE:                                     # Cas des listes (quartiers, pnj, evenements, missions).
        if not _est_liste_chaines(val):                                  # Exige une liste de chaînes.
            return f"liste invalide pour « {champ} »"                    # Signale la liste invalide.
    elif champ in CHAMPS_LIEU_TEXTE:                                     # Cas des champs texte simples.
        if val is not None and not isinstance(val, str):                 # Exige une chaîne de caractères.
            return f"texte invalide pour « {champ} »"                    # Signale la valeur invalide.
    return None                                                          # Champ valide.


# Valide un objet trait (route ou rivière) et retourne un message d'erreur en français, ou None si valide.
def _valider_trait(trait: dict, lieux_connus: set):
    for champ in trait:                                                  # Vérifie chaque champ présent sur le trait.
        if champ not in CHAMPS_TRAIT:                                    # Refuse tout champ inconnu.
            return f"champ inconnu « {champ} »"                          # Signale le champ inconnu.
    if trait.get("genre") not in GENRES_TRAIT:                           # Refuse un genre inconnu.
        return f"genre inconnu « {trait.get('genre')} »"                 # Signale le genre inconnu.
    if trait.get("mode") not in MODES_TRAIT:                             # Refuse un mode inconnu.
        return f"mode inconnu « {trait.get('mode')} »"                   # Signale le mode inconnu.
    for bout in ("de", "vers"):                                          # Vérifie les extrémités si renseignées.
        ref = trait.get(bout, "")                                        # Identifiant du lieu relié.
        if ref is not None and not isinstance(ref, str):                 # Refuse une référence non textuelle.
            return f"extrémité « {bout} » invalide"                      # Signale l'extrémité invalide.
        if ref and ref not in lieux_connus:                              # Refuse un lieu inexistant.
            return f"lieu inconnu « {ref} »"                             # Signale le lieu inconnu.
    if "points" in trait and trait["points"] is not None:                # Vérifie les points si renseignés.
        pts = trait["points"]                                            # Liste des points du tracé.
        if not isinstance(pts, list) or not all(_est_point_valide(p) for p in pts):  # Vérifie chaque point.
            return "points de tracé invalides"                           # Signale les points invalides.
    if "importance" in trait and trait["importance"] is not None:        # Vérifie l'importance si renseignée.
        imp = trait["importance"]                                        # Valeur d'importance.
        if not isinstance(imp, str) or imp not in IMPORTANCES_TRAIT:     # Exige grande, chemin ou sentier.
            return f"importance inconnue « {imp} »"                      # Signale l'importance invalide.
    if "largeur" in trait and trait["largeur"] is not None:              # Vérifie la largeur si renseignée.
        larg = trait["largeur"]                                          # Valeur de largeur.
        est_palier = isinstance(larg, str) and larg in LARGEURS_RIVIERES  # Palier parmi fine/moyenne/large/fleuve.
        est_nombre = _est_nombre_fini(larg) and larg > 0                 # Ou nombre fini strictement positif.
        if not (est_palier or est_nombre):                               # Refuse toute autre largeur.
            return f"largeur invalide « {larg} »"                        # Signale la largeur invalide.
    if "distance" in trait and trait["distance"] is not None:            # Vérifie la distance manuelle si renseignée.
        dist = trait["distance"]                                         # Distance en jours.
        if not (_est_nombre_fini(dist) and dist >= 0):                   # Exige un nombre fini positif ou nul.
            return f"distance invalide « {dist} »"                       # Signale la distance invalide.
    return None                                                          # Trait valide.


# Valide un objet région et retourne un message d'erreur en français, ou None si valide.
def _valider_region(region: dict):
    for champ in region:                                                 # Vérifie chaque champ de la région.
        if champ not in CHAMPS_REGION:                                   # Refuse tout champ inconnu.
            return f"champ inconnu « {champ} »"                          # Signale le champ inconnu.
    id_reg = region.get("id")                                            # Identifiant de la région.
    if not isinstance(id_reg, str) or not id_reg.strip():                # Exige un identifiant texte non vide.
        return "identifiant de région invalide"                          # Signale l'identifiant invalide.
    nom = region.get("nom")                                              # Nom de la région.
    if not isinstance(nom, str) or not nom.strip():                      # Exige un nom texte non vide.
        return "nom de région invalide"                                  # Signale le nom invalide.
    if "type" in region and region["type"] is not None:                  # Vérifie le type si présent.
        if not isinstance(region["type"], str) or region["type"] not in TYPES_REGION:  # Exige terre ou eau.
            return f"type de région inconnu « {region['type']} »"        # Signale le type inconnu.
    if "couleur" in region and region["couleur"] is not None:            # Vérifie la couleur si présente.
        if not _est_couleur_hex(region["couleur"]):                      # Exige le format #rrggbb.
            return f"couleur invalide « {region['couleur']} »"           # Signale la couleur invalide.
    if "points" in region:                                               # Vérifie les sommets si le champ est présent.
        pts = region["points"]                                           # Liste des sommets du polygone.
        if not isinstance(pts, list) or 0 < len(pts) < 3:                # Exige 0 point ou au moins 3 points.
            return "une région doit avoir 0 point ou au moins 3 points"   # Signale le nombre de points invalide.
        if not all(_est_point_valide(p) for p in pts):                   # Vérifie que chaque sommet a des coordonnées finies.
            return "coordonnées de sommet de région invalides"           # Signale les coordonnées invalides.
    if "description" in region and region["description"] is not None:    # Vérifie la description si présente.
        if not isinstance(region["description"], str):                   # Exige une chaîne de caractères.
            return "description de région invalide"                      # Signale la description invalide.
    return None                                                          # Région valide.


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
    regions = donnees.setdefault("regions", [])                          # Liste modifiable des régions.
    lieux = donnees.setdefault("lieux", [])                              # Liste modifiable des lieux.
    traits = donnees.setdefault("traits", [])                            # Liste modifiable des traits.
    lieux_connus = {l.get("id") for l in lieux if l.get("id")}           # Ensemble des identifiants de lieux existants.

    if type_op == "region_ajoutee":                                      # Cas d'une nouvelle région ajoutée sur la carte.
        region = op.get("region")                                        # Récupère l'objet région complet.
        id_region = (region or {}).get("id") if isinstance(region, dict) else None  # Identifiant de la nouvelle région.
        libelle = dit or f"region_ajoutee {id_region or '?'}"            # Libellé de rapport.
        if not isinstance(region, dict) or not id_region:                # Vérifie le format et la présence de l'id.
            bilan["refuses"].append(f"{libelle} → refusé : région ajoutée invalide")  # Signale l'erreur.
            return                                                       # Arrête le traitement.
        if trouver_par(regions, "id", id_region):                        # Refuse si l'id existe déjà.
            bilan["refuses"].append(f"{libelle} → refusé : id en double « {id_region} »")  # Signale le doublon.
            return                                                       # Arrête le traitement.
        erreur = _valider_region(region)                                 # Valide tous les champs de la région.
        if erreur:                                                       # Refuse en cas de champ invalide ou inconnu.
            bilan["refuses"].append(f"{libelle} → refusé : {erreur}")    # Signale l'erreur de validation.
            return                                                       # Arrête le traitement.
        regions.append(copy.deepcopy(region))                            # Ajoute la copie de la région.
        bilan["fait"].append(libelle)                                    # Enregistre le succès.
        if dit:                                                          # Si une phrase lisible est fournie.
            bilan["a_faire"].append(dit)                                 # Ajoute à « À FAIRE PAR CLAUDE ».

    elif type_op == "region_modifiee":                                   # Cas d'une modification d'une région existante.
        region = op.get("region")                                        # Récupère le nouvel état de la région.
        id_region = op.get("id") or ((region or {}).get("id") if isinstance(region, dict) else None)  # Identifiant ciblé.
        libelle = dit or f"region_modifiee {id_region or '?'}"           # Libellé de rapport.
        reg = trouver_par(regions, "id", id_region) if id_region else None  # Cherche la région existante par son id.
        if not reg:                                                      # Refuse si la région n'existe pas.
            bilan["refuses"].append(f"{libelle} → refusé : région inconnue « {id_region} »")  # Signale la région inconnue.
            return                                                       # Arrête le traitement.
        if not isinstance(region, dict):                                 # Vérifie que l'objet région est un dictionnaire.
            bilan["refuses"].append(f"{libelle} → refusé : région modifiée invalide")  # Signale le format invalide.
            return                                                       # Arrête le traitement.
        if "id" in region and region["id"] != id_region:                 # Refuse un changement incohérent d'identifiant.
            bilan["refuses"].append(f"{libelle} → refusé : identifiant de région différent « {region['id']} »")  # Signale l'incohérence.
            return                                                       # Arrête le traitement.
        a_valider = dict(region)                                         # Copie superficielle pour vérifier id et nom ensemble.
        a_valider.setdefault("id", id_region)                            # Garantit la présence de l'id pour la validation.
        erreur = _valider_region(a_valider)                              # Valide tous les champs envoyés.
        if erreur:                                                       # Refuse en cas de champ invalide ou inconnu.
            bilan["refuses"].append(f"{libelle} → refusé : {erreur}")    # Signale l'erreur de validation.
            return                                                       # Arrête le traitement.
        for champ, val in region.items():                                # Met à jour uniquement les champs envoyés (garde description, etc.).
            reg[champ] = copy.deepcopy(val)                              # Copie la nouvelle valeur en préservant les autres champs de carte.json.
        bilan["fait"].append(libelle)                                    # Enregistre le succès.
        if dit:                                                          # Si une phrase lisible est fournie.
            bilan["a_faire"].append(dit)                                 # Ajoute à « À FAIRE PAR CLAUDE ».

    elif type_op == "region_retiree":                                    # Cas d'une région retirée de la carte.
        id_region = op.get("id")                                         # Identifiant de la région à retirer.
        libelle = dit or f"region_retiree {id_region or '?'}"            # Libellé de rapport.
        if not id_region or not trouver_par(regions, "id", id_region):   # Refuse si la région n'existe pas.
            bilan["refuses"].append(f"{libelle} → refusé : région inconnue « {id_region} »")  # Signale la région inconnue.
            return                                                       # Arrête le traitement.
        donnees["regions"] = [r for r in regions if r.get("id") != id_region]  # Supprime la région.
        bilan["fait"].append(libelle)                                    # Enregistre le succès.
        if dit:                                                          # Si une phrase lisible est fournie.
            bilan["a_faire"].append(dit)                                 # Ajoute à « À FAIRE PAR CLAUDE ».

    elif type_op == "contour_modifie":                                   # Cas d'une modification du contour du monde.
        contour = op.get("contour")                                      # Liste des sommets du contour.
        libelle = dit or "contour_modifie"                               # Libellé de rapport.
        if not isinstance(contour, list) or len(contour) < 3 or not all(_est_point_valide(p) for p in contour):  # Exige >= 3 points finis.
            bilan["refuses"].append(f"{libelle} → refusé : contour invalide (au moins 3 points finis attendus)")  # Signale le contour invalide.
            return                                                       # Arrête le traitement.
        donnees["contour"] = copy.deepcopy(contour)                      # Enregistre les nouveaux sommets du contour.
        bilan["fait"].append(libelle)                                    # Enregistre le succès (pas de report bible pour le contour).

    elif type_op == "couleurs_types_modifiees":                          # Cas d'une modification des couleurs par type de lieu.
        couleurs = op.get("couleurs_types")                              # Table des couleurs par identifiant de type.
        libelle = dit or "couleurs_types_modifiees"                      # Libellé de rapport.
        if not isinstance(couleurs, dict) or not couleurs:               # Exige un dictionnaire non vide.
            bilan["refuses"].append(f"{libelle} → refusé : table de couleurs invalide")  # Signale l'erreur.
            return                                                       # Arrête le traitement.
        for tid, coul in couleurs.items():                               # Valide chaque entrée type -> couleur.
            if tid not in TYPES_LIEU_CONNUS:                             # Refuse un type de lieu inconnu.
                bilan["refuses"].append(f"{libelle} → refusé : type de lieu inconnu « {tid} »")  # Signale le type inconnu.
                return                                                   # Arrête le traitement.
            if not _est_couleur_hex(coul):                               # Refuse une couleur qui n'est pas #rrggbb.
                bilan["refuses"].append(f"{libelle} → refusé : couleur invalide « {coul} » pour « {tid} »")  # Signale la couleur invalide.
                return                                                   # Arrête le traitement.
        cible_coul = donnees.setdefault("couleurs_types", {})            # Récupère ou crée la table dans carte.json.
        for tid, coul in couleurs.items():                               # Met à jour chaque couleur en préservant d'éventuelles autres clés.
            cible_coul[tid] = coul.strip().lower()                       # Normalise la couleur en minuscules.
        bilan["fait"].append(libelle)                                    # Enregistre le succès.

    elif type_op in ("types_visibles_modifies", "types_visibles_modifiees"):  # Cas d'une modification de visibilité des types en mode jeu.
        visibles = op.get("types_visibles")                              # Table des booléens par identifiant de type.
        libelle = dit or "types_visibles_modifies"                       # Libellé de rapport.
        if not isinstance(visibles, dict) or not visibles:               # Exige un dictionnaire non vide.
            bilan["refuses"].append(f"{libelle} → refusé : table types_visibles invalide")  # Signale l'erreur.
            return                                                       # Arrête le traitement.
        for tid, vis in visibles.items():                                # Valide chaque entrée type -> booléen.
            if tid not in TYPES_LIEU_CONNUS:                             # Refuse un type de lieu inconnu.
                bilan["refuses"].append(f"{libelle} → refusé : type de lieu inconnu « {tid} »")  # Signale le type inconnu.
                return                                                   # Arrête le traitement.
            if not isinstance(vis, bool):                                # Exige un booléen strict.
                bilan["refuses"].append(f"{libelle} → refusé : visibilité invalide « {vis} » pour « {tid} »")  # Signale la valeur invalide.
                return                                                   # Arrête le traitement.
        cible_vis = donnees.setdefault("types_visibles", {})             # Récupère ou crée la table dans carte.json.
        for tid, vis in visibles.items():                                # Met à jour chaque type en préservant d'éventuelles autres clés.
            cible_vis[tid] = vis                                         # Enregistre le booléen.
        bilan["fait"].append(libelle)                                    # Enregistre le succès.

    elif type_op == "decors_modifies":                                   # Cas des décors posés (liste complète).
        decors = op.get("decors")                                        # Nouvelle liste de décors.
        libelle = dit or "decors_modifies"                               # Libellé de rapport.
        valides = isinstance(decors, list) and all(                      # Vérifie chaque décor : champs, textes et nombres.
            isinstance(o, dict) and set(o) <= {"id", "sorte", "x", "y", "taille", "texte"}  # Aucun champ inconnu.
            and all(isinstance(o.get(c), str) for c in ("id", "sorte", "texte")) and o["id"] and o["sorte"]  # Textes présents.
            and all(_est_nombre_fini(o.get(c)) for c in ("x", "y", "taille")) for o in decors)  # Nombres corrects.
        if not valides:                                                  # Refuse une liste mal formée.
            bilan["refuses"].append(f"{libelle} → refusé : liste de décors invalide")  # Signale l'erreur.
            return                                                       # Arrête le traitement.
        donnees["decors"] = copy.deepcopy(decors)                        # Remplace la liste des décors.
        bilan["fait"].append(libelle)                                    # Enregistre le succès.
        idees = [o["texte"] for o in decors if o["sorte"] == "idee" and o["texte"]]  # Idées écrites par Issouf.
        if idees:                                                        # S'il y en a.
            bilan["a_faire"].append("Idées posées sur la carte : " + " · ".join(idees))  # Claude doit les lire.

    elif type_op == "lieu_ajoute":                                       # Cas d'un nouveau lieu ajouté sur la carte.
        lieu = op.get("lieu")                                            # Récupère l'objet lieu complet.
        id_lieu = (lieu or {}).get("id") if isinstance(lieu, dict) else None  # Identifiant du nouveau lieu.
        libelle = dit or f"lieu_ajoute {id_lieu or '?'}"                 # Libellé de rapport.
        if not isinstance(lieu, dict) or not id_lieu:                    # Vérifie le format et la présence de l'id.
            bilan["refuses"].append(f"{libelle} → refusé : lieu ajouté invalide")  # Signale l'erreur.
            return                                                       # Arrête le traitement.
        if trouver_par(lieux, "id", id_lieu):                            # Refuse si l'id existe déjà.
            bilan["refuses"].append(f"{libelle} → refusé : id en double « {id_lieu} »")  # Signale le doublon.
            return                                                       # Arrête le traitement.
        for champ, val in lieu.items():                                  # Vérifie chaque champ du lieu.
            if champ == "id":                                            # L'identifiant a déjà été vérifié.
                continue                                                 # Passe au champ suivant.
            if champ not in CHAMPS_LIEU:                                 # Refuse tout champ inconnu.
                bilan["refuses"].append(f"{libelle} → refusé : champ inconnu « {champ} »")  # Signale le champ inconnu.
                return                                                   # Arrête le traitement.
            erreur = _valider_champ_lieu(champ, val)                     # Valide la valeur du champ.
            if erreur:                                                   # Refuse si la valeur est invalide.
                bilan["refuses"].append(f"{libelle} → refusé : {erreur}")  # Signale l'erreur de valeur.
                return                                                   # Arrête le traitement.
        lieux.append(copy.deepcopy(lieu))                                # Ajoute la copie du lieu.
        bilan["fait"].append(libelle)                                    # Enregistre le succès.
        bilan["a_faire"].append(dit or f"Lieu ajouté : {lieu.get('nom', id_lieu)}")  # Toujours à reporter dans la bible.

    elif type_op == "lieu_modifie":                                      # Cas d'une modification d'un lieu existant.
        id_lieu = op.get("id")                                           # Identifiant du lieu visé.
        champs = op.get("champs")                                        # Dictionnaire des champs modifiés.
        libelle = dit or f"lieu_modifie {id_lieu or '?'}"                # Libellé de rapport.
        lieu = trouver_par(lieux, "id", id_lieu) if id_lieu else None    # Cherche le lieu par son id.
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
            erreur = _valider_champ_lieu(champ, info.get("apres"))       # Valide la nouvelle valeur du champ.
            if erreur:                                                   # Refuse si la nouvelle valeur est invalide.
                bilan["refuses"].append(f"{libelle} → refusé : {erreur}")  # Signale l'erreur de valeur.
                return                                                   # Arrête le traitement.
            avant_attendu = info.get("avant")                            # Valeur attendue avant modification.
            if champ in lieu:                                            # Si le champ est déjà présent dans carte.json.
                actuel = lieu[champ]                                     # Lit la valeur actuelle exacte.
            elif avant_attendu is None:                                  # Si absent dans carte.json et avant vaut None.
                actuel = None                                            # Considère que cela correspond.
            elif champ in CHAMPS_LIEU_LISTE:                             # Si liste absente dans carte.json (ex. missions).
                actuel = []                                              # Valeur implicite normalisée par la page.
            elif champ in CHAMPS_LIEU_TEXTE:                             # Si texte optionnel absent dans carte.json.
                actuel = ""                                              # Valeur implicite normalisée par la page.
            else:                                                        # Autre champ absent.
                actuel = None                                            # Absent de carte.json.
            if actuel != avant_attendu:                                  # Refuse si « avant » ne correspond plus.
                bilan["refuses"].append(f"{libelle} → refusé : « {champ} » attendu « {avant_attendu} », trouvé « {actuel} »")  # Signale le conflit.
                return                                                   # Arrête le traitement.
        for champ, info in champs.items():                               # Applique chaque champ validé.
            lieu[champ] = copy.deepcopy(info.get("apres"))               # Écrit la nouvelle valeur.
        bilan["fait"].append(libelle)                                    # Enregistre le succès.
        if any(c in CHAMPS_LIEU_BIBLE for c in champs):                  # Reporte dans la bible seulement pour nom/rôle/détails/quartiers/PNJ.
            bilan["a_faire"].append(dit or f"Lieu « {lieu.get('nom', id_lieu)} » modifié")  # Ajoute à « À FAIRE PAR CLAUDE ».

    elif type_op == "lieu_retire":                                       # Cas d'un lieu retiré de la carte.
        id_lieu = op.get("id")                                           # Identifiant du lieu à retirer.
        libelle = dit or f"lieu_retire {id_lieu or '?'}"                 # Libellé de rapport.
        lieu = trouver_par(lieux, "id", id_lieu) if id_lieu else None    # Cherche le lieu par son id.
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
        erreur = _valider_trait(trait, lieux_connus)                     # Valide tous les champs du trait.
        if erreur:                                                       # Refuse en cas de champ invalide ou inconnu.
            bilan["refuses"].append(f"{libelle} → refusé : {erreur}")    # Signale l'erreur de validation.
            return                                                       # Arrête le traitement.
        traits.append(copy.deepcopy(trait))                              # Ajoute la copie du trait.
        bilan["fait"].append(libelle)                                    # Enregistre le succès (pas de report bible pour un trait).

    elif type_op == "trait_retire":                                      # Cas d'un trait retiré de la carte.
        id_trait = op.get("id")                                          # Identifiant du trait à retirer.
        libelle = dit or f"trait_retire {id_trait or '?'}"               # Libellé de rapport.
        if not id_trait or not trouver_par(traits, "id", id_trait):      # Refuse si le trait n'existe pas.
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
    toutes_ops.sort(key=lambda o: ORDRE_PHASES_CARTE.get(o.get("type"), 99))  # Trie : régions, contour, lieux, retraits de traits, retraits de lieux, ajouts de traits, couleurs/visibilité.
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
