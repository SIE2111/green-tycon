# Blumen für die Bienenweide: ein Bild, 12 Dinge

## So geht es
1. Bei Gemini das Bild `assets/landschaft/baum_laub.png` als Stil-Vorlage hochladen und den Prompt ganz kopieren.
2. Prüfen: 12 Dinge, 4 nebeneinander, 3 Reihen, Hintergrund überall kräftig pink, keine Schrift.
3. Bild an Claude schicken oder als `assets/bogen_roh/bogen_S3.png` speichern, dann `python tools/weide_schneiden.py`.

## Prompt (Bogen S3)

```
One image, 4:3 landscape, with exactly TWELVE separate plants for a children's city building game, arranged in a grid of 4 columns and 3 rows.
Use the uploaded picture only as a reference for drawing style and camera angle.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, bright, friendly, clear shapes that are still easy to recognise when small.
Camera: isometric view from the south, 30 degrees from above, light from the upper left.
Every plant stands alone in the middle of its cell. Wide empty space between all plants, nothing touches or overlaps. No ground plate, no soil, no pot, no cast shadow on the background.
Background: one flat, pure magenta colour (#FF00FF) everywhere, no gradient. No magenta or neon pink inside the plants.
No text, no numbers, no labels, no grid lines, no frames, no logo, no people, no insects.
The plants:
1. row 1: a clump of purple and yellow crocuses with thin green leaves
2. row 1: a small goat willow bush with soft yellow catkins on bare brown twigs
3. row 1: a dandelion plant with several yellow flowers and jagged leaves
4. row 1: a small apple tree full of white blossom
5. row 2: a low cushion of white clover with round white flower heads
6. row 2: a round lavender bush with blue-violet flower spikes
7. row 2: three tall sunflowers with big yellow heads and green leaves
8. row 2: a stonecrop plant (sedum) with flat dusky red flower heads and thick green leaves
9. row 3: ivy climbing up a short wooden post, with small round yellow-green flowers
10. row 3: a red geranium plant with round red flower heads and round leaves
11. row 3: a rose bush with large, very densely filled pale cream roses
12. row 3: a colourful wooden beehive box on short legs
```

## Metadaten

| Nr | id | Name | Blüte | Für Bienen |
|---|---|---|---|---|
| 1 | krokus | Krokus | März | ja |
| 2 | salweide | Salweide | März bis April | ja |
| 3 | loewenzahn | Löwenzahn | April bis Mai | ja |
| 4 | apfelbaum | Apfelbaum | April bis Mai | ja |
| 5 | klee | Klee | Mai bis September | ja |
| 6 | lavendel | Lavendel | Juni bis August | ja |
| 7 | sonnenblume | Sonnenblume | Juli bis September | ja |
| 8 | fetthenne | Fetthenne | August bis Oktober | ja |
| 9 | efeu | Efeu | September bis Oktober | ja |
| 10 | geranie | Geranie | – | nein, kaum Nektar |
| 11 | rose | Gefüllte Rose | – | nein, kein Weg zum Nektar |
| 12 | bienenstock | Bienenstock | – | – |
