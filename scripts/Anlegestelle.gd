extends RefCounted
# Max' Anlegestelle am Fluss (ab 1990): Hier haelt das Ausflugsschiff. Mit Diesel macht es CO2,
# ab 2000 faehrt es auf Wunsch mit Solar. Vorbild: Solarschiff "Alstersonne", Hamburg 2000 (docs/klimawissen.md).

const TYP := "anlegestelle"
const PLATZ := "bauplatz_steg"
const SOLAR_AB := 2000
const SOLAR_PREIS := 8000.0   # einmalig
const FRACHT_AB := 2021       # erstes Frachtschiff mit Tausch-Akkus: "Alphenaar", Niederlande (docs/klimawissen.md)
const CO2 := 4.0              # t CO2 im Jahr mit Diesel
const KANU_WASSER := 50.0     # ab so viel Prozent sauberem Wasser paddeln Kanus

var map                       # BuildingMap
var faehrt := false           # das Schiff ist da (CO2 schon gerechnet)
var solar := false

func _init(karte = null) -> void:
	map = karte

func speichern() -> Dictionary:
	return {"faehrt": faehrt, "solar": solar}

func laden(d: Dictionary) -> void:
	faehrt = bool(d.get("faehrt", false))
	solar = bool(d.get("solar", false))

func steg() -> Dictionary:
	return map._owned_of_type(TYP)

func co2_spart() -> float:
	return CO2 if faehrt and solar else 0.0

func tick() -> void:
	var o: Dictionary = steg()
	if not o.is_empty() and not faehrt:
		faehrt = true
		solar = map._year() >= SOLAR_AB   # neue Schiffe gibt es ab dann gleich mit Solar
		if not solar:
			map._cut_co2(-CO2)
		if map._ki != null:
			map._ki.zeige("⛴️ Unser Ausflugsschiff fährt! " + ("Es tankt Sonne: kein Ruß, kein CO2." if solar else "Es hat aber noch einen Dieselmotor: %d t CO2 im Jahr. Ab %d gibt es Schiffe mit Solar." % [int(CO2), SOLAR_AB]))
	elif o.is_empty() and faehrt:   # abgerissen
		if not solar:
			map._cut_co2(CO2)
		faehrt = false
		solar = false
	if faehrt and not solar and map._year() >= SOLAR_AB and map._ki != null and not map._ki_gesagt.has("steg_solar"):
		map._ki_gesagt["steg_solar"] = true
		map._ki.zeige("☀️ In Hamburg fährt jetzt ein Schiff nur mit Sonnenstrom. Rüste unser Ausflugsschiff auch um: Tipp auf die Anlegestelle am Fluss.")
	if map._year() >= FRACHT_AB and map._ki != null and not map._ki_gesagt.has("fracht_akku"):
		map._ki_gesagt["fracht_akku"] = true
		map._ki.zeige("🔋 Schau auf den Fluss: Das neue Frachtschiff fährt mit Strom, ohne Rauch! Leere Akkus tauscht es im Hafen gegen volle. So eins fährt seit 2021 in den Niederlanden.")
	if map._welt.boote != null:
		map._welt.boote.setze(boote(), sperren(), o["kachel"] if not o.is_empty() else Vector2i(-99, -99))

func boote() -> Array:
	var j: int = map._year()
	var l: Array = ["boot_ruder"]
	if j < 2020 and map.kohle.in_betrieb():
		l.append("boot_kohle")
	elif j >= FRACHT_AB:   # Nachfolger ohne Rauch (Wunsch des Nutzers 24.12.2026), nur Schmuck
		l.append("boot_fracht")
	if j >= 1990 and map.klima.wert("wasser") >= KANU_WASSER:
		l.append("boot_kanu")
	if faehrt:
		l.append("boot_solar" if solar else "boot_ausflug")
		if j >= 2000:
			l.append("boot_tret")
		if j >= 2015:
			l.append("boot_faehre")
		if j >= 2020:
			l.append("boot_muell")
	return l

# Was im Fluss gebaut ist (Wasserkraft): da kommt kein Boot durch
func sperren() -> Array:
	return map.objs.filter(func(o): return map._ist_wehr(String(o["id"])) and o["type"] != "leer").map(func(o): return [o["kachel"], int(o["groesse"])])

func aktionen() -> void:
	if not faehrt:
		return
	if solar:
		map._info.text += "\n\n☀️ Das Ausflugsschiff fährt mit Sonnenstrom: kein Ruß, kein CO2."
		return
	map._info.text += "\n\n🛢️ Das Ausflugsschiff fährt mit Diesel: %d t CO2 im Jahr." % int(CO2)
	if map._year() < SOLAR_AB:
		map._info.text += "\n🔒 Ab %d kannst du es auf Solar umrüsten." % SOLAR_AB
		return
	if map._im_umbau(steg()):
		return
	map._add_action("☀️ Schiff auf Solar umrüsten: CO2 -%d t, dauert %s" % [int(CO2), map._tage_text(map._extra_tage(solar_preis()))], solar_preis(), umruesten)

func solar_preis() -> float:
	return roundf(SOLAR_PREIS * map.filt.preisfaktor())

func umruesten() -> void:
	if faehrt and not solar and map._year() >= SOLAR_AB:
		map._extra_start(steg(), solar_preis())

func umbau_fertig() -> String:
	solar = true
	map._cut_co2(CO2)
	tick()
	map._save_game.call_deferred()
	return "☀️ Das Ausflugsschiff fährt jetzt mit Sonnenstrom."
