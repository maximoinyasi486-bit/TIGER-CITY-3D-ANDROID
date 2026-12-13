# DaySkyHDRI069A — TIGER CITY 3D

Integrated as a mobile-friendly equirectangular panorama sky for Godot 4.4.

- `DaySkyHDRI069A_1K.jpg`: valid, optimized 384×192 panorama re-encoded from the official [ambientCG 1K tonemapped source](https://ambientcg.com/a/DaySkyHDRI069A) (CC0; 16.6 KB) for Android-friendly memory and import cost.
- `DaySkyHDRI069A_1K.tres`: reusable Godot Sky resource.
- `scripts/main.gd`: loads the panorama while retaining the existing ambient lighting, fog, filmic tonemapping and directional sun. A procedural fallback prevents a missing resource from breaking startup.

The supplied EXR remains in the separately delivered source archive; the in-game asset uses the supplied tonemapped panorama for broad Android renderer compatibility. Run the Godot 4.4 import and Android gameplay/screenshot checks before merging.
