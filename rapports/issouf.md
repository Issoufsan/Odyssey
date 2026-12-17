# Rapport d'Issouf — Odyssey

> Écris ici tes ressentis et bugs (images dans `rapports_medias/issouf/`). Claude répond dessous (→).

- 🐞 Bug **crash du jeu** (🔴, v0.1.28 (mise à jour 124)) *(ton rapport du site, 17/12 21:44)* <!-- site:mon-rapport-1797540250291 -->
  - *Ce que j'ai vu* : Le jeu ne reagit plus lorsque je met plus de xp de ceux que le hero peux avoir avec le terminal.
  → #62, 17/12 : cause trouvée. Après un niveau gagné, la fenêtre du Système s'ouvrait sous le terminal et prenait toutes ses touches. Maintenant elle s'ouvre seulement quand tu fermes le terminal, et celui-ci reste utilisable. À vérifier : `²`, `xp 9999999` (niveau 99, le nouveau maximum), puis `xp 5`, puis Échap deux fois.

- 💬 Ressenti **SAC** (🟢, v0.1.20 (mise à jour 116)) *(ton rapport du site, 16/12 20:51)* <!-- site:mon-rapport-1797450671165 -->
  - *Texte* : Pourquoi on ne peut pas équiper une arme avec Espace ?
    L'image du pantalon ne ressemble pas du tout à un pantalon.
  - ![capture_1797450655977.png](/_blob/219245ddd38d799698265285e81a4707)
  → #57 (arme) : tu étais sur la fiche de Lysa, qui garde son arc ; le jeu ne l'expliquait pas assez. La fiche le dira clairement. #58 (pantalon) : tu as raison, c'est l'image d'une chemise. Une vraie image de pantalon arrive.

- 💬 Ressenti **sac** (🟢, v0.1.20 (mise à jour 116)) *(ton rapport du site, 16/12 20:49)* <!-- site:mon-rapport-1797450563538 -->
  - *Texte* : On devrait voir le chiffre de défense en vert, avec le total que l'armure ajoute aussi : plus facile et rapide à comparer. Pour les autres stats aussi.
  - ![capture_1797450508334.png](/_blob/f37009fd4084be496f6cd42066957cc6)
  → #56 : oui. La plaque montrera « 6 → 10 » en vert (en rouge si ça baisse), pour la Force, la Défense et l'Esprit.

- 💬 Ressenti **menu** (🔴, v0.1.18 (mise à jour 114)) *(ton rapport du site, 16/12 20:04)* <!-- site:mon-rapport-1797447880945 -->
  - *Texte* : Ne ressemble pas du tout aux maquettes, sur tout le jeu. Je ne peux pas agrandir, jeter d'objets. 
    Tu as changé l'ordre d'affichage des coffres et du sac. 
    La fenêtre du Système n'est pas faite comme demandé.
  - ![capture_1797447400369.png](/_blob/eebbab577c7470beef9236411d552e58)
  - ![capture_1797447715455.png](/_blob/9cf16813f31bbc9dc686687b4efef81a)
  → #52 (onglet Héros différent de la maquette B), #53 (jeter ou agrandir), #54 (ordre coffre et sac), #55 (fenêtre du Système). Tu as raison pour #52 : la disposition est la bonne, mais pas les tailles, les cases ni les couleurs. #55 n'était pas encore commencée. **Fait le 16/12 au soir** : #52 (comme la maquette B), #53 (X jette, deux appuis, l'objet est détruit), #54 (coffre en haut, sac dessous). À vérifier par toi. #55 est l'étape 1.

- 💬 Ressenti **GOBELIN** (🟢, v0.1.16 (mise à jour 112)) *(ton rapport du site, 16/12 18:07)* <!-- site:mon-rapport-1797440843349 -->
  - *Ce que j'ai vu* : Pourquoi le gobelin fait-il des mouvements à l'arrêt ? On dirait qu'il marche dans le vide.
  → #51. Cause trouvée : à l'arrêt, le jeu montre une image de sa marche (jambes écartées) une fois sur quatre. Il restera immobile. Correction prévue avec l'étape 1.
  → 16/12 (soir) : fait. À vérifier au bac à sable combat (F4).

