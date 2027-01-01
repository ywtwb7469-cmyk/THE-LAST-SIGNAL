# Asset Bundle 1 — Intake Record

Date: 1 January 2027
Repository: ywtwb7469-cmyk/THE-LAST-SIGNAL
Release: https://github.com/ywtwb7469-cmyk/THE-LAST-SIGNAL/releases/tag/asset-bundle-1

## Verified GitHub release metadata

- Tag: `asset-bundle-1`
- Target: `main`
- Release title: `THE LAST SIGNAL - Asset Bundle 1`
- Asset: `THE_LAST_SIGNAL_ASSETS.zip`
- Reported size: 388,449,344 bytes (about 370.45 MiB)
- GitHub asset state: `uploaded`
- SHA-256 digest reported by GitHub: `0c87d8fe9f3e0bb9800220d9e6845f7559b8ea10115b5b357607fcb4a1e4bd36`
- Download URL: https://github.com/ywtwb7469-cmyk/THE-LAST-SIGNAL/releases/download/asset-bundle-1/THE_LAST_SIGNAL_ASSETS.zip

The SHA-256 supplied by the user exactly matches the digest returned by GitHub's Release asset metadata. This confirms the published asset identity and upload metadata; it does not independently verify the ZIP's internal file list or extractability.

## Intake status

**Status: published; contents not yet inspected or imported.**

The connected GitHub repository interface can read repository text and Release metadata, but the available fetch route does not return binary Release asset bytes. A direct download attempt through the available runtime was not successful. Therefore this record deliberately does not claim that the archive has been opened, extracted, integrity-tested, licensed asset-by-asset, imported into Godot, or integrated into any chapter scene.

## Required next steps before integration

1. Obtain the actual archive bytes through a supported binary-download route.
2. List the archive contents without extracting over existing project files.
3. Identify the source pack and exact license for each asset family; preserve included LICENSE/COPYING/README files.
4. Reject duplicate files and any asset whose license or provenance cannot be established.
5. Inspect model formats, embedded textures, mesh/triangle counts, rigs, animation tracks, and texture resolutions.
6. Select only assets that fit the five-chapter visual direction and Android memory/performance budget.
7. Stage imports in isolated folders; do not overwrite existing scenes, models, or materials.
8. Only after the user declares the game content complete and authorizes bug testing, run the relevant import/scene validation. Do not start a bug-finding test cycle now.

## Existing project assets remain the current usable baseline

The repository already contains selected 1K PBR maps for concrete, asphalt, and painted metal, along with existing industrial GLBs and the Gobkit pack documented in `ASSET_SOURCES.md` and `ACQUIRED_ASSET_INTAKE_REVIEW.md`. The newly published bundle must be compared against those existing assets before adding anything, to avoid unnecessary duplication.

## Safety and preservation

- Do not delete the original Release asset.
- Do not replace existing chapter scenes merely because a similarly named asset appears in the bundle.
- Do not mark any new asset as integrated until its actual bytes, license, Godot import, and scene usage have been verified.
- No APK build or APK-producing workflow is part of this intake.
