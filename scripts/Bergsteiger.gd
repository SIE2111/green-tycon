extends Node2D
# Bergsteigergruppe am grossen Berg (Wunsch des Nutzers 1.1.2027): fuenf Leute am Seil steigen ueber das Schneefeld zum
# Gipfelkreuz, rasten dort, winken und gehen wieder hinunter. Nur Schmuck. Den Weg gibt Berg.gd vor (Punkte der Karte).
# Bilder: Bogen M17 in docs/bergsteiger_kraftwerk_bogen.md (bergsteiger_<1..4>_h von hinten, _v von vorn), bis dahin gezeichnet.

const BILD := "res://assets/verkehr/bergsteiger_%d_%s.png"
const LEUTE := 5
const ABSTAND := 36.0                      # am Seil
const TEMPO := 13.0
const GROSS := Vector2(46, 37)             # Hoehe unten und oben (weiter weg)
# Helm, Jacke, Hose, Rucksack
const FARBEN := [[Color(0.95, 0.8, 0.2), Color(0.82, 0.18, 0.16), Color(0.22, 0.24, 0.32), Color(0.18, 0.42, 0.62)], [Color(0.85, 0.2, 0.18), Color(0.16, 0.45, 0.75), Color(0.42, 0.33, 0.24), Color(0.93, 0.6, 0.15)],
	[Color(0.95, 0.95, 0.92), Color(0.95, 0.52, 0.14), Color(0.25, 0.3, 0.42), Color(0.24, 0.48, 0.28)], [Color(0.2, 0.5, 0.8), Color(0.3, 0.62, 0.34), Color(0.3, 0.28, 0.28), Color(0.75, 0.22, 0.2)]]
const HAUT := [Color(0.95, 0.78, 0.64), Color(0.62, 0.42, 0.3), Color(0.9, 0.7, 0.55), Color(0.95, 0.8, 0.68)]
const RAND := Color(0.24, 0.17, 0.14)

var _weg := Curve2D.new()
var _s := 0.0                              # wie weit der Vorderste ist
var _zu := 1                               # 1 hinauf, -1 hinunter
var _rast := 0.0
var _t := 0.0
var _bilder: Dictionary = {}

func _init(punkte: Array) -> void:
	for i in punkte.size():
		var vor: Vector2 = (punkte[mini(i + 1, punkte.size() - 1)] - punkte[maxi(0, i - 1)]) / 6.0
		_weg.add_point(punkte[i], -vor, vor)
	_s = randf_range(0.2, 0.7) * _weg.get_baked_length()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for i in range(1, 5):
		for a in ["h", "v"]:
			if ResourceLoader.exists(BILD % [i, a]):
				_bilder["%d%s" % [i, a]] = load(BILD % [i, a])

func lauf(delta: float) -> void:
	_t += delta
	if _rast > 0.0:
		_rast -= delta
	else:
		_s += delta * TEMPO * _zu * (1.0 if _zu > 0 else 1.4)
		var ende: float = _weg.get_baked_length()
		if _s >= ende:
			_s = ende
			_zu = -1
			_rast = 16.0
		elif _s <= 0.0:   # alle unten im Almboden verschwunden, kurze Pause, dann geht es wieder los
			_s = 0.0
			_zu = 1
			_rast = randf_range(8.0, 20.0)
	queue_redraw()

func _draw() -> void:
	var lang: float = _weg.get_baked_length()
	var wer: Array = []
	for i in LEUTE:
		var s: float = _s - i * ABSTAND
		if s <= 0.0:
			break
		var p: Vector2 = _weg.sample_baked(s)
		wer.append({"p": p, "r": (_weg.sample_baked(minf(s + 8.0, lang)) - _weg.sample_baked(s - 8.0)) * _zu, "h": lerpf(GROSS.x, GROSS.y, s / lang), "a": clampf(s / 25.0, 0.0, 1.0), "i": i})
	for i in wer.size() - 1:   # das Seil haengt ein wenig durch
		var a: Vector2 = wer[i]["p"] - Vector2(0, wer[i]["h"] * 0.42)
		var b: Vector2 = wer[i + 1]["p"] - Vector2(0, wer[i + 1]["h"] * 0.42)
		var m: Vector2 = (a + b) / 2.0 + Vector2(0, 7)
		for stil in [[3.0, Color(RAND, 0.55 * wer[i + 1]["a"])], [1.6, Color(0.95, 0.72, 0.25, wer[i + 1]["a"])]]:
			draw_line(a, m, stil[1], stil[0])
			draw_line(m, b, stil[1], stil[0])
	for l in wer:   # wer weiter oben ist, steht weiter hinten
		_mensch(l)
	draw_set_transform(Vector2.ZERO)

