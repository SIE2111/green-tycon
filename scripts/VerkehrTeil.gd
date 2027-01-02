extends Node2D
# Ein Fussgaenger, Radfahrer, Auto, Bus oder Lastwagen. Autos sehen je nach Baujahr anders aus.
# Bilder: assets/verkehr/<id>_v.png (faehrt nach rechts unten) und _h.png (nach rechts oben), fuer links
# wird gespiegelt. Gibt es fuer eine Art noch kein Bild, wird sie aus einfachen Formen gezeichnet.

const GROESSE := 1.5   # alles etwas groesser, damit man es gut sieht

const FAHRZEUGE := ["auto", "bus", "laster", "einsatz"]
const BILD_PFAD := "res://assets/verkehr/%s.png"
# id -> [Art, Baujahr von, bis, Breite in Pixeln (Menschen und Raeder: Hoehe), Haeufigkeit, Lackfarben]
const BILDER := {
	"auto_klein_alt": ["auto", 1900, 1998, 46.0, 4, 3], "auto_limousine_alt": ["auto", 1900, 1998, 52.0, 4, 3],
	"auto_kombi_alt": ["auto", 1900, 1998, 53.0, 2, 1], "lieferwagen_alt": ["auto", 1900, 1998, 54.0, 1, 1],
	"auto_klein": ["auto", 1998, 2100, 46.0, 4, 3], "auto_kombi": ["auto", 1998, 2100, 53.0, 3, 1],
	"auto_van": ["auto", 1998, 2100, 54.0, 3, 3], "lieferwagen": ["auto", 1998, 2100, 58.0, 1, 1],
	"eauto_klein": ["eauto", 2000, 2100, 45.0, 4, 3], "eauto_limousine": ["eauto", 2000, 2100, 53.0, 3, 1],
	"eauto_lieferwagen": ["eauto", 2000, 2100, 57.0, 1, 1], "eauto_solar": ["eauto", 2028, 2100, 46.0, 4, 1],
	"muellwagen": ["auto", 1900, 2100, 72.0, 1, 1],
	"laster_pritsche": ["laster", 1900, 2005, 80.0, 1, 1], "laster_koffer_alt": ["laster", 1900, 2005, 80.0, 1, 1],
	"laster": ["laster", 2005, 2100, 86.0, 1, 1], "elaster": ["elaster", 2022, 2100, 86.0, 1, 1],
	"sattel_80": ["laster", 1900, 1990, 124.0, 1, 1], "sattel_90": ["laster", 1990, 2000, 124.0, 1, 1],
	"sattel_00": ["laster", 2000, 2012, 124.0, 1, 1], "sattel_10": ["laster", 2012, 2025, 124.0, 1, 1],
	"sattel_20": ["laster", 2020, 2035, 124.0, 1, 1], "sattel_e20": ["elaster", 2022, 2035, 124.0, 1, 1],
	"sattel_h30": ["laster", 2030, 2100, 124.0, 1, 1], "sattel_e30": ["elaster", 2032, 2100, 124.0, 1, 1],
	# Bogen V17 und V18, Art = Dienst (Einsatz.gd)
	"einsatz_feuer_alt": ["feuer", 1900, 2000, 82.0, 1, 1], "einsatz_tank": ["tank", 1900, 2100, 82.0, 1, 1],
	"einsatz_polizei_alt": ["polizei", 1900, 2000, 52.0, 1, 1], "einsatz_rettung_alt": ["rettung", 1900, 2000, 60.0, 1, 1],
	"einsatz_feuer": ["feuer", 2000, 2020, 86.0, 1, 1], "einsatz_feuer_e": ["feuer", 2020, 2100, 86.0, 1, 1],
	"einsatz_polizei": ["polizei", 2000, 2100, 54.0, 1, 1], "einsatz_rettung": ["rettung", 2000, 2100, 66.0, 1, 1],
	"liefer_rad": ["liefer_rad", 1900, 2100, 124.0, 1, 1], "liefer_auto": ["liefer_auto", 1900, 2100, 124.0, 1, 1], "liefer_auto_leer": ["liefer_auto_leer", 1900, 2100, 124.0, 1, 1],   # Max' Transporter, Bogen V23
	"bus_alt": ["bus", 1900, 2000, 88.0, 1, 1], "bus": ["bus", 2000, 2010, 90.0, 1, 1], "ebus": ["bus", 2010, 2100, 90.0, 1, 1],
	"mensch_arbeiter": ["mensch", 1900, 2000, 36.0, 3, 1], "mensch_einkauf": ["mensch", 1900, 2100, 35.0, 2, 1],
	"mensch_schulkind": ["mensch", 1900, 2100, 28.0, 2, 1], "mensch_opa": ["mensch", 1900, 2100, 34.0, 2, 1],
	"mensch_eiskind": ["mensch", 1900, 2100, 28.0, 1, 1], "mensch_eisfrau": ["mensch", 1900, 2100, 35.0, 1, 1],   # Bogen V19
	"mensch_maedchen": ["mensch", 1900, 2100, 28.0, 1, 1], "mensch_junge": ["mensch", 1900, 2100, 28.0, 1, 1],
	"mensch_kitakind_1": ["mensch", 9999, 9999, 23.0, 1, 1], "mensch_kitakind_2": ["mensch", 9999, 9999, 23.0, 1, 1],   # nie allein unterwegs, nur beim Kindergarten
	"mensch_buero": ["mensch", 1900, 2100, 36.0, 2, 1], "mensch_studentin": ["mensch", 1900, 2100, 35.0, 2, 1],
	"mensch_kinderwagen": ["mensch", 1900, 2100, 35.0, 1, 1], "mensch_hund": ["mensch", 1900, 2100, 36.0, 1, 1],
	"mensch_jogger": ["mensch", 2000, 2100, 35.0, 2, 1], "mensch_jute": ["mensch", 2000, 2100, 36.0, 2, 1],
	"mensch_rollstuhl": ["mensch", 2000, 2100, 30.0, 1, 1], "mensch_gaertner": ["mensch", 2000, 2100, 35.0, 1, 1],
	"demo_1": ["demo", 1900, 2100, 52.0, 1, 1], "demo_2": ["demo", 1900, 2100, 52.0, 1, 1],
	"demo_3": ["demo", 1900, 2100, 52.0, 1, 1], "demo_4": ["demo", 1900, 2100, 52.0, 1, 1],
	"eis_alt": ["eis", 1900, 2000, 50.0, 1, 1], "eis_rad": ["eis", 2000, 2100, 50.0, 1, 1],   # Eisverkaeufer, Bogen V19
	# Bogen R2: Boten und Zusteller, Art = Erfindung. Ohne Bild faehrt ein normales Rad mit gemalter Kiste
	"kurier_rad": ["kurierrad", 2022, 2100, 40.0, 1, 1], "kurier_botin": ["kurierrad", 2022, 2100, 40.0, 1, 1],
	"kurier_essen": ["thermobox", 2022, 2100, 40.0, 1, 1], "kurier_paket": ["paketrad", 2022, 2100, 44.0, 1, 1],
	"rad_mann": ["rad", 1900, 2100, 40.0, 2, 1], "rad_frau": ["rad", 1900, 2100, 40.0, 2, 1],
	"rad_kind": ["rad", 1990, 2100, 33.0, 1, 1], "rad_lasten": ["rad", 2005, 2100, 40.0, 2, 1],
}