- 💡 Idée **Combat** (🟢, v0.1.14 (mise à jour 110)) *(ton rapport du site, 16/12 12:25)* <!-- site:mon-rapport-1797420319737 -->
  - *Texte* : Le menu des soins doit afficher l'image des soins, pas seulement le nom : c'est plus intuitif, et on n'est pas obligé de lire le nom.
  → #48 : d'accord. Chaque soin aura son image à côté de son nom. Fait avec le nouveau menu des objets (#42).
  → 16/12 (soir) : fait. À vérifier au bac à sable combat (F4).

- 💡 Idée **Combat** (🟢, v0.1.14 (mise à jour 110)) *(ton rapport du site, 16/12 12:23)* <!-- site:mon-rapport-1797420230423 -->
  - *Texte* : La position des cases de vie ne correspond pas à la position des héros : Lysa est tout en haut, mais sa case est en dessous de celle du héros.
  - ![capture_1797420172602.png](/_blob/ae76a8bebcb7ba3303303716433747e0)
  → #47 : vu sur ta photo. Les cases de vie suivront la place des personnages : celui qui est en haut à l'écran aura sa case en haut.
  → 16/12 : fait. À vérifier.
  → 16/12 : tu l'as fermé : c'est réglé, merci.

- 💡 Idée **Message** (v0.1.14 (mise à jour 110)) *(ton rapport du site, 16/12 12:21)* <!-- site:mon-rapport-1797420105903 -->
  - *Texte* : Ne pas afficher ce texte, montrer le sac vide quand même. Appliquer cette règle à toutes les autres fonctionnalités.
  - ![capture_1797420072042.png](/_blob/6323bed988f212826e32bc92724d6615)
  → #46 : d'accord. Quand tu veux offrir un objet à Lysa sans rien avoir, le sac s'ouvrira vide. La règle vaut partout : on ouvre la fenêtre vide, pas un message à la place.
  → 16/12 : fait, pour Lysa et pour Sept (bac à sable de la faim). À vérifier.
  → 16/12 : tu l'as fermé : c'est réglé, merci.

- 💬 Ressenti **Combat** (v0.1.14 (mise à jour 110)) *(ton rapport du site, 16/12 12:19)* <!-- site:mon-rapport-1797419970198 -->
  - *Texte* : Quand on a sélectionné le type d'attaque et qu'on est dans la deuxième case, Q ne devrait pas revenir en arrière, mais seulement A.
  → #45 : d'accord. Dans la liste des attaques, Q ne fera plus rien ; seul A reviendra en arrière.
  → 16/12 : fait. À vérifier.
  → 16/12 : tu l'as fermé : c'est réglé, merci.

- 💬 Ressenti **Combat** (v0.1.14 (mise à jour 110)) *(ton rapport du site, 16/12 12:18)* <!-- site:mon-rapport-1797419895447 -->
  - *Texte* : En combat, quand on tape Tab pour voir les objets, revenir en arrière avec Tab aussi.
  → #44 : d'accord. Tab ouvrira les objets et Tab les refermera (A marche aussi). Fait avec le nouveau menu des objets (#42).
  → 16/12 (soir) : fait. À vérifier au bac à sable combat (F4).

- 🐞 Bug **Ennemis** (🟠, v0.1.14 (mise à jour 110)) *(ton rapport du site, 16/12 12:14)* <!-- site:mon-rapport-1797419667698 -->
  - *Ce que j'ai vu* : Le gobelin flotte toujours, et partout.
  - ![capture_1797419665219.png](/_blob/cf210e848efffcc9df1a817aa7f241ce)
  → #43 : vu sur ta photo : ses pieds sont au-dessus de son ombre, alors que le loup et le slime touchent la leur. Je corrige dans le dessin commun des monstres, donc partout à la fois.
  → 16/12 : corrigé. Dans son dessin, ses pieds n'étaient pas à la même hauteur d'une image à l'autre, et il glissait sur le côté. À vérifier.