func _mensch(l: Dictionary) -> void:
	var oben: bool = _rast > 0.0 and _zu < 0
	var hoch: bool = _zu > 0
	var seite: float = -1.0 if l["r"].x < 0.0 else 1.0
	var s: float = 0.0 if _rast > 0.0 else sin(_t * 4.2 + l["i"] * 1.9)
	var mass: float = l["h"] / 46.0
	draw_set_transform(l["p"] + Vector2(0, -absf(s) * 1.2), s * 0.03, Vector2(seite * mass, mass))
	var tex: Texture2D = _bilder.get("%d%s" % [l["i"] % 4 + 1, "h" if hoch else "v"])
	if tex != null:   # 200 Punkte = aufrecht, wie die Kletterer
		var g: Vector2 = tex.get_size() * 46.0 / 200.0
		if not hoch:   # die Vorderansicht ist nach links unten gemalt, die Rueckansicht nach rechts oben
			draw_set_transform(l["p"] + Vector2(0, -absf(s) * 1.2), s * 0.03, Vector2(-seite * mass, mass))
		draw_texture_rect(tex, Rect2(-g.x / 2.0, -g.y, g.x, g.y), false, Color(1, 1, 1, l["a"]))
		return
	var f: Array = FARBEN[l["i"] % 4].map(func(c): return Color(c, l["a"]))
	var haut := Color(HAUT[l["i"] % 4], l["a"])
	var rand := Color(RAND, l["a"])
	var hand: Vector2 = Vector2(9, -19)
	var winkt: bool = oben and l["i"] % 2 == 0
	var arm: Vector2 = Vector2(8 + sin(_t * 6.0 + l["i"]) * 3.0, -43) if winkt else hand + Vector2(s, 0)
	for d in [0.8, 0.0]:   # zuerst der dunkle Rand, dann die Farbe
		var r: bool = d > 0.0
		for b in [[-2.0, -s], [2.5, s]]:   # Beine mit Bergschuhen, das vordere hebt sich
			var knie := Vector2(b[0] + 2.0 + b[1] * 2.5, -8 - maxf(0.0, b[1]) * 2.5)
			var fuss := Vector2(b[0] + b[1] * 5.0, -1.5 - maxf(0.0, b[1]) * 3.0)
			draw_line(Vector2(b[0] * 0.7, -16), knie, rand if r else f[2], 5.0 + d * 2)
			draw_line(knie, fuss, rand if r else f[2], 4.2 + d * 2)
			draw_line(fuss + Vector2(-1.5, 0.5), fuss + Vector2(3.0, 0.5), rand if r else Color(0.45, 0.29, 0.16, l["a"]), 3.4 + d * 2)
		if not hoch:   # von vorn: der Rucksack schaut nur hinten heraus
			draw_rect(Rect2(-9, -33, 8, 15).grow(d), rand if r else f[3])
		draw_rect(Rect2(-5.5, -31, 11, 15).grow(d), rand if r else f[1])
		draw_line(Vector2(4.5, -28), arm, rand if r else f[1], 4.0 + d * 2)
		draw_circle(arm, 2.0 + d, rand if r else haut)
		if hoch:
			draw_rect(Rect2(-7.5, -33, 11, 15).grow(d), rand if r else f[3])
			draw_rect(Rect2(-7.0, -36, 10, 3.5).grow(d), rand if r else f[3].lightened(0.25))
		draw_circle(Vector2(0.8, -37.5), 5.2 + d, rand if r else haut)
	draw_rect(Rect2(-5.5, -19, 11, 2.2), Color(0.2, 0.2, 0.22, l["a"]))   # Gurt fuer das Seil
	if hoch:
		draw_rect(Rect2(-5.5, -26, 7, 5), f[3].darkened(0.18))
		draw_line(Vector2(-7, -18), Vector2(3, -18), Color(0.92, 0.85, 0.6, l["a"]), 2.4)   # zusammengerollte Matte
	else:
		draw_line(Vector2(-3.5, -31), Vector2(-3.5, -20), f[3].darkened(0.1), 1.8)
		draw_line(Vector2(3.5, -31), Vector2(3.5, -20), f[3].darkened(0.1), 1.8)
		draw_circle(Vector2(2.6, -37), 0.8, rand)
		draw_circle(Vector2(5.0, -37), 0.7, rand)
	var helm := PackedVector2Array()
	for j in 9:
		helm.append(Vector2(0.6, -38.5) + Vector2(cos(PI + PI * j / 8.0) * 6.0, sin(PI + PI * j / 8.0) * 6.2))
	draw_colored_polygon(helm, f[0])
	helm.append(helm[0])
	draw_polyline(helm, rand, 0.9)
	if not winkt:   # Wanderstock
		draw_line(arm + Vector2(0.5, -4), arm + Vector2(3.5 - s, 18), rand, 1.2)
