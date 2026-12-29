extends Node2D
# Boote auf dem Fluss (Wunsch des Nutzers 23.12.2026). Nur Schmuck; Geld und CO2 des Ausflugsschiffs rechnet Anlegestelle.gd.
# Grosse Boote haben je Richtung eine eigene Spur, kleine bleiben am Westufer in ihrem Stueck Fluss.
# An Wasserkraftwerken und an der alten Steinbruecke drehen alle um, unter modernen Bruecken fahren sie durch. Bilder: assets/verkehr/boot_<name>_v.png und _h.png (docs/boote_bogen.md),
# ohne Bild zeichnet der Code einfache Boote.

const WEST := 12              # erste Kachel des Flusses (4 breit); rechts daneben liegt die Anlegestelle
const SPUR_AB := 12.9        # flussab (nach vorn links)
const SPUR_AUF := 13.5        # flussauf, daneben ist der Steg
const SPUR_KLEIN := 12.48
const HALT := 8.0             # Sekunden am Steg
# id -> [gross, Laenge in Kacheln, Kacheln je Sekunde, Rumpf, Aufbau]
const ARTEN := {
	"boot_kohle": [true, 1.9, 0.30, Color(0.42, 0.20, 0.16), Color(0.50, 0.42, 0.34)],
	"boot_ausflug": [true, 1.6, 0.42, Color(0.95, 0.95, 0.92), Color(0.86, 0.90, 0.95)],
	"boot_solar": [true, 1.6, 0.42, Color(0.96, 0.97, 0.94), Color(0.80, 0.92, 0.88)],
	"boot_faehre": [true, 1.3, 0.50, Color(0.20, 0.62, 0.66), Color(0.95, 0.97, 0.97)],
	"boot_fracht": [true, 1.95, 0.34, Color(0.16, 0.50, 0.42), Color(0.96, 0.97, 0.95)],   # faehrt mit Tausch-Akkus, ohne Rauch
	"boot_ruder": [false, 0.75, 0.22, Color(0.55, 0.35, 0.18), Color(0.75, 0.25, 0.20)],
	"boot_kanu": [false, 0.75, 0.34, Color(0.30, 0.62, 0.28), Color(0.95, 0.55, 0.15)],
	"boot_tret": [false, 0.65, 0.18, Color(0.95, 0.80, 0.20), Color(0.30, 0.50, 0.80)],
	"boot_muell": [false, 0.95, 0.20, Color(0.35, 0.65, 0.38), Color(0.95, 0.96, 0.94)],
}
const KLEIN_ORTE := {"boot_ruder": [7, 9], "boot_kanu": [28, 33], "boot_tret": [22, 27], "boot_muell": [34, 41]}   # Stueck Fluss (y) der kleinen Boote

var welt = null               # TileWorld
var soll: Array = []          # ids, die fahren
var sperren: Array = []       # [Kachel, Groesse] der Bauwerke im Fluss
var steg := Vector2i(-99, -99)
var _boote: Dictionary = {}   # id -> Boot

func _init() -> void:
	y_sort_enabled = true

func setze(ids: Array, bauwerke: Array, am_steg: Vector2i) -> void:
	soll = ids
	sperren = bauwerke
	steg = am_steg
	for id in _boote.keys():
		if not id in soll:
			_boote[id].queue_free()
			_boote.erase(id)
	var stuecke: Array = _stuecke()
	for id in soll:
		var s: Array = _stueck_fuer(id, stuecke)
		if s.is_empty():
			if _boote.has(id):
				_boote[id].queue_free()
				_boote.erase(id)
			continue
		if not _boote.has(id):
			var b := Boot.new()
			b.richte_ein(id, self)
			b.y = float(s[0]) + 1.0 + randf() * maxf(0.0, float(s[1]) - float(s[0]) - 1.0)
			if id in ["boot_ausflug", "boot_solar"]:   # beginnt am Steg
				b.richtung = -1
				b.y = steg.y + 1.6
			b.x = b.spur()
			add_child(b)
			_boote[id] = b
		var boot: Boot = _boote[id]
		boot.von = float(s[0])
		boot.bis = float(s[1]) + 1.0
		boot.y = clampf(boot.y, boot.von, boot.bis)

