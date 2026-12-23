VERDICT : REFUSÉ

| Demandé | Vu (image ou seconde) | Verdict |
|---|---|---|
| 1. Menu : 1 clic Nouvelle partie, 3 emplacements, survol stable | `sup_menu_et_bacs_menu` : `01_nouvelle_1280.png`, `02_nouvelle_survol_1280.png`, `05_nouvelle_1920.png` | ✅ |
| 1. Menu : Charger, Réglages (1280 et 1920) | `sup_menu_et_bacs_menu` : `03_charger_1280.png` (grisé sans sauvegarde), `04_reglages_1280.png`, `06_reglages_1920.png` | ✅ |
| 1. Menu pause : 1 clic Sauvegarder, 3 emplacements, survol stable | `sup_menu_et_bacs_suite` : `04_sauvegarder.png`, `05_sauvegarder_survol.png` | ✅ |
| a. Cadre « Compagnons » et pilule d'aide cachés si fenêtre ouverte, puis revenus | `sup_menu_et_bacs_comp_boutique` : `01_f8_arrivee.png`, `02_f8_pause.png`, `03_f8_apres_pause.png`, `05_f8_donner.png` ; `sup_menu_et_bacs_suite` : `02_boutique_ouverte.png`, `03_boutique_fermee.png` | ✅ |
| b. Carte du monde : pas de « Tu es ici » faux en zone d'essai | `sup_menu_et_bacs_crea2` : `03_carte_essai.png` (en F2 Village d'essai) | ✅ |
| c. Bac Compagnons : compagnons non empilés sur le héros | `sup_menu_et_bacs_comp_boutique` : `01_f8_arrivee.png` | ✅ |
| d. « Donner » avec sac vide : « Ton sac est vide. » | `sup_menu_et_bacs_comp_boutique` : `05_f8_donner.png` | ✅ |
| e. Animal endormi ne fait pas de bruit | `sup_menu_et_bacs_carte_animaux` : `02_f3_nuit.png`, `journal.txt` et `son.mp3` (chat endormi, 0 bruit d'animal) | ✅ |
| f. Sons de déplacement menus plus doux (~ -16 dB) | `sup_menu_et_bacs_menu/journal.txt` (10.1 s, 11.7 s) et `son.mp3` : `tick_002/004.ogg (-16 dB)` | ✅ |
| g. Musique du menu s'éteint en fondu en entrant dans le jeu | `sup_menu_et_bacs_crea_pause/son.mp3` (00:03–00:04) | ✅ |
| h. Créateur : mêmes sons de menu et musique calme | `sup_menu_et_bacs_crea2/journal.txt` (31.9 s–33.5 s) et `son.mp3` : sons de menu `tick_001/002.ogg (-16 dB)` présents, mais **aucune musique ne joue** dans le créateur (silence de 21.7 s à 37.7 s) | ❌ |
| i. Changer volume Effets ou Voix joue un court son d'essai | `sup_menu_et_bacs_suite/journal.txt` (7.0 s) et `son.mp3` (00:07) : Effets joue `confirmation_001.ogg (-8 dB)` (Voix non testé séparément) | ✅ |
| j. Son léger à l'ouverture et fermeture de la boutique | `sup_menu_et_bacs_suite/journal.txt` (15.9 s et 17.1 s) et `son.mp3` : `Inventory_Open_00.wav (-8 dB)` et `handleSmallLeather.ogg (-8 dB)` | ✅ |
| k. Créateur : Entrée valide aussi (comme E) | `sup_menu_et_bacs_crea2` : `01_createur_vrai.png` affiche `E / Entrée valider`, mais à 34.3 s `Enter` joue seulement `tick_002.ogg (-16 dB)` sans lancer le jeu (pas vérifié visuellement après appui) | ❌ |

## Corrections à faire
- **Point h (musique du créateur)** : lancer la musique calme prévue dès l'ouverture du créateur de personnage (actuellement silence total entre la fin de l'intro et la sortie du créateur).
- **Point k (Entrée valide dans le créateur)** : vérifier et corriger la validation par la touche `Entrée` dans le créateur de personnage pour qu'elle valide et lance la partie comme `E` (sans se contenter de jouer un `tick` de menu).
