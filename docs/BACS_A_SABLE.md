# Les bacs à sable d'Odyssey

> Tenu par Claude. Lu par le site Odyssey (onglet Feuille de route, « ④ Bacs à sable ») : Issouf y décide en un clic.
> **Les 3 états** (règle proposée le 11/12) :
> - 🧪 **En essai** : relié au village d'essai (F2), la fonction s'y essaie encore.
> - ✅ **Fini** : la fonction est dans le vrai jeu. Le bac à sable sort du village d'essai, mais reste ouvrable (touche F ou terminal `aller`) pour revérifier un bug. Ses tests restent.
> - 🗑️ **Retiré** : effacé du projet, seulement quand le vrai jeu et ses tests couvrent tout ce qu'il montrait.
> Une zone de test des testeurs suit son bac à sable : bac fini = zone « dans le vrai jeu » ; bac retiré = zone retirée.

| Bac à sable | Accès | État | Ce qu'on y essaie |
|---|---|---|---|
| Principal | F3, F2 puis est | 🧪 En essai | Arène, sac, animaux, ombres, vitesse |
| Combat | F4, F2 puis sud-ouest | 🧪 En essai | Combat complet : monstres, herbes, niveaux |
| Boutique | F7, F2 puis sud-est | 🧪 En essai | Boutique, journal de quêtes |
| Pousser et porter | F2 puis ouest | 🧪 En essai | Caisses, objets portés, énigme |
| Faim | F2 puis nord | 🧪 En essai | Faim du héros et de Sept (en attente : pas développée pour l'instant, 14/12) |
| Compagnons | F2 puis est-nord-est | 🧪 En essai | Lysa suit librement (validé pour la v0.1, 16/12), laisse passer, vit à l'arrêt (regarde, réagit, s'assoit), parle, cadeau, attendre ; **combat à deux** (16/12, à tester) et **à trois** (17/12, à tester) : parler à un monstre au nord de la rue |
| Dialogues | F5 | ✅ Fini | Dialogues à choix, affinités |
| Météo et saisons | F6 | ✅ Fini | Pluie, brouillard, orage, saisons |
| Sauvegarde | F8 | ✅ Fini | Autel, coffre, crypte « donjon » |
| Horaires | F9 | ✅ Fini | Horaires des PNJ |
| Scènes | F10 | ✅ Fini | Scènes animées |
| Émotes | terminal `aller` | ✅ Fini | Émotes, marqueurs de quête |
| Intérieur | terminal `aller` | ✅ Fini | Intérieurs des maisons |
