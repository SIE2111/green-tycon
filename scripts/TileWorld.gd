extends Control
# Die Spielwelt von Smogville im Kachel-Stil.
# Kein TileMap: Boden, Fluss und Strassen werden hier gezeichnet,
# Gebaeude und Landschaft sind Bilder (oder einfache Platzhalter-Kloetze).
# Koordinaten: "Welt-Pixel" (0,0 = links oben). BuildingMap verschiebt und skaliert dieses Control.
#
# Bilder:
#   assets/gebaeude/<id>_<stufe>.png   Gebaeude, Stufe 1 bis 4
#   assets/landschaft/<id>.png         Baeume, Wald, Berge ...
#   assets/boden/<art>.png             Texturen von oben: gras, strasse, wasser, feld, sand

const KACHEL_B := 128.0   # Breite einer Kachel in Welt-Pixeln
const KACHEL_H := 64.0    # Hoehe einer Kachel (2:1)
const N := 28             # Spielfeld (mit Arbeiterviertel im Osten und Sueden)
const RAND := 30          # Bauland rundherum (seit 24.12.2026 ist die Karte 88 x 88, vorher 72 x 72)
const KERN_RAND := 4      # alter Stadtrand: bis hier reicht die Stadt zu Spielbeginn
const RING_VON := -8      # Ringstrasse im Umland (Westen/Norden)
const RING_BIS := N + 7   # Ringstrasse im Umland (Sueden)
const UFER_OST := 18         # Ostufer-Strasse: zwei Kacheln Ufer bis zum Fluss, damit Bruecken Platz haben (Wunsch des Nutzers 25.12.2026)
const RING_OST := N + 11  # Ringstrasse im Osten (4 weiter: Fluss 4 Kacheln breit, dazu 2 Kacheln Ufer)
const AUSSEN_VON := -22       # zweiter Ring ganz draussen (Westen/Norden), Anschluss ueber die Hauptstrasse
const AUSSEN_BIS := N + 19    # Sueden
const AUSSEN_OST := N + 21    # Osten, hinter dem Saegewerk im Wald
const GEBAEUDE_PFAD := "res://assets/gebaeude/%s_%d.png"
const LANDSCHAFT_PFAD := "res://assets/landschaft/%s.png"
const BILD_ERSATZ := {"punkthochhaus": "wohnblock_west", "terrassenhaus": "waldturm", "ziegelhochhaus": "holzhochhaus", "solarhochhaus": "holzhochhaus", "passivhochhaus": "holzhochhaus", "zwillingsturm": "waldturm", "sendeturm": "sender", "apotheke": "arzt", "apotheke_2000": "arzt_2000", "apotheke_2020": "arzt_2020", "altschule": "wohnblock_west", "altschule_2000": "kletterhalle", "altschule_2020": "kletterhalle", "feuerwehr": "gewerbehalle", "rettung": "energieberatung", "krankenhaus": "wohnblock_ost", "arzt": "einfamilienhaus", "polizei": "wohnblock_west", "feuerwehr_2000": "kletterhalle", "rettung_2000": "emissionsamt", "krankenhaus_2000": "niedrigschule", "arzt_2000": "emissionsamt", "polizei_2000": "emissionsamt", "feuerwehr_2020": "kletterhalle", "rettung_2020": "emissionsamt", "krankenhaus_2020": "modulhaus", "arzt_2020": "druckhaus", "polizei_2020": "emissionsamt", "kindergarten": "einfamilienhaus_bungalow", "schule": "wohnblock_west", "bankhaus": "theater", "supermarkt": "milchhof", "kindergarten_2000": "klimahaus", "schule_2000": "niedrigschule", "bankhaus_2000": "emissionsamt", "supermarkt_2000": "naturkaufhaus", "kindergarten_2020": "druckhaus", "schule_2020": "modulhaus", "bankhaus_2020": "emissionsamt", "supermarkt_2020": "naturkaufhaus", "greissler": "laden", "fischzucht": "froschteich", "dachgartenblock": "gartenblock", "minirecycling": "altglas", "grosskraftwerk": "kraftwerk", "chemiewerk": "giesserei", "technikwerk": "montagewerk", "verkaufsladen": "naturkaufhaus", "radladen": "radwerkstatt", "autohaus": "verkaufsladen", "flusskraft": "kleinwasser", "maxhaus": "solarhaus", "maxvilla": "plusenergiehaus", "maxlabor": "forschungshalle", "niedrigblock": "wohnblock_west", "passivblock": "wohnblock_ost", "klimablock": "wohnblock_west"}   # solange das eigene Bild fehlt
const BODEN_PFAD := "res://assets/boden/%s.png"
const TEXTUR_KACHELN := 2.0   # eine Textur deckt 2 x 2 Kacheln
# Eigene Groesse je Boden-Art (wie viele Kacheln eine Textur abdeckt)
const TEXTUR_GROESSE := {"strasse": 1.6, "asphalt": 1.6, "landstrasse": 1.6, "platz": 1.8, "radweg": 2.6}   # radweg: wie KACHELN in tools/radweg_pflaster.py
# Manche Boden-Arten borgen sich die Textur einer anderen (Platz = helleres Pflaster)
const TEXTUR_VON := {"platz": "strasse", "gras_schoen": "gras", "gehweg": "strasse", "landstrasse": "asphalt"}   # Gehsteig gepflastert; der Radweg hat sein eigenes rotes Pflaster (tools/radweg_pflaster.py)
const STRASSE_BREITE := 0.56
const PFAD_BREITE := 0.5     # halbe Kachel, der Rest bleibt Wiese   # kleine Wege zu den Haeusern
const SMOKE_SCENE := "res://scenes/Smoke.tscn"

const BODEN_FARBE := {
	"landstrasse": Color(0.24, 0.25, 0.27),
	"gras": Color(0.45, 0.62, 0.33),
	"gras_duerr": Color(0.52, 0.46, 0.35),   # verdorrtes, schmutziges Gras (freie Flaechen)
	"radweg": Color(0.68, 0.45, 0.385),
	"radrand": Color(0.80, 0.77, 0.69),   # heller, staubiger Randstein
	"gehweg": Color(0.76, 0.74, 0.70),
	"gras_schoen": Color(0.38, 0.70, 0.30),   # ab 2000: satte, schoene Wiese
	"feld": Color(0.66, 0.55, 0.32),
	"sand": Color(0.78, 0.72, 0.55),
	"wasser": Color(0.31, 0.46, 0.50),
	"strasse": Color(0.52, 0.50, 0.48),
	"asphalt": Color(0.27, 0.28, 0.30),   # ab den 1990ern; Bild assets/boden/asphalt.png ersetzt die Farbe
	"erde": Color(0.55, 0.45, 0.33),
	"bordstein": Color(0.36, 0.34, 0.32),
	"hecke_rand": Color(0.3, 0.46, 0.24),   # dunkler Rasenstreifen am Gehsteig
	"platz": Color(0.64, 0.60, 0.54),
	"stein": Color(0.68, 0.64, 0.58),
	"pfad": Color(0.86, 0.75, 0.58),
	"pfad_rand": Color(0.52, 0.45, 0.32),
}

# Schornstein-Spitzen im Bild (Anteil von Breite/Hoehe), fuer den Rauch
const SCHORNSTEINE := {
	"alte_fabrik": [Vector2(0.168, 0.17), Vector2(0.42, 0.06)],
	"fabrikwerk": [Vector2(0.230, 0.098), Vector2(0.345, 0.044), Vector2(0.403, 0.006), Vector2(0.541, 0.035), Vector2(0.590, 0.073)],
	"grosskraftwerk": [Vector2(0.396, 0.01), Vector2(0.517, 0.11), Vector2(0.656, 0.19)],
	"chemiewerk": [Vector2(0.598, 0.01), Vector2(0.651, 0.04)],
	"zementwerk": [Vector2(0.607, 0.01)],
	"glashuette": [Vector2(0.445, 0.03), Vector2(0.81, 0.31)],
	"giesserei": [Vector2(0.432, 0.02), Vector2(0.597, 0.04), Vector2(0.475, 0.22)],
	"biomasse": [Vector2(0.53, 0.055)],
	"mhkw": [Vector2(0.66, 0.01)],
	"gaskombi": [Vector2(0.30, 0.09), Vector2(0.41, 0.02)],
	"bhkw": [Vector2(0.325, 0.02)],
	"pellet": [Vector2(0.70, 0.24)],
	"kohlekraftwerk": [Vector2(0.753, 0.07), Vector2(0.345, 0.235), Vector2(0.497, 0.16)],
}

# Landschaft (Deko, nicht anklickbar): [id, Kachel, Groesse]
# Feste Landschaft: laesst sich im Planungsmodus nicht verschieben oder loeschen
# Zwei Bauparzellen oben auf den Terrassen des Bergs (Wunsch des Nutzers 24.12.2026). Die Kacheln sind so gewaehlt, dass sie
# auf dem Bildschirm genau dort liegen; sie brauchen keine Strasse und werden vor dem Bergbild gezeichnet.
const BERG_PLAETZE := [Vector2i(22, -18), Vector2i(27, -21)]   # alter Berg (12 x 12), nur noch in alten Staedten; der neue: Berg.gd
const Berg := preload("res://scripts/Berg.gd")
const Hochalm := preload("res://scripts/Hochalm.gd")
const Badesee := preload("res://scripts/Badesee.gd")
# Im Bild um so viel auf die Terrasse ruecken (Grundstueck und Spielstand bleiben gleich)
const BERG_SCHUB := {Vector2i(22, -18): Vector2(30, 6), Vector2i(27, -21): Vector2(-4, 2)}
const FESTE_OBJEKTE := ["gebirge", "berg", "hochalm", "badesee"]   # immer auf der Karte, nicht verschieb- oder loeschbar
# Sandwege der beiden Haeuser-Bloecke (bis zur Strasse)
const HAUS_WEGE := [Vector2i(-17, 4), Vector2i(-16, 4), Vector2i(-15, 4), Vector2i(-14, 4), Vector2i(-13, 4), Vector2i(-12, 4), Vector2i(-11, 4), Vector2i(-10, 4), Vector2i(-9, 4),
	Vector2i(38, 11), Vector2i(39, 11), Vector2i(40, 11), Vector2i(41, 11), Vector2i(42, 11), Vector2i(43, 11), Vector2i(44, 11), Vector2i(45, 11), Vector2i(46, 11)]
# Baumgruppen der alten Startkarte, die es nicht mehr gibt
const ALTE_WAELDER := [Vector2i(-3, 1), Vector2i(-2, 1), Vector2i(-3, 2), Vector2i(-2, 2), Vector2i(-3, 8), Vector2i(-2, 8), Vector2i(-3, 9), Vector2i(-2, 9), Vector2i(-2, 4), Vector2i(-1, 4), Vector2i(-2, 5), Vector2i(-1, 5), Vector2i(2, -1), Vector2i(3, -1), Vector2i(2, 0), Vector2i(3, 0), Vector2i(6, -1), Vector2i(7, -1), Vector2i(6, 0), Vector2i(7, 0), Vector2i(-3, 13), Vector2i(-2, 13), Vector2i(-3, 14), Vector2i(-2, 14), Vector2i(10, -2), Vector2i(11, -2), Vector2i(10, -1), Vector2i(11, -1), Vector2i(0, 17), Vector2i(12, -3), Vector2i(3, 19)]

const LANDSCHAFT := [
	# Einfamilienhaeuser in zwei Bloecken zu je 6 Haeusern, dazwischen ein Sandweg (siehe HAUS_WEGE)
	# Die Haeuser stehen weit draussen vor der Ringstrasse und sind je etwa 2x1 Kacheln gross (siehe DORFHAUS_MASS)
	["dorf_haus", Vector2i(-17, 2), 1], ["dorf_haus2", Vector2i(-14, 2), 1], ["dorf_haus3", Vector2i(-11, 2), 1],
	["dorf_haus3", Vector2i(-17, 5), 1], ["dorf_haus", Vector2i(-14, 5), 1], ["dorf_haus2", Vector2i(-11, 5), 1],
	["dorf_haus2", Vector2i(39, 9), 1], ["dorf_haus3", Vector2i(42, 9), 1], ["dorf_haus", Vector2i(45, 9), 1],
	["dorf_haus", Vector2i(39, 12), 1], ["dorf_haus2", Vector2i(42, 12), 1], ["dorf_haus3", Vector2i(45, 12), 1],
	# Brunnen-Platz
	["brunnen", Vector2i(4, 8), 2],
	# Allee entlang der Altstadt-Strasse (Nordseite) und an den Bruecken
	["baum_laub", Vector2i(7, 10), 1], ["baum_laub", Vector2i(8, 10), 1], ["baum_laub", Vector2i(9, 10), 1], ["baum_laub", Vector2i(10, 10), 1], ["baum_laub", Vector2i(11, 10), 1],
	["baum_laub", Vector2i(10, 12), 1], ["baum_laub", Vector2i(11, 12), 1], 
	# kleine Gruenflaechen
	["baum_laub", Vector2i(10, 6), 1], ["baum_laub", Vector2i(25, 11), 1], ["baum_nadel", Vector2i(25, 12), 1],
	# Grosser Berg im Nordosten (fest, 18 x 18, Berg.gd): die aeussere Ringstrasse laeuft im Tunnel hindurch
	["gebirge", Berg.ORT, Berg.GROESSE],
]

var boden: Dictionary = {}     # Vector2i -> "feld" | "sand" | "wasser" (sonst Gras)
var strassen: Dictionary = {}  # Vector2i -> true
var schienen: Dictionary = {}  # Vector2i -> 1 (ohne Strom) oder 2 (mit Oberleitung), selbst verlegt
var _schienen_bild: Node2D = null
var haus_flaechen: Dictionary = {}  # id -> [Kachel, Groesse] (Gebaeude-Grundstuecke, fuer den Gehweg)
var wege: Dictionary = {}      # Vector2i -> true (schmale Wege, z. B. zu Haeusern) oder "asphalt" (Fussweg ab 1990)
var bach: Dictionary = {}      # Vector2i -> true: Max' Bach (Wunsch des Nutzers 29.12.2026), zeichnet Bach.gd
var baeche = preload("res://scripts/Bach.gd").new(self)
var radwege: Dictionary = {}   # Vector2i -> true (eigene Radwege, Wunsch des Nutzers 22.12.2026)
var haus_einzug: Dictionary = {}   # id -> Kacheln zwischen Grundstuecksrand und Haus
var zufahrten: Dictionary = {}   # Vector2i -> Richtungen zum Gebaeude (Wege, die sich selbst bauen)
var netz: Dictionary = {}       # Vector2i -> true (Strassen und Wege, die mit der Stadt verbunden sind)
var ohne_weg: Dictionary = {}   # id -> true (Gebaeude ohne Anbindung an Strasse oder Weg)
var stiche: Array = []          # gerade Wege von der Mitte einer Grundstuecksseite: [Start, Ende] in Kachel-Koordinaten
var leere_plaetze: Dictionary = {} # id -> true (Grundstuecke ohne Gebaeude bekommen keinen Weg)
var haus_bloecke_fertig := false   # Haeuser-Bloecke mit Sandwegen schon angelegt?
var dunst_an: bool = true      # Wolken und Dunst anzeigen
var rauch_nodes: Array = []

var _texturen: Dictionary = {}
var land: Array = []             # bearbeitbare Landschaft: [id, Vector2i, groesse]
var _land_knoten: Array = []
var objekt_pos: Dictionary = {}  # id -> Vector2i (verschobene Gebaeude)
var orte_kern: Dictionary = {}    # davon die, auf die auch kein Weg darf; true = Weg daneben laeuft bis unter den Ort (OrteSchieben.kern)
var orte_zu: Dictionary = {}      # Kacheln fertiger Orte aus den Spielen: automatische Wege gehen aussen herum (Auftraege.gd)
var reserviert: Dictionary = {}   # Kacheln, die fuer den Schienenkreis frei bleiben (Netz.gd)
var spiegeln: Dictionary = {}     # Gebaeude-Id -> true: Bild gespiegelt (Bahnhof am queren Schienenkreis)
const AUSSENRING := true          # das grosse Gleis ist ein Kreis mit vier Kurven (Wunsch des Nutzers 28.12.2026); false = eine Gerade quer ueber die Karte
var aussenring = null              # Aussenring.gd: der Kreis, zu dem das grosse Gleis gehoert
var ring_zug = null               # Zug auf dem Schienenkreis (RingZug.gd)
var ring_pfad: Dictionary = {}    # Weg fuer den Ausflug des grossen Zugs in den Kreis (Netz.ring_zug, Bahn.gd)
var neue_plots: Array = []       # [{id, name, kachel, groesse}] (vom Spieler angelegte Bauplaetze)
var objekt_groesse: Dictionary = {}  # id -> Kantenlaenge (geteilte Grundstuecke)
var teilung: Array = []         # geteilte Grundstuecke, siehe BuildingMap._teile_grundstueck()
var startplots: bool = false     # Grundstuecke zum Kaufen schon auf der Karte verteilt?
var grund_bis: int = 1980       # bis zu diesem Jahrzehnt sind neue Grundstuecke dazugekommen
var feldblock := false          # die vier Felder nebeneinander sind schon da
var entfernt: Array = []         # ids entfernter Bauplaetze
# Bruecken: linke obere Ecke (in Kacheln) des 2x2-Wasserfeldes; die Strasse liegt in der Mitte (y + 1)
const BRUECKEN := [Vector2(13, 5.5)]   # nur eine Bruecke ueber den Fluss (das 2x2-Bild wird auf 4 Kacheln gestreckt)
const BRUECKE_PFAD := "res://assets/landschaft/bruecke.png"
# Vordere Mauer mit ihren zwei Pfosten im Brueckenbild (Pixel): liegt noch einmal vor den Fahrzeugen
const BRUECKE_MAUER := [Vector2(126, 153), Vector2(127, 96), Vector2(145, 85), Vector2(164, 96), Vector2(164, 105), Vector2(192, 109), Vector2(240, 122), Vector2(288, 140), Vector2(336, 161), Vector2(384, 190), Vector2(432, 223), Vector2(480, 259), Vector2(526, 301), Vector2(540, 298), Vector2(559, 310), Vector2(559, 345), Vector2(521, 367), Vector2(521, 331), Vector2(480, 293), Vector2(432, 257), Vector2(384, 221), Vector2(336, 190), Vector2(288, 168), Vector2(240, 151), Vector2(192, 142), Vector2(153, 138), Vector2(153, 166)]
var bruecken_tiefe := -INF   # Sortierhoehe des Brueckenbilds: wer darueber faehrt, muss davor liegen

# So hoch liegt die gewoelbte Fahrbahn der alten Bruecke hier ueber der geraden Strasse (Welt-Pixel, am Bild gemessen); 0 = keine Bruecke
func bruecken_hub(kachel: Vector2) -> float:
	for b in BRUECKEN:
		var m: Vector2 = b + Vector2.ONE
		if absf(kachel.y - m.y) <= 0.5 and absf(kachel.x - m.x) < 2.2:
			return 16.0 * (1.0 - pow((kachel.x - m.x) / 2.2, 2.0))
	return 0.0

var luft: float = 1.0           # Luftverschmutzung 0..1 (aus dem CO2-Wert)
var _belastung: float = 1.0     # wie luft, aber bis 1.4 (fuer die Wolken)
var _blumen_mat: ShaderMaterial   # Blumen: am Anfang blass statt ganz grau (Wunsch des Nutzers 25.12.2026)
var _berg_mat: ShaderMaterial   # der grosse Berg: bei Smog matt, aber nie ganz grau, sonst passt er nicht zur Wiese
var _baum_mat: ShaderMaterial   # graue Baeume bei Smog (gemeinsam fuer alle Baeume)
var _dunst: CPUParticles2D      # Smog-Schleier in der Luft
var _dunst_stufe: int = -1
var _marker: Polygon2D
const KARTE_SPEICHER := "user://karte.save"
static var SIM := false   # Admin-Simulation: eigene neue Stadt, nichts lesen oder speichern
func hat_karte() -> bool:
	return not SIM and FileAccess.file_exists(KARTE_SPEICHER)

const PLAN_MIN := -RAND - 2
const PLAN_MAX := N + RAND + 1
# Bis zum Strich ganz aussen (Kartenrand.gd) darf Max bauen; das grosse Gleis liegt innerhalb (Wunsch des Nutzers 29.12.2026)
# Seit 30.12.2026 liegt der Strich ein gutes Stueck weiter draussen, die Karte war voll (Wunsch des Nutzers)
const BAULAND := Rect2i(-RAND - 16, -RAND - 54, N + 2 * RAND + 44, N + 2 * RAND + 74)   # oben und rechts auch um Gleisschleife und Huegelland (1.1.2027)
const SPIELFELD := Rect2i(-RAND - 14, -RAND - 18, N + 2 * RAND + 28, N + 2 * RAND + 36)   # dort suchen die Spiele einen Platz
var _ebene: Node2D             # Gebaeude + Landschaft, nach Tiefe sortiert
var verkehr: Node2D = null
var strassenbahn: Node2D = null   # Strassenbahn.gd, sobald das Projekt laeuft
var _gleis: Node2D = null
var _knoten: Dictionary = {}   # id -> Node2D
var boote: Node2D = null       # Boote.gd
var tiere: Node2D = null       # Tiere.gd
const Gartenwege := preload("res://scripts/Gartenwege.gd")
var vorgarten = preload("res://scripts/Vorgarten.gd").new(self)   # Gruenstreifen um staedtische Haeuser, Unipark
var gaerten: Dictionary = {}   # fertige Gaerten und Parks mit gemalten Wegen: id -> Bild
var _smoke_scene: PackedScene = null

func welt_groesse() -> Vector2:
	var n := float(N + 2 * RAND)
	return Vector2(n * KACHEL_B, n * KACHEL_H)

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	size = welt_groesse()
	_lege_karte_an()
	laden()
	Berg.ort = Berg.ORT   # Staedte vom ersten Tag des Bergs haben ihn noch am alten Platz
	for l in land:
		if str(l[0]) == "gebirge":
			Berg.ort = l[1]
	_marker = Polygon2D.new()
	_marker.color = Color(1, 1, 0.3, 0.45)
	_marker.z_index = 30
	_marker.visible = false
	add_child(_marker)
	for art in BODEN_FARBE.keys():
		var pfad: String = BODEN_PFAD % art
		if ResourceLoader.exists(pfad):
			_texturen[art] = load(pfad)
	if ResourceLoader.exists(SMOKE_SCENE):
		_smoke_scene = load(SMOKE_SCENE)
	var wmat := ShaderMaterial.new()
	var wsh := Shader.new()
	wsh.code = WASSER_SHADER
	wmat.shader = wsh
	material = wmat
	_baum_mat = ShaderMaterial.new()
	var bsh := Shader.new()
	bsh.code = STUFEN_SHADER
	_baum_mat.shader = bsh
	_blumen_mat = ShaderMaterial.new()
	_blumen_mat.shader = bsh
	_berg_mat = ShaderMaterial.new()
	_berg_mat.shader = bsh
	_gleis = Node2D.new()   # hier kommt das Gleis hinein: unter allen Gebaeuden
	add_child(_gleis)
	_schienen_bild = load("res://scripts/Schienen.gd").new()
	_schienen_bild.welt = self
	_gleis.add_child(_schienen_bild)
	_ebene = Node2D.new()
	_ebene.y_sort_enabled = true
	add_child(_ebene)
	verkehr = load("res://scripts/Verkehr.gd").new()   # Menschen und Autos
	verkehr.welt = self
	_ebene.add_child(verkehr)
	boote = load("res://scripts/Boote.gd").new()   # Boote auf dem Fluss
	boote.welt = self
	_ebene.add_child(boote)
	if not SIM:
		tiere = load("res://scripts/Tiere.gd").new()   # Tiere auf Wiese und im Wald, Voegel am Himmel
		tiere.welt = self
		_ebene.add_child(tiere)
	_baue_dunst()
	if land.is_empty():
		for l in LANDSCHAFT:
			land.append([l[0], l[1], l[2]])
	baue_landschaft()
	if ResourceLoader.exists(BRUECKE_PFAD):
		for b in BRUECKEN:
			var spr := _sprite(load(BRUECKE_PFAD), 2)
			spr.position = iso(b + Vector2(2, 2))
			# laengs ueber den Fluss auf doppelte Laenge ziehen, quer bleibt die Bruecke gleich breit
			var achsen := Transform2D(iso(Vector2(1, 0)) - iso(Vector2.ZERO), iso(Vector2(0, 1)) - iso(Vector2.ZERO), Vector2.ZERO)
			var streck: Transform2D = achsen * Transform2D(Vector2(2, 0), Vector2(0, 1), Vector2.ZERO) * achsen.affine_inverse()
			var mitte: Vector2 = iso(b + Vector2.ONE)
			streck.origin = mitte - streck.basis_xform(mitte)
			spr.transform = streck * spr.transform
			bruecken_tiefe = maxf(bruecken_tiefe, spr.position.y)
			var mauer := Polygon2D.new()
			mauer.texture = spr.texture
			mauer.uv = PackedVector2Array(BRUECKE_MAUER)
			mauer.polygon = PackedVector2Array(BRUECKE_MAUER.map(func(p): return p + spr.offset))
			mauer.transform = spr.transform
			mauer.position.y += 6.0   # nur fuer die Reihenfolge, das Bild bleibt an seiner Stelle
			mauer.offset = mauer.transform.affine_inverse().basis_xform(Vector2(0, -6.0))
			_ebene.add_child(mauer)
			_ebene.add_child(spr)

# Fluss (auf dem Bildschirm schraeg), Felder, Strassennetz mit Bruecke
func _lege_karte_an() -> void:
	for y in range(-RAND, N + RAND):
		for x in range(12, 16):   # der Fluss ist 4 Kacheln breit (Wunsch des Nutzers 23.12.2026)
			boden[Vector2i(x, y)] = "wasser"
		boden[Vector2i(11, y)] = "sand"
		boden[Vector2i(16, y)] = "sand"
		if y >= GRUEN_OST.position.y and y < GRUEN_OST.end.y:   # Ufer, kein Bauland
			boden[Vector2i(17, y)] = "sand"
	for i in range(-RAND, N + RAND):
		strassen[Vector2i(i, 6)] = true     # Hauptstrasse (mit Bruecke)
		if i >= 0:
			strassen[Vector2i(7, i)] = true     # Nord-Sued-Strasse (beginnt unter dem See)
		strassen[Vector2i(UFER_OST, i)] = true    # Ostufer-Strasse
	for x in range(RING_VON, 8):
		strassen[Vector2i(x, 11)] = true    # Altstadt-Strasse (endet an der Nord-Sued-Strasse, nicht am Fluss)
	for x in range(RING_VON, 8):
		strassen[Vector2i(x, 16)] = true    # Suedstrasse (endet an der Nord-Sued-Strasse) (Zufahrt fuer die Suedstadt)
	_platz_stempel()
	park_boden(true)
	gassen()
	hauptstrasse()
	for x in [5, 6]:   # hier steht Max' Bude, mit Abstand zum Werkzeugladen
		boden.erase(Vector2i(x, 11))
	for x in range(0, 7):   # Rathaus (4 x 4) links, daneben der Brunnenplatz
		for y in range(7, 11):
			if x >= 4:
				boden[Vector2i(x, y)] = "platz"
			else:
				boden.erase(Vector2i(x, y))
	for x in range(UFER_OST, RING_OST + 1):
		strassen[Vector2i(x, 13)] = true
	for i in range(13, N + 1):   # Werkstrassen: vor den Toren von Giesserei und Zementwerk
		strassen[Vector2i(N + 4, i)] = true
	for x in range(UFER_OST, RING_OST + 1):
		strassen[Vector2i(x, N)] = true
	# Ringstrasse im Umland: ein Bogen im Westen, einer im Osten (ueber den Fluss fuehrt nur die Hauptbruecke)
	for i in range(RING_VON, RING_BIS + 1):
		strassen[Vector2i(RING_VON, i)] = true
		strassen[Vector2i(RING_OST, i)] = true
	for i in range(RING_VON, RING_OST + 1):
		if i <= 9 or i >= UFER_OST:
			strassen[Vector2i(i, RING_VON)] = true
			strassen[Vector2i(i, RING_BIS)] = true
	# Zweiter Ring ganz draussen, auch ohne Bruecke ueber den Fluss
	for i in range(AUSSEN_VON, AUSSEN_BIS + 1):
		strassen[Vector2i(AUSSEN_VON, i)] = true
		strassen[Vector2i(AUSSEN_OST, i)] = true
	for i in range(AUSSEN_VON, AUSSEN_OST + 1):
		if i <= 9 or i >= UFER_OST:
			strassen[Vector2i(i, AUSSEN_VON)] = true
			strassen[Vector2i(i, AUSSEN_BIS)] = true

# Zwischen Universitaet und Unipark liegt keine Strasse, der Rathausplatz reicht bis zum Park (Wunsch des Nutzers 27.12.2026)
func park_boden(gross: bool) -> void:
	for x in range(-7, 0):
		var t := Vector2i(x, 11)
		strassen.erase(t)
		sperren.erase(t)
		if x >= -3:
			if gross:
				boden.erase(t)
			elif boden.get(t, "gras") == "gras":
				boden[t] = "platz"

# Die Allee hat zwei Fahrbahnen, jede nur in eine Richtung, und auf beiden Seiten Baeume (Vorgarten._allee). Sie liegt auf y 6 und 7
# zwischen Dom auf der einen, Rathaus und Universitaet auf der anderen Seite (Entscheidung des Nutzers 28.12.2026). Beim Aufbau
# liegt sie noch vor dem Unipark (y 16 und 17), dann rueckt Treffpunkte.allee_schieben alles dazwischen ein Feld nach vorne.
func haupt_y() -> int:
	return 6 if strassen.has(Vector2i(-6, 7)) or strassen.has(Vector2i(3, 7)) else 16

const HAUPT_VON := -8
const HAUPT_BIS := 7

func hauptstrasse() -> void:
	for x in range(HAUPT_VON + 1, HAUPT_BIS):
		strassen[Vector2i(x, 17)] = strassen.get(Vector2i(x, 16), true)

func ist_doppelt(x: int) -> bool:
	return x >= HAUPT_VON and x <= HAUPT_BIS and _fahrbar(Vector2i(x, haupt_y())) and _fahrbar(Vector2i(x, haupt_y() + 1))

# Faehrt man hier gegen die Einbahn?
func gegen_einbahn(k: Vector2i, s: Vector2i) -> bool:
	if not regeln["einbahn"].is_empty() and (regeln["einbahn"].get(k, s) != s or regeln["einbahn"].get(k + s, s) == -s):   # Max' Einbahnen
		return true
	var y: int = haupt_y()
	if s.y != 0 or absi(s.x) != 1 or k.y != y and k.y != y + 1:
		return false
	return ist_doppelt(k.x) and ist_doppelt(k.x + s.x) and s.x != (1 if k.y > y else -1)

# Beide Fahrbahnen sind eine Flaeche mit weisser Mittellinie, mit Radweg und Gehsteig (Asphalt) liegt ein Gruenstreifen dazwischen
func _zeichne_hauptstrasse() -> void:
	for x in range(HAUPT_VON, HAUPT_BIS):
		if not ist_doppelt(x) or not ist_doppelt(x + 1):
			continue
		var y: float = haupt_y() + 1.0
		if _modern(Vector2i(x, haupt_y())) or _modern(Vector2i(x + 1, haupt_y())):
			if x > HAUPT_VON and x + 1 < HAUPT_BIS:
				_fuelle(Vector2(x + 0.5, y - 0.1), Vector2(x + 1.5, y + 0.1), "gras_schoen", 1.2)
			continue
		var bel: String = "asphalt" if asphalt_hier(Vector2i(x, haupt_y())) else "strasse"
		_fuelle(Vector2(x + 0.5, y - 0.5), Vector2(x + 1.5, y + 0.5), bel)
		_stapel_zeichnen()
		for i in 2:
			draw_colored_polygon(_flaeche(Vector2(x + 0.58 + i * 0.5, y - 0.02), Vector2(x + 0.86 + i * 0.5, y + 0.02)), Color(0.86, 0.85, 0.78, 0.8))
	_stapel_zeichnen()

# Gassen zwischen den Wohnbloecken am Fluss (Wunsch des Nutzers 27.12.2026)
func gassen() -> void:
	for x in range(8, 11):
		for y in [10, 14]:
			strassen[Vector2i(x, y)] = true

# Durch die Mitte des Unipark geht Max zur Universitaet
func park_weg(t: Vector2i) -> bool:
	var h: Array = haus_flaechen.get("unipark", [])
	return not h.is_empty() and int(h[2]) == 5 and t.y >= h[0].y and t.y < h[0].y + 5 and (t.x == h[0].x + 2 or t.y == h[0].y and t.x >= h[0].x and t.x < h[0].x + int(h[1]))

# Liegt die Kachel in der Stadt von 1980 (und nicht im Umland)?
func im_kern(k: Vector2i) -> bool:
	return k.x >= -KERN_RAND and k.y >= -KERN_RAND and k.x < N + 2 + KERN_RAND and k.y < N + KERN_RAND

# Gepflasterter Platz vor Dom und Rathaus (ersetzt dort ein Stueck der Altstadt-Strasse)
func _platz_stempel() -> void:
	for x in range(0, 7):
		for y in range(10, 12):
			boden[Vector2i(x, y)] = "platz"
		strassen.erase(Vector2i(x, 11))

# Welt-Pixel -> Kachel (Umkehrung von iso)
func kachel_bei(p: Vector2) -> Vector2i:
	var n := float(N + 2 * RAND)
	var a := (p.x - n * KACHEL_B / 2.0) / (KACHEL_B / 2.0)
	var b := p.y / (KACHEL_H / 2.0) - 2.0 * RAND
	return Vector2i(floori((a + b) / 2.0), floori((b - a) / 2.0))

func kachel_gueltig(k: Vector2i) -> bool:
	return BAULAND.has_point(k) and not draussen_zu(k)

# Ausserhalb der alten Karte: auf dem grossen Gleis und im Fluss samt Ufer (dort nur gezeichnet) wird nicht gebaut
var _gleis_zu: Dictionary = {}

func draussen_zu(k: Vector2i) -> bool:
	if hochalm != null and hochalm.schlucht != null and (Hochalm.SCHLUCHT_FELD.has_point(k) or hochalm.im_gelaende(k)):
		return true
	if hochalm != null and (Hinterland.HUEGEL.has_point(Vector2(k)) or Hinterland.STEINE.has_point(Vector2(k))):
		return true
	if k.x >= -RAND and k.y >= -RAND and k.x < N + RAND and k.y < N + RAND:
		return false
	return _gleis_zu.has(k) or boden.get(Vector2i(k.x, clampi(k.y, -RAND, N + RAND - 1)), "gras") in ["wasser", "sand"]

# Draussen darf eine Strasse im rechten Winkel ueber das grosse Gleis (Wunsch des Nutzers 31.12.2026), nicht in der Kurve
func gleis_queren(k: Vector2i) -> bool:
	if not _gleis_zu.has(k) or aussenring == null or not BAULAND.has_point(k):
		return false
	if boden.get(Vector2i(k.x, clampi(k.y, -RAND, N + RAND - 1)), "gras") in ["wasser", "sand"]:
		return false
	var r: Vector2i = aussenring.laeuft_hier(k)
	if r == Vector2i.ZERO or strassen.has(k + r) or strassen.has(k - r):
		return false
	return strassen.has(k + Vector2i(r.y, r.x)) or strassen.has(k - Vector2i(r.y, r.x))

# Ein Bach fliesst auch draussen unter dem grossen Gleis durch (Wunsch des Nutzers 1.1.2027): quer darunter, nicht daran entlang
func bach_quert(k: Vector2i) -> bool:
	if not _gleis_zu.has(k) or aussenring == null or not BAULAND.has_point(k):
		return false
	if boden.get(Vector2i(k.x, clampi(k.y, -RAND, N + RAND - 1)), "gras") in ["wasser", "sand"]:
		return false
	var r: Vector2i = aussenring.laeuft_hier(k)
	return r != Vector2i.ZERO and not bach.has(k + r) and not bach.has(k - r)

# Umkehrung von iso()
func kachel_genau(p: Vector2) -> Vector2:
	var d: float = p.x / (KACHEL_B / 2.0) - float(N + 2 * RAND)
	var s: float = p.y / (KACHEL_H / 2.0) - 2.0 * RAND
	return Vector2(s + d, s - d) / 2.0

# Steht jemand an dieser Stelle auf dem grossen Gleis? (Bautrupp.gd)
func bahn_nah(p: Vector2) -> bool:
	if aussenring == null:
		return false
	var y: float = aussenring.y_bei(p)
	var q: float = (p - aussenring.punkt(y)).dot(aussenring.quer(y))
	return q > -0.5 and q < (1.7 if aussenring.doppelt(y) > 0.0 else 0.5) and p.distance_to(aussenring.punkt(y)) < 2.0

# Gelbe Markierung auf einer Kachel (Planungsmodus); Vector2i(-999, -999) = aus
func markiere(k: Vector2i) -> void:
	if _marker == null:
		return
	_marker.visible = kachel_gueltig(k)
	if _marker.visible:
		_marker.polygon = _flaeche(Vector2(k), Vector2(k) + Vector2.ONE)

# Strassen halten zwei Kacheln Abstand zum Wasser, nur geradewegs zu einer Bruecke geht es naeher heran (Wunsch des Nutzers 25.12.2026)
func zu_nah_am_wasser(k: Vector2i) -> bool:
	if boden.get(k, "gras") == "wasser":
		return false
	for d in VIER:
		for i in [1, 2]:
			var t: Vector2i = k + d * i
			if boden.get(t, "gras") == "wasser":
				if strassen.has(t):
					return false
				break
	for x in range(-2, 3):
		for y in range(-2, 3):
			if boden.get(k + Vector2i(x, y), "gras") == "wasser":
				return true
	return false

# Erste Kachel oestlich vom Flussufer (in alten Staenden liegt die Ostufer-Strasse noch direkt am Fluss)
func ufer_ende() -> int:
	return 17 if strassen.has(Vector2i(16, 0)) and strassen.has(Vector2i(16, 2)) else UFER_OST

# Werkzeug anwenden: strasse, strasse_weg, gras, wasser, feld, sand. Gibt true zurueck, wenn sich etwas aendert.
# Wanderwege gehen ueberall hin, wo Bauland ist, auch ueber die Berge und die Schlucht, nur nicht ins Wasser
const Wanderweg := preload("res://scripts/Wanderweg.gd")
var wanderwege: Dictionary = {}
var _wander_knoten: Array = []

func wander_ok(k: Vector2i) -> bool:
	return (BAULAND.has_point(k) or Wanderweg.im_berg(self, k)) and boden.get(k, "gras") != "wasser"

