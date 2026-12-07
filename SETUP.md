# SETUP — pierwsze uruchomienie w edytorze Godot

Wymagania: **Godot 4.3+ (wersja standardowa, nie .NET)**, JDK 17, Android SDK, Quest 2 w trybie deweloperskim.

## 1. Otwarcie projektu
1. Godot → *Import* → wskaż `project.godot` → *Import & Edit*.
2. Przy pierwszym imporcie pojawią się ostrzeżenia `DialogueBridge: Dialogic autoload not found` — to normalne, dopóki nie zainstalujesz Dialogica.

## 2. Wtyczki (AssetLib — zakładka na górze edytora)
Instaluj każdą do `addons/` (domyślna ścieżka), **odznacz** przy instalacji foldery demo/samples, jeśli są oferowane.

1. **Godot XR Tools** (`godot-xr-tools`, wersja dla Godot 4) → *Project → Project Settings → Plugins* → włącz **Godot XR Tools**.
2. **Godot OpenXR Vendors** (`godot-openxr-vendors`, wersja zgodna z Twoim Godot) → zrestartuj edytor (*Project → Reload Current Project*).
3. **Dialogic 2** (`dialogic`) → *Plugins* → włącz **Dialogic** → zrestartuj edytor. Wtyczka sama doda autoload `Dialogic`.
   - W zakładce *Dialogic → Variables* utwórz zmienną `day` (int).
   - Utwórz timeline o nazwie `day01_radio` (używa go `data/days/day_01.tres`).
4. Upewnij się, że w *Project Settings → Autoload* kolejność to: `GameEvents`, `GameState`, potem `Dialogic`.

## 3. Eksport na Quest 2
1. *Editor → Manage Export Templates* → *Download and Install*.
2. *Editor → Editor Settings → Export → Android*: ustaw `Java SDK Path` i `Android SDK Path` (debug keystore Godot generuje sam).
3. *Project → Export* → preset **Meta Quest 2** jest już przygotowany (`arm64-v8a`, XR Mode = OpenXR, Meta plugin włączony).
   - Jeśli eksporter zgłosi brakujące opcje vendors plugin lub wymagany Gradle build: *Project → Install Android Build Template* i zaznacz `Use Gradle Build`.
4. Podłącz gogle przez USB → ikona Androida (*Remote Deploy*) w prawym górnym rogu edytora.

## 4. Scena gracza (`scenes/prefabs/player.tscn`)
Nie piszemy własnego gracza — składamy go z xr-tools (ścieżki mogą się minimalnie różnić między wersjami wtyczki):
1. Nowa scena, root `XROrigin3D` (nazwa `Player`). Dzieci:
   - `XRCamera3D`
   - `XRController3D` `LeftHand` (tracker `left_hand`) i `RightHand` (tracker `right_hand`)
2. Pod każdym kontrolerem dodaj instancje z `addons/godot-xr-tools/`:
   - `hands/scenes/lowpoly/left_hand_low.tscn` / `right_hand_low.tscn`
   - `functions/function_pickup.tscn` (chwytanie)
   - `functions/function_pointer.tscn` tylko w prawej ręce (UI `Viewport2Din3D`)
   - `functions/movement_direct.tscn` (lewa ręka) i `functions/movement_turn.tscn` (prawa, snap turn — mniej choroby lokomocyjnej)
3. Pod `XROrigin3D` dodaj `player/player_body.tscn`.
4. Zapisz jako `scenes/prefabs/player.tscn`.

## 5. Podpięcie w `scenes/main/main.tscn`
1. Dodaj instancję `addons/godot-xr-tools/xr/start_xr.tscn` (**StartXR**) → `Target Refresh Rate = 72`.
2. Dodaj instancję `scenes/prefabs/player.tscn`.
3. Dodaj podłogę (`StaticBody3D` + `CollisionShape3D`), żeby `PlayerBody` miał na czym stać.
4. Uruchom na goglach — powinieneś stać w pustym pokoju z rękami.

## 6. Prefaby urządzeń (kiedy przyjdzie pora)
- **Radio:** pokrętło z xr-tools (`XRToolsInteractableHinge` + `XRToolsInteractableHandle` — wzoruj się na przykładzie z demo xr-tools). Obok węzeł `Node` ze skryptem `src/interactables/radio_tuner.gd`: przypisz `hinge`, dwa `AudioStreamPlayer3D` (szum, tick) i zasób `TunerConfig` (`data/tuners/*.tres`). **Limity kąta hinge muszą równać się `min/max_angle_deg` w TunerConfig.**
- **Magnetofon:** `XRToolsSnapZone` na kasetę + dwa `XRToolsInteractableAreaButton` (Play/Stop) + `AudioStreamPlayer3D`; węzeł ze skryptem `src/interactables/tape_player.gd`, przypisz eksporty. Każda kaseta (pickable) dostaje w Inspectorze *metadane* `tape_data` typu `TapeData`.
- Busy audio `Radio` i `Tape` z filtrem band-pass tworzą się same w runtime.
