---
name: fin-etape
description: Odyssey — liste complète de FIN D'ÉTAPE avant d'enregistrer et de donner la version aux testeurs (tests, captures, testeurs, documents, sites, git, version stable, message clair). À utiliser à chaque fin d'étape sur Odyssey, ou quand l'utilisateur tape /fin-etape ou /verifier.
---

# /fin-etape : tout faire avant d'enregistrer une étape

Faire CHAQUE point qui concerne l'étape. Dans le message final, dire en une ligne les points sautés et pourquoi.

1. **Le jeu a changé ?** (sinon passer au point 2)
   - Bac à sable d'abord ; chaque bug corrigé ou nouvelle fonction a son test, qui ÉCHOUE si on remet le bug exprès.
   - **Une seule partie touchée** (combat, un menu, un bac à sable) : ses tests et ses images suffisent ; `enregistrer.sh` lancera tous les tests une seule fois. **Bloc commun ou carte touchés** : `sh outils/verifier.sh` : 0 échec, 0 `SCRIPT ERROR`. Un bloc commun touché (personnage, Decor, BarreVie…) : chercher aussi qui l'utilise.
   - Captures (`captures/`), seulement après `verifier.sh` : `python outils/captures_changees.py` → regarder SEULEMENT les planches avant | après (`captures/.planches/`) des photos changées ou nouvelles ; tout est bon → `--accepter` (elles deviennent la référence) ; un mouvement = filmer image par image.
   - **Une étape qui se voit : comparer avec la maquette choisie, À CHAQUE FOIS (16/12, demande d'Issouf, après #52)** : `python outils/comparer_maquette.py <page du site des choix> <lettre> <photo du jeu>`, puis REGARDER l'image (maquette à gauche, jeu à droite). Vérifier un par un : disposition, tailles, textes, couleurs, bords, icônes, portraits, onglets. Corriger chaque écart et recommencer ; un écart voulu (ou demandé par Issouf) se dit dans le message final. Pas d'enregistrement avant.
   - `catalogue_objets.gd` a changé : `python outils/objets_atelier.py` (met à jour l'onglet Objets de l'atelier du site). Les menus : `menu_heros.tscn` puis `planche_menu.py` (`outils/captures/`).
   - Gros morceau de code : skill `simplify` sur le diff, puis les tests encore.
2. **Les testeurs** (⏸️ EN PAUSE depuis le 15/12 : sauter ce point, sauf les états des tickets dans le journal) :
   - `TABLEAU_EQUIPE.md` : la partie « À TESTER » pour chacun (court) ; le journal à jour (états, gravité) ; un nouveau bac à sable = l'attribuer à quelqu'un.
   - `docs/zones_de_test.md` : le guide détaillé de chaque zone ; le corriger si une zone a changé (touches, contenu), en ajouter une pour un nouveau bac à sable. Il est recopié tout seul dans le fichier de rapport de chaque testeur.
   - `outils/partage/NOUVEAUTES.txt` si les testeurs verront du nouveau (court, simple).
   - Ton neutre partout chez eux : jamais « Issouf décide ».
3. **Ranger l'étape, en une commande** (15/12) : `python outils/etape_finie.py --essai <numéro> "<titre>" "<ce qui a été fait>" --tickets 36=où --suite "<la suite>"`, puis sans `--essai` : étape terminée et liste renumérotée, tickets en 🔍, ligne dans la reprise. Reste à la main : `FEUILLE_DE_ROUTE.md` (répondre →, ranger), `docs/DECISIONS.md`, et, dans `docs/REPRISE.md`, ce qui attend Issouf.
4. **Enregistrer, en une commande** (15/12) : `sh outils/enregistrer.sh "message"`, en arrière-plan (plusieurs minutes si le jeu a changé). Elle fabrique les 3 sites, vérifie les pages et les discussions, commit (avec la ligne Co-Authored-By), push, version stable, et s'arrête à la première erreur. Lire avant `git status` : elle enregistre TOUT (jamais pendant que Gemini travaille). `VERSION.txt` avance tout seul : ne jamais l'écrire à la main.
5. **Publier les sites** : la commande finit par la liste des fichiers changés de chaque site (`as` et `path`, prêts pour `publish_files`). Publier, puis `python outils/a_publier.py <choix|odyssey|equipe> --fait`, SEULEMENT si la publication a réussi.
6. **Vérifier** : `git status` vide, et la version stable notée « ✅ ».
7. **Le message à Issouf** : phrases simples et complètes, sans jargon ; relire avant d'envoyer. Une liste « À tester » : où aller, quoi faire, ce qu'on doit voir. Ce qui l'attend (décisions, choix sur le site). Finir par « Étape 1 (en cours) : … ; étape 2 (la suivante) : … », avec les numéros et les noms du site (« PROCHAINES ÉTAPES » d'OBJECTIF_V1, renuméroté et republié AVANT le message).
