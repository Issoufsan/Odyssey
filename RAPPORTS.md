# Rapports de test d'Odyssey

**C'est ici que tu écris tes rapports après avoir testé le jeu.**
- Ajoute un nouveau rapport **en haut** (avec la date), écris librement.
- Je réponds sous chaque point (💬 = ta phrase, → = ma réponse), puis je range les décisions dans `FEUILLE_DE_ROUTE.md`.
- Légende : ✅ fait · 🔨 en cours · ⬜ prévu (avec la version)

---

## ✏️ PROCHAIN RAPPORT (écris ici)

-

---

## Rapport du 2026-12-06 (après la nuit de travail en autonomie)

### Ressenti général
💬 Le monde tient compte des erreurs passées et de tes demandes. Les routes sont plus naturelles, le pont aussi, les maisons et l'animation du moulin sont réussies. À ce rythme, on progressera plus vite, surtout si on teste d'abord les fonctions les plus complexes.
→ Merci ! C'est le but : on règle les fonctions difficiles une fois au bac à sable, et les nouvelles cartes deviennent rapides et sans problème.

### Questions et réponses

**1. Parler aux PNJ : on ne peut que lire. Quand arrive la vraie interaction ?**
→ ⬜ **Version 0.2.** Ce n'est pas un oubli : la boîte de dialogue sait déjà afficher des choix (le « Dormir ? Oui / Non »).
- Chaque PNJ important aura 2 choix de réponse.
- Il y aura de petits services (« Tu peux porter ça à Odile ? »).
- Les répliques changeront selon l'heure et ce que tu as fait.
- Les dialogues profonds (jusqu'à 6 choix) viendront plus tard, comme décidé.

**2. Les villages sont trop proches, les sorties trop proches. C'est fait exprès ?**
→ Non, c'est une vraie erreur de ma part. Chaque zone fait 40 × 30 cases, et en courant on la traverse en quelques secondes.
- ⬜ Je vais écrire `plans/DISTANCES.md` : l'échelle du monde, avec le temps de marche entre chaque lieu.
  - Valcreux → Crypte : la lisière + 2 zones de forêt.
  - Valcreux → Hautegarde : la Vieille Route en 4 ou 5 zones, avec un relais, environ 4 à 5 minutes à pied.
  - Chaque ville plus loin.
- ⬜ Les sorties seront éloignées de l'entrée des villages, et les zones de route auront des choses à voir pour ne pas être ennuyeuses (ruines, campements, petits secrets, rencontres).
- C'est mis à jour dans les petites versions de la feuille de route.

**3. Les monnaies : pièces au début, gemmes au chapitre 1 ou 2, points de compétence… il faut ajouter un truc, tu me suggères ?**
→ Je te propose **les Éclats** (ils existent déjà dans l'histoire).
- Ce sont des fragments de lumière qu'on récupère dans les Brèches et sur les monstres.
- Ils servent à **améliorer les objets**, un peu comme les enchantements de Minecraft.
- **Le lien avec l'histoire** : on peut aussi les **absorber**, ce qui donne de la puissance tout de suite. Mais ça remplit la jauge cachée de **Faim** (voir la bible : les yeux qui changent, les PNJ qui ont peur).
- Le joueur doit donc choisir : améliorer son équipement, ou devenir plus fort en risquant sa part d'humanité.
- Donc 4 ressources : pièces (achats), gemmes (objets rares, chapitre 1 ou 2), points de compétence (le Système), Éclats (amélioration / absorption).

**4. Les PNJ arrêtés qui se tournent vers nous ne reprennent pas leur position.**
→ 🔨 En cours de correction : ils reprendront leur direction de départ.

**5. Diminuer la vitesse des PNJ.**
→ 🔨 En cours : ils marcheront plus lentement que le héros.

**6. Les PNJ qui rentrent dans une maison se téléportent.**
→ 🔨 En cours : ils marchent jusqu'à la porte, la porte s'ouvre, puis ils entrent en fondu. Ils sortent de la même façon.

**7. Les PNJ se déplacent trop, ils devraient s'arrêter par moments (comme Pokémon).**
→ 🔨 En cours : des pauses de quelques secondes, et ils regardent autour d'eux.

**8. Les poules ne bougent pas : pas d'animation (marcher, picorer, battre des ailes) ?**
→ ⬜ Oui. Les **animaux** (poules, chats, oiseaux, plus tard d'autres) auront de petites animations et se promèneront dans leur enclos. Je cherche les dessins LPC d'animaux.

**9. On ne peut rien ramasser.**
→ ⬜ **Version 0.2**, c'est essentiel.
- Il y aura le sac, et on pourra ramasser des objets.
- On pourra ouvrir les **coffres et les bibliothèques** : un inventaire s'ouvre, et on y prend des livres ou des objets. C'est inspiré de Minecraft, comme tu l'as demandé.

**10. Les lampes dehors : emplacements pas cohérents, pas organisés.**
→ ⬜ Je vais les réorganiser avec une règle simple :
- le long de la route principale, à intervalle régulier ;
- devant l'auberge, la forge, la chapelle et sur la place ;
- aucune au milieu de nulle part ;
- des torches seulement aux bâtiments de travail.

**11. Les panneaux de direction ne servent à rien.**
→ ⬜ Ils montreront la vraie direction, par exemple « ↑ La Lisière · → Champs et moulin · ← Chez Aldren ». Le texte sera calculé d'après les vraies sorties de la carte, donc il ne pourra pas être faux.

**12. Les maisons, arbres et objets n'ont pas d'ombre, qui pourrait changer avec l'heure ?**
→ ⬜ Oui, c'est faisable, et ce sera très joli :
- une ombre douce sous chaque maison, arbre et objet haut ;
- elle est longue et penchée le matin et le soir, courte à midi ;
- elle est très légère la nuit (avec la lune).
- J'essaie d'abord au bac à sable.

**13. Les vraies animations (vidéos de jeux du genre) : c'est possible ?**
→ Oui, c'est ce qu'on a commencé avec les scènes animées (F5). On pourra aller beaucoup plus loin : animations de portes, d'objets, de personnages, d'effets.

**14. Sauter des obstacles ? (ou le personnage le faisait tout seul ?)**
→ Dans Pokémon, ce sont les **rebords** : on saute automatiquement en marchant vers eux, et seulement dans un sens. ⬜ On en mettra sur les routes et en forêt (version 0.3, le Bois des Murmures). C'est aussi pratique pour faire des raccourcis à sens unique.

**15. Changer la taille du texte, surtout des dialogues (pour maintenant).**
→ 🔨 En cours : un réglage petit / normal / grand / très grand. Le « normal » sera plus grand qu'aujourd'hui.

**16. Médiéval ou moderne (comme Pokémon HeartGold) ? Si le moderne a autant de ressources, on bascule après la v1.**
→ **Mon avis : on reste médiéval-fantasy.** Je te remets en question là-dessus, comme tu me l'as demandé :
- **Les ressources** :
  - Nos dessins (LPC) sont le plus grand ensemble gratuit et cohérent pour ce style, et il est surtout **médiéval** : personnages, armures, armes, maisons, donjons.
  - En moderne, les beaux packs gratuits sont rares et dans un autre style. Les dessins de Pokémon appartiennent à Nintendo : on ne peut pas les utiliser.
- **L'histoire** : les Brèches, les Primordiaux, les guildes, les épées et les armures… Tout est pensé pour la fantasy. En moderne, il faudrait réécrire la bible.
- **Le travail** : tout refaire (cartes, personnages, objets) prendrait des semaines, pour revenir au même point.
- **Le compromis** : on peut avoir le **confort** des jeux modernes en version fantasy :
  - le **temple de soin** à la place de l'hôpital, avec une prêtresse qui soigne ;
  - une **glacière** ou un **garde-manger** à la place du frigo ;
  - des boutiques bien rangées, une auberge-relais.
→ Si tu veux quand même essayer le moderne, je peux faire un petit essai dans un bac à sable à part, pour que tu compares en vrai. Dis-le-moi.

**17. Combat : voir le nom, la barre de vie et le niveau des ennemis et alliés, comme Pokémon.**
→ ⬜ Oui (version 0.3). L'écran de combat aura, pour chaque combattant, son nom, son niveau, une barre de vie qui descend en douceur, et ses effets (poison, etc.).

**18. Les créatures auront des éléments d'attaque, comme Pokémon (forces et faiblesses).**
→ ⬜ Oui. Je propose **7 éléments, un par Primordial** (ça colle à l'histoire), avec un tableau de forces et faiblesses. Je l'écris dans la bible, et tu pourras le modifier.

**19. Des animaux de compagnie qui suivent le héros et participent au combat (familiers).**
→ ⬜ Bonne idée, et ça colle aux **Vargs** de l'histoire. Ce n'est pas dans la v1 : on le fera après les compagnons humains.

**20. Les panneaux quand les cartes seront grandes. Il n'y a pas de carte dans Pokémon ? C'est plus immersif ?**
→ En fait, Pokémon a une carte : la « Carte de la ville », puis le PokéGear dans HeartGold. Mais elle ne montre que les villes et les routes, pas où on est exactement dans la forêt.
- Je propose la même chose : des **panneaux partout** (qui montrent les vraies directions), et une **carte du monde en parchemin** reçue à la Guilde (c'est déjà prévu à l'inscription).
- Elle montre les villes et les routes découvertes, et elle se remplit quand on explore.

### Tes décisions (rangées dans la feuille de route)
- ✅ **3 cœurs** au début, qui augmentent ensuite, + des **armures** (comme Minecraft). Il y aura plusieurs classes d'armures, avec des bonus (attaque, vitesse…).
- ✅ **La liste de toutes les missions** du jeu, avec leurs détails et leur nombre : dans le **journal de quêtes** (« 12 / 40 découvertes »).
- ✅ **Plusieurs sauvegardes** (parties) dans le menu principal.
- ✅ **Coffres et bibliothèques** avec un inventaire où l'on prend des objets (comme Minecraft) : **pour la v1, maintenant**.
- ✅ **Améliorer les objets**, inspiré de Minecraft : avec les Éclats (voir la question 3).
- ✅ **La version 1 doit être un vrai jeu fini**, comme si on pouvait le publier : le prologue et le chapitre 1 complets, avec toutes les fonctions principales, bien faits et détaillés. Les petites versions sont mises à jour en conséquence.
- ✅ **Le bac à sable** deviendra un **village d'entraînement** rempli de fonctions à tester :
  - une arène de combat ;
  - des coffres ;
  - des villageois avec horaires ;
  - les ombres, le Système en version simple, etc.
  Ce n'est pas le jeu, il sert à voir et à repérer les bugs.
- ✅ **Le Système** : j'ai la liberté. Une version simple ira bientôt au bac à sable, pour ton rapport.
- ✅ **Le combat** : on repart de ce qui marchait dans l'ancienne version, et on l'améliore au bac à sable.
