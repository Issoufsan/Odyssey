# ODYSSEY — Bible narrative · 1. Le monde

> Version 1 (proposition). Tout est modifiable : dis-moi ce que tu changes, je mets à jour partout pour garder la cohérence.

---

## 1. Concept général

**Odyssey** est un RPG en pixel art 2D, vue de dessus, case par case, combats au tour par tour.

Le joueur incarne un jeune « Sans-Talent » de 17 ans, que la Guilde a jugé inapte à l'aventure.
Dans une crypte, il reçoit **le Système** : des fenêtres lumineuses qui lui donnent des niveaux, des statistiques et des compétences, et lui font monter en puissance comme personne avant lui.

Le jeu commence comme une aventure fantasy lumineuse : village, premières quêtes, amis, rival.
Il glisse peu à peu vers quelque chose de **très sombre** :
- chaque niveau gagné a un prix ;
- l'Église qui protège le monde ment depuis mille ans ;
- le héros lui-même n'est peut-être pas ce qu'il croit.

**La question au cœur du jeu : jusqu'où es-tu prêt à aller pour devenir fort, et qui paie ta force ?**

Les décisions de conception :

| Élément | Choix |
|---|---|
| Héros | Créé par le joueur (apparence) ; **muet**, il ne dit que les réponses choisies ; son **prénom lui est demandé plus tard par un personnage**, pas au démarrage. |
| Combat | Tour par tour amélioré : compétences du Système, compagnons, boss à phases. |
| Progression | Niveaux + points de statistiques + arbre de compétences + « Éveils ». |
| Créatures | Des monstres (ennemis, butin, matériaux), pas de capture. Les compagnons sont des personnes. |
| Ton | Très sombre assumé (trahisons, morts, choix terribles), violence plutôt suggérée en pixel art. |
| Fins | 5 fins (dont 1 secrète) selon les grands choix + les relations. **Le destin de chaque PNJ important** (ami, ennemi, vivant, mort, parti) dépend aussi de tes décisions et de la façon dont tu l'as traité. |
| Relations | Amitié ; romance possible ; compagnons qui **partent vivre leur propre aventure puis te retrouvent** plus tard (changés) ; **trahisons écrites dans l'histoire** (un personnage qu'on retrouve et avec qui on vit tout un arc) ; morts possibles ; rival récurrent. |

---

## 2. Eryndor

Eryndor est un continent immense, avec des îles qui flottent dans son ciel.
Ses peuples :

| Peuple | Description |
|---|---|
| **Humains** | Les plus nombreux ; royaumes, Église, Guilde. |
| **Sylvans** | Peuple des forêts, longévif, qui garde une mémoire orale de « l'avant ». |
| **Korrish** | Peuple des montagnes, forgerons et mineurs. Ils vivent sous la roche. |
| **Vargs** | Peuple à tête de bête (loup, lion, hyène), nomade, venu des déserts ; fier, fondé sur les clans. |
| **Échos** | Êtres nés **à l'intérieur** des Brèches. Ils sont rares, craints, souvent chassés. Personne ne sait ce qu'ils sont vraiment. |

### Les Primordiaux

Il y a mille ans, sept divinités veillaient sur Eryndor. On les priait, on les voyait parfois marcher parmi les mortels.

| Primordial | Domaine | Couleur | Région liée |
|---|---|---|---|
| **Aurel** | Lumière, Ordre, Loi | Blanc-or | Terres Brisées (son cœur est caché sous la capitale) |
| **Sylve** | Vie, croissance, forêts | Vert | Val d'Aube (région de départ) |
| **Nyxa** | Nuit, rêves, mort douce | Violet | Tourbières d'Ombrebrume |
| **Korrun** | Pierre, forge, endurance | Brun-rouge | Monts de Korrun |
| **Ishkar** | Flamme, volonté, passion | Orange | Désert de Sahr'Ka |
| **Vaëlis** | Eaux, mémoire | Bleu profond | Côte des Souvenirs |
| **Zéphyrine** | Vents, liberté, voyage | Cyan | Archipel Céleste |

