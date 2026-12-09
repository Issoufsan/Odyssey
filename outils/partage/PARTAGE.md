# Partager la version stable avec les testeurs (Yanis, Denis, Nassim)

## Une fois par testeur (toi)
1. Sur GitHub : dépôt `Issoufsan/Odyssey` > Settings > Collaborators > « Add people » : son compte GitHub.
2. Envoie-lui `outils/partage/Installer.bat` et `outils/partage/LISEZ-MOI_TESTEUR.md`.
3. **Nouveau testeur pas encore prévu ?** Claude crée `rapports/<prénom>.md` et `rapports_medias/<prénom>/`, l'ajoute dans `TABLEAU_EQUIPE.md` et dans la question de `Mon_nom.bat`, puis met à jour la version stable.

## Une fois (lui)
1. Installer Git (https://git-scm.com/download/win) et Godot 4.7 (`winget install GodotEngine.GodotEngine`).
2. Accepter l'invitation GitHub, puis lancer `Installer.bat` : il demande son prénom (retenu ensuite) et crée le dossier `Odyssey_Collab`.

## Ensuite (lui)
- `Jouer.bat` : met à jour avec la dernière version **stable** (celle qui a passé tous les tests), puis lance le jeu.
- Il écrit dans **son** fichier `rapports/<prénom>.md` (images dans `rapports_medias/<prénom>/`), puis lance `Envoyer_rapport.bat`.

## Comment ça marche
- **Un fichier par testeur** (comme beaucoup d'équipes : chacun son espace, donc pas de conflit). `TABLEAU_EQUIPE.md` = sommaire, « qui teste quoi » et « à tester », tenu par l'équipe seulement.
- La branche `stable` sur GitHub est mise à jour par `outils/mettre_a_jour_stable.sh` (seulement si tous les tests passent), en même temps que ton dossier `Odyssey_Stable`.
- Les rapports de chacun partent sur sa branche `rapports-<prénom>`. Claude les fusionne au début de chaque séance (`outils/fusionner_rapports.sh`).
- Claude répond dans le fichier du testeur (lignes →). Si le testeur a écrit en même temps, `.gitattributes` (`merge=union`) garde les deux textes.
- Le prénom est retenu par Git (`git config odyssey.nom`) : `outils/partage/Mon_nom.bat`. Les boutons n'envoient que le fichier et les images du testeur.
