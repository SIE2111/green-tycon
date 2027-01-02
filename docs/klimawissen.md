# Klimawissen im Spiel

Leitlinie: Das Spiel lehrt Umwelt, Klima und Nachhaltigkeit. Was als echt erzählt wird, muss stimmen.
Erfundenes und Zukunft werden im Text so genannt. Alles steht in `scripts/Klima.gd`.

## Was die Kinder lernen

1. **Luftschmutz und CO2 sind zweierlei.** Filter holen Staub, Ruß und Gase aus dem Rauch, aber kein CO2.
2. **Drei Kennzahlen müssen runter:** CO2 (Klima), Feinstaub (Gesundheit), Restmüll (Rohstoffe). Zwei müssen rauf: sauberes Wasser, sauberer Strom. Im Code rechnen Feinstaub aus „luft“ und Restmüll aus „recycling“ (`Klima.ROH`).
3. **Forschung baut aufeinander auf:** acht Technik-Linien. Je erfundenem Schritt davor forscht Max 10 % schneller (höchstens 30 %).
4. **Echte Klimageschichte:** K.I. meldet sich im passenden Jahr, alles steht im Fenster „Klima“ zum Nachlesen.
5. **Quiz:** Zu jedem Ereignis stellt K.I. eine Frage. Falsch ist nicht schlimm: Man darf weiter raten, danach kommt immer eine Erklärung.
   200 € gibt es nur für die richtige erste Antwort. Verpasste Fragen stehen im Fenster „Klima“.

## Vereinfacht oder fürs Spiel festgelegt

- Prozentwerte der Stadt, Wirkung und Preise der Filter und Gebäude, Jahre mancher Erfindungen.
- CO2 der Stadt in Tonnen ist eine Spielzahl, keine echte Bilanz.
- Der CO2-Wäscher fängt die Hälfte des CO2 und kostet im Spiel keine Energie (in echt viel).
- Feinstaub wird aus demselben Schmutz wie „Saubere Luft“ gerechnet: 10 + 90 × Smog, also etwa 100 µg im Jahr 1980 und 10 µg in der sauberen Stadt.
- Restmüll je Einwohner wird aus dem Recycling-Anteil gerechnet: 10 % = 240 kg, 60 % = etwa 129 kg. Der Startwert 1980 ist der echte Wert von 1985.
- Fusion 2034 ist erfunden, der Text im Spiel sagt das.

## Quellen

- Wasserkraft: Neuere Turbinen holen mehr Strom aus demselben Fluss; viel mögliches Potenzial steckt im Modernisieren alter Anlagen. Fischaufstieg und Fischschutz gehören dazu, Turbinen können Fische tödlich verletzen. Quelle: Umweltbundesamt, https://www.umweltbundesamt.de/themen/wasser/fluesse/nutzung-belastungen/nutzung-von-fluessen-wasserkraft . Die Werte je Stufe im Spiel (Strom, Geld, CO2) sind Spielwerte.

| Fakt | Quelle |
|---|---|
| CO2 in der Luft 1980 bis 2025 (ppm) | NOAA, https://gml.noaa.gov/webdata/ccgg/trends/co2/co2_annmean_mlo.txt |
| Schwefeldioxid in Deutschland 1990 bis 2024: minus 96 % | https://www.umweltbundesamt.de/daten/luft/luftschadstoff-emissionen-in-deutschland/schwefeldioxid-emissionen |
| Regeln für Großfeuerungsanlagen (1983) | https://www.umweltbundesamt.de/daten/luft/emissionsminderung-bei-grossfeuerungsanlagen |
| Montrealer Protokoll, Erholung der Ozonschicht | https://wmo.int/media/press-release/wmo-bulletin-shows-recovery-of-ozone-layer-driven-science |
| Nachhaltigkeit (Brundtland 1987), IPCC 1988, erster Bericht 1990 | https://www.bpb.de/shop/zeitschriften/izpb/umweltpolitik-287/8983/leitbild-der-nachhaltigen-entwicklung/ |
| Rio 1992, Kyoto 1997 (in Kraft 2005), Paris 2015 | https://www.bundesregierung.de/breg-de/themen/klimaschutz/klimakonferenzen-rueckblick-1965144 |
| Erneuerbarer Strom: 6,3 % (2000), 55,1 % (2025) | https://www.umweltbundesamt.de/indikator-anteil-erneuerbare-am |
| Solarmodule in 40 Jahren 99 % billiger | https://news.mit.edu/2018/explaining-dropping-solar-cost-1120 |
| 2024 wärmstes Jahr, etwa 1,6 Grad | https://germany.representation.ec.europa.eu/news/copernicus-bericht-2024-war-das-warmste-jahr-seit-beginn-der-aufzeichnungen-2025-01-10_de |
| Klimaneutral bis 2045 | https://www.bundesregierung.de/breg-de/aktuelles/klimaschutzgesetz-2021-1913672 |
| EU: minus 55 % bis 2030 | https://www.bundesregierung.de/breg-de/mehr-klimaschutz-in-der-eu-1790042 |
| Zementwerk Brevik (CO2-Fänger) | https://www.cleanthinking.de/brevik-ccs-zement-co2-abscheidung/ |
| Feinstaub (PM10): EU-Grenzwert 40, ab 2030 20 µg je m³ im Jahresmittel, WHO 15 | https://www.umweltbundesamt.de/themen/luft/regelungen-strategien/luftreinhaltung-in-der-eu/ueberarbeitung-der-richtlinie-zur-luftqualitaet/beurteilung-der-vorgeschlagenen-neuen-grenzwerte |
| Schwebstaub im Ruhrgebiet Mitte der 1980er über 100 µg je m³ (Auszug der Tabelle, Stationsauswahl nicht geprüft) | https://www.lanuk.nrw.de/fileadmin/lanuv/luft/immissionen/ber_trend/jk2004.pdf |
| Restmüll je Einwohner: 239 kg (1985, alte Bundesländer), 128 kg (2018) | https://www.bundesumweltministerium.de/pressemitteilung/deutschlands-restmuell-hat-sich-in-35-jahren-fast-halbiert |
| Filterarten | https://chemanager-online.com/news/heissgasentstaubung-und-nox-reduzierung-der-zementindustrie |

Allgemeinwissen, bei Gelegenheit noch mit einer Quelle belegen: Beginn des PM10-Grenzwerts 2005, Entdeckung des Ozonlochs 1985, EU-Emissionshandel 2005,
Energiewende 2011, Kohlekraftwerk Boundary Dam 2014, Klimastreiks 2019, Vergleiche zu Windrad, LED und Wärmepumpe.

- Container (Altglas, Altpapier): Was getrennt gesammelt wird, landet nicht im Restmüll. Die Höhe je Container (rund 1 kg je Einwohner, zusammen höchstens etwa 22 kg) ist ein Spielwert, keine Messung.

| Kohlehalden im Freien: das abfließende Regenwasser kann stark sauer sein und viel Eisen und andere Metalle enthalten (Kraftwerke in Ostkanada, je nach Kohlesorte und Wetter). Die Wasser-Prozente im Spiel sind Spielwerte. | https://publications.gc.ca/collections/collection_2024/eccc/en42/En42-1-82-4-eng.pdf |

| Elektrische Bahn: kein Auspuff; wie viel CO2 sie spart, hängt vom Strommix ab. Regionalzüge mit Dieselanteil stoßen je Person mehr aus als der Fernverkehr (58 g gegen 32 g je km, 2018), ein Auto 147 g. Die t CO2 und Euro im Spiel sind Spielwerte. | https://www.duh.de/fileadmin/user_upload/download/Projektinformation/Verkehr/Elektromobilitaet/HG_Papier_Lueckenschluss_Stand_19022020_final.pdf |

