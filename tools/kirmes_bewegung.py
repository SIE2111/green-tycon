# -*- coding: utf-8 -*-
# Vergnuegungspark in Bewegung: nimmt die gemalten Gondeln des Riesenrads und den Zug der Achterbahn
# aus dem Bild (assets/kirmes/<id>.png). Kirmes.gd zeichnet sie neu und bewegt sie.
# Neu ausfuehren, wenn das Bild ersetzt wird (Punkte unten dann neu bestimmen).
import numpy as np, cv2
from PIL import Image

BILD = "vergnuegungspark"
GONDELN = [(218.5,25),(258.5,22.5),(290,35),(312.5,65),(321,112.5),(315,165),(300,215),(266,267.5),(224,290),(184,292.5),(147.5,275),(125,245),(115,192.5),(121,140),(142.5,90),(177.5,50)]
ZUG = (590, 176, 694, 212)
ZUG_SCHIENE = 210   # Oberkante der Schiene unter dem Zug   # Kasten um den gemalten Zug
_ansicht = [(565,330),(575,260),(600,215),(640,198),(690,203),(740,235),(790,290),(840,360),(890,410),(950,440),(1000,430),(1050,410),(1110,400),(1170,410),(1210,440),(1220,480),(1205,515),(1160,540),(1100,545),(1040,535),(980,515),(900,490),(820,465),(740,450),(660,435),(610,420),(575,385)]
STRECKE = [(x / 2 + 80, y / 2) for x, y in _ansicht]

# Aussenkante der Felge, von Hand im Bild abgelesen
FELGE = [(245,4),(105,170),(336,125),(230,287),(155,45),(315,230),(115,235),(305,30)]
(cx, cy), (bw, bh), winkel = cv2.fitEllipse(np.array(FELGE, np.float32))
bild = np.array(Image.open("assets/gebaeude/%s_1.png" % BILD).convert("RGBA"))
maske = np.zeros(bild.shape[:2], np.uint8)
for x, y in GONDELN:
    cv2.rectangle(maske, (int(x - 21), int(y - 21)), (int(x + 21), int(y + 23)), 255, -1)
cv2.rectangle(maske, ZUG[:2], ZUG[2:], 255, -1)
rgb = cv2.inpaint(np.ascontiguousarray(bild[:, :, :3]), maske, 5, cv2.INPAINT_TELEA)
alpha = cv2.inpaint(np.ascontiguousarray(bild[:, :, 3]), maske, 5, cv2.INPAINT_TELEA)
alpha = np.where(maske > 0, np.where(alpha < 200, 0, 255), alpha).astype(np.uint8)   # keine grauen Schlieren vor dem Himmel
alpha[ZUG[1]:ZUG_SCHIENE, ZUG[0]:ZUG[2] + 1] = 0   # ueber der Schiene ist Himmel
aus = np.dstack([rgb, alpha])
# Felge rundherum neu zeichnen (doppelter Ring), damit keine Reste der alten Gondeln bleiben
ring = np.zeros_like(aus)
cv2.ellipse(ring, ((cx, cy), (bw - 11, bh - 11), winkel), (70, 58, 50, 255), 13, cv2.LINE_AA)
cv2.ellipse(ring, ((cx, cy), (bw - 5, bh - 5), winkel), (240, 236, 228, 255), 3, cv2.LINE_AA)
cv2.ellipse(ring, ((cx, cy), (bw - 17, bh - 17), winkel), (240, 236, 228, 255), 3, cv2.LINE_AA)
a = ring[:, :, 3:4].astype(float) / 255.0
aus = (ring * a + aus * (1 - a)).astype(np.uint8)
bw, bh = bw - 11, bh - 11   # Gondeln haengen an der Mitte der Felge
Image.fromarray(aus).save("assets/kirmes/%s.png" % BILD)

with open("scripts/KirmesDaten.gd", "w", encoding="utf-8", newline="\n") as f:
    f.write("# Erzeugt von tools/kirmes_bewegung.py, nicht von Hand aendern\n")
    f.write("const RAD := {\"%s\": [Vector2(%.1f, %.1f), Vector2(%.1f, %.1f), %.2f, %d]}\n" % (BILD, cx, cy, bw / 2, bh / 2, winkel, len(GONDELN)))
    f.write("const BAHN := {\"%s\": [%s]}\n" % (BILD, ", ".join("Vector2(%.1f, %.1f)" % p for p in STRECKE)))
print("fertig", cx, cy, bw, bh, winkel)
