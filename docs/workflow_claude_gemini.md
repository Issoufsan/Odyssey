# Workflow Claude Code + Gemini --- Projet Odyssey

## Objectif

Faire travailler Claude Code et Gemini ensemble sur le développement du
jeu **Odyssey**, un RPG 2D pixel art développé avec Godot.

Le but principal est d'augmenter la capacité de développement disponible
en répartissant les tâches entre deux environnements et leurs quotas
indépendants, plutôt que de faire effectuer tout le travail par Claude
Code.

Cette organisation ne cherche pas à remplacer Claude Code. **Claude Code
reste l'outil principal et le coordinateur du projet. Gemini intervient
comme exécutant délégué lorsque la tâche s'y prête.**

## Décision retenue

-   **Claude Code** reste le point d'entrée principal : compréhension du
    projet, architecture, planification, coordination, arbitrages et
    revue finale.
-   **Gemini via Antigravity CLI (`agy`)** est utilisé comme agent
    secondaire : implémentation de tâches bien délimitées, corrections
    ciblées, refactorisations limitées, génération de tests et analyses
    techniques.
-   **Google AI Pro** fournit l'accès à Antigravity et à ses quotas.
   
-   Il n'est pas nécessaire de migrer tout le projet vers l'application
    Antigravity ni d'abandonner Claude Code.

## Répartition des responsabilités

### Claude Code --- coordinateur principal

Claude doit : 1. Lire les consignes du dépôt et les documents de
référence d'Odyssey avant toute modification. 2. Comprendre les systèmes
existants et leurs dépendances avant de proposer une implémentation. 3.
Découper les demandes complexes en tâches indépendantes et vérifiables.
4. Décider quelles tâches peuvent être déléguées à Gemini. 5. Donner à
Gemini un contexte suffisant, les fichiers concernés, les contraintes et
les critères d'acceptation. 6. Examiner les changements réalisés par
Gemini, vérifier leur cohérence avec l'architecture et les conventions
du projet. 7. Effectuer ou demander les corrections nécessaires, puis
résumer les changements et les tests.

Claude conserve la responsabilité de la cohérence globale du projet. Une
réponse de Gemini ne doit pas être considérée comme validée avant revue.

### Gemini --- exécutant secondaire

Gemini peut recevoir notamment : - une implémentation isolée dans un ou
plusieurs scripts Godot ; - une correction de bug avec étapes de
reproduction ; - une refactorisation limitée dont le comportement
attendu est connu ; - l'ajout ou l'amélioration de tests ; - une analyse
technique ou un audit ciblé ; - une tâche répétitive et clairement
spécifiée.

Gemini ne doit pas décider seul de modifier l'architecture générale, les
systèmes fondamentaux du jeu ou les documents de conception faisant
autorité.

## Règles de délégation

Avant de déléguer, Claude doit vérifier que la tâche est suffisamment
précise et isolable.

Chaque demande à Gemini doit préciser : - le résultat attendu ; - le
contexte fonctionnel dans Odyssey ; - les fichiers qu'il peut lire ou
modifier ; - les fichiers qu'il ne doit pas toucher ; - les conventions
et contraintes Godot à respecter ; - les critères permettant de vérifier
que la tâche est terminée ; - les tests ou vérifications à effectuer.

Si la tâche est trop large, ambiguë ou dépend de décisions
d'architecture, Claude doit d'abord l'analyser et la découper.

### Protection contre les conflits

-   Ne jamais faire modifier simultanément les mêmes fichiers par Claude
    et Gemini.
-   Déléguer une tâche à la fois lorsque les fichiers se recoupent.
-   Pour des tâches réellement indépendantes, utiliser des branches ou
    des worktrees Git séparés si cela est pertinent.
-   Ne pas demander à Gemini de faire un commit automatiquement.
-   Ne pas écraser des modifications locales ou non validées.
-   Avant une tâche importante, vérifier l'état Git et créer un point de
    restauration si nécessaire.
-   Après le travail de Gemini, examiner le diff avant de conserver ses
    modifications.

## Utilisation d'Antigravity CLI

L'outil secondaire prévu est le CLI officiel Antigravity, dont la
commande est `agy`.

Après installation et authentification interactive dans Antigravity CLI,
Claude Code pourra appeler le CLI depuis le dossier du projet pour
exécuter une tâche déléguée.

Exemple de commande de test, sans modification de fichiers :

``` powershell
agy -p "Analyze this Godot project and summarize its architecture. Do not modify any files." --model gemini-4-hydrogen-medium --output-format json
```

Exemple de forme pour une tâche d'implémentation :

