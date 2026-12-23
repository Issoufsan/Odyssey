# Évaluation joueur des bacs à sable (23/12/2026)

Tous les 7 bacs à sable ont été joués avec le robot (`outils\jouer.bat`), images regardées et `son.mp3` écoutés.

## Bilan par bac à sable

- **Combat (`F4`, `bac_combat`) — 7/10**
  - *Marche* : détection et poursuite de la gelée (`planche_01.jpg` img 7), transition musicale + son de rencontre (`son.mp3` 00:09), interface de tour par tour lisible (`04_fin_combat.png`), coups d'épée et poison sonores et clairs (`son.mp3` 00:15, 00:17).
  - *Ne marche pas / à améliorer* : héros à mains nues lors d'un « Coup d'épée », sol du combat très répétitif (motifs rouges/jaunes en grille), boîte d'aide qui recouvre les hautes herbes à l'arrivée.
- **Compagnons (`F8`, `bac_compagnons`) — 6,5/10**
  - *Marche* : Lysa et Sept suivent le héros et contournent proprement l'arbre et la clôture (`planche_01.jpg`), menu de dialogue de Lysa complet (`02_dialogue_lysa.png`).
  - *Ne marche pas / à améliorer* : la fenêtre « Donner à Lysa : choisis un objet » chevauche le HUD « Compagnons » en haut à droite (`03_apres_choix.png`), les 3 personnages sont empilés au départ (`01_arrivee.png`), le sac vide n'affiche aucun texte explicatif.
- **Pousser et porter (`F6`, `bac_pousser`) — 7/10**
  - *Marche* : poussée de caisse fluide avec animation des deux bras et ombre qui suit la caisse (`01_pousser_caisse.png`), mare, pierre à rune et maison bien visibles.
  - *Ne marche pas / à améliorer* : les caisses ressemblent à des petits bancs de face, l'ombre de la maison forme un grand triangle noir très dur à gauche (`03_haut.png`), un gros rocher flotte au milieu de la mare (`03_porter_objet.png`).
- **Boutique (`F7`, `bac_boutique`) — 7,5/10**
  - *Marche* : étal très joli, dialogue avec la marchande et fenêtre d'achat/vente claire et bien structurée (`02_boutique.png`, `03_apres_achat.png`), compteur de pièces lisible, quête de Maëlle signalée par un « ! ».
  - *Ne marche pas / à améliorer* : la fenêtre de boutique chevauche la pilule d'aide repliée en haut à gauche (`03_apres_achat.png`), le titre de zone chevauche le haut de l'étal à l'arrivée (`01_arrivee.png`).
- **Principal (`F3`, `bac_principal`) — 7/10**
  - *Marche* : zone riche (maisons, pont, rivière infranchissable, coffres, bibliothèque, animaux, PNJ), bruits de pas différenciés terre/herbe et eau du ruisseau (`son.mp3`), ombres qui évoluent avec `F12`.
  - *Ne marche pas / à améliorer* : le chat endormi (`Z`) miaule quand on passe près de lui tout en restant endormi (`04_herbes.png`, `son.mp3` 00:11), titre de zone posé sur les toits/portes des maisons (`01_arrivee.png`).
- **Intérieur (`F9`, `bac_interieur`) — 6,5/10**
  - *Marche* : ambiance chaleureuse (parquet, murs de brique, lumière centrale, musique médiévale et pas sur bois dans `son.mp3` 00:04).
  - *Ne marche pas / à améliorer* : pièce très vide (juste un comptoir, une bibliothèque et un lit sur un grand parquet nu), pas de porte dessinée à la sortie (seulement 2 planches), le titre chevauche le mur du fond (`01_arrivee.png`).
- **Faim (`F5`, `bac_faim`) — 6/10**
  - *Marche* : les deux jauges de faim (Héros et Sept) baissent bien avec `F12` (`02_vivres.png` 98/100 → `03_faim_baisse.png` 50/100 et 56/100), le feu de camp et la disposition avec Sept sont clairs.
  - *Ne marche pas / à améliorer* : le guide `docs/zones_de_test.md` indique `M` pour manger alors que `M` ouvre la Carte du monde (`04_manger.png`), et cette carte affiche « Valcreux · Tu es ici » alors qu'on est dans le bac faim.

