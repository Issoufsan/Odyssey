# Plan de préparation : Agrandir Valcreux (84 × 64)

## 1. Comment la carte est construite aujourd'hui

Source principale : `jeu/cartes/valcreux/valcreux.gd` (560 lignes, étend `Zone`).

### Taille et bords
- **Dimensions** : `LARGEUR := 56` et `HAUTEUR := 44` (en cases de `Personnage.TAILLE_CASE` = 32 px), centrée autour de `PLACE := Vector2(26, 21)`, avec graine fixe `hasard.seed = 2026`.
- **Où se règlent les bords** : `Zone.bords_en_cases()` (`jeu/monde/zone.gd`) renvoie `sol.get_used_rect()`. Ce sont donc les cellules peintes sur `$Sol` dans `_sol()` qui fixent les limites de la carte et celles de la caméra (`bords_en_pixels()`).
- **Ordre de construction dans `_ready()`** :
  1. `_sol()` : herbe sur `$Sol`, taches `HerbeHaute`, chemins `Terre` (`Terrain.chemin` / `Terrain.courbe`), ruisseau `Eau` (`cases_eau`), remplissage de `cases_chemin` et `pris`.
  2. `super()` (`zone.gd`) : calques et tri Y.
  3. `_maisons()` : pose les bâtiments.
  4. `_place_et_rues()` : mobilier de place, `LAMPES_ROUTE` (`x = 30, 39, 48`, `y = 19`), `AUTRES_LAMPES`, `torche` devant la forge, réservation de `PANNEAUX`.
  5. `_coins_de_vie()` : enclos, cultures, cimetière, objets de métiers et `_pont(14, 2)` (pont large sur les rangées 14 et 15).
  6. `_foret()` : bordure boisée bloquante autour des 4 bords (épaisseur ondulante), trouée uniquement aux rectangles `sorties` (`Rect2i(27, 0, 6, 6)`, `Rect2i(50, 18, 6, 6)`, `Rect2i(17, 38, 6, 6)`) et sur `cases_eau`, plus quelques arbres isolés.
  7. `_village_vivant()` : petits décors posés via `_poser_si_possible()` (vérifie `bords_en_cases()`, `cases_chemin == 15`, `cases_eau`, portes + case devant, `cases_pont`, `occupants`).
  8. `_herbe_et_fleurs()` : fleurs, touffes d'herbe haute, cailloux, rochers sur les cases libres hors `pris` ; bloque ensuite `cases_eau` sauf `cases_pont`.
  9. `_sorties()` et `_panneaux()` : pose les `Sortie`, puis les `PanneauDirection` (texte calculé automatiquement vers toutes les sorties + `PLACE` / `aldren`).
  10. `_villageois()`, `_animaux()`, `bloquer_pointes_d_eau(...)`, `Flaques.new()`.

### Les maisons
- **Pose** : `_maison(x, bas, largeur, porte, reglages)` place le coin bas-gauche du mur en `(x, bas)` et la porte en `(x + porte, bas)`. Chaque maison marque `pris` sur `dx in [-1, largeur]` et `dy in [-6, 0]` (mur, toit et pourtour).
- **Les 13 bâtiments actuels** :
  - Ouest (après le pont) : `MaisonAldren` (3, 15, larg. 6, porte 3, intérieur).
  - Nord-ouest de la place : `Boulangerie` (19, 16, intérieur), `MaisonBram` (25, 16).
  - Rang nord de la grand-rue : `Auberge` (31, 19, intérieur), `Chapelle` (38, 15, intérieur), `MaisonMira` (44, 19), `MaisonLena` (49, 19).
  - Rang sud de la grand-rue : `Forge` (31, 28, intérieur), `MaisonSana` (38, 28), `MaisonRoland` (43, 28), `MaisonJoren` (48, 28).
  - Sud-ouest : `Echoppe` (19, 28, intérieur), `MaisonDoyen` (25, 36).
