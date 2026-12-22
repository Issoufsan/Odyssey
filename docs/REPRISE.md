# 📍 REPRISE (pour Claude et Gemini)

**Une page au plus.** Garder 3 notes datées au plus ; les plus vieilles vont en haut de `archives/REPRISE_ancienne.md` (tout l'historique y est, à chercher avec grep).

- **22/12 (/demarrer ; mode passé en ⚖️ NORMAL à la demande d'Issouf)** : Gemini 100 % (5 h : remise 22/12 18 h 52 ; semaine : 29/12 13 h 51). Drive inchangé (18/12). Bases : rien de non lu ; discussion « liste des versions » fermée (« déjà réglée »). Aucun rapport de testeur.
  - **En cours (Gemini)** : `g_valcreux_finir.txt` (étape 1 : sortie ouest aller-retour, panneau, polissage ; log `outils/g_valcreux_finir.log`, fin = « FIN ») et `g_site_base_lente.txt` (bouton « Mode » du site : « Enregistrement indisponible » quand la base arrive lentement ; `suivi_modele.html`). Ensuite : relire `git diff`, tests, capture, commit, stable, `fabriquer_suivi.py` + republier Odyssey.

- **19/12 13:02 (Éco, exception d'Issouf : Claude finit la carte)** : **étape 21 « Carte de l'histoire naturelle » FINIE.** 4 régions, 77 lieux (20 = propositions de Claude pour après le ch. 1, qu'Issouf modifiera), missions de `histoire.json` citées dans chaque lieu (+ lien à la main), trajet de l'histoire (menu ☰), dessins au choix, taille, danger, ambiance, à faire, copie, routes depuis la fiche, points de route à glisser, décors et idées à poser. Contrôles : `node outils/tester_carte.js`, `test_appliquer_carte.py` (64), `essai_appliquer_carte.py`. `g_carte_surnoms2.txt` et `g_carte_tout_modifiable.txt` : faits par Claude, NE PAS relancer.
  - **Ajouté ensuite (2 remarques d'Issouf)** : rivières jamais déplacées en entier (ronds pleins = points, ronds pâles = ajouter, ＋ = allonger, losange = largeur) ; carte de travail rangée au zoom (`rangerCases`, `estRange` dans `suivi_carte.js`). À publier par Haiku.
  - **PAS ENREGISTRÉ exprès : le travail Valcreux inachevé** (`valcreux.gd`, `test_valcreux.gd`, `provisoire_foret.tscn` : sortie ouest vers la forêt, fleurs ; tests 11/11) ; la version stable attend donc.
  - **ENSUITE : étape 1 « Agrandir Valcreux »** (reste le pont #36, regarder la carte entière), par Gemini : quota 5 h de retour à 15 h 22, semaine ≈ 8 % jusqu'au lundi 21/12 15 h 59 → petites tâches en Hydrogen, jamais `gemini-4-carbon-high`.
  - Issouf peut tester : site Odyssey > Histoire > Carte.
