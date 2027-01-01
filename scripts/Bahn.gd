extends Node2D
const Kiesbett := preload("res://scripts/Kiesbett.gd")
# Die Eisenbahn: ein gerades Gleis quer ueber die ganze Karte, der alte Bahnhof und fahrende Zuege.
# Draussen geht es als Kreis weiter (kreis, Aussenring.gd): _ort laeuft dann ueber die Gerade hinaus, einmal herum und beginnt von vorn.
# Am Bahnhof liegt ein zweites Gleis mit zwei Weichen (Wunsch des Nutzers 28.12.2026): Zwei Zuege fahren gegeneinander und weichen
# dort aus. Gegenueber liegt noch ein Ausweichgleis (Wunsch des Nutzers 30.12.2026): Beide fahren zugleich los, treffen sich dort und
# kommen zugleich zurueck (_beide). Will Max' eigener Zug hinaus oder steht seine Weiche offen, faehrt immer nur einer, wie frueher.
# Das Gleis laeuft in y-Richtung (auf dem Bild von links unten nach rechts oben).

const GLEIS := 3.12        # so weit rechts im Bahnhofsbild liegt das Gleis (in Kacheln)
const BILD := "res://assets/verkehr/%s.png"
const WAGEN_BREITE := 165.0
const ABSTAND := 2.15      # Kacheln von Wagen zu Wagen
const TEMPO := 3.0         # Kacheln pro Sekunde
const HALT := 6.0          # Sekunden am Bahnhof
const PAUSE := 4.0         # Sekunden bis zum naechsten Zug
const HINAUS := 21.0       # so viele Kacheln laeuft das Gleis noch ueber die Karte hinaus, bis zum Bildrand

var welt
var bahnhof := Vector2i.ZERO   # Ecke des 4x4-Grundstuecks
var spalte := 0                # Kachel-Spalte, durch die das Gleis laeuft
var _haus: Sprite2D = null
var _warten := 3.0
var _zuege: Array = []         # ein Zug oder, mit Ausweichgleis, zwei
var _dran := 0                 # dieser faehrt gerade, der andere wartet im Bahnhof
var _zug_nr := 0
var elektrisch := false   # mit Oberleitung (Bahnstrom.gd)
var kreis = null          # Aussenring.gd; null = das Gleis endet am Bildrand
const NEBEN := 1.2        # so weit rechts vom grossen Gleis liegt das zweite (in Kacheln)
const WAGEN_MAX := 6      # sechs Wagen je Zug samt Lok (Wunsch des Nutzers 29.12.2026, vorher vier) ...
const WAGEN_MIN := 4      # ... wo zwischen den Strassen kein Platz ist, bis herunter zu vier
const WEICHE_WEIT := 28.0 # so weit vom Bahnhof darf das zweite Gleis liegen
const WEICHE := 3.4       # so lang ist der Bogen einer Weiche
var gast = null           # Max' eigener Zug (PendelZug.gd), solange er auf dem grossen Gleis ist
var _vorgelassen := false # der andere Zug war fuer Max' Zug schon einmal frueher dran
const GEDULD := 30.0       # so lange wartet der andere Zug hoechstens auf Max' Zug (Meldung 1.1.2027: er stand fuer immer, Max' Zug fuhr Runde um Runde)
var _durst := 0.0          # so lange wartet er schon
var _durst_dran := 0
var weiche := -999.0      # y der Mitte des zweiten Gleises; -999 = keines
var wagen_zahl := WAGEN_MAX
var gemerkt: Array = []    # [weiche, wagen_zahl] aus dem Spielstand: beim Laden bleibt das zweite Gleis, wo es war
var gemerkt_fern := -999.0 # dasselbe fuer das Ausweichgleis gegenueber
var _fuer := 0            # fuer so viele Wagen wurde der Platz zuletzt gesucht
var _signale: Array = []  # [Bahnsignal, Richtung, "ein" oder "aus", y]

class Zug:
	var wagen: Array = []      # [Sprite2D, Bildname, rueckwaerts]
	var ort := 0.0             # y-Lage des ersten Wagens
	var richtung := -1
	var halt := 0.0
	var gehalten := false
	var schon: Array = []      # Park-and-ride, an denen er in dieser Runde schon gehalten hat
	var am_bahnhof := false    # hat am alten Bahnhof gehalten, wenn das zweite Gleis woanders liegt
	var neben := false         # faehrt im Bahnhof ueber das zweite Gleis
	var abzweig = null         # faehrt gerade ueber die Weiche auf Max' Gleis: ein Eintrag aus SchienenZug.wege. ort zaehlt dann auf diesem Weg weiter
	var geradeaus := false     # biegt an der naechsten Weiche nicht ab: ohne zweites Gleis abwechselnd, sonst kaeme er nie herum
	var zurueck := false       # schiebt rueckwaerts bis in den Bahnhof
	var steht := false         # faehrt der andere auch: wartet, bis der da ist
	var drueben := false       # war in dieser Runde schon am Ausweichgleis gegenueber
	var gueter := false        # Gueterzug oder Personenzug: je Richtung einer (Wunsch des Nutzers 31.12.2026)
	var extra := false         # faehrt nur, solange beide Gleise frei sind (_frei)
	var blass := 1.0           # 0 = unsichtbar: erscheint und verschwindet nach und nach
	var hat := {}              # einzelne Gleisstuecke, die er fuer sich hat (Beginn -> true)
	var kurve = null           # die Wagen ausserhalb der Geraden und in den Weichen (RundZug.gd)

var eigen = null          # SchienenZug.gd
var _ausflug := false     # der Zug ist gerade im Schienenkreis (PendelZug.gd)
var _aus_y := 0.0
var _aus_richtung := 1

# Waehrend des Stadt-Projekts waechst die Oberleitung vom Bahnhof aus, 0 bis 1; E-Zuege fahren erst am Ende
var draht := 0.0

func setze_draht(teil: float) -> void:
	teil = clampf(teil, 0.0, 1.0)
	if teil != draht:
		draht = teil
		queue_redraw()

func elektrifiziert() -> void:
	elektrisch = true
	_alle_weg()
	queue_redraw()

func _alle_weg() -> void:
	for z in _zuege:
		_wagen_weg(z)
	_zuege.clear()
	_frei = false
	_beide = false
	_warten = 1.0

func _wagen_weg(z: Zug) -> void:
	for w in z.wagen:
		w[0].queue_free()
	z.wagen.clear()
	if z.kurve != null:
		z.kurve.queue_free()
		z.kurve = null

# ---- Zweites Gleis am Bahnhof ----
func hat_weiche() -> bool:
	return weiche > -900.0

# ---- Bahnhoefe: am grossen Gleis quer ueber die Karte oder drueben an der Geraden gegenueber (fern) ----
func fern_spalte() -> int:   # nur wenn sie rechts draussen liegt
	return floori(kreis._fern_x) if kreis != null and kreis.aussen > 0.0 else -9999

func ist_fern(x: int) -> bool:
	return absi(x - fern_spalte()) <= 6

# [Spalte des linken Gleises, liegen hier zwei?]; Spalte -9999 = hier geht es nicht (Weiche)
func gleis_lage(fern: bool, y: int, g: int) -> Array:
	if not fern:
		return [spalte, range(y, y + g).any(func(r): return im_weg(Vector2i(spalte + 1, r)))]
	var sp: int = fern_spalte()
	var mitte: float = y + g / 2.0
	if kreis.hat_fern():
		var ab: float = absf(mitte - kreis._fern_y)
		if ab <= stand() - g / 2.0 + 1.5:
			return [sp, true]
		if ab < stand() + WEICHE + g / 2.0:
			return [-9999, false]
	var d: Array = range(y, y + g + 1).map(func(r): return kreis.doppelt(kreis.fern_zu_y(r)))
	return [sp - 1, true] if d.min() > 0.99 else ([sp, false] if d.max() <= 0.0 else [-9999, false])

# Ab 2000 ein Wagen mehr (Wunsch des Nutzers 29.12.2026)
func wagen_max() -> int:
	return WAGEN_MAX + (1 if welt.verkehr != null and welt.verkehr._jahr >= 2000 else 0)

# Halbe Laenge, auf der die Zuege warten
func stand(n: int = wagen_zahl) -> float:
	return ABSTAND * (n - 1) / 2.0 + 1.2

# So weit neben dem grossen Gleis liegt das zweite an dieser Stelle: 0 = keines, in den Weichen dazwischen
func versatz(y: float) -> float:
	if not hat_weiche():
		return 0.0
	return NEBEN * smoothstep(0.0, 1.0, (weiche_ende(y > weiche) - absf(y - weiche)) / WEICHE)

# Keine Weiche auf einem Bahnuebergang (Wunsch des Nutzers 31.12.2026): kreuzt dort eine Strasse, laeuft das zweite Gleis noch
# darueber hinweg, und die Weiche kommt erst dahinter. [oben, unten], in Kacheln; warten tun die Zuege wie bisher davor.
var _dahinter: Array = [0.0, 0.0]
var _gesucht := 0

func weiche_ende(unten: bool) -> float:   # so weit von der Mitte ist die Weiche zu Ende
	return stand() + WEICHE + float(_dahinter[1 if unten else 0])

# So weit muessen die Weichen hinaus; 99 = es geht nicht, sie laege auf der Strasse
func _hinaus(m: float, n: int) -> Array:
	var neu: Array = [99.0, 99.0]
	for s in 2:
		var v: float = 1.0 if s == 1 else -1.0
		var d := 0.0
		while d <= 12.0:
			var a: float = m + v * (stand(n) + d - 0.2)
			var e: float = m + v * (stand(n) + d + WEICHE + 0.2)
			if e < kreis.anfang + 3.0 or e > kreis.ende - 3.0:
				break
			var reihen: Array = range(floori(minf(a, e)), ceili(maxf(a, e)))
			if not reihen.all(_reihe_geht):
				break
			if not reihen.any(func(y): return welt.strassen.has(Vector2i(spalte, y)) or welt.strassen.has(Vector2i(spalte + 1, y))):
				neu[s] = d
				break
			d += 0.5
	return neu

