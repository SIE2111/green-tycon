# Bauwerke: Metadaten

205 Bauwerke, 7 noch ohne Bild. Erzeugt mit `python tools/bauwerke_liste.py`, nicht von Hand ändern.
Preis und Bauzeit gelten ohne Rabatte. Die gleichen Daten für Excel: `docs/bauwerke.csv`. Bild-Prompts: `docs/gebaeude_prompts.md`.

## 1980er: Sparsam wohnen, Rauch und Wasser reinigen (45)

| id | Name | Art | ab Jahr | Größe | Preis € | Bautage | CO2 t | Einnahmen €/Monat | Zufriedenheit | Einwohner | Arbeitsplätze | Max | braucht Material | liefert Material | braucht Erfindung | Bild | Nutzen |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| minirecycling | Mini-Recycling-Station | Umwelt und Verkehr | 1980 | 2x2 | 2500 | 10 | -1 | 0 | 0 | 0 | 3 | läuft allein |  |  |  | ja | Eine kleine Sammelstelle: Glas und Papier werden abgeholt und nicht mit dem Restmüll verbrannt. |
| altglas | Altglas-Sammelstelle | Umwelt und Verkehr | 1980 | 2x2 | 6000 | 24 | -2 | 100 | 0 | 0 | 6 | kann hinein |  | Glas |  | ja | Altes Glas wird eingeschmolzen und spart Energie. |
| dachgartenblock | Wohnblock mit Dachgarten | Wohnen | 1980 | 3x3 | 22000 | 88 | 0 | 330 | 0 | 100 | 3 | läuft allein |  |  |  | ja | Auf dem Dach wachsen Gemüse und Blumen. Die Erde dort saugt Regen auf, und im Sommer kühlen die Pflanzen. |
| montage_klein | Montagehalle klein | Fabriken und Gewerbe | 1980 | 3x3 | 3000 | 12 | 0 | 0 | 0 | 0 | 6 | kann hinein |  |  |  | ja | Hier baust du Filter und Erfindungen selbst: ein Auftrag, erweitert zwei gleichzeitig. Kurze Wege sparen Lastwagen-Fahrten. |
| montagewerk | Montagehalle groß | Fabriken und Gewerbe | 1980 | 4x4 | 18000 | 72 | 0 | 0 | 0 | 0 | 20 | kann hinein |  |  |  | ja | Zwei Aufträge, erweitert vier gleichzeitig, auch Filter. Ab 1990 bringen Elektrogeräte hier doppelt so viel Gewinn. In Serie bleibt weniger Abfall. |
| lagerhalle | Lagerhalle klein | Fabriken und Gewerbe | 1980 | 3x3 | 2500 | 10 | 0 | 0 | 0 | 0 | 6 | kann hinein |  |  |  | ja | 20 Plätze für deine Waren, bis Kunden sie holen. Gebaut wird in der Montagehalle. |
| lager_gross | Lagerhalle groß | Fabriken und Gewerbe | 1980 | 4x4 | 8000 | 32 | 0 | 0 | 0 | 0 | 10 | kann hinein |  |  |  | ja | 60 Plätze. Volle Lager heißt volle Lastwagen: wenige volle Fahrten sparen Diesel. |
| einfamilienhaus | Einfamilienhaus | Wohnen | 1980 | 2x2 | 4000 | 16 | 0 | 25 | 0 | 5 | 3 | läuft allein |  |  |  | ja | Ein Haus mit Garten für eine Familie. Schön, aber es braucht je Person mehr Heizung und Fläche als eine Wohnung. |
| wuerstelbude | Würstelbude | Freizeit | 1980 | 2x2 | 3000 | 12 | 0 | 60 | 2 | 0 | 3 | läuft allein |  |  |  | ja | Heiße Würstel vom Bauern nebenan: Hier trifft sich die ganze Straße. |
| radwerkstatt | Fahrrad-Werkstatt | Umwelt und Verkehr | 1980 | 2x2 | 2500 | 10 | -2 | 50 | 0 | 0 | 4 | läuft allein |  |  |  | ja | Reparieren statt wegwerfen: Ein Rad, das fährt, spart viele Autofahrten. |
| schrebergarten | Schrebergärten | Freizeit | 1980 | 3x3 | 3500 | 14 | 0 | 30 | 2 | 0 | 1 | läuft allein |  |  |  | ja | Eigenes Gemüse und ein Platz im Grünen: Gärten kühlen die Stadt, und viele Tiere leben dort. |
| baeckerei | Dorfbäckerei | Einkaufen | 1980 | 2x2 | 4000 | 16 | -1 | 80 | 0 | 0 | 6 | läuft allein |  |  |  | ja | Brot mit Mehl vom Hof nebenan: kurze Wege, und die Leute kommen zu Fuß. |
| getreidefeld | Getreidefeld | Versorgung | 1980 | 3x3 | 2500 | 10 | -1 | 45 | 0 | 0 | 2 | läuft allein |  |  |  | ja | Kurze Wege vom Feld zum Bäcker sparen Lastwagen-Fahrten. |
| kartoffelacker | Kartoffelacker | Versorgung | 1980 | 2x2 | 2000 | 8 | -1 | 35 | 0 | 0 | 2 | läuft allein |  |  |  | ja | Wechselt man jedes Jahr die Frucht, bleiben Schädlinge weg. |
| gaertnerei | Gärtnerei | Versorgung | 1980 | 3x3 | 6500 | 26 | -2 | 130 | 0 | 0 | 11 | läuft allein |  |  |  | ja | Zieht junge Bäume und Gemüse für die ganze Stadt. |
| bauernhof | Bauernhof | Versorgung | 1980 | 5x5 | 9000 | 36 | -1 | 200 | 0 | 0 | 8 | läuft allein |  |  |  | ja | Milch, Brot und Gemüse aus der Nähe sparen Lastwagen-Fahrten. |
| recycling | Recyclinghof | Umwelt und Verkehr | 1981 | 3x3 | 10000 | 40 | -5 | 165 | 0 | 0 | 40 | kann hinein |  |  |  | ja | Aus Schrott, Papier und Holz werden neue Rohstoffe. |
| bioladen | Bioladen | Einkaufen | 1981 | 2x2 | 7000 | 28 | -1 | 140 | 0 | 0 | 12 | läuft allein |  |  |  | ja | Obst und Gemüse vom Bauern nebenan, ohne lange Transporte. |
| milchhof | Milchhof mit Pfandflaschen | Versorgung | 1981 | 2x2 | 5500 | 22 | 0 | 108 | 0 | 0 | 8 | läuft allein |  |  |  | ja | Eine Pfandflasche aus Glas wird bis zu 50-mal neu gefüllt. Das spart viel Müll. |
| flohmarkt | Flohmarkt | Freizeit | 1981 | 2x2 | 3000 | 12 | 0 | 58 | 2 | 0 | 3 | läuft allein |  |  |  | ja | Was du nicht mehr brauchst, freut jemand anderen. Gebrauchtes muss niemand neu herstellen. |
| zisterne | Regenwasser-Speicher | Versorgung | 1981 | 2x2 | 4500 | 18 | 0 | 37 | 0 | 0 | 1 | läuft allein |  |  |  | ja | Regen gießt die Gärten. So bleibt mehr sauberes Grundwasser zum Trinken. |
| kleefeld | Kleefeld | Versorgung | 1981 | 2x2 | 1500 | 6 | 0 | 20 | 0 | 0 | 1 | läuft allein |  |  |  | ja | Klee holt mit Bakterien Stickstoff aus der Luft. So braucht man weniger Kunstdünger. |
| gasthaus | Gasthaus | Freizeit | 1981 | 2x2 | 9000 | 36 | 0 | 180 | 3 | 0 | 15 | läuft allein |  |  |  | ja | Gutes Essen aus der Region und ein schattiger Gastgarten. |
| kompost | Kompostieranlage | Umwelt und Verkehr | 1982 | 2x2 | 9000 | 36 | -4 | 100 | 0 | 0 | 25 | kann hinein |  |  | Komposter-Boxen | ja | Grünabfall wird zu Erde statt zu Deponiegas. |
| busbahnhof | Busbahnhof | Umwelt und Verkehr | 1982 | 3x3 | 9000 | 36 | -5 | 150 | 0 | 0 | 20 | läuft allein |  |  |  | ja | Ein voller Bus ersetzt viele Autos. So kommt je Person weniger CO2 in die Luft. |
| fischzucht | Fischzucht | Versorgung | 1982 | 3x3 | 6000 | 24 | -1 | 90 | 0 | 0 | 3 | läuft allein |  |  |  | ja | Karpfen leben hier vor allem von dem, was im Teich wächst: Wasserflöhe und Larven. Im Nebenbecken wachsen junge Fische für unseren Fluss. |
| bluehwiese | Blühwiese | Umwelt und Verkehr | 1983 | 2x2 | 1200 | 5 | 0 | 0 | 2 | 0 | 0 | läuft allein |  |  |  | ja | Viele Blüten füttern Bienen und andere Insekten. |
| sender | Wetter- und Warnsender | Umwelt und Verkehr | 1983 | 2x2 | 7000 | 28 | 0 | 60 | 2 | 0 | 2 | läuft allein |  |  |  | ja | Bei Smog warnt das Radio: Auto stehen lassen. 1985 gab es im Ruhrgebiet Smog-Alarm. |
| biohof | Bio-Bauernhof | Versorgung | 1983 | 4x4 | 13000 | 52 | -3 | 260 | 0 | 0 | 22 | läuft allein |  |  |  | ja | Frisches Essen aus der Nähe, ohne Gift auf dem Acker. |
| abgaspruef | Abgas-Prüfstelle | Umwelt und Verkehr | 1984 | 2x2 | 10500 | 42 | 0 | 135 | 0 | 0 | 12 | kann hinein |  |  | Katalysatoren | ja | Findet Autos, die zu viel Dreck machen. |
| punkthochhaus | Punkt-Hochhaus | Wohnen | 1984 | 3x3 | 52000 | 208 | -1 | 390 | 0 | 240 | 3 | läuft allein |  |  |  | fehlt | Zwölf Stockwerke auf wenig Boden: Rundherum bleibt Platz für Wiese und Bäume. |
| reihenhaus | Energiespar-Reihenhäuser | Wohnen | 1984 | 3x3 | 12000 | 48 | -2 | 240 | 0 | 60 | 3 | läuft allein |  |  |  | ja | Gut gedämmt, Wand an Wand: wenig Heizung, viele Nachbarn. |
| almhuette | Almhütte | Freizeit | 1984 | 2x2 | 7000 | 28 | 0 | 100 | 2 | 0 | 3 | läuft allein |  |  |  | ja | Urlaub auf dem Berg vor der Haustür: Wer nicht weit wegfährt oder fliegt, spart viel CO2. |
| markthalle | Bauernmarkt-Halle | Einkaufen | 1985 | 3x3 | 14000 | 56 | -2 | 280 | 0 | 0 | 23 | läuft allein |  |  |  | ja | Regionale Waren statt Verpackungsmüll. |
| sonnenblumen | Sonnenblumenfeld | Versorgung | 1985 | 3x3 | 3000 | 12 | -1 | 55 | 0 | 0 | 2 | läuft allein |  |  |  | ja | Öl vom eigenen Feld muss nicht von weit her kommen. |
| klaeranlage | Kläranlage | Versorgung | 1986 | 3x3 | 18000 | 72 | -4 | 200 | 0 | 0 | 45 | kann hinein |  |  |  | ja | Nur noch sauberes Wasser fließt in den Fluss. |
| heckenacker | Acker mit Hecke | Versorgung | 1986 | 3x3 | 3500 | 14 | 0 | 40 | 0 | 0 | 2 | läuft allein |  |  |  | ja | Hecken halten die Erde bei Wind und Regen fest und geben Tieren Schutz. |
| solarhaus | Erste Solarhäuser | Wohnen | 1987 | 2x2 | 14000 | 56 | -2 | 160 | 0 | 40 | 3 | läuft allein |  |  |  | ja | Große Südfenster und Kollektoren fangen die Sonne ein. |
| almstall | Almstall mit Kühen | Versorgung | 1987 | 2x2 | 7500 | 30 | 0 | 91 | 1 | 0 | 2 | läuft allein |  |  |  | ja | Kühe fressen junge Büsche ab. So bleibt die Almwiese offen, und Kräuter, Bienen und Schmetterlinge haben Platz. |
| energieberatung | Energieberatung | Energie | 1987 | 2x2 | 7000 | 28 | -4 | 70 | 0 | 0 | 5 | läuft allein |  |  |  | ja | Hier lernen die Leute, dicht zu machen und weniger zu heizen. Das spart Kohle und Geld. |
| terrassenhaus | Terrassen-Hochhaus | Wohnen | 1988 | 4x4 | 90000 | 360 | -2 | 675 | 0 | 400 | 3 | läuft allein |  |  |  | fehlt | Jede Wohnung hat eine Terrasse voller Pflanzen. In Wien-Alterlaa wachsen sie so bis in 40 Meter Höhe. |
| solarthermie | Solarthermie-Feld | Energie | 1988 | 4x4 | 12000 | 48 | -2 | 135 | 0 | 0 | 20 | kann hinein |  |  | Solarkollektoren | ja | Die Sonne macht warmes Wasser für die Stadt. |
| luftmess | Luftmessstation | Umwelt und Verkehr | 1988 | 2x2 | 6000 | 24 | 0 | 50 | 1 | 0 | 3 | läuft allein |  |  |  | ja | Sie misst den Dreck in der Luft und warnt bei Smog. Sauber machen müssen ihn andere. |
| froschteich | Froschteich | Freizeit | 1989 | 3x3 | 3500 | 14 | 0 | 0 | 2 | 0 | 1 | läuft allein |  |  |  | ja | Ein Zuhause für Frösche, Libellen und Vögel. Je mehr Arten, desto gesünder ist die Natur. |
| spielplatz | Spielplatz | Freizeit | 1989 | 2x2 | 5000 | 20 | 0 | 0 | 3 | 0 | 1 | läuft allein |  |  |  | ja | Klettern, rutschen, schaukeln: Kinder spielen draußen im Grünen. |

