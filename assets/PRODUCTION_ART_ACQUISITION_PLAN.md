# Production Art Acquisition and Integration Plan

Status: acquisition specification prepared; no third-party production model is claimed to be integrated by this document.

## Visual direction and acceptance rules

The project targets a dark, cinematic survival-horror presentation with restrained blue-grey lighting and red signal accents. Existing primitive actor meshes and procedural room dressing remain functional prototypes until replacements pass the checks below.

Only import an asset when its individual source page confirms a license that permits modification and inclusion in a game. Prefer CC0. Keep the original license file, source URL, author, asset name, and a local provenance entry beside each imported pack. Do not assume every pack from one publisher has the same license.

Preferred interchange format: glTF 2.0 / GLB. Keep materials and textures embedded where practical. Do not import a pack's entire catalogue; select only the meshes actually used by the five chapters.

## Approved source shortlist for evaluation

These are source libraries to evaluate, not assets already integrated:

- Quaternius: https://quaternius.com/ — modular environments and character/animation packs. Verify the license on each individual pack page; do not assume all packs share one license.
- Poly Haven: https://polyhaven.com/ — realistic props, materials and environment lighting assets; its published asset library is CC0.
- ambientCG: https://ambientcg.com/ — PBR surface materials and environment maps; verify the asset's CC0 record when importing.
- Kenney: https://kenney.nl/assets — consistent modular props and environment kits; verify the individual asset page and style fit.

## Character replacement matrix

| Actor | Required replacement | Integration target |
|---|---|---|
| Parham | Distinct human protagonist model, humanoid rig, neutral/rest pose, walk/run/stealth clips | Player scene; preserve gameplay collision and camera nodes |
| Sara | Distinct companion model and compatible rig | Companion scene; preserve companion AI root |
| Younes and Arman | Separate story-NPC appearances with compatible rigs | Story NPC scene variants |
| Masked Man | Distinct masked antagonist model and compatible rig | Story antagonist scene |
| Standard infected | Reusable enemy model family with readable silhouette variants | Basic enemy scene |
| Security Sentinel | Mechanical/synthetic enemy model, not a humanoid placeholder | Sentinel enemy scene |
| Watcher and chapter bosses | Individually authored silhouettes and animation sets | Boss scenes; preserve existing combat/AI roots |

A generic low-poly pack character is not automatically an acceptable final replacement for a named story character. Match the approved character identity and silhouette before replacing scene resources.

## Environment replacement matrix

- Chapter 1 — metro: modular platform, tunnel, service-room, signage, rail and station-dressing pieces.
- Chapter 2 — hospital: modular corridors, patient rooms, treatment spaces, medical storage and institutional furniture.
- Chapter 3 — ruined city: building facade sections, road/sidewalk pieces, street furniture, rubble and damaged urban props.
- Chapter 4 — underground research: modular industrial/scientific corridors, lab furniture, server/equipment props and reinforced doors.
- Chapter 5 — memory archive: modular archive shelving, data-vault structures, controlled lighting fixtures and abstract memory-core set pieces.

Replace room-by-room, retaining the current navigation/collision layout until each imported kit has passed scene and resource audits.

## Android performance and import gates

1. Prefer GLB and 1K textures; use 2K only for a few close-up hero assets where necessary.
2. Remove unused meshes, materials, animation tracks and texture maps before committing.
3. Use mesh LODs where available; avoid unnecessary transparent materials and real-time shadow casters on decorative props.
4. Keep collision meshes simple and separate from render meshes.
5. Reuse materials and meshes; avoid duplicating large textures per actor instance.
6. Confirm every referenced file exists and imports in the project's pinned Godot version before replacing a live scene.
7. Run the existing non-APK headless import/startup and chapter-scene audit only after source/resource changes. Do not rerun an already-passing run for documentation-only changes.
8. Final Android device visual/performance review remains reserved for the project's final testing phase.

## Water reflection decision

The project currently targets Godot 4.4 with GL Compatibility. Do not silently change the engine version or renderer to obtain reflection support. First preserve the current wave, Fresnel and direct-light specular treatment. A ReflectionProbe-based path may be evaluated only after a deliberate engine-version compatibility review and a separate rendering/performance check. Do not label screen-space tint or specular highlights as true environment reflections.

## Current limitation

The repository connector can update text source files, but it does not provide a verified binary asset upload/download path for importing and committing large GLB packs in this step. Therefore this plan records vetted acquisition criteria and integration targets; it does not claim that final character models, final room kits, rigged animation clips, or true water reflections have been completed. Those items remain open until the actual source assets and compatible project files are integrated and validated.
