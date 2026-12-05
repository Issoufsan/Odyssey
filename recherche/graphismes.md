# Recherche graphismes : Odyssey (style LPC, 32x32, personnages 64x64)

Date de la recherche : 4 décembre 2026.
Méthode : j'ai ouvert chaque page OpenGameArt (OGA) citée ci-dessous et relevé la licence dans le champ « License(s) » de la page. Les pages GitHub, itch.io et Kenney ont aussi été ouvertes. Rien n'a été téléchargé.

## 0. À lire avant tout : licences et cohérence

**Licences rencontrées**
- **CC0** : domaine public. Le crédit n'est pas obligatoire.
- **CC-BY 3.0/4.0** et **OGA-BY 3.0** : crédit obligatoire. OGA-BY autorise en plus les DRM.
- **CC-BY-SA 3.0/4.0** : crédit obligatoire, et une image modifiée doit être partagée sous la même licence. C'est la licence de la plupart des assets LPC.
- **GPL 2.0/3.0** : alternative proposée par beaucoup d'assets LPC (double licence).
- **Quand une page propose plusieurs licences, on en choisit une.** Pour Odyssey, le plus simple est de **retenir CC-BY-SA 3.0** pour tout le LPC.

**Obligation pratique**
- Il faut un écran ou un fichier **« Crédits »** dans le jeu qui liste chaque auteur, l'asset, la licence et l'URL.
- Le générateur ULPC exporte automatiquement ces crédits (CSV, TXT ou JSON).
- Chaque collection OGA propose aussi un bouton « Download Credits File ».

**Cohérence visuelle**
- Il existe **deux familles LPC qui ne se mélangent pas** pour les personnages :
  - **ULPC** (Universal LPC) : personnages 64x64, palette d'origine. C'est le choix recommandé pour Odyssey.
  - **LPC Revised** (ElizaWy, palette de 170 couleurs, personnages plus grands). Ses pièces de personnage ne sont pas compatibles avec l'ULPC.
- Les tuiles « LPC Revised » peuvent servir ponctuellement, mais leur palette diffère.
- Le guide de style officiel : https://lpc.opengameart.org/static/LPC-Style-Guide/build/styleguide.html (aucune palette n'est imposée, mais il faut rester proche des couleurs du set de base).
- Les assets étiquetés « LPC » sur OGA sont faits pour ce style. Les autres, marqués **(compatible ~)** ou **(hors style)** ci-dessous, demandent un contrôle visuel, voire une retouche de palette.

---

## 1. Personnages : générateur et races

