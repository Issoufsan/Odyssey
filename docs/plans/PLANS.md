# Plans des zones 2 et 3 de Valcreux (version 0.1)

> Ces plans sont **à valider par toi** avant que je construise les cartes.
> Images : `docs/plans/champs_moulin_plan.png` et `docs/plans/lisiere_plan.png`.
> Pour les refaire : `python plans/dessiner_plans_champs_lisiere.py`.
> Chaque zone fait **40 x 30 cases** (Valcreux en fait 56 x 44). La grille est numérotée : tu peux me dire « déplace le poulailler en (20, 24) ».

---

## Ce que j'ai retenu des jeux du genre

- **Stardew Valley** (forêt de Cendrebois) : une rivière qui serpente sert de bord naturel. Il y a une ferme avec ses animaux, et un **coin secret** derrière un obstacle.
- **Zelda Minish Cap** (ranch Lon Lon, bois des Minish) :
  - des champs clôturés et une ferme avec des PNJ qui ont un métier ;
  - la forêt devient de plus en plus **dense et sombre** quand on s'approche du donjon.
- **Pokémon** (les routes) :
  - les hautes herbes ;
  - des objets cachés dans des coins qu'on ne voit pas tout de suite ;
  - un PNJ qui **bloque un passage** tant que l'histoire ne le permet pas.
- **Sea of Stars** et les conseils de level design :
  - un **grand repère** visible de loin (ici, le Vieux Chêne) ;
  - des chemins **courbes**, des bords **naturels** (arbres, eau, clôtures) plutôt que des murs invisibles ;
  - des **indices** posés dans le décor pour l'histoire (ici, les 7 glyphes qui annoncent la Crypte).

---

## Zone 2 : Champs et moulin (au SUD de Valcreux)

### Description
On sort de Valcreux par le chemin du sud. Le ruisseau du village continue ici. Il se jette dans un **étang**, qui fait tourner la **roue du moulin**, puis il repart vers le sud.
- À gauche du chemin, il y a le moulin. À droite, la maison du meunier.
- Plus bas, des **champs clôturés** (blé, maïs, choux, citrouilles), puis la **ferme des Gaudin**, avec sa grange et son poulailler.
- Un **pont de bois** mène à la rive ouest. C'est un coin plus calme, avec un verger, des ruches, un ponton de pêche et un **secret**.

