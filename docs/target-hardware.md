# Target hardware

This game is tuned for one machine. There is no second PC, handheld, or browser target to keep happy.

**Decision (2 Jan 2027):** the owner's Batocera box is the only system the game needs to run on, so picture settings, resolution, and effects are chosen for that machine alone.

## Machine

Read on the box on 2 Jan 2027.

| | |
| --- | --- |
| Model | GMKtec NucBox G10 Pro, x86_64 (x86-64-v3 / AVX2) |
| CPU | AMD Ryzen 5 3500U, 4 cores / 8 threads, 2.1 GHz base, 3.7 GHz boost, 15 W TDP |
| GPU | AMD Radeon Vega 8 (integrated, Picasso / Raven 2) |
| Driver | Mesa 26.2.5 radeonsi (ACO), OpenGL 4.6 Core, amdgpu, Xorg modesetting / glamor |
| RAM | about 12.6 GiB usable (probably 16 GB with some reserved for the GPU), no swap |
| Display | TV at 1920×1080 @ 60 Hz. Batocera's default mode. The TV also offers 4K at 30 Hz or less; the game does not use that. |
| OS | Batocera 44 (build 2026-11-16), Linux 7.2.8, Xorg + openbox |

A 15 W Vega 8 is in the same class as a low-end integrated GPU. The picture target is a locked 60 frames a second at 1080p.

## How the game runs on the box

Batocera on this machine has no web browser: no Chromium, Chrome, Firefox, or Flatpak. The game does not open in a browser there.

It runs as a Batocera **port** inside **Electron**:

- Menu entry: Ports > Monster Truck Arena
- Launcher: `/userdata/roms/ports/Monster Truck Arena.sh`
- Binary: `/userdata/system/monster-truck-arena/monster-truck-arena`
- Game files: `/userdata/system/monster-truck-arena/resources/app/game/` (`index.html`, `vendor/`, `textures/`)
- Saves: `/userdata/saves/ports/MonsterTruckArena`
- Log: `/userdata/system/logs/monster-truck-arena.log`

`batocera/app/main.js` opens a fullscreen Electron window and loads `app://game/index.html`. It injects `window.MT_LOW = true` and `window.MT_BOX = true` before the page starts. `batocera/deploy.sh` installs that tree. If Over the Cape or 4WD Simulator is already on the box, the installer copies their Electron runtime; otherwise it downloads Electron v45.2.0.

The same `index.html` is also what GitHub Pages serves. That browser copy is not the Batocera launch path.

## Picture settings for this machine

- The TV stays 1920×1080. The Electron wrapper pins `devicePixelRatio` to 1. The game draws an internal 1280×720 buffer and stretches it to the TV. That is about 44% of the pixels of native 1080p.
- `MT_LOW` stays on. It is the scene budget for this Vega 8: half-density crowd, shorter tyre-track history. On the box the shadow map is 512, MSAA is off, dust sprites are fewer and smaller, and the floodlight haze is tighter.
- Default picture level on a fresh install is **FAST**. L3 / G can still change the level, and the choice is remembered. GOOD adds glow and the film grade on top of the 720p buffer.
- If a stretch of frames stays under about 58 fps for one second of wall time, the game drops one step: BEST to GOOD, GOOD to FAST, then internal scale 0.85, 0.70, 0.55. Those auto drops are not saved. The next launch starts from the remembered picture level.
- D-pad up, F8, or ` shows a frame-time readout. The same numbers are written every two seconds as `MTA fps=...` lines. The Electron wrapper copies those lines to stdout, so they land in `/userdata/system/logs/monster-truck-arena.log`.
- The installer writes `ports["Monster Truck Arena.sh"].tdp=85` into `batocera.conf`. The comment in `deploy.sh` says that is 30 W while playing, because the chip's 15 W default starves the graphics.

## What has not been measured on the box

On 2 Jan 2027 the native-1080p build was played on the box at FAST. The GPU sat at 99% busy, clocks stayed around 700–825 MHz, and the chip was already near its thermal limit. Raising the GPU clock is not an option. The later 720p internal buffer is aimed at that GPU-bound case. Cloud measurements still use software WebGL and are only a relative check.