## 1990er: Sauber heizen, Altlasten wegräumen (49)

| id | Name | Art | ab Jahr | Größe | Preis € | Bautage | CO2 t | Einnahmen €/Monat | Zufriedenheit | Einwohner | Arbeitsplätze | Max | braucht Material | liefert Material | braucht Erfindung | Bild | Nutzen |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| entschwefelung | Rauchgas-Entschwefelung | Umwelt und Verkehr | 1990 | 2x2 | 13500 | 54 | 0 | 135 | 0 | 0 | 30 | kann hinein |  |  | Rauchgasfilter-Module | ja | Stoppt den sauren Regen aus dem Kraftwerk. |
| fernwaerme | Fernwärmenetz | Energie | 1990 | 2x2 | 21000 | 84 | -9 | 235 | 0 | 0 | 35 | kann hinein |  |  | Wärmetauscher | ja | Abwärme heizt ganze Straßen statt den Himmel. |
| maxhaus | Max' grünes Haus | Wohnen | 1990 | 2x2 | 40000 | 160 | -1 | 0 | 0 | 0 | 67 | läuft allein |  |  |  | ja | Max' Zuhause: gut gedämmt, Solarzellen, Wärmepumpe, Regentonne und Gründach. Das Dach hält Regen zurück und kühlt im Sommer. |
| niedrigblock | Niedrigenergie-Wohnblock | Wohnen | 1990 | 3x3 | 45000 | 180 | -3 | 350 | 0 | 150 | 3 | läuft allein |  |  |  | ja | Dicke Dämmung und dichte Fenster: Die Wohnungen brauchen viel weniger Heizung als alte Häuser. |
| technikwerk | Technikwerk | Fabriken und Gewerbe | 1990 | 3x3 | 36000 | 144 | 0 | 0 | 0 | 0 | 20 | kann hinein |  |  |  | ja | Dein eigenes Werk für Mechanik und Kunststoff: Motoren, Kessel, Recycler und Fahrzeuge. Dir bleibt doppelt so viel Gewinn. Zwei Aufträge, erweitert vier gleichzeitig. |
| handelsfirma | Import-Export-Firma | Fabriken und Gewerbe | 1990 | 3x3 | 16000 | 64 | 0 | 0 | 0 | 0 | 8 | kann hinein |  |  |  | ja | Einkäufer Marco besorgt Ware aus aller Welt und verkauft sie weiter. Die Preise verhandelst du. |
| verkaufsladen | Verkaufsladen | Einkaufen | 1990 | 3x3 | 12000 | 48 | 0 | 0 | 0 | 0 | 8 | kann hinein |  |  |  | ja | Deine Erfindungen direkt in der Stadt kaufen: kurze Wege, weniger Lieferwagen, weniger Verpackung. |
| radweg | Fahrradweg-Netz | Umwelt und Verkehr | 1990 | 2x2 | 7500 | 30 | -4 | 100 | 0 | 0 | 15 | kann hinein |  |  | Fahrrad-Dynamos | ja | Sichere Wege machen das Auto überflüssig. |
| kleinwasser | Kleinwasserkraftwerk | Energie | 1990 | 4x4 | 14000 | 56 | -8 | 300 | 0 | 0 | 18 | kann hinein |  |  |  | ja | Der Fluss macht Strom, Tag und Nacht. |
| bhkw | Blockheizkraftwerk | Energie | 1990 | 2x2 | 13000 | 52 | -4 | 200 | 0 | 0 | 22 | läuft allein |  |  | Wärmetauscher | ja | Macht Strom und Wärme aus demselben Brennstoff. |
| muelltrennung | Große Recyclinganlage | Umwelt und Verkehr | 1990 | 4x4 | 50000 | 200 | -4 | 200 | 0 | 0 | 83 | läuft allein |  |  | Kunststoff-Recycler | ja | Ein Sortierband trennt Papier, Glas, Metall und Kunststoff. Nur sortierter Müll kann wieder zu Neuem werden. |
| fahrradfabrik | Fahrradfabrik | Fabriken und Gewerbe | 1990 | 4x4 | 18000 | 72 | -3 | 335 | 0 | 0 | 30 | kann hinein | Stahl |  |  | ja | Jedes Rad von hier ersetzt viele Autofahrten. |
| anlegestelle | Anlegestelle | Freizeit | 1990 | 2x2 | 9000 | 36 | 0 | 300 | 4 | 0 | 4 | läuft allein |  |  |  | ja | Ausflüge vor der Haustür statt weit weg mit dem Auto. Erst fährt das Schiff mit Diesel, ab 2000 geht es mit Sonnenstrom. |
| weingarten | Weingarten | Versorgung | 1990 | 3x3 | 4000 | 16 | -1 | 65 | 0 | 0 | 3 | läuft allein |  |  |  | ja | Gras zwischen den Reben hält die Erde fest, wenn es stark regnet. |
| hopfenfeld | Hopfenfeld | Versorgung | 1990 | 3x3 | 4000 | 16 | -1 | 60 | 0 | 0 | 3 | läuft allein |  |  |  | ja | Hopfen klettert in einem Sommer 7 Meter hoch, an guten Tagen bis zu 30 cm. Eine Wurzel treibt viele Jahre lang neu aus. |
| badeanstalt | Badeanstalt | Freizeit | 1990 | 4x4 | 13000 | 52 | 0 | 216 | 5 | 0 | 10 | läuft allein |  |  |  | ja | Baden ohne weite Autofahrt. Das Wasser wird in der Badesaison regelmäßig auf Keime untersucht, die Sonne wärmt die Duschen. |
| freibad | Freibad | Freizeit | 1990 | 4x4 | 20000 | 80 | 0 | 235 | 5 | 0 | 33 | läuft allein |  |  |  | ja | Abkühlung im Sommer, das Wasser wärmt die Sonne. |
| trinkwasser | Trinkwasserwerk | Versorgung | 1990 | 2x2 | 19000 | 76 | -2 | 335 | 0 | 0 | 32 | läuft allein |  |  |  | ja | Sauberes Wasser aus dem Hahn statt aus Plastikflaschen. |
| staubfilter | Staubfilter-Anlage | Umwelt und Verkehr | 1991 | 2x2 | 12000 | 48 | 0 | 135 | 0 | 0 | 25 | kann hinein |  |  | Rauchgasfilter-Module | ja | Holt Staub und Ruß aus der Stadtluft. |
| parkride | Park-and-Ride-Bahnhof | Umwelt und Verkehr | 1991 | 4x4 | 24000 | 96 | -5 | 265 | 0 | 0 | 20 | kann hinein |  |  |  | ja | Autos bleiben draußen, alle fahren Bahn. |
| kino | Kino | Freizeit | 1991 | 2x2 | 14000 | 56 | 0 | 265 | 3 | 0 | 23 | läuft allein |  |  |  | ja | Ein Film für viele braucht weniger Strom als viele Fernseher. |
| weingut | Weingut | Versorgung | 1991 | 3x3 | 16000 | 64 | -1 | 300 | 2 | 0 | 12 | läuft allein |  |  |  | ja | Traubensaft und Wein vom Hügel nebenan. Die Schalen kommen als Dünger zurück in den Weingarten. |
| musikcafe | Musikcafé | Freizeit | 1991 | 2x2 | 9000 | 36 | 0 | 141 | 3 | 0 | 8 | läuft allein |  |  |  | ja | Musik, Säfte und Kuchen aus der Region. Viele kommen zu Fuß oder mit dem Rad. |
| restaurant | Bio-Restaurant | Freizeit | 1991 | 2x2 | 16000 | 64 | -1 | 300 | 3 | 0 | 27 | läuft allein |  |  |  | ja | Kocht mit Gemüse vom Biohof, fast ohne Abfall. |
| mhkw | Müllheizkraftwerk | Energie | 1992 | 4x4 | 30500 | 122 | -4 | 465 | 0 | 0 | 51 | läuft allein |  |  |  | ja | Restmüll wird zu Wärme statt zu einer Müllhalde. |
| holzsiedlung | Holzhaus-Siedlung | Wohnen | 1992 | 4x4 | 20000 | 80 | -3 | 400 | 0 | 100 | 3 | läuft allein |  |  |  | ja | Holz speichert CO2 in jeder Wand. |
| almjause | Jausenstation | Freizeit | 1992 | 2x2 | 11000 | 44 | -1 | 166 | 3 | 0 | 5 | läuft allein |  |  |  | ja | Käse und Milch kommen von den Kühen nebenan. Das spart Lastwagen-Fahrten und Verpackung. |
| brauerei | Brauerei | Versorgung | 1992 | 3x3 | 20000 | 80 | -2 | 375 | 2 | 0 | 25 | läuft allein |  |  |  | ja | Limonade und Bier in Pfandflaschen. Was vom Getreide übrig bleibt, der Treber, füttert die Kühe in der Nähe. |
| sportplatz | Sportplatz | Freizeit | 1992 | 4x4 | 12000 | 48 | 0 | 100 | 4 | 0 | 5 | läuft allein |  |  |  | ja | Bewegung und Verein halten gesund und bringen alle zusammen. |
| theater | Theater | Freizeit | 1992 | 3x3 | 24000 | 96 | 0 | 265 | 5 | 0 | 40 | läuft allein |  |  |  | ja | Große Geschichten live auf der Bühne, für Jung und Alt. |
| flusskraft | Großes Flusskraftwerk | Energie | 1993 | 4x4 | 32000 | 128 | -24 | 1000 | 0 | 0 | 30 | läuft allein |  |  |  | ja | Bessere Turbinen holen viel mehr Strom aus dem Fluss. Die Fischtreppe lässt Fische vorbeischwimmen. |
| gruendach | Gründach-Siedlung | Wohnen | 1993 | 3x3 | 11000 | 44 | -3 | 165 | 0 | 0 | 18 | läuft allein |  |  | Wärmedämm-Platten | ja | Wiesen auf dem Dach kühlen und halten Regen fest. |
| tanzlokal | Tanzlokal | Freizeit | 1993 | 3x3 | 15000 | 60 | 0 | 266 | 4 | 0 | 15 | läuft allein |  |  |  | ja | Dicke Wände und Fenster halten die Musik drinnen, damit die Nachbarn schlafen können. Lärm macht auf Dauer krank. |
| obsthof | Obsthof mit Imkerei | Versorgung | 1993 | 4x4 | 15000 | 60 | -2 | 300 | 0 | 0 | 25 | läuft allein |  |  |  | ja | Bienen bestäuben Bäume und Felder, und es gibt Honig. |
| ziegelhochhaus | Ziegel-Hochhaus | Wohnen | 1994 | 3x3 | 82000 | 328 | -3 | 615 | 0 | 280 | 3 | läuft allein |  |  |  | fehlt | Läden unten, Wohnungen oben: Viele Wege gehen zu Fuß. Dicke Ziegelwände und gute Fenster halten warm. |
| wind | Windrad | Energie | 1994 | 4x4 | 9000 | 36 | -5 | 135 | 0 | 0 | 15 | kann hinein |  |  | Kleinwindräder | ja | Sauberer Strom, solange der Wind weht. |
| altlasten | Altlasten-Sanierung | Umwelt und Verkehr | 1994 | 4x4 | 26500 | 106 | -4 | 400 | 0 | 0 | 44 | läuft allein |  |  |  | ja | Reinigt vergifteten Boden aus der Industriezeit. |
| naturkaufhaus | Natur-Kaufhaus | Einkaufen | 1994 | 3x3 | 22000 | 88 | -2 | 440 | 0 | 0 | 37 | läuft allein |  |  |  | ja | Kleidung und Möbel ohne Gift und mit fairem Lohn. |
| stadtpark | Stadtpark mit Café | Freizeit | 1994 | 4x4 | 15000 | 60 | -2 | 100 | 5 | 0 | 6 | läuft allein |  |  |  | ja | Bäume kühlen die Stadt, und alle finden einen Platz im Schatten. |
| gartenblock | Garten-Wohnblock | Wohnen | 1995 | 3x3 | 50000 | 200 | -4 | 375 | 0 | 120 | 3 | läuft allein |  |  |  | ja | Solarstrom vom Dach, Regentonne, Gemüsebeete und viele Fahrradplätze: So wohnt man sparsam. |
| daemmung | Altbau-Dämmung | Wohnen | 1995 | 2x2 | 15500 | 62 | -4 | 235 | 0 | 0 | 26 | läuft allein |  |  | Wärmedämm-Platten | ja | Alte Häuser brauchen nur noch halb so viel Wärme. |
| sonnenhaus | Sonnen-Wohnhaus | Wohnen | 1995 | 2x2 | 24000 | 96 | -3 | 480 | 0 | 150 | 3 | läuft allein |  |  |  | ja | Viele Wohnungen teilen sich Sonnenwärme vom Dach. |
| forschungshalle | Max' Forschungshalle (Windkanal) | Fabriken und Gewerbe | 1996 | 4x4 | 25000 | 100 | -1 | 0 | 0 | 0 | Forscher nach Wahl | kann hinein |  |  |  | ja | Max' eigenes Labor mit Windkanal: erst im Kleinen testen, dann bauen. So wird weniger verschwendet. |
| biomasse | Biomasse-Heizwerk | Energie | 1996 | 2x2 | 19500 | 78 | -5 | 300 | 0 | 0 | 33 | kann hinein | Holz |  | Pelletpressen | ja | Heizt mit Holzresten statt mit Kohle. |
| sbahn | Moderner Bahnhof | Umwelt und Verkehr | 1996 | 5x5 | 33000 | 132 | -6 | 500 | 0 | 0 | 55 | läuft allein |  |  |  | ja | Ein Zug ersetzt Hunderte Autos. |
| bibliothek | Stadtbibliothek | Freizeit | 1996 | 3x3 | 17000 | 68 | -1 | 65 | 4 | 0 | 28 | läuft allein |  |  |  | ja | Bücher teilen statt kaufen, das spart Papier und Geld. |
| auwald | Auwald-Renaturierung | Umwelt und Verkehr | 1997 | 5x5 | 15500 | 62 | -3 | 235 | 0 | 0 | 26 | läuft allein |  |  |  | ja | Schützt vor Hochwasser und gibt Tieren ein Zuhause. |
| windpark | Windpark | Energie | 1997 | 6x6 | 32000 | 128 | -8 | 500 | 0 | 0 | 53 | läuft allein |  |  |  | ja | Drei Windräder ersetzen viele Waggons Kohle. |
| solardach | Solardach-Programm | Energie | 1999 | 3x3 | 19500 | 78 | -4 | 300 | 0 | 0 | 33 | läuft allein |  |  | Solarmodule | ja | Viele Dächer werden zu kleinen Kraftwerken. |

