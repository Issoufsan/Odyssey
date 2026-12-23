# gemini_suivi.py : traduit en direct le flux de Gemini (agy, format stream-json) en un journal lisible,
# surveille que Gemini travaille encore (chien de garde), et affiche à la fin sa réponse (pour Claude).
# Utilisation : agy ... | python outils/gemini_suivi.py <journal> <modèle>
# Code de sortie : 0 = fini ; 2 = quota épuisé ; 3 = Gemini bloqué (aucun signe de vie) ; 1 = autre erreur.
import re  # pour raccourcir les chemins
import json  # pour lire chaque ligne du flux (une ligne = un événement JSON)
import os  # pour quitter tout de suite si Gemini est bloqué
import sys  # pour lire l'entrée et les arguments
import threading  # pour le chien de garde, qui tourne à côté
import time  # pour l'heure et les délais

chemin_journal = sys.argv[1]  # le fichier journal que l'utilisateur regarde
modele = sys.argv[2] if len(sys.argv) > 2 else "?"  # le modèle utilisé (affiché en haut)
repere = "  " + sys.argv[3] if len(sys.argv) > 3 else ""  # le repère de la tâche, à la fin de chaque ligne datée (app Bureau IA)
sys.stdout.reconfigure(encoding="utf-8")  # accents corrects dans la console Windows
sys.stdin.reconfigure(encoding="utf-8", errors="replace")  # le flux de Gemini est en UTF-8

ALERTE_APRES = 300  # 5 min sans aucun signe : on prévient
ARRET_APRES = 600  # 10 min sans aucun signe : on considère Gemini bloqué et on arrête (les tests durent moins)

# Noms d'outils de Gemini, traduits pour l'utilisateur
NOMS = {
    "read_file": "📖 lit",
    "view_file": "📖 lit",
    "list_dir": "📂 regarde le dossier",
    "grep_search": "🔎 cherche",
    "find_by_name": "🔎 cherche le fichier",
    "run_command": "⚙️ lance",
    "command_status": "⏱️ attend la commande",
    "manage_task": "⏱️ suit une tâche en fond",
    "write_to_file": "✏️ écrit",
    "write_file": "✏️ écrit",
    "replace_file_content": "✏️ modifie",
    "multi_replace_file_content": "✏️ modifie",
    "edit_file": "✏️ modifie",
    "send_message": "✉️ envoie un message",
    "wait": "⏳ attend",
    "wait_5_seconds": "⏳ attend",
}
# Mots qui, dans une erreur, veulent dire « quota épuisé »
MOTS_QUOTA = ("quota", "rate limit", "resource_exhausted", "limit reached", "exhausted", "429")

journal = open(chemin_journal, "a", encoding="utf-8")  # on ajoute à la fin du journal
verrou = threading.Lock()  # le chien de garde et la lecture écrivent tous les deux
dernier_signe = time.time()  # moment du dernier événement reçu de Gemini
alerte_donnee = False  # pour ne prévenir qu'une fois


def ecrire(texte):
    """Écrit une ligne avec l'heure dans le journal, tout de suite (pour le suivi en direct)."""
    with verrou:  # une seule écriture à la fois
        premiere, saut, suite = texte.partition("\n")  # seule la première ligne est datée
        journal.write(time.strftime("%H:%M:%S") + "  " + premiere + repere + saut + suite + "\n")  # l'heure, le texte, le repère
        journal.flush()  # on vide tout de suite : la fenêtre de suivi le voit aussitôt


def court(chemin):
    """Raccourcit un chemin du projet pour l'affichage."""
    return re.sub(r"C:[\\/]Users[\\/]Sanogo[\\/]Desktop[\\/]Workspace[\\/]projects[\\/]Odyssey[\\/]", "", str(chemin), flags=re.I)  # (projects ou Projects : pareil)


def resume_parametres(params):
    """Garde l'essentiel des paramètres d'un outil : chemin, commande ou recherche."""
    for cle in ("CommandLine", "AbsolutePath", "Path", "TargetFile", "DirectoryPath", "SearchPath", "Query", "Pattern", "Action"):
        if cle in params:  # le premier paramètre utile trouvé
            return court(params[cle])[:160]  # chemin court, pas trop long
    return ""  # rien d'utile


def chien_de_garde():
    """Tourne à côté : prévient si Gemini ne donne plus signe de vie, puis arrête tout s'il est bloqué."""
    global alerte_donnee
    while True:
        time.sleep(15)  # on vérifie toutes les 15 secondes
        silence = time.time() - dernier_signe  # depuis combien de temps rien n'est arrivé
        if silence > ARRET_APRES:  # bloqué trop longtemps : on arrête
            ecrire(f"🛑 GEMINI BLOQUÉ : aucun signe depuis {int(silence // 60)} min. Tâche arrêtée (Claude reprendra ou relancera).")
            print("GEMINI_BLOQUE : aucune réponse depuis 20 min, tâche arrêtée.")  # pour Claude
            sys.stdout.flush()
            os._exit(3)  # on quitte : agy s'arrête à son tour (sa sortie n'a plus de lecteur)
        if silence > ALERTE_APRES and not alerte_donnee:  # long silence : on prévient une fois
            alerte_donnee = True
            ecrire(f"⚠️ Pas de nouvelle de Gemini depuis {int(silence // 60)} min (peut-être une longue commande, ou un blocage).")


threading.Thread(target=chien_de_garde, daemon=True).start()  # le chien de garde démarre

