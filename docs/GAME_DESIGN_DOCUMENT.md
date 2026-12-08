# SIGNAL 1984 — Game Design Document

> **Canon.** This document is the single source of truth for the story, characters, frequencies, asset IDs and story variables. Code and `.tres` files must conform to it. Changing the canon = edit this file first.

| | |
|---|---|
| **Genre** | Tactile Narrative Mystery / analog VR detective thriller |
| **Platform** | Meta Quest 2 (standalone), 72 FPS |
| **Location** | A single room: the control room of the **Korsør-7** relay station and lighthouse, North Sea |
| **Setting in time** | 12–18 November 1984 |
| **Length** | 7 days × 30–40 min ≈ 4 h |
| **3D characters** | None. Narrative delivered via reel-to-reel tapes, radio (speaker + microphone), teletype, paper notes |
| **Inspirations** | *Solaris* (Lem), *Papers, Please*, *Firewatch*, *Iron Lung*, 1980s analog horror |

---

## 1. Design pillars

1. **Touch instead of cutscenes.** Every piece of story information requires a physical action: inserting a tape, turning a dial, tearing off a printout, pressing the transmit button.
2. **Sound as image.** There are no characters on screen — we "see" people only through their voice, recording quality, static and band-pass filtering.
3. **Uncertainty, not a monster.** The anomaly does not attack. It is a mirror. The fear comes from what the player recognizes in it.
4. **One room, seven reveals.** The same room looks slightly different every day (weather outside the window, notes, faults, objects that have moved). Cheap to produce, powerful to experience.

---

## 2. World and backstory

### 2.1 Korsør-7 Station
An automated relay station, lighthouse and hydrographic post on a concrete platform at the edge of the North Sea shallows, roughly 90 km from the nearest land. Officially it belongs to the **Nordic Hydrographic Consortium (NHC)** — an international scientific body that measures tides, relays communications for fishing boats and maintains the navigation light.

The station has a crew of one: a technician on 6-week rotations. Supplies arrive by fishing boat.

**Control room (the only playable space):**
- main console: the **R-108 receiver** (88–108 MHz band, tuning dial, signal strength meter), the **service line microphone** to Central (fixed channel, transmit button), an **oscilloscope** connected to the hydrophones;
- **reel-to-reel tape recorder** (Play / Stop / rewind / speed 9.5 ↔ 4.75 cm/s / reverse);
- **teletype** (orders from Central, punched tape printouts);
- **radar screen** with a CRT tube;
- **fuse box** and power distribution board;
- **lighthouse panel** (lamp rotation, light code);
- **main transmitter desk** (anode indicator lights, power fuses) — behind a grille, opened with a key from Day 6;
- **telegraph key (Morse)** — bolted to the console, "unused for years";
- bunk, small table, mug, kettle, corkboard with Nowak's notes;
- a window looking out on the **empty lifeboat hanging from its davits** — the most important image in the game: Nowak vanished, but he did not sail away.

### 2.2 The station's true purpose (hidden by Central)
In 1979 the Korsør-7 hydrophones picked up a regular acoustic signal in the deep trench beneath the platform. After a few days it began to appear on the air as well — on the radio frequencies received by the station. Under military pressure, the Consortium classified the matter as **Program DEEP**.

Central discovered that the signal "learns" the operator: after a few days it begins to play back voices from his past. Instead of shutting the station down, Program DEEP deliberately staffs it with one technician after another — designated in documents as **K-1, K-2, K-3…** — and records their exposure. The goal is to understand how the signal acquires information and to exploit it militarily (eavesdropping, communication without a transmitter, influencing people).

- K-1 (1980) — discharged after a nervous breakdown.
- K-2 (1982) — died of a "heart attack" at the station.
- **K-3 — Eng. Henryk Nowak** (1983–1984) — missing. Lifeboat still in place.
- **K-4 — Marek** — the player.

### 2.3 The anomaly ("the Signal", "the Echo")
Not a monster, not a ghost. An **alien intelligence in the deep** to which human speech is incomprehensible. It tries to make contact the way the ocean does in *Solaris*: it reaches for whatever is strongest in the listener — memories, guilt, fear — and **reflects it** back. It has no intention of causing harm; it does not understand that it hurts.