var bild_v: Texture2D = null
var bild_h: Texture2D = null
var bild_mass := 0.0
var sitz_bild: Texture2D = null   # auf der Bank (docs/sitzende_bogen.md); ohne Bild setzt sich niemand
var lieg_bild: Texture2D = null   # auf der Liege (docs/leute_bogen.md)
var liegt := false
var lieg_mass := 24.0
var bank = null              # Verkehr._baenke: dorthin geht er oder dort sitzt er
var pfad: Array = []         # Spaziergang durch einen Garten: Punkte auf der Karte (Verkehr._spazieren)
var warten := 0.0
var hub_garten := 0.0
var garten := ""             # id des Gartens
var bank_weg: Array = []     # Kacheln, die noch vor ihm liegen
var sitzt := 0.0             # Sekunden, die er noch sitzen bleibt
var ansichten := {"_vorn": null, "_hinten": null}
var rollt := false   # Rollstuhl: kein Wippen

var art := "mensch"
var kurier := ""   # "kurierrad", "thermobox" oder "paketrad": Bote oder Zusteller mit Kiste am Rad
var eigenes_bild := false   # gemalter Bote (Bogen R2): dann keine Kiste dazumalen
var lieferung := ""   # "rad" oder "auto": Max' Transporter mit seinem Namen darauf
var steht := 0.0     # so lange wartet das Fahrzeug schon
var draengt := 0.0   # nach langem Warten kurz ohne Ruecksicht weiter, sonst koennten sich alle blockieren
var leer := false     # abgeladen, auf dem Rueckweg (nur der Autotransporter sieht dann anders aus)
var baujahr := 1980
var von := Vector2i.ZERO
var nach := Vector2i.ZERO
var anteil := 0.0
var gang := 1.0               # Tempolimit: mal so schnell wie sonst (Verkehr._tempo)
var tempo := 0.4              # Kacheln pro Sekunde
var richtung := Vector2(1, 0) # in Kachel-Koordinaten
var spur := Vector2.INF
var heck := Vector2.INF      # Fahrzeuge: das Heck laeuft dem Bug nach (Verkehr._nachlauf)
var gemalt := Vector4.INF   # so wurde er zuletzt gezeichnet (Verkehr._setze_ort)
var blick := Vector2.ZERO     # wohin das Fahrzeug gerade zeigt, auch mitten in der Kurve
var hoehe := 0.0              # Versatz nach oben (Bruecke)
var schritt := 0.0
var farbe := Color.WHITE
var haar := Color(0.3, 0.2, 0.1)
var elektro := false
var dienst := ""              # nur Einsatzfahrzeuge: feuer, tank, polizei, rettung
var blaulicht := false
var halte: Array = []         # [Strassenkachel, Sekunden, Blaulicht], danach heim in die Station
var halt_ort: Array = []
# nur Lastwagen
var tor := Vector2i.ZERO      # nur Demonstranten: hier vor dem Werk gehen sie auf und ab
var fahrt: Array = []         # Strassenkacheln bis zum Werk, danach wieder hinaus
var rueckfahrt: Array = []
var halt := Vector2i(-99, -99)   # nur Busse: hier am Bussteig bleibt er stehen
var takt := 0.0               # nur Busse: so lange faehrt er noch durch die Stadt
var pause := 0.0              # steht gerade am Werk
var bringt := true            # true = bringt Material, false = holt fertige Ware
var fertig := false
# nur Autos auf Parkplaetzen (Parken.gd)
var parkt := false            # Motor aus
var ziel_park := Vector2i(-9999, -9999)   # Strassenkachel vor der Einfahrt, zu der es faehrt
var pfad_park: Array = []
var ort_park := Vector2.ZERO
var bucht := Vector3i.ZERO
var kommt := false
var rueck := 0

const KLEIDUNG := [Color(0.75, 0.22, 0.2), Color(0.2, 0.4, 0.7), Color(0.25, 0.55, 0.3), Color(0.85, 0.65, 0.15), Color(0.5, 0.3, 0.55), Color(0.35, 0.35, 0.4), Color(0.9, 0.5, 0.2)]
const HAARE := [Color(0.2, 0.13, 0.08), Color(0.45, 0.28, 0.12), Color(0.85, 0.7, 0.35), Color(0.55, 0.55, 0.55), Color(0.1, 0.08, 0.07)]
const LACK_ALT := [Color(0.62, 0.25, 0.18), Color(0.35, 0.42, 0.30), Color(0.72, 0.62, 0.40), Color(0.30, 0.36, 0.50), Color(0.55, 0.53, 0.50), Color(0.80, 0.45, 0.15)]
const LACK_NEU := [Color(0.82, 0.84, 0.86), Color(0.16, 0.17, 0.2), Color(0.66, 0.1, 0.12), Color(0.14, 0.32, 0.66), Color(0.55, 0.58, 0.62), Color(0.93, 0.93, 0.93)]
const LACK_E := [Color(0.25, 0.68, 0.42), Color(0.35, 0.75, 0.82), Color(0.94, 0.95, 0.94), Color(0.55, 0.78, 0.3)]

