# ⏳ File d'attente des tâches de Gemini (17/12, demande d'Issouf : « mettre en attente des tâches pour ne rien oublier »)

Claude lance la suivante dès qu'une place se libère (le plus de tâches à la fois, jamais deux sur le même fichier, UNE seule qui lance les tests du jeu).
Une tâche lancée passe en « 🔨 en cours », une tâche finie et vérifiée est retirée (elle est alors dans git et la REPRISE).

## 🔨 En cours
- Chasse aux bugs : Horaires des PNJ (rapport seulement, lance des tests)
- Bestiaire dans l'atelier ; lieux sur la route de l'histoire
- Site Équipe : l'avertissement du lien de téléchargement
- Maquettes : forêts denses, mini-jeu « pousser », zoom de la caméra, armes et objets du ch1, héros assis, son d'approche d'un PNJ (chacune son fichier `outils/choix_*_1712.py` ; Claude les branche dans `fabriquer_choix.py`)

## ⏭️ À lancer (dans l'ordre)
1. **Chasse aux bugs, zones restantes** (une à la fois, tests) : Intérieur, Grand menu (Tab), Sauvegarde et son donjon ; puis Combat, Compagnons, Boutique.
2. **Agrandir Valcreux** : les 7 tâches de `rapports_gemini/plan_agrandir_valcreux.md`, une à la fois (tests) ; la 1 (84 × 64, rues larges) part dès que la chasse en cours a fini ses tests. Comparer chaque étape à la maquette du plan A (site des choix, `valcreux_plan`).
5. **Relecture d'ensemble du ch1** : mêmes noms partout (bible, atelier, route), rien de contraire aux décisions ; liste des questions pour Issouf.
6. **Drive** : reporter les textes du ch1 dans le Doc de l'histoire (Gemini prépare, Haiku colle).
7. **Maquettes à faire** : personnages plus « manga » (Jin, Lysa, Sept : étape 11) ; insigne de maîtrise, nouveaux modèles (pas urgent, après la v0.2).
8. **Site Équipe** : l'avertissement « lien de téléchargement » reste (le serveur lit le code `<a download>` de `secours()` dans `outils/equipe_modele.html`) : le retirer du modèle en ligne, ou déclarer la capacité `downloads`.
9. **Mini-jeu « pousser »** au bac à sable, après le choix d'Issouf sur la maquette.
10. **Zoom de la caméra** dans le jeu, après le choix d'Issouf sur la maquette.
