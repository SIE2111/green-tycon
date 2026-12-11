extends Node2D
# Testszene: Gebaeude, Strassen und Landschaft im Kachel-Stil.
# Kein TileMap: Boden, Strassen und Wasser werden per Code gezeichnet (mit Textur, falls vorhanden),
# Gebaeude und Landschaftsobjekte sind Bilder auf einer festen Liste von Bauplaetzen.
#
# Bilder:
#   assets/gebaeude/<id>_<stufe>.png   Gebaeude, Stufe 1 bis 4
#   assets/landschaft/<id>.png         Baeume, Wald, Felsen, Berge ...
#   assets/boden/<art>.png             Texturen von oben: gras, strasse, wasser, feld, sand
# Rohbilder freistellen mit: python tools/gebaeude_freistellen.py

const KACHEL_B := 128.0   # Breite einer Kachel auf dem Bildschirm
const KACHEL_H := 64.0    # Hoehe einer Kachel (2:1 wie in den Bildern)
const KARTE := 16         # Boden: 16 x 16 Kacheln
const MAX_STUFE := 4
const GEBAEUDE_PFAD := "res://assets/gebaeude/%s_%d.png"
const LANDSCHAFT_PFAD := "res://assets/landschaft/%s.png"
const BODEN_PFAD := "res://assets/boden/%s.png"
const TEXTUR_KACHELN := 2.0   # eine Textur deckt 2 x 2 Kacheln ab
const STRASSE_BREITE := 0.5   # Anteil der Kachel

# Ersatzfarben, solange es keine Textur gibt
const BODEN_FARBE := {
	"gras": Color(0.42, 0.62, 0.32),
	"feld": Color(0.66, 0.55, 0.32),
	"sand": Color(0.78, 0.72, 0.55),
	"wasser": Color(0.30, 0.50, 0.68),
	"strasse": Color(0.50, 0.48, 0.46),
}

const STUFEN_NAMEN := ["", "Stufe 1: Alt", "Stufe 2: Verbessert", "Stufe 3: Modern", "Stufe 4: Zukunft"]

# Gebaeude: kachel = linke obere Kachel, groesse = Kacheln pro Seite
var bauplaetze: Array = [
	{"id": "biomasse", "name": "Biomasse-Heizwerk", "kachel": Vector2i(3, 6), "groesse": 2, "stufe": 1},
	{"id": "recycling", "name": "Recyclinghof", "kachel": Vector2i(6, 1), "groesse": 2, "stufe": 1},
	{"id": "alte_fabrik", "name": "Alte Fabrik", "kachel": Vector2i(6, 6), "groesse": 3, "stufe": 1},
]

# Landschaft: Bilder ohne Ausbaustufen, nicht anklickbar
var landschaft: Array = [
	{"id": "baum_laub", "kachel": Vector2i(1, 1), "groesse": 1},
	{"id": "baum_laub", "kachel": Vector2i(2, 2), "groesse": 1},
	{"id": "baum_nadel", "kachel": Vector2i(1, 3), "groesse": 1},
	{"id": "wald", "kachel": Vector2i(1, 10), "groesse": 2},
	{"id": "felsen", "kachel": Vector2i(14, 1), "groesse": 1},
	{"id": "berg", "kachel": Vector2i(13, 12), "groesse": 3},
]

var boden: Dictionary = {}     # Vector2i -> "feld" | "sand" | "wasser" (sonst Gras)
var strassen: Dictionary = {}  # Vector2i -> true

var _texturen: Dictionary = {}
var _gebaeude_ebene: Node2D
var _kamera: Camera2D
var _hover: int = -1
var _auswahl: int = -1
var _ziehen := false

var _panel: PanelContainer
var _titel: Label
var _info: Label
var _knopf: Button

func _ready() -> void:
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_lege_karte_an()
	for art in BODEN_FARBE.keys():
		var pfad: String = BODEN_PFAD % art
		if ResourceLoader.exists(pfad):
			_texturen[art] = load(pfad)
	_gebaeude_ebene = Node2D.new()
	_gebaeude_ebene.y_sort_enabled = true
	add_child(_gebaeude_ebene)
	_kamera = Camera2D.new()
	_kamera.position = _iso(Vector2(KARTE / 2.0, KARTE / 2.0))
	_kamera.zoom = Vector2(0.8, 0.8)
	add_child(_kamera)
	_baue_ui()
	for i in bauplaetze.size():
		_zeige_gebaeude(i)
	for l in landschaft:
		_zeige_landschaft(l)
	queue_redraw()