| Nom | Auteur | URL | Licence | Contenu | Compat. LPC |
|---|---|---|---|---|---|
| **Universal LPC Spritesheet Character Generator** (dépôt officiel, à jour) | LiberatedPixelCup (communauté ; mainteneurs historiques : sanderfrenken, Gaurav0, jrconway3) | https://github.com/LiberatedPixelCup/Universal-LPC-Spritesheet-Character-Generator | Mixte, **selon chaque calque** : CC0, CC-BY, CC-BY-SA (3.0/4.0), OGA-BY, GPL 3.0. Voir `CREDITS.csv`. | Corps homme, femme, enfant, âgé et variantes. Têtes : humaines, **orc** (H/F/enfant), **gobelin**, **troll**, **loup** (H/F/enfant, idéal pour les Vargs), minotaure, boarman, wartotaur, lézard/reptile, **squelette, zombie**, vampire, Frankenstein. **Oreilles elfiques**, oreilles de dragon et autres. Queues, ailes, armes, armures, vêtements. Animations ULPC : walk, slash, thrust, spellcast, shoot (arc), hurt (sert aussi de mort). Extensions LPCE : run, jump, climb, bow. Grandes armes (slash/thrust « oversize », 128 px). | Natif (c'est la référence) |
| Générateur en ligne | idem | https://liberatedpixelcup.github.io/Universal-LPC-Spritesheet-Character-Generator/ | idem. Bouton d'export des crédits. | Version web du dépôt ci-dessus. Dernier commit vu : 20 nov. 2026. | Natif |
| Ancien dépôt sanderfrenken | sanderfrenken | https://github.com/sanderfrenken/Universal-LPC-Spritesheet-Character-Generator | idem | **Fork** qui renvoie vers le dépôt LiberatedPixelCup. À ne plus utiliser. | — |
| [LPC] Medieval fantasy character sprites | wulax | https://opengameart.org/content/lpc-medieval-fantasy-character-sprites | CC-BY-SA 3.0 / GPL 3.0 (licences LPC usuelles, non revérifiées sur la page) | Armures, armes, squelette d'origine | Natif |
| [LPC] Skeleton | wulax (soumis par rhimlock) | https://opengameart.org/content/lpc-skeleton | CC-BY-SA 3.0, GPL 3.0 | Squelette complet avec toutes les animations, lance comprise | Natif |
| [LPC] Zombie | BenCreating | https://opengameart.org/content/lpc-zombie | CC-BY-SA 3.0, GPL 3.0 | Zombie avec toutes les animations LPC et des calques de blessures | Natif |
| LPC Wolfman | BenCreating | https://opengameart.org/content/lpc-wolfman | CC-BY-SA 3.0, GPL 3.0 | Hommes et femmes-loups, toutes les animations, 6 couleurs. Très adapté aux **Vargs**. | Natif |
| Drakes and lizardfolk | Nila122 | https://opengameart.org/content/drakes-and-lizardfolk | CC-BY-SA 3.0, GPL 3.0/2.0, OGA-BY 3.0 | Races reptiles ailées avec queue, H/F, 3 couleurs | Natif |
| LPC Faun and Minotaur | Evert | https://opengameart.org/content/lpc-faun-and-minotaur | CC-BY-SA 3.0, GPL 3.0 | Faune et minotaure sur base LPC | Natif |
| Expanded ULPC (têtes, corps, extensions) | JaidynReiman et al. | https://opengameart.org/content/expanded-ulpc-all-heads-body-parts-extensions | Mixte (voir la page) | Pièces LPCE déjà intégrées au générateur | Natif |
| LPC Revised Character Basics / dépôt LPC Revised | ElizaWy (Death's Darling) | https://github.com/ElizaWy/LPC | CC-BY 3.0 ou OGA-BY 3.0 | Personnages, FX, objets, terrain dans un style revu | **Non compatible** avec les calques ULPC (autre gabarit) |

**Conseil pour les races d'Odyssey**
- **Nains** : corps « enfant » ou « muscular », avec barbe et casque.
- **Elfes** : oreilles `elven` ou `long`.
- **Orcs** : têtes `orc`.
- **Vargs** : têtes `wolf`, ou LPC Wolfman.

---

## 2. Tuiles : base commune à toutes les régions

| Nom | Auteur | URL | Licence | Contenu | Compat. |
|---|---|---|---|---|---|
| **LPC Base Assets (sprites & map tiles)** | Sharm, Redshrike et al. (voir CREDITS.TXT) | https://opengameart.org/content/liberated-pixel-cup-lpc-base-assets-sprites-map-tiles | CC-BY-SA 3.0, GPL 3.0. Les parties de Sharm et Redshrike existent aussi en OGA-BY 3.0. | Herbe, terre, eau, maisons, intérieurs, donjon, château, grottes, lave, monstres de base | Référence |
| **LPC Tile Atlas** | adrix89 (compilation) | https://opengameart.org/content/lpc-tile-atlas | CC-BY-SA 3.0, GPL 3.0 | Atlas 1024² : extérieur, terrain, cultures, végétation. Fichier d'attribution inclus. | Natif |
| **LPC Tile Atlas2** | adrix89 (compilation) | https://opengameart.org/content/lpc-tile-atlas2 | CC-BY-SA 3.0, GPL 3.0 | Bâtiments, architecture, objets divers | Natif |
| **[LPC] Terrains** | bluecarrot16 | https://opengameart.org/content/lpc-terrains | CC-BY-SA 4.0, CC-BY-SA 3.0 | Grand set de sols : sable, terre, roche, pierre, herbe, eau, neige, glace. Terrains Tiled. | Natif |
| **[LPC] Trees** | bluecarrot16 (compilation) | https://opengameart.org/content/lpc-trees | CC-BY-SA 3.0 | Nombreux feuillus remis à la palette LPC (forêts anciennes) | Natif |
| **[LPC] Mountains** | bluecarrot16 | https://opengameart.org/content/lpc-mountains | CC-BY-SA 4.0, CC-BY-SA 3.0 | Falaises, collines, variantes herbeuses, **calque neige complet** | Natif |
| LPC Animated Water and waterfalls | ZaPaper | https://opengameart.org/content/lpc-animated-water-and-waterfalls | CC-BY-SA 3.0 | Eau et cascades animées (rivières) | Natif |
| [LPC] Misc tile atlas (intérieur, extérieur, arbres, ponts, meubles) | ak-blanc | https://opengameart.org/content/lpc-misc-tile-atlas-interior-exterior-trees-bridges-furniture | CC-BY-SA 3.0, GPL 3.0 | Ponts, tours, tombes, meubles, bateau | Natif |
| Nearly all the LPC assets in one place (collection) | (collection) | https://opengameart.org/content/nearly-all-the-lpc-assets-in-one-place | Selon chaque asset | Index d'environ 200 assets LPC, avec un fichier de crédits auto-généré | Index |
| LPC Collection (collection) | elmerenges | https://opengameart.org/content/lpc-collection | Selon chaque asset | Collection LPC la plus complète d'après les forums OGA | Index |

---

## 3. Tuiles par région

### Région 1 : Val d'Aube (plaines, champs, forêts, villages, ville fortifiée, rivières, moulins, ponts)

| Nom | Auteur | URL | Licence | Contenu | Compat. |
|---|---|---|---|---|---|
| [LPC] Thatched-roof Cottage | bluecarrot16 | https://opengameart.org/content/lpc-thatched-roof-cottage | CC-BY-SA 3.0, GPL 3.0 | Chaumières à colombages (villages) | Natif |
| [LPC] Farm | bluecarrot16 | https://opengameart.org/content/lpc-farm | CC-BY 4.0 | Ferme complète, dont des **ailes de moulin et roues à aubes animées** | Natif |
| [LPC] Farming tilesets, magic animations and UI elements | daneeklu (Daniel Eddeland) | https://opengameart.org/content/lpc-farming-tilesets-magic-animations-and-ui-elements | CC-BY-SA 3.0, GPL 3.0 | Champs de blé, maïs, clôtures, sable, **effets de magie**, **éléments d'UI** | Natif |
| [LPC] Castle Mega-Pack | bluecarrot16 | https://opengameart.org/content/lpc-castle-mega-pack | CC-BY-SA 3.0 | Remparts, tours, portes (ville fortifiée) | Natif |
| RPG Tiles: Cobble stone paths & town objects | Zabin, Daneeklu, Jetrel, Hyptosis, Redshrike, Bertram | https://opengameart.org/content/rpg-tiles-cobble-stone-paths-town-objects | CC-BY-SA 3.0 | Pavés, objets urbains | Natif |
| LPC Wooden Bridge Rework / Stone Bridge tiles 32x32 | (voir les pages) | https://opengameart.org/content/lpc-wooden-bridge-rework , https://opengameart.org/content/stone-bridge-tiles-32x32 | Licence non vérifiée | Ponts | Natif ~ |

### Région 2 : Marais violets brumeux, pilotis, cimetières

| Nom | Auteur | URL | Licence | Contenu | Compat. |
|---|---|---|---|---|---|
| LPC Grave Markers (remix) | AntumDeluge (d'après B. Rivera, C. Nilsson, Nemisys, Reemax) | https://opengameart.org/content/lpc-grave-markers-remix | CC-BY-SA 3.0, GPL 3.0 | Pierres tombales | Natif |
| [LPC] Terrains + Base Assets (tuiles « brackish » et eau) | bluecarrot16 / Sharm | voir section 2 | voir section 2 | Eau saumâtre. **Recolorer en violet** dans Godot (modulate/shader) ou dans Aseprite. | Natif |
| [LPC] Wooden ship tiles (planches) et Misc tile atlas (ponts en bois) | Reemax / ak-blanc | https://opengameart.org/content/lpc-wooden-ship-tiles | CC-BY 3.0, CC-BY-SA 3.0, GPL 3.0/2.0 | Planchers et pontons pour bâtir des **pilotis** | Natif |

**Lacune** : aucun pack LPC de « marais violet » ni de « maisons sur pilotis » n'a été trouvé. Il faut les assembler (ponton, chaumière, eau recolorée) et ajouter la brume avec un shader.

### Région 3 : Montagnes enneigées, cités naines souterraines, forges, lave, mines

| Nom | Auteur | URL | Licence | Contenu | Compat. |
|---|---|---|---|---|---|
| [LPC] Mountains (calque neige) | bluecarrot16 | https://opengameart.org/content/lpc-mountains | CC-BY-SA 4.0/3.0 | Montagnes enneigées | Natif |
| LPC Winter Tiles | Demetrius | https://opengameart.org/content/lpc-winter-tiles | CC-BY 3.0, OGA-BY 3.0, GPL 3.0, CC-BY-SA 3.0 | Tuiles d'hiver (format RPG Maker, à découper) | Natif |
| **[LPC] Cavern and ruin tiles** | Reemax (Tuomo Untinen) | https://opengameart.org/content/lpc-cavern-and-ruin-tiles | CC-BY-SA 3.0, GPL 3.0/2.0 | Cavernes, **lave et eau animées**, trônes, cercles magiques, cristaux, rails, cercueil | Natif |
| LPC Mine Carts and Tracks | Xenodora | https://opengameart.org/content/lpc-mine-carts-and-tracks | CC-BY-SA 3.0, GPL 3.0/2.0 | Wagonnets et rails (mines) | Natif |
| LPC Caves | sharm (modifié par mikest) | https://opengameart.org/content/lpc-caves | Affichée CC0, mais **dérivée des Base Assets**. Par prudence, appliquer CC-BY-SA 3.0 et créditer Sharm. | Entrées de grotte, coins de mur | Natif |

### Région 4 : Désert, oasis, cités de grès, arène

| Nom | Auteur | URL | Licence | Contenu | Compat. |
|---|---|---|---|---|---|
| [LPC] Desert Ruins | bluecarrot16 | https://opengameart.org/content/lpc-desert-ruins | CC-BY 4.0/3.0, GPL 3.0/2.0, OGA-BY 3.0 | Ruines égypto-grecques modulaires (temples, colonnes) | Natif |
| [LPC] Adobe Town Set | bluecarrot16 | https://opengameart.org/content/lpc-adobe-town-set | CC-BY 3.0, GPL 3.0/2.0, OGA-BY 3.0 | Ville en adobe/grès : arches, escaliers, auvents, colonnes | Natif |
| LPC compatible Ancient Roman / Greek Architecture | (voir les pages) | https://opengameart.org/content/lpc-compatible-ancient-roman-architecture , https://opengameart.org/content/lpc-compatible-ancient-greek-architecture | Licence non vérifiée | Colonnades. Base possible pour une **arène**. | Compatible ~ |

### Région 5 : Côte, ports, phares, bateaux, ruines sous-marines

| Nom | Auteur | URL | Licence | Contenu | Compat. |
|---|---|---|---|---|---|
| **[LPC] Ship** | bluecarrot16 | https://opengameart.org/content/lpc-ship | CC-BY 4.0, GPL 3.0/2.0, OGA-BY 3.0 | Voilier modulaire : coque, mâts, voiles, canons animés, ancre | Natif |
| [LPC] Wooden ship tiles | Reemax (Tuomo Untinen) | https://opengameart.org/content/lpc-wooden-ship-tiles | CC-BY 3.0, CC-BY-SA 3.0, GPL 3.0/2.0 | Pont, barre, cabines, escaliers | Natif |
| LPC Rowboat Recolor | (d'après daneeklu) | https://opengameart.org/content/lpc-rowboat-recolor | Licence non vérifiée | Barques | Natif |
| ZRPG Beach | (voir la page) | https://opengameart.org/content/zrpg-beach | Licence non vérifiée | Plage | Compatible ~ |

**Lacunes** : aucun **phare** LPC trouvé (à construire avec une tour du Castle Mega-Pack). Pour les **ruines sous-marines**, utiliser Desert Ruins ou Cavern-and-ruin teintés en bleu, avec un shader d'eau.

### Région 6 : Îles flottantes, ruines aériennes

**Lacune** : aucun pack LPC dédié trouvé.
- Solution : îlots faits avec [LPC] Terrains et [LPC] Mountains (bords de falaise) sur un fond de ciel en parallaxe.
- Pour les ruines : [LPC] Desert Ruins, ou [LPC] Jungle Ruins (https://opengameart.org/content/lpc-jungle-ruins, licence non vérifiée).

### Région 7 : Ruines titanesques, palais d'os, cathédrale blanche et or, capitale

| Nom | Auteur | URL | Licence | Contenu | Compat. |
|---|---|---|---|---|---|
| [LPC] Castle Mega-Pack | bluecarrot16 | https://opengameart.org/content/lpc-castle-mega-pack | CC-BY-SA 3.0 | Capitale et murailles. Recolorer en blanc et or pour la cathédrale. | Natif |
| [LPC] Cavern and ruin tiles | Reemax | https://opengameart.org/content/lpc-cavern-and-ruin-tiles | CC-BY-SA 3.0, GPL | Trônes, statues, arcs (ruines sombres) | Natif |
| [LPC] Desert Ruins | bluecarrot16 | https://opengameart.org/content/lpc-desert-ruins | CC-BY 4.0… | Ruines géantes (à agrandir à l'échelle « titanesque ») | Natif |
| Gothic window tileset | (voir la page) | https://opengameart.org/content/gothic-window-tileset | CC0 (d'après la recherche, non revérifiée) | Vitraux | Compatible ~ |

**Lacunes** : aucun « palais d'os » ni aucune « cathédrale » LPC trouvés. Pistes : recolorer les os des monstres et des tombes, et combiner le Castle Mega-Pack avec l'Interior Castle.

---

## 4. Intérieurs (maisons, auberge, forge, église, bibliothèque, château)

| Nom | Auteur | URL | Licence | Contenu | Compat. |
|---|---|---|---|---|---|
| **[LPC] Walls** | bluecarrot16 | https://opengameart.org/content/lpc-walls | CC-BY-SA 3.0 | Plus de 300 murs et 32 bordures de plafond, terrains Tiled | Natif |
| **[LPC] Floors** | bluecarrot16 | https://opengameart.org/content/lpc-floors | CC-BY-SA 4.0 | Plus de 100 sols : tapis, bois, pierre, carrelage | Natif |
| [LPC] House Insides | Sharm (repack William.Thompsonj) | https://opengameart.org/content/lpc-house-insides | CC-BY-SA 3.0, GPL 3.0 | Cuisine, placards, meubles campagne et victoriens, torches | Natif |
| [LPC] House interior and decorations | Reemax | https://opengameart.org/content/lpc-house-interior-and-decorations | CC-BY-SA 3.0, GPL 3.0/2.0 | Lits, placards, poêles à feu animé (auberge, maison) | Natif |
| LPC: Interior Castle Tiles | Sharm | https://opengameart.org/content/lpc-interior-castle-tiles | CC-BY 4.0/3.0, CC-BY-SA 4.0/3.0, GPL 3.0, OGA-BY 3.0 | Château intérieur (trône, colonnes, tapis) | Natif |
| [LPC] Wooden Furniture | (voir la page) | https://opengameart.org/content/lpc-wooden-furniture | Licence non vérifiée | Meubles en bois (bibliothèque, auberge) | Natif |
| [LPC] Misc tile atlas | ak-blanc | voir section 2 | CC-BY-SA 3.0, GPL 3.0 | Meubles recolorés | Natif |

Pour la **forge**, prendre l'enclume et les outils dans « [LPC] Items and game effects » (section 7) et le feu des poêles ci-dessus. La recherche n'a pas trouvé de pack de forge dédié.

## 5. Donjons (cryptes, grottes, tours)

| Nom | Auteur | URL | Licence | Contenu | Compat. |
|---|---|---|---|---|---|
| **[LPC] Dungeon Elements** | Sharm (commande de William.Thompsonj) | https://opengameart.org/content/lpc-dungeon-elements | CC-BY 4.0/3.0, GPL 3.0/2.0, OGA-BY 3.0 | Éléments de donjon : portes, grilles, leviers | Natif |
| [LPC] Cavern and ruin tiles | Reemax | https://opengameart.org/content/lpc-cavern-and-ruin-tiles | CC-BY-SA 3.0, GPL | Grottes, cercueil, cristaux | Natif |
| LPC Caves | sharm / mikest | https://opengameart.org/content/lpc-caves | voir plus haut | Grottes | Natif |
| LPC Grave Markers (remix) | AntumDeluge | https://opengameart.org/content/lpc-grave-markers-remix | CC-BY-SA 3.0, GPL 3.0 | Tombes (crypte) | Natif |
| Base Assets : donjon, château | Sharm et al. | voir section 2 | CC-BY-SA 3.0, GPL 3.0 | Murs et sols de donjon, tours | Natif |

---

## 6. Monstres

| Nom | Auteur | URL | Licence | Contenu / animations | Compat. |
|---|---|---|---|---|---|
| **[LPC] Monsters** | bluecarrot16, CharlesGabriel, bagzie | https://opengameart.org/content/lpc-monsters | CC-BY-SA 3.0, GPL 3.0 (parts de bluecarrot16 et chauve-souris aussi en OGA-BY) | **Slime**, chauve-souris, serpent, ver, fantôme, citrouille, œil… avec **animations d'attaque** | Natif |
| **[LPC] Wolf Animation** | Redshrike (William.Thompsonj) | https://opengameart.org/content/lpc-wolf-animation | CC-BY 4.0/3.0, GPL 3.0/2.0, OGA-BY 3.0 | **Loup** : marche, course, morsure, hurlement, mort, 6 couleurs | Natif |
| **[LPC] Spider** | Redshrike (William.Thompsonj) | https://opengameart.org/content/lpc-spider | CC-BY 4.0/3.0, GPL 3.0/2.0, OGA-BY 3.0 | **Araignée** : 11 variantes, marche, attaque, mort | Natif |
| [LPC] Goblin | Redshrike (William.Thompsonj) | https://opengameart.org/content/lpc-goblin | CC-BY 4.0/3.0, GPL 3.0/2.0, OGA-BY 3.0 | Gobelin (alignement de la planche signalé comme imparfait dans les commentaires) | Natif |
| **[LPC] Goblin - Full Sheet** | Redshrike (William.Thompsonj) | https://opengameart.org/content/lpc-goblin-full-sheet | CC-BY 4.0/3.0, GPL 3.0/2.0, OGA-BY 3.0 | Planche complète du gobelin (à préférer). Autre option : têtes « goblin » de l'ULPC. | Natif |
| **[LPC] Golem** | Redshrike (William.Thompsonj) | https://opengameart.org/content/lpc-golem | CC-BY 4.0/3.0, GPL 3.0/2.0, OGA-BY 3.0 | Golem. Les recolorations peuvent servir d'**élémentaires** (feu, glace). | Natif |
| [LPC] Golem but white | RXDG14 | https://opengameart.org/content/lpc-golem-but-white | Licence non vérifiée | Golem blanc (glace, cathédrale) | Natif |
| Treant Monster | Reemax (Tuomo Untinen) | https://opengameart.org/content/treant-monster | CC-BY 3.0 (créditer « Treant made by Tuomo Untinen ») | **Treant** 32x60 : marche, attaque, mort, 4 directions, plus un portrait 48x48 | Compatible ~ (non étiqueté LPC, mais même auteur que de nombreux packs LPC) |
| [LPC] Skeleton / [LPC] Zombie | wulax / BenCreating | voir section 1 | CC-BY-SA 3.0, GPL 3.0 | **Morts-vivants** avec toutes les animations LPC | Natif |
| LPC Wolfman | BenCreating | voir section 1 | CC-BY-SA 3.0, GPL 3.0 | Loups-garous | Natif |
| Red Dragon | ZaPaper | https://opengameart.org/content/red-dragon | CC-BY 3.0 | Dragon volant en vue LPC : 4 directions, attaque, déplacement, coup reçu. Sert de **wyverne ou boss**. | Natif ~ |
| 1 Hour LPC Enemy | Redshrike | https://opengameart.org/content/1-hour-lpc-enemy | CC-BY 3.0, CC-BY-SA 3.0, GPL 3.0/2.0, OGA-BY 3.0 | Petit monstre volant (animation de vol) | Natif |
| [LPC] bears, deer, lions and more | tapatilorenzo | https://opengameart.org/content/lpc-bears-deer-lions-and-more | CC-BY 4.0 | Ours, cerfs, lions 64x64 : marche, attaque, mort | Natif |
| LPC Faun and Minotaur | Evert | voir section 1 | CC-BY-SA 3.0, GPL 3.0 | Minotaure (boss de taille humaine) | Natif |
| RPG Enemies: 11 Dragons | Redshrike, MrBeast, Surt, Blarumyrran, Sharm, Zabin | https://opengameart.org/content/rpg-enemies-11-dragons | CC-BY 3.0 | Dragons **de profil** (combat au tour par tour). Utile pour des boss grand format. | **Hors vue de dessus** |
| Top down scorpion, animated | Warlock's Gauntlet team | https://opengameart.org/content/top-down-scorpion-animated | CC-BY 3.0 | **Scorpion** vu de dessus, animé | **Hors style** (à retoucher) |

**Lacunes monstres**
- **Griffon** : aucun asset LPC trouvé.
- **Wyverne** : seulement Red Dragon (LPC) ou une wyverne isométrique Flare (hors style).
- **Élémentaires** : rien de dédié. Recolorer le golem et ajouter des particules.
- **Boss géants** : pas de vrai boss grand format en vue de dessus. On peut agrandir un monstre LPC à l'échelle x2 (pixel parfait) ou le commander.

---

## 7. Interface, icônes, polices

| Nom | Auteur | URL | Licence | Contenu | Compat. |
|---|---|---|---|---|---|
| UI Elements for LPC Games | makrohn (Matthew Krohn) | https://opengameart.org/content/ui-elements-for-lpc-games | CC-BY 3.0, OGA-BY 3.0 | UI simple en palette LPC stricte (fenêtres, barres) | Natif |
| [LPC] Pennomi's UI Elements | pennomi | https://opengameart.org/content/lpc-pennomis-ui-elements | CC-BY-SA 3.0, GPL 3.0 | Boutons, cadre de fenêtre, onglets, emplacements d'objets, curseur | Natif |
| [LPC] Farming tilesets, magic animations and UI elements | daneeklu | voir section 3 | CC-BY-SA 3.0, GPL 3.0 | Éléments d'UI | Natif |
| **[LPC] Items and game effects** | Reemax | https://opengameart.org/content/lpc-items-and-game-effects | CC-BY-SA 3.0, GPL 3.0/2.0 | **Objets d'inventaire** au sol et en icône, plus effets de sorts et bulles de dialogue | Natif |
| 496 pixel art icons for medieval/fantasy RPG | Henrique Lazarini (7Soul1) | https://opengameart.org/content/496-pixel-art-icons-for-medievalfantasy-rpg | CC0 | 496 icônes 32x32 : armes, armures, potions, compétences | Compatible ~ |
| Kenney UI Pack – RPG Expansion | Kenney | https://kenney.nl/assets/ui-pack-rpg-expansion | CC0 | 85 éléments : panneaux, boutons, barres | Compatible ~ (style plus « propre ») |
| Kenney Fantasy UI Borders | Kenney | https://kenney.nl/assets/fantasy-ui-borders | CC0 | 140 bordures et cadres (cadres de portrait) | Compatible ~ |
| CraftPix (freebies) | CraftPix | https://craftpix.net/file-licenses/ | Licence CraftPix : usage en jeu permis, crédit non obligatoire, redistribution des fichiers bruts interdite, **usage pour l'IA interdit** | Divers. Le style n'est pas LPC (souvent 16 px ou peint). | **Hors style** en général |

**Polices pixel avec accents**

| Police | Auteur | URL | Licence | Accents FR |
|---|---|---|---|---|
| **m5x7** | Daniel Linssen | https://managore.itch.io/m5x7 | CC0 (crédit apprécié) | « many accented letters » selon la page. **À tester** : é è ê à ç ù î ô œ. |
| **Pixel Operator** | Jayvee Enaguas (HarvettFox96) | https://www.dafont.com/pixel-operator.font | CC0 1.0 (selon les notes de l'auteur ; dafont affiche aussi PD/GPL/OFL) | Latin étendu (ajout de l'espéranto en 2018). **À tester.** |
| **Silver** | Poppy Works | https://poppyworks.itch.io/silver | CC-BY 4.0 (licence spéciale au-delà de 100 000 USD de budget) | Le français figure dans les langues supportées |
| Public Pixel Font | GGBotNet | https://ggbot.itch.io/public-pixel-font | CC0 | Le français figure parmi 98 langues (8x8, plutôt pour les titres) |
| monogram | datagoblin | https://datagoblin.itch.io/monogram | CC0 | Version « extended » requise pour les accents. **À tester.** |

## 8. Portraits de dialogue

| Nom | Auteur | URL | Licence | Contenu | Compat. |
|---|---|---|---|---|---|
| **64x64 Portrait** | Nila122 | https://opengameart.org/content/64x64-portrait | CC-BY-SA 3.0, OGA-BY 3.0 | **Kit de portraits LPC en calques** : 7 peaux, 31 coiffures, barbes, couvre-chefs, accessoires, fonds | Natif |
| Anime Portrait for LPC characters | ZeNeRIA29 (soumis par ZaPaper) | https://opengameart.org/content/anime-portrait-for-lpc-characters | CC-BY-SA 3.0 | Portraits correspondant aux persos LPC, plusieurs expressions | Compatible ~ (style anime) |
| LPC Anime Portrait #2 ; Sara, Trevor, Puck Anime Portrait | (voir les pages) | https://opengameart.org/content/lpc-anime-portrait-2 , https://opengameart.org/content/sara-trevor-puck-anime-portrait-and-expressions | Licence non vérifiée | Portraits et expressions | Compatible ~ |
| Pixel Art Portrait Generator | V-ktor | https://v-ktor.itch.io/pixel-art-portrait-generator | Code MIT. **Portraits générés en CC-BY 4.0** (confirmé par l'auteur). Prix libre. | Générateur de portraits 96x96, fait avec Godot | Compatible ~ (style anime) |

## 9. Effets visuels (magie, impacts, explosions, particules)

| Nom | Auteur | URL | Licence | Contenu | Compat. |
|---|---|---|---|---|---|
| **Extended LPC Magic pack** | daneeklu (Daniel Eddeland) | https://opengameart.org/content/extended-lpc-magic-pack | CC-BY-SA 3.0, GPL 3.0 | Tornade, morsure de serpent, lion de feu, tentacules d'eau et de glace, bouclier de glace, griffe d'éclair, icônes | Natif |
| [LPC] Farming tilesets, **magic animations**… | daneeklu | voir section 3 | CC-BY-SA 3.0, GPL 3.0 | Animations de magie d'origine | Natif |
| **LPC explosions** | theidiotmachine | https://opengameart.org/content/lpc-explosions | CC0 | Explosions et étincelles 32x32x8 en palette LPC | Natif |
| LPC explosions 2 | (voir la page) | https://opengameart.org/content/lpc-explosions-2 | Licence non vérifiée | Suite | Natif |
| [LPC] Items and game effects | Reemax | voir section 7 | CC-BY-SA 3.0, GPL 3.0/2.0 | Effets de sorts | Natif |
| Elemental absorbtion animation / Lightning Cloud / LPC Plasmaball | (voir les pages) | https://opengameart.org/content/elemental-absorbtion-animation , https://opengameart.org/content/lightning-cloud , https://opengameart.org/content/lpc-plasmaball | Licences non vérifiées | Effets élémentaires | Natif ~ |

Les particules de Godot (GPUParticles2D) suffisent pour la brume, la neige, les braises et la poussière. Utiliser des textures de 1 à 4 px aux couleurs de la palette LPC.

## 10. Sources diverses

- **itch.io** : très peu d'assets étiquetés « LPC » (un seul résultat gratuit pour le tag `lpc`). Les packs 32x32 d'itch (32rogues, Hunter's Journey…) n'ont **pas** le style LPC. À éviter pour garder la cohérence.
- **Reddit r/gamedev** : aucun fil pertinent sur les « meilleures ressources LPC » trouvé dans les résultats. Les discussions utiles sont sur les forums OGA, par exemple « curated LPC collection project » : https://opengameart.org/forumtopic/curated-lpc-collection-project

---

## 11. Priorités de téléchargement pour la région 1 (Val d'Aube)

Ordre conseillé : chaque étape débloque la suivante.

1. **Universal LPC Character Generator** (GitHub LiberatedPixelCup).
   - Créer le héros, les villageois, les gardes, ainsi que les nains, elfes, orcs et Vargs.
   - **Exporter les crédits en JSON ou CSV** pour chaque sprite.
2. **LPC Base Assets** (sprites & map tiles). C'est le socle : herbe, eau, maisons, intérieurs, donjon, plus slimes et chauves-souris de base.
3. **[LPC] Terrains** (bluecarrot16). Transitions herbe, terre, chemin, eau pour les plaines et les rivières.
4. **[LPC] Trees** (bluecarrot16) pour la forêt ancienne.
5. **[LPC] Thatched-roof Cottage**, **RPG Tiles: Cobble stone paths & town objects**, et **[LPC] Farm** (moulin animé). Ce sont les villages et les champs.
6. **[LPC] Farming tilesets, magic animations and UI elements** (daneeklu). Cultures, plus de premiers effets et éléments d'UI.
7. **[LPC] Castle Mega-Pack** pour la ville fortifiée.
8. **LPC Animated Water and waterfalls** et les ponts de **[LPC] Misc tile atlas** pour les rivières et les ponts.
9. **[LPC] Walls**, **[LPC] Floors**, **[LPC] House Insides**, **[LPC] House interior and decorations** : intérieurs de maisons, de l'auberge et de la forge.
10. **[LPC] Dungeon Elements**, **LPC Grave Markers (remix)**, **[LPC] Cavern and ruin tiles** et **LPC Mine Carts and Tracks** pour la **crypte** et la **mine**.
11. Monstres de la région 1 :
    - **[LPC] Goblin - Full Sheet** ;
    - **[LPC] Wolf Animation** ;
    - **[LPC] Monsters** (slimes et attaques) ;
    - **[LPC] Spider** ;
    - **Treant Monster** (Tuomo Untinen, CC-BY 3.0).
12. Interface :
    - **[LPC] Items and game effects** et **496 pixel art icons** (CC0) pour les icônes ;
    - **UI Elements for LPC Games** ou **Pennomi's UI** pour les fenêtres ;
    - police **m5x7** ou **Pixel Operator** (CC0), après un test des accents.
13. Portraits : **64x64 Portrait** (Nila122), kit LPC en calques.
14. Effets : **Extended LPC Magic pack** et **LPC explosions** (CC0).

**Rappel** : créer dès maintenant un fichier `CREDITS.md` dans le projet et y ajouter chaque asset au moment de son téléchargement (auteur, titre, URL, licence choisie).

**Ajout du 2026-12-05 — animaux vivants** (dans `assets/graphismes/lpc/animaux/`, crédités dans `CREDITS.md`) :
- **LPC style farm animals** (Daniel Eddeland, CC-BY 3.0 / GPL 2.0) : poule et mouton (marche, picore/broute). Pas de coq ni de canard en LPC : le coq = poule teintée.
- **[LPC] Cats and Dogs** (bluecarrot16, CC-BY 3.0 / GPL / OGA-BY 3.0) : chat roux (marche, dodo, toilette).
- **[LPC] Birds** (bluecarrot16, CC-BY 4.0 / 3.0 / BY-SA / GPL / OGA-BY 3.0) : moineau (au sol et en vol).