- 💬 Ressenti **pousser** (v0.1.11 (mise à jour 105)) *(ton rapport du site, 16/12 10:19)* <!-- site:mon-rapport-1797412779079 -->
  - *Texte* : Main toujours visible ?
  - [🎬 20261216-0919-09.5513269.mp4](/_blob/4796d5b17f3109ecfe6de70a0e54deb3)
  → #39 rouvert : vu sur ta vidéo, image par image. Les bras tendus sont bons, mais à certains pas un bout de peau apparaît sur la hanche et ressemble à un bras qui pend. Sans doute un trou dans les habits, à la place du bras enlevé. À corriger.
  → 16/12 : corrigé. Les habits avaient bien un trou à la place du bras ; il est rebouché, en poussant et en portant. Le bout de manche qui dépassait dans le dos est enlevé aussi. À vérifier.
  → 16/12 : tu l'as fermé : c'est réglé, merci.

- 💡 Idée **combat** (🟢, v0.1.11 (mise à jour 105)) *(ton rapport du site, 16/12 10:18)* <!-- site:mon-rapport-1797412703070 -->
  - *Texte* : Quand on appuie sur Tab pour voir les objets, le choix d'objets doit s'afficher dans la case tout à gauche, au milieu les bénéfices, et à droite les détails. Même quand on n'a pas de potion. Montre-moi une image avant de réaliser.
  → #42 : noté. Je prépare d'abord une image de l'écran : objets à gauche, ce qu'ils apportent au milieu, détails à droite, et le cas « aucune potion ». Rien n'est codé avant ton choix.
  → 16/12 (soir) : fait. À vérifier au bac à sable combat (F4).
  → 16/12 : les images t'attendent sur le site des choix, page « Combat : les objets (Tab) ». Une question avec : peut-on manger pendant un combat (A : non, B : oui) ?
  → 16/12 : réponse lue. La case du milieu sera plus petite et la barre de PM gardera sa place : une nouvelle maquette arrive.

- 💬 Ressenti **Combat : la liste des attaques** (🟢, v0.1.11 (mise à jour 105)) *(ton rapport du site, 16/12 10:15)* <!-- site:mon-rapport-1797412552398 -->
  - *Texte* : Le choix des attaques doit être parcouru avec Z et S (monter / descendre), et pas avec des touches assignées : ce n'est pas intuitif pour une liste.
  → #41 : d'accord. Dans la liste, Z monte, S descend et E valide ; les lettres devant les attaques disparaissent. Le losange de gauche garde ses touches.
  → 16/12 : fait. À vérifier.
  → 16/12 : tu l'as fermé : c'est réglé, merci.

- 🐞 Bug **pousser** (🟠, v0.1.9 (mise à jour 103)) *(ton rapport du site, 15/12 20:45)* <!-- site:mon-rapport-1797363947213 -->
  - *Ce que j'ai vu* : 4 mains
  - ![capture_1797363945023.png](/_blob/803ccf8423f60d5ea6624458788558a5)
  → #39 : vu sur ta photo. Le jeu ajoute les bras tendus, mais n'efface pas les bras normaux. C'était déjà corrigé quand il porte un objet, pas quand il pousse. À corriger pour tous les corps et toutes les tenues.
  → 15/12 (soir) : corrigé, le héros n'a plus que deux mains, dans les 4 sens. À vérifier.

- 💡 Idée **Ponts** (v0.1.5 (mise à jour 90)) *(ton rapport du site, 14/12 21:10)* <!-- site:mon-rapport-1797279054925 -->
  - *Texte* : Comparer les ponts du jeu avec ceux des autres jeux de ce style, changer le style s'il le faut.
  → #36 : je compare avec les ponts d'autres jeux du genre, puis je te montre des maquettes avant de toucher au jeu.
  → 14/12 : 4 ponts t'attendent sur le site des choix, page « Les ponts ».

