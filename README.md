# Wallpaper Studio

Desktop wallpapers drawn entirely in code: no photos, no image generators. Each one is a single HTML page that draws the scene, using Canvas for 2D and WebGL for 3D. Stills are 3600 × 2338, the shape of a 16-inch MacBook Pro screen.

| | |
|---|---|
| ![Fox day](wallpapers/fox-day/preview.jpg) | **[Fox day](wallpapers/fox-day)**: a paper-cut forest that follows the clock. One file holds 28 pictures, and macOS changes them through the day. |
| ![Village whale](wallpapers/village-whale/preview.jpg) | **[Village whale](wallpapers/village-whale)**: a village at dusk on a whale's back. 3D, still and moving. |
| ![Storm in a teacup](wallpapers/storm-in-a-teacup/preview.jpg) | **[Storm in a teacup](wallpapers/storm-in-a-teacup)**: a lighthouse, a ship and lightning in one cup. 3D still. |
| ![Night painter](wallpapers/night-painter/preview.jpg) | **[Night painter](wallpapers/night-painter)**: a boy on a ladder paints night over the sunset. 2D still. |
| ![Monsoon chai](wallpapers/monsoon-chai/preview.jpg) | **[Monsoon chai](wallpapers/monsoon-chai)**: a tea stall on a rainy night. 2D, still and moving. |

## Use one

- **Still:** download the `.png` and set it in System Settings → Wallpaper.
- **Fox day:** download `fox-day.heic` and set it the same way. macOS reads the timetable inside the file, so nothing has to keep running. Sunrise (about 6:15) and sunset (about 18:30) are fixed.
- **Moving:** build the small player once, then run it with a video. It plays behind the desktop icons until you press Ctrl-C.

```bash
mkdir -p build && swiftc -O tools/live-wallpaper.swift -o build/live-wallpaper
build/live-wallpaper wallpapers/village-whale/village-whale-live.mp4
```

## Draw one yourself

Needs macOS and Google Chrome. Swift tools need Xcode's command line tools.

```bash
tools/render.sh monsoon-chai 'q=0.5' chai.png
```

The second argument sets the options:

| Option | Meaning |
|---|---|
| `q` | size; 1 is 3600 × 2338 |
| `t` | moment in the loop, 0 to 1 (moving scenes) |
| `n` | samples per pixel (3D scenes); more is cleaner and slower |
| `h` | hour of the day, 0 to 24 (fox day) |
| `j=1` | JPEG instead of PNG (not fox day) |

Render one 3D scene at a time, because they use the whole graphics chip.

To make a loop, render frames at even steps of `t` as numbered `.jpg` files, then run `swift tools/encode-loop.swift <frames folder> <out.mp4> 30`. `wallpapers/fox-day/pack.swift` builds the clock-driven file.

## Add a wallpaper

Make `wallpapers/<name>/` with a `scene.html`, the finished picture and a `preview.jpg`, then add a row to the table above. Shared drawing code is in `lib/`.
