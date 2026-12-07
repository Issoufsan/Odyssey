# Les distances du Val d'Aube (échelle du monde)

💬 Ta demande (rapport du 2026-12-06) : « on doit marcher jusqu'à laisser un village bien derrière nous, sur un chemin pas ennuyant ; définir dès maintenant les distances pour avoir l'impression d'un monde immense ; n'oublie pas qu'on peut courir ».

## 1. Les vitesses (dans le code)
- Marcher : 120 px/s = **3,75 cases par seconde**.
- Courir : 200 px/s = **6,25 cases par seconde**.
- Donc 100 cases = 27 s en marchant, 16 s en courant.
- Aujourd'hui, une zone de 40 cases se traverse en **6 s en courant** : c'est pour ça que tout semble trop proche.

## 2. Les règles pour toutes les cartes
1. **Sortie loin de l'entrée** : dans une zone de passage, la sortie est à au moins **60 cases** de l'entrée (environ 15 s en marchant).
2. **Village au dos** : en sortant d'un village, la zone suivante commence par au moins **30 cases** de chemin avant le premier embranchement. On ne voit plus le village.
3. **Jamais ennuyeux** : sur un chemin, il y a **quelque chose tous les 20 à 30 cases** (6 à 8 s en marchant). Par exemple : un objet à regarder, un PNJ, un petit secret, une vue, un rebord à sauter, des monstres visibles, un coffre, un raccourci.
4. **Taille des zones** : villages de 40 × 30 à 60 × 45 cases. Zones de route : de 80 à 160 cases dans le sens du chemin (plus long ferait de trop gros fichiers et des chargements lents).
5. **Le chemin ne va pas tout droit** : il fait des virages, monte, descend, contourne. Ça allonge la marche sans agrandir la carte.
6. **Les villes importantes** ont un **relais** (feu de camp, auberge isolée, autel de sauvegarde) au milieu des longs trajets.

## 3. Le Val d'Aube : temps de marche voulus

| Trajet | Zones | Longueur (en cases) | En marchant | En courant |
|---|---|---|---|---|
| Valcreux (village) → Champs et moulin | 1 | 40 (zone déjà faite) | 10 s | 6 s |
| Valcreux → Lisière | 1 | 40 (zone déjà faite) | 10 s | 6 s |
| Lisière → **Crypte des Racines** | Bois des Murmures : 2 zones | ~ 300 | **1 min 20** | 50 s |
| Valcreux → **Hautegarde** | Vieille Route : 5 zones + relais | ~ 900 | **4 min** | 2 min 30 |
| Vieille Route → camp de Gorn | 1 zone à part (sentier) | ~ 120 | 30 s | 20 s |
| Hautegarde → **Pierrelune** (chapitre 1, plus tard) | 4 zones | ~ 700 | 3 min | 2 min |
| Pierrelune → Mine Chantante | 2 zones | ~ 300 | 1 min 20 | 50 s |

Le Val d'Aube entier se traverse donc en environ **10 minutes à pied**, et bien plus en explorant. Pour les grands voyages déjà faits, il y aura plus tard un **transport** (charrette de marchand, puis téléportation par les autels).

## 4. La Vieille Route (Valcreux → Hautegarde), zone par zone
1. **Le Gué aux Saules** (sortie est des champs, la barrière s'ouvrira) : prairies, rivière, ferme isolée.
2. **Les Collines** : le chemin monte, belle vue sur le Val ; premiers loups et sangliers ; entrée du sentier de Gorn.
3. **Le Relais du Vieux Pont** (au milieu) : auberge-relais, marchand ambulant, autel de sauvegarde.
4. **La Forêt des Bornes** : les vieilles pierres de la route, des ruines, une petite Brèche cachée.
5. **Les Faubourgs** : moulins, champs, gardes, la ville apparaît au loin, puis les portes de Hautegarde.

## 5. Ce que ça change pour les cartes déjà faites
- **Champs et moulin** : la barrière de l'est mènera au **Gué aux Saules** (zone 1 de la Vieille Route) en version 0.5.
- **Lisière** : la route du Bois (gardée par Willem) mène à 2 zones de Bois des Murmures avant la Crypte (version 0.3).
- **Valcreux** : ses sorties restent proches parce que c'est un **hameau en 3 zones** (village, champs, lisière). Le sentiment de « laisser le village derrière » viendra des zones suivantes, plus longues. Les sorties des zones champs et lisière seront éloignées de leur entrée (déjà 30 cases ou plus).
- Un **test automatique** vérifiera pour chaque nouvelle zone de passage la règle 1 (distance entrée → sortie ≥ 60 cases, mesurée par le vrai chemin).
