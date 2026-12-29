extends Node

## Echte K.I.-Anbindung über die Supabase Edge Function "ki-dialogue"
## (nutzt serverseitig OpenAI gpt-4o-mini, kein API-Key im Client).
## Erfordert einen eingeloggten Nutzer (NetworkManager.access_token gesetzt) --
## solange Phase 2 (Login) nicht durchlaufen wurde, wird ask_ki() übersprungen.

# Immer dasselbe Projekt wie die Anmeldung. Quelltext der Funktion: supabase/functions/ki-dialogue
const EDGE_FUNCTION_URL = NetworkManager.SUPABASE_URL + "/functions/v1/ki-dialogue"

# Die Funktion ist auf dem Server nicht installiert: bis dahin verlaesst keine Frage das Geraet (Datenschutz, 29.12.2026).
# Vor dem Einschalten docs/recht/datenschutz_*.txt ergaenzen (OpenAI, USA).
const AN := false

signal ki_reply_received(reply_text: String)

func ask_ki(context: Dictionary, event_prompt: String, callback: Callable = Callable()) -> void:
	if not AN:
		return
	if NetworkManager.access_token == "":
		print("KIManager: kein eingeloggter Nutzer, ask_ki() übersprungen.")
		return

	var http := HTTPRequest.new()
	http.timeout = 15.0
	add_child(http)
	http.request_completed.connect(_on_response.bind(http, callback))

	var headers = [
		"Content-Type: application/json",
		"apikey: " + NetworkManager.SUPABASE_ANON_KEY
	]
	var body = JSON.stringify({"context": context, "prompt": event_prompt, "sitzung": NetworkManager.access_token})
	http.request(EDGE_FUNCTION_URL, headers, HTTPClient.METHOD_POST, body)

func _on_response(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray, http_node: HTTPRequest, callback: Callable) -> void:
	http_node.queue_free()
	if response_code != 200:
		print("KI-Fehler (", response_code, "): ", body.get_string_from_utf8())
		return

	var json = JSON.parse_string(body.get_string_from_utf8())
	if json is Dictionary and json.has("reply"):
		var reply: String = json["reply"]
		ki_reply_received.emit(reply)
		if callback.is_valid():
			callback.call(reply)
