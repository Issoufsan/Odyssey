# essai_quifait_modes.py : vérifie l'application des changements par mode sur une copie temporaire de qui_fait_quoi.json.
import json                                                              # Pour lire la copie JSON et écrire des notes de test.
import shutil                                                            # Pour copier qui_fait_quoi.json sans toucher à l'original.
import sys                                                               # Pour importer appliquer_quifait depuis le dossier outils.
import tempfile                                                          # Pour travailler dans un dossier temporaire isolé.
from pathlib import Path                                                 # Pour manipuler les chemins de fichiers.

DOSSIER_OUTILS = Path(__file__).resolve().parent                         # Dossier contenant appliquer_quifait.py.
sys.path.insert(0, str(DOSSIER_OUTILS))                                  # Ajoute outils/ au chemin d'import Python.
from appliquer_quifait import QUIFAIT, appliquer_fichier                 # Importe le chemin officiel et la fonction à tester.


# Choisit un nom de modèle différent de celui donné dans la liste des modèles lus.
def autre_modele(modeles: list, exclu: str) -> str:
    for nom in modeles:                                                  # Parcourt les noms de modèles disponibles.
        if nom != exclu:                                                 # Retourne le premier modèle différent.
            return nom                                                   # Retourne le nom trouvé.
    raise AssertionError("Aucun autre modèle disponible pour l'essai")   # Échoue si la liste est insuffisante.


