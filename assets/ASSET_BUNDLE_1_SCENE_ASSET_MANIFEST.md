# Asset Bundle 1 — Scene-to-Asset Candidate Manifest

Date: 1 January 2027  
Status: candidate selection only; no live scene references have been added.

## Candidate library roots

- `res://assets/models/candidates/asset_bundle_1/modkit_industrial/`
- `res://assets/models/candidates/asset_bundle_1/kenney_modular_buildings/`

The staged ModKit library contains 38 GLBs (about 1.64 MiB total). Its largest single model is `SM_Barrel_Open.glb` (about 124 KB, approximately 3,068 triangles in the GLB accessor scan). The Kenney library contains 108 GLBs (about 0.74 MiB total), with the largest single GLB sample tower around 45 KB and approximately 524 triangles. These are source-file/mesh-structure figures only; they do not measure Godot draw calls, material cost, collision cost or frame rate.

## Chapter 1 — Awakening / Metro

**Primary candidate structures**
- `modkit_industrial/SM_Wall_Straight_4m.glb`
- `modkit_industrial/SM_Wall_Corner_4m.glb`
- `modkit_industrial/SM_Wall_Damaged_4m.glb`
- `modkit_industrial/SM_Wall_Doorway_4m.glb`
- `modkit_industrial/SM_Floor_4m.glb`
- `modkit_industrial/SM_Ceiling_4m.glb`
- `modkit_industrial/SM_Beam_4m.glb`
- `modkit_industrial/SM_Support_Column_3m.glb`

**Service-area dressing**
- `modkit_industrial/SM_Pipe_2m.glb`
- `modkit_industrial/SM_Vent_Wall.glb`
- `modkit_industrial/SM_Floor_Hatch.glb`
- `modkit_industrial/SM_Railing_4m.glb`
- `modkit_industrial/SM_Debris_Scatter.glb`

**Not supplied:** train car, rail track, metro platform edge, ticket barriers and station-specific signage.

## Chapter 2 — Silent Hospital

**Generic architecture candidates only**
- `kenney_modular_buildings/building-block.glb`
- `kenney_modular_buildings/building-door.glb`
- `kenney_modular_buildings/building-door-window.glb`
- `kenney_modular_buildings/building-window.glb`
- `kenney_modular_buildings/building-window-wide.glb`

These pieces may support a small number of corridor/doorway silhouettes, but the Kenney set is a generic building kit, not a medical kit.

**Not supplied:** hospital bed, stretcher, wheelchair, IV stand, medical monitor, operating lamp, treatment cart and ward-specific furniture. Do not treat generic building pieces as a complete hospital art pass.

## Chapter 3 — Forgotten City

**Building silhouettes and exterior modules**
- `kenney_modular_buildings/building-sample-house-a.glb`
- `kenney_modular_buildings/building-sample-house-b.glb`
- `kenney_modular_buildings/building-sample-house-c.glb`
- `kenney_modular_buildings/building-sample-tower-a.glb`
- `kenney_modular_buildings/building-sample-tower-b.glb`
- `kenney_modular_buildings/building-sample-tower-c.glb`
- `kenney_modular_buildings/building-sample-tower-d.glb`

**Damaged street dressing**
- `modkit_industrial/SM_Wall_Damaged_4m.glb`
- `modkit_industrial/SM_Rubble_Pile.glb`
- `modkit_industrial/SM_Debris_Scatter.glb`
- `modkit_industrial/SM_Sign_Wall.glb`
- `modkit_industrial/SM_Crate_Broken.glb`
- `modkit_industrial/SM_Barrel_Dented.glb`
- `modkit_industrial/SM_Pallet.glb`

Use complete sample buildings primarily as distant or mid-distance silhouettes until their scale and modular reuse are checked. Do not add collision to every decorative fragment. Compare these with the already-acquired Mint abandoned factory/warehouse candidates before choosing a single building per visual role.

## Chapter 4 — Last Signal Project

**Research-facility shell**
- `modkit_industrial/SM_Wall_Reinforced_4m.glb`
- `modkit_industrial/SM_Wall_Damaged_4m.glb`
- `modkit_industrial/SM_Wall_Doorway_4m.glb`
- `modkit_industrial/SM_Floor_4m.glb`
- `modkit_industrial/SM_Ceiling_4m.glb`
- `modkit_industrial/SM_Beam_4m.glb`
- `modkit_industrial/SM_Support_Column_3m.glb`
- `modkit_industrial/SM_Doorframe.glb`
- `modkit_industrial/SM_Door_Panel.glb`

**Service/maintenance details**
- `modkit_industrial/SM_Pipe_2m.glb`
- `modkit_industrial/SM_Vent_Wall.glb`
- `modkit_industrial/SM_Floor_Hatch.glb`
- `modkit_industrial/SM_Stairs_4m.glb`
- `modkit_industrial/SM_Railing_4m.glb`

**Not supplied:** server racks, lab benches, specimen equipment, research instruments, control consoles and specialized medical-research props. Existing terminal interactions must remain intact while their visual shells are addressed separately.

## Chapter 5 — Truth / Memory Archive

No asset in this bundle is a clear match for the intended archive/memory-core identity. Generic walls and doors could be reused as hidden structural support, but the following are still required:

- archive shelving and filing systems;
- record storage cabinets and data terminals;
- memory-core chamber architecture;
- distinctive central-core/identity-projection set piece;
- controlled lighting fixtures and chapter-specific visual accents.

Do not fill this chapter with unrelated industrial warehouse props merely to increase asset count.

## Global integration requirements

Before any candidate becomes a live scene resource:

1. Check scale/orientation and inspect the model visually in Godot.
2. Check material paths; preserve the Kenney `Textures/colormap.png` relative dependency.
3. Create simple collision only where the player can physically interact with the structure.
4. Reuse shared meshes/materials and avoid excessive decorative shadow casters.
5. Keep chapter gameplay roots, navigation, player route, story items, puzzles and transitions unchanged.
6. Record exact scene path and node path only after a deliberate scene integration.
7. Do not run bug-finding tests until the user declares the game complete and asks to begin that phase.
8. Do not build an APK without separate explicit permission.

This manifest is not a claim that the listed assets are already placed in scenes or approved as final art.


## Isolated visual preview prepared

A non-gameplay comparison scene is now available at `res://scenes/asset_previews/asset_bundle_1_chapter_preview.tscn`.

It places a small curated sample of Kenney exterior modules and ModKit industrial props into two clearly labelled groups for Chapters 3 and 4. The preview is isolated from all live chapter scenes and has no gameplay collision. It is intended for visual inspection of scale, orientation, materials and overall suitability before any live scene integration.

The preview scene is not evidence that these assets have passed Godot import or visual review. No live chapter scene has been changed, and no bug-finding tests or APK builds were run.
