# Asset Bundle 1 — Structural Review

Date: 1 January 2027  
Source release: [THE LAST SIGNAL - Asset Bundle 1](https://github.com/ywtwb7469-cmyk/THE-LAST-SIGNAL/releases/tag/asset-bundle-1)  
Archive: `THE_LAST_SIGNAL_ASSETS.zip`  
Release SHA-256: `0c87d8fe9f3e0bb9800220d9e6845f7559b8ea10115b5b357607fcb4a1e4bd36`

## 1. Intake verification

The manual GitHub Actions workflow `Asset Bundle 1 - Extract and Inventory` completed successfully (run ID `53119395742`).

- Release archive downloaded by the GitHub runner.
- SHA-256 matched the published Release digest.
- ZIP integrity check passed.
- Archive extracted in the runner.
- Manifest artifact `asset-bundle-1-inspection` was uploaded and retrieved for this review.
- Manifest contains **1,001 file entries**.

This was an archive intake and static inventory operation, not a Godot import test, scene test, gameplay test, bug-finding cycle, or APK build.

## 2. File-type inventory

| File type | Count |
|---|---:|
| GLB | 187 |
| FBX | 263 |
| PNG | 226 |
| OBJ | 108 |
| MTL | 108 |
| JPG | 23 |
| Python scripts | 22 |
| EXR | 6 |
| Blend | 9 |
| Other formats and documentation | 49 |
| **Total** | **1,001** |

The 49 remaining entries include project/source documents, engine-specific material files, previews, URLs, and one nested ZIP. Counts are based on file extensions in the generated manifest.

## 3. Identified asset families

### A. Modular industrial building and prop kit — CC0

The archive contains a ModKit pack with a README and CC0 1.0 license. It documents 38 modular meshes: wall variants, floor/ceiling, pillars, stairs, roof pieces, doorframe, hatch, railing, beams, crates, barrels, pallet, pipe, vent, sign, rubble and debris.

- GLB exports: 38 in `Exports/GLTF/`.
- A second copy of the pack is present under `asset-pack-ue-threejs-blender-unity-1.2/`.
- The two copies have 38 matching GLB filenames: 36 are byte-identical; `SM_Barrel_Dented.glb` and `SM_Pallet.glb` differ and must not be collapsed without comparing their geometry.
- The pack README reports approximately 40.6k triangles across its 38 meshes and states the meshes are authored in metres.
- The included README says GLB is suitable for Godot. This is a useful candidate for industrial interiors, corridors, storage rooms, damaged structures and environmental dressing.

**Assessment:** strong candidate for Section 3, subject to Godot-side import settings, scale/orientation, collision setup, scene composition and mobile performance review. No scene integration has been performed yet.

### B. Modular buildings pack — Kenney CC0

The archive includes `License.txt` identifying “Modular Buildings (2.1)” by Kenney and CC0 1.0. The associated model folders contain:

- 108 GLB files in `Models/GLB format/` (plus a colormap image).
- 108 OBJ files and 108 matching MTL files.
- 111 FBX files.

The set includes modular building blocks, façades, windows, doors, roof parts and sample buildings/towers.

**Assessment:** useful mainly for exterior settlement, town, street and building silhouettes. GLB is the preferred first candidate for Godot; OBJ/MTL and FBX are alternate source formats and should not all be imported redundantly.

### C. Universal Base Characters — Quaternius CC0, limited documented variant

`License_Standard.txt` identifies the standard free Universal Base Characters Kit by Quaternius as CC0 1.0 and explicitly describes the standard version as base male/female models without the additional muscular/facial shape keys or hairstyles.

- `Exports/Godot - UE/Female.glb`
- `Exports/Godot - UE/Male.glb`

Both GLBs contain a skin/skeleton and five meshes, but neither contains animation tracks.

**Assessment:** possible starting point for human character blocking and rig evaluation, not a finished character solution. Final suitability for Parham, NPCs or enemies requires visual direction, proportions, materials, rig inspection and animation authoring. Do not mark as final character assets.

### D. Additional character Blender archive — provenance gate

The nested `0.zip` contains 52 Blender files, including character variants such as soldiers, workers, doctors, zombies, civilians and fantasy characters. The available top-level `License_Standard.txt` does not clearly establish that every one of these 52 files belongs to the documented standard male/female kit.

**Assessment:** hold this archive out of production integration until its exact source page and license scope are confirmed. Do not infer that the Quaternius standard-kit license automatically covers all 52 files.

### E. PBR texture families — provenance gate

The root of the archive contains three apparent 2K material families:

- `Concrete044D`
- `Concrete049`
- `Ground107`

Each family includes color, normal, roughness and related maps, plus some Blender/material interchange files. These could complement the existing project surfaces, but the archive's top-level documentation does not clearly map a source and license to each texture family.

**Assessment:** keep as candidates; verify original source and license before copying into the project. Compare against the existing concrete/asphalt/painted-metal textures to avoid duplication. For Android, prefer only the necessary maps and suitable resolution after the visual direction is settled.

## 4. GLB structure scan

A read-only parse of the GLB headers and JSON chunks found:

- 185 GLBs with static meshes and no embedded animation tracks.
- 2 GLBs with skins/skeletons and no embedded animation tracks (the male/female base characters).
- No GLB in this bundle was found to contain an animation track.

This is a structural file inspection only. It does not prove that every model imports correctly in Godot, that materials render as intended, or that meshes have suitable collision and mobile performance.

## 5. Recommended selection order for Section 3

1. **Industrial environment kit:** shortlist damaged/straight/corner/window/doorway walls, floors, ceilings, stairs, roof pieces, beams, columns, hatch and structural supports.
2. **Industrial dressing:** shortlist crates, barrels, pallet, pipes, vents, signs, rubble and debris.
3. **Exterior building kit:** shortlist only the GLB modules and sample building parts that match the relevant chapter environments.
4. **Character base models:** evaluate the two documented rigged GLBs only as a base for later final character work; the current bundle does not supply their animation clips.
5. **Textures:** verify provenance and compare to the existing project PBR library before selecting a small mobile-appropriate subset.
6. **Unclear-license Blender archive:** do not integrate until its exact license is confirmed.

## 6. Integration and preservation gates

- Keep the original Release and its source archive unchanged.
- Do not copy every format of the same pack into the Godot project.
- Do not import both byte-identical ModKit copies.
- Preserve the two non-identical ModKit GLB variants until their differences are intentionally resolved.
- Do not import Blender source files, previews, documentation, scripts or engine-specific interchange files into the runtime project unless there is a specific development need.
- Stage selected files in isolated project asset folders; do not overwrite existing scenes or assets.
- Record source, license, selected file path, target chapter, import settings and integration status for every accepted asset.
- Do not run bug-finding tests until the user declares the game complete and asks to begin that phase.
- Do not build an APK or start an APK-producing workflow without separate explicit permission.

## 7. Current conclusion

The archive contains useful environment assets, especially a 38-piece industrial kit and a sizeable modular building set. It also contains two rigged but unanimated base human models. The bundle does **not** by itself complete the final character, enemy, boss or animation requirements. Some character and texture families still have unresolved provenance/license scope.

The next safe production step is to map the shortlisted assets to the five chapter environment needs, then stage only the selected, license-cleared GLB files for controlled Godot integration. No runtime tests are required to complete this documentation and selection work.
