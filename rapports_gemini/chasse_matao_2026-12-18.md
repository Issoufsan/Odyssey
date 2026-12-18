# Chasse aux bugs — Zone « Météo » (2026-12-18)

## Ce qui a été vérifié (conforme)
- Accès via `F6` (`jeu/jeu.gd:21`) et `² aller bac meteo` (`jeu/interface/terminal_dev.gd:59`), touche `F11` (`jeu/jeu.gd:222-225`) et `F12` (`jeu/jeu.gd:220-221`).
- Commandes `essai 1` à `5` et `essai 0` (`jeu/essai/bac_a_sable_meteo.gd:92-98`), fondu de 6 s (`jeu/monde/meteo.gd:76,303-305`).
- Comportement sous la pluie : Pia rentre chez elle (`HORAIRE_PIA` + `flaner` + `marqueur == ""`), Tom reste à son étal (`ETAL_TOM` + `aller`), Lou reste dehors (`marqueur = "mission"`), et `F12` la nuit fait dormir les trois à 21 h tout en atténuant la teinte météo et les ombres (`jeu/personnages/pnj.gd:359-362`, `jeu/monde/meteo.gd:336-356`).
- Intérieurs (`exterieur = false`) : ni pluie, ni brume, ni feuilles, ni flash d'éclair, ni teinte météo (`jeu/monde/meteo.gd:293-309,407,439,496,534`, `jeu/monde/monde.gd:176-179`).
- Flaques sur terre et herbe rase : apparition, croissance, ronds de gouttes et séchage selon météo et nuit (`jeu/monde/flaques.gd:214-297`).
- Tests unitaires exécutés : `test_meteo` (12/12 réussis) et `test_flaques` (7/7 réussis).

## Bugs et anomalies relevés (du plus grave au moins grave)

1. 🟠 **Superposition des deux textes d'aide en haut à gauche dans le bac à sable météo**
   - **Où :** `jeu/essai/bac_a_sable_meteo.gd:83,110-119` et `jeu/essai/aide_essai.gd:114-117`
   - **Ce qui est faux :** `bac_a_sable_meteo.gd` crée un `Label` d'aide sur un `CanvasLayer` (couche 95) à `Vector2(6, 44)`, exactement au même endroit que le cadre commun `AideEssai` (couche 50, affiché par `monde.gd:153` juste sous le HUD). Les deux affichages se chevauchent à l'écran.
   - **Preuve :** `indice.position = Vector2(6, 44)` (`bac_a_sable_meteo.gd:115`) et `return Vector2(r.position.x, r.end.y + ECART_SOUS_HUD)` (`aide_essai.gd:117`).
   - **Correction proposée :** Définir `const AIDE_ESSAI` dans `bac_a_sable_meteo.gd` pour les commandes et placer `indice` (état météo/heure) sous le cadre `AideEssai` (ou à droite).

2. 🟠 **Lou apparaît à l'intérieur de `MaisonPia` à l'entrée du bac à sable s'il pleut déjà**
   - **Où :** `jeu/essai/bac_a_sable_meteo.gd:80-81,146-155` et `jeu/personnages/pnj.gd:80,359-362`
   - **Ce qui est faux :** `lou.marqueur = "mission"` est posé après `_pnj(...)`, qui appelle déjà `add_child(p)`. Pendant `Pnj._ready()`, `marqueur` vaut donc encore `""` : s'il pleut déjà en entrant dans la carte (météo forcée avant `F6` ou hasard du jour pluvieux), `doit_s_abriter` vaut `true` et Lou est placé dans `MaisonPia`, puis en ressort à pied dès la première image.
   - **Preuve :** `add_child(p)` dans `_pnj` (`bac_a_sable_meteo.gd:154`) s'exécute avant `lou.marqueur = "mission"` (`bac_a_sable_meteo.gd:81`), et `doit_s_abriter` teste `marqueur == ""` (`pnj.gd:362`).
   - **Correction proposée :** Passer le marqueur en paramètre de `_pnj(...)` et l'assigner avant `add_child(p)`.

3. 🟢 **Les flaques sont perdues en sortant/revenant ou après sauvegarde puis chargement**
   - **Où :** `jeu/monde/flaques.gd:78` et `jeu/systemes/sauvegarde.gd:168,217-220`
   - **Ce qui est faux :** La liste `flaques` n'existe qu'en mémoire sur le nœud `Flaques` de la zone ; quitter la zone puis revenir (ou sauvegarder et recharger) efface toutes les flaques en cours, même s'il pleut toujours.
   - **Preuve :** `var flaques: Array[Dictionary] = []` (`flaques.gd:78`) et la clé `"meteo"` de `sauvegarde.gd:168` ne contient que `saison`, `forcee` et `graine`.
   - **Correction proposée :** Persister ou pré-remplir les flaques selon la météo en cours si souhaité, sinon documenter cette limite.

4. 🟢 **`² meteo hasard` affiche le temps de `"village"` quel que soit le lieu**
   - **Où :** `jeu/interface/terminal_dev.gd:471` et `jeu/monde/meteo.gd:183`
   - **Ce qui est faux :** `_cmd_meteo(["hasard"])` appelle `Meteo.temps_actuel()` sans argument, ce qui lit le lieu par défaut `"village"` au lieu du `zone.meteo` de la carte active (ex. `"lisiere"`).
   - **Preuve :** `return "Météo remise au hasard (%s)." % Meteo.temps_actuel()` (`terminal_dev.gd:471`).
   - **Correction proposée :** Passer le `meteo` de `_zone_active()` (s'il est non vide) à `Meteo.temps_actuel(...)`.

5. 🟢 **Les gouttes de pluie suivent la caméra au lieu du monde**
   - **Où :** `jeu/monde/meteo.gd:375-390,412`
   - **Ce qui est faux :** Les gouttes stockent leurs coordonnées par rapport au coin de l'écran (`vue().position`), ce qui les fait glisser avec la caméra quand le héros court vite (contrairement aux éclaboussures qui sont bien en coordonnées de carte).
   - **Preuve :** `var bas := coin + Vector2(g["x"], g["y"]).floor()` (`meteo.gd:412`) avec `coin := vue().position.floor()`.
   - **Correction proposée :** Convertir les gouttes en coordonnées de carte avec réapparition dans la vue, ou conserver ce compromis léger.
