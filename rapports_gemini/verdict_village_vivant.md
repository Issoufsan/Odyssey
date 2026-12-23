VERDICT : REFUSÉ

## Ce qui était demandé
**1re partie — Ce qui bouge et ce qui brille (dans les blocs communs)** :
1. Fumée en pixels nets sur les cheminées (surtout matin et soir, pas toutes ni en même temps), fumée et braises à la forge et aux braseros.
2. Vent : herbes hautes, feuillages des arbres, fleurs, linge et enseignes se balancent doucement, pied fixe, décalé d'un objet à l'autre, plus fort par pluie/orage, un seul shader en pixels nets sans flou.
3. Lampadaires : la vitre de la lanterne brille la nuit et le halo est centré dessus.
4. Bestioles : papillons près des fleurs le jour, lucioles la nuit près de l'eau et des arbres, aucune sous la pluie ; peu et belles.
5. Herbes : elles frémissent quand le héros ou un villageois les traverse.
6. Oiseaux : quelques moineaux sur la place, qui picorent et s'envolent quand on approche.
7. Deux lampadaires aux sorties du pont de Valcreux : décalés d'une case pour ne pas gêner le passage.

**2e partie — Ce qu'on entend et ce que font les gens (dans les blocs communs)** :
8. Sons du lieu localisés (forge avec marteau par séries + feu aux heures de travail, brasero, fontaine, murmure discret du marché le jour, vent léger dans les feuilles).
9. Pluie : 5 dB de moins, on entend de nouveau la musique et le ruisseau.
10. Erreur `_arreter_ambiance_orpheline` à la fermeture corrigée.
11. Les gens : assis sur un banc libre en flânant, deux voisins proches se tournent l'un vers l'autre avec petites bulles sans texte ni son, forgeron qui frappe l'enclume (son synchro), jardinier qui arrose ou bêche ; s'arrêtent si le héros parle, horaires inchangés.
12. Pas : poussière sur terre sèche en courant, éclaboussure dans une flaque.
13. Eau : écume autour des pierres et des piles du pont, ronds quand il pleut.

---

## Tableau de contrôle

