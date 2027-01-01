# Asset Bundle 1 — Five-Chapter Candidate Mapping

Date: 1 January 2027  
Related reviews: [ASSET_BUNDLE_1_REVIEW.md](ASSET_BUNDLE_1_REVIEW.md), [ASSET_BUNDLE_1_STATIC_GLB_TECHNICAL_REVIEW.md](ASSET_BUNDLE_1_STATIC_GLB_TECHNICAL_REVIEW.md), [ALL_FIVE_CHAPTERS_ENVIRONMENT_ASSET_REVIEW.md](ALL_FIVE_CHAPTERS_ENVIRONMENT_ASSET_REVIEW.md), and [ASSET_BUNDLE_2_INTAKE_REVIEW.md](ASSET_BUNDLE_2_INTAKE_REVIEW.md). Isolated preview boards: [Bundle 1 five-chapter board](../scenes/asset_previews/five_chapter_asset_candidate_board.tscn) and [Bundle 2 chapter-specific board](../scenes/asset_previews/asset_bundle_2_candidate_board.tscn).

This mapping compares the newly inspected CC0 asset families against the current five chapter scene profiles. Candidate GLBs have been staged in an isolated folder; none is yet referenced by a live chapter scene.

## Chapter-by-chapter mapping

| Chapter | Existing environment direction | Bundle candidates | Decision |
|---|---|---|---|
| 1 — Awakening / Metro | Enclosed metro corridor, service areas, damp surfaces and emergency infrastructure | Bundle 1 ModKit structural candidates plus Bundle 2 CC0 metro track trough, platform vault, platform section and lamp run (LOD1) | **Better asset coverage, still candidate-only.** Bundle 2 now supplies metro-specific track/platform forms. Check dimensions, module joins, tile style and existing corridor routes before integration; no train car has been staged. |
| 2 — Silent Hospital | Enclosed hospital corridors, patient/treatment rooms and quiet clinical spaces | Bundle 2 CC0 LOD1 abandoned gurney, wheelchair, IV stand, instrument trolley and torn privacy screen; existing procedural medical carts/monitors remain in place | **Dedicated medical props now staged.** Compare against existing carts and room layout to avoid duplicates. Beds and detailed monitor equipment remain a gap; do not treat these five props as a complete hospital kit. |
| 3 — Forgotten City | Open ruined city, streets, damaged building facades, rubble and roadside dressing | Kenney modular building GLBs; ModKit damaged/reinforced walls, roof modules, rubble pile, debris scatter, crates and barrels; previously acquired Mint abandoned-building candidates already in the repository | **Strongest environment fit.** Prioritize exterior building/facade modules and damaged/rubble pieces. Use distant building silhouettes separately from close-up playable geometry; keep collision simple and avoid excessive repeated modular patterns. |
| 4 — Last Signal Project | Underground research facility, reinforced corridors, bulkheads, equipment spaces and access control | Bundle 1 ModKit reinforced structures; Bundle 2 CC0 Server Room LOD2 diorama as a separate visual comparison candidate | **Structural and reference coverage improved.** The Server Room is a complete diorama, not a modular rack replacement. Check camera occlusion, scale and room footprint; current six procedural rack placeholders and functional terminals remain unchanged. |
| 5 — Truth / Memory Archive | Dark archive/memory-core environment with identity records, controlled lighting and a central core | Bundle 2 CC0 Evidence Locker Shelf candidate; existing procedural memory-core platform, pillars, pylons, rings and monoliths remain | **Records-storage gap partly addressed.** The shelf adds an evidence/records prop, not bespoke archive architecture. Keep the current central core identity and continue custom refinement. |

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


## Bundle 2 acquisition status

The second candidate set is now downloaded and staged under `assets/models/candidates/asset_bundle_2/`. It contains 11 GLBs: four metro modules, five hospital props, one server-room diorama and one evidence shelf. The ten tevy files passed exact published byte-count and SHA-256 checks; the Grab3D evidence shelf passed publisher-manifest size/license checks and GLB-header validation. Full per-file details are in [ASSET_BUNDLE_2_INTAKE_REVIEW.md](ASSET_BUNDLE_2_INTAKE_REVIEW.md). A separate preview scene is authored at [asset_bundle_2_candidate_board.tscn](../scenes/asset_previews/asset_bundle_2_candidate_board.tscn), but it has not been opened or rendered in Godot.

The Bundle 2 files remain isolated. No live chapter scene, gameplay script, collision, player route or story sequence has been modified. Do not interpret download/integrity verification as visual approval, Godot import validation or Android performance validation.