# Saubere Autos (Wunsch des Nutzers 29.12.2026): ab 2000 jedes Jahr mehr, ab SAUBER_AB nur noch, Busse genauso
const SAUBER_AB := 2010

# Zu alt fuer die Strasse? Ab SAUBER_AB verschwindet jeder Verbrenner gleich, Laster duerfen noch laenger
func veraltet(jahr: int) -> bool:
	return jahr - int(baujahr) > (10 if art == "auto" and jahr >= 2000 else 14) or jahr >= SAUBER_AB and art in ["auto", "bus"] and not elektro

# Max' Transporter hat abgeladen. Der Autotransporter ohne Bild "liefer_auto_leer" verschwindet nach dem Abladen,
# statt beladen zurueckzufahren; mit dem Bild (Bogen V23b) faehrt er sichtbar leer heim
func leer_faehrt() -> void:
	if lieferung != "auto":
		return
	leer = true
	if not ResourceLoader.exists(BILD_PFAD % "liefer_auto_leer_v"):
		rueckfahrt = []
		fahrt = []
		return
	_waehle_bild()
	queue_redraw()

func richte_ein(neue_art: String, jahr: int) -> void:
	art = neue_art
	baujahr = jahr - randi() % 8
	if kurier != "":   # Boten gibt es erst ab 2022, sonst blieben sie Strichfiguren
		baujahr = jahr
	farbe = KLEIDUNG[randi() % KLEIDUNG.size()]
	haar = HAARE[randi() % HAARE.size()]
	match art:
		"mensch":
			tempo = randf_range(0.22, 0.36)
		"demo":
			tempo = randf_range(0.14, 0.2)
		"eis":
			baujahr = jahr
			tempo = 0.38
		"rad":
			tempo = randf_range(0.6, 0.8)
		"auto":
			tempo = randf_range(1.0, 1.4)
			elektro = jahr >= SAUBER_AB or jahr >= 2000 and randf() < lerpf(0.15, 0.9, (jahr - 2000) / float(SAUBER_AB - 2000))
			if elektro:
				baujahr = maxi(baujahr, 2000)
			var lack: Array = LACK_E if elektro else (LACK_ALT if baujahr < 1998 else LACK_NEU)
			farbe = lack[randi() % lack.size()]
		"laster":
			tempo = randf_range(0.75, 0.9)
			elektro = baujahr >= 2022 and randf() < clampf((baujahr - 2020) / 15.0, 0.15, 1.0)
			farbe = Color(0.35, 0.7, 0.45) if elektro else [Color(0.2, 0.36, 0.55), Color(0.62, 0.22, 0.16), Color(0.3, 0.42, 0.28)][randi() % 3]
		"einsatz":
			baujahr = jahr
			elektro = jahr >= 2020 and dienst == "feuer"
			farbe = {"polizei": Color(0.25, 0.55, 0.32) if jahr < 2000 else Color(0.2, 0.4, 0.75), "rettung": Color(0.93, 0.9, 0.78)}.get(dienst, Color(0.8, 0.13, 0.1))
		"bus":
			tempo = randf_range(0.7, 0.9)
			elektro = jahr >= SAUBER_AB
			if elektro:
				baujahr = maxi(baujahr, SAUBER_AB)
			farbe = Color(0.25, 0.68, 0.42) if elektro else (Color(0.82, 0.62, 0.16) if baujahr < 2000 else Color(0.82, 0.2, 0.18))
	_waehle_bild()
	queue_redraw()

# Eine bestimmte Figur (Treffpunkte.gd)
var figur_id := ""
func figur(id: String) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	art = "mensch"
	figur_id = id
	tempo = randf_range(0.2, 0.32)
	bild_mass = float(BILDER[id][3])
	if ResourceLoader.exists(BILD_PFAD % (id + "_v")):
		bild_v = load(BILD_PFAD % (id + "_v"))
		bild_h = load(BILD_PFAD % (id + "_h"))

# Laenge in Kacheln, fuer den Abstand zum Vordermann
func laenge() -> float:
	return bild_mass / 64.0 * 0.68 if bild_v != null else (0.51 if art == "auto" else 0.96)

func _waehle_bild() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	bild_v = null
	var gruppe: String = "e" + art if art in ["auto", "laster"] and elektro else art
	if art == "einsatz":
		gruppe = "feuer" if dienst == "tank" and not ResourceLoader.exists(BILD_PFAD % "einsatz_tank_v") else dienst
	if lieferung != "" and ResourceLoader.exists(BILD_PFAD % ("liefer_%s_v" % lieferung)):
		gruppe = "liefer_" + lieferung
	if leer and ResourceLoader.exists(BILD_PFAD % "liefer_auto_leer_v"):
		gruppe = "liefer_auto_leer"
	eigenes_bild = kurier != "" and BILDER.keys().any(func(i): return BILDER[i][0] == kurier and ResourceLoader.exists(BILD_PFAD % (i + "_v")))
	if eigenes_bild:
		gruppe = kurier
	var wahl: Array = []
	for id in BILDER:
		var b: Array = BILDER[id]
		if kurier != "" and not eigenes_bild and (id == "rad_kind" or (id == "rad_lasten") != (kurier == "paketrad")):
			continue
		if (b[0] == gruppe or id == "muellwagen" and gruppe == "eauto") and baujahr >= int(b[1]) and baujahr < int(b[2]) and ResourceLoader.exists(BILD_PFAD % (id + "_v")):
			for i in int(b[4]) * (1 if id == "muellwagen" else 3):
				wahl.append(id)
	if wahl.is_empty():
		return
	var name_id: String = wahl[randi() % wahl.size()]
	bild_mass = float(BILDER[name_id][3]) * (1.2 if art in FAHRZEUGE else 1.0)
	rollt = name_id == "mensch_rollstuhl"
	if name_id == "mensch_jogger":
		tempo = randf_range(0.5, 0.6)
	sitz_bild = load(BILD_PFAD % (name_id + "_sitzt")) if ResourceLoader.exists(BILD_PFAD % (name_id + "_sitzt")) else null
	lieg_bild = load(BILD_PFAD % (name_id + "_liegt")) if ResourceLoader.exists(BILD_PFAD % (name_id + "_liegt")) else null
	var lack: int = randi() % int(BILDER[name_id][5])
	if lack > 0:
		name_id += "_f%d" % lack
	bild_v = load(BILD_PFAD % (name_id + "_v"))
	bild_h = load(BILD_PFAD % (name_id + "_h"))
	for a in ansichten:   # von vorn und von hinten, falls gemalt (docs/verkehr_ansichten.md)
		ansichten[a] = load(BILD_PFAD % (name_id + a)) if ResourceLoader.exists(BILD_PFAD % (name_id + a)) else null

