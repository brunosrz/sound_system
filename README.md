# SoundSys

SoundSys is the demo audio helper for short interface and gameplay sound effects.
The Ability System demo currently ships without music; its library contains UI SFX only.

## Scope in this demo

The add-on initializes a dedicated `SFX` bus and a small pool of audio players.
It resolves sounds from a resource manifest, selects one variant, and plays it.
No music file is included, indexed, loaded, or connected to the project scene flow.
The former music volume control and music bus were removed from the demo settings.
The project master volume starts at 50 percent; the SFX control remains independent.

## Setup

Enable the SoundSys editor plugin from Project Settings, Plugins.
The plugin registers the `SoundSys` autoload with `scenes/sound_sys.tscn`.
The autoload scene references `scripts/sound_sys.gd` and `resources/audio_manifest.tres`.
The scene manager emits `request_audio_start` after the menu scene becomes ready.
That signal builds the SFX bus and initializes the audio player pool once.

## Playing a sound

```gdscript
SoundSys.play_sfx_requested.emit("ui_click", "SFX", self)
```

The first argument is the stable key from `AudioManifest.sfx_data`.
The second argument selects an existing audio bus, normally `SFX`.
The optional manager node is contextual data for callers that need attribution.
The signal handler ignores invalid keys and returns without raising a runtime error.

## Manifest structure

`AudioManifest` stores a dictionary from keys to arrays of resource UIDs.
A key can have one sound or several variants to reduce repetition.
`audio_manifest.tres` is the demo's checked-in manifest resource.
UIDs are resolved through Godot's resource database at playback time.
The source media files and their `.import` metadata live in `assets/sfx/`.
All shipped source audio should remain inside the repository's licensing terms.

## Adding a new SFX

1. Put the licensed source file under `assets/sfx/` in a descriptive folder.
2. Import the project with the target Godot version so the source receives a UID.
3. Add that UID to the right key in `resources/audio_manifest.tres`.
4. Request the key from a small gameplay or UI event.
5. Confirm the requested key exactly matches the manifest.
6. Keep interface clicks short and avoid loud transients.
7. Retain the source attribution if the asset license requires it.

The optional manifest generator can rebuild the key map from asset folders.
Review its output before saving because generated keys become part of the caller API.
Do not commit imported cache data from `.godot/`.

## Player pool

The pool avoids allocating a new `AudioStreamPlayer` for every button click.
The default pool contains fifteen players, adjustable through `sfx_player_count`.
Players are assigned to `SFX` when the pool is created.
When a sound finishes, its stream reference is cleared for reuse.
If every player is busy, the request is dropped instead of delaying later input.
Short UI effects should not monopolize the pool.

## Bus layout and volume

`resources/default_bus_layout.tres` declares the master and SFX buses.
The SFX bus sends to `Master`, so the master slider controls all output.
The independent SFX setting scales only effects before they reach the master bus.
A zero linear volume is mapped to a low mute value rather than negative infinity.
`volume_changed(bus_name, linear_volume)` reports an applied change.

## Signals

| Signal                                           | Purpose                               |
| ------------------------------------------------ | ------------------------------------- |
| `play_sfx_requested(sfx_key, bus, manager_node)` | Selects and plays a manifest variant. |
| `request_audio_start()`                          | Creates the bus and player pool.      |
| `volume_changed(bus_name, linear_volume)`        | Reports an applied bus-volume update. |

There are no music request signals in this demo integration.
The manifest has no music entries, and the project has no music bus or music action.
A future original soundtrack can be added as a separate reviewed change.

## Resource and scene responsibilities

- `scripts/sound_sys.gd` owns the playback pool and manifest lookup.
- `scripts/sound_sys_plugin.gd` registers and removes the autoload.
- `scripts/audio_manifest.gd` defines the serializable manifest resource.
- `scripts/generate_audio_manifest.gd` is an editor utility for indexing source files.
- `resources/audio_manifest.tres` maps SFX keys to UIDs.
- `resources/default_bus_layout.tres` declares the buses used by the demo.
- `scenes/sound_sys.tscn` provides the autoload resource instance.
- `assets/sfx/` contains the short-form effects used by the interface.

## Browser considerations

Web exports require a user gesture before the browser permits audio playback.
The first click on a menu can initialize the sound system and trigger an effect.
If the browser blocks the first sound, later user-triggered effects may work.
Avoid starting audio automatically at application boot.
Keep effects short to reduce transfer size and memory use.
Test playback with the browser's audio restrictions enabled.

## Volume and balance guidance

Master volume defaults to 0.5 in the demo settings resource.
SFX volume defaults to 1.0, which means full level into the master control.
The default does not mean every source file should peak at full amplitude.
Normalize source effects before import and avoid clipping transients.
Balance repeated interface sounds at a comfortable level beside game effects.

## Error handling

A missing manifest logs a warning and leaves the pool silent.
An unknown key logs a warning and does not interrupt the current scene.
A UID that no longer resolves logs a warning for investigation.
A resource that is not an `AudioStream` is ignored safely.
The caller should not use sound playback as proof that an action succeeded.
Visual feedback remains required for confirmations, failures, and navigation.

## Maintenance checklist

- Keep all callers on stable manifest keys rather than file paths.
- Use the `SFX` bus for menu and short gameplay effects.
- Verify that the SFX bus routes to the master bus.
- Check that the audio manifest and source files remain in sync.
- Remove unused or duplicate sounds when a screen or action is removed.
- Avoid adding a generic music library back to this demo.
- Record source and license for every added audio asset.
- Preserve the 50 percent master default when updating settings resources.
- Keep the settings UI free of music controls until original music exists.
- Use browser user gestures for web playback.

## Troubleshooting

If nothing plays, first check that the SoundSys plugin is enabled.
Then confirm the autoload exists and `request_audio_start` was emitted.
Verify `AudioServer.get_bus_index("SFX")` returns a non-negative index.
Check that the caller's key appears in `sfx_data`.
Check that each UID resolves to a file in the imported Godot resource database.
Check that neither the SFX bus nor the master bus is muted.
For web builds, click a control before judging whether audio is unavailable.

If one particular effect is silent, test its imported resource in the editor.
Confirm the file extension has a configured importer and the resource is an audio stream.
Check the source volume and duration before increasing bus volume.
Do not hide a broken sound by raising the master above the intended default.

## Current limitations

The player pool drops requests when all players are busy.
There is no spatial audio or 3D attenuation in this demo helper.
The SFX setting is not per-device or per-controller.
The current manifest uses UIDs produced by Godot import.
Music is intentionally absent while original tracks are being planned.
