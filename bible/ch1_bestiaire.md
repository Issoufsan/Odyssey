# ODYSSEY — Bible · Chapitre 1 : Bestiaire du Val d'Aube

> Catalogue des monstres ordinaires, mini-boss et boss du **Prologue et du Chapitre 1** (Val d'Aube).
> **Note :** Rien de ce qui est écrit ici (hors `jeu/combat/donnees_monstres.gd` et `bible/03_scenario.md`) n'est encore dans le jeu. Tout reste modifiable.
> Chaque fiche nouvelle ou modifiée porte la mention « *(proposé par Claude)* ».
> **Règles du Chapitre 1 :** un seul élément par ennemi (Feu, Eau, Plante, Terre, Foudre, Lumière, Ombre, ou Neutre) ; pas de maîtrise des armes ; ressources en pièces, gemmes, minerais et matériaux ; Lysa garde sa capuche tout le chapitre.

---

## Repères de puissance (monstres existants)

Pour comparer les PV, voici la base déjà calibrée dans `jeu/combat/donnees_monstres.gd` :
- **Chauve-souris** (Nv 2) : **15 PV**
- **Gelée verte** (Nv 1) : **20 PV**
- **Loup** (Nv 3) : **26 PV**
- **Araignée des bois** (Nv 3) : **28 PV**
- **Gobelin** (Nv 4) : **32 PV**
- **Squelette** (Nv 5) : **40 PV**
- **Sanglier** (Nv 4) : **44 PV**
- **Gorn** (mini-boss Nv 7) : **140 PV**

---

## Tableau récapitulatif (26 ennemis et 6 boss)

| Zone | Ennemis ordinaires & mini-boss | Boss du lieu |
|---|---|---|
| **Valcreux, Lisière & Bois des Murmures** | Gelée verte, Esprit des bois farceur, Chauve-souris, Raton voleur, Araignée des bois, Loup, Sanglier | — |
| **Terres Basses & Crypte des Racines** | Charognard corrompu, Serpent des marais, Squelette, Feu-follet de pierre | **L'Automate Gardien** |
| **Vieille Route, Collines & Vieux Pont** | Gobelin, Ondin du Vieux Pont, Brigand de Gorn, Louve blanche des Collines *(mini-boss)* | — |
| **Hautegarde & Puits aux Rats** | Rat corrompu des canaux, Chat spectral des ruelles, Limon d'égout | **La Reine des Rats** |
| **Pierrelune, Mine Chantante & Carrière** | Veilleur de cristal, Golem d'argile chantant, Taupe cuirassée des galeries | **Le Gardien des Chants**, **Colosse de granit noir** |
| **Camp de Gorn** | Gobelin pyromane, Arbalétrier renégat, Kuroba « le Monocle » *(mini-boss)* | **Gorn, « Le Roi des Routes »** |
| **Valcreux sous la Brèche Rouge** | Démon de cendre de la Brèche, Ombre hurlante | **Vaelor le Brisé** |

---

## 1. La Lisière, le Bois des Murmures et les Champs de Valcreux

### 1. Gelée verte *(existant dans `donnees_monstres.gd`)*
- **Lieu :** Lisière et Bois des Murmures.
- **Niveau :** 1 · **Élément :** Plante *(faible au Feu)*.
- **PV :** **20 PV** *(référence de départ)*.
- **Attaques :** *Bond visqueux* (Neutre), *Jet acide* (Plante, chance d'empoisonner).
- **Comportement en combat *(proposé par Claude)* :** Rebondit sur place sans malice et attaque au hasard. Seul, c'est un échauffement ; en trio, il cherche à empoisonner le héros pour l'user.
- **Ce qu'il laisse :** 1 à 3 pièces, gelée verte *(ou parfois une **Goutte de rosée figée**, proposé par Claude)*.
- **Note *(proposé par Claude)* :** Les enfants de Valcreux essaient parfois de s'en servir comme coussin. Ça ne marche qu'une fois.

### 2. Esprit des bois farceur *(proposé par Claude)*
- **Lieu :** Bois des Murmures et clairières calmes de Valcreux.
- **Niveau :** 1 · **Élément :** Plante *(faible au Feu)*.
- **PV :** **~18 PV** *(un peu moins qu'une Gelée verte)*.
- **Attaques :** *Chiquenaude de gland*, *Écho moqueur* (Plante, baisse la précision).
- **Comportement en combat *(proposé par Claude)* :** Petit esprit blanc à tête branlante. Il se cache derrière les autres monstres et fuit dès qu'il reste seul sous 50 % de PV.
- **Ce qu'il laisse :** 1 à 4 pièces, **Bois de chêne de Valcreux**, parfois une **Racine luminescente**.
- **Note *(proposé par Claude)* :** Il imite la voix de Corin le garde-chasse pour envoyer les promeneurs vers les mauvais panneaux.

### 3. Chauve-souris *(existant dans `donnees_monstres.gd`)*
- **Lieu :** Bois des Murmures (sous-bois sombres) et grottes.
- **Niveau :** 2 · **Élément :** Ombre *(faible à la Lumière)*.
- **PV :** **15 PV** *(le plus fragile, mais très rapide)*.
- **Attaques :** *Morsure* (Neutre), *Cri strident* (Ombre).
- **Comportement en combat *(proposé par Claude)* :** Joue presque toujours en premier et esquive souvent. Vise le membre du groupe qui a le moins de PV.
- **Ce qu'il laisse :** 1 à 2 pièces, aile de chauve-souris *(rarement une **Écaille d'ombre des canaux**, proposé par Claude)*.
- **Note *(proposé par Claude)* :** Jin déteste ces bêtes parce qu'elles s'accrochent toujours à son foulard rouge la nuit.

### 4. Raton voleur *(proposé par Claude)*
- **Lieu :** Champs de Valcreux et sentiers boisés.
- **Niveau :** 2 · **Élément :** Terre *(faible à Plante et Eau)*.
- **PV :** **~24 PV** *(entre une Gelée verte et un Loup)*.
- **Attaques :** *Coup de ventre*, *Jet de cailloux* (Terre), *Feinte de feuille* (esquive un tour).
- **Comportement en combat *(proposé par Claude)* :** Se déguise en souche ou en tonneau pour surprendre le joueur. Peut voler 2 ou 3 pièces avant d'essayer de s'enfuir.
- **Ce qu'il laisse :** 4 à 8 pièces, **Bois de chêne de Valcreux**, parfois une **Boule de pain chaud de Mère Odile** qu'il vient de voler.
- **Note *(proposé par Claude)* :** Mère Odile laisse toujours une croûte rassis sur le rebord de sa fenêtre pour éviter qu'il n'entre par la cheminée.

### 5. Araignée des bois *(existant dans `donnees_monstres.gd`)*
- **Lieu :** Bois des Murmures.
- **Niveau :** 3 · **Élément :** Plante *(faible au Feu)*.
- **PV :** **28 PV** *(référence niveau 3)*.
- **Attaques :** *Morsure venimeuse* (Neutre, chance de poison), *Toile épineuse* (Plante).
- **Comportement en combat *(proposé par Claude)* :** Ralentit sa cible avec sa toile puis mord pour empoisonner. Très dangereuse si le joueur n'a pas d'**Antidote des marais**.
- **Ce qu'il laisse :** 2 à 4 pièces, soie d'araignée *(et parfois une **Racine luminescente**, proposé par Claude)*.
- **Note *(proposé par Claude)* :** Sept trouve ses toiles jolies sous la rosée du matin, tant qu'on ne marche pas dedans.

### 6. Loup *(existant dans `donnees_monstres.gd`)*
- **Lieu :** Bois des Murmures et lisière des Terres Basses.
- **Niveau :** 3 · **Élément :** Ombre *(faible à la Lumière)*.
- **PV :** **26 PV** *(référence de meute)*.
- **Attaques :** *Morsure* (Neutre, haut taux de critique), *Croc d'ombre* (Ombre).
- **Comportement en combat *(proposé par Claude)* :** Chasse en meute. Quand deux loups sont présents, ils attaquent la même cible à la suite.
- **Ce qu'il laisse :** 2 à 5 pièces, **Cuir de charognard** *(proposé par Claude)*, croc de loup, fourrure de loup.
- **Note *(proposé par Claude)* :** Mochi, le chien de berger de Margot, aboie plus fort qu'eux… mais seulement depuis derrière la barrière.

### 7. Sanglier *(existant dans `donnees_monstres.gd`)*
- **Lieu :** Bois des Murmures et fourrés de la Vieille Route.
- **Niveau :** 4 · **Élément :** Terre *(faible à Plante et Eau ; résiste au Feu)*.
- **PV :** **44 PV** *(référence robuste)*.
- **Attaques :** *Charge* (Neutre), *Coup de boutoir* (Terre).
- **Comportement en combat *(proposé par Claude)* :** Lent mais très résistant. Fonce tête baissée tous les deux tours avec une grosse attaque télégraphiée.
- **Ce qu'il laisse :** 3 à 6 pièces, viande crue, défense de sanglier *(parfois **Minerai de fer du Val** déterré avec son groin, proposé par Claude)*.
- **Note *(proposé par Claude)* :** Il se frotte contre les vieux chênes jusqu'à faire tomber les panneaux de Corin.

---

## 2. Les Terres Basses et la Crypte des Racines (Prologue)

### 8. Charognard corrompu *(base dans `03_scenario.md` ; fiche proposée par Claude)*
- **Lieu :** Les Terres Basses (bas-fonds marécageux).
- **Niveau :** 3 · **Élément :** Ombre *(faible à la Lumière)*.
- **PV :** **~25 PV** *(proche d'un Loup)*.
- **Attaques :** *Coup de bec souillé*, *Bond de brume* (Ombre).
- **Comportement en combat *(proposé par Claude)* :** Rôde dans le brouillard et attaque par surprise. Au Prologue (sans le Système), il oblige le joueur à parer au bon moment.
- **Ce qu'il laisse :** 2 à 4 pièces, **Cuir de charognard**.
- **Note *(proposé par Claude)* :** C'est face à trois de ces bêtes que Kael Dorran a découvert son talent secret : courir très vite en arrière.

### 9. Serpent des marais *(proposé par Claude)*
- **Lieu :** Les Terres Basses (herbes humides).
- **Niveau :** 4 · **Élément :** Eau *(faible à Plante et Foudre)*.
- **PV :** **~30 PV** *(un peu moins qu'un Gobelin)*.
- **Attaques :** *Roulade boueuse* (Eau), *Crachat glissant* (baisse l'Agilité).
- **Comportement en combat *(proposé par Claude)* :** Serpent court et dodu qui roule comme un tonneau. Fuit volontiers s'il n'est pas arrêté vite.
- **Ce qu'il laisse :** 6 à 12 pièces *(il avale tout ce qui brille)*, **Goutte de rosée figée**.
- **Note *(proposé par Claude)* :** Les anciens jurent qu'en voir un porte bonheur. En général, il essaie surtout de vous mordre la botte.

### 10. Squelette *(existant dans `donnees_monstres.gd`)*
- **Lieu :** Crypte des Racines.
- **Niveau :** 5 · **Élément :** Ombre *(faible à la Lumière)*.
- **PV :** **40 PV** *(référence donjon)*.
- **Attaques :** *Griffes d'os* (Neutre), *Souffle de la tombe* (Ombre).
- **Comportement en combat *(proposé par Claude)* :** Avance sans peur ni recul. Solide face aux coups physiques, mais s'effrite vite sous les sorts de Lumière.
- **Ce qu'il laisse :** 3 à 8 pièces, os, rarement **Potion de soin d'Anselme** *(proposé par Claude)* ou **Minerai de fer du Val** *(proposé par Claude)*.
- **Note *(proposé par Claude)* :** Certains portent encore des boucles de ceinture rouillées qui tintent dans le noir bien avant qu'on les voie.

### 11. Feu-follet de pierre *(proposé par Claude)*
- **Lieu :** Crypte des Racines (salles profondes).
- **Niveau :** 5 · **Élément :** Lumière *(résiste à la Lumière ; sensible aux coups physiques)*.
- **PV :** **~28 PV** *(comme une Araignée des bois, mais très agile)*.
- **Attaques :** *Étincelle pâle* (Lumière), *Halo aveuglant* (chance de réduire la précision).
- **Comportement en combat *(proposé par Claude)* :** Flotte autour des piliers. Éclaire les autres monstres au premier tour, puis lance des éclairs de lumière.
- **Ce qu'il laisse :** 4 à 7 pièces, **Racine luminescente**, parfois **Poudre de cristal chantant**.
- **Note *(proposé par Claude)* :** Sept les trouve presque amicaux, jusqu'à ce qu'un d'eux lui brûle le bout d'une mèche de cheveux.

---

## 3. La Vieille Route, les Collines et le Relais du Vieux Pont (Actes I–II)

### 12. Gobelin *(existant dans `donnees_monstres.gd`)*
- **Lieu :** Vieille Route, Bois des Murmures et barrages de Gorn.
- **Niveau :** 4 · **Élément :** Plante *(faible au Feu)*.
- **PV :** **32 PV** *(référence humanoïde)*.
- **Attaques :** *Coup de lance* (Neutre), *Jet de ronces* (Plante, chance de poison).
- **Comportement en combat *(proposé par Claude)* :** S'appelle entre guetteurs pour attaquer à deux ou trois. Dès que Gorn ou un chef tombe, il panique et perd de sa précision.
- **Ce qu'il laisse :** 4 à 9 pièces, dague rouillée, **Boule de pain chaud de Mère Odile** *(proposé par Claude)*, rarement **Potion de soin d'Anselme** *(proposé par Claude)*.
- **Note *(proposé par Claude)* :** Ils se disputent toujours pour savoir qui portera le plus gros casque, même s'il leur tombe sur les yeux.

### 13. Ondin du Vieux Pont *(proposé par Claude)*
- **Lieu :** Berges sous le Relais du Vieux Pont.
- **Niveau :** 5 · **Élément :** Eau *(faible à Plante et Foudre)*.
- **PV :** **~38 PV** *(proche d'un Squelette)*.
- **Attaques :** *Gifle aquatique* (Eau), *Tir d'eau boueuse* (Eau), *Réflexe de carapace* (réduit les dégâts physiques un tour).
- **Comportement en combat *(proposé par Claude)* :** Se protège avec sa carapace quand il passe sous 50 % de PV, puis contre-attaque.
- **Ce qu'il laisse :** 5 à 10 pièces, **Goutte de rosée figée**, rarement **Eau de source de Pierrelune**.
- **Note *(proposé par Claude)* :** Taro, l'apprenti cuisinier du Relais, affirme qu'un ondin lui a déjà volé un concombre entier sous le nez.

### 14. Brigand de Gorn *(base dans `03_scenario.md` ; fiche proposée par Claude)*
- **Lieu :** Vieille Route et Route de Pierrelune.
- **Niveau :** 5 · **Élément :** Neutre *(aucune faiblesse, aucune résistance)*.
- **PV :** **~42 PV** *(proche d'un Sanglier)*.
- **Attaques :** *Coup de gourdin*, *Poussière aux yeux* (baisse la précision), *Tir de fronde*.
- **Comportement en combat *(proposé par Claude)* :** Fait le fier quand il est en supériorité numérique. S'il reste seul, il préfère se défendre et tenter la fuite.
- **Ce qu'il laisse :** 8 à 14 pièces, **Ration sèche d'éclaireur**, **Cuir de charognard**.
- **Note *(proposé par Claude)* :** Beaucoup portent des capes mal cousues parce que Gorn a exigé un « uniforme royal ».

### 15. Louve blanche des Collines *(mini-boss — base dans `03_scenario.md` ; fiche proposée par Claude)*
- **Lieu :** Les Collines (près de la Vieille Route — quête *Le loup blanc* d'Osric).
- **Niveau :** 6 · **Élément :** Ombre *(faible à la Lumière)*.
- **PV :** **~95 PV** *(plus du double d'un Sanglier)*.
- **Attaques :** *Morsure protectrice* (Neutre, critique élevé), *Hurlement glacé* (Ombre, réduit l'attaque du groupe), *Bond lunaire* (Ombre).
- **Comportement en combat *(proposé par Claude)* :** Ne poursuit jamais hors de sa tanière : elle protège ses petits. Elle attaque surtout celui qui s'approche le plus ou frappe le plus fort. *(Le joueur peut la tuer ou l'épargner en baissant ses PV ou via le choix de quête.)*
- **Ce qu'il laisse :** Si vaincue : **Cape de fourrure blanche**, **Gemme brute du Val d'Aube**, 25 pièces. Si épargnée : rien sur le coup, mais elle retient son souffle et disparaît avec ses louveteaux.
- **Note *(proposé par Claude)* :** Même Jin baisse la voix devant elle. On dirait une statue de neige vivante qui ne cèdera jamais un pouce de terrain.

---

## 4. Hautegarde et le Puits aux Rats (Acte I)

### 16. Rat corrompu des canaux *(base dans `03_scenario.md` ; fiche proposée par Claude)*
- **Lieu :** Le Puits aux Rats (canaux sous Hautegarde).
- **Niveau :** 5 · **Élément :** Ombre *(faible à la Lumière)*.
- **PV :** **~28 PV** *(comme une Araignée des bois)*.
- **Attaques :** *Morsure infecte* (Neutre, chance de poison), *Nuée grise* (Ombre).
- **Comportement en combat *(proposé par Claude)* :** Toujours par deux ou trois. Rapide dans le noir, cherche à empoisonner avant que Lysa ne l'abatte à distance.
- **Ce qu'il laisse :** 3 à 6 pièces, **Écaille d'ombre des canaux**, parfois **Antidote des marais**.
- **Note *(proposé par Claude)* :** Le chat « Rang-E » de la Guilde refuse catégoriquement de descendre dans ces canaux. Il a tout compris.

### 17. Chat spectral des ruelles *(proposé par Claude)*
- **Lieu :** Bas quartier de Hautegarde (la nuit) et abords des canaux.
- **Niveau :** 5 · **Élément :** Foudre *(faible à la Terre)*.
- **PV :** **~32 PV** *(comme un Gobelin, mais bien plus vif)*.
- **Attaques :** *Griffe crépitante* (Foudre), *Queue fourchue* (Foudre, chance d'étourdir un tour).
- **Comportement en combat *(proposé par Claude)* :** Chat spirituel à deux queues. Esquive la première attaque physique si on ne l'étourdit pas ou si on ne le touche pas avec un sort.
- **Ce qu'il laisse :** 6 à 11 pièces, **Cuir de charognard**, parfois **Fiole de courage liquide**.
- **Note *(proposé par Claude)* :** Hana, la petite messagère des lavoirs, jure qu'il suffit de lui lancer un poisson séché pour qu'il danse debout.

### 18. Limon d'égout *(proposé par Claude)*
- **Lieu :** Le Puits aux Rats (basses fosses).
- **Niveau :** 6 · **Élément :** Eau *(faible à Plante et Foudre)*.
- **PV :** **~50 PV** *(un peu plus qu'un Sanglier)*.
- **Attaques :** *Vague trouble* (Eau, touche tout le groupe), *Étreinte vaseuse* (ralentit la cible).
- **Comportement en combat *(proposé par Claude)* :** Lent et lourd. Encaisse bien les coups physiques grâce à son corps boueux, mais fond sous la Foudre et la Plante.
- **Ce qu'il laisse :** 5 à 9 pièces, **Goutte de rosée figée**, **Écaille d'ombre des canaux**.
- **Note *(proposé par Claude)* :** Lysa se pince discrètement le nez sous sa capuche chaque fois qu'un de ces monstres sort de l'eau.

---

## 5. Pierrelune, la Mine Chantante et la Carrière (Acte II)

### 19. Veilleur de cristal *(proposé par Claude)*
- **Lieu :** La Mine Chantante (galeries aux veines bleues).
- **Niveau :** 6 · **Élément :** Lumière *(faible aux coups directs ; résiste à la Lumière)*.
- **PV :** **~38 PV** *(proche d'un Squelette)*.
- **Attaques :** *Regard perçant* (Lumière), *Écho cristallin* (Lumière, touche tout le groupe).
- **Comportement en combat *(proposé par Claude)* :** Des dizaines d'yeux brillants s'ouvrent sur les parois de cristal. Commence en silence, puis lance un rayon après un tour de charge.
- **Ce qu'il laisse :** 7 à 12 pièces, **Poudre de cristal chantant**, parfois **Eau de source de Pierrelune**.
- **Note *(proposé par Claude)* :** Les mineurs disent qu'on n'est jamais seul dans la Mine : même les murs vérifient si vous travaillez bien.

### 20. Golem d'argile chantant *(proposé par Claude)*
- **Lieu :** La Mine Chantante et abords de la Carrière.
- **Niveau :** 7 · **Élément :** Terre *(faible à Plante et Eau)*.
- **PV :** **~65 PV** *(environ 1,5 fois un Sanglier)*.
- **Attaques :** *Poing de carrière* (Neutre), *Secousse sourde* (Terre, touche tout le groupe).
- **Comportement en combat *(proposé par Claude)* :** Défense très élevée. Résonne comme une cloche quand on le frappe avec une arme lourde.
- **Ce qu'il laisse :** 10 à 16 pièces, **Pierre brute de Pierrelune**, **Minerai de fer du Val**.
- **Note *(proposé par Claude)* :** Biscotte, la taupe apprivoisée des carriers, essaie toujours de lui ronger le gros orteil en croyant que c'est un caillou tendre.

### 21. Taupe cuirassée des galeries *(proposé par Claude)*
- **Lieu :** La Mine Chantante (tunnels latéraux).
- **Niveau :** 7 · **Élément :** Terre *(faible à Plante et Eau)*.
- **PV :** **~55 PV** *(un peu plus qu'un Sanglier)*.
- **Attaques :** *Griffes foreuses* (Neutre), *Plongeon souterrain* (disparaît un tour, frappe au suivant).
- **Comportement en combat *(proposé par Claude)* :** S'enfouit sous la roche dès qu'elle est blessée, puis jaillit sous le personnage qui a le moins de Défense.
- **Ce qu'il laisse :** 8 à 14 pièces, **Minerai de fer du Val**, **Cuir de charognard**.
- **Note *(proposé par Claude)* :** Maître Gaspard jure qu'une seule de ces taupes creuse plus vite que quatre apprentis… mais elle ne suit aucun plan.

---

## 6. Le Camp de Gorn (Acte III)

### 22. Gobelin pyromane *(base dans `ch1_armes_objets.md` ; fiche proposée par Claude)*
- **Lieu :** Route de Pierrelune et Camp de Gorn.
- **Niveau :** 7 · **Élément :** Feu *(faible à l'Eau)*.
- **PV :** **~44 PV** *(comme un Sanglier)*.
- **Attaques :** *Flasque enflammée* (Feu), *Torche folle* (Feu, chance de brûler).
- **Comportement en combat *(proposé par Claude)* :** Rit très fort en jetant des flasques. Si on le touche avec de l'Eau, sa torche s'éteint et il perd un tour à la rallumer.
- **Ce qu'il laisse :** 8 à 15 pièces, **Charbon ardent**, parfois **Ration sèche d'éclaireur**.
- **Note *(proposé par Claude)* :** Il porte toujours des sourcils dessinés au charbon parce qu'il a brûlé les vrais la semaine dernière.

### 23. Arbalétrier renégat *(base dans `03_scenario.md` ; fiche proposée par Claude)*
- **Lieu :** Route de Pierrelune et tours de garde du Camp de Gorn.
- **Niveau :** 8 · **Élément :** Foudre *(faible à la Terre)*.
- **PV :** **~52 PV** *(un peu plus qu'un Sanglier)*.
- **Attaques :** *Carreau militaire* (Neutre, ignore une partie de la défense), *Carreau choc* (Foudre, chance d'étourdir).
- **Comportement en combat *(proposé par Claude)* :** Reste en deuxième ligne derrière les gobelins. Vise en priorité Sept ou le soigneur du groupe.
- **Ce qu'il laisse :** 12 à 20 pièces, **Minerai de fer du Val**, carreaux militaires neufs *(indice de l'Acte II–III)*.
- **Note *(proposé par Claude)* :** Ses carreaux sont bien trop propres et neufs pour un simple bandit de grand chemin. Quelqu'un les lui fournit.

### 24. Kuroba « le Monocle » *(mini-boss — base dans `ch1_personnages.md` ; fiche proposée par Claude)*
- **Lieu :** Route de Pierrelune *(combat optionnel Acte II, il s'enfuit)* → Camp de Gorn *(revanche Acte III, il garde l'entrée du camp)*.
- **Niveau :** **7** à l'Acte II (**~95 PV**) · **8** à l'Acte III (**~115 PV**, *juste en dessous de Gorn Nv 9*) · **Élément :** Ombre *(faible à la Lumière)*.
- **Attaques :** *Dague comptable* (Neutre), *Fumigène d'ombre* (Ombre, baisse la précision de tous), *Ordre de tir* (fait attaquer un allié tout de suite).
- **Comportement en combat *(proposé par Claude)* :** Lieutenant gobelin calme et grincheux. Garde deux sbires devant lui et lance des fumigènes pour protéger les caisses. À l'Acte II, une fois vaincu, il lâche un fumigène et s'enfuit vers le camp ; à l'Acte III, il défend l'entrée du camp de Gorn sans reculer.
- **Ce qu'il laisse :** Acte II : **Charbon ardent** x2, **Gemme brute du Val d'Aube**, carnet et clé de réserve de l'armurerie. Acte III : 35 à 50 pièces, **Gemme brute du Val d'Aube**, clé du camp et note codée sur les livraisons.
- **Note *(proposé par Claude)* :** Il s'arrête parfois une seconde en plein duel pour essuyer son monocle fêlé et râler que « les héros abîment l'inventaire ».

---

## 7. Valcreux sous la Brèche Rouge (Acte IV)

### 25. Démon de cendre de la Brèche *(proposé par Claude)*
- **Lieu :** Valcreux en flammes (ruelles et abords de la Brèche Rouge).
- **Niveau :** 10 · **Élément :** Feu *(faible à l'Eau)*.
- **PV :** **~75 PV** *(presque le double d'un Squelette)*.
- **Attaques :** *Massue de braise* (Feu), *Souffle écarlate* (Feu, touche tout le groupe), *Piétinement*.
- **Comportement en combat *(proposé par Claude)* :** Démon massif né de la Brèche Rouge. Frappe fort et sans pitié, mais ses grosses attaques demandent un tour de préparation visible.
- **Ce qu'il laisse :** 15 à 25 pièces, **Charbon ardent**, **Pierre brute de Pierrelune**.
- **Note *(proposé par Claude)* :** Sa peau craquelée laisse passer une lumière rouge sombre, comme un vieux poêle prêt à éclater.

### 26. Ombre hurlante *(proposé par Claude)*
- **Lieu :** Valcreux en flammes (autour de la place et de la maison d'Aldren).
- **Niveau :** 10 · **Élément :** Ombre *(faible à la Lumière)*.
- **PV :** **~65 PV** *(plus fragile que le Démon de cendre, mais très rapide)*.
- **Attaques :** *Griffe glacée* (Ombre), *Lamentation de Brèche* (Ombre, réduit la Défense du groupe).
- **Comportement en combat *(proposé par Claude)* :** Flotte au-dessus des cendres en gémissant. Cherche à baisser la défense du groupe pour laisser les Démons de cendre frapper plus fort.
- **Ce qu'il laisse :** 14 à 22 pièces, **Écaille d'ombre des canaux**, parfois **Gemme brute du Val d'Aube**.
- **Note *(proposé par Claude)* :** Certains jurent que ses pleurs ressemblent à des voix humaines perdues dans une autre nuit.

---

## 8. Les 6 Boss du Chapitre 1 (avec phases)

### Boss 1. L'Automate Gardien *(base dans `03_scenario.md` ; phases proposées par Claude)*
- **Lieu :** Crypte des Racines (Sanctuaire secret, Prologue Scène 7).
- **Niveau :** 5 · **Élément :** Terre *(faible à Plante et Eau)*.
- **PV :** **~105 PV** *(2,5 fois un Squelette ; boss d'initiation du Système)*.
- **Attaques :** *Poing de pierre*, *Balayage de métal*, *Rayon d'épreuve* (Terre, télégraphié).
- **Phases de combat *(proposé par Claude)* :**
  - **Phase 1 (100 % → 50 % PV) — Épreuve du seuil :** Le gardien frappe en rythme régulier. Il télégraphie ses coups lourds pour apprendre au joueur à utiliser **Parade** et **Défense**.
  - **Phase 2 (50 % → 0 % PV) — Surcharge des glyphes :** Ses yeux s'allument en bleu. Il enchaîne deux coups plus vifs, puis s'essouffle un tour : c'est la fenêtre de contre-attaque pour le vaincre.
- **Ce qu'il laisse :** 30 pièces, **Minerai de fer du Val**, **Racine luminescente**, accès à l'alcôve de **Sept**.
- **Note *(proposé par Claude)* :** Il ne cherche pas à tuer par haine : il teste si le nouveau porteur du Système mérite de passer.

### Boss 2. La Reine des Rats *(base dans `03_scenario.md` ; phases proposées par Claude)*
- **Lieu :** Le Puits aux Rats (Hautegarde, Acte I Scène 5 — combat en binôme avec **Lysa**).
- **Niveau :** 6 · **Élément :** Ombre *(faible à la Lumière)*.
- **PV :** **~130 PV** *(proche de Gorn mini-boss)*.
- **Attaques :** *Morsure royale* (Neutre, poison), *Vague de vermine* (Ombre, touche les deux alliés), *Cri de ralliement*.
- **Phases de combat *(proposé par Claude)* :**
  - **Phase 1 (100 % → 50 % PV) — Trône d'ordures :** Reste protégée par deux Rats corrompus et attaque à distance avec des nuées. Les tirs de Lysa aident à nettoyer les sbires.
  - **Phase 2 (50 % → 0 % PV) — Rage des canaux :** Dès qu'elle perd sa garde, elle bondit sur le devant de la salle. Ses coups deviennent plus rapides et empoisonnent plus souvent.
- **Ce qu'il laisse :** 45 pièces, **Arc de brume des canaux** *(pour Lysa)*, **Écaille d'ombre des canaux**, **Antidote des marais**.
- **Note *(proposé par Claude)* :** Lysa l'achève d'une flèche silencieuse puis lance simplement : « Sale bête. On remonte ? » sans jamais ôter sa capuche.

### Boss 3. Le Gardien des Chants *(base dans `03_scenario.md` ; phases proposées par Claude)*
- **Lieu :** La Mine Chantante (Pierrelune, Acte II Scène 8 — avec **Sept**).
- **Niveau :** 8 · **Élément :** Terre *(faible à Plante et Eau)*.
- **PV :** **~175 PV** *(plus solide que Gorn mini-boss)*.
- **Attaques :** *Résonance de cristal* (Terre, touche tout le groupe), *Pilier jaillissant* (Terre), *Choc sourd*.
- **Phases de combat *(proposé par Claude)* :**
  - **Phase 1 (100 % → 65 % PV) — Murmure minéral :** Protégé par une coque cristalline qui réduit les dégâts physiques. Sept conseille d'utiliser des attaques d'Eau ou de Plante.
  - **Phase 2 (65 % → 30 % PV) — Chant dissonant :** Fait vibrer les veines de la salle. Chaque fin de tour inflige de légers dégâts, sauf si le joueur se défend au bon moment.
  - **Phase 3 (30 % → 0 % PV) — Fissure finale :** Sa coque éclate. Sa défense baisse fortement, mais il frappe de toutes ses forces avant de s'écrouler.
- **Ce qu'il laisse :** 70 pièces, **Brise-Roche, lance de Pierrelune**, **Poudre de cristal chantant**, **Gemme brute du Val d'Aube**.
- **Note *(proposé par Claude)* :** Quand il s'effondre, les cristaux de la mine jouent une note douce et triste, comme un adieu.

### Boss 4. Le Colosse de granit noir *(base dans `03_scenario.md` ; phases proposées par Claude)*
- **Lieu :** La Brèche de la Carrière (Pierrelune, Acte II Scène 9).
- **Niveau :** 12 *(hors norme pour ce stade)* · **Élément :** Terre *(faible à Plante et Eau)*.
- **PV :** **~400 PV** *(mur infranchissable pour un groupe de Rang E)*.
- **Attaques :** *Écrasement sismique* (Terre, touche tout le groupe), *Poing d'obsidienne*, *Onde de choc*.
- **Phases de combat *(proposé par Claude)* :**
  - **Phase 1 (3 tours de survie) — Pression écrasante :** Ses coups font trembler toute la carrière. L'Équipe de Rang A (**Kaelen**, **Kyo l'Éclair**, **Shiori la Voyante**) résiste avec vous mais ne peut pas percer sa peau.
  - **Phase 2 (Scène d'entrée de Gojo) — Désintégration :** Au moment où le Colosse lève les deux poings pour tout écraser, **Gojo** (Rang S) arrive en bâillant, se moque de sa lenteur et le pulvérise d'un seul sortilège de Lumière, d'Ombre et de Vide *(proposé par Claude)*.
- **Ce qu'il laisse :** 100 pièces (prime de sauvetage de la Guilde), **Pierre brute de Pierrelune**, **Gemme brute du Val d'Aube**.
- **Note *(proposé par Claude)* :** Kyo l'Éclair reste bouche bée cinq bonnes secondes avant de râler qu'on lui a « volé son finish ».

### Boss 5. Gorn, « Le Roi des Routes » *(existant dans `donnees_monstres.gd` et `03_scenario.md` ; phases Acte III proposées par Claude)*
- **Lieu :** Le Camp de Gorn (Acte III Scène 10).
- **Niveau :** 9 *(évolué depuis son niveau 7 / 140 PV de la première rencontre)* · **Élément :** Plante *(faible au Feu)*.
- **PV :** **~190 PV** *(version complète du camp fortifié)*.
- **Attaques :** *Massue de Gorn* (Neutre), *Racines griffues* (Plante, chance de poison), *Coup de tête* (Neutre), *Piège à ronces* *(Acte III, proposé par Claude)*.
- **Phases de combat *(proposé par Claude)* :**
  - **Phase 1 (100 % → 60 % PV) — « Place au Roi ! » :** Gorn se bat avec sa grosse massue et appelle deux gobelins en renfort. Il parade souvent en fanfaronnant.
  - **Phase 2 (60 % → 25 % PV) — Terrain piégé :** Furieux, il déclenche des pièges cachés dans la cour (ronces et tonneaux explosifs). Le Feu brûle ses pièges rapidement.
  - **Phase 3 (25 % → 0 % PV) — Dernier coup de bluff :** Sa couronne en fer-blanc glisse de travers. Il attaque sans relâche avec des coups désespérés jusqu'à tomber à genoux.
- **Ce qu'il laisse :** 80 pièces, insigne de Gorn, **Arc du Faucon d'Aube** *(coffre du camp)*, **Documents des intermédiaires**, **Potion de soin d'Anselme** (×2).
- **Note *(proposé par Claude)* :** Même vaincu et ligoté, il essaie encore de négocier un « titre de vicomte des fossés ».

### Boss 6. Vaelor le Brisé *(boss final du Chapitre 1 — base dans `ch1_personnages.md` ; phases proposées par Claude)*
- **Lieu :** Valcreux en flammes (La Brèche Rouge, Acte IV Scène 14).
- **Niveau :** 12 · **Élément :** Feu *(faible à l'Eau)*.
- **PV :** **~260 PV** *(près de deux fois Gorn mini-boss)*.
- **Attaques :** *Lame de cendre* (Neutre), *Vague pourpre* (Feu, touche tout le groupe), *Jugement de la Brèche* (Feu, très puissant, télégraphié).
- **Phases de combat *(proposé par Claude)* :**
  - **Phase 1 (100 % → 65 % PV) — Duel silencieux :** Vaelor avance lentement, épée baissée. Ses frappes sont lourdes, précises et sans un mot inutile.
  - **Phase 2 (65 % → 30 % PV) — Flammes du deuil :** La Brèche Rouge derrière lui s'élargit. Il entoure son arme de feu pourpre et frappe deux fois par tour. **Sept** et **Lysa** encouragent le héros pour tenir bon.
  - **Phase 3 (30 % → 0 % PV) — Dernière étincelle :** Son armure se fissure. Il prépare *Jugement de la Brèche* (un tour de charge). Il faut défendre ou frapper fort pour briser son élan avant l'impact.
- **Ce qu'il laisse :** 150 pièces, **Charbon ardent** (×3), **Gemme brute du Val d'Aube** (×2). *(Si le joueur a choisi l'option « Poursuivre », il laisse aussi la **Relique Légendaire scellée**.)*
- **Note *(proposé par Claude)* :** Juste avant de s'effondrer dans les cendres, il murmure un prénom inconnu et semble enfin apaisé.
