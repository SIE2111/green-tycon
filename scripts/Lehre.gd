extends RefCounted
# Ab 2000 lehrt Max an der Universitaet als Umwelt-Experte (Dozent). Ein Lehrauftrag dauert ein Semester
# und kostet jeden Tag ein paar Stunden. Dafuer zahlt die Uni jeden Monat Honorar. Danach helfen die
# Studenten im Labor: Erfindungen dieser Fachrichtung gehen schneller (dauerhaft). Immer nur einer zur Zeit.
# Hinweis: Honorar und Zeitgewinn sind Spielwerte (erfunden), die Fachgebiete sind echt.

const AB := 2000
const STUNDEN := 2.0        # je Tag
const HONORAR := 2500.0     # jeden Monat, mal gewinn_faktor; deutlich mehr als Fabrikarbeit (Wunsch des Nutzers, vorher 900)
const FAKTOR := 0.8         # Erfindungszeit nach dem Semester
const FACH := {
	"luft": ["Saubere Luft", "😷", "Wie Staub und Abgase entstehen und wie Filter und E-Antriebe sie verringern."],
	"wasser": ["Wasser", "💧", "Wie Kläranlagen und Wassersparen Flüsse und Grundwasser sauber halten."],
	"strom": ["Saubere Energie", "⚡", "Wie Sonne, Wind und Speicher Kohlestrom ersetzen."],
	"recycling": ["Müll und Recycling", "♻️", "Wie aus Abfall wieder Rohstoff wird, damit weniger in der grauen Tonne landet."],
}

var map                      # BuildingMap
var laeuft: String = ""      # Fachrichtung, die Max gerade lehrt
var rest: float = 0.0        # Tage bis zum Ende des Semesters
var fertig: Array = []       # Fachrichtungen, die Max schon gelehrt hat

func _init(karte = null) -> void:
	map = karte

func offen() -> bool:
	return map._year() >= AB

func tage() -> float:
	return map.DAYS_PER_YEAR * map.ZEIT_FAKTOR * 0.5   # ein Semester, ein halbes Jahr

func stunden() -> float:
	return STUNDEN if laeuft != "" else 0.0

func geld_monat() -> float:
	return HONORAR * map.gewinn_faktor() if laeuft != "" else 0.0

# Erfindungen dieser Fachrichtung: kuerzer nach dem Semester
func faktor(pid: String) -> float:
	for f in fertig:
		if map.klima.ERFINDUNG[f].has(pid):
			return FAKTOR
	return 1.0

# Liste fuer das Uni-Fenster: [id, Text, bezahlbar]
func liste() -> Array:
	var l: Array = []
	for f in FACH:
		if f in fertig or f == laeuft:
			continue
		l.append([f, "%s %s · %d h/Tag, %d Tage · Honorar %d € jeden Monat" % [FACH[f][1], FACH[f][0], int(STUNDEN), int(ceil(tage())), int(HONORAR * map.gewinn_faktor())], true])
	return l

func intro() -> String:
	if laeuft != "":
		return "Du lehrst gerade %s, noch %d Tage. Danach kannst du ein neues Fach übernehmen." % [FACH[laeuft][0], int(ceil(rest))]
	if fertig.size() == FACH.size():
		return "Du hast alle Fächer gelehrt. Die Studenten helfen dir bei jeder Erfindung."
	return "Als Umwelt-Experte lehrst du ein Semester. Die Uni zahlt jeden Monat Honorar. Danach helfen deine Studenten im Labor: Erfindungen dieser Fachrichtung gehen schneller. Welches Fach?"

func start(f: String) -> String:
	if laeuft != "" or not FACH.has(f) or f in fertig:
		return "Du lehrst schon ein Fach. Warte, bis das Semester vorbei ist."
	if STUNDEN > map._free_hours():
		return "Dafür fehlt dir die Zeit: Du hast nur %d freie Stunden pro Tag." % int(map._free_hours())
	laeuft = f
	rest = tage()
	if map.dash != null:
		map.dash.update_dashboard_ui()
	return "Du lehrst jetzt %s: %d h pro Tag, %d Tage. Jeden Monat gibt es %d € Honorar." % [FACH[f][0], int(STUNDEN), int(ceil(rest)), int(geld_monat())]

# Zeit vergeht; gibt eine Meldung zurueck, wenn das Semester endet
func vor(schritt: float) -> String:
	if laeuft == "":
		return ""
	rest -= schritt
	if rest > 0.0:
		return ""
	var f: String = laeuft
	laeuft = ""
	rest = 0.0
	fertig.append(f)
	return "Semester zu Ende! Deine Studenten in %s helfen jetzt im Labor: Erfindungen dazu gehen schneller. " % FACH[f][0]

func zeile() -> String:
	return "%s Lehrauftrag %s: %d h/Tag, noch %d Tage" % [FACH[laeuft][1], FACH[laeuft][0], int(STUNDEN), int(ceil(rest))] if laeuft != "" else ""

func speichern() -> Dictionary:
	return {"laeuft": laeuft, "rest": rest, "fertig": fertig}

func laden(d: Dictionary) -> void:
	laeuft = String(d.get("laeuft", ""))
	rest = float(d.get("rest", 0.0))
	fertig = d.get("fertig", [])
