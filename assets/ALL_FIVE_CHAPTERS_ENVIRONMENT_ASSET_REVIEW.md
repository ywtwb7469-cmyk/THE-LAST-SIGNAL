# Five-Chapter Environment and Asset Integration Review

Date: 1 January 2027
Status: static source review and candidate planning; no live scene changes in this document.

This review covers all five chapters and the staged candidate bundles. It is not a Godot import, render, collision, animation, or device-performance approval.

## Global integration rules
- Preserve chapter roots, player starts, companion/NPC/enemy nodes, story pickups, puzzle terminals, power switches, gates, water nodes, mission IDs and transitions.
- Treat new architecture as visual set dressing first. Add collision only after route/collision review.
- Keep shared modules/materials reusable and avoid duplicate OBJ/FBX alternatives beside selected GLBs.
- Keep candidates separate from live scene resources until scale, orientation, materials and import behavior are visually confirmed.
- No bug-finding tests until the user declares the game content complete and requests that phase. No APK build is authorized.

## Chapter 1 — Awakening / Metro 7
Observed scene: `chapter_01_awakening.tscn`, shared procedural layout, metro water pool, player, enemy/boss encounters, emergency power switch, access keypad, security gate and story pickups. The interior generator builds a long corridor with floor/ceiling panels, supports, cable trays and emergency panels.

Candidate coverage:
- Bundle 1: ModKit walls, doorway, floor, ceiling, beams, supports, pipes, vents, hatch, railing and debris.
- Bundle 2: metro track trough, platform vault, platform section and lamp run.
- Bundle 3: Metro Train Car and sign frame.
- Bundle 4: metro car interior section cutaway, 223,840 bytes; SHA-256 `0cb9112939356770553f885a1240847a911f1ddcf13e317410f683455b1e2e95`; GLB header and broad sanity size check passed.

Remaining work: compare train/interior candidates for duplication; verify cutaway open-side geometry, scale, route clearance, platform edge, station signage and electrical details. Do not integrate until visual review.

## Chapter 2 — The Silent Hospital
Observed scene: `chapter_02_silent_hospital.tscn`, hospital story pickups, Sara, enemy/boss encounters, backup-power switch and water pool. Existing dressing includes three procedural medical carts, monitors, curtain rails, handrails, waiting-room armchair/table/lamp, archive chair and shelf.

Candidate coverage:
- Bundle 1: restrained Kenney building door/window modules and ModKit service-area details.
- Bundle 2: abandoned gurney, wheelchair, IV stand, instrument trolley and torn privacy screen.
- Bundle 3: Hospital Ward module.
- Bundle 4: ICU bed bay with monitor arm and pumps, 232,480 bytes; SHA-256 `7f5c447e8e9ed8eda8903e2a734a00227a396aac10d20904c12b15ae1aefb07b`; GLB header and broad sanity size check passed.

Remaining work: verify room clearance, pivots, visual tone, player route, beds/stretchers/wheelchairs/IV stands and room-specific clinical clutter. Candidates are not visually approved or live-integrated.

## Chapter 3 — Forgotten City
Observed scene: `chapter_03_forgotten_city.tscn`, weather, roadside water, Sara/Younes/Arman NPCs, multiple enemy types, story evidence, lab-sequence terminal and route objects. Current layout includes six procedural city blocks, repeated facade/window details, road debris, signal tower and rubble.

Candidate coverage:
- Bundle 1: Kenney house/tower silhouettes and ModKit damaged walls, rubble, debris, signs, crates, barrels and pallets.
- Bundle 3: abandoned fuel station, city bus, street lamp and sidewalk/guard fence.
- Research shortlist: City Roads modular pack and City Back Alley, not acquired.

Remaining work: compose distinctive landmarks, storefronts, utility poles/cables, vehicle damage, rubble variety and skyline; compare against existing Mint/Kenney assets to avoid duplicate silhouettes and excessive mobile geometry.

## Chapter 4 — Last Signal Project / Research Facility
Observed scene: `chapter_04_last_signal_project.tscn`, Sara, water, story evidence, research access card, emergency power switch, keypad, gate and protocol interactions. Existing dressing includes six procedural rack placeholders, lab table, hazard stripes, overhead cables, archive shelf, VHS tape and desk clutter.

Candidate coverage:
- Bundle 1: ModKit reinforced facility shell and maintenance details.
- Bundle 2: compact Server Room LOD2 diorama.
- Bundle 3: lab island/drawer/sink benches, chest freezer and specimen stasis tank.
- Research shortlist: compact 1U rack server, populated 42U rack and 25U rack, not acquired.

