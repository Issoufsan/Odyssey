# Rapports de test d'Odyssey

Court exprès : seulement **quoi tester**, **ce qui a changé** et **les questions sur le test**. Les anciens rapports : `archives/rapports_anciens.md`.
**Version à jouer : `../Odyssey_Stable/Jouer.bat`** (raccourci sur ton Bureau : « Jouer à Odyssey »). **Tes rapports : ici seulement** (dans `Odyssey_Stable`, `Mon_rapport.bat` ouvre ce fichier). Tes images et vidéos collées ici vont toutes seules dans `rapports_medias/` (sur ton PC seulement). Une fois un rapport traité, ses fichiers sont gardés dans `rapports_medias/historique/<date>/` (jamais supprimés).

---

## 🧪 À TESTER (mis à jour à chaque étape)

0. **Nouveau (08/12 après-midi)** : F2, sortie **est-nord-est** « Compagnons (Lysa) » : elle te suit, contourne la clôture, s'arrête avec toi ; E sur elle : Parler, Donner un objet (pomme, couteau = ♥ ; fromage, trèfle = 💢), Attends ici / Suis-moi ; touche 1 = elle est loin et revient ; 2 = cadeaux dans le sac. Aussi : **musique plus basse**, **rond d'endurance** plus écarté de la tête, **l'ombre de la caisse** suit la caisse quand tu la pousses. Ta partie est recopiée dans les sauvegardes de la version stable : vérifie qu'elle est bien là.
   - **Terminal (²)** : tape `met` puis Tab → `meteo` ; Tab encore → la liste des temps sous la ligne, chaque Tab passe au suivant (aussi `aller b` + Tab, `objet pot` + Tab).
   - **Barrière de l'énigme** (F2, pousser) : une petite rune éteinte sur le poteau ; E devant → « Fermé. La même rune est gravée sur le bouton au sol. » ; caisse sur le bouton → la rune s'allume en or.

#* Lysa nous suive, mais revois ça, ce n'est pas naturelle et réaliste, 

1. **Pousser / porter (nouveau)** : F2, puis la sortie **en bas à gauche** (petit sentier sous la grande rue), E.
   - Marche contre une caisse en gardant la flèche : petit effort, puis elle glisse d'une case et le héros suit, bras tendus (4 directions). 
   #* ça marche, avec bug des ombre du objet en question 
   - Caisse contre la remise ou vers l'eau : elle ne bouge pas. Le rocher gris : « Trop lourd… » et une goutte de sueur.
   - E devant le seau : il passe au-dessus de la tête. Marche (plus lent, pas de course). E devant la porte ou devant Aude : « Pose d'abord ce que tu portes. » E face à une case libre : posé.
   - Énigme : la caisse de droite (sous la rue) 2 fois à droite puis 2 fois en haut, sur la dalle à rune → rune dorée, la barrière s'efface, la pomme est accessible. **R** remet tout en place.
   - (La touche F pour porter, décidée tout à l'heure, n'est pas encore faite : c'est E pour l'instant.)
2. **Échap dans la fenêtre du Système** : C, puis Échap → la fenêtre se ferme, **sans** ouvrir la pause.
3. **Cadre d'aide** : dans chaque bac à sable (F3 à F10), en haut à droite, un petit parchemin : le nom du lieu et ses touches. Dans le vrai jeu (F1) : pas de cadre.
4. **Météo partout dehors** : dans n'importe quel bac à sable en plein air, F11 change bien le temps (pluie, brouillard…).
5. **Ombres** : F3, regarde les coffres, la bibliothèque, le tonneau, la pomme, le pain, le champignon : une ombre douce dessous. Aussi dans les maisons. Pas de taches sous les clôtures.
6. **Le chat** (F3, il dort près du « z ») : son ombre est collée sous lui, il ne flotte plus.
7. **Enclos des monstres** (F3, en haut à droite) : approche du portail → le battant s'ouvre, puis se referme quand tu t'éloignes. Les mannequins respirent et se tournent vers toi quand tu approches.

