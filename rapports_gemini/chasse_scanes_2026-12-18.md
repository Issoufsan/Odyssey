# Chasse aux bugs — Zone « Scènes » (2026-12-18)

Périmètre vérifié : `jeu/essai/bac_a_sable_scenes.gd`, `jeu/scenes/cinematique.gd`, `jeu/scenes/scenes_histoire.gd`, `jeu/scenes/effets_ciel.gd`, `jeu/jeu.gd`, `jeu/interface/terminal_dev.gd`, `jeu/monde/meteo.gd`, `jeu/systemes/sauvegarde.gd`, `jeu/personnages/heros.gd`, et les tests `tests/test_scenes.gd` (11/11 réussis) et `tests/test_menu_depart.gd` (10/12 réussis, 2 échecs hors périmètre sur la persistance du look).

1. 🔴 **Interruption d'une scène pendant un dialogue (`dire`) laisse la boîte de dialogue ouverte**
   - **Où** : `jeu/scenes/cinematique.gd:96-111` (`arreter()`)
   - **Ce qui est faux** : Si une cinématique est interrompue pendant une étape `["dire", ...]` (par `F1`, `F2`, `F10` ou `aller ...` dans `²`), `jeu._fermer_ecrans()` (`jeu/jeu.gd:244-245`) appelle `scene.arreter()`. Cette méthode remet `monde.en_scene = false` et détruit la cinématique, mais ne ferme pas `monde.dialogue`. Comme `jeu.aller()` réutilise le même `Monde` (`monde.voyager(...)`, `jeu/jeu.gd:132`), la boîte de dialogue reste ouverte sur la nouvelle carte et bloque le héros (`monde.heros_bloque()`).
   - **Preuve** : `jeu/scenes/cinematique.gd:106-111` remet `monde.en_scene = false` et `monde.nom_du_lieu.visible = true` sans appeler `monde.dialogue.fermer()`.
   - **Correction proposée** : Dans `Cinematique.arreter()`, fermer `monde.dialogue` si `monde.dialogue.ouverte` est vrai.

2. 🟠 **Dans « Rencontre » (`essai 2`), Mira peut viser un obstacle ou être bloquée en chemin**
   - **Où** : `jeu/essai/bac_a_sable_scenes.gd:107, 130-133` (`scene_rencontre()`, `case_a_cote()`) et `jeu/scenes/cinematique.gd:340-352` (`_pas_vers()`)
   - **Ce qui est faux** : `case_a_cote(heros.case, mira.case)` choisit la case à gauche/droite (ou haut/bas) du héros sans vérifier si elle est libre. Si le héros se tient juste à gauche du puits `(14, 16)`, du banc `(10, 16)`, du lampadaire `(17, 13)`, du tonneau `(21, 9)` ou d'une maison `(16, 8)`, la case cible est un obstacle ; Mira reste bloquée 3 s (`attente_max_bloque`), émet un `push_warning` et parle à distance. De plus, `Bram` (`se_promene = true`, ligne 52) peut gêner le trajet en L ou occuper `PLACE_MIRA` `(19, 9)` au retour.
   - **Preuve** : `jeu/essai/bac_a_sable_scenes.gd:130-133` ne vérifie pas si la case choisie est libre, et `jeu/scenes/cinematique.gd:340-352` suit un trajet fixe sans contournement.
   - **Correction proposée** : Dans `case_a_cote()`, tester les 4 cases adjacentes autour du héros pour en choisir une libre, et figer `Bram` pendant `scene_rencontre()`.

