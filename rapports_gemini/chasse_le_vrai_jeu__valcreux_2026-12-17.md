# Chasse aux bugs : Le vrai jeu — Valcreux (2026-12-17)

## Vérifications effectuées
- Code lu : `jeu/cartes/valcreux/valcreux.gd`, `jeu/cartes/valcreux/horaires_valcreux.gd`, `jeu/dialogues/valcreux.gd`, `jeu/cartes/valcreux/interieurs/maison_aldren.gd`, `jeu/personnages/pnj.gd`, `jeu/systemes/donnees_quetes.gd`, `tests/test_valcreux.gd` (plus vérifications ciblées des 6 intérieurs ouverts, des 3 sorties et des retours depuis `lisiere.gd`, `champs.gd`, `provisoire_route.tscn`).
- Tests lancés (`outils\tests_court.bat`) :
  - `test_valcreux` : 8 tests, 8 réussis, 0 échoués.
  - `test_horaires_valcreux` : 10 tests, 10 réussis, 0 échoués.
  - `test_trajets_pnj` : 5 tests, 5 réussis, 0 échoués.
  - `test_interieurs` : 7 tests, 7 réussis, 0 échoués.
  - `test_lampes_panneaux` : 6 tests, 6 réussis, 0 échoués.
  - `test_dialogues` : 13 tests, 13 réussis, 0 échoués.
  - `test_quetes` : 10 tests, 10 réussis, 0 échoués.

## Problèmes trouvés (du plus grave au moins grave)

1. **🟠 Indication fausse pour la quête « Le chapeau de Léna » (sud/champs au lieu de ouest/potager d'Aldren)**
   - **Où :** `jeu/dialogues/valcreux.gd:101`, `jeu/systemes/donnees_quetes.gd:37` et `jeu/cartes/valcreux/valcreux.gd:219`
   - **Ce qui est faux :** Léna et le journal de quête disent au joueur de chercher le chapeau rouge « vers le sud, du côté des champs », alors que l'épouvantail qui déclenche le souvenir `"chapeau"` se trouve dans le potager de Maître Aldren à l'ouest du village (`Vector2i(7, 20)`), de l'autre côté du pont, et qu'il n'y a aucun épouvantail dans `champs.gd`.
   - **Preuve :**
     - `jeu/dialogues/valcreux.gd:101` : `"Le vent l'a emporté vers le sud, du côté des champs. Il est rouge, avec un ruban !"`
     - `jeu/systemes/donnees_quetes.gd:37` : `"Cherche le chapeau rouge de Léna : le vent l'a emporté vers les champs, au sud."`
     - `jeu/cartes/valcreux/valcreux.gd:219` : `_poser("epouvantail", Vector2i(7, 20), 0, true)`
   - **Correction proposée :** Corriger les deux textes pour indiquer le potager de Maître Aldren (à l'ouest, après le pont), ou poser un épouvantail au sud dans `champs.gd`.

2. **🟢 Réplique de Maître Aldren incohérente entre 17 h et 19 h**
   - **Où :** `jeu/cartes/valcreux/valcreux.gd:500` et `jeu/cartes/valcreux/horaires_valcreux.gd:90`
   - **Ce qui est faux :** À 17 h 00, Maître Aldren quitte `MaisonDoyen` pour rentrer chez lui (`MaisonAldren`), mais avant 19 h 00 (début des répliques du soir) il continue de dire `"Je vais voir le doyen. Ne fais pas de bêtises, compris ?"` alors qu'il en revient.
   - **Preuve :** `jeu/cartes/valcreux/horaires_valcreux.gd:90` (`[17.0, "MaisonAldren", "entrer"]`) et `jeu/cartes/valcreux/valcreux.gd:500` (`["Je vais voir le doyen. Ne fais pas de bêtises, compris ?", ...]`).
   - **Correction proposée :** Déplacer cette réplique dans `jeu/dialogues/valcreux.gd` avec une condition horaire (avant 17 h) ou adapter sa réplique d'après-midi.
