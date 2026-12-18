# essai_appliquer_carte.py : vérifie l'application des 5 sortes d'opérations « histoire-carte » sur une copie de carte.json.
# Utilisation :
#   python outils/essai_appliquer_carte.py
import json                                                              # Pour écrire la fausse note et relire la copie de carte.json.
import shutil                                                            # Pour copier carte.json dans un dossier temporaire.
import sys                                                               # Pour configurer la sortie UTF-8 sous Windows.
import tempfile                                                          # Pour isoler l'essai sans toucher aux vrais fichiers.
from pathlib import Path                                                 # Pour manipuler les chemins de fichiers.

RACINE = Path(__file__).resolve().parent.parent                          # Dossier racine du projet Odyssey.
sys.path.insert(0, str(RACINE / "outils"))                               # Permet d'importer appliquer_histoire depuis outils/.
import appliquer_histoire                                                # Module testé.


# Construit une fausse note « histoire-carte » à partir des valeurs actuelles de la copie de carte.json.
def construire_fausse_note(donnees_carte: dict) -> tuple[list, int, int, str, str]:
    lieux = {l["id"]: l for l in donnees_carte["lieux"]}                # Index des lieux actuels par identifiant.
    traits = {t["id"]: t for t in donnees_carte["traits"]}              # Index des traits actuels par identifiant.
    valcreux = lieux["valcreux"]                                         # Récupère Valcreux depuis carte.json.
    foret = lieux["foret_valcreux"]                                      # Récupère la forêt depuis carte.json.
    clairiere = lieux["clairiere_lucioles"]                              # Récupère la clairière depuis carte.json.
    assert "route_valcreux_foret" in traits, "Trait route_valcreux_foret absent de carte.json."  # Vérifie que le trait existe.
    x_avant, y_avant = valcreux["x"], valcreux["y"]                      # Coordonnées actuelles de Valcreux.
    x_apres, y_apres = x_avant + 2, y_avant + 2                          # Nouvelles coordonnées après déplacement.
    nom_foret_avant = foret["nom"]                                       # Nom actuel de la forêt.
    nom_clairiere = clairiere["nom"]                                     # Nom actuel de la clairière.
    dit_renommage = f"Lieu « {nom_foret_avant} » renommé en « Bois de Valcreux »."  # Message attendu pour le renommage.
    dit_retrait = f"Lieu « {nom_clairiere} » retiré."                    # Message attendu pour le retrait.
    notes = [                                                            # Liste d'une note non lue.
        {
            "id": "note-carte-essai-1",                                  # Identifiant fictif de la note.
            "data": {
                "cle": "histoire-carte",                                 # Clé attendue pour les changements de la carte.
                "lu": False,                                             # Note non encore traitée.
                "quand": 1700000000000,                                  # Horodatage fictif.
                "ops": [                                                 # Liste des opérations à tester.
                    {
                        "type": "lieu_ajoute",                           # 1) Ajout d'un nouveau lieu.
                        "id": "hameau_test",
                        "lieu": {
                            "id": "hameau_test",
                            "nom": "Hameau d'Essai",
                            "x": 22,
                            "y": 64,
                            "region": "vallée",
                            "role": "Étape de test",
                            "details": "Petit hameau ajouté pour l'essai.",
                            "quartiers": ["Place centrale"],
                            "pnj": ["Mira"],
                            "remarque": "",
                        },
                        "dit": "Lieu « Hameau d'Essai » ajouté.",
                    },
                    {
                        "type": "lieu_modifie",                          # 2a) Simple déplacement (x, y) : pas de report bible.
                        "id": "valcreux",
                        "champs": {
                            "x": {"avant": x_avant, "apres": x_apres},
                            "y": {"avant": y_avant, "apres": y_apres},
                        },
                        "dit": "Lieu « Valcreux » déplacé.",
                    },
                    {
                        "type": "lieu_modifie",                          # 2b) Renommage : doit aller dans À FAIRE PAR CLAUDE.
                        "id": "foret_valcreux",
                        "champs": {
                            "nom": {"avant": nom_foret_avant, "apres": "Bois de Valcreux"},
                        },
                        "dit": dit_renommage,
                    },
                    {
                        "type": "lieu_retire",                           # 3) Retrait d'un lieu : doit aller dans À FAIRE PAR CLAUDE.
                        "id": "clairiere_lucioles",
                        "dit": dit_retrait,
                    },
                    {
                        "type": "trait_ajoute",                          # 4) Ajout d'une route : pas de report bible.
                        "id": "route_valcreux_hameau",
                        "trait": {
                            "id": "route_valcreux_hameau",
                            "genre": "route",
                            "mode": "cases",
                            "de": "valcreux",
                            "vers": "hameau_test",
                            "points": [],
                        },
                        "dit": "Route ajoutée (Valcreux ↔ Hameau d'Essai).",
                    },
                    {
                        "type": "trait_retire",                          # 5) Retrait d'un trait : pas de report bible.
                        "id": "route_valcreux_foret",
                        "dit": "Route retirée (route_valcreux_foret).",
                    },
                ],
            },
        }
    ]
    return notes, x_apres, y_apres, dit_renommage, dit_retrait             # Retourne la note et les valeurs attendues.


