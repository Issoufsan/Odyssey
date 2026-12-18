# 📋 Tableau de l'équipe Odyssey

> **À LIRE SEULEMENT.** Ce tableau est tenu par l'équipe. Si un testeur le modifie, ses changements sont **effacés** à son prochain `Jouer.bat` et ne sont jamais envoyés.
> 🌐 **Plus lisible : ouvre `TABLEAU_EQUIPE.html`** (double-clic, dans le dossier du jeu, à jour à chaque `Jouer.bat`)
> **Pour écrire un rapport** : ton fichier à toi, `rapports/<ton prénom>.md`, puis `Envoyer_rapport.bat`.

| Testeur | Son fichier de rapport | Ses images |
|---|---|---|
| Issouf | [`rapports/issouf.md`](rapports/issouf.md) | `rapports_medias/issouf/` |
| Yanis | [`rapports/yanis.md`](rapports/yanis.md) | `rapports_medias/yanis/` |
| Denis | [`rapports/denis.md`](rapports/denis.md) | `rapports_medias/denis/` |
| Nassim | [`rapports/nassim.md`](rapports/nassim.md) | `rapports_medias/nassim/` |
| Abd | [`rapports/abd.md`](rapports/abd.md) | `rapports_medias/abd/` |
| Widdy | [`rapports/widdy.md`](rapports/widdy.md) | `rapports_medias/widdy/` |

**Version à jouer : `Jouer.bat`** (la dernière version qui a passé tous les tests).

---

## 🗺️ QUI TESTE QUOI : un bac à sable n'a qu'un seul testeur

**Rotation n° 1** : valable jusqu'à la prochaine version (0.2).

**3 zones au plus par testeur (09/12).** Un **nouveau testeur** reçoit ses zones après son **premier rapport** (il vérifie aussi que tout marche chez lui) ; en attendant, il teste les zones libres. Les zones qui n'ont personne sont **libres** : chacun peut les tester.
**Moins de rapports = moins de zones (09/12) :** chaque semaine sans rapport, une zone en moins (on en garde au moins une) ; après 3 semaines sans rapport, plus aucune zone (« en pause »). Les zones reprises vont au testeur le plus actif qui a de la place (sinon : libres). Un nouveau rapport, et tout revient comme prévu.
**Garder ses zones :** personne
**Toutes les zones sont libres :** oui (depuis le 14/12). Chacun teste ce qu'il veut. Le tableau ci-dessous sert de liste des zones ; les prénoms ne comptent plus pour l'instant, et les règles au-dessus non plus.

**Comment marche la rotation :** à chaque nouvelle version, les zones tournent d'un cran : celles de Yanis passent à Denis, celles de Denis à Nassim, celles de Nassim à Abd, celles d'Abd à Widdy, celles de Widdy à Yanis. Quand on teste toujours le même endroit, on s'habitue et on ne voit plus ses défauts : des yeux neufs trouvent d'autres bugs. **Exception :** un bug encore ouvert reste à celui qui l'a signalé, pour qu'il vérifie lui-même la correction.

Pour y aller : la touche indiquée, ou le terminal (`²`) puis `aller bac <nom>`. Un bug vu ailleurs que chez toi : note-le quand même, en une ligne.

