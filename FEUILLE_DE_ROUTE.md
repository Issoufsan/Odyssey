# Feuille de route d'Odyssey

**Notre fichier pour communiquer**, gardé **court** : seulement ce qui bouge. Claude le lit à chaque étape.
Écris tes demandes en partie 1 (ou n'importe où avec `#*`), ou sur le site **Odyssey** (Feuille de route > Ajouter / Commenter). Tes rapports de test : `rapports/issouf.md`.
**Les sites** : [Odyssey](https://claude.ai/artifact/G1weQPMvvGGK3a1zAsMKgb) (principal) · [Choix](https://claude.ai/artifact/4feq7MSCFqXJjTCBcxVCqP) · [Équipe](https://claude.ai/artifact/E5tYeLGVPT1y38VLJR1Vzs).

**Les autres fichiers** (Claude ne les relit qu'au besoin, pour économiser les tokens) :
- `docs/OBJECTIF_V1.md` : contenu de la v1, les versions, où on en est, les idées, les règles de travail ;
- `docs/DECISIONS.md` : toutes les décisions prises ; `archives/ARCHIVES.md` : les anciennes demandes et l'historique ;
- `bible/00_document_maitre.md` : copie de ton document maître (Drive), la source de l'histoire.

**Légende :** ✅ fait · 🔨 en cours · ⬜ à faire · ⏸️ mis de côté · 💬 ta demande, traitée

---

## 📍 REPRISE → déplacée dans `docs/REPRISE.md` (pour Claude et Gemini ; tu n'as pas besoin de la lire) → 💬 ta note du 09/12 : fait, et sans ralentir (je lis ce fichier directement).

---

## 🗂️ CE QUI EST PRÉVU ET TES IDÉES → `docs/OBJECTIF_V1.md` (parties « ⏭️ PROCHAINES ÉTAPES » et « 💡 IDÉES »). Claude te le rappelle quand tu demandes plusieurs choses à la fois.

---

## 🔔 RAPPEL : À FAIRE DE TA PART (Issouf)
- **Essai des tickets GitHub** (dans ta VM Linux) : 1. crée un 2e compte GitHub (une autre adresse e-mail) ; 2. invite-le sur `Issoufsan/Odyssey` (Settings > Collaborators) ; 3. dis-moi son nom : je crée le testeur « Test » (hors classement) ; 4. dans la VM, installe comme un testeur (`linux/Installer.sh`, prénom `test`) ; 5. lance `Signaler.sh`, envoie un faux bug avec une image ; 6. dis-moi si c'était simple.
- **Décider #7 et #8** (idées d'Abd : arrêt du héros, force des monstres) : site des choix, page « Bugs et idées ».
- **Denis et Nassim** (une fois chacun) :
  1. Demande-leur leur **compte GitHub** (à créer sur github.com s'ils n'en ont pas), puis GitHub > `Issoufsan/Odyssey` > Settings > Collaborators > « Add people ».
  2. Envoie-leur `outils/partage/windows/Installer.bat` (Linux : `outils/partage/linux/Installer.sh`) et `outils/partage/LISEZ-MOI_TESTEUR.md`. Ils installent Git et Godot 4.7, acceptent l'invitation, lancent `Installer.bat` et tapent leur prénom.
- **Yanis** (une fois) : envoie-lui le NOUVEAU `outils/partage/Mettre_a_jour.bat` ; il le met dans son dossier du jeu (à la place de l'ancien) et le lance. Ensuite `Jouer.bat` comme d'habitude. Son rapport est dans `rapports\yanis.md`.
- **Toi** : tes notes vont dans `rapports/issouf.md`.

---

## 📬 1. TES DEMANDES POUR CLAUDE (écris ici)

> Écris une ligne ici (ou `#*` n'importe où). Claude répond dessous (→), puis la range : décisions → `docs/DECISIONS.md`, demandes finies → `archives/ARCHIVES.md`.

(Rien en attente : tes demandes précédentes sont faites et rangées dans `archives/ARCHIVES.md`, le 09/12.)

---

## ❓ 2. MES QUESTIONS POUR TOI (réponds sous chaque question)

💬 « Merci de poser les questions de l'histoire ici, en indiquant pour quel dossier elle est, et si elle a été posée par Gemini. » → ✅ Fait : elles sont toutes ci-dessous (avant, elles étaient à la fin de `bible/03_scenario.md`). Réponds sous chacune (→), même en une ligne.

### Histoire (dossier `bible/`)
**Règle (ta réponse) : seulement des questions utiles au chapitre 1 et au développement, rien de prévu pour plus tard.** Les questions H1, H2, H3, H4, H5 et H7 (sur des chapitres futurs) sont retirées. Noté : le nom « les 7 Anciens Héros » va sûrement changer.
- **H6** (`bible/03_scenario.md`, posée par Gemini) : **Gorn** : définir ce qu'il fait et pourquoi, puis qui le finance ; aussi, qui a provoqué la Brèche Rouge. → **À décider par toi**#* j'avais à me faire des propositions, mais ça sera plus tard, quand on reprendra le developpement de l'histoire, demande lui de me faire des propositions ici. → ✅ Noté : quand on reprendra l'histoire, Gemini écrira ici 2-3 propositions pour Gorn et la Brèche Rouge., dans le chat avec des propositions. (La silhouette après le générique : pas nécessaire.)
- ✅ **H8** réglée le 2026-12-07 (Sana survit changée ; Brenna et Tomas gardés en plus de Garin et Elen ; « La lettre jamais envoyée » gardée ; Mirelle, Garrek, Héloïse, Corwin en réserve dans les archives) : voir `docs/DECISIONS.md`.
