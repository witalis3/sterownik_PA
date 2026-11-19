# sterownik PA
Sterownik PA:
- wyświetlanie parametrów
  - wyświetlacz z kontrolerem FT810 
  - temperatura tranzystorów i radiatora
  - prąd pobierany wzmacniacz
  - moc wyjściowa
  - SWR
  - pasmo
  - tryb pracy:
    - Auto: zmiana pasma na podstawie kodu z portu Band Data
    - Manual: ręczna zmiana pasma
- zabezpieczenia od przekroczenia
  - pobieranego prądu
  - temperatury tranzystorów
  - SWR

## Budowanie

Środowisko: **WSL2 Ubuntu + `arduino-cli`** (rdzeń `arduino:avr@1.8.6`,
czyli `avr-gcc 7.3.0-atmel3.6.1` — ten sam, którym budował Sloeber).
Płytka: **Arduino Mega 2560** (ATmega2560, 16 MHz).

Jednorazowa instalacja bibliotek:

```bash
arduino-cli core install arduino:avr@1.8.6
arduino-cli lib install "Adafruit ADS1X15@2.4.0" Bounce2 "Adafruit MCP23017 Arduino Library"
# GD3: skopiować z Windows (C:\Users\<user>\Documents\Arduino\libraries\GD3)
#      do ~/Arduino/libraries/GD3 — biblioteka legacy (bez library.properties),
#      w wersji używanej przez szkic; nie aktualizować bez sprawdzenia API.
```

Build:

```bash
./build.sh            # przyrostowy + HEX/EEP + rozmiar
./build.sh --clean    # pełny rebuild od zera
```

Artefakty trafiają do `build/` (nie commitowane):
`sterownik_FT810.hex` i `sterownik_FT810.eep`.
Wgrywanie: **AVRDUDESS** w Windows — MCU ATmega2560, programator
STK500/STK500v2 (Pololu), plik `build/sterownik_FT810.hex`.

## Sloeber (Windows) — tylko do oglądania kodu

Projekt otwierany z WSL przez `U:` → `\\wsl.localhost\Ubuntu`:
`U:\home\witek\projekty\sterownik_FT810`.
`Project → Build Automatically` **wyłączone** — buduje wyłącznie `./build.sh`;
katalog `Release/` jest zarezerwowany dla Sloebera i `build.sh` go nie dotyka.

Biblioteki w projekcie Sloebera: GD3, Adafruit ADS1X15, Adafruit BusIO,
Adafruit MCP23017, Bounce2 (plus rdzeniowe Wire/SPI/EEPROM).

Konfiguracja Eclipse/Sloeber (`.project`, `.cproject`, `.sproject`) jest w repo.
Import: `File → Import → General → Existing Projects into Workspace`, katalog
`U:\home\witek\projekty\sterownik_FT810`; projekt ma ustawioną płytkę
**Arduino Mega 2560** i rdzeń **avr 1.8.6**. `.settings/` jest maszynowe —
generuje je Sloeber i nie jest commitowane. Jeśli Sloeber sam przepisze
`.cproject`/`.sproject`, przywrócić je z gita (`git checkout -- .cproject .sproject`).