- **Lien avec horaires et intérieurs** :
  - `valcreux.gd` (`_villageois()`) et `horaires_valcreux.gd` retrouvent la maison par son `noeud` (`m.name`).
  - `jeu/cartes/valcreux/interieurs/interieur.gd` renvoie automatiquement vers `valcreux.tscn` sur `case_dehors` (pas de coordonnée en dur).

### Les sorties actuelles (aller et retour)
- **Nord (`VersLisiere`)** : `Rect2i(27, 0, 6, 1)` -> `lisiere.tscn` en `Vector2i(30, 27)` (regard `UP`). Retour dans `lisiere.gd` -> `Vector2i(30, 2)` (regard `DOWN`).
- **Est (`VersHautegarde`)** : `Rect2i(55, 18, 1, 6)` -> `provisoire_route.tscn` en `Vector2i(1, 10)` (regard `RIGHT`, `trajet_long = true`). Retour dans `provisoire_route.tscn` -> `Vector2i(54, 20)` (regard `LEFT`).
- **Sud (`VersChamps`)** : `Rect2i(17, 43, 6, 1)` -> `champs.tscn` en `Vector2i(19, 2)` (regard `DOWN`). Retour dans `champs.gd` -> `Vector2i(19, 42)` (regard `UP`).

---

## 2. Découpage en petites tâches (dans l'ordre)

