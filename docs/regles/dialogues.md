# Dialogues et affinités

Texte complet des règles, sorti de `CLAUDE.md` le 18/12 pour alléger les conversations. `CLAUDE.md` passe avant en cas de différence.

## Dialogues à choix et affinités
- Les textes : `jeu/dialogues/<lieu>.gd` (format expliqué en tête de `jeu/dialogues/valcreux.gd`). Le moteur : `jeu/systemes/dialogues.gd`. Nouveau fichier de lieu : l'ajouter à `Dialogues.FICHIERS`.
- Un personnage dit la **1re conversation** de sa liste dont les conditions (`"si"`) sont vraies (moment, météo, drapeau, quête, affinité, lieu) ; sinon ses répliques habituelles. Les répliques de **quête** passent toujours avant.
- Le héros parle **seulement par des choix** (2-3 réponses, 1re personne, 40 lettres max). Conséquences : `affinite`, `drapeau`, `quete_...`, `objet`, `pieces` ; l'affinité ne compte qu'à la 1re fois (choix déjà vu = plus pâle).
- Affinité 0-10 (`amitie.gd`), jamais de chiffre à l'écran : paliers Inconnu, Brouillé, Distant, Connaissance, Ami, Proche, Lié (journal, onglet « Liens ») ; ♥ / 💢 sur le PNJ quand elle change. Sauvegarde : `Amitie.vers_donnees()` (contient aussi les drapeaux et choix vus).
