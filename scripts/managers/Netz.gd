extends Node
# Netzwerk-Anfragen an Supabase. Im Browser nimmt das Spiel die eingebaute fetch-Funktion des Browsers,
# weil Godots HTTPRequest dort bei Antworten ohne bekannte Laenge (z. B. Tabellen-Abfragen) einen leeren Inhalt
# liefert (18.12.2026 beobachtet: Profil kam mit Status 200, aber ohne Inhalt). Sonst (Windows, Android) HTTPRequest.
# Aufruf: var a: Dictionary = await Netz.anfrage(HTTPClient.METHOD_GET, url, headers, body)
# Antwort: {"ok": bool, "code": int, "text": String}; ok ist false, wenn gar keine Verbindung zustande kam.

signal _fertig

const METHODEN := {0: "GET", 1: "HEAD", 2: "POST", 3: "PUT", 4: "DELETE", 5: "OPTIONS", 8: "PATCH"}

var _js_bereit: bool = false
var _rueckrufe: Array = []   # JavaScript-Rueckrufe muessen festgehalten werden, sonst raeumt Godot sie ab

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # auch bei angehaltenem Spiel (anderes Geraet hat uebernommen)

func anfrage(methode: int, url: String, headers: PackedStringArray, body: String = "", sekunden: float = 30.0) -> Dictionary:
	if OS.has_feature("web"):
		return await _browser(methode, url, headers, body, sekunden)
	return await _godot(methode, url, headers, body, sekunden)

func _godot(methode: int, url: String, headers: PackedStringArray, body: String, sekunden: float) -> Dictionary:
	var http := HTTPRequest.new()
	http.timeout = sekunden
	add_child(http)
	if http.request(url, headers, methode, body) != OK:
		http.queue_free()
		return {"ok": false, "code": 0, "text": ""}
	var a: Array = await http.request_completed
	http.queue_free()
	return {"ok": int(a[0]) == HTTPRequest.RESULT_SUCCESS, "code": int(a[1]), "text": (a[3] as PackedByteArray).get_string_from_utf8()}

func _browser(methode: int, url: String, headers: PackedStringArray, body: String, sekunden: float) -> Dictionary:
	if not _js_bereit:
		JavaScriptBridge.eval("window._gtFetch = function(url, methode, kopf, body, ms, cb) { var o = {method: methode, headers: JSON.parse(kopf)}; if (body !== '') { o.body = body; } if (window.AbortSignal && AbortSignal.timeout) { o.signal = AbortSignal.timeout(ms); } fetch(url, o).then(function(r) { return r.text().then(function(t) { cb(r.status, t); }); }).catch(function(e) { cb(0, String(e)); }); };", true)
		_js_bereit = true
	var kopf := {}
	for h in headers:
		var i := h.find(":")
		if i > 0:
			kopf[h.substr(0, i).strip_edges()] = h.substr(i + 1).strip_edges()
	var stand := {"fertig": false, "code": 0, "text": ""}   # Dictionary wird als Verweis weitergereicht
	var rueck = JavaScriptBridge.create_callback(func(args: Array):
		stand["code"] = int(args[0])
		stand["text"] = str(args[1])
		stand["fertig"] = true
		_fertig.emit())
	_rueckrufe.append(rueck)
	JavaScriptBridge.get_interface("window")._gtFetch(url, METHODEN.get(methode, "GET"), JSON.stringify(kopf), body, int(sekunden * 1000.0), rueck)
	while not stand["fertig"]:
		await _fertig
	_rueckrufe.erase(rueck)
	return {"ok": int(stand["code"]) != 0, "code": int(stand["code"]), "text": String(stand["text"])}
