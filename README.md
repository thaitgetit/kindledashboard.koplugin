# Kindle Dashboard Pro (`kindledashboard.koplugin`)

[![KOReader Plugin](https://img.shields.io/badge/KOReader-Plugin-black.svg)](https://github.com/koreader/koreader)
[![Version](https://img.shields.io/badge/version-2.3.0-blue.svg)](https://github.com/thaitgetit/kindledashboard.koplugin)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

Minimalist, travel-ready E-Ink desk clock, weather station, and keyless financial market dashboard for **KOReader** (Kindle, Kobo, PocketBook, Android E-Ink).

[Русская версия ниже](#-русская-версия)

---

## Key Features (v2.3.0)

* **Bilingual UI (`EN` / `RU`):** Defaults to English on first launch; switchable on the fly in settings without restarting KOReader, including localized weekday and month names.
* **Adaptive E-Ink Layout:** Automatically scales fonts, margins, and quote row limits across screen sizes (6" to 10.3") and portrait/landscape orientations using ASCII-safe battery indicators.
* **Zero-API-Key Data Sources:**
  * **Weather & Geolocation:** Automatic IP geolocation (`ip-api.com` with cached offline fallback) + `Open-Meteo` current conditions and 6-hour forecast.
  * **Crypto (Binance + Bybit Fallback):** Uses keyless `data-api.binance.vision` (`binance:BTCUSDT`) with automatic fallback to `api.bybit.com` if Binance is restricted in your region.
  * **Stocks, Indices, Forex & Bonds:** `Yahoo Finance` (`AAPL`, `^GSPC`, `USDTHB=X`) and `MOEX ISS` (`moex:IMOEX`, `moex:SBER`, `moex:SU26238RMFS4`).
  * **Custom Ticker Aliases & Built-in Help:** Format tickers as `TICKER|Display Name` (e.g., `binance:BTCUSDT|BTC`) with an in-app format reference.
* **Life & Year Progress Bar:** Switch between **Life Progress** and **Current Year Progress** by tapping or swiping left/right across the progress bar.
* **Smart Battery & Wi-Fi Management:**
  * **Auto Wi-Fi Cycle:** Turns Wi-Fi on for sync and automatically turns it off 5 seconds after completion.
  * **Low-Battery Guard:** Pauses automatic background network sync when battery drops below 15%.
  * **Night Mode (23:00–07:00):** Automatically sets frontlight to `0` and pauses network activity overnight.
  * **Anti-Ghosting:** Forces a full E-Ink refresh every 30 minutes.
* **Automatic Clock Sync:** Synchronizes system and hardware clocks (`date -s` + `hwclock -w`) via HTTP `Date` headers when drift exceeds 45 seconds.
* **KOReader Gesture Manager Integration:** Bind dashboard launch to any corner tap or multi-finger swipe in *Settings → Taps and gestures → Gesture manager*.

---

## Installation

1. Download this repository as a ZIP archive (**Code → Download ZIP**) and extract it.
2. Ensure the extracted folder is named **`kindledashboard.koplugin`** (if downloaded from GitHub `main` branch, rename `kindledashboard.koplugin-main` to `kindledashboard.koplugin`).
3. Copy `kindledashboard.koplugin` into your device's `koreader/plugins/` directory via USB or wireless transfer.
4. Restart KOReader.
5. Open via **Tools (wrench icon) → Kindle Dashboard Pro**, or bind it to a gesture in **Gesture manager**.

---

## Touch Controls on Dashboard

* **Top area (Clock / Date):** Open Settings Menu.
* **Middle area (Weather / Quotes):** Force manual data refresh.
* **Progress bar (Life / Year):** Tap or swipe left/right to toggle between Life and Year modes.
* **Bottom bar (`Close`):** Exit dashboard and restore normal sleep timer.

---

## Русская версия

Минималистичный E-Ink дашборд для **KOReader** (Kindle Paperwhite 11 и другие ридеры): настольные часы, погода, безключевые котировки криптовалют и бирж, прогресс-бар жизни и года с умной экономией заряда батареи.

### Основные возможности (v2.3.0)

* **Двуязычный интерфейс (`EN` / `RU`):** При первом запуске включается английский язык; переключение на русский доступно прямо в меню настроек без перезапуска KOReader (включая перевод дней недели и месяцев).
* **Адаптация под любые экраны E-Ink:** Автоматический расчёт шрифтов и количества строк под диагонали от 6" до 10.3", портретную и альбомную ориентацию, без «битых» символов батареи.
* **Источники данных без API-ключей:**
  * **Погода и геолокация:** Автоопределение города и часового пояса по IP (с резервным сохранением координат для работы без сети) + прогноз `Open-Meteo`.
  * **Криптовалюты (Binance + резерв Bybit):** Безключевой эндпоинт `data-api.binance.vision` (`binance:BTCUSDT`) с автоматическим переключением на `api.bybit.com`, если Binance недоступен в регионе.
  * **Акции, индексы, валюты и ОФЗ:** `Yahoo Finance` (`AAPL`, `^GSPC`, `CNYRUB=X`, `USDTHB=X`) и Московская биржа `MOEX ISS` (`moex:IMOEX`, `moex:SBER`, `moex:SU26238RMFS4`).
  * **Алиасы и встроенная справка:** Подписи через `|` (например, `binance:BTCUSDT|BTC`) и подсказка по форматам прямо в меню.
* **Полоска прогресса «Жизнь / Год»:** Переключается тапом или свайпом влево/вправо по шкале. В публичной версии дата рождения по умолчанию обезличена (`1990-01-01`) и задаётся в настройках.
* **Защита батареи и экрана E-Ink:**
  * **Авто-Wi-Fi:** Сам включает Wi-Fi для обновления и отключает его через 5 секунд после синхронизации.
  * **Защита при низком заряде:** При заряде ниже 15% фоновые сетевые запросы ставятся на паузу.
  * **Ночной режим (23:00–07:00):** Обнуляет подсветку (`frontlight = 0`) и отключает сетевые запросы ночью.
  * **Защита от гостинга:** Полная перерисовка экрана каждые 30 минут.
* **Синхронизация часов по HTTP `Date`:** Корректирует системные и аппаратные часы ридера при расхождении более 45 секунд.
* **Вызов жестами:** Регистрируется в стандартном *Менеджере жестов KOReader* (*Настройки → Тапы и жесты → Менеджер жестов*).

### Установка

1. Скачайте репозиторий (**Code → Download ZIP**) и распакуйте архив.
2. Убедитесь, что папка называется **`kindledashboard.koplugin`** (если скачали ветку `main`, переименуйте `kindledashboard.koplugin-main` в `kindledashboard.koplugin`).
3. Скопируйте папку в `koreader/plugins/` на вашем Kindle и перезапустите KOReader.
