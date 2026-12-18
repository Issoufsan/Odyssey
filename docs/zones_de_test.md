# Guide de test des zones — Odyssey

Source unique (écrite par Gemini le 09/12, relue par Claude) : `python outils/fabriquer_equipe.py` la recopie dans « Comment tester » des cartes du tableau (le fichier `rapports/<prénom>.md` ne montre plus que la liste des zones, 10/12 : trop de texte au-dessus de l'endroit où écrire).
Dans les bacs à sable, appuie sur `H` pour plier ou déplier l'aide en haut à gauche, et sur `²` pour ouvrir le terminal.

## Le vrai jeu : Valcreux
**Y aller :** `F1` (ou `²` puis `aller valcreux`).

**À faire :**

1. Marche vers le nord-ouest jusqu'au ruisseau et traverse le pont de bois.
2. Va vers la place centrale (le puits) et parle à plusieurs villageois avec `E`.
3. Entre dans les maisons ouvertes (Boulangerie, Auberge, Chapelle, Forge, Échoppe, Chez Maître Aldren) avec `E` devant la porte.
4. Appuie sur `F12` plusieurs fois pour avancer de 2 heures à chaque appui et observer le village le soir.
5. Sors par le nord (La Lisière), l'est (La Vieille Route) ou le sud (Champs et moulin).

**Tu dois voir :** Les villageois changent d'activité selon l'heure, les lampadaires s'allument la nuit, les maisons ouvertes chargent leur intérieur et la sortie ramène vers la bonne zone.

**C'est un bug si :** Un PNJ reste bloqué dans un mur ou un arbre ; tu marches sur l'eau hors du pont ; une porte ouverte ne fonctionne pas avec `E`.

## Combat
**Y aller :** `F4` (ou `F2` puis sortie sud-ouest, ou `²` puis `aller bac combat`).

**À faire :**

1. Marche dans les hautes herbes en haut à gauche pour déclencher un combat au hasard.
2. Approche un monstre visible par derrière et appuie sur `E` (ou touche-le) pour prendre l'avantage.
3. Observe de loin, puis approche : les deux loups (en bas à gauche) attaquent ensemble ; le gobelin seul (au milieu) court prévenir les autres, essaie de le rattraper avant.
4. Cache-toi dans les herbes du milieu pendant qu'un monstre te poursuit.
5. Essaie de fuir un combat, puis appuie sur `C` pour vérifier la fenêtre du Système.
6. Bats un monstre, puis appuie 3 fois sur `F12` (+6 heures) pour voir s'il réapparaît.
7. La nuit (`F12`), cherche le chef gobelin en bas de la carte. Avec un héros de niveau 4 ou plus, la gelée s'enfuit.

**Tu dois voir :** L'attaque par derrière te fait jouer en premier ; pris de face ou dans le dos, l'ennemi commence ; après une fuite, tes PV restent tels quels ; après 6 heures, les monstres battus reviennent ; un monstre qui te poursuit te perd dans les herbes ; des alliés tout proches rejoignent le combat (3 ennemis au plus).

**C'est un bug si :** L'écran de combat reste bloqué ; tes PV remontent tout seuls après une fuite ; les touches d'attaque ou de fuite ne répondent pas.

## Dialogues
**Y aller :** `F5` (ou `²` puis `aller bac dialogues`).

**À faire :**

1. Parle à Pell (`E`) et choisis une réponse avec les flèches puis `E` (ou à la souris).
2. Parle à Dame Horace (`E`), puis tape `²` puis `essai 1` (moment suivant) et reparle-lui ; fais pareil avec `²` puis `essai 2` (pluie).
3. Parle à Nella (`E`), puis monte son affinité avec `²` puis `essai 3` jusqu'au palier « Ami » et reparle-lui.
4. Ouvre le journal avec `J`, va dans l'onglet « Liens » (`→` deux fois) et vérifie les paliers.
5. Tape `²` puis `essai 4` pour tout réinitialiser.

**Tu dois voir :** La barre rapide (cases 1 à 4) se cache pendant les dialogues puis revient ; Pell affiche ♥ ou 💢 selon ton choix ; Dame Horace change de texte selon l'heure et la pluie ; Nella débloque une confidence au palier Ami.

**C'est un bug si :** La barre rapide cache le texte du dialogue ; les choix ne se valident pas avec `E` ; le palier dans l'onglet « Liens » ne change pas.

## Bac à sable principal
**Y aller :** `F3` (ou `F2` puis sortie est, ou `²` puis `aller bac principal`).

**À faire :**

1. Traverse le pont au-dessus du ruisseau, puis va dans les hautes herbes en bas à droite.
2. Ramasse les objets brillants au sol avec `E`, puis ouvre les coffres et la bibliothèque (`E`).
3. Approche-toi de l'enclos des poules au nord, du chat au sud et des moineaux au sud-ouest.
4. Entre dans l'arène en haut à droite et parle à un mannequin (`E`) pour lancer un combat.
5. Appuie sur `F12` pour voir les ombres des arbres et du puits tourner avec l'heure.

**Tu dois voir :** Les hautes herbes s'écartent quand tu marches dedans ; les moineaux s'envolent quand tu approches ; les objets ramassés disparaissent et vont dans le sac (`I` ou `Tab`) ; la bibliothèque permet de lire des livres.

**C'est un bug si :** Un objet ramassé reste par terre ; tu ne peux pas traverser le pont ; une ombre est coupée ou absente sur un grand décor.

## Pousser / porter
**Y aller :** `F2` puis sortie ouest-sud-ouest (ou `²` puis `aller bac pousser`).

**À faire :**

1. Marche contre une caisse libre pour la pousser case par case, puis essaie de pousser celle contre le mur et celle au bord de la mare.
2. Place-toi face à une caisse, appuie sur `F` pour l'agripper, recule pour la tirer, puis appuie sur `F` pour la lâcher.
3. Pousse la caisse de droite sur le bouton au sol pour ouvrir la barrière de l'enclos et ramasser la pomme.
4. Soulève le seau ou un sac avec `E`, marche en le portant, puis essaie de parler à Aude (`E`) ou d'entrer dans la remise.
5. Pose l'objet avec `E`, puis essaie de soulever le gros rocher (`E`) et appuie sur `R` pour tout remettre en place.

**Tu dois voir :** La caisse est bloquée devant le mur et la mare ; son ombre la suit ; le bouton ouvre l'enclos ; en portant un objet, tu marches plus lentement, tes deux bras sont levés et le jeu refuse de parler ou d'entrer.

**C'est un bug si :** L'ombre reste sur l'ancienne case quand tu pousses la caisse ; le héros affiche « 4 mains » en portant un objet ; la caisse passe dans l'eau.

## Compagnons
**Y aller :** `F2` puis sortie est-nord-est (ou `²` puis `aller bac compagnons`).

**À faire :**

1. Marche le long de la rue et contourne la clôture au milieu : observe Lysa derrière toi.
2. Appuie sur `E` devant Lysa et choisis « Attends ici », éloigne-toi, puis reviens lui dire « Suis-moi ».
3. Ouvre le coffre aux cadeaux (`E`) ou tape `²` puis `essai 2`, puis parle à Lysa (`E`) et choisis « Donner un objet » (teste une pomme puis un fromage).
4. Tape `²` puis `essai 1` pour éloigner Lysa et vérifier son rappel, puis `²` puis `essai 3` pour voir sa barre de vie changer.
5. Appuie sur `R` pour tout réinitialiser.

**Tu dois voir :** Lysa te suit à 2 ou 3 cases et contourne la clôture ; le cadre en haut à droite affiche « Suit » ou « Attend ici » et son palier de lien ; elle réagit avec ♥ ou 💢 selon le cadeau.

**C'est un bug si :** Lysa reste coincée derrière la clôture ; elle continue de te suivre en mode « Attends ici » ; son cadre en haut à droite disparaît sans raison.

## Grand menu (Tab)
**Y aller :** Appuie sur `Tab` n'importe où en jeu (idéalement dans `F3` après avoir ouvert le coffre d'équipement).