func wander_zeichnen() -> void:
	if _wander_knoten.is_empty():
		for berg_seite in [false, true]:
			var n: Node2D = Wanderweg.new()
			n.welt = self
			n.am_berg = berg_seite
			n.position = Vector2(0, mitte_y(Vector2(Hochalm.ORT), Hochalm.GROESSE, Hochalm.GROESSE) + 3.0 if berg_seite else -100000.0)
			_ebene.add_child(n)
			_wander_knoten.append(n)
	for n in _wander_knoten:
		n.queue_redraw()

func male(k: Vector2i, werkzeug: String) -> bool:
	if werkzeug == "wanderweg" or werkzeug == "wanderweg_weg":
		var neu: bool = werkzeug == "wanderweg"
		if neu == wanderwege.has(k) or neu and not wander_ok(k):
			return false
		if neu:
			wanderwege[k] = true
		else:
			wanderwege.erase(k)
		wander_zeichnen()
		return true
	if not kachel_gueltig(k) and not (werkzeug in ["strasse", "strasse_alt", "landstrasse"] and gleis_queren(k)) and not (werkzeug == "strasse_weg" and strassen.has(k)) \
			and not (werkzeug == "bach" and bach_quert(k)) and not (werkzeug == "bach_weg" and bach.has(k)):
		return false
	var geaendert := false
	if werkzeug in ["strasse", "strasse_alt", "landstrasse", "autobahn"] and not strassen.has(k) and zu_nah_am_wasser(k):
		return false
	match werkzeug:
		"gleis", "gleis_strom":
			var art: int = 2 if werkzeug == "gleis_strom" else 1
			if boden.get(k, "gras") != "wasser" and schienen.get(k, 0) != art:
				schienen[k] = art
				geaendert = true
		"gleis_weg":
			geaendert = schienen.erase(k)
			signale.erase(k)
		"strasse":   # neue Strasse (ab 1990 Asphalt mit Radweg und Gehsteig); macht auch alte Pflasterstrassen neu
			if not strassen.has(k) or strassen[k] is String and strassen[k] in ["pflaster", "parkplatz", "land"]:
				strassen[k] = true
				geaendert = true
		"strasse_alt":   # alte Pflasterstrasse, bleibt auch nach 1990 Pflaster
			if boden.get(k, "gras") != "wasser" and (not strassen.has(k) or typeof(strassen[k]) == TYPE_BOOL or ist_parkplatz(k) or ist_land(k)):
				strassen[k] = "pflaster"
				asphalt_neu.erase(k)
				eng.erase(k)
				geaendert = true
		"landstrasse":   # dunkler Asphalt ohne Gehsteig, runde Kanten (Wunsch des Nutzers 1.1.2027)
			if boden.get(k, "gras") != "wasser" and not bahn_pflaster.has(k) and not ist_land(k) and (not strassen.has(k) or typeof(strassen[k]) == TYPE_BOOL or ist_parkplatz(k) or _pflaster(k)):
				strassen[k] = "land"
				asphalt_neu.erase(k)
				sandpark.erase(k)
				geaendert = true
		"bruecke":   # moderne Bruecke ab 2000: Strasse ueber Wasser
			if boden.get(k, "gras") == "wasser" and not strassen.has(k):
				strassen[k] = "bruecke"
				geaendert = true
		"autobahn":
			if boden.get(k, "gras") != "wasser" and not _ist_autobahn(k):
				strassen[k] = "autobahn"
				geaendert = true
		"parkplatz", "parkplatz_sand":   # auch auf einer doppelten Strasse; eine einzelne Strasse bleibt frei
			var sand: bool = werkzeug == "parkplatz_sand"
			if ist_parkplatz(k):   # nur der Belag wechselt
				geaendert = sandpark.has(k) != sand
			if boden.get(k, "gras") != "wasser" and not schienen.has(k) and (geaendert or not ist_parkplatz(k)) and (not strassen.has(k) or ist_parkplatz(k) or _doppelt(k)):
				strassen[k] = "parkplatz"
				if sand:
					sandpark[k] = true
				else:
					sandpark.erase(k)
				wege.erase(k)
				radwege.erase(k)
				geaendert = true
		"strasse_weg":
			if kreuz_felder.has(k):   # mit der Strasse geht auch die Ueber- oder Unterfuehrung
				for a in kreuzung.keys():
					for i in int(kreuzung[a][2]):
						if a + (kreuzung[a][1] as Vector2i) * i == k:
							kreuzung.erase(a)
							break
				kreuz_auffrischen()
			asphalt_neu.erase(k)
			eng.erase(k)
			geaendert = strassen.erase(k)
		"pfad":
			if boden.get(k, "gras") != "wasser" and not wege.has(k):
				wege[k] = true
				geaendert = true
				_bank_ruecken(k)
		"pfad_asphalt":   # auch ein Sandweg wird so asphaltiert
			if boden.get(k, "gras") != "wasser" and typeof(wege.get(k)) != TYPE_STRING:
				wege[k] = "asphalt"
				geaendert = true
				_bank_ruecken(k)
		"pfad_weg":
			geaendert = wege.erase(k)
			_bank_ruecken(k)
		"radweg":
			if boden.get(k, "gras") != "wasser" and not radwege.has(k) and not strassen.has(k) and not wege.has(k) and not schienen.has(k):
				radwege[k] = true
				geaendert = true
		"radweg_weg":
			geaendert = radwege.erase(k)
		"bach":
			if boden.get(k, "gras") != "wasser" and not bach.has(k) and not ist_parkplatz(k) and not _ist_autobahn(k):
				bach[k] = true
				geaendert = true
		"bach_weg":
			geaendert = bach.erase(k)
		"gras":
			geaendert = boden.erase(k)
			geaendert = bach.erase(k) or geaendert
		_:
			if boden.get(k, "gras") != werkzeug:
				boden[k] = werkzeug
				if werkzeug == "wasser":
					bach.erase(k)
				geaendert = true
	if geaendert:
		queue_redraw()
		if _schienen_bild != null:
			_schienen_bild.queue_redraw()
		if werkzeug.begins_with("pfad"):
			baue_landschaft()   # Zugaenge zu den Haeusern neu zeichnen
		if werkzeug in ["strasse", "parkplatz", "parkplatz_sand", "bruecke", "wasser", "bach", "gleis", "gleis_strom"]:
			var i := land_index_bei(k)
			if i >= 0 and not land_fest(i):
				land.remove_at(i)
				baue_landschaft()
	return geaendert

func speichern() -> void:
	if SIM:
		return
	var f := FileAccess.open(KARTE_SPEICHER, FileAccess.WRITE)
	if f != null:
		f.store_var({"v": 1, "stempel": 1, "welt": 8, "haus_bloecke": haus_bloecke_fertig, "haus_v": 2, "boden": boden, "strassen": strassen, "wege": wege, "radwege": radwege, "schienen": schienen, "land": land, "objekt_pos": objekt_pos, "neue_plots": neue_plots, "entfernt": entfernt, "objekt_groesse": objekt_groesse, "teilung": teilung, "startplots": startplots, "grund_bis": grund_bis, "feldblock": feldblock, "schraeg": schraeg, "prellbock": prellbock, "sperren": sperren, "signale": signale, "sandpark": sandpark, "asphalt_neu": asphalt_neu, "eng": eng, "bach": bach, "kreuzung": kreuzung, "wanderwege": wanderwege, "regeln": regeln, "stromnetz": stromnetz})
		f.close()

# Alles, was man in "Stadt planen" aendern kann, zum Merken und Zuruecknehmen (Schritt fuer Schritt)
func plan_stand() -> Dictionary:
	return {"boden": boden.duplicate(true), "strassen": strassen.duplicate(true), "wege": wege.duplicate(true), "radwege": radwege.duplicate(true), "schienen": schienen.duplicate(true), "land": land.duplicate(true), "schraeg": schraeg.duplicate(true), "prellbock": prellbock.duplicate(), "sperren": sperren.duplicate(), "signale": signale.duplicate(), "sandpark": sandpark.duplicate(), "asphalt_neu": asphalt_neu.duplicate(), "eng": eng.duplicate(), "bach": bach.duplicate(), "kreuzung": kreuzung.duplicate(), "wanderwege": wanderwege.duplicate(), "regeln": regeln.duplicate(true), "stromnetz": stromnetz.duplicate(true)}

func plan_setze(stand: Dictionary) -> void:
	boden = stand["boden"].duplicate(true)
	strassen = stand["strassen"].duplicate(true)
	wege = stand["wege"].duplicate(true)
	radwege = stand["radwege"].duplicate(true)
	schienen = stand["schienen"].duplicate(true)
	land = stand["land"].duplicate(true)
	schraeg = stand["schraeg"].duplicate(true)
	prellbock = stand["prellbock"].duplicate()
	sperren = stand["sperren"].duplicate()
	signale = stand["signale"].duplicate()
	sandpark = stand.get("sandpark", {}).duplicate()
	asphalt_neu = stand["asphalt_neu"].duplicate()
	eng = stand["eng"].duplicate()
	bach = stand["bach"].duplicate()
	kreuzung = stand["kreuzung"].duplicate()
	kreuz_auffrischen()
	wanderwege = stand["wanderwege"].duplicate()
	regeln = stand.get("regeln", Regeln.LEER).duplicate(true)
	stromnetz = stand.get("stromnetz", Stromnetz.LEER).duplicate(true)
	if strom != null:
		strom.neu()
	wander_zeichnen()
	if verkehr != null:
		verkehr.sperren_setzen()
	queue_redraw()
	if _schienen_bild != null:
		_schienen_bild.queue_redraw()
	baue_landschaft()
	speichern()

func laden() -> void:
	if SIM or not FileAccess.file_exists(KARTE_SPEICHER):
		return
	var f := FileAccess.open(KARTE_SPEICHER, FileAccess.READ)
	if f == null:
		return
	var d = f.get_var()
	f.close()
	if d is Dictionary and int(d.get("v", 0)) == 1 and d.get("boden") is Dictionary and d.get("strassen") is Dictionary:
		var neu_boden: Dictionary = boden
		var neu_strassen: Dictionary = strassen
		boden = d["boden"]
		strassen = d["strassen"]
		if int(d.get("welt", 1)) < 2:   # groessere Karte: Fluss und Strassen ins neue Land verlaengern
			for k in neu_boden.keys():
				if (k.x >= 24 or k.y >= 24) and not boden.has(k):
					boden[k] = neu_boden[k]
			for k in neu_strassen.keys():
				if k.x >= 24 or k.y >= 24:
					strassen[k] = true
		wege = d.get("wege", {})
		radwege = d.get("radwege", {})
		schienen = d.get("schienen", {})
		prellbock = d.get("prellbock", {})
		sperren = d.get("sperren", {})
		signale = d.get("signale", {})
		sandpark = d.get("sandpark", {})
		asphalt_neu = d.get("asphalt_neu", {})
		eng = d.get("eng", {})
		bach = d.get("bach", {})
		kreuzung = d.get("kreuzung", {})
		kreuz_auffrischen()
		wanderwege = d.get("wanderwege", {})
		regeln = Regeln.LEER.duplicate(true)
		regeln.merge(d.get("regeln", {}), true)
		stromnetz = Stromnetz.LEER.duplicate(true)
		stromnetz.merge(d.get("stromnetz", {}), true)
		var sg = d.get("schraeg", {})
		schraeg = {"strasse": {}, "pfad": {}, "gleis": {}, "radweg": {}}
		if sg is Dictionary:
			for art in schraeg:
				schraeg[art] = sg.get(art, {})
		if _schienen_bild != null:
			_schienen_bild.queue_redraw()
		haus_bloecke_fertig = bool(d.get("haus_bloecke", false)) and int(d.get("haus_v", 1)) >= 2   # alte Siedlungen ziehen nach draussen um
		if d.get("land") is Array:
			land = d["land"]
		objekt_pos = d.get("objekt_pos", {})
		neue_plots = d.get("neue_plots", [])
		entfernt = d.get("entfernt", [])
		objekt_groesse = d.get("objekt_groesse", {})
		teilung = d.get("teilung", [])
		startplots = bool(d.get("startplots", false))
		grund_bis = int(d.get("grund_bis", 1980))
		feldblock = bool(d.get("feldblock", false))
		if int(d.get("welt", 1)) < 3:   # See (mit Bach) und Bauernhof gibt es zu Beginn nicht mehr
			for i in range(land.size() - 1, -1, -1):
				if str(land[i][0]) in ["see", "bauernhof_felder"]:
					land.remove_at(i)
			for y in [-4, -3]:
				boden[Vector2i(11, y)] = "sand"
		if int(d.get("welt", 1)) < 4:   # die braunen Start-Felder gibt es nicht mehr
			for x in range(-4, 6):
				for y in range(11, 21):
					var start_feld: bool = (x >= 1 and y >= 17) or (x < 0 and y < 16)
					if start_feld and boden.get(Vector2i(x, y), "") == "feld":
						boden.erase(Vector2i(x, y))
		if int(d.get("welt", 1)) < 5:   # Berg und Felsen der Startkarte gibt es nicht mehr
			for i in range(land.size() - 1, -1, -1):
				var id: String = str(land[i][0])
				if id == "berg" or (id == "felsen" and (land[i][1] as Vector2i) in [Vector2i(19, 0), Vector2i(22, 2)]):
					land.remove_at(i)
		if int(d.get("welt", 1)) < 6:   # Waelder gibt es zu Beginn nicht mehr
			for i in range(land.size() - 1, -1, -1):
				var wid: String = str(land[i][0])
				if wid in ["wald", "huegel_wald"] or (wid.begins_with("baum") and (land[i][1] as Vector2i) in ALTE_WAELDER):
					land.remove_at(i)
		if int(d.get("stempel", 0)) < 1:
			_platz_stempel() # aeltere Spielstaende bekommen den neuen Platz dazu
		if int(d.get("welt", 1)) < 7:   # Felsen und Tannen am neuen Berg
			pass
		if int(d.get("welt", 1)) < 8:   # Umland: Fluss und Strassen ins neue Land verlaengern
			for k in neu_boden.keys():
				if not im_kern(k) and not boden.has(k):
					boden[k] = neu_boden[k]
			for k in neu_strassen.keys():
				if not im_kern(k):
					strassen[k] = true
		_feste_ergaenzen()

# Zurueck auf die Standard-Karte
func zuruecksetzen() -> void:
	if not SIM and FileAccess.file_exists(KARTE_SPEICHER):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(KARTE_SPEICHER))
	boden.clear()
	strassen.clear()
	wege.clear()
	radwege.clear()
	bach.clear()
	schienen.clear()
	haus_bloecke_fertig = false
	land.clear()
	objekt_pos.clear()
	neue_plots.clear()
	entfernt.clear()
	objekt_groesse.clear()
	teilung.clear()
	startplots = false
	grund_bis = 1980
	feldblock = false
	for l in LANDSCHAFT:
		land.append([l[0], l[1], l[2]])
	if _ebene != null:
		baue_landschaft()
	_lege_karte_an()
	queue_redraw()

# Kachel-Koordinate -> Welt-Pixel
# Umkehrung von iso()
func kachel_von(p: Vector2) -> Vector2:
	var a: float = p.x / (KACHEL_B / 2.0) - float(N + 2 * RAND)
	var b: float = p.y / (KACHEL_H / 2.0) - 2.0 * RAND
	return Vector2(a + b, b - a) / 2.0

func iso(k: Vector2) -> Vector2:
	var n := float(N + 2 * RAND)
	return Vector2((k.x - k.y) * KACHEL_B / 2.0 + n * KACHEL_B / 2.0, (k.x + k.y + 2 * RAND) * KACHEL_H / 2.0)

# Untere Spitze eines Grundstuecks (Sortier- und Ankerpunkt der Bilder)
# tiefe = Kantenlaenge in y-Richtung (0 = quadratisch); nur leere Grundstuecke sind rechteckig
func unten(kachel: Vector2i, groesse: int, tiefe: int = 0) -> Vector2:
	return iso(Vector2(kachel) + Vector2(groesse, tiefe if tiefe > 0 else groesse))

# ---- Was wird vor wem gezeichnet? (Wunsch des Nutzers 29.12.2026) ----
# Alles zaehlt mit der Mitte seiner Flaeche. Bei quadratischen Flaechen stimmt die Reihenfolge damit von selbst; mit der
# vordersten Ecke (so war es frueher) musste jeder, der seitlich vorbeigeht, nach vorne springen und landete vor
# Haltestellen, Leuten und Autos, die naeher stehen. Bei laenglichen Flaechen gilt die vordere der beiden Seitenecken.
func mitte_y(a: Vector2, g: float, tiefe: float) -> float:
	return iso(a).y + maxf(g, tiefe) * KACHEL_H / 2.0

# Sortierhoehe eines Gebaeudes: es liegt in einer Huelle, die in der Mitte des Grundstuecks steht
func tiefe_von(n: Node2D) -> float:
	if n.get_parent() != _ebene:   # auf dem Berg: gleich hinter ihm dran
		for b in [berg, hochalm]:
			if b != null and n.get_parent().get_parent() == b.oben:
				return b.position.y
	return n.position.y if n.get_parent() == _ebene else (n.get_parent() as Node2D).position.y

# Sortierpunkt um `hub` nach oben, das Bild bleibt, wo es ist
func _sortier_hoch(n: Node2D, hub: float) -> void:
	n.position.y -= hub
	if n is Sprite2D:
		n.set_meta("off_orig", n.offset.y)
		n.offset.y += hub / n.scale.y
	else:
		for c in n.get_children():
			if c is Node2D:
				c.position.y += hub / n.scale.y

# So weit liegt der Fuss des Bildes unter dem Sortierpunkt (in Pixeln des Bildes)
func fuss_tief(n: Node2D) -> float:
	return n.offset.y - float(n.get_meta("off_orig")) if n is Sprite2D and n.has_meta("off_orig") else 0.0

# Umriss eines Gebaeudes (fuer Klickflaeche, Ring, Pfeil): Grundstueck plus Gebaeudehoehe
func flaeche_rect(kachel: Vector2i, groesse: int, tiefe: int = 0) -> Rect2:
	var u := unten(kachel, groesse, tiefe)
	var seiten: float = (groesse + (tiefe if tiefe > 0 else groesse)) / 2.0
	var b: float = seiten * KACHEL_B
	var h: float = seiten * KACHEL_H + seiten * KACHEL_B * 0.5
	return Rect2(u.x - groesse * KACHEL_B / 2.0, u.y - h, b, h)

func _flaeche(a: Vector2, b: Vector2) -> PackedVector2Array:
	var mx: float = float(N + 2 * RAND) * KACHEL_B / 2.0   # wie iso(), viermal auf einmal
	var hb: float = KACHEL_B / 2.0
	var hh: float = KACHEL_H / 2.0
	var r: float = 2.0 * RAND
	return PackedVector2Array([Vector2((a.x - a.y) * hb + mx, (a.x + a.y + r) * hh), Vector2((b.x - a.y) * hb + mx, (b.x + a.y + r) * hh),
		Vector2((b.x - b.y) * hb + mx, (b.x + b.y + r) * hh), Vector2((a.x - b.y) * hb + mx, (a.x + b.y + r) * hh)])

# Natuerliches Ufer: wellige Sandkante ins Wasser und in die Wiese, dazu Schaum, Steine und Schilf.
# Die Welle haengt nur von der Lage ab, darum passen Nachbarkacheln nahtlos zusammen.
func _welle(t: float, linie: float) -> float:
	return 0.13 + 0.06 * sin(t * 4.3 + linie * 1.7) + 0.04 * sin(t * 9.7 + linie * 3.1) + 0.025 * sin(t * 21.0 + linie)

# Gruenstreifen zwischen dem Fluss und den Wohnblocks der Innenstadt, eine Kachel breit (Wunsch des Nutzers 25.12.2026).
# Im Spiel bleibt es Ufer ("sand": kein Bauland), nur das Bild ist Wiese mit Baeumen, Blumen und Baenken.
const GRUENSTREIFEN := Rect2i(11, -1, 1, 18)
const GRUEN_OST := Rect2i(16, -1, 2, 29)   # drueben zwei Kacheln breit, bis zur Ostufer-Strasse
const GRUEN_FOLGE := ["baum_laub", "beet_wildblumen", "bank", "", "baum_laub", "beet_tulpen", ""]
const GRUEN_MASS := {"baum_laub": 0.8, "bank": 1.0, "beet_wildblumen": 0.75, "beet_tulpen": 0.75}
var _gruen_knoten: Array = []
var bagger_felder: Dictionary = {}   # hier arbeiten gerade die Bagger am Fluss (Auftraege.gd): keine Baeume und Baenke
var _gruen_stand := []

func _im_gruenstreifen(k: Vector2i) -> bool:
	return (GRUENSTREIFEN.has_point(k) or GRUEN_OST.has_point(k)) and boden.get(k, "gras") == "sand"

func _setze_gruenstreifen() -> void:
	var neu: Array = []
	var felder: Array = range(GRUENSTREIFEN.size.y).map(func(i): return [GRUENSTREIFEN.position + Vector2i(0, i), i])
	felder.append_array(range(GRUEN_OST.size.y).map(func(i): return [GRUEN_OST.position + Vector2i(1 if i % 3 == 0 else 0, i), i + 3]))
	for f in felder:
		var k: Vector2i = f[0]
		var was: String = GRUEN_FOLGE[int(f[1]) % GRUEN_FOLGE.size()]
		if was == "" or bagger_felder.has(k) or not _im_gruenstreifen(k) or strassen.has(k) or wege.has(k) or radwege.has(k) or schienen.has(k) or land_index_bei(k) >= 0:
			continue
		if (rand_belegt.is_valid() and rand_belegt.call(k)) or strassen.has(k + Vector2i(0, 1)) or strassen.has(k + Vector2i(0, -1)):
			continue
		neu.append([was, k])
	if neu == _gruen_stand:
		return
	_gruen_stand = neu
	for n in _gruen_knoten:
		if is_instance_valid(n):
			n.queue_free()
	_gruen_knoten.clear()
	for e in neu:
		var kn: Node2D = _zeige_landschaft(e[0], e[1], 1)
		var m: float = GRUEN_MASS[e[0]]
		kn.scale *= m
		_gruen_knoten.append(kn)

func _zeichne_ufer() -> void:
	var seiten := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	for k in boden.keys():
		var art: String = boden[k]
		if art != "wasser" and art != "sand":
			continue
		for n in seiten:
			var nachbar: String = boden.get(k + n, "gras")
			if art == "wasser" and nachbar != "wasser":
				if nachbar == "gras" and not strassen.has(k + n) and not GRUENSTREIFEN.has_point(k + n) and not GRUEN_OST.has_point(k + n):   # Sandstrand auch am Wiesenufer
					var v := Vector2(n)
					var mitte := Vector2(k + n) + Vector2(0.5, 0.5) - v * 0.25
					var halb := Vector2(0.25, 0.5) if n.x != 0 else Vector2(0.5, 0.25)
					_fuelle(mitte - halb, mitte + halb, "sand")
					_strand_rand(k + n, -n)
				_ufer_kante(k, n, false)   # Sand ragt ins Wasser
			elif art == "sand" and nachbar == "gras" and not strassen.has(k + n) and not strassen.has(k):
				_ufer_kante(k + n, -n, true)   # Sand franst in die Wiese aus

# Kleines Flusskraftwerk: Das Ufer laeuft oben und unten als Landzunge in den Fluss aus, sonst steht das Grundstueck
# mit gerader Kante im Wasser (Wunsch des Nutzers 25.12.2026). Masse in Kacheln ab der Ecke des Grundstuecks:
# wo im Bild kleinwasser_1.png das gemalte Wasser anfaengt und aufhoert.
var klein_wehre: Dictionary = {}   # id -> Kachel
const WEHR_ZUNGEN := [
	[Vector2(0.0, -1.5), Vector2(0.12, -1.05), Vector2(0.42, -0.6), Vector2(0.72, -0.12), Vector2(0.72, 0.5), Vector2(0.95, 3.5),
		Vector2(0.98, 4.1), Vector2(0.7, 4.5), Vector2(0.32, 4.95), Vector2(0.1, 5.35), Vector2(0.0, 5.7)],
	[Vector2(4.0, -1.7), Vector2(3.75, -1.25), Vector2(3.2, -0.85), Vector2(2.55, -0.55), Vector2(2.08, -0.1), Vector2(2.2, 0.6), Vector2(3.0, 3.5),
		Vector2(3.0, 4.1), Vector2(3.3, 4.55), Vector2(3.72, 4.95), Vector2(3.9, 5.4), Vector2(4.0, 5.7)],
]

func _zeichne_wehr_ufer() -> void:
	for id in klein_wehre:
		var k := Vector2(klein_wehre[id])
		for seite in 2:
			var innen: float = 0.0 if seite == 0 else 4.0   # hier liegt das feste Ufer
			var ein: float = 1.0 if seite == 0 else -1.0     # zur Flussmitte
			var ecken: Array = WEHR_ZUNGEN[seite]
			var linie: Array = []
			for i in ecken.size() - 1:   # weiche Kurve durch die Punkte
				for s in 6:
					linie.append((ecken[i] as Vector2).cubic_interpolate(ecken[i + 1], ecken[maxi(i - 1, 0)], ecken[mini(i + 2, ecken.size() - 1)], s / 6.0))
			linie.append(ecken[ecken.size() - 1])
			var strand: Array = []
			var wiese: Array = []
			for p in linie:
				var welle: float = _welle(p.y + k.y, innen + 3.0)
				var schmal: float = clampf(absf(p.x - innen) / 0.4, 0.0, 1.0)
				strand.append(Vector2(p.x + ein * (welle + 0.1) * schmal, p.y))
				wiese.append(Vector2(lerpf(innen, p.x - ein * (welle - 0.1) * 1.4, smoothstep(0.0, 0.5, absf(p.x - innen))), p.y))
			for teil in [[strand, "sand"], [wiese, "gras_schoen"]]:
				var rand: Array = teil[0]
				var tex: Texture2D = _texturen.get(TEXTUR_VON.get(teil[1], teil[1]))
				for i in rand.size() - 1:
					var pts := PackedVector2Array()
					var uvs := PackedVector2Array()
					for e in [Vector2(innen, rand[i].y), rand[i], rand[i + 1], Vector2(innen, rand[i + 1].y)]:
						pts.append(iso(k + e))
						uvs.append((k + e) / TEXTUR_KACHELN)
					if tex != null:
						_form(pts, Color(0.82, 1.18, 0.78) if teil[1] == "gras_schoen" else Color.WHITE, uvs, tex)
					else:
						_form(pts, BODEN_FARBE[teil[1]])
			for i in strand.size() - 1:
				var a: Vector2 = k + strand[i]
				var b: Vector2 = k + strand[i + 1]
				_linie(iso(a), iso(b), Color(0.82, 0.86, 0.80, 0.75), 2.0)   # Schaum
				_linie(iso(a + Vector2(ein * 0.07, 0)), iso(b + Vector2(ein * 0.07, 0)), Color(0.20, 0.30, 0.32, 0.35), 4.0)
				var y: float = strand[i].y
				if absf(strand[i].x - innen) < 0.12 or (y > 0.1 and y < 3.9):
					continue
				var ort: Vector2 = iso(k + (strand[i] as Vector2).lerp(wiese[i], 0.35))
				if i % 6 == 1:   # Steine
					var g := 4.0 + float((i * 5 + seite) % 5)
					_kreis(ort, g, Color(0.45, 0.43, 0.39))
					_kreis(ort + Vector2(-1.5, -1.5), g * 0.65, Color(0.66, 0.64, 0.58))
				elif i % 6 == 4:   # Schilf
					for h in 7:
						_linie(ort + Vector2(h * 4 - 12, 0), ort + Vector2(h * 5 - 15, -14 - (h * 5 + i) % 12), Color(0.33, 0.47, 0.18), 2.5)

# Unregelmaessiger Uebergang vom Strand in die Wiese (mitten in der Kachel k; n zeigt zum Wasser)
func _strand_rand(k: Vector2i, n: Vector2i) -> void:
	var v := Vector2(n)
	var laengs := Vector2(absf(v.y), absf(v.x))
	var start := Vector2(k) + Vector2(0.5, 0.5) - laengs * 0.5
	var tex: Texture2D = _texturen.get("sand")
	for i in 8:
		var a: Vector2 = start + laengs * (i / 8.0)
		var b: Vector2 = start + laengs * ((i + 1) / 8.0)
		var ta: float = a.y if n.x != 0 else a.x
		var tb: float = b.y if n.x != 0 else b.x
		var ecken := [a, b, b - v * _welle(tb, 0.5) * 0.8, a - v * _welle(ta, 0.5) * 0.8]
		var pts := PackedVector2Array()
		var uvs := PackedVector2Array()
		for e in ecken:
			pts.append(iso(e))
			uvs.append(e / TEXTUR_KACHELN)
		if tex != null:
			_form(pts, Color.WHITE, uvs, tex)
		else:
			_form(pts, BODEN_FARBE["sand"])

# Kante der Kachel k auf der Seite n; der Sand waechst von dort in die Kachel k hinein
func _ufer_kante(k: Vector2i, n: Vector2i, wiese: bool) -> void:
	var v := Vector2(n)
	var laengs := Vector2(absf(v.y), absf(v.x))
	var start := Vector2(k) + Vector2(maxf(v.x, 0.0), maxf(v.y, 0.0))
	var linie: float = start.x if n.x != 0 else start.y + 100.0
	var rand_punkte: Array = []
	var innen: Array = []
	for i in 9:
		var e: Vector2 = start + laengs * (i / 8.0)
		var t: float = e.y if n.x != 0 else e.x
		var w: float = _welle(t, linie) * (1.3 if wiese else 1.0)
		rand_punkte.append(e)
		innen.append(e - v * w)
	for i in 8:
		var ecken := [rand_punkte[i], rand_punkte[i + 1], innen[i + 1], innen[i]]
		var pts := PackedVector2Array()
		var uvs := PackedVector2Array()
		for e in ecken:
			pts.append(iso(e))
			uvs.append(e / TEXTUR_KACHELN)
		var tex: Texture2D = _texturen.get("sand")
		if tex != null:
			_form(pts, Color.WHITE, uvs, tex)
		else:
			_form(pts, BODEN_FARBE["sand"])
		if not wiese:
			_linie(iso(innen[i]), iso(innen[i + 1]), Color(0.82, 0.86, 0.80, 0.75), 2.0)   # Schaum
			_linie(iso(innen[i] - v * 0.07), iso(innen[i + 1] - v * 0.07), Color(0.20, 0.30, 0.32, 0.35), 4.0)
	# Steine und Schilfbueschel
	var z: int = posmod(k.x * 53 + k.y * 29 + n.x * 7 + n.y * 13, 97)
	for i in 3:
		var t := float((z + i * 31) % 80) / 90.0 + 0.05
		var ort: Vector2 = start + laengs * t - v * _welle((start + laengs * t).y if n.x != 0 else (start + laengs * t).x, linie) * 0.8
		var pos := iso(ort)
		if (z + i) % 3 == 0:
			for h in 5:
				_linie(pos + Vector2(h * 3 - 6, 0), pos + Vector2(h * 4 - 8, -9 - (h * 5 + z) % 7), Color(0.36, 0.38, 0.18), 2.0)
		else:
			var r := 2.0 + float((z + i * 5) % 4)
			_kreis(pos, r, Color(0.45, 0.43, 0.39))
			_kreis(pos + Vector2(-1, -1), r * 0.6, Color(0.62, 0.60, 0.55))

var asphalt := false
var asphalt_neu: Dictionary = {}   # selbst gekaufte "Neue Strasse": gleich Asphalt, schon ab 1980 (Wunsch des Nutzers 28.12.2026)

func _belag() -> String:
	return "asphalt" if asphalt or not asphalt_neu.is_empty() else "strasse"

# Stadt-Projekt "Neuer Strassenbelag" (Wunsch des Nutzers 27.12.2026): von der Innenstadt nach aussen, 0 bis 1 fertig.
# In der Innenstadt bleibt das Pflaster.
const INNENSTADT := Rect2i(-7, 0, 18, 17)
var asphalt_weite := 0.0
const AUTOFREI_HELL := 1.7

func setze_asphalt(anteil: float) -> void:
	var weit: float = 0.0 if anteil <= 0.0 else (999.0 if anteil >= 1.0 else 12.0 + 45.0 * anteil)
	if weit != asphalt_weite:
		asphalt_weite = weit
		asphalt = weit > 0.0
		queue_redraw()

# Stadt-Projekt "Autofreie Innenstadt": hier fahren nur Raeder und die Strassenbahn, helleres Pflaster
var autofrei: Dictionary = {}

func setze_autofrei(felder: Array) -> void:
	if felder.size() == autofrei.size() and autofrei.has_all(felder):
		return
	autofrei = {}
	for k in felder:
		autofrei[k] = true
	queue_redraw()

# Wo die Strassenbahn faehrt, bleibt das alte Pflaster (Wunsch des Nutzers 30.12.2026)
var bahn_pflaster: Dictionary = {}

func setze_bahn_pflaster(felder: Array) -> void:
	if felder.size() == bahn_pflaster.size() and bahn_pflaster.has_all(felder):
		return
	bahn_pflaster = {}
	for k in felder:
		bahn_pflaster[k] = true
	queue_redraw()

func asphalt_hier(k: Vector2i) -> bool:
	if bahn_pflaster.has(k) or _pflaster(k):
		return false
	if ist_land(k):
		return true
	return asphalt_neu.has(k) or asphalt and not INNENSTADT.has_point(k) and Vector2(k).distance_to(Vector2(INNENSTADT.get_center())) <= asphalt_weite

# Weisse Striche in der Mitte; an Kreuzungen bleibt die Flaeche frei
func _mittelstreifen(k: Vector2i, m: Vector2) -> void:
	if regeln["einbahn"].has(k):   # Einbahn: nur eine Spur, statt der Linie Pfeile
		return
	var arme: Array = arme_von(k)
	if arme.size() > 2:
		return
	for n in arme:
		var nv := Vector2(n)
		var quer := Vector2(absf(nv.y), absf(nv.x)) * 0.018
		var a := m + nv * 0.14 - quer
		var b := m + nv * 0.36 + quer
		_form(_flaeche(Vector2(minf(a.x, b.x), minf(a.y, b.y)), Vector2(maxf(a.x, b.x), maxf(a.y, b.y))), Color(0.9, 0.9, 0.85))

# Autobahn (ab 2000, Max malt sie): ganze Kachel Asphalt mit Randlinien und gelber Mittellinie.
# Parkplatz: eigene Strassenart (Werkzeug "parkplatz"), ganze Kachel Belag mit Buchten und Autos.
# Die Autos darauf sind eigene Knoten (Parken.gd)

# 45-Grad-Stuecke (Rechtsklick auf Strasse, Weg oder Gleis, Wunsch des Nutzers 22.12.2026):
# schraege Verbindungen werden eigens gemerkt, damit gemalte Treppen nicht von selbst schraeg werden.
# Je Art: Kachel -> [Richtungen zur schraegen Nachbarkachel]
var schraeg := {"strasse": {}, "pfad": {}, "gleis": {}, "radweg": {}}
var gleis_boegen: Array = []       # Weichen am Schienenkreis: {"punkte", "strom"} (Netz._ring_anschluss)
var gleis_ohne: Dictionary = {}    # Felder unter diesen Weichen, dort zeichnet Schienen.gd nichts anderes
# S-Bahnhof und Park-and-ride: Im Bild laufen Gleise in y-Richtung durch (Kacheln ab der linken Ecke, das erste ist frei). Eigene Schienen schliessen vorn und hinten
# direkt daran an (Wunsch des Nutzers 25.12.2026)
const BAHNHOF_GLEISE := {"sbahn": [1, 2], "parkride": [0]}
const GLEIS_SCHUB := -0.25
const BAHNHOF_SCHUB := 0.16   # Moderner Bahnhof: das grosse Gleis laeuft zwischen den Bahnsteigen durch, dafuer beginnt er zwei Felder links davon
const BAHNHOF_LINKS := 2
const GLEIS_BAUTEN := ["parkride", "sbahn"]
var fern_doppel: Dictionary = {}   # Bahnhoefe gegenueber, die ueber dem zweiten Gleis rundherum stehen
var bahnhof_kies: Dictionary = {}  # id -> [x von, bis, y von, bis]: Schotter zwischen den Bahnsteigen (Bahnsteig.gd, Aussenring.gd)
var gleis_halte: Dictionary = {}   # Park-and-ride und Moderner Bahnhof am grossen Gleis: id -> [y, Groesse, fertig, an zwei Gleisen, gegenueber, Spalte des linken Gleises]; dort halten die Zuege

# Der hintere Bahnsteig an zwei Gleisen steht ein Feld neben der Kachel des Bahnhofs: dort baut niemand
func bahnsteig(k: Vector2i) -> bool:
	for h in gleis_halte.values():
		if h[3] and k.x == h[5] - BAHNHOF_LINKS and k.y >= h[0] and k.y < h[0] + h[1]:
			return true
	return false

# Felder des zweiten Gleises, ueber denen ein Bahnhof fuer beide Gleise steht: Er ist dem Gleis nicht im Weg
func gleis_unter_bahnhof(k: Vector2i) -> bool:
	return gleis_halte.values().any(func(h): return h[3] and (k.x == h[5] + 1 or h[4] and k.x in [h[5] - 1, h[5]]) and k.y >= h[0] and k.y < h[0] + h[1])

var bahnhoefe: Dictionary = {}   # id -> [Kachel, Groesse, Gleise]

# Liegt die Kachel genau vor einem Gleis im Bahnhof? Richtung zum Bahnhof, sonst null
func bahnhof_richtung(k: Vector2i) -> Vector2i:
	for id in bahnhoefe:
		var ab: Vector2i = k - (bahnhoefe[id][0] as Vector2i)
		if ab.x in bahnhoefe[id][2]:
			if ab.y == -1:
				return Vector2i(0, 1)
			if ab.y == int(bahnhoefe[id][1]):
				return Vector2i(0, -1)
	return Vector2i.ZERO

const Regeln := preload("res://scripts/Verkehrsregeln.gd")
var regeln: Dictionary = Regeln.LEER.duplicate(true)   # Ampeln, Einbahnen, Tempo und Schilder von Hand
const Stromnetz := preload("res://scripts/Stromnetz.gd")
var stromnetz: Dictionary = Stromnetz.LEER.duplicate(true)   # Umspannstationen und Masten von Hand
func regeln_neu() -> void:
	if verkehr != null:
		verkehr.regeln_setzen()
	queue_redraw()

func ist_land(k: Vector2i) -> bool:   # Landstrasse: dunkler Asphalt ohne Gehsteig
	return str(strassen.get(k, "")) == "land"

