# Chasse aux bugs — Zone « Dialogues » (2026-12-17)

Zone vérifiée : bac à sable des dialogues (`F5` / `aller bac dialogues`), moteur de dialogues à choix, affinités, boîte de dialogue, barre rapide pendant les dialogues et onglet « Liens » du journal.

Tests exécutés (tous verts, 0 échec) :
- `outils\tests_court.bat test_dialogues` → `RÉSULTAT : 13 tests, 13 réussis, 0 échoués.`
- `outils\tests_court.bat test_interface` → `RÉSULTAT : 4 tests, 4 réussis, 0 échoués.`
- `outils\tests_court.bat test_barre_rapide` → `RÉSULTAT : 5 tests, 5 réussis, 0 échoués.`
- `outils\tests_court.bat test_emotes` → `RÉSULTAT : 9 tests, 9 réussis, 0 échoués.`

Aucun bug bloquant (🔴) ni majeur (🟠) trouvé sur le parcours du guide. 3 points mineurs (🟢) relevés :

1. 🟢 **Message de retour de `essai 4` incohérent avec le palier réel**
   - **Où :** `jeu/essai/bac_a_sable_dialogues.gd:80` (vs `104-106`)
   - **Ce qui est faux :** `essai 4` répond `"Tout recommence : affinités à « Connaissance », choix oubliés, heure et météo normales."`, alors que `recommencer()` remet les 3 personnages au palier `« Inconnu »` (et les retire de l'onglet « Liens » jusqu'à ce qu'on leur reparle).
   - **Preuve :** `jeu/essai/bac_a_sable_dialogues.gd:80` vs `105-106` (`Amitie.valeurs.erase(nom)` et `Amitie.rencontres.erase(nom)`), combiné à `jeu/systemes/amitie.gd:124-126` (`if not connu(nom): return INCONNU`).
   - **Correction proposée :** Remplacer `« Connaissance »` par `« Inconnu »` dans le message de la ligne 80 (ou conserver `rencontres` si « Connaissance » est souhaité).

2. 🟢 **`recommencer()` (`essai 4`) oublie d'effacer `Amitie.lieux`**
   - **Où :** `jeu/essai/bac_a_sable_dialogues.gd:103-111`
   - **Ce qui est faux :** `recommencer()` efface `Amitie.valeurs`, `Amitie.rencontres` et `Dialogues.vus` pour Pell, Dame Horace et Nella, mais laisse leur entrée dans `Amitie.lieux` (lieu de première rencontre).
   - **Preuve :** `jeu/essai/bac_a_sable_dialogues.gd:104-109` (pas d'appel à `Amitie.lieux.erase(nom)`), et `jeu/systemes/amitie.gd:79` (`if lieu != "" and not lieux.has(nom): lieux[nom] = lieu`).
   - **Correction proposée :** Ajouter `Amitie.lieux.erase(nom)` dans la boucle `for nom in [PELL, HORACE, NELLA]:` de `recommencer()`.

3. 🟢 **Commentaires obsolètes sur les touches du bac à sable**
   - **Où :** `jeu/dialogues/essai.gd:4` et `jeu/dialogues/essai.gd:37`
   - **Ce qui est faux :** Les commentaires en tête de fichier et au-dessus de Nella indiquent encore `(touches 1 et 2)` et `(touches 3 = +1, 5 = -1)` au lieu de `² puis essai 1/2/3/5` (les touches 1 à 4 servent désormais à la barre rapide).
   - **Preuve :** `jeu/dialogues/essai.gd:4` et `37`, comparé à `jeu/essai/bac_a_sable_dialogues.gd:7-8,11`.
   - **Correction proposée :** Mettre à jour ces deux commentaires dans `jeu/dialogues/essai.gd` pour mentionner `² puis essai 1/2/3/5`.
