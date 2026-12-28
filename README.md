# E-Ink Dashboard Pro (`kindledashboard.koplugin`)

[![Release](https://img.shields.io/badge/release-v2.3.1-black.svg)](https://github.com/thaitgetit/kindledashboard.koplugin/releases/latest)
[![Platform](https://img.shields.io/badge/KOReader-Kindle%20%7C%20Kobo%20%7C%20PocketBook%20%7C%20Boox-lightgrey.svg)](https://github.com/koreader/koreader)
[![License: MIT](https://img.shields.io/badge/License-MIT-black.svg)](LICENSE)

A minimalist, full-screen **8-bit E-Ink desk clock, live weather station, multi-market financial & crypto ticker, and Life/Year/Day progress tracker** built for **KOReader**.

Turn your E-Ink e-reader into an always-on desk companion with zero API keys, smart battery protection, and adaptive geometry for any screen size or orientation.

<p align="center">
  <img src="assets/dashboard-en.png" alt="E-Ink Dashboard Pro English UI" width="44%" />
  &nbsp;&nbsp;&nbsp;
  <img src="assets/dashboard-ru.png" alt="E-Ink Dashboard Pro Russian UI" width="44%" />
</p>

---

## Features

- **Adaptive Full-Screen E-Ink UI:** Crisp monochrome layout designed for 6"–10.3" displays in both **Portrait** (6 ticker rows) and **Landscape** (3 ticker rows) modes, using KOReader's built-in `cfont` with zero external font dependencies.
- **8-Bit Arcade Boot Splash:** Animated 11-frame pixel-assembly intro with a synchronized 24-segment quarter-shaded DOS progress bar, tap-to-skip support, and an on-demand **`PLAY INTRO SPLASH`** preview button inside settings.
- **Zero-Key Multi-Market Ticker:** Real-time quotes without API keys or accounts:
  - **Crypto Spot:** Binance (`BTC`, `ETH`, `SOL`, etc.) with automatic fallback to Bybit Spot.
  - **Global Equities, ETFs, FX & Commodities:** Yahoo Finance (`SPY`, `GLD`, `GC=F`, `CNYRUB=X`, `USDTHB=X`).
  - **Moscow Exchange (MOEX):** Russian stocks, OFZ government bonds, and indices via native ISS API (`moex:SBER`, `moex:SU26238RMFS4`, `moex:IMOEX`).
  - **Custom Aliases:** Append `|Alias` to any ticker for clean labels (e.g., `SPY|S&P500`, `GLD|GOLD`, `CNYRUB=X|CNY/RUB`).
- **Auto-Geolocation & Live Weather:** Automatic IP city detection (`ip-api.com`), reverse geocoding via OpenStreetMap Nominatim (`lat,lon` → localized city name), and current conditions from **Open-Meteo** (temperature, WMO weather description, wind speed).
- **Dual Quarter-Shaded DOS Progress Bars:** 24-segment pixel bars for **Life Progress** (custom birth date `DD.MM.YYYY` & target lifespan) paired with a toggleable **Year** or **Day** progress bar (switchable via horizontal swipe or settings).
- **E-Ink & Battery Care:**
  - **30-Minute Auto-Sync & Anti-Ghosting:** Real-time `os.time()` interval checks with full waveform screen refresh every 30 minutes and automatic sync 4 seconds after device wake-up.
  - **Night Mode (`23:00–07:00`):** Automatically dims frontlight to `0`, pauses background Wi-Fi polling overnight (displaying `Night pause · HH:MM` while keeping manual tap-to-sync active), and restores brightness at `07:00`.
  - **Low-Battery Guard:** Automatically pauses background network sync below `15%` charge when unplugged.
  - **Optional Auto-Wi-Fi Cycling:** Turns Wi-Fi on only for the sync window and powers it off 5 seconds later.
- **Bilingual Interface (`EN` / `RU`):** Instant language switching inside `[ SYSTEM SETTINGS ]` with automatic city name translation and localized dates/weather.
- **Gesture Manager Integration:** Bind to any tap, swipe, or corner gesture in KOReader (`Tools → More tools → Gesture manager`).

---

## Hardware Compatibility

- **Verified Hardware:** Built and thoroughly tested on **Kindle Paperwhite 11th Gen (PW5, firmware `>=5.16.3` hard-float)**.
- **Universal KOReader Support:** Uses standard KOReader Lua, `Blitbuffer`, and `NetworkMgr` APIs with dynamic screen scaling—compatible with **Kindle, Kobo, PocketBook, Onyx Boox, and Tolino** devices running KOReader.

---

## Installation

1. Download the latest `kindledashboard.koplugin.zip` from the [Releases](https://github.com/thaitgetit/kindledashboard.koplugin/releases/latest) page (or clone this repository).
2. Extract the `kindledashboard.koplugin` folder into your device's KOReader plugins directory:
   ```text
   koreader/plugins/kindledashboard.koplugin/
   ├── main.lua
   ├── _meta.lua
   └── LICENSE
   ```
3. Restart **KOReader**.
4. Open via **Top Menu → Tools (wrench icon) → More tools → E-Ink Dashboard Pro**, or assign a shortcut in **Gesture manager**.

---

## Ticker Format Guide

Open **`[ SYSTEM SETTINGS ]`** (tap the top-left city name or bottom-left status bar) → **`EDIT TICKERS`** and enter comma-separated symbols:

| Asset Type | Format Example | Display Label | Source |
| :--- | :--- | :--- | :--- |
| **Crypto Spot** | `BTC`, `ETH`, `SOL` | `BTC`, `ETH`, `SOL` | Binance (Bybit fallback) |
| **US Stock / ETF + Alias** | `SPY\|S&P500`, `GLD\|GOLD` | `S&P500`, `GOLD` | Yahoo Finance |
| **Currency Pair + Alias** | `CNYRUB=X\|CNY/RUB` | `CNY/RUB` | Yahoo Finance |
| **MOEX Stock + Alias** | `moex:SBER\|SBER` | `SBER` | Moscow Exchange ISS |
| **MOEX Bond (OFZ)** | `moex:SU26238RMFS4\|OFZ-238` | `OFZ-238` | Moscow Exchange ISS |

---

## Controls & Gestures

- **Tap Center / Clock:** Trigger immediate manual data & clock sync.
- **Tap Top-Left (City) or Bottom-Left (Status):** Open **`[ SYSTEM SETTINGS ]`**.
- **Swipe Left / Right:** Toggle the second progress bar between **Year** and **Day** progress.
- **Tap Bottom-Right (`[ CLOSE ]`) or Back Button:** Exit dashboard and restore previous frontlight level.

---

## Release Notes — `v2.3.1`

- **Universal UI Naming:** Renamed visible menu & header title to **E-Ink Dashboard Pro** for seamless cross-device use across Kindle, Kobo, PocketBook, and Onyx Boox (keeping `kindledashboard.koplugin` folder/repo compatibility).
- **11-Frame 8-Bit Arcade Boot Splash:** Added pixel-assembly intro with a synchronized 24-segment quarter-shaded DOS progress bar, left-to-right light wave across the quote, 3-step terminal cascade transition, and an in-settings **`PLAY INTRO SPLASH`** button.
- **Dual Quarter-Shaded DOS Progress Bars:** Fixed starting block alignment, added `DD.MM.YYYY` birth date input, and added explicit **`SECOND BAR: YEAR / DAY`** toggle.
- **Smart Sync & Night Pause:** Switched auto-sync timer to real-time `os.time()` checks, added wake-up redraw + 4.0s sync delay on resume, and added clear `Night pause · HH:MM` footer status during `23:00–07:00`.
- **Reverse Geocoding & Auto-Translation:** Automatic city lookup from manual `lat,lon` coordinates via OpenStreetMap Nominatim with automatic `EN` ↔ `RU` city name translation.
- **Clean Public Defaults:** Sanitized default configuration (`1990-01-01`, `Auto (IP)`, `EN` default) ready for out-of-the-box installation.

---

## License

MIT License — see [LICENSE](LICENSE) for details.
