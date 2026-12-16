# Chasse aux bugs — Zone « Compagnons » (`2026-12-16`)

**Périmètre vérifié :** `jeu/essai/bac_a_sable_compagnons.gd`, `jeu/systemes/compagnon.gd`, `jeu/dialogues/essai_compagnons.gd`, `jeu/personnages/heros.gd`, `jeu/essai/village_essai.gd`, `jeu/systemes/sauvegarde.gd`.  
**Tests lancés :**
- `outils\tests_court.bat test_compagnon` → `RÉSULTAT : 11 tests, 11 réussis, 0 échoués.`
- `outils\tests_court.bat test_combat_a_deux` → `RÉSULTAT : 13 tests, 13 réussis, 0 échoués.`
- `outils\tests_court.bat test_barre_vie_carte` → `RÉSULTAT : 3 tests, 3 réussis, 0 échoués.`

---

## Points relevés (du plus grave au moins grave)

1. 🟠 **État de Lysa (mode « Attend ici », PV, position) perdu au changement de zone ou à la sauvegarde/chargement**  
   - **Où :** `jeu/essai/bac_a_sable_compagnons.gd:107-115` et `jeu/systemes/sauvegarde.gd:161-207`  
   - **Ce qui est faux :** Si on met Lysa en mode « Attends ici » ou qu'on modifie ses PV (`essai 3` ou après combat), puis qu'on sort de la zone (vers le village d'essai) et qu'on revient, ou qu'on sauvegarde puis recharge, Lysa réapparaît à `CASE_LYSA (2, 10)` en mode « Suit » et à `60` PV (`PV_DEPART`). Seuls son palier d'affinité (`Amitie`) et ses drapeaux (`Dialogues`) sont conservés.  
   - **Preuve :** `_poser_lysa()` instancie un nouveau `Compagnon.new()` sans restaurer `en_attente` ni `pv`, et `Sauvegarde._etat_heros_vers_donnees()` n'enregistre que `EtatHeros` (pas le compagnon).  
   - **Correction proposée :** Enregistrer `en_attente` et `pv` du compagnon dans `Sauvegarde` (ou `Monde`) et les restaurer dans `_poser_lysa()`.

2. 🟠 **Répliques de pluie et de soir/nuit masquées tant que l'affinité est ≤ 4**  
   - **Où :** `jeu/dialogues/essai_compagnons.gd:22-25` vs `53-59`  
   - **Ce qui est faux :** En début de partie (affinité ≤ 4), même s'il pleut ou qu'il fait nuit, Lysa répond toujours ses répliques génériques de faible affinité au lieu de ses répliques météo/horaire.  
   - **Preuve :** Dans `PERSONNAGES["Lysa"]`, les règles `{"si": {"affinite_max": 2}}` (l.22) et `{"si": {"affinite_max": 4}}` (l.24) sont évaluées **avant** `{"si": {"meteo": "pluie"}}` (l.53-56) et `{"si": {"moment": ["soir", "nuit"]}}` (l.58-59).  
   - **Correction proposée :** Déplacer les blocs `meteo: "pluie"` et `moment: ["soir", "nuit"]` avant les blocs `affinite_max: 2` et `affinite_max: 4` dans `essai_compagnons.gd`.

3. 🟢 **Incohérence sur la distance de suivi entre le guide et le code/panneau**  
   - **Où :** `jeu/systemes/compagnon.gd:13-14` et `jeu/essai/bac_a_sable_compagnons.gd:3,88`  
   - **Ce qui est faux :** Le guide de test annonce « Lysa te suit à 1 ou 2 cases », alors que le code et le panneau du bac à sable indiquent et appliquent « 2 à 3 cases ».  
   - **Preuve :** `DISTANCE_PROCHE := 2`, `DISTANCE_LIBRE := 3` (`compagnon.gd:13-14`) et `panneau.texte_perso = "... Lysa te suit à 2-3 cases..."` (`bac_a_sable_compagnons.gd:88`).  
   - **Correction proposée :** Mettre à jour le guide de test sur « 2 à 3 cases » (ou abaisser `DISTANCE_PROCHE`/`DISTANCE_LIBRE` si 1-2 cases est attendu).

4. 🟢 **La touche `R` ne réinitialise pas les objets au sol ni le coffre**  
   - **Où :** `jeu/essai/bac_a_sable_compagnons.gd:175-188`  
   - **Ce qui est faux :** Appuyer sur `R` réinitialise l'amitié, les dialogues, les PV et le suivi de Lysa, mais ne remet pas les objets ramassés au sol ni le contenu du `coffre_compagnons`.  
   - **Preuve :** `_reinitialiser_essai(monde)` ne touche qu'à `Amitie`, `Dialogues` et `lysa`, sans reposer les `ObjetAuSol` ni réinitialiser le coffre.  
   - **Correction proposée :** Recharger la scène lors de `R` (ou préciser sur le panneau que `R` réinitialise uniquement Lysa).

---

## Comportements vérifiés sans anomalie trouvée
- **Contournement de la clôture :** Clôture de 5 cases (`x=15, y=9..13`), `MARGE_CHEMIN := 8`, A* contourne sans blocage.
- **Mode « Attends ici » / « Suis-moi » :** `en_attente` coupe bien `_process` et `_continuer`, et met à jour `CadreCompagnon` (« Attend ici » / « Suit »).
- **Cadeaux :** `pomme` → ♥ (`+1`, retirée du sac) ; `fromage` → 💢 (`-1`, conservé dans le sac).
- **Rappel (`essai 1`) et barre de vie (`essai 3`) :** Téléportation en fondu si `dist > 10` et cycle `70% -> 40% -> 20% -> 100%` conformes.
- **Cadre en haut à droite :** Visible hors scène animée (`not monde.en_scene`), pas de chevauchement avec le HUD (en haut à gauche).
