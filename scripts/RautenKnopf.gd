extends Button
# Klickflaeche eines Gebaeudes: nur die Form des Gebaeudes (Bodenraute + Saeule darueber),
# nicht das ganze Rechteck. Bei Ueberlappung gewinnt das Gebaeude weiter vorne.

var gr: int = 1             # Grundstuecksgroesse in Kacheln
var kachel_h: float = 64.0  # Kachelhoehe in Bildpunkten (Welt)
var welt_scale: float = 1.0
var vorne: Callable = Callable()   # (Knopf, globaler Punkt) -> true, wenn dieser Knopf vorne liegt

static func trifft(p: Vector2, sz: Vector2, g: int, kh: float, sc: float, nur_raute: bool = false) -> bool:
	if sz.x <= 1.0 or sz.y <= 1.0:
		return false
	var gh: float = minf(float(g) * kh * sc, sz.y)   # Hoehe der Bodenraute
	var cy: float = sz.y - gh / 2.0
	# Bodenraute
	var dx: float = absf(p.x - sz.x / 2.0) / (sz.x / 2.0)
	var dy: float = absf(p.y - cy) / (gh / 2.0)
	if dx + dy <= 1.0:
		return true
	if nur_raute:
		return false
	# Gebaeude-Saeule ueber der Raute
	return p.x >= sz.x * 0.2 and p.x <= sz.x * 0.8 and p.y >= 0.0 and p.y <= cy

func _has_point(p: Vector2) -> bool:
	if not trifft(p, size, gr, kachel_h, welt_scale):
		return false
	if vorne.is_valid():
		return bool(vorne.call(self, global_position + p))
	return true
