# Feuille de route d'Odyssey

**Notre fichier pour communiquer**, gardé **court** : seulement ce qui bouge. Claude le lit à chaque étape.
Écris tes demandes en partie 1 (ou n'importe où avec `#*`). Tes rapports de test : `RAPPORTS.md`.

**Les autres fichiers** (Claude ne les relit qu'au besoin, pour économiser les tokens) :
- `docs/OBJECTIF_V1.md` : contenu de la v1, les versions, où on en est, les idées, les règles de travail ;
- `docs/DECISIONS.md` : toutes les décisions prises ; `archives/ARCHIVES.md` : les anciennes demandes et l'historique ;
- `bible/00_document_maitre.md` : copie de ton document maître (Drive), la source de l'histoire.

**Légende :** ✅ fait · 🔨 en cours · ⬜ à faire · ⏸️ mis de côté · 💬 ta demande, traitée

---

## 📍 REPRISE (mis à jour à chaque étape : si Claude s'arrête d'un coup, tout est ici)
- **Mise à jour :** 2026-12-08, 21:30. **Mode : DUO.** ⛔ **Gemini : réserve de la semaine ÉPUISÉE (0 %) jusqu'au 14/12 15:59.** **Ton choix (21:00) : « Claude fait tout »** en attendant (3 tâches, une par une). ✅ ENREGISTRÉ (461/461) : **1) menu Tab en plein écran** (Sac, Héros, Journal ; contenu centré ; jeu en pause ; test) ; site des choix adapté au **téléphone** (republié) ; tirer une caisse (F = un appui, bug du recul corrigé) ; bible mise à jour (scène après le générique retirée) ; barre de vie rouge, menus à largeur fixe, Yanis testeur (autre séance). ⏭️ **À FAIRE ENSUITE (Claude, dans l'ordre)** : **2) équipement dessiné sur le héros** (calques LPC sur la carte ET dans le menu, si le calque existe ; bague/collier = stats seulement ; objets d'essai : épée en bois, habits de départ, casque et armure de cuir ; fichiers : `jeu/personnages/apparence.gd`, `jeu/objets/equipement.gd`, `catalogue_objets.gd`, `fenetre_inventaire.gd`) + **sac qui grandit** (12 → 18, 24, 30 cases) ; **3) combat : placement et décor auto** (1 contre 1 = façon Pokémon ; chef, plusieurs ennemis ou compagnons = face à face ; décors prairie / forêt / marais / crypte selon le lieu ; modèles : `outils/captures/combats.gd`, page Combat du site). Décisions : `docs/DECISIONS.md` (08/12 17:00, 17:26, 17:30). ⏳ Drive : plus tard (ton choix). Dépôt privé : à confirmer. **À tester** : F2 puis Tab (Sac → Héros → Journal : tout l'écran, rien ne bouge derrière) ; tirer une caisse (F2, sortie ouest : F une fois, flèche opposée, 4 sens) ; site des choix sur téléphone (toucher une maquette).
- **Branche git : `en-cours`** (pas encore fusionnée dans `main`). Tests : **410/410 réussis**.
- **Monde vivant (en cours, une fonction à la fois) :** ✅ eau animée ; ✅ herbes qui s'écartent (plus visibles, dans le jeu) ; ✅ flaques après la pluie (bac à sable) ; ✅ flaques dans le jeu ; ✅ PNJ et météo (rentrent sous la pluie) ; ✅ petits objets traversables (cailloux, herbes ; ton choix) ; ⏸️ miroir de l'Atelier (avec le grand menu Tab) ; ⬜ pousser/porter. **Version à jouer : `../Odyssey_Stable/Jouer.bat`** (mise à jour à chaque étape vérifiée).
- **Ensuite (décidé, MODE DUO) :** 1) finir l'inachevé ci-dessus et fusionner dans `main` ; 2) **pousser / porter** (bac à sable d'abord ; caisses, rochers, passages secrets, objets de quête, animaux, personnes ; pas de lancer) ; 3) menu du héros à onglets et le prologue d'après la nouvelle bible.

