# Résumé du 18 décembre

## 1. La version 0.2 commence
- La version 0.1 est validée (version stable 0.1.32).
- Nouvel ordre de la route : ranger les bacs à sable, corriger le plein écran Linux, puis finir d'agrandir Valcreux.

## 2. Le jeu
- **Valcreux** : village agrandi et rempli (maisons, plantes, jardins, moutons, chat), pont du village remonté d'un pixel, sorties et retours mis à jour, autel de la chapelle accessible.
- **Boutique de Tessa** : ouverte dans l'échoppe de Valcreux avec un comptoir raccordé, et elle ne s'ouvre plus par erreur après un dialogue fermé.
- **Énigme de caisses** : ajoutée à Valcreux avec un coffre et des objets à pousser ou porter (affichage et bords de mare corrigés).
- **Sauvegarde** : la touche F8 n'écrase plus la partie en cours et l'autel n'est noté que si l'on sauvegarde.
- **Combat** : se cacher dans les herbes, guetteur, article du monstre, message de fuite et heure de réapparition corrigés.
- **Compagnons** : ne sont plus figés après « Au revoir » ou Échap, et jamais plus de 2 ne suivent en même temps.
- **Scènes** : le dialogue se ferme si on coupe la scène, plus d'orage par-dessus, caméra qui glisse sans décalage.
- **Sons** : volume bloqué entre 0 et 100 %, pas de météo en combat, fondu du juke-box et musiques trouvées dans le jeu exporté.
- **Menus et atelier** : onglet Héros sans saut d'un pixel, points de stats gardés entre les onglets, Tab ferme le grand menu, Échap quitte l'atelier (avec monstres médiévaux et 5 nouveaux éléments).
- **Plein écran Linux** : modes de secours ajoutés avec une ligne dans le journal du jeu pour voir quel mode fonctionne.

## 3. La chasse aux bugs
- Toutes les zones de la version 0.1 ont été fouillées (12 rapports : émotes, atelier, boutique, combat, compagnons, grand menu, intérieur, météo, pousser/porter, sauvegarde, scènes, sons et musique).
- Tous les vrais bugs trouvés ont été corrigés avec un test chacun (les anciens bacs à sable qui vont disparaître ont été laissés de côté).

## 4. Les maquettes du chapitre 1
- **Déjà en ligne** sur [le site des choix](https://claude.ai/artifact/4feq7MSCFqXJjTCBcxVCqP) : carte complète du chapitre 1, Hautegarde et la Guilde, Pierrelune, Relais, Forêt calme, Terres Basses, Crypte, Puits aux Rats, routes, personnages, lieux et donjons.
- **À venir** : les boss, les armes, les monstres de Gorn et de la Brèche, 6 mini-jeux, 5 scènes manga, la forge d'Ulric, la Basilique, les auberges et 2 écrans de la Guilde.

## 5. Ce qui t'attend
- Faire tes choix sur [le site des choix](https://claude.ai/artifact/4feq7MSCFqXJjTCBcxVCqP).
- Répondre à 3 questions :
  - Peut-on effacer les anciens bacs à sable et les touches F3-F10 ?
  - Veux-tu que le casque et l'armure soient visibles sur le héros ?
  - Passe-t-on `acces.py` en version 0.2 maintenant ou à la fin de la pause des testeurs ?
- Tester le plein écran sur Ubuntu et regarder la ligne dans le journal du jeu.