## ✨ AJOUTÉ / CHANGÉ (depuis ton dernier test)
- Pousser / porter (bac à sable), Échap corrigé, cadre d'aide, météo dans les bacs, ombres partout, chat, portail, mannequins vivants.
- Les marqueurs « ! » et les bulles passent maintenant **au-dessus de la pluie** (avant : à la même hauteur).

## ❓ QUESTIONS SUR LE TEST
- Les ombres des petits objets : assez visibles, ou trop ?
- Le portail : l'ouverture se lit bien ?

---

## 📋 RAPPORT DU 2026-12-08 (midi) : tes remarques et mes réponses (→)
*(Ta vidéo : `rapports_medias/historique/2026-12-08_midi/`.)*

1. **« La musique du jeu est trop forte, même à 10 %, par rapport aux autres sons. »**
   → ✅ Corrigé : la musique était jouée à plein volume, alors que tous les bruitages sont baissés à la base. Elle a maintenant une base plus basse (−12 dB) : à réglage égal, elle reste sous les bruitages. Nouveau test.
2. **« Une aide pour compléter les commandes du terminal du développeur avec Tab. »**
   → ⬜ Oui : Tab complétera la commande (et les noms : lieux, objets, PNJ, drapeaux). Confié à Gemini.
3. **« Qu'est-ce que c'est, la commande drapeau oui/non ? »**
   → Un **drapeau** = un « interrupteur » de l'histoire (vrai ou faux), par exemple « a parlé à Elen » ou « a trouvé la lettre ». Les dialogues et les quêtes les regardent pour savoir quoi dire. `drapeau lettre_trouvee oui` le lève, `drapeau lettre_trouvee non` le baisse, `drapeau lettre_trouvee` dit s'il est levé. Ça sert à essayer une scène sans rejouer tout ce qui y mène.
4. **« Le son quand le perso est fatigué de courir : à changer ou enlever ? »**
   → ❓ Je te mets quelques sons à écouter et à choisir sur le site des choix (page « Sons »), avec « aucun son » parmi les choix.
5. **« La barre verte est trop collée au héros. »**
   → ✅ Le rond d'endurance est un peu plus loin de sa tête (6 pixels plus haut et plus à droite).
6. **Vidéo : « plusieurs problèmes d'ombre, porte qui ne s'ouvre pas ».** (regardée image par image, avec une grille)
   - **Une 2ᵉ ombre entre le héros et la caisse** : c'était l'ombre de la caisse, qui ne bougeait qu'à la FIN de sa glissade et restait donc en arrière. ✅ Corrigé : elle suit la caisse à chaque image. Nouveau test (et il échoue bien si on remet le bug).
   - **Vu de dos, le héros porte un grand tissu blanc** : c'est la **cape** que tu as choisie dans l'Atelier, restée dans sa couleur de base (blanc crème). Une cape ne se voit que de dos. Ce n'est pas un bug : tu peux changer sa couleur (ou l'enlever) dans l'Atelier (F2). Dis-moi si tu préfères une autre couleur par défaut.
   - **Le portail qui ne s'ouvre pas** (dans le bac à sable « pousser ») : c'est la **barrière de l'énigme**. Elle ne s'ouvre que quand la caisse de droite est sur la dalle à rune. Mais tu as raison : elle ressemble à un portail normal, c'est trompeur. ⬜ Je la rends plus claire : une rune éteinte dessus, et un message « Fermé par une rune » quand on appuie sur E devant.
7. **« Donner de meilleures consignes de vérification aux testeurs et aux tests. »**
   → ✅ Fait (voir plus bas) : le testeur de Gemini a maintenant une liste précise : chaque porte et barrière avec E, l'ombre de chaque objet qui bouge (image par image), le héros vu des 4 côtés, les sons à chaque action, et un essai avec le jeu à 10 % de volume.
