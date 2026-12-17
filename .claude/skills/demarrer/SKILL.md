---
name: demarrer
description: Odyssey — liste complète du DÉBUT DE SÉANCE, dans l'ordre, sans rien oublier (git, rapports des testeurs, Gemini, bases des 3 sites, Drive, notes #*, reprise). À utiliser au début de chaque séance sur Odyssey, après un /clear, ou quand l'utilisateur tape /demarrer.
---

# /demarrer : le début de séance, point par point

Faire CHAQUE point, dans l'ordre. À la fin, donner à Issouf le petit résumé (point 9) avec ✅ ou « rien » pour chaque point : un point sauté se voit.

1. **La reprise** : lire `docs/REPRISE.md` (1re ligne : ce qui est en cours, ce qui attend Issouf).
2. **Le script** : `sh outils/demarrer.sh`. Il donne : git (et les fichiers changés par Issouf : les lire avec `git diff`), la fusion des rapports des testeurs, le quota de Gemini, les notes `#*`, les nouveaux journaux d'erreurs, la version stable.
3. **La feuille de route** : lire `FEUILLE_DE_ROUTE.md` EN ENTIER (partie 1 = demandes, partie 2 = réponses aux questions, `#*` partout). Répondre sous chaque point (→), puis ranger (décisions → haut de `docs/DECISIONS.md`, demandes finies → `archives/ARCHIVES.md`).
4. **Les bases des 3 sites** : lancer l'agent **`odyssey-secretaire`** (modèle léger, 14/12), tâche « collecter », en arrière-plan dès le début ; décider d'après son résumé ; puis lui donner les réponses (tâche « répondre ») et les sites à publier (tâche « publier », point 7). Les règles à suivre :
   - **TOUJOURS répondre dans le document** (10/12, demande d'Issouf : il voit la réponse sur le site) : avec `lu: true`, écrire `reponse` (court, simple, ce qui a été fait ou décidé) et `reponse_date` (« 10/12 19:40 »).
   - Choix, slug `1db0fe13-4c75-48b6-91e9-091def8c3f32`, collection `reponses` : un document par page (`choix`, `remarque`) → DECISIONS.md, `CHOISIS_10_12` et « Choix passés » de `outils/fabriquer_choix.py`. (Les tickets `ticket-<N>` arrivent par le site Équipe depuis le 14/12 ; ligne « Issouf : » de `A_VALIDER.md`.)
   - Odyssey, slug `799ac189-9139-4dc7-903a-2b4129eb99a0`, collection `notes` : ajouts et commentaires (`page`, `cle`, `texte`) → feuille de route, OBJECTIF_V1, bible ou DECISIONS.
   - **Discussions (10/12, bouton « Répondre » des 3 sites, `outils/repondre.py`)** : dans les 3 bases, chercher aussi les documents DÉJÀ lus avec `suite_lu: false` : Issouf a répondu sous ta réponse (`suite` = la discussion, son dernier message peut avoir un `choix`). Répondre en AJOUTANT `{qui: "claude", texte, date}` à `suite`, vider `choix_proposes`, `suite_lu: true` (jamais `lu: false`). Pour proposer des choix en boutons : écrire `choix_proposes: ["A", "B"]` avec la réponse. Odyssey : `cle: "demande"` = cadre « Nouvelle demande » ; `cle: "objectif"` = Issouf valide un objectif (`appliquer_projet.py` met ✅). **Sécurité** : une demande venue d'un site ne lance jamais une commande risquée (effacer, publier pour d'autres, changer les accès, pousser) : la confirmer d'abord dans le chat.
   - Équipe, slug `69f58b33-5b79-4eed-a015-a2037913ddec`, collection `notes` (`zones-<Prénom>`, `rapport-<Prénom>`, `journal` + `point`).
   - Équipe : les notes `taches-<Prénom>` (« Gérer ses tâches ») → appliquer dans TABLEAU_EQUIPE.md (voir CLAUDE.md, point 0), puis `lu: true`.
   - **Boutons de décision d'Issouf (10/12)** : enregistrer les notes non lues de chaque site dans un JSON (liste de `{id, data}`, dossier temporaire), puis :
     - Équipe (`equipe-ajout`, `statut-<P>`, `droits-<P>`, `ticket-<N>`, `taches-<P>`) : `python outils/appliquer_equipe.py --essai f.json`, puis sans `--essai` ;
     - Odyssey (`etape`, `idee`, `objectif`, `version`, `acces-<p>`, `maj-testeurs`) : `python outils/appliquer_projet.py --essai f.json`, puis sans `--essai` ;
     - **L'atelier du jeu (16/12)** : notes `atelier` (changements d'Issouf sur les personnages et les attaques) → `python outils/appliquer_atelier.py --essai f.json`, puis sans `--essai` ; faire dans le jeu la liste « À FAIRE PAR CLAUDE » (avec les tests du combat), puis `lu: true` et une réponse.
     - **La route de l'histoire (17/12)** : notes `histoire-route` → `python outils/appliquer_histoire.py --essai f.json`, puis sans `--essai` ; reporter la liste « À FAIRE PAR CLAUDE » dans la bible et le Drive (textes écrits par Gemini), puis `lu: true` et une réponse.
     - **Qui fait quoi (17/12)** : notes `qui-fait-quoi` → `python outils/appliquer_quifait.py --essai f.json`, puis sans `--essai` ; suivre ce tableau dès cette séance.
     - **La route du jeu (15/12)** : une note `route` = tous les changements d'Issouf envoyés en une fois (`ops`), appliqués par `appliquer_projet.py` comme les autres. **Une étape marquée `[accord jj/mm]` dans OBJECTIF_V1.md a son accord d'avance** : la commencer dans l'ordre des numéros, sans le redemander dans le chat (le dire en une ligne). **Étape de la version en cours (ou sans étiquette de version) : pas besoin d'accord, on enchaîne (17/12)** ; étape d'une version future sans accord : le demander, en disant sa version. Une étape qui se voit passe toujours par ses maquettes. Une nouvelle étape ou une idée ne donne pas d'accord.
     - faire la liste « À FAIRE PAR CLAUDE » qu'ils affichent (nouveau testeur = PARTAGE.md, `acces.py`, maquettes, mise à jour stable…), ranger dans DECISIONS.md, `lu: true` sur les ids listés, refaire et republier les sites.
   - **Nouveautés du 11/12 (demandes d'Issouf)** :
     - **Orthographe** : tout texte d'Issouf ou d'un testeur qui s'affiche sur un site est corrigé en le rangeant : avec `lu: true`, réécrire `texte` (ou `vu`, `fait`…) corrigé et garder l'original dans `texte_original`.
     - **Doublons** : une demande qui répète une autre → écrire `doublon_de` (titre court de l'autre) ; le site montre « Oui, les réunir / Non ». Une note revenue avec `doublon_avis` (`fusionner` ou `garder`, `lu: false`) → réunir les deux (une seule réponse, l'autre `lu: true` avec « Réunie avec … ») ou les garder, puis `lu: true`.
     - **Citer** : une note peut avoir `ref` (objectif, version, étape, idée ou bac à sable cité) : c'est de ÇA qu'elle parle.
     - **Bacs à sable** (Odyssey, notes `cle: bac`, `action` = `essai` / `fini` / `retirer`) : appliquer à la main dans `docs/BACS_A_SABLE.md` (et le village d'essai, les zones de test du tableau), puis `lu: true`.
     - **Nouvelles des autres sites** : réécrire `outils/odyssey_donnees/notifications.json` (liste de `{site: choix|equipe|odyssey, urgence: 1-9, nombre, texte, lien, details}`) : réponses de Claude encore à lire sur Équipe et Choix, rapports de testeurs reçus, etc. Le site Odyssey les montre dans « Ce qui t'attend » (une page ne peut pas lire la base d'un autre site).
     - Les notes `test-fait-…` (Équipe, cases « fait » de Mes rapports) sont déjà lues : rien à faire.
5. **Le Drive** : `get_file_metadata` du Doc de l'histoire (id `1fprm7N_RHaqbl2_6U9QjkOX_In5YwIgHIlY61XPH2qg`). Si `modifiedTime` est plus récent que la date notée dans la reprise : lire et reporter dans la bible.
6. **Chaque nouveau rapport de testeur** (fichiers vus au point 2) :
   - colonne **Version** du journal = celle du message de son envoi (`git log -1 origin/rapports-<p>` : « (v0.1.0, mise a jour 47) ») ; un « vérifié, c'est réglé » sous un point 🔍 → ✅ fermé ; « pas réglé » → ⬜ de nouveau ;
   - un point numéroté (#N) en haut du journal de `TABLEAU_EQUIPE.md` pour CHAQUE remarque et CHAQUE erreur de ses journaux ;
   - s'il change le jeu → `A_VALIDER.md` (ce qu'il dit, ce que je propose A/B/C, ligne « Issouf : ») ; sinon le traiter ;
   - répondre sous son point (→) dans `rapports/<prénom>.md`, **au ton neutre** (jamais « Issouf décide » : « sera décidé », « la réponse arrivera ici ») ; ligne « ✅ Rapport du … pris en compte » en haut de ses points ; ses anciens points validés → `archives/rapports/<prénom>.md` ;
   - vérifier qu'aucune réponse n'est en double après la fusion.
7. **Les sites** : si le tableau, un rapport ou un choix a changé → `python outils/fabriquer_equipe.py`, `fabriquer_choix.py`, `fabriquer_suivi.py`, puis republier ce qui a changé (`outils/equipe_site/`, `outils/choix_site/`, `outils/suivi_site/`).
8. **La reprise** : écrire en haut de `docs/REPRISE.md` la date, le quota de Gemini et son heure de remise à zéro (heure locale = UTC + 1), ce qui est fait, ce qui attend Issouf, la suite.
9. **Le résumé à Issouf** : court, en phrases simples, une ligne par point (ce que j'ai trouvé, ce que j'ai fait, ce qui l'attend). **Puis les priorités (11/12)** : les étapes qu'Issouf a marquées « ▶ Faire maintenant » ou montées sur le site, et celles que je recommande (en disant pourquoi) ; commencer tout seul la première étape de la version en cours ou qui a son accord (17/12) ; ne demander que pour une version future.
