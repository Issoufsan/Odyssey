# Chasse aux bugs — Sons et musique (2026-12-18)

Périmètre vérifié : `jeu/systemes/sons.gd`, `jeu/interface/juke_box.gd`, `jeu/systemes/reglages.gd`, `jeu/interface/menu_depart.gd` (pages Réglages / Son et menu pause), `jeu/interface/grand_menu.gd`, `jeu/essai/village_essai.gd` (orgue / juke-box), les fichiers audio dans `assets/sons/` et les tests `test_sons.gd` / `test_reglages.gd`.

1. 🟠 **Le juke-box liste des jingles non bouclés et reste bloqué sur « ▶ En lecture » une fois terminés**
   - **Où :** `jeu/systemes/sons.gd:358-369` et `jeu/interface/juke_box.gd:104-113`
   - **Ce qui est faux :** `toutes_les_musiques()` parcourt tous les fichiers de `assets/sons/musiques/`, y compris 6 jingles/effets courts (`Victory.ogg`, `Death.ogg`, `Complete.ogg`, `Strange.ogg`, `Death Sounds - Failed Steps.ogg`, `Level Up & Quest Completed - Succesful Tromebone.ogg`) dont le `.import` a `loop=false`. Une fois le jingle fini, le lecteur s'arrête mais `Sons.musique_jukebox` reste rempli, donc le juke-box continue d'afficher `▶ En lecture` dans le silence.
   - **Preuve :** `jeu/systemes/sons.gd:367` (`if f.get_extension().to_lower() in ["ogg", "mp3", "wav"]:`), `jeu/interface/juke_box.gd:105` (`return not morceaux.is_empty() and Sons.musique_jukebox == morceaux[choix][1]`) et les `.import` sans `loop=true` dans `assets/sons/musiques/`.
   - **Correction proposée :** Exclure les jingles non bouclés de `toutes_les_musiques()` (ou vérifier `Sons.lecteur_musique().playing` dans `joue_le_choix()` / remettre `musique_jukebox = ""` quand le morceau non bouclé se termine).

2. 🟠 **Le volume dans les Réglages boucle entre 0 % et 100 %**
   - **Où :** `jeu/interface/menu_depart.gd:679`
   - **Ce qui est faux :** En baissant le volume avec `◄` à `0 %` (muet), un appui de plus passe brutalement à `100 %` (et inversement de `100 %` à `0 %`) à cause de `posmod(..., 11)`.
   - **Preuve :** `jeu/interface/menu_depart.gd:679` (`var dixiemes := posmod(roundi(Reglages.volumes[nom_bus] * 10.0) + pas, 11)`).
   - **Correction proposée :** Remplacer `posmod(..., 11)` par `clampi(roundi(Reglages.volumes[nom_bus] * 10.0) + pas, 0, 10)` pour les lignes `volume:`.

3. 🟠 **Arrêter le juke-box pendant son fondu coupe brutalement la musique du lieu**
   - **Où :** `jeu/systemes/sons.gd:309-325`
   - **Ce qui est faux :** Si on lance un morceau au juke-box puis qu'on l'arrête avant la fin du fondu (`0.8 s`), `ancien` est le lecteur du juke-box et `nouveau` est le lecteur qui était encore en train de baisser la musique du lieu ; `nouveau.stop()` la coupe net et la relance depuis `00:00`.
   - **Preuve :** `jeu/systemes/sons.gd:315-321` (`lecteur_actif = 1 - lecteur_actif` puis `nouveau.stop()` et `nouveau.volume_db = SILENCE_DB`).
   - **Correction proposée :** Si `nouveau.playing` et `nouveau.stream == charger(fichier)`, reprendre le fondu depuis son volume actuel sans appeler `nouveau.stop()` ni `nouveau.play()`.