Rules of the anomaly (canon for the writer):
1. It speaks only with what is already in the listener's memory (voices, songs, dates, phone numbers).
2. It cannot create anything new — **it can only reflect**. This is the key to the *Breakthrough* ending.
3. Its own "speech" is acoustic pulses in the hydrophones, grouped by the sequence **1-1-2-3-5** (the start of the Fibonacci sequence), repeated endlessly and cut off at 5 every time.
4. The longer the operator answers it, the more strongly he "attunes" (`signal_attunement`). In the end the operator can no longer tell himself apart from the Echo and walks out onto the gangway — that is how Nowak disappeared.
5. Every night at **03:00** the receiver switches itself on.

### 2.4 The protagonist — Marek Wolski (the player)
38 years old, a radio technician from Gdynia, hired by the NHC through the state foreign contracts bureau. He took the contract after his marriage to **Ewa** fell apart. He carries a childhood guilt: in 1971, on the beach at Orlowo, he was supposed to watch his 8-year-old brother **Tomek**, who drowned. The player never hears Marek speak "out loud" except in his reports — his thoughts are short lines in Dialogic (dialogue choices).

---

## 3. Voice characters (audio only)

| Character | Channel | Voice profile | Role |
|---|---|---|---|
| **Central Dispatcher** ("Shore Control", call sign *Dispatcher 4*) | service line (microphone/speaker), teletype | Woman or man, 50+, monotone, bureaucratic, never raises their voice. Speaks in set phrases: "Acknowledged. Please continue the procedure." | Bureaucratic antagonist. Conceals Program DEEP. Rewards obedience, logs every symptom. |
| **Eng. Henryk Nowak** | reel-to-reel tapes N-01…N-06 | 55, warm, precise engineer. From tape to tape: an ever faster pace, whispering, laughing for no reason; by the end his voice merges with the Echo. | Guide and warning. Shows where each path leads. |
| **Captain Olaf Brekke** (fishing boat "Albatros") | radio (R-108 band) | Norwegian, 60, broken English, bawdy and jovial, coughs; gulls and a diesel engine in the background. | Anchor of normality. The only person from "outside". Makes escape possible. |
| **The Signal / the Echo** | radio, hydrophones, eventually the tape recorder | Voices from Marek's past (Tomek, Ewa, his mother), later Nowak's, finally Marek's own. Always with artifacts: clipped syllables, loops, pitch shifts, silence in the wrong place. | Alien intelligence. A mirror. |

**Audio guidelines:** Central — clean signal, light 300–3000 Hz band-pass. Brekke — AM static, dropouts. Nowak — tape hiss, wow/flutter increasing day by day. Echo — too clean within the static, "as if recorded in this very room".

---

## 4. Gameplay loop (identical every day)

| Phase | Player action | Asset | Interaction (ID) |
|---|---|---|---|
| 1. Wake-up | gets out of the bunk, tears off the morning printout from the teletype | `dayXX_intro`, `teletype_dayXX` | — |
| 2. Maintenance | performs the day's technical task | `maintenance_task_id` | `<task_id>` |
| 3. Tape | finds and listens to Nowak's tape (optionally searches for the hidden clue) | `tape_id` | `tape:<tape_id>` |
| 4. Radio | tunes the R-108 to the day's frequency, listens to the transmission | `dayXX_radio` | `radio_tuned`, `transmission:dayXX_radio` |
| 5. Report | presses transmit on the service line, reports to Central — **the key choice of the day** | `dayXX_report` | `transmission:dayXX_report` |
| 6. Night | lies down in the bunk; the night event at 03:00, then the game saves | `dayXX_night` | — |

Rules:
- The report (5) becomes available only after phases 2–4.
- Hidden clues (`tape_clues_found`, `math_key_fragments`) are **optional** — the game can be completed without them, but they unlock endings.
- Night event at 03:00: the player can get up and listen to the radio (`signal_attunement +1`) or sleep through it (nothing).
- The player learns the day's frequency from a printout, a note or a tape — never from the UI.

---

## 5. Story variables

The variables exist **simultaneously** in Dialogic (conditions and choices in timelines) and in `GameState.flags` (saving, device logic, endings). Synchronization details: `CLAUDE.md`.

| Variable | Type | Range / start | Meaning |
|---|---|---|---|
| `current_day` | int | 1–7 / 1 | Day number (set by `DialogueBridge`) |
| `trust_central` | int | −5…+5 / 0 | Central's trust in Marek (obedience, reports that follow protocol) |
| `signal_attunement` | int | 0…10 / 0 | Attunement to the Echo (answering it, listening at night) |
| `tape_clues_found` | int | 0…7 / 0 | Hidden clues found (tapes + logbook) |
| `math_key_fragments` | int | 0…4 / 0 | Fragments of the mathematical key |
| `albatros_contact` | int | 0…3 / 0 | Relationship with Captain Brekke |
| `escape_arranged` | bool | false | Evacuation by fishing boat arranged (Day 5) |
| `nowak_fate_known` | bool | false | The player has read the memo about K-3 (Day 4) |
| `kept_logbook` | bool | false | The player kept Nowak's logbook (Day 1) |

