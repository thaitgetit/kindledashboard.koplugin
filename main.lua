local Device = require("device")
local Font = require("ui/font")
local Geom = require("ui/geometry")
local GestureRange = require("ui/gesturerange")
local InputContainer = require("ui/widget/container/inputcontainer")
local FrameContainer = require("ui/widget/container/framecontainer")
local CenterContainer = require("ui/widget/container/centercontainer")
local LeftContainer = require("ui/widget/container/leftcontainer")
local RightContainer = require("ui/widget/container/rightcontainer")
local VerticalGroup = require("ui/widget/verticalgroup")
local HorizontalGroup = require("ui/widget/horizontalgroup")
local VerticalSpan = require("ui/widget/verticalspan")
local TextWidget = require("ui/widget/textwidget")
local LineWidget = require("ui/widget/linewidget")
local ProgressWidget = require("ui/widget/progresswidget")
local Blitbuffer = require("ffi/blitbuffer")
local UIManager = require("ui/uimanager")
local InfoMessage = require("ui/widget/infomessage")
local InputDialog = require("ui/widget/inputdialog")
local ButtonDialog = require("ui/widget/buttondialog")
local NetworkMgr = require("ui/network/manager")
local Dispatcher = require("dispatcher")
local Screen = Device.screen
local http = require("socket.http")
local https = require("ssl.https")
local ltn12 = require("ltn12")
local json = require("json")
local _ = require("gettext")

local KindleDashboard = InputContainer:extend{
    name = "kindledashboard",
    is_doc_only = false,
}

local SPLASH_QUOTE = "You can't fall in love with a secular bull trend!"

local I18N = {
    en = {
        plugin_title = "Kindle Dashboard Pro",
        weather_title = "Weather",
        weather_offline = "Weather: offline (no cached data)",
        updated = "Updated:",
        offline = "offline",
        year_label = "Year",
        life_label = "Life",
        close = "Close",
        settings_title = "Dashboard Settings",
        btn_lang = "Language: English (EN)",
        btn_quotes = "Edit Tickers & Aliases",
        btn_help = "Ticker Format Help",
        btn_location = "Location & Timezone",
        btn_life = "Life Bar & Birth Date",
        btn_wifi = "Auto Wi-Fi Power Save: ",
        btn_night = "Night Mode (23:00-07:00): ",
        btn_splash = "Show Retro Boot Splash",
        btn_refresh = "Refresh Data Now",
        btn_close_menu = "Back to Dashboard",
        on = "ON",
        off = "OFF",
        quotes_prompt = "Tickers (comma-separated, optional |Alias):",
        location_prompt = "City name (leave empty for IP auto-detect):",
        birth_prompt = "Birth date (YYYY-MM-DD) & lifespan (e.g. 1990-01-01,80):",
        wifi_waking = "Waking Wi-Fi...",
        low_bat_skip = "Low battery (<15%): auto-sync paused",
        help_text = "Supported Ticker Formats:\n\n"
            .. "• Crypto (Binance -> Bybit fallback):\n"
            .. "  binance:BTCUSDT|BTC, binance:ETHUSDT|ETH\n"
            .. "  bybit:SOLUSDT|SOL\n\n"
            .. "• Stocks, Indices & Forex (Yahoo):\n"
            .. "  AAPL, ^GSPC|S&P500, USDTHB=X|USD/THB\n\n"
            .. "• MOEX (Moscow Exchange):\n"
            .. "  moex:IMOEX|MOEX, moex:SBER|SBER\n"
            .. "  moex:SU26238RMFS4|OFZ-238",
        weekdays = { "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday" },
        months = { "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December" },
        wmo = {
            [0] = "Clear sky", [1] = "Mainly clear", [2] = "Partly cloudy", [3] = "Overcast",
            [45] = "Fog", [48] = "Rime fog", [51] = "Light drizzle", [53] = "Drizzle",
            [61] = "Light rain", [63] = "Rain", [65] = "Heavy rain",
            [71] = "Light snow", [73] = "Snow", [75] = "Heavy snow",
            [80] = "Rain showers", [95] = "Thunderstorm"
        },
    },
    ru = {
        plugin_title = "Kindle Dashboard Pro",
        weather_title = "Погода",
        weather_offline = "Погода: нет сети (нет кэша)",
        updated = "Обновлено:",
        offline = "офлайн",
        year_label = "Год",
        life_label = "Жизнь",
        close = "Закрыть",
        settings_title = "Настройки дашборда",
        btn_lang = "Язык интерфейса: Русский (RU)",
        btn_quotes = "Тикеры и алиасы",
        btn_help = "Справка по форматам тикеров",
        btn_location = "Город и геолокация",
        btn_life = "Шкала жизни и дата рождения",
        btn_wifi = "Авто-Wi-Fi энергосбережение: ",
        btn_night = "Ночной режим (23:00-07:00): ",
        btn_splash = "Показать ретро-заставку",
        btn_refresh = "Обновить данные сейчас",
        btn_close_menu = "Вернуться на экран",
        on = "ВКЛ",
        off = "ВЫКЛ",
        quotes_prompt = "Тикеры через запятую (можно |Имя):",
        location_prompt = "Город (пусто = автоопределение по IP):",
        birth_prompt = "Дата рождения (ГГГГ-ММ-ДД) и срок (1990-01-01,80):",
        wifi_waking = "Включение Wi-Fi...",
        low_bat_skip = "Заряд <15%: авто-синхронизация на паузе",
        help_text = "Поддерживаемые форматы тикеров:\n\n"
            .. "• Криптовалюты (Binance -> резерв Bybit):\n"
            .. "  binance:BTCUSDT|BTC, binance:ETHUSDT|ETH\n"
            .. "  bybit:SOLUSDT|SOL\n\n"
            .. "• Акции, индексы и валюты (Yahoo):\n"
            .. "  AAPL, ^GSPC|S&P500, CNYRUB=X|CNY/RUB\n\n"
            .. "• Мосбиржа (MOEX):\n"
            .. "  moex:IMOEX|MOEX, moex:SBER|SBER\n"
            .. "  moex:SU26238RMFS4|ОФЗ-238",
        weekdays = { "Воскресенье", "Понедельник", "Вторник", "Среда", "Четверг", "Пятница", "Суббота" },
        months = { "января", "февраля", "марта", "апреля", "мая", "июня", "июля", "августа", "сентября", "октября", "ноября", "декабря" },
        wmo = {
            [0] = "Ясно", [1] = "Преимущественно ясно", [2] = "Переменная облачность", [3] = "Пасмурно",
            [45] = "Туман", [48] = "Изморозь", [51] = "Слабая морось", [53] = "Морось",
            [61] = "Небольшой дождь", [63] = "Дождь", [65] = "Сильный дождь",
            [71] = "Небольшой снег", [73] = "Снег", [75] = "Сильный снег",
            [80] = "Ливень", [95] = "Гроза"
        },
    }
}