| Testeur | Ses bacs à sable et ses zones | Comment y aller |
|---|---|---|
| **Yanis** | 🏘️ **Le vrai jeu : Valcreux** (village, maisons, PNJ, quêtes) | `F1` |
| | ⚔️ Combat | `F4` |
| | 💬 Dialogues | `F5` |
| **Denis** | 🧪 Bac à sable principal | `F3` |
| | 📦 Pousser / porter | `aller bac pousser` |
| | 🧑‍🤝‍🧑 Compagnons (Lysa, Sept) | `aller bac compagnons` |
| **Nassim** | 🎒 Grand menu (Tab) : sac, héros, journal, barre rapide, équipement | `Tab` |
| | 🎨 Atelier du créateur (look du héros) | `F2`, dans le village d'essai |
| | 💾 Sauvegarde, et son donjon | `F8`, `aller bac donjon` |
| | 🛒 Boutique | `F7` |
| **Abd** | 🌦️ Météo | `F6` (et `F11`) |
| | 🕐 Horaires des PNJ | `F9` |
| | 😊 Émotes | `aller bac emotes` |
| | 🏠 Intérieur | `aller bac interieur` |
| **Widdy** | 🎬 Scènes | `F10` |
| | 🎵 Sons et musique (tout le jeu) | partout |
| | 🍖 Faim | `aller bac faim` |
| **Issouf** | ✨ Les nouveautés (partie « À TESTER »), le terminal (`²`), le village d'essai (`F2`), tout le reste | |

---

## 👥 STATUTS ET DROITS

