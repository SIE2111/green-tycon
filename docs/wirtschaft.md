# Wirtschaft: was Max verdient und was Dinge kosten

## Einnahmen
**Alles Laufende wird jeden Monat gebucht** (`_monatsabrechnung`), am Jahresende kommt nichts extra. Im Spiel steht überall „jeden Monat“ oder „einmalig“. Einmalig sind: Rechte, Filter, Kundenaufträge, Import und Export, Fabrikarbeit, Belohnungen.
- **Jedes Jahrzehnt deutlich mehr Gewinn** (16.12.2026): Alle Einnahmen aus Verkauf, Aufträgen, Miete, Lizenzen, Werkstatt, Handel, Filtern und Fabrikarbeit mal `gewinn_faktor()`: 1980 ×1, 1990 ×2,5, 2000 ×4, 2010 ×6, 2020 ×8, ab 2030 ×10. Kosten bleiben. Die Beträge unten sind die von 1980; der Probelauf weiter unten ist von davor.
- Nebenjob in der Werkstatt: 800 € im Monat, ab 1990 bringt Max' Firma 1.600 € (wächst mit: 2000 2.560 €, 2030 6.400 €)
- Erfindungen: Die Fabrik zahlt 10-15 % vom Umsatz. Sie baut 100 Stück im Jahr (seit 23.12.2026, vorher 200), von Dingen über 300 € weniger (je teurer, desto weniger, siehe `_license_revenue`). Beispiel bei 10 %: Taschenlampe (40 €) etwa 67 € im Monat.
- Eigenbau: 10 Stück im Jahr zum Verkaufspreis, über 100 € weniger (`_eigenbau`). Werkstatt (Meister Hans): 150 Stück zu 40 % (nur Handgemachtes).
- Eigene Gebäude: `INCOME` je Typ und Jahr, davon jeden Monat ein Zwölftel (Recyclinghof 165 €, Bauernmarkt-Halle 280 € im Monat), mal Wurzel aus Einwohner/5.000 (`umsatz_faktor`), jede Ausbaustufe bringt die Hälfte dazu (`stufen_faktor`). Am 15.12.2026 auf das Vierfache angehoben, höchstens 24 % vom Baupreis im Jahr: Die meisten Neubauten haben sich nach 4 bis 8 Jahren bezahlt gemacht, vorher nach 20 bis 30.
- Alte Werke: 8 % vom Kaufpreis im Jahr, umgebaut 12 % (`WERK_ERTRAG`), dazu der Verkauf ihrer Ware (`_ware`).
- Wohnhäuser bringen Miete je Bewohner und Monat (nach Reparaturen und Heizung): alte Wohnblöcke 0,80 €, umgebaute 1,60 €. Ein Arbeiter-Wohnblock mit 350 Leuten bringt also 280 € im Monat, umgebaut 560 €.
- Max' Studentenbude gehört der Stadt: 150 € Miete im Monat, sie steckt in den 700 € Lebenshaltung.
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

## Knapp gerechnet (17.12.2026)
Ersetzt die Faktoren oben: Einnahmen 1980 ×1, ab 1990 ×1,3. Dafür kosten Neubauten je nach Jahrzehnt ihrer Erfindung mehr (`DEKADE_PREIS`): 1980 und 1990 ×1, 2000 ×6, 2010 ×6,5, 2020 ×9, 2030 ×10,5.

Simulation (Monat für Monat, immer das Gebäude, das sich am schnellsten lohnt, bis das Bauwerke-Ziel erreicht ist): Jedes Jahrzehnt ab 1990 ist kurz vor Schluss geschafft (Monat 104 bis 108 von 120). Gewinn im Monat am Ende: etwa 21.000 € (1990er), 30.000, 44.000, 62.000, 81.000 € (2030er). Vereinfacht: pauschale Grundstücks-, Erfindungs- und Werkzeugkosten, kein Verkauf, keine Verlängerung. Die 1980er sind unverändert und nicht belastbar simuliert. Nicht von Hand durchgespielt.

**Nachtrag (17.12.2026):** Die Admin-Simulation der 1990er hatte am Ende 2,2 Millionen € übrig. Darum kosten Neubauten aus den 1990ern jetzt **5-mal** so viel (`DEKADE_PREIS`). Wohnhäuser sind davon ausgenommen (sie haben schon `WOHN_AUFSCHLAG`). Neuer Lauf: am Ende etwa 150.000 €, am knappsten 2.000 €, 2 von 120 Monaten ging wegen Geld nichts voran, alle Ziele ohne Verlängerung geschafft. Die Jahrzehnte ab 2000 sind noch nicht so geprüft. Bericht: `docs/simulation_dekade2.txt`.