- Aktivkohle hält Gase an ihrer großen inneren Oberfläche fest (Quizfrage 1994): https://www.haustechnikdialog.de/SHKwissen/1538/Aktivkohlefilter
- Stoßlüften spart gegenüber gekipptem Fenster Heizwärme (Frau Huber): https://www.umweltbundesamt.de/tipp/richtig-lueften
- Erstes Passivhaus 1991 in Darmstadt-Kranichstein, sehr kleiner Heizwärmebedarf (Geschichte und Quiz 1991): https://passipedia.org/examples/residential_buildings/multi-family_buildings/central_europe/the_world_s_first_passive_house_darmstadt-kranichstein_germany
- Gründach (Max' grünes Haus): hält Regenwasser zurück und kühlt Gebäude und Umgebung. Quelle: Hessisches Landesamt für Naturschutz, Umwelt und Geologie, https://www.hlnug.de/fileadmin/dokumente/klima/Handlungshilfen/Factsheet2-Dachbegruenung_final.pdf . CO2- und Stromwert im Spiel sind Spielwerte.
- Müllverbrennung und Heizwerke: Abgase werden gereinigt, es bleibt CO2. Beim Müll zählt der Anteil aus fossilen Stoffen (z. B. Kunststoff), der Anteil aus Pflanzenresten gilt als klimaneutral. Quelle: Umweltbundesamt, https://www.umweltbundesamt.de/themen/abfall-ressourcen/entsorgung/thermische-behandlung . Die Tonnen im Spiel sind Spielwerte.

## Ideen aus Wohnzimmer und Geheimlabor (scripts/Ideen.gd)
Die Ideen, ihre Kosten, Tonnen, Prozente und Euro sind Spielwerte. Geprüfte Fakten:
- Verschwendetes Essen: 8 bis 10 % der Treibhausgase. Quelle: UNEP, https://www.unep.org/news-and-stories/story/rotting-food-supercharging-climate-crisis-heres-what-do-about
- Erstes Repair Café 2009 in Amsterdam. Quelle: https://en.wikipedia.org/wiki/Repair_Caf%C3%A9
- PET zersetzendes Bakterium, Japan 2016. Quelle: Yoshida u. a., Science, https://pubmed.ncbi.nlm.nih.gov/26965627/
- Sand-Wärmespeicher in Finnland 2022. Quelle: https://unric.org/en/sand-warms-up-the-finnish-polar-night/
- Energiesparen im Haushalt (Heizen, Standby, Warmwasser): Umweltbundesamt, https://www.umweltbundesamt.de/themen/klima-energie/energiesparen/energiesparen-im-haushalt
- Die übrigen Erklärungen sind allgemeines Umweltwissen ohne Zahlen und nicht einzeln nachgeschlagen.

## Faire und Bio-Ware (Import, gibt Zufriedenheit)
- Fairtrade sichert Kleinbauern Mindestpreise und eine Prämie für Gemeinschaftsprojekte: https://www.verbraucherzentrale.de/wissen/umwelt-haushalt/wohnen/fairer-handel-einkauf-mit-gutem-gewissen-7067
- Im Ökolandbau sind chemisch-synthetische Pflanzenschutzmittel verboten, gut für Wasser, Boden und Artenvielfalt: https://www.umweltbundesamt.de/themen/landwirtschaft/landwirtschaft-umweltfreundlich-gestalten/oekolandbau
- Der Zuwachs an Zufriedenheit (+1 % je Sorte) ist eine Spielregel, kein Messwert.

## Ideen aus dem Wohnzimmer (17.12.2026)
Die 100 Ideen in scripts/Ideenliste.gd enthalten allgemeine Aussagen ohne Zahlen; sie sind noch nicht einzeln mit Quelle belegt. Die 2030er sind als Zukunft gekennzeichnet. Preise und Punkte sind Spielwerte.

## Mehr Autos ab 1990 (19.12.2026)

Pkw in Deutschland: 1991 etwa 32 Millionen, 2000 etwa 44 Millionen. Im Spiel gehört er zu den neuen Problemen je Jahrzehnt (`Dekadenziel.PROBLEME`); die Höhe ist eine Spielregel, kein Messwert.

- https://de.statista.com/infografik/28842/pkw-bestand-in-deutschland
- https://umweltbundesamt.de/sites/default/files/medien/384/bilder/dateien/2_tab_entwicklung_motorisierungsgrad_2024-06-05.pdf

## Stahl aus Schrott (19.12.2026)

Stahl aus Erz und Koks im Hochofen: etwa 1,7 t CO2 je Tonne; aus Schrott im Elektrolichtbogenofen: etwa 0,4 t (Fraunhofer UMSICHT 2016), abhängig vom Strom.

- https://www.umsicht.fraunhofer.de/content/dam/umsicht/de/dokumente/publikationen/2016/stahlrecycling-sichert-stahlproduktion.pdf

## Zehn neue Gebäude der frühen 1980er (23.12.2026)
Preise, Tonnen, Prozente und Punkte sind Spielwerte. Geprüfte Fakten (über die Websuche gelesen):
- Glas-Mehrwegflaschen werden bis zu 50-mal wiederbefüllt. Quelle: Umweltbundesamt, https://www.umweltbundesamt.de/umwelttipps-fuer-den-alltag/essen-trinken/mehrwegflaschen
- Linienbus rund 93 g, Pkw rund 166 g Treibhausgase je Person und Kilometer (2022, Umweltbundesamt, zitiert bei Greenpeace): https://www.greenpeace.de/infomaterial/Klimaschutzmitbusundbahn.pdf, dazu https://www.umweltbundesamt.de/themen/verkehr/emissionsdaten
- Smogalarm: der erste 1979; im Januar 1985 höchste Stufe, in Teilen des Ruhrgebiets mussten private Autos stehen bleiben. Quelle: bpb, https://www.bpb.de/politik/hintergrund-aktuell/199021/1985-smog-alarm-in-deutschland
- Kleingärten: wichtig für Artenvielfalt und Stadtklima (Verdunstung kühlt), 377 Pflanzenarten in zehn Berliner Parzellen (Humboldt-Universität). Quelle: https://www.test.de/Biodiversitaet-So-gelingt-Artenvielfalt-im-Kleingarten-6328450-0/
- Heizen und Dämmen: siehe oben, Energiesparen im Haushalt (Umweltbundesamt).
- Bäckerei, Flohmarkt, Regenwasser und Froschteich: allgemeines Umweltwissen ohne Zahlen, nicht einzeln nachgeschlagen.

- Wohnblock mit Dachgarten (ab 1980): hält Regenwasser zurück und kühlt durch Verdunstung, Quelle wie beim Gründach oben (HLNUG), dazu Umweltbundesamt, https://www.umweltbundesamt.de/bau-r-2-das-indikator. Dachgärten gab es damals schon: Die erste deutsche Richtlinie für Gründächer erschien 1982, https://www.baunetzwissen.de/glossar/d/dachbegruenungsrichtlinien-8312239. Wasser +2 % ist ein Spielwert; CO2 spart er im Spiel nicht.

## Aufträge und Flussprojekt (23.12.2026)
Lohn, Kosten, Tage und Punkte sind Spielwerte. Geprüfte Fakten (über die Websuche gelesen):
- Trinkgläser, Glasgeschirr, Fensterscheiben und Porzellan gehören nicht in den Altglascontainer. Quelle: Umweltbundesamt, https://www.umweltbundesamt.de/umwelttipps-fuer-den-alltag/haushalt-wohnen/altglas
- Gelber Sack: Verpackungsverordnung im Juni 1991, danach nach und nach eingeführt (Würzburg zum Beispiel 1993). Im Spiel ab 1992, davor Altmetall und eine eigene Box für Kunststoff (Wunsch des Nutzers; in echt wurde Kunststoff in den 1980ern noch kaum getrennt gesammelt, allgemeines Wissen, nicht einzeln nachgeschlagen). In den Gelben Sack gehören nur Verpackungen, kein Spielzeug. Quellen: https://www.verpackungsregister.org/en/foundation-authority/about-us/history, https://opus.bibliothek.uni-wuerzburg.de/files/20330/Breul_Andrea_WSEE6.pdf
- Flüsse beleben: Uferverbau entfernen, Ufergehölze und Randstreifen, Kies für Kieslaicher wie die Bachforelle, Hindernisse für wandernde Fische durchgängig machen. Quelle: Umweltbundesamt, https://www.umweltbundesamt.de/renaturierung und https://www.umweltbundesamt.de/massrenat-hinderniss
- Proben flussaufwärts vergleichen, um eine Einleitung zu finden, und Bäume als Schatten und Kühlung: allgemeines Umweltwissen, nicht einzeln nachgeschlagen.
- Mischwald ist widerstandsfähiger gegen Extremwetter und Schädlinge als ein Reinbestand. Quelle: Umweltbundesamt, https://www.umweltbundesamt.de/angepasster-waldumbau-0
- Erle auf feuchten Böden und an Gewässern, Kiefer auf sandigen, trockenen Böden: https://www.gartenjournal.net/baum-sorten, zur Kiefer auch https://www.waldwissen.net/de/lebensraum-wald/waldboden/waldboden-und-baumarten. Dass die Buche mittlere Böden mag: allgemeines Wissen, nicht einzeln nachgeschlagen.
- Junge Stadtbäume werden in den ersten Jahren gegossen (Bonn: vier Jahre): https://bonn.de/pressemitteilungen/august-2024/baumpflege-wasser-effizient-und-verantwortungsvoll-nutzen.php
- Bachforelle: kühles, sauerstoffreiches Wasser, Kies zum Laichen, flache ruhige Ufer für Jungfische, Unterstände. Quelle: https://wasserundboden.kea-bw.de/sites/default/files/2021-10/Steckbrief-Bachforelle-final-ob.pdf
- Groppe versteckt sich zwischen Steinen am Grund. Quelle: NABU, https://www.nabu.de/natur-und-artenwissen/fische/die-groppe
- Schilf im flachen Wasser, Weiden halten das Ufer, Blumen als Bienenfutter: allgemeines Umweltwissen, nicht einzeln nachgeschlagen.
- Weidezaun: Weidetiere gehören nicht in den Bach (Trittschäden am Ufer, Kot im Wasser). Quelle: Landkreis Waldshut, https://www.landkreis-waldshut.de/fileadmin/user_upload/Aemter_und_Eigenbetriebe/Umweltamt/Formulare_Hinweisblaetter/Wasserwirtschaft/Hinweisblatt_Gewaesserschutz_bei_Beweidung_und_Vietraenken.pdf
- Wenige Tiere auf viel Wiese (0,3 bis 1,4 Großvieheinheiten je Hektar) sind gut für die Artenvielfalt. Quelle: BUND, https://Bund.net/fileadmin/user_upload_bund/publikationen/landwirtschaft/weidehaltung-standpunkt17-bund-2023.pdf. „Ein Feld Gras je Kuh“ ist ein Spielwert, in echt braucht eine Kuh viel mehr Platz.
- Methan aus der Landwirtschaft kommt vor allem aus der Verdauung von Rindern. Quelle: Umweltbundesamt, https://www.umweltbundesamt.de/daten/land-forstwirtschaft/beitrag-der-landwirtschaft-zu-den-treibhausgas
- Fischzucht: In naturnahen Karpfenteichen decken Wasserflöhe, Hüpferlinge und Larven den Eiweißbedarf im Wesentlichen. Quelle: Bayerische Landesanstalt für Landwirtschaft, https://lfl.bayern.de/mam/cms07/verschiedenes/dateien/lfl-jahresbericht-2019-nutztiere_karpfen.pdf. CO2 -1 t und die jungen Fische für den Fluss sind Spielwerte.

## Fünf Karten-Spiele (23.12.2026)
Regeln, Zahlen (Höhen, Plätze, Stück Holz, Eimer) und Lohn sind Spielwerte. Geprüfte Fakten (über die Websuche gelesen):
- Schafe am Deich: Beweidung erhält eine kurze, gut durchwurzelte Grasnarbe, die für den Hochwasserschutz wichtig ist. Quelle: DVL, https://www.herdenschutz.dvl.org/fileadmin/user_upload_herdenschutz/Schulungsmaterialien/Deiche/240709_Roehl.pdf. Kiebitz-Nest im Gras: allgemeines Umweltwissen, nicht einzeln nachgeschlagen; ebenso, dass zu hohes Gras umkippt und die Narbe darunter lückig wird. Die Tage im Spiel sind erfunden (verkürzt).
- Pferde: Jakobskreuzkraut ist auch getrocknet im Heu giftig, Herbstzeitlose ist giftig; Weiden kontrollieren und Giftpflanzen entfernen. Quellen: https://www.BFR.bund.de/cm/343/jakobskreuzkraut-vorbeugung-und-bekaempfung-auf-pferdeweiden.pdf, https://www.naturadb.de/themen/giftpflanzen-pferde/. Platz zum Traben, Unterstand und Tränke: allgemeines Wissen, nicht einzeln nachgeschlagen.
- Hühner: Bäume schützen vor Greifvögeln, Sonne und Wind, halten aber keinen Fuchs ab. Quellen: https://www.topagrar.com/gefluegel/so-sieht-der-ideale-auslauf-fur-huhner-aus-20023277.html, https://www.ktbl.de/fileadmin/user_upload/Artikel/Tierhaltung/Huhn/Auslauf/Bewirtschaftung_Legehennenhaltung_Teil_1.pdf. Stall nachts schließen, Sandbad trocken in der Sonne, Hühner fressen Schnecken und Käfer: allgemeines Wissen, nicht einzeln nachgeschlagen.
- Bienenweide: Gefüllte Blüten bieten Bienen kaum Futter (NABU, https://www.nabu.de/umwelt-und-ressourcen/oekologisch-leben/balkon-und-garten/tiere/insekten/20386.html). Salweide blüht März/April (LWG Bayern, https://www.lwg.bayern.de/mam/cms06/gartenakademie/dateien/1154_info_bf.pdf), Efeu ab Mitte September (NABU, https://www.nabu.de/natur-und-artenwissen/pflanzen-und-moose/pflanzenwissen/herbstlicher-lebensspender). Blühzeiten der übrigen Pflanzen und dass Geranien kaum Futter bieten: allgemeines Gartenwissen, nicht einzeln nachgeschlagen.
- Krötenzaun: Helfer stellen Zäune auf, leeren morgens und abends die Eimer und bringen die Tiere über die Straße. Quelle: NABU, https://www.nabu.de/aktiv-werden/tieren-helfen/aktion-kroetenwanderung

## Felder und Warnsender (23.12.2026)
- Klee bindet Stickstoff aus der Luft, so braucht es weniger Kunstdünger: https://www.wwf.de/fileadmin/fm-wwf/Publikationen-PDF/WWF-Studie-Vielfalt-auf-dem-Acker-Zusammenfassung.pdf
- Hecken und Blühstreifen helfen Insekten und gegen Bodenabtrag: https://www.umweltbundesamt.de/sites/default/files/medien/publikation/long/4056.pdf
- Bauern pflegen die Landschaft; Boden speichert Wasser, Hecken schützen ihn: https://www.umweltbundesamt.de/sites/default/files/medien/publikation/long/4056.pdf
- Smog-Alarm Januar 1985 im Ruhrgebiet, Warnung im Radio, Fahrverbot: https://www.zdfheute.de/panorama/smog-alarm-ruhrgebiet-40-jahre-100.html

## Boote und Anlegestelle (23.12.2026)
Über die Websuche gelesen. Preise, 4 t CO2 und die 50 % Wasser für Kanus sind Spielwerte.
- Solarschiff „Alstersonne“ fährt seit 2000 in Hamburg: https://www.hamburg-tourism.de/sehen-erleben/rundfahrten-fuehrungen/solarschiff-alstersonne/
- Erste vollelektrische Autofähre „Ampere“ in Norwegen, seit Februar 2015, spart etwa 570 t CO2 im Jahr: https://www.vegvesen.no/om-oss/presse/aktuelt/2025/02/ampere-10-ar/
- Müllsammel-Boot „Interceptor“ mit Solarstrom, vorgestellt im Oktober 2019: https://maritime-executive.com/article/the-ocean-cleanup-unveils-river-vessel
- Elektro-Frachtschiff „Alphenaar“ fährt seit September 2021 in den Niederlanden mit Akku-Containern, die im Hafen getauscht und mit grünem Strom geladen werden (ein Dieselmotor ist als Reserve an Bord): https://electrek.co/2021/09/06/check-out-the-netherlands-first-electric-inland-ship-and-its-got-swappable-batteries/ und https://maritime-executive.com/article/first-dutch-zero-emission-inland-vessel-uses-interchangeable-batteries
- Schiffsdiesel stoßen Stickoxide und Feinstaub aus: https://www.umweltbundesamt.de/themen/verkehr/emissionsstandards/binnenschiffe
- Bauernhof (ab 1980) und Quizfrage 1998: Methan aus der Landwirtschaft kommt vor allem aus der Verdauung von Rindern und Milchkühen und wirkt auf 100 Jahre 28-mal so stark wie CO2 (Umweltbundesamt, https://www.umweltbundesamt.de/themen/landwirtschaft/landwirtschaft-umweltfreundlich-gestalten/klimaschutz-in-der-landwirtschaft und https://www.umweltbundesamt.de/daten/land-forstwirtschaft/beitrag-der-landwirtschaft-zu-den-treibhausgas). CO2 -1 t durch kurze Wege ist ein Spielwert wie bei den Feldern.

## Schatzsuche und Lieblingsplatz (24.12.2026)
Über die Websuche gelesen. Signale, Zeiten und Preise sind Spielwerte, die Schatzkarte ist erfunden.
- Bodentiere wie Regenwürmer und Asseln zerkleinern Pflanzenreste, Humus speichert Wasser und Nährstoffe, Pilzfäden (Mykorrhiza) versorgen Pflanzen mit Wasser: Umweltbundesamt, https://www.umweltbundesamt.de/themen/boden-flaeche/bodenbelastungen/verlust-der-biodiversitaet-im-boden, und Bayerisches Landesamt für Umwelt, https://www.lfu.bayern.de/boden/was_sind_boeden/humus/index.htm
- Alte Gemüsesorten: über 1.000 stehen auf der Roten Liste (https://mkuem.rlp.de/fileadmin/14/Service/Publikationen/UiA-April_2020_Gemuesesorten.pdf), sie sichern die genetische Vielfalt (NABU, https://www.nabu.de/umwelt-und-ressourcen/oekologisch-leben/balkon-und-garten/pflanzen/nutzpflanzen/20384.html); Vielfalt hilft bei veränderten Umweltbedingungen wie dem Klimawandel (https://www.lwl.org/westfalen-regional-download/PDF/351_Gemuesesorten.pdf)

## Greißler und Jause (25.12.2026)
- Obst und Gemüse aus der Region, passend zur Jahreszeit und aus dem Freiland, braucht kurze Kühl- und Transportzeiten; regionale Ware aus dem beheizten Gewächshaus ist dagegen nicht klimafreundlich (Umweltbundesamt): https://www.umweltbundesamt.de/themen/gut-fuers-klima-frisches-obst-aus-der-region
- Preise, Hunger und wie lange eine Jause anhält, sind Spielwerte.

## Angelspiel „Der große Fang“ (25.12.2026)
Über die Websuche gelesen. Längen der Fische, Spannung der Schnur und ab wie viel Prozent Wasser welche Art beißt, sind Spielwerte.
- Mindestmaße nach dem Vorbild Bayerns: Bachforelle 26 cm, Äsche 35 cm, Barbe 40 cm, Hecht 50 cm, Aal 50 cm (je nach Bundesland, Gewässer und Jahr verschieden; Schonzeiten kommen im Spiel nicht vor): https://schonzeiten.de/schonzeiten-fische-bayern-angeln-mindestmasse/. Dass für Rotauge und Barsch kein Mindestmaß gilt, ist nicht amtlich nachgeschlagen.
- Lachs ganzjährig geschützt: Landesfischereiverordnung Baden-Württemberg (Fassung 2010), https://www.portal-fischerei.de/fileadmin/SITE_MASTER/content/Dokumente/Bundeslaender/Baden-Wuerttemberg/LFischVOBW20101229.pdf. Im Rhein war er Ende der 1950er Jahre verschwunden und wird seit dem Programm „Lachs 2000“ (1987) wieder angesiedelt: https://www.iksr.org/fileadmin/user_upload/DKDM/Dokumente/Fachberichte/DE/rp_De_0166.pdf
- Fische mit nassen Händen anfassen, sonst leidet die Schleimhaut (Gefahr von Pilzen), und ins Wasser gleiten lassen, nicht werfen: Kanton Tessin, https://www4.ti.ch/fileadmin/DT/temi/pesca/documenti/DE_sachkunde-informationfischerei.pdf, und WWF, https://wwf.de/fileadmin/fm-wwf/Publikationen-PDF/Deutschland/WWF-Fische-angeln-und-wieder-zuruecksetzen.pdf
- Barbe mit vier Bartfäden, Äsche mit hoher Rückenflosse, Barsch mit dunklen Querbinden: https://so.ch/fileadmin/internet/vwd/vwd-awjf-jagd/pdf/fischarten_erkennen__a4-format_.pdf

## Jause und Mittagessen beim Greißler (26.12.2026)
- Leitungswasser macht viel weniger CO2 als Flaschenwasser: https://www.umweltbundesamt.de/umwelttipps-fuer-den-alltag/essen-trinken/trinkwasser-aus-der-leitung-nachhaltig-gesund
- Pflanzliches Essen macht viel weniger CO2 als Fleisch: https://www.umweltbundesamt.de/umwelttipps-fuer-den-alltag/essen-trinken/klima-umweltfreundliche-ernaehrung
- Preise und wie lange ein warmes Essen satt macht (1,5-mal so lang wie eine Jause), sind Spielwerte.

## Holzstaub im Sägewerk (26.12.2026)
- Holzstaub schadet Atemwegen und Haut, er wird direkt an der Maschine abgesaugt: https://www.suva.ch/de-ch/praevention/nach-branchen/arbeitssicherheit-in-gewerbe-und-industrie/sicherheit-bei-der-holzverarbeitung/holzstaub
- Wie viel Feinstaub die Absaugung in der Stadt spart, ist ein Spielwert.

## Neue Straßenlampen (26.12.2026)
- Natriumdampf-Hochdrucklampen machen aus Strom deutlich mehr Licht als Quecksilberdampflampen (etwa doppelt so viel); beim Umrüsten sind bis etwa 40 % Stromersparnis möglich: https://www.stmuv.bayern.de/themen/ressourcenschutz/ressourceneffizienz/doc/leitfaden_modernisierung_strassenbeleuchtung.pdf
- 8 t CO2, 3.000 € im Monat und ein Jahr Dauer sind Spielwerte.

## Stadt-Projekte alle fünf Jahre (26.12.2026)
- Fernwärme, Biogas aus Bioabfall, Ladestationen, Stromspeicher, grüner Wasserstoff (nur mit erneuerbarem Strom): Erklärungen nach allgemeinem Wissen des Umweltbundesamtes, https://www.umweltbundesamt.de/themen/klima-energie
- Nasse Moore halten Kohlenstoff, entwässerte geben CO2 ab: https://www.umweltbundesamt.de/themen/boden-flaeche/bodenschutz-in-der-praxis/moore
- Schwammstadt: Regenwasser vor Ort versickern und speichern: https://www.umweltbundesamt.de/themen/klima-energie/klimafolgen-anpassung
- Quecksilberlampen und Akkus gehören zur Sammelstelle, nicht in den Restmüll: https://www.umweltbundesamt.de/themen/abfall-ressourcen
- Neuer Straßenbelag: Pflaster ist beim Befahren lauter als Asphalt (Bayerisches Landesamt für Umwelt): https://www.lfu.bayern.de/laerm/doc/pflaster.pdf
- Saubere Mauern: Ruß, Staub und Gips bilden schwarze Krusten auf Stein (https://journals.ub.uni-heidelberg.de/index.php/nbdpfbw/article/view/13800/7686); am Kölner Dom wurden sie 2019 mit feinem Strahlmittel und wenig Druck entfernt (https://www.kaercher.com/ch/de/inside-kaercher/folgen-sie-uns/koelner-dom-koeln-deutschland-c927)
- Autofreie Innenstadt (2036, Zukunft, erfunden): Auf einen Autoparkplatz passen je nach Quelle 6 bis 8 Räder (https://www.radfahren.de/?p=98837) oder etwa 10 (https://lra-ebe.de/hostedmedia/5212/bplusr_-mit-dem-rad-zum-bahnhof_16-11.pdf)
- Alle Zahlen (CO2, Punkte, Geld, Dauer) und die Entscheidungen im Rathaus sind Spielwerte bzw. erfunden.
- Zweites Gleis (Stadt-Projekt 1996): Güterzug etwa 20 g CO2 je Tonne und Kilometer, Lastwagen etwa 119 g (Deutsche Bahn, Verkehrsträgervergleich): https://www.deutschebahn.com/resource/blob/6859110/4aad8b3d2e9a2932beebab7d74d5c72c/Infografik-Verkehrstraegervergleich-Gueterverkehr_neu-data.pdf ; Auto 154 g, Fernzug 29 g je Person und Kilometer (Allianz pro Schiene 2019): https://www.allianz-pro-schiene.de/wp-content/uploads/2021/01/201217_umweltvergleich_2019.pdf ; Shinkansen Tokio–Osaka ab 1.10.1964: https://austria-forum.org/af/AustriaWiki/Shinkansen . Nürnberg–Fürth 1835, Transsibirische Eisenbahn, Eurotunnel 1994: Allgemeinwissen, nicht einzeln nachgeschlagen. CO2 -5 t und 10.000 € im Monat sind Werte im Spiel.
- Oberleitung (Stadt-Projekt 1995): 15.000 Volt, der Strom kann bis zu 1,5 m überspringen: https://www.deutschebahn.com/de/nachhaltigkeit/verantwortung_gesellschaft/unfallpraevention/Vorsicht-Strom--8763908 | erste elektrische Bahn 31.5.1879 in Berlin, 6 bis 7 km/h: https://www.vde.com/de/geschichte/chronik/elektrische-bahnen | Schweiz fast 100 % elektrifiziert: https://www.derstandard.at/story/2000128320321/eisenbahn-ohne-strom | Semmeringbahn 1854, Ghega: https://de.wikipedia.org/wiki/Semmeringbahn | Fahrdraht: https://de.wikipedia.org/wiki/Oberleitung
- Straßenbahnen in Deutschland und Österreich fahren meist mit 600 bis 750 Volt Gleichstrom, die Eisenbahn mit 15.000 Volt Wechselstrom (16,7 Hz): https://de.wikipedia.org/wiki/Bahnstrom

## Fragen der Ausschreibung (27.12.2026)
- Gaslaternen Pall Mall 1807: https://www.londonmuseum.org.uk/collections/london-stories/gas-lamps-illuminated-london/
- Glühlampen-Patent von Edison, 27. Januar 1880: https://www.archives.gov/milestone-documents/thomas-edisons-patent-application-for-the-light-bulb
- Erste elektrische Straßenbahn 1881, 2,5 km, 20 km/h: https://www.bvg.de/de/unternehmen/medienportal/pressemitteilungen/140-jahre-unter-strom
- Straßenbahnnetz Melbourne, 250 km: https://www.guinnessworldrecords.com/world-records/62650-most-extensive-tram-system
- Solarzellen auf Vanguard 1 (1958): https://www.nasa.gov/content/vanguard-satellite-1958
- Fernwärme in Dänemark, 64 bis 69 % der Haushalte: https://ens.dk/en/node/2812
- Volta, Methan 1776 und Batterie 1800: https://en.wikipedia.org/wiki/Alessandro_Volta
- Erste sichtbare rote LED 1962: https://spectrum.ieee.org/led-pioneer-nick-holonyak-obituary
- Bertha Benz 1888: https://www.dpma.de/dpma/veroeffentlichungen/patentefrauen/berthabenz/index.html
- Moore in Niedersachsen: https://www.boell.de/de/2023/01/10/diese-bundeslaender-sind-reich-mooren
- Schwammstädte in China, 30 Städte: https://www.weforum.org/stories/2017/11/china-is-building-30-sponge-cities-to-combat-climate-change/
- Niederlande, ein Viertel unter dem Meeresspiegel: https://www.planet-wissen.de/kultur/westeuropa/niederlande_land_und_leute/index.html
- Jules Verne, Wasser als Kohle der Zukunft: https://www.dlr.de/de/next/energie/brennstoffzellen/wie-eine-alte-erfindung-neu-entdeckt-wurde
- Vier autofreie Sonntage 1973: https://www.bpb.de/kurz-knapp/hintergrund-aktuell/172918/vor-40-jahren-erster-autofreier-sonntag-in-deutschland/
- Übrige Geschichts- und Geografie-Fragen: Allgemeinwissen, nicht einzeln nachgeschlagen. Dass andere Firmen halb so viel für die Umwelt bringen, ist ein Spielwert.

## Brände (27.12.2026)
- Waldbrände 2024: 45 % Fahrlässigkeit und Brandstiftung, 3 % natürliche Ursachen, 43 % unbekannt; Wetter und Klima bestimmen, wie leicht es brennt: https://www.umweltbundesamt.de/daten/land-forstwirtschaft/waldbraende
- Brandrauch ist gefährlicher als das Feuer, Rauchmelder wecken rechtzeitig (Feuerwehr Hannover): https://www.hannover.de/Leben-in-der-Region-Hannover/Sicherheit-Ordnung/Feuerwehr-Hannover/Service-und-Downloads2/Merkbl%C3%A4tter,-Tipps,-Formulare,-Hinweise/Rauchmelder.%C2%ADRetten.%C2%ADLeben
- Ein Brand alle zwei Jahre ist ein Spielwert. Notruf 112: Allgemeinwissen.

## Fenstertausch (27.12.2026)
- U-Werte ganzer Fenster: eine Scheibe etwa 4,7, altes Isolierglas 2,7, zwei Scheiben mit Wärmeschutz etwa 1,3, drei Scheiben 0,7 bis 0,9: https://www.energie-experten.org/bauen-und-sanieren/fenster/u-wert-fenster, https://fenstico.de/blog/dreifachverglasung-lohnt-sich
- Neue Fenster sind dichter, darum kurz und kräftig lüften: https://www.verbraucherzentrale.de/wissen/energie/energetische-sanierung/fenster-modernisieren-wann-ist-eine-sanierung-sinnvoll-13878
- Floatglas von Alastair Pilkington, vorgestellt am 20.1.1959: https://en.wikipedia.org/wiki/Alastair_Pilkington; Murano ab 1291: https://en.wikipedia.org/wiki/Murano_glass
- Argon, Glas aus Quarzsand, römische Fenster: Allgemeinwissen, nicht einzeln nachgeschlagen. 8 t CO2 weniger ist ein Spielwert.

## Städtische Gebäude (27.12.2026)
- Glastüren vor Kühlregalen sparen bis zu 40 % der Energie fürs Kühlen (Fachzeitschrift): https://lebensmittelpraxis.de/zentrale-management/3741-den-deckel-drauf.html; Schweizer Bundesamt für Energie: bis zu 30 % bei geschlossenen Kühlmöbeln: https://pubdb.bfe.admin.ch/de/publication/download/6479
- Alte Schulen brauchen viel Heizenergie, der Verbrauch öffentlicher Gebäude kann bis 2045 um rund 60 % sinken (dena): https://www.presseportal.de/download/document/647eee62270000fd2c8bcf68-23-06-06-pm-fit-f-r-ude-im-bestand.pdf
- Hitze, Starkregen und Gesundheit: https://www.bundesumweltministerium.de/themen/gesundheit-chemikalien/gesundheit/gesundheit-im-klimawandel
- 6 und 10 t CO2 weniger durch einen Neubau sind Spielwerte.
- Parks sind an heißen Tagen kühler als Straßen (Unipark): Bäume geben Schatten und verdunsten Wasser, Quelle wie bei Kleingärten und Dachgarten oben (Verdunstung kühlt).
- Alte Medikamente nie in Toilette oder Spüle, Kläranlagen halten nicht alle Stoffe zurück (Alte Apotheke). Quelle: Umweltbundesamt, https://www.umweltbundesamt.de/umweltbewusste-entsorgung-von-medikamentenresten

## Samstagsmarkt (27.12.2026)
- Regional UND Saison zusammen zählt: Obst und Gemüse der Saison aus der Gegend sparen lange Transporte, Regionales aus dem beheizten Gewächshaus dagegen nicht. Wochenmärkte sind ein guter Ort dafür. Quelle: Umweltbundesamt, https://www.umweltbundesamt.de/umweltatlas/umwelt-landwirtschaft/mein-handeln/nachhaltige-ernaehrung/woher-bekomme-ich-regionale-saisonale-lebensmittel

## Wohnviertel (28.12.2026)
- Ein Wohnblock braucht je Bewohner weniger Boden als einzelne Häuser: Je Wohnung wird in Einfamilienhaus-Gebieten samt Straßen und Stellplätzen wesentlich mehr Fläche versiegelt als im Geschosswohnungsbau. Quelle: Umweltbundesamt, https://www.umweltbundesamt.de/system/files/medien/378/dokumente/urban-kompakt_durchgruent_penn-bressel.pdf und https://www.umweltbundesamt.de/system/files/medien/publikation/long/3576.pdf
- 30 % vom Preis ist ein Spielwert.

## Straßenbäume (28.12.2026, Spiel „Straßenbäume pflanzen“)
- Säulen-Hainbuche: Sorte Frans Fontaine nur 3 bis 4 m breit, bleibt auch im Alter schmal. Quelle: Stadt Halle, https://halle.de/fileadmin/Binaries/Umwelt/Allgemein_Umwelt/Auswahlhilfe_Ersatzpflanzungen_2011.pdf
- Feldahorn: widerstandsfähig gegen Hitze und Trockenheit. Quelle: Nordwestdeutsche Forstliche Versuchsanstalt, https://www.nw-fva.de/fileadmin/nwfva/publikationen/pdf/BaEm/feldahorn_nw-fva.pdf
- Sommerlinde: Krone bis 25 m breit. Quelle: Stadt Bonn, https://www.bonn.de/themen-entdecken/umwelt-natur/stadtbaeume/baumlehrpfad-bad-godesberg/baumlehrpfad-3-redoutenpark/baum-38-sommer-linde.php
- Junge Straßenbäume werden mehrere Jahre lang regelmäßig gegossen (Hannover fünf Jahre). Quelle: https://www.hannover.de/Service/Presse-Medien/Landeshauptstadt-Hannover/Aktuelle-Meldungen-und-Veranstaltungen/Hannovers-B%C3%A4ume-kommen-bislang-gut-durch-den-Sommer
- Die Sekunden, die Kanne und zweimal Gießen sind Spielwerte.

## Glasfaserkabel (28.12.2026)
- Eine Stunde HD-Video macht über Glasfaser etwa 2 g CO2, über VDSL 4 g, über das alte Handynetz UMTS (3G) 90 g, ohne das Gerät selbst (Umweltbundesamt 2020): https://www.umweltbundesamt.de/presse/pressemitteilungen/video-streaming-art-der-datenuebertragung
- Charles Kao 1966, Physik-Nobelpreis 2009: https://physicsworld.com/a/celebrating-the-power-of-glass/; erstes Glasfaserkabel durch den Atlantik TAT-8, 1988: https://www.wikipedia.org/wiki/TAT-8
- Licht im Glas etwa 200.000 km in der Sekunde (Brechungsindex rund 1,5), Totalreflexion, 1 Byte = 8 Bit, Bell 1876, Reis 1861: Allgemeinwissen, nicht einzeln nachgeschlagen.
- 5 t CO2 weniger und +2 % Zufriedenheit sind Spielwerte.

## Karten-Spiele im großen Fenster (29.12.2026)
- Lavendel und Fetthenne mögen es sonnig und trocken. Quellen: gartenjournal.net/lavendel-kombinieren, nabu.de (Klimagarten).
- Efeu verträgt Schatten, blüht spät im Jahr (September, Oktober) und klettert an Bäumen. Quelle: nabu.de.
- Hühner bleiben ohne Deckung nah am Stall; Bäume und Sträucher geben Schutz vor Greifvögeln. Quellen: topagrar.com (idealer Auslauf für Hühner), ktbl.de (Ausläufe für Legehennen).
- „Höchstens zwei Felder bis zum Baum“, sieben Plätze und die Zahl der Tiere sind Spielwerte.

## Hallen und Lager (29.12.2026)
- Regalbediengeräte im Hochregallager gewinnen beim Bremsen und Absenken Strom zurück; je nach Technik sparen sie 10 bis 35 % Strom (Angaben der Hersteller): https://xpert.digital/energieeffiziente-regalbediengeraete/
- Versiegelter Boden lässt Regen nicht versickern, das schwächt das Grundwasser und erhöht das Hochwasser-Risiko (Umweltbundesamt): https://www.umweltbundesamt.de/daten/flaeche-boden-land-oekosysteme/boden/bodenversiegelung
- Dass hohe Regale für dieselbe Menge Ware weniger Boden brauchen, ist einfache Rechnung (gestapelt statt nebeneinander), keine eigene Quelle.
- Volle Lastwagen brauchen je Kiste weniger Diesel als halb leere: Allgemeinwissen. Plätze, Preise und Zahl der Aufträge sind Spielwerte.

## Verkehr in der Stadt ab 2000 (29.12.2026)
- Das Spiel ist hier schneller als die Wirklichkeit (Spielannahme, Wunsch des Nutzers): ab 2010 nur noch saubere Autos und Busse. In echt war in Norwegen 2025 rund jeder dritte Pkw ein E-Auto: https://www.destatis.de/Europa/DE/Thema/Verkehr/E_PKW_Neuzulassungen.html
- In Kopenhagen fahren etwa 28 % aller Wege mit dem Rad, zu Arbeit und Ausbildung 49 % (Stadt Kopenhagen 2019, im IASS-Papier): https://publications.iass-potsdam.de/rest/items/item_6000767_1/component/file_6000768/content

## Alte Werke früher und nach dem Umbau (29.12.2026, scripts/WerkTexte.gd)
- Zement: Etwa 60 bis 65 % vom CO2 kommen aus dem Kalkstein selbst, der Rest vor allem vom Brennstoff; im Spiel „mehr als die Hälfte“. Quellen: KEI Factsheet Zement, https://klimaschutz-industrie.de/fileadmin/kei/Dateien/Publikationen/KEI_Factsheet_Zement.pdf; Umweltbundesamt, https://www.umweltbundesamt.de/sites/default/files/medien/376/dokumente/factsheet_zementindustrie.pdf
- Glas: 10 % mehr Scherben sparen bis zu 3 % Energie. Quelle: Umweltbundesamt, https://www.umweltbundesamt.de/daten/ressourcen-abfall/verwertung-entsorgung-ausgewaehlter-abfallarten/glas-altglas
- Schwefeldioxid aus dem Energiebereich ist in Deutschland seit 1990 um etwa 95 % gesunken. Quelle: Umweltbundesamt, https://www.umweltbundesamt.de/daten/energie/energiebedingte-emissionen
- Stahl aus Schrott und grünem Strom mit etwa einem Viertel vom CO2: wie beim Grünen Stahlwerk (steht schon länger im Spiel).
- LED etwa halb so viel Strom wie Leuchtstoffröhren, ein Kohlekessel trieb früher ganze Fabriken an, E-Autos machen Reifenabrieb: Allgemeinwissen, nicht einzeln nachgeschlagen.
- Kein Rauch mehr aus umgebauten und neuen Werken und dass jeder Filter den Rauch gleich stark verringert, ist die Darstellung im Spiel.

## Bach (29.12.2026, scripts/Bach.gd)
- Naturnahe Bäche und Flüsse kühlen bei Hitze ihre Umgebung, verbessern das Stadtklima und sind Lebensraum, zum Beispiel für Fische und Amphibien (Umweltbundesamt, Leistungen und Nutzen renaturierter Flüsse): https://www.umweltbundesamt.de/leistungen-nutzen-renaturierter-fluesse
- Dass Libellen an Bächen leben, ist Allgemeinwissen. Der Bach selbst ist im Spiel nur Schmuck und ändert keine Werte.

## Alm (29.12.2026, scripts/Berg.gd, Almhütten)
- Almen, die niemand mehr beweidet, wachsen mit Büschen und Bäumen zu; Weide hält sie offen und artenreich. Quellen: Land Oberösterreich, https://www.land-oberoesterreich.gv.at/67338.htm ; Landwirtschaftskammer Salzburg, https://sbg.lko.at/beweidung-und-artenvielfalt-sind-keine-gegensätze+2400+3415502 ; Naturschutzbund, https://naturschutzbund.at/newsreader-36/items/biodiversitaet-der-almen-nachhaltig-sichern.html?pdf=535
- Schutzhütten ohne Stromkabel ersetzen den Dieselmotor durch Solarzellen und Batterie. Quellen: https://www.solarserver.de/2017/12/07/alpine-schutzhuette-mit-energiespeichersystem-ausgestattet/ ; https://www.energiezukunft.eu/buergerenergie/modernes-energiekonzept-mitten-in-den-bergen
- Kühe stoßen Methan aus, das ist ein Klimagas. Der Almstall senkt im Spiel deshalb kein CO2, sein Nutzen ist die Artenvielfalt.
- Urlaub in der Nähe, kurze Wege für Käse und Milch, kühle dicke Mauern: Allgemeinwissen, nicht einzeln nachgeschlagen. Die Zahlen im Spiel sind vereinfacht.

## Kleinwindräder (30.12.2026, ErfindungsKatalog "windrad")
- Kleine Anlagen mit etwa 10 kW haben 7 bis 11 m Rotordurchmesser und passen eher zu Bauernhöfen als zu einzelnen Häusern. Quelle: top agrar, https://www.topagrar.com/energie/news/planung-eines-kleinwindrades-teil-3-die-richtige-technik-12637649.html . Der Preis im Spiel (220 €) ist ein Spielwert, echte Anlagen kosten Zehntausende Euro.

## Badesee und Badeanstalt (31.12.2026)
- Badegewässer werden in der Badesaison regelmäßig auf zwei Keime untersucht, Escherichia coli und intestinale Enterokokken (EU-Richtlinie 2006/7/EG vom 15. Februar 2006, in Österreich die Badegewässerverordnung). Bewertet werden die letzten vier Badesaisonen. Quellen: Land Oberösterreich, https://www.land-oberoesterreich.gv.at/13068.htm ; BMLUK, https://www.bmluk.gv.at/themen/wasser/wasserqualitaet/fluesse_seen/badegewaesser-2025.html
- Vögel brüten im Schilf, Solarkollektoren wärmen Duschwasser: Allgemeinwissen, nicht einzeln nachgeschlagen.

## Weingarten, Hopfen, Brauerei und Tanzlokale (31.12.2026)
- Begrünte Gassen und eine geschlossene Pflanzendecke schützen den Boden im Weinbau vor Abtrag. Quellen: DLR Rheinland-Pfalz, Leitfaden Erosionsvorsorge im Pflanzen- und Weinbau (2024), https://www.dlr.rlp.de ; HLNUG, https://www.hlnug.de/fileadmin/dokumente/boden/Planung/Kompboden/msb_007_erosionsschutz.pdf
- Hopfen erreicht nach etwa 70 Tagen die Gerüsthöhe von 7 m, an guten Tagen wächst er bis zu 35 cm. Quelle: Deutscher Hopfen, https://deutscher-hopfen.de/wp-content/uploads/2024/10/4_Arbeitsschritte-im-Hopfenjahr.pdf
- Biertreber sind die Reste vom Malz und ein Eiweißfutter für Rinder, wegen der Transportkosten vor allem in der Nähe der Brauerei. Quelle: LfL Bayern, https://www.lfl.bayern.de/mam/cms07/ite/dateien/biertreber_merkblatt.pdf
- Club Watt in Rotterdam (2008): Der Tanzboden macht aus Schritten etwas Strom, etwa 5 bis 10 Watt je Person, nur ein kleiner Teil vom Verbrauch. Quellen: https://unfccc.int/node/18198 ; https://www.domusweb.it/en/design/2009/02/05/sustainable-dance-club-rotterdam.html
- Traubenschalen (Trester) als Dünger und Schallschutz bei Lokalen: Allgemeinwissen, nicht einzeln nachgeschlagen. Die Zahlen im Spiel sind vereinfacht.

## Hügel, Steine und Planieren (31.12.2026)
- Eine 1 cm dicke Schicht Humusboden braucht 100 bis 300 Jahre, ein starker Regen kann sie wegspülen. Quelle: Umweltbundesamt, https://www.umweltbundesamt.de/themen/boden-landwirtschaft/kleine-bodenkunde/entwicklung-des-bodens
- Beim Bauen muss die gute oberste Erde (Mutterboden) aufgehoben und wieder verwendet werden (in Deutschland § 202 Baugesetzbuch, „Schutz des Mutterbodens“; Wortlaut nicht im Original nachgeschlagen). Quelle: https://rewis.io/gesetze/baugb/s/zweiter-teil-bbaug-270/ . Im Spiel hebt der Bagger die Erde für den nächsten Hügel auf.
- Am Weinhang trifft die Sonne steiler auf die Reben, kalte Luft fließt ins Tal ab. Quellen: HLNUG, https://www.hlnug.de/static/medien/boden/fisbo/wbsa/texte/5-1-bewertung.pdf ; https://www.wandernundmehr.at/faq/warum-reben-am-hang . Die 20 % mehr Ertrag sind ein Spielwert.
- Steinhaufen als Versteck für Eidechsen und Käfer: Allgemeinwissen, nicht einzeln nachgeschlagen.

## Roboter für Haus und Garten, Naturpool (31.12.2026)
- Saugroboter brauchen im Jahr etwa 35 bis 50 kWh (t-online, bei täglichem Saugen), der Standby der Ladestation kommt dazu; der Unterschied zum normalen Staubsauger ist klein. Das Spiel verspricht deshalb keine Stromersparnis, sondern lehrt Akku tauschen und Standby. Quellen: https://www.t-online.de/heim-garten/haushaltstipps/haushaltsgeraete/id_100587968/stromkosten-senken-staubsauger-oder-saugroboter-was-ist-guenstiger-.html ; https://www.oekotest.de/freizeit-technik/saugroboter-was-kostet-das-pro-jahr-ist-selber-saugen-billiger_13995_1.html
- Mähroboter erkennen Igel nicht sicher, Igel rollen sich ein statt zu fliehen; von 370 gemeldeten Schnittverletzungen durch Gartengeräte endeten 47 % tödlich. Einige Städte verbieten das Mähen bei Nacht. Quelle: Leibniz-IZW, https://idw-online.de/de/news845740
- Akku-Mäher machen im Garten keine Abgase und sind leiser als Benzinmäher. Quelle: https://www.test.de/Leserfrage-Womit-den-Rasen-maehen-1859205-0/
- Hackroboter und Hackgeräte mit Kamera entfernen Unkraut ohne oder mit bis zu 80 % weniger Spritzmittel, heute vor allem auf Feldern; der kleine Beet-Roboter für den Garten ist vereinfacht. Quellen: https://www.topagrar.com/acker/news/unkrautbekaempfung-was-koennen-moderne-hackgeraete-20002268.html ; https://www.kfw.de/stories/wirtschaft/gruenden/farming-revolution/index.html
- Naturpool und Schwimmteich reinigen das Wasser mit Kies, Pflanzen und Mikroorganismen ohne Chlor; viele Algen zeigen zu viele Nährstoffe an. Quellen: https://www.herold.at/blog/naturpool-bauen ; https://www.baustoffshop.de/infothek/schwimmteich-selber-bauen/
- Das Umweltbundesamt empfiehlt, den Pool in der Nacht und bei Abwesenheit abzudecken: https://umweltbundesamt.de/themen/wasser/schwimmen-baden/fragen-antworten-thema-swimmingpool
- In Österreich entstanden seit 1985 mehr als 20.000 private Schwimmteiche (https://www.baulinks.de/webplugin/2009/0616.php4), im Spiel ab 1992. Poolroboter gibt es nach Angabe des Herstellers Maytronics seit 1983 (https://www.maytronics.com/maytronics-timeline.html), im Spiel ab 1998; die Abdeckung liegt im Spiel dabei.
- Der Haushaltshelfer ist Zukunft und im Text so gekennzeichnet. Ausstiegshilfe für Tiere, Glas-Recycling: Allgemeinwissen, nicht einzeln nachgeschlagen.

## Hochhäuser und Aussichtsturm (31.12.2026)
- Wohnpark Alterlaa in Wien: Terrassen und Balkone voller Pflanzen, das Grün reicht im Sommer die Fassade entlang bis in rund 40 m Höhe. Quellen: https://taz.de/Wohnsiedlung-aus-den-1970ern-in-Wien/!5325247/ und https://wien.orf.at/stories/3350032/
- Passiv-Hochhaus: Bugginger Straße 50 in Freiburg (16 Stockwerke), Umbau 2011 fertig, Heizwärme 80 % weniger. Quelle: Fraunhofer ISE, https://www.ise.fraunhofer.de/de/forschungsprojekte/weingarten-2000-2013-modellhafte-stadtquartierssanierung-freiburg-weingarten.html
- Solarzellen an der Hochhaus-Fassade: Forschungsprojekt PV-HoWoSan an einem 16-stöckigen Haus in Frankfurt, https://publica.fraunhofer.de/handle/publica/404039 (das Jahr 2004 im Spiel ist ein Spielwert).
- Wohnungen in Mehrfamilienhäusern brauchen je Quadratmeter weniger Energie als Einfamilienhäuser und weniger Boden (Umweltbundesamt, siehe Wohnviertel). Ob sehr hohe Häuser mehr Beton je Wohnung brauchen, sagt das Spiel nicht, dafür fehlt uns eine Quelle.
- Falken brüten heute meist an hohen Bauwerken, Nistkästen helfen ihnen: NABU, https://www.nabu.de/natur-und-artenwissen/voegel/vogelportraets/wanderfalke
- Bewohner, Preise, CO2 und Prozente sind Spielwerte.
- Speicherkraftwerk (Stadt-Projekt ab 1988): Stauseen fangen Gebirgsbäche auf, das Wasser treibt tiefer liegende Turbinen an, schon nach etwa eineinhalb Minuten gibt es Strom. Quelle: Land Steiermark, Arbeitsblatt Ich tu's, https://ich-tus.steiermark.at/cms/dokumente/12958919_180986971/32dc976b/UE11_AB3_Teil2.pdf . Die Punkte für CO2 und Strom sind Spielwerte.
- Seilbahn (ab 1990): Ein fester Antrieb mit Strom zieht alle Kabinen, dort entstehen keine Abgase und es braucht keinen Akku. Quelle: Bayerisches Verkehrsministerium, https://stmb.bayern.de/vum/seilbahn/urbane_seilbahnen/grundlagen/index.php . CO2 und Zufriedenheit sind Spielwerte.

- Ausbau vom Wasserkraftwerk in der Schlucht (1.1.2027, scripts/Turbine.gd): Dass bessere Laufräder und Generatoren mehr Strom aus demselben Wasser holen, ist echt. Die Zahlen (je Stufe 8 t CO2 und 4 % Strom) sind Spielwerte.
- Parkplatz aus Sand (1.1.2027): Auf unbefestigtem Boden versickert Regen und füllt das Grundwasser auf, auf Asphalt läuft er in den Kanal. Quelle: Umweltbundesamt, Thema Bodenversiegelung.

- Verkehrszeichen (1.1.2027, scripts/Verkehrsregeln.gd): Auf Autobahnen spart Tempo 100 deutlich mehr CO2 als Tempo 130, Tempolimits senken auch Lärm und Schadstoffe, Tempo 30 macht Städte leiser. Quelle: Umweltbundesamt, https://www.umweltbundesamt.de/themen/verkehr/nachhaltige-mobilitaet/tempolimit . Im Spiel ändern die Schilder nur den Verkehr, nicht die CO2-Werte.
- Hochspannung (1.1.2027, scripts/Stromnetz.gd): Die Verluste wachsen mit dem Quadrat der Stromstärke; bei höherer Spannung fließt für dieselbe Leistung weniger Strom, also geht weniger als Wärme verloren. Quelle: https://www.ingenieur.de/technik/fachbereiche/energie/wie-funktionieren-eigentlich-hochspannungsleitungen/
- Großkraftwerk und Chemiewerk (Räume): Kohle stößt je kWh mehr CO2 aus als Öl oder Gas, aus Kühltürmen kommt Wasserdampf; die Chemie nutzt Erdöl und Erdgas als Rohstoff. Quelle: Umweltbundesamt (umweltbundesamt.de), CO2-Emissionsfaktoren für Brennstoffe. Das Grüne Chemiewerk ist im Text als neu und noch in Forschung gekennzeichnet.
- Fahrrad-Erfindungen (2.1.2027): Aluminium-Recycling braucht etwa 95 % weniger Energie als neues Aluminium (International Aluminium Institute). Pedelec: Motorhilfe nur beim Treten und bis 25 km/h (EU-Verordnung 168/2013, Art. 2), Verbrauch grob 1 kWh je 100 km, E-Auto etwa 15 bis 20 kWh (Umweltbundesamt). Erste Serien-Pedelecs 1993.
- Geschäfte und Fahrzeuge (2.1.2027): Hybrid-Autos gewinnen beim Bremsen Strom zurück und sparen vor allem im Stadtverkehr Sprit; richtiger Reifendruck und Leichtlaufreifen senken den Verbrauch (Umweltbundesamt). Erstes Serien-Hybridauto 1997.

- Boten und Zusteller auf dem Rad (2.1.2027): Laut dem EU-Projekt CycleLogistics ließen sich bis zu 51 % der motorisierten Fahrten mit Gütern in europäischen Städten aufs Rad oder Lastenrad verlegen (modelliertes Potenzial: leichte Lasten, kurze Wege), https://trimis.ec.europa.eu/project/cyclelogistics-ahead-key-step-towards-zero-emission-logistics-cities . Essen zum Mitnehmen: In Deutschland muss seit 1.1.2023 auch Mehrweg angeboten werden (kleine Betriebe ausgenommen), Umweltbundesamt, https://www.umweltbundesamt.de/themen/neue-mehrwegangebotspflicht-fuer-speisen-getraenke . Die Werte im Spiel (Feinstaub, Restmüll) sind Spielregeln.

- Wie Kraftwerke Strom machen (2.1.2027, scripts/StromErklaert.gd): Generator = Magnet dreht sich in Spulen (Induktion), Wärmekraftwerke über Dampf oder Gas und Turbine, Solarzellen ohne bewegte Teile. Pumpspeicher gewinnt etwa 75 bis 85 % zurück, https://www.energie-lexikon.info/pumpspeicherkraftwerk.html . Weitere Begriffe dort (Windenergie: Leistung wächst mit der dritten Potenz der Windgeschwindigkeit; Kohlekraftwerke: Wirkungsgrad um 40 %). Höhenwind, Weltraum-Solar und Fusion sind als Zukunft gekennzeichnet.
