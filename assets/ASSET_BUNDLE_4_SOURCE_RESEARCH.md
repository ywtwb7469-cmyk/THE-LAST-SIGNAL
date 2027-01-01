# Asset Bundle 4 — CC0 source research (1 Jan 2027)

Status: source-page research only. No binary files have been downloaded or committed in this bundle.

This pass continues the five-chapter art review. It deliberately prioritizes chapter-specific fit and mobile suitability over simply increasing the number of models.

## Chapter 1 — Awakening / Metro 7

### Metro car interior section (cutaway)
- Source page: https://www.innerscene.com/tools/library/3d-parts/metro-car-interior-section-cutaway-5250129b
- Published format and size: GLB, 406 KB.
- Published bounds: approximately 6.0 × 2.9 × 3.6 m.
- License: publisher states CC0 / public domain.
- Description: six-metre metro car section with the near-side wall cut away, including floor, far wall, doors, windows, longitudinal seats, grab poles, rails, roof and bogie.
- Fit: highly relevant as an isolated interior-detail candidate; better suited to a cutaway preview than a complete playable train replacement.
- Gate: download from the publisher's page/API, record exact byte count and SHA-256, inspect materials/orientation, and verify that the cutaway geometry is intentional before use.

### Metro train, three-car set with interior
- Source page: https://www.innerscene.com/tools/library/3d-parts/metro-train-3-car-set-with-interior-a00de0a2
- Published format and size: GLB, 1.2 MB.
- Published bounds: approximately 58.8 × 2.9 × 3.9 m.
- License: publisher states CC0 / public domain.
- Description: three-car train with seats, grab poles, doors, windows and bogies.
- Fit: strong metro identity, but the complete train is long and may not fit the current Chapter 1 corridor. Keep as a scale/layout reference until the station route and platform clearance are reviewed.
- Gate: do not place in the live chapter without a measured route-fit review.

## Chapter 2 — The Silent Hospital

### ICU bed bay with monitor arm and pumps
- Source page: https://www.innerscene.com/tools/library/3d-parts/icu-bed-bay-with-monitor-arm-and-pumps-2decfc20
- Published format and size: GLB, 554 KB.
- Published bounds: approximately 4.3 × 3.7 × 3.0 m.
- License: publisher states CC0 / public domain.
- Description: electric bed, mattress and rails, bedhead service rail, wall monitor arm, IV pole with pumps and a curtain.
- Fit: directly addresses the remaining recognizable clinical-equipment gap better than another generic ward diorama.
- Gate: download and verify the actual binary, inspect scale/pivot, then compare with the current room width and player route. Keep the existing hospital story and navigation nodes untouched.

## Chapter 4 — Last Signal Project

### Science Laboratory and Cleanroom starter scene
- Source page: https://3dassets.dev/packs/science-laboratory-and-cleanroom
- Publisher manifest: https://3dassets.dev/api/v1/packs/science-laboratory-and-cleanroom
- Starter-scene GLB: https://cdn.3dassets.dev/assets/37185/v1/model.glb
- Publisher states CC0 1.0 Universal.
- Published pack metadata: 64 models, 5.4 MB total individual model files, 230,792 triangles across the pack; the assembled starter scene is separately listed at 2.1 MB.
- Description: modular benches, extraction/biosafety enclosures, autoclave, ovens, cold storage, centrifuge, microscopes, analysers, glassware and cleanroom fittings.
- Fit: strong thematic match, but the assembled starter scene is a large preview composition rather than a ready-made replacement for the existing playable lab. Prefer selecting only a few individual props from the manifest after inspecting its exact schema and per-model counts.
- Gate: do not import the whole pack into the live scene. First inspect the manifest and select a small number of light, relevant models; verify each downloaded file and preserve the publisher's CC0 record.

## Chapters 3 and 5 — deliberate non-selection

- Chapter 3 already has the Bundle 1 architecture candidates and Bundle 3 abandoned fuel station, bus and street infrastructure. The newly found generic low-poly city diorama is brightly styled and does not clearly fit the project's dark, ruined-city art direction. It is not added just to increase the count.
- Chapter 5 already has the procedural memory-core composition, archive monoliths/data strips and the Bundle 2 Evidence Locker Shelf. The new search did not identify a sufficiently fitting bespoke memory-vault/core model with a clearly stated, suitable license. Generic sci-fi props are not treated as a substitute for the chapter's defining set piece.

## Acquisition and integration status

- These are publisher-page candidates, not acquired repository assets.
- The Innerscene pages expose download API endpoints, but their binary response and exact checksums have not yet been verified by the repository's asset-fetch workflow.
- The 3DAssets.dev page exposes a manifest and a starter-scene CDN file; the manifest's structure and the individual model URLs still need direct inspection before selecting individual assets.
- No live chapter scene, gameplay script, collision, navigation, story event or transition has been changed.
- No Godot bug-finding tests, game tests or APK builds were run.
- Next safe step: verify the source download responses and exact file metadata, then stage only the selected low-cost candidates in a new isolated preview bundle. Keep all five chapter art gaps tracked together.
