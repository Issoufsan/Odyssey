# Le robot joueur (23/12)
Il lance le **vrai jeu** (depuis le menu), appuie sur de vraies touches, bouge la souris, et filme l'image et le son. Les vraies sauvegardes ne sont jamais utilisées.

`outils\jouer.bat <partie>` joue `outils/robot/parties/<partie>.txt`. Résultat dans `captures/robot/<partie>/` :
- `planche_01.jpg`… : une image par seconde, 12 par planche (3 colonnes, 4 lignes, de gauche à droite) ;
- `01_xxx.png` : les photos demandées, en grand ; `son.mp3` : ce qu'on entend ; `film.avi` : le film ;
- `journal.txt` : chaque ordre et chaque son, avec sa seconde ; `sortie.txt` : les erreurs du jeu.

**Une partie = 60 secondes au plus** (en faire plusieurs, avec des noms différents ; 3 en même temps au plus).

| Ordre | Effet |
|---|---|
| `attendre 2` | attend 2 secondes |
| `touche Enter 3` | appuie 3 fois (noms de Godot : Enter, Escape, Up, Down, Left, Right, Tab, E, I, F1 à F12 ; `Carre` = ²) |
| `tenir Right 1.5` | garde la touche appuyée (marcher) |
| `action interagir` | une action du projet |
| `souris 50 30`, `clic 50 30` | en % de la fenêtre (largeur, hauteur) |
| `cliquer Nouvelle partie` | clique sur le bouton visible qui porte ce texte |
| `molette bas 3` | la molette |
| `ecrire aller bac scenes` | tape du texte |
| `dialogues 40` | avance les dialogues pendant 40 s |
| `photo 01_nom` | une photo en grand |
| `fenetre 1920 1080` | change la taille de la fenêtre |
| `# texte` | remarque |