func _ohne_strasse(m: float, n: int) -> bool:
	return _weiche_geht(m, n) and _hinaus(m, n).max() < 99.0

# Unverkaufter Grund, der einer Weiche hinter dem Bahnuebergang im Weg ist: [erste Reihe, Zahl der Reihen] zum Raeumen (Treffpunkte.gd)
var _geraeumt := 0
func grund_im_weg(angebote: Array) -> Array:
	if kreis == null or not hat_weiche() or _geraeumt == _gesucht:
		return []
	_geraeumt = _gesucht
	var jetzt: Array = _hinaus(weiche, wagen_zahl)
	if jetzt.max() < 99.0:
		return []
	var merk: Dictionary = _belegt
	_belegt_messen(angebote)
	var ohne: Array = _hinaus(weiche, wagen_zahl)
	_belegt = merk
	var l: Array = []
	for s in 2:
		if jetzt[s] >= 99.0 and ohne[s] < 99.0:
			var weit: int = ceili(stand() + float(ohne[s]) + WEICHE) + 1
			l.append([floori(weiche) if s == 1 else floori(weiche) - weit, weit + 1])
	return l

func _belegt_messen(ohne: Array = []) -> void:
	_belegt = {}
	for id in welt.haus_flaechen:   # Bahngrund und Park-and-ride direkt am Gleis
		var h: Array = welt.haus_flaechen[id]
		if not id in ohne and h[0].x <= spalte + 1 and h[0].x + h[1] > spalte + 1:
			for i in h[2]:
				if not welt.gleis_unter_bahnhof(Vector2i(spalte + 1, h[0].y + i)):
					_belegt[h[0].y + i] = true

func _weichen_schieben() -> bool:
	var neu: Array = _hinaus(weiche, wagen_zahl).map(func(d): return 0.0 if d >= 99.0 else d) if hat_weiche() else [0.0, 0.0]
	if neu == _dahinter:
		return false
	_dahinter = neu
	return true

# ---- Zweites Gleis rundherum (Stadt-Projekt "gleis2", Ja des Nutzers 31.12.2026; Aussenring.gd) ----
# Solange Max' Weiche zu ist, faehrt jeder Zug fuer sich, zwei in jede Richtung. Will Max' Zug hinaus oder soll einer
# abbiegen, fahren die beiden ersten heim, die anderen verschwinden, und alles laeuft wie mit einem Gleis.
const DAVOR := 2.5         # Abstand zum Zug davor
var _frei := false
# Blockabschnitte (Wunsch des Nutzers 1.1.2027): Das Doppelgleis ist in gleich lange Abschnitte geteilt, vor jedem steht
# ein Signal; ein Zug faehrt erst hinein, wenn kein anderer seiner Richtung darin ist. So passen mehrere Zuege je Richtung.
var je := 2                 # so viele Zuege je Richtung hat Max bestellt
const BLOCK_LUFT := 14.0    # so viel laenger als ein Zug ist ein Abschnitt mindestens
const JE_MAX := 3

func block() -> float:
	var n: float = floorf(ganz() / (ABSTAND * (wagen_zahl - 1) + BLOCK_LUFT))
	return ganz() / maxf(1.0, n)

# So viele Zuege je Richtung passen: Auf den Stuecken mit nur einem Gleis muessen sie aufeinander warten, und zwischen
# zwei Zuegen bleibt immer ein Abschnitt frei
func max_je() -> int:
	if kreis == null or not kreis.doppel_fertig():
		return 1
	var eng := 0.0
	for e in kreis.engen:
		eng += float(e[1])
	return clampi(int((ganz() - eng) / (2.0 * block())), 1, JE_MAX)

func _zu_viel(z: Zug) -> bool:
	var n := 0
	for o in _zuege:
		if o.richtung == z.richtung:
			n += 1
		if o == z:
			break
	return n > mini(je, max_je())

func _in_enge(ab: float, lang: float, v: int) -> bool:
	return kreis.engen.any(func(e): return _trifft(ab, lang, _eng_ab(e, v), e[1]))

func _block_belegt(z: Zug, v: int, ab: float, lang: float) -> bool:
	return _zuege.any(func(o): return o != z and o.richtung == v and _trifft(ab, lang, (o.ort - v * _lang(o)) * v - 1.1, _lang(o) + 2.2))

func setze_doppel(teil: float) -> void:
	if kreis == null or teil == kreis.doppel_teil:
		return
	kreis.doppel_teil = teil
	kreis.doppel_messen()
	if kreis.doppel_fertig():
		kreis.fern_setzen()
		_alle_weg()
	_signale_weg()
	kreis.queue_redraw()

# So weit rechts faehrt ein Zug der Richtung -1 an dieser Stelle
func spur(y: float) -> float:
	return NEBEN * kreis.doppelt(y) if _frei else versatz(y)

# So weit rechts liegt noch ein Gleis
func breit(y: float) -> float:
	return NEBEN * kreis.doppelt(y) if kreis != null and kreis.doppel_fertig() else versatz(y)

func _darf_frei() -> bool:
	return kreis != null and kreis.doppel_fertig() and hat_weiche() and not _gast_da() and (eigen == null or not is_instance_valid(eigen) or eigen.wege.is_empty() and not eigen.will_hinaus())

# Beginn und Ende der freien Fahrt, die Zuege drei und vier
func _frei_pruefen(delta: float) -> void:
	var darf: bool = _darf_frei()
	if not _frei:
		if darf and _zuege.size() == 2 and _zuege.all(func(z): return z.abzweig == null and not z.zurueck and z.ort == _halteplatz(z)):
			_frei = true
			_beide = true
			for z in _zuege:
				z.steht = false
				z.gehalten = true
				z.halt = 3.0
		return
	for i in range(_zuege.size() - 1, -1, -1):
		var z: Zug = _zuege[i]
		if darf and not (z.extra and _zu_viel(z)):
			z.steht = false
			z.blass = minf(1.0, z.blass + delta / 1.5)
		else:
			if z.steht:   # wer im Bahnhof wartet, gibt das naechste einzelne Gleisstueck wieder her
				z.hat.clear()
			if not z.extra:
				continue
			z.blass -= delta / 1.5
			if z.blass <= 0.0:
				_wagen_weg(z)
				_zuege.remove_at(i)
	if darf:
		if _zuege.size() < 2 * mini(je, max_je()):
			_extra_dazu()
	elif _zuege.size() == 2 and _zuege.all(func(z): return z.steht):
		_frei = false
		_beide = false
		_dran = 0
		for z in _zuege:
			z.steht = false
			z.drueben = false
			z.halt = 3.0

# Ein dritter und vierter Zug beginnen drueben, mit Abstand zum anderen in ihrer Richtung und nie auf einem einzelnen Gleis
func _extra_dazu() -> void:
	for r in [1, -1]:
		var zahl: int = _zuege.filter(func(z): return z.richtung == r).size()
		if zahl >= mini(je, max_je()):
			continue
		var erster: Zug = _zuege[0] if _zuege[0].richtung == r else _zuege[1]
		var z := Zug.new()
		z.richtung = r
		z.neben = r < 0
		z.extra = true
		z.gueter = (r > 0) == (zahl % 2 == 1)
		z.blass = 0.0
		var lang: float = ABSTAND * (wagen_zahl - 1)
		for d in range(0, 60, 3):
			var y: float = erster.ort + r * (ganz() / 2.0 + d)
			if not _neben_bahnhof(y, r, lang) and _platz_da(y - r * (lang + 1.5), lang + 3.0, r):
				_neuer_zug(z)
				z.ort = _y_runde(y, r)
				z.gehalten = r * (_halteplatz(z) - z.ort) < 0.0 and z.ort >= kreis.anfang and z.ort <= kreis.ende
				_zuege.append(z)
				return
	return

func _neben_bahnhof(y: float, r: int, lang: float) -> bool:   # nicht mitten auf der Geraden am Bahnhof anfangen
	return [y, y - r * lang].any(func(q): return kreis.lage(q) > kreis.laenge)

# Die Stelle so gezaehlt, dass es in dieser Richtung bis zur Geraden weitergeht (_runde)
func _y_runde(y: float, r: int) -> float:
	var u: float = kreis.lage(y)
	return kreis.anfang - u if r < 0 else kreis.ende + kreis.laenge - u

# Ist auf diesem Stueck (von y an in Richtung r) weder ein einzelnes Gleis noch ein Zug derselben Richtung?
func _platz_da(y: float, lang: float, r: int) -> bool:
	for e in kreis.engen:
		if _trifft(y * r, lang, _eng_ab(e, r), e[1]):
			return false
	return not _zuege.any(func(z): return z.richtung == r and _trifft(y * r - 8.0, lang + 16.0, (z.ort - r * _lang(z)) * r, _lang(z)))

func _trifft(a: float, la: float, b: float, lb: float) -> bool:
	return fposmod(b - a, ganz()) < la or fposmod(a - b, ganz()) < lb

# Beginn eines einzelnen Gleisstuecks, in Fahrtrichtung v gezaehlt
func _eng_ab(e: Array, v: int) -> float:
	return float(e[0]) - kreis.anfang if v < 0 else kreis.anfang - float(e[0]) - float(e[1])

# Darf z hinein? Es ist kein Zug darin, und dahinter hat er ganz Platz
func _eng_frei(z: Zug, e: Array) -> bool:
	var ab: float = _eng_ab(e, z.richtung)
	for o in _zuege:
		if o == z:
			continue
		var v: int = o.richtung
		if o.hat.has(e[0]):   # er faehrt schon darauf zu
			return false
		var heck: float = (o.ort - v * _lang(o)) * v - 1.1
		if _trifft(heck, _lang(o) + 2.2, _eng_ab(e, v), e[1]):
			return false
		if v == z.richtung and fposmod(heck - ab - float(e[1]), ganz()) < _lang(z) + 2.2 + DAVOR + 0.5 + (block() if _frei else 0.0):
			return false
	return true

