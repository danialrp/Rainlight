# Rainlight 6.12 technical specification

Rainlight draws a live macOS desktop scene with Swift, AppKit, SwiftUI and Metal. This document covers build 21 of the public app. See the [setup guide and gallery](README.md) for installation and screenshots.

## Desktop behavior

- On launch, the app places a transparent, click-through window on the primary screen, above the wallpaper and below desktop icons. It joins all Spaces and has no Dock icon. The user's system wallpaper stays in place.
- The menu bar rain cloud opens Rainlight Studio and the playback menu. Reopening the app displays the menu. Pause freezes playback. Quit closes the overlay.
- The default Blood Moon scene uses a fixed red moon, color grade and continuous rain. Time and weather do not change the palette. The tower clock uses local time. Environment switches control the clouds, lights, fog, gusts, rooftop splashes and passing birds.
- The pointer can select a character and influence eye movement. It never pans the background. Water distortion stays below the rooftop boundary.
- Rendering targets 30 fps on AC power, 15 fps on battery and 10 fps in Quiet or Low Power mode. Display sleep suspends drawing. Actual throughput depends on GPU load.

## Interaction and playback

The [director](live/Sources/Director.swift) schedules twelve characters in six pairs. Studio lets each character use a duration of 2–10 seconds, intensity of 0–150% and automatic turn probability of 0–100%. Manual playback remains available at zero probability.

A hover can start after 260 ms on a face. Brief gaps under 240 ms preserve the target. With secret scenes enabled, a three-second hold triggers the character's secret scene. Move away before repeating it. Turning off automatic scenes stops the pool of 16 cinematic events. Routine turns, hover and system responses have independent controls.

| Scene | How to play | Export cue | Expected behavior |
| --- | --- | ---: | --- |
| Itachi's shoulder | Studio → Cast → Itachi → Play on desktop | 10 | The crow extends its feet before landing. Its eye stays aligned when the pose changes. |
| Following the Crow | Cinematic Events → Following the Crow | 83 | One crow leaves the shoulder and crosses the moon. |
| Itachi's transformation | Cinematic Events → Itachi · Crows | 1 | The cloak dissolves as the flock separates. The flock has a reflected pass on the water. |
| Konan's paper wings | Studio → Cast → Konan → Secret scene | 111 | Paper covers the back row where it overlaps. Foreground faces, piercings and coats remain in front. |
| Perfect Susanoo | Cinematic Events → Itachi · Perfect Susanoo | 93 | Manual full-body scene with both boots, wings, shield, continuous blade and reflection visible. |
| Armored Susanoo | Cinematic Events → Itachi · Armored Susanoo | 30 | The shorter armored form can also appear automatically. |
| Shinra Tensei | Cinematic Events → Pain · Shinra Tensei | 2 | A pressure wave crosses the scene while faces retain their shape. |

## Rendering and resources

The renderer maps a 1672 × 941 artwork coordinate space to the Metal drawable. The 3840-pixel-wide plate, masks and textures ship with the app. [Render.swift](live/Sources/Render.swift) schedules scene passes. [Resources.swift](live/Sources/Resources.swift) loads the texture assets and assembles the Metal shader library.

- [Corvid.metal](live/Sources/Corvid.metal) uses the same shoulder, elbow and wrist motion for solo and group flight. The flock has 12 distant and 6 near birds. Each wing uses a 16 × 4 mesh. The span multiplier is 0.865. The two body poses share an iris anchor and only one body is drawn at a time.
- [Secrets.metal](live/Sources/Secrets.metal) articulates each paper wing in two sections and animates loose sheets. [Akatsuki.metal](live/Sources/Akatsuki.metal) controls the layer order.
- [Mantle.metal](live/Sources/Mantle.metal) draws the two Susanoo forms. Both use the same 3600 × 4200 atlas. The cache begins decoding at the start of the scene and releases its active reference after the scene ends.

### Metal allocations

The 6.12 probe on an Apple M1 Pro used one offscreen 3840 × 2160 target. The values below are device allocations in bytes. Activity Monitor includes additional application and system memory.

| Measurement | Bytes |
| --- | ---: |
| Initial allocations before the render target | 110,477,312 |
| One 4K target | 33,947,648 |
| Default scene, solo flight or flock, including target | 144,424,960 |
| Either Susanoo form, including target | 229,507,072 |
| Return to default scene | 144,424,960 |

Run the [memory probe](README.md#performance) on the target Mac to reproduce these measurements. The resident crow atlas accounts for 20,480,000 bytes within the initial allocations.

## Settings and privacy

Preferences are local to the macOS user. The public build uses the RAIN sign, the Rain seal and January 1 as its default celebration date. Studio's Signature tab controls these details. Optional system reactions can use charging, inactivity, app activation, unlock and authorized Focus status. The scene needs no weather API, location service or network access.

## Verification

From the repository root, build the app and run the checks in a logged-in graphical session.

```sh
bash live/build.sh
bash live/Tools/check-release.sh live/Rainlight.app scratch/checks
bash live/Tools/gallery.sh
```

The checks cover window placement, pause and wake, the fixed palette, hover timing, foreground protection, crow contact frames and the Susanoo blade and stance. The [gallery script](live/Tools/gallery.sh) renders offscreen with scene times fixed in seconds. It captures Studio views separately without taking a screenshot of the desktop.

Use the following command to inspect a single cue. The arguments after the frame count are the start time, compatibility lighting value, environment mask and cue number. The renderer writes raw BGRA frames at 30 fps.

```sh
live/Rainlight.app/Contents/MacOS/Rainlight --akatsuki 3840 2160 1 2.67 0 63 83 |
  ffmpeg -f rawvideo -pix_fmt bgra -video_size 3840x2160 -i pipe:0 -frames:v 1 scratch/crow.png
```