Remaining work: select authored rack faces, scientific instruments, specimen storage, observation windows and research-specific equipment; avoid overloading Android with full data-hall geometry.

## Chapter 5 — The Truth / Core Archive
Observed scene: `scenes/chapters/chapter_05_truth.tscn`. Live scene includes player, Sara, ending panel, identity-file pickups, masked-man NPC, central-core keypad/gate, Memory Keeper boss and final protocol interaction. Layout script creates a memory-core platform, eight pillars, four animated memory pylons, three archive rings, archive monoliths/data strips, central console and emissive markers.

Candidate coverage:
- Bundle 1: generic structural modules only, weak fit for the finale.
- Bundle 2: Evidence Locker Shelf.
- Bundle 3: distressed wooden shelf.
- Research shortlist: Sci-Fi Reactor Core and Low Poly Stone Portal as comparison candidates only, not acquired.

Remaining work: bespoke record-storage language, identity-file cabinets, distinctive memory-vault architecture, refined core/monolith surfaces and controlled lighting fixtures. Preserve the existing core composition; do not replace it with generic sci-fi scenery.

## Shared character, animation and presentation work
Generic skinned character samples are not approved identities for Parham, Sara, Younes, Arman, Masked Man or enemies. Final character models, authored rigs, animation clips, enemy/boss art and chapter-specific animation remain open requirements. Imported candidate assets have not been visually reviewed in Godot.

## Bundle 4 intake — verified repository state
Workflow run [53141960555](https://github.com/ywtwb7469-cmyk/THE-LAST-SIGNAL/actions/runs/53141960555) completed successfully on attempt 2. Commit `4a7d5a7964cf184c8e4b6d7cb63c79c5f3daaab5` added the two GLBs and provenance README under `assets/models/candidates/asset_bundle_4/`. The workflow verified download, GLB magic header and broad byte-size sanity bounds, and recorded exact SHA-256 values. This does not constitute full GLB structural validation, Godot import, rendering, collision review or runtime approval.

## Next implementation gates
1. Inspect candidate GLB internals: accessors, transforms, bounds, triangle counts, textures, materials and node hierarchy.
2. Compare candidate hashes and content against all existing project models.
3. Build/maintain isolated preview coverage for every chapter; keep visual-review limitations explicit.
4. Only after visual review, integrate selected models into live scenes with correct scale, orientation, materials and authored collision.
5. Complete character models, rigs, animations, environmental lighting/reflections, water rendering and Android performance budgets across all five chapters.
6. Only after the user declares all content complete and asks for bug testing, enter the bug-testing phase. APK build remains separately unauthorized.

## Current conclusion
Bundles 1–4 now provide candidate coverage across all five chapters, including metro interior and ICU bed equipment. They do not mean the five chapters are visually or production complete: candidates are not yet approved or integrated; final characters/animations, environment composition, water reflections, lighting, audio/UI and mobile optimization remain open. No live chapter scenes or gameplay scripts were changed by Bundle 4 intake.


## Procedural environment pass — 1 January 2027

Two source-level environment improvements were committed after the Bundle 4 intake:

- `scripts/world/procedural_chapter_layout.gd`: added a shared, chapter-style-specific storytelling-detail pass across all five styles. Metro receives platform edge markings, route-map panels, overhead service conduits and ceiling fixtures; Hospital receives bedhead service rails, status/socket panels, curtain tracks and clinical ceiling fixtures; Forgotten City receives utility poles, lamp housings, shopfront remnants and overhead cable spans; Research receives observation-window frames, rack markers, containment beacons and ceiling fixtures; Core Archive receives segmented floor traces, framed identity-record monoliths and ceiling fixtures. These additions are decorative/non-colliding and reuse shared materials.
- `scripts/world/chapter_environment.gd`: added a restrained rain-particle profile for the Forgotten City instead of applying the generic dust profile.

The source was reviewed for referenced model paths; the 22 explicit resource references in the procedural layout resolve in the repository. Texture paths are assembled dynamically from the known texture folders and therefore are not literal file paths in that scan.

These are source changes only. They have not been opened/rendered in Godot or visually approved; no bug-finding tests, APK build, or final Android performance measurement was run. The five-chapter environment section therefore remains in progress pending visual integration, character/animation completion, reflection review and mobile optimization.
