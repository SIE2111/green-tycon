extends RefCounted
# Dinge in den Karten-Spielen drehen (Wunsch des Nutzers 23.12.2026): Doppeltipp dreht um 90 Grad, ein einzelner Tipp
# nimmt das Ding wie bisher weg. Zwei Ansichten entstehen durch Spiegeln; mit einem Bild <id>_hinten sind es vier.

const DOPPEL_MS := 400

var lage: Dictionary = {}    # Kachel -> 0..3
var _letzte = null           # zuletzt angetippte Kachel
var _zeit := 0
var _weg: Dictionary = {}    # Kachel -> wird gleich weggenommen

static func hinten(id: String) -> String:
	for ordner in ["spiele", "landschaft"]:
		var p := "res://assets/%s/%s_hinten.png" % [ordner, id]
		if ResourceLoader.exists(p):
			return p
	return ""

# true = erledigt (gedreht oder Wegnehmen vorgemerkt), false = leere Kachel, das Spiel stellt selbst etwas hin
func tipp(n: Node, k, da: bool, bild: String, weg: Callable) -> bool:
	var jetzt: int = Time.get_ticks_msec()
	var doppelt: bool = _letzte == k and jetzt - _zeit < DOPPEL_MS
	_letzte = k
	_zeit = -9999 if doppelt else jetzt
	if not da:
		lage.erase(k)
		return false
	if doppelt:
		_weg.erase(k)
		lage[k] = (int(lage.get(k, 0)) + 1) % (4 if hinten(bild) != "" else 2)
		return true
	var nr: int = jetzt
	_weg[k] = nr
	n.get_tree().create_timer((DOPPEL_MS + 30) / 1000.0).timeout.connect(func():
		if _weg.get(k, 0) == nr:
			_weg.erase(k)
			lage.erase(k)
			weg.call())
	return true

func leeren() -> void:
	lage = {}
	_weg = {}
	_letzte = null

func speichern() -> Array:
	return lage.keys().map(func(k): return [k.x, k.y, lage[k]])
