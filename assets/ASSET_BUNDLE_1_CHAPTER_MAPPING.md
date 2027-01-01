# Asset Bundle 1 — Five-Chapter Candidate Mapping

Date: 1 January 2027  
Related reviews: [ASSET_BUNDLE_1_REVIEW.md](ASSET_BUNDLE_1_REVIEW.md), [ASSET_BUNDLE_1_STATIC_GLB_TECHNICAL_REVIEW.md](ASSET_BUNDLE_1_STATIC_GLB_TECHNICAL_REVIEW.md), and [ALL_FIVE_CHAPTERS_ENVIRONMENT_ASSET_REVIEW.md](ALL_FIVE_CHAPTERS_ENVIRONMENT_ASSET_REVIEW.md). Isolated preview board: [five_chapter_asset_candidate_board.tscn](../scenes/asset_previews/five_chapter_asset_candidate_board.tscn).

This mapping compares the newly inspected CC0 asset families against the current five chapter scene profiles. Candidate GLBs have been staged in an isolated folder; none is yet referenced by a live chapter scene.

## Chapter-by-chapter mapping

| Chapter | Existing environment direction | Bundle candidates | Decision |
|---|---|---|---|
| 1 — Awakening / Metro | Enclosed metro corridor, service areas, damp surfaces and emergency infrastructure | ModKit walls, floor/ceiling modules, support columns, doorframes, hatch, stairs, railing, pipes, vents, crates and debris | **Shortlist selectively.** Structural modules can help break up the current procedural corridor, but the pack has no metro-specific platform, track, train or station signage set. Keep the existing metro layout and gameplay routes intact. |
| 2 — Silent Hospital | Enclosed hospital corridors, patient/treatment rooms and quiet clinical spaces | Generic Kenney modular walls/doors/windows; limited ModKit structural pieces and props | **Partial fit only.** No clearly identifiable medical bed, trolley, monitor, operating equipment or hospital-specific furniture was found in the inspected bundle. Do not dress the hospital entirely with industrial crates and warehouse pieces; a dedicated medical prop set remains required. |
| 3 — Forgotten City | Open ruined city, streets, damaged building facades, rubble and roadside dressing | Kenney modular building GLBs; ModKit damaged/reinforced walls, roof modules, rubble pile, debris scatter, crates and barrels; previously acquired Mint abandoned-building candidates already in the repository | **Strongest environment fit.** Prioritize exterior building/facade modules and damaged/rubble pieces. Use distant building silhouettes separately from close-up playable geometry; keep collision simple and avoid excessive repeated modular patterns. |
| 4 — Last Signal Project | Underground research facility, reinforced corridors, bulkheads, equipment spaces and access control | ModKit reinforced/damaged walls, beams, columns, floor/ceiling, hatch, stairs, railing, doorframe, pipes, vents and sign | **Strong fit for structure, incomplete for lab dressing.** The kit can support corridor and service-room architecture, but it does not supply a complete scientific lab, server racks, medical research equipment or control-room consoles. Existing in-game terminals remain functional objects until a dedicated visual kit is selected. |
| 5 — Truth / Memory Archive | Dark archive/memory-core environment with identity records, controlled lighting and a central core | Generic modular walls, doors and windows; limited industrial structural pieces | **Weak fit.** The bundle has no clearly identifiable archive shelving, filing cabinets, memory-vault architecture or bespoke central-core set piece. Retain the current chapter concept and acquire/design a dedicated archive set rather than filling it with unrelated warehouse props. |

## Shared asset-family decisions

### ModKit industrial set — staged candidate library

The 38 GLB pieces are staged under `assets/models/candidates/asset_bundle_1/modkit_industrial/`, with their source README and CC0 1.0 license. Prefer this single GLB set; do not copy the second duplicate pack. The two differing duplicate variants (`SM_Barrel_Dented.glb` and `SM_Pallet.glb`) remain a deliberate review item if a later visual comparison is needed.

Recommended first-pass subset:
- Structural: `SM_Wall_Straight_4m`, `SM_Wall_Corner_4m`, `SM_Wall_Damaged_4m`, `SM_Wall_Reinforced_4m`, `SM_Wall_Doorway_4m`, `SM_Wall_Window_4m`, `SM_Floor_4m`, `SM_Ceiling_4m`, `SM_Pillar_3m`, `SM_Support_Column_3m`, `SM_Beam_4m`.
- Access and circulation: `SM_Doorframe`, `SM_Door_Panel`, `SM_Floor_Hatch`, `SM_Stairs_4m`, `SM_Railing_4m`.
- Dressing: `SM_Pipe_2m`, `SM_Vent_Wall`, `SM_Sign_Wall`, `SM_Rubble_Pile`, `SM_Debris_Scatter`, `SM_Crate_Broken`, `SM_Crate_Large`, `SM_Crate_Small`, `SM_Barrel`, `SM_Barrel_Dented`, `SM_Barrel_Open`, `SM_Pallet`.

### Kenney modular buildings — staged exterior candidate library

The 108 GLB files are staged under `assets/models/candidates/asset_bundle_1/kenney_modular_buildings/`, with their CC0 license and relative `Textures/colormap.png` dependency. They are most useful for Chapter 3; only selected door/window/wall pieces should be considered for Chapters 1, 2 and 4. Do not import the 108 OBJ/MTL and 111 FBX alternatives into the Godot runtime project as well.

### Base character GLBs — keep separate from final character work

The male/female GLBs are skinned but have no embedded animation tracks. They may help assess the skeleton/mesh pipeline, but they are not final designs for Parham, Sara, Younes, Arman or the Masked Man. They are also not enemy or boss replacements.

### Unclear-license content — hold

- The nested 52-file Blender character archive remains on hold until its exact source and license scope are proven.
- The three PBR texture families remain on hold until source/license mapping is confirmed.
- Do not use the preview renders as runtime textures.

## Gaps this bundle does not close

1. Final story-character models with approved visual identities.
2. Final infected, Sentinel and boss models with suitable rigs and authored animation clips.
3. Hospital-specific medical equipment and furniture.
4. Research-lab consoles, server/equipment props and science-specific set dressing.
5. Archive shelves, filing systems and bespoke memory-core architecture.
6. Final material selection and mobile texture budget.
7. Godot import, collision, scale, scene-use and Android performance verification.

## Next implementation order

1. **Completed:** stage the license-cleared industrial ModKit GLBs and Kenney GLB modules in an isolated candidate folder with their license files and source record. No live scene was changed.
2. **Completed:** inspect selected GLB metadata and source-space dimensions; the original archive contained 36 byte-identical duplicate pairs between its two ModKit folders, and the repository-wide comparison found no exact-content match between the 146 staged candidates and the 31 non-candidate GLB paths. Three older duplicate pairs already exist between root-level building files and their canonical `assets/models/industrial/` copies; they were documented but not deleted. See the repository-wide comparison in `ASSET_BUNDLE_1_STATIC_GLB_TECHNICAL_REVIEW.md`.
3. **Completed:** add a five-chapter isolated candidate board and document the per-chapter shortlist/gaps. The board is not a visual approval.
4. Do not run bug-finding tests until the user declares the game content complete and asks to begin that phase. Automatic Godot test runs have been paused; the validation workflow is retained only as a manual gate.
5. Replace or supplement procedural chapter geometry incrementally, preserving player routes, collision, gameplay roots, story pickups and existing chapter transitions.

No APK build or APK-producing workflow is authorized by this mapping.
