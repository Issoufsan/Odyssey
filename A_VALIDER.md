# ✋ À VALIDER PAR ISSOUF

> Les bugs et idées des testeurs qui **changent le jeu** attendent ici ta décision : **Claude ne les traite pas avant.**
> **Le plus simple : le site « Choix d'Odyssey », page « Bugs et idées »** (https://claude.ai/artifact/4feq7MSCFqXJjTCBcxVCqP) : un bouton, l'importance, ton commentaire.
> Ou ici : pour chaque point, écris ta décision et ton commentaire sur la ligne **Issouf :** (✅ oui · ❌ non · ✏️ oui mais… · ⏸️ plus tard).
> Claude lit ce fichier à chaque séance, traite les ✅ / ✏️, puis range le point (décision → `docs/DECISIONS.md`).
> **Traités sans attendre** (ne changent pas le jeu voulu) : plantages, erreurs des journaux, et ce qui est cassé par rapport à ce qui était prévu. Ils apparaissent quand même au tableau.

Format d'un point :
```
### #N — 💡 idée / 🐞 bug — par <testeur>, le <date>
Ce qu'il dit : …
Ce que Claude propose : …
Issouf :
```

---

### #40 — 💬 barre rapide — par Issouf, le 15/12
Ce qu'il dit : la barre rapide cache le héros.
Ce que Claude a vérifié : en bas d'une carte, la caméra s'arrête au bord et le héros descend derrière la barre.
Ce que Claude propose (au choix) :
- **A. La barre passe en haut (conseillé)** : seulement quand le héros est tout en bas de l'écran, comme dans Stardew Valley. Elle reste lisible.
- **B. La barre devient transparente** quand le héros passe derrière. Elle ne bouge pas, mais on la lit moins bien.
- **C. La caméra descend un peu plus** : le héros reste au-dessus de la barre, mais on voit une bande noire sous la carte.
Issouf : **A, la barre passe en haut**, à l'essai : « je vais voir si ça me plaît » (chat, 15/12) → 🔍 fait

### #16 — 🐞 objet porté — par Issouf, le 10/12
Ce qu'il dit : l'objet porté ne se tourne avec le héros que vers la gauche et le bas.
Ce que Claude a vérifié : filmé dans les 4 sens, l'objet reste bien au-dessus de la tête. Mais le seau et le sac n'ont qu'un dessin, de face : le jeu le retourne vers la gauche, et il reste pareil vers la droite et le haut.
Ce que Claude propose (au choix) :
- **A. De vrais dessins (conseillé)** : un dessin de côté et un de dos pour chaque objet à porter (le seau et les sacs aujourd'hui). Aperçu sur le site des choix avant de les mettre dans le jeu.
- **B. Laisser comme ça** : l'objet garde un seul dessin, comme dans beaucoup de jeux du genre.
Issouf : **B, laisser comme ça** (site Équipe, 15/12 15:32) → ✅ fermé

### #8 — 💡 équilibre des combats — par Abd, le 09/12
Ce qu'il dit : « Le système de puissance est à revoir : je suis niveau 1 et je bats un monstre de niveau 2 en quelques coups. »
Ce que Claude a vérifié : dans les bacs à sable de combat, le héros d'essai a la force d'un **niveau 5** (pour tester vite) ; dans le vrai jeu, il démarre au niveau 1. Les monstres de niveau 1 à 2 (gelée, chauve-souris) ont 15 à 20 PV : ils tombent vite exprès (premiers combats). L'équilibrage complet n'est pas encore fait.
Ce que Claude propose (au choix) :
- **A. Plus tard (conseillé)** : l'équilibrage complet (force selon le niveau, monstres plus durs) se fait avec la version 0.3 (combats de la Crypte). On garde la remarque.
- **B. Maintenant, petit réglage** : chaque niveau d'écart rend le monstre plus fort (PV et attaque), et le héros d'essai affiche son vrai niveau (5).
Issouf : ✅ Fermé (site Équipe, 14/12 22:25) : la force de niveau 5 « pour tester vite » n'est plus nécessaire, le mode dieu suffit (à renommer « god », avec des options).

### #7 — 💡 ressenti des déplacements — par Abd, le 09/12
Ce qu'il dit : quand il relâche la touche pour avancer, le héros met une fraction de seconde avant de s'arrêter.
Ce que Claude a vérifié : ce n'est pas un bug. Le héros avance **case par case** (32 px, comme Pokémon) : en relâchant, il finit la case commencée (0 à 0,27 s à la marche).
Ce que Claude propose (au choix) :
- **A. Garder** (c'est le style Pokémon / RPG à cases : PNJ, portes, caisses et combats s'alignent sur les cases).
- **B. Plus réactif** : le héros marche un peu plus vite (la case se finit plus tôt), sans rien changer d'autre.
- **C. Déplacement libre** (au pixel, comme Zelda) : gros changement, tout le jeu est construit sur les cases → déconseillé.
Issouf : **A, garder** (site, 11/12 11:57 ; remplace B du 10/12) → ✅ fermé