---

## Les 15 points retenus (du plus grave au moins grave)

1. 🔴 **Faim (`bac_faim`) — Touche `M` trompeuse dans le guide vs jeu**
   - *Vu* : dans `04_manger.png`, appuyer sur `M` ouvre la carte du monde (« M ou Tab : fermer ») au lieu de manger.
   - *Cause* : `jeu/essai/bac_a_sable_faim.gd:138` utilise `KEY_N`, tandis que `docs/zones_de_test.md:253` indique `M`.
   - *Correction* : mettre à jour `docs/zones_de_test.md` pour indiquer `N` (ou lier une touche dédiée non conflictuelle).

2. 🔴 **Compagnons (`bac_compagnons`) — Chevauchement fenêtre « Donner » et HUD**
   - *Vu* : dans `03_apres_choix.png`, le bord droit de la fenêtre « Donner à Lysa : choisis un objet » recouvre le cadre « Compagnons » en haut à droite (`Jin : attend`, `Lien (Lysa) : Inconnu`).
   - *Correction* : masquer ou décaler le HUD Compagnons quand une fenêtre modale d'inventaire/don est ouverte.

3. 🟠 **Faim (`bac_faim`) — Carte du monde fausse dans un bac à sable**
   - *Vu* : dans `04_manger.png`, la carte affiche « Valcreux · Tu es ici » avec le curseur sur Valcreux alors qu'on joue dans `bac_faim`.
   - *Correction* : masquer le marqueur « Tu es ici » ou afficher « Zone d'essai » hors des cartes du monde.

4. 🟠 **Combat (`bac_combat`) — Héros à mains nues pour « Coup d'épée »**
   - *Vu* : dans `04_fin_combat.png`, l'attaque sélectionnée s'appelle `Coup d'épée` mais le sprite du héros est en garde à mains nues sans épée.
   - *Cause* : `jeu/combat/combattant_visuel.gd:111-123` (animation `slash` sans arme visible si aucune arme équipée/affichée).
   - *Correction* : afficher une épée de base dans l'animation d'attaque ou nommer l'attaque selon l'arme équipée.

5. 🟠 **Compagnons (`bac_compagnons`) — Personnages empilés au spawn**
   - *Vu* : dans `01_arrivee.png`, le héros, Lysa et Sept apparaissent exactement sur la même colonne verticale, collés l'un sur l'autre.
   - *Correction* : décaler les positions de départ des compagnons de 1 à 2 cases derrière/à côté du héros.

6. 🟠 **Tous les bacs — Boîte d'aide et titre qui recouvrent le décor**
   - *Vu* : dans `bac_combat/01_arrivee.png` et `bac_boutique/planche_01.jpg` img 2, la grande boîte d'aide recouvre les hautes herbes ou le terrain, et le titre centré chevauche les toits/étals (`bac_principal/01_arrivee.png`).
   - *Correction* : placer le titre dans un bandeau discret en haut sans chevaucher les décors, et plier l'aide par défaut ou la compacter.

7. 🟠 **Boutique (`bac_boutique`) — Fenêtre de boutique chevauche la pilule d'aide**
   - *Vu* : dans `03_apres_achat.png`, la fenêtre « Échoppe d'essai · acheter » recouvre la pilule « Bac à sable... · H : aide » en haut à gauche.
   - *Correction* : masquer la pilule d'aide pendant qu'une boutique ou un menu plein écran est ouvert.

8. 🟠 **Compagnons (`bac_compagnons`) — Fenêtre « Donner » vide peu parlante**
   - *Vu* : dans `03_apres_choix.png`, quand le sac est vide, on voit 10 cases vides et un grand panneau noir muet sans message.
   - *Correction* : afficher « Ton sac est vide » dans le panneau de droite lorsqu'aucun objet n'est disponible.

