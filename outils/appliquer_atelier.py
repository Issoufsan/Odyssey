# appliquer_atelier.py : applique les changements envoyés depuis l'Atelier du jeu (onglet Histoire).
# Utilisation :
#   python outils/appliquer_atelier.py [--essai] notes.json
#   --essai montre ce qui changerait sans rien écrire dans outils/odyssey_donnees/atelier.json.
import copy                                                              # Pour copier les éléments ajoutés sans partager de référence.
import json                                                              # Pour lire les notes et lire/écrire atelier.json.
import sys                                                               # Pour lire les arguments et configurer la sortie UTF-8.
from pathlib import Path                                                 # Pour manipuler les chemins de fichiers.

RACINE = Path(__file__).resolve().parent.parent                          # Dossier racine du projet Odyssey.
ATELIER = RACINE / "outils" / "odyssey_donnees" / "atelier.json"         # Fichier officiel des données de l'Atelier.
REGLES = RACINE / "outils" / "odyssey_donnees" / "regles.json"           # Fichier officiel des règles du jeu.
CHAMPS_PERSO = {                                                         # Champs modifiables autorisés sur un personnage.
    "nom", "groupe", "race", "famille", "clan", "histoire", "element",
    "pv", "pm", "force", "defense", "esprit", "resistance", "vitesse",
}
GROUPES_PERSO = {"jouable", "non jouable", "monstre"}                    # Valeurs autorisées pour le champ groupe.
CHIFFRES_HEROS = {                                                       # Statistiques chiffrées du héros, interdites à la modification.
    "niveau", "pv", "pm", "force", "defense",
    "esprit", "resistance", "vitesse",
}
CHAMPS_ATTAQUE = {                                                       # Champs autorisés sur une attaque.
    "nom", "element", "puissance", "precision", "critique",
    "effet", "chance_effet", "cout_pm", "a_tous", "speciale",
    "brise_garde", "description",
}
CHAMPS_OBJET = {                                                         # Champs simples autorisés sur un objet.
    "nom", "description", "categorie", "icone", "soin", "emplacement",
    "qualite", "niveau",
}
QUALITES_OBJET = {"commune", "atypique", "rare", "epique"}               # Valeurs autorisées pour le champ qualite.
CHAMPS_BONUS_OBJET = {                                                   # Champs de bonus autorisés sur un objet.
    "force", "defense", "esprit", "vitesse", "parade",
}


# Lit les notes depuis un fichier JSON (liste de {id, data} ou une note par ligne) et garde les notes « atelier » non lues.
def lire_notes_atelier(chemin: Path) -> list:
    brut = chemin.read_text(encoding="utf-8-sig")                        # Lit le fichier en acceptant un éventuel BOM UTF-8.
    try:                                                                 # Essaie de lire une liste JSON classique.
        notes = json.loads(brut)                                         # Analyse le tableau JSON complet.
    except json.JSONDecodeError:                                         # Sinon, lit une note JSON par ligne.
        notes = [json.loads(l) for l in brut.splitlines() if l.strip().startswith("{")]  # Parse chaque ligne non vide.
    normalisees = [n if "data" in n else {"id": n.get("id", "?"), "data": n} for n in notes]  # Uniformise au format {id, data}.
    a_traiter = [n for n in normalisees if not n["data"].get("lu") and n["data"].get("cle") == "atelier"]  # Garde seulement « atelier » non lues.
    return sorted(a_traiter, key=lambda n: n["data"].get("quand", 0))    # Trie dans l'ordre chronologique d'envoi.


# Cherche un élément par sa clé dans une liste de dictionnaires.
def trouver_par_cle(liste: list, cle: str):
    for el in liste:                                                     # Parcourt chaque élément de la liste.
        if el.get("cle") == cle:                                         # Compare la clé de l'élément.
            return el                                                    # Retourne l'élément trouvé.
    return None                                                          # Retourne None si la clé est absente.


# Retire la marque « propose: true » d'un élément lorsqu'il est modifié.
def retirer_propose(element: dict) -> None:
    if element.get("propose") is True:                                   # Vérifie si l'élément portait la marque propose: true.
        element.pop("propose", None)                                     # Supprime la clé propose de l'élément.


