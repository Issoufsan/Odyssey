# Odyssey : guide du projet

Jeu 2D en pixel art, vue de dessus, déplacement case par case, combats au tour par tour.
Univers médiéval-fantastique. Fait avec **Godot 4.7** (langage : GDScript, très proche de Python).

---

## 1. Structure des dossiers

```
Odyssey/
├── project.godot      → la configuration du projet (Godot l'ouvre en premier)
├── LISEZMOI.md        → ce fichier
│
├── assets/            → TOUT ce qui vient de l'extérieur (c'est TON domaine)
│   ├── graphismes/    → les packs d'images : personnages, décors, objets
│   ├── sons/          → bruitages (pas, coups, sorts...)
│   ├── musiques/      → musiques de fond
│   └── polices/       → polices d'écriture (texte des dialogues)
│
├── jeu/               → TOUT ce qu'on fabrique (le code + les scènes)
│   ├── joueur/        → le personnage qu'on contrôle
│   ├── pnj/           → les personnages non-joueurs (villageois, marchands...)
│   ├── cartes/        → les lieux : le village, les maisons, la forêt...
│   ├── interface/     → ce qui s'affiche à l'écran : dialogues, menus, inventaire
│   ├── combat/        → l'écran de combat au tour par tour
│   └── systemes/      → les "cerveaux" globaux : quêtes, inventaire, sauvegarde
│
└── donnees/           → le contenu du jeu en texte simple (fichiers JSON) :
                         dialogues, quêtes, objets, sorts, ennemis
```

