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

## Hardware: FT810 i programator ISP

Wyświetlacz FT810 (logika 3.3 V) dzieli magistralę SPI z gniazdem **ICSP**,
do którego podłącza się programator Pololu (STK500v2): SCK (D52), MOSI (D51),
MISO (D50). Podczas programowania ISP MCU jest w resecie, więc **CS (D55)**
pływa. Pływający CS potrafi być niski → FT810 bywa „wybrany" → jego SDO (MISO)
steruje linią MISO i koliduje z odczytem flash przez programator. Efekt:
programowanie się sypie, a wyświetlacz jest ciemny, dopóki kabel ISP jest wpięty.

Naprawa (wymagana, żeby programować bez odpinania MISO od FT810):

1. **Pull-up 10k na CS (D55) do +5 V** — FT810 jest odselekcjonowany podczas
   resetu MCU / ISP, więc jego SDO zostaje w stanie wysokiej impedancji.
   (Moduł ma wejścia 5 V-tolerancyjne; dla modułu stricte 3.3 V dać pull-up
   do +3.3 V.)
2. **MISO (SDO FT810 → D50) przez konwerter poziomów 3.3 V → 5 V** — BSS138
   lub 2N7000: gate → +3.3 V, source → SDO z 6.2k do +3.3 V, drain → D50
   z 6.2k do +5 V. Daje pełny swing 0–5 V (bezpośrednie 3.3 V leży tylko
   0.3 V nad progiem `VIH = 3.0 V` ATmegi2560 i jest za kruche).

Po naprawie programowanie przechodzi z wpiętym kablem ISP, a wyświetlacz
pracuje z wpiętym kablem — bez odłączania MISO na czas programowania.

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
