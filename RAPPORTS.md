# Rapports de test d'Odyssey

Court exprès : seulement **quoi tester**, **ce qui a changé** et **les questions sur le test**. Les anciens rapports : `archives/rapports_anciens.md`.
**Version à jouer : `../Odyssey_Stable/Jouer.bat`** (raccourci sur ton Bureau : « Jouer à Odyssey »). **Tes rapports : ici seulement** (dans `Odyssey_Stable`, `Mon_rapport.bat` ouvre ce fichier). Tes images et vidéos collées ici vont toutes seules dans `rapports_medias/` (sur ton PC seulement). Une fois un rapport traité, ses fichiers sont gardés dans `rapports_medias/historique/<date>/` (jamais supprimés).

---

## 🧪 À TESTER (mis à jour à chaque étape)

**Nouveau : F3 à F10 vont directement dans un bac à sable** : F3 principal · F4 combat · F5 dialogues · F6 météo · F7 boutique · F8 sauvegarde · F9 horaires · F10 scènes animées.

1. **Monstres qui « volaient »** (ta capture) : F3, va à l'arène (en haut à droite). → Les mannequins ont les pieds sur leur ombre. Pareil pour les monstres de F4.
2. **Flaques après la pluie** (Gemini, relu) : F6, touche 3 (pluie) → des flaques bleu-gris apparaissent peu à peu sur la terre, avec des ronds de gouttes. Touche 1 (clair) puis F12 → elles sèchent et disparaissent en 1 à 2 h de jeu.
![alt text](rapports_medias/flaques_pluie.png) oui, mais que sur le sable, et mais il manque des flasques plus grandes que d'autres, et sur l'herbe, plus realite etc, à ameliorer, mais comme ça c'est déjà bien, tu peux le metre en attante et faire autre chose (ex: mecanique de porter pousser)
→ ⏸️ Mis en attente (à faire plus tard : tailles variées, aussi sur l'herbe). Je passe à pousser / porter.
3. **Herbes qui s'écartent** : F3, en bas à droite (sous le chemin, de l'autre côté du pont) : ce sont bien les « petites herbes au sol » que tu as vues. Marche dedans : elles se penchent loin de toi. → Je sais qu'elles se voient mal : je vais prendre un dessin d'herbe plus haut et plus visible.
Oui, j'ai testé, les herbes bougent, il manque juste que, ils soivent plus serrés, donc plus réalite.
→ ⏸️ Noté : touffes plus serrées, plus tard.
4. **Menu pause** : en jeu, Échap → Reprendre, Sauvegarder, Journal, Réglages, Retour au menu principal.
Oui, ça marche
→ ✅ Merci.
5. **Dialogues à choix** : F5. Pell (3 réponses, ♥ ou 💢), Dame Horace (touche 1 ou 2 puis reparle-lui), Nella (touche 3 deux fois, puis un choix « confidence »), J puis → deux fois : onglet « Liens ».
Oui, selon si il pleut elle repond diferement. Menu liens, devrais étre classé, ou pouvoir choisir classé avec des filtres.
→ ⏸️ Noté : onglet « Liens » trié, avec des filtres (par lieu, par palier…). Plus tard.

## ✨ AJOUTÉ / CHANGÉ (depuis ton dernier test)
- Touches F3 à F10 (bacs à sable directs).
- Monstres et mannequins : pieds posés sur leur ombre.
- Flaques après la pluie (bac à sable météo).
- Herbes qui s'écartent (bac à sable principal).
- Déjà là : eau animée (✅ validée par toi), menu pause, dialogues à choix.

## ❓ QUESTIONS SUR LE TEST
- Les flaques : assez visibles, trop petites ?
C'est quoi des flaques ?
→ Les petites mares d'eau qui restent par terre après la pluie (les taches bleu-gris de ta capture).

---

## ✏️ PROCHAIN RAPPORT (écris ici)
- Quand je suis dans le menu Fenetre du systeme, et j'appuis ECHAP, le jeu se met en pause aussi.
  → 🐛 Bug confirmé : Échap ferme la fenêtre ET ouvre la pause. À corriger (Gemini, relu par moi).
- dans le bac à sable, toujour savoir ou on est (ecrit), aficher ou ramene chaque touche aussi.
  → 🔨 Prévu : le nom du lieu et l'aide des touches toujours affichés dans chaque bac à sable.
