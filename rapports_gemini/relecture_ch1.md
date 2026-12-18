# Relecture d'ensemble du Chapitre 1

> Relecture des fichiers `ch1_*.md` comparés à `bible/03_scenario.md`, `bible/02_personnages.md`, `bible/01_monde.md` et aux règles du Chapitre 1.
> Aucun fichier de la bible n'a été modifié.

---

## 1. Incohérences, oublis et trous repérés (16 points)

### 1.1 Personnages, éléments et monstres

1. **Élément de Sept (Lumière vs Plante)**
   - **Où :** `bible/ch1_personnages.md` (ligne 79) vs `bible/ch1_armes_objets.md` (lignes 69–70) et `bible/ch1_quetes.md` (lignes 121, 489).
   - **Problème :** Sept est indiquée comme élément **Lumière**, mais ses deux premiers bâtons (*Branche luminescente de la Crypte* et *Konoha, le bâton de sève*) sont de type **Plante**.
   - **Correction proposée :** *(proposé par Claude)* Passer ses deux premiers bâtons en **Neutre** ou **Lumière** (ou déclarer que Sept est **Lumière** et que ses bâtons sont de simples armes Neutres sans élément).

2. **Éléments des armes de Lysa et Jin**
   - **Où :** `bible/ch1_personnages.md` (lignes 87, 95) vs `bible/ch1_armes_objets.md` (lignes 44, 46, 59).
   - **Problème :** Au Chapitre 1, chaque personnage n'a qu'un seul élément visible. Or **Lysa** (Ombre) reçoit un arc **Lumière** (*Arc de brume des canaux*) et un arc **Foudre** (*Arc du Faucon d'Aube*). **Jin** (Feu) reçoit des poings **Terre** (*Tetsuken*).
   - **Correction proposée :** *(proposé par Claude)* Passer ces équipements en **Neutre** (ou dans l'élément unique du personnage : Ombre pour Lysa, Feu pour Jin).

3. **Élément du sortilège de Gojo (Foudre vs Lumière)**
   - **Où :** `bible/03_scenario.md` (ligne 70) et `bible/ch1_quetes.md` (ligne 243) vs `bible/ch1_personnages.md` (ligne 149), `bible/ch1_bestiaire.md` (ligne 343) et `bible/ch1_scenes_dialogues.md` (ligne 233).
   - **Problème :** Le scénario parle d'un « sortilège foudroyant », ce qui évoque la **Foudre**, alors que les fiches de personnage, de boss et de dialogue indiquent **Lumière**.
   - **Correction proposée :** *(proposé par Claude)* Remplacer « sortilège foudroyant » par « sortilège éclatant » (Lumière) pour garder un seul élément visible.

4. **Chat « Rang-E » : pelage tigré ou roux**
   - **Où :** `bible/ch1_personnages.md` (ligne 361) vs `bible/ch1_scenes_dialogues.md` (ligne 116).
   - **Problème :** Décrit comme « chat **tigré** » dans sa fiche, mais « chat **roux** » dans la scène 5.
   - **Correction proposée :** *(proposé par Claude)* Préciser « chat roux tigré » partout.

5. **Présence de Sept et de Jin à l'Acte III**
   - **Où :** `bible/02_personnages.md` (lignes 75, 85) vs `bible/ch1_scenes_dialogues.md` (ligne 260) et `bible/ch1_quetes.md` (ligne 271).
   - **Problème :** La matrice de `02_personnages.md` place Sept « au repos à Hautegarde puis Valcreux » aux Actes III–IV, mais elle parle au Camp de Gorn (Scène 11). Pour Jin, la matrice dit « À définir », mais `ch1_quetes.md` le fait féliciter le héros à Hautegarde lors de la promotion Rang D.
   - **Correction proposée :** *(proposé par Claude)* Préciser que Sept accompagne le héros au Camp de Gorn avant de rentrer avec lui à Valcreux, et confirmer Jin présent à Hautegarde pour la promotion Rang D.

6. **Niveaux de Gorn et Kuroba**
   - **Où :** `bible/ch1_bestiaire.md` (lignes 20, 269–270, 349–350).
   - **Problème :** Kuroba est indiqué « Niveau 9 · ~115 PV *(un peu en dessous de Gorn Nv 7)* ». Comparer un Nv 9 à un Nv 7 prête à confusion, et Gorn passe de Nv 7 à Nv 9 entre la route et son camp.
   - **Correction proposée :** *(proposé par Claude)* Mettre Kuroba au **Niveau 8** (115 PV) et expliquer clairement la montée en puissance de Gorn (Nv 7 sur la route → Nv 9 dans son camp).

---

### 1.2 Quêtes, objets et lieux en double

7. **Kuroba vaincu deux fois pour la même clé**
   - **Où :** `bible/ch1_personnages.md` (lignes 162, 168) et `bible/ch1_quetes.md` (lignes 492–501) vs `bible/ch1_scenes_dialogues.md` (lignes 243, 251–252) et `bible/ch1_secrets_minijeux.md` (lignes 96–97).
   - **Problème :** Dans `ch1_quetes.md` (*Les comptes de Kuroba*, Acte II), on bat Kuroba sur la route et on prend la clé du camp et son carnet. Mais dans `ch1_scenes_dialogues.md` (Scène 11, Acte III), on le rebat à l'entrée du Camp de Gorn et il redonne la clé du camp !
   - **Correction proposée :** *(proposé par Claude)* Ne le faire combattre qu'une seule fois (voir Question 5 pour Issouf).

8. **Trois objets uniques placés à deux endroits différents**
   - **Où :** `bible/ch1_quetes.md` vs `bible/ch1_secrets_minijeux.md`.
   - **Problème :**
     - *Charme d'éther pur* : récompense de la quête *Le filon scellé* (`ch1_quetes.md` ligne 524, Carrière) ET du mini-jeu *Les Caisses à Runes* (`ch1_secrets_minijeux.md` ligne 132, qui ne liste pourtant que 3 salles : Crypte, Puits aux Rats, Mine Chantante).
     - *Tetsuken, les poings de granit* : dans le coffre scellé de la fosse (`ch1_quetes.md` ligne 524) vs sur la corniche ouest (`ch1_secrets_minijeux.md` ligne 92).
     - *Hikari, la baguette de rosée* : obtenue après 3 piliers et un golem (`ch1_quetes.md` lignes 509–513) vs en examinant la stèle une seconde fois (`ch1_secrets_minijeux.md` lignes 85–86).
   - **Correction proposée :** *(proposé par Claude)* Garder un seul moyen clair d'obtenir chaque objet (les relier ensemble : le secret *est* l'étape finale de la quête, et retirer le Charme d'éther pur du mini-jeu des Caisses à Runes).

9. **Objets cités dans les quêtes ou dialogues mais absents de `ch1_armes_objets.md`**
   - **Où :**
     - `bible/ch1_quetes.md` (ligne 606) : *2 herbes médicinales* en récompense consommable, alors que *Herbes et fleurs médicinales* est un **objet clé** du Prologue (`ch1_armes_objets.md` ligne 96).
     - `bible/ch1_scenes_dialogues.md` (ligne 210) : Jin jette des *Bandages* (absent des consommables).
     - `bible/ch1_personnages.md` (ligne 212) : Brenna offre des *flèches* (absentes du catalogue, et `ch1_quetes.md` ligne 398 dit du *cuir* et du *pain*).
     - `bible/ch1_personnages.md` (ligne 294) et `ch1_quetes.md` (ligne 610) : Mirei répare la *veste* ou une *cape de départ* (pas de cape de départ ni de système d'usure dans `ch1_armes_objets.md`).
     - `bible/ch1_quetes.md` (lignes 617, 629–630) et `bible/ch1_secrets_minijeux.md` (lignes 108, 174) : *poissons*, *baie sauvage*, *vieux bouton*, *porte-bonheur* absents du catalogue.
   - **Correction proposée :** *(proposé par Claude)* Remplacer les récompenses par des objets existants (ex. *Potion de soin d'Anselme* au lieu de *Bandages* / *herbes médicinales*), ou ajouter une petite section « Objets d'annexe / pêche » dans `ch1_armes_objets.md`.

10. **Lame de milice émoussée : 3 origines différentes**
    - **Où :** `bible/ch1_armes_objets.md` (ligne 28), `bible/ch1_lieux.md` (ligne 69) et `bible/ch1_quetes.md` (ligne 150).
    - **Problème :** Vendue à Valcreux (où aucun marchand d'armes n'est nommé), trouvée dans la Crypte, ou donnée en récompense sur la Vieille Route (Gorn).
    - **Correction proposée :** *(proposé par Claude)* La laisser en coffre dans la Crypte (ou vendue par Brunn), et donner des pièces/matériaux après l'escarmouche contre Gorn.

11. **Lieu mélangé pour *Les comptes de Kuroba***
    - **Où :** `bible/ch1_quetes.md` (ligne 493) vs `bible/ch1_lieux.md` (lignes 17, 21).
    - **Problème :** La quête indique `La Vieille Route (Route de Pierrelune)`, mélangeant deux lieux distincts (#5 Vieille Route et #8 Route de Pierrelune).
    - **Correction proposée :** *(proposé par Claude)* Indiquer uniquement `Route de Pierrelune`.

12. **Doublon de lieu : La Cachette du Passeur vs Le raccourci des lavoirs**
    - **Où :** `bible/ch1_lieux.md` (lignes 311–320) vs `bible/ch1_secrets_minijeux.md` (lignes 71–75).
    - **Problème :** Tous deux sont des passages secrets montrés par **Hana** sous le bas quartier de Hautegarde, avec un coffre et des objets de la Mèche. De plus, *La Cachette du Passeur* n'a aucune quête ni énigme propre.
    - **Correction proposée :** *(proposé par Claude)* Fusionner les deux en un seul passage secret (voir Question 8).

13. **Condition contradictoire pour débloquer Tsukikage**
    - **Où :** `bible/ch1_armes_objets.md` (ligne 45) et `bible/ch1_lieux.md` (ligne 85) vs `bible/ch1_secrets_minijeux.md` (ligne 233).
    - **Problème :** L'arc est accessible « si Nell est aidée » selon les fiches d'objets/lieux, mais le succès *Ombre silencieuse* dit qu'il faut réussir *La Mèche* « sans se faire repérer » pour y accéder.
    - **Correction proposée :** *(proposé par Claude)* Lier l'accès au fait d'aider Nell, et donner une réduction de prix (ou des pièces) avec le succès *Ombre silencieuse*.

14. **Comptage du succès « Chapeau bas, Valcreux »**
    - **Où :** `bible/ch1_secrets_minijeux.md` (ligne 226) vs `bible/ch1_personnages.md` (lignes 28–46) et `bible/ch1_lieux.md` (ligne 70).
    - **Problème :** Le succès demande de parler aux **10** habitants nommés du village, mais il y en a **20** listés à Valcreux.
    - **Correction proposée :** *(proposé par Claude)* Changer « aux 10 habitants » en « à 10 habitants nommés » (ou mettre le nombre exact).

---

### 1.3 Choix de dialogue (> 40 lettres) et trous de structure

15. **Choix de dialogue du héros (règle des 40 lettres)**
    - **Où :** `bible/ch1_scenes_dialogues.md` (lignes 36–339).
    - **Constat :** Tous les choix font 40 lettres ou moins ! **Attention toutefois à la ligne 36** : `Je m'appelle [Prénom]. Viens avec moi.` fait déjà **38 caractères** avec `[Prénom]` (30 caractères sans le prénom). Si le joueur entre un prénom de 11 lettres ou plus, la phrase dépassera 40 caractères.
    - **Correction proposée :** *(proposé par Claude)* Raccourcir en `Moi c'est [Prénom]. Viens.` (24 caractères max avec un prénom de 8 lettres).

16. **Trous dans les actes et les lieux**
    - **Où :** `bible/ch1_quetes.md` (lignes 20–123 et 527–537).
    - **Problème :**
      - Le **Prologue** a **0 quête secondaire** (seulement 2 petites annexes faciles).
      - L'**Acte III** n'a **qu'une seule quête secondaire** (*L'armurerie secrète*), placée directement dans le camp de Gorn.
      - **Les Terres Basses** n'ont plus grand-chose à faire après le Prologue (à part le secret du coffre glouton et la quête de Brenna).

---

## 2. Questions pour Issouf (8 questions max)

### Question 1 — Style des monstres : yōkai japonais ou créatures médiéval-fantasy ?
Dans `ch1_bestiaire.md`, plusieurs nouveaux monstres sont des créatures japonaises (Kodama, Tanuki, Tsuchinoko, Kappa, Bakeneko, Oni, Yūrei), alors que le Val d'Aube a une ambiance médiévale européenne (Valcreux, Basilique, gobelins, loups).
- **A :** Garder les yōkai japonais (ça donne une touche originale façon JRPG).
- **B :** Remplacer leurs noms par des monstres médiéval-fantasy (esprit des bois, raton voleur, serpent des marais, chat spectral...).
- **C :** Garder seulement 2 ou 3 créatures discrètes (ex. feu-follet, esprit de pierre) et renommer les autres.
- **Recommandation :** **B** (ou **C**) pour garder une vraie unité avec Valcreux, Hautegarde et l'Église de l'Aube.

### Question 2 — Prénoms des nouveaux PNJ
Dans `ch1_personnages.md`, les personnages de base ont des prénoms européens (Aldren, Bertille, Odile, Brunn, Gaspard, Mathurin), sauf Jin, Kyohei, Shiori et Gojo. Les nouveaux PNJ ajoutés ont presque tous des prénoms japonais (Haru, Mirei, Taro, Sora, Kaito, Hana, Kenji, Nori, Ren, Riku).
- **A :** Garder le mélange actuel (noms japonais + noms européens).
- **B :** Donner des prénoms européens aux villageois du Val d'Aube et garder les noms japonais pour des personnages venus d'ailleurs.
- **C :** Tout harmoniser vers un style médiéval-fantasy simple (sauf Jin, Kyohei, Shiori et Gojo).
- **Recommandation :** **B**, cela rend le monde plus crédible et met en valeur Jin, Kyo et Shiori.

### Question 3 — Armes élémentaires pour les compagnons (Sept, Lysa, Jin)
Au Chapitre 1, chaque personnage n'a qu'un seul élément visible (Sept = Lumière, Lysa = Ombre, Jin = Feu). Or dans `ch1_armes_objets.md`, leurs armes ont parfois un autre élément (Plante pour Sept, Foudre/Lumière pour Lysa, Terre pour Jin).
- **A :** Garder les armes des compagnons **Neutres** ou uniquement dans **leur propre élément**.
- **B :** Autoriser d'autres éléments sur les armes (comme des enchantements), même si le personnage garde son élément principal.
- **Recommandation :** **A**, pour respecter strictement la règle « un seul élément visible par personnage au Chapitre 1 » sans embrouiller le joueur.

### Question 4 — Quel élément visible pour Gojo au Chapitre 1 ?
Dans `03_scenario.md`, Gojo détruit le colosse d'un « sortilège foudroyant », mais `ch1_personnages.md` et `ch1_bestiaire.md` lui donnent l'élément **Lumière**.
- **A :** **Lumière** (éclat pur, blanc et aveuglant) — on corrige « foudroyant » dans le scénario.
- **B :** **Foudre** (éclair massif) — on met Foudre partout pour Gojo.
- **Recommandation :** **A** (**Lumière**), qui contraste bien avec l'Ombre des Brèches et son statut de Rang S (et Kyo l'Éclair a déjà la Foudre à la scène d'avant).

### Question 5 — Quand affronte-t-on Kuroba « le Monocle » ?
Actuellement, Kuroba est battu deux fois pour la même clé : en quête secondaire sur la route à l'Acte II (`ch1_quetes.md`), puis à la porte du Camp de Gorn à l'Acte III (`ch1_scenes_dialogues.md`).
- **A :** En **mini-boss obligatoire à l'entrée du Camp de Gorn (Acte III)** ; on remplace la quête secondaire de l'Acte II par une simple enquête sur ses traces.
- **B :** En **mini-boss optionnel à l'Acte II** sur la route de Pierrelune ; si on le bat, l'entrée du Camp de Gorn à l'Acte III devient plus facile (porte déjà ouverte).
- **Recommandation :** **B**, cela donne un vrai poids à la quête secondaire de l'Acte II sans casser le rythme du Camp de Gorn.

### Question 6 — Ajouter une quête secondaire à l'Acte III ?
L'Acte I a 9 quêtes secondaires et l'Acte II en a 5, mais l'Acte III n'en a qu'une seule (*L'armurerie secrète* dans le camp de Gorn).
- **A :** Laisser l'Acte III court et tendu (juste 1 quête secondaire) pour garder l'urgence de la lettre d'Aldren.
- **B :** Ajouter 1 ou 2 quêtes secondaires à Hautegarde avant l'assaut du camp de Gorn (ex. aider Garance ou Jin).
- **Recommandation :** **A**, car l'Acte III doit rester rapide et mener vite au drame de Valcreux.

### Question 7 — Le Prologue sans quête secondaire
Le Prologue contient 2 petites annexes faciles (*Haru* et *Mirei*) mais aucune quête secondaire.
- **A :** Garder 0 quête secondaire au Prologue pour que le début reste simple et fluide.
- **B :** Transformer une des deux annexes (ou ajouter une petite quête avant l'expédition) en vraie quête secondaire.
- **Recommandation :** **A**, le Prologue sert déjà de tutoriel et d'introduction à l'histoire.

### Question 8 — La Cachette du Passeur (Hautegarde)
Dans `ch1_lieux.md`, *La Cachette du Passeur* est une galerie sous Hautegarde connue par Hana avec un coffre de la Mèche, très proche du secret *Le raccourci des lavoirs* de `ch1_secrets_minijeux.md`.
- **A :** Fusionner les deux en un seul lieu secret (*Le raccourci des lavoirs / Cachette du Passeur*).
- **B :** Garder les deux séparés et ajouter une petite énigme de caisse dans *La Cachette du Passeur*.
- **Recommandation :** **A**, pour éviter un lieu vide qui fait doublon.

---

## 3. Tableau des monstres renommés (ancien nom → nouveau nom) *(proposé par Claude)*

| Ancien nom (japonais / yōkai) | Nouveau nom (médiéval-fantastique) | Lieu |
|---|---|---|
| **Kodama farceur** | **Esprit des bois farceur** *(proposé par Claude)* | Bois des Murmures et clairières de Valcreux |
| **Tanuki chapardeur** | **Raton voleur** *(proposé par Claude)* | Champs de Valcreux et sentiers boisés |
| **Tsuchinoko des marais** | **Serpent des marais** *(proposé par Claude)* | Les Terres Basses |
| **Feu-follet de pierre (Hitodama)** | **Feu-follet de pierre** *(proposé par Claude)* | Crypte des Racines |
| **Kappa du Vieux Pont** | **Ondin du Vieux Pont** *(proposé par Claude)* | Berges sous le Relais du Vieux Pont |
| **Bakeneko des ruelles** | **Chat spectral des ruelles** *(proposé par Claude)* | Bas quartier de Hautegarde |
| **Limon d'égout (Dorotabō)** | **Limon d'égout** *(proposé par Claude)* | Le Puits aux Rats |
| **Mokumokuren de cristal** | **Veilleur de cristal** *(proposé par Claude)* | La Mine Chantante |
| **Oni-cendre de la Brèche** | **Démon de cendre de la Brèche** *(proposé par Claude)* | Valcreux sous la Brèche Rouge |
| **Ombre hurlante (Yūrei)** | **Ombre hurlante** *(proposé par Claude)* | Valcreux sous la Brèche Rouge |