**À faire :**

1. Appuie sur `Tab` pour ouvrir le grand menu (sur l'onglet « Héros »), puis appuie encore sur `Tab` pour le fermer.
2. Rouvre avec `Tab` et appuie sur `Maj+Tab` pour faire défiler les 4 onglets : « Héros », « Système », « Journal », « Carte ».
3. Clique sur les onglets en haut avec la souris pour vérifier le changement direct.
4. Dans « Héros », équipe un casque, une armure et une épée pris dans le coffre d'équipement (`F3`), puis retire-les.
5. Ferme avec `Échap`, `Tab` ou `I` / `C` / `J`, puis teste l'ouverture directe avec `I`, `C` et `J`.

**Tu dois voir :** Le menu prend tout l'écran avec une bande d'onglets en haut ; l'équipement équipé se voit sur le héros dans le menu ET sur la carte ; le casque cache le chapeau du héros.

**C'est un bug si :** Le casque et le chapeau s'affichent en même temps ; l'équipement ne se voit pas sur la carte ; `Tab` n'ouvre/ferme pas le menu ou `Maj+Tab` ne fait pas tourner les 4 onglets.

## Atelier du créateur
**Y aller :** `F2` (village d'essai), puis marche en haut à gauche jusqu'à la maison blanche et appuie sur `E` devant la porte.

**À faire :**

1. Change des options dans les 4 onglets (« Corps », « Cheveux », « Tenue », « Accessoires ») avec les flèches ou la souris.
2. Tourne l'aperçu du héros à gauche avec `◄ ►` ou `Q` / `D`, puis clique sur « Marcher ».
3. Clique sur « Aléatoire », puis clique sur « Annuler » (ou `Ctrl+Z`) pour revenir en arrière.
4. Clique sur « Commencer » pour valider ton nouveau look.
5. Rouvre l'atelier et quitte avec `Échap` ou `Retour arrière` pour vérifier que rien ne change.

**Tu dois voir :** Le héros en grand à gauche reflète chaque choix en direct ; « Annuler » restaure le look précédent ; après « Commencer », ton héros garde ce look sur la carte.

**C'est un bug si :** L'aperçu ne correspond pas au look sur la carte ; « Annuler » ne remet pas le look d'avant ; le bandeau du jeu passe par-dessus l'écran du créateur.

## Sauvegarde, et son donjon
**Y aller :** `F8` (ou `²` puis `aller bac sauvegarde`), puis marche tout à droite pour entrer dans la crypte (`aller bac donjon`).

**À faire :**

1. Ramasse des objets au sol et ouvre le coffre (`E`) pour y prendre ou poser un objet.
2. Tape `²` puis `essai 1` pour perdre un cœur, puis prie à l'autel (`E`) pour te soigner et sauvegarder.
3. Appuie sur `Échap` et sauvegarde sur un emplacement, puis va tout à droite dans la crypte (donjon).
4. Dans la crypte, appuie sur `Échap` loin de l'autel, puis approche-toi à moins de 2 cases de l'autel au fond à gauche et appuie sur `Échap`.
5. Recharge ta partie depuis le menu principal (« Retour au menu principal » puis « Charger »).

**Tu dois voir :** L'autel rend tous tes PV et sauvegarde ; dans le donjon, « Sauvegarder » est grisé loin de l'autel et actif près de lui ; après rechargement, le coffre et les objets ramassés restent comme tu les as laissés.

**C'est un bug si :** Les objets déjà ramassés réapparaissent après rechargement ; « Sauvegarder » est actif partout dans le donjon ; l'autel ne soigne pas.

## Boutique
**Y aller :** `F7` (ou `F2` puis sortie sud-est, ou `²` puis `aller bac boutique`).

**À faire :**

1. Parle à Maëlle (le « ! » doré à droite) avec `E` pour prendre la quête « Un gâteau pour Maëlle ».
2. Appuie sur `J` pour vérifier que la quête apparaît dans le journal.
3. Parle à la Marchande d'essai (`E`) puis choisis « Acheter / vendre ».
4. Achète un gâteau (clic ou `E` en haut), puis vends un objet en bas (essaie aussi `Maj` pour toute une pile).
5. Donne le gâteau à Maëlle (`E`), puis reparle à la marchande ; teste aussi `²` puis `essai 2` (amitié) et `essai 3` (recommencer).

**Tu dois voir :** Le nouvel objectif s'affiche en haut de l'écran ; ton compteur de pièces baisse à l'achat et monte à la vente ; quand l'amitié monte (`essai 2`), les prix baissent ; la quête se termine chez Maëlle avec 10 pièces.

**C'est un bug si :** Tu peux acheter sans avoir assez de pièces ; la quête reste bloquée après avoir acheté le gâteau ; les pièces ne changent pas.

## Météo
**Y aller :** `F6` (ou `²` puis `aller bac meteo`), et `F11` n'importe où dehors.

**À faire :**

1. Tape `²` puis `essai 1` (clair), `essai 2` (nuageux), `essai 3` (pluie), `essai 4` (brouillard), `essai 5` (orage) en fermant le terminal pour voir chaque temps.
2. Sous la pluie (`essai 3`), observe Pia, Tom (à son étal) et Lou (marqueur de quête).
3. Regarde le sol en terre sous la pluie, puis remets le beau temps (`essai 1`) et attends un peu.
4. Appuie sur `F12` plusieurs fois pour voir les ombres et la météo la nuit, puis appuie sur `F11` pour faire tourner les météos.
5. Tape `²` puis `essai 0` pour revenir au hasard du jour.

**Tu dois voir :** Chaque météo s'installe en quelques secondes ; Pia rentre chez elle sous la pluie mais Tom et Lou restent dehors ; des flaques apparaissent sur la terre sous la pluie puis sèchent.

**C'est un bug si :** Pia reste flâner sous la pluie ; Lou rentre et empêche de prendre sa quête ; la pluie traverse l'écran dans un intérieur.

## Horaires des PNJ
**Y aller :** `F9` (ou `²` puis `aller bac horaires`).

**À faire :**

1. Regarde l'heure actuelle et repère où sont Odile, Bram, Mira et le Promeneur.
2. Appuie sur `F12` (+2 heures) plusieurs fois et suis leurs déplacements : matin, midi, après-midi, soir.
3. À 15 h, regarde Mira entrer dans la boulangerie ; après 20 h / 21 h, regarde les villageois rentrer chez eux.
4. La nuit, approche-toi de la porte d'une maison où quelqu'un dort et appuie sur `E`.
5. Vérifie que le Promeneur sans horaire continue de se promener jour et nuit.

**Tu dois voir :** Odile va de sa boulangerie à son étal puis sur la place ; Bram va au champ ; Mira va au puits puis chez Odile ; la nuit, frapper à une porte fermée indique que l'habitant dort.

**C'est un bug si :** Un villageois reste figé en chemin sans raison ; il reste dehors toute la nuit malgré son horaire ; on ne peut pas frapper à sa porte la nuit.

## Émotes
**Y aller :** `²` puis `aller bac emotes`.

**À faire :**

1. Observe les villageois automatiques : Chanteuse (`♪`), Grincheux (`💢`, `...`), Inquiète (`💧`), Rêveuse (`✦`, `?`).
2. Approche-toi du Garde à droite (`💧`), puis cours (`Maj`) tout près d'un villageois.
3. Regarde le Messager caché derrière la maison (son « ! » doré passe au-dessus du toit), le Rapporteur (`?`) et le Patient (`!` gris).
4. Tape `²` puis `essai 1` à `essai 9` pour afficher chaque émote sur le héros, puis `essai 0` pour faire tourner les marqueurs.
5. Appuie sur `F12` jusqu'à la nuit et regarde les « Z » sortir de la maison du Dormeur.

**Tu dois voir :** Les bulles d'émote apparaissent nettement au-dessus des têtes ; courir près d'un PNJ déclenche « ! » ; `essai 0` fait tourner les marqueurs de quête ; des « Z » sortent de la porte du Dormeur.

**C'est un bug si :** Le « ! » du Messager reste caché derrière le toit ; `essai 1` à `9` n'affiche rien sur le héros ; les bulles restent bloquées indéfiniment.

## Intérieur
**Y aller :** `F3` puis entre dans la maison « Intérieur de test » (`E` sur la porte), ou `²` puis `aller bac interieur`.

**À faire :**

1. Parle à la marchande derrière le comptoir (`E`) pour vérifier que le comptoir ne bloque pas le dialogue.
2. Approche-toi du placard / bibliothèque au fond à droite et appuie sur `E` pour lire.
3. Approche-toi du lit en bas à droite, appuie sur `E` : change l'heure du réveil avec `←` `→`, puis `E` pour dormir. Recommence et annule avec `Échap`.
4. Essaie de marcher contre les murs et les meubles pour vérifier les collisions.
5. Place-toi devant la porte en bas et appuie sur `E` pour ressortir dehors.

**Tu dois voir :** On parle à la marchande à travers le comptoir ; la bibliothèque affiche un texte ; le lit demande l'heure du réveil, la nuit passe, un rêve s'affiche, puis un résumé (jour, heure, temps, vie) ; la porte ramène devant la maison dehors.

**C'est un bug si :** Tu ne peux pas parler à la marchande derrière le comptoir ; tu traverses un mur ou un meuble ; la porte de sortie te bloque ou te téléporte au mauvais endroit.

## Scènes
**Y aller :** `F10` (ou `²` puis `aller bac scenes`).

**À faire :**

1. Tape `²` puis `essai 1` et ferme vite le terminal (`²` ou `Échap`) pour voir la scène d'ouverture.
2. Pendant la scène, essaie de marcher ou d'ouvrir un menu pour vérifier que le héros est bien bloqué.
3. À la fin de la scène, vérifie que tu reprends le contrôle du héros.
4. Tape `²` puis `essai 2` et ferme le terminal pour lancer la scène de rencontre avec Mira.
5. Observe la caméra qui suit Mira, le zoom, les dialogues (`E`) puis le retour au jeu normal.

**Tu dois voir :** Pendant « Ouverture », l'écran passe au noir, le ciel se fend avec sept lumières et une voix parle ; pendant « Rencontre », Mira s'approche avec « ! », la caméra zoome, elle parle puis repart.

**C'est un bug si :** Tu peux bouger pendant une cinématique ; la caméra reste bloquée ailleurs après la scène ; les commandes ne reviennent pas à la fin.

## Sons et musique
**Y aller :** Partout en jeu, et `F2` (village d'essai) au sud-est de la place devant l'orgue (juke-box).

**À faire :**

1. Devant l'orgue du village d'essai, appuie sur `E` pour ouvrir le juke-box.
2. Change de morceau avec `◄ ►` ou `↑ ↓`, appuie sur `Entrée` ou `E` pour écouter puis arrêter, et ferme avec `Échap`.
3. En jeu, ouvre le sac (`I`), tourne les onglets (`Tab`), parle à un PNJ (`E`), ramasse un objet (`E`) et ouvre le menu pause (`Échap`).
4. Dans `Échap` → `Réglages`, baisse puis remonte les volumes de musique et d'effets sonores.
5. Change de zone (ex : `F1` ou entrée dans une maison) pour vérifier la transition musicale.

**Tu dois voir :** Chaque morceau du juke-box se lance sans coupure ; les menus, dialogues et pas produisent des sons discrets ; les réglages de volume agissent tout de suite.

**C'est un bug si :** Deux musiques jouent en même temps ; le son coupe brutalement ou grésille ; le réglage du volume ne change rien.

## Faim
**Y aller :** `F2` puis sortie nord (ou `²` puis `aller bac faim`).

**À faire :**

1. Ramasse les aliments au sol (`E`) ou ouvre le coffre aux vivres (`E`).
2. Appuie sur `F12` (+2 heures) plusieurs fois et observe les deux jauges de faim (héros et Sept) en haut à droite.
3. Appuie sur `M` pour manger un aliment depuis ton sac et regarde ta jauge remonter.
4. Parle à Sept (`E`) près du feu et choisis « Donner à manger » pour la nourrir.
5. Tape `²` puis `essai 1` (faim -25) puis `essai 2` (faim à 0), essaie de courir (`Maj`), puis appuie sur `R` pour réinitialiser.

**Tu dois voir :** Les jauges baissent avec le temps ; `M` consomme un aliment et remonte ta faim ; nourrir Sept remonte sa jauge ; à 0 de faim, le héros perd son endurance et finit en marche forcée.

**C'est un bug si :** Appuyer sur `M` ne fait rien alors que tu as à manger ; la jauge de faim dépasse 100 ou passe sous 0 ; à 0 de faim, tu peux encore sprinter sans limite.
