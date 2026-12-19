# test_appliquer_carte.py : vérifie toutes les opérations et tous les champs « histoire-carte » de appliquer_histoire.py.
# Utilisation :
#   python outils/test_appliquer_carte.py
import copy                                                              # Pour travailler sur des copies en mémoire sans altérer la base.
import json                                                              # Pour écrire les fausses notes et relire la copie temporaire.
import math                                                              # Pour tester les valeurs non finies (NaN, infini).
import shutil                                                            # Pour copier carte.json dans un dossier temporaire.
import sys                                                               # Pour configurer l'encodage UTF-8 et le chemin d'import.
import tempfile                                                          # Pour isoler les essais fichiers sans jamais toucher carte.json.
from pathlib import Path                                                 # Pour manipuler les chemins de fichiers.

RACINE = Path(__file__).resolve().parent.parent                          # Dossier racine du projet Odyssey.
sys.path.insert(0, str(RACINE / "outils"))                               # Permet d'importer appliquer_histoire depuis outils/.
import appliquer_histoire                                                # Module testé.


# Crée une note « histoire-carte » factice autour d'une liste d'opérations.
def faire_notes(ops: list) -> list:
    return [                                                             # Retourne une liste contenant une note non lue.
        {
            "id": "note-test-carte",                                     # Identifiant fictif de la note.
            "data": {                                                    # Contenu de la note.
                "cle": "histoire-carte",                                 # Clé attendue par appliquer_notes_carte.
                "lu": False,                                             # Note marquée non lue.
                "quand": 1700000000000,                                  # Horodatage fictif.
                "ops": ops,                                              # Opérations à appliquer.
            },
        }
    ]


# Construit une base de carte minimale en mémoire pour les tests unitaires isolés.
def base_carte_exemple() -> dict:
    return {                                                             # Structure représentative de carte.json.
        "titre": "Carte de test",                                        # Titre de la carte.
        "types_visibles": {"ville": True, "village": True, "secret": False},  # Visibilité initiale par catégorie.
        "contour": [{"x": 5, "y": 5}, {"x": 95, "y": 5}, {"x": 95, "y": 95}, {"x": 5, "y": 95}],  # Contour initial.
        "regions": [                                                     # Liste des régions initiales.
            {
                "id": "hautes_terres",                                   # Identifiant de région existante.
                "nom": "Les Hautes Terres",                              # Nom de région.
                "type": "terre",                                         # Type terre.
                "couleur": "#d9a441",                                    # Couleur de frontière.
                "description": "Description précieuse à conserver.",     # Champ absent de suivi_carte.js à préserver.
                "points": [{"x": 10, "y": 10}, {"x": 80, "y": 10}, {"x": 50, "y": 80}],  # Polygone valide.
            }
        ],
        "lieux": [                                                       # Liste des lieux initiaux.
            {
                "id": "valcreux",                                        # Identifiant du premier lieu.
                "nom": "Valcreux",                                       # Nom initial.
                "surnom": "vallée",                                      # Surnom initial.
                "region": "Les Hautes Terres",                           # Région initiale.
                "type": "village",                                       # Type initial.
                "lieu_parent": "",                                       # Aucun parent au départ.
                "etat_jeu": "fait",                                      # État d'avancement initial.
                "visible_joueur": True,                                  # Visible au départ.
                "niveau": 2,                                             # Niveau forcé initial.
                "x": 13,                                                 # Coordonnée X initiale.
                "y": 73,                                                 # Coordonnée Y initiale.
                "role": "Village de départ",                             # Rôle initial.
                "details": "Détails initiaux.",                          # Détails initiaux.
                "quartiers": ["Place"],                                  # Quartiers initiaux.
                "pnj": ["Aldren"],                                       # PNJ initiaux.
                "evenements": [],                                        # Événements initiaux.
                "remarque": "",                                          # Remarque initiale.
            },
            {
                "id": "hautegarde",                                      # Identifiant du second lieu.
                "nom": "Hautegarde",                                     # Nom initial.
                "surnom": "citadelle",                                   # Surnom initial.
                "region": "Les Hautes Terres",                           # Région initiale.
                "type": "capitale",                                      # Type initial.
                "lieu_parent": "",                                       # Aucun parent.
                "etat_jeu": "prevu",                                     # État initial.
                "visible_joueur": True,                                  # Visible au départ.
                "niveau": None,                                          # Niveau automatique.
                "x": 65,                                                 # Coordonnée X.
                "y": 45,                                                 # Coordonnée Y.
                "role": "Capitale",                                      # Rôle.
                "details": "",                                           # Détails.
                "quartiers": [],                                         # Quartiers.
                "pnj": [],                                               # PNJ.
                "evenements": [],                                        # Événements.
                "missions": [],                                          # Missions initiales.
                "remarque": "",                                          # Remarque.
            },
        ],
        "traits": [                                                      # Liste des traits initiaux.
            {
                "id": "route_depart",                                    # Identifiant d'une route existante.
                "genre": "route",                                        # Genre route.
                "mode": "cases",                                         # Mode relié à deux lieux.
                "de": "valcreux",                                        # Départ.
                "vers": "hautegarde",                                    # Arrivée.
                "importance": "chemin",                                  # Importance initiale.
                "points": [[20, 68], [40, 56]],                          # Points intermédiaires.
            }
        ],
    }


