# Archives de la feuille de route d'Odyssey

Ce fichier garde ce qui est **ancien** (demandes traitées, vieilles décisions, conception de départ, historique). Je ne le relis que si besoin : la feuille de route reste courte (et ça économise des tokens).

---

## 💬 Anciennes demandes traitées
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
