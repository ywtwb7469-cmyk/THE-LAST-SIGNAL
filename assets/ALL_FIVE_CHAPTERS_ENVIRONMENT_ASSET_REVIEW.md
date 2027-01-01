# Five-Chapter Environment and Asset Integration Review

Date: 1 January 2027
Status: static source review and candidate planning; no live scene changes in this document.

This review extends the Bundle 1 mapping across all five playable chapters. It is based on the chapter scene files, the chapter data, the shared procedural layout/prop scripts, and the staged asset manifest. It is not a Godot import, render, collision, or device-performance approval.

## Global integration rules

- Preserve chapter roots, player starts, companion/NPC/enemy nodes, story pickups, puzzle terminals, power switches, gates, water nodes, mission IDs, and scene transitions.
- Treat new architecture as visual set dressing first. Only add collision after a route/collision review.
- Keep shared modules/materials reusable and avoid importing duplicate OBJ/FBX alternatives beside the selected GLBs.
- Keep candidate assets separate from live scene resources until scale, orientation, materials, and import behavior are visually confirmed.
- Do not use the 52-file Blender pack or the three texture families with unresolved provenance/licensing.
- No bug-finding tests are authorized until the user declares the game content complete and requests that phase. No APK build is authorized.

## Chapter 1 — Awakening / Metro 7

**Observed scene profile:** `chapter_01_awakening.tscn` uses the shared procedural layout with `chapter_style = 0`, a metro water pool, player, enemy/boss encounters, emergency power switch, access keypad, security gate, and multiple story pickups. The shared interior generator builds a long corridor with floor/ceiling panels, supports, cable trays, and emergency panels.

**Best Bundle 1 candidates**
- Structural shell: ModKit `SM_Wall_Straight_4m`, `SM_Wall_Corner_4m`, `SM_Wall_Damaged_4m`, `SM_Wall_Doorway_4m`, `SM_Floor_4m`, `SM_Ceiling_4m`, `SM_Beam_4m`, `SM_Support_Column_3m`.
- Service infrastructure: `SM_Pipe_2m`, `SM_Vent_Wall`, `SM_Floor_Hatch`, `SM_Railing_4m`, `SM_Debris_Scatter`.

**Integration direction:** prioritize selected wall, doorway, beam and pipe details in service sections, not a wholesale replacement of the corridor. Preserve the existing narrow navigation route and emergency access/puzzle sightlines.

**Still missing:** a recognizably metro-specific train car, rail track, platform edge, ticket barriers, station signs, electrical cabinets and emergency signage. Generic industrial modules alone will not make the space read as Metro 7.

## Chapter 2 — The Silent Hospital

**Observed scene profile:** `chapter_02_silent_hospital.tscn` uses `chapter_style = 1`, hospital story pickups, Sara, enemy/boss encounters, a backup-power switch and a water pool. The shared layout creates a corridor with side-room openings and hospital partitions.

**Best Bundle 1 candidates**
- Only restrained architectural use of Kenney `building-block.glb`, `building-door.glb`, `building-door-window.glb`, `building-window.glb`, and `building-window-wide.glb`.
- Selected ModKit doorway, floor, ceiling, pipe and vent pieces may support back-of-house/service areas, not patient wards.

**Integration direction:** retain the existing hospital route and clinical tone. Generic building modules should be used only where they improve door/window silhouettes. Avoid dressing wards with warehouse crates, barrels or unrelated industrial clutter.

**Still missing:** hospital beds, stretchers, wheelchairs, IV stands, monitors, treatment carts, privacy curtains, medical cabinets, operating lights and distinctive ward equipment. The existing procedural medical cart is only a lightweight placeholder.

## Chapter 3 — Forgotten City

**Observed scene profile:** `chapter_03_forgotten_city.tscn` uses `chapter_style = 2`, weather handling, roadside water, Sara, Younes and Arman NPCs, multiple enemy types, story evidence, a lab-sequence terminal and other puzzle/route objects. The shared city layout currently builds six primitive city blocks, repeated facade/window details, road debris, a signal tower and rubble.

**Best Bundle 1 candidates**
- Exterior building silhouettes: Kenney `building-sample-house-a/b/c.glb` and `building-sample-tower-a/b/c/d.glb`.
- Damaged street dressing: ModKit `SM_Wall_Damaged_4m`, `SM_Rubble_Pile`, `SM_Debris_Scatter`, `SM_Sign_Wall`, `SM_Crate_Broken`, `SM_Barrel_Dented`, and `SM_Pallet`.
- Compare building roles against the existing Mint abandoned-factory/warehouse GLBs before choosing assets; avoid duplicate silhouettes.

**Integration direction:** this is the strongest fit for the acquired architecture pack. Use complete buildings mainly as distant/mid-distance silhouettes until dimensions and orientation are visually confirmed. Keep the central street, NPC meeting locations, combat areas, water and hidden-route entrances clear.

