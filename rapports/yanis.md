# Rapport de Yanis — Odyssey

<!-- DÉBUT : CE QUE TU DOIS TESTER (écrit par l'équipe, ne pas modifier) -->
## 🎯 Ce que tu dois tester

**Nouveau dans cette version (version du 08/12, soir) :**
- parle à un PNJ → la barre rapide (cases 1 à 4) disparaît pendant le dialogue, puis revient. En combat, le héros regarde l'ennemi.

### 🏘️ Le vrai jeu : Valcreux (village, maisons, PNJ, quêtes) (F1)

**Y aller :** `F1` (ou `²` puis `aller valcreux`).

**À faire :**

1. Marche vers le nord-ouest jusqu'au ruisseau et traverse le pont de bois.
2. Va vers la place centrale (le puits) et parle à plusieurs villageois avec `E`.
3. Entre dans les maisons ouvertes (Boulangerie, Auberge, Chapelle, Forge, Échoppe, Chez Maître Aldren) avec `E` devant la porte.
4. Appuie sur `F12` plusieurs fois pour avancer de 2 heures à chaque appui et observer le village le soir.
5. Sors par le nord (La Lisière), l'est (La Vieille Route) ou le sud (Champs et moulin).

**Tu dois voir :** Les villageois changent d'activité selon l'heure, les lampadaires s'allument la nuit, les maisons ouvertes chargent leur intérieur et la sortie ramène vers la bonne zone.

**C'est un bug si :** Un PNJ reste bloqué dans un mur ou un arbre ; tu marches sur l'eau hors du pont ; une porte ouverte ne fonctionne pas avec `E`.

### ⚔️ Combat (F4)

**Y aller :** `F4` (ou `F2` puis sortie sud-ouest, ou `²` puis `aller bac combat`).

**À faire :**

1. Marche dans les hautes herbes en haut à gauche pour déclencher un combat au hasard.
2. Approche un monstre visible par derrière et appuie sur `E` (ou touche-le) pour prendre l'avantage.
3. Laisse un autre monstre te voir dans son cône de vision et te toucher.
4. Essaie de fuir un combat, puis appuie sur `C` pour vérifier la fenêtre du Système.
5. Bats un monstre, puis appuie 3 fois sur `F12` (+6 heures) pour voir s'il réapparaît.

**Tu dois voir :** L'attaque par derrière te fait jouer en premier ; pris de face ou dans le dos, l'ennemi commence ; après une fuite, tes PV restent tels quels ; après 6 heures, les monstres battus reviennent.

**C'est un bug si :** L'écran de combat reste bloqué ; tes PV remontent tout seuls après une fuite ; les touches d'attaque ou de fuite ne répondent pas.

### 💬 Dialogues (F5)

**Y aller :** `F5` (ou `²` puis `aller bac dialogues`).

**À faire :**

1. Parle à Pell (`E`) et choisis une réponse avec les flèches puis `E` (ou à la souris).
2. Parle à Dame Horace (`E`), puis tape `²` puis `essai 1` (moment suivant) et reparle-lui ; fais pareil avec `²` puis `essai 2` (pluie).
3. Parle à Nella (`E`), puis monte son affinité avec `²` puis `essai 3` jusqu'au palier « Ami » et reparle-lui.
4. Ouvre le journal avec `J`, va dans l'onglet « Liens » (`→` deux fois) et vérifie les paliers.
5. Tape `²` puis `essai 4` pour tout réinitialiser.

**Tu dois voir :** La barre rapide (cases 1 à 4) se cache pendant les dialogues puis revient ; Pell affiche ♥ ou 💢 selon ton choix ; Dame Horace change de texte selon l'heure et la pluie ; Nella débloque une confidence au palier Ami.

**C'est un bug si :** La barre rapide cache le texte du dialogue ; les choix ne se valident pas avec `E` ; le palier dans l'onglet « Liens » ne change pas.

## ✍️ Ton rapport

Pour chaque point : où, ce que tu as fait, ce que tu vois, ce que tu attendais, et la **version** (en bas du menu Échap, ex. « v0.1.0 (mise à jour 47) »).
Un de tes points est marqué 🔍 (corrigé) ? Essaie-le, puis écris dessous « vérifié, c'est réglé » ou « pas réglé ».
<!-- FIN : CE QUE TU DOIS TESTER -->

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

<!-- DÉBUT : TES ANCIENS RAPPORTS (déjà traités, ne pas modifier) -->
## 📁 Tes anciens rapports (déjà traités)

(Aucun pour l'instant.)
<!-- FIN : TES ANCIENS RAPPORTS -->
