# Asset Bundle 1 — isolated visual preview

Scene: `res://scenes/asset_previews/asset_bundle_1_chapter_preview.tscn`

This is a non-gameplay preview scene for comparing a small, curated subset of the staged CC0 GLB candidates:
- Chapter 3: one Kenney house, one Kenney tower, damaged wall, rubble pile and debris scatter.
- Chapter 4: reinforced wall, broken crate and pipe.

The preview is intentionally isolated. It does not modify any of the five live chapter scenes, player routes, collisions, navigation, story pickups, enemy encounters, puzzles or transitions. It adds no gameplay collision and does not claim that any candidate is visually approved.

Open this scene in the Godot editor to inspect relative scale, orientation, materials and appearance. After visual review, only selected pieces should be integrated into live scenes with deliberately authored collision and placement. Do not run bug-finding tests until the user declares the game complete and requests that phase. No APK is built by this preview work.


## Five-chapter candidate board

Scene: `res://scenes/asset_previews/five_chapter_asset_candidate_board.tscn`

This separate isolated board extends the preview coverage across all five chapters:
- Chapter 1: ModKit metro/service structural candidates (wall, damaged wall, doorframe, pipe, vent, floor and ceiling).
- Chapter 2: explicitly marked as a dedicated hospital-art gap; no industrial props are presented as approved medical assets.
- Chapter 3: Kenney house/tower and ModKit rubble/debris candidates.
- Chapter 4: ModKit reinforced wall, broken crate and pipe candidates.
- Chapter 5: explicitly marked as a bespoke archive/core-art gap; the existing procedural memory-core scene is not replaced by generic industrial props.

The board is an isolated candidate arrangement only. It has no gameplay collision and does not change any live chapter scene. The scene text has not been opened or rendered in Godot, so scale, orientation, materials and scene compatibility remain unverified. Use the static technical review at `assets/ASSET_BUNDLE_1_STATIC_GLB_TECHNICAL_REVIEW.md` for source-space dimensions and duplicate findings.

## Asset Bundle 2 — chapter-specific candidates

Scene: `res://scenes/asset_previews/asset_bundle_2_candidate_board.tscn`

This isolated board references only the newly staged Bundle 2 GLBs:
- Chapter 1: metro track trough, platform vault, platform section and lamp run (all LOD1).
- Chapter 2: abandoned gurney, wheelchair, IV stand, instrument trolley and torn privacy screen (all LOD1).
- Chapter 4: a compact Server Room LOD2 diorama, shown only as a visual direction candidate.
- Chapter 5: evidence locker shelf.

The models are staged under `assets/models/candidates/asset_bundle_2/` and are not referenced by any live chapter scene. The board does not add gameplay collision or alter routes, story objects, enemy logic or transitions. It has not been opened or rendered in Godot; therefore scale, orientation, visual cohesion and actual scene compatibility are not verified. The LOD choices are source-published variants, not a measured Android performance guarantee.

## Asset Bundle 3 — all five chapters

Scene: `res://scenes/asset_previews/asset_bundle_3_all_five_chapters.tscn`

This isolated board references 13 new candidates across every chapter: Metro Train Car and sign frame (Chapter 1), Hospital Ward module (Chapter 2), abandoned fuel station, city bus, street lamp and sidewalk fence (Chapter 3), five research props (Chapter 4), and a very light distressed storage shelf (Chapter 5). The Bundle 2 Evidence Locker Shelf remains the stronger records prop for Chapter 5.

The files are staged under `assets/models/candidates/asset_bundle_3/`. The 12 tevy files passed exact published byte-count and SHA-256 checks; the Mint shelf passed exact publisher byte-count, CC0 license and GLB-header checks (no source SHA-256 is published). The board is not visually verified or imported in Godot, and none of these assets is referenced by a live chapter scene. No gameplay collision, route, story object, enemy logic or transition was changed.


## Asset Bundle 4 — metro interior and ICU bed bay

Scene: `res://scenes/asset_previews/asset_bundle_4_candidate_board.tscn`

This isolated board references the two newly acquired Bundle 4 GLBs:
- Chapter 1: Metro car interior section cutaway.
- Chapter 2: ICU bed bay with monitor arm and pumps.

Both files are staged under `assets/models/candidates/asset_bundle_4/`. The intake workflow verified download, GLB magic header and broad byte-size sanity bounds and recorded exact SHA-256 values. It did not perform a full GLB structural validation or Godot import. The board has not been opened or rendered in Godot; scale, orientation, materials, route clearance and visual fit remain unverified. Neither model is referenced by a live chapter scene and no gameplay collision was added.