### 5.1 Variable balance across the script
| Day | `trust_central` | `signal_attunement` | `tape_clues_found` | `math_key_fragments` | `albatros_contact` |
|---|---|---|---|---|---|
| 1 | sending the logbook +1 | — | keeping the logbook +1, N-01 clue +1 | — | conversation +1 (auto) |
| 2 | truth +1 / lie −1 | answering the Echo +1, night +1 | N-02 +1 | — | — |
| 3 | reporting the radar +1 / concealing −1 | answering "Tomek" +2 | N-03 +1 | oscilloscope +1 | — |
| 4 | confrontation −2 / silence 0 | no filter +1, night +1 | N-04 +1 | punched tape printout +1 | confiding +1 |
| 5 | reporting the boat +1 (cancels the escape) | answering "Ewa" +1 | N-05 +1 | reversed tape +1 | agreeing to evacuation +1 |
| 6 | accepting the order +1 / refusing −1 | talking to "Nowak" +2, night +1 | N-06 +1 | hydrophone diagnostics +1 | — |
| **max** | +5 | 10 | 7 | 4 | 3 |

---

## 6. Script — 7 days

ID convention: timelines `dayXX_intro|radio|report|night`, tapes `nXX`, printouts `teletype_dayXX`.

### Day 1 — "Taking Over" (12.11.1984, Monday)
- **Room state:** half-darkness, emergency power; on the table, things Nowak left behind: a mug with dried coffee, his glasses, the station logbook.
- **Technical objective:** `fuses_replaced` — replace 3 blown fuses in the distribution board (a drawer of spares, matching ratings per the labels). Restores power to the console, teletype and tape recorder.
- **Morning printout:** a welcome for K-4 (the player does not yet know what "K-4" means), procedures, and an order: "Transmit predecessor's logbook to Central via teletype." It also lists the supply vessel contact (fishing boat Albatros, R-108, 96.2 MHz); this is how the player learns the day's frequency.
- **Tape N-01 "Shift Handover" (September 1983):** Nowak matter-of-factly describes the duties: tide measurements, the 18:00 report, the lighthouse, the boat on Thursdays. In passing: "Interference at night at the top of the band — ignore it, it's Russian trawlers." **Hidden clue:** at the end of the tape, after 20 s of silence, someone (Nowak) says: "Three in the morning. Always three." (`tape_clues_found +1`).
- **Radio — 96.2 MHz — Capt. Brekke ("Albatros"):** welcomes the new man, jokes that Nowak "was talking to the fish", confirms deliveries on Thursdays. Asks whether Nowak left him a goodbye — they were friends. Marek answers with a flavour choice (no message / still looking); both options give only the automatic delta. (`albatros_contact +1`)
- **Key choice (report):** Central demands that Nowak's logbook be transmitted via teletype.
  - *Send the logbook* → `trust_central +1`. The logbook disappears (Marek puts the original in the box for the boat).
  - *Report that there is no logbook* → `kept_logbook = true`, `tape_clues_found +1`. The logbook stays in the drawer; its pages appear on the corkboard over the following days.
- **Night 03:00:** the receiver switches itself on; 4 s of static and a child's laughter. It switches off. (Day 1 — no choice.)