### Tâche 1 : Passer la grille à 84 × 64 et recaler le sol, le ruisseau et les rues larges
- **Fichiers** : `jeu/cartes/valcreux/valcreux.gd` (`LARGEUR`, `HAUTEUR`, `PLACE`, `_sol()`, `_foret()`).
- **Ce qui doit marcher à la fin** :
  - La carte fait 84 × 64 cases (`$Sol` rempli sur toute la surface).
  - La place, la grand-rue et les rues secondaires sont élargies (rues larges, sans goulot d'étranglement).
  - Le ruisseau traverse la carte du nord au sud sans pointe d'eau bloquante aux passages, et `_foret()` laisse ouvertes les trouées des sorties.
- **Tests à lancer** : `outils\tests_court.bat test_eau`, `outils\tests_court.bat test_valcreux`.

### Tâche 2 : Repositionner maisons, décors, animaux, lampadaires et panneaux + mettre à jour les horaires
- **Fichiers** :
  - `jeu/cartes/valcreux/valcreux.gd` (`_maisons()`, `_place_et_rues()`, `_coins_de_vie()`, `_village_vivant()`, `_herbe_et_fleurs()`, `_panneaux()`, `_animaux()`, `LAMPES_ROUTE`, `AUTRES_LAMPES`, `PANNEAUX`)
  - `jeu/cartes/valcreux/horaires_valcreux.gd` (toutes les constantes de lieux : `PLACE_ENFANTS`, `PLACE_ADULTES`, `ETAL_LEGUMES`, `MARCHE`, `BANC`, `DEVANT_BOULANGERIE`, `FORGE_DEHORS`, `MOUTONS`, `GRAND_RUE`, `CHEMIN_NORD`, `CIMETIERE`)
  - Tests avec coordonnées/zones en dur à aligner si déplacées : `tests/test_lampes_panneaux.gd` (`Rect2i` et bornes `xs` de `test_grand_rue_reguliere`), `tests/test_decors.gd` (ligne 81), `tests/test_rapport_1412.gd` (`test_route_de_valcreux_degagee`).
- **Ce qui doit marcher à la fin** :
  - Les 13 maisons conservent leur `noeud` exact.
  - Aucun objet superposé (`test_aucun_objet_dans_un_autre`) ni caché derrière un toit (`test_objets_seuls_bien_degages`).
  - Lampadaires réguliers le long de la grand-rue ; panneaux cohérents.
  - Tous les trajets et flâneries de `horaires_valcreux.gd` restent accessibles et sans PNJ coincé.
- **Tests à lancer** : `outils\tests_court.bat test_valcreux`, `outils\tests_court.bat test_lampes_panneaux`, `outils\tests_court.bat test_trajets_pnj`, `outils\tests_court.bat test_horaires_valcreux`, `outils\tests_court.bat test_decors`, `outils\tests_court.bat test_rapport_1412`.

### Tâche 3 : Décaler le pont du village d'un pixel vers le haut (#36)
- **Fichiers** : `jeu/monde/pont.gd` (`DESCENTE`, et vérification de la découpe avec `Pont.haut_rambarde_avant`) ; `jeu/cartes/valcreux/valcreux.gd` (`_pont()` si besoin d'ajustement de rangée).
- **Ce qui doit marcher à la fin** :
  - Le pont est décalé d'1 px vers le haut tout en respectant `Pont.haut_rambarde_avant` (la rambarde avant passe devant le héros, la rambarde arrière derrière).
  - Tous les ponts des autres cartes (Lisière, Champs, bac à sable) restent alignés sur leurs chemins.
- **Tests à lancer** : `outils\tests_court.bat test_interactions`.

### Tâche 4 : Mettre à jour le départ du héros et les 3 sorties existantes (aller ET retour)
- **Fichiers** :
  - `jeu/jeu.gd` (`DEPART_VALCREUX`)
  - `jeu/cartes/valcreux/valcreux.gd` (`_sorties()`, et `aldren` dans `_panneaux()`)
  - `jeu/cartes/valcreux/lisiere.gd` (`case_arrivee` vers Valcreux)
  - `jeu/cartes/valcreux/champs.gd` (`case_arrivee` vers Valcreux)
  - `jeu/essai/provisoire_route.tscn` (`case_arrivee`)
  - `tests/test_valcreux.gd` (`DEPART`), `tests/test_trajets_pnj.gd` (`DEPART_VALCREUX`), `tests/test_lisiere.gd`, `tests/test_champs.gd`.
- **Ce qui doit marcher à la fin** :
  - Le jeu démarre sur une case libre devant la nouvelle porte de Maître Aldren (`DEPART_VALCREUX`, utilisé aussi par `terminal_dev.gd`).
  - Les 3 sorties (Lisière, Vieille Route, Champs) fonctionnent à l'aller ET au retour sur des cases libres de chemin.
- **Tests à lancer** : `outils\tests_court.bat test_valcreux`, `outils\tests_court.bat test_lisiere`, `outils\tests_court.bat test_champs`, `outils\tests_court.bat test_voyage`, `outils\tests_court.bat test_village_essai`.

### Tâche 5 : Ajouter la nouvelle sortie ouest vers la forêt du début (à gauche de chez Aldren)
- **Fichiers** : `jeu/cartes/valcreux/valcreux.gd` (`_sol()`, `_foret()`, `_sorties()`, `_panneaux()`), la carte cible de la forêt (création ou raccordement avec sortie retour vers Valcreux), et test de trajet/sortie correspondant.
- **Ce qui doit marcher à la fin** :
  - Un chemin part à gauche de `MaisonAldren` jusqu'au bord ouest, avec une trouée dans `_foret()`.
  - La sortie ouest mène à la carte de la forêt et son retour ramène à gauche de chez Aldren sur une case libre.
  - Les panneaux de direction incluent cette 4e sortie sans flèche en double ni erreur d'orientation.
- **Tests à lancer** : `outils\tests_court.bat test_valcreux`, `outils\tests_court.bat test_lampes_panneaux`, `outils\tests_court.bat test_trajets_pnj`.

### Tâche 6 : Intégrer dans Valcreux les fonctions déjà testées (pousser et porter, etc.)
- **Fichiers** : `jeu/cartes/valcreux/valcreux.gd` (placement des éléments poussables/portables déjà validés dans `jeu/essai/bac_a_sable_pousser.gd`), et tests associés si besoin.
- **Ce qui doit marcher à la fin** :
  - Pousser et porter fonctionnent dans Valcreux sans bloquer de porte, de sortie ni de trajet PNJ, et sans enfreindre `Decor.poser`.
- **Tests à lancer** : `outils\tests_court.bat test_valcreux`, `outils\tests_court.bat test_trajets_pnj`, `outils\tests_court.bat test_decors`.

### Tâche 7 : Polissage final et vérification globale
- **Fichiers** : `jeu/cartes/valcreux/valcreux.gd` (ajustements visuels finaux : herbes, fleurs, arbres isolés, animaux, ombres, flaques).
- **Ce qui doit marcher à la fin** :
  - Carte fluide (`test_rapide` < 3000 ms), propre visuellement (vérification par captures si demandée), et **0 échec / 0 `SCRIPT ERROR`** sur toute la suite.
- **Tests à lancer** : `outils\tests_court.bat` (suite complète).

---

## 3. Les risques (ce qui peut casser ailleurs)

1. **Coordonnées de Valcreux codées en dur dans d'autres fichiers** :
   - `jeu/jeu.gd` (`DEPART_VALCREUX := Vector2i(6, 16)`, aussi lu par `jeu/interface/terminal_dev.gd`).
   - Cartes voisines : `lisiere.gd` (`Vector2i(30, 2)`), `champs.gd` (`Vector2i(19, 42)`), `provisoire_route.tscn` (`Vector2i(54, 20)`). Sans mise à jour, le retour d'une carte voisine dépose le héros au mauvais endroit (dans une maison, de l'eau ou la forêt).
   - Continuité du ruisseau : `lisiere.gd` aligne son ruisseau sur `x = 14` (bord sud -> bord nord de Valcreux) et `champs.gd` sur `x = 9.5`. Si le ruisseau de Valcreux change de colonne aux bords nord/sud, le raccord visuel entre cartes est rompu.
2. **Tests qui supposent l'ancienne géométrie (56 × 44)** :
   - `tests/test_valcreux.gd` (`DEPART`), `tests/test_trajets_pnj.gd` (`DEPART_VALCREUX`).
   - `tests/test_lisiere.gd` (vérifie `Vector2i(30, 2)` libre et égal à `case_arrivee`) et `tests/test_champs.gd` (idem pour `Vector2i(19, 42)`).
   - `tests/test_lampes_panneaux.gd` (`Rect2i(29, 17, 27, 7)` et `xs[0] <= 31 and xs[-1] >= 46` dans `test_grand_rue_reguliere`).
   - `tests/test_decors.gd` (teste `Vector2i(42, 31)` et `(43, 31)` dans Valcreux).
   - `tests/test_rapport_1412.gd` (`test_route_de_valcreux_degagee` vérifie `x in [25, 26], y in range(23, 30)`).
3. **Horaires et déplacements des PNJ (`horaires_valcreux.gd`)** :
   - Renommer un `noeud` de maison casserait `horaires_valcreux.gd`, `test_horaires_valcreux.gd` et `test_trajets_pnj.gd`.
   - Oublier de déplacer une constante `Vector2i` dans `horaires_valcreux.gd` peut envoyer un PNJ dans un mur/objet, le coincer (> 20 s dans `test_horaires_valcreux.gd`), ou l'arrêter caché derrière un toit (`Pnj.cache_par_une_maison`).
   - Sur une carte plus grande (84 × 64), les trajets entre deux points sont plus longs : vérifier que les PNJ ne restent pas coincés dans les simulations de `test_horaires_valcreux.gd`.
4. **Modification du bloc commun `pont.gd` (#36)** :
   - `pont.gd` est utilisé par Valcreux, Lisière, Champs et `bac_a_sable.tscn`. Décaler le pont d'1 px dans `pont.gd` impacte toutes ces cartes ; il faut garder la découpe `Pont.haut_rambarde_avant` exacte et relancer `test_interactions`.
5. **Panneaux de direction avec 4 sorties** :
   - L'ajout de la sortie ouest à gauche de chez Aldren peut provoquer un conflit de flèche (`deux fois la flèche ←` entre `aldren` et la sortie forêt sur un même panneau, ou écart diagonal hors tolérance dans `test_panneaux_bonne_direction`).
6. **Temps de construction (`test_rapide`)** :
   - Passer de 56 × 44 (2 464 cases) à 84 × 64 (5 376 cases, soit × 2,18) augmente le nombre de tuiles, d'arbres et de décors. À surveiller pour rester sous les 3 000 ms dans `test_valcreux.gd`.
