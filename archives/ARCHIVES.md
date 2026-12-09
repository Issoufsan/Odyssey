# Archives de la feuille de route d'Odyssey

Ce fichier garde ce qui est **ancien** (demandes traitées, vieilles décisions, conception de départ, historique). Je ne le relis que si besoin : la feuille de route reste courte (et ça économise des tokens).

---

## 💬 Anciennes demandes traitées

### Rangé le 2026-12-08 (après-midi)
> Écris une ligne ici (ou `#*` n'importe où). Claude répond dessous (→), puis la range : décisions → `docs/DECISIONS.md`, demandes finies → `archives/ARCHIVES.md`.
- "Je viens de créer Odyssey_Verif pour tester à côté de ta version plutôt que dedans, et je la range maintenant dans un dossier caché de Windows, hors de tes dossiers de projets." Aucun interet de la cacher, je ne vois juste pas l'utilité, tes tests ce font normalement sur odyssey de base.
- « Demander à Gemini de proposer des designs des persos (inspirés des mangas), les voir dans le bac à sable. »
  → ✅ En cours : Gemini a fait 3 allures pour Jin, Lysa et Sept (page Personnages du site des choix). Tes choix : **Jin A, Lysa C (capuche au ch. 1), Sept = mélange A + B** (Gemini prépare 2 mélanges). ⬜ Ensuite : Gemini propose d'autres persos, plus marqués manga, et les personnages choisis sont posés au **village d'essai (F2)** pour les voir bouger dans le jeu.
- « Tester le/les persos qui nous suivent (accompagnants). On aura un plus large choix d'interactions avec eux. »
- « Travailler sur le combat avec des accompagnants dès maintenant. »
- « Quand on démarre un combat accompagné, on peut choisir avec qui attaquer en premier. »
  → ✅ Noté, on les fait ensemble : un **bac à sable « Compagnons »** (un compagnon qui suit le héros, lui parler, lui donner un objet) puis le **combat à plusieurs** dans le nouvel écran (croix ZQSD, ordre des tours). ✅ Tes réponses : le **chef d'équipe** (choisi hors combat) attaque en premier ; au bac à sable : il suit, on lui parle, on lui donne un objet, on lui dit d'attendre. Son équipement : je propose un onglet **« Équipe »** dans le grand menu (Tab) (question dans le chat).
- ❯ Il manque des choses pour le site de choix que j'ai demandé, mais tu n'as
  pas faite. Et tu as oublié gemini, encore une fois, pourtant c'est très important.
  → Pardon pour Gemini : j'ai fait les maquettes seul. ✅ Il travaille maintenant sur les allures des personnages (page Personnages). Commenter sur le site : c'est possible sans rien construire (les commentaires de claude.ai, voir ma réponse dans le chat).

- « On avait dit que Odyssey_Stable est pour que je teste le jeu pendant que vous travaillez, mais tu n'appliques pas l'idée. Comment font les vrais devs ? »
  → Tu as raison : elle était bloquée à hier soir. Les studios font pareil que notre idée : les testeurs ne reçoivent qu'une version qui a passé **tous** les tests (« build stable »), mise à jour toute seule à chaque étape. ✅ Fait : `outils/mettre_a_jour_stable.sh` met `Odyssey_Stable` à jour seulement si les tests sont tous réussis ; c'est maintenant dans ma liste de vérification (point 7) et dans ma mémoire. ✅ Mise à jour ce matin (`3efbef53`). Le rendre 100 % automatique (après chaque enregistrement) a été refusé par la sécurité de Claude Code : tu peux l'autoriser si tu veux.
plusierus choix:
On cree 3 versions du jeu + les archives ( ou comment font les dev, pour étre mieux organise, moi je propose, tu peux me corriger) La version sur la quelle vous travaillez, la version sur la quelle moi je test les bugs, après que vous ellez fait vos testes sur votre version, puis la version du jeu, qui est validé et mise à jour utiniquement lors qu'on à realisé une grande étape (ex les versions du jeu 0.1 etc)
  → ✅ Ton idée est celle des studios (« dev / test / sortie »). Fait : `Odyssey` = travail, `Odyssey_Stable` = ton test, `../Odyssey_Versions/v0.1…` = versions validées (`outils/sortir_version.sh`, étiquette git), seulement quand tu décides d'une grande étape.


- « Le fichier commence à être long, à ranger. Tu as ignoré plusieurs fois cette ligne, pourquoi ? »
  → Pardon : je répondais aux nouvelles lignes et je sautais celle-là, car elle n'avait pas de réponse « → » à compléter. ✅ Rangé : les demandes finies sont dans `archives/ARCHIVES.md`, les étapes finies de la reprise aussi.
- ⬜ À coder (décidé) : **F = porter / poser** ; **Tab = grand menu** (la bulle) et **T = barre rapide** ; jauge d'**endurance** au choix (rond ou barre) ; combat : PM + attaque spéciale + plusieurs cibles + effets (avec le nouvel écran, à choisir sur le site des choix).

- Je te demande plsusieurs choses en meme temps, tu ne peux pas tous les faire, alors ou as tu gardé la liste des choses prevu et idées? je les vois pas ici? 
- IDEE et ameliorations pour plus tard ou lorsque vous étes en mode auto.
effects lummineux (ex: lampes qui s'allument et s'eteignent sur certains lieux, routes). Ameliorer les effects en general, en bac à sable d'abord bien sur.

### Rangé le 2026-12-08 (feuille de route)
ON AVAIT dit que le Odyssey_Stable, est pour que je test le jeu, pendent que vous travaillez sur le jeu, mais tu n'applique pas l'idée, tu fini des test, mais ils ne sont pas appliqués. Comment font les vrai dev de jeu? Car je ne sais pas si c'est la meilleur methode, surtout que tu l'oublie.
- le fichier commence à etre long, à ranger. #* tu as ignoré plusieurs fois cette ligne, pourquoi ?*
- 💬 **Planche « Choix d'Odyssey »** (2026-12-08) : avant de coder, des maquettes à choisir (menus, villages, maisons, objets, PNJ, écrans) ; une page par sujet ; choix passés gardés et marqués « ✅ Choisi le … » avec ta remarque ; plusieurs propositions (A, B, C) à mélanger ; vraies images du jeu quand c'est possible (en MODE AUTO, montrer seulement ce qui est déjà réalisé) ; tu peux commenter sur la planche. Plus tard : un **site de suivi** complet (comptes rendus en images du MODE AUTO, rapports et feuille de route en lecture seule, stats du jeu ; comme l'ancien site, sans les branches de personnages et d'histoire). Le but premier reste les choix.
  → ✅ Règle écrite dans `CLAUDE.md` et dans ma mémoire. ✅ Planche renommée « Choix d'Odyssey », pages « Menus » et « Choix passés » (32 choix). ✅ Site de suivi : https://claude.ai/artifact/G1weQPMvvGGK3a1zAsMKgb (refait avec `python outils/fabriquer_suivi.py`). ✅ Planche : pages Accueil, Combat (3 écrans à choisir), Menus, Villages, Objets, Personnages, Choix passés.
- 💬 Maquette B : « la description est mal placée : l'inventaire va pouvoir être plus grand, mais les descriptions sont juste en bas. »
  → ✅ **Choisi : B1** (bulle). Versions : B1 (bulle à côté de l'objet, façon Minecraft) et B2 (description sous le héros) ; le sac prend toute la hauteur.
- Pousser / porter : quelle touche leur assigner, car E ne peut pas tout faire. A, F sont libres.
  → ✅ Décidé : F = porter / poser ; pousser = marcher contre. ⬜ À coder.
- Tab pour un accès rapide à l'inventaire, mais T pour accéder à l'équipement, etc.
  → ✅ Décidé (08/12, inversé) : **Tab = grand menu**, **T = barre rapide 4 cases (1-4)**, carte sur une autre touche ; bac à sable d'abord. 🔨 Maquettes à choisir.
- Avoir un terminal (comme dans Minecraft) pour le développeur, et les tests ? Commandes à définir, changement de météo plus précis, etc.
  → ✅ Décidé : touche ², développement seulement. ⬜ À coder (je proposerai la liste des commandes).
- Rajouter la faim ? Nourrir Sept et les animaux de compagnie ; idée à tester, pas forcément dans la v1.
  → ✅ Décidé : essai au bac à sable seulement. ⬜ Plus tard.
- Quand on court, on se fatigue ?
  → Ce n'était pas enregistré. ✅ Décidé : jauge d'endurance (les ennemis qui poursuivent). ⬜ Bac à sable d'abord.
- En combat, quel facteur limite le nombre de fois qu'on peut répéter la même attaque ? Ici, seulement 3 fois.
  → Ce sont les PM : 12 PM au début, 4 par sort (le Coup d'épée est illimité). ✅ Décidé : PM + attaque spéciale rechargée après plusieurs coups + attaques à plusieurs cibles + effets (venin, feu, gel). ⬜ Avec le nouvel écran de combat.

> Écris une ligne ci-dessous. Claude répond dessous (→), puis la range dans `docs/DECISIONS.md` ou `archives/ARCHIVES.md`.

- 🔨 **ÉTAPE 4** : « Analyser la structure du projet et l'optimiser : elle est désordonnée et peu intuitive, avec des dossiers inutiles. » + « Dépôt LPC (`depot util`, décompressé) : l'analyser ; ce qui est utile et pas déjà installé, le ranger et l'utiliser. Ne le consulter que quand je dis avoir déposé quelque chose. »
- 💬 « Optimiser les fichiers les plus consultés (ex. feuille de route), pour éviter de tout relire. » → ✅ Fait : ce fichier ne garde que la reprise, tes demandes et mes questions ; le reste est dans `docs/OBJECTIF_V1.md` et `docs/DECISIONS.md`.


**Étapes finies (reprise) :**
- ✅ **ÉTAPE 1** : agents arrêtés, rien relancé.
- ✅ **ÉTAPE 2 : Claude + Gemini.** `sh outils/gemini.sh "tâche" [rapide|precis|gros|orchestre] [plan|accept-edits]` ; règles de Gemini dans `GEMINI.md` ; suivi en direct (fenêtre « Suivi Gemini », `outils/gemini_journal.txt`) ; commit/push interdits à Gemini. ✅ Skill Godot (godot-dev, sans serveur) pour Claude et Gemini. ✅ Agents : Claude = code + structure (`odyssey-dev`) ; Gemini = écrivain, testeur, visuel, ressources, aide-code. ✅ Suivi détaillé + quota + chien de garde.
- ✅ **ÉTAPE 3 : document maître** appliqué à la bible (`bible/01-03`), ancienne bible dans `archives/bible_avant_document_maitre/`. Décisions DUO du jour dans `docs/DECISIONS.md`. Le Drive est mis à jour aussi.
- ✅ **ÉTAPE 4 : rangement** fait et enregistré (tests 330/330). Racine : 5 fichiers ; doc dans `docs/` ; vieux dans `archives/` ; `.bat` dans `outils/`. **Ton dépôt LPC : `assets/graphismes/lpc/depot/`.** Animations pousser/porter rangées dans `lpc/packs_personnages/pousser_porter/`.

- 💬 « Quand tu reprends, reprends d'abord les tâches que tu n'as pas pu finir, puis lis mes modifications. » → ✅ C'est ce que je fais à chaque reprise (agents relancés, puis lecture complète).
- 💬 « Un arbre de l'histoire en page web, pour que je puisse modifier l'histoire ; il pourrait aller sur le site abandonné. Après la v1 : rappelle-moi le site, je te dirai comment il doit être, ou tu me proposeras des illustrations. » → ✅ Noté dans « Ensuite (après la v1) ». Je te le rappellerai. (Il existe déjà un graphe des personnages : `bible/graphe.html`, qu'on pourra étendre.)
- 💬 « Les questions sur la route du jeu se posent ICI ; RAPPORTS.md, c'est pour les rapports et les tests. » → ✅ Compris : mes questions iront dans la partie 2 ci-dessous.
- 💬 « Ajoute plus de petites versions si besoin. Je ne peux pas savoir quand changer ou archiver une version, mais je sais ce qui manque ou ne va pas. Tu gères l'avancement des versions, tu as juste besoin de mes ressentis. » → ✅ Je gère les versions (partie 4).
- 💬 « Des bugs peuvent m'échapper car je ne suis pas testeur : mieux vaut un agent spécialisé, puis moi en joueur normal. » → ✅ Ajouté : avant chaque version, un **agent testeur** joue et cherche les bugs ; toi, tu testes ensuite en joueur.
- 💬 « Pourquoi les raretés sont-elles dans "Ensuite" ? Elles ne seront pas dans la v1 ? » → ✅ Bonne remarque : les raretés 1 à 4 (Commune → Épique) sont **dans la v1**, les autres plus tard. Déplacé dans la partie 4.
- 💬 « La partie Idées est trop loin : supprime-la ou déplace-la, et récupère mes idées. » → ✅ Déplacée juste après « Où on en est ».
- 💬 Ton rapport du soir → réponses dans `RAPPORTS.md`.

---

## 📜 Anciennes décisions

### 2026-12-05
- **Portes** : on appuie sur **E** pour entrer, plus en marchant. Pour **sortir** : E face à la porte.
- **Changer de zone** : au bord de la carte, un **bandeau « → Destination [E] »** montre où l'on va AVANT de partir ; E pour partir.
- **Nom du lieu** : affiché aussi EN ARRIVANT.
- **Intérieurs** :
  - des habitants (on leur parle, même à travers un comptoir) ;
  - des objets à regarder (petit texte) ;
  - **lit = dormir** (Oui/Non → matin ; plus tard, sauvegarde).
  - Fouiller (pots, tonneaux) : plus tard, avec le sac.
- **Interactions** : on voit l'action (« [E] Parler »...), pas juste « E ».
- **Recherche** sur les jeux du genre : les idées retenues sont dans « 💡 Idées ».

### 2026-12-04
- On **refait tout de zéro** (code et cartes), en s'appuyant sur ce qu'on a appris.
- **Héros** :
  - un **créateur de personnage** au début ;
  - le héros est **muet** (il répond par des choix) ;
  - son prénom est demandé par Sept pendant le prologue.
- **Créatures** : **monstres seulement**, pas de capture. Compagnons : humains, Vargs, Écho.
- **Combat** : **tour par tour amélioré** (compétences du Système, compagnons, boss à phases).
- **Progression** : **niveaux + points de stats + arbre de compétences + Éveils**.
- **Taille** : la bible couvre tout Eryndor, mais on construit **d'abord la région 1 (Val d'Aube) complète**.
- **Ton** : **très sombre**. 5 fins selon les **choix clés + les relations**. Amitié, romance, départs ou morts de compagnons, un rival.
- **Raretés 8 à 10** : **Rouge Primordiale, Noir Abyssale, Blanc Divine**.
- **Licences** : le gratuit non commercial est accepté aussi (le jeu est pour le plaisir). Chaque licence est notée dans les crédits.
- **Graphismes** : on garde **LPC 32 px**.
  - Décors ou monstres introuvables en LPC : **dessin par une IA spécialisée pixel art**, que je vérifie. Si c'est incohérent, **assemblage ou recoloration** de tuiles LPC.
  - Boss : monstres LPC **agrandis + effets** (aura, particules, barre spéciale).
  - Portraits : **seulement les personnages importants**, avec plusieurs émotions.
- **Monde** : **zones reliées** (fondu court en marchant au bord), écran de chargement pour les grands voyages.
- **Contrôles** : **clavier + manette + souris** (touches modifiables).
- **Sauvegarde** : **automatique** (changement de zone, avant un boss) + **libre dehors**. Dans les **donjons, seulement aux autels**. 3 emplacements.
- **Défaite** : **réveil** au dernier refuge, avec perte d'argent. Contre un boss : on réessaie directement.
- **Musiques faites par IA** : acceptées **si elles sont belles**, en complément.
- **Langue** : **français**. Les textes sont rangés dans des tableaux (prêt pour l'anglais plus tard).
- **Zoom de l'image** : **réglable dans les paramètres** (proche / normal / large).
- **Rencontres** : **visibles sur la carte** (éviter, surprendre, être surpris) **+ aléatoires** dans les donjons et les hautes herbes.
- **Intérieurs** : seulement les **bâtiments importants** (auberge, forge, maison d'Aldren, échoppes, guilde, temple). Les autres portes sont fermées (on peut frapper).
- **Valcreux** : **hameau vivant d'environ 10 maisons** sur 2 ou 3 zones :
  - place + puits, auberge, forge, boulangerie ;
  - champs, moulin sur la rivière, lisière vers la Crypte ;
  - environ 12 habitants.
- **Décor haut** (arbres, toits) : le héros **passe derrière**, et le décor devient **semi-transparent** s'il le cache.
- **Jour/nuit dès les cartes** : lumière, fenêtres et lanternes allumées la nuit, ambiance qui change.
- **Nuit** :
  - **lanternes et fenêtres** (halos chauds) ;
  - **halo doux autour du héros** ;
  - **lune** (nuits plus ou moins claires), lucioles, reflets.
- **Ambiance** :
  - **vie du décor** (vent, eau, fumée, feuilles) ;
  - **météo** (pluie, brouillard, orage) ;
  - **nom du lieu** en entrant ;
  - **bruits d'ambiance** (oiseaux, grillons, rivière, forge).
- **Cartes** : **plan dessiné d'abord, validé par toi**, puis construction (chemins courbes, bords naturels, arbres en groupes).
- **Son** :
  - **petits bruits de voix** par PNJ (style Undertale / Animal Crossing) ;
  - **musique orchestrale fantasy** : une par région, jour/nuit, combat, boss, donjon ;
  - effets et ambiances immersifs (packs gratuits).
- **Bible** : fichiers dans `bible/` + **page web interactive** (graphe) alimentée par des tableaux.


---


## 📖 9. LA CONCEPTION DU JEU (ta demande de départ)

> Ton texte d'origine, mis en forme. Mes réponses aux questions sont marquées 💬.

### Projet de jeu vidéo : ODYSSEY

Je développe un jeu RPG, dans un univers fantasy, avec une expérience d'exploration et de progression inspirée des jeux Pokémon et des animés comme Solo Leveling, Sword Art Online et Overlord.

Je veux que tu sois mon scénariste et directeur narratif pour créer une histoire originale, profonde et captivante.

#### 1. Univers
Le jeu se déroule dans un immense monde fantastique appelé **Eryndor**. Ce monde est plein de diversité et comprend :
- plusieurs royaumes et continents ;
- des villages, des villes et des capitales ;
- des forêts mystérieuses, des déserts, des montagnes et des îles flottantes ;
- des donjons, des tours et des portails dimensionnels ;
- des créatures fantastiques et des monstres rares ;
- des guildes, des organisations, des royaumes et des civilisations anciennes.

L'univers doit donner l'impression d'être vivant, avec une histoire qui existait déjà avant l'arrivée du joueur.

Le jeu peut être lourd pour cela s'il le faut : donne-moi une estimation, avec ta projection du jeu complet.
💬 Voir `bible/01_monde.md`, partie 6 « Estimation du jeu complet » (environ 800 Mo à 1,5 Go pour le jeu complet, surtout à cause des musiques et des sons).

#### 2. Inspirations
Je souhaite retrouver certains éléments narratifs de ces œuvres, sans copier leurs personnages, leurs histoires ou leurs systèmes :
- **Solo Leveling** : progression impressionnante du héros, donjons, système de niveaux, mystères et combats de boss.
- **Sword Art Online** : exploration, aventure, personnages secondaires importants, relations et événements marquants.
- **Overlord** : univers complexe, factions, personnages puissants, intrigues politiques et antagonistes intéressants.
- **Pokémon** : exploration accessible, créatures variées, découvertes, progression et attachement aux personnages et aux créatures.

L'objectif est de mélanger ces inspirations pour créer une identité propre à ODYSSEY.

#### 3. Histoire de départ
Il y a 1 000 ans, une catastrophe appelée la **Grande Rupture** a bouleversé le monde.

Sept divinités appelées les **Primordiaux** protégeaient autrefois Eryndor. Après cette catastrophe, elles ont disparu, et des portails mystérieux sont apparus partout dans le monde. Ces portails renferment des donjons, des créatures et des civilisations oubliées.

Le personnage principal commence son aventure dans un petit village. Il est considéré comme un aventurier sans talent particulier.

Lors d'une expédition, il découvre une salle secrète dans un donjon et obtient un pouvoir mystérieux appelé le **Système**. Ce pouvoir lui permet de progresser, de découvrir des capacités cachées et de comprendre les véritables secrets des créatures. Cependant, ce système cache une origine inquiétante.

Tu peux développer et améliorer cette base si tu trouves une meilleure direction narrative.

#### 4. Ce que je veux que tu développes
Je veux une histoire complète, organisée comme une véritable aventure RPG.

**A. Le scénario principal** :
- une introduction captivante ;
- le passé du monde ;
- l'origine des portails ;
- le véritable objectif du héros ;
- les grands mystères et les révélations progressives ;
- un antagoniste principal mémorable ;
- un dénouement satisfaisant.

**B. Les personnages** :
- le protagoniste, ses compagnons, ses rivaux ;
- les chefs de guildes, les rois et les dirigeants ;
- les personnages mystérieux ;
- les antagonistes et leurs motivations.

Chaque personnage important doit avoir une personnalité, une histoire, des objectifs et une évolution.

**C. Les régions** : plusieurs régions distinctes, chacune avec :
- une identité visuelle et une histoire ;
- des villes, des villages et des personnages importants ;
- des créatures spécifiques et des donjons ;
- des quêtes secondaires ;
- un événement majeur lié au scénario principal.

**D. Les donjons et les boss** : des donjons avec des histoires propres, des secrets, des énigmes et des boss mémorables. Les boss doivent avoir une identité et une raison d'exister dans cet univers.

**E. Les quêtes** : des quêtes principales et secondaires.
- Il faut éviter les quêtes répétitives du type « tuer 10 monstres » ou « ramasser 5 objets » sans intérêt.
- Ce genre de tâche peut servir à rassembler des matériaux pour améliorer les objets, mais jamais comme quête principale.
- Les quêtes doivent raconter quelque chose et permettre de découvrir le monde.

**F. Les rebondissements** : des révélations surprenantes, des trahisons, des mystères et des événements émotionnellement marquants. Les révélations doivent être préparées par des indices, pour que l'histoire reste cohérente.

#### 5. Direction artistique et narration
Le jeu sera en pixel art 2D. L'histoire doit être adaptée à ce format :
- des dialogues intéressants, mais pas interminables ;
- des scènes narratives réalisables avec des sprites ;
- des événements visuels marquants ;
- des environnements qui racontent une histoire ;
- des personnages reconnaissables ;
- des moments de calme entre les grands événements.

L'ambiance commence comme une aventure fantasy assez classique, puis devient peu à peu plus mystérieuse, sombre et épique.

#### 6. Consignes importantes
Ne commence pas directement à écrire tous les dialogues du jeu. Commence par construire une véritable bible narrative, avec :
1. le concept général ;
2. l'histoire complète du monde ;
3. la chronologie des événements ;
4. le scénario principal découpé en chapitres ;
5. les personnages et leurs relations ;
6. les régions et leur histoire ;
7. les factions ;
8. les antagonistes ;
9. les mystères et leurs révélations ;
10. les différentes fins possibles ;
11. une manière intuitive de voir et de modifier les différents fils du jeu (fichier, graphe ou tableaux).
    💬 Fait : `bible/graphe.html` + les tableaux `bible/tableaux/`.

Fais attention à la cohérence entre tous les éléments. Ne révèle pas tous les secrets dès le début : le joueur doit constamment avoir envie de découvrir la suite.

Je veux une histoire ambitieuse et originale, avec un univers assez riche pour plusieurs dizaines d'heures de jeu. Prends le temps de réfléchir à la qualité du scénario plutôt que de produire une histoire générique.

**Par rapport à ce qu'on a déjà fait** : s'il n'y a pas besoin de tout écraser, télécharge le maximum d'éléments pour réaliser ce monde vivant. Si c'est mieux d'écraser, fais-le.
💬 Décision du 2026-12-04 : on a tout refait de zéro, en gardant les leçons de l'ancienne version (archivée).

**Le personnage principal peut-il être modifié au début du jeu ?**
💬 Oui : un créateur de personnage au début.

**Le prénom du personnage** est défini pendant une interaction, quand un PNJ le lui demande. Pas forcément au démarrage, mais au fil de l'histoire.
💬 Pris en compte : c'est Sept qui le demande pendant le prologue.

---

## ✅ ANCIENNE VERSION (archivée dans `archives/version_1`, pour mémoire)

- Déplacement case par case, fluide (2 pixels par image, comme les vieux Pokémon).
- Village de Valcreux : 8 habitants avec horaires, métiers et caractères.
- Villageois vivants : ils se parlent (bulles), se saluent, s'abritent de la pluie.
- Dialogues avec 1 à 6 choix, mémoire (ton prénom, insultes, confidences), rumeurs, témoins, villageois qui viennent te parler.
- 2 petites missions : la lettre de Bram, le chapeau de Léna.
- Touche E pour interagir, indiquée au-dessus des gens et des objets.
- 5 cœurs, pièces, heure et météo en haut à droite.
- Sac : 2 armes + 4 objets (touche I).
- 7 armes, avec chacune 4 attaques.
- Combat au tour par tour : choix de la cible, critiques, effets, butin, animations, transition avec zoom.
- Rencontres : péage des gobelins, voleur du champ, meute de loups.
- Météo qui change (pluie, orage, brouillard) et cycle jour/nuit.
- Effets de caméra (tremblements, zooms).
- Menu de lancement, menu pause, paramètres (dont la taille des textes).
- Écrans de chargement amusants.
- Tableaux modifiables dans Excel (`donnees/tableaux/`) : objets, armes, ennemis, réglages, météo, villageois...


---

## 🗂️ 10. HISTORIQUE (tout en bas pour garder le fichier court)

### Questions déjà répondues
- ✅ **Le pont n'était pas aligné** (le chemin fait 2 cases, le tablier n'en avait qu'1).
  - 💬 Ta règle : « ponts larges sur les routes larges, ponts normaux sur les routes étroites ».
  - → Appliquée partout. Le pont de Valcreux devient large, centré sur le ruisseau et sur le chemin.
- ✅ **Plans de Champs et moulin et de la Lisière** (`plans/`) : tes réponses ne demandent aucun changement, je considère donc les plans validés. S'il faut déplacer quelque chose, écris-le ici.
  - **PNJ** 💬 « Tant qu'ils ont une fonction. Un petit village n'a pas besoin d'être plein de PNJ. Les grandes villes et les zones de commerce peuvent en avoir beaucoup, pour l'immersion, la plupart avec une interaction limitée (saluer, une phrase, ou rien). »
    → Chaque nouveau PNJ des plans a un rôle : Bertrand le meunier, Pia, Margot Gaudin, Willem, Ysolde, Osric. Gilles et Tobias deviennent des **figurants** (une phrase).
    → Les **figurants** (saluer / une phrase / rien) sont notés pour les villes. Je les commence dès maintenant.
  - **Garde Willem** 💬 « Cela fait partie de l'histoire ? »
    → Oui. La Crypte des Racines est une **Brèche** (rang E), donc la Guilde fait garder la route du Bois : personne n'y va seul. À l'étape 3 du prologue, le héros part comme **porteur** avec l'expédition de Kael, et Willem laisse alors passer le groupe.
  - **Intérieurs** 💬 « Le jeu doit être le plus vivant et détaillé possible. »
    → Les trois sont faits : le moulin, la ferme des Gaudin et la cabane d'Ysolde.
  - **Chapeau de Léna** 💬 « Oui. Ces petites quêtes, encore moins importantes que les quêtes secondaires, rendent le jeu immersif : il en faut. »
    → Ajoutées à la version 1, sous le nom « **petits détails vivants** » (voir partie 4).
  - **Barrière à l'est des champs** 💬 « On la garde. » → Gardée.



### Demandes traitées plus anciennes
- 💬 « Fais la mise en forme de mes commentaires après les avoir pris en compte, et du fichier aussi. » → ✅ (2026-12-05) Fichier réorganisé.

### Retours de tes tests
- **2026-12-05 (3e test)** :
  - 🔨 Le pont n'est toujours pas aligné : chemin de 2 cases contre un tablier d'1 case (voir la question).
  - ✅ Les essais se font maintenant dans le bac à sable uniquement.
  - ✅ On avance sur plusieurs fonctions en même temps.
- **2026-12-05 (2e test)** :
  - ✅ Pont : les rambardes sont SOLIDES, on ne peut plus longer le pont à travers elles.
  - ✅ Étiquette d'action au-dessus de la cible : « [E] Parler », « Lire », « Regarder », « Dormir ». Elle reste lisible la nuit et elle est différente du bandeau des portes.
  - ⏸️ Site de suivi : il ne te plaît pas, on le met de côté (`site/` reste dans le dépôt).
- **2026-12-05 (1er test)** :
  - ✅ Portes et sorties avec **E** ;
  - ✅ un **bandeau** montre la destination avant de partir ;
  - ✅ intérieurs avec habitants, objets et lit.

### Historique des étapes
- ✅ 1. Bible narrative v1 (`bible/01_monde.md`, `02_personnages.md`, `03_scenario.md`), relue et commentée.
- ✅ 2. Graphe interactif : `bible/graphe.html` (ouvrir avec Edge/Chrome), avec les tableaux `bible/tableaux/noeuds.csv` et `liens.csv`.
- 🔨 3. Sons et musiques : recherche de packs gratuits (`recherche/sons.md`).
- 🔨 4. Packs graphiques LPC : recherche (`recherche/graphismes.md`).
- 🔨 5. Nouveau moteur (l'ancienne version est archivée dans `archives/version_1`) :
  - ✅ Projet, clavier + manette, zoom réglable, déplacement fluide à 165 Hz, course (Maj), carte d'essai.
  - ✅ Tests automatiques : `lancer_tests.bat`. Chaque ancien bug a son test, vérifié en remettant le bug exprès. **Règle : tous les tests passent avant chaque étape.**
  - ✅ Passages entre zones :
    - fondu court, écran de chargement pour les longs trajets, le héros ne bouge pas pendant ;
    - jour/nuit : 1 journée = 24 min réelles, lanternes et fenêtres la nuit ;
    - F12 (test) : +2 heures.
  - ✅ Maisons : assemblage LPC, toit transparent, fenêtres allumées la nuit. Lumières de nuit, lune, nom du lieu.
  - ✅ Valcreux (zone 1 sur 3) : chemins aux bords naturels, ruisseau et pont, 13 maisons, ~400 décors, nuit éclairée.
  - ✅ Interactions : parler (texte lettre par lettre, clic souris), lire les panneaux, frapper aux portes fermées.
  - ✅ **Bac à sable** : F2 pour y aller, F3 pour revenir à Valcreux. (Remplacé le 2026-12-06 : F1 = le jeu, F2 = village d'essai, F12 = +2 h.)
  - ✅ Suivi du temps passé : `SUIVI_TEMPS.md` (calculé par `outils/suivi_temps.py`).
  - ✅ Intérieurs des 6 bâtiments (Aldren, boulangerie, auberge, chapelle, forge, échoppe). Sauvegarde GitHub privée (Issoufsan/Odyssey).
  - ✅ **Captures automatiques** (`lancer_captures.bat`), vérifiées par un agent IA.
  - ✅ (2026-12-05) Portes et sorties avec E + bandeau ; habitants ; objets à regarder ; lit = dormir ; dialogue avec choix ; étiquette d'action ; `CLAUDE.md` + contrôle automatique des erreurs. Tests : 94.
- ⬜ 6. Créateur de personnage, dialogues, Système (niveaux, stats, 1res compétences), combat de base : seulement ce que demande la version 1.
- ⬜ 7. **Version 1** : prologue jouable + début du chapitre 1. Le reste du Val d'Aube viendra après.

---

---

## Feuille de route : reprise, demandes et questions jusqu'au 2026-12-07 (archivées lors du découpage)

## 📍 REPRISE (mis à jour à chaque étape : si Claude s'arrête d'un coup, tout est ici)
- **Dernière mise à jour :** 2026-12-07, soir. **Mode : DUO** (MODE AUTO suspendu, développement du jeu arrêté : ta demande ÉTAPE 1).
- **🔨 EN COURS (ÉTAPE 2) : collaboration Claude + Gemini.** ✅ `agy` (Antigravity) marche, quota 100 % ; ✅ `outils/gemini.sh` (bac à sable, pas de commit/push) ; ✅ `GEMINI.md` (règles pour Gemini) ; ✅ règles dans `CLAUDE.md` ; ✅ essai lecture seule réussi ; ✅ commit bien bloqué ; ✅ Gemini lance Godot. ✅ **Collaboration prête et enregistrée.** ✅ Suivi en direct (fenêtre « Suivi Gemini »). ✅ Niveaux de modèle (rapide / precis / gros / orchestre). ✅ Menu pause réparé (ligne déplacée par un agent arrêté) ; ✅ tests de combat remis à jour par Gemini : **330/330 tests réussis**. ⬜ Plugin godot-dev (à regarder, pour Gemini).
- **🔨 ÉTAPE 3 en cours :** document maître du Drive copié dans `bible/00_document_maitre.md` ; ✅ réparti dans `bible/01-03` par Gemini (Orchestrator), relu par Claude ; ancienne bible dans `archives/bible_avant_document_maitre/` ; question en partie 2.
- **🔨 ÉTAPE 4 commencée :** état des lieux des dossiers (vides : `donnees/`, `assets/musiques/`, `lpc/depot`, dossiers `custom` ; gros : `assets` 551 Mo, `captures` 50 Mo, `archives` 21 Mo).
- **Ensuite :** ÉTAPE 3 (document Drive « Odyssey_User_Prompt_Chronologie_Et_Scenes », quand tu diras « reprends ») ; ÉTAPE 4 (structure des dossiers + dépôt LPC « depot util »).
- **Enregistré sur GitHub :** v0.1 ; sac, coffres, animaux, lampes, combat + cœurs, éléments ; village d'essai (F1/F2/F12) ; émotes et marqueurs de quête ; boîte de dialogue corrigée ; créateur fixe + Annuler ; **menu de départ (développeur)** + « Commencer l'histoire » ; look rechargé ; **1 703 sons et musiques** ; **110 packs graphiques LPC** (261 tests).
- **Aussi enregistré :** chapitre 1 détaillé (bible) ; sons dans le jeu + juke-box ; boutique + journal (J) ; météo + saison (F11) ; décors plus vivants (307 tests).
- **À corriger après les agents :** textes du jeu encore en métaux (« Rang Fer » dans lisiere.gd et dialogues/valcreux.gd, livre et journal dans catalogue_objets.gd).
- **⏸️ PAUSE (2e, demandée le 2026-12-07).** Bible (rangs E à S, Guilde des Arpenteurs) : ✅ enregistrée. 5 agents arrêtés en plein travail, **NON enregistré, peut-être incomplet** (le jeu peut afficher des erreurs ; ne pas tester avant la reprise) : 1. combat complet ; 2. sauvegarde + menu pause (Échap) + autels ; 3. dialogues à choix + liens + PNJ qui parlent de la météo ; 4. boutique retouchée + piles 99/20/1 + miroir dans l'Atelier + petits objets traversables ; 5. monde vivant (eau, herbes, flaques, vent, PNJ et météo) ;
- **⏸️ PAUSE (3e, 2026-12-07).** Tout le travail en cours est enregistré sur la **branche `en-cours`** (pas sur `main`, car il est inachevé ; le jeu peut afficher des erreurs) :
  - ✅ fini : dialogues à choix + liens (onglet « Liens » du journal) + répliques météo ; bible rangs E à S ;
  - 🔨 inachevés (agents arrêtés) : sauvegarde + **menu pause (Échap)** (priorité) ; combat complet ; boutique retouchée (piles, miroir, objets traversables, rangs dans le livre de la Guilde) ; monde vivant (eau, herbes, flaques, vent).
  - Tests connus en échec avant l'arrêt : test_combat (formules changées), test_sac / test_coffres / test_boutique (piles), test_interieurs (chapelle), test_toutes_les_sorties_valides (bac à sable sauvegarde).
- **À la reprise (Claude) :** rester sur la branche `en-cours` ; relancer les agents arrêtés (3 max : sauvegarde/menu pause d'abord) ; quand tout passe (0 échec), fusionner `en-cours` dans `main` ; puis revoir la structure des dossiers (demande de l'utilisateur) (« reprends là où tu t'es arrêté »), puis tous les tests, captures, enregistrer, « quoi tester ».
- **Ensuite :** menu du héros à onglets (sac, équipement, tenue, stats et pouvoirs, journal, liens), plus d'animaux en forêt, puis l'histoire (prologue).
- **Questions en attente :** celles que l'agent du chapitre 1 proposera.
- **Quoi tester :** voir la fin du dernier message de Claude, ou `RAPPORTS.md`.

---

## 📬 1. TES DEMANDES POUR CLAUDE (écris ici)

#* IMPORTANT, à tenir en compte en priorité sur tout le reste : 
Note de l'utilisateur pour Claude :


> Écris une ligne ci-dessous (ou n'importe où dans le fichier, en commençant par `#*`). Les longs rapports : dans `RAPPORTS.md`.

ETAPE 1
- Arreter les agents qui travaillais (ils sont déjà arretes, ne les relance pas, il y a des modifs et nouveautés, nouveau IA etc),  arreter tout developpement du jeu (et le MODE AUTO est temporairement suspendu, meme si je le mention, le developpement auto du jeu n'est pas possible sans les appliquer les nouvelles outils) MODE DUO est valable, car il veux simplement dire "Je suis là, je veux partissiper et étre en tète des processus en cours".
- → 💬 ✅ Rien n'a été relancé ; le développement du jeu est arrêté.
ETAPE 2
- Puis consulter les nouveaux documents et instructions pour ameliorer le projet (je vais te le demander en colsole, et on traitera le sujet) :
"C:\Users\Sanogo\Desktop\Workspace\projects\Odyssey\Workflow_Claude_Code_Gemini_Odyssey.md"
- → 💬 🔨 En place (voir 📍 REPRISE). Remarque : l'outil installé est `agy` (Antigravity CLI), pas « gemini » ; il utilise les modèles Gemini 4.
ETAPE 3
- Après optimiser le projet, et quand je dirais de reprendre :
- Pour le jeux, tu consultera ce fichier, dans mon drive ("issoufsanogo2006@gmail.com" c'est déjà connecté à claude, donc tu devrais avoir accées), et à chaque fois que je fait te le demander, et tu appliquera tout ce q'uil demande : Dans le dossier "Odyssey" tu trouveras : "Odyssey_User_Prompt_Chronologie_Et_Scenes" 

ETAPE 4
- Après recuperer les nouvelles instructions et modifs, tu analisera la structure du projet, et le optimisera, je trouve il est un peu desordoné et peu intuitif, des dossier qui inutiles etc.

A CONSULTER LORS DE l'organisation de la structure du jeu : 
- J'ai créé un dossier de depôt de ressources lpc : "C:\Users\Sanogo\Desktop\Workspace\projects\Odyssey\assets\graphismes\lpc\depot util"
les dossiers sont decompresé, pour alleger ton travail un peu.
Tu les analises, si tu les trouve util, tu les ranges et les utilises dans le projet, et si tu ne les a pas déjà installé par avant. tu consultera ce dossier que quand j'aurais fait des depots, et je te le dit (comme maintenant)


**~Dernières demandes traitées~** (les anciennes sont tout en bas) :
- 💬 « Utilise des system prompts pour communiquer et expliquer aux agents : c'est plus performant et efficace pour vous, non ? J'ai vu que tu leur parlais en user prompt. » → ✅ Oui ! 3 agents Odyssey créés, avec toutes les règles dans leur system prompt (`.claude/agents/`) : **odyssey-dev** (code), **odyssey-ecrivain** (bible, histoire), **odyssey-testeur** (joue et cherche les bugs). Je n'ai plus qu'à leur donner la tâche.
- 💬 « Les demandes qui datent ou d'une ancienne version devraient aller tout en bas : la liste est longue, ça prend de l'écran. » → ✅ Fait : les anciennes demandes, les vieilles décisions, la conception de départ et l'historique sont dans **`ARCHIVES.md`** (je ne le relis que si besoin : ça économise aussi des tokens).
- 💬 « Comment est-ce possible que je ne puisse toujours pas mettre de pause pour changer les paramètres ? À chaque fois je dois relancer le jeu. Comment ça t'a échappé ? » → Tu as raison, c'est un oubli de ma part : le menu pause aurait dû venir avec les réglages. Il était en cours (agent sauvegarde : **Échap** = Reprendre, Sauvegarder, Journal, Réglages, Retour au menu) mais il a été arrêté par la pause. 🔨 Je le reprends en **premier**.
- 💬 « Pourquoi le dossier "donnees" est vide ? Des dossiers qui n'apportent rien ? Revois tous les dossiers, il faut mieux les structurer. Tu peux le faire plus tard, mais fais-le sans que je te le redemande. » → `donnees/` contient seulement un dossier `tableaux/` vide (prévu au début, jamais utilisé : les tableaux sont dans `bible/tableaux/`). ⬜ Noté : je revois **toute** la structure des dossiers après les tâches en cours (sans te le redemander), avec un petit plan des dossiers dans `CLAUDE.md`.
---

## ❓ 2. MES QUESTIONS POUR TOI (réponds sous chaque question)

- ✅ (répondu en DUO, 2026-12-07) **Document maître appliqué** dans la bible (ancienne version : `archives/bible_avant_document_maitre/`). Décisions :
  - chapitres 2 à 6 : **adapter plus tard** les anciennes régions et les anciens méchants (rien pour la v1) ;
  - l'ami d'Aldren : nom décidé **plus tard** (chapitre 2) ;
  - **Jin** remplace Maren : rencontré au Relais pendant un combat (malentendu, puis dos à dos contre les gobelins), il s'inscrit à la Guilde avec le héros ; tu développeras son histoire ;
  - amélioration de l'équipement : **seulement des minerais** (plus d'Éclats).
  - Autres questions ouvertes (moins urgentes) : fin de `bible/03_scenario.md`.

- ❓ **L'équipe célèbre de rang Or (qui sauve la Carrière de Pierrelune)** : les premiers noms ne te plaisaient pas. Dis-moi ce que tu veux : un style (sérieux, flamboyant, mystérieux, inquiétant ?), des noms plutôt courts ou des titres (« la Lame Blanche »), des hommes, des femmes, des âges différents ? Ou des personnages qui t'inspirent (autres jeux, mangas) ?
  - → Ta réponse : Inspire toi des noms des mangas, ils sont beacoup plus insteressant et stylés. Et fait moi des propositions, ici.
- ⏸ (reporté : « on verra plus tard ») **Le père du héros** : 3 pistes dans `bible/03_scenario.md` (A : un Arpenteur dont le nom a été effacé ; B : un Champion de l'Aube déchu, peut-être devenu un Transformé ; C : le Prophète Sans-Voix). On décide plus tard, mais laquelle te plaît le plus ?
  - → Ta réponse : Je n'ais pas d'idée en ce moment, sois pour plus tard (de toute façon, ce n'est pas important pour la v1), sois tu me fait des propositons. Peut étre inspirés des mangas.
- ✅ (répondu : gardée) **La « prière de l'aube »** (un Rituel donné par l'Église, qui nourrit en secret le Système de Séraphin) : on la garde ?
  - → Ta réponse : Je ne comprend pas trop la sense, donc tu peux me guider? pour changer ou me proposer, en attandant, c'est gardé.
- ✅ (répondu) **Le nom de la Guilde** : Guilde des Arpenteurs (2026-12-07). Détails dans `bible/01_monde.md`.
  - → Ta réponse : Oui, on peux garder

- ✅ (répondu) **L'histoire sans absorption : fins mises de côté, on se concentre sur le chapitre 1.**
  - **L'idée centrale :** quand le héros bat un fragment de dieu, le Système récolte **tout seul** son âme et la garde prisonnière. Ce n'est plus un choix du joueur. Le Système ment pour pousser le héros à tuer et à choisir la force.
  - **Le grand choix final :** **garder**, **détruire** ou **retourner** le Système (le « Métier »).
  - **Les 5 fins :** #* Je ne veux pas m'ocuper de la fin en ce moment, je veux me concentrer sur l'idée central et la v1. Après on pourra introduire des choses qu'on n'as pas traité au prochains chapitres dans tous les cas, ou faire des changements, en mode, une histoire sans suite pour le moment. C'est le mieux, sinon on ce perd et on tourne en rond. Donc tu peux me poser les questions necessaires pour polir le chapititre 1.
    1. Ascension (sombre) : tu gardes le Métier, tu deviens le dieu unique.
    2. Possession : Liens faibles, tu perds le dernier combat, Séraphin prend ton corps.
    3. Rupture (douce-amère) : tu détruis le Métier, la magie disparaît.
    4. Réveil (lumineuse) : tu le retournes avec Morvane, Sept et tes compagnons, les dieux renaissent guéris.
    5. Le Huitième (secrète) : tout réussi, tu confies le Métier à Sept.
  - **Petit détail :** Kael avait une « greffe d'Éclat » dans le corps. Elle devient une lame sertie d'un Éclat, pour garder la règle « Éclats = objets ». On garde la greffe ou la lame ?
  - Détails : `bible/03_scenario.md` (en haut, la note du changement) et `bible/graphe.html`.
  - → 💬 Ta réponse : « Je ne veux pas m'occuper de la fin maintenant : idée centrale + v1. Une histoire sans suite pour le moment, on changera plus tard. Pose-moi les questions nécessaires pour polir le chapitre 1. » Et : « Toute l'histoire jusqu'à la fin du chapitre 1, tu gères ; fais un mini-final. »
  - → ✅ Les 5 fins restent une **piste**, pas une décision. On se concentre sur le chapitre 1, qui aura son **mini-final**.

---

## Demandes de la feuille de route, finies et rangées le 2026-12-09 (soir)

- Le menu Tab : toutes les fenêtres en grand écran, et le jeu en pause.
  → ✅ (Claude, Gemini épuisé) Sac, Héros et Journal prennent tout l'écran (le contenu reste centré) ; le jeu est en pause sous chaque onglet (l'heure et la météo s'arrêtent). Test ajouté (il échoue si on enlève la correction).

- Preparer la possibilité de partager la vstable du jeu (via git), et un collaborateur puis le jouer, et écrire les rapports ici. quand il fini, le seul fichier modifié sera rapports, donc à fusioner, dans le cas ou moi aussi je l'aurais modifié de mon coté, ça dois étre simple, il va juste modifier le fichier rapports.
  → ✅ Prêt. Mode d'emploi : `outils/partage/PARTAGE.md`. Toi : invite son compte GitHub (Settings > Collaborators) et envoie-lui `outils/partage/windows/Installer.bat` (Linux : `outils/partage/linux/Installer.sh`). Lui : `Jouer.bat` (met à jour avec la dernière version **stable**, celle qui a passé les tests, puis lance) et `Envoyer_rapport.bat` (n'envoie que `TABLEAU_EQUIPE.md` et ses images). Si vous écrivez tous les deux dans `TABLEAU_EQUIPE.md`, **les deux textes sont gardés** tout seuls ; je fusionne ses rapports au début de chaque séance.

- Question : à ce rithme (calcul à l'aide du fichier de suivi etc) à ce rythme, dans combien de temps, on pourra jouer (que le prologue) avec tous ces fonctionalités necessaires et fonctionelles sans bug + jeu en bonne état, detaillé et réalite.
  → **Estimation (honnête, à ± 50 %)** : d'après `docs/SUIVI_TEMPS.md`, on a travaillé **28 h en 6 jours** (≈ 5 h par jour de séance). Beaucoup de « briques » du prologue sont déjà faites au bac à sable (combat, sac, coffres, sauvegarde, dialogues, boutique, créateur, journal, météo, ombres, pousser/porter). **Il manque surtout le contenu** : l'ouverture animée, les étapes 1 à 10 de l'histoire jouables (scènes, quêtes), le Bois des Murmures et la Crypte (2 nouvelles cartes), le Gardien, le Système, Sept dans l'histoire, le nouvel écran de combat, le grand menu (Tab), puis le polissage et la chasse aux bugs. Je compte **≈ 50 à 80 h de travail**, donc **environ 2 à 4 semaines** au rythme actuel (si on ajoute peu de nouvelles idées en route ; chaque nouvelle fonction repousse d'autant). Je te donnerai un chiffre plus sûr à la sortie de la v0.2. #* rajouter une estimation dans le fichier de temps. On dois fixer les choses qu'on va faire, sinon on va jamais finir, choses que je vais ajouter, on les met de coté à faire après valider une version.
- Question 2 : Quelle serait la/les fonctionalités/detailles qui renderait le jeu encore plus réalite et detaillé, mais qui serait gourmant à faire, et graphiquement.
  → Les plus « payantes » pour le réalisme, du plus rentable au plus coûteux :
    1. **Le vent** (arbres, herbes, linge, fumée des cheminées qui bougent ensemble, plus fort pendant l'orage) : effet énorme, coût moyen (un shader). #* Mettre de coté pour plus tard, et estimation du temps que ça va prendre
    2. **Traces et sol mouillé** : pas dans la boue et la neige qui s'effacent, sol plus sombre et brillant sous la pluie, reflets dans les flaques : coût moyen. #* Pour plus tard
    3. **Lumière qui entre par les fenêtres** dans les maisons, qui tourne avec l'heure : beau, coût moyen. #* à mettre de coté pour plus tard.
    4. **Plus d'animations des personnages** (s'asseoir, manger, travailler, dormir, outils) : très vivant, mais **gourmand** (LPC en a peu, il faut les dessiner ou les assembler). idée à tester que dans un bac à sable, pour plus tard, on va tester si ça sera faissable pour le jeu. non urgent.
    5. **Saisons** (feuilles rousses, neige sur les toits, champs qui changent) : **très gourmand** (chaque décor a besoin de sa version). #* Pour plus tard, si c'est vraiment faissable, et il y en à assez de lpc, on le testera.
    6. **Portraits expressifs** dans les dialogues (joie, colère, peur) : **très gourmand** en dessin, mais donne beaucoup d'âme. #* expression des persos en sois meme? Pour plus tard à tester comme d'hab
    7. **Villageois qui se souviennent** (de tes actes, entre eux, rumeurs) : coût en écriture plus qu'en graphismes.
  Si tu veux, je les mets dans les 💡 IDÉES et on choisit sur le site des choix. #* Oui, exactement, mais c'est idée pas pour maintenatn, mais on peux commancer à faire juste des choix (comme des mini taches que je vais faire quand j'ai le temps, on fait pas le plus gros, mais on prepare la voie)


- « Odyssey_Verif : aucun intérêt de la cacher, je ne vois pas l'utilité, tes tests se font normalement sur Odyssey de base. »
  → ✅ Tu as raison, supprimée. Les tests se font dans `Odyssey`. Il n'y a plus que 2 dossiers (+ `Odyssey_Versions` à la v0.1). Ce qui reste de la correction : ta version stable a **ses propres sauvegardes** et on n'y lance jamais de test.
- « Je te demande plusieurs choses en même temps : où as-tu gardé la liste des choses prévues et des idées ? Je ne les vois pas ici. »
  → Elles étaient dans `docs/OBJECTIF_V1.md`, que tu n'ouvres pas : ma faute. ✅ Maintenant (ta réponse) : tout reste dans `docs/OBJECTIF_V1.md` (« ⏭️ PROCHAINES ÉTAPES » et « 💡 IDÉES »), et je te le rappelle. Tes demandes finies sont rangées dans les archives.