var sperren: Dictionary = {}     # Strassensperren: hier drehen Autos um (Wunsch des Nutzers 27.12.2026)
var _lampen_bilder: Array = [preload("res://assets/landschaft/strassenlampe.png"), preload("res://assets/landschaft/led_lampe.png")]
var led_lampen := false          # Stadt-Projekt LED fertig (StadtProjekte.gd)
var sandpark: Dictionary = {}    # Parkplatz aus Sand (Wunsch des Nutzers 1.1.2027), auch an einem Sandweg
var signale: Dictionary = {}     # eigene Signale (Stellwerk.gd): Kachel -> true = Fahrt, false = Halt
var prellbock: Dictionary = {}   # Gleisende mit Prellbock (Wunsch des Nutzers 26.12.2026)
var gleis_trenn: Dictionary = {}   # Kachel -> Nachbar, mit dem sich das Gleis nicht verbindet (Abzweig am Schienenkreis)

func menge(art: String) -> Dictionary:
	if art == "radweg":
		return radwege
	return strassen if art == "strasse" else (wege if art == "pfad" else schienen)

func schraeg_von(art: String, k: Vector2i) -> Array:
	var m: Dictionary = menge(art)
	if not m.has(k) or not schraeg[art].has(k):
		return []
	# beim Gleis zaehlt auch das grosse Gleis als Partner (Weiche vom Hauptgleis)
	return (schraeg[art][k] as Array).filter(func(d): return m.has(k + d) or (art == "gleis" and bahn != null and (k + d).x == bahn.spalte))

func schraeg_verbinden(art: String, a: Vector2i, b: Vector2i) -> void:
	for p in [[a, b - a], [b, a - b]]:
		var l: Array = schraeg[art].get(p[0], [])
		if not l.has(p[1]):
			l.append(p[1])
		schraeg[art][p[0]] = l

# Ein schraeges Stueck von der Kachelmitte bis zur Ecke, halb = halbe Breite
func _fuelle_schraeg(m: Vector2, d: Vector2i, halb: float, art: String) -> void:
	var dv := Vector2(d) * 0.5
	var q := Vector2(-d.y, d.x).normalized() * halb
	var ecken: Array = [m + q, m + dv + q, m + dv - q, m - q]
	var punkte := PackedVector2Array()
	for e in ecken:
		punkte.append(iso(e))
	var tex: Texture2D = _texturen.get(TEXTUR_VON.get(art, art))
	if tex == null:
		_form(punkte, BODEN_FARBE[art])
		return
	var uvs := PackedVector2Array()
	for e in ecken:
		uvs.append(e / float(TEXTUR_GROESSE.get(art, TEXTUR_KACHELN)))
	_form(punkte, PFLASTER_FARBE.get(art, Color.WHITE), uvs, tex)

# Strasse, die auf dieser Kachel nur die Richtung wechselt: die zwei Seiten, zu denen sie geht (sonst leer)
func _strassen_kurve(k: Vector2i) -> Array:
	var l: Array = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].filter(func(n): return verbunden(k, n)) + schraeg_von("strasse", k)
	return l if l.size() == 2 and l[0] != -(l[1] as Vector2i) and not _ist_autobahn(k) else []

func _fuelle_arm(m: Vector2, n: Vector2i, halb: float, art: String) -> void:
	var quer := Vector2(absi(n.y), absi(n.x)) * halb
	var ende: Vector2 = m + Vector2(n) * 0.5
	_fuelle(_min2(m, ende) - quer, _max2(m, ende) + quer, art)

# Weicher Bogen durch eine Kachel, von einer Seite zur anderen (Wunsch des Nutzers 26.12.2026: keine Ecken)
func _fuelle_bogen(m: Vector2, a: Vector2i, b: Vector2i, halb: float, art: String) -> void:
	var tex: Texture2D = _texturen.get(TEXTUR_VON.get(art, art))
	var vor: Array = []
	for i in 9:
		var t: float = i / 8.0
		var p: Vector2 = m + Vector2(a) * 0.5 * (1.0 - t) * (1.0 - t) + Vector2(b) * 0.5 * t * t
		var d: Vector2 = (Vector2(b) * t - Vector2(a) * (1.0 - t)).normalized()
		var q := Vector2(-d.y, d.x) * halb
		var jetzt: Array = [p + q, p - q]
		if not vor.is_empty():
			var ecken: Array = [vor[0], jetzt[0], jetzt[1], vor[1]]
			var punkte := PackedVector2Array()
			var uvs := PackedVector2Array()
			for e in ecken:
				punkte.append(iso(e))
				uvs.append(e / float(TEXTUR_GROESSE.get(art, TEXTUR_KACHELN)))
			if tex == null:
				_form(punkte, BODEN_FARBE[art])
			else:
				_form(punkte, PFLASTER_FARBE.get(art, Color.WHITE), uvs, tex)
		vor = jetzt

func _ist_autobahn(k: Vector2i) -> bool:
	var v = strassen.get(k, false)
	return typeof(v) == TYPE_STRING and String(v) == "autobahn"

func ist_parkplatz(k: Vector2i) -> bool:
	var v = strassen.get(k, false)
	return typeof(v) == TYPE_STRING and String(v) == "parkplatz"

# Strasse, auf der gefahren wird (Parkplaetze zaehlen nicht)
func _fahrbar(k: Vector2i) -> bool:
	return strassen.has(k) and not ist_parkplatz(k)

# Gehen zwei Strassenfelder ineinander ueber? Zwei Strassen nebeneinander bleiben zwei Strassen (Wunsch des
# Nutzers 23.12.2026): dazwischen keine Querverbindung, nur an den Enden und wo eine Strasse wirklich kreuzt.
func verbunden(k: Vector2i, d: Vector2i) -> bool:
	if not _fahrbar(k) or not _fahrbar(k + d):
		return false
	if d.y != 0 and berg != null and (Berg.nur_autos(k) or Berg.nur_autos(k + d)):   # im Tunnel und am Bergfuss zweigt nichts ab (Meldung des Nutzers 31.12.2026)
		return false
	var q := Vector2i(d.y, d.x)
	var breit := 0
	for s in [1, -1]:   # quer ueber alle Strassen, die hier nebeneinander laufen
		var t: Vector2i = k if s == 1 else k - d
		while _fahrbar(t):
			if not _fahrbar(t + q) or not _fahrbar(t - q):
				return true
			breit += 1
			t += d * s
	var lang := 1
	for s in [q, -q]:
		var t: Vector2i = k + s
		while lang <= breit and _fahrbar(t):
			lang += 1
			t += s
	return lang <= breit

# Liegt das Feld in einem vollen 2x2-Block aus Strassen?
func _doppelt(k: Vector2i) -> bool:
	for dx in [1, -1]:
		for dy in [1, -1]:
			if strassen.has(k + Vector2i(dx, 0)) and strassen.has(k + Vector2i(0, dy)) and strassen.has(k + Vector2i(dx, dy)):
				return true
	return false

func arme_von(k: Vector2i) -> Array:
	return VIER.filter(func(n): return verbunden(k, n))

# Jeder zusammenhaengende Parkplatz bekommt eine Einfahrt, dazu eine, wo eine Strasse gerade auf ihn zulaeuft.
# Liefert [Parkplatz-Kachel, Richtung zur Strasse]
# Busbahnhof: graue Einfahrt von der Strasse bis in die gemalte Fahrspur (Wunsch des Nutzers 29.12.2026)
var bus_einfahrten: Array = []   # [Strassenkachel, Richtung zum Busbahnhof]
const BUS_GRAU := Color(0.655, 0.64, 0.61)

func setze_bus_einfahrten(l: Array) -> void:
	if l != bus_einfahrten:
		bus_einfahrten = l
		queue_redraw()

func _zeichne_bus_einfahrten() -> void:
	for e in bus_einfahrten:
		var m := Vector2(e[0]) + Vector2(0.5, 0.5)
		var nv := Vector2(e[1])
		var q := Vector2(absf(nv.y), absf(nv.x))
		var ab: float = MODERN_FAHRBAHN if _modern(e[0]) else STRASSE_BREITE / 2.0 - 0.04
		for sch in [[0.4, "gehweg"], [0.31, "bordstein"], [0.28, ""]]:
			var a: Vector2 = m + nv * (ab if sch[1] == "" else maxf(ab, 0.26)) - q * float(sch[0])
			var b: Vector2 = m + nv * 0.62 + q * float(sch[0])
			if sch[1] == "":
				_form(_flaeche(_min2(a, b), _max2(a, b)), BUS_GRAU)
			else:
				_fuelle(_min2(a, b), _max2(a, b), sch[1])
			_stapel_zeichnen()

func _einfahrten() -> Array:
	var l: Array = []
	var gesehen: Dictionary = {}
	for start in strassen.keys():
		if gesehen.has(start) or not ist_parkplatz(start):
			continue
		gesehen[start] = true
		var schlange: Array = [start]
		var kanten: Array = []
		var wegkanten: Array = []   # Sandparkplatz an einem Sandweg
		var i := 0
		while i < schlange.size():
			var k: Vector2i = schlange[i]
			i += 1
			for n in VIER:
				if ist_parkplatz(k + n):
					if not gesehen.has(k + n):
						gesehen[k + n] = true
						schlange.append(k + n)
				elif _fahrbar(k + n) and boden.get(k + n, "gras") != "wasser" and not _ist_autobahn(k + n):
					kanten.append([k, n])
				elif sandpark.has(k) and ist_sandweg(k + n):
					wegkanten.append([k, n])
		if kanten.is_empty():
			kanten = wegkanten
		var gerade: Array = kanten.filter(func(e): return arme_von(e[0] + e[1]).size() <= 1 and verbunden(e[0] + e[1], e[1]))
		if not gerade.is_empty():
			l.append_array(gerade)
		elif not kanten.is_empty():
			kanten.sort()
			l.append(kanten[kanten.size() / 2])
	return l

func ist_sandweg(k: Vector2i) -> bool:
	return wege.has(k) and typeof(wege[k]) != TYPE_STRING and not strassen.has(k)

func _zeichne_autobahn_parkplatz(r: float, belag: String) -> void:
	var park: Array = strassen.keys().filter(func(k): return ist_parkplatz(k) and boden.get(k, "gras") != "wasser")
	park.sort_custom(func(a, b): return a.x + a.y < b.x + b.y or (a.x + a.y == b.x + b.y and a.x < b.x))   # hinten zuerst
	for k in park:
		_fuelle(Vector2(k), Vector2(k) + Vector2.ONE, "pfad" if sandpark.has(k) else belag)
	for e in _einfahrten():   # ueber den Gehsteig bis an die Fahrbahn
		var nv := Vector2(e[1])
		var q := Vector2(absf(nv.y), absf(nv.x)) * 0.3
		var m := Vector2(e[0]) + Vector2(0.5, 0.5)
		var bis: float = 1.0 - (MODERN_FAHRBAHN if _modern(e[0] + e[1]) else r) + 0.02
		var tiefe: Vector2 = m + nv * bis
		_fuelle(_min2(m + nv * 0.5 - q, tiefe + q), _max2(m + nv * 0.5 - q, tiefe + q), "pfad" if sandpark.has(e[0]) else belag)
	var autobahnen: Array = []
	for k in strassen.keys():
		if _ist_autobahn(k) and boden.get(k, "gras") != "wasser":
			autobahnen.append(k)
			_fuelle(Vector2(k), Vector2(k) + Vector2.ONE, belag)
	_stapel_zeichnen()
	for k in autobahnen:
		var kv := Vector2(k)
		for n in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if _fahrbar(k + n):
				continue
			var nv := Vector2(n)   # Randlinie auf der Seite ohne Strasse
			var quer := Vector2(absf(nv.y), absf(nv.x))
			var mitte := kv + Vector2(0.5, 0.5) + nv * 0.44
			var a := mitte - quer * 0.5 - nv * 0.03
			var b := mitte + quer * 0.5 + nv * 0.03
			_form(_flaeche(Vector2(minf(a.x, b.x), minf(a.y, b.y)), Vector2(maxf(a.x, b.x), maxf(a.y, b.y))), Color(0.92, 0.92, 0.9))
		var arme: Array = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].filter(func(n): return _fahrbar(k + n))
		for n in arme:
			var nv2 := Vector2(n)
			var q2 := Vector2(absf(nv2.y), absf(nv2.x)) * 0.025
			var m2 := kv + Vector2(0.5, 0.5)
			for teil in [Vector2(0.08, 0.26), Vector2(0.36, 0.5)]:
				var a2: Vector2 = m2 + nv2 * teil.x - q2
				var b2: Vector2 = m2 + nv2 * teil.y + q2
				_form(_flaeche(Vector2(minf(a2.x, b2.x), minf(a2.y, b2.y)), Vector2(maxf(a2.x, b2.x), maxf(a2.y, b2.y))), Color(0.98, 0.85, 0.25))
	var sandrand: Array = []
	var ein: Dictionary = {}   # vor der Einfahrt parkt niemand
	for e in _einfahrten():
		ein[e[0]] = true
	for k in park:   # Parkbuchten: zwei je Kachel, weisse Linien; die Autos stellt Parken.gd hinein
		var kv2 := Vector2(k)
		if sandpark.has(k):   # ausgefahrener Rand, zwischen den Buchten liegen Balken statt Linien
			for n in VIER:
				if not strassen.has(k + n) and not ist_sandweg(k + n):
					var sq := Vector2(absi(n.y), absi(n.x)) * 0.5
					var sm: Vector2 = kv2 + Vector2(0.5, 0.5) + Vector2(n) * 0.49
					sandrand.append([sm - sq, sm + sq, Vector2(n)])
			if not ein.has(k):
				for y in [0.03, 0.5]:
					_form(_flaeche(kv2 + Vector2(0.12, y), kv2 + Vector2(0.3, y + 0.045)), Color(0.42, 0.30, 0.19))
					_form(_flaeche(kv2 + Vector2(0.12, y), kv2 + Vector2(0.3, y + 0.018)), Color(0.62, 0.47, 0.31))
			continue
		for n in VIER:   # Bordstein zur Wiese
			if not strassen.has(k + n):
				var nv := Vector2(n)
				var quer := Vector2(absf(nv.y), absf(nv.x)) * 0.5
				var c: Vector2 = kv2 + Vector2(0.5, 0.5) + nv * 0.5
				_form(_flaeche(_min2(c - quer, c + quer - nv * 0.05), _max2(c - quer, c + quer - nv * 0.05)), Color(0.72, 0.71, 0.68))
		if ein.has(k):
			continue
		for y in [0.02, 0.49, 0.96]:
			_form(_flaeche(kv2 + Vector2(0.1, y), kv2 + Vector2(0.9, y + 0.03)), Color(0.92, 0.92, 0.9, 0.85))
	_stapel_zeichnen()
	_fransen_zeichnen(sandrand)

const PFLASTER_FARBE := {"gehweg": Color(1.22, 1.18, 1.1), "landstrasse": Color(0.55, 0.56, 0.6)}

func _fuelle(a: Vector2, b: Vector2, art: String, hell: float = 1.0) -> void:
	var punkte := _flaeche(a, b)
	var tex: Texture2D = _texturen.get(TEXTUR_VON.get(art, art))
	if tex == null:
		_form(punkte, BODEN_FARBE[art] * Color(hell, hell, hell))
		return
	var mass: float = float(TEXTUR_GROESSE.get(art, TEXTUR_KACHELN))
	var uvs := PackedVector2Array([a / mass, Vector2(b.x, a.y) / mass, b / mass, Vector2(a.x, b.y) / mass])
	var farbe := WASSER_MARKE if art == "wasser" else Color(hell, hell, hell)
	if art == "gras_schoen":
		farbe = Color(0.82 * hell, 1.18 * hell, 0.78 * hell)   # dieselbe Wiese, satter und gruener
	elif PFLASTER_FARBE.has(art):
		farbe = PFLASTER_FARBE[art]
	_form(punkte, farbe, uvs, tex)

# Der Boden besteht aus tausenden Flaechen. Einzeln gezeichnet bremsen sie das ganze Spiel, deshalb
# sammelt _form alle mit gleicher Textur und _stapel_zeichnen gibt sie in einem Rutsch aus.
# Reihenfolge: zuerst benutzte Textur liegt unten. Was darueber soll, kommt nach _stapel_zeichnen.
var _stapel: Dictionary = {}   # Textur (oder null) -> [Punkte, Farben, UVs, Index]

var OHNE_UV := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])

func _form(punkte: PackedVector2Array, farbe: Color, uvs := PackedVector2Array(), tex: Texture2D = null) -> void:
	if not _stapel.has(tex):
		_stapel[tex] = [PackedVector2Array(), PackedColorArray(), PackedVector2Array(), PackedInt32Array()]
	var s: Array = _stapel[tex]
	var n: int = s[0].size()
	s[0].append_array(punkte)   # ganze Listen auf einmal: Der Boden hat zehntausende Punkte
	if punkte.size() == 4:
		s[1].append_array(PackedColorArray([farbe, farbe, farbe, farbe]))
		s[2].append_array(uvs if tex != null else OHNE_UV)
		s[3].append_array(PackedInt32Array([n, n + 1, n + 2, n, n + 2, n + 3]))
		return
	for i in punkte.size():
		s[1].append(farbe)
		s[2].append(uvs[i] if tex != null else Vector2.ZERO)
		if i >= 2:
			s[3].append_array(PackedInt32Array([n, n + i - 1, n + i]))

func _linie(a: Vector2, b: Vector2, farbe: Color, breite: float) -> void:
	var q: Vector2 = (b - a).orthogonal().normalized() * breite / 2.0
	_form(PackedVector2Array([a + q, b + q, b - q, a - q]), farbe)

func _kreis(m: Vector2, r: float, farbe: Color) -> void:
	var pts := PackedVector2Array()
	for i in 12:
		pts.append(m + Vector2.from_angle(TAU * i / 12.0) * r)
	_form(pts, farbe)

func _stapel_zeichnen() -> void:
	if _aufnahme != null:
		_aufnahme.append(_stapel.duplicate())
	_stapel_ausgeben()

# Teure Teile des Bodens (Ufer, Bach, Strassen) werden einmal gerechnet und gemerkt. Aendert sich nur etwas anderes,
# kommen sie fertig aus dem Speicher: In grossen Staedten stand das Spiel sonst jedes Mal ueber eine Sekunde (1.1.2027).
# wovon: alles, wovon der Teil abhaengt; was: rechnet und zeichnet, darf etwas zurueckgeben
var _gemerkt: Dictionary = {}   # Name -> [Kennzahl, Stapel, Ergebnis]
var _aufnahme = null
func _einmal(name: String, wovon: Array, was: Callable) -> Variant:
	var zahl: int = hash(wovon)
	var da: Array = _gemerkt.get(name, [])
	if da.is_empty() or da[0] != zahl:
		_aufnahme = []
		var ergebnis = was.call()
		_stapel_zeichnen()
		_gemerkt[name] = [zahl, _aufnahme, ergebnis]
		_aufnahme = null
		return ergebnis
	for s in da[1]:
		_stapel = s.duplicate()
		_stapel_ausgeben()
	return da[2]

func _stapel_ausgeben() -> void:
	for tex in _stapel:
		var s: Array = _stapel[tex]
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), s[3], s[0], s[1], s[2], PackedInt32Array(), PackedFloat32Array(), tex.get_rid() if tex != null else RID())
	_stapel.clear()

# Fluss und Ufer laufen ueber den Spielfeldrand hinaus bis zum Bildrand (nur zum Zeichnen)
func _boden_mit_rand() -> Dictionary:
	var alle: Dictionary = boden.duplicate()
	var sicht := Rect2(Vector2.ZERO, size).grow_individual(size.x * 0.35, size.y * 0.35, size.x * 0.35, size.y * 0.35)   # man darf ueber den Rand hinaus schieben (BuildingMap.UEBER_RAND)
	var erste := -RAND
	var letzte := N + RAND - 1
	for seite in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
		var laengs := Vector2i(absi(seite.y), absi(seite.x))
		var kante: int = erste if seite.x + seite.y < 0 else letzte
		for i in range(erste, letzte + 1):
			var k: Vector2i = laengs * i + Vector2i(absi(seite.x), absi(seite.y)) * kante
			var art: String = boden.get(k, "gras")
			var ufer: bool = art == "sand" and (boden.get(k + laengs, "gras") == "wasser" or boden.get(k - laengs, "gras") == "wasser")
			if art != "wasser" and not ufer:
				continue
			for weit in range(1, 90):
				var t: Vector2i = k + seite * weit
				if not sicht.has_point(iso(Vector2(t) + Vector2(0.5, 0.5))):
					break
				if not alle.has(t):
					alle[t] = art
	return alle

# Wiese, Wasser, Sand und Ufer (gemerkt, siehe _einmal)
func _zeichne_grund(von: int, bis: int) -> void:
	_fuelle(Vector2(-RAND - 130, -RAND - 130), Vector2(N + RAND + 130, N + RAND + 130), "gras_schoen")   # dieselbe Wiese bis zum Bildrand
	for x in range(von, bis):
		for y in range(von, bis):
			var k := Vector2i(x, y)
			var art: String = boden.get(k, "gras")
			var hell := 1.0
			# Freie Wiese: nie braun (Wunsch des Nutzers 24.12.2026); graugruen bei Smog macht der Shader (staub)
			if art == "gras":
				art = "gras_schoen"
			if art.begins_with("gras") and not _texturen.has(TEXTUR_VON.get(art, art)):
				hell = 1.0 if (x + y) % 2 == 0 else 0.95
			elif art == "gras_schoen":
				continue   # liegt schon als eine grosse Wiese darunter: tausende Felder weniger (29.12.2026, Tempo)
			_fuelle(Vector2(k), Vector2(k) + Vector2.ONE, art, hell)
	for k in boden.keys():   # Fluss ausserhalb der Wiese
		if k.x < von or k.y < von or k.x >= bis or k.y >= bis:
			_fuelle(Vector2(k), Vector2(k) + Vector2.ONE, boden[k])
	_stapel_zeichnen()
	_zeichne_ufer()
	_zeichne_wehr_ufer()
	_stapel_zeichnen()

func _draw() -> void:
	var echter_boden: Dictionary = boden
	boden = _boden_mit_rand()
	for streifen in [GRUENSTREIFEN, GRUEN_OST]:   # nur gezeichnet: Wiese statt Sand
		for x in range(streifen.position.x, streifen.end.x):
			for y in range(streifen.position.y, streifen.end.y):
				if _im_gruenstreifen(Vector2i(x, y)):
					boden.erase(Vector2i(x, y))
	# Hintergrund: Wiese auch in den Ecken ausserhalb der Raute
	draw_rect(Rect2(Vector2.ZERO, size), BODEN_FARBE["gras_schoen"] * Color(0.92, 0.92, 0.92))
	# Gebuendelte Flaechen zaehlen fuer Godot nicht zur Groesse: ohne das hier fehlte weit draussen der ganze Boden (31.12.2026)
	RenderingServer.canvas_item_set_custom_rect(get_canvas_item(), true, Rect2(-size, size * 3.0))
	var von := -RAND - 2
	var bis := N + RAND + 2
	_einmal("grund", [boden, strassen.keys(), klein_wehre, _texturen.size(), von, bis], _zeichne_grund.bind(von, bis))
	_einmal("bach", [boden, bach, strassen, schienen, wege, radwege, baeche.auslaeufe, regeln, schraeg, _texturen.size()], baeche.zeichne)
	# Strassen: Mittelstueck + Arm zu jedem Nachbarn -> Kurven/Kreuzungen entstehen von selbst
	var r := STRASSE_BREITE / 2.0
	var belag := _belag()
	var bruecken: Array = []
	var neue_bruecken: Array = []
	var modern: Array = []
	var laender: Array = []
	kurven.clear()
	_grosse_kurven_suchen()
	_enge.clear()
	for k in strassen.keys():
		if grosse.has(k):
			continue
		if ist_parkplatz(k):
			continue
		var m := Vector2(k) + Vector2(0.5, 0.5)
		var bruecke: bool = boden.get(k, "gras") == "wasser"
		if bruecke:
			if _ist_moderne_bruecke(k):
				neue_bruecken.append(k)
			elif not ResourceLoader.exists(BRUECKE_PFAD):
				bruecken.append(k)
			continue
		if ist_land(k):
			laender.append(k)
			continue
		var nur_schraeg: bool = not schraeg_von("strasse", k).is_empty() and arme_von(k).is_empty()
		var bel: String = belag if asphalt_hier(k) else "strasse"
		var kurve: Array = _strassen_kurve(k)
		if not kurve.is_empty() and (not _modern(k) or not schraeg_von("strasse", k).is_empty()):
			if VIER.has(kurve[0]) and VIER.has(kurve[1]):
				kurven[k] = kurve
			_fuelle_bogen(m, kurve[0], kurve[1], r + 0.04, "bordstein")
			_fuelle_bogen(m, kurve[0], kurve[1], r, bel)
			continue
		if _modern(k):
			modern.append(k)   # wird unten in Schichten gezeichnet
			for d in schraeg_von("strasse", k):
				if boden.get(k + d, "gras") != "wasser":
					_fuelle_schraeg(m, d, r + 0.04, "bordstein")
					_fuelle_schraeg(m, d, r, belag)
			continue
		if not nur_schraeg:   # schraege Stuecke brauchen kein eckiges Mittelstueck, sonst stehen Zacken heraus
			_fuelle(m - Vector2(r + 0.04, r + 0.04), m + Vector2(r + 0.04, r + 0.04), "bordstein")
			_fuelle(m - Vector2(r, r), m + Vector2(r, r), bel, AUTOFREI_HELL if autofrei.has(k) else 1.0)
		for n in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if not verbunden(k, n):
				continue
			var nv := Vector2(n)
			var quer := Vector2(abs(nv.y), abs(nv.x))
			var a := m + nv * r - quer * r
			var b := m + nv * 0.5 + quer * r
			var lo := Vector2(minf(a.x, b.x), minf(a.y, b.y))
			var hi := Vector2(maxf(a.x, b.x), maxf(a.y, b.y))
			_fuelle(lo - quer * 0.04, hi + quer * 0.04, "bordstein")
			_fuelle(lo, hi, bel, AUTOFREI_HELL if autofrei.has(k) else 1.0)
		for d in schraeg_von("strasse", k):
			if boden.get(k + d, "gras") != "wasser":
				_fuelle_schraeg(m, d, r + 0.04, "bordstein")
				_fuelle_schraeg(m, d, r, bel)
		if bel != "strasse":
			_mittelstreifen(k, m)
		for n in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:   # bis an den gepflasterten Platz, ohne Wiese dazwischen
			if boden.get(k + n, "gras") == "platz" and not strassen.has(k + n) and strassen.has(k - n):
				_fuelle_arm(m, n, r + 0.04, "bordstein")
				_fuelle_arm(m, n, r, bel)
	_stapel_zeichnen()
	_zeichne_grosse_kurven(belag)
	_zeichne_modern(modern, belag)
	_zeichne_land(laender)
	_planken_neu.call_deferred()
	_zeichne_hauptstrasse()
	_zeichne_autobahn_parkplatz(r, belag)
	_zeichne_marken()
	_zeichne_bruecken(bruecken)
	_zeichne_moderne_bruecken(neue_bruecken)
	# Gehweg: Zwischen Strasse und Grundstueck kein Wiesenstreifen, sondern Pflaster bis zur Kachelkante
	var belegt: Dictionary = {}
	for hid in haus_flaechen.keys():
		var hk: Vector2i = haus_flaechen[hid][0]
		var hg: int = haus_flaechen[hid][1]
		for hx in hg:
			for hy in int(haus_flaechen[hid][2]):
				belegt[hk + Vector2i(hx, hy)] = true
	for k in strassen.keys():
		if boden.get(k, "gras") == "wasser" or ist_parkplatz(k):
			continue
		var hm := Vector2(k) + Vector2(0.5, 0.5)
		if grosse.has(k) or _modern(k):
			continue   # der Gehsteig reicht schon bis an die Kachelkante
		for n in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if not belegt.has(k + n) and not (boden.get(k + n, "gras") == "platz" and not strassen.has(k + n) and not strassen.has(k - n)):
				continue
			var hv := Vector2(n)
			var hq := Vector2(abs(hv.y), abs(hv.x))
			var p1 := hm + hv * (r + 0.04) - hq * 0.5
			var p2 := hm + hv * 0.5 + hq * 0.5
			_fuelle(Vector2(minf(p1.x, p2.x), minf(p1.y, p2.y)), Vector2(maxf(p1.x, p2.x), maxf(p1.y, p2.y)), "platz")
	_stapel_zeichnen()
	_zeichne_bus_einfahrten()
	_zeichne_radwege(belegt)   # nach dem Pflaster vor den Haeusern, sonst waere der Radweg darunter
	vorgarten.zeichne_boden()
	# Kleine Wege: schmal, mit Rand, verbinden sich mit Nachbar-Wegen und mit Strassen
	var rp := PFAD_BREITE / 2.0
	var fransen: Array = []   # unregelmaessiger Rand, nach allen Wegen gezeichnet
	var fransen_glatt: Array = []   # Fussweg aus Asphalt: nur ein wenig Gras und Broesel
	wegkurven.clear()
	_rechne_zufahrten()
	var alle: Dictionary = wege.duplicate()
	for k in zufahrten.keys():
		alle[k] = true
	for k in alle.keys():
		if strassen.has(k) or _baender.has(k):   # auf Gehsteig und Radweg kein Weg (Wunsch des Nutzers)
			continue
		var pm := Vector2(k) + Vector2(0.5, 0.5)
		var glatt: bool = typeof(alle[k]) == TYPE_STRING   # asphaltiert: gerader, heller Randstein statt Kies und Gras
		var weg_belag: String = "asphalt" if glatt else "pfad"
		var saum: String = "platz" if glatt else "pfad_rand"
		var zum_ort: Vector2i = _zum_ort(k, func(t): return alle.has(t) or strassen.has(t)) if wege.has(k) else Vector2i.ZERO
		var arme: Array = []   # [Richtung, wie weit ab der Mitte]
		for n in VIER:
			var zum_haus: bool = zufahrten.has(k) and n in zufahrten[k]
			var an_band: bool = _baender.has(k + n)   # Weg endet an der Gehsteigkante
			if not (alle.has(k + n) or strassen.has(k + n) or zum_haus or an_band or n == zum_ort):
				continue
			# zur Strasse weiter, bis an ihren Rand (die Strasse ist schmaler als die Kachel)
			var weit: float = 0.5 + ((1.0 - STRASSE_BREITE) / 2.0 if strassen.has(k + n) else 0.0)
			if _modern(k + n):
				weit = 0.52   # moderne Strasse: Weg endet am Gehsteig
			if zum_haus and not alle.has(k + n):
				weit = 0.65   # bis unter den Rand des Gebaeudebilds
			if n == zum_ort:
				weit = 1.0   # bis unter das Gras der Koppel oder Weide
			if an_band:
				weit = 0.56   # ueber den Rasenrand bis an den Gehsteig
			arme.append([n, weit])
		var schraege: Array = schraeg_von("pfad", k)
		var gerade: bool = bach.has(k)   # dort liegt ein Steg
		# Wechselt der Weg nur die Richtung, liegt dort ein Viertelkreis statt einer Ecke (Wunsch des Nutzers 1.1.2027)
		var bogen: bool = not gerade and schraege.is_empty() and arme.size() == 2 and arme[0][0] != -(arme[1][0] as Vector2i)
		var rund: bool = not gerade and not bogen and (arme.size() < 2 or not schraege.is_empty())
		if bogen:
			wegkurven[k] = [arme[0][0], arme[1][0]]
		for lage in [[saum, 0.03], [weg_belag, 0.0]]:
			var halb_w: float = rp + lage[1]
			if rund:
				_fuelle_kreis(pm, halb_w, lage[0])
			elif not bogen:
				_fuelle(pm - Vector2(halb_w, halb_w), pm + Vector2(halb_w, halb_w), lage[0])
			for d in schraege:
				_fuelle_schraeg(pm, d, halb_w, lage[0])
			for a in arme:
				var nv := Vector2(a[0])
				var qr := Vector2(absf(nv.y), absf(nv.x)) * halb_w
				var armab: Vector2 = pm + nv * (0.49 if bogen else 0.0)
				var armbis: Vector2 = pm + nv * float(a[1])
				_fuelle(_min2(armab, armbis) - qr, _max2(armab, armbis) + qr, lage[0])
			if not gerade:
				for a in arme:   # Ecken innen rund, auch an Abzweigungen
					for b in arme:
						if Vector2i(b[0]) == Vector2i(-a[0].y, a[0].x):
							_modern_bogen(pm, a[0], b[0], 0.5 - halb_w, 0.5 + halb_w, lage[0])
		if gerade and glatt:
			continue
		var kanten: Array = fransen_glatt if glatt else fransen
		if bogen:
			var ecke: Vector2 = pm + (Vector2(arme[0][0]) + Vector2(arme[1][0])) * 0.5
			for i in 5:
				var w0 := -Vector2(arme[1][0]).lerp(Vector2(arme[0][0]), i / 5.0).normalized()
				var w1 := -Vector2(arme[1][0]).lerp(Vector2(arme[0][0]), (i + 1) / 5.0).normalized()
				kanten.append([ecke + w0 * (0.5 + rp), ecke + w1 * (0.5 + rp), (w0 + w1).normalized()])
				if i % 2 == 0:
					kanten.append([ecke + w0 * (0.5 - rp), ecke + w1 * (0.5 - rp), -(w0 + w1).normalized()])
			continue
		for a in arme:
			var nv := Vector2(a[0])
			var qr := Vector2(absf(nv.y), absf(nv.x))
			var von2: Vector2 = pm + nv * rp
			var bis2: Vector2 = pm + nv * minf(a[1], 0.5)
			kanten.append([von2 + qr * rp, bis2 + qr * rp, qr])
			kanten.append([von2 - qr * rp, bis2 - qr * rp, -qr])
		if rund:
			for i in 8:
				var w := Vector2.from_angle(TAU * i / 8.0)
				if not arme.any(func(a): return w.dot(Vector2(a[0])) > 0.5) and not schraege.any(func(d): return w.dot(Vector2(d).normalized()) > 0.5):
					var q := w.orthogonal() * 0.09
					kanten.append([pm + w * rp - q, pm + w * rp + q, w])
		elif not gerade:
			for n in VIER:
				if not arme.any(func(a): return a[0] == n):   # offene Seite: hier ist echter Rand
					var nv0 := Vector2(n)
					var q0 := Vector2(absf(nv0.y), absf(nv0.x))
					kanten.append([pm + nv0 * rp - q0 * rp, pm + nv0 * rp + q0 * rp, nv0])
	_stapel_zeichnen()
	_fransen_zeichnen(fransen)
	_fransen_zeichnen(fransen_glatt, 0.15, true)
	# Gerade Wege von der Seitenmitte der Grundstuecke
	var fransen_stich: Array = []
	for st in stiche:
		var sa: Vector2 = st[0]
		var sb: Vector2 = _stich_bis_gehsteig(st[0], st[1])
		var sq := Vector2(1, 0) if is_equal_approx(sa.x, sb.x) else Vector2(0, 1)   # quer zum Weg
		var slo := Vector2(minf(sa.x, sb.x), minf(sa.y, sb.y)) - sq * rp
		var shi := Vector2(maxf(sa.x, sb.x), maxf(sa.y, sb.y)) + sq * rp
		_fuelle(slo - sq * 0.03, shi + sq * 0.03, "pfad_rand")
		_fuelle(slo, shi, "pfad")
		var sv: Vector2 = Vector2(1, 1) - sq   # laengs zum Weg (vorher Vector2(1, 0): schraeg, der Rand lag neben dem Weg)
		if sa.distance_to(sb) > 0.1:   # auch die kurzen Zufahrten bekommen unregelmaessige Raender, ganz entlang (Wunsch des Nutzers 23.12.2026)
			fransen_stich.append([slo, slo + sv * sa.distance_to(sb), -sq])
			fransen_stich.append([shi - sv * sa.distance_to(sb), shi, sq])

# Gebaeude, die nicht an der Strasse liegen, bekommen automatisch einen Weg dorthin
	_stapel_zeichnen()
	baeche.stege(alle)
	_fransen_zeichnen(fransen_stich.filter(func(f): return not bach.has(Vector2i(((f[0] + f[1]) / 2.0).floor()))), 0.08)   # kurze Stuecke: dichter, damit der Rand sichtbar unregelmaessig ist
	boden = echter_boden

# Wege wirken natuerlicher (Wunsch des Nutzers): am Rand kleine Ausbuchtungen und Graszungen statt einer geraden Linie.
# kante: [von, bis, nach aussen]; Zufall fest je Stelle, damit nichts flackert.
# Gerader Weg zur Strasse: endet an der Gehsteigkante, wenn er ueber Gehsteig und Radweg liefe
func _stich_bis_gehsteig(a: Vector2, b: Vector2) -> Vector2:
	var laenge: float = a.distance_to(b)
	if laenge < 0.01:
		return b
	var r: Vector2 = (b - a) / laenge
	var t := 0.0
	while t < laenge:
		var pkt: Vector2 = a + r * t
		var kachel := Vector2i(floori(pkt.x), floori(pkt.y))
		if _baender.has(kachel):
			# Kante der Kachel, an der der Weg ankommt, dazu ein Stueck ueber den Rasenrand
			var rand := Vector2(kachel) + Vector2(0.5, 0.5) - r * 0.5
			var ende: Vector2 = Vector2(rand.x if r.x != 0.0 else b.x, rand.y if r.y != 0.0 else b.y)
			return ende + r * 0.06
		t += 0.1
	return b

func _fuelle_kreis(m: Vector2, r: float, art: String) -> void:
	for i in 12:
		var a: Vector2 = m + Vector2.from_angle(TAU * i / 12.0) * r
		var b: Vector2 = m + Vector2.from_angle(TAU * (i + 1) / 12.0) * r
		var tex: Texture2D = _texturen.get(TEXTUR_VON.get(art, art))
		var g: float = TEXTUR_GROESSE.get(art, TEXTUR_KACHELN)
		if tex == null:
			_form(PackedVector2Array([iso(m), iso(a), iso(b)]), BODEN_FARBE[art])
		else:
			_form(PackedVector2Array([iso(m), iso(a), iso(b)]), PFLASTER_FARBE.get(art, Color.WHITE), PackedVector2Array([m / g, a / g, b / g]), tex)

