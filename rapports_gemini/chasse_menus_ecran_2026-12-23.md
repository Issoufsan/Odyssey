# Chasse aux bugs — Plein écran, bords noirs, souris, menus (2026-12-23)

Outil de mesure utilisé : [chasse_ecran.tscn](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/outils/captures/chasse_ecran.tscn) / [chasse_ecran.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/outils/captures/chasse_ecran.gd) (sans modifier le jeu ni `user://reglages.cfg`).

---

1. 🔴 **[fenetre_stats.gd:675](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/fenetre_stats.gd#L675), [861-864](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/fenetre_stats.gd#L861-L864)**
   - **Ce qu'on voit** : Le menu Système s'agrandit quand on passe du héros à un compagnon ; en très grand texte, le cadre remonte par-dessus les onglets du haut et sort en bas de l'écran (aides clavier coupées).
   - **Dans quel cas** : `640×360` + `tres_grand` (et croissance de hauteur minimale dans tous les cas dès qu'il y a un compagnon).
   - **Preuve** :
     - `640×360 / tres_grand` héros : `rect=(4, 31, 632, 325)`, `min=(578, 310)`.
     - `640×360 / tres_grand` compagnon (`Lysa`) : `rect=(4, 15, 632, 357)`, `min=(578, 357)` ; `BandeOnglets=(161, 0, 318, 29)` chevauchée (`15 < 29`) et bas à `372 > 360` (labels pied à `y=348, h=16`).
   - **Cause** : `_bloc_points.visible = visible_comp` ajoute/retire une ligne entière à `cadre`, et `_process()` impose `cadre.size = zone.size - Vector2(8, 8)` sans passer par `GrandMenu.placer()` (qui réduit `scale` si `min > place`).
   - **Correction proposée** : Garder `_bloc_points` toujours dans la mise en page (ou utiliser `GrandMenu.placer(self, cadre)` au lieu de forcer `cadre.size` dans `_process()`).

2. 🔴 **[fenetre_carte.gd:199-203](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/fenetre_carte.gd#L199-L203)**
   - **Ce qu'on voit** : La note discrète en bas à droite (« Le reste se dessinera quand tu y iras. ») prend une hauteur aberrante et sort complètement hors de l'écran par le haut.
   - **Dans quel cas** : Tous les 4 cas (`640×400` et `640×360`, `normal` et `tres_grand`).
   - **Preuve** :
     - `640×400 / normal` : `note_pos=(396.0, -165.0) note_size=(212.0, 509.0)`.
     - `640×400 / tres_grand` : `note_pos=(427.0, -332.0) note_size=(181.0, 669.0)`.
     - `640×360 / normal` : `note_pos=(396.0, -205.0) note_size=(212.0, 509.0)`.
     - `640×360 / tres_grand` : `note_pos=(427.0, -372.0) note_size=(181.0, 669.0)`.
   - **Cause** : `_label_note` (`autowrap_mode = AUTOWRAP_WORD_SMART`) est mesuré avant que sa largeur finale soit stabilisée, et `reset_size()` garde l'ancienne hauteur calculée sur une largeur étroite, ce qui rend `taille.y - _label_note.size.y` très négatif.
   - **Correction proposée** : Réinitialiser `_label_note.size = Vector2(larg_note, 0)` avant `reset_size()` ou fixer `custom_minimum_size = Vector2(larg_note, 0)` et attendre le layout avant de calculer `position.y`.

3. 🔴 **[reglages.gd:88-106](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/systemes/reglages.gd#L88-L106), [project.godot:39](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/project.godot#L39)**
   - **Ce qu'on voit** : Bords noirs en plein écran et image logique réduite sous `640×360` sur un écran dont la résolution n'est pas un multiple exact du facteur choisi.
   - **Dans quel cas** : Plein écran sur l'écran 1 détecté (`3072×1728`).
   - **Preuve** : `[ecran1_plein_ecran] mode=3 win=(3072, 1728) content_scale=(614, 345) ech=5 rendu=(3070, 1725) diff=(2, 3) vp=(614.0, 345.0)`.
   - **Cause** : `facteur_image` autorise le facteur supérieur (`5` au lieu de `4` car `3072/640 = 4.8 > 4.5` et `614 >= 640*0.94`), puis `taille_image` fait une division entière (`3072/5=614`, `1728/5=345`) ; avec `scale_mode="integer"`, `614×5=3070` et `345×5=1725` laissent `2×3 px` noirs et rétrécissent la vue sous `640×360`.
   - **Correction proposée** : Ne pas descendre sous `BASE_INTERFACE` (`640×360`) dans `facteur_image` (`vue_haut >= base`) ou ajuster `scale_mode` quand la division entière laisse un reste.

4. 🟠 **[combat.gd:40-41](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/combat/combat.gd#L40-L41), [319](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/combat/combat.gd#L319), [337](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/combat/combat.gd#L337), [383](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/combat/combat.gd#L383)**
   - **Ce qu'on voit** : Bande noire de `40 px` en bas de l'écran pendant les combats sur l'écran `16:10` (`2560×1600`).
   - **Dans quel cas** : `640×400` (plein écran sur portable `2560×1600`), toutes tailles de texte.
   - **Preuve** : `LARGEUR := 640.0` et `HAUTEUR := 360.0` sont codés en dur ; `interface.size`, `voile.size`, `texte_voile.size` et le fond du combat ne couvrent que `0..360` en hauteur sur un viewport de `400 px`.
   - **Correction proposée** : Lire `get_viewport().get_visible_rect().size` pour dimensionner `interface`, `voile`, `texte_voile` et le sol/voile du décor.

5. 🟠 **[createur_personnage.gd:206-209](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/createur_personnage.gd#L206-L209)**
   - **Ce qu'on voit** : Le texte d'aide en bas du créateur de personnage déborde largement à droite (et en bas sur `640×360`).
   - **Dans quel cas** : Tous les 4 cas (`640×400` et `640×360`, `normal` et `tres_grand`), particulièrement en `tres_grand`.
   - **Preuve** : `!! HORS_ECRAN [CreateurPersonnage/@Label@2457] rect=[P: (0.0, 342.0), S: (769.0, 23.0)] vp=(640.0, 360.0)` (`769 > 640` en largeur, `342+23 = 365 > 360` en hauteur).
   - **Cause** : `aide` utilise `Reglages.police(9)` sans `autowrap_mode` ni réduction de police si la largeur dépasse `640` (contrairement à `MenuDepart._poser_tailles`).
   - **Correction proposée** : Réduire la taille de police de `aide` jusqu'à tenir dans `ecran.x - 8` (comme `MenuDepart`), ou activer le retour à la ligne et ancrer en bas de l'écran.

6. 🟠 **[menu_depart.gd:29-31](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/menu_depart.gd#L29-L31), [787-790](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/menu_depart.gd#L787-L790)**
   - **Ce qu'on voit** : Texte des menus démesuré en `tres_grand`, obligeant à faire défiler presque toutes les pages (même `Son` déborde de 2 px) et élargissant la page `Réglages` jusqu'au bord de l'écran.
   - **Dans quel cas** : `640×360` (et `640×400`) + `tres_grand`.
   - **Preuve** : En `640×360 / tres_grand` : `TAILLE_BOUTON=14` → `25 px`, `TAILLE_TITRE=24` → `43 px` ; `principal` (`liste_h=392 > scroll_h=205`), `reglages` (`liste_h=360 > scroll_h=169`, `cadre.size.x=635`), `affichage` (`306 > 176`), `son` (`178 > 176`).
   - **Cause** : `_appliquer_tailles()` ne réduit `ajustement` que si `besoin.x > place.x` (« pas de réduction verticale ! ») et les tailles de base (`14` et `24`) multipliées par `1.8` dépassent l'écran `640×360`.
   - **Correction proposée** : Baisser les constantes `TAILLE_BOUTON` / `TAILLE_TITRE` ou plafonner `FACTEURS_TEXTE["tres_grand"]` pour les menus.

7. 🟢 **[reglages.gd:143](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/systemes/reglages.gd#L143)**
   - **Ce qu'on voit** : En plein écran de secours (sans bordure), la fenêtre est déplacée en `(0, 0)` (écran principal) même si le jeu était sur le 2e écran.
   - **Dans quel cas** : Multi-écrans quand `MODE_FULLSCREEN` et `MODE_EXCLUSIVE_FULLSCREEN` sont refusés.
   - **Preuve** : `fenetre.position = Vector2i.ZERO` alors que l'écran 1 a `usable.position = (515, 0)`.
   - **Cause** : Position codée en dur à `Vector2i.ZERO` au lieu de `DisplayServer.screen_get_position(fenetre.current_screen)`.
   - **Correction proposée** : Remplacer `Vector2i.ZERO` par `DisplayServer.screen_get_position(fenetre.current_screen)`.

8. 🟢 **[reglages.gd:74](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/systemes/reglages.gd#L74)**
   - **Ce qu'on voit** : Déplacer la fenêtre d'un écran à un autre sans changer sa taille ne recalcule pas `ajuster_fenetre()` ni `content_scale_size`.
   - **Dans quel cas** : Multi-écrans en mode fenêtré.
   - **Preuve** : Dans `chasse_ecran.gd`, passer `w.current_screen = 1` en mode fenêtré laisse `win=(1920, 1080)` (calculé pour l'écran 0) sans déclencher `_sur_taille_fenetre_changee`.
   - **Cause** : Seul le signal `size_changed` est connecté, pas un changement de `current_screen`.
   - **Correction proposée** : Surveiller `current_screen` (ou réagir à `NOTIFICATION_WM_WINDOW_ENTER` / déplacement) pour rappeler `ajuster_fenetre()` si besoin.

---

### Pas vérifié / Risques restants
- **Souris en plein écran** : Aucun décalage de coordonnées souris ou `mouse_filter` bloquant n'a été reproduit dans les tests automatiques de `chasse_ecran.gd` (les menus testés utilisent des `Button` natifs ou `get_global_transform()`). Le ressenti d'Issouf (« la souris ne marche pas bien quand on appuie sur des choses en plein écran ») peut venir de clics réels sur `ScrollContainer` / `CurseurCrans` / `Combat` ou d'un décalage lié au DPI Windows (`dpi=192`, `scale=1.0`) non testable sans interaction souris physique.
- `FenetreBoutique`, `FenetreVoyage`, `JukeBox` et `JournalQuetes` avec quêtes remplies n'ont pas été mesurés dans `chasse_ecran.gd`.
