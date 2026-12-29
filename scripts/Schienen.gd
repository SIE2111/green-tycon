extends Node2D
# Selbst verlegte Schienen ("Stadt planen"): Die Form zeichnet der Code, sie verbinden sich von allein,
# auch mit dem grossen Gleis. welt.schienen: Kachel -> 1 (ohne Strom) oder 2 (mit Oberleitung).

const RICHTUNGEN := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const HOCH := Vector2(0, -105)   # Hoehe des Fahrdrahts, wie beim grossen Gleis

# Eigene Bilder gehen vor (docs/schienen_prompts.md); ohne Bild zeichnet der Code
const SCHOTTER := "res://assets/boden/schotter.png"
const MAST := "res://assets/verkehr/mast.png"

var welt
var _schotter: Texture2D = load(SCHOTTER) if ResourceLoader.exists(SCHOTTER) else null
var _mast: Texture2D = load(MAST) if ResourceLoader.exists(MAST) else null

func _ready() -> void:
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED

func _hauptgleis(k: Vector2i) -> bool:
	return welt.bahn != null and k.x == welt.bahn.spalte

func _verbunden(k: Vector2i) -> bool:
	return welt.schienen.has(k) or _hauptgleis(k)

# In welche Richtungen das Gleis dieser Kachel weiterlaeuft
func anschluesse(k: Vector2i) -> Array:
	var n: Array = RICHTUNGEN.filter(func(d): return _verbunden(k + d) and welt.gleis_trenn.get(k, Vector2i(9999, 9999)) != k + d and not _quer_im_block(k, d) and not _fest(k) and not _fest(k + d)) + welt.schraeg_von("gleis", k)
	var halt: Vector2i = welt.bahnhof_richtung(k)
	if halt != Vector2i.ZERO and not n.has(halt) and not _fest(k):   # bis an das Gleis im Bahnhof heran
		n.append(halt)
	return n.filter(func(d): return not welt.gleis_ohne.has(k + d))   # Weichen am Schienenkreis zeichnet ein eigener Bogen

# Die Gleisstuecke einer Kachel: Linien in Kachel-Koordinaten
func _linien(k: Vector2i) -> Array:
	var m := Vector2(k) + Vector2(0.5, 0.5)
	var n: Array = anschluesse(k)
	var l: Array = []
	if n.is_empty():
		l.append([m + Vector2(0, -0.5), m + Vector2(0, 0.5)])
	elif n.size() == 1:   # Ende: gerade durch bis fast an den Rand
		l.append([m + Vector2(n[0]) * 0.5, m - Vector2(n[0]) * 0.35])
	elif n.size() == 2 and n[0] + n[1] != Vector2i.ZERO:   # Kurve
		var a: Vector2 = m + Vector2(n[0]) * 0.5
		var b: Vector2 = m + Vector2(n[1]) * 0.5
		var kurve: Array = []
		for i in 9:
			var t: float = i / 8.0
			kurve.append(a.lerp(m, t).lerp(m.lerp(b, t), t))
		l.append(kurve)
	else:
		# Keine Kreuzung, sondern eine Weiche: das gerade Gleis laeuft durch, die anderen zweigen im Bogen ab
		var paar: Vector2i = Vector2i.ZERO
		for d in n:
			if n.has(-d) and (d as Vector2i).x + (d as Vector2i).y > 0:
				paar = d
				break
		if paar == Vector2i.ZERO:
			for d in n:
				l.append([m, m + Vector2(d) * 0.5])
		else:
			l.append([m - Vector2(paar) * 0.5, m + Vector2(paar) * 0.5])
			for d in n:
				if d == paar or d == -paar:
					continue
				var dv := Vector2(d)
				var rein: Vector2 = -Vector2(paar) if dv.dot(Vector2(paar)) >= 0.0 else Vector2(paar)
				var a: Vector2 = m + rein * 0.5
				var b: Vector2 = m + dv * 0.5
				var bogen: Array = []
				for i in 9:
					var t: float = i / 8.0
					bogen.append(a.lerp(m, t).lerp(m.lerp(b, t), t))
				l.append(bogen)
	# zum grossen Gleis, das nicht genau in der Kachelmitte liegt
	for d in n:
		if d.x != 0 and d.y != 0 and _hauptgleis(k + d) and not welt.schienen.has(k + d):   # Weiche vom grossen Gleis: weich einfaedeln
			var xh: float = welt.bahn.bahnhof.x + welt.bahn.GLEIS
			var ecke: Vector2 = m + Vector2(d) * 0.5
			# Bogen: geht in Fahrtrichtung weiter und laeuft tangential ins grosse Gleis ein
			var dv := Vector2(d).normalized()
			var spitze: Vector2 = ecke + dv * absf((xh - ecke.x) / dv.x)
			var ziel := Vector2(xh, spitze.y + signf(dv.y) * 0.6)
			var bogen: Array = []
			for i in 9:
				var t: float = i / 8.0
				bogen.append(ecke.lerp(spitze, t).lerp(spitze.lerp(ziel, t), t))
			l.append(bogen)
			continue
		if d.x != 0 and _hauptgleis(k + d) and not welt.schienen.has(k + d):
			var x: float = welt.bahn.bahnhof.x + welt.bahn.GLEIS
			l.append([m + Vector2(d) * 0.5, Vector2(x, m.y)])
	return l

