# Propositions pour le mini-jeu « pousser » (étape 8)

Quatre idées de difficulté croissante. Les grilles font au plus 12 x 9 cases.

---

## Idée A — Facile (Valcreux)

**But :** Pousser une caisse autour d'un muret pour l'amener sur le bouton au sol. Enfoncer le bouton déverrouille le coffre de la cour.

**Plan (9 x 8 cases) :**

```text
  012345678
0 #########
1 #H.....K#
2 #..C#...#
3 #R..#..B#
4 #...#...#
5 #.......#
6 #.......#
7 #########
```

**Légende :** `#` mur ou muret · `.` sol libre · `H` héros · `C` caisse · `B` bouton au sol · `R` rune Remettre · `K` coffre à clé.

**Solution coup par coup :**
1. `H` va de `(1,1)` à `(3,1)` (2 pas à droite).
2. `H` pousse `C` vers le bas 3 fois : `C` passe de `(3,2)` à `(3,5)` (`H` est en `(3,4)`).
3. `H` contourne par `(2,4)` puis `(2,5)`.
4. `H` pousse `C` vers la droite 3 fois : `C` passe de `(3,5)` à `(6,5)` (`H` est en `(5,5)`).
5. `H` passe sous `C` par `(5,6)` puis `(6,6)`.
6. `H` pousse `C` vers le haut 2 fois : `C` passe de `(6,5)` à `(6,3)` (`H` est en `(6,4)`).
7. `H` va à gauche de `C` par `(5,4)` puis `(5,3)`.
8. `H` pousse `C` vers la droite 1 fois : `C` arrive sur `B` en `(7,3)`. Le coffre `K` en `(7,1)` s'ouvre.

**Code existant et manque :**
- Existe déjà : pousser une caisse (`pousser_porter.gd`), `BoutonSol`, `RuneRemise`, `F` pour tirer si la caisse touche un mur.
- Manque : un coffre à clé relié au signal `BoutonSol.active`, et la pose de cette petite énigme dans Valcreux.

**Récompense :** un coffre à clé (`K`).

---

## Idée B — Moyenne (Crypte)

**But :** Sortir deux caisses de leur renfoncement en les tirant avec `F`, puis les pousser sur les deux boutons au sol. Quand les deux boutons sont enfoncés, la porte de la salle s'ouvre.

**Plan (10 x 8 cases) :**

```text
  0123456789
0 ####P#####
1 #B......B#
2 ###....###
3 #1#....#2#
4 #........#
5 #..#..#..#
6 #R...H...#
7 ##########
```

**Légende :** `#` mur ou pilier · `.` sol libre · `H` héros · `1`, `2` caisses · `B` bouton au sol · `R` rune Remettre · `P` porte verrouillée.

**Solution coup par coup :**
1. `H` va de `(5,6)` à `(1,4)` (via `(5,5)`, `(5,4)`).
2. `H` fait face à `1` en `(1,3)`, appuie sur `F` et tire vers le bas 1 fois : `1` passe en `(1,4)`, `H` en `(1,5)`.
3. `H` lâche `F`, va en `(2,5)` puis `(2,4)`, fait face à gauche vers `1`, appuie sur `F` et tire vers la droite 3 fois : `1` arrive en `(4,4)`, `H` en `(5,4)`.
4. `H` lâche `F`, va en `(5,5)` puis `(4,5)`, et pousse `1` vers le haut 3 fois : `1` arrive en `(4,1)` (`H` en `(4,2)`).
5. `H` contourne par `(5,2)` puis `(5,1)` et pousse `1` vers la gauche 3 fois : `1` arrive sur `B` en `(1,1)`.
6. `H` va en `(8,4)` (via `(3,1)`, `(3,4)`), fait face à `2` en `(8,3)`, appuie sur `F` et tire vers le bas 1 fois : `2` passe en `(8,4)`, `H` en `(8,5)`.
7. `H` lâche `F`, va en `(7,5)` puis `(7,4)`, appuie sur `F` et tire `2` vers la gauche 3 fois : `2` arrive en `(5,4)`, `H` en `(4,4)`.
8. `H` lâche `F`, va en `(4,5)` puis `(5,5)`, et pousse `2` vers le haut 3 fois : `2` arrive en `(5,1)` (`H` en `(5,2)`).
9. `H` contourne par `(4,2)` puis `(4,1)` et pousse `2` vers la droite 3 fois : `2` arrive sur `B` en `(8,1)`. La porte `P` en `(4,0)` s'ouvre.

**Code existant et manque :**
- Existe déjà : pousser, tirer avec `F` (`pousser_porter.gd`), `BoutonSol`, `RuneRemise`.
- Manque : vérifier que les deux `BoutonSol` sont enfoncés (`b1.enfonce and b2.enfonce`) pour déverrouiller une porte de la crypte.

**Récompense :** une porte verrouillée (`P`).

---

## Idée C — Plus réfléchie

**But :** Déplacer un objet portable avec `E` pour libérer le passage du haut, puis pousser et tirer deux caisses sur les deux boutons au sol. Les deux boutons enfoncés ouvrent le coffre.

