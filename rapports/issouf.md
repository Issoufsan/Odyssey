# Rapport d'Issouf — Odyssey

> Écris ici tes ressentis et bugs (images dans `rapports_medias/issouf/`). Claude répond dessous (→).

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

- 💬 Ressenti **MOUVEMENT** (v0.1.4 (mise à jour 82)) *(ton rapport du site, 10/12 23:46)* <!-- site:mon-rapport-1796942817996 -->
  - *Texte* : À l'arrêt, un appui court sur ZQSD fait déjà marcher le héros : pas pratique, par exemple pour choisir où poser un objet porté. Un appui court devrait seulement le tourner, et un appui un peu plus long le faire marcher.
  → #15. Oui, je comprends : comme dans Pokémon, un appui court tourne le héros sur place, un appui plus long le fait marcher. À faire (petit changement).

- 🐞 Bug **Objets** (📦 Pousser / porter, 🟢, v0.1.4 (mise à jour 82)) *(ton rapport du site, 10/12 22:37)* <!-- site:mon-rapport-1796938621430 -->
  - *Ce que j'ai vu* : Les objets ont l'air de flotter (une pierre aussi).
  - ![capture_1796938472982.png](/_blob/8be981db04bc739b92d341e68ca246f3)
  → #14. Je regarde ta capture avec la grille des cases avant de corriger (ombre ou position trop haute).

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

- 💬 Ressenti **MENU TAB** (v0.1.4 (mise à jour 82)) *(ton rapport du site, 10/12 22:03)* <!-- site:mon-rapport-1796936580837 -->
  - *Texte* : Le menu n'est pas adapté à tout l'espace libre : l'agrandir permettra aussi d'afficher plus de choses.
  - ![capture_1796936344153.png](/_blob/84c1f59b6ddd537efe48213eb7efb5d9)
  → #10. Le menu sera agrandi pour remplir l'écran ; je proposerai des maquettes.

- ![combat](../rapports_medias/issouf/combat_2026-12-10.png) Le combat est totalement à revoir : les animations ; le format du menu des attaques est bien, mais tout ce qui est style, position, taille, et l'affichage des détails qui prennent trop de place. Faire des propositions sur le site. *(ta note du 10/12)*
  → 🔨 **#9** au tableau. Sur ta capture : le menu en losange recouvre le nom du loup, le cadre « Défense » cache la moitié de l'écran et le loup, tout est très gros. Des maquettes A/B/C arrivent sur le site des choix (page « L'écran de combat ») : disposition, taille, détails plus discrets, animations.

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

