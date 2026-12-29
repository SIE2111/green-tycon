# Schatten unter Leuten, Fahrzeugen und Tieren werden mit demselben Bild gezeichnet wie die Figur selbst (schwarz gefaerbt),
# dann ist es fuer die Grafikkarte nur ein Auftrag statt zwei. Dafuer braucht jedes Bild eine ganz deckende Stelle.
# Nach neuen Bildern in assets/verkehr oder assets/tiere: python tools/schatten_punkte.py
import glob, os
from PIL import Image

os.chdir(os.path.join(os.path.dirname(__file__), '..'))
zeilen = []
for p in sorted(glob.glob('assets/verkehr/*.png') + glob.glob('assets/tiere/*.png')):
    a = Image.open(p).convert('RGBA').getchannel('A')
    b, h = a.size
    d = a.load()
    best = None
    for r in (8, 5, 3):
        for y in range(r, h - r, 3):
            for x in range(r, b - r, 3):
                if d[x, y] < 250:
                    continue
                weit = abs(x - b / 2) + abs(y - h / 2)
                if best and weit >= best[0]:
                    continue
                if all(d[x + i, y + j] >= 250 for i in range(-r, r + 1, 2) for j in range(-r, r + 1, 2)):
                    best = (weit, x, y)
        if best:
            break
    if best:
        zeilen.append('\t"%s": Vector2(%d, %d),' % (os.path.basename(p)[:-4], best[1], best[2]))
kopf = '''extends RefCounted
# Erzeugt von tools/schatten_punkte.py, die Liste nicht von Hand aendern: eine ganz deckende Stelle je Bild.
# Damit wird der Schatten mit demselben Bild gezeichnet wie die Figur, das halbiert die Auftraege an die Grafikkarte.

const PUNKTE := {
%s
}
static var _merk: Dictionary = {}   # Bild -> Stelle oder null

static func stelle(t: Texture2D):
	if not _merk.has(t):
		_merk[t] = PUNKTE.get(t.resource_path.get_file().get_basename())
	return _merk[t]

# Flache Ellipse unter einer Figur (radius = halbe Breite), aus drei Streifen
static func rund(c: CanvasItem, t: Texture2D, mitte: Vector2, radius: float, dunkel: float) -> void:
	var p = stelle(t)
	if p == null:
		c.draw_set_transform(mitte, 0.0, Vector2(1.0, 0.5))
		c.draw_circle(Vector2.ZERO, radius, Color(0, 0, 0, dunkel))
		return
	c.draw_set_transform(mitte)
	var q := Rect2(p, Vector2.ONE)
	var f := Color(0, 0, 0, dunkel)
	c.draw_texture_rect_region(t, Rect2(-radius * 0.6, -radius * 0.44, radius * 1.2, radius * 0.88), q, f)
	c.draw_texture_rect_region(t, Rect2(-radius * 0.93, -radius * 0.27, radius * 0.33, radius * 0.54), q, f)
	c.draw_texture_rect_region(t, Rect2(radius * 0.6, -radius * 0.27, radius * 0.33, radius * 0.54), q, f)

# Schraeges Viereck unter einem Fahrzeug, a und b sind seine Seiten
static func raute(c: CanvasItem, t: Texture2D, mitte: Vector2, a: Vector2, b: Vector2, dunkel: float) -> void:
	var p = stelle(t)
	if p == null:
		c.draw_set_transform(mitte)
		c.draw_colored_polygon(PackedVector2Array([-a / 2.0 - b / 2.0, a / 2.0 - b / 2.0, a / 2.0 + b / 2.0, b / 2.0 - a / 2.0]), Color(0, 0, 0, dunkel))
		return
	c.draw_set_transform_matrix(Transform2D(a, b, mitte))
	c.draw_texture_rect_region(t, Rect2(-0.5, -0.5, 1.0, 1.0), Rect2(p, Vector2.ONE), Color(0, 0, 0, dunkel))
'''
open('scripts/Schatten.gd', 'w', encoding='utf-8', newline='\n').write(kopf % '\n'.join(zeilen))
print(len(zeilen), 'Bilder')
