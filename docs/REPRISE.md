# 📍 REPRISE (pour Claude et Gemini)

**Une page au plus.** Garder 3 notes datées au plus ; les plus vieilles vont en haut de `archives/REPRISE_ancienne.md` (tout l'historique y est, à chercher avec grep).

- **22/12 (/demarrer ; mode passé en ⚖️ NORMAL à la demande d'Issouf)** : Gemini 100 % (5 h : remise 22/12 18 h 52 ; semaine : 29/12 13 h 51). Drive inchangé (18/12). Bases : rien de non lu ; discussion « liste des versions » fermée (« déjà réglée »). Aucun rapport de testeur.
  - **Fait** : Valcreux sortie ouest (aller-retour) + fleurs ; boutons du site attendent la base ; fenêtre Suivi Gemini montre le modèle ; `g_*.log` ignorés ; stable 0.1.37 (maj 133) ; site Odyssey publié. Nouveau projet noté : `Projects/Bureau_IA/IDEE.md`.
  - **EN COURS (Gemini, à vérifier en premier après /clear)** : `g_rappels_choix.txt` (log `outils/g_rappels_choix.log`, fin = « FIN ») : il range dans `outils/odyssey_donnees/rappels_choix.json` les anciens choix pas relus (liste : `outils/choix_bloques.txt`). Le site Choix est BLOQUÉ depuis le 18/12 (« ANCIENS CHOIX : site refusé ») à cause de ça.
  - **LISTE DES TRAVAUX, dans l'ordre** :
    1. Relire le `git diff` de `rappels_choix.json`, puis `PYTHONIOENCODING=utf-8 python outils/fabriquer_choix.py` jusqu'à ce qu'il passe (reste refusé → renvoyer à Gemini).
    2. Regarder les maquettes A/B/C de la page « qui_fait_modes » (`outils/choix_quifait_modes_2212.py`, faites par Gemini, pas encore vues ; ajouts sans demande : interrupteur « Simuler : plus de quota », bouton « résumé des changements » → les SIGNALER à Issouf, ne pas les coder d'office), publier le site Choix (Haiku), Issouf choisit.
    3. Étape 1 « Qui fait quoi selon le mode » : coder la lettre choisie (Gemini), 3 modes à égalité dans `qui_fait_quoi.json` (le Normal = aujourd'hui la racine `qui`/`remplacant`), `appliquer_quifait.py`, site Odyssey ; afficher le niveau Hydrogen de Gemini (non modifiable).
    4. Étape 2 « Agrandir Valcreux » : demander à Issouf ce qu'il veut encore polir (AskUserQuestion).
    5. Puis la route : 3 bacs à sable, 4 bandes noires, 5 plein écran Linux.
  - Non enregistrés pour l'instant : `outils/choix_quifait_modes_2212.py`, `outils/fabriquer_choix.py` (import), `rappels_choix.json`, `outils/g_rappels_choix.txt` (commit après l'étape 1 du point ci-dessus).
  - Fenêtre « Suivi Gemini » : rouvrir (l'ancienne tournait avec le vieux code) ; montre maintenant le modèle (« Hydrogen low · modifie »).

- **19/12 13:02 (Éco, exception d'Issouf : Claude finit la carte)** : **étape 21 « Carte de l'histoire naturelle » FINIE.** 4 régions, 77 lieux (20 = propositions de Claude pour après le ch. 1, qu'Issouf modifiera), missions de `histoire.json` citées dans chaque lieu (+ lien à la main), trajet de l'histoire (menu ☰), dessins au choix, taille, danger, ambiance, à faire, copie, routes depuis la fiche, points de route à glisser, décors et idées à poser. Contrôles : `node outils/tester_carte.js`, `test_appliquer_carte.py` (64), `essai_appliquer_carte.py`. `g_carte_surnoms2.txt` et `g_carte_tout_modifiable.txt` : faits par Claude, NE PAS relancer.
  - **Ajouté ensuite (2 remarques d'Issouf)** : rivières jamais déplacées en entier (ronds pleins = points, ronds pâles = ajouter, ＋ = allonger, losange = largeur) ; carte de travail rangée au zoom (`rangerCases`, `estRange` dans `suivi_carte.js`). À publier par Haiku.
  - **PAS ENREGISTRÉ exprès : le travail Valcreux inachevé** (`valcreux.gd`, `test_valcreux.gd`, `provisoire_foret.tscn` : sortie ouest vers la forêt, fleurs ; tests 11/11) ; la version stable attend donc.
  - **ENSUITE : étape 1 « Agrandir Valcreux »** (reste le pont #36, regarder la carte entière), par Gemini : quota 5 h de retour à 15 h 22, semaine ≈ 8 % jusqu'au lundi 21/12 15 h 59 → petites tâches en Hydrogen, jamais `gemini-4-carbon-high`.
  - Issouf peut tester : site Odyssey > Histoire > Carte.
