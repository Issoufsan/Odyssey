# Odyssey : consignes pour Gemini (exécutant délégué)

Tu es un **exécutant** : Claude Code coordonne le projet, te donne une tâche bornée et relit ton travail.
RPG 2D pixel art, médiéval-fantasy. Godot 4.7.2, GDScript. L'utilisateur est débutant et parle français.

## Règles absolues
- Ne fais **jamais** `git commit`, `git push`, ni de suppression de fichiers non demandée.
- Ne modifie **que** les fichiers autorisés dans la tâche. Ne touche pas : `bible/`, `FEUILLE_DE_ROUTE.md`, `RAPPORTS.md`, `CLAUDE.md`, `project.godot` (sauf si la tâche le dit).
- N'invente pas d'histoire, de noms ni de règles de jeu : la bible (`bible/`) fait autorité.
- À la fin : liste chaque fichier modifié, chaque test lancé et son résultat.

## Style du code
- Noms de variables, fonctions et fichiers **en français**.
- **Chaque ligne de code est commentée**, en français simple.
- Indentation par tabulations (GDScript).

## Organisation
- `jeu/` : le jeu. `jeu/systemes/` : les systèmes (dialogues, amitié...). `jeu/dialogues/<lieu>.gd` : les textes.
- `jeu/essai/` : les **bacs à sable**. Toute nouvelle fonction est d'abord essayée dans un petit bac à sable séparé, relié au village d'essai (`village_essai.gd` : une sortie vers lui, une sortie de retour à gauche).
- `tests/` : les tests. Chaque bug ou nouvelle fonction a son test.

## Tests
- Commande : `"C:/Users/Sanogo/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe" --headless --path . res://tests/lanceur.tscn`
- Résultats dans `tests/resultats.txt`. Il faut **0 échec** et **0 `SCRIPT ERROR`**.

## Règles techniques (bugs déjà vus)
- Planches LPC : calculer `hframes` d'après la largeur de chaque texture (héros 13 colonnes, PNJ 9).
- `Decor.poser` refuse un objet posé sur un autre ; `sur_un_autre=true` seulement pour un objet posé exprès sur un meuble.
- Intérieurs : `bords_en_cases()` = la pièce seule.
- Pont : la découpe avant/arrière suit `Pont.haut_rambarde_avant`.
