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

- Draw at the TV's 1920×1080. The Electron wrapper pins `devicePixelRatio` to 1, so a 4K TV mode cannot push the framebuffer above 1080p.
- `MT_LOW` stays on. It is the scene budget for this Vega 8: half-density crowd, 1024 shadow maps, shorter tyre-track history. It is not a fallback for other computers.
- Default picture level on a fresh install is **GOOD**: glow on bright lights and chrome, plus the film grade. Contact shadows (BEST) stay off. L3 / G can still change the level, and the choice is remembered.
- If a stretch of frames runs slower than about 57 fps, GOOD drops to FAST. FAST on this box still draws 1920×1080; the old FAST pixel cap of 1600×900 does not apply here.
- The installer writes `ports["Monster Truck Arena.sh"].tdp=85` into `batocera.conf`. The comment in `deploy.sh` says that is 30 W while playing, because the chip's 15 W default starves the graphics.

## What has not been measured on the box

The 2 Dec 2026 install note still applies: the game was copied to the machine, and frame rate, sound, and controller on the box were not timed there. Cloud measurements in this repo use software WebGL and are only a relative check.
