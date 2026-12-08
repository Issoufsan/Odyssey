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
- **Mise à jour :** 2026-12-08, 10:15. **⏸️ PAUSE demandée par l'utilisateur.** **Mode : DUO.** ENREGISTRÉ jusqu'à `94d748ef`, Odyssey_Stable à jour. Gemini 5 h 83 %, semaine 43 %. ✅ ENREGISTRÉ jusqu'à `3efbef53` (faim de Gemini). ✅ **Odyssey_Stable à jour** (`sh outils/mettre_a_jour_stable.sh` après CHAQUE commit vérifié). ✅ **Site des choix refait** (vrai site, grands textes) : https://claude.ai/artifact/4feq7MSCFqXJjTCBcxVCqP (`python outils/fabriquer_choix.py` → `outils/choix_site/`, slug `1db0fe13-4c75-48b6-91e9-091def8c3f32`). ❓ En attente : l'écran de combat (A, B, C). ⏸️ Ensuite : grand menu (la bulle) + barre T au bac à sable. RESTE : ombre de `tas_de_rondins`, lueur de l'ange, fusion dans `main`. Suivi : https://claude.ai/artifact/G1weQPMvvGGK3a1zAsMKgb. **QUOI TESTER** (`Jouer.bat`) : F2 sortie nord « Faim » ; ² (terminal : aide, meteo pluie, heure 22, pieces 100, soin).
- **Branche git : `en-cours`** (pas encore fusionnée dans `main`). Tests : **397/397 réussis**.
- **Monde vivant (en cours, une fonction à la fois) :** ✅ eau animée ; ✅ herbes qui s'écartent (plus visibles, dans le jeu) ; ✅ flaques après la pluie (bac à sable) ; ⬜ PNJ et météo. Puis ⬜ petits objets traversables ; ⬜ miroir de l'Atelier ; ⬜ pousser/porter. **Version à jouer : `../Odyssey_Stable/Jouer.bat`** (mise à jour à chaque étape vérifiée).
- **Ensuite (décidé, MODE DUO) :** 1) finir l'inachevé ci-dessus et fusionner dans `main` ; 2) **pousser / porter** (bac à sable d'abord ; caisses, rochers, passages secrets, objets de quête, animaux, personnes ; pas de lancer) ; 3) menu du héros à onglets et le prologue d'après la nouvelle bible.

---

## 📬 1. TES DEMANDES POUR CLAUDE (écris ici)

> Écris une ligne ici (ou `#*` n'importe où). Claude répond dessous (→), puis la range : décisions → `docs/DECISIONS.md`, demandes finies → `archives/ARCHIVES.md`.

- « On avait dit que Odyssey_Stable est pour que je teste le jeu pendant que vous travaillez, mais tu n'appliques pas l'idée. Comment font les vrais devs ? »
  → Tu as raison : elle était bloquée à hier soir. Les studios font pareil que notre idée : les testeurs ne reçoivent qu'une version qui a passé **tous** les tests (« build stable »), mise à jour toute seule à chaque étape. ✅ Fait : `outils/mettre_a_jour_stable.sh` met `Odyssey_Stable` à jour seulement si les tests sont tous réussis ; c'est maintenant dans ma liste de vérification (point 7) et dans ma mémoire. ✅ Mise à jour ce matin (`3efbef53`). Le rendre 100 % automatique (après chaque enregistrement) a été refusé par la sécurité de Claude Code : tu peux l'autoriser si tu veux.
- « Le fichier commence à être long, à ranger. Tu as ignoré plusieurs fois cette ligne, pourquoi ? »
  → Pardon : je répondais aux nouvelles lignes et je sautais celle-là, car elle n'avait pas de réponse « → » à compléter. ✅ Rangé : les demandes finies sont dans `archives/ARCHIVES.md`, les étapes finies de la reprise aussi.
- ⬜ À coder (décidé) : **F = porter / poser** ; **Tab = grand menu** (la bulle) et **T = barre rapide** ; jauge d'**endurance** au choix (rond ou barre) ; combat : PM + attaque spéciale + plusieurs cibles + effets (avec le nouvel écran, à choisir sur le site des choix).

---

## ❓ 2. MES QUESTIONS POUR TOI (réponds sous chaque question)

💬 « Merci de poser les questions de l'histoire ici, en indiquant pour quel dossier elle est, et si elle a été posée par Gemini. » → ✅ Fait : elles sont toutes ci-dessous (avant, elles étaient à la fin de `bible/03_scenario.md`). Réponds sous chacune (→), même en une ligne.

### Histoire (dossier `bible/`)
**Règle (ta réponse) : seulement des questions utiles au chapitre 1 et au développement, rien de prévu pour plus tard.** Les questions H1, H2, H3, H4, H5 et H7 (sur des chapitres futurs) sont retirées. Noté : le nom « les 7 Anciens Héros » va sûrement changer.
- **H6** (`bible/03_scenario.md`, posée par Gemini) : **Gorn** : définir ce qu'il fait et pourquoi, puis qui le finance ; aussi, qui a provoqué la Brèche Rouge. → **À décider par toi**, dans le chat avec des propositions. (La silhouette après le générique : pas nécessaire.)
- ✅ **H8** réglée le 2026-12-07 (Sana survit changée ; Brenna et Tomas gardés en plus de Garin et Elen ; « La lettre jamais envoyée » gardée ; Mirelle, Garrek, Héloïse, Corwin en réserve dans les archives) : voir `docs/DECISIONS.md`.
