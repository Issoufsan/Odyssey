# Anciens rapports de test (rangés le 2026-12-07)

Les décisions sont dans `docs/DECISIONS.md`.

## Rangé le 2026-12-16 : points fermés

- 💬 Ressenti **barre rapide** (v0.1.9 (mise à jour 103)) *(ton rapport du site, 15/12 20:46)* <!-- site:mon-rapport-1797363972245 -->
  - *Texte* : cache le hero
  - ![capture_1797363954599.png](/_blob/c3f0d23d62b5347a28fb1791f2bf0d26)
  → #40 : vu sur ta photo. Au bord du bas d'une carte, la caméra s'arrête et le héros descend derrière la barre. 3 idées t'attendent dans le journal du site Équipe (#40).
  → 15/12 (soir) : ton choix est A, à l'essai. La barre passe en haut quand tu es tout en bas, puis redescend. À vérifier.

- 🐞 Bug **Ponts** (v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 17:09)* <!-- site:mon-rapport-1797091745175 -->
  - *Ce que j'ai vu* : À revoir, les ponts : ils devraient être décalés vers le haut pour être bien alignés sur la route. Là, ils sont un peu décalés.
  - ![capture](/_blob/2319d03eb6983fe1d998712b3101573c)
  → #22, corrigé : les ponts sont remontés et alignés sur la route (vérifié sur une image du jeu).
  → 14/12 : fermé ; le style des ponts passe en maquettes (#36).

- 🐞 Bug **Menus** (🟠, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 16:47)* <!-- site:mon-rapport-1797090469810 -->
  - *Ce que j'ai vu* : Je ne sais plus.
  - [🎬 vidéo](/_blob/2adc3961a984319e1f53e64dc7541b1c)
  → #21, corrigé : ta vidéo montre le menu du sac qui change de taille quand on passe d'un objet à l'autre. Il garde maintenant la même taille.
  → 14/12 : fermé ; ce menu sera refait (#32, #34).

- 💬 Ressenti **Ombre des bancs** (🛒 Boutique, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 11:45)* <!-- site:mon-rapport-1797072333296 -->
  - *Texte* : L'ombre des bancs est à revoir.
  - ![capture](/_blob/cdeb7143d6e2eeeec971bd600ae2fbb8)
  → #19, corrigé : l'ombre part maintenant du pied du banc. La même correction règle les objets qui avaient l'air de flotter (#14).

- ![combat](../rapports_medias/issouf/combat_2026-12-10.png) Le combat est totalement à revoir : les animations ; le format du menu des attaques est bien, mais tout ce qui est style, position, taille, et l'affichage des détails qui prennent trop de place. Faire des propositions sur le site. *(ta note du 10/12)*
  → 🔨 **#9** au tableau. Sur ta capture : le menu en losange recouvre le nom du loup, le cadre « Défense » cache la moitié de l'écran et le loup, tout est très gros. Des maquettes A/B/C arrivent sur le site des choix (page « L'écran de combat ») : disposition, taille, détails plus discrets, animations.
  → 15/12 : maquette choisie, le losange puis les cases, avec une couleur par action (B). Il reste à le coder.

## Rangé le 2026-12-15 : points fermés

- 🐞 Bug **objets** (🟢, v0.1.8 (mise à jour 98)) *(ton rapport du site, 15/12 16:05)* <!-- site:mon-rapport-1797347151522 -->
  - *Ce que j'ai vu* : Le problème : l'objet est au sol, mais on le traverse et il devient transparent. Ce n'est pas logique.
  - ![capture_1797347108224.png](/_blob/ffa1a38a00c8b2518e8a1f590475a576)
  → #38 : vu sur ta photo. C'est la 3e caisse, posée sur les deux autres : le jeu laisse passer derrière le tas et efface le haut. Comme elle a l'air posée au sol, on ne doit pas pouvoir la traverser. Proposition : bloquer aussi le passage derrière le tas, partout dans le jeu.
  → 15/12, 17 h : on ne passe plus derrière le tas.
  - *Ta réponse (15/12 16:26)* : Sauf qu'à première vue, la caisse n'est pas du tout posée sur les autres, c'est plutôt ça le problème.
  → Tu as raison : c'est un bac ouvert, avec des pieds, donc il ne s'empile pas bien. 3 idées t'attendent sur le site des choix, page « Le tas de caisses ».

- 🐞 Bug **limites** (🟢, v0.1.8 (mise à jour 98)) *(ton rapport du site, 15/12 16:02)* <!-- site:mon-rapport-1797346968096 -->
  - *Ce que j'ai vu* : Le héros marche sur l'eau.
  - ![capture_1797346953401.png](/_blob/42f33fdb6172c37a92b9c73782879e25)
  → #37 : vu sur ta photo (bac à sable « pousser et porter »). La pointe de la mare n'a qu'un petit coin d'eau, et le jeu ne bloque une case qu'à partir de deux coins. À corriger pour toutes les eaux du jeu à la fois.
  → 15/12, 17 h : corrigé, à vérifier. Plus de marche sur l'eau, dans le bac à sable comme dans le village, les champs et la lisière. Deux passages étroits restent ouverts dans les champs, au bord de l'étang.

- 🐞 Bug **Marche, touches ZQSD** (🟠, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 22:09)* <!-- site:mon-rapport-1797109758748 -->
  - *Ce que j'ai vu* : Quand j'avance avec D puis que j'appuie en même temps sur Q, le héros change de direction : c'est plus fluide. Mais ça ne marche pas dans l'autre sens (Q puis D). Pareil pour S puis Z, qui marche, mais pas l'inverse. Améliorer aussi la réactivité des touches, si possible.
  → #30, corrigé : la dernière touche appuyée gagne toujours, dans les 4 directions. Pour la réactivité, dis-moi ton avis en jouant.

- 🐞 Bug **Village** (🏘️ Le vrai jeu : Valcreux (village, maisons, PNJ, quêtes), 🟢, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 21:56)* <!-- site:mon-rapport-1797109018966 -->
  - *Ce que j'ai vu* : J'arrive à passer sur cet objet, juste devant le héros : c'est voulu ?
  - [🎬 vidéo](/_blob/b6b695b4550067a4bebdf73696e02de8)
  → #28 : non, ce n'était pas voulu. La corde à linge bloque maintenant le passage.

- 🐞 Bug **Placements** (🏘️ Le vrai jeu : Valcreux (village, maisons, PNJ, quêtes), 🟠, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 21:53)* <!-- site:mon-rapport-1797108801671 -->
  - *Ce que j'ai vu* : Comme tu peux voir, la route est barrée à cause du mauvais placement des objets. À revoir : placer plus intelligemment les éléments de ce village et des futurs. Faire des maquettes pour le village et les prochains.
  - ![capture](/_blob/f86c241f41e7819e1343c5fe73b19249)
  → #27 : la route est dégagée. Pour ranger toute la place, 3 idées t'attendent avec de vraies images du jeu : site des choix, page « Place de Valcreux ». Les mêmes règles serviront pour les prochains villages.

- 🐞 Bug **Faim** (🍖 Faim, 🟠, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 21:51)* <!-- site:mon-rapport-1797108699195 -->
  - *Ce que j'ai vu* : Tu peux voir le bug (image).
  - ![capture](/_blob/8a2269bc691c4b58326de37eab14268e)
  → #26, corrigé : le panneau de la faim cachait d'autres informations. Il est maintenant en bas à droite.
  → 14/12 : fermé. La faim n'est pas développée pour l'instant ; son bac à sable reste en attente.

- 🐞 Bug **Scènes** (🟠, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 17:53)* <!-- site:mon-rapport-1797094408162 -->
  - *Ce que j'ai vu* : Je ne sais plus, tu peux la supprimer.
  - ![capture](/_blob/5a57bbadbc5563efea32f67b99c2bbda)
  → D'accord, je ferme ce rapport.

- 🐞 Bug **Poules et animaux** (🟠, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 17:47)* <!-- site:mon-rapport-1797094051185 -->
  - *Ce que j'ai vu* : Ces poules barrent le passage, ça pourrait nous bloquer.
  - ![capture](/_blob/11f4ad5180146e82fc1655e4d96fc99e)
  → #25, corrigé : quand tu avances vers un animal, il s'écarte. S'il n'a pas de place, il te laisse passer.

- 💬 Ressenti **Bac à sable** (🟠, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 17:44)* <!-- site:mon-rapport-1797093864201 -->
  - *Texte* : Je ne sais plus.
  → Pas de souci. Sans image ni détail, je ne peux rien corriger : je ferme ce rapport sans numéro. Si tu revois le problème, refais un rapport.

- 💬 Ressenti **Bibliothèques** (🟢, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 17:42)* <!-- site:mon-rapport-1797093758549 -->
  - *Texte* : Certaines bibliothèques ne sont pas accessibles.
  → #24, corrigé chez Maître Aldren : ses deux bibliothèques se fouillent. Celles de la chapelle et de l'échoppe se regardent seulement, c'est voulu ; dis-moi si tu veux y trouver quelque chose.

- 🐞 Bug **Sac** (🟠, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 17:39)* <!-- site:mon-rapport-1797093572647 -->
  - *Ce que j'ai vu* : Je ne sais plus.
  → Réuni avec #21 (le menu du sac qui changeait de taille), corrigé.

- 🐞 Bug **BUG** (🔴, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 17:36)* <!-- site:mon-rapport-1797093389881 -->
  - *Ce que j'ai vu* : Je ne sais plus.
  → Pas de souci. Sans image ni détail, je ne peux rien corriger : je ferme ce rapport sans numéro. Si tu revois le problème, refais un rapport. Tu l'avais mis en 🔴 : si quelque chose te bloque encore, dis-le-moi tout de suite, même en une ligne.

- 💡 Idée **Pièces** (v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 17:26)* <!-- site:mon-rapport-1797092765495 -->
  - *Texte* : Je ne sais plus.
  → Pas de souci. Sans image ni détail, je ne peux rien corriger : je ferme ce rapport sans numéro. Si tu revois le problème, refais un rapport.

- 💬 Ressenti **Menu TAB** (🟠, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 17:18)* <!-- site:mon-rapport-1797092329327 -->
  - *Texte* : Je ne sais plus.
  → Pas de souci. Sans image ni détail, je ne peux rien corriger : je ferme ce rapport sans numéro. Si tu revois le problème, refais un rapport. Le menu Tab a déjà changé : un 2e appui sur Tab le ferme (#11).

- 💡 Idée **Sauvegardes / donjon** (🟢, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 16:55)* <!-- site:mon-rapport-1797090946800 -->
  - *Texte* : Je ne sais plus.
  → Pas de souci. Sans image ni détail, je ne peux rien corriger : je ferme ce rapport sans numéro. Si tu revois le problème, refais un rapport.

- 🐞 Bug **Objets** (🟠, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 16:39)* <!-- site:mon-rapport-1797089963165 -->
  - *Ce que j'ai vu* : Je crois que c'est une vidéo : on passe sous les tables.
  - [🎬 vidéo](/_blob/c04159a9929489d246a2b1a4254864fe)
  → #20, corrigé : sur ta vidéo, c'est une pile de caisses dont celle du haut flottait. Les caisses sont maintenant posées les unes sur les autres, et on ne passe plus dessous.
  → 14/12 : fermé. Les autres caisses mal posées ont leur ticket : #35.
  → 14/12 (nuit) : #35 corrigé, le tas de 3 caisses a un nouveau dessin (échoppe, moulin, boutique, Valcreux). À vérifier ; si tu pensais à un autre tas, envoie une image.

- 🐞 Bug **ENDURANCE** (📦 Pousser / porter, 🟠, À chaque fois, v0.1.4 (mise à jour 82)) *(ton rapport du site, 10/12 23:53)* <!-- site:mon-rapport-1796943201129 -->
  - *Ce que j'ai vu* : Quand on porte un objet, l'endurance s'épuise, mais le héros continue à marcher.
  → #17. À décider en le corrigeant avec toi : à endurance vide en portant, le héros pose l'objet ou ralentit fortement (je te proposerai).

- 🐞 Bug **MOUVEMENT** (📦 Pousser / porter, 🟠, v0.1.4 (mise à jour 82)) *(ton rapport du site, 10/12 23:49)* <!-- site:mon-rapport-1796942970822 -->
  - *Ce que j'ai vu* : Quand on se déplace en portant un objet, l'objet ne change pas de position comme le héros : il reste à sa place de départ.
  → #16. L'objet doit rester au-dessus de la tête du héros : à corriger.
  → 14/12 : pas réglé, l'objet porté ne se tourne avec le héros que vers la gauche et le bas. À corriger pour le haut et la droite.
  → 14/12 (nuit) : filmé dans les 4 sens, l'objet suit bien le héros. Mais il n'a qu'un seul dessin, de face, que le jeu retourne vers la gauche : vers le haut et la droite, il ne change pas. Il faut choisir (#16, journal du site Équipe).
  → 15/12 : ton choix est B, l'objet garde un seul dessin. #16 est fermé.

- 💬 Ressenti **MOUVEMENT** (v0.1.4 (mise à jour 82)) *(ton rapport du site, 10/12 23:46)* <!-- site:mon-rapport-1796942817996 -->
  - *Texte* : À l'arrêt, un appui court sur ZQSD fait déjà marcher le héros : pas pratique, par exemple pour choisir où poser un objet porté. Un appui court devrait seulement le tourner, et un appui un peu plus long le faire marcher.
  → #15. Oui, je comprends : comme dans Pokémon, un appui court tourne le héros sur place, un appui plus long le fait marcher. À faire (petit changement).

- 🐞 Bug **Endurance** (🟠, À chaque fois, v0.1.4 (mise à jour 82)) *(ton rapport du site, 10/12 22:20)* <!-- site:mon-rapport-1796937658113 -->
  - *Ce que j'ai fait* : Je cours, j'appuie puis je lâche : arrive au hasard.
  - *Ce que j'ai vu* : La touche pour courir (Maj) semble rester enfoncée : même relâchée, le héros continue à courir et vide son endurance. Difficile à trouver de mon côté ; à tester avec un agent, sinon j'essaierai un autre clavier.
  → #13. Je chercherai d'abord dans le code et avec un test automatique (appuyer puis lâcher très vite). Pas besoin de changer de clavier pour l'instant.

- 💡 Idée **Menu journal** (🟢, v0.1.4 (mise à jour 82)) *(ton rapport du site, 10/12 22:09)* <!-- site:mon-rapport-1796936960258 -->
  - *Texte* : Supprimer le texte après « Aucune » (« parler aux villageois... ») et mieux placer le message « aucune quête pour le moment ». Faire des maquettes pour choisir ; petit détail, pas important.
  → 💡#12. Des maquettes viendront sur le site des choix.

- 💡 Idée **MENU TAB** (v0.1.4 (mise à jour 82)) *(ton rapport du site, 10/12 22:05)* <!-- site:mon-rapport-1796936738286 -->
  - *Texte* : Fermer le menu Tab (inventaire) au deuxième appui : c'est mieux, car les autres onglets ont déjà leur accès rapide.
  → 💡#11. Bonne idée : Tab ouvre, Tab ferme.
  → 15/12 : tu as fermé #11, c'est réglé.
  → 14/12 : rouvert. Tab ferme bien le menu ; il reste à pouvoir changer d'onglet en cliquant dessus.
  → 14/12 (nuit) : corrigé. Depuis l'onglet Sac, le clic n'arrivait pas aux onglets. À vérifier.

## Rangé le 2026-12-08 (soir) : rapports d'Issouf lus et validés

### 🧪 À TESTER (mis à jour à chaque étape)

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

### ✨ AJOUTÉ / CHANGÉ (depuis ton dernier test)
- Pousser / porter (bac à sable), Échap corrigé, cadre d'aide, météo dans les bacs, ombres partout, chat, portail, mannequins vivants.
- Les marqueurs « ! » et les bulles passent maintenant **au-dessus de la pluie** (avant : à la même hauteur).

### ❓ QUESTIONS SUR LE TEST
- Les ombres des petits objets : assez visibles, ou trop ?
- Le portail : l'ouverture se lit bien ?

---

### 📋 RAPPORT DU 2026-12-08 (midi) : tes remarques et mes réponses (→)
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

### ✏️ RAPPORT D'ISSOUF (écris ici)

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


## Rapport du 2026-12-08 (rangé tel quel ; images dans `rapports_medias/historique/2026-12-08/`)

## 🧪 À TESTER (mis à jour à chaque étape)

**Nouveau : F3 à F10 vont directement dans un bac à sable** : F3 principal · F4 combat · F5 dialogues · F6 météo · F7 boutique · F8 sauvegarde · F9 horaires · F10 scènes animées.

1. **Monstres qui « volaient »** (ta capture) : F3, va à l'arène (en haut à droite). → Les mannequins ont les pieds sur leur ombre. Pareil pour les monstres de F4.
2. **Flaques après la pluie** (Gemini, relu) : F6, touche 3 (pluie) → des flaques bleu-gris apparaissent peu à peu sur la terre, avec des ronds de gouttes. Touche 1 (clair) puis F12 → elles sèchent et disparaissent en 1 à 2 h de jeu.
![alt text](rapports_medias/historique/2026-12-08/flaques_pluie.png) oui, mais que sur le sable, et mais il manque des flasques plus grandes que d'autres, et sur l'herbe, plus realite etc, à ameliorer, mais comme ça c'est déjà bien, tu peux le metre en attante et faire autre chose (ex: mecanique de porter pousser)
→ ⏸️ Mis en attente (à faire plus tard : tailles variées, aussi sur l'herbe). Je passe à pousser / porter.
3. **Herbes qui s'écartent** : F3, en bas à droite (sous le chemin, de l'autre côté du pont) : ce sont bien les « petites herbes au sol » que tu as vues. Marche dedans : elles se penchent loin de toi. → Je sais qu'elles se voient mal : je vais prendre un dessin d'herbe plus haut et plus visible.
Oui, j'ai testé, les herbes bougent, il manque juste que, ils soivent plus serrés, donc plus réalite.
→ ⏸️ Noté : touffes plus serrées, plus tard.
4. **Menu pause** : en jeu, Échap → Reprendre, Sauvegarder, Journal, Réglages, Retour au menu principal.
Oui, ça marche
→ ✅ Merci.
5. **Dialogues à choix** : F5. Pell (3 réponses, ♥ ou 💢), Dame Horace (touche 1 ou 2 puis reparle-lui), Nella (touche 3 deux fois, puis un choix « confidence »), J puis → deux fois : onglet « Liens ».
Oui, selon si il pleut elle repond diferement. Menu liens, devrais étre classé, ou pouvoir choisir classé avec des filtres.
→ ⏸️ Noté : onglet « Liens » trié, avec des filtres (par lieu, par palier…). Plus tard.

## ✨ AJOUTÉ / CHANGÉ (depuis ton dernier test)
- Touches F3 à F10 (bacs à sable directs).
- Monstres et mannequins : pieds posés sur leur ombre.
- Flaques après la pluie (bac à sable météo).
- Herbes qui s'écartent (bac à sable principal).
- Déjà là : eau animée (✅ validée par toi), menu pause, dialogues à choix.

## ❓ QUESTIONS SUR LE TEST
- Les flaques : assez visibles, trop petites ?
C'est quoi des flaques ?
→ Les petites mares d'eau qui restent par terre après la pluie (les taches bleu-gris de ta capture).

---

## ✏️ PROCHAIN RAPPORT (écris ici)
- Quand je suis dans le menu Fenetre du systeme, et j'appuis ECHAP, le jeu se met en pause aussi.
  → 🐛 Bug confirmé : Échap ferme la fenêtre ET ouvre la pause. À corriger (Gemini, relu par moi).
- dans le bac à sable, toujour savoir ou on est (ecrit), aficher ou ramene chaque touche aussi.
  → 🔨 Prévu : le nom du lieu et l'aide des touches toujours affichés dans chaque bac à sable.
- dans certains bac à sable, les meteo ne se declanchent pas, c'est fait exprès? 
  → Non : seuls 3 lieux la gèrent. 🔨 Décidé : météo dans tous les lieux dehors ; le bac météo (F6) sert à voir ses effets sur la carte.

![alt text](rapports_medias/historique/2026-12-08/chat.png) Le chat, ombre et positon pas realiste
  → 🔨 Vu : son ombre est loin sous lui, on dirait qu'il flotte. À corriger.
![alt text](rapports_medias/historique/2026-12-08/sans_ombres.png) et plein d'elements sans ombre.
  → 🔨 Décidé : une ombre douce sous tout ce qui est posé (meubles, coffres, tonneaux, buissons, objets, animaux).
<video controls src="rapports_medias/historique/2026-12-08/enclos.mp4" title="Title"></video> mouvement et position toujours pas naturelle, et animation lors q'uon rentre dans le catre absent.
  → 🔨 Vu dans ta vidéo : le portillon ne s'ouvre pas et se dessine sur les jambes du héros ; les mannequins sont figés contre la clôture. Décidé : portillon qui s'ouvre et se referme, mannequins qui bougent un peu.
---

## 📋 RAPPORT DU 2026-12-07 (soir) : tes remarques et mes réponses (→)
*(Images et vidéos de ce rapport : `rapports_medias/historique/2026-12-07_soir/`, numérotées comme les points ci-dessous.)*

1. **Menu : le carré noir s'agrandit sur « Aller à une étape de l'histoire ».** → ✅ Corrigé : les flèches ► ◄ allongeaient la ligne. Maintenant tous les choix ont la même largeur, prévue pour le plus long avec ses flèches. Nouveau test `test_cadre_ne_change_pas_de_largeur`.
2. **Vidéo 1 (le héros dans une touffe) : « Problème visible ».** → Je pense que c'est le même bug que la vidéo 2 (la touffe dessinée sur le corps du héros), corrigé ci-dessous. Si c'était autre chose, dis-le-moi.
3. **Image du loup.** → Je vois le loup un peu au-dessus de son ombre, avec une 2e grande ombre sous lui. À corriger avec l'écran de combat (point 9).
4. **Les monstres qui te repèrent.** → Merci ! Aujourd'hui, un monstre voit à 5 cases devant lui (un cône d'environ 120°) et entend le héros qui COURT à 2 cases, même de dos. Ton idée : de dos, il repère moins bien, et ça change selon le monstre (le loup flaire, la chauve-souris entend…). → Je te pose la question dans le chat.
5. **Points non répartis après un niveau.** → Tu peux les répartir quand tu veux avec la touche **C** (fenêtre du Système). Je l'ajouterai dans l'aide à l'écran pour qu'on le sache.
6. **Fuir marche ou pas : les conditions.** → Chance de fuir = 60 %, + 5 % par point de vitesse d'avance sur l'ennemi le plus rapide (entre 25 et 95 %). **Contre un boss : jamais.** Je l'afficherai à côté de « Fuir » (ex. « Fuir (70 %) » ou « Impossible : boss »).
7. **Texte « (aucune condition : ce qu'elle dit sinon) » / « (palier : Connaissance) ».** → C'est voulu, mais seulement dans le **bac à sable des dialogues** (F5) : ça montre quelle condition a choisi la réplique. Ça n'existe pas dans le vrai jeu.
8. **L'herbe qui bouge : toujours pas vue + vidéo 2 « plusieurs problèmes » + pas d'ombres.** → En zoomant ta vidéo : elle bougeait, mais trop peu (17°) ; et en sortant d'une touffe vers le BAS, la touffe restait dessinée **sur le ventre du héros**. ✅ Corrigé : elle penche plus (26°) avec un petit « ressort » qui se remarque, elle passe derrière le héros quand il descend, et chaque touffe a son **ombre**. 2 nouveaux tests.
9. **Écran des attaques à refaire (style Pokémon), noms et choix des attaques, Éclair et Lame ardente au début, l'arme qu'on ne voit pas, les enchantements, le menu sans potion, la vie au-delà de 3 cœurs.** → De gros choix : je te fais des propositions dans le chat (MODE DUO), puis je range tes décisions. Rien n'est codé avant ta validation.

## Rapport du 2026-12-07 (ton texte corrigé, et mes réponses)

💬 « La création du héros dans le mode test n'est pas très recherchée : l'interaction se fait sur une porte. Elle devrait au moins être à l'intérieur, sur autre chose. »
→ 🔨 Décidé : un **miroir** dans l'Atelier (un vrai intérieur). Et dans le jeu, un **menu du héros à onglets** pour changer l'équipement, la tenue et voir ses pouvoirs.

💬 « Pas de menu de pause, retour au menu jusqu'à aujourd'hui. »
→ 🔨 En cours (agent sauvegarde) : **Échap** = menu pause (Reprendre, Sauvegarder, Journal, Réglages, Retour au menu principal).

💬 « Les PNJ doivent réagir à la météo : rentrer, se cacher, en parler (pour la v1). » / « La météo marche, même si elle n'affecte ni les PNJ ni l'environnement. »
→ 🔨 Pour l'instant, seuls les villageois qui se **promènent** rentrent (on le voit surtout au bac à sable météo, avec Pia) : à Valcreux il y en a peu, donc ça ne se voit presque pas. Décidé : **certains** rentrent (les rues se vident un peu), les autres **en parlent**, **changent d'allure** (ils courent, mettent un capuchon) et **le monde change** (flaques après la pluie, arbres et herbes qui bougent au vent, oiseaux qui se cachent).

💬 « Je ne peux toujours pas tester le système de choix de réponses, c'est une base du jeu. »
→ 🔨 En cours (agent dialogues) : choix de réponses + liens avec les personnages, au bac à sable puis à Valcreux.

💬 « La musique n'est pas mal, ça marche. »
→ ✅ Merci !

💬 « Il n'y a pas d'animation pour l'eau possible ? » / « Pas d'animation de vent, d'herbes. »
→ 🔨 Décidé : **eau animée** (courant, reflets) et **herbes qui s'écartent** au passage du héros. Le vent dans les arbres vient avec la météo.

💬 « Très bien, les animaux qui s'envolent quand on s'approche ; il devrait y en avoir plus, surtout dans les forêts. Ça a du potentiel. »
→ ⬜ Noté : plus d'oiseaux, papillons, lucioles, surtout en forêt (avec les zones du Bois des Murmures).

💬 « On devrait pouvoir marcher sur des objets, sinon ce sont des obstacles. C'est pas mieux ? »
→ 🔨 Décidé : **petits objets = on passe** (fleurs, pots, outils, petites caisses), **gros = obstacle** (charrettes, tonneaux, tas de bois, puits, étals).

💬 « Dans la boutique : l'image de la pièce (coût), en rouge si on n'a pas assez. Le prix en premier (sous le nom), puis les avantages, puis la description. Savoir le nombre maximum par case (?/?). »
→ 🔨 Décidé. Maximum **selon l'objet** (comme Minecraft) : 99 pour les petits objets, 20 pour les potions, 1 pour les armes et armures ; affiché « 12/99 ».

💬 « La mission du test : après avoir donné le pain, elle nous demande de dire à la vendeuse qu'elle a aimé le pain. C'est inutile d'en faire une étape : on peut le faire, mais ça ne doit pas être marqué dans le jeu, ce sont des détails. Avoir ce genre de quête dans le journal, visible à tout moment, dans un menu, sinon on serait obligé de faire des allers-retours. »
→ 🔨 D'accord : la quête se **termine en donnant le pain** ; parler ensuite à la vendeuse reste possible (petit bonus d'amitié) mais n'est **pas une étape**. Le journal (J) est visible à tout moment, et il sera aussi un onglet du menu du héros.

💬 (bible) « Je voulais des lettres, plus simples à comprendre ; ce système n'appartient pas à Solo Leveling, c'est ce que tu crois ? »
→ Tu as raison : les rangs en lettres viennent des notes d'école, beaucoup de jeux et de mangas les utilisent. Décidé : **E, D, C, B, A, S**, avec un « **+** » possible (ex. B+), et des rangs **au-dessus du S**.

---

## Rapport du 2026-12-06, soir (ton texte, orthographe corrigée, et mes réponses)

### Organisation
💬 « Corrige mon orthographe après avoir lu. »
→ ✅ Fait (tes phrases ci-dessous sont corrigées ; le sens est inchangé).

💬 « Je ne vois aucun texte de ta part sur ce que je dois tester : sans doute que les tokens se sont épuisés avant la fin d'une étape. Si tu peux connaître le pourcentage de tokens restants, prépare ta "veille" à partir d'un certain pourcentage, pour que je sache ce que tu as fait et ce qui n'est pas terminé. »
→ Je ne peux **pas** connaître le pourcentage de tokens restants. Alors je fais mieux : la feuille de route a maintenant une partie **« 📍 REPRISE »** tout en haut, que je mets à jour **à chaque étape** (pas seulement à la fin). Si je m'arrête d'un coup, tu y trouves toujours : ce qui est fait et enregistré, ce qui est en cours (et par quel agent), ce qui reste, et quoi tester.

### Touches et bac à sable (« Scénario F1 »)
💬 « F1 (avancer le temps) passe sur F12, et F1 devient le jeu (aujourd'hui sur F3). F2 ne change pas, mais il devrait n'y avoir qu'un seul bac à sable : on marche et on accède au test suivant, comme quand on change de village (distances courtes, il ne sert qu'au développement). Ou est-ce mieux pour toi d'avoir des bacs à sable séparés pour les agents ? Ou tout séparé, mais relié sur F2 ? Comme tu veux, le mieux pour la performance. »
→ ⬜ Je choisis **la 3e solution** : chaque fonction garde **son propre petit bac à sable** (les agents travaillent en même temps sans se gêner, et chaque carte reste petite et rapide), et **F2 ouvre un « village d'essai »** central. De là, on **marche** vers chaque bac à sable par des sorties (Arène, Horaires, Scènes animées, Créateur, Ombres, Sac et coffres...), comme entre deux villages, avec des panneaux. Touches : **F1 = le jeu**, **F2 = village d'essai**, **F12 = +2 heures**. Je le fais dès que l'agent du sac a fini (il touche aux mêmes fichiers).

### Bugs et défauts
💬 « Quand je parle à un PNJ, l'affichage (le cadre noir au bord doré) a un bug. Peut-être parce qu'un agent travaillait dessus. J'en reparlerai s'il persiste, sinon je filmerai. »
→ 🔨 Un agent **cherche ce bug** maintenant : il photographie la boîte image par image pendant que le texte s'écrit, à toutes les tailles de texte et tous les zooms. Si on ne le trouve pas, une petite vidéo de toi aidera beaucoup.

💬 « Les cœurs sont trop petits, l'or aussi. Garde une cohérence des tailles dans le jeu. »
→ 🔨 En cours : cœurs et pièces plus grands, et une **règle d'échelle commune** pour toute l'interface (avec un test).

💬 « Dans le créateur, le personnage tourne en boucle dans l'aperçu : il doit rester fixe, et on le tourne à la main. »
→ 🔨 En cours.

💬 « Après "Aléatoire", je n'ai pas pu annuler ni revenir en arrière. »
→ 🔨 En cours : un bouton **Annuler** (plusieurs pas en arrière) et Ctrl+Z.

### Ce que tu as aimé
💬 « L'animation du ciel marche sans bugs, même si elle est simple. Continue comme ça. »
→ Merci, c'est noté.

💬 « Les zooms de caméra et les émotes au-dessus des PNJ : j'aime. On peut les améliorer et les mettre plus souvent : montrer qu'un PNJ a peur de quelque chose, ou repérer facilement le PNJ à qui parler pour une mission. Cette fonction a du potentiel : développe-la, inspire-toi d'un jeu qui le fait bien. »
→ ⬜ Oui ! Je m'inspire de **Stardew Valley** et de **Pokémon** (bulles d'émotion), et des **marqueurs de quête** des RPG (comme le « ! » doré au-dessus d'un PNJ qui a une mission) :
- un « ! » doré au-dessus d'un PNJ qui a une mission pour toi, un « ? » quand tu dois lui rendre compte ;
- des émotions naturelles pendant la journée : 💧 (peur, inquiétude), ♪ (il chante en travaillant), 💢 (colère), … (gêne), 💤 (sommeil), ♥ (affection) ;
- des réactions à tes actions (un PNJ surpris si tu cours près de lui, content si tu lui rends service).
Je le prépare au bac à sable.

💬 « Le menu de création est bien, assez personnalisable. Prévois plus de choix plus tard si possible ; pour une v1, il a l'air bien. »
→ ✅ Noté : plus de choix après la v1.

### Tes remarques dans le rapport précédent (réponses)
- 💬 Les petits services : « pas trop souvent, sinon ça dérange ; mais s'il y a un vrai intérêt derrière (récompense, relation qui se développe, missions débloquées...) ». → ✅ Noté : peu de services, et chacun a un intérêt (récompense, amitié, mission).
- 💬 « Le nombre de PNJ dehors doit changer selon l'heure, surtout dans les grandes villes, qui auront des choses à faire et à voir tous les quelques pas. » → ✅ Noté pour les villes (Hautegarde) : foule le jour, rues calmes la nuit, vie nocturne près des tavernes.
- 💬 « Les zones d'exploration doivent être placées sur ces chemins. » → ✅ Noté dans `docs/plans/DISTANCES.md` : les zones de route sont aussi des zones d'exploration (secrets, ruines, petites Brèches).
- 💬 Animaux : « OK. Variés selon le village, la ville, la région, la maison. Télécharge le maximum d'objets possible, même si on ne les utilise pas tous maintenant : il faut un vrai monde vivant. » → ✅ Animaux faits (poules, coq, moutons, chat, moineaux). ⬜ Je lance un agent qui télécharge un grand stock d'objets et de décors LPC libres, rangés par type (village, ville, ferme, forêt, intérieur...).
- 💬 Ombres : « Sans ça, le jeu ressemble à un simple dessin : élément essentiel que tu n'as pas pris en compte dès le début, dommage. » → Tu as raison, c'était un oubli. ✅ Elles sont maintenant dans tout Valcreux.
- 💬 Moderne : « La seule condition était que les packs gratuits suffisent ; tu m'as fait comprendre que non, donc on laisse. Je me trompe ? » → Tu ne te trompes pas. ✅ Décidé (dialogue du 2026-12-06) : **on reste médiéval-fantasy**, pas d'essai.

---

## Rapport du 2026-12-06 (après la nuit de travail en autonomie)

### Ressenti général 
💬 Le monde tient compte des erreurs passées et de tes demandes. Les routes sont plus naturelles, le pont aussi, les maisons et l'animation du moulin sont réussies. À ce rythme, on progressera plus vite, surtout si on teste d'abord les fonctions les plus complexes.
→ Merci ! C'est le but : on règle les fonctions difficiles une fois au bac à sable, et les nouvelles cartes deviennent rapides et sans problème.

### Questions et réponses

**1. Parler aux PNJ : on ne peut que lire. Quand arrive la vraie interaction ?**
→ ⬜ **Version 0.2.** Ce n'est pas un oubli : la boîte de dialogue sait déjà afficher des choix (le « Dormir ? Oui / Non »).
- Chaque PNJ important aura 2 choix de réponse.
- Il y aura de petits services (« Tu peux porter ça à Odile ? »). #* Pas trop souvent, sinon ça peux deranger, mais si il y a un vrai truc derrire, recopence caque, ou ça pexu developpeur la relation avec le personage, puis debloquer des missions, etc...
- Les répliques changeront selon l'heure et ce que tu as fait. #*Frequantations des pnj, quantité, dois étre diferé selon l'heure, surtout dans les grandes villes, qui auron des choses à faire et voir à chaque quelque pas.

- Les dialogues profonds (jusqu'à 6 choix) viendront plus tard, comme décidé.

**2. Les villages sont trop proches, les sorties trop proches. C'est fait exprès ?**
→ Non, c'est une vraie erreur de ma part. Chaque zone fait 40 × 30 cases, et en courant on la traverse en quelques secondes.
- ⬜ Je vais écrire `docs/plans/DISTANCES.md` : l'échelle du monde, avec le temps de marche entre chaque lieu.
  - Valcreux → Crypte : la lisière + 2 zones de forêt.
  - Valcreux → Hautegarde : la Vieille Route en 4 ou 5 zones, avec un relais, environ 4 à 5 minutes à pied.
  - Chaque ville plus loin. #* Justement, les zones de exploirations doivent étre places sur ces chemins, etc.
- ⬜ Les sorties seront éloignées de l'entrée des villages, et les zones de route auront des choses à voir pour ne pas être ennuyeuses (ruines, campements, petits secrets, rencontres).
- C'est mis à jour dans les petites versions de la feuille de route.

**3. Les monnaies : pièces au début, gemmes au chapitre 1 ou 2, points de compétence… il faut ajouter un truc, tu me suggères ?**
→ Je te propose **les Éclats** (ils existent déjà dans l'histoire).
- Ce sont des fragments de lumière qu'on récupère dans les Brèches et sur les monstres.
- Ils servent à **améliorer les objets**, un peu comme les enchantements de Minecraft.
- **Le lien avec l'histoire** : on peut aussi les **absorber**, ce qui donne de la puissance tout de suite. Mais ça remplit la jauge cachée de **Faim** (voir la bible : les yeux qui changent, les PNJ qui ont peur).
- Le joueur doit donc choisir : améliorer son équipement, ou devenir plus fort en risquant sa part d'humanité.
- Donc 4 ressources : pièces (achats), gemmes (objets rares, chapitre 1 ou 2), points de compétence (le Système), Éclats (amélioration / absorption).

**4. Les PNJ arrêtés qui se tournent vers nous ne reprennent pas leur position.**
→ 🔨 En cours de correction : ils reprendront leur direction de départ.

**5. Diminuer la vitesse des PNJ.**
→ 🔨 En cours : ils marcheront plus lentement que le héros.

**6. Les PNJ qui rentrent dans une maison se téléportent.**
→ 🔨 En cours : ils marchent jusqu'à la porte, la porte s'ouvre, puis ils entrent en fondu. Ils sortent de la même façon.

**7. Les PNJ se déplacent trop, ils devraient s'arrêter par moments (comme Pokémon).**
→ 🔨 En cours : des pauses de quelques secondes, et ils regardent autour d'eux.

**8. Les poules ne bougent pas : pas d'animation (marcher, picorer, battre des ailes) ?**
→ ⬜ Oui. Les **animaux** (poules, chats, oiseaux, plus tard d'autres) auront de petites animations et se promèneront dans leur enclos. Je cherche les dessins LPC d'animaux. #*Ok

**9. On ne peut rien ramasser.**
→ ⬜ **Version 0.2**, c'est essentiel.
- Il y aura le sac, et on pourra ramasser des objets.
- On pourra ouvrir les **coffres et les bibliothèques** : un inventaire s'ouvre, et on y prend des livres ou des objets. C'est inspiré de Minecraft, comme tu l'as demandé.

**10. Les lampes dehors : emplacements pas cohérents, pas organisés.**
→ ⬜ Je vais les réorganiser avec une règle simple :
- le long de la route principale, à intervalle régulier ;
- devant l'auberge, la forge, la chapelle et sur la place ;
- aucune au milieu de nulle part ;
- des torches seulement aux bâtiments de travail.
- Variés, et selon la le village, ville, region, maison etc, télécharge le max d'objets possible, je te l'ai dit, méme si on ne vas pas tous utiliser maintenant, il faut un vrai monde vif.

**11. Les panneaux de direction ne servent à rien.**
→ ⬜ Ils montreront la vraie direction, par exemple « ↑ La Lisière · → Champs et moulin · ← Chez Aldren ». Le texte sera calculé d'après les vraies sorties de la carte, donc il ne pourra pas être faux.

**12. Les maisons, arbres et objets n'ont pas d'ombre, qui pourrait changer avec l'heure ?**
→ ⬜ Oui, c'est faisable, et ce sera très joli : #* sans ça le jeu on dirais juste un dessin, element essentiel que tu n'as pas tenu en compte dés le debut, dommage.
- une ombre douce sous chaque maison, arbre et objet haut ;
- elle est longue et penchée le matin et le soir, courte à midi ;
- elle est très légère la nuit (avec la lune).
- J'essaie d'abord au bac à sable.

**13. Les vraies animations (vidéos de jeux du genre) : c'est possible ?**
→ Oui, c'est ce qu'on a commencé avec les scènes animées (F5). On pourra aller beaucoup plus loin : animations de portes, d'objets, de personnages, d'effets.

**14. Sauter des obstacles ? (ou le personnage le faisait tout seul ?)**
→ Dans Pokémon, ce sont les **rebords** : on saute automatiquement en marchant vers eux, et seulement dans un sens. ⬜ On en mettra sur les routes et en forêt (version 0.3, le Bois des Murmures). C'est aussi pratique pour faire des raccourcis à sens unique.

**15. Changer la taille du texte, surtout des dialogues (pour maintenant).**
→ 🔨 En cours : un réglage petit / normal / grand / très grand. Le « normal » sera plus grand qu'aujourd'hui.

**16. Médiéval ou moderne (comme Pokémon HeartGold) ? Si le moderne a autant de ressources, on bascule après la v1.**
→ **Mon avis : on reste médiéval-fantasy.** Je te remets en question là-dessus, comme tu me l'as demandé :
- **Les ressources** :
  - Nos dessins (LPC) sont le plus grand ensemble gratuit et cohérent pour ce style, et il est surtout **médiéval** : personnages, armures, armes, maisons, donjons.
  - En moderne, les beaux packs gratuits sont rares et dans un autre style. Les dessins de Pokémon appartiennent à Nintendo : on ne peut pas les utiliser.
- **L'histoire** : les Brèches, les Primordiaux, les guildes, les épées et les armures… Tout est pensé pour la fantasy. En moderne, il faudrait réécrire la bible.
- **Le travail** : tout refaire (cartes, personnages, objets) prendrait des semaines, pour revenir au même point.
- **Le compromis** : on peut avoir le **confort** des jeux modernes en version fantasy :
  - le **temple de soin** à la place de l'hôpital, avec une prêtresse qui soigne ;
  - une **glacière** ou un **garde-manger** à la place du frigo ;
  - des boutiques bien rangées, une auberge-relais.
→ Si tu veux quand même essayer le moderne, je peux faire un petit essai dans un bac à sable à part, pour que tu compares en vrai. Dis-le-moi. La seul condition étais de si les ressources des packs gratuits sont suffissantes pour réaliser ce jeu, tu m'as fait comprendre que non, donc on laisse, je me trompe?

**17. Combat : voir le nom, la barre de vie et le niveau des ennemis et alliés, comme Pokémon.**
→ ⬜ Oui (version 0.3). L'écran de combat aura, pour chaque combattant, son nom, son niveau, une barre de vie qui descend en douceur, et ses effets (poison, etc.).

**18. Les créatures auront des éléments d'attaque, comme Pokémon (forces et faiblesses).**
→ ⬜ Oui. Je propose **7 éléments, un par Primordial** (ça colle à l'histoire), avec un tableau de forces et faiblesses. Je l'écris dans la bible, et tu pourras le modifier.

**19. Des animaux de compagnie qui suivent le héros et participent au combat (familiers).**
→ ⬜ Bonne idée, et ça colle aux **Vargs** de l'histoire. Ce n'est pas dans la v1 : on le fera après les compagnons humains.

**20. Les panneaux quand les cartes seront grandes. Il n'y a pas de carte dans Pokémon ? C'est plus immersif ?**
→ En fait, Pokémon a une carte : la « Carte de la ville », puis le PokéGear dans HeartGold. Mais elle ne montre que les villes et les routes, pas où on est exactement dans la forêt.
- Je propose la même chose : des **panneaux partout** (qui montrent les vraies directions), et une **carte du monde en parchemin** reçue à la Guilde (c'est déjà prévu à l'inscription).
- Elle montre les villes et les routes découvertes, et elle se remplit quand on explore.
#* Ok

### Tes décisions (rangées dans la feuille de route)
- ✅ **3 cœurs** au début, qui augmentent ensuite, + des **armures** (comme Minecraft). Il y aura plusieurs classes d'armures, avec des bonus (attaque, vitesse…).
- ✅ **La liste de toutes les missions** du jeu, avec leurs détails et leur nombre : dans le **journal de quêtes** (« 12 / 40 découvertes »).
- ✅ **Plusieurs sauvegardes** (parties) dans le menu principal.
- ✅ **Coffres et bibliothèques** avec un inventaire où l'on prend des objets (comme Minecraft) : **pour la v1, maintenant**.
- ✅ **Améliorer les objets**, inspiré de Minecraft : avec les Éclats (voir la question 3).
- ✅ **La version 1 doit être un vrai jeu fini**, comme si on pouvait le publier : le prologue et le chapitre 1 complets, avec toutes les fonctions principales, bien faits et détaillés. Les petites versions sont mises à jour en conséquence.
- ✅ **Le bac à sable** deviendra un **village d'entraînement** rempli de fonctions à tester :
  - une arène de combat ;
  - des coffres ;
  - des villageois avec horaires ;
  - les ombres, le Système en version simple, etc.
  Ce n'est pas le jeu, il sert à voir et à repérer les bugs.
- ✅ **Le Système** : j'ai la liberté. Une version simple ira bientôt au bac à sable, pour ton rapport.
- ✅ **Le combat** : on repart de ce qui marchait dans l'ancienne version, et on l'améliore au bac à sable.