---

## 🗂️ CE QUI EST PRÉVU ET TES IDÉES → `docs/OBJECTIF_V1.md` (parties « ⏭️ PROCHAINES ÉTAPES » et « 💡 IDÉES »). Claude te le rappelle quand tu demandes plusieurs choses à la fois.

---

## 📬 1. TES DEMANDES POUR CLAUDE (écris ici)

> Écris une ligne ici (ou `#*` n'importe où). Claude répond dessous (→), puis la range : décisions → `docs/DECISIONS.md`, demandes finies → `archives/ARCHIVES.md`.

- Le menu Tab : toutes les fenêtres en grand écran, et le jeu en pause.
  → ✅ (Claude, Gemini épuisé) Sac, Héros et Journal prennent tout l'écran (le contenu reste centré) ; le jeu est en pause sous chaque onglet (l'heure et la météo s'arrêtent). Test ajouté (il échoue si on enlève la correction).

- Preparer la possibilité de partager la vstable du jeu (via git), et un collaborateur puis le jouer, et écrire les rapports ici. quand il fini, le seul fichier modifié sera rapports, donc à fusioner, dans le cas ou moi aussi je l'aurais modifié de mon coté, ça dois étre simple, il va juste modifier le fichier rapports.
  → ✅ Prêt. Mode d'emploi : `outils/partage/PARTAGE.md`. Toi : invite son compte GitHub (Settings > Collaborators) et envoie-lui `outils/partage/Installer.bat`. Lui : `Jouer.bat` (met à jour avec la dernière version **stable**, celle qui a passé les tests, puis lance) et `Envoyer_rapport.bat` (n'envoie que `RAPPORTS.md` et ses images). Si vous écrivez tous les deux dans `RAPPORTS.md`, **les deux textes sont gardés** tout seuls ; je fusionne ses rapports au début de chaque séance.