### Les éléments 💬 (décidé le 2026-12-06 : noms simples comme Pokémon ; 7 pour commencer, d'autres viendront)

Chaque Primordial a laissé un **élément**, que portent les attaques et les créatures (comme les types de Pokémon).
Une attaque **forte** contre l'élément de la cible fait **×2** (« Super efficace ! »), une attaque **faible** fait **×0,5**. Sans élément (Neutre) : toujours ×1.

| Élément | Primordial | Fort contre (×2) | Faible contre (×0,5) |
|---|---|---|---|
| **Feu** | Ishkar | Plante | Eau, Terre, Feu |
| **Eau** | Vaëlis | Feu, Terre | Plante, Eau |
| **Plante** | Sylve | Eau, Terre | Feu, Plante |
| **Terre** | Korrun | Feu, Foudre | Plante |
| **Foudre** | Zéphyrine | Eau | Terre, Foudre |
| **Lumière** | Aurel | Ténèbres | Lumière |
| **Ténèbres** | Nyxa | Lumière | Ténèbres |

- La logique : le feu brûle les plantes, l'eau éteint le feu, les plantes boivent l'eau, la terre étouffe le feu et absorbe la foudre, la foudre traverse l'eau ; la Lumière et les Ténèbres se blessent mutuellement.
- **Plus tard** (pour aller vers la richesse de Pokémon) : Glace, Poison, Vent, Métal, Esprit...
- Premiers exemples (arène du bac à sable) : les **gobelins** du Val d'Aube sont de type **Plante** (faibles au Feu), les **loups** sont de **Ténèbres** (faibles à la Lumière).
- Le tableau est dans le code : `jeu/combat/elements.gd` (à changer aux deux endroits).

### Vie et armures (décidé le 2026-12-05, inspiré de Minecraft)

- **1 cœur = 20 PV** (un demi-cœur = 10 PV). Le héros commence avec **3 cœurs = 60 PV**.
- Plus tard, des objets rares (et la progression) ajoutent des **cœurs** : +20 PV chacun.
- Les cœurs montrés sont **arrondis au demi-cœur au-dessus** : tant qu'il reste 1 PV, on voit au moins un demi-cœur.
- Où on les voit : sur la **fiche du héros** en combat (cœurs pleins, demi, vides + « PV 45 / 60 »), et dans le **petit affichage de la carte** (en haut à gauche, avec les pièces).
- **Armures** (plus tard, plusieurs classes) : chaque **point d'armure** = un **demi-cœur gris** à côté des cœurs, et retire **4 % des dégâts** (20 points au plus = 10 cœurs gris = 80 % de dégâts en moins), comme Minecraft.
- La vie **reste perdue** après un combat ; elle remonte doucement hors combat (1 PV toutes les 3 secondes), en dormant (tout), ou avec une potion. Après une défaite, on se réveille avec tous ses cœurs.
- Dans le code : `jeu/systemes/etat_heros.gd` (règle et valeurs), `jeu/interface/rangee_coeurs.gd` (dessin des cœurs).

### Ce que tout le monde croit

Il y a mille ans, une catastrophe, **la Grande Rupture**, a fendu le ciel. Les Primordiaux ont **disparu**.
Depuis, des **Brèches** (portails) s'ouvrent partout. Derrière chacune, il y a :
- un donjon ;
- des monstres ;
- parfois des ruines de civilisations oubliées.

L'**Église de l'Aube** enseigne que les dieux sont partis à cause des péchés des mortels. Elle affirme qu'ils reviendront le jour où le monde sera « purifié ».

La **Guilde des Arpenteurs** explore et ferme les Brèches. Elle classe ses membres par rang.

