extends RefCounted
# Wasserkraftwerk in der Schlucht ausbauen (Wunsch des Nutzers 1.1.2027): zwei Stufen mit staerkerem Generator.
# Max bezahlt den Einbau, die Stadt zahlt ihm dafuer jeden Monat Geld fuer den Strom, der dazukommt.
# Stand: _ki_gesagt["turbine"] = [Stufe, Resttage des Einbaus oder 0]

const STUFEN := [
	{"name": "Stärkerer Generator", "ab": 1990, "preis": 60000.0, "tage": 90.0, "co2": 8.0, "strom": 4.0, "monat": 900.0,
		"text": "Ein neues Laufrad und ein stärkerer Generator holen mehr Strom aus demselben Wasser."},
	{"name": "Zweite Turbine mit Generator", "ab": 2000, "preis": 120000.0, "tage": 120.0, "co2": 8.0, "strom": 4.0, "monat": 1800.0,
		"text": "Eine zweite Turbine mit eigenem Generator: Brauchen am Abend viele Strom, laufen beide."},
]

var map

func _init(m) -> void:
	map = m

func _stand() -> Array:
	return map._ki_gesagt.get("turbine", [0, 0.0])

func stufe() -> int:
	return int(_stand()[0])

func rest() -> float:
	return float(_stand()[1])

func _summe(was: String) -> float:
	var n := 0.0
	for i in stufe():
		n += float(STUFEN[i][was])
	return n

func strom() -> float:
	return _summe("strom")

func co2() -> float:
	return _summe("co2")

func geld_monat() -> float:
	return _summe("monat") * map.gewinn_faktor() * preis_mal() if stufe() > 0 else 0.0

func titel() -> String:
	return "⚡ " + map.tr("Wasserkraftwerk") + ": " + map.tr(STUFEN[stufe()]["name"])

# Fuer Tagesplan und AI-Coins: [Titel, Rest, Ganz]
func arbeiten() -> Array:
	return [[titel(), rest(), float(STUFEN[stufe()]["tage"])]] if rest() > 0.0 else []

func gleich_fertig() -> void:
	map._ki_gesagt["turbine"] = [stufe(), 0.0005]

func ort() -> Vector2:   # Kachel beim Krafthaus
	var h = map._welt.hochalm
	return map._welt.kachel_genau(h.schlucht_ort(h.damm.HAUS + Vector2(-60, 24))) if h != null and h.damm != null else Vector2.ZERO

func vor(tage: float) -> void:
	if rest() <= 0.0:
		return
	var r: float = rest() - tage
	if r > 0.0 or map._plan_mode or map._spiel_an():
		map._ki_gesagt["turbine"] = [stufe(), maxf(r, 0.0005)]
		return
	var s: Dictionary = STUFEN[stufe()]
	map._ki_gesagt["turbine"] = [stufe() + 1, 0.0]
	map.auftraege.stadt._werk_weniger(float(s["co2"]), "kraftwerk")
	zeigen()
	map._show_toast("⚡ " + map.tr("Fertig: %s. Die Stadt zahlt dir dafür %s € jeden Monat.") % [map.tr(s["name"]), map.projekte.punkte(float(s["monat"]) * map.gewinn_faktor())])
	map._save_game.call_deferred()

# Groesseres Haus in der Schlucht, sobald es Bilder gibt (Staumauer.gd)
func zeigen() -> void:
	var h = map._welt.hochalm if map._welt != null else null
	if h != null and h.damm != null:
		h.damm.setze_ausbau(stufe())

# Text und Knopf im Fenster vom Kraftwerk
func info(knoepfe: Array) -> String:
	var t := ""
	if stufe() > 0:
		t += "\n" + map.tr("🔧 Ausbau %d von %d. Die Stadt zahlt dir %s € jeden Monat für den Strom dazu.") % [stufe(), STUFEN.size(), map.projekte.punkte(geld_monat())]
	if stufe() > 0 and preis_satz() != "":
		t += "\n" + preis_satz()
	if stufe() > 0 and kann_reden():
		knoepfe.append(knopf())
	if stufe() >= STUFEN.size():
		return t
	var s: Dictionary = STUFEN[stufe()]
	if rest() > 0.0:
		return t + "\n" + map.tr("👷 %s wird eingebaut. Noch %s.") % [map.tr(s["name"]), map._tage_text(rest())]
	if map._year() < int(s["ab"]):
		return t + "\n" + map.tr("🔒 Nächster Ausbau ab %d: %s.") % [int(s["ab"]), map.tr(s["name"])]
	knoepfe.append(["🔧 " + map.tr("Ausbauen: %s (%s €)") % [map.tr(s["name"]), map.projekte.punkte(s["preis"])], kaufen])
	return t

