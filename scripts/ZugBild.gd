extends RefCounted
# Lok und Wagen in jeder Richtung (Wunsch des Nutzers 29.12.2026: in Kurven kein gezeichneter Kasten mehr).
# Das gemalte schraege Bild liegt auf einem einfachen Koerper aus Seitenwand, Stirnwand und rundem Dach, der sich mit dem Gleis dreht.
# Genau schraeg sieht man deshalb das Bild, wie es gemalt ist.

const PFAD := "res://assets/verkehr/%s.png"
# Punkte im Bild, beim Ersetzen neu ablesen: Ecke vorne unten (x, y), Laenge der Seitenwand und der Stirnwand (waagrecht),
# Hoehe bis zur Dachkante, Woelbung des Dachs
const MASSE := {
	"zug_diesellok_v": [172.0, 160.0, 164.0, 43.0, 59.0, 4.0],
	"zug_diesellok_h": [52.0, 158.0, 163.0, 43.0, 58.0, 4.7],
	"zug_elok_v": [175.0, 163.0, 168.0, 42.0, 52.0, 14.0],
	"zug_elok_h": [49.0, 163.0, 168.0, 42.0, 52.0, 14.0],
	"zug_gueter_v": [166.0, 170.0, 160.0, 52.0, 60.0, 4.0],
	"zug_gueter_h": [57.0, 170.0, 160.0, 52.0, 60.0, 5.1],
	"zug_wagen_alt_v": [175.0, 160.0, 171.0, 44.0, 48.0, 12.9],
	"zug_wagen_alt_h": [49.0, 160.0, 171.0, 44.0, 48.0, 14.8],
	"zug_nostalgie_gruen_v": [175.0, 160.0, 171.0, 44.0, 57.0, 10.0],
	"zug_nostalgie_gruen_h": [49.0, 160.0, 171.0, 44.0, 57.0, 10.0],
	"zug_nostalgie_rot_v": [175.0, 160.0, 171.0, 44.0, 57.0, 10.0],
	"zug_nostalgie_rot_h": [49.0, 160.0, 171.0, 44.0, 57.0, 10.0],
}
# Die Dampflok ist kein Kasten (Schlot, Kessel): sie wird als ganzes Bild gezeichnet und in Kurven nur ein wenig geneigt.
# Punkt: Muendung des Schlots im Bild, dort steigt der Dampf auf
const GANZ := {
	"zug_dampflok_v": Vector2(168, 50),
	"zug_dampflok_h": Vector2(171, 4),
	"zug_dampflok_vorn": Vector2(162, 131),
	"zug_dampflok_hinten": Vector2(162, 43),
}
const TIEF := 22.0    # so weit reichen Raeder und Trittbretter unter die Seitenwand
const BOGEN := 8
# Der gehobene Stromabnehmer ragt ueber das Dach: Umriss im Bild (_v, bei _h gespiegelt), Fuss, und wo er steht (laengs, Hoehe)
const BUEGEL := {"zug_elok": [[Vector2(45, 0), Vector2(80, 0), Vector2(85, 27), Vector2(80, 35), Vector2(68, 33), Vector2(68, 27), Vector2(62, 23), Vector2(47, 18)], Vector2(72, 33), 0.74, 60.0]}

static var _bilder: Dictionary = {}   # festhalten: der Zeichenauftrag merkt sich nur die Nummer des Bilds

static func kann(name: String) -> bool:
	return MASSE.has(name + "_v") or GANZ.has(name + "_v")

static func _iso(v: Vector2) -> Vector2:
	return Vector2(v.x - v.y, (v.x + v.y) * 0.5)

# Wie das ganze Bild liegt: [Name, Bild, Transform ab der Gleismitte]
static func _ganz(name: String, richtung: Vector2, f: float) -> Array:
	var d: Vector2 = _iso(richtung.normalized())
	# Laeuft das Gleis am Schirm fast senkrecht, passt das schraege Bild nicht (Meldung des Nutzers 1.1.2027): dann die
	# Ansicht von vorne oder hinten, gezeichnet mit `python tools/dampflok_gerade.py`, bis Bogen V22 da ist
	var gerade: String = name + ("_vorn" if d.y > 0.0 else "_hinten")
	if absf(d.x) < absf(d.y) * 0.5 and (_bilder.has(gerade) or ResourceLoader.exists(PFAD % gerade)):
		if not _bilder.has(gerade):
			_bilder[gerade] = load(PFAD % gerade)
		return [gerade, _bilder[gerade], Transform2D(Vector2(f, 0), Vector2(0, f), Vector2.ZERO)]
	var bild: String = name + ("_v" if d.y > 0.0 else "_h")
	if not _bilder.has(bild):
		_bilder[bild] = load(PFAD % bild)
	# Nicht drehen, nur scheren: Die Lok folgt dem Gleis, Schlot und Fuehrerhaus bleiben senkrecht (1.1.2027)
	var breit: float = clampf(absf(d.x), 0.72, 1.12)
	var steil: float = breit * minf(absf(d.y) / maxf(absf(d.x), 0.01), 1.6) - 0.5
	var ab: float = steil if d.y > 0.0 else -steil   # im Bild _v geht es nach rechts hinunter, im Bild _h hinauf
	return [bild, _bilder[bild], Transform2D(Vector2(-breit * f if d.x < 0.0 else breit * f, ab * f), Vector2(0, f), Vector2.ZERO)]

static func schlot(name: String, richtung: Vector2, f: float) -> Vector2:
	var g: Array = _ganz(name, richtung, f)
	var gr: Vector2 = g[1].get_size()
	var punkt: Vector2 = GANZ.get(g[0], Vector2(gr.x / 2.0, 6.0))   # von vorne oder hinten: der Schlot oben in der Mitte
	return g[2] * (punkt - Vector2(gr.x / 2.0, gr.y - gr.x / 4.0))

