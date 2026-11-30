--[[
       _____           __      __  ______
      / ___/____  ____/ /___ _/ / / /  _/
      \__ \/ __ \/ __  / __ `/ / / // /
     ___/ / /_/ / /_/ / /_/ / /_/ // /
    /____/\____/\__,_/\__,_/\____/___/

    v1.0.0  |  2026-11-28  |  Roblox UI Library for scripts

    Load:
        local SodaUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/kaisred/SodaUI/main/main.lua"))()

    Docs: functions.txt in the repository
    Github: https://github.com/kaisred/SodaUI
]]

local Soda = {}
Soda.Version = "1.0.0"

local Players            = game:GetService("Players")
local TweenService       = game:GetService("TweenService")
local UserInputService   = game:GetService("UserInputService")
local RunService         = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")
local Stats              = game:GetService("Stats")
local TextService        = game:GetService("TextService")
local ContentProvider    = game:GetService("ContentProvider")
local ContextActionService = game:GetService("ContextActionService")
local TOGGLE_ACTION      = "SodaHubToggleUI"
-- phone / tablet: touch screen and no keyboard
local IsMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local LocalPlayer = Players.LocalPlayer

local LOGO_TOP_B64, LOGO_BOTTOM_B64, PETAL_B64, DROP_B64 -- set at the very bottom of the file
local LUCIDE_URL = "https://github.com/latte-soft/lucide-roblox/releases/latest/download/lucide-roblox.luau"

--// Themes
local rgb = Color3.fromRGB

local BaseTheme = {
    Background  = rgb(17, 18, 20),
    Sidebar     = rgb(19, 20, 22),
    Card        = rgb(24, 25, 28),
    CardHover   = rgb(30, 31, 35),
    Inner       = rgb(20, 21, 23),
    Box         = rgb(30, 32, 35),
    Stroke      = rgb(40, 42, 46),
    WelcomeBase = rgb(22, 23, 26),
    OnAccent    = rgb(18, 20, 22),
    Text        = rgb(245, 245, 245),
    SubText     = rgb(135, 138, 144),
    Warning     = rgb(240, 190, 110),
    LogoTop     = rgb(255, 255, 255),
}

local Themes = {
    Default = { Accent = rgb(168, 228, 192), StrokeHover = rgb(70, 92, 80),  Tint = rgb(28, 40, 34), Shine = rgb(235, 255, 243), Heart = rgb(90, 200, 130) },
    Orange  = { Accent = rgb(255, 170, 90),  StrokeHover = rgb(100, 75, 50), Tint = rgb(42, 32, 24), Shine = rgb(255, 230, 200), Heart = rgb(255, 150, 70) },
    Red     = { Accent = rgb(255, 110, 110), StrokeHover = rgb(100, 55, 55), Tint = rgb(42, 26, 26), Shine = rgb(255, 215, 215), Heart = rgb(240, 80, 80) },
    Blue    = { Accent = rgb(120, 180, 255), StrokeHover = rgb(55, 75, 105), Tint = rgb(24, 32, 44), Shine = rgb(215, 235, 255), Heart = rgb(90, 150, 255) },
    Yellow  = { Accent = rgb(255, 214, 90),  StrokeHover = rgb(100, 88, 45), Tint = rgb(42, 38, 22), Shine = rgb(255, 245, 200), Heart = rgb(255, 200, 60) },
    Cyan    = { Accent = rgb(90, 225, 240),  StrokeHover = rgb(45, 95, 105), Tint = rgb(22, 40, 44), Shine = rgb(210, 250, 255), Heart = rgb(60, 210, 230) },
    Dark    = {
        Accent = rgb(200, 204, 210), StrokeHover = rgb(82, 85, 90), Tint = rgb(34, 35, 38), Shine = rgb(255, 255, 255),
        Heart = rgb(200, 204, 210), LogoTop = rgb(235, 236, 240),
        Background = rgb(12, 12, 13), Sidebar = rgb(14, 14, 15), Card = rgb(19, 19, 21), CardHover = rgb(25, 25, 27),
        Inner = rgb(15, 15, 16), Box = rgb(26, 26, 28), Stroke = rgb(34, 34, 37), WelcomeBase = rgb(16, 16, 18),
    },
    -- special themes: Effect = falling particles below the top bar
    Sakura  = {
        Accent = rgb(255, 170, 205), StrokeHover = rgb(105, 70, 88), Tint = rgb(44, 28, 36), Shine = rgb(255, 228, 240),
        Heart = rgb(255, 130, 180), Effect = "Petals", Particle = rgb(255, 183, 213),
    },
    Moonlit = {
        Accent = rgb(200, 45, 60), StrokeHover = rgb(110, 40, 48), Tint = rgb(50, 18, 22), Shine = rgb(255, 120, 130),
        Heart = rgb(200, 30, 45), OnAccent = rgb(245, 235, 235), Effect = "Blood", Particle = rgb(150, 10, 20),
        Background = rgb(14, 10, 11), Sidebar = rgb(16, 11, 12), Card = rgb(22, 15, 16), CardHover = rgb(30, 19, 21),
        Inner = rgb(17, 12, 13), Box = rgb(32, 21, 23), Stroke = rgb(48, 28, 31), WelcomeBase = rgb(20, 13, 14),
    },
    -- Apple: frosted glass (see-through surfaces + background blur), iOS dark-mode colors
    Apple = {
        Glass = true,
        Accent = rgb(10, 132, 255), StrokeHover = rgb(90, 150, 220), Tint = rgb(30, 50, 80), Shine = rgb(200, 228, 255),
        Heart = rgb(255, 69, 58), OnAccent = rgb(255, 255, 255), LogoTop = rgb(255, 255, 255),
        Text = rgb(255, 255, 255), SubText = rgb(160, 160, 168),
        Background = rgb(28, 28, 32), Sidebar = rgb(40, 40, 46), Card = rgb(58, 58, 64), CardHover = rgb(74, 74, 80),
        Inner = rgb(46, 46, 52), Box = rgb(84, 84, 90), Stroke = rgb(250, 250, 252), WelcomeBase = rgb(44, 44, 50),
    },
}

local Theme = {}
Soda.Theme = Theme

local function ApplyTheme(name, accent)
    table.clear(Theme)
    for k, v in pairs(BaseTheme) do Theme[k] = v end
    local preset = Themes[name] or Themes.Default
    -- a custom accent on a special theme (Sakura / Moonlit) drops its effect and colors entirely
    if accent and preset.Effect then preset = Themes.Default end
    for k, v in pairs(preset) do Theme[k] = v end
    -- custom accent from the color picker: derive the matching shades from it
    if accent then
        Theme.Accent      = accent
        Theme.StrokeHover = accent:Lerp(Theme.Stroke, 0.6)
        Theme.Tint        = Theme.WelcomeBase:Lerp(accent, 0.12)
        Theme.Shine       = accent:Lerp(Color3.new(1, 1, 1), 0.7)
        Theme.Heart       = accent
        local lum = 0.299 * accent.R + 0.587 * accent.G + 0.114 * accent.B
        Theme.OnAccent    = lum > 0.5 and rgb(18, 20, 22) or rgb(245, 245, 245)
    end
end
ApplyTheme("Default")

--// Helpers
local function Create(class, props)
    local inst = Instance.new(class)
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then
            parent = v
        elseif type(k) == "number" then
            v.Parent = inst
        else
            inst[k] = v
        end
    end
    if parent then inst.Parent = parent end
    return inst
end

local function Corner(r)
    return Create("UICorner", { CornerRadius = UDim.new(0, r or 8) })
end

local function Stroke(color)
    return Create("UIStroke", { Color = color or Theme.Stroke, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

local function Padding(t, r, b, l)
    return Create("UIPadding", {
        PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r or t),
        PaddingBottom = UDim.new(0, b or t), PaddingLeft = UDim.new(0, l or r or t),
    })
end

local function Tween(obj, props, time, style, dir)
    local tw = TweenService:Create(obj, TweenInfo.new(time or 0.2, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function Label(props)
    local lbl = Create("TextLabel", {
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextColor3 = Theme.Text,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    })
    for k, v in pairs(props) do
        if k ~= "Parent" then lbl[k] = v end
    end
    lbl.Parent = props.Parent
    return lbl
end

-- Allows Tab:Label("text") and Tab:Label({ Title = "text" })
-- Default / Value can be a function: it's called when the element is built, so after a theme
-- switch (which rebuilds the hub) it shows the current value again.
local function Val(v)
    if type(v) == "function" then
        local ok, r = pcall(v)
        if ok then return r end
        return nil
    end
    return v
end

-- DefaultSize / SetSize: "80%", 80 (percent) or 0.8 (multiplier). 100% = the normal size.
local function ParseSize(v)
    local n
    if type(v) == "string" then
        n = tonumber((v:gsub("%%", ""):gsub("%s", "")))
        if n then n = n / 100 end
    elseif type(v) == "number" then
        n = v > 3 and v / 100 or v
    end
    if not n or n ~= n then return 1 end
    return math.clamp(n, 0.25, 3)
end

local function Opt(o)
    if type(o) == "string" then return { Title = o } end
    return o or {}
end

-- Glass themes (Apple): makes theme-colored surfaces see-through and strokes into soft
-- white hairlines. Watches the whole tree, so popups / dropdowns / notifications get it too.
local WHITE = Color3.new(1, 1, 1)
local function GlassAlpha(obj)
    local c = obj.BackgroundColor3
    if c == Theme.Background then return 0.3
    elseif c == Theme.Sidebar then return 0.6
    elseif c == Theme.Card or c == Theme.CardHover then return 0.45
    elseif c == Theme.Inner or c == Theme.Box then return 0.5
    elseif c == Theme.Stroke then return 0.88
    elseif c == WHITE and obj:FindFirstChildOfClass("UIGradient") then return 0.35 -- welcome card
    end
end

local function GlassApply(obj)
    if not Theme.Glass or not obj.Parent then return end
    if obj:IsA("GuiObject") then
        if obj.BackgroundTransparency == 0 then
            local a = GlassAlpha(obj)
            if a then obj.BackgroundTransparency = a end
        end
    elseif obj:IsA("UIStroke") then
        if obj.Color == Theme.Stroke and obj.Transparency == 0 then obj.Transparency = 0.8 end
    end
end

local function Glassify(root)
    GlassApply(root)
    for _, d in ipairs(root:GetDescendants()) do GlassApply(d) end
    -- deferred: children (gradients, strokes) are often added right after their parent
    root.DescendantAdded:Connect(function(d) task.defer(GlassApply, d) end)
end

--==================================================================--
--                  YIELD-SAFE ERROR HANDLING                       --
--==================================================================--
-- On some executors pcall can't yield: anything that waits (HTTP, task.wait, *Async calls)
-- inside a pcall throws "attempt to yield across metamethod/C-call boundary".
-- Checked once here, without the task scheduler (the test coroutine is never resumed again).
local PcallCanYield = (function()
    local ok, can = pcall(function()
        local co = coroutine.create(function() pcall(coroutine.yield) end)
        local resumed = coroutine.resume(co)
        return resumed and coroutine.status(co) == "suspended"
    end)
    return ok and can == true
end)()

local function CanYieldHere()
    local f = coroutine.isyieldable
    if not f then return true end
    return f() == true
end

-- Like pcall, but safe for code that yields. If this executor's pcall can't yield, fn runs
-- in its own plain thread and we wait for it (that thread is never resumed by us, so no
-- "dead coroutine" errors). Returns false instead of waiting when this thread can't yield.
local function Try(fn, ...)
    if PcallCanYield then
        return pcall(fn, ...)
    end
    if not CanYieldHere() then
        return false, "can't wait for this here (executor can't yield in this context)"
    end
    local done, result = false, nil
    local thread = task.spawn(function(...)
        result = table.pack(true, fn(...))
        done = true
    end, ...)
    local t0 = os.clock()
    while not done do
        if coroutine.status(thread) == "dead" then
            return false, "failed (see the error above)"
        end
        if os.clock() - t0 > 30 then
            return false, "timed out"
        end
        task.wait()
    end
    return table.unpack(result, 1, result.n)
end

-- Runs fn in the current (spawned) thread. Errors are warned; with a non-yielding pcall the
-- job runs unprotected so it can still wait - an error then only ends this one thread.
local function RunSafe(fn, ...)
    if PcallCanYield then
        local ok, err = pcall(fn, ...)
        if not ok then warn("[Soda] " .. tostring(err)) end
    else
        fn(...)
    end
end
local function SafeSpawn(fn, ...)
    return task.spawn(RunSafe, fn, ...)
end
local function SafeDelay(t, fn, ...)
    return task.delay(t, RunSafe, fn, ...)
end
local function SafeDefer(fn, ...)
    return task.defer(RunSafe, fn, ...)
end

-- User callbacks (buttons, toggles...) run in their own thread, so they can yield.
local function SafeCall(fn, ...)
    task.spawn(function(...)
        if PcallCanYield then
            local ok, err = pcall(fn, ...)
            if not ok then warn("[Soda] Callback error: " .. tostring(err)) end
        else
            fn(...)
        end
    end, ...)
end

local function IsDown(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function IsMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

local function InRect(obj, pos)
    local p, s = obj.AbsolutePosition, obj.AbsoluteSize
    return pos.X >= p.X and pos.Y >= p.Y and pos.X <= p.X + s.X and pos.Y <= p.Y + s.Y
end

-- Is the point over this object, and is the object actually visible there (not hidden / scrolled out)?
local function IsPointIn(obj, pos, root)
    if not InRect(obj, pos) then return false end
    local a = obj
    while a and a ~= root do
        if a:IsA("GuiObject") then
            if not a.Visible then return false end
            if a ~= obj and (a.ClipsDescendants or a:IsA("ScrollingFrame") or a:IsA("CanvasGroup")) and not InRect(a, pos) then
                return false
            end
        end
        a = a.Parent
    end
    return true
end

local function GetGuiParent()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    local core = game:GetService("CoreGui")
    local canUse = pcall(function()
        local f = Instance.new("Folder")
        f.Parent = core
        f:Destroy()
    end)
    if canUse then return core end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local Env = (getgenv and getgenv()) or _G -- holds the active window across rebuilds / re-executions

--// HTTP: executor request functions first, game:HttpGet as a fallback. Never throws.
local function GetRequestFunc()
    return request or http_request or (http and http.request) or (syn and syn.request) or (fluxus and fluxus.request)
end

-- Returns ok, body. Never throws: every attempt goes through Try (yield-safe pcall).
local function HttpGetSafe(url)
    local lastErr = "no HTTP function available"
    local req = GetRequestFunc()
    if req then
        local ok, res = Try(req, { Url = url, Method = "GET" })
        if ok and type(res) == "table" and type(res.Body) == "string" and res.Body ~= "" then
            local code = tonumber(res.StatusCode)
            if not code or (code >= 200 and code < 300) then
                return true, res.Body
            end
            lastErr = "HTTP " .. tostring(code)
        elseif not ok then
            lastErr = tostring(res)
        end
    end
    local ok, body = Try(function() return game:HttpGet(url) end)
    if ok and type(body) == "string" and body ~= "" then return true, body end
    if not ok then lastErr = tostring(body) end
    return false, "HTTP GET failed for " .. url .. ": " .. lastErr
end

-- Compiles and runs Lua source. Returns ok, result (never throws).
local function RunSource(src, name)
    local fn, err = loadstring(src, name)
    if not fn then return false, "compile error: " .. tostring(err) end
    return Try(fn)
end

local GameNameCache
local function GetGameName()
    if GameNameCache then return GameNameCache end
    local ok, info = Try(MarketplaceService.GetProductInfo, MarketplaceService, game.PlaceId)
    if ok and info and info.Name and info.Name ~= "" then
        GameNameCache = info.Name
        return GameNameCache
    end
    return game.Name
end

local function MatchesId(value, id)
    if type(value) == "table" then
        for _, v in ipairs(value) do
            if tonumber(v) == id then return true end
        end
        return false
    end
    return value ~= nil and tonumber(value) == id
end

-- "Soda.lol" -> 'Soda<font color="#accent">.lol</font>'
local function FormatTitle(title)
    title = title:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
    local dot = title:find(".", 1, true)
    if not dot then return title end
    return title:sub(1, dot - 1) .. '<font color="#' .. Theme.Accent:ToHex() .. '">' .. title:sub(dot) .. "</font>"
end

--// Custom assets (PNG files via executor)
local function GetAsset(path)
    local getasset = getcustomasset or getsynasset
    if not getasset then return nil end
    local ok, id = pcall(getasset, path)
    if ok and type(id) == "string" and id ~= "" then return id end
    return nil
end

local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function Base64Decode(data)
    local native = (crypt and (crypt.base64decode or (crypt.base64 and crypt.base64.decode))) or base64_decode
    if native then
        local ok, r = pcall(native, data)
        if ok and type(r) == "string" and #r > 0 then return r end
    end
    local map = {}
    for i = 1, 64 do map[B64:sub(i, i)] = i - 1 end
    local out, bits, n = {}, 0, 0
    for c in data:gmatch("[%w%+/]") do
        bits = bits * 64 + map[c]
        n += 6
        if n >= 8 then
            n -= 8
            out[#out + 1] = string.char(math.floor(bits / 2 ^ n) % 256)
            bits = bits % 2 ^ n
        end
    end
    return table.concat(out)
end

-- workspace folder for the hub's files (set by CreateWindow's Folder option)
local FolderName = "SodaLolScriptHub"
local function FilePath(file)
    if makefolder then
        pcall(makefolder, FolderName)
        return FolderName .. "/" .. file
    end
    return file
end

local AssetCache = {}
local function LoadLogoPiece(file, b64)
    local key = FolderName .. "/" .. file
    if AssetCache[key] then return AssetCache[key] end
    if not (writefile and b64) then return nil end
    local data = Base64Decode(b64)
    -- try the hub folder first, then the workspace root if the folder path doesn't work
    for _, path in ipairs({ FilePath(file), file }) do
        local ok = pcall(writefile, path, data)
        local id = ok and GetAsset(path)
        if id then
            AssetCache[key] = id
            return id
        end
    end
    return nil
end

--// Remote files with a local workspace fallback.
-- Tries HTTP first (and saves a copy to <Folder>/<cacheName>). If HTTP fails, it uses the first
-- local copy it finds: <Folder>/<cacheName>, <cacheName>, then each extra name in the workspace.
-- Returns the text, or nil + reason. Never throws.
local function ReadLocal(path)
    if not (isfile and readfile) then return nil end
    local okIs, exists = pcall(isfile, path)
    if not (okIs and exists) then return nil end
    local okRead, data = pcall(readfile, path)
    if okRead and type(data) == "string" and data ~= "" then return data end
    return nil
end

local function FetchCached(url, cacheName, extraLocal)
    local ok, body = HttpGetSafe(url)
    if ok then
        if writefile then pcall(writefile, FilePath(cacheName), body) end
        return body
    end
    local candidates = { FilePath(cacheName), cacheName }
    for _, name in ipairs(extraLocal or {}) do table.insert(candidates, name) end
    for _, path in ipairs(candidates) do
        local data = ReadLocal(path)
        if data then
            warn("[Soda] " .. tostring(body) .. " - using local copy: " .. path)
            return data
        end
    end
    return nil, body
end

-- Downloads (or reads the local copy of) a Lua file and runs it. Returns ok, result.
local function LoadRemote(url, cacheName, extraLocal)
    local src, err = FetchCached(url, cacheName, extraLocal)
    if not src then return false, err end
    return RunSource(src, "=" .. cacheName)
end

--// Icons (Lucide name, rbxassetid, or .png file)
local Lucide, LucideState = nil, "idle"
local function GetLucide()
    if LucideState == "idle" then
        LucideState = "loading"
        -- local fallback: put lucide-roblox.luau in your workspace (or <Folder>/lucide.luau)
        local ok, lib = LoadRemote(LUCIDE_URL, "lucide.luau", { "lucide-roblox.luau" })
        if ok and type(lib) == "table" then
            Lucide = lib
        else
            warn("[Soda] Couldn't load Lucide icons (icons will be hidden): " .. tostring(lib))
        end
        LucideState = "done"
    end
    -- other icons wait for the first download (max 20s, in case that thread died)
    local t0 = os.clock()
    while LucideState == "loading" and os.clock() - t0 < 20 do task.wait() end
    return Lucide
end

-- Lucide name? (anything that isn't an asset id, a URL or an image file)
local function IsLucide(icon)
    if type(icon) ~= "string" or icon:match("^%d+$") or icon:find("rbxasset") or icon:match("^https?://") then
        return false
    end
    local lower = icon:lower()
    return not (lower:match("%.png$") or lower:match("%.jpe?g$"))
end

local function ResolveIcon(icon, size)
    if type(icon) == "number" or (type(icon) == "string" and icon:match("^%d+$")) then
        return { Image = "rbxassetid://" .. icon }
    end
    if type(icon) ~= "string" or icon == "" then return nil end
    if icon:find("rbxasset") then
        return { Image = icon }
    end
    -- PNG from a URL: downloaded once into the workspace, then loaded as a custom asset
    if icon:match("^https?://") then
        if not writefile then return nil end
        local p = FilePath("img_" .. icon:gsub("[^%w]", ""):sub(-40) .. ".png")
        if not ReadLocal(p) then
            local okGet, body = HttpGetSafe(icon)
            if not okGet then
                warn("[Soda] Couldn't download image: " .. tostring(body))
                return nil
            end
            if not pcall(writefile, p, body) then return nil end
        end
        local id = GetAsset(p)
        return id and { Image = id } or nil
    end
    -- PNG file in the executor workspace folder
    if not IsLucide(icon) then
        local id = GetAsset(icon)
        return id and { Image = id } or nil
    end
    local L = GetLucide()
    if L then
        -- try the name as typed, plus the old/new Lucide spellings ("circle-x" <-> "x-circle")
        local names = { icon }
        local parts = icon:split("-")
        if #parts > 1 then
            table.insert(names, table.concat(parts, "-", 2) .. "-" .. parts[1])
            table.insert(names, parts[#parts] .. "-" .. table.concat(parts, "-", 1, #parts - 1))
        end
        if icon == "house" then table.insert(names, "home") end
        -- some icons only exist in one size, so fall back to the other sizes
        for _, name in ipairs(names) do
            for _, sz in ipairs({ size or 48, 48, 256 }) do
                local ok, a = pcall(L.GetAsset, name, sz)
                if ok and a then
                    return { Image = a.Url, ImageRectSize = a.ImageRectSize, ImageRectOffset = a.ImageRectOffset }
                end
            end
        end
        warn('[Soda] Icon "' .. icon .. '" was not found in Lucide. Check the name on lucide.dev (some newer icons are missing).')
    end
    return nil
end

local function ApplyIcon(img, icon, size)
    SafeSpawn(function()
        local ok, data = Try(ResolveIcon, icon, size)
        if not ok then
            warn("[Soda] Icon error: " .. tostring(data))
            data = nil
        end
        if not img.Parent then return end
        if data then
            for k, v in pairs(data) do img[k] = v end
        else
            img.Visible = false
        end
    end)
end

--==================================================================--
--                          NOTIFICATIONS                           --
--==================================================================--

local NotifyHolder
local notifyOrder = 0
local function GetNotifyHolder()
    if NotifyHolder and NotifyHolder.Parent and NotifyHolder.Parent.Parent then return NotifyHolder end
    local parent = GetGuiParent()
    local old = parent:FindFirstChild("SodaNotifications")
    if old then old:Destroy() end
    local Gui = Create("ScreenGui", {
        Name = "SodaNotifications", ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 1000,
    })
    pcall(function() if syn and syn.protect_gui then syn.protect_gui(Gui) end end)
    Gui.Parent = parent
    NotifyHolder = Create("Frame", {
        Parent = Gui, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -20, 1, -20),
        Size = UDim2.new(0, 300, 1, -40), BackgroundTransparency = 1,
        Create("UIListLayout", {
            Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Bottom,
            SortOrder = Enum.SortOrder.LayoutOrder,
        }),
    })
    Glassify(NotifyHolder)
    return NotifyHolder
end

function Soda:Notify(o)
    o = Opt(o)
    local title    = o.Title or "Notification"
    local content  = o.Content or o.Desc
    local duration = o.Duration or 3
    local icon     = o.Icon
    local hasIcon  = icon ~= nil and icon ~= ""
    local holder   = GetNotifyHolder()
    notifyOrder += 1

    -- fixed height from the wrapped text size
    local tx = hasIcon and 32 or 0
    local textW = 300 - 32 - tx
    local titleH = TextService:GetTextSize(title, 14, Enum.Font.GothamBold, Vector2.new(textW, 1000)).Y
    local contentH = content and TextService:GetTextSize(content, 12, Enum.Font.Gotham, Vector2.new(textW, 1000)).Y or 0
    local height = 14 + titleH + (content and 4 + contentH or 0) + 18

    local Slot = Create("Frame", {
        Parent = holder, LayoutOrder = notifyOrder, Size = UDim2.new(1, 0, 0, height),
        BackgroundTransparency = 1,
    })
    local Card = Create("CanvasGroup", {
        Parent = Slot, Position = UDim2.fromOffset(340, 0), Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Theme.Card, GroupTransparency = 1, Corner(10),
    })
    Create("Frame", {
        Parent = Card, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, -2, 1, -2), BackgroundTransparency = 1, ZIndex = 5, Corner(9), Stroke(),
    })
    if hasIcon then
        local Img = Create("ImageLabel", {
            Parent = Card, Position = UDim2.fromOffset(16, 14), Size = UDim2.fromOffset(20, 20),
            BackgroundTransparency = 1, ImageColor3 = IsLucide(icon) and Theme.Accent or Color3.new(1, 1, 1),
        })
        ApplyIcon(Img, icon)
    end
    Label({
        Parent = Card, Position = UDim2.fromOffset(16 + tx, 14), Size = UDim2.fromOffset(textW, titleH),
        Text = title, Font = Enum.Font.GothamBold, TextSize = 14, TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
    })
    if content then
        Label({
            Parent = Card, Position = UDim2.fromOffset(16 + tx, 14 + titleH + 4), Size = UDim2.fromOffset(textW, contentH),
            Text = content, TextSize = 12, TextColor3 = Theme.SubText, TextWrapped = true,
            TextYAlignment = Enum.TextYAlignment.Top,
        })
    end
    local Progress = Create("Frame", {
        Parent = Card, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0,
    })
    local Dismiss = Create("TextButton", {
        Parent = Card, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 6,
    })

    local closed = false
    local function Close()
        if closed then return end
        closed = true
        Tween(Card, { Position = UDim2.fromOffset(340, 0), GroupTransparency = 1 }, 0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
        SafeDelay(0.35, function()
            Tween(Slot, { Size = UDim2.new(1, 0, 0, 0) }, 0.25)
            task.wait(0.25)
            Slot:Destroy()
        end)
    end
    Dismiss.MouseButton1Click:Connect(Close)

    Tween(Card, { Position = UDim2.fromOffset(0, 0), GroupTransparency = 0 }, 0.45, Enum.EasingStyle.Quint)
    Tween(Progress, { Size = UDim2.new(0, 0, 0, 3) }, duration, Enum.EasingStyle.Linear)
    SafeDelay(duration, Close)

    return { Close = Close }
end

--==================================================================--
--                     KEY SYSTEM SERVICES                          --
--==================================================================--

local HttpService = game:GetService("HttpService")
local KeyPassed = false -- stays true for rebuilds (theme switch) once the key is accepted
local KeyExpiry = nil    -- unix time the key expires, -1 = lifetime, nil = unknown (nothing shown)

-- Turns whatever a service returns for the expiry into unix seconds (-1 = lifetime, nil = unknown).
local function NormalizeExpiry(v)
    if type(v) == "string" then
        local n = tonumber(v)
        if n then
            v = n
        else
            local ok, dt = pcall(DateTime.fromIsoDate, v)
            if ok and dt then return dt.UnixTimestamp end
            local y, mo, d, h, mi, s = v:match("(%d+)%-(%d+)%-(%d+)[T ](%d+):(%d+):(%d+)")
            if y then
                local ok2, dt2 = pcall(DateTime.fromUniversalTime, tonumber(y), tonumber(mo), tonumber(d), tonumber(h), tonumber(mi), tonumber(s))
                if ok2 and dt2 then return dt2.UnixTimestamp end
            end
            return nil
        end
    end
    if type(v) == "number" then
        if v <= 0 then return -1 end
        if v > 1e12 then v = v / 1000 end -- milliseconds
        return math.floor(v)
    end
    return nil
end

-- SHA-256 (hex), needed for Platoboost's identifier and integrity hash
local SHA_K = {
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
}
local function Sha256(msg)
    msg = tostring(msg)
    local band, bxor, bnot, rrot, rsh = bit32.band, bit32.bxor, bit32.bnot, bit32.rrotate, bit32.rshift
    local H = { 0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19 }
    local bitLen = #msg * 8
    msg = msg .. "\128" .. string.rep("\0", (55 - #msg) % 64)
    for i = 7, 0, -1 do msg = msg .. string.char(math.floor(bitLen / 2 ^ (8 * i)) % 256) end
    local w = {}
    for chunk = 1, #msg, 64 do
        for i = 0, 15 do
            local a, b, c, d = msg:byte(chunk + i * 4, chunk + i * 4 + 3)
            w[i] = ((a * 256 + b) * 256 + c) * 256 + d
        end
        for i = 16, 63 do
            local s0 = bxor(rrot(w[i - 15], 7), rrot(w[i - 15], 18), rsh(w[i - 15], 3))
            local s1 = bxor(rrot(w[i - 2], 17), rrot(w[i - 2], 19), rsh(w[i - 2], 10))
            w[i] = (w[i - 16] + s0 + w[i - 7] + s1) % 4294967296
        end
        local a, b, c, d, e, f, g, h = H[1], H[2], H[3], H[4], H[5], H[6], H[7], H[8]
        for i = 0, 63 do
            local S1 = bxor(rrot(e, 6), rrot(e, 11), rrot(e, 25))
            local ch = bxor(band(e, f), band(bnot(e), g))
            local t1 = (h + S1 + ch + SHA_K[i + 1] + w[i]) % 4294967296
            local S0 = bxor(rrot(a, 2), rrot(a, 13), rrot(a, 22))
            local maj = bxor(band(a, b), band(a, c), band(b, c))
            h, g, f, e, d, c, b, a = g, f, e, (d + t1) % 4294967296, c, b, a, (t1 + S0 + maj) % 4294967296
        end
        H[1], H[2], H[3], H[4] = (H[1] + a) % 4294967296, (H[2] + b) % 4294967296, (H[3] + c) % 4294967296, (H[4] + d) % 4294967296
        H[5], H[6], H[7], H[8] = (H[5] + e) % 4294967296, (H[6] + f) % 4294967296, (H[7] + g) % 4294967296, (H[8] + h) % 4294967296
    end
    local hex, out = "0123456789abcdef", {}
    for i = 1, 8 do
        local v, s = H[i], ""
        for _ = 1, 8 do
            local digit = v % 16
            s = hex:sub(digit + 1, digit + 1) .. s
            v = (v - digit) / 16
        end
        out[i] = s
    end
    return table.concat(out)
end

local function HttpRequest(opts)
    local req = GetRequestFunc()
    if not req then error("your executor does not support HTTP requests") end
    return req(opts)
end

local function JsonDecode(body)
    local ok, data = pcall(HttpService.JSONDecode, HttpService, body or "")
    return ok and data or nil
end

local function SetClipboard(text)
    local f = setclipboard or toclipboard or (Clipboard and Clipboard.set)
    if not f then return false end
    f(tostring(text))
    return true
end

local function GetHwid()
    if gethwid then
        local ok, id = pcall(gethwid)
        if ok and id then return tostring(id) end
    end
    local ok, id = pcall(function() return game:GetService("RbxAnalyticsService"):GetClientId() end)
    if ok and id then return tostring(id) end
    return tostring(LocalPlayer.UserId)
end

-- Each service: Name, Icon, Args (keys read from the KeySystem.API entry, passed to New in order),
-- New(...) returns { Verify = function(key) return valid, message end, Copy = function() end }
Soda.Services = {}

--// Platoboost  |  https://platoboost.com
Soda.Services.platoboost = {
    Name = "Platoboost",
    Icon = "rbxassetid://75920162824531",
    Args = { "ServiceId", "Secret" },
    New = function(serviceId, secret)
        local useNonce = secret ~= nil and secret ~= ""
        local identifier = Sha256(GetHwid())

        local host = "https://api.platoboost.app"
        local ok, res = Try(HttpRequest, { Url = host .. "/public/connectivity", Method = "GET" })
        if not ok or (res.StatusCode ~= 200 and res.StatusCode ~= 429) then
            host = "https://api.platoboost.net"
        end

        local function Nonce()
            local s = {}
            for i = 1, 16 do s[i] = string.char(math.random(97, 122)) end
            return table.concat(s)
        end
        local function HashOk(data, nonce)
            return not useNonce or (data and data.hash == Sha256("true-" .. nonce .. "-" .. secret))
        end

        local cachedLink, cachedTime = nil, 0
        local function GetLink()
            if cachedLink and os.time() - cachedTime < 600 then return true, cachedLink end
            local r = HttpRequest({
                Url = host .. "/public/start", Method = "POST",
                Body = HttpService:JSONEncode({ service = serviceId, identifier = identifier }),
                Headers = { ["Content-Type"] = "application/json" },
            })
            if r.StatusCode == 200 then
                local d = JsonDecode(r.Body)
                if d and d.success then
                    cachedLink, cachedTime = d.data.url, os.time()
                    return true, cachedLink
                end
                return false, d and d.message or "Failed to get the key link."
            elseif r.StatusCode == 429 then
                return false, "Rate limited, wait 20 seconds and try again."
            end
            return false, "Failed to get the key link."
        end

        local function Redeem(key)
            local nonce = Nonce()
            local body = { identifier = identifier, key = key }
            if useNonce then body.nonce = nonce end
            local r = HttpRequest({
                Url = host .. "/public/redeem/" .. tostring(serviceId), Method = "POST",
                Body = HttpService:JSONEncode(body),
                Headers = { ["Content-Type"] = "application/json" },
            })
            if r.StatusCode == 200 then
                local d = JsonDecode(r.Body)
                if d and d.success then
                    if d.data.valid then
                        if HashOk(d.data, nonce) then return true, "Key redeemed!" end
                        return false, "Failed to verify integrity."
                    end
                    return false, "Key is invalid."
                end
                local msg = d and d.message or "Failed to redeem the key."
                if msg:sub(1, 27) == "unique constraint violation" then
                    return false, "You already have an active key, wait for it to expire."
                end
                return false, msg
            elseif r.StatusCode == 429 then
                return false, "Rate limited, wait 20 seconds and try again."
            end
            return false, "Server error, please try again later."
        end

        local busy = false
        local function Verify(key)
            if busy then return false, "Already checking, please wait." end
            busy = true
            local nonce = Nonce()
            local url = host .. "/public/whitelist/" .. tostring(serviceId)
                .. "?identifier=" .. identifier .. "&key=" .. HttpService:UrlEncode(key)
            if useNonce then url = url .. "&nonce=" .. nonce end
            local ok2, r = Try(HttpRequest, { Url = url, Method = "GET" })
            busy = false
            if not ok2 then return false, tostring(r) end

            if r.StatusCode == 200 then
                local d = JsonDecode(r.Body)
                if not d then return false, "Invalid server response." end
                if d.success then
                    if d.data.valid then
                        if HashOk(d.data, nonce) then return true, "Key is valid!" end
                        return false, "Failed to verify integrity."
                    end
                    if key:sub(1, 4) == "KEY_" then return Redeem(key) end
                    return false, "Key is invalid."
                end
                return false, d.message or "Key check failed."
            elseif r.StatusCode == 429 then
                return false, "Rate limited, wait 20 seconds and try again."
            end
            return false, "Server error, please try again later."
        end

        local function Copy()
            local ok3, link = GetLink()
            if not ok3 then return false, link end
            if not SetClipboard(link) then return false, "Your executor can't copy to the clipboard." end
            return true
        end

        return { Verify = Verify, Copy = Copy }
    end,
}

--// Panda Development  |  https://pandadevelopment.net
Soda.Services.pandadevelopment = {
    Name = "Panda Development",
    Icon = "key-round",
    Args = { "ServiceId" },
    New = function(serviceId)
        local hwid = GetHwid()

        local function Verify(key)
            local ok, r = Try(HttpRequest, {
                Url = "https://api.pandauth.com/api/v1/keys/validate", Method = "POST",
                Headers = { ["Content-Type"] = "application/json", ["User-Agent"] = "Roblox/Exploit" },
                Body = HttpService:JSONEncode({ ServiceID = serviceId, HWID = hwid, Key = tostring(key) }),
            })
            if not ok then return false, tostring(r) end
            local d = JsonDecode(r.Body)
            if d and d.Authenticated_Status == "Success" then return true, "Authenticated!", d.Expire_Date end
            if d and d.Note then return false, tostring(d.Note) end
            return false, "Key check failed (HTTP " .. tostring(r.StatusCode) .. ")."
        end

        local function Copy()
            local link = "https://new.pandadevelopment.net/getkey/" .. tostring(serviceId) .. "?hwid=" .. hwid
            if not SetClipboard(link) then return false, "Your executor can't copy to the clipboard." end
            return true
        end

        return { Verify = Verify, Copy = Copy }
    end,
}

--// Luarmor  |  https://luarmor.net
Soda.Services.luarmor = {
    Name = "Luarmor",
    Icon = "rbxassetid://130918283130165",
    Args = { "ScriptId", "Discord" },
    New = function(scriptId, discord)
        -- local fallback: put luarmor_sdk.lua in your workspace (or <Folder>/luarmor_sdk.lua)
        local okSdk, api = LoadRemote("https://sdkapi-public.luarmor.net/library.lua", "luarmor_sdk.lua")
        if not okSdk or type(api) ~= "table" then
            warn("[Soda] Couldn't load the Luarmor SDK: " .. tostring(api))
            return {
                Verify = function() return false, "Luarmor is unavailable right now, try again later." end,
                Copy = function()
                    if not SetClipboard(discord) then return false, "Your executor can't copy to the clipboard." end
                    return true
                end,
            }
        end
        api.script_id = scriptId

        local function Verify(key)
            local status = api.check_key(key)
            local code = status and status.code
            if code == "KEY_VALID" then
                Env.script_key = key -- luarmor scripts read the key from script_key
                -- auth_expire: unix time, -1 = never expires
                return true, "Whitelisted!", status.data and status.data.auth_expire
            elseif code == "KEY_HWID_LOCKED" then
                return false, "Key is linked to a different HWID. Reset it with the bot."
            elseif code == "KEY_INCORRECT" then
                return false, "Key is wrong or deleted!"
            end
            return false, "Key check failed: " .. tostring(status and status.message) .. " (" .. tostring(code) .. ")"
        end

        local function Copy()
            if not SetClipboard(discord) then return false, "Your executor can't copy to the clipboard." end
            return true
        end

        return { Verify = Verify, Copy = Copy }
    end,
}

--==================================================================--
--                         TAB ELEMENTS                             --
--==================================================================--

local TabMethods = {}
TabMethods.__index = TabMethods

function TabMethods:_next()
    self._count += 1
    return self._count
end

function TabMethods:Section(o)
    o = Opt(o)
    local title = o.Title or o.Name or "Section"

    local Holder = Create("Frame", {
        Parent = self._page, LayoutOrder = self:_next(),
        Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1,
    })
    local Text = Label({
        Parent = Holder, Position = UDim2.fromOffset(2, 8), Size = UDim2.new(1, -2, 0, 16),
        Text = string.upper(title), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Accent,
    })
    Create("Frame", {
        Parent = Holder, Position = UDim2.new(0, 0, 1, -4), Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0,
    })

    local Section = { Instance = Holder }
    function Section:Set(t) Text.Text = string.upper(t) end
    return Section
end

function TabMethods:Button(o)
    o = Opt(o)
    local window     = self._window
    local title      = o.Title or o.Name or "Button"
    local desc       = o.Desc or o.Description
    local callback   = o.Callback or o.Function or function() end
    local buttonText = o.ButtonText or "Execute"
    local locked     = o.Locked == true
    local height     = desc and 64 or 50

    local Row = Create("TextButton", {
        Parent = self._page, LayoutOrder = self:_next(),
        Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = Theme.Card,
        AutoButtonColor = false, Text = "", ClipsDescendants = true, Corner(10),
    })
    local RowStroke = Stroke()
    RowStroke.Parent = Row
    window:_interactive(Row)

    local Icon
    if o.Icon and o.Icon ~= "" then
        Icon = Create("ImageLabel", {
            Parent = Row, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 18, 0.5, 0),
            Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1,
            ImageColor3 = IsLucide(o.Icon) and Theme.Accent or Color3.new(1, 1, 1),
        })
        ApplyIcon(Icon, o.Icon)
    end
    local tx = Icon and 52 or 20

    local TitleLbl = Label({
        Parent = Row, Position = UDim2.fromOffset(tx, desc and 13 or 0),
        Size = UDim2.new(1, -130 - tx, 0, desc and 20 or height),
        Text = title, Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local DescLbl = Label({
        Parent = Row, Position = UDim2.fromOffset(tx, 34), Size = UDim2.new(1, -130 - tx, 0, 16),
        Text = desc or "", TextSize = 12, TextColor3 = Theme.SubText,
        TextTruncate = Enum.TextTruncate.AtEnd, Visible = desc ~= nil,
    })

    local Pill = Create("Frame", {
        Parent = Row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -18, 0.5, 0),
        Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = Theme.Inner, Corner(8), Stroke(), Padding(0, 14, 0, 14),
    })
    local PillScale = Create("UIScale", { Parent = Pill })
    local PillText = Label({
        Parent = Pill, Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X,
        Text = buttonText, Font = Enum.Font.GothamMedium, TextSize = 13,
    })

    local function ApplyLock()
        local a = locked and 0.5 or 0
        PillText.Text = locked and "Locked" or buttonText
        TitleLbl.TextTransparency, DescLbl.TextTransparency, PillText.TextTransparency = a, a, a
        if Icon then Icon.ImageTransparency = a end
    end
    ApplyLock()

    Row.MouseEnter:Connect(function()
        if locked then return end
        Tween(Row, { BackgroundColor3 = Theme.CardHover })
        Tween(RowStroke, { Color = Theme.StrokeHover })
    end)
    Row.MouseLeave:Connect(function()
        Tween(Row, { BackgroundColor3 = Theme.Card })
        Tween(RowStroke, { Color = Theme.Stroke })
        Tween(PillScale, { Scale = 1 }, 0.15)
    end)
    Row.InputBegan:Connect(function(input)
        if locked or not IsDown(input) then return end
        Tween(PillScale, { Scale = 0.92 }, 0.1)

        -- ripple
        local s = window._scale.Scale
        local rel = (Vector2.new(input.Position.X, input.Position.Y) - Row.AbsolutePosition) / s
        local size = Row.AbsoluteSize.X / s * 1.4
        local Ripple = Create("Frame", {
            Parent = Row, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(rel.X, rel.Y),
            Size = UDim2.fromOffset(0, 0), BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.82,
            ZIndex = 0, Corner(999),
        })
        Tween(Ripple, { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 }, 0.6, Enum.EasingStyle.Quart)
        SafeDelay(0.6, function() Ripple:Destroy() end)
    end)
    Row.InputEnded:Connect(function(input)
        if IsDown(input) then Tween(PillScale, { Scale = 1 }, 0.25, Enum.EasingStyle.Back) end
    end)
    Row.MouseButton1Click:Connect(function()
        if locked then return end
        Tween(Pill, { BackgroundColor3 = Theme.Accent }, 0.1)
        Tween(PillText, { TextColor3 = Theme.OnAccent }, 0.1)
        SafeDelay(0.2, function()
            Tween(Pill, { BackgroundColor3 = Theme.Inner }, 0.3)
            Tween(PillText, { TextColor3 = Theme.Text }, 0.3)
        end)
        SafeCall(callback)
    end)

    local Button = { Instance = Row }
    function Button:SetTitle(t) TitleLbl.Text = t end
    function Button:SetDesc(t) DescLbl.Text = t end
    function Button:Lock() locked = true ApplyLock() end
    function Button:Unlock() locked = false ApplyLock() end
    return Button
end

function TabMethods:Label(o)
    o = Opt(o)
    local window     = self._window
    local title      = o.Title or o.Name or o.Text or "Label"
    local desc       = o.Desc or o.Description
    local image      = o.Image
    local imageSize  = o.ImageSize or 40
    local hasImage   = image ~= nil and image ~= ""
    local hasButton  = o.Button == true
    local buttonText = o.ButtonText or "Execute"
    local callback   = o.Callback or function() end

    local Row = Create("Frame", {
        Parent = self._page, LayoutOrder = self:_next(),
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Theme.Card, Corner(10), Stroke(), Padding(14, 20),
    })

    -- space kept free on the right for the button
    local buttonSpace = 0
    if hasButton then
        buttonSpace = TextService:GetTextSize(buttonText, 13, Enum.Font.GothamMedium, Vector2.new(1000, 30)).X + 28 + 16
    end

    local Body = Create("Frame", {
        Parent = Row, Size = UDim2.new(1, -buttonSpace, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder,
        }),
    })

    local Img
    if hasImage then
        Img = Create("ImageLabel", {
            Parent = Body, LayoutOrder = 1, Size = UDim2.fromOffset(imageSize, imageSize),
            BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Corner(8),
            ImageColor3 = IsLucide(image) and Theme.Accent or Color3.new(1, 1, 1),
        })
        ApplyIcon(Img, image, imageSize > 48 and 256 or 48)
    end

    local Col = Create("Frame", {
        Parent = Body, LayoutOrder = 2, AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
        Size = UDim2.new(1, hasImage and -(imageSize + 14) or 0, 0, 0),
        Create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
    })
    local TitleLbl = Label({
        Parent = Col, LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.Y,
        Text = title, Font = desc and Enum.Font.GothamBold or Enum.Font.GothamMedium,
        TextColor3 = o.Color or Theme.Text, TextWrapped = true,
    })
    local DescLbl = Label({
        Parent = Col, LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 16), AutomaticSize = Enum.AutomaticSize.Y,
        Text = desc or "", TextSize = 12, TextColor3 = Theme.SubText, TextWrapped = true, Visible = desc ~= nil,
    })

    if hasButton then
        local Pill = Create("TextButton", {
            Parent = Row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, AutoButtonColor = false,
            Text = "", BackgroundColor3 = Theme.Inner, Corner(8), Padding(0, 14, 0, 14),
        })
        local PillStroke = Stroke()
        PillStroke.Parent = Pill
        local PillScale = Create("UIScale", { Parent = Pill })
        local PillText = Label({
            Parent = Pill, Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X,
            Text = buttonText, Font = Enum.Font.GothamMedium, TextSize = 13,
        })
        window:_interactive(Pill)

        Pill.MouseEnter:Connect(function() Tween(PillStroke, { Color = Theme.StrokeHover }) end)
        Pill.MouseLeave:Connect(function()
            Tween(PillStroke, { Color = Theme.Stroke })
            Tween(PillScale, { Scale = 1 }, 0.15)
        end)
        Pill.MouseButton1Down:Connect(function() Tween(PillScale, { Scale = 0.92 }, 0.1) end)
        Pill.MouseButton1Up:Connect(function() Tween(PillScale, { Scale = 1 }, 0.25, Enum.EasingStyle.Back) end)
        Pill.MouseButton1Click:Connect(function()
            Tween(Pill, { BackgroundColor3 = Theme.Accent }, 0.1)
            Tween(PillText, { TextColor3 = Theme.OnAccent }, 0.1)
            SafeDelay(0.2, function()
                Tween(Pill, { BackgroundColor3 = Theme.Inner }, 0.3)
                Tween(PillText, { TextColor3 = Theme.Text }, 0.3)
            end)
            SafeCall(callback)
        end)
    end

    local LabelObj = { Instance = Row }
    function LabelObj:Set(t) TitleLbl.Text = t end
    function LabelObj:SetTitle(t) TitleLbl.Text = t end
    function LabelObj:SetDesc(t) DescLbl.Text = t DescLbl.Visible = true end
    function LabelObj:SetColor(c) Tween(TitleLbl, { TextColor3 = c }) end
    function LabelObj:SetImage(i)
        if not Img then return end
        Img.Visible = true
        ApplyIcon(Img, i, imageSize > 48 and 256 or 48)
    end
    return LabelObj
end

function TabMethods:Slider(o)
    o = Opt(o)
    local window   = self._window
    local title    = o.Title or o.Name or "Slider"
    local desc     = o.Desc or o.Description
    local min      = o.Min or 0
    local max      = o.Max or 100
    local inc      = o.Increment or 1
    local suffix   = o.Suffix or ""
    local callback = o.Callback or function() end
    local value    = math.clamp(Val(o.Default) or min, min, max)
    local height   = desc and 86 or 68

    local Row = Create("Frame", {
        Parent = self._page, LayoutOrder = self:_next(),
        Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = Theme.Card, Corner(10),
    })
    local RowStroke = Stroke()
    RowStroke.Parent = Row
    window:_interactive(Row)

    Label({
        Parent = Row, Position = UDim2.fromOffset(20, 13), Size = UDim2.new(1, -140, 0, 20),
        Text = title, Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd,
    })
    if desc then
        Label({
            Parent = Row, Position = UDim2.fromOffset(20, 34), Size = UDim2.new(1, -140, 0, 16),
            Text = desc, TextSize = 12, TextColor3 = Theme.SubText, TextTruncate = Enum.TextTruncate.AtEnd,
        })
    end
    local ValueLbl = Label({
        Parent = Row, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 13),
        Size = UDim2.fromOffset(110, 20), Font = Enum.Font.GothamBold, TextColor3 = Theme.Accent,
        TextXAlignment = Enum.TextXAlignment.Right, Text = "",
    })

    local Track = Create("Frame", {
        Parent = Row, Position = UDim2.new(0, 20, 1, -22), Size = UDim2.new(1, -40, 0, 6),
        BackgroundColor3 = Theme.Box, BorderSizePixel = 0, Corner(3),
    })
    local Fill = Create("Frame", {
        Parent = Track, Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0, Corner(3),
    })
    local Knob = Create("Frame", {
        Parent = Track, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.fromOffset(14, 14), BackgroundColor3 = rgb(240, 240, 240), Corner(999),
    })
    local Hit = Create("TextButton", {
        Parent = Track, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Text = "",
    })

    local function Render(instant)
        local p = (value - min) / (max - min)
        local t = instant and 0 or 0.08
        Tween(Fill, { Size = UDim2.fromScale(p, 1) }, t)
        Tween(Knob, { Position = UDim2.fromScale(p, 0.5) }, t)
        ValueLbl.Text = tostring(value) .. suffix
    end

    local function Set(v, fire)
        v = math.clamp(math.floor((v - min) / inc + 0.5) * inc + min, min, max)
        if v == value then return end
        value = v
        Render()
        if fire then SafeCall(callback, value) end
    end

    local dragging = false
    local function FromX(x)
        local p = math.clamp((x - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
        Set(min + p * (max - min), true)
    end

    Row.MouseEnter:Connect(function() Tween(RowStroke, { Color = Theme.StrokeHover }) end)
    Row.MouseLeave:Connect(function() Tween(RowStroke, { Color = Theme.Stroke }) end)

    Hit.InputBegan:Connect(function(input)
        if IsDown(input) then
            dragging = true
            Tween(Knob, { Size = UDim2.fromOffset(18, 18) }, 0.15)
            FromX(input.Position.X)
        end
    end)
    window:_connect(UserInputService.InputChanged:Connect(function(input)
        if dragging and IsMove(input) then FromX(input.Position.X) end
    end))
    window:_connect(UserInputService.InputEnded:Connect(function(input)
        if dragging and IsDown(input) then
            dragging = false
            Tween(Knob, { Size = UDim2.fromOffset(14, 14) }, 0.2, Enum.EasingStyle.Back)
        end
    end))

    Render(true)

    local Slider = { Instance = Row }
    function Slider:Set(v) Set(v, true) end
    function Slider:Get() return value end
    return Slider
end

function TabMethods:Toggle(o)
    o = Opt(o)
    local window   = self._window
    local title    = o.Title or o.Name or "Toggle"
    local desc     = o.Desc or o.Description
    local callback = o.Callback or function() end
    local value    = Val(o.Default) == true
    local height   = desc and 64 or 50

    local Row = Create("TextButton", {
        Parent = self._page, LayoutOrder = self:_next(),
        Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = Theme.Card,
        AutoButtonColor = false, Text = "", Corner(10),
    })
    local RowStroke = Stroke()
    RowStroke.Parent = Row
    window:_interactive(Row)

    Label({
        Parent = Row, Position = UDim2.fromOffset(20, desc and 13 or 0),
        Size = UDim2.new(1, -100, 0, desc and 20 or height),
        Text = title, Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd,
    })
    if desc then
        Label({
            Parent = Row, Position = UDim2.fromOffset(20, 34), Size = UDim2.new(1, -100, 0, 16),
            Text = desc, TextSize = 12, TextColor3 = Theme.SubText, TextTruncate = Enum.TextTruncate.AtEnd,
        })
    end

    local Track = Create("Frame", {
        Parent = Row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -20, 0.5, 0),
        Size = UDim2.fromOffset(42, 24), BackgroundColor3 = Theme.Box, Corner(999),
    })
    local TrackStroke = Stroke()
    TrackStroke.Parent = Track
    local Knob = Create("Frame", {
        Parent = Track, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0),
        Size = UDim2.fromOffset(16, 16), BackgroundColor3 = rgb(240, 240, 240), Corner(999),
    })

    local function Render(instant)
        local t = instant and 0 or 0.25
        Tween(Track, { BackgroundColor3 = value and Theme.Accent or Theme.Box }, t)
        Tween(TrackStroke, { Color = value and Theme.Accent or Theme.Stroke }, t)
        Tween(Knob, {
            Position = value and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 4, 0.5, 0),
            BackgroundColor3 = value and Theme.OnAccent or rgb(240, 240, 240),
        }, t, Enum.EasingStyle.Quint)
    end

    Row.MouseEnter:Connect(function()
        Tween(Row, { BackgroundColor3 = Theme.CardHover })
        Tween(RowStroke, { Color = Theme.StrokeHover })
    end)
    Row.MouseLeave:Connect(function()
        Tween(Row, { BackgroundColor3 = Theme.Card })
        Tween(RowStroke, { Color = Theme.Stroke })
    end)
    Row.MouseButton1Down:Connect(function() Tween(Knob, { Size = UDim2.fromOffset(20, 16) }, 0.1) end)
    Row.MouseButton1Up:Connect(function() Tween(Knob, { Size = UDim2.fromOffset(16, 16) }, 0.2) end)
    Row.MouseButton1Click:Connect(function()
        value = not value
        Render()
        SafeCall(callback, value)
    end)

    Render(true)

    local Toggle = { Instance = Row }
    function Toggle:Set(v) value = v == true Render() SafeCall(callback, value) end
    function Toggle:Get() return value end
    return Toggle
end

function TabMethods:Keybind(o)
    o = Opt(o)
    local window   = self._window
    local title    = o.Title or o.Name or "Keybind"
    local desc     = o.Desc or o.Description
    local value    = Val(o.Value) or Val(o.Default) or "None"
    local callback = o.Callback or function() end
    local locked   = o.Locked == true
    local height   = desc and 64 or 50
    if typeof(value) == "EnumItem" then value = value.Name end

    local Row = Create("TextButton", {
        Parent = self._page, LayoutOrder = self:_next(),
        Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = Theme.Card,
        AutoButtonColor = false, Text = "", Corner(10),
    })
    local RowStroke = Stroke()
    RowStroke.Parent = Row
    window:_interactive(Row)

    local TitleLbl = Label({
        Parent = Row, Position = UDim2.fromOffset(20, desc and 13 or 0),
        Size = UDim2.new(1, -150, 0, desc and 20 or height),
        Text = title, Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local DescLbl = Label({
        Parent = Row, Position = UDim2.fromOffset(20, 34), Size = UDim2.new(1, -150, 0, 16),
        Text = desc or "", TextSize = 12, TextColor3 = Theme.SubText,
        TextTruncate = Enum.TextTruncate.AtEnd, Visible = desc ~= nil,
    })

    local Pill = Create("Frame", {
        Parent = Row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -18, 0.5, 0),
        Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = Theme.Inner, Corner(8), Padding(0, 14, 0, 14),
        Create("UISizeConstraint", { MinSize = Vector2.new(44, 30) }),
    })
    local PillStroke = Stroke()
    PillStroke.Parent = Pill
    local PillText = Label({
        Parent = Pill, Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X,
        Text = value, Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center,
    })

    local a = locked and 0.5 or 0
    TitleLbl.TextTransparency, DescLbl.TextTransparency, PillText.TextTransparency = a, a, a

    local listening, listenConn = false, nil
    local function Stop()
        listening = false
        if listenConn then listenConn:Disconnect() listenConn = nil end
        PillText.Text = value
        Tween(PillStroke, { Color = Theme.Stroke })
        Tween(PillText, { TextColor3 = Theme.Text })
        -- release a moment later so the key you just pressed doesn't also toggle the UI
        SafeDelay(0.15, function() window._binding = false end)
    end

    Row.MouseEnter:Connect(function()
        if locked then return end
        Tween(Row, { BackgroundColor3 = Theme.CardHover })
        Tween(RowStroke, { Color = Theme.StrokeHover })
    end)
    Row.MouseLeave:Connect(function()
        Tween(Row, { BackgroundColor3 = Theme.Card })
        Tween(RowStroke, { Color = Theme.Stroke })
    end)
    Row.MouseButton1Click:Connect(function()
        if locked or listening then return end
        listening = true
        window._binding = true
        PillText.Text = "..."
        Tween(PillStroke, { Color = Theme.Accent })
        Tween(PillText, { TextColor3 = Theme.Accent })
        listenConn = window:_connect(UserInputService.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
            local key = input.KeyCode
            if key == Enum.KeyCode.Escape or key == Enum.KeyCode.Backspace then Stop() return end
            value = key.Name
            Stop()
            SafeCall(callback, value)
        end))
    end)

    local Keybind = { Instance = Row }
    function Keybind:Set(v)
        value = typeof(v) == "EnumItem" and v.Name or tostring(v)
        PillText.Text = value
        SafeCall(callback, value)
    end
    function Keybind:Get() return value end
    return Keybind
end

function TabMethods:Colorpicker(o)
    o = Opt(o)
    local window   = self._window
    local title    = o.Title or o.Name or "Colorpicker"
    local desc     = o.Desc or o.Description
    local color    = Val(o.Default) or Color3.new(1, 1, 1)
    local hasAlpha = o.Transparency ~= nil
    local alpha    = o.Transparency or 0
    local callback = o.Callback or function() end
    local locked   = o.Locked == true
    local height   = desc and 64 or 50

    local Row = Create("TextButton", {
        Parent = self._page, LayoutOrder = self:_next(),
        Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = Theme.Card,
        AutoButtonColor = false, Text = "", Corner(10),
    })
    local RowStroke = Stroke()
    RowStroke.Parent = Row
    window:_interactive(Row)

    local TitleLbl = Label({
        Parent = Row, Position = UDim2.fromOffset(20, desc and 13 or 0),
        Size = UDim2.new(1, -110, 0, desc and 20 or height),
        Text = title, Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local DescLbl = Label({
        Parent = Row, Position = UDim2.fromOffset(20, 34), Size = UDim2.new(1, -110, 0, 16),
        Text = desc or "", TextSize = 12, TextColor3 = Theme.SubText,
        TextTruncate = Enum.TextTruncate.AtEnd, Visible = desc ~= nil,
    })
    local Swatch = Create("Frame", {
        Parent = Row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -18, 0.5, 0),
        Size = UDim2.fromOffset(44, 26), BackgroundColor3 = color, BackgroundTransparency = alpha,
        Corner(6), Stroke(),
    })

    local a = locked and 0.5 or 0
    TitleLbl.TextTransparency, DescLbl.TextTransparency = a, a

    Row.MouseEnter:Connect(function()
        if locked then return end
        Tween(Row, { BackgroundColor3 = Theme.CardHover })
        Tween(RowStroke, { Color = Theme.StrokeHover })
    end)
    Row.MouseLeave:Connect(function()
        Tween(Row, { BackgroundColor3 = Theme.Card })
        Tween(RowStroke, { Color = Theme.Stroke })
    end)
    Row.MouseButton1Click:Connect(function()
        if locked then return end
        window:_openColorPicker({
            Title = title, Color = color, Alpha = alpha, HasAlpha = hasAlpha,
            OnApply = function(c, t)
                color, alpha = c, t
                Tween(Swatch, { BackgroundColor3 = c, BackgroundTransparency = t })
                SafeCall(callback, c, t)
            end,
        })
    end)

    local Colorpicker = { Instance = Row }
    function Colorpicker:Set(c, t)
        color, alpha = c, t or alpha
        Swatch.BackgroundColor3, Swatch.BackgroundTransparency = color, alpha
        SafeCall(callback, color, alpha)
    end
    function Colorpicker:Get() return color, alpha end
    return Colorpicker
end

function TabMethods:Input(o)
    o = Opt(o)
    local window    = self._window
    local title     = o.Title or o.Name or "Input"
    local desc      = o.Desc or o.Description
    local value     = tostring(o.Value or o.Default or "")
    local icon      = o.InputIcon
    local hasIcon   = icon ~= nil and icon ~= ""
    local textarea  = o.Type == "Textarea"
    local callback  = o.Callback or function() end
    local locked    = o.Locked == true
    local headH     = desc and 64 or 50
    local height    = textarea and (desc and 58 or 42) + 84 + 16 or headH

    local Row = Create("Frame", {
        Parent = self._page, LayoutOrder = self:_next(),
        Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = Theme.Card, Corner(10),
    })
    local RowStroke = Stroke()
    RowStroke.Parent = Row

    -- "Input": box on the right of the title. "Textarea": big box under the title.
    local textW = textarea and -40 or -270
    local titleY = textarea and 14 or (desc and 13 or 0)
    local TitleLbl = Label({
        Parent = Row, Position = UDim2.fromOffset(20, titleY),
        Size = UDim2.new(1, textW, 0, (textarea or desc) and 20 or headH),
        Text = title, Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local DescLbl = Label({
        Parent = Row, Position = UDim2.fromOffset(20, titleY + 21), Size = UDim2.new(1, textW, 0, 16),
        Text = desc or "", TextSize = 12, TextColor3 = Theme.SubText,
        TextTruncate = Enum.TextTruncate.AtEnd, Visible = desc ~= nil,
    })

    local Box = Create("Frame", {
        Parent = Row, BackgroundColor3 = Theme.Inner, ClipsDescendants = true, Corner(8),
        AnchorPoint = textarea and Vector2.new(0, 1) or Vector2.new(1, 0.5),
        Position = textarea and UDim2.new(0, 16, 1, -16) or UDim2.new(1, -18, 0.5, 0),
        Size = textarea and UDim2.new(1, -32, 0, 84) or UDim2.fromOffset(230, 32),
    })
    local BoxStroke = Stroke()
    BoxStroke.Parent = Box
    window:_interactive(Box)

    local tx = 10
    if hasIcon then
        local Img = Create("ImageLabel", {
            Parent = Box, AnchorPoint = Vector2.new(0, textarea and 0 or 0.5),
            Position = textarea and UDim2.fromOffset(10, 9) or UDim2.new(0, 10, 0.5, 0),
            Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1,
            ImageColor3 = IsLucide(icon) and Theme.SubText or Color3.new(1, 1, 1),
        })
        ApplyIcon(Img, icon)
        tx = 34
    end

    local TB = Create("TextBox", {
        Parent = Box, Position = UDim2.fromOffset(tx, textarea and 8 or 0),
        Size = textarea and UDim2.new(1, -tx - 10, 1, -16) or UDim2.new(1, -tx - 10, 1, 0),
        BackgroundTransparency = 1, Text = value, PlaceholderText = o.Placeholder or "",
        PlaceholderColor3 = Theme.SubText, ClearTextOnFocus = false, TextEditable = not locked,
        Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = textarea and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
        MultiLine = textarea, TextWrapped = textarea,
    })

    local a = locked and 0.5 or 0
    TitleLbl.TextTransparency, DescLbl.TextTransparency, TB.TextTransparency = a, a, a

    Row.MouseEnter:Connect(function() if not locked then Tween(RowStroke, { Color = Theme.StrokeHover }) end end)
    Row.MouseLeave:Connect(function() Tween(RowStroke, { Color = Theme.Stroke }) end)
    TB.Focused:Connect(function()
        if locked then TB:ReleaseFocus() return end
        Tween(BoxStroke, { Color = Theme.Accent })
    end)
    TB.FocusLost:Connect(function()
        Tween(BoxStroke, { Color = Theme.Stroke })
        if locked then return end
        value = TB.Text
        SafeCall(callback, value)
    end)

    local Input = { Instance = Row }
    function Input:Set(v)
        value = tostring(v)
        TB.Text = value
        SafeCall(callback, value)
    end
    function Input:Get() return value end
    return Input
end

function TabMethods:Dropdown(o)
    o = Opt(o)
    local window   = self._window
    local title    = o.Title or o.Name or "Dropdown"
    local desc     = o.Desc or o.Description
    local values   = o.Values or {}
    local value    = Val(o.Default) or values[1]
    local callback = o.Callback or function() end
    local headH    = desc and 64 or 50
    local optH, gap = 34, 6
    local listH    = #values * optH + math.max(#values - 1, 0) * gap
    local open     = false

    local Row = Create("Frame", {
        Parent = self._page, LayoutOrder = self:_next(),
        Size = UDim2.new(1, 0, 0, headH), BackgroundColor3 = Theme.Card, ClipsDescendants = true, Corner(10),
    })
    local RowStroke = Stroke()
    RowStroke.Parent = Row

    local Head = Create("TextButton", {
        Parent = Row, Size = UDim2.new(1, 0, 0, headH), BackgroundTransparency = 1, AutoButtonColor = false, Text = "",
    })
    window:_interactive(Head)

    Label({
        Parent = Head, Position = UDim2.fromOffset(20, desc and 13 or 0),
        Size = UDim2.new(1, -170, 0, desc and 20 or headH),
        Text = title, Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.AtEnd,
    })
    if desc then
        Label({
            Parent = Head, Position = UDim2.fromOffset(20, 34), Size = UDim2.new(1, -170, 0, 16),
            Text = desc, TextSize = 12, TextColor3 = Theme.SubText, TextTruncate = Enum.TextTruncate.AtEnd,
        })
    end

    local Pill = Create("Frame", {
        Parent = Head, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -18, 0.5, 0),
        Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = Theme.Inner, Corner(8), Stroke(), Padding(0, 10, 0, 14),
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
        }),
    })
    local ValueLbl = Label({
        Parent = Pill, LayoutOrder = 1, Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X,
        Text = tostring(value or ""), Font = Enum.Font.GothamMedium, TextSize = 13,
    })
    local Arrow = Create("ImageLabel", {
        Parent = Pill, LayoutOrder = 2, Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1,
        ImageColor3 = Theme.SubText,
    })
    ApplyIcon(Arrow, "chevron-down")

    local List = Create("Frame", {
        Parent = Row, Position = UDim2.fromOffset(14, headH), Size = UDim2.new(1, -28, 0, listH),
        BackgroundTransparency = 1,
        Create("UIListLayout", { Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder }),
    })

    local options = {}
    local function Refresh()
        ValueLbl.Text = tostring(value or "")
        for v, opt in pairs(options) do
            local on = v == value
            Tween(opt.Label, { TextColor3 = on and Theme.Accent or Theme.Text })
            Tween(opt.Stroke, { Color = on and Theme.StrokeHover or Theme.Stroke })
        end
    end

    local function SetOpen(state)
        open = state
        Tween(Row, { Size = UDim2.new(1, 0, 0, headH + (open and listH + 14 or 0)) }, 0.3, Enum.EasingStyle.Quint)
        Tween(Arrow, { Rotation = open and 180 or 0 }, 0.3, Enum.EasingStyle.Quint)
    end

    for i, v in ipairs(values) do
        local Btn = Create("TextButton", {
            Parent = List, LayoutOrder = i, Size = UDim2.new(1, 0, 0, optH),
            BackgroundColor3 = Theme.Inner, AutoButtonColor = false, Text = "", Corner(8),
        })
        local BtnStroke = Stroke()
        BtnStroke.Parent = Btn
        window:_interactive(Btn)
        local L = Label({
            Parent = Btn, Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 1, 0),
            Text = tostring(v), Font = Enum.Font.GothamMedium, TextSize = 13,
        })
        options[v] = { Label = L, Stroke = BtnStroke }

        Btn.MouseEnter:Connect(function() Tween(Btn, { BackgroundColor3 = Theme.CardHover }) end)
        Btn.MouseLeave:Connect(function() Tween(Btn, { BackgroundColor3 = Theme.Inner }) end)
        Btn.MouseButton1Click:Connect(function()
            local changed = value ~= v
            value = v
            Refresh()
            SetOpen(false)
            if changed then SafeCall(callback, v) end
        end)
    end

    Head.MouseEnter:Connect(function() Tween(RowStroke, { Color = Theme.StrokeHover }) end)
    Head.MouseLeave:Connect(function() Tween(RowStroke, { Color = Theme.Stroke }) end)
    Head.MouseButton1Click:Connect(function() SetOpen(not open) end)

    Refresh()

    local Dropdown = { Instance = Row }
    function Dropdown:Set(v) value = v Refresh() end
    function Dropdown:Get() return value end
    return Dropdown
end

--==================================================================--
--                          HOME CARDS                              --
--==================================================================--

-- {display} = display name, {user} = username
local function FillTokens(s)
    return (s:gsub("{display}", LocalPlayer.DisplayName):gsub("{user}", LocalPlayer.Name))
end

function TabMethods:Welcome(o)
    o = Opt(o)
    local animated  = o.Animated ~= false
    local mainTitle = o.MainTitle or "Welcome back, {display}"

    local Card = Create("Frame", {
        Parent = self._page, LayoutOrder = self:_next(), Size = UDim2.new(1, 0, 0, 188),
        BackgroundColor3 = Color3.new(1, 1, 1), ClipsDescendants = true, Corner(12), Stroke(),
    })
    local CardGradient = Create("UIGradient", {
        Parent = Card, Rotation = 15,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.WelcomeBase),
            ColorSequenceKeypoint.new(0.4, Theme.WelcomeBase),
            ColorSequenceKeypoint.new(0.7, Theme.Tint),
            ColorSequenceKeypoint.new(1, rgb(42, 44, 48)),
        }),
        Offset = Vector2.new(animated and -0.25 or 0, 0),
    })

    if animated then
        self._window:_track(TweenService:Create(CardGradient, TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
            { Offset = Vector2.new(0.25, 0) })):Play()

        local Shine = Create("Frame", {
            Parent = Card, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Corner(12),
        })
        local ShineGradient = Create("UIGradient", {
            Parent = Shine, Rotation = 20, Offset = Vector2.new(-1, 0),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.45, 1),
                NumberSequenceKeypoint.new(0.5, 0.93),
                NumberSequenceKeypoint.new(0.55, 1),
                NumberSequenceKeypoint.new(1, 1),
            }),
        })
        SafeSpawn(function()
            while Shine.Parent do
                ShineGradient.Offset = Vector2.new(-1, 0)
                Tween(ShineGradient, { Offset = Vector2.new(1, 0) }, 2.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
                task.wait(5)
            end
        end)
    end

    Create("Frame", {
        Parent = Card, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.new(0, 2, 1, -18), BackgroundColor3 = rgb(200, 205, 210),
        BackgroundTransparency = 0.45, BorderSizePixel = 0,
    })
    Label({
        Parent = Card, Position = UDim2.fromOffset(32, 56), Size = UDim2.new(1, -180, 0, 14),
        Text = o.Title or "WELCOME BACK", Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Theme.Accent,
    })

    -- main title: the first {display}/{user} gets the accent shimmer, the rest is white
    local pre, highlight, post = mainTitle, "", ""
    local s1, e1 = mainTitle:find("{display}", 1, true)
    local s2, e2 = mainTitle:find("{user}", 1, true)
    if s1 and (not s2 or s1 < s2) then
        pre, highlight, post = mainTitle:sub(1, s1 - 1), LocalPlayer.DisplayName, mainTitle:sub(e1 + 1)
    elseif s2 then
        pre, highlight, post = mainTitle:sub(1, s2 - 1), LocalPlayer.Name, mainTitle:sub(e2 + 1)
    end

    local NameRow = Create("Frame", {
        Parent = Card, Position = UDim2.fromOffset(32, 74), Size = UDim2.new(1, -180, 0, 34),
        BackgroundTransparency = 1, ClipsDescendants = true,
        Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder }),
    })
    local function Part(order, text, color)
        return Label({
            Parent = NameRow, LayoutOrder = order, Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X,
            Text = text, Font = Enum.Font.GothamBold, TextSize = 28, TextColor3 = color or Theme.Text,
        })
    end
    if pre ~= "" then Part(1, FillTokens(pre)) end
    if highlight ~= "" then
        local NameLbl = Part(2, highlight, animated and Color3.new(1, 1, 1) or Theme.Accent)
        if animated then
            local NameGradient = Create("UIGradient", {
                Parent = NameLbl, Offset = Vector2.new(-1, 0),
                Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Theme.Accent),
                    ColorSequenceKeypoint.new(0.5, Theme.Shine),
                    ColorSequenceKeypoint.new(1, Theme.Accent),
                }),
            })
            self._window:_track(TweenService:Create(NameGradient, TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
                { Offset = Vector2.new(1, 0) })):Play()
        end
    end
    if post ~= "" then Part(3, FillTokens(post)) end

    Label({
        Parent = Card, Position = UDim2.fromOffset(32, 114), Size = UDim2.new(1, -180, 0, 18),
        Text = FillTokens(o.Desc or "@{user}"), TextSize = 13, TextColor3 = Theme.SubText,
    })
    local Avatar = Create("ImageLabel", {
        Parent = Card, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -48, 0.5, 0),
        Size = UDim2.fromOffset(96, 96), BackgroundColor3 = Theme.Box, Image = "",
        Corner(999), Create("UIStroke", { Color = rgb(55, 57, 62), Thickness = 3 }),
    })
    SafeSpawn(function()
        local ok, img = Try(Players.GetUserThumbnailAsync, Players, LocalPlayer.UserId,
            Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
        if ok then Avatar.Image = img end
    end)

    return { Instance = Card }
end

function TabMethods:Information(o)
    o = Opt(o)
    local tabs = {}
    for i = 1, 4 do
        local t = o["Tab" .. i]
        if type(t) == "table" and t.Enabled ~= false then table.insert(tabs, t) end
    end

    local Card = Create("Frame", {
        Parent = self._page, LayoutOrder = self:_next(), Size = UDim2.new(1, 0, 0, #tabs > 0 and 168 or 74),
        BackgroundColor3 = Theme.Card, Corner(12), Stroke(),
    })
    Label({
        Parent = Card, Position = UDim2.fromOffset(22, 20), Size = UDim2.new(1, -140, 0, 12),
        Text = o.Title or (string.upper(self._window._title) .. " SCRIPTHUB"), Font = Enum.Font.GothamBold,
        TextSize = 10, TextColor3 = Theme.Accent,
    })
    Label({
        Parent = Card, Position = UDim2.fromOffset(22, 36), Size = UDim2.new(1, -140, 0, 22),
        Text = o.Desc or "Version Information", Font = Enum.Font.GothamBold, TextSize = 16,
    })
    local Badge = Create("Frame", {
        Parent = Card, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -22, 0, 24),
        Size = UDim2.fromOffset(0, 26), AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = Theme.Box, Corner(6), Stroke(), Padding(0, 10, 0, 10),
    })
    Label({
        Parent = Badge, Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X,
        Text = o.Version or "v1.0.0", Font = Enum.Font.GothamBold, TextSize = 12,
    })
    if #tabs == 0 then return { Instance = Card } end

    Create("Frame", {
        Parent = Card, Position = UDim2.fromOffset(22, 72), Size = UDim2.new(1, -44, 0, 1),
        BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0,
    })
    local Row = Create("Frame", {
        Parent = Card, Position = UDim2.fromOffset(22, 90), Size = UDim2.new(1, -44, 0, 54),
        BackgroundTransparency = 1,
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 12),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }),
    })
    local n = #tabs
    for i, t in ipairs(tabs) do
        local Box = Create("Frame", {
            Parent = Row, LayoutOrder = i, Size = UDim2.new(1 / n, -12 * (n - 1) / n, 1, 0),
            BackgroundColor3 = Theme.Inner, Corner(8),
        })
        local BoxStroke = Stroke()
        BoxStroke.Parent = Box
        Box.MouseEnter:Connect(function() Tween(BoxStroke, { Color = Theme.StrokeHover }) end)
        Box.MouseLeave:Connect(function() Tween(BoxStroke, { Color = Theme.Stroke }) end)
        local IconBox = Create("Frame", {
            Parent = Box, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0),
            Size = UDim2.fromOffset(28, 28), BackgroundColor3 = Theme.Box, Corner(6), Stroke(),
        })
        if t.Icon and t.Icon ~= "" then
            local Img = Create("ImageLabel", {
                Parent = IconBox, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1,
                ImageColor3 = IsLucide(t.Icon) and Theme.SubText or Color3.new(1, 1, 1),
            })
            ApplyIcon(Img, t.Icon)
        end
        Label({
            Parent = Box, Position = UDim2.fromOffset(50, 10), Size = UDim2.new(1, -58, 0, 14),
            Text = t.Title or "", TextSize = 11, TextColor3 = Theme.SubText, TextTruncate = Enum.TextTruncate.AtEnd,
        })
        Label({
            Parent = Box, Position = UDim2.fromOffset(50, 26), Size = UDim2.new(1, -58, 0, 18),
            Text = t.Value or "", Font = Enum.Font.GothamBold, TextSize = 13,
            TextColor3 = t.Accent and Theme.Accent or Theme.Text, TextTruncate = Enum.TextTruncate.AtEnd,
        })
    end

    return { Instance = Card }
end

function TabMethods:LabelV2(o)
    o = Opt(o)
    local Card = Create("Frame", {
        Parent = self._page, LayoutOrder = self:_next(), Size = UDim2.new(1, 0, 0, 70),
        BackgroundColor3 = Theme.Card, Corner(12), Stroke(),
    })
    local Heart = Create("Frame", {
        Parent = Card, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 18, 0.5, 0),
        Size = UDim2.fromOffset(34, 34), BackgroundColor3 = Theme.Box, Corner(8),
    })
    local HeartLbl = Label({
        Parent = Heart, Size = UDim2.fromScale(1, 1), Text = "♥", TextSize = 20,
        TextColor3 = Theme.Heart, TextXAlignment = Enum.TextXAlignment.Center,
    })
    self._window:_track(TweenService:Create(HeartLbl, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { TextSize = 23 })):Play()
    local TitleLbl = Label({
        Parent = Card, Position = UDim2.fromOffset(64, 16), Size = UDim2.new(1, -150, 0, 18),
        Text = o.Title or "Changelog", Font = Enum.Font.GothamBold, TextSize = 14,
    })
    local DescLbl = Label({
        Parent = Card, Position = UDim2.fromOffset(64, 36), Size = UDim2.new(1, -150, 0, 16),
        Text = o.Desc or "", TextSize = 12, TextColor3 = Theme.SubText, TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local TagLbl = Label({
        Parent = Card, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -22, 0.5, 0),
        Size = UDim2.fromOffset(80, 16), Text = o.VersionTag or "",
        TextSize = 12, TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Right,
    })

    local LabelV2 = { Instance = Card }
    function LabelV2:SetTitle(t) TitleLbl.Text = t end
    function LabelV2:SetDesc(t) DescLbl.Text = t end
    function LabelV2:SetVersionTag(t) TagLbl.Text = t end
    return LabelV2
end

-- Returned by Window:Game() when you're not in that game: every call does nothing.
local Dummy = setmetatable({}, { __index = function(t) return function() return t end end })

--==================================================================--
--                SESSION (keeps your hub across rebuilds)          --
--==================================================================--
-- The Window / Tab / element objects you get back are light wrappers.
-- When the hub rebuilds itself (theme or accent change from Settings), every
-- builder call you made is replayed on the new window and the wrappers are
-- pointed at the new objects, so your variables (Window, Tab, Label...) keep working.

local BUILDERS = {
    Tab = true, UserLabel = true, Game = true,
    Section = true, Button = true, Label = true, Slider = true, Toggle = true, Keybind = true,
    Colorpicker = true, Input = true, Dropdown = true, Welcome = true, Information = true, LabelV2 = true,
}

local Session -- { cfg, root, log }

local function Wrap(real)
    local proxy = { __real = real }
    return setmetatable(proxy, {
        __index = function(t, k)
            local r = rawget(t, "__real")
            if r == nil then return nil end
            local v = r[k]
            -- tab fields (Window.GameTab) are wrapped too, so elements added to them survive rebuilds
            if type(v) == "table" and getmetatable(v) == TabMethods then
                local fields = rawget(t, "__fields")
                if not fields then
                    fields = {}
                    rawset(t, "__fields", fields)
                end
                if not fields[k] then
                    fields[k] = Wrap(v)
                    if Session then
                        table.insert(Session.log, { parent = t, field = k, proxy = fields[k] })
                    end
                end
                return fields[k]
            end
            if type(v) ~= "function" then return v end
            if BUILDERS[k] then
                return function(self, ...)
                    local target = rawget(t, "__real")
                    if self ~= t then return target[k](self, ...) end
                    local child = Wrap(target[k](target, ...))
                    if Session then
                        table.insert(Session.log, { parent = t, method = k, args = table.pack(...), proxy = child })
                    end
                    return child
                end
            end
            return function(self, ...)
                local target = rawget(t, "__real")
                if self == t then return target[k](target, ...) end
                return target[k](self, ...)
            end
        end,
        __newindex = function(t, k, v)
            local r = rawget(t, "__real")
            if r ~= nil then r[k] = v end
        end,
    })
end

-- Rebuilds the window (with Soda._override applied) and replays every builder call.
function Soda:_Rebuild()
    local s = Session
    if not s then return end
    rawset(s.root, "__real", self:_BuildWindow(s.cfg))
    for _, e in ipairs(s.log) do
        local parent = rawget(e.parent, "__real")
        local ok, res = pcall(function()
            if e.field then return parent[e.field] end
            return parent[e.method](parent, table.unpack(e.args, 1, e.args.n))
        end)
        if not ok then
            warn("[Soda] Rebuild failed for " .. tostring(e.method or e.field) .. ": " .. tostring(res))
            res = Dummy
        end
        rawset(e.proxy, "__real", res)
    end
end

function Soda:CreateWindow(cfg)
    cfg = cfg or {}
    Soda._override = nil
    local root = Wrap(self:_BuildWindow(cfg))
    Session = { cfg = cfg, root = root, log = {} }
    return root
end

--==================================================================--
--                            WINDOW                                --
--==================================================================--

function Soda:_BuildWindow(cfg)
    cfg = cfg or {}
    local override = Soda._override -- set when switching theme from settings
    Soda._override = nil
    local ThemeName = (override and override.Theme) or cfg.Theme
    if not Themes[ThemeName] then ThemeName = "Default" end
    local customAccent = override and override.Accent or nil
    ApplyTheme(ThemeName, customAccent)
    FolderName = cfg.Folder or "SodaLolScriptHub"
    SafeSpawn(GetLucide)

    local TitleText = cfg.Title or "Soda.lol"
    local toggleKey = (override and override.ToggleKey) or cfg.ToggleKey or Enum.KeyCode.K

    -- fully shut down any previous window (stops its loops), e.g. when re-executing the script
    if Env.__SodaWindow then
        pcall(function() Env.__SodaWindow:Destroy() end)
        Env.__SodaWindow = nil
    end

    local Window = { Tabs = {}, Active = nil, Visible = false, GameSupported = false }
    Window._title = TitleText
    Window.GameName = GetGameName()
    local conns, interactive, loopTweens = {}, {}, {}
    local tabOrder = 10

    function Window:_connect(c) table.insert(conns, c) return c end
    function Window:_interactive(obj) table.insert(interactive, obj) end
    function Window:_track(tw) table.insert(loopTweens, tw) return tw end

    local W, H = 820, 520
    local TOP = 52
    local SIDE = 200

    local Parent = GetGuiParent()
    local old = Parent:FindFirstChild("SodaHub")
    if old then old:Destroy() end

    local Gui = Create("ScreenGui", {
        Name = "SodaHub", ResetOnSpawn = false, IgnoreGuiInset = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999,
    })
    pcall(function() if syn and syn.protect_gui then syn.protect_gui(Gui) end end)
    Gui.Parent = Parent
    Window.Gui = Gui
    Glassify(Gui)

    -- glass themes blur the game behind the hub while it's open
    local Lighting = game:GetService("Lighting")
    local oldBlur = Lighting:FindFirstChild("SodaGlassBlur")
    if oldBlur then oldBlur:Destroy() end
    local GlassBlur = Theme.Glass and Create("BlurEffect", { Parent = Lighting, Name = "SodaGlassBlur", Size = 0 }) or nil

    -- "SodaLogo" = the built-in split logo, anything else = Lucide / rbxassetid / png icon
    local IconName = cfg.Icon or "SodaLogo"
    local useSoda = type(IconName) ~= "string" or IconName == "" or IconName:lower():gsub("%s", "") == "sodalogo"
    local LogoTop    = useSoda and LoadLogoPiece("soda_top.png", LOGO_TOP_B64)
    local LogoBottom = useSoda and LoadLogoPiece("soda_bottom.png", LOGO_BOTTOM_B64)

    -- Builds the logo: two pieces (top + accent bottom) for SodaLogo, a single image for custom icons.
    local function LogoPieces(parent, size)
        if not useSoda then
            local img = Create("ImageLabel", {
                Parent = parent, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1,
                ImageColor3 = IsLucide(IconName) and Theme.Accent or Color3.new(1, 1, 1),
            })
            ApplyIcon(img, IconName, size > 48 and 256 or 48)
            return img, nil
        end
        if LogoTop and LogoBottom then
            local top = Create("ImageLabel", {
                Parent = parent, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Image = LogoTop,
                ImageColor3 = Theme.LogoTop,
            })
            local bottom = Create("ImageLabel", {
                Parent = parent, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, Image = LogoBottom,
                ImageColor3 = Theme.Accent,
            })
            return top, bottom
        end
        local top = Label({
            Parent = parent, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(size, size), Text = "S", Font = Enum.Font.GothamBlack,
            TextSize = math.floor(size * 0.9), TextColor3 = Theme.Accent, TextXAlignment = Enum.TextXAlignment.Center,
        })
        return top, nil
    end

    local function AlphaProp(obj)
        return obj:IsA("ImageLabel") and "ImageTransparency" or "TextTransparency"
    end

    --// Main window
    local Main = Create("CanvasGroup", {
        Parent = Gui, Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H),
        BackgroundColor3 = Theme.Background, GroupTransparency = 1, Visible = false, Corner(10),
    })
    local Scale = Create("UIScale", { Parent = Main })
    Window._scale = Scale

    -- final scale = default size for this screen * userScale (DefaultSize / resizing),
    -- never bigger than the screen and never smaller than 25% of the window
    local userScale = (override and override.UserScale) or ParseSize(cfg.DefaultSize)
    local baseScale, defaultFit, minScale, maxScale = 1, 1, 0.25, 1
    local function ClampScale(v)
        return math.clamp(v, minScale, maxScale)
    end
    local function UpdateScale()
        local vp = workspace.CurrentCamera.ViewportSize
        local fit = math.min((vp.X - 30) / W, (vp.Y - 30) / H)
        if IsMobile then
            defaultFit = math.clamp(fit * 0.8, 0.35, 0.7) -- smaller on phones / tablets
        else
            defaultFit = math.clamp(fit, 0.45, 1)
        end
        maxScale = math.max(fit, defaultFit)
        minScale = math.min(0.25, defaultFit)
        baseScale = ClampScale(defaultFit * userScale)
        if Window.Visible then Scale.Scale = baseScale end
    end
    UpdateScale()
    Window:_connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale))

    --// Topbar
    local Topbar = Create("Frame", {
        Parent = Main, Size = UDim2.new(1, 0, 0, TOP), BackgroundTransparency = 1,
    })
    Create("Frame", {
        Parent = Main, Position = UDim2.fromOffset(0, TOP), Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0,
    })

    local TitleHolder = Create("Frame", {
        Parent = Topbar, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1,
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
        }),
    })
    local TopLogo = Create("Frame", {
        Parent = TitleHolder, LayoutOrder = 1, Size = UDim2.fromOffset(26, 26), BackgroundTransparency = 1,
    })
    LogoPieces(TopLogo, 26)
    Label({
        Parent = TitleHolder, LayoutOrder = 2, Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X,
        RichText = true, Text = FormatTitle(TitleText), Font = Enum.Font.GothamBold, TextSize = 18,
    })

    local function TopButton(text, offset)
        local b = Create("TextButton", {
            Parent = Topbar, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, offset, 0.5, 0),
            Size = UDim2.fromOffset(30, 30), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1,
            AutoButtonColor = false, Text = text, Font = Enum.Font.GothamMedium, TextSize = 20,
            TextColor3 = Theme.SubText, Corner(8),
        })
        local s = Create("UIScale", { Parent = b })
        b.MouseEnter:Connect(function() Tween(b, { TextColor3 = Theme.Text, BackgroundTransparency = 0.93 }) end)
        b.MouseLeave:Connect(function() Tween(b, { TextColor3 = Theme.SubText, BackgroundTransparency = 1 }); Tween(s, { Scale = 1 }) end)
        b.MouseButton1Down:Connect(function() Tween(s, { Scale = 0.85 }, 0.1) end)
        b.MouseButton1Up:Connect(function() Tween(s, { Scale = 1 }, 0.25, Enum.EasingStyle.Back) end)
        Window:_interactive(b)
        return b
    end
    local CloseBtn = TopButton("×", -14)
    local MinBtn   = TopButton("–", -48)

    --// Animated lines (top bar)
    local linesOn
    if override then linesOn = override.AnimatedLines == true else linesOn = cfg.AnimatedLines == true end

    local LinesHolder = Create("Frame", {
        Parent = Topbar, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        ClipsDescendants = true, ZIndex = 0, Visible = linesOn,
    })
    local LINE_COUNT = 3
    local lineStyle = (override and override.LineStyle) or cfg.LineStyle or "Connected"
    local rng = Random.new()
    local lines = {}

    -- "Connected": separate see-through segments. "Smooth": solid rounded segments
    -- inside a half-transparent CanvasGroup, so joints never show.
    local function BuildLines()
        for _, l in ipairs(lines) do
            if l.group then l.group:Destroy() end
            for _, seg in ipairs(l.segs) do seg:Destroy() end
        end
        lines = {}
        local smooth = lineStyle == "Smooth"
        local count = smooth and 90 or 40
        for i = 1, LINE_COUNT do
            local line = {
                base = 14 + (i - 1) * 12,
                a1 = rng:NextNumber(4, 7), k1 = rng:NextNumber(0.006, 0.012), w1 = rng:NextNumber(0.6, 1.2) * (rng:NextInteger(0, 1) * 2 - 1),
                a2 = rng:NextNumber(1.5, 3), k2 = rng:NextNumber(0.018, 0.03), w2 = rng:NextNumber(1, 1.8) * (rng:NextInteger(0, 1) * 2 - 1),
                p1 = rng:NextNumber(0, math.pi * 2), p2 = rng:NextNumber(0, math.pi * 2),
                drift = rng:NextNumber(0.3, 0.6), flow = rng:NextNumber(1.5, 2.5),
                smooth = smooth, segs = {},
            }
            local parent = LinesHolder
            if smooth then
                line.group = Create("CanvasGroup", {
                    Parent = LinesHolder, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1,
                    Create("UIGradient", {
                        Transparency = NumberSequence.new({
                            NumberSequenceKeypoint.new(0, 1),
                            NumberSequenceKeypoint.new(0.15, 0),
                            NumberSequenceKeypoint.new(0.85, 0),
                            NumberSequenceKeypoint.new(1, 1),
                        }),
                    }),
                })
                parent = line.group
            end
            for s = 1, count do
                line.segs[s] = Create("Frame", {
                    Parent = parent, AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Theme.Accent,
                    BackgroundTransparency = smooth and 0 or 1, BorderSizePixel = 0,
                    smooth and Corner(999) or nil,
                })
            end
            lines[i] = line
        end
    end
    BuildLines()

    local function LineY(l, x, t)
        return l.base + l.a1 * math.sin(x * l.k1 + t * l.w1 + l.p1)
            + l.a2 * math.sin(x * l.k2 + t * l.w2 + l.p2)
            + 3 * math.sin(t * l.drift + l.p2)
    end

    local linesFade = linesOn and 1 or 0
    Window:_connect(RunService.RenderStepped:Connect(function(dt)
        linesFade += ((linesOn and 1 or 0) - linesFade) * math.min(dt * 5, 1)
        if not linesOn and linesFade < 0.01 then
            LinesHolder.Visible = false
            return
        end
        if not Window.Visible then return end
        LinesHolder.Visible = true
        local t = os.clock()
        for _, l in ipairs(lines) do
            local count = #l.segs
            local px, py = 0, LineY(l, 0, t)
            if l.group then l.group.GroupTransparency = 1 - 0.5 * linesFade end
            for s, seg in ipairs(l.segs) do
                local x = W * s / count
                local y = LineY(l, x, t)
                local dx, dy = x - px, y - py
                local mx = (x + px) / 2
                local len = math.sqrt(dx * dx + dy * dy)
                local wave = 0.5 + 0.5 * math.sin(mx * 0.012 - t * l.flow)
                seg.Position = UDim2.fromOffset(mx, (y + py) / 2)
                seg.Rotation = math.deg(math.atan2(dy, dx))
                if l.smooth then
                    seg.Size = UDim2.fromOffset(len + 2, 2)
                    seg.BackgroundColor3 = Theme.Accent:Lerp(Theme.Background, 0.5 * (1 - wave))
                else
                    local edge = math.min(mx / 120, (W - mx) / 120, 1)
                    seg.Size = UDim2.fromOffset(len + 1, 1.5)
                    seg.BackgroundTransparency = 1 - 0.5 * edge * (0.45 + 0.55 * wave) * linesFade
                end
                px, py = x, y
            end
        end
    end))

    function Window:SetLines(state)
        linesOn = state == true
    end

    function Window:SetLineStyle(style)
        if style == lineStyle then return end
        lineStyle = style
        BuildLines()
    end

    --// Sidebar
    local Sidebar = Create("Frame", {
        Parent = Main, Position = UDim2.fromOffset(0, TOP + 1), Size = UDim2.new(0, SIDE, 1, -(TOP + 1)),
        BackgroundColor3 = Theme.Sidebar, BorderSizePixel = 0, Padding(14),
        Create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
    })
    Create("Frame", {
        Parent = Main, Position = UDim2.fromOffset(SIDE, TOP + 1), Size = UDim2.new(0, 1, 1, -(TOP + 1)),
        BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0,
    })

    --// Content
    local Content = Create("Frame", {
        Parent = Main, Position = UDim2.fromOffset(SIDE + 1, TOP + 1),
        Size = UDim2.new(1, -(SIDE + 1), 1, -(TOP + 1)), BackgroundTransparency = 1, ClipsDescendants = true,
    })

    --// Theme particles (Sakura petals / Moonlit blood drops), below the top bar
    if Theme.Effect then
        local blood = Theme.Effect == "Blood"
        local tex = blood and LoadLogoPiece("drop.png", DROP_B64) or LoadLogoPiece("petal.png", PETAL_B64)
        local alphaProp = tex and "ImageTransparency" or "BackgroundTransparency"
        local areaH = H - TOP - 1
        local MAX = blood and 14 or 18
        local fxRng = Random.new()
        local particles, spawnTimer = {}, 0

        local FxHolder = Create("Frame", {
            Parent = Main, Position = UDim2.fromOffset(0, TOP + 1), Size = UDim2.new(1, 0, 1, -(TOP + 1)),
            BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 40,
        })

        local function Spawn()
            local s = blood and fxRng:NextNumber(8, 12) or fxRng:NextNumber(10, 16)
            local p = {
                age = 0, rot = fxRng:NextNumber(0, 360),
                vx = blood and fxRng:NextNumber(10, 45) or fxRng:NextNumber(25, 70),
                vy = blood and fxRng:NextNumber(110, 170) or fxRng:NextNumber(35, 70),
                spin = blood and 0 or fxRng:NextNumber(-90, 90),
                sway = fxRng:NextNumber(0, math.pi * 2),
                swayAmp = blood and 0 or fxRng:NextNumber(10, 25),
            }
            -- mostly from the top edge (left side), sometimes from the left edge
            if fxRng:NextNumber() < 0.7 then
                p.x, p.y = fxRng:NextNumber(-20, W * 0.7), -s
            else
                p.x, p.y = -s, fxRng:NextNumber(0, areaH * 0.5)
            end
            if tex then
                p.obj = Create("ImageLabel", {
                    Parent = FxHolder, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(s, s),
                    BackgroundTransparency = 1, Image = tex, ImageColor3 = Theme.Particle, ImageTransparency = 1,
                })
            else
                p.obj = Create("Frame", {
                    Parent = FxHolder, AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0,
                    Size = blood and UDim2.fromOffset(s * 0.6, s * 0.8) or UDim2.fromOffset(s, s * 0.6),
                    BackgroundColor3 = Theme.Particle, BackgroundTransparency = 1, Corner(999),
                })
            end
            return p
        end

        Window:_connect(RunService.RenderStepped:Connect(function(dt)
            if not Window.Visible then return end
            spawnTimer -= dt
            if spawnTimer <= 0 and #particles < MAX then
                spawnTimer = blood and fxRng:NextNumber(0.25, 0.6) or fxRng:NextNumber(0.2, 0.45)
                table.insert(particles, Spawn())
            end
            for i = #particles, 1, -1 do
                local p = particles[i]
                p.age += dt
                if blood then p.vy += 60 * dt end
                p.x += p.vx * dt
                p.y += p.vy * dt
                p.rot += p.spin * dt
                local obj = p.obj
                obj.Position = UDim2.fromOffset(p.x + math.sin(p.age * 1.8 + p.sway) * p.swayAmp, p.y)
                obj.Rotation = blood and (math.deg(math.atan2(p.vy, p.vx)) - 90) or p.rot
                local fadeIn = math.clamp(1 - p.age / 0.4, 0, 1)
                local fadeOut = math.clamp((p.y - (areaH - 40)) / 40, 0, 1)
                obj[alphaProp] = 0.5 + 0.5 * math.max(fadeIn, fadeOut)
                if p.y > areaH + 20 or p.x > W + 30 then
                    obj:Destroy()
                    table.remove(particles, i)
                end
            end
        end))
    end

    --// Resize handles (top-left + bottom-right): small curved lines in the accent color.
    -- Dragging them scales the whole window (everything shrinks / grows together).
    local resizable = cfg.Resizable ~= false
    if resizable then
        local function Handle(corner)
            local tl = corner == "TL"
            local anchor = tl and Vector2.new(0, 0) or Vector2.new(1, 1)
            local Clip = Create("Frame", {
                Parent = Main, AnchorPoint = anchor, Position = tl and UDim2.fromOffset(5, 5) or UDim2.new(1, -5, 1, -5),
                Size = UDim2.fromOffset(13, 13), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 55,
            })
            local Arc = Create("Frame", {
                Parent = Clip, AnchorPoint = anchor, Position = tl and UDim2.fromScale(0, 0) or UDim2.fromScale(1, 1),
                Size = UDim2.fromOffset(26, 26), BackgroundTransparency = 1, ZIndex = 55, Corner(9),
            })
            local ArcStroke = Create("UIStroke", {
                Parent = Arc, Color = Theme.Accent, Thickness = 2, Transparency = 0.55,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            })
            local Hit = Create("TextButton", {
                Parent = Main, AnchorPoint = anchor, Position = tl and UDim2.fromOffset(0, 0) or UDim2.fromScale(1, 1),
                Size = UDim2.fromOffset(22, 22), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 56,
            })
            interactive[#interactive + 1] = Hit -- dragging here resizes, it doesn't move the window
            return Hit, ArcStroke
        end

        local resizing, startDist, startScale, center, activeStroke
        local strokes = {}
        for _, corner in ipairs({ "TL", "BR" }) do
            local Hit, ArcStroke = Handle(corner)
            strokes[#strokes + 1] = ArcStroke
            Hit.MouseEnter:Connect(function() Tween(ArcStroke, { Transparency = 0.1 }, 0.15) end)
            Hit.MouseLeave:Connect(function()
                if activeStroke ~= ArcStroke then Tween(ArcStroke, { Transparency = 0.55 }, 0.2) end
            end)
            Hit.InputBegan:Connect(function(input)
                if not IsDown(input) or not Window.Visible then return end
                center = Main.AbsolutePosition + Main.AbsoluteSize / 2
                local pos = Vector2.new(input.Position.X, input.Position.Y)
                startDist = math.max((pos - center).Magnitude, 1)
                startScale = Scale.Scale
                resizing, activeStroke = true, ArcStroke
                Tween(ArcStroke, { Transparency = 0 }, 0.1)
            end)
        end
        Window:_connect(UserInputService.InputChanged:Connect(function(input)
            if not resizing or not IsMove(input) then return end
            local pos = Vector2.new(input.Position.X, input.Position.Y)
            local new = ClampScale(startScale * (pos - center).Magnitude / startDist)
            baseScale = new
            userScale = new / defaultFit
            Scale.Scale = new
        end))
        Window:_connect(UserInputService.InputEnded:Connect(function(input)
            if resizing and IsDown(input) then
                resizing = false
                if activeStroke then Tween(activeStroke, { Transparency = 0.55 }, 0.25) end
                activeStroke = nil
            end
        end))
    end

    -- Inner border (drawn on top, inside the canvas so it isn't clipped)
    Create("Frame", {
        Parent = Main, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, -2, 1, -2), BackgroundTransparency = 1, ZIndex = 50, Corner(9), Stroke(),
    })

    --==============================================================--
    --                         KEY SYSTEM UI                        --
    --==============================================================--
    -- Like WindUI: shown when the window has a KeySystem table with a Key list and/or at least
    -- one API service. Remove KeySystem (or set KeySys = false) to turn it off.
    local keyCfg = cfg.KeySystem
    local staticKeys = {}
    if type(keyCfg) == "table" then
        local k = keyCfg.Key
        if type(k) == "string" or type(k) == "number" then k = { k } end
        if type(k) == "table" then
            for _, v in ipairs(k) do table.insert(staticKeys, tostring(v)) end
        end
    end
    local keyEnabled = cfg.KeySys ~= false and type(keyCfg) == "table"
        and (#staticKeys > 0 or (type(keyCfg.API) == "table" and #keyCfg.API > 0))

    local function ShowKeySystem()
        local apis = {}
        for _, entry in ipairs(type(keyCfg.API) == "table" and keyCfg.API or {}) do
            local t = tostring(entry.Type or "")
            local def = Soda.Services[t] or Soda.Services[t:lower()]
            if def then
                table.insert(apis, { Def = def, Entry = entry })
            else
                warn('[Soda] Key system: unknown service Type "' .. t .. '"')
            end
        end
        if #apis == 0 and #staticKeys == 0 then return end

        local ErrColor = rgb(240, 95, 95)
        Window._keyGate = true

        -- blur the hub (Roblox can't blur UI, so: hide it and stack faint, slightly shifted copies of it)
        local BlurHolder = Create("Frame", {
            Parent = Main, Position = UDim2.fromOffset(0, TOP + 1), Size = UDim2.new(1, 0, 1, -(TOP + 1)),
            BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 64,
        })
        local sources = {}
        for _, c in ipairs(Main:GetChildren()) do
            if c:IsA("GuiObject") and c ~= Topbar and c ~= BlurHolder and c.Visible and c.ZIndex < 40
                and (c.Position.Y.Scale > 0 or c.Position.Y.Offset > TOP) then
                table.insert(sources, c)
            end
        end
        local blurLayers = {}
        local samples = { { 0, 0 }, { 3, 0 }, { -3, 0 }, { 0, 3 }, { 0, -3 }, { 2, 2 }, { -2, -2 }, { 2, -2 }, { -2, 2 } }
        for i, s in ipairs(samples) do
            -- 1 - 1/i makes every copy count equally in the final mix
            local Layer = Create("CanvasGroup", {
                Parent = BlurHolder, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
                GroupTransparency = 1 - 1 / i,
            })
            for _, src in ipairs(sources) do
                local copy = src:Clone()
                copy.Position = src.Position + UDim2.fromOffset(s[1], s[2] - (TOP + 1))
                copy.Parent = Layer
            end
            blurLayers[i] = Layer
        end
        for _, src in ipairs(sources) do src.Visible = false end

        -- darken on top of the blur
        local Dim = Create("TextButton", {
            Parent = Main, Position = UDim2.fromOffset(0, TOP + 1), Size = UDim2.new(1, 0, 1, -(TOP + 1)),
            BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, AutoButtonColor = false,
            Text = "", ZIndex = 65,
        })
        table.insert(interactive, Dim)
        Tween(Dim, { BackgroundTransparency = 0.35 }, 0.35)

        -- layout: optional thumbnail on the left, key content on the right
        local thumb = type(keyCfg.Thumbnail) == "table" and keyCfg.Thumbnail or nil
        local cx = thumb and 180 or 0
        local CW = 410
        local multi = #apis > 1
        local shift = multi and 38 or 0
        local PW, PH = cx + CW, 244 + shift
        local hasCopy = #apis > 0 or (type(keyCfg.URL) == "string" and keyCfg.URL ~= "")

        local Panel = Create("CanvasGroup", {
            Parent = Dim, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -(TOP + 1) / 2),
            Size = UDim2.fromOffset(PW, PH), BackgroundColor3 = Theme.Card, GroupTransparency = 1, Corner(12),
        })
        local PanelScale = Create("UIScale", { Parent = Panel, Scale = 0.92 })
        local panelHome = Panel.Position
        Create("Frame", {
            Parent = Panel, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.new(1, -2, 1, -2), BackgroundTransparency = 1, ZIndex = 10, Corner(11), Stroke(),
        })

        if thumb then
            local Thumb = Create("ImageLabel", {
                Parent = Panel, Size = UDim2.new(0, cx, 1, 0), BackgroundColor3 = Theme.Inner,
                BorderSizePixel = 0, ScaleType = Enum.ScaleType.Crop,
            })
            if thumb.Image and thumb.Image ~= "" and thumb.Image ~= "rbxassetid://" then
                ApplyIcon(Thumb, thumb.Image, 256)
            end
            if thumb.Title and thumb.Title ~= "" then
                Create("Frame", {
                    Parent = Thumb, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
                    Size = UDim2.new(1, 0, 0, 70), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0,
                    Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.2) }),
                })
                Label({
                    Parent = Thumb, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -12),
                    Size = UDim2.new(1, -28, 0, 20), Text = thumb.Title, Font = Enum.Font.GothamBold,
                    TextSize = 14, TextColor3 = Color3.new(1, 1, 1), TextTruncate = Enum.TextTruncate.AtEnd,
                })
            end
            Create("Frame", {
                Parent = Panel, Position = UDim2.fromOffset(cx, 0), Size = UDim2.new(0, 1, 1, 0),
                BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0,
            })
        end

        -- header
        local IconBox = Create("Frame", {
            Parent = Panel, Position = UDim2.fromOffset(cx + 20, 20), Size = UDim2.fromOffset(38, 38),
            BackgroundColor3 = Theme.Box, Corner(10), Stroke(),
        })
        local LockImg = Create("ImageLabel", {
            Parent = IconBox, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1, ImageColor3 = Theme.Accent,
        })
        ApplyIcon(LockImg, "key-round")
        Label({
            Parent = Panel, Position = UDim2.fromOffset(cx + 70, 20), Size = UDim2.fromOffset(CW - 90, 20),
            Text = keyCfg.Title or "Key System", Font = Enum.Font.GothamBold, TextSize = 16,
        })
        local names = {}
        for _, a in ipairs(apis) do table.insert(names, a.Entry.Title or a.Def.Name or "Service") end
        Label({
            Parent = Panel, Position = UDim2.fromOffset(cx + 70, 41), Size = UDim2.fromOffset(CW - 90, 16),
            Text = #names > 0 and table.concat(names, " · ") or TitleText, TextSize = 12, TextColor3 = Theme.SubText,
            TextTruncate = Enum.TextTruncate.AtEnd,
        })
        Label({
            Parent = Panel, Position = UDim2.fromOffset(cx + 20, 72), Size = UDim2.fromOffset(CW - 40, 30),
            Text = keyCfg.Note or "Enter your key to continue.", TextSize = 12, TextColor3 = Theme.SubText,
            TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
        })

        local StatusLbl
        local function SetStatus(text, color)
            StatusLbl.Text = text or ""
            StatusLbl.TextColor3 = color or Theme.SubText
        end

        -- service picker (only with more than one API)
        local selected = 1
        local pills = {}
        if multi then
            local Row = Create("Frame", {
                Parent = Panel, Position = UDim2.fromOffset(cx + 20, 108), Size = UDim2.fromOffset(CW - 40, 28),
                BackgroundTransparency = 1,
                Create("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                }),
            })
            for i, a in ipairs(apis) do
                local P = Create("TextButton", {
                    Parent = Row, LayoutOrder = i, Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Theme.Inner, AutoButtonColor = false, Text = "", Corner(8), Padding(0, 10, 0, 8),
                    Create("UIListLayout", {
                        FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center,
                        Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
                    }),
                })
                local st = Stroke()
                st.Parent = P
                local pillIcon = a.Entry.Icon or a.Def.Icon -- optional per-entry Icon overrides the service icon
                if pillIcon and pillIcon ~= "" and pillIcon ~= "rbxassetid://" then
                    local img = Create("ImageLabel", {
                        Parent = P, LayoutOrder = 1, Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1,
                        ImageColor3 = IsLucide(pillIcon) and Theme.Accent or Color3.new(1, 1, 1),
                    })
                    ApplyIcon(img, pillIcon)
                end
                Label({
                    Parent = P, LayoutOrder = 2, Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X,
                    Text = a.Entry.Title or a.Def.Name or "Service", Font = Enum.Font.GothamMedium, TextSize = 12,
                })
                pills[i] = st
            end
        end

        -- key input
        local InputBox = Create("Frame", {
            Parent = Panel, Position = UDim2.fromOffset(cx + 20, 112 + shift), Size = UDim2.fromOffset(CW - 40, 40),
            BackgroundColor3 = Theme.Inner, ClipsDescendants = true, Corner(8),
        })
        local InputStroke = Stroke()
        InputStroke.Parent = InputBox
        local KeyImg = Create("ImageLabel", {
            Parent = InputBox, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0),
            Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, ImageColor3 = Theme.SubText,
        })
        ApplyIcon(KeyImg, "key")
        local TB = Create("TextBox", {
            Parent = InputBox, Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -48, 1, 0),
            BackgroundTransparency = 1, Text = "", PlaceholderText = keyCfg.Placeholder or "Enter your key...",
            PlaceholderColor3 = Theme.SubText, ClearTextOnFocus = false, Font = Enum.Font.GothamMedium,
            TextSize = 13, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left,
        })
        StatusLbl = Label({
            Parent = Panel, Position = UDim2.fromOffset(cx + 20, 160 + shift), Size = UDim2.fromOffset(CW - 40, 16),
            Text = "", TextSize = 12, TextColor3 = Theme.SubText, TextTruncate = Enum.TextTruncate.AtEnd,
        })

        -- buttons (Copy Link only when there's a service or a URL to copy)
        local bw = hasCopy and math.floor((CW - 50) / 2) or (CW - 40)
        local function KeyButton(text, x, primary)
            local b = Create("TextButton", {
                Parent = Panel, Position = UDim2.fromOffset(x, PH - 56), Size = UDim2.fromOffset(bw, 36),
                BackgroundColor3 = primary and Theme.Accent or Theme.Inner, AutoButtonColor = false,
                Text = text, Font = Enum.Font.GothamBold, TextSize = 13,
                TextColor3 = primary and Theme.OnAccent or Theme.Text, Corner(8),
            })
            if not primary then
                local st = Stroke()
                st.Parent = b
            end
            local sc = Create("UIScale", { Parent = b })
            b.MouseButton1Down:Connect(function() Tween(sc, { Scale = 0.95 }, 0.1) end)
            b.MouseButton1Up:Connect(function() Tween(sc, { Scale = 1 }, 0.25, Enum.EasingStyle.Back) end)
            b.MouseLeave:Connect(function() Tween(sc, { Scale = 1 }, 0.15) end)
            return b
        end
        local CopyBtn  = hasCopy and KeyButton("Copy Link", cx + 20, false) or nil
        local EnterBtn = KeyButton("Enter", hasCopy and (cx + 30 + bw) or (cx + 20), true)

        -- services are created on demand (some, like Platoboost, talk to their server first)
        local instances, loading = {}, {}
        local function GetService(i)
            if not apis[i] then return nil end
            if instances[i] then return instances[i] end
            if loading[i] then
                repeat task.wait() until not loading[i]
                return instances[i]
            end
            loading[i] = true
            local a = apis[i]
            local argNames = a.Def.Args or {}
            local args = {}
            for n, name in ipairs(argNames) do args[n] = a.Entry[name] end
            local ok, svc = Try(a.Def.New, table.unpack(args, 1, #argNames))
            loading[i] = false
            if ok and type(svc) == "table" then
                instances[i] = svc
                return svc
            end
            SetStatus("Couldn't load " .. tostring(a.Def.Name) .. ": " .. tostring(svc), ErrColor)
            return nil
        end

        local function Shake()
            SafeSpawn(function()
                for _, x in ipairs({ -10, 10, -6, 6, -2, 0 }) do
                    Tween(Panel, { Position = panelHome + UDim2.fromOffset(x, 0) }, 0.05)
                    task.wait(0.05)
                end
            end)
        end

        local function SelectService(i)
            selected = i
            for n, st in pairs(pills) do
                Tween(st, { Color = n == i and Theme.Accent or Theme.Stroke })
            end
            SafeSpawn(GetService, i)
        end
        for i, st in pairs(pills) do
            st.Parent.MouseButton1Click:Connect(function() SelectService(i) end)
        end
        if #apis > 0 then SelectService(1) end

        local busy, unlocked = false, false
        local function Unlock(key, msg, expires)
            unlocked = true
            KeyPassed = true
            KeyExpiry = NormalizeExpiry(expires)
            if Window._refreshKeyLabel then Window:_refreshKeyLabel() end
            if keyCfg.SaveKey and writefile then pcall(writefile, FilePath("key.txt"), key) end
            SetStatus((msg and msg ~= "") and msg or "Key is valid!", Theme.Accent)
            Tween(InputStroke, { Color = Theme.Accent })
            task.wait(0.6)
            Window._keyGate = false
            local i = table.find(interactive, Dim)
            if i then table.remove(interactive, i) end
            Tween(Panel, { GroupTransparency = 1 }, 0.3)
            Tween(PanelScale, { Scale = 0.92 }, 0.3)
            Tween(Dim, { BackgroundTransparency = 1 }, 0.35)
            -- bring the real hub back underneath and fade the blurred copies away
            for _, src in ipairs(sources) do src.Visible = true end
            for _, layer in ipairs(blurLayers) do Tween(layer, { GroupTransparency = 1 }, 0.35) end
            SafeDelay(0.4, function()
                Dim:Destroy()
                BlurHolder:Destroy()
            end)
            Soda:Notify({ Title = "Access Granted", Content = "Enjoy the scripts!", Duration = 3, Icon = "check" })
        end

        local function Fail(msg)
            SetStatus(msg, ErrColor)
            Tween(InputStroke, { Color = ErrColor })
            Shake()
        end

        local function Submit()
            if busy or unlocked then return end
            local key = (TB.Text:gsub("^%s+", ""):gsub("%s+$", ""))
            if key == "" then
                Fail("Please enter a key.")
                return
            end
            -- plain keys from KeySystem.Key
            if table.find(staticKeys, key) then
                Unlock(key, "Key is valid!")
                return
            end
            if #apis == 0 then
                Fail("Key is invalid!")
                return
            end
            busy = true
            EnterBtn.Text = "Checking..."
            SetStatus("Checking your key...", Theme.SubText)
            local svc = GetService(selected)
            local ok, valid, msg, expires = false, false, nil, nil
            if svc then ok, valid, msg, expires = Try(svc.Verify, key) end
            busy = false
            EnterBtn.Text = "Enter"
            if not svc then Shake() return end
            if ok and valid then
                Unlock(key, msg, expires)
            else
                Fail(ok and tostring(msg or "Key is invalid.") or tostring(valid))
            end
        end

        if CopyBtn then
            CopyBtn.MouseButton1Click:Connect(function()
                SafeSpawn(function()
                    local ok, r1, r2
                    if #apis > 0 then
                        local svc = GetService(selected)
                        if not svc then return end
                        ok, r1, r2 = Try(svc.Copy)
                    else
                        ok, r1 = pcall(SetClipboard, keyCfg.URL)
                        if ok and r1 == false then r2 = "Your executor can't copy to the clipboard." end
                    end
                    if not ok then
                        SetStatus("Copy failed: " .. tostring(r1), ErrColor)
                    elseif r1 == false then
                        SetStatus(tostring(r2 or "Copy failed."), ErrColor)
                    else
                        SetStatus("Link copied to your clipboard!", Theme.Accent)
                        Soda:Notify({ Title = "Link Copied", Content = "Paste it in your browser to get a key.", Duration = 3, Icon = "link" })
                    end
                end)
            end)
        end
        EnterBtn.MouseButton1Click:Connect(function() SafeSpawn(Submit) end)
        TB.Focused:Connect(function() Tween(InputStroke, { Color = Theme.Accent }) end)
        TB.FocusLost:Connect(function(enterPressed)
            Tween(InputStroke, { Color = Theme.Stroke })
            if enterPressed then SafeSpawn(Submit) end
        end)

        Tween(Panel, { GroupTransparency = 0 }, 0.3)
        Tween(PanelScale, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)

        -- saved key (SaveKey = true): fill it in and check it automatically
        if keyCfg.SaveKey and isfile and readfile then
            local ok, saved = pcall(function()
                local p = FilePath("key.txt")
                return isfile(p) and readfile(p) or nil
            end)
            if ok and saved and saved ~= "" then
                TB.Text = saved
                SafeSpawn(Submit)
            end
        end
    end

    --==============================================================--
    --                            DIALOG                            --
    --==============================================================--
    -- Window:Dialog({ Icon, Title, Content, Buttons = { { Title, Callback, Variant }, ... } })
    -- Opens right away. Returns Dialog with :Show() and :Close().
    -- Every button runs its Callback and then closes the dialog.
    -- Variant: "Primary" (accent) / "Secondary" (outlined). Default: last button Primary, others Secondary.
    function Window:Dialog(o)
        o = Opt(o)
        local title   = o.Title or "Dialog"
        local content = o.Content or o.Desc
        local icon    = o.Icon
        local hasIcon = icon ~= nil and icon ~= ""
        local buttons = o.Buttons or {}

        local DW = 380
        local textW = DW - 40
        local tx = hasIcon and 34 or 0
        local titleH = TextService:GetTextSize(title, 16, Enum.Font.GothamBold, Vector2.new(textW - tx - 36, 1000)).Y
        local headH = math.max(titleH, hasIcon and 24 or 0)
        local contentH = content and TextService:GetTextSize(content, 13, Enum.Font.Gotham, Vector2.new(textW, 1000)).Y or 0
        local contentY = 22 + headH + 12
        local buttonsY = contentY + (content and contentH + 20 or 4)
        local DH = buttonsY + (#buttons > 0 and 34 + 20 or 0)

        local Overlay = Create("TextButton", {
            Parent = Main, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 1, AutoButtonColor = false, Text = "", ZIndex = 70, Visible = false,
        })
        local Panel = Create("CanvasGroup", {
            Parent = Overlay, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(DW, DH), BackgroundColor3 = Theme.Card, GroupTransparency = 1, Corner(12),
        })
        local PanelScale = Create("UIScale", { Parent = Panel, Scale = 0.9 })
        Create("Frame", {
            Parent = Panel, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.new(1, -2, 1, -2), BackgroundTransparency = 1, ZIndex = 10, Corner(11), Stroke(),
        })

        -- header: icon + title, close button top right
        if hasIcon then
            local Img = Create("ImageLabel", {
                Parent = Panel, Position = UDim2.fromOffset(20, 22 + (headH - 24) / 2), Size = UDim2.fromOffset(24, 24),
                BackgroundTransparency = 1, ImageColor3 = IsLucide(icon) and Theme.Accent or Color3.new(1, 1, 1),
            })
            ApplyIcon(Img, icon)
        end
        Label({
            Parent = Panel, Position = UDim2.fromOffset(20 + tx, 22 + (headH - titleH) / 2),
            Size = UDim2.fromOffset(textW - tx - 36, titleH), Text = title, Font = Enum.Font.GothamBold,
            TextSize = 16, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top,
        })
        local CloseX = Create("TextButton", {
            Parent = Panel, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 16),
            Size = UDim2.fromOffset(28, 28), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1,
            AutoButtonColor = false, Text = "×", Font = Enum.Font.GothamMedium, TextSize = 20,
            TextColor3 = Theme.SubText, Corner(8),
        })
        CloseX.MouseEnter:Connect(function() Tween(CloseX, { TextColor3 = Theme.Text, BackgroundTransparency = 0.93 }) end)
        CloseX.MouseLeave:Connect(function() Tween(CloseX, { TextColor3 = Theme.SubText, BackgroundTransparency = 1 }) end)

        if content then
            Label({
                Parent = Panel, Position = UDim2.fromOffset(20, contentY), Size = UDim2.fromOffset(textW, contentH),
                Text = content, TextSize = 13, TextColor3 = Theme.SubText, TextWrapped = true,
                TextYAlignment = Enum.TextYAlignment.Top,
            })
        end

        local Dialog = { Instance = Overlay, Opened = false }
        local token = 0

        function Dialog:Show()
            if self.Opened or not Overlay.Parent then return self end
            self.Opened = true
            token += 1
            if not table.find(interactive, Overlay) then table.insert(interactive, Overlay) end
            Overlay.Visible = true
            Panel.GroupTransparency, PanelScale.Scale = 1, 0.9
            Tween(Overlay, { BackgroundTransparency = 0.45 }, 0.2)
            Tween(Panel, { GroupTransparency = 0 }, 0.25)
            Tween(PanelScale, { Scale = 1 }, 0.35, Enum.EasingStyle.Back)
            return self
        end

        function Dialog:Close()
            if not self.Opened then return self end
            self.Opened = false
            token += 1
            local t = token
            local i = table.find(interactive, Overlay)
            if i then table.remove(interactive, i) end
            Tween(Overlay, { BackgroundTransparency = 1 }, 0.2)
            Tween(Panel, { GroupTransparency = 1 }, 0.2)
            Tween(PanelScale, { Scale = 0.9 }, 0.2)
            SafeDelay(0.2, function()
                if token == t and Overlay.Parent then Overlay.Visible = false end
            end)
            return self
        end

        CloseX.MouseButton1Click:Connect(function() Dialog:Close() end)

        -- buttons, right-aligned at the bottom
        if #buttons > 0 then
            local Row = Create("Frame", {
                Parent = Panel, Position = UDim2.fromOffset(20, buttonsY), Size = UDim2.fromOffset(textW, 34),
                BackgroundTransparency = 1,
                Create("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right,
                    Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
                }),
            })
            for i, b in ipairs(buttons) do
                local variant = b.Variant or (i == #buttons and "Primary" or "Secondary")
                local primary = variant == "Primary"
                local Btn = Create("TextButton", {
                    Parent = Row, LayoutOrder = i, Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = primary and Theme.Accent or Theme.Inner, AutoButtonColor = false,
                    Text = b.Title or "Button", Font = Enum.Font.GothamBold, TextSize = 13,
                    TextColor3 = primary and Theme.OnAccent or Theme.Text, Corner(8), Padding(0, 18, 0, 18),
                    Create("UISizeConstraint", { MinSize = Vector2.new(84, 34) }),
                })
                local st
                if not primary then
                    st = Stroke()
                    st.Parent = Btn
                end
                local sc = Create("UIScale", { Parent = Btn })
                Btn.MouseEnter:Connect(function() if st then Tween(st, { Color = Theme.StrokeHover }) end end)
                Btn.MouseLeave:Connect(function()
                    if st then Tween(st, { Color = Theme.Stroke }) end
                    Tween(sc, { Scale = 1 }, 0.15)
                end)
                Btn.MouseButton1Down:Connect(function() Tween(sc, { Scale = 0.94 }, 0.1) end)
                Btn.MouseButton1Up:Connect(function() Tween(sc, { Scale = 1 }, 0.25, Enum.EasingStyle.Back) end)
                Btn.MouseButton1Click:Connect(function()
                    if not Dialog.Opened then return end
                    Dialog:Close()
                    if b.Callback then SafeCall(b.Callback) end
                end)
            end
        end

        Dialog:Show()
        return Dialog
    end

    --==============================================================--
    --                     COLOR PICKER DIALOG                      --
    --==============================================================--
    function Window:_openColorPicker(opts)
        if self._picker then return end
        local h, s, v = opts.Color:ToHSV()
        local a = opts.Alpha or 0
        local hasAlpha = opts.HasAlpha
        local PW = 420
        local buttonsY = hasAlpha and 258 or 236
        local PH = buttonsY + 32 + 18
        local dialogConns = {}

        local Overlay = Create("TextButton", {
            Parent = Main, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 1, AutoButtonColor = false, Text = "", ZIndex = 60,
        })
        self._picker = Overlay
        table.insert(interactive, Overlay)

        local Panel = Create("CanvasGroup", {
            Parent = Overlay, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(PW, PH), BackgroundColor3 = Theme.Card, GroupTransparency = 1, Corner(12),
        })
        local PanelScale = Create("UIScale", { Parent = Panel, Scale = 0.92 })
        Create("Frame", {
            Parent = Panel, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.new(1, -2, 1, -2), BackgroundTransparency = 1, ZIndex = 10, Corner(11), Stroke(),
        })
        Label({
            Parent = Panel, Position = UDim2.fromOffset(18, 14), Size = UDim2.new(1, -36, 0, 22),
            Text = opts.Title, Font = Enum.Font.GothamBold, TextSize = 15, TextTruncate = Enum.TextTruncate.AtEnd,
        })

        -- saturation / value square
        local SV = Create("Frame", {
            Parent = Panel, Position = UDim2.fromOffset(18, 48), Size = UDim2.fromOffset(220, 150),
            BackgroundColor3 = Color3.fromHSV(h, 1, 1), Corner(8),
        })
        Create("Frame", {
            Parent = SV, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Corner(8),
            Create("UIGradient", { Transparency = NumberSequence.new(0, 1) }),
        })
        Create("Frame", {
            Parent = SV, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), Corner(8),
            Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }),
        })
        local SVCursor = Create("Frame", {
            Parent = SV, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(12, 12),
            BackgroundTransparency = 1, Corner(999),
            Create("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }),
        })

        -- hue bar
        local hueKeys = {}
        for i = 0, 6 do hueKeys[#hueKeys + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)) end
        local Hue = Create("Frame", {
            Parent = Panel, Position = UDim2.fromOffset(18, 208), Size = UDim2.fromOffset(220, 12),
            BackgroundColor3 = Color3.new(1, 1, 1), Corner(6),
            Create("UIGradient", { Color = ColorSequence.new(hueKeys) }),
        })
        local HueCursor = Create("Frame", {
            Parent = Hue, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(6, 18),
            BackgroundColor3 = Color3.new(1, 1, 1), Corner(3),
            Create("UIStroke", { Color = rgb(30, 30, 30), Thickness = 1 }),
        })

        -- transparency bar (only when the colorpicker has Transparency)
        local Alpha, AlphaFill, AlphaCursor
        if hasAlpha then
            Alpha = Create("Frame", {
                Parent = Panel, Position = UDim2.fromOffset(18, 230), Size = UDim2.fromOffset(220, 12),
                BackgroundColor3 = Theme.Box, Corner(6),
            })
            AlphaFill = Create("Frame", {
                Parent = Alpha, Size = UDim2.fromScale(1, 1), Corner(6),
                Create("UIGradient", { Transparency = NumberSequence.new(0, 1) }),
            })
            AlphaCursor = Create("Frame", {
                Parent = Alpha, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(6, 18),
                BackgroundColor3 = Color3.new(1, 1, 1), Corner(3),
                Create("UIStroke", { Color = rgb(30, 30, 30), Thickness = 1 }),
            })
        end

        -- right column: preview, hex, rgb
        local RX, RW = 254, PW - 254 - 18
        Label({
            Parent = Panel, Position = UDim2.fromOffset(RX, 48), Size = UDim2.fromOffset(RW, 14),
            Text = "Old / New", TextSize = 11, TextColor3 = Theme.SubText,
        })
        local Preview = Create("Frame", {
            Parent = Panel, Position = UDim2.fromOffset(RX, 64), Size = UDim2.fromOffset(RW, 30),
            BackgroundTransparency = 1, ClipsDescendants = true, Corner(6),
        })
        Create("Frame", {
            Parent = Preview, Size = UDim2.fromScale(0.5, 1), BackgroundColor3 = opts.Color,
            BackgroundTransparency = opts.Alpha or 0, BorderSizePixel = 0,
        })
        local NewSwatch = Create("Frame", {
            Parent = Preview, Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(0.5, 1),
            BackgroundColor3 = opts.Color, BorderSizePixel = 0,
        })
        Create("Frame", {
            Parent = Panel, Position = UDim2.fromOffset(RX, 64), Size = UDim2.fromOffset(RW, 30),
            BackgroundTransparency = 1, Corner(6), Stroke(),
        })

        local function Box(x, y, w, text)
            local b = Create("TextBox", {
                Parent = Panel, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 30),
                BackgroundColor3 = Theme.Inner, Text = text, PlaceholderText = text, ClearTextOnFocus = false,
                Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = Theme.Text,
                PlaceholderColor3 = Theme.SubText, Corner(6),
            })
            local st = Stroke()
            st.Parent = b
            b.Focused:Connect(function() Tween(st, { Color = Theme.Accent }) end)
            b.FocusLost:Connect(function() Tween(st, { Color = Theme.Stroke }) end)
            return b
        end
        Label({
            Parent = Panel, Position = UDim2.fromOffset(RX, 104), Size = UDim2.fromOffset(RW, 14),
            Text = "Hex", TextSize = 11, TextColor3 = Theme.SubText,
        })
        local HexBox = Box(RX, 120, RW, "#FFFFFF")
        Label({
            Parent = Panel, Position = UDim2.fromOffset(RX, 158), Size = UDim2.fromOffset(RW, 14),
            Text = "RGB", TextSize = 11, TextColor3 = Theme.SubText,
        })
        local bw = math.floor((RW - 12) / 3)
        local RBox = Box(RX, 174, bw, "R")
        local GBox = Box(RX + bw + 6, 174, bw, "G")
        local BBox = Box(RX + (bw + 6) * 2, 174, bw, "B")

        local function Update(skipText)
            local c = Color3.fromHSV(h, s, v)
            SV.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
            SVCursor.Position = UDim2.fromScale(s, 1 - v)
            HueCursor.Position = UDim2.fromScale(h, 0.5)
            if hasAlpha then
                AlphaFill.BackgroundColor3 = c
                AlphaCursor.Position = UDim2.fromScale(a, 0.5)
            end
            NewSwatch.BackgroundColor3 = c
            NewSwatch.BackgroundTransparency = a
            if not skipText then
                HexBox.Text = "#" .. c:ToHex():upper()
                RBox.Text = tostring(math.floor(c.R * 255 + 0.5))
                GBox.Text = tostring(math.floor(c.G * 255 + 0.5))
                BBox.Text = tostring(math.floor(c.B * 255 + 0.5))
            end
        end

        local function FromColor(c)
            h, s, v = c:ToHSV()
            Update()
        end
        HexBox.FocusLost:Connect(function()
            local hex = HexBox.Text:gsub("#", "")
            local ok, c = pcall(Color3.fromHex, hex)
            if ok and #hex == 6 then FromColor(c) else Update() end
        end)
        for _, b in ipairs({ RBox, GBox, BBox }) do
            b.FocusLost:Connect(function()
                local r, g, bl = tonumber(RBox.Text), tonumber(GBox.Text), tonumber(BBox.Text)
                if r and g and bl then
                    FromColor(Color3.fromRGB(math.clamp(r, 0, 255), math.clamp(g, 0, 255), math.clamp(bl, 0, 255)))
                else
                    Update()
                end
            end)
        end

        -- dragging on the square / bars
        local dragFn
        local function Bind(frame, fn)
            local hit = Create("TextButton", {
                Parent = frame, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.new(1, 8, 1, 8), BackgroundTransparency = 1, Text = "", ZIndex = 5,
            })
            hit.InputBegan:Connect(function(input)
                if IsDown(input) then
                    dragFn = fn
                    fn(input.Position)
                end
            end)
        end
        local function Rel(frame, pos)
            local p, sz = frame.AbsolutePosition, frame.AbsoluteSize
            return math.clamp((pos.X - p.X) / sz.X, 0, 1), math.clamp((pos.Y - p.Y) / sz.Y, 0, 1)
        end
        Bind(SV, function(pos)
            local x, y = Rel(SV, pos)
            s, v = x, 1 - y
            Update()
        end)
        Bind(Hue, function(pos)
            h = Rel(Hue, pos)
            Update()
        end)
        if hasAlpha then
            Bind(Alpha, function(pos)
                a = Rel(Alpha, pos)
                Update()
            end)
        end
        table.insert(dialogConns, self:_connect(UserInputService.InputChanged:Connect(function(input)
            if dragFn and IsMove(input) then dragFn(input.Position) end
        end)))
        table.insert(dialogConns, self:_connect(UserInputService.InputEnded:Connect(function(input)
            if IsDown(input) then dragFn = nil end
        end)))

        -- buttons
        local function DialogButton(text, x, primary)
            local b = Create("TextButton", {
                Parent = Panel, Position = UDim2.fromOffset(x, buttonsY), Size = UDim2.fromOffset(90, 32),
                BackgroundColor3 = primary and Theme.Accent or Theme.Inner, AutoButtonColor = false,
                Text = text, Font = Enum.Font.GothamBold, TextSize = 13,
                TextColor3 = primary and Theme.OnAccent or Theme.Text, Corner(8),
            })
            if not primary then
                local st = Stroke()
                st.Parent = b
            end
            local sc = Create("UIScale", { Parent = b })
            b.MouseButton1Down:Connect(function() Tween(sc, { Scale = 0.94 }, 0.1) end)
            b.MouseButton1Up:Connect(function() Tween(sc, { Scale = 1 }, 0.25, Enum.EasingStyle.Back) end)
            b.MouseLeave:Connect(function() Tween(sc, { Scale = 1 }, 0.15) end)
            return b
        end
        local CancelBtn = DialogButton("Cancel", PW - 18 - 90 - 10 - 90, false)
        local ApplyBtn  = DialogButton("Apply", PW - 18 - 90, true)

        local function Close()
            for _, c in ipairs(dialogConns) do c:Disconnect() end
            local i = table.find(interactive, Overlay)
            if i then table.remove(interactive, i) end
            Tween(Overlay, { BackgroundTransparency = 1 }, 0.2)
            Tween(Panel, { GroupTransparency = 1 }, 0.2)
            Tween(PanelScale, { Scale = 0.92 }, 0.2)
            SafeDelay(0.2, function() Overlay:Destroy() end)
            self._picker = nil
        end
        CancelBtn.MouseButton1Click:Connect(Close)
        ApplyBtn.MouseButton1Click:Connect(function()
            Close()
            opts.OnApply(Color3.fromHSV(h, s, v), a)
        end)

        Update()
        Tween(Overlay, { BackgroundTransparency = 0.45 }, 0.2)
        Tween(Panel, { GroupTransparency = 0 }, 0.25)
        Tween(PanelScale, { Scale = 1 }, 0.35, Enum.EasingStyle.Back)
    end

    --==============================================================--
    --                            TABS                              --
    --==============================================================--
    function Window:SelectTab(tab)
        if self.Active == tab then return end
        local prev = self.Active
        self.Active = tab
        for _, t in ipairs(self.Tabs) do
            local on = t == tab
            Tween(t._btn, { BackgroundTransparency = on and 0 or 1 }, 0.25)
            Tween(t._lbl, {
                TextColor3 = on and Theme.OnAccent or Theme.SubText,
                Position = UDim2.fromOffset(t._x + (on and 4 or 0), 0),
            }, 0.25)
            if t._icon then Tween(t._icon, { ImageColor3 = on and Theme.OnAccent or Theme.SubText }, 0.25) end
        end
        if prev then prev._group.Visible = false end
        local g = tab._group
        g.Visible = true
        g.GroupTransparency = 1
        g.Position = UDim2.fromOffset(0, 16)
        Tween(g, { GroupTransparency = 0, Position = UDim2.fromOffset(0, 0) }, 0.35, Enum.EasingStyle.Quint)
    end

    function Window:Tab(o)
        o = Opt(o)
        local name = o.Title or o.Name or "Tab"
        tabOrder += 1

        local Btn = Create("TextButton", {
            Parent = Sidebar, Name = name, LayoutOrder = o.LayoutOrder or tabOrder,
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1, AutoButtonColor = false,
            Text = "", Corner(8), Padding(10, 10, 10, 0),
        })
        self:_interactive(Btn)
        local Icon
        if o.Icon then
            Icon = Create("ImageLabel", {
                Parent = Btn, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0),
                Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, ImageColor3 = Theme.SubText,
            })
            ApplyIcon(Icon, o.Icon)
        end
        local x = Icon and 40 or 14
        local Lbl = Label({
            Parent = Btn, Position = UDim2.fromOffset(x, 0), Size = UDim2.new(1, -x - 4, 0, 16),
            AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, Text = name,
            Font = Enum.Font.GothamMedium, TextColor3 = Theme.SubText,
        })

        local Group = Create("CanvasGroup", {
            Parent = Content, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false,
        })
        local Page = Create("ScrollingFrame", {
            Parent = Group, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.Y,
            CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Padding(26, 28, 26, 28),
            Create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
        })

        local Tab = setmetatable({
            Name = name, _btn = Btn, _lbl = Lbl, _icon = Icon, _x = x,
            _group = Group, _page = Page, _window = self, _count = 0,
        }, TabMethods)
        table.insert(self.Tabs, Tab)

        Btn.MouseButton1Click:Connect(function() self:SelectTab(Tab) end)
        Btn.MouseEnter:Connect(function()
            if self.Active ~= Tab then
                Tween(Btn, { BackgroundTransparency = 0.92 })
                Tween(Lbl, { TextColor3 = Theme.Text, Position = UDim2.fromOffset(x + 2, 0) })
            end
        end)
        Btn.MouseLeave:Connect(function()
            if self.Active ~= Tab then
                Tween(Btn, { BackgroundTransparency = 1 })
                Tween(Lbl, { TextColor3 = Theme.SubText, Position = UDim2.fromOffset(x, 0) })
            end
        end)

        -- the first tab you create opens by default (the built-in game / settings tabs don't count)
        if not self.Active and not o._builtin then self:SelectTab(Tab) end
        return Tab
    end

    --==============================================================--
    --                     USER LABEL (bottom left)                 --
    --==============================================================--
    local UserCard
    function Window:UserLabel()
        if UserCard then return UserCard end
        local h = 64
        Sidebar.Size = UDim2.new(0, SIDE, 1, -(TOP + 1) - h)

        UserCard = Create("Frame", {
            Parent = Main, Position = UDim2.new(0, 0, 1, -h), Size = UDim2.fromOffset(SIDE, h),
            BackgroundColor3 = Theme.Sidebar, BorderSizePixel = 0,
        })
        Create("Frame", {
            Parent = UserCard, Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 0, 1),
            BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0,
        })
        local Pfp = Create("ImageLabel", {
            Parent = UserCard, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.5, 0),
            Size = UDim2.fromOffset(34, 34), BackgroundColor3 = Theme.Box, Image = "", Corner(999),
            Create("UIStroke", { Color = Theme.Accent, Transparency = 0.5, Thickness = 1.5 }),
        })
        Label({
            Parent = UserCard, Position = UDim2.fromOffset(60, 14), Size = UDim2.new(1, -72, 0, 18),
            Text = LocalPlayer.DisplayName, Font = Enum.Font.GothamBold, TextSize = 13,
            TextTruncate = Enum.TextTruncate.AtEnd,
        })
        Label({
            Parent = UserCard, Position = UDim2.fromOffset(60, 32), Size = UDim2.new(1, -72, 0, 16),
            Text = "@" .. LocalPlayer.Name, TextSize = 11, TextColor3 = Theme.SubText,
            TextTruncate = Enum.TextTruncate.AtEnd,
        })
        -- key duration (only with the key system on and a service that reports the expiry)
        local KeyLbl = Label({
            Parent = UserCard, Position = UDim2.fromOffset(60, 48), Size = UDim2.new(1, -72, 0, 14),
            Text = "", TextSize = 11, Font = Enum.Font.GothamMedium, TextColor3 = Theme.Accent,
            TextTruncate = Enum.TextTruncate.AtEnd, Visible = false,
        })

        local function FormatLeft(sec)
            local d, h = math.floor(sec / 86400), math.floor(sec % 86400 / 3600)
            local m, s = math.floor(sec % 3600 / 60), math.floor(sec % 60)
            if d > 0 then return string.format("%dd %dh %dm", d, h, m) end
            if h > 0 then return string.format("%dh %dm %ds", h, m, s) end
            return string.format("%dm %ds", m, s)
        end

        local function UpdateKeyText()
            if KeyExpiry == -1 then
                KeyLbl.Text, KeyLbl.TextColor3 = "Key: Lifetime", Theme.Accent
            else
                local left = KeyExpiry - os.time()
                if left > 0 then
                    KeyLbl.Text, KeyLbl.TextColor3 = "Key: " .. FormatLeft(left) .. " left", Theme.Accent
                else
                    KeyLbl.Text, KeyLbl.TextColor3 = "Key: Expired", rgb(240, 95, 95)
                end
            end
        end

        function Window:_refreshKeyLabel()
            local show = keyEnabled and KeyExpiry ~= nil
            local ch = show and 78 or 64
            KeyLbl.Visible = show
            UserCard.Size = UDim2.fromOffset(SIDE, ch)
            UserCard.Position = UDim2.new(0, 0, 1, -ch)
            Sidebar.Size = UDim2.new(0, SIDE, 1, -(TOP + 1) - ch)
            if show then UpdateKeyText() end
        end
        self:_refreshKeyLabel()

        local tick = 0
        self:_connect(RunService.Heartbeat:Connect(function(dt)
            tick += dt
            if tick < 1 then return end
            tick = 0
            if KeyLbl.Visible then UpdateKeyText() end
        end))

        SafeSpawn(function()
            local ok, img = Try(Players.GetUserThumbnailAsync, Players, LocalPlayer.UserId,
                Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            if ok then Pfp.Image = img end
        end)
        return UserCard
    end

    --==============================================================--
    --                         GAME TAB                             --
    --==============================================================--
    -- Only created when the script uses Window:Game(...) (script hubs). Plain scripts don't get it.
    local GameTab, GameLabel
    local function EnsureGameTab()
        if GameTab then return GameTab end
        GameTab = Window:Tab({ Title = Window.GameName, Icon = "gamepad-2", LayoutOrder = 9000, _builtin = true })
        Window.GameTab = GameTab
        GameLabel = GameTab:Label({
            Title = "Game not supported yet! Might be soon",
            Color = Theme.Warning,
            Button = false,
        })
        -- if the exact name couldn't be fetched during the build, retry in the background
        if not GameNameCache then
            SafeSpawn(function()
                for _ = 1, 3 do
                    local name = GetGameName()
                    if GameNameCache then
                        if not Window._destroyed then
                            Window.GameName = name
                            GameTab.Name = name
                            GameTab._lbl.Text = name
                        end
                        return
                    end
                    task.wait(2)
                end
            end)
        end
        return GameTab
    end

    function Window:Game(o)
        o = o or {}
        EnsureGameTab()
        if MatchesId(o.PlaceId, game.PlaceId) then
            if not self.GameSupported then
                self.GameSupported = true
                GameLabel:Set("Game supported! enjoy the scripts")
                GameLabel:SetColor(Theme.Accent)
            end
            return GameTab
        end
        return Dummy
    end

    --==============================================================--
    --                 THEME / ACCENT / KEY FUNCTIONS               --
    --==============================================================--
    -- (No built-in Settings tab: make your own with these. See the docs: "Premade Settings Tab")

    -- rebuilds the hub with new settings (theme / accent), keeping everything else as it was
    function Window:_rebuild(changes)
        if self._switching then return end -- ignore extra clicks while this window fades out
        self._switching = true
        local o = {
            Theme = ThemeName, Accent = customAccent, Position = Main.Position,
            AnimatedLines = linesOn, LineStyle = lineStyle, ToggleKey = toggleKey,
            CirclePosition = self._circle and self._circle.Position,
            UserScale = userScale,
            ActiveTab = table.find(self.Tabs, self.Active),
        }
        for k, v in pairs(changes) do o[k] = v end
        Soda._override = o
        self:Hide()
        SafeDelay(0.3, function()
            self:Destroy()
            Soda:_Rebuild()
        end)
    end

    function Window:SetTheme(name)
        if not Themes[name] then
            warn('[Soda] Unknown theme "' .. tostring(name) .. '"')
            return
        end
        self:_rebuild({ Theme = name, Accent = false }) -- picking a theme resets the custom accent
    end
    function Window:GetTheme() return ThemeName end

    function Window:SetAccent(color)
        self:_rebuild({ Accent = color })
    end
    function Window:GetAccent() return Theme.Accent end

    function Window:SetToggleKey(key)
        if type(key) == "string" then key = Enum.KeyCode[key] end
        if typeof(key) == "EnumItem" then
            toggleKey = key
            if self._bindToggle then self:_bindToggle() end
        end
    end
    function Window:GetToggleKey() return toggleKey end

    function Window:GetLines() return linesOn end
    function Window:GetLineStyle() return lineStyle end

    -- window size: "80%", 80 or 0.8. 100% = normal size. Works with or without Resizable.
    function Window:SetSize(v)
        userScale = ParseSize(v)
        baseScale = ClampScale(defaultFit * userScale)
        if self.Visible then Tween(Scale, { Scale = baseScale }, 0.25, Enum.EasingStyle.Quint) end
    end
    function Window:GetSize() -- percent, e.g. 100
        return math.floor(userScale * 100 + 0.5)
    end

    --==============================================================--
    --                     SHOW / HIDE / CLOSE                      --
    --==============================================================--
    function Window:Notify(o) return Soda:Notify(o) end

    local visToken = 0
    local ready = false

    function Window:Show()
        if not self.Active and self.Tabs[1] then self:SelectTab(self.Tabs[1]) end
        visToken += 1
        self.Visible = true
        Main.Visible = true
        Scale.Scale = baseScale * 0.92
        Tween(Main, { GroupTransparency = 0 }, 0.35, Enum.EasingStyle.Quint)
        Tween(Scale, { Scale = baseScale }, 0.45, Enum.EasingStyle.Back)
        if GlassBlur then Tween(GlassBlur, { Size = 14 }, 0.35, Enum.EasingStyle.Quint) end
    end

    function Window:Hide()
        visToken += 1
        local token = visToken
        self.Visible = false
        Tween(Main, { GroupTransparency = 1 }, 0.25)
        Tween(Scale, { Scale = baseScale * 0.92 }, 0.25)
        if GlassBlur then Tween(GlassBlur, { Size = 0 }, 0.25) end
        SafeDelay(0.26, function()
            if visToken == token then Main.Visible = false end
        end)
    end

    function Window:Toggle()
        if self.Visible then self:Hide() else self:Show() end
    end

    function Window:Destroy()
        if self._destroyed then return end
        self._destroyed = true
        self.Destroyed = true
        for _, c in ipairs(conns) do c:Disconnect() end
        for _, tw in ipairs(loopTweens) do tw:Cancel() end
        pcall(ContextActionService.UnbindAction, ContextActionService, TOGGLE_ACTION)
        Gui:Destroy()
        if GlassBlur then GlassBlur:Destroy() end
        if Env.__SodaWindow == self then Env.__SodaWindow = nil end
    end
    Env.__SodaWindow = Window

    MinBtn.MouseButton1Click:Connect(function()
        Window:Hide()
        Soda:Notify({
            Title = "UI Hidden",
            Content = IsMobile and "Tap the circle button to open it again."
                or ("Press " .. toggleKey.Name .. " to open it again."),
            Duration = 3,
            Icon = "eye-off",
        })
    end)
    CloseBtn.MouseButton1Click:Connect(function()
        Window:Hide()
        SafeDelay(0.3, function() Window:Destroy() end)
    end)

    -- Toggle key is bound above Roblox's own keys (camera zoom on I/O etc.), so any key works
    -- and the game doesn't also react to it. Doesn't fire while typing in a text box.
    function Window:_bindToggle()
        pcall(ContextActionService.UnbindAction, ContextActionService, TOGGLE_ACTION)
        ContextActionService:BindActionAtPriority(TOGGLE_ACTION, function(_, state)
            if not ready or Window._binding or Window._destroyed then return Enum.ContextActionResult.Pass end
            if state == Enum.UserInputState.Begin then
                local ok, err = pcall(Window.Toggle, Window)
                if not ok then warn("[Soda] Toggle error: " .. tostring(err)) end
            end
            return Enum.ContextActionResult.Sink
        end, false, 3000, toggleKey)
    end
    Window:_bindToggle()

    --==============================================================--
    --                  MOBILE OPEN / HIDE BUTTON                   --
    --==============================================================--
    -- Floating circle with the logo + theme-colored outline. Tap = show / hide, drag = move it.
    if IsMobile then
        local SIZE = 52
        local Circle = Create("TextButton", {
            Parent = Gui, Name = "MobileToggle", AnchorPoint = Vector2.new(0.5, 0.5),
            Position = (override and override.CirclePosition) or UDim2.new(0, 50, 0.35, 0),
            Size = UDim2.fromOffset(SIZE, SIZE), BackgroundColor3 = Theme.Background,
            AutoButtonColor = false, Text = "", Visible = false, ZIndex = 100, Corner(999),
        })
        Window._circle = Circle
        local CircleStroke = Create("UIStroke", {
            Parent = Circle, Color = Theme.Accent, Thickness = 2, Transparency = 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
        local CircleScale = Create("UIScale", { Parent = Circle, Scale = 0 })
        local LogoHolder = Create("Frame", {
            Parent = Circle, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 1, ZIndex = 101,
        })
        for _, piece in ipairs({ LogoPieces(LogoHolder, 30) }) do piece.ZIndex = 101 end

        -- pop in once the hub has finished loading
        SafeSpawn(function()
            repeat task.wait() until ready or Window._destroyed
            if Window._destroyed then return end
            Circle.Visible = true
            Tween(CircleScale, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
            Tween(CircleStroke, { Transparency = 0 }, 0.3)
        end)

        local dragInput, dragStart, startPos, moved
        Circle.InputBegan:Connect(function(input)
            if not IsDown(input) then return end
            dragInput, dragStart, startPos, moved = input, input.Position, Circle.Position, false
            Tween(CircleScale, { Scale = 0.9 }, 0.1)
        end)
        Window:_connect(UserInputService.InputChanged:Connect(function(input)
            if not dragInput or not IsMove(input) then return end
            local d = input.Position - dragStart
            if d.Magnitude > 8 then moved = true end
            if moved then
                Circle.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end))
        Window:_connect(UserInputService.InputEnded:Connect(function(input)
            if not dragInput or not IsDown(input) then return end
            dragInput = nil
            Tween(CircleScale, { Scale = 1 }, 0.25, Enum.EasingStyle.Back)
            if moved then
                -- keep it on screen
                local screen = Gui.AbsoluteSize
                local p = Circle.AbsolutePosition + Circle.AbsoluteSize / 2
                local x = math.clamp(p.X, SIZE / 2 + 6, screen.X - SIZE / 2 - 6)
                local y = math.clamp(p.Y, SIZE / 2 + 6, screen.Y - SIZE / 2 - 6)
                Tween(Circle, { Position = UDim2.fromOffset(x, y) }, 0.2)
            elseif ready and not Window._destroyed then
                Window:Toggle()
            end
        end))
    end

    --==============================================================--
    --                            DRAG                              --
    --==============================================================--
    -- Drag from anywhere on the window except buttons / sliders / tabs.
    -- On touch, the content area is excluded so swiping still scrolls.
    local dragging, dragStart, startPos
    Window:_connect(UserInputService.InputBegan:Connect(function(input)
        if not IsDown(input) or not Window.Visible then return end
        local pos = Vector2.new(input.Position.X, input.Position.Y)
        if not IsPointIn(Main, pos, Gui) then return end
        if input.UserInputType == Enum.UserInputType.Touch and IsPointIn(Content, pos, Gui) then return end
        for _, obj in ipairs(interactive) do
            if obj.Parent and IsPointIn(obj, pos, Gui) then return end
        end
        dragging, dragStart, startPos = true, pos, Main.Position
    end))
    Window:_connect(UserInputService.InputChanged:Connect(function(input)
        if dragging and IsMove(input) then
            local d = Vector2.new(input.Position.X, input.Position.Y) - dragStart
            Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))
    Window:_connect(UserInputService.InputEnded:Connect(function(input)
        if IsDown(input) then dragging = false end
    end))

    --==============================================================--
    --                      STARTUP ANIMATION                       --
    --==============================================================--
    if override then
        -- theme switch: skip the intro, reopen on the tab that was open
        -- (deferred: your tabs are re-added right after this window is built)
        Main.Position = override.Position
        SafeDefer(function()
            local tab = override.ActiveTab and Window.Tabs[override.ActiveTab]
            if tab then Window:SelectTab(tab) end
            Window:Show()
            ready = true
        end)
        return Window
    end

    local function FinishStartup()
        if ready or Window._destroyed then return end
        Window:Show()
        ready = true
        if keyEnabled and not KeyPassed then SafeSpawn(ShowKeySystem) end
    end
    SafeDelay(10, FinishStartup) -- safety net: open the hub even if the intro got stuck

    SafeSpawn(function()
        local Loader
        local okIntro, introErr = Try(function()
        Loader = Create("CanvasGroup", {
            Parent = Gui, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(260, 230), BackgroundTransparency = 1,
        })
        local LoaderScale = Create("UIScale", { Parent = Loader, Scale = baseScale })

        local Box = Create("Frame", {
            Parent = Loader, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -30),
            Size = UDim2.fromOffset(112, 112), BackgroundColor3 = rgb(20, 20, 22),
            BackgroundTransparency = 1, Corner(28),
        })
        local BoxStroke = Stroke()
        BoxStroke.Transparency = 1
        BoxStroke.Parent = Box
        local BoxScale = Create("UIScale", { Parent = Box, Scale = 0.5 })

        local top, bottom = LogoPieces(Box, useSoda and 86 or 60)
        local topHome, bottomHome = top.Position, bottom and bottom.Position
        top[AlphaProp(top)] = 1
        if bottom then
            top.Position = topHome + UDim2.fromOffset(-26, -20)
            bottom.Position = bottomHome + UDim2.fromOffset(26, 20)
            bottom[AlphaProp(bottom)] = 1
        end

        local Title = Label({
            Parent = Loader, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, 40),
            Size = UDim2.fromOffset(240, 24), RichText = true, TextXAlignment = Enum.TextXAlignment.Center,
            Text = FormatTitle(TitleText), Font = Enum.Font.GothamBold, TextSize = 20, TextTransparency = 1,
        })
        local Track = Create("Frame", {
            Parent = Loader, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, 76),
            Size = UDim2.fromOffset(150, 4), BackgroundColor3 = Theme.Box, BackgroundTransparency = 1,
            BorderSizePixel = 0, Corner(2),
        })
        local Fill = Create("Frame", {
            Parent = Track, Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0, Corner(2),
        })

        -- 0. make sure the logo images are actually loaded before the split plays (max 2s)
        if top:IsA("ImageLabel") then
            local loaded = false
            SafeSpawn(function()
                Try(ContentProvider.PreloadAsync, ContentProvider, { top, bottom })
                loaded = true
            end)
            local t0 = os.clock()
            while not loaded and os.clock() - t0 < 2 do task.wait() end
        end

        -- 1. box pops in
        Tween(Box, { BackgroundTransparency = 0 }, 0.4)
        Tween(BoxStroke, { Transparency = 0 }, 0.4)
        Tween(BoxScale, { Scale = 1 }, 0.55, Enum.EasingStyle.Back)
        task.wait(0.25)

        -- 2. split pieces slide together
        Tween(top, { Position = topHome, [AlphaProp(top)] = 0 }, 0.7, Enum.EasingStyle.Quint)
        if bottom then
            Tween(bottom, { Position = bottomHome, [AlphaProp(bottom)] = 0 }, 0.7, Enum.EasingStyle.Quint)
        end
        task.wait(0.65)
        Tween(BoxScale, { Scale = 1.08 }, 0.12)
        task.wait(0.12)
        Tween(BoxScale, { Scale = 1 }, 0.3, Enum.EasingStyle.Back)

        -- 3. title + loading bar
        Tween(Title, { TextTransparency = 0 }, 0.35)
        Tween(Track, { BackgroundTransparency = 0 }, 0.35)
        Tween(Fill, { Size = UDim2.fromScale(1, 1) }, 0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
        task.wait(1.05)

        -- 4. loader fades out, hub fades in
        Tween(Loader, { GroupTransparency = 1 }, 0.35)
        Tween(LoaderScale, { Scale = baseScale * 1.15 }, 0.35)
        task.wait(0.2)
        end)
        if not okIntro then warn("[Soda] Startup animation failed: " .. tostring(introErr)) end
        FinishStartup()
        task.wait(0.3)
        if Loader then Loader:Destroy() end
    end)

    return Window
end

LOGO_TOP_B64 = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAEWUlEQVR42u2d4XHiMBCFX27SgFpwC27BLUAJUAIpIZQAJYQSQglHC27BJeR+IM/sechNwKy8Pn9vxsOvS7i8TytZu1q9fH19CS1Xv/gTAAACAAQACAAQAKCF6XWG3zlh22h10QFIkipJdf5MxvgK/0arlfQmqX0NZHg9eBKj3W3015IukvZTA9Dkx5puv2iHX24R4CxJLxNtBTeSdgPTO+Z795Gf8ue6B6B0BFhJ2mQAdMN4DC9ofkkA6jziVzeMx/SJzC81BezyqK8wfbrXvVvme0eAStK7GfWYH2jkewPQSDow6mOb7wXAKpufzBdBAc33WANscthnVR90zpdjMgjzY4x8Sdr+xPxnArDC/DBh/03S6af/8BlTQCPpA/NDhP03SUcVrAdIeeQnzJ+f+c8A4KDrLh+r/Wnn/IfMHwvAJs/9mD/dyO/GmD9mDVBJ+iT0zzPsPyMC7ExlDubP1PxHAahN6Eczm/OfAcCO0D/fOX/sGqDOcz/mzzjsa0QyaGd2nKb4AyxRdnv3qAnPBfRl2qWNTwsHopW09zD/XgCagilea35nqlgvCwTA9f/8KAClzD9n8k9CkwJQKvwPs1p7LIoDgPfot+ZvGfUKdTq4KfTuf3c+G5UBoCoU+k9eq130OADJGYBucGIVLQyA/ncc2fSJC4DXBozd4z5jR0wAKueFX8rhv8WO5fYIagn/ywYA82ewBiAFvFAAOkYqU4C36Pw1kwjgCQAQBAWgLZQEqrEjbgTwKgKxCaYVdsRdA5QoAul7BqKAEcCzLMlGgQNrgZgR4FJgO7jL5h/Yb4gHQDtI3HhC0Oh69oBFYbAI0BYYmck0M/7UtfcAU4Kj7jkZdND1SHipsvA0aGx8GaxFyB6qbFl4yZp8W4BaZfCGHcS31BCUjQBJ0m/T/DFNkCkctpNfA0G5XMBUVTvJPJ3+3pj6YO9guaeDO1NNtM5TFHLOBl5yFEgBUsN27+CD18Zy6eBjgT2BRyHglbEAAGcTBRTk/DwQFC4I2Zv38C4QBDUQlAHgousxrkh79hYC8gkFegUns2cfqVmkPWe4pY7Rt1m0fS1UUAjW2OxXFHrR9UBnClY13E8H/e0lyLEq+JgXhVEh2ACBf1l4378uBe2zN7zNBDndGfSp6958tEVhHxHoO+R8MGRtXg+7QHsEPQi7/CAnAPoU7THYmsBGo3dTXwAATj93a9q9pICR4J1zCGXuDq7NtTJRro/tBqCeAMB/5PUXSKcgINx1uyYAPPcK+eab9UECgv8bAJmmk6v8Wf3j+Fmiquj/BECm2reHof7G8JJVyIvMG0wJwK1m1P1TTXAtDQAoVm6/GjzJEYa+R3ELAEhsBCEAQACAAAABAAIABAAIABAAIABAAIAAAAEAAgAEAAgAEAAgAEAAgAAAAQACAAQACAAQACAAQACAAAABAAIABAAIABAAIABAAIAAAAEAAgAEAAgAEAAgAEAAgAAAAQACAOSvP8WkTZlMpiI8AAAAAElFTkSuQmCC"
LOGO_BOTTOM_B64 = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAErUlEQVR42u2d0XHiMBCG/zA04BZogZRASvCVQEogJYQSQglQQtyCW6AFl5B7QJrodHA4nL2Wpe+f0dzcPRzg/by7klarp6+vL6FyteARAAACAAQACAAQACAAQACAAAABAAIABAAIABAAIABAAIAAAAEAAgAEAAgAEAAgAEAAgAAAAQACAAQACAAQACAAQACAAAABAAIABAAIABAAIABAAIAAAKWhZQa/Ye1GquqicQaA4bRzo0ocgBiGs6Q2GN1UX+5pxr2CN5KOzvhdwt+z6uEdWkknSY31b1nO3PV746cMwb3vtXKjdiA0DoYWAH72cKsMfoPPZ2oHwWHsnGExc+NXmr+qYPiQsHK5zaf7kxzgxoP7dG9MLjDEXsH/pkbS6xjeYO4ewD+U1BPBR72C9wgbB3uNB7ieRB0z9QRxuOsk7d0AgCh5OjoYcobAe4eD834sBTu1GYeDeJbTSdpK+gCAP9UUCME7IUA3Vwjnvj7QNxy8/U9OkONuYOMeigrxBDsHPQAEOjgIup7LsXOGoHKhYAUA1yFQ5hB0bha0A4DrEOwjl6lMc4L6kVDwVMjVsTvnJrtME0O/9tFKesYD/K195uHg4VBQUk3gvpBwUP/Ew5VWFBpCkOMGkt9K3gLAbb0FU8Rwxy0nEDZ9vUApSaBurBi+BxXFnWEtoEV10S9dFsUA4I6Rti5urgeo70sBhu4nO4alA6CgpmAT1OStBjam5fQzXP18vgctANyv0Yv/ve//sQrAWhmCEH7GL12KS5XzyaCxTvIMnZTt9F21NGbRSgju5h4AnA20Aerk3PHeeDFqzTQwzSmoBQRdEIYAQGVtUIVbxWsAUJIrkiejWQEeIGEILM414gGUbiVzo2lPJwOApq9fJAQU7gUswkAFAGUsOgHAjHsDAAASbeJU3i5kBQAAMPaJ5jMAKNlj7YQAlVt3UANAudoaNbT451QTAKaL/VujaeAZD5Ce6/8IlmgrACjL+EddSrWsehkBQGKNrCyNf7c7OUWhNvG+1ndXcwvj+884pwrAOtPePXFZeHzOwLqFXZIA7FwGXCn/eD/FwZDe8X8KAHZDtDbT/LZ5q1QLTpYTdulQQR5gqraybSoA+Ktduox79ynBcrNzCkvB3vjC+OnVG47tAT6iJU+Mb1NhdO4LwMLI+BXGN809mr6XSyyM3nxk2xegmXI7+B23P+nb3947Ej5mDkDMVxKHT2XdKdRvcdYYf9K5fyPpRcYVQRg/ndi/ty4Jw/jpxP7DI2cNlwPE/Drji5rm1CT6IMOiUF/ZgvHTcP1vj14quRjA7WP8Gbr+R2cB8SWNxPxpXf9Jl16Asrg9vIQbOudm/Fera+Nyvqh5rknfyxBL7Yuebz7GT6PCKFzs6SyOhuH203nrfcL3MuQm26JHHTvGn/6t91O916E/ZFnwbdxzuRq2dcYfpaPYtSQQ409vdP/3Q9BQchQtMX4yTaKqqLv4oU9V75AAYHz7jmBVdIijsTJ8HAK88TG6TM8KnIOWsc2j6/lDeIAtb75ZVu+NHo7JtAzKiFYYX0OfxwuN7kdS9xTGswAAmEfnz1GngUh0CkUAgAAAAQACAAQAKFf9Bvsha7ZlDLO7AAAAAElFTkSuQmCC"
PETAL_B64 = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABcUlEQVR42s1X7XGDMAx9dAOvQEegI6QjZIV0hHaFjkBGoCNkBTICjBCP8PpHXHU+Y2TjJNUdBxijbz3JDUk8k17wZCpR4ACgl/tCXWTNRiStV0vywj8a1bchWO+sfK3CO5I3EXBTzx1Jp9b0nmMtBULhWomBZL/yjSQPW/wbQxWMEmMPwBkj69X9Tb1nJ+FpQ7hfYb7sbQF8pgRseWAUJsiwPvQCALyueSHlgVasLxGu/3GKT5YCXSWs8aUKtJUUcCle/xqKfcUQzCUKXCuGYC4twynI5oeWIQCcC0tQW/+TCqcFiifJ4hIohkDxvKcKPgJstwp38u9cYx44Bh0vRcueU815AJG2mxJ+sfK15IBOqCmC9aH7ncT9Wnsm9AC+E4m4CD/nYEhTMJbHsMFU87V6wZoXFuuzILwpPJiMkQ7nxfqHHEy+Ai848QzueS4Ir0GV3ljKZ48Cbc74XQMHYtRLLryXMtirgNvq9/dWYDf9AnpRLyUAZst/AAAAAElFTkSuQmCC"
DROP_B64 = "iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAABXElEQVR42sWX4Y3DIAyFX7sBK6Qj0BF6I2QFVriO0I7QFbrCdYR0hGSEMoL7o0RCCA5jp4klpEQk+PEBttkREba0vfL/HoDTDLBTEhgAGACHLQhYAF1ovXgUIpK2O33sRUSDdBzpEnQB/2wGwBHAc60l+A1OZ/MALmttQgNgTN59eP5ppSAh4KLZm0SIW4PAmBHgo/4jgOlbBFzYgLnZiyi0EhgKAlIKh+R9EQJ9CD4552IKLQT+m31KwXPD874h7NqK87iPHZ65BP6YAmIKUzgRagK2wXn8jQVwWkKAYzouhWzVEuSSDtc8J0nVCJwKYbe1ahIvgV2g7LMaAd0CAoxGgAe2rYonpQhfy4w1AQ/F5pvxP7SRcBScBHZm5ASic6Hw4Mz+Wv2HWT7fohL8RWWL+++csVtq+FvGUdqoxXmrABBRHy4hJRuJyK1xMZkzXRcd12dtx3/jcqq2N8X89UpQFdBjAAAAAElFTkSuQmCC"

return Soda
