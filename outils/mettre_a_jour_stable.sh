#!/bin/sh
# mettre_a_jour_stable.sh : met à jour la VERSION STABLE (dossier ../Odyssey_Stable, celle que l'utilisateur joue).
# Comme les vrais studios : on ne donne aux testeurs que des versions qui ont passé TOUS les tests.
# Claude le lance après chaque « git commit » d'une étape vérifiée (CLAUDE.md, liste de vérification, point 7).
#
# Les dossiers (règles du 08/12, pour ne JAMAIS toucher la partie de l'utilisateur) :
#   Odyssey        = notre dossier de travail : c'est ICI qu'on lance le jeu et les tests (sauvegardes : %APPDATA%/Godot/app_userdata/Odyssey) ;
#   ../Odyssey_Stable = la copie de l'utilisateur : on n'y lance JAMAIS de test (sauvegardes à part : %APPDATA%/Odyssey_Stable).
# La copie stable n'est mise à jour que si les tests sont parfaits ET si l'utilisateur ne joue pas à ce moment-là.
# Et seulement si quelque chose CHANGE pour celui qui joue (16/12, demande d'Issouf) : le jeu, les boutons et nouveautés
# (outils/partage/), ou une réponse (→) à un rapport de testeur. Sites, maquettes, documents : enregistrés, sans mise à jour ni tests.
# « sh outils/mettre_a_jour_stable.sh --forcer » : la mise à jour part quand même (bouton « maj-testeurs » du site).
cd "$(dirname "$0")/.." || exit 1                              # Le dossier du projet.
STABLE="../Odyssey_Stable"                                    # La copie que l'utilisateur joue.
JOURNAL="outils/stable_journal.txt"                           # Ce qui s'est passé (date, version, raison).
GODOT="$LOCALAPPDATA/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.7.2-stable_win64_console.exe"
VERSION=$(git rev-parse --short HEAD)                         # L'enregistrement à copier.
noter() { echo "$(date '+%d/%m %H:%M') $1" >> "$JOURNAL"; }   # Écrit une ligne dans le journal.

# Met une copie sur la version VERSION, avec son propre dossier de sauvegardes, puis refait la liste des scripts de Godot.
preparer() {   # $1 = dossier de la copie, $2 = nom de son dossier de sauvegardes
  git -C "$1" fetch -q "$(pwd)" HEAD || return 1              # Prend la version directement dans ce dossier (sans Internet).
  git -C "$1" reset -q --hard FETCH_HEAD || return 1          # La copie devient exactement cette version (Jouer.bat et Mon_rapport.bat restent).
  sed -i "s|^config/name=\"Odyssey\"$|config/name=\"Odyssey\"\nconfig/use_custom_user_dir=true\nconfig/custom_user_dir_name=\"$2\"|" "$1/project.godot"   # Ses sauvegardes à part.
  # Godot garde dans .godot/ la liste des scripts nommés (class_name) : git ne la met pas à jour.
  # Sans ce passage, les nouveaux scripts sont « introuvables » et le jeu ne démarre pas (bug du 08/12).
  [ "$JEU_CHANGE" = "0" ] || "$GODOT" --headless --path "$1" --editor --quit > /dev/null 2>&1   # Inutile si le jeu n'a pas changé.
}

# 0) Le tableau de l'équipe (TABLEAU_EQUIPE.html, que les testeurs ouvrent) suit toujours TABLEAU_EQUIPE.md.
python outils/fabriquer_equipe.py > /dev/null 2>&1
# (Il écrit aussi le détail des tâches dans rapports/<prénom>.md : ces fichiers-là peuvent changer en même temps.)
if [ -n "$(git status --porcelain TABLEAU_EQUIPE.html rapports/)" ] && [ "$(git status --porcelain | grep -v -e 'TABLEAU_EQUIPE.html' -e ' rapports/' -c)" = "0" ]; then
  git add TABLEAU_EQUIPE.html rapports/ && git commit -q -m "Tableau de l'équipe et tâches des testeurs à jour" && VERSION=$(git rev-parse --short HEAD)
fi

