# Odyssey : consignes permanentes pour Claude

RPG 2D pixel art (Godot 4.7.2, GDScript). L'utilisateur est débutant et parle français.

## À LIRE AU DÉBUT DE CHAQUE SÉANCE
**➡️ Toujours : la commande `/demarrer` au début de chaque séance (et après un /clear), la commande `/fin-etape` à chaque fin d'étape** (`.claude/skills/demarrer/` et `.claude/skills/fin-etape/` : les listes complètes, point par point ; demandé le 09/12, car le projet grandit et des détails étaient oubliés). Les points ci-dessous restent la source des règles.
00. MODES : « MODE AUTO » = travailler seul en boucle sans questions ; « MODE DUO » = questions, choix, validation. Le dernier annoncé reste valable (voir la feuille de route).
000. `docs/REPRISE.md` (« 📍 REPRISE », sortie de la feuille de route le 09/12 car l'utilisateur ne la lit pas) : la mettre à jour À CHAQUE ÉTAPE (fait/enregistré, en cours, ensuite, quoi tester), car Claude peut s'arrêter d'un coup (limite de tokens) et ne connaît pas le pourcentage restant. Les QUESTIONS sur la route du jeu vont dans la partie 2 de la feuille de route (TABLEAU_EQUIPE.md = rapports et tests seulement). Corriger l'orthographe des notes de l'utilisateur en les rangeant. Avant chaque version : l'agent testeur de Gemini joue et cherche les bugs.
0. **Rapports de test : un fichier par personne** dans `rapports/` (`issouf.md`, `yanis.md`, `denis.md`, `nassim.md`, `abd.md`, `widdy.md` ; testeurs fusionnés depuis leurs branches `rapports-<prénom>`). **Validation (09/12)** : un bug ou une idée qui CHANGE le jeu va d'abord dans `A_VALIDER.md` (#N, ce qu'il dit, ce que je propose, ligne « Issouf : ») et n'est traité qu'après sa décision (✅/✏️) ; état ✋ au tableau. Traités tout de suite : plantages, erreurs des journaux, ce qui est cassé par rapport au prévu. Lire chacun (et ses **journaux d'erreurs du jeu**, joints tout seuls : `rapports_medias/<prénom>/journaux/` ; chaque erreur trouvée = un point numéroté au tableau, même non signalée ; « Par » = Claude, ou Gemini si c'est son agent testeur : ils sont classés comme superviseurs) et répondre sous chaque point (→) DANS son fichier, puis ranger les décisions dans `docs/DECISIONS.md`. `TABLEAU_EQUIPE.md` = **tableau commun en lecture seule pour les testeurs** (tenu par Issouf et Claude) : « QUI TESTE QUOI » (chaque bac à sable a UN testeur ; nouveau bac à sable → l'attribuer à quelqu'un ici), « À TESTER » par personne, et **« JOURNAL DES RAPPORTS »** : pour CHAQUE point reçu, ajouter une ligne en haut (signalé le, par, quoi en quelques mots, pris en compte par Claude/Gemini, le, état) et la mettre à jour quand l'état change. **Quand quelqu'un envoie un NOUVEAU rapport** : retirer ses anciens points validés (déjà lus) et les archiver dans `archives/rapports/<prénom>.md` (un fichier par personne, comme `rapports/`) ; à chaque testeur, dire en une ligne en haut de ses points que son rapport est pris en compte. **Ton envers les testeurs (09/12)** : dans tout ce qu'ils voient (tableau, rapports, guide, nouveautés, site Équipe, boutons), jamais « Issouf décide » ni « sera décidé par Issouf » : écrire « sera décidé », « la réponse arrive ici », « l'équipe ». **Tickets (09/12, façon GLPI)** : le journal a une colonne **Version** (celle du rapport : `git log` de la branche `rapports-<p>`, « Rapport de X (v0.1.0, mise a jour 47) ») ; parcours 🆕 → ✋ → ⬜ → 🔨 → **🔍 corrigé, à vérifier par celui qui l'a signalé** → ✅ fermé seulement quand il confirme ; 🔁 doublon. `VERSION.txt` est avancé tout seul par `mettre_a_jour_stable.sh` (ne pas le modifier à la main). **Abandonnés (09/12)** : rôles des testeurs et tickets GitHub ; on garde `TABLEAU_EQUIPE.html` en lecture seule, enrichi. **Zones (09/12)** : 3 au plus par testeur ; un nouveau testeur n'en a aucune avant son 1er rapport ; les autres sont libres. **Moins de rapports = moins de zones (09/12)** : calculé tout seul par `fabriquer_equipe.py` (7 j sans rapport = −1 zone, 21 j = en pause, zones au plus actif). Les demandes « Gérer ses tâches » d'Issouf (site Équipe, notes `cle` = `taches-<Prénom>`, champs `action`/`zone`) : `garder` → ajouter le prénom à la ligne « **Garder ses zones :** » de TABLEAU_EQUIPE.md, `regle` → l'en retirer, `retirer`/`donner` → déplacer la zone dans « QUI TESTE QUOI » ; puis `lu: true`. **Tâches détaillées des testeurs (09/12)** : le guide de chaque zone est dans `docs/zones_de_test.md` ; `python outils/fabriquer_equipe.py` le recopie EN HAUT de chaque `rapports/<prénom>.md` (bloc entre bornes, avec la partie « À TESTER » du tableau) et met ses anciens rapports (archives) EN BAS ; les cartes du tableau et du site Équipe ont un « Comment tester » dépliable. Nouveau testeur : suivre la **liste complète** de `outils/partage/PARTAGE.md` (10 points, dont la vérification). Aussi : `git status` / `git diff` au début, l'utilisateur modifie parfois des fichiers lui-même (ex. une remarque `#*` dans la bible).
1. `FEUILLE_DE_ROUTE.md` : NOTRE CANAL, **gardé court** (reprise, demandes, questions). Le lire en entier à chaque étape (+ `#*` ailleurs, via `git diff`).
   - **Ce qui est prévu** : `docs/OBJECTIF_V1.md`, « ⏭️ PROCHAINES ÉTAPES » (dans l'ordre) et « 💡 IDÉES ». Le tenir à jour à chaque étape ; toute demande pas faite tout de suite y va ; le RAPPELER à l'utilisateur quand il demande plusieurs choses à la fois.
   - répondre sous chaque demande (→), puis ranger : décisions → haut de `docs/DECISIONS.md` ; demandes finies → `archives/ARCHIVES.md`. Ne jamais laisser le fichier grossir.
   - en MODE DUO, poser les questions dans le chat (AskUserQuestion) ; sinon dans la partie 2.
   - **Ne lire qu'au besoin** : `docs/OBJECTIF_V1.md` (v1, versions, avancement, idées), `docs/DECISIONS.md`, `archives/ARCHIVES.md`, la bible (chercher avec grep la partie utile plutôt que tout lire).
2. `git log --oneline | head` et `git status`, pour savoir où on en est.
   Puis `sh outils/fusionner_rapports.sh` : fusionne les rapports des collaborateurs (branches `rapports-<nom>`, voir `outils/partage/PARTAGE.md`).
4. **Réponses du site des choix** : l'utilisateur choisit DIRECTEMENT sur le site (cadre « Ta réponse » de chaque page). À chaque étape : lire la collection `reponses` (outil `db_list`, slug `1db0fe13-4c75-48b6-91e9-091def8c3f32`) ; un document par page (`choix`, `remarque`, `date`, `lu`). Traiter celles où `lu` est faux : ranger la décision (DECISIONS.md + « Choix passés »), puis mettre `lu: true` (`db_write`). Ne plus demander ces choix dans le chat. **Documents `bug-<N>`** (page « Bugs et idées » du site, 09/12) : `choix` (✅ Oui / ❌ Non / ✏️ Oui mais / ⏸️ Plus tard, ou A/B/C), `gravite` (🔴🟠🟢), `remarque` → mettre à jour `TABLEAU_EQUIPE.md` (gravité, état), `A_VALIDER.md` (ligne « Issouf : »), répondre au testeur sous son point, puis `lu: true`. **Chaque nouveau point au tableau → refaire le site** (`python outils/fabriquer_choix.py` + republier `outils/choix_site/index.html`). **Site principal « Odyssey »** (ancien suivi, slug `799ac189-9139-4dc7-903a-2b4129eb99a0`) : lire aussi sa collection `notes` (commentaires et ajouts d'Issouf : `page`, `cle`, `titre`, `texte`, `date`, `lu`) ; ranger chacun (feuille de route, OBJECTIF_V1, bible, DECISIONS), répondre si besoin, puis `lu: true`. Pareil pour le **site « Équipe d'Odyssey »** (https://claude.ai/artifact/E5tYeLGVPT1y38VLJR1Vzs, slug `69f58b33-5b79-4eed-a015-a2037913ddec`, collection `notes` ; `cle` = `zones-<Prénom>`, `rapport-<Prénom>` ou `journal` avec `point` = #N) : fabriqué par `python outils/fabriquer_equipe.py` (avec TABLEAU_EQUIPE.html) → republier `outils/equipe_site/index.html` quand le tableau ou un rapport change.
3b. **Semaine = du lundi 18 h au lundi 18 h** (09/12) : la réserve de la semaine de Claude repart de zéro le lundi à 18 h (heure de Paris) ; Issouf reçoit alors le mail « Nouvelle semaine » (`.github/workflows/notifications.yml`). Rythme validé : lundi soir = décisions et 2-3 étapes ; mardi → jeudi = gros travaux (et Gemini) ; vendredi → dimanche = testeurs, corrections, publication ; une version par semaine, avant le lundi 18 h.
3. **`agy usage` TOUT DE SUITE** (Gemini fait partie du projet) : écrire dans la REPRISE son quota et, s'il est à 0 %, son **heure de remise à zéro** (heure locale = UTC+1).

