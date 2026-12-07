# Rapports de test d'Odyssey

**C'est ici que tu écris tes rapports après avoir testé le jeu.**
- Ajoute un nouveau rapport **en haut** (avec la date), écris librement.
- Je réponds sous chaque point (💬 = ta phrase, → = ma réponse), puis je range les décisions dans `FEUILLE_DE_ROUTE.md`.
- Légende : ✅ fait · 🔨 en cours · ⬜ prévu (avec la version)

---

## ✏️ PROCHAIN RAPPORT (écris ici)

- (vide : écris ton prochain rapport ici)

---

## Rapport du 2026-12-07 (ton texte corrigé, et mes réponses)

💬 « La création du héros dans le mode test n'est pas très recherchée : l'interaction se fait sur une porte. Elle devrait au moins être à l'intérieur, sur autre chose. »
→ 🔨 Décidé : un **miroir** dans l'Atelier (un vrai intérieur). Et dans le jeu, un **menu du héros à onglets** pour changer l'équipement, la tenue et voir ses pouvoirs.

💬 « Pas de menu de pause, retour au menu jusqu'à aujourd'hui. »
→ 🔨 En cours (agent sauvegarde) : **Échap** = menu pause (Reprendre, Sauvegarder, Journal, Réglages, Retour au menu principal).

💬 « Les PNJ doivent réagir à la météo : rentrer, se cacher, en parler (pour la v1). » / « La météo marche, même si elle n'affecte ni les PNJ ni l'environnement. »
→ 🔨 Pour l'instant, seuls les villageois qui se **promènent** rentrent (on le voit surtout au bac à sable météo, avec Pia) : à Valcreux il y en a peu, donc ça ne se voit presque pas. Décidé : **certains** rentrent (les rues se vident un peu), les autres **en parlent**, **changent d'allure** (ils courent, mettent un capuchon) et **le monde change** (flaques après la pluie, arbres et herbes qui bougent au vent, oiseaux qui se cachent).

💬 « Je ne peux toujours pas tester le système de choix de réponses, c'est une base du jeu. »
→ 🔨 En cours (agent dialogues) : choix de réponses + liens avec les personnages, au bac à sable puis à Valcreux.

💬 « La musique n'est pas mal, ça marche. »
→ ✅ Merci !

💬 « Il n'y a pas d'animation pour l'eau possible ? » / « Pas d'animation de vent, d'herbes. »
→ 🔨 Décidé : **eau animée** (courant, reflets) et **herbes qui s'écartent** au passage du héros. Le vent dans les arbres vient avec la météo.

💬 « Très bien, les animaux qui s'envolent quand on s'approche ; il devrait y en avoir plus, surtout dans les forêts. Ça a du potentiel. »
→ ⬜ Noté : plus d'oiseaux, papillons, lucioles, surtout en forêt (avec les zones du Bois des Murmures).

💬 « On devrait pouvoir marcher sur des objets, sinon ce sont des obstacles. C'est pas mieux ? »
→ 🔨 Décidé : **petits objets = on passe** (fleurs, pots, outils, petites caisses), **gros = obstacle** (charrettes, tonneaux, tas de bois, puits, étals).

💬 « Dans la boutique : l'image de la pièce (coût), en rouge si on n'a pas assez. Le prix en premier (sous le nom), puis les avantages, puis la description. Savoir le nombre maximum par case (?/?). »
→ 🔨 Décidé. Maximum **selon l'objet** (comme Minecraft) : 99 pour les petits objets, 20 pour les potions, 1 pour les armes et armures ; affiché « 12/99 ».

💬 « La mission du test : après avoir donné le pain, elle nous demande de dire à la vendeuse qu'elle a aimé le pain. C'est inutile d'en faire une étape : on peut le faire, mais ça ne doit pas être marqué dans le jeu, ce sont des détails. Avoir ce genre de quête dans le journal, visible à tout moment, dans un menu, sinon on serait obligé de faire des allers-retours. »
→ 🔨 D'accord : la quête se **termine en donnant le pain** ; parler ensuite à la vendeuse reste possible (petit bonus d'amitié) mais n'est **pas une étape**. Le journal (J) est visible à tout moment, et il sera aussi un onglet du menu du héros.

💬 (bible) « Je voulais des lettres, plus simples à comprendre ; ce système n'appartient pas à Solo Leveling, c'est ce que tu crois ? »
→ Tu as raison : les rangs en lettres viennent des notes d'école, beaucoup de jeux et de mangas les utilisent. Décidé : **E, D, C, B, A, S**, avec un « **+** » possible (ex. B+), et des rangs **au-dessus du S**.

---

## Rapport du 2026-12-06, soir (ton texte, orthographe corrigée, et mes réponses)

### Organisation
💬 « Corrige mon orthographe après avoir lu. »
→ ✅ Fait (tes phrases ci-dessous sont corrigées ; le sens est inchangé).

