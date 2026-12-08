# Partager la version stable avec un collaborateur

## Une fois (toi)
1. Sur GitHub : dépôt `Issoufsan/Odyssey` > Settings > Collaborators > « Add people » : son compte GitHub.
2. Envoie-lui le fichier `outils/partage/Installer.bat` (et `outils/partage/LISEZ-MOI_TESTEUR.md`).

## Une fois (lui)
1. Installer Git (https://git-scm.com/download/win) et Godot 4.7 (`winget install GodotEngine.GodotEngine`).
2. Accepter l'invitation GitHub, puis lancer `Installer.bat` : il crée le dossier `Odyssey_Collab`.

## Ensuite (lui)
- `Jouer.bat` : met à jour avec la dernière version **stable** (celle qui a passé tous les tests), puis lance le jeu.
- Il écrit dans `RAPPORTS.md` (partie « RAPPORT DE YANIS », images dans `rapports_medias/yanis/`), puis lance `Envoyer_rapport.bat`.

## Comment ça marche
- La branche `stable` sur GitHub est mise à jour par `outils/mettre_a_jour_stable.sh` (seulement si tous les tests passent), en même temps que ton dossier `Odyssey_Stable`.
- Ses rapports partent sur une branche `rapports-yanis`. Claude la fusionne au début de chaque séance.
- `RAPPORTS.md` se fusionne tout seul (`.gitattributes` : `merge=union`) : si vous avez écrit tous les deux, **les deux textes sont gardés**. Seul défaut possible : une ligne modifiée des deux côtés apparaît deux fois (Claude nettoie).
- Il ne modifie que `RAPPORTS.md` et `rapports_medias/` : ses boutons n'envoient rien d'autre.