# So viele Kacheln darf der Zug jetzt noch fahren
func _platz(z: Zug) -> float:
	var v: int = z.richtung
	var spitze: float = z.ort * v + 1.1
	var weit := 40.0
	for o in _zuege:
		if o != z and o.richtung == v:
			weit = minf(weit, fposmod((o.ort - v * _lang(o)) * v - 1.1 - spitze, ganz()) - DAVOR)
	if _frei:   # nie in einen belegten Blockabschnitt; auf einem einzelnen Gleisstueck wird dafuer nicht angehalten
		var b: float = block()
		var d: float = b - fposmod(spitze, b)
		var lang: float = _lang(z) + 2.2
		if d - 0.3 < weit and _block_belegt(z, v, spitze + d, b - 0.01) and not _in_enge(spitze + d - 0.3 - lang, lang, v):
			weit = d - 0.3
	for e in (kreis.engen if _frei else []):
		var d: float = fposmod(_eng_ab(e, v) - spitze, ganz())
		if z.hat.has(e[0]):   # gehoert ihm, bis auch der letzte Wagen draussen ist
			if d > 6.0 and not _trifft(spitze - _lang(z) - 2.2, _lang(z) + 2.2, _eng_ab(e, v), e[1]):
				z.hat.erase(e[0])
		elif d < weit:
			if not _eng_frei(z, e):
				weit = d - 0.6
			elif d < 4.0:   # gleich reservieren, sonst fahren zwei von beiden Seiten hinein
				z.hat[e[0]] = true
	return maxf(0.0, weit)

# ---- Ausweichgleis gegenueber ----
var _beide := false        # mehrere Zuege sind unterwegs, sie warten in den Ausweichgleisen aufeinander

# Waehrend beide fahren, ruht einer nur, wenn er auf den anderen wartet
func _ruht(z: Zug) -> bool:
	return hat_weiche() and (z.steht if _beide else z != _zuege[_dran])

# Hier haelt die Lok, wenn die Mitte des Zugs am Ausweichgleis gegenueber steht
func _fernplatz(z: Zug) -> float:
	var halb: float = ABSTAND * (z.wagen.size() - 1) / 2.0
	return kreis.ende + kreis.laenge - kreis.fern_d + halb if z.richtung > 0 else kreis.anfang - kreis.fern_d - halb

func _darf_beide() -> bool:
	return hat_weiche() and kreis.hat_fern() and not kreis.doppel_fertig() and not _gast_da() and (eigen == null or not is_instance_valid(eigen) or eigen.wege.is_empty() and not eigen.will_hinaus())

# Vier Zuege auf einem Gleis mit zwei Ausweichgleisen (Wunsch des Nutzers 31.12.2026): am Bahnhof und gegenueber wartet je
# einer jeder Richtung. Erst tauschen die beiden der einen Richtung gleichzeitig die Plaetze, dann die der anderen.
# Will Max' Zug hinaus, verschwinden die beiden zusaetzlichen, die ersten zwei fahren heim, und es faehrt nur noch einer.
var _paar := 1             # diese Richtung ist unterwegs

func _weiter_beide(delta: float) -> void:
	var darf: bool = _darf_beide()
	for i in range(_zuege.size() - 1, 1, -1):
		var z: Zug = _zuege[i]
		z.blass = clampf(z.blass + (delta if darf else -delta) / 1.5, 0.0, 1.0)
		if z.blass <= 0.0 and not darf:
			_wagen_weg(z)
			_zuege.remove_at(i)
	if not _zuege.all(func(z): return z.steht):
		return
	var fern: Array = _zuege.filter(func(z): return z.ort != _halteplatz(z) and not z.extra)   # noch nicht daheim
	if darf and _zuege.size() == 2 and fern.is_empty():
		for r in [1, -1]:
			var z := Zug.new()
			z.richtung = r
			z.neben = r < 0
			z.gueter = r > 0
			z.extra = true
			z.blass = 0.01
			_neuer_zug(z)
			z.ort = _fernplatz(z)
			z.drueben = true
			z.steht = true
			_zuege.append(z)
		_paar = 1
	elif _zuege.size() > 2:
		if not darf:
			return   # erst verschwinden die zusaetzlichen
		_paar = -_paar
	elif not fern.is_empty():
		_paar = fern[0].richtung
	else:
		_beide = false
		_dran = 0
		for z in _zuege:
			z.steht = false
			z.drueben = false
			z.halt = 3.0
		return
	for z in _zuege:
		if z.richtung == _paar:
			z.steht = false
			z.halt = 3.0

# Kachel, durch die das zweite Gleis laeuft: dort steht nichts, nur Strassen kreuzen
func im_weg(k: Vector2i) -> bool:
	return hat_weiche() and k.x == spalte + 1 and absf(k.y + 0.5 - weiche) < weiche_ende(k.y + 0.5 > weiche) + 0.5 or kreis != null and kreis.doppel_felder.has(k) or not welt.gleis_halte.is_empty() and welt.bahnsteig(k)

# Faehrt man hier von aussen auf das Gleis? Mit zweitem Gleis wartet man rechts schon eine Kachel frueher
func auf_gleis(von: Vector2i, nach: Vector2i) -> bool:
	if nach.x == spalte and von.x < spalte:
		return true
	return von.x > nach.x and nach.x == (spalte + 1 if breit(nach.y + 0.5) > 0.3 else spalte)

# Sucht die Stelle fuer das zweite Gleis: nah am Bahnhof und so, dass wartende Zuege keine Strasse versperren (Treffpunkte.gd)
func weiche_setzen() -> void:
	if kreis == null or not welt.ring_pfad.is_empty():
		return
	_belegt_messen()
	# Liegt eine Weiche auf der Strasse, wird neu gesucht, aber nur, wenn sich etwas geaendert hat
	var lage_jetzt: int = hash([welt.strassen.size(), _belegt, welt.schienen.size(), wagen_max()])
	if hat_weiche() and _fuer == wagen_max() and _weiche_geht(weiche, wagen_zahl) and (_gesucht == lage_jetzt or _ohne_strasse(weiche, wagen_zahl)):
		_fern_pruefen()
		return
	_gesucht = lage_jetzt
	_fuer = wagen_max()
	var neu := -999.0
	var zahl: int = _fuer
	var alt: float = float(gemerkt[0]) if gemerkt.size() == 2 else weiche
	if gemerkt.size() == 2 and _ohne_strasse(alt, int(gemerkt[1])):
		neu = alt
		zahl = int(gemerkt[1])
	elif alt > -900.0 and welt.gleis_halte.values().any(func(h): return h[3] and absf(h[0] + h[1] / 2.0 - alt) < stand() + WEICHE):   # daran steht ein Bahnhof fuer zwei Gleise
		for n in range(_fuer, WAGEN_MIN - 1, -1):
			if _weiche_geht(alt, n):
				neu = alt
				zahl = n
				break
	gemerkt = []
	for geht in [_ohne_strasse, _weiche_geht]:   # keine Weiche auf einem Bahnuebergang, nur wenn es gar nicht anders geht
		for n in range(_fuer if neu < -900.0 else 0, WAGEN_MIN - 1, -1):
			var d := 0.0
			while d <= WEICHE_WEIT and neu < -900.0:
				for s in [-d, d]:
					if neu < -900.0 and geht.call(bahnhof.y + 2.0 + s, n):
						neu = bahnhof.y + 2.0 + s
						zahl = n
				d += 0.5
			if neu > -900.0:
				break
	if neu == weiche and zahl == wagen_zahl:
		_fern_pruefen()
		return
	weiche = neu
	wagen_zahl = zahl
	_weichen_schieben()
	if hat_weiche():
		for i in range(welt.land.size() - 1, -1, -1):   # Baeume weichen
			if im_weg(welt.land[i][1]):
				welt.land_loesche(i)
	kreis.doppel_messen()
	if gemerkt_fern > -900.0:
		kreis.fern_merk = gemerkt_fern
		gemerkt_fern = -999.0
	kreis.fern_setzen()
	_alle_weg()
	_signale_weg()
	kreis.queue_redraw()

func _fern_pruefen() -> void:
	if _weichen_schieben():
		_alle_weg()
		_signale_weg()
		kreis.queue_redraw()
	var neu: bool = kreis.doppel_messen()
	if neu and not kreis.doppel_fertig():   # noch im Bau: nur neu zeichnen
		kreis.queue_redraw()
		neu = false
	if kreis.fern_setzen() or neu:
		_alle_weg()
		_signale_weg()
		kreis.queue_redraw()

# ---- Signale (Wunsch des Nutzers 29.12.2026): je Richtung eines vor der Weiche (Einfahrt) und eines am Ende des Wartegleises (Ausfahrt) ----
func _signale_weg() -> void:
	for s in _signale:
		s[0].queue_free()
	_signale.clear()

# Unter der Hochalm steht kein Signal, es haenge sonst vor dem Tunnel in der Luft
func _an_alm(ort: Vector2) -> bool:
	return welt.hochalm != null and Rect2(welt.Hochalm.ORT, Vector2.ONE * (welt.Hochalm.GROESSE + 0.5)).has_point(ort)

