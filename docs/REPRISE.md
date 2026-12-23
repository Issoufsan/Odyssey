# 📍 REPRISE (pour Claude et Gemini)

**Une page au plus.** Garder 3 notes datées au plus ; les plus vieilles vont en haut de `archives/REPRISE_ancienne.md` (tout l'historique y est, à chercher avec grep).

- **23/12, 17 h 30 (10e /demarrer, mode NORMAL)** : Gemini semaine 56 % (remise 29/12 13 h 53). Bases des 3 sites vides, Drive inchangé (18/12), aucun rapport.
  - 🤖 **Robot joueur** (`outils/jouer.bat <partie>`, mode d'emploi `outils/robot/LISEZ-MOI.md`) : joue au vrai jeu, filme l'image ET le son. Gemini voit les images et entend le son (vérifié). Agent `.agents/agents/odyssey-testeur.md` refait, `chasse.sh` l'utilise.
  - Rapports de Gemini : `rapports_gemini/jouer_{menu,scenes,bacs,vivant}_2026-12-23.md` (menu 3,5/10, scènes 4,5/10, bacs 6,8/10).
  - ✅ Corrigé (936c6670) : pages « Nouvelle partie / Charger / Sauvegarder » VIDES (aussi dans la stable 0.2.4 !), boutons du menu qui bougeaient au survol (clic à côté).
  - ✅ Stable **0.2.5** (maj 144), 724 tests : village vivant 1re partie (fumée, vent, lanternes, lucioles, moineaux), outils de cinéma, petits défauts des bacs, scène de Sept avec cocon (1re version).
  - ✅ Agents Gemini **superviseur** et **testeur** (`outils/superviser.sh`, `tester.sh`). Consigne changée le soir : regarder `video.mp4` et des planches à 8 images par seconde. À VÉRIFIER : Gemini sait-il ouvrir une vidéo mp4 ?
  - ✅ Stable **0.2.7** (maj 146), 745 tests : vrai menu (paysage vivant selon la sauvegarde, page « Développeur »), pont corrigé.
  - 🎬 **NOUVELLE MÉTHODE DES SCÈNES (DECISIONS du 23/12 soir)** : dessins faits exprès, trois tailles, découpage validé sur le site avant d'animer. 3 scènes d'essai : éveil de Sept, trahison de Kael, réveil du Système.
  - 🔨 Éveil de Sept : réveil de 40 images dessinées (`outils/scenes/dessiner_sept_reveil.py`, Sonnet), 31 tests de scènes réussis, suite complète pas relancée. À faire : superviseur (scène entière, son), puis vidéo à Issouf ; ensuite les grands plans, découpage d'abord.
  - ⏸️ **Issouf, 23/12 au soir : « ne lance rien, on organise »** : attendre son feu vert avant de lancer Gemini ou un agent.
  - Quota Gemini : 6 % sur 5 h, remise à 21 h 53 ; semaine 34 %. Remplaçants (tableau « Qui fait quoi ») : Sonnet, Opus.
  - ENSUITE, après son feu vert : superviseur (Sept, village vivant, créateur, menu), paysages D à I à retoucher (`outils/g_paysages_retouches.txt`), découpage de la trahison de Kael, puis étape 5 « Combat stratégique ».

- **23/12, nuit (9e /demarrer, mode NORMAL)** : Gemini semaine 88 % (remise 29/12 13 h 53). Bases des 3 sites vides, Drive inchangé (18/12), aucun rapport, aucune erreur.
  - 🔨 **Étape 1 « Menus : chasse aux bugs et texte plus petit »** (Issouf : le plus urgent). Rapports : `rapports_gemini/chasse_menus_*_2026-12-23.md`.
  - ✅ Fait par Claude (enregistré, commit 33f5282c) : **bords noirs et souris décalée en plein écran** = agrandissement « entier » de Godot, vu sur son 2e écran (1920 × 1080 à 125 %, que Godot voit en 3072 × 1728) → `scale_mode="fractional"` ; mesuré 0 bord noir avec `outils/captures/plein_ecran_reel.tscn -- --second`. Deux réglages : `taille_texte` (dialogues) et `taille_menus` (tout le reste).
  - ✅ Fait par Gemini, relu, 691 tests : menu principal et réglages sans défilement, cadre fixe ; Système de même taille pour tous ; victoire à taille fixe ; combat sur tout l'écran ; boutique, créateur, sommeil à la souris. Clic sur la boîte de dialogue : avance maintenant. **Attend Issouf** : son essai, surtout la vraie souris en plein écran sur ses deux écrans.
  - Avis d'Issouf : compagnons, scène de Sept, menus et zoom « à revoir ou à améliorer » ; détails à lui demander pour compagnons et Sept.
  - Version stable **0.2.4** (maj 143), 692 tests. Les 3 sites publiés le 23/12 : Équipe 1797986568-dd8d, Odyssey 1797986638-a0ff, Choix 1797986726-4944. À voir : le lien de téléchargement du site Équipe ne marche pas pour les visiteurs (avertissement de l'outil).
  - ENSUITE : étape 5 « Combat stratégique » = **attaque à deux** d'abord, puis combos Plante + Feu (marque ET menu de combo à essayer). Remise à zéro gratuite de Claude avant le 24/12 : rappelée le 23/12.

- **22/12, 22 h 30 (8e /demarrer, mode NORMAL)** : Gemini semaine 90 % (remise 29/12 13 h 53). Bases des 3 sites vides, Drive inchangé (18/12), aucun rapport, aucune erreur.
  - ✅ **Étape « Compagnons : les laisser et les retrouver » FINIE** : points (maquette A, onglet Système), invités (`Equipe.invites`, `inviter`, `devenir_permanent` ; Jin niveau 3 au bac à sable ; bord turquoise ; soins seulement), absents seulement dans Système. 669 tests avant la dernière retouche. **Attend Issouf** : son essai (F8) ; son avis sur la scène de Sept, les menus, le zoom, Valcreux.
  - `sh outils/verifier.sh` fait maintenant les tests (6 groupes) et les photos en même temps : 1 min 40. La référence des photos (`captures/.reference`) date du 16/12 : à refaire après un vrai contrôle, sinon presque tout paraît changé.
  - Enregistré : stable 0.2.2 (maj 141), 670 tests. Sites publiés : Odyssey 1797975054-93ad, Équipe 1797975067-3dc5, Choix republié ensuite avec les maquettes « element_heros » (1797976529-add8, images vérifiées).
  - ✅ **Élément dans l'onglet Héros** : choix A codé (Gemini), relu, conforme (photos `captures/element_1.png` à `_3.png`). **Attend Issouf** : son essai. **Pouvoir du héros** : direction « l'Écho, puis le Réceptacle » (IDÉES, DECISIONS du 22/12) : à proposer avec les combos de l'étape 4.
  - Stable 0.2.3 (maj 142). Rien en cours chez Gemini. Les 3 sites ont de petits changements pas encore publiés (choix A noté, idée du pouvoir du héros) : à publier à la prochaine étape.
  - ENSUITE : étape 3 (Linux : Issouf l'essaie), puis étape 4 = « Combat stratégique, la suite » (une idée à la fois, bac à sable). Rappel le 23/12 : remise à zéro gratuite de Claude avant le 24/12 (clau.de/reset).
  - v0.1 gardée à part : `../Odyssey_Versions/v0.1`, étiquette git v0.1.
