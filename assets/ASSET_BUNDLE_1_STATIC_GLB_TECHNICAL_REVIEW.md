# Asset Bundle 1 — Static GLB Technical Review

Date: 1 January 2027  
Scope: structural inspection of the original release archive; no Godot import or rendering was run.

## Inspection result

- The release contains 187 GLB entries.
- SHA-256 comparison found 151 unique GLB payloads and 36 duplicate pairs. The duplicated files are repeated copies of the ModKit GLBs under both `Exports/GLTF/` and `asset-pack-ue-threejs-blender-unity-1.2/exports/GLTF/`. They are byte-identical copies, not 36 additional models. Keep one canonical staged copy of each model.
- The selected ModKit set has 38 distinct GLB names. The Kenney Modular Buildings set has 108 GLB files.
- Each inspected ModKit GLB has one mesh, one primitive, one material and one node. The Kenney GLBs inspected have one mesh/primitive/material/node and one texture reference. These counts describe the glTF JSON structure only; they do not prove that Godot imports or renders the files correctly.
- No skinning or animation is present in the selected ModKit/Kenney architectural candidates. They are static environment pieces.
- Kenney GLBs use a modular grid: the sample house/tower pieces have source-space dimensions in compact modular units. They must not be dropped into the current city layout as if their dimensions were metres. Confirm scale and visual fit in an actual viewer before use.

## Source-space dimensions — ModKit industrial

Dimensions below are computed from the POSITION accessor min/max values in the GLB files, in source coordinates. They are not verified Godot world-space dimensions.

| Model | X × Y × Z |
|---|---:|
| SM_Barrel | 0.627 × 0.935 × 0.627 |
| SM_Barrel_Dented | 0.640 × 0.934 × 0.616 |
| SM_Barrel_Open | 0.627 × 1.010 × 0.627 |
| SM_Beam_4m | 4.000 × 0.340 × 0.205 |
| SM_Ceiling_4m | 4.000 × 0.200 × 4.000 |
| SM_Crate_Broken | 0.600 × 0.600 × 0.600 |
| SM_Crate_Large | 1.040 × 1.020 × 1.040 |
| SM_Crate_Small | 0.640 × 0.620 × 0.640 |
| SM_Crate_Stack | 1.220 × 1.200 × 0.700 |
| SM_Debris_Scatter | 1.200 × 0.178 × 1.207 |
| SM_Door_Panel | 1.180 × 2.170 × 0.105 |
| SM_Doorframe | 1.400 × 2.300 × 0.260 |
| SM_Floor_4m | 4.000 × 0.200 × 4.000 |
| SM_Floor_Hatch | 1.100 × 0.090 × 1.100 |
| SM_Pallet | 1.200 × 0.122 × 0.800 |
| SM_Parapet_4m | 4.000 × 0.900 × 0.280 |
| SM_Pillar_3m | 0.496 × 3.000 × 0.496 |
| SM_Pipe_2m | 2.000 × 0.297 × 0.297 |
| SM_Railing_4m | 4.000 × 1.100 × 0.100 |
| SM_Roof_Corner_4m | 4.440 × 1.473 × 4.440 |
| SM_Roof_Flat_4m | 4.440 × 0.280 × 4.440 |
| SM_Roof_Pitched_4m | 4.440 × 1.527 × 4.440 |
| SM_Roof_Ridge_4m | 4.000 × 0.181 × 0.520 |
| SM_Roof_Trim_4m | 4.000 × 0.260 × 0.160 |
| SM_Roof_Valley_4m | 4.440 × 1.480 × 4.440 |
| SM_Rubble_Pile | 0.822 × 0.549 × 0.661 |
| SM_Sign_Wall | 1.100 × 0.551 × 0.140 |
| SM_Stairs_4m | 1.760 × 3.000 × 4.000 |
| SM_Support_Column_3m | 0.560 × 3.000 × 0.560 |
| SM_Vent_Wall | 0.900 × 0.600 × 0.125 |
| SM_Wall_Arch_4m | 4.000 × 3.000 × 0.200 |
| SM_Wall_Corner_4m | 4.000 × 3.000 × 4.000 |
| SM_Wall_Damaged_4m | 4.000 × 3.000 × 0.200 |
| SM_Wall_Doorway_4m | 4.000 × 3.000 × 0.200 |
| SM_Wall_Half_2m | 2.000 × 3.000 × 0.200 |
| SM_Wall_Reinforced_4m | 4.000 × 3.000 × 0.300 |
| SM_Wall_Straight_4m | 4.000 × 3.000 × 0.200 |
| SM_Wall_Window_4m | 4.000 × 3.000 × 0.200 |

## Selected Kenney sample building dimensions