``` powershell
agy -p "Implement the following isolated task in this Godot project: [describe task, allowed files, constraints and acceptance criteria]. Do not modify unrelated files. Do not create a Git commit. Report every file changed and every test performed." --model gemini-4-hydrogen-medium --output-format json
```

Les noms de modèles et options disponibles peuvent évoluer. Claude doit
vérifier l'aide et la version installée (`agy --help`, `agy --version`)
au lieu de supposer qu'un nom de modèle ou une option est toujours
disponible.

L'authentification doit se faire par le mécanisme officiel du CLI. Ne
jamais extraire, copier ou réutiliser manuellement des jetons OAuth, ni
transformer Antigravity en proxy de modèle externe.

## Consignes à ajouter à CLAUDE.md

Le bloc suivant peut être ajouté au `CLAUDE.md` du dépôt :

``` markdown
## Collaboration avec Gemini

Claude Code est le coordinateur principal du projet Odyssey. Gemini est un exécutant secondaire accessible via le CLI officiel Antigravity (`agy`).

- Délègue à Gemini les tâches d'implémentation isolées, les corrections ciblées, les refactorisations limitées, les tests et les analyses techniques clairement définies.
- Garde la responsabilité de l'architecture, de la planification globale, des décisions de conception et de la revue finale.
- Avant chaque délégation, fournis à Gemini le contexte nécessaire, les fichiers autorisés, les contraintes et les critères d'acceptation.
- N'autorise jamais Claude et Gemini à modifier simultanément les mêmes fichiers.
- Protège les modifications locales : vérifie `git status`, ne supprime ni n'écrase de changements non validés et ne demande pas de commit automatique à Gemini.
- Après chaque délégation, examine le diff, vérifie les changements et lance les contrôles pertinents avant de considérer la tâche terminée.
- Si `agy` est absent, non authentifié ou en erreur, explique le problème et demande confirmation avant de proposer une autre méthode. Ne prétends jamais qu'une délégation a été effectuée si la commande n'a pas réellement été exécutée.
```

## Première mise en place recommandée

1.  Vérifier que le dépôt Odyssey est propre ou identifier précisément
    les changements locaux :

    ``` powershell
    git status
    ```

2.  Créer un commit de sauvegarde si les changements actuels doivent
    être conservés :

    ``` powershell
    git add .
    git commit -m "Checkpoint before Gemini integration"
    ```

    Ne pas exécuter ces commandes sans vérifier au préalable ce qui sera
    ajouté.

3.  Installer Antigravity CLI depuis la documentation officielle et
    l'authentifier :

    -   Installation Windows : https://antigravity.google/download
    -   Documentation CLI :
        https://antigravity.google/docs/getting-started/

4.  Vérifier :

    ``` powershell
    agy --version
    agy --help
    ```

5.  Lancer le test d'analyse sans modification de fichiers donné plus
    haut.

6.  Ajouter les consignes de collaboration dans `CLAUDE.md`.

7.  Commencer par une petite tâche indépendante et vérifier le résultat
    manuellement.

## Points de vigilance

-   Les quotas sont indépendants, mais leur volume exact n'est pas
    garanti en nombre fixe de tokens. Il dépend des offres, des modèles,
    de la charge et des limites appliquées par les fournisseurs.
-   Le but est de répartir le travail utile entre les deux
    environnements, pas de lancer systématiquement les deux modèles sur
    chaque demande.
-   Une tâche déléguée consomme le quota du service qui l'exécute.
    Claude doit donc réserver son propre quota aux tâches où son
    contexte, son raisonnement ou sa responsabilité de coordination
    apportent le plus de valeur.
-   Les fonctionnalités, les noms de modèles, les tarifs et les limites
    peuvent changer. Vérifier les pages officielles avant toute décision
    d'abonnement ou de configuration.
-   Les documents de conception et les règles existantes du projet
    Odyssey restent la source de vérité. Gemini ne doit pas inventer de
    contenu narratif ni contredire ces documents.

## Résultat attendu

Quand l'utilisateur demande une fonctionnalité pour Odyssey, Claude Code
doit : 1. analyser la demande et les documents du projet ; 2. décider
s'il est utile de déléguer une partie du travail à Gemini ; 3. préparer
une tâche bornée et appeler `agy` si la délégation est pertinente et
disponible ; 4. examiner les changements produits par Gemini ; 5.
intégrer, corriger ou rejeter ces changements selon leur qualité ; 6.
fournir un compte rendu clair des fichiers modifiés, des vérifications
effectuées et des éventuels points restant à traiter.

**Principe central : Claude dirige, Gemini exécute certaines tâches,
Claude vérifie.**
 + plugin à installer : https://github.com/ItsYUGAMES/godot-dev?utm_source=chatgpt.com