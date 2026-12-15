# Produktion: Max laesst bauen (eingebaut: scripts/Produktion.gd, scripts/Filter.gd)

## Zwei Wege

| | Auf Auftrag | Fuer sich selber (auf Vorrat) |
|---|---|---|
| Wer bestellt? | Ein Kunde (Stadt, Stadtwerke, Laden) will X Stueck bis zu einem Termin | Max selbst, so viele er will |
| Lagerhalle noetig? | Nein, das Werk liefert direkt | Ja, Lagerhalle muss fertig gebaut sein |
| Geld | Kunde zahlt einen festen Preis, kleiner Gewinn | Max zahlt die Herstellung voraus (ca. 50 % vom Verkaufspreis) |
| Risiko | klein | gross: unverkaufte Ware bleibt liegen |
| Gewinn | ca. 20 % | ca. 50 % |

## Wer baut was?

| Werk | Ansprechpartner | Erfindungen |
|---|---|---|
| Werkstatt | Meister Hans | kompostbox, windpumpe, recyclingpapier, algenduenger |
| Giesserei | Herr Eisenhart | waermetauscher, windrad, turbine5, turbine8, gearless, kwk, h2tank, fusionsmagnet |
| Glashuette | Frau Kristall | sparlampe, solarwasser, solarkollektor, dreifachglas, vakuumroehre, solarmodul, duennschicht, perowskit |
| Zementwerk | Frau Steinbach | daemmplatte, betonspeicher, hanfbeton, gruenzement, heilbeton |
| Alte Fabrik | Viktor Brachvogel | alle uebrigen (Elektrik, Fahrzeuge, Maschinen) |

## Lagerhalle

Grundstueck 4x4 (Gewerbegrund West 1.000 EUR), Preis 2.500 EUR, Platz fuer 1.000 Stueck, Lagerist Paul.

## Freie Kapazitaet

Die anderen Werke haben eigene Kunden. Fuer Max bleibt pro Jahr nur ein Rest:

| Werk | frei fuer Max (Stueck pro Jahr) |
|---|---|
| Werkstatt | 150 |
| Giesserei | 60 |
| Glashuette | 120 |
| Zementwerk | 100 |
| Alte Fabrik | 200, weniger wenn Brachvogel sauer ist |

Ist die Kapazitaet voll, muss Max warten oder selber bauen.

## Ausbau in Schritten

1. Lagerhalle (4x4, 2.500 EUR): auf Vorrat produzieren lassen.
2. Danach: **Max' Montagewerk** (4x4, ca. 45.000 EUR, erst mit Lagerhalle): baut kleine Elektrogeraete
   selbst (Sparlampe, LED, Solarrechner, Solarlader, Thermostat, E-Bike, Wechselrichter, Smartmeter).
   500 Stueck pro Jahr, 4 Arbeitsplaetze pro 100 Stueck, kein Anteil an andere, kein Brachvogel.

## Filter

Bauarten nach echtem Vorbild, jede passt in jedes Werk (Giesserei, Zementwerk, Glashuette je 2 Plaetze, Kraftwerk 4):

| Filter | ab | Material | Verkauf | Wirkung | Vorbild |
|---|---|---|---|---|---|
| Zyklonfilter | 1980 | 600 | 2000 | 30 % | Fliehkraft, nur grober Staub, oft Vorabscheider |
| Gewebefilter | 1980 | 900 | 3000 | 50 % | Stoffschlaeuche, auch feiner Staub |
| Elektrofilter | 1982 | 1600 | 4500 | 65 % | Staub wird elektrisch aufgeladen, vertraegt heissen Rauch |
| Nasswaescher | 1984 | 2500 | 6000 | 80 % | Wasser bindet Staub und Gase |
| Stickoxid-Katalysator | 1988 | 4000 | 9000 | 100 % | zerlegt Stickoxide |
| CO2-Waescher | 2014 | 40000 | 90000 | CO2 -50 % | eigener Platz, nur Kraftwerk und Zementwerk, braucht vorher einen Rauchfilter |

Die Wirkung zaehlt fuer die Luft (`Klima.SCHMUTZ`), nicht fuer das CO2. Sind alle Plaetze voll, ersetzt ein besserer Filter den schwaechsten (halber Preis).
Wie in echt halten diese Filter Staub und Gase zurueck, aber kein CO2. Nur der CO2-Waescher faengt CO2.

Ohne eigene Lagerhalle: Fremdfertigung bei Meister Hans in der Gewerbehalle, doppelte Materialkosten
und 1,5-fache Bauzeit (`Filter.gd`: FREMD_KOSTEN, FREMD_ZEIT).
Brachvogel lehnt ab und schimpft. Je aergerlicher er ist, desto mehr schikaniert Buergermeister
Lindner: Bauen +10 %, Bauzeit +25 %, 20 EUR Sondergebuehr im Monat je Stufe (hoechstens 3, endet 2020).

