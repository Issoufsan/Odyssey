# Odyssey : objectif de la version 1, avancement, idées

> Fichier de référence : Claude ne le relit qu'au besoin (pour économiser les tokens). Ce qui bouge est dans `FEUILLE_DE_ROUTE.md`.

## 🤝 FAÇON DE TRAVAILLER (14/12 : le MODE AUTO est supprimé)
- **Dans la version en cours, Claude enchaîne les étapes tout seul**, dans l'ordre de la route du jeu (ton choix du 17/12). Il te demande ton accord seulement pour une étape d'une version future. Tes choix sur les maquettes et les vraies questions passent toujours avant le code.
- **Intégration** : une fonction qui marche au bac à sable (tests + images vérifiées) va dans le jeu sans attendre ta validation. Chaque étape est enregistrée sur GitHub, on peut revenir en arrière.
- **Combat** : sur un **écran de combat séparé** (transition avec zoom), comme Pokémon ou Final Fantasy.
- **Sons et musiques** : Claude télécharge lui-même des packs gratuits (licences libres, notées dans les crédits).
- **Créateur de personnage** 💬 « le plus détaillé possible, donc tout, voire plus ».
- **Après la v1** : on continue à **polir le jeu** (corriger, vérifier, améliorer les détails), étape par étape, avec ton accord.

## 📌 3. CONSIGNES PERMANENTES

- **Noms** : je décide les noms des villes, objets, PNJ, antagonistes, etc., sauf si tu les changes.
- **Liberté** : tu me laisses de la liberté de design et de conception.
- **Essais** : toute nouvelle fonction est essayée **d'abord au bac à sable**, puis intégrée (voir « Façon de travailler »).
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

### Reste à prévoir (route du jeu : ce que Claude recommande par version, pas encore des étapes)
> Lu par le site Odyssey. Issouf y touche « En faire une étape » ou « Pas maintenant ». Enlever une ligne dès que c'est fait.
- 0.2 · Ouverture animée du jeu, avec ton personnage créé
- 0.2 · Journée au village (prologue, étapes 1 à 3)
- 0.2 · Lampes et panneaux revus
- 0.3 · Bois des Murmures (vraie distance, rebords à sauter)
- 0.3 · Crypte des Racines (donjon et salle secrète)
- 0.3 · Cœur de verre : le Système s'éveille, Sept rejoint le héros
- 0.3 · Combat contre le Gardien
- 0.4 · Fin du prologue (étape 10)
- 0.4 · Boutiques dans le vrai jeu
- 0.4 · Plusieurs sauvegardes (parties) dans le menu principal
- 0.5 · Vieille Route (plusieurs zones et un relais)
- 0.5 · Quartier de la Guilde à Hautegarde, rang E
- 0.5 · Carte du monde en parchemin
- 0.5 · Première Brèche en équipe, avec Jin
- 0.5 · Améliorer les objets avec les minerais
- 0.5 · Les Nains dans le jeu : petits et barbus (choix du 17/12)
- 0.6 · Missions de la Guilde
- 0.6 · Gorn et ses gobelins
- 0.6 · Fin du chapitre 1
- 1.0 · Sons, musiques et effets revus partout
- 1.0 · Petits détails vivants partout
- 1.0 · Dernière chasse aux bugs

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

## ⏭️ PROCHAINES ÉTAPES (dans l'ordre : 1 = en cours, 2 = la suivante)

> Numéros toujours de 1 à N, dans l'ordre où on les fait : ce sont les MÊMES sur le site et dans le chat. Une étape finie part dans « ÉTAPES TERMINÉES » et les autres avancent d'une place. Claude range seul, selon la priorité et ce qu'il recommande ; un déplacement d'Issouf passe toujours avant (14/12).
> 🔒 **Liste FIXÉE (ta règle du 08/12)** : on finit ce qui est prévu pour la version en cours. Tes nouvelles idées vont dans 💡 IDÉES et ne se font qu'**après la validation** de la version (sinon on ne finit jamais).

