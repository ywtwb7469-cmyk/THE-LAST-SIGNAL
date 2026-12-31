# Acquired Asset Intake Review

Date: 31 December 2026
Status: source-file inspection completed for the two uploads currently available in the working session. No asset in this report is marked integrated into a Godot scene.

## 1. Industrial Metal Warehouse

Source file: `industrial-metal-warehouse.glb`

- File size: 2,486,944 bytes (about 2.37 MiB)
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

## 2. Gobkit Free Monster Pack

Source file: `gobkit-free-pack.zip`

- ZIP integrity test passed.
- Contains eight GLB files: `minion-a01/a02`, `minion-b01/b02`, `minion-c01/c02`, `minion-d01/d02`.
- Includes `README.txt` and `LICENSE.txt`.
- The included license text identifies the pack as CC0 1.0 and permits copying, modification and commercial use without attribution.
- Each GLB parses as glTF 2.0 and contains 4 meshes, 10 nodes, 4 skin objects, 1 material, 1 texture and 1 animation object.
- Each model has 219 position vertices and 240 triangles.
- The single animation object is named `movement`, has 12 channels and spans about 3.708 seconds. The README describes Idle, Attack and Dead as consecutive frame ranges (0–29, 30–59 and 60–89 at 24 FPS), not as three separately named animation objects.

Decision: useful as a lightweight non-human enemy animation/import pipeline candidate. The low-poly minion appearance is not an approved replacement for named human characters or the game's final enemy art. The animation timeline must be split or sampled into usable clips in Godot (or an offline asset-prep step) before gameplay wiring.

## 3. Other previously submitted environment files

The earlier conversation records receipt of `abandoned-factory-building.glb` and `abandoned-warehouse-building.glb`. Their binary contents are not present in the current working directory, so this intake pass cannot independently re-open, hash, or re-validate them. Their earlier review notes are not a substitute for the actual files during import.

## 4. Integration gates still open

- No source binary has been committed to the repository.
- No Godot import test has been run for these newly received binaries.
- No scene has been changed to reference these models.
- No collision, scale, material, animation retargeting or Android performance validation has been completed.
- The existing project scenes and gameplay roots must remain unchanged until an isolated import test succeeds.

## 5. Transfer limitation

The available GitHub write route can commit UTF-8 text files, but no verified binary transfer route is currently available through the connected repository tools. Therefore this report is documentation only; it does not claim that the GLB or ZIP assets were uploaded to GitHub or integrated into the game.
