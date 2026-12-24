extends Node2D
# Holzfaeller am Saegewerk (Wunsch des Nutzers 22.12.2026): geht zu einem Baum im Wald, faellt ihn mit der Axt
# und traegt den Stamm zum Saegewerk. Wo er gefaellt hat, steht ein Stumpf; nach einer Weile waechst dort
# wieder ein Baum (nachhaltige Forstwirtschaft: es wird nur so viel geschlagen, wie nachwaechst).
# Nur Schmuck: am Spielstand aendert sich nichts.

const GR := 1.5            # so gross wie die anderen Figuren (VerkehrTeil.GROESSE)
const TEMPO := 0.7         # Kacheln je Sekunde
const FAELLEN := 4.5       # Sekunden mit der Axt
const ABLEGEN := 1.5
const NACHWACHSEN := 45.0  # Sekunden, bis der Baum wieder steht
const BAEUME := ["baum_laub", "baum_nadel"]

var welt                   # TileWorld
var saege: Array = []      # [Kachel, Groesse]
var nummer := 0
var zustand := "hin"
var ort := Vector2.ZERO    # in Kacheln
var ziel := Vector2.ZERO
var baum_i := -1
var uhr := 0.0
var schritt := 0.0
var traegt := false
var links := false
var hemd := Color(0.78, 0.16, 0.14)
var stuempfe: Array = []   # [Land-Index, Restzeit, Stumpf-Knoten]

func _ready() -> void:
	hemd = [Color(0.78, 0.16, 0.14), Color(0.2, 0.45, 0.7)][nummer % 2]
	ort = _tor()
	_neues_ziel()

func _tor() -> Vector2:
	var g: float = float(saege[1])
	return Vector2(saege[0]) + Vector2(g + 0.25, g * 0.5 + 0.6 * float(nummer))

func _mitte() -> Vector2:
	return Vector2(saege[0]) + Vector2.ONE * float(saege[1]) / 2.0

# Baeume im Wald ums Saegewerk, die gerade stehen und noch keiner faellt
func _baeume() -> Array:
	var res: Array = []
	for i in welt.land.size():
		var l: Array = welt.land[i]
		if not str(l[0]) in BAEUME or int(l[2]) != 1:
			continue
		if (Vector2(l[1]) + Vector2(0.5, 0.5)).distance_to(_mitte()) > 8.0:
			continue
		if i >= welt._land_knoten.size() or not is_instance_valid(welt._land_knoten[i]) or not welt._land_knoten[i].visible:
			continue
		if welt._land_knoten[i].has_meta("holz"):
			continue
		res.append(i)
	return res

func _neues_ziel() -> void:
	var l := _baeume()
	if l.is_empty():
		zustand = "warten"
		uhr = 3.0
		return
	l.shuffle()
	baum_i = l[0]
	for i in l:   # am liebsten ein Baum, zu dem man ihn die ganze Zeit gehen sieht
		if _weg_sichtbar(i):
			baum_i = i
			break
	welt._land_knoten[baum_i].set_meta("holz", true)
	ziel = _platz_am(baum_i)
	zustand = "hin"

func _platz_am(i: int) -> Vector2:
	return Vector2(welt.land[i][1]) + Vector2(0.95, 0.8)   # vor dem Baum, damit man ihn sieht

# Steht auf dem Weg zu diesem Baum kein anderer Baum im Bild davor? (Baeume sind hoch und verdecken rund 4 Felder)
func _weg_sichtbar(i: int) -> bool:
	var ende := _platz_am(i)
	var start := _tor()
	for n in range(0, 9):
		var p: Vector2 = start.lerp(ende, n / 8.0)
		if Rect2(Vector2(saege[0]), Vector2.ONE * float(saege[1])).has_point(p):   # nicht quer durchs Saegewerk
			return false
		for j in welt.land.size():
			if j == i or not str(welt.land[j][0]) in BAEUME or not _gueltig(j) or not welt._land_knoten[j].visible:
				continue
			var b: Vector2 = Vector2(welt.land[j][1]) + Vector2(0.5, 0.5)
			var davor: float = b.x + b.y - p.x - p.y
			if davor > 0.0 and davor < 4.5 and absf(b.x - b.y - p.x + p.y) < 1.1:
				return false
	return true

func _gueltig(i: int) -> bool:
	return i >= 0 and i < welt._land_knoten.size() and is_instance_valid(welt._land_knoten[i])

func _process(d: float) -> void:
	if welt == null:
		return
	schritt += d
	match zustand:
		"hin", "zurueck":
			var weg: Vector2 = ziel - ort
			if weg.length() <= TEMPO * d:
				ort = ziel
				if zustand == "hin":
					if _gueltig(baum_i) and welt._land_knoten[baum_i].visible:
						zustand = "faellen"
						uhr = FAELLEN
					else:
						_neues_ziel()
				else:
					zustand = "ablegen"
					uhr = ABLEGEN
					traegt = false
			else:
				ort += weg.normalized() * TEMPO * d
				var sx: float = welt.iso(ort + weg).x - welt.iso(ort).x
				if absf(sx) > 0.5:
					links = sx < 0.0
		"faellen":
			uhr -= d
			links = true
			if uhr <= 0.0:
				_umhauen()
				traegt = true
				ziel = _tor()
				zustand = "zurueck"
		"ablegen", "warten":
			uhr -= d
			if uhr <= 0.0:
				_neues_ziel()
	for s in stuempfe:
		s[1] -= d
		if s[1] <= 0.0:
			if _gueltig(s[0]):
				welt._land_knoten[s[0]].visible = true
				welt._land_knoten[s[0]].remove_meta("holz")
			if is_instance_valid(s[2]):
				s[2].queue_free()
	stuempfe = stuempfe.filter(func(s): return s[1] > 0.0)
	position = welt.iso(ort)
	queue_redraw()