func _fransen_zeichnen(kanten: Array, dicht: float = 0.12, fein: bool = false) -> void:
	for kante in kanten:
		var a: Vector2 = kante[0]
		var b: Vector2 = kante[1]
		var aus: Vector2 = kante[2]
		var laenge: float = a.distance_to(b)
		var entlang: Vector2 = (b - a) / maxf(laenge, 0.001)
		var stuecke: int = maxi(1, int(round(laenge / dicht)))
		for i in stuecke:
			var mitte: Vector2 = a + entlang * (laenge * (float(i) + 0.5) / float(stuecke))
			var h: int = absi(hash(Vector2i(roundi(mitte.x * 97.0), roundi(mitte.y * 97.0))))
			var lang: float = 0.06 + float(h % 9) * 0.014
			var tief: float = 0.03 + float((h / 9) % 6) * 0.016   # deutlich unregelmaessig (Wunsch des Nutzers 22.12.2026)
			var p: Vector2 = mitte - entlang * lang / 2.0
			var q: Vector2 = mitte + entlang * lang / 2.0
			if fein:   # Asphalt: ein Bueschel Gras waechst herein oder der Rand ist etwas ausgebrochen
				var s: float = 0.018 + float((h / 9) % 4) * 0.008
				if (h / 31) % 3 == 0:
					_fuelle(_min2(p + aus * 0.04, q - aus * s), _max2(p + aus * 0.04, q - aus * s), "gras")
				elif (h / 31) % 3 == 1:
					_fuelle(_min2(p, q + aus * (s + 0.025)), _max2(p, q + aus * (s + 0.025)), "pfad_rand")
					_fuelle(_min2(p, q + aus * s), _max2(p, q + aus * s), "asphalt")
				continue
			if (h / 31) % 3 == 0:   # Graszunge in den Weg hinein
				_fuelle(_min2(p + aus * 0.035, q - aus * tief), _max2(p + aus * 0.035, q - aus * tief), "gras")
			else:                   # Kies quillt etwas auf die Wiese, manchmal in zwei Stufen
				_fuelle(_min2(p, q + aus * (tief + 0.03)), _max2(p, q + aus * (tief + 0.03)), "pfad_rand")
				_fuelle(_min2(p, q + aus * tief), _max2(p, q + aus * tief), "pfad")
				if (h / 211) % 2 == 0:
					var p2: Vector2 = mitte - entlang * lang * 0.25
					var q2: Vector2 = mitte + entlang * lang * 0.25 + aus * (tief + 0.04)
					_fuelle(_min2(p2, q2 + aus * 0.025), _max2(p2, q2 + aus * 0.025), "pfad_rand")
					_fuelle(_min2(p2, q2), _max2(p2, q2), "pfad")
	_stapel_zeichnen()

# Das Ende eines Wegs schliesst an einen fertigen Ort daneben an (Koppel, Weide ...), am liebsten geradeaus
func _zum_ort(k: Vector2i, ist_weg: Callable) -> Vector2i:
	var arme: Array = VIER.filter(func(n): return ist_weg.call(k + n))
	if arme.size() > 1:
		return Vector2i.ZERO
	var ziele: Array = VIER.filter(func(n): return orte_kern.get(k + n, false) and not n in arme)
	if ziele.is_empty():
		return Vector2i.ZERO
	return -arme[0] if arme.size() == 1 and -arme[0] in ziele else ziele[0]

func _min2(a: Vector2, b: Vector2) -> Vector2:
	return Vector2(minf(a.x, b.x), minf(a.y, b.y))

func _max2(a: Vector2, b: Vector2) -> Vector2:
	return Vector2(maxf(a.x, b.x), maxf(a.y, b.y))

func _an_strasse(t: Vector2i) -> bool:
	return netz.has(t) and (strassen.has(t) or boden.get(t, "gras") == "platz")

# Schmaler Weg mit Verbindung zur Stadt
func _am_weg(t: Vector2i) -> bool:
	return zufahrten.has(t) or (wege.has(t) and netz.has(t))

# Strasse oder Weg ohne Verbindung zur Stadt: dort fuehrt auch keine Zufahrt durch
func _abgeschnitten(t: Vector2i) -> bool:
	return not netz.has(t) and (strassen.has(t) or wege.has(t))

# Zusammenhaengendes Wegenetz der Stadt: das groesste Stueck aus Strassen, Wegen und Platz.
# Ein einzelnes Strassenstueck ohne Verbindung zur Stadt zaehlt nicht.
func _rechne_netz() -> void:
	netz = {}
	var alle := {}
	for k in strassen.keys() + wege.keys():
		alle[k] = true
	for k in boden.keys():
		if boden[k] == "platz":
			alle[k] = true
	var gesehen := {}
	for start in alle.keys():
		if gesehen.has(start):
			continue
		var stueck := {start: true}
		var schlange: Array = [start]
		while not schlange.is_empty():
			var t: Vector2i = schlange.pop_back()
			for n in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)] + schraeg_von("strasse", t) + schraeg_von("pfad", t):
				if alle.has(t + n) and not stueck.has(t + n):
					stueck[t + n] = true
					schlange.append(t + n)
		gesehen.merge(stueck)
		if stueck.size() > netz.size():
			netz = stueck

func _rechne_zufahrten() -> void:
	zufahrten.clear()
	stiche.clear()
	ohne_weg.clear()
	_rechne_netz()
	var voll := {}
	for oid in haus_flaechen.keys():
		var k: Vector2i = haus_flaechen[oid][0]
		var g: int = haus_flaechen[oid][1]
		for x in g:
			for y in int(haus_flaechen[oid][2]):
				voll[k + Vector2i(x, y)] = true
	for l in land:
		for x in int(l[2]):
			for y in int(l[2]):
				voll[(l[1] as Vector2i) + Vector2i(x, y)] = true
	voll.merge(orte_zu)
	var ids: Array = haus_flaechen.keys()
	ids.sort()
	for oid in ids:
		if not leere_plaetze.has(oid) and not haus_flaechen[oid][0] in BERG_PLAETZE and not Berg.platz(oid) and not Hochalm.platz(oid):
			if not _zufahrt_fuer(haus_flaechen[oid][0], haus_flaechen[oid][1], voll, haus_einzug.get(oid, 0.0)):
				ohne_weg[oid] = true

# Gerader Weg von der Mitte einer Grundstuecksseite bis zur naechsten Strasse oder zum naechsten Weg.
# Bei gerader Groesse (2x2, 4x4) liegt der Weg genau auf der Linie zwischen den beiden mittleren Kacheln.
# Gibt "strasse" zurueck, wenn das Grundstueck schon mittig an einer Strasse liegt, "stich" wenn ein
# gerader Weg angelegt wurde, sonst "" (dann sucht _zufahrt_fuer einen Weg mit Abbiegungen).
const ZUFAHRT_MAX := 4
const STICH_MAX := ZUFAHRT_MAX
func _stich_fuer(k: Vector2i, g: int, voll: Dictionary, einzug: float = 0.0) -> String:
	var seitlich: Array = [g / 2] if g % 2 == 1 else [g / 2 - 1, g / 2]
	var beste: Array = []   # [Schritte, Richtung, Ende-Art]
	for d in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)]:
		var vor: bool = d.x + d.y > 0
		for schritt in STICH_MAX:
			var laengs: int = (g + schritt) if vor else (-1 - schritt)
			var felder: Array = []
			for l in seitlich:
				felder.append(k + (Vector2i(laengs, l) if d.x != 0 else Vector2i(l, laengs)))
			var ende := ""
			var frei := true
			for t in felder:
				if _an_strasse(t):
					ende = "strasse"
				elif _am_weg(t):
					ende = "weg"
				elif not kachel_gueltig(t) or voll.has(t) or _abgeschnitten(t) or boden.get(t, "gras") == "wasser":
					frei = false
			if ende != "":
				if schritt == 0 and ende == "strasse" and einzug <= 0.0:
					return "strasse"
				if beste.is_empty() or schritt < beste[0]:
					beste = [schritt, d, ende]
				break
			if not frei:
				break
	if beste.is_empty():
		return ""
	var dd: Vector2i = beste[1]
	var achse: int = 0 if dd.x != 0 else 1
	var vz: float = float(dd.x + dd.y)   # +1 oder -1
	var vorn: bool = vz > 0.0
	var mitte_q: float = float(k.y if achse == 0 else k.x) + g / 2.0         # seitlich: Seitenmitte
	var kante: float = float(k.x if achse == 0 else k.y) + (g if vorn else 0) # Grundstuecksrand
	var ende_l: float = kante + vz * beste[0]                                # Anfang der Ziel-Kachel
	if beste[2] == "strasse":
		var dort := Vector2(ende_l + vz * 0.5, mitte_q) if achse == 0 else Vector2(mitte_q, ende_l + vz * 0.5)
		ende_l += vz * (0.02 if _modern(Vector2i(dort.floor())) else (1.0 - STRASSE_BREITE) / 2.0)   # bis an den Strassen- oder Gehsteigrand
	else:
		ende_l += vz * 0.5                              # bis zur Mitte des Wegs
	var start_l: float = kante - vz * (0.15 + einzug)  # bis unter das Gebaeudebild
	var a := Vector2(start_l, mitte_q) if achse == 0 else Vector2(mitte_q, start_l)
	var b := Vector2(ende_l, mitte_q) if achse == 0 else Vector2(mitte_q, ende_l)
	stiche.append([a, b])
	return "stich"

# Kuerzester Weg vom Grundstuecksrand zu Strasse, Platz oder einem vorhandenen Weg
# true = angebunden. Weiter als ZUFAHRT_MAX Kacheln baut sich kein Weg von selbst, dann muss der Spieler ran.
func _zufahrt_fuer(k: Vector2i, g: int, voll: Dictionary, einzug: float = 0.0) -> bool:
	if _stich_fuer(k, g, voll, einzug) != "":
		return true
	var rand_felder: Array = []   # [Feld, Richtung zum Haus]; vordere Seiten zuerst
	for i in g:
		var m: int = (g / 2 + (i + 1) / 2 * (1 if i % 2 == 1 else -1))   # von der Mitte nach aussen
		rand_felder.append([k + Vector2i(m, g), Vector2i(0, -1)])
		rand_felder.append([k + Vector2i(g, m), Vector2i(-1, 0)])
	for i in g:
		rand_felder.append([k + Vector2i(i, -1), Vector2i(0, 1)])
		rand_felder.append([k + Vector2i(-1, i), Vector2i(1, 0)])
	for r in rand_felder:
		if _an_strasse(r[0]):
			return true   # liegt schon an der Strasse
	# Erst nur von der Mitte jeder Seite aus suchen, damit der Weg mittig am Gebaeude ankommt
	var mitte: Array = [g / 2] if g % 2 == 1 else [g / 2 - 1, g / 2]
	var mittig: Array = []
	for r in rand_felder:
		var t: Vector2i = r[0]
		var d: Vector2i = r[1]
		var seitlich: int = (t.x - k.x) if d.x == 0 else (t.y - k.y)
		if seitlich in mitte:
			mittig.append(r)
	if _weg_suchen(mittig, voll):
		return true
	return _weg_suchen(rand_felder, voll)

# Breitensuche von den Startfeldern zur naechsten Strasse oder zum naechsten Weg. true = gefunden.
func _weg_suchen(rand_felder: Array, voll: Dictionary) -> bool:
	var vorher := {}
	var start_richtung := {}
	var schritte := {}
	var schlange: Array = []
	for r in rand_felder:
		var t: Vector2i = r[0]
		if _am_weg(t):
			if zufahrten.has(t):
				zufahrten[t].append(r[1])
			else:
				zufahrten[t] = [r[1]]
			return true
		if kachel_gueltig(t) and not voll.has(t) and not _abgeschnitten(t) and boden.get(t, "gras") != "wasser" and not vorher.has(t):
			vorher[t] = t
			schritte[t] = 1
			start_richtung[t] = r[1]
			schlange.append(t)
	var i := 0
	while i < schlange.size():
		var t: Vector2i = schlange[i]
		i += 1
		for n in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)]:
			var u: Vector2i = t + n
			if _an_strasse(u) or _am_weg(u):
				var c: Vector2i = t
				while true:
					if not zufahrten.has(c):
						zufahrten[c] = []
					if vorher[c] == c:
						zufahrten[c].append(start_richtung[c])
						return true
					c = vorher[c]
			if schritte[t] < ZUFAHRT_MAX and kachel_gueltig(u) and not voll.has(u) and not _abgeschnitten(u) and boden.get(u, "gras") != "wasser" and not vorher.has(u):
				vorher[u] = t
				schritte[u] = int(schritte[t]) + 1
				schlange.append(u)
	return false

# Steinbruecke: Fahrbahn mit Rand und niedrigen Mauern an beiden Seiten.
# Reihenfolge: hintere Mauern, Fahrbahn, vordere Mauern (damit nichts falsch uebermalt wird).
const MAUER_HOEHE := 15.0

func _mauer(a: Vector2, b: Vector2, farbe: Color) -> void:
	var up := Vector2(0, -MAUER_HOEHE)
	var pa := iso(a)
	var pb := iso(b)
	draw_colored_polygon(PackedVector2Array([pa, pb, pb + up, pa + up]), farbe)
	draw_colored_polygon(PackedVector2Array([pa + up, pb + up, pb + up + Vector2(0, -4), pa + up + Vector2(0, -4)]), Color(0.76, 0.72, 0.66))

func _zeichne_bruecken(liste: Array) -> void:
	var r := STRASSE_BREITE / 2.0
	var rand := r + 0.1     # Rand der Fahrbahn
	var wand := r + 0.06    # Lage der Mauern
	var arme := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	for durchgang in 3:
		for k in liste:
			var m := Vector2(k) + Vector2(0.5, 0.5)
			if durchgang == 1:
				_fuelle(m - Vector2(rand, rand), m + Vector2(rand, rand), "stein")
				_fuelle(m - Vector2(r, r), m + Vector2(r, r), "strasse")
			for n in arme:
				if not strassen.has(k + n):
					continue
				var nv := Vector2(n)
				var quer := Vector2(abs(nv.y), abs(nv.x))
				if durchgang == 1:
					var a := m + nv * r - quer * rand
					var b := m + nv * 0.5 + quer * rand
					_fuelle(Vector2(minf(a.x, b.x), minf(a.y, b.y)), Vector2(maxf(a.x, b.x), maxf(a.y, b.y)), "stein")
					a = m + nv * r - quer * r
					b = m + nv * 0.5 + quer * r
					_fuelle(Vector2(minf(a.x, b.x), minf(a.y, b.y)), Vector2(maxf(a.x, b.x), maxf(a.y, b.y)), "strasse")
				elif durchgang == 0:
					_mauer(m - quer * wand, m - quer * wand + nv * 0.5, Color(0.5, 0.47, 0.43))   # hintere Mauer (innen dunkler)
				else:
					_mauer(m + quer * wand, m + quer * wand + nv * 0.5, Color(0.58, 0.55, 0.5))   # vordere Mauer
		_stapel_zeichnen()

func _ist_moderne_bruecke(k: Vector2i) -> bool:
	var v = strassen.get(k, false)
	return typeof(v) == TYPE_STRING and String(v) == "bruecke"

# Moderne Bruecke mit Radweg: jede gerade Reihe von Brueckenfeldern wird mit dem gemalten Stueck gezeichnet.
func _zeichne_moderne_bruecken(liste: Array) -> void:
	var frei: Dictionary = {}
	for k in liste:
		frei[k] = true
	var reihen: Array = []
	for k in liste:
		if not frei.has(k):
			continue
		var quer_x: bool = frei.has(k + Vector2i(1, 0)) or frei.has(k - Vector2i(1, 0))
		if not quer_x and not (frei.has(k + Vector2i(0, 1)) or frei.has(k - Vector2i(0, 1))):
			quer_x = strassen.has(k + Vector2i(1, 0)) or strassen.has(k - Vector2i(1, 0))
		var d := Vector2i(1, 0) if quer_x else Vector2i(0, 1)
		var a: Vector2i = k
		while frei.has(a - d):
			a -= d
		var n := 0
		while frei.has(a + d * n):
			frei.erase(a + d * n)
			n += 1
		reihen.append([a, d, n, _rampe_land(a - d, -d), _rampe_land(a + d * n, d)])
	for a in kreuzung:   # Ueber- und Unterfuehrungen am Gleis
		var e: Array = kreuzung[a]
		var d: Vector2i = e[1]
		var n: int = e[2]
		if range(n).all(func(i): return strassen.has(a + d * i)):
			reihen.append([a, d, n, _rampe_land(a - d, -d, KREUZ_RAMPE), _rampe_land(a + d * n, d, KREUZ_RAMPE), e[0]])
	_neue_reihen = reihen
	for reihe in reihen:
		_bruecke_unten(reihe)
	_bruecken_decks.call_deferred()

# Pfeiler und Fahrbahn liegen als eigene Stuecke ueber den Booten (die fahren darunter durch), aber unter allem,
# was oben faehrt und geht (Wunsch des Nutzers 25.12.2026)
var _deck_knoten: Array = []
var _deck_stand: Array = []

func deck_sortier(r: Array) -> float:
	if r.size() > 5:   # Ueberfuehrung: liegt ueber dem Zug, der darunter durchfaehrt
		return iso(Vector2(r[0]) + Vector2(r[1]) * int(r[2]) + Vector2(Vector2i(r[1].y, r[1].x))).y + 24.0
	return iso(Vector2(r[0]) - Vector2(r[1]) * (float(r[3]) + 0.3)).y

func _bruecken_decks() -> void:
	if _deck_stand == _neue_reihen:
		return
	_deck_stand = _neue_reihen.duplicate(true)
	for n in _deck_knoten:
		if is_instance_valid(n):
			n.queue_free()
	_deck_knoten.clear()
	for r in _neue_reihen:
		if r.size() > 5 and r[5] == "unter":   # die Unterfuehrung liegt ganz im Boden
			continue
		var n := Node2D.new()
		n.position = Vector2(0, deck_sortier(r))
		n.draw.connect(func():
			n.draw_set_transform(-n.position)
			if r.size() > 5:
				_ueberfuehrung_bild(n, r)
				return
			if int(r[2]) >= 3:
				_stein_bild(n, r)
			else:
				_bruecke_bild(n, r))
		_ebene.add_child(n)
		_deck_knoten.append(n)

# Die moderne Bruecke steigt schon auf dem Ufer an und steht auf Pfeilern hoch ueber dem Wasser (Wunsch des Nutzers 25.12.2026)
const BRUECKE_RAMPE := 1.35     # Kacheln bis zur vollen Hoehe, wenn am Ufer kein Platz ist
const BRUECKE_BETON := [Color(0.72, 0.70, 0.65), Color(0.55, 0.54, 0.51), Color(0.18, 0.17, 0.16)]   # vorn, seitlich, Linie
var _neue_reihen: Array = []    # [erste Wasserkachel, Richtung, Laenge, Rampenkacheln davor, danach]

# So viele gerade Strassenfelder (hoechstens zwei) taugen am Ufer als Rampe
func _rampe_land(k: Vector2i, d: Vector2i, hoechstens: int = 2) -> int:
	var n := 0
	while n < hoechstens:
		var t: Vector2i = k + d * n
		if not strassen.has(t) or boden.get(t, "gras") == "wasser" or ist_parkplatz(t) or _ist_autobahn(t) or not schraeg_von("strasse", t).is_empty():
			break
		if arme_von(t).any(func(a): return a != d and a != -d):
			break
		n += 1
	return n

# Hoehe der Fahrbahn, s in Kacheln ab der ersten Wasserkachel (auf dem Ufer davor also negativ)
func _hub_bei(s: float, r: Array) -> float:
	if int(r[2]) < 3 and r.size() < 6:   # ganz kurze Bruecken bleiben flach
		return 0.0
	var h := 1.0
	for seite in [[s, float(r[3])], [float(r[2]) - s, float(r[4])]]:
		var lang: float = seite[1] + 0.4 if seite[1] > 0.0 else BRUECKE_RAMPE
		h = minf(h, smoothstep(0.0, lang, seite[0] + seite[1]))
	if r.size() > 5:
		return (UEBER_HOCH if r[5] == "ueber" else -UNTER_TIEF) * h
	return _stein_hub(s, float(r[2]))

# So hoch liegt die Fahrbahn der modernen Bruecke an dieser Stelle; 0 = keine Bruecke
func neue_bruecke_hub(kachel: Vector2) -> float:
	for r in _neue_reihen:
		var d := Vector2(r[1])
		var ab: Vector2 = kachel - Vector2(r[0])
		var quer: float = ab.y if d.x != 0.0 else ab.x
		var s: float = ab.dot(d)
		var vor: float = float(r[3])
		var nach: float = float(r[4])
		if r.size() == 5 and int(r[2]) >= 3:   # die Steinbruecke reicht so weit wie ihr Bild
			vor = (STEIN_DURCH[0] - STEIN_MITTE[0].x) / (STEIN_DURCH[1] - STEIN_DURCH[0]) * int(r[2])
			nach = (STEIN_MITTE[-1].x - STEIN_DURCH[1]) / (STEIN_DURCH[1] - STEIN_DURCH[0]) * int(r[2])
		if quer >= 0.0 and quer < 1.0 and s >= -vor and s <= float(r[2]) + nach:
			return _hub_bei(s, r)
	return 0.0

# ---- Ueber- und Unterfuehrungen am Gleis (Wunsch des Nutzers 1.1.2027) ----
const UEBER_HOCH := 82.0    # Zug und Fahrdraht passen darunter
const KREUZ_RAMPE := 5      # Felder Rampe je Seite, soweit die Strasse gerade ist (Wunsch des Nutzers 1.1.2027: nicht so steil)
const UNTER_TIEF := 22.0
var kreuzung: Dictionary = {}      # erstes Feld -> ["ueber"/"unter", Richtung der Strasse, Laenge]
var kreuz_felder: Dictionary = {}  # Feld -> "ueber"/"unter": hier gibt es keinen Bahnuebergang

func kreuz_auffrischen() -> void:
	kreuz_felder.clear()
	for a in kreuzung:
		var e: Array = kreuzung[a]
		for i in int(e[2]):
			kreuz_felder[a + (e[1] as Vector2i) * i] = e[0]
	if _schienen_bild != null:
		_schienen_bild.queue_redraw()
	if aussenring != null:
		aussenring.queue_redraw()
	queue_redraw()

# In der Unterfuehrung unter dem Gleis: dort sieht man kein Fahrzeug
func unter_deckel(p: Vector2) -> bool:
	return kreuz_felder.get(Vector2i(p.floor()), "") == "unter"

# Wo darf Max eine bauen? Auf oder neben einem Bahnuebergang mit gerader Strasse davor und danach.
# uebergaenge = Verkehr._uebergaenge(). [erstes Feld, Richtung, Laenge] oder leer
func kreuz_stelle(k: Vector2i, uebergaenge: Dictionary) -> Array:
	var fund := Vector2i(-9999, -9999)
	for d in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if uebergaenge.has(k + d):
			fund = k + d
			break
	if fund.x == -9999:
		return []
	var quer := Vector2i(1, 0) if uebergaenge[fund][1] else Vector2i(0, 1)
	var a: Vector2i = fund
	var b: Vector2i = fund
	var kuenftig: Dictionary = {}   # hier kommt vielleicht noch das zweite Gleis
	if aussenring != null:
		for f in aussenring.wunsch_felder():
			kuenftig[f] = true
	var gleis := func(t: Vector2i) -> bool: return strassen.has(t) and (kuenftig.has(t) or schienen.has(t) or (bahn != null and (t.x == bahn.spalte or bahn.im_weg(t))))
	while gleis.call(a - quer) and (b - a).length() < 3.0:
		a -= quer
	while gleis.call(b + quer) and (b - a).length() < 3.0:
		b += quer
	var n: int = (b - a).x + (b - a).y + 1
	if _rampe_land(a - quer, -quer) < 1 or _rampe_land(a + quer * n, quer) < 1:
		return []
	return [a, quer, n]

# Die Strasse taucht ab (gemaltes Bild, Bogen U2, `python tools/schlucht_schneiden.py unterfuehrung`). Es liegt im Boden,
# die Gleise laufen ueber die Decke. Senkrecht bleibt senkrecht: jeder Streifen wird nur laengs der Strasse verschoben.
# Fuer beide Strassenrichtungen dasselbe Bild, in der anderen steht es von selbst gespiegelt.
const UNTER_BILD := preload("res://assets/landschaft/unterfuehrung.png")
const UNTER_BODEN := [Vector2(62, 40), Vector2(1335, 500)]   # Strassenmitte an beiden Enden im Bild: die Bodenhoehe
const UNTER_DURCH := [470.0, 905.0]    # hier beginnt und endet die Betondecke
const UNTER_MASS := 0.62               # Welt-Pixel je Bild-Pixel in der Hoehe
const UNTER_WEICH := [25.0, 190.0]     # wie UEBER_WEICH

func _unterfuehrung(r: Array) -> void:
	var dv := Vector2(r[1])
	var a: Vector2 = Vector2(r[0]) + Vector2(dv.y, dv.x) * 0.5
	var n: float = r[2]
	var bild: Vector2 = UNTER_BILD.get_size()
	var xs: Array = [UNTER_DURCH[0], UNTER_DURCH[1]]
	for i in 7:
		var e: float = lerpf(0.0, UNTER_WEICH[1], i / 6.0)
		xs.append_array([e, bild.x - e])
	xs.sort()
	var ecke := func(x: float, y: float) -> Vector2:
		var s: float
		if x < UNTER_DURCH[0]:
			s = remap(x, UNTER_BODEN[0].x, UNTER_DURCH[0], -float(r[3]), -0.45)
		elif x < UNTER_DURCH[1]:
			s = remap(x, UNTER_DURCH[0], UNTER_DURCH[1], -0.45, n + 0.45)   # etwas breiter als die Gleise: so schaut das Tor hervor
		else:
			s = remap(x, UNTER_DURCH[1], UNTER_BODEN[1].x, n + 0.45, n + float(r[4]))
		var boden_y: float = remap(x, UNTER_BODEN[0].x, UNTER_BODEN[1].x, UNTER_BODEN[0].y, UNTER_BODEN[1].y)
		return iso(a + dv * s) + Vector2(0, (y - boden_y) * UNTER_MASS)
	for j in xs.size() - 1:
		var x0: float = xs[j]
		var x1: float = xs[j + 1]
		if x1 - x0 < 1.0:
			continue
		var f0 := _weich(x0, bild.x, UNTER_WEICH)
		var f1 := _weich(x1, bild.x, UNTER_WEICH)
		draw_polygon(PackedVector2Array([ecke.call(x0, 0.0), ecke.call(x1, 0.0), ecke.call(x1, bild.y), ecke.call(x0, bild.y)]), PackedColorArray([f0, f1, f1, f0]),
			PackedVector2Array([Vector2(x0, 0) / bild, Vector2(x1, 0) / bild, Vector2(x1, bild.y) / bild, Vector2(x0, bild.y) / bild]), UNTER_BILD)

# Unter der Fahrbahn: Schatten auf dem Wasser (Boegen, Pfeiler und Mauern sind im gemalten Bild)
func _bruecke_unten(r: Array) -> void:
	var n: int = r[2]
	if r.size() > 5 and r[5] == "unter":
		_unterfuehrung(r)
		return
	if r.size() > 5 or n < 3:
		return
	var dv := Vector2(r[1])
	var qv := Vector2(dv.y, dv.x)
	var a: Vector2 = Vector2(r[0]) + qv * 0.5
	var schatten := PackedVector2Array()
	for e in [Vector2(0.1, -0.42), Vector2(n - 0.1, -0.42), Vector2(n - 0.1, 0.5), Vector2(0.1, 0.5)]:
		schatten.append(iso(a + dv * e.x + qv * e.y))
	draw_colored_polygon(schatten, Color(0.05, 0.12, 0.16, 0.42))

# Gemaltes Brueckenstueck (tools/deko_schneiden.py). Im Bild laeuft es von links unten nach rechts oben; hier wird
# es so verzerrt, dass seine Fahrbahn genau auf den Kacheln liegt. Lange Bruecken bestehen aus mehreren Stuecken.
const BRUECKE_NEU := preload("res://assets/landschaft/bruecke_1990.png")
const BRUECKE_MITTE := Vector2(258, 242)        # Mitte der Fahrbahn im Bild
const BRUECKE_LAENGS := Vector2(350, -201)    # von Ende zu Ende
const BRUECKE_QUER := Vector2(82, 47.5)         # von Gelaender zu Gelaender
const BRUECKE_BREIT := 0.96                   # Kacheln

func _bruecke_bild(z: CanvasItem, r: Array) -> void:
	var d: Vector2i = r[1]
	var hoch: bool = int(r[2]) >= 3 or r.size() > 5   # mit Rampen
	var vor: int = r[3] if hoch else 0
	var start: Vector2i = (r[0] as Vector2i) - d * vor
	var n: int = int(r[2]) + vor + (int(r[4]) if hoch else 0)
	var stuecke: int = 1   # ein durchgehendes Stueck: aneinandergesetzte Bilder gaben eine Kante in der Mitte (Wunsch des Nutzers 26.12.2026)
	var lang: float = float(n) / stuecke
	var dv := Vector2(d)
	var laengs: Vector2 = iso(-dv * lang) - iso(Vector2.ZERO)   # nach hinten
	var quer: Vector2 = iso(Vector2(d.y, d.x) * BRUECKE_BREIT) - iso(Vector2.ZERO)   # nach vorne
	var anfang: Vector2 = Vector2(start) + Vector2(0.5, 0.5) - dv * 0.5
	var mass: Vector2 = BRUECKE_NEU.get_size()
	const STREIFEN := 48   # in schmalen Streifen, damit sich die Fahrbahn an den Ufern hebt
	for i in stuecke:   # von hinten nach vorn
		var mitte: Vector2 = iso(anfang + dv * lang * (i + 0.5))
		for j in STREIFEN:
			var pts := PackedVector2Array()
			var uvs := PackedVector2Array()
			for e in [Vector2(j, -1.6), Vector2(j + 1, -1.6), Vector2(j + 1, 1.6), Vector2(j, 1.6)]:
				var u: float = lerpf(-0.6 if i == stuecke - 1 else -0.5, 0.6 if i == 0 else 0.5, e.x / STREIFEN)   # innen buendig, keine Naht
				var s: float = clampf(lang * (i + 0.5 - u), 0.0, float(n))
				pts.append(mitte + laengs * u + quer * e.y - Vector2(0, _hub_bei(s - vor, r)))
				uvs.append((BRUECKE_MITTE + BRUECKE_LAENGS * (u if absf(u) > 0.5 else u * 0.95) + BRUECKE_QUER * e.y) / mass)
			z.draw_colored_polygon(pts, Color.WHITE, uvs, BRUECKE_NEU)

# Ueberfuehrung aus dem gemalten Bild (Bogen U1): in senkrechten Streifen auf die Rampen gelegt, so passt sie zu jeder Laenge,
# und die Fahrbahn liegt genau dort, wo die Autos fahren. Punkte im Bild: Mitte der Fahrbahn, Enden der Durchfahrt.
const UEBER_BILD := preload("res://assets/landschaft/ueberfuehrung.png")
const UEBER_MITTE := [Vector2(100, 66), Vector2(440, 150), Vector2(900, 243), Vector2(1050, 286), Vector2(1250, 357),
	Vector2(1420, 418), Vector2(1620, 522), Vector2(1980, 715), Vector2(2300, 870)]
const UEBER_DURCH := [1060.0, 1380.0]   # hier beginnt und endet das ebene Stueck
const UEBER_MASS := 0.45                # Welt-Pixel je Bild-Pixel in der Hoehe
const UEBER_WEICH := [90.0, 390.0]      # Bild-Punkte vom Rand: dort beginnt das Bild und ist es ganz da (weicher Uebergang zur Strasse, 1.1.2027)

# Deckkraft an der Stelle x im Bild: an beiden Enden laeuft es weich in die Strasse aus
static func _weich(x: float, breit: float, bereich: Array) -> Color:
	return Color(1, 1, 1, smoothstep(bereich[0], bereich[1], minf(x, breit - x)))

func _ueberfuehrung_bild(z: CanvasItem, r: Array) -> void:
	var dv := Vector2(r[1])
	var a: Vector2 = Vector2(r[0]) + Vector2(dv.y, dv.x) * 0.5
	var n: float = r[2]
	var bild: Vector2 = UEBER_BILD.get_size()
	var xs: Array = [0.0, bild.x, UEBER_DURCH[0], UEBER_DURCH[1]]
	for i in 49:
		xs.append(bild.x * i / 48.0)
	for p in UEBER_MITTE:
		xs.append(p.x)
	xs.append_array([UEBER_WEICH[0], UEBER_WEICH[1], bild.x - UEBER_WEICH[1], bild.x - UEBER_WEICH[0]])
	xs.sort()
	var ecke := func(x: float, y: float) -> Vector2:
		var s: float
		if x < UEBER_DURCH[0]:
			s = remap(x, UEBER_MITTE[0].x, UEBER_DURCH[0], -float(r[3]), 0.0)
		elif x < UEBER_DURCH[1]:
			s = remap(x, UEBER_DURCH[0], UEBER_DURCH[1], 0.0, n)
		else:
			s = remap(x, UEBER_DURCH[1], UEBER_MITTE[-1].x, n, n + float(r[4]))
		var i := 1
		while i < UEBER_MITTE.size() - 1 and x > UEBER_MITTE[i].x:
			i += 1
		var mitte: float = remap(x, UEBER_MITTE[i - 1].x, UEBER_MITTE[i].x, UEBER_MITTE[i - 1].y, UEBER_MITTE[i].y)
		return iso(a + dv * s) + Vector2(0, (y - mitte) * UEBER_MASS - _hub_bei(s, r))
	for j in xs.size() - 1:
		var x0: float = xs[j]
		var x1: float = xs[j + 1]
		if x1 - x0 < 1.0:
			continue
		var pts := PackedVector2Array([ecke.call(x0, 0.0), ecke.call(x1, 0.0), ecke.call(x1, bild.y), ecke.call(x0, bild.y)])
		var uvs := PackedVector2Array([Vector2(x0, 0) / bild, Vector2(x1, 0) / bild, Vector2(x1, bild.y) / bild, Vector2(x0, bild.y) / bild])
		var f0 := _weich(x0, bild.x, UEBER_WEICH)
		var f1 := _weich(x1, bild.x, UEBER_WEICH)
		z.draw_polygon(pts, PackedColorArray([f0, f1, f1, f0]), uvs, UEBER_BILD)

# Steinbruecke mit drei Boegen (Bogen BR1): unverzerrt in einem Stueck, nur senkrecht schraeg gestellt, damit die beiden
# Strassenenden im Bild auf der Strasse liegen (1.1.2027: in Streifen verbogen sah die Seite nicht gut aus).
# Die Widerlager liegen an den Ufern, die Autos fahren der gemalten Fahrbahn nach.
const STEIN_BILD := preload("res://assets/landschaft/bruecke_stein.png")
const STEIN_MITTE := [Vector2(100, 107), Vector2(440, 182), Vector2(900, 273), Vector2(1050, 314), Vector2(1400, 442),
	Vector2(1550, 516), Vector2(1900, 702), Vector2(2300, 912)]   # Mitte der Fahrbahn im Bild, erstes und letztes am Boden
const STEIN_DURCH := [560.0, 1690.0]   # von Widerlager zu Widerlager: das liegt ueber dem Wasser
const STEIN_WEICH := 230.0             # so viele Bild-Punkte laufen an den Enden weich aus

# Gerade am Boden durch die beiden Enden
func _stein_boden(x: float) -> float:
	return remap(x, STEIN_MITTE[0].x, STEIN_MITTE[-1].x, STEIN_MITTE[0].y, STEIN_MITTE[-1].y)

# Hoehe je Bild-Punkt; etwas mehr als in der Breite, damit die Fahrbahn so breit wie die Strasse wirkt
func _stein_mass(n: float) -> float:
	return n * 64.0 / (STEIN_DURCH[1] - STEIN_DURCH[0]) * 1.3

func _stein_hub(s: float, n: float) -> float:
	var x: float = remap(s, 0.0, n, STEIN_DURCH[0], STEIN_DURCH[1])
	if x <= STEIN_MITTE[0].x or x >= STEIN_MITTE[-1].x:
		return 0.0
	var i := 1
	while i < STEIN_MITTE.size() - 1 and x > STEIN_MITTE[i].x:
		i += 1
	var mitte: float = remap(x, STEIN_MITTE[i - 1].x, STEIN_MITTE[i].x, STEIN_MITTE[i - 1].y, STEIN_MITTE[i].y)
	return maxf(0.0, _stein_boden(x) - mitte) * _stein_mass(n)

func _stein_bild(z: CanvasItem, r: Array) -> void:
	var dv := Vector2(r[1])
	var a: Vector2 = Vector2(r[0]) + Vector2(dv.y, dv.x) * 0.5
	var n: float = r[2]
	var bild: Vector2 = STEIN_BILD.get_size()
	var ecke := func(x: float, y: float) -> Vector2:
		return iso(a + dv * remap(x, STEIN_DURCH[0], STEIN_DURCH[1], 0.0, n)) + Vector2(0, (y - _stein_boden(x)) * _stein_mass(n))
	var xs: Array = [0.0, STEIN_WEICH, bild.x - STEIN_WEICH, bild.x]
	for i in 3:
		var pts := PackedVector2Array([ecke.call(xs[i], 0.0), ecke.call(xs[i + 1], 0.0), ecke.call(xs[i + 1], bild.y), ecke.call(xs[i], bild.y)])
		var uvs := PackedVector2Array([Vector2(xs[i], 0) / bild, Vector2(xs[i + 1], 0) / bild, Vector2(xs[i + 1], bild.y) / bild, Vector2(xs[i], bild.y) / bild])
		var links := Color(1, 1, 1, 0.0 if i == 0 else 1.0)
		var rechts := Color(1, 1, 1, 0.0 if i == 2 else 1.0)
		z.draw_polygon(pts, PackedColorArray([links, rechts, rechts, links]), uvs, STEIN_BILD)

func gebaeude_bild(id: String, stufe: int) -> Texture2D:
	if BILD_ERSATZ.has(id) and not ResourceLoader.exists(GEBAEUDE_PFAD % [id, 1]):
		id = BILD_ERSATZ[id]
	# Fehlt das Bild dieser Stufe, nimm die naechstniedrigere
	for s in range(stufe, 0, -1):
		var pfad := GEBAEUDE_PFAD % [id, s]
		if ResourceLoader.exists(pfad):
			return load(pfad)
	return null

const KantenDaten = preload("res://scripts/KantenDaten.gd")
var _kanten_cache: Dictionary = {}
var _hoehen_cache: Dictionary = {}

