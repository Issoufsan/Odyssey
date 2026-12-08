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
- **Mise à jour :** 2026-12-08, 09:50. **Mode : DUO.** Gemini 5 h 99 %, semaine 47 %. ✅ ENREGISTRÉ jusqu'à `0610aa13` (terminal ², règle des maquettes). ✅ **GEMINI** : bac à sable Faim fini et ENREGISTRÉ (397/397) ; à 0 de faim = perte d'endurance (pas de vie) ; rapport `rapports_gemini/faim_2026-12-08.md` (liste de ce qu'il faudra brancher si on le garde). 🔨 **CLAUDE** : site des choix FINI (accueil, pages, suivi) ; ⏸️ grand menu **B1** (Tab : Sac / Héros / Journal, héros visible + 8 emplacements, sac 30 cases, bulle de description) + **barre T** (4 cases, 1-4, en bas au centre), **dans les bacs à sable seulement** ; ne pas toucher les fichiers de Gemini. Planche : https://claude.ai/artifact/6iCp2cmxZtAJdRqshKdJrP. RESTE : site de suivi, ombre de `tas_de_rondins`, lueur de l'ange, fusion dans `main`. **QUOI TESTER** : F2 sortie nord « Faim » (F12, M, E sur Sept, touche 2) ; ² (terminal : aide, meteo pluie, heure 22, pieces 100, soin).
- **Branche git : `en-cours`** (pas encore fusionnée dans `main`). Tests : **397/397 réussis**.
- ✅ **ÉTAPE 1** : agents arrêtés, rien relancé.
- ✅ **ÉTAPE 2 : Claude + Gemini.** `sh outils/gemini.sh "tâche" [rapide|precis|gros|orchestre] [plan|accept-edits]` ; règles de Gemini dans `GEMINI.md` ; suivi en direct (fenêtre « Suivi Gemini », `outils/gemini_journal.txt`) ; commit/push interdits à Gemini. ✅ Skill Godot (godot-dev, sans serveur) pour Claude et Gemini. ✅ Agents : Claude = code + structure (`odyssey-dev`) ; Gemini = écrivain, testeur, visuel, ressources, aide-code. ✅ Suivi détaillé + quota + chien de garde.
- ✅ **ÉTAPE 3 : document maître** appliqué à la bible (`bible/01-03`), ancienne bible dans `archives/bible_avant_document_maitre/`. Décisions DUO du jour dans `docs/DECISIONS.md`. Le Drive est mis à jour aussi.
- ✅ **ÉTAPE 4 : rangement** fait et enregistré (tests 330/330). Racine : 5 fichiers ; doc dans `docs/` ; vieux dans `archives/` ; `.bat` dans `outils/`. **Ton dépôt LPC : `assets/graphismes/lpc/depot/`.** Animations pousser/porter rangées dans `lpc/packs_personnages/pousser_porter/`.
- **Monde vivant (en cours, une fonction à la fois) :** ✅ eau animée ; ✅ herbes qui s'écartent (plus visibles, dans le jeu) ; ✅ flaques après la pluie (bac à sable) ; ⬜ PNJ et météo. Puis ⬜ petits objets traversables ; ⬜ miroir de l'Atelier ; ⬜ pousser/porter. **Version à jouer : `../Odyssey_Stable/Jouer.bat`** (mise à jour à chaque étape vérifiée).
- **Ensuite (décidé, MODE DUO) :** 1) finir l'inachevé ci-dessus et fusionner dans `main` ; 2) **pousser / porter** (bac à sable d'abord ; caisses, rochers, passages secrets, objets de quête, animaux, personnes ; pas de lancer) ; 3) menu du héros à onglets et le prologue d'après la nouvelle bible.

---

## 📬 1. TES DEMANDES POUR CLAUDE (écris ici)
ON AVAIT dit que le Odyssey_Stable, est pour que je test le jeu, pendent que vous travaillez sur le jeu, mais tu n'applique pas l'idée, tu fini des test, mais ils ne sont pas appliqués. Comment font les vrai dev de jeu? Car je ne sais pas si c'est la meilleur methode, surtout que tu l'oublie.
- le fichier commence à etre long, à ranger. #* tu as ignoré plusieurs fois cette ligne, pourquoi ?*
- 💬 **Planche « Choix d'Odyssey »** (2026-12-08) : avant de coder, des maquettes à choisir (menus, villages, maisons, objets, PNJ, écrans) ; une page par sujet ; choix passés gardés et marqués « ✅ Choisi le … » avec ta remarque ; plusieurs propositions (A, B, C) à mélanger ; vraies images du jeu quand c'est possible (en MODE AUTO, montrer seulement ce qui est déjà réalisé) ; tu peux commenter sur la planche. Plus tard : un **site de suivi** complet (comptes rendus en images du MODE AUTO, rapports et feuille de route en lecture seule, stats du jeu ; comme l'ancien site, sans les branches de personnages et d'histoire). Le but premier reste les choix.
  → ✅ Règle écrite dans `CLAUDE.md` et dans ma mémoire. ✅ Planche renommée « Choix d'Odyssey », pages « Menus » et « Choix passés » (32 choix). ✅ Site de suivi : https://claude.ai/artifact/G1weQPMvvGGK3a1zAsMKgb (refait avec `python outils/fabriquer_suivi.py`). ✅ Planche : pages Accueil, Combat (3 écrans à choisir), Menus, Villages, Objets, Personnages, Choix passés.
