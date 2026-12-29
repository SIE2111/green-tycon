extends RefCounted
# Erzeugt von tools/tier_gang.py, nicht von Hand aendern.
# Name -> [Feld breit, Feld hoch, Rand links und rechts, Weg je Schritt], Rand und Weg als Anteil der Tierbreite
const MASSE := {
	"reh_2": [212, 136, 0.1235, 0.3541],
	"fuchs_2": [193, 99, 0.1226, 0.2190],
	"igel_2": [167, 90, 0.1185, 0.1452],
	"schaf": [250, 180, 0.1250, 0.2830],
	"lamm": [249, 204, 0.1235, 0.4086],
	"kuh_schwarz": [250, 164, 0.1250, 0.2803],
	"kuh_braun": [250, 163, 0.1250, 0.2762],
	"kalb": [250, 177, 0.1250, 0.3691],
	"pferd": [249, 202, 0.1225, 0.4233],
	"ziege": [250, 212, 0.1245, 0.3427],
	"schwein": [250, 148, 0.1250, 0.1695],
	"huhn": [250, 212, 0.1240, 0.2661],
	"hahn": [249, 239, 0.1215, 0.2780],
}
