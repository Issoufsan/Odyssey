# Façon de travailler, vérification, fin d'étape

Texte complet des règles, sorti de `CLAUDE.md` le 18/12 pour alléger les conversations. `CLAUDE.md` passe avant en cas de différence.

## À LIRE AU DÉBUT DE CHAQUE SÉANCE
**➡️ Toujours : la commande `/demarrer` au début de chaque séance (et après un /clear), la commande `/fin-etape` à chaque fin d'étape** (`.claude/skills/demarrer/` et `.claude/skills/fin-etape/` : les listes complètes, point par point ; demandé le 09/12, car le projet grandit et des détails étaient oubliés). Les points ci-dessous restent la source des règles.
00. UNE SEULE façon de travailler (14/12, le MODE AUTO est supprimé à la demande d'Issouf) : questions, choix sur maquettes, puis son accord avant de commencer (dans le chat, ou d'avance sur « La route du jeu » du site Odyssey : étape marquée `[accord jj/mm]` dans OBJECTIF_V1.md, 15/12). **Dans la version en cours (v0.1 aujourd'hui), Claude ENCHAÎNE les étapes tout seul (17/12, choix d'Issouf)** : dans l'ordre de la route du jeu, sans demander d'accord, mais en le disant à Issouf dans le chat AVANT de la commencer (une ligne : numéro, nom, qui la fait ; précisé le 17/12) ; une étape sans étiquette de version est dans la version en cours ; une étape en pause est sautée. **Accord demandé seulement pour une étape d'une version FUTURE** (v0.2 ou plus). Les maquettes à choisir et les vraies questions arrêtent toujours l'étape (en attendant, passer à la suivante de la même version). Une étape commencée se finit en entier. **En demandant un accord, toujours dire la VERSION de l'étape (17/12)** : « elle est en v0.2, la v0.1 n'est pas finie » ; un accord donné ainsi suffit, même pour une version future.
000. `docs/REPRISE.md` (« 📍 REPRISE », sortie de la feuille de route le 09/12 car l'utilisateur ne la lit pas) : la mettre à jour À CHAQUE ÉTAPE (fait/enregistré, en cours, ensuite, quoi tester), car Claude peut s'arrêter d'un coup (limite de tokens) et ne connaît pas le pourcentage restant. Les QUESTIONS sur la route du jeu vont dans la partie 2 de la feuille de route (TABLEAU_EQUIPE.md = rapports et tests seulement). Corriger l'orthographe des notes de l'utilisateur en les rangeant. Avant chaque version : l'agent testeur de Gemini joue et cherche les bugs.
2. `git log --oneline | head` et `git status`, pour savoir où on en est.

## Blocs communs : une correction ne casse rien ailleurs (demande du 08/12)
- Le jeu est fait de **blocs réutilisés partout** (comme les composants de React) : `personnage.gd` (héros, PNJ), `Decor.poser`, `Animal.placer`, `BarreVie`, `Emotes`, `Reglages`, les fenêtres d'interface... Un problème vu à plusieurs endroits se corrige **dans le bloc**, une seule fois, jamais par une rustine dans chaque carte.
- Avant de toucher un bloc : chercher (grep) tous ceux qui l'utilisent, et lancer **tous** les tests après (pas seulement le nouveau).
- Chaque bug corrigé garde son test (il doit échouer si on remet le bug) : c'est le filet qui prévient si une correction casse autre chose.
- Deux morceaux de code qui font la même chose : les réunir en un bloc commun plutôt que de corriger les deux.

## Skill Ponytail (« développeur senior paresseux », licence MIT, installé le 2026-12-08)
- `.claude/skills/ponytail/` (faire le plus petit changement complet : réutiliser avant d'écrire) et `.claude/skills/ponytail-review/` (relecture). Sans ses hooks ni son tableau de suivi.
- **Les règles du projet passent avant** : on garde un commentaire en français sur chaque ligne (Ponytail dit le contraire), les tests et les captures.

## Skill Godot (godot-dev, licence MIT, installé le 2026-12-07)
- Règles Godot 4.7 : `.claude/skills/godot/SKILL.md` (il renvoie vers une petite fiche selon la tâche : gdscript, 2d, ui, scene-files, testing...). Le lire avant de coder.
- Vérifier qu'une fonction ou propriété existe vraiment : `python .claude/skills/godot/scripts/gd.py --godot "C:/Users/Sanogo/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe" api Classe.membre`.
- Vérifier tout le projet (charge chaque script et chaque scène) : `python .claude/skills/godot/scripts/gd.py --godot "C:/Users/Sanogo/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe" check`.
- Repérer les restes (print de débogage, tests affaiblis, fichiers brouillons) : `... gd.py --godot "C:/Users/Sanogo/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe" hygiene`.

## Façon de travailler
- **Ne jamais oublier un ancien choix, même le plus vieux (17/12, demande d'Issouf)** : AVANT une maquette, une question, une consigne à Gemini ou du code sur un sujet déjà discuté : `python outils/anciens_choix.py <mots du sujet>` (site des choix, DECISIONS, archives, bible ; synonymes compris : ajouter ceux qui manquent à `SYNONYMES`). Recopier les choix trouvés dans la consigne de Gemini. Pour chaque page à choisir, remplir `outils/odyssey_donnees/rappels_choix.json` (`gardes` = respectés, montrés à Issouf sur la page ; `sans_rapport` = relus) : sinon `fabriquer_choix.py` refuse de fabriquer le site. Un nouveau choix qui en contredit un ancien : le dire à Issouf et demander lequel garder.
- Répondre en français, court et simple. Commenter chaque ligne de code, avec des noms en français.
- Faire les actions soi-même.
- **TOUTE question à Issouf = AskUserQuestion, avec des choix à cliquer (18/12, il se répète : une question écrite dans le texte, il ne la voit pas)** : jamais de question seulement dans un message, un résumé ou une liste « Ce qui t'attend ». Poser chaque question dès qu'elle se présente (sans attendre la fin), au plus 4 par appel ; s'il y en a d'autres, un 2e appel. Dans les résumés, écrire « questions posées ci-dessous » et poser les questions avec l'outil.
- Poser le maximum de questions (AskUserQuestion) avant toute décision importante.
- Utiliser des agents quand c'est plus rapide :
  - recherche sur le genre et les forums ;
  - vérification visuelle des captures ;
  - gros morceaux indépendants.
- S'inspirer des jeux du genre : faire une vraie recherche avant d'inventer une mécanique.
- **Code public d'abord (11/12)** : avant chaque GROSSE fonction nouvelle (compagnons, combat à plusieurs, inventaire, IA des PNJ...), chercher un code ou une extension Godot sous licence libre (MIT, CC0 ; pas de GPL) : vérifier qu'il marche avec Godot 4.7, puis l'adapter à nos blocs, avec commentaires en français et tests. Ne PAS remplacer ce qui marche déjà (dialogues, sauvegarde, tests). Noter la source et la licence dans les crédits.

## RÈGLES D'EFFICACITÉ (demandées le 2026-12-05)
- **Tout essai se fait D'ABORD dans un bac à sable** (F2 = village d'essai, d'où l'on marche vers chacun). Décision de l'utilisateur (2026-12-05, « Travail en autonomie ») : une fonction testée (tests + images regardées) au bac à sable va ensuite dans le jeu SANS attendre sa validation ; le dire dans le rapport.
- **Un bug visuel signalé** : d'abord regarder sa vidéo agrandie AVEC la grille des cases, écrire ce qu'on voit, et vérifier que c'est bien CE problème avant de coder (le pont a été « corrigé » 3 fois à côté).
- **Avancer sur plusieurs fonctions** : ne pas rester des heures sur un seul point. Des agents en parallèle sur des fonctions séparées, chacune dans son bac à sable.
- **Vérifier selon ce qui a changé (16/12, accord d'Issouf)** :
  - pendant le travail : seulement les tests de la partie modifiée (`outils\tests_court.bat test_xxx`) et ses images ;
  - fin d'étape, UNE partie touchée (combat, un menu, un bac à sable) : pas de `verifier.sh` ; ses tests et ses images, puis `enregistrer.sh` (la version stable lance TOUS les tests, une seule fois, et refuse au moindre échec ou `SCRIPT ERROR`) ;
  - fin d'étape, un BLOC COMMUN (`personnage.gd`, `apparence.gd`, `horaire.gd`, `Decor`, `zone.gd`, interface partagée...) ou une carte touchés : `sh outils/verifier.sh`, puis `captures_changees.py` ; n'ouvrir que les planches des vraies différences (pas l'eau, les lumières, les titres qui s'effacent).

## LISTE DE VÉRIFICATION AVANT DE DIRE « TESTE »
1. **Bac à sable d'abord** : chaque nouvelle fonction va dans un bac à sable de `jeu/essai/` (le sien, petit et séparé), relié au village d'essai (`village_essai.gd` : une sortie vers lui, et une sortie de retour à gauche du bac à sable), puis dans le jeu.
2. **Tests** : `outils/verifier.sh` lance les tests et les captures (seulement si un bloc commun ou une carte a changé : voir « Vérifier selon ce qui a changé »).
   - Il faut 0 échec et 0 `SCRIPT ERROR`.
   - Chaque bug ou nouvelle fonction a son test. On vérifie le test en remettant le bug exprès : le test doit échouer.
3. **Captures** : `captures/` contient toutes les cartes, portes, ponts, sorties et intérieurs, de jour et de nuit.
   - Regarder seulement celles qui touchent au changement.
   - Pour un mouvement (pont, porte...), filmer image par image : une photo fixe ne suffit pas.
   - **Comparer avec la maquette choisie, à la fin de CHAQUE étape qui se voit (16/12, demande d'Issouf)** : `python outils/comparer_maquette.py <page> <lettre> <photo du jeu>` les met côte à côte ; corriger les écarts avant de dire « teste », et dire ceux qui restent. (Le 16/12, l'onglet Héros avait la bonne disposition mais pas le style choisi : #52.)
4. **Tout ce qui est visible doit marcher** : portes, PNJ, objets, chaque sortie (aller ET retour), le rendu héros/décor (devant, derrière).
5. **Aucun objet dans un autre.** C'est vérifié par `test_valcreux` : objets superposés, ou caché derrière un toit.
6. Mettre à jour `FEUILLE_DE_ROUTE.md` et lancer `python outils/suivi_temps.py`.
7. `git commit` + `git push`. Dépôt privé : `Issoufsan/Odyssey`. Message terminé par la ligne Co-Authored-By.
   **Puis TOUJOURS `sh outils/mettre_a_jour_stable.sh`** : copie la version dans `../Odyssey_Stable` (celle que l'utilisateur joue avec `Jouer.bat`), seulement si les tests sont tous réussis. Résultat dans `outils/stable_journal.txt`. Oublié le 08/12 : la version stable avait une journée de retard. **Le script décide seul s'il y a une mise à jour (16/12, demande d'Issouf)** : seulement si quelque chose change pour celui qui joue (jeu, boutons et nouveautés, réponse à un rapport de testeur) ; sinon « ➖ rien de nouveau » : ni tests, ni numéro de plus (`--forcer` pour passer outre).
8. **Dire à l'utilisateur QUOI tester**, sous forme d'une liste courte et précise : où aller, quoi faire, ce qu'on doit voir.
