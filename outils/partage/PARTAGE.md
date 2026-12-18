# Partager la version stable avec les testeurs

**Rangement** : `windows/` = boutons Windows (.bat) ; `linux/` = boutons Linux (.sh) ; ici = ce guide et `LISEZ-MOI_TESTEUR.md` (commun). `Verifier.bat` ici = **relais** pour les anciens boutons déjà installés (Yanis) : ne pas le supprimer.

## Une fois par testeur (toi)
1. Sur GitHub : dépôt `Issoufsan/Odyssey` > Settings > Collaborators > « Add people » : son compte GitHub.
2. Envoie-lui `outils/partage/windows/Installer.bat` et `outils/partage/LISEZ-MOI_TESTEUR.md`.
   - Testeur **sous Linux** : envoie-lui `outils/partage/linux/Installer.sh` (au lieu de `Installer.bat`) et `outils/partage/LISEZ-MOI_TESTEUR.md`.
3. **Nouveau testeur** (Issouf dit « nouveau testeur : prénom ») : Claude suit la **liste complète** ci-dessous (`<p>` = prénom en minuscules).

**Compte caché `testeur`** (10/12) : pour Issouf, voir ce qu'un testeur voit (VM, 2e compte GitHub à inviter comme collaborateur). Prénom à taper à l'installation : `testeur`. Rempli comme un nouveau testeur, mais absent du tableau, du site Équipe, du classement et de la liste des prénoms affichée par les boutons (`CACHES` dans `fabriquer_equipe.py`). Autre compte caché : l'ajouter à `CACHES` et aux deux `Mon_nom`.

