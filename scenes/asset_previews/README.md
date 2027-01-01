# Asset Bundle 1 — isolated visual preview

Scene: `res://scenes/asset_previews/asset_bundle_1_chapter_preview.tscn`

This is a non-gameplay preview scene for comparing a small, curated subset of the staged CC0 GLB candidates:
- Chapter 3: one Kenney house, one Kenney tower, damaged wall, rubble pile and debris scatter.
- Chapter 4: reinforced wall, broken crate and pipe.

The preview is intentionally isolated. It does not modify any of the five live chapter scenes, player routes, collisions, navigation, story pickups, enemy encounters, puzzles or transitions. It adds no gameplay collision and does not claim that any candidate is visually approved.

Open this scene in the Godot editor to inspect relative scale, orientation, materials and appearance. After visual review, only selected pieces should be integrated into live scenes with deliberately authored collision and placement. Do not run bug-finding tests until the user declares the game complete and requests that phase. No APK is built by this preview work.