1. 🔨 **Menus : chasse aux bugs et texte plus petit** (Issouf, 23/12) : texte trop grand, fenêtre Système qui change de taille selon le personnage, bords noirs en passant de fenêtre à plein écran, souris qui marche mal en plein écran, et tout ce que la chasse de Gemini trouvera (rapports `rapports_gemini/chasse_menus_*`). **Fait le 23/12, attend son essai.** Suite le 23/12 : pages de parties vides et clic à côté corrigés ; nouveau menu de lancement « paysage vivant » (maquettes A, B, C).
    - **Priorité haute** : « le plus urgent », dit Issouf ; passe avant le combat. [Jeu] [v0.2] [ajoutée 23/12]

2. 🔨 **Agrandir Valcreux** (plan A, choisi le 15/12) : **Demande du 23/12** : le rendre VIVANT, comparé aux vrais jeux (`rapports_gemini/jouer_vivant_2026-12-23.md`). **Demande du 22/12** : plus de décor et d'herbes hautes qui bloquent les raccourcis, pour obliger à suivre les routes (comme pour les forêts) ; Issouf ajoutera d'autres demandes. 84 cases sur 64, rues larges ; sortie vers la forêt du début, à gauche de la maison du maître (autre carte) ; pont du village décalé d'un pixel vers le haut (#36). **Puis** (Issouf, 16/12) : mettre dans le village toutes les fonctions déjà testées (pousser et porter…), et polir le village avant de continuer. Il servira d'exemple aux prochains villages, surtout aux grandes villes en deux ou trois cartes (quartier nord, quartier sud).
    - **Priorité haute** : ton choix est fait, et le reste du prologue se place dans ce village. [Jeu] [v0.2] (1re étape de la v0.2 : Issouf, 18/12) [ajoutée 15/12] (22/12 : sortie ouest faite ; choix du 22/12 : village resserré, marché C, grange, guérisseuse, maison commune, étable, lavoir : fait le 22/12, à tester ; Issouf dira le polissage voulu)

3. 🔨 **Scène de test : l'éveil de Sept** (Issouf, 22/12 ; refaite le 23/12 : cocon qui s'ouvre, gros plans, sons) : une vraie scène animée jouée dans le jeu, dans son propre bac à sable, pour voir à quoi ressemble une scène avant de choisir (faite le 22/12, attend son avis) ; plus de format manga.
    - **Priorité haute** : Issouf ne peut pas choisir les scènes sans en avoir vu une. [Jeu] [v0.2] [ajoutée 22/12] (23/12 : 1re des 3 scènes d'essai, avec des dessins faits exprès ; ensuite la trahison de Kael, puis le réveil du Système ; découpage en images validé sur le site Choix avant les animations ; la suite seulement si les 3 sont bonnes)

4. ⬜ **Plein écran sous Linux (#64)** : sur Ubuntu, le jeu ne passe pas en plein écran (Échap > Réglages > Écran).
    - **Priorité haute** : bug à régler avant de valider la v0.1 ; Issouf essaie sur son Ubuntu. [Jeu] [v0.2] [ajoutée 17/12]


5. ⬜ **Combat stratégique, la suite** : combos d'éléments (Eau puis Foudre...), attaque à deux selon le lien avec Lysa, un rôle pour chaque personnage. Une idée à la fois, au bac à sable. **Choix du 23/12** : commencer par l'attaque à deux ; puis les combos, Plante puis Feu d'abord, avec deux façons à essayer au bac à sable (une marque sur l'ennemi, ou un menu « Combo »).
    - **Priorité moyenne** : tu aimes ces idées, mais elles ont besoin du combat à deux. [Jeu] [ajoutée 15/12] [v0.2]

6. ⬜ **Mini-jeu avec « pousser »** (labyrinthe, puzzle), avec des portes et coffres à clé : au bac à sable d'abord. Pousser et porter marchent, donc il se fait avant la v0.2 (Issouf, 15/12). Claude prépare d'abord des propositions.
    - **Priorité moyenne** : à finir avant la version 0.2. [Jeu] [v0.2]

7. ⬜ **Personnages choisis** (Jin A, Lysa C, Sept AB1) posés au village d'essai ; puis d'autres propositions plus « manga » (Gemini).
    - **Priorité moyenne** : les images sont choisies, il reste à les poser. [Jeu] [v0.2]

8. ⬜ **Le héros peut s'asseoir** (touche Ctrl) : une fois assis, des touches et des options se débloquent (Issouf les détaillera, il développe l'idée plus tard). Lysa s'assoit avec lui ; sièges avec E : idée de Claude, à confirmer. Images : 139 habits sur 154 existent assis (manquent capes, ceintures, écharpe de taille, collier, les deux gilets, la jupe droite ; épée en main à vérifier).
    - **Priorité moyenne** : demandé pour après la v0.1 ; presque toutes les images existent. [Jeu] [v0.2] [ajoutée 16/12]

