# Asset Bundle 2 — Chapter-Specific Free Asset Shortlist

Date: 1 January 2027  
Status: 11 CC0 GLB candidates have now been downloaded, integrity-checked and staged. They remain isolated candidates, not visually approved or integrated into live chapter scenes. See [ASSET_BUNDLE_2_INTAKE_REVIEW.md](ASSET_BUNDLE_2_INTAKE_REVIEW.md).

## Selection rules

- Prefer GLB and CC0 1.0; retain the exact source page and license with each downloaded asset.
- Prefer lightweight/low-poly variants for Android. Do not import a full room diorama into a playable level without checking scale, style, occlusion, collision and draw cost.
- Treat publisher/collection-wide license statements as leads only. Recheck the individual asset page and included license at download time.
- Do not use any candidate to replace a live scene until it has been visually inspected and its scale/orientation/material dependencies are confirmed.
- No game tests or APK builds are part of this acquisition review.

## Chapter 1 — Awakening / Metro

| Candidate | Source and stated license | Published facts | Decision |
|---|---|---|---|
| Metro track straight | [Grab3D — Metro Track Straight](https://grab3d.com/models/props/metro-track-straight/) — CC0 1.0 | GLB 775 KB; 6,552 triangles; 4 × 10 × 0.51 m | **High-priority candidate.** Modular track trough could fill a clear metro-specific gap. Check whether rails/third-rail detail fits the existing route and whether the model includes required collision. |
| Metro station / platform modules | [Mint — Free 3D Train Station Models](https://mint.gg/free-3d-train-station-models) — page states CC0 1.0 | 9 station models; GLBs 1.5–4.1 MB; approximately 18.8k–20k triangles per listed model | **Selective only.** Prefer individual platform/abandoned-station pieces over a complete station scene. Published triangle counts are not mobile performance results. |
| Metro track trough | [tevy — Metro Track Trough](https://tevy.dev/models/metro-track-trough) — CC0 1.0 | 874 KB LOD0; 1,404 triangles; three LODs; 6.08 × 4.91 × 3.3 m | **High-priority comparison candidate.** Lower polygon count and LODs are attractive, but its integrated far wall and scale need comparison with the current corridor. |

## Chapter 2 — The Silent Hospital

| Candidate | Source and stated license | Published facts | Decision |
|---|---|---|---|
| Hospital room interior | [Mint — Hospital Room Interior](https://mint.gg/free-3d-models/hospital-room-interior) — page states CC0 1.0 | GLB 1.6 MB; 18,842 triangles; 1.9 × 1.32 × 1.52 m; bed, headboard, monitor stand and chair | **High-priority candidate.** Individual room-scale asset; check proportions against existing room layout. |
| Hospital ward diorama | [Grab3D — Hospital Ward](https://grab3d.com/models/buildings/hospital-ward/) — CC0 1.0 | Full GLB 3.0 MB / 48,927 triangles; light GLB 1.6 MB / 26,917 triangles; 6 × 4.2 × 2.75 m; three beds, curtains, cabinets, monitor, IV stand and wheelchair | **Secondary candidate.** Strong prop coverage, but its open-front diorama layout may not fit the game's first-person rooms. Prefer the light version only if its style and geometry fit. |
| Individual hospital props | [Vinish.Dev — Hospital Room Models](https://vinish.dev/free-3d-models/hospital-room) — CC BY 4.0 | 12 GLBs; 597 KB–1.5 MB each; beds, IV stand, monitor, curtain, wheelchair, overbed table, cabinet, crash cart, ventilator, stretcher, examination light and bedhead panel | **Useful modular alternative.** Attribution is required: “Hospital Room” assets by Vinish.Dev, CC BY 4.0. Select only low-cost props needed by actual rooms. |

## Chapter 4 — Last Signal Project

| Candidate | Source and stated license | Published facts | Decision |
|---|---|---|---|
| Sci-fi server rack | [Mint — Sci-Fi Server Rack](https://mint.gg/free-3d-models/sci-fi-server-rack) — CC0 1.0 | GLB 2.5 MB; 19,776 triangles; 0.811 × 1.91 × 0.817 m; one static mesh | **High-priority visual comparison.** Could replace a few procedural rack placeholders, not all six automatically. Check the low-poly variant and material cost first. |
| Orbital Field Station kit | [3DAssets.dev — Orbital Field Station](https://3dassets.dev/packs/orbital-field-station) — CC0 1.0 | 25 models; 1.0 MB total; 19,728 triangles total; includes laboratory, airlock and field equipment; page reports AI-assisted models | **Secondary kit.** Inspect the individual pieces and visual style; avoid the bright ivory/teal palette unless materials can be safely adjusted. |

## Chapter 5 — The Truth / Core Archive

| Candidate | Source and stated license | Published facts | Decision |
|---|---|---|---|
| Evidence locker shelf | [Grab3D — Evidence Locker Shelf](https://grab3d.com/models/furniture/evidence-locker-shelf/) — CC0 1.0 | GLB 968 KB; 8,328 triangles; 1.22 × 0.59 × 2.05 m; shelf with archive boxes, sealed bags and binders | **High-priority prop candidate.** Fits records/evidence language better than generic warehouse shelves. |
| Filing cabinets and bookshelves | [Mint — Bookshelves and Cabinets](https://mint.gg/free-3d-models/collection/bookshelves-and-cabinets) — collection page states CC0 1.0 | 48 listed models; examples include office filing cabinets, metal bookshelves and wooden bookshelves | **Selective only.** Choose a few dark/metal archive props; this does not solve the bespoke memory-core architecture. |
| Mobile filing cabinet | [Innerscene — Mobile Filing Cabinet](https://www.innerscene.com/tools/library/3d-parts/index-42-mobile-filing-cabinet-2a3c1eef) — CC0 | GLB 1.7 MB; about 25k triangles; 43 × 55 × 66 cm | **Low priority** due to relatively high triangle count for a small prop. |

## Chapter 3 — Forgotten City

Bundle 1 already provides the strongest current fit for this chapter. Do not add more buildings until the Kenney modular candidates have been visually compared with the three existing Mint factory/warehouse models. Additional acquisition should focus on a small number of distinctive street landmarks, utility infrastructure and vehicle wrecks rather than more generic building silhouettes.

## Recommended acquisition order

1. Chapter 1: compare the four staged tevy metro modules together; check module joins, scale and station identity.
2. Chapter 2: compare the five staged tevy medical props with the existing procedural carts and room dressing; avoid redundant duplicates.
3. Chapter 4: inspect the staged Server Room LOD2 diorama as a reference only; retain the current chapter layout until fit and occlusion are understood.
4. Chapter 5: inspect the staged Evidence Locker Shelf as a records-room prop; retain the bespoke central memory-core design.
5. Chapter 3: defer new buildings until existing candidate silhouettes are reviewed.

## Current gate

The staged candidates and integrity checks are recorded in [ASSET_BUNDLE_2_INTAKE_REVIEW.md](ASSET_BUNDLE_2_INTAKE_REVIEW.md). All tevy GLBs were verified against published SHA-256 and byte counts; the Grab3D shelf was checked against its publisher manifest and GLB header. No live chapter scenes or gameplay code were changed. The isolated candidate preview source is not visually verified. No bug-finding tests or APK builds were run.