# Wie flach die Grundflaeche im Bild ist: Soll-Halbhoehe (2:1) geteilt durch die gemessene.
# Gemini-Bilder sind meist etwas zu steil, so passt die Platte wieder auf den Kachel-Rahmen.
func _hoehen_faktor(tex: Texture2D) -> float:
	var key: String = tex.resource_path
	if _hoehen_cache.has(key):
		return _hoehen_cache[key]
	if KantenDaten.MASSE.has(key.get_file().get_basename()):
		return KantenDaten.MASSE[key.get_file().get_basename()][1]
	var f := 1.0
	var img: Image = tex.get_image()
	if img != null and not img.is_empty():
		var w := img.get_width()
		var top := -1
		for y in img.get_height():
			if img.get_pixel(3, y).a > 0.04:
				top = y
				break
		if top >= 0:
			var halb: float = float(img.get_height()) - _kantendicke(tex) - float(top)
			if halb > 10.0:
				f = clampf((w / 4.0) / halb, 0.8, 1.05)
	_hoehen_cache[key] = f
	return f

# Dicke der Erdkante in Bildpixeln: Hoehe des Bildrands ganz links/rechts
func _kantendicke(tex: Texture2D) -> float:
	var key: String = tex.resource_path
	if _kanten_cache.has(key):
		return _kanten_cache[key]
	if KantenDaten.MASSE.has(key.get_file().get_basename()):   # Bilder mit weichem Rand: feste Masse (tools/uebergaenge.py)
		return KantenDaten.MASSE[key.get_file().get_basename()][0]
	var dicke := 0.0
	var img: Image = tex.get_image()
	if img != null and not img.is_empty():
		var w := img.get_width()
		for x in [3, w - 4]:
			var lo := -1
			var hi := -1
			for y in img.get_height():
				if img.get_pixel(x, y).a > 0.04:
					if lo < 0:
						lo = y
					hi = y
			if lo >= 0:
				dicke = maxf(dicke, float(hi - lo))
	_kanten_cache[key] = dicke
	return dicke

# Windraeder: Bild ohne Fluegel, die Fluegel drehen sich darueber (tools/windrad_fluegel.py)
const WindradDaten = preload("res://scripts/WindradDaten.gd")
const RotorScript = preload("res://scripts/Rotor.gd")

func _raeder_dran(spr: Sprite2D, id: String, faerben: bool) -> void:
	var voll: Texture2D = spr.texture
	spr.texture = load("res://assets/windrad/%s.png" % id)
	var naben: Array = WindradDaten.NABEN[id]
	for i in naben.size():
		var mitte: Vector2 = spr.offset + Vector2(naben[i])
		var rad := Node2D.new()
		rad.set_script(RotorScript)
		rad.position = mitte
		rad.rotation = fmod(i * 0.7 + voll.get_width() * 0.01, TAU)   # nicht alle im Gleichschritt
		rad.use_parent_material = faerben
		var fluegel: Texture2D = load("res://assets/windrad/%s_%d_f.png" % [id, i])
		for n in 3:
			var f := Sprite2D.new()
			f.texture = fluegel
			f.rotation = TAU * n / 3.0
			f.use_parent_material = faerben
			rad.add_child(f)
		spr.add_child(rad)
		var kappe := Sprite2D.new()
		kappe.texture = load("res://assets/windrad/%s_%d_n.png" % [id, i])
		kappe.position = mitte
		kappe.use_parent_material = faerben
		spr.add_child(kappe)

# Busbahnhof: Bild ohne den gemalten Bus vorn, echte Busse fahren durch (Busbahnhof.gd, Verkehr.gd). Baum und Schild
# stehen vor der Fahrspur: eigenes Bild, einsortiert zwischen den Bussen und dem Verkehr vor dem Haus.
func _spur_frei(knoten: Node2D, id: String) -> void:   # id = Ordner in assets: busbahnhof, ladepark
	var spr: Sprite2D = knoten.get_meta("bilder")[0]
	spr.texture = load("res://assets/%s/leer.png" % id)
	var vorn := Node2D.new()
	var b := Sprite2D.new()
	b.texture = load("res://assets/%s/vorn.png" % id)
	b.centered = false
	b.offset = spr.offset
	b.scale = spr.scale
	b.material = spr.material
	var ab: float = knoten.position.y - BUS_VORN   # vom Sortierpunkt bis zur vorderen Ecke
	b.position = Vector2(0, ab)
	vorn.add_child(b)
	vorn.modulate = knoten.modulate
	_ebene.add_child(vorn)
	var mit := RemoteTransform2D.new()   # wandert beim Verschieben mit
	mit.position = Vector2(0, -ab)
	knoten.add_child(mit)
	mit.remote_path = mit.get_path_to(vorn)
	knoten.tree_exiting.connect(vorn.queue_free)

const BUS_VORN := 0.8    # Sortierhoehe vor den Bussen (0.5), hinter dem Verkehr auf der Strasse (1)

# Vergnuegungspark: Bild ohne Gondeln und Zug, Kirmes.gd zeichnet sie bewegt darueber (tools/kirmes_bewegung.py)
const KirmesDaten = preload("res://scripts/KirmesDaten.gd")
const KirmesScript = preload("res://scripts/Kirmes.gd")
const FeldFahrzeug = preload("res://scripts/FeldFahrzeug.gd")
const Reben = preload("res://scripts/Reben.gd")
const Tanzen = preload("res://scripts/Tanzen.gd")

func _kirmes_dran(spr: Sprite2D, id: String, faerben: bool) -> void:
	var leer := "res://assets/kirmes/%s.png" % id
	if not ResourceLoader.exists(leer):
		return
	spr.texture = load(leer)
	var k := Node2D.new()
	k.set_script(KirmesScript)
	k.id = id
	k.position = spr.offset
	k.use_parent_material = faerben
	spr.add_child(k)

# Auf Teichen schwimmen Enten herum (Wunsch des Nutzers 29.12.2026)
const EntenWege = preload("res://scripts/EntenWege.gd")
const Enten = preload("res://scripts/Enten.gd")

func _enten_dran(spr, id: String) -> void:
	if not is_instance_valid(spr) or SIM:
		return
	var e: Node2D = Enten.new()
	e.id = id
	e.welt = self
	spr.add_child(e)

func _sprite(tex: Texture2D, groesse: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	# Die Bilder haben unten eine Erdkante (Plattendicke). Damit die Oberflaeche genau auf dem
	# Kachel-Rahmen liegt, wird das Bild um diese Dicke nach unten geschoben.
	s.offset = Vector2(-tex.get_width() / 2.0, -tex.get_height() + _kantendicke(tex))
	var faktor: float = groesse * KACHEL_B / float(tex.get_width())
	s.scale = Vector2(faktor, faktor * _hoehen_faktor(tex))
	return s

# Massstab: so viele Kacheln breit wird das Bild gezeichnet, mitten auf dem Grundstueck. Ohne Eintrag fuellt es den Platz.
# Damit sind Tueren und Autos ueberall etwa gleich gross (eine Lagerhalle ist nicht groesser als der Dom).
# Fabriken und Werke fuellen ihren ganzen Grund (Wunsch des Nutzers 23.12.2026), darum stehen sie hier nicht mehr.
const MASSSTAB := {
	"musikcafe": 1.8, "weingut": 2.8, "tanzlokal": 2.5, "oekoclub": 2.6,
	"sender": 1.7, "burg": 3.3, "almhuette": 1.45, "almstall": 1.5, "almjause": 1.45, "almsolar": 1.45,   # passen auf den Berg
	"anlegestelle": 1.7,   # die Rampe endet am Gehsteig
	"minirecycling": 1.1,   # Schuppen und Tonnen sollen neben Haeusern klein sein (Wunsch des Nutzers 25.12.2026)
	"laden": 1.95, "greissler": 1.7, "einfamilienhaus": 1.8, "einfamilienhaus_fachwerk": 1.8, "einfamilienhaus_bungalow": 1.8, "reihenhaus": 2.6, "biohof": 3.7, "holzsiedlung": 3.8, "gruendach": 3.0,
	"forschungshalle": 3.5, "klimahaus": 3.4, "bibliothek": 2.6,
	# staedtische Haeuser: Stockwerke so hoch wie bei Altbau und Universitaet (Wunsch des Nutzers 27.12.2026)
	"schule": 2.8, "schule_2020": 3.1, "kindergarten": 2.0, "kindergarten_2020": 2.4, "supermarkt": 2.3, "supermarkt_2020": 2.5,
	"krankenhaus": 3.4, "feuerwehr": 2.5, "bankhaus": 1.7, "bankhaus_2020": 1.8,
	"altschule": 2.0, "altschule_2000": 2.0, "altschule_2020": 2.0, "arzt": 1.8, "arzt_2000": 1.7, "arzt_2020": 1.7, "apotheke": 1.8, "apotheke_2000": 1.8, "apotheke_2020": 1.8, "bankhaus_2000": 1.8, "schule_2000": 2.7,
	"kindergarten_2000": 2.2, "krankenhaus_2000": 3.4, "polizei_2000": 1.9, "feuerwehr_2000": 2.5, "rettung_2000": 2.3, "supermarkt_2000": 2.5,
	"polizei": 2.0, "polizei_2020": 2.0, "rettung": 2.0, "rettung_2020": 2.3,
}

static func massstab(bild_id: String, groesse: int) -> float:
	return minf(groesse, float(MASSSTAB.get(bild_id, groesse)))

# Gebaeude anzeigen oder austauschen.
# art: "leer" = Bauplatz, sonst Gebaeudetyp (bestimmt die Farbe des Platzhalters)
# rauch: Staerke 0..1 fuer Schornsteine (nur wenn das Gebaeude Schadstoffe ausstoesst)
# Baustelle: das Haus waechst von unten nach oben (Wunsch des Nutzers 23.12.2026).
# Oberhalb der Baukante ist es leicht durchsichtig zu sehen, an der Kante laeuft ein gelber Strich.
const BAU_SHADER := """
shader_type canvas_item;
uniform float anteil = 0.0;
uniform bool waechst = false;
void fragment() {
	float kante = 1.0 - anteil;
	if (!waechst) {
		COLOR.a *= 0.55;
	} else if (UV.y < kante) {
		COLOR.a *= 0.45;
	} else if (UV.y < kante + 0.012 && anteil < 0.99) {
		COLOR.rgb = vec3(1.0, 0.82, 0.25);
	}
}
"""
var _bau_shader: Shader = null
# false = das ganze Haus ist leicht durchsichtig, bis es fertig ist (Wunsch des Nutzers 24.12.2026); true = es waechst von unten
var bau_waechst := false

# Wird das Gebaeude gerade umgebaut oder modernisiert, staubt es (Wunsch des Nutzers 24.12.2026)
var umbau_orte: Dictionary = {}   # hier wird gerade umgebaut: keine Leute und Tiere
func garten_offen(oid: String) -> bool:
	return gaerten.has(oid) and not umbau_orte.has(oid)

func setze_umbau(oid: String, an: bool, zaun: bool = false) -> void:
	if an:
		umbau_orte[oid] = true
	else:
		umbau_orte.erase(oid)
	var n = _knoten.get(oid)
	if n == null and oid == "bahnhof" and bahn != null:   # den zeichnet Bahn.gd
		n = bahn._haus
	if n == null or n.has_meta("staub") == an:
		return
	for spr in n.get_meta("bilder", []):
		for kind in spr.get_children():
			if kind is Enten:
				kind.visible = not an
	if an:
		n.set_meta("zaun", [_baustelle_teil(n, oid, 0), _baustelle_teil(n, oid, 1)] if zaun else [])
		n.set_meta("staub", _baustelle_teil(n, oid, 2))
	else:
		for z in n.get_meta("zaun", []) + [n.get_meta("staub")]:
			z.queue_free()
		n.remove_meta("staub")
		n.remove_meta("zaun")

# 0 = Zaun hinten, 1 = Zaun vorne, 2 = Staub (scripts/Baustelle.gd)
func _baustelle_teil(n: Node2D, oid: String, teil: int) -> Node2D:
	var b: Node2D = preload("res://scripts/Baustelle.gd").new()
	b.teil = teil
	b.welt = self
	var f: Array = haus_flaechen[oid] if haus_flaechen.has(oid) or bahn == null else [bahn.bahnhof, 4, 4]
	b.g = float(f[1])
	b.tf = float(f[2])
	var ort: Vector2 = n.position + (n.get_parent().position if n.get_parent() != _ebene else Vector2.ZERO)
	b.position = (unten(f[0], f[1], f[2]) - ort) / n.scale
	b.scale = Vector2.ONE / n.scale
	b.show_behind_parent = teil == 0 and n is Sprite2D
	n.add_child(b)
	if teil == 0:
		n.move_child(b, 0)
	return b

func setze_bau(oid: String, anteil: float) -> void:
	var n = _knoten.get(oid)
	if n == null:
		return
	if _bau_shader == null:
		_bau_shader = Shader.new()
		_bau_shader.code = BAU_SHADER
	if not n.has_meta("staub"):   # Bauzaun rundherum und Staub
		_baustelle_teil(n, oid, 0)
		_baustelle_teil(n, oid, 1)
		n.set_meta("staub", _baustelle_teil(n, oid, 2))
	var a: float = 0.12 + 0.88 * anteil   # der Grund ist von Anfang an da
	for spr in n.get_meta("bilder", []):
		if not (spr.material is ShaderMaterial and spr.material.shader == _bau_shader):
			var m := ShaderMaterial.new()
			m.shader = _bau_shader
			spr.material = m
		spr.material.set_shader_parameter("anteil", a)
		spr.material.set_shader_parameter("waechst", bau_waechst)
		for kind in spr.get_children():   # Windrad-Fluegel erst, wenn oben gebaut wird
			kind.visible = bau_waechst and anteil > 0.9

func zeige(oid: String, kachel: Vector2i, groesse: int, bild_id: String, stufe: int, art: String, name_text: String, transparenz: float = 1.0, rauch: float = 0.0, tiefe: int = 0) -> void:
	if tiefe <= 0:
		tiefe = groesse
	if oid == Seilbahn.PLATZ:
		_setze_seilbahn(kachel, groesse)
	# Alte Fabrik (5 x 5): das grosse Werksgelaende mit Bueroturm, Portal und Versand
	if bild_id == "alte_fabrik" and groesse >= 5 and groesse == tiefe and ResourceLoader.exists(GEBAEUDE_PFAD % ["fabrikwerk", 1]):
		bild_id = "fabrikwerk"
	# Park-and-ride am grossen Gleis: Bild ohne gemaltes Gleis, die echten Zuege fahren am Bahnsteig vorbei (Bahn.gd)
	var fs: int = bahn.fern_spalte() if bahn != null else -9999   # an der Geraden gegenueber (Wunsch des Nutzers 31.12.2026)
	var fern_ab: int = kachel.x - fs + (BAHNHOF_LINKS if bild_id == "sbahn" else 0)
	if bild_id in GLEIS_BAUTEN and art != "leer" and fs > -900 and fern_ab in [0, 1]:
		bild_id += "_gleis"
		var links: bool = fern_ab == 0 and fern_doppel.has(oid)   # das zweite Gleis rundherum liegt dort links
		gleis_halte[oid] = [kachel.y, groesse, art != "baustelle", links or fern_ab == 1, true, fs - 1 if links else fs]
	elif bild_id == "parkride" and art != "leer" and bahn != null and kachel.x in [bahn.spalte, bahn.spalte + 1]:
		bild_id = "parkride_gleis"
		gleis_halte[oid] = [kachel.y, groesse, art != "baustelle", kachel.x > bahn.spalte, false, bahn.spalte]   # das vierte: steht an zwei Gleisen
	elif bild_id == "sbahn" and art != "leer" and bahn != null and kachel.x in [bahn.spalte - BAHNHOF_LINKS, bahn.spalte - BAHNHOF_LINKS + 1]:
		bild_id = "sbahn_gleis"   # vorderer Teil; der hintere Bahnsteig ist ein eigener Knoten hinter den Zuegen
		gleis_halte[oid] = [kachel.y, groesse, art != "baustelle", kachel.x > bahn.spalte - BAHNHOF_LINKS, false, bahn.spalte]
	else:
		gleis_halte.erase(oid)
	# kleiner gezeichnete Haeuser stehen mitten auf dem Grund: so weit muss der Weg hinein
	var einzug: float = (groesse - massstab(bild_id, groesse)) / 2.0
	if not haus_flaechen.has(oid) or haus_flaechen[oid] != [kachel, groesse, tiefe] or haus_einzug.get(oid, 0.0) != einzug:
		haus_flaechen[oid] = [kachel, groesse, tiefe]
		haus_einzug[oid] = einzug
		queue_redraw()
	var wehr: bool = bild_id == "kleinwasser" and art != "leer"
	var halt: bool = BAHNHOF_GLEISE.has(bild_id) and art != "leer" and not spiegeln.has(oid)
	if bahnhoefe.has(oid) != halt or (halt and bahnhoefe[oid] != [kachel, groesse, BAHNHOF_GLEISE[bild_id]]):
		if halt:
			bahnhoefe[oid] = [kachel, groesse, BAHNHOF_GLEISE[bild_id]]
		else:
			bahnhoefe.erase(oid)
		if _schienen_bild != null:
			_schienen_bild.queue_redraw()
	baeche.muendung(oid, kachel, groesse, bild_id if art != "leer" else "")
	if klein_wehre.has(oid) != wehr or (wehr and klein_wehre[oid] != kachel):
		if wehr:
			klein_wehre[oid] = kachel
		else:
			klein_wehre.erase(oid)
		queue_redraw()
	if Gartenwege.WEGE.has(bild_id) and not art in ["leer", "baustelle"] and transparenz >= 1.0:   # auf der Baustelle ist niemand (Wunsch des Nutzers 30.12.2026)
		gaerten[oid] = bild_id
	else:
		gaerten.erase(oid)
	if leere_plaetze.has(oid) != (art == "leer"):
		if art == "leer":
			leere_plaetze[oid] = true
		else:
			leere_plaetze.erase(oid)
		queue_redraw()
	var sig := "%s|%d|%s|%s|%.2f|%s|%s|%d|%d|%s" % [bild_id, stufe, art, name_text, transparenz, signf(rauch), kachel, groesse, tiefe, str(spiegeln.has(oid)) + str(gleis_halte.get(oid, []).slice(3))]
	var alt = _knoten.get(oid)
	if alt != null and alt.get_meta("sig", "") == sig:
		# nur die Rauchstaerke hat sich geaendert (Luft, Filter): Fahnen anpassen statt neu bauen
		for s in alt.get_meta("rauch", []):
			if is_instance_valid(s):
				s.intensity = absf(rauch) * float(s.get_meta("faktor", 1.0))
		return # sonst nichts geaendert
	if alt != null:
		for s in alt.get_meta("rauch", []):
			rauch_nodes.erase(s)
			if is_instance_valid(s):   # sonst raucht es nach dem Umbau in der Luft weiter
				s.queue_free()
		alt.get_parent().queue_free()
	var knoten := Node2D.new()   # Behaelter: Gebaeude + Zusaetze der Stufe
	var am_berg: bool = Berg.platz(oid) and land.any(func(l): return str(l[0]) == "gebirge") or Hochalm.platz(oid)
	if kachel in BERG_PLAETZE and not am_berg and Berg.platz(oid):
		knoten.z_index = 1   # sonst verschwindet es hinter dem Berg
	var tex: Texture2D = null
	if art != "leer" and bild_id != "":
		tex = gebaeude_bild(bild_id, stufe)
	# Gibt es fuer diese Stufe ein eigenes Bild? Sonst erzeugt der Code die Stufe.
	var eigenes_bild: bool = tex != null and ResourceLoader.exists(GEBAEUDE_PFAD % [bild_id, stufe])
	var schornsteine: Array = []
	# Langes Grundstueck: dieselbe Halle steht mehrmals nebeneinander (Alte Fabrik: 6x3 = zwei Hallen, vier Schornsteine)
	var hallen: int = maxi(1, groesse / tiefe) if tex != null else 1
	if tex != null and bild_id == "alte_fabrik" and groesse > tiefe:
		hallen = 2
	var kante: int = groesse / hallen
	var m: float = massstab(bild_id, kante) if tex != null else float(groesse)
	var orte: Array = []
	for i in hallen:
		orte.append(iso(Vector2((i + 1) * kante - groesse, 0)) - iso(Vector2.ZERO) if hallen > 1 else Vector2.ZERO)
	if tex != null:
		var farbstufe: int = 0 if eigenes_bild else stufe
		var bilder: Array = []
		for ort in orte:
			var spr := _sprite(tex, m)
			spr.position = ort
			spr.flip_h = spiegeln.has(oid)   # Gleise im Bild laufen dann in x-Richtung
			knoten.add_child(spr)
			bilder.append(spr)
			if farbstufe > 0 or mit_rand.has(oid) or geputzt.has(oid):
				spr.material = _stufen_material(farbstufe, mit_rand.has(oid), geputzt.has(oid))
			if WindradDaten.NABEN.has(bild_id):   # nach _sprite(), damit Groesse und Lage vom ganzen Bild stammen
				_raeder_dran(spr, bild_id, farbstufe > 0 and not mit_rand.has(oid))
			if KirmesDaten.RAD.has(bild_id) and art != "baustelle":   # Riesenrad und Achterbahn bewegen sich
				_kirmes_dran(spr, bild_id, farbstufe > 0 and not mit_rand.has(oid))
			if Tanzen.DATEN.has(bild_id) and art != "baustelle" and not SIM and tex.get_width() == 768:   # nur beim eigenen Bild stimmen die Punkte
				var tanz := Tanzen.new()
				tanz.id = bild_id
				tanz.position = spr.offset
				spr.add_child(tanz)
			if EntenWege.WEGE.has(bild_id) and art != "baustelle":
				_enten_dran(spr, bild_id)
			for p in SCHORNSTEINE.get(bild_id, []):
				schornsteine.append(ort + Vector2((p.x - 0.5) * m * KACHEL_B, -(1.0 - p.y) * _hoehen_faktor(tex) * tex.get_height() * m * KACHEL_B / float(tex.get_width())))
		knoten.set_meta("bilder", bilder)
		knoten.set_meta("bild_id", bild_id if art != "baustelle" else "")
		knoten.set_meta("farbstufe", farbstufe)
		if WERBUNG.has(bild_id) and art != "baustelle":
			_werbetafel(knoten, bild_id, groesse, tiefe)
	elif bild_id in ["unipark", "seilbahn"]:
		pass   # alles einzeln: Vorgarten.gd
	elif art == "leer":
		knoten.add_child(_bauplatz(groesse, tiefe, name_text))
	elif bild_id == "anlegestelle":   # gezeichneter Steg, bis es das Bild gibt
		knoten.add_child(_steg(groesse))
	else:
		knoten.add_child(_klotz(groesse, art, name_text))
		schornsteine.append(Vector2(groesse * KACHEL_B * 0.12, -groesse * KACHEL_H * 0.5 - groesse * KACHEL_B * 0.62))
	if art != "leer" and art != "baustelle" and not eigenes_bild:
		for ort in orte:
			var zusatz := Node2D.new()
			zusatz.position = ort
			knoten.add_child(zusatz)
			_stufen_zusaetze(zusatz, m, stufe)
	var ort_unten: Vector2 = unten(kachel, groesse, tiefe) - Vector2(0, (kante - m) * KACHEL_H / 2.0)
	var zwei: float = bahn.NEBEN if gleis_halte.has(oid) and gleis_halte[oid][3] else 0.0   # so viel breiter ist der Platz fuer zwei Gleise
	var am_rand: float = zwei - ceilf(zwei - 0.5)   # ein Feld davon steckt schon in der Kachel
	if gleis_halte.has(oid) and gleis_halte[oid][4]:   # drueben liegt das Gleis eine Spur anders in seinem Feld
		am_rand += aussenring._fern_x - (zwei if gleis_halte[oid][5] < fs else 0.0) - float(gleis_halte[oid][5]) - (bahn.GLEIS - floorf(bahn.GLEIS))
	if bild_id == "parkride_gleis":   # Bahnsteigkante genau ans Gleis
		ort_unten += iso(Vector2(GLEIS_SCHUB + am_rand, 0)) - iso(Vector2.ZERO)
	elif bild_id == "sbahn_gleis":
		ort_unten += iso(Vector2(BAHNHOF_SCHUB + am_rand, 0)) - iso(Vector2.ZERO)
	var huelle := Node2D.new()   # steht in der Mitte des Grundstuecks, danach wird sortiert (mitte_y)
	huelle.position = Vector2(ort_unten.x, mitte_y(Vector2(kachel), groesse, tiefe))
	knoten.position = Vector2(0, ort_unten.y - huelle.position.y)
	if am_berg:   # genau auf die Terrasse im Bild
		var schub: Vector2 = iso(Vector2(Hochalm.ORT) + Hochalm.PLAETZE[oid] if Hochalm.platz(oid) else Vector2(Berg.ort) + Berg.PLAETZE[oid]) - iso(Vector2(kachel) + Vector2(groesse, tiefe) / 2.0)
		ort_unten += schub
		huelle.position += schub
	elif art != "leer" and BERG_SCHUB.has(kachel) and Berg.platz(oid):
		ort_unten += BERG_SCHUB[kachel]
		huelle.position += BERG_SCHUB[kachel]
	huelle.z_index = knoten.z_index
	knoten.z_index = 0
	if art != "leer" and art != "baustelle" and FeldFahrzeug.FELDER.has(bild_id):   # Traktor und Maehdrescher
		var wagen = FeldFahrzeug.new()
		wagen.feld = bild_id
		wagen.groesse = groesse
		knoten.add_child(wagen)
	if art != "leer" and art != "baustelle" and Reben.ARTEN.has(bild_id):   # Weingarten und Hopfenfeld
		var reben := Reben.new()
		reben.feld = bild_id
		reben.groesse = groesse
		knoten.add_child(reben)
	knoten.modulate = Color(1, 1, 1, transparenz)
	knoten.set_meta("alpha0", transparenz)
	huelle.add_child(knoten)
	(hochalm_oben() if Hochalm.platz(oid) else berg_oben() if am_berg else _ebene).add_child(huelle)
	_knoten[oid] = knoten
	if bild_id == "sbahn_gleis":
		var hinten := _sprite(gebaeude_bild("sbahn_hinten", 1), m)
		var ort_hinten: Vector2 = ort_unten - iso(Vector2(zwei, 0)) + iso(Vector2.ZERO)
		hinten.position = Vector2(ort_hinten.x, huelle.position.y - 1.0)
		hinten.offset.y += (ort_hinten.y - hinten.position.y) / hinten.scale.y
		hinten.modulate = knoten.modulate
		var teile: Array = knoten.get_meta("bilder", [])
		if not teile.is_empty():   # gleiche Farbstufe, und auf der Baustelle genauso durchsichtig
			hinten.material = teile[0].material
			teile.append(hinten)
		_ebene.add_child(hinten)
		knoten.tree_exiting.connect(hinten.queue_free)
		if art != "baustelle":   # lange Bahnsteige, Schotter dazwischen und die Fussgaengerbruecke
			var steig = load("res://scripts/Bahnsteig.gd").new()
			_ebene.add_child(steig)
			steig.richte_ein(self, oid, kachel, groesse, BAHNHOF_SCHUB + am_rand, zwei)
			knoten.tree_exiting.connect(steig.queue_free)
	if solardach.has(oid) and knoten.has_meta("bilder"):
		_solardach_dran(oid)
	if bild_id in ["busbahnhof", "ladepark"] and art != "baustelle" and not orte.is_empty():
		_spur_frei(knoten, bild_id)
	# Rauch: als eigene Knoten in der Ebene, damit er nicht mit dem Bild skaliert wird.
	# Je hoeher die Stufe, desto weniger Rauch (Faktor wird mit dem CO2-Wert verrechnet).
	# Stufe 1: viel schwarzer Russ. Stufe 2 und 3: weniger und heller. Stufe 4: gar kein Rauch.
	var faktor: float = [1.0, 1.0, 0.6, 0.25, 0.0][clampi(stufe, 0, 4)]
	var rauch_hell: float = [0.0, 0.0, 0.4, 0.75, 1.0][clampi(stufe, 0, 4)]
	var liste: Array = []
	if rauch < 0.0:   # gereinigte Abgase: nur eine kleine helle Fahne
		rauch = -rauch
		faktor = 0.35
		rauch_hell = 0.9
	if rauch > 0.0 and faktor > 0.0 and _smoke_scene != null:
		for p in schornsteine:
			var s = _smoke_scene.instantiate()
			s.position = ort_unten + p
			s.scale = Vector2(2.0, 2.0)
			s.max_particles = 24
			s.helligkeit = rauch_hell
			s.set_meta("faktor", faktor)
			_ebene.add_child(s)
			s.intensity = rauch * faktor
			liste.append(s)
			rauch_nodes.append(s)
	knoten.set_meta("rauch", liste)
	knoten.set_meta("sig", sig)

# Farben je Stufe: 1 = etwas grau und trueb, 4 = satt und hell
const STUFEN_SHADER := """
shader_type canvas_item;
uniform float saettigung = 1.0;
uniform float helligkeit = 1.0;
uniform vec3 toenung = vec3(1.0);
uniform float putz = 0.0; // gereinigte Mauern: dunkler Russ wird heller
uniform vec4 rand = vec4(0.0); // zarter farbiger Umriss: hier kann Max hinein
void fragment() {
	vec4 c = COLOR; // enthaelt in Godot 4 schon die Bildfarbe
	float grau = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	c.rgb = mix(vec3(grau), c.rgb, saettigung) * helligkeit * toenung;
	c.rgb = mix(vec3(dot(c.rgb, vec3(0.299, 0.587, 0.114))), c.rgb, 1.0 + 0.35 * putz);
	c.rgb = pow(max(c.rgb, vec3(0.0)), vec3(1.0 - 0.27 * putz)) * mix(vec3(1.0), vec3(1.04, 1.01, 0.95), putz);
	if (rand.a > 0.0) {
		vec2 d = fwidth(UV) * 2.2; // immer gleich duenn, egal wie weit gezoomt
		float m = 1.0;
		for (int i = 0; i < 8; i++) {
			float w = float(i) * 0.7853982;
			vec2 n = UV + vec2(cos(w), sin(w)) * d;
			float drin = step(0.0, n.x) * step(0.0, n.y) * step(n.x, 1.0) * step(n.y, 1.0); // ausserhalb des Bildes = leer
			m = min(m, texture(TEXTURE, n).a * drin);
		}
		c.rgb = mix(c.rgb, rand.rgb, rand.a * (1.0 - smoothstep(0.1, 0.5, m)));
	}
	COLOR = c;
}
"""
const STUFEN_WERTE := [
	[1.0, 1.0, Vector3(1.0, 1.0, 1.0)],
	[0.8, 0.92, Vector3(1.0, 1.0, 1.0)],     # Stufe 1: alt, grau und dunkel
	[0.95, 1.0, Vector3(1.0, 1.01, 1.0)],    # Stufe 2: verbessert
	[1.1, 1.1, Vector3(0.99, 1.03, 0.99)],   # Stufe 3: modern, heller
	[1.2, 1.2, Vector3(0.98, 1.05, 0.98)],   # Stufe 4: Zukunft, hell und frisch
]
# Fliessendes Wasser: Wasserflaechen werden mit WASSER_MARKE gezeichnet (Blau = 0).
# Der Shader erkennt sie daran und laesst nur dort die Textur fliessen und leicht wabern.
const WASSER_MARKE := Color(1.0, 1.0, 0.0, 1.0)
const WASSER_SHADER := """
shader_type canvas_item;
uniform float tempo = 0.035;   // Fliessgeschwindigkeit (Texturen pro Sekunde)
uniform float wabern = 0.012;  // Staerke der Wellenbewegung
uniform float klar = 0.0;      // 0 bis 1: das Wasser wird klarer und blauer (ab 2000)
uniform float staub = 0.0;     // 0 bis 1: Russ und Staub machen das Gras graugruen
varying float ist_wasser;
varying vec4 toenung;
void vertex() {
	ist_wasser = (COLOR.b < 0.01 && COLOR.r > 0.2) ? 1.0 : 0.0;
	if (ist_wasser > 0.5) {
		toenung = vec4(vec3(COLOR.r), COLOR.a); // Smog-Toenung (Helligkeit) behalten
		COLOR = vec4(1.0);
	}
}
void fragment() {
	if (ist_wasser > 0.5) {
		vec2 uv = UV;
		uv += vec2(sin(uv.y * 9.0 + TIME * 1.3), cos(uv.x * 7.0 + TIME * 1.1)) * wabern;
		vec4 a = texture(TEXTURE, uv - vec2(0.0, TIME * tempo));
		vec4 b = texture(TEXTURE, uv * 1.37 + vec2(0.31, -TIME * tempo * 0.6));
		vec3 w = mix(a.rgb, b.rgb, 0.3);
		w = mix(w, w * vec3(0.82, 1.05, 1.3), klar);
		float hell = dot(w, vec3(0.299, 0.587, 0.114));
		w = mix(w, vec3(0.18, 0.52, 0.88) * (0.55 + 0.9 * hell), 0.8 * step(0.99, klar)); // ab 2020 richtig blau
		COLOR = vec4(w * toenung.rgb, toenung.a);
	} else if (staub > 0.0) { // nur was gruen ist, Strassen und Sand bleiben
		vec3 c = COLOR.rgb;
		float g = smoothstep(0.02, 0.14, c.g - max(c.r, c.b));
		float grau = dot(c, vec3(0.299, 0.587, 0.114));
		COLOR.rgb = mix(c, mix(vec3(grau), c, 0.3) * vec3(0.93, 0.95, 0.90), g * staub);
	}
}
"""

var _materialien: Dictionary = {}

const RAND_FARBE := Color(1.0, 0.82, 0.35, 0.8)
var mit_rand: Dictionary = {}   # Objekt-Ids mit Umriss

# Umriss an oder aus. Gibt false zurueck, wenn es kein Bild gibt (Platzhalter-Klotz).
func setze_rand(oid: String, an: bool) -> bool:
	if an:
		mit_rand[oid] = true
	else:
		mit_rand.erase(oid)
	var kn = _knoten.get(oid)
	if kn == null or not kn.has_meta("bilder"):
		return false
	var stufe: int = kn.get_meta("farbstufe")
	for spr in kn.get_meta("bilder"):
		spr.material = _stufen_material(stufe, an, geputzt.has(oid)) if an or stufe > 0 or geputzt.has(oid) else null
	return true

# Stadt-Projekt "Saubere Mauern": diese Gebaeude sind schon vom Russ befreit und heller
var geputzt: Dictionary = {}

func setze_geputzt(ids: Array) -> void:
	for oid in ids + geputzt.keys():
		if ids.has(oid) == geputzt.has(oid):
			continue
		if ids.has(oid):
			geputzt[oid] = true
		else:
			geputzt.erase(oid)
		setze_rand(oid, mit_rand.has(oid))

# Stadt-Projekt "Solardaecher auf Schulen": Module auf dem alten Dach (tools/solardach.py), die modernen Bilder haben schon welche
var solardach: Dictionary = {}

func setze_solardach(ids: Array) -> void:
	solardach.clear()
	for oid in ids:
		solardach[oid] = true
	for oid in _knoten:
		if is_instance_valid(_knoten[oid]) and _knoten[oid].has_meta("bilder"):
			_solardach_dran(oid)

func _solardach_dran(oid: String) -> void:
	for spr in _knoten[oid].get_meta("bilder"):
		var da: Node = spr.get_node_or_null("Solardach")
		var pfad: String = "res://assets/solardach/%s.png" % _knoten[oid].get_meta("bild_id", "")
		if not solardach.has(oid) or not ResourceLoader.exists(pfad):
			if da != null:
				da.free()
		elif da == null:
			da = Sprite2D.new()
			da.name = "Solardach"
			da.texture = load(pfad)
			da.centered = false
			da.offset = spr.offset
			da.flip_h = spr.flip_h
			spr.add_child(da)

# Stufe 0 = Bildfarben unveraendert
func _stufen_material(stufe: int, umriss: bool = false, putz: bool = false) -> ShaderMaterial:
	stufe = clampi(stufe, 0, 4)
	var key: int = stufe + (10 if umriss else 0) + (100 if putz else 0)
	if not _materialien.has(key):
		var sh := Shader.new()
		sh.code = STUFEN_SHADER
		var m := ShaderMaterial.new()
		m.shader = sh
		m.set_shader_parameter("saettigung", STUFEN_WERTE[stufe][0])
		m.set_shader_parameter("helligkeit", STUFEN_WERTE[stufe][1])
		m.set_shader_parameter("toenung", STUFEN_WERTE[stufe][2])
		m.set_shader_parameter("putz", 1.0 if putz else 0.0)
		if umriss:
			m.set_shader_parameter("rand", RAND_FARBE)
		_materialien[key] = m
	return _materialien[key]

# Zusaetze je Stufe am Rand des Grundstuecks: Baeume (ab 2), Solarmodule (ab 3), mehr Baeume (4).
# Positionen als Anteil des Grundstuecks: x = -1 linke Spitze, +1 rechte Spitze; y = 0 untere Spitze, 1 obere
func _stufen_zusaetze(knoten: Node2D, groesse: float, stufe: int) -> void:
	var g := float(groesse)
	var plaetze: Array = []
	if stufe >= 2:
		plaetze += [["baum_laub", Vector2(-0.82, 0.5)], ["baum_laub", Vector2(0.82, 0.5)]]
	if stufe >= 3:
		plaetze += [["anbau_solar", Vector2(-0.45, 0.24)], ["baum_nadel", Vector2(0.55, 0.3)]]
	if stufe >= 4:
		plaetze += [["anbau_solar", Vector2(0.4, 0.2)], ["baum_laub", Vector2(-0.6, 0.62)], ["baum_laub", Vector2(0.62, 0.66)]]   # Hecke weggelassen (Wunsch des Nutzers)
	for pl in plaetze:
		var pos := Vector2(pl[1].x * g * KACHEL_B / 2.0, -pl[1].y * g * KACHEL_H)
		var d := _deko(pl[0], minf(g, 2.0))
		if String(pl[0]).begins_with("baum"):
			_als_baum(d)
		d.position = pos
		knoten.add_child(d)

# Kleines Deko-Objekt fuer die Stufen (Bild aus assets/landschaft/<id>.png oder einfache Form)
const StrichScript = preload("res://scripts/Strich.gd")

func _deko(id: String, g: float) -> Node2D:
	var breite: float = KACHEL_B * 0.42 * g / 2.0 * (1.6 if id == "anbau_solar" or id == "hecke" else 1.0)
	var pfad: String = LANDSCHAFT_PFAD % id
	if ResourceLoader.exists(pfad):
		var tex: Texture2D = load(pfad)
		var s := Sprite2D.new()
		s.texture = tex
		s.centered = false
		s.offset = Vector2(-tex.get_width() / 2.0, -tex.get_height())
		var f: float = breite / float(tex.get_width())
		s.scale = Vector2(f, f)
		return s
	var n := Node2D.new()
	var st = StrichScript.new()   # alles auf einmal zeichnen
	var b := breite / 2.0
	match id:
		"anbau_solar":   # drei kleine Solarmodule auf Fuessen, schraeg zur Sonne (vom Nutzer als "Rechtecke" bemerkt)
			n.draw.connect(func():
				for i in 3:
					var o := Vector2((i - 1) * b * 0.62, -float(i) * 2.0)
					var u0: Vector2 = o + Vector2(-b * 0.3, -b * 0.08)   # untere Kante vorne
					var u1: Vector2 = o + Vector2(b * 0.3, -b * 0.23)
					var h := Vector2(0, -b * 0.3)                          # Neigung nach hinten oben
					var hinten := Vector2(b * 0.05, -b * 0.02)
					st.flaeche(PackedVector2Array([u0 + Vector2(2, 3), u1 + Vector2(2, 3), u1 + hinten + Vector2(6, 2), u0 + hinten + Vector2(6, 2)]), Color(0, 0, 0, 0.22))
					for fuss in [u0 + Vector2(b * 0.04, 0), u1 - Vector2(b * 0.04, 0)]:
						st.linie(fuss, fuss + Vector2(0, b * 0.08), Color(0.55, 0.57, 0.6), 1.4, false)
						st.linie(fuss + h * 0.9, fuss + h * 0.9 + Vector2(0, b * 0.34), Color(0.45, 0.47, 0.5), 1.4, false)
					var ecken := PackedVector2Array([u0, u1, u1 + h, u0 + h])
					st.flaeche(ecken, Color(0.8, 0.83, 0.86))   # Alurahmen
					var innen := PackedVector2Array()
					var mitte: Vector2 = (u0 + u1 + u1 + h + u0 + h) / 4.0
					for e in ecken:
						innen.append(e.lerp(mitte, 0.14))
					st.flaeche(innen, Color(0.13, 0.25, 0.5))
					for j in range(1, 4):   # Zellen
						var t: float = j / 4.0
						st.linie(innen[0].lerp(innen[1], t), innen[3].lerp(innen[2], t), Color(0.5, 0.62, 0.85, 0.8), 0.8, false)
					st.linie(innen[0].lerp(innen[3], 0.5), innen[1].lerp(innen[2], 0.5), Color(0.5, 0.62, 0.85, 0.8), 0.8, false)
					st.flaeche(PackedVector2Array([innen[3], innen[3].lerp(innen[2], 0.45), innen[0].lerp(innen[1], 0.15).lerp(innen[3], 0.4)]), Color(1, 1, 1, 0.22))   # Glanz
				st.zeichne(n)
			)
		"hecke":   # buschige Hecke aus runden Blaettern statt eines gruenen Balkens
			n.draw.connect(func():
				var r := b * 0.11
				st.flaeche(PackedVector2Array([Vector2(-b, 2.0 - r * 0.7), Vector2(b, 2.0 - r * 0.7), Vector2(b, 2.0 + r * 0.7), Vector2(-b, 2.0 + r * 0.7)]), Color(0, 0, 0, 0.18))
				var x := -b + r
				var i := 0
				while x <= b - r * 0.5:
					var hoch: float = r * (1.0 + 0.25 * sin(float(i) * 2.3))
					st.kreis(Vector2(x, -hoch), hoch * 1.15, Color(0.16, 0.34, 0.16))
					st.kreis(Vector2(x - r * 0.25, -hoch * 1.25), hoch * 0.8, Color(0.26, 0.5, 0.24))
					st.kreis(Vector2(x - r * 0.4, -hoch * 1.5), hoch * 0.35, Color(0.42, 0.66, 0.34))
					x += r * 1.3
					i += 1
				st.zeichne(n)
			)
		"baum_nadel":
			_poly(n, [Vector2(-2, 0), Vector2(2, 0), Vector2(2, -b * 0.4), Vector2(-2, -b * 0.4)], Color(0.4, 0.28, 0.18))
			_poly(n, [Vector2(-b * 0.5, -b * 0.3), Vector2(0, -b * 2.2), Vector2(b * 0.5, -b * 0.3)], Color(0.18, 0.40, 0.25))
		_:
			_poly(n, [Vector2(-2, 0), Vector2(2, 0), Vector2(2, -b * 0.6), Vector2(-2, -b * 0.6)], Color(0.4, 0.28, 0.18))
			var pkt := PackedVector2Array()
			for j in 14:
				pkt.append(Vector2(0, -b * 1.2) + Vector2.from_angle(TAU * j / 14.0) * b * 0.7)
			var p := Polygon2D.new()
			p.polygon = pkt
			p.color = Color(0.25, 0.5, 0.25)
			n.add_child(p)
	return n

# Smog: einzelne dichte Wolken (kein Schleier), die langsam ueber die Stadt ziehen
# Rauch fuer Diesellok und Kohlekahn, g = Groesse (1 = grosse Lok)
func rauchfahne(g: float = 1.0) -> Node2D:
	var r: Node2D = preload("res://scripts/Rauchfahne.gd").new()
	r.name = "Rauch"
	r.welt = self
	r.gross = g
	return r

func _wolken_textur() -> ImageTexture:
	var b := 128
	var h := 80
	var img := Image.create(b, h, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	# mehrere runde Beulen uebereinander = Blumenkohl-Form einer Wolke
	var beulen: Array = []
	for n in 9:
		var t := float(n) / 8.0
		beulen.append([lerpf(0.2, 0.8, t) * b, h * (0.62 - sin(t * PI) * 0.22 + rng.randf_range(-0.04, 0.04)), rng.randf_range(0.14, 0.2) * b + sin(t * PI) * 0.08 * b])
	for y in h:
		for x in b:
			var d := 0.0
			for bl in beulen:
				var dist: float = Vector2(x - float(bl[0]), (y - float(bl[1])) * 1.15).length() / float(bl[2])
				d = maxf(d, 1.0 - dist)
			var a := clampf(d * 3.2, 0.0, 1.0)
			a *= clampf((h - y) / 10.0, 0.0, 1.0) # unten flach auslaufen
			# oben heller, unten dunkler/grauer
			var hell := lerpf(0.78, 0.45, float(y) / h)
			img.set_pixel(x, y, Color(hell, hell * 0.97, hell * 0.88, a))
	return ImageTexture.create_from_image(img)

func _baue_dunst() -> void:
	_dunst = CPUParticles2D.new()
	_dunst.texture = _wolken_textur()
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.15, 0.85, 1.0])
	ramp.colors = PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.45), Color(1, 1, 1, 0.45), Color(1, 1, 1, 0.0)])   # gut durchsichtig
	_dunst.color_ramp = ramp
	var w := welt_groesse()
	_dunst.position = w / 2.0
	_dunst.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_dunst.emission_rect_extents = w / 2.0
	_dunst.local_coords = false
	_dunst.lifetime = 40.0
	_dunst.preprocess = 40.0
	_dunst.direction = Vector2(1, 0.1)
	_dunst.spread = 8.0
	_dunst.initial_velocity_min = 6.0
	_dunst.initial_velocity_max = 14.0
	_dunst.gravity = Vector2.ZERO
	_dunst.scale_amount_min = 2.6
	_dunst.scale_amount_max = 4.4
	_dunst.z_index = 20
	_dunst.emitting = false
	add_child(_dunst)