## 2000er: Sonne, Wind und Erdwärme (34)

| id | Name | Art | ab Jahr | Größe | Preis € | Bautage | CO2 t | Einnahmen €/Monat | Zufriedenheit | Einwohner | Arbeitsplätze | Max | braucht Material | liefert Material | braucht Erfindung | Bild | Nutzen |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| maxvilla | Max' Zukunftshaus mit Geheimlabor | Wohnen | 2000 | 4x4 | 25000 | 100 | -2 | 0 | 0 | 0 | 42 | läuft allein |  |  |  | ja | Sehr modern und grün: Solardach, Holz, Wärmepumpe. Im Keller liegt Max' Geheimlabor. |
| passivblock | Passivhaus-Wohnblock | Wohnen | 2000 | 3x3 | 60000 | 240 | -5 | 450 | 0 | 160 | 3 | läuft allein |  |  |  | ja | Passivhaus: so gut gedämmt, dass Sonne, Menschen und Geräte fast zum Heizen reichen. |
| sendeturm | Aussichts- und Sendeturm | Freizeit | 2000 | 3x3 | 48000 | 192 | 0 | 600 | 5 | 0 | 18 | läuft allein |  |  |  | fehlt | Von der Plattform siehst du, wie grün die Stadt geworden ist. Messgeräte prüfen oben Wind und Luft, und im Nistkasten brüten Falken. |
| zentrallager | Zentrallager, vollautomatisch | Fabriken und Gewerbe | 2000 | 4x4 | 30000 | 120 | 0 | 0 | 0 | 0 | 5 | kann hinein |  |  |  | ja | 200 Plätze, Roboter-Kräne holen die Ware. Hohe Regale brauchen weniger Boden, beim Bremsen gewinnen die Kräne Strom zurück. |
| gaskombi | Gas-Kombikraftwerk | Energie | 2000 | 4x4 | 44000 | 176 | -7 | 665 | 0 | 0 | 73 | läuft allein |  |  | Brennwertkessel | ja | Halb so viel CO2 wie Kohle: eine Brücke zum Ökostrom. |
| biogas | Biogasanlage | Energie | 2000 | 3x3 | 16500 | 66 | -7 | 265 | 0 | 0 | 28 | läuft allein |  |  |  | ja | Macht aus Mist und Speiseresten Energie. |
| solarfabrik | Solarmodul-Fabrik | Fabriken und Gewerbe | 2000 | 4x4 | 34000 | 136 | -4 | 665 | 0 | 0 | 57 | kann hinein | Glas und Elektronik |  |  | ja | Baut die Module für tausend Dächer. |
| vergnuegungspark | Vergnügungspark | Freizeit | 2000 | 6x6 | 60000 | 240 | 0 | 1000 | 8 | 0 | 100 | läuft allein |  |  |  | ja | Riesenrad und Achterbahn fahren mit Ökostrom. |
| pellet | Pelletheizwerk | Energie | 2001 | 2x2 | 12500 | 50 | -5 | 200 | 0 | 0 | 21 | kann hinein | Holz |  |  | ja | Wärme aus Sägespänen der Region. |
| gewerbepark | Grüner Gewerbepark | Fabriken und Gewerbe | 2001 | 6x6 | 36000 | 144 | -3 | 720 | 0 | 0 | 60 | läuft allein |  |  |  | ja | Viele Firmen teilen sich Wärme, Strom und Parkplätze. |
| windradfabrik | Windrad-Fabrik | Fabriken und Gewerbe | 2001 | 5x5 | 38000 | 152 | -6 | 760 | 0 | 0 | 63 | kann hinein | Stahl und Kunststoff |  |  | ja | Hier entstehen Flügel und Türme für saubere Energie. |
| almsolar | Solarhütte | Freizeit | 2001 | 2x2 | 12000 | 48 | -2 | 166 | 3 | 0 | 4 | läuft allein |  |  |  | ja | Hier herauf führt kein Stromkabel. Solarzellen und Batterie ersetzen den lauten Dieselmotor. |
| eiscafe | Eiscafé | Freizeit | 2001 | 2x2 | 8000 | 32 | 0 | 160 | 2 | 0 | 13 | läuft allein |  |  |  | ja | Eis mit Obst aus der Region, in der Waffel statt im Plastikbecher. |
| erdwaerme | Erdwärme-Heizwerk | Energie | 2002 | 2x2 | 28500 | 114 | -6 | 465 | 0 | 0 | 48 | läuft allein |  |  |  | ja | Holt Wärme aus der Tiefe, bei jedem Wetter. |
| forschungszentrum | Forschungszentrum | Fabriken und Gewerbe | 2002 | 4x4 | 40000 | 160 | -2 | 400 | 0 | 0 | 67 | kann hinein |  |  |  | ja | Viele kluge Köpfe: Alle Erfindungen sind 25 % schneller fertig. |
| gewaechshaus | Solar-Gewächshäuser | Versorgung | 2002 | 3x3 | 30000 | 120 | -5 | 565 | 0 | 0 | 50 | läuft allein |  |  |  | ja | Tomaten im Winter, geheizt nur mit Sonne und Abwärme. |
| offshore | Offshore-Windpark | Energie | 2003 | 4x4 | 24500 | 98 | -10 | 400 | 0 | 0 | 41 | läuft allein |  |  |  | ja | Auf dem Meer weht der Wind fast immer. |
| solarsiedlung | Solarsiedlung | Wohnen | 2003 | 4x4 | 28000 | 112 | -5 | 520 | 0 | 120 | 3 | läuft allein |  |  |  | ja | Jedes Dach macht Strom, der Rest geht ins Netz. |
| tierpark | Tierpark | Freizeit | 2003 | 5x5 | 35000 | 140 | -2 | 435 | 6 | 0 | 58 | läuft allein |  |  |  | ja | Schützt bedrohte Tiere und zeigt, warum Natur wichtig ist. |
| solarhochhaus | Solar-Hochhaus | Wohnen | 2004 | 3x3 | 105000 | 365 | -6 | 787 | 0 | 300 | 3 | läuft allein |  |  |  | fehlt | Auch die Wände machen Strom: Solarzellen an der Fassade fangen die tiefe Wintersonne ein. |
| gruencenter | Grünes Einkaufszentrum | Einkaufen | 2004 | 6x6 | 42000 | 168 | -4 | 840 | 0 | 0 | 70 | läuft allein |  |  |  | ja | Alles an einem Ort, geheizt mit Erdwärme. |
| passivhaus | Passivhaus-Siedlung | Wohnen | 2005 | 4x4 | 18500 | 74 | -7 | 300 | 0 | 0 | 31 | läuft allein |  |  |  | ja | Häuser, die fast ohne Heizung warm bleiben. |
| emissionsamt | Emissionshandel-Büro | Umwelt und Verkehr | 2005 | 2x2 | 10000 | 40 | -3 | 165 | 0 | 0 | 17 | läuft allein |  |  |  | ja | Wer CO2 macht, muss dafür bezahlen. |
| biodiesel | Biodiesel-Tankstelle | Energie | 2006 | 2x2 | 10000 | 40 | -3 | 165 | 0 | 0 | 17 | läuft allein |  |  |  | ja | Treibstoff aus Altöl und Pflanzen. |
| solarthermiegross | Solarthermie-Großanlage | Energie | 2006 | 3x3 | 20500 | 82 | -5 | 335 | 0 | 0 | 34 | läuft allein |  |  |  | ja | Sonnenwärme für ein ganzes Viertel. |
| reparaturhaus | Reparatur- und Second-Hand-Haus | Einkaufen | 2006 | 2x2 | 11000 | 44 | -2 | 220 | 0 | 0 | 18 | läuft allein |  |  |  | ja | Reparieren statt wegwerfen. |
| museum | Mitmach-Museum | Freizeit | 2006 | 3x3 | 28000 | 112 | 0 | 300 | 4 | 0 | 47 | läuft allein |  |  |  | ja | Hier darf man alles anfassen und ausprobieren. |
| niedrigschule | Niedrigenergie-Schule | Umwelt und Verkehr | 2007 | 3x3 | 18500 | 74 | -4 | 300 | 0 | 0 | 31 | läuft allein |  |  |  | ja | Lernen in frischer Luft mit wenig Energie. |
| solarturm | Solarturm-Kraftwerk | Energie | 2007 | 5x5 | 44000 | 176 | -10 | 700 | 0 | 0 | 73 | läuft allein |  |  |  | ja | Hunderte Spiegel bündeln die Sonne und machen Dampf. |
| solar | Solarpark | Energie | 2008 | 5x5 | 24500 | 98 | -7 | 400 | 0 | 0 | 41 | läuft allein |  |  |  | ja | Tausende Module liefern Strom ohne Abgase. |
| kunststoffwerk | Kunststoff-Recycling-Fabrik | Fabriken und Gewerbe | 2008 | 3x3 | 30000 | 120 | -6 | 565 | 0 | 0 | 50 | läuft allein |  | Kunststoff |  | ja | Aus alten Flaschen wird neues Material. |
| carsharing | Car-Sharing-Zentrale | Umwelt und Verkehr | 2009 | 2x2 | 8000 | 32 | -2 | 135 | 0 | 0 | 13 | läuft allein |  |  |  | ja | Ein geteiltes Auto ersetzt zehn eigene. |
| urbangarden | Stadtgarten-Netz | Versorgung | 2009 | 2x2 | 8000 | 32 | -2 | 135 | 0 | 0 | 13 | läuft allein |  |  |  | ja | Frisches Gemüse ohne Lastwagen und Plastik. |
| oekoclub | Öko-Tanzclub | Freizeit | 2009 | 3x3 | 24000 | 96 | -2 | 433 | 5 | 0 | 20 | läuft allein |  |  |  | ja | Der Boden macht aus Tanzschritten ein wenig Strom für die Lichter. So einen Club gab es 2008 in Rotterdam. |

