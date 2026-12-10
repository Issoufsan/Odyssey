#!/bin/bash
# Mon_nom.sh : trouve le prenom du testeur et le met dans NOM (en minuscules).
# Les prenoms possibles = les fichiers du dossier rapports/ (un testeur ajoute par Issouf a son fichier).
# Le prenom est demande UNE fois, puis retenu par Git (git config odyssey.nom).

NOM="" # Reinitialise le prenom avant la recherche.
ESSAIS=0 # Compteur de tentatives pour ne jamais boucler a l'infini.
LISTE="" # Liste des prenoms connus dans rapports/.

for FICHIER in $(git ls-tree --name-only HEAD rapports/ 2>/dev/null); do # Prenoms lus dans Git (chaque testeur n'a que SON fichier sur son PC).
	[ "$(basename "$FICHIER" .md)" = "testeur" ] && continue # Le compte cache n'est pas affiche.
	LISTE="$LISTE $(basename "$FICHIER" .md)" # Ajoute le nom sans extension a la liste.
done

# 1) Deja retenu ?
NOM=$(git config odyssey.nom 2>/dev/null || true) # Lit le prenom deja enregistre dans la config Git.
NOM=$(printf '%s' "$NOM" | tr '[:upper:]' '[:lower:]' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//') # Met en minuscules et retire les espaces.

# 2) Sinon, les anciens testeurs : Git connait deja leur prenom (ex. Yanis).
if [ -z "$NOM" ]; then # Si aucun prenom odyssey.nom n'est enregistre.
	CANDIDAT=$(git config user.name 2>/dev/null || true) # Lit le nom d'utilisateur Git existant.
	CANDIDAT=$(printf '%s' "$CANDIDAT" | tr '[:upper:]' '[:lower:]' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//') # Normalise le candidat en minuscules.
	if [ -n "$CANDIDAT" ] && git cat-file -e "HEAD:rapports/$CANDIDAT.md" 2>/dev/null; then # Verifie qu'un fichier de rapport existe pour ce nom.
		NOM="$CANDIDAT" # Retient ce prenom.
	fi
fi

if [ -n "$NOM" ] && ! git cat-file -e "HEAD:rapports/$NOM.md" 2>/dev/null; then # Verifie que le fichier du prenom retenu existe toujours (dans Git).
	NOM="" # Sinon efface le prenom pour le redemander.
fi

# 3) Sinon, on le demande (5 essais maximum, pour ne jamais tourner en rond).
while [ -z "$NOM" ]; do # Tant que le prenom n'est pas valide.
	ESSAIS=$((ESSAIS + 1)) # Incremente le nombre d'essais.
	if [ "$ESSAIS" -gt 5 ]; then # Arrete apres 5 tentatives ratees.
		echo "[ERREUR] Prenom non reconnu. Si tu es un nouveau testeur, demande a Issouf de t'ajouter." # Informe le testeur.
		NOM="" # Laisse NOM vide pour signaler l'echec.
		return 1 2>/dev/null || exit 1 # Retourne une erreur (compatible source ou execution directe).
	fi
	read -r -p "Ton prenom : " NOM || NOM="" # Demande le prenom au testeur au clavier.
	NOM=$(printf '%s' "$NOM" | tr '[:upper:]' '[:lower:]' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//') # Passe en minuscules (Denis -> denis) et retire les espaces.
	if [ -z "$NOM" ]; then # Si le testeur a valide sans rien ecrire.
		continue # Redemande au tour suivant.
	fi
	if ! git cat-file -e "HEAD:rapports/$NOM.md" 2>/dev/null; then # Verifie si ce prenom correspond a un fichier dans rapports/.
		echo "Prenom inconnu. Prenoms prevus :$LISTE" # Affiche la liste des prenoms attendus.
		NOM="" # Vide NOM pour recommencer la saisie.
	fi
done

# Retient le prenom, et donne un nom a Git (sinon il refuse d'enregistrer : bug du 08/12).
git config odyssey.nom "$NOM" # Sauvegarde le prenom dans la configuration locale Git.
git config user.name >/dev/null 2>&1 || git config user.name "$NOM" # Definit user.name s'il est absent.
git config user.email >/dev/null 2>&1 || git config user.email "$NOM@testeur.odyssey" # Definit user.email s'il est absent.
return 0 2>/dev/null || exit 0 # Termine avec succes (compatible source ou execution directe).
