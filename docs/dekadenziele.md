# Konzept: Ein Umweltziel für jedes Jahrzehnt

Stand: 15.12.2026. **Eingebaut** in `scripts/Dekadenziel.gd` (dort stehen die gültigen Zahlen).

## Die Idee in einem Satz
Jedes Jahrzehnt hat drei Umweltziele. Erst wenn alle drei geschafft sind, beginnt das nächste Jahrzehnt mit seinen neuen Gebäuden und Erfindungen.

## Die Ziele

**Stand 28.12.2026 abends (Wunsch des Nutzers „Ziele verschärfen“):** Ziele ab 1990 strenger: mehr Einwohner (8.200 bis 19.000), weniger CO2 und Müll, 2020er Wasser 90 %, mehr Bauwerke. Die Tabellen unten zeigen die neuen Zahlen.

**Stand 28.12.2026 (Wunsch des Nutzers: noch zu einfach):** 1980er strenger (Tabellen unten). In fertige Wohnhäuser zieht gleich die Hälfte ein. Der Testspieler stellt jetzt Container auf; drei Zufallsstädte schaffen die 1980er und 1990er ohne Verlängerung.

**Stand 26.12.2026 (Wunsch des Nutzers: ein Jahrzehnt soll wirklich zehn Jahre dauern):** Alle Ziele sind viel strenger, so wie der Testspieler sie im achten oder neunten Jahr erreicht (Kalender doppelt so schnell, Stadt-Projekte mitgespielt, drei Zufallsstädte). Die letzten Ziele waren 1988 und 1998 geschafft, ohne Verlängerung. In den 2000ern ist das CO2-Ziel mild, weil Brachvogels neue Werke 130 t dazubringen und viel Geld kosten; danach sinkt es schnell (CO2_REST). Stand 27.12.2026: Die Alte Fabrik kostet ab der Pleite 2020 sofort 150.000 €, ab 2030 kosten die letzten alten Werke nur noch die Hälfte (Brachvogel.BILLIG), Strom-Ziel der 2010er 90 % (92 % lag auf der Kippe). Drei Zufallsstädte schaffen damit die 1980er bis 2020er ohne Verlängerung, die 2030er in zwei Städten ohne und in einer mit einem Jahr. Ab den 1990ern verlangt das Spiel mindestens 10 Bauwerke mehr als zu Beginn (STADT_SCHRITT). Ältere Zahlen weiter unten sind Geschichte.

Alle Ziele nutzen Werte, Gebäude und Erfindungen, die es im Spiel schon gibt. Es braucht keine neuen Bilder.

| Jahrzehnt | Thema | Ziel 1 | Ziel 2 | Ziel 3 | Ziel 4 |
|---|---|---|---|---|---|
| 1980er | Saubere Luft, sauberes Wasser | Feinstaub höchstens 35 µg | Restmüll höchstens 115 kg | CO2 höchstens 450 t | Wasser 67 % |
| 1990er | Müll trennen, erster Windstrom | Feinstaub höchstens 12 µg | Restmüll höchstens 68 kg | CO2 höchstens 345 t | Strom 40 % |
| 2000er | Energie aus Sonne und Wind | Feinstaub höchstens 12 µg | Restmüll höchstens 50 kg | CO2 höchstens 490 t | Strom 75 % |
| 2010er | Strom speichern, CO2 einfangen | Feinstaub höchstens 12 µg | Restmüll höchstens 42 kg | CO2 höchstens 275 t | Strom 90 % |
| 2020er | Natur und Kreislauf | Feinstaub höchstens 12 µg | Restmüll höchstens 42 kg | CO2 höchstens 110 t | Wasser 90 % |
| 2030er | Klimaneutrale Stadt | Feinstaub höchstens 12 µg | Restmüll höchstens 42 kg | CO2 höchstens 0 t | Strom 95 % |

**Ab den 1990ern zählt der Stand zu Beginn des Jahrzehnts (16.12.2026):** Am Anfang ist nichts geschafft, alle Balken stehen bei 0. Die Zahl aus der Tabelle gilt, solange sie strenger ist. Ist die Stadt schon weiter, muss sie noch besser werden: CO2 15 % weniger, Feinstaub 10 µg weniger, Restmüll 25 kg weniger, Wasser und Strom 10 % mehr. Mehr als CO2 5 t, Feinstaub 35 µg, Restmüll 80 kg, Wasser 70 % und Strom 90 % wird nie verlangt. Diese Regel ist noch nicht durchgespielt.