# Exécute tous les contrôles sur une copie temporaire de qui_fait_quoi.json.
def main() -> None:
    sys.stdout.reconfigure(encoding="utf-8")                             # Force la sortie UTF-8 sous Windows.
    with tempfile.TemporaryDirectory() as tmp:                           # Crée un dossier temporaire nettoyé automatiquement.
        dossier = Path(tmp)                                              # Convertit le chemin en Path.
        copie_json = dossier / "qui_fait_quoi.json"                      # Chemin de la copie de travail.
        shutil.copy2(QUIFAIT, copie_json)                                # Copie le fichier réel sans jamais le modifier.

        brut_initial = copie_json.read_bytes().decode("utf-8")           # Lit le contenu brut de la copie.
        fin_initiale = "\r\n" if "\r\n" in brut_initial else "\n"        # Mémorise les fins de ligne d'origine.
        donnees = json.loads(brut_initial)                               # Analyse le JSON de la copie.
        modeles = [m["nom"] for m in donnees["modeles"]]                 # Lit les noms de modèles depuis la copie.
        taches = donnees["taches"]                                       # Lit la liste des tâches depuis la copie.
        assert len(taches) >= 2, "Il faut au moins 2 tâches dans la copie"  # Vérifie qu'il y a assez de tâches.

        t0 = taches[0]                                                   # Première tâche lue dynamiquement.
        t1 = taches[1]                                                   # Deuxième tâche lue dynamiquement.
        id0 = t0["id"]                                                   # Identifiant de la première tâche.
        id1 = t1["id"]                                                   # Identifiant de la deuxième tâche.

        eco_avant_qui = t0["modes"]["eco"]["qui"]                        # Lit le modèle actuel en mode éco.
        eco_apres_qui = autre_modele(modeles, eco_avant_qui)             # Choisit un autre modèle pour le mode éco.
        norm_avant_qui = t0["qui"]                                       # Lit le modèle actuel en mode normal.
        plein_avant_qui = t0["modes"]["plein"]["qui"]                    # Lit le modèle actuel en mode plein régime.

        plein_avant_qui_1 = t1["modes"]["plein"]["qui"]                  # Lit le modèle actuel de t1 en mode plein régime.
        plein_apres_qui_1 = autre_modele(modeles, plein_avant_qui_1)     # Choisit un autre modèle pour t1 en mode plein régime.

        norm_avant_remp_1 = t1["remplacant"]                             # Lit le remplaçant actuel de t1 en mode normal.
        norm_apres_remp_1 = autre_modele(modeles, norm_avant_remp_1)     # Choisit un autre remplaçant pour t1.

        notes = [                                                        # Construit une liste de notes simulées.
            {                                                            # Note 1 : changements valides sur eco, plein et sans mode.
                "id": "note-essai-1",                                    # Identifiant de la note.
                "data": {                                                # Contenu de la note.
                    "cle": "qui-fait-quoi",                              # Clé attendue par appliquer_quifait.py.
                    "lu": False,                                         # Note non encore lue.
                    "quand": 1,                                          # Horodatage d'ordre.
                    "ops": [                                             # Opérations à appliquer.
                        {                                                # Op 1 : modification en mode éco.
                            "type": "quifait",                           # Type valide.
                            "mode": "eco",                               # Cible le mode éco.
                            "id": id0,                                   # Cible la première tâche.
                            "champ": "qui",                              # Champ modifié.
                            "avant": eco_avant_qui,                      # Valeur lue dans la copie.
                            "apres": eco_apres_qui,                      # Nouvelle valeur.
                            "dit": f"eco {id0}",                         # Libellé court.
                        },                                               # Fin op 1.
                        {                                                # Op 2 : modification en mode plein régime.
                            "type": "quifait",                           # Type valide.
                            "mode": "plein",                             # Cible le mode plein régime.
                            "id": id1,                                   # Cible la deuxième tâche.
                            "champ": "qui",                              # Champ modifié.
                            "avant": plein_avant_qui_1,                  # Valeur lue dans la copie.
                            "apres": plein_apres_qui_1,                  # Nouvelle valeur.
                            "dit": f"plein {id1}",                       # Libellé court.
                        },                                               # Fin op 2.
                        {                                                # Op 3 : mode absent (doit cibler normal).
                            "type": "quifait",                           # Type valide.
                            "id": id1,                                   # Cible la deuxième tâche.
                            "champ": "remplacant",                       # Champ modifié.
                            "avant": norm_avant_remp_1,                  # Valeur lue dans la copie.
                            "apres": norm_apres_remp_1,                  # Nouvelle valeur.
                            "dit": f"normal sans mode {id1}",            # Libellé court.
                        },                                               # Fin op 3.
                        {                                                # Op 4 : mode inconnu (doit être refusé).
                            "type": "quifait",                           # Type valide.
                            "mode": "turbo",                             # Mode invalide.
                            "id": id0,                                   # Cible la première tâche.
                            "champ": "qui",                              # Champ.
                            "avant": norm_avant_qui,                     # Valeur avant.
                            "apres": eco_apres_qui,                      # Valeur après.
                            "dit": "mode inconnu",                       # Libellé court.
                        },                                               # Fin op 4.
                    ],                                                   # Fin ops.
                },                                                       # Fin data.
            }                                                            # Fin note 1.
        ]                                                                # Fin notes.

        chemin_notes = dossier / "notes.json"                            # Fichier temporaire des notes.
        chemin_notes.write_text(json.dumps(notes, ensure_ascii=False), encoding="utf-8")  # Écrit les notes.

        bilan = appliquer_fichier(chemin_notes, copie_json, essai=False)  # Applique les notes sur la copie.
        assert len(bilan["fait"]) == 3, f"3 ops attendues, obtenu {bilan['fait']}"  # Vérifie les 3 succès.
        assert len(bilan["refuses"]) == 1, f"1 refus attendu, obtenu {bilan['refuses']}"  # Vérifie le refus du mode inconnu.

        brut_apres = copie_json.read_bytes().decode("utf-8")             # Relit la copie modifiée.
        fin_apres = "\r\n" if "\r\n" in brut_apres else "\n"             # Vérifie les fins de ligne conservées.
        assert fin_apres == fin_initiale, "Les fins de ligne de la copie ont changé"  # Contrôle les fins de ligne.

        apres = json.loads(brut_apres)                                   # Parse la copie mise à jour.
        t0_apres = apres["taches"][0]                                    # Relit t0 après application.
        t1_apres = apres["taches"][1]                                    # Relit t1 après application.

        assert t0_apres["modes"]["eco"]["qui"] == eco_apres_qui, "Le mode éco de t0 doit être mis à jour"  # Contrôle éco.
        assert t0_apres["qui"] == norm_avant_qui, "Le mode normal de t0 ne doit pas changer"  # Contrôle normal intact.
        assert t0_apres["modes"]["plein"]["qui"] == plein_avant_qui, "Le mode plein de t0 ne doit pas changer"  # Contrôle plein intact.

        assert t1_apres["modes"]["plein"]["qui"] == plein_apres_qui_1, "Le mode plein de t1 doit être mis à jour"  # Contrôle plein.
        assert t1_apres["remplacant"] == norm_apres_remp_1, "Mode absent doit modifier le mode normal de t1"  # Contrôle normal.
        assert t1_apres["modes"]["eco"]["remplacant"] == t1["modes"]["eco"]["remplacant"], "Le mode éco de t1 ne doit pas changer"  # Contrôle éco intact.

    print("OK : tous les essais de modes sur copie ont réussi.")         # Confirme le succès complet.


if __name__ == "__main__":                                               # Lance main() en exécution directe.
    main()                                                               # Appelle la fonction principale.
