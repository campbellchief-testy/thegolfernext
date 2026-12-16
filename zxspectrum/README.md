# The Golfer on ZX Spectrum 48K and 128K

Mount [golfer-48k-128k.tap](golfer-48k-128k.tap) in a Spectrum emulator or
play it into the tape input of a real Spectrum using a TAP-compatible player.
On a 128K machine, select **48 BASIC** from the startup menu. Type
`LOAD ""` and start the tape. The tape's BASIC loader loads and starts the
native Z80 program at address 32768 (`$8000`).

All three courses and the round and leaderboard rules come from the shared
game source. This build uses the original Spectrum bitmap and attributes to
draw the ball, flag, foliage and impacts. Scores are kept until you reload.

Press **1–3** to choose a course, **O/P** to aim, **C** to change club, and
hold and release **Space** to take a shot. **N** advances from a scorecard,
**R** restarts, **M** returns to the courses from the scorecard or leaderboard,
and **Enter** opens name entry after the final hole. Press **L** on the main
menu to view the leaderboard.

Run this from the repository root with `z80asm` and Node.js installed.

```sh
make spectrum
```

This writes the tape image and [raw machine code](golfer-48k-128k.bin) into
this folder. For direct loading in a debugger or emulator monitor, load the
binary at `$8000` and start at `$8000` after booting 48 BASIC.