# Applique une opération unique sur les données de l'Atelier et remplit les listes de bilan.
def appliquer_op(donnees: dict, op: dict, bilan: dict, regles: dict = None) -> None:
    type_op = op.get("type") or op.get("op")                               # Récupère le type ou l'op de l'opération.
    cle = op.get("cle")                                                  # Récupère la clé de l'élément visé.
    dit = op.get("dit") or f"{type_op} {cle or ''}".strip()              # Prépare un libellé lisible pour le rapport.

    if type_op == "perso":                                               # Cas d'une modification de champ sur un personnage.
        champ = op.get("champ")                                          # Récupère le nom du champ modifié.
        perso = trouver_par_cle(donnees.get("personnages", []), cle)     # Cherche le personnage par sa clé.
        if not perso:                                                    # Refuse si la clé de personnage n'existe pas.
            bilan["refuses"].append(f"{dit} → refusé : clé inconnue « {cle} »")  # Signale la clé inconnue.
            return                                                       # Arrête le traitement de cette opération.
        if cle == "heros" and (champ in CHIFFRES_HEROS or champ == "groupe"):  # Refuse toute modification des chiffres ou du groupe du héros.
            bilan["refuses"].append(f"{dit} → refusé : champ du héros protégé (« {champ} »)")  # Signale le refus.
            return                                                       # Arrête le traitement de cette opération.
        if champ not in CHAMPS_PERSO:                                    # Refuse si le champ n'est pas autorisé.
            bilan["refuses"].append(f"{dit} → refusé : champ inconnu « {champ} »")  # Signale le champ inconnu.
            return                                                       # Arrête le traitement de cette opération.
        if champ == "groupe" and op.get("apres") not in GROUPES_PERSO:    # Refuse toute valeur de groupe hors des trois permises.
            bilan["refuses"].append(f"{dit} → refusé : groupe invalide « {op.get('apres')} »")  # Signale la valeur interdite.
            return                                                       # Arrête le traitement de cette opération.
        actuel = perso.get(champ)                                        # Lit la valeur actuelle dans le JSON.
        if actuel != op.get("avant"):                                    # Vérifie si la valeur actuelle diffère de « avant ».
            bilan["a_verifier"].append(f"{dit} (attendu « {op.get('avant')} », trouvé « {actuel} »)")  # Ajoute à « À VÉRIFIER ».
        perso[champ] = op.get("apres")                                   # Applique la nouvelle valeur sur le personnage.
        retirer_propose(perso)                                           # Retire « propose: true » sur l'élément modifié.
        source = perso.get("source") or "source inconnue"                # Récupère la source fichier:ligne du personnage.
        bilan["fait"].append(dit)                                        # Enregistre le succès.
        bilan["a_faire"].append(f"{dit} ({source})")                     # Ajoute la ligne pour Claude avec la source.

    elif type_op == "perso_neuf":                                        # Cas d'un nouveau personnage ajouté.
        apres = op.get("apres")                                          # Récupère l'objet personnage complet.
        cle_neuve = (apres or {}).get("cle") or cle                      # Détermine la clé du nouveau personnage.
        if not isinstance(apres, dict) or not cle_neuve:                 # Vérifie que les données du personnage sont valides.
            bilan["refuses"].append(f"{dit} → refusé : personnage neuf invalide")  # Signale l'erreur de format.
            return                                                       # Arrête le traitement.
        if trouver_par_cle(donnees.get("personnages", []), cle_neuve):   # Refuse si la clé existe déjà.
            bilan["refuses"].append(f"{dit} → refusé : clé déjà existante « {cle_neuve} »")  # Signale le doublon.
            return                                                       # Arrête le traitement.
        nouveau = copy.deepcopy(apres)                                   # Copie le dictionnaire du nouveau personnage.
        retirer_propose(nouveau)                                         # S'assure qu'il ne porte pas « propose: true ».
        donnees.setdefault("personnages", []).append(nouveau)            # Ajoute le personnage à la liste.
        for cle_att in nouveau.get("attaques") or []:                    # Parcourt les attaques éventuelles du nouveau personnage.
            att = trouver_par_cle(donnees.get("attaques", []), cle_att)  # Cherche l'attaque correspondante.
            if att and cle_neuve not in att.setdefault("utilisee_par", []):  # Vérifie si le personnage manque dans utilisee_par.
                att["utilisee_par"].append(cle_neuve)                    # Ajoute le nouveau personnage à utilisee_par.
        source = nouveau.get("source") or "nouveau personnage"           # Récupère la source ou indique une création.
        bilan["fait"].append(dit)                                        # Enregistre le succès.
        bilan["a_faire"].append(f"{dit} ({source})")                     # Ajoute la ligne pour Claude.

    elif type_op == "attaque":                                           # Cas d'une modification de champ sur une attaque.
        champ = op.get("champ")                                          # Récupère le nom du champ modifié.
        att = trouver_par_cle(donnees.get("attaques", []), cle)          # Cherche l'attaque par sa clé.
        if not att:                                                      # Refuse si la clé d'attaque n'existe pas.
            bilan["refuses"].append(f"{dit} → refusé : clé inconnue « {cle} »")  # Signale la clé inconnue.
            return                                                       # Arrête le traitement.
        if champ not in CHAMPS_ATTAQUE:                                  # Refuse si le champ n'est pas autorisé.
            bilan["refuses"].append(f"{dit} → refusé : champ inconnu « {champ} »")  # Signale le champ inconnu.
            return                                                       # Arrête le traitement.
        actuel = att.get(champ)                                          # Lit la valeur actuelle de l'attaque.
        if actuel != op.get("avant"):                                    # Vérifie si la valeur actuelle diffère de « avant ».
            bilan["a_verifier"].append(f"{dit} (attendu « {op.get('avant')} », trouvé « {actuel} »)")  # Ajoute à « À VÉRIFIER ».
        att[champ] = op.get("apres")                                     # Applique la nouvelle valeur sur l'attaque.
        retirer_propose(att)                                             # Retire « propose: true » sur l'attaque modifiée.
        source = att.get("source") or "source inconnue"                  # Récupère la source fichier:ligne de l'attaque.
        bilan["fait"].append(dit)                                        # Enregistre le succès.
        bilan["a_faire"].append(f"{dit} ({source})")                     # Ajoute la ligne pour Claude avec la source.

    elif type_op == "attaque_neuve":                                     # Cas d'une nouvelle attaque ajoutée.
        apres = op.get("apres")                                          # Récupère l'objet attaque complet.
        cle_neuve = (apres or {}).get("cle") or cle                      # Détermine la clé de la nouvelle attaque.
        if not isinstance(apres, dict) or not cle_neuve:                 # Vérifie que les données de l'attaque sont valides.
            bilan["refuses"].append(f"{dit} → refusé : attaque neuve invalide")  # Signale l'erreur de format.
            return                                                       # Arrête le traitement.
        if trouver_par_cle(donnees.get("attaques", []), cle_neuve):      # Refuse si la clé existe déjà.
            bilan["refuses"].append(f"{dit} → refusé : clé déjà existante « {cle_neuve} »")  # Signale le doublon.
            return                                                       # Arrête le traitement.
        nouvelle = copy.deepcopy(apres)                                  # Copie le dictionnaire de la nouvelle attaque.
        retirer_propose(nouvelle)                                        # S'assure qu'elle ne porte pas « propose: true ».
        donnees.setdefault("attaques", []).append(nouvelle)              # Ajoute l'attaque à la liste.
        source = nouvelle.get("source") or "nouvelle attaque"            # Récupère la source ou indique une création.
        bilan["fait"].append(dit)                                        # Enregistre le succès.
        bilan["a_faire"].append(f"{dit} ({source})")                     # Ajoute la ligne pour Claude.

    elif type_op == "donner_attaque":                                    # Cas d'une attaque donnée à un personnage.
        cle_att = op.get("apres")                                        # Récupère la clé de l'attaque à donner.
        perso = trouver_par_cle(donnees.get("personnages", []), cle)     # Cherche le personnage ciblé.
        if not perso:                                                    # Refuse si le personnage n'existe pas.
            bilan["refuses"].append(f"{dit} → refusé : clé inconnue « {cle} »")  # Signale la clé de personnage inconnue.
            return                                                       # Arrête le traitement.
        att = trouver_par_cle(donnees.get("attaques", []), cle_att)      # Cherche l'attaque à donner.
        if not att:                                                      # Refuse si l'attaque n'existe pas.
            bilan["refuses"].append(f"{dit} → refusé : clé inconnue « {cle_att} »")  # Signale la clé d'attaque inconnue.
            return                                                       # Arrête le traitement.
        liste_att = perso.setdefault("attaques", [])                     # Récupère la liste des attaques du personnage.
        if cle_att in liste_att:                                         # Vérifie si le personnage possède déjà l'attaque.
            bilan["a_verifier"].append(f"{dit} (le personnage avait déjà « {cle_att} »)")  # Signale la divergence dans À VÉRIFIER.
        else:                                                            # Sinon ajoute l'attaque au personnage.
            liste_att.append(cle_att)                                    # Ajoute la clé d'attaque.
        utilisee = att.setdefault("utilisee_par", [])                    # Récupère la liste utilisee_par de l'attaque.
        if cle not in utilisee:                                          # Évite les doublons dans utilisee_par.
            utilisee.append(cle)                                         # Ajoute la clé du personnage à utilisee_par.
        retirer_propose(perso)                                           # Retire « propose: true » sur le personnage modifié.
        source = perso.get("source") or "source inconnue"                # Récupère la source du personnage.
        bilan["fait"].append(dit)                                        # Enregistre le succès.
        bilan["a_faire"].append(f"{dit} ({source})")                     # Ajoute la ligne pour Claude avec la source.

    elif type_op == "retirer_attaque":                                   # Cas d'une attaque retirée d'un personnage.
        cle_att = op.get("avant")                                        # Récupère la clé de l'attaque à retirer.
        perso = trouver_par_cle(donnees.get("personnages", []), cle)     # Cherche le personnage ciblé.
        if not perso:                                                    # Refuse si le personnage n'existe pas.
            bilan["refuses"].append(f"{dit} → refusé : clé inconnue « {cle} »")  # Signale la clé de personnage inconnue.
            return                                                       # Arrête le traitement.
        att = trouver_par_cle(donnees.get("attaques", []), cle_att)      # Cherche l'attaque à retirer.
        if not att:                                                      # Refuse si l'attaque n'existe pas.
            bilan["refuses"].append(f"{dit} → refusé : clé inconnue « {cle_att} »")  # Signale la clé d'attaque inconnue.
            return                                                       # Arrête le traitement.
        liste_att = perso.setdefault("attaques", [])                     # Récupère la liste des attaques du personnage.
        if cle_att not in liste_att:                                     # Vérifie si le personnage possédait bien l'attaque.
            bilan["a_verifier"].append(f"{dit} (le personnage n'avait pas « {cle_att} »)")  # Signale la divergence dans À VÉRIFIER.
        else:                                                            # Retire l'attaque du personnage.
            perso["attaques"] = [k for k in liste_att if k != cle_att]   # Filtre la clé retirée.
        if isinstance(att.get("utilisee_par"), list):                    # Vérifie que utilisee_par est une liste.
            att["utilisee_par"] = [p for p in att["utilisee_par"] if p != cle]  # Retire le personnage de utilisee_par.
        retirer_propose(perso)                                           # Retire « propose: true » sur le personnage modifié.
        source = perso.get("source") or "source inconnue"                # Récupère la source du personnage.
        bilan["fait"].append(dit)                                        # Enregistre le succès.
        bilan["a_faire"].append(f"{dit} ({source})")                     # Ajoute la ligne pour Claude avec la source.

    elif type_op == "objet":                                             # Cas d'une modification de champ sur un objet.
        champ = op.get("champ")                                          # Récupère le nom du champ modifié.
        obj = trouver_par_cle(donnees.get("objets", []), cle)            # Cherche l'objet par sa clé.
        if not obj:                                                      # Refuse si la clé d'objet n'existe pas.
            bilan["refuses"].append(f"{dit} → refusé : clé inconnue « {cle} »")  # Signale la clé inconnue.
            return                                                       # Arrête le traitement.
        if isinstance(champ, str) and champ.startswith("bonus."):        # Cas d'un champ de bonus (ex. bonus.force).
            cle_bonus = champ.split(".", 1)[1]                           # Extrait le nom du bonus.
            if cle_bonus not in CHAMPS_BONUS_OBJET:                      # Refuse si le bonus n'est pas autorisé.
                bilan["refuses"].append(f"{dit} → refusé : champ inconnu « {champ} »")  # Signale le champ inconnu.
                return                                                   # Arrête le traitement.
            bonus = obj.setdefault("bonus", {})                          # Récupère ou crée le dictionnaire des bonus.
            actuel = bonus.get(cle_bonus, 0)                             # Lit la valeur actuelle du bonus.
            avant = 0 if op.get("avant") is None else op.get("avant")    # Normalise la valeur attendue.
            if actuel != avant:                                          # Vérifie si la valeur actuelle diffère de « avant ».
                bilan["a_verifier"].append(f"{dit} (attendu « {avant} », trouvé « {actuel} »)")  # Ajoute à « À VÉRIFIER ».
            bonus[cle_bonus] = op.get("apres")                           # Applique la nouvelle valeur du bonus.
        else:                                                            # Cas d'un champ simple de l'objet.
            if champ not in CHAMPS_OBJET:                                # Refuse si le champ n'est pas autorisé.
                bilan["refuses"].append(f"{dit} → refusé : champ inconnu « {champ} »")  # Signale le champ inconnu.
                return                                                   # Arrête le traitement.
            if champ == "qualite" and op.get("apres") not in QUALITES_OBJET:  # Refuse toute qualité hors des quatre permises.
                bilan["refuses"].append(f"{dit} → refusé : qualité invalide « {op.get('apres')} »")  # Signale la qualité interdite.
                return                                                   # Arrête le traitement.
            if champ == "niveau":                                        # Vérifie que le niveau de l'objet est un entier de 1 à 30.
                niv = op.get("apres")                                    # Récupère la valeur proposée.
                if not isinstance(niv, int) or isinstance(niv, bool) or not (1 <= niv <= 30):  # Refuse hors [1, 30] ou non entier.
                    bilan["refuses"].append(f"{dit} → refusé : niveau invalide « {niv} »")  # Signale le niveau invalide.
                    return                                               # Arrête le traitement.
            defaut = 1 if champ == "niveau" else (0 if champ == "soin" else ("commune" if champ == "qualite" else ""))  # Valeur par défaut si absent.
            actuel = defaut if obj.get(champ) is None else obj.get(champ)  # Lit la valeur actuelle normalisée.
            avant = defaut if op.get("avant") is None else op.get("avant")  # Normalise la valeur attendue.
            if actuel != avant:                                          # Vérifie si la valeur actuelle diffère de « avant ».
                bilan["a_verifier"].append(f"{dit} (attendu « {avant} », trouvé « {actuel} »)")  # Ajoute à « À VÉRIFIER ».
            obj[champ] = op.get("apres")                                 # Applique la nouvelle valeur sur l'objet.
        retirer_propose(obj)                                             # Retire « propose: true » sur l'objet modifié.
        source = obj.get("source") or "source inconnue"                  # Récupère la source fichier:ligne de l'objet.
        bilan["fait"].append(dit)                                        # Enregistre le succès.
        bilan["a_faire"].append(f"{dit} ({source})")                     # Ajoute la ligne pour Claude avec la source.

    elif type_op == "objet_neuf":                                        # Cas d'un nouvel objet ajouté.
        apres = op.get("apres")                                          # Récupère l'objet complet.
        cle_neuve = (apres or {}).get("cle") or cle                      # Détermine la clé du nouvel objet.
        if not isinstance(apres, dict) or not cle_neuve:                 # Vérifie que les données de l'objet sont valides.
            bilan["refuses"].append(f"{dit} → refusé : objet neuf invalide")  # Signale l'erreur de format.
            return                                                       # Arrête le traitement.
        if trouver_par_cle(donnees.get("objets", []), cle_neuve):        # Refuse si la clé existe déjà.
            bilan["refuses"].append(f"{dit} → refusé : clé déjà existante « {cle_neuve} »")  # Signale le doublon.
            return                                                       # Arrête le traitement.
        nouveau = copy.deepcopy(apres)                                   # Copie le dictionnaire du nouvel objet.
        retirer_propose(nouveau)                                         # S'assure qu'il ne porte pas « propose: true ».
        donnees.setdefault("objets", []).append(nouveau)                 # Ajoute l'objet à la liste.
        source = nouveau.get("source") or "nouvel objet"                 # Récupère la source ou indique une création.
        bilan["fait"].append(dit)                                        # Enregistre le succès.
        bilan["a_faire"].append(f"{dit} ({source})")                     # Ajoute la ligne pour Claude.

    elif type_op == "retirer_objet":                                     # Cas d'un objet proposé au retrait.
        objets = donnees.get("objets", [])                               # Récupère la liste des objets.
        obj = trouver_par_cle(objets, cle)                               # Cherche l'objet par sa clé.
        if not obj:                                                      # Refuse si l'objet n'existe pas.
            bilan["refuses"].append(f"{dit} → refusé : clé inconnue « {cle} »")  # Signale la clé inconnue.
            return                                                       # Arrête le traitement.
        donnees["objets"] = [o for o in objets if o.get("cle") != cle]   # Retire l'objet de la liste.
        source = obj.get("source") or "source inconnue"                  # Récupère la source de l'objet.
        bilan["fait"].append(dit)                                        # Enregistre le succès.
        bilan["a_faire"].append(f"{dit} ({source})")                     # Ajoute la ligne pour Claude avec la source.

    elif type_op == "suggestion":                                        # Cas d'une réponse à une suggestion de Claude.
        if not cle:                                                      # Refuse si aucune clé n'est fournie.
            bilan["refuses"].append(f"{dit} → refusé : clé manquante")   # Signale la clé absente.
            return                                                       # Arrête le traitement.
        genre = op.get("genre") or "objet"                               # Récupère le genre (objet ou personnage).
        reponse = op.get("reponse") or ""                                # Récupère le choix (garder, changer, remplacer).
        commentaire = (op.get("commentaire") or "").strip()              # Nettoie le commentaire éventuel.
        if reponse not in {"garder", "changer", "remplacer"}:            # Vérifie que la réponse est l'une des trois permises.
            bilan["refuses"].append(f"{dit} → refusé : réponse invalide « {reponse} »")  # Signale la réponse inconnue.
            return                                                       # Arrête le traitement.
        if reponse == "changer" and not commentaire:                     # Le commentaire est obligatoire pour « changer ».
            bilan["refuses"].append(f"{dit} → refusé : commentaire obligatoire")  # Signale le commentaire manquant.
            return                                                       # Arrête le traitement.
        ligne = f"suggestion ({genre}) {cle} → {reponse}"                # Prépare la ligne pour Claude avec clé et réponse.
        if commentaire:                                                  # Ajoute le commentaire s'il est renseigné.
            ligne += f" | commentaire : {commentaire}"                   # Complète la ligne avec le commentaire.
        bilan["a_faire"].append(ligne)                                   # Écrit dans « À FAIRE PAR CLAUDE » sans toucher à atelier.json.

    elif type_op == "remarque":                                          # Cas d'une remarque pour Claude sur un élément.
        if not cle:                                                      # Refuse si aucune clé n'est fournie.
            bilan["refuses"].append(f"{dit} → refusé : clé manquante")   # Signale la clé absente.
            return                                                       # Arrête le traitement.
        genre = op.get("genre") or "objet"                               # Récupère le genre (objet, personnage, attaque ou regle).
        texte = (op.get("texte") or "").strip()                          # Nettoie le texte de la remarque.
        if not texte:                                                    # Refuse une remarque vide.
            bilan["refuses"].append(f"{dit} → refusé : remarque vide")   # Signale la remarque vide.
            return                                                       # Arrête le traitement.
        bilan["a_faire"].append(f"remarque ({genre}) {cle} : {texte}")   # Écrit dans « À FAIRE PAR CLAUDE » sans toucher à atelier.json.

    elif type_op == "regle":                                             # Cas d'une modification de règle du jeu.
        sujet_cle = op.get("sujet")                                      # Récupère la clé du sujet de règle.
        sujet = trouver_par_cle((regles or {}).get("sujets", []), sujet_cle)  # Cherche le sujet dans regles.json.
        regle = trouver_par_cle((sujet or {}).get("regles", []), cle)    # Cherche la règle dans ce sujet.
        if not regle:                                                    # Refuse si la règle n'existe pas.
            bilan["refuses"].append(f"{dit} → refusé : règle inconnue « {sujet_cle}/{cle} »")  # Signale la règle introuvable.
            return                                                       # Arrête le traitement.
        src = regle.get("source")                                        # Récupère la source .gd éventuelle.
        if isinstance(op.get("cases"), list):                            # Cas d'un tableau d'éléments modifié case par case.
            cible_txt = f"{src.get('fichier', 'fichier inconnu')} : {src.get('const', 'constante inconnue')}" if src else "regles.json"  # Destination du report.
            for case in op["cases"]:                                     # Parcourt chaque case modifiée une par une.
                att = case.get("attaquant", "?")                         # Élément attaquant de la case.
                cib = case.get("cible", "?")                             # Élément cible de la case.
                av = case.get("avant")                                   # Multiplicateur avant modification.
                ap = case.get("apres")                                   # Multiplicateur après modification.
                actuel_case = (regle.get("valeur") or {}).get(att, {}).get(cib)  # Lit la valeur actuelle de la case.
                if actuel_case != av:                                    # Signale si la case a déjà changé ailleurs.
                    bilan["a_verifier"].append(f"{att} contre {cib} (attendu « {av} », trouvé « {actuel_case} »)")  # Ajoute à « À VÉRIFIER ».
                av_num = int(av) if isinstance(av, (int, float)) and float(av).is_integer() else av  # Simplifie 2.0 en 2.
                ap_num = int(ap) if isinstance(ap, (int, float)) and float(ap).is_integer() else ap  # Simplifie 2.0 en 2.
                av_txt = f"×{str(av_num).replace('.', ',')}"             # Formate l'ancien multiplicateur en français.
                ap_txt = f"×{str(ap_num).replace('.', ',')}"             # Formate le nouveau multiplicateur en français.
                ligne_case = f"{att} contre {cib} : {av_txt} → {ap_txt}"  # Libellé lisible pour cette case.
                if not src:                                              # Sans source .gd, écrit directement dans regles.json.
                    regle.setdefault("valeur", {}).setdefault(att, {})[cib] = ap  # Met à jour la case dans regles.json.
                    bilan["regles_modifiees"] = True                     # Marque regles.json comme modifié.
                bilan["fait"].append(ligne_case)                         # Enregistre la case comme traitée.
                bilan["a_faire"].append(f"{ligne_case} ({cible_txt})")   # Écrit chaque case une par une dans « À FAIRE PAR CLAUDE ».
            return                                                       # Termine le traitement de cette opération tableau.
        actuel = regle.get("valeur")                                     # Lit la valeur actuelle de la règle.
        avant = op.get("avant")                                          # Lit la valeur attendue avant modification.
        if actuel != avant:                                              # Signale si la valeur a déjà changé ailleurs.
            bilan["a_verifier"].append(f"{dit} (attendu « {avant} », trouvé « {actuel} »)")  # Ajoute à « À VÉRIFIER ».
        if not src:                                                      # Sans source .gd, écrit directement dans regles.json.
            regle["valeur"] = op.get("apres")                            # Enregistre la nouvelle valeur dans regles.json.
            bilan["regles_modifiees"] = True                             # Marque regles.json comme modifié.
            bilan["fait"].append(dit)                                    # Enregistre le succès.
            bilan["a_faire"].append(f"{dit} (regles.json)")              # Ajoute une ligne dans « À FAIRE PAR CLAUDE ».
        else:                                                            # Avec source .gd, Claude doit reporter dans le code du jeu.
            fichier = src.get("fichier", "fichier inconnu")              # Nom du fichier .gd source.
            const_nom = src.get("const", "constante inconnue")           # Nom de la constante GDScript.
            bilan["fait"].append(dit)                                    # Marque l'opération comme traitée.
            bilan["a_faire"].append(f"{dit} ({fichier} : {const_nom})")  # Indique le fichier et la constante pour Claude.

    else:                                                                # Cas d'un type d'opération non reconnu.
        bilan["refuses"].append(f"{dit} → refusé : type inconnu « {type_op} »")  # Signale le type inconnu.


