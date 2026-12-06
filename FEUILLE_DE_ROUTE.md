# Feuille de route d'Odyssey

C'est **notre fichier pour communiquer** : tu y écris tes demandes, j'y écris mes questions et l'avancement.
Je le lis **très souvent** (au début de chaque étape). Tu peux tout modifier : déplacer, ajouter, barrer une ligne.
**Tes rapports de test** vont dans **`RAPPORTS.md`** (j'y réponds point par point), pour que ce fichier reste court.

**Légende :** ✅ fait · 🔨 en cours · ⬜ à faire · ⏸️ mis de côté · 💬 ta demande, traitée (ma réponse en dessous)

---

## 📍 REPRISE (mis à jour à chaque étape : si Claude s'arrête d'un coup, tout est ici)
- **Dernière mise à jour :** 2026-12-06, nuit. **Mode : DUO.**
- **Enregistré sur GitHub :** v0.1 ; sac, coffres, animaux, lampes, combat + cœurs, éléments ; village d'essai (F1/F2/F12) ; émotes et marqueurs de quête ; boîte de dialogue corrigée ; créateur fixe + Annuler ; **menu de départ (développeur)** + « Commencer l'histoire » ; look rechargé ; **1 703 sons et musiques** ; **110 packs graphiques LPC** (261 tests).
- **Aussi enregistré :** chapitre 1 détaillé (bible) ; sons dans le jeu + juke-box ; boutique + journal (J) ; météo + saison (F11) ; décors plus vivants (307 tests).
- **À corriger après les agents :** textes du jeu encore en métaux (« Rang Fer » dans lisiere.gd et dialogues/valcreux.gd, livre et journal dans catalogue_objets.gd).
- **⏸️ PAUSE (2e, demandée le 2026-12-07).** Bible (rangs E à S, Guilde des Arpenteurs) : ✅ enregistrée. 5 agents arrêtés en plein travail, **NON enregistré, peut-être incomplet** (le jeu peut afficher des erreurs ; ne pas tester avant la reprise) : 1. combat complet ; 2. sauvegarde + menu pause (Échap) + autels ; 3. dialogues à choix + liens + PNJ qui parlent de la météo ; 4. boutique retouchée + piles 99/20/1 + miroir dans l'Atelier + petits objets traversables ; 5. monde vivant (eau, herbes, flaques, vent, PNJ et météo) ;
- **En cours :** les dialogues à choix (repris seuls : le plus important pour le prologue). Les 4 autres (combat, sauvegarde, boutique, monde vivant) restent arrêtés.
- **À la reprise (Claude) :** relancer ces 4 agents (« reprends là où tu t'es arrêté »), puis tous les tests, captures, enregistrer, « quoi tester ».
- **Ensuite :** menu du héros à onglets (sac, équipement, tenue, stats et pouvoirs, journal, liens), plus d'animaux en forêt, puis l'histoire (prologue).
- **Questions en attente :** celles que l'agent du chapitre 1 proposera.
- **Quoi tester :** voir la fin du dernier message de Claude, ou `RAPPORTS.md`.

---

## 📬 1. TES DEMANDES POUR CLAUDE (écris ici)

> Écris une ligne ci-dessous (ou n'importe où dans le fichier, en commençant par `#*`). Les longs rapports : dans `RAPPORTS.md`.

- (vide : écris ta prochaine demande ici)

- Ce que je comprends pas, c'est que, commence c'est possible que je ne peux toujours pas mettre de pause pour changer les parametres, donc à chaque fois je dois relancer le jeu? Comment ça t'a échapé.

- Pourquoi le dossier "donnees" est vide, quelle est sa fonction, des dossier qui n'apportent rien? revois les dossier, il faut mieux les structurer, tous. Tu peux le faire plus tard, mais tu le fait sans que je te le demande encore.

**Dernières demandes traitées** (les anciennes sont tout en bas) :
- 💬 « Utilise des system prompts pour communiquer et expliquer aux agents : c'est plus performant et efficace pour vous, non ? J'ai vu que tu leur parlais en user prompt. » → ✅ Oui ! 3 agents Odyssey créés, avec toutes les règles dans leur system prompt (`.claude/agents/`) : **odyssey-dev** (code), **odyssey-ecrivain** (bible, histoire), **odyssey-testeur** (joue et cherche les bugs). Je n'ai plus qu'à leur donner la tâche.
- 💬 « Quand tu reprends, reprends d'abord les tâches que tu n'as pas pu finir, puis lis mes modifications. » → ✅ C'est ce que je fais à chaque reprise (agents relancés, puis lecture complète).
- 💬 « Un arbre de l'histoire en page web, pour que je puisse modifier l'histoire ; il pourrait aller sur le site abandonné. Après la v1 : rappelle-moi le site, je te dirai comment il doit être, ou tu me proposeras des illustrations. » → ✅ Noté dans « Ensuite (après la v1) ». Je te le rappellerai. (Il existe déjà un graphe des personnages : `bible/graphe.html`, qu'on pourra étendre.)
- 💬 « Les questions sur la route du jeu se posent ICI ; RAPPORTS.md, c'est pour les rapports et les tests. » → ✅ Compris : mes questions iront dans la partie 2 ci-dessous.
- 💬 « Ajoute plus de petites versions si besoin. Je ne peux pas savoir quand changer ou archiver une version, mais je sais ce qui manque ou ne va pas. Tu gères l'avancement des versions, tu as juste besoin de mes ressentis. » → ✅ Je gère les versions (partie 4).
- 💬 « Des bugs peuvent m'échapper car je ne suis pas testeur : mieux vaut un agent spécialisé, puis moi en joueur normal. » → ✅ Ajouté : avant chaque version, un **agent testeur** joue et cherche les bugs ; toi, tu testes ensuite en joueur.
- 💬 « Pourquoi les raretés sont-elles dans "Ensuite" ? Elles ne seront pas dans la v1 ? » → ✅ Bonne remarque : les raretés 1 à 4 (Commune → Épique) sont **dans la v1**, les autres plus tard. Déplacé dans la partie 4.
- 💬 « La partie Idées est trop loin : supprime-la ou déplace-la, et récupère mes idées. » → ✅ Déplacée juste après « Où on en est ».
- 💬 Ton rapport du soir → réponses dans `RAPPORTS.md`.
#* Les demandes qui datent, ou qui font partie d'une ancienne vertion devrais aller toute en bas, car la liste est long là, ça prend de l'écran. 
---

## ❓ 2. MES QUESTIONS POUR TOI (réponds sous chaque question)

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

## 🔀 MODES DE TRAVAIL 💬 (2026-12-06)
- **MODE AUTO** : Claude travaille seul et avance en boucle, sans rien te demander (règles ci-dessous). Il te dit ce qu'il a fait et quoi tester.
- **MODE DUO** : comme avant : questions, choix, explications, validation.
- Tu changes de mode en écrivant simplement « MODE AUTO » ou « MODE DUO ». **Mode actuel : DUO.**

## 🌙 TRAVAIL EN AUTONOMIE (= MODE AUTO)
- Claude avance seul vers la **version 1 complète**, **sans l'archiver** : tu la testeras.
- Il continue après chaque limite de tokens (reprise automatique), jusqu'à ce que tu l'interrompes.
- **Intégration** : une fonction qui marche au bac à sable (tests + images vérifiées) va dans le jeu sans attendre ta validation. Chaque étape est enregistrée sur GitHub, on peut revenir en arrière.
- **Combat** : sur un **écran de combat séparé** (transition avec zoom), comme Pokémon ou Final Fantasy.
- **Sons et musiques** : Claude télécharge lui-même des packs gratuits (licences libres, notées dans les crédits).
- **Créateur de personnage** 💬 « le plus détaillé possible, donc tout, voire plus ».
- **Après la v1** : tant que tu ne m'interromps pas, je continue à **polir le jeu** (corriger, vérifier en boucle, améliorer les détails).

## 📌 3. CONSIGNES PERMANENTES

- **Noms** : je décide les noms des villes, objets, PNJ, antagonistes, etc., sauf si tu les changes.
- **Liberté** : tu me laisses de la liberté de design et de conception.
- **Essais** : toute nouvelle fonction est essayée **d'abord au bac à sable**, puis intégrée (voir « Travail en autonomie »).
- **Avancer** 💬 : plusieurs fonctions en parallèle ; si je reviens trop souvent sur un même problème, je passe à autre chose et je te le dis.
- **Communication** : par ce fichier (très souvent) et `RAPPORTS.md`.

---

## 🎯 4. OBJECTIF : VERSION 1 = UN VRAI JEU FINI (prologue + chapitre 1)

💬 « La v1 doit être une version jouable, comme si on pouvait la publier : toutes les fonctions principales du prologue et du chapitre 1, bien faites et détaillées. » (le jeu reste personnel, pas de publication prévue)
→ Oui. La v1 comprend donc le **chapitre 1 entier** (pas seulement son début) et toutes les fonctions ci-dessous.

### Contenu de la version 1
- **Lieux** (avec de **vraies distances** entre eux, voir `plans/DISTANCES.md`) :
  - Valcreux (village, champs et moulin, lisière) ;
  - Bois des Murmures ; Crypte des Racines (donjon tutoriel + salle secrète) ;
  - Vieille Route (plusieurs zones, avec un relais) ;
  - Hautegarde : le quartier de la Guilde et ce dont le chapitre 1 a besoin.
- **Histoire** : le prologue complet (étapes 1 à 10 de `bible/03_scenario.md`), puis **tout le chapitre 1** (Guilde, rang E, Lysa, Brèches, Gorn et ses gobelins, jusqu'à la fin du chapitre).
- **Scènes animées** 💬 : de vraies cinématiques (caméra, gestes, émotes, effets, portraits).
- **Petits détails vivants** 💬 : beaucoup de toutes petites quêtes (le chapeau de Léna, etc.).
- **Vie du monde** : PNJ avec horaires 💬 (« simples pour la plupart, mais on doit sentir qu'ils ne sont pas là pour décorer : vendeurs qui rangent, qui vont dormir »), pauses comme dans Pokémon, **animaux animés** (poules, chats, oiseaux), **ombres** qui suivent l'heure, lampes bien placées, panneaux avec les vraies directions.
- **Personnages** : Maître Aldren, Sept, Kael et ses 2 coéquipiers, ~12 villageois, Lysa, les gens de la Guilde, Gorn et sa bande.
- **Systèmes nécessaires** :
  - créateur de personnage (le plus détaillé possible) ;
  - **taille du texte réglable** (petit à très grand) ;
  - dialogues avec choix simples + petites voix ;
  - combat tour par tour 💬 (on repart de l'ancienne version, amélioré au bac à sable) : nom, niveau, barre de vie, éléments ;
  - le Système 💬 (j'ai la liberté ; version simple d'abord au bac à sable pour ton rapport) ;
  - **3 cœurs** au début, qui augmentent ; **armures** de plusieurs classes avec bonus (comme Minecraft) ;
  - sac qui grandit (besace → sacs → stockage du Système) ; **ramasser des objets** ;
  - **coffres et bibliothèques** avec inventaire (prendre des livres, des objets), comme Minecraft 💬 (essentiel) ;
  - **améliorer les objets** avec les Éclats (comme Minecraft) ;
  - la souris dans les menus, le sac (glisser-déposer), le combat et les dialogues ;
  - **journal de quêtes** avec la liste de toutes les missions, leurs détails et leur nombre (« 12 / 40 ») ;
  - **plusieurs sauvegardes** (parties) dans le menu principal ;
  - carte du monde en parchemin (reçue à la Guilde) ;
  - sons et musiques de ces lieux ;
  - **raretés** 💬 : les 4 premières dans la v1 (voir ci-dessous), les autres plus tard.

**Raretés des armes**, de la moins puissante à la plus puissante :
  1. Gris : Commune
  2. Vert : Atypique
  3. Bleu : Rare
  4. Violet : Épique
  5. Orange : Légendaire
  6. Cyan (bleu clair) : Exotique, une arme spéciale avec un effet particulier.
  7. Or : Mythique, une arme très rare, souvent obtenue auprès d'un boss ou lors d'un événement.
  8. Rouge : **Primordiale** 💬 (tu m'avais laissé décider ; décidé le 2026-12-04)
  9. Noir : **Abyssale** 💬 (décidé le 2026-12-04)
  10. Blanc : **Divine** 💬 (décidé le 2026-12-04)
  → **Dans la v1 : 1 à 4** (Commune, Atypique, Rare, Épique). 5 à 10 : plus tard.

### Fonctionnalités débloquées au fil de l'histoire
| Moment de l'histoire | Ce qui se débloque |
|---|---|
| Début (Valcreux) | marcher, courir, parler, examiner, ramasser, menu (sac, réglages), pièces + **mini tutoriel** |
| Entrée dans la Crypte | combat de base, SANS le Système (attaquer, se défendre, objet, fuir) + **mini tutoriel de combat** |
| Le cœur de verre | **le Système** : fenêtre de statut, niveaux, points de stats, Éclats |
| Victoire sur le Gardien | 1re compétence ; **Sept** rejoint le héros |
| Retour à Valcreux | sauvegarde libre, journal de quêtes, boutiques, coffres |
| Inscription à la Guilde | rang E, tableau des missions, Brèches, carte du monde |
| Rencontre de Lysa | combat en équipe : chaque compagnon a **ses propres attaques**, on peut **le soigner**, il peut **garder 1 ou 2 objets** |
| Chapitre 1-2 | gemmes, amélioration des objets |

### Les étapes (petites versions) jusqu'à la version 1
| Version | Nom | Ce qu'on doit pouvoir faire |
|---|---|---|
| 0.1 | Valcreux vivant | Valcreux complet (3 zones), jour/nuit, villageois avec horaires et pauses, parler, entrer dans les bâtiments importants, taille du texte. |
| 0.2 | Le réveil | Créateur de personnage, ouverture animée, journée au village (étapes 1 à 3), dialogues avec choix, ramasser, sac, coffres et bibliothèques, ombres, animaux, panneaux et lampes revus. |
| 0.3 | La Crypte | Bois des Murmures (vraie distance, rebords à sauter), Crypte, combat (barres de vie, éléments), 3 cœurs, cœur de verre, le Système, Sept, le Gardien (étapes 4 à 9). |
| 0.4 | Le retour | Fin du prologue (étape 10), plusieurs sauvegardes, journal de quêtes complet, boutiques, armures, sac qui grandit. |
| 0.5 | La Guilde | Vieille Route (plusieurs zones + relais), quartier de la Guilde, rang E, carte du monde, Lysa, 1re Brèche en équipe, Éclats et amélioration. |
| 0.6 | Chapitre 1 | Le reste du chapitre 1 : missions de la Guilde, Gorn et ses gobelins, fin du chapitre. |
| 1.0 | Version 1 | Tout est peaufiné : sons, musiques, effets, détails vivants partout, aucun bug connu. |

**Pour passer à la version suivante, il faut :**
1. tout ce qui est écrit dans la ligne de la version est **jouable du début à la fin** ;
2. **tous les tests automatiques réussissent** (et chaque nouvelle fonction a ses tests) ;
3. **tu as testé** ;
4. **aucun bug bloquant n'est connu** : un **agent testeur** joue d'abord et cherche les bugs, puis tu testes en joueur normal 💬.

💬 **C'est Claude qui gère les versions** (quand passer à la suivante, quand archiver, ajouter des petites versions si besoin). Toi, tu donnes tes ressentis : ce qui manque, ce qui ne va pas.

### Pas dans la version 1 (plus tard) 💬 « oui, ça peut attendre »
- arbre de compétences complet, Éveils, raretés au-delà d'Épique ;
- romance, autres régions, fins, Hautegarde complète, artisanat ;
- **dialogues profonds** (jusqu'à 6 choix, sujets débloqués par l'amitié) ;
- **objets posés au sol** (ils restent, se reprennent, peuvent être volés) ;
- familiers qui suivent et combattent.

---

## 🔨 5. OÙ ON EN EST (version 0.1 « Valcreux vivant »)

### En ce moment
- ✅ **Pont** large, aligné et centré (tu l'as trouvé « plus naturel »).
- ✅ **Champs et moulin** (sortie SUD) : moulin à roue animée (Bertrand), ferme des Gaudin (Margot), étang, épouvantail et chapeau de Léna, poulailler, verger, ruches, ponton (Tobias), lavoir (Pia), Gilles, pierre secrète, barrière à l'est.
- ✅ **La Lisière** (sortie NORD) : Vieux Chêne, Willem, cabane d'Ysolde, camp d'Osric, gué et clairière cachée, arbre creux, 2 petits détails vivants.
- ✅ **Scènes animées** (village d'essai **F2**, chemin du sud ; touches **1** et **2**). Reste : portraits, son.
- ✅ **Horaires des villageois** (Valcreux, champs, lisière) : chacun a son métier, rentre le soir et dort la nuit (tableau dans le rapport du jour). Répliques du soir. Tes corrections : PNJ qui reprennent leur direction, plus lents (2 cases/s), pauses comme Pokémon, porte qui s'ouvre (noir) et fondu en entrant.
- ✅ **Créateur de personnage** (**F2**, Atelier du créateur) : 4 onglets, 38 coiffures, 20 couleurs de cheveux, 24 couleurs de tissu, barbe, capes, armures... Crédits dans `CREDITS.md`.
- ✅ **Taille du texte** (**F2**, panneau « Taille du texte ») : petit / normal / grand / très grand (« normal » 25 % plus grand qu'avant).
- ✅ **Ombres** qui suivent l'heure : essayées au bac à sable, puis **activées dans Valcreux, les champs et la lisière**.
- ✅ **Combat** (bac à sable : **F2** puis chemin de l'est, enclos « Arène d'entraînement » à droite du pont) : écran séparé, nom / niveau / barre de vie, 7 éléments (tableau dans `bible/01_monde.md`, modifiable), attaquer / défendre / objet / fuir, souris.
  - ✅ Poli (2026-12-05) : l'attaquant s'arrête devant sa cible (selon sa vraie largeur) ; vrai coup d'épée et blessure du héros créé ; « [E] Combattre » sur les mannequins ; 3 cœurs = 60 PV (1 cœur = 20 PV, règle dans la bible « Vie et armures ») sur la fiche et en haut à gauche de la carte avec les pièces ; fiche qui tremble après un gros coup ; « Le loup attaque ! ».
- ✅ **Distances du monde** : `plans/DISTANCES.md` (temps de marche voulus, règles des sorties).
- ✅ Bug corrigé : pendant un changement de carte, un personnage pouvait se ranger dans l'ancienne carte (vu sur les captures, test ajouté).
- ⬜ Le look du créateur n'est pas encore chargé au lancement (ce sera dans l'ouverture de la 0.2).
- ⬜ Crédits des packs LPC « bluecarrot » (ferme et cultures).
- ✅ **Ramasser, sac, coffres et bibliothèques** (comme Minecraft) : essayés au bac à sable (F2 puis chemin de l'est, en bas au milieu), puis mis dans le jeu (coffre et livres chez Aldren, livres d'Ysolde, pommes du verger, cèpes et trèfle à la Lisière). Sac : touche **I** ou **Tab**. 22 tests.
- ⬜ Ensuite : dialogues avec choix, animaux, lampes et panneaux revus, ouverture animée.
- ✅ **Touches de test et village d'essai** (2026-12-06, ta demande « Scénario F1 ») :
  | Touche | Effet |
  |---|---|
  | **F1** | le vrai jeu (Valcreux) |
  | **F2** | le **village d'essai** : on marche vers chaque bac à sable — **est** : bac à sable principal (arène, sac et coffres, animaux, ombres, pont) ; **nord** : horaires des villageois ; **sud** : scènes animées (touches 1 et 2) ; **ouest** : émotes et marqueurs de quête, Atelier du créateur (porte, E) et panneau « Taille du texte » (E) |
  | **F12** | +2 heures |
  - Chaque bac à sable reste **séparé** (petit et rapide) et a une sortie à **gauche** qui ramène au village. Panneau d'accueil + panneau de direction calculé. Les anciennes touches F3 à F7 n'existent plus.


## 💡 IDÉES (pas encore décidées)

> Ajoute ici tes idées : on décidera ensemble quand les faire.
- Une barre, pour recuperer de la force, pour courir. En gros, ne pas pouboir courir à l'infini, cela rendra le jeu plus réaliste?


- 💬 **Émotes et marqueurs** (« les émotes ont du potentiel ») : « ! » doré = mission, « ? » = rendre compte, émotions dans la journée (peur, chant, colère, sommeil), réactions à tes actions. Inspiré de Stardew Valley et Pokémon. → ⬜ Prévu (v0.2).
- 💬 **Monde vivant** : beaucoup d'objets et d'animaux, variés selon le lieu (village, ville, région, maison). → ⬜ Grand stock d'objets LPC à télécharger.
- 💬 **Grandes villes** : plus ou moins de monde selon l'heure, des choses à voir tous les quelques pas.
- 💬 **Petits services** : rares, et toujours avec un intérêt (récompense, amitié, mission).
- **Recherche du 2026-12-05 (jeux du genre)** :
  - porte qui s'ouvre (animation + son) ;
  - sons de pas selon le sol (bois sur le pont) ;
  - fumée des cheminées ;
  - papillons le jour, lucioles la nuit ;
  - eau animée, herbe qui bouge, oiseaux qui s'envolent ;
  - petites phrases des villageois au passage (bulles, sans boîte) et émotes (« ! », « ... ») ;
  - sons d'ambiance (rivière, oiseaux, grillons) ;
  - pluie ;
  - « bips » de texte doux (désactivables), texte qui fait une petite pause aux points, maintenir E pour un texte rapide.
- 💬 **Jeter des objets** : ils restent visibles au sol et ne disparaissent pas. On peut les ramasser à nouveau ; ils peuvent être volés en notre absence, sinon ils ne bougent pas.
  → Noté dans « Pas dans la version 1 » (objets posés au sol).
- 💬 **Souris** : dans les menus, l'inventaire (agrandi grâce à des grimoires ou des sacs ?), le choix de l'ennemi à attaquer, etc.
  → Pris en compte dans la version 1 : souris dans les menus, le sac (glisser-déposer), le combat et les dialogues. Le sac grandit avec des sacs, puis avec le stockage du Système.
- 💬 **Moins de choix de conversation** : dans l'ancienne version, on avait tout de suite 6 choix qui se répétaient.
  - On garde 2 choix au début d'une conversation, ou plus si ça a un intérêt.
  - Jusqu'à 6 choix seulement pendant une conversation profonde.
  - Chaque PNJ peut devenir profond, mais petit à petit : des choix se débloquent avec les quêtes, l'amitié, etc.
  - Le choix « insulter » était trop fort par rapport aux autres et mal fait.
  → Pris en compte : 2 choix simples dans la version 1. Les « dialogues profonds » sont prévus plus tard, avec des tons mesurés à la place d'« insulter ».

---

## ⬜ 6. ENSUITE (après la version 1)

- ⬜ 💬 **Arbre de l'histoire en page web** (modifiable par toi), peut-être sur le site mis de côté : Claude te le rappelle après la v1 ; tu diras comment le site doit être, ou Claude proposera des illustrations.
- ⬜ Plus de choix dans le créateur de personnage.
- ⬜ Plus d'éléments (Glace, Poison, Vent, Métal, Esprit...).
- ⬜ Suivre la conception du jeu (partie 9) et réaliser un jeu complet. Ensuite, tu décides ce qu'il faut modifier ou changer, ce que j'ai mal fait, les bugs, etc.




---

## 📜 7. DÉCISIONS PRISES

### 2026-12-06 (ton rapport, détails dans `RAPPORTS.md`)
- **Rapports de test** : dans `RAPPORTS.md` (nouveau fichier). Ce fichier-ci reste court.
- **Style** : on reste **médiéval-fantasy** (ressources LPC, histoire). Le confort « moderne » en version fantasy (temple de soin, garde-manger...).
- **Système** : fenêtres en parchemin, encre d'or et runes (pas de bleu futuriste).
- **Ressources** : pièces (dès le début), gemmes (chapitre 1-2), points de compétence, **Éclats** (seulement pour améliorer les objets).
- 💬 **Pas de Faim, plus d'absorption** dans l'histoire : les fins dépendent des autres choix clés et des relations (bible en cours de réécriture).
- 💬 **Cœurs validés** : 1 cœur = 20 PV, 3 cœurs au début, armures = demi-cœurs gris, soin lent hors combat et complet en dormant.
- 💬 **Éléments** : noms simples comme Pokémon (Feu, Eau, Plante, Terre, Foudre, Lumière, Ténèbres) ; 7 pour commencer, d'autres plus tard.
- 💬 **Style** : on reste médiéval-fantasy, pas d'essai moderne.
- 💬 **Modes de travail** : MODE AUTO / MODE DUO. En DUO : le plus de questions et de choix possible pendant que tu es là (pas pour ce que Claude gère seul).
- 💬 **Priorités** : rassembler le maximum de ressources, s'organiser, polir les bases en **mode test**, PUIS l'histoire. Le jeu s'ouvre en mode test (pas l'intro à chaque lancement) ; l'histoire est accessible depuis le mode test.
- 💬 **Histoire** : fins mises de côté ; Claude gère l'histoire jusqu'à la fin du chapitre 1, avec un mini-final.
- 💬 **Lancement** : un **menu de développeur** (Village d'essai par défaut, Valcreux libre, Commencer l'histoire, Aller à une étape). Il deviendra le menu principal.
- 💬 **Ressources à rassembler** : ville et quartiers, intérieurs, nature et donjons, monstres et sons (tout).
- 💬 **Fin du chapitre 1 = grand événement à Valcreux** : le héros y retourne pour une raison précise, et une Brèche déborde sur le village. Choix « **sauver ou poursuivre** ». Séquelles : **lieux détruits**, **un personnage meurt**, **blessés et disparus**.
- 💬 **Durée de la v1** : environ 4 à 6 h (sans l'exploration libre).
- 💬 **Difficulté** : fixe et **exigeante** (préparer son équipement et ses éléments pour les boss).
- 💬 **Histoire du chapitre 1** (détails dans `bible/03_scenario.md`, en cours d'écriture) :
  - Aldren meurt à Valcreux ; il parle de la mère du héros (Amaëlle, ses lettres) et de son mystérieux père (un héros très puissant, mystère long).
  - Le héros revient grâce à une lettre d'Aldren, impatient de lui raconter ses progrès.
  - Pierrelune : petite catastrophe en milieu de chapitre, sauvée par une équipe célèbre de rang Or.
  - Kael disparaît ; il reviendra dans un futur chapitre sur « les Transformés ».
  - Lysa : belle, vive, mystérieuse, douée en tout ; elle trahira le héros, le regrettera et l'aidera.
  - Sept : compagne, mais parfois à l'abri chez quelqu'un ; l'histoire a besoin d'elle.
  - Gorn : comique puis inquiétant. On garde Séraphin (le bug du Système), la Mine Chantante (cristaux qui chantent), la promotion au rang D.
  - Rituels du Système : débloqués seulement par des PNJ, quand on accepte ; certains avec la récompense annoncée.
  - Guidage : journal + marqueurs dorés + panneaux.
  - Après la catastrophe : maisons brûlées, cicatrice de la Brèche, reconstruction, musique triste, quêtes secondaires (l'histoire principale s'arrête là).
- 💬 **Sept, quand elle ne suit pas** : ça dépend du moment ; fatiguée après un trajet ou un événement, elle se repose à la maison du héros ou à l'auberge. Idée : on revient, elle n'est pas là, on la cherche, stressé… elle était dans un restaurant qu'elle adore, ou avec un nouvel ami. Pendant la catastrophe de Valcreux, elle est avec le héros et sent la Brèche.
- 💬 **Le héros parle seulement par des choix de réponses** : élément important pour les relations.
- 💬 **Lysa trahit au chapitre 4** (ta note `#*4` dans la bible, plus récente que ta réponse « chapitre 2 ») : avant, elle doute ; à la fin, les conséquences et la pression l'y obligent. Au chapitre 1 : relation + indices.
- ✅ **Chapitre 1 détaillé** : 18 étapes dans `bible/03_scenario.md` (environ 5 h, 6 h avec les quêtes secondaires), 8 quêtes secondaires, 5 Rituels donnés par des PNJ, tableau des affinités. La quête secrète pour sauver Aldren est supprimée (il meurt).
- → **Récompense « Légendaire » du choix Poursuivre** (ta note) : la v1 n'a que les raretés 1 à 4. Ma solution : un objet **Légendaire scellé** ; on l'obtient au chapitre 1, mais il se réveille plus tard (chapitre 2). Tu as ta récompense légendaire sans casser la règle. Dis-moi si ça ne te va pas.
- → **L'équipe de rang Or** : les noms proposés sont refusés. J'en propose d'autres dans la partie 2.
- 💬 **Décors** : Hautegarde = forteresse vivante ; météo + une saison par chapitre (fin de l'été / début de l'automne au chapitre 1) ; la Mine Chantante = cristaux qui chantent.
- 💬 **Bases à polir d'abord** : boutique + journal de quêtes, sons dans le jeu (Claude choisit les musiques ; un juke-box au village d'essai pour tout écouter), météo + saison au bac à sable, Valcreux/champs/lisière plus vivants avec les nouveaux décors.
- 💬 **Décisions du 2026-12-07** (détails dans `RAPPORTS.md`) : Guilde des **Arpenteurs** ; rangs **E à S** avec « + » et des rangs au-dessus du S ; petits objets traversables, gros = obstacles ; créateur = **miroir** dans l'Atelier ; **menu du héros à onglets** (sac, équipement, tenue, stats et pouvoirs, journal, liens) ; météo : certains PNJ rentrent, les autres en parlent et changent d'allure, le monde change (flaques, vent) ; eau animée, herbes qui s'écartent ; boutique : icône de pièce, prix en rouge, prix d'abord, piles selon l'objet (99/20/1) ; quête d'essai qui finit au don du pain ; prière de l'aube gardée ; père : on verra plus tard ; équipe de rang A + un rang S en renfort à Pierrelune (style à voir).
- 💬 **Jeu** : monstres visibles sur la carte (+ hasard dans les herbes et les donjons) ; points de stats à répartir à chaque niveau ; sauvegarde comme décidé (auto + libre dehors + autels dans les donjons, plusieurs parties) ; boutiques en fenêtre façon Minecraft.
- **Vie** : 3 cœurs au début ; armures de plusieurs classes avec bonus (comme Minecraft).
- **Monde** : de vraies distances entre les lieux (`plans/DISTANCES.md`), sorties loin des entrées.
- **Combat** : nom, niveau, barre de vie de chaque combattant ; éléments avec forces et faiblesses.
- **Plus tard** : familiers qui suivent et combattent (après la v1).
- **Bac à sable** = village d'entraînement rempli de fonctions à tester (arène de combat, coffres, Système simple...).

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
