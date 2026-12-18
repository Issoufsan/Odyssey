# ⏳ File d'attente des tâches de Gemini (17/12, demande d'Issouf : « mettre en attente des tâches pour ne rien oublier »)

Claude lance la suivante dès qu'une place se libère (le plus de tâches à la fois, jamais deux sur le même fichier, UNE seule qui lance les tests du jeu).
Une tâche lancée passe en « 🔨 en cours », une tâche finie et vérifiée est retirée (elle est alors dans git et la REPRISE).

## 🔨 En cours
- (18/12 11 h 30) Chasse aux bugs, zone Intérieur ; plan pour ranger les bacs à sable (docs/BACS_A_SABLE.md) ; pont du village un pixel plus haut (#36, valcreux.gd + test)

## ⏭️ À lancer (dans l'ordre)
1. **Chasse aux bugs, zones restantes** (une à la fois, tests) : Intérieur, Grand menu (Tab), Sauvegarde et son donjon ; puis Combat, Compagnons, Boutique.
2. **Agrandir Valcreux** : tâches 1 et 2 FAITES (84 × 64, maisons sur toute la hauteur, village rempli de plantes et de décor : règle d'Issouf « on doit sentir que le village n'est pas vide »). RESTE : tâche 3 pont #36, 4 sorties aller ET retour (retours des champs et de la route encore aux anciennes coordonnées), 5 sortie ouest vers la forêt, 6 fonctions testées (pousser, porter), 7 finitions (coins d'herbe clairsemés en bas, deux bouts de clôture isolés près du ruisseau en bas à gauche). Comparer chaque étape à la maquette du plan A (site des choix, `valcreux_plan`).
5. **Relecture du ch1** : FAITE et corrigée (18/12). Reste : renommer les monstres aussi dans `histoire.json` si une mission les cite.
6. **Drive** : reporter les textes du ch1 dans le Doc de l'histoire (Gemini prépare, Haiku colle).
7. **Maquettes à faire** : personnages plus « manga » (Jin, Lysa, Sept : étape 11) ; insigne de maîtrise, nouveaux modèles (pas urgent, après la v0.2).
8. **Site Équipe** : l'avertissement « lien de téléchargement » reste (le serveur lit le code `<a download>` de `secours()` dans `outils/equipe_modele.html`) : le retirer du modèle en ligne, ou déclarer la capacité `downloads`.
9. **Mini-jeu « pousser »** au bac à sable, après le choix d'Issouf sur la maquette.
10. **Zoom de la caméra** dans le jeu, après le choix d'Issouf sur la maquette.