# Applique toutes les notes « atelier » sur les données en mémoire et retourne le bilan.
def appliquer_notes(donnees: dict, notes: list, regles: dict = None) -> dict:
    bilan = {"fait": [], "a_verifier": [], "refuses": [], "a_faire": [], "ids": [], "regles_modifiees": False}  # Initialise les listes de suivi.
    for n in notes:                                                      # Parcourt chaque note dans l'ordre chronologique.
        bilan["ids"].append(n.get("id", "?"))                            # Mémorise l'identifiant de la note traitée.
        ops = n.get("data", {}).get("ops") or []                         # Les opérations de la note.
        for op in sorted(ops, key=lambda o: o.get("type") != "attaque_neuve"):  # Les attaques neuves d'abord : sinon « donner_attaque » ne les trouve pas (16/12).
            appliquer_op(donnees, op, bilan, regles=regles)              # Applique l'opération sur les données.
    return bilan                                                         # Retourne le bilan complet.


# Lit les fichiers, applique les changements et écrit le JSON sauf si essai=True.
def appliquer_fichier(chemin_notes: Path, chemin_atelier: Path = ATELIER, essai: bool = False, chemin_regles: Path = REGLES) -> dict:
    notes = lire_notes_atelier(chemin_notes)                             # Charge les notes « atelier » non lues.
    brut = chemin_atelier.read_bytes().decode("utf-8")                   # Lit atelier.json en conservant les fins de ligne.
    fin_ligne = "\r\n" if "\r\n" in brut else "\n"                       # Détecte le format de fin de ligne existant.
    donnees = json.loads(brut)                                           # Parse le JSON de l'Atelier.
    brut_regles = chemin_regles.read_bytes().decode("utf-8") if chemin_regles.exists() else ""  # Lit regles.json si présent.
    regles = json.loads(brut_regles) if brut_regles else {}              # Parse le JSON des règles.
    avant_atelier = json.dumps(donnees, ensure_ascii=False, sort_keys=True)  # Empreinte avant pour savoir si atelier.json change.
    bilan = appliquer_notes(donnees, notes, regles=regles)               # Applique toutes les opérations sur les données.
    apres_atelier = json.dumps(donnees, ensure_ascii=False, sort_keys=True)  # Empreinte après.
    if not essai and apres_atelier != avant_atelier:                     # Écrit atelier.json seulement s'il a changé.
        texte = json.dumps(donnees, ensure_ascii=False, indent=2)        # Sérialise le JSON proprement en UTF-8.
        if brut.endswith(("\n", "\r\n")):                                # Conserve un saut de ligne final s'il était présent.
            texte += "\n"                                                # Ajoute le saut de ligne final.
        texte = texte.replace("\n", fin_ligne)                           # Restaure les fins de ligne d'origine.
        chemin_atelier.write_bytes(texte.encode("utf-8"))                # Écrit le fichier atelier.json mis à jour.
    if not essai and bilan.get("regles_modifiees") and chemin_regles.exists():  # Écrit regles.json si une règle sans source a changé.
        fin_regles = "\r\n" if "\r\n" in brut_regles else "\n"           # Conserve les fins de ligne de regles.json.
        txt_r = json.dumps(regles, ensure_ascii=False, indent=2)         # Sérialise regles.json proprement.
        if brut_regles.endswith(("\n", "\r\n")):                         # Conserve le saut de ligne final.
            txt_r += "\n"                                                # Ajoute le saut de ligne final.
        txt_r = txt_r.replace("\n", fin_regles)                          # Restaure les fins de ligne.
        chemin_regles.write_bytes(txt_r.encode("utf-8"))                 # Écrit regles.json mis à jour.
    return bilan                                                         # Retourne le bilan pour l'affichage ou les tests.


