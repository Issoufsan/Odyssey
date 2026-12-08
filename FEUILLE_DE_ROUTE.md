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
- **Mise à jour :** 2026-12-08, 11:05. **Reprise après la pause.** **Mode : DUO.** ENREGISTRÉ jusqu'à `94d748ef`, Odyssey_Stable à jour. Gemini (11:00) : 5 h 83 % (remise à zéro 14:17), semaine 43 %. ✅ ENREGISTRÉ jusqu'à `3efbef53` (faim de Gemini). ✅ **Odyssey_Stable à jour** (`sh outils/mettre_a_jour_stable.sh` après CHAQUE commit vérifié). ✅ **Site des choix refait** (vrai site, grands textes) : https://claude.ai/artifact/4feq7MSCFqXJjTCBcxVCqP (`python outils/fabriquer_choix.py` → `outils/choix_site/`, slug `1db0fe13-4c75-48b6-91e9-091def8c3f32`). ✅ Combat : placement « mélange » + décor selon le lieu (décidé 11:05). ✅ Barre de vie Pokémon pour tous, partout (remplace les cœurs). ✅ Menu d'attaque : B (croix, dessin d'origine) à 2 niveaux : types puis attaques ; ZQSD choisir, E ouvrir/attaquer, A retour, Tab objets, Échap fuir. ⬜ Ensuite : coder l'écran de combat au bac à sable F4. ✅ Gemini : 3 allures pour Jin, Lysa, Sept (`outils/choix_personnages/`), sur la page Personnages. ✅ Jin A, Lysa C ; ✅ Sept AB1 (choisi sur le site). ✅ Bac à sable « Compagnons » (Gemini, relu : F2, sortie est-nord-est). ✅ Rapport du midi traité (ombre de la caisse, musique, rond d'endurance, version stable réparée). ⬜ Gemini : Tab au terminal + barrière de l'énigme plus claire. ❓ Sons à choisir sur le site ; endurance qui s'améliore. ✅ Odyssey_Stable à jour pour tes tests (pousser/porter…). ✅ 3 versions : `sh outils/sortir_version.sh v0.1` à la première grande étape. ⏸️ Ensuite : grand menu (la bulle) + barre T au bac à sable. RESTE : ombre de `tas_de_rondins`, lueur de l'ange, fusion dans `main`. Suivi : https://claude.ai/artifact/G1weQPMvvGGK3a1zAsMKgb. **QUOI TESTER** (`Jouer.bat`) : F2 sortie nord « Faim » ; ² (terminal : aide, meteo pluie, heure 22, pieces 100, soin).
- **Branche git : `en-cours`** (pas encore fusionnée dans `main`). Tests : **397/397 réussis**.
- **Monde vivant (en cours, une fonction à la fois) :** ✅ eau animée ; ✅ herbes qui s'écartent (plus visibles, dans le jeu) ; ✅ flaques après la pluie (bac à sable) ; ⬜ PNJ et météo. Puis ⬜ petits objets traversables ; ⬜ miroir de l'Atelier ; ⬜ pousser/porter. **Version à jouer : `../Odyssey_Stable/Jouer.bat`** (mise à jour à chaque étape vérifiée).
- **Ensuite (décidé, MODE DUO) :** 1) finir l'inachevé ci-dessus et fusionner dans `main` ; 2) **pousser / porter** (bac à sable d'abord ; caisses, rochers, passages secrets, objets de quête, animaux, personnes ; pas de lancer) ; 3) menu du héros à onglets et le prologue d'après la nouvelle bible.

---

## 📬 1. TES DEMANDES POUR CLAUDE (écris ici)