# Wolken und Dunst ein- oder ausschalten
func setze_dunst(an: bool) -> void:
	dunst_an = an
	_dunst.visible = an
	_dunst_stufe = -1
	setze_luft(_belastung)

# Luftverschmutzung setzen: 0 = sauber, 1 = voller Smog (Klima.smog)
# Anteil der freien Wiese, die schoen gruen ist (0 bis 1), und Baeume dazu etwas gruener
var gruen: float = 0.0

func setze_gruen(a: float) -> void:
	a = clampf(a, 0.0, 1.0)
	if is_equal_approx(a, gruen):
		return
	gruen = a
	if material is ShaderMaterial:
		(material as ShaderMaterial).set_shader_parameter("klar", a)   # Wasser wird mit der Wiese klarer
	setze_luft(_belastung)   # die Farbe macht der Shader, der Boden muss dafuer nicht neu gezeichnet werden (dauert lange)

# In den 1980ern werden Wiese, Baeume und Blumen hoechstens ein Drittel des Wegs gruen, auch bei sauberer Luft (Wunsch des Nutzers 25.12.2026)
var _matt_min: float = 0.0

func setze_grenze(jahr: int) -> void:
	var g: float = 2.0 / 3.0 if jahr < 1990 else 0.0
	if g != _matt_min:
		_matt_min = g
		setze_luft(_belastung)

func setze_luft(k: float) -> void:
	_belastung = clampf(k, 0.0, 1.4)   # ueber 1 = mehr als zu Spielbeginn: noch mehr Wolken
	luft = clampf(k, 0.0, 1.0)
	# Baeume: bei Smog grau und matt statt gruen, mit der Zeit satter gruen
	var matt: float = maxf(luft, _matt_min)
	_baum_mat.set_shader_parameter("saettigung", lerpf(1.0 + 0.35 * gruen, 0.1, matt))
	_baum_mat.set_shader_parameter("helligkeit", lerpf(1.0, 0.78, matt))
	_baum_mat.set_shader_parameter("toenung", Vector3(1.0 - 0.1 * gruen, 1.0 + 0.06 * gruen, 1.0 - 0.12 * gruen).lerp(Vector3(1.0, 0.97, 0.88), matt))
	_blumen_mat.set_shader_parameter("saettigung", lerpf(1.0 + 0.35 * gruen, 0.45, matt))
	_blumen_mat.set_shader_parameter("helligkeit", lerpf(1.0, 0.9, matt))
	_blumen_mat.set_shader_parameter("toenung", _baum_mat.get_shader_parameter("toenung"))
	_berg_mat.set_shader_parameter("saettigung", lerpf(1.0, 0.5, matt))
	_berg_mat.set_shader_parameter("helligkeit", lerpf(1.0, 0.86, matt))
	_berg_mat.set_shader_parameter("toenung", Vector3(1.0 - 0.06 * gruen, 1.0, 1.0 - 0.06 * gruen).lerp(Vector3(0.97, 1.0, 0.95), matt))
	if berg != null:
		berg.wasser.set_shader_parameter("trueb", matt)
	# Wiese: bei schmutziger Luft graugruen, ab 2020 immer satt gruen (Wunsch des Nutzers 25.12.2026)
	if material is ShaderMaterial:
		(material as ShaderMaterial).set_shader_parameter("staub", 0.0 if gruen >= 1.0 else matt)
	# Boden: gelblich-grauer Schleier
	self_modulate = Color(1, 1, 1).lerp(Color(0.9, 0.9, 0.85), luft) if dunst_an else Color(1, 1, 1)
	for i in mini(land.size(), _land_knoten.size()):   # Huegel sind ein Stueck Wiese
		if str(land[i][0]) == "huegel" and is_instance_valid(_land_knoten[i]) and _land_knoten[i].get_child_count() > 0:
			_land_knoten[i].get_child(0).self_modulate = self_modulate
	# Dunstwolken: nur neu starten, wenn sich die Stufe aendert
	var stufe := int(round(_belastung * 10.0))
	if stufe != _dunst_stufe:
		_dunst_stufe = stufe
		_dunst.amount = maxi(1, stufe * 2)
		_dunst.emitting = stufe > 0 and dunst_an   # je mehr Smog, desto mehr Wolken

# Baum-Material auf einen Knoten und alle Kinder anwenden
func _als_baum(n: Node, mat: ShaderMaterial = _baum_mat) -> void:
	if n is CanvasItem and not (n is Label):
		(n as CanvasItem).material = mat
	for c in n.get_children():
		_als_baum(c, mat)

# Tunnel im Berg: schmal fuer eine Strasse oder ein Gleis, breit fuer Autobahn oder Doppelgleis (Wunsch des Nutzers 1.1.2027)
var _bergbilder: Dictionary = {}

func tunnel_breite(id: String, breit: bool, bogen: Sprite2D, unten_ort: Vector2, ecke: Vector2) -> void:
	var ende: String = "_breit" if breit else ""
	var knoten = _bergbilder.get(id)
	if is_instance_valid(knoten):
		var bild: Texture2D = load(LANDSCHAFT_PFAD % (id + ende))
		for s in [knoten] + knoten.find_children("*", "Sprite2D", true, false):
			if s is Sprite2D and s.texture != null and s.texture != bild and s.texture.resource_path.get_file().begins_with(id):
				s.texture = bild
	var vorn: Texture2D = load(LANDSCHAFT_PFAD % ((id if id == "hochalm" else "gebirge") + "_tunnel" + ende))
	if bogen.texture != vorn:
		bogen.texture = vorn
		bogen.offset = unten_ort + ecke - bogen.position

# Durchsicht: Was vor dem Gebaeude `oid` steht und es verdeckt, wird halb durchsichtig.
# oid = "" stellt alles wieder her.
var _durchsichtig: Array = []

func _bild_rect(n: Node2D) -> Rect2:
	var ganz := Rect2()
	for c in n.get_meta("bilder", n.get_children().slice(0, 1)):
		if c is Sprite2D:
			var sp := c as Sprite2D
			var t := sp.get_global_transform()
			var r := sp.get_rect()
			var a := t * r.position
			var b := t * (r.position + r.size)
			var eins := Rect2(Vector2(minf(a.x, b.x), minf(a.y, b.y)), Vector2(absf(b.x - a.x), absf(b.y - a.y)))
			ganz = eins if ganz.size == Vector2.ZERO else ganz.merge(eins)
	return ganz

# Liegt der Punkt (global) auf dem sichtbaren Gebaeudebild? 1 = ja, 0 = durchsichtig, -1 = kein Bild
func bild_trifft(oid: String, gpunkt: Vector2) -> int:
	var n: Node2D = _knoten.get(oid)
	if n == null:
		return -1
	var bilder: Array = n.get_meta("bilder", [])
	for sp in bilder:
		var lokal: Vector2 = sp.get_global_transform().affine_inverse() * gpunkt
		if sp.get_rect().has_point(lokal) and sp.is_pixel_opaque(lokal):
			return 1
	return -1 if bilder.is_empty() else 0

# Oberste Mitte des Gebaeudebilds in Bildschirm-Pixeln; Vector2.INF ohne Bild
func dach_punkt(oid: String) -> Vector2:
	var n: Node2D = _knoten.get(oid)
	if n == null:
		return Vector2.INF
	var summe := 0.0
	var oben := INF
	var bilder: Array = n.get_meta("bilder", [])
	for sp in bilder:
		var r: Rect2 = sp.get_rect()
		var p: Vector2 = sp.get_global_transform() * Vector2(r.get_center().x, r.position.y + r.size.y * 0.3)   # schon am Dach, nicht ueber den Schornsteinen
		summe += p.x
		oben = minf(oben, p.y)
	return Vector2.INF if bilder.is_empty() else Vector2(summe / bilder.size(), oben)

# Fuer den Verkehr: Flaeche, Breite auf dem Bild und Sortierhoehe jedes Gebaeudes
# Alle Kacheln, auf denen ein Gebaeude steht (leere Grundstuecke nicht)
func haus_felder() -> Dictionary:
	var l := {}
	for oid in haus_flaechen:
		if leere_plaetze.has(oid) or oid == vorgarten.PARK:   # durch den Park darf man gehen
			continue
		var h: Array = haus_flaechen[oid]
		for x in int(h[1]):
			for y in int(h[2]):
				l[h[0] + Vector2i(x, y)] = true
	return l

var berg: Node2D = null       # Berg.gd: was auf dem grossen Berg steht, fliesst und geht

func berg_oben() -> Node2D:
	if berg == null:
		berg = Berg.new()
		berg.richte_ein(self)
		_ebene.add_child(berg)
	return berg.oben

const Seilbahn := preload("res://scripts/Seilbahn.gd")
var seilbahn: Node2D = null

func _setze_seilbahn(kachel: Vector2i, groesse: int) -> void:
	berg_oben()
	if berg == null or seilbahn != null and is_instance_valid(seilbahn) and seilbahn.ort == kachel:
		return
	if seilbahn != null and is_instance_valid(seilbahn):
		seilbahn.weg()
	seilbahn = Seilbahn.new()
	seilbahn.richte_ein(self, kachel, groesse)
	_ebene.add_child(seilbahn)

var badesee: Node2D = null    # Badesee.gd: Badegaeste
var strom: Node = null        # Stromleitung.gd: alle Kraftwerke am Netz
const Hinterland = preload("res://scripts/Hinterland.gd")
var hochalm: Node2D = null    # Hochalm.gd: Windraeder, Kletterer und der Eisenbahntunnel

func hochalm_oben() -> Node2D:
	if hochalm == null:
		hochalm = Hochalm.new()
		hochalm.richte_ein(self)
		_ebene.add_child(hochalm)
	return hochalm.oben

func haus_grenzen() -> Array:
	var l: Array = vorgarten.grenzen().duplicate()
	for oid in haus_flaechen:
		var n: Node2D = _knoten.get(oid)
		if n == null or leere_plaetze.has(oid) or oid == vorgarten.PARK or Berg.platz(oid) or Hochalm.platz(oid):
			continue
		var a := Vector2(haus_flaechen[oid][0])
		var e: Vector2 = a + Vector2(haus_flaechen[oid][1], haus_flaechen[oid][2])
		l.append([a, e, iso(Vector2(a.x, e.y)).x, iso(Vector2(e.x, a.y)).x, tiefe_von(n)])
	return l

# Baeume, Baenke und Container, die vor einer Seite eines Gebaeudes (oder des Bergs) stehen, werden davor gezeichnet
# (Wunsch des Nutzers 25.12.2026). Sonst zaehlt nur die vorderste Ecke und das Gebaeude schneidet sie ab.
var _sortier_stand := 0

func land_sortieren(haeuser: Array) -> void:
	var stand: int = hash([haus_flaechen, leere_plaetze.keys(), land, _land_knoten.size(), _rand_stand,
		_land_knoten[0].get_instance_id() if not _land_knoten.is_empty() and is_instance_valid(_land_knoten[0]) else 0])
	if stand == _sortier_stand:
		return
	_sortier_stand = stand
	var gross: Array = haeuser.duplicate()
	for i in mini(land.size(), _land_knoten.size()):
		var l: Array = land[i]
		if int(l[2]) >= 3 and is_instance_valid(_land_knoten[i]):
			var a := Vector2(l[1])
			var e: Vector2 = a + Vector2.ONE * float(l[2])
			gross.append([a, e, iso(Vector2(a.x, e.y)).x, iso(Vector2(e.x, a.y)).x, _land_knoten[i].position.y])
	for i in mini(land.size(), _land_knoten.size()):
		if int(land[i][2]) < 3 and not str(land[i][0]).begins_with("dorf_haus"):
			_vor_die_haeuser(_land_knoten[i], land[i][1], int(land[i][2]), gross)
	for i in mini(_rand_stand.size(), _rand_knoten.size()):
		_vor_die_haeuser(_rand_knoten[i], _rand_stand[i], 1, gross)

func _vor_die_haeuser(n, k: Vector2i, g: int, gross: Array) -> void:
	if not is_instance_valid(n) or not n is Sprite2D:
		return
	var s: Sprite2D = n
	if not s.has_meta("y0"):
		s.set_meta("y0", s.position.y)
		s.set_meta("off0", s.offset.y)
	var y0: float = s.get_meta("y0")
	var y: float = verkehr.vor_haeusern_y(Vector2(k) + Vector2.ONE * g / 2.0, s.position.x, y0, gross, g * KACHEL_B / 2.0)
	s.position.y = y
	s.offset.y = float(s.get_meta("off0")) - (y - y0) / s.scale.y   # das Bild bleibt genau, wo es war

# Gleis und Bahnhof aufbauen; Baeume auf der Strecke weichen
func lege_bahn(k: Vector2i) -> void:
	var b = load("res://scripts/Bahn.gd").new()
	_gleis.add_child(b)
	b.starte(self, k)
	bahn = b
	if AUSSENRING and not SIM:
		aussenring = load("res://scripts/Aussenring.gd").new()
		b.add_child(aussenring)
		aussenring.starte(self)
		b.kreis = aussenring
		_gleis_zu = aussenring.felder()
	if not (_rand_stand.is_empty() and _rand_reihen.is_empty()):   # Randbaeume, die schon standen, machen dem Gleis Platz
		setze_randbaeume(_rand_jahr)
	_schienen_bild.queue_redraw()
	var strecke := Rect2i(b.spalte, -RAND, 1, N + 2 * RAND)
	for i in range(land.size() - 1, -1, -1):
		var f := Rect2i(land[i][1], Vector2i.ONE * int(land[i][2]))
		if (f.intersects(strecke) or f.intersects(Rect2i(k, Vector2i(4, 4)))) and not land_fest(i) and not str(land[i][0]).begins_with("box_"):
			land_loesche(i)

func setze_durchsicht(oid: String) -> void:
	for n in _durchsichtig:
		if is_instance_valid(n):
			n.modulate.a = float(n.get_meta("alpha0", 1.0))
	_durchsichtig.clear()
	var ziel = _knoten.get(oid)
	if oid == "" or ziel == null:
		return
	var zr := _bild_rect(ziel)
	if zr.size == Vector2.ZERO:
		return
	var kandidaten: Array = _knoten.values() + _land_knoten
	for n in kandidaten:
		if n == ziel or not is_instance_valid(n) or tiefe_von(n) <= tiefe_von(ziel) or n.has_meta("klein"):
			continue
		if _bild_rect(n).intersects(zr):
			n.modulate.a = 0.35
			_durchsichtig.append(n)

# Bild eines entfernten Objekts loeschen
func entferne_knoten(oid: String) -> void:
	bahnhoefe.erase(oid)
	gleis_halte.erase(oid)
	klein_wehre.erase(oid)
	baeche.muendung(oid, Vector2i.ZERO, 0, "")
	if haus_flaechen.erase(oid):
		queue_redraw()
	var n = _knoten.get(oid)
	if n != null:
		for sm in n.get_meta("rauch", []):
			rauch_nodes.erase(sm)
			if is_instance_valid(sm):
				sm.queue_free()
		n.get_parent().queue_free()
	_knoten.erase(oid)

# Regel: nichts Gepflanztes auf Strassen oder Wasser
func land_bereinigen() -> void:
	for i in range(land.size() - 1, -1, -1):
		var a: Vector2i = land[i][1]
		var g: int = int(land[i][2])
		if str(land[i][0]) in FESTE_OBJEKTE:
			continue
		var weg := false
		# Dorfhaeuser ohne Bild (nur roter Platzhalter-Klotz) werden nicht angezeigt
		if str(land[i][0]).begins_with("dorf_haus") and not ResourceLoader.exists(LANDSCHAFT_PFAD % str(land[i][0])):
			weg = true
		for x in g:
			for y in g:
				var t := a + Vector2i(x, y)
				if strassen.has(t) or boden.get(t, "gras") == "wasser" or (boden.get(t, "gras") == "sand" and not str(land[i][0]).begins_with("box_")):
					weg = true
		if weg:
			land.remove_at(i)

# Wald am Kartenrand, 1 bis 7 Felder tief: jedes Jahr kommen Baeume dazu, bis 2030.
# Nur Schmuck (nicht im Spielstand, nicht verschiebbar).
var _rand_knoten: Array = []
var _rand_stand := []
var _rand_jahr := 1980
# Baeume halten vom grossen Gleis ein Feld neben dem Schotter Abstand (Wunsch des Nutzers 1.1.2027)
func baum_zu_nah(k: Vector2i) -> bool:
	if bahn != null and absi(k.x - bahn.spalte) <= 2:
		return true
	for x in range(-1, 2):
		for y in range(-1, 2):
			var t := k + Vector2i(x, y)
			if _gleis_zu.has(t) or aussenring != null and aussenring.doppel_felder.has(t):
				return true
	return false

var rand_belegt := Callable()   # BuildingMap: steht hier ein Gebaeude oder Grundstueck?

var _kartenrand: Node2D = null   # Strich: bis hierher kann man bauen

func setze_randbaeume(jahr: int) -> void:
	_rand_jahr = jahr
	_setze_gruenstreifen()
	if not SIM and _kartenrand == null:
		_kartenrand = preload("res://scripts/Kartenrand.gd").new()
		_kartenrand.welt = self
		add_child(_kartenrand)
		move_child(_kartenrand, _ebene.get_index())
		var hinten = preload("res://scripts/Hinterland.gd").new()   # Huegel und Steinfeld hinter den Bergen
		hinten.welt = self
		hinten.material = _berg_mat
		add_child(hinten)
		move_child(hinten, _kartenrand.get_index())
	var frei := {}   # neu gesetzt nur, wenn sich Jahr oder Bebauung am Rand geaendert haben
	var von := -RAND
	var bis := N + RAND - 1
	var anteil: float = clampf(float(jahr - 1979) / 51.0, 0.0, 1.0)
	var voll: Dictionary = land_felder()
	for x in range(von, bis + 1):
		var am_rand: bool = mini(x - von, bis - x) < 7   # in der Mitte nur oben und unten nachsehen
		for y in (range(von, bis + 1) if am_rand else range(von, von + 7) + range(bis - 6, bis + 1)):
			var dx: int = mini(x - von, bis - x)
			var dy: int = mini(y - von, bis - y)
			var tiefe: int = mini(dx, dy)
			if tiefe >= 7:
				continue
			# Waldstuecke von 4 Feldern Laenge, jedes zwischen 1 und 7 Felder tief
			var stueck: int = ((y - von) / 4) + 100 * int(x - von > bis - x) if dx < dy else ((x - von) / 4) + 200 + 100 * int(y - von > bis - y)
			if tiefe >= 1 + posmod(stueck * stueck * 31 + stueck * 17, 7):
				continue
			if float(posmod(x * 61 + y * 17 + x * y * 13, 100)) / 100.0 >= anteil * 0.75:
				continue
			var k := Vector2i(x, y)
			if boden.get(k, "gras") != "gras" or strassen.has(k) or wege.has(k) or schienen.has(k) or _baender.has(k) or radwege.has(k) or bach.has(k) or voll.has(k):
				continue
			if orte_zu.has(k):   # kein Baum mitten auf einer Weide
				continue
			if baum_zu_nah(k) or (rand_belegt.is_valid() and rand_belegt.call(k)):
				continue
			if [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)].any(func(d): return schienen.has(k + d) or strassen.has(k + d) or wege.has(k + d)):
				continue   # Baeume verdecken keine Gleise, Strassen und Wege
			frei[k] = true
	# Baeume weitab von Haeusern stueckweise zusammen (ein Knoten je 7 x 7 Kacheln), nur die anderen einzeln:
	# Am Ende sind es hunderte, einzeln machten sie das Spiel langsam (29.12.2026)
	var nah: Array = haus_flaechen.values().map(func(h): return Rect2i(h[0], Vector2i(h[1], h[2])).grow(5))
	for l in land:
		if int(l[2]) >= 3:
			nah.append(Rect2i(l[1], Vector2i.ONE * int(l[2])).grow(5))
	var einzeln: Array = []
	var reihen: Dictionary = {}
	for k in frei:
		if SIM or nah.any(func(r): return r.has_point(k)):
			einzeln.append(k)
		else:
			var r := Vector2i(floori((k.x + RAND) / 7.0), floori((k.y + RAND) / 7.0))
			if not reihen.has(r):
				reihen[r] = []
			reihen[r].append(k)
	if einzeln == _rand_stand and reihen == _rand_reihen:
		return
	_rand_stand = einzeln
	_rand_reihen = reihen
	for n in _rand_knoten + _rand_wald:
		if is_instance_valid(n):
			n.queue_free()
	_rand_knoten.clear()
	_rand_wald.clear()
	for k in _rand_stand:
		_rand_knoten.append(_zeige_landschaft(_randbaum(k), k, 1))
	if not reihen.is_empty():
		_wald_bild()
		for r in reihen:
			_rand_wald.append(_waldstueck(r, reihen[r]))

func _randbaum(k: Vector2i) -> String:
	return "baum_nadel" if posmod(k.x * 7 + k.y * 3, 3) == 0 else "baum_laub"

var _rand_reihen: Dictionary = {}
var _rand_wald: Array = []
var _wald_tex: Texture2D
var _wald_masse: Dictionary = {}   # Baum -> [Platz im gemeinsamen Bild (0 bis 1), Rechteck um den vordersten Punkt der Kachel]

# Beide Baeume in einem Bild, damit ein ganzes Waldstueck auf einmal gezeichnet werden kann
func _wald_bild() -> void:
	if _wald_tex != null:
		return
	var ganz := Image.create(1024, 512, false, Image.FORMAT_RGBA8)
	for i in 2:
		var id: String = ["baum_laub", "baum_nadel"][i]
		var tex: Texture2D = load(LANDSCHAFT_PFAD % id)
		var b: Image = tex.get_image()
		if b.is_compressed():
			b.decompress()
		b.clear_mipmaps()
		b.convert(Image.FORMAT_RGBA8)
		var hoch: int = roundi(448.0 * b.get_height() / b.get_width())
		b.resize(448, hoch, Image.INTERPOLATE_LANCZOS)
		ganz.blit_rect(b, Rect2i(0, 0, 448, hoch), Vector2i(32 + i * 512, 16))
		var f: float = KACHEL_B / tex.get_width()
		var fh: float = f * _hoehen_faktor(tex)
		_wald_masse[id] = [Rect2((32.0 + i * 512.0) / 1024.0, 16.0 / 512.0, 448.0 / 1024.0, hoch / 512.0),
			Rect2(-KACHEL_B / 2.0, (_kantendicke(tex) - tex.get_height()) * fh, KACHEL_B, tex.get_height() * fh)]
	ganz.generate_mipmaps()
	_wald_tex = ImageTexture.create_from_image(ganz)

func _waldstueck(r7: Vector2i, felder: Array) -> Node2D:
	var kacheln: Array = felder.duplicate()
	kacheln.sort_custom(func(a, b): return a.x + a.y < b.x + b.y)   # von hinten nach vorne
	var n := Node2D.new()
	n.position = iso(Vector2(r7 * 7) + Vector2(3.5 - RAND, 3.5 - RAND))
	n.material = _baum_mat
	n.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var p := PackedVector2Array()
	var u := PackedVector2Array()
	var idx := PackedInt32Array()
	for k in kacheln:
		var m: Array = _wald_masse[_randbaum(k)]
		var r := Rect2((m[1] as Rect2).position + unten(k, 1) - n.position, (m[1] as Rect2).size)
		var uv: Rect2 = m[0]
		var o: int = p.size()
		for e in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			p.append(r.position + r.size * e)
			u.append(uv.position + uv.size * e)
		idx.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
	n.draw.connect(func(): RenderingServer.canvas_item_add_triangle_array(n.get_canvas_item(), idx, p, PackedColorArray([Color.WHITE]), u, PackedInt32Array(), PackedFloat32Array(), _wald_tex.get_rid()))
	_ebene.add_child(n)
	return n

# Ab 1990: Radweg (rot) und Gehsteig (hell) an den Strassen, jedes Jahr ein Stueck weiter von der Mitte aus
var radweg_weite := 0.0

var radweg_orte: Array = []   # Fahrradweg-Netze: rundherum gibt es gleich Radwege
const RADWEG_UM := 7.0

# rad_ab: Jahr, in dem Max' Fahrradfabrik fertig wurde (0 = noch keine): erst dann Radwege, von der Mitte nach aussen
func setze_radwege(jahr: int, orte: Array = [], rad_ab: int = 0) -> void:
	var weite: float = 0.0 if jahr < 1990 or rad_ab <= 0 else 4.0 + 2.5 * float(jahr - rad_ab)
	if not is_equal_approx(weite, radweg_weite) or orte != radweg_orte:
		radweg_weite = weite
		radweg_orte = orte
		queue_redraw()

# Radweg-Streifen: Kachel neben der Strasse -> Richtung zur Strasse. Dort wird die Strasse zwei Felder breit:
# Fahrbahn, roter Radweg, Gehsteig (Wunsch des Nutzers 22.12.2026). Eigene Radwege und ab 1990 von selbst.
var _baender: Dictionary = {}
const VIER := [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)]

func _normale_strasse(t: Vector2i) -> bool:
	return _fahrbar(t) and boden.get(t, "gras") != "wasser" and not _ist_autobahn(t)

# Freie Wiese fuer einen Radweg-Streifen, der nur Schmuck ist
func _streifen_frei(t: Vector2i, belegt: Dictionary) -> bool:
	return kachel_gueltig(t) and String(boden.get(t, "gras")).begins_with("gras") and not strassen.has(t) and not wege.has(t) \
		and not schienen.has(t) and not radwege.has(t) and not belegt.has(t) and not zufahrten.has(t) and (land_index_bei(t) < 0 or _baum_bei(t))

# Ein einzelner Baum steht einer breiten Strasse nicht im Weg: er wird gefaellt (Wunsch des Nutzers 22.12.2026)
const BAUM_IM_WEG := ["baum_laub", "baum_nadel"]

func _baum_bei(t: Vector2i) -> bool:
	var i: int = land_index_bei(t)
	return i >= 0 and str(land[i][0]) in BAUM_IM_WEG and int(land[i][2]) == 1

func _baeume_faellen(kacheln: Array) -> void:
	var weg := false
	for k in kacheln:
		if _baum_bei(k):
			land.remove_at(land_index_bei(k))
			weg = true
	if weg:
		baue_landschaft()
		speichern()
		queue_redraw()

func _band_dazu(t: Vector2i, n: Vector2i) -> void:
	var l: Array = _baender.get(t, [])
	if not l.has(n):
		l.append(n)
	_baender[t] = l

func _band1(t: Vector2i) -> Vector2i:
	var l: Array = _baender.get(t, [])
	return l[0] if not l.is_empty() else Vector2i.ZERO

func _gerade(k: Vector2i, d: Vector2i) -> bool:
	return _normale_strasse(k) and strassen.has(k + d) and strassen.has(k - d) \
		and not strassen.has(k + Vector2i(d.y, d.x)) and not strassen.has(k - Vector2i(d.y, d.x))

# Strasse mit Radweg und Gehsteig auf BEIDEN Seiten (drei Felder breit: Weg, Fahrbahn, Weg), aber nur,
# wo das ganze gerade Stueck von Kreuzung zu Kreuzung frei ist, nicht mit Haeusern verbaut (Wunsch des Nutzers).
# An Kreuzungen laufen Radweg und Gehsteig ueber Eckfelder um die Ecke weiter.
func _rechne_baender(belegt: Dictionary) -> void:
	_baender.clear()
	if strassen_stil == 1:
		return   # Variante A: alles in einer Kachel, keine Streifen daneben
	for k in radwege.keys():
		for n in VIER:
			if _normale_strasse(k + n):
				_band_dazu(k, n)
				break
	if radweg_weite <= 0.0 and radweg_orte.is_empty():
		return
	var mitte := Vector2(N, N) / 2.0
	var im_gebiet := func(k: Vector2i) -> bool:
		var m := Vector2(k) + Vector2(0.5, 0.5)
		return m.distance_to(mitte) <= radweg_weite or radweg_orte.any(func(o): return m.distance_to(o) <= RADWEG_UM)
	var gesehen: Dictionary = {}
	for k in strassen.keys():
		for d in [Vector2i(1, 0), Vector2i(0, 1)]:
			if gesehen.has([k, d]) or not _gerade(k, d) or not im_gebiet.call(k):
				continue
			var a: Vector2i = k
			while _gerade(a - d, d) and im_gebiet.call(a - d):
				a -= d
			var stueck: Array = []
			while _gerade(a, d) and im_gebiet.call(a):
				stueck.append(a)
				gesehen[[a, d]] = true
				a += d
			if stueck.size() < 2:
				continue
			var quer := Vector2i(d.y, d.x)
			var ok := true
			var seiten: Array = [quer, -quer]
			if strassen_stil == 2:   # Variante B: zweite Kachel nur auf einer Seite
				seiten = [quer] if stueck.all(func(t): return _streifen_frei(t + quer, belegt)) else [-quer]
			for t in stueck:
				for seite in seiten:
					var f: Vector2i = t + seite
					if _baender.has(f):
						if (_baender[f] as Array).any(func(n): return n == seite):   # gegenueber liegt schon ein Streifen
							ok = false
					elif not _streifen_frei(f, belegt):
						ok = false
			if not ok:
				continue
			for t in stueck:
				for seite in seiten:
					_band_dazu(t + seite, -seite)
	if strassen_stil == 2:
		return
	# Kreuzungen: Luecke neben der durchgehenden Strasse schliessen (T-Kreuzung)
	for k in strassen.keys():
		if not _normale_strasse(k) or VIER.filter(func(n): return strassen.has(k + n)).size() < 3:
			continue
		for sv in VIER:
			var f: Vector2i = k + sv
			if strassen.has(f) or _baender.has(f) or not _streifen_frei(f, belegt):
				continue
			var p := Vector2i(sv.y, sv.x)
			if (_baender.get(f + p, []) as Array).has(-sv) and (_baender.get(f - p, []) as Array).has(-sv):
				_band_dazu(f, -sv)

# Strassen-Stil ab 1990 (zum Vergleich, Wunsch des Nutzers 22.12.2026):
# 1 = Fahrbahn, Radweg, Gehsteig und Laternen in einer Kachel; 2 = zwei Kacheln, Fahrbahn je eine halbe Kachel
var strassen_stil := 1
const MODERN_SCHICHTEN := [[0.5, "hecke_rand"], [0.485, "bordstein"], [0.47, "gehweg"], [0.355, "bordstein"], [0.34, "radweg"], [0.26, "bordstein"]]
const MODERN_FAHRBAHN := 0.24

func _pflaster(k: Vector2i) -> bool:
	var v = strassen.get(k, false)
	return v is String and v == "pflaster"

# Hat die moderne Strasse hier schon einen Radweg? (Mitte nach aussen, oder um ein Fahrradweg-Netz)
func _rad_hier(k: Vector2i) -> bool:
	var m := Vector2(k) + Vector2(0.5, 0.5)
	return m.distance_to(Vector2(N, N) / 2.0) <= radweg_weite or radweg_orte.any(func(o): return m.distance_to(o) <= RADWEG_UM)

func _modern(k: Vector2i) -> bool:
	return strassen_stil == 1 and not ist_land(k) and _normale_strasse(k) and asphalt_hier(k) \
		and VIER.any(func(n): return _fahrbar(k + n))

# Umriss eines Weges (Mittelquadrat und Arme, halbe Breite h): [[von, bis, nach aussen], ...]
func _rad_kanten(m: Vector2, arme: Array, h: float) -> Array:
	var l: Array = []
	for n in VIER:
		var nv := Vector2(n)
		var q := Vector2(absf(nv.y), absf(nv.x))
		if arme.has(n):
			for s in [-1.0, 1.0]:
				l.append([m + nv * h + q * h * s, m + nv * 0.5 + q * h * s, q * s])
		else:
			l.append([m + nv * h - q * h, m + nv * h + q * h, nv])
	return l

