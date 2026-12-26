# 📍 REPRISE (pour Claude et Gemini)

**Une page au plus.** Garder 3 notes datées au plus ; les plus vieilles vont en haut de `archives/REPRISE_ancienne.md` (tout l'historique y est, à chercher avec grep).

- **26/12, 1 h 20 (12e /demarrer, mode NORMAL)** : Gemini semaine 67 % (remise 29/12 13 h 53), 5 h : 91 % (remise 2 h 32). Claude : 21 % sur 5 h, 39 % sur la semaine. Bases des 3 sites vides, Drive inchangé (18/12), aucun rapport, aucune erreur.
  - ✅ Superviseur : note sur 10 et « 3 choses à changer d'abord » ajoutées (demande de la Direction du 25/12).
  - ⏸️ **Issouf (message 7) : « là on ne fera rien »** : rien de nouveau lancé ; tout ce qui était commencé est fini et enregistré. Attendre son feu vert.
  - Kael : images refaites (2e verdict 7/10, 3 défauts corrigés depuis). À faire : 3e passage du superviseur sur `docs/maquettes/scene_kael/` (consigne : aucune commande, seulement view_file), puis choix A/B/C dans l'app (AskUserQuestion).
  - Éveil de Sept (6/10) : 4 corrections de Gemini, 11 tests de la scène réussis, suite complète PAS relancée, vidéo pas revue. À faire : `sh outils/verifier.sh`, superviseur `eveil_sept`, vidéo à Issouf, puis version stable.
  - 👥 **Tout le code du jeu va maintenant au Développeur** (`odyssey-dev`, Sonnet, Opus si difficile), même en Éco. Claude dirige. Règles, tableau et agent à jour ; site Odyssey pas republié.
  - ⏸️ Migration des sites vers l'app : attendre que l'app ait fini ses propres changements, puis reproposer le plan (étape 18 de la route, tâche 61 de l'agenda).
  - ⏸️ Site Équipe sans classement, badges ni noms sur l'accueil : prêt, validé 9/10, **PAS publié** (Issouf : « pas maintenant »). **Ne pas republier le site Équipe sans son oui.** Petits défauts : compteurs et recherche sur téléphone, mention « Rotation n° 1 ». Photos en 420 px : avec `outils/tester_site.js`, jamais Chrome seul (image coupée).
  - ⬜ Superviseur : village vivant, menu et créateur (`a_verifier.mjs odyssey`).
  - 💬 Question d'Issouf (message 2) : faire les choix dans l'app plutôt que sur le site Choix. L'app sait déjà le faire pour Odyssey (question à choix + chemin des images). **Décidé : dans l'app** (règles et DECISIONS à jour). Planches de Kael : `outils/planche_choix.py` → `docs/maquettes/scene_kael/`, à lui montrer en AskUserQuestion après le Superviseur.

- **23/12, 19 h 45 (11e /demarrer, mode NORMAL)** : Gemini semaine 34 % (remise 29/12 13 h 53), 5 h : 6 % (remise 21 h 53). Bases des 3 sites vides, Drive inchangé (18/12), aucun rapport, aucune erreur, aucun ordre.
  - ✅ Demandes de la Direction faites (Claude) : mémoire `memory: project` pour `odyssey-dev` et `odyssey-secretaire` ; repère `#jjmm-hhmmss-xx` et phrase simple dans les journaux de Gemini (`gemini.sh`, `gemini_suivi.py`, `superviser.sh`, `tester.sh`). Essayé avec un faux Gemini, pas encore avec le vrai. `GEMINI_TITRE="…"` devant la commande = la phrase montrée à Issouf.
  - Ce qui attend le superviseur : `node ../Bureau_IA_Stable/outils/a_verifier.mjs odyssey`.
  - ▶️ **Feu vert d'Issouf (23/12, 19 h 45)** : travail relancé, la pause « on organise » est levée.
  - 🔨 Étape 3 : découpage de la trahison de Kael FAIT (Sonnet, relu par Claude, 1 retouche) : page `scene_kael` du site Choix, 3 propositions, `outils/scenes/dessiner_kael_decoupage.py`. **Pas publié** : attend le superviseur (après 21 h 53), puis Haiku publie le site Choix et Issouf choisit. Même moment : superviseur sur l'éveil de Sept.
  - Site Choix : `menu_premier` noté comme choisi (C et B) ; page `menu_paysages` cachée jusqu'aux retouches de D à I (`outils/choix_menu_premier_2312.py`, dernière ligne). La suite est dans la note ci-dessous.

- **23/12, 17 h 30 (10e /demarrer, mode NORMAL)** : Gemini semaine 56 % (remise 29/12 13 h 53). Bases des 3 sites vides, Drive inchangé (18/12), aucun rapport.
  - 🤖 **Robot joueur** (`outils/jouer.bat <partie>`, mode d'emploi `outils/robot/LISEZ-MOI.md`) : joue au vrai jeu, filme l'image ET le son. Gemini voit les images et entend le son (vérifié). Agent `.agents/agents/odyssey-testeur.md` refait, `chasse.sh` l'utilise.
  - Rapports de Gemini : `rapports_gemini/jouer_{menu,scenes,bacs,vivant}_2026-12-23.md` (menu 3,5/10, scènes 4,5/10, bacs 6,8/10).
  - ✅ Corrigé (936c6670) : pages « Nouvelle partie / Charger / Sauvegarder » VIDES (aussi dans la stable 0.2.4 !), boutons du menu qui bougeaient au survol (clic à côté).
  - ✅ Stable **0.2.5** (maj 144), 724 tests : village vivant 1re partie (fumée, vent, lanternes, lucioles, moineaux), outils de cinéma, petits défauts des bacs, scène de Sept avec cocon (1re version).
  - ✅ Agents Gemini **superviseur** et **testeur** (`outils/superviser.sh`, `tester.sh`). Consigne changée le soir : regarder `video.mp4` et des planches à 8 images par seconde. À VÉRIFIER : Gemini sait-il ouvrir une vidéo mp4 ?
  - ✅ Stable **0.2.7** (maj 146), 745 tests : vrai menu (paysage vivant selon la sauvegarde, page « Développeur »), pont corrigé.
  - 🎬 **NOUVELLE MÉTHODE DES SCÈNES (DECISIONS du 23/12 soir)** : dessins faits exprès, trois tailles, découpage validé sur le site avant d'animer. 3 scènes d'essai : éveil de Sept, trahison de Kael, réveil du Système.
  - 🔨 Éveil de Sept : réveil de 40 images dessinées (`outils/scenes/dessiner_sept_reveil.py`, Sonnet), 31 tests de scènes réussis, suite complète pas relancée. À faire : superviseur (scène entière, son), puis vidéo à Issouf ; ensuite les grands plans, découpage d'abord.
  - Quota Gemini : 6 % sur 5 h, remise à 21 h 53 ; semaine 34 %. Remplaçants (tableau « Qui fait quoi ») : Sonnet, Opus.
  - ENSUITE : superviseur (Sept, village vivant, créateur, menu), paysages D à I à retoucher (`outils/g_paysages_retouches.txt`), découpage de la trahison de Kael, puis étape 5 « Combat stratégique ».