## 2010er: Speichern, teilen, vernetzen (24)

| id | Name | Art | ab Jahr | Größe | Preis € | Bautage | CO2 t | Einnahmen €/Monat | Zufriedenheit | Einwohner | Arbeitsplätze | Max | braucht Material | liefert Material | braucht Erfindung | Bild | Nutzen |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| klimablock | Klima-Wohnblock | Wohnen | 2010 | 3x3 | 75000 | 300 | -7 | 550 | 0 | 180 | 3 | läuft allein |  |  |  | ja | Sehr gut gedämmt, Solarzellen und Gründach: Das Haus braucht wenig Energie und macht selbst Strom. |
| buergersolar | Bürger-Solardächer | Energie | 2010 | 2x2 | 17000 | 68 | -6 | 265 | 0 | 0 | 28 | läuft allein |  |  |  | ja | Alle machen mit und verdienen am Sonnenstrom. |
| plusenergiehaus | Plusenergie-Häuser | Wohnen | 2011 | 2x2 | 22000 | 88 | -4 | 240 | 0 | 60 | 3 | läuft allein |  |  |  | ja | Machen mehr Energie, als die Familien brauchen. |
| passivhochhaus | Passiv-Hochhaus | Wohnen | 2012 | 3x3 | 120000 | 365 | -7 | 900 | 0 | 320 | 3 | läuft allein |  |  |  | fehlt | Dick gedämmt und mit frischer Luft ohne Wärmeverlust. In Freiburg braucht so ein umgebautes Hochhaus nur noch ein Fünftel der Heizung. |
| smartgrid | Smart-Grid-Quartier | Energie | 2012 | 2x2 | 38000 | 152 | -6 | 600 | 0 | 0 | 63 | läuft allein |  |  |  | ja | Strom fließt genau dorthin, wo er gebraucht wird. |
| kletterhalle | Kletterhalle | Freizeit | 2012 | 3x3 | 26000 | 104 | -1 | 335 | 4 | 0 | 43 | läuft allein |  |  |  | ja | Eine alte Fabrikhalle wird zum Sportplatz für jedes Wetter. |
| pumpspeicher | Pumpspeicher-Kraftwerk | Energie | 2013 | 4x4 | 52000 | 208 | -7 | 835 | 0 | 0 | 87 | läuft allein |  |  |  | ja | Ein See auf dem Berg speichert Ökostrom. |
| waermepumpe | Wärmepumpen-Siedlung | Wohnen | 2013 | 4x4 | 21000 | 84 | -7 | 335 | 0 | 0 | 35 | läuft allein |  |  |  | ja | Ein ganzes Viertel heizt mit Luft und Erde. |
| bikesharing | Bike-Sharing-Netz | Umwelt und Verkehr | 2014 | 2x2 | 10500 | 42 | -2 | 165 | 0 | 0 | 18 | läuft allein |  |  |  | ja | An jeder Ecke steht ein Leihrad. |
| ledstrasse | LED-Straßenbeleuchtung | Energie | 2014 | 2x2 | 12500 | 50 | -3 | 200 | 0 | 0 | 21 | läuft allein |  |  |  | ja | Helle Straßen mit einem Viertel des Stroms. |
| unverpackt | Unverpackt-Laden | Einkaufen | 2014 | 2x2 | 13000 | 52 | -3 | 260 | 0 | 0 | 22 | läuft allein |  |  |  | ja | Einkaufen mit eigenen Gläsern, ganz ohne Plastik. |
| eautowerk | E-Auto-Werk | Fabriken und Gewerbe | 2014 | 5x5 | 56000 | 224 | -9 | 1120 | 0 | 0 | 93 | kann hinein | Stahl und Elektronik |  |  | ja | Baut Autos ohne Auspuff, mit Strom vom eigenen Dach. |
| klimazentrale | Klimaschutz-Zentrale | Umwelt und Verkehr | 2015 | 2x2 | 14500 | 58 | -2 | 235 | 0 | 0 | 24 | läuft allein |  |  |  | ja | Plant und prüft den Weg zu CO2 null. |
| holzhochhaus | Holz-Hochhaus | Wohnen | 2015 | 2x2 | 32000 | 128 | -6 | 640 | 0 | 180 | 3 | läuft allein |  |  |  | ja | Zehn Stockwerke aus Holz statt aus Beton. |
| konzertbuehne | Konzertbühne im Park | Freizeit | 2015 | 4x4 | 30000 | 120 | 0 | 400 | 5 | 0 | 50 | läuft allein |  |  |  | ja | Musik unter freiem Himmel mit Strom aus Sonnenzellen. |
| speicher | Batteriespeicher | Energie | 2016 | 3x3 | 31500 | 126 | -8 | 500 | 0 | 0 | 53 | läuft allein |  |  |  | ja | Hebt Sonnenstrom für die Nacht auf. |
| biomethan | Biomethan-Anlage | Energie | 2016 | 2x2 | 29500 | 118 | -6 | 465 | 0 | 0 | 49 | läuft allein |  |  |  | ja | Grünes Gas für Busse und Heizungen. |
| klimapark | Klima-Gewerbepark | Fabriken und Gewerbe | 2016 | 5x5 | 50000 | 200 | -7 | 1000 | 0 | 0 | 83 | läuft allein |  |  |  | ja | Büros und Werkstätten, die keinen Strom einkaufen müssen. |
| fassadengruen | Fassadenbegrünung | Umwelt und Verkehr | 2017 | 2x2 | 14500 | 58 | -2 | 235 | 0 | 0 | 24 | läuft allein |  |  |  | ja | Grüne Wände kühlen die Stadt im Sommer. |
| dachparkcenter | Shopping-Center mit Dachpark | Einkaufen | 2017 | 6x6 | 54000 | 216 | -6 | 1080 | 0 | 0 | 90 | läuft allein |  |  |  | ja | Unten einkaufen, oben im Park spielen. |
| ladepark | E-Ladepark | Umwelt und Verkehr | 2018 | 3x3 | 25000 | 100 | -6 | 400 | 0 | 0 | 42 | läuft allein |  |  |  | ja | Viele E-Autos laden schnell mit Ökostrom. |
| aquaponik | Fisch-und-Gemüse-Farm | Versorgung | 2018 | 3x3 | 34000 | 136 | -6 | 665 | 0 | 0 | 57 | läuft allein |  |  |  | ja | Fischwasser düngt das Gemüse: 90 % weniger Wasser. |
| repowering | Windpark-Repowering | Energie | 2019 | 3x3 | 33500 | 134 | -7 | 535 | 0 | 0 | 56 | läuft allein |  |  |  | ja | Ein neues Windrad ersetzt drei alte. |
| batteriefabrik | Batteriefabrik | Fabriken und Gewerbe | 2019 | 5x5 | 60000 | 240 | -10 | 1165 | 0 | 0 | 100 | kann hinein | Kunststoff und Elektronik |  |  | ja | Speicher für Sonne und Wind, gebaut mit Ökostrom. |