9. 🟠 **Combat (`bac_combat`) — Indication de touches incohérente**
   - *Vu* : dans `04_fin_combat.png`, l'aide en bas à droite dit `E : ouvrir`, alors que `Entrée` ouvre et valide aussi (et que le robot/clavier utilise les deux).
   - *Correction* : mentionner `E / Entrée : valider` pour que le joueur ne cherche pas.

10. 🟠 **Combat (`bac_combat`) — Arène de combat au sol très répétitif**
    - *Vu* : dans `02_combat.png` et `04_fin_combat.png`, la bande d'herbe fleurie répète exactement le même motif rouge/jaune en grille, ce qui fait plat comparé à Chrono Trigger ou Sea of Stars.
    - *Correction* : varier les tuiles d'herbe et de fleurs sur 3–4 variantes pour casser la grille.

11. 🟠 **Intérieur (`bac_interieur`) — Pièce trop vide et sortie sans porte**
    - *Vu* : dans `01_arrivee.png`, la pièce n'a ni tapis, ni table, ni fenêtre, ni chambranle de porte en bas (juste 2 planches qui dépassent).
    - *Correction* : ajouter un tapis, une table/chaise et un cadre de porte visible en bas.

12. 🟠 **Principal (`bac_principal`) — Chat endormi qui miaule**
    - *Vu* : dans `04_herbes.png`, le chat affiche `Z` (endormi) tout en jouant `cat_mewfood.wav` (`son.mp3` 00:11) quand on approche.
    - *Correction* : ne pas déclencher le miaulement quand l'animal dort (ou le réveiller brièvement).

13. 🟢 **Pousser (`bac_pousser`) — Caisses ressemblant à des bancs et rocher dans l'eau**
    - *Vu* : dans `01_pousser_caisse.png`, les caisses poussables ont une silhouette de petit banc de face ; dans `03_porter_objet.png`, un gros rocher est posé au milieu de la mare.
    - *Correction* : utiliser un sprite de caisse fermée bien distinct d'un banc.

14. 🟢 **Pousser (`bac_pousser`) — Ombre de maison très tranchée**
    - *Vu* : dans `03_haut.png`, l'ombre de la maison forme un grand triangle sombre uniforme à gauche, plus dur que les ombres douces des arbres.
    - *Correction* : adoucir l'opacité de l'ombre portée des bâtiments.

15. 🟢 **Audio général (`son.mp3`) — Bonne base, bruits de pas variés, mais ambiance calme**
    - *Entendu* : `Dirt Walk 1..5`, `FootstepGrass01..06`, `footstep00/04` (bois) et les musiques fonctionnent proprement sans saturation ; en revanche, aucun son d'interface quand la boutique ou le dialogue s'ouvre dans `bac_boutique` (`journal.txt`).
    - *Correction* : ajouter un léger son d'ouverture/fermeture sur les fenêtres de dialogue et d'échoppe.

---

## Note globale sur 10 : **6,8 / 10**
Les mécaniques fondamentales (combat au tour par tour, suivi de compagnon avec contournement, poussée de caisse avec ombre dynamique, boutique lisible, jauge de faim, bruits de pas par surface) sont déjà solides et agréables. Il manque surtout de la finition d'interface (chevauchements HUD/fenêtres, messages quand c'est vide) et de la cohérence visuelle/direction artistique (sol de combat répétitif, intérieur nu, arme visible en combat).

## Les 3 choses à changer d'abord
1. **Corriger les chevauchements d'interface** : masquer le HUD Compagnons et la pilule d'aide dès qu'une fenêtre modale (Donner, Boutique, Dialogue) est ouverte.
2. **Aligner la touche Faim (`N` vs `M`) et la Carte** : corriger `docs/zones_de_test.md` (ou la touche) et ne pas afficher « Valcreux · Tu es ici » dans les bacs à sable.
3. **Polir le visuel du combat et des intérieurs** : afficher une arme lors du « Coup d'épée », casser la répétition du sol de combat et meubler `bac_interieur`.
