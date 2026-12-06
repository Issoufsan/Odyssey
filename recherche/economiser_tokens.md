# Économiser des tokens sur un gros projet comme Odyssey

💬 Ta demande (2026-12-07) : « Fais une petite recherche sur comment tu pourrais économiser, même un peu, des tokens sur des gros projets comme ça, et dis-le-moi dans un fichier. »

## 1. D'où viennent les dépenses (chez nous)
Un « token », c'est un petit morceau de texte (environ 3 à 4 lettres). Chaque fois que moi ou un agent lisons ou écrivons du texte, ça coûte des tokens. Chez Odyssey, les plus gros postes sont :
1. **Les agents** : chacun relit les fichiers, le code, lance les tests, regarde des images. C'est le plus cher (souvent 200 000 à 350 000 tokens par agent).
2. **Les gros fichiers relus souvent** : `FEUILLE_DE_ROUTE.md` fait environ 50 000 lettres (≈ 15 000 tokens) et je le relis à chaque étape ; `bible/03_scenario.md` aussi.
3. **Les images** (captures) : chaque image regardée coûte cher.
4. **Les reprises** : un agent coupé en plein travail doit souvent relire avant de continuer.
5. **La conversation elle-même** : plus elle est longue, plus chaque message coûte (tout l'historique est relu).

## 2. Ce que la recherche conseille (adapté à Odyssey)
| Idée | Gain | Pour nous |
|---|---|---|
| **Règles des agents dans leur system prompt** au lieu de les répéter | moyen | ✅ **Fait** : odyssey-dev, odyssey-ecrivain, odyssey-testeur (ton idée). |
| **Modèle plus petit pour les tâches simples** (Sonnet ou Haiku au lieu d'Opus) | **grand** | Proposé : Haiku pour télécharger/ranger des fichiers, Sonnet pour les tâches de code bien cadrées et le testeur, Opus seulement pour les tâches difficiles (histoire, systèmes compliqués). Se règle dans chaque agent (`model:`). |
| **Fichiers lus souvent : courts** (CLAUDE.md de moins de 200 lignes) | moyen | Proposé : **couper la feuille de route** : garder en haut seulement REPRISE + tes demandes + mes questions + les décisions récentes (≈ 10 000 lettres), et mettre l'**historique** et les vieilles décisions dans `ARCHIVES.md` (que je ne lis que si besoin). Tu l'avais aussi demandé (« les vieilles demandes tout en bas, ça prend de l'écran »). |
| **Lire seulement le morceau utile** d'un fichier (chercher le mot, lire 30 lignes) | moyen | Je le fais déjà souvent ; je le ferai systématiquement pour la bible. |
| **Filtrer les sorties des outils** (ne garder que les lignes importantes des tests) | moyen | ✅ Déjà fait (je ne garde que « RÉSULTAT » et les échecs). |
| **Moins d'images, mais mieux** : une planche qui regroupe plusieurs captures en petit | moyen | Proposé : les agents regardent d'abord une planche réduite, et n'agrandissent que ce qui semble faux. |
| **Moins d'agents en même temps sur les mêmes fichiers** | moyen | Proposé : 2 ou 3 agents maximum en parallèle, sur des fichiers séparés (moins de relectures et de conflits). |
| **Éviter les arrêts en plein travail** | moyen | Arrêter **entre** deux tâches plutôt qu'au milieu (sinon l'agent relit tout en reprenant). Je peux te dire « tâches presque finies, j'arrête après ». |
| **Nouvelle conversation entre deux gros sujets** (`/clear`) ou résumé (`/compact`) | **grand** | Toi : quand une étape est enregistrée et que REPRISE est à jour, tu peux taper `/clear` : la conversation repart de zéro, et je relis seulement REPRISE. `/context` montre ce qui prend de la place, `/usage` ce qui a été dépensé. |
| **Ne pas demander « sois bref » dans les règles** | — | Attention : ça peut faire sauter des vérifications. On garde les tests et les captures. |

## 3. Ce que je propose de faire tout de suite
1. Couper `FEUILLE_DE_ROUTE.md` en deux (partie vivante + `ARCHIVES.md`).
2. Mettre un modèle adapté à chaque agent (Sonnet pour odyssey-dev et odyssey-testeur, Opus pour odyssey-ecrivain ; Haiku pour les téléchargements).
3. Règle des captures : planche réduite d'abord.
4. Au plus 3 agents en même temps.

## 4. Ce que tu peux faire, toi
- Taper `/clear` quand une étape est finie et enregistrée (je repartirai de REPRISE).
- Pour mettre en pause : écrire « pause après les tâches en cours » quand c'est possible, plutôt qu'un arrêt immédiat.
- Tes rapports peuvent rester comme ils sont : ils sont courts et très utiles.

## 5. La mémoire de la conversation (ta question du 2026-12-07)
💬 « Pour la mémoire de cette conversation, très longue : tu relis tout ? J'ai vu 30 % de tokens partis en 5 minutes. »
- **Oui** : à chaque message, tout l'historique de la conversation est renvoyé au modèle. Une partie est « en cache » (moins chère), mais plus la conversation est longue, plus **chaque** message coûte. Quand elle devient trop longue, elle est résumée automatiquement (c'est déjà arrivé plusieurs fois ici).
- Les 30 % en 5 minutes viennent surtout des **agents relancés** (chacun relit les fichiers et le code avant de reprendre), plus la longueur de la conversation.
- **Ma vraie mémoire n'a pas besoin de la conversation** : elle est dans des fichiers que je relis au début de chaque séance :
  1. ma mémoire personnelle (tes préférences, les modes, les règles) ;
  2. `CLAUDE.md` du projet (règles et touches) ;
  3. la section **📍 REPRISE** de la feuille de route (ce qui est fait, en cours, à faire) ;
  4. les agents Odyssey (les règles sont dans leur system prompt).
- **Donc la meilleure économie** : quand une étape est **enregistrée** et que REPRISE est à jour, **commencer une nouvelle conversation** (taper `/clear`), puis écrire « reprendre ». Je repars de REPRISE, sans relire des heures d'historique. Je te dirai à chaque fois : « ✅ bon moment pour /clear ».
- Je garde aussi mes messages et mes commandes plus courts.

## Sources (conseils de la communauté, gains annoncés non vérifiés)
- [7 Practical Ways to Reduce Claude Code Token Usage (KDnuggets)](https://kdnuggets.com/7-practical-ways-to-reduce-claude-code-token-usage)
- [9 Ways to Cut Token Consumption in Claude Code (Composio)](https://composio.dev/content/ways-to-cut-token-consumption-in-claude-code)
- [23 Tips for Smart Claude Code Token Saving (Analytics Vidhya)](https://www.analyticsvidhya.com/blog/2026/05/tips-for-claude-code-token-saving/)
- [Claude Code token efficiency (Firecrawl)](https://www.firecrawl.dev/blog/claude-code-token-efficiency)
- [Claude Code token management hacks (MindStudio)](https://www.mindstudio.ai/blog/claude-code-token-management-hacks-3)
