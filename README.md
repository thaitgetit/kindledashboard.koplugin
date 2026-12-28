# E-Ink Dashboard Pro (`kindledashboard.koplugin`)

![Version](https://img.shields.io/badge/version-v2.3.1-black?style=flat-square)
![Platform](https://img.shields.io/badge/KOReader-Kindle%20%7C%20Kobo%20%7C%20PocketBook%20%7C%20Boox-black?style=flat-square)
![Language](https://img.shields.io/badge/Lua-5.1%2B-black?style=flat-square)
![License](https://img.shields.io/badge/license-MIT-black?style=flat-square)

> 🌐 **Language:** **English** | [Русская версия (README.ru.md)](README.ru.md)

A minimalist, full-screen 8-bit E-Ink desk clock, live weather station, multi-market financial & crypto ticker, and Life/Year/Day progress tracker built for **KOReader**.

Turn your E-Ink e-reader into an always-on desk companion with **zero API keys**, smart battery protection, and adaptive geometry for any screen size or orientation.

<p align="center">
  <img src="assets/dashboard-en.png" alt="E-Ink Dashboard Pro English UI" width="46%" />
  &nbsp;&nbsp;
  <img src="assets/dashboard-ru.png" alt="E-Ink Dashboard Pro Russian UI" width="46%" />
</p>

---

## Key Features (`v2.3.1`)

- **Universal Cross-Device UI:** Neutral **`E-Ink Dashboard Pro`** title in KOReader menus and Gesture Manager while preserving `kindledashboard.koplugin` folder compatibility.
- **Bilingual Interface (`EN` / `RU`):** Defaults to English on first launch; switchable on the fly in settings without restarting KOReader, including localized dates and automatic city name translation (`Rawai` ↔ `Равай`).
- **11-Frame 8-Bit Arcade Boot Splash:** Pixel-assembly animation paired with a synchronized 24-segment quarter-shaded DOS progress bar, left-to-right light wave across the quote, 3-step terminal cascade transition, and an in-settings **`PLAY INTRO SPLASH`** preview button.
- **Dual Quarter-Shaded DOS Progress Bars:** 24-block **Life** progress bar (`DD.MM.YYYY` birth date input) + toggleable **Year / Day** progress bar (`SECOND BAR: YEAR / DAY` option or horizontal swipe).
- **Zero-API-Key Data Sources:**
  - **Geolocation & Weather:** Automatic IP geolocation (`ip-api.com`), reverse geocoding from `lat,lon` via OpenStreetMap Nominatim, and current conditions from Open-Meteo.
  - **Crypto (Binance + Bybit Fallback):** Keyless `data-api.binance.vision` spot pricing (`binance:BTCUSDT`) with automatic fallback to `api.bybit.com`.
  - **Stocks, Indices, FX & Bonds:** Yahoo Finance (`AAPL`, `^GSPC`, `CNYRUB=X`, `GC=F`) and Moscow Exchange MOEX ISS (`moex:IMOEX`, `moex:SBER`, `moex:SU26238RMFS4`).
- **Custom Ticker Aliases & Built-in Help:** Format tickers as `TICKER|Display Name` (e.g., `binance:BTCUSDT|BTC`, `GLD|GOLD`) with an in-app `[ TICKER FORMATS ]` reference.
- **Smart Battery, Sleep & E-Ink Care:**
  - **Real-Time Sync (`os.time()`):** Automatic 30-minute sync checks plus wake-up screen redraw and 4.0s delayed network sync on device resume.
  - **Auto Wi-Fi Cycling:** Optional automatic Wi-Fi wake for sync and shutoff 5 seconds after completion.
  - **Low-Battery Guard:** Pauses background network sync when battery drops below `15%`.
  - **Night Mode (`23:00–07:00`):** Sets frontlight to `0`, pauses background network activity with a clear `Night pause · HH:MM` footer status (manual tap sync remains active), and restores brightness at `07:00`.
  - **Anti-Ghosting & Clock Sync:** Forces a full E-Ink refresh every 30 minutes and synchronizes system/hardware clocks via HTTP `Date` headers when drift exceeds 45 seconds.

---

## Supported Ticker Formats

| Market / Source | Format | Example with Alias |
| :--- | :--- | :--- |
| **Crypto Spot** (Binance / Bybit) | `binance:<PAIR>` | `binance:BTCUSDT\|BTC` |
| **US Stocks & ETFs** (Yahoo) | `<SYMBOL>` | `GLD\|GOLD` |
| **Indices** (Yahoo) | `^<INDEX>` | `^GSPC\|S&P500` |
| **Forex Pairs** (Yahoo) | `<PAIR>=X` | `CNYRUB=X\|CNY/RUB` |
| **MOEX Stocks** (MOEX ISS) | `moex:<SECID>` | `moex:SBER\|SBER` |
| **MOEX Indices & OFZ** | `moex:<SECID>` | `moex:IMOEX\|IMOEX` |

---

## Installation

1. Download **`kindledashboard.koplugin.zip`** from the [Latest Release](../../releases/latest).
2. Extract the archive so that the folder is named **`kindledashboard.koplugin`** (containing `main.lua`, `_meta.lua`, and `LICENSE`).
3. Copy `kindledashboard.koplugin` into your device's `koreader/plugins/` directory via USB or wireless transfer.
4. Restart **KOReader**.
5. Launch via **Tools (wrench icon) → E-Ink Dashboard Pro**, or bind it to any tap/swipe gesture in **Settings → Taps and gestures → Gesture manager**.

---

## Touch Controls

- **Top Area (City / Battery / Clock / Date):** Open `[ SYSTEM SETTINGS ]`.
- **Middle Area (Weather & Quotes):** Force immediate manual data sync.
- **Progress Bars (`Life` / `Year` / `Day`):** Tap or swipe left/right to toggle the secondary bar between `Year` and `Day` progress.
- **Bottom Right (`[ CLOSE ]`):** Exit dashboard and restore normal sleep timer & frontlight.

---

## Tested Hardware & Compatibility

- **Verified On:** Kindle Paperwhite 11th Gen (`PW5`, firmware `>=5.16.3` hard-float).
- **Compatible With:** Any E-Ink reader running KOReader (Kindle, Kobo, PocketBook, Onyx Boox, Tolino, Android E-Ink) across `6"` to `10.3"` displays in both portrait and landscape modes.

---

## License

Released under the [MIT License](LICENSE).