# Testkarte: Fluss, Felder, Strassen mit Kreuzung und Bruecke
func _lege_karte_an() -> void:
	for y in KARTE:
		boden[Vector2i(11, y)] = "wasser"       # Fluss (auf dem Bildschirm schraeg)
		boden[Vector2i(12, y)] = "wasser"
		boden[Vector2i(10, y)] = "sand"         # Ufer
	for x in range(1, 5):
		for y in range(13, 16):
			boden[Vector2i(x, y)] = "feld"
	for x in KARTE:
		strassen[Vector2i(x, 4)] = true         # Hauptstrasse mit Bruecke ueber den Fluss
	for y in range(4, 13):
		strassen[Vector2i(5, y)] = true         # Seitenstrasse
	for x in range(5, 10):
		strassen[Vector2i(x, 12)] = true        # Abzweig mit Kurve
	strassen[Vector2i(9, 11)] = true

# Kachel-Koordinate -> Bildschirm (isometrisch)
func _iso(k: Vector2) -> Vector2:
	return Vector2((k.x - k.y) * KACHEL_B / 2.0, (k.x + k.y) * KACHEL_H / 2.0)

# Bildschirm -> Kachel-Koordinate
func _kachel_von(p: Vector2) -> Vector2:
	var a := p.x / (KACHEL_B / 2.0)
	var b := p.y / (KACHEL_H / 2.0)
	return Vector2((a + b) / 2.0, (b - a) / 2.0)

# Rechteck in Kachel-Koordinaten (von a bis b) als Bildschirm-Raute
func _flaeche(a: Vector2, b: Vector2) -> PackedVector2Array:
	return PackedVector2Array([_iso(a), _iso(Vector2(b.x, a.y)), _iso(b), _iso(Vector2(a.x, b.y))])

# Flaeche mit Textur (von oben gesehen) oder Ersatzfarbe fuellen
func _fuelle(a: Vector2, b: Vector2, art: String, hell: float = 1.0) -> void:
	var punkte := _flaeche(a, b)
	var tex: Texture2D = _texturen.get(art)
	if tex == null:
		var c: Color = BODEN_FARBE[art]
		draw_colored_polygon(punkte, c * Color(hell, hell, hell))
		return
	var ecken := [a, Vector2(b.x, a.y), b, Vector2(a.x, b.y)]
	var uvs := PackedVector2Array()
	for e in ecken:
		uvs.append(e / TEXTUR_KACHELN)
	var farben := PackedColorArray([Color(hell, hell, hell)])
	draw_polygon(punkte, farben, uvs, tex)

func _draw() -> void:
	# 1. Boden
	for x in KARTE:
		for y in KARTE:
			var k := Vector2i(x, y)
			var art: String = boden.get(k, "gras")
			var hell := 1.0 if art != "gras" or _texturen.has("gras") or (x + y) % 2 == 0 else 0.94
			_fuelle(Vector2(k), Vector2(k) + Vector2.ONE, art, hell)
	# 2. Ufer-Linien, wo Wasser an Land grenzt
	for k in boden.keys():
		if boden[k] != "wasser":
			continue
		for n in [Vector2i(-1, 0), Vector2i(1, 0)]:
			if boden.get(k + n, "gras") != "wasser":
				var x0: float = k.x + (0.0 if n.x < 0 else 1.0)
				draw_line(_iso(Vector2(x0, k.y)), _iso(Vector2(x0, k.y + 1)), Color(0.85, 0.8, 0.65), 3.0)
	# 3. Strassen: Mittelstueck + Arm zu jedem Nachbarn -> Kurven und Kreuzungen entstehen von selbst
	var r := STRASSE_BREITE / 2.0
	for k in strassen.keys():
		var m := Vector2(k) + Vector2(0.5, 0.5)
		var bruecke: bool = boden.get(k, "gras") == "wasser"
		if bruecke:
			_fuelle(m - Vector2(r + 0.08, r + 0.08), m + Vector2(r + 0.08, r + 0.08), "sand", 0.7)
		_fuelle(m - Vector2(r, r), m + Vector2(r, r), "strasse")
		for n in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if not strassen.has(k + n):
				continue
			var nv := Vector2(n)
			var a := m + nv * r + Vector2(abs(nv.y), abs(nv.x)) * -r
			var b := m + nv * 0.5 + Vector2(abs(nv.y), abs(nv.x)) * r
			var lo := Vector2(minf(a.x, b.x), minf(a.y, b.y))
			var hi := Vector2(maxf(a.x, b.x), maxf(a.y, b.y))
			if bruecke:
				var pad := Vector2(abs(nv.y), abs(nv.x)) * 0.08
				_fuelle(lo - pad, hi + pad, "sand", 0.7)
			_fuelle(lo, hi, "strasse")
	# 4. Bauplaetze markieren
	for i in bauplaetze.size():
		var bp: Dictionary = bauplaetze[i]
		var g: float = bp["groesse"]
		var punkte := _flaeche(Vector2(bp["kachel"]), Vector2(bp["kachel"]) + Vector2(g, g))
		punkte.append(punkte[0])
		var farbe := Color(1, 1, 0.4, 0.9) if i == _hover or i == _auswahl else Color(1, 1, 1, 0.25)
		draw_polyline(punkte, farbe, 3.0 if i == _auswahl else 2.0)