func _signale_aufstellen() -> void:
	var m: float = weiche if hat_weiche() else bahnhof.y + 2.0
	for r in [1, -1]:
		for art in ["ein", "aus"]:
			var x: float = bahnhof.x + GLEIS - r * 0.62   # in Fahrtrichtung rechts
			var y: float = m - r * (weiche_ende(r < 0) + 0.3) if art == "ein" else m + r * (stand() + 0.1)
			if r < 0 and hat_weiche() and (art == "aus" or breit(y) > 0.3):
				x += NEBEN
			for i in 3:   # nicht mitten auf der Strasse
				if welt.strassen.has(Vector2i(floori(x), floori(y))):
					y += -r if art == "ein" else r * 0.5
			var s = load("res://scripts/Bahnsignal.gd").new()
			s.position = welt.iso(Vector2(x, y))
			welt._ebene.add_child(s)
			_signale.append([s, r, art, y])
	if kreis == null:   # Simulation: nur eine Gerade
		return
	if kreis.doppel_fertig():   # vor jedem Stueck mit nur einem Gleis
		for e in kreis.engen:
			for r in [1, -1]:
				var y: float = kreis.zu_y(float(e[0]) - 0.7 if r < 0 else float(e[0]) + float(e[1]) + 0.7)
				var q: Vector2 = kreis.quer(y)
				var ort: Vector2 = kreis.punkt(y) + q * (NEBEN * kreis.doppelt(y) + 0.62 if r < 0 else -0.62)
				if welt.strassen.has(Vector2i(ort.floor())) or _an_alm(ort) or absf(y - weiche) < stand() + 2.0:   # am Bahnhof stehen schon welche
					continue
				var s = load("res://scripts/Bahnsignal.gd").new()
				s.position = welt.iso(ort)
				s.set_meta("eng", e)
				s.set_meta("blick", Vector2(q.y, -q.x) * -r)
				welt._ebene.add_child(s)
				_signale.append([s, r, "eng", y])
		var b: float = block()
		for r in [1, -1]:
			for i in int(round(ganz() / b)):
				var ab: float = i * b
				var y: float = kreis.zu_y(fposmod(ab + kreis.anfang if r < 0 else kreis.anfang - ab, ganz()))
				var q: Vector2 = kreis.quer(y)
				var ort: Vector2 = kreis.punkt(y) + q * (NEBEN * kreis.doppelt(y) + 0.62 if r < 0 else -0.62)
				if welt.strassen.has(Vector2i(ort.floor())) or _an_alm(ort) or absf(y - weiche) < stand() + 4.0 or _in_enge(ab - 2.0, 4.0, r):
					continue
				var s = load("res://scripts/Bahnsignal.gd").new()
				s.position = welt.iso(ort)
				s.set_meta("blick", Vector2(q.y, -q.x) * -r)
				welt._ebene.add_child(s)
				_signale.append([s, r, "block", ab])
		return
	if not hat_weiche() or not kreis.hat_fern():
		return
	for r in [1, -1]:   # drueben faehrt er in die andere Richtung, rechts ist also auf der anderen Seite
		for art in ["ein", "aus"]:
			var y: float = (kreis.ende + kreis.laenge - kreis.fern_d if r > 0 else kreis.anfang - kreis.fern_d) + (r * (stand() + 0.1) if art == "aus" else -r * (stand() + WEICHE + 0.3))
			var s = load("res://scripts/Bahnsignal.gd").new()
			s.position = welt.iso(kreis.punkt(y) + Vector2(r * 0.62 + (kreis.aussen * NEBEN if r == int(kreis.aussen) and art == "aus" else 0.0), 0.0))
			welt._ebene.add_child(s)
			_signale.append([s, r, art + "_fern", y])

# Hinter einem Bahnsteig braucht es kein zweites Signal: Das am Ende vom Bahnsteig gilt auch fuer die Weiche dahinter
# (Meldung des Nutzers 1.1.2027). Liefert seine Kachel
func _am_steig(s: Array, werk) -> Variant:
	if werk == null or werk.steige.is_empty():
		return null
	if not s[0].has_meta("kachel"):   # Ort auf der Karte, aus der Lage im Bild zurueckgerechnet
		var p: Vector2 = s[0].position - welt.iso(Vector2.ZERO)
		s[0].set_meta("kachel", Vector2(p.x / 128.0 + p.y / 64.0, p.y / 64.0 - p.x / 128.0))
	var ort: Vector2 = s[0].get_meta("kachel")
	for k in werk.steige:
		if not welt.signale.has(k) or absf(ort.x - k.x - 0.5) > 3.0:
			continue
		var r: int = int(werk.steige[k][0])
		var weit: float = (ort.y - k.y - 0.5) * r
		if r == (-s[1] if k.x == fern_spalte() and k.x != spalte else s[1]) and weit > -6.0 and weit < 10.0:
			return k
	return null

func _signale_stellen() -> void:
	_signale_stellen_alle()
	var werk = eigen.map._stellwerk if eigen != null and is_instance_valid(eigen) else null
	if werk == null:
		return
	werk.weiche_rot.clear()
	for s in _signale:
		var k = _am_steig(s, werk)
		if k != null:
			s[0].visible = false
			var ein: bool = String(s[2]).begins_with("ein") and _zuege.any(func(z):
				var weit: float = (float(s[3]) - z.ort) * z.richtung
				return z.richtung == s[1] and not _ruht(z) and weit > 0.0 and weit < 14.0 and _gast_im_weg(z))
			if ein or s[2] == "eng" and s[0].has_meta("halt_jetzt"):
				werk.weiche_rot[k] = true
		elif s[2] != "block":   # steht der Bahnhof nicht mehr da, kommt es wieder
			s[0].visible = true

func _signale_stellen_alle() -> void:
	if _signale.is_empty():
		_signale_aufstellen()
	for s in _signale:
		var frei := false
		if s[2] == "block":   # Rot, solange ein Zug dieser Richtung im Abschnitt dahinter ist
			s[0].visible = _frei
			if _frei:
				s[0].setze(welt.verkehr._jahr >= 1990, not _block_belegt(null, s[1], float(s[3]), block() - 0.01), s[0].get_meta("blick"))
			continue
		if s[2] == "eng":
			s[0].remove_meta("halt_jetzt")
			for z in _zuege:
				if z.richtung == s[1] and not _ruht(z) and fposmod((float(s[3]) - z.ort) * z.richtung, ganz()) < 14.0:
					frei = not _frei or _eng_frei(z, s[0].get_meta("eng"))
					if not frei:
						s[0].set_meta("halt_jetzt", true)
			s[0].setze(welt.verkehr._jahr >= 1990, frei, s[0].get_meta("blick"))
			continue
		for i in _zuege.size():
			var z: Zug = _zuege[i]
			if z.richtung != s[1] or _ruht(z):
				continue
			var weit: float = (float(s[3]) - z.ort) * z.richtung   # so weit ist das Signal noch vor der Lok
			if weit < -ABSTAND * z.wagen.size():
				continue
			if String(s[2]).ends_with("_fern"):
				if s[2] == "ein_fern" or not _beide:
					frei = not z.drueben and weit < 14.0 and not _gast_im_weg(z)
				else:
					frei = z.drueben and weit < 4.0 and z.halt < 2.5
			elif s[2] == "ein":
				frei = not z.gehalten and weit < 14.0 and not _gast_im_weg(z)
			else:
				frei = z.gehalten and weit < 4.0 and z.halt < 2.5
		if _gast_da() and gast.vor == s[1] and not gast.rueck and not gast.steht:   # auch fuer Max' Zug
			var g: Array = gast.auf_gleis()
			if fposmod((float(s[3]) - g[0]) * gast.vor, ganz()) < absf(g[1] - g[0]) + 14.0:
				frei = true
		s[0].setze(welt.verkehr._jahr >= 1990, frei, Vector2(0, s[1] if String(s[2]).ends_with("_fern") else -s[1]))   # dem Zug entgegen

var _belegt: Dictionary = {}   # Zeilen, in denen neben dem Gleis etwas steht

func _weiche_geht(m: float, n: int) -> bool:
	var halb: float = stand(n)
	if m - halb - WEICHE < kreis.anfang + 3.0 or m + halb + WEICHE > kreis.ende - 3.0:
		return false
	for y in range(int(floor(m - halb - WEICHE)), int(ceil(m + halb + WEICHE))):
		if welt.strassen.has(Vector2i(spalte, y)) and absf(y + 0.5 - m) < halb + 0.5 or not _reihe_geht(y):
			return false
	return true

# Ist in dieser Reihe neben dem grossen Gleis Platz fuer das zweite?
func _reihe_geht(y: int) -> bool:
	var k := Vector2i(spalte + 1, y)
	var strasse: bool = welt.strassen.has(Vector2i(spalte, y))
	if _belegt.has(y) or welt.schienen.has(k) or welt.boden.get(k, "gras") == "wasser" or not strasse and (welt.strassen.has(k) or welt.wege.has(k) or welt.radwege.has(k)):
		return false
	var li: int = welt.land_index_bei(k)
	if li >= 0 and (welt.land_fest(li) or str(welt.land[li][0]).begins_with("box_") or int(welt.land[li][2]) > 1):
		return false
	return true

func starte(w, k: Vector2i) -> void:
	welt = w
	bahnhof = k
	spalte = int(floor(k.x + GLEIS))
	_haus = welt._sprite(load("res://assets/gebaeude/alterbahnhof_1.png"), 4)
	_haus.position = welt.unten(k, 4)
	welt._sortier_hoch(_haus, 4 * welt.KACHEL_H / 2.0)
	welt._ebene.add_child(_haus)
	queue_redraw()

func _punkt(x: float, y: float) -> Vector2:
	return welt.iso(Vector2(x, y))