# Applique des opérations sur une copie fraîche en mémoire et vérifie absence de refus.
def appliquer_valide(ops: list, donnees_init: dict = None) -> tuple:
    donnees = copy.deepcopy(donnees_init or base_carte_exemple())       # Copie isolée en mémoire.
    bilan = appliquer_histoire.appliquer_notes_carte(donnees, faire_notes(ops))  # Applique les opérations.
    assert not bilan["refuses"], f"Refus inattendu : {bilan['refuses']}"  # Vérifie zéro refus.
    return donnees, bilan                                                # Retourne l'état modifié et le bilan.


# Applique une opération invalide et vérifie qu'elle est refusée avec un message clair en français.
def verifier_refus(op: dict, fragment_attendu: str) -> None:
    donnees = base_carte_exemple()                                       # Copie propre en mémoire.
    avant = copy.deepcopy(donnees)                                       # Empreinte avant tentative.
    bilan = appliquer_histoire.appliquer_notes_carte(donnees, faire_notes([op]))  # Exécute l'opération invalide.
    assert not bilan["fait"], f"L'opération aurait dû être refusée : {op}"  # Vérifie rien appliqué.
    assert len(bilan["refuses"]) == 1, f"Un refus attendu, obtenu : {bilan['refuses']}"  # Vérifie un refus unique.
    msg = bilan["refuses"][0]                                            # Message de refus produit.
    assert "refusé" in msg and fragment_attendu in msg, f"Message inattendu : {msg}"  # Vérifie la clarté du message.
    assert donnees == avant, "Les données ne doivent pas changer après un refus."  # Vérifie l'intégrité.


# Vérifie l'ajout d'un lieu complet avec tous les champs autorisés.
def test_lieu_ajoute_complet() -> int:
    nouveau = {                                                          # Lieu doté de tous les champs reconnus.
        "id": "tour_guet", "nom": "Tour du Guet", "surnom": "tour",
        "region": "Les Hautes Terres", "type": "donjon", "lieu_parent": "hautegarde",
        "etat_jeu": "secret", "visible_joueur": False, "niveau": 4,
        "x": 70.5, "y": 40.2, "role": "Avant-poste", "details": "Tour isolée.",
        "quartiers": ["Sommet"], "pnj": ["Garde"], "evenements": ["Guet"],
        "missions": ["mission_guet"], "remarque": "À placer au nord",
    }
    donnees, bilan = appliquer_valide([{"type": "lieu_ajoute", "id": "tour_guet", "lieu": nouveau, "dit": "Tour ajoutée."}])  # Applique l'ajout.
    ajoute = appliquer_histoire.trouver_par(donnees["lieux"], "id", "tour_guet")  # Recherche le lieu créé.
    assert ajoute == nouveau                                             # Vérifie que tous les champs sont conservés.
    assert bilan["a_faire"] == ["Tour ajoutée."]                         # Vérifie le report dans À FAIRE.
    return 1                                                             # Compte 1 essai.


