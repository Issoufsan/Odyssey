# planche_menu.py : réunit les 8 photos de captures/menu_heros/ en 2 planches (4 par planche), pour les relire d'un coup d'œil.
from pathlib import Path
from PIL import Image
D = Path(__file__).resolve().parents[2] / "captures" / "menu_heros"            # Le dossier des photos.
photos = sorted(p for p in D.glob("*.png") if p.name[0].isdigit())             # 1_heros.png, 2_defense.png...
for n, debut in enumerate(range(0, len(photos), 4)):                            # 4 photos par planche.
    planche = Image.new("RGB", (1920, 1080))
    for i, p in enumerate(photos[debut:debut + 4]):
        planche.paste(Image.open(p).convert("RGB").resize((960, 540)), ((i % 2) * 960, (i // 2) * 540))
    planche.save(D / f"planche_{'ab'[n]}.png")