3. 🟠 **Pendant l'orage (`F11`), les éclairs et sons météo passent par-dessus l'ouverture (« Ouverture »)**
   - **Où** : `jeu/monde/meteo.gd:266` et `jeu/scenes/cinematique.gd:45-46`
   - **Ce qui est faux** : `bac_a_sable_scenes.gd:25` active la météo (`meteo = "village"`). Pendant `essai 1` (« Ouverture »), `EffetsCiel` est sur `COUCHE_EFFETS = 40` et le voile/texte sur `COUCHE_VOILE = 90`, mais `Meteo` place `CoucheEclair` sur `couche.layer = 90` et continue de déclencher des flashs d'éclairs, du tonnerre et l'ambiance de pluie/orage par-dessus le ciel étoilé et le fondu au noir du prologue.
   - **Preuve** : `jeu/monde/meteo.gd:266` (`couche.layer = 90`) et `jeu/monde/meteo.gd:485` ne vérifient pas `monde.en_scene` (ni `EffetsCiel`).
   - **Correction proposée** : Suspendre les éclairs visuels (et couper/atténuer l'ambiance météo) tant qu'une cinématique affiche `EffetsCiel` ou que `monde.en_scene` est vrai.

4. 🟠 **Téléportation brutale de la caméra au début de « Rencontre » (`essai 2`)**
   - **Où** : `jeu/essai/bac_a_sable_scenes.gd:111` et `jeu/scenes/cinematique.gd:284-285`
   - **Ce qui est faux** : `["camera_suivre", mira]` affecte directement `_cible_suivie` sans transition, ce qui fait sauter instantanément la caméra du héros vers Mira en une image (très visible depuis le point d'arrivée `(1, 11)`), alors que le retour à la fin utilise une transition douce `["camera_heros", 0.6]`.
   - **Preuve** : `jeu/essai/bac_a_sable_scenes.gd:111` lance `["camera_suivre", mira]` sans `["camera_vers", mira, ...]` préalable, et `jeu/scenes/cinematique.gd:211-212` colle immédiatement `_point_vise` à `_cible_suivie.global_position`.
   - **Correction proposée** : Insérer `["camera_vers", mira, 0.5]` juste avant `["camera_suivre", mira]` dans `scene_rencontre()`.

5. 🟢 **Décalage de 16 px lors du retour de la caméra sur le héros dans `_rendre_la_main()`**
   - **Où** : `jeu/scenes/cinematique.gd:184` (`_rendre_la_main()`)
   - **Ce qui est faux** : L'animation de retour vise `heros.global_position` (les pieds du héros) au lieu de `heros.global_position + DECALAGE_TETE` (utilisé par `_position_de(heros)` à la ligne 264 et `_process()` à la ligne 212), ce qui peut provoquer un léger saut vertical de 16 px quand `heros.camera.make_current()` reprend la main (ligne 187).
   - **Preuve** : `jeu/scenes/cinematique.gd:184` utilise `heros.global_position` contre `noeud.global_position + DECALAGE_TETE` (`DECALAGE_TETE := Vector2(0, -16)`) à la ligne 264.
   - **Correction proposée** : Remplacer `heros.global_position` par `_position_de(heros)` (ou aligner la cible sur la position réelle de `heros.camera`) à la ligne 184 de `jeu/scenes/cinematique.gd`.

6. 🟢 **Commentaires obsolètes sur l'accès au bac à sable (`F2` / touche `1` au lieu de `F10` / `essai 1`)**
   - **Où** : `jeu/essai/bac_a_sable_scenes.gd:1`, `jeu/scenes/scenes_histoire.gd:3`, `jeu/scenes/cinematique.gd:82`
   - **Ce qui est faux** : Les commentaires mentionnent encore « F2 = village d'essai, puis le chemin du sud » ou « touche 1 » alors que l'accès direct est `F10` et les commandes sont `²` puis `essai 1` / `essai 2`.
   - **Preuve** : `jeu/jeu.gd:25` (`KEY_F10`) et `jeu/essai/bac_a_sable_scenes.gd:10` (`² puis essai 1 ...`) contredisent `jeu/scenes/scenes_histoire.gd:3` (`(F2, chemin du sud, touche 1)`).
   - **Correction proposée** : Mettre à jour ces commentaires pour indiquer `F10` et `² puis essai 1 / essai 2`.
