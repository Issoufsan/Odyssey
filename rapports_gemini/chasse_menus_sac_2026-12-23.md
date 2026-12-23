# Chasse aux bugs — Grand menu (Tab : Héros, Système, Journal)

Date : 2026-12-23
Zone inspectée : `jeu/interface/grand_menu.gd`, `fenetre_inventaire.gd`, `fenetre_stats.gd`, `journal_quetes.gd`, `cadre_liste.gd`, `style_menu.gd`
Cas testés (sonde `outils/captures/chasse_sac.tscn`) : `640x400` et `640x360`, texte `normal` et `tres_grand`, avec Héros, Lysa, Sept, Jin (absent) et invité.

---

### 1. 🔴 `fenetre_stats.gd:675` et `fenetre_stats.gd:863-866` — La fenêtre Système change de taille et de place selon le personnage et déborde de l'écran
- **Ce qu'on voit** : En passant du Héros à un compagnon (Lysa, Sept ou Jin), la fenêtre Système grandit brutalement vers le haut (chevauche la bande d'onglets) et déborde en bas de l'écran (bordure basse et ligne d'aide coupées).
- **Dans quel cas** : `640x360`, texte `tres_grand` (et différence de hauteur minimale déjà présente en `640x400`, `tres_grand`).
- **Preuve** :
  - Mesures Godot :
    - Héros : `cadre=[P: (4.0, 31.0), S: (632.0, 325.0)]`, `min=(578.0, 312.0)`, `hors_bas=false`, `chev_bande=false`.
    - Lysa / Sept / Jin : `cadre=[P: (4.0, 15.0), S: (632.0, 357.0)]`, `min=(578.0, 357.0)`, `hors_bas=true` (dépasse `360` de `12 px`), `chev_bande=true` (`y=15 < bande.end.y=29`).
  - Photo : `captures/chasse_sac/sys_640x360_tres_grand_Lysa.png`.
- **Cause** : `_remplir_ligne_points` (`fenetre_stats.gd:675`) cache `_bloc_points` (`visible = false`) pour le héros et l'affiche pour les compagnons, faisant passer `min.y` de `312` à `357` px ; et `_process` (`fenetre_stats.gd:863-866`) force `cadre.size = (zone.size - Vector2(8, 8)).floor()` sans `GrandMenu.placer()` (pas de mise à l'échelle si le contenu dépasse la zone libre).
- **Correction proposée** : Garder `_bloc_points` toujours visible à hauteur fixe (avec `modulate.a = 0.0` pour le héros) et placer/réduire `cadre` via `GrandMenu.placer(self, cadre)`.

---

### 2. 🟠 `fenetre_inventaire.gd:31` et `fenetre_inventaire.gd:774-782` — L'onglet Héros est réduit à 95,6 % en `640x360` + `tres_grand`
- **Ce qu'on voit** : L'ensemble du cadre Héros est rétréci (`scale = 0.955882`), ce qui casse l'alignement entier des pixels et bordures.
- **Dans quel cas** : `640x360`, texte `tres_grand` (Héros et compagnons).
- **Preuve** : Mesure Godot (`HEROS_SEPT [640x360|tres_grand] cadre=[P: (4.0, 31.0), S: (631.8383, 325.0)] scale=(0.955882, 0.955882) min=(623.0, 340.0)`), photo `captures/chasse_sac/heros_640x360_tres_grand.png`.
- **Cause** : `HAUTEUR_HEROS := 302` (`fenetre_inventaire.gd:31`) ajouté aux marges du cadre (18 px) et à la hauteur de `bulle` donne `min.y = 340 px`, supérieur à `zone_libre.y - 8 = 325 px`, déclenchant la réduction dans `GrandMenu.placer()` (`grand_menu.gd:132`).
- **Correction proposée** : Adapter `HAUTEUR_HEROS` et le `custom_minimum_size.y` de `bulle` à la hauteur disponible sous la bande d'onglets en `tres_grand`.

---

### 3. 🟠 `fenetre_stats.gd:221` et `fenetre_stats.gd:659` — Survoler une stat à la souris depuis la zone Équipe ou Points ne la surligne pas
- **Ce qu'on voit** : Si le curseur clavier est sur `Équipe` ou `Points`, passer la souris sur une carte de statistique change silencieusement l'explication en bas mais la carte survolée ne s'allume pas.
- **Dans quel cas** : Tous écrans (`640x400`, `640x360`), toutes tailles de texte.
- **Preuve** : Mesure Godot (`SYS [640x400|normal] hover_stat_depuis_equipe: choix=2 zone_clavier=equipe` et `SYS [640x360|tres_grand] hover_stat_depuis_equipe: choix=2 zone_clavier=equipe`).
- **Cause** : `p.mouse_entered` (`fenetre_stats.gd:221`) met à jour `choix = i` et appelle `remplir()` sans passer `_zone_clavier` à `"stats"`, alors que `choisie` (`fenetre_stats.gd:659`) exige `_zone_clavier == "stats"`.
- **Correction proposée** : Mettre `_zone_clavier = "stats"` dans le signal `mouse_entered` de `_ligne_stat`.

