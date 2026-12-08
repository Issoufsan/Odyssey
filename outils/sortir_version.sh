#!/bin/sh
# sortir_version.sh : crée une VERSION VALIDÉE du jeu (ex. v0.1), seulement à une grande étape décidée par l'utilisateur.
# Les 3 versions d'Odyssey (décidé le 2026-12-08, comme les studios « dev / test / sortie ») :
#   1) Odyssey           = la version de travail (Claude et Gemini) ;
#   2) Odyssey_Stable    = la version de test de l'utilisateur (outils/mettre_a_jour_stable.sh, si tous les tests passent) ;
#   3) Odyssey_Versions/ = les versions validées, une par dossier (v0.1, v0.2...), jamais modifiées ensuite.
# Lancer : sh outils/sortir_version.sh v0.1
cd "$(dirname "$0")/.." || exit 1                              # Le dossier du projet.
NOM="$1"                                                      # Le nom de la version (ex. v0.1).
[ -n "$NOM" ] || { echo "Donne un nom : sh outils/sortir_version.sh v0.1"; exit 1; }
DOSSIER="../Odyssey_Versions/$NOM"                            # Où ranger la copie.
[ -e "$DOSSIER" ] && { echo "La version $NOM existe déjà : on n'y touche pas."; exit 1; }
LIGNE=$(grep "RÉSULTAT" tests/resultats.txt 2>/dev/null | tail -1)   # Le dernier passage des tests.
case "$LIGNE" in
  *", 0 échoués"*) ;;                                         # Tous réussis : on continue.
  *) echo "Tests pas tous réussis (${LIGNE:-aucun résultat}) : pas de version."; exit 1 ;;
esac
[ -z "$(git status --porcelain)" ] || { echo "Des changements ne sont pas enregistrés (git commit d'abord)."; exit 1; }
git tag -a "$NOM" -m "Version $NOM d'Odyssey" || exit 1      # L'étiquette git : on retrouvera toujours cette version.
mkdir -p "../Odyssey_Versions"                                # Le dossier des versions validées.
git clone -q --branch "$NOM" "$(pwd)" "$DOSSIER" || exit 1    # Une copie complète, figée sur cette étiquette.
[ -f "../Odyssey_Stable/Jouer.bat" ] && cp "../Odyssey_Stable/Jouer.bat" "$DOSSIER/"   # Pour la lancer comme la version de test.
git push -q origin "$NOM"                                     # L'étiquette va aussi sur GitHub (archive).
echo "$(date '+%d/%m %H:%M') version $NOM sortie ($(git rev-parse --short HEAD), $LIGNE)" >> outils/stable_journal.txt
echo "Version $NOM prête : $DOSSIER"
