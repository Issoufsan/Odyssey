VERDICT : REFUSÉ
Vidéo regardée : oui (`captures/robot/sup_eveil_sept/video.mp4`, 0 à 59 s, avec le son) ; secondes revues au ralenti (8 images/s) : 8-11 s (`moment_1.jpg`), 13-16 s (`moment_2.jpg`), 25-28 s (`moment_3.jpg`), 29-32 s (`moment_4.jpg`), 41-44 s (`moment_5.jpg`).

NOTE : 6/10

## Les 3 choses à changer d'abord
1. **Animer la sortie du cocon et synchroniser la main tendue** : à 29,5 s (`moment_4.jpg`), Sept passe instantanément de « assise dans le cocon » à « debout sur le bord » par coupure nette, puis le héros lui tend la main alors qu'elle est déjà debout. Il faut animer le fait qu'elle sorte du cocon et que le héros l'aide **pendant** qu'elle se lève.
2. **Animer le héros quand il brise les branches** : entre 8,6 s et 14,1 s (`moment_2.jpg`), le héros reste figé en pose d'attente pendant que les bruits de coups jouent et que les fissures apparaissent. Il faut un vrai geste de frappe, et éviter que les branches disparaissent d'un seul coup à 16 s.
3. **Corriger le contournement vers la stèle VII** : entre 42 s et 44 s (`moment_5.jpg`), le héros contourne le cocon par le haut-gauche mais marche directement sur le cristal vert puis sur le bord supérieur du cocon.

## Demandé / Vu
| Demandé | Vu (image ou seconde) | Verdict |
|---|---|---|
| Vraie scène animée jouée dans le jeu (bac à sable `scenes`) | Jouée du début à la fin (`video.mp4` 4 s à 59 s, `01_fin.png`) | ✅ |
| Cocon qui s'ouvre | Fissures puis ouverture lumineuse à 14-16 s (`moment_2.jpg`), mais le héros ne fait aucun geste de frappe et les branches disparaissent d'un bloc | ❌ |
| Réveil dessiné exprès et fluide (40 images) | Sept ouvre les yeux (20 s) et se redresse assise de façon fluide (`moment_3.jpg`, 25-28 s), mais coupure nette sans transition pour passer debout (`moment_4.jpg`, 29,5 s) | ❌ |
| Gestes naturels | Main tendue du héros trop tardive après que Sept soit déjà debout (`moment_4.jpg`, 30,5 s) ; héros traverse le bord du cocon (`moment_5.jpg`, 43-44 s) | ❌ |
| Sons et musique | Ambiance grotte, coups sur bois, magie à l'ouverture, pas sur pierre, thème émotionnel à 36 s (`journal.txt`, `video.mp4`) ; musique un peu faible (-47 dB) face aux clics/feuilles (-7 à -10 dB) | ✅ |
| Gros plans des yeux retirés | Aucun gros plan des yeux dans toute la scène (`video.mp4` 0-59 s) | ✅ |

## Goûts d'Issouf
| Ses goûts | Respecté ? | Preuve |
|---|---|---|
| **Vivant et riche** (lumières, particules, ambiance) | ✅ | Cristaux pulsants, lucioles/poussière, torches et ambiance sonore (`video.mp4` 6-57 s) |
| **Textes gros et lisibles**, français sans faute | ✅ | Dialogues nets, lisibles, bien orthographiés (`video.mp4` 36-56 s) |
| **Rien d'inventé en douce** (gros plans des yeux retirés) | ✅ | Retirés comme demandé le 23/12 (`video.mp4` 0-59 s) |
| **Personnages entiers, au bon endroit, ne traversent pas le décor** | ❌ | Le héros marche sur le cristal vert et sur le bord du cocon en contournant (`moment_5.jpg` lignes 5-6, 43-44 s) |
| **Scènes fluides, gestes et enchaînements naturels** | ❌ | Coupure nette au lever de Sept (`moment_4.jpg` 29,5 s), héros figé pendant les coups (`moment_2.jpg` 13-14 s), main tendue trop tard (`moment_4.jpg` 30,5 s) |

**Ce qui risque de ne pas lui plaire** : le contraste entre le joli réveil assis dans le cocon et la coupure brutale qui la téléporte debout, ainsi que le héros qui reste immobile en cassant les branches puis marche sur le cocon.

## Corrections à faire
- Ajouter une animation de geste/frappe au héros (et un léger recul/impact) à chaque coup sur les branches (8,6 s à 14,1 s), et faire éclater/disparaître les branches en 2-3 étapes au lieu d'un cut sec.
- Ajouter les images ou la transition manquante entre Sept assise dans le cocon et Sept debout à côté (29,5 s), et déclencher la main tendue du héros **avant** qu'elle se mette debout pour qu'il l'aide réellement à sortir.
- Décaler le point de passage du héros quand il contourne le cocon par le haut vers la stèle `VII` (42-44 s) afin qu'il passe au-dessus du cocon et à droite du cristal vert sans jamais les chevaucher.
- Monter légèrement le volume du thème émotionnel (`7. Emotional Theme (Sentimental Wishes).ogg`, actuellement à -47 dB) ou baisser un peu les bruitages de feuilles/clics (-7 à -10 dB) pour un meilleur équilibre sonore.
