# Rapports de test d'Odyssey

Court exprès. **Version à jouer : `Jouer.bat`** (à jour avec la dernière version qui a passé tous les tests). Les rapports traités sont archivés : Issouf → `archives/rapports_anciens.md`, Yanis → `archives/rapports_yanis.md`. **Règle** : quand tu envoies un nouveau rapport, Claude retire tes anciens points validés (tu les as lus) et les archive.

---

## 🗺️ QUI TESTE QUOI (pour ne pas noter les mêmes bugs)

| | **Yanis** (3 zones) | **Issouf** (tout le reste) |
|---|---|---|
| 1 | **Le vrai jeu (F1) : Valcreux** : village, maisons, portes, PNJ, dialogues, quêtes | **Le village d'essai (F2)** et ses bacs à sable : compagnons (Lysa, Sept), faim, boutique, pousser/porter |
| 2 | **Les combats** (F4, et les monstres rencontrés) | **Le grand menu (Tab)** : sac, héros, journal, barre rapide, équipement |
| 3 | **Les sons et la musique** (tout le jeu) | **Le terminal (²)**, la météo, l'heure, l'Atelier du créateur, les sauvegardes |

Un bug vu hors de sa zone : le noter quand même, en une ligne.

---

## 🧪 À TESTER (version du 08/12, soir)
- **Yanis** : parle à un PNJ → la barre rapide (cases 1 à 4) disparaît pendant le dialogue, puis revient. En combat, le héros regarde l'ennemi.
- **Issouf** : F2, Tab, équipe le casque, l'armure, l'épée → ils se voient sur le héros dans le menu ET sur la carte ; retire-les → ils disparaissent ; porte un objet → l'épée se cache. Le chapeau du héros disparaît sous le casque, et revient quand on l'enlève.
- **Issouf** : F2, porte un objet (seau, sac) → seulement les deux bras levés, plus de « 4 mains ».

---

## ✏️ RAPPORT D'ISSOUF (écris ici)

- Lysa nous suit, mais ce n'est pas naturel ni réaliste : à revoir. *(ta note du 08/12)*
  → ⬜ Noté dans les prochaines étapes (`docs/OBJECTIF_V1.md`) : je regarderai comment font les jeux du genre (distance, petits arrêts, elle regarde autour) avant de changer.
- Pousser : ça marche, avec un bug d'ombre de l'objet poussé. *(ta note)*
  → ✅ Déjà corrigé le 08/12 : l'ombre de la caisse la suit à chaque image (test ajouté). Si tu le revois dans la version d'aujourd'hui, dis-le-moi.

## ✏️ RAPPORT DE YANIS (écris ici)

> **Yanis : écris tes prochains rapports JUSTE EN DESSOUS de cette ligne**, un point par bug (Où / Ce que j'ai fait / Ce que je vois / Ce que j'attendais), images dans `rapports_medias/yanis/`, puis lance `Envoyer_rapport.bat`. Tes zones : voir « QUI TESTE QUOI » en haut.

- ✅ **Rapport du 08/12 bien reçu et pris en compte, merci !** Les 3 points sont traités dans la version du 08/12 soir (à vérifier, voir « À TESTER »).

- *(Exemple)* **Où :** Valcreux, place du village — **Ce que j'ai fait :** j'ai parlé à Elen avec E — **Ce que je vois :** la boîte de dialogue s'ouvre sans nom — **Ce que j'attendais :** voir « Elen » en haut de la boîte.

- Quand il y a un dialogue avec un personnage, on voit l'inventaire en bas et ça peut gâcher le texte !
  → Bien vu : c'est la barre rapide (cases 1 à 4). Elle sera cachée pendant les dialogues. ✅ Corrigé : cachée pendant les dialogues.
- Quand je prends un objet, il y a 4 mains, mdrr ![4 mains](rapports_medias/yanis/Capture d'écran 2026-12-08 195739.png)
  → Vu sur ta capture : en portant le sac, le héros garde ses bras normaux EN PLUS des bras levés. ✅ Corrigé : seulement les bras levés.

- Bug d'image ![combat](rapports_medias/yanis/Capture d'écran 2026-12-08 200659.png)
  → Merci ! Sur la capture, je vois surtout que le héros regarde vers nous au lieu de regarder le chef gobelin. C'est bien ça ? Sinon, dis précisément ce qui ne va pas (où sur l'image). ✅ Vérifié : le héros regarde bien l'ennemi ; seule l'animation « touché » (2 images) le montre de face, c'est la limite des images LPC. Si tu voyais autre chose, dis où sur l'image.
  → Astuce : pour une image, mets la capture dans `rapports_medias/yanis/` et écris son nom dans le lien (sinon elle ne s'affiche pas).

