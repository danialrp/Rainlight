# Rainlight

**An animated Akatsuki desktop for macOS, rendered live with Swift and Metal.** Twelve characters stand above a rain-soaked city under a red moon. The artwork keeps its Blood Moon palette throughout the day. Rain, fog, the water and character reactions animate independently.

[Build and run](#build-and-run) · [Find the controls](#find-the-controls) · [Gallery](#gallery) · [Performance](#performance) · [راهنمای فارسی](docs/README.fa.md)

![Blood Moon desktop, with all twelve characters reflected in the rain](docs/images/blood-moon.jpg)

## Build and run

Use a Mac with a Metal-capable GPU and the Swift compiler from Xcode or its Command Line Tools. Tested on an Apple M1 Pro. The artwork needed to run the app is included.

```sh
git clone https://github.com/danialrp/Rainlight.git
cd Rainlight
bash live/build.sh
open live/Rainlight.app
```

The script compiles Swift, bundles the textures and Metal shaders, and signs the app locally. Launch it in a graphical macOS session. The first launch compiles the shaders.

## Find the controls

Rainlight runs as a menu bar app. It draws a click-through window behind the icons on the primary display. Your existing wallpaper remains underneath. You won't see an entry in System Settings → Wallpaper or a Dock icon.

1. Click the **rain cloud** in the macOS menu bar. If it's hidden, reopen `live/Rainlight.app` in Finder while Rainlight is running to bring up the menu.
2. Choose **Rainlight Studio…** to manage the scene. Use **Pause** to freeze the frame or **Quit Rainlight** to reveal your usual wallpaper.
3. For a quieter desktop, turn off **Scene → Automatic scenes**. This stops the 16 occasional cinematic sequences. Short character turns, hover reactions, idle events and passing birds have separate controls.

| Cast | Scene |
| --- | --- |
| ![Character controls, duration and chance per turn](docs/images/studio-cast.png) | ![Automatic scenes and interaction buttons](docs/images/studio-scene.png) |

| Where | What it controls |
| --- | --- |
| Studio → Cast | Choose a character, preview a power, adjust duration, strength and chance per turn. A chance of 0% skips that character's routine automatic turn. |
| Studio → Mac | Enable hover, three-second secret scenes, charger and unlock cues, system events and optional Focus support. The five-minute idle sequence is a system event. |
| Studio → Signature | Tower sign, local clock, seal and annual celebration. The public defaults use a neutral sign and January 1. Set your own month and day here. |
| Menu → Environment | Clouds, lights, fog, gusts, rooftop splashes and passing crows. The base rain continues. |
| Menu → Cinematic Events | Play individual sequences on demand. Perfect Susanoo is manual. Armored Susanoo can appear automatically. |
| Menu → Character Effects | Switch character powers and reactions as a group. Breathing and blinks have a separate control under Motion & Interaction. |

### Optional launch at login

Run `bash live/login.sh enable` after building. Use `bash live/login.sh status` to check the LaunchAgent or `bash live/login.sh disable` before moving the checkout. The script records the local bundle path in the current user's LaunchAgents directory.

## Gallery

These are frames from the actual renderer. Click a frame to inspect it at full size.

| Konan · Paper wings | Pain · Shinra Tensei |
| --- | --- |
| ![Paper wings unfolding behind Konan](docs/images/konan.jpg) | ![A pressure wave and the Rinnegan](docs/images/shinra-tensei.jpg) |
| **Itachi · Crows** | **Itachi · Perfect Susanoo** |
| ![Crows crossing the skyline](docs/images/crows.jpg) | ![A winged Susanoo above the city](docs/images/susanoo.jpg) |

## Performance

On AC power the target is 30 fps, on battery 15 fps, and in Quiet or Low Power mode 10 fps. The app pauses drawing on display sleep. Animation speed and apparent frame rate also depend on GPU load.

The renderer keeps the base plate, masks and frequently used artwork in Metal textures. Both Susanoo scenes share a large texture loaded for the shot and released afterward. Disabling automatic triggers alone leaves the resident textures in memory. To inspect allocations on your Mac, run the following from the repository root.

```sh
bash live/Tools/bench.sh Sources Rainlight.app ../scratch/memory --memory
```

The probe reports Metal allocations in bytes, including one offscreen 4K render target. Activity Monitor's process memory also accounts for other resources. These figures overlap on Apple silicon.

## Development

- [Playback](live/Sources/Playback.swift) prepares frame data. [Director](live/Sources/Director.swift) schedules turns, pointer reactions and cinematic events.
- [Render](live/Sources/Render.swift) binds the resources. [Resources](live/Sources/Resources.swift) loads the textures and composes the Metal library. [Akatsuki](live/Sources/Akatsuki.metal) composites the scene.
- [Studio](live/Sources/Studio.swift) contains the SwiftUI controls. Preferences are stored locally. The app has no weather service. Optional system responses use power status, elapsed input inactivity, app activation and Focus status when authorized.
- The public tree contains the current build inputs, tests, export tools and selected previews. Generated apps, build caches, research downloads, previous builds and personal settings stay outside Git.

### Check a build

The full suite uses Python 3, FFmpeg, a Metal device and a logged-in desktop. It briefly creates a desktop test window. Run it with the app built above.

```sh
bash live/Tools/check-release.sh live/Rainlight.app scratch/checks
bash live/Tools/gallery.sh
```

To render the optional full review reel, run `python3 live/export-review.py`. It writes to `live/preview/v611/`. To regenerate vector artwork, run `npm ci` and then `node live/Tools/Corvid.cjs` or the corresponding Art, Mantle or Serpent script. Node is only needed for this artwork step.

## Credits

An unofficial fan project inspired by Naruto and Naruto Shippuden. The illustrations include AI-assisted artwork and original procedural effects. Naruto and its characters belong to their respective rights holders. This project has no official affiliation or endorsement.