func _draw() -> void:
	if welt == null or kreis != null:   # den Kreis zeichnet Aussenring.gd samt dieser Geraden
		return
	var x: float = bahnhof.x + GLEIS
	var von: float = -welt.RAND - HINAUS
	var bis: float = welt.N + welt.RAND + HINAUS
	draw_colored_polygon(PackedVector2Array([_punkt(x - 0.36, von), _punkt(x + 0.36, von), _punkt(x + 0.36, bis), _punkt(x - 0.36, bis)]), Color(0.76, 0.70, 0.60))
	var y: float = von + 0.1
	while y < bis:   # Schwellen
		draw_line(_punkt(x - 0.28, y), _punkt(x + 0.28, y), Kiesbett.SCHWELLE_RAND, 5.4)
		draw_line(_punkt(x - 0.28, y), _punkt(x + 0.28, y), Kiesbett.SCHWELLE, 3.2)
		y += 0.27
	for s in [-0.17, 0.17]:   # Schienen
		draw_line(_punkt(x + s, von), _punkt(x + s, bis), Kiesbett.SCHIENE, 3.6, true)
		draw_line(_punkt(x + s, von) + Vector2(0, -1.5), _punkt(x + s, bis) + Vector2(0, -1.5), Kiesbett.SCHIENE_GLANZ, 1.6, true)
	if elektrisch or draht > 0.0:   # Masten und Fahrdraht
		var hoch: Vector2 = preload("res://scripts/Schienen.gd").HOCH
		if not elektrisch:
			von = lerpf(float(bahnhof.y), von, draht)
			bis = lerpf(float(bahnhof.y), bis, draht)
		draw_line(_punkt(x, von) + hoch, _punkt(x, bis) + hoch, Color(0.15, 0.15, 0.17), 2.0, true)
		y = von + 1.0
		while y < bis:
			var fuss := _punkt(x - 0.55, y)
			draw_line(fuss, fuss + hoch + Vector2(0, -8), Color(0.35, 0.37, 0.4), 4.0, true)
			draw_line(fuss + hoch, _punkt(x, y) + hoch, Color(0.35, 0.37, 0.4), 2.0, true)
			y += 3.0

# Alte Zuege mit Diesellok, mit Oberleitung der E-Triebwagen
func _neuer_zug(z: Zug) -> void:
	_wagen_weg(z)
	_zug_nr += 1
	if not hat_weiche():   # mit zwei Zuegen behaelt jeder seine Richtung
		z.richtung = -1 if _zug_nr % 2 == 1 else 1
	var folge: Array = ["zug_diesellok"]
	if not hat_weiche():
		z.gueter = _zug_nr % 3 == 0
	if elektrisch:
		folge = ["tw_kopf"]   # Schnellzug (Bogen V9): vorne und hinten ein Fuehrerstand, Wagen dazwischen
		if z.gueter:   # eigene Lok fuer Gueterzuege (Bogen V20)
			folge = ["zug_elok"]
	while folge.size() < wagen_zahl:
		folge.append("zug_gueter" if z.gueter else (("tw_ende" if folge.size() == wagen_zahl - 1 else "tw_mitte") if elektrisch else "zug_wagen_alt"))
	for i in folge.size():
		var s := Sprite2D.new()
		s.centered = false
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		welt._ebene.add_child(s)
		if folge[i] == "zug_diesellok":
			s.add_child(welt.rauchfahne())
		# der hintere Triebkopf schaut zurueck
		z.wagen.append([s, folge[i], folge[i] == "zug_elektro" and i == folge.size() - 1])
	z.ort = welt.N + welt.RAND + HINAUS if z.richtung < 0 else -welt.RAND - HINAUS
	z.gehalten = false
	z.geradeaus = false
	z.schon.clear()
	z.am_bahnhof = false
	if kreis != null:
		z.ort = kreis.ende if z.richtung < 0 else kreis.anfang
		z.kurve = load("res://scripts/RundZug.gd").new()
		z.kurve.welt = welt
		z.kurve.anzahl = folge.size()
		z.kurve.folge = folge
		z.kurve.elektrisch = elektrisch and not z.gueter   # E-Lok und Gueterwagen drehen sich mit (ZugBild.gd)
		add_child(z.kurve)

# Hier steht der erste Wagen, wenn der Zug im Bahnhof haelt
func _halteplatz(z: Zug) -> float:
	return (weiche if hat_weiche() else bahnhof.y + 2.0) + z.richtung * ABSTAND * (z.wagen.size() - 1) / 2.0

func _losfahren() -> void:
	if not hat_weiche():
		_zuege = [Zug.new()]
		_neuer_zug(_zuege[0])
		return
	_zuege = [Zug.new(), Zug.new()]   # Rechtsverkehr: der Zug nach oben nimmt das rechte Gleis
	for i in 2:
		var z: Zug = _zuege[i]
		z.richtung = 1 if i == 0 else -1
		z.neben = i == 1
		z.gueter = i == 1
		_neuer_zug(z)
		z.ort = _halteplatz(z)
		z.gehalten = true
	_dran = 0
	_zuege[0].halt = 3.0
	_zuege[1].halt = 3.0
	_beide = _darf_beide()
	for z in _zuege:
		z.steht = _beide

# Einmal herum: von vorn beginnen. Ist der Zug drueben gerade nicht im Bild, kommt dort ein anderer.
func _runde(z: Zug, vorher: float) -> void:
	var ganz: float = kreis.laenge + kreis.ende - kreis.anfang
	var weit: float = (kreis.anfang - z.ort) if z.richtung < 0 else (z.ort - kreis.ende)
	var weit_vor: float = (kreis.anfang - vorher) if z.richtung < 0 else (vorher - kreis.ende)
	if weit >= kreis.laenge:
		z.ort -= z.richtung * ganz
		z.drueben = false
		z.gehalten = false
		z.geradeaus = false
		z.schon.clear()
		z.am_bahnhof = false
	elif weit >= kreis.laenge / 2.0 and weit_vor < kreis.laenge / 2.0 and not elektrisch and not _gast_da():
		var bild: Rect2 = welt.get_viewport().get_visible_rect().grow(250.0)
		var im_bild := func(y: float) -> bool: return bild.has_point(welt.get_global_transform_with_canvas() * welt.iso(kreis.punkt(y)))
		if not im_bild.call(z.ort) and not im_bild.call(z.ort - z.richtung * ABSTAND * z.wagen.size()):
			_neuer_zug(z)
			z.ort = kreis.anfang - kreis.laenge / 2.0 if z.richtung < 0 else kreis.ende + kreis.laenge / 2.0

# In der Schraege ist eine Kachel auf dem Bildschirm laenger oder kuerzer: die Wagen ruecken nach, damit keine Luecke entsteht
func _mass(z: Zug) -> float:
	if kreis == null or not elektrisch or z.gueter:   # Diesellok und alte Wagen drehen sich wirklich mit (ZugBild.gd)
		return 1.0
	var d: Vector2 = _stelle(z, z.ort - z.richtung * 0.2) - _stelle(z, z.ort - z.richtung * 1.2)
	if d.length() < 0.01:
		return 1.0
	var hier: float = (welt.iso(d.normalized()) - welt.iso(Vector2.ZERO)).length()
	return clampf((welt.iso(Vector2(1, 0)) - welt.iso(Vector2.ZERO)).length() / maxf(1.0, hier), 0.75, 1.5)

# Der Zug biegt in den Schienenkreis ab. Dort fahren gezeichnete Wagen (sie koennen jede Richtung), danach geht es weiter.
func _ausflug_start(reihe: float) -> void:
	var zug: Zug = _zuege[0]
	var rp: Dictionary = welt.ring_pfad
	var n: int = zug.wagen.size()
	var pad: float = ABSTAND * (n - 1) + 1.9 + 4.0
	var xh: float = bahnhof.x + GLEIS
	var davor := Vector2(xh, reihe - zug.richtung * pad)
	var pfad: Array = [davor, Vector2(xh, reihe)]
	var abz: Array = rp["abz"]
	pfad.append_array(abz)
	var kreis: Array = rp["schleife"]
	var halt_idx: int = pfad.size() + int(rp["halt"])
	pfad.append_array(kreis)
	# nach der Runde bis zur zweiten Weiche, dort zurueck aufs grosse Gleis, weiter in derselben Fahrtrichtung
	for i in range(0, int(rp["rueck_i"]) + 1):
		pfad.append(kreis[i])
	var rueck: Array = rp["rueck"]
	pfad.append_array(rueck)
	var reihe2: float = float(rp["rueck_y"])
	var hinaus := Vector2(xh, reihe2 + zug.richtung * pad)
	pfad.append(Vector2(xh, reihe2))
	pfad.append(hinaus)
	var z = load("res://scripts/PendelZug.gd").new()
	z.welt = welt
	z.pfad = pfad
	z.anzahl = n
	z.elektrisch = elektrisch
	z.halt_idx = halt_idx
	z.anlauf = pad
	z.tempo = TEMPO * 0.55
	z.bahnhof = rp["bahnhof"]
	z.bahnhof_id = rp["id"]
	welt.add_child(z)
	welt.ring_zug.pause = true
	_ausflug = true
	_aus_y = hinaus.y
	_aus_richtung = zug.richtung
	for w in zug.wagen:
		w[0].visible = false
	z.fertig.connect(_ausflug_ende)

func _ausflug_ende() -> void:
	var zug: Zug = _zuege[0] if not _zuege.is_empty() else null
	_ausflug = false
	if welt.ring_zug != null and is_instance_valid(welt.ring_zug):
		welt.ring_zug.pause = false
	if zug == null:
		_warten = PAUSE
		return
	zug.ort = _aus_y   # weiter in derselben Fahrtrichtung
	var ziel: float = bahnhof.y + 2.0 + zug.richtung * ABSTAND * (zug.wagen.size() - 1) / 2.0
	zug.gehalten = (ziel - zug.ort) * zug.richtung <= 0.0   # der alte Bahnhof liegt noch voraus: dort halten

# Die Schranke geht so viele Sekunden vor dem Zug zu (Wunsch des Nutzers 30.12.2026, vorher knapp eine)
const VORLAUF_ZEIT := 4.5
const VORLAUF := 14.0   # weiter als so viele Kacheln muss man dafuer nie schauen

# So lange braucht der Zug noch bis zu einer Stelle, vor und nach dem Bahnhof faehrt er langsamer
func _dauer(z: Zug, v: int, weit: float) -> float:
	var t: float = maxf(z.halt, 0.0)
	var ziel: float = _halteplatz(z)
	var x := 0.0
	while x < weit and t < VORLAUF_ZEIT:
		var stueck: float = minf(0.5, weit - x)
		var f: float = clampf(0.25 + absf(z.ort + v * (x + stueck / 2.0) - ziel) / 7.0, 0.25, 1.0) if hat_weiche() or z.zurueck else 1.0
		t += stueck / (TEMPO * f)
		x += stueck
	return t

