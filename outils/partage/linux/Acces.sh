#!/bin/bash
# Acces.sh : la mise a jour est-elle en attente pour ce testeur ? (decision du 10/12)
# A chaque nouvelle version du jeu (0.2, 0.3...), ceux qui n'ont envoye AUCUN rapport pendant la version d'avant
# sont dans outils/partage/acces.txt : prenom, version, empreinte de leur cle.
# Issouf leur envoie un Mettre_a_jour.sh avec leur cle (ligne "# CLE=...") : il remplace l'ancien, et c'est debloque.
# Rend le code 2 si la mise a jour est en attente (et l'explique), 0 sinon. Le jeu actuel reste jouable.
# A lancer avec "bash" (pas "source"), depuis le dossier du jeu.
JOURNAL="${JOURNAL:-$PWD/journal_boutons.txt}" # Le journal des boutons.
QUI=$(git config odyssey.nom 2>/dev/null || true) # Le prenom du testeur.
[ -n "$QUI" ] || exit 0 # Pas encore de prenom : rien a verifier.
# 1) Une cle dans Mettre_a_jour.sh (envoye par Issouf) ? On la garde dans .git (jamais effacee par les mises a jour).
CLE=$(sed -n 's/^# CLE=//p' Mettre_a_jour.sh 2>/dev/null | head -1 | tr -d '\r') # La cle, si le fichier en a une.
[ -n "$CLE" ] && printf '%s' "$CLE" > .git/odyssey_cle.txt # Gardee sans retour a la ligne (meme empreinte que sous Windows).
# 2) La liste de la derniere version stable (lue sur GitHub, sans l'installer).
git fetch -q origin stable >> "$JOURNAL" 2>&1 || true # Recupere la derniere version, sans la poser.
LIGNE=$(git show origin/stable:outils/partage/acces.txt 2>/dev/null | tr -d '\r' | awk -v q="$QUI" 'tolower($1)==tolower(q)' | head -1) # Sa ligne.
[ -n "$LIGNE" ] || exit 0 # Pas dans la liste : mise a jour libre.
VERSION=$(echo "$LIGNE" | awk '{print $2}') # La nouvelle version.
EMPREINTE=$(echo "$LIGNE" | awk '{print $3}') # L'empreinte de sa cle.
# 3) Sa cle est-elle la bonne ? On compare les empreintes : la cle elle-meme n'est jamais dans le jeu.
MIENNE=$(git hash-object --no-filters .git/odyssey_cle.txt 2>/dev/null || true) # L'empreinte de la cle gardee.
[ "$MIENNE" = "$EMPREINTE" ] && exit 0 # La bonne cle : mise a jour libre.
echo "acces : mise a jour $VERSION en attente" >> "$JOURNAL" # Note dans le journal.
echo "" # Ligne vide.
echo "==================================================" # Cadre.
echo "  LA VERSION $VERSION D'ODYSSEY EST SORTIE !" # Titre.
echo "  Ta mise a jour est en attente : aucun rapport n'a ete envoye" # Pourquoi.
echo "  pendant la version precedente." # Suite.
echo "  Pour l'avoir : demande a Issouf ton fichier Mettre_a_jour.sh," # Quoi faire.
echo "  remplace l'ancien par celui-ci dans ce dossier, puis lance-le." # Suite.
echo "  En attendant, tu peux jouer a ta version actuelle." # Rassure.
echo "==================================================" # Cadre.
echo "" # Ligne vide.
exit 2 # En attente.