**Le principe** : chaque élément du jeu a son dossier, et dans ce dossier on trouve
sa **scène** (`.tscn`, ce qu'on voit) et son **script** (`.gd`, le code qui le fait agir).
Exemple : `jeu/joueur/joueur.tscn` + `jeu/joueur/joueur.gd`.

Le dossier `donnees/` permet d'ajouter une quête ou un dialogue **sans toucher au code** :
on écrit juste du texte.

> Les fichiers `.gitkeep` servent seulement à garder les dossiers vides. On peut les ignorer.

### Rangement des graphismes : par TYPE, pas par ville
```
assets/graphismes/lpc/
├── personnages/   héros et PNJ (un dossier par personnage)
├── animaux/  monstres/  objets/  effets/
├── decors/        terrain : herbe, eau, arbres (atlas de base)
├── batiments/     chaumières, toits, murs, portes et fenêtres, enseignes, ville, désert
├── interieurs/    sols, meubles, décorations, château, cheminée
├── metiers/       forgeron, tailleur, menuisier, alchimiste
└── divers/        ferme, animations de magie, éléments d'interface
```
Une même image (un toit, un arbre) sert dans **plusieurs villes** : on la stocke **une seule fois**.
Ce sont les **cartes** qui sont rangées par lieu : `jeu/cartes/village/`, `jeu/cartes/capitale/`...
Seul un élément **unique à une ville** (une statue célèbre, un château particulier) irait dans
`assets/graphismes/uniques/nom_de_la_ville/`.

---

## 2. Réglages du projet (`project.godot`)

| Réglage | Valeur | Pourquoi |
|---|---|---|
| `viewport_width / height` | 640 × 360 | Taille "réelle" de l'image du jeu, en pixels. Avec des cases de 32 px, on voit 20 × 11 cases. |
| `window_width / height_override` | 1280 × 720 | Taille de la fenêtre sur l'écran : l'image est agrandie ×2. |
| `stretch/mode = viewport` | | On dessine en petit, puis Godot agrandit l'image entière : c'est ce qui donne l'effet "pixel art". |
| `scale_mode = integer` | | Agrandissement par nombre entier (×2, ×3...) : les pixels restent bien carrés, jamais déformés. |
| `default_texture_filter = 0` | Nearest | Pas de flou quand on agrandit les images : pixels nets. Indispensable en pixel art. |
| `rendering_method = gl_compatibility` | | Moteur d'affichage le plus léger : marche sur presque tous les PC. |

> Pack choisi : **LPC**, avec des cases de 32 px. À l'écran, on voit 20 × 11 cases.

---

## 3. Étapes du projet (le village)

1. **Déplacement** : le perso marche case par case, avec animations, collisions et caméra.
2. **Interactions** : parler aux PNJ, examiner les objets (boîte de dialogue).
3. **Quêtes et inventaire** : missions principales, secondaires, cachées, récompenses.
4. **Combat** : écran au tour par tour, attaques et magie.
5. **Le monde vivant** : sauvegarde, menus, jour/nuit, routines des PNJ.
6. **Finitions**, puis on agrandit le monde.

Chaque étape sera expliquée ici, et chaque ligne de code sera commentée.

---

## 4. Étape 1 : le déplacement ✅

### Ce qui a été fait
- Le héros marche **case par case** avec les flèches ou **Z Q S D**.
- Il est **animé** : 4 directions, marche fluide, debout quand on lâche la touche.
- Il est **bloqué** par l'eau, les troncs d'arbres et les bords de la carte.
- Il passe **derrière** le feuillage des arbres.
- La **caméra** le suit sans jamais sortir de la carte.

### Les fichiers
| Fichier | Rôle |
|---|---|
| `jeu/systemes/controles.gd` | Définit les touches (haut, bas, gauche, droite). Il est chargé automatiquement au lancement. |
| `jeu/joueur/joueur.tscn` | La scène du héros : son dessin (`Apparence`) et sa caméra. |
| `jeu/joueur/joueur.gd` | Le déplacement case par case, les collisions et les limites de la caméra. |
| `jeu/joueur/apparence.gd` | Empile les calques LPC (corps, vêtements, cheveux...) et anime la marche. Il resservira pour les PNJ. |
| `jeu/pnj/pnj.tscn` + `pnj.gd` | Un PNJ : il se tient sur sa case, regarde dans une direction et bloque le passage. Son dossier LPC et sa direction se règlent dans l'inspecteur. |
| `jeu/cartes/village.tscn` | Le village : 5 maisons, un chemin, un étang, des arbres et un PNJ. C'est la scène lancée au démarrage. |
| `jeu/cartes/tuiles_village.tres` | Le jeu de tuiles : les deux atlas LPC découpés en cases de 32 px. |

### Comment marche le déplacement (résumé)
1. À chaque image, si le héros ne bouge pas déjà, on regarde quelle touche est appuyée.
2. On calcule la **case devant lui**.
3. Si cette case est **libre** (dans la carte, et sans rien sur le calque `Obstacles`), il **glisse** jusqu'à elle en 0,22 s, en jouant l'animation de marche.
4. Sinon, il se tourne simplement vers l'obstacle.

> **Pas de diagonale** : c'est voulu. Sur une grille, comme dans les anciens Pokémon, on avance d'une case à la fois en haut, en bas, à gauche ou à droite. Les persos LPC n'ont d'ailleurs que 4 directions d'animation.

### Les 5 calques de la carte
La carte est faite de couches de tuiles posées les unes sur les autres :

| Calque | Contient | Effet sur le héros |
|---|---|---|
| `Sol` | Herbe, fleurs | Aucun. Il fixe aussi la **taille de la carte**. |
| `Chemin` | Terre | Aucun (décor posé sur le sol). |
| `Obstacles` | Eau, troncs, murs et toits des maisons | **Bloque** le héros. |
| `Details` | Portes, fenêtres, cheminées | Aucun : c'est de la décoration posée sur les murs. |
| `Dessus` | Feuillage des arbres | Dessiné **par-dessus** le héros : il passe derrière. |

### Ajouter un PNJ
1. Dans `village.tscn`, fais glisser `jeu/pnj/pnj.tscn` sur la carte.
2. Dans l'inspecteur, choisis son **Dossier Personnage** (`.../pnj/nom/standard`) et sa **Direction Regard**.
3. Place-le bien au milieu d'une case.

### Peindre le village toi-même
1. Ouvre `jeu/cartes/village.tscn` dans Godot.
2. Clique sur un calque à gauche (par exemple `Obstacles`).
3. En bas, ouvre l'onglet **TileMap**, choisis une tuile dans l'atlas et peins sur la carte.
4. Choisis le calque selon l'effet voulu : un mur va dans `Obstacles`, un toit dans `Dessus`.

### Réglages faciles à changer
- **Vitesse de marche** : `DUREE_PAS` dans `joueur.gd` (plus petit = plus rapide).
- **Vitesse de l'animation** : `VITESSE_ANIMATION` dans `apparence.gd`.
- **Changer de perso** : dans la scène du héros, sélectionne `Apparence` et change le dossier dans l'inspecteur.

---

## Nouveautés : menus, combat, sac, météo, voyages

### Les touches
- **Flèches / ZQSD** : marcher · **E** : parler, examiner, valider · **I ou Tab** : le sac · **Échap** : pause (ou retour)

### Les nouveaux fichiers (et à quoi ils servent)
| Fichier | Rôle |
|---|---|
| `jeu/interface/menu_principal.gd` (+ `.tscn`) | Le menu de lancement : titre animé, fond du village qui défile, lucioles, crédits. |
| `jeu/interface/ecran_parametres.gd` | L'écran des paramètres (taille des textes, contour, volume, vitesse du texte, tremblements, météo, bavardages, plein écran). |
| `jeu/systemes/parametres.gd` | Garde les réglages dans un fichier et les applique partout. |
| `jeu/interface/menu_pause.gd` | Le menu pause (Échap). |
| `jeu/systemes/voyage.gd` | Change de carte avec un écran de chargement amusant (astuces, héros poursuivi par un gobelin...). |
| `jeu/monde/sortie.gd` | Une sortie de carte : demande « Veux-tu y aller ? ». |
| `jeu/monde/rencontre.gd` | Des ennemis posés sur la carte (péage des gobelins, loups) : on appuie sur E pour les affronter. |
| `jeu/combat/combat.gd` | Le combat au tour par tour : menus, attaques, effets, victoire / défaite. |
| `jeu/combat/combattant.gd` | Un personnage du combat et ses animations. |
| `jeu/systemes/heros.gd` | La vie (5 cœurs), l'argent, les 2 armes et les 4 objets du héros. |
| `jeu/interface/hud.gd` | Les cœurs, les pièces, l'heure et la météo en haut à droite. |
| `jeu/interface/inventaire.gd` | L'écran du sac. |
| `jeu/systemes/meteo.gd` | Le temps qui change : soleil, nuages, pluie, orage, brouillard. |
| `jeu/joueur/camera_jeu.gd` | Les effets de caméra : regarde devant, zoom pendant les dialogues, tremblements. |
| `donnees/tableaux/` (13 tableaux) | Objets, armes, attaques, ennemis, butin, réglages du jeu, météo, villageois et horaires, lieux, astuces. À ouvrir dans Excel / LibreOffice ; le jeu les lit à chaque lancement. Mode d'emploi : `COMMENT_MODIFIER.txt`. |


### Changer facilement
- Les stats des armes, attaques et objets : les tableaux de `donnees/tableaux/` (voir `COMMENT_MODIFIER.txt`).
- La vie, les attaques et le butin des ennemis, les règles du jeu, la météo, les horaires des villageois : aussi dans `donnees/tableaux/`.

## 5. Crédits

Les auteurs sont listés dans `assets/CREDITS.txt`, et dans les dossiers `credits` de chaque perso.