# Vier Gleisfelder als 2x2-Block wuerden sonst als Kreis gezeichnet (Schleife, vom Nutzer nicht gewollt).
# Im Block laufen die Gleise parallel in die Richtung, aus der das Gleis von aussen kommt.
func _quer_im_block(k: Vector2i, d: Vector2i) -> bool:
	var q := Vector2i(d.y, d.x)
	for s in [q, -q]:
		if _verbunden(k + s) and _verbunden(k + d + s):
			if _block_achse([k, k + d, k + s, k + d + s]) != Vector2i(absi(d.x), absi(d.y)):
				return true
	return false

# Kacheln mit zwei schraegen Verbindungen (Kurven, Weichen-Zweig) haben feste Anschluesse:
# dort verbindet sich kein Gleis von selbst mit dem Nachbarn daneben
func _fest(t: Vector2i) -> bool:
	return welt.schraeg_von("gleis", t).size() >= 2

func _block_achse(block: Array) -> Vector2i:
	var x := 0
	var y := 0
	for t in block:
		for r in RICHTUNGEN:
			if not block.has(t + r) and _verbunden(t + r):
				if r.x != 0:
					x += 1
				else:
					y += 1
	return Vector2i(1, 0) if x >= y else Vector2i(0, 1)

# Eine Linie seitlich versetzt, auf den Bildschirm umgerechnet
func _versetzt(linie: Array, ab: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in linie.size():
		var r: Vector2 = (linie[mini(i + 1, linie.size() - 1)] - linie[maxi(i - 1, 0)]).normalized()
		p.append(welt.iso(linie[i] + Vector2(-r.y, r.x) * ab))
	return p

# Jedes Gleisende hat von selbst einen Prellbock (Wunsch des Nutzers 30.12.2026); welt.prellbock[k] = false: Max hat ihn weggenommen
func hat_prellbock(k: Vector2i) -> bool:
	if not welt.schienen.has(k) or not welt.prellbock.get(k, true) or welt.strassen.has(k) or welt.gleis_ohne.has(k) or anschluesse(k).size() != 1:
		return false
	return not (RICHTUNGEN + welt.schraeg_von("gleis", k)).any(func(d): return welt.gleis_ohne.has(k + d))   # dort geht es im Bogen weiter

# Prellbock am Gleisende: zwei Pfosten, rot-weisser Balken und zwei Puffer (r zeigt ins Gleis)
func _prellbock(p: Vector2, r: Vector2) -> void:
	var q: Vector2 = r.normalized().orthogonal() * 0.24
	var hoch := Vector2(0, -20)
	var a: Vector2 = welt.iso(p - q)
	var b: Vector2 = welt.iso(p + q)
	for fuss in [a, b]:
		draw_line(fuss, fuss + hoch, Color(0.2, 0.2, 0.22), 6.0)
		draw_line(welt.iso(p - r.normalized() * -0.22 - q if fuss == a else p - r.normalized() * -0.22 + q), fuss + hoch * 0.7, Color(0.2, 0.2, 0.22), 4.0, true)
	draw_line(a + hoch, b + hoch, Color(0.8, 0.12, 0.1), 9.0)
	for t in [0.2, 0.6]:
		draw_line((a + hoch).lerp(b + hoch, t), (a + hoch).lerp(b + hoch, t + 0.2), Color(0.97, 0.97, 0.95), 9.0)
	for t in [0.17, 0.83]:
		draw_circle((a + hoch).lerp(b + hoch, t) + (welt.iso(r.normalized() * 0.08) - welt.iso(Vector2.ZERO)), 4.5, Color(0.15, 0.15, 0.17))

func _draw() -> void:
	if welt == null:
		return
	var teile: Array = []
	for k in welt.schienen:
		if welt.gleis_ohne.has(k):
			continue
		for linie in _linien(k):
			teile.append(linie)
	for b in welt.gleis_boegen:
		teile.append(b["punkte"])
	for linie in teile:   # erst aller Schotter, dann Schwellen und Schienen
		var rand_a := _versetzt(linie, 0.36)
		var rand_b := _versetzt(linie, -0.36)
		for i in linie.size() - 1:
			if (linie[i] as Vector2).distance_to(linie[i + 1]) < 0.001:
				continue   # gleiche Punkte geben kein Viereck
			var ecken := PackedVector2Array([rand_a[i], rand_a[i + 1], rand_b[i + 1], rand_b[i]])
			if Geometry2D.triangulate_polygon(ecken).is_empty():
				continue   # in ganz engen Boegen ueberkreuzen sich die Raender
			if _schotter == null:
				draw_colored_polygon(ecken, Color(0.56, 0.52, 0.47))
			else:
				var uv := PackedVector2Array()
				for e in ecken:
					uv.append(e / 160.0)
				draw_colored_polygon(ecken, Color.WHITE, uv, _schotter)
	for k in welt.schienen:   # Bahnuebergang: Bretter zwischen den Schienen, damit Autos darueberkommen
		if welt.strassen.has(k):
			for linie in _linien(k):
				var a := _versetzt(linie, 0.34)
				var b := _versetzt(linie, -0.34)
				for i in linie.size() - 1:
					if (linie[i] as Vector2).distance_to(linie[i + 1]) >= 0.001:
						draw_colored_polygon(PackedVector2Array([a[i], a[i + 1], b[i + 1], b[i]]), Color(0.33, 0.27, 0.22))
	var st = preload("res://scripts/Strich.gd").new()   # alles auf einmal
	for linie in teile:
		var s := 0.13   # gleicher Abstand der Schwellen, auch in Kurven (vorher dort viel zu dicht)
		for i in linie.size() - 1:
			var von: Vector2 = linie[i]
			var bis: Vector2 = linie[i + 1]
			var laenge: float = von.distance_to(bis)
			var quer: Vector2 = (bis - von).normalized().orthogonal() * 0.28
			while s < laenge:
				var p: Vector2 = von.lerp(bis, s / laenge)
				if welt.strassen.has(Vector2i(p.floor())):   # am Uebergang liegen die Schwellen unter den Brettern
					s += 0.27
					continue
				st.linie(welt.iso(p - quer), welt.iso(p + quer), Color(0.36, 0.25, 0.17), 5.0, false)
				s += 0.27
			s -= laenge
	for linie in teile:
		for ab in [-0.17, 0.17]:
			var p := _versetzt(linie, ab)
			st.zug(p, Color(0.24, 0.24, 0.26), 4.0)
			for i in p.size():
				p[i] += Vector2(0, -1.5)
			st.zug(p, Color(0.72, 0.73, 0.76), 1.5)
	st.zeichne(self)
	for k in welt.schienen:
		if hat_prellbock(k):
			var n: Array = anschluesse(k)
			_prellbock(Vector2(k) + Vector2(0.5, 0.5) - Vector2(n[0]) * 0.35, Vector2(n[0]))
	for b in welt.gleis_boegen:
		if b["strom"]:
			var draht := _versetzt(b["punkte"], 0.0)
			for i in draht.size():
				draht[i] += HOCH
			draw_polyline(draht, Color(0.15, 0.15, 0.17), 2.0, true)
	for k in welt.schienen:
		if int(welt.schienen[k]) != 2 or welt.gleis_ohne.has(k):
			continue
		for linie in _linien(k):
			var draht := _versetzt(linie, 0.0)
			for i in draht.size():
				draht[i] += HOCH
			draw_polyline(draht, Color(0.15, 0.15, 0.17), 2.0, true)
		if posmod(k.x + k.y, 3) == 0:   # Mast
			var fuss: Vector2 = welt.iso(Vector2(k) + Vector2(-0.05, 0.5))
			var kopf: Vector2 = fuss + HOCH + Vector2(0, -8)
			if _mast != null:   # Bild steht unten mittig auf dem Fusspunkt
				var h := 125.0
				var b: float = h * _mast.get_width() / _mast.get_height()
				draw_texture_rect(_mast, Rect2(fuss - Vector2(b / 2.0, h), Vector2(b, h)), false)
			else:
				draw_line(fuss, kopf, Color(0.35, 0.37, 0.4), 4.0, true)
				draw_line(fuss + HOCH, welt.iso(Vector2(k) + Vector2(0.5, 0.5)) + HOCH, Color(0.35, 0.37, 0.4), 2.0, true)