💬 « Je ne vois aucun texte de ta part sur ce que je dois tester : sans doute que les tokens se sont épuisés avant la fin d'une étape. Si tu peux connaître le pourcentage de tokens restants, prépare ta "veille" à partir d'un certain pourcentage, pour que je sache ce que tu as fait et ce qui n'est pas terminé. »
→ Je ne peux **pas** connaître le pourcentage de tokens restants. Alors je fais mieux : la feuille de route a maintenant une partie **« 📍 REPRISE »** tout en haut, que je mets à jour **à chaque étape** (pas seulement à la fin). Si je m'arrête d'un coup, tu y trouves toujours : ce qui est fait et enregistré, ce qui est en cours (et par quel agent), ce qui reste, et quoi tester.

### Touches et bac à sable (« Scénario F1 »)
💬 « F1 (avancer le temps) passe sur F12, et F1 devient le jeu (aujourd'hui sur F3). F2 ne change pas, mais il devrait n'y avoir qu'un seul bac à sable : on marche et on accède au test suivant, comme quand on change de village (distances courtes, il ne sert qu'au développement). Ou est-ce mieux pour toi d'avoir des bacs à sable séparés pour les agents ? Ou tout séparé, mais relié sur F2 ? Comme tu veux, le mieux pour la performance. »
→ ⬜ Je choisis **la 3e solution** : chaque fonction garde **son propre petit bac à sable** (les agents travaillent en même temps sans se gêner, et chaque carte reste petite et rapide), et **F2 ouvre un « village d'essai »** central. De là, on **marche** vers chaque bac à sable par des sorties (Arène, Horaires, Scènes animées, Créateur, Ombres, Sac et coffres...), comme entre deux villages, avec des panneaux. Touches : **F1 = le jeu**, **F2 = village d'essai**, **F12 = +2 heures**. Je le fais dès que l'agent du sac a fini (il touche aux mêmes fichiers).

### Bugs et défauts
💬 « Quand je parle à un PNJ, l'affichage (le cadre noir au bord doré) a un bug. Peut-être parce qu'un agent travaillait dessus. J'en reparlerai s'il persiste, sinon je filmerai. »
→ 🔨 Un agent **cherche ce bug** maintenant : il photographie la boîte image par image pendant que le texte s'écrit, à toutes les tailles de texte et tous les zooms. Si on ne le trouve pas, une petite vidéo de toi aidera beaucoup.

💬 « Les cœurs sont trop petits, l'or aussi. Garde une cohérence des tailles dans le jeu. »
→ 🔨 En cours : cœurs et pièces plus grands, et une **règle d'échelle commune** pour toute l'interface (avec un test).

💬 « Dans le créateur, le personnage tourne en boucle dans l'aperçu : il doit rester fixe, et on le tourne à la main. »
→ 🔨 En cours.

💬 « Après "Aléatoire", je n'ai pas pu annuler ni revenir en arrière. »
→ 🔨 En cours : un bouton **Annuler** (plusieurs pas en arrière) et Ctrl+Z.

### Ce que tu as aimé
💬 « L'animation du ciel marche sans bugs, même si elle est simple. Continue comme ça. »
→ Merci, c'est noté.

