# Odyssey : objectif de la version 1, avancement, idées

> Fichier de référence : Claude ne le relit qu'au besoin (pour économiser les tokens). Ce qui bouge est dans `FEUILLE_DE_ROUTE.md`.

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
- **Communication** : par ce fichier (très souvent) et `TABLEAU_EQUIPE.md`.

---

## 🎯 4. OBJECTIF : VERSION 1 = UN VRAI JEU FINI (prologue + chapitre 1)

💬 « La v1 doit être une version jouable, comme si on pouvait la publier : toutes les fonctions principales du prologue et du chapitre 1, bien faites et détaillées. » (le jeu reste personnel, pas de publication prévue)
→ Oui. La v1 comprend donc le **chapitre 1 entier** (pas seulement son début) et toutes les fonctions ci-dessous.

### Contenu de la version 1
- **Lieux** (avec de **vraies distances** entre eux, voir `docs/plans/DISTANCES.md`) :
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
  - **barre de vie façon Pokémon** pour tous, partout (remplace les cœurs, décidé le 08/12) ; **armures** de plusieurs classes avec bonus (comme Minecraft) ;
  - sac qui grandit (besace → sacs → stockage du Système) ; **ramasser des objets** ;
  - **coffres et bibliothèques** avec inventaire (prendre des livres, des objets), comme Minecraft 💬 (essentiel) ;
  - **améliorer les objets** avec des **minerais et matériaux récoltés** 💬 (plus d'Éclats, décidé le 2026-12-07) ;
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
| Le cœur de verre | **le Système** : fenêtre de statut, niveaux, points de stats |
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
| 0.5 | La Guilde | Vieille Route (plusieurs zones + relais), quartier de la Guilde, rang E, carte du monde, Lysa, 1re Brèche en équipe, Jin, amélioration avec les minerais. |
| 0.6 | Chapitre 1 | Le reste du chapitre 1 : missions de la Guilde, Gorn et ses gobelins, fin du chapitre. |
| 1.0 | Version 1 | Tout est peaufiné : sons, musiques, effets, détails vivants partout, aucun bug connu. |

**🟡 NOUVELLE LISTE PROPOSÉE le 14/12 (choix « A et B ensemble » : les fonctions d'abord, puis l'histoire, versions de taille égale ; sans date). Attend la validation d'Issouf sur le site Odyssey ; le tableau ci-dessus reste valable avant.**
- **0.1 Valcreux vivant** : comme aujourd'hui.
- **0.2 Les objets et les menus** : marcher, pousser, porter, sac, équipement, grand menu, journal, carte.
- **0.3 Le combat** : écran de combat, ennemis sur la carte, éléments, butin, niveaux.
- **0.4 La vie de tous les jours** : sauvegardes, boutiques, faim, sommeil, coffres, sons.
- **0.5 Les compagnons** : Lysa suit et réagit, combat à plusieurs, onglet « Équipe ».
- **0.6 Le réveil** : créateur de personnage, ouverture, journée au village (étapes 1 à 3).
- **0.7 La Crypte** : Bois des Murmures, Crypte, Sept, le Gardien (étapes 4 à 9).
- **0.8 Le retour** : fin du prologue (étape 10), Vieille Route et relais.
- **0.9 La Guilde** : quartier, rang E, première Brèche en équipe, Jin.
- **0.10 Chapitre 1** : missions de la Guilde, Gorn, fin du chapitre ; puis **1.0**, tout peaufiné.

**Numéros de version (ta règle du 08/12)** :
- **v1** = le chapitre 1 complet, tout ce qui était prévu, sans bug visible ; **v1.x** = de vrais changements (on reste au chapitre 1) ; **v1.x.y** = petits correctifs rapides (développement, corrections).
- **v2** = le chapitre 2 complet, et ainsi de suite jusqu'à **v6**. Après la v6, les numéros ne suivent plus les chapitres (extensions de la carte, mode en ligne...).
- Avant la v1 : les versions 0.1 à 0.6 du tableau ci-dessus.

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

## ⏭️ PROCHAINES ÉTAPES (dans l'ordre, mises à jour à chaque étape)

> 🌐 ✅ **Demandes pour les sites du 10/12 : toutes faites le 11/12** (notes repliées et récentes en haut, citer, doublons, types et filtres, onglets Décisions et Archives, « Ce qui t'attend » trié par urgence et par site, bacs à sable, Mes rapports : gravité en boutons, type obligatoire, tests à cocher, anciens rapports ; badge Vérificateur ; points gardés). ⬜ Attend ton choix A/B/C sur les versions (site Odyssey, ta demande sur les versions).
> 🌐 ⬜ **Demandes d'Issouf pour les sites (11 et 12/12), à faire, dans cet ordre** :
> 1. ✅ (14/12) Modifier une note déjà envoyée (site Odyssey) ; modifier et supprimer une réponse (3 sites, bloc `repondre.py`).
> 2. ✅ (14/12, sauf le tri par importance) Une note où Issouf a répondu remonte en haut et affiche « ⏳ en attente » même repliée ; réponses de Claude triées par importance, avec des choix en boutons.
> 3. ✅ (14/12) Pouvoir plier « Ce qui t'attend ».
> 4. « Citer » : plusieurs choses à la fois, avec une recherche ; recherche dans toutes les listes déroulantes longues, boutons pour les courtes.
> 5. « Mes rapports » : titre choisi avec des boutons (Jeu / Site, puis une précision), mêmes mots en filtres.
> 6. ✅ (14/12) « Bugs et idées » déplacé dans le site Équipe ; texte de la priorité plus clair ; sur un ticket d'Issouf, seulement « Fermer » et « Pas réglé ».
> 7. Retirer « ③ Décisions en un clic » ; remettre et améliorer « Où en est Claude » ; réunir Décisions et Archives.
> 🎮 ✅ **#6, pancarte des bacs à sable** (14/12) : le bac sélectionné reste à sa place dans la liste. À vérifier par Issouf.
> 🐞 ⬜ **Étape 2, bugs (Sonnet)** : #16 (l'objet porté ne se tourne que vers la gauche et le bas), #14 (grande pierre), #35 (caisses mal posées), #11 (changer d'onglet du menu avec la souris).
> 🖼️ ⬜ **Étape 3, nouvelles maquettes (Opus)**, d'après les choix du 14/12 : points de force du sac et style des menus (#32, #34) ; combat, bandeau puis losange (#9) ; plan de Valcreux en plus grand ; ponts comparés aux autres jeux (#36). Liste affichée sur l'accueil du site des choix (`EN_PREPARATION` dans `fabriquer_choix.py`).
> 🎮 ⬜ **Prêt à coder, choix faits** : sac A et coffres (#33, #29, #10 ; après la maquette des points de force), journal vide (#12), ennemis (#31), dormir B + C (#23).
> 🗂️ ✅ **Site des testeurs** (11/12) : `EQUIPE.bat` ouvre leur tableau, avec l'onglet « Mes rapports » (Chrome / Edge). ⬜ Issouf le teste avec son compte testeur ; ⬜ puis annonce à tous (NOUVEAUTES.txt + version stable). ⬜ Notes `#*` épinglées sur les sites. Détail : `docs/DECISIONS.md` (11/12).
> - **Jeu (idées, après la version)** : mini-jeu avec « pousser » (labyrinthe, puzzle) + portes et coffres à clé, au bac à sable.
> 🔒 **Liste FIXÉE (ta règle du 08/12)** : on finit ce qui est prévu pour la version en cours. Tes nouvelles idées vont dans 💡 IDÉES et ne se font qu'**après la validation** de la version (sinon on ne finit jamais).
1. ✅ **Écran de combat** (F4) : menu en croix à 2 niveaux (ZQSD choisit, E ouvre / attaque, A retour, Tab objets, Échap ×2 fuir), bulle de détails, ordre des tours en haut, plus de grand panneau en bas. ⬜ Reste : placement selon la situation (face à face / Pokémon / groupe) et décor selon le lieu.
2. ✅ **Barre de vie** à la place des cœurs : en haut à gauche dehors (chiffres + armure) et sur les fiches du combat ; rouge sous 25 %. ✅ Petite barre au-dessus des monstres et de Lysa sur la carte, quand ils sont blessés (Gemini, relu ; bacs à sable compagnons touche 3, combat touche 1).
3. ⬜ **Compagnons** : ✅ bac à sable (Lysa suit, parle, cadeau, attendre) → ⬜ combat à plusieurs, **chef d'équipe**, onglet **« Équipe »** dans le grand menu (à confirmer).
4. ⬜ **Personnages choisis** (Jin A, Lysa C, Sept AB1) posés au village d'essai ; puis d'autres propositions plus « manga » (Gemini).
5. ✅ **Gemini** : Tab qui complète les commandes du terminal ; barrière de l'énigme plus claire (rune + message).
6. ⬜ **Sons à choisir sur le site** (approche d'un PNJ, fatigue) ; ✅ sons de ramassage selon l'objet (Gemini) ; endurance : ✅ décidé (objets et repas) ⬜ à faire.
7. 🔨 **Grand menu (Tab)** : ✅ 1re étape (Tab fait le tour Sac → Héros → Journal, bande d'onglets, captures sur le site : style à choisir) ; ⬜ le héros et ses 8 emplacements, la bulle ; ✅ **l'équipement porté se voit sur le héros** (carte + menu, 08/12) ; ✅ **barre rapide** (toujours visible, 1 à 4) ; **F = porter / poser**.
13. ✅ **Rapport de Yanis (08/12)** : barre rapide cachée en dialogue, plus de 4 mains en portant (Gemini, relu, 08/12 soir) ; le héros regardait déjà l'ennemi.
14. ⬜ **Lysa qui suit le héros : pas naturel** (note d'Issouf, 08/12) : chercher comment font les jeux du genre (distance, petits arrêts, regards) avant de changer.
12. ✅ **Barre de vie en ROUGE** (ta demande du 08/12 : c'est mieux que le vert) : dehors, en combat et au-dessus des monstres (un seul bloc `BarreVie` à changer). Petite tâche pour Gemini.
10. ⬜ **Forêts denses du CH1** : maquettes sur le site des choix (zones et objets, légendes CH1 / H1).
11. ✅ **Partage avec un collaborateur** (`outils/partage/PARTAGE.md`).
8. ✅ Petits restes : ombre du tas de rondins, lueur de l'ange ; ⬜ fusion dans `main`.
9. ✅ **Rapport du 08/12 (après-midi)** : Voyager, tailles des menus, donner avec le sac, message visible, tirer (F) + rune « Remettre », nom des objets au sol et des PNJ, Sept AB1.

## 🔨 5. OÙ ON EN EST (version 0.1 « Valcreux vivant »)

### Objectifs de la version 0.1
- 🟡 Valcreux complet (3 zones : village, champs, lisière)
- ✅ jour/nuit (ombres qui suivent l'heure, lumières)
- 🟡 villageois avec horaires et pauses
- 🟡 parler (dialogues à choix, affinités)
- 🟡 entrer dans les bâtiments importants
- 🟡 taille du texte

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
- ✅ **Distances du monde** : `docs/plans/DISTANCES.md` (temps de marche voulus, règles des sorties).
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
- **(10/12) Une 2e version de distribution, avec plus de droits** (ex. faire des suggestions), à côté de celle des testeurs. Le compte caché `testeur` d'Issouf garde ce nom en prévision.
- 🌐 **Site « Odyssey » qui regroupe tout** (demande du 09/12, ✅ décidé, à faire PLUS TARD) : le site de suivi (https://claude.ai/artifact/G1weQPMvvGGK3a1zAsMKgb) devient le site principal, **nommé « Odyssey »**, avec des **onglets** ; le site des choix y est **intégré** (les gros morceaux s'ouvrent dans un onglet à part) ; liens vers les autres sites et les prochains. Pensé pour le **téléphone**. Il lit les fichiers du projet et Issouf peut **modifier** (enregistré dans la base, recopié par Claude dans les fichiers à chaque séance). Pages : **Feuille de route** (étapes, idées : ajouter, commenter, réordonner, « plus tard »), **État du jeu** (ce qui marche, avancement v1, version stable, tests, nouveautés, captures), **Histoire et PNJ** (personnages, lieux, quêtes, chapitres, commentaires), **Équipe** (testeurs, zones modifiables, envois, réserve de Gemini), **Bugs et idées** (déjà faite). Le tableau des testeurs (`TABLEAU_EQUIPE.html`) **reste à part** (les testeurs n'ont pas accès aux sites claude.ai).

> Ajoute ici tes idées : on décidera ensemble quand les faire.
- ✅ voulu (09/12) **Menu « Signaler un bug » dans le jeu** (Échap) : le jeu note tout seul la zone, la position du héros, l'heure du jeu et la version, et prend une capture ; le testeur écrit juste une phrase. À faire **après la version en cours** (liste fixée).
- ❌ abandonné le 09/12 (la page reste en lecture seule) : (09/12, site Odyssey) **Écrire son rapport directement dans `TABLEAU_EQUIPE.html`** (la page locale des testeurs) : formulaire + images glissées ou choisies, au lieu d'écrire dans le fichier. → Faisable sur Windows avec Edge ou Chrome (la page demande une fois le dossier du jeu, puis écrit elle-même `rapports/<prénom>.md` et copie les images) ; pas avec Firefox (souvent sous Linux) : le fichier resterait la solution de secours. ✋ Question posée à Issouf. Le tri, la recherche et le détail des tickets : ✅ faits le 09/12.
- (08/12) **Réalisme, pour PLUS TARD** (ta réponse à la question 2 ; on peut déjà préparer de petits choix sur le site quand tu as le temps, sans faire le gros) :
  - **vent** (arbres, herbes, linge, fumée, plus fort à l'orage) : un effet de rendu (shader), **≈ 4 à 6 h** ;
  - **sol mouillé et traces** (pas dans la boue et la neige, reflets dans les flaques) ;
  - **lumière par les fenêtres** des maisons, qui tourne avec l'heure ;
  - **animations des personnages** (s'asseoir, manger, travailler, dormir) : d'abord un essai au bac à sable, pour voir si c'est faisable ;
  - **saisons** : à essayer seulement s'il y a assez d'images LPC ;
  - **expressions des personnages** (sur le personnage lui-même ou en portrait) : à essayer au bac à sable ;
  - **villageois qui se souviennent** (de tes actes, rumeurs) : surtout de l'écriture.
- (08/12) Effets lumineux : lampes qui s'allument et s'éteignent dans certains lieux et sur les routes ; améliorer les effets en général (au bac à sable d'abord ; pour plus tard ou le MODE AUTO).
- (08/12) Histoire : propositions de Gemini pour Gorn et la Brèche Rouge, quand on reprendra l'histoire.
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
