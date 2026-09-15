# Phase 4 — K.I.-Anbindung über Supabase Edge Function (Green Tycoon)

Diese Datei ersetzt den KIManager.gd-Stub aus Phase 3 durch die echte
Anbindung an die bereits deployte Supabase Edge Function `ki-dialogue`
(nutzt OpenAI gpt-4o-mini serverseitig, kein API-Key im Client).

WICHTIG: Diese Version erfordert einen eingeloggten Nutzer
(NetworkManager.access_token muss gesetzt sein). Falls Phase 2
(Login-Screen) noch nicht umgesetzt ist, kompiliert das Skript zwar,
aber ask_ki() liefert dann Fehler "401 Unauthorized", bis ein echter
Login stattgefunden hat. Das ist normal und kein Bug.

---

## KIManager.gd (ersetzt den bestehenden Stub)

Datei: `scripts/managers/KIManager.gd`
Bleibt als Autoload `KIManager` registriert (bestehenden Eintrag NICHT
neu anlegen, nur den Dateiinhalt ersetzen).

```gdscript
extends Node

const EDGE_FUNCTION_URL = "https://zxvhlughktfdepnmrirj.supabase.co/functions/v1/ki-dialogue"

signal ki_reply_received(reply_text: String)

func ask_ki(context: Dictionary, event_prompt: String) -> void:
	if NetworkManager.access_token == "":
		print("KIManager: kein eingeloggter Nutzer, ask_ki() übersprungen.")
		return

	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_response.bind(http))

	var headers = [
		"Content-Type: application/json",
		"apikey: " + NetworkManager.SUPABASE_ANON_KEY,
		"Authorization: Bearer " + NetworkManager.access_token
	]
	var body = JSON.stringify({"context": context, "prompt": event_prompt})
	http.request(EDGE_FUNCTION_URL, headers, HTTPClient.METHOD_POST, body)

func _on_response(result, response_code, headers, body, http_node: HTTPRequest) -> void:
	http_node.queue_free()
	if response_code != 200:
		print("KI-Fehler (", response_code, "): ", body.get_string_from_utf8())
		return
	var json = JSON.parse_string(body.get_string_from_utf8())
	if json and json.has("reply"):
		emit_signal("ki_reply_received", json["reply"])
```

---

## Voraussetzung (falls noch nicht geschehen)

Im Supabase-Dashboard → Projekt green-tycoon → Edge Functions → Secrets:
`OPENAI_API_KEY` muss gesetzt sein, sonst antwortet die Edge Function
mit Fehler 500 "OPENAI_API_KEY not configured".

Außerdem: Projekt darf nicht pausiert sein (war zwischenzeitlich pausiert
worden — ggf. im Dashboard reaktivieren, falls noch nicht geschehen).
