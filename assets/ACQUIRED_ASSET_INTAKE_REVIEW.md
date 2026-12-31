# Acquired Asset Intake Review

Date: 31 December 2026
Status: all four source uploads were directly inspected in this session. The three standalone GLB files pass basic container/JSON validation, and the Gobkit ZIP passes its integrity test. No asset is marked integrated into a Godot scene.

## 1. Abandoned Factory Building

Source file: `abandoned-factory-building (2).glb`

- File size: 3,980,196 bytes (about 3.80 MiB)
- SHA-256: `6ce70a067c40c13d2ded26fe7b29f65af70b20b94953a6d0f262f1283d80a49d`
- Container: glTF 2.0 binary (GLB)
- Declared GLB length matches actual file length
- JSON chunk parses successfully
- Meshes: 1
- Nodes: 1
- Materials: 1
- Textures: 3
- Skins: 0
- Animations: 0

Decision: static environment candidate. Visual suitability, scale, material response, collision and chapter placement still require review.

## 2. Abandoned Warehouse Building

Source file: `abandoned-warehouse-building.glb`

- File size: 2,930,660 bytes (about 2.79 MiB)
- SHA-256: `af69cd413b10e1a79c7de7e634545bf8bd560215366004a09c6ba824b370ad87`
- Container: glTF 2.0 binary (GLB)
- Declared GLB length matches actual file length
- JSON chunk parses successfully
- Meshes: 1
- Nodes: 1
- Materials: 1
- Textures: 3
- Skins: 0
- Animations: 0

Decision: static environment candidate. Visual suitability, scale, material response, collision and chapter placement still require review.

## 3. Industrial Metal Warehouse

Source file: `industrial-metal-warehouse.glb`

- File size: 2,486,944 bytes (about 2.37 MiB)
- SHA-256: `0a0570a5310c02b26bf926d7d904e1241e2fa9dee645770ddacdca178e6960f4`
- Container: glTF 2.0 binary (GLB)
- Declared GLB length matches actual file length
- JSON chunk parses successfully
- Meshes: 1
- Nodes: 1
- Materials: 1
- Textures: 3
- Skins: 0
- Animations: 0

Decision: static environment/set-dressing candidate only. Before use, inspect its appearance, scale, material response, collision requirements and fit for Chapter 4. It is not a modular research-lab interior and does not complete the Chapter 4 environment.

## 4. Gobkit Free Monster Pack

Source file: `gobkit-free-pack.zip`

- File size: 1,153,803 bytes (about 1.10 MiB)
- SHA-256: `d17fdb251e562265c5416ea5fab317b688d993fa00b0bdd5b354706ff66cc30c`
- ZIP integrity test passed.
- Contains eight GLB files: `minion-a01/a02`, `minion-b01/b02`, `minion-c01/c02`, `minion-d01/d02`.
- Includes `README.txt` and `LICENSE.txt`.
- The included license text identifies the pack as CC0 1.0 and permits copying, modification and commercial use without attribution.
- Each GLB parses as glTF 2.0 and contains 4 meshes, 10 nodes, 4 skin objects, 1 material, 1 texture and 1 animation object.
- Each model has 219 position vertices and 240 triangles.
- The single animation object is named `movement`, has 12 channels and spans about 3.708 seconds. The README describes Idle, Attack and Dead as consecutive frame ranges (0–29, 30–59 and 60–89 at 24 FPS), not as three separately named animation objects.

Decision: useful as a lightweight non-human enemy animation/import pipeline candidate. The low-poly minion appearance is not an approved replacement for named human characters or the game's final enemy art. The animation timeline must be split or sampled into usable clips in Godot (or an offline asset-prep step) before gameplay wiring.

## 5. Integration gates still open

- All four uploaded files passed the basic checks described above.
- No source binary has been committed to the repository.
- No Godot import test has been run for these newly received binaries.
- No scene has been changed to reference these models.
- No collision, scale, material, animation retargeting or Android performance validation has been completed.
- The three building GLBs are static meshes; the Gobkit pack is the only one of these four uploads containing rig/animation data.
- The standalone building GLB files do not themselves establish their license terms. Verify the source/license records before redistributing them in the game repository.
- The existing project scenes and gameplay roots must remain unchanged until an isolated import test succeeds.

