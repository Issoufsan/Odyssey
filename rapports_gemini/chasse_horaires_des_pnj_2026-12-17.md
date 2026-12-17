# Chasse aux bugs : Horaires des PNJ (2026-12-17)

Aucun bug bloquant (🔴/🟠) trouvé dans le bac à sable des horaires (`F9` / `aller bac horaires`). Tous les tests de la zone passent. Un seul défaut mineur (🟢) a été repéré dans le suivi de chemin des PNJ.

## Points relevés

1. 🟢 **`jeu/personnages/pnj.gd:126` (`_continuer`)** — Si un PNJ à horaire est bloqué en plein trajet au moment où il enchaîne le pas suivant, le pas bloqué est dépilé et perdu au lieu d'effacer le chemin et d'attendre comme dans `_vivre_selon_horaire` (`pnj.gd:325-327`), ce qui peut décaler d'une case le reste du trajet avant recalcul.
   - **Preuve :** `return tenter_pas(chemin.pop_front())` (`jeu/personnages/pnj.gd:126`) dépile `chemin` même si `tenter_pas` renvoie `false`, alors que `jeu/personnages/pnj.gd:325-327` fait `chemin.clear(); attente = 0.4` en cas d'échec.
   - **Correction proposée :** Dans `_continuer()`, si `tenter_pas(chemin.pop_front())` renvoie `false`, vider `chemin` et mettre `attente = 0.4` avant de retourner `false`.

## Ce qui a été vérifié

- **Accès et bac à sable :** `jeu/jeu.gd:24,215-220` (`F9`, `F12`), `jeu/interface/terminal_dev.gd:62` (`horaires`), `jeu/essai/bac_a_sable_horaires.gd:1-125` (horaires d'Odile, Bram, Mira, Promeneur sans horaire, 3 maisons fermées, répliques cohérentes, sortie retour à gauche).
- **Système d'horaires et portes :** `jeu/personnages/horaire.gd:1-108`, `jeu/personnages/pnj.gd:66-126,299-505` (placement initial selon l'heure, déplacements, entrée/sortie de maison, abri sous la pluie via `doit_s_abriter`, sommeil et `texte_quand_on_frappe`), `jeu/personnages/heros.gd:138-139,184-190` (interaction `E` devant une porte fermée).
- **Tests exécutés :**
  - `outils\tests_court.bat test_horaires` → `RÉSULTAT : 9 tests, 9 réussis, 0 échoués.`
  - `outils\tests_court.bat test_horaires_valcreux` → `RÉSULTAT : 10 tests, 10 réussis, 0 échoués.`