# 1) VÉRIFICATION ici, dans Odyssey : seulement si tout est enregistré (sinon les tests verraient un travail en cours de Gemini).
[ -z "$(git status --porcelain -- . ':!outils' ':!rapports_gemini'; git status --porcelain -- outils/partage)" ] || { noter "⏸️ $VERSION PAS copiée : des fichiers ne sont pas enregistrés (travail en cours)"; exit 0; }
# Le JEU a-t-il changé depuis la version stable ? Sinon (seulement des textes : rapports, tableau, documents),
# les tests sont inutiles et la mise à jour prend quelques secondes au lieu de plusieurs minutes (09/12).
DERNIERE=$(git -C "$STABLE" rev-parse -q --verify HEAD 2>/dev/null)                    # La version que joue l'équipe.
# Rien de nouveau pour celui qui joue ? On s'arrête ici : pas de tests, pas de numéro de plus.
nouveau_pour_le_joueur() {
  [ -n "$DERNIERE" ] && git cat-file -e "$DERNIERE" 2>/dev/null || return 0            # On ne sait pas : on fait la mise à jour.
  grep -q '^nouvelle=1' VERSION.txt && return 0                                        # Une nouvelle version vient d'être décidée (0.2…).
  git diff --name-only "$DERNIERE" HEAD | grep -qE '^(jeu|assets|addons|outils/partage)/|^project\.godot$' && return 0
  git diff "$DERNIERE" HEAD -- rapports/ ':!rapports/issouf.md' | grep -qE '^\+ *→' && return 0   # Une réponse à un testeur.
  return 1
}
if [ "$1" != "--forcer" ] && ! nouveau_pour_le_joueur; then
  git push -q 2>/dev/null                                                                # (Le tableau de l'étape 0, s'il vient d'être enregistré.)
  noter "➖ $VERSION : rien de nouveau pour celui qui joue, pas de mise à jour"; exit 0
fi
# Les boutons des testeurs (Installer, Jouer…) : vérifiés À CHAQUE fois (bug du 09/12 : une parenthèse dans un message
# fermait Installer.bat). Une erreur = la version ne part pas : sinon TOUS les testeurs pourraient être bloqués.
BOUTONS=$(PYTHONIOENCODING=utf-8 python outils/verifier_boutons.py 2>&1) || { noter "⚠️ $VERSION PAS copiée : boutons des testeurs en erreur : $(echo "$BOUTONS" | head -3 | tr '\n' ' ')"; exit 1; }
# Les pages de l'équipe (TABLEAU_EQUIPE.html, site Équipe) : ouvertes dans Chrome sans écran, À CHAQUE fois (11/12 :
# la mise à jour 87 avait une erreur qui cassait tous les onglets du tableau des testeurs). Une erreur = la version ne part pas.
PAGES=$(PYTHONIOENCODING=utf-8 python outils/verifier_pages.py 2>&1) || { noter "⚠️ $VERSION PAS copiée : pages de l'équipe en erreur : $(echo "$PAGES" | head -3 | tr '\n' ' ')"; exit 1; }
JEU_CHANGE=1                                                                             # Par prudence : changé, si on ne sait pas.
if [ -n "$DERNIERE" ] && git cat-file -e "$DERNIERE" 2>/dev/null; then
  git diff --name-only "$DERNIERE" HEAD | grep -qE '^(jeu|assets|addons)/|^project\.godot$' || JEU_CHANGE=0   # (Pas outils/*.gd : 16/12, une maquette avait lancé tous les tests.)
fi
if [ "$JEU_CHANGE" = "1" ]; then
ERREURS=$("$GODOT" --headless --path . --quit-after 300 2>&1 | grep -c "SCRIPT ERROR")   # Le jeu démarre-t-il proprement ?
[ "$ERREURS" = "0" ] || { noter "⚠️ $VERSION PAS copiée : $ERREURS erreurs au démarrage"; exit 1; }
sh outils/tests_paralleles.sh > /dev/null 2>&1                                          # TOUS les tests, en 6 groupes à la fois (jamais un résultat partiel).
ERREURS=$(grep -c "SCRIPT ERROR" tests/sortie_complete.txt)                              # Une erreur de script pendant les tests ?
[ "$ERREURS" = "0" ] || { noter "⚠️ $VERSION PAS copiée : $ERREURS erreurs de script pendant les tests (tests/sortie_complete.txt)"; exit 1; }
LIGNE=$(grep "RÉSULTAT" tests/resultats.txt 2>/dev/null | tail -1)
case "$LIGNE" in
  *", 0 échoués"*) ;;
  *) noter "⚠️ $VERSION PAS copiée (tests : ${LIGNE:-aucun résultat})"; exit 1 ;;
