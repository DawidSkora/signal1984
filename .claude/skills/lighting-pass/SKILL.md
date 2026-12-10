---
name: lighting-pass
description: Lighting, materials, textures and environment for Signal 1984 on Quest 2 - power-driven lights, darkness design, bake modes, no shadows/post-processing, picking textures from the user's asset packs. Use for any art, lighting or atmosphere change.
---
# /lighting-pass

## Mood (user decisions)
- **Before the fuses are repaired the room is very dark, barely visible.** Screen text and LEDs (emission) stay readable. The printout is readable only under the window moonlight or the desk lamp.
- After repair the power turns on a ceiling light and the desk lamp, so the change is obvious.
- Cold moon `#3a6ea5` through the window, warm lamp `#ff9d3b` over the console, background `#050a12`.

## Power-driven lights
- `RoomPowerLights` (src/interactables) sets `light_energy` on `power_changed`. One node per energy pair: `Room/RoomPowerLights` → DeskLamp (1.6 / 0.15), `Room/CeilingPowerLights` → CeilingLight (1.6 / 0.0).
- Power-switched lights use `light_bake_mode = 2` (Dynamic); baking them would freeze the lit state. Moon lights are Static (1), the lighthouse spot Disabled (0).
- Darkness comes from low `ambient_light_energy` (~0.06) and a weak global moon; a local `WindowMoonlight` spot lights the window area.

## Quest 2 rules (72 FPS)
- `shadow_enabled = false` on every light. No SSR, SSAO, SDFGI, volumetric fog, TAA/FXAA.
- **Keep `glow_enabled = true`.** With glow off, the Quest build (Godot 4.7.2 Mobile + OpenXR, depth fog, MSAA 2x) showed a correct image for ~1 s and then each frame became one flat colour ("1000x zoom") at a steady 72 FPS. Glow on renders correctly. Don't turn glow off without a headset test.
- Quest screenshots taken every few seconds show the previous capture's toast as a black rectangle near the top. That rectangle is not part of the scene.
- Static room meshes get `add_uv2 = true` for `LightmapGI`; movable/prefab meshes `gi_mode = 2`. Baking is a manual editor step (select `Room/LightmapGI`, Bake Lightmaps, commit the `.lmbake`): tell the user.
- Albedo only on large surfaces (no normal/ORM maps), textures at most 1024² VRAM-compressed, shared materials in `assets/materials/mat_*.tres`.
- Measure with `/quest-deploy` while the headset is worn.

## Textures from the user's packs
- Packs live in `/home/dawid/test/utilities/textures`. Read each pack's licence (CC0 Kenney/Quaternius so far) and preview image before choosing; copy only the files used, downscaled, plus a licence note.
- So far most packs are models in sci-fi or cartoon styles (Kenney space, furniture, watercraft; Quaternius ships, sci-fi essentials). Only the Quaternius `T_Trim_03` grunge texture fits the 1980s look; colour comes from material tints.
- Low-poly models need a matching low-poly style; don't mix a cartoon prop into the room without asking.

## Window, sea, lighthouse
- The east wall is split into 4 pieces around a 1.2 x 0.9 m opening; keep the collision pieces in step.
- Ocean: `ocean_waves.gdshader` on a 400 m plane, unshaded. Lighthouse: `LighthouseBeam` sweeps a short additive cone (~21 m, so it does not enter the room) every ~11 s; `set_active` is for GDD Day 5.