**Plan (10 x 8 cases) :**

```text
  0123456789
0 ##########
1 #H..O...B#
2 #.##.##..#
3 #..1..#..#
4 #..2....B#
5 #R.......#
6 #.......K#
7 ##########
```

**Légende :** `#` mur · `.` sol libre · `H` héros · `O` objet portable (`E`) · `1`, `2` caisses · `B` bouton au sol · `R` rune Remettre · `K` coffre à clé.

**Solution coup par coup :**
1. `H` va de `(1,1)` à `(3,1)`, fait face à droite et soulève `O` en `(4,1)` avec `E`.
2. `H` va en `(2,1)`, fait face à gauche et pose `O` en `(1,1)` avec `E`.
3. `H` passe à droite par `(6,1)`, `(7,2)`, `(7,5)`, `(2,5)`, `(2,4)` pour arriver à gauche de `2`.
4. `H` pousse `2` vers la droite 5 fois : `2` passe de `(3,4)` à `B` en `(8,4)` (`H` est en `(7,4)`).
5. `H` va en `(3,4)` et pousse `1` vers le haut 2 fois : `1` passe de `(3,3)` à `(3,1)` (`H` est en `(3,2)`).
6. `H` contourne par `(3,3)`, `(5,3)`, `(5,5)`, `(7,5)`, `(7,2)`, `(7,1)` pour arriver en `(4,1)`.
7. `H` fait face à gauche vers `1`, appuie sur `F` et tire vers la droite 4 fois : `1` arrive en `(7,1)`, `H` en `(8,1)`.
8. `H` lâche `F`, contourne `1` par `(8,2)`, `(7,2)`, `(6,2)`, `(6,1)` et pousse `1` vers la droite 1 fois : `1` arrive sur `B` en `(8,1)`. Le coffre `K` en `(8,6)` s'ouvre.

**Code existant et manque :**
- Existe déjà : porter et poser avec `E`, pousser, tirer avec `F` (`pousser_porter.gd`), `BoutonSol`, `RuneRemise`.
- Manque : vérifier que les deux `BoutonSol` sont enfoncés pour ouvrir le coffre `K`.

**Récompense :** un coffre à clé (`K`).

---

## Idée D — Difficile

**But :** Libérer l'unique passage vers le haut en tirant la caisse du milieu sur le bouton du bas, puis amener les deux autres caisses sur les boutons du haut. Quand les trois boutons sont enfoncés, la porte nord s'ouvre.

**Plan (11 x 9 cases) :**

```text
  0123456789A
0 #####P#####
1 #..B...B..#
2 #.........#
3 #####.#####
4 #..1.3.2..#
5 #..#...#..#
6 #R...B...H#
7 #.........#
8 ###########
```

**Légende :** `#` mur · `.` sol libre · `H` héros · `1`, `2`, `3` caisses · `B` bouton au sol · `R` rune Remettre · `P` porte verrouillée.

**Solution coup par coup :**
1. `H` va de `(9,6)` à `(4,4)` (via `(4,5)`).
2. `H` pousse `3` vers la droite 1 fois : `3` passe de `(5,4)` à `(6,4)` (`H` est en `(5,4)`).
3. `H` va en `(6,5)` (via `(5,5)`), fait face en haut vers `3`, appuie sur `F` et tire vers le bas 2 fois : `3` arrive en `(6,6)`, `H` en `(6,7)`.
4. `H` lâche `F`, va en `(7,7)` puis `(7,6)`, et pousse `3` vers la gauche 1 fois : `3` arrive sur `B` en `(5,6)`.
5. `H` va en `(2,4)` (via `(6,7)`, `(2,7)`) et pousse `1` vers la droite 2 fois : `1` passe de `(3,4)` à `(5,4)` (`H` est en `(4,4)`).
6. `H` va en `(5,5)` (via `(4,5)`) et pousse `1` vers le haut 3 fois : `1` passe par `(5,3)` jusqu'en `(5,1)` (`H` est en `(5,2)`).
7. `H` contourne `1` par `(6,2)` puis `(6,1)` et pousse `1` vers la gauche 2 fois : `1` arrive sur `B` en `(3,1)`.
8. `H` va en `(8,4)` (via `(5,1)`, `(5,4)`, `(6,4)`, `(6,5)`, `(8,5)`) et pousse `2` vers la gauche 2 fois : `2` passe de `(7,4)` à `(5,4)` (`H` est en `(6,4)`).
9. `H` va en `(5,5)` (via `(6,5)`) et pousse `2` vers le haut 3 fois : `2` arrive en `(5,1)` (`H` est en `(5,2)`).
10. `H` contourne `2` par `(4,2)` puis `(4,1)` et pousse `2` vers la droite 2 fois : `2` arrive sur `B` en `(7,1)`. La porte `P` en `(5,0)` s'ouvre.

**Code existant et manque :**
- Existe déjà : pousser, tirer avec `F` (`pousser_porter.gd`), `BoutonSol`, `RuneRemise`.
- Manque : vérifier que les trois `BoutonSol` sont enfoncés pour déverrouiller la porte `P`.

**Récompense :** une porte verrouillée (`P`).
