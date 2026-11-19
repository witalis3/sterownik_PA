#!/usr/bin/env bash
# build.sh — kompilacja sterownik_FT810 bez Sloebera (Linux / WSL Ubuntu)
#
# Uzycie:
#   ./build.sh                 # kompilacja przyrostowa + hex/eep + rozmiar
#   ./build.sh --clean         # pelny rebuild od zera (usuwa build/)
#
# Artefakty ida do build/ — Release/ zostaje dla Sloebera (Windows, przez U:).
# Wgrywanie: AVRDUDESS w Windows, plik build/sterownik_FT810.hex,
#            MCU ATmega2560, programator STK500/STK500v2 (Pololu).
#
# Toolchain: arduino-cli + rdzen arduino:avr@1.8.6 (avr-gcc 7.3.0-atmel3.6.1,
# ten sam, ktorego uzywal Sloeber — dzieki temu rozmiary sa porownywalne).
#
# Biblioteki (raz, w ~/Arduino/libraries):
#   arduino-cli lib install "Adafruit ADS1X15@2.4.0"
#   GD3 — skopiowana z Windows (biblioteka legacy, bez library.properties),
#         NIE aktualizowac bez sprawdzenia API uzywanego w szkicu.
#
# Sloeber (Windows) sluzy tylko do ogladania kodu: nie budowac w nim
# (Build Automatically wylaczone) — inaczej nadpisze Release/ i .cproject.

set -euo pipefail

FQBN="arduino:avr:mega"
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Osobny katalog niz Release/ — tam buduje Sloeber (Windows, przez U:),
# wiec oba narzedzia nie nadpisuja sobie obiektow ani makefile'a.
BUILD_DIR="$PROJECT_DIR/build"
ELF="$BUILD_DIR/sterownik_FT810.ino.elf"
HEX="$BUILD_DIR/sterownik_FT810.hex"
EEP="$BUILD_DIR/sterownik_FT810.eep"

CLEAN=0

while [ $# -gt 0 ]; do
	case "$1" in
		--clean|-c)  CLEAN=1 ;;
		-h|--help)   sed -n '2,22p' "$0"; exit 0 ;;
		*) echo "Nieznana opcja: $1 (uzyj --help)" >&2; exit 2 ;;
	esac
	shift
done

# arduino-cli: PATH albo instalacja uzytkownika
if ! command -v arduino-cli >/dev/null 2>&1; then
	export PATH="$HOME/.local/bin:$PATH"
fi
if ! command -v arduino-cli >/dev/null 2>&1; then
	echo "Brak arduino-cli. Instalacja:" >&2
	echo "  curl -fsSL https://raw.githubusercontent.com/arduino/arduino-cli/master/install.sh | sh" >&2
	exit 1
fi

# Katalogi narzedzi z rdzenia arduino:avr (avr-gcc, avr-objcopy, avr-size)
DATA_DIR="$(arduino-cli config get directories.data 2>/dev/null || echo "$HOME/.arduino15")"
AVR_GCC_BIN="$(find "$DATA_DIR/packages/arduino/tools/avr-gcc" -maxdepth 2 -name bin -type d 2>/dev/null | head -1)"

if [ -z "$AVR_GCC_BIN" ]; then
	echo "Brak avr-gcc. Instalacja rdzenia:" >&2
	echo "  arduino-cli core install arduino:avr@1.8.6" >&2
	exit 1
fi

if [ "$CLEAN" = "1" ]; then
	echo "Czyszczenie $BUILD_DIR ..."
	rm -rf "$BUILD_DIR"
fi

echo "Kompilacja ($FQBN) ..."
arduino-cli compile --fqbn "$FQBN" --warnings none --build-path "$BUILD_DIR" "$PROJECT_DIR"

# arduino-cli tworzy .elf i .hex; EEP robimy sami, tak jak Arduino.
echo "Generowanie HEX/EEP ..."
"$AVR_GCC_BIN/avr-objcopy" -O ihex -R .eeprom "$ELF" "$HEX"
"$AVR_GCC_BIN/avr-objcopy" -O ihex -j .eeprom --set-section-flags=.eeprom=alloc,load \
	--change-section-lma .eeprom=0 --no-change-warnings "$ELF" "$EEP" 2>/dev/null || true

echo
"$AVR_GCC_BIN/avr-size" -C --mcu=atmega2560 "$ELF"
echo
echo "HEX do AVRDUDESS: $HEX"
