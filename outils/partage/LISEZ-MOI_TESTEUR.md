# Guide du testeur — Odyssey

Bienvenue ! Voici comment installer le jeu, jouer à la dernière version et envoyer tes retours.

---

## 1. À faire UNE SEULE FOIS (installation)

1. **Installer Git** : télécharge et installe Git sur [git-scm.com](https://git-scm.com) (laisse toutes les options par défaut).
2. **Installer Godot 4.7** : ouvre un terminal (PowerShell ou Invite de commandes) et tape :
   ```
   winget install GodotEngine.GodotEngine
   ```
3. **Accepter l'invitation GitHub** : ouvre l'e-mail d'invitation GitHub et clique sur le bouton **Accept**.

4. **Lancer `Installer.bat`** : place `Installer.bat` dans le dossier où tu veux installer le jeu, puis double-clique dessus.
   - La 1re fois, une fenêtre GitHub te demande de te connecter : connecte-toi avec ton compte GitHub.
   - Il te demande ton **prénom** (~~yanis, denis ou nassim~~ #* il pourrait avoir d'autre collab) : il choisit ton fichier de rapport.
   - Un dossier `Odyssey_Collab #* Renomer à au meme nom que Odyssey_stable` est créé avec le jeu et tes boutons `Jouer.bat` et `Envoyer_rapport.bat`.

---

## 2. À faire À CHAQUE FOIS (tester et envoyer un rapport)

1. **Jouer** : ouvre le dossier `~~~~Odyssey_Collab~~~~` et double-clique sur **`Jouer.bat`**.
   - Il télécharge automatiquement la dernière version stable du jeu, puis lance Odyssey.
2. **Écrire ton rapport** : ouvre **ton fichier `rapports\<ton prénom>.md`~~** (ex. `rapports\denis.md`)~~ et écris dedans. Tes zones de test et les nouveautés à tester sont dans `TABLEAU_EQUIPE.md` (à lire seulement). #* mieux vaut lui dire de ouvrir le navigateur, vu c'est plus simple à lire et moins casse tète?. Ce fichier est surtout la source d'info de la page. l'un se met à jour plus que l'autre?
   - Pour chaque remarque ou bug, utilise ce format court :
     - **Où :** le lieu, la carte ou le menu
     - **Ce que j'ai fait :** les actions réalisées
     - **Ce que je vois :** ce qui s'est passé à l'écran
     - **Ce que j'attendais :** ce qui aurait dû se passer
   - Si tu veux joindre des captures d'écran ou vidéos, mets-les dans **`rapports_medias/<ton prénom>/`** (ex. `~~rapports_medias/denis~~/`). #* expliquer que si les captures ne sont pas deplacés, tu ne pourras pas avoir accés, car ils sont en local chez eux.
3. **Envoyer ton rapport** : double-clique sur **`Envoyer_rapport.bat`**. 

---

**Si Issouf te dit « mets à jour »** : double-clique sur **`Mettre_a_jour.bat`** (il remet à jour le jeu et tes boutons ; tes rapports sont gardés).

---

## 3. Lire les réponses de l'équipe

- **Le tableau de l'équipe** (qui teste quoi, à tester, tous les rapports et ce qu'ils sont devenus) : double-clique sur **`TABLEAU_EQUIPE.html`**, dans le dossier du jeu (il s'ouvre dans ton navigateur et se met à jour à chaque `Jouer.bat`).

- Les réponses sont ajoutées **juste sous tes points**, sur des lignes qui commencent par **`→`**.
- Tu les verras automatiquement la prochaine fois que tu lanceras **`Jouer.bat`**.

---

## 4. Touches utiles en jeu

- **`F1`** : aller dans le vrai jeu (Valcreux)
- **`F2`** : aller au village d'essai (bacs à sable et Atelier du créateur)
- **`²`** : ouvrir / fermer le terminal de développeur (en bas de l'écran, met le jeu en pause)
- **`Échap`** : ouvrir le menu pause ou fermer une fenêtre
- **`Tab`** : le grand menu (sac, héros, journal, équipement)
- **`F4`** : lancer un combat d'essai

---

## 5. Règle importante

- **Ne modifie aucun autre fichier** du projet (touche seulement à ton fichier `rapports/<ton prénom>.md` et à ton dossier `rapports_medias/<ton prénom>/`).

---

## 6. Si un fichier `.bat` affiche une erreur

1. **Ne ferme pas tout de suite** : lis le message affiché dans la fenêtre noire (par exemple : Git ou Godot 4.7 introuvable, invitation GitHub non acceptée, pas d'Internet).
2. Vérifie que :
   - tu es bien connecté à Internet ;
   - **Git** et **Godot 4.7** sont bien installés ;
   - tu as bien accepté l'invitation GitHub et connecté ton compte.
3. Si l'erreur continue, fais une photo ou capture d'écran du message et envoie-la à Issouf.
