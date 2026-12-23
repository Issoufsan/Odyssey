#!/bin/sh
# tester.sh : le TESTEUR (Gemini) joue, tente des situations improbables, et corrige les bugs (23/12, demande d'Issouf).
# Utilisation : sh outils/tester.sh <nom> "quoi tester" [rapport]     (« rapport » : il cherche sans rien corriger)
#   Exemple : sh outils/tester.sh boutique "la boutique et la quête de Maëlle (F7)"
# Pour suivre le guide d'une zone de docs/zones_de_test.md sans corriger : outils/chasse.sh.
cd "$(dirname "$0")/.." || exit 1                                          # Le dossier du projet.
NOM="$1"; SUJET="$2"                                                       # Le nom court et ce qu'il faut tester.
[ -n "$NOM" ] && [ -n "$SUJET" ] || { echo "Utilisation : sh outils/tester.sh <nom> \"quoi tester\" [rapport]"; exit 1; }
RAPPORT="rapports_gemini/test_${NOM}_$(date +%Y-%m-%d).md"                 # Où il écrit.
DROITS="Tu PEUX corriger les bugs prouvés, en suivant la partie « Corriger » de ton fichier d'agent. INTERDIT : les fichiers déjà modifiés selon git status, bible/, project.godot, les dialogues, python, git commit."
[ "$3" = "rapport" ] && DROITS="RAPPORT SEULEMENT : ne modifie ni le jeu ni les tests. INTERDIT : python, git commit."   # Il cherche, c'est tout.
GEMINI_TITRE="Le testeur essaie : $SUJET" GEMINI_AGENT=testeur sh outils/gemini.sh "BUT : tu ES le testeur : lis .agents/agents/odyssey-testeur.md et suis-le. Teste : $SUJET

$DROITS
FICHIERS : $RAPPORT, tes parties outils/robot/parties/test_${NOM}*.txt, et ce que tes droits permettent.
FINI QUAND : au moins 8 situations improbables JOUÉES (images regardées, son écouté), chacune notée dans $RAPPORT avec ce qui s'est passé ; les bugs corrigés ont chacun leur test et ont été rejoués. 30 images au plus." precis accept-edits 35 tests
