# Rapports de test d'Odyssey

**Chacun écrit dans SON fichier** (personne d'autre n'y écrit, sauf les réponses →) : jamais de conflit.

| Testeur | Son fichier | Ses images |
|---|---|---|
| Issouf | [`rapports/issouf.md`](rapports/issouf.md) | `rapports_medias/issouf/` |
| Yanis | [`rapports/yanis.md`](rapports/yanis.md) | `rapports_medias/yanis/` |
| Denis | [`rapports/denis.md`](rapports/denis.md) | `rapports_medias/denis/` |
| Nassim | [`rapports/nassim.md`](rapports/nassim.md) | `rapports_medias/nassim/` |

**Version à jouer : `Jouer.bat`** (la dernière version qui a passé tous les tests). Ce fichier-ci est tenu par l'équipe : **les testeurs ne le modifient pas**. Les points traités sont archivés dans `archives/rapports_<prénom>.md` (Issouf : `archives/rapports_anciens.md`).

---

## 🗺️ QUI TESTE QUOI (pour ne pas noter les mêmes bugs)

| | **Yanis** | **Denis** | **Nassim** | **Issouf** |
|---|---|---|---|---|
| 1 | **Le vrai jeu (F1) : Valcreux** : village, maisons, portes, PNJ, dialogues, quêtes | **Le village d'essai (F2)** : compagnons (Lysa, Sept), faim, boutique, pousser/porter | **Le grand menu (Tab)** : sac, héros, journal, barre rapide, équipement | **Les nouveautés** (partie « À TESTER ») |
| 2 | **Les combats** (F4, et les monstres rencontrés) | **La météo et l'heure** (pluie, orage, nuit, ombres) | **L'Atelier du créateur** (look du héros) | **Le terminal (²)** |
| 3 | **Les sons et la musique** (tout le jeu) | — | **Les sauvegardes** (sauver, charger, quitter) | Tout le reste |

Un bug vu hors de sa zone : le noter quand même, en une ligne.

---

## 🧪 À TESTER (version du 08/12, soir)
- **Yanis** : parle à un PNJ → la barre rapide (cases 1 à 4) disparaît pendant le dialogue, puis revient. En combat, le héros regarde l'ennemi.
- **Issouf** : F2, Tab, équipe le casque, l'armure, l'épée → ils se voient sur le héros dans le menu ET sur la carte ; retire-les → ils disparaissent ; porte un objet → l'épée se cache. Le chapeau du héros disparaît sous le casque, et revient quand on l'enlève.
- **Issouf** : F2, porte un objet (seau, sac) → seulement les deux bras levés, plus de « 4 mains ».
- **Denis et Nassim** : première partie ! Lisez `LISEZ-MOI_TESTEUR.md`, jouez dans vos zones et écrivez tout ce qui vous surprend, même les petites choses.
