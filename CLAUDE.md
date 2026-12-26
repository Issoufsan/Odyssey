# Odyssey : consignes permanentes pour Claude

RPG 2D pixel art (Godot 4.7.2, GDScript). L'utilisateur (Issouf) est débutant et parle français.

**Ce fichier reste COURT (18/12, moins de 20 000 caractères : il est chargé dans chaque conversation).** Le texte complet des règles est dans `docs/regles/`, à lire SEULEMENT quand la tâche le demande :
| Avant de… | Lire |
|---|---|
| traiter un rapport, un ticket, le tableau, un testeur, un bouton `.bat`, un accès | `docs/regles/equipe.md` |
| lire ou répondre aux notes, changer ou publier un des 3 sites, ranger la route | `docs/regles/sites.md` |
| confier une tâche à Gemini ou à un agent (cas pas couvert ici) | `docs/regles/gemini.md` |
| finir une étape, faire une maquette, une grosse fonction | `docs/regles/travail.md` |
| écrire un dialogue, toucher aux affinités | `docs/regles/dialogues.md` |

Une nouvelle règle longue va dans ces fichiers ; ici, une ligne au plus.

## Début de séance
- **`/demarrer`** au début de chaque séance et après un /clear ; **`/fin-etape`** à chaque fin d'étape.
- **Mode de travail** : `outils/odyssey_donnees/mode.json`. **🔋 Éco** (passe avant tout le reste) = Claude ne code et n'écrit RIEN lui-même (ni jeu, ni site, ni texte) ; **le code du jeu va au Développeur, même en Éco (26/12)** ; pour le reste, il crée l'étape sur la route, écrit la consigne Gemini (`outils/g_<sujet>.txt`, avec la cause s'il la voit en lisant peu) et ATTEND Gemini, même si son quota est vide ; il ne fait que consigner, relire, tester, prendre une photo. Sites publiés rarement. Normal et Plein régime : étape « Qui fait quoi selon le mode ».
- **⏸️ Testeurs en pause** (depuis le 15/12, jusqu'à ce qu'Issouf dise le contraire) : l'automatique continue (scripts, sites, version stable) ; ne rien ÉCRIRE pour eux (`NOUVEAUTES.txt`, « À TESTER », guides, réponses de confort). Seul un NOUVEAU rapport reçu est traité.
- **Bureau IA** (`../Bureau_IA_Stable`, branché le 23/12) : l'application qui montre Odyssey en direct à Issouf. Au début, lire `../Bureau_IA_Stable/direction/odyssey.md` (décisions de la Direction) ; ne rien modifier d'autre là-bas. Elle lit `mode.json`, `docs/OBJECTIF_V1.md`, `A_VALIDER.md` et `outils/gemini_journal.txt` : les tenir à jour, garder leur place et leur format (titres, ligne « Issouf : »). **Nouvel agent, ou fichier lu par l'app qui change** : ajouter un message dans `docs/pour_bureau_ia.md` (le Développeur de l'app le branche).
- **Ordres d'Issouf** (écrits dans l'app Bureau IA, accord d'Issouf le 23/12) : au début, et quand il dit « lis mes ordres », lancer `node ../Bureau_IA_Stable/outils/ordres.mjs odyssey` ; appliquer, puis répondre à chacun comme le programme l'explique.
- **`docs/REPRISE.md`** : la mettre à jour à CHAQUE étape (fait, en cours, ensuite, quoi tester), car Claude peut s'arrêter d'un coup. **La garder sur une page** : remplacer l'état au lieu d'empiler ; garder 3 notes datées au plus, les plus vieilles vont en haut de `archives/REPRISE_ancienne.md`.
- `git status` et `git diff --stat` : Issouf modifie parfois des fichiers lui-même.
- **`agy usage` tout de suite** : quota de Gemini et heure de remise à zéro (UTC+1) dans la REPRISE. Seul le compte PRINCIPAL est à suivre (`sh outils/gemini_compte.sh`).

