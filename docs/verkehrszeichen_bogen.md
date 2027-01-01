# Bilder für die Verkehrszeichen (1.1.2027)

Bis die Bilder da sind, zeichnet das Spiel die Tafeln selbst (`tools/schilder.py`). Die Umspannstation und die Strommasten haben schon Bilder, dafür brauchst du nichts.

Bitte jedes Bild hier schicken oder mit dem Namen `bogen_VZ1` und `bogen_VZ2` nach `assets/bogen_roh/` legen. Ich schneide sie dann aus.

## Bogen VZ1: Tafeln von vorne

Reihenfolge, von links nach rechts und von oben nach unten:

1. Gehweg, 2. Radweg, 3. Vorrang geben, 4. Kurve rechts
5. Kurve links, 6. Achtung Kinder, 7. Bahnübergang mit Schranken, 8. Bahnübergang ohne Schranken
9. Einbahnstraße, 10. Einfahrt verboten, 11. Schutzweg (Zebrastreifen), 12. Parken
13. Tempo 30, 14. Tempo 50, 15. Tempo 100, 16. Tempo 130

```
One image, square, 1600 x 1600, plain pure magenta background (#FF00FF), completely flat, no shadows on the background.
Show SIXTEEN European (Austrian) traffic sign plates in a strict grid of 4 columns and 4 rows. Every plate is seen exactly from the FRONT, completely flat, all about the same size, each centred in its cell with wide magenta gaps around it. ONLY the plates: no poles, no ground.
Row 1: (1) round blue sign with a thin white edge, white pictogram of an adult holding a child's hand (footpath). (2) round blue sign with a thin white edge, white bicycle (cycle path). (3) "give way": triangle pointing DOWN, white with a wide red border, empty inside. (4) warning triangle pointing UP, white with a red border, black arrow bending to the RIGHT (sharp bend).
Row 2: (5) the same warning triangle, black arrow bending to the LEFT. (6) warning triangle, two black running children. (7) warning triangle, black fence gate (level crossing with barriers). (8) warning triangle, black steam locomotive (level crossing without barriers).
Row 3: (9) one-way street: blue horizontal rectangle with a white arrow pointing to the RIGHT, no text. (10) no entry: round red sign with one white horizontal bar. (11) pedestrian crossing: blue square with a white triangle, inside it a black walking person on a zebra crossing. (12) parking: blue square with a white capital letter P.
Row 4: speed limit signs, round, white with a wide red border and bold black number: (13) 30, (14) 50, (15) 100, (16) 130.
Style: hand-drawn cartoon, thin dark ink outline around every plate, very light soft shading, friendly, bold simple shapes that are still readable when the picture is very small.
No other text, no logo, no extra objects.
```

## Bogen VZ2: Masten und Rückseiten

```
One image, 16:9 landscape, 1600 x 900, plain pure magenta background (#FF00FF), completely flat, no shadows on the background.
Show SIX objects side by side in one row, evenly spaced with wide magenta gaps between them, each completely inside the image:
1. A slim grey galvanised steel sign POST on a small round concrete foot, no plate on it.
2. The BACK of a round traffic sign plate: plain grey metal with two horizontal mounting rails.
3. The BACK of a triangular traffic sign plate pointing UP: plain grey metal with two horizontal mounting rails.
4. The BACK of a triangular traffic sign plate pointing DOWN: the same.
5. The BACK of a square traffic sign plate: the same.
6. A wide motorway gantry: two grey steel posts with a horizontal steel beam, on the beam one dark display panel without text.
All seen exactly from the front.
Style: hand-drawn cartoon, thin dark ink outlines, soft watercolour shading, friendly, clear shapes that are still readable when the picture is very small.
No text, no letters, no numbers, no logo, no ground, no road.
```
