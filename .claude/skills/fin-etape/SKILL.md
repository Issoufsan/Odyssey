---
name: fin-etape
description: Odyssey — liste complète de FIN D'ÉTAPE avant d'enregistrer et de donner la version aux testeurs (tests, captures, testeurs, documents, sites, git, version stable, message clair). À utiliser à chaque fin d'étape sur Odyssey, ou quand l'utilisateur tape /fin-etape ou /verifier.
---

# /fin-etape : tout faire avant d'enregistrer une étape

Faire CHAQUE point qui concerne l'étape. Dans le message final, dire en une ligne les points sautés et pourquoi.

1. **Le jeu a changé ?** (sinon passer au point 2)
   - Bac à sable d'abord ; chaque bug corrigé ou nouvelle fonction a son test, qui ÉCHOUE si on remet le bug exprès.
   - `sh outils/verifier.sh` : 0 échec, 0 `SCRIPT ERROR`. Un bloc commun touché (personnage, Decor, BarreVie…) : chercher qui l'utilise et lancer TOUS les tests.
   - Captures (`captures/`) : un agent relit toutes les images ; je regarde celles du changement ; un mouvement = filmer image par image.
   - Gros morceau de code : skill `simplify` sur le diff, puis les tests encore.
2. **Les testeurs** (⏸️ EN PAUSE depuis le 15/12 : sauter ce point, sauf les états des tickets dans le journal) :
   - `TABLEAU_EQUIPE.md` : la partie « À TESTER » pour chacun (court) ; le journal à jour (états, gravité) ; un nouveau bac à sable = l'attribuer à quelqu'un.
   - `docs/zones_de_test.md` : le guide détaillé de chaque zone ; le corriger si une zone a changé (touches, contenu), en ajouter une pour un nouveau bac à sable. Il est recopié tout seul dans le fichier de rapport de chaque testeur.
   - `outils/partage/NOUVEAUTES.txt` si les testeurs verront du nouveau (court, simple).
   - Ton neutre partout chez eux : jamais « Issouf décide ».
3. **Les documents** : `FEUILLE_DE_ROUTE.md` (répondre →, ranger), `docs/DECISIONS.md`, `docs/OBJECTIF_V1.md` (prochaines étapes), `docs/REPRISE.md`, puis `python outils/suivi_temps.py`.
4. **Les sites** : `python outils/fabriquer_suivi.py`, `fabriquer_choix.py` (si un choix ou un bug a changé), `fabriquer_equipe.py` ; `python outils/verifier_pages.py` et `python outils/essai_discussion.py` (tout OK), puis republier ce qui a changé (slugs dans `CLAUDE.md`).
5. **Enregistrer** : `git commit` (message terminé par la ligne Co-Authored-By), `git push`.
6. **Version stable** : `sh outils/mettre_a_jour_stable.sh`, puis lire `outils/stable_journal.txt` (il doit dire « mise à jour » et « branche stable »). Il avance tout seul `VERSION.txt` (jeu seulement si le jeu a changé ; sinon les tests sont sautés) et l'enregistre lui-même : ne jamais l'écrire à la main.
7. **Le message à Issouf** : phrases simples et complètes, sans jargon ; relire avant d'envoyer. Une liste « À tester » : où aller, quoi faire, ce qu'on doit voir. Ce qui l'attend (décisions, choix sur le site). Finir par « Étape 1 (en cours) : … ; étape 2 (la suivante) : … », avec les numéros et les noms du site (« PROCHAINES ÉTAPES » d'OBJECTIF_V1, renuméroté et republié AVANT le message).
