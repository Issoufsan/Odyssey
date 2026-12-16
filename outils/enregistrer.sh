#!/bin/sh
# enregistrer.sh : enregistre une étape finie, en une seule commande (15/12, pour économiser la réserve de Claude).
# Utilisation : sh outils/enregistrer.sh "message de l'enregistrement"     (après outils/verifier.sh et outils/etape_finie.py)
#               sh outils/enregistrer.sh --essai                            (fabrique et vérifie les sites, n'enregistre rien)
# Ordre : sites → vérification des pages → commit → push → version stable → liste des fichiers à publier.
# S'arrête à la PREMIÈRE erreur, en disant laquelle. La publication des sites reste à faire par Claude (ou Haiku).
cd "$(dirname "$0")/.." || exit 1                              # Le dossier du projet.
export PYTHONIOENCODING=utf-8                                  # Les accents et les signes dans la fenêtre de Windows.
MESSAGE="$1"
[ -n "$MESSAGE" ] || { echo "Il manque le message : sh outils/enregistrer.sh \"message\""; exit 1; }
SORTIE=$(mktemp); trap 'rm -f "$SORTIE"' EXIT                   # La sortie de chaque commande, montrée seulement si elle échoue.

# Lance une commande sans bruit : « ✅ nom » si elle réussit, sinon ses 15 dernières lignes et l'arrêt.
faire() {
  nom="$1"; shift
  if "$@" > "$SORTIE" 2>&1; then echo "✅ $nom"; else echo "❌ $nom : ARRÊT, la suite n'est pas faite"; tail -15 "$SORTIE"; exit 1; fi
}

# 1) Les 3 sites, puis leur vérification dans Chrome.
sites() {
  faire "temps passé" python outils/suivi_temps.py
  faire "site Odyssey fabriqué" python outils/fabriquer_suivi.py
  faire "site des choix fabriqué" python outils/fabriquer_choix.py
  faire "site Équipe fabriqué" python outils/fabriquer_equipe.py
}
sites
faire "pages vérifiées" python outils/verifier_pages.py
faire "discussions vérifiées" python outils/essai_discussion.py
faire "route du jeu vérifiée" python outils/essai_route.py
[ "$MESSAGE" != "--essai" ] || { echo "=== ESSAI : rien n'est enregistré ==="; git status --short; exit 0; }

# 2) Git : l'enregistrement, puis l'envoi sur GitHub.
echo "--- Fichiers enregistrés :"; git status --short
if [ -n "$(git status --porcelain)" ]; then
  faire "fichiers ajoutés" git add -A
  faire "enregistré" git commit -q -m "$MESSAGE" -m "Co-Authored-By: ${CO_AUTEUR:-Claude Opus 5.5 <noreply@anthropic.com>}"
fi
faire "envoyé sur GitHub" git push -q

# 3) La version stable : son script se termine parfois sans copier (jeu ouvert…), donc on lit son journal.
AVANT=$(wc -l < outils/stable_journal.txt 2>/dev/null || echo 0)
faire "script de la version stable" sh outils/mettre_a_jour_stable.sh
NOUVEAU=$(tail -n "+$((AVANT + 1))" outils/stable_journal.txt)
echo "$NOUVEAU"
case "$NOUVEAU" in *"⚠️"* | *"⏸️"*) echo "❌ version stable : à regarder (voir ci-dessus)"; exit 1 ;; *"➖"*) echo "✅ version stable : rien à changer" ;; *"mise à jour "*) echo "✅ version stable" ;; *) echo "❌ version stable : rien de noté"; exit 1 ;; esac

# 4) Les sites montrent le nouveau numéro de version ; puis ce qu'il reste à publier.
sites
git checkout -q -- TABLEAU_EQUIPE.html docs/SUIVI_TEMPS.md   # Déjà enregistrés : seuls des compteurs viennent de bouger.
echo "--- À PUBLIER (publish_files), puis : python outils/a_publier.py <site> --fait"
for s in choix odyssey equipe; do python outils/a_publier.py "$s" || exit 1; done
