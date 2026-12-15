# Wirtschaft: was Max verdient und was Dinge kosten

## Einnahmen pro Jahr (Rechnung für einen fleißigen Spieler)
- Nebenjob in der Werkstatt: 1.500 €
- Erfindungen: Die Fabrik zahlt 10-15 % vom Umsatz. Sie baut 100 Stück im Jahr, von Dingen über 300 € weniger (je teurer, desto weniger, siehe `_license_revenue`). Beispiele bei 10 %: Taschenlampe (40 €) 400 €, Windrad (220 €) 2.200 €, Staubfang-Filter (4.000 €) etwa 11.000 € im Jahr.
- Eigenbau: 10 Stück im Jahr zum Verkaufspreis. Werkstatt (Meister Hans): 150 Stück zu 40 % (nur Handgemachtes).
- Eigene Gebäude: Betrag aus `INCOME` je Typ (zum Beispiel Recyclinghof 500 €).
- Erfindungen verkaufen sich nur **10 Jahre** (Preis unter 100 €), **12 Jahre** (unter 300 €) oder **15 Jahre** (darüber). Danach gibt es kein Geld mehr, Max muss etwas Neues erfinden. Einmal-Verkäufe der Rechte sind davon nicht betroffen.

Rechenergebnis von früher, noch mit 500 Stück je Lizenz (Max erfindet alle kleinen Erfindungen so früh wie möglich, 2 h pro Tag):

| Jahr | gleichzeitig aktive Erfindungen | Einnahmen pro Jahr (ohne Gebäude) |
|------|------|------|
| 1980 | 0 | ca. 1.500 € |
| 1985 | 8 | ca. 20.000 € |
| 1990 | 10 | ca. 31.000 € |
| 2000 | 3 | ca. 14.000 € |
| 2010 | 7 | ca. 30.000 € |
| 2020 | 7 | ca. 58.000 € |
| 2030 | 2 | ca. 32.000 € |

## Preise (neu)
- Startgeld: 15.000 € (1.000 € Grundkapital plus 14.000 € Startbonus).
- Grundstücke und Gebäude: Uni 25.000, Gewerbehalle 30.000, Alte Fabrik 40.000, Kohlekraftwerk 90.000, Altstadt West 18.000, Altstadt Ost 22.000, Brachland 8.000, übrige Bauplätze 12.000-15.000, Kohle-Lagerplatz 35.000. Neue Bauplätze im Planungsmodus: 4.500 € je Kachel-Reihe (1x1 = 4.500, 2x2 = 9.000 ...).
- Neubauten (CO2-Anlagen): Preis wie bisher mal 3 (bis 1999), mal 2,5 (2000-2019), mal 1,8 (ab 2020), gerundet. Ein Neubau kostet damit etwa ein Jahreseinkommen der jeweiligen Zeit.
- Modernisieren 30 %, Umbauen 50 %, Abreißen 10 % vom Preis. Das steigt also mit.

## Spielzeit
1 Spieljahr = 6 Minuten echte Zeit (YEAR_SECONDS 360), 1 Dekade = 1 Stunde, 1980 bis 2040 = 6 Stunden. Die Wirtschaft rechnet pro Spieljahr, sie bleibt gleich. „Jahr überspringen“ spult ein Jahr vor.

Zeiten (ZEIT_FAKTOR 0.25): Uni-Kurs 3 Monate, Praktikum 3 Monate je altes Jahr, Erfindungen ein Viertel der Stunden, Bauzeit 1-2 Jahre.

Jede Dekade soll man alle 20 Erfindungen und alle 12 Bauwerke schaffen: Forschung ab 2020 nur 15 %, ab 2030 12 % der alten Stunden, Forschungsanteil 25 % des Tages (2,5 h). Bauwerke je Dekade ca. 175k/250k/200k/300k/400k/400k EUR.

## Erfindung -> Abnehmer -> Bauwerk / Aufsteller
- Eine Erfindung wird nicht von selbst gebaut. Sie braucht einen **Abnehmer**, der damit etwas anfängt: Fabrik-Lizenz (große Produkte), Werkstatt-Vertrag (Kleinerfindungen) oder verkaufte Rechte.
- Erst danach gibt es das passende **Bauwerk** (Tabelle `BAU_BRAUCHT` in BuildingMap.gd, z. B. Windrad braucht die Erfindung "Windräder" mit Abnehmer).
- Kleinerfindungen mit Werkstatt-Vertrag (Komposter-Boxen, Windpumpen, Papier-Sets, Algendünger) kann Max in der Stadt **aufstellen** (Bauen-Reiter "Aufstellen"): Kosten 3 Stückpreise, Miete 40 % vom Stückpreis pro Monat, höchstens 10 je Sorte.