func _frei(y: int) -> bool:
	for x in [WEST, WEST + 1]:
		var k := Vector2i(x, y)
		if welt.boden.get(k, "gras") != "wasser":
			return false
		if welt.strassen.has(k) and not welt._ist_moderne_bruecke(k):   # der Bogen der Steinbruecke ist zu niedrig
			return false
		for s in sperren:
			if Rect2i(s[0], Vector2i(s[1], s[1])).has_point(k):
				return false
	return true

# Zusammenhaengende freie Stuecke Fluss: [erste Reihe, letzte Reihe]
func _stuecke() -> Array:
	var l: Array = []
	var an := -999
	for y in range(-welt.RAND, welt.N + welt.RAND + 1):
		var frei: bool = y < welt.N + welt.RAND and _frei(y)
		if frei and an == -999:
			an = y
		elif not frei and an != -999:
			l.append([an, y - 1])
			an = -999
	return l

func _stueck_fuer(id: String, stuecke: Array) -> Array:
	if KLEIN_ORTE.has(id):
		for s in stuecke:
			var a: int = maxi(s[0], KLEIN_ORTE[id][0])
			var b: int = mini(s[1], KLEIN_ORTE[id][1])
			if b - a >= 1:
				return [a, b]
		return []
	if not id in ["boot_kohle", "boot_fracht"]:   # alles mit Fahrgaesten faehrt dort, wo der Steg ist
		for s in stuecke:
			if s[0] <= steg.y and s[1] >= steg.y:
				return s
		return []
	var bestes: Array = []
	for s in stuecke:
		if s[1] - s[0] >= 4 and (bestes.is_empty() or s[1] - s[0] > bestes[1] - bestes[0]):
			bestes = s
	return bestes

# Faehrt dicht davor ein anderes grosses Boot in dieselbe Richtung?
func _zu_nah(b: Boot) -> bool:
	for a in _boote.values():
		if a != b and a.gross and a.richtung == b.richtung:
			var vor: float = (a.y - b.y) * b.richtung
			if vor > 0.0 and vor < (a.lang + b.lang) / 2.0 + 0.4:
				return true
	return false

# Unter oder dicht hinter einer modernen Bruecke: Sortierhoehe knapp unter ihrer Fahrbahn, sonst INF
func deck_ueber(y: float, lang: float) -> float:
	for r in welt._neue_reihen:
		if absi(int(r[1].x)) == 1 and int(r[2]) >= 3 and int(r[0].x) <= WEST and int(r[0].x) + int(r[2]) > WEST:
			var reihe: float = r[0].y
			if y > reihe - 2.2 - lang / 2.0 and y < reihe + 1.35 + lang / 2.0:
				return welt.deck_sortier(r) - 1.0
	return INF

# Unter dem Gleis und ganz flachen Bruecken wird das Boot kurz unsichtbar
func unter_bruecke(p: Vector2) -> float:
	var nah := 9.0
	for dy in [-1, 0, 1]:
		var k := Vector2i(floori(p.x), floori(p.y) + dy)
		if (welt.strassen.has(k) and welt.neue_bruecke_hub(Vector2(k) + Vector2(0.5, 0.5)) <= 0.0) or welt.wege.has(k) or welt.schienen.has(k):
			nah = minf(nah, absf(k.y + 0.5 - p.y))
	return clampf((nah - 0.55) / 0.5, 0.0, 1.0)