**Still missing:** distinctive city landmarks, street furniture, vehicles with appropriate damage, utility poles/cables, storefront signage, rubble variety and authored skyline composition. Existing procedural wrecked vehicle and generator props are placeholders, not a full city kit.

## Chapter 4 — Last Signal Project

**Observed scene profile:** `chapter_04_last_signal_project.tscn` uses `chapter_style = 3`, Sara, water, story evidence, research access card, emergency power switch, security keypad, gate and protocol-related interactables. The shared corridor layout adds reinforced bulkheads and service structure.

**Best Bundle 1 candidates**
- Facility shell: ModKit `SM_Wall_Reinforced_4m`, `SM_Wall_Damaged_4m`, `SM_Wall_Doorway_4m`, `SM_Floor_4m`, `SM_Ceiling_4m`, `SM_Beam_4m`, `SM_Support_Column_3m`, `SM_Doorframe`, `SM_Door_Panel`.
- Maintenance details: `SM_Pipe_2m`, `SM_Vent_Wall`, `SM_Floor_Hatch`, `SM_Stairs_4m`, `SM_Railing_4m`.

**Integration direction:** use a consistent reinforced concrete/metal language and reserve damaged pieces for breached or abandoned areas. Keep access-control objects and story interactables visible and reachable.

**Still missing:** convincing research consoles, server racks, lab benches, specimen storage, scientific instruments, observation windows and specialized medical-research equipment. Existing procedural server-rack and terminal visuals are placeholders.

## Chapter 5 — The Truth / Core Archive

**Observed scene identity:** `data/chapters_full.json` defines the final scene as `res://scenes/chapters/chapter_05_truth.tscn`. Its environment is a central memory core and archive: massive dark concrete/blackened-metal architecture, dark stone slabs with subtle reflective seams, low-key cold blue lighting with controlled amber/red accents, no global fog and sparse dust. The scene path is confirmed by chapter data; its scene file was not part of this static review yet.

**Bundle 1 suitability:** weak. Kenney generic walls/doors and a small number of industrial structural pieces may be hidden structural support only. They are not a suitable visual identity for the final archive.

**Integration direction:** keep the central core as a bespoke focal set piece. Build the environment around a clear sequence of archive discovery, identity reveal, Sara's evidence, central-core access and the final Memory Keeper encounter. Do not scatter generic warehouse props into the finale.

**Still missing:** archive shelving and filing systems, identity-record cabinets, memory-vault architecture, a bespoke central-core assembly, controlled lighting fixtures, projection/display surfaces and final-chapter-specific decorative language.

## Shared character and animation work

Bundle 1's generic skinned character samples are not approved final identities for Parham, Sara, Younes, Arman or the Masked Man. The existing character placeholder GLBs remain placeholders. Final enemy/boss art and authored rigs/animation clips are still a separate requirement. Do not substitute generic samples without character-by-character visual and skeleton review.

## Next safe work sequence

1. Finish static metadata and duplicate checks for the staged GLBs and existing industrial models.
2. Prepare isolated preview coverage for all five chapter art directions, using only assets with a defensible chapter fit. For Chapters 2 and 5, clearly mark missing dedicated art rather than pretending generic pieces solve the gap.
3. Visually inspect candidate models in a compatible 3D viewer before live-scene integration. Until that is possible, do not claim visual approval.
4. Integrate only reviewed, selected assets into the relevant live chapter scenes in small, reversible changes.
5. Keep all gameplay systems and route-critical nodes unchanged.
6. Defer bug-finding tests and Android APK creation under the existing project restrictions.

## Current conclusion

Bundle 1 can materially support Chapters 1, 3 and 4, with Chapter 3 the strongest fit. It offers only limited architectural support for Chapter 2 and does not provide the bespoke visual language required by Chapter 5. All five chapters therefore need chapter-specific asset work; the current bundle alone does not complete the environment/art section.


## Follow-up source inspection — existing props and chapter 5 scene

A deeper read of `scripts/world/procedural_chapter_layout.gd`, `assets/ASSET_SOURCES.md`, and `scenes/chapters/chapter_05_truth.tscn` refines several gaps above:

