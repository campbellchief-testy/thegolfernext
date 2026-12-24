THE GOLFER NEXT - DOWNLOAD AND LOADING GUIDE
============================================

There is no conventional installer. Extract the downloaded ZIP and choose:

  golfer-next.nex          ZX Spectrum Next standalone executable
  golfer-next.tap          ZX Spectrum Next tape edition
  golfer-48k-128k.tap      Native ZX Spectrum 48K/128K edition
  golfer-48k-128k.bin      Native raw binary for advanced users

ZX SPECTRUM NEXT
----------------
Copy golfer-next.nex to your NextZXOS SD card and select it in the Browser,
or open it directly in a compatible emulator. Use a 50 Hz setup.

For the tape edition, start in Next mode at 50 Hz and boot 48K BASIC. Mount
golfer-next.tap. If it does not auto-start, type LOAD "" and press Enter.
Start tape playback if your emulator or loading device requires it.

ZX SPECTRUM 48K
---------------
Mount golfer-48k-128k.tap, type LOAD "", press Enter and start tape playback.

ZX SPECTRUM 128K
----------------
Select 48 BASIC first. Mount golfer-48k-128k.tap, type LOAD "", press Enter
and start tape playback.

RAW BINARY - ADVANCED USERS
---------------------------
golfer-48k-128k.bin is the native 48K/128K machine-code program. Load the
entire file at $8000 (32768) and execute it at $8000. It is not the Spectrum
Next edition. Normal players should use one of the TAP files.

QUICK CONTROLS
--------------
1/2/3 choose course; O/P aim; C changes club; hold and release Space to shoot;
N advances after a hole; R restarts; M returns to course selection.

See ../DOWNLOAD_AND_INSTALL.md for complete emulator, real-hardware and
troubleshooting instructions.

