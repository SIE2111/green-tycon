extends Node
# Eigene Signale (Wunsch des Nutzers 29.12.2026: selbst setzen und von Hand stellen, sie kosten etwas).
# welt.signale: Kachel mit Gleis -> true (Fahrt) oder false (Halt). Bei Halt bleibt jeder Zug davor stehen, egal woher er
# kommt: der eigene (PendelZug.gd) und auch die grossen Zuege (Bahn.gd). Antippen stellt es um.

const DANEBEN := 0.62      # so weit neben dem Gleis steht der Mast, in Kacheln
const VON_SELBST := "🔴 Dieses Signal stellt sich selbst. Sobald das große Gleis frei ist, wird es grün und dein Zug fährt."
const WEICHE_ZU := "🔴 Dieses Signal bleibt rot, weil deine Weiche auf geradeaus steht. Tippe auf die Weiche und stell sie um."
const VOR := 0.7           # so weit davor haelt der Zug

var welt
var map
var _da: Dictionary = {}   # Kachel -> Bahnsignal
var _t := 0.0

func _process(delta: float) -> void:
	_t += delta
	if _t >= 0.5:
		zeigen()

# Signale am Modernen Bahnhof und am Park-and-ride: je Gleis eines, in Fahrtrichtung am Ende vom Bahnsteig und rechts vom Gleis
# (Wunsch des Nutzers 1.1.2027). Kachel -> [Richtung auf der Karte (-1 nach oben, 1 nach unten), Fuss]. Nur Zuege dieser Richtung halten davor.
var steige: Dictionary = {}
var weiche_rot: Dictionary = {}   # Bahnsteig-Signale, hinter denen gerade die Weiche belegt ist (Bahn._signale_stellen)

func _steige_messen() -> void:
	steige.clear()
	if welt.bahn == null or welt.bahn.kreis == null:
		return
	for id in welt.gleis_halte:
		var h: Array = welt.gleis_halte[id]
		var sp: int = welt.bahn.fern_spalte() if h[4] else welt.bahn.spalte
		if not h[2] or sp < -900:
			continue
		var links: float = welt.bahn.kreis._fern_x if h[4] else welt.bahn.bahnhof.x + welt.bahn.GLEIS
		if h[4] and h[3] and int(h[5]) < sp:
			links -= welt.bahn.NEBEN
		var rechts: float = links + (welt.bahn.NEBEN if h[3] else 0.0)
		var kies: Array = welt.bahnhof_kies.get(id, [0, 0, float(h[0]), float(h[0] + h[1])])
		var neu: Array = []
		for r in [-1, 1]:
			var y: float = float(kies[2]) - 0.35 if r < 0 else float(kies[3]) + 0.35
			for i in 3:   # nicht mitten auf der Strasse
				if welt.strassen.has(Vector2i(sp, floori(y))):
					y += r
			var k := Vector2i(sp, floori(y))
			neu.append(k)
			steige[k] = [r, Vector2(rechts + DANEBEN if r < 0 else links - DANEBEN, y)]
		var merk: String = "signal3_" + String(id)   # die Kacheln von zuletzt: Wird der Bahnsteig laenger, ziehen sie mit
		var alt: Array = map._ki_gesagt.get(merk, [])
		if alt == neu:
			continue
		for i in 2:
			if alt.is_empty() or welt.signale.has(alt[i]):   # was Max weggenommen hat, bleibt weg
				var an: bool = true if alt.is_empty() else welt.signale[alt[i]]
				if not alt.is_empty():
					welt.signale.erase(alt[i])
				if not welt.strassen.has(neu[i]):
					welt.signale[neu[i]] = an
		if alt.is_empty() and map._ki_gesagt.has("signal2_" + String(id)):   # bis heute standen sie am Ende des Hauses, mitten zwischen den Gleisen
			for a in [[h[0] - 1, -1], [h[0] + h[1], 1]]:
				for i in 4:
					var k := Vector2i(sp, a[0] + a[1] * i)
					if welt.signale.has(k) and not neu.has(k):
						welt.signale.erase(k)
						break
		map._ki_gesagt[merk] = neu
		welt.speichern.call_deferred()

# Gilt dieses Signal fuer einen Zug, der auf der Karte in diese Richtung faehrt?
func gilt(k: Vector2i, r: int) -> bool:
	return not steige.has(k) or r == 0 or int(steige[k][0]) == r

# Alle Signale so hinstellen, wie sie in welt.signale stehen; ohne Gleis verschwindet auch das Signal
func zeigen() -> void:
	_t = 0.0
	if welt == null or welt.verkehr == null:
		return
	_steige_messen()
	if map._schienenzug != null and is_instance_valid(map._schienenzug):
		map._schienenzug.signal_suchen()
		# Das Signal vor der Weiche steht nie auf "immer Halt": Sonst wartet ein grosser Zug auf Max' Gleis fuer immer davor
		# und alle Zuege stehen (Meldung des Nutzers 1.1.2027)
		var vor: Vector2i = map._schienenzug.signal_k
		if not welt.signale.get(vor, true):
			welt.signale[vor] = true
	# Nie hier loeschen: Beim Laden steht das grosse Gleis noch nicht, sonst waeren alle Signale dort weg (Meldung des Nutzers
	# 1.1.2027). Ein Signal ohne Gleis sieht man nur nicht; wer eigene Schienen wegnimmt, nimmt es mit (TileWorld.male).
	for k in _da.keys():
		if not welt.signale.has(k) or not _gleis(k):
			_da[k].queue_free()
			_da.erase(k)
	for k in welt.signale:
		if not _gleis(k):
			continue
		if not _da.has(k):
			var neu = load("res://scripts/Bahnsignal.gd").new()
			welt._ebene.add_child(neu)
			_da[k] = neu
		var s = _da[k]
		s.position = welt.iso(_fuss(k))
		s.setze(welt.verkehr._jahr >= 1990, not halt(k), _blick(k))
	_weichen_zeigen()