- 💬 Maquette B : « la description est mal placée : l'inventaire va pouvoir être plus grand, mais les descriptions sont juste en bas. »
  → ✅ **Choisi : B1** (bulle). Versions : B1 (bulle à côté de l'objet, façon Minecraft) et B2 (description sous le héros) ; le sac prend toute la hauteur.
- Pousser / porter : quelle touche leur assigner, car E ne peut pas tout faire. A, F sont libres.
  → ✅ Décidé : F = porter / poser ; pousser = marcher contre. ⬜ À coder.
- Tab pour un accès rapide à l'inventaire, mais T pour accéder à l'équipement, etc.
  → ✅ Décidé (08/12, inversé) : **Tab = grand menu**, **T = barre rapide 4 cases (1-4)**, carte sur une autre touche ; bac à sable d'abord. 🔨 Maquettes à choisir.
- Avoir un terminal (comme dans Minecraft) pour le développeur, et les tests ? Commandes à définir, changement de météo plus précis, etc.
  → ✅ Décidé : touche ², développement seulement. ⬜ À coder (je proposerai la liste des commandes).
- Rajouter la faim ? Nourrir Sept et les animaux de compagnie ; idée à tester, pas forcément dans la v1.
  → ✅ Décidé : essai au bac à sable seulement. ⬜ Plus tard.
- Quand on court, on se fatigue ?
  → Ce n'était pas enregistré. ✅ Décidé : jauge d'endurance (les ennemis qui poursuivent). ⬜ Bac à sable d'abord.
- En combat, quel facteur limite le nombre de fois qu'on peut répéter la même attaque ? Ici, seulement 3 fois.
  → Ce sont les PM : 12 PM au début, 4 par sort (le Coup d'épée est illimité). ✅ Décidé : PM + attaque spéciale rechargée après plusieurs coups + attaques à plusieurs cibles + effets (venin, feu, gel). ⬜ Avec le nouvel écran de combat.

> Écris une ligne ci-dessous. Claude répond dessous (→), puis la range dans `docs/DECISIONS.md` ou `archives/ARCHIVES.md`.

- 🔨 **ÉTAPE 4** : « Analyser la structure du projet et l'optimiser : elle est désordonnée et peu intuitive, avec des dossiers inutiles. » + « Dépôt LPC (`depot util`, décompressé) : l'analyser ; ce qui est utile et pas déjà installé, le ranger et l'utiliser. Ne le consulter que quand je dis avoir déposé quelque chose. »
- 💬 « Optimiser les fichiers les plus consultés (ex. feuille de route), pour éviter de tout relire. » → ✅ Fait : ce fichier ne garde que la reprise, tes demandes et mes questions ; le reste est dans `docs/OBJECTIF_V1.md` et `docs/DECISIONS.md`.

---

## ❓ 2. MES QUESTIONS POUR TOI (réponds sous chaque question)

💬 « Merci de poser les questions de l'histoire ici, en indiquant pour quel dossier elle est, et si elle a été posée par Gemini. » → ✅ Fait : elles sont toutes ci-dessous (avant, elles étaient à la fin de `bible/03_scenario.md`). Réponds sous chacune (→), même en une ligne.

### Histoire (dossier `bible/`)
**Règle (ta réponse) : seulement des questions utiles au chapitre 1 et au développement, rien de prévu pour plus tard.** Les questions H1, H2, H3, H4, H5 et H7 (sur des chapitres futurs) sont retirées. Noté : le nom « les 7 Anciens Héros » va sûrement changer.
- **H6** (`bible/03_scenario.md`, posée par Gemini) : **Gorn** : définir ce qu'il fait et pourquoi, puis qui le finance ; aussi, qui a provoqué la Brèche Rouge. → **À décider par toi**, dans le chat avec des propositions. (La silhouette après le générique : pas nécessaire.)
- ✅ **H8** réglée le 2026-12-07 (Sana survit changée ; Brenna et Tomas gardés en plus de Garin et Elen ; « La lettre jamais envoyée » gardée ; Mirelle, Garrek, Héloïse, Corwin en réserve dans les archives) : voir `docs/DECISIONS.md`.