9. ⬜ **Ouvrir le site des testeurs à tous** : écrire aux testeurs que leur page (`EQUIPE.bat` : leurs tâches, leurs rapports, les réponses) existe et comment l'ouvrir. La page marche et elle est déjà chez eux ; il ne reste que ce message, à envoyer à la fin de leur pause. Rien à faire pour Issouf.
    - **Priorité basse** : attend la fin de la pause des testeurs. [Orga]

10. ⬜ **Forêts denses du CH1** : maquettes sur le site des choix (zones et objets, légendes CH1 / H1).
    - **Priorité basse** : sert au chapitre 1, donc à une version suivante. [Jeu] [v0.2]

11. ⬜ **Maîtrise des armes** (d'après Baldur's Gate 3, décidé par Issouf le 17/12) : Débutant, Confirmé, Maître ; le chemin se débloque chez un forgeron, en payant (17/12) ; elle monte en se battant, puis un maître de l'arme fait passer au niveau suivant ; elle débloque des attaques, touche mieux, fait plus de critiques ; un insigne sur l'arme (maquettes à choisir) ; attaques et attributs modifiables dans l'atelier. On commence par l'épée et l'arc (voir DECISIONS du 17/12).
    - **Priorité basse** : pas dans le chapitre 1, à faire après la v0.2 (Issouf, 17/12). L'insigne : de nouveaux modèles à proposer, ceux d'avant ne lui plaisent pas. [Jeu] [v0.3] [ajoutée 17/12]

12. ⬜ **Réunir la branche de travail et la branche principale** (fusion dans `main`).
    - **Priorité basse** : à faire quand la version 0.1 est validée. [Orga]

13. ⬜ **Sons à choisir sur le site** (approche d'un PNJ, fatigue) ; ✅ sons de ramassage selon l'objet (Gemini) ; endurance : ✅ décidé (objets et repas) ⬜ à faire.
    - **Priorité basse** : du confort, rien n'en dépend. [Jeu] [v0.2]

14. ⬜ **Choix de réponses enrichis** (d'après Baldur's Gate 3, choisi par Issouf le 16/12) : réponses selon le héros (force, objet, secret), compagnons présents qui réagissent, gens qui se souviennent ; convaincre sans hasard, et un essai du dé animé. D'abord UNE conversation au bac à sable dialogues (F5).
    - **Priorité moyenne** : le jeu gère déjà les choix et les liens, et les conversations du prologue en profiteront. [Jeu] [v0.2] [ajoutée 16/12]

15. ⬜ **Statues de voyage, campement et auberge** (choisi par Issouf le 16/12) : statues cachées dehors (indices, certaines à réveiller), voyage d'une statue trouvée à une autre, objet rare de retour ; campement et auberge où l'on change d'équipe ; rendez-vous de l'histoire, ou choisis depuis la carte.
    - **Priorité moyenne** : utile quand il y aura plusieurs compagnons et plusieurs régions. [Jeu] [v0.5] [ajoutée 16/12]

16. ⬜ **Vie des compagnons** (choisi par Issouf le 16/12) : soirées au camp, duos qui se parlent, quête personnelle ; un invité devient permanent seulement après son moment dans l'histoire (façon shonen).
    - **Priorité moyenne** : vient après le campement, dont elle a besoin. [Jeu] [v0.5] [ajoutée 16/12]

17. ⬜ **Carte du chapitre 1 dans le jeu** (choix B d'Issouf, 18/12) : toute la carte du ch1 en grand, les régions pas encore faites montrées sans détails et sans accès ; zoom ; liste des lieux avec recherche (comme GTA 6) ; même style que la maquette B. D'abord les lieux (onglet « Carte » de la page Histoire), puis le style, puis ce rendu.
    - **Priorité moyenne** : il faut d'abord poser les lieux et choisir le style. [Jeu] [v0.3] [ajoutée 18/12]

18. ⬜ ⏸️ **En pause** (26/12) : **Passer des fonctions du site dans l'app Bureau IA** (Issouf, 26/12) : petit à petit, quand l'app aura fini ses propres changements (nouvelle barre du haut, bibliothèque). Plan proposé, à revoir ensemble avant de commencer : 1) bouton « À décider » : bugs et idées, réponse en un clic ; 2) bouton « Route » : commentaires, « faire maintenant », accord, idées, versions ; 3) « Qui fait quoi » dans la fiche de chaque agent ; 4) décisions, histoire et carte dans la bibliothèque. Restent sur les sites : l'atelier, le site Équipe et les anciens choix. ✅ Déjà passé : les choix sur maquettes.
    - **Priorité basse** : on attend l'app. [Organisation] [ajoutée 26/12]