# richtung: wohin der Wagen faehrt (Kacheln), f: Bildpunkte im Spiel je Punkt im Bild
static func zeichne(n: Node2D, name: String, richtung: Vector2, f: float) -> void:
	if GANZ.has(name + "_v"):
		var g: Array = _ganz(name, richtung, f)
		var gr: Vector2 = g[1].get_size()
		n.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		n.draw_set_transform_matrix(g[2])
		n.draw_texture(g[1], Vector2(-gr.x / 2.0, -gr.y + gr.x / 4.0))
		n.draw_set_transform_matrix(Transform2D.IDENTITY)
		return
	var u: Vector2 = richtung.normalized()
	var vorn: bool = u.x + u.y > 0.0        # man sieht die Stirnseite, sonst das Heck
	if not vorn:
		u = -u
	var q: Vector2 = u.orthogonal()         # die Seitenwand, die zu uns zeigt
	if q.x + q.y < 0.0:
		q = -q
	var bild: String = name + ("_v" if vorn else "_h")
	if not _bilder.has(bild):
		_bilder[bild] = load(PFAD % bild)
	var t: Texture2D = _bilder[bild]
	var g: Vector2 = t.get_size()
	var m: Array = MASSE[bild]
	var sx: float = -1.0 if vorn else 1.0
	var ecke := Vector2(m[0], m[1])
	var lang := Vector2(sx, -0.5) * float(m[2])
	var breit := Vector2(-sx, -0.5) * float(m[3])
	# Die Mitte des Wagens steht wie bei den Bildern des grossen Zugs auf dem Gleis
	var ab: Vector2 = ecke + (lang + breit) / 2.0 - Vector2(g.x / 2.0, g.y - g.x / 4.0)
	var laengs: float = -ab.x * sx
	var mitte: Vector2 = _iso(u) * laengs + Vector2(0, ab.y - 0.5 * laengs)
	var im_bild := func(l: float, w: float, h: float) -> Vector2:
		return (ecke + lang * l + breit * w - Vector2(0, h)) / g
	var ort := func(l: float, w: float, h: float) -> Vector2:
		return (mitte - _iso(u) * (l - 0.5) * float(m[2]) - _iso(q) * (w - 0.5) * float(m[3]) - Vector2(0, h)) * f

	var punkte := PackedVector2Array()
	var uv := PackedVector2Array()
	var reihen := PackedInt32Array()
	var flaeche := func(ecken: Array, spiegel: bool) -> void:
		var a: int = punkte.size()
		for e in ecken:
			punkte.append(ort.call(e.x, e.y, e.z))
			uv.append(im_bild.call(e.x, 1.0 - e.y if spiegel else e.y, e.z))
		for i in range(1, ecken.size() - 1):
			reihen.append_array([a, a + i, a + i + 1])

	# Dach: Streifen von hinten nach vorne. Die hintere Seite ist im Bild kaum zu sehen und kommt gespiegelt von vorne
	var gemalt: bool = absf(absf(u.x) - absf(u.y)) > 0.75   # fast so schraeg wie im Bild
	var bogen: Array = []
	for i in range(BOGEN, -1, -1):
		var w: float = PI * i / BOGEN
		bogen.append(Vector2(0.5 - 0.5 * cos(w), float(m[4]) + float(m[5]) * sin(w)))
	for i in bogen.size() - 1:
		var a: Vector2 = bogen[i]
		var b: Vector2 = bogen[i + 1]
		flaeche.call([Vector3(0, a.x, a.y), Vector3(1, a.x, a.y), Vector3(1, b.x, b.y), Vector3(0, b.x, b.y)], i < (1 if gemalt else 3))
	# Seitenwand mit Raedern, nie ueber den Bildrand hinaus
	var unten: float = minf(g.y - ecke.y, TIEF)
	var hinten: float = 1.0 + ((ecke.x if vorn else g.x - ecke.x) - float(m[2])) / float(m[2])
	flaeche.call([Vector3(0, 0, m[4]), Vector3(0, 0, -unten), Vector3((TIEF - unten) * 2.0 / float(m[2]), 0, -TIEF), Vector3(hinten, 0, -TIEF), Vector3(hinten, 0, float(m[4]) * 0.7), Vector3(1, 0, m[4])], false)
	# Stirnwand mit Puffern
	var rechts: float = (g.x - ecke.x if vorn else ecke.x) / float(m[3])
	var stirn: Array = [Vector3(0, 0, -unten), Vector3(0, rechts, -unten), Vector3(0, rechts, float(m[4]) * 0.5)]
	for p in bogen:
		stirn.append(Vector3(0, p.x, p.y))
	flaeche.call(stirn, false)
	if BUEGEL.has(name):
		var bu: Array = BUEGEL[name]
		var spiegel: bool = not vorn
		var fuss: Vector2 = ort.call(bu[2], 0.5, bu[3])
		var a: int = punkte.size()
		for p in bu[0]:
			var ab_fuss: Vector2 = p - bu[1]
			punkte.append(fuss + Vector2(-ab_fuss.x if spiegel else ab_fuss.x, ab_fuss.y) * f)
			uv.append(Vector2(g.x - p.x if spiegel else p.x, p.y) / g)
		reihen.append_array(Array(Geometry2D.triangulate_polygon(PackedVector2Array(bu[0]))).map(func(i): return a + i))
	n.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	RenderingServer.canvas_item_add_triangle_array(n.get_canvas_item(), reihen, punkte, PackedColorArray([Color.WHITE]), uv, PackedInt32Array(), PackedFloat32Array(), t.get_rid())
