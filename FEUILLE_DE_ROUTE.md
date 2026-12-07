# Feuille de route d'Odyssey

**Notre fichier pour communiquer**, gardé **court** : seulement ce qui bouge. Claude le lit à chaque étape.
Écris tes demandes en partie 1 (ou n'importe où avec `#*`). Tes rapports de test : `RAPPORTS.md`.

**Les autres fichiers** (Claude ne les relit qu'au besoin, pour économiser les tokens) :
- `docs/OBJECTIF_V1.md` : contenu de la v1, les versions, où on en est, les idées, les règles de travail ;
- `docs/DECISIONS.md` : toutes les décisions prises ; `archives/ARCHIVES.md` : les anciennes demandes et l'historique ;
- `bible/00_document_maitre.md` : copie de ton document maître (Drive), la source de l'histoire.

**Légende :** ✅ fait · 🔨 en cours · ⬜ à faire · ⏸️ mis de côté · 💬 ta demande, traitée

---

## 📍 REPRISE (mis à jour à chaque étape : si Claude s'arrête d'un coup, tout est ici)
- **Mise à jour :** 2026-12-07, soir. **Mode : DUO.** Questions d'histoire déplacées en partie 2 (H1-H8). RAPPORTS.md raccourci (quoi tester en haut). Version à jouer à jour (eau). ✅ Herbes qui s'écartent (bac à sable, test_herbes, 336/336). 🔨 Flaques : Gemini travaille (`jeu/monde/flaques.gd`, `bac_a_sable_meteo.gd`) ; Claude relira. Ensuite : herbes dans les vraies cartes si validé.
- **Branche git : `en-cours`** (pas encore fusionnée dans `main`). Tests : **330/330 réussis**.
- ✅ **ÉTAPE 1** : agents arrêtés, rien relancé.
- ✅ **ÉTAPE 2 : Claude + Gemini.** `sh outils/gemini.sh "tâche" [rapide|precis|gros|orchestre] [plan|accept-edits]` ; règles de Gemini dans `GEMINI.md` ; suivi en direct (fenêtre « Suivi Gemini », `outils/gemini_journal.txt`) ; commit/push interdits à Gemini. ✅ Skill Godot (godot-dev, sans serveur) pour Claude et Gemini. ✅ Agents : Claude = code + structure (`odyssey-dev`) ; Gemini = écrivain, testeur, visuel, ressources, aide-code. ✅ Suivi détaillé + quota + chien de garde.
- ✅ **ÉTAPE 3 : document maître** appliqué à la bible (`bible/01-03`), ancienne bible dans `archives/bible_avant_document_maitre/`. Décisions DUO du jour dans `docs/DECISIONS.md`. Le Drive est mis à jour aussi.
- ✅ **ÉTAPE 4 : rangement** fait et enregistré (tests 330/330). Racine : 5 fichiers ; doc dans `docs/` ; vieux dans `archives/` ; `.bat` dans `outils/`. **Ton dépôt LPC : `assets/graphismes/lpc/depot/`.** Animations pousser/porter rangées dans `lpc/packs_personnages/pousser_porter/`.
- **Monde vivant (en cours, une fonction à la fois) :** ✅ eau animée ; ✅ herbes qui s'écartent (bac à sable) ; 🔨 flaques après la pluie (Gemini) ; ⬜ PNJ et météo. Puis ⬜ petits objets traversables ; ⬜ miroir de l'Atelier ; ⬜ pousser/porter. **Version à jouer : `../Odyssey_Stable/Jouer.bat`** (mise à jour à chaque étape vérifiée).
- **Ensuite (décidé, MODE DUO) :** 1) finir l'inachevé ci-dessus et fusionner dans `main` ; 2) **pousser / porter** (bac à sable d'abord ; caisses, rochers, passages secrets, objets de quête, animaux, personnes ; pas de lancer) ; 3) menu du héros à onglets et le prologue d'après la nouvelle bible.

---

## 📬 1. TES DEMANDES POUR CLAUDE (écris ici)

> Écris une ligne ci-dessous. Claude répond dessous (→), puis la range dans `docs/DECISIONS.md` ou `archives/ARCHIVES.md`.

- 🔨 **ÉTAPE 4** : « Analyser la structure du projet et l'optimiser : elle est désordonnée et peu intuitive, avec des dossiers inutiles. » + « Dépôt LPC (`depot util`, décompressé) : l'analyser ; ce qui est utile et pas déjà installé, le ranger et l'utiliser. Ne le consulter que quand je dis avoir déposé quelque chose. »
- 💬 « Optimiser les fichiers les plus consultés (ex. feuille de route), pour éviter de tout relire. » → ✅ Fait : ce fichier ne garde que la reprise, tes demandes et mes questions ; le reste est dans `docs/OBJECTIF_V1.md` et `docs/DECISIONS.md`.

---

## ❓ 2. MES QUESTIONS POUR TOI (réponds sous chaque question)

💬 « Merci de poser les questions de l'histoire ici, en indiquant pour quel dossier elle est, et si elle a été posée par Gemini. » → ✅ Fait : elles sont toutes ci-dessous (avant, elles étaient à la fin de `bible/03_scenario.md`). Réponds sous chacune (→), même en une ligne.

### Histoire (dossier `bible/`, posées par Gemini en réécrivant la bible, relues par Claude). Aucune n'est urgente pour la v1.
- **H1** (`bible/02_personnages.md`) : nom du Grand Héros ami d'Aldren ? (prévu au chapitre 2)
- **H2** (`bible/02_personnages.md`) : véritable origine de Sept (lien avec les 7 Anciens Héros, l'éther, ou le sanctuaire de la Crypte) ?
- **H3** (`bible/02_personnages.md`) : origine et arc de Lysa Corvain au chapitre 4 (sans agent secret de l'Église) ?
- **H4** (`bible/01_monde.md`) : les 7 Anciens Héros : noms, pouvoirs, lien avec les 7 éléments du combat ? Quel fragment Séraphin a-t-il absorbé dans sa grotte ?
- **H5** (`bible/01_monde.md`) : nom de la rareté au-dessus de Légendaire (Épée Scellée) ; nom et effet de l'objet Légendaire scellé de l'option « Poursuivre » ?
- **H6** (`bible/03_scenario.md`) : chapitre 1 : qui finance Gorn ? qui a provoqué la Brèche Rouge à Valcreux ? qui est la silhouette au reliquaire écarlate (après le générique) ?
- **H7** (`bible/03_scenario.md`) : retour de Kael Dorran : sous quelle forme ? (reprendre l'idée des « Transformés » ?)
- **H8** (`bible/02_personnages.md`) : anciens personnages : on garde, adapte ou supprime Mirelle, Garrek, Héloïse, Grand-Maître Corwin, Brenna, Tomas, la quête « La lettre jamais envoyée » ? Que devient Sana après la Brèche Rouge ?

