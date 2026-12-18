# Chasse aux bugs — Zone « Combat » (`bac_a_sable_combat`)

Vérifié par lecture ciblée (`jeu/jeu.gd`, `jeu/essai/bac_a_sable_combat.gd`, `jeu/combat/hautes_herbes.gd`, `jeu/combat/monstre_carte.gd`, `jeu/combat/combat.gd`, `jeu/personnages/heros.gd`, `jeu/combat/donnees_monstres.gd`) et exécution des tests de la zone (`test_combat`, `test_combat_a_deux`, `test_combat_a_trois` : 49/49 réussis).

1. 🟠 **Se cacher dans les herbes du milieu ne fait pas perdre le poursuivant s'il est à 3 cases ou moins** — `jeu/combat/monstre_carte.gd:314` (et `jeu/essai/bac_a_sable_combat.gd:80-86`)
   - **Ce qui est faux :** Dans `voit_le_heros`, le monstre ne voit dans les herbes qu'à `PORTEE_HERBES` (`1.5` case), mais en poursuite (`_regarder_le_heros`), il ne perd le héros que si `distance > PORTEE_HERBES * 2.0` (`3.0` cases). Dans la petite cachette du milieu (4×3 cases), un poursuivant proche continue donc de poursuivre jusque dans les herbes au lieu d'abandonner (`?`).
   - **Preuve :** `var cache := distance > PORTEE_HERBES * 2.0 and _dans_les_herbes(h.case)` (`monstre_carte.gd:314`) vs `return Vector2(h.case - case).length() <= PORTEE_HERBES or not _dans_les_herbes(h.case)` (`monstre_carte.gd:287`).
   - **Correction :** Utiliser `distance > PORTEE_HERBES` dans `_regarder_le_heros` pour rester cohérent avec `voit_le_heros`.

2. 🟠 **Le gobelin guetteur réveille un allié étourdi après une fuite (ou en train de fuir)** — `jeu/combat/monstre_carte.gd:219, 310-312, 344-351`
   - **Ce qui est faux :** `_semblables` n'exclut que `"vaincu"` et `"combat"`. Si l'on vient de fuir `Gobelins` (étourdi 4 s) et que `GobelinSeul` voit le héros, il court prévenir `Gobelins` et appelle `allie.alerter()`, ce qui annule l'étourdissement et relance la poursuite immédiatement.
   - **Preuve :** `if m is MonstreCarte and m != self and m.groupe[0] == groupe[0] and not m.etat in ["vaincu", "combat"]` (`monstre_carte.gd:219`) et `allie.alerter()` (`monstre_carte.gd:311`).
   - **Correction :** Exclure aussi `"etourdi"` et `"fuir"` dans `_semblables` (ou vérifier `allie.etat in ["errer", "retour"]` avant d'alerter).

3. 🟢 **Les PV d'un monstre blessé après une fuite sont perdus si on quitte la carte ou si on sauvegarde/charge** — `jeu/combat/monstre_carte.gd:59-61, 475`
   - **Ce qui est faux :** `pv` et `pv_groupe` sont uniquement stockés sur le nœud `MonstreCarte`, alors que `Progression.monstres_vaincus` ne sauvegarde que les monstres vaincus. Sortir de la carte ou recharger une partie remet les monstres blessés à 100 % PV.
   - **Preuve :** `var pv_groupe: Array[int] = []` (`monstre_carte.gd:61`) ; seul `Progression.monstres_vaincus[cle]` est sauvegardé (`progression.gd:299`).
   - **Correction :** Enregistrer aussi les PV restants par `cle` dans `Progression` si la persistance entre cartes/sauvegardes est souhaitée.

4. 🟢 **Article masculin forcé dans le texte d'intro par défaut pour un monstre féminin** — `jeu/combat/combat.gd:805-806` (avec `jeu/combat/donnees_monstres.gd:42`)
   - **Ce qui est faux :** Pour un combat normal de face contre un monstre seul sans texte d'intro fourni, le jeu affiche `"Un gelée verte apparaît !"` ou `"Un araignée apparaît !"`.
   - **Preuve :** `return "Un %s apparaît !" % ennemis[0].nom.to_lower()` (`combat.gd:806`).
   - **Correction :** Ajouter un champ `"article"` (ou `"feminin"`) dans `DonneesMonstres.FICHES` et l'utiliser dans `_intro_par_defaut()`.

5. 🟢 **Message « Impossible de fuir ! » identique si la fuite échoue au hasard ou est interdite (boss)** — `jeu/combat/combat.gd:887-891`
   - **Ce qui est faux :** Quand la fuite est autorisée mais rate le tirage de pourcentage (`chance_de_fuite`), le jeu affiche `"Impossible de fuir !"`, comme contre un boss.
   - **Preuve :** `if _peut_fuir() and (action.get("reussite", randi_range(1, 100) <= chance)): ... await _dire("Impossible de fuir !", 0.9)` (`combat.gd:887-891`).
   - **Correction :** Afficher `"La fuite échoue !"` quand `_peut_fuir()` est vrai mais que le tirage échoue.

6. 🟢 **Déplacement du guetteur ou de retour sans contournement d'obstacle** — `jeu/combat/monstre_carte.gd:239-249`
   - **Ce qui est faux :** `_pas_vers` ne teste que les 2 axes directs vers la cible ; si un autre monstre ou un décor bloque ces 2 cases, le monstre reste immobile sans contourner.
   - **Preuve :** `for d in [principal, second]:` (`monstre_carte.gd:245`).
   - **Correction :** Essayer les directions perpendiculaires libres en secours si `principal` et `second` sont bloqués.

7. 🟢 **Comparaison flottante exacte sur les 6 heures de réapparition** — `jeu/combat/monstre_carte.gd:103`
   - **Ce qui est faux :** `heure_absolue() - float(Progression.monstres_vaincus[cle]) >= HEURES_REAPPARITION` peut valoir `5.99999999999999` juste après 3 appuis sur `F12` (+2.0 h × 3) selon l'heure de départ.
   - **Preuve :** `if heure_absolue() - float(Progression.monstres_vaincus[cle]) >= HEURES_REAPPARITION:` (`monstre_carte.gd:103`).
   - **Correction :** Comparer à `HEURES_REAPPARITION - 0.001`.

---
**Ce qui fonctionne (vérifié dans le code et les tests) :**
- Écran de combat non bloqué (y compris Échap en visée, double Échap pour fuir, et écran de victoire).
- PV du héros conservés après une fuite (`EtatHeros.pv = pv_apres_combat(heros_combat)`), touche `C` fonctionnelle hors combat.
- Avantage par derrière (`E` ou contact), désavantage pris dans le dos, meute de loups, chef gobelin nocturne et fuite de la gelée au niveau 4+.