local MONTH_MAP = {
    Jan = 1, Feb = 2, Mar = 3, Apr = 4, May = 5, Jun = 6,
    Jul = 7, Aug = 8, Sep = 9, Oct = 10, Nov = 11, Dec = 12
}

local DEFAULTS = {
    lang = "en",
    first_boot_shown = false,
    tickers = "binance:BTCUSDT|BTC, binance:ETHUSDT|ETH, ^GSPC|S&P500, CNYRUB=X|CNY/RUB",
    manual_city = "",
    cached_city = "Phuket",
    cached_lat = 7.8804,
    cached_lon = 98.3923,
    cached_tz_offset = 7,
    birth_date = "1990-01-01",
    life_expectancy = 80,
    progress_mode = "year",
    auto_wifi = false,
    night_mode = true,
    refresh_interval_min = 30,
    cached_weather = nil,
    cached_quotes = {},
    last_sync_ts = 0,
}

-- 8-bit Japanese Retro Gaming Splash Screen (Omarchy-inspired)
local RetroSplashView = InputContainer:extend{
    plugin = nil,
    on_dismiss = nil,
}

function RetroSplashView:init()
    self.dimen = Geom:new{ w = Screen:getWidth(), h = Screen:getHeight() }
    self.ges_events = {
        Tap = {
            GestureRange:new{
                ges = "tap",
                range = self.dimen,
            }
        },
    }
    self[1] = self:buildSplash()
end

function RetroSplashView:onTap()
    if self.on_dismiss then
        self.on_dismiss()
    end
    return true
end

function RetroSplashView:buildPixelBanner(px)
    -- 11x11 8-bit pixel bull/candlestick emblem (pure black/white blocks)
    local pattern = {
        "10000000001",
        "11000000011",
        "01111111110",
        "01011111010",
        "01111111110",
        "00111011100",
        "00011111000",
        "00000100000",
        "00010101000",
        "00011111000",
        "00000100000",
    }
    local rows = VerticalGroup:new{ align = "center" }
    for _, line in ipairs(pattern) do
        local row = HorizontalGroup:new{ align = "center" }
        for i = 1, #line do
            local bit = line:sub(i, i)
            table.insert(row, FrameContainer:new{
                dimen = Geom:new{ w = px, h = px },
                bordersize = 0,
                padding = 0,
                background = (bit == "1") and Blitbuffer.COLOR_BLACK or Blitbuffer.COLOR_WHITE,
            })
        end
        table.insert(rows, row)
    end
    return rows
end

function RetroSplashView:buildSplash()
    local w = Screen:getWidth()
    local h = Screen:getHeight()
    local base = math.min(w, h)
    local box_w = math.floor(w * 0.84)
    local inner_w = box_w - 32
    local px = math.max(5, math.floor(base * 0.011))

    local face_hdr = Font:getFace("infont", math.max(15, math.floor(base * 0.025)))
    local face_title = Font:getFace("infont", math.max(20, math.floor(base * 0.036)))
    local face_quote = Font:getFace("infont", math.max(17, math.floor(base * 0.030)))
    local face_sub = Font:getFace("infont", math.max(13, math.floor(base * 0.021)))

    local top_bar = FrameContainer:new{
        dimen = Geom:new{ w = inner_w, h = math.floor(base * 0.048) },
        bordersize = 0,
        padding = 4,
        background = Blitbuffer.COLOR_BLACK,
        CenterContainer:new{
            dimen = Geom:new{ w = inner_w - 8, h = math.floor(base * 0.04) },
            TextWidget:new{
                text = "[ SYSTEM BOOT // K-DASH 8-BIT ]",
                face = face_hdr,
                fgcolor = Blitbuffer.COLOR_WHITE,
                bold = true,
            },
        },
    }

    local pixel_art = self:buildPixelBanner(px)

    local title_w = CenterContainer:new{
        dimen = Geom:new{ w = inner_w, h = math.floor(base * 0.055) },
        TextWidget:new{
            text = "KINDLE DASHBOARD PRO",
            face = face_title,
            bold = true,
        },
    }

    -- Two-line centered retro RPG dialogue quote
    local q_line1 = CenterContainer:new{
        dimen = Geom:new{ w = inner_w, h = math.floor(base * 0.045) },
        TextWidget:new{
            text = "\"You can't fall in love",
            face = face_quote,
            bold = true,
        },
    }
    local q_line2 = CenterContainer:new{
        dimen = Geom:new{ w = inner_w, h = math.floor(base * 0.045) },
        TextWidget:new{
            text = "with a secular bull trend!\"",
            face = face_quote,
            bold = true,
        },
    }

    local press_start = CenterContainer:new{
        dimen = Geom:new{ w = inner_w, h = math.floor(base * 0.045) },
        TextWidget:new{
            text = ">> PRESS START / TAP TO CONTINUE <<",
            face = face_sub,
        },
    }

    local dialog_content = VerticalGroup:new{
        align = "center",
        top_bar,
        VerticalSpan:new{ width = math.floor(base * 0.03) },
        pixel_art,
        VerticalSpan:new{ width = math.floor(base * 0.025) },
        title_w,
        VerticalSpan:new{ width = math.floor(base * 0.02) },
        LineWidget:new{ dimen = Geom:new{ w = math.floor(inner_w * 0.85), h = 2 }, background = Blitbuffer.COLOR_BLACK },
        VerticalSpan:new{ width = math.floor(base * 0.025) },
        q_line1,
        q_line2,
        VerticalSpan:new{ width = math.floor(base * 0.03) },
        press_start,
        VerticalSpan:new{ width = math.floor(base * 0.015) },
    }

    -- Classic double-bordered Japanese 8-bit RPG frame
    local inner_frame = FrameContainer:new{
        bordersize = 3,
        padding = 12,
        color = Blitbuffer.COLOR_BLACK,
        background = Blitbuffer.COLOR_WHITE,
        dialog_content,
    }

    local outer_frame = FrameContainer:new{
        bordersize = 4,
        padding = 4,
        color = Blitbuffer.COLOR_BLACK,
        background = Blitbuffer.COLOR_WHITE,
        inner_frame,
    }

    return FrameContainer:new{
        dimen = Geom:new{ w = w, h = h },
        bordersize = 0,
        padding = 0,
        background = Blitbuffer.COLOR_WHITE,
        CenterContainer:new{
            dimen = Geom:new{ w = w, h = h },
            outer_frame,
        },
    }