## 2020er: Wasserstoff, Wälder, Kreislauf (21)

| id | Name | Art | ab Jahr | Größe | Preis € | Bautage | CO2 t | Einnahmen €/Monat | Zufriedenheit | Einwohner | Arbeitsplätze | Max | braucht Material | liefert Material | braucht Erfindung | Bild | Nutzen |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| wasserstoff | Wasserstoff-Anlage | Energie | 2020 | 3x3 | 34000 | 136 | -9 | 680 | 0 | 0 | 57 | läuft allein |  |  |  | ja | Macht aus Ökostrom einen sauberen Brennstoff. |
| h2tankstelle | H2-Tankstelle | Umwelt und Verkehr | 2020 | 2x2 | 13500 | 54 | -3 | 270 | 0 | 0 | 23 | läuft allein |  |  |  | ja | Lastwagen und Busse tanken Wasserstoff. |
| grosswp | Großwärmepumpe-Fernwärme | Energie | 2021 | 3x3 | 39500 | 158 | -8 | 790 | 0 | 0 | 66 | läuft allein |  |  |  | ja | Holt Wärme aus dem Fluss für die ganze Stadt. |
| klimahaus | Mehrgenerationen-Klimahaus | Wohnen | 2021 | 4x4 | 42000 | 168 | -5 | 800 | 0 | 160 | 3 | läuft allein |  |  |  | ja | Jung und Alt teilen sich Garten, Küche und Energie. |
| zwillingsturm | Zwillingstürme mit Garten-Brücke | Wohnen | 2022 | 4x4 | 180000 | 365 | -9 | 1350 | 0 | 480 | 3 | läuft allein |  |  |  | fehlt | Zwei Türme teilen sich Wärmepumpe, Werkstatt, Leihräder und einen Garten auf der Brücke. Teilen spart Platz und Geld. |
| stadtwald | Stadtwald | Umwelt und Verkehr | 2022 | 5x5 | 22500 | 90 | -7 | 450 | 0 | 0 | 38 | läuft allein |  |  |  | ja | Bindet CO2, kühlt und ist für alle da. |
| riesenwindrad | Riesen-Windrad | Energie | 2022 | 3x3 | 46000 | 184 | -9 | 735 | 0 | 0 | 77 | läuft allein |  |  |  | ja | Ein einziges Windrad für 20.000 Menschen. |
| dachrestaurant | Dachgarten-Restaurant | Freizeit | 2022 | 2x2 | 32000 | 128 | -1 | 535 | 4 | 0 | 53 | läuft allein |  |  |  | ja | Das Gemüse wächst direkt neben dem Tisch. |
| tinyforest | Mini-Wald-Netz | Umwelt und Verkehr | 2023 | 2x2 | 5500 | 22 | -2 | 110 | 0 | 0 | 9 | läuft allein |  |  |  | ja | Kleine dichte Wälder wachsen zehnmal so schnell. |
| waermespeicher | Wärmespeicher-Großanlage | Energie | 2023 | 2x2 | 34000 | 136 | -6 | 680 | 0 | 0 | 57 | läuft allein |  |  |  | ja | Hebt Sommerwärme bis in den Winter auf. |
| wpfabrik | Wärmepumpen-Fabrik | Fabriken und Gewerbe | 2023 | 3x3 | 44000 | 176 | -7 | 880 | 0 | 0 | 73 | kann hinein | Stahl und Elektronik |  |  | ja | Für jede Heizung von hier geht ein Ölkessel in Rente. |
| agripv | Agri-PV-Feld | Energie | 2024 | 5x5 | 28500 | 114 | -8 | 570 | 0 | 0 | 48 | läuft allein |  |  |  | ja | Strom und Ernte vom selben Feld. |
| modulhaus | Holz-Modulhäuser | Wohnen | 2024 | 3x3 | 40000 | 160 | -6 | 680 | 0 | 150 | 3 | läuft allein |  |  |  | ja | In zwei Wochen aufgebaut und später wieder zerlegbar. |
| batterierecycling | Batterie-Recycling-Werk | Fabriken und Gewerbe | 2025 | 3x3 | 51000 | 204 | -7 | 1020 | 0 | 0 | 85 | läuft allein |  | Elektronik |  | ja | Holt Lithium und Kobalt aus alten Akkus zurück. |
| nullmuell | Null-Müll-Kaufhaus | Einkaufen | 2025 | 4x4 | 48000 | 192 | -6 | 960 | 0 | 0 | 80 | läuft allein |  |  |  | ja | Alles ist gebraucht, geliehen oder voll recycelbar. |
| carport | Solar-Carport-Park | Energie | 2026 | 3x3 | 17000 | 68 | -3 | 340 | 0 | 0 | 28 | läuft allein |  |  |  | ja | Parkplätze mit Solardach laden die Autos. |
| gruenlogistik | Grünes Logistikzentrum | Fabriken und Gewerbe | 2026 | 6x6 | 58000 | 232 | -8 | 1160 | 0 | 0 | 97 | läuft allein |  |  |  | ja | Pakete fahren mit Lastenrad und E-Laster. |
| kreislauf | Kreislauf-Fabrik | Fabriken und Gewerbe | 2027 | 4x4 | 45500 | 182 | -10 | 910 | 0 | 0 | 76 | läuft allein |  |  |  | ja | Hier wird nichts weggeworfen, alles wird wieder neu. |
| h2stahl | Wasserstoff-Stahlwerk | Fabriken und Gewerbe | 2028 | 5x5 | 90500 | 362 | -13 | 1810 | 0 | 0 | 151 | läuft allein |  | Stahl |  | ja | Stahl ohne Kohle: ein riesiger Schritt fürs Klima. |
| hybridkraftwerk | Wind-Sonne-Speicher-Kraftwerk | Energie | 2028 | 5x5 | 66000 | 264 | -13 | 1135 | 0 | 0 | 110 | läuft allein |  |  |  | ja | Liefert Tag und Nacht Ökostrom, bei jedem Wetter. |
| moor | Moor-Renaturierung | Umwelt und Verkehr | 2029 | 3x3 | 20500 | 82 | -6 | 410 | 0 | 0 | 34 | läuft allein |  |  |  | ja | Nasse Moore speichern mehr CO2 als Wälder. |

