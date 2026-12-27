# Deich am Fluss: gemalte Böschung (Bogen Deich1)

Der Code baut den Deich aus Stücken zusammen, darum braucht er kein ganzes Deich-Bild, sondern zwei lange Streifen:
die Böschung von vorne gesehen. Bild nach `assets/bogen_roh/bogen_Deich1.png` legen oder an Claude schicken.
Bis dahin zeichnet der Code Gras (scripts/spiele/Deich.gd).

| Streifen | id | im Spiel |
|---|---|---|
| oben | `deich_wasser` | Seite zum Fluss, 3 Kacheln lang, wiederholt sich |
| unten | `deich_land` | Seite zur Wiese, 3 Kacheln lang, wiederholt sich |

```
Two long horizontal texture strips for a video game, one above the other, each strip exactly 4 times as wide as it is high, each running from the left edge to the right edge of the picture, separated by a wide band of flat pure magenta (#FF00FF), and the same magenta above and below. The strips are perfectly straight rectangles, seen flat from the front, no perspective, no curve.
Upper strip: the river side of a grassy flood dyke. Top fifth: a narrow trodden footpath of short pale grass and a little bare earth on the crown. Below it the slope: dense, short, natural meadow grass with small tufts, a few daisies and clover, gentle variation of light and dark green. Bottom fifth: a loose row of rounded grey river stones half sunk into the grass.
Lower strip: the land side of the same dyke. Top fifth: the same footpath on the crown. Below it the slope: short grass grazed by sheep, a few yellow and white meadow flowers. The bottom edge becomes slightly longer, softer grass.
Even light over the whole length, no object that stands out, so the strip can be repeated left to right without a visible seam.
Natural, slightly muted greens, no neon. No magenta or pink inside the strips.
Hand-drawn ink outlines, soft watercolour shading, light from the upper left, for children aged 12 and up.
No animals, no people, no fence, no sky, no text, no numbers, no labels, no frames, no logo.
```