# Einzelne Steine stehen ueber die Kante, damit sie nicht wie mit dem Lineal gezogen ist (Wunsch des Nutzers 23.12.2026)
func _rad_zacken(a: Vector2, b: Vector2, aus: Vector2, art: String, klein: float, gross: float, samen: int = 1) -> void:
	var laenge: float = a.distance_to(b)
	if laenge < 0.02:
		return
	var entlang: Vector2 = (b - a) / laenge
	var stuecke: int = maxi(1, roundi(laenge / 0.055))
	for i in stuecke:
		var mitte: Vector2 = a + entlang * (laenge * (float(i) + 0.5) / float(stuecke))
		var z: int = absi(hash(Vector3i(roundi(mitte.x * 193.0), roundi(mitte.y * 193.0), samen)))
		if z % 5 < 2:
			continue
		var halb: Vector2 = entlang * (0.014 + float((z / 5) % 5) * 0.004)
		var tief: Vector2 = aus * lerpf(klein, gross, float((z / 25) % 7) / 6.0)
		_fuelle(_min2(mitte - halb - aus * 0.004, mitte + halb + tief), _max2(mitte - halb - aus * 0.004, mitte + halb + tief), art)

# Wo die Strasse einen Bogen macht: Kachel -> die zwei Richtungen (beim Zeichnen gemerkt)
var kurven: Dictionary = {}
var wegkurven: Dictionary = {}   # das gleiche fuer Fusswege

# ---- Grosse Kurven (Wunsch des Nutzers 30.12.2026) ----
# Biegt eine Strasse ab und ist das Feld innen in der Ecke frei, geht sie in einem weiten Bogen ueber drei Felder. Das Wegenetz
# bleibt gleich, nur Bild und Fahrlinie aendern sich. Wird das Feld innen verbaut, ist es wieder eine enge Kurve.
const GROSS_R := 1.5            # Halbmesser der Mittellinie, die enge Kurve hat 0.5
var eng: Dictionary = {}        # Ecken, die Max als kleine Kurve gebaut hat: bleiben eng (Wunsch des Nutzers 31.12.2026)
var grosse: Dictionary = {}     # Strassenkachel -> Mittelpunkt des Bogens
var _gross_ecken: Dictionary = {}   # Kachel der Ecke -> die zwei Richtungen
var _enge: Dictionary = {}      # enge moderne Kurven, fuer die Leitplanken

func _grosse_kurven_suchen() -> void:
	grosse.clear()
	_gross_ecken.clear()
	var belegt: Dictionary = {}
	for h in haus_flaechen.values():
		for x in h[1]:
			for y in h[2]:
				belegt[h[0] + Vector2i(x, y)] = true
	for k in strassen.keys():
		var zahl := 0
		for n in VIER:
			zahl += int(strassen.has(k + n))
		if zahl != 2 or eng.has(k):
			continue
		var l: Array = arme_von(k)
		if l.size() != 2 or l[0] == -(l[1] as Vector2i):
			continue
		var innen: Vector2i = k + l[0] + l[1]
		if belegt.has(innen) or orte_zu.has(innen) or strassen.has(innen) or wege.has(innen) or zufahrten.has(innen) or radwege.has(innen) or schienen.has(innen) or bach.has(innen) or not boden.get(innen, "gras") in ["gras", "pfad"]:
			continue
		if [k, k + l[0], k + l[1]].all(func(t): return not grosse.has(t) and _kurvenfeld(t, k)):
			var c: Vector2 = Vector2(k) + Vector2(0.5, 0.5) + (Vector2(l[0]) + Vector2(l[1])) * GROSS_R
			_gross_ecken[k] = l
			for t in [k, k + l[0], k + l[1]]:
				grosse[t] = c
				kurven[t] = l

# Taugt dieses Feld fuer eine grosse Kurve um die Ecke k? Dort darf nichts anderes an die Strasse stossen
func _kurvenfeld(t: Vector2i, k: Vector2i) -> bool:
	if not _normale_strasse(t) or _am_grossen_gleis(t) or bach.has(t) or boden.get(t, "gras") == "wasser" or not schraeg_von("strasse", t).is_empty() or sperren.has(t) or bahn_pflaster.has(t) or autofrei.has(t) or _modern(t) != _modern(k) or ist_land(t) != ist_land(k) or asphalt_hier(t) != asphalt_hier(k):
		return false
	var arme: Array = arme_von(t)
	if arme.size() != 2 or t != k and arme[0] != -(arme[1] as Vector2i):
		return false
	for n in VIER:
		if not n in arme and (strassen.has(t + n) or wege.has(t + n) or zufahrten.has(t + n) or radwege.has(t + n) or schienen.has(t + n) or boden.get(t + n, "gras") == "platz"):
			return false
	return true

func _am_grossen_gleis(t: Vector2i) -> bool:
	return bahn != null and (t.x == bahn.spalte or bahn.im_weg(t)) or _gleis_zu.has(t)

func _zeichne_grosse_kurven(belag: String) -> void:
	var r: float = STRASSE_BREITE / 2.0
	for modern in [false, true]:
		var schichten: Array = MODERN_SCHICHTEN + [[MODERN_FAHRBAHN, belag]] if modern else [[r + 0.04, "bordstein"], [r, ""]]
		for sch in schichten:
			for k in _gross_ecken:
				if _modern(k) != modern or ist_land(k):
					continue
				var h: float = sch[0]
				var art: String = sch[1]
				if art == "":
					art = belag if asphalt_hier(k) else "strasse"
				elif modern and h > MODERN_FAHRBAHN + 0.03 and h < 0.4 and not _rad_hier(k):
					art = "gehweg"
				var l: Array = _gross_ecken[k]
				_modern_bogen(grosse[k] - (Vector2(l[0]) + Vector2(l[1])) * 0.5, l[0], l[1], GROSS_R - h, GROSS_R + h, art)
			_stapel_zeichnen()
	for k in _gross_ecken:
		if _modern(k):
			var l: Array = _gross_ecken[k]
			for i in 6:
				_modern_bogen(grosse[k] - (Vector2(l[0]) + Vector2(l[1])) * 0.5, l[0], l[1], GROSS_R - 0.018, GROSS_R + 0.018, "", (i + 0.22) / 6.0, (i + 0.78) / 6.0)
	_stapel_zeichnen()

# Leitplanken aussen an engen Kurven ausserhalb der Altstadt (Wunsch des Nutzers 30.12.2026), nur Schmuck
const Leitplanke := preload("res://scripts/Leitplanke.gd")
var _planken: Dictionary = {}   # Kachel -> [Richtungen, Knoten ...]

func _planken_neu() -> void:
	var soll: Dictionary = {}
	for k in _enge:
		var l: Array = _enge[k]
		if _am_grossen_gleis(k) or [k - l[0], k - l[1], k - l[0] - l[1]].any(func(t): return wege.has(t) or zufahrten.has(t) or radwege.has(t) or strassen.has(t) or schienen.has(t) or boden.get(t, "gras") == "platz" or not haus_bei(t).is_empty()):
			continue
		soll[k] = l
	for k in _planken.keys():
		if soll.get(k) != _planken[k][0]:
			for n in _planken[k][1]:
				n.queue_free()
			_planken.erase(k)
	for k in soll:
		if not _planken.has(k):
			_planken[k] = [soll[k], Leitplanke.stelle_auf(self, k, soll[k])]

func haus_bei(t: Vector2i) -> String:
	for id in haus_flaechen:
		var h: Array = haus_flaechen[id]
		if t.x >= h[0].x and t.y >= h[0].y and t.x < h[0].x + h[1] and t.y < h[0].y + h[2]:
			return id
	return ""

# Wer durch eine Kurve faehrt oder geht, folgt dem Bogen statt der Ecke; am Kachelrand aendert sich nichts
func kurven_ort(p: Vector2) -> Vector2:
	var k := Vector2i(floori(p.x), floori(p.y))
	if not kurven.has(k):
		if wegkurven.has(k):   # Fussweg
			var wc: Vector2 = Vector2(k) + Vector2(0.5, 0.5) + (Vector2(wegkurven[k][0]) + Vector2(wegkurven[k][1])) * 0.5
			return wc + (p - wc).normalized() * maxf(absf(p.x - wc.x), absf(p.y - wc.y))
		return p
	var c: Vector2 = grosse[k] if grosse.has(k) else Vector2(k) + Vector2(0.5, 0.5) + (Vector2(kurven[k][0]) + Vector2(kurven[k][1])) * 0.5
	var v: Vector2 = p - c
	return c + v.normalized() * maxf(absf(v.x), absf(v.y))

# Moderne Strasse, die nur die Richtung wechselt: Viertelkreis statt Ecke (Wunsch des Nutzers 29.12.2026).
# Mittelpunkt ist die Kachelecke innen, so passen alle Schichten genau an die geraden Felder daneben.
func _modern_bogen(m: Vector2, a: Vector2i, b: Vector2i, innen: float, aussen: float, art: String, von: float = 0.0, bis: float = 1.0) -> void:
	var c: Vector2 = m + (Vector2(a) + Vector2(b)) * 0.5
	var tex: Texture2D = _texturen.get(TEXTUR_VON.get(art, art)) if art != "" else null
	var stuecke: int = maxi(1, roundi((10.0 if aussen <= 1.0 else 24.0) * (bis - von)))
	for i in stuecke:
		var ecken: Array = []
		for e in [[i, maxf(innen, 0.004)], [i, aussen], [i + 1, aussen], [i + 1, maxf(innen, 0.004)]]:
			var w: float = PI / 2.0 * lerpf(von, bis, float(e[0]) / stuecke)
			ecken.append(c - (Vector2(b) * cos(w) + Vector2(a) * sin(w)) * float(e[1]))
		var punkte := PackedVector2Array()
		var uvs := PackedVector2Array()
		for e in ecken:
			punkte.append(iso(e))
			uvs.append(e / float(TEXTUR_GROESSE.get(art, TEXTUR_KACHELN)))
		if art == "":
			_form(punkte, Color(0.95, 0.95, 0.92))   # Mittellinie
		elif tex == null:
			_form(punkte, BODEN_FARBE[art])
		else:
			_form(punkte, PFLASTER_FARBE.get(art, Color.WHITE), uvs, tex)

# Landstrasse: dunkler Asphalt ohne Gehsteig, Ecken, Abzweigungen und Enden rund, schmaler Kiesrand (Wunsch des Nutzers 1.1.2027)
const LAND_H := 0.27
func _zeichne_land(liste: Array) -> void:
	var ecken: Array = _gross_ecken.keys().filter(ist_land)
	if liste.is_empty() and ecken.is_empty():
		return
	var striche: Array = []
	for lage in [["pfad_rand", LAND_H + 0.035], ["landstrasse", LAND_H]]:
		var h: float = lage[1]
		for k in ecken:
			var l: Array = _gross_ecken[k]
			_modern_bogen(grosse[k] - (Vector2(l[0]) + Vector2(l[1])) * 0.5, l[0], l[1], GROSS_R - h, GROSS_R + h, lage[0])
		for k in liste:
			var m := Vector2(k) + Vector2(0.5, 0.5)
			var arme: Array = arme_von(k)
			var schraege: Array = schraeg_von("strasse", k)
			var bogen: bool = schraege.is_empty() and arme.size() == 2 and arme[0] != -(arme[1] as Vector2i)
			if bogen:
				kurven[k] = arme
				_modern_bogen(m, arme[0], arme[1], 0.5 - h, 0.5 + h, lage[0])
				continue
			if arme.size() < 2 or not schraege.is_empty():
				_fuelle_kreis(m, h, lage[0])
			else:
				_fuelle(m - Vector2(h, h), m + Vector2(h, h), lage[0])
			for d in schraege:
				_fuelle_schraeg(m, d, h, lage[0])
			for n in arme:
				_fuelle_arm(m, n, h, lage[0])
				for n2 in arme:   # innen runde Ecken
					if n2 == Vector2i(-n.y, n.x):
						_modern_bogen(m, n, n2, 0.5 - h, 0.5 + h, lage[0])
			if lage[0] == "landstrasse":
				if arme.size() + schraege.size() <= 2:
					striche.append(k)
		_stapel_zeichnen()
	for k in striche:
		_mittelstreifen(k, Vector2(k) + Vector2(0.5, 0.5))
	for k in liste:
		if kurven.has(k) and not regeln["einbahn"].has(k):
			for i in 2:
				_modern_bogen(Vector2(k) + Vector2(0.5, 0.5), kurven[k][0], kurven[k][1], 0.482, 0.518, "", (i + 0.25) / 2.0, (i + 0.75) / 2.0)
	for k in ecken:
		if regeln["einbahn"].has(k):
			continue
		var l: Array = _gross_ecken[k]
		for i in 6:
			_modern_bogen(grosse[k] - (Vector2(l[0]) + Vector2(l[1])) * 0.5, l[0], l[1], GROSS_R - 0.018, GROSS_R + 0.018, "", (i + 0.22) / 6.0, (i + 0.78) / 6.0)
	_stapel_zeichnen()

# Weisse Pfeile in Einbahnen und Zebrastreifen (Verkehrsregeln.gd)
func _zeichne_marken() -> void:
	var weiss := Color(0.95, 0.95, 0.92)
	for k in regeln["einbahn"]:
		var d: Vector2i = regeln["einbahn"][k]
		if not strassen.has(k) or kurven.has(k) or posmod(k.x + k.y, 2) != 0 or regeln["schild"].get(k, "") == "schutzweg" or d.x != 0 and d.y != 0:
			continue
		var v := Vector2(d)
		var q := Vector2(-v.y, v.x)
		var m: Vector2 = Vector2(k) + Vector2(0.5, 0.5)
		_form(PackedVector2Array([iso(m - v * 0.3 + q * 0.03), iso(m + v * 0.08 + q * 0.03), iso(m + v * 0.08 - q * 0.03), iso(m - v * 0.3 - q * 0.03)]), weiss)
		_form(PackedVector2Array([iso(m + v * 0.32), iso(m + v * 0.06 + q * 0.11), iso(m + v * 0.06 - q * 0.11)]), weiss)
	for k in regeln["schild"]:
		if regeln["schild"][k] != "schutzweg" or not strassen.has(k):
			continue
		var arme: Array = arme_von(k)
		if arme.is_empty():
			continue
		var v := Vector2(arme[0]).abs()
		var q := Vector2(v.y, v.x)
		var breit: float = MODERN_FAHRBAHN if _modern(k) else (LAND_H if ist_land(k) else STRASSE_BREITE / 2.0)
		for i in 5:
			var s: float = lerpf(-breit, breit, (i + 0.5) / 5.0)
			var m: Vector2 = Vector2(k) + Vector2(0.5, 0.5) + q * s
			_form(_flaeche(_min2(m - v * 0.16 - q * breit * 0.1, m + v * 0.16 + q * breit * 0.1), _max2(m - v * 0.16 - q * breit * 0.1, m + v * 0.16 + q * breit * 0.1)), weiss)
	_stapel_zeichnen()

# Variante A: jede Schicht als Plus aus Mittelquadrat und Armen zu den Nachbarn, von aussen nach innen.
# So biegen Gehsteig und Radweg an Kreuzungen von selbst um die Ecke.
func _zeichne_modern(liste: Array, belag: String) -> void:
	if liste.is_empty():
		return
	var e: Array = _einmal("modern", [liste, belag, strassen, boden, wege, zufahrten, schraeg, regeln, radweg_weite, radweg_orte, grosse.keys(), autofrei, eng, Berg.ort if berg != null else Vector2i.ZERO, _texturen.size()], _modern_rechnen.bind(liste, belag))
	for k in e[0]:
		kurven[k] = e[0][k]
		_enge[k] = e[0][k]
	var tex: Texture2D = _lampen_bilder[1 if led_lampen else 0]
	var g: Vector2 = tex.get_size() * KACHEL_H / tex.get_height()
	for l in e[1]:   # gemalte Lampen, der Arm zeigt immer zur Fahrbahn
		var fuss: Vector2 = iso(l[0] + l[1] * 0.41)
		var um: bool = l[1].x > 0.5
		var mast: float = g.x * [0.335, 0.18][1 if led_lampen else 0]   # der Mast steht im Bild links
		draw_texture_rect(tex, Rect2(fuss + Vector2(mast - g.x if um else -mast, -g.y + 3.0), Vector2(-g.x if um else g.x, g.y)), false)

# [Kurven, Plaetze der Laternen]
func _modern_rechnen(liste: Array, belag: String) -> Array:
	var schichten: Array = MODERN_SCHICHTEN.duplicate()
	schichten.append([MODERN_FAHRBAHN, belag])
	var mit_rad: Dictionary = {}
	var arme_je: Dictionary = {}   # Kachel -> Richtungen, einmal gerechnet
	for k in liste:
		arme_je[k] = arme_von(k)
		if _rad_hier(k):
			mit_rad[k] = true
	var boegen: Dictionary = {}   # Kachel -> die zwei Richtungen, wenn sie eine Kurve ist
	for k in liste:
		var l: Array = arme_je[k]
		if l.size() == 2 and l[0] != -(l[1] as Vector2i) and l.all(func(n): return VIER.has(n)):
			boegen[k] = l
			for n in l:   # aussen kommt ein Weg an: der Gehsteig reicht bis zu ihm
				if wege.has(k - n) or zufahrten.has(k - n):
					var mk := Vector2(k) + Vector2(0.5, 0.5)
					var qk := Vector2(absf(float(n.y)), absf(float(n.x))) * 0.22
					_fuelle(_min2(mk, mk - Vector2(n) * 0.5) - qk, _max2(mk, mk - Vector2(n) * 0.5) + qk, "gehweg")
	_stapel_zeichnen()
	for sch in schichten:
		var h: float = sch[0]
		for k in liste:
			var m := Vector2(k) + Vector2(0.5, 0.5)
			var art: String = sch[1]
			if not mit_rad.has(k) and h > MODERN_FAHRBAHN + 0.03 and h < 0.4:
				art = "gehweg"   # noch kein Radweg: breiterer Gehsteig
			if boegen.has(k):
				_modern_bogen(m, boegen[k][0], boegen[k][1], 0.5 - h, 0.5 + h, art)
				continue
			_fuelle(m - Vector2(h, h), m + Vector2(h, h), art)
			for n in arme_je[k]:
				var nv := Vector2(n)
				var q := Vector2(absf(nv.y), absf(nv.x))
				_fuelle(_min2(m - q * h, m + nv * 0.5 + q * h), _max2(m - q * h, m + nv * 0.5 + q * h), art)
		_stapel_zeichnen()
		# Unebene Kanten am Radweg: aussen zum Gehsteig (0.34) und innen zur Fahrbahn (0.26)
		if is_equal_approx(h, 0.34) or is_equal_approx(h, 0.26):
			for k in mit_rad:
				if boegen.has(k):
					continue
				for kante in _rad_kanten(Vector2(k) + Vector2(0.5, 0.5), arme_je[k], h):
					_rad_zacken(kante[0], kante[1], kante[2] if h > 0.3 else -kante[2], "radweg", 0.007, 0.017)
					if h > 0.3:
						_rad_zacken(kante[0], kante[1], -kante[2], "bordstein", 0.006, 0.016, 2)
			_stapel_zeichnen()
	var weiss := Color(0.95, 0.95, 0.92)
	var laternen: Array = []
	for k in liste:
		var m := Vector2(k) + Vector2(0.5, 0.5)
		var arme: Array = arme_je[k]
		if arme.size() >= 3:
			# Kreuzung: rote Radfurt und Zebrastreifen ueber jeden Arm
			for n in arme:
				var nv := Vector2(n)
				var q := Vector2(absf(nv.y), absf(nv.x))
				if mit_rad.has(k):
					_fuelle(_min2(m + nv * 0.26 - q * 0.26, m + nv * 0.34 + q * 0.26), _max2(m + nv * 0.26 - q * 0.26, m + nv * 0.34 + q * 0.26), "radweg")
				for i in 6:
					var x: float = -0.2 + i * 0.08
					var a: Vector2 = m + nv * 0.37 + q * (x - 0.022)
					var b: Vector2 = m + nv * 0.47 + q * (x + 0.022)
					_form(_flaeche(_min2(a, b), _max2(a, b)), weiss)
		elif boegen.has(k):
			for st in [[0.1, 0.42], [0.58, 0.9]]:
				_modern_bogen(m, arme[0], arme[1], 0.482, 0.518, "", st[0], st[1])
		elif arme.size() == 2 and arme[0] == -arme[1]:
			_mittelstreifen(k, m)
			if posmod(k.x + k.y, 2) == 0:
				laternen.append([m, Vector2(absf(float(arme[0].y)), absf(float(arme[0].x)))])
	_stapel_zeichnen()
	return [boegen, laternen]

# Variante B: Strasse und eine Kachel daneben; Fahrbahn auf den inneren Haelften, aussen je Radweg und Gehsteig
func _zeichne_zweifach() -> void:
	var belag := _belag()
	# u = Abstand von der Mitte der Strassenkachel zur Nebenkachel hin; Fahrbahn 0 bis 1
	var teile := [[-0.5, -0.48, "hecke_rand"], [-0.48, -0.27, "gehweg"], [-0.27, -0.25, "bordstein"], [-0.25, -0.05, "radweg"], [-0.05, 0.0, "bordstein"],
		[0.0, 1.0, belag], [1.0, 1.05, "bordstein"], [1.05, 1.25, "radweg"], [1.25, 1.27, "bordstein"], [1.27, 1.48, "gehweg"], [1.48, 1.5, "hecke_rand"]]
	var weiss := Color(0.95, 0.95, 0.92)
	var laternen: Array = []
	for t in _baender.keys():
		var n: Vector2i = _band1(t)
		var c: Vector2 = Vector2(t + n) + Vector2(0.5, 0.5)
		var u := -Vector2(n)
		var e := Vector2(absf(u.y), absf(u.x))
		for tl in teile:
			var a: Vector2 = c + u * float(tl[0]) - e * 0.5
			var b: Vector2 = c + u * float(tl[1]) + e * 0.5
			_fuelle(_min2(a, b), _max2(a, b), tl[2])
	_stapel_zeichnen()
	for t in _baender.keys():   # Mittellinie erst nach dem Asphalt
		var n: Vector2i = _band1(t)
		var c: Vector2 = Vector2(t + n) + Vector2(0.5, 0.5)
		var u := -Vector2(n)
		var e := Vector2(absf(u.y), absf(u.x))
		for st in [[-0.42, -0.08], [0.08, 0.42]]:
			var a2: Vector2 = c + u * 0.5 + e * float(st[0]) - u * 0.018
			var b2: Vector2 = c + u * 0.5 + e * float(st[1]) + u * 0.018
			_form(_flaeche(_min2(a2, b2), _max2(a2, b2)), weiss)
		if posmod(t.x + t.y, 2) == 0:
			laternen.append([c, u])
	_stapel_zeichnen()
	var hoch := Vector2(0, -KACHEL_H * 0.9)
	for l in laternen:
		var fuss: Vector2 = iso(l[0] + l[1] * 1.38)
		var kopf: Vector2 = iso(l[0] + l[1] * 1.15) + hoch
		draw_line(fuss, fuss + hoch, Color(0.22, 0.23, 0.25), 2.4)
		draw_line(fuss + hoch, kopf, Color(0.22, 0.23, 0.25), 2.0)
		draw_circle(kopf + Vector2(0, 1.8), 3.2, Color(0.2, 0.2, 0.22))
		draw_circle(kopf + Vector2(0, 2.2), 2.4, Color(1.0, 0.9, 0.55))

# Eckfeld an einer Kreuzung: zwei Streifen quer zueinander, die Kreuzung liegt schraeg gegenueber
func _ecke(t: Vector2i) -> Vector2i:
	var l: Array = _baender.get(t, [])
	if l.size() < 2:
		return Vector2i(-9999, -9999)
	for x in l:
		for y in l:
			if (x as Vector2i).x * (y as Vector2i).x + (x as Vector2i).y * (y as Vector2i).y == 0 and x != y and strassen.has(t + x + y):
				return t + x + y
	return Vector2i(-9999, -9999)

# Hat diese Strasse Gehsteig und Radweg daneben?
func radweg_hier(k: Vector2i) -> bool:
	if _modern(k):
		return _rad_hier(k)
	return VIER.any(func(n): return (_baender.get(k + n, []) as Array).has(-n))

# Breite Strasse (drei Felder): Fahrbahn bis BREIT_R von der Mitte, dann schmaler Radweg und Gehsteig (Wunsch des Nutzers)
const BREIT_R := 0.80
const STREIFEN_TEILE := [[1.10, "radweg"], [1.13, "bordstein"], [1.40, "gehweg"], [1.45, "bordstein"], [1.5, "hecke_rand"]]

func _zeichne_radwege(belegt: Dictionary) -> void:
	_rechne_baender(belegt)
	if strassen_stil == 2:
		_zeichne_zweifach()
		return
	var faellen: Array = _baender.keys().filter(func(t): return _baum_bei(t))
	if not faellen.is_empty():
		_baeume_faellen.call_deferred(faellen)   # nicht mitten im Zeichnen
	var r := STRASSE_BREITE / 2.0
	var r0 := BREIT_R + 0.04
	var belag := _belag()
	var breit: Dictionary = {}   # Strassen mit Streifen: bekommen eine weisse Mittellinie
	for t in _baender.keys():
		var x: Vector2i = _ecke(t)
		if x.x != -9999:
			# Ecke: Radweg und Gehsteig biegen als L um die Kreuzung herum (Quadrate ab der Kreuzungsmitte)
			var c0: Vector2 = Vector2(x) + Vector2(0.5, 0.5)
			var ux := Vector2(signf(float(t.x - x.x)), 0.0)
			var uy := Vector2(0.0, signf(float(t.y - x.y)))
			# Fahrbahn der beiden Arme und der Kreuzung breiter, dazu der Bordstein als L
			for re in [[Vector2.ZERO, ux * 1.5 + uy * BREIT_R, belag], [Vector2.ZERO, ux * BREIT_R + uy * 1.5, belag],
					[ux * BREIT_R + uy * BREIT_R, ux * 1.5 + uy * r0, "bordstein"], [ux * BREIT_R + uy * r0, ux * r0 + uy * 1.5, "bordstein"]]:
				var p0: Vector2 = c0 + (re[0] as Vector2)
				var q0: Vector2 = c0 + (re[1] as Vector2)
				_fuelle(_min2(p0, q0), _max2(p0, q0), re[2])
			var innen := r0
			for teil in STREIFEN_TEILE:
				var aussen: float = teil[0]
				# Ring zwischen innen und aussen als zwei Rechtecke
				for re in [[ux * innen + uy * r0, ux * aussen + uy * aussen], [ux * r0 + uy * innen, ux * innen + uy * aussen]]:
					var p: Vector2 = c0 + (re[0] as Vector2)
					var q: Vector2 = c0 + (re[1] as Vector2)
					if absf(p.x - q.x) > 0.001 and absf(p.y - q.y) > 0.001:
						_fuelle(_min2(p, q), _max2(p, q), teil[1])
				innen = aussen
			continue
		var n: Vector2i = _band1(t)
		breit[t + n] = true
		var c: Vector2 = Vector2(t + n) + Vector2(0.5, 0.5)   # Mitte der Strasse
		var nach := -Vector2(n)   # von der Strasse zum Streifen
		var laengs := Vector2(absf(nach.y), absf(nach.x))
		var von := r0
		for brt in [[r - 0.01, BREIT_R, belag], [BREIT_R, r0, "bordstein"]]:
			var pb: Vector2 = c + nach * float(brt[0]) - laengs * 0.5
			var qb: Vector2 = c + nach * float(brt[1]) + laengs * 0.5
			_fuelle(_min2(pb, qb), _max2(pb, qb), brt[2])
		for teil in STREIFEN_TEILE:
			var p: Vector2 = c + nach * von - laengs * 0.5
			var q: Vector2 = c + nach * float(teil[0]) + laengs * 0.5
			_fuelle(_min2(p, q), _max2(p, q), teil[1])
			von = float(teil[0])
	_stapel_zeichnen()
	# Furt: an der Kreuzung laeuft der Radweg rot ueber die Seitenstrasse, daneben ein Zebrastreifen
	var weiss := Color(0.93, 0.93, 0.9)
	var zebra: Array = []
	for x in strassen.keys():
		if not _normale_strasse(x):
			continue
		for d in VIER:
			var q := Vector2i(d.y, d.x)
			if _ecke(x + d + q) != x or _ecke(x + d - q) != x:
				continue
			var c0: Vector2 = Vector2(x) + Vector2(0.5, 0.5)
			var dv := Vector2(d)
			var qv := Vector2(q)
			var p1: Vector2 = c0 + dv * r0 - qv * r0
			var p2: Vector2 = c0 + dv * 1.10 + qv * r0
			_fuelle(_min2(p1, p2), _max2(p1, p2), "radweg")
			for i in 9:
				var w: float = -BREIT_R + 0.05 + float(i) * (2.0 * BREIT_R - 0.1) / 8.6
				zebra.append([c0 + dv * 1.16 + qv * w, c0 + dv * 1.37 + qv * (w + 0.1)])
	_stapel_zeichnen()
	for z in zebra:
		_form(_flaeche(_min2(z[0], z[1]), _max2(z[0], z[1])), weiss)
	# Weisse Mittellinie auf den breiten Strassen (Wunsch des Nutzers)
	for k in breit.keys():
		for d in [Vector2i(1, 0), Vector2i(0, 1)]:
			if not _gerade(k, d):
				continue
			var m: Vector2 = Vector2(k) + Vector2(0.5, 0.5)
			var dv := Vector2(d)
			var qv := Vector2(d.y, d.x) * 0.028
			for st in [[-0.42, -0.08], [0.08, 0.42]]:
				var a: Vector2 = m + dv * float(st[0]) - qv
				var b: Vector2 = m + dv * float(st[1]) + qv
				_form(_flaeche(_min2(a, b), _max2(a, b)), weiss)
	_stapel_zeichnen()
	# Strassenlaternen am Gehsteig, jedes zweite Feld (Wunsch des Nutzers)
	var hoch := Vector2(0, -KACHEL_H * 0.95)
	for t in _baender.keys():
		if posmod(t.x + t.y, 2) != 0 or _ecke(t).x != -9999:
			continue
		var n2: Vector2i = _band1(t)
		var c2: Vector2 = Vector2(t + n2) + Vector2(0.5, 0.5)
		var fuss: Vector2 = iso(c2 - Vector2(n2) * 1.36)
		var kopf: Vector2 = iso(c2 - Vector2(n2) * 1.12) + hoch
		draw_line(fuss, fuss + hoch, Color(0.22, 0.23, 0.25), 2.6)
		draw_line(fuss + hoch, kopf, Color(0.22, 0.23, 0.25), 2.2)
		draw_circle(kopf + Vector2(0, 1.8), 3.4, Color(0.2, 0.2, 0.22))
		draw_circle(kopf + Vector2(0, 2.2), 2.6, Color(1.0, 0.9, 0.55))
	# Eigene Radwege abseits der Strasse: hellroter Weg mit weissem Rand, so wie im Bild vom Fahrradweg-Netz.
	# Erst alle Raender, dann alle Flaechen: so fliessen Weg und Gebaeude ineinander (Wunsch des Nutzers 23.12.2026)
	var rr := 0.22
	var anschluesse: Array = _rad_anschluesse()   # [[von, nach], ...] in Kachel-Koordinaten
	var stutzen: Dictionary = _rad_stutzen()   # Kachel -> {Richtung: Laenge ab der Mitte}
	for teil in [[rr + 0.035, "radrand"], [rr, "radweg"]]:
		var h: float = teil[0]
		for k in radwege.keys():
			var m := Vector2(k) + Vector2(0.5, 0.5)
			var nach_aussen: Array = VIER.filter(func(n): return radwege.has(k + n) and not (_baender.has(k) and _baender.has(k + n) and _band1(k) == _band1(k + n)))
			if _baender.has(k) and nach_aussen.is_empty() and schraeg_von("radweg", k).is_empty():
				continue
			if not _baender.has(k):
				_fuelle(m - Vector2(h, h), m + Vector2(h, h), teil[1])
			for n in nach_aussen:
				var nv := Vector2(n)
				var quer := Vector2(absf(nv.y), absf(nv.x))
				var p: Vector2 = m - quer * h - nv * h
				var q: Vector2 = m + nv * 0.5 + quer * h
				_fuelle(_min2(p, q), _max2(p, q), teil[1])
			for d in schraeg_von("radweg", k):
				_fuelle_schraeg(m, d, h, teil[1])
			for n in stutzen.get(k, {}):
				var sv := Vector2(n)
				var sq := Vector2(absf(sv.y), absf(sv.x)) * h
				_fuelle(_min2(m - sq, m + sv * stutzen[k][n] + sq), _max2(m - sq, m + sv * stutzen[k][n] + sq), teil[1])
		for st in anschluesse:
			_fuelle(_min2(st[0], st[1]) - Vector2(h, h), _max2(st[0], st[1]) + Vector2(h, h), teil[1])
		_stapel_zeichnen()
		# Unebene Kanten: Gras waechst in den Randstein, einzelne rote Steine stehen darueber
		var kanten: Array = []
		for k in radwege.keys():
			if not _baender.has(k):
				var hier: Dictionary = stutzen.get(k, {})
				var km := Vector2(k) + Vector2(0.5, 0.5)
				kanten.append_array(_rad_kanten(km, VIER.filter(func(n): return radwege.has(k + n) or hier.has(n)), h))
				for n in hier:
					var kq := Vector2(absf(n.y), absf(n.x))
					for s in [-1.0, 1.0]:
						kanten.append([km + Vector2(n) * 0.5 + kq * h * s, km + Vector2(n) * hier[n] + kq * h * s, kq * s])
		for st in anschluesse:
			var lang: Vector2 = (st[1] - st[0]).normalized()
			for s in [-1.0, 1.0]:
				var q2: Vector2 = lang.orthogonal() * s
				kanten.append([st[0] + q2 * h, st[1] + q2 * h, q2])
		for kante in kanten:
			if teil[1] == "radrand":
				_rad_zacken(kante[0], kante[1], -kante[2], "gras", 0.012, 0.034)
				_rad_zacken(kante[0], kante[1], kante[2], "radrand", 0.006, 0.022, 2)
			else:
				_rad_zacken(kante[0], kante[1], kante[2], "radweg", 0.008, 0.028, 3)
		_stapel_zeichnen()

# Eigene Radwege schliessen direkt an Strasse, Weg und Gebaeude an (Wunsch des Nutzers 24.12.2026): das Ende
# geradeaus, sonst zur Seite. Laeuft der Weg an einem Gebaeude vorbei, fuehrt ein Stueck zur Mitte seiner Seite.
func _rad_stutzen() -> Dictionary:
	var haus: Dictionary = {}   # Kachel -> Gebaeude, leere Grundstuecke zaehlen nicht
	for oid in haus_flaechen:
		if leere_plaetze.has(oid):
			continue
		for x in int(haus_flaechen[oid][1]):
			for y in int(haus_flaechen[oid][2]):
				haus[(haus_flaechen[oid][0] as Vector2i) + Vector2i(x, y)] = oid
	var l: Dictionary = {}
	var fertig: Dictionary = {}   # Gebaeude, die schon einen Anschluss haben
	var mitten: Array = []
	for k in radwege.keys():
		if _baender.has(k):
			continue
		var arme: Array = VIER.filter(func(n): return radwege.has(k + n))
		arme.append_array(schraeg_von("radweg", k))
		var ziele: Array = VIER.filter(func(n): return not radwege.has(k + n) and _rad_laenge(k + n, haus) > 0.0)
		if arme.size() >= 2:
			mitten.append([k, ziele])
			continue
		if arme.size() == 1:
			var gerade: Array = ziele.filter(func(n): return n == -arme[0])
			if gerade.is_empty():   # um die Ecke, am liebsten zur Strasse
				gerade = ziele.filter(func(n): return not haus.has(k + n))
			ziele = (ziele if gerade.is_empty() else gerade).slice(0, 1)
		for n in ziele:
			if not l.has(k):
				l[k] = {}
			l[k][n] = _rad_laenge(k + n, haus)
			if haus.has(k + n):
				fertig[haus[k + n]] = true
	for e in mitten:
		for n in e[1]:
			var t: Vector2i = e[0] + n
			if not haus.has(t) or fertig.has(haus[t]):
				continue
			var f: Array = haus_flaechen[haus[t]]
			var stelle: int = (t.y - f[0].y) if n.x != 0 else (t.x - f[0].x)
			if stelle != int(f[2] if n.x != 0 else f[1]) / 2:
				continue
			fertig[haus[t]] = true
			if not l.has(e[0]):
				l[e[0]] = {}
			l[e[0]][n] = _rad_laenge(t, haus)
	return l

# Wie weit reicht der Radweg von seiner Mitte in das Nachbarfeld t? 0 = dort gibt es nichts zum Anschliessen
func _rad_laenge(t: Vector2i, haus: Dictionary) -> float:
	if haus.has(t):
		return 0.65 + float(haus_einzug.get(haus[t], 0.0))   # bis unter das Bild
	if wege.has(t) or orte_kern.get(t, false):
		return 1.0   # bis zur Mitte des Sandwegs, bis unter die Koppel
	if not strassen.has(t) or boden.get(t, "gras") == "wasser" or _ist_autobahn(t):
		return 0.0
	if ist_parkplatz(t):
		return 0.5
	if _modern(t):
		return 0.68 if _rad_hier(t) else 0.74   # bis zum Radweg der Strasse oder bis an die Fahrbahn
	return 1.0 - STRASSE_BREITE / 2.0 + 0.02

# Die Wege im Bild vom Fahrradweg-Netz enden in der Mitte jeder Seite. Von dort geht es zum naechsten
# Radweg oder zur Strasse (bis 3 Felder): erst gerade hinaus, dann das kurze Stueck quer.
func _rad_anschluesse() -> Array:
	var l: Array = []
	for mitte in radweg_orte:
		var halb := 1.0   # das Netz steht auf 2 x 2 Kacheln
		for d in VIER:
			var dv := Vector2(d)
			var quer := Vector2(absf(dv.y), absf(dv.x))
			var rand: Vector2 = mitte + dv * halb
			var ziel := Vector2.INF
			for schritt in 3:
				for seite in [-0.5, 0.5]:
					var z: Vector2 = rand + dv * (schritt + 0.5) + quer * seite
					var t := Vector2i(floori(z.x), floori(z.y))
					if radwege.has(t) or (strassen.has(t) and _modern(t)):
						ziel = z
						break
				if ziel != Vector2.INF:
					break
			if ziel == Vector2.INF:
				continue
			var ecke: Vector2 = rand + dv * (ziel - rand).dot(dv)
			if strassen.has(Vector2i(floori(ziel.x), floori(ziel.y))):
				ecke -= dv * 0.3   # bis an den Radweg der Strasse, nicht quer ueber die Fahrbahn
				l.append([rand - dv * 0.12, ecke])
				continue
			l.append([rand - dv * 0.12, ecke])
			l.append([ecke, ziel])
	return l