# Vérifie la modification individuelle de chaque champ reconnu sur un lieu.
def test_lieu_modifie_tous_champs() -> int:
    nb = 0                                                               # Compteur d'essais de champs.
    cas_champs = [                                                       # (champ, avant, apres, doit_aller_en_bible).
        ("nom", "Valcreux", "Valcreux-le-Bas", True),
        ("surnom", "vallée", "grand bourg", False),
        ("region", "Les Hautes Terres", "", False),
        ("type", "village", "ville", False),
        ("lieu_parent", "", "hautegarde", False),
        ("etat_jeu", "fait", "prevu", False),
        ("visible_joueur", True, False, False),
        ("niveau", 2, None, False),
        ("x", 13, 18.5, False),
        ("y", 73, 77.25, False),
        ("role", "Village de départ", "Nouveau rôle", True),
        ("details", "Détails initiaux.", "Nouveaux détails.", True),
        ("quartiers", ["Place"], ["Place", "Port"], True),
        ("pnj", ["Aldren"], ["Aldren", "Brenna"], True),
        ("evenements", [], ["Fête"], True),
        ("missions", [], ["m1", "m2"], True),
        ("remarque", "", "Note pour Claude", False),
    ]
    for champ, avant, apres, en_bible in cas_champs:                     # Teste chaque champ séparément.
        op = {"type": "lieu_modifie", "id": "valcreux", "champs": {champ: {"avant": avant, "apres": apres}}}  # Opération unitaire.
        donnees, bilan = appliquer_valide([op])                          # Applique la modification.
        lieu = appliquer_histoire.trouver_par(donnees["lieux"], "id", "valcreux")  # Récupère le lieu modifié.
        assert lieu[champ] == apres, f"Champ {champ} non mis à jour."    # Vérifie la nouvelle valeur.
        assert bool(bilan["a_faire"]) == en_bible, f"Report bible inattendu pour {champ}"  # Vérifie le filtre bible.
        nb += 1                                                          # Incrémente le compteur d'essais.
    return nb                                                            # Retourne le nombre d'essais exécutés.


# Vérifie le retrait d'un lieu et la suppression automatique des traits reliés.
def test_lieu_retire() -> int:
    donnees, bilan = appliquer_valide([{"type": "lieu_retire", "id": "valcreux", "dit": "Valcreux retiré."}])  # Retire Valcreux.
    assert appliquer_histoire.trouver_par(donnees["lieux"], "id", "valcreux") is None  # Vérifie la disparition du lieu.
    assert appliquer_histoire.trouver_par(donnees["traits"], "id", "route_depart") is None  # Vérifie la suppression de la route liée.
    assert bilan["a_faire"] == ["Valcreux retiré."]                      # Vérifie le report bible.
    return 1                                                             # Compte 1 essai.


# Vérifie l'ajout de traits avec importance, largeur (paliers et nombre), distance manuelle et points.
def test_trait_ajoute_champs() -> int:
    nb = 0                                                               # Compteur d'essais.
    for imp in ("grande", "chemin", "sentier"):                          # Teste les 3 importances de route.
        tid = f"route_{imp}"                                             # Identifiant unique par essai.
        trait = {                                                        # Route complète avec distance manuelle.
            "id": tid, "genre": "route", "mode": "cases", "de": "valcreux", "vers": "hautegarde",
            "importance": imp, "distance": 3.5 if imp == "grande" else 0, "points": [[25, 60], {"x": 50, "y": 50}],
        }
        donnees, _ = appliquer_valide([{"type": "trait_ajoute", "id": tid, "trait": trait}])  # Applique l'ajout.
        cree = appliquer_histoire.trouver_par(donnees["traits"], "id", tid)  # Relit le trait ajouté.
        assert cree == trait                                             # Vérifie l'enregistrement exact.
        nb += 1                                                          # Incrémente le compteur.

    for larg in ("fine", "moyenne", "large", "fleuve", 18.5):            # Teste chaque largeur de rivière et une largeur continue.
        tid = f"riv_{larg}"                                              # Identifiant unique par essai.
        trait = {                                                        # Rivière en tracé libre.
            "id": tid, "genre": "riviere", "mode": "libre", "de": "", "vers": "",
            "largeur": larg, "points": [[10, 20], [15, 45]],
        }
        donnees, _ = appliquer_valide([{"type": "trait_ajoute", "id": tid, "trait": trait}])  # Applique l'ajout.
        cree = appliquer_histoire.trouver_par(donnees["traits"], "id", tid)  # Relit le trait ajouté.
        assert cree["largeur"] == larg                                   # Vérifie la largeur enregistrée.
        nb += 1                                                          # Incrémente le compteur.
    return nb                                                            # Retourne le total des essais de trait_ajoute.


