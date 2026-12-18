# Chasse aux bugs — Intérieur (`bac_a_sable_interieur`)

**Bilan général :** Aucun bug bloquant trouvé dans le parcours du guide. Les 5 étapes fonctionnent et les tests existants passent (`test_interieurs` : 7/7 ; `test_interactions` + `test_defauts_rapport` : 22/22).

## Points relevés

1. 🟠 **Décrochement visuel sur le bout droit du comptoir**
   - **Où :** `jeu/monde/catalogue_decors.gd:301-302` (visible dans `jeu/essai/bac_a_sable_interieur.gd:21`, comptoir de gauche à droite).
   - **Ce qui est faux :** Les deux premiers morceaux du comptoir (`v = 0` gauche et `v = 1` milieu) ont un plateau haut aligné, tandis que le 3e morceau (`v = 2`, bout droit) est plus étroit/bas de plusieurs pixels, créant une marche visible sur le dessus du comptoir.
   - **Preuve :** Capture `captures/bac_a_sable.tscn/interieur_bac_a_sable_interieur.png` (le morceau droit du comptoir décroche nettement par rapport aux deux premiers).
   - **Correction proposée :** Ajuster la région du bout droit (`variantes[1]` dans `catalogue_decors.gd:302`) pour qu'elle s'aligne avec le haut du plateau des variantes 0 et 1.

2. 🟢 **Une seule lumière et aucune couverture automatique des actions lit / placard / sortie du bac**
   - **Où :** `jeu/essai/bac_a_sable_interieur.gd:23-26` et `tests/test_interactions.gd:129`.
   - **Ce qui est faux :** `bac_a_sable_interieur.gd` ne pose qu'une seule lumière (contre au moins 2 exigées pour les intérieurs dans `tests/test_interieurs.gd:132`), et seule la parole à travers le comptoir + le centrage caméra sont testés automatiquement (`test_interactions.gd:129, 309`), pas le placard, le lit (`dormir`) ni la sortie vers `bac_a_sable.tscn` `(6, 8)`.
   - **Preuve :** Lecture de `jeu/essai/bac_a_sable_interieur.gd:23-26` et recherche dans `tests/test_interactions.gd`.
   - **Correction proposée :** Ajouter une 2e lumière (ex. bougie) dans `bac_a_sable_interieur.gd` et un test vérifiant `placard`, `lit.action == "dormir"` et `sortie.case_arrivee == Vector2i(6, 8)`.

3. 🟢 **Panneau d'aide générique sans rappel des touches de l'intérieur**
   - **Où :** `jeu/essai/aide_essai.gd` (affiché dans `bac_a_sable_interieur`).
   - **Ce qui est faux :** Le panneau en haut à gauche n'affiche que les touches générales (`F2`, `F11`, `F12`) et ne rappelle pas les interactions de cette zone (`E` : parler / lire / dormir / sortir).
   - **Preuve :** Capture `captures/bac_a_sable.tscn/interieur_bac_a_sable_interieur.png` et `Select-String` sur `jeu/essai/aide_essai.gd` (aucune mention de `interieur`).
   - **Correction proposée :** Ajouter l'entrée de `bac_a_sable_interieur` dans `jeu/essai/aide_essai.gd` avec le rappel des actions à tester.

4. 🟢 **Étiquette « Regarder » au lieu de « Lire » sur la bibliothèque**
   - **Où :** `jeu/personnages/heros.gd:417-419`.
   - **Ce qui est faux :** Le guide demande d'appuyer sur `E` pour *lire* la bibliothèque (`placard`), mais `heros.gd:417` affiche `[E] Regarder` (cohérent avec le commentaire « à regarder » mais différent du verbe attendu pour des livres).
   - **Preuve :** `jeu/personnages/heros.gd:417-419` (`"placard"` absent de la liste `"Lire"`).
   - **Correction proposée :** Conserver « Regarder » (car `placard` sert aussi pour des bocaux/vaisselle) ou adapter le texte du guide.

## Ce qui a été vérifié et est conforme
- **Accès (`F3` -> porte et `²` -> `aller bac interieur`) :** `jeu/jeu.gd:18`, `jeu/essai/bac_a_sable.gd:52-54`, `jeu/interface/terminal_dev.gd:66`, `jeu/monde/monde.gd:146-147` -> le héros arrive sur `case_entree()` = `(4, 5)` (libre).
- **Marchande derrière le comptoir :** `jeu/essai/bac_a_sable_interieur.gd:21-22`, `jeu/personnages/heros.gd:134-137`, confirmé par `tests/test_interactions.gd:129`.
- **Bibliothèque (`placard`) :** `jeu/essai/bac_a_sable_interieur.gd:23-24`, `jeu/cartes/valcreux/interieurs/interieur.gd:237-240`.
- **Lit (`dormir`, `←`/`→`, `E`, `Échap`, rêve et résumé) :** `jeu/essai/bac_a_sable_interieur.gd:25`, `jeu/monde/monde.gd:200-224`, `jeu/interface/ecran_sommeil.gd:162-199`, `jeu/systemes/reves.gd:34-36` (en bac à sable, un rêve s'affiche systématiquement si `heures >= DUREE_MIN`).
- **Collisions murs/meubles et porte de sortie :** `jeu/cartes/valcreux/interieurs/interieur.gd:190-198, 224-233`, `jeu/essai/bac_a_sable_interieur.gd:16-17`, `jeu/essai/bac_a_sable.gd:52, 197-205` (la porte ramène bien devant la maison en `(6, 8)`).
- **Nuit, pluie et sauvegarde/chargement :** `interieur.gd:90` (`meteo = "village"`, `monde.gd:178` ne teinte pas dedans), `lumiere` avec `nuit_seulement = false`, `sauvegarde.gd:139-143, 240-246` sauvegarde et restaure `scene_file_path` + `case` + `regard`.
