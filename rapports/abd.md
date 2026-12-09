# Rapport de Abd — Odyssey

<!-- DÉBUT : CE QUE TU DOIS TESTER (écrit par l'équipe, ne pas modifier) -->
## 🎯 Ce que tu dois tester

**Nouveau dans cette version (version du 08/12, soir) :**
- première partie ! Lisez LISEZ-MOI_TESTEUR.md, puis jouez dans vos bacs à sable et écrivez tout ce qui vous surprend, même les petites choses.

### 🌦️ Météo (F6 (et F11))

**Y aller :** `F6` (ou `²` puis `aller bac meteo`), et `F11` n'importe où dehors.

**À faire :**

1. Tape `²` puis `essai 1` (clair), `essai 2` (nuageux), `essai 3` (pluie), `essai 4` (brouillard), `essai 5` (orage) en fermant le terminal pour voir chaque temps.
2. Sous la pluie (`essai 3`), observe Pia, Tom (à son étal) et Lou (marqueur de quête).
3. Regarde le sol en terre sous la pluie, puis remets le beau temps (`essai 1`) et attends un peu.
4. Appuie sur `F12` plusieurs fois pour voir les ombres et la météo la nuit, puis appuie sur `F11` pour faire tourner les météos.
5. Tape `²` puis `essai 0` pour revenir au hasard du jour.

**Tu dois voir :** Chaque météo s'installe en quelques secondes ; Pia rentre chez elle sous la pluie mais Tom et Lou restent dehors ; des flaques apparaissent sur la terre sous la pluie puis sèchent.

**C'est un bug si :** Pia reste flâner sous la pluie ; Lou rentre et empêche de prendre sa quête ; la pluie traverse l'écran dans un intérieur.

### 🕐 Horaires des PNJ (F9)

**Y aller :** `F9` (ou `²` puis `aller bac horaires`).

**À faire :**

1. Regarde l'heure actuelle et repère où sont Odile, Bram, Mira et le Promeneur.
2. Appuie sur `F12` (+2 heures) plusieurs fois et suis leurs déplacements : matin, midi, après-midi, soir.
3. À 15 h, regarde Mira entrer dans la boulangerie ; après 20 h / 21 h, regarde les villageois rentrer chez eux.
4. La nuit, approche-toi de la porte d'une maison où quelqu'un dort et appuie sur `E`.
5. Vérifie que le Promeneur sans horaire continue de se promener jour et nuit.

**Tu dois voir :** Odile va de sa boulangerie à son étal puis sur la place ; Bram va au champ ; Mira va au puits puis chez Odile ; la nuit, frapper à une porte fermée indique que l'habitant dort.

**C'est un bug si :** Un villageois reste figé en chemin sans raison ; il reste dehors toute la nuit malgré son horaire ; on ne peut pas frapper à sa porte la nuit.

### 😊 Émotes (aller bac emotes)

**Y aller :** `²` puis `aller bac emotes`.

**À faire :**

1. Observe les villageois automatiques : Chanteuse (`♪`), Grincheux (`💢`, `...`), Inquiète (`💧`), Rêveuse (`✦`, `?`).
2. Approche-toi du Garde à droite (`💧`), puis cours (`Maj`) tout près d'un villageois.
3. Regarde le Messager caché derrière la maison (son « ! » doré passe au-dessus du toit), le Rapporteur (`?`) et le Patient (`!` gris).
4. Tape `²` puis `essai 1` à `essai 9` pour afficher chaque émote sur le héros, puis `essai 0` pour faire tourner les marqueurs.
5. Appuie sur `F12` jusqu'à la nuit et regarde les « Z » sortir de la maison du Dormeur.

**Tu dois voir :** Les bulles d'émote apparaissent nettement au-dessus des têtes ; courir près d'un PNJ déclenche « ! » ; `essai 0` fait tourner les marqueurs de quête ; des « Z » sortent de la porte du Dormeur.

**C'est un bug si :** Le « ! » du Messager reste caché derrière le toit ; `essai 1` à `9` n'affiche rien sur le héros ; les bulles restent bloquées indéfiniment.

### 🏠 Intérieur (aller bac interieur)

**Y aller :** `F3` puis entre dans la maison « Intérieur de test » (`E` sur la porte), ou `²` puis `aller bac interieur`.

**À faire :**

1. Parle à la marchande derrière le comptoir (`E`) pour vérifier que le comptoir ne bloque pas le dialogue.
2. Approche-toi du placard / bibliothèque au fond à droite et appuie sur `E` pour lire.
3. Approche-toi du lit en bas à droite, appuie sur `E` et teste « Oui » puis « Non ».
4. Essaie de marcher contre les murs et les meubles pour vérifier les collisions.
5. Place-toi devant la porte en bas et appuie sur `E` pour ressortir dehors.

**Tu dois voir :** On parle à la marchande à travers le comptoir ; la bibliothèque affiche un texte ; le lit propose de dormir (Oui / Non) ; la porte ramène devant la maison dehors.

**C'est un bug si :** Tu ne peux pas parler à la marchande derrière le comptoir ; tu traverses un mur ou un meuble ; la porte de sortie te bloque ou te téléporte au mauvais endroit.

## ✍️ Ton rapport

Pour chaque point : où, ce que tu as fait, ce que tu vois, ce que tu attendais, et la **version** (en bas du menu Échap, ex. « v0.1.0 (mise à jour 47) »).
Un de tes points est marqué 🔍 (corrigé) ? Essaie-le, puis écris dessous « vérifié, c'est réglé » ou « pas réglé ».
<!-- FIN : CE QUE TU DOIS TESTER -->

> **Abd : écris JUSTE EN DESSOUS de cette ligne**, un point par bug ou remarque. Images dans `rapports_medias/abd/`, puis lance `Envoyer_rapport.bat`.
> Tes zones de test et ce qu'il y a de nouveau à tester : voir `TABLEAU_EQUIPE.md` (ne le modifie pas, il est mis à jour par l'équipe).
> Format : **Où :** … — **Ce que j'ai fait :** … — **Ce que je vois :** … — **Ce que j'attendais :** …
> **Une idée pour le jeu ?** (fonction, histoire, menu, son…) : écris **Idée :** … — **Pourquoi :** … Chaque idée est lue, et la réponse arrive ici.
> Image : `![description](../rapports_medias/abd/nom_de_la_capture.png)`
> Les réponses de l'équipe arrivent sous tes points, sur des lignes qui commencent par **→**.

> ✅ **Rapports du 09/12 pris en compte** (points #7 et #8). Merci Abd !

Il y a un léger décalage lorsque je relâche le bouton pour avancer : le personnage met une fraction de seconde avant de s'arrêter.
→ **#7** : c'est voulu pour l'instant. Le héros avance **case par case** (comme dans Pokémon) : quand tu relâches la touche, il finit la case commencée avant de s'arrêter (jusqu'à un quart de seconde). Ta remarque est notée : la réponse arrivera ici.

Le systeme de puissance est à revoir car je suis niveau 1 et je peux battre un monstre de niveau 2 en quelques coups
→ **#8** : merci, bonne remarque. Dans les bacs à sable de combat, le héros d'essai a la force d'un niveau 5 pour tester vite, et les premiers monstres sont faibles exprès. L'équilibre des combats n'est pas encore réglé : ta remarque est notée, la réponse arrivera ici.

<!-- DÉBUT : TES ANCIENS RAPPORTS (déjà traités, ne pas modifier) -->
## 📁 Tes anciens rapports (déjà traités)

(Aucun pour l'instant.)
<!-- FIN : TES ANCIENS RAPPORTS -->