> 💬 Nom de la Guilde : ✅ (répondu, 2026-12-07) **Guilde des Arpenteurs** (« arpenter », c'est parcourir et mesurer ; va bien avec le Rituel « Le pas de l'Arpenteur »). Noms écartés : Guilde des Aventuriers, Guilde des Chasseurs de Brèches, Guilde des Veilleurs.

Les rangs sont des **lettres**, de la plus faible à la plus forte : **E, D, C, B, A, S**. Un **« + »** veut dire « en haut du rang » (ex. **B+** : un rang B presque prêt pour le rang A). Au-dessus du S, il y a encore **SS** et un titre, **Hors classe**.

| Rang | Plaque | Qui | Brèches de ce rang |
#* Plus proche de ça : 
• Rang E : le niveau de base, très faible, souvent cantonné aux portails les plus basiques et aux tâches peu lucratives.
• Rang D et C : des chasseurs intermédiaires, capables de gérer des donjons courants avec une équipe structurée.
• Rang B et A : des combattants expérimentés et recherchés par les guildes, avec un écart de puissance notable entre un rang A standard et les meilleurs éléments.
• Rang S : le sommet officiel de la mesure standard ; leur mana est trop élevé pour être évalué avec précision par les appareils classiques, ils sont extrêmement rares et bénéficient d'une richesse et d'un statut hors normes.
Rang Nation : une distinction spéciale au-delà du rang S, attribuée aux chasseurs dont la puissance rivalise avec l'armée d'un pays entier
(solo leveling)*
|---|---|---|---|
| **E** | Plaque gravée « E » | Débutants. Tout nouvel inscrit commence ici (le héros, au chapitre 1). | Petites Brèches : quelques monstres, un petit boss (la Crypte des Racines, le Puits aux Rats). |
| **D** | Plaque gravée « D » | Confirmés. Le premier vrai pas (le héros y est promu à la fin du chapitre 1). | Brèches d'une journée, danger réel. |
| **C** | Plaque gravée « C » | Vétérans. Chefs d'équipe dans une ville. | Brèches qui peuvent menacer un village. |
| **B** | Plaque gravée « B » | Les meilleurs d'une grande ville. | Brèches qui peuvent menacer une petite ville. |
| **A** | Plaque gravée « A » | Élite. Les équipes célèbres (les **~~Faucons d'Aubenor~~**#*Je n'aime pas le nom# à Pierrelune au chapitre 1). | Brèches qui peuvent raser une ville. |
| **S** | Plaque gravée « S » | Champions d'un royaume. Quelques-uns seulement dans tout Eryndor : les plus puissants d'aujourd'hui (l'un d'eux vient en renfort à Pierrelune). | Brèches qui menacent une région. |
| **SS** | Étoile de cristal | Légendes vivantes, qu'on surnomme les **Astraux** ; **3 en activité seulement** (dont le Grand-Maître Corwin). | Les pires Brèches. On mobilise tout un royaume. |
| **Hors classe** | Aucune plaque | Pas un vrai rang : un titre, au-dessus des SS, pour quelqu'un que les rangs ne peuvent plus mesurer. Officiellement, **personne** aujourd'hui. Les vieux contes en parlent. | Toutes. |

**Les règles des rangs** (système de lettres très répandu, adapté) :
- Les **Brèches sont classées avec les mêmes rangs**. Les **Mesureurs** de la Guilde estiment leur force (au cristal, selon l'énergie qui en sort).
- On entre dans une Brèche **de son rang**. Un rang au-dessus : **seulement en équipe**, avec un chef de ce rang.
- Une Brèche peut être **mal classée**, ou **changer** d'un coup (comme la Brèche Rouge de Valcreux). C'est le plus grand danger du métier.
- Le rang est donné à l'**inscription** (cristal + épreuve). Il **monte rarement** : il faut des exploits prouvés, validés par un Grand-Maître (le héros passe D devant Corwin).
- Une **réévaluation** (repasser au grand cristal pour sauter des rangs) est **très rare**. La plupart des Arpenteurs finissent leur vie à leur rang de départ, ou un seul au-dessus. Le héros, lui, monte trop vite : ça fait parler, et ça inquiète l'Église.
- Attention : le « prodige à la **lueur dorée** » (Kael) parle de la **lueur du cristal à l'Éveil**, pas du rang de la Guilde.

> 💬 « Des rangs inspirés de Solo Leveling : faire une recherche. » → Recherche faite (`recherche/rangs.md`). ✅ (répondu, 2026-12-07) Tu avais raison : les lettres E à S ne sont **pas** à Solo Leveling, on les trouve partout (notes d'école, jeux vidéo, mangas). On passe donc aux **lettres** (E, D, C, B, A, S, avec « + », puis SS et Hors classe). Chapitre 1 : le héros commence **E**, passe **D** ; les Faucons sont de rang **A** ; un rang **S** vient en renfort à Pierrelune.

Chaque enfant passe à 16 ans la **Cérémonie d'Éveil** : un cristal de l'Église mesure son « affinité » à la magie, appelée la Trame.
Le héros n'a rien fait briller. Il est classé **Sans-Talent**, comme environ **un enfant sur cinq**. Les Sans-Talent forment une vraie couche de la société :
- on les appelle avec mépris les « **Ternes** » ;
- ils sont porteurs, mineurs, serviteurs, et n'ont pas le droit d'entrer à la Guilde comme combattants ;
- certains se révoltent : une organisation clandestine, **la Mèche**, lutte pour leurs droits (des quêtes et des PNJ marquants en sortiront) ;
  - 💬 « Et certains, très peu (1 à 3), sont puissants sans magie, inspiré de Jujutsu Kaisen. » → Ajouté : **3 membres de la Mèche**, sans aucune magie, mais au corps entraîné à l'extrême (Oswin, Agathe, le vieux Tobias). Détails et où les croiser : `02_personnages.md`, partie « La Mèche » ;
- l'Église les dit « oubliés des dieux ».

Le héros n'est donc **pas** « l'unique faible » : il est un Terne parmi des milliers. Ce qui le rend unique, c'est le Système, et pourquoi lui (un Vide, ce qui est différent d'un simple Terne : voir le secret).

### Ce qui s'est vraiment passé (secret, révélé petit à petit)
Je n'aime pas trop cette histoire de lisseurs, et tisser, je ne sais meme pas ce que c'est. Les primordieaux, c'est comprehenssible, mais pas ça, les primordieux pourrai avoir un autre nom, ils pourrait étre les heros les plus puissant du monde, ils n'etait pas forcement un groupe, ils se conaissent car ils se sont forment rencotré dans tournois de combat dans une grande ville, et certains, leurs origine sont incunu. Un grand evenement les as fait reunir, ils ont senti ce danger, ils se sont retrouvé. fait moi d'autres propositions.
1. Il y a 1 600 ans, l'empire humain d'**Ascalon** découvre comment **tisser** l'essence des dieux : c'est la Trame.
   Ses mages, les **Tisseurs**, deviennent immensément puissants.
2. Pour aller plus loin, ils construisent le **Métier à Dieux**. C'est une machine-esprit qui **récolte** l'essence des Primordiaux comme on récolte du blé.
   Les dieux s'affaiblissent. Ils deviennent capricieux, puis malades.
3. Pour arrêter la récolte, les sept Primordiaux font un choix terrible : **ils se brisent eux-mêmes** en des milliers d'**Éclats**, que le Métier ne peut plus saisir. C'est la Grande Rupture. Ascalon est rayé de la carte.
4. **Chaque Brèche est un Éclat de dieu.** Le donjon derrière, c'est un **rêve ou un souvenir** de ce dieu. Les monstres sont ses cauchemars ; les ruines sont ses souvenirs du monde d'avant.
5. Le Métier à Dieux n'a pas été détruit : il a été **endormi**, en morceaux.
   **Le Système, c'est le Métier à Dieux.** Il s'est réveillé dans le héros.
   - Chaque Brèche fermée, chaque boss vaincu, nourrit le Métier d'essence divine. Le héros en reçoit une petite part : c'est l'**expérience**. L'âme du dieu, elle, reste **enfermée dans le Système**.
   - Le boss laisse un **Éclat** : un cristal froid, sans conscience. Il sert **seulement à améliorer les objets** (comme un enchantement).
   - **Monter de niveau, c'est achever un dieu, morceau par morceau.**
6. Un Tisseur a survécu, **un seul** : **Ordo Ascaris**. Depuis mille ans, il se fait appeler **Séraphin**, Grand Hiérophante de l'Église de l'Aube.
   Les « miracles » de l'Église sont de l'essence volée à Aurel, dont il garde le cœur enchaîné sous la cathédrale.
   Il veut terminer la récolte et devenir **le seul dieu**.
   > 💬 « Cette idée me plaît : le seul. » → Confirmé : Ordo est le **seul** Tisseur encore vivant. (Morvane a traversé la Rupture, mais en devenant une liche, une morte : elle n'est plus vraiment une Tisseuse.)

---

## 3. Chronologie

(« An 0 » = début du jeu.)

| Date | Événement |
|---|---|
| −3000 | Âge des Primordiaux. Les sept dieux façonnent Eryndor. |
| −1600 | Fondation d'Ascalon, au centre du continent. |
| −1200 | Les Tisseurs découvrent la Trame. Âge d'or d'Ascalon. |
| −1080 | **Lira Ascaris**, la fille d'Ordo, meurt dans un raz-de-marée déclenché par Vaëlis, devenue folle sous l'effet de la récolte. Ordo en conclut que les dieux sont dangereux et capricieux. |
| −1050 | Le Métier à Dieux est achevé. La récolte devient massive. |
| −1000 | **Grande Rupture.** Les dieux se brisent. Ascalon tombe. **Morvane**, une Tisseuse qui avait aidé les dieux en secret, survit et devient une liche. |
| −998 | Ordo Ascaris prend le nom de **Séraphin** et fonde l'Église de l'Aube. Il « change » de visage à chaque génération : tous les Grands Hiérophantes de l'histoire, c'est lui. |
| −990 | Morvane s'installe dans les ruines d'Ascalon (les Terres Brisées) pour garder ce qui reste du Métier. Les vivants l'appellent **la Reine Pâle** et la croient maléfique. |
| −700 | Fondation de la Guilde des Arpenteurs pour contenir les Brèches. |
| −320 | Fondation du **Royaume de Valtheris** (humain), capitale **Aubenor**, bâtie sur la cathédrale de l'Église. |
| −150 | La **Ligue Marchande** commence à acheter et revendre des Éclats en secret. |
| −18 | Séraphin lance le **Projet Réceptacle** : créer des enfants **Vides**, sans aucune affinité à la Trame. Seul un Vide peut porter le Système sans en mourir. |
| −17 | Naissance du héros, Vide n° 7, le seul survivant. Une prêtresse, **Sœur Amaëlle**, s'enfuit avec le bébé et le cache à Valcreux. |
| −1 | Le héros échoue à la Cérémonie d'Éveil : « Sans-Talent ». (Le cristal ne s'est pas trompé : il est Vide.) |
| **0** | **Début du jeu.** |

---

## 4. Les factions

| Faction | Objectif affiché | Objectif réel | Chef |
|---|---|---|---|
| **Église de l'Aube** | Purifier le monde, préparer le retour des dieux. | Récolter les Éclats pour Séraphin. | Séraphin, Grand Hiérophante |
| **Les Yeux de l'Aube** | (n'existent pas officiellement) | Espions et assassins de l'Église. | Mère Cendrine |
| **Guilde des Arpenteurs** | Fermer les Brèches, protéger les gens. | Divisée : une partie est achetée par l'Église, l'autre résiste. | Grand-Maître Corwin Halde |
| **Royaume de Valtheris** | Ordre et prospérité. | Le roi est sous l'influence totale de l'Église. | Roi Aldemar IV ; princesse Héloïse |
| **Concile Sylvan** | Protéger les forêts. | Garder le souvenir de « l'avant ». Méfiant envers tous les humains. | Doyenne Ithriel |
| **Empire Korrish** | Commerce de métal. | La guerre civile couve : faut-il vendre les Éclats des mines ? | Thane Durgan Pierrefer |
| **Clans de Sahr'Ka** | Liberté des Vargs. | Unifier les clans contre l'esclavage. | Khane Rasha des Sables |
| **Ligue Marchande** | Commerce. | Trafic d'Éclats, d'Échos et d'armes. | Ilian Mercaz, « le Collectionneur » |
| **Cour Pâle** | (crainte de tous) | Empêcher quiconque d'atteindre le cœur du Métier. | Morvane, la Reine Pâle |
| **Les Silencieux** | — | Un culte qui vénère les Brèches et veut les ouvrir toutes. Ce sont des fanatiques. | Le Prophète Sans-Voix |

---

## 5. Les régions

Chaque région correspond à un **chapitre** de l'histoire et à un **Primordial**.

### 5.1 Val d'Aube (région de départ, chapitre Prologue + 1) — Sylve

- **Paysage :**
  - plaines vertes, champs, collines douces ;
  - forêts anciennes aux arbres énormes ;
  - rivières, moulins.
- **Ambiance :** lumineuse, accueillante, au début.
- **Saison** 💬 (une saison par chapitre) : prologue et chapitre 1 = **fin de l'été, début de l'automne**. Météo : pluie, brouillard, orage.
- **Lieux :**
  - **Valcreux** : village du héros, au bord d'une forêt ;
  - **Pierrelune** : village de carriers, au pied d'une colline aux pierres levées ;
  - **Hautegarde** 💬 : une **forteresse vivante**. Hautes murailles grises, rues pavées en pente, marché animé, bannières de la Guilde. La **cathédrale blanche** de l'Église domine tout. Les riches vivent **en haut** (cathédrale, Guilde), les pauvres **en bas** (lavoirs, Ternes, le Puits aux Rats) ;
  - le **Bois des Murmures** et la **Vieille Route** (5 zones, voir `plans/DISTANCES.md`) ; à mi-chemin, le **Relais du Vieux Pont** (auberge de Bertille, où Sept se repose parfois) ;
  - des fermes isolées ;
  - un camp de gobelins.
- **Créatures :** gobelins, loups, sangliers, slimes de rosée, araignées des bois, treants malades.
- **Donjons :**
  1. **La Crypte des Racines** (prologue) : la salle secrète du Système et le cocon de Sept.
  2. **Le Puits aux Rats** : une petite Brèche dans le bas quartier de Hautegarde (première mission avec Lysa).
  3. **La Mine Chantante** : une vieille mine de nains près de Pierrelune. Ses cristaux bleus et verts « chantent » des souvenirs de Sylve. Énigmes : frapper les cristaux dans l'ordre des souvenirs chantés ; wagonnets et rails.
  4. **La Brèche de la Carrière** (Pierrelune) : une petite catastrophe, arrêtée par les Faucons d'Aubenor (rang A), avec le renfort d'un Arpenteur de rang S (style à voir).
  5. **La Brèche Rouge de Valcreux** : le mini-final du chapitre 1. Une Brèche déborde sur le village du héros.
- **Boss :**
  - **La Reine des Rats** (Puits aux Rats) et **le Gardien des Chants**, un golem de cristal (Mine Chantante) ;
  - **Le Roi des Racines Pourries** (Brèche Rouge de Valcreux) : un treant infecté, un cauchemar de Sylve qui « oublie » qu'elle protégeait la vie ;
  - **Gorn**, chef gobelin (un ennemi récurrent et comique au début, moins à la fin).
- **Quêtes secondaires (exemples) :**
  - *« La lettre jamais envoyée »* : un vieux soldat et le fils qu'il n'a jamais revu.
  - *« Le loup blanc »* : un loup protège une portée. Tu peux le tuer pour sa fourrure rare ou l'épargner ; il réapparaît plus tard.
  - *« Les moutons qui comptent »* : comique, une fermière dont les moutons disparaissent par Brèche miniature.
- **Événement majeur** 💬 (changé le 2026-12-06) : la **Brèche Rouge de Valcreux**, le soir où le héros rentre voir Aldren. **Premier choix lourd :** sauver les villageois ou poursuivre le monstre. Sauver = moins d'expérience, moins de dégâts, un village reconnaissant. Poursuivre = un grand gain de puissance, plus de maisons brûlées et de blessés, un village qui te garde rancune. Dans les deux cas : **Maître Aldren meurt**, des villageois sont **disparus**, et une **cicatrice** de cristaux rouges reste à la Lisière. (Pierrelune n'a plus qu'une petite catastrophe : la Brèche de la Carrière.)

### 5.2 Tourbières d'Ombrebrume (chapitre 2) — Nyxa

- **Paysage :**
  - marais violets et brouillard permanent ;
  - lucioles, maisons sur pilotis ;
  - cimetières engloutis.
- **Lieux :**
  - **Brumecombe** : village sur pilotis ;
  - **le Monastère des Dormeurs**, où des moines dorment depuis des années.
- **Créatures :** feux follets, crapauds géants, noyés, ombres-rêves.
- **Donjons :**
  - **Le Sommeil Profond** : on entre en dormant, et le donjon change selon tes peurs ;
  - **la Tour Noyée**.
- **Boss :** **La Dame du Sommeil**, un fragment de Nyxa qui veut juste qu'on la laisse dormir.
- **Événement :** **premier ordre du Système : « Achever la cible. »**. Vaincue, la Dame demande seulement qu'on la laisse dormir. L'encre tremble, l'ordre revient. Au coup final, une voix pleure, et Sept tombe à genoux : elle l'a entendue. La Dame laisse un Éclat violet et un murmure : *« Je viendrai dans tes rêves. »*

### 5.3 Monts de Korrun (chapitre 3) — Korrun

- **Paysage :**
  - pics enneigés et forges dans la roche ;
  - ponts suspendus, villes souterraines éclairées de lave.
- **Lieux :**
  - **Khaz-Morrun**, la cité Korrish ;
  - le village minier de **Ferronde**.
- **Créatures :** golems, wyvernes, vers de roche, gardiens de pierre.
- **Donjons :**
  - **La Forge Silencieuse** : la forge de Korrun lui-même, éteinte ;
  - **les Mines Interdites**.
- **Boss :** **Le Marteau Sans Bras**, une armure animée par la colère de Korrun.
- **Événement :** **assassinat du Grand-Maître Corwin**. Ses derniers mots : *« Ne fais pas confiance… aux fenêtres bleues. »* Kael accepte la « Bénédiction » de l'Église.

### 5.4 Désert de Sahr'Ka (chapitre 4) — Ishkar

- **Paysage :**
  - dunes rouges, oasis, cités de grès ;
  - tempêtes de sable, squelettes de géants.
- **Lieux :**
  - **Qasr-Ishkar**, la cité-arène ;
  - les camps de clans ;
  - le marché aux esclaves de la Ligue.
- **Créatures :** scorpions, salamandres, djinns de chaleur, vers des sables.
- **Donjons :**
  - **L'Arène Éternelle** : des combats d'épreuves ;
  - **le Cœur-Brasier**.
- **Boss :** **Ishkhan, le Dernier Champion**, un guerrier-souvenir qui combat depuis mille ans parce qu'Ishkar « veut encore ».
- **Événement :** **trahison de Lysa**. Elle livre Sept à l'Église. Si ta relation avec elle est très haute, elle hésite et te laisse un indice pour la retrouver.

### 5.5 Côte des Souvenirs (chapitre 5) — Vaëlis

- **Paysage :**
  - falaises, ports, phares ;
  - mer turquoise et, sous l'eau, des villes englouties d'Ascalon.
- **Lieux :**
  - **Port-Salvane** ;
  - l'île-prison de l'Église, **Bastion-Gris**.
- **Créatures :** sirènes-souvenirs, crabes géants, pirates, léviathan.
- **Donjons :**
  - **Les Archives Englouties** : la bibliothèque d'Ascalon ;
  - **Bastion-Gris**.
- **Boss :** **La Marée qui se Souvient**, Vaëlis qui revit sans fin le raz-de-marée.
- **Événement :** **grande révélation n° 1**. Le Système est le Métier à Dieux. Monter de niveau tue les dieux. Sauvetage de Sept. Garrek peut mourir ici.

### 5.6 Archipel Céleste (chapitre 5, 2e partie) — Zéphyrine

- **Paysage :**
  - îles flottantes, cascades qui tombent dans le vide ;
  - dirigeables, ruines aériennes.
- **Lieux :**
  - **Nuée-Haute**, la ville des cartographes ;
  - l'**Observatoire Brisé**.
- **Créatures :** griffons, raies du ciel, élémentaires de vent.
- **Donjons :**
  - **La Spirale des Vents** : une tour verticale ;
  - **l'Œil de la Tempête**.
- **Boss :** **Le Roc Sans Ailes**, un oiseau-dieu enchaîné, et le **duel contre Kael**.
- **Événement :** **grande révélation n° 2**. Le Voyageur Gris est Zéphyrine. Séraphin est Ordo Ascaris. Et le héros n'est pas un accident : c'est un **Réceptacle** fabriqué pour que Séraphin puisse un jour **prendre son corps**.

### 5.7 Terres Brisées et Aubenor (chapitre 6, avec la finale) — Aurel

- **Paysage :**
  - un continent fissuré ;
  - le ciel déchiré en permanence ;
  - les ruines titanesques d'Ascalon ;
  - le palais d'os de la Reine Pâle.
  - Puis **Aubenor**, la capitale blanche et dorée, si belle qu'elle en est inquiétante.
- **Donjons :**
  - **Le Palais Pâle** ;
  - **le Cœur du Métier** ;
  - **la Cathédrale-Cœur** (sous Aubenor).
- **Boss :**
  - **Morvane**, si tu la combats ;
  - **Kael, Champion de l'Aube**, s'il n'a pas été sauvé ;
  - **Séraphin / Ordo Ascaris**, en 3 phases.
- **Événement :** guerre ouverte. Le roi meurt. Choix : t'allier à la Reine Pâle, ou à l'Église (avant de comprendre). Puis la finale.

---

## 6. Estimation du jeu complet

| | Région 1 seule (1re version jouable) | Jeu complet (7 régions) |
|---|---|---|
| Durée de jeu | 4 à 6 h | 40 à 60 h |
| Villes / villages | 3 | ~25 |
| Donjons | 4 Brèches + la Crypte | ~22 |
| Boss | 5 (dont Gorn) | ~25 |
| PNJ avec dialogues | ~25 | ~250 |
| Taille sur le disque | ~150-300 Mo | ~800 Mo à 1,5 Go (surtout musiques et sons) |

C'est un projet de **très longue durée** pour un jeu complet.
On construit **région par région**, chacune jouable et testée avant de passer à la suivante.