func kaufen() -> void:
	var s: Dictionary = STUFEN[stufe()]
	var preis: float = s["preis"]
	map._info_zu()
	if not map._money_ok(preis):
		map._geld_fehlt(preis)
		return
	var text: String = map.tr(s["text"]) + "\n" + map.tr("➕ %d t CO2 weniger im Jahr, %d %% mehr sauberer Strom, dazu %s € jeden Monat für dich. Der Einbau dauert %d Tage.") % [int(s["co2"]), int(s["strom"]), map.projekte.punkte(float(s["monat"]) * map.gewinn_faktor()), int(s["tage"])]
	map._confirm_buy(text, "%s €" % map.projekte.punkte(preis), func():
		if rest() > 0.0 or not map._pay(preis):
			return
		map._ki_gesagt["turbine"] = [stufe(), float(s["tage"])]
		map._show_toast("👷 Die Handwerker sind unterwegs zum Wasserkraftwerk.")
		map._update_tasks_panel()
		map._save_game(), "Kraftwerk ausbauen?", "🔧 Ja, ausbauen")

# ---- Strompreis beim Buergermeister verhandeln (Wunsch des Nutzers 1.1.2027) ----
# Gilt fuer alle Wasserkraftwerke: im Fluss und in der Schlucht. Einmal je Jahrzehnt, er wird nur besser oder bleibt.
const WASSER := ["kleinwasser", "flusskraft"]
const SAETZE := {
	"luft": ["🤝 „Mein Strom macht keinen Rauch. Alle in der Stadt atmen besser.“", 0.10, "Gute Luft wünschen sich wirklich alle. Einverstanden, ab jetzt %d %% mehr."],
	"nacht": ["🤝 „Der Fluss fließt Tag und Nacht, auch wenn keine Sonne scheint.“", 0.05, "Stimmt, darauf kann sich die Stadt verlassen. Sagen wir %d %% mehr."],
	"geld": ["🤝 „Ich will einfach mehr Geld!“", 0.0, "Das wollen alle, Max. Der Preis bleibt, wie er ist."],
}

func preis_mal() -> float:
	return float(map._ki_gesagt.get("strompreis", [1.0, 0])[0])

func _jahrzehnt() -> int:
	return map._year() / 10 * 10

func hat_wasserkraft() -> bool:
	return stufe() > 0 or map.objs.any(func(o): return o["type"] in WASSER and o["owner"] == "player")

func kann_reden() -> bool:
	return hat_wasserkraft() and int(map._ki_gesagt.get("strompreis", [1.0, 0])[1]) != _jahrzehnt()

func _mehr() -> int:
	return roundi((preis_mal() - 1.0) * 100.0)

func preis_satz() -> String:
	var t := ""
	if _mehr() > 0:
		t = map.tr("🤝 Ausgemacht: Die Stadt zahlt %d %% mehr für deinen Strom.") % _mehr()
	if not kann_reden() and hat_wasserkraft() and _jahrzehnt() < 2030:
		t += (" " if t != "" else "") + map.tr("Ab %d kannst du wieder über den Preis reden.") % (_jahrzehnt() + 10)
	return t

func knopf() -> Array:
	return ["🏛️ Strompreis beim Bürgermeister verhandeln", func(): map._info_zu(); map._hinein(["rathaus"])]

# Eintrag im Rathaus
func eintraege() -> Array:
	if not kann_reden():
		return []
	return [{"label": "⚡ Über den Strompreis reden", "intro": "Die Stadt kauft den Strom aus deinen Wasserkraftwerken. Warum soll sie mehr dafür zahlen? Du hast einen Versuch.",
		"list_cb": func():
			if not kann_reden():
				return []
			var l: Array = []
			for c in SAETZE:
				l.append([c, SAETZE[c][0], true])
			l.shuffle()
			return l,
		"buy_cb": func(c): return reden(String(c))}]

func reden(c: String) -> String:
	if not kann_reden():
		return preis_satz()
	var mehr: float = SAETZE[c][1]
	map._ki_gesagt["strompreis"] = [preis_mal() + mehr, _jahrzehnt()]
	if map.dash != null:
		map.dash.update_dashboard_ui()
	map._save_game.call_deferred()
	return map.tr(SAETZE[c][2]) % roundi(mehr * 100.0) if mehr > 0.0 else map.tr(SAETZE[c][2])