# Vérifie le retrait simple d'un trait.
def test_trait_retire() -> int:
    donnees, bilan = appliquer_valide([{"type": "trait_retire", "id": "route_depart", "dit": "Route retirée."}])  # Retire la route.
    assert appliquer_histoire.trouver_par(donnees["traits"], "id", "route_depart") is None  # Vérifie la suppression.
    assert not bilan["a_faire"]                                          # Un trait ne va pas dans À FAIRE.
    return 1                                                             # Compte 1 essai.


# Vérifie qu'un trait modifié (retrait + ajout du MÊME id) passe même si l'ajout est listé avant le retrait.
def test_trait_modifie_meme_id() -> int:
    trait_maj = {                                                        # Nouvelle version du trait existant avec le même id.
        "id": "route_depart", "genre": "route", "mode": "cases", "de": "valcreux", "vers": "hautegarde",
        "importance": "grande", "distance": 4.0, "points": [[22, 65], [45, 52]],
    }
    ops = [                                                              # Place volontairement trait_ajoute AVANT trait_retire.
        {"type": "trait_ajoute", "id": "route_depart", "trait": trait_maj, "dit": "Route modifiée (ajout)."},
        {"type": "trait_retire", "id": "route_depart", "dit": "Route modifiée (retrait)."},
    ]
    donnees, _ = appliquer_valide(ops)                                   # Doit trier trait_retire avant trait_ajoute.
    maj = appliquer_histoire.trouver_par(donnees["traits"], "id", "route_depart")  # Relit le trait final.
    assert maj == trait_maj                                              # Vérifie que la nouvelle version est bien en place.
    return 1                                                             # Compte 1 essai.


# Vérifie l'ajout de régions (avec >= 3 sommets et avec 0 sommet).
def test_region_ajoutee() -> int:
    reg_terre = {                                                        # Région terrestre avec 3 sommets.
        "id": "marais", "nom": "Marais", "type": "terre", "couleur": "#7ab858",
        "points": [{"x": 20, "y": 20}, {"x": 35, "y": 20}, {"x": 30, "y": 35}],
    }
    reg_lac = {                                                          # Région aquatique sans sommet pour le moment.
        "id": "mer_est", "nom": "Mer de l'Est", "type": "eau", "couleur": "#4A90E2", "points": [],
    }
    donnees, _ = appliquer_valide([                                      # Ajoute les deux régions.
        {"type": "region_ajoutee", "id": "marais", "region": reg_terre},
        {"type": "region_ajoutee", "id": "mer_est", "region": reg_lac},
    ])
    assert appliquer_histoire.trouver_par(donnees["regions"], "id", "marais") == reg_terre  # Vérifie la région terre.
    assert appliquer_histoire.trouver_par(donnees["regions"], "id", "mer_est") == reg_lac   # Vérifie la région eau.
    return 2                                                             # Compte 2 essais.


# Vérifie la modification d'une région et la préservation des champs existants (comme description).
def test_region_modifiee_garde_description() -> int:
    reg_envoyee = {                                                      # Objet envoyé par suivi_carte.js (sans description).
        "id": "hautes_terres", "nom": "Hautes Terres Renommées", "type": "terre",
        "couleur": "#c95b48", "points": [{"x": 12, "y": 12}, {"x": 82, "y": 12}, {"x": 52, "y": 82}],
    }
    donnees, _ = appliquer_valide([{"type": "region_modifiee", "id": "hautes_terres", "region": reg_envoyee}])  # Applique la modif.
    reg = appliquer_histoire.trouver_par(donnees["regions"], "id", "hautes_terres")  # Relit la région mise à jour.
    assert reg["nom"] == "Hautes Terres Renommées"                       # Vérifie le nouveau nom.
    assert reg["couleur"] == "#c95b48"                                   # Vérifie la nouvelle couleur.
    assert reg["description"] == "Description précieuse à conserver."    # Vérifie que description n'a pas été perdue.
    return 1                                                             # Compte 1 essai.


# Vérifie le retrait d'une région.
def test_region_retiree() -> int:
    donnees, _ = appliquer_valide([{"type": "region_retiree", "id": "hautes_terres"}])  # Retire la région.
    assert appliquer_histoire.trouver_par(donnees["regions"], "id", "hautes_terres") is None  # Vérifie la suppression.
    return 1                                                             # Compte 1 essai.