- dans certains bac à sable, les meteo ne se declanchent pas, c'est fait exprès? 
  → Non : seuls 3 lieux la gèrent. 🔨 Décidé : météo dans tous les lieux dehors ; le bac météo (F6) sert à voir ses effets sur la carte.

![alt text](rapports_medias/image.png) Le chat, ombre et positon pas realiste
  → 🔨 Vu : son ombre est loin sous lui, on dirait qu'il flotte. À corriger.
![alt text](rapports_medias/image-1.png) et plein d'elements sans ombre.
  → 🔨 Décidé : une ombre douce sous tout ce qui est posé (meubles, coffres, tonneaux, buissons, objets, animaux).
<video controls src="rapports_medias/Enregistrement de l'écran 2026-12-07 235911.mp4" title="Title"></video> mouvement et position toujours pas naturelle, et animation lors q'uon rentre dans le catre absent.
  → 🔨 Vu dans ta vidéo : le portillon ne s'ouvre pas et se dessine sur les jambes du héros ; les mannequins sont figés contre la clôture. Décidé : portillon qui s'ouvre et se referme, mannequins qui bougent un peu.
---

## 📋 RAPPORT DU 2026-12-07 (soir) : tes remarques et mes réponses (→)
*(Images et vidéos de ce rapport : `rapports_medias/historique/2026-12-07_soir/`, numérotées comme les points ci-dessous.)*

1. **Menu : le carré noir s'agrandit sur « Aller à une étape de l'histoire ».** → ✅ Corrigé : les flèches ► ◄ allongeaient la ligne. Maintenant tous les choix ont la même largeur, prévue pour le plus long avec ses flèches. Nouveau test `test_cadre_ne_change_pas_de_largeur`.
2. **Vidéo 1 (le héros dans une touffe) : « Problème visible ».** → Je pense que c'est le même bug que la vidéo 2 (la touffe dessinée sur le corps du héros), corrigé ci-dessous. Si c'était autre chose, dis-le-moi.
3. **Image du loup.** → Je vois le loup un peu au-dessus de son ombre, avec une 2e grande ombre sous lui. À corriger avec l'écran de combat (point 9).
4. **Les monstres qui te repèrent.** → Merci ! Aujourd'hui, un monstre voit à 5 cases devant lui (un cône d'environ 120°) et entend le héros qui COURT à 2 cases, même de dos. Ton idée : de dos, il repère moins bien, et ça change selon le monstre (le loup flaire, la chauve-souris entend…). → Je te pose la question dans le chat.
5. **Points non répartis après un niveau.** → Tu peux les répartir quand tu veux avec la touche **C** (fenêtre du Système). Je l'ajouterai dans l'aide à l'écran pour qu'on le sache.
6. **Fuir marche ou pas : les conditions.** → Chance de fuir = 60 %, + 5 % par point de vitesse d'avance sur l'ennemi le plus rapide (entre 25 et 95 %). **Contre un boss : jamais.** Je l'afficherai à côté de « Fuir » (ex. « Fuir (70 %) » ou « Impossible : boss »).
7. **Texte « (aucune condition : ce qu'elle dit sinon) » / « (palier : Connaissance) ».** → C'est voulu, mais seulement dans le **bac à sable des dialogues** (F5) : ça montre quelle condition a choisi la réplique. Ça n'existe pas dans le vrai jeu.
8. **L'herbe qui bouge : toujours pas vue + vidéo 2 « plusieurs problèmes » + pas d'ombres.** → En zoomant ta vidéo : elle bougeait, mais trop peu (17°) ; et en sortant d'une touffe vers le BAS, la touffe restait dessinée **sur le ventre du héros**. ✅ Corrigé : elle penche plus (26°) avec un petit « ressort » qui se remarque, elle passe derrière le héros quand il descend, et chaque touffe a son **ombre**. 2 nouveaux tests.
9. **Écran des attaques à refaire (style Pokémon), noms et choix des attaques, Éclair et Lame ardente au début, l'arme qu'on ne voit pas, les enchantements, le menu sans potion, la vie au-delà de 3 cœurs.** → De gros choix : je te fais des propositions dans le chat (MODE DUO), puis je range tes décisions. Rien n'est codé avant ta validation.