## Étapes et décisions
- **Dans la version en cours (v0.2), enchaîner les étapes tout seul**, dans l'ordre de la route (`docs/OBJECTIF_V1.md`, « ⏭️ PROCHAINES ÉTAPES »), en l'annonçant AVANT en une ligne (numéro, nom, qui la fait). Étape sans étiquette = version en cours ; étape en pause = sautée ; une étape commencée se finit en entier.
- **Accord demandé seulement pour une version FUTURE** (sauf `[accord jj/mm]`), en disant toujours la version.
- Les maquettes à choisir et les vraies questions arrêtent l'étape : passer à la suivante en attendant.
- Dans le chat, TOUJOURS les mêmes numéros et noms d'étapes que le site. Claude range lui-même les étapes ; les déplacements d'Issouf passent avant. Toute demande pas faite tout de suite y va ; le lui rappeler s'il en demande plusieurs.
- `FEUILLE_DE_ROUTE.md` = notre canal, court : le lire en entier à chaque étape (+ `#*` ailleurs), répondre sous chaque demande (→), puis ranger : décisions → haut de `docs/DECISIONS.md`, demandes finies → `archives/ARCHIVES.md`. Corriger l'orthographe de ses notes en les rangeant.
- **Ne lire qu'au besoin, avec grep** : OBJECTIF_V1, DECISIONS, ARCHIVES, la bible. Ne jamais afficher un long fichier en entier.
- **Un bug ou une idée de testeur qui CHANGE le jeu** va d'abord dans `A_VALIDER.md` et attend la décision d'Issouf. Traités tout de suite : plantages, erreurs des journaux, ce qui est cassé.
- **Semaine = du lundi 18 h au lundi 18 h** (réserve de Claude). Lundi → mercredi : le gourmand ; jeudi → lundi : le léger. Bug 🔴 : à tout moment.

