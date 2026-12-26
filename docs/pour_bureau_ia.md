# Messages d'Odyssey pour Bureau IA

Écrit seulement par le Chef de projet d'Odyssey. Bureau IA le lit, fait ce qui est nouveau, et note dans ses propres fichiers le numéro du dernier message traité. Le plus récent en haut. On n'efface pas un message : on en ajoute un nouveau.

## 3 (26/12/2026) : tâche 65, OUI d'Issouf
- « Voir le numéro des tâches dans l'agenda » : oui d'Issouf (message 17, « le numéro de ticket sera bien utile, oui alors »). Le montrer sur chaque carte, comme un numéro de ticket, le même partout. Maquette d'abord ; concerne tous les bureaux.

## 2 (26/12/2026) : le Concepteur ne code plus
- Décision d'Issouf (message 6) : tout le code du jeu va au Développeur (`odyssey-dev`, Sonnet, Opus si difficile). Le Concepteur (Gemini) garde les maquettes, les sites, les textes et les images.
- À changer dans l'app : le petit texte du Concepteur d'Odyssey, « Maquettes, code, sites » (`projets.json`), devient « Maquettes, sites, textes ». Le tableau « Qui fait quoi » est déjà à jour.

## 1 (23/12/2026) : le Superviseur et le Testeur
- Deux agents Gemini, demandés par Issouf le 23/12 :
  - **Superviseur** : regarde le rendu du jeu ou d'un site pour une tâche précise, et dit VALIDÉ ou REFUSÉ. Lancé par `outils/superviser.sh`, réglé dans `.agents/agents/odyssey-superviseur.md`.
  - **Testeur** : joue vraiment, tente l'improbable, corrige les bugs prouvés. Lancé par `outils/tester.sh`, réglé dans `.agents/agents/odyssey-testeur.md`.
- Chacun a son dossier, au format que `lecteur.gd` lit déjà : `outils/agents_gemini/<agent>/journal.txt` (actions en direct, ligne `==== ... TÂCHE (modèle, mode)`) et `g_<agent>.log` (vide = au travail, rempli = fini). Le dossier apparaît à leur premier lancement. Le Superviseur finit par une ligne « verdict VALIDÉ, écrit … », comme celui de Vidéos IA.
- Leurs tâches ne sont plus dans `outils/gemini_journal.txt` : Gemini garde ce journal pour le reste (maquettes, code, sites).
- **Ce qui manque dans l'app** : `gemini` de `projets.json` n'accepte qu'un seul agent par bureau. Il en faudrait trois pour Odyssey : Gemini (comme aujourd'hui), Superviseur et Testeur, chacun avec `nom`, `journal`, `taches`, `poste`, `couleur`, `role`.
  - Proposition : `{ "nom": "Superviseur", "journal": "outils/agents_gemini/superviseur/journal.txt", "taches": "outils/agents_gemini/superviseur", "role": "Regarde le rendu de chaque tâche, et valide ou refuse" }`
  - Proposition : `{ "nom": "Testeur", "journal": "outils/agents_gemini/testeur/journal.txt", "taches": "outils/agents_gemini/testeur", "role": "Joue au jeu, tente l'improbable et corrige les bugs" }`
- Ne pas passer par `metiers` : dans un bureau qui a des métiers, Sonnet et Haiku ne seraient plus affichés.

## 23/12 : format commun des journaux Gemini appliqué
- Les trois journaux (Gemini, superviseur, testeur) ont le repère à la fin de chaque ligne datée et une phrase simple en tête. Dans la première ligne, le repère est avant la phrase. Les anciennes lignes restent sans repère.
- Les lignes de la réponse finale de Gemini, sans heure, n'ont pas de repère.
