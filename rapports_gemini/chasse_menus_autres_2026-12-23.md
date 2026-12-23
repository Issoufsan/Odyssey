# Chasse aux bugs : menus, réglages, pause et autres fenêtres (23/12/2026)

Analyse effectuée sans modifier le jeu ni `user://reglages.cfg`, via lecture du code et exécution de la scène de mesure [chasse_autres.tscn](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/outils/captures/chasse_autres.tscn) ([chasse_autres.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/outils/captures/chasse_autres.gd)) dans les 4 cas : `640x360` (`1280x720`) et `640x400` (`1280x800`), avec `Reglages.taille_texte` = `"normal"` puis `"tres_grand"`.

---

## Comparatif des polices et tailles finales (en pixels d'image logique)

Toutes les fenêtres utilisent la police par défaut de Godot (`FontFile` via `ThemeDB.fallback_font`), sauf le grand titre de `MenuDepart` qui utilise [PixelifySans.ttf](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/assets/polices/PixelifySans.ttf).

| Fenêtre | Élément | Police | `normal` | `tres_grand` | Remarque |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `menu_depart.gd` | Titre (`ODYSSEY`/`PAUSE`) | `PixelifySans.ttf` | 30 px | 43 px | Très gros |
| `menu_depart.gd` | Sous-titre | `FontFile` | 14 px | 20 px | |
| `menu_depart.gd` | Boutons / Réglages | `FontFile` | 18 px | **25 px** (→ **20 px** après Réglages) | **Démesuré** vs autres fenêtres |
| `menu_depart.gd` | Aide en bas | `FontFile` | 10 px | 11 px | Réduit auto pour tenir sur 1 ligne |
| `carte_partie.gd` | Nom du lieu | `FontFile` | 13 px | 18 px | |
| `carte_partie.gd` | Détails / Date / Pastille | `FontFile` | 9 px | 13 px | |
| `createur_personnage.gd` | Titre | `FontFile` | 18 px | **18 px** | **Ne suit pas `taille_texte`** |
| `createur_personnage.gd` | Boutons bas / Onglets+Catégories / Aide | `FontFile` | 12 / 11 / 9 px | **12 / 11 / 9 px** | **Ne suit pas `taille_texte`** |
| `fenetre_inventaire.gd` (Coffre) | Titre grille / Bulle nom / Message | `FontFile` | 10 / 13 / 9 px | 14 / 18 / 13 px | Cohérent |
| `fenetre_boutique.gd` | Prix sur cases | `FontFile` | 10 px | 14 px | |
| `fenetre_carte.gd` | Nom lieu / Touches & boutons | `FontFile` | 10 / 9 px | 14 / 13 px | Cohérent |
| `fenetre_voyage.gd` | Liste des bacs | `FontFile` | 13 px | 18 px | |
| `boite_dialogue.gd` | Nom & Texte / Triangle | `FontFile` | 15 / 13 px | 22 / 18 px | Répliques longues réduites jusqu'à 8 px min |
| `ecran_sommeil.gd` | Titre / Détail / Pied | `FontFile` | 25 / 15 / 11 px | 36 / 22 / 16 px | |
| `cadre_taches.gd` | Titre quête / Objectif | `FontFile` | 10 / 9 px | 14 / 13 px | Cohérent |

---

## Bugs prouvés (du plus grave au moins grave)

1. 🔴 **[menu_depart.gd:26-30](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/menu_depart.gd#L26-L30) — Texte des boutons démesuré et rétrécissement rémanent après visite de Réglages**
   - **Ce qu'on voit** : Les choix du menu principal, pause et réglages sont beaucoup plus gros que le reste du jeu (25 px en `tres_grand`, contre 13–14 px dans la carte, les tâches ou l'inventaire). Sur `Réglages` en `640x360` + `tres_grand`, seuls 2 réglages tiennent visibles dans le cadre. En outre, après avoir ouvert `Réglages`, revenir sur `principal` laisse les boutons rétrécis à 20 px au lieu de 25 px.
   - **Cas** : Tous les cas pour la taille excessive ; `640x360` et `640x400` en `tres_grand` pour le rétrécissement rémanent.
   - **Preuve** : Mesures `[MENU_DEPART principal] btn0=(FontFile,25) ajust=1.000` → `[MENU_DEPART reglages] ajust=0.796` → `[MENU_DEPART retour principal] ajust=0.796 btn0_font=20`, et capture [menu_reglages_640x360_tg.png](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/captures/chasse_autres/menu_reglages_640x360_tg.png).
   - **Cause** : `TAILLE_BOUTON := 14` (trop grand par rapport aux 8–10 du reste de l'interface) et `_ajustements_communs` ([menu_depart.gd:774-817](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/menu_depart.gd#L774-L817)) partage la même clé `taille_texte|ecran` entre la page `reglages` (élargie par l'aperçu) et `principal`.
   - **Correction** : Ramener `TAILLE_BOUTON` autour de `9`–`10` (et `TAILLE_TITRE` autour de `18`–`20`), et inclure l'état d'aperçu/page dans la clé de `_ajustements_communs`.

