# Évaluation du menu et du début de jeu — Odyssey (23/12/2026)

Testé en joueur réel (clavier et souris) en **1280×720** et **1920×1080** sur le menu principal, *Nouvelle partie*, *Réglages* (et ses sous-pages), la cinématique d'intro, le *Créateur de personnage*, le menu *Pause*, *Sauvegarder* et *Journal de quêtes*.

---

## Les problèmes relevés (du plus grave au moins grave)

1. 🔴 **Écrans « Nouvelle partie » et « Sauvegarder » totalement vides (emplacements invisibles)** — Où : pages de choix de partie (*Nouvelle partie : choisis un emplacement*, *Sauvegarder : choisis un emplacement*). Vu : dans `menu_nouvelle_crea/01_nouvelle_partie.png` et `menu_pause_svg_1280/02_sauvegarder.png`, le cadre doré et les 3 cartes de sauvegarde ont disparu ; seuls le titre et le sous-titre flottent au milieu du décor assombri (pourtant la navigation clavier et `Entrée` continuent de fonctionner à l'aveugle). Cause : `jeu/interface/menu_depart.gd:799-813` remet `cadre.custom_minimum_size = Vector2.ZERO` et ne calcule pas la taille du cadre dans la branche `_est_page_cartes()`, laissant `scroll_liste` s'effondrer à une hauteur/largeur nulle. Correction : fixer `cadre.custom_minimum_size` et `scroll_liste.custom_minimum_size` explicitement pour `_est_page_cartes()` avant le calcul de mise en page.

2. 🔴 **Deux `SCRIPT ERROR` au lancement d'une nouvelle partie** — Où : cinématique d'introduction juste après le choix d'emplacement. Vu dans `menu_crea_intro/sortie.txt` : `SCRIPT ERROR: Cannot call method 'call_group' on a null value` (`jeu/monde/monde.gd:186`) et `SCRIPT ERROR: Invalid access to property or key 'size' on a base object of type 'null instance'` (`jeu/systemes/reglages.gd:201`). Correction : vérifier `is_inside_tree()` / `get_tree() != null` et `get_viewport() != null` avant d'appeler `call_group` ou de lire la taille du viewport pendant une transition de scène.

3. 🔴 **Composition du menu principal : un immense rectangle noir masque 85 % du décor** — Où : menu principal (1280×720 et 1920×1080). Vu : `menu_principal_1280/01_accueil_1280.png` et `menu_1920/01_accueil_1920.png`. Le cadre sombre occupe ~90 % de la largeur et ~75 % de la hauteur, avec d'énormes marges noires vides à gauche, à droite, en haut et en bas des boutons. À l'inverse, *Stardew Valley* ou *Sea of Stars* laissent respirer le paysage/ciel et regroupent les boutons dans une zone compacte. Cause : `jeu/interface/menu_depart.gd:815-818` impose `_largeur_cadre_fixe(ecran)` et `hauteur_cadre = place.y - h_entete` sur *toutes* les pages, même l'accueil qui n'a que 7 boutons. Correction : donner au menu principal et au menu pause un cadre ajusté à leur contenu au lieu d'étirer la boîte sur tout l'écran.

4. 🔴 **Pollution développeur dès le lancement (ambiance cassée)** — Où : menu principal, pause et réglages. Vu : `01_accueil_1280.png`, `04_reglages_page1.png`, `05_pause.png`. Le sous-titre affiche « Menu de développement », 3 entrées de test (*Village d'essai*, *Valcreux (libre)*, *Aller à une étape de l'histoire*) occupent le cœur de la liste, et le pied de page affiche `F1 Valcreux  F2 village d'essai  F12 +2 h  v0.2.4 (mise à jour 143)`. Un joueur qui lance le jeu se croit dans un outil de debug, pas dans un RPG d'aventure (*Chrono Trigger*, *Eastward*). Cause : `MODE_DEVELOPPEUR := true` dans `jeu/interface/menu_depart.gd:15` et `202`. Correction : mettre ces raccourcis derrière un petit badge discret en coin ou un sous-menu « Outils dev », jamais en plein milieu de l'écran titre.

5. 🟠 **Aucune vie ni animation notable au lancement** — Où : menu principal. Vu : `menu_principal_1280/planche_01.jpg` (images 1 à 3) : l'image de fond est sombre, floutée, et son déplacement (`VITESSE_FOND := 0.035` dans `jeu/interface/menu_depart.gd:25,1357`) est imperceptible ; le titre *ODYSSEY* est statique, sans lueur, ni particules, ni personnage animé. Dans *Stardew Valley* ou *Eastward*, des nuages, oiseaux, reflets d'eau ou un feu de camp donnent tout de suite envie de jouer. Correction : accélérer légèrement le panoramique, éclaircir le décor visible, ajouter des particules ambiantes (lucioles/feuilles) et une légère respiration du titre.

6. 🟠 **Clic souris sur « Nouvelle partie » inopérant au premier clic** — Où : menu principal. Vu : dans `menu_crea_1280/journal.txt` (2.0 s) et `01_apres_nouvelle.png`, `cliquer Nouvelle partie` a seulement déplacé le curseur sur *Nouvelle partie* sans lancer l'action ni jouer `confirmation_002.ogg` (alors que `cliquer Réglages` a bien ouvert les Réglages dans `menu_principal_1280`). Correction : vérifier la gestion focus/survol sur les boutons pour qu'un clic sur un bouton non sélectionné déclenche bien `pressed` immédiatement.

7. 🟠 **Sons d'interface trop secs/forts et absents dans le créateur de héros** — Où : tous les menus + *Créateur de personnage*. Entendu : dans `menu_principal_1280/son.mp3` (3s–8s), les `tick_001/002/004.ogg` à `-10 dB` claquent fort par-dessus une musique douce ; à 5.6 s dans `menu/son.mp3` (entrée en jeu), la musique du menu coupe brutalement vers *Vilacargol.ogg* sans fondu ; dans `menu_crea_intro/son.mp3` (25s–33s), aucune musique ni aucun son de clic quand on navigue dans le *Créateur de personnage*. Cause : `jeu/interface/createur_personnage.gd` ne joue aucun son d'interface. Correction : baisser les ticks UI à `-16 dB`, ajouter un fondu sortant sur la musique du menu, et brancher les sons UI + une musique calme sur le créateur.

8. 🟠 **Navigation clavier imprévisible : le raccourci « Retour revenir » est flou et Échap ferme tout en jeu** — Où : barre d'aide en bas + menu Pause/Sauvegarde. Vu : l'aide indique `Retour revenir` (qui désigne *Backspace*, alors que *Échap* fonctionne aussi) ; dans `menu_pause_svg_1280/journal.txt` (9.1 s), appuyer sur *Échap* après une sauvegarde ferme tout le menu Pause au lieu de revenir proprement, et dans `menu_nouvelle_crea/planche_01.jpg`, appuyer sur *Haut* depuis *Village d'essai* saute *Charger une partie* (grisé) et boucle sur *Quitter*. Correction : écrire `Échap / Retour : revenir` dans l'aide et éviter le bouclage direct vers *Quitter*.

9. 🟠 **Sous-page « Son (volumes) » presque vide et sans aperçu audio** — Où : *Réglages : son*. Vu : `menu_reglages_clavier/02_son.png` : 4 barres de volume en haut d'un immense cadre noir vide, et dans `son.mp3` modifier *Effets* ou *Voix* ne joue aucun son test pour jauger le volume. Correction : compacter le cadre ou regrouper les réglages audio avec les réglages généraux, et jouer un court son test quand on règle *Effets* ou *Voix*.

10. 🟠 **Incohérence visuelle des bordures dorées dans « Affichage à l'écran »** — Où : *Réglages : affichage à l'écran*. Vu : `menu_reglages_clavier/01_affichage.png` : les boutons à droite des 3 dernières lignes (*Toujours*, *Visible*, *Oui*) ont un contour doré alors qu'ils ne sont pas sélectionnés, utilisant la même couleur que la sélection active (*Vie*). Correction : réserver le contour doré vif à la ligne sélectionnée et utiliser une teinte neutre/bleutée pour les valeurs actives.

11. 🟠 **HUD du jeu visible par transparence derrière le menu Pause** — Où : menu Pause (1280×720 et 1920×1080). Vu : `menu/05_pause.png` et `menu_1920/04_pause_1920.png` : l'encadré haut-gauche (*Village d'essai · H : plier / F2...*) et l'infobulle `E Se rendre` restent visibles sous le panneau sombre du menu Pause, et le sous-titre `Village d'essai · Jour 1, 08:14` touche presque le bord doré du cadre. Cause : `jeu/interface/menu_depart.gd:122` cache certains éléments HUD mais pas la boîte d'aide en haut à gauche ni les étiquettes d'action. Correction : masquer tous les panneaux HUD/prompts quand le menu Pause est ouvert et ajouter 6 px de marge sous le sous-titre.

12. 🟠 **Créateur de personnage : moitié droite vide et touche de validation incohérente** — Où : *Création du héros*. Vu : `menu_crea_intro/01_apres_intro.png` : l'onglet *Corps* n'a que 4 lignes, laissant la moitié inférieure du cadre droit vide ; le pied de page indique `E valider` alors que tous les autres menus utilisent `Entrée valider`. Correction : répartir plus d'options ou réduire la hauteur du cadre droit, et accepter `Entrée` comme `E` pour valider.

13. 🟢 **Bouton « Réglages » bien pensé mais curseurs − / + un peu étroits** — Où : *Réglages*. Vu : `04_reglages_page1.png` et `02_reglages_1920.png` : le panneau *Aperçu* à droite (avec l'image de Valcreux qui zoome en direct et l'exemple de texte) est très clair et utile ; les petits boutons `-` et `+` sont un peu fins à cliquer à la souris.

14. 🟢 **Mise à l'échelle 1920×1080 propre mais sans gain d'espace** — Où : tous les écrans en 1920×1080. Vu : `menu_1920/01_accueil_1920.png`, `02_reglages_1920.png` : rien n'est flou ni cassé, et le zoom caméra s'adapte intelligemment (`1/4` en 1080p contre `2/3` en 720p), mais les mêmes grands cadres vides persistent.

15. 🟢 **Fuites mineures de ressources à la fermeture** — Où : sortie du jeu. Vu dans tous les `sortie.txt` : `WARNING: 4 ObjectDB instances were leaked at exit` / `ERROR: 2 à 6 resources still in use at exit`.

---

## Note sur 10

**3,5 / 10** — Le système *Réglages* (avec aperçu en direct) et le *Créateur de héros* ont de bonnes bases, mais le premier contact au lancement est raté : un écran titre étouffé par un immense cadre noir plein de vide et de mentions « développement », et surtout un bug bloquant rendant les emplacements de *Nouvelle partie* et *Sauvegarder* totalement invisibles.

---

## Les 3 choses à changer d'abord

1. **Corriger l'affichage des cartes de sauvegarde** dans `Nouvelle partie` et `Sauvegarder` (`menu_depart.gd:799-813`) pour qu'elles redeviennent visibles.
2. **Remplacer le grand cadre noir du menu principal** par un vrai écran titre composé (décor vivant visible + petit bloc de boutons net, sans textes de debug en façade).
3. **Corriger les 2 `SCRIPT ERROR` d'entrée de jeu** (`monde.gd:186` et `reglages.gd:201`) et ajouter une ambiance sonore/musicale continue jusqu'au créateur de personnage.

---

## 3 directions pour le menu principal

### Direction A — « La Place du Village » (chaleureuse, façon *Stardew Valley*)
- **Fond et ambiance** : vraie scène animée en pixel art net (Valcreux au lever du soleil, ciel doré qui défile, oiseaux, cheminée qui fume), sans aucun cadre noir couvrant l'écran.
- **Place des boutons** : grand titre *ODYSSEY* en bois/or centré dans le tiers haut, et 4 petits boutons compacts alignés horizontalement (ou en colonne serrée) dans le tiers bas ; un discret bouton « Dev » en bas à droite.
- **Animation et son** : feuilles qui tombent doucement, lumière chaude des fenêtres qui vacille, thème principal en fondu doux + carillon léger au survol/clic.

### Direction B — « La Croisée des Chemins » (aventure, façon *Chrono Trigger* / *Octopath*)
- **Fond et ambiance** : vue panoramique sombre et bleutée de nuit sur la rivière et le pont de Valcreux, avec le héros assis près d'un feu de camp à gauche de l'écran.
- **Place des boutons** : titre *ODYSSEY* ancré en haut à droite, et liste verticale épurée (sans gros cadre, juste un trait doré sous le choix actif) calée sur le côté droit.
- **Animation et son** : flammes et braises du feu qui montent, reflets animés sur l'eau de la rivière, crépitement discret du feu mêlé au thème musical.

### Direction C — « Le Grimoire du Voyageur » (épure RPG, façon *Sea of Stars* / *Eastward*)
- **Fond et ambiance** : ciel nocturne étoilé avec la fissure lumineuse de l'intro qui pulse très doucement au loin au-dessus des collines en silhouette.
- **Place des boutons** : titre centré au-dessus d'un petit panneau parchemin/ardoise étroit (30 % de largeur max) centré en bas, ne cachant jamais le ciel ni l'horizon.
- **Animation et son** : étoiles scintillantes et légère brise dans les herbes au premier plan, sons cristallins doux à chaque changement de choix et transition en fondu vers le jeu.
