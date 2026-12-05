# Inventaire des graphismes LPC (collecte du 2026-12-05)

But : « télécharger le maximum d'objets, même si on ne les utilise pas tous maintenant : il faut un vrai monde vivant ».
Tout est dans `assets/graphismes/lpc/<catégorie>/<pack>/`, avec un `CREDITS.txt` par pack (et `CREDITS.md` à la racine).
Chaque pack a une **planche-aperçu** dans `recherche/apercus/<catégorie>__<pack>.png` (refaire les planches : `python outils/apercus_graphismes.py`).

**Bilan** : 110 nouveaux packs, environ 3 200 images PNG, environ 38 Mo (+ 12 Mo de planches-aperçus).

| Catégorie | Packs | Images | Taille |
|---|---|---|---|
| ville | 27 | 144 | 11 Mo |
| interieurs (nouveaux) | 16 | 80 | 2,8 Mo |
| nature | 18 | 452 | 13 Mo |
| donjons | 14 | 117 | 1,5 Mo |
| monstres (nouveaux) | 26 | 429 | 4,6 Mo |
| pnj | 4 | 1 957 (dont 1 767 calques ULPC) | 4,6 Mo |
| animaux (ajouts) | 5 | 15 | 0,1 Mo |

**À savoir avant d'utiliser**
- Grille LPC : tuiles de 32 px ; personnages et monstres en cases de 64 px (4 directions : haut, gauche, bas, droite).
- « Format RPG Maker » (A2, A4, B, C...) : tuiles en morceaux de 16 px à recomposer (autotiles). Utilisable, mais demande un découpage.
- Certaines planches ont un **fond magenta** (ou des cases magenta = cases vides) : il faut rendre ce rose transparent avant usage (signalé ci-dessous).
- `nature/terrains/terrain-map-v7.png` faisait 31 488 px de haut (refusé par Godot, max 16 384) : coupé en `_partie1` et `_partie2`.
- Les packs « LPC Revised » (ElizaWy) n'ont **pas** été pris : autre palette, autre gabarit de personnage.
- Licences : toutes libres (CC0, CC-BY, CC-BY-SA, OGA-BY, GPL). **Aucun pack non commercial.**

Lieux du jeu cités : **Valcreux** (village), **Hautegarde** (ville fortifiée, Guilde, marché, arène), **Bois des Murmures**, **Vieille Route**, **Crypte des Racines** (prologue), **Mine Chantante**, **Marais violets**, **montagnes korrish / Mines Interdites**.

---

## 1. VILLE et quartiers (`ville/`)

