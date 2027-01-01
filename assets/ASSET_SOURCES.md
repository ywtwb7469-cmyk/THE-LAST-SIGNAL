# Imported Art Assets and Provenance

These files are project-local copies of free assets. They are not generated placeholders.

## 3D models — Vuena CC0 Mega Starter

Source repository: https://github.com/Vuena/free-game-assets-mega-starter-cc0

License: CC0 1.0 Universal (public domain). The source repository includes the CC0 license and states that its GLB files may be used in personal and commercial projects without attribution.

Imported GLB files:
- `models/pickups/battery.glb` — PSX First-Person Items battery.
- `models/pickups/keycard.glb` — PSX First-Person Items keycard.
- `models/pickups/note.glb` — PSX First-Person Items paper note.
- `models/props/vhs_tape.glb` — PSX Horror Props VHS tape.
- `models/industrial/steel_barrel.glb` — Factory Simulator steel barrel.
- `models/interior/armchair.glb` — Modular Apartment Interior armchair.
- `models/interior/coffee_table.glb` — Modular Apartment Interior coffee table.
- `models/interior/table_lamp.glb` — Modular Apartment Interior table lamp.
- `models/props/wood_chair.glb` — PSX Horror Props Kit wooden chair.
- `models/props/wood_crate.glb` — PSX Horror Props Kit wooden crate.
- `models/props/candle.glb` — PSX Horror Props Kit candle.
- `models/props/wood_pallet.glb` — Factory Simulator wooden pallet.
- `models/props/jerry_can.glb` — Gas Station Simulator jerry can.
- `models/props/traffic_barrier.glb` — Factory Simulator traffic barrier.
- `models/props/traffic_cone.glb` — Gas Station Simulator traffic cone.
- `models/props/tire.glb` — Gas Station Simulator tire.
- `models/props/industrial_box.glb` — Factory Simulator closed storage box.
- `models/props/steel_bollard.glb` — Gas Station Simulator steel bollard.

Additional imported environment props:
- `models/props/archive_shelf.glb` — Store Simulator wall shelving, reused as a hospital/research archive shelf.
- `models/props/industrial_warning_sign.glb` — Factory Simulator industrial safety sign, reused as an abandoned-city warning sign.
- `models/props/abandoned_plant.glb` — Modular Apartment Interior small plant, reused as neglected hospital set dressing.
- `models/props/ceramic_mug.glb` — Modular Apartment Interior ceramic mug, used as research desk clutter.

## Character visual prototypes — not final art
Source repository: https://github.com/Vuena/free-game-assets-mega-starter-cc0

License: CC0 1.0 Universal. These low-poly characters are stored only as temporary scale and rig/style references; they are not the approved final designs and are not connected to the player, companion, enemy, or boss scenes.
- `models/character_reference/parham_placeholder.glb` — low-poly hero reference; not the approved Parham design.
- `models/character_reference/infected_placeholder.glb` — low-poly zombie reference; not a final infected design.
- `models/character_reference/security_sentinel_placeholder.glb` — low-poly robot reference; not a final Security Sentinel design.

## PBR surface textures — ambientCG

Source collection: https://github.com/zuujis-cc0
Original asset library: https://ambientcg.com

License: CC0 1.0 Universal. The selected mirror repositories each include the CC0 license. The project keeps the original asset family names for provenance.

Imported 1K JPG maps:
- Concrete002: color, OpenGL normal, roughness.
- Asphalt003: color, OpenGL normal, roughness.
- PaintedMetal002: color, OpenGL normal, roughness.

All imported maps are 1K resolution to keep memory and download size appropriate for an Android target. The chapter surface shader uses these maps for concrete/tile, asphalt, and painted-metal surface classes.

## Integration notes

- GLB models are instantiated in the chapter layout and selected story pickups.
- Story pickup visuals cover all 57 unique item IDs referenced by the five chapter scenes; the broken phone and story terminals use lightweight procedural meshes, with a cracked-screen detail on the phone and emissive screen/buttons/vents on terminals.
- PBR textures are sampled by `shaders/chapter_surface.gdshader`.
- Imported GLB assets and texture maps still require visual review in Godot on the target Android device before being considered final production art.
- Humanoid prototype scene meshes are wrapped in runtime joint pivots for shoulder/hip-based procedural locomotion, idle breathing, and stealth posture. Enemy, boss, and story-NPC material assignment resolves through those pivots to their visual meshes.
- Decorative imported GLB props have dynamic shadow casting disabled to reduce mobile rendering cost; structural chapter geometry retains its separately configured collision and shadow behavior.
- This repository update does not include final humanoid character models, final enemy/boss models, full environment kits, or skeletal animation replacements.

## Chapter visual implementation and remaining art work