- 🐞 Bug **Menu du sac** (🟠, v0.1.5 (mise à jour 90)) *(ton rapport du site, 14/12 21:09)* <!-- site:mon-rapport-1797278988172 -->
  - *Ce que j'ai vu* : Faire les maquettes, puis régler en même temps les problèmes du menu (le menu se déplace, comme une case sur une page web, en flex, qui bouge).
  - ![capture_1797278920430.png](/_blob/109c88919286210ce269fdb7cf59ac83)
  → #34 : à corriger avec le nouveau menu. Sur ton image, la ligne « Force +2 · Défense +1 · Armure +1 » passe sur 2 lignes : c'est sans doute elle qui pousse le reste. Chaque partie aura une place fixe. D'abord la maquette des points de force, demandée sur le site des choix.

- 💬 Ressenti **Détails des objets dans un coffre** (🟠, v0.1.5 (mise à jour 90)) *(ton rapport du site, 14/12 20:41)* <!-- site:mon-rapport-1797277264639 -->
  - *Texte* : Les détails des objets sont à revoir en maquettes : ils prennent trop de place et cachent les autres objets quand on ouvre un nouveau coffre. Dans tous les cas, j'ai choisi une maquette dans le site des choix.
  - ![capture_1797277176269.png](/_blob/f0761c3a24b26a5898420955ae96096d)
  → #33 : vu sur ton image, la bulle cache 2 lignes du coffre et le titre du sac. Ton choix A du sac règle ça : la fiche de l'objet sera toujours à droite, dans le coffre aussi.

- 💡 Idée **Ennemis** (🔴, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 22:14)* <!-- site:mon-rapport-1797110056323 -->
  - *Texte* : Je n'ai plus la référence de ce ticket, mais il parle des ennemis : il faudra revoir leur mécanique, avec des maquettes ; on passe au code après avoir vu un aperçu. On va l'appliquer à tout. Le site des choix doit être mieux organisé, car plein de décisions sur le jeu doivent y être proposées. Commencer par le site, vu que c'est la base, puis implémenter les maquettes.
  → #31 : fait pour le site des choix, rangé par thème, avec « À choisir maintenant » en haut. Les ennemis ont leur page avec 3 idées. Règle notée : des maquettes avant de coder tout ce qui se voit.

