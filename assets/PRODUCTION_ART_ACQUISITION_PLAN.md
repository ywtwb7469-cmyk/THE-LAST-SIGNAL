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


## Individually checked free candidates (31 Dec 2026)

The following pages were checked for an explicit free download and a stated license. These are acquisition candidates, not imported or approved final art.

| Candidate | Verified page details | Potential use | Restrictions / next gate |
|---|---|---|---|
| Vinish.Dev — Base Bodies | 12 rigged GLB humans; 65-bone humanoid skeleton; Idle/Walk/Run/Wave clips; 3.0–3.4 MB each; CC BY 4.0; no login | Temporary rig/retarget validation for Parham and human NPC pipeline | About 94k triangles per character is heavy for Android; generic base-layer appearance is not final character art. Optimize and add suitable clothing/identity before any production use. Add the required credit: "Base Bodies" by vinish.dev (https://vinish.dev/free-3d-models/), CC BY 4.0. |
| Mint — Abandoned Factory Building | GLB 4 MB; 19,264 triangles; page states CC0 and no attribution | Chapter 3 ruined-city silhouette / distant set dressing candidate | Static building asset; inspect geometry, materials, scale, collision and visual match before scene integration. |
| Mint — Industrial Metal Warehouse | GLB 2.5 MB; page states CC0 and no attribution | Chapter 4 exterior shell / industrial set dressing candidate | Static asset; not a complete modular research-lab interior. |
| Mint — Abandoned Warehouse Building | GLB 2.9 MB; page states CC0 and no attribution | Chapter 3 or 4 background structure candidate | Static asset; inspect before use. |
| Mint — Free CC0 human models | Static GLB models, around 1.3–1.5 MB on the listed examples | Reference meshes only if a rigging test is needed | Not pre-rigged; do not replace animated actors with these without a rigging/animation pipeline. |

Source pages:
- https://vinish.dev/free-3d-models/base-bodies
- https://mint.gg/free-3d-models/abandoned-factory-building
- https://mint.gg/free-3d-warehouse-models
- https://mint.gg/free-3d-human-models

## Integration decision

1. Do not replace Parham, Sara, Younes, Arman, Masked Man, infected, Sentinel or bosses with a generic model solely because it is free.
2. First use a compatible free rig only to validate skeleton import and animation retargeting in an isolated test scene. Keep existing gameplay roots, collision shapes, AI and camera nodes unchanged.
3. For Android, run polygon/material/texture optimization before committing any model. The Vinish base bodies' published triangle count is too high to accept unchanged as a default mobile character.
4. Use static factory/warehouse models only as optional background/set-dressing candidates until they pass a visual and collision review.
5. The current connected GitHub file writer supports UTF-8 text, not binary GLB uploads. No model is marked integrated until the actual binary and its license are present in the repository and a Godot import audit succeeds.


## Received-file intake update (31 Dec 2026)

See [ACQUIRED_ASSET_INTAKE_REVIEW.md](ACQUIRED_ASSET_INTAKE_REVIEW.md) for the structural inspection of the currently accessible Industrial Metal Warehouse GLB and Gobkit ZIP. Important correction: the Gobkit README describes Idle, Attack and Dead as consecutive ranges inside one `movement` animation object per GLB; the files do not contain three separately named animation objects. The two earlier environment uploads are recorded in conversation history but were not present in the current working directory for this intake pass. No binary asset has been committed or integrated, and no Godot import test has been run for these uploads.


## Repository upload confirmation (31 Dec 2026)

The three Mint building GLBs and the Gobkit Free Minions ZIP have now been committed to `assets/models/industrial/` on `main` in commit `83928f9a326a5bfefe64c7f4a7885265dfe04b89`. They are acquired repository files, not yet integrated game assets. The three buildings are static candidates; the Gobkit archive must first be extracted and its selected GLBs reviewed individually. No live chapter scene has been changed. The next safe integration step is an isolated Godot 4.4 import review, followed by scale/material/collision checks and a decision about which chapter backgrounds can use the buildings. Do not replace character, enemy, boss, player, or chapter roots with these assets. No APK build or new CI run is part of this update.

## Chapter-specific CC0 acquisition shortlist (1 Jan 2027)

A source-page review identified additional free candidates for the metro, hospital, research facility and archive chapters. The full model-by-model shortlist, published file sizes/triangle counts, source URLs, license claims and integration cautions are recorded in [ASSET_BUNDLE_2_CHAPTER_SPECIFIC_SHORTLIST.md](ASSET_BUNDLE_2_CHAPTER_SPECIFIC_SHORTLIST.md). These are source-page candidates only: no files have been downloaded or staged, and their included license files must be checked before use. The priority is a low-poly metro track module, a room-scale hospital interior, a low-poly research server rack, and an evidence/archive shelf. Chapter 3 acquisition is deferred until the existing Kenney and Mint building candidates are visually compared.

## Bundle 2 candidate acquisition completed — 1 Jan 2027

The free CC0 chapter-specific acquisition step has been completed for Chapters 1, 2, 4 and 5. Eleven GLBs are staged under `assets/models/candidates/asset_bundle_2/`: four LOD1 metro modules, five LOD1 abandoned hospital props, one LOD2 server-room diorama and one evidence/archive shelf. The ten tevy assets passed exact publisher SHA-256 and byte-count checks; the Grab3D shelf passed publisher-manifest size/license and GLB-header checks. See [ASSET_BUNDLE_2_INTAKE_REVIEW.md](ASSET_BUNDLE_2_INTAKE_REVIEW.md).

An isolated preview scene is authored at `scenes/asset_previews/asset_bundle_2_candidate_board.tscn`. It is not visually verified or imported in Godot. None of these models has been integrated into live chapter scenes. Remaining art gaps include hospital beds/clinical monitors, bespoke research equipment and the custom memory-vault/core architecture. The next safe step is visual review of the isolated board before selecting any models for scene integration. No game tests or APK builds were run.

## Bundle 3 candidate acquisition completed — 1 Jan 2027

Thirteen additional CC0 GLBs are staged under `assets/models/candidates/asset_bundle_3/`, with coverage across all five chapters: metro train/signage, a hospital ward comparison module, ruined-city roadside and street props, research benches/cold storage/specimen equipment, and a lightweight archive shelf. The 12 tevy files passed exact publisher SHA-256 and byte-count checks; the Mint shelf passed exact publisher byte-count, CC0 license and GLB-header checks. See [ASSET_BUNDLE_3_ALL_FIVE_CHAPTERS_INTAKE_REVIEW.md](ASSET_BUNDLE_3_ALL_FIVE_CHAPTERS_INTAKE_REVIEW.md).

An isolated all-chapter candidate board is authored at `scenes/asset_previews/asset_bundle_3_all_five_chapters.tscn`. It has not been opened or rendered in Godot. All assets remain candidates and none has been integrated into a live chapter. This acquisition expands the shortlist but does not mark any chapter's final art as complete. No bug tests or APK builds were run.
