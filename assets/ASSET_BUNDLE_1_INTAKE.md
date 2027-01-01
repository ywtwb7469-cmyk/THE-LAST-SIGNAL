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

## Intake workflow — completed

The manual workflow `Asset Bundle 1 - Extract and Inventory` completed successfully.

- Workflow run ID: `53119395742`
- Run URL: https://github.com/ywtwb7469-cmyk/THE-LAST-SIGNAL/actions/runs/53119395742
- Archive download: successful
- Published SHA-256 verification: successful
- ZIP integrity check: successful
- Extraction: successful
- Manifest creation and artifact upload: successful
- Retrieved artifact: `asset-bundle-1-inspection`

The manifest contains **1,001 file entries**. This confirms that the archive was downloaded, integrity-checked and extracted by the runner. The manifest is a file inventory, not a Godot import or runtime validation.

## Initial structural findings

The inventory includes:

- 187 GLB files
- 263 FBX files
- 226 PNG files
- 108 OBJ and 108 MTL files
- 23 JPG files
- 22 Python scripts
- 6 EXR files
- 9 Blend files
- Other documentation and interchange formats

The GLB structural scan found 185 static, non-animated GLBs and two skinned male/female base-character GLBs with no embedded animation tracks.

Identified asset families include:
- A 38-mesh modular industrial building/prop kit with an included CC0 1.0 license.
- A Kenney Modular Buildings 2.1 set with an included CC0 1.0 license.
- Quaternius Universal Base Characters standard male/female GLBs, documented as CC0 1.0.
- A separate nested archive of 52 Blender character files whose license scope is not yet established by the available documentation.
- Three apparent 2K PBR texture families whose individual source/license mapping still needs confirmation.

Detailed findings, duplicate handling, license gates and recommended selection order are recorded in [ASSET_BUNDLE_1_REVIEW.md](ASSET_BUNDLE_1_REVIEW.md).

## Required next steps before integration

1. Map candidate models to the environment needs of the five chapters.
2. Select only suitable GLB files; avoid importing duplicate FBX/OBJ/GLB variants.
3. Preserve the two non-identical variants among the duplicate industrial GLB sets until their differences are intentionally resolved.
4. Confirm provenance and license scope for the separate 52-file Blender character archive and the three PBR texture families.
5. Compare texture candidates against existing project textures to avoid duplication.
6. Stage only selected, license-cleared files in isolated project asset folders; do not overwrite existing scenes or assets.
7. Record source, license, selected file path, target chapter, import settings and integration status for each accepted asset.

## Existing project assets remain the current usable baseline

The repository already contains selected 1K PBR maps for concrete, asphalt and painted metal, along with existing industrial GLBs and the Gobkit pack documented in `ASSET_SOURCES.md` and `ACQUIRED_ASSET_INTAKE_REVIEW.md`. The new bundle must be compared against those assets before anything is added.

## Safety and preservation

- Do not delete the original Release asset.
- Do not replace existing chapter scenes merely because a similarly named asset appears in the bundle.
- Do not mark an asset as integrated until its actual bytes, license, Godot import and scene usage have been verified.
- Do not start bug-finding tests until the user declares the game complete and asks to begin that phase.
- No APK build or APK-producing workflow is part of this intake.
