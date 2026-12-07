# gemini_suivi.py : traduit en direct le flux de Gemini (agy, format stream-json) en un journal lisible.
# Lit l'entrée standard ligne par ligne, écrit chaque action dans le journal (argument 1),
# et affiche à la fin la réponse de Gemini (pour Claude).
import json  # pour lire chaque ligne du flux (une ligne = un événement JSON)
import sys  # pour lire l'entrée et connaître le chemin du journal
import time  # pour mettre l'heure devant chaque ligne

chemin_journal = sys.argv[1]  # le fichier journal que l'utilisateur regarde
sys.stdout.reconfigure(encoding="utf-8")  # accents corrects dans la console Windows
sys.stdin.reconfigure(encoding="utf-8")  # le flux de Gemini est en UTF-8

# Noms d'outils de Gemini, traduits pour l'utilisateur
NOMS = {
    "read_file": "📖 lit",
    "view_file": "📖 lit",
    "list_dir": "📂 regarde le dossier",
    "grep_search": "🔎 cherche",
    "find_by_name": "🔎 cherche le fichier",
    "run_command": "⚙️ lance",
    "write_to_file": "✏️ écrit",
    "replace_file_content": "✏️ modifie",
    "multi_replace_file_content": "✏️ modifie",
    "edit_file": "✏️ modifie",
}


def ecrire(journal, texte):
    """Écrit une ligne avec l'heure dans le journal, tout de suite (pour le suivi en direct)."""
    journal.write(time.strftime("%H:%M:%S") + "  " + texte + "\n")  # l'heure, puis le texte
    journal.flush()  # on vide tout de suite : la fenêtre de suivi le voit aussitôt


def resume_parametres(params):
    """Garde l'essentiel des paramètres d'un outil : chemin, commande ou recherche."""
    for cle in ("CommandLine", "AbsolutePath", "Path", "TargetFile", "DirectoryPath", "SearchPath", "Query", "Pattern"):
        if cle in params:  # le premier paramètre utile trouvé
            valeur = str(params[cle]).replace("C:\\Users\\Sanogo\\Desktop\\Workspace\\projects\\Odyssey\\", "")  # chemin court
            return valeur[:160]  # pas trop long
    return ""  # rien d'utile


deja_vus = set()  # étapes déjà écrites (chaque étape envoie plusieurs mises à jour)
reponse = ""  # la réponse finale de Gemini
with open(chemin_journal, "a", encoding="utf-8") as journal:  # on ajoute à la fin du journal
    ecrire(journal, "▶ Gemini commence la tâche")
    for ligne in sys.stdin:  # chaque événement du flux
        try:
            evt = json.loads(ligne)  # on lit l'événement
        except ValueError:
            if ligne.strip():  # une ligne qui n'est pas du JSON (message d'erreur d'agy)
                ecrire(journal, "⚠ " + ligne.strip()[:200])
            continue
        if evt.get("event") == "step_update":  # une action de Gemini
            etape = evt["step_update"]
            etat = etape.get("state", "")  # ACTIVE, DONE ou ERROR
            cle = (etape.get("step_index"), etat)  # pour n'écrire qu'une fois chaque état
            if etat not in ("DONE", "ERROR") or cle in deja_vus or etape.get("step_type") != "tool":
                continue  # on n'écrit que les outils terminés
            deja_vus.add(cle)
            nom = etape.get("tool_name", "?")  # l'outil utilisé
            params = etape.get("tool_info", {}).get("parameters", {})  # ses paramètres
            texte = NOMS.get(nom, "🔧 " + nom) + "  " + resume_parametres(params)  # phrase lisible
            if etat == "ERROR":  # outil refusé ou en erreur
                texte = "❌ " + texte + "  (refusé ou erreur)"
            ecrire(journal, texte)
        elif evt.get("event") == "result":  # la fin de la tâche
            res = evt["result"]
            reponse = res.get("response", "")  # la réponse finale
            jetons = res.get("usage", {}).get("total_tokens", "?")  # combien Gemini a utilisé
            ecrire(journal, f"■ Fini ({res.get('status', '?')}, {jetons} jetons Gemini)")
            ecrire(journal, "Réponse :\n" + reponse + "\n" + "-" * 60)
print(reponse)  # la réponse, pour Claude
