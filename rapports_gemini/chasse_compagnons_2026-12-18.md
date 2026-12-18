# Chasse aux bugs — Zone « Compagnons » (2026-12-18)

Tests lancés : `outils\tests_court.bat test_compagnon` → `RÉSULTAT : 15 tests, 15 réussis, 0 échoués.`

---

1. 🔴 **Choisir « Au revoir » dans le menu `[E]` fige définitivement le compagnon sur place**
   - **Où :** [compagnon.gd:607-629](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/systemes/compagnon.gd#L607-L629) (et [compagnon.gd:215-229](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/systemes/compagnon.gd#L215-L229))
   - **Ce qui est faux :** `parler()` appelle `super.parler(heros)` qui passe `en_discussion = true`. Quand le joueur choisit « Au revoir » dans le menu, aucune branche de `_sur_choix_menu()` ne correspond, donc `fin_de_discussion()` n'est jamais appelée : `en_discussion` reste `true` et le compagnon cesse de suivre le héros (`_process` sort dès la ligne 117) tout en affichant encore « suit » dans le cadre en haut à droite.
   - **Preuve :** Dans `_sur_choix_menu` ([compagnon.gd:607-629](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/systemes/compagnon.gd#L607-L629)), seules les options `"Parler"`, `"Donner un objet"` et `["Attends ici", "Suis-moi"]` sont traitées ; `test_compagnon.gd:459` choisit `"Au revoir"` sans vérifier `not sept.en_discussion`.
   - **Correction proposée :** Ajouter une branche `else: fin_de_discussion()` à la fin de `_sur_choix_menu()`.

2. 🟠 **Fermer le menu `[E]` avec Échap bloque aussi le compagnon et laisse un signal pendant**
   - **Où :** [compagnon.gd:226-227](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/systemes/compagnon.gd#L226-L227)
   - **Ce qui est faux :** `parler()` connecte uniquement `monde.dialogue.choisi` (en `CONNECT_ONE_SHOT`), mais pas `monde.dialogue.fini`. Si la boîte de dialogue est fermée sans choix (Échap, [boite_dialogue.gd:349](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/boite_dialogue.gd#L349)), `en_discussion` reste `true` et la connexion `choisi` reste active jusqu'au prochain dialogue à choix du jeu.
   - **Preuve :** [compagnon.gd:226-227](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/systemes/compagnon.gd#L226-L227) ne connecte pas `fini` et ne déconnecte pas `_sur_choix_menu` si le menu est annulé.
   - **Correction proposée :** Connecter `monde.dialogue.fini` à une méthode de nettoyage qui déconnecte `_sur_choix_menu` si besoin et appelle `fin_de_discussion()`.

3. 🟠 **`essai 1` peut forcer 3 compagnons à suivre en même temps (dépasse la limite de 2)**
   - **Où :** [bac_a_sable_compagnons.gd:182](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/essai/bac_a_sable_compagnons.gd#L182)
   - **Ce qui est faux :** Si le joueur a mis Lysa en attente et demandé à Jin de suivre (Sept + Jin actifs = `SUIVEURS_MAX` = 2), puis lance `²` → `essai 1`, `_eloigner_lysa()` appelle `lysa.suivre()` sans vérifier `lysa.peut_suivre()`, ce qui fait suivre les 3 compagnons simultanément.
   - **Preuve :** [bac_a_sable_compagnons.gd:182](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/essai/bac_a_sable_compagnons.gd#L182) appelle `lysa.suivre()` directement sans garde `peut_suivre()`.
   - **Correction proposée :** Dans `_eloigner_lysa()`, si `not lysa.peut_suivre()`, mettre `sept.attendre()` (ou refuser avec un message) avant `lysa.suivre()`.

4. 🟢 **Libellés du cadre en haut à droite différents du guide (« suit / attend » vs « Suit / Attend ici »)**
   - **Où :** [bac_a_sable_compagnons.gd:316](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/essai/bac_a_sable_compagnons.gd#L316)
   - **Ce qui est faux :** Le cadre affiche `"Lysa : suit"` et `"Lysa : attend"` en minuscules, alors que le guide attend « Suit » ou « Attend ici » (à noter que `tests/test_compagnon.gd` teste actuellement `"Lysa : suit"` et `"Lysa : attend"`).
   - **Preuve :** `l.text = "%s : %s" % [c.nom_compagnon, "attend" if c.en_attente else "suit"]` ([bac_a_sable_compagnons.gd:316](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/essai/bac_a_sable_compagnons.gd#L316)).
   - **Correction proposée :** Remplacer `"attend" if c.en_attente else "suit"` par `"Attend ici" if c.en_attente else "Suit"` (et mettre à jour `test_compagnon.gd` si souhaité).