8. **« Pouvoir améliorer l'endurance du sprint dans le jeu. »**
   → ❓ Bonne idée, comme dans Zelda ou Stardew Valley. Question dans le chat : comment la faire monter (niveaux, objets, nourriture, entraînement…).
9. **« Le bruit quand on s'approche des PNJ, à changer. »**
   → C'est le « bong » de la bulle « ! » quand un villageois te remarque. ❓ Il sera aussi sur la page « Sons » du site, à choisir.

**Aussi, réparé pendant ce test :** la version stable ne démarrait plus (liste des scripts de Godot pas refaite après la copie). Elle a maintenant **ses propres sauvegardes** (ta partie a été recopiée), on n'y lance **jamais** de test, et elle n'est **jamais mise à jour pendant que tu joues**.

## ✏️ RAPPORT D'ISSOUF (écris ici)

- Le son lorsqu'on ramasse des objets est le même pour tous les objets, à améliorer.
  → ✅ (Gemini, relu) Un son par genre d'objet : nourriture (plop), plante (feuilles), bois, métal, papier, pierre, verre (fiole), tissu ; les pièces gardent leur tintement. À écouter : ramasse une pomme, un cèpe, une potion.

- Tester les forêts denses : différentes zones et objets qu'on verra au long du CH1 (légendes : chapitre = CH1, référence de l'histoire = H1, etc.).
  → Ton choix : d'abord des **maquettes sur le site des choix** (page « Villages ») : c'est dans la liste des prochaines étapes.

- Le changement de la taille du texe n'est plus necesaire dans le bac à sable, revois les choses que on peux enlever dans la bac au sable, il commence à étre surchargé.
  → ✅ Panneau retiré (réglage : Échap > Réglages). Ton choix : 6 sorties retirées (horaires, scènes, émotes, météo, sauvegarde, dialogues : finis et dans le jeu ; F5-F10 ou terminal `aller bac`). Gardés : bac à sable principal, combat, boutique, pousser, faim, compagnons.

- Dans les menus du jeu, principal, les talles du texte ne sont pas coherentes selon le menu
  → ✅ Vu sur captures : chaque page se réduisait à sa façon pour tenir dans l'écran (74 %, 81 %, 100 %). Maintenant toutes les pages gardent la même taille. Test ajouté.

- Quand on pousse un objet, quand le hero est fatigué, il continue quand meme à pousser, à changer
  → ✅ Épuisé : « Trop fatigué… » + goutte de sueur, la caisse ne bouge plus ; il repousse quand la jauge remonte au tiers (comme la course). Test ajouté.

- Pour pousser, devoir maintenir F n'est pas bien : il faudrait juste appuyer. Et l'animation quand on pousse vers l'arrière a un bug. À vérifier (ou à demander à Gemini).
  → ✅ (Gemini, relu) **F = un appui** : il agrippe la caisse ; 2e appui sur F, flèche de côté, menu ouvert ou épuisement = il lâche. Agrippé : flèche opposée = il tire, flèche vers la caisse = il pousse. **Bug vu image par image** (`captures/tirer/`) : en tirant, le héros glissait À TRAVERS la caisse puis sautait en arrière à la fin du pas. Corrigé dans le déplacement commun (il suit la case visée, plus son regard). Tests ajoutés (4 sens, image par image) ; ils échouent bien si on remet le bug.
  → 🔨 Confié à Gemini : F appuyé une fois = on agrippe, encore F = on lâche ; et l'animation en tirant (vérifiée image par image).