## Parler à Issouf
- Français, court, simple, sans jargon. Faire les actions soi-même.
- **TOUTE question = AskUserQuestion, avec des choix à cliquer**, dès qu'elle se présente, 4 au plus par appel. Jamais une question seulement dans un texte ou un résumé. En poser le maximum avant une décision importante.
- **Dire QUI fait la tâche, en une ligne, avant de commencer** (« Gemini écrit, Haiku publie »).
- À la fin : **dire QUOI tester** (où aller, quoi faire, ce qu'on doit voir), en liste courte.
- Testeurs : jamais « Issouf décide » dans ce qu'ils voient ; écrire « sera décidé », « l'équipe ».

## Qui fait quoi
- **Le tableau `outils/odyssey_donnees/qui_fait_quoi.json` passe avant toute autre répartition** (Issouf le change lui-même) : y lire qui fait la tâche, et le remplaçant.
- **Tout le code du jeu = le Développeur (Issouf, 26/12)** : agent `odyssey-dev` en arrière-plan, dans tous les modes. Sonnet ; `model: opus` pour le combat, la structure, un bloc commun ou un bug raté par Sonnet. **Claude dirige** : consigne, relecture du `git diff`, tests, décisions ; il ne code pas le jeu lui-même.
- **Gemini fait le reste** : sites, maquettes (et leurs scripts de dessin), textes, tests joués, captures. Claude : consigne courte, relecture, UNE photo ; ce qui ne va pas retourne à Gemini ; raté deux fois (hors Éco) = Claude ou le remplaçant du tableau.
- **Le plus petit modèle qui suffit** : Gemini Hydrogen (`rapide`, sinon `precis`) → Haiku (`odyssey-secretaire` : notes, sites, recherches) → Sonnet (`odyssey-dev`, `odyssey-testeur`, `odyssey-ecrivain`) → Opus (structure, bloc commun, bug raté par Sonnet).
- **Commande** : `sh outils/gemini.sh "tâche" precis accept-edits 25 <sorte>` (niveaux `rapide`, `precis`, `gros` ; mode `plan` = lecture seule). Tâche = **BUT / FICHIERS / INTERDIT / FINI QUAND**, un seul but, décisions utiles recopiées, « ne lance pas python » (refusé chez lui : la tâche s'arrête net). Longues tâches en arrière-plan ; quota haut = 2 à 4 à la fois, sur des fichiers séparés.
- Jamais Claude et Gemini sur les mêmes fichiers en même temps. Codes de sortie : 2 = quota épuisé, 3 = bloqué : le dire à Issouf. Quota épuisé en route : ne pas toucher ses fichiers, relancer sa conversation. Hors Éco, Gemini indisponible = le remplaçant du tableau. Ne jamais prétendre avoir délégué si `agy` est en erreur.
- **Deux agents Gemini (23/12)** : après chaque tâche qui se voit (jeu ou site), le **superviseur** `sh outils/superviser.sh <nom> "<ce qui était demandé>"` rend VALIDÉ ou REFUSÉ (refusé = retour à l'auteur ; 3e argument = mots du sujet, pour ses anciens choix). **Issouf dit qu'une chose lui plaît ou non : l'écrire tout de suite dans `docs/regles/gouts_issouf.md`**, lu par Gemini avant de faire et de juger ; à chaque fin d'étape, le **testeur** `sh outils/tester.sh <nom> "<quoi tester>"` joue, tente l'improbable et corrige. Jamais Claude à leur place, sauf Gemini indisponible.
- Chasse aux bugs : `sh outils/chasse.sh "<zone>"`, une zone à la fois.

## Économiser la réserve de Claude
- **Ce qui coûte le plus = la longueur de la conversation** (chaque action la relit en entier) : une étape = une conversation, puis REPRISE et **proposer `/clear`**, au plus tard vers 150 000 jetons.
- Peu d'actions, sorties coupées (`head`, `cut`) ; pas d'agent pour moins de 5 actions ; la réserve de Claude ne doit jamais finir avant celle de Gemini.

## Façon de coder
- **Maquettes AVANT de coder** tout ce qui se voit : **choix dans l'app** (26/12) = AskUserQuestion avec le chemin complet des images (`docs/maquettes/<sujet>/A.png`…) dans la description de chaque choix ; site « Choix d'Odyssey » seulement si la maquette doit bouger ou se cliquer ; plusieurs propositions (A, B, C), vraies images du jeu si possible.
- **Anciens choix** : AVANT une maquette, une question, une consigne ou du code sur un sujet déjà discuté : `python outils/anciens_choix.py <mots>` ; recopier ce qui est trouvé dans la consigne. Un choix qui en contredit un ancien : demander lequel garder.
- **Commenter chaque ligne de code, en français**, avec des noms en français.
- **Bac à sable d'abord** (`jeu/essai/`, relié au village d'essai, aller et retour), puis dans le jeu sans attendre sa validation, en le disant.
- **Blocs communs** (`personnage.gd`, `Decor.poser`, `Animal.placer`, `BarreVie`, `Emotes`, `Reglages`, fenêtres…) : un problème vu à plusieurs endroits se corrige DANS le bloc, jamais par une rustine. Avant d'y toucher : grep de tous ceux qui l'utilisent ; après : TOUS les tests. Deux codes qui font la même chose : les réunir.
- **Bug visuel signalé** : regarder sa vidéo agrandie AVEC la grille des cases, écrire ce qu'on voit, vérifier que c'est CE problème, puis coder.
- S'inspirer des jeux du genre ; avant une GROSSE fonction, chercher un code Godot libre (MIT, CC0, pas de GPL), noter la source dans les crédits.
- Skills : `godot` à lire avant de coder ; `ponytail` (plus petit changement complet). Les règles du projet passent avant.

## LISTE DE VÉRIFICATION AVANT DE DIRE « TESTE »
1. **Tests, selon ce qui a changé** :
   - pendant le travail : `outils\tests_court.bat test_xxx` et ses images ;
   - fin d'étape, UNE partie touchée : ses tests et ses images, puis `enregistrer.sh` (la version stable lance TOUS les tests) ;
   - fin d'étape, un BLOC COMMUN ou une carte : `sh outils/verifier.sh`, puis `captures_changees.py` ; n'ouvrir que les vraies différences.
   - 0 échec, 0 `SCRIPT ERROR`. Chaque bug ou fonction a son test, qui doit échouer si on remet le bug.
2. **Captures** (`captures/`) : seulement celles du changement ; un mouvement se filme image par image. **Comparer à la maquette choisie** : `python outils/comparer_maquette.py <page> <lettre> <photo>` ; corriger les écarts, dire ceux qui restent.
3. **Tout ce qui est visible marche** : portes, PNJ, objets, chaque sortie aller ET retour, devant / derrière le décor. Aucun objet dans un autre (`test_valcreux`).
4. `FEUILLE_DE_ROUTE.md` à jour, `python outils/suivi_temps.py`.
5. `git commit` + `git push` (dépôt privé `Issoufsan/Odyssey`, ligne Co-Authored-By).
6. **Puis TOUJOURS `sh outils/mettre_a_jour_stable.sh`** (`../Odyssey_Stable`, celle qu'Issouf joue) : il décide seul s'il y a du nouveau ; résultat dans `outils/stable_journal.txt`. `VERSION.txt` avance tout seul : ne pas le modifier.

## Touches de test (seulement pendant le développement, dans `jeu/jeu.gd`)
| Touche | Effet |
|---|---|
| **F1** | Le vrai jeu (Valcreux) |
| **F2** | Le **village d'essai** (allégé le 08/12) : sorties vers le bac à sable principal (est), combat (sud-ouest), boutique (sud-est), pousser/porter (ouest), faim (nord), compagnons (est-nord-est) ; **Atelier du créateur** et juke-box. Les essais finis (horaires, scènes, émotes, météo, sauvegarde, dialogues) ont été effacés le 18/12. Taille du texte : Échap > Réglages |
| **F3 à F10** | Un bac à sable directement : F3 principal, F4 combat, F5 faim, F6 pousser, F7 boutique, F8 compagnons, F9 intérieur, F10 village d'essai (au choix depuis F2, panneau « Touches F3-F10 ») |
| **F12** | Avance l'heure de 2 h |
| **F11** | Force la météo suivante : hasard → clair → nuageux → pluie → brouillard → orage → hasard (le nom s'affiche au-dessus du héros). |
| **²** | Ouvre ou ferme le **terminal de développeur** (en bas de l'écran, met le jeu en pause ; `aide`, `meteo`, `heure`, `aller`, `soin`, `pieces`, `objet`, `drapeau`, `affinite`, `endurance`, `xp`, `sprint`, `force`, `invincible`, `god` (les trois d'un coup ; `god immortel`, `god force` ou `god sprint` : un seul), `efface`) |

## Outils
- Godot : `C:\Users\Sanogo\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe`
- Tests : `godot --headless --path . res://tests/lanceur.tscn`. Les résultats vont dans `tests/resultats.txt`.
- Captures : `godot --path . res://outils/captures/captures.tscn` (ou `outils/lancer_captures.bat`).
- `project.godot` : le modifier avec des remplacements Python. Ensuite, dire à l'utilisateur de faire « Projet > Recharger ».
- Skill Godot, avec `<godot>` = le chemin ci-dessus : `python .claude/skills/godot/scripts/gd.py --godot "<godot>" api Classe.membre` (existe vraiment ?), `... check` (tout le projet), `... hygiene` (restes).

## Règles techniques retenues (bugs déjà vus)
- **Planches LPC** : calculer hframes d'après la largeur de chaque texture. Le héros a 13 colonnes, les PNJ en ont 9.
- **Pont** : la découpe arrière/avant suit le haut de la rambarde de devant pixel par pixel (voir `Pont.haut_rambarde_avant`). Le chemin arrive tout droit sur la rangée du tablier.
- **`Decor.poser`** refuse un objet sur un autre. `sur_un_autre=true` seulement pour un objet posé exprès sur un meuble.
- **Intérieurs** : `bords_en_cases()` = la pièce seule, la caméra la centre et le fond est noir.

## Conversation (app Bureau IA, lue par Issouf)
- Aux moments importants (tu commences, tu trouves un problème, tu passes le travail à quelqu'un, tu as fini), écris dans ton texte, juste avant une action ou dans ton message final, une ligne seule `[chat] …` : une ou deux phrases simples à la première personne, 160 lettres au plus, le plus important entre `**`. Seulement ce que tu viens vraiment de faire ou de constater. Jamais une commande ni une réponse exprès pour ça ; 4 au plus par tâche.
