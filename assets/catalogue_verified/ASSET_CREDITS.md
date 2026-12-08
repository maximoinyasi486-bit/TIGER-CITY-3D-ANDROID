# Tiger City 3D — Verified Catalogue Assets

Research and download date: 2026-12-06.

This folder contains actual downloaded files, not screenshots. Every model entry below has an official source page, a direct file URL, a license record, a local SHA-256 hash, and a Godot 4.4.1 import note. The folder is a first production integration set; it does not claim that every requested category is fully covered.

## UI

- **Kenney UI Pack** — [official page](https://kenney-assets.itch.io/ui-pack), [direct ZIP](https://opengameart.org/sites/default/files/kenney_ui-pack.zip). CC0 1.0; commercial use and attribution-free according to the publisher. The ZIP contains PNG sprites/spritesheets and vector sources. Local archive: `ui/kenney_ui-pack.zip`; SHA-256: `a8a14a234911eb648c062622915c93e79e94e97cb7f9f375a70f6617f1174318`.
- **Tabler Icons** — the dashboard uses the committed SVG subset in `../ui/tabler/`. Source: [Tabler repository](https://github.com/tabler/tabler-icons). MIT license; retain `../ui/tabler/LICENSE.txt` and `../ui/tabler/ASSET_CREDITS.md`.

## 3D models

| Catalogue role | Local file | Official page | Direct download | License | SHA-256 |
|---|---|---|---|---|---|
| Hospital | `models/services/hospital-building-mint.glb` | [Mint hospital](https://mint.gg/free-3d-models/hospital-building) | [GLB](https://cdn.mint.gg/owned-artifacts/7145cfefcea5448e0b982084d66776ac8f4704b14d091b013fff5e789a679ba0) | CC0 1.0; commercial use, modification and redistribution allowed; no attribution required | `18577cfbef0aa8e697d4583e03708eb5ed9aa5c8338363a3500545db293ddb72` |
| Fire station | `models/services/fire-station-innerscene.glb` | [Innerscene fire station](https://www.innerscene.com/tools/library/3d-parts/fire-station-537ccb8e) | [GLB endpoint](https://www.innerscene.com/api/library/fire-station-537ccb8e/download) | CC0; commercial use and redistribution allowed; no credit required | `071d184766bde2ab934e1c1445a13d4b95e4415196716679d816175627695ae7` |
| Glass office | `models/commercial/glass-office-block-vinish.glb` | [Vinish office models](https://vinish.dev/free-3d-models/office-buildings) | [GLB](https://vinish-models.pages.dev/office-buildings/glass-office-block.glb) | CC BY 4.0; credit `Glass Office Block by vinish.dev (https://vinish.dev/free-3d-models/), CC BY 4.0` | `130fa0a5783cc5e545ee7677b9d4b4f7105db2d4af54b311fc33639977dba410` |
| Factory | `models/industrial/factory-grab3d.glb` | [Grab3D factory](https://grab3d.com/models/buildings/factory/) | [GLB](https://grab3d.com/dl/factory/factory.glb) | CC0; commercial use, no attribution | `88835f3e025d1d9673b9e1c57ede0fb07bba9d1861bf5f8cd6af02b5d6e25c1e` |
| Warehouse | `models/industrial/warehouse-grab3d.glb` | [Grab3D warehouse](https://grab3d.com/models/buildings/warehouse/) | [GLB](https://grab3d.com/dl/warehouse/warehouse.glb) | CC0; commercial use, no attribution | `deb358efeb714048dbd567f3de0024d84232d39103aa3513d53640e858ab9ef3` |
| City bus | `models/transport/city-bus-grab3d.glb` | [Grab3D city bus](https://grab3d.com/models/vehicles/city-bus/) | [GLB](https://grab3d.com/dl/city-bus/city-bus.glb) | CC0; commercial use, no attribution | `42ad77fe1d2b5c4843299057e926be4cf088138ed984d966a8073b7e2c7a49f4` |
| Semi truck | `models/transport/semi-truck-grab3d.glb` | [Grab3D semi truck](https://grab3d.com/models/vehicles/semi-truck/) | [GLB](https://grab3d.com/dl/semi-truck/semi-truck.glb) | CC0; commercial use, no attribution | `dd44db382a807c0b86c3e822c6d36bddd9c1e3ead62627e52ee978efc755edc0` |
| Diesel locomotive | `models/transport/diesel-locomotive-grab3d.glb` | [Grab3D diesel locomotive](https://grab3d.com/models/vehicles/diesel-locomotive/) | [GLB](https://grab3d.com/dl/diesel-locomotive/diesel-locomotive.glb) | CC0; commercial use, no attribution | `efadda3c9e42c4f39bac0c7e334a2075aad2b543309d575a65a44a3c86ea1935` |
| Water tower | `models/utilities/water-tower-innerscene.glb` | [Innerscene water tower](https://www.innerscene.com/tools/library/3d-parts/water-tower-f497060c) | [GLB endpoint](https://www.innerscene.com/api/library/water-tower-f497060c/download) | CC0; commercial use, modification and redistribution allowed; no credit required | `363c7f1cedc5d2ea9bf4e0c8f698090a802a5ebb901d52b8562df143e206e9ea` |
| Power plant | `models/utilities/power-plant-innerscene.glb` | [Innerscene power plant](https://www.innerscene.com/tools/library/3d-parts/power-plant-with-cooling-towers-5c41b0c9) | [GLB endpoint](https://www.innerscene.com/api/library/power-plant-with-cooling-towers-5c41b0c9/download) | CC0; commercial use and no credit required | `2e2ae8ff46ec7d2b4870b57378be511373990ff18841f5a650d0ce3cf0779252` |
| Pad transformer | `models/utilities/pad-transformer-innerscene.glb` | [Innerscene transformer](https://www.innerscene.com/tools/library/3d-parts/pad-mounted-distribution-transformer-c2ef02c1) | [GLB endpoint](https://www.innerscene.com/api/library/pad-mounted-distribution-transformer-c2ef02c1/download) | CC0; commercial use and no credit required | `782667b0086e364f0058ece0e900476374c777c52b1968b1cb8d375096c90934` |

## Godot 4.4.1 import notes

Prefer GLB in Godot 4.4.1 because glTF/GLB imports directly and keeps embedded materials. The catalogue preview mapping in `scripts/main.gd` now points selected existing modes to the verified GLBs without changing placement, save compatibility, or simulation logic. Use visibility ranges/LOD, simplified collision, and texture compression for heavy files such as the fire station and power plant. The Mint hospital is delivered at set-dressing scale and needs a single uniform scale multiplier when used in the world. Keep CC BY attribution for the Vinish office model.

## Coverage gaps

No qualifying realistic residential set or sewage/wastewater plant was found with all requested evidence: public GLB/GLTF/FBX download, explicit commercial-use license, realistic geometry, and PBR evidence. Police, school/university, railway-station, and whole supermarket/mall shells also remain incomplete and should not be represented as verified integrations until their files and licenses are checked.

The direct source URLs and full research reports are in `research-assets/` outside the repository workspace. `FILE_MANIFEST.tsv` records local sizes.
