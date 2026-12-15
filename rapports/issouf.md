# Rapport d'Issouf — Odyssey

> Écris ici tes ressentis et bugs (images dans `rapports_medias/issouf/`). Claude répond dessous (→).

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

- 🐞 Bug **Marche, touches ZQSD** (🟠, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 22:09)* <!-- site:mon-rapport-1797109758748 -->
  - *Ce que j'ai vu* : Quand j'avance avec D puis que j'appuie en même temps sur Q, le héros change de direction : c'est plus fluide. Mais ça ne marche pas dans l'autre sens (Q puis D). Pareil pour S puis Z, qui marche, mais pas l'inverse. Améliorer aussi la réactivité des touches, si possible.
  → #30, corrigé : la dernière touche appuyée gagne toujours, dans les 4 directions. Pour la réactivité, dis-moi ton avis en jouant.

- 🐞 Bug **Équipements** (🟠, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 22:02)* <!-- site:mon-rapport-1797109358589 -->
  - *Ce que j'ai vu* : J'ai parlé de plusieurs choses sur le menu équipement : les équipements qui ne s'affichent pas dans le jeu, l'aperçu mal optimisé, le menu qui se déplace pendant les manipulations (les cases deviennent petites ou grandes). Régler ces bugs, puis faire des maquettes (inspirées aussi d'autres jeux) pour tout le menu et les autres.
  - ![capture](/_blob/c51baed12db6f4be771c5f735f134ce5)
  → #29, corrigé : l'équipement porté remplace les habits, dans le menu et dans le jeu (avant, il était caché sous la tunique). Le menu ne bouge plus (#21). Pour le nouveau style, 3 pages t'attendent sur le site des choix : « Sac et équipement », « Style des menus » et « Journal vide ».
  → 14/12 : pas réglé ; à reprendre avec le nouveau menu (#34), après les maquettes.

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

- 🐞 Bug **Ennemis** (🟢, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 17:46)* <!-- site:mon-rapport-1797093999327 -->
  - *Ce que j'ai vu* : Je ne sais plus.
  → Réuni avec ton autre rapport sur les ennemis (#31) : les maquettes sont sur le site des choix.

- 💬 Ressenti **Bac à sable** (🟠, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 17:44)* <!-- site:mon-rapport-1797093864201 -->
  - *Texte* : Je ne sais plus.
  → Pas de souci. Sans image ni détail, je ne peux rien corriger : je ferme ce rapport sans numéro. Si tu revois le problème, refais un rapport.

- 💬 Ressenti **Bibliothèques** (🟢, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 17:42)* <!-- site:mon-rapport-1797093758549 -->
  - *Texte* : Certaines bibliothèques ne sont pas accessibles.
  → #24, corrigé chez Maître Aldren : ses deux bibliothèques se fouillent. Celles de la chapelle et de l'échoppe se regardent seulement, c'est voulu ; dis-moi si tu veux y trouver quelque chose.

- 💬 Ressenti **Dormir** (🟢, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 17:41)* <!-- site:mon-rapport-1797093699556 -->
  - *Texte* : L'animation pour dormir et se réveiller doit être plus intéressante.
  → #23 : 3 maquettes t'attendent. Choisis A, B ou C sur le site des choix, page « Dormir ».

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

- 💡 Idée **Sac** (v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 17:17)* <!-- site:mon-rapport-1797092236093 -->
  - *Texte* : Je ne sais plus ; de toute façon, le sac est à revoir.
  - ![capture](/_blob/17f308cf0e9bbf54f784ccb658ede5d7)
  → #32 : 3 maquettes du sac t'attendent. Choisis A, B ou C sur le site des choix, page « Sac et équipement ».

- 🐞 Bug **Ponts** (v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 17:09)* <!-- site:mon-rapport-1797091745175 -->
  - *Ce que j'ai vu* : À revoir, les ponts : ils devraient être décalés vers le haut pour être bien alignés sur la route. Là, ils sont un peu décalés.
  - ![capture](/_blob/2319d03eb6983fe1d998712b3101573c)
  → #22, corrigé : les ponts sont remontés et alignés sur la route (vérifié sur une image du jeu).
  → 14/12 : fermé ; le style des ponts passe en maquettes (#36).

- 💡 Idée **Sauvegardes / donjon** (🟢, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 16:55)* <!-- site:mon-rapport-1797090946800 -->
  - *Texte* : Je ne sais plus.
  → Pas de souci. Sans image ni détail, je ne peux rien corriger : je ferme ce rapport sans numéro. Si tu revois le problème, refais un rapport.

- 🐞 Bug **Menus** (🟠, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 16:47)* <!-- site:mon-rapport-1797090469810 -->
  - *Ce que j'ai vu* : Je ne sais plus.
  - [🎬 vidéo](/_blob/2adc3961a984319e1f53e64dc7541b1c)
  → #21, corrigé : ta vidéo montre le menu du sac qui change de taille quand on passe d'un objet à l'autre. Il garde maintenant la même taille.
  → 14/12 : fermé ; ce menu sera refait (#32, #34).

- 🐞 Bug **Objets** (🟠, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 16:39)* <!-- site:mon-rapport-1797089963165 -->
  - *Ce que j'ai vu* : Je crois que c'est une vidéo : on passe sous les tables.
  - [🎬 vidéo](/_blob/c04159a9929489d246a2b1a4254864fe)
  → #20, corrigé : sur ta vidéo, c'est une pile de caisses dont celle du haut flottait. Les caisses sont maintenant posées les unes sur les autres, et on ne passe plus dessous.
  → 14/12 : fermé. Les autres caisses mal posées ont leur ticket : #35.
  → 14/12 (nuit) : #35 corrigé, le tas de 3 caisses a un nouveau dessin (échoppe, moulin, boutique, Valcreux). À vérifier ; si tu pensais à un autre tas, envoie une image.

- 💬 Ressenti **Ombre des bancs** (🛒 Boutique, v0.1.4 (mise à jour 89)) *(ton rapport du site, 12/12 11:45)* <!-- site:mon-rapport-1797072333296 -->
  - *Texte* : L'ombre des bancs est à revoir.
  - ![capture](/_blob/cdeb7143d6e2eeeec971bd600ae2fbb8)
  → #19, corrigé : l'ombre part maintenant du pied du banc. La même correction règle les objets qui avaient l'air de flotter (#14).

- 🐞 Bug **ENDURANCE** (⚔️ Combat, 🟠, À chaque fois, v0.1.4 (mise à jour 82)) *(ton rapport du site, 11/12 00:05)* <!-- site:mon-rapport-1796943955634 -->
  - *Ce que j'ai fait* : Aller au bac à sable combat, battre les deux gobelins, finir le combat (gagné ; à tester aussi en cas de défaite).
  - *Ce que j'ai vu* : Après le combat, la barre d'endurance disparaît et la fatigue ne marche plus : même en la mettant sous la barre de vie dans les Réglages, la barre verte ne bouge pas quand on court. Ça dure dans tout le jeu jusqu'au redémarrage.
  → #18 au tableau. Je le reproduis avec un test (combat gagné, puis perdu) et je le corrige.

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

- 🐞 Bug **Objets** (📦 Pousser / porter, 🟢, v0.1.4 (mise à jour 82)) *(ton rapport du site, 10/12 22:37)* <!-- site:mon-rapport-1796938621430 -->
  - *Ce que j'ai vu* : Les objets ont l'air de flotter (une pierre aussi).
  - ![capture_1796938472982.png](/_blob/8be981db04bc739b92d341e68ca246f3)
  → #14. Je regarde ta capture avec la grille des cases avant de corriger (ombre ou position trop haute).
  → 14/12 : pas réglé, la grande pierre de « Pousser / porter » est à revoir.
  → 14/12 (nuit) : corrigé. Son ombre se plaçait sous le petit caillou devant elle ; elle est maintenant sous la pierre, et plus large. À vérifier.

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

- 💬 Ressenti **MENU TAB** (v0.1.4 (mise à jour 82)) *(ton rapport du site, 10/12 22:03)* <!-- site:mon-rapport-1796936580837 -->
  - *Texte* : Le menu n'est pas adapté à tout l'espace libre : l'agrandir permettra aussi d'afficher plus de choses.
  - ![capture_1796936344153.png](/_blob/84c1f59b6ddd537efe48213eb7efb5d9)
  → #10. Le menu sera agrandi pour remplir l'écran ; je proposerai des maquettes.

- ![combat](../rapports_medias/issouf/combat_2026-12-10.png) Le combat est totalement à revoir : les animations ; le format du menu des attaques est bien, mais tout ce qui est style, position, taille, et l'affichage des détails qui prennent trop de place. Faire des propositions sur le site. *(ta note du 10/12)*
  → 🔨 **#9** au tableau. Sur ta capture : le menu en losange recouvre le nom du loup, le cadre « Défense » cache la moitié de l'écran et le loup, tout est très gros. Des maquettes A/B/C arrivent sur le site des choix (page « L'écran de combat ») : disposition, taille, détails plus discrets, animations.
  → 15/12 : maquette choisie, le losange puis les cases, avec une couleur par action (B). Il reste à le coder.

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

