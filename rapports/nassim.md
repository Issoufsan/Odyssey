# Rapport de Nassim — Odyssey

<!-- DÉBUT : CE QUE TU DOIS TESTER (écrit par l'équipe, ne pas modifier) -->
## 🎯 Ce que tu dois tester

**Nouveau dans cette version (version du 08/12, soir) :**
- première partie ! Lisez LISEZ-MOI_TESTEUR.md, puis jouez dans vos bacs à sable et écrivez tout ce qui vous surprend, même les petites choses.

### 🎒 Grand menu (Tab) : sac, héros, journal, barre rapide, équipement (Tab)

**Y aller :** Appuie sur `Tab` n'importe où en jeu (idéalement dans `F3` après avoir ouvert le coffre d'équipement).

**À faire :**

1. Appuie sur `Tab` pour ouvrir le grand menu sur l'onglet « Sac ».
2. Appuie encore sur `Tab` pour passer à « Héros », puis « Journal », puis revenir à « Sac ».
3. Clique sur les onglets en haut avec la souris pour vérifier le changement direct.
4. Dans « Héros », équipe un casque, une armure et une épée pris dans le coffre d'équipement (`F3`), puis retire-les.
5. Ferme avec `Échap` ou `I` / `C` / `J`, puis teste l'ouverture directe avec `I`, `C` et `J`.

**Tu dois voir :** Le menu prend tout l'écran avec une bande d'onglets en haut ; l'équipement équipé se voit sur le héros dans le menu ET sur la carte ; le casque cache le chapeau du héros.

**C'est un bug si :** Le casque et le chapeau s'affichent en même temps ; l'équipement ne se voit pas sur la carte ; `Tab` ne fait pas tourner les 3 onglets.

### 🎨 Atelier du créateur (look du héros) (F2, dans le village d'essai)

**Y aller :** `F2` (village d'essai), puis marche en haut à gauche jusqu'à la maison blanche et appuie sur `E` devant la porte.

**À faire :**

1. Change des options dans les 4 onglets (« Corps », « Cheveux », « Tenue », « Accessoires ») avec les flèches ou la souris.
2. Tourne l'aperçu du héros à gauche avec `◄ ►` ou `Q` / `D`, puis clique sur « Marcher ».
3. Clique sur « Aléatoire », puis clique sur « Annuler » (ou `Ctrl+Z`) pour revenir en arrière.
4. Clique sur « Commencer » pour valider ton nouveau look.
5. Rouvre l'atelier et quitte avec `Échap` ou `Retour arrière` pour vérifier que rien ne change.

**Tu dois voir :** Le héros en grand à gauche reflète chaque choix en direct ; « Annuler » restaure le look précédent ; après « Commencer », ton héros garde ce look sur la carte.

**C'est un bug si :** L'aperçu ne correspond pas au look sur la carte ; « Annuler » ne remet pas le look d'avant ; le bandeau du jeu passe par-dessus l'écran du créateur.

### 💾 Sauvegarde, et son donjon (F8, aller bac donjon)

**Y aller :** `F8` (ou `²` puis `aller bac sauvegarde`), puis marche tout à droite pour entrer dans la crypte (`aller bac donjon`).

**À faire :**

1. Ramasse des objets au sol et ouvre le coffre (`E`) pour y prendre ou poser un objet.
2. Tape `²` puis `essai 1` pour perdre un cœur, puis prie à l'autel (`E`) pour te soigner et sauvegarder.
3. Appuie sur `Échap` et sauvegarde sur un emplacement, puis va tout à droite dans la crypte (donjon).
4. Dans la crypte, appuie sur `Échap` loin de l'autel, puis approche-toi à moins de 2 cases de l'autel au fond à gauche et appuie sur `Échap`.
5. Recharge ta partie depuis le menu principal (« Retour au menu principal » puis « Charger »).

**Tu dois voir :** L'autel rend tous tes PV et sauvegarde ; dans le donjon, « Sauvegarder » est grisé loin de l'autel et actif près de lui ; après rechargement, le coffre et les objets ramassés restent comme tu les as laissés.

**C'est un bug si :** Les objets déjà ramassés réapparaissent après rechargement ; « Sauvegarder » est actif partout dans le donjon ; l'autel ne soigne pas.

### 🛒 Boutique (F7)

**Y aller :** `F7` (ou `F2` puis sortie sud-est, ou `²` puis `aller bac boutique`).

**À faire :**

1. Parle à Maëlle (le « ! » doré à droite) avec `E` pour prendre la quête « Un gâteau pour Maëlle ».
2. Appuie sur `J` pour vérifier que la quête apparaît dans le journal.
3. Parle à la Marchande d'essai (`E`) puis choisis « Acheter / vendre ».
4. Achète un gâteau (clic ou `E` en haut), puis vends un objet en bas (essaie aussi `Maj` pour toute une pile).
5. Donne le gâteau à Maëlle (`E`), puis reparle à la marchande ; teste aussi `²` puis `essai 2` (amitié) et `essai 3` (recommencer).

**Tu dois voir :** Le nouvel objectif s'affiche en haut de l'écran ; ton compteur de pièces baisse à l'achat et monte à la vente ; quand l'amitié monte (`essai 2`), les prix baissent ; la quête se termine chez Maëlle avec 10 pièces.

**C'est un bug si :** Tu peux acheter sans avoir assez de pièces ; la quête reste bloquée après avoir acheté le gâteau ; les pièces ne changent pas.

## ✍️ Ton rapport

Pour chaque point : où, ce que tu as fait, ce que tu vois, ce que tu attendais, et la **version** (en bas du menu Échap, ex. « v0.1.0 (mise à jour 47) »).
Un de tes points est marqué 🔍 (corrigé) ? Essaie-le, puis écris dessous « vérifié, c'est réglé » ou « pas réglé ».
<!-- FIN : CE QUE TU DOIS TESTER -->

> **Nassim : écris JUSTE EN DESSOUS de cette ligne**, un point par bug ou remarque. Images dans `rapports_medias/nassim/`, puis lance `Envoyer_rapport.bat`.
> Tes zones de test et ce qu'il y a de nouveau à tester : voir `TABLEAU_EQUIPE.md` (ne le modifie pas, il est mis à jour par l'équipe).
> Format : **Où :** … — **Ce que j'ai fait :** … — **Ce que je vois :** … — **Ce que j'attendais :** …
> **Une idée pour le jeu ?** (fonction, histoire, menu, son…) : écris **Idée :** … — **Pourquoi :** … Chaque idée est lue, et la réponse arrive ici.
> Image : `![description](../rapports_medias/nassim/nom_de_la_capture.png)`
> Les réponses de l'équipe arrivent sous tes points, sur des lignes qui commencent par **→**.

<!-- DÉBUT : TES ANCIENS RAPPORTS (déjà traités, ne pas modifier) -->
## 📁 Tes anciens rapports (déjà traités)

(Aucun pour l'instant.)
<!-- FIN : TES ANCIENS RAPPORTS -->
