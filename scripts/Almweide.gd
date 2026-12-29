extends Node2D
# Kleine Weide auf der Alm: Holzzaun, Traenke und Kuehe, die grasen und herumgehen (Wunsch des Nutzers 29.12.2026)
const Zaun = preload("res://scripts/Weidezaun.gd")
const Regung = preload("res://scripts/Regung.gd")
const B := 5                 # so viele Zaunstuecke je Seite
const T := 4
const MASS := 0.42
var welt = null

func _ready() -> void:
	scale = Vector2(MASS, MASS)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	Regung.dazu(self, welt)

func _punkt(x: float, y: float) -> Vector2:
	return Vector2((x - B / 2.0) - (y - T / 2.0), ((x - B / 2.0) + (y - T / 2.0)) / 2.0) * 64.0

func _draw() -> void:
	var dinge: Array = []
	for i in B:
		for y in [0, T]:
			dinge.append([_punkt(i + 0.5, y).y, _stueck.bind(_punkt(i, y), _punkt(i + 1, y))])
	for i in T:
		for x in [0, B]:
			dinge.append([_punkt(x, i + 0.5).y, _stueck.bind(_punkt(x, i), _punkt(x, i + 1))])
	var tr: Vector2 = _punkt(0.7, 0.8)
	dinge.append([tr.y, Zaun.stell.bind(self, "traenke", tr, 60.0)])
	var i := 0
	for k in [Vector2(1.3, 2.7), Vector2(2.6, 1.0), Vector2(3.9, 2.9), Vector2(2.4, 2.4), Vector2(4.1, 1.1)]:
		var s: Array = Regung.streift(41 + i * 7, Vector2(34, 14))
		var art: String = ["kuh_braun", "kuh_schwarz", "kuh_braun", "kalb", "kuh_schwarz"][i]
		if art == "kuh_schwarz" and not s[2]:
			art = "kuh_schwarz_grast"
		var p: Vector2 = _punkt(k.x, k.y) + s[0]
		dinge.append([p.y, Zaun.stell.bind(self, art, p + Vector2(0, 14), 60.0 if art == "kalb" else 88.0, s[1], s[3] if s[2] else -1.0)])
		i += 1
	dinge.sort_custom(func(a, b): return a[0] < b[0])
	for d in dinge:
		d[1].call()

func _stueck(a: Vector2, b: Vector2) -> void:
	var l: Vector2 = a if a.x < b.x else b
	var r: Vector2 = b if a.x < b.x else a
	if r.y > l.y:
		var m := l
		l = r
		r = m
	Zaun.stueck(self, "zaun_schraeg", Vector2(0.13, 1.0), Vector2(0.87, 0.625), l, r)