Tenu par l'équipe. **Statut** : Nouveau (pas encore de rapport) → Testeur → Confirmé (tout seul dès **5 points pris en compte**, sans les doublons) ; Chef d'équipe (un seul à la fois : il aide les nouveaux et repère les doublons) ; En pause ; Retiré (n'apparaît plus sur les cartes ni au classement, ses tickets restent).
**Confirmé forcé** : « oui » = confirmé sans attendre les 5 points ; « – » = calcul automatique.
**Droits** : `fermer` = peut vérifier et fermer les bugs 🔍 des autres ; `zones+` = peut avoir plus de 3 zones ; `acces` = reçoit la nouvelle version même sans rapport ; « – » = aucun.

| Prénom | Statut | Confirmé forcé | Droits |
|---|---|---|---|
| Yanis | Testeur | – | – |
| Denis | Nouveau | – | – |
| Nassim | Nouveau | – | – |
| Abd | Testeur | – | – |
| Widdy | Nouveau | – | – |

---

## 🧪 À TESTER (version du 15/12)
- **Issouf** : F4, observe les monstres → les deux loups attaquent ensemble ; le gobelin seul court prévenir les autres ; caché dans les herbes du milieu, on ne te voit plus ; la nuit (F12), le chef gobelin sort en bas.
- **Issouf** : `²`, `aller bac interieur`, E sur le lit → choisis l'heure avec ← →, la nuit passe, un rêve, puis le résumé. Échap annule.
- **Issouf** : J → les quêtes sont rangées par lieu, avec un compteur ; E replie le lieu.
- **Tous** : les monstres ont chacun leur caractère, et on peut dormir jusqu'à l'heure voulue. Dis ce qui te semble trop facile, trop dur ou bizarre.
- **Issouf** : F2, porte un objet et marche → l'objet suit le héros et se tourne avec lui ; à bout de souffle, le héros s'arrête.
- **Issouf** : tiens Q puis appuie sur D, tiens Z puis appuie sur S → le héros change de direction tout de suite ; un appui court le tourne seulement.
- **Issouf** : F4, fais un combat, puis cours → la barre d'endurance baisse. Si elle ne baisse pas et que « Mode test : course infinie » est écrit à l'écran, c'était la cause de #18 : `²`, puis `god non`. Si rien n'est écrit, dis-le-moi.
- **Issouf** : F2, Tab, change d'équipement → il se voit sur le héros et le menu ne bouge plus ; Tab une 2e fois le ferme.
- **Issouf** : F1, Valcreux → la route du sud est libre, le pont est aligné, les poules s'écartent, la corde à linge bloque.
- **Yanis** : F4, lance un combat contre un seul monstre → le héros et le monstre sont **face à face**, à la même hauteur (ton point #1 : ton avis compte).
- **Tous** : les bulles au-dessus des personnages (cœur, colère, sommeil, « ! » et « ? » de quête) sont maintenant dans une petite bulle blanche.
- **Yanis** : parle à un PNJ → la barre rapide (cases 1 à 4) disparaît pendant le dialogue, puis revient. En combat, le héros regarde l'ennemi.
- **Denis, Nassim et Widdy** : première partie ! Lisez `LISEZ-MOI_TESTEUR.md`, puis jouez dans vos bacs à sable et écrivez tout ce qui vous surprend, même les petites choses.

---

## 📜 JOURNAL DES RAPPORTS : ce que chacun a signalé, et ce qu'on en a fait

Le plus récent en haut. Le détail (captures, réponses) est dans le fichier de la personne.
**Gravité :** 🔴 bloquant (on ne peut plus jouer) · 🟠 gênant · 🟢 détail. Les testeurs peuvent la proposer ; Claude donne le numéro et fixe la gravité. Après la gravité, ⏫ = à faire en premier, ⏬ = après (sans signe : normal).
**Le parcours d'un ticket :** 🆕 nouveau → ✋ en attente de décision → ⬜ validé, à faire → 🔨 en cours → 🔍 corrigé, **à vérifier par celui qui l'a signalé** → ✅ fermé (il a confirmé que c'est réglé). Autres fins : ⏸️ mis de côté · ❌ refusé (expliqué) · 🚫 pas un bug (expliqué) · 🔁 doublon de #N (les points comptent pour les deux).
**Pour fermer un ticket 🔍 :** écris sous ton point « vérifié, c'est réglé » (ou « pas réglé » + ce que tu vois), puis Envoyer_rapport. L'équipe peut aussi le fermer elle-même : « ✅ fermé par l'équipe, avis de X bienvenu » (essaie quand même, « pas réglé » le rouvre) ou « ✅ fermé par l'équipe ». **Testeur confirmé** (5 points pris en compte) : il peut vérifier la correction d'un testeur absent (« #N vérifié, c'est réglé » dans son rapport).
**Zone :** l'endroit du jeu (les zones de « Qui teste quoi », ou « Tout le jeu »). **Version :** celle du jeu où le point a été vu (en bas du menu Échap : « v0.1.0 (mise à jour 47) »).
**Idées bienvenues :** un 💡 devant le numéro = une idée de testeur (fonction, histoire, menu…). Chaque idée reçoit une réponse sous ton point.

| N° | Signalé le | Version | Zone | Par | Gravité | Ce qui a été signalé | Pris en compte par | Le | État |
|---|---|---|---|---|---|---|---|---|---|
| #70 | 17/12 | v0.1.30 | Horaires des PNJ | Gemini | 🟢 | Un PNJ bloqué en plein trajet perd un pas de son chemin au lieu d'attendre | Gemini | 17/12 | 🔍 corrigé, à vérifier |
| #69 | 17/12 | v0.1.30 | Dialogues | Gemini | 🟢 | Bac à sable des dialogues : commentaires des touches périmés (² puis essai 1/2/3/5) | Gemini | 17/12 | 🔍 corrigé, à vérifier |
| #68 | 17/12 | v0.1.30 | Dialogues | Gemini | 🟢 | Bac à sable des dialogues : « essai 4 » n'oublie pas le lieu de 1re rencontre | Gemini | 17/12 | 🔍 corrigé, à vérifier |
| #67 | 17/12 | v0.1.30 | Dialogues | Gemini | 🟢 | Bac à sable des dialogues : « essai 4 » annonce « Connaissance » mais remet à « Inconnu » | Gemini | 17/12 | 🔍 corrigé, à vérifier |
| #66 | 17/12 | v0.1.29 | Valcreux | Gemini | 🟢 | Maître Aldren dit « Je vais voir le doyen » entre 17 h et 19 h, alors qu'il en revient | Claude | 17/12 | 🔍 corrigé, à vérifier |
| #65 | 17/12 | v0.1.29 | Valcreux | Gemini | 🟠 | Quête du chapeau de Léna : on disait « vers le sud, les champs », mais l'épouvantail est dans le potager de Maître Aldren (ouest) | Gemini | 17/12 | 🔍 corrigé, à vérifier |
| #64 | 17/12 | v0.1.29 | Réglages | Issouf | 🟠 | Sous Linux (Ubuntu), impossible de mettre le jeu en plein écran | Claude | 17/12 | ⬜ à faire |
| #63 | 17/12 | v0.1.28 | Tout le jeu | Issouf | 🟠 | Les moutons du village flottent | Claude | 17/12 | 🔍 corrigé, à vérifier par Issouf (moutons de Valcreux, à l'est) |
| #62 | 17/12 | v0.1.28 | Tout le jeu | Issouf | 🔴 | Le jeu ne répond plus quand on donne trop d'XP au héros avec le terminal | Claude | 17/12 | 🔍 corrigé, à vérifier par Issouf (terminal ², xp 9999999) |
| #61 | 16/12 | v0.1.21 | Menus | Issouf | 🟢 | Sur la carte du monde, un carré jaune entoure le village où l'on est | Claude | 16/12 | 🔍 corrigé, à vérifier par Issouf (touche M) |
| #60 | 16/12 | v0.1.21 | Menus | Issouf | 🟠 | La touche M n'ouvre pas la carte | Claude | 16/12 | 🔍 corrigé, à vérifier par Issouf (touche M) |
| #59 | 16/12 | v0.1.20 | Menus | Issouf | 🟢 | L'image de l'épée en bois n'est pas en bois | Claude | 16/12 | 🔍 corrigé, à vérifier par Issouf (onglet Héros) |
| #58 | 16/12 | v0.1.20 | Menus | Issouf | 🟢 | L'image du pantalon ressemble à une chemise | Claude | 16/12 | 🔍 corrigé, à vérifier par Issouf (onglet Héros) |
| #57 | 16/12 | v0.1.20 | Menus | Issouf | 🟢 | Sur la fiche de Lysa, Espace n'équipe pas l'épée et le jeu n'explique pas pourquoi | Claude | 16/12 | 🔍 corrigé, à vérifier par Issouf (fiche de Lysa, choisir l'épée) |
| #56 | 16/12 | v0.1.20 | Menus | Issouf | 🟢 | Comparer un objet : montrer le total en vert (Défense 6 → 10), pour toutes les stats | Claude | 16/12 | 🔍 corrigé, à vérifier par Issouf (onglet Héros, choisir l'armure) |
| #55 | 16/12 | v0.1.18 | Menus | Issouf | 🟠 | La fenêtre du Système n'est pas comme la maquette choisie (B + C) | Claude | 16/12 | ✅ fermé par l'équipe |
| #54 | 16/12 | v0.1.18 | Menus | Issouf | 🟠 | L'ordre d'affichage du coffre et du sac a changé | Claude | 16/12 | ✅ fermé par l'équipe |
| #53 | 16/12 | v0.1.18 | Menus | Issouf | 🟠 | Impossible de jeter un objet, ou d'agrandir | Claude | 16/12 | ✅ fermé par l'équipe |
| #52 | 16/12 | v0.1.18 | Menus | Issouf | 🟠 (points 🔴) | L'onglet Héros ne ressemble pas à la maquette choisie : tailles, cases, couleurs, portraits | Claude | 16/12 | ✅ fermé par l'équipe |
| #51 | 16/12 | v0.1.16 | Ennemis | Issouf | 🟢 | À l'arrêt, le gobelin bouge les jambes comme s'il marchait dans le vide | Claude | 16/12 | 🔍 corrigé, à vérifier par Issouf (combat (F4)) |
| #50 | 16/12 | v0.1.15 | Combat | Gemini | 🟢 | Contre un chef, le jeu propose de fuir alors que c'est impossible | Claude | 16/12 | ✅ corrigé et vérifié par un test |
| #49 | 16/12 | v0.1.15 | Combat | Gemini | 🟠 | Un monstre battu reste debout sans vie si on fuit ensuite, et revient en pleine forme | Claude | 16/12 | ✅ corrigé et vérifié par un test |
| 💡#48 | 16/12 | v0.1.14 | Combat | Issouf | 🟢 | Menu des soins : montrer l'image, pas seulement le nom | Claude | 16/12 | ✅ fermé par l'équipe |
| 💡#47 | 16/12 | v0.1.14 | Combat | Issouf | 🟢 | Les cases de vie ne sont pas dans le même ordre que les personnages à l'écran | Claude | 16/12 | ✅ fermé par l'équipe |
| 💡#46 | 16/12 | v0.1.14 | Tout le jeu | Issouf | 🟢 | Rien à offrir : ouvrir le sac vide au lieu d'un message (règle pour tout le jeu) | Claude | 16/12 | ✅ fermé par l'équipe |
| #45 | 16/12 | v0.1.14 | Combat | Issouf | 🟢 | Dans la liste des attaques, Q ne doit pas revenir en arrière, seulement A | Claude | 16/12 | ✅ fermé par l'équipe |
| 💡#44 | 16/12 | v0.1.14 | Combat | Issouf | 🟢 | Tab ouvre les objets en combat : Tab doit aussi les refermer | Claude | 16/12 | ✅ fermé par l'équipe |
| #43 | 16/12 | v0.1.14 | Ennemis | Issouf | 🟠 | Le gobelin flotte : ses pieds ne touchent pas son ombre | Claude | 16/12 | 🔍 corrigé, à vérifier par Issouf (bac à sable combat (F4)) |
| 💡#42 | 16/12 | v0.1.11 | Combat | Issouf | 🟢 | Tab en combat : objets à gauche, bénéfices au milieu, détails à droite, même sans potion | Claude | 16/12 | ✅ fermé par l'équipe |
| #41 | 16/12 | v0.1.11 | Combat | Issouf | 🟢 | La liste des attaques doit se parcourir avec Z et S, pas avec une touche par attaque | Claude | 16/12 | ✅ fermé par l'équipe |
| #40 | 15/12 | v0.1.9 | Tout le jeu | Issouf | 🟢 | En bas d'une carte, la barre rapide cache le héros | Claude | 15/12 | ✅ fermé par l'équipe |
| #39 | 15/12 | v0.1.9 | Pousser / porter | Issouf | 🟠 | En poussant un objet, le héros a 4 mains | Claude | 15/12 | ✅ fermé par l'équipe |
| #38 | 15/12 | v0.1.8 | Tout le jeu | Issouf | 🟢 | Tas de caisses : celle du haut n'a pas l'air posée sur les autres (et on la traversait) | Claude | 15/12 | ✅ fermé par l'équipe |
| #37 | 15/12 | v0.1.8 | Tout le jeu | Issouf | 🟢 | Le héros marche sur l'eau, au bord de la mare | Claude | 15/12 | ✅ fermé par l'équipe |
| 💡#36 | 14/12 | v0.1.5 | Tout le jeu | Issouf | 🟢 | Comparer nos ponts à ceux des autres jeux, changer leur style s'il le faut | Claude | 14/12 | ⬜ validé, à faire (pont A au village, un pixel plus haut ; les autres modèles ailleurs) |
| #35 | 14/12 | v0.1.5 | Tout le jeu | Issouf | 🟢 | Des caisses sont mal posées sur d'autres caisses | Claude | 14/12 | ✅ fermé par l'équipe |
| #34 | 14/12 | v0.1.5 | Menus | Issouf | 🟠 | Le menu du sac se déplace encore quand on change d'objet ou d'équipement | Claude | 14/12 | ✅ fermé par l'équipe |
| #33 | 14/12 | v0.1.5 | Menus | Issouf | 🟠 | Dans un coffre, les détails d'un objet cachent les autres objets | Claude | 14/12 | ✅ fermé par l'équipe |
| 💡#32 | 12/12 | v0.1.4 | Menus | Issouf | 🟠 | Revoir le sac et le style de tous les menus | Claude | 14/12 | 🔍 corrigé, à vérifier par Issouf (onglet Héros, Système, Journal, carte M) |
| 💡#31 | 12/12 | v0.1.4 | Combat | Issouf | 🟠 | Revoir le comportement des ennemis sur la carte | Claude | 14/12 | 🔍 corrigé, à vérifier par Issouf (F4 : meute, guetteur, fuite, chef la nuit, herbes pour se cacher) |
| #30 | 12/12 | v0.1.4 | Tout le jeu | Issouf | 🟠 | Q puis D, ou Z puis S : le héros ne change pas de direction | Claude | 14/12 | ✅ fermé par l'équipe |
| #29 | 12/12 | v0.1.4 | Menus | Issouf | 🟠 | L'équipement porté ne se voit pas sur le héros | Claude | 14/12 | ✅ fermé par l'équipe |
| #28 | 12/12 | v0.1.4 | Valcreux | Issouf | 🟢 | On traverse la corde à linge | Claude | 14/12 | ✅ fermé par l'équipe |
| #27 | 12/12 | v0.1.4 | Valcreux | Issouf | 🟠 | La route est barrée par des objets mal placés | Claude | 14/12 | ✅ fermé par l'équipe |
| #26 | 12/12 | v0.1.4 | Faim | Issouf | 🟠 | Le panneau de la faim cache d'autres informations | Claude | 14/12 | ✅ fermé par l'équipe |
| #25 | 12/12 | v0.1.4 | Tout le jeu | Issouf | 🟠 | Les poules barrent le passage | Claude | 14/12 | ✅ fermé par l'équipe |
| #24 | 12/12 | v0.1.4 | Valcreux | Issouf | 🟢 | Certaines bibliothèques ne se fouillent pas | Claude | 14/12 | ✅ fermé par l'équipe |
| 💡#23 | 12/12 | v0.1.4 | Tout le jeu | Issouf | 🟢 | Dormir et se réveiller : une animation plus intéressante | Claude | 14/12 | 🔍 corrigé, à vérifier par Issouf (heure du réveil, nuit qui passe, rêve, résumé) |
| #22 | 12/12 | v0.1.4 | Tout le jeu | Issouf | 🟢 | Les ponts ne sont pas alignés avec la route | Claude | 14/12 | ✅ fermé par l'équipe |
| #21 | 12/12 | v0.1.4 | Menus | Issouf | 🟠 | Le menu du sac change de taille quand on passe d'un objet à l'autre | Claude | 14/12 | ✅ fermé par l'équipe |
| #20 | 12/12 | v0.1.4 | Tout le jeu | Issouf | 🟠 | On passe sous une pile de caisses qui flotte | Claude | 14/12 | ✅ fermé par l'équipe |
| #19 | 12/12 | v0.1.4 | Boutique | Issouf | 🟢 | L'ombre des bancs est mal placée | Claude | 14/12 | ✅ fermé par l'équipe |
| #18 | 11/12 | v0.1.4 | Combat | Issouf | 🟠 | Après un combat, la barre d'endurance disparaît et la fatigue ne marche plus, jusqu'au redémarrage | Claude | 11/12 | 🔍 cause probable trouvée (mode de test « course infinie » resté allumé, maintenant affiché à l’écran), à vérifier par Issouf |
| #17 | 10/12 | v0.1.4 | Pousser / porter | Issouf | 🟠 | En portant un objet, l'endurance s'épuise mais le héros continue à marcher | Claude | 11/12 | ✅ fermé par l'équipe |
| #16 | 10/12 | v0.1.4 | Pousser / porter | Issouf | 🟠 | L'objet porté ne suit pas le héros quand il se déplace | Claude | 11/12 | ✅ fermé par l'équipe (l'objet porté garde un seul dessin) |
| 💡#15 | 10/12 | v0.1.4 | Tout le jeu | Issouf | 🟢 | À l'arrêt, un appui court sur ZQSD devrait seulement tourner le héros, pas le faire marcher | Claude | 11/12 | ✅ fermé par l'équipe |
| #14 | 10/12 | v0.1.4 | Pousser / porter | Issouf | 🟢 | Les objets (une pierre aussi) ont l'air de flotter | Claude | 11/12 | 🔍 corrigé, à vérifier par Issouf (l'ombre touche la grande pierre) |
| #13 | 10/12 | v0.1.4 | Tout le jeu | Issouf | 🟠 | La touche pour courir semble rester enfoncée : le héros court tout seul et vide son endurance | Claude | 11/12 | ✅ fermé par l'équipe |
| 💡#12 | 10/12 | v0.1.4 | Menus | Issouf | 🟢 | Journal vide : retirer le texte après « Aucune » et mieux placer « aucune quête pour le moment » (maquettes) | Claude | 11/12 | ✅ fermé par l'équipe |
| 💡#11 | 10/12 | v0.1.4 | Menus | Issouf | 🟢 | Fermer le menu Tab au deuxième appui | Claude | 11/12 | ✅ fermé par l'équipe |
| #10 | 10/12 | v0.1.4 | Menus | Issouf | 🟢 | Le menu Tab n'utilise pas toute la place libre de l'écran | Claude | 11/12 | ✅ fermé par l'équipe |
| 💡#9 | 10/12 | v0.1.4 | Combat | Issouf | 🟠 | L'écran de combat est à revoir : style, position, taille, détails trop grands, animations (le menu des attaques est bien) | Claude | 10/12 | ✅ fermé par l'équipe |
| 💡#8 | 09/12 | avant 0.1 | Combat | Abd | 🟢 (points 🟠) | Système de puissance : au niveau 1, il bat un monstre de niveau 2 en quelques coups | Claude | 10/12 | ✅ fermé par l'équipe |
| 💡#7 | 09/12 | avant 0.1 | Tout le jeu | Abd | 🟢 | Le héros met une fraction de seconde à s'arrêter quand on relâche la touche | Claude | 10/12 | ✅ fermé par l'équipe (décidé : la marche actuelle est gardée) |
| #6 | 09/12 | avant 0.1 | Tout le jeu | Issouf | 🟠 | Le défilement ne correspond pas à ce qu'on voit (vidéo) | Claude | 09/12 | ✅ fermé par l'équipe |
| #5 | 08/12 | avant 0.1 | Compagnons | Issouf | 🟠 | Lysa nous suit, mais ce n'est ni naturel ni réaliste | Claude | 09/12 | ✅ fermé (Issouf l'a testé : suffisant pour la v0.1, 16/12) |
| #4 | 08/12 | avant 0.1 | Pousser / porter | Issouf | 🟠 | L'ombre de l'objet poussé ne le suit pas | Claude | 08/12 | ✅ fermé par l'équipe |
| #3 | 08/12 | avant 0.1 | Dialogues | Yanis | 🟠 | La barre rapide cache le texte des dialogues | Gemini, relu par Claude | 08/12 soir | ✅ fermé par l'équipe, avis de Yanis bienvenu |
| #2 | 08/12 | avant 0.1 | Pousser / porter | Yanis | 🟠 | « 4 mains » quand on porte un objet | Gemini, relu par Claude | 08/12 soir | ✅ fermé par l'équipe, avis de Yanis bienvenu |
| #1 | 08/12 | avant 0.1 | Combat | Yanis | 🟠 (points 🔴) | En combat, le héros ne regarde pas l'ennemi | Claude | 10/12 | ✅ fermé par l'équipe (tous les combats sont maintenant en face à face) ; avis de Yanis bienvenu |

Rapports plus anciens : `archives/rapports/<prénom>.md` (un fichier par personne).