## 2030er: Die Öko-Metropole (19)

| id | Name | Art | ab Jahr | Größe | Preis € | Bautage | CO2 t | Einnahmen €/Monat | Zufriedenheit | Einwohner | Arbeitsplätze | Max | braucht Material | liefert Material | braucht Erfindung | Bild | Nutzen |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| co2filter | CO2-Filteranlage | Umwelt und Verkehr | 2030 | 2x2 | 18500 | 74 | -8 | 370 | 0 | 0 | 31 | läuft allein |  |  |  | ja | Saugt CO2 direkt aus der Luft. |
| algen | Algen-Bioreaktor-Fassade | Umwelt und Verkehr | 2030 | 2x2 | 21500 | 86 | -6 | 430 | 0 | 0 | 36 | läuft allein |  |  |  | ja | Algen in der Fassade fressen CO2. |
| druckhaus | Häuser aus dem 3D-Drucker | Wohnen | 2030 | 2x2 | 36000 | 144 | -3 | 360 | 0 | 80 | 3 | läuft allein |  |  |  | ja | Gedruckt aus Lehm der Region, fast ohne Abfall. |
| geothermie | Geothermie-Kraftwerk | Energie | 2031 | 3x3 | 24500 | 98 | -8 | 490 | 0 | 0 | 41 | läuft allein |  |  |  | ja | Strom und Wärme aus der heißen Tiefe. |
| waldturm | Vertikaler Wald | Wohnen | 2031 | 4x4 | 62000 | 248 | -6 | 1240 | 0 | 200 | 3 | läuft allein |  |  |  | ja | Ein Wohnturm mit tausend Bäumen auf den Balkonen. |
| erlebnisbad | Solar-Erlebnisbad | Freizeit | 2031 | 5x5 | 65000 | 260 | -1 | 365 | 7 | 0 | 108 | läuft allein |  |  |  | ja | Rutschen und Palmen, geheizt nur mit Sonne und Erdwärme. |
| co2speicher | CO2-Untergrundspeicher | Umwelt und Verkehr | 2032 | 2x2 | 27000 | 108 | -9 | 540 | 0 | 0 | 45 | läuft allein |  |  |  | ja | Presst CO2 tief unter die Erde, für immer. |
| co2fabrik | CO2-Baustoff-Fabrik | Fabriken und Gewerbe | 2032 | 3x3 | 64000 | 256 | -8 | 500 | 0 | 0 | 107 | läuft allein |  |  |  | ja | Macht aus CO2 aus der Luft feste Ziegel. |
| vertfarm | Vertikal-Farm-Hochhaus | Versorgung | 2033 | 3x3 | 18500 | 74 | -5 | 370 | 0 | 0 | 31 | läuft allein |  |  |  | ja | Salat auf 20 Stockwerken spart Fläche und Wasser. |
| supratrasse | Supraleiter-Stromtrasse | Energie | 2033 | 2x2 | 36500 | 146 | -7 | 730 | 0 | 0 | 61 | läuft allein |  |  |  | ja | Bringt Ökostrom ohne Verlust durchs Land. |
| marktgarten | Shopping-Garten | Einkaufen | 2033 | 5x5 | 68000 | 272 | -6 | 700 | 0 | 0 | 113 | läuft allein |  |  |  | ja | Läden unter einer Glaskuppel voller Pflanzen. |
| fusion | Fusionskraftwerk | Energie | 2034 | 5x5 | 61000 | 244 | -16 | 1220 | 0 | 0 | 102 | läuft allein |  |  |  | ja | Die Kraft der Sonne: fast unendlich saubere Energie. |
| hoehenwind | Höhenwind-Kraftwerk | Energie | 2034 | 3x3 | 70000 | 280 | -10 | 535 | 0 | 0 | 117 | läuft allein |  |  |  | ja | Fliegende Windräder ernten den starken Wind ganz oben. |
| entsalzung | Solar-Meerwasser-Entsalzung | Versorgung | 2035 | 4x4 | 24500 | 98 | -4 | 490 | 0 | 0 | 41 | läuft allein |  |  |  | ja | Trinkwasser aus dem Meer, nur mit Sonnenkraft. |
| oepnv | Autonomes ÖPNV-Zentrum | Umwelt und Verkehr | 2036 | 3x3 | 27000 | 108 | -5 | 540 | 0 | 0 | 45 | läuft allein |  |  |  | ja | Busse und Bahnen kommen genau, wenn man sie braucht. |
| klimaviertel | Klimaneutrales Stadtviertel | Wohnen | 2036 | 6x6 | 85000 | 340 | -10 | 1700 | 0 | 500 | 3 | läuft allein |  |  |  | ja | Wohnen, arbeiten, einkaufen: alles zu Fuß und ohne CO2. |
| smartcity | Smart-City-Zentrale | Umwelt und Verkehr | 2037 | 3x3 | 30500 | 122 | -6 | 610 | 0 | 0 | 51 | läuft allein |  |  |  | ja | Die Stadt spart Energie ganz von allein. |
| raumsolar | Weltraum-Solar-Empfang | Energie | 2038 | 4x4 | 76500 | 306 | -13 | 1530 | 0 | 0 | 128 | läuft allein |  |  |  | ja | Empfängt Sonnenstrom aus dem Weltall. |
| energieinsel | Bürger-Energie-Insel | Energie | 2039 | 4x4 | 34000 | 136 | -6 | 680 | 0 | 0 | 57 | läuft allein |  |  |  | ja | Das Viertel versorgt sich komplett selbst. |