## Collaboration avec Gemini (pour garder les tokens de Claude)
Claude dirige, Gemini exécute certaines tâches, Claude vérifie. Détails : `docs/workflow_claude_gemini.md`.
- Commande : `sh outils/gemini.sh "tâche" [niveau] [mode]`. Niveaux : `rapide` (lire, petite correction), `precis` (bug, tests), `gros` (nouvelle fonction, remaniement), `orchestre` (longue tâche multi-fichiers). Mode `plan` = lecture seule, `accept-edits` = modifie.
- `GEMINI.md` = son system prompt (chargé tout seul) : la tâche ne contient que **BUT / FICHIERS / INTERDIT / FINI QUAND**, en phrases courtes.
- Sécurité du script : bac à sable d'Antigravity (écrit seulement dans le projet), Godot autorisé, `git commit/push/reset/checkout` interdits.
- À déléguer : tâches de code isolées, corrections ciblées, tests, analyses, travail répétitif. À garder : architecture, histoire, décisions, revue.
- Chaque demande précise : résultat attendu, fichiers autorisés / interdits, critères de fin, tests à lancer.
- Jamais Claude et Gemini sur les mêmes fichiers en même temps. Après : relire le `git diff` et lancer les tests avant de garder.
- **Agents** (règles = system prompt dans leur fichier ; on ne leur envoie QUE la tâche). Répartition décidée le 2026-12-07 : **Claude = code important + structure** (l'utilisateur ne relit pas le code) ; **Gemini = histoire, dialogues, tests, captures, ressources** (l'utilisateur peut les relire et corriger).
  - Claude (`.claude/agents/`) : `odyssey-dev` (code, architecture). Claude principal : coordonne et relit.
  - Gemini (`.agents/agents/`, lancés par Gemini comme sous-agents) : `odyssey-ecrivain`, `odyssey-testeur`, `odyssey-visuel`, `odyssey-ressources`, `odyssey-aide-code` (code répétitif relu par Claude). Ex. : « utilise ton sous-agent odyssey-ecrivain pour… ».
