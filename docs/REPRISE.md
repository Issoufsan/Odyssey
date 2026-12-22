# 📍 REPRISE (pour Claude et Gemini)

**Une page au plus.** Garder 3 notes datées au plus ; les plus vieilles vont en haut de `archives/REPRISE_ancienne.md` (tout l'historique y est, à chercher avec grep).

- **22/12 soir (5e /demarrer, mode NORMAL, Issouf veut y rester)** : Gemini semaine 97 % (remise 29/12 13 h 53). Drive inchangé (18/12), aucun rapport. **Promotion Claude** : jusqu'à 2x la réserve jusqu'au 4/01 1 h, et une remise à zéro gratuite à prendre avant le 24/12 (clau.de/reset) : la lui rappeler le 23/12.
  - **4 notes du site Choix traitées et répondues** → DECISIONS (Valcreux dense, scènes, cris, Vieille Route = C). **Bacs à sable = SÉPARÉS** (points 4 à 7 du plan annulés, étape finie).
  - 🔨 **Gemini, 3 tâches lancées ensemble** (fichiers séparés, fin = « FIN » dans le `.log`) : `g_valcreux_resserre` (étape 1), `g_scene_sept` (étape 2), `g_son_ennemis` (étape 3). À faire ensuite : relire `git diff`, tests, captures, commit, stable.
  - Étapes 4 (bandes noires) et 6 (plein écran Linux) : le code semble DÉJÀ fait (commit 4b3a9531, `reglages.gd`) ; à vérifier puis faire essayer à Issouf. Étape 5 (texte grand) : pas commencée.
  - Site Choix à refabriquer et republier (3 pages passées en « déjà choisies ») ; site Odyssey aussi (route changée).

- **22/12 soir (4e /demarrer, mode NORMAL)** : Gemini semaine 98 % (remise 29/12 13 h 53), 5 h 92 % (remise 22/12 18 h 53). Drive inchangé (18/12), aucun rapport, feuille de route sans nouvelle demande.
  - **3 notes d'Issouf traitées** : (1) Premier lancement = **A + C**, jeu caché derrière, **police lisible** dans les menus du jeu → DECISIONS, idée « Premier lancement », `CHOISIS_10_12`. (2) Scène de l'éveil de Sept : il ne comprenait pas → les images manquaient. (3) « Images absentes du site Choix » → **cause : ~700 images jamais publiées** ; Haiku les publie (4 lots, `scratchpad/lot_*.json`) ; règle ajoutée dans `docs/regles/sites.md`.
  - **Site Choix réparé** : un site garde 512 fichiers au plus → `fabriquer_choix.py` met les images < 20 ko DANS la page (`a_publier.txt` = le reste, publier en mode replace) ; publié (225 fichiers, version 1797950829-b99b) ; réponses écrites aux 3 notes. ⚠️ Page lisible seulement dans l'organisation (trop d'images dans la page) : à regrouper en planches avant de la partager.
  - **Réponses d'Issouf** : Valcreux paraît VIDE (petit village étiré) → maquettes `valcreux_dense` (A resserré + lieux autour, B vides remplis, C marché à petits étals) PUBLIÉES, attendent son choix. Bacs à sable = plan du 18/12 : point 1 (boutique Tessa) était déjà fait, test d'achat ajouté ; point 2 (émotes et « ! ») déjà fait aussi, `test_emotes_valcreux.gd` ajouté ✅ ; point 3 (autel) déjà fait ✅ ; ENSUITE point 4 (fondre les essais dans F2) et 5 (touches F3-F10), à confier à Gemini.
  - **Tests isolés (22/12)** : le zoom d'Issouf (« très proche ») faisait échouer 6 tests ; `tests/lanceur.gd` met des réglages fixes puis remet son fichier. Vrai bug trouvé → nouvelle **étape 4 « Texte grand avec un zoom proche »**. 616/616.
  - Route rangée : « Qui fait quoi selon le mode » et « Carte de l'histoire » → terminées ; **étape 1 = Agrandir Valcreux** (routes obligées faites, commit 93f01f60 ; Issouf doit dire le polissage voulu), 2 = Ranger les bacs à sable.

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