## 6. Transfer limitation

The available GitHub write route can commit UTF-8 text files, but no verified binary transfer route is currently available through the connected repository tools. Therefore this report is documentation only; it does not claim that the GLB or ZIP assets were uploaded to GitHub or integrated into the game.


## 7. Source and license verification

The source pages were checked on 31 December 2026:

- Abandoned Factory Building: https://mint.gg/free-3d-models/abandoned-factory-building — the page identifies this model as CC0 1.0 Universal and states that commercial use, modification and redistribution are permitted without attribution.
- Abandoned Warehouse Building: https://mint.gg/free-3d-models/abandoned-warehouse-building — the page identifies this model as CC0 1.0 Universal and states that commercial use, modification and redistribution are permitted without attribution.
- Industrial Metal Warehouse: https://mint.gg/free-3d-models/industrial-metal-warehouse — the page identifies this model as CC0 1.0 Universal and states that commercial use, modification and redistribution are permitted without attribution.
- Gobkit Free Minions: https://gobkit.itch.io/gobkit-free-minions — the source page identifies the pack as CC0 1.0; the included ZIP also contains a LICENSE.txt with CC0 terms.

This verifies the published source-page license statements for these exact asset names. Keep the source URLs and the original included Gobkit license file with the project records. This license check does not change the integration status: the binaries are still not committed or imported into Godot, and their visual/technical suitability remains unapproved.


## Repository upload confirmation (31 Dec 2026)

The four files listed in this review are now present in `assets/models/industrial/` on the `main` branch. Their upload was committed in GitHub commit `83928f9a326a5bfefe64c7f4a7885265dfe04b89` ("Add files via upload"). GitHub reports these exact file sizes:

- `abandoned-factory-building (2).glb` — 3,980,196 bytes.
- `abandoned-warehouse-building.glb` — 2,930,660 bytes.
- `industrial-metal-warehouse.glb` — 2,486,944 bytes.
- `gobkit-free-pack.zip` — 1,153,803 bytes.

This supersedes earlier statements in this report and the acquisition plan that these binaries were not yet committed. The ZIP remains an archive, not an imported Godot resource. The three building GLBs remain static environment candidates. No chapter scene references them yet; no collision, scale, material, animation, or Android performance validation is claimed. Before using the building files in a distributed game, retain the individual source-page license evidence alongside the project provenance record. Gobkit's included license is CC0 1.0 as verified in the archive intake.


## Headless import log review — 31 Dec 2026

The workflow run `53005926813` completed both jobs with a green GitHub Actions conclusion, and its artifact `the-last-signal-test-reports` was downloaded and inspected. Important correction: the green job conclusion does **not** establish a clean Godot import/startup. The captured `godot-import.log` and runtime/chapter logs contain GDScript parse/compile errors and runtime errors. The Godot process returned a successful exit status despite these logged errors, so the existing workflow's success signal was too permissive.

Confirmed examples in the artifact:
- `scripts/core/game_director.gd:77` — inferred type error for `result`.
- `scripts/core/save_manager.gd:138` — mixed tab/space indentation.
- `scripts/systems/ending_manager.gd:62` — inferred type error for `title`.
- `scripts/player.gd:105` and `:207` — inferred type errors for `origin` and `latest_slot`.
- `scripts/ui/game_hud.gd:37` and `scripts/ai/boss_controller.gd:236` — mixed indentation.
- `scenes/enemies/boss_basic.tscn:67` — parse error: unknown `ext_resource` tag.
- `scripts/ai/sara_companion.gd:16` — duplicate inherited member `_footstep_timer`.
- `scripts/world/procedural_character_animation.gd` — runtime child reparent/add-child errors while scene trees are being set up.

The import log does show that the three new building GLBs and eight extracted Gobkit GLBs were discovered by Godot's filesystem scan. That is not equivalent to successful resource import or valid in-scene use. Their scale, materials, collision, visual suitability, and Android performance remain unverified.

**Decision:** do not attach these candidate models to chapter scenes yet. First fix the existing script/scene parse errors and make CI fail when Godot logs `SCRIPT ERROR:` or `ERROR:` even if its process exit code is zero. Then rerun the necessary headless validation once. No APK was built.
