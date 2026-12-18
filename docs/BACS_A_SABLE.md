# Plan du 18/12

> **Choix d'Issouf (18/12)** : ne garder **qu'un seul bac à sable principal**, ouvert avec **F2** (le village d'essai). La boutique et les émotes vont dans le vrai jeu. Un bac à sable qui n'a qu'un petit but (ex. émotes) n'est pas gardé. Les essais finis vont dans le vrai jeu.

## Inventaire des bacs à sable (`jeu/essai/bac_a_sable_*.gd`)

*(Pour mémoire : `jeu/essai/bac_a_sable.gd` — arène, sac, animaux, ombres, herbes, ruisseau, coffre, maison ; tests : `test_affichage_discret.gd`, `test_barre_rapide.gd`, `test_bugs_0812.gd`, `test_coffres.gd`, `test_combat.gd`, `test_createur.gd`, `test_defauts_rapport.gd`, `test_eau.gd`, `test_herbes.gd`, `test_interactions.gd`, `test_ombres.gd`, `test_rapport_0812.gd`, `test_sac.gd` ; accès : `F3` dans `jeu/jeu.gd`, `aller bac principal` dans `jeu/interface/terminal_dev.gd` ; proposition : **fusionner avec `village_essai.gd` en un seul bac principal ouvert par `F2`**.)*

- **`bac_a_sable_boutique.gd`** — Montre : boutique (Marchande d'essai), quête d'essai « Un gâteau pour Maëlle », journal de quêtes (`J`) — Tests : `test_boutique.gd`, `test_decors.gd`, `test_defauts_rapport.gd`, `test_quetes.gd`, `test_rapport_0812.gd` — Accès : `F7` (`jeu/jeu.gd`), `aller bac boutique` (`terminal_dev.gd`), sortie sud-est de `village_essai.gd` — Proposition : **mettre dans le vrai jeu** (échoppe de Tessa `jeu/cartes/valcreux/interieurs/echoppe.gd` et/ou étal du marché dans `jeu/cartes/valcreux/valcreux.gd`), puis **retirer**.
- **`bac_a_sable_combat.gd`** — Montre : combat complet (monstres visibles qui errent et poursuivent, hautes herbes, herbes pour se cacher, mini-boss Gorn, chef gobelin de nuit) — Tests : `test_barre_vie_carte.gd`, `test_bugs_0812.gd`, `test_rapport_0812.gd` — Accès : `F4` (`jeu/jeu.gd`), `aller bac combat` (`terminal_dev.gd`), sortie sud-ouest de `village_essai.gd` — Proposition : **fondre dans le bac principal** (zone d'essai combat + hautes herbes dans le bac F2) et porter les monstres/herbes dans `jeu/cartes/valcreux/lisiere.gd`, puis **retirer**.
- **`bac_a_sable_compagnons.gd`** — Montre : Lysa qui suit/attend, réagit à l'arrêt, dialogues/cadeaux, combat à deux et à trois, cadre d'état — Tests : `test_barre_vie_carte.gd`, `test_combat_a_deux.gd`, `test_combat_a_trois.gd`, `test_compagnon.gd`, `test_defauts_rapport.gd`, `test_menu_heros.gd` — Accès : pas de touche F3-F10, `aller bac compagnons` (`terminal_dev.gd`), sortie nord-est de `village_essai.gd` — Proposition : **fondre dans le bac principal** (essai du combat à deux/trois en cours), puis **retirer** une fois validé dans le vrai jeu.
- **`bac_a_sable_dialogues.gd`** — Montre : dialogues à choix, répliques selon l'heure/pluie, affinité et palier « Ami », onglet Liens du journal (`J`) — Tests : `test_defauts_rapport.gd`, `test_dialogues.gd` — Accès : `F5` (`jeu/jeu.gd`), `aller bac dialogues` (`terminal_dev.gd`) — Proposition : **retirer** (essai fini, système `dialogues.gd` déjà prêt pour le vrai jeu).
- **`bac_a_sable_emotes.gd`** — Montre : émotes de caractère automatiques, réactions au héros (course, approche), « Z » du dormeur, marqueurs de quête (`!`, `?`) — Tests : `test_defauts_rapport.gd`, `test_emotes.gd`, `test_rapport_0812.gd` — Accès : pas de touche F3-F10, `aller bac emotes` (`terminal_dev.gd`) — Proposition : **mettre dans le vrai jeu** (`jeu/cartes/valcreux/valcreux.gd`, `champs.gd`, `lisiere.gd` où les émotes de caractère sont déjà en place, en y ajoutant les marqueurs de quête et réactions manquants), puis **retirer**.
- **`bac_a_sable_faim.gd`** — Montre : jauge de faim du héros et de Sept, manger (`N` / sac), perte d'endurance à 0 — Tests : `test_defauts_rapport.gd`, `test_faim.gd` — Accès : pas de touche F3-F10, `aller bac faim` (`terminal_dev.gd`), sortie nord de `village_essai.gd` — Proposition : **retirer** (fonction en attente / non développée ; garder uniquement le système `jeu/systemes/faim.gd` ou un test unitaire sans carte dédiée).
- **`bac_a_sable_horaires.gd`** — Montre : 3 villageois avec emploi du temps (`horaire.gd`) + 1 promeneur sans horaire, cycle jour/nuit (`F12`) — Tests : `test_defauts_rapport.gd`, `test_horaires.gd`, `test_pnj_vie.gd`, `test_rapport_0812.gd` — Accès : `F9` (`jeu/jeu.gd`), `aller bac horaires` (`terminal_dev.gd`) — Proposition : **retirer** (essai fini, déjà en place dans `jeu/cartes/valcreux/horaires_valcreux.gd` et `valcreux.gd`).
- **`bac_a_sable_interieur.gd`** — Montre : intérieur de test (porte `E`, PNJ derrière comptoir, bibliothèque, lit) — Tests : `test_defauts_rapport.gd`, `test_interactions.gd` — Accès : pas de touche F3-F10, `aller bac interieur` (`terminal_dev.gd`), maison de test de `bac_a_sable.gd` — Proposition : **retirer** (essai fini, déjà utilisé dans tous les intérieurs de `jeu/cartes/valcreux/interieurs/`).
- **`bac_a_sable_meteo.gd`** — Montre : météo (clair, nuageux, pluie, brouillard, orage), saisons, flaques, réaction des PNJ sous la pluie — Tests : `test_defauts_rapport.gd`, `test_flaques.gd`, `test_meteo.gd`, `test_terminal_dev.gd` — Accès : `F6` (`jeu/jeu.gd`), `aller bac meteo` (`terminal_dev.gd`) — Proposition : **retirer** (essai fini, météo et saisons déjà actives dans `valcreux.gd`, `champs.gd`, `lisiere.gd` et le bac principal avec `F11`).
- **`bac_a_sable_pousser.gd`** — Montre : caisses à pousser, bouton au sol + barrière, objets portables (`E`), gros rocher, réinitialisation (`R`) — Tests : `test_defauts_rapport.gd`, `test_pousser_porter.gd` — Accès : pas de touche F3-F10, `aller bac pousser` (`terminal_dev.gd`), sortie ouest-sud-ouest de `village_essai.gd` — Proposition : **fondre dans le bac principal** (essai en cours, pas encore dans Valcreux), puis **retirer**.
- **`bac_a_sable_sauvegarde.gd`** — Montre : autel (`[E] Prier`), coffre et objets persistants, accès crypte donjon, menu pause — Tests : `test_rapport_0812.gd`, `test_sauvegarde.gd` — Accès : `F8` (`jeu/jeu.gd`), `aller bac sauvegarde` (`terminal_dev.gd`) — Proposition : **mettre dans le vrai jeu** (poser un vrai `Autel` interactif dans `jeu/cartes/valcreux/interieurs/chapelle.gd` ou à Valcreux), puis **retirer**.
- **`bac_a_sable_sauvegarde_donjon.gd`** — Montre : crypte « donjon » (`donjon = true`) où la sauvegarde manuelle est grisée sauf près de l'autel — Tests : `test_sauvegarde.gd` — Accès : pas de touche F3-F10, `aller bac donjon` (`terminal_dev.gd`), porte depuis `bac_a_sable_sauvegarde.gd` — Proposition : **retirer** (avec `bac_a_sable_sauvegarde.gd` ; tester `donjon = true` sur une zone dédiée dans `test_sauvegarde.gd` ou lors de l'ajout du premier vrai donjon).
- **`bac_a_sable_scenes.gd`** — Montre : scènes animées (`Cinematique` : ouverture et rencontre avec Mira) — Tests : `test_defauts_rapport.gd`, `test_scenes.gd` — Accès : `F10` (`jeu/jeu.gd`), `aller bac scenes` (`terminal_dev.gd`) — Proposition : **retirer** (essai fini, `Cinematique` déjà utilisé dans le vrai jeu).

## Liste des changements de code (dans l'ordre)

1. **Mettre la boutique dans le vrai jeu** :
   - `jeu/cartes/valcreux/interieurs/echoppe.gd` (`meubler()`) et/ou `jeu/cartes/valcreux/valcreux.gd` (`_ready()` / placement des PNJ) : brancher l'ouverture de `Boutique` sur Tessa (ou l'étal du marché) et les quêtes/dialogues associés.
2. **Mettre les émotes et marqueurs de quête dans le vrai jeu** :
   - `jeu/cartes/valcreux/valcreux.gd`, `jeu/cartes/valcreux/champs.gd`, `jeu/cartes/valcreux/lisiere.gd` : vérifier le placement des émotes de caractère, des réactions et des marqueurs de quête (`!`, `?`).
3. **Mettre l'autel de sauvegarde dans le vrai jeu** :
   - `jeu/cartes/valcreux/interieurs/chapelle.gd` (`meubler()`) ou `jeu/cartes/valcreux/valcreux.gd` : remplacer/compléter le décor par un vrai `Autel` interactif (`[E] Prier`).
4. **Fondre les essais actifs dans le bac à sable principal unique (`F2`)** :
   - `jeu/essai/village_essai.gd` et `jeu/essai/bac_a_sable.gd` : regrouper en une seule carte (`F2`) le village d'essai et les essais actifs (arène/combat de `bac_a_sable_combat.gd`, énigme/caisses de `bac_a_sable_pousser.gd`, compagnons de `bac_a_sable_compagnons.gd`), et supprimer `SORTIES` vers les anciens bacs séparés.
5. **Nettoyer les raccourcis clavier et les commandes de voyage** :
   - `jeu/jeu.gd` : supprimer `RACCOURCIS_BACS` (`KEY_F3` à `KEY_F10`) et la branche `KEY_F3..KEY_F10` dans `_unhandled_input()`, ne garder que `KEY_F2` vers le bac principal unique.
   - `jeu/interface/terminal_dev.gd` : réduire `BACS` au seul bac principal (ou simplifier `aller` pour ne garder que `aller village` et `aller valcreux`).
   - `jeu/interface/fenetre_voyage.gd` (et son appel dans `jeu/essai/village_essai.gd`) : retirer la fenêtre de voyage entre bacs à sable.
6. **Mettre à jour les tests (`tests/`)** :
   - Pointer vers le vrai jeu (`valcreux.tscn`, `echoppe.tscn`, `chapelle.tscn`, `champs.tscn`, `lisiere.tscn`) pour les tests des fonctions finies (`test_boutique.gd`, `test_quetes.gd`, `test_emotes.gd`, `test_dialogues.gd`, `test_horaires.gd`, `test_pnj_vie.gd`, `test_meteo.gd`, `test_flaques.gd`, `test_scenes.gd`, `test_sauvegarde.gd`, `test_interactions.gd`, `test_decors.gd`, `test_terminal_dev.gd`).
   - Pointer vers le bac principal unique (`F2`) pour les essais encore en cours (`test_combat_a_deux.gd`, `test_combat_a_trois.gd`, `test_compagnon.gd`, `test_barre_vie_carte.gd`, `test_pousser_porter.gd`, `test_bugs_0812.gd`, `test_menu_heros.gd`, `test_rapport_0812.gd`, `test_defauts_rapport.gd`).
   - Adapter `test_faim.gd` (tester `Faim` sans carte dédiée si `bac_a_sable_faim` est retiré).
7. **Supprimer les anciens fichiers et vérifier** :
   - Supprimer les `.gd` et `.tscn` des `bac_a_sable_*` retirés, mettre à jour le tableau dans `docs/BACS_A_SABLE.md`, puis lancer `outils\tests_court.bat` (0 échec, 0 `SCRIPT ERROR`).

---

# Les bacs à sable d'Odyssey

> Tenu par Claude. Lu par le site Odyssey (onglet Feuille de route, « ④ Bacs à sable ») : Issouf y décide en un clic.
> **Les 3 états** (règle proposée le 11/12) :
> - 🧪 **En essai** : relié au village d'essai (F2), la fonction s'y essaie encore.
> - ✅ **Fini** : la fonction est dans le vrai jeu. Le bac à sable sort du village d'essai, mais reste ouvrable (touche F ou terminal `aller`) pour revérifier un bug. Ses tests restent.
> - 🗑️ **Retiré** : effacé du projet, seulement quand le vrai jeu et ses tests couvrent tout ce qu'il montrait.
> Une zone de test des testeurs suit son bac à sable : bac fini = zone « dans le vrai jeu » ; bac retiré = zone retirée.

| Bac à sable | Accès | État | Ce qu'on y essaie |
|---|---|---|---|
| Principal | F3, F2 puis est | 🧪 En essai | Arène, sac, animaux, ombres, vitesse |
| Combat | F4, F2 puis sud-ouest | 🧪 En essai | Combat complet : monstres, herbes, niveaux |
| Boutique | F7, F2 puis sud-est | 🧪 En essai | Boutique, journal de quêtes |
| Pousser et porter | F2 puis ouest | 🧪 En essai | Caisses, objets portés, énigme |
| Faim | F2 puis nord | 🧪 En essai | Faim du héros et de Sept (en attente : pas développée pour l'instant, 14/12) |
| Compagnons | F2 puis est-nord-est | 🧪 En essai | Lysa suit librement (validé pour la v0.1, 16/12), laisse passer, vit à l'arrêt (regarde, réagit, s'assoit), parle, cadeau, attendre ; **combat à deux** (16/12, à tester) et **à trois** (17/12, à tester) : parler à un monstre au nord de la rue |
| Dialogues | F5 | ✅ Fini | Dialogues à choix, affinités |
| Météo et saisons | F6 | ✅ Fini | Pluie, brouillard, orage, saisons |
| Sauvegarde | F8 | ✅ Fini | Autel, coffre, crypte « donjon » |
| Horaires | F9 | ✅ Fini | Horaires des PNJ |
| Scènes | F10 | ✅ Fini | Scènes animées |
| Émotes | terminal `aller` | ✅ Fini | Émotes, marqueurs de quête |
| Intérieur | terminal `aller` | ✅ Fini | Intérieurs des maisons |
