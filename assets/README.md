# TIGER CITY 3D — Original asset library

This repository now includes two asset families:

- `models/`: original lightweight GLB meshes (homes, commercial blocks, factory, tower, car, bus, truck, train, station and cargo ship).
- `scenes/`: reusable Godot 4.4 3D scenes generated from original mesh geometry by `scripts/city_asset.gd`.

## Added reusable scene assets

| Scene | Asset |
|---|---|
| `hospital.tscn` | Hospital with emergency wing and cross signage |
| `school.tscn` | School block, windows, roof and flag |
| `police.tscn` | Police station |
| `fire_station.tscn` | Fire station and garage bay |
| `water_tower.tscn` | Elevated water tank and support legs |
| `sewage_plant.tscn` | Wastewater clarifier tanks and control building |
| `wind_turbine.tscn` | Wind turbine tower and rotor |
| `container_crane.tscn` | Port container crane |
| `excavator.tscn` | Tracked excavator |
| `bus_stop.tscn` | Passenger shelter and bench |
| `park_fountain.tscn` | Public park fountain |
| `power_transformer.tscn` | Electrical transformer station |

## Use in Godot

Load an asset with `preload("res://assets/scenes/hospital.tscn").instantiate()` and add it to a Node3D parent. The scenes are authored from Godot primitive mesh resources and original geometry; they are not ripped from SimCity or another commercial game.

These are first-pass mobile-friendly assets. They are not yet photorealistic PBR/LOD models, and the gameplay build menu has not yet been wired to every new scene. Validation through the Godot headless workflow is required before treating them as production-ready.
