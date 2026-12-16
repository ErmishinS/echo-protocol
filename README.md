# Echo Protocol

A single-player, side-view puzzle platformer for Godot 4.8 Standard. The campaign spans 16 chambers in four sectors. A run lasts up to ten seconds. Your earlier runs reappear as cyan echoes that can keep machinery running while you climb to the exit.

[Design document](docs/GDD.pdf) · [Puzzle and interface decisions](docs/design-decisions.md) · [Test results](docs/qa-results.md)

![Last Signal with three echoes and four signals](docs/evidence/ui/final-16.png)

**Play** — Import `project.godot` into Godot and press F5. No plugins, network connection or external assets are required. On a desktop release, extract the archive and open the Mac app or the Windows executable with its adjacent PCK file.

**First chamber** — Walk right to A. Stop and press E. Start moving again to see your echo hold A while you jump from the switch to the middle ledge and then to the door.

| Input | Effect |
|---|---|
| A / D, Left / Right | Move |
| Space, W, Up | Jump through ledges from below |
| S / Down | Start recording while standing still |
| E | Save the current route early while standing on a surface |
| R | Retry the current route, keeping previous echoes and the shard |
| Z / Backspace | Remove the newest echo and retry |
| Shift + R | Restart this chamber from scratch |
| H | Show or hide a solution hint |
| Esc / P | Pause or return |
| M, F / F11 | Toggle music or full screen |
| Arrows, Enter / Space | Move through menus and confirm |

A gamepad can use its D-pad for menus, D-pad or left stick to move, A to jump, X to save, Y to retry, Down to start the clock, Back to undo, LB for a hint and Start to pause. The interface also accepts mouse clicks. Settings includes timing assist (75% simulation speed), reduced motion and separate music and effects switches.

## Rules

* Simultaneously light every switch to open the gold door. The top row shows their current states. Cyan switches require contact. Amber switches pulse once on entry, even if the runner stays there. Release and re-enter to trigger a new pulse.
* Match the letter on each lift, light bridge or field to its switch. A + field opens when powered. A minus field closes. Echoes replay their recorded paths exactly, even when a field has changed since recording.
* The upper-left display shows saved routes and capacity. NO SLOTS means the room disables recording. An early recording stays at its final position until ten seconds. When time expires, a free slot automatically saves the route. A full set of slots keeps its existing recordings and resets the current runner. Timeline dots mark the first contacts of the saved recordings.
* Touch the violet shard at any point in a chamber, then clear that chamber to bank it. All shards are optional. Returning to the menu or restarting the chamber discards unbanked progress.
* Best time measures active simulation time across the entire chamber, including earlier recordings and retries. Paused time and the wait before each run do not count. Clearing a chamber unlocks the next one. The local file `user://progress.cfg` stores unlocked chambers, best times, shards and preferences. It does not restore a half-finished loop.

## Development

The native scene is `scenes/main.tscn`. The simulation runs at 120 Hz. The view and input layer do not need a browser or JavaScript. Add or tune chamber layouts in `scripts/chambers.gd`. See the [verification guide](docs/QA.md).

With Godot 4.8 in PATH, run these from the project root.

```sh
godot --headless --import
godot --headless -s tests/run.gd
godot --headless -s tests/interface.gd
```

Run `python3 tools/build.py --export` with the Godot 4.8 desktop export templates installed for a fresh local build. The optional GODOT environment variable selects the executable. The Python helper expects Python 3.9 or newer. The sprite atlas is included. To regenerate it, run `node tools/atlas.cjs` with Playwright and Chromium available. The optional `python3 tools/soundtrack.py` generator uses ffmpeg with libvorbis.
