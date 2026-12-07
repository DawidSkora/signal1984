# Signal 1984 — VR Tactile Narrative Mystery (Godot 4 / Meta Quest 2)

Zasady obowiązujące w KAŻDEJ sesji pracy nad tym projektem. Czytaj przed pisaniem kodu.

## Stack i platforma
- **Silnik:** Godot 4.3+, wyłącznie GDScript (bez C#, bez GDExtension własnego autorstwa).
- **Platforma:** Meta Quest 2 — Android, `arm64-v8a`, OpenXR (`godot-openxr-vendors`).
- **Renderer:** `Mobile` — nigdy `Forward+` ani `Compatibility`.
- **Wtyczki (w `addons/`, instalowane ręcznie — patrz `SETUP.md`):**
  - `godot-xr-tools` — gracz, ręce, ruch, chwytanie, `XRToolsInteractableHinge` / `XRToolsInteractableSlider`, przyciski, snap zones, `Viewport2Din3D`.
  - `dialogic` (Dialogic 2) — timeline'y rozmów radiowych, zmienne fabularne.
  - `godot-openxr-vendors` — loader OpenXR dla Meta.

## Budżet wydajności (krytyczne): stałe 72 FPS na XR2
- Brak dynamicznych cieni w runtime. Oświetlenie wypiekane (LightmapGI) lub `light_bake_mode = Static`; `shadow_enabled = false`.
- Brak ciężkich shaderów przezroczystości, refrakcji, SSR/SSAO/SDFGI/volumetric fog, post-processingu.
- MSAA 3D = 2x, bez TAA/FXAA. Tekstury ETC2/ASTC.
- Rigidbody tylko tam, gdzie jest niezbędne (np. luźny przedmiot do rzucenia). Pokrętła, suwaki, przyciski = mechanizmy xr-tools, nie fizyka.
- Brak `_process` / `_physics_process` jeśli wystarczy sygnał. Żadnego odpytywania stanu co klatkę.
- Physics ticks = 72 (zsynchronizowane z odświeżaniem gogli).
- Draw calls: współdzielone materiały, atlasy tekstur, MultiMesh dla powtórzeń.

## Ekonomia kodu
- **Nie duplikujemy funkcji `godot-xr-tools` ani `dialogic`.** Zakaz pisania własnego: grab/pickup, ruchu gracza, teleportu, obrotu pokrętła, suwaka, przycisku, snap zone, UI w 3D, systemu dialogów/zmiennych fabularnych, inicjalizacji XR (`StartXR`). Nasze skrypty to *komponenty* podpinane pod węzły wtyczek (przez sygnały).
- **Max ~200 linii na plik `.gd`.** Jeśli rośnie — podziel na mniejsze komponenty.
- **Data-driven:** zawartość (dni, taśmy, stacje, częstotliwości) w zasobach `Resource` (`.tres`) w `data/`. Kod nie zawiera fabuły, ID timeline'ów ani numerów dni.
- Skrypty mają parsować się **bez zainstalowanych wtyczek**: węzły wtyczek eksportuj jako `Node3D`/`Node` i łącz się przez `connect(&"signal_name", ...)` po `has_signal()`. Do Dialogica odwołuje się WYŁĄCZNIE `src/core/dialogue_bridge.gd` (runtime lookup `/root/Dialogic`).

## Komunikacja: EventBus
- Wszystkie urządzenia komunikują się przez autoload `GameEvents` (`src/autoload/game_events.gd`) — tylko sygnały, zero logiki i stanu.
- Urządzenia nie trzymają referencji do siebie nawzajem. Bezpośrednie referencje (`@export`) wolno tylko w obrębie jednego prefaba (np. `RadioTuner` → hinge tego samego radia).
- Przepływ przykładowy: hinge → `RadioTuner` → `GameEvents.frequency_changed` → `DayManager` (sprawdza `DayConfig`) → `GameEvents.radio_transmission_requested` → `DialogueBridge` → Dialogic → `GameEvents.radio_transmission_ended` → `DayManager`.
- Nowy sygnał = dopisz go w `game_events.gd` z `@warning_ignore("unused_signal")` i krótkim komentarzem.
- Konwencja ID interakcji (`StringName`): `radio_tuned`, `transmission:<timeline_id>`, `tape:<tape_id>`, inne własne w snake_case.

## Stan i zapis
- `GameState` (autoload) — postęp (indeks dnia, ukończone interakcje, flagi) w `user://savegame.save` (`ConfigFile`). Przy zmianie formatu podbij `SAVE_VERSION`.
- Zmienne fabularne żyją w Dialogicu, nie w `GameState`.

## Konwencje nazewnictwa
- Pliki i foldery: `snake_case` (`radio_tuner.gd`, `day_01.tres`, `tape_player.tscn`).
- Zmienne, funkcje, sygnały: `snake_case`; prywatne z prefiksem `_`. Stałe: `UPPER_SNAKE_CASE`.
- Klasy (`class_name`), węzły w scenach, enumy: `PascalCase` (`RadioTuner`, `DayManager`, `State.ACTIVE`).
- Autoloady: `PascalCase` (`GameEvents`, `GameState`).
- Pełne typowanie statyczne wszędzie (`var x: float`, `-> void`, typowane tablice `Array[StringName]`, typowane pętle). Ostrzeżenia `untyped_declaration` / `unsafe_*` są włączone — nie ignoruj ich.
- Kolejność w pliku: `class_name`, `extends`, docstring `##`, enumy, sygnały, stałe, `@export`, zmienne publiczne, prywatne, `_ready`, metody publiczne, prywatne, callbacki `_on_*`.

## Struktura
```
src/autoload/      singletony (GameEvents, GameState)
src/core/          systemy bez reprezentacji 3D (DayManager, DialogueBridge, utils)
src/interactables/ komponenty urządzeń (RadioTuner, TapePlayer, ...)
src/resources/     definicje klas Resource (DayConfig, TapeData, TunerConfig)
src/ui/            skrypty UI dla Viewport2Din3D
data/              instancje .tres (dni, taśmy, konfiguracje tunerów)
scenes/main/       sceny główne
scenes/prefabs/    prefaby (gracz, radio, magnetofon, konsola)
assets/audio|models
addons/            wtyczki zewnętrzne — NIE edytujemy ich kodu
```

## Czego nie robić
- Nie edytuj plików w `addons/`.
- Nie zmieniaj renderera, MSAA ani ustawień XR w `project.godot` bez wyraźnej prośby.
- Nie dodawaj singletonów poza `GameEvents`, `GameState` (+ `Dialogic` dodawany przez wtyczkę).