## ✅ ÉTAPES TERMINÉES (la plus récente en haut)

- ✅ **Compagnons : les laisser et les retrouver** (22/12) : « Attends-moi à… » et « Rentre » ; points automatiques selon le style ou à la main (onglet Système) ; invités (Jin au bac à sable) : niveau de l'histoire, pas d'XP, gardent leurs affaires, peuvent devenir permanents ; l'onglet Héros montre ceux qui nous suivent, les absents sont dans Système [à tester]
- ✅ **Zoom de la caméra réglable à la main** : 6 crans dans Échap > Réglages, « proche » au départ. (fini le 18/12, rangé le 22/12) [à tester]
- ✅ **Menus et réglages gros et lisibles** (choix A du 18/12) : curseurs, aperçu de la caméra, « Retour » toujours visible, le texte « Très grand » grossit vraiment. (fini le 22/12) [à tester]
- ✅ **Un cri par ennemi** (choix D du 22/12) : un seul cri à la fois quand ils sont plusieurs. (fini le 22/12) [à tester]
- ✅ **Bandes noires et texte grand avec un zoom proche** : le zoom ne change plus que la caméra ; menus, dialogues et fenêtre gardent leur taille ; crans de zoom en double sautés. (fini le 22/12) [à tester]
- ✅ **Ranger les bacs à sable** : un bac par test, ouverts depuis F2 ou avec F3 à F10 (configurables) ; les essais finis sont dans le vrai jeu (Issouf, 22/12). (fini le 22/12)
- ✅ **« Qui fait quoi » selon le mode** : un tableau de répartition pour chaque mode de travail (Éco, Normal, Plein régime), modifiable ; changer de mode change la répartition suivie (note d'Issouf, 18/12). (fini le 22/12)
- ✅ **Carte de l'histoire naturelle** (demande d'Issouf, 19/12) : mode parchemin dessiné comme une vraie carte (routes courbes cachées au dézoom, rivières et côtes lissées, relief léger, noms lisibles) ; routes manquantes définies d'après la bible. Fait par Gemini puis fini par Claude (19/12) : 4 régions, missions citées dans chaque lieu, trajet de l'histoire, 32 dessins, décors et idées à poser, danger, ambiance, liste à faire.
- ✅ **Structure fixe des missions** (18/12) : 25 à 30 principales par chapitre (ch1 = 28 : prologue 8, puis 5 par acte), 3 à 5 secondaires au moins par acte à partir de l'acte I, annexes en plus ; rêves et détails comptés à part ; ch1 = 6 à 8 h ; compteurs sur « La route de l'histoire » (Gemini) [à tester]
- ✅ **« 📎 Citer » : pouvoir citer un site ou une page** (18/12) : la liste propose les 3 sites et toutes leurs pages (Gemini) [à tester]
- ✅ **Chasse aux bugs de la v0.1** (18/12) : Gemini a fouillé toutes les zones (Valcreux, dialogues, horaires, intérieur, grand menu, sauvegarde, combat, compagnons, boutique, pousser et porter, atelier, météo, scènes, sons, émotes) ; tous les vrais bugs corrigés avec un test ; les points des bacs à sable qui vont disparaître sont laissés [à tester]
- ✅ **Valider la v0.1** (18/12) : Issouf valide la v0.1 et passe à la v0.2 ; ranger les bacs à sable, la chasse aux bugs et le plein écran sous Linux (#64) se finissent d'abord, en v0.2.
- ✅ **Étapes à décider** (17/12) : Site Odyssey, route du jeu : 4 boutons au-dessus de chaque version (Tout, 🎮 Jeu, 🌐 Sites, 🧰 Orga) qui gardent seulement les étapes de ce type ; le choix est gardé d'une visite à l'autre (codé par Gemini) [à tester]
- ✅ **Réunir les onglets Décisions et Archives** (17/12) : Site Odyssey : un seul onglet « Décisions et archives » (deux parties repliables, chacune avec sa recherche) ; les boutons Mode de travail (Éco, Normal, Plein régime) sont en haut de « Qui fait quoi » ; touches 1 à 6 pour les onglets (codé par Gemini) [à tester]
- ✅ **Trier les réponses de Claude par importance** (17/12) : Sur les 3 sites, chaque réponse de Claude porte une pastille (🔴 À décider, 🟠 Important, ⚪ Pour info) et les plus importantes passent en haut des listes (codé par Gemini) [à tester]
- ✅ **« Mes rapports » : choisir le titre avec des boutons** (17/12) : Site Équipe, onglet « Mes rapports » : dans un brouillon, deux boutons Jeu ou Site puis une précision (Combat, Menus… ou Odyssey, Choix, Équipe) ; le titre devient « Jeu · Combat : … » ; les mêmes boutons filtrent les rapports envoyés (boutons facultatifs ; codé par Gemini) [à tester]
- ✅ **Barre de recherche dans les longues listes des sites** (17/12) : Sur les 3 sites, toute liste déroulante de 8 choix ou plus a un champ « 🔍 Chercher… » ; une liste de 2 ou 3 choix devient une rangée de boutons ; « 📎 Citer » (site Odyssey) garde plusieurs choses à la fois, en petites étiquettes avec une croix [à tester]
- ✅ **Dernières corrections de la v0.1** (17/12) : Le terminal répond toujours après un gain d'XP ; les moutons, la poule et le coq touchent le sol ; niveau maximum 99, et les barres de la fenêtre du Système s'y adaptent [à tester]
- ✅ **Compagnons : combat à trois** (17/12) : Au bac à sable Compagnons, le héros se bat avec les deux compagnons qui le suivent ; Sept (sorts de plante) et Jin (poings et feu) ont leurs attaques et leurs images ; Flèches jumelles et Flèches ardentes : deux ennemis choisis un par un [à tester]
- ✅ **La route de l'histoire** (17/12) : site Odyssey, onglet « Histoire » (maquette A) : les 44 missions sur une route qui se divise aux choix ; Issouf les modifie, les déplace, en ajoute ou en retire, puis envoie tout à Claude (codé par Gemini) [à tester]
- ✅ **Page « Qui fait quoi »** (17/12) : site Odyssey, onglet « Qui fait quoi » (maquette A) : un tableau par sujet où Issouf choisit le modèle et le remplaçant de chaque sorte de tâche ; vrais coûts de Gemini ; envoi à Claude, qui suit ce tableau (codé par Gemini) [à tester]
- ✅ **Terminal : « dieu » devient « god »** (17/12) : « god » allume ou éteint tout ; « god immortel », « god force » et « god sprint » changent un seul réglage ; les bacs à sable de combat utilisent déjà la force du vrai héros [à tester]
- ✅ **Les règles du jeu sur le site** (17/12) : atelier, onglet « Règles » : races, éléments, XP, vie et qualité, combat, maîtrise ; chaque chiffre vient du vrai jeu et se modifie ; personnages rangés par race, famille ou groupe ; dans le jeu, les bonus et la défense se calculent par rapport à la vie [à tester]
- ✅ **L'atelier : qualité, remarques et objets proposés** (17/12) : la liste des objets rangée par qualité, la fiche à droite ; Commune, Atypique, Rare, Épique, avec des bonus qui suivent ; « Remarque » sur chaque objet, attaque et personnage ; 13 suggestions de Claude (garder, changer, remplacer) ; dans le jeu, le fond de la case prend la couleur de la qualité [à tester]
- ✅ **Compagnons : ils suivent le héros** (17/12) : Sept et Jin rejoignent Lysa au bac à sable Compagnons, avec leurs dialogues ; 2 compagnons suivent en même temps, le troisième attend ; leur vie et « Attends ici » sont gardés en changeant de carte ou en rechargeant [à tester]
- ✅ **Corrections du sac** (16/12) : comparer un objet : « Défense 5 → 9 » en vert ou en rouge ; la fiche dit pourquoi un compagnon refuse une arme ; vraies images du pantalon et de l'épée en bois ; seule l'arme portée se voit, avec le réglage « Arme en marchant » ; M ouvre la carte sur un clavier français ; plus de carré jaune sur la carte [à tester]
- ✅ **La carte du monde en parchemin** (16/12) : touche M et onglet Carte : un parchemin où les lieux se dessinent quand on les découvre [à tester]
- ✅ **Les grandes cartes du choix de la partie** (16/12) : une grande carte par partie : lieu, équipe, jour ou nuit, date [à tester]
- ✅ **L'écran de marche et le cadre des tâches** (16/12) : vie, pièces et accès rapide seulement quand c'est utile (réglable, Alt montre tout) ; cadre des tâches, replié avec H [à tester]
- ✅ **Nouvelle fenêtre de victoire des combats** (16/12) : une fiche par personnage avec sa barre d'XP, le butin dessous ; Lysa gagne de l'XP [à tester]
- ✅ **Fenêtre du Système améliorée et Journal comme sa maquette** (16/12) : fenêtre du Système en deux parties (points à gauche, totaux en barres à droite) et journal en deux colonnes ; tous les menus ont les couleurs du sac [à tester]
- ✅ **La page des éléments** (16/12) : onglet Histoire du site Odyssey : les 7 éléments, leurs forces, leurs faiblesses, qui les a, et les éléments sans personnage jouable ; dans l'atelier, un menu « Groupe » pour passer quelqu'un en Jouables ; Sept et Jin sont jouables [à tester]
- ✅ **Menus comme la maquette** (16/12) : l'onglet Héros suit la maquette B (personnages entiers, cases arrondies, onglets au milieu, textes plus petits, touches en bas de la fiche) ; coffre et boutique dans le même style, le coffre en haut et le sac dessous ; X jette un objet (deux appuis, il est détruit) [à tester]
- ✅ **L'atelier : les objets, puis les autres personnages** (16/12) : l'atelier du site a un onglet Objets : les 43 objets du jeu, leurs effets, leur image à choisir parmi 496 icônes, créer un nouvel objet ; tout part en une fois [à tester]
- ✅ **Nouveaux menus : sac, héros et équipe** (16/12) : un seul onglet Héros (équipe, équipement de chacun, sac, fiche toujours à la même place) ; Lysa s'équipe ; F choisit le chef ; Force, Défense et Esprit expliquées ; l'Armure est retirée ; besace de 5 x 2 cases, les grands sacs défilent et se trient (T) ; numéro d'accès rapide dans la case ; coffres et boutiques en trois colonnes [à tester]
- ✅ **Objets en combat, touche Tab** (16/12) : Tab ouvre et referme les objets ; l'image de chaque potion, la vie gagnée en vert et les PM ; à deux, Q et D changent qui reçoit la potion ; la liste s'ouvre même sans potion ; le gobelin et l'araignée ne marchent plus sur place à l'arrêt [à tester]
- ✅ **L'atelier du jeu : créer les objets et les attaques** (16/12) : L'atelier est dans l'onglet Histoire du site Odyssey : les cartes et l'arène, les changements envoyés en une fois, les chiffres du héros bloqués ; propositions pour Sept, Jin, Brenna et Tomas ; aussi : longues listes de la route pliables, trois nouvelles pages de choix [à tester] [à tester]
- ✅ **Petites corrections du combat** (16/12) : #43 : le gobelin est posé au sol et centré sur son ombre ; #45 : dans la liste des attaques, seul A revient en arrière ; #46 : rien à offrir ou à manger : le sac s'ouvre vide, sans message ; #47 : les cases de vie suivent l'ordre des personnages à l'écran [à tester] [à tester]
- ✅ **Combat à deux avec Lysa** (16/12) : Lysa se bat à côté du héros (bac à sable compagnons) : tu choisis ses actions, son arc, sa Spéciale qui touche tous les ennemis ; grande fiche pour celui qui joue ; faiblesses à découvrir, garde à briser, gros coup annoncé ; potion de relève [à tester]
- ✅ **Lysa qui suit le héros, plus naturelle** (16/12) : elle marche librement à 2 ou 3 cases, un peu de côté, laisse passer le héros, et à l'arrêt vient à côté de lui, regarde autour, réagit et s'assoit (bac à sable compagnons) [à tester] [à tester]
- ✅ **Petites corrections du 16/12** (16/12) : #39 : plus de peau visible à travers les habits en poussant ou en portant ; #41 : la liste des attaques se parcourt avec Z et S ; #42 : images à choisir sur le site des choix [à tester] [à tester]
- ✅ **Nouvel écran de combat** (15/12) : bandeau en bas : losange des actions en couleurs, attaques en cases, détails à droite ; fiches de vie dans les coins du haut ; les pieds du héros à la bonne hauteur [à tester]
- ✅ **Petites corrections du 15/12** (15/12) : #39 : plus que deux mains en poussant (tous les corps, manches longues) ; le tas de caisses est retiré du jeu, remplacé par des objets posés au sol, différents selon l'endroit ; #40 : la barre rapide passe en haut quand le héros est tout en bas. [à tester] [à tester]
- ✅ **La route du jeu** (15/12) : la carte des versions, puis le tableau de bord (accord d'avance, ordre, version, pause, mot, idées, « Ça marche / Pas réglé ») ; tout part en un seul envoi. « Où en est Claude » est en haut de la page. [testée 16/12]
- ✅ **Nouvelles maquettes à choisir** (15/12) : les 10 pages du 14 et du 15/12 sont choisies (combat, fenêtre du Système, icônes du sac, route du jeu, plan de Valcreux, ponts). Reste une retouche des icônes du sac, faite avec l'étape du sac.
- ✅ **Journal par lieu (#12), ennemis (#31), dormir (#23)** (15/12) : journal rangé par lieu avec compteurs ; loups en meute, gobelin seul qui prévient les autres, faibles qui s'enfuient, chef la nuit, cachette dans les herbes ; heure du réveil, nuit qui passe, rêves, résumé. Les 6 rêves attendent les scènes du prologue : chaque scène devra lever son drapeau (`prologue_3` à `prologue_8`, voir `jeu/systemes/reves.gd`). À vérifier par Issouf. [à tester]
- ✅ **Corriger 4 bugs** (14/12) : #14 (ombre de la grande pierre), #35 (tas de caisses), #11 (onglets du menu à la souris) corrigés ; #16 (objet porté) : il suit bien le héros, son dessin attend un choix (A ou B, journal du site Équipe). [à tester]
- ✅ **Demandes d'Issouf pour les sites, faites le 14/12** : modifier une note envoyée, modifier et supprimer une réponse (3 sites) ; une note où Issouf a répondu remonte en haut avec « ⏳ en attente » ; choix en boutons ; plier « Ce qui t'attend » ; « Bugs et idées » dans le site Équipe ; « Décisions en un clic » après les bacs à sable.
- ✅ **Demandes pour les sites du 10/12 : toutes faites le 11/12** (notes repliées et récentes en haut, citer, doublons, types et filtres, onglets Décisions et Archives, « Ce qui t'attend » trié par urgence et par site, bacs à sable, Mes rapports : gravité en boutons, type obligatoire, tests à cocher, anciens rapports ; badge Vérificateur ; points gardés).
- ✅ **#6, pancarte des bacs à sable** (14/12) : le bac sélectionné reste à sa place dans la liste. À vérifier par Issouf.
- ✅ **Écran de combat** (F4) : menu en croix à 2 niveaux (ZQSD choisit, E ouvre / attaque, A retour, Tab objets, Échap ×2 fuir), bulle de détails, ordre des tours en haut, plus de grand panneau en bas.
- ✅ **Barre de vie** à la place des cœurs : en haut à gauche dehors (chiffres + armure) et sur les fiches du combat ; rouge sous 25 %. ✅ Petite barre au-dessus des monstres et de Lysa sur la carte, quand ils sont blessés (Gemini, relu ; bacs à sable compagnons touche 3, combat touche 1).
- ✅ **Gemini** : Tab qui complète les commandes du terminal ; barrière de l'énigme plus claire (rune + message).
- ✅ **Rapport du 08/12 (après-midi)** : Voyager, tailles des menus, donner avec le sac, message visible, tirer (F) + rune « Remettre », nom des objets au sol et des PNJ, Sept AB1.
- ✅ **Partage avec un collaborateur** (`outils/partage/PARTAGE.md`).
- ✅ **Barre de vie en ROUGE** (ta demande du 08/12 : c'est mieux que le vert) : dehors, en combat et au-dessus des monstres (un seul bloc `BarreVie` à changer). Petite tâche pour Gemini.
- ✅ **Rapport de Yanis (08/12)** : barre rapide cachée en dialogue, plus de 4 mains en portant (Gemini, relu, 08/12 soir) ; le héros regardait déjà l'ennemi.
- ✅ **Petits restes** : ombre du tas de rondins, lueur de l'ange.

## 🔨 5. OÙ ON EN EST (version 0.2 « Le réveil »)

### Objectifs de la version 0.2
- ✅ créateur de personnage
- ⬜ Valcreux agrandi (forêt à l'ouest, par le chemin du maître)
- ⬜ ouverture animée
- ⬜ journée au village (étapes 1 à 3)
- ⬜ ramasser, sac, coffres et bibliothèques
- ⬜ animaux, panneaux et lampes revus

### Objectifs de la version 0.1 (validée le 18/12)
- ✅ Valcreux complet (3 zones : village, champs, lisière)
- ✅ jour/nuit (ombres qui suivent l'heure, lumières)
- ✅ villageois avec horaires et pauses
- ✅ parler (dialogues à choix, affinités)
- ✅ entrer dans les bâtiments importants
- ✅ taille du texte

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

- 💡 **Pouvoir du héros : l'Écho, puis le Réceptacle** (direction choisie par Issouf, 22/12 ; détails à décider) : au début, sans élément ; une parade réussie contre un élément « attrape » cet élément, et son prochain coup le renvoie, puis il redevient neutre. Plus tard, après un moment de l'histoire, il peut GARDER un élément, le choisir avant le combat et en changer pendant (un tour ou des PM). Lien avec la bible : Sans-Talent, seul Réceptacle survivant, et Séraphin profite en secret de ce qu'il absorbe. À essayer au bac à sable avec les combos d'éléments. [Jeu] [ajoutée 22/12]
- **Son des ennemis qui nous repèrent** : le changer ou l'enlever (Issouf, 18/12) ; Claude propose des sons sur le site des choix. [ajoutée 18/12]
- **Premier lancement : régler l'écran avant de jouer** (comme GTA 6) : taille et hauteur de l'écran, texte, son ; dans le nouveau style des réglages (zoom A). [ajoutée 18/12] **Maquette choisie le 22/12 : A + C** ; le jeu caché derrière ces menus. **Avec : police lisible dans TOUS les menus et longs textes du jeu** (la décorative seulement pour les titres).
- 💡 **Nouveaux éléments après le chapitre 1** (Issouf, 17/12) : Divin, Infini, Tyran, Prisme, Séculaire ; Claude propose une image pour chacun, montrée sur le site (voir DECISIONS du 17/12). [Jeu]
- 💡 **Parler aux animaux**, qui peuvent devenir compagnons ou mascottes (Issouf, 16/12), après la v0.1. [Jeu]
- 💡 **Décor en combat** (pousser à l'eau, herbe en feu) : à tester, si les images suffisent (Issouf, 16/12). [Jeu]
- 💡 **Évolution des compagnons** (Issouf, 16/12) : à un moment de l'histoire, un compagnon évolue pour une cause (un peu comme dans Pokémon) : il devient plus fort, sans forcément changer d'aspect. Claude ou Gemini proposera des idées. [Jeu]
- **[Sites] « Changements enregistrés »** (route du jeu) : la liste prend trop de place et ne se plie pas quand il y en a beaucoup (Issouf, 16/12).
- **Une compétence débloquée tous les 25 niveaux** (Issouf, 15/12, idée vague, pour plus tard) : à chaque nouvelle couleur de la fenêtre du Système, le héros gagne une compétence. [Jeu] [ajoutée 15/12]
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
- (08/12) Effets lumineux : lampes qui s'allument et s'éteignent dans certains lieux et sur les routes ; améliorer les effets en général (au bac à sable d'abord ; pour plus tard).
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