| Model | X × Y × Z |
|---|---:|
| building-sample-house-a | 1.096 × 1.144 × 2.000 |
| building-sample-house-b | 1.091 × 1.981 × 2.200 |
| building-sample-house-c | 2.000 × 1.981 × 2.200 |
| building-sample-tower-a | 1.100 × 2.500 × 1.250 |
| building-sample-tower-b | 1.100 × 1.888 × 1.250 |
| building-sample-tower-c | 1.100 × 3.138 × 1.275 |
| building-sample-tower-d | 1.100 × 3.763 × 1.100 |

These dimensions expose an important scale concern: the sample buildings are compact modular assemblies, not large city blocks. They may need deliberate modular composition and a consistent scale multiplier, but no multiplier is approved in this static review.

## Chapter-by-chapter candidate disposition

### Chapter 1 — Awakening / Metro 7
- Strongest Bundle 1 candidates: wall straight/corner/damaged/doorway, floor, ceiling, beam, support column, doorframe, pipe, vent, hatch and railing.
- Use only in service corridors or damaged station sections after visual review.
- Do not use the city-house/tower modules as metro architecture.
- The pack does not provide a train, rail track, platform edge, ticket gates or station-specific signs.

### Chapter 2 — The Silent Hospital
- Bundle 1 has no convincing hospital-specific props.
- ModKit wall/floor/doorframe pieces could be structural only if the existing hospital proportions and room openings match.
- Do not dress wards with industrial crates, barrels or rubble just to increase asset count.
- Dedicated hospital beds, IV stands, wheelchairs, stretchers, monitors and detailed medical equipment remain acquisition gaps.

### Chapter 3 — Forgotten City
- Strongest match: Kenney house/tower/building modules for skyline and facade variation; ModKit damaged wall, rubble, debris, sign, crate and pallet for roadside dressing.
- Keep the Kenney modules as candidate distant/mid-distance silhouettes until their compact modular dimensions and appearance are confirmed.
- Compare against the three existing Mint factory/warehouse models before adding another large building silhouette.
- Preserve the road corridor, NPC positions, water, combat spaces and hidden-route entrances.

### Chapter 4 — Last Signal Project
- Strongest candidates: reinforced/damaged walls, doorway, doorframe, floor/ceiling, beams, columns, pipes, vents, hatch, stairs and railings.
- Prioritize a restrained facility kit; avoid city-house modules.
- Existing procedural server racks and lab table remain placeholders; Bundle 1 does not provide a research-equipment set.

### Chapter 5 — The Truth / Core Archive
- Bundle 1 is not a suitable primary art kit for the finale.
- A small number of industrial structural pieces may be hidden support geometry only.
- Keep the central memory core, archive rings and monoliths as the visual identity. Bespoke archive, record-storage and core-detail assets are still needed.

## Duplicate and selection policy

1. Keep the staged canonical copies in `assets/models/candidates/asset_bundle_1/`.
2. Do not copy the second byte-identical ModKit subtree into the runtime project.
3. Do not stage both FBX and GLB variants of the same model for Android. Prefer the already staged GLB candidate format.
4. Keep source README and CC0 license files alongside the candidate folders.
5. Do not delete the original release archive or the existing project models as part of this review.

## Integration gate

The current data supports technical filtering and chapter mapping only. Before live integration, each selected asset still needs:
- visual review for shape, materials, texture appearance and scale;
- orientation/pivot review against the scene coordinate system;
- placement review against existing route-critical nodes and interactables;
- collision decisions authored separately from decorative mesh placement;
- mobile draw-call, material and memory review.

No Godot import, scene test, bug-finding test, APK build or live chapter scene edit was performed for this report. The five-chapter preview scene remains a candidate showcase, not a visual approval.

## Repository-wide GLB duplicate check — current main snapshot

Repository snapshot inspected: commit `ec36e322bfb9656de39c6f87f69fce631835e28c` (1 January 2027). The recursive Git tree contains 177 GLB paths: 146 staged Bundle 1 candidates and 31 GLB paths elsewhere in the project.

- Compared Git blob object IDs for every staged candidate against every non-candidate GLB in the repository. **No candidate has an identical blob** to an existing project GLB. This rules out byte-identical copies, not visually similar models or meshes with different file encodings.
- The 31 non-candidate GLB paths represent 28 unique file contents. Three exact duplicate pairs exist between root-level copies and their canonical `assets/models/industrial/` copies:
  - `abandoned-factory-building (2).glb` ↔ `assets/models/industrial/abandoned-factory-building (2).glb`
  - `abandoned-warehouse-building.glb` ↔ `assets/models/industrial/abandoned-warehouse-building.glb`
  - `industrial-metal-warehouse.glb` ↔ `assets/models/industrial/industrial-metal-warehouse.glb`
- These existing duplicates were **not deleted**. The `assets/models/industrial/` paths are the documented canonical locations; removing root-level copies should be a separate cleanup decision after checking all scene/resource references.

The repository-wide comparison uses Git blob IDs as an exact-content test. It is not a visual similarity search, Godot import test, scene-reference audit, or Android runtime validation. No game tests or APK workflow were run.
