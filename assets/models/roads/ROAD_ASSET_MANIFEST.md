# TIGER CITY 3D — Approved road asset set

User-approved for import into this review branch on 2026-12-06.
All six files are glTF 2.0 binary GLB assets from the Innerscene Free Parts Library.
The library terms identify the assets as CC0/public-domain and permit commercial use,
modification and redistribution: https://www.innerscene.com/tools/library/terms

## Four-lane modular set
- four_lane/four-lane-divided-road.glb — two 3.5 m lanes per direction, shoulders,
  concrete median barrier and road markings.
  Source: https://www.innerscene.com/tools/library/3d-parts/four-lane-divided-road-c1283c58
- four_lane/four-way-road-intersection.glb — four-way intersection, crosswalks and stop lines.
  Source: https://www.innerscene.com/tools/library/3d-parts/four-way-road-intersection-cb4fe8f9
- four_lane/horizontal-traffic-light.glb — mast-arm signal.
  Source: https://www.innerscene.com/tools/library/3d-parts/horizontal-traffic-light-1ef5ef46
- four_lane/cast-iron-street-lamp.glb — photoreal PBR street lamp.
  Source: https://www.innerscene.com/tools/library/3d-parts/cast-iron-street-lamp-53b9650f
- four_lane/beam-highway-bridge.glb — divided highway bridge for water crossings.
  Source: https://www.innerscene.com/tools/library/3d-parts/beam-highway-bridge-888bd57d

## Rural road
- dirt/dirt-road.glb — modular earth/gravel road with verges.
  Source: https://www.innerscene.com/tools/library/3d-parts/dirt-road-1fc1533b

## Integrity
SHA-256 values are pinned and verified in .github/workflows/import-approved-road-assets.yml.
Godot 4.4.1 import and gameplay smoke tests are required before gameplay integration.
These files are staged for the review branch only; main is not changed.
