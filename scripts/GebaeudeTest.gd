extends Node2D
# Testszene: Gebaeude im Kachel-Stil mit Ausbaustufen.
# Kein TileMap: der Boden wird nur gezeichnet, Bauplaetze sind eine einfache Liste.
# Bilder: assets/gebaeude/<id>_<stufe>.png (Stufe 1 bis 4), freigestellt mit tools/gebaeude_freistellen.py

const KACHEL_B := 128.0   # Breite einer Kachel auf dem Bildschirm
const KACHEL_H := 64.0    # Hoehe einer Kachel (2:1 wie in den Bildern)
const KARTE := 14         # Boden: 14 x 14 Kacheln
const MAX_STUFE := 4
const BILD_PFAD := "res://assets/gebaeude/%s_%d.png"

# Die drei Testgebaeude. kachel = linke obere Kachel, groesse = Kacheln pro Seite
var bauplaetze: Array = [
	{"id": "biomasse", "name": "Biomasse-Heizwerk", "kachel": Vector2i(2, 5), "groesse": 2, "stufe": 1},
	{"id": "recycling", "name": "Recyclinghof", "kachel": Vector2i(6, 2), "groesse": 2, "stufe": 1},
	{"id": "alte_fabrik", "name": "Alte Fabrik", "kachel": Vector2i(7, 7), "groesse": 3, "stufe": 1},
]

const STUFEN_NAMEN := ["", "Stufe 1: Alt", "Stufe 2: Verbessert", "Stufe 3: Modern", "Stufe 4: Zukunft"]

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
	_gebaeude_ebene = Node2D.new()
	_gebaeude_ebene.y_sort_enabled = true
	add_child(_gebaeude_ebene)
	_kamera = Camera2D.new()
	_kamera.position = _iso(Vector2(KARTE / 2.0, KARTE / 2.0))
	add_child(_kamera)
	_baue_ui()
	for i in bauplaetze.size():
		_zeige_gebaeude(i)
	queue_redraw()

# Kachel-Koordinate -> Bildschirm (isometrisch)
func _iso(k: Vector2) -> Vector2:
	return Vector2((k.x - k.y) * KACHEL_B / 2.0, (k.x + k.y) * KACHEL_H / 2.0)

# Bildschirm -> Kachel-Koordinate
func _kachel_von(p: Vector2) -> Vector2:
	var a := p.x / (KACHEL_B / 2.0)
	var b := p.y / (KACHEL_H / 2.0)
	return Vector2((a + b) / 2.0, (b - a) / 2.0)

func _raute(k: Vector2, n: float) -> PackedVector2Array:
	return PackedVector2Array([_iso(k), _iso(k + Vector2(n, 0)), _iso(k + Vector2(n, n)), _iso(k + Vector2(0, n))])

func _draw() -> void:
	# Wiese im Schachbrett aus zwei Gruentoenen
	for x in KARTE:
		for y in KARTE:
			var c := Color(0.42, 0.62, 0.32) if (x + y) % 2 == 0 else Color(0.38, 0.58, 0.30)
			draw_colored_polygon(_raute(Vector2(x, y), 1), c)
	# Bauplaetze markieren
	for i in bauplaetze.size():
		var bp: Dictionary = bauplaetze[i]
		var punkte := _raute(Vector2(bp["kachel"]), bp["groesse"])
		punkte.append(punkte[0])
		var farbe := Color(1, 1, 0.4, 0.9) if i == _hover or i == _auswahl else Color(1, 1, 1, 0.25)
		draw_polyline(punkte, farbe, 3.0 if i == _auswahl else 2.0)

func _bild_fuer(id: String, stufe: int) -> Texture2D:
	# Fehlt das Bild dieser Stufe, nimm die naechstniedrigere
	for s in range(stufe, 0, -1):
		var pfad := BILD_PFAD % [id, s]
		if ResourceLoader.exists(pfad):
			return load(pfad)
	return null

func _zeige_gebaeude(i: int) -> void:
	var bp: Dictionary = bauplaetze[i]
	var alt = bp.get("knoten")
	if alt != null:
		alt.queue_free()
	var unten := _iso(Vector2(bp["kachel"]) + Vector2(bp["groesse"], bp["groesse"]))
	var tex := _bild_fuer(bp["id"], bp["stufe"])
	var knoten: Node2D
	if tex != null:
		var s := Sprite2D.new()
		s.texture = tex
		s.centered = false
		s.offset = Vector2(-tex.get_width() / 2.0, -tex.get_height())
		var faktor: float = bp["groesse"] * KACHEL_B / float(tex.get_width())
		s.scale = Vector2(faktor, faktor)
		knoten = s
	else:
		knoten = _platzhalter(bp)
	knoten.position = unten   # untere Spitze des Grundstuecks = Sortierpunkt
	_gebaeude_ebene.add_child(knoten)
	bp["knoten"] = knoten

# Graues Kaestchen mit Name, solange es noch kein Bild gibt
func _platzhalter(bp: Dictionary) -> Node2D:
	var n := Node2D.new()
	var groesse: float = bp["groesse"]
	var poly := Polygon2D.new()
	var hoehe := KACHEL_H * groesse * 0.8
	var b := groesse * KACHEL_B / 2.0
	var h := groesse * KACHEL_H / 2.0
	poly.polygon = PackedVector2Array([Vector2(-b * 0.6, -h * 0.4), Vector2(-b * 0.6, -h * 0.4 - hoehe), Vector2(b * 0.6, -h * 0.4 - hoehe), Vector2(b * 0.6, -h * 0.4)])
	poly.color = Color(0.55, 0.5, 0.48)
	n.add_child(poly)
	var l := Label.new()
	l.text = "%s\n(Bild fehlt)" % bp["name"]
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(-b * 0.6, -h * 0.4 - hoehe + 8)
	l.size = Vector2(b * 1.2, 50)
	n.add_child(l)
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
				_kamera.zoom = (_kamera.zoom * 1.1).clamp(Vector2(0.4, 0.4), Vector2(2.5, 2.5))
			MOUSE_BUTTON_WHEEL_DOWN:
				_kamera.zoom = (_kamera.zoom / 1.1).clamp(Vector2(0.4, 0.4), Vector2(2.5, 2.5))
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
	if not ResourceLoader.exists(BILD_PFAD % [bp["id"], bp["stufe"]]):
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
