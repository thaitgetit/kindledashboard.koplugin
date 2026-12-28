# Changelog

All notable changes to **E-Ink Dashboard Pro (`kindledashboard.koplugin`)** are documented in this file.

## [2.3.1] - 2026-12-28

### Added
- **Universal UI Title (`E-Ink Dashboard Pro`):** Neutral cross-device name in KOReader menus and Gesture Manager while preserving `kindledashboard.koplugin` directory compatibility.
- **11-Frame 8-Bit Arcade Boot Splash:** Pixel-assembly animation paired with a synchronized 24-segment quarter-shaded DOS progress bar, left-to-right light wave across the quote, 3-step terminal cascade transition, and an in-settings **`PLAY INTRO SPLASH`** button.
- **Dual Quarter-Shaded DOS Progress Bars:** 24-block **Life** progress bar (`DD.MM.YYYY` birth date input with automatic `YYYY-MM-DD` migration) + toggleable **Year / Day** progress bar (`SECOND BAR: YEAR / DAY` option and horizontal swipe).
- **Reverse Geocoding & Auto-Translation:** Automatic city lookup from `lat,lon` coordinates via OpenStreetMap Nominatim with automatic `EN` ↔ `RU` city name translation.
- **Night Pause Indicator:** Displays `Night pause · HH:MM` in the footer during `23:00–07:00` while keeping manual tap-to-sync active.

### Fixed
- **Real-Time Sync Interval (`os.time()`):** Replaced relative tick counting with real-time `os.time()` checks and added wake-up screen redraw + 4.0s network sync delay on device resume.
- **E-Ink Rendering & Geometry:** Fixed starting block alignment in progress bars, prevented weather line truncation, added row spacing in quotes, and eliminated ghosting during splash transitions.
- **Public Release Defaults:** Sanitized default settings (`1990-01-01`, `Auto (IP)`, `EN` default) for clean out-of-the-box setup.

## [2.3.0] - 2026-12-27 (Pre-release)

### Added
- Initial public release with bilingual `EN`/`RU` UI, IP geolocation (`ip-api.com`), Open-Meteo weather, zero-key crypto/stock/FX/MOEX quotes with `|Alias` support, 30-minute auto-sync, night mode (`23:00–07:00`), optional auto-Wi-Fi cycling, and HTTP `Date` clock sync.
