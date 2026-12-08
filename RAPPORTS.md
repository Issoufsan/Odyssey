# 📋 Tableau de l'équipe Odyssey

> **À LIRE SEULEMENT.** Ce tableau est tenu par Issouf et Claude. Si un testeur le modifie, ses changements sont **effacés** à son prochain `Jouer.bat` et ne sont jamais envoyés.
> **Pour écrire un rapport** : ton fichier à toi, `rapports/<ton prénom>.md`, puis `Envoyer_rapport.bat`.

| Testeur | Son fichier de rapport | Ses images |
|---|---|---|
| Issouf | [`rapports/issouf.md`](rapports/issouf.md) | `rapports_medias/issouf/` |
| Yanis | [`rapports/yanis.md`](rapports/yanis.md) | `rapports_medias/yanis/` |
| Denis | [`rapports/denis.md`](rapports/denis.md) | `rapports_medias/denis/` |
| Nassim | [`rapports/nassim.md`](rapports/nassim.md) | `rapports_medias/nassim/` |

**Version à jouer : `Jouer.bat`** (la dernière version qui a passé tous les tests).

---

## 🗺️ QUI TESTE QUOI : un bac à sable n'a qu'un seul testeur

Pour y aller : la touche indiquée, ou le terminal (`²`) puis `aller bac <nom>`. Un bug vu ailleurs que chez toi : note-le quand même, en une ligne.

| Testeur | Ses bacs à sable et ses zones | Comment y aller |
|---|---|---|
| **Yanis** | 🏘️ **Le vrai jeu : Valcreux** (village, maisons, PNJ, quêtes) | `F1` |
| | ⚔️ Combat | `F4` |
| | 💬 Dialogues | `F5` |
| | 🎬 Scènes | `F10` |
| | 🎵 Sons et musique (tout le jeu) | partout |
| **Denis** | 🧪 Bac à sable principal | `F3` |
| | 📦 Pousser / porter | `aller bac pousser` |
| | 🍖 Faim | `aller bac faim` |
| | 🧑‍🤝‍🧑 Compagnons (Lysa, Sept) | `aller bac compagnons` |
| | 😊 Émotes | `aller bac emotes` |
| | 🏠 Intérieur | `aller bac interieur` |
| **Nassim** | 🎒 Grand menu (Tab) : sac, héros, journal, barre rapide, équipement | `Tab` |
| | 🎨 Atelier du créateur (look du héros) | `F2`, dans le village d'essai |
| | 💾 Sauvegarde, et son donjon | `F8`, `aller bac donjon` |
| | 🛒 Boutique | `F7` |
| | 🌦️ Météo | `F6` (et `F11`) |
| | 🕐 Horaires des PNJ | `F9` |
| **Issouf** | ✨ Les nouveautés (partie « À TESTER »), le terminal (`²`), le village d'essai (`F2`), tout le reste | |

---

## 🧪 À TESTER (version du 08/12, soir)
- **Yanis** : parle à un PNJ → la barre rapide (cases 1 à 4) disparaît pendant le dialogue, puis revient. En combat, le héros regarde l'ennemi.
- **Issouf** : F2, Tab, équipe le casque, l'armure et l'épée → ils se voient sur le héros dans le menu ET sur la carte ; retire-les → ils disparaissent ; porte un objet → l'épée se cache. Le chapeau du héros disparaît sous le casque, et revient quand on l'enlève.
- **Issouf** : F2, porte un objet (seau, sac) → seulement les deux bras levés, plus de « 4 mains ».
- **Denis et Nassim** : première partie ! Lisez `LISEZ-MOI_TESTEUR.md`, puis jouez dans vos bacs à sable et écrivez tout ce qui vous surprend, même les petites choses.

---

## 📜 JOURNAL DES RAPPORTS : ce que chacun a signalé, et ce qu'on en a fait

Le plus récent en haut. Le détail (captures, réponses) est dans le fichier de la personne.
**État :** ✅ corrigé · 🔨 en cours · ⬜ noté, à faire · ⏸️ mis de côté · 🚫 pas un bug (expliqué)

| Signalé le | Par | Ce qui a été signalé | Pris en compte par | Le | État |
|---|---|---|---|---|---|
| 09/12 | Issouf | Le défilement ne correspond pas à ce qu'on voit (vidéo) | Claude | 09/12 | ⬜ reçu, à regarder à la reprise |
| 08/12 | Issouf | Lysa nous suit, mais ce n'est ni naturel ni réaliste | Claude | 08/12 | ⬜ dans les prochaines étapes (`docs/OBJECTIF_V1.md`) |
| 08/12 | Issouf | L'ombre de l'objet poussé ne le suit pas | Claude | 08/12 | ✅ corrigé, test ajouté |
| 08/12 | Yanis | La barre rapide cache le texte des dialogues | Gemini, relu par Claude | 08/12 soir | ✅ cachée pendant les dialogues |
| 08/12 | Yanis | « 4 mains » quand on porte un objet | Gemini, relu par Claude | 08/12 soir | ✅ seulement les bras levés |
| 08/12 | Yanis | En combat, le héros ne regarde pas l'ennemi | Claude | 08/12 soir | 🚫 il le regarde ; seule l'animation « touché » est de face (limite des images LPC) |

Rapports plus anciens : `archives/rapports_anciens.md` (Issouf), `archives/rapports_yanis.md` (Yanis).