- **Chapter 2 already has more hospital dressing than the first pass suggested:** three procedural medical carts, hospital monitors, curtain rails, handrails, waiting-room armchair/table/lamp, archive chair and an imported archive shelf. These are currently a mix of imported generic props and procedural placeholders. The remaining gap is not “no medical props”; it is the lack of recognizable hospital beds, stretchers, wheelchairs, IV stands, detailed medical monitors/equipment, privacy curtains and room-specific clinical clutter.
- **Chapter 4 already has procedural research dressing:** six server-rack-shaped placeholders, a research lab table, hazard stripes, overhead cable details, an imported archive shelf, VHS evidence tape and desk clutter. The remaining gap is higher-quality authored server/equipment models, lab benches, specimen storage and scientific instruments—not an absence of all research props.
- **Chapter 5 scene path is confirmed:** `scenes/chapters/chapter_05_truth.tscn`. Its live scene includes the player, Sara, ending panel, identity-file pickups, masked-man NPC, central-core keypad/gate, Memory Keeper boss and final protocol interaction. Its layout script already creates a memory-core platform, eight surrounding pillars, four animated memory pylons, three archive rings, archive monoliths/data strips, a central console and emissive markers. Existing `archive_shelf.glb` is used in Chapters 2 and 4, but is not currently instantiated in Chapter 5.
- **Chapter 5's real remaining art gap is refinement and bespoke identity:** the archive already has a coherent procedural core composition. It still needs more authored archive/record-storage language, distinctive memory-vault architecture, higher-quality core/monolith assets and visual depth beyond primitive geometry. Do not describe the chapter as having no archive structures.

These refinements are based on static source inspection only. They do not establish that the models have been visually reviewed, imported successfully, or validated in a running scene.

## Bundle 3 — all-five-chapter candidate intake (1 Jan 2027)

A further 13 CC0 GLBs have been staged under `assets/models/candidates/asset_bundle_3/`, with candidates assigned to all five chapters. Chapter 1 gains a low-poly metro train car and blank sign frame; Chapter 2 gains a hospital ward module for comparison; Chapter 3 gains a roadside fuel-station landmark, bus and street infrastructure; Chapter 4 gains modular research benches, cold storage and a specimen tank; Chapter 5 gains a very light distressed storage shelf alongside the existing Evidence Locker Shelf and procedural memory-core composition.

The 12 tevy files passed exact published byte-count and SHA-256 verification. The Mint shelf passed exact published byte-count, CC0 page and GLB-header verification; no publisher SHA-256 is available. See [ASSET_BUNDLE_3_ALL_FIVE_CHAPTERS_INTAKE_REVIEW.md](ASSET_BUNDLE_3_ALL_FIVE_CHAPTERS_INTAKE_REVIEW.md).

An isolated board is authored at `scenes/asset_previews/asset_bundle_3_all_five_chapters.tscn`, but has not been opened or rendered in Godot. These remain candidates only; no live scene, gameplay, navigation, collision or chapter transition was modified. The new bundle expands coverage across all chapters but does not complete the environment/art section or replace the need for bespoke character art, animation, chapter-specific composition, visual review and Android optimization.


## Bundle 4 and next acquisition status — 1 Jan 2027

Bundle 4's first acquisition attempt (run 53135201312) downloaded the metro cutaway candidate but stopped because its actual 225.3 KB response did not match the workflow's overly narrow 380–430 KB expected range. The workflow's GLB-header check was therefore not reached for that file, and the hospital download was not attempted. No Bundle 4 model was committed.

The workflow was corrected in commit `ab2edb9648b3eabe92715cb79cfb1b1f4b642023`: it now treats publisher KB labels as approximate and checks a broad 64 KB–2 MB sanity range, GLB magic header and SHA-256. A follow-up commit `5070c26169e5b09b39e33dbcac9779d7622ec229` touched the workflow to prompt the corrected intake. At the time of this review, GitHub's run lookup had not returned a run for either corrected commit. Therefore the corrected acquisition is pending, not successful.

The next cross-chapter research shortlist is recorded in `assets/ALL_FIVE_CHAPTERS_NEXT_CC0_ASSET_SHORTLIST.md`. It includes metro and ICU equipment candidates for Chapters 1–2, road/urban candidates for Chapter 3, rack-server candidates for Chapter 4 and restrained core/archive candidates for Chapter 5. These are source leads only; no binary files from that shortlist are claimed as acquired.

### Revised five-chapter art gaps

- **Chapter 1:** Bundle 2/3 metro candidates plus the pending Bundle 4 interior candidate cover more of the rail identity, but the platform/train fit, station-specific signage, electrical details and route clearance still need review.
- **Chapter 2:** Bundle 2/3 ward and equipment candidates plus the pending ICU bed bay address the most visible bed/equipment gap. The ICU candidate is not yet committed; stretchers, wheelchairs, IV stands and room-specific dressing remain to be assessed.
- **Chapter 3:** Bundle 3 already contributes fuel station, bus and street props. Further city assets must be selected against existing Kenney/Mint candidates to avoid duplicate building silhouettes and unnecessary mobile geometry.
- **Chapter 4:** Bundle 3 lab benches, freezer and specimen tank extend the existing procedural research room. Higher-quality server/equipment faces and scientific instruments remain priorities; compare the compact 1U/42U rack options before adding a full data-hall model.
- **Chapter 5:** Existing core platform, pillars, pylons, rings, monoliths/data strips and console remain the defining set piece. The next work should refine archive/record storage and core detail without replacing the established composition with generic sci-fi props.

No new candidate in this section is visually approved or integrated into a live chapter scene. No game tests, Godot tests or APK builds were run as part of this asset review.