# So weit vor der Zugspitze muss die Schranke schon zu sein: hoechstens bis zum naechsten Halt oder bis zur Weiche, an der er abbiegt
func _vorlauf(z: Zug) -> float:
	if _ruht(z) or z.abzweig != null:
		return 0.0
	var v: int = -z.richtung if z.zurueck else z.richtung
	var weit: float = VORLAUF
	var ziele: Array = []
	if z.zurueck or not z.gehalten:
		ziele.append(_halteplatz(z))
	if not z.zurueck and not z.am_bahnhof and hat_weiche() and absf(weiche - bahnhof.y - 2.0) > 3.0:
		ziele.append(bahnhof.y + 2.0 + z.richtung * ABSTAND * (z.wagen.size() - 1) / 2.0)
	for y in ziele:
		var bis: float = (y - z.ort) * v
		if bis >= 0.0:
			weit = minf(weit, bis + 2.5)
	var ab: Variant = null if z.zurueck else _naechste_weiche(z)
	if ab != null:
		weit = minf(weit, (float(ab["y"]) - z.ort) * v + 1.0)
	if not z.zurueck:
		var h: Array = _naechster_halt(z)
		if not h.is_empty():
			weit = minf(weit, (h[1] - z.ort) * v + 2.5)
	return weit

# Wie zug_nah, aber irgendwo draussen im Kreis; y wie in Aussenring.punkt()
func nah_bei(y: float) -> bool:
	if _ausflug or kreis == null:
		return false
	if _gast_da():
		var g: Array = gast.auf_gleis()
		var lang: float = absf(g[1] - g[0])
		if fposmod((g[1] - y) * gast.vor + 1.5, ganz()) < lang + 3.0 or not gast.rueck and fposmod((y - g[1]) * gast.vor, ganz()) < VORLAUF_ZEIT * 2.4 + 2.0:
			return true
	for z in _zuege:
		if z.abzweig != null:
			continue
		if fposmod((z.ort - y) * z.richtung + 1.8, ganz()) < _lang(z) + 3.6:
			return true
		var weit: float = fposmod((y - z.ort) * z.richtung, ganz())
		var kurz: Array = _naechster_halt(z)   # haelt er vorher im Bahnhof, bleibt sie noch offen
		if not kurz.is_empty() and (kurz[1] - z.ort) * z.richtung + 2.5 < weit:
			continue
		if not _ruht(z) and weit < VORLAUF and not (_frei and _platz(z) < weit - 1.0) and maxf(z.halt, 0.0) + (weit - 1.0) / TEMPO < VORLAUF_ZEIT:
			return true
	return false

# Kommt gerade ein Zug an diese Kachel-Zeile? Dann warten die Fahrzeuge am Bahnuebergang
func zug_nah(zeile: int) -> bool:
	if _ausflug:
		return false
	if _gast_da():
		var g: Array = gast.auf_gleis()
		if fposmod((zeile + 3.0 - g[0] if gast.vor > 0 else g[0] - zeile + 2.0), ganz()) < absf(g[1] - g[0]) + (5.0 if gast.rueck else 2.5 + VORLAUF_ZEIT * 2.4):
			return true
	for i in _zuege.size():
		var z: Zug = _zuege[i]
		var da: Vector2 = _bereich(z)
		var rand: float = 1.2 if _ruht(z) else 2.5   # der wartende Zug haelt niemanden auf
		if zeile + 0.5 > da.x - rand and zeile + 0.5 < da.y + rand:
			return true
		var v: int = -z.richtung if z.zurueck else z.richtung
		var weit: float = fposmod((zeile + 0.5 - (da.y if v > 0 else da.x)) * v, ganz())
		if _frei and _platz(z) < weit - 1.0:   # er muss vorher noch warten
			continue
		if weit < _vorlauf(z) and _dauer(z, v, weit) < VORLAUF_ZEIT and not _rot(z, v, weit):   # steht er vor einem roten Signal, bleibt sie offen
			return true
	return false

# Dasselbe fuer einen Bahnuebergang auf Max' Gleis: sein Zug oder der grosse, der dorthin abbiegt
func eigen_nah(k: Vector2i) -> bool:
	if eigen == null or not is_instance_valid(eigen):
		return false
	if eigen._zug != null and is_instance_valid(eigen._zug) and eigen._zug.kreuz_nah(k):
		return true
	for z in _zuege:
		var a: Variant = z.abzweig
		if a == null and not z.zurueck and (not hat_weiche() or z == _zuege[_dran]):
			a = _naechste_weiche(z)
		if a == null:
			continue
		var t: float = _kreuz(a, k)
		if t < 0.0:
			continue
		var vorn: float = (z.ort - float(a["y"])) * z.richtung + 1.0
		var hinten: float = vorn - _lang(z) - 2.0
		if t > hinten - 1.2 and t < vorn + 1.2:
			return true
		var weit: float = hinten - t if z.zurueck else t - vorn
		if weit < 0.0 or z.abzweig != null and _rot(z, -z.richtung if z.zurueck else z.richtung, weit):
			continue
		if maxf(z.halt, 0.0) + weit / (TEMPO * 0.6) < VORLAUF_ZEIT:
			return true
	return false

# So weit nach der Weiche kreuzt der Abzweig diese Kachel (-1 = gar nicht)
var _kreuz_merk := {}
func _kreuz(a: Dictionary, k: Vector2i) -> float:
	if not is_same(_kreuz_merk.get("weg"), a["weg"]):
		_kreuz_merk = {"weg": a["weg"]}
	if not _kreuz_merk.has(k):
		var m := Vector2(k) + Vector2(0.5, 0.5)
		var nah := 0.7
		_kreuz_merk[k] = -1.0
		for i in (a["weg"] as Array).size() - 1:
			var p: Vector2 = Geometry2D.get_closest_point_to_segment(m, a["weg"][i], a["weg"][i + 1])
			if p.distance_to(m) < nah:
				nah = p.distance_to(m)
				_kreuz_merk[k] = float(a["summe"][i]) + (a["weg"][i] as Vector2).distance_to(p)
	return _kreuz_merk[k]

# ---- Max' eigener Zug auf dem grossen Gleis (Wunsch des Nutzers 30.12.2026) ----
# Er dreht eine ganze Runde, vor oder hinter dem grossen Zug, der in dieselbe Richtung faehrt. Solange bleibt der andere im Bahnhof.
func _gast_da() -> bool:
	return gast != null and is_instance_valid(gast)

# Ohne zweites Gleis gibt es nur einen grossen Zug. Faehrt er andersherum und Max' Zug wartet, kommt im Bahnhof die Lok
# ans andere Ende; nach der Runde von Max' Zug wieder zurueck.
var _nach_runde := false
var _schon_gedreht := false   # in diesem Halt
func _einer_dreht(z: Zug) -> void:
	if z.halt <= 0.0 or z.abzweig != null or z.zurueck or z.ort != _halteplatz(z):
		_schon_gedreht = false
		return
	if _schon_gedreht or eigen == null or not is_instance_valid(eigen):
		return
	if _vorgelassen and _nach_runde:
		_vorgelassen = false
	elif not _vorgelassen and eigen.will_hinaus() and z.richtung != eigen._zug.vor:
		_vorgelassen = true
	else:
		return
	_nach_runde = false
	_schon_gedreht = true
	z.richtung = -z.richtung
	z.ort = _halteplatz(z)
	z.halt = 3.0

# So lang ist der ganze Kreis
func ganz() -> float:
	return kreis.laenge + kreis.ende - kreis.anfang if kreis != null else 100000.0

func _lang(z: Zug) -> float:
	return ABSTAND * (z.wagen.size() - 1)

# 0 = noch warten, 1 = nur ein Stueck hinaus und zurueck, 2 = ganze Runde
func gast_start(g, runde: bool) -> int:
	if _beide or _ausflug or _gast_da() or _zuege.is_empty() or _durst > GEDULD or _zuege.any(func(z): return z.abzweig != null or z.zurueck):
		return 0
	var z: Zug = _zuege[_dran] if hat_weiche() else _zuege[0]
	if runde and z.richtung == g.vor:
		var e: float = fposmod((g.gast_y - (z.ort - z.richtung * _lang(z))) * g.vor, ganz())   # so weit ist die Weiche vor dem Ende des grossen Zugs
		return 2 if e > _lang(z) + 9.0 and e < ganz() - 6.0 else 0
	if runde:   # nie nur ein Stueck hinaus und zurueck, er wartet auf den Zug in seiner Richtung
		return 0
	var bis: float = g.gast_y + g.vor * (g._spanne + 2.0)
	return 1 if frei(Vector2(minf(g.gast_y, bis), maxf(g.gast_y, bis))) else 0

# Ist vor Max' Zug genug Platz?
func gast_frei(g) -> bool:
	if _zuege.is_empty():
		return true
	var z: Zug = _zuege[_dran] if hat_weiche() else _zuege[0]
	var spitze: float = g.auf_gleis()[1]
	for y in [z.ort, z.ort - z.richtung * _lang(z)]:
		if fposmod((y - spitze) * g.vor, ganz()) < 4.0:
			return false
	return true

# Steht Max' Zug gleich vor dem grossen?
func _gast_im_weg(z: Zug) -> bool:
	if not _gast_da():
		return false
	var g: Array = gast.auf_gleis()
	return fposmod((float(g[0] if z.richtung == gast.vor else g[1]) - z.ort) * z.richtung, ganz()) < 4.0

# Sortierhoehe auf dem grossen Gleis: vor dem Bahnhof und vor den Haeusern dahinter
func sortier(kachel: Vector2, ort: Vector2) -> float:
	var y: float = ort.y
	if absf(kachel.x - bahnhof.x - GLEIS) < 1.5 and kachel.y > bahnhof.y - 1.5 and kachel.y < bahnhof.y + 5.5:
		y = maxf(y, _haus.position.y + 1.0 + ort.y * 0.0001)
	y = welt.verkehr._vor_haeusern(kachel, ort.x, y)
	var neben: float = kachel.x - bahnhof.x - GLEIS
	return _hinter_bahnsteig(kachel.y, y, neben) if neben > -0.3 and neben < NEBEN + 0.3 else y