💬 « Les zooms de caméra et les émotes au-dessus des PNJ : j'aime. On peut les améliorer et les mettre plus souvent : montrer qu'un PNJ a peur de quelque chose, ou repérer facilement le PNJ à qui parler pour une mission. Cette fonction a du potentiel : développe-la, inspire-toi d'un jeu qui le fait bien. »
→ ⬜ Oui ! Je m'inspire de **Stardew Valley** et de **Pokémon** (bulles d'émotion), et des **marqueurs de quête** des RPG (comme le « ! » doré au-dessus d'un PNJ qui a une mission) :
- un « ! » doré au-dessus d'un PNJ qui a une mission pour toi, un « ? » quand tu dois lui rendre compte ;
- des émotions naturelles pendant la journée : 💧 (peur, inquiétude), ♪ (il chante en travaillant), 💢 (colère), … (gêne), 💤 (sommeil), ♥ (affection) ;
- des réactions à tes actions (un PNJ surpris si tu cours près de lui, content si tu lui rends service).
Je le prépare au bac à sable.

💬 « Le menu de création est bien, assez personnalisable. Prévois plus de choix plus tard si possible ; pour une v1, il a l'air bien. »
→ ✅ Noté : plus de choix après la v1.

### Tes remarques dans le rapport précédent (réponses)
- 💬 Les petits services : « pas trop souvent, sinon ça dérange ; mais s'il y a un vrai intérêt derrière (récompense, relation qui se développe, missions débloquées...) ». → ✅ Noté : peu de services, et chacun a un intérêt (récompense, amitié, mission).
- 💬 « Le nombre de PNJ dehors doit changer selon l'heure, surtout dans les grandes villes, qui auront des choses à faire et à voir tous les quelques pas. » → ✅ Noté pour les villes (Hautegarde) : foule le jour, rues calmes la nuit, vie nocturne près des tavernes.
- 💬 « Les zones d'exploration doivent être placées sur ces chemins. » → ✅ Noté dans `docs/plans/DISTANCES.md` : les zones de route sont aussi des zones d'exploration (secrets, ruines, petites Brèches).
- 💬 Animaux : « OK. Variés selon le village, la ville, la région, la maison. Télécharge le maximum d'objets possible, même si on ne les utilise pas tous maintenant : il faut un vrai monde vivant. » → ✅ Animaux faits (poules, coq, moutons, chat, moineaux). ⬜ Je lance un agent qui télécharge un grand stock d'objets et de décors LPC libres, rangés par type (village, ville, ferme, forêt, intérieur...).
- 💬 Ombres : « Sans ça, le jeu ressemble à un simple dessin : élément essentiel que tu n'as pas pris en compte dès le début, dommage. » → Tu as raison, c'était un oubli. ✅ Elles sont maintenant dans tout Valcreux.
- 💬 Moderne : « La seule condition était que les packs gratuits suffisent ; tu m'as fait comprendre que non, donc on laisse. Je me trompe ? » → Tu ne te trompes pas. ✅ Décidé (dialogue du 2026-12-06) : **on reste médiéval-fantasy**, pas d'essai.

---

## Rapport du 2026-12-06 (après la nuit de travail en autonomie)

### Ressenti général 
💬 Le monde tient compte des erreurs passées et de tes demandes. Les routes sont plus naturelles, le pont aussi, les maisons et l'animation du moulin sont réussies. À ce rythme, on progressera plus vite, surtout si on teste d'abord les fonctions les plus complexes.
→ Merci ! C'est le but : on règle les fonctions difficiles une fois au bac à sable, et les nouvelles cartes deviennent rapides et sans problème.

### Questions et réponses

**1. Parler aux PNJ : on ne peut que lire. Quand arrive la vraie interaction ?**
→ ⬜ **Version 0.2.** Ce n'est pas un oubli : la boîte de dialogue sait déjà afficher des choix (le « Dormir ? Oui / Non »).
- Chaque PNJ important aura 2 choix de réponse.
- Il y aura de petits services (« Tu peux porter ça à Odile ? »). #* Pas trop souvent, sinon ça peux deranger, mais si il y a un vrai truc derrire, recopence caque, ou ça pexu developpeur la relation avec le personage, puis debloquer des missions, etc...
- Les répliques changeront selon l'heure et ce que tu as fait. #*Frequantations des pnj, quantité, dois étre diferé selon l'heure, surtout dans les grandes villes, qui auron des choses à faire et voir à chaque quelque pas.

- Les dialogues profonds (jusqu'à 6 choix) viendront plus tard, comme décidé.

**2. Les villages sont trop proches, les sorties trop proches. C'est fait exprès ?**
→ Non, c'est une vraie erreur de ma part. Chaque zone fait 40 × 30 cases, et en courant on la traverse en quelques secondes.
- ⬜ Je vais écrire `docs/plans/DISTANCES.md` : l'échelle du monde, avec le temps de marche entre chaque lieu.
  - Valcreux → Crypte : la lisière + 2 zones de forêt.
  - Valcreux → Hautegarde : la Vieille Route en 4 ou 5 zones, avec un relais, environ 4 à 5 minutes à pied.
  - Chaque ville plus loin. #* Justement, les zones de exploirations doivent étre places sur ces chemins, etc.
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
→ ⬜ Oui. Les **animaux** (poules, chats, oiseaux, plus tard d'autres) auront de petites animations et se promèneront dans leur enclos. Je cherche les dessins LPC d'animaux. #*Ok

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
- Variés, et selon la le village, ville, region, maison etc, télécharge le max d'objets possible, je te l'ai dit, méme si on ne vas pas tous utiliser maintenant, il faut un vrai monde vif.

**11. Les panneaux de direction ne servent à rien.**
→ ⬜ Ils montreront la vraie direction, par exemple « ↑ La Lisière · → Champs et moulin · ← Chez Aldren ». Le texte sera calculé d'après les vraies sorties de la carte, donc il ne pourra pas être faux.

**12. Les maisons, arbres et objets n'ont pas d'ombre, qui pourrait changer avec l'heure ?**
→ ⬜ Oui, c'est faisable, et ce sera très joli : #* sans ça le jeu on dirais juste un dessin, element essentiel que tu n'as pas tenu en compte dés le debut, dommage.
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
→ Si tu veux quand même essayer le moderne, je peux faire un petit essai dans un bac à sable à part, pour que tu compares en vrai. Dis-le-moi. La seul condition étais de si les ressources des packs gratuits sont suffissantes pour réaliser ce jeu, tu m'as fait comprendre que non, donc on laisse, je me trompe?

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
#* Ok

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
