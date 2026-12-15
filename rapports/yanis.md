# Rapport de Yanis — Odyssey

<!-- DÉBUT : CE QUE TU DOIS TESTER (écrit par l'équipe, ne pas modifier) -->
<!-- reponses:8 (compteur de l'équipe, ne pas modifier) -->
## 🎯 Ce que tu dois tester

**Nouveau dans cette version (version du 15/12) :**
- les monstres ont chacun leur caractère, et on peut dormir jusqu'à l'heure voulue. Dis ce qui te semble trop facile, trop dur ou bizarre.
- F4, lance un combat contre un seul monstre → le héros et le monstre sont face à face, à la même hauteur (ton point #1 : ton avis compte).
- les bulles au-dessus des personnages (cœur, colère, sommeil, « ! » et « ? » de quête) sont maintenant dans une petite bulle blanche.
- parle à un PNJ → la barre rapide (cases 1 à 4) disparaît pendant le dialogue, puis revient. En combat, le héros regarde l'ennemi.

**✅ Déjà validé par l'équipe, ton avis compte** (essaie si tu veux) :
- #3 La barre rapide cache le texte des dialogues
- #2 « 4 mains » quand on porte un objet
- #1 En combat, le héros ne regarde pas l'ennemi

🗺️ **Toutes les zones sont libres** : teste ce que tu veux, dans l'ordre que tu veux. La liste, avec « comment tester », est dans le site `EQUIPE`.

## ✍️ Écris ton rapport JUSTE EN DESSOUS
Le plus simple : site `EQUIPE`, onglet « Mes rapports » (Chrome ou Edge). Ou ici : un point par bug ou idée (où, ce que tu as fait, ce que tu vois, ce que tu attendais) ; images dans `rapports_medias/yanis/`. Puis lance `Envoyer_rapport`. Les réponses arrivent sous tes points (lignes →).
<!-- FIN : CE QUE TU DOIS TESTER -->

- ✅ **Rapport du 08/12 bien reçu et pris en compte, merci !** Les 3 points sont traités dans la version du 08/12 soir (à vérifier, voir « À TESTER »).

- *(Exemple)* **Où :** Valcreux, place du village — **Ce que j'ai fait :** j'ai parlé à Elen avec E — **Ce que je vois :** la boîte de dialogue s'ouvre sans nom — **Ce que j'attendais :** voir « Elen » en haut de la boîte.

- Quand il y a un dialogue avec un personnage, on voit l'inventaire en bas et ça peut gâcher le texte !
  → Bien vu : c'est la barre rapide (cases 1 à 4). Elle sera cachée pendant les dialogues. ✅ Corrigé : cachée pendant les dialogues.
  → (14/12) Vérifié et fermé (#3). Si tu le revois, écris « pas réglé » ici.
- Quand je prends un objet, il y a 4 mains, mdrr ![4 mains](../rapports_medias/yanis/Capture d'écran 2026-12-08 195739.png)
  → Vu sur ta capture : en portant le sac, le héros garde ses bras normaux EN PLUS des bras levés. ✅ Corrigé : seulement les bras levés.
  → (14/12) Vérifié et fermé (#2). Si tu le revois, écris « pas réglé » ici.

- Bug d'image ![combat](../rapports_medias/yanis/Capture d'écran 2026-12-08 200659.png)
  → Merci ! Sur la capture, je vois surtout que le héros regarde vers nous au lieu de regarder le chef gobelin. C'est bien ça ? Sinon, dis précisément ce qui ne va pas (où sur l'image). ✅ Vérifié : le héros regarde bien l'ennemi ; seule l'animation « touché » (2 images) le montre de face, c'est la limite des images LPC. Si tu voyais autre chose, dis où sur l'image.
  → **#1** : mis de côté pour l'instant ; on y reviendra plus tard. Si tu le revois, envoie une nouvelle capture.
  → **Nouveau (10/12)** : tu avais raison. Le combat « façon Pokémon » (en diagonale) est retiré : tous les combats seront en **face à face**, avec un fond qui correspond à la zone. Ton avis sera le bienvenu quand ce sera dans ta version.
  → Astuce : pour une image, mets la capture dans `rapports_medias/yanis/` et écris son nom dans le lien (sinon elle ne s'affiche pas).

<!-- DÉBUT : TES ANCIENS RAPPORTS (déjà traités, ne pas modifier) -->
## 📁 Tes anciens rapports (déjà traités)

(Aucun pour l'instant.)
<!-- FIN : TES ANCIENS RAPPORTS -->
