# Hinter dem rechten Teil des unteren Wehrs in der Schlucht lag Wiese statt Wasser (Meldung 1.1.2027): Das Wasser vom
# Becken wird bis an die Wehrkrone gezogen. Nach tools/schlucht_schneiden.py laufen lassen, danach schlucht_waende.py
# und wasser_masken.py. Laeuft je Bild nur einmal.
from PIL import Image, ImageDraw, ImageFilter, PngImagePlugin

PFAD = "assets/landschaft/schlucht.png"
im = Image.open(PFAD)
if im.info.get("wehr"):
    raise SystemExit("schon gefuellt")
bild = im.convert("RGBA")

# alles in Punkten der dreifach vergroesserten Ansicht ab (330, 600)
def p(x, y):
    return (330 + x / 3, 600 + y / 3)

flaeche = [p(*q) for q in [(440, 300), (520, 320), (600, 370), (660, 420), (720, 440), (790, 462), (850, 470), (850, 500), (640, 500), (540, 440), (440, 400)]]
maske = Image.new("L", bild.size, 0)
ImageDraw.Draw(maske).polygon(flaeche, fill=255)
maske = maske.filter(ImageFilter.GaussianBlur(1.6))

# Wasser aus dem Becken darueber holen (ein ruhiges Stueck mit Wellen), so weit versetzt, dass es ueber der Flaeche liegt
dx, dy = 25, 60
wasser = Image.new("RGBA", bild.size)
wasser.paste(bild, (dx, dy))
alpha = bild.getchannel("A")
wasser.putalpha(alpha)
neu = Image.composite(wasser, bild, maske)
neu.putalpha(alpha)
info = PngImagePlugin.PngInfo()
info.add_text("wehr", "1")
neu.save(PFAD, pnginfo=info)
sf = Image.new("RGBA", bild.size, (120, 160, 120, 255))
sf.alpha_composite(neu)
sf.alpha_composite(Image.open("assets/landschaft/wehr_klein.png").convert("RGBA").resize((192, 107)), (418, 714))
sf.crop((330, 600, 700, 830)).resize((1110, 690)).save("C:/Users/micha/AppData/Local/Temp/claude/s/084901218165/scratchpad/weh.png")
