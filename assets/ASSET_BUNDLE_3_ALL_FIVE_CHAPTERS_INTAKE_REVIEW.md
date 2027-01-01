# Asset Bundle 3 — All-Five-Chapter Intake Review

Date: 1 January 2027  
Binary asset commit: `21f895076294a7defb739d9b26ec6bbe9cc8f108`  
Workflow: [Fetch Free CC0 Candidates Across All Five Chapters](https://github.com/ywtwb7469-cmyk/THE-LAST-SIGNAL/actions/runs/53132380835) — completed successfully.  
Status: 13 GLBs downloaded, checked and staged as isolated candidates. No live-scene integration or Godot visual approval.

## Acquisition summary

**13 GLB files**, **1,628,144 bytes (about 1.55 MiB)** combined.

- 12 tevy files: exact published byte-count and SHA-256 verification against the publisher catalogue; all pinned version/LOD and CC0 1.0.
- 1 Mint file: exact published byte-count (332,968), stated CC0 1.0 license and GLB header verified. The publisher does not publish a SHA-256 for this file.

## Chapter 1 — Awakening / Metro

| Candidate | LOD | Triangles | Bytes | Source |
|---|---:|---:|---:|---|
| Metro Train Car | 2 | 5,420 | 245,156 | https://tevy.dev/models/metro-train-car |
| Metro Wall Sign Frame | 2 | 56 | 27,924 | https://tevy.dev/models/metro-wall-sign-frame |

The train car's full source bounds are 2.84 × 3.88 × 19.64 m. Its low-poly LOD is suitable for evaluating a metro-specific landmark, but the length means it must be placed only after checking corridor width, sightlines and route clearance. The sign frame is blank and needs authored station graphics if selected.

## Chapter 2 — The Silent Hospital

| Candidate | LOD | Triangles | Bytes | Source |
|---|---:|---:|---:|---|
| Hospital Ward | 2 | 5,388 | 306,400 | https://tevy.dev/models/hospital-ward |

The ward module is 8.2 × 3.6 × 6.162 m and contains multiple patient bays. It is a clean/in-service ward design rather than a damaged abandoned ward. Use it for room-layout comparison only until its materials and appearance are checked against the existing hospital atmosphere. The Bundle 2 abandoned medical props remain the stronger match for damaged clinical set dressing.

## Chapter 3 — Forgotten City

| Candidate | LOD | Triangles | Bytes | Source |
|---|---:|---:|---:|---|
| Abandoned Fuel Station | 2 | 3,210 | 179,200 | https://tevy.dev/models/abandoned-fuel-station |
| City Bus | 2 | 4,036 | 95,636 | https://tevy.dev/models/city-bus |
| City Street Lamp | 2 | 360 | 103,060 | https://tevy.dev/models/city-street-lamp |
| City Sidewalk With Guard Fence | 2 | 116 | 24,884 | https://tevy.dev/models/city-sidewalk-guard-fence-12-m |

These add a recognisable roadside landmark, transport silhouette and street infrastructure to the existing ruined-city blockout. They do not replace the existing six city blocks, tower, rubble or previously staged Kenney/Mint building candidates. The bus and fuel station are large set pieces; check road width, navigation and camera visibility before any placement.

## Chapter 4 — Last Signal Project

| Candidate | LOD | Triangles | Bytes | Source |
|---|---:|---:|---:|---|
| Lab Island Bench | 2 | 1,604 | 63,688 | https://tevy.dev/models/lab-island-bench |
| Lab Drawer Bench | 2 | 594 | 41,180 | https://tevy.dev/models/lab-drawer-bench |
| Lab Sink Bench | 2 | 929 | 75,740 | https://tevy.dev/models/lab-sink-bench |
| Lab Chest Freezer | 2 | 366 | 49,980 | https://tevy.dev/models/lab-chest-freezer |
| Specimen Stasis Tank | 2 | 2,602 | 82,328 | https://tevy.dev/models/specimen-stasis-tank |

These modular research props directly extend the existing procedural server racks, lab table, hazard stripes and overhead cable dressing. The benches are modular candidates; their join geometry, material consistency and fit with the current corridor must be checked before placement.

## Chapter 5 — The Truth / Core Archive

| Candidate | Triangles | Bytes | Source |
|---|---:|---:|---|
| Distressed Wooden Shelf | 182 | 332,968 | https://mint.gg/free-3d-models/distressed-wooden-shelf |

This is a very light, general storage shelf. It may add background storage, but the Bundle 2 Evidence Locker Shelf is a stronger match for identity records and evidence. The existing bespoke memory-core platform, pillars, pylons, archive rings, monoliths and central console remain the chapter's defining architecture; this shelf is supplementary only.

## Repository locations

- Candidate files: `assets/models/candidates/asset_bundle_3/`
- Isolated preview source: `scenes/asset_previews/asset_bundle_3_all_five_chapters.tscn`
- Provenance and source/license notes: `assets/models/candidates/asset_bundle_3/README.md`

## Integration gates and honest status

- All 13 GLBs are staged; no model is yet approved as final production art.
- The preview board source references the 13 candidate models, but has not been opened or rendered in Godot.
- No live chapter scenes, gameplay scripts, navigation, collision, story interactions or chapter transitions were changed.
- No Godot import/render test, bug-finding test, Android profiling or APK build was performed.
- Before integration, review visual style, pivots, scale, texture/material cost, import compatibility, occlusion and route clearance.
- Chapter 5's bespoke memory-core art remains a distinct refinement task; the new shelf does not complete it.