# Rauch nur bei alten Verbrennern. Vor 1990 ohne Katalysator ist er dicker und dunkler
func _auspuff(l: float) -> void:
	if not raucht():
		return
	var alt: bool = baujahr < 1990
	var heck: Vector2 = _iso(-richtung * (l / 2.0 + 0.04)) + Vector2(0, hoehe - 7.0)
	for i in 3:
		var p: float = fmod(schritt * 1.6 + i / 3.0, 1.0)
		var ort: Vector2 = heck - _iso(richtung) * p * 0.3 + Vector2(0, -p * 20.0)
		draw_circle(ort, 3.0 + p * (8.0 if alt else 5.0), Color(0.32, 0.31, 0.3, (0.55 if alt else 0.32) * (1.0 - p)))

# Wer steht oder sitzt, bewegt sich trotzdem ein wenig: atmet und wiegt sich (Wunsch des Nutzers 29.12.2026)
var _schritt_alt := -1.0
const Schatten = preload("res://scripts/Schatten.gd")

func raucht() -> bool:
	return not parkt and not elektro and baujahr < 2000

func _wiegen(staerke: float) -> Array:   # [Drehung, Streckung]
	var u: float = Time.get_ticks_msec() / 1000.0 + get_instance_id() % 97
	return [sin(u * 1.7) * staerke, 1.0 + sin(u * 2.9) * staerke * 0.6]

func _zeichne_bild() -> void:
	if sitzt > 0.0 and liegt and lieg_bild != null:
		var lb: float = lieg_mass * lieg_bild.get_width() / lieg_bild.get_height()
		draw_set_transform(Vector2(0, hoehe), 0.0, Vector2(1.0, _wiegen(0.02)[1]))   # atmet ruhig
		draw_texture_rect(lieg_bild, Rect2(-lb / 2.0, -lieg_mass, lb, lieg_mass), false)
		return
	if sitzt > 0.0 and sitz_bild != null:
		var h: float = bild_mass * 0.8
		var b: float = h * sitz_bild.get_width() / sitz_bild.get_height()
		var ruhig: Array = _wiegen(0.03)
		var um: bool = bank != null and is_instance_valid(bank.bild) and bank.bild is Sprite2D and bank.bild.flip_h   # Bank gespiegelt am Weg
		draw_set_transform(Vector2(0, hoehe), ruhig[0], Vector2(-1.0 if um else 1.0, ruhig[1]))
		draw_texture_rect(sitz_bild, Rect2(-b / 2.0, -h, b, h), false)
		return
	var fahrzeug: bool = art in FAHRZEUGE
	if fahrzeug and blick != Vector2.ZERO:
		richtung = blick
	var v: Vector2 = _iso(richtung)
	var zeigt: Vector2 = richtung
	var t: Texture2D = bild_v if v.y > 0.0 else bild_h
	var steil: bool = fahrzeug and absf(v.y) > absf(v.x) * STEIL   # gerade auf den Betrachter zu oder von ihm weg
	if steil and ansichten["_vorn" if v.y > 0.0 else "_hinten"] == null and (von.x == nach.x or von.y == nach.y):
		# Nur kurz in einer Kurve und kein Bild von vorn: das schraege Bild bleibt, statt eines gezeichneten Kastens
		steil = false
		v.x = (-1.0 if v.x < 0.0 else 1.0) * absf(v.y) / 0.9
		zeigt = Vector2(v.x / 64.0 + v.y / 32.0, v.y / 32.0 - v.x / 64.0).normalized()
	if fahrzeug and not steil:   # ganz quer gibt es kein Bild: in der Kurve bleibt es immer leicht schraeg, sonst wird es platt (2.1.2027)
		if absf(v.y) > absf(v.x) * 0.04:
			_neigung = signf(v.y)
		if absf(v.y) < absf(v.x) * QUER:
			v.y = _neigung * absf(v.x) * QUER
			zeigt = Vector2(v.x / 64.0 + v.y / 32.0, v.y / 32.0 - v.x / 64.0).normalized()
			t = bild_v if v.y > 0.0 else bild_h
	var faktor: float = bild_mass / float(t.get_width() if fahrzeug else t.get_height())
	var g: Vector2 = t.get_size() * faktor
	draw_set_transform(Vector2(0, hoehe), 0.0, Vector2(1.0, 0.5))
	if steil:   # von vorn oder hinten: runder Schatten unter den Raedern
		draw_set_transform(Vector2(0, hoehe + g.x * 0.12), 0.0, Vector2(1.0, 0.45))
		draw_circle(Vector2.ZERO, g.x * (0.24 if art == "auto" else 0.2), Color(0, 0, 0, 0.3))
	elif fahrzeug:   # weicher Schatten in Raute-Form, laengs zur Fahrt
		draw_set_transform(Vector2(0, hoehe), 0.0, Vector2.ONE)
		var quer := Vector2(-zeigt.y, zeigt.x)
		var l: float = g.x / 64.0 * 0.68
		var b: float = g.x / 64.0 * 0.34
		Schatten.raute(self, t, Vector2(0, hoehe), _iso(zeigt * l), _iso(quer * b), 0.3)
	else:
		Schatten.rund(self, t, Vector2(0, hoehe), g.x * 0.36, 0.28)
	var wippen: float = absf(sin(schritt * 7.0)) * 1.2 if art == "mensch" and not rollt else 0.0
	# Fahrzeuge stehen mit der Mitte auf dem Punkt, Figuren mit den Fuessen
	var unten: float = g.x * 0.25 if fahrzeug else 2.0
	if steil:
		_von_vorn(g, t, v.y > 0.0)
	elif fahrzeug:
		# Das Bild zeigt schraeg (Steigung 1:2). Fuer jede andere Richtung wird es passend geschert und gestaucht
		var w := Vector2(v.x / 90.5, v.y / 45.25)
		var breit: float = (absf(w.x) + 0.5 * absf(w.y)) / (absf(w.x) + absf(w.y)) * 2.0 / 1.5 * (absf(w.x) + absf(w.y)) / 1.4142
		var steigung: float = absf(v.y) / maxf(1.0, absf(v.x)) * signf(v.y if v.y != 0.0 else 1.0)
		var spiegel: float = -1.0 if v.x < 0.0 else 1.0
		var bild_steigung: float = 0.5 if v.y > 0.0 else -0.5
		draw_set_transform_matrix(Transform2D(Vector2(spiegel * breit, steigung * breit - bild_steigung), Vector2(0, 1), Vector2(0, hoehe)))
		draw_texture_rect(t, Rect2(-g.x / 2.0, unten - g.y, g.x, g.y), false)
	else:
		var ruht: Array = _wiegen(0.045) if schritt == _schritt_alt and art == "mensch" and not rollt else [0.0, 1.0]
		_schritt_alt = schritt
		draw_set_transform(Vector2(0, hoehe - wippen), ruht[0], Vector2(-1.0 if v.x < 0.0 else 1.0, ruht[1]))
		draw_texture_rect(t, Rect2(-g.x / 2.0, unten - g.y, g.x, g.y), false)
	if kurier != "" and not eigenes_bild:
		_kiste(g, v, unten)
	if lieferung != "" and not steil:
		_aufschrift(g, v, t, unten)
	if fahrzeug:   # der Rauch kommt nach dem Bild, sonst verdeckt es ihn
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		_auspuff(g.x / 64.0 * 0.68)

