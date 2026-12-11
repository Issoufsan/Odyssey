# Guide du testeur — Odyssey

Bienvenue ! Voici comment installer le jeu, jouer à la dernière version et envoyer tes retours.

> 🐧 **Tu es sur Linux ?** Va directement à la partie **« Sur Linux »** plus bas : elle explique tout, du début à la fin.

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
   - Il te demande ton **prénom** : il choisit ton fichier de rapport. Si ton prénom n'est pas reconnu, demande à Issouf de t'ajouter.
   - Un dossier **`Odyssey_Stable`** est créé, avec le jeu et tes fichiers à lancer : `Jouer.bat`, `Envoyer_rapport.bat` et `Mettre_a_jour.bat`.

---

## 2. À faire À CHAQUE FOIS (tester et envoyer un rapport)

1. **Jouer** : ouvre le dossier `Odyssey_Stable` et double-clique sur **`Jouer.bat`**.
   - Il télécharge automatiquement la dernière version stable du jeu, puis lance Odyssey.
   - **La 1re fois**, la préparation dure 5 à 10 minutes et des lignes défilent dans la fenêtre noire : c'est normal, ne la ferme pas.
2. **Voir ce que tu dois tester** : double-clique sur **`TABLEAU_EQUIPE.html`** (dans le même dossier). Il s'ouvre dans ton navigateur : tes bacs à sable, ce qu'il y a de nouveau à tester, et tous les rapports de l'équipe.
3. **Écrire ton rapport, le plus simple : double-clique sur `EQUIPE.bat`**, puis onglet **« Mes rapports »**. Le site de l'équipe s'ouvre dans **Chrome ou Edge** (pas Firefox) : choisis Bug, Idée ou Ressenti, remplis, glisse tes captures (ou Ctrl+V), puis « Enregistrer ». Il range tout dans ton fichier et tes images au bon endroit. La 1re fois, choisis le dossier `Odyssey_Stable` et accepte qu'elle modifie les fichiers.
   **Ou à la main** : ouvre **ton fichier `rapports\<ton prénom>.md`** et écris dedans.
   - Pour chaque remarque ou bug, utilise ce format court :
     - **Où :** le lieu, la carte ou le menu
     - **Ce que j'ai fait :** les actions réalisées
     - **Ce que je vois :** ce qui s'est passé à l'écran
     - **Ce que j'attendais :** ce qui aurait dû se passer
     - **Version :** écrite en bas du menu Échap (ex. « v0.1.0 (mise à jour 47) »)
   - **Captures d'écran et vidéos** : **déplace-les** dans le dossier **`rapports_medias\<ton prénom>\`**, puis écris leur nom dans ton rapport. ⚠️ Une capture laissée ailleurs (Bureau, dossier Images…) reste sur ton PC : **personne d'autre ne pourra la voir**. Taille maximale : 90 Mo par fichier.
   - **Tes idées sont les bienvenues !** Une fonction qui manque, un menu pas pratique, une idée d'histoire, de son, de quête… Écris : **Idée :** … — **Pourquoi :** … Chaque idée est lue (la réponse arrive sous ton point).
4. **Envoyer ton rapport** : enregistre ton fichier (Ctrl+S), puis double-clique sur **`Envoyer_rapport.bat`**.
   - **Si le jeu plante** : lance `Envoyer_rapport` même sans rien écrire, les erreurs partent toutes seules.

---

**Si Issouf te dit « mets à jour »** : double-clique sur **`Mettre_a_jour.bat`** (il remet à jour le jeu, et les fichiers `Jouer.bat`, `Envoyer_rapport.bat`, `Mettre_a_jour.bat` eux-mêmes ; tes rapports sont gardés).

---

## Sur Linux

1. **Installer Git et Godot 4.7** :
   - Git (avec ton gestionnaire de paquets, par exemple sur Ubuntu / Debian) :
     ```
     sudo apt install git
     ```
   - **Godot 4.7** (au choix) :
     - **Flatpak** (le plus simple) :
       ```
       sudo apt install flatpak
       flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
       flatpak install flathub org.godotengine.Godot
       ```
     - **ou téléchargement direct** : https://godotengine.org/download/linux/ (prends **Godot 4.7**, la version normale, pas « .NET »), dézippe, puis dans ce dossier :
       ```
       chmod +x Godot_v4.7*_linux.x86_64
       sudo mv Godot_v4.7*_linux.x86_64 /usr/local/bin/godot
       ```
     - ⚠️ **Pas** `sudo apt install godot` : il donne souvent une vieille version (Godot 3) qui ne lance pas le jeu.
   - **Connexion à GitHub** (GitHub refuse les mots de passe sous Linux).
     ⚠️ **Lis d'abord ceci** : la 2e commande (`gh auth login`) te pose 4 questions. Réponds dans l'ordre, avec les flèches et Entrée :
     1. **GitHub.com**
     2. **HTTPS**
     3. **Yes** (se connecter à Git avec ton compte GitHub)
     4. **Login with a web browser** : un code s'affiche ; note-le, appuie sur Entrée, puis colle le code dans la page qui s'ouvre.

     Ensuite, tape les commandes **une par une** (attends la fin de chacune) :
     ```
     sudo apt install gh
     gh auth login
     gh auth setup-git
     ```
     Si `gh` est introuvable : https://github.com/cli/cli/blob/trunk/docs/install_linux.md
