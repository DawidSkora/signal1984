# Signal 1984 - Audio spec

## Buses (created at runtime by `AudioBusUtil`)
Master <- Radio, Tape, Line, Ambience, SFX

| Bus | Purpose |
|---|---|
| Radio | Tuned broadcasts and static; band-pass filter driven by `TunerConfig`. |
| Tape | Cassette/reel playback; band-pass per `TapeData`. |
| Line | Service-line speaker (intercom, Central's calls). |
| Ambience | Room and building loops. |
| SFX | Switches, ticks, handling noises. |

## Voice character (GDD section 3)
- Central: clean, band-limited 300-3000 Hz.
- Brekke: noisy AM with dropouts.
- Nowak: tape hiss with wow/flutter growing per day.
- Echo: suspiciously clean inside the static.

## File naming (English only)
- `vo_<character>_<timeline>_<nn>.ogg`
- `sfx_<device>_<action>.wav` (loops end in `_loop`)
- `amb_<name>_loop.ogg`
- `tape_<tape_id>.ogg`

Voice and long files: Ogg Vorbis. Short SFX: WAV. Placeholders: 22050 Hz mono 16-bit WAV in `assets/audio/placeholder/`.

## Quest budget
At most ~12 simultaneous voices. Prefer `AudioStreamPlayer3D` with `attenuation_filter_cutoff_hz` over extra bus effects.

## Looping
`*.import` files are not committed, so loops MUST carry `smpl` loop points inside the WAV (Godot's "Detect From WAV" reads them). Ogg loops need loop enabled in import settings once real files exist.

## Placeholders to replace with real recordings
- `sfx_radio_static_loop.wav` - real radio static (loop with `smpl`/Ogg loop).
- `sfx_radio_tick.wav` - real tuner detent click.
- `tape_n01_placeholder.wav` - Nowak's N-01 handover tape (becomes `tape_n01.ogg`).
- All `vo_*` lines, ambience and the Echo/Brekke processing are still to be recorded.
