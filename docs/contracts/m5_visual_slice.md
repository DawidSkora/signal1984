# M5 vertical slice: art direction, lighting, ambience (contract)

Pulled forward at the user's request after M3 (M4 content comes later). Quest 2, Mobile
renderer, 72 FPS. Everything below is shared interface: agents implement to it.

## Source assets
`/home/dawid/test/utilities/textures` holds CC0 packs (Quaternius Sci-Fi Essentials,
Kenney space/furniture kits). They are sci-fi themed, so only tileable surface detail is
used: Quaternius `T_Trim_03_BaseColor/Dark/Normal/ORM` (mottled grunge), downscaled to
1024² into `assets/textures/` with VRAM compression + mipmaps (ETC2/ASTC is on).
Colour comes from material tints (1980s marine palette: green-grey paint, dark
console enamel, warm wood, brass), not from the packs. Licence note:
`assets/textures/LICENSE.txt`.

## Materials (`assets/materials/`, StandardMaterial3D)
`mat_metal_wall`, `mat_floor`, `mat_ceiling`, `mat_console_dark`, `mat_desk_wood`,
`mat_glass_window`, `mat_led_green`, `mat_led_amber`, `mat_ocean` (ShaderMaterial,
`src/environment/ocean_waves.gdshader`), `mat_lighthouse_beam` (unshaded, additive).
Big surfaces: albedo only, `uv1_world_triplanar`. At most one transparent material in
view at a time besides the beam (the window pane). LED materials: `emission_enabled`,
energy > 1 so glow picks them up.

## Scripts
### `src/environment/lighthouse_beam.gd` — `class_name LighthouseBeam extends Node3D`
Attach to the rotating pivot. Rotates `rotation.y` 0→TAU with a looping linear Tween
(no `_process`).
- `@export var period_s: float = 11.0`
- `@export var active: bool = true`
- `@export var beam: Node3D` (cone mesh), `@export var spot: Light3D` (optional, no shadows)
- `func set_active(on: bool) -> void` — stops/starts the sweep, hides/shows beam + spot.
  GDD Day 5 (`lamp_restored`) will drive this in M4; nothing calls it yet.

### `src/environment/console_led_controller.gd` — `class_name ConsoleLedController extends Node`
- `@export var power_led: MeshInstance3D`, `@export var signal_led: MeshInstance3D`
- `@export var pulse_period_s: float = 2.4`, `pulse_min_energy: float = 0.8`,
  `pulse_max_energy: float = 2.0`, `locked_energy: float = 2.5`,
  `flicker_step_s: float = 0.07`
- `_ready`: duplicates each LED's `material_override` (StandardMaterial3D) so animation
  never touches the shared resource. Animates `emission_energy_multiplier` with Tweens.
- Listens: `power_changed(false)` → both LEDs 0 and tweens stopped; `power_changed(true)`
  → power LED pulses. `frequency_locked` → signal LED steady `locked_energy`;
  `frequency_lost` → 0. `radio_transmission_started` → signal LED flickers until
  `radio_transmission_ended` → back to locked/off. Unpowered wins over everything.
- `@export var start_powered: bool = true` (title screen before any power event).
- Public for tests: `get_power_energy() -> float`, `get_signal_energy() -> float`.

### `src/environment/ocean_waves.gdshader`
`shader_type spatial; render_mode unshaded` (or lambert, specular_disabled), fog kept.
Vertex: 2–3 summed sine waves on TIME. Fragment: deep → crest colour by height, foam
streaks above a threshold. Uniforms: `deep_color`, `crest_color`, `foam_color`,
`wave_height`, `wave_length`, `wave_speed`, `foam_threshold`. No screen/depth textures.

### `src/audio/ambient_soundscape.gd` — `class_name AmbientSoundscape extends Node`
- `@export var window_player`, `hum_player`, `relay_player: AudioStreamPlayer3D`
- `@export var window_bus: StringName = &"AmbienceWindow"`, `window_cutoff_hz: float = 900.0`
- `@export var start_powered: bool = true`
- `_ready`: `AudioBusUtil.ensure_lowpass_bus(window_bus, window_cutoff_hz)` and routes
  `window_player` to it; window loop always plays. Hum (50 Hz transformer, under the
  console) and relay tick (wall) play only while powered (`power_changed`).
### `src/core/audio_bus_util.gd`
Add `static func ensure_lowpass_bus(bus_name: StringName, cutoff_hz: float) -> int`
(creates the bus once, one `AudioEffectLowPassFilter`, sends to Master; idempotent).

Knob clicks: already in `radio_tuner.gd` (`tick_player`, one per dial step); only the
placeholder sound gets a more mechanical click.

## Audio placeholders (`tools/audio/gen_m5_placeholders.py`, mono 22.05 kHz 16-bit, looped via `smpl`)
`amb_wind_waves_loop.wav` (~8 s), `amb_transformer_hum_loop.wav` (50 Hz + harmonics,
whole cycles), `sfx_relay_tick.wav` (short, a script/AudioStreamPlayer loops it at ~1 s
by being a 1.0 s loop with the click at the start), new `sfx_radio_tick.wav`.

## Scene (`scenes/main/main.tscn` + prefabs)
- WorldEnvironment: background `#050a12`, depth fog matched to it, glow on (subtle,
  hdr threshold ~1.0), ambient low and cold. Glow is measured on the headset; it is
  dropped if 72 FPS does not hold (CLAUDE.md bans post-processing by default).
- Lights, all `shadow_enabled = false`: `Moonlight` DirectionalLight3D `#3a6ea5`,
  bake STATIC, from the window side; `DeskLamp` OmniLight3D `#ff9d3b`, `omni_range 2.5`,
  over the console, bake DYNAMIC (RoomPowerLights dims it when unpowered; the moon is
  not power-switched). Lighthouse spot: bake DISABLED.
- `LightmapGI` (low quality, 2 bounces, denoiser) — baked by the user in the editor.
  Static meshes get `add_uv2 = true`; meshes of pickables and moving parts get
  `gi_mode = dynamic`.
- East wall split around a real window opening (frame + glass pane); ocean plane far
  below (`scenes/prefabs/ocean.tscn`); lighthouse tower pivot outside with beam cone +
  spot (`scenes/prefabs/lighthouse_beam.tscn`) so the sweep crosses the window every
  ~11 s.
- Radio prefab gets `PowerLed` (amber) and `SignalLed` (green) meshes + a
  `ConsoleLedController`.
- `scenes/prefabs/ambient_soundscape.tscn`: controller + 3 AudioStreamPlayer3D, placed
  in main: window player at the window, hum under the desk, relay on a wall.