2. 🔴 **[createur_personnage.gd:79-93,103-173,204-207](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/createur_personnage.gd#L79-L93) — Mise en page figée en 640×360, aide décentrée, et polices insensibles à `taille_texte`**
   - **Ce qu'on voit** : En `640x400`, tout le créateur reste collé en haut avec 40 px vides en bas ; la ligne d'aide en bas est décalée vers la droite ; aucune police ne grandit avec `Reglages.taille_texte = "tres_grand"`.
   - **Cas** : `640x400` (bande vide), `tres_grand` (polices figées), tous cas (aide décentrée).
   - **Preuve** : Mesure `[CREATEUR] onglet_font=(FontFile,11) cat_font=11 btn_bas_font=12 aide_font=9 aide_rect=[P: (0.0, 342.0), S: (769.0, 23.0)]` (identique en `normal` et `tres_grand`), et capture [createur_640x400_tg.png](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/captures/chasse_autres/createur_640x400_tg.png).
   - **Cause** : Positions/tailles codées en dur pour 640×360 (`Vector2(16, 40)`, `Vector2(0, 342)`), `aide` sans `PRESET_BOTTOM_WIDE` ni `clip_text` (sa largeur réelle monte à 769 px, décalant son texte centré), et tailles de police passées en dur sans `Reglages.police()`.
   - **Correction** : Centrer le contenu dans un `CenterContainer`, ancrer `aide` avec `PRESET_BOTTOM_WIDE`, et utiliser `Reglages.police(...)` + `taille_texte_changee`.

3. 🔴 **[boite_dialogue.gd:104-110,384-386](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/boite_dialogue.gd#L104-L110) — Clic souris sur le texte ou le cadre bloqué (`MOUSE_FILTER_STOP`)**
   - **Ce qu'on voit** : Cliquer dans la zone de texte ou le cadre de la boîte de dialogue ne fait pas avancer la réplique.
   - **Cas** : Tous les cas (`640x360` et `640x400`, `normal` et `tres_grand`).
   - **Preuve** : Mesure `texte_mf=0` (`Control.MOUSE_FILTER_STOP`), alors que le clic gauche pour `avancer()` est écouté uniquement dans `_unhandled_input` ([boite_dialogue.gd:384-386](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/boite_dialogue.gd#L384-L386)).
   - **Cause** : `cadre`, `rangee`, `colonne` et `texte` (`RichTextLabel`) conservent `MOUSE_FILTER_STOP` par défaut et consomment le clic avant `_unhandled_input`.
   - **Correction** : Mettre `mouse_filter = Control.MOUSE_FILTER_IGNORE` sur `cadre`, `rangee`, `colonne` et `texte`.

4. 🟠 **[reglages.gd:135-153](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/systemes/reglages.gd#L135-L153) et [project.godot:39-40](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/project.godot#L39-L40) — Transition fenêtre ↔ plein écran et bords noirs**
   - **Ce qu'on voit** : Lors d'un changement de mode (ou au démarrage), `_appliquer_taille_image` lit `fenetre.size` avant que le système n'ait fini de redimensionner la fenêtre, et `scale_mode="integer"` génère des bandes noires dès que la taille de la fenêtre n'est pas un multiple entier de `content_scale_size`.
   - **Cas** : Passage fenêtre ↔ plein écran (`1280x720` / `1920x1080` ↔ `2560x1600` / `1920x1080`).
   - **Preuve** : Dans le premier run de `chasse_autres.gd`, `Reglages._ready()` a déclenché `appliquer.call_deferred()` qui a écrasé la fenêtre à `(2560, 1600)` après le `_ready()` de la scène ; dans [reglages.gd:149](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/systemes/reglages.gd#L149), `_appliquer_taille_image` est appelé immédiatement après `fenetre.mode = mode_demande`.
   - **Cause** : Absence de recalcul différé de `content_scale_size` après transition OS du mode fenêtre, combinée à `window/stretch/scale_mode="integer"` dans `project.godot`.
   - **Correction** : Appeler `_sur_taille_fenetre_changee.call_deferred()` après `appliquer()` et vérifier la couverture entière sur résolutions non multiples.

5. 🟠 **[menu_depart.gd:969-970](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/menu_depart.gd#L969-L970) — Aperçu du zoom décentré dans Réglages**
   - **Ce qu'on voit** : La vignette d'aperçu de Valcreux dans le panneau droit de `Réglages` zoome vers le bord gauche (`pivot.x = 0.0`) au lieu du centre.
   - **Cas** : `640x360` et `640x400`, `normal` et `tres_grand`.
   - **Preuve** : Mesures `[MENU_DEPART reglages] pivot=(0.0, 0.0) apercu_boite=(161.0, 96.0)` (`normal`) et `pivot=(0.0, 48.0)` (`tres_grand`), et capture [menu_reglages_640x360_tg.png](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/captures/chasse_autres/menu_reglages_640x360_tg.png).
   - **Cause** : `_maj_apercu()` calcule `_apercu_boite_carte.size * 0.5` pendant `_appliquer_tailles()` avant le calcul de largeur du conteneur.
   - **Correction** : Mettre à jour `_apercu_image.pivot_offset` dans un handler sur `_apercu_boite_carte.resized` (ou en `call_deferred`).

6. 🟠 **[fenetre_boutique.gd:82](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/fenetre_boutique.gd#L82) — Étiquette de prix décalée de 2 px hors de la case**
   - **Ce qu'on voit** : La ligne pièce + prix dépasse de 2 px au-dessus du bord supérieur de chaque case d'inventaire.
   - **Cas** : `640x360` et `640x400`, `normal` et `tres_grand`.
   - **Preuve** : Mesure `[BOUTIQUE] prix_rect=[P: (89.0, 74.0), S: (17.0, 20.0)] case0_rect=[P: (88.0, 76.0), S: (38.0, 38.0)]`.
   - **Cause** : `ligne.position = Vector2(1, -2)`.
   - **Correction** : Remplacer par `ligne.position = Vector2(2, 0)`.

7. 🟠 **[ecran_sommeil.gd:65-72,180-198](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/ecran_sommeil.gd#L65-L72) — Aucun contrôle à la souris dans l'écran de sommeil**
   - **Ce qu'on voit** : Cliquer ne permet ni de changer l'heure, ni de valider, ni de passer le ciel/rêve/résumé.
   - **Cas** : Tous les cas.
   - **Preuve** : `_input` ([ecran_sommeil.gd:180-181](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/ecran_sommeil.gd#L180-L181)) filtre et ignore les événements souris ; `fond` et `centre` ont `MOUSE_FILTER_STOP` par défaut.
   - **Cause** : Gestion uniquement clavier/manette implémentée.
   - **Correction** : Gérer le clic gauche pour avancer/valider et rendre `◄` / `►` cliquables.

8. 🟢 **[fenetre_carte.gd:66-99](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/fenetre_carte.gd#L66-L99) — Pas d'écoute de `Reglages.taille_texte_changee`**
   - **Ce qu'on voit** : Contrairement aux autres fenêtres, `FenetreCarte` ne recalcule pas ses polices ni `_figer_taille_plaque()` si `taille_texte` change pendant qu'elle est ouverte.
   - **Cas** : Changement dynamique de `taille_texte` carte ouverte.
   - **Preuve** : Lecture de `fenetre_carte.gd:66-99` (aucune connexion à `Reglages.taille_texte_changee`).
   - **Correction** : Connecter `Reglages.taille_texte_changee` à une fonction d'actualisation des tailles si besoin.
