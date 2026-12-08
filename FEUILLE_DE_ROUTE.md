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
- **Mise à jour :** 2026-12-08, 14:05. **Mode : DUO.** Gemini : 5 h = 51 % (remise à zéro 14:17), semaine = 36 %. ✅ Étape « finir l'inachevé » : flaques dans le jeu (Gemini), ombre des rondins, ange plus délavé, caisse jamais sur l'eau, fatigue en poussant, terminal xp/sprint/force/invincible/dieu (Gemini), village d'essai allégé. Tests 419/419. 🔨 Gemini : nom des objets au sol, nom du PNJ dans la boîte, apparence de Sept. ⬜ Ensuite : panneau « Voyager » ; tailles de texte des menus ; fenêtre « donner » ; message caché par la fiche ; tirer + rune ; réponses aux 2 questions. Miroir : avec le grand menu (Tab).
- **Branche git : `en-cours`** (pas encore fusionnée dans `main`). Tests : **410/410 réussis**.
- **Monde vivant (en cours, une fonction à la fois) :** ✅ eau animée ; ✅ herbes qui s'écartent (plus visibles, dans le jeu) ; ✅ flaques après la pluie (bac à sable) ; ✅ flaques dans le jeu ; ✅ PNJ et météo (rentrent sous la pluie) ; ✅ petits objets traversables (cailloux, herbes ; ton choix) ; ⏸️ miroir de l'Atelier (avec le grand menu Tab) ; ⬜ pousser/porter. **Version à jouer : `../Odyssey_Stable/Jouer.bat`** (mise à jour à chaque étape vérifiée).
- **Ensuite (décidé, MODE DUO) :** 1) finir l'inachevé ci-dessus et fusionner dans `main` ; 2) **pousser / porter** (bac à sable d'abord ; caisses, rochers, passages secrets, objets de quête, animaux, personnes ; pas de lancer) ; 3) menu du héros à onglets et le prologue d'après la nouvelle bible.

---

## 🗂️ CE QUI EST PRÉVU ET TES IDÉES → `docs/OBJECTIF_V1.md` (parties « ⏭️ PROCHAINES ÉTAPES » et « 💡 IDÉES »). Claude te le rappelle quand tu demandes plusieurs choses à la fois.

---

## 📬 1. TES DEMANDES POUR CLAUDE (écris ici)

> Écris une ligne ici (ou `#*` n'importe où). Claude répond dessous (→), puis la range : décisions → `docs/DECISIONS.md`, demandes finies → `archives/ARCHIVES.md`.

- Question : à ce rithme (calcul à l'aide du fichier de suivi etc) à ce rythme, dans combien de temps, on pourra jouer (que le prologue) avec tous ces fonctionalités necessaires et fonctionelles sans bug + jeu en bonne état, detaillé et réalite.
- Question 2 : Quelle serait la/les fonctionalités/detailles qui renderait le jeu encore plus réalite et detaillé, mais qui serait gourmant à faire, et graphiquement.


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
