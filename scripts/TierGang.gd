extends RefCounted
# Tiere setzen beim Gehen richtig die Beine (Wunsch des Nutzers 29.12.2026). Bilder und Masse: tools/tier_gang.py
const Daten = preload("res://scripts/GangDaten.gd")
const SPALTEN := 4
const ZAHL := 12
const HOECHSTENS := 3.2    # Schritte je Sekunde

static var _bilder: Dictionary = {}

static func kann(name: String) -> bool:
	return Daten.MASSE.has(name)

# Um so viel geht der Schritt weiter, wenn ein so breit gezeichnetes Tier diesen Weg macht
static func schritte(name: String, weg: float, breit: float) -> float:
	return weg / maxf(0.1, float(Daten.MASSE[name][3]) * breit)

# r = Platz des stehenden Bildes, schritt = Zahl der Schritte bisher
static func zeichne(c: CanvasItem, name: String, r: Rect2, schritt: float) -> void:
	if not _bilder.has(name):
		_bilder[name] = load("res://assets/tiere/gang/%s.png" % name)
	var m: Array = Daten.MASSE[name]
	var i: int = int(fposmod(schritt, 1.0) * ZAHL) % ZAHL
	var rand: float = r.size.x * float(m[2])
	c.draw_texture_rect_region(_bilder[name], Rect2(r.position - Vector2(rand, 0), r.size + Vector2(rand * 2.0, 0)), Rect2(i % SPALTEN * int(m[0]), i / SPALTEN * (int(m[1]) + 4), m[0], m[1]))