| Pack | Ce qu'il y a de vraiment utile | Utile pour |
|---|---|---|
| **decorations_village** ([LPC] Medieval Village Decorations, bluecarrot16) | LE pack du marché. 2 planches : pierres tombales et croix, statues de saints, **3 fontaines de pierre rondes** (2×2 cases), **puits** de pierre, **étals de marché** à rayures (rouge, vert, bleu, blanc) avec auvents, bannières verticales de 6 couleurs, **pilori et potence**, charrettes et brouettes, bottes de foin, râteliers d'armes, **cibles de tir à l'arc**, feux de camp (animés), **tentes** de toile, outils, bois coupé, enseigne-horloge dans un arbre ; 2e planche : **clôtures** de bois (palissades, barrières, portails) et murets de pierre. | Hautegarde (marché, arène), Valcreux |
| **chateau_megapack** ([LPC] Castle Mega-Pack, bluecarrot16) | Remparts complets : murs crénelés, **tours rondes et carrées**, toits coniques (bleu, noir, rouge, or, vert), **grandes portes de ville** en bois et **herses**, escaliers, ponts-levis, fenêtres gothiques, **rosaces et vitraux** de cathédrale. 3 teintes de pierre : grise, brune, sombre. | Hautegarde (murailles, portes, temple) |
| **chateau_zabin** (Castle Tiles for RPG's) | Murs de château avec arcades et **grilles**, cheminée-forge, **bannières** rouges et bleues, **étal du marché**, armures sur pied, enclume, bibliothèques, coffres d'or, **fontaine dorée**, statues, lanternes de rue, arbres-horloges, cascade. | Hautegarde (château, rue) |
| **chateau_evert** (LPC castle, Evert) | Murs crénelés, tour ronde, **grande porte double** en bois, petites portes, **6 bannières** (rouge, bleu, cyan, violet, vert, gris). | Hautegarde (portes de ville) |
| **chateau_theidiotmachine** (Another LPC style castle) | Château de pierre claire : tours, créneaux, grande arche, fenêtres. | Hautegarde, ruines |
| **portes_chateau_animees** | Porte de château à double battant, ouverture animée (image par image). | Hautegarde, Crypte |
| **lumieres_chateau** | Torches murales, chandeliers et lampadaire (petits, 32 px). | Hautegarde, intérieurs |
| **statues_fontaines** (AntumDeluge) | **34 images** : fontaines (petites 1×2 cases, grandes 2×2 cases et 6×2 cases, **animées 3 images**), anges blanc et or, **chevaliers à l'épée** sur socle (2 tailles), ours, chiens-lions (foo dogs), loups, hiboux, buste, enfant en prière, colonnes, socles, armure de pierre, petite tombe. Versions avec et sans ombre. | Hautegarde (places, temple), Crypte (statues) |
| **fontaine_sharm** ([LPC] Water Fountain) | Fontaine blanche à 3 vasques dans un bassin doré, 4×3 cases, 2 images d'animation. | Hautegarde (grande place) |
| **puits** (LPC Style Well) | Puits de pierre rond (2×2 cases) avec seaux, corde et treuil de bois, toit de tuiles ou de planches. | Valcreux, Hautegarde |
| **bazar_marche** (LPC Bazaar Rework) | **Étals de marché** à auvent rayé (bleu ou orange), vus de face ou de côté, garnis de légumes, potions ou bouteilles. | Hautegarde (marché) |
| **etal_marchand** (Vendor's Table) | Table de marchand en planches (3×4 cases et 7×3 cases), avec et sans ombre. | Hautegarde (marché) |
| **auvent** (Canopy remix) | Auvent rayé sur poteaux (2×4 cases). | Hautegarde (marché) |
| **maisons_victoriennes** ([LPC] Victorian Buildings) | **Maisons à étages** : façades de brique (rouge, brune, verte, grise...), maisons de maître en bois peint (6 couleurs), toits, fenêtres et portes par centaines, cheminées, balcons. Style XIXe : à mélanger avec soin. | Hautegarde (quartier riche) |
| **decorations_victoriennes** | Jardins (haies, fontaine ronde, bancs, réverbères), **marché couvert** (tentes et auvents colorés, caisses de fruits, sacs, tonneaux, tables, linge qui sèche, piano), rues (pavés, bornes, grilles). | Hautegarde (marché, jardins) |
| **maisons_coloniales** ([LPC] Colonial Buildings) | Bâtiments à colonnes, **beffroi avec horloge**, dômes, clochetons, façades de brique et de pierre blanche, fenêtres en arc. | Hautegarde (Guilde, hôtel de ville) |
| **architecture_grecque** (TheraHedwig) | **Temple** : colonnes, frontons, toits de tuiles, marches, murs de pierre claire, amphores et vases. | Hautegarde (temple), ruines |
| **architecture_romaine** (TheraHedwig) | Toits de tuiles, murs blancs, **aqueduc** à arches, **thermes** (bassins, mosaïques), anges dorés, lit, coffres. | Hautegarde (temple, bains), ruines |
| **atlas2_batiments** (LPC Tile Atlas2) | Atlas « bâtiments » : maisons de pierre, tour bleue, château vert, portes ; et atlas « objets » : barques, quais, fruits et légumes, tonneaux, caisses, coffres, tables, lits, tombes. | Hautegarde, port |
| **gremio_cazador** (Gremio del Cazador, Darkregal) | **Petites façades de guilde** (archers, assassins, mages élémentaires, soldats), **herboristerie**, **forge**, **taverne** (enseigne INN) ; **planches ULPC complètes** de héros : guerrier, paladin, clerc, nécromancien, mages (feu, glace, foudre), archer, arbalétrier, assassin, picaro ; **bandit** et **vampire** ; échafaudage, bannière. | Hautegarde (Guilde, PNJ de la Guilde), ennemis (bandits) |
| **elements_arabes** ([LPC] Arabic Elements, Sharm) | Salles orientales : tapis, carrelage, arches, **fontaine bleue et or**, vitraux, palmiers en pot. | Désert (plus tard), palais |
| **scierie** ([LPC] Sawmill) | Roue à aubes animée, scie animée, rondins et planches, engrenages, chariot. | Valcreux (moulin, scierie) |
| **ponts** : pont_bois_antum, pont_pierre, ponts_bois_xenodora | Pont de bois à rambardes ; **pont de pierre à 2 arches** (2 teintes) ; planches en biais, rambardes. | Vieille Route, rivières, Hautegarde (douves) |
| **divers_sharm** ([LPC] Misc) | Grand médaillon sculpté, lanterne de rue, coffre. | Hautegarde |

## 2. INTÉRIEURS (`interieurs/`, en plus des packs déjà présents : maison_base, meubles_bois, chateau, cheminee, sols...)

| Pack | Ce qu'il y a de vraiment utile | Utile pour |
|---|---|---|
| **taverne** ([LPC] Tavern, bluecarrot16) | **Cuisine** : grande cheminée à crémaillère, fours, poêles, **chaudrons** (vides, soupe, ragoût ; feu animé), **alambics et cuves de brasseur** en cuivre ; **mobilier** : tables, bancs, tabourets, comptoir, étagères à bouteilles ; **déco** : chopes, bouteilles, assiettes, pain, fromages ; **3 musiciens** (tambour, flûte, luth) en planches ULPC complètes + leurs instruments ; 2 aperçus de taverne montée. | Taverne de Hautegarde, auberge de Valcreux |
| **ville_interieur** ([LPC] City inside, Reemax) | Tapis rouges, lits, bibliothèques, armoires, cheminées, **trône**, bannières, sol carrelé ; 4 aperçus (château, maison, couloir). | Guilde, château, maisons riches |
| **conteneurs** ([LPC] Containers) | Des centaines de **caisses, tonneaux, sacs, paniers, coffres, jarres**, ouverts ou fermés, et 4 planches de **contenus** (fruits, légumes, poissons, minerai, potions...). | Boutiques, marché, réserves, cuisine |
| **repas** ([LPC] Meals) | Plats sur assiettes et bols : soupes, viandes, poissons, fruits, gâteaux, pain (plus de 200). | **Objets de table** : taverne, banquet, cuisine |
| **objets_effets_reemax** ([LPC] Items and game effects) | Effets (étincelles, éclairs, bulles de dialogue, cœurs, crânes) et **objets d'inventaire** au sol : épées, boucliers, armures, potions, livres, clés, nourriture. | Butin, boutiques, émotes |
| **etageres** (LPC Shelves Rework) | **Bibliothèques pleines de livres** et étagères à tiroirs, brunes ou vertes (4×3 cases). | **Bibliothèque**, boutiques |
| **table_bougies** | Longue table avec bougies (3×4 cases). | Temple, banquet, Guilde |
| **bougie_animee** | Bougie, 3 images d'animation. | Temple, chambres, Crypte |
| **horloge** | Horloge comtoise animée (3 images). | Maisons, Guilde |
| **flammes** | Petite flamme animée (4 images, 3 tailles). | Bougies, cheminées, braseros |
| **eau_feu_anime** ([LPC] Animated water and fire) | Puits/trou d'eau animé, poêle à feu animé, bougies et torches animées. | Intérieurs, Crypte |
| **escaliers_bois** ([LPC] Wooden Stairs, Nyom) | Escaliers de bois en 7 teintes, montants et rambardes, ombres ; aperçu d'une pièce à étage. | Maisons à étages, taverne, Guilde |
| **base_modifiee_sharm** (LPC: Modified base tiles) | Format RPG Maker : horloges animées, portes animées, cheminées et feux, intérieur complet (lits, armoires, bibliothèques, tables), escaliers, arbres, tonneaux ; une princesse. | Maisons (à découper) |
| **objets_maison_janna** (Home Objects, CC0) | Commodes, armoires, lits, petites tables. | Chambres |
| **tableaux** (CC0) | Tableaux (ville, île), cadres, espadon empaillé. | Murs des maisons, taverne |
| **tonneaux** (CC0) | Tonneaux ouverts avec contenus (baies, charbon, farine, maïs, pommes de terre, courges, choux), tonneau enneigé. | Marché, réserves, ferme |

## 3. NATURE (`nature/`)

| Pack | Ce qu'il y a de vraiment utile | Utile pour |
|---|---|---|
| **arbres_bluecarrot** ([LPC] Trees) | **5 planches de feuillus** (vert, pâle, brun, orange d'automne, **morts**) : des dizaines d'arbres de 1×2 à 4×4 cases, jeunes et énormes. | **Bois des Murmures**, Valcreux, forêts anciennes |
| **arbres_recolores** ([LPC] Tree Recolors) | Le même grand chêne (7×4 cases) en 11 couleurs : vert, automne, jaune, brun, **bleu**, **cerisier en fleurs**. | Forêts, saisons, forêt sylvane |
| **arbres_fruitiers** ([LPC] Fruit Trees) | Pommiers, poiriers, orangers... à chaque stade (pousse, fleurs, fruits). | Vergers de Valcreux |
| **plantes_repack** | Sapins, cerisiers, cactus, palmier, souches, haies, buissons. | Forêts, désert |
| **fleurs_plantes_champignons** | Fleurs de toutes les couleurs, fougères, herbes hautes, **champignons**, bûches, souches. | Bois des Murmures, chemins |
| **foret_reemax** ([LPC] Forest tiles) | Herbe, mares, **toiles d'araignée**, **terriers**, ruches, souches, ponton, et un aperçu de forêt complète. | Bois des Murmures (repaire d'araignées) |
| **rochers** ([LPC] Rocks) | Des centaines de **rochers**, pierres, stalagmites (gris, brun), avec version **neige**. | Partout, montagnes |
| **montagnes** ([LPC] Mountains) | **Falaises et collines** complètes en plusieurs roches, avec calque **neige** sur tout. | Montagnes korrish, falaises |
| **falaises_evert** | **Falaises** à sommet herbe, terre, sable, neige, avec **entrées de grotte**, échelles. | Vieille Route, entrée de la Crypte |
| **terrains** ([LPC] Terrains) | Énorme jeu de sols : herbe, terre, sable, roche, pavés, eau, lave, neige, glace, avec transitions. | Toutes les cartes |
| **eau_cascades** | **Cascades animées** (4 images) et eau animée translucide. | Rivières, Bois des Murmures |
| **champignon_geant** | Champignon-maison et **champignon monstre** animé. | Forêt, petit ennemi |
| **bambou_rochers** (CC0) | Bambous, rochers de grotte, champignons. ⚠ Fond magenta à enlever par endroits. | Grottes |
| **overworld** ([LPC] Overworld, BenCreating) | **Carte du monde** en petites tuiles (forêts, collines, villes, tours, en herbe/désert/neige) + **bannières animées** (4 images) à composer : 4 formes, 2 couleurs, motifs (chevrons, damier) et symboles (oiseau, œil, cœur, bouclier, crâne, nœud celte). | Carte du monde, **bannières de Hautegarde et de la Guilde** |
| **ruines_jungle**, **ruines_desert** | Ruines modulaires : temples à degrés, murs effondrés, colonnes, escaliers, **glyphes** gravés. | Ruines, Crypte (glyphes ascaloniens), désert |
| **feu_de_camp** | Feu de camp animé, 5 images (2 versions). | Camps, Vieille Route |
| **poissons** ([LPC] Fish) | Poissons qui nagent (4 directions) et mare d'exemple. | Rivières, pêche |

## 4. DONJONS et grottes (`donjons/`)

| Pack | Ce qu'il y a de vraiment utile | Utile pour |
|---|---|---|
| **elements_donjon** ([LPC] Dungeon Elements, Sharm) | Cellule de prison complète : **grilles et portes à barreaux**, lits de paille, tables, **squelette enchaîné**, crânes et os, toiles d'araignée, **chaudron qui bout** (4 images), **feu** (4 images). | **Crypte des Racines**, prisons |
| **caverne_ruines** ([LPC] Cavern and ruin tiles, Reemax) | **Lave et eau animées**, cristaux bleus, **cercles magiques** (pentacle), **2 trônes**, statues, arches de pierre, **cercueil**, rails, coffres ; 3 aperçus de grottes. | Crypte (salle du Système), Mine Chantante |
| **base_assets_lpc** (LPC Base Assets) | Le socle LPC : murs et sols de **donjon**, château, maison, lave, trous, escaliers, cascades ; monstres de base (**chauve-souris, slime, œil, ver, fleur mangeuse**) ; corps de base homme/femme ; **soldat**. | Crypte, partout |
| **tombes** (LPC Grave Markers remix) | Pierres tombales, croix de bois et de pierre, **tombe ouverte**, grande stèle. | Cimetière de Valcreux, Crypte |
| **grottes_sharm**, **entree_grotte**, **escalier_grotte**, **grotte_interieur_evert** | Murs de grotte violacés, **entrées de grotte**, marches taillées, grotte dorée vue de 3/4. | Crypte, Mine Chantante |
| **colonnes_basalte** | Colonnes de basalte (2 palettes). | Grottes profondes |
| **wagonnets_rails** (Xenodora) | **Wagonnets** vides ou pleins d'or (4 directions) et **rails** (droits, virages, croisements). | **Mine Chantante**, Mines Interdites |
| **minerai_forge** ([LPC] Ore and Forge) | Minerais dans la roche (fer, cuivre, or, argent, gemmes), lingots, **fourneau de forge animé**. | Mines, forge korrish |
| **cristal_tournant** (qubodup) | **Cristal qui tourne** (8 images) en 6 couleurs, 2 tailles (16 et 32 px). | Crypte (cocon du Système), trésors |
| **torche_animee** | **Torche murale** animée, 9 images. | Crypte, couloirs |
| **coffres_cles_grille** (ak-blanc) | **Coffres** (ronds, carrés) qui s'ouvrent, **5 clés** de couleur, grande grille-portail. | Crypte (coffres, portes à clé) |

## 5. MONSTRES (`monstres/`, en plus de gobelins/ et loups/ déjà présents)

| Pack | Ce qu'il y a de vraiment utile | Utile pour |
|---|---|---|
| **monstres_lpc** ([LPC] Monsters) | **Slime** (marche + **attaque** + projectile), chauve-souris, abeille, gros ver, œil volant, **fantôme**, fleur mangeuse, roi-citrouille, petit ver, **serpent** : 4 directions, attaques. | Bois des Murmures, Crypte |
| **morts_monstres** | **Animations de mort** de tous les monstres ci-dessus. | Combat |
| **araignees** ([LPC] Spider) | **Araignée** : 11 couleurs, marche, attaque, mort, 4 directions. | Bois des Murmures, Crypte |
| **squelette** ([LPC] Skeleton) | **Squelette** planche ULPC complète (marche, épée, lance, arc, sort, mort). | **Crypte** |
| **zombie** ([LPC] Zombie) | Zombie ULPC complet + calques de blessures (œil, bras, cerveau, côtes). | Crypte, cimetière |
| **chauve_souris** (Evert) | Chauve-souris complète (vol 4 directions). | Crypte, grottes |
| **sanglier** (LPC Wild Boar) | **Sanglier** (marche, charge, mort) + armures de sanglier de guerre (casque, barde, pointes). | Bois des Murmures |
| **betes_sauvages** (tapatilorenzo) | **Ours** (brun, noir, polaire), **cerfs et biches**, **renards** (bois, arctique), lions, souris, **rat géant**, chien shiba, **homme-champignon**, requin ; ombres à part ; **pièges muraux animés** (feu, poison). ⚠ Cases vides en magenta. | Forêts, montagnes, Crypte (rats, pièges) |
| **rat_chat_chien** (Reemax) | Rat, chats (blanc, noir), chien, avec portraits. | Caves, villes |
| **golem**, **golem_blanc** | **Golem de pierre** (marche, attaque, mort) ; version blanche. | Boss de la Crypte ou de la Mine |
| **treant** (Tuomo Untinen) | **Treant** 32×60 px (marche, attaque, mort, 4 directions) + portrait. | Bois des Murmures (mini-boss) |
| **gobelin_complet** ([LPC] Goblin Full Sheet) | Gobelin en **calques** (corps, jupe, cuirasse, armure, épaulières, 2 casques, queue de cheval, épée, lance, griffe) extraits du PSD. ⚠ Grille d'environ 65 px, pas 64. | Gobelins variés |
| **loup_garou** (LPC Wolfman) | Hommes et femmes-loups, 6 couleurs, toutes les animations ULPC. | Vargs, ennemis de nuit |
| **homme_sanglier** (LPC Boarman) | Homme-sanglier, toutes les animations. | Brigands bestiaux |
| **minotaure** (AntumDeluge) | Minotaure bleu ou rouge, 4 directions. | **Boss** (arène, Mine) |
| **arachne** | Femme-araignée, 4 directions. | **Boss** du repaire d'araignées |
| **dragon_rouge** (ZaPaper) | **Dragon** volant (4 directions, attaque, coup reçu), grand format. | Boss de fin de région |
| **diablotin**, **diablotin2** ([LPC] Imp) | Diablotins rouges, bleus, verts : marche, attaque (fourche, épée, bouclier), mort. | Marais, démons |
| **homme_grenouille** (Evert) | Homme-grenouille (+ version couronnée = roi). | **Marais violets** |
| **mille_pattes** | Mille-pattes géant (4 directions). | Grottes, marais |
| **scarabee** | Scarabée géant. ⚠ Fond magenta. | Grottes |
| **ennemi_volant_1h** | Petit démon volant. ⚠ Fond magenta. | Crypte |
| **dix_ennemis** (Redshrike) | 10 petits monstres non animés (araignée, guêpe, serpent, gobelin, slime...). | Icônes de bestiaire |
| **serpent** | Petit serpent cyan (4 images). | Forêt |

## 6. PNJ (`pnj/`)

| Pack | Ce qu'il y a de vraiment utile | Utile pour |
|---|---|---|
| **ulpc_complements** (générateur Universal LPC) | **1 767 calques** au même format que le créateur du jeu (walk, slash, hurt ; corps homme et femme) : **armure de plaques**, armure de légionnaire, gantelets, jambières, solerets, épaulières ; **15 casques** (armet, bascinet, chapel de fer, nasal, heaume, barbute, normand, spangenhelm, morion...) et plumets ; **tabard** de garde ; vestes ; **robes** (10 couleurs) et ceinture de robe (prêtres, mages) ; **robes de dames** (corsage, écharpe, fendue), surjupe ; tabliers ; capes à liseré ; **couronne, diadème**, chapeaux de mage ; amulette en croix ; **têtes et nez de vieillards**, grandes barbes ; hotte, carquois. | **Gardes de Hautegarde**, prêtres du temple, nobles, vieux villageois, foule variée |
| **personnages_wulax** ([LPC] Medieval fantasy character sprites) | Calques classiques : armure de plaques, cotte de mailles, cuir, robes de moine, chapeaux, cheveux, **squelette**, armes (épée longue, bouclier) ; animations walk, slash, thrust, spellcast, shoot, hurt. | Gardes, moines, soldats |
| **elfes_noirs** (Nila122) | Elfes à peau grise, homme et femme, toutes les animations, avec oreilles. | Sylvans (recolorés), PNJ étrangers |
| **chevaux** (AntumDeluge) | **Chevaux** (brun, blanc), **licorne**, **pégase**, 4 directions. | Écuries, routes, Hautegarde |
| (voir aussi) **gremio_cazador**, **taverne** | Héros de guilde, bandit, vampire ; **musiciens** de taverne. | Guilde, taverne |

## 7. ANIMAUX (ajouts dans `animaux/`)

| Pack | Contenu | Utile pour |
|---|---|---|
| **cochons** (Pigs Rework) | Cochon, porcelet, sanglier, 4 directions. | Ferme de Valcreux |
| **belier** (Evert) | Bélier qui marche et qui broute. | Ferme |
| **lapin** (Redshrike) | Lapin (marche, saut). | Prés, forêt |
| **poule_antum** (LPC Chicken Rework) | Poule retouchée, 4 directions. | Ferme |
| **betail_brooss** (Livestock) | Vache et mouton en 32 px, non animés (petit style). | Décor lointain |

---

## Ce qui manque encore

- **Coq** et **canards** : aucun en style LPC (le seul canard libre trouvé est un dessin de profil, hors style : pas gardé). Coq = poule teintée (déjà fait par le jeu).
- **Pièges de donjon** (piques qui sortent du sol, dalles, flèches) : rien en LPC, à part les petits pièges muraux de `betes_sauvages`. Le pack « Animated traps and obstacles » était en style dessin animé : supprimé. **Leviers** et **autels** : seulement le cercle magique et les trônes de `caverne_ruines`.
- **Toiles d'araignée** et **sarcophages** en nombre : quelques-uns seulement (elements_donjon, foret_reemax, caverne_ruines).
- **Temple / cathédrale médiévale** dédiée : à assembler (Castle Mega-Pack pour les vitraux et rosaces + architecture grecque + table à bougies).
- **Boss géant** en vue de dessus (lich, roi-squelette) : seulement dragon, minotaure, arachne, golem, treant.
- **Foule toute faite** : il faut composer les PNJ avec les calques ULPC (le jeu sait le faire avec le créateur).
- **Marais violets** et **maisons sur pilotis** : rien de dédié (recolorer l'eau et les pontons).