deja_vus = set()  # étapes déjà écrites (chaque étape envoie plusieurs mises à jour)
phrase = ""  # le texte que Gemini est en train d'écrire (il arrive par petits morceaux)
reponse = ""  # la réponse finale de Gemini
code_sortie = 1  # par défaut : erreur (si le flux s'arrête sans résultat)
ecrire(f"▶ Gemini commence la tâche (modèle : {modele})")
for ligne in sys.stdin:  # chaque événement du flux
    dernier_signe = time.time()  # Gemini a donné signe de vie
    alerte_donnee = False  # une nouvelle alerte pourra être donnée plus tard
    try:
        evt = json.loads(ligne)  # on lit l'événement
    except ValueError:
        if ligne.strip():  # une ligne qui n'est pas du JSON (message d'erreur d'agy)
            ecrire("⚠ " + ligne.strip()[:200])
            if any(m in ligne.lower() for m in MOTS_QUOTA):  # message de quota
                code_sortie = 2
        continue
    if evt.get("event") == "init":  # début : on note le numéro de la conversation (pour y répondre plus tard)
        with open("outils/gemini_derniere_conversation.txt", "w", encoding="utf-8") as f:
            f.write(evt.get("conversation_id", ""))  # lu par outils/repondre_gemini.bat
    if evt.get("event") != "step_update":  # pas une étape : peut-être le résultat final
        if evt.get("event") == "result":  # la fin de la tâche
            res = evt["result"]
            reponse = res.get("response", "")  # la réponse finale
            erreur = str(res.get("error", ""))  # l'erreur éventuelle
            jetons = res.get("usage", {}).get("total_tokens", "?")  # combien Gemini a utilisé
            if any(m in erreur.lower() for m in MOTS_QUOTA):  # quota épuisé
                code_sortie = 2
                ecrire("🛑 QUOTA GEMINI ÉPUISÉ : " + erreur[:200])
            elif res.get("status") == "SUCCESS" and not reponse.strip():  # « réussi » mais sans compte rendu : une commande refusée l'a arrêté net (vu le 16/12)
                ecrire("❌ Gemini s'est arrêté sans compte rendu (commande refusée ?) : travail à vérifier, tâche à relancer.")
                print("GEMINI_ARRETE : aucun compte rendu, vérifier git diff et relancer.")  # pour Claude (le code reste 1)
            elif res.get("status") == "SUCCESS":  # tout va bien
                code_sortie = 0
            else:  # autre erreur
                ecrire("❌ Erreur : " + erreur[:200])
            ecrire(f"■ Fini ({'SUCCESS' if code_sortie == 0 else 'ERREUR'}, {jetons} jetons Gemini)")  # SUCCESS seulement s'il y a un compte rendu
            ecrire("Réponse :\n" + reponse)  # la réponse complète de Gemini
            if "?" in reponse:  # Gemini pose peut-être une question
                ecrire("👉 Pour lui répondre toi-même (histoire, noms...) : double-clique outils\\repondre_gemini.bat")
            ecrire("-" * 60)  # séparation avant la tâche suivante
        continue
    etape = evt["step_update"]
    type_etape = etape.get("step_type", "")  # tool, subagent, agent_response...
    etat = etape.get("state", "")  # ACTIVE, DONE ou ERROR
    if type_etape == "agent_response" and "text_delta" in etape:  # Gemini écrit (par morceaux)
        phrase += etape["text_delta"]  # on ajoute le morceau
        while "\n" in phrase:  # une ligne complète : on l'affiche
            ligne_texte, phrase = phrase.split("\n", 1)
            if ligne_texte.strip():  # pas les lignes vides
                ecrire("💬 " + ligne_texte.strip()[:220])
        continue
    if phrase.strip() and type_etape != "agent_response":  # une phrase en cours, sans retour à la ligne
        ecrire("💬 " + phrase.strip()[:220])
        phrase = ""
    cle = (etape.get("conversation_id"), etape.get("step_index"), etat)  # pour n'écrire qu'une fois
    if cle in deja_vus:
        continue
    if type_etape == "subagent" and etat == "ACTIVE":  # Gemini lance un sous-agent
        deja_vus.add(cle)
        for sa in etape.get("subagent_info", {}).get("subagents", []):  # chaque sous-agent lancé
            ecrire(f"🤖 SOUS-AGENT {sa.get('type_name', '?')} ({sa.get('role', '')}) : {sa.get('initial_prompt', '')[:200]}")
    elif type_etape == "subagent" and etat in ("DONE", "ERROR"):  # le sous-agent a fini
        deja_vus.add(cle)
        ecrire("🤖 sous-agent terminé" + ("  ❌ (erreur)" if etat == "ERROR" else ""))
    elif type_etape == "tool" and etat in ("DONE", "ERROR"):  # un outil terminé
        deja_vus.add(cle)
        nom = etape.get("tool_name", "?")  # l'outil utilisé
        params = etape.get("tool_info", {}).get("parameters", {})  # ses paramètres
        texte = NOMS.get(nom, "🔧 " + nom) + "  " + resume_parametres(params)  # phrase lisible
        if etat == "ERROR":  # outil refusé ou en erreur
            texte = "❌ " + texte + "  (refusé ou erreur)"
        ecrire(texte)
print(reponse)  # la réponse, pour Claude
sys.stdout.flush()
os._exit(code_sortie)  # 0 fini, 1 erreur, 2 quota, 3 bloqué