2. **Installer le jeu (une fois)** : ouvre un terminal dans le dossier où tu as mis `Installer.sh`, puis lance :
   ```
   bash Installer.sh
   ```
3. **À chaque fois : jouer, écrire, envoyer.** Ouvre un terminal dans le dossier `Odyssey_Stable`. Tes fichiers à lancer sont les `.sh` (`Installer.sh` n'a mis que ceux-là dans ton dossier).
   1. **Jouer** : `bash Jouer.sh`
      - Il télécharge tout seul la dernière version, puis lance le jeu.
      - **La 1re fois**, la préparation dure 5 à 10 minutes et des lignes défilent : c'est normal, ne ferme pas le terminal.
      - Quand une nouvelle version arrive, un écran « NOUVELLE VERSION » te dit ce qui a changé : appuie sur une touche pour lancer le jeu.
   2. **Voir ce que tu dois tester** : ouvre **`TABLEAU_EQUIPE.html`** (dans `Odyssey_Stable`) avec ton navigateur. Tes bacs à sable, ce qu'il y a de nouveau à tester, et les réponses à tes points.
   3. **Écrire ton rapport, le plus simple : `bash EQUIPE.sh`**, onglet « Mes rapports » (site dans Chrome, Chromium ou Edge : remplis, glisse tes captures, « Enregistrer » ; il range tout au bon endroit).
      **Ou à la main** : ouvre **ton fichier `rapports/<ton prénom>.md`** avec un éditeur de texte, et écris **juste sous la ligne d'explication du haut**.
      - Pour chaque bug ou remarque, ce format court :
        - **Où :** le lieu, la carte ou le menu
        - **Ce que j'ai fait :** les actions réalisées
        - **Ce que je vois :** ce qui s'est passé à l'écran
        - **Ce que j'attendais :** ce qui aurait dû se passer
        - **Version :** écrite en bas du menu Échap (ex. « v0.1.0 (mise à jour 47) »)
     - **Version :** écrite en bas du menu Échap (ex. « v0.1.0 (mise à jour 47) »)
      - **Captures d'écran et vidéos** : **déplace-les** dans le dossier **`rapports_medias/<ton prénom>/`**, puis écris leur nom dans ton rapport, par exemple : `![le pont](../rapports_medias/<ton prénom>/pont.png)`. ⚠️ Une capture laissée ailleurs (dossier Images, Bureau…) reste sur ton PC : **personne d'autre ne pourra la voir**. 90 Mo maximum par fichier.
      - **Tes idées sont les bienvenues !** Écris : **Idée :** … — **Pourquoi :** … Chaque idée est lue, et la réponse arrive sous ton point.
   4. **Envoyer ton rapport** : enregistre ton fichier (Ctrl+S), puis : `bash Envoyer_rapport.sh`
      - **Si le jeu plante** : lance `bash Envoyer_rapport.sh` même sans rien écrire, les erreurs du jeu partent toutes seules.
   5. **Lire les réponses** : elles arrivent **sous tes points**, dans ton fichier, sur des lignes qui commencent par **`→`** (après ton prochain `bash Jouer.sh`).
   - Si Issouf te dit « mets à jour » : `bash Mettre_a_jour.sh` (remet à jour le jeu et tes fichiers `.sh` ; tes rapports sont gardés).
4. **Touches en jeu, règles, et si une erreur s'affiche** : lis les parties **4, 5 et 6** plus bas (elles valent aussi pour Linux ; remplace `.bat` par `bash ….sh`).

---

## 3. Lire les réponses de l'équipe

- **`TABLEAU_EQUIPE.html`** : chaque rapport, son numéro (#1, #2…), sa gravité, qui l'a pris en compte, quand, et ce qu'il est devenu. Il se met à jour à chaque `Jouer.bat`.
- Les réponses détaillées sont ajoutées **juste sous tes points**, dans ton fichier, sur des lignes qui commencent par **`→`**.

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

- **Ne modifie aucun autre fichier** du projet : seulement ton fichier `rapports\<ton prénom>.md` et ton dossier `rapports_medias\<ton prénom>\`. Les autres changements sont effacés à la prochaine mise à jour.

---

## 6. Si `Jouer`, `Envoyer_rapport` ou `Mettre_a_jour` affiche une erreur

1. **Ne ferme pas tout de suite** : la fenêtre explique le problème (`[ERREUR] ...`) et attend que tu appuies sur une touche.
2. Les fichiers `Jouer`, `Envoyer_rapport` et `Mettre_a_jour` réparent seuls les problèmes connus (mise à jour coupée en plein milieu, fichiers modifiés par Godot…). **Ton rapport n'est jamais effacé** : s'il n'a pas pu partir, relance `Envoyer_rapport.bat` plus tard.
3. Vérifie : Internet, **Git** et **Godot 4.7** installés, invitation GitHub acceptée et compte connecté.
4. Si l'erreur continue : envoie à Issouf **une photo de la fenêtre** et le fichier **`journal_boutons.txt`** (dans le dossier du jeu : il note tout ce que ces fichiers ont fait).
