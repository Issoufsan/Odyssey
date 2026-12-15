# Essaie etape_finie.py dans un dossier temporaire. Lancer : python outils/essai_etape_finie.py → « OK » ou les problèmes.
import datetime
import sys
import tempfile
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from etape_finie import ranger

OBJECTIF = "## ⏭️ PROCHAINES ÉTAPES (ordre)\n\n> Note\n\n1. 🔨 **Un** : a\n    - **Priorité haute** : x [Jeu]\n2. ⬜ **Deux** : b\n    - **Priorité basse** : y [Jeu]\n3. ⬜ **Trois** : c\n\n## ✅ ÉTAPES TERMINÉES (récente en haut)\n\n- ✅ **Vieille** : z\n"
TABLEAU = "| N° | Signalé le | Version | Zone | Par | Gravité | Quoi | Pris | Le | État |\n|---|---|---|---|---|---|---|---|---|---|\n| 💡#36 | 14/12 | v | Jeu | Issouf | 🟢 | Ponts | Claude | 14/12 | ⬜ à faire |\n| #3 | 14/12 | v | Jeu | Yanis | 🟢 | Vu | Claude | 14/12 | ✅ fermé |\n"
REPRISE = "# REPRISE\n\n- **hier** : ancien\n"
QUAND = datetime.datetime(2026, 12, 15, 16, 5)     # Une date fixe, pour comparer.


# Remet les trois petits fichiers (l'un avec les fins de ligne de Windows).
def preparer(d: Path) -> None:
    (d / "docs").mkdir(exist_ok=True)
    (d / "docs/OBJECTIF_V1.md").write_bytes(OBJECTIF.replace("\n", "\r\n").encode())
    (d / "TABLEAU_EQUIPE.md").write_bytes(TABLEAU.encode())
    (d / "docs/REPRISE.md").write_bytes(REPRISE.encode())


def main() -> None:
    sys.stdout.reconfigure(encoding="utf-8")
    rate = []                                      # Les problèmes trouvés.
    with tempfile.TemporaryDirectory() as t:
        d = Path(t)
        lire = lambda n: (d / n).read_bytes().decode()
        preparer(d)
        ranger(d, 2, "deux", "fait", ["36=au village"], "Trois", QUAND, True)
        if lire("docs/REPRISE.md") != REPRISE:
            rate.append("--essai a écrit")
        ranger(d, 2, "deux", "fait", ["36=au village"], "Trois", QUAND, False)
        o = lire("docs/OBJECTIF_V1.md")
        attendu = OBJECTIF.replace("2. ⬜ **Deux** : b\n    - **Priorité basse** : y [Jeu]\n", "").replace("3. ⬜", "2. ⬜").replace("- ✅ **Vieille**", "- ✅ **Deux** (15/12) : fait [à tester]\n- ✅ **Vieille**")
        if o != attendu.replace("\n", "\r\n"):
            rate.append("étapes mal rangées :\n" + o)
        if "| 🔍 corrigé, à vérifier par Issouf (au village) |" not in lire("TABLEAU_EQUIPE.md"):
            rate.append("ticket #36 pas en 🔍")
        if not lire("docs/REPRISE.md").startswith("# REPRISE\n\n- **15/12 16 h 05** : ✅ **Deux** : fait (en 🔍 : #36)\n  **Ensuite** : Trois\n\n- **hier**"):
            rate.append("reprise mal notée :\n" + lire("docs/REPRISE.md"))
        # Les erreurs : mauvais titre, ticket inconnu, ticket fermé → arrêt, et AUCUN fichier touché.
        for nom, args in {"mauvais titre": (2, "un", []), "ticket inconnu": (2, "deux", ["99"]), "ticket fermé": (2, "deux", ["3"])}.items():
            preparer(d)
            try:
                ranger(d, args[0], args[1], "fait", args[2], "", QUAND, False)
                rate.append(f"{nom} : accepté")
            except SystemExit:
                if lire("docs/OBJECTIF_V1.md").replace("\r\n", "\n") != OBJECTIF or lire("TABLEAU_EQUIPE.md") != TABLEAU:
                    rate.append(f"{nom} : un fichier a changé")
    print("\n".join("❌ " + r for r in rate) or "OK")
    sys.exit(1 if rate else 0)


if __name__ == "__main__":
    main()
