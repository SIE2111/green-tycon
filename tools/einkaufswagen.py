"""Zeichnet den Einkaufswagen, den die Leute vor dem Supermarkt schieben -> assets/verkehr/einkaufswagen.png (Blick nach rechts)."""
import os
from PIL import Image, ImageDraw
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
b = Image.new("RGBA", (440, 440))
d = ImageDraw.Draw(b)
T, H, R = (44, 40, 38, 255), (176, 182, 188, 255), (190, 60, 48, 255)
korb = [(96, 120), (398, 164), (352, 272), (128, 262)]
for i, f in enumerate([(206, 90, 60, 255), (228, 186, 84, 255), (112, 158, 82, 255), (236, 226, 204, 255)]):   # Einkauf
    d.ellipse([130 + i * 56, 96 + i * 12, 200 + i * 56, 170 + i * 12], fill=f, outline=T, width=7)
d.polygon(korb, fill=(205, 210, 214, 205))
for i in range(1, 7):
    t = i / 7
    d.line([(96 + 302 * t, 120 + 44 * t), (128 + 224 * t, 262 + 10 * t)], fill=H, width=8)
for t in (0.33, 0.66):
    d.line([(96 + 32 * t, 120 + 142 * t), (398 - 46 * t, 164 + 108 * t)], fill=H, width=8)
d.line(korb + [korb[0]], fill=T, width=12, joint="curve")
d.line([(128, 262), (112, 350), (356, 356), (352, 272)], fill=T, width=12, joint="curve")
d.line([(96, 120), (52, 96)], fill=T, width=12)
d.line([(34, 92), (74, 100)], fill=R, width=24)
for x in (132, 336):
    d.ellipse([x - 28, 350, x + 28, 406], fill=(70, 68, 66, 255), outline=T, width=8)
    d.ellipse([x - 8, 370, x + 8, 386], fill=H)
b.resize((110, 110), Image.LANCZOS).save("assets/verkehr/einkaufswagen.png")
