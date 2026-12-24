# Game-file manifest

The four game files are staged in `release-pack/game-files/` and appear at the root of `The-Golfer-Next-Itch-Release-Pack.zip`.

| ZIP entry | Edition / purpose | Size | SHA-256 |
| --- | --- | ---: | --- |
| `golfer-next.nex` | Standalone ZX Spectrum Next executable | 16,896 bytes | `5a9546263625988e134eb63214c8a208b53f4519759bff412a96c5b44b3a3c9f` |
| `golfer-next.tap` | ZX Spectrum Next tape image | 10,372 bytes | `0eaeaec093936bcb30ec1ab85a504783afebfe1d6aa343a6bacf89303e46a074` |
| `golfer-48k-128k.tap` | Native ZX Spectrum 48K/128K tape image | 8,247 bytes | `60c94d962aa12a5a77a612003f885f64883645c071de7ba5f060d452127d4038` |
| `golfer-48k-128k.bin` | Native raw machine-code binary | 8,153 bytes | `d843427521a348bbfc1b3c94f1eb5b0bfaebb70a2dbc4adc085f6a7e4607b520` |

## ZX Spectrum Next executable

- **Suggested itch.io label:** The Golfer Next — ZX Spectrum Next executable
- **Instructions:** Select `golfer-next.nex` in the NextZXOS Browser, or open it directly in a compatible emulator.

## ZX Spectrum Next tape

- **Suggested itch.io label:** The Golfer Next — ZX Spectrum Next
- **Instructions:** Open `golfer-next.tap` in 48K BASIC on a Spectrum Next or compatible emulator in Next mode at 50 Hz. Type `LOAD ""` if it does not auto-start.

## Native ZX Spectrum tape

- **Suggested itch.io label:** The Golfer Next — ZX Spectrum 48K/128K
- **Instructions:** Open `golfer-48k-128k.tap`. On a 128K machine, select 48 BASIC, type `LOAD ""`, and start the tape.

## Native raw binary

- **Suggested itch.io label:** Native ZX Spectrum raw binary — advanced users
- **Load address:** `$8000` / 32768
- **Entry address:** `$8000` / 32768
- **Instructions:** Load `golfer-48k-128k.bin` directly in an emulator monitor, debugger or development tool. The `.tap` file is recommended for normal play.