### Day 2 — "Static" (13.11)
- **Technical objective:** `oscilloscope_calibrated` — calibrate the oscilloscope: set two dials (gain, time base) so the reference sine wave lines up with the grid. From now on the oscilloscope displays the hydrophone signal.
- **Tape N-02 "Rhythm" (November 1983):** Nowak describes regular pulses in the hydrophones: "It's not whales. Whales don't count." Increasingly intrigued, still professional. **Hidden clue:** at 4.75 cm/s a whisper can be heard: "Don't tell them about the rhythm." (`tape_clues_found +1`)
- **Radio — 101.7 MHz — the Echo (first contact):** a fragment of a radio broadcast from the summer of 1971 (the fictional program "Summer on the Bay"), the sound of waves, a child laughing. At the end, a child's voice: "Marek, look!" The player can press transmit and answer "Who's there?" (`signal_attunement +1`) or retune the radio.
- **Key choice (report):** "Have you observed any unusual phenomena on the air?"
  - *Tell the truth* (the broadcast, the child's voice) → `trust_central +1`; Central: "Acknowledged. Do not respond to unidentified transmissions."
  - *Atmospheric interference* → `trust_central −1`; Central, after a pause: "Do not withhold data, K-4."
- **Night 03:00:** radio on 101.7; the same laughter, looping. Get up and listen → `signal_attunement +1`.

### Day 3 — "Ghost on the Radar" (14.11)
- **Technical objective:** `radar_aligned` — replace the radar tube and tune the antenna (azimuth slider) until the image sharpens. The radar shows a **vessel echo** 2 nmi from the platform, stationary, with no transponder. It vanishes after a minute.
- **Tape N-03 "Questions" (January 1984):** Nowak has heard the voice of his late wife. He starts a "math notebook". He has been counting the pulses. **Hidden clue:** Nowak dictates the numbers of the rhythm: "one, one, two, three, five… and it breaks off. It always breaks off at five." — the player hears this only by winding to the spot marked with felt-tip pen on the reel (`tape_clues_found +1`).
- **Key fragment 1:** after calibration the oscilloscope shows bursts of pulses. The player counts them and sets the pulse counter on the console to 5 (the value at which the rhythm breaks off) → `math_key_fragments +1`.
- **Radio — 104.3 MHz — the Echo as Tomek:** "Marek, you were supposed to watch me. The water's cold. Why didn't you come?" Answering ("I'm sorry, Tomek") → `signal_attunement +2`; retuning → 0.
- **Key choice (report):** Central asks unusually specific questions about the radar.
  - *Report the radar contact* → `trust_central +1`; Central: "That is a naval vessel. Do not log it." (a lie Marek can sense)
  - *Conceal it* → `trust_central −1`.
- **Night:** the radio is silent. Instead, there is a knocking at the window — the lifeboat's loose line in the wind. (No choice.)

### Day 4 — "The Teletype" (15.11, Thursday)
- **Technical objective:** `teletype_repaired` — repair the teletype: replace the ink ribbon and the paper roll, clean the punched tape reader.
- **Misrouted printout:** after the repair, the teletype prints an overdue internal Central memo never meant for the station: *"PROGRAM DEEP / KORSØR-7 / SUBJECT K-3 STATUS: ABSORBED. K-4 EXPOSURE PROCEEDING AS PLANNED. RESTRICT SUPPLIES."* → `nowak_fate_known = true`.
- **Tape N-04 "Mirror" (March 1984):** Nowak is obsessed. He plays prime numbers to the Echo — the Echo played them back in his own voice. "It reflects everything I know. You can't tell it anything it hasn't learned from me." Wow/flutter, laughter. **Hidden clue:** near the end, when Nowak falls silent, Central can be heard in the background through the speaker: "K-3, please continue." (`tape_clues_found +1`)
- **Key fragment 2:** Nowak's punched tape is stuck in the teletype reader. After the repair the player can print it: columns of numbers, including crossed-out primes and a note scrawled beside them: "DON'T REFLECT — FINISH IT?" → `math_key_fragments +1`.
- **Radio — 92.8 MHz — Capt. Brekke:** the delivery is postponed, a storm is coming. He asks: "You are okay, Marek? Henryk also say he is okay, before the end." The Echo starts cutting into the conversation (Ewa's voice repeating Brekke's words).
  - The player can engage the narrow-band filter (a dial) and cut out the Echo, or leave it (`signal_attunement +1`).
  - *Confide in Brekke* → `albatros_contact +1`.
- **Key choice (report):**
  - *Confront them with the memo* ("What is Program DEEP?") → `trust_central −2`; Central is silent for a long time, then: "The printout contained a transmission error. Destroy it."
  - *Stay silent* → `trust_central 0`; Marek pockets the printout (it appears on the corkboard).
- **Night 03:00:** radio on 92.8 — the Echo repeats in Brekke's voice: "You are okay, Marek?" Listen → `signal_attunement +1`.

### Day 5 — "The Storm" (16.11)
- **Room:** a storm, rain lashing the window, flickering light, the lifeboat swinging on its davits.
- **Technical objective:** `lamp_restored` — switch over to the backup generator (a sequence of 3 switches) and restore the lighthouse lamp's rotation (clutch lever). Without the light the boat cannot approach.
- **Tape N-05 "Albatros" (April 1984):** the last lucid tape. Nowak was planning to escape with Brekke but gave up: "It's almost speaking. I can't leave now." He describes the transmitter desk: "Pull the power fuses and cut the feeder — it'll go quiet. But it'll go quiet for them, too." **Hidden clue:** a few sentences at the end are reversed — played backwards: "Don't answer it. Finish it." (`tape_clues_found +1`, `math_key_fragments +1`)
- **Radio — 99.1 MHz — Capt. Brekke in the storm:** barely audible. He offers: on Day 7 at dawn he will come up to the platform if Marek signals with the lighthouse (three flashes). In the background, the Echo in Ewa's voice: "Don't leave me again."
  - *Arrange the evacuation* → `escape_arranged = true`, `albatros_contact +1`.
  - *Refuse* → nothing.
  - Answering "Ewa" → `signal_attunement +1`.
- **Key choice (report):** Central asks about "vessels in the vicinity of the platform".
  - *Report the Albatros* → `trust_central +1`, **`escape_arranged = false`** (Central forbids Brekke to approach).
  - *No vessels* → no change.
- **Night:** storm; the power goes out for 30 s. In the darkness the tape recorder plays a stretch of blank tape on its own — breathing. (No choice.)

### Day 6 — "The Depths" (17.11)
- **Room:** stillness after the storm, fog. More and more notes appear on the corkboard that the player never pinned up — in Nowak's handwriting (or his own?).
- **Technical objective:** `hydrophone_diagnosed` — diagnose the hydrophone array: switch through 6 channels, read them on the oscilloscope, find the faulty channel.
- **Key fragment 4:** on the working channels the Echo's rhythm goes past 5 for the first time — an incomplete, trembling burst appears, as if it were **waiting for the next number** → `math_key_fragments +1` (if the player counts it and writes it down).
- **Teletype order:** Central sends the key to the transmitter grille and the order for Day 7: "Procedure RESPONSE — transmit at full power on 88.1 MHz toward the deep, record operator's reaction." The relief crew will arrive on Day 8.
- **Tape N-06 "Undated":** a tape that was not there yesterday. Nowak's voice mixes with Marek's; they take turns speaking and finish each other's sentences. "The lifeboat's still there because I didn't need to row." **Hidden clue:** at 4.75 cm/s the recording date can be heard: "the seventeenth of November, nineteen eighty-four" — that is, today (`tape_clues_found +1`).
- **Radio — 106.6 MHz — the Echo as Nowak:** calm, friendly. "It doesn't mean any harm. It doesn't know any other way. Stay, Marek." Talking → `signal_attunement +2`; refusing → 0.
- **Key choice (report):**
  - *Confirm readiness for the procedure* → `trust_central +1`.
  - *Refuse / demand evacuation* → `trust_central −1`; Central: "Refusal noted. Evacuation is not possible before Day 8."
- **Night 03:00:** the radio whispers in Marek's own voice. Listen → `signal_attunement +1`.

### Day 7 — "The Response" (18.11, dawn → night)
- **Technical objective:** `transmitter_powered` — start up the main transmitter: the valve warm-up sequence, tuning the final stage (dial + anode current meter).
- **Tape M-07 "Marek":** a blank reel labeled in his own handwriting. The recording: Marek (the Echo) narrates Day 7 — before the player has lived it.
- **Radio — 88.1 MHz ("the bottom of the band") — the Echo in full chorus:** all the voices at once, then silence and only the rhythm 1-1-2-3-5.
- **Finale:** the player chooses a physical action (not just dialogue). Availability depends on the variables (section 7). The *Call of the Deep* ending is **forced** when `signal_attunement >= 10`.

---

## 7. Endings

Day 7 offers up to four actions. *The Obedient Cog* action is always available; the others only once their conditions are met. The player chooses one of the unlocked actions.

| # | Ending | Unlock condition | Physical action |
|---|---|---|---|
| 1 | **The Obedient Cog** | always available | carrying out Procedure RESPONSE and sealing the log (a stamp on the printout) |
| 2 | **Call of the Deep** | `signal_attunement >= 7` (forced at `>= 10`) | opening the door to the gangway and walking out into the fog |
| 3 | **Sabotage** | `escape_arranged == true` AND `albatros_contact >= 2` | pulling the power fuses + cutting the feeder + 3 flashes of the lighthouse |
| 4 | **Breakthrough** | `math_key_fragments == 4` AND `tape_clues_found >= 5` AND `3 <= signal_attunement <= 6` | keying the numbers **8** and **13** in Morse on 88.1 MHz |

### 7.1 The Obedient Cog
Marek transmits at full power. The Echo falls silent for a few minutes, then returns — louder. Central thanks him "for exemplary service". Epilogue (teletype printout, Day 8):
- `trust_central >= 2`: "K-4 transferred to Program DEEP Analysis Division. Promotion." Final sound: in an office on the mainland, the radio on Marek's desk switches itself on at 03:00.
- `trust_central < 2`: "K-4 relieved of duty. Evacuation on 19.11. Assigned to post K-5:…" — the player hears the name of the next technician and his voice testing the microphone. The loop continues.

**Takeaway:** a cover-up. The player survived, but nothing has changed.

### 7.2 Call of the Deep
Marek opens the door to the gangway. Fog. All the voices speak at once, then only Tomek: "Now you're watching." The screen fades to white. Epilogue: Day 8, the empty control room (the player as a disembodied point of view), the lifeboat still on its davits. The tape recorder starts recording by itself — this is the tape K-5 will find: Marek's voice, matter-of-fact, professional: "Shift handover…"

**Takeaway:** Marek becomes Nowak. The cycle is closed.

### 7.3 Sabotage
Marek pulls the power fuses, cuts the feeder, gives three flashes of the lighthouse. The Echo howls in every voice, then absolute silence — the first time in the game without static. The "Albatros" comes alongside the platform; Brekke's last transmission: "Jump in, Marek. Henryk, he would be happy." Epilogue: a teletype printout intercepted by the boat's radio — an NHC bulletin: "Korsør-7 station lost in storm. Operator K-4 missing."

**Takeaway:** freedom at the price of the truth — contact is severed, Program DEEP will bury it, and Marek is officially dead.

### 7.4 Breakthrough
Marek understands: the Echo cannot create anything that is not already in human memory — it can only reflect. But its own rhythm breaks off at 5 because it is waiting for an answer that **is not a reflection**. Marek keys **8** in Morse, then **13**. Silence. Then, for the first time, the Echo answers not with a borrowed voice but with a new sound — **21** — and with something that exists in no one's memory: a tone that resembles nothing at all. Tomek does not come back. Ewa does not come back. Only the rhythm comes back, longer and longer.

Central calls "K-4, respond!" — Marek switches off the service line. Epilogue: the teletype prints on its own, with no connection to the mainland, a sequence of numbers that never ends.

**Takeaway:** true contact. An ambiguous hope — as in *Solaris*.

---

## 8. Asset register (for production)

| Day | MHz | Task (`maintenance_task_id`) | Tape | Timelines | Printout |
|---|---|---|---|---|---|
| 1 | 96.2 | `fuses_replaced` | `n01` | `day01_intro/radio/report/night` | `teletype_day01` |
| 2 | 101.7 | `oscilloscope_calibrated` | `n02` | `day02_*` | `teletype_day02` |
| 3 | 104.3 | `radar_aligned` | `n03` | `day03_*` | `teletype_day03` |
| 4 | 92.8 | `teletype_repaired` | `n04` | `day04_*` | `teletype_day04` (+ DEEP memo) |
| 5 | 99.1 | `lamp_restored` | `n05` | `day05_*` | `teletype_day05` |
| 6 | 106.6 | `hydrophone_diagnosed` | `n06` | `day06_*` | `teletype_day06` (+ RESPONSE order) |
| 7 | 88.1 | `transmitter_powered` | `m07` | `day07_*`, `ending_cog`, `ending_deep`, `ending_sabotage`, `ending_breakthrough` | `teletype_day07` |

Optional interactions (they do not block the end of the day): `clue:n01`…`clue:n06`, `clue:logbook`, `key:oscilloscope`, `key:punch_tape`, `key:reverse_tape`, `key:hydrophone`. Device clues (`clue:nXX`, `key:*`) are counted by `GameState` when the interaction completes; `clue:logbook` is a report choice and is counted inside the `day01_report` timeline (`tape_clues_found += 1`), never emitted as an interaction, so it cannot be counted twice.

---

## 9. Tone, presentation, budget constraints
- Palette: muted console green, valve amber, concrete grey, the black of the window. Outside the window: a skybox + fog/rain changes per day (no water simulation).
- Sound is 60% of the budget. Voices: 4 actors (Central, Nowak, Brekke, Marek). Echo = processed recordings of the same actors + 2 additional voices (Tomek, Ewa).
- Zero character animation. Moving objects: the lifeboat (simple swaying animation), the lighthouse lamp, meter needles, tape reels.
- English is the primary language for all in-world text (printouts, notes) and voice-over; other languages are added later via Dialogic translation.
