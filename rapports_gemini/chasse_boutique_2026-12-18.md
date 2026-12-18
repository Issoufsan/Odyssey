# Chasse aux bugs — Zone « Boutique » (`bac_a_sable_boutique`)

Vérifications effectuées :
- Lecture du code de la zone ([bac_a_sable_boutique.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/essai/bac_a_sable_boutique.gd)), des règles et données de boutique ([boutique.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/objets/boutique.gd), [donnees_boutiques.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/objets/donnees_boutiques.gd)), de la fenêtre boutique ([fenetre_boutique.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/fenetre_boutique.gd)), et de la quête `essai_gateau` ([donnees_quetes.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/systemes/donnees_quetes.gd)).
- Exécution des tests de la zone : `outils\tests_court.bat test_boutique` (12/12 réussis) et `outils\tests_court.bat test_quetes` (10/10 réussis).
- Aucun bug bloquant (🔴) trouvé sur le parcours principal : prise de quête, journal (`J`), achat/vente (clic, `E`, `Maj`), refus sans assez de pièces, baisse des prix avec l'amitié (`essai 2`), et fin de quête chez Maëlle fonctionnent comme attendu.

## Points relevés (du plus grave au moins grave)

1. 🟠 **60 pièces redonnées après chargement d'une sauvegarde**
   - **Où :** `jeu/essai/bac_a_sable_boutique.gd:28` et `68-70`
   - **Ce qui est faux :** `static var pieces_donnees := false` n'est ni sauvegardée dans `Sauvegarde`, ni réinitialisée lors d'un chargement/nouvelle partie. Si le joueur sauvegarde dans le bac à sable après avoir reçu les 60 pièces, quitte le jeu puis recharge sa sauvegarde, `pieces_donnees` redevient `false` et `_ready()` redonne 60 pièces.
   - **Preuve :** `static var pieces_donnees := false` (`bac_a_sable_boutique.gd:28`) et `if not pieces_donnees: pieces_donnees = true; Sac.ajouter(Sac.PIECES, PIECES_DEPART)` (`bac_a_sable_boutique.gd:68-70`), absent de `jeu/systemes/sauvegarde.gd`.
   - **Correction proposée :** Stocker cet état dans `Emotes.souvenirs` (sauvegardé automatiquement) au lieu d'une `static var`.

2. 🟢 **`essai 3` (`recommencer()`) ne réinitialise pas l'amitié de Maëlle**
   - **Où :** `jeu/essai/bac_a_sable_boutique.gd:91-97`
   - **Ce qui est faux :** La quête `essai_gateau` donne `+1` d'amitié avec Maëlle à la fin (`"gain": {"pieces": 10, "amitie": {"Maëlle": 1}}`), mais `recommencer()` ne remet à 5 que l'amitié de `MARCHANDE` (« Marchande d'essai »), pas celle de `GARDE` (« Maëlle »).
   - **Preuve :** `Amitie.regler(MARCHANDE, Amitie.DEPART)` à la ligne 97 de `bac_a_sable_boutique.gd` sans appel équivalent pour `GARDE`, alors que `donnees_quetes.gd:52` modifie l'amitié de `"Maëlle"`.
   - **Correction proposée :** Ajouter `Amitie.regler(GARDE, Amitie.DEPART)` dans `recommencer()`.

3. 🟢 **Connexion `choisi` persistante si le dialogue marchand est fermé sans choix**
   - **Où :** `jeu/personnages/heros.gd:169`
   - **Ce qui est faux :** Lorsqu'on parle à un marchand, la lambda ouvrant la boutique est connectée à `monde.dialogue.choisi` avec `CONNECT_ONE_SHOT`. Si la boîte de dialogue est fermée par code (`fermer()`) ou remplacée sans émettre `choisi`, la lambda reste connectée et ouvrira la boutique au prochain choix d'index `0` d'un autre dialogue.
   - **Preuve :** `monde.dialogue.choisi.connect(func(i): if i == 0: FenetreBoutique.ouvrir_boutique(monde, id_marchand), CONNECT_ONE_SHOT)` (`heros.gd:169`) sans déconnexion sur `monde.dialogue.fini`.
   - **Correction proposée :** Déconnecter la lambda sur `monde.dialogue.fini` (ou passer par une fonction nommée déconnectée à la fermeture).
