# Chasse aux bugs — Atelier du créateur (2026-12-18)

Zone vérifiée : `F2` (village d'essai) → maison blanche en haut à gauche (« Atelier du créateur ») → écran `CreateurPersonnage`.

## Ce qui a été vérifié
- Accès depuis le village d'essai ([village_essai.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/essai/village_essai.gd#L153-L188)) et depuis le jeu ([jeu.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/jeu.gd#L169-L185)).
- Interface, onglets, rotation, marche, « Aléatoire », « Annuler » / `Ctrl+Z`, « Commencer », quitter ([createur_personnage.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/createur_personnage.gd)).
- Touches configurées ([project.godot](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/project.godot#L92-L110)) et sauvegarde du look ([apparence_heros.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/personnages/apparence_heros.gd#L176-L188), [sauvegarde.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/systemes/sauvegarde.gd#L141-L147)).
- Couches d'affichage (`CanvasLayer`) pour vérifier que le bandeau du jeu est bien masqué (`couche.visible = false`).
- Tests exécutés :
  - `outils\tests_court.bat test_village_essai` → `RÉSULTAT : 10 tests, 10 réussis, 0 échoués.`
  - `outils\tests_court.bat test_createur` → `RÉSULTAT : 14 tests, 13 réussis, 1 échoués.` (`ÉCHEC  test_sauver_et_recharger`, dû très probablement au blocage de `user://` hors workspace dans le bac à sable — à confirmer hors bac à sable).

## Problèmes trouvés

1. 🔴 **Quitter l'Atelier avec `Échap` ne fonctionne pas**
   - **Où :** [createur_personnage.gd:454](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/createur_personnage.gd#L454) (et [project.godot:99-109](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/project.godot#L99-L109)).
   - **Ce qui est faux :** Le guide indique de quitter avec `Échap` ou `Retour arrière`. Or `Échap` est lié à l'action `"menu"` tandis que `Retour arrière` est lié à `"annuler"`. Le créateur n'écoute que `"annuler"`, et `jeu.gd` ignore `"menu"` quand le jeu est en pause (`village_essai.gd:175`). Appuyer sur `Échap` ne fait donc rien.
   - **Preuve :** `elif event.is_action_pressed("annuler"):` à `createur_personnage.gd:454` ; `"annuler"` = `physical_keycode: 4194308` et `"menu"` = `physical_keycode: 4194305` dans `project.godot:101,107`.
   - **Correction proposée :** Remplacer la condition par `elif event.is_action_pressed("annuler") or event.is_action_pressed("menu"):`.

2. 🟢 **Le texte d'aide en bas n'indique pas comment quitter sans valider**
   - **Où :** [createur_personnage.gd:205](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/createur_personnage.gd#L205).
   - **Ce qui est faux :** La barre d'aide affiche `"↑ ↓ choisir    ← → changer    Q D tourner    Ctrl+Z annuler    E valider    (souris : cliquer)"` sans mentionner `Échap` ou `Retour arrière` pour quitter.
   - **Preuve :** `aide = _texte("↑ ↓ choisir    ← → changer    Q D tourner    Ctrl+Z annuler    E valider    (souris : cliquer)", 9, TEXTE_PALE)` à `createur_personnage.gd:205`.
   - **Correction proposée :** Ajouter `Échap quitter` dans la chaîne de `aide`.

3. 🟢 **Sauvegarde du look dans `village_essai.gd` non alignée sur `jeu.fichier_apparence`**
   - **Où :** [village_essai.gd:182](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/essai/village_essai.gd#L182) (comparé à [jeu.gd:30,184](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/jeu.gd#L30)).
   - **Ce qui est faux :** `village_essai.gd` appelle `look.sauver()` (chemin par défaut `ApparenceHeros.FICHIER`), alors que `jeu.gd` passe `fichier_apparence` pour permettre aux tests de ne pas toucher au vrai fichier utilisateur.
   - **Preuve :** `look.sauver()` à `village_essai.gd:182` vs `resultat[0].sauver(fichier_apparence)` à `jeu.gd:184`.
   - **Correction proposée :** Passer le chemin configuré (ou centraliser l'ouverture/sauvegarde du look).

4. 🟢 **Commentaires obsolètes (« trois boutons » au lieu de quatre)**
   - **Où :** [createur_personnage.gd:45,190](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/createur_personnage.gd#L190).
   - **Ce qui est faux :** Les commentaires parlent encore de 3 boutons en bas (`Aléatoire`, `Marcher`, `Commencer`) alors qu'il y en a 4 depuis l'ajout d'`Annuler`.
   - **Preuve :** `const BOUTONS_BAS := ["Aléatoire", "Annuler", "Marcher", "Commencer"]` à `createur_personnage.gd:25` vs `# Le bas : l'aide et les trois boutons.` à la ligne 190.
   - **Correction proposée :** Mettre à jour les deux commentaires pour refléter les 4 boutons.