esac
else
  LIGNE="jeu inchangé : tests sautés"                                                     # Seulement des textes.
fi

# 2) L'utilisateur joue-t-il en ce moment ? Alors on attend la prochaine fois.
if powershell -NoProfile -Command "Get-CimInstance Win32_Process -Filter \"Name like 'Godot%'\" | Where-Object { \$_.CommandLine -like '*Odyssey_Stable*' }" 2>/dev/null | grep -q .; then
  noter "⏸️ $VERSION vérifiée ($LIGNE) mais PAS copiée : le jeu stable est ouvert (partie en cours)"; exit 0
fi

# 3) COPIE dans la version stable (aucun test lancé ici).
[ -e "$STABLE/.git" ] || { noter "pas de dossier Odyssey_Stable"; exit 0; }
ANCIEN="$APPDATA/Godot/app_userdata/Odyssey"                  # Le dossier de sauvegardes d'avant (partagé avec le travail).
NOUVEAU="$APPDATA/Odyssey_Stable"                             # Le dossier de sauvegardes de la version stable.
if [ ! -d "$NOUVEAU" ] && [ -d "$ANCIEN" ]; then              # Une seule fois : on recopie la partie de l'utilisateur.
  mkdir -p "$NOUVEAU"
  cp -r "$ANCIEN/sauvegardes" "$NOUVEAU/" 2>/dev/null
  for f in reglages.cfg parametres.cfg apparence_heros.tres; do cp "$ANCIEN/$f" "$NOUVEAU/" 2>/dev/null; done
  noter "parties et réglages recopiés dans $NOUVEAU"
fi
# Le NUMÉRO DE VERSION (VERSION.txt, lu par le jeu et le tableau) : la mise à jour avance toujours d'un cran,
# le jeu seulement s'il a changé (0.1.4 → 0.1.5). Enregistré tout seul, avant la copie.
MAJ=$(sed -n 's/^maj=//p' VERSION.txt); JEU=$(sed -n 's/^jeu=//p' VERSION.txt)
MAJ=$((MAJ + 1))
# (Sauf juste après « python outils/acces.py version 0.2 » : ligne nouvelle=1, la version part telle quelle, en 0.2.0.)
[ "$JEU_CHANGE" = "1" ] && ! grep -q '^nouvelle=1' VERSION.txt && JEU="${JEU%.*}.$(( ${JEU##*.} + 1 ))"
# Le numéro suit la version en cours de docs/OBJECTIF_V1.md, « OÙ ON EN EST (version 0.2 … » (22/12 : le jeu était resté en 0.1 après la validation du 18/12).
COURS=$(grep -oE 'OÙ ON EN EST \(version [0-9]+\.[0-9]+' docs/OBJECTIF_V1.md | head -1 | grep -oE '[0-9]+\.[0-9]+$')
[ -n "$COURS" ] && [ "$COURS" != "${JEU%.*}" ] && JEU="$COURS.0"                          # Changement de version : 0.1.42 → 0.2.0 (sans bloquer les testeurs).
printf 'jeu=%s\nmaj=%s\ndate=%s\n' "$JEU" "$MAJ" "$(date '+%d/%m')" > VERSION.txt
python outils/fabriquer_equipe.py > /dev/null 2>&1                                       # Le tableau des testeurs montre le nouveau numéro.
git add VERSION.txt TABLEAU_EQUIPE.html && git commit -q -m "Version $JEU (mise à jour $MAJ)" && VERSION=$(git rev-parse --short HEAD)
git push -q 2>/dev/null                                                                  # La branche de travail aussi (sinon elle aurait un retard).
preparer "$STABLE" "Odyssey_Stable" || { noter "⚠️ $VERSION : copie stable impossible"; exit 1; }
noter "mise à jour $MAJ (jeu $JEU) → $VERSION ($LIGNE)"
# 4) PARTAGE : la même version va sur la branche « stable » de GitHub (celle des collaborateurs, voir outils/partage/PARTAGE.md).
git push -q origin HEAD:stable 2>/dev/null && noter "branche stable (GitHub) → $VERSION" || noter "⚠️ branche stable (GitHub) pas envoyée (Internet ?)"
git push -q origin HEAD:main 2>/dev/null || noter "⚠️ branche main (GitHub) pas avancée"   # main suit stable : GitHub lance le mail du lundi depuis main.