func _gebaeude_bild(id: String, stufe: int) -> Texture2D:
	# Fehlt das Bild dieser Stufe, nimm die naechstniedrigere
	for s in range(stufe, 0, -1):
		var pfad := GEBAEUDE_PFAD % [id, s]
		if ResourceLoader.exists(pfad):
			return load(pfad)
	return null

# Bild so skalieren, dass das Grundstueck im Bild genau auf die Kacheln passt
func _sprite(tex: Texture2D, groesse: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.offset = Vector2(-tex.get_width() / 2.0, -tex.get_height())
	var faktor: float = groesse * KACHEL_B / float(tex.get_width())
	s.scale = Vector2(faktor, faktor)
	return s

func _unten(kachel: Vector2i, groesse: int) -> Vector2:
	return _iso(Vector2(kachel) + Vector2(groesse, groesse))

func _zeige_gebaeude(i: int) -> void:
	var bp: Dictionary = bauplaetze[i]
	var alt = bp.get("knoten")
	if alt != null:
		alt.queue_free()
	var tex := _gebaeude_bild(bp["id"], bp["stufe"])
	var knoten: Node2D = _sprite(tex, bp["groesse"]) if tex != null else _platzhalter_haus(bp["name"], bp["groesse"])
	knoten.position = _unten(bp["kachel"], bp["groesse"])   # untere Spitze = Sortierpunkt
	_gebaeude_ebene.add_child(knoten)
	bp["knoten"] = knoten

func _zeige_landschaft(l: Dictionary) -> void:
	var pfad: String = LANDSCHAFT_PFAD % l["id"]
	var knoten: Node2D
	if ResourceLoader.exists(pfad):
		knoten = _sprite(load(pfad), l["groesse"])
	else:
		knoten = _platzhalter_natur(l["id"], l["groesse"])
	knoten.position = _unten(l["kachel"], l["groesse"])
	_gebaeude_ebene.add_child(knoten)

# Graues Kaestchen mit Name, solange es noch kein Bild gibt
func _platzhalter_haus(name_text: String, groesse: int) -> Node2D:
	var n := Node2D.new()
	var b := groesse * KACHEL_B / 2.0
	var h := groesse * KACHEL_H / 2.0
	var hoehe := KACHEL_H * groesse * 0.8
	var poly := Polygon2D.new()
	poly.polygon = PackedVector2Array([Vector2(-b * 0.6, -h * 0.4), Vector2(-b * 0.6, -h * 0.4 - hoehe), Vector2(b * 0.6, -h * 0.4 - hoehe), Vector2(b * 0.6, -h * 0.4)])
	poly.color = Color(0.55, 0.5, 0.48)
	n.add_child(poly)
	var l := Label.new()
	l.text = "%s\n(Bild fehlt)" % name_text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(-b * 0.6, -h * 0.4 - hoehe + 8)
	l.size = Vector2(b * 1.2, 50)
	n.add_child(l)
	return n

# Einfache Formen als Ersatz: Baum = Kreis, Nadelbaum/Berg/Felsen = Dreieck
func _platzhalter_natur(id: String, groesse: int) -> Node2D:
	var n := Node2D.new()
	var h := groesse * KACHEL_H / 2.0
	var b := groesse * KACHEL_B / 2.0
	var poly := Polygon2D.new()
	match id:
		"berg":
			poly.polygon = PackedVector2Array([Vector2(-b * 0.9, -h), Vector2(0, -h - b * 1.1), Vector2(b * 0.9, -h)])
			poly.color = Color(0.5, 0.48, 0.46)
		"felsen":
			poly.polygon = PackedVector2Array([Vector2(-b * 0.5, -h), Vector2(-b * 0.2, -h - b * 0.5), Vector2(b * 0.3, -h - b * 0.4), Vector2(b * 0.5, -h)])
			poly.color = Color(0.55, 0.55, 0.55)
		"baum_nadel":
			poly.polygon = PackedVector2Array([Vector2(-b * 0.35, -h), Vector2(0, -h - b * 1.2), Vector2(b * 0.35, -h)])
			poly.color = Color(0.18, 0.40, 0.25)
		_:
			var pkt := PackedVector2Array()
			var mitte := Vector2(0, -h - b * 0.55)
			for i in 16:
				pkt.append(mitte + Vector2.from_angle(TAU * i / 16.0) * b * (0.45 if id != "wald" else 0.55))
			poly.polygon = pkt
			poly.color = Color(0.22, 0.48, 0.24)
	n.add_child(poly)
	return n

func _platz_unter(p: Vector2) -> int:
	var k := _kachel_von(p)
	for i in bauplaetze.size():
		var bp: Dictionary = bauplaetze[i]
		var a := Vector2(bp["kachel"])
		var g: float = bp["groesse"]
		if k.x >= a.x and k.y >= a.y and k.x < a.x + g and k.y < a.y + g:
			return i
	return -1

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if _ziehen:
			_kamera.position -= event.relative / _kamera.zoom
		var h := _platz_unter(get_global_mouse_position())
		if h != _hover:
			_hover = h
			queue_redraw()
	elif event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				_waehle(_platz_unter(get_global_mouse_position()))
			MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE:
				_ziehen = true
			MOUSE_BUTTON_WHEEL_UP:
				_kamera.zoom = (_kamera.zoom * 1.1).clamp(Vector2(0.3, 0.3), Vector2(2.5, 2.5))
			MOUSE_BUTTON_WHEEL_DOWN:
				_kamera.zoom = (_kamera.zoom / 1.1).clamp(Vector2(0.3, 0.3), Vector2(2.5, 2.5))
	elif event is InputEventMouseButton and not event.pressed:
		if event.button_index in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
			_ziehen = false

func _waehle(i: int) -> void:
	_auswahl = i
	queue_redraw()
	_panel.visible = i >= 0
	if i >= 0:
		_aktualisiere_panel()

func _aktualisiere_panel() -> void:
	var bp: Dictionary = bauplaetze[_auswahl]
	_titel.text = bp["name"]
	var txt: String = STUFEN_NAMEN[bp["stufe"]]
	if not ResourceLoader.exists(GEBAEUDE_PFAD % [bp["id"], bp["stufe"]]):
		txt += "\n(Bild für diese Stufe fehlt noch: %s_%d.png)" % [bp["id"], bp["stufe"]]
	_info.text = txt
	_knopf.disabled = bp["stufe"] >= MAX_STUFE
	_knopf.text = "Modernisieren" if bp["stufe"] < MAX_STUFE else "Höchste Stufe erreicht"

func _modernisieren() -> void:
	if _auswahl < 0:
		return
	var bp: Dictionary = bauplaetze[_auswahl]
	if bp["stufe"] < MAX_STUFE:
		bp["stufe"] += 1
		_zeige_gebaeude(_auswahl)
		_aktualisiere_panel()

func _baue_ui() -> void:
	var ebene := CanvasLayer.new()
	add_child(ebene)
	var hilfe := Label.new()
	hilfe.text = "Gebäude-Test: Linksklick = Gebäude wählen · Rechte Maustaste ziehen = Karte verschieben · Mausrad = Zoom"
	hilfe.position = Vector2(12, 8)
	ebene.add_child(hilfe)
	_panel = PanelContainer.new()
	_panel.position = Vector2(12, 40)
	_panel.visible = false
	ebene.add_child(_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	_panel.add_child(box)
	_titel = Label.new()
	_titel.add_theme_font_size_override("font_size", 22)
	box.add_child(_titel)
	_info = Label.new()
	box.add_child(_info)
	_knopf = Button.new()
	_knopf.pressed.connect(_modernisieren)
	box.add_child(_knopf)
