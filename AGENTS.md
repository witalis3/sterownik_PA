# AGENTS.md

Arduino sketch for an amateur-radio power-amplifier (PA) controller with an FT810 touchscreen.
Target: **Arduino Mega 2560** (ATmega2560). Built under **WSL2 Ubuntu** with `arduino-cli`.
No CI, no tests, no linter. Full setup details are in `README.md`.

## Build

```bash
./build.sh            # incremental + hex/eep + size
./build.sh --clean    # full rebuild (wipes build/)
```

- FQBN is `arduino:avr:mega`, core pinned to `arduino:avr@1.8.6` (avr-gcc 7.3.0) — keep it pinned.
- Outputs go to `build/` (`sterownik_FT810.hex` / `.eep`), which is gitignored.

## Library gotcha (most important)

- `GD3` (FT810 driver) is a **legacy library with no `library.properties`** — `arduino-cli lib install` cannot install it. It must be copied manually from Windows to `~/Arduino/libraries/GD3`, and must not be "upgraded": the sketch depends on its exact API.
- Other deps: `Adafruit ADS1X15@2.4.0`, `Bounce2`, `Adafruit MCP23017 Arduino Library`.

## Do NOT build in Sloeber/Eclipse

- Sloeber (Windows) is for **code viewing only**; `Build Automatically` is disabled.
- Building there overwrites `Release/` and `.cproject`/`.sproject`; `build.sh` uses a separate `build/` dir on purpose.
- If Sloeber rewrites `.cproject`/`.sproject`, restore them: `git checkout -- .cproject .sproject`.

## Repo layout / gitignore

Gitignored (machine-generated / Sloeber artifacts that may exist in the working tree but must not be committed): `build/`, `Release/`, `core/`, `libraries/`, `.settings/`, `dumps/`, `sloeber.ino.cpp`, `spec.d`, and `*.hex`/`*.eep`/`*.elf`/`*.o`/`*.d`.

Tracked source is only two files:
- `sterownik_FT810.h` — pin map, thresholds, build toggles, function prototypes.
- `sterownik_FT810.ino` — all logic plus the FT810 UI widget classes (`PushButton`, `InfoBox`, `DisplayBar`).

## Config toggles (in `sterownik_FT810.h`)

- `DEBUG` — debug output on Serial1 (RS232 on J7); `CZAS_PETLI` uses RxD1 and excludes RS232.
- `ACS712` / `ACS713` select the current-sensor calibration; `ACS713` is the default.
- `SP2FP` — alternate hardware variant (adds BPF/LPF switching via MCP23017 and input couplers).

## Other notes

- Code and comments are **Polish**; identifiers mix Polish/English (`byla_zmiana`, `CZAS_REAKCJI`, `getTemperatura`).
- EEPROM cells 0–23 hold FT810 display calibration; the sketch uses addresses 30+ for its own settings (`COLDSTART_REF` at EEPROM[30]).
- Upload is done from Windows (not WSL): AVRDUDESS, `build/sterownik_FT810.hex`, MCU ATmega2560, programmer STK500/STK500v2 (Pololu).
