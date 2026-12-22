# 📍 REPRISE (pour Claude et Gemini)

**Une page au plus.** Garder 3 notes datées au plus ; les plus vieilles vont en haut de `archives/REPRISE_ancienne.md` (tout l'historique y est, à chercher avec grep).

- **22/12 (/demarrer ; mode passé en ⚖️ NORMAL à la demande d'Issouf)** : Gemini 100 % (5 h : remise 22/12 18 h 52 ; semaine : 29/12 13 h 51). Drive inchangé (18/12). Bases : rien de non lu ; discussion « liste des versions » fermée (« déjà réglée »). Aucun rapport de testeur.
  - **Fait** : Valcreux sortie ouest (aller-retour) + fleurs ; boutons du site attendent la base ; fenêtre Suivi Gemini montre le modèle ; `g_*.log` ignorés ; stable 0.1.37 (maj 133) ; site Odyssey publié. Nouveau projet noté : `Projects/Bureau_IA/IDEE.md`.
  - **22/12 après-midi (2e /demarrer)** : Gemini semaine 98 % (remise 29/12 13 h 53). Bases vides, Drive inchangé, aucun rapport. ✅ `rappels_choix.json` rangé par Gemini : `fabriquer_choix.py` PASSE ; site Choix republié (Haiku). Gemini a vu que d'anciennes maquettes (hautegarde_plans, pierrelune_plan, terres_basses) ne suivent plus les choix du 19/12 (château du roi, plusieurs accès, Pierrelune = ville) : à refaire quand on reprendra ces pages.
  - **22/12 15 h (3e /demarrer)** : Gemini semaine 98 %, 5 h 94 %. Bases vides, Drive inchangé, aucun rapport. Gemini fait `g_valcreux_routes` (en cours, 14 h 57). Question d'Issouf : le modèle de la tâche EN COURS ? → déjà affiché au début de la ligne « Tâche : [Hydrogen medium · modifie] » (vérifié avec `--une-fois`) ; s'il ne le voit pas, sa fenêtre tourne avec l'ancien code : la fermer, elle se rouvre à la tâche suivante.
  - **LISTE DES TRAVAUX, dans l'ordre** :
    ✅ Étape 1 « Qui fait quoi selon le mode » : maquette C codée par Gemini (`suivi_quifait.js`), photo vérifiée, commit b960ad85, site Odyssey publié par Haiku.
    🔨 Étape 2 « Agrandir Valcreux » (pas « finie », Issouf ajoutera des demandes) : Gemini fait `outils/g_valcreux_routes.txt` (log `.log`, fin = « FIN ») : décors bloquants (haies, rochers, clôtures, `herbe_dense`) + herbes hautes 2× plus serrées. À relire (`git diff`), `tests_court.bat test_valcreux`, capture, puis commit + stable.
    Économie (22/12) : Issouf coupe Gmail, Claude Docs, PowerPoint, Word, Excel ; il garde Firecrawl.
    5. Puis la route : 3 bacs à sable, 4 bandes noires, 5 plein écran Linux.
  - Fenêtre « Suivi Gemini » : rouvrir (l'ancienne tournait avec le vieux code) ; montre maintenant le modèle (« Hydrogen low · modifie »).

- **19/12 13:02 (Éco, exception d'Issouf : Claude finit la carte)** : **étape 21 « Carte de l'histoire naturelle » FINIE.** 4 régions, 77 lieux (20 = propositions de Claude pour après le ch. 1, qu'Issouf modifiera), missions de `histoire.json` citées dans chaque lieu (+ lien à la main), trajet de l'histoire (menu ☰), dessins au choix, taille, danger, ambiance, à faire, copie, routes depuis la fiche, points de route à glisser, décors et idées à poser. Contrôles : `node outils/tester_carte.js`, `test_appliquer_carte.py` (64), `essai_appliquer_carte.py`. `g_carte_surnoms2.txt` et `g_carte_tout_modifiable.txt` : faits par Claude, NE PAS relancer.
  - **Ajouté ensuite (2 remarques d'Issouf)** : rivières jamais déplacées en entier (ronds pleins = points, ronds pâles = ajouter, ＋ = allonger, losange = largeur) ; carte de travail rangée au zoom (`rangerCases`, `estRange` dans `suivi_carte.js`). À publier par Haiku.
  - **PAS ENREGISTRÉ exprès : le travail Valcreux inachevé** (`valcreux.gd`, `test_valcreux.gd`, `provisoire_foret.tscn` : sortie ouest vers la forêt, fleurs ; tests 11/11) ; la version stable attend donc.
  - **ENSUITE : étape 1 « Agrandir Valcreux »** (reste le pont #36, regarder la carte entière), par Gemini : quota 5 h de retour à 15 h 22, semaine ≈ 8 % jusqu'au lundi 21/12 15 h 59 → petites tâches en Hydrogen, jamais `gemini-4-carbon-high`.
  - Issouf peut tester : site Odyssey > Histoire > Carte.
