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

local I18N = {
    en = {
        plugin_title = "E-Ink Dashboard Pro",
        weather_offline = "Weather: offline (no cached data)",
        updated = "Updated:",
        night_pause = "Night pause ·",
        offline = "offline",
        year_label = "Year",
        life_label = "Life",
        day_label = "Day",
        close = "CLOSE",
        settings_title = "[ SYSTEM SETTINGS ]",  
		help_title = "[ TICKER FORMATS ]",
        btn_lang = "[*] LANG: ENGLISH (EN)",
        btn_time_fmt = "[*] CLOCK: ",
        btn_quotes = "TICKERS & ALIASES",
        btn_help = "TICKER FORMAT HELP",
        btn_location = "LOCATION & COORDINATES",
        btn_life = "LIFE BAR & BIRTH DATE",
        btn_sub_bar = "[*] SECOND BAR: ",
        btn_wifi = "AUTO WI-FI SAVE",
        btn_night = "NIGHT MODE (23-07)",
        btn_splash = "BOOT SPLASH",
		play_splash = "PLAY INTRO SPLASH",
        btn_refresh = "SYNC DATA NOW",
        btn_close_menu = "[ EXIT TO DASHBOARD ]",
        on = "ON",
        off = "OFF",
        quotes_prompt = "Tickers (comma-separated, optional |Alias):",
        location_prompt = "City or lat,lon|Name (empty = Auto IP):",
        btn_preset_auto = "Auto (IP)",
		birth_prompt = "Birth date (DD.MM.YYYY) & lifespan (e.g. 15.05.1990, 80):",
        wifi_waking = "Waking Wi-Fi...",
        low_bat_skip = "Low battery (<15%): auto-sync paused",
                    help_lines = {
            "1. CRYPTO (Binance -> Bybit):",
            "   binance:BTCUSDT|BTC",
            "   bybit:SOLUSDT|SOL",
            "2. STOCKS & FOREX (Yahoo):",
            "   AAPL, ^GSPC|S&P500",
            "   GLD|GOLD, CNYRUB=X|CNY/RUB",
            "3. MOEX (Moscow Exchange):",
            "   moex:SBER|SBER",
            "   moex:IMOEX|MOEX",
            "   moex:SU26238RMFS4|OFZ-238",
        },
        weekdays = { "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday" },
        months = { "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December" },
        wmo = {
            [0] = "Clear", [1] = "Mainly clear", [2] = "Partly cloudy", [3] = "Overcast",
            [45] = "Fog", [48] = "Rime fog", [51] = "Light drizzle", [53] = "Drizzle",
            [61] = "Light rain", [63] = "Rain", [65] = "Heavy rain",
            [71] = "Light snow", [73] = "Snow", [75] = "Heavy snow",
            [80] = "Showers", [95] = "Thunderstorm"
        },
    },
    ru = {
        plugin_title = "E-Ink Dashboard Pro",
        weather_offline = "Погода: нет сети|нет кэша",
        updated = "Обновлено:",
        night_pause = "Ночная пауза ·",
        offline = "офлайн",
        year_label = "Год",
        life_label = "Жизнь",
        day_label = "День",
        close = "ЗАКРЫТЬ",
        settings_title = "[ НАСТРОЙКИ ]",
        help_title = "[ ФОРМАТЫ ТИКЕРОВ ]",
        btn_lang = "[*] ЯЗЫК: РУССКИЙ (RU)",
        btn_time_fmt = "[*] ЧАСЫ: ",
        btn_quotes = "ТИКЕРЫ И АЛИАСЫ",
        btn_help = "СПРАВКА ПО ТИКЕРАМ",
        btn_location = "ГОРОД И КООРДИНАТЫ",
        btn_life = "ШКАЛА ЖИЗНИ И ДАТА",
        btn_sub_bar = "[*] ВТОРАЯ ШКАЛА: ",
        btn_wifi = "АВТО-WI-FI ЭКОНОМИЯ",
        btn_night = "НОЧНОЙ РЕЖИМ (23-07)",
        btn_splash = "ЗАСТАВКА ПРИ ЗАПУСКЕ",
		play_splash = "ПОКАЗАТЬ ЗАСТАВКУ",
        btn_refresh = "ОБНОВИТЬ ДАННЫЕ",
        btn_close_menu = "[ ВЕРНУТЬСЯ НА ЭКРАН ]",
        on = "ВКЛ",
        off = "ВЫКЛ",
        quotes_prompt = "Тикеры через запятую (можно |Имя):",
        location_prompt = "Город или lat,lon|Имя (пусто = Авто IP):",
        btn_preset_auto = "Авто (по IP)",
		birth_prompt = "Дата рождения (ДД.ММ.ГГГГ) и срок (напр. 15.05.1990, 80):",
        wifi_waking = "Включение Wi-Fi...",
        low_bat_skip = "Заряд <15%: авто-синхронизация на паузе",
               help_lines = {
            "1. КРИПТА (Binance -> Bybit):",
            "   binance:BTCUSDT|BTC",
            "   bybit:SOLUSDT|SOL",
            "2. АКЦИИ И ВАЛЮТЫ (Yahoo):",
            "   AAPL, ^GSPC|S&P500",
            "   CNYRUB=X|CNY/RUB",
            "3. МОСБИРЖА (MOEX):",
            "   moex:SBER|SBER",
            "   moex:IMOEX|MOEX",
            "   moex:SU26238RMFS4|ОФЗ-238",
        },
        weekdays = { "Воскресенье", "Понедельник", "Вторник", "Среда", "Четверг", "Пятница", "Суббота" },
        months = { "января", "февраля", "марта", "апреля", "мая", "июня", "июля", "августа", "сентября", "октября", "ноября", "декабря" },
                wmo = {
            [0] = "Ясно", [1] = "Преим. ясно", [2] = "Облачно", [3] = "Пасмурно",
            [45] = "Туман", [48] = "Изморозь", [51] = "Слабо моросит", [53] = "Моросит",
            [61] = "Неб. дождь", [63] = "Дождь", [65] = "Сильный дождь",
            [71] = "Неб. снег", [73] = "Снег", [75] = "Сильный снег",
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
	use_12h = false,
    boot_splash = true,
        tickers = "binance:BTCUSDT|BTC, binance:ETHUSDT|ETH, ^GSPC|S&P500, GC=F|GOLD, CNYRUB=X|CNY/RUB",
    manual_city = "",
    cached_city = "Auto (IP)",
    cached_lat = nil,
    cached_lon = nil,
    cached_tz_offset = 0,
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

local function buildRetroFrame(w, h, title_text, content_widget)
    local base = math.min(w, h)
    local box_w = math.floor(w * 0.88)
    local inner_w = box_w - 36
    local face_hdr = Font:getFace("cfont", math.max(15, math.floor(base * 0.023)))

    local top_bar = FrameContainer:new{
        dimen = Geom:new{ w = inner_w, h = math.floor(base * 0.052) },
        bordersize = 0,
        padding = 4,
        background = Blitbuffer.COLOR_BLACK,
        CenterContainer:new{
            dimen = Geom:new{ w = inner_w - 8, h = math.floor(base * 0.044) },
            TextWidget:new{
                text = title_text,
                face = face_hdr,
                fgcolor = Blitbuffer.COLOR_WHITE,
                bold = true,
            },
        },
    }

    local box_content = VerticalGroup:new{
        align = "center",
        top_bar,
        VerticalSpan:new{ width = math.floor(base * 0.020) },
        content_widget,
    }

    local inner_frame = FrameContainer:new{
        bordersize = 3,
        padding = 12,
        color = Blitbuffer.COLOR_BLACK,
        background = Blitbuffer.COLOR_WHITE,
        box_content,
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

-- 8-bit Retro Settings & Help Overlay
local RetroMenuView = InputContainer:extend{
    title = "",
    items = nil,
    on_close_cb = nil,
    covers_fullscreen = true,
    modal = true,
    is_always_active = true,
}

function RetroMenuView:init()
    self.dimen = Geom:new{ w = Screen:getWidth(), h = Screen:getHeight() }
    self.row_rects = {}
    self.ges_events = {
        Tap = {
            GestureRange:new{
                ges = "tap",
                range = self.dimen,
            }
        },
    }
    if Device:hasKeys() then
        self.key_events.Close = { { Device.input.group.Back } }
    end
end

function RetroMenuView:onShow()
    UIManager:setDirty(self, "full")
    return true
end

function RetroMenuView:closeSelf()
    UIManager:close(self)
    if self.on_close_cb then
        self.on_close_cb()
    end
end

function RetroMenuView:onClose()
    self:closeSelf()
    return true
end

function RetroMenuView:onTap(_, ges)
    local y = ges.pos.y
    for _, r in ipairs(self.row_rects) do
        if y >= r.y1 and y <= r.y2 and r.callback then
            r.callback()
            return true
        end
    end
    return true
end

function RetroMenuView:paintTo(bb, x, y)
    local w = Screen:getWidth()
    local h = Screen:getHeight()
    self.dimen.w = w
    self.dimen.h = h
    local base = math.min(w, h)
    local box_w = math.floor(w * 0.88)
    local inner_w = box_w - 36
    local row_h = math.floor(base * 0.056)
    local gap_h = math.floor(base * 0.012)
    local face_item = Font:getFace("cfont", math.max(15, math.floor(base * 0.023)))

    local list_group = VerticalGroup:new{ align = "left" }
    for idx, item in ipairs(self.items or {}) do
        local is_action = item.callback ~= nil
        local label = is_action and ("> " .. item.text) or item.text
        local row_widget
        if item.is_exit then
            row_widget = FrameContainer:new{
                dimen = Geom:new{ w = inner_w, h = row_h },
                bordersize = 2,
                padding = 2,
                color = Blitbuffer.COLOR_BLACK,
                background = Blitbuffer.COLOR_WHITE,
                CenterContainer:new{
                    dimen = Geom:new{ w = inner_w - 8, h = row_h - 8 },
                    TextWidget:new{ text = item.text, face = face_item, bold = true },
                },
            }
        else
            row_widget = LeftContainer:new{
                dimen = Geom:new{ w = inner_w, h = row_h },
                TextWidget:new{ text = label, face = face_item, bold = is_action },
            }
        end
        table.insert(list_group, row_widget)
        if idx < #(self.items or {}) then
            table.insert(list_group, VerticalSpan:new{ width = gap_h })
        end
    end

    local full_widget = buildRetroFrame(w, h, self.title, list_group)
    local list_sz = list_group:getSize()
    local hdr_h = math.floor(base * 0.052) + math.floor(base * 0.020)
    local frame_top = math.floor((h - list_sz.h - hdr_h - 38) / 2) + 19 + hdr_h
    self.row_rects = {}
    local cur_y = frame_top
    for _, item in ipairs(self.items or {}) do
        table.insert(self.row_rects, {
            y1 = cur_y - 4,
            y2 = cur_y + row_h + 4,
            callback = item.callback,
        })
        cur_y = cur_y + row_h + gap_h
    end
    full_widget:paintTo(bb, x, y)
end

-- 8-bit Arcade Pixel-Assembly Retro Splash Screen
local PIXEL_FONT_5X7 = {
    ["A"] = { "01110", "10001", "10001", "11111", "10001", "10001", "10001" },
    ["B"] = { "11110", "10001", "10001", "11110", "10001", "10001", "11110" },
    ["C"] = { "01111", "10000", "10000", "10000", "10000", "10000", "01111" },
    ["D"] = { "11110", "10001", "10001", "10001", "10001", "10001", "11110" },
    ["E"] = { "11111", "10000", "10000", "11110", "10000", "10000", "11111" },
    ["F"] = { "11111", "10000", "10000", "11110", "10000", "10000", "10000" },
    ["H"] = { "10001", "10001", "10001", "11111", "10001", "10001", "10001" },
    ["I"] = { "11111", "00100", "00100", "00100", "00100", "00100", "11111" },
    ["L"] = { "10000", "10000", "10000", "10000", "10000", "10000", "11111" },
    ["N"] = { "10001", "11001", "10101", "10011", "10001", "10001", "10001" },
    ["O"] = { "01110", "10001", "10001", "10001", "10001", "10001", "01110" },
    ["R"] = { "11110", "10001", "10001", "11110", "10100", "10010", "10001" },
    ["S"] = { "01111", "10000", "10000", "01110", "00001", "00001", "11110" },
    ["T"] = { "11111", "00100", "00100", "00100", "00100", "00100", "00100" },
    ["U"] = { "10001", "10001", "10001", "10001", "10001", "10001", "01110" },
    ["V"] = { "10001", "10001", "10001", "10001", "10001", "01010", "00100" },
    ["W"] = { "10001", "10001", "10001", "10101", "10101", "11011", "10001" },
    ["Y"] = { "10001", "10001", "01010", "00100", "00100", "00100", "00100" },
    ["'"] = { "00100", "00100", "00000", "00000", "00000", "00000", "00000" },
    ["!"] = { "00100", "00100", "00100", "00100", "00100", "00000", "00100" },
    [" "] = { "00000", "00000", "00000", "00000", "00000", "00000", "00000" },
}

local RetroSplashView = InputContainer:extend{
    plugin = nil,
    on_dismiss = nil,
    frame = 1,
    total_frames = 7,
    covers_fullscreen = true,
    is_fullscreen = true,
    modal = true,
    is_always_active = true,
}

function RetroSplashView:init()
    self.dimen = Geom:new{ w = Screen:getWidth(), h = Screen:getHeight() }
    self.frame = 1
    self.ges_events = {
        Tap = { GestureRange:new{ ges = "tap", range = self.dimen } },
    }
    if Device:hasKeys() then
        self.key_events.Close = { { Device.input.group.Back } }
    end
end

function RetroSplashView:onShow()
    UIManager:setDirty(self, "full")
    return true
end

function RetroSplashView:onUpdatePos()
    return true
end

function RetroSplashView:onTap()
    if self.on_dismiss then
        self.on_dismiss()
    end
    return true
end

function RetroSplashView:onClose()
    return self:onTap()
end

function RetroSplashView:buildTargetBlocks(w, h)
    local lines = { "YOU CAN'T FALL", "IN LOVE WITH A", "SECULAR BULL TREND!" }
    local max_cols = 19 * 6 - 1
    local total_rows = 3 * 7 + 2 * 4
    local px = math.max(3, math.min(math.floor((w * 0.84) / max_cols), math.floor((h * 0.45) / total_rows)))
    local total_h = total_rows * px
    local start_y = math.floor((h - total_h) / 2) - math.floor(px * 1.5)
    local min_x = math.floor((w - max_cols * px) / 2)
    local span_w = math.max(1, max_cols * px)
    local blocks = {}

    for li, line in ipairs(lines) do
        local line_cols = #line * 6 - 1
        local start_x = math.floor((w - line_cols * px) / 2)
        local line_y = start_y + (li - 1) * 11 * px
        for ci = 1, #line do
            local ch = line:sub(ci, ci)
            local glyph = PIXEL_FONT_5X7[ch] or PIXEL_FONT_5X7[" "]
            local char_x = start_x + (ci - 1) * 6 * px
            for r = 1, 7 do
                local row_bits = glyph[r]
                for c = 1, 5 do
                    if row_bits:sub(c, c) == "1" then
                        local tx = char_x + (c - 1) * px
                        local ty = line_y + (r - 1) * px
                        local sx, sy, lag
                        if li == 1 then
                            sx = math.max(0, tx - math.floor(w * 0.42))
                            sy = math.max(0, ty - math.floor(h * 0.18))
                            lag = (ci - 1) * 0.02
                        elseif li == 2 then
                            sx = math.min(w - px, tx + math.floor(w * 0.42))
                            sy = ty
                            lag = (#line - ci) * 0.02 + 0.04
                        else
                            local from_left = (ci <= 10)
                            sx = from_left and math.max(0, tx - math.floor(w * 0.38)) or math.min(w - px, tx + math.floor(w * 0.38))
                            sy = math.min(h - px, ty + math.floor(h * 0.22))
                            lag = math.abs(ci - 10) * 0.022 + 0.06
                        end
                        local x_ratio = math.max(0, math.min(1, (tx - min_x) / span_w))
                        table.insert(blocks, {
                            tx = tx, ty = ty, sx = sx, sy = sy,
                            size = px, lag = lag, x_ratio = x_ratio,
                        })
                    end
                end
            end
        end
    end
    return blocks, px, start_y, total_h
end

function RetroSplashView:paintTo(bb, x, y)
    local w = Screen:getWidth()
    local h = Screen:getHeight()
    self.dimen.w = w
    self.dimen.h = h
    bb:paintRect(0, 0, w, h, Blitbuffer.COLOR_WHITE)

    local blocks, px, start_y, total_h = self:buildTargetBlocks(w, h)
    local curve = { 0.15, 0.36, 0.60, 0.84, 1.04, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0 }
    local bar_steps = { 2, 5, 8, 11, 14, 16, 18, 20, 22, 24, 24 }
    local f = math.max(1, math.min(#curve, self.frame or 1))
    local base_t = curve[f]

    local bar_fill = nil
    if f == 6 then
        bar_fill = 0.05
    elseif f == 7 then
        bar_fill = 0.25
    elseif f == 8 then
        bar_fill = 0.50
    elseif f == 9 then
        bar_fill = 0.75
    elseif f == 10 then
        bar_fill = 0.92
    end

    for _, b in ipairs(blocks) do
        local local_t
        if f >= 6 then
            local_t = 1.0
        elseif f == 5 then
            local_t = 1.04
        else
            local_t = math.max(0, math.min(1.02, (base_t - b.lag) / math.max(0.25, 1.0 - b.lag)))
        end
        local cx = math.floor(b.sx + (b.tx - b.sx) * local_t + 0.5)
        local cy = math.floor(b.sy + (b.ty - b.sy) * local_t + 0.5)

        local color = Blitbuffer.COLOR_BLACK
        if bar_fill then
            local d = b.x_ratio - bar_fill
            if d <= 0 then
                color = Blitbuffer.COLOR_BLACK
            elseif d <= 0.14 then
                color = Blitbuffer.COLOR_DARK_GRAY
            elseif d <= 0.28 then
                color = Blitbuffer.COLOR_GRAY
            else
                color = Blitbuffer.COLOR_LIGHT_GRAY
            end
        end
        bb:paintRect(cx, cy, b.size, b.size, color)
    end

    -- 24-segment quarter-colored DOS progress bar under the title (matches Life/Year bars)
    local bar_w = math.floor(w * 0.84)
    local bar_x = math.floor((w - bar_w) / 2)
    local seg_h = math.max(8, math.floor(px * 1.1))
    local bar_h = seg_h + 6
    local bar_y = start_y + total_h + math.floor(px * 2.6)

    bb:paintRect(bar_x, bar_y, bar_w, bar_h, Blitbuffer.COLOR_BLACK)
    bb:paintRect(bar_x + 1, bar_y + 1, bar_w - 2, bar_h - 2, Blitbuffer.COLOR_WHITE)

    local segments = 24
    local gap = 2
    local inner_w = bar_w - 6
    local avail_w = inner_w - gap * (segments - 1)
    local base_seg_w = math.max(3, math.floor(avail_w / segments))
    local remainder = avail_w - base_seg_w * segments
    local active_blocks = bar_steps[f] or 24
    local completed_quarters = math.floor(active_blocks / 6)
    local black_blocks = completed_quarters * 6

    local cur_x = bar_x + 3
    local cur_y = bar_y + 3
    for s = 1, segments do
        local cur_w = base_seg_w + (s <= remainder and 1 or 0)
        if s <= active_blocks then
            local seg_color = (s <= black_blocks) and Blitbuffer.COLOR_BLACK or Blitbuffer.COLOR_DARK_GRAY
            bb:paintRect(cur_x, cur_y, cur_w, seg_h, seg_color)
        end
        cur_x = cur_x + cur_w + gap
    end
end

-- Main Fullscreen Dashboard Widget
local DashboardView = InputContainer:extend{
    plugin = nil,
    covers_fullscreen = true,
    is_fullscreen = true,
    ink_stage = 4,
}

function DashboardView:onUpdatePos()
    return true
end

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
    if Device:hasKeys() then
        self.key_events.Close = { { Device.input.group.Back } }
    end
end

function DashboardView:onShow()
    UIManager:setDirty(self, "ui")
    return true
end

function DashboardView:onClose()
    self.plugin:closeDashboard()
    return true
end

function DashboardView:onCloseWidget()
    UIManager:setDirty(nil, "full")
end

function DashboardView:onTap(_, ges)
    local x = ges.pos.x
    local y = ges.pos.y
    local w = Screen:getWidth()
    local h = Screen:getHeight()
    if y >= h * 0.86 or (y >= h * 0.80 and x >= w * 0.55) then
        self.plugin:closeDashboard()
    elseif y < h * 0.30 then
        self.plugin:showSettingsMenu()
    else
        self.plugin:triggerSync(true)
    end
    return true
end

function DashboardView:onSwipe(_, ges)
    if ges.direction == "left" or ges.direction == "right" then
        self.plugin:toggleProgressMode()
        return true
    elseif ges.direction == "south" then
        self.plugin:closeDashboard()
        return true
    end
    return false
end

function DashboardView:paintTo(bb, x, y)
    local w = Screen:getWidth()
    local h = Screen:getHeight()
    self.dimen.w = w
    self.dimen.h = h
    bb:paintRect(0, 0, w, h, Blitbuffer.COLOR_WHITE)
    local widget = self.plugin:buildWidget(self.ink_stage)
    if widget then
        widget:paintTo(bb, x, y)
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
        title = _("E-Ink Dashboard Pro"),
        general = true,
    })
end

function KindleDashboard:onOpenKindleDashboard()
    self:openDashboard()
    return true
end

function KindleDashboard:addToMainMenu(menu_items)
    menu_items.kindledashboard = {
        text = _("E-Ink Dashboard Pro"),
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
            ["User-Agent"] = "KOReader-KindleDashboard/2.3.1 (https://github.com)",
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
function KindleDashboard:reverseGeocode(lat, lon)
    local lang = self.settings.lang == "ru" and "ru" or "en"
    local base = "https://nominatim." .. "openstreetmap.org" .. "/reverse?format=jsonv2&lat=%s&lon=%s&accept-language=%s"
    local url = string.format(base, tostring(lat), tostring(lon), lang)
    local raw = self:httpGet(url, 5)
    if raw then
        local ok, data = pcall(json.decode, raw)
        if ok and data then
            local addr = data.address or {}
            local name = addr.city or addr.town or addr.province or addr.state or addr.county or data.name
            if name and name ~= "" then
                return name
            end
        end
    end
    return nil
end

function KindleDashboard:resolveLocation()
    local manual = (self.settings.manual_city or ""):match("^%s*(.-)%s*$")
    if manual ~= "" then
        local lat_s, lon_s, custom_lbl = manual:match("^([%-]?%d+%.?%d*)%s*,%s*([%-]?%d+%.?%d*)%s*|?%s*(.*)$")
        if lat_s and lon_s then
            local lat_n = tonumber(lat_s)
            local lon_n = tonumber(lon_s)
            self.settings.cached_lat = lat_n
            self.settings.cached_lon = lon_n
            if custom_lbl and custom_lbl ~= "" then
                self.settings.cached_city = custom_lbl
            else
                local resolved_name = self:reverseGeocode(lat_n, lon_n)
                self.settings.cached_city = resolved_name or string.format("%.2f, %.2f", lat_n, lon_n)
            end
            return true
        end
        local q = self:urlEncode(manual)
        local geo_url = "https://geocoding-api." .. "open-meteo.com" .. "/v1/search?name=" .. q .. "&count=1&format=json"
        local raw = self:httpGet(geo_url, 6)
        if raw then
            local ok, data = pcall(json.decode, raw)
            if ok and data and data.results and data.results[1] then
                local r = data.results[1]
                self.settings.cached_city = r.name or manual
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
    local ip_url = "http://ip-api." .. "com" .. "/json/?fields=status,city,lat,lon,offset"
    local raw_ip = self:httpGet(ip_url, 5)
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
    local base = "https://api." .. "open-meteo.com" .. "/v1/forecast?latitude=%s&longitude=%s&current=temperature_2m,apparent_temperature,weather_code,wind_speed_10m&timezone=auto"
    local url = string.format(base, tostring(lat), tostring(lon))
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
    local binance_url = "https://data-api." .. "binance.vision" .. "/api/v3/ticker/24hr?symbol=" .. sym
    local raw = self:httpGet(binance_url, 5)
    if raw then
        local ok, data = pcall(json.decode, raw)
        if ok and data and data.lastPrice then
            return tonumber(data.lastPrice), tonumber(data.priceChangePercent) or 0
        end
    end
    local bybit_url = "https://api." .. "bybit.com" .. "/v5/market/tickers?category=spot&symbol=" .. sym
    local raw_b = self:httpGet(bybit_url, 5)
    if raw_b then
        local ok_b, data_b = pcall(json.decode, raw_b)
        if ok_b and data_b and data_b.result and data_b.result.list and data_b.result.list[1] then
            local item = data_b.result.list[1]
            local pct = (tonumber(item.price24hPcnt) or 0) * 100
            return tonumber(item.lastPrice), pct
        end
    end
    return nil
end

function KindleDashboard:fetchBybitOnly(symbol)
    local sym = symbol:upper():gsub("[^A-Z0-9]", "")
    local bybit_url = "https://api." .. "bybit.com" .. "/v5/market/tickers?category=spot&symbol=" .. sym
    local raw = self:httpGet(bybit_url, 5)
    if raw then
        local ok, data = pcall(json.decode, raw)
        if ok and data and data.result and data.result.list and data.result.list[1] then
            local item = data.result.list[1]
            local pct = (tonumber(item.price24hPcnt) or 0) * 100
            return tonumber(item.lastPrice), pct
        end
    end
    return nil
end

function KindleDashboard:fetchMoex(secid)
    local id = secid:upper()
    local host = "https://iss." .. "moex.com"
    local endpoints = {
        host .. "/iss/engines/stock/markets/shares/boards/TQBR/securities/" .. id .. ".json?iss.meta=off&iss.only=marketdata",
        host .. "/iss/engines/stock/markets/bonds/boards/TQOB/securities/" .. id .. ".json?iss.meta=off&iss.only=marketdata",
        host .. "/iss/engines/stock/markets/index/boards/SNDX/securities/" .. id .. ".json?iss.meta=off&iss.only=marketdata",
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
                    return tonumber(price), pct
                end
            end
        end
    end
    return nil
end

function KindleDashboard:fetchYahoo(symbol)
    local dot = string.char(46)
local url = "https://query1" .. dot .. "finance" .. dot .. "yahoo" .. dot .. "com/v8/finance/chart/" .. self:urlEncode(symbol) .. "?interval=1d&range=2d"
    local raw = self:httpGet(url, 5)
    if raw then
        local ok, data = pcall(json.decode, raw)
        if ok and data and data.chart and data.chart.result and data.chart.result[1] then
            local meta = data.chart.result[1].meta
            if meta and meta.regularMarketPrice then
                local price = tonumber(meta.regularMarketPrice)
                local prev = tonumber(meta.chartPreviousClose) or price
                local pct = prev ~= 0 and ((price - prev) / prev * 100) or 0
                return price, pct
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

function KindleDashboard:getDualProgressData()
    local now = os.time()
    local t = os.date("*t", now)

    local d_s, m_s, y_s = (self.settings.birth_date or "01.01.1990"):match("^(%d%d)%.(%d%d)%.(%d%d%d%d)$")
    if not d_s then
        y_s, m_s, d_s = (self.settings.birth_date or "1990-01-01"):match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
    end
    local by = tonumber(y_s) or 1990
    local bm = tonumber(m_s) or 1
    local bd = tonumber(d_s) or 1
    local exp_years = math.max(1, tonumber(self.settings.life_expectancy) or 80)
    local lived_years = (t.year - by) + ((t.month - bm) / 12.0) + ((t.day - bd) / 365.2425)
    local life_ratio = math.max(0, math.min(1, lived_years / exp_years))

    local sub_label, sub_ratio
    if self.settings.progress_mode == "day" then
        local sec_today = t.hour * 3600 + t.min * 60 + t.sec
        sub_label = self:tr("day_label")
        sub_ratio = math.max(0, math.min(1, sec_today / 86400))
    else
        local start_y = os.time{ year = t.year, month = 1, day = 1, hour = 0 }
        local end_y = os.time{ year = t.year + 1, month = 1, day = 1, hour = 0 }
        sub_label = self:tr("year_label")
        sub_ratio = math.max(0, math.min(1, (now - start_y) / math.max(1, end_y - start_y)))
    end

    return self:tr("life_label"), life_ratio, sub_label, sub_ratio
end

function KindleDashboard:toggleProgressMode()
    self.settings.progress_mode = (self.settings.progress_mode == "year") and "day" or "year"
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

function KindleDashboard:buildBatteryWidget(bat_cap, is_chg, face_top, row_h)
    local cap = math.max(0, math.min(100, tonumber(bat_cap) or 0))
    local icon_w = 34
    local icon_h = 18
    local inner_w = icon_w - 6
    local inner_h = icon_h - 6

    local body_fill = LeftContainer:new{
        dimen = Geom:new{ w = inner_w, h = inner_h },
        ProgressWidget:new{
            width = inner_w,
            height = inner_h,
            percentage = cap / 100,
            margin_h = 0,
            margin_v = 0,
            bordersize = 0,
            bgcolor = Blitbuffer.COLOR_WHITE,
            fillcolor = Blitbuffer.COLOR_BLACK,
        },
    }

    local bat_box = FrameContainer:new{
        dimen = Geom:new{ w = icon_w, h = icon_h },
        bordersize = 2,
        padding = 1,
        color = Blitbuffer.COLOR_BLACK,
        background = Blitbuffer.COLOR_WHITE,
        body_fill,
    }

    local bat_tip = FrameContainer:new{
        dimen = Geom:new{ w = 3, h = 8 },
        bordersize = 0,
        padding = 0,
        background = Blitbuffer.COLOR_BLACK,
        VerticalSpan:new{ width = 8 },
    }

    local pct_txt = string.format(" %d%%%s", cap, is_chg and "+" or "")
    local grp = HorizontalGroup:new{
        align = "center",
        bat_box,
        bat_tip,
        TextWidget:new{ text = pct_txt, face = face_top },
    }
    return RightContainer:new{
        dimen = Geom:new{ w = math.floor(Screen:getWidth() * 0.35), h = row_h },
        grp,
    }
end

function KindleDashboard:buildWidget(ink_stage)
    local w = Screen:getWidth()
    local h = Screen:getHeight()
    local base = math.min(w, h)
    local is_landscape = w > h
    local pad_x = math.floor(w * 0.06)
    local content_w = w - pad_x * 2
    local face_top = Font:getFace("cfont", math.max(14, math.floor(base * 0.023)))
    local clock_scale = self.settings.use_12h and (is_landscape and 0.088 or 0.095) or (is_landscape and 0.135 or 0.155)
    local face_clock = Font:getFace("cfont", math.max(36, math.floor(base * clock_scale)))
    local face_date = Font:getFace("cfont", math.max(16, math.floor(base * 0.027)))
    local face_weather = Font:getFace("cfont", math.max(14, math.floor(base * 0.022)))
    local face_row = Font:getFace("cfont", math.max(17, math.floor(base * 0.028)))
    local face_foot = Font:getFace("cfont", math.max(14, math.floor(base * 0.022)))

    local stg = ink_stage or 3
    local c_top = (stg >= 1) and Blitbuffer.COLOR_BLACK or Blitbuffer.COLOR_WHITE
    local c_mid = (stg >= 2) and Blitbuffer.COLOR_BLACK or Blitbuffer.COLOR_WHITE
    local c_bot = (stg >= 3) and Blitbuffer.COLOR_BLACK or Blitbuffer.COLOR_WHITE
    local c_line = (stg >= 2) and Blitbuffer.COLOR_GRAY or Blitbuffer.COLOR_WHITE

    local powerd = Device:getPowerDevice()
    local bat_cap = powerd and powerd:getCapacity() or 100
    local is_chg = powerd and powerd:isCharging()
    local top_left_w = math.floor(content_w * 0.62)
    local top_right_w = content_w - top_left_w
    local city_str = self:truncateText(self.settings.cached_city or "", face_top, top_left_w - 8)
    local top_h = math.floor(base * 0.042)

    local top_row = HorizontalGroup:new{
        LeftContainer:new{
            dimen = Geom:new{ w = top_left_w, h = top_h },
            TextWidget:new{ text = city_str, face = face_top, fgcolor = c_top },
        },
        RightContainer:new{
            dimen = Geom:new{ w = top_right_w, h = top_h },
            self:buildBatteryWidget(bat_cap, is_chg, face_top, top_h),
        },
    }

    local clock_str = self.settings.use_12h and os.date("%I:%M %p"):gsub("^0", "") or os.date("%H:%M")
    local clock_h = math.floor(h * (is_landscape and 0.24 or 0.20))
    local clock_widget = CenterContainer:new{
        dimen = Geom:new{ w = content_w, h = clock_h },
        TextWidget:new{ text = clock_str, face = face_clock, fgcolor = c_top, bold = true },
    }

    local date_h = math.floor(base * 0.048)
    local date_str = self:truncateText(self:getFormattedDate(), face_date, content_w)
    local date_widget = CenterContainer:new{
        dimen = Geom:new{ w = content_w, h = date_h },
        TextWidget:new{ text = date_str, face = face_date, fgcolor = c_top },
    }

    local weather_text
    local cw = self.settings.cached_weather
    if cw and cw.temp then
        local lang = self.settings.lang == "ru" and "ru" or "en"
        local desc = I18N[lang].wmo[cw.code] or ""
        if lang == "ru" then
            weather_text = string.format("%+.1f°C · %s · %.0f км/ч", cw.temp, desc, cw.wind or 0)
        else
            weather_text = string.format("%+.1f°C · %s · %.0f km/h", cw.temp, desc, cw.wind or 0)
        end
    else
        weather_text = self:tr("weather_offline")
    end
    weather_text = self:truncateText(weather_text, face_weather, content_w)
    local weather_h = math.floor(base * 0.046)
    local weather_widget = LeftContainer:new{
        dimen = Geom:new{ w = content_w, h = weather_h },
        TextWidget:new{ text = weather_text, face = face_weather, fgcolor = c_mid },
    }

    local quotes_group = VerticalGroup:new{ align = "left" }
    local quotes = self.settings.cached_quotes or {}
    local max_rows = is_landscape and 3 or 6
    local row_h = math.floor(base * 0.056)
    local row_gap = math.floor(base * 0.022)
    local count_rows = math.min(#quotes, max_rows)
    for i = 1, count_rows do
        local q = quotes[i]
        local lbl = self:truncateText(q.label, face_row, math.floor(content_w * 0.42))
        local pct_sign = q.pct >= 0 and "+" or ""
        local val_str = string.format("%s  (%s%.2f%%)", q.price, pct_sign, q.pct)
                local row = HorizontalGroup:new{
            LeftContainer:new{
                dimen = Geom:new{ w = math.floor(content_w * 0.45), h = row_h },
                TextWidget:new{ text = lbl, face = face_row, fgcolor = c_mid, bold = true },
            },
            RightContainer:new{
                dimen = Geom:new{ w = math.floor(content_w * 0.55), h = row_h },
                TextWidget:new{ text = val_str, face = face_row, fgcolor = c_mid },
            },
        }
        table.insert(quotes_group, row)
        if i < count_rows then
            table.insert(quotes_group, VerticalSpan:new{ width = row_gap })
        end
    end

        local sync_info
    if self.status_note then
        sync_info = self.status_note
    elseif self.settings.last_sync_ts and self.settings.last_sync_ts > 0 then
        local prefix = self:isNightTime() and self:tr("night_pause") or self:tr("updated")
        sync_info = prefix .. " " .. os.date("%H:%M", self.settings.last_sync_ts)
    else
        local prefix = self:isNightTime() and self:tr("night_pause") or self:tr("updated")
        sync_info = prefix .. " —"
    end

    local foot_h = math.floor(base * 0.052)
    local footer_row = HorizontalGroup:new{
        LeftContainer:new{
            dimen = Geom:new{ w = math.floor(content_w * 0.65), h = foot_h },
            TextWidget:new{ text = sync_info, face = face_foot, fgcolor = (stg >= 3) and Blitbuffer.COLOR_DARK_GRAY or Blitbuffer.COLOR_WHITE },
        },
        RightContainer:new{
            dimen = Geom:new{ w = math.floor(content_w * 0.35), h = foot_h },
            TextWidget:new{ text = "[ " .. self:tr("close") .. " ]", face = face_foot, fgcolor = c_bot, bold = true },
        },
    }

    local life_lbl, life_ratio, sub_lbl, sub_ratio = self:getDualProgressData()
    local prog_hdr_h = math.floor(base * 0.044)
    local left_col_w = math.floor(content_w * 0.6)
    local right_col_w = content_w - left_col_w

    local function makeBarBlock(lbl, ratio)
        local hdr = HorizontalGroup:new{
            LeftContainer:new{
                dimen = Geom:new{ w = left_col_w, h = prog_hdr_h },
                TextWidget:new{ text = lbl, face = face_foot, fgcolor = c_bot },
            },
            RightContainer:new{
                dimen = Geom:new{ w = right_col_w, h = prog_hdr_h },
                TextWidget:new{ text = string.format("%.1f%%", ratio * 100), face = face_foot, fgcolor = c_bot },
            },
        }

        local segments = 24
        local gap = 2
        local inner_w = content_w - 6
        local total_gaps = gap * (segments - 1)
        local avail_w = inner_w - total_gaps
        local base_seg_w = math.max(4, math.floor(avail_w / segments))
        local remainder = avail_w - base_seg_w * segments
        local seg_h = math.max(10, math.floor(base * 0.012))
        local completed_quarters = math.floor(ratio * 4)
        local black_blocks = math.min(segments, completed_quarters * 6)
        local total_active_blocks = math.min(segments, math.floor(ratio * segments + 0.5))

        local seg_row = HorizontalGroup:new{ align = "center" }
        for s = 1, segments do
            local block_color = Blitbuffer.COLOR_WHITE
            if stg >= 3 then
                if s <= black_blocks then
                    block_color = Blitbuffer.COLOR_BLACK
                elseif s <= total_active_blocks then
                    block_color = Blitbuffer.COLOR_DARK_GRAY
                end
            end

            local cur_w = base_seg_w + (s <= remainder and 1 or 0)
            table.insert(seg_row, FrameContainer:new{
                dimen = Geom:new{ w = cur_w, h = seg_h },
                bordersize = 0,
                padding = 0,
                background = block_color,
                LineWidget:new{
                    dimen = Geom:new{ w = cur_w, h = seg_h },
                    background = block_color,
                },
            })

            if s < segments then
                table.insert(seg_row, FrameContainer:new{
                    dimen = Geom:new{ w = gap, h = seg_h },
                    bordersize = 0,
                    padding = 0,
                    background = Blitbuffer.COLOR_WHITE,
                    LineWidget:new{
                        dimen = Geom:new{ w = gap, h = seg_h },
                        background = Blitbuffer.COLOR_WHITE,
                    },
                })
            end
        end

        local bar = FrameContainer:new{
            dimen = Geom:new{ w = content_w, h = seg_h + 6 },
            bordersize = 1,
            padding = 2,
            color = c_bot,
            background = Blitbuffer.COLOR_WHITE,
            LeftContainer:new{
                dimen = Geom:new{ w = inner_w, h = seg_h },
                seg_row,
            },
        }

        return VerticalGroup:new{
            align = "center",
            hdr,
            VerticalSpan:new{ width = 3 },
            bar,
        }
    end

        local top_block = VerticalGroup:new{
        align = "center",
        VerticalSpan:new{ width = math.floor(h * 0.025) },
        top_row,
        VerticalSpan:new{ width = math.floor(h * 0.015) },
        clock_widget,
        VerticalSpan:new{ width = math.floor(h * 0.016) },
        date_widget,
        VerticalSpan:new{ width = math.floor(h * 0.022) },
        LineWidget:new{ dimen = Geom:new{ w = content_w, h = 1 }, background = c_line },
        VerticalSpan:new{ width = math.floor(h * 0.016) },
        weather_widget,
        VerticalSpan:new{ width = math.floor(h * 0.016) },
        LineWidget:new{ dimen = Geom:new{ w = content_w, h = 1 }, background = c_line },
        VerticalSpan:new{ width = math.floor(h * 0.018) },
        quotes_group,
    }
    local bottom_block = VerticalGroup:new{
        align = "center",
        makeBarBlock(life_lbl, life_ratio),
        VerticalSpan:new{ width = math.floor(h * 0.014) },
        makeBarBlock(sub_lbl, sub_ratio),
        VerticalSpan:new{ width = math.floor(h * 0.018) },
        footer_row,
        VerticalSpan:new{ width = math.floor(h * 0.020) },
    }
    local top_sz = top_block:getSize()
    local bot_sz = bottom_block:getSize()
    local flex_gap = math.max(math.floor(h * 0.02), h - top_sz.h - bot_sz.h)
    local body = VerticalGroup:new{
        align = "center",
        top_block,
        VerticalSpan:new{ width = flex_gap },
        bottom_block,
    }
    return FrameContainer:new{
        dimen = Geom:new{ w = w, h = h },
        bordersize = 0,
        padding = 0,
        background = Blitbuffer.COLOR_WHITE,
        CenterContainer:new{
            dimen = Geom:new{ w = w, h = h },
            body,
        },
    }
end

function KindleDashboard:showRetroHelp()
    local lang = self.settings.lang == "ru" and "ru" or "en"
    local items = {}
    for _, line in ipairs(I18N[lang].help_lines) do
        table.insert(items, { text = line })
    end
    local help_view
    table.insert(items, {
        text = self:tr("btn_close_menu"),
        is_exit = true,
        callback = function()
            help_view:closeSelf()
        end,
    })
    help_view = RetroMenuView:new{
        title = self:tr("help_title"),
        items = items,
        on_close_cb = function()
            self:showSettingsMenu()
        end,
    }
    UIManager:show(help_view, "full")
end

function KindleDashboard:showSettingsMenu()
    local menu_view
    local function dosCheck(flag, label)
        return (flag and "[X] " or "[ ] ") .. label
    end

    local items = {
        {
            text = self:tr("btn_lang"),
            callback = function()
                self.settings.lang = (self.settings.lang == "en") and "ru" or "en"
                if self.settings.cached_lat and self.settings.cached_lon then
                    local translated = self:reverseGeocode(self.settings.cached_lat, self.settings.cached_lon)
                    if translated then
                        self.settings.cached_city = translated
                    end
                end
                self:saveSettings()
                UIManager:close(menu_view)
                self:showSettingsMenu()
            end,
        },
        {
            text = self:tr("btn_time_fmt") .. (self.settings.use_12h and "12H (AM/PM)" or "24H"),
            callback = function()
                self.settings.use_12h = not self.settings.use_12h
                self:saveSettings()
                UIManager:close(menu_view)
                self:showSettingsMenu()
            end,
        },
        {
            text = self:tr("btn_quotes"),
            callback = function()
                UIManager:close(menu_view)
                self:redraw(true)
                self:openTickersDialog()
            end,
        },
        {
            text = self:tr("btn_help"),
            callback = function()
                UIManager:close(menu_view)
                self:showRetroHelp()
            end,
        },
        {
            text = self:tr("btn_location"),
            callback = function()
                UIManager:close(menu_view)
                self:redraw(true)
                self:openLocationDialog()
            end,
        },
                {
            text = self:tr("btn_life"),
            callback = function()
                UIManager:close(menu_view)
                self:redraw(true)
                self:openLifeDialog()
            end,
        },
        {
            text = self:tr("btn_sub_bar") .. (self.settings.progress_mode == "day" and self:tr("day_label"):upper() or self:tr("year_label"):upper()),
            callback = function()
                self:toggleProgressMode()
                UIManager:close(menu_view)
                self:showSettingsMenu()
            end,
        },
        {
            text = dosCheck(self.settings.auto_wifi, self:tr("btn_wifi")),
            callback = function()
                self.settings.auto_wifi = not self.settings.auto_wifi
                self:saveSettings()
                UIManager:close(menu_view)
                self:showSettingsMenu()
            end,
        },
        {
            text = dosCheck(self.settings.night_mode, self:tr("btn_night")),
            callback = function()
                self.settings.night_mode = not self.settings.night_mode
                self:saveSettings()
                self:applyNightPolicy()
                UIManager:close(menu_view)
                self:showSettingsMenu()
            end,
        },
               {
            text = dosCheck(self.settings.boot_splash, self:tr("btn_splash")),
            callback = function()
                self.settings.boot_splash = not self.settings.boot_splash
                self:saveSettings()
                UIManager:close(menu_view)
                self:showSettingsMenu()
            end,
        },
        {
            text = self:tr("play_splash"),
            callback = function()
                UIManager:close(menu_view, "partial")
                self:showRetroSplash(function()
                    self:startInkFadeIn()
                end)
            end,
        },

        {
            text = self:tr("btn_refresh"),
            callback = function()
                UIManager:close(menu_view)
                self:redraw(true)
                self:triggerSync(true)
            end,
        },
        {
            text = self:tr("btn_close_menu"),
            is_exit = true,
            callback = function()
                menu_view:closeSelf()
            end,
        },
    }
    menu_view = RetroMenuView:new{
        title = self:tr("settings_title"),
        items = items,
        on_close_cb = function()
            self:redraw(true)
        end,
    }
    UIManager:show(menu_view, "full")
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
                        self:redraw(true)
                    end,
                },
                {
                    text = "OK",
                    is_enter_default = true,
                    callback = function()
                        local val = input_dlg:getInputText()
                        UIManager:close(input_dlg)
                        self:redraw(true)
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
                    text = self:tr("btn_preset_auto"),
                    callback = function()
                        UIManager:close(input_dlg)
                        self.settings.manual_city = ""
                        self:saveSettings()
                        self:redraw(true)
                        self:triggerSync(true)
                    end,
                },
                {
                    text = self:tr("close"),
                    callback = function()
                        UIManager:close(input_dlg)
                        self:redraw(true)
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
                        self:redraw(true)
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
    local cur_date = self.settings.birth_date or "01.01.1990"
    local y_old, m_old, d_old = cur_date:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
    if y_old then
        cur_date = string.format("%s.%s.%s", d_old, m_old, y_old)
    end
    local current = string.format("%s, %d", cur_date, tonumber(self.settings.life_expectancy) or 80)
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
                        self:redraw(true)
                    end,
                },
                {
                    text = "OK",
                    is_enter_default = true,
                    callback = function()
                        local val = input_dlg:getInputText() or ""
                        UIManager:close(input_dlg)
                        local d, m, y, exp = val:match("^%s*(%d%d?)%.(%d%d?)%.(%d%d%d%d)%s*,?%s*(%d*)%s*$")
                        if d and m and y then
                            self.settings.birth_date = string.format("%02d.%02d.%04d", tonumber(d), tonumber(m), tonumber(y))
                            if exp and exp ~= "" then
                                self.settings.life_expectancy = tonumber(exp) or 80
                            end
                            self:saveSettings()
                        end
                        self:redraw(true)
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
        local interval_sec = (tonumber(self.settings.refresh_interval_min) or 30) * 60
        local last_ts = tonumber(self.settings.last_sync_ts) or 0
        if (os.time() - last_ts) >= interval_sec then
            self:triggerSync(false)
        end
        self:scheduleMinuteTick()
    end)
end

function KindleDashboard:onResume()
    if self.is_open then
        self:redraw(true)
        UIManager:scheduleIn(4.0, function()
            if self.is_open then
                self:triggerSync(false)
            end
        end)
    end
end

function KindleDashboard:showRetroSplash(on_complete)
    if self.splash_view then return end
    local dismissed = false
    local splash
    local function finishSplash()
        if dismissed then return end
        dismissed = true
        if on_complete then
            pcall(on_complete)
        end
        if self.splash_view then
            self.splash_view.covers_fullscreen = false
            UIManager:close(self.splash_view)
            self.splash_view = nil
        end
    end

    splash = RetroSplashView:new{
        plugin = self,
        total_frames = 11,
        on_dismiss = finishSplash,
    }
    self.splash_view = splash
    UIManager:show(splash, "full")

        local delays = { 0.18, 0.16, 0.14, 0.12, 0.11, 0.28, 0.28, 0.28, 0.28, 0.28, 1.15 }
	
    local function stepAnim(next_frame)
        if dismissed or self.splash_view ~= splash then return end
        if next_frame <= splash.total_frames then
            splash.frame = next_frame
            local mode = (next_frame >= 6) and "ui" or "fast"
            UIManager:setDirty(splash, mode)
            if next_frame < splash.total_frames then
                UIManager:scheduleIn(delays[next_frame], function()
                    stepAnim(next_frame + 1)
                end)
            else
                UIManager:scheduleIn(delays[next_frame], finishSplash)
            end
        end
    end

    UIManager:scheduleIn(delays[1], function()
        stepAnim(2)
    end)
end

function KindleDashboard:startInkFadeIn()
    if not self.is_open or not self.view then return end
    self.view.ink_stage = 1
    UIManager:setDirty(self.view, "ui")
    UIManager:scheduleIn(0.18, function()
        if not self.is_open or not self.view then return end
        self.view.ink_stage = 2
        UIManager:setDirty(self.view, "ui")
        UIManager:scheduleIn(0.18, function()
            if not self.is_open or not self.view then return end
            self.view.ink_stage = 3
            UIManager:setDirty(self.view, "full")
        end)
    end)
end


function KindleDashboard:launchMainView(with_fade)
    if not self.is_open then return end
    self.view = DashboardView:new{
        plugin = self,
        ink_stage = with_fade and 1 or 3,
    }
    UIManager:show(self.view, "ui")
    if with_fade then
        self:startInkFadeIn()
        UIManager:scheduleIn(1.25, function()
            if self.is_open then
                self:triggerSync(false)
            end
        end)
    else
        self:triggerSync(false)
    end
    self:scheduleMinuteTick()
end

function KindleDashboard:openDashboard()
    if self.is_open then return end
    self.is_open = true
    self.tick_count = 0
    UIManager:preventStandby()
    self:applyNightPolicy()
    if self.settings.boot_splash then
        self:showRetroSplash(function()
            self:launchMainView(true)
        end)
    else
        self:launchMainView(false)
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
    UIManager:setDirty(nil, "full")
end

return KindleDashboard