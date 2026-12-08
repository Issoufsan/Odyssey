# Bac à sable « Compagnons » — 2026-12-08

## Ce qui a été fait
- **`jeu/systemes/compagnon.gd`** (`class_name Compagnon extends Pnj`) : système autonome de compagnon (essai dans le bac à sable) :
  - **Suivi du héros** : se place 1 à 2 cases derrière lui (`DISTANCE_SUIVI_MIN = 1`, `DISTANCE_SUIVI_MAX = 2`), contourne les obstacles via `Horaire.chemin()` (`AStarGrid2D`), ajuste sa vitesse (`120` en suivi normal, `200` en rattrapage) et s'arrête quand le héros s'arrête (sans s'écarter s'il se tourne simplement vers elle pour lui parler).
  - **Rappel de secours** : revient automatiquement sur une case libre près du héros si elle est à plus de `10` cases (`DISTANCE_TROP_LOIN`) ou bloquée sans chemin pendant `1,0 s` (`DELAI_BLOQUE`).
  - **Menu d'interaction `[E]`** : propose `« Parler »`, `« Donner un objet »`, `« Attends ici »` / `« Suis-moi »` et `« Au revoir »`.
  - **Don d'objet depuis le sac** (`objets_a_donner`, `recevoir_cadeau`) : réagit avec `♥` (`+1` affinité, objet retiré du sac) sur les objets adaptés à Lysa (`croc_loup`, `couteau`, `soie_araignee`, `fourrure_loup`, `potion_soin`, `sauge`, `pomme`, `pain`, `livre_val_aube`, `herbier_ysolde`, `livre_breches`) ou `💢` (`-1` affinité, objet refusé et gardé dans le sac) sur ceux qu'elle rejette (`dague_rouillee`, `cle_rouillee`, `os`, `gelee_verte`, `aile_chauve_souris`, `fromage`, `viande_crue`, `trefle`, `plume`, `livre_primordiaux`, `contes_lisiere`, `livre_guilde`), ou réponse neutre pour les autres.
- **`jeu/dialogues/essai_compagnons.gd`** (écrit par `odyssey-ecrivain`, ajouté à `Dialogues.FICHIERS` dans `jeu/systemes/dialogues.gd`) :
  - Conversations à choix et répliques conditionnelles pour `"Lysa"` (`lysa_route`, `lysa_garde` dès `Ami`, `lysa_arc` dès `Proche`, variantes pluie, soir/nuit et paliers d'affinité).
- **Allure de Lysa (`assets/graphismes/lpc/personnages/pnj/lysa/standard/walk/`)** :
  - Les PNJ utilisant `Apparence.charger()` avec des calques PNG empilés comme `pnj/sana/standard`, les 13 planches de marche de **Lysa C** (capuche marine, cape usée marine, carquois, armure de cuir, peau claire, yeux ambre) ont été générées en `576×256` et importées dans Godot (aucun dessin provisoire nécessaire).
- **`jeu/essai/bac_a_sable_compagnons.gd` et `.tscn`** :
  - Carte 30×20 avec météo (`"village"`), ombres, chicane de clôture, rochers, petit enclos, banc, lampadaire, **Coffre aux cadeaux**, 5 objets au sol (`pomme`, `couteau`, `fromage`, `trefle`, `potion_soin`), panneau explicatif et sortie de retour à gauche (`VersVillageEssai`).
  - Petit cadre parchemin `CadreCompagnon` en haut à droite affichant `État : Suit` / `Attend ici` et `Lien : <palier>`.
  - Raccourcis du bac : `1` = éloigner Lysa pour tester le retour auto, `2` = ajouter des cadeaux d'essai au sac, `R` = réinitialiser Lysa et ses choix de test.
- **`jeu/essai/village_essai.gd`** :
  - Sortie `VersCompagnons` au nord-est (`Rect2i(29, 3, 1, 3)`), sentier de terre, constante `RETOUR_COMPAGNONS` (`Vector2i(28, 4)`) et mention sur le panneau d'accueil.
- **`tests/test_compagnon.gd`** :
  - 7 tests vérifiant le suivi et l'arrêt, le contournement d'obstacles, le retour si trop loin ou bloquée, le menu `E` (`Attends ici` / `Suis-moi`), `Parler` + affinité, `Donner un objet` (`♥` et `💢`), et la liaison aller/retour avec le village d'essai.

## Choix et points à noter pour Claude
- Pour ne pas modifier `jeu/personnages/heros.gd` (interdit), `Compagnon.parler()` masque temporairement `nom_affiche` le temps de l'appel à `Dialogues.lancer()` dans `heros.interagir()`, puis le restaure immédiatement dans `repliques_pour()` (et via `set_deferred`). Ainsi `E` ouvre d'abord le menu du compagnon, et le choix `« Parler »` déclenche ensuite `Dialogues.lancer()`.
- Lors d'un don refusé (`💢`), Lysa n'accepte pas l'objet (il reste dans le sac) ; seuls les objets appréciés (`♥`) sont retirés du sac.
- Les 3 captures du bac à sable (suivi derrière le héros, menu `E` ouvert, Lysa en attente pendant que le héros s'éloigne) ont été inspectées visuellement (`odyssey-visuel` : aucun défaut bloquant).

## Quoi tester à la main
1. Lancer le jeu, appuyer sur **F2** (village d'essai), puis prendre le sentier vers l'**est / nord-est** (`Compagnons (Lysa) [E]`) et entrer avec **E**.
2. Marcher vers la droite, contourner la clôture verticale puis s'arrêter : vérifier que **Lysa** suit 1 à 2 cases derrière, contourne la clôture et s'arrête dès que le héros s'arrête.
3. Se tourner vers Lysa et appuyer sur **E** : vérifier les choix `Parler`, `Donner un objet`, `Attends ici`, `Au revoir`.
4. Choisir **Parler** : faire la discussion à choix de Lysa et vérifier la réaction (`♥` ou `💢`) et l'évolution du **Lien** dans le cadre parchemin (ou `J` → onglet `Liens`).
5. Ramasser des objets au sol (`pomme`, `couteau`, `fromage`, `trefle`) ou ouvrir le **Coffre aux cadeaux** (ou appuyer sur **2**), puis **E** sur Lysa → **Donner un objet** :
   - offrir `Couteau` ou `Pomme` → réplique positive + `♥` (objet retiré du sac) ;
   - offrir `Fromage` ou `Trèfle à quatre feuilles` → refus + `💢` (objet gardé dans le sac).
6. **E** sur Lysa → **Attends ici** : vérifier que le cadre en haut à droite passe à `État : Attend ici` et que Lysa reste immobile quand le héros s'éloigne. Revenir devant elle (**E** → **Suis-moi**) : elle reprend le suivi.
7. Appuyer sur **1** : Lysa est placée à l'autre bout de la carte et rejoint aussitôt le héros.
8. Prendre la sortie à gauche (`Village d'essai [E]`) : vérifier le retour devant la sortie est-nord-est du village.

## Vérification
- `gd.py check` (avec `APPDATA`/`LOCALAPPDATA` redirigés vers le dossier scratch) : `RESULT: PASS` (`210 files, 0 failed`).
- `gd.py hygiene` : `RESULT: PASS` (`43 changed/untracked files scanned`).
- `tests/lanceur.tscn -- test_compagnon test_dialogues test_village_essai` : `RÉSULTAT : 27 tests, 27 réussis, 0 échoués.`
- `tests/lanceur.tscn -- test_dessins` : `RÉSULTAT : 4 tests, 4 réussis, 0 échoués.`
- `tests/lanceur.tscn` (suite complète avec `APPDATA`/`LOCALAPPDATA` redirigés pour `user://`) : `RÉSULTAT : 404 tests, 403 réussis, 1 échoués` (`0 SCRIPT ERROR`), l'unique échec étant `test_chargement_apparence_rapide` (seuil 1500 ms dépassé ponctuellement à 1990 ms en fin de suite, alors qu'il passe à 895 ms isolément).
