# Bilder für die Bahnsignale (29.12.2026) (fertig, im Spiel)

Ein Bild für Gemini mit vier Signalen. Bis es da ist, zeichnet das Spiel die Signale selbst (scripts/Bahnsignal.gd).

- **Altes Signal (bis 1989):** Formsignal mit Flügel. Waagrecht heißt Halt, schräg nach oben heißt Fahrt.
- **Neues Signal (ab 1990):** Lichtsignal. Rot heißt Halt, Grün heißt Fahrt.

Bitte das Bild hier schicken oder als `bogen_S8` nach `assets/bogen_roh/` legen. Bei Gemini `assets/verkehr/schranke_pfosten.png` mit hochladen, damit der Stil passt.

```
One image, 16:9 landscape, 1600 x 900, plain pure magenta background (#FF00FF), completely flat, no shadows on the ground.
Use the uploaded picture as the reference for the drawing style.
Show FOUR railway signals standing side by side in one row, evenly spaced with wide magenta gaps between them. All four have exactly the same height, their feet stand on the same line, each signal is completely inside the image.
1. OLD semaphore signal showing STOP: slim dark grey steel lattice mast on a small concrete foot, at the top one long white signal arm with a red border and a round disc at its end, the arm points exactly HORIZONTALLY to the right. A small black lantern on the mast shows a red light.
2. The SAME old semaphore signal showing GO: identical mast, but the arm points diagonally UP to the right at 45 degrees. The lantern shows a green light.
3. MODERN light signal showing STOP: slim grey steel post on a small concrete foot, at the top a black rectangular signal board with a thin white border and two round lamps one above the other. The upper lamp glows bright RED, the lower lamp is dark. A small white-red-white plate on the post.
4. The SAME modern light signal showing GO: identical, but the upper lamp is dark and the lower lamp glows bright GREEN.
View: slightly from above, like objects in an isometric city game, the signals face the viewer.
Style: hand-drawn cartoon, thin dark ink outlines, soft watercolour shading, friendly, clear shapes that are still readable when the picture is very small.
No tracks, no train, no ground, no people, no text, no letters, no numbers, no logo.
```

Danach schneide ich daraus `assets/verkehr/signal_alt_halt.png`, `signal_alt_fahrt.png`, `signal_neu_halt.png` und `signal_neu_fahrt.png`. Das Spiel nimmt sie dann von selbst.
