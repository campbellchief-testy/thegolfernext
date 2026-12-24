# Download and installation

Download and extract the release ZIP, then open the executable or tape image for your machine or emulator.

## 1. Download and extract

1. Download `The-Golfer-Next-Itch-Release-Pack.zip` from the itch.io page.
2. Extract the ZIP to a folder on your computer.
3. Choose a file from the extracted folder:
   - `golfer-next.nex` — standalone ZX Spectrum Next executable
   - `golfer-next.tap` — ZX Spectrum Next
   - `golfer-48k-128k.tap` — original ZX Spectrum 48K or 128K
   - `golfer-48k-128k.bin` — advanced direct loading only

Use the `.nex` on a Spectrum Next with NextZXOS, or the matching `.tap` for tape loading.

## ZX Spectrum Next

Copy `golfer-next.nex` to your NextZXOS SD card and select it in the NextZXOS Browser. In an emulator that supports NEX loading, open it directly. On a 50 Hz setup the game runs at its intended speed. The steps below cover the tape edition.

### Emulator

1. Start your emulator in **ZX Spectrum Next mode at 50 Hz**.
2. Boot into **48K BASIC**.
3. Mount or open `golfer-next.tap` as the tape image.
4. If the game does not auto-start, type `LOAD ""` and press **Enter**.
5. Start tape playback if your emulator does not start it automatically.
6. Wait for loading to finish and the course-selection screen to appear.

### Real ZX Spectrum Next

1. Copy `golfer-next.tap` to a TAP-compatible loading device or player supported by your setup.
2. Start the Next in **48K BASIC**.
3. Type `LOAD ""` and press **Enter**.
4. Start playback on the connected tape/TAP device.
5. Wait for the game to load and start.

## Original ZX Spectrum 48K

### Emulator

1. Start a ZX Spectrum 48K emulation.
2. Mount or open `golfer-48k-128k.tap`.
3. Type `LOAD ""` and press **Enter**.
4. Start tape playback if required by the emulator.
5. Wait for the course-selection screen.

### Real hardware

1. Prepare `golfer-48k-128k.tap` with a TAP-compatible player or audio interface connected to the Spectrum's **EAR** input.
2. Start the Spectrum at the BASIC prompt.
3. Type `LOAD ""` and press **Enter**.
4. Start playback and wait for loading to complete.

## Original ZX Spectrum 128K

1. From the startup menu, select **48 BASIC**.
2. Mount `golfer-48k-128k.tap` in an emulator, or prepare it on a TAP-compatible device connected to real hardware.
3. Type `LOAD ""` and press **Enter**.
4. Start tape playback if necessary.
5. Wait for the game to load and start.

## Raw `.bin` file — advanced users

`golfer-48k-128k.bin` is the native ZX Spectrum machine-code program without the BASIC tape loader. It is intended for emulator monitors, debuggers and development tools.

- **Load address:** `$8000` / 32768
- **Entry address:** `$8000` / 32768
- Boot a compatible 48K environment before loading it.
- Load the entire binary at `$8000`.
- Set the program counter to `$8000`, or execute with `RANDOMIZE USR 32768` if your tool returns control to BASIC.

The `.bin` file is not the ZX Spectrum Next edition. Most players should use the appropriate `.tap` file instead.

## First game

1. Press **1**, **2** or **3** to select a course.
2. Use **O** and **P** to aim.
3. Press **C** to change club.
4. Hold **Space** to charge the shot and release it to swing.
5. Press **N** after a completed hole to continue.

## Troubleshooting

- **Nothing loads:** make sure the tape is mounted, playback has started and `LOAD ""` was entered exactly.
- **128K machine returns to a menu or fails to load:** select **48 BASIC** before loading.
- **Next version does not display correctly:** confirm that the emulator is in ZX Spectrum Next mode at 50 Hz and that you selected `golfer-next.tap`.
- **Native version was selected accidentally:** use `golfer-48k-128k.tap` only for original 48K/128K-compatible modes.
- **Leaderboard entries disappeared:** leaderboard scores are held in memory for the current session and reset when the tape is reloaded or the machine is reset.