class Boot extends Node2D:
	var id := ""
	var fluss = null
	var gross := true
	var lang := 1.0
	var tempo := 0.3
	var richtung := 1          # 1 = flussab (y waechst), -1 = flussauf
	var x := 0.0
	var y := 0.0
	var von := 0.0
	var bis := 1.0
	var pause := 0.0
	var gehalten := false
	var tiefer := 0.0          # so viel liegt das Bild unter dem Sortierpunkt (unter einer Bruecke)
	var uhr := 0.0
	var _v: Texture2D = null
	var _h: Texture2D = null
	var _rauch: Node2D = null   # nur der Kohlekahn: Rauch aus dem Schornstein

	func richte_ein(neu: String, f) -> void:
		id = neu
		fluss = f
		var a: Array = ARTEN[id]
		gross = a[0]
		lang = a[1]
		tempo = a[2]
		richtung = 1 if randf() < 0.5 else -1
		uhr = randf() * 10.0
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		var pfad := "res://assets/verkehr/%s_%s.png"
		if ResourceLoader.exists(pfad % [id, "v"]) and ResourceLoader.exists(pfad % [id, "h"]):
			_v = load(pfad % [id, "v"])
			_h = load(pfad % [id, "h"])
		if id == "boot_kohle":   # raucht wie die Diesellok (Wunsch des Nutzers 24.12.2026)
			_rauch = fluss.welt.rauchfahne(0.6)
			add_child(_rauch)

	func spur() -> float:
		return (SPUR_AB if richtung > 0 else SPUR_AUF) if gross else SPUR_KLEIN

	func _process(d: float) -> void:
		uhr += d
		var rand: float = minf(lang / 2.0 + 0.1, (bis - von) / 2.0)
		if pause > 0.0:
			pause -= d
		elif not (gross and fluss._zu_nah(self)):
			var vorher := y
			y += tempo * richtung * d
			if id in ["boot_ausflug", "boot_solar"] and richtung < 0:   # am Steg halten
				var halt: float = fluss.steg.y + 1.0
				if vorher > halt and y <= halt:
					y = halt
					pause = HALT
		if y >= bis - rand and richtung > 0:
			richtung = -1
		elif y <= von + rand and richtung < 0:
			richtung = 1
		y = clampf(y, von + rand, maxf(von + rand, bis - rand))
		x = move_toward(x, spur(), d * 0.25)
		position = fluss.welt.iso(Vector2(x, y))
		var deck: float = fluss.deck_ueber(y, lang)
		tiefer = maxf(0.0, position.y - deck) if deck != INF else 0.0
		position.y -= tiefer
		modulate.a = fluss.unter_bruecke(Vector2(x, y))
		if _rauch != null:
			_rauch.position = _schornstein() + Vector2(0, tiefer)
		queue_redraw()

	# Spitze vom Schornstein im Bild des Kohlekahns
	func _schornstein() -> Vector2:
		if _v == null:
			return _p(-lang * 0.35, 0, 34.0)
		var ab: bool = richtung > 0
		var bild: Texture2D = _v if ab else _h
		var breit: float = (lang + 0.34) * 64.0
		var f: float = breit / bild.get_width()
		var s: Vector2 = Vector2(32, 3) if ab else Vector2(28, 55)
		var p := Vector2(-breit / 2.0, breit * 0.25 - bild.get_height() * f) + s * f
		return Vector2(-p.x if ab else p.x, p.y)

	func _p(l: float, q: float, z: float) -> Vector2:
		var v := Vector2(-q * richtung, l * richtung)   # l nach vorn, q quer
		return Vector2((v.x - v.y) * 64.0, (v.x + v.y) * 32.0 - z)

	func _flaeche(punkte: Array, farbe: Color) -> void:
		var pp := PackedVector2Array(punkte)
		draw_colored_polygon(pp, farbe)
		pp.append(pp[0])
		draw_polyline(pp, Color(0.15, 0.1, 0.08, 0.8), 1.2, true)

	# Kasten auf dem Deck: nur Dach und die zwei Seiten, die man sieht
	func _kasten(l0: float, l1: float, b: float, z0: float, z1: float, farbe: Color, dach: Color) -> void:
		var e: Array = [_p(l0, -b, 0), _p(l1, -b, 0), _p(l1, b, 0), _p(l0, b, 0)]
		var mitte: Vector2 = (e[0] + e[2]) / 2.0
		for i in 4:
			var a: Vector2 = e[i]
			var c: Vector2 = e[(i + 1) % 4]
			if ((a + c) / 2.0).y > mitte.y:   # zeigt zum Betrachter
				_flaeche([a - Vector2(0, z0), c - Vector2(0, z0), c - Vector2(0, z1), a - Vector2(0, z1)], farbe.darkened(0.12 if (a + c).x / 2.0 > mitte.x else 0.0))
		_flaeche(e.map(func(p): return p - Vector2(0, z1)), dach)

	func _draw() -> void:
		var a: Array = ARTEN[id]
		var h: float = lang / 2.0
		var b: float = 0.17 if gross else 0.11
		draw_set_transform(Vector2(0, tiefer))
		if pause <= 0.0:   # Bugwelle und Kielwasser
			for s in [-1.0, 1.0]:
				for i in 3:
					var t: float = fmod(uhr * 0.5 + i / 3.0, 1.0)
					draw_line(_p(-h - t * 0.5, s * (b + t * 0.12), 0), _p(-h - t * 0.5 - 0.14, s * (b + t * 0.12 + 0.04), 0), Color(1, 1, 1, 0.55 * (1.0 - t)), 2.0)   # ohne weichen Rand: der braucht im Browser jedes Mal neue Formen
				draw_line(_p(h, 0, 0), _p(h - 0.3, s * (b + 0.06), 0), Color(1, 1, 1, 0.45), 2.0)
		if _v != null:
			var ab: bool = richtung > 0
			var bild: Texture2D = _v if ab else _h
			var breit: float = (lang + 2.0 * b) * 64.0
			var g: Vector2 = bild.get_size() * (breit / bild.get_width())
			draw_set_transform(Vector2(0, tiefer), 0.0, Vector2(-1.0 if ab else 1.0, 1.0))
			draw_texture_rect(bild, Rect2(-g.x / 2.0, breit * 0.25 - g.y, g.x, g.y), false)
			draw_set_transform(Vector2(0, tiefer), 0.0, Vector2.ONE)
		else:
			_male(a, h, b)
		if id == "boot_ausflug" and pause <= 0.0:   # Dieselrauch
			for i in 4:
				var t: float = fmod(uhr * 0.45 + i / 4.0, 1.0)
				draw_circle(_p(-h * 0.7 - t * 0.35, 0, 34.0 + t * 24.0), 3.0 + t * 8.0, Color(0.25, 0.24, 0.24, 0.5 * (1.0 - t)))

	func _male(a: Array, h: float, b: float) -> void:
		var z: float = 11.0 if gross else 6.0
		var umriss: Array = [[-h, -b * 0.8], [h * 0.55, -b], [h, 0.0], [h * 0.55, b], [-h, b * 0.8]]
		var mitte: Vector2 = _p(0, 0, 0)
		for i in umriss.size():   # Bordwand
			var u: Vector2 = _p(umriss[i][0], umriss[i][1], 0)
			var w: Vector2 = _p(umriss[(i + 1) % umriss.size()][0], umriss[(i + 1) % umriss.size()][1], 0)
			var aus: Vector2 = (w - u).orthogonal()
			if aus.dot((u + w) / 2.0 - mitte) < 0.0:
				aus = -aus
			if aus.y <= 0.0:   # Rueckseite sieht man nicht
				continue
			_flaeche([u, w, w - Vector2(0, z), u - Vector2(0, z)], (a[3] as Color).darkened(0.18 if (u + w).x / 2.0 > mitte.x else 0.05))
		_flaeche(umriss.map(func(e): return _p(e[0], e[1], z)), Color(0.72, 0.56, 0.36) if id != "boot_kanu" else (a[3] as Color).darkened(0.3))
		match id:
			"boot_kohle":
				for i in 5:
					draw_circle(_p(h * (0.6 - i * 0.24), 0, z + 3.0), 8.0, Color(0.1, 0.1, 0.12))
				_kasten(-h * 0.92, -h * 0.55, b * 0.7, z, z + 18.0, a[4], Color(0.35, 0.25, 0.2))
			"boot_fracht":   # Fuehrerhaus hinten, Container, die zwei gruenen sind die Akkus
				var kisten: Array = [[-0.92, -0.62, 19.0, a[4]], [-0.55, -0.31, 11.0, Color(0.30, 0.72, 0.36)], [-0.29, -0.05, 11.0, Color(0.30, 0.72, 0.36)],
					[0.0, 0.25, 11.0, Color(0.88, 0.55, 0.22)], [0.27, 0.52, 11.0, Color(0.25, 0.48, 0.72)]]
				if _p(1, 0, 0).y < 0.0:   # hinten zuerst
					kisten.reverse()
				for k in kisten:
					_kasten(h * k[0], h * k[1], b * 0.72, z, z + k[2], k[3], (k[3] as Color).lightened(0.18))
					if k[2] > 15.0:   # Fensterband am Fuehrerhaus, auf den zwei Seiten, die man sieht
						var q: float = b * 0.72 * (1.0 if _p(0, b, 0).y > 0.0 else -1.0)
						var e: float = h * (k[1] if _p(1, 0, 0).y > 0.0 else k[0])
						for w in [[_p(h * k[0] + 0.04, q, 0), _p(h * k[1] - 0.04, q, 0)], [_p(e, -b * 0.55, 0), _p(e, b * 0.55, 0)]]:
							draw_colored_polygon(PackedVector2Array([w[0] - Vector2(0, z + 9), w[1] - Vector2(0, z + 9), w[1] - Vector2(0, z + 16), w[0] - Vector2(0, z + 16)]), Color(0.35, 0.6, 0.78))
					if k[3] == Color(0.30, 0.72, 0.36):   # Blitz auf dem Dach
						var m: Vector2 = _p(h * (k[0] + k[1]) / 2.0, 0, z + k[2])
						draw_colored_polygon(PackedVector2Array([m + Vector2(2, -4), m + Vector2(-3.5, 0.6), m + Vector2(-0.4, 0.6), m + Vector2(-2, 4), m + Vector2(3.5, -0.9), m + Vector2(0.4, -0.9)]), Color(1.0, 0.92, 0.35))
			"boot_ausflug", "boot_solar":
				_kasten(-h * 0.6, h * 0.45, b * 0.75, z, z + 15.0, a[4], Color(0.93, 0.93, 0.9) if id == "boot_ausflug" else Color(0.12, 0.2, 0.42))
				for i in 5:   # Fenster auf der Seite zum Betrachter
					var s: float = b * 0.75 if _p(0, b, 0).y > 0.0 else -b * 0.75
					var l0: float = h * (-0.52 + i * 0.19)
					draw_colored_polygon(PackedVector2Array([_p(l0, s, z + 5), _p(l0 + h * 0.12, s, z + 5), _p(l0 + h * 0.12, s, z + 12), _p(l0, s, z + 12)]), Color(0.35, 0.6, 0.78))
				if id == "boot_solar":
					for i in 5:
						draw_line(_p(h * (-0.42 + i * 0.19), -b * 0.75, z + 15), _p(h * (-0.42 + i * 0.19), b * 0.75, z + 15), Color(0.65, 0.78, 0.95), 1.2, true)
			"boot_faehre":
				_kasten(-h * 0.25, h * 0.2, b * 0.7, z, z + 17.0, a[4], Color(0.2, 0.62, 0.66))
			"boot_muell":
				_kasten(-h * 0.8, -h * 0.1, b * 0.9, z, z + 10.0, a[4], Color(0.12, 0.2, 0.42))
				draw_line(_p(0, 0, z + 6), _p(h * 0.95, 0, 1), Color(0.3, 0.3, 0.32), 5.0, true)
			_:   # Ruderboot, Kanu, Tretboot: zwei Menschen
				for l in [-h * 0.35, h * 0.25]:
					draw_circle(_p(l, 0, z + 5), 4.0, a[4])
					draw_circle(_p(l, 0, z + 12), 3.0, Color(0.95, 0.78, 0.62))
				if id != "boot_tret":
					var zug: float = sin(uhr * 2.4) * 0.1
					for s in [-1.0, 1.0]:
						draw_line(_p(0, 0, z + 4), _p(zug, s * b * 2.4, 0), Color(0.5, 0.35, 0.2), 1.8, true)