# Kiste hinten am Rad: gelb mit Brief (Bote), rot und eckig (Essen), braun mit Klebeband (Paket)
func _kiste(g: Vector2, v: Vector2, unten: float) -> void:
	draw_set_transform(Vector2(0, hoehe), 0.0, Vector2.ONE)
	var hinten: float = -1.0 if v.x > 0.0 else 1.0
	var ort := Vector2(hinten * g.x * 0.27, unten - g.y * (0.5 if kurier != "paketrad" else 0.42))
	var farben := {"kurierrad": Color(0.95, 0.75, 0.15), "thermobox": Color(0.86, 0.27, 0.2), "paketrad": Color(0.72, 0.55, 0.34)}
	var m: float = g.x * (0.3 if kurier != "paketrad" else 0.34)
	var r := Rect2(ort.x - m / 2.0, ort.y - m / 2.0, m, m * 0.85)
	_kasten(r, farben[kurier], Color(0.16, 0.12, 0.1), 2.0)
	var weiss := Color(1.0, 0.97, 0.9)
	match kurier:
		"kurierrad":
			draw_polyline(PackedVector2Array([r.position + Vector2(2, 2), r.get_center(), Vector2(r.end.x - 2, r.position.y + 2)]), weiss, 1.5)
		"thermobox":
			draw_rect(Rect2(r.position.x + 1.5, r.position.y + r.size.y * 0.3, r.size.x - 3.0, 2.0), weiss)
		"paketrad":
			draw_rect(Rect2(r.get_center().x - 1.5, r.position.y + 1.0, 3.0, r.size.y - 2.0), Color(0.9, 0.82, 0.62))

# "MAX" steht direkt auf dem Lastwagen, schraeg wie die Wand (Wunsch des Nutzers 2.1.2027). Das Spiel malt es,
# damit es beim gespiegelten Bild richtig herum bleibt. Je Bild: Mitte (Anteil), Neigung, Hoehe (Anteil der Breite).
# Neues Bild: neu ablesen.
const AUFSCHRIFT := {
	"rad_v": [Vector2(0.528, 0.530), 0.31, 0.080], "rad_h": [Vector2(0.697, 0.374), -0.35, 0.075],
	"auto_v": [Vector2(0.782, 0.700), 0.31, 0.040], "auto_h": [Vector2(0.920, 0.255), -0.35, 0.040],
}

func _aufschrift(g: Vector2, v: Vector2, t: Texture2D, unten: float) -> void:
	var a: Array = AUFSCHRIFT[lieferung + ("_h" if t == bild_h else "_v")]
	var spiegel: float = -1.0 if v.x < 0.0 else 1.0
	var w := Vector2(v.x / 90.5, v.y / 45.25)
	var breit: float = (absf(w.x) + 0.5 * absf(w.y)) / (absf(w.x) + absf(w.y)) * 2.0 / 1.5 * (absf(w.x) + absf(w.y)) / 1.4142
	var steigung: float = absf(v.y) / maxf(1.0, absf(v.x)) * signf(v.y if v.y != 0.0 else 1.0)
	var scher: float = steigung * breit - (0.5 if v.y > 0.0 else -0.5)
	# derselbe Punkt wie im (gescherten, vielleicht gespiegelten) Bild
	var p := Vector2(-g.x / 2.0 + a[0].x * g.x, unten - g.y + a[0].y * g.y)
	var ort := Vector2(spiegel * breit * p.x, scher * p.x + p.y + hoehe)
	var achse := Vector2(breit, spiegel * (scher + float(a[1])))
	var k: float = float(a[2]) * g.x / 23.0   # Schrift 32 ist etwa 23 hoch
	draw_set_transform_matrix(Transform2D(achse * k, Vector2(0, k), ort))
	draw_string(ThemeDB.fallback_font, Vector2(-40.0, 11.5), "MAX", HORIZONTAL_ALIGNMENT_CENTER, 80.0, 32, Color(0.08, 0.34, 0.17) if lieferung == "rad" else Color(0.06, 0.22, 0.11))
	draw_set_transform(Vector2(0, hoehe), 0.0, Vector2.ONE)

const QUER := 0.34   # flacher als diese Steigung wird kein Fahrzeug gezeichnet
var _neigung := 1.0
const STEIL := 1.2   # ab dieser Steigung auf dem Bildschirm gilt die Ansicht von vorn oder hinten
static var _lacke: Dictionary = {}   # Bild -> Lackfarbe, einmal aus dem Bild gelesen

