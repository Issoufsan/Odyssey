# suivi_temps.py : calcule le temps passé sur Odyssey et l'écrit dans docs/SUIVI_TEMPS.md.
# Il lit l'historique des conversations avec Claude (chaque message a une date et une heure)
# et garde les conversations qui parlent du projet Odyssey.
# Une « séance » = des messages qui se suivent ; une pause de plus de 30 minutes coupe la séance.
# Lancer : python outils/suivi_temps.py   (Claude le relance à chaque étape)

import json, glob, os, datetime, collections

HISTORIQUE = os.path.expanduser(r"~\.claude\projects")   # Où sont les conversations (un dossier par projet ouvert).
MARQUE = "Odyssey"                     # Une conversation compte si elle parle souvent du projet.
PAUSE_MAX = datetime.timedelta(minutes=30)
SORTIE = os.path.join(os.path.dirname(__file__), "..", "docs", "SUIVI_TEMPS.md")

instants = []                          # Les heures de tous les messages des conversations Odyssey.
for fichier in glob.glob(os.path.join(HISTORIQUE, "*", "*.jsonl")):   # Toutes les conversations, de tous les dossiers.
    texte = open(fichier, encoding="utf-8", errors="ignore").read()
    if texte.count(MARQUE) < 300:       # Conversation qui ne porte pas sur Odyssey.
        continue
    for ligne in texte.splitlines():
        try:
            d = json.loads(ligne)
        except ValueError:
            continue
        if d.get("type") in ("user", "assistant") and d.get("timestamp"):
            t = datetime.datetime.fromisoformat(d["timestamp"].replace("Z", "+00:00")).astimezone()   # Heure de France.
            instants.append(t)
instants.sort()

seances = []                           # [début, fin]
for t in instants:
    if seances and t - seances[-1][1] <= PAUSE_MAX:
        seances[-1][1] = t
    else:
        seances.append([t, t])

par_jour = collections.OrderedDict()
for debut, fin in seances:
    par_jour.setdefault(debut.date(), []).append((debut, fin))

def hm(duree):
    minutes = int(duree.total_seconds() // 60)
    return "%d h %02d" % (minutes // 60, minutes % 60)

total = sum((f - d for d, f in seances), datetime.timedelta())
lignes = ["# Suivi du temps passé sur Odyssey", "",
          "Calculé automatiquement depuis l'historique des conversations (`outils/suivi_temps.py`).",
          "Une pause de plus de 30 minutes coupe une séance. Le temps où tu testes le jeu seul n'est pas compté.", "",
          "**Temps total : %s** (sur %d jours)" % (hm(total), len(par_jour)), "",
          "| Jour | Séances | Temps |", "|---|---|---|"]
# L'estimation du temps restant (demande du 08/12) : à revoir à chaque version (Claude la met à jour ici).
ESTIMATION = [
    "## Estimation : jusqu'au prologue jouable (version 0.4)", "",
    "- Estimé le 08/12/2026 : **≈ 50 à 80 h de travail**, soit **2 à 4 semaines** au rythme actuel (≈ 5 h par jour de séance).",
    "- Reste surtout le CONTENU : ouverture animée, étapes 1 à 10 de l'histoire, Bois des Murmures, Crypte, Gardien, Système, Sept, grand menu (Tab), polissage.",
    "- Règle (08/12) : la liste de la version en cours est FIXÉE ; tes nouvelles idées attendent la validation de la version (`docs/OBJECTIF_V1.md`).",
    "- Prochaine estimation, plus sûre : à la sortie de la 0.2.", "",
]
lignes[7:7] = ESTIMATION
for jour, liste in par_jour.items():
    s = ", ".join("%s–%s" % (d.strftime("%H:%M"), f.strftime("%H:%M")) for d, f in liste)
    lignes.append("| %s | %s | %s |" % (jour.strftime("%d/%m/%Y"), s, hm(sum((f - d for d, f in liste), datetime.timedelta()))))
open(SORTIE, "w", encoding="utf-8").write("\n".join(lignes) + "\n")
import sys
sys.stdout.reconfigure(encoding="utf-8", errors="replace")   # (la console Windows ne connaît pas tous les signes)
print("\n".join(lignes))
