extends Button
# Klickflaeche eines Gebaeudes: nur die Form des Gebaeudes (Bodenraute + Saeule darueber),
# nicht das ganze Rechteck. Bei Ueberlappung gewinnt das Gebaeude weiter vorne.

var gr: int = 1             # Grundstuecksgroesse in Kacheln
var tiefe: int = 0          # Kantenlaenge in y-Richtung (0 = quadratisch)
var kachel_h: float = 64.0  # Kachelhoehe in Bildpunkten (Welt)
var welt_scale: float = 1.0
var flach: bool = false   # leeres Grundstueck: nur die Bodenraute, keine Saeule darueber
var klein: bool = false    # kleines Haus: Trefferpruefung macht allein "vorne"
var vorne: Callable = Callable()   # (Knopf, globaler Punkt) -> true, wenn dieser Knopf vorne liegt

static func trifft(p: Vector2, sz: Vector2, g: int, kh: float, sc: float, nur_raute: bool = false, t: int = 0) -> bool:
	if sz.x <= 1.0 or sz.y <= 1.0:
		return false
	if t <= 0:
		t = g
	var gh: float = minf(float(g + t) / 2.0 * kh * sc, sz.y)   # Hoehe der Bodenflaeche
	var cy: float = sz.y - gh / 2.0
	# Bodenflaeche: Punkt in Kachel-Koordinaten umrechnen (Ursprung = unterste Ecke)
	var dx: float = (p.x - sz.x * float(g) / float(g + t)) / (sz.x / float(g + t))
	var dy: float = (p.y - sz.y) / (gh / float(g + t))
	var a: float = (dy + dx) / 2.0
	var b: float = (dy - dx) / 2.0
	if a <= 0.0 and b <= 0.0 and a >= -float(g) and b >= -float(t):
		return true
	if nur_raute:
		return false
	# Gebaeude-Saeule ueber der Raute
	return p.x >= sz.x * 0.2 and p.x <= sz.x * 0.8 and p.y >= 0.0 and p.y <= cy

func _has_point(p: Vector2) -> bool:
	if not klein and not trifft(p, size, gr, kachel_h, welt_scale, flach, tiefe):
		return false
	if vorne.is_valid():
		return bool(vorne.call(self, global_position + p))
	return true