func _process(delta: float) -> void:
	if welt == null or welt.verkehr == null:
		return
	if _zuege.is_empty():
		_warten -= delta
		if _warten <= 0.0 and not _gast_da():
			_losfahren()
		return
	if _ausflug:
		return
	_signale_stellen()
	if _durst_dran != _dran or _beide or _zuege.size() < 2:
		_durst_dran = _dran
		_durst = 0.0
	else:
		_durst += delta
	if eigen != null and is_instance_valid(eigen) and not _zuege.any(func(z): return z.abzweig != null or not z.zurueck and _naechste_weiche(z) != null):
		eigen.platz_machen(false)
	if hat_weiche() and not _beide and not _gast_da() and not _vorgelassen and _durst < GEDULD and eigen != null and is_instance_valid(eigen) and eigen.will_hinaus():
		var d: Zug = _zuege[_dran]
		if d.richtung != eigen._zug.vor and d.halt > 0.0 and d.ort == _halteplatz(d) and d.abzweig == null and not d.zurueck:   # Max' Zug wartet: der andere faehrt zuerst
			_dran = 1 - _dran
			_zuege[_dran].halt = 3.0
			_vorgelassen = true
	if not hat_weiche() and kreis != null and not _gast_da():
		_einer_dreht(_zuege[0])
	if not welt.ring_pfad.is_empty() or kreis == null:
		pass
	else:
		_frei_pruefen(delta)
	var grenzen: Array = welt.verkehr._haeuser if not welt.verkehr._haeuser.is_empty() else welt.haus_grenzen()
	for i in _zuege.size():
		var z: Zug = _zuege[i]
		if not _ruht(z):
			_fahre(z, delta)
			if _ausflug:
				return
		_zeige(z, grenzen)
	if _beide and not _frei:
		_weiter_beide(delta)
	if kreis == null and _zuege.size() == 1:
		var z: Zug = _zuege[0]
		var weg: bool = z.ort < -welt.RAND - HINAUS - ABSTAND * 3 if z.richtung < 0 else z.ort > welt.N + welt.RAND + HINAUS + ABSTAND * 3
		if weg and not z.wagen.any(func(w): return w[0].visible):
			_alle_weg()
			_warten = PAUSE

# Ist in diesem y-Bereich (samt Abstand) kein Zug?
func frei(bereich: Vector2) -> bool:
	for z in _zuege:
		var da: Vector2 = _bereich(z)
		if da.y > bereich.x - 6.0 and da.x < bereich.y + 6.0:
			return false
	return true

# ---- Abbiegen auf Max' Gleis (Wunsch des Nutzers 29.12.2026) ----
func auf_eigenem_gleis() -> bool:
	return _zuege.any(func(z): return z.abzweig != null)

# So weit ist die Stelle y schon auf dem Abzweig (<= 0: noch auf dem grossen Gleis)
func _drin(z: Zug, y: float) -> float:
	return (y - float(z.abzweig["y"])) * z.richtung if z.abzweig != null else 0.0

# Punkt des Zugs an der Stelle y
func _stelle(z: Zug, y: float) -> Vector2:
	var t: float = _drin(z, y)
	if t <= 0.0:
		return kreis.punkt(y) + (kreis.quer(y) * spur(y) if z.neben else Vector2.ZERO) + Vector2((kreis.fern_versatz(y) if z.richtung == int(kreis.aussen) else 0.0), 0.0)
	var a: Dictionary = z.abzweig
	if t >= a["laenge"]:
		if a["durch"]:
			return kreis.punkt(float(a["y2"]) + (t - float(a["laenge"])) * z.richtung)
		return a["weg"][-1]
	var i: int = clampi((a["summe"] as Array).bsearch(t, false) - 1, 0, (a["weg"] as Array).size() - 2)
	return (a["weg"][i] as Vector2).lerp(a["weg"][i + 1], (t - float(a["summe"][i])) / maxf(0.001, float(a["summe"][i + 1]) - float(a["summe"][i])))

# y-Bereich, den der Zug auf dem grossen Gleis belegt; ganz auf Max' Gleis: nur die Weiche
func _bereich(z: Zug) -> Vector2:
	var a: float = z.ort
	var b: float = z.ort - z.richtung * ABSTAND * (z.wagen.size() - 1)
	if z.abzweig != null:
		if z.abzweig["durch"] and _drin(z, a) > z.abzweig["laenge"]:
			a = z.abzweig["y2"] + (_drin(z, a) - z.abzweig["laenge"]) * z.richtung
		elif _drin(z, a) > 0.0:
			a = z.abzweig["y"]
		if _drin(z, b) > 0.0:
			b = z.abzweig["y"]
	return Vector2(minf(a, b), maxf(a, b))

# Steht ein Signal auf Halt gleich vor dem Zug? v = Richtung, in die er sich gerade bewegt
func _rot(z: Zug, v: int, weg: float) -> bool:
	var spitze: float = z.ort if v == z.richtung else z.ort - z.richtung * ABSTAND * (z.wagen.size() - 1)
	var werk = eigen.map._stellwerk if eigen != null and is_instance_valid(eigen) else null
	for k in welt.signale:
		if welt.signale[k] and (werk == null or welt.schienen.has(k) or not werk.halt(k)):
			continue
		var y: float = k.y + 0.5
		if welt.schienen.has(k):
			if z.abzweig == null:
				continue
			var m := Vector2(k) + Vector2(0.5, 0.5)
			var nah := 0.64
			y = INF
			for i in z.abzweig["weg"].size():
				var d: float = (z.abzweig["weg"][i] as Vector2).distance_squared_to(m)
				if d < nah:
					nah = d
					y = z.abzweig["y"] + z.richtung * float(z.abzweig["summe"][i])
			if y == INF:
				continue
		else:
			if werk != null and not werk.gilt(k, -v if k.x == fern_spalte() and k.x != spalte else v):   # am Bahnhof hat jede Richtung ihr eigenes
				continue
			if k.x == fern_spalte() and k.x != spalte:   # am Gleis gegenueber
				y = kreis.fern_zu_y(y)
			elif k.x != spalte:
				continue
			if _drin(z, y) > 0.0:
				continue
		var weit: float = (y - spitze) * v - 1.7
		if weit >= 0.0 and weit <= weg:
			return true
	return false

# Kommt gleich eine Weiche, die zu Max' Gleis zeigt?
func _naechste_weiche(z: Zug) -> Variant:
	if eigen == null or not is_instance_valid(eigen) or kreis == null or _beide or _gast_da() or z.geradeaus:
		return null
	for a in eigen.wege:
		var weit: float = (float(a["y"]) - z.ort) * z.richtung
		if a["richtung"] == z.richtung and weit >= 0.0 and weit < 14.0 and not (z.neben and versatz(a["y"]) > 0.0):
			return a
	return null

# Auf Max' Gleis bis ans Ende, kurz halten, zurueck; oder ueber die zweite Weiche wieder hinaus
func _fahre_abzweig(z: Zug, delta: float) -> void:
	var a: Dictionary = z.abzweig
	if a["teilt"]:
		eigen.platz_machen(true)
	if not a in eigen.wege and not eigen.wege.any(func(e): return e["weg"] == a["weg"]):   # Max hat das Gleis inzwischen geaendert
		z.ort = float(a["y"]) - z.richtung * 0.1
		z.abzweig = null
		z.zurueck = true
		return
	var v: int = -z.richtung if z.zurueck else z.richtung
	var weg: float = TEMPO * 0.6 * delta
	var rest: float = float(a["laenge"]) - 0.95 - _drin(z, z.ort)
	if not a["durch"] and not z.zurueck:
		weg *= clampf(0.25 + rest / 4.0, 0.25, 1.0)
	if _rot(z, v, weg):
		return
	z.ort += v * weg
	if z.zurueck:
		if _drin(z, z.ort) <= -1.0:   # auch die Spitze der Lok ist wieder heraussen
			z.abzweig = null
	elif a["durch"]:
		if _drin(z, z.ort - z.richtung * (ABSTAND * (z.wagen.size() - 1) + 1.0)) >= a["laenge"]:
			z.ort = float(a["y2"]) + (_drin(z, z.ort) - float(a["laenge"])) * z.richtung
			z.abzweig = null
	elif _drin(z, z.ort) >= float(a["laenge"]) - 0.95:
		z.halt = HALT
		z.zurueck = true

# Rueckwaerts bis zum Halteplatz im Bahnhof, danach ist wieder alles wie sonst
func _schiebe_zurueck(z: Zug, delta: float) -> void:
	var v: int = -z.richtung
	var ziel: float = _halteplatz(z)
	var vorher: float = z.ort
	var weg: float = TEMPO * clampf(0.25 + absf(z.ort - ziel) / 7.0, 0.25, 1.0) * delta
	if _rot(z, v, weg):
		return
	z.ort += v * weg
	if (vorher - ziel) * (z.ort - ziel) <= 0.0:
		z.ort = ziel
		z.halt = HALT
		z.zurueck = false
		z.geradeaus = not hat_weiche()
		z.gehalten = true
		z.am_bahnhof = false
		if hat_weiche():
			_dran = 1 - _dran
			_zuege[_dran].halt = 3.0
	elif (z.ort - (kreis.ende if v > 0 else kreis.anfang)) * v >= kreis.laenge:   # einmal aussen herum
		z.ort -= v * (kreis.laenge + kreis.ende - kreis.anfang)

# Der naechste Park-and-ride vor dem Zug (Wunsch des Nutzers 30.12.2026): [Kennung, Stelle der Lok, wenn die Zugmitte am Bahnsteig steht]
const HALT_KURZ := 5.0

