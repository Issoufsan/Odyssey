# Odyssey : décisions prises

> Fichier de référence : Claude ne le relit qu'au besoin. Les nouvelles décisions sont ajoutées ici, en haut de la liste du jour. Les plus anciennes : `ARCHIVES.md`.

## 📜 7. DÉCISIONS PRISES

- **2026-12-09 (nuit) : bug d'Installer.bat** (depuis le commit 774a7cfe du 09/12 matin, « boutons blindés ») : « (e-mail) » dans un message à l'intérieur d'un bloc ( ... ) fermait le bloc → la fenêtre se fermait à l'étape 2, pour toute nouvelle installation. Corrigé ; `outils/verifier_boutons.py` vérifie maintenant tous les boutons (Windows et Linux) et bloque la version stable en cas d'erreur. Les mises à jour des testeurs déjà installés n'étaient pas touchées (Installer ne sert qu'une fois).
- **2026-12-09 (nuit) : superviseurs au classement** : Issouf, Claude (toujours) et Gemini (s'il a signalé un point) sont classés avec les testeurs, sans les badges des testeurs : badge spécial **Admin** (Issouf), **Agent** (Claude, Gemini). Bouton « Cacher les superviseurs » (classement et journal, gardé entre deux visites). Un bug trouvé par Claude (journaux d'erreurs, tests) ou par l'agent testeur de Gemini : colonne « Par » = Claude ou Gemini.
- **2026-12-09 (nuit) : rythme de la semaine** (proposé par Claude, validé) : **lundi soir** = lire le mail, décider les ✋, choisir 2-3 étapes ; **mardi → jeudi** = gros travaux (réserve de Claude pleine ; Gemini repart le mardi soir) ; **vendredi → dimanche** = les testeurs jouent, Claude corrige et publie ; **une version par semaine**, partie avant le lundi 18 h. La branche `main` suit maintenant `stable` (le mail du lundi part de `main`).
- **2026-12-09 (nuit) : mails d'Issouf** (par GitHub, sans l'appli pour l'instant) : rapport reçu ; nouvelle version (avec les nouveautés) ; point devenu ✋ à décider ; point devenu 🔴 bloquant ; chaque **lundi 18 h** : nouvelle semaine, testeurs inactifs, zones libres, ce qui attend. Fichiers : `.github/workflows/rapport_recu.yml`, `notifications.yml`, `outils/notifications.py`.
- **2026-12-09 (nuit) : le cycle de la semaine repart le LUNDI à 18 h** (comme la réserve de la semaine de Claude) : semaine de travail, point de la semaine et versions s'organisent autour.
- **2026-12-09 (nuit) : style des pages du site des choix** : toutes les pages (et les prochaines) suivent la page « Bugs et idées » : une ligne repliée par proposition (lettre, titre, « Choisi »), on la touche pour voir la description et la maquette ; « Tout ouvrir » en haut. Fait dans `bloc_proposition` (fabriquer_choix.py), donc automatique pour chaque nouvelle page.
- **2026-12-09 (nuit) : notification d'un rapport** : par GitHub (choix d'Issouf, plutôt que ntfy ou un mail Gmail). `.github/workflows/rapport_recu.yml` : à chaque push « Rapport de … » sur une branche `rapports-*`, un commentaire sous le commit mentionne @Issoufsan → notification de l'appli GitHub + mail. Branche d'essai `rapports-essai-notif` à supprimer une fois la notification vue.
- **2026-12-09 (nuit) : badges** : on garde les 6 badges simples (Premier pas, Chasseur, Inventeur, Utile, Vérificateur, Fidèle), sans niveaux (« trop de badges incompréhensibles ») ; seulement un plus beau style : pastilles de couleur sans émoji, et une carte par badge (comment l'avoir, qui l'a).
- **2026-12-09 (nuit) : journal des tickets** : liste de cartes (bande de couleur = gravité, pastille d'état courte, « Dans sa zone »), filtres par état (avec leur nombre), testeur, zone et gravité, tri « À traiter d'abord » par défaut (à décider → en cours → à faire → à vérifier → mis de côté → fermés, puis gravité) ; les choix sont gardés entre deux visites.
- **2026-12-09 (nuit) : classement** : un point trouvé dans **une de ses zones** (ses 3 zones prévues) vaut **+1** de plus qu'un point trouvé dans une zone libre ou « Tout le jeu ». Nouvelle colonne « Dans ses zones ».
- **2026-12-09 (nuit) : zones** : **3 zones au plus par testeur** (Issouf à part). **Nouveau testeur = aucune zone avant son premier rapport** (ce rapport vérifie aussi que l'installation marche) ; appliqué tout de suite (Denis, Nassim, Widdy). Les zones sans personne sont **libres** (chacun peut les tester, ça compte au classement). Les zones prévues restent écrites dans « QUI TESTE QUOI » : le testeur les reçoit (3 au plus) dès son 1er rapport.
- **2026-12-09 (nuit) : moins de rapports = moins de zones** : chaque semaine (7 j) sans rapport, une zone en moins (il en garde au moins une) ; 21 j : plus aucune (« en pause »). Compté dès le 09/12 pour tous. Zones reprises → le testeur le plus actif (envoi le plus récent ; à égalité, le moins de zones) ; personne d'actif → zones libres. Calcul automatique (`repartir` dans `fabriquer_equipe.py`). Issouf garde la main sur son site Équipe (« Gérer ses tâches » : garder ses zones, règle normale, retirer ou donner une zone). **Cartes des testeurs repliées** : on appuie sur le prénom pour voir le détail (« Tout ouvrir / Tout fermer »).
- **2026-12-09 (soir) : suivi des tickets, façon GLPI** : **numéro de version** (`VERSION.txt` : jeu 0.1.N, avance seulement quand le jeu change ; mise à jour M, avance à chaque version stable ; affiché en bas du menu Échap ; noté dans chaque envoi de rapport et en colonne « Version » du journal ; la version de chaque testeur = celle de son dernier envoi). **Mise à jour stable rapide** : tests sautés si seuls des textes ont changé. **Parcours d'un ticket** : 🆕 → ✋ → ⬜ → 🔨 → 🔍 corrigé, à vérifier par celui qui l'a signalé → ✅ fermé (il confirme) ; aussi ⏸️ ❌ 🚫 🔁 doublon. **Badges** et **statistiques** au classement. **Abandonnés (09/12, plus tard dans la soirée)** : tickets GitHub (Issues) et rôles donnés aux testeurs. On garde **`TABLEAU_EQUIPE.html` en lecture seule**, enrichi (plus de détails et d'informations) ; faire un rapport reste le plus simple possible (fichier + Envoyer_rapport). **« Signaler un bug » dans le jeu** : voulu, après la version en cours (💡 IDÉES).
- **2026-12-09 (soir, site des choix)** : **contraste des personnages = A, comme maintenant** (couleurs LPC d'origine, pour tous). **Bugs** : #1 (Yanis, héros en combat) ⏸️ plus tard, 🔴, Issouf veut le voir lui-même ; #2 et #3 ✅ 🔴 (déjà faits) ; #4 ✅ 🟠 (déjà fait) ; #5 (Lysa qui suit) ✅ 🟠, Issouf peut faire une vidéo ; #6 (défilement) ✅ 🟠. Site des choix : une ancienne réponse rangée n'affiche plus « lue par Claude » (c'était confus quand la question est nouvelle). Version des testeurs : sans les fichiers de travail (feuille de route, décisions, A_VALIDER, bible…).
- **2026-12-09 : sites** : le site de suivi devient « **Odyssey** » (principal, simple : État du jeu avec versions cliquables, Feuille de route, Histoire et PNJ ; Issouf **ajoute et commente**, pas tout modifier ; même allure que le site des choix) ; le site des choix reste à part avec un retour vers Odyssey ; **Équipe = site séparé** (Testeurs et zones, Journal, Classement, Rapports par personne ; pas de Gemini dessus). Les testeurs sont **prévenus** (écran « Nouvelle version ») quand leur rapport a une réponse ou que le tableau change. **Classement** des testeurs (Claude a choisi les points : +1 signalé, +1 🟠 / +2 🔴, +1 idée, +2 corrigé ; Issouf hors classement), visible aussi par les testeurs.
- **2026-12-09 : rapports des testeurs** : tout bug/idée qui change le jeu passe par `A_VALIDER.md` (Issouf valide et commente) avant d'être traité ; plantages et erreurs = traités tout de suite. Les testeurs peuvent proposer des idées (**Idée :** … **Pourquoi :** …).

- 💬 **Décisions du 2026-12-08 (22:15, site des choix)** : **son de fatigue = C, aucun son** (seulement la goutte 💧 ; dans Zelda Breath of the Wild, c'est un halètement du héros + la roue d'endurance qui clignote en rouge : piste gardée pour plus tard). **Son des PNJ = B (note claire) pour la bulle « ! »**, et **C (petit tic feutré) ou d'autres sons pour les autres réactions** (un son par type de réaction). **Lieux du CH1 : les 3 nouvelles forêts (Valcreux, Vieille Route, Pierrelune / camp de Gorn) sont validées**, utilisables dans différents lieux. **Personnages : on garde les choix déjà faits (Jin A, Sept AB1, Lysa C)** ; la seule question restante est le **contraste** (couleurs/contours plus marqués ou non), qui serait appliqué à **tous** les personnages, PNJ compris → nouvelle page sur le site. Site : le cadre « Ta réponse » ne doit plus montrer l'ancienne réponse quand une page a de nouvelles propositions.

- 💬 **Décisions du 2026-12-08 (18:30, MODE DUO) : barre rapide** : **toujours visible** en bas au centre (T ne sert plus à ça) ; touches **1 à 4** = utiliser l'objet ; on la remplit dans le sac **par la touche 1-4 sur l'objet OU en le glissant** sur la barre (sous le sac) ; ce sont des **raccourcis** (l'objet reste dans le sac, le nombre affiché est celui du sac). Les essais des bacs à sable quittent les touches chiffres : commande **`essai N`** du terminal (²).

- 💬 **Décisions du 2026-12-08 (17:30, site des choix)** : **style des onglets du grand menu = A, tout en sombre** (fond sombre, bord doré, comme le sac). **Lieux du CH1 : le Bois des Murmures (B) est le modèle** : « c'est ce genre de lieux qu'il faut réaliser, pas des zones désertes » (A et C jugés trop vides). Combat : placement auto (chef = face à face ; 3 ennemis ou des compagnons = en groupe ; sinon façon Pokémon) et 4 décors (prairie, forêt, marais, crypte) selon le lieu : captures sur le site, page Combat.

- 💬 **Décisions du 2026-12-08 (17:00, MODE DUO) : équipement** (grand menu, onglet Sac, maquette « bulle ») : le dessin du héros change avec l'équipement **si le calque LPC existe** (bague et collier : stats seulement) ; **sac qui grandit** (12 cases au départ, de meilleurs sacs donnent 18, 24, 30) ; l'emplacement « Bouclier » devient **« Main gauche »** : un bouclier y rend la **Parade plus forte** (et Défense +), d'autres objets possibles (torche...) ; objets du bac à sable : **épée en bois, habits de départ, casque et armure de cuir**. Pousser/tirer : F appuyé une fois = agripper, encore F = lâcher (rapport).

- 💬 **Combat, choix du site (08/12 17:26)** : « le mélange » : tous les lieux et angles gardés pour un jeu dynamique ; **combat en groupe = face à face** (comme contre un chef) ; seul 1 contre 1 reste façon Pokémon. Le placement « groupe » ne sert plus qu'aux essais.
- 💬 **Décisions du 2026-12-08 (16:30, MODE DUO)** : **grand menu (Tab)** 1re étape = Tab ouvre le Sac, puis Héros, Journal, et revient au Sac (en boucle) ; I, C, J gardés (ouvrent directement leur onglet) ; changer d'onglet = petit « tic », sons d'ouverture/fermeture seulement à l'entrée/sortie ; Tab n'est plus la touche « sac » (action `grand_menu`). **Endurance** : elle s'améliore par les **objets et repas** (bonus pour un temps ; objets rares qui l'agrandissent pour toujours, comme les réceptacles de Zelda). **Forêts denses du CH1** : d'abord des **maquettes sur le site des choix**. **Partage avec un collaborateur** : branche `stable` sur GitHub (mise à jour seulement si les tests passent), ses rapports sur `rapports-<nom>`, `RAPPORTS.md` fusionné tout seul (`merge=union`). Sons de ramassage : un son par genre d'objet (8 genres, Gemini).

- 💬 **Décisions du 2026-12-08 (après-midi, MODE DUO)** : petits objets traversables = seulement cailloux et herbes denses (comme Pokémon) ; miroir de l'Atelier repoussé au grand menu (Tab) ; village d'essai allégé (6 sorties d'essais finis retirées, accès par F5-F10 / `aller bac`), Claude choisit pour le reste ; panneau « Taille du texte » retiré ; caisse coincée : **tirer** (F) + **rune « remettre »** dans les énigmes, PAS de remise en place générale (se verrait dans un village) ; épuisé = on ne pousse plus (« Trop fatigué… ») ; aucun objet sur une case qui montre de l'eau ; terminal : `xp`, `sprint`, `force`, `invincible`, `dieu` ; objet au sol : « [E] Ramasser : nom » ; donner / nourrir = le sac en mode « donner » (images + fiches) ; panneau d'accueil du village d'essai = « Voyager » ; une seule taille de texte pour toutes les pages du menu.

### 2026-12-08 (11:50, MODE DUO) : répondre sur le site des choix
- L'utilisateur **choisit directement sur le site** (boutons A, B, C, « Mélange / autre » + remarque, « Envoyer à Claude ») ; Claude lit les réponses à chaque étape et les range. Le chat sert à autre chose.

### 2026-12-08 (11:35, MODE DUO) : allure des personnages (sprites LPC de Gemini, `outils/choix_personnages/`)
- **Jin : A** (cheveux roux hérissés, foulard rouge, gros sac carré).
- **Lysa : C** (capuche bleue, cape usée, cuir, carquois). **Au chapitre 1, elle garde sa capuche.** Les autres allures ne plaisent pas.
- **Sept : AB1** (choisi sur le site) : tête de A (longs cheveux blancs, yeux dorés) + tenue de B (robe blanche et verte, surjupe). Calques : `outils/choix_personnages/notes.md`.
- **Compagnons** : **chef d'équipe** choisi hors combat (il marche devant et attaque en premier ; ensuite l'Agilité décide). Bac à sable « Compagnons » : il **suit** le héros, on lui **parle** (choix), on lui **donne un objet**, on lui dit d'**attendre**. Puis le combat à plusieurs.
- Gérer l'équipement des compagnons : ❓ proposé par Claude = un onglet **« Équipe »** dans le grand menu (Tab), même vue que le héros ; choix du chef au même endroit.

### 2026-12-08 (15:00, MODE DUO) : versions, liste fixée, combat
- **Numéros de version** : v1 = chapitre 1 complet sans bug visible ; v1.x = vrais changements ; v1.x.y = petits correctifs ; v2 à v6 = un chapitre chacune ; après : extensions (carte, en ligne...).
- **Liste fixée** : ce qui est prévu pour la version en cours est fixé ; les nouvelles idées attendent la validation de la version. Estimation du temps en haut de `docs/SUIVI_TEMPS.md`.
- **Réalisme (vent, sol mouillé, fenêtres, animations, saisons, expressions, mémoire des villageois)** : pour plus tard ; de petits choix sur le site quand l'utilisateur a le temps.
- **Combat, fait** : croix à côté du héros (Z Sorts, D Arme, S Défense, Q Spéciale) ; Arme = attaques sans PM, Sorts = attaques à PM ; Défense = « Se protéger » ; Spéciale vide pour l'instant ; **A** (touche ajoutée) = retour ; **Échap deux fois** pour fuir (évite de fuir par erreur) ; ordre des tours en haut, message dessous, aide des touches en bas.
- **Cœurs retirés partout** : la barre de vie les remplace (dehors : chiffres + armure) ; les textes disent « 20 PV » au lieu de « un cœur ».

### 2026-12-08 (11:05, MODE DUO) : écran de combat
- **Placement : mélange** : face à face ou façon Pokémon **selon la situation et les ennemis** ; en groupe, **ordre des tours** en haut (toujours).
- **Décor du combat différent selon le lieu** (forêt, grotte, plaine...).
- **Menu d'attaque en bas : refusé** (la grille 2 × 2 en panneau bas). Refusés aussi : **la roue autour du héros** et **le menu déroulant / la liste** (« pas intéressant »). **Choisi finalement : le menu B, dessin compris** (comme Sea of Stars : 4 attaques en croix à côté du héros, bulle de détails), mais **on ne lance pas en un appui** : la croix montre d'abord les **TYPES d'attaques** (Arme, Sorts, Spéciale, Défense ; d'autres viendront), **ZQSD** choisit, **E** ouvre le type → ses attaques dans la même croix (bulle de détails), **E** attaque, **A = retour**. **Tab = Objets**, **Échap = Fuir**. F et G (Pokémon) non retenus.
- **Vie : une BARRE de vie façon Pokémon pour tout le monde (héros, ennemis, alliés), tout le temps** (en combat ET dehors) : elle **remplace les cœurs** (décision du 06/12 annulée ; rapport point 17). Verte, jaune sous 50 %, rouge sous 25 % ; chiffres pour le héros seulement. À recoder au bac à sable (`rangee_coeurs.gd` → barre).
- **3 versions du jeu** (idée de l'utilisateur = « dev / test / sortie » des studios) : `Odyssey` = travail ; `Odyssey_Stable` = test de l'utilisateur (tests tous réussis) ; `../Odyssey_Versions/v0.1…` = versions validées, seulement aux grandes étapes, avec une étiquette git (`sh outils/sortir_version.sh v0.1`).

### 2026-12-08 (09:30, MODE DUO) : menus
- **Tab = grand menu** (onglets **Sac / Héros / Journal**, Tab = onglet suivant) ; **T = barre rapide** ; la **carte** aura sa propre touche.
- Grand menu : **modèle B** (fenêtre sombre au cadre doré, onglets en haut), **mais façon Minecraft** : le **héros visible au milieu**, avec ses emplacements d'équipement et de vêtements autour (tête, corps, jambes, pieds / arme, bouclier, bague, collier) ; ce qu'il porte se voit sur lui.
- **Description des objets : B1** = une **bulle à côté de la case choisie** (façon Minecraft) ; le sac prend toute la hauteur (30 cases par page). Raison : le sac va grandir.
- Barre rapide : **4 cases fixes** choisies par le joueur (touches **1 à 4**), **en bas au centre**.
- Tout ça **au bac à sable seulement** jusqu'à validation. Maquettes : https://claude.ai/artifact/4feq7MSCFqXJjTCBcxVCqP

### 2026-12-08 (02:30, MODE DUO, avant MODE AUTO)
- **Cadre d'aide des bacs à sable** : petit, style parchemin comme le reste de l'interface, **en haut à gauche, sous les cœurs et les pièces** ; suit la taille du texte ; plié/déplié avec **H**.
- **Onglet « Liens »** : tri par palier (les plus proches en haut) + **filtre par lieu** ; un personnage jamais rencontré est caché.
- **Flaques** (réalistes) : 3 tailles, surtout sur les chemins, quelques-unes sur l'herbe ; **sèchent peu à peu, plus vite au soleil** (clair), lentement par temps couvert ou de nuit. Herbes hautes **2× plus serrées**, en touffes.
- **Endurance** (après les retouches, bac à sable d'abord) : vide = **marche forcée** (plus de course jusqu'à un tiers de jauge, le héros souffle) ; jauge **au choix dans les paramètres** : rond près du héros (visible seulement quand elle bouge) OU barre sous la vie ; usée par **courir, pousser/porter, nager/grimper** (nager/grimper : quand le jeu les aura).

### 2026-12-08 (nuit, MODE DUO)
- **Touches** : **F = porter / poser** ; pousser = marcher contre l'objet (comme Zelda) ; E garde parler/ouvrir ; A reste libre.
- **Tab = accès rapide** (une petite barre d'objets à utiliser vite) ; **T = le grand menu** (équipement, sac, stats). I reste le sac.
- **Terminal du développeur** (comme Minecraft) : touche **²**, seulement pendant le développement ; commandes à définir (météo précise et durée, heure, téléportation, donner objets/pièces, quêtes…).
- **Endurance** : courir vide une **jauge d'endurance** qui remonte en marchant ou à l'arrêt ; vide = plus de course un moment. Raison : des ennemis peuvent nous poursuivre, ça ajoute de la difficulté. Bac à sable d'abord.
- **Faim** (héros, nourrir Sept et les futurs animaux de compagnie) : **essai au bac à sable seulement** ; on décide après s'il va dans le jeu (plutôt après la v1). (« Pas de Faim » du 06/12 = un concept de l'histoire, pas cette mécanique.)
- **Combat, limites** : **les deux** : PM pour les sorts (12 PM au début, 4 par sort : d'où « 3 fois ») ET une **attaque spéciale qui se recharge après plusieurs coups** ; ajouter des **attaques à plusieurs cibles** et des **effets** (venin, brûlure, gel…).
- **Gemini au démarrage** : Claude lance `agy usage` dès le début de chaque séance et note dans la REPRISE son quota et, s'il est à 0 %, son heure de remise à zéro (« très important »).
- **MODE AUTO : Gemini d'abord** : Claude ne connaît pas sa réserve, donc en MODE AUTO on épuise d'abord le quota de Gemini (il fait tout ce qu'il peut, code compris, relu par Claude), puis Claude travaille seul.
- **Travail en parallèle** : Claude code pousser / porter ; Gemini fait les petites corrections du rapport (relues par Claude).
- **Pousser** : **case par case** (façon Zelda/Pokémon : on marche contre l'objet un court instant, il glisse d'une case). **Caisses poussables par tous** ; gros rochers plus tard, avec une force ou un objet (à décider avec l'histoire).
- **Porter** : le héros **marche plus lentement** (pas de course) ; **E pose l'objet** sur la case devant, si elle est libre ; **pas de porte ni de PNJ** en portant (il faut d'abord poser l'objet).
- **Météo** : dans **tous les lieux dehors** (bacs à sable compris), jamais à l'intérieur ; le bac météo (F6) sert à voir ses effets sur la carte.
- **Ombres** : une ombre douce sous **tout ce qui est posé** (meubles, coffres, tonneaux, buissons, objets à ramasser, animaux).
- **Enclos des monstres** : le portillon **s'ouvre et se referme** quand le héros passe ; les mannequins **bougent un peu** (respiration, balancement).
- **Bacs à sable** : le nom du lieu et l'aide des touches toujours affichés.
- **En attente** : flaques (tailles variées, aussi sur l'herbe), herbes plus serrées, onglet « Liens » trié avec des filtres.

### 2026-12-07 (soir, MODE DUO)
- **Combat (rapport du soir, MODE DUO)** :
  - **Début** (épée en bois, sans talent) : **2 attaques simples sans élément + Parade**. Plus d'« Éclair » ni de « Lame ardente » au départ.
  - **Riposte** = compétence en plus : après une Parade, X % de chance de rendre le coup tout seul, puis le héros rejoue tout de suite. Elle s'obtient **apprise (d'un PNJ) ET par la maîtrise** (en utilisant l'arme). Ce système « apprise + maîtrise » servira à d'autres compétences (à voir).
  - **Armes** : **chaque TYPE d'arme a ses attaques** (épée, lance, hache, arc…) ; on en débloque plus par la maîtrise. Changer d'arme = changer d'attaques.
  - **Éléments = enchantements** (idée de l'utilisateur, à développer en propositions) : sans enchantement, pas d'élément ni d'effet ; certaines armes spéciales sont déjà enchantées ; on change l'enchantement d'une arme avec des ressources, chez le PNJ qui s'en charge.
  - **Écran des attaques** façon Pokémon : **grille 2×2 + détails de l'attaque choisie dessous** (dégâts, précision, PM, élément collés à elle) ; tout tient à l'écran.
  - **On voit l'arme (et l'armure) du héros pendant le combat.** Menu **Objet** accessible même sans potion (il montre qu'il ne reste rien).
  - **Vie** : 3 cœurs au départ ; elle monte avec les **niveaux** et des **fragments de cœur cachés**, rares, pour que la vie ne grimpe pas trop vite.
- **Drive** (document maître) : gardé **à jour**, modifié **sur place** (jamais de nouveau fichier ; connecteur Google Docs) ; vérif légère par sa date (09/12 : Issouf y travaille avec Gemini sur le web, en parallèle).
- **H8 (personnages)** : Sana **survit à la Brèche Rouge, changée** ; **Brenna et Tomas gardés**, avec Kael dans la Crypte en plus de Garin et Elen ; quête **« La lettre jamais envoyée »** (vieux Mathurin, Pierrelune) gardée comme quête secondaire ; Mirelle, Garrek, Héloïse, Corwin retirés de la bible (réserve dans les archives ; décidé par Claude, l'utilisateur ne les reconnaissait pas).
- **Questions d'histoire : seulement ce qui sert au chapitre 1** et au développement ; rien sur les chapitres futurs (ni posé, ni traité). Le nom « les 7 Anciens Héros » changera sûrement.
- **RAPPORTS.md court** : seulement « À tester », « Ajouté/changé », « Questions sur le test » et ton prochain rapport ; anciens rapports dans `archives/rapports/issouf.md`. Questions d'histoire : feuille de route, partie 2 (dossier + origine indiqués).
- **Monde vivant en parallèle** : herbes qui s'écartent (Claude) et flaques après la pluie (Gemini), chacun dans son bac à sable.
- **Rangement du projet** (plan de Gemini, validé) : docs de référence dans `docs/`, `ARCHIVES.md` et `site/` dans `archives/`, les `.bat` dans `outils/`, dépôt LPC = `assets/graphismes/lpc/depot/`. `Sog.png` utilisé même sans auteur connu (« auteur inconnu »).
- **Gemini ne travaille jamais sans Claude** : pas de relais automatique. En MODE AUTO, si le quota de Gemini s'épuise, Claude continue seul sur d'autres fichiers et laisse ceux de Gemini intacts ; Gemini reprend sa conversation quand le quota revient.
- **L'utilisateur peut répondre lui-même à Gemini** (histoire, noms, dialogues) : `outils/repondre_gemini.bat`.
- **Pousser / porter** (animations LPC `pousser_porter`) : pousser des caisses et rochers (énigmes), des petits objets du décor, des passages secrets ; porter des objets de quête, des animaux, des personnes. **Pas de lancer** (combats au tour par tour, pas d'attaque hors combat). Fait APRÈS le travail inachevé.
- **Reprise du développement du jeu** (MODE DUO) : d'abord finir l'inachevé (sauvegarde + menu pause, combat, boutique, monde vivant, textes « Rang Fer »), puis pousser/porter.
- **Skill godot-dev** installé (règles + vérifications), sans son serveur godot-ai.
- **Collaboration Claude + Gemini** (`Workflow_Claude_Code_Gemini_Odyssey.md`) : Claude dirige et relit, Gemini exécute ; suivi en direct ; modèle choisi selon la tâche ; Gemini peut lancer ses propres sous-agents.
- **Document maître (Drive)** = source de l'histoire ; appliqué à la bible ; Claude met le Drive à jour **seulement quand l'utilisateur le dit** (décision du 2026-12-07) ; en attendant, il garde la liste de ce qui manque au Drive dans la reprise de la feuille de route.
- **Chapitres 2 à 6** : anciennes pistes (régions, Morvane, Collectionneur, Mère Cendrine, Prophète, Primordiaux) **à adapter plus tard** au lore des 7 Anciens Héros. Rien pour la v1.
- **Ami d'Aldren** : nom décidé au chapitre 2.
- **Jin** remplace Maren : rencontré au Relais pendant un combat (malentendu, puis dos à dos contre les gobelins de Gorn), s'inscrit à la Guilde avec le héros ; l'utilisateur développera son histoire.
- **Amélioration de l'équipement : seulement des minerais et matériaux récoltés** (plus d'Éclats).
- **Fichiers de suivi découpés** : `FEUILLE_DE_ROUTE.md` court (reprise, demandes, questions) ; `OBJECTIF_V1.md` et `DECISIONS.md` lus seulement au besoin.

### 2026-12-06 (ton rapport, détails dans `RAPPORTS.md`)
- **Rapports de test** : dans `RAPPORTS.md` (nouveau fichier). Ce fichier-ci reste court.
- **Style** : on reste **médiéval-fantasy** (ressources LPC, histoire). Le confort « moderne » en version fantasy (temple de soin, garde-manger...).
- **Système** : fenêtres en parchemin, encre d'or et runes (pas de bleu futuriste).
- **Ressources** : pièces (dès le début), gemmes (chapitre 1-2), points de compétence ; ~~Éclats~~ → **minerais et matériaux** pour améliorer les objets 💬 (2026-12-07).
- 💬 **Pas de Faim, plus d'absorption** dans l'histoire : les fins dépendent des autres choix clés et des relations (bible en cours de réécriture).
- 💬 **Cœurs validés** : 1 cœur = 20 PV, 3 cœurs au début, armures = demi-cœurs gris, soin lent hors combat et complet en dormant.
- 💬 **Éléments** : noms simples comme Pokémon (Feu, Eau, Plante, Terre, Foudre, Lumière, Ténèbres) ; 7 pour commencer, d'autres plus tard.
- 💬 **Style** : on reste médiéval-fantasy, pas d'essai moderne.
- 💬 **Modes de travail** : MODE AUTO / MODE DUO. En DUO : le plus de questions et de choix possible pendant que tu es là (pas pour ce que Claude gère seul).
- 💬 **Priorités** : rassembler le maximum de ressources, s'organiser, polir les bases en **mode test**, PUIS l'histoire. Le jeu s'ouvre en mode test (pas l'intro à chaque lancement) ; l'histoire est accessible depuis le mode test.
- 💬 **Histoire** : fins mises de côté ; Claude gère l'histoire jusqu'à la fin du chapitre 1, avec un mini-final.
- 💬 **Lancement** : un **menu de développeur** (Village d'essai par défaut, Valcreux libre, Commencer l'histoire, Aller à une étape). Il deviendra le menu principal.
- 💬 **Ressources à rassembler** : ville et quartiers, intérieurs, nature et donjons, monstres et sons (tout).
- 💬 **Fin du chapitre 1 = grand événement à Valcreux** : le héros y retourne pour une raison précise, et une Brèche déborde sur le village. Choix « **sauver ou poursuivre** ». Séquelles : **lieux détruits**, **un personnage meurt**, **blessés et disparus**.
- 💬 **Durée de la v1** : environ 4 à 6 h (sans l'exploration libre).
- 💬 **Difficulté** : fixe et **exigeante** (préparer son équipement et ses éléments pour les boss).
- 💬 **Histoire du chapitre 1** (détails dans `bible/03_scenario.md`, en cours d'écriture) :
  - Aldren meurt à Valcreux ; il parle de la mère du héros (Amaëlle, ses lettres) et de son mystérieux père (un héros très puissant, mystère long).
  - Le héros revient grâce à une lettre d'Aldren, impatient de lui raconter ses progrès.
  - Pierrelune : petite catastrophe en milieu de chapitre, sauvée par une équipe célèbre de rang Or.
  - Kael disparaît ; il reviendra dans un futur chapitre sur « les Transformés ».
  - Lysa : belle, vive, mystérieuse, douée en tout ; elle trahira le héros, le regrettera et l'aidera.
  - Sept : compagne, mais parfois à l'abri chez quelqu'un ; l'histoire a besoin d'elle.
  - Gorn : comique puis inquiétant. On garde Séraphin (le bug du Système), la Mine Chantante (cristaux qui chantent), la promotion au rang D.
  - Rituels du Système : débloqués seulement par des PNJ, quand on accepte ; certains avec la récompense annoncée.
  - Guidage : journal + marqueurs dorés + panneaux.
  - Après la catastrophe : maisons brûlées, cicatrice de la Brèche, reconstruction, musique triste, quêtes secondaires (l'histoire principale s'arrête là).
- 💬 **Sept, quand elle ne suit pas** : ça dépend du moment ; fatiguée après un trajet ou un événement, elle se repose à la maison du héros ou à l'auberge. Idée : on revient, elle n'est pas là, on la cherche, stressé… elle était dans un restaurant qu'elle adore, ou avec un nouvel ami. Pendant la catastrophe de Valcreux, elle est avec le héros et sent la Brèche.
- 💬 **Le héros parle seulement par des choix de réponses** : élément important pour les relations.
- 💬 **Lysa trahit au chapitre 4** (ta note `#*4` dans la bible, plus récente que ta réponse « chapitre 2 ») : avant, elle doute ; à la fin, les conséquences et la pression l'y obligent. Au chapitre 1 : relation + indices.
- ✅ **Chapitre 1 détaillé** : 18 étapes dans `bible/03_scenario.md` (environ 5 h, 6 h avec les quêtes secondaires), 8 quêtes secondaires, 5 Rituels donnés par des PNJ, tableau des affinités. La quête secrète pour sauver Aldren est supprimée (il meurt).
- → **Récompense « Légendaire » du choix Poursuivre** (ta note) : la v1 n'a que les raretés 1 à 4. Ma solution : un objet **Légendaire scellé** ; on l'obtient au chapitre 1, mais il se réveille plus tard (chapitre 2). Tu as ta récompense légendaire sans casser la règle. Dis-moi si ça ne te va pas.
- → **L'équipe de rang Or** : les noms proposés sont refusés. J'en propose d'autres dans la partie 2.
- 💬 **Décors** : Hautegarde = forteresse vivante ; météo + une saison par chapitre (fin de l'été / début de l'automne au chapitre 1) ; la Mine Chantante = cristaux qui chantent.
- 💬 **Bases à polir d'abord** : boutique + journal de quêtes, sons dans le jeu (Claude choisit les musiques ; un juke-box au village d'essai pour tout écouter), météo + saison au bac à sable, Valcreux/champs/lisière plus vivants avec les nouveaux décors.
- 💬 **Tokens (2026-12-07)** : feuille de route coupée (`ARCHIVES.md`) ; 3 agents maximum en même temps ; agents spécialisés avec modèle adapté, **sans risque sur la qualité du code** (Opus pour le code et l'histoire, Sonnet pour le testeur, Haiku pour les téléchargements) ; pas de planches réduites (pour ne rater aucun défaut). Détails : `recherche/economiser_tokens.md`.
- 💬 **Décisions du 2026-12-07** (détails dans `RAPPORTS.md`) : Guilde des **Arpenteurs** ; rangs **E à S** avec « + » et des rangs au-dessus du S ; petits objets traversables, gros = obstacles ; créateur = **miroir** dans l'Atelier ; **menu du héros à onglets** (sac, équipement, tenue, stats et pouvoirs, journal, liens) ; météo : certains PNJ rentrent, les autres en parlent et changent d'allure, le monde change (flaques, vent) ; eau animée, herbes qui s'écartent ; boutique : icône de pièce, prix en rouge, prix d'abord, piles selon l'objet (99/20/1) ; quête d'essai qui finit au don du pain ; prière de l'aube gardée ; père : on verra plus tard ; équipe de rang A + un rang S en renfort à Pierrelune (style à voir).
- 💬 **Jeu** : monstres visibles sur la carte (+ hasard dans les herbes et les donjons) ; points de stats à répartir à chaque niveau ; sauvegarde comme décidé (auto + libre dehors + autels dans les donjons, plusieurs parties) ; boutiques en fenêtre façon Minecraft.
- **Vie** : 3 cœurs au début ; armures de plusieurs classes avec bonus (comme Minecraft).
- **Monde** : de vraies distances entre les lieux (`plans/DISTANCES.md`), sorties loin des entrées.
- **Combat** : nom, niveau, barre de vie de chaque combattant ; éléments avec forces et faiblesses.
- **Plus tard** : familiers qui suivent et combattent (après la v1).
- **Bac à sable** = village d'entraînement rempli de fonctions à tester (arène de combat, coffres, Système simple...).

(Les décisions plus anciennes, la conception de départ et l'historique sont dans `ARCHIVES.md`.)
