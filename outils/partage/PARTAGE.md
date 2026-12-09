# Partager la version stable avec les testeurs

**Rangement** : `windows/` = boutons Windows (.bat) ; `linux/` = boutons Linux (.sh) ; ici = ce guide et `LISEZ-MOI_TESTEUR.md` (commun). `Verifier.bat` ici = **relais** pour les anciens boutons déjà installés (Yanis) : ne pas le supprimer.

## Une fois par testeur (toi)
1. Sur GitHub : dépôt `Issoufsan/Odyssey` > Settings > Collaborators > « Add people » : son compte GitHub.
2. Envoie-lui `outils/partage/windows/Installer.bat` et `outils/partage/LISEZ-MOI_TESTEUR.md`.
   - Testeur **sous Linux** : envoie-lui `outils/partage/linux/Installer.sh` (au lieu de `Installer.bat`) et `outils/partage/LISEZ-MOI_TESTEUR.md`.
3. **Nouveau testeur pas encore prévu ?** Claude crée `rapports/<prénom>.md` et `rapports_medias/<prénom>/`, lui attribue des bacs à sable dans `TABLEAU_EQUIPE.md` (et sa couleur dans `outils/equipe_modele.html`), puis met à jour la version stable. Les prénoms acceptés = les fichiers de `rapports/`.

## Une fois (lui)
1. Installer Git (https://git-scm.com/download/win) et Godot 4.7 (`winget install GodotEngine.GodotEngine`).
2. Accepter l'invitation GitHub, puis lancer `Installer.bat` : il demande son prénom (retenu ensuite) et crée le dossier `Odyssey_Stable` (les anciennes installations s'appellent `Odyssey_Collab` : ça marche pareil).

## Ensuite (lui)
- `Jouer.bat` : met à jour avec la dernière version **stable** (celle qui a passé tous les tests), puis lance le jeu.
- Il écrit dans **son** fichier `rapports/<prénom>.md` (images dans `rapports_medias/<prénom>/`), puis lance `Envoyer_rapport.bat`.

## Comment ça marche
- **Nouvelle version** : `Jouer` affiche une fois `NOUVEAUTES.txt` (écrit par Claude à chaque version), attend une touche, puis lance le jeu (`windows/Nouveautes.bat`, `linux/Nouveautes.sh` ; version vue retenue par `git config odyssey.vu`).
- **Un fichier par testeur** (comme beaucoup d'équipes : chacun son espace, donc pas de conflit). `TABLEAU_EQUIPE.md` = sommaire, « qui teste quoi » et « à tester », tenu par l'équipe seulement.
- La branche `stable` sur GitHub est mise à jour par `outils/mettre_a_jour_stable.sh` (seulement si tous les tests passent), en même temps que ton dossier `Odyssey_Stable`.
- Les rapports de chacun partent sur sa branche `rapports-<prénom>`. Claude les fusionne au début de chaque séance (`outils/fusionner_rapports.sh`).
- Claude répond dans le fichier du testeur (lignes →). Si le testeur a écrit en même temps, `.gitattributes` (`merge=union`) garde les deux textes.
- Le prénom est retenu par Git (`git config odyssey.nom`) : `outils/partage/windows/Mon_nom.bat` (Linux : `linux/Mon_nom.sh`). Les boutons n'envoient que le fichier et les images du testeur.
- **Sécurité des boutons** : `Verifier.bat` (appelé par chaque bouton) répare seul les problèmes connus : dossier « dubious ownership », fusion ou opération coupée, verrou `index.lock` oublié, prénom manquant. Avant chaque mise à jour, le rapport est enregistré puis les autres fichiers sont remis comme à l'origine (Godot en modifie parfois). Fichiers de plus de 90 Mo bloqués (limite GitHub : 100 Mo). Aucun bouton ne se ferme sur une erreur sans l'expliquer ; tout est noté dans `journal_boutons.txt` (chez le testeur, non envoyé).
