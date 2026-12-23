# From 2D Fairways to Z80: Building The Golfer Next

The idea behind **The Golfer Next** began with the appeal of the original side-on 2D golf game: one hole laid out in front of you, one simple swing mechanic, and a surprising amount of judgement between the tee and the flag.

I have always liked how clearly that kind of golf game communicates its challenge. You can see the shape of the ground. You can see where the bunker begins, where the green rises and where the water is waiting. There is no need for a complicated camera or a screen full of statistics. The interesting part is deciding what to do—and then committing to the shot.

The Golfer Next takes that idea and rebuilds it for the ZX Spectrum Next in Z80 assembly.

*[Suggested image: course-selection screen]*

## Keeping the simple idea

The basic control scheme is deliberately small.

You aim with **O** and **P**, choose a club with **C**, then hold **Space** to charge the power meter and release it to swing. Once the ball reaches the green, the game automatically changes to putting.

That is enough to begin playing, but the course quickly asks more of you. A full-power drive is not automatically the best shot. The landing area matters because the ball can bounce, roll downhill, stall on a slope or run into water after appearing to land safely.

My aim was to preserve the immediate quality of a classic 2D golf game while making the ground itself part of the simulation.

## Making the ball feel connected to the course

The shot and roll physics use fixed-point calculations suited to an 8-bit machine. The ball has separate airborne and ground behaviour, and each lie changes what happens next.

Wind moves the ball while it is in the air. Rough shortens a pitch and slows the roll. Sand reduces the carry and grips the ball when it lands. Gravity accelerates a downhill ball, while a shot that loses momentum on a steep uphill section can begin rolling backwards.

The challenge was not to create a scientific golf simulator. It was to make every result readable. If a ball stops early, runs through a green or falls back down a hill, the player should understand why.

*[Suggested image: Ayrshire and the Links gameplay]*

## Three clubs with distinct jobs

Each hole begins with the Driver selected. It flies low and long, making it useful from the tee but dangerous when there is water or sand near the landing area.

The Wedge is the standard approach club, with a higher flight and more control. A full-power Wedge can even spin backwards slightly when it lands on the green.

The Sand Wedge has the highest arc and a deliberately limited range. A powerful Sand Wedge shot can plug into grass or sand and stop on landing, which makes it useful when there is very little room beyond the target.

The clubs are not simply different power levels. They change the shape of the decision.

## Designing three nine-hole courses

The game contains three original courses, each built around a different rhythm.

**Ayrshire and the Links** is the longest at par 37. Its longer par fours and fives encourage confident driving, but water and bunkers punish anyone who ignores the bounce and roll.

**Parkland** is a par-32 course shaped around hills and valleys. Elevation is the main opponent, and the safest-looking shot is not always the one that leaves the easiest next lie.

**St Andrews Links** is a par-35 links challenge with wide greens, large bunkers and water guarding the opening and closing holes.

The courses are stored as compact data rather than completely separate programs. The same game engine reads each hole’s terrain, tee, cup, hazards, foliage, wind and par. That made it possible to add variety without giving up the constraints that make Spectrum development interesting.

*[Suggested image: Parkland or St Andrews Links gameplay]*

## Adding hazards and visible feedback

As the project developed, the courses became richer. Trees gained canopies that could knock a shot straight down. Low shots could hit bushes. Water produced a splash, while bunkers kicked up grains of sand.

Those effects are small, but they matter. On an old machine, animation is not just decoration—it helps explain the rules. A splash confirms the penalty. A falling ball shows that a branch interrupted the flight. A bunker effect makes the loss of momentum feel connected to the surface.

Water adds a penalty stroke and returns the ball to its previous lie. Out-of-bounds shots follow the same principle. The result is punishing, but predictable.

## Using the Spectrum Next without losing the Spectrum character

The ZX Spectrum Next edition uses hardware sprites for the ball and flag while retaining the unmistakable Spectrum bitmap display for the courses and interface. The HUD uses the same compact 3×5 dashboard-style font as The Gaffer Next, allowing a lot of useful information to fit on screen without overwhelming the course.

The palette is intentionally direct: green terrain, cyan greens, yellow bunkers, blue water and a black background. It is a visual language that can be understood almost immediately.

Everything runs at 50 Hz, with the main game written in Z80 assembly and packaged as a `.tap` file that loads from 48K BASIC.

## Taking it back to the original Spectrum

One of the most satisfying stages was producing a native version for the original ZX Spectrum 48K and 128K machines.

That edition shares the courses, rules, scoring, clubs and physics with the Next game, but it cannot rely on Spectrum Next hardware sprites. The ball, flag, foliage and impact effects therefore have their own renderer using the original Spectrum bitmap and colour attributes.

The result is not a cut-down reinterpretation. It is the same golf game adapted to the capabilities of the earlier hardware.

The release includes both a standard `.tap` image and a raw `.bin` for advanced emulator and debugger use.

*[Suggested image: native ZX Spectrum 48K/128K screenshot]*

## Scorecards and Spectrum rivals

After every hole, the scorecard records the strokes and the score against par. Complete all nine holes and you can enter a name for the session leaderboard.

The leaderboard includes overall and course-specific top fives, initially populated by fictional Spectrum rivals. Scores are ranked against par, with earlier entries winning a tie.

On the Spectrum editions the table lasts for the current session, until the machine is reset or the tape is reloaded. That limitation feels appropriate: one machine, one sitting and one more attempt to beat the course.

## Beyond the tape

The same game has also been adapted for the browser, iOS and Android. The browser engine recreates the fixed-point shot and roll behaviour while the mobile editions wrap the game for standalone play.

The Spectrum versions remain the heart of the project, though. Building the game around an 8-bit machine forced every feature to justify itself. The controls had to stay concise, the terrain had to remain readable and each visual effect had to communicate something useful.

## Ready for the first tee

The Golfer Next release contains:

- `golfer-next.tap` for the ZX Spectrum Next
- `golfer-48k-128k.tap` for original ZX Spectrum 48K and 128K machines
- `golfer-48k-128k.bin` for advanced direct loading at `$8000`

There are three courses, 27 holes and plenty of opportunities to discover that maximum power was not the clever choice.

Choose a course. Read the ground. Hold Space. Let it fly.