func _naechster_halt(z: Zug) -> Array:
	var best: Array = []
	for id in welt.gleis_halte:
		var h: Array = welt.gleis_halte[id]
		if not h[2] or id in z.schon:
			continue
		var y: float = h[0] + h[1] / 2.0
		if h[4]:
			y = kreis.fern_zu_y(y) + (0.0 if z.richtung < 0 else ganz())
		y += z.richtung * ABSTAND * (z.wagen.size() - 1) / 2.0
		if (y - z.ort) * z.richtung >= 0.0 and (best.is_empty() or (y - best[1]) * z.richtung < 0.0):
			best = [id, y]
	return best

# Am Park-and-ride faehrt der Zug hinter dem Dach des Bahnsteigs vorbei
func _hinter_bahnsteig(y: float, sortier: float, neben: float = 0.0, fern: bool = false) -> float:
	for id in welt.gleis_halte:
		var h: Array = welt.gleis_halte[id]
		if h[4] == fern and y > h[0] - 1.0 and y < h[0] + h[1] and welt._knoten.has(id):
			return minf(sortier, welt.tiefe_von(welt._knoten[id]) - 0.6 + (y - h[0]) * 0.03 + neben * 0.15)
	return sortier

func _fahre(z: Zug, delta: float) -> void:
	var vorher: float = z.ort
	if z.abzweig != null or z.zurueck:
		if z.halt > 0.0:
			z.halt -= delta
		elif z.abzweig != null:
			_fahre_abzweig(z, delta)
		else:
			_schiebe_zurueck(z, delta)
		return
	if _gast_im_weg(z):   # vor dem eigenen Zug stehen bleiben
		return
	if z.halt > 0.0:
		z.halt -= delta
		return
	var ziel: float = _halteplatz(z)
	var tempo: float = TEMPO
	if hat_weiche():   # vor und nach dem Bahnhof langsamer
		tempo *= clampf(0.25 + absf(z.ort - ziel) / 7.0, 0.25, 1.0)
	# liegt das zweite Gleis nicht vor dem Bahnhof, haelt der Zug auf dem Weg auch dort
	var bhf: float = bahnhof.y + 2.0 + z.richtung * ABSTAND * (z.wagen.size() - 1) / 2.0
	var dort: bool = hat_weiche() and absf(weiche - bahnhof.y - 2.0) > 3.0 and not z.am_bahnhof
	if dort and (bhf - z.ort) * z.richtung >= 0.0:
		tempo = minf(tempo, TEMPO * clampf(0.25 + absf(z.ort - bhf) / 7.0, 0.25, 1.0))
	var kurz: Array = _naechster_halt(z)
	if not kurz.is_empty():
		tempo = minf(tempo, TEMPO * clampf(0.25 + absf(kurz[1] - z.ort) / 7.0, 0.25, 1.0))
	if _frei or _beide:   # Abstand zum Zug davor
		var platz: float = _platz(z)
		if platz < 0.02:
			return
		tempo = minf(tempo, minf(TEMPO * clampf(platz / 6.0, 0.12, 1.0), platz / maxf(delta, 0.001)))
	if _frei:
		pass
	elif _beide and not z.drueben:   # gegenueber auf den anderen warten
		var bis_fern: float = (_fernplatz(z) - z.ort) * z.richtung
		tempo = minf(tempo, TEMPO * clampf(0.25 + absf(bis_fern) / 7.0, 0.25, 1.0))
		if bis_fern >= 0.0 and bis_fern <= tempo * delta:
			z.ort = _fernplatz(z)
			z.drueben = true
			z.steht = true
			return
	elif _beide:   # langsam wieder anfahren
		tempo = minf(tempo, TEMPO * clampf(0.25 + absf(_fernplatz(z) - z.ort) / 7.0, 0.25, 1.0))
	if _rot(z, z.richtung, tempo * delta):   # Max hat hier ein Signal auf Halt gestellt
		return
	var ab: Variant = _naechste_weiche(z)
	if ab != null:
		var bis: float = (float(ab["y"]) - z.ort) * z.richtung - 1.0   # so weit ist die Spitze der Lok noch weg
		tempo *= clampf(0.6 + bis / 14.0, 0.6, 1.0)
		if ab["teilt"] and not eigen.platz_machen(true) and bis < 1.5:
			return   # warten, bis Max' Zug Platz gemacht hat
		if bis <= tempo * delta:
			z.abzweig = ab
	z.ort += z.richtung * tempo * delta
	if not kurz.is_empty() and (z.ort - kurz[1]) * z.richtung >= 0.0:
		z.schon.append(kurz[0])
		z.ort = kurz[1]
		z.halt = HALT_KURZ
		return
	if dort and (vorher - bhf) * z.richtung < 0.0 and (z.ort - bhf) * z.richtung >= 0.0:
		z.am_bahnhof = true
		z.ort = bhf
		z.halt = HALT
		return
	# in der Mitte des Zugs am Bahnhof halten
	if not z.gehalten and (vorher - ziel) * (z.ort - ziel) <= 0.0:
		z.ort = ziel
		z.halt = HALT
		z.gehalten = true
		if _beide:
			z.steht = not _frei or not z.extra and not _darf_frei()
			return
		if hat_weiche() and not _gast_da():   # jetzt ist die Strecke frei, der andere faehrt los
			_vorgelassen = false if eigen == null or not is_instance_valid(eigen) or eigen._zug == null or not is_instance_valid(eigen._zug) or z.richtung != eigen._zug.vor else _vorgelassen
			_dran = 1 - _dran
			_zuege[_dran].halt = 3.0
			if _durst > GEDULD:   # er hat lange gewartet: jetzt faehrt er seine ganze Runde, auch wenn Max' Zug hinaus will
				_vorgelassen = true
			if _zuege.all(func(x): return x.abzweig == null and not x.zurueck and x.ort == _halteplatz(x)) and _darf_beide():
				_beide = true
				for x in _zuege:
					x.halt = 3.0
					x.steht = true   # _weiter_beide schickt sie los
					x.drueben = false
			return
	if kreis != null:
		_runde(z, vorher)
	# jeder zweite Zug biegt am Abzweig in den Schienenkreis ab, faehrt eine Runde und kommt zurueck
	if z.halt <= 0.0 and not welt.ring_pfad.is_empty() and z.richtung == int(welt.ring_pfad["richtung"]) and welt.ring_zug != null and is_instance_valid(welt.ring_zug):
		var reihe: float = float(welt.ring_pfad["row"])
		if vorher != z.ort and (vorher - reihe) * (z.ort - reihe) <= 0.0:
			_ausflug_start(reihe)

# Im Eisenbahntunnel der Hochalm sieht man keinen Waggon
func im_berg(p: Vector2) -> bool:
	return welt.hochalm != null and welt.Hochalm.im_tunnel(p)

func _zeige(z: Zug, grenzen: Array) -> void:
	var schritt: float = ABSTAND * _mass(z)
	for i in z.wagen.size():
		var y: float = z.ort - z.richtung * schritt * i
		var s: Sprite2D = z.wagen[i][0]
		var neben: float = spur(y) if z.neben else 0.0
		if kreis != null:
			var halb: float = z.richtung * 0.95 * schritt / ABSTAND
			var a := Vector2(spur(y + halb) if z.neben else 0.0, 0.0)
			var b := Vector2(spur(y - halb) if z.neben else 0.0, 0.0)
			var kurvig: bool = y < kreis.anfang + 1.0 or y > kreis.ende - 1.0 or absf(a.x - b.x) > 0.03 or z.abzweig != null and _drin(z, y + z.richtung) > 0.0
			z.kurve.zeige(i, kurvig)
			if s.modulate.a != z.blass:
				s.modulate.a = z.blass
				z.kurve._wagen[i].modulate.a = z.blass
			s.visible = not kurvig
			if kurvig:
				var vorn: Vector2 = _stelle(z, y + halb)
				var hinten: Vector2 = _stelle(z, y - halb)
				z.kurve.setze(i, vorn, hinten)
				var m: Vector2 = (vorn + hinten) / 2.0
				if absf(m.x - kreis._fern_x) < 1.5 and not welt.gleis_halte.is_empty():   # im Bahnhof gegenueber zwischen den Bahnsteigen
					var h: float = welt.iso(m).y
					z.kurve.tiefe(i, _hinter_bahnsteig(m.y, h, m.x - kreis._fern_x, true))
				if im_berg((vorn + hinten) / 2.0):
					z.kurve.zeige(i, false)
				continue
		s.visible = kreis != null or y > -welt.RAND - HINAUS + 0.8 and y < welt.N + welt.RAND + HINAUS - 0.8
		var blick: int = -z.richtung if z.wagen[i][2] else z.richtung
		s.texture = load(BILD % (String(z.wagen[i][1]) + ("_h" if blick < 0 else "_v")))
		s.flip_h = blick > 0
		var f: float = WAGEN_BREITE / s.texture.get_width()
		s.scale = Vector2(f, f)
		var kachel := Vector2(bahnhof.x + GLEIS + neben, y)
		var ort: Vector2 = welt.iso(kachel)
		var sortier: float = ort.y
		if y > bahnhof.y - 1.5 and y < bahnhof.y + 5.5:   # vor dem Bahnhof gezeichnet
			sortier = maxf(sortier, _haus.position.y + 1.0 + ort.y * 0.0001)
		welt.verkehr._haeuser = grenzen
		sortier = _hinter_bahnsteig(y, welt.verkehr._vor_haeusern(kachel, ort.x, sortier), neben)
		s.position = Vector2(ort.x, sortier)
		var tex: Vector2 = s.texture.get_size()
		s.offset = Vector2(-tex.x / 2.0, -tex.y + tex.x / 4.0 + (ort.y - sortier) / f)
		var rauch: Node2D = s.get_node_or_null("Rauch")
		if rauch != null:   # ueber dem Dach der Lok
			rauch.position = s.offset + Vector2(tex.x * 0.5, tex.y * 0.28)