Implemented in source:
- Five chapter-specific layout profiles: indoor metro, indoor hospital, open ruined city, underground research center, and memory archive.
- Procedural chapter dressing now adds deterministic wall fractures, exposed cable runs, fallen ceiling panels, damaged archive panels, city rubble slabs/rebar, wet-surface sheen and chapter-specific floor wear accents using shared low-cost materials and non-colliding meshes.
- Three accessible side rooms in each indoor chapter, with chapter-themed furniture and equipment.
- The city uses a cloudy western-sunset sky, no global fog, windblown dust, road debris, damaged building facades, and broken-window details.
- Chapter-specific concrete/tile/asphalt/painted-metal material profiles use the imported 1K PBR maps.
- Interior chapters use a maximum of five animated local lights; the open city uses its directional sunset light rather than extra point lights.
- Water uses animated waves, Fresnel edge tint, and direct-light specular highlights. Its mesh has an expanded culling margin so vertex-displaced wave crests are not prematurely clipped.
- True environment/mirror reflections are still not implemented. This project declares Godot 4.4 and uses GL Compatibility; the Godot 4.4 ReflectionProbe documentation lists Compatibility as unsupported. Newer Godot renderer documentation now lists ReflectionProbe support in Compatibility (limited to two probes per mesh), so an engine-version upgrade may offer a path without changing renderers. That upgrade and any probe setup still require a later Godot/device review; no renderer migration or engine-version change is made here.
- Humanoid actors currently use procedural primitive-mesh silhouettes with joint-pivot locomotion. These are implementation placeholders, not approved final character art or skeletal animation replacements.
- The Watcher boss now has layered emissive chest details and a lightweight per-instance pulse controller for its core, eyes and signal strips; this improves readability but does not replace a final authored boss model or animation rig.

Still not production-complete:
- Final Parham, Sara, Younes, Arman, Masked Man, enemy, and boss models.
- Full production environment kits and final room-by-room level art for all five chapters.
- Final rigged character skeletons and authored animation clips.
- Visual review and performance profiling on the target Android phone.


## Original chapter music loops

Five original, procedurally composed ambient loops are included for the Android game. Each is a 16-second, 22.05 kHz, 16-bit mono WAV designed as a low-intensity atmospheric bed and looped by AudioManager with the chapter transition fade:
- `audio/music/chapter_01_awakening.wav` — cold, low metro drone.
- `audio/music/chapter_02_silent_hospital.wav` — restrained clinical tension.
- `audio/music/chapter_03_forgotten_city.wav` — slightly warmer sunset atmosphere.
- `audio/music/chapter_04_last_signal_project.wav` — deeper underground research tone.
- `audio/music/chapter_05_truth.wav` — sparse, low-register memory-core ambience.

These are original in-project synthesized compositions, not third-party recordings. They are first-pass ambient beds; final mix review and any authored instrument/voice performances remain outstanding.


## Original sound effects

Original short-form WAV effects generated for this project (22.05 kHz, 16-bit mono):
- `audio/sfx/pickup.wav` — collected-item chime.
- `audio/sfx/terminal.wav` — terminal and interaction confirmation.
- `audio/sfx/flashlight.wav` — flashlight switch click.
- `audio/sfx/door.wav` — low mechanical door movement.
- `audio/sfx/footstep_concrete.wav` — dry floor footstep used for concrete, tile, stone and gravel placeholders.
- `audio/sfx/footstep_wet.wav` — wet-floor step.
- `audio/sfx/footstep_metal.wav` — metallic step.
- `audio/sfx/radio_static.wav` — radio interference texture, available to story interactions.

AudioManager loads these files when present and retains its generated fallback tones for other event types. These are first-pass synthesized effects and still need in-game mix and device review; character voice performances are not included.


## Newly acquired industrial candidates (31 Dec 2026)

The following files are now stored under `models/industrial/` (GitHub upload commit `83928f9a326a5bfefe64c7f4a7885265dfe04b89`):

- `abandoned-factory-building (2).glb` — Mint abandoned factory candidate; source page records CC0.
- `abandoned-warehouse-building.glb` — Mint abandoned warehouse candidate; source page records CC0.
- `industrial-metal-warehouse.glb` — Mint industrial metal warehouse candidate; source page records CC0.
- `gobkit-free-pack.zip` — Gobkit Free Minions archive; included license is CC0 1.0.

These are acquired candidates only. The three building files are static meshes; the Gobkit archive contains rigged/animated minion candidates but its motion data needs clip-range review before use. None is referenced by a gameplay scene yet. Do not treat this list as proof of Godot import success, final art approval, collision setup, or Android performance validation. Keep the Gobkit license file with any extracted models. Building source/license pages are recorded in `PRODUCTION_ART_ACQUISITION_PLAN.md`; preserve those records if the models are redistributed.


## Asset Bundle 1 — staged CC0 environment candidates (1 Jan 2027)

The Release archive was downloaded and verified through the GitHub Actions intake workflow. Selected license-documented GLB files are staged separately from live game assets:

- `models/candidates/asset_bundle_1/modkit_industrial/` — 38 modular industrial building/prop GLBs, accompanied by the source README and CC0 1.0 license.
- `models/candidates/asset_bundle_1/kenney_modular_buildings/` — 108 Kenney Modular Buildings 2.1 GLBs, accompanied by the included CC0 1.0 license and the referenced `Textures/colormap.png`.

These folders are candidate libraries only. No live chapter scene references them and they are not yet considered integrated production assets. The ModKit set is primarily relevant to Chapters 1 and 4; the Kenney building modules are primarily relevant to Chapter 3. See `ASSET_BUNDLE_1_REVIEW.md` and `ASSET_BUNDLE_1_CHAPTER_MAPPING.md` for the structural review, chapter mapping and remaining integration gates.

The separate 52-file Blender character archive and the three additional PBR texture families were intentionally excluded from staging because their exact source/license scope is not yet established. The two skinned base-character GLBs were also left outside the candidate runtime folder because they have no embedded animation tracks and are not approved final character designs.

The staging workflow does not modify chapter scenes, gameplay code, or APK settings. Godot import, collision, visual suitability and Android performance remain unverified.