# 📍 REPRISE (pour Claude et Gemini)

**Une page au plus.** Garder 3 notes datées au plus ; les plus vieilles vont en haut de `archives/REPRISE_ancienne.md` (tout l'historique y est, à chercher avec grep).

- **18/12 23 h 30 (où on en est)** : mode 🔋 Éco, modèle Sonnet gardé par défaut. Réserve de Claude : 89 % utilisés, remise à zéro lundi 21/12 18 h.
  **ENREGISTRÉ à 23 h 18 : version stable 0.1.35 (mise à jour 131), 612 tests / 0 échec.** Contient : bacs à sable effacés, bandes noires, demi-pixel de la caméra (lampadaire vérifié, plus de trait), carte de l'histoire, Citer, « Qui fait quoi » par mode, raison de Pierrelune (scènes 4, 7, 8 de la bible ; **reste à reporter dans le Doc Drive** après accord d'Issouf).
  **Demandes d'Issouf à lancer chez Gemini juste après le /clear (site Histoire, page carte : `outils/suivi_carte.js/.css`, `outils/odyssey_donnees/carte.json`)** :
  1. pouvoir modifier la carte COMPLÈTE (pas seulement les villages déjà posés) ;
  2. la carte affichée PAR RÉGION (plus simple, pas de longs défilements) ; pas besoin de zoom, mais pouvoir DÉPLACER la caméra ;
  3. un aperçu de la carte comme dans le jeu (style de la carte B), avec ses modifications.
  Une consigne pour Gemini (BUT / FICHIERS / INTERDIT / FINI QUAND), maquettes A/B/C avant de coder si ça change l'apparence ; regarder d'abord `python outils/anciens_choix.py carte`.
  **Ensuite** : enregistrer (commit, push, `sh outils/mettre_a_jour_stable.sh`) ; étapes 2, 3 et 5 → terminées ; publier Odyssey.

- **Attend Issouf** : choisir sa forêt (page « La Forêt calme » : A, B, C ou mélange) ; les autres pages du site des choix ; essayer le plein écran sur Ubuntu (#64).

- **Repères** :
  - Gemini PRINCIPAL : semaine 47 % utilisés (début de séance 18/12), remise à zéro 21/12 à 15 h 59 (heure locale).
  - Drive (Doc de l'histoire) : dernière modification lue = 18/12 10:25 UTC.
  - Site des choix (plus de 512 fichiers) : `python outils/preparer_choix_pub.py`, puis publier `outils/choix_pub/` en mode « replace ».
  - Maquettes du ch1 : `docs/FILE_MAQUETTES_CH1.txt`, `sh outils/file_maquettes.sh 2` ; page finie → `python outils/brancher_maquette.py choix_<id>_1812`.
  - Mode Éco : Haiku collecte les notes une fois par séance et publie une seule fois, à la fin ; pas d'agent Opus ni Sonnet.
  - Résumé du 18/12 pour Issouf : `docs/RESUME_18_12.md`.