# Point d'entrée en ligne de commande : affiche le bilan en UTF-8.
def main() -> None:
    sys.stdout.reconfigure(encoding="utf-8")                             # Force la sortie UTF-8 sous Windows.
    mots = sys.argv[1:]                                                  # Récupère les arguments passés au script.
    essai = "--essai" in mots                                            # Active le mode simulation si --essai est présent.
    fichiers = [m for m in mots if not m.startswith("--")]               # Récupère le chemin du fichier de notes.
    if not fichiers:                                                     # Vérifie qu'un fichier de notes a été fourni.
        sys.exit("Utilisation : python outils/appliquer_atelier.py [--essai] fichier.json")  # Affiche l'aide et quitte.
    bilan = appliquer_fichier(Path(fichiers[0]), ATELIER, essai=essai)   # Exécute l'application des notes.
    print("=== ESSAI : rien n'est écrit ===" if essai else f"=== {ATELIER} mis à jour ===")  # Affiche l'en-tête.
    print(f"{len(bilan['ids'])} note(s) « atelier » non lue(s).")        # Indique le nombre de notes traitées.
    print("\nAPPLIQUÉ :" if bilan["fait"] else "\nRien appliqué.")       # Titre des changements appliqués.
    for ligne in bilan["fait"]:                                          # Parcourt chaque changement appliqué.
        print("  -", ligne)                                              # Affiche le changement.
    if bilan["a_verifier"]:                                              # Affiche la section À VÉRIFIER si nécessaire.
        print("\nÀ VÉRIFIER :")                                          # Titre de la section.
        for ligne in bilan["a_verifier"]:                                # Parcourt chaque divergence détectée.
            print("  -", ligne)                                          # Affiche la divergence.
    if bilan["refuses"]:                                                 # Affiche la section des refus si nécessaire.
        print("\nREFUSÉ :")                                              # Titre de la section.
        for ligne in bilan["refuses"]:                                   # Parcourt chaque opération refusée.
            print("  -", ligne)                                          # Affiche la raison du refus.
    print("\nÀ FAIRE PAR CLAUDE (dans le jeu) :")                        # Section finale demandée pour Claude.
    for ligne in bilan["a_faire"]:                                       # Parcourt chaque changement à reporter dans le jeu.
        print("  -", ligne)                                              # Affiche la ligne avec sa source fichier:ligne.
    print("\nNotes traitées :", ", ".join(bilan["ids"]) or "aucune")     # Affiche les identifiants des notes traitées.


if __name__ == "__main__":                                               # Lance main() uniquement en exécution directe.
    main()                                                               # Appelle la fonction principale.