- Question : à ce rithme (calcul à l'aide du fichier de suivi etc) à ce rythme, dans combien de temps, on pourra jouer (que le prologue) avec tous ces fonctionalités necessaires et fonctionelles sans bug + jeu en bonne état, detaillé et réalite.
  → **Estimation (honnête, à ± 50 %)** : d'après `docs/SUIVI_TEMPS.md`, on a travaillé **28 h en 6 jours** (≈ 5 h par jour de séance). Beaucoup de « briques » du prologue sont déjà faites au bac à sable (combat, sac, coffres, sauvegarde, dialogues, boutique, créateur, journal, météo, ombres, pousser/porter). **Il manque surtout le contenu** : l'ouverture animée, les étapes 1 à 10 de l'histoire jouables (scènes, quêtes), le Bois des Murmures et la Crypte (2 nouvelles cartes), le Gardien, le Système, Sept dans l'histoire, le nouvel écran de combat, le grand menu (Tab), puis le polissage et la chasse aux bugs. Je compte **≈ 50 à 80 h de travail**, donc **environ 2 à 4 semaines** au rythme actuel (si on ajoute peu de nouvelles idées en route ; chaque nouvelle fonction repousse d'autant). Je te donnerai un chiffre plus sûr à la sortie de la v0.2. #* rajouter une estimation dans le fichier de temps. On dois fixer les choses qu'on va faire, sinon on va jamais finir, choses que je vais ajouter, on les met de coté à faire après valider une version.
- Question 2 : Quelle serait la/les fonctionalités/detailles qui renderait le jeu encore plus réalite et detaillé, mais qui serait gourmant à faire, et graphiquement.
  → Les plus « payantes » pour le réalisme, du plus rentable au plus coûteux :
    1. **Le vent** (arbres, herbes, linge, fumée des cheminées qui bougent ensemble, plus fort pendant l'orage) : effet énorme, coût moyen (un shader). #* Mettre de coté pour plus tard, et estimation du temps que ça va prendre
    2. **Traces et sol mouillé** : pas dans la boue et la neige qui s'effacent, sol plus sombre et brillant sous la pluie, reflets dans les flaques : coût moyen. #* Pour plus tard
    3. **Lumière qui entre par les fenêtres** dans les maisons, qui tourne avec l'heure : beau, coût moyen. #* à mettre de coté pour plus tard.
    4. **Plus d'animations des personnages** (s'asseoir, manger, travailler, dormir, outils) : très vivant, mais **gourmand** (LPC en a peu, il faut les dessiner ou les assembler). idée à tester que dans un bac à sable, pour plus tard, on va tester si ça sera faissable pour le jeu. non urgent.
    5. **Saisons** (feuilles rousses, neige sur les toits, champs qui changent) : **très gourmand** (chaque décor a besoin de sa version). #* Pour plus tard, si c'est vraiment faissable, et il y en à assez de lpc, on le testera.
    6. **Portraits expressifs** dans les dialogues (joie, colère, peur) : **très gourmand** en dessin, mais donne beaucoup d'âme. #* expression des persos en sois meme? Pour plus tard à tester comme d'hab
    7. **Villageois qui se souviennent** (de tes actes, entre eux, rumeurs) : coût en écriture plus qu'en graphismes.
  Si tu veux, je les mets dans les 💡 IDÉES et on choisit sur le site des choix. #* Oui, exactement, mais c'est idée pas pour maintenatn, mais on peux commancer à faire juste des choix (comme des mini taches que je vais faire quand j'ai le temps, on fait pas le plus gros, mais on prepare la voie)


- « Odyssey_Verif : aucun intérêt de la cacher, je ne vois pas l'utilité, tes tests se font normalement sur Odyssey de base. »
  → ✅ Tu as raison, supprimée. Les tests se font dans `Odyssey`. Il n'y a plus que 2 dossiers (+ `Odyssey_Versions` à la v0.1). Ce qui reste de la correction : ta version stable a **ses propres sauvegardes** et on n'y lance jamais de test.
- « Je te demande plusieurs choses en même temps : où as-tu gardé la liste des choses prévues et des idées ? Je ne les vois pas ici. »
  → Elles étaient dans `docs/OBJECTIF_V1.md`, que tu n'ouvres pas : ma faute. ✅ Maintenant (ta réponse) : tout reste dans `docs/OBJECTIF_V1.md` (« ⏭️ PROCHAINES ÉTAPES » et « 💡 IDÉES »), et je te le rappelle. Tes demandes finies sont rangées dans les archives.

---

## ❓ 2. MES QUESTIONS POUR TOI (réponds sous chaque question)

💬 « Merci de poser les questions de l'histoire ici, en indiquant pour quel dossier elle est, et si elle a été posée par Gemini. » → ✅ Fait : elles sont toutes ci-dessous (avant, elles étaient à la fin de `bible/03_scenario.md`). Réponds sous chacune (→), même en une ligne.

### Histoire (dossier `bible/`)
**Règle (ta réponse) : seulement des questions utiles au chapitre 1 et au développement, rien de prévu pour plus tard.** Les questions H1, H2, H3, H4, H5 et H7 (sur des chapitres futurs) sont retirées. Noté : le nom « les 7 Anciens Héros » va sûrement changer.
- **H6** (`bible/03_scenario.md`, posée par Gemini) : **Gorn** : définir ce qu'il fait et pourquoi, puis qui le finance ; aussi, qui a provoqué la Brèche Rouge. → **À décider par toi**#* j'avais à me faire des propositions, mais ça sera plus tard, quand on reprendra le developpement de l'histoire, demande lui de me faire des propositions ici. → ✅ Noté : quand on reprendra l'histoire, Gemini écrira ici 2-3 propositions pour Gorn et la Brèche Rouge., dans le chat avec des propositions. (La silhouette après le générique : pas nécessaire.)
- ✅ **H8** réglée le 2026-12-07 (Sana survit changée ; Brenna et Tomas gardés en plus de Garin et Elen ; « La lettre jamais envoyée » gardée ; Mirelle, Garrek, Héloïse, Corwin en réserve dans les archives) : voir `docs/DECISIONS.md`.
