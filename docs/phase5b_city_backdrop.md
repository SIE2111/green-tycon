# Phase 5b — Stadtkulisse (Startzustand von Smogville)

Ergänzt MainMap.tscn um eine sichtbare Stadtkulisse mit den im Konzept
beschriebenen Landmarken des Startzustands: verrostete Industriestadt,
5.000 Einwohner, Altstadt, alte Fabriken, Kohlekraftwerk, Universität
und das Büro des Tycoons (Spieler-Charakter).

Da noch keine echten Grafik-Assets vorhanden sind, werden die Landmarken
als beschriftete, farbige Platzhalter-Panels dargestellt (grau/rostig
für den Industrie-Look) — später einfach durch echte Sprites/Texturen
ersetzbar, ohne die Script-Logik zu ändern.

Voraussetzung: Phase 5 (MainMap.tscn mit BuildingPlacer, Dashboard,
KIDialogPanel, BuildMenu) ist bereits umgesetzt.

---

## 1. CityBackdrop.tscn — neue Szene

Neue Szene unter `scenes/CityBackdrop.tscn`, wird in MainMap.tscn
als Kind-Node VOR (also optisch hinter) BuildingPlacer und dem UILayer
eingefügt:

```
Node2D (Name: CityBackdrop)
├─ Landmark (Name: altstadt_landmark,     Position: (150, 400))
│  └─ Panel + Label ("🏘️ Altstadt", Farbe: warmes Braun/Sandstein)
├─ Landmark (Name: alte_fabrik_landmark,  Position: (400, 350))
│  └─ Panel + Label ("🏭 Alte Fabrik", Farbe: Rost-Grau)
├─ Landmark (Name: kohlekraftwerk_landmark, Position: (650, 300))
│  └─ Panel + Label ("⚫ Kohlekraftwerk", Farbe: Dunkelgrau/Schwarz)
├─ Landmark (Name: uni_landmark,          Position: (300, 150))
│  └─ Panel + Label ("🎓 Universität", Farbe: gedecktes Blau)
└─ Landmark (Name: tycoon_buero_landmark, Position: (850, 150))
   └─ Panel + Label ("🏢 Büro des Tycoons", Farbe: dunkles Grün-Akzent)
```

Jede "Landmark"-Node ist ein einfacher `Panel`-Node mit fester Größe
(z. B. 140×100) und einem zentrierten `Label`-Kind-Node mit dem
jeweiligen Text. Panel-Hintergrundfarbe über eine `StyleBoxFlat`-Resource
setzen (kein eigenes Sprite nötig).

---

## 2. CityBackdrop.gd

Optionales Script an die Wurzel-Node, um bei Bedarf später Smog-Overlay
oder Verfärbung je nach `TimelineManager.current_year` umzuschalten
(z. B. Gebäude werden mit fortschreitender Epoche grüner/sauberer):

```gdscript
extends Node2D

func _ready() -> void:
	if TimelineManager:
		TimelineManager.year_advanced.connect(_on_year_advanced)

func _on_year_advanced(new_year: int) -> void:
	# Platzhalter-Hook: hier später visuelles Umfärben der Landmarken
	# je nach Epoche einbauen (z.B. Kohlekraftwerk wird durch
	# Solarpark-Sprite ersetzt, sobald TechInfrastructureManager
	# die entsprechende Epoche meldet).
	pass
```

---

## 3. Einbindung in MainMap.tscn

`scenes/CityBackdrop.tscn` als Instanz in `MainMap.tscn` einfügen,
als ERSTES Kind der Wurzel-Node (damit es optisch hinter BuildingPlacer
und dem UILayer liegt, nicht davor).

Node-Reihenfolge in MainMap.tscn danach:
```
MainMap (Node2D)
├─ CityBackdrop (Instanz, NEU — ganz oben in der Liste)
├─ BuildingPlacer
├─ Dashboard
├─ KIDialogPanel
└─ UILayer (CanvasLayer)
```

Hinweis für Claude Code: Falls Godot bei verschachtelten Panel/Label-
Kombinationen abweichende Standard-Node-Namen vergibt, bitte konsistent
mit den hier vorgeschlagenen Namen versehen (z. B. über "Node umbenennen"),
damit spätere Skripte diese referenzieren können.
