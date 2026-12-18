# Chasse aux bugs : Sauvegarde, et son donjon (2026-12-18)

Zone vérifiée : [bac_a_sable_sauvegarde.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/essai/bac_a_sable_sauvegarde.gd), [bac_a_sable_sauvegarde_donjon.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/essai/bac_a_sable_sauvegarde_donjon.gd), [autel.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/monde/autel.gd), [sauvegarde.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/systemes/sauvegarde.gd), [menu_depart.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/menu_depart.gd), [sac.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/objets/sac.gd) et [jeu.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/jeu.gd).

Aucun bug bloquant (🔴) n'a été trouvé sur les critères principaux : l'autel soigne bien tous les PV (`EtatHeros.soigner_tout()`), « Sauvegarder » est bien grisé dans le donjon sauf à `<= 2` cases de l'autel (`Sauvegarde.peut_sauver_ici()`), et les objets au sol (`Sac.ramasses`) comme les coffres (`Sac.rangements`) sont bien sauvegardés et restaurés au chargement.

## Points relevés

1. **🟠 `F8` n'efface pas `emplacement_actif` et peut écraser la sauvegarde auto d'une vraie partie**
   - **Où** : `jeu/jeu.gd:215-218` (raccourcis `F3` à `F10`, dont `F8`)
   - **Ce qui est faux** : Contrairement à `lancer("village")` (`jeu/jeu.gd:85`) et `lancer("valcreux")` (`jeu/jeu.gd:88`) qui mettent `Sauvegarde.emplacement_actif = 0`, appuyer sur `F8` pendant une partie en cours garde `emplacement_actif > 0`. En entrant ensuite dans la crypte, `Sauvegarde.sur_zone_changee` déclenche `Sauvegarde.auto("zone")` et écrase la sauvegarde automatique de la partie en cours avec le bac à sable.
   - **Preuve** : `jeu/jeu.gd:215-218` appelle directement `aller(bac[0], bac[1], Vector2i.RIGHT)` sans `Sauvegarde.emplacement_actif = 0` ; `jeu/systemes/sauvegarde.gd:266-282`.
   - **Correction proposée** : Ajouter `Sauvegarde.emplacement_actif = 0` dans la branche `KEY_F3..KEY_F10` de `jeu/jeu.gd` avant `aller(...)`.

2. **🟢 Prier à l'autel sans partie en cours enregistre la raison `"manuelle"` et note l'autel même si on annule**
   - **Où** : `jeu/monde/autel.gd:107-113` et `jeu/interface/menu_depart.gd:610`
   - **Ce qui est faux** : Quand `Sauvegarde.emplacement_actif == 0`, `Autel.prier()` note `dernier_autel` avant le choix d'emplacement (il reste noté même si le joueur ferme le menu avec `Échap`/`Retour`), puis `MenuDepart._sauver(n)` appelle `Sauvegarde.sauver(n)` avec la raison par défaut `"manuelle"` au lieu de `"autel"`.
   - **Preuve** : `jeu/monde/autel.gd:107` (`Sauvegarde.noter_autel(...)` avant le `if`) et `jeu/monde/autel.gd:113` (`MenuDepart.ouvrir_pause(monde, "sauvegarder")`) → `jeu/interface/menu_depart.gd:610` (`Sauvegarde.sauver(n)`).
   - **Correction proposée** : Passer la raison `"autel"` quand `fermer_apres_sauvegarde` est vrai dans `MenuDepart._sauver(n)`.

3. **🟢 Constante `RETOUR_DONJON` inutilisée dans `bac_a_sable_sauvegarde.gd`**
   - **Où** : `jeu/essai/bac_a_sable_sauvegarde.gd:25` et `jeu/essai/bac_a_sable_sauvegarde_donjon.gd:25`
   - **Ce qui est faux** : `RETOUR_DONJON := Vector2i(28, 11)` est défini dans `bac_a_sable_sauvegarde.gd` mais la crypte écrit `case_dehors = Vector2i(28, 11)` en dur (les deux valeurs coïncident actuellement).
   - **Preuve** : `jeu/essai/bac_a_sable_sauvegarde.gd:25` et `jeu/essai/bac_a_sable_sauvegarde_donjon.gd:25`.
   - **Correction proposée** : Utiliser `BacASableSauvegarde.RETOUR_DONJON` ou supprimer la constante inutilisée.

## Tests exécutés

- `outils\tests_court.bat test_interieurs` : `RÉSULTAT : 7 tests, 7 réussis, 0 échoués.`
- `outils\tests_court.bat test_rapport_0812` : `RÉSULTAT : 8 tests, 8 réussis, 0 échoués.`
- `outils\tests_court.bat test_sauvegarde` : `RÉSULTAT : 9 tests, 1 réussis, 8 échoués.` (`SCRIPT ERROR: Cannot call method 'store_string' on a null value.` — échec dû au bac à sable qui bloque l'écriture Godot dans `user://tests_sauvegardes/` hors du workspace).
