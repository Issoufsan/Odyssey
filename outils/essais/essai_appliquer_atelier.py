# essai_appliquer_atelier.py : vérifie appliquer_atelier.py sur une copie temporaire d'atelier.json.
# Affiche « OK » et quitte avec le code 0 si tout passe, sinon affiche l'erreur et quitte avec le code 1.
import json                                                              # Pour lire et écrire les fichiers JSON de test.
import shutil                                                            # Pour copier atelier.json vers le dossier temporaire.
import sys                                                               # Pour ajouter outils/ au chemin et quitter avec 0 ou 1.
import tempfile                                                          # Pour créer un dossier temporaire isolé.
from pathlib import Path                                                 # Pour manipuler les chemins de fichiers.

RACINE = Path(__file__).resolve().parent.parent.parent                   # Dossier racine du projet Odyssey.
sys.path.insert(0, str(RACINE / "outils"))                               # Permet d'importer appliquer_atelier.py.

import appliquer_atelier as aa                                           # Module testé.


# Cherche un élément par sa clé dans un dictionnaire Atelier chargé.
def _trouver(liste: list, cle: str) -> dict:
    for el in liste:                                                     # Parcourt chaque élément de la liste.
        if el.get("cle") == cle:                                         # Compare la clé.
            return el                                                    # Retourne l'élément trouvé.
    raise AssertionError(f"Élément introuvable : {cle}")                 # Échoue clairement si absent.