4. 🟠 **L'ambiance météo (`pluie`, `orage`, `vent`) continue en combat (et au menu si non arrêtée)**
   - **Où :** `jeu/systemes/sons.gd:382-386` et `jeu/systemes/sons.gd:427-436`
   - **Ce qui est faux :** `_calculer_ambiances()` coupe les ambiances de carte en combat et au menu (`lieu in ["menu", "combat", "boss"]`), mais `maj_ambiances()` réapplique `ambiances_imposees` par-dessus, ce qui laisse la pluie ou l'orage jouer pendant un combat.
   - **Preuve :** `jeu/systemes/sons.gd:385` (`if z == null or lieu in ["menu", "combat", "boss"]: return`) vs `jeu/systemes/sons.gd:434-435` (`if ambiances_imposees.has(nom): cible = maxf(...)`).
   - **Correction proposée :** Ignorer `ambiances_imposees` dans `maj_ambiances()` lorsque `situation[0] in ["menu", "combat", "boss"]`.

5. 🟠 **`toutes_les_musiques()` utilise `DirAccess.get_directories_at` (risque de liste vide en jeu exporté)**
   - **Où :** `jeu/systemes/sons.gd:361`
   - **Ce qui est faux :** La ligne 364 utilise `ResourceLoader.list_directory()` pour fonctionner dans le jeu exporté, mais la ligne 361 utilise `DirAccess.get_directories_at(racine)` pour lister les sous-dossiers, ce qui peut échouer dans un `.pck` exporté.
   - **Preuve :** `jeu/systemes/sons.gd:361` (`var dossiers := Array(DirAccess.get_directories_at(racine))`) vs `jeu/systemes/sons.gd:364`.
   - **Correction proposée :** Remplacer `DirAccess.get_directories_at(racine)` par `ResourceLoader.list_directory(racine)` en filtrant les entrées terminées par `"/"`.

6. 🟢 **Aucun son à l'ouverture du menu pause (`Échap`), alors que la fermeture en joue un**
   - **Où :** `jeu/interface/menu_depart.gd:88-115`
   - **Ce qui est faux :** Ouvrir le sac (`I`), le journal (`J`), la carte (`M`) ou le juke-box (`E`) joue un son d'ouverture, mais ouvrir le menu pause (`Échap`) est silencieux alors que sa fermeture joue `menu_retour`.
   - **Preuve :** `jeu/interface/menu_depart.gd:88-115` (aucun appel `Sons.jouer_effet`) vs `jeu/interface/menu_depart.gd:645,648` (`Sons.jouer_effet("menu_retour")`).
   - **Correction proposée :** Appeler `Sons.jouer_effet("menu_valider")` dans `MenuDepart._ready()` lorsque `mode == "pause"`.

7. 🟢 **Texte d'aide incomplet dans le juke-box et pas de son d'aperçu pour le volume « Voix »**
   - **Où :** `jeu/interface/juke_box.gd:79` et `jeu/interface/menu_depart.gd:681`
   - **Ce qui est faux :** Le texte d'aide du juke-box n'indique ni `↑ ↓` ni `E` (pourtant gérés aux lignes 152-156) ; dans Réglages → Son, modifier le volume `Voix` joue `menu_deplacer` (bus `Effets`) au lieu d'un blip de voix.
   - **Preuve :** `jeu/interface/juke_box.gd:79` (`"◄ ► changer      Entrée jouer / arrêter      Échap fermer"`) et `jeu/interface/menu_depart.gd:681` (`Sons.jouer_effet("menu_deplacer")`).
   - **Correction proposée :** Mentionner `↑ ↓` / `E` dans l'aide du juke-box et jouer `Sons.blip("Sept")` quand `nom_bus == "Voix"`.

---
**Tests exécutés :**
- `outils\tests_court.bat test_sons` → `RÉSULTAT : 14 tests, 14 réussis, 0 échoués.`
- `outils\tests_court.bat test_reglages` → `RÉSULTAT : 4 tests, 3 réussis, 1 échoués.` (`test_enregistrement_relu` : erreur 12 `ERR_CANT_OPEN` sur `user://reglages.cfg`, probablement liée à l'écriture hors espace de travail dans le bac à sable).