func _lack(t: Texture2D) -> Color:
	if not _lacke.has(t):
		var summe := Vector3.ZERO
		var n := 0.0
		var b: Image = t.get_image()
		if b != null and not b.is_empty():
			if b.is_compressed():
				b.decompress()
			for i in range(8, 32):   # kraeftige, nicht zu dunkle Punkte aus der Mitte
				for j in range(10, 30):
					var c: Color = b.get_pixel(b.get_width() * i / 40, b.get_height() * j / 40)
					if c.a > 0.9 and c.v > 0.3:
						var g: float = 0.002 + pow(c.s, 4.0) * (0.3 if c.h > 0.5 and c.h < 0.58 else 1.0)   # Lack ist bunter als Glas und Reifen
						summe += Vector3(c.r, c.g, c.b) * g
						n += g
		_lacke[t] = Color(summe.x / n, summe.y / n, summe.z / n) if n > 0.0 else farbe
	return _lacke[t]

# Ansicht genau von vorn oder von hinten, gezeichnet in der Farbe des Bildes
func _von_vorn(g: Vector2, t: Texture2D, vorn: bool) -> void:
	draw_set_transform(Vector2(0, hoehe), 0.0, Vector2.ONE)
	var bild: Texture2D = ansichten["_vorn" if vorn else "_hinten"]
	if bild != null:
		var bb: float = g.x * (0.36 if art != "auto" else 0.44)
		var bh: float = bb * bild.get_height() / bild.get_width()
		draw_texture_rect(bild, Rect2(-bb / 2.0, g.x * 0.2 - bh, bb, bh), false)
		return
	var col: Color = _lack(t)
	var tinte := Color(0.13, 0.11, 0.12)
	var glas := Color(0.55, 0.7, 0.78)
	var gross: bool = art != "auto" and dienst != "polizei"
	var b: float = g.x * (0.3 if gross else 0.42)      # Breite auf dem Bildschirm
	var h: float = g.y * (0.5 if gross else 0.5)      # Hoehe der Front
	var tief: float = g.x * (0.3 if gross else 0.3)    # so weit reicht das Dach nach hinten
	var y: float = g.x * 0.17                          # vordere Unterkante
	for s in [-1.0, 1.0]:                              # Raeder
		draw_rect(Rect2(s * b * 0.36 - b * 0.09, y - h * 0.2, b * 0.18, h * 0.24), tinte)
	if gross:
		_kasten(Rect2(-b / 2.0, y - h - tief * 0.5, b, h * 0.94 + tief * 0.5), col.darkened(0.08), tinte, 3.0)
		_kasten(Rect2(-b / 2.0, y - h - tief * 0.5, b, tief * 0.5), col.lightened(0.18), tinte, 3.0)
		if vorn or art == "bus":
			_kasten(Rect2(-b * 0.42, y - h * 0.86, b * 0.84, h * 0.4), glas, tinte, 2.0)
	else:
		# Kofferraum oder Motorhaube, Dach mit Scheibe, davor die Front
		_kasten(Rect2(-b * 0.46, y - h - tief * 0.75, b * 0.92, tief * 0.75 + h * 0.4), col.lightened(0.06), tinte, 4.0)
		_kasten(Rect2(-b * 0.4, y - h * 1.12 - tief * 0.55, b * 0.8, tief * 0.45 + h * 0.3), col.lightened(0.2), tinte, 4.0)
		draw_colored_polygon(PackedVector2Array([Vector2(-b * 0.36, y - h * 0.98), Vector2(b * 0.36, y - h * 0.98), Vector2(b * 0.43, y - h * 0.62), Vector2(-b * 0.43, y - h * 0.62)]), glas)
		_kasten(Rect2(-b / 2.0, y - h * 0.62, b, h * 0.54), col, tinte, 4.0)
	for s in [-1.0, 1.0]:                              # Scheinwerfer oder Ruecklichter
		draw_circle(Vector2(s * b * 0.36, y - h * 0.3), maxf(1.4, b * 0.07), Color(1.0, 0.95, 0.7) if vorn else Color(0.85, 0.15, 0.12))
	draw_rect(Rect2(-b * 0.16, y - h * 0.24, b * 0.32, h * 0.1), Color(0.93, 0.93, 0.9))

func _kasten(r: Rect2, col: Color, rand: Color, rund: float) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.border_color = rand
	s.set_border_width_all(1)
	s.set_corner_radius_all(int(rund))
	draw_style_box(s, r)

# Kachel-Richtung -> Bildschirm
func _iso(v: Vector2) -> Vector2:
	return Vector2((v.x - v.y) * 64.0, (v.x + v.y) * 32.0)

func _draw() -> void:
	if bild_v != null:
		_zeichne_bild()
		_ladezeichen()
		_blaulicht()
		return
	draw_set_transform(Vector2(0, hoehe), 0.0, Vector2(GROESSE, GROESSE))
	match art:
		"mensch":
			_mensch()
		"rad":
			_rad()
		"eis":
			_eis()
		_:
			_fahrzeug()
			_ladezeichen()
			_blaulicht()

# Blaulichter im Bild (Anteil von Breite und Hoehe); neues Bild: Punkte neu ablesen
const LAMPEN := {
	"einsatz_feuer_alt_v": [Vector2(0.819, 0.309), Vector2(0.643, 0.4)], "einsatz_feuer_alt_h": [Vector2(0.674, 0.027), Vector2(0.845, 0.116)],
	"einsatz_polizei_alt_v": [Vector2(0.468, 0.095)], "einsatz_polizei_alt_h": [Vector2(0.492, 0.074)],
	"einsatz_rettung_alt_v": [Vector2(0.59, 0.201)], "einsatz_rettung_alt_h": [Vector2(0.61, 0.037)],
	"einsatz_tank_v": [Vector2(0.77, 0.252), Vector2(0.579, 0.343)], "einsatz_tank_h": [Vector2(0.594, 0.059), Vector2(0.781, 0.145)],
	"einsatz_feuer_v": [Vector2(0.885, 0.42), Vector2(0.73, 0.51)], "einsatz_feuer_h": [Vector2(0.725, 0.055), Vector2(0.87, 0.125)],
	"einsatz_polizei_v": [Vector2(0.53, 0.14), Vector2(0.395, 0.23)], "einsatz_polizei_h": [Vector2(0.405, 0.055), Vector2(0.55, 0.155)],
	"einsatz_rettung_v": [Vector2(0.7, 0.315), Vector2(0.56, 0.385)], "einsatz_rettung_h": [Vector2(0.57, 0.035), Vector2(0.71, 0.125)],
	"einsatz_feuer_e_v": [Vector2(0.93, 0.4), Vector2(0.7, 0.505)], "einsatz_feuer_e_h": [Vector2(0.675, 0.02), Vector2(0.895, 0.15)],
}