---

### 4. 🟢 `fenetre_stats.gd:106-152` — `FenetreStats` ne suit pas `Reglages.taille_texte_changee`
- **Ce qu'on voit** : Si `Reglages.taille_texte` change pendant que la fenêtre Système est ouverte, la taille des polices reste figée.
- **Dans quel cas** : Changement dynamique de `Reglages.taille_texte` (`normal` → `tres_grand`).
- **Preuve** : Mesure Godot (`SYS DYNAMIQUE taille_texte: font_avant=13 font_apres=13 (identique=true)`).
- **Cause** : Contrairement à `FenetreInventaire` et `JournalQuetes`, `FenetreStats` ne connecte pas `Reglages.taille_texte_changee` et n'a pas de méthode `appliquer_taille()`.
- **Correction proposée** : Extraire `appliquer_taille()` dans `FenetreStats` et la connecter à `Reglages.taille_texte_changee`.

---

### 5. 🟢 `grand_menu.gd:103-112` (`fenetre_stats.gd:111`, `fenetre_inventaire.gd:127`, `journal_quetes.gd:103`) — Saut de la fenêtre à la 2e image à cause de `call_deferred`
- **Ce qu'on voit** : À l'ouverture d'un onglet, `BandeOnglets` n'existe pas encore à la 1re image ; la fenêtre se place d'abord en haut (`y=4`) puis saute vers le bas (`y=24` ou `y=31`) à l'image suivante.
- **Dans quel cas** : Tous écrans, toutes tailles de texte.
- **Preuve** : Lecture du code (`ajouter_bande.call_deferred` dans les trois `_ready()`, alors que `zone_libre()` à `grand_menu.gd:117-123` vérifie `get_node_or_null("BandeOnglets")`).
- **Cause** : L'ajout différé de `BandeOnglets` laisse `zone_libre()` retourner `haut = 0.0` lors de la première frame.
- **Correction proposée** : Appeler `GrandMenu.ajouter_bande(self, ...)` directement dans `_ready()` juste après `add_child(fond)` (et déplacer `bande` au-dessus de `fond` si besoin).

---

### 6. 🟢 `fenetre_inventaire.gd:1354-1367` — Cliquer sur un onglet pendant la lecture d'un livre ferme le livre au lieu de changer d'onglet
- **Ce qu'on voit** : Dans l'onglet Héros, si une page de livre est ouverte, cliquer sur `Système`, `Journal` ou `Carte` ferme seulement le livre.
- **Dans quel cas** : Onglet Héros avec un livre ouvert (`lecture_ouverte == true`), tous écrans.
- **Preuve** : Lecture du code (`fenetre_inventaire.gd:1354-1365` intercepte tout `InputEventMouseButton` pressé pour fermer le livre et appelle `set_input_as_handled()` avant `GrandMenu.sur_la_bande()` à la ligne `1367`).
- **Cause** : Le test `if lecture_ouverte:` est placé avant `if GrandMenu.sur_la_bande(self, event.position):`.
- **Correction proposée** : Tester `GrandMenu.sur_la_bande(self, event.position)` avant `if lecture_ouverte:` dans `_input`.

---

### 7. 🟢 `journal_quetes.gd:488-491` — `JournalQuetes` ne passe pas par `GrandMenu.placer()`
- **Ce qu'on voit** : Si le contenu du journal venait à dépasser la zone libre (comme dans `FenetreStats`), il déborderait sans être réduit.
- **Dans quel cas** : `640x360`, texte `tres_grand` (risque structurel ; actuellement `min=(292.0, 139.0)` tient dans `325 px`).
- **Preuve** : Lecture du code (`journal_quetes.gd:488-491`) et mesure Godot (`JOURNAL_LIENS [640x360|tres_grand] cadre=[P: (4.0, 31.0), S: (632.0, 325.0)] min=(292.0, 139.0)`).
- **Cause** : `JournalQuetes._process` calcule `cadre.size` manuellement au lieu d'appeler `GrandMenu.placer(self, cadre)`.
- **Correction proposée** : Remplacer le calcul manuel de `JournalQuetes._process` par `GrandMenu.placer(self, cadre)`.