## Preise (neu)
- Startgeld: 10.000 € (seit 19.12.2026, vorher 5.000 €).
- Grundstücke und Gebäude: Uni 25.000, Gewerbehalle 30.000, Alte Fabrik 40.000, Kohlekraftwerk 250.000, Altstadt West 18.000, Altstadt Ost 22.000, Brachland 8.000, übrige Bauplätze 12.000-15.000, Kohle-Lagerplatz 35.000. Neue Bauplätze im Planungsmodus: 4.500 € je Kachel-Reihe (1x1 = 4.500, 2x2 = 9.000 ...).
- Neubauten (CO2-Anlagen): Preis wie bisher mal 3 (bis 1999), mal 2,5 (2000-2019), mal 1,8 (ab 2020), gerundet. Ein Neubau kostet damit etwa ein Jahreseinkommen der jeweiligen Zeit.
- Modernisieren 30 %, Umbauen 50 %, Abreißen 10 % vom Preis. Das steigt also mit.

## CO2
- Start 565 t (davon Alte Fabrik 130 t), bis 1995 wächst die Industrie. Neue Einwohner bringen 0,03 t mit, das sinkt ab 1990 und ist 2035 vorbei.
- Alle Neubauten zusammen sparen etwa 650 t, die alten Werke durch Kauf und Umbau etwa 450 t, jede Ausbaustufe eines Neubaus 2 t. Es braucht also beides. Bis 5 t Rest zählen 2040 als geschafft (`ZIEL_REST`).
- Simulation: Wer nur neu baut, hat 2040 noch etwa 155 t. Wer auch die alten Werke umbaut, ist um 2030 bei 0, wer alles baut und modernisiert, um 2020.
- Geld eines gemütlichen Spielers: 2000 etwa 75.000 €, 2010 etwa 135.000 €, 2020 etwa 1 Mio. €, 2040 etwa 7,5 Mio. €.

## Spielzeit
1 Spieljahr = 48 Minuten bei vollem Tempo (YEAR_SECONDS 2880). Sobald etwas läuft (Bauen, Herstellen, Lernen, Erfinden), geht die Uhr überall gleich mit vollem Tempo: 1 Spieltag = 8 Sekunden (ARBEITS_UHR). Ohne Arbeit 0,4: etwa 20 Sekunden (LEERLAUF). Jede Arbeit dauert doppelt so viele Spieltage wie vorher. Stand 26.12.2026.

Zeiten (ZEIT_FAKTOR 0.25): Uni-Kurs 3 Monate, Praktikum 3 Monate je altes Jahr, Erfindungen ein Viertel der Stunden, Bauzeit 1-2 Jahre.

Jede Dekade soll man alle 20 Erfindungen und alle 12 Bauwerke schaffen: Forschung ab 2020 nur 15 %, ab 2030 12 % der alten Stunden, Forschungsanteil 25 % des Tages (2,5 h). Bauwerke je Dekade ca. 175k/250k/200k/300k/400k/400k EUR.

## Erfindung -> Abnehmer -> Bauwerk / Aufsteller
- Eine Erfindung wird nicht von selbst gebaut. Sie braucht einen **Abnehmer**, der damit etwas anfängt: Fabrik-Lizenz (große Produkte), Werkstatt-Vertrag (Kleinerfindungen) oder verkaufte Rechte.
- Erst danach gibt es das passende **Bauwerk** (Tabelle `BAU_BRAUCHT` in BuildingMap.gd, z. B. Windrad braucht die Erfindung "Windräder" mit Abnehmer).
- Kleinerfindungen mit Werkstatt-Vertrag (Komposter-Boxen, Windpumpen, Papier-Sets, Algendünger) kann Max in der Stadt **aufstellen** (Bauen-Reiter "Aufstellen"): Kosten 3 Stückpreise, Miete 40 % vom Stückpreis pro Monat, höchstens 10 je Sorte.

**Nachtrag (18.12.2026, 2000er):** Die erste Simulation der 2000er hatte am Ende 3 bis 8,5 Millionen € übrig, und das Restmüll-Ziel (83 kg) wurde nie geschafft (Bestwert 87 kg, 7 Jahre Verlängerung). Darum kosten Neubauten aus den 2000ern jetzt **13-mal** so viel (`DEKADE_PREIS`), und Reparatur-Haus und Kunststoff-Recycling-Fabrik wirken stärker auf Recycling (10 und 12 Punkte, `Klima.BAUWERK`). Neuer Lauf: alle Ziele ohne Verlängerung (Restmüll 82 kg gegen 83 im letzten Jahr), am Ende 251.000 €, am knappsten 9.000 €, 10 von 120 Monaten ging wegen Geld nichts voran. Bericht: `docs/simulation_dekade3.txt`. Auffällig: Der Kohlekraftwerk-Umbau senkt das CO2 auf wenige Tonnen, danach ist das CO2-Ziel der späteren Jahrzehnte fast geschenkt. Die Preise ab 2010 (6,5, 9, 10,5) sind noch nicht per Simulation geprüft.

