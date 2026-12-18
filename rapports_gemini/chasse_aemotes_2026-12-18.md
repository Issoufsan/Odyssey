# Chasse aux bugs — Zone « Émotes » (`2026-12-18`)

Tests exécutés : `outils\tests_court.bat test_emotes` → `RÉSULTAT : 9 tests, 9 réussis, 0 échoués.`

---

1. 🟠 **Où** : [bac_a_sable_emotes.gd:86-88](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/essai/bac_a_sable_emotes.gd#L86-L88) et [emotes.gd:178-184](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/personnages/emotes.gd#L178-L184)
   - **Ce qui est faux** : `essai 1` à `essai 9` échoue silencieusement si le héros porte déjà une bulle (`Emotes.bulle_sur` renvoie `null`), mais `essai()` répond quand même `"Émote du héros : <symbole>."`. En particulier, tant que le terminal `²` est ouvert (`get_tree().paused = true` dans [terminal_dev.gd:135](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/terminal_dev.gd#L135)), la bulle d'un premier `essai 1` reste figée à `scale = Vector2.ZERO` et bloque tout `essai 2..9` tapé ensuite avant de refermer le terminal.
   - **Preuve** : `Emotes.bulle_sur(heros, symbole, 1.6)` (`bac_a_sable_emotes.gd:87`) ignore la valeur de retour `null` renvoyée par `if a_une_bulle(qui): return null` (`emotes.gd:179-180`).
   - **Correction proposée** : Dans `bac_a_sable_emotes.gd`, libérer les `BulleEmote` existantes sur `heros` avant d'appeler `Emotes.bulle_sur(...)` (ou vérifier le retour non `null`).

2. 🟠 **Où** : [pnj.gd:230-234](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/personnages/pnj.gd#L230-L234)
   - **Ce qui est faux** : Courir (`Maj`) près d'un PNJ qui a déjà une bulle (ex. le Garde juste après son `💧` d'approche à 3 cases, ou un villageois pendant son émote de vie) ou quand 3 bulles sont déjà à l'écran n'affiche pas « ! », mais consomme quand même le délai de recharge `PAUSE_SURPRISE` (10 s) pendant lequel le PNJ ne réagira plus à la course.
   - **Preuve** : `_avant_surprise = PAUSE_SURPRISE` (`pnj.gd:231`) est exécuté avant `if Emotes.bulles_a_l_ecran(self) < Emotes.MAX_A_L_ECRAN and emote("!", 0.9) != null:` (`pnj.gd:232`).
   - **Correction proposée** : Placer `_avant_surprise = PAUSE_SURPRISE` à l'intérieur du `if`, uniquement quand `emote("!", 0.9)` a réussi.

3. 🟢 **Où** : [bac_a_sable_emotes.gd:69-73](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/essai/bac_a_sable_emotes.gd#L69-L73) et [emotes.gd:32](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/personnages/emotes.gd#L32)
   - **Ce qui est faux** : Les 3 PNJ de démonstration (`Messager`, `Rapporteur`, `Patient`) écrivent leurs marqueurs dans le dictionnaire global `Emotes.marqueurs`, qui est conservé après la sortie du bac à sable et sauvegardé par `Quetes.vers_donnees()`.
   - **Preuve** : `marques[i].marqueur = CYCLE_MARQUEURS[i]` (`bac_a_sable_emotes.gd:73`) appelle `Emotes.changer_marqueur(nom_affiche, etat)` (`pnj.gd:53`).
   - **Correction proposée** : Effacer `"Messager"`, `"Rapporteur"` et `"Patient"` de `Emotes.marqueurs` dans `_exit_tree()` de `bac_a_sable_emotes.gd`.

4. 🟢 **Où** : [bac_a_sable_emotes.gd:52](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/essai/bac_a_sable_emotes.gd#L52) et [bac_a_sable_emotes.gd:64-66](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/essai/bac_a_sable_emotes.gd#L64-L66)
   - **Ce qui est faux** : Le panneau d'aide annonce « la nuit : des « Z » sortent de la maison du Dormeur », alors que l'horaire `[[0.0, "MaisonDormeur", "dormir"]]` le fait dormir jour et nuit ; de plus, son intervalle initial passé à `_pnj()` est `25.0` s (soit 7,5 à 25 s d'attente avant le premier « Z ») au lieu de `Pnj.INTERVALLE_SOMMEIL` (`9.0` s).
   - **Preuve** : `bac_a_sable_emotes.gd:52, 64-65, 143` (`p._avant_emote = randf_range(0.3, 1.0) * intervalle`).
   - **Correction proposée** : Passer `Pnj.INTERVALLE_SOMMEIL` à `_pnj("Dormeur", ...)` et aligner le texte du panneau (ou l'horaire du Dormeur).
