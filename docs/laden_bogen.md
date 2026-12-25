# Greißler und größerer Werkzeug-Laden: Bild-Prompt und Metadaten

## Metadaten
| id | Name | Jahr | Grund | Besitzer | Wirkung / Umwelt-Satz |
|---|---|---|---|---|---|
| laden | Werkzeug-Laden | 1980 | 2x2 | Stadt | Werkzeug und Laborsachen. Gutes Werkzeug hält lange und man repariert statt wegzuwerfen. |
| greissler | Greißler | 1980 | 2x2 | Stadt | Lebensmittel ums Eck: zu Fuß einkaufen statt mit dem Auto, offen abgewogen statt verpackt. |

## So geht es
1. Bei Gemini `assets/gebaeude_roh/biomasse_1.webp` als Stil-Vorlage hochladen, dazu `assets/gebaeude/laden_1.png`, und den Prompt ganz kopieren.
2. Prüfen: zwei Häuser nebeneinander, weißer Abstand, keine Schrift.
3. Speichern als `assets/bogen_roh/bogen_27.png` (auch jpg oder webp) oder an Claude schicken.

```
One image, 2:1 landscape, with exactly TWO separate isometric game buildings side by side.
Use the uploaded pictures only as a reference for drawing style, camera angle and plot shape.
Style: hand-drawn ink outlines with soft watercolor and gouache shading, detailed but readable, classic city building game.
Camera for both: true isometric 2:1 view from the south, 30 degrees from above, light from the upper left.
Each building is big and fills most of its square plot, shown as a diamond with cobblestone pavement. Both diamonds have exactly the same size.
Wide empty pure white space between the two buildings and around them. Plain pure white background, no grid lines, no frames, no text, no numbers, no labels, no logo, no people.
The buildings:
1. left: a larger old hardware and tool shop from around 1980, two-storey red brick house, very wide ground floor shop window full of tools, striped awning, a big outdoor display on the pavement: a pegboard stand with hammers, saws, pliers and wrenches, a table with drills and boxes of screws, ladders, shovels and rakes in a rack, a wheelbarrow, a hanging sign shaped like a wrench
2. right: a small Austrian corner grocery from around 1980, cosy two-storey plastered house with a green awning, wooden crates with apples, potatoes, carrots and cabbage in front, baskets of bread and eggs, metal milk churns, glass jars in the window, a bicycle leaning at the wall, a flower box
```

## Raum und Person des Greißlers
Bis dahin zeigt der Raum den Verkaufsladen und Verkäufer Fritz.

`assets/zimmer_greissler.png` (16:9):
```
Interior of a small Austrian corner grocery around 1980, warm and cosy, wooden counter with an old scale and a brass cash register, open wooden crates with apples, potatoes and carrots, bread shelf, glass jars with noodles and sweets, metal milk churn, egg baskets, hanging onions, a pot of soup on a small stove. Hand-drawn ink outlines with soft watercolor and gouache shading. Free floor space in the lower third on the left and right for two standing people. No people, no text, no logo.
```

`assets/npc_greissler.png` (Hochformat):
```
Full body character, friendly older woman grocer around 60, grey hair in a bun, round glasses, green apron over a flowered blouse, holding a basket with apples, standing, facing the viewer. Hand-drawn ink outlines with soft watercolor shading. Plain pure white background, no shadow, no ground, no text.
```
