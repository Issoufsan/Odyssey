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

### #54 — 💬 ressenti : ordre du coffre et du sac — par Issouf, le 16/12
Ce qu'il dit : l'ordre d'affichage des coffres et du sac a changé.
Ce que Claude a vérifié : avant, le coffre était en haut et le sac dessous. Maintenant, le coffre est à gauche, le sac au milieu et la fiche à droite (trois colonnes, ticket #33).
Ce que Claude propose : **A.** le sac à gauche, le coffre au milieu, la fiche à droite ; **B.** le coffre en haut et le sac dessous, comme avant, avec la fiche à droite ; **C.** garder comme maintenant.
Issouf : **B, le coffre en haut et le sac dessous** (chat, 16/12)

### #53 — 💡 idée : jeter un objet, agrandir — par Issouf, le 16/12
Ce qu'il dit : je ne peux pas agrandir, jeter d'objets.
Ce que Claude a vérifié : jeter un objet n'a jamais existé dans le jeu. Le sac s'agrandit en utilisant une sacoche ou un sac plus grand. À préciser : que veut dire « agrandir » ?
Ce que Claude propose : **A.** une touche pour jeter, avec une confirmation, et l'objet tombe au sol où on peut le reprendre ; **B.** pareil, mais l'objet est détruit. Les objets de quête ne se jettent pas.
Issouf : **B, détruit pour le moment** (chat, 16/12)

### #7 — 💡 ressenti des déplacements — par Abd, le 09/12
Ce qu'il dit : quand il relâche la touche pour avancer, le héros met une fraction de seconde avant de s'arrêter.
Ce que Claude a vérifié : ce n'est pas un bug. Le héros avance **case par case** (32 px, comme Pokémon) : en relâchant, il finit la case commencée (0 à 0,27 s à la marche).
Ce que Claude propose (au choix) :
- **A. Garder** (c'est le style Pokémon / RPG à cases : PNJ, portes, caisses et combats s'alignent sur les cases).
- **B. Plus réactif** : le héros marche un peu plus vite (la case se finit plus tôt), sans rien changer d'autre.
- **C. Déplacement libre** (au pixel, comme Zelda) : gros changement, tout le jeu est construit sur les cases → déconseillé.
Issouf : **A, garder** (site, 11/12 11:57 ; remplace B du 10/12) → ✅ fermé

