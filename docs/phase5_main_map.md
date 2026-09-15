# Phase 5 — MainMap-Szene & Bau-Interaktion (Green Tycoon)

WICHTIG: Green Tycoon nutzt laut Konzept KEIN TileMap-/Grid-System, keine
Isometrie, keine Leitungs-Layer. Gebäude werden simpel per Mausklick
platziert. Diese Datei baut nur die fehlende Verbindung: eine sichtbare
MainMap-Szene, die die in Phase 3 bereits gebauten Komponenten
(BuildingPlacer.gd, Dashboard.tscn, KIDialogPanel.tscn) zusammenführt und
UI-Buttons für Gebäudeauswahl und Grundstückskauf ergänzt.

Voraussetzung: Phase 2 (Login) und Phase 3 (Manager + BuildingPlacer,
Dashboard, KIDialogPanel) sind bereits umgesetzt.

---

## 1. MainMap.tscn — Szenenaufbau

Neue Szene unter `scenes/MainMap.tscn`:

```
Node2D (Name: MainMap, Script: MainMap.gd)
├─ BuildingPlacer (Node2D, Script: bereits vorhandenes scripts/BuildingPlacer.gd)
├─ Dashboard (Instanz von scenes/Dashboard.tscn)
├─ KIDialogPanel (Instanz von scenes/KIDialogPanel.tscn)
└─ CanvasLayer (Name: UILayer)
   └─ BuildMenu (HBoxContainer, unten am Bildschirmrand)
      ├─ Button (Name: solar_button,     Text: "☀️ Solarzelle")
      ├─ Button (Name: wind_button,      Text: "💨 Windrad")
      ├─ Button (Name: recycling_button, Text: "♻️ Recycling-Fabrik")
      ├─ Button (Name: buy_quarry_button,  Text: "Alter Steinbruch kaufen (5.000 €)")
      ├─ Button (Name: buy_coalyard_button, Text: "Kohle-Lagerplatz kaufen")
      └─ Button (Name: buy_field_button,   Text: "Brachland kaufen (3.000 €)")
```

---

## 2. MainMap.gd

Script an die Wurzel-Node `MainMap` hängen:

```gdscript
extends Node2D

@onready var building_placer = $BuildingPlacer
@onready var solar_button = $UILayer/BuildMenu/solar_button
@onready var wind_button = $UILayer/BuildMenu/wind_button
@onready var recycling_button = $UILayer/BuildMenu/recycling_button
@onready var buy_quarry_button = $UILayer/BuildMenu/buy_quarry_button
@onready var buy_coalyard_button = $UILayer/BuildMenu/buy_coalyard_button
@onready var buy_field_button = $UILayer/BuildMenu/buy_field_button

func _ready() -> void:
	solar_button.pressed.connect(func(): building_placer.select_building_to_build("solar_panel"))
	wind_button.pressed.connect(func(): building_placer.select_building_to_build("wind_turbine"))
	recycling_button.pressed.connect(func(): building_placer.select_building_to_build("recycling_plant"))

	buy_quarry_button.pressed.connect(func(): _buy("plot_old_quarry"))
	buy_coalyard_button.pressed.connect(func(): _buy("plot_coal_yard"))
	buy_field_button.pressed.connect(func(): _buy("plot_empty_field"))

func _buy(plot_id: String) -> void:
	# player_capital kommt aus GameState/Dashboard, falls dort bereits verwaltet —
	# falls GameState noch nicht existiert, hier vorerst einen Platzhalterwert nutzen
	# oder die Kapitalführung mit dem bereits gebauten Dashboard.gd abstimmen.
	if PropertyManager:
		var current_capital = 0.0
		if has_node("/root/GameState") and GameState.has_method("get_capital"):
			current_capital = GameState.get_capital()
		var new_capital = PropertyManager.buy_property(plot_id, current_capital)
		if has_node("/root/GameState") and GameState.has_method("set_capital"):
			GameState.set_capital(new_capital)
```

Hinweis für Claude Code: Falls `GameState.gd` (Kapitalverwaltung) noch nicht
existiert oder andere Methodennamen hat als hier angenommen, bitte an das
bereits vorhandene Dashboard.gd (das ja schon Kapital/CO₂/Jahr anzeigt)
angleichen, statt eine neue Datenquelle zu erfinden.

---

## 3. Login-Screen-Übergang prüfen

`LoginScreen.gd` wechselt nach erfolgreichem Login bereits zu
`res://scenes/MainMap.tscn`, falls die Datei existiert (siehe Phase 2).
Mit dieser Datei existiert sie jetzt — keine weitere Änderung an
LoginScreen.gd nötig.