| Demandé | Vu (image ou seconde) | Verdict |
|---|---|---|
| 1. Fumée cheminées (matin/soir) | `sup_village_vivant_matin/planche_02.jpg`, `planche_03.jpg` (cheminée d'Aldren : panache blanc en pixels nets) | ✅ |
| 1b. Fumée et braises forge / braseros | Pas vérifié (héros bloqué à l'entrée ouest du pont) | ❌ |
| 2. Vent (herbes, arbres, fleurs, linge, enseignes, pixels nets) | `sup_village_vivant_jour/03_artisans_14h.png`, `planche_02.jpg`, `planche_03.jpg` (linge, fleurs, herbes et feuillages oscillent en pixels nets sans flou) | ✅ |
| 3. Lampadaires la nuit (vitre allumée + halo centré) | `sup_village_vivant_nuit_pluie/02_pont_nuit_clair_apres.png` (vitre jaune chaud allumée, halo parfaitement centré) | ✅ |
| 4. Bestioles (papillons jour, lucioles nuit, 0 sous la pluie) | `03_artisans_14h.png` (papillon bleu près des fleurs), `02_pont_nuit_clair_apres.png` (lucioles près de l'eau et arbres), `03_pont_nuit_pluie.png` (disparues sous la pluie) | ✅ |
| 5. Herbes qui frémissent au passage | Pas vérifié (aucune traversée d'herbes hautes observée) | ❌ |
| 6. Oiseaux sur la place | Pas vérifié (héros bloqué avant le pont, place non atteinte) | ❌ |
| 7. Deux lampadaires du pont décalés d'une case | `sup_village_vivant_place_forge_2/01_place_marche.png` et `planche_01.jpg` (le héros qui marche vers l'est depuis F1 reste bloqué contre le lampadaire/entrée ouest du pont) | ❌ |
| 8. Sons du lieu (forge, brasero, fontaine, marché, vent) | Ruisseau et vent/oiseaux entendus dans `sup_village_vivant_matin/son.mp3` ; forge/brasero/fontaine/marché non vérifiés (bloqué avant le pont) | ❌ |
| 9. Pluie -5 dB (musique + ruisseau audibles) | `sup_village_vivant_nuit_pluie/son.mp3` (`00:24+` : pluie douce, ruisseau audible) | ✅ |
| 10. Pas d'erreur `_arreter_ambiance_orpheline` à la fermeture | `sortie.txt` des 4 parties (`sup_village_vivant_matin`, `jour`, `nuit_pluie`, `place_forge_2`) : aucune `SCRIPT ERROR` ni `_arreter_ambiance_orpheline` | ✅ |
| 11. Les gens (bancs, discussions sans texte, forgeron, jardinier) | Pas vérifié (place, forge et jardins à l'est du pont non atteints) | ❌ |
| 12. Pas (poussière en courant, éclaboussures flaques) | Pas vérifié | ❌ |
| 13. Eau (écume pierres/piles du pont + ronds pluie) | `03_artisans_14h.png` (écume nette autour des pierres et piles du pont), `03_pont_nuit_pluie.png` (ronds blancs sur l'eau sous la pluie) | ✅ |

---

## Ses goûts (d'après `docs/regles/gouts_issouf.md` et ses choix)

| Ses goûts | Respecté ? | Preuve |
|---|---|---|
| **Vivant et riche** : choses qui bougent, variations, animaux | Partiel | Papillons, lucioles, fumée, écume, vent et chat qui dort/marche vus autour du pont ; vie du bourg (place, forge, PNJ) non vérifiable à cause du blocage au pont. |
| **Jamais vide** | Partiel | Les abords de la maison d'Aldren et du ruisseau sont bien animés ; place du marché et rues est non vues. |
| **Personnages** tournés du bon côté, entiers, au bon endroit ; rien qui gêne la circulation (« suivre les routes ») | ❌ | Sur `sup_village_vivant_place_forge_2/01_place_marche.png`, le lampadaire ouest est encore collé juste devant le bas de l'entrée du pont et bloque le héros qui arrive sur le chemin. |
| **Pas de flou** (pixel art net) | ✅ | Fumée, balancement au vent, papillons, lucioles, écume et ronds de pluie sont tous en pixels nets sans flou (`03_artisans_14h.png`, `02_pont_nuit_clair_apres.png`). |

**Ce qui risque de ne pas lui plaire** : se retrouver bloqué contre le lampadaire à l'entrée du pont en voulant simplement traverser vers la place du marché, et ne pas avoir pu constater toute la vie de la place et de la forge à cause de ce blocage.

---

## Corrections à faire
1. **Débloquer l'accès au pont de Valcreux (`valcreux.gd`)** : déplacer le lampadaire ouest (et vérifier le lampadaire est) plus loin du bord du chemin/entrée du pont afin qu'un joueur qui vient de la maison d'Aldren (tout droit à droite ou en suivant le chemin) puisse entrer sur le pont sans se bloquer contre le lampadaire ni la rambarde.
2. **Permettre une nouvelle passe de vérification complète** : une fois le passage du pont libre, vérifier en jeu (parties robot + photos + `son.mp3`) les points non vérifiés : fumée/braises de la forge et des braseros, herbes traversées, moineaux sur la place, sons localisés (forge, brasero, fontaine, marché), PNJ (assis sur bancs, discussion avec bulles, forgeron, jardinier) et pas (poussière en courant, éclaboussures dans les flaques).
3. **Tests** : `test_monde_vivant` (8/8) et `test_monde_vivant_2` (6/6) passent, mais `test_fiches_comme_l_atelier` a échoué dans `outils\tests_court.bat` (730/731) — à signaler à Claude même si hors périmètre village vivant.