- 🐞 Bug **Équipements** (🟠, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 22:02)* <!-- site:mon-rapport-1797109358589 -->
  - *Ce que j'ai vu* : J'ai parlé de plusieurs choses sur le menu équipement : les équipements qui ne s'affichent pas dans le jeu, l'aperçu mal optimisé, le menu qui se déplace pendant les manipulations (les cases deviennent petites ou grandes). Régler ces bugs, puis faire des maquettes (inspirées aussi d'autres jeux) pour tout le menu et les autres.
  - ![capture](/_blob/c51baed12db6f4be771c5f735f134ce5)
  → #29, corrigé : l'équipement porté remplace les habits, dans le menu et dans le jeu (avant, il était caché sous la tunique). Le menu ne bouge plus (#21). Pour le nouveau style, 3 pages t'attendent sur le site des choix : « Sac et équipement », « Style des menus » et « Journal vide ».
  → 14/12 : pas réglé ; à reprendre avec le nouveau menu (#34), après les maquettes.

- 🐞 Bug **Ennemis** (🟢, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 17:46)* <!-- site:mon-rapport-1797093999327 -->
  - *Ce que j'ai vu* : Je ne sais plus.
  → Réuni avec ton autre rapport sur les ennemis (#31) : les maquettes sont sur le site des choix.

- 💬 Ressenti **Dormir** (🟢, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 17:41)* <!-- site:mon-rapport-1797093699556 -->
  - *Texte* : L'animation pour dormir et se réveiller doit être plus intéressante.
  → #23 : 3 maquettes t'attendent. Choisis A, B ou C sur le site des choix, page « Dormir ».

- 💡 Idée **Sac** (v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 17:17)* <!-- site:mon-rapport-1797092236093 -->
  - *Texte* : Je ne sais plus ; de toute façon, le sac est à revoir.
  - ![capture](/_blob/17f308cf0e9bbf54f784ccb658ede5d7)
  → #32 : 3 maquettes du sac t'attendent. Choisis A, B ou C sur le site des choix, page « Sac et équipement ».

- 🐞 Bug **ENDURANCE** (⚔️ Combat, 🟠, À chaque fois, v0.1.4 (mise à jour 82)) *(ton rapport du site, 11/12 00:05)* <!-- site:mon-rapport-1796943955634 -->
  - *Ce que j'ai fait* : Aller au bac à sable combat, battre les deux gobelins, finir le combat (gagné ; à tester aussi en cas de défaite).
  - *Ce que j'ai vu* : Après le combat, la barre d'endurance disparaît et la fatigue ne marche plus : même en la mettant sous la barre de vie dans les Réglages, la barre verte ne bouge pas quand on court. Ça dure dans tout le jeu jusqu'au redémarrage.
  → #18 au tableau. Je le reproduis avec un test (combat gagné, puis perdu) et je le corrige.

- 🐞 Bug **Objets** (📦 Pousser / porter, 🟢, v0.1.4 (mise à jour 82)) *(ton rapport du site, 10/12 22:37)* <!-- site:mon-rapport-1796938621430 -->
  - *Ce que j'ai vu* : Les objets ont l'air de flotter (une pierre aussi).
  - ![capture_1796938472982.png](/_blob/8be981db04bc739b92d341e68ca246f3)
  → #14. Je regarde ta capture avec la grille des cases avant de corriger (ombre ou position trop haute).
  → 14/12 : pas réglé, la grande pierre de « Pousser / porter » est à revoir.
  → 14/12 (nuit) : corrigé. Son ombre se plaçait sous le petit caillou devant elle ; elle est maintenant sous la pierre, et plus large. À vérifier.

- 💬 Ressenti **MENU TAB** (v0.1.4 (mise à jour 82)) *(ton rapport du site, 10/12 22:03)* <!-- site:mon-rapport-1796936580837 -->
  - *Texte* : Le menu n'est pas adapté à tout l'espace libre : l'agrandir permettra aussi d'afficher plus de choses.
  - ![capture_1796936344153.png](/_blob/84c1f59b6ddd537efe48213eb7efb5d9)
  → #10. Le menu sera agrandi pour remplir l'écran ; je proposerai des maquettes.

- Le défilement ne correspond pas à ce qu'on voit : la suite du défilement n'est pas logique. *(ta note du 09/12)* <video controls src="../rapports_medias/issouf/defilement_2026-12-09.mp4"></video>
  → ⬜ Reçu (vidéo rangée dans `rapports_medias/issouf/`). Je la regarde à la reprise du développement ; noté dans le journal de `TABLEAU_EQUIPE.md`.
- Ne pas archiver les points seulement pris en compte ou en attente de validation : seulement ceux qui sont validés et fermés. *(ta note du 10/12)*
  → ✅ Règle changée (CLAUDE.md) : un point ne part aux archives que quand son ticket est fermé (✅, ou ❌ / 🚫 / 🔁) ; tout ce qui est 🆕 ✋ ⬜ 🔨 🔍 ou ⏸️ reste dans le rapport.
- Lysa nous suit, mais ce n'est pas naturel ni réaliste : à revoir. *(ta note du 08/12)*
  → ⬜ Noté dans les prochaines étapes (`docs/OBJECTIF_V1.md`) : je regarderai comment font les jeux du genre (distance, petits arrêts, elle regarde autour) avant de changer.
  → (09/12) Validé sur le site. Ta vidéo sera utile : fais-la quand tu peux (Lysa qui suit, quelques secondes), dans `rapports_medias/issouf/`.
- Pousser : ça marche, avec un bug d'ombre de l'objet poussé. *(ta note)*
  → ✅ Déjà corrigé le 08/12 : l'ombre de la caisse la suit à chaque image (test ajouté). Si tu le revois dans la version d'aujourd'hui, dis-le-moi.
  → (09/12) Oui, c'était déjà fait : ta question sur le site (« je crois que tu avais fait ça ? ») a donc la réponse oui.
