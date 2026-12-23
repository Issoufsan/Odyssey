VERDICT : VALIDÉ

| Demandé | Vu (image ou fichier) | Statut |
|---|---|---|
| Maquette A : La route de Valcreux à l'aube, voyageur + lanterne, oiseaux qui s'envolent, sans Continuer/Charger | `premier_a.png`, `premier_a_05.png` : ciel d'aube, route vers 5 maisons dans la brume, voyageur à la lanterne, 3 oiseaux animés, seulement Nouvelle partie / Réglages / Quitter / Développeur | ✅ |
| Maquette B : La maison d'Aldren la nuit, 1 fenêtre allumée, fumée, lucioles/feuilles, sans Continuer/Charger | `premier_b.png`, `premier_b_05.png` : nuit étoilée, 1 fenêtre dorée allumée, fumée de cheminée, lucioles, menu épuré | ✅ |
| Maquette C : La crypte endormie, ruines + racines, lueur verte qui bat, brume, forêt sombre | `premier_c.png`, `premier_c_05.png` : entrée de crypte avec racines vertes, lueur verte pulsante visible entre 01 et 05, brume et forêt sombre | ✅ |
| Planche « selon le lieu » : 4 images avec Continuer + lumière selon heure/météo | `lieu_valcreux.png` (matin), `lieu_champs.png` (soleil), `lieu_lisiere.png` (pluie), `lieu_feu.png` (feu de camp nuit) : menu avec Continuer/Charger, lumières et météo bien distinctes | ✅ |
| Style RDR2, pas de bords gris, pas de chevauchements, lumières fortes, texte lisible, rien dévoilé de Sept | Toutes les captures (`premier_a/b/c.png`, `lieu_*.png`) : premier plan sombre, sujets éclairés, texte net et lisible, aucun bord gris, aucun sous-titre inventé | ✅ |
| Fichiers `outils/maquettes_menu/` (sans casser a, b, c) et `outils/choix_menu_premier_2312.py` inscrit dans `fabriquer_choix.py` | `maquette_premier.gd` (étend `maquette_menu.gd`), scènes `premier_*.tscn` et `lieu_*.tscn` présentes sans toucher `a/b/c.tscn` ; `choix_menu_premier_2312.py` inscrit dans `fabriquer_choix.py` (lignes 2081, 2148, 2472-2473) | ✅ |

### Petits détails relevés (sans bloquer la validation)
- **Maquette A (`premier_a.png`)** : la ligne d'horizon entre l'herbe verte et les collines violettes est très droite.
- **Maquette B (`premier_b.png`)** : les feuilles qui tombent sont très discrètes face aux lucioles et à la fumée.
- **Place de Valcreux (`lieu_valcreux.png`)** : le titre `ODYSSEY` effleure le haut de l'arbre et du toit à gauche, mais reste parfaitement lisible grâce au contour noir.
- **Tests du projet (`outils\tests_court.bat`)** : `724 tests, 723 réussis, 1 échoué` (`test_fiches_comme_l_atelier` dans `test_combat_a_trois.gd`, sans lien avec les maquettes du menu).
- **Non vérifié** : le rendu HTML du site `outils/choix_site/` après exécution de `python outils/fabriquer_choix.py` (Python étant bloqué dans le bac à sable).