### Liste complète : ajouter un testeur (Claude)
| # | Fichier | Quoi |
|---|---|---|
| 1 | `rapports/<p>.md` | copie de `rapports/abd.md`, prénom remplacé (les prénoms acceptés à l'installation = ces fichiers) |
| 2 | `rapports_medias/<p>/.gitkeep` | son dossier d'images (le `.gitignore` laisse passer tout dossier de prénom, sauf `issouf/` et `historique/` : rien à y toucher) |
| 3 | `archives/rapports/<p>.md` | ses anciens rapports (copie de `archives/rapports/abd.md`) |
| 4 | `TABLEAU_EQUIPE.md` | ligne du tableau du haut ; ses zones prévues dans « QUI TESTE QUOI » (3 au plus : il les reçoit tout seul après son **premier rapport**, en attendant il teste les zones libres) ; phrase de rotation ; « première partie » dans « À TESTER » |
| 5 | `outils/equipe_modele.html` | sa couleur (`COUL`) et sa place dans la rotation (`ROUE`) |
| 6 | `docs/regles/equipe.md` | la liste des fichiers de `rapports/` (point 0) |
| 7 | `python outils/fabriquer_equipe.py` | refait `TABLEAU_EQUIPE.html` |
| 8 | commit, push, **`sh outils/mettre_a_jour_stable.sh`** | sans ça, l'installation refuse son prénom |
| 9 | Vérifier | `git check-ignore rapports_medias/<p>/x.png` ne doit RIEN afficher ; `grep -c <Prénom> TABLEAU_EQUIPE.html outils/equipe_modele.html` > 0 |
| 10 | Dire à Issouf | l'inviter sur GitHub, lui envoyer `windows/Installer.bat` ou `linux/Installer.sh` + `LISEZ-MOI_TESTEUR.md` |

## Une fois (lui)
1. Installer Git (https://git-scm.com/download/win) et Godot 4.7 (`winget install GodotEngine.GodotEngine`).
2. Accepter l'invitation GitHub, puis lancer `Installer.bat` : il demande son prénom (retenu ensuite) et crée le dossier `Odyssey_Stable` (les anciennes installations s'appellent `Odyssey_Collab` : ça marche pareil).

## Ensuite (lui)
- `Jouer.bat` : met à jour avec la dernière version **stable** (celle qui a passé tous les tests), puis lance le jeu.
- Il écrit dans **son** fichier `rapports/<prénom>.md` (images dans `rapports_medias/<prénom>/`), puis lance `Envoyer_rapport.bat`.
- **Site des testeurs (11/12)** : `EQUIPE.bat/.sh` (copié à la racine par Installer, Jouer et Mettre_a_jour, qui effacent l'ancien `Mon_rapport`) ouvre `TABLEAU_EQUIPE.html` dans Chrome (sinon Edge). Son onglet « Mes rapports » (seulement chez les testeurs, `window.EQUIPE_LOCALE` dans `outils/equipe_modele.html`) est le formulaire de « Mes rapports » du site Équipe ; il écrit le point à la fin de ses points (avant « TES ANCIENS RAPPORTS »), avec le repère `<!-- page:ID -->`, et les images dans `rapports_medias/<prénom>/` (`<prénom>_<date>_<n>.png`). Point modifiable ou supprimable tant qu'il n'a pas de réponse →. Firefox : texte copié et images téléchargées, à ranger à la main.

## Comment ça marche
- **Nouvelle version du jeu = accès (10/12)** : `python outils/acces.py version 0.2` → ceux qui n'ont envoyé aucun rapport pendant la version d'avant sont dans `acces.txt` (empreinte de leur clé ; arrivés depuis moins de 7 jours : exemptés). Chez eux, `Acces.bat/.sh` bloque la mise à jour (Jouer, Envoyer_rapport, Mettre_a_jour) et explique quoi faire ; le jeu actuel reste jouable. Accès : `python outils/acces.py fichier <p>` → `outils/acces_fichiers/<p>/Mettre_a_jour.bat` (et `.sh`), avec sa clé (`rem CLE=`), à lui envoyer : il remplace l'ancien. Les clés restent sur le PC d'Issouf (`outils/acces_cles.json`, hors GitHub).
- **Boutons qui se mettent à jour eux-mêmes (10/12)** : `Verifier` remplace `Jouer` et `Envoyer_rapport` du dossier par ceux de `outils/partage/` s'ils sont plus anciens, puis les relance. Aussi juste APRÈS la mise à jour de `Jouer` (11/12, `Relancer_si_nouveau.bat/.sh`) : si `Jouer` vient de changer, il dit « le jeu redémarre tout seul » et se relance ; ses nouveautés (nouveau bouton, etc.) agissent donc dès le 1er lancement. `Mettre_a_jour` ne montre pas les nouveautés : le `Jouer` suivant les montre.
- **Nouvelle version** : `Jouer` affiche une fois `NOUVEAUTES.txt` (écrit par Claude à chaque version), attend une touche, puis lance le jeu (`windows/Nouveautes.bat`, `linux/Nouveautes.sh` ; version vue retenue par `git config odyssey.vu`).
- **Un fichier par testeur** (comme beaucoup d'équipes : chacun son espace, donc pas de conflit). `TABLEAU_EQUIPE.md` = sommaire, « qui teste quoi » et « à tester », tenu par l'équipe seulement.
- La branche `stable` sur GitHub est mise à jour par `outils/mettre_a_jour_stable.sh` (seulement si tous les tests passent), en même temps que ton dossier `Odyssey_Stable`.
- Les rapports de chacun partent sur sa branche `rapports-<prénom>`. Claude les fusionne au début de chaque séance (`outils/fusionner_rapports.sh`).
- Claude répond dans le fichier du testeur (lignes →). Si le testeur a écrit en même temps, `.gitattributes` (`merge=union`) garde les deux textes.
- Le prénom est retenu par Git (`git config odyssey.nom`) : `outils/partage/windows/Mon_nom.bat` (Linux : `linux/Mon_nom.sh`). Les boutons n'envoient que le fichier et les images du testeur.
- **Sécurité des boutons** : `Verifier.bat` (appelé par chaque bouton) répare seul les problèmes connus : dossier « dubious ownership », fusion ou opération coupée, verrou `index.lock` oublié, prénom manquant. Avant chaque mise à jour, le rapport est enregistré puis les autres fichiers sont remis comme à l'origine (Godot en modifie parfois). Fichiers de plus de 90 Mo bloqués (limite GitHub : 100 Mo). Aucun bouton ne se ferme sur une erreur sans l'expliquer ; tout est noté dans `journal_boutons.txt` (chez le testeur, non envoyé).
