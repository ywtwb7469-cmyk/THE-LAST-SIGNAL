# All Five Chapters — Next CC0 Asset Acquisition Shortlist

This shortlist extends the existing Bundles 1–3 and the committed Bundle 4 workflow. It is intentionally cross-chapter: no chapter is treated as finished in isolation. All listed items are candidates only; none is approved for live-scene integration until its downloaded file, license, dimensions, visual fit, scale, materials and Android cost are reviewed.

## Chapter 1 — Metro
- **Metro car interior section cutaway** — Bundle 4 acquired candidate, 223,840 bytes; SHA-256 `0cb9112939356770553f885a1240847a911f1ddcf13e317410f683455b1e2e95`. Publisher page states CC0/public domain; downloaded file passed GLB magic-header and broad sanity-size checks. Visual/import review is still pending.
  - Source: https://www.innerscene.com/tools/library/3d-parts/metro-car-interior-section-cutaway-5250129b
  - Main concern: cutaway/open-side geometry and fit with existing playable train route.
- Existing Bundle 3 Metro Train Car and Bundle 2 rail assets remain candidates; avoid duplicating a second train shell unless it provides genuinely missing interior detail.

## Chapter 2 — The Silent Hospital
- **ICU bed bay with monitor arm and pumps** — Bundle 4 acquired candidate, 232,480 bytes; SHA-256 `7f5c447e8e9ed8eda8903e2a734a00227a396aac10d20904c12b15ae1aefb07b`. Publisher page states CC0/public domain; downloaded file passed GLB magic-header and broad sanity-size checks. Visual/import review is still pending.
  - Source: https://www.innerscene.com/tools/library/3d-parts/icu-bed-bay-with-monitor-arm-and-pumps-2decfc20
  - Main concern: room clearance, pivot, clinical look and route width.
- Existing Bundle 2 hospital props and Bundle 3 ward module remain candidates; the ICU bay should add a recognizable bed/equipment cluster rather than replace all existing hospital dressing.

## Chapter 3 — Forgotten City
- **City Roads GLB Pack (72 modular props)** — 612 KB download listing; CC0 stated by publisher. Potential modular road, sidewalk, street-light, bridge and construction dressing.
  - Source: https://eclair-assets.itch.io/city-roads-glb-pack-72-free-cc0-3d-models
  - Main concern: compare against already staged Kenney roads and Bundle 3 city props before intake; do not import overlapping pieces.
- **City Back Alley** — 3 MB standard GLB, with a reported low-poly option (478 or 1,982 triangles); CC0 1.0 stated by publisher.
  - Source: https://mint.gg/free-3d-models/city-back-alley
  - Main concern: compact diorama geometry may not fit the continuous playable street; low-poly variant is preferred for mobile review.

## Chapter 4 — Research Facility
- **1U Rack Server** — 202 KB GLB, CC0/public domain; 483 × 826 × 44 mm. Could add detailed server faces to the existing procedural rack placeholders.
  - Source: https://www.innerscene.com/tools/library/3d-parts/1u-rack-server-878d918d
- **Populated 42U Compute Rack** — 886 KB GLB, CC0/public domain; 0.6 × 1.244 × 2.012 m. Includes server units, PDU, patch panels, cable managers and switch.
  - Source: https://www.innerscene.com/tools/library/3d-parts/populated-42u-compute-rack-216957d1
- **25U Network Rack Cabinet, Populated, Door Open** — 1.9 MB GLB, CC0/public domain; 0.691 × 1.368 × 1.302 m.
  - Source: https://www.innerscene.com/tools/library/3d-parts/25u-network-rack-cabinet-populated-door-open-c9a23594
- Prefer the 1U and 42U models for the first comparison. Do not take the 6.5 MB full data-hall section as a default Android asset; it is likely excessive until texture and geometry budgets are known.

## Chapter 5 — Core Archive
- **Sci-Fi Reactor Core** — 2 MB GLB, 19,202 triangles; listed in Mint's CC0 1.0 library. Candidate for a secondary core mechanism or a visual comparison against the existing memory-core platform, not an automatic replacement.
  - Source: https://mint.gg/free-webgpu-3d-models
- **Low Poly Stone Portal** — 1.3 MB GLB, 18,870 triangles; listed in the same CC0 1.0 library. Candidate for architectural language studies only; visual tone may not match the grounded archive aesthetic.
  - Source: https://mint.gg/free-webgpu-3d-models
- Preserve the existing memory-core platform, eight pillars, pylons, archive rings, monoliths/data strips and central console. New assets must strengthen this identity rather than replace it with generic sci-fi scenery.

## Intake and integration gates
1. Confirm direct download works and record exact bytes plus SHA-256.
2. Confirm license on the original publisher page and keep source URL/provenance beside the asset.
3. Inspect GLB structure, triangle count, texture dimensions, node transforms, bounds and material count.
4. Compare file hashes against the repository to avoid duplicate content.
5. Keep new models in chapter-specific candidate folders and isolated preview scenes.
6. Do not alter live chapter scenes, collision, navigation, story interactions or gameplay until visual fit can be reviewed.
7. No game tests, Godot tests or APK builds are part of this asset-intake work.

## Current truth
- Bundles 1–4 are committed. Bundle 4 run 53141960555 completed successfully on attempt 2; commit `4a7d5a7964cf184c8e4b6d7cb63c79c5f3daaab5` contains both metro and ICU candidates.
- The Bundle 4 candidates are acquired, but not fully structurally validated, imported, visually approved or integrated into live scenes.
- City Roads, City Back Alley, rack-server and Chapter 5 comparison assets remain research leads only; they are not acquired project files.
- All five chapters remain in progress; chapter completion is judged together across the whole game.