![marche sur l eau](rapports_medias/historique/2026-12-08/marche_sur_l_eau.png) On passe sur l'eau (ameliorer les test pour eviter ce genre de choses)
  → ✅ Vu sur la grille : la caisse de démonstration était posée SUR un bord de mare (case avec un coin d'eau). Maintenant aucun objet ne peut arriver sur une case qui montre de l'eau, et la caisse est sur l'herbe. Nouveau test : chaque case d'eau de la mare refuse un objet (vérifié : il échoue si on remet le bug).

- Quand on pousse un objet jusqu'à un mur, on ne peux pas le reculer, comment cela marche sur les otres jeu, propose des solutions.
  → ✅ Ton choix, fait : **tirer** (F tenu face à la caisse + flèche opposée ; coûte de l'endurance) + **pierre à rune « Remettre »** à côté de l'énigme. Pas de remise en place partout (tu as raison : dans un village, ça se verrait).

- Les objets qu'on ramasse au sol, on devrais voir le nom, et pas "ramasser" ou les deux?
  → ✅ Les deux : « [E] Ramasser : Pomme » (Gemini, relu).

- Lorsqu'on veux parler à un pnj, c'est normal on ne vois pas son nom? 
  → ✅ Son nom est en titre en haut de la boîte (Gemini, relu).

- Sept n'as pas la mème aparance choisi.
  → ✅ AB1 (Gemini, vérifié côte à côte avec ton choix).

- Quand on veux donner un objet à un perso, il faut l'aspect de l'opject, et ses stats, donc à revoir.
  → ✅ Donner à Lysa ou nourrir Sept ouvre maintenant le SAC : on voit l'image et la fiche (effets) de chaque objet, on clique pour donner, Échap pour annuler.

- Lorsque je veux utiliser un objet (manger), message qui dit que je suis en plein forme, s'afiche, sauf que les details de l'objet le cache une grand partie.
  → ✅ Pendant un message, la fiche de l'objet s'efface (elle revient après 3 s).

#TERMINAL DEV
- Dans le terminal de dev, on ne peux pas avoir de l'xp, supprimer le perso qui sert à ça dans le bac à sable, et mettres ça dans le terminal.
- Pouvoir rendre le sprint invini, degats infini etc (un espece de mode dieux qui regroupe ça, en une commande, et separés.)
  → ✅ (Gemini, relu) Terminal : `xp 150`, `xp zero`, `sprint`, `force`, `invincible`, `dieu` (les trois). Maître d'armes retiré du bac à sable combat.

- On ne peux pas se téléporter sur les diferets bac à sables, surtout que maintenant il en à pleins, ça prend du temps de devoir marcher à chaque fois, et que les touches Fnumero ne sufficent plus
  → ✅ Le panneau d'accueil du village d'essai (devant toi en arrivant avec F2) : « [E] Voyager », liste de TOUS les bacs à sable. `aller bac faim` / `compagnons` ajoutés au terminal.

## ✏️ RAPPORT DE YANIS (écris ici)

- *(Exemple)* **Où :** Valcreux, place du village — **Ce que j'ai fait :** j'ai parlé à Elen avec E — **Ce que je vois :** la boîte de dialogue s'ouvre sans nom — **Ce que j'attendais :** voir « Elen » en haut de la boîte.

- Quand il y a un dialogue avec un personnage, on voit l'inventaire en bas et ça peut gâcher le texte !
  → Bien vu : c'est la barre rapide (cases 1 à 4). Elle sera cachée pendant les dialogues. ⏭️ À faire.
- Quand je prends un objet, il y a 4 mains, mdrr ![4 mains](rapports_medias/yanis/Capture d'écran 2026-12-08 195739.png)
  → Vu sur ta capture : en portant le sac, le héros garde ses bras normaux EN PLUS des bras levés. ⏭️ À corriger.

- Bug d'image ![combat](rapports_medias/yanis/Capture d'écran 2026-12-08 200659.png)
  → Merci ! Sur la capture, je vois surtout que le héros regarde vers nous au lieu de regarder le chef gobelin. C'est bien ça ? Sinon, dis précisément ce qui ne va pas (où sur l'image). ⏭️ À corriger.
  → Astuce : pour une image, mets la capture dans `rapports_medias/yanis/` et écris son nom dans le lien (sinon elle ne s'affiche pas).

