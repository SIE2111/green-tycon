extends Node
# Hintergrundmusik (Wunsch des Nutzers 29.12.2026): neun Stuecke, CC0 oder selbst gemacht, Quellen in docs/musik.md. Knopf „Musik“ oben, Stueck und
# Lautstaerke in den Einstellungen. Spricht K.I. oder Max, wird sie leiser. Haengt an der Karte und laeuft auch in den Raeumen.

const CFG := "user://einstellungen.cfg"
const STUECKE := [["ruhig", "Ruhig", 2], ["sprung", "Sprung ins Wasser", 1], ["klavier", "Lovely Piano Song", 1], ["froehlich", "Fröhlich", 3],
	["horizont", "Horizont", 1], ["jazz", "Jazz", 1], ["sterne", "Shining Stars", 1], ["elektro", "Elektro", 1], ["nostalgie", "Nostalgic Piano", 1]]   # Kennung, Name, wie oft hintereinander
const LAUT := [["Leise", -14.0], ["Mittel", -7.0], ["Laut", 0.0]]   # die Stuecke selbst haben -15 LUFS (tools/musik_laut.py)
const LEISER := -12.0    # waehrend jemand spricht
const PAUSE := 6.0       # Sekunden Stille zwischen zwei Stuecken
# Im Browser spielt ein <audio>-Element die MP3 aus web/musik (29.12.2026): Godot wuerde dort jedes Stueck beim Start ganz
# entpacken, dabei blieb das Spiel stehen. Neben dem Spiel laeuft sie so in einem eigenen Faden des Browsers.
const WEB := """window.gtMusik = window.gtMusik || (function () {
	var a = new Audio(), soll = false;
	a.preload = 'auto';
	function los() { if (soll && a.src) { var p = a.play(); if (p) p.catch(function () {}); } }
	['pointerdown', 'keydown', 'touchend'].forEach(function (e) { window.addEventListener(e, function () { if (soll && a.paused && !a.ended) los(); }, true); });
	return {
		spiele: function (url) { soll = true; if (a.dataset.url !== url) { a.dataset.url = url; a.src = url; } else { a.currentTime = 0; } los(); },
		halt: function () { soll = false; a.pause(); },
		weiter: function () { if (!soll) { soll = true; los(); } },
		laut: function (v) { a.volume = Math.max(0, Math.min(1, v)); },
		aus: function () { return !a.src || a.ended || a.error !== null; }
	};
})();"""

var an := true
var wahl := ""           # leer = abwechselnd
var laut := 1
var _jetzt := ""
var _mal := 0
var _warte := 1.5
var _sprechpruefung := 0.0
var _spricht := false
var _blende := 0.0       # 0 still, 1 voll
var _spieler := AudioStreamPlayer.new()
var _web = null          # gtMusik im Browser, sonst null
var _web_aus := true
var _web_db := 99.0
var _pausiert := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_spieler)
	if OS.has_feature("web"):
		JavaScriptBridge.eval(WEB, true)
		_web = JavaScriptBridge.get_interface("gtMusik")
	var c := ConfigFile.new()
	c.load(CFG)
	an = bool(c.get_value("musik", "an", true))
	laut = clampi(int(c.get_value("musik", "laut", 1)), 0, LAUT.size() - 1)
	wahl = String(c.get_value("musik", "stueck", ""))
	if not STUECKE.any(func(s): return s[0] == wahl):
		wahl = ""

func _merken() -> void:
	var c := ConfigFile.new()
	c.load(CFG)
	c.set_value("musik", "an", an)
	c.set_value("musik", "laut", laut)
	c.set_value("musik", "stueck", wahl)
	c.save(CFG)

func schalte(neu: bool) -> void:
	an = neu
	_warte = 0.0
	_merken()

func wahl_name() -> String:
	for s in STUECKE:
		if s[0] == wahl:
			return s[1]
	return "Abwechselnd"

func laut_name() -> String:
	return LAUT[laut][0]

# Aus der Liste gewaehlt (MusikFenster.gd), leer = abwechselnd; ist die Musik aus, geht sie damit an
func waehle(id: String) -> void:
	wahl = id
	if wahl != "" and wahl != _jetzt:
		_spieler.stop()
		_web_aus = true
		_mal = 0
	schalte(true)

func naechste_lautstaerke() -> void:
	laut = (laut + 1) % LAUT.size()
	schalte(true)

func _naechstes() -> void:
	var i := -1
	for n in STUECKE.size():
		if STUECKE[n][0] == _jetzt:
			i = n
	if _mal > 0 and i >= 0 and (wahl == "" or wahl == _jetzt):   # kurze Stuecke mehrmals ohne Pause
		_mal -= 1
	else:
		if wahl != "":
			_jetzt = wahl
		else:
			_jetzt = STUECKE[randi() % STUECKE.size()][0] if i < 0 else STUECKE[(i + 1) % STUECKE.size()][0]
		for s in STUECKE:
			if s[0] == _jetzt:
				_mal = int(s[2]) - 1
		if _web == null:
			_spieler.stream = load("res://assets/musik/%s.ogg" % _jetzt)
		_blende = 0.0
	if _web != null:
		_web.spiele("musik/%s.mp3" % _jetzt)
		_web_aus = false
	else:
		_spieler.play()
	_warte = 0.1 if _mal > 0 else PAUSE

func _pause(ja: bool) -> void:
	if ja == _pausiert:
		return
	_pausiert = ja
	if _web == null:
		_spieler.stream_paused = ja
	elif ja:
		_web.halt()
	elif not _web_aus:
		_web.weiter()

func _process(delta: float) -> void:
	_sprechpruefung -= delta
	if _sprechpruefung <= 0.0:
		_sprechpruefung = 0.25
		_spricht = DisplayServer.tts_is_speaking()
		if _web != null and not _web_aus:
			_web_aus = bool(_web.aus())
	if not an:
		_blende = maxf(0.0, _blende - delta * 2.5)
		if _blende <= 0.0:
			_pause(true)
	else:
		_pause(false)
		_blende = minf(1.0, _blende + delta * 0.8)
		if _web_aus if _web != null else not _spieler.playing:
			_warte -= delta
			if _warte <= 0.0:
				_naechstes()
	var ziel: float = LAUT[laut][1] + (LEISER if _spricht else 0.0)
	var db: float = linear_to_db(maxf(_blende, 0.0001)) + ziel
	if _web != null:
		db = db if _blende < 1.0 else move_toward(_web_db, db, delta * 30.0)
		if absf(db - _web_db) > 0.05:   # nur wenn sich etwas aendert
			_web_db = db
			_web.laut(db_to_linear(db))
		return
	_spieler.volume_db = db if _blende < 1.0 else move_toward(_spieler.volume_db, db, delta * 30.0)

# In der Tasche oder hinter einem anderen Fenster ist es still (am Computer spielt sie weiter)
func _notification(was: int) -> void:
	if was == NOTIFICATION_APPLICATION_PAUSED or (was == NOTIFICATION_APPLICATION_FOCUS_OUT and OS.has_feature("web")):
		_pause(true)
		set_process(false)
	elif was == NOTIFICATION_APPLICATION_RESUMED or was == NOTIFICATION_APPLICATION_FOCUS_IN:
		set_process(true)