# Zeigt dieses Signal Halt? An der Weiche stellen sie sich selbst (Wunsch des Nutzers 30.12.2026): Das auf Max' Gleis ist rot,
# bis sein Zug hinausdarf; eines am grossen Gleis ist rot, solange sein Zug auf der Weiche ist. false in welt.signale = immer Halt.
const NAH := 10.0
func halt(k: Vector2i) -> bool:
	if not welt.signale.get(k, true) or weiche_rot.has(k):
		return true
	var s = map._schienenzug
	if s == null or not is_instance_valid(s):
		return false
	if k == s.signal_k:
		return not s.signal_frei()
	return _gross(k) and s.auf_weiche() and absf(k.y + 0.5 - s._zug.gast_y) <= NAH

# Tafel und Schienen der Weichen zum grossen Gleis (Weichen.gd)
var weichen = null
func _weichen_zeigen() -> void:
	if welt.bahn == null or map._schienenzug == null or not is_instance_valid(map._schienenzug):
		return
	if weichen == null or not is_instance_valid(weichen):
		weichen = load("res://scripts/Weichen.gd").new()
		weichen.welt = welt
		welt.bahn.add_child(weichen)
	weichen.setze(welt.schienen.keys().filter(func(k): return map._schienenzug._weiche(k) != Vector2i.ZERO), map._schienenzug.weiche_offen())

func _gleis(k: Vector2i) -> bool:
	return welt.schienen.has(k) or _gross(k)

func _gross(k: Vector2i) -> bool:
	return welt.bahn != null and (k.x == welt.bahn.spalte or k.x == welt.bahn.fern_spalte()) and not welt.schienen.has(k)

# Das Signal schaut das Gleis entlang, dem Zug entgegen; es gilt fuer beide Richtungen, zu sehen ist immer die Seite mit den Lampen
func _blick(k: Vector2i) -> Vector2:
	if steige.has(k):
		return Vector2(0, -int(steige[k][0]))
	var n: Array = [] if _gross(k) else welt._schienen_bild.anschluesse(k)
	var r := Vector2(0, 1) if n.is_empty() else Vector2(n[0]).normalized()
	return -r if r.x + r.y < -0.01 else r

func _fuss(k: Vector2i) -> Vector2:
	if steige.has(k):
		return steige[k][1]
	if _gross(k):
		var x: float = welt.bahn.bahnhof.x + welt.bahn.GLEIS if k.x == welt.bahn.spalte else welt.bahn.kreis._fern_x   # gegenueber
		return Vector2(x - DANEBEN, k.y + 0.5)
	var n: Array = welt._schienen_bild.anschluesse(k)
	var r := Vector2(0, 1) if n.is_empty() else Vector2(n[0]).normalized()
	var q := r.orthogonal()
	# hinter das Gleis, damit der Zug das Signal nicht verdeckt und das Signal nicht den Zug
	if q.x + q.y > 0.0:
		q = -q
	return Vector2(k) + Vector2(0.5, 0.5) + q * DANEBEN

# "" = hier darf ein Signal stehen, sonst warum nicht
func sperre(k: Vector2i) -> String:
	if not _gleis(k):
		return "Ein Signal steht am Gleis: Tippe auf Schienen."
	if welt.strassen.has(k):
		return "Hier fahren Autos übers Gleis. Setz das Signal ein Feld davor."
	if _gross(k) and (welt.bahn.im_weg(k + Vector2i(1, 0)) or welt.boden.get(k, "gras") == "wasser"):
		return "Am Ausweichgleis stehen schon Signale, die stellen sich selbst." if welt.bahn.im_weg(k + Vector2i(1, 0)) else "Auf der Brücke ist kein Platz für ein Signal."
	if welt.schienen.has(k) and welt._schienen_bild.anschluesse(k).size() > 2:
		return "Das ist eine Weiche. Setz das Signal ein Feld davor."
	return ""

# Welches Signal steht an dieser Stelle der Karte (Pixel der Welt)? Der ganze Mast zaehlt.
func unter(p: Vector2) -> Vector2i:
	for k in _da:
		if Rect2(_da[k].position + Vector2(-26, -122), Vector2(52, 132)).has_point(p):
			return k
	return Vector2i(-9999, -9999)

func stellen(k: Vector2i) -> void:
	if k == map._schienenzug.signal_k:
		map._show_toast(VON_SELBST if map._schienenzug.weiche_offen() else WEICHE_ZU)
		return
	welt.signale[k] = not welt.signale[k]
	zeigen()
	welt.speichern()
	map._show_toast("🟢 Signal auf Fahrt: Der Zug darf weiter." if welt.signale[k] else "🔴 Signal auf Halt: Der Zug bleibt davor stehen.")