end

local DashboardView = InputContainer:extend{
    plugin = nil,
}

function DashboardView:init()
    self.dimen = Geom:new{ w = Screen:getWidth(), h = Screen:getHeight() }
    self.ges_events = {
        Tap = {
            GestureRange:new{
                ges = "tap",
                range = self.dimen,
            }
        },
        Swipe = {
            GestureRange:new{
                ges = "swipe",
                range = self.dimen,
            }
        },
    }
end

function DashboardView:onTap(_, ges)
    local y = ges.pos.y
    local h = Screen:getHeight()
    if y < h * 0.28 then
        self.plugin:showSettingsMenu()
    elseif y > h * 0.88 then
        self.plugin:closeDashboard()
    elseif y > h * 0.76 then
        self.plugin:toggleProgressMode()
    else
        self.plugin:triggerSync(true)
    end
    return true
end

function DashboardView:onSwipe(_, ges)
    if ges.direction == "left" or ges.direction == "right" then
        self.plugin:toggleProgressMode()
        return true
    end
    return false
end

function DashboardView:paintTo(bb, x, y)
    self.dimen.w = Screen:getWidth()
    self.dimen.h = Screen:getHeight()
    self[1] = self.plugin:buildWidget()
    if self[1] then
        self[1]:paintTo(bb, x, y)
    end
end

function KindleDashboard:init()
    self.settings = G_reader_settings:readSetting("kindledashboard_v23") or {}
    for k, v in pairs(DEFAULTS) do
        if self.settings[k] == nil then
            self.settings[k] = v
        end
    end
    self.is_open = false
    self.tick_count = 0
    self.saved_frontlight = nil
    self.night_applied = false

    self:onDispatcherRegisterActions()
    self.ui.menu:registerToMainMenu(self)
end

function KindleDashboard:onDispatcherRegisterActions()
    Dispatcher:registerAction("kindledashboard_open", {
        category = "none",
        event = "OpenKindleDashboard",
        title = _("Kindle Dashboard Pro"),
        general = true,
    })
end

function KindleDashboard:onOpenKindleDashboard()
    self:openDashboard()
    return true
end

function KindleDashboard:addToMainMenu(menu_items)
    menu_items.kindledashboard = {
        text = _("Kindle Dashboard Pro"),
        sorting_hint = "tools",
        callback = function()
            self:openDashboard()
        end,
    }
end

function KindleDashboard:tr(key)
    local lang = self.settings.lang == "ru" and "ru" or "en"
    return I18N[lang][key] or I18N.en[key] or key
end

function KindleDashboard:saveSettings()
    G_reader_settings:saveSetting("kindledashboard_v23", self.settings)
    G_reader_settings:flush()
end