# Vérifie la modification du contour du monde.
def test_contour_modifie() -> int:
    nouveau_contour = [{"x": 2, "y": 20}, {"x": 50, "y": 4}, {"x": 96, "y": 45}, {"x": 40, "y": 96}]  # 4 sommets valides.
    donnees, _ = appliquer_valide([{"type": "contour_modifie", "contour": nouveau_contour}])  # Applique le contour.
    assert donnees["contour"] == nouveau_contour                         # Vérifie l'enregistrement.
    return 1                                                             # Compte 1 essai.


# Vérifie la modification des couleurs de types de lieux.
def test_couleurs_types_modifiees() -> int:
    base = base_carte_exemple()                                          # Part d'une base avec une clé personnalisée.
    base["couleurs_types"] = {"village": "#6e4427"}                      # Couleur existante à conserver si non modifiée.
    donnees, _ = appliquer_valide([{"type": "couleurs_types_modifiees", "couleurs_types": {"ville": "#AA1122"}}], base)  # Applique.
    assert donnees["couleurs_types"]["ville"] == "#aa1122"               # Vérifie la normalisation en minuscules.
    assert donnees["couleurs_types"]["village"] == "#6e4427"             # Vérifie la préservation des autres entrées.
    return 1                                                             # Compte 1 essai.


# Vérifie la modification de la visibilité des types en mode jeu (deux variantes de nom).
def test_types_visibles_modifies() -> int:
    nb = 0                                                               # Compteur d'essais.
    for type_op in ("types_visibles_modifies", "types_visibles_modifiees"):  # Teste les deux orthographes possibles.
        donnees, _ = appliquer_valide([{"type": type_op, "types_visibles": {"secret": True, "donjon": False}}])  # Applique.
        assert donnees["types_visibles"]["secret"] is True               # Vérifie secret activé.
        assert donnees["types_visibles"]["donjon"] is False              # Vérifie donjon masqué.
        assert donnees["types_visibles"]["ville"] is True                # Vérifie préservation des autres catégories.
        nb += 1                                                          # Incrémente le compteur.
    return nb                                                            # Retourne 2 essais.


