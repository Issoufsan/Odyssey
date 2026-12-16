# Chasse aux bugs — Zone « Combat » (`bac_a_sable_combat`)

Vérifications effectuées :
- Code lu : `jeu/essai/bac_a_sable_combat.gd`, `jeu/combat/hautes_herbes.gd`, `jeu/combat/monstre_carte.gd`, `jeu/combat/combat.gd`, `jeu/combat/donnees_monstres.gd`, `jeu/personnages/heros.gd` (et recherches ciblées dans `jeu/jeu.gd`, `jeu/interface/terminal_dev.gd`, `jeu/systemes/horloge.gd`, `jeu/systemes/sauvegarde.gd`).
- Tests lancés : `outils\tests_court.bat test_combat` (25/25 réussis), `outils\tests_court.bat test_combat_a_deux` (13/13 réussis), `outils\tests_court.bat test_ennemis_carte` (528/528 réussis, 0 échec).

## Bugs trouvés (du plus grave au moins grave)

1. **🟠 Monstre vaincu dans un combat à plusieurs puis fuite reste vivant à 0 PV et ressuscite au combat suivant**
   - **Où :** `jeu/combat/monstre_carte.gd:448-453`, `jeu/combat/monstre_carte.gd:473-477`, `jeu/combat/monstre_carte.gd:546-556` et `jeu/combat/combat.gd:173-182`
   - **Ce qui est faux :** Lorsqu'un combat réunit plusieurs `MonstreCarte` via `renforts()` (ex. `Loup` + `Loup2`, ou `GobelinSeul` + `Gobelins`), si le joueur tue l'un des `MonstreCarte` (`pv_fin` à `0` pour lui) puis fuit (`fin == "fuite"`), `MonstreCarte.apres_combat("fuite", pv_fin)` applique `pv = 0` via `_appliquer_pv_fin`, mais laisse le monstre `visible = true` et `etat = "etourdi"` sur la carte avec une barre de vie vide (`0 / pv_max`). Si le joueur le réengage ensuite seul, `combat.gd:173-182` ignore tous les ennemis à `pv_restant <= 0`, puis son filet de sécurité (`if adversaires.is_empty()`) le recrée avec **tous ses PV au maximum**.
   - **Preuve :** `monstre_carte.gd:473-477` ne vérifie pas si `pv <= 0` après `_appliquer_pv_fin(pv_fin)` ; `combat.gd:180-182` recrée `Combattant.ennemi(liste_ids[0])` à PV pleins si `adversaires` est vide.
   - **Correction proposée :** Dans `MonstreCarte.apres_combat` (branche `"fuite"`), si `pv <= 0` après `_appliquer_pv_fin(pv_fin)`, enregistrer `Progression.monstres_vaincus[cle] = heure_absolue()` et appeler `_cacher()`.

2. **🟢 L'interface de combat propose et chiffre la fuite contre un boss alors qu'elle est impossible**
   - **Où :** `jeu/combat/combat.gd:1276` et `jeu/combat/combat.gd:1382-1388` (avec `jeu/combat/monstre_carte.gd:443-444`)
   - **Ce qui est faux :** Contre un boss (`Gorn` ou `ChefGobelin`, pour lesquels `monstre_carte.gd:444` fixe `opts["fuite_possible"] = false`), le bandeau affiche toujours `Échap : fuir` (`combat.gd:1276`), et un premier appui sur `Échap` (`_demander_fuite`, `combat.gd:1388`) affiche `"Fuir ? XX % de chances. Échap encore : fuir. Une autre touche : rester."` ; ce n'est qu'au second appui (qui consomme le tour dans `_executer`, `combat.gd:876-880`) que `"Impossible de fuir !"` s'affiche.
   - **Preuve :** `combat.gd:1276` et `1382-1388` ne testent pas `options.get("fuite_possible", true)`.
   - **Correction proposée :** Quand `not options.get("fuite_possible", true)`, masquer `Échap : fuir` dans `bandeau.touches.text` et afficher `"Impossible de fuir ce combat !"` dès le premier appui sur `Échap` sans consommer le tour.