function KindleDashboard:truncateText(text, font_face, max_w)
    if not text then return "" end
    local tw = TextWidget:new{ text = text, face = font_face }
    local size = tw:getSize()
    tw:free()
    if size.w <= max_w then
        return text
    end
    local s = text
    while #s > 3 do
        s = s:sub(1, #s - 1)
        local test = s .. "..."
        local w_test = TextWidget:new{ text = test, face = font_face }
        local sz = w_test:getSize()
        w_test:free()
        if sz.w <= max_w then
            return test
        end
    end
    return "..."
end

function KindleDashboard:httpGet(url, timeout_sec)
    local body = {}
    local req_lib = url:match("^https://") and https or http
    local old_timeout = http.TIMEOUT
    http.TIMEOUT = timeout_sec or 6

    local ok, code, headers = req_lib.request{
        url = url,
        sink = ltn12.sink.table(body),
        headers = {
            ["User-Agent"] = "KOReader-KindleDashboard/2.3.0",
            ["Accept"] = "application/json",
        }
    }

    http.TIMEOUT = old_timeout

    if headers and headers["date"] then
        self:syncClockFromHttpDate(headers["date"])
    end

    if ok and tonumber(code) == 200 then
        return table.concat(body), 200
    end
    return nil, tonumber(code) or 0
end

function KindleDashboard:syncClockFromHttpDate(date_str)
    local day, mon_str, year, hour, min, sec = date_str:match("%a+,%s+(%d+)%s+(%a+)%s+(%d+)%s+(%d+):(%d+):(%d+)%s+GMT")
    if not day or not MONTH_MAP[mon_str] then return end

    local utc_ts = os.time{
        year = tonumber(year),
        month = MONTH_MAP[mon_str],
        day = tonumber(day),
        hour = tonumber(hour),
        min = tonumber(min),
        sec = tonumber(sec),
    }
    if not utc_ts then return end

    local tz_sec = (tonumber(self.settings.cached_tz_offset) or 0) * 3600
    local target_ts = utc_ts + tz_sec
    local local_ts = os.time()

    if math.abs(target_ts - local_ts) > 45 then
        local fmt = os.date("%Y-%m-%d %H:%M:%S", target_ts)
        os.execute(string.format('date -s "%s" >/dev/null 2>&1 && hwclock -w >/dev/null 2>&1', fmt))
    end
end

function KindleDashboard:urlEncode(str)
    if not str then return "" end
    str = str:gsub("\n", "\r\n")
    str = str:gsub("([^%w %-%_%.%~])", function(c)
        return string.format("%%%02X", string.byte(c))
    end)
    return str:gsub(" ", "%%20")
end

function KindleDashboard:resolveLocation()
    if self.settings.manual_city and self.settings.manual_city ~= "" then
        local q = self:urlEncode(self.settings.manual_city)
        local raw = self:httpGet("https://geocoding-api.open-meteo.com/v1/search?name=" .. q .. "&count=1&format=json", 6)
        if raw then
            local ok, data = pcall(json.decode, raw)
            if ok and data and data.results and data.results[1] then
                local r = data.results[1]
                self.settings.cached_city = r.name or self.settings.manual_city
                self.settings.cached_lat = r.latitude
                self.settings.cached_lon = r.longitude
                if r.utc_offset_seconds then
                    self.settings.cached_tz_offset = math.floor(r.utc_offset_seconds / 3600)
                end
                return true
            end
        end
        return false
    end

    local raw_ip = self:httpGet("http://ip-api.com/json/?fields=status,city,lat,lon,offset", 5)
    if raw_ip then
        local ok, data = pcall(json.decode, raw_ip)
        if ok and data and data.status == "success" and data.lat and data.lon then
            self.settings.cached_city = data.city or self.settings.cached_city
            self.settings.cached_lat = data.lat
            self.settings.cached_lon = data.lon
            if data.offset then
                self.settings.cached_tz_offset = math.floor(data.offset / 3600)
            end
            return true
        end
    end
    return false
end

function KindleDashboard:fetchWeather()
    local lat = self.settings.cached_lat
    local lon = self.settings.cached_lon
    if not lat or not lon then return false end

    local url = string.format(
        "https://api.open-meteo.com/v1/forecast?latitude=%.4f&longitude=%.4f&current=temperature_2m,apparent_temperature,weather_code,wind_speed_10m&timezone=auto",
        lat, lon
    )
    local raw = self:httpGet(url, 6)
    if not raw then return false end

    local ok, data = pcall(json.decode, raw)
    if ok and data and data.current then
        if data.utc_offset_seconds then
            self.settings.cached_tz_offset = math.floor(data.utc_offset_seconds / 3600)
        end
        self.settings.cached_weather = {
            temp = data.current.temperature_2m,
            feels = data.current.apparent_temperature,
            code = data.current.weather_code,
            wind = data.current.wind_speed_10m,
        }
        return true
    end
    return false
end

function KindleDashboard:fetchBinanceWithBybitFallback(symbol)
    local sym = symbol:upper():gsub("[^A-Z0-9]", "")
    local binance_url = "https://data-api.binance.vision/api/v3/ticker/24hr?symbol=" .. sym
    local raw = self:httpGet(binance_url, 5)
    if raw then
        local ok, data = pcall(json.decode, raw)
        if ok and data and data.lastPrice then
            return tonumber(data.lastPrice), tonumber(data.priceChangePercent) or 0, "Binance"
        end
    end

    local bybit_url = "https://api.bybit.com/v5/market/tickers?category=spot&symbol=" .. sym
    local raw_b = self:httpGet(bybit_url, 5)
    if raw_b then
        local ok_b, data_b = pcall(json.decode, raw_b)
        if ok_b and data_b and data_b.result and data_b.result.list and data_b.result.list[1] then
            local item = data_b.result.list[1]
            local pct = (tonumber(item.price24hPcnt) or 0) * 100
            return tonumber(item.lastPrice), pct, "Bybit"
        end
    end
    return nil
end

function KindleDashboard:fetchBybitOnly(symbol)
    local sym = symbol:upper():gsub("[^A-Z0-9]", "")
    local bybit_url = "https://api.bybit.com/v5/market/tickers?category=spot&symbol=" .. sym
    local raw = self:httpGet(bybit_url, 5)
    if raw then
        local ok, data = pcall(json.decode, raw)
        if ok and data and data.result and data.result.list and data.result.list[1] then
            local item = data.result.list[1]
            local pct = (tonumber(item.price24hPcnt) or 0) * 100
            return tonumber(item.lastPrice), pct, "Bybit"
        end
    end
    return nil
end

function KindleDashboard:fetchMoex(secid)
    local id = secid:upper()
    local endpoints = {
        "https://iss.moex.com/iss/engines/stock/markets/index/securities/" .. id .. ".json?iss.meta=off&iss.only=marketdata",
        "https://iss.moex.com/iss/engines/stock/markets/shares/boards/TQBR/securities/" .. id .. ".json?iss.meta=off&iss.only=marketdata",
        "https://iss.moex.com/iss/engines/stock/markets/bonds/boards/TQOB/securities/" .. id .. ".json?iss.meta=off&iss.only=marketdata",
    }
    for _, url in ipairs(endpoints) do
        local raw = self:httpGet(url, 5)
        if raw then
            local ok, data = pcall(json.decode, raw)
            if ok and data and data.marketdata and data.marketdata.columns and data.marketdata.data and data.marketdata.data[1] then
                local cols = data.marketdata.columns
                local row = data.marketdata.data[1]
                local idx_last, idx_pct, idx_cur
                for i, col in ipairs(cols) do
                    if col == "LAST" then idx_last = i end
                    if col == "CURRENTVALUE" then idx_cur = i end
                    if col == "LASTTOPREVPRICE" or col == "LASTCHANGEPRCNT" then idx_pct = i end
                end
                local price = (idx_last and row[idx_last]) or (idx_cur and row[idx_cur])
                if price and tonumber(price) then
                    local pct = (idx_pct and tonumber(row[idx_pct])) or 0
                    return tonumber(price), pct, "MOEX"
                end
            end
        end
    end
    return nil
end

function KindleDashboard:fetchYahoo(symbol)
    local url = "https://query1.finance.yahoo.com/v8/finance/chart/" .. self:urlEncode(symbol) .. "?interval=1d&range=2d"
    local raw = self:httpGet(url, 5)
    if raw then
        local ok, data = pcall(json.decode, raw)
        if ok and data and data.chart and data.chart.result and data.chart.result[1] then
            local meta = data.chart.result[1].meta
            if meta and meta.regularMarketPrice then
                local price = tonumber(meta.regularMarketPrice)
                local prev = tonumber(meta.chartPreviousClose) or price
                local pct = prev ~= 0 and ((price - prev) / prev * 100) or 0
                return price, pct, "Yahoo"
            end
        end
    end
    return nil
end

function KindleDashboard:formatPrice(val)
    if not val then return "—" end
    if val >= 1000 then
        return string.format("%.2f", val)
    elseif val >= 1 then
        return string.format("%.3f", val)
    else
        return string.format("%.5f", val)
    end
end

function KindleDashboard:fetchAllQuotes()
    local list = {}
    for item in self.settings.tickers:gmatch("([^,]+)") do
        local trimmed = item:match("^%s*(.-)%s*$")
        if trimmed ~= "" then
            local raw_sym, alias = trimmed:match("^(.-)|(.+)$")
            raw_sym = (raw_sym or trimmed):match("^%s*(.-)%s*$")
            alias = alias and alias:match("^%s*(.-)%s*$") or nil

            local price, pct
            local lower = raw_sym:lower()
            if lower:match("^binance:") then
                local s = raw_sym:sub(9)
                price, pct = self:fetchBinanceWithBybitFallback(s)
                alias = alias or s
            elseif lower:match("^bybit:") then
                local s = raw_sym:sub(7)
                price, pct = self:fetchBybitOnly(s)
                alias = alias or s
            elseif lower:match("^moex:") then
                local s = raw_sym:sub(6)
                price, pct = self:fetchMoex(s)
                alias = alias or s
            else
                price, pct = self:fetchYahoo(raw_sym)
                alias = alias or raw_sym
            end

            if price then
                table.insert(list, {
                    label = alias,
                    price = self:formatPrice(price),
                    pct = pct or 0,
                })
            else
                for _, old in ipairs(self.settings.cached_quotes or {}) do
                    if old.label == (alias or raw_sym) then
                        table.insert(list, old)
                        break
                    end
                end
            end
        end
    end
    if #list > 0 then
        self.settings.cached_quotes = list
    end
end

function KindleDashboard:isNightTime()
    if not self.settings.night_mode then return false end
    local hour = tonumber(os.date("%H")) or 12
    return (hour >= 23 or hour < 7)
end

function KindleDashboard:applyNightPolicy()
    local powerd = Device:getPowerDevice()
    if not powerd or not Device:hasFrontlight() then return end

    if self:isNightTime() then
        if not self.night_applied then
            self.saved_frontlight = powerd:frontlightIntensity()
            powerd:setIntensity(0)
            self.night_applied = true
        end
    else
        if self.night_applied and self.saved_frontlight then
            powerd:setIntensity(self.saved_frontlight)
            self.night_applied = false
        end
    end
end

function KindleDashboard:triggerSync(manual)
    if not manual and self:isNightTime() then
        return
    end

    local powerd = Device:getPowerDevice()
    local bat = powerd and powerd:getCapacity() or 100
    if not manual and bat < 15 then
        self.status_note = self:tr("low_bat_skip")
        self:redraw(false)
        return
    end

    local wifi_was_off = not NetworkMgr:isConnected()
    if wifi_was_off and self.settings.auto_wifi then
        if manual then
            UIManager:show(InfoMessage:new{ text = self:tr("wifi_waking"), timeout = 2 })
        end
        NetworkMgr:turnOnWifi()
        UIManager:scheduleIn(6, function()
            if self.is_open then
                self:performNetworkSync(true)
            end
        end)
        return
    end

    if NetworkMgr:isConnected() then
        self:performNetworkSync(false)
    else
        self.status_note = self:tr("offline")
        self:redraw(false)
    end
end

function KindleDashboard:performNetworkSync(turn_off_after)
    if not NetworkMgr:isConnected() then
        self.status_note = self:tr("offline")
        self:redraw(false)
        return
    end

    self:resolveLocation()
    local w_ok = self:fetchWeather()
    self:fetchAllQuotes()

    if w_ok or #(self.settings.cached_quotes or {}) > 0 then
        self.settings.last_sync_ts = os.time()
        self.status_note = nil
    end
    self:saveSettings()
    self:redraw(true)

    if turn_off_after and self.settings.auto_wifi then
        UIManager:scheduleIn(5, function()
            NetworkMgr:turnOffWifi()
        end)
    end
end

function KindleDashboard:getProgressData()
    local now = os.time()
    local t = os.date("*t", now)
    if self.settings.progress_mode == "life" then
        local y, m, d = (self.settings.birth_date or "1990-01-01"):match("^(%d+)%-(%d+)%-(%d+)$")
        local b_ts = os.time{ year = tonumber(y) or 1990, month = tonumber(m) or 1, day = tonumber(d) or 1, hour = 0 }
        local exp_years = tonumber(self.settings.life_expectancy) or 80
        local end_ts = os.time{ year = (tonumber(y) or 1990) + exp_years, month = tonumber(m) or 1, day = tonumber(d) or 1, hour = 0 }
        local ratio = math.max(0, math.min(1, (now - b_ts) / math.max(1, end_ts - b_ts)))
        return self:tr("life_label"), ratio
    else
        local start_y = os.time{ year = t.year, month = 1, day = 1, hour = 0 }
        local end_y = os.time{ year = t.year + 1, month = 1, day = 1, hour = 0 }
        local ratio = math.max(0, math.min(1, (now - start_y) / math.max(1, end_y - start_y)))
        return self:tr("year_label") .. " " .. tostring(t.year), ratio
    end
end

function KindleDashboard:toggleProgressMode()
    self.settings.progress_mode = (self.settings.progress_mode == "year") and "life" or "year"
    self:saveSettings()
    self:redraw(false)
end

function KindleDashboard:getFormattedDate()
    local lang = self.settings.lang == "ru" and "ru" or "en"
    local t = os.date("*t")
    local wday = I18N[lang].weekdays[t.wday] or ""
    local mon = I18N[lang].months[t.month] or ""
    if lang == "ru" then
        return string.format("%s, %d %s %d", wday, t.day, mon, t.year)
    else
        return string.format("%s, %s %d, %d", wday, mon, t.day, t.year)
    end
end

function KindleDashboard:buildWidget()
    local w = Screen:getWidth()
    local h = Screen:getHeight()
    local base = math.min(w, h)
    local is_landscape = w > h

    local pad_x = math.floor(w * 0.05)
    local content_w = w - pad_x * 2

    local face_top = Font:getFace("cfont", math.max(14, math.floor(base * 0.024)))
    local face_clock = Font:getFace("cfont", math.max(48, math.floor(base * (is_landscape and 0.14 or 0.16))))
    local face_date = Font:getFace("cfont", math.max(16, math.floor(base * 0.028)))
    local face_sec = Font:getFace("cfont", math.max(18, math.floor(base * 0.030)))
    local face_row = Font:getFace("cfont", math.max(17, math.floor(base * 0.029)))
    local face_foot = Font:getFace("cfont", math.max(13, math.floor(base * 0.021)))

    local powerd = Device:getPowerDevice()
    local bat_cap = powerd and powerd:getCapacity() or 100
    local is_chg = powerd and powerd:isCharging()
    local bat_str = string.format("BAT %d%%%s", bat_cap, is_chg and " (+)" or "")
    local city_str = self:truncateText(self.settings.cached_city or "", face_top, math.floor(content_w * 0.55))

    local top_row = HorizontalGroup:new{
        LeftContainer:new{
            dimen = Geom:new{ w = math.floor(content_w * 0.6), h = math.floor(base * 0.04) },
            TextWidget:new{ text = city_str, face = face_top },
        },
        RightContainer:new{
            dimen = Geom:new{ w = math.floor(content_w * 0.4), h = math.floor(base * 0.04) },
            TextWidget:new{ text = bat_str, face = face_top },
        },
    }

    local clock_widget = CenterContainer:new{
        dimen = Geom:new{ w = content_w, h = math.floor(h * (is_landscape and 0.22 or 0.18)) },
        TextWidget:new{ text = os.date("%H:%M"), face = face_clock, bold = true },
    }

    local date_str = self:truncateText(self:getFormattedDate(), face_date, content_w)
    local date_widget = CenterContainer:new{
        dimen = Geom:new{ w = content_w, h = math.floor(base * 0.045) },
        TextWidget:new{ text = date_str, face = face_date },
    }

    local weather_text
    local cw = self.settings.cached_weather
    if cw and cw.temp then
        local lang = self.settings.lang == "ru" and "ru" or "en"
        local desc = I18N[lang].wmo[cw.code] or ""
        weather_text = string.format("%s: %+.1f°C (feels %+.1f°C) | %s | %.0f km/h",
            self:tr("weather_title"), cw.temp, cw.feels or cw.temp, desc, cw.wind or 0)
        if lang == "ru" then
            weather_text = string.format("%s: %+.1f°C (ощущ. %+.1f°C) | %s | %.0f км/ч",
                self:tr("weather_title"), cw.temp, cw.feels or cw.temp, desc, cw.wind or 0)
        end
    else
        weather_text = self:tr("weather_offline")
    end
    weather_text = self:truncateText(weather_text, face_sec, content_w)

    local weather_widget = LeftContainer:new{
        dimen = Geom:new{ w = content_w, h = math.floor(base * 0.05) },
        TextWidget:new{ text = weather_text, face = face_sec },
    }

    local quotes_group = VerticalGroup:new{ align = "left" }
    local quotes = self.settings.cached_quotes or {}
    local max_rows = is_landscape and 4 or 7
    local row_h = math.floor(base * 0.046)

    for i = 1, math.min(#quotes, max_rows) do
        local q = quotes[i]
        local lbl = self:truncateText(q.label, face_row, math.floor(content_w * 0.42))
        local pct_sign = q.pct >= 0 and "+" or ""
        local val_str = string.format("%s  (%s%.2f%%)", q.price, pct_sign, q.pct)
        local row = HorizontalGroup:new{
            LeftContainer:new{
                dimen = Geom:new{ w = math.floor(content_w * 0.45), h = row_h },
                TextWidget:new{ text = lbl, face = face_row, bold = true },
            },
            RightContainer:new{
                dimen = Geom:new{ w = math.floor(content_w * 0.55), h = row_h },
                TextWidget:new{ text = val_str, face = face_row },
            },
        }
        table.insert(quotes_group, row)
    end

    local prog_label, prog_ratio = self:getProgressData()
    local prog_header = HorizontalGroup:new{
        LeftContainer:new{
            dimen = Geom:new{ w = math.floor(content_w * 0.6), h = math.floor(base * 0.035) },
            TextWidget:new{ text = prog_label, face = face_foot },
        },
        RightContainer:new{
            dimen = Geom:new{ w = math.floor(content_w * 0.4), h = math.floor(base * 0.035) },
            TextWidget:new{ text = string.format("%.1f%%", prog_ratio * 100), face = face_foot },
        },
    }
    local prog_bar = ProgressWidget:new{
        width = content_w,
        height = math.max(10, math.floor(base * 0.018)),
        percentage = prog_ratio,
        ticks = nil,
        last = nil,
        margin_h = 0,
        margin_v = 0,
        bordersize = 1,
        bordercolor = Blitbuffer.COLOR_BLACK,
        bgcolor = Blitbuffer.COLOR_WHITE,
        fillcolor = Blitbuffer.COLOR_BLACK,
    }

    local sync_info
    if self.status_note then
        sync_info = self.status_note
    elseif self.settings.last_sync_ts and self.settings.last_sync_ts > 0 then
        sync_info = self:tr("updated") .. " " .. os.date("%H:%M", self.settings.last_sync_ts)
    else
        sync_info = self:tr("updated") .. " —"
    end

    local footer_row = HorizontalGroup:new{
        LeftContainer:new{
            dimen = Geom:new{ w = math.floor(content_w * 0.7), h = math.floor(base * 0.04) },
            TextWidget:new{ text = sync_info, face = face_foot },
        },
        RightContainer:new{
            dimen = Geom:new{ w = math.floor(content_w * 0.3), h = math.floor(base * 0.04) },
            TextWidget:new{ text = "[ " .. self:tr("close") .. " ]", face = face_foot, bold = true },
        },
    }

    local sep = LineWidget:new{
        dimen = Geom:new{ w = content_w, h = 1 },
        background = Blitbuffer.COLOR_GRAY,
    }

    local body = VerticalGroup:new{
        align = "center",
        VerticalSpan:new{ width = math.floor(h * 0.025) },
        top_row,
        VerticalSpan:new{ width = math.floor(h * 0.015) },
        clock_widget,
        date_widget,
        VerticalSpan:new{ width = math.floor(h * 0.02) },
        sep,
        VerticalSpan:new{ width = math.floor(h * 0.015) },
        weather_widget,
        VerticalSpan:new{ width = math.floor(h * 0.015) },
        LineWidget:new{ dimen = Geom:new{ w = content_w, h = 1 }, background = Blitbuffer.COLOR_GRAY },
        VerticalSpan:new{ width = math.floor(h * 0.015) },
        quotes_group,
        VerticalSpan:new{ width = math.floor(h * 0.025) },
        prog_header,
        VerticalSpan:new{ width = 4 },
        prog_bar,
        VerticalSpan:new{ width = math.floor(h * 0.02) },
        footer_row,
    }

    return FrameContainer:new{
        dimen = Geom:new{ w = w, h = h },
        bordersize = 0,
        padding = 0,
        background = Blitbuffer.COLOR_WHITE,
        body,
    }
end

function KindleDashboard:showSettingsMenu()
    local dlg
    local buttons = {
        {
            {
                text = self:tr("btn_lang"),
                callback = function()
                    UIManager:close(dlg)
                    self.settings.lang = (self.settings.lang == "en") and "ru" or "en"
                    self:saveSettings()
                    self:redraw(true)
                end,
            },
        },
        {
            {
                text = self:tr("btn_quotes"),
                callback = function()
                    UIManager:close(dlg)
                    self:openTickersDialog()
                end,
            },
        },
        {
            {
                text = self:tr("btn_help"),
                callback = function()
                    UIManager:close(dlg)
                    UIManager:show(InfoMessage:new{ text = self:tr("help_text") })
                end,
            },
        },
        {
            {
                text = self:tr("btn_location"),
                callback = function()
                    UIManager:close(dlg)
                    self:openLocationDialog()
                end,
            },
        },
        {
            {
                text = self:tr("btn_life"),
                callback = function()
                    UIManager:close(dlg)
                    self:openLifeDialog()
                end,
            },
        },
        {
            {
                text = self:tr("btn_wifi") .. (self.settings.auto_wifi and self:tr("on") or self:tr("off")),
                callback = function()
                    UIManager:close(dlg)
                    self.settings.auto_wifi = not self.settings.auto_wifi
                    self:saveSettings()
                    self:showSettingsMenu()
                end,
            },
        },
        {
            {
                text = self:tr("btn_night") .. (self.settings.night_mode and self:tr("on") or self:tr("off")),
                callback = function()
                    UIManager:close(dlg)
                    self.settings.night_mode = not self.settings.night_mode
                    self:saveSettings()
                    self:applyNightPolicy()
                    self:showSettingsMenu()
                end,
            },
        },
        {
            {
                text = self:tr("btn_splash"),
                callback = function()
                    UIManager:close(dlg)
                    self:showRetroSplash(nil)
                end,
            },
        },
        {
            {
                text = self:tr("btn_refresh"),
                callback = function()
                    UIManager:close(dlg)
                    self:triggerSync(true)
                end,
            },
        },
        {
            {
                text = self:tr("btn_close_menu"),
                callback = function()
                    UIManager:close(dlg)
                end,
            },
        },
    }
    dlg = ButtonDialog:new{
        title = self:tr("settings_title"),
        buttons = buttons,
    }
    UIManager:show(dlg)
end

function KindleDashboard:openTickersDialog()
    local input_dlg
    input_dlg = InputDialog:new{
        title = self:tr("quotes_prompt"),
        input = self.settings.tickers,
        buttons = {
            {
                {
                    text = self:tr("close"),
                    callback = function()
                        UIManager:close(input_dlg)
                    end,
                },
                {
                    text = "OK",
                    is_enter_default = true,
                    callback = function()
                        local val = input_dlg:getInputText()
                        UIManager:close(input_dlg)
                        if val and val ~= "" then
                            self.settings.tickers = val
                            self:saveSettings()
                            self:triggerSync(true)
                        end
                    end,
                },
            },
        },
    }
    UIManager:show(input_dlg)
    input_dlg:onShowKeyboard()
end

function KindleDashboard:openLocationDialog()
    local input_dlg
    input_dlg = InputDialog:new{
        title = self:tr("location_prompt"),
        input = self.settings.manual_city or "",
        buttons = {
            {
                {
                    text = self:tr("close"),
                    callback = function()
                        UIManager:close(input_dlg)
                    end,
                },
                {
                    text = "OK",
                    is_enter_default = true,
                    callback = function()
                        local val = input_dlg:getInputText()
                        UIManager:close(input_dlg)
                        self.settings.manual_city = val or ""
                        self:saveSettings()
                        self:triggerSync(true)
                    end,
                },
            },
        },
    }
    UIManager:show(input_dlg)
    input_dlg:onShowKeyboard()
end

function KindleDashboard:openLifeDialog()
    local current = string.format("%s,%d", self.settings.birth_date or "1990-01-01", tonumber(self.settings.life_expectancy) or 80)
    local input_dlg
    input_dlg = InputDialog:new{
        title = self:tr("birth_prompt"),
        input = current,
        buttons = {
            {
                {
                    text = self:tr("close"),
                    callback = function()
                        UIManager:close(input_dlg)
                    end,
                },
                {
                    text = "OK",
                    is_enter_default = true,
                    callback = function()
                        local val = input_dlg:getInputText() or ""
                        UIManager:close(input_dlg)
                        local d, exp = val:match("^%s*(%d%d%d%d%-%d%d%-%d%d)%s*,%s*(%d+)%s*$")
                        if d then
                            self.settings.birth_date = d
                            self.settings.life_expectancy = tonumber(exp) or 80
                            self:saveSettings()
                            self:redraw(false)
                        end
                    end,
                },
            },
        },
    }
    UIManager:show(input_dlg)
    input_dlg:onShowKeyboard()
end

function KindleDashboard:redraw(full_refresh)
    if not self.is_open or not self.view then return end
    UIManager:setDirty(self.view, full_refresh and "full" or "ui")
end

function KindleDashboard:scheduleMinuteTick()
    if not self.is_open then return end
    local sec_to_next_min = 60 - (tonumber(os.date("%S")) or 0)
    UIManager:scheduleIn(sec_to_next_min, function()
        if not self.is_open then return end
        self.tick_count = self.tick_count + 1
        self:applyNightPolicy()

        local is_anti_ghost = (self.tick_count % 30 == 0)
        self:redraw(is_anti_ghost)

        if self.tick_count % (tonumber(self.settings.refresh_interval_min) or 30) == 0 then
            self:triggerSync(false)
        end

        self:scheduleMinuteTick()
    end)
end

function KindleDashboard:showRetroSplash(on_complete)
    if self.splash_view then return end
    local dismissed = false
    local function dismiss()
        if dismissed then return end
        dismissed = true
        if self.splash_view then
            UIManager:close(self.splash_view)
            self.splash_view = nil
        end
        if on_complete then
            on_complete()
        elseif self.is_open then
            self:redraw(true)
        end
    end

    self.splash_view = RetroSplashView:new{
        plugin = self,
        on_dismiss = dismiss,
    }
    UIManager:show(self.splash_view)
    UIManager:scheduleIn(2.2, dismiss)
end

function KindleDashboard:launchMainView()
    if not self.is_open then return end
    self.view = DashboardView:new{ plugin = self }
    UIManager:show(self.view)
    self:triggerSync(false)
    self:scheduleMinuteTick()
end

function KindleDashboard:openDashboard()
    if self.is_open then return end
    self.is_open = true
    self.tick_count = 0

    UIManager:preventStandby()
    self:applyNightPolicy()

    if not self.settings.first_boot_shown then
        self.settings.first_boot_shown = true
        self:saveSettings()
        self:showRetroSplash(function()
            self:launchMainView()
        end)
    else
        self:launchMainView()
    end
end

function KindleDashboard:closeDashboard()
    if not self.is_open then return end
    self.is_open = false

    if self.splash_view then
        UIManager:close(self.splash_view)
        self.splash_view = nil
    end

    if self.night_applied and self.saved_frontlight then
        local powerd = Device:getPowerDevice()
        if powerd and Device:hasFrontlight() then
            powerd:setIntensity(self.saved_frontlight)
        end
        self.night_applied = false
    end

    UIManager:allowStandby()
    if self.view then
        UIManager:close(self.view)
        self.view = nil
    end
end

return KindleDashboard
