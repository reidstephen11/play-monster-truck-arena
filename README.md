# Monster Truck Arena

A single-player monster truck freestyle game. One file (`index.html`), no build step, works offline.

**Play in a browser:** https://reidstephen11.github.io/play-monster-truck-arena/

**Play on a Mac without the internet:** double-click `Play.command` (starts a small local web server and opens the game in the browser).
It has to be served that way; opening `index.html` straight from Finder will not load.

**Target machine:** the Batocera NUC is the only system this game is tuned for. Specs, Electron launch path, and the 1080p60 picture budget are in [`docs/target-hardware.md`](docs/target-hardware.md).

## Controls

| PS4 pad | Keyboard | Does |
| --- | --- | --- |
| R2 or Cross | Up / W | Go |
| L2 or Square | Down / S | Brake, then reverse |
| Left stick or D-pad | Left, Right / A, D | Steer |
| Circle or R1 | Space | Handbrake |
| Reverse, then R2 hard | Down, then Up | Wheelie (a helper holds the nose about 30 degrees up while R2 is held) |
| R2 + left stick back | Up + Shift | Wheelie (a helper holds the nose about 30 degrees up) |
| Triangle | R | Flip the truck upright and repair damage |
| Cross / OPTIONS | Enter | Start / go again |
| L1 | H | Horn |
| R3 (press the right stick) | M | Sound on/off |
| L3 (press the left stick) | G | Picture level: BEST, GOOD, FAST |
| D-pad up | F8 or ` | Frame-time readout on or off |
| SHARE | Esc | Back to the menu |

The hints on screen name the PS4 buttons.

In the air, Go lifts the nose and Brake drops it. Full steering lock plus Go at low speed spins donuts.

## Truck damage

A hard hit folds the panels where the truck strikes and can knock out a light. Catch a front corner against the wall at speed to see it. A bent wheel wobbles and loses grip. A second hit can tear it off. One severe impact can do both.

Loose wheels bounce and roll away. The truck leans, drags the exposed hub and can still drive on three wheels. Triangle or R repairs it without restarting the round. Starting a fresh run also restores the truck. The body keeps its original collision shape under the dents. Parked trucks can tip and slide but keep their panels and wheels.

## How it is built

- `vendor/three.module.js`, `vendor/three.core.js`: three.js r186 (drawing). `vendor/rapier.js`: Rapier 0.21 (physics).
  Both copied from `../4wd-simulator/node_modules`.
- The truck is a 4.5 tonne rigid body on four ray-cast wheels (Rapier's vehicle controller): 1.7 m tyres,
  0.65 m of suspension travel, about 1 Hz ride frequency, grip-limited launch and power-limited top speed (86 km/h).
- Tuning numbers are in the `T` object at the top of the script.
- Two deliberate helpers on top of the physics, so a child can land tricks: the orange flip ramp tips the truck
  backwards as it leaves (sized to the flight), and full lock + Go adds a yaw push for donuts.
- Trucks are original designs; names and paint are in `PAINTS`.
- Test hook: `window.MT` (`MT.paused = true; MT.advance(n)` steps the game by hand; `MT.render(dt)` needs a `dt`, a bare call breaks the camera).

## How it looks (2 Dec 2026 rebuild)

Everything is drawn in code; there are no picture or model files to download.

- Sky, sun and clouds: three.js `Sky` (`vendor/Sky.js`), also blurred into the reflections on paint and glass.
- Dirt: layered noise drawn once at start-up for colour and bumps, sampled at three sizes on the floor so the repeat does not show.
- Truck: pickup outline pushed out to width (`ExtrudeGeometry`), clear-coat paint, lathe tyres with lugs, coil-over
  shocks and link bars that move with the suspension.
- The sedan, hatch and wagon have hollow cabins. Each has six panes of glass, a dashboard, seats and a different grille.
- Stands: stepped concrete with one small body and head per seat (two instanced batches). Tyre tracks are a
  recycled strip per wheel (`layTrack`).
- `window.MT_LOW = true` (set by the Batocera wrapper) is the Vega 8 scene budget: thinner crowd, 1024 shadow maps, shorter track history.
- Limit: it is "more realistic", not photo-real. Photo textures or scanned models would be the next step and need downloads.

## Title sequence (2 Dec 2026)

Plays once when the game opens, about 11.5 seconds, any button skips it. Built for young children: the truck honks and
revs, takes the car jump flat out (slow motion over the cars), lands to confetti and a jumping crowd, then the name drops
in one rainbow letter at a time with a note each, and the menu fades in around it.

- It is the real game driving itself: `introInput()` holds the controls, `introTick()` moves through the three stages
  and sets slow motion, `introCam()` is three fixed cameras that turn to follow the truck.
- Browsers keep sound off until a key is pressed, so in a browser it waits behind a play button if sound is locked.
  The Batocera wrapper allows sound straight away.
- Test it frame by frame: `MT.paused = true; MT.startIntro(); MT.tick(1/60)` in a loop (`MT.intro` has the state,
  `MT.cam` the camera). The letters and confetti are CSS, so they only move in real time.

## Engine sound (3 Dec 2026)

The engine is the main sound and is made in code, with no sound files. `engineDSP` models a blown V8: eight exhaust pulses per two turns, uneven from cylinder to cylinder, sent down two pipes, with blower whine, a rev limiter and pops when you lift off. It runs in an AudioWorklet (ScriptProcessor as a fallback). `engineUpdate` works out the revs from a three-speed automatic with a slipping converter, so the revs flare on launch and drop at each gear change. It was tuned by measuring levels and spectra, not by ear.

## Picture (3 Dec 2026)

- **Screen effects** (`vendor/post`, three.js add-ons): soft contact shadows, glow on bright lights and chrome, and a film look (contrast, cool shadows, darker corners, grain). Three levels: BEST, GOOD (no contact shadows), FAST (none). The level is remembered in `localStorage.mtaQ`. On the Batocera box a fresh install starts at FAST and draws 1280×720, stretched to the 1080p TV. If a stretch of frames stays under about 58 a second, the picture drops one step, then the internal scale drops. Auto drops are not saved. `GTAOPass.js` has one local change: it also skips sprites and anything with `userData.noAO`.
- **Photo textures** (`textures/`, Poly Haven, CC0; sources in `textures/SOURCE.md`): real dirt and concrete. If a file is missing the drawn textures are used.
- **Truck and stadium**: tapered cab, wheel-arch flares, blower, mud on the sills, lettering on the tyres; a big screen at each end shows each trick.
- **Car crush** (13 Dec 2026) uses ten sections per car, five along each side. The truck presses across the width of each tyre. A hard landing pulls nearby panels down too. Each section resists more as it flattens. `shapeCar` sets the height the truck rides over. `foldPanels` bends the bodywork and leaves dents and rubber marks where the tyres pressed.
- Windows and lights break separately. Wheels buckle, hubcaps pop off and bumpers fall away. Loose pieces bounce and settle for a few seconds. They are visual effects and cannot trip the truck. Driving back over a wreck can flatten it further. Each car scores once until the cars reset.
- **Testing quietly:** open `index.html?mute` and the game starts with sound off.
- **Spooky truck** (`GHOST THUNDER`, `spook: true` in `PAINTS`): our own design. Black paint, green-to-purple flames up the sills, glowing red eyes with a frown, green glow strips, two friendly ghosts bobbing in the tray. Extra parts live in `spookG`. No real truck's name, logo, mural or body shape; keep it that way.
- **Dinosaur truck** (`REX RAMPAGE`, `dino: true` in `PAINTS`): a full dinosaur shell with a rainbow from nose to tail, seven coloured ridges visible from behind and gold trim. The top jaw opens on the roar and in the air. The shell and jaw share `rexPaint` so pit row, damage and repairs keep the same colours.
- **Dragon truck** (`EMBER FANG`, the last paint, `drag: true` in `PAINTS`): our own design. Deep red with ember-orange scales on the sides, gold spikes down the back, swept-back horns, glowing slit eyes, fangs under the bumper, a spiky tail, and fire from the exhaust stacks when floored or when the horn goes. Extras live in `dragG`. It does not copy any real truck's name, look or body shape; keep it that way.
- **Unicorn truck** (`UNICORN THUNDER`, the last paint, `uni: true` in `PAINTS`): our own design. Gold spiral horn, ears, rainbow mane and tail, glitter paint that shifts colour, twinkling stars, eyelashes over the headlights, no mud. The extra parts live in `uniG` and show only for that paint. It does not use any real truck's name, logo or body shape; keep it that way.
- Test hooks: `MT.setQ(0..2)`, `MT.setPaint(0..8)`, `MT.q()`, `MT.post`, `MT.PHOTO`.

## Night stadium (1 Jan 2027)

Picture pass for the one Batocera machine (`docs/target-hardware.md`): night sky with stars, moon and a warm horizon; brighter floodlight fill; warmer dirt; flags above the stands and tyre stacks along the boards; clearer crowd shirts; darker tyre tracks; gold-edged HUD panels and a menu card.
No new downloads, and the driving, scoring and damage rules are the same.

## Vega 8 frame budget (2 Jan 2027)

The native-1080p picture left the NUC GPU at 99% busy. The box now draws 1280×720 and stretches that to the TV, with MSAA off, a 512 shadow map, and less dust. If frames stay under about 58 a second, the internal scale then steps down to 0.85, 0.70, and 0.55. D-pad up, F8, or ` toggles a frame-time readout, and the same numbers are logged for the Batocera log.

## Working on it together

The code and the browser version are both in this public repo, https://github.com/reidstephen11/play-monster-truck-arena, branch `main`. GitHub Pages serves the same `index.html`, so a push to `main` updates the play link a minute or so later. Clone it, run `Play.command` (or any local web server in the folder), edit `index.html`. To let someone else work on it, add them under Settings > Collaborators on GitHub.

## Batocera

`batocera/deploy.sh [host]` asks for the box's password (or takes it from `BATOCERA_PASSWORD`), then installs it on the Batocera NUC beside Over the Cape and 4WD Simulator (it copies the Electron
runtime already on the box, and adds the launcher, cover picture and menu entry). The box has no web browser; the port runs in Electron. Hardware and launch details: [`docs/target-hardware.md`](docs/target-hardware.md).
**Installed 2 Dec 2026**; the copy on the box matched this folder's `index.html`. It was not launched there, so frame rate, sound and controller on the box are untested.
`batocera/cover.png` is the title screen.
