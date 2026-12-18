# Chasse aux bugs : Grand menu (`Tab`) — 2026-12-18

Zone vérifiée : `jeu/interface/grand_menu.gd`, `jeu/interface/fenetre_inventaire.gd`, `jeu/interface/fenetre_stats.gd`, `jeu/interface/journal_quetes.gd`, `jeu/interface/fenetre_carte.gd`, `jeu/personnages/heros.gd`, `jeu/personnages/apparence.gd`.

1. 🔴 **Casque et armure équipés invisibles (menu Héros et carte) + chapeau non masqué**
   - **Où** : [apparence.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/personnages/apparence.gd#L191-L192)
   - **Ce qui est faux** : Quand on équipe un casque ou une armure, ni le casque ni l'armure ne s'affichent sur le héros (ni dans le menu Héros ni sur la carte), et le casque ne cache donc pas le chapeau du héros. Seule l'arme est dessinée (et uniquement si `Reglages.affichage["arme"] == "toujours"` sur la carte).
   - **Preuve** : `apparence.gd:191` : `if _arme_visible(): # L'arme portée (les habits et armures ne se voient pas).` suivi uniquement de `_ajouter_calques_arme(Equipement.dossier_arme())`.
   - **Correction proposée** : Ajouter les calques visuels du casque et de l'armure dans `apparence.gd:mettre_a_jour_equipement()` et masquer le calque chapeau du héros lorsqu'un casque est équipé.

2. 🔴 **Échec de test : un élément du menu Héros bouge d'1 pixel au survol/sélection d'un objet**
   - **Où** : [fenetre_inventaire.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/fenetre_inventaire.gd#L704-L722) / [test_menu_heros.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/tests/test_menu_heros.gd#L154-L165)
   - **Ce qui est faux** : Lorsqu'on passe d'une case vide du sac à une case contenant un objet (`["sac", 0]`), `cases_equip[0]` perd 1 px de hauteur (`48x58` → `48x57`) et `cases_points[0]` remonte d'1 px (`y=291` → `y=290`), car `_touches()` passe d'une chaîne vide `""` (1 ligne) à 2 lignes d'aide.
   - **Preuve** : `outils\tests_court.bat test_menu_heros` → `ÉCHEC test_rien_ne_bouge_rien_n_est_cache` (`tests/resultats.txt:6-7`).
   - **Correction proposée** : Fixer `message.custom_minimum_size.y` à la hauteur de 2 lignes dans `fenetre_inventaire.gd` pour éviter tout saut de mise en page.

3. 🟠 **`Tab` ferme le grand menu au lieu de faire tourner les onglets (écart avec le guide)**
   - **Où** : [grand_menu.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/grand_menu.gd#L48-L54)
   - **Ce qui est faux** : Appuyer sur `Tab` quand le grand menu est ouvert ferme le menu au lieu de passer à l'onglet suivant ; seul `Maj+Tab` fait tourner les onglets (et il y a 4 onglets `["Héros", "Système", "Journal", "Carte"]`, pas 3). Note : c'est un choix intentionnel récent testé par `test_grand_menu.gd:42` (`test_onglets_et_tab_ferme`), mais en contradiction avec le guide de la zone.
   - **Preuve** : `grand_menu.gd:48-54` (`if event.shift_pressed: suivant(...) else: fenetre.fermer()`).
   - **Correction proposée** : Trancher entre garder `Tab = fermer` (et mettre à jour le guide) ou faire tourner les onglets sur `Tab` dans `GrandMenu.touche()`.

4. 🟢 **Raccourci `Maj+Tab` absent des textes d'aide en bas des onglets**
   - **Où** : [fenetre_inventaire.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/fenetre_inventaire.gd#L275), [fenetre_stats.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/fenetre_stats.gd#L276), [journal_quetes.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/journal_quetes.gd#L149), [fenetre_carte.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/fenetre_carte.gd#L85)
   - **Ce qui est faux** : Les pieds de page indiquent `Tab : fermer`, mais aucun n'informe le joueur que `Maj+Tab` permet de changer d'onglet au clavier.
   - **Preuve** : `fenetre_stats.gd:276` (`"E : valider · Tab : fermer"`), `fenetre_carte.gd:85` (`"← → : choisir  ·  M ou Tab : fermer"`).
   - **Correction proposée** : Ajouter `Maj+Tab : onglet` dans le pied de page des onglets tant que `Tab` sert à fermer.

5. 🟢 **`FenetreStats._input` ignore `InputEventAction` et `InputEventJoypadMotion`**
   - **Où** : [fenetre_stats.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/fenetre_stats.gd#L467)
   - **Ce qui est faux** : Contrairement à `FenetreInventaire` et `JournalQuetes`, l'onglet Système filtre uniquement `InputEventKey` et `InputEventJoypadButton`, ce qui bloque la navigation au stick analogique et aux actions synthétiques.
   - **Preuve** : `fenetre_stats.gd:467` vs `fenetre_inventaire.gd:1260` et `journal_quetes.gd:555`.
   - **Correction proposée** : Accepter `InputEventJoypadMotion` et `InputEventAction` dans la garde de `fenetre_stats.gd:467`.

6. 🟢 **Points de stats en attente perdus silencieusement en changeant d'onglet depuis « Système »**
   - **Où** : [fenetre_stats.gd](file:///C:/Users/Sanogo/Desktop/Workspace/Projects/Odyssey/jeu/interface/fenetre_stats.gd#L446-L455)
   - **Ce qui est faux** : Si le joueur répartit des points dans l'onglet « Système » sans cliquer sur « Valider » puis clique sur un autre onglet (ou appuie sur `I`/`J`/`M`/`Maj+Tab`), `GrandMenu.aller()` appelle `fermer()` et annule les points en attente sans avertissement.
   - **Preuve** : `fenetre_stats.gd:446` (`# Ferme la fenêtre (les points en attente non validés sont oubliés)`).
   - **Correction proposée** : Valider automatiquement ou afficher une confirmation avant de quitter l'onglet Système s'il reste des points en attente.
