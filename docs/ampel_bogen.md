# Bilder für Ampeln und Straßenlampe (29.12.2026, fertig, im Spiel)

Ein Bild für Gemini mit sechs Dingen in einer Reihe. Bis es da ist, zeichnet das Spiel die Ampeln selbst (scripts/Ampel.gd). Die LED-Lampe gibt es schon.

- **Autoampel:** drei Lampen, Rot, Orange, Grün (drei Bilder)
- **Ampel für Fußgänger und Räder:** nur Rot und Grün (zwei Bilder)
- **Straßenlampe** der 1990er (ein Bild)

Bitte das Bild hier schicken oder als `bogen_S9` nach `assets/bogen_roh/` legen. Bei Gemini `assets/verkehr/signal_neu_halt.png` mit hochladen, damit der Stil passt.

```
One image, 16:9 landscape, 1600 x 900, plain pure magenta background (#FF00FF), completely flat, no shadows and no glow on the background.
Use the uploaded picture as the reference for the drawing style.
Show SIX objects standing side by side in one row, evenly spaced with wide magenta gaps between them. Their feet stand on the same line, each object is completely inside the image.
1. Road traffic light for cars showing RED: slim dark grey steel post on a small concrete foot, at the top a black upright box with THREE round lamps one above the other (red at the top, orange in the middle, green at the bottom), each with a small sun visor. Only the top lamp glows bright red, the other two are dark.
2. The SAME car traffic light showing ORANGE: identical, but only the middle lamp glows bright orange.
3. The SAME car traffic light showing GREEN: identical, but only the bottom lamp glows bright green.
4. Smaller traffic light for pedestrians and bicycles showing RED: a shorter slim post (about 70 percent of the height of the car traffic lights) with TWO narrow black boxes side by side, each box has only TWO round lamps, red at the top and green at the bottom, no orange. The left box has the symbol of a pedestrian in its lamps, the right box has the symbol of a bicycle. Both upper lamps glow bright red (standing person, bicycle), the lower lamps are dark.
5. The SAME small traffic light showing GREEN: identical, but both lower lamps glow bright green (walking person, bicycle) and the upper lamps are dark.
6. A street lamp from the 1990s, as tall as the car traffic lights: slim grey steel post on a small foot, at the top a short curved arm reaching to the RIGHT with an oval lamp head that looks down and shines warm yellow. Only the glass glows, NO light cone and no rays.
View: slightly from above, like objects in an isometric city game, the traffic lights face the viewer.
Style: hand-drawn cartoon, thin dark ink outlines, soft watercolour shading, friendly, clear shapes that are still readable when the picture is very small.
No street, no cars, no ground, no real people, no text, no letters, no numbers, no logo.
```

Im Spiel schalten sie wie in Österreich: Rot, Rot und Orange zusammen, Grün, Grün blinkt viermal, Orange, Rot. Die Bilder für „Rot und Orange“ und „aus“ setze ich selbst zusammen.

Danach schneide ich daraus `assets/verkehr/ampel_rot.png`, `ampel_orange.png`, `ampel_gruen.png`, `fussampel_rot.png`, `fussampel_gruen.png` und `assets/landschaft/natriumlampe.png` neu. Das Spiel nimmt sie dann von selbst.