> Écris une ligne ici (ou `#*` n'importe où). Claude répond dessous (→), puis la range : décisions → `docs/DECISIONS.md`, demandes finies → `archives/ARCHIVES.md`.
- "Je viens de créer Odyssey_Verif pour tester à côté de ta version plutôt que dedans, et je la range maintenant dans un dossier caché de Windows, hors de tes dossiers de projets." Aucun interet de la cacher, je ne vois juste pas l'utilité, tes tests ce font normalement sur odyssey de base.
- « Demander à Gemini de proposer des designs des persos (inspirés des mangas), les voir dans le bac à sable. »
  → ✅ En cours : Gemini a fait 3 allures pour Jin, Lysa et Sept (page Personnages du site des choix). Tes choix : **Jin A, Lysa C (capuche au ch. 1), Sept = mélange A + B** (Gemini prépare 2 mélanges). ⬜ Ensuite : Gemini propose d'autres persos, plus marqués manga, et les personnages choisis sont posés au **village d'essai (F2)** pour les voir bouger dans le jeu.
- « Tester le/les persos qui nous suivent (accompagnants). On aura un plus large choix d'interactions avec eux. »
- « Travailler sur le combat avec des accompagnants dès maintenant. »
- « Quand on démarre un combat accompagné, on peut choisir avec qui attaquer en premier. »
  → ✅ Noté, on les fait ensemble : un **bac à sable « Compagnons »** (un compagnon qui suit le héros, lui parler, lui donner un objet) puis le **combat à plusieurs** dans le nouvel écran (croix ZQSD, ordre des tours). ✅ Tes réponses : le **chef d'équipe** (choisi hors combat) attaque en premier ; au bac à sable : il suit, on lui parle, on lui donne un objet, on lui dit d'attendre. Son équipement : je propose un onglet **« Équipe »** dans le grand menu (Tab) (question dans le chat).
- ❯ Il manque des choses pour le site de choix que j'ai demandé, mais tu n'as
  pas faite. Et tu as oublié gemini, encore une fois, pourtant c'est très important.
  → Pardon pour Gemini : j'ai fait les maquettes seul. ✅ Il travaille maintenant sur les allures des personnages (page Personnages). Commenter sur le site : c'est possible sans rien construire (les commentaires de claude.ai, voir ma réponse dans le chat).

- « On avait dit que Odyssey_Stable est pour que je teste le jeu pendant que vous travaillez, mais tu n'appliques pas l'idée. Comment font les vrais devs ? »
  → Tu as raison : elle était bloquée à hier soir. Les studios font pareil que notre idée : les testeurs ne reçoivent qu'une version qui a passé **tous** les tests (« build stable »), mise à jour toute seule à chaque étape. ✅ Fait : `outils/mettre_a_jour_stable.sh` met `Odyssey_Stable` à jour seulement si les tests sont tous réussis ; c'est maintenant dans ma liste de vérification (point 7) et dans ma mémoire. ✅ Mise à jour ce matin (`3efbef53`). Le rendre 100 % automatique (après chaque enregistrement) a été refusé par la sécurité de Claude Code : tu peux l'autoriser si tu veux.
plusierus choix:
On cree 3 versions du jeu + les archives ( ou comment font les dev, pour étre mieux organise, moi je propose, tu peux me corriger) La version sur la quelle vous travaillez, la version sur la quelle moi je test les bugs, après que vous ellez fait vos testes sur votre version, puis la version du jeu, qui est validé et mise à jour utiniquement lors qu'on à realisé une grande étape (ex les versions du jeu 0.1 etc)
  → ✅ Ton idée est celle des studios (« dev / test / sortie »). Fait : `Odyssey` = travail, `Odyssey_Stable` = ton test, `../Odyssey_Versions/v0.1…` = versions validées (`outils/sortir_version.sh`, étiquette git), seulement quand tu décides d'une grande étape.


- « Le fichier commence à être long, à ranger. Tu as ignoré plusieurs fois cette ligne, pourquoi ? »
  → Pardon : je répondais aux nouvelles lignes et je sautais celle-là, car elle n'avait pas de réponse « → » à compléter. ✅ Rangé : les demandes finies sont dans `archives/ARCHIVES.md`, les étapes finies de la reprise aussi.
- ⬜ À coder (décidé) : **F = porter / poser** ; **Tab = grand menu** (la bulle) et **T = barre rapide** ; jauge d'**endurance** au choix (rond ou barre) ; combat : PM + attaque spéciale + plusieurs cibles + effets (avec le nouvel écran, à choisir sur le site des choix).

- Je te demande plsusieurs choses en meme temps, tu ne peux pas tous les faire, alors ou as tu gardé la liste des choses prevu et idées? je les vois pas ici? 
- IDEE et ameliorations pour plus tard ou lorsque vous étes en mode auto.
effects lummineux (ex: lampes qui s'allument et s'eteignent sur certains lieux, routes). Ameliorer les effects en general, en bac à sable d'abord bien sur.
---

## ❓ 2. MES QUESTIONS POUR TOI (réponds sous chaque question)

💬 « Merci de poser les questions de l'histoire ici, en indiquant pour quel dossier elle est, et si elle a été posée par Gemini. » → ✅ Fait : elles sont toutes ci-dessous (avant, elles étaient à la fin de `bible/03_scenario.md`). Réponds sous chacune (→), même en une ligne.

### Histoire (dossier `bible/`)
**Règle (ta réponse) : seulement des questions utiles au chapitre 1 et au développement, rien de prévu pour plus tard.** Les questions H1, H2, H3, H4, H5 et H7 (sur des chapitres futurs) sont retirées. Noté : le nom « les 7 Anciens Héros » va sûrement changer.
- **H6** (`bible/03_scenario.md`, posée par Gemini) : **Gorn** : définir ce qu'il fait et pourquoi, puis qui le finance ; aussi, qui a provoqué la Brèche Rouge. → **À décider par toi**#* j'avais à me faire des propositions, mais ça sera plus tard, quand on reprendra le developpement de l'histoire, demande lui de me faire des propositions ici. → ✅ Noté : quand on reprendra l'histoire, Gemini écrira ici 2-3 propositions pour Gorn et la Brèche Rouge., dans le chat avec des propositions. (La silhouette après le générique : pas nécessaire.)
- ✅ **H8** réglée le 2026-12-07 (Sana survit changée ; Brenna et Tomas gardés en plus de Garin et Elen ; « La lettre jamais envoyée » gardée ; Mirelle, Garrek, Héloïse, Corwin en réserve dans les archives) : voir `docs/DECISIONS.md`.
