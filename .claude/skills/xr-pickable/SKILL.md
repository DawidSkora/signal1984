---
name: xr-pickable
description: Rules for grabbable objects, snap zones and resting physics in Signal 1984 (xr-tools pickables on GodotPhysics, Quest export). Use when adding or fixing anything the player picks up, holds, passes between hands or puts down (printouts, fuses, tapes, mugs).
---
# /xr-pickable

Lessons paid for in headset tests. Follow them before trying anything else.

## Prefabs and the Quest export
- **Overrides of children of an instanced scene are lost in the Quest export.** A `[node name="X" parent="Instance" index=...]` without a type works in the editor and silently disappears on device (that is how a printout lost its collision shape and became ungrabbable).
- So: make each variant an **inherited prefab** (`printout.tscn`, `fuse.tscn`) and override only **root** properties per instance (transform, visible, metadata). Adding new typed child nodes under an instance is fine.
- After editing scenes, run `git diff scenes/main/main.tscn | grep '^+\[node.*index='` and remove any such override.

## Collision that rests well (GodotPhysics3D, default engine)
- Thin box colliders sink ~1 cm (contact_max_allowed_penetration 0.01), slide off edges and jitter. Use **several small `SphereShape3D` contacts** in the object's plane instead: 9 spheres r 0.006 for an A4 sheet (corners, edge centres, middle), 5 spheres r 0.0075 for a tape reel.
- Add a no-bounce `PhysicsMaterial`, some linear/angular damp, `continuous_cd = true` for thin, light objects (mass ~0.05).
- Every surface the player can put things on needs a `StaticBody3D` collider. Mesh-only devices (radio, deck, terminal, microphone) let objects fall through.
- Jolt was tried and was worse here. Don't switch engines.
- Check rest heights headless: drop the object over each surface and print the final y.

## xr-tools pickable settings
- `release_mode = 0` means UNFROZEN (falls when released); `second_hand_grab = 1` means SWAP (pass between hands).
- `picked_up` also fires for snap-zone pickups. Test a hand pickup with `get_picked_up_by().is_xr_class("XRToolsFunctionPickup")`.
- Grab points use the aim convention: the palm sits at (+-0.02, -0.05, +0.10) from the point. To hold a sheet by its side edges inside the closed hand use (0.095, 0.05, -0.1) for the right hand and (-0.095, 0.05, -0.1) for the left.
- Verify grab poses headless with fake trackers: `XRControllerTracker.new()`, name `right_hand`/`left_hand`, set `hand`, `XRServer.add_tracker`. Move the XROrigin, not the hand.

## Snap zones
- `snap_require` with a group name (`printout`, `fuse`), `grab_distance` 0.12–0.2. `pick_up_object(target)` places an object in code.
- A disabled snap zone refuses both hand grabs and captures. Disable a "home" holder after the player takes the object, or it re-captures the object they try to put down next to it.
- Return-to-holder logic only for real drops (e.g. fell more than 0.6 m below the holder), with an `is_instance_valid`/`is_inside_tree` guard after awaits.
- Do not add trays or holders when the object can rest on furniture; the player prefers free placement.

## .tscn transforms
`Transform3D(a, b, c, d, e, f, g, h, i, ox, oy, oz)`: the 9 numbers are basis **rows** (the x axis is a, d, g). Misreading them as columns inverts rotations.

## Readable text on objects
Label3D with the MSDF font `assets/fonts/DejaVuSansMono_msdf.ttf` (msdf + mipmaps), `alpha_cut = 1`, offset ~3 mm off the surface to avoid z-fighting.
