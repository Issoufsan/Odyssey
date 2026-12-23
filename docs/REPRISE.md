# 📍 REPRISE (pour Claude et Gemini)

**Une page au plus.** Garder 3 notes datées au plus ; les plus vieilles vont en haut de `archives/REPRISE_ancienne.md` (tout l'historique y est, à chercher avec grep).

- **23/12, 19 h 45 (11e /demarrer, mode NORMAL)** : Gemini semaine 34 % (remise 29/12 13 h 53), 5 h : 6 % (remise 21 h 53). Bases des 3 sites vides, Drive inchangé (18/12), aucun rapport, aucune erreur, aucun ordre.
  - ✅ Demandes de la Direction faites (Claude) : mémoire `memory: project` pour `odyssey-dev` et `odyssey-secretaire` ; repère `#jjmm-hhmmss-xx` et phrase simple dans les journaux de Gemini (`gemini.sh`, `gemini_suivi.py`, `superviser.sh`, `tester.sh`). Essayé avec un faux Gemini, pas encore avec le vrai. `GEMINI_TITRE="…"` devant la commande = la phrase montrée à Issouf.
  - Ce qui attend le superviseur : `node ../Bureau_IA/outils/a_verifier.mjs odyssey`.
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

- **23/12, nuit (9e /demarrer, mode NORMAL)** : Gemini semaine 88 % (remise 29/12 13 h 53). Bases des 3 sites vides, Drive inchangé (18/12), aucun rapport, aucune erreur.
  - 🔨 **Étape 1 « Menus : chasse aux bugs et texte plus petit »** (Issouf : le plus urgent). Rapports : `rapports_gemini/chasse_menus_*_2026-12-23.md`.
  - ✅ Fait par Claude (enregistré, commit 33f5282c) : **bords noirs et souris décalée en plein écran** = agrandissement « entier » de Godot, vu sur son 2e écran (1920 × 1080 à 125 %, que Godot voit en 3072 × 1728) → `scale_mode="fractional"` ; mesuré 0 bord noir avec `outils/captures/plein_ecran_reel.tscn -- --second`. Deux réglages : `taille_texte` (dialogues) et `taille_menus` (tout le reste).
  - ✅ Fait par Gemini, relu, 691 tests : menu principal et réglages sans défilement, cadre fixe ; Système de même taille pour tous ; victoire à taille fixe ; combat sur tout l'écran ; boutique, créateur, sommeil à la souris. Clic sur la boîte de dialogue : avance maintenant. **Attend Issouf** : son essai, surtout la vraie souris en plein écran sur ses deux écrans.
  - Avis d'Issouf : compagnons, scène de Sept, menus et zoom « à revoir ou à améliorer » ; détails à lui demander pour compagnons et Sept.
  - Version stable **0.2.4** (maj 143), 692 tests. Les 3 sites publiés le 23/12 : Équipe 1797986568-dd8d, Odyssey 1797986638-a0ff, Choix 1797986726-4944. À voir : le lien de téléchargement du site Équipe ne marche pas pour les visiteurs (avertissement de l'outil).
  - ENSUITE : étape 5 « Combat stratégique » = **attaque à deux** d'abord, puis combos Plante + Feu (marque ET menu de combo à essayer). Remise à zéro gratuite de Claude avant le 24/12 : rappelée le 23/12.
