# Park-and-ride am grossen Gleis: nimmt das gemalte Gleis samt Zaun aus parkride_1.png, dort faehrt der echte Zug (Bahn.gd).
# Nach einem neuen Bild die Punkte neu ablesen und laufen lassen, danach TileWorld.GLEIS_SCHUB pruefen.
from pathlib import Path
from PIL import Image, ImageDraw, ImageChops
O = Path(__file__).resolve().parent.parent / "assets/gebaeude"
KANTE = [(142, 247.5), (142, 256), (0, 256), (0, 0), (478, 0), (478, 50.5)]     # links von der Bahnsteigkante
DACH = [(188, 153), (317.5, 82), (346, 101.5), (377, 110.5), (377, 118), (247, 191), (214, 179)]
PFOSTEN = [(213, 177), (232, 180), (232, 210), (219.5, 212), (219.5, 184)]
HAUS = [(419, 125), (471, 41), (480, 30), (480, 70)]
F = 4
b = Image.open(O / "parkride_1.png").convert("RGBA")
m = Image.new("L", (b.width * F, b.height * F), 255)
z = ImageDraw.Draw(m)
z.polygon([(x * F, y * F) for x, y in KANTE], fill=0)
z.polygon([(x * F, y * F) for x, y in [(0, 230), (142, 230), (142, 292), (0, 292)]], fill=0)
for f in [DACH, PFOSTEN, HAUS]:
    z.polygon([(x * F, y * F) for x, y in f], fill=255)
b.putalpha(ImageChops.multiply(b.getchannel("A"), m.resize(b.size, Image.LANCZOS)))
b.save(O / "parkride_gleis_1.png")