# Exécute tous les scénarios de test sur une copie temporaire.
def executer_essais() -> None:
    source_atelier = RACINE / "outils" / "odyssey_donnees" / "atelier.json"  # Chemin du vrai fichier atelier.json.
    with tempfile.TemporaryDirectory() as tmp:                           # Crée un dossier temporaire nettoyé automatiquement.
        dossier = Path(tmp)                                              # Chemin du dossier temporaire.
        copie_atelier = dossier / "atelier.json"                         # Copie temporaire d'atelier.json.
        shutil.copy2(source_atelier, copie_atelier)                      # Copie le vrai fichier sans jamais le modifier.

        donnees_init = json.loads(copie_atelier.read_text(encoding="utf-8"))  # Lit les données initiales pour préparer les ops.
        slime_init = _trouver(donnees_init["personnages"], "slime")      # Récupère le slime initial.
        lysa_init = _trouver(donnees_init["personnages"], "lysa")        # Récupère Lysa initiale.
        heros_init = _trouver(donnees_init["personnages"], "heros")      # Récupère le héros initial.
        coup_init = _trouver(donnees_init["attaques"], "coup_d_epee")    # Récupère l'attaque Coup d'épée initiale.
        pv_heros_avant = heros_init["pv"]                                # Mémorise les PV initiaux du héros.
        groupe_heros_avant = heros_init.get("groupe")                    # Mémorise le groupe initial du héros.
        groupe_slime_avant = slime_init.get("groupe")                    # Mémorise le groupe initial du slime.

        notes_essai = [                                                  # Liste de notes au format {id, data} envoyé par le site.
            {
                "id": "atelier-1000",                                    # Identifiant de la note de test.
                "data": {
                    "cle": "atelier",                                    # Clé attendue par appliquer_atelier.py.
                    "lu": False,                                         # Note non encore traitée.
                    "quand": 1000,                                       # Horodatage d'envoi.
                    "ops": [
                        {
                            "type": "perso",                             # Test 1 : modification d'un personnage.
                            "cle": "slime",                              # Cible le slime.
                            "champ": "pv",                               # Modifie sa Vie.
                            "avant": slime_init.get("pv"),               # Valeur d'origine.
                            "apres": 99,                                 # Nouvelle valeur.
                            "dit": "Slime : Vie → 99",                   # Libellé lisible.
                        },
                        {
                            "type": "attaque",                           # Test 2 : modification d'une attaque.
                            "cle": "coup_d_epee",                        # Cible Coup d'épée.
                            "champ": "puissance",                        # Modifie la puissance.
                            "avant": coup_init.get("puissance"),         # Valeur d'origine.
                            "apres": 12,                                 # Nouvelle valeur.
                            "dit": "Coup d'épée : Puissance → 12",       # Libellé lisible.
                        },
                        {
                            "type": "attaque_neuve",                     # Test 3 : création d'une nouvelle attaque.
                            "cle": "frappe_essai",                       # Clé de la nouvelle attaque.
                            "avant": None,                               # Rien avant.
                            "apres": {                                   # Objet complet de la nouvelle attaque.
                                "cle": "frappe_essai",                   # Clé unique.
                                "nom": "Frappe d'essai",                 # Nom lisible.
                                "element": "Neutre",                     # Élément.
                                "puissance": 10,                         # Puissance.
                                "precision": 95,                         # Précision.
                                "critique": 10,                          # Critique.
                                "effet": None,                           # Aucun effet.
                                "chance_effet": None,                    # Aucune chance d'effet.
                                "cout_pm": 0,                            # Coût en PM.
                                "a_tous": False,                         # Cible unique.
                                "speciale": False,                       # Attaque normale.
                                "brise_garde": 0,                        # Pas de brise-garde.
                                "description": "Attaque de test.",       # Description.
                                "utilisee_par": [],                      # Liste vide au départ.
                            },
                            "dit": "Frappe d'essai : ajoutée",           # Libellé lisible.
                        },
                        {
                            "type": "donner_attaque",                    # Test 4 : donner l'attaque neuve à Lysa.
                            "cle": "lysa",                               # Cible Lysa.
                            "champ": "attaques",                         # Champ concerné.
                            "avant": None,                               # Rien avant.
                            "apres": "frappe_essai",                     # Clé de l'attaque donnée.
                            "dit": "Lysa : attaque ajoutée (Frappe d'essai)",  # Libellé lisible.
                        },
                        {
                            "type": "perso",                             # Test 5 : refus de modifier les chiffres du héros.
                            "cle": "heros",                              # Cible le héros.
                            "champ": "pv",                               # Champ chiffré interdit.
                            "avant": pv_heros_avant,                     # Valeur d'origine.
                            "apres": 999,                                # Valeur interdite.
                            "dit": "Héros : Vie → 999",                  # Libellé lisible.
                        },
                        {
                            "type": "objet_neuf",                        # Test 6 : création d'un nouvel objet.
                            "cle": "potion_essai",                       # Clé du nouvel objet.
                            "avant": None,                               # Rien avant.
                            "apres": {                                   # Objet complet.
                                "cle": "potion_essai",                   # Clé unique.
                                "nom": "Potion d'essai",                 # Nom lisible.
                                "categorie": "consommable",              # Catégorie.
                                "description": "Objet de test.",         # Description.
                                "icone": "P_Red01",                      # Icône.
                                "soin": 20,                              # PV rendus.
                                "releve": False,                         # Ne relève pas.
                                "taille_sac": 5,                         # Taille dans le sac.
                                "emplacement": "",                       # Ne se porte pas.
                                "bonus": {"force": 0, "defense": 0, "esprit": 0, "vitesse": 0, "parade": 0},  # Bonus initiaux.
                                "max": 10,                               # Maximum dans le sac.
                            },
                            "dit": "Nouvel objet : Potion d'essai",      # Libellé lisible.
                        },
                        {
                            "type": "objet",                             # Test 7 : modification d'un champ simple d'objet.
                            "cle": "potion_essai",                       # Cible la potion d'essai.
                            "champ": "soin",                             # Modifie le soin.
                            "avant": 20,                                 # Valeur d'origine.
                            "apres": 35,                                 # Nouvelle valeur.
                            "dit": "Potion d'essai : Soin (PV) 20 → 35",  # Libellé lisible.
                        },
                        {
                            "type": "objet",                             # Test 8 : modification d'un bonus d'objet.
                            "cle": "potion_essai",                       # Cible la potion d'essai.
                            "champ": "bonus.force",                      # Modifie le bonus Force.
                            "avant": 0,                                  # Valeur d'origine.
                            "apres": 3,                                  # Nouvelle valeur.
                            "dit": "Potion d'essai : Bonus Force 0 → 3",  # Libellé lisible.
                        },
                        {
                            "type": "objet_neuf",                        # Prépare un second objet pour tester retirer_objet.
                            "cle": "objet_a_retirer",                    # Clé de l'objet temporaire.
                            "avant": None,                               # Rien avant.
                            "apres": {                                   # Objet minimal.
                                "cle": "objet_a_retirer",                # Clé unique.
                                "nom": "Objet à retirer",                # Nom lisible.
                                "categorie": "divers",                   # Catégorie.
                                "description": "",                       # Description vide.
                                "icone": "",                             # Pas d'icône.
                                "soin": 0,                               # Pas de soin.
                                "emplacement": "",                       # Ne se porte pas.
                                "bonus": {},                             # Aucun bonus.
                            },
                            "dit": "Nouvel objet : Objet à retirer",     # Libellé lisible.
                        },
                        {
                            "type": "retirer_objet",                     # Test 9 : retrait d'un objet.
                            "cle": "objet_a_retirer",                    # Cible l'objet temporaire.
                            "avant": None,                               # Ancienne fiche éventuelle.
                            "apres": None,                               # Rien après.
                            "dit": "Retirer l'objet : Objet à retirer",  # Libellé lisible.
                        },
                        {
                            "type": "perso",                             # Test 10 : changement de groupe valide sur un personnage.
                            "cle": "lysa",                               # Cible Lysa.
                            "champ": "groupe",                           # Modifie son groupe.
                            "avant": lysa_init.get("groupe"),            # Groupe d'origine.
                            "apres": "non jouable",                      # Nouveau groupe autorisé.
                            "dit": "Lysa : Groupe Jouables → Non jouables",  # Libellé lisible.
                        },
                        {
                            "type": "perso",                             # Test 11 : refus d'un groupe invalide.
                            "cle": "slime",                              # Cible le slime.
                            "champ": "groupe",                           # Modifie son groupe.
                            "avant": groupe_slime_avant,                 # Groupe d'origine.
                            "apres": "boss",                             # Valeur non autorisée.
                            "dit": "Slime : Groupe → boss",              # Libellé lisible.
                        },
                        {
                            "type": "perso",                             # Test 12 : refus de changer le groupe du héros.
                            "cle": "heros",                              # Cible le héros.
                            "champ": "groupe",                           # Champ protégé sur le héros.
                            "avant": groupe_heros_avant,                 # Groupe d'origine.
                            "apres": "monstre",                          # Valeur interdite pour le héros.
                            "dit": "Héros : Groupe → Monstres",          # Libellé lisible.
                        },
                    ],
                },
            }
        ]

        chemin_notes = dossier / "notes.json"                            # Fichier JSON des notes de test.
        chemin_notes.write_text(json.dumps(notes_essai, ensure_ascii=False, indent=2), encoding="utf-8")  # Écrit les notes.

        avant_essai_octets = copie_atelier.read_bytes()                  # Capture le contenu exact avant --essai.
        bilan_essai = aa.appliquer_fichier(chemin_notes, copie_atelier, essai=True)  # Test 6 : mode --essai.
        assert copie_atelier.read_bytes() == avant_essai_octets, "Le mode --essai a modifié le fichier"  # Vérifie aucune écriture.
        assert len(bilan_essai["refuses"]) == 3, "Les trois refus (héros PV, héros groupe, groupe invalide) devaient être signalés en mode --essai"  # Vérifie les refus.

        bilan_reel = aa.appliquer_fichier(chemin_notes, copie_atelier, essai=False)  # Applique réellement sur la copie.
        donnees_apres = json.loads(copie_atelier.read_text(encoding="utf-8"))  # Relit la copie mise à jour.

        slime_apres = _trouver(donnees_apres["personnages"], "slime")    # Relit le slime.
        assert slime_apres["pv"] == 99, "Les PV du slime n'ont pas été mis à jour"  # Vérifie la modif perso.
        assert slime_apres.get("groupe") == groupe_slime_avant, "Un groupe invalide ne devait pas modifier le slime"  # Vérifie refus groupe invalide.
        assert any("groupe invalide" in r.lower() for r in bilan_reel["refuses"]), "Le refus de groupe invalide n'a pas été signalé"  # Vérifie le message.
        assert "propose" not in slime_apres, "La marque propose: true devait être retirée"  # Vérifie retrait propose.

        coup_apres = _trouver(donnees_apres["attaques"], "coup_d_epee")  # Relit Coup d'épée.
        assert coup_apres["puissance"] == 12, "La puissance de Coup d'épée n'a pas été mise à jour"  # Vérifie la modif attaque.

        frappe_apres = _trouver(donnees_apres["attaques"], "frappe_essai")  # Relit la nouvelle attaque.
        assert "lysa" in frappe_apres["utilisee_par"], "utilisee_par n'a pas été mis à jour"  # Vérifie utilisee_par.

        lysa_apres = _trouver(donnees_apres["personnages"], "lysa")      # Relit Lysa.
        assert "frappe_essai" in lysa_apres["attaques"], "L'attaque n'a pas été ajoutée à Lysa"  # Vérifie donner_attaque.
        assert lysa_apres.get("groupe") == "non jouable", "Le groupe de Lysa n'a pas été mis à jour"  # Vérifie le changement de groupe.

        heros_apres = _trouver(donnees_apres["personnages"], "heros")    # Relit le héros.
        assert heros_apres["pv"] == pv_heros_avant, "Les chiffres du héros ont été modifiés"  # Vérifie protection du héros.
        assert heros_apres.get("groupe") == groupe_heros_avant, "Le groupe du héros ne doit pas changer"  # Vérifie protection groupe héros.
        assert any("héros" in r.lower() for r in bilan_reel["refuses"]), "Le refus du héros n'a pas été signalé"  # Vérifie le message.

        potion_apres = _trouver(donnees_apres["objets"], "potion_essai")  # Relit la potion d'essai.
        assert potion_apres["soin"] == 35, "Le soin de la potion d'essai n'a pas été mis à jour"  # Vérifie op objet simple.
        assert potion_apres["bonus"]["force"] == 3, "Le bonus Force de la potion n'a pas été mis à jour"  # Vérifie op objet bonus.
        assert all(o.get("cle") != "objet_a_retirer" for o in donnees_apres["objets"]), "L'objet retiré est encore présent"  # Vérifie retirer_objet.
        assert any("Potion d'essai : Soin (PV) 20 → 35" in f for f in bilan_reel["a_faire"]), "L'op objet doit être dans À FAIRE"  # Vérifie À FAIRE.
        assert any("Retirer l'objet : Objet à retirer" in f for f in bilan_reel["a_faire"]), "retirer_objet doit être dans À FAIRE"  # Vérifie À FAIRE.


# Lance les essais et gère le code de sortie 0 ou 1.
def main() -> None:
    try:                                                                 # Protège l'exécution pour renvoyer un code propre.
        executer_essais()                                                # Exécute tous les tests.
    except Exception as err:                                             # Capture toute erreur ou assertion échouée.
        print(f"ÉCHEC : {err}")                                          # Affiche la raison de l'échec.
        sys.exit(1)                                                      # Quitte avec le code d'erreur 1.
    print("OK")                                                          # Affiche OK quand tous les tests réussissent.
    sys.exit(0)                                                          # Quitte avec le code de succès 0.


if __name__ == "__main__":                                               # Lance main() uniquement en exécution directe.
    main()                                                               # Appelle la fonction principale.