**Nachtrag (20.12.2026, Wunsch des Nutzers: Gebäude waren fast zu teuer, mehr Geld durch Preise):** `DEKADE_PREIS` jetzt 1980 ×1, 1990 ×3, 2000 ×6, 2010 ×6, 2020 ×7, 2030 ×8. Jedes Gebäude mit Einnahmen bringt im Jahr 10 bis 30 % seines Baupreises (`ERTRAG_MIN`, `ERTRAG_MAX`, gebucht jeden Monat ein Zwölftel). Probelauf mit 12 %: alle Ziele bis 2010 ohne Verlängerung, 1990er 29 von 120 Monaten ohne Geld, am Ende aber 3,3 Mio. € (2000er 11 Mio. €), weil der Roboter dann nichts mehr zu bauen findet; Werke und Fabriken dürfen schwanken. Dazu 13 Preise mit Geld (`PREIS_LISTE`, `PREIS_GELD`, einmalig 6.000 bis 80.000 €, mal `DEKADE_PREIS`, höchstens ×4), Reiter „Preise“. Lehrauftrag 2.500 € jeden Monat, Fabrikjob zahlt jeden Monat statt am Ende. AI-Coins lassen sich einmal je Spielmonat in Geld tauschen (`AICoins.TAUSCH`).

**Nachtrag (22.12.2026, Geld ab 2000 knapper):** Ab 2000 kostet jedes eigene Bauwerk und jedes gekaufte Werk jeden Monat Wartung (`WARTUNG`: 6 % des Werts im Jahr in den 2000ern, 8 % in den 2010ern, 10 % ab 2020). Die Einnahmen bleiben bei 10 bis 30 %, es bleibt also immer etwas übrig. Probelauf mit 4 % und ohne Werke: Ende der 2000er 7,2 Mio. € statt 11 Mio. €; am meisten brachten die umgebauten Werke Brachvogels (je 26.000 bis 33.000 € im Monat), darum zählen sie jetzt mit.
Neuer Lauf mit Werken und 6 %: alle Ziele der 2000er ohne Verlängerung, am Ende 1,6 Mio. €, am knappsten 2.237 €, 15 von 120 Monaten ging wegen Geld nichts voran. Die 2010er und später sind noch nicht so geprüft.

**Nachtrag (22.12.2026, Wartung 9/12/13 %):** `WARTUNG` jetzt 9 % (2000er), 12 % (2010er), 13 % (ab 2020) des Werts im Jahr. Probelauf über alle Jahrzehnte: alle Ziele geschafft (2010er mit 2 Jahren Verlängerung wie vorher). Geld am Ende: 1980er 0,66 Mio., 1990er 2,56 Mio., 2000er 1,43 Mio. (am knappsten 3.804 €, 46 von 120 Monaten ging wegen Geld nichts voran), 2010er 10,5 Mio. (vorher 20 Mio.), 2020er 32,8 Mio. (vorher 50 Mio.), 2030er 88 Mio. (vorher 117 Mio.).

**Nachtrag (23.12.2026, Auftragsbrett):** Kleine Aufträge bringen in den 1980ern 50 bis 150 € je Stück, das Flussprojekt ab 1985 kostet zusammen 60.000 €. Probelauf der 1980er: mit 2 Aufträgen im Monat am Ende 697.000 €, mit 8 im Monat (alles, was am Brett hängt) 781.000 €. Alle Ziele ohne Verlängerung, 6 beziehungsweise 5 von 120 Monaten ging wegen Geld nichts voran.

**Nachtrag (23.12.2026, weniger Einnahmen):** Fast alles Geld kam aus Kundenaufträgen für Erfindungen (ab 2020 etwa 5.000 € je Stück, bis 650.000 € je Auftrag). Jetzt: `Produktion.ANTEIL` 10, 16, 15, 5, 4, 3 % je Jahrzehnt (vorher 20 %, eigenes Werk immer das Doppelte), Preise über 300 € gedämpft (`_preis`, auch Lager und Export), `LICENSE_UNITS` 100 statt 200, `DEKADE_GEWINN` in den 1990ern 1 statt 1,3, Holz-Gebäude mit Sepps Holz 20 % billiger. Probelauf, Geld am Ende: 1980er 0,43 Mio. (vorher 0,70), 1990er 0,83 (3,3), 2000er 1,7 (7,1), 2010er 1,7 (17), 2020er 0,26 (40), 2030er 0,16 Mio. (99). Alle Ziele geschafft, nur die 2010er mit 1 Jahr Verlängerung wie vorher. Am knappsten 2.067 € (1980er), 2.213 € (1990er), 2.291 € (2030er).

**Nachtrag (23.12.2026, AI-Coins statt Geld):** Aufträge am Brett bringen 1 bis 3 AI-Coins, jeder Schritt am Fluss 3, ein Quiz beim ersten Versuch 2 (vorher 50 bis 600 € und 1.000 €). Probelauf der 1980er: alle Ziele ohne Verlängerung, am Ende 415.000 €, am knappsten 2.024 €, 6 von 120 Monaten ging wegen Geld nichts voran.

## Material (31.12.2026)
Je Stück: Stahl 40 €, Glas 30 €, Kunststoff 30 €, Holz 20 €, Elektronik 60 €; aus dem eigenen grünen Werk die Hälfte.
Erfindung: Material kostet höchstens 10 % von dem, was der Auftrag einbringt. Bau: höchstens 10 % vom Baupreis (2 bis 6 % je Sorte). Fabrik: 1 Stück je Sorte und Stufe jeden Monat.
