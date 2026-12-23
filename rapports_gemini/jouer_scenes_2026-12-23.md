# Rapport de jeu — Scènes animées (23/12/2026)

Parties jouées et analysées :
- `scene_sept` et `scene_sept_fin` (bac à sable « l'éveil de Sept »)
- `histoire_debut`, `scene_ouverture` et `scene_ouverture_suite` (nouvelle partie : ouverture + réveil à Valcreux)

---

## Points relevés (du plus grave au moins grave)

1. 🔴 **Erreurs `SCRIPT ERROR` au démarrage de l'ouverture** — `scene_ouverture` (`sortie.txt`) : deux erreurs GDScript (`Monde._allumer_eclairages` avec `data.tree` nul et `Reglages.facteur_camera` sur instance nulle) quand `Horloge.regler` ou `zoom` s'exécute hors de l'arbre ou pendant `choisir_look`.
   - Cause : `jeu/scenes/scenes_histoire.gd:31` (`Horloge.regler`) et `jeu/scenes/cinematique.gd:307` (`_etape_zoom`).
   - Correction : vérifier `is_inside_tree()` dans `Monde._allumer_eclairages` et protéger `get_viewport()` dans `Reglages.facteur_camera`.

2. 🔴 **Prologue « ciel qui se fend » totalement muet côté bruitages** — `scene_ouverture` (`planche_01.jpg` im. 10-12, `planche_02.jpg` im. 1-10 ; `son.mp3` 0:06-0:22) : la fissure déchire le ciel, l'écran flashe en blanc et sept lumières tombent avec tremblement, mais on n'entend **que des grillons** (`11_Crickets_2_loop.ogg`) et une nappe calme. Aucun grondement, aucun craquement, aucun impact, aucune voix/souffle sur « Pardonnez-nous. ».
   - Cause : `jeu/scenes/cinematique.gd` n'a aucune étape `["son", ...]` / `["musique", ...]` et `jeu/scenes/scenes_histoire.gd:20-25` ne joue aucun effet sonore.
   - Correction : ajouter une étape `["son", ...]` dans `cinematique.gd` et déclencher grondement, craquement, éclat cristallin et souffle vocal sur la fissure.

3. 🔴 **Faux départ audio (musique du village + oiseaux) en plein écran noir** — `scene_ouverture` (`journal.txt` 5.6 s, `son.mp3` 0:04-0:05) et `scene_ouverture_suite` (`journal.txt` 4.6 s) : au lancement d'une nouvelle partie, `Town theme`, les oiseaux et la rivière démarrent pendant ~0,8 s sur écran noir avant d'être coupés brutalement par `Night Ambient 2` et les grillons.
   - Cause : `jeu/jeu.gd` charge Valcreux avant `ScenesHistoire.ouverture` (`jeu/scenes/scenes_histoire.gd:17`), qui règle `Horloge.regler(23.5)` seulement après le premier fondu de 0,8 s.
   - Correction : couper/muter la musique de Valcreux avant le prologue ou régler `Horloge.regler(23.5)` avant l'entrée dans la scène.

4. 🔴 **20 secondes de temps mort au début de l'éveil de Sept** — `scene_sept` (`planche_01.jpg` im. 7 à `planche_03.jpg` im. 1, soit de 5 s à 25 s) : la caméra glisse lentement vers Sept, revient sur le héros, le héros fait 3 pas, puis tout le monde reste figé avec des bulles `...` pendant que rien ne se passe.
   - Cause : `jeu/scenes/scenes_histoire.gd:65-79` enchaîne `attendre 1.2`, `camera_vers 4.5`, `attendre 2.0`, `camera_vers 1.5`, `camera_vers 1.8`, `attendre 1.0`, `emote 1.5`, `camera_vers 1.2`, `emote 1.5` l'un après l'autre.
   - Correction : fusionner le déplacement du héros et le mouvement de caméra dans un `ensemble`, et réduire les attentes à 0,4–0,8 s.

5. 🔴 **Sept « pivote » comme une planche rigide et se tourne de face d'un coup** — `scene_sept` (`planche_03.jpg` im. 1-3, 24-26 s) : alors qu'elle est allongée de dos, elle passe instantanément de dos à de face avant même de commencer à se redresser, puis tourne à 90° comme un sprite rigide.
   - Cause : `jeu/essai/bac_a_sable_scenes.gd:292-304` appelle `sept.apparence.arreter(Vector2i.DOWN)` avant le tween de `rotation` (`-PI/2` -> `0.0`).
   - Correction : garder la vue de côté/dos pendant le premier redressement et ne tourner vers le bas qu'une fois assise (ou utiliser une pose assise dédiée).

6. 🟠 **Boîte de dialogue sans portrait, très vide et qui masque le héros** — `scene_sept` (`planche_03.jpg` im. 9-12, `planche_04.jpg` im. 9-12, `planche_05.jpg` im. 1-12) : la boîte occupe le tiers bas de l'écran avec une seule ligne en haut à gauche, un grand vide noir dessous, aucun portrait pour `???` / `Sept`, et recouvre le héros.
   - Cause : `jeu/scenes/cinematique.gd:411` utilise `BoiteDialogue` sans portrait ni cadre adapté aux cinématiques.
   - Correction : ajouter un emplacement portrait à gauche dans `BoiteDialogue` et resserrer la hauteur de la boîte quand il n'y a qu'une ou deux lignes.

7. 🟠 **Zoom sur la gravure « VII » qui coupe Sept et le héros hors cadre** — `scene_sept` (`planche_04.jpg` im. 3-7, 37-41 s) : la caméra zoome sur le mur du haut (`zoom 1.5`), coupe le héros hors champ et coupe Sept au ras du bas de l'écran, puis reste immobile **2,8 s** sur un `VII` déjà visible depuis le début de la scène (`planche_02.jpg`).
   - Cause : `jeu/scenes/scenes_histoire.gd:96-97` (`camera_vers case_gravure` + `attendre 2.8`) et `jeu/essai/bac_a_sable_scenes.gd:173-187` (`Label` « VII » affiché dès le chargement).
   - Correction : viser un point entre Sept et le mur (`zoom 1.35`) pour garder les personnages dans le cadre et réduire l'attente à 0,6 s.

8. 🟠 **Bruitages d'émotes « cartoon / UI » trop forts dans une scène mystérieuse** — `scene_sept` (`journal.txt` 29.0 s et 35.6 s ; `son.mp3` 0:29 et 0:35) : `question_001.ogg` (-8 dB) et `bong_001.ogg` (-6 dB) claquent comme des sons de menu au milieu de la crypte, alors qu'il n'y a aucun son au réveil de Sept ni sur les cristaux.
   - Cause : `BulleEmote` joue ses sons par défaut sans variation selon la scène, et `cinematique.gd` ne gère pas les bruitages dédiés.
   - Correction : baisser/adoucir les sons de `BulleEmote` en cinématique et ajouter des bruitages d'ambiance (feuilles, cristal).

9. 🟠 **Héros toujours de dos, muet et passif** — `scene_sept` (`planche_02.jpg` à `planche_05.jpg`, 19 s à 58 s) : le héros reste figé strictement de dos pendant 40 secondes, ne réagit ni à la frayeur de Sept ni à sa question « Comment t'appelles-tu ? », puis la scène coupe au noir.
   - Cause : `jeu/scenes/scenes_histoire.gd:75-115` ne donne au héros qu'un `deplacer` et un `emote "..."`.
   - Correction : ajouter un léger mouvement/pas du héros quand Sept se lève et enchaîner la question finale sur la saisie du prénom.

10. 🟠 **Écran « Choix d'emplacement » vide visuellement à l'ouverture** — `histoire_debut` (`planche_01.jpg` im. 4-12) et `scene_ouverture` (`planche_01.jpg` im. 4-5) : après clic sur `Nouvelle partie`, seul le titre `Nouvelle partie : choisis un emplacement` s'affiche sans boutons visibles, puis `Enter` lance directement la sauvegarde (`✓ Partie sauvegardée`).
    - Cause : affichage/rafraîchissement des boutons d'emplacement dans `menu_depart.gd` (hors périmètre scènes).
    - Correction : vérifier pourquoi les boutons d'emplacement ne sont pas visibles à l'écran.

11. 🟠 **Réveil à « Valcreux, au matin. » peu lisible : héros déjà debout avec un « ! » sans raison** — `scene_ouverture_suite` (`planche_03.jpg` im. 5-9 et `04_matin.png`) : le fondu révèle le héros déjà debout devant sa porte, avec un `...` puis un `!` alors qu'aucun témoin ni événement n'est visible à l'écran, et la notification `✓ Partie sauvegardée` s'affiche par-dessus la fin de scène.
    - Cause : `jeu/jeu.gd:159` appelle `ScenesHistoire.ouverture("", choisir_look)` sans témoin, et `scenes_histoire.gd:40-41` garde l'emote finale.
    - Correction : passer un témoin PNJ à `ouverture()` ou retirer le `!` final s'il n'y a rien à regarder, et masquer la notif de sauvegarde pendant la cinématique.

12. 🟢 **Musique du matin lancée pendant l'écran noir** — `scene_ouverture_suite` (`journal.txt` 24.3 s, `son.mp3` 0:24) : `Town theme` et les oiseaux démarrent dès le clic sur `Commencer`, 2 secondes avant que l'image de Valcreux n'apparaisse.
    - Cause : `jeu/scenes/scenes_histoire.gd:31` règle l'heure à 7.0 avant `attendre 0.8` et `texte_ecran` 2.6 s.
    - Correction : lancer la musique du matin en fondu au moment du `fondu depuis_noir`.

13. 🟢 **Texte « Pardonnez-nous. » petit et noyé sur la fissure lumineuse** — `scene_ouverture` (`planche_02.jpg` im. 7-10) : la phrase est affichée en petit (`font_size 18`) directement sur la fissure blanche/violette très brillante.
    - Cause : `jeu/scenes/cinematique.gd:155` (`font_size 18`) et `jeu/scenes/scenes_histoire.gd:26` (pas d'assombrissement avant le texte).
    - Correction : grossir légèrement `texte` (`22–24 px`) ou assombrir légèrement le ciel derrière la phrase.

14. 🟢 **Gravure « VII » à l'aspect UI moderne sur mur pixel art** — `scene_sept` (`planche_02.jpg`, `04_matin` / `fin_apres.png`) : le `VII` ressemble à un texte d'interface (`Label` lissé avec contour noir) posé sur des briques pixel art.
    - Cause : `jeu/essai/bac_a_sable_scenes.gd:177-187`.
    - Correction : remplacer le `Label` par un petit sprite pixel art gravé dans la pierre.

---

## Note sur 10

- **L'éveil de Sept** : **4,5 / 10** — L'ambiance visuelle de la crypte (torches, cristaux, lit de feuilles) est jolie, mais le rythme est beaucoup trop lent (20 s de vide au début), l'animation de réveil est mécanique, le cadrage du `VII` coupe les personnages et le son manque d'âme.
- **Début d'une nouvelle partie (Ouverture)** : **4 / 10** — L'effet visuel du ciel qui se fend et des sept lumières est réussi, mais l'absence totale de bruitages d'impact, le faux départ audio du village, les `SCRIPT ERROR` et la transition plate vers Valcreux cassent l'immersion.

## Les 3 choses à changer d'abord

1. **Ajouter le pilotage du son dans `cinematique.gd`** (`["son", ...]` et `["musique", ...]`) et sonoriser d'urgence la fissure du ciel, les sept lumières et le réveil de Sept.
2. **Resserrer le rythme de `eveil_sept`** en parallélisant caméra + marche (`ensemble`) et en supprimant les attentes de 2–4 secondes sans action.
3. **Corriger les 2 `SCRIPT ERROR` de démarrage et le faux départ audio** dans `scenes_histoire.gd` / `monde.gd` / `reglages.gd`, puis ajouter un portrait dans `BoiteDialogue`.

---

## Nouveau découpage : L'éveil de Sept (seconde par seconde)

Faisable dès maintenant avec les étapes existantes de `cinematique.gd` (les dialogues actuels sont conservés à l'identique). Les étapes à créer sont signalées à part en fin de tableau.

| Temps | Caméra | Gestes & actions (étapes `cinematique.gd`) | Son (actuel / à créer) | Texte / Dialogue |
|---|---|---|---|---|
| 0.0 s | `zoom 1.2`, `camera_vers case_entree` | `fondu "vers_noir" 0.0`, `appeler sur_coucher`, `fondu "depuis_noir" 1.4` | *(à créer : `musique` crypte douce en fondu 1.5 s)* | — |
| 1.4 s – 3.9 s | `ensemble` : `camera_vers sept_nom 2.5` + `zoom 1.35 2.5` | `deplacer "heros" [case_approche] 72.0` (dans le même `ensemble`) | Pas du héros (`footstep03.ogg`) | — |
| 3.9 s – 5.1 s | Fixe sur l'alcôve (héros + Sept visibles) | `tourner "heros" sept_nom`, `emote "heros" "..." 1.1` | Ambiance crypte | — |
| 5.1 s – 6.2 s | Fixe sur Sept | `ensemble` : `flash Color(0.6, 0.95, 0.85, 0.35) 0.5` + `emote sept_nom "..." 1.0` | *(à créer : `son` éveil cristal / éther)* | — |
| 6.2 s – 7.6 s | Fixe sur Sept | `appeler sur_reveil` (sans tourner `Vector2i.DOWN` avant la fin du 1er redressement) | *(à créer : `son` froissement de feuilles)* | — |
| 7.6 s – 9.4 s | Fixe sur Sept | `tourner sept_nom "gauche"`, `attendre 0.4`, `tourner sept_nom "droite"`, `attendre 0.4`, `tourner sept_nom "bas"`, `emote sept_nom "?" 0.9` | Soupir / `?` discret | — |
| 9.4 s – ~15.0 s | Fixe (Sept + héros cadrés au-dessus de la boîte) | `dire "???"` | Blips doux *(à créer : portrait `???`)* | « ... Où suis-je ? » / « Ma tête... Tout est vide. Je ne me souviens même plus de mon nom... » |
| ~15.0 s – ~17.4 s | `ensemble` : `camera_vers` entre Sept et `case_gravure` (`1.4 s`) + `zoom 1.35 1.4` | `tourner sept_nom "droite"`, `emote sept_nom "!" 0.8` | *(à créer : `son` découverte douce)* | — |
| ~17.4 s – ~18.0 s | Fixe (Sept et « VII » tous deux visibles) | `attendre 0.6` | — | — |
| ~18.0 s – ~19.2 s | `ensemble` : `camera_vers sept_nom 1.1` + `zoom 1.25 1.1` | `tourner sept_nom "bas"` | — | — |
| ~19.2 s – ~25.0 s | Fixe sur Sept et le héros | `dire "???"` | *(à créer : portrait `???`)* | « Ce chiffre gravé dans la pierre : VII. » / « C'est tout ce qu'il reste près de moi... Alors je m'appellerai Sept. » |
| ~25.0 s – ~26.5 s | Fixe | `tourner sept_nom "heros"`, `tourner "heros" sept_nom`, `emote sept_nom "..." 0.9` | — | — |
| ~26.5 s – ~31.0 s | Fixe | `dire "Sept"` | *(à créer : portrait `Sept`)* | « Et toi... qui es-tu ? » / « Comment t'appelles-tu ? » |
| ~31.0 s – ~33.0 s | Fixe | `attendre 0.5`, `fondu "vers_noir" 1.4` | *(à créer : fondu musique avant saisie du prénom)* | — |

### Étapes à créer à part dans `cinematique.gd` (et `BoiteDialogue`)
1. `["son", nom_son, volume_db]` : jouer un bruitage ponctuel synchronisé (éveil cristal, froissement de feuilles, découverte).
2. `["musique", nom_piste, fondu_secondes]` : lancer ou changer la musique avec fondu sans attendre un changement de carte.
3. `["portrait", nom_portrait]` (ou paramètre dans `["dire", nom, lignes, portrait]`) : afficher le portrait du personnage dans la boîte de dialogue.
4. `["animer", qui, nom_anim]` : jouer une pose dédiée (allongée / assise) pour éviter le pivotement rigide à 90°.