func _blitz(p: Vector2, i: int, gross: float) -> void:
	var an: bool = int(schritt * 7.0) % 2 == i
	if an:
		draw_circle(p, 17.0 * gross, Color(0.25, 0.5, 1.0, 0.22))
		draw_circle(p, 9.0 * gross, Color(0.35, 0.6, 1.0, 0.5))
	draw_circle(p, 3.6 * gross, Color(0.75, 0.9, 1.0) if an else Color(0.1, 0.25, 0.7))

# Zwei blaue Lichter auf dem Dach, die abwechselnd blitzen (Wunsch des Nutzers 27.12.2026)
func _blaulicht() -> void:
	if art != "einsatz" or not blaulicht:
		return
	if bild_v != null:
		var v: Vector2 = _iso(richtung)
		var t: Texture2D = bild_v if v.y > 0.0 else bild_h
		var g: Vector2 = t.get_size() * bild_mass / t.get_width()
		var name_da: String = t.resource_path.get_file().get_basename()
		if LAMPEN.has(name_da):
			draw_set_transform(Vector2(0, hoehe), 0.0, Vector2(-1.0 if v.x < 0.0 else 1.0, 1.0))
			var lampen: Array = LAMPEN[name_da]
			for i in lampen.size():
				_blitz(lampen[i] * g + Vector2(-g.x / 2.0, g.x * 0.25 - g.y), i, 0.75)
			return
	draw_set_transform(Vector2(0, hoehe), 0.0, Vector2.ONE)
	var l: float = laenge()
	var vorn: Vector2 = _iso(richtung.normalized() * l * (0.02 if dienst == "polizei" else 0.27))
	var hoch: float = 30.0 if dienst == "polizei" else (46.0 if dienst == "rettung" else 52.0)
	if bild_v != null:
		hoch = bild_mass * (0.36 if dienst == "polizei" else 0.5)
	var quer: Vector2 = _iso(Vector2(-richtung.y, richtung.x).normalized() * 0.055)
	for i in 2:
		_blitz(vorn + Vector2(0, -hoch) + quer * (1.0 if i == 0 else -1.0), i, 1.0)

# Ueber dem haltenden Lastwagen: Kiste mit Pfeil. Gruen nach unten = Material kommt, blau nach oben = Ware wird abgeholt.
func _ladezeichen() -> void:
	if pause <= 0.0 or art != "laster":
		return
	draw_set_transform(Vector2(0, hoehe - 66.0 - absf(sin(schritt * 3.0)) * 4.0), 0.0, Vector2(1.3, 1.3))
	draw_circle(Vector2.ZERO, 15.0, Color(0.2, 0.15, 0.1))
	draw_circle(Vector2.ZERO, 13.5, Color(1.0, 0.97, 0.88))
	draw_rect(Rect2(-9, -5, 10, 10), Color(0.72, 0.5, 0.28))
	draw_rect(Rect2(-9, -5, 10, 10), Color(0.4, 0.25, 0.12), false, 1.2)
	draw_line(Vector2(-4, -5), Vector2(-4, 5), Color(0.4, 0.25, 0.12), 1.2)
	var d: float = 1.0 if bringt else -1.0
	var col := Color(0.2, 0.6, 0.25) if bringt else Color(0.15, 0.4, 0.75)
	draw_line(Vector2(6.5, -5 * d), Vector2(6.5, 2 * d), col, 2.6)
	draw_colored_polygon(PackedVector2Array([Vector2(2.5, 1 * d), Vector2(10.5, 1 * d), Vector2(6.5, 6 * d)]), col)

func _mensch() -> void:
	var s: float = sin(schritt * 9.0) * 2.5
	draw_set_transform(Vector2(0, hoehe), 0.0, Vector2(GROESSE, GROESSE * 0.5))
	draw_circle(Vector2.ZERO, 5.0, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2(0, hoehe), 0.0, Vector2(GROESSE, GROESSE))
	draw_line(Vector2(-1, -7), Vector2(-1 - s, 0), Color(0.2, 0.2, 0.28), 2.5)
	draw_line(Vector2(1, -7), Vector2(1 + s, 0), Color(0.2, 0.2, 0.28), 2.5)
	draw_rect(Rect2(-3.5, -16, 7, 10), farbe)
	draw_circle(Vector2(0, -19.5), 3.6, Color(0.95, 0.78, 0.62))
	draw_circle(Vector2(0, -21.0), 3.0, haar)

# Eisverkaeufer mit Dreirad, Kuehlkiste und Sonnenschirm, bis es das Bild gibt
func _eis() -> void:
	var v: Vector2 = _iso(richtung).normalized()
	var kiste: Vector2 = v * 9.0
	draw_circle(Vector2(0, 0), 9.0, Color(0, 0, 0, 0.18))
	for r in [kiste - v * 4.0, kiste + v * 4.0, -v * 11.0]:
		draw_arc(r + Vector2(0, -3), 3.6, 0.0, TAU, 12, Color(0.12, 0.12, 0.12), 1.5)
	draw_line(-v * 11.0 + Vector2(0, -4), kiste + Vector2(0, -5), Color(0.2, 0.45, 0.6), 1.8)
	var s: float = sin(schritt * 8.0) * 1.8 if pause <= 0.0 else 0.0
	var mann: Vector2 = -v * 6.0
	draw_line(mann + Vector2(0, -10), mann + Vector2(s, -2), Color(0.2, 0.2, 0.28), 2.6)
	draw_line(mann + Vector2(0, -9), mann + Vector2(0, -18), Color(0.96, 0.96, 0.93), 6.0)
	draw_circle(mann + Vector2(0, -21.5), 3.4, Color(0.95, 0.78, 0.62))
	draw_rect(Rect2(mann + Vector2(-3, -26.5), Vector2(6, 3)), Color(0.96, 0.96, 0.93))
	_kasten(Rect2(kiste + Vector2(-7, -14), Vector2(14, 10)), Color(0.97, 0.94, 0.86), Color(0.3, 0.25, 0.2), 2.0)
	draw_rect(Rect2(kiste + Vector2(-7, -10), Vector2(14, 2.5)), Color(0.9, 0.45, 0.5))
	draw_line(kiste + Vector2(0, -14), kiste + Vector2(0, -34), Color(0.4, 0.3, 0.2), 1.4)
	for i in 6:   # rot-weisser Schirm
		var a := kiste + Vector2(-13.0 + 26.0 * i / 6.0, -30.0 + sin(PI * i / 6.0) * 3.0)
		var b := kiste + Vector2(-13.0 + 26.0 * (i + 1) / 6.0, -30.0 + sin(PI * (i + 1) / 6.0) * 3.0)
		draw_colored_polygon(PackedVector2Array([kiste + Vector2(0, -38), a, b]), Color(0.85, 0.25, 0.25) if i % 2 == 0 else Color(0.98, 0.96, 0.9))

