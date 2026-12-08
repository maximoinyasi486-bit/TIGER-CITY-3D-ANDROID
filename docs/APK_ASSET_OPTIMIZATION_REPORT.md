# TIGER-CITY-3D — Ripoti ya Ukubwa wa Assets na Android Export

**Tarehe ya ukaguzi:** 2026-12-08  
**Repository:** `maximoinyasi486-bit/TIGER-CITY-3D-ANDROID`  
**Hali ya usalama:** Hakuna asset iliyofutwa, kubadilishwa, au kupunguzwa ubora katika ukaguzi huu.

## Muhtasari wa utekelezaji

Ukaguzi wa awali umefanyika kwenye nakala ya repository ya Godot 4.4. Godot headless project validation imepita bila hitilafu ya exit code. Mipangilio ya mradi tayari inalenga Android kwa kutumia `gl_compatibility`, na ETC2/ASTC VRAM compression imewashwa kupitia `project.godot`.

Android APK halisi haikujengwa katika sandbox hii kwa sababu Android SDK, Gradle, na Godot Android export templates hazipo. Kwa hiyo ripoti hii haitoi namba ya APK iliyothibitishwa; inatoa baseline ya repository na inaweka wazi hatua ya mwisho inayohitaji CI au mashine yenye export toolchain.

## Baseline ya ukubwa

Ukubwa wa nakala ya kazi bila `.git` ni takriban **402.5 MiB**. `.git` pack yenye historia ya repository ni takriban **301.2 MiB**, lakini hiyo si sehemu ya APK. Kwenye `assets/` kuna **381 files** zenye ukubwa wa takriban **322.7 MiB**.

| Kundi | Files | Jumla ya ukubwa | Files zenye `res://` reference ya moja kwa moja | Ukubwa wa hizo references |
|---|---:|---:|---:|---:|
| Buildings | 27 | 20.18 MiB | 4 | 0.12 MiB |
| Vehicles | 38 | 14.54 MiB | 23 | 11.60 MiB |
| Trains/transit | 9 | 5.28 MiB | 6 | 3.44 MiB |
| Roads | 7 | 37.13 MiB | 6 | 37.13 MiB |
| Textures/images | 150 | 112.21 MiB | 6 | 19.70 MiB |
| Audio | 0 | 0.00 MiB | 0 | 0.00 MiB |
| UI | 11 | 0.01 MiB | 0 | 0.00 MiB |
| Other/coastal/catalogue/source support | 139 | 210.53 MiB | 69 | 97.15 MiB |

Namba za “direct reference” ni za kuchuja awali tu. Kwa sababu mchezo hutumia `ResourceLoader`, catalogues, GLTF sidecars, na paths zinazoundwa dynamically, faili lisiloonekana kama direct reference halipaswi kutangazwa kuwa halitumiki bila runtime audit. Kwa hiyo hakuna faili limeondolewa kwenye export kwa msingi wa jedwali hili pekee.

## Faili kubwa zinazohitaji uangalizi

Faili kubwa zaidi ni `fire-station-innerscene.glb` (takriban 22.6 MiB), `power-plant-innerscene.glb` (16.8 MiB), `beam-highway-bridge.glb` (13.3 MiB), `beach-with-waves-strip.glb` (12.5 MiB), `lighthouse.glb` (8.5 MiB), pamoja na normal/albedo terrain na canal textures. Hizi ni assets za ubora wa juu zinazoweza kutumika; hazijapunguzwa ubora kwa kubahatisha.

## Marudio yaliyotambuliwa

Hash audit imepata **duplicate groups 13**, zenye **27 files** byte-for-byte zinazofanana. Mifano muhimu ni texture za military post zenye majina mawili, textures za concrete za power plant/water tower, na baadhi ya modeli za pickup/SUV/sedan/taxi/bus/truck katika families tofauti. Haya ni mapendekezo ya consolidation ya baadaye tu; faili zote mbili zimehifadhiwa kwa sasa kwa sababu zinaweza kuwa na references tofauti au provenance tofauti.

## Assets zinazoweza kuwa source-only

Kuna takriban **2.63 MiB ya `.blend`**, **2.15 MiB za `.fbx`**, na **7.57 MiB ya `.zip`** ndani ya assets. Hizi ni source/archive files na si lazima ziingie kwenye APK ya runtime. Pia kuna README, LICENSE, manifest na provenance files. Source/archive files zimehifadhiwa kwenye `assets/source_archive/` pamoja na `.gdignore`, hivyo zimebaki kwenye Git lakini Godot hazifanyi import wakati wa build. Hakuna faili iliyofutwa.

## Mipangilio ya Android iliyopo

`project.godot` tayari ina `textures/vram_compression/import_etc2_astc=true` na mobile renderer ya `gl_compatibility`. `export_presets.cfg` ina Android preset yenye ARM64 pekee, jambo linalopunguza ukubwa ikilinganishwa na kujumuisha armeabi-v7a, x86, na x86_64. Preset bado inatumia `export_filter="all_resources"`; hii ni salama kwa correctness lakini si bora kwa APK ndogo.

Kwa release optimization, hatua inayopendekezwa ni kuunda preset ya pili ya QA/release inayotumia resource allow-list inayotokana na runtime audit, huku preset ya sasa ikibaki kama fallback. Allow-list lazima ijumuishwe na dependencies za GLB/GLTF na paths zote za catalogue, coastal, ship, military, road, train, vehicle, terrain na UI. Hii inazuia kuondoa kwa bahati mbaya assets zinazopakiwa dynamically.

## Hatua iliyofuata ya build comparison

Kwenye mashine yenye Godot 4.4 export templates na Android SDK, jenga APK ya baseline kwanza, hifadhi `stat -c%s build/TIGER-CITY-3D-debug.apk`, kisha jenga release/optimized preset na linganisha bytes. Baada ya hapo pima startup, scene loading, catalogue thumbnails, roads, trains, military vehicles, coastal assets, touch input, memory na FPS kwenye kifaa cha Android.

**Hitimisho:** asset library imechambuliwa, marudio yameorodheshwa, Android compression/ARM64 settings zimehakikiwa, na hakuna asset iliyofutwa. APK size-before/after bado inahitaji Android toolchain; haipaswi kudaiwa kuwa imepimwa mpaka APK halisi itoke kwenye CI au mashine yenye templates na SDK.