func baue_landschaft() -> void:
	land_bereinigen()
	for n in _land_knoten:
		if is_instance_valid(n):
			n.queue_free()
	_land_knoten.clear()
	for l in land:
		_land_knoten.append(_zeige_landschaft(l[0], l[1], l[2]))
	_zeichne_zugaenge()
	if not wanderwege.is_empty():
		wander_zeichnen()

# Schmaler Zugang vom Sandweg zu jedem Einfamilienhaus (liegt unter dem Hausbild, sonst laeuft er ueber Vordach und Waende, 28.12.2026)
func _zeichne_zugaenge() -> void:
	for l in land:
		if not str(l[0]).begins_with("dorf_haus"):
			continue
		var k: Vector2i = l[1]
		for d in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)]:
			if not wege.has(k + d):
				continue
			var v := Vector2(d)
			var quer := Vector2(absf(v.y), absf(v.x)) * 0.09
			var mitte := Vector2(k) + Vector2(0.5, 0.5)
			var innen: float = 0.2 if d.x + d.y > 0 else 0.36   # hinter dem Haus kuerzer
			var a := mitte + v * (1.0 - PFAD_BREITE / 2.0 + 0.02)
			var b := mitte + v * innen
			var ecken := [a - quer, a + quer, b + quer, b - quer]
			var fuss: Vector2 = unten(k, 1) - Vector2(0, KACHEL_H / 2.0 * DORFHAUS_MASS + 0.5)   # direkt vor dem Haus gezeichnet
			var pts := PackedVector2Array()
			var uvs := PackedVector2Array()
			var tex: Texture2D = _texturen.get("pfad")
			for e in ecken:
				pts.append(iso(e) - fuss)
				if tex != null:
					uvs.append(e / TEXTUR_KACHELN * tex.get_size())
			var fl := Polygon2D.new()
			fl.polygon = pts
			if tex != null:
				fl.texture = tex
				fl.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
				fl.uv = uvs
			else:
				fl.color = BODEN_FARBE["pfad"]
			fl.position = fuss
			_ebene.add_child(fl)
			_land_knoten.append(fl)
			break

# Index des Landschaftsobjekts auf dieser Kachel (-1 = keins)
# Haeuser-Bloecke mit Sandwegen (einmal je Karte; aeltere Spielstaende werden umgebaut).
# belegt = Kacheln, auf denen Gebaeude stehen.
func haus_bloecke_anlegen(belegt: Dictionary) -> void:
	if haus_bloecke_fertig:
		return
	haus_bloecke_fertig = true
	# verstreute Haeuser und ihre alten Wege wegraeumen
	for i in range(land.size() - 1, -1, -1):
		if str(land[i][0]).begins_with("dorf_haus"):
			land.remove_at(i)
	for k in wege.keys():
		if (k.x >= 17 and k.y >= 17) or (k.x <= -1 and k.y >= 9 and k.y <= 16):
			wege.erase(k)
	var voll: Dictionary = belegt.duplicate()
	for l in land:
		for x in int(l[2]):
			for y in int(l[2]):
				voll[(l[1] as Vector2i) + Vector2i(x, y)] = true
	for l in LANDSCHAFT:
		if str(l[0]).begins_with("dorf_haus"):
			var k: Vector2i = l[1]
			if not voll.has(k) and not strassen.has(k) and not boden.get(k, "gras") in ["wasser", "sand"]:
				land.append([l[0], k, l[2]])
	for k in HAUS_WEGE:
		if not belegt.has(k) and not strassen.has(k) and boden.get(k, "gras") != "wasser":
			wege[k] = true
	baue_landschaft()
	queue_redraw()
	speichern()

# Wie viele Siedlungshaeuser (Einfamilienhaeuser) stehen auf der Karte?
func anzahl_siedlungshaeuser() -> int:
	var n := 0
	for l in land:
		if str(l[0]).begins_with("dorf_haus"):
			n += 1
	return n

func land_fest(i: int) -> bool:
	return i >= 0 and i < land.size() and str(land[i][0]) in FESTE_OBJEKTE

# Feste Objekte (See, Huegel) gehoeren immer auf die Karte, auch in alten Spielstaenden
func _feste_ergaenzen() -> void:
	for l in LANDSCHAFT:
		if str(l[0]) in FESTE_OBJEKTE and not land.any(func(e): return str(e[0]) == "berg"):   # alte Staedte behalten ihren kleinen Berg (BuildingMap._berg_umzug)
			var da := false
			for e in land:
				if str(e[0]) == str(l[0]):
					da = true
					e[1] = l[1]   # feste Objekte immer an ihrer festen Stelle und in voller Groesse
					e[2] = l[2]
			if not da:
				land.append([l[0], l[1], l[2]])

# Alle Felder, auf denen etwas aus land steht: fuer Schleifen, die viele Felder nachsehen (land_index_bei sucht jedes Mal alles durch)
func land_felder() -> Dictionary:
	var l := {}
	for e in land:
		var g: int = int(e[2])
		for i in g * g:
			l[(e[1] as Vector2i) + Vector2i(i % g, i / g)] = true
	return l

# Streifen vorne am grossen Berg bis zum Fussweg: Der gemalte Fuss liegt darueber, die Stadt baut dort keine Strasse
func am_bergfuss(k: Vector2i) -> bool:
	return Rect2i(Berg.ort.x - 3, Berg.STRASSE + 1, Berg.GROESSE + 4, 4).has_point(k) and land.any(func(l): return str(l[0]) == "gebirge")

func land_index_bei(k: Vector2i) -> int:
	for i in range(land.size() - 1, -1, -1):
		var a: Vector2i = land[i][1]
		var g: int = int(land[i][2])
		if k.x >= a.x and k.y >= a.y and k.x < a.x + g and k.y < a.y + g:
			return i
	return -1

# Wie land_index_bei, aber auch ein Klick auf das Bild oberhalb der Grundflaeche trifft (Container, Baeume sind hoch)
func land_index_nah(k: Vector2i) -> int:
	for d in [Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(2, 2)]:
		var i := land_index_bei(k + d)
		if i >= 0:
			return i
	return -1

# Container, Box, Brunnen oder Teich, deren Bild unter dieser Bildschirmstelle liegt; das vorderste gewinnt (-1 = keins)
# auch_baeume: zum Verschieben und Entfernen zaehlen auch Baeume, Baenke, Felsen usw. (Wunsch des Nutzers 26.12.2026)
func box_unter(stelle: Vector2, kachel: Vector2i, auch_baeume: bool = false) -> int:
	var beste := -1
	var tiefe := -INF
	for i in mini(land.size(), _land_knoten.size()):
		var kiste: bool = str(land[i][0]).begins_with("box_") or str(land[i][0]) in ["brunnen", "teich"]
		if not (kiste or (auch_baeume and int(land[i][2]) < 3 and not land_fest(i))) or not is_instance_valid(_land_knoten[i]) or not _land_knoten[i].visible:
			continue
		var k: Vector2i = land[i][1]
		var n: Node2D = _land_knoten[i]
		var r: Rect2 = _bild_rect(n)
		if n is Sprite2D:   # das Bild selbst (ohne Kinder)
			var t: Transform2D = n.get_global_transform()
			var sr: Rect2 = (n as Sprite2D).get_rect()
			var a: Vector2 = t * sr.position
			var b: Vector2 = t * sr.end
			r = Rect2(a.min(b), (b - a).abs())
		var g: int = int(land[i][2])
		var am_bild: bool = r.size != Vector2.ZERO and r.grow(6.0).has_point(stelle)
		if not kiste and n is Sprite2D:   # Baumbilder haben viel durchsichtigen Rand: nur das Sichtbare zaehlt
			var lokal: Vector2 = n.get_global_transform().affine_inverse() * stelle
			am_bild = (n as Sprite2D).get_rect().has_point(lokal) and (n as Sprite2D).is_pixel_opaque(lokal)
		var drauf: bool = Rect2i(k, Vector2i(g, g)).has_point(kachel) or am_bild
		if drauf and k.x + k.y + g > tiefe:
			tiefe = k.x + k.y + g
			beste = i
	return beste

func land_verschiebe(i: int, k: Vector2i) -> void:
	land[i][1] = k
	baue_landschaft()
	speichern()

func land_loesche(i: int) -> void:
	land.remove_at(i)
	baue_landschaft()
	speichern()

func _bank_ruecken(k: Vector2i) -> void:   # unter oder neben einer Bank hat sich der Weg geaendert
	for d in [Vector2i.ZERO] + VIER:
		var i: int = land_index_bei(k + d)
		if i >= 0 and str(land[i][0]) == "bank":
			baue_landschaft.call_deferred()
			return

func land_neu(id: String, k: Vector2i, g: int) -> void:
	land.append([id, k, g])
	baue_landschaft()
	speichern()

# Ist die Flaeche frei von Strasse, Wasser und Sand? (Auf Sand darf nichts stehen)
var bahn = null   # Bahn.gd: Gleis und alter Bahnhof

# Steht die Flaeche direkt neben einem Gleis? Zwischen Haus und Gleis bleibt immer ein Feld frei, nur der Bahnhof darf heran
# eigene_ok: an selbst gelegte Schienen darf es direkt heran (alles, wo niemand wohnt)
func neben_gleis(k: Vector2i, g: int, tiefe: int = 0, eigene_ok: bool = false) -> bool:
	var t: int = tiefe if tiefe > 0 else g
	if bahn != null and bahn.spalte >= k.x - 1 and bahn.spalte <= k.x + g:
		return true
	if eigene_ok or schienen.is_empty():
		return false
	for x in g:
		if schienen.has(k + Vector2i(x, -1)) or schienen.has(k + Vector2i(x, t)):
			return true
	for y in t:
		if schienen.has(k + Vector2i(-1, y)) or schienen.has(k + Vector2i(g, y)):
			return true
	return false

func flaeche_frei(k: Vector2i, g: int, tiefe: int = 0, eigene_ok: bool = false) -> bool:
	if (g > 1 or tiefe > 1) and neben_gleis(k, g, tiefe, eigene_ok):   # einzelne Felder (Wege, Kisten, Baeume) duerfen heran
		return false
	if bahn != null:   # auf dem Gleis und am Bahnhof wird nicht gebaut
		var f := Rect2i(k, Vector2i(g, tiefe if tiefe > 0 else g))
		if f.intersects(Rect2i(bahn.bahnhof, Vector2i(4, 4))) or f.intersects(Rect2i(bahn.spalte, -RAND, 1, N + 2 * RAND)):
			return false
		if g == 1 and tiefe <= 1 and bahn.im_weg(k):   # zweites Gleis am Bahnhof
			return false
	for x in g:
		for y in (tiefe if tiefe > 0 else g):
			var t := k + Vector2i(x, y)
			if draussen_zu(t) or strassen.has(t) or schienen.has(t) or bach.has(t) or reserviert.has(t) or not gleis_halte.is_empty() and bahnsteig(t) or boden.get(t, "gras") in ["wasser", "sand"]:
				return false
	return true

# Beim Verschieben folgt das Gebaeude (halb durchsichtig) dem Rahmen
func geist(oid: String, ziel: Vector2i, g: int, tiefe: int) -> void:
	var n = _knoten.get(oid)
	if n == null or not haus_flaechen.has(oid):
		return
	var huelle: Node2D = n.get_parent()
	if not n.has_meta("pos0"):
		n.set_meta("pos0", huelle.position)
	var k0: Vector2i = haus_flaechen[oid][0]
	huelle.position = (n.get_meta("pos0") as Vector2) + unten(ziel, g, tiefe) - unten(k0, g, tiefe)
	n.modulate.a = 0.65

func geist_weg(oid: String) -> void:
	var n = _knoten.get(oid)
	if n == null or not n.has_meta("pos0"):
		return
	n.get_parent().position = n.get_meta("pos0")
	n.remove_meta("pos0")
	n.modulate.a = 1.0

# Gelber Rahmen ueber mehrere Kacheln (Planungsmodus)
func markiere_flaeche(k: Vector2i, g: int, ok: bool = true, tiefe: int = 0) -> void:
	if _marker == null:
		return
	_marker.visible = true
	_marker.color = Color(1, 1, 0.3, 0.45) if ok else Color(1, 0.3, 0.3, 0.5)
	_marker.polygon = _flaeche(Vector2(k), Vector2(k) + Vector2(g, tiefe if tiefe > 0 else g))

const Huegel = preload("res://scripts/Huegel.gd")
var planiert: Dictionary = {}   # hier arbeitet der Bagger: gezeichneter Huegel, der flacher wird (Gelaende.gd)

func _zeige_landschaft(id: String, kachel: Vector2i, groesse: int) -> Node2D:
	var pfad: String = LANDSCHAFT_PFAD % id
	var knoten: Node2D
	if id in ["huegel", "steine"] and not planiert.has(kachel) and ResourceLoader.exists(LANDSCHAFT_PFAD % ("%s_%d" % [id, groesse])):
		knoten = _sprite(load(LANDSCHAFT_PFAD % ("%s_%d" % [id, groesse])), groesse)
	elif id in ["huegel", "steine"]:   # Huegel.gd zeichnet sie
		knoten = Node2D.new()
		var h: Node2D = Huegel.new(self, kachel, groesse, id == "steine")
		h.material = material
		h.self_modulate = self_modulate
		h.natur.material = _baum_mat
		knoten.add_child(h)
	elif ResourceLoader.exists(pfad):
		knoten = _sprite(load(pfad), groesse)
		if EntenWege.WEGE.has(id):
			_enten_dran.call_deferred(knoten, id)   # erst, wenn Groesse und Lage feststehen
	else:
		knoten = _natur(id, groesse)
	knoten.position = unten(kachel, groesse)
	if id.begins_with("dorf_haus"):   # Einfamilienhaeuser sind etwa 2x1 Kacheln gross
		knoten.scale *= DORFHAUS_MASS
	if id.begins_with("box_"):   # Container und Boxen sind klein: um die Kachelmitte verkleinern
		knoten.scale *= BOX_MASS
		knoten.position.y -= groesse * KACHEL_H / 2.0 * (1.0 - BOX_MASS)
		knoten.set_meta("klein", true)
	if MOEBEL_MASS.has(id):   # so gross, dass ein Mensch darauf sitzen kann
		knoten.scale *= MOEBEL_MASS[id]
		knoten.position.y -= groesse * KACHEL_H / 2.0 * (1.0 - MOEBEL_MASS[id])
		if id == "bank" and wege.has(kachel):
			_bank_an_weg(knoten, kachel)
	# Natur mit Wiese wird bei Smog grau und welk (wie die Baeume), Blumen auch: am Anfang blass,
	# mit sauberer Luft bunt (Wunsch des Nutzers 25.12.2026)
	if id.begins_with("baum") or id.begins_with("beet") or id in ["blumenkuebel", "wald", "berg", "gebirge", "hochalm", "badesee", "felsen", "teich", "bank", "liege", "gartentisch"] or id in ["huegel", "steine"] and knoten is Sprite2D:
		_als_baum(knoten, _blumen_mat if id.begins_with("beet") or id == "blumenkuebel" else _berg_mat if id in ["gebirge", "hochalm", "badesee", "huegel", "steine"] else _baum_mat)
	_sortier_hoch(knoten, groesse * KACHEL_H / 2.0 * (DORFHAUS_MASS if id.begins_with("dorf_haus") else BOX_MASS if id.begins_with("box_") else float(MOEBEL_MASS.get(id, 1.0))))
	_ebene.add_child(knoten)
	if id in ["gebirge", "hochalm"]:
		_bergbilder[id] = knoten
	if id == "gebirge":
		berg_oben()
	elif id == "hochalm":
		hochalm_oben()
	elif id == "badesee" and badesee == null:
		badesee = Badesee.new()
		badesee.richte_ein(self, kachel)
		_ebene.add_child(badesee)
	return knoten

# Eine Bank auf einem Fussweg (Sand oder Asphalt, Wunsch des Nutzers 1.1.2027) steht hinten am Rand und schaut auf den Weg, in der Mitte geht man vorbei
func _bank_an_weg(n: Node2D, k: Vector2i) -> void:
	var laeuft := func(d: Vector2i) -> bool: return [k + d, k - d].any(func(t): return wege.has(t) or strassen.has(t) or zufahrten.has(t))
	var quer: bool = laeuft.call(Vector2i(1, 0)) and not laeuft.call(Vector2i(0, 1))
	if quer and n is Sprite2D:
		n.flip_h = true
	n.position += iso(Vector2(0.0, -0.3) if quer else Vector2(-0.3, 0.0)) - iso(Vector2.ZERO)

const DORFHAUS_MASS := 1.8   # Einfamilienhaus im Vergleich zu einer Kachel
const MOEBEL_MASS := {"bank": 0.38, "liege": 0.42, "gartentisch": 0.5}   # im Vergleich zur Kachel (Menschen sind 36 Pixel hoch)
const BOX_MASS := 0.65   # Groesse der Container und Boxen im Vergleich zur Kachel

const KLOTZ_FARBE := {
	"industrie": Color(0.62, 0.38, 0.30), "wohn": Color(0.78, 0.66, 0.52), "denkmal": Color(0.66, 0.64, 0.60),
	"laden": Color(0.86, 0.72, 0.40), "umgebaut": Color(0.48, 0.70, 0.45), "baustelle": Color(0.85, 0.70, 0.30),
}

# Platzhalter-Gebaeude: einfacher isometrischer Klotz mit Dach und Namen
func _klotz(groesse: int, art: String, name_text: String) -> Node2D:
	var n := Node2D.new()
	var g := float(groesse)
	var b := g * KACHEL_B / 2.0 * 0.72   # halbe Breite der Grundflaeche
	var h := g * KACHEL_H / 2.0 * 0.72   # halbe Hoehe der Grundflaeche
	var hoch := g * KACHEL_B * 0.32
	var mitte := Vector2(0, -g * KACHEL_H / 2.0)
	var farbe: Color = KLOTZ_FARBE.get(art, Color(0.55, 0.72, 0.55))
	var links := mitte + Vector2(-b, 0)
	var vorn := mitte + Vector2(0, h)
	var rechts := mitte + Vector2(b, 0)
	var hinten := mitte + Vector2(0, -h)
	var auf := Vector2(0, -hoch)
	_poly(n, [links, vorn, vorn + auf, links + auf], farbe.darkened(0.25))
	_poly(n, [vorn, rechts, rechts + auf, vorn + auf], farbe.darkened(0.08))
	_poly(n, [links + auf, vorn + auf, rechts + auf, hinten + auf], farbe.lightened(0.15))
	var l := Label.new()
	l.text = name_text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", int(18 + 4 * g))
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", 8)
	l.size = Vector2(b * 2.4, 40)
	l.position = mitte + auf + Vector2(-b * 1.2, -h - 46)
	n.add_child(l)
	return n

# Einfacher Holzsteg auf Pfosten mit Kartenhaeuschen. Unten rechts ist das Ufer, oben links legen die Boote an.
func _steg(g: int) -> Node2D:
	var n := Node2D.new()
	var p := func(x: float, y: float, z: float) -> Vector2: return iso(Vector2(x, y)) - iso(Vector2(g, g)) - Vector2(0, z)
	var holz := Color(0.66, 0.48, 0.30)
	for q in [Vector2(0.1, g - 0.1), Vector2(g / 2.0, g - 0.1), Vector2(g - 0.1, g - 0.1), Vector2(g - 0.1, 0.1)]:
		_poly(n, [p.call(q.x - 0.05, q.y, 0.0), p.call(q.x + 0.05, q.y, 0.0), p.call(q.x + 0.05, q.y, 12.0), p.call(q.x - 0.05, q.y, 12.0)], holz.darkened(0.5))
	_poly(n, [p.call(0, g, 6.0), p.call(g, g, 6.0), p.call(g, g, 12.0), p.call(0, g, 12.0)], holz.darkened(0.3))
	_poly(n, [p.call(g, g, 6.0), p.call(g, 0, 6.0), p.call(g, 0, 12.0), p.call(g, g, 12.0)], holz.darkened(0.4))
	for i in g * 6:   # Bretter
		var y0: float = i / 6.0
		_poly(n, [p.call(0, y0, 12.0), p.call(g, y0, 12.0), p.call(g, y0 + 1 / 6.0, 12.0), p.call(0, y0 + 1 / 6.0, 12.0)], holz.lightened(0.06 if i % 2 == 0 else 0.0))
	for i in 3:   # Poller zum Festmachen
		var y1: float = 0.3 + i * (g - 0.6) / 2.0
		_poly(n, [p.call(0.06, y1, 12.0), p.call(0.16, y1, 12.0), p.call(0.16, y1, 26.0), p.call(0.06, y1, 26.0)], Color(0.3, 0.2, 0.14))
	var h0 := Vector2(g - 0.95, 0.25)   # Kartenhaeuschen
	var h1 := h0 + Vector2(0.7, 0.7)
	_poly(n, [p.call(h0.x, h1.y, 12.0), p.call(h1.x, h1.y, 12.0), p.call(h1.x, h1.y, 52.0), p.call(h0.x, h1.y, 52.0)], Color(0.93, 0.87, 0.72))
	_poly(n, [p.call(h1.x, h1.y, 12.0), p.call(h1.x, h0.y, 12.0), p.call(h1.x, h0.y, 52.0), p.call(h1.x, h1.y, 52.0)], Color(0.80, 0.72, 0.56))
	_poly(n, [p.call(h0.x + 0.15, h1.y, 26.0), p.call(h1.x - 0.15, h1.y, 26.0), p.call(h1.x - 0.15, h1.y, 44.0), p.call(h0.x + 0.15, h1.y, 44.0)], Color(0.35, 0.55, 0.7))
	var first: Vector2 = p.call((h0.x + h1.x) / 2.0, (h0.y + h1.y) / 2.0, 80.0)
	_poly(n, [p.call(h0.x - 0.1, h1.y + 0.1, 50.0), p.call(h1.x + 0.1, h1.y + 0.1, 50.0), first], Color(0.30, 0.58, 0.34))
	_poly(n, [p.call(h1.x + 0.1, h1.y + 0.1, 50.0), p.call(h1.x + 0.1, h0.y - 0.1, 50.0), first], Color(0.22, 0.46, 0.27))
	return n

# Freier Bauplatz: Erdflaeche mit Schild
func _bauplatz(groesse: int, tiefe: int, name_text: String) -> Node2D:
	# Nur leicht angedeutet: zarte Flaeche mit Rand. Das Verkaufsschild erscheint beim Darueberfahren.
	var n := Node2D.new()
	var gx := Vector2(KACHEL_B, KACHEL_H) / 2.0 * groesse    # Kante in x-Richtung
	var gy := Vector2(-KACHEL_B, KACHEL_H) / 2.0 * tiefe     # Kante in y-Richtung
	var mitte := -(gx + gy) / 2.0
	var pkt := [-gx, Vector2.ZERO, -gy, -(gx + gy)]
	var grund := Node2D.new()
	grund.draw.connect(func():
		var st = StrichScript.new()
		st.flaeche(PackedVector2Array(pkt), Color(0.55, 0.42, 0.28, 0.14))
		st.zug(PackedVector2Array(pkt + [pkt[0]]), Color(0.95, 0.9, 0.7, 0.35), 2.0, false)
		st.zeichne(grund))
	n.add_child(grund)
	var schild := Node2D.new()
	schild.modulate = Color(1, 1, 1, 0)
	schild.position = mitte
	n.add_child(schild)
	n.set_meta("schild", schild)
	_poly(schild, [Vector2(-3, 0), Vector2(3, 0), Vector2(3, -56), Vector2(-3, -56)], Color(0.36, 0.25, 0.15))
	_poly(schild, [Vector2(-62, -112), Vector2(62, -112), Vector2(62, -54), Vector2(-62, -54)], Color(0.3, 0.2, 0.12))
	_poly(schild, [Vector2(-58, -108), Vector2(58, -108), Vector2(58, -58), Vector2(-58, -58)], Color(0.95, 0.9, 0.74))
	_poly(schild, [Vector2(-58, -108), Vector2(58, -108), Vector2(58, -90), Vector2(-58, -90)], Color(0.75, 0.2, 0.15))
	var kopf := Label.new()
	kopf.text = "ZU VERKAUFEN"
	kopf.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kopf.add_theme_font_size_override("font_size", 12)
	kopf.add_theme_color_override("font_color", Color(1, 1, 1))
	kopf.size = Vector2(116, 18)
	kopf.position = Vector2(-58, -109)
	schild.add_child(kopf)
	var l := Label.new()
	l.text = name_text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", Color(0.25, 0.15, 0.08))
	l.size = Vector2(112, 34)
	l.position = Vector2(-56, -90)
	schild.add_child(l)
	return n

# Kleine Tafel "Zu verkaufen" vorne auf jedem Grundstueck, das man kaufen kann (Wunsch des Nutzers 22.12.2026)
# Vor jedem Verkaufsladen steht eine Werbetafel, was es dort gibt (Wunsch des Nutzers 2.1.2027)
const WERBUNG := {
	"radladen": ["FAHRRÄDER", "und Zubehör", Color(0.18, 0.55, 0.32)],
	"autohaus": ["AUTOS", "und Zubehör", Color(0.16, 0.38, 0.68)],
	"verkaufsladen": ["ERFINDUNGEN", "aus Max' Lager", Color(0.75, 0.42, 0.1)],
}

func _werbetafel(kn: Node2D, id: String, g: int, tf: int) -> void:
	var w: Array = WERBUNG[id]
	var gx := Vector2(KACHEL_B, KACHEL_H) / 2.0 * g
	var gy := Vector2(-KACHEL_B, KACHEL_H) / 2.0 * tf
	var t := Node2D.new()
	t.position = -(gx + gy) * 0.1 + Vector2(-gx.x * 0.3, -2)   # vorne links neben dem Eingang
	t.z_index = 1   # vor Baeumen und Hecken, sonst sieht man sie nicht
	for x in [-46.0, 46.0]:
		_poly(t, [Vector2(x - 2, 0), Vector2(x + 2, 0), Vector2(x + 2, -24), Vector2(x - 2, -24)], Color(0.3, 0.3, 0.32))
	_poly(t, [Vector2(-68, -72), Vector2(68, -72), Vector2(68, -20), Vector2(-68, -20)], Color(0.2, 0.15, 0.1))
	_poly(t, [Vector2(-66, -70), Vector2(66, -70), Vector2(66, -22), Vector2(-66, -22)], Color(0.98, 0.95, 0.85))
	_poly(t, [Vector2(-66, -70), Vector2(66, -70), Vector2(66, -44), Vector2(-66, -44)], w[2])
	for z in [[w[0], -68.0, 16, Color.WHITE], [w[1], -43.0, 14, Color(0.22, 0.16, 0.1)]]:
		var l := Label.new()
		l.text = z[0]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_size_override("font_size", int(z[2]) * 3)   # gross gesetzt und klein gezeichnet, sonst unscharf
		l.clip_text = true
		l.add_theme_color_override("font_color", z[3])
		l.size = Vector2(396, 66)
		l.scale = Vector2(1, 1) / 3.0
		l.position = Vector2(-66, float(z[1]))
		t.add_child(l)
	kn.add_child(t)

func setze_verkauf(oid: String, an: bool, zweck: String = "") -> void:
	var kn = _knoten.get(oid)
	if kn == null or not is_instance_valid(kn):
		return
	var alt = kn.get_meta("tafel") if kn.has_meta("tafel") else null
	if alt != null and is_instance_valid(alt):
		if an:
			return
		alt.queue_free()
		kn.remove_meta("tafel")
		return
	if not an or not haus_flaechen.has(oid):
		return
	var g: int = haus_flaechen[oid][1]
	var tf: int = haus_flaechen[oid][2]
	var gx := Vector2(KACHEL_B, KACHEL_H) / 2.0 * g
	var gy := Vector2(-KACHEL_B, KACHEL_H) / 2.0 * tf
	var t := Node2D.new()
	t.position = -(gx + gy) * 0.22 + Vector2(0, -2)   # vorne, nahe der unteren Ecke
	t.z_index = 0   # mit dem Grundstueck sortiert: Haeuser davor verdecken die Tafel (sonst steht sie auf dem Dach)
	t.scale = Vector2(0.9, 0.9)   # kleiner (Wunsch des Nutzers 22.12.2026, vorher 1.5)
	_poly(t, [Vector2(-1.5, 0), Vector2(1.5, 0), Vector2(1.5, -22), Vector2(-1.5, -22)], Color(0.36, 0.25, 0.15))
	_poly(t, [Vector2(-21, -40), Vector2(21, -40), Vector2(21, -18), Vector2(-21, -18)], Color(0.3, 0.2, 0.12))
	_poly(t, [Vector2(-19, -38), Vector2(19, -38), Vector2(19, -20), Vector2(-19, -20)], Color(0.97, 0.94, 0.82))
	_poly(t, [Vector2(-19, -38), Vector2(19, -38), Vector2(19, -31), Vector2(-19, -31)], {"wohn": Color(0.2, 0.55, 0.25), "industrie": Color(0.2, 0.4, 0.7), "bahn": Color(0.9, 0.6, 0.1), "antrag": Color(0.55, 0.3, 0.65)}.get(zweck, Color(0.78, 0.2, 0.15)))
	var l := Label.new()
	l.text = {"wohn": "WOHNBAU", "industrie": "INDUSTRIE", "bahn": "BAHNGRUND", "antrag": "RESERVIERT"}.get(zweck, "ZU VERKAUFEN")
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 14)   # gross gesetzt und klein gezeichnet, sonst bleibt die Schrift leer; 14 passt auf die Tafel
	l.clip_text = true
	l.add_theme_color_override("font_color", Color(0.3, 0.12, 0.08))
	l.size = Vector2(114, 26)
	l.scale = Vector2(1, 1) / 3.0
	l.position = Vector2(-19, -30)
	t.add_child(l)
	kn.add_child(t)
	kn.set_meta("tafel", t)

# Verkaufsschild eines Bauplatzes ein-/ausblenden (Maus darueber)
func plot_hover(oid: String, an: bool) -> void:
	var kn = _knoten.get(oid)
	if kn == null or not kn.has_meta("schild"):
		return
	var sc: Node2D = kn.get_meta("schild")
	var tw := create_tween()
	tw.tween_property(sc, "modulate:a", 1.0 if an else 0.0, 0.15)

func _poly(n: Node2D, punkte: Array, farbe: Color) -> void:
	var p := Polygon2D.new()
	p.polygon = PackedVector2Array(punkte)
	p.color = farbe
	n.add_child(p)

# Einfache Formen, solange es kein Landschaftsbild gibt
func _natur(id: String, groesse: int) -> Node2D:
	var n := Node2D.new()
	var h := groesse * KACHEL_H / 2.0
	var b := groesse * KACHEL_B / 2.0
	match id:
		"berg":
			_poly(n, [Vector2(-b * 0.9, -h), Vector2(0, -h - b * 0.9), Vector2(b * 0.9, -h)], Color(0.52, 0.5, 0.48))
			_poly(n, [Vector2(-b * 0.22, -h - b * 0.68), Vector2(0, -h - b * 0.9), Vector2(b * 0.22, -h - b * 0.68)], Color(0.95, 0.95, 0.97))
		"felsen":
			_poly(n, [Vector2(-b * 0.5, -h), Vector2(-b * 0.2, -h - b * 0.45), Vector2(b * 0.3, -h - b * 0.35), Vector2(b * 0.5, -h)], Color(0.58, 0.58, 0.56))
		"bank":   # Platzhalter: Holzbank mit Lehne
			_poly(n, [Vector2(-16, -h), Vector2(0, -h + 8), Vector2(16, -h), Vector2(0, -h - 8)], Color(0.45, 0.32, 0.2))
			_poly(n, [Vector2(-16, -h - 9), Vector2(0, -h - 1), Vector2(16, -h - 9), Vector2(0, -h - 17)], Color(0.6, 0.42, 0.25))
			_poly(n, [Vector2(-16, -h - 9), Vector2(0, -h - 17), Vector2(0, -h - 27), Vector2(-16, -h - 19)], Color(0.52, 0.36, 0.22))
		"liege":   # Platzhalter: Sonnenliege
			_poly(n, [Vector2(-18, -h), Vector2(0, -h + 8), Vector2(18, -h), Vector2(0, -h - 8)], Color(0.92, 0.9, 0.82))
			_poly(n, [Vector2(-14, -h - 4), Vector2(0, -h + 3), Vector2(14, -h - 4), Vector2(0, -h - 11)], Color(0.35, 0.6, 0.75))
		"gartentisch":   # Platzhalter: runder Tisch, Sessel und Schirm
			_poly(n, [Vector2(-6, -h), Vector2(6, -h), Vector2(6, -h - 16), Vector2(-6, -h - 16)], Color(0.55, 0.4, 0.25))
			_poly(n, [Vector2(-16, -h - 16), Vector2(0, -h - 9), Vector2(16, -h - 16), Vector2(0, -h - 23)], Color(0.7, 0.55, 0.35))
			_poly(n, [Vector2(-20, -h - 36), Vector2(0, -h - 52), Vector2(20, -h - 36)], Color(0.85, 0.3, 0.25))
		"baum_nadel":
			_poly(n, [Vector2(-3, -h), Vector2(3, -h), Vector2(3, -h - 14), Vector2(-3, -h - 14)], Color(0.4, 0.28, 0.18))
			_poly(n, [Vector2(-b * 0.28, -h - 10), Vector2(0, -h - b * 1.1), Vector2(b * 0.28, -h - 10)], Color(0.18, 0.40, 0.25))
		"box_kompostbox", "box_windpumpe", "box_recyclingpapier", "box_algenduenger":
			# Platzhalter: kleine Holzkiste mit Deckel
			_poly(n, [Vector2(-18, -h), Vector2(0, -h + 9), Vector2(18, -h), Vector2(0, -h - 9)], Color(0.45, 0.32, 0.2))
			_poly(n, [Vector2(-18, -h), Vector2(0, -h + 9), Vector2(0, -h - 12), Vector2(-18, -h - 21)], Color(0.55, 0.4, 0.25))
			_poly(n, [Vector2(0, -h + 9), Vector2(18, -h), Vector2(18, -h - 21), Vector2(0, -h - 12)], Color(0.5, 0.36, 0.22))
			_poly(n, [Vector2(-18, -h - 21), Vector2(0, -h - 12), Vector2(18, -h - 21), Vector2(0, -h - 30)], Color(0.35, 0.55, 0.3))
		"teich", "see":
			var fak: float = 0.7 if id == "teich" else 0.92
			_poly(n, [Vector2(-b * fak, -h), Vector2(0, -h + h * fak), Vector2(b * fak, -h), Vector2(0, -h - h * fak)], BODEN_FARBE["wasser"])
		"bauernhof_felder":
			var bf := Vector2(-b * 0.95, -h)
			_poly(n, [Vector2(-b * 0.95, -h), Vector2(0, -h + h * 0.95), Vector2(b * 0.95, -h), Vector2(0, -h - h * 0.95)], Color(0.62, 0.52, 0.30))
			for i in 4:
				var f0: float = -0.8 + i * 0.4
				_poly(n, [Vector2(f0 * b, -h - h * 0.5 + f0 * h * 0.5), Vector2((f0 + 0.3) * b, -h - h * 0.5 + (f0 + 0.3) * h * 0.5 + h * 0.35), Vector2((f0 + 0.3) * b + b * 0.3, -h - h * 0.5 + (f0 + 0.3) * h * 0.5), Vector2(f0 * b + b * 0.3, -h - h * 0.5 + f0 * h * 0.5 - h * 0.35)], Color(0.45, 0.62, 0.30))
			_poly(n, [bf + Vector2(10, -8), bf + Vector2(60, -8), bf + Vector2(60, -40), bf + Vector2(10, -40)], Color(0.72, 0.30, 0.22))
		"huegel_wald":
			_poly(n, [Vector2(-b * 0.9, -h), Vector2(0, -h - b * 0.7), Vector2(b * 0.9, -h)], Color(0.38, 0.55, 0.3))
			for i in 6:
				var pm := Vector2(-b * 0.5 + i * b * 0.2, -h - b * (0.12 + 0.2 * (i % 3)))
				_poly(n, [pm + Vector2(-10, 0), pm + Vector2(0, -24), pm + Vector2(10, 0)], Color(0.18, 0.40, 0.25))
		"brunnen":
			_poly(n, [Vector2(-b * 0.5, -h), Vector2(0, -h + h * 0.5), Vector2(b * 0.5, -h), Vector2(0, -h - h * 0.5)], Color(0.6, 0.6, 0.62))
			_poly(n, [Vector2(-b * 0.35, -h), Vector2(0, -h + h * 0.35), Vector2(b * 0.35, -h), Vector2(0, -h - h * 0.35)], BODEN_FARBE["wasser"])
		"dorf_haus":
			_poly(n, [Vector2(-b * 0.45, -h + 6), Vector2(b * 0.45, -h + 6), Vector2(b * 0.45, -h - 30), Vector2(-b * 0.45, -h - 30)], Color(0.85, 0.8, 0.7))
			_poly(n, [Vector2(-b * 0.55, -h - 30), Vector2(0, -h - 62), Vector2(b * 0.55, -h - 30)], Color(0.7, 0.3, 0.22))
		_:
			var stamm := 14.0 if id != "wald" else 0.0
			if stamm > 0.0:
				_poly(n, [Vector2(-4, -h), Vector2(4, -h), Vector2(4, -h - stamm), Vector2(-4, -h - stamm)], Color(0.4, 0.28, 0.18))
			var anzahl := 1 if id != "wald" else 5
			for i in anzahl:
				var versatz := Vector2.ZERO if anzahl == 1 else Vector2.from_angle(TAU * i / anzahl) * Vector2(b * 0.4, h * 0.4)
				var pkt := PackedVector2Array()
				var mitte := Vector2(0, -h - stamm - b * 0.3) + versatz
				var radius := b * (0.36 if id != "wald" else 0.3)
				for j in 14:
					pkt.append(mitte + Vector2.from_angle(TAU * j / 14.0) * radius)
				var p := Polygon2D.new()
				p.polygon = pkt
				p.color = Color(0.22, 0.46, 0.24).lightened(0.05 * i)
				n.add_child(p)
	return n