- **Suivi en direct** pour l'utilisateur : chaque action de Gemini va dans `outils/gemini_journal.txt` (fenêtre « Suivi Gemini » ouverte automatiquement). Lancer les longues tâches en arrière-plan.
- **L'utilisateur peut répondre lui-même à Gemini** (histoire, noms, dialogues ; jamais le code) : `outils/repondre_gemini.bat` rouvre la dernière conversation. Quand il dit « j'ai répondu à Gemini » : relire le `git diff`, ranger les décisions (`docs/DECISIONS.md`, document maître).
- **Quota Gemini limité** : le script refuse de lancer sous 5 % ; codes de sortie 2 = quota épuisé, 3 = Gemini bloqué (20 min sans signe). Dans ces cas : le dire à l'utilisateur, puis faire la tâche moi-même ou attendre.
- **Répartir selon le quota de Gemini** : `agy usage` donne à tout moment ce qui lui reste (semaine + 5 h, avec l'heure de remise à zéro ; aussi écrit dans le journal avant/après chaque tâche). Quota haut = lui donner les tâches lourdes (tests complets, captures, gros textes) ; quota bas = petites tâches, ou Claude les fait.
- **Ma réserve (Claude)** : je ne la vois pas, l'utilisateur si (`/usage`). But : s'ORGANISER, pas économiser à tout prix. En MODE DUO, lui demander le chiffre avant et après un gros usage d'agents, et répartir le travail entre Claude et Gemini en conséquence.
- **Priorité : ma réserve ne doit JAMAIS finir avant celle de Gemini.** Vérifier `agy usage` souvent (avant/après chaque longue tâche d'agent). Tant que Gemini a de la réserve, lui confier tout ce qui peut l'être (textes, tests, captures, ressources, code répétitif) ; Claude garde le code important, la structure et la relecture.
- **MODE AUTO : Gemini D'ABORD** (décidé le 2026-12-08) : Claude ne voit pas sa réserve et l'utilisateur n'est pas là pour la donner, donc on **épuise d'abord le quota de Gemini** : il fait tout ce qu'il peut (code compris, relu par Claude) ; Claude ne travaille seul qu'ensuite. D'où `agy usage` dès le démarrage. **Gemini indisponible = Claude travaille lui-même, sans jamais s'arrêter ni attendre** ; il relance Gemini quand son quota revient.
- **MODE AUTO et quota** : Gemini ne travaille JAMAIS sans Claude (pas de relais). Quota épuisé pendant le travail : continuer seul sur d'autres fichiers, ne pas toucher ceux de Gemini, relancer sa conversation (`agy --conversation <id>`, id dans `outils/gemini_derniere_conversation.txt`) quand le quota revient (`agy usage`).
- Si `agy` est en erreur : le dire à l'utilisateur, ne jamais prétendre avoir délégué. Quota : `agy usage`.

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
- **Choisir sur maquettes AVANT de coder** (règle du 2026-12-08) : tout ce qui se voit (menus, écrans, villages, maisons, objets, PNJ) passe d'abord par le site « Choix d'Odyssey » (https://claude.ai/artifact/4feq7MSCFqXJjTCBcxVCqP, slug `1db0fe13-4c75-48b6-91e9-091def8c3f32`, fabriqué par `python outils/fabriquer_choix.py` puis republié depuis `outils/choix_site/`) : une page par sujet, plusieurs propositions (A, B, C) qu'on peut mélanger, vraies images du jeu si possible (sprites LPC, captures) ; un choix fait reste sur la page « Choix passés », marqué « ✅ Choisi le … » avec la remarque de l'utilisateur. En MODE AUTO : n'y montrer que ce qui est déjà réalisé.
- **Tableau de l'équipe** (testeurs, lecture seule : qui teste quoi, à tester, journal des rapports) : `TABLEAU_EQUIPE.md` (source, à nous seuls) → `python outils/fabriquer_equipe.py` écrit `TABLEAU_EQUIPE.html` à la racine (les testeurs l'ouvrent d'un double-clic ; `mettre_a_jour_stable.sh` le refait tout seul). Pour Issouf seulement : le site « Équipe d'Odyssey » (onglets testeurs et zones, journal, rapports par personne, commentaires ; voir plus haut). **Les testeurs sont prévenus tout seuls** à la version suivante (écran « Nouvelle version ») si LEUR rapport ou le tableau a changé : donc toujours `mettre_a_jour_stable.sh` après avoir répondu. Numéros (#N) et gravité donnés par Claude ; rotation des zones à chaque nouvelle version.
- **Site principal « Odyssey »** (ex-site de suivi, renommé le 09/12 : onglets État du jeu (versions cliquables), Feuille de route et Histoire et PNJ, où Issouf ajoute et commente ; liens vers Choix, Bugs et idées, Équipe) : https://claude.ai/artifact/G1weQPMvvGGK3a1zAsMKgb (slug `799ac189-9139-4dc7-903a-2b4129eb99a0`). Le refaire à chaque étape enregistrée : `python outils/fabriquer_suivi.py`, puis republier `outils/suivi_site/` (index.html + images/). Les pages de la planche des choix : Accueil, Combat, Menus, Villages, Objets, Personnages, Choix passés.
- Répondre en français, court et simple. Commenter chaque ligne de code, avec des noms en français.
- Faire les actions soi-même.
- Poser le maximum de questions (AskUserQuestion) avant toute décision importante.
- Utiliser des agents quand c'est plus rapide :
  - recherche sur le genre et les forums ;
  - vérification visuelle des captures ;
  - gros morceaux indépendants.
- S'inspirer des jeux du genre : faire une vraie recherche avant d'inventer une mécanique.

## RÈGLES D'EFFICACITÉ (demandées le 2026-12-05)
- **Tout essai se fait D'ABORD dans un bac à sable** (F2 = village d'essai, d'où l'on marche vers chacun). Décision de l'utilisateur (2026-12-05, « Travail en autonomie ») : une fonction testée (tests + images regardées) au bac à sable va ensuite dans le jeu SANS attendre sa validation ; le dire dans le rapport.
- **Un bug visuel signalé** : d'abord regarder sa vidéo agrandie AVEC la grille des cases, écrire ce qu'on voit, et vérifier que c'est bien CE problème avant de coder (le pont a été « corrigé » 3 fois à côté).
- **Avancer sur plusieurs fonctions** : ne pas rester des heures sur un seul point. Des agents en parallèle sur des fonctions séparées, chacune dans son bac à sable.
- Captures et tests complets : seulement à la fin d'une étape, pas après chaque petite retouche.

## LISTE DE VÉRIFICATION AVANT DE DIRE « TESTE »
1. **Bac à sable d'abord** : chaque nouvelle fonction va dans un bac à sable de `jeu/essai/` (le sien, petit et séparé), relié au village d'essai (`village_essai.gd` : une sortie vers lui, et une sortie de retour à gauche du bac à sable), puis dans le jeu.
2. **Tests** : `outils/verifier.sh` lance les tests et les captures.
   - Il faut 0 échec et 0 `SCRIPT ERROR`.
   - Chaque bug ou nouvelle fonction a son test. On vérifie le test en remettant le bug exprès : le test doit échouer.
3. **Captures** : `captures/` contient toutes les cartes, portes, ponts, sorties et intérieurs, de jour et de nuit.
   - Un agent relit toutes les images. Moi, je regarde au moins celles qui touchent au changement.
   - Pour un mouvement (pont, porte...), filmer image par image : une photo fixe ne suffit pas.
4. **Tout ce qui est visible doit marcher** : portes, PNJ, objets, chaque sortie (aller ET retour), le rendu héros/décor (devant, derrière).
5. **Aucun objet dans un autre.** C'est vérifié par `test_valcreux` : objets superposés, ou caché derrière un toit.
6. Mettre à jour `FEUILLE_DE_ROUTE.md` et lancer `python outils/suivi_temps.py`.
7. `git commit` + `git push`. Dépôt privé : `Issoufsan/Odyssey`. Message terminé par la ligne Co-Authored-By.
   **Avant, si les testeurs verront du nouveau : réécrire `outils/partage/NOUVEAUTES.txt`** (court, simple : ce qui change pour eux ; il s'affiche une fois au lancement de leur `Jouer`).
   **Puis TOUJOURS `sh outils/mettre_a_jour_stable.sh`** : copie la version dans `../Odyssey_Stable` (celle que l'utilisateur joue avec `Jouer.bat`), seulement si les tests sont tous réussis. Résultat dans `outils/stable_journal.txt`. Oublié le 08/12 : la version stable avait une journée de retard.
8. **Dire à l'utilisateur QUOI tester**, sous forme d'une liste courte et précise : où aller, quoi faire, ce qu'on doit voir.

## Touches de test (seulement pendant le développement, dans `jeu/jeu.gd`)
| Touche | Effet |
|---|---|
| **F1** | Le vrai jeu (Valcreux) |
| **F2** | Le **village d'essai** (allégé le 08/12) : sorties vers le bac à sable principal (est), combat (sud-ouest), boutique (sud-est), pousser/porter (ouest), faim (nord), compagnons (est-nord-est) ; **Atelier du créateur** et juke-box. Les essais finis (horaires, scènes, émotes, météo, sauvegarde, dialogues) : touches F5-F10 ou `aller bac`. Taille du texte : Échap > Réglages |
| **F3 à F10** | Un bac à sable directement : F3 principal, F4 combat, F5 dialogues, F6 météo, F7 boutique, F8 sauvegarde, F9 horaires, F10 scènes |
| **F12** | Avance l'heure de 2 h |
| **F11** | Force la météo suivante : hasard → clair → nuageux → pluie → brouillard → orage → hasard (le nom s'affiche au-dessus du héros). Bac à sable « Météo et saisons » : F6 (touches 1 à 5 et 0) |
| **²** | Ouvre ou ferme le **terminal de développeur** (en bas de l'écran, met le jeu en pause ; `aide`, `meteo`, `heure`, `aller`, `soin`, `pieces`, `objet`, `drapeau`, `affinite`, `endurance`, `xp`, `sprint`, `force`, `invincible`, `dieu` (les trois d'un coup), `efface`) |

## Dialogues à choix et affinités
- Les textes : `jeu/dialogues/<lieu>.gd` (format expliqué en tête de `jeu/dialogues/valcreux.gd`). Le moteur : `jeu/systemes/dialogues.gd`. Nouveau fichier de lieu : l'ajouter à `Dialogues.FICHIERS`.
- Un personnage dit la **1re conversation** de sa liste dont les conditions (`"si"`) sont vraies (moment, météo, drapeau, quête, affinité, lieu) ; sinon ses répliques habituelles. Les répliques de **quête** passent toujours avant.
- Le héros parle **seulement par des choix** (2-3 réponses, 1re personne, 40 lettres max). Conséquences : `affinite`, `drapeau`, `quete_...`, `objet`, `pieces` ; l'affinité ne compte qu'à la 1re fois (choix déjà vu = plus pâle).
- Affinité 0-10 (`amitie.gd`), jamais de chiffre à l'écran : paliers Inconnu, Brouillé, Distant, Connaissance, Ami, Proche, Lié (journal, onglet « Liens ») ; ♥ / 💢 sur le PNJ quand elle change. Sauvegarde : `Amitie.vers_donnees()` (contient aussi les drapeaux et choix vus).

## Outils
- Godot : `C:\Users\Sanogo\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe`
- Tests : `godot --headless --path . res://tests/lanceur.tscn`. Les résultats vont dans `tests/resultats.txt`.
- Captures : `godot --path . res://outils/captures/captures.tscn` (ou `outils/lancer_captures.bat`).
- `project.godot` : le modifier avec des remplacements Python. Ensuite, dire à l'utilisateur de faire « Projet > Recharger ».

## Règles techniques retenues (bugs déjà vus)
- **Planches LPC** : calculer hframes d'après la largeur de chaque texture. Le héros a 13 colonnes, les PNJ en ont 9.
- **Pont** : la découpe arrière/avant suit le haut de la rambarde de devant pixel par pixel (voir `Pont.haut_rambarde_avant`). Le chemin arrive tout droit sur la rangée du tablier.
- **`Decor.poser`** refuse un objet sur un autre. `sur_un_autre=true` seulement pour un objet posé exprès sur un meuble.
- **Boutons des testeurs (.bat)** : jamais de parenthèse dans un message `echo` à l'intérieur d'un bloc `( ... )` (elle ferme le bloc : Installer.bat se fermait tout seul, 09/12). `python outils/verifier_boutons.py` le vérifie (et `bash -n` pour les .sh) ; `mettre_a_jour_stable.sh` refuse la version en cas d'erreur.
- **Intérieurs** : `bords_en_cases()` = la pièce seule, la caméra la centre et le fond est noir.
