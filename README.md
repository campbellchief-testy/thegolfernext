# The Golfer Next

A side-on golf game with three original nine-hole courses for the ZX Spectrum Next. The
runtime is Z80 assembly. The HUD uses The Gaffer Next's compact dashboard font,
and the ball and flag use Spectrum Next hardware sprites.

Launch `golfer-next.nex` from the NextZXOS Browser on a Spectrum Next, or
open it in an emulator that supports NEX files. For tape loading, open
`golfer-next.tap` in 48K BASIC on a Spectrum Next or an emulator running
in Spectrum Next mode at 50 Hz. If the tape does not auto-start, type `LOAD ""`.

- **1** starts **Ayrshire and the Links** (par 37), with longer holes, water and bunkers.
- **2** starts **Parkland** (par 32), with downhill, uphill and valley holes.
- **3** starts **St Andrews Links** (par 35), with large bunkers, wide greens, and water hazards on the first and ninth.
- Hold **Space** to charge and release it to shoot. Pitching charges in two
  seconds and putting charges in three.
- **O** aims left and **P** aims right. You can change aim while charging,
  including aiming back at the flag after an overshot putt.
- The game switches to a putt when the ball comes to rest on the green. Slow
  the ball down to sink it at the flag.
- Driver is selected at the start of each hole. **C** cycles Driver, Wedge
  and Sand Wedge off the green. Driver flies low
  and long. Wedge is the standard high approach and loses height and range
  in sand. Sand Wedge has the highest arc and is limited to 30 yards from
  sand or 50 yards elsewhere.
- The wind arrow shows which way airborne shots drift. Rough shortens pitches and slows
  the roll. In the yellow bunker, the ball carries less and barely rolls.
- If the ball lands or rolls into the blue water, add one penalty stroke
  and play again from the previous lie. Shots can fly over the water.
- Many tee shots at full power find sand or water. Read the visible
  landing area and leave room for the ball to bounce or roll.
- Gravity speeds up downhill rolls. A ball that stalls on a steep uphill
  slope can roll back, while rough and sand grip the ball more strongly.
- A Sand Wedge at 95% power or more plugs into grass or sand and stops on
  landing. A full-power Wedge spins back a little on the green.
- Shots that clip a tree canopy fall straight down. You can pitch out from
  beneath that tree on the next shot.
- Low shots can hit Links bushes. Water splashes and sand kicks up grains.
- The cyan stretch is the green. The HUD shows the ball's lie before each shot.
- The shot counter includes penalties. After each hole, the scorecard shows
  the strokes and score against par for each completed hole and for the round.
- Press **N** after each of the first eight holes. The ninth hole brings up
  the final scorecard. **R** restarts the current hole during play or starts a
  new round from a scorecard. **M** returns from a scorecard to course selection.
- Press **Enter** on the final scorecard to enter a name and **Enter** again
  to save it. Names can contain up to 12 letters, digits, or spaces. Use
  **Caps Shift+0** to delete.
- Press **L** at the home menu to view the leaderboard. Use **0** for the
  overall top five, **1–3** for the course tables, and **M** to return home.
  Lower scores against par rank first, with earlier entries first on ties.
  The tables start with fictional Spectrum rivals. Your entries stay in
  memory until the tape is reloaded or the machine resets.

Run `make` with `z80asm` and Node.js installed to rebuild the Next tape and
executable. Run `make nex` to build just the executable. With z88dk, use
`make nex ASSEMBLER=z88dk-z80asm`.

For an original ZX Spectrum 48K or 128K, use the
[classic Spectrum build](zxspectrum/README.md).

Run `node app/server.mjs` from this folder to play the local web version at
[localhost:4173](http://127.0.0.1:4173/).

The same web game can be bundled into standalone iOS and Android apps without
loading the deployed site. See [`mobile/README.md`](mobile/README.md) for the
Capacitor build and run instructions.

To publish the web version at `https://lukesplace.online/golf/`, follow the
[VPS deployment guide](app/deploy/README.md). It includes Nginx and Apache
configuration snippets.
