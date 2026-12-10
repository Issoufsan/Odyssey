# Rapport d'Issouf — Odyssey

<!-- DÉBUT : CE QUE TU DOIS TESTER (écrit par l'équipe, ne pas modifier) -->
## 🎯 Ce que tu dois tester

**Nouveau dans cette version (version du 10/12) :**
- F4, combat contre un seul monstre → face à face ; F3, ², vitesse 1 à vitesse 4 → choisis la vitesse (#7) ; le « ! » gris des bulles (bac à sable des émotes, ², essai 0) est-il assez lisible ?
- les bulles au-dessus des personnages (cœur, colère, sommeil, « ! » et « ? » de quête) sont maintenant dans une petite bulle blanche.
- F2, Tab, équipe le casque, l'armure et l'épée → ils se voient sur le héros dans le menu ET sur la carte ; retire-les → ils disparaissent ; porte un objet → l'épée se cache. Le chapeau du héros disparaît sous le casque, et revient quand on l'enlève.
- F2, porte un objet (seau, sac) → seulement les deux bras levés, plus de « 4 mains ».

**🔍 Corrigé, à vérifier par toi** (écris sous ton point « vérifié, c'est réglé » ou « pas réglé ») :
- #4 L'ombre de l'objet poussé ne le suit pas

**🔍 Corrigés chez les testeurs** (tu peux les fermer : site des choix, page « Bugs et idées ») :
- #3 La barre rapide cache le texte des dialogues (Yanis)
- #2 « 4 mains » quand on porte un objet (Yanis)

## ✍️ Écris ton rapport JUSTE EN DESSOUS
Un point par bug ou idée : où, ce que tu as fait, ce que tu vois, ce que tu attendais. Images : dans `rapports_medias/issouf/`. Puis lance `Envoyer_rapport`. Les réponses arrivent sous tes points (lignes →).
<!-- FIN : CE QUE TU DOIS TESTER -->

> Écris ici tes ressentis et bugs (images dans `rapports_medias/issouf/`). Claude répond dessous (→).

- Le défilement ne correspond pas à ce qu'on voit : la suite du défilement n'est pas logique. *(ta note du 09/12)* <video controls src="../rapports_medias/issouf/defilement_2026-12-09.mp4"></video>
  → ⬜ Reçu (vidéo rangée dans `rapports_medias/issouf/`). Je la regarde à la reprise du développement ; noté dans le journal de `TABLEAU_EQUIPE.md`.

- Lysa nous suit, mais ce n'est pas naturel ni réaliste : à revoir. *(ta note du 08/12)*
  → ⬜ Noté dans les prochaines étapes (`docs/OBJECTIF_V1.md`) : je regarderai comment font les jeux du genre (distance, petits arrêts, elle regarde autour) avant de changer.
  → (09/12) Validé sur le site. Ta vidéo sera utile : fais-la quand tu peux (Lysa qui suit, quelques secondes), dans `rapports_medias/issouf/`.
- Pousser : ça marche, avec un bug d'ombre de l'objet poussé. *(ta note)*
  → ✅ Déjà corrigé le 08/12 : l'ombre de la caisse la suit à chaque image (test ajouté). Si tu le revois dans la version d'aujourd'hui, dis-le-moi.
  → (09/12) Oui, c'était déjà fait : ta question sur le site (« je crois que tu avais fait ça ? ») a donc la réponse oui.

<!-- DÉBUT : TES ANCIENS RAPPORTS (déjà traités, ne pas modifier) -->
## 📁 Tes anciens rapports (déjà traités)

## Rangé le 2026-12-08 (soir) : rapports d'Issouf lus et validés

### 🧪 À TESTER (mis à jour à chaque étape)

0. **Nouveau (08/12 après-midi)** : F2, sortie **est-nord-est** « Compagnons (Lysa) » : elle te suit, contourne la clôture, s'arrête avec toi ; E sur elle : Parler, Donner un objet (pomme, couteau = ♥ ; fromage, trèfle = 💢), Attends ici / Suis-moi ; touche 1 = elle est loin et revient ; 2 = cadeaux dans le sac. Aussi : **musique plus basse**, **rond d'endurance** plus écarté de la tête, **l'ombre de la caisse** suit la caisse quand tu la pousses. Ta partie est recopiée dans les sauvegardes de la version stable : vérifie qu'elle est bien là.
   - **Terminal (²)** : tape `met` puis Tab → `meteo` ; Tab encore → la liste des temps sous la ligne, chaque Tab passe au suivant (aussi `aller b` + Tab, `objet pot` + Tab).
   - **Barrière de l'énigme** (F2, pousser) : une petite rune éteinte sur le poteau ; E devant → « Fermé. La même rune est gravée sur le bouton au sol. » ; caisse sur le bouton → la rune s'allume en or.

#* Lysa nous suive, mais revois ça, ce n'est pas naturelle et réaliste, 

1. **Pousser / porter (nouveau)** : F2, puis la sortie **en bas à gauche** (petit sentier sous la grande rue), E.
   - Marche contre une caisse en gardant la flèche : petit effort, puis elle glisse d'une case et le héros suit, bras tendus (4 directions). 
   #* ça marche, avec bug des ombre du objet en question 
   - Caisse contre la remise ou vers l'eau : elle ne bouge pas. Le rocher gris : « Trop lourd… » et une goutte de sueur.
   - E devant le seau : il passe au-dessus de la tête. Marche (plus lent, pas de course). E devant la porte ou devant Aude : « Pose d'abord ce que tu portes. » E face à une case libre : posé.
   - Énigme : la caisse de droite (sous la rue) 2 fois à droite puis 2 fois en haut, sur la dalle à rune → rune dorée, la barrière s'efface, la pomme est accessible. **R** remet tout en place.
   - (La touche F pour porter, décidée tout à l'heure, n'est pas encore faite : c'est E pour l'instant.)
2. **Échap dans la fenêtre du Système** : C, puis Échap → la fenêtre se ferme, **sans** ouvrir la pause.
3. **Cadre d'aide** : dans chaque bac à sable (F3 à F10), en haut à droite, un petit parchemin : le nom du lieu et ses touches. Dans le vrai jeu (F1) : pas de cadre.
4. **Météo partout dehors** : dans n'importe quel bac à sable en plein air, F11 change bien le temps (pluie, brouillard…).
5. **Ombres** : F3, regarde les coffres, la bibliothèque, le tonneau, la pomme, le pain, le champignon : une ombre douce dessous. Aussi dans les maisons. Pas de taches sous les clôtures.
6. **Le chat** (F3, il dort près du « z ») : son ombre est collée sous lui, il ne flotte plus.
7. **Enclos des monstres** (F3, en haut à droite) : approche du portail → le battant s'ouvre, puis se referme quand tu t'éloignes. Les mannequins respirent et se tournent vers toi quand tu approches.

### ✨ AJOUTÉ / CHANGÉ (depuis ton dernier test)
- Pousser / porter (bac à sable), Échap corrigé, cadre d'aide, météo dans les bacs, ombres partout, chat, portail, mannequins vivants.
- Les marqueurs « ! » et les bulles passent maintenant **au-dessus de la pluie** (avant : à la même hauteur).

### ❓ QUESTIONS SUR LE TEST
- Les ombres des petits objets : assez visibles, ou trop ?
- Le portail : l'ouverture se lit bien ?

---

### 📋 RAPPORT DU 2026-12-08 (midi) : tes remarques et mes réponses (→)
*(Ta vidéo : `rapports_medias/historique/2026-12-08_midi/`.)*

1. **« La musique du jeu est trop forte, même à 10 %, par rapport aux autres sons. »**
   → ✅ Corrigé : la musique était jouée à plein volume, alors que tous les bruitages sont baissés à la base. Elle a maintenant une base plus basse (−12 dB) : à réglage égal, elle reste sous les bruitages. Nouveau test.
2. **« Une aide pour compléter les commandes du terminal du développeur avec Tab. »**

(Les plus anciens : `archives/rapports/issouf.md`.)
<!-- FIN : TES ANCIENS RAPPORTS -->