### Points d'intérêt (numéros du plan)
| N° | Quoi | Case(s) environ |
|---|---|---|
| 1 | **Moulin à eau** (on ENTRE : meules, sacs de farine) | (13-18, 7-11), porte (15, 11) |
| 2 | Roue à aubes (animée, bruit d'eau) | (12, 10) |
| 3 | Maison du meunier + potager (fermée, on frappe) | (23-27, 3-6) |
| 4 | Étang du moulin (nénuphars) | centre (8, 9) |
| 5 | Pont de bois, **2 cases de large**, le chemin arrive tout droit | rangées 16-17, x 6-12 |
| 6 | Ponton de pêche | (4, 9) |
| 7 | **SECRET : pierre gravée de 7 glyphes**, cachée derrière des buissons | (2, 10) |
| 8 | Ruches | (2-3, 14) |
| 9 | Verger (pommiers) | (2-5, 20-25) |
| 10 | **Épouvantail qui porte le chapeau de Léna** | (27, 13) |
| 11 | **Ferme des Gaudin** (on ENTRE) | (30-34, 17-20) |
| 12 | Grange (fermée) | (35-37, 16-20) |
| 13 | Poulailler + petit enclos | (23-25, 22-24) |
| 14 | Lavoir au bord de l'eau | (11, 21) |
| 15 | Champ de citrouilles | (15-19, 18-21) |
| 16 | Panneau « ↑ Valcreux » | (19, 4) |
| 17 | Barrière fermée vers les fermes isolées (plus tard) | (38, 21-22) |
| 18 | Meule de foin (et charrette, puits de la ferme) | (34, 24) |
| 19 | Grand chêne isolé | (20, 15) |

### PNJ proposés
| Nom | Qui | Où (jour) | Le soir |
|---|---|---|---|
| **Bertrand** | Le meunier : jovial, toujours couvert de farine. Il fournit la farine de Mère Odile. | dans le moulin / devant | maison du meunier |
| **Pia** | Sa fille, 9 ans, curieuse. Elle demande au héros si le ciel « peut se refendre ». | au lavoir, près du pont | maison du meunier |
| **Margot Gaudin** | La fermière, énergique et franche. Plus tard, quête « Les moutons qui comptent » (bible). | cour de la ferme | ferme |
| **Gilles** *(facultatif)* | Valet de ferme, paresseux et drôle. Il fait la sieste sous le grand chêne. | sous le chêne (19) | grange |
| **Le vieux Tobias** *(facultatif)* | Pêcheur, conteur. Il parle des « pierres qui chantent » (il annonce le secret 7). | ponton (6) | il rentre à Valcreux |

### Ce qu'on peut faire en v0.1
- Entrer dans le **moulin** et dans la **ferme** (2 nouveaux intérieurs). Frapper à la maison du meunier et à la grange.
- Parler aux PNJ (dialogues simples), lire le panneau.
- **Regarder** : la roue, les ruches, l'étang, l'épouvantail, la pierre gravée (petit texte).
- Petite **mini-quête sans objet** : Léna (à Valcreux) cherche son chapeau. Il est sur l'épouvantail. On le lui dit, et elle a une réplique de remerciement.
- Jour/nuit : lanterne au moulin et à la ferme, lucioles au-dessus de l'étang la nuit.

### Raccords avec Valcreux (vérifiés dans `valcreux.gd`)
- **Chemin** : la sortie sud de Valcreux couvre les cases x 17 à 22 (rangée 43). Ici, la sortie vers Valcreux est **aux mêmes colonnes** : x 17 à 22, rangée 0.
  - Arrivée à Valcreux : case **(19, 42)**, déjà réglée.
  - Arrivée ici : je propose **(19, 2)**, regard vers le bas, au lieu de (15, 3) dans la zone provisoire.
- **Rivière** : le ruisseau quitte Valcreux en bas vers **x = 8,5 à 11,5**. Il entre ici en haut **aux mêmes colonnes** (centre x = 10). Il sort de la carte en bas à gauche (x 4-8).
- Les autres bords : forêt, plus la barrière fermée à droite.

---

## Zone 3 : La Lisière (au NORD de Valcreux)

### Description
C'est la frontière entre le village et le **Bois des Murmures**. Plus on monte vers le nord, plus les arbres sont **serrés et sombres**. En bas, il reste des prés, des souches et des buissons.
- Le chemin de Valcreux monte jusqu'à une petite place, sous le **Vieux Chêne**, un arbre géant qui sert de repère. Il se sépare en 3 :
  - **au nord**, la route du Bois, barrée par le garde Willem ;
  - **à l'ouest**, une passerelle sur le ruisseau vers la cabane de la mère Ysolde ;
  - **à l'est**, le camp du bûcheron.
- On sent que quelque chose dort sous le Bois : une **borne aux 7 glyphes** et des **racines énormes** sur le chemin. Ce sont des indices pour la Crypte des Racines et pour Sept, nommée d'après les 7 glyphes.

### Points d'intérêt (numéros du plan)
| N° | Quoi | Case(s) environ |
|---|---|---|
| 1 | **Vieux Chêne** (arbre géant, repère) | (23, 15) |
| 2 | Panneau : « ↑ Bois des Murmures · ← Ysolde · ↓ Valcreux » | (28, 15) |
| 3 | **Barrière + garde Willem** (en v0.1, on ne passe pas) | rangée 4, x 30-33 |
| 4 | Guérite du garde (fermée) | (34-35, 3-5) |
| 5 | **Borne ancienne aux 7 glyphes** (indice Crypte) | (28, 7) |
| 6 | Grosses racines sur le chemin | (30-32, 1-3) |
| 7 | **Cabane de la mère Ysolde** (on ENTRE : herbes, chaudron) | (4-8, 15-18) |
| 8 | Jardin de simples + chaudron | (3-7, 21-23) |
| 9 | Passerelle de bois (2 cases, rangées 19-20) | x 10-16 |
| 10 | Cabane d'Osric le bûcheron (fermée) | (33-36, 14-17) |
| 11 | Coupe de bois : souches, rondins, billot | (31-37, 18-24) |
| 12 | **SECRET : arbre creux** (un bout de vieille carte qui montre la Crypte) | (38, 10) |
| 13 | **SECRET : gué de pierres plates** sur le ruisseau | (4-8, 5) |
| 14 | **Clairière cachée** : vieil oratoire de Sylve, cercle de champignons, lucioles la nuit. On y va **seulement par le gué**. | (1-5, 1-6) |
| 15 | Buissons à baies | (18-20, 22) |
| 16 | Hautes herbes (plus tard : rencontres) | (20, 8) |

### PNJ proposés
| Nom | Qui | Où (jour) | Le soir |
|---|---|---|---|
| **Willem** | Garde de la lisière, ancien soldat, bourru mais gentil. « Pas sans la Guilde, petit. » | à la barrière (3) | guérite / Valcreux |
| **Mère Ysolde** | Herboriste, **grand-mère de Sana**, celle qui dit de ne jamais entrer dans le Bois la nuit. Elle parle de Sylve et des racines « qui bougent ». | sa cabane / son jardin | sa cabane |
| **Osric** | Bûcheron taciturne. Il a vu « des lumières bleues » entre les arbres. | coupe de bois (11) | sa cabane |

### Ce qu'on peut faire en v0.1
- Entrer chez la **mère Ysolde** (1 nouvel intérieur). Frapper chez Osric.
- Parler à Willem, Ysolde et Osric. Lire le panneau.
- **Regarder** : la borne aux glyphes, les racines, le Vieux Chêne, l'arbre creux.
- **Trouver les 2 secrets** : le gué mène à la clairière cachée, et il y a l'arbre creux. Sans le sac en v0.1, on a juste un petit texte. L'objet viendra avec le sac.
- **Sortie vers le Bois des Murmures** : visible mais **bloquée par Willem** en v0.1. Elle s'ouvrira en v0.3, quand le héros part avec Kael.

### Raccords avec Valcreux (vérifiés dans `valcreux.gd`)
- **Chemin** : la sortie nord de Valcreux couvre les cases x 27 à 32 (rangée 0). Ici, la sortie vers Valcreux est **aux mêmes colonnes** : x 27 à 32, rangée 29.
  - Arrivée ici : je propose **(30, 27)**, regard vers le haut, au lieu de (15, 18) dans la zone provisoire.
  - Arrivée à Valcreux : je propose **(30, 2)**, au milieu du chemin, au lieu de (29, 3) (les deux marchent).
- **Rivière** : le ruisseau entre dans Valcreux en haut vers **x = 12 à 15,5**. Ici, il sort en bas **aux mêmes colonnes** (centre x = 14). Il vient du nord-ouest, du Bois.
- Sortie vers le Bois des Murmures : en haut, x 29 à 33.

---

## À noter pour la construction (après ta validation)
- Il faudra changer 2 arrivées dans `valcreux.gd` (`_sorties`) : Lisière (30, 27) et Champs (19, 2). Je ne l'ai PAS fait.
- Chaque pont est **horizontal, 2 cases de large**, et le chemin arrive tout droit sur ses rangées (règle du pont de Valcreux).
- Le moulin à eau animé existe en LPC : pack « [LPC] Farm », déjà repéré dans `docs/recherche/graphismes.md`.
- La clairière cachée doit être fermée par la forêt partout, sauf au gué. Je le vérifierai avec un test.
