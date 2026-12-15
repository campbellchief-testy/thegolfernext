# The Golfer Next on the web

A local browser port of the silent ZX Spectrum Next game. The three
nine-hole courses, rival scores, and 3×5 font come from the assembly
version. The browser simulates the same fixed-point shot and roll physics.

Run `node server.mjs` from this folder and open
[localhost:4173](http://127.0.0.1:4173/). No installation is needed.
The server listens only on this computer. Pass a different port as the first
argument if needed.

## Deploy on a VPS

The production app is static: deploy `index.html`, `style.css`, `app.mjs`,
`data.mjs`, and `engine.mjs` to the web server. The relative asset URLs make it
safe to host below a path such as `https://lukesplace.online/golf/`.

Ready-to-use Nginx and Apache configurations, upload commands, and deployment
checks are in [`deploy/README.md`](deploy/README.md). Static hosting is
recommended; `server.mjs` is only needed for local development.

- **1–3** select a course, **L** opens the leaderboard, and **M** returns home
  from a scorecard or leaderboard.
- **O/P** or **Left/Right** aim. Hold **Space** to charge and release to shoot.
  On-screen, tap or click **Charge** to start filling the power meter, then
  **Hit Ball** to shoot at the power shown.
- A shot that clips a tree canopy drops vertically. You can pitch out from
  beneath that tree on the next shot.
- Each hole starts with Driver. **C** cycles Driver, Wedge and Sand Wedge.
  The green selects Putter
  automatically. Sand Wedge has a high arc with a 30-yard limit from sand
  and a 50-yard limit elsewhere.
- A Sand Wedge at 95% power or more plugs into grass or sand and stops on
  landing. A full-power Wedge spins back a little on the green.
- Play over the low bushes on the Links. Water and sand show impact effects.
- Water and shots that leave either side of the screen add one penalty stroke
  and return the ball to where the shot was taken.
- **N** advances from an intermediate scorecard. **R** restarts the current
  hole during play and starts a new round from the scorecard.
- **Enter** on the final scorecard opens name entry. The leaderboard ranks
  completed rounds against par. Player scores are saved in this browser.

The buttons below the game cover course selection, scorecard navigation,
name entry, and the leaderboard. During a round, use **Next hole**,
**Restart round**, or **Courses** on the scorecard. After the ninth hole,
use **Enter name** and **Save score**, or tap **New round** to play again.

Run `node sync-assets.mjs` from this folder after changing the original
assembly data. It regenerates `data.mjs` from the parent GolfGame folder.