# Exécute l'essai sur une copie temporaire de carte.json et vérifie chaque résultat.
def main() -> None:
    sys.stdout.reconfigure(encoding="utf-8")                             # Force la sortie UTF-8 sous Windows.
    with tempfile.TemporaryDirectory() as dossier:                       # Crée un dossier temporaire nettoyé automatiquement.
        racine_tmp = Path(dossier)                                       # Chemin du dossier temporaire.
        copie_carte = racine_tmp / "carte.json"                          # Chemin de la copie de carte.json.
        fichier_notes = racine_tmp / "notes.json"                        # Chemin du fichier de fausse note.
        shutil.copy2(appliquer_histoire.CARTE, copie_carte)              # Copie carte.json sans jamais toucher à l'original.
        avant_brut = copie_carte.read_text(encoding="utf-8")             # Mémorise le contenu initial pour vérifier --essai.
        donnees_avant = json.loads(avant_brut)                           # Lit les valeurs actuelles de la copie de carte.json.
        notes, x_apres, y_apres, dit_renommage, dit_retrait = construire_fausse_note(donnees_avant)  # Construit la note dynamique.
        fichier_notes.write_text(                                        # Écrit la fausse note au format JSON.
            json.dumps(notes, ensure_ascii=False, indent="\t"),
            encoding="utf-8",
        )

        bilan_essai = appliquer_histoire.appliquer_fichier_carte(fichier_notes, copie_carte, essai=True)  # Teste le mode --essai.
        assert copie_carte.read_text(encoding="utf-8") == avant_brut, "Le mode --essai ne doit rien écrire."  # Vérifie l'absence d'écriture.
        assert not bilan_essai["refuses"], f"Refus inattendus en essai : {bilan_essai['refuses']}"  # Vérifie zéro refus.

        bilan = appliquer_histoire.appliquer_fichier_carte(fichier_notes, copie_carte, essai=False)  # Applique réellement sur la copie.
        assert not bilan["refuses"], f"Refus inattendus : {bilan['refuses']}"  # Vérifie zéro refus.
        assert len(bilan["fait"]) == 6, f"6 opérations attendues, obtenu {len(bilan['fait'])}"  # Vérifie les 6 opérations appliquées.
        assert bilan["a_faire"] == [                                     # Vérifie que seuls ajout, renommage et retrait vont en bible.
            "Lieu « Hameau d'Essai » ajouté.",
            dit_renommage,
            dit_retrait,
        ], f"Liste À FAIRE inattendue : {bilan['a_faire']}"

        donnees = json.loads(copie_carte.read_text(encoding="utf-8"))    # Relit la copie mise à jour.
        lieux_par_id = {l["id"]: l for l in donnees["lieux"]}            # Index des lieux par identifiant.
        traits_par_id = {t["id"]: t for t in donnees["traits"]}          # Index des traits par identifiant.
        assert "hameau_test" in lieux_par_id                             # Vérifie lieu_ajoute.
        assert lieux_par_id["valcreux"]["x"] == x_apres and lieux_par_id["valcreux"]["y"] == y_apres  # Vérifie lieu_modifie (x, y).
        assert lieux_par_id["foret_valcreux"]["nom"] == "Bois de Valcreux"  # Vérifie lieu_modifie (nom).
        assert "clairiere_lucioles" not in lieux_par_id                  # Vérifie lieu_retire.
        assert "route_valcreux_hameau" in traits_par_id                  # Vérifie trait_ajoute.
        assert "route_valcreux_foret" not in traits_par_id               # Vérifie trait_retire.

        print("OK : essai_appliquer_carte réussi (5 sortes d'ops, --essai et À FAIRE PAR CLAUDE vérifiés).")  # Confirme le succès.


if __name__ == "__main__":                                               # Lance main() en exécution directe.
    main()                                                               # Appelle la fonction principale.