func _umhauen() -> void:
	if not _gueltig(baum_i):
		return
	welt._land_knoten[baum_i].visible = false
	var stumpf := Node2D.new()
	stumpf.position = welt.iso(Vector2(welt.land[baum_i][1]) + Vector2(0.5, 0.5))
	stumpf.draw.connect(func():
		stumpf.draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
		stumpf.draw_circle(Vector2(0, 4), 9.0, Color(0, 0, 0, 0.25))
		stumpf.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		stumpf.draw_rect(Rect2(-6, -7, 12, 7), Color(0.45, 0.3, 0.17))
		stumpf.draw_set_transform(Vector2(0, -7), 0.0, Vector2(1.0, 0.5))
		stumpf.draw_circle(Vector2.ZERO, 6.0, Color(0.86, 0.7, 0.45))
		stumpf.draw_arc(Vector2.ZERO, 3.5, 0.0, TAU, 14, Color(0.65, 0.48, 0.28), 1.2))
	welt._ebene.add_child(stumpf)
	stuempfe.append([baum_i, NACHWACHSEN, stumpf])
	baum_i = -1

func _draw() -> void:
	var geht: bool = zustand in ["hin", "zurueck"]
	var s: float = sin(schritt * 9.0) * 2.5 if geht else 0.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(GR, GR * 0.5))
	draw_circle(Vector2.ZERO, 6.0, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(-GR if links else GR, GR))
	# Beine, Stiefel
	draw_line(Vector2(-1.2, -7), Vector2(-1.2 - s, 0), Color(0.22, 0.25, 0.35), 2.8)
	draw_line(Vector2(1.2, -7), Vector2(1.2 + s, 0), Color(0.22, 0.25, 0.35), 2.8)
	draw_rect(Rect2(-2.8 - s, -1, 3, 1.6), Color(0.25, 0.16, 0.1))
	draw_rect(Rect2(-0.2 + s, -1, 3, 1.6), Color(0.25, 0.16, 0.1))
	# kariertes Hemd
	draw_rect(Rect2(-4, -16.5, 8, 10), hemd)
	for y in [-13.5, -10.0]:
		draw_line(Vector2(-4, y), Vector2(4, y), hemd.darkened(0.45), 1.0)
	draw_line(Vector2(0, -16.5), Vector2(0, -6.5), hemd.darkened(0.45), 1.0)
	# Kopf mit Bart und Muetze
	draw_circle(Vector2(0, -20), 3.7, Color(0.95, 0.78, 0.62))
	draw_circle(Vector2(0, -18.2), 2.4, Color(0.45, 0.28, 0.15))
	draw_rect(Rect2(-3.8, -24.6, 7.6, 3.0), Color(0.95, 0.55, 0.1))
	draw_rect(Rect2(1.5, -22.4, 3.5, 1.0), Color(0.95, 0.55, 0.1))
	if traegt:   # Stamm auf der Schulter
		draw_line(Vector2(-11, -17), Vector2(11, -17), Color(0.5, 0.33, 0.18), 6.0)
		draw_circle(Vector2(11, -17), 3.0, Color(0.86, 0.7, 0.45))
		draw_arc(Vector2(11, -17), 1.6, 0.0, TAU, 10, Color(0.62, 0.45, 0.25), 0.8)
		return
	# Axt: auf der Schulter oder im Schwung
	var w: float = -0.6
	if zustand == "faellen":
		w = -1.9 + absf(sin(schritt * 5.0)) * 1.7
	var schulter := Vector2(3, -15)
	var ende: Vector2 = schulter + Vector2(cos(w), sin(w)) * 12.0
	draw_line(schulter, Vector2(-1, -11), Color(0.95, 0.78, 0.62), 2.2)   # Arm
	draw_line(schulter - Vector2(cos(w), sin(w)) * 3.0, ende, Color(0.55, 0.38, 0.2), 1.8)
	var quer := Vector2(-sin(w), cos(w))
	draw_colored_polygon(PackedVector2Array([ende - quer * 3.2, ende + quer * 0.8, ende + quer * 0.8 - Vector2(cos(w), sin(w)) * 3.0, ende - quer * 3.2 - Vector2(cos(w), sin(w)) * 3.0]), Color(0.62, 0.64, 0.68))
	if zustand == "faellen" and fmod(schritt * 5.0 / PI, 1.0) < 0.2:   # Spaene fliegen
		for i in 3:
			draw_circle(Vector2(-9 - i * 2.5, -8 - i * 2.0), 1.1, Color(0.9, 0.75, 0.45))
