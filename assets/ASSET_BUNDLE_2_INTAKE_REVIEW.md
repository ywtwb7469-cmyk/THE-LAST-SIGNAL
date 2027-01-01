# Asset Bundle 2 — Acquired Candidate Intake Review

Date: 1 January 2027  
Repository commit containing the binary candidates: `9319d37c3e0a4848e971f8c1fa8ea72e79d3c649`  
Status: downloaded, integrity-checked and staged as isolated candidates. No live-scene integration or Godot import validation.

## Acquisition result

The GitHub Actions run [Fetch Free CC0 Chapter Asset Candidates](https://github.com/ywtwb7469-cmyk/THE-LAST-SIGNAL/actions/runs/53130032419) completed successfully. The download step verified all 10 tevy files against the publisher's exact byte counts and SHA-256 values from `https://tevy.dev/models.json`. The Grab3D evidence shelf was checked against the publisher's manifest for exact byte count (991,220), CC0 license field and GLB magic header; its manifest is preserved beside the binary.

Total: **11 GLB files**, **2,675,136 bytes (about 2.55 MiB)** combined, plus the publisher manifest and README.

## Chapter 1 — Awakening / Metro

| Candidate | LOD | Triangles | Bytes | Publisher SHA-256 |
|---|---:|---:|---:|---|
| Metro Track Trough | 1 | 876 | 342,044 | `d514c9a7e81bf82c32db6fae0502ee3e03e36d9729a9e3dc254e7ddcde50fa0c` |
| Metro Platform Vault | 1 | 724 | 134,832 | `7408401760c12c9193ff385a65dc0e4f4383c99e6c6adbd54b4ad9a4bb0b2bc1` |
| Metro Platform Section | 1 | 146 | 295,196 | `6d9b03e50c311a6880274f5e1005cb999c98064d1042c436421000b18963fc1d` |
| Metro Platform Lamp Run | 1 | 344 | 51,752 | `4033ef0b55d03d1d74fc7db82b65f9f89bb0ad2e74d16e6f548be7411cbbc7fd` |

Source: [tevy Metro Track Trough](https://tevy.dev/models/metro-track-trough) and individual records in [tevy's model catalogue](https://tevy.dev/models). License: CC0 1.0. All four are pinned version 1 LOD1. Their published dimensions and module relationships should be checked against the existing metro before any scene use.

## Chapter 2 — The Silent Hospital

| Candidate | LOD | Triangles | Bytes | Publisher SHA-256 |
|---|---:|---:|---:|---|
| Abandoned Hospital Gurney | 1 | 1,462 | 183,944 | `1627b7d3374c62f088ae136c6b21902cdb3994c0920271981b7bff301d3ff27f` |
| Abandoned Folding Wheelchair | 1 | 2,792 | 126,120 | `e2e9bcd5dc4c63e500281c8cc0d9d26fd4b451d76dd2b86cee45ce317521bc1c` |
| Abandoned IV Stand | 1 | 1,068 | 60,216 | `e557ca89497ac53beed2a5c4b7f58df71219a6a08681f3c317b2b7998957a0b4` |
| Abandoned Instrument Trolley | 1 | 1,040 | 63,300 | `2091baab828dca08cf480d450f8b3d72ac3cfe3780f95f8fa3b9196ffc5b45ef` |
| Torn Hospital Privacy Screen | 1 | 3,192 | 125,860 | `03ef59248b0bcf438ec65360c64412d5957d58106cbc7f10b42918a2a11ca77e` |

Source: [tevy model catalogue](https://tevy.dev/models). License: CC0 1.0. All are pinned version 1 LOD1. These specific assets directly address the previously documented missing clinical props while keeping the files small. They remain candidates, not approved placements.

## Chapter 4 — Last Signal Project

| Candidate | LOD | Triangles | Bytes | Publisher SHA-256 |
|---|---:|---:|---:|---|
| Server Room | 2 | 16,624 | 300,652 | `26adac42fdf652ae0fe9a4476ea42fd368b0640383c6f82146d0303b709ae01b` |

Source: [tevy model catalogue](https://tevy.dev/models). License: CC0 1.0, pinned version 1 LOD2. Published bounds: 6.1 × 3.08 × 4.139 m. This is a complete room diorama with two rack rows and room equipment. It is for visual comparison only; its geometry must not be dropped over the current research layout without checking route clearance, camera occlusion and collision.

## Chapter 5 — The Truth / Memory Archive

| Candidate | Triangles | Bytes | Published dimensions | License |
|---|---:|---:|---|---|
| Evidence Locker Shelf | 8,328 | 991,220 | 1.224 × 0.585 × 2.050 m | CC0 1.0 |

Source: [Grab3D Evidence Locker Shelf](https://grab3d.com/models/furniture/evidence-locker-shelf/). Publisher manifest: `assets/models/candidates/asset_bundle_2/chapter_05_archive/manifest.json`. The manifest identifies CC0-1.0, the file name and exact byte count. The shelf supplies an evidence/records-storage visual, not a bespoke memory-vault architecture or replacement for the existing central memory core.

## Repository locations

- `assets/models/candidates/asset_bundle_2/chapter_01_metro/`
- `assets/models/candidates/asset_bundle_2/chapter_02_hospital/`
- `assets/models/candidates/asset_bundle_2/chapter_04_research/`
- `assets/models/candidates/asset_bundle_2/chapter_05_archive/`
- `assets/models/candidates/asset_bundle_2/README.md`

Isolated preview: `res://scenes/asset_previews/asset_bundle_2_candidate_board.tscn`.

## Important limitations / gates

- These files are staged only. No live chapter scene references them.
- No Godot import, rendering, visual review, collision generation or Android profiling was performed.
- The published LOD counts are source data, not a guarantee of runtime performance.
- The evidence shelf was verified by manifest size, CC0 field and GLB header; unlike the tevy assets, the source manifest does not publish a SHA-256 checksum.
- The preview board source has been authored but has not been opened or rendered in Godot.
- Do not run bug-finding tests until the user declares game content complete and asks for that phase. No test workflow or APK build was run by this asset intake.
