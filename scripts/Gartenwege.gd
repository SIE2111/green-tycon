extends RefCounted
# Wege durch Gaerten und Parks (Wunsch des Nutzers 26.12.2026): Menschen gehen dort spazieren, Tiere kommen hinein.
# Punkte auf dem gemalten Weg im Bild, als Anteil am Grundstueck (0/0 = hintere Ecke, 1/1 = vordere Ecke).
# Der erste Punkt ist der Eingang, der letzte der Ausgang (auch derselbe). Ersetzt man ein Bild, hier neu ablesen.

const WEGE := {
	"schrebergarten": [Vector2(0.44, 1), Vector2(0.44, 0.43), Vector2(0.99, 0.42)],
	"froschteich": [Vector2(0.44, 1), Vector2(0.44, 0.86), Vector2(0.65, 0.8), Vector2(0.82, 0.65), Vector2(0.9, 0.45), Vector2(0.82, 0.65), Vector2(0.65, 0.8), Vector2(0.44, 0.86), Vector2(0.44, 1)],
	"friedhof": [Vector2(0.5, 1), Vector2(0.5, 0.5), Vector2(0.5, 0.35), Vector2(0.5, 0.5), Vector2(1, 0.5)],
	"unipark": [Vector2(0.625, 0), Vector2(0.625, 0.5), Vector2(0.75, 0.625), Vector2(0.95, 0.625), Vector2(0.625, 0.7), Vector2(0.3, 0.625), Vector2(0.12, 0.6), Vector2(0.5, 0.625), Vector2(0.625, 0.75), Vector2(0.625, 1)],
	"spielplatz": [Vector2(0.53, 1), Vector2(0.51, 0.63), Vector2(0.49, 0.4), Vector2(0.51, 0.63), Vector2(0.53, 1)],
	"stadtpark": [Vector2(0.58, 1), Vector2(0.35, 0.85), Vector2(0.25, 0.78), Vector2(0.35, 0.85), Vector2(0.53, 0.86), Vector2(0.64, 0.76), Vector2(0.76, 0.61), Vector2(0.97, 0.6)],
	"moor": [Vector2(0.37, 0.96), Vector2(0.37, 0.7), Vector2(0.59, 0.42), Vector2(0.56, 0.17), Vector2(0.59, 0.42), Vector2(0.37, 0.7), Vector2(0.37, 0.96)],
	"auwald": [Vector2(1, 0.5), Vector2(0.96, 0.58), Vector2(0.9, 0.66), Vector2(0.69, 0.65), Vector2(0.53, 0.6), Vector2(0.41, 0.56), Vector2(0.2, 0.65), Vector2(0.41, 0.56), Vector2(0.53, 0.6), Vector2(0.69, 0.65), Vector2(0.9, 0.66), Vector2(0.96, 0.58), Vector2(1, 0.5)],
	"bluehwiese": [Vector2(0.3, 0.3), Vector2(0.75, 0.4), Vector2(0.6, 0.8), Vector2(0.3, 0.7)],
	# Felder: nur fuer Tiere
	"getreidefeld": [Vector2(0.2, 0.25), Vector2(0.75, 0.3), Vector2(0.8, 0.8), Vector2(0.3, 0.75), Vector2(0.5, 0.5)],
	"kartoffelacker": [Vector2(0.2, 0.25), Vector2(0.75, 0.3), Vector2(0.8, 0.8), Vector2(0.3, 0.75), Vector2(0.5, 0.5)],
	"kleefeld": [Vector2(0.2, 0.25), Vector2(0.75, 0.3), Vector2(0.8, 0.8), Vector2(0.3, 0.75), Vector2(0.5, 0.5)],
	"sonnenblumen": [Vector2(0.2, 0.25), Vector2(0.75, 0.3), Vector2(0.8, 0.8), Vector2(0.3, 0.75), Vector2(0.5, 0.5)],
	"heckenacker": [Vector2(0.2, 0.25), Vector2(0.75, 0.3), Vector2(0.8, 0.8), Vector2(0.3, 0.75), Vector2(0.5, 0.5)],
}
const FELDER := ["getreidefeld", "kartoffelacker", "kleefeld", "sonnenblumen", "heckenacker"]
const NUR_TIERE := ["bluehwiese"] + FELDER

# Der Weg als Punkte auf der Karte
static func punkte(welt, oid: String) -> Array:
	if not welt.gaerten.has(oid) or not welt.haus_flaechen.has(oid):
		return []
	var h: Array = welt.haus_flaechen[oid]
	return WEGE[welt.gaerten[oid]].map(func(p): return Vector2(h[0]) + p * Vector2(h[1], h[2]))