# Vérifie les refus avec message clair pour chaque champ inconnu ou valeur invalide.
def test_refus_validation() -> int:
    cas_refus = [                                                        # Liste de (operation_invalide, fragment_message).
        ({"type": "lieu_ajoute", "lieu": {"id": "x", "nom": "X", "champ_bizarre": 1}}, "champ inconnu"),
        ({"type": "lieu_modifie", "id": "valcreux", "champs": {"champ_bizarre": {"avant": None, "apres": 1}}}, "champ inconnu"),
        ({"type": "lieu_ajoute", "lieu": {"id": "x", "nom": "X", "x": float("nan"), "y": 10}}, "coordonnée"),
        ({"type": "lieu_modifie", "id": "valcreux", "champs": {"y": {"avant": 73, "apres": float("inf")}}}, "coordonnée"),
        ({"type": "lieu_modifie", "id": "valcreux", "champs": {"x": {"avant": 13, "apres": True}}}, "coordonnée"),
        ({"type": "lieu_modifie", "id": "valcreux", "champs": {"niveau": {"avant": 2, "apres": 9}}}, "niveau invalide"),
        ({"type": "lieu_modifie", "id": "valcreux", "champs": {"visible_joueur": {"avant": True, "apres": "oui"}}}, "visible_joueur"),
        ({"type": "lieu_modifie", "id": "valcreux", "champs": {"etat_jeu": {"avant": "fait", "apres": "inconnu"}}}, "état du jeu"),
        ({"type": "lieu_modifie", "id": "valcreux", "champs": {"type": {"avant": "village", "apres": "vaisseau"}}}, "type de lieu"),
        ({"type": "trait_ajoute", "trait": {"id": "t1", "genre": "route", "mode": "libre", "points": [], "inconnu": 1}}, "champ inconnu"),
        ({"type": "trait_ajoute", "trait": {"id": "t1", "genre": "route", "mode": "libre", "points": [], "importance": "autoroute"}}, "importance inconnue"),
        ({"type": "trait_ajoute", "trait": {"id": "t1", "genre": "riviere", "mode": "libre", "points": [], "largeur": "geant"}}, "largeur invalide"),
        ({"type": "trait_ajoute", "trait": {"id": "t1", "genre": "riviere", "mode": "libre", "points": [], "largeur": 0}}, "largeur invalide"),
        ({"type": "trait_ajoute", "trait": {"id": "t1", "genre": "route", "mode": "cases", "de": "valcreux", "vers": "hautegarde", "distance": -2}}, "distance invalide"),
        ({"type": "trait_ajoute", "trait": {"id": "t1", "genre": "route", "mode": "libre", "points": [[float("nan"), 10]]}}, "points de tracé invalides"),
        ({"type": "region_ajoutee", "region": {"id": "r1", "nom": "R1", "points": [], "extra": 1}}, "champ inconnu"),
        ({"type": "region_modifiee", "id": "hautes_terres", "region": {"id": "hautes_terres", "nom": "OK", "extra": 1}}, "champ inconnu"),
        ({"type": "region_ajoutee", "region": {"id": "r1", "nom": "   ", "points": []}}, "nom de région invalide"),
        ({"type": "region_ajoutee", "region": {"id": "r1", "nom": "R1", "points": [{"x": 1, "y": 2}, {"x": 3, "y": 4}]}}, "0 point ou au moins 3 points"),
        ({"type": "region_ajoutee", "region": {"id": "r1", "nom": "R1", "couleur": "rouge", "points": []}}, "couleur invalide"),
        ({"type": "contour_modifie", "contour": [{"x": 1, "y": 2}, {"x": 3, "y": 4}]}, "contour invalide"),
        ({"type": "couleurs_types_modifiees", "couleurs_types": {"ville": "#12345"}}, "couleur invalide"),
        ({"type": "couleurs_types_modifiees", "couleurs_types": {"planete": "#123456"}}, "type de lieu inconnu"),
        ({"type": "types_visibles_modifies", "types_visibles": {"ville": "oui"}}, "visibilité invalide"),
        ({"type": "types_visibles_modifies", "types_visibles": {"planete": True}}, "type de lieu inconnu"),
        ({"type": "operation_imaginaire"}, "type d'opération inconnu"),
    ]
    for op, fragment in cas_refus:                                       # Vérifie chaque cas de refus.
        verifier_refus(op, fragment)                                     # Exécute et contrôle le message d'erreur.
    return len(cas_refus)                                                # Retourne le nombre de cas testés.