func _rad() -> void:
	var v: Vector2 = _iso(richtung).normalized()
	var hinten := -v * 7.0 + Vector2(0, -4)
	var vorne := v * 7.0 + Vector2(0, -4)
	for r in [hinten, vorne]:
		draw_arc(r, 4.2, 0.0, TAU, 12, Color(0.1, 0.1, 0.1), 1.6)
	draw_line(hinten, vorne, Color(0.15, 0.35, 0.3), 2.0)
	var sitz := Vector2(0, -11) - v * 2.0
	draw_line(hinten, sitz, Color(0.15, 0.35, 0.3), 1.8)
	var s: float = sin(schritt * 10.0) * 2.0
	draw_line(sitz, Vector2(s, -4), Color(0.2, 0.2, 0.28), 2.4)
	draw_line(sitz, sitz + v * 3.0 + Vector2(0, -8), farbe, 5.0)
	var kopf := sitz + v * 4.0 + Vector2(0, -12)
	draw_circle(kopf, 3.4, Color(0.95, 0.78, 0.62))
	draw_circle(kopf + Vector2(0, -1.5), 2.8, haar)

# Ein Quader auf der Strasse: l laengs, b quer (in Kacheln), von Hoehe z0 bis z1 (Pixel)
func _quader(mitte: float, l: float, b: float, z0: float, z1: float, col: Color) -> void:
	var quer := Vector2(-richtung.y, richtung.x)
	var ecken: Array = []
	for e in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
		ecken.append(_iso(richtung * (mitte + e[0] * l / 2.0) + quer * (e[1] * b / 2.0)))
	var vorn := 0   # unterste Ecke zeigt zum Betrachter
	for i in 4:
		if ecken[i].y > ecken[vorn].y:
			vorn = i
	for nb in [(vorn + 3) % 4, (vorn + 1) % 4]:
		var p: Vector2 = ecken[vorn]
		var q: Vector2 = ecken[nb]
		var dunkel: float = 0.18 if q.x > p.x else 0.34
		draw_colored_polygon(PackedVector2Array([p + Vector2(0, -z0), q + Vector2(0, -z0), q + Vector2(0, -z1), p + Vector2(0, -z1)]), col.darkened(dunkel))
	var dach := PackedVector2Array()
	for e in ecken:
		dach.append(e + Vector2(0, -z1))
	draw_colored_polygon(dach, col)
	var rand := dach.duplicate()
	rand.append(dach[0])
	draw_polyline(rand, col.darkened(0.55), 1.0)

func _raeder(l: float, b: float) -> void:
	var quer := Vector2(-richtung.y, richtung.x)
	for e in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
		var p: Vector2 = _iso(richtung * (e[0] * l * 0.33) + quer * (e[1] * b / 2.0))
		draw_circle(p + Vector2(0, -3), 3.3, Color(0.08, 0.08, 0.08))

func _fahrzeug() -> void:
	var l: float = 0.34
	var b: float = 0.17
	if art != "auto" and dienst != "polizei":
		l = 0.64
		b = 0.19
	var schatten := PackedVector2Array()
	var quer := Vector2(-richtung.y, richtung.x)
	for e in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
		schatten.append(_iso(richtung * (e[0] * l * 0.54) + quer * (e[1] * b * 0.6)))
	draw_colored_polygon(schatten, Color(0, 0, 0, 0.28))
	_raeder(l, b)
	var glas := Color(0.62, 0.8, 0.9)
	if art == "bus":
		_quader(0.0, l, b, 4.0, 12.0, farbe)
		_quader(0.0, l * 0.96, b * 0.98, 12.0, 19.0, glas)
		_quader(0.0, l, b, 19.0, 23.0, farbe)
	elif art == "laster" or dienst in ["feuer", "tank", "rettung"]:   # hinten der Aufbau, vorne die Fahrerkabine; gezeichnet wird von hinten nach vorne
		var teile := [[-0.09, 0.44, 24.0, farbe if art == "einsatz" else Color(0.86, 0.8, 0.66)], [0.23, 0.17, 18.0, farbe]]
		if _iso(richtung).y < 0.0:
			teile.reverse()
		for q in teile:
			_quader(q[0], q[1], b, 4.0, q[2], q[3])
		if _iso(richtung).y > 0.0:
			_quader(0.3, 0.02, b * 0.85, 11.0, 17.0, glas)
	elif baujahr < 1998:   # kantig: Motorhaube, Kabine, Kofferraum
		_quader(0.0, l, b, 4.0, 11.0, farbe)
		_quader(-0.02, l * 0.5, b * 0.92, 11.0, 17.0, glas)
		_quader(-0.02, l * 0.52, b * 0.94, 17.0, 19.0, farbe)
	else:                  # runder und hoeher
		_quader(0.0, l * 0.96, b, 4.0, 12.0, farbe)
		_quader(-0.035, l * 0.62, b * 0.92, 12.0, 18.0, glas)
		_quader(-0.04, l * 0.42, b * 0.82, 18.0, 20.0, farbe)
	# Scheinwerfer vorne
	var front: Vector2 = _iso(richtung * (l / 2.0)) + Vector2(0, -8)
	draw_circle(front, 1.6, Color(1.0, 0.95, 0.6))
	_auspuff(l)
