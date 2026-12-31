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
- PBR textures are sampled by `shaders/chapter_surface.gdshader`.
- Imported GLB assets and texture maps still require visual review in Godot on the target Android device before being considered final production art.
- Humanoid prototype scene meshes are wrapped in runtime joint pivots for shoulder/hip-based procedural locomotion, idle breathing, and stealth posture. Enemy, boss, and story-NPC material assignment resolves through those pivots to their visual meshes.
- Decorative imported GLB props have dynamic shadow casting disabled to reduce mobile rendering cost; structural chapter geometry retains its separately configured collision and shadow behavior.
- This repository update does not include final humanoid character models, final enemy/boss models, full environment kits, or skeletal animation replacements.