In den 1980ern muss das CO2 unter den Startwert (565 t) sinken: höchstens 560 t (geändert 17.12.2026, vorher 620 t, das war schon beim Start erfüllt). Ohne etwas zu tun käme man 1989 auf rund 660 t, mit allen Neubauten auf rund 600 t. Es braucht mindestens einen Umbau, zum Beispiel die Gewerbehalle (45.000 € mit Kauf, spart 60 t) oder ein altes Wohnhaus. Die Alte Fabrik verkauft Brachvogel erst ab 1990 (FABRIK_AB). Geprüft mit der Admin-Simulation.

## CO2-Weg bis null (18.12.2026, Wunsch des Nutzers)
Das 1980er-Ziel (560 t bei 565 t Start) war schon nach dem ersten Umbau geschafft. Neuer Weg: **jedes Jahrzehnt 100 t weniger**, am Ende null (Zielzahl der Stadt: 540, 400, 300, 200, 100, 0 t; die 1980er am 19.12.2026 von 500 auf 540 gelockert). Ab 1990 gilt weiter die Regel „Stand zu Beginn minus 15 % (ab 2000 minus 25 %)“, wenn sie strenger ist; die Grenze ist jetzt 0 t statt 60 t.
Ganz null ging vorher nie, weil umgebaute Werke 8 % ausstoßen (UMBAU_REST). Ab 2030 gleicht **jede CO2-Anlage** (CO2-Filteranlage, CO2-Untergrundspeicher, CO2-Baustoff-Fabrik) 25 t Rest aus (`CO2_SENKE`, `_co2_boden`). Ohne diese Anlagen bleibt ein Rest stehen.
Quellen im Spiel: Umbau von Werken (Kraftwerk 250 t, Alte Fabrik 130 t, Gewerbehalle 50 t, Gießerei 40 t, Zementwerk 35 t, Altstadt je 25 t, Wohnblöcke je 20 t, Arbeiterblöcke je 3,5 t, Brachvogels Großkraftwerk 90 t und Chemiewerk 70 t), dazu Bauwerke mit CO2-Wert (1980er zusammen -72 t, 1990er -119, 2000er -108, 2010er -121, 2020er -137, 2030er -137), CO2-Wäscher (halbiert Kraftwerk und Zementwerk) und die Oberleitung der Bahn.

**Fehler behoben (19.12.2026):** Die Untergrenze (`_co2_boden`) lag mit 640 t über dem Startwert 565 t, dadurch sprang das CO2 beim ersten grünen Bau nach oben. Jetzt ist die Untergrenze 75 % der Werks-Emissionen (`CO2_BODEN_ANTEIL`) und hebt das CO2 nie an. Ab 2030 gilt ein Rest unter 5 t als null (`CO2_REST_WEG`).

**Probelauf 19.12.2026 (nach der Korrektur):** Alle CO2-Ziele sind erreichbar, 2040 steht die Stadt bei 0 t. Die Ziele, die wirklich galten: 500, 279, 140, 87, 58, 0 t; CO2 am Jahrzehntende: 329, 185, 115, 78, 54, 0 t. Nur die 1980er brauchten 3 Jahre Verlängerung: Das CO2 wächst dort um etwa 10 t im Jahr (604 t Ende 1989), der Testspieler schaffte 500 t erst mit dem Umbau des Kohlekraftwerks.

**Neue Probleme je Jahrzehnt (19.12.2026, Wunsch des Nutzers: kein Ziel ist am Anfang schon erfüllt):** Beim Wechsel kommen Feinstaub +12 µg, Restmüll +30 kg, Wasser −10, Strom −10, Zufriedenheit −10 dazu (`Dekadenziel.PROBLEME`). Jedes neue Bauwerk und jede neue Erfindung baut ein Zehntel davon ab. Untergrenzen: Feinstaub 10 µg, Restmüll 40 kg (schon laufende Jahrzehnte behalten 35 und 80). Restmüll muss nach den Problemen noch 10 kg unter den alten Stand, weil eine wachsende Stadt die Wirkung verdünnt. Das Einwohnerziel liegt immer mindestens 600 über dem Stand. Die Höhe ist eine Spielregel, kein Messwert.

## Die Stadt muss wachsen (16.12.2026)
Zu den drei Umweltzielen kommen vier Stadtziele (`STADT_ZIELE`). Bauwerke und Erfindungen zählen seit 1980 zusammen. Seit 23.12.2026 (Wunsch des Nutzers) liegt das Erfindungen-Ziel knapp unter allem, was es gibt: Seit dem 23.12.2026 gehen höchstens drei Bauwerke gleichzeitig und immer nur eine Erfindung. Die Simulation schafft damit die Jahrzehnte 1988, 1999, 2008, 2019 (dazu zwei Jahre Verlängerung) und 2028. Längere Erfindungszeiten ändern daran nichts, weil die Erfindungen Jahr für Jahr frei werden.

| Jahrzehnt | Einwohner | Zufriedenheit | Bauwerke | Erfindungen |
|---|---|---|---|---|
| 1980er | 6.000 | 84 % | 37 | 24 |
| 1990er | 8.200 | 95 % | 75 | 44 |
| 2000er | 10.800 | 95 % | 100 | 64 |
| 2010er | 13.000 | 95 % | 124 | 85 |
| 2020er | 16.000 | 95 % | 138 | 108 |
| 2030er | 19.000 | 95 % | 155 | 131 |

**Wegzug wegen der Luft:** Über 60 µg Feinstaub ziehen Menschen weg, bei 115 µg (Anfang 1980) etwa 2,5 % im Jahr, und niemand kommt dazu. Unter 3.500 Einwohner sinkt die Stadt deswegen nie.

**Zuzug:** Die Stadt hat 5.100 Wohnplätze, neue Wohnhäuser bringen 100 bis 1.250 dazu. Jedes Jahr ziehen höchstens 6 % zu, ab Zufriedenheit 40, und nur wenn es Wohnung und Arbeit gibt. In der Zufriedenheit stecken Luft, Wasser, Recycling, Arbeit und Freizeit.

Grob geprüft per Skript mit dem Spielstand von 1989: Die Einwohnerziele sind erreichbar, wenn die Wohnhäuser gebaut werden. Geld und Bauzeit sind dabei nicht durchgespielt.

**Zufriedenheit (strenger seit 17.12.2026):** Arbeit 30, Luft 25, Wasser 10, Recycling 10, sauberer Strom 5, Freizeit bis 25 (viele Angebote nötig), neue Wohnungen bis 10. Ab den 1990ern müssen mindestens 8 Punkte dazukommen (höchstens 95). Noch nicht durchgespielt.

## So kann Max sie schaffen

| Jahrzehnt | Was hilft |
|---|---|
| 1980er | Filter bauen und an Kraftwerk, Gießerei und Zementwerk verkaufen: bringt saubere Luft **und** Geld. Für das Wasser reicht eine Kläranlage, oder Wasserspar-Erfindungen und ein Bio-Hof. |
| 1990er | Recyclinghof, Altglas-Sammelstelle, Mülltrennanlage. Windrad und Windpark. Gewerbehalle kaufen und umbauen. Die Alte Fabrik ist unverkäuflich, bis Brachvogel 2020 pleite ist. |
| 2000er | Offshore-Windpark, Solarpark. Gießerei oder Gewerbehalle kaufen und umbauen. |
| 2010er | Bürger-Solardächer, Batteriespeicher, Windpark-Repowering. CO2-Wäscher ab 2014 ins Kraftwerk (minus 125 t). |
| 2020er | Auwald, Moor, Altlasten-Sanierung. Kreislauf-Fabrik, Reparaturhaus, Unverpackt-Laden. Kohlekraftwerk kaufen und umbauen, die Alte Fabrik (jetzt zu kaufen) zum grünen Stahlwerk machen. |
| 2030er | Riesen-Windrad, Geothermie, Fusion (erfunden). Die letzten alten Werke umbauen. |

### Probelauf 1980 bis 2040
Stand 16.12.2026, mit der größeren Alten Fabrik (zwei Hallen, vier Schornsteine, 130 t CO2), den Zielen für Feinstaub und Restmüll und den höheren Einnahmen, die jeden Monat gebucht werden.

Ein Testspieler hat mit den echten Spielregeln gespielt, mit Filterverkauf über die Gewerbehalle und drei Monaten Fabrikarbeit im Jahr (vereinfacht: ohne Lernzeiten und Werkzeugkauf).

| Spieler | Ergebnis |
|---|---|
| 3 Erfindungen im Jahr | alle sechs Jahrzehnte ohne Verlängerung |
| 1 Erfindung im Jahr | zusammen 6 Jahre Verlängerung, alle in den 1980ern (es fehlte das saubere Wasser) |

Mit den ersten Zahlen (Wasser 40 %, CO2 550 t) hing der gemütliche Spieler über 20 Jahre in den 1980ern fest. Darum sind die ersten drei Jahrzehnte jetzt leichter. Die zweite Fabrikhalle (16.12.2026) bringt 65 t mehr CO2 zum Start, die CO2-Ziele der 1980er und 1990er sind dafür 70 und 50 t höher. Ab 2000 ist Geld reichlich da.

Wichtig: Je mehr Einwohner, desto weniger bringt ein einzelnes Gebäude. Wer wächst, muss mehr tun.

## Was passiert am Ende des Jahrzehnts?

Geprüft wird beim Wechsel von 1989 auf 1990, von 1999 auf 2000 und so weiter.

**Alles geschafft:** K.I. jubelt, zeigt das Zeugnis der Stadt (vorher, nachher, was am meisten geholfen hat) und sagt das neue Ziel. Dazu gibt es Fördergeld als Starthilfe, Vorschlag 10.000 €.

**Noch nicht geschafft: Verlängerung.**
- Der Kalender bleibt im letzten Jahr stehen, an der Uhr steht „Verlängerung“.
- Das Spiel läuft weiter: Max verdient Geld, baut, forscht und arbeitet in der Fabrik.
- Neue Gebäude, Erfindungen und Shop-Artikel des nächsten Jahrzehnts bleiben zu.
- Sobald das dritte Ziel erfüllt ist, beginnt sofort das neue Jahrzehnt. Niemand muss das Jahresende abwarten.
- Es gibt kein „Verloren“. Das Spiel kann nie festhängen, weil Max immer arbeiten gehen kann.

**Ansporn:** Ohne Verlängerung gibt es drei Sterne, bis 2 Jahre Verlängerung zwei, danach einen. Die Sterne stehen im Fenster „Preise“.

Damit sich Warten nicht lohnt, altern Erfindungen in der Verlängerung weiter: Ihre Verkaufsjahre laufen ab.

## Wo sieht Max sein Ziel?

1. **Übersicht, ganz oben:** Karte „Ziel der 1980er“ mit drei Balken, zum Beispiel „Wasser 23 von 40 %“.
2. **Klick auf einen Balken:** zeigt die passenden Gebäude und Erfindungen, die man jetzt schon bauen kann.
3. **Uhr:** Das „Soll“ beim CO2 nutzt dieselben Zahlen, damit nicht zwei verschiedene Ziele im Spiel stehen.
4. **K.I.:** nennt das Ziel am Anfang, gibt zur Halbzeit einen Tipp (1986) und warnt im vorletzten Jahr (1988), was noch fehlt.
5. **Gesperrte Überschriften** in Bauen, Erfinden und Shop: „Erst das Ziel der 1980er schaffen.“

## Was die Kinder dabei lernen
- Umweltschutz kam in Schritten: erst Rauch und Abwasser, dann Müll, dann Energie, dann Klima.
- Ein Ziel allein reicht nicht. Filter machen die Luft sauber, senken aber das CO2 nicht.
- Auch in echt gibt es Etappen: Die EU will bis 2030 55 % weniger Treibhausgase als 1990, Deutschland bis 2045 klimaneutral sein (Quellen in klimawissen.md).
- Die Prozentziele der Stadt sind für das Spiel festgelegt und keine echten Vorgaben.

## Umsetzung

| Schritt | Wo |
|---|---|
| 1. Tabelle der Ziele, Prüfung, Sterne | neues Skript `scripts/Dekadenziel.gd`, Werte aus `Klima.wert()` und `dash.current_co2` |
| 2. Verlängerung: Jahr bleibt stehen, Geld und Bau laufen weiter | `_next_year()` in `BuildingMap.gd`, dort `TimelineManager.advance_time` |
| 3. Alter der Erfindungen in der Verlängerung | `_res_year`, `_life` |
| 4. Soll-Linie an der Uhr | `_plan_target()` |
| 5. Karte in der Übersicht, Klick auf Balken | `Projekte.gd`, vorhandene Karten und Filter im Bauen-Fenster |
| 6. K.I.-Meldungen und Zeugnis | `KIHelfer.gd`, `KIWissen.gd` |
| 7. Speichern | neuer Eintrag im Spielstand |
| 8. Probelauf 1980 bis 2040, Zahlen anpassen | Testskript |

**Bestehende Spielstände:** Wer schon 1990 oder weiter ist, muss nichts nachholen. Es gilt nur das Ziel des Jahrzehnts, in dem er gerade spielt. Gebäude und Erfindungen gehen nicht verloren.

**2040:** Auch das Ende wartet auf das Ziel. Mit der Verlängerung erreicht jeder die „Greenest City of the Century“, nur unterschiedlich schnell.

## So entschieden (15.12.2026)
1. Das Jahr bleibt in der Verlängerung stehen. Neue Einwohner und die alte Industrie bringen dann kein zusätzliches CO2, damit niemand festhängt.
2. Das Klima-Quiz ist freiwillig und gibt einen Zusatz-Stern (💡).
3. Endet die Verlängerung mitten im Jahr, geht kein Geld verloren: Gebucht wird jeden Monat.

Punkte und Rangliste (29.12.2026): Sind alle Ziele geschafft, kommt sofort das Zeugnis und danach das nächste Jahrzehnt. Jeder Tag früher als geplant (zehn Jahre) ist ein Pluspunkt, jeder Tag später ein Minuspunkt. Rangliste je Jahrzehnt und gesamt.

CO2 (19.12.2026): Beginnt ein Jahrzehnt schon bei 0 t, kommen 60 t als neues Problem dazu (mehr Strom, mehr Verkehr); neue Bauwerke und Erfindungen bauen sie ab wie die anderen Probleme.
