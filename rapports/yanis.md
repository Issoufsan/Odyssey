# Rapport de Yanis — Odyssey

> **Yanis : écris JUSTE EN DESSOUS de cette ligne**, un point par bug ou remarque. Images dans `rapports_medias/yanis/`, puis lance `Envoyer_rapport.bat`.
> Tes zones de test et ce qu'il y a de nouveau à tester : voir `TABLEAU_EQUIPE.md` (ne le modifie pas, il est mis à jour par l'équipe).
> Format : **Où :** … — **Ce que j'ai fait :** … — **Ce que je vois :** … — **Ce que j'attendais :** …
> **Une idée pour le jeu ?** (fonction, histoire, menu, son…) : écris **Idée :** … — **Pourquoi :** … Chaque idée est lue, et la réponse arrive ici.
> Image : `![description](../rapports_medias/yanis/nom_de_la_capture.png)`
> Les réponses de l'équipe arrivent sous tes points, sur des lignes qui commencent par **→**.


- ✅ **Rapport du 08/12 bien reçu et pris en compte, merci !** Les 3 points sont traités dans la version du 08/12 soir (à vérifier, voir « À TESTER »).

- *(Exemple)* **Où :** Valcreux, place du village — **Ce que j'ai fait :** j'ai parlé à Elen avec E — **Ce que je vois :** la boîte de dialogue s'ouvre sans nom — **Ce que j'attendais :** voir « Elen » en haut de la boîte.

- Quand il y a un dialogue avec un personnage, on voit l'inventaire en bas et ça peut gâcher le texte !
  → Bien vu : c'est la barre rapide (cases 1 à 4). Elle sera cachée pendant les dialogues. ✅ Corrigé : cachée pendant les dialogues.
- Quand je prends un objet, il y a 4 mains, mdrr ![4 mains](../rapports_medias/yanis/Capture d'écran 2026-12-08 195739.png)
  → Vu sur ta capture : en portant le sac, le héros garde ses bras normaux EN PLUS des bras levés. ✅ Corrigé : seulement les bras levés.

- Bug d'image ![combat](../rapports_medias/yanis/Capture d'écran 2026-12-08 200659.png)
  → Merci ! Sur la capture, je vois surtout que le héros regarde vers nous au lieu de regarder le chef gobelin. C'est bien ça ? Sinon, dis précisément ce qui ne va pas (où sur l'image). ✅ Vérifié : le héros regarde bien l'ennemi ; seule l'animation « touché » (2 images) le montre de face, c'est la limite des images LPC. Si tu voyais autre chose, dis où sur l'image.
  → **#1** : mis de côté pour l'instant ; on y reviendra plus tard. Si tu le revois, envoie une nouvelle capture.
  → Astuce : pour une image, mets la capture dans `rapports_medias/yanis/` et écris son nom dans le lien (sinon elle ne s'affiche pas).