# Vérifie le mode --essai et l'écriture sur une copie temporaire de carte.json (jamais sur l'original).
def test_fichier_temporaire_et_essai() -> int:
    with tempfile.TemporaryDirectory() as dossier:                       # Crée un dossier temporaire isolé.
        racine_tmp = Path(dossier)                                       # Chemin du dossier temporaire.
        copie_carte = racine_tmp / "carte.json"                          # Chemin de la copie temporaire de carte.json.
        fichier_notes = racine_tmp / "notes.json"                        # Chemin du fichier temporaire de notes.
        shutil.copy2(appliquer_histoire.CARTE, copie_carte)              # Copie carte.json sans jamais toucher à l'original.
        brut_avant = copie_carte.read_text(encoding="utf-8")             # Mémorise le texte exact avant essai.
        donnees_carte = json.loads(brut_avant)                           # Charge les données pour construire des ops cohérentes.
        reg_ht = appliquer_histoire.trouver_par(donnees_carte["regions"], "id", "hautes_terres")  # Récupère une vraie région.
        desc_origine = reg_ht.get("description")                         # Mémorise sa description dans carte.json.
        ops = [                                                          # Ops représentatives sur la copie.
            {
                "type": "region_modifiee",
                "id": "hautes_terres",
                "region": {
                    "id": "hautes_terres",
                    "nom": "Les Hautes Terres",
                    "type": "terre",
                    "couleur": "#a66bbe",
                    "points": reg_ht["points"],
                },
            },
            {"type": "couleurs_types_modifiees", "couleurs_types": {"village": "#123456"}},
            {"type": "types_visibles_modifies", "types_visibles": {"secret": True}},
            {"type": "decors_modifies", "decors": [{"id": "d1", "sorte": "idee", "x": 1, "y": 2.5, "taille": 1, "texte": "Un volcan"}]},
            {"type": "lieu_modifie", "id": "valcreux", "champs": {
                "icone": {"avant": "", "apres": "tour"}, "taille": {"avant": None, "apres": 1.5}, "danger": {"avant": None, "apres": 3},
                "ambiance": {"avant": "", "apres": "Calme"}, "a_faire": {"avant": [], "apres": ["✔ Place"]}}},
        ]
        fichier_notes.write_text(json.dumps(faire_notes(ops), ensure_ascii=False, indent="\t"), encoding="utf-8")  # Écrit la note.

        bilan_essai = appliquer_histoire.appliquer_fichier_carte(fichier_notes, copie_carte, essai=True)  # Simule avec essai=True.
        assert not bilan_essai["refuses"], f"Refus en mode essai : {bilan_essai['refuses']}"  # Vérifie zéro refus.
        assert copie_carte.read_text(encoding="utf-8") == brut_avant, "Le mode --essai ne doit rien écrire."  # Vérifie aucune écriture.

        bilan = appliquer_histoire.appliquer_fichier_carte(fichier_notes, copie_carte, essai=False)  # Applique sur la copie.
        assert not bilan["refuses"], f"Refus à l'application : {bilan['refuses']}"  # Vérifie zéro refus.
        apres = json.loads(copie_carte.read_text(encoding="utf-8"))      # Relit la copie mise à jour.
        reg_apres = appliquer_histoire.trouver_par(apres["regions"], "id", "hautes_terres")  # Relit la région modifiée.
        assert reg_apres["couleur"] == "#a66bbe"                         # Vérifie la couleur enregistrée.
        assert reg_apres.get("description") == desc_origine              # Vérifie que description d'origine reste intacte.
        assert apres["couleurs_types"]["village"] == "#123456"           # Vérifie les couleurs enregistrées.
        assert apres["decors"][0]["texte"] == "Un volcan"                # Vérifie le décor posé.
        assert any("Un volcan" in x for x in bilan["a_faire"])           # L'idée doit être signalée à Claude.
        valcreux = appliquer_histoire.trouver_par(apres["lieux"], "id", "valcreux")  # Relit le lieu modifié.
        assert (valcreux["icone"], valcreux["taille"], valcreux["danger"], valcreux["a_faire"]) == ("tour", 1.5, 3, ["✔ Place"])  # Vérifie les nouveaux champs.
        refus = appliquer_histoire.appliquer_notes_carte(apres, faire_notes([{"type": "decors_modifies", "decors": [{"id": "d1"}]}]))  # Décor incomplet.
        assert refus["refuses"], "Un décor incomplet doit être refusé."  # Vérifie le refus.
        assert apres["types_visibles"]["secret"] is True                 # Vérifie types_visibles enregistré.
    return 1                                                             # Compte 1 essai complet sur fichier temporaire.


# Lance l'ensemble des essais et affiche le bilan final.
def main() -> None:
    sys.stdout.reconfigure(encoding="utf-8")                             # Force la sortie UTF-8 sous Windows.
    total = 0                                                            # Compteur total des essais réussis.
    total += test_lieu_ajoute_complet()                                  # Teste lieu_ajoute complet.
    total += test_lieu_modifie_tous_champs()                             # Teste lieu_modifie sur chaque champ.
    total += test_lieu_retire()                                          # Teste lieu_retire.
    total += test_trait_ajoute_champs()                                  # Teste trait_ajoute (importance, largeur, distance, points).
    total += test_trait_retire()                                         # Teste trait_retire.
    total += test_trait_modifie_meme_id()                                # Teste trait modifié (retrait puis ajout du même id).
    total += test_region_ajoutee()                                       # Teste region_ajoutee.
    total += test_region_modifiee_garde_description()                    # Teste region_modifiee + préservation de description.
    total += test_region_retiree()                                       # Teste region_retiree.
    total += test_contour_modifie()                                      # Teste contour_modifie.
    total += test_couleurs_types_modifiees()                             # Teste couleurs_types_modifiees.
    total += test_types_visibles_modifies()                              # Teste types_visibles_modifies.
    total += test_refus_validation()                                     # Teste tous les refus de validation.
    total += test_fichier_temporaire_et_essai()                          # Teste --essai et la copie temporaire de carte.json.
    print(f"OK : {total} essais")                                        # Affiche le résultat attendu.


if __name__ == "__main__":                                               # Exécute main() uniquement en lancement direct.
    main()                                                               # Appelle la fonction principale.
