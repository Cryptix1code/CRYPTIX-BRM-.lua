--[[
    CRYPTIX // OBSIDIAN
    ESP · Effects · Weather
    Black / Purple Glass Edition
    Version 3.0
    RightShift = toggle GUI
]]

if getgenv and getgenv().CRYPTIX_UNLOAD then
    pcall(getgenv().CRYPTIX_UNLOAD)
end

--====================================================
-- SERVICES
--====================================================

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local Lighting     = game:GetService("Lighting")
local CoreGui      = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local HttpService  = game:GetService("HttpService")
local Workspace    = game:GetService("Workspace")
local Stats        = game:GetService("Stats")
local SoundService = game:GetService("SoundService")

local LP         = Players.LocalPlayer
local PlayerGui  = LP:WaitForChild("PlayerGui")
local Camera     = Workspace.CurrentCamera
local HAS_DRAWING = typeof(Drawing) == "table" or typeof(Drawing) == "userdata"
local IS_PC       = UIS.MouseEnabled and UIS.KeyboardEnabled

--====================================================
-- THEME
--====================================================

local Theme = {
    Background = Color3.fromRGB(7, 6, 12),
    Sidebar    = Color3.fromRGB(12, 10, 19),
    Surface    = Color3.fromRGB(18, 14, 28),
    Card       = Color3.fromRGB(23, 18, 35),
    Hover      = Color3.fromRGB(39, 27, 57),
    Accent     = Color3.fromRGB(165, 91, 255),
    Accent2    = Color3.fromRGB(111, 54, 194),
    Text       = Color3.fromRGB(248, 243, 255),
    Muted      = Color3.fromRGB(143, 132, 160),
    Green      = Color3.fromRGB(103, 230, 163),
    Red        = Color3.fromRGB(255, 96, 110),
}

--====================================================
-- CONFIG
--====================================================

local Config = {
    ESP = {
        Enabled    = true,
        Players    = true,
        NPCs       = true,
        MaleOnly   = true,
        TeamCheck  = true,
        MaxDist    = 800,
        Box        = true,
        BoxStyle   = 2,
        FillBox    = false,
        Skeleton   = true,
        HealthBar  = true,
        Name       = true,
        Distance   = true,
        Weapon     = true,
        Tracer     = false,
        TracerMaxDist = 600,
        Chams      = true,
        ChamsAlpha = 0.75,
        ChamsMaxDist = 400,
        HeadDot    = false,
        Offscreen  = true,
        OffscreenMaxDist = 300,
        OffscreenSize = 16,
        HideNameplates = false,
        ColorPreset      = 1,
        ColorPresetNPC   = 5,
        ColorPresetTeam  = 3,
    },
    Effects = {
        Fullbright    = false,
        FogEnabled    = false,
        FovEnabled    = false,
        FovValue      = 90,
        Crosshair     = true,
        CrosshairStyle = 2,
        HideGameCrosshair = true,
        Watermark     = true,
        FPSCounter    = true,
        PingCounter   = true,
        NoNVG         = false,
        ForceThirdPerson = false,
        LowHPVignette = true,
        LowHPThreshold = 0.35,
    },
    Weather = {
        Weather           = false,
        WeatherType       = "Rain",
        WeatherIntensity  = 1.0,
        WeatherMeteors    = false,
        WeatherMeteorRate = 1.0,
        WeatherStarRate   = 1.0,
        WeatherStorm      = false,
        WeatherStormFlash = true,
        WeatherStormMin   = 4,
        WeatherStormVar   = 8,
        WeatherThunderId  = "rbxassetid://9113169432",
        WeatherSoundVolume = 0.35,
        WeatherMood       = true,
        WeatherPuddles    = false,
        WeatherGodRays    = false,
        WeatherRainbow    = false,
        WeatherShootingStars = false,
        SkyboxPreset      = "Off",
        SkyboxHideCelestial = false,
    },
    Menu = {
        Keybind = Enum.KeyCode.RightShift,
        Visible = true,
    },
}

--====================================================
-- PERSISTENCE
--====================================================

local CONFIG_FILE = "cryptix_obsidian_v3.json"

local function encodeConfig()
    local out = {}
    for group, values in pairs(Config) do
        if type(values) == "table" then
            out[group] = {}
            for k, v in pairs(values) do
                if typeof(v) == "EnumItem" then
                    out[group][k] = "E|" .. v.EnumType.Name .. "|" .. v.Name
                elseif type(v) == "boolean" or type(v) == "number" or type(v) == "string" then
                    out[group][k] = v
                end
            end
        end
    end
    return out
end

local function decodeConfig(tbl)
    for group, values in pairs(tbl) do
        if type(Config[group]) == "table" and type(values) == "table" then
            for k, v in pairs(values) do
                if Config[group][k] == nil then continue end
                if type(v) == "string" and v:sub(1, 2) == "E|" then
                    local parts = string.split(v, "|")
                    local ok, ev = pcall(function() return Enum[parts[2]][parts[3]] end)
                    if ok and ev then Config[group][k] = ev end
                elseif type(Config[group][k]) == type(v) then
                    Config[group][k] = v
                end
            end
        end
    end
end

local function saveConfig()
    if typeof(writefile) == "function" then
        pcall(function()
            writefile(CONFIG_FILE, HttpService:JSONEncode(encodeConfig()))
        end)
    end
end

local function loadConfig()
    if typeof(readfile) == "function" and typeof(isfile) == "function" and isfile(CONFIG_FILE) then
        local ok, saved = pcall(function()
            return HttpService:JSONDecode(readfile(CONFIG_FILE))
        end)
        if ok and type(saved) == "table" then
            pcall(decodeConfig, saved)
        end
    end
end
loadConfig()

--====================================================
-- UTILS
--====================================================

local COLORS = {
    { "Purple",  Color3.fromRGB(180, 160, 255) },
    { "Red",     Color3.fromRGB(255, 70, 70)   },
    { "Blue",    Color3.fromRGB(100, 180, 240) },
    { "Green",   Color3.fromRGB(80, 220, 120)  },
    { "Orange",  Color3.fromRGB(255, 160, 60)  },
    { "Cyan",    Color3.fromRGB(70, 200, 255)  },
    { "Pink",    Color3.fromRGB(255, 100, 200) },
    { "White",   Color3.fromRGB(240, 240, 245) },
    { "Yellow",  Color3.fromRGB(255, 230, 80)  },
    { "Lime",    Color3.fromRGB(160, 255, 80)  },
    { "Gold",    Color3.fromRGB(255, 200, 50)  },
    { "Magenta", Color3.fromRGB(255, 50, 255)  },
    { "Teal",    Color3.fromRGB(60, 220, 200)  },
    { "Coral",   Color3.fromRGB(255, 120, 110) },
}
local COLOR_NAMES = {}
for i, c in ipairs(COLORS) do COLOR_NAMES[i] = c[1] end

local function tween(obj, props, duration)
    return TweenService:Create(
        obj,
        TweenInfo.new(duration or 0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        props
    ):Play()
end

local function create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function round(obj, radius)
    create("UICorner", { CornerRadius = UDim.new(0, radius or 12) }, obj)
end

local function outline(obj, color, transparency, thickness)
    return create("UIStroke", {
        Color = color or Theme.Accent,
        Transparency = transparency or 0.7,
        Thickness = thickness or 1,
    }, obj)
end

local function text(parent, value, size, position, font, color)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Text = value,
        TextSize = size,
        Position = position,
        Size = UDim2.new(1, 0, 0, size + 12),
        Font = font or Enum.Font.Gotham,
        TextColor3 = color or Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    }, parent)
end

local function panel(parent, size, position, color)
    local p = create("Frame", {
        Size = size,
        Position = position,
        BackgroundColor3 = color or Theme.Card,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
    }, parent)
    round(p, 15)
    outline(p, Theme.Accent, 0.82)
    return p
end

local function getChar(plr)
    local ch = plr and plr.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if hum and hrp and hum.Health > 0 then return ch, hum, hrp end
end

local function teamOf(plr)
    if plr.Team then return plr.Team end
    local a = plr:GetAttribute("Team") or plr:GetAttribute("TeamName")
    if a ~= nil then return a end
    local ch = plr.Character
    return ch and ch:GetAttribute("Team") or nil
end

local function isEnemy(plr)
    if plr == LP then return false end
    local mine, theirs = teamOf(LP), teamOf(plr)
    if mine == nil or theirs == nil then return true end
    return mine ~= theirs
end

local function getPing()
    local ok, v = pcall(function()
        return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    if ok and type(v) == "number" then return math.floor(v) end
    return 0
end

local function getSafeHui()
    if typeof(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and hui then return hui end
    end
    return nil
end

local function attachGui(sg)
    local parented = false
    local hui = getSafeHui()
    if hui then
        local ok = pcall(function() sg.Parent = hui end)
        if ok and sg.Parent then parented = true end
    end
    if not parented then
        local ok = pcall(function() sg.Parent = CoreGui end)
        if ok and sg.Parent then parented = true end
    end
    if not parented then
        local ok = pcall(function() sg.Parent = PlayerGui end)
        if ok and sg.Parent then parented = true end
    end
    return parented
end

--====================================================
-- MOUSE UNLOCK / TOGGLE (first-person safe)
--====================================================

local guiVisible = Config.Menu.Visible
local origMouseBehavior, origMouseIcon = nil, nil
local mouseBindName = "CRYPTIX_MouseEnforce"
local mouseBound = false

local function unlockMouse()
    if not IS_PC then return end
    if origMouseBehavior == nil then
        origMouseBehavior = UIS.MouseBehavior
        origMouseIcon = UIS.MouseIconEnabled
    end
    if not mouseBound then
        pcall(function()
            RunService:BindToRenderStep(mouseBindName, Enum.RenderPriority.Last.Value + 1000, function()
                if guiVisible then
                    pcall(function()
                        UIS.MouseBehavior = Enum.MouseBehavior.Default
                        UIS.MouseIconEnabled = true
                    end)
                end
            end)
        end)
        mouseBound = true
    end
    pcall(function()
        UIS.MouseBehavior = Enum.MouseBehavior.Default
        UIS.MouseIconEnabled = true
    end)
end

local function lockMouse()
    if mouseBound then
        pcall(function() RunService:UnbindFromRenderStep(mouseBindName) end)
        mouseBound = false
    end
    if origMouseBehavior ~= nil then
        pcall(function()
            UIS.MouseBehavior = origMouseBehavior
            UIS.MouseIconEnabled = origMouseIcon or true
        end)
        origMouseBehavior = nil
        origMouseIcon = nil
    end
end

--====================================================
-- DRAWING POOL
--====================================================

local allDrawings = {}

local function makeDrawing(kind, props)
    if not HAS_DRAWING then return nil end
    local ok, d = pcall(function() return Drawing.new(kind) end)
    if not ok or not d then return nil end
    for k, v in pairs(props) do pcall(function() d[k] = v end) end
    allDrawings[#allDrawings + 1] = d
    return d
end

local function removeDrawing(d)
    if not d then return end
    pcall(function() d:Remove() end)
end

--====================================================
-- WEATHER
--====================================================

local WX = {
    folder = nil, layers = {}, ambient = nil, rays = nil, sky = nil,
    origSkies = {}, rainbow = { host = nil, conn = nil }, currentType = nil,
    moodBackup = nil, stormRunning = false, meteorLoop = false, starLoop = false,
    fireflyLoop = false, puddlesFolder = nil,
}

local function wxFolder()
    if WX.folder and WX.folder.Parent then return WX.folder end
    WX.folder = create("Folder", { Name = "CRYPTIX_Weather" }, Workspace)
    return WX.folder
end

local function wxNormType(name)
    if not name then return "Rain" end
    local n = tostring(name):lower()
    if n == "rain" or n == "storm" then return "Rain"
    elseif n == "snow" then return "Snow"
    elseif n == "bloodmoon" or n == "blood moon" then return "BloodMoon"
    elseif n == "off" or n == "clear" or n == "none" then return "Off"
    end
    return "Rain"
end

local function wxClearParticles()
    for _, L in ipairs(WX.layers) do
        if L.emitter then pcall(function() L.emitter:Destroy() end) end
        if L.attachment then pcall(function() L.attachment:Destroy() end) end
    end
    WX.layers = {}
end

local function wxTuneLayer(L, intensity)
    if not L or not L.emitter then return end
    local e = L.emitter
    if L.kind == "Rain" then
        e.Lifetime = NumberRange.new(0.7, 1.1)
        e.Speed = NumberRange.new(90, 140) * (0.7 + 0.3 * intensity)
    elseif L.kind == "Snow" then
        e.Lifetime = NumberRange.new(4, 7)
        e.Speed = NumberRange.new(12, 24)
    end
end

local function wxMakeParticleLayer(kind, intensity)
    local folder = wxFolder()
    local layer = { kind = kind, intensity = intensity }
    local attachment = create("Attachment", {
        Name = "WX_" .. kind .. "_Attach",
        Position = Vector3.new(0, 60, 0),
    }, folder)

    local emitter = create("ParticleEmitter", {
        Name = "WX_" .. kind .. "_Emitter",
        Enabled = true,
    }, attachment)

    if kind == "Rain" then
        emitter.Texture = "rbxassetid://241876428"
        emitter.Color = ColorSequence.new(Color3.fromRGB(180, 200, 230), Color3.fromRGB(140, 160, 200))
        emitter.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.15),
            NumberSequenceKeypoint.new(1, 0.25),
        })
        emitter.Transparency = NumberSequence.new(0.4)
        emitter.Lifetime = NumberRange.new(0.7, 1.1)
        emitter.Rate = 400
        emitter.Speed = NumberRange.new(90, 140)
        emitter.SpreadAngle = Vector2.new(5, 5)
        emitter.Acceleration = Vector3.new(0, -200, 0)
        layer.baseRate = 400
    elseif kind == "Snow" then
        emitter.Texture = "rbxassetid://241876428"
        emitter.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
        emitter.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.3),
            NumberSequenceKeypoint.new(1, 0.5),
        })
        emitter.Transparency = NumberSequence.new(0.15)
        emitter.Lifetime = NumberRange.new(4, 7)
        emitter.Rate = 150
        emitter.Speed = NumberRange.new(12, 24)
        emitter.SpreadAngle = Vector2.new(15, 15)
        emitter.Acceleration = Vector3.new(0, -3, 0)
        layer.baseRate = 150
    end

    layer.emitter = emitter
    layer.attachment = attachment
    return layer
end

local followConn = nil
local function wxStartFollow()
    if followConn then return end
    local accum = 0
    followConn = RunService.Heartbeat:Connect(function(dt)
        if not Config.Weather.Weather then return end
        accum = accum + dt
        if accum < 0.15 then return end
        accum = 0
        local cam = Camera
        if not cam then return end
        local pos = cam.CFrame.Position
        for _, L in ipairs(WX.layers) do
            if L.attachment and L.attachment.Parent then
                L.attachment.WorldPosition = Vector3.new(pos.X, pos.Y + 40, pos.Z)
            end
        end
    end)
end

local function wxStopFollow()
    if followConn then followConn:Disconnect(); followConn = nil end
end

local WX_SOUND_IDS = {
    rain  = "rbxassetid://9112858162",
    wind  = "rbxassetid://9112854440",
}

local function wxStartAmbient(key)
    if WX.ambient then pcall(function() WX.ambient:Destroy() end); WX.ambient = nil end
    local id = WX_SOUND_IDS[key]
    if not id then return end
    local snd = create("Sound", {
        Name = "CRYPTIX_WX_Ambient",
        SoundId = id,
        Volume = Config.Weather.WeatherSoundVolume,
        Looped = true,
    }, SoundService)
    snd:Play()
    WX.ambient = snd
end

local function wxStopAmbient()
    if WX.ambient then pcall(function() WX.ambient:Destroy() end); WX.ambient = nil end
end

local function wxApplyMood(wtype)
    if not Config.Weather.WeatherMood then return end
    if not WX.moodBackup then
        WX.moodBackup = {
            Ambient = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient,
            Brightness = Lighting.Brightness,
            ClockTime = Lighting.ClockTime,
        }
    end
    if wtype == "Rain" then
        Lighting.Ambient = Color3.fromRGB(60, 70, 90)
        Lighting.OutdoorAmbient = Color3.fromRGB(70, 80, 100)
        Lighting.Brightness = 1.2
        Lighting.ClockTime = 22
    elseif wtype == "Snow" then
        Lighting.Ambient = Color3.fromRGB(200, 210, 230)
        Lighting.OutdoorAmbient = Color3.fromRGB(190, 200, 220)
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
    elseif wtype == "BloodMoon" then
        Lighting.Ambient = Color3.fromRGB(120, 40, 40)
        Lighting.OutdoorAmbient = Color3.fromRGB(80, 25, 25)
        Lighting.Brightness = 0.6
        Lighting.ClockTime = 0
    end
end

local function wxClearMood()
    if WX.moodBackup then
        Lighting.Ambient = WX.moodBackup.Ambient
        Lighting.OutdoorAmbient = WX.moodBackup.OutdoorAmbient
        Lighting.Brightness = WX.moodBackup.Brightness
        Lighting.ClockTime = WX.moodBackup.ClockTime
        WX.moodBackup = nil
    end
end

local stormFlashToken = 0
local function wxStopStormLoop()
    WX.stormRunning = false
    stormFlashToken = stormFlashToken + 1
end

local function wxStartStormLoop()
    if WX.stormRunning then return end
    WX.stormRunning = true
    local token = stormFlashToken + 1
    stormFlashToken = token
    task.spawn(function()
        while WX.stormRunning and stormFlashToken == token and Config.Weather.Weather do
            local delay = math.random(Config.Weather.WeatherStormMin, Config.Weather.WeatherStormMin + Config.Weather.WeatherStormVar)
            task.wait(delay)
            if not WX.stormRunning or stormFlashToken ~= token then break end
            if Config.Weather.WeatherStormFlash then
                local flash = create("Frame", {
                    Size = UDim2.fromScale(1, 1),
                    BackgroundColor3 = Color3.new(1, 1, 1),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ZIndex = 100,
                }, PlayerGui)
                TweenService:Create(flash, TweenInfo.new(0.05), { BackgroundTransparency = 0.3 }):Play()
                task.wait(0.08)
                TweenService:Create(flash, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
                task.wait(0.45)
                pcall(function() flash:Destroy() end)
                pcall(function()
                    local snd = create("Sound", {
                        SoundId = Config.Weather.WeatherThunderId,
                        Volume = 0.8,
                    }, SoundService)
                    snd:Play()
                    task.delay(3, function() pcall(function() snd:Destroy() end) end)
                end)
            end
        end
    end)
end

local function wxStartMeteors()
    if WX.meteorLoop then return end
    WX.meteorLoop = true
    task.spawn(function()
        while WX.meteorLoop and Config.Weather.Weather and Config.Weather.WeatherMeteors do
            task.wait(math.random(2, 5) / Config.Weather.WeatherMeteorRate)
            if not WX.meteorLoop then break end
            local cam = Camera
            if not cam then break end
            local p = cam.CFrame.Position + Vector3.new(math.random(-200, 200), 150, math.random(-200, 200))
            local meteor = create("Part", {
                Name = "CRYPTIX_Meteor",
                Size = Vector3.new(2, 2, 8),
                Anchored = true, CanCollide = false, CanQuery = false,
                Material = Enum.Material.Neon,
                Color = Color3.fromRGB(255, 180, 80),
            }, wxFolder())
            meteor.CFrame = CFrame.new(p)
            create("Trail", {
                Attachment0 = create("Attachment", { Parent = meteor, Position = Vector3.new(0, 0, 4) }),
                Attachment1 = create("Attachment", { Parent = meteor, Position = Vector3.new(0, 0, -4) }),
                Lifetime = 1.5,
                Color = ColorSequence.new(Color3.fromRGB(255, 180, 80), Color3.fromRGB(255, 80, 40)),
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                WidthScale = NumberSequence.new(2),
                FaceCamera = true,
            }, meteor)
            local target = cam.CFrame.Position + Vector3.new(math.random(-50, 50), -30, math.random(-50, 50))
            TweenService:Create(meteor, TweenInfo.new(1.2), { CFrame = CFrame.new(target) }):Play()
            task.delay(1.5, function() pcall(function() meteor:Destroy() end) end)
        end
    end)
end

local function wxStopMeteors() WX.meteorLoop = false end

local function wxStartStars()
    if WX.starLoop then return end
    WX.starLoop = true
    task.spawn(function()
        while WX.starLoop and Config.Weather.Weather and Config.Weather.WeatherShootingStars do
            task.wait(math.random(1, 3) / Config.Weather.WeatherStarRate)
            if not WX.starLoop then break end
            local cam = Camera
            if not cam then break end
            local p = cam.CFrame.Position + Vector3.new(math.random(-150, 150), 150 + math.random(20), math.random(-150, 150))
            local star = create("Part", {
                Name = "CRYPTIX_Star",
                Size = Vector3.new(0.4, 0.4, 8),
                Anchored = true, CanCollide = false, CanQuery = false,
                Material = Enum.Material.Neon,
                Color = Color3.fromRGB(255, 255, 200),
            }, wxFolder())
            star.CFrame = CFrame.new(p)
            local target = cam.CFrame.Position + Vector3.new(math.random(-100, 100), -20, math.random(-100, 100))
            TweenService:Create(star, TweenInfo.new(0.7), { CFrame = CFrame.new(target) }):Play()
            task.delay(1, function() pcall(function() star:Destroy() end) end)
        end
    end)
end

local function wxStopStars() WX.starLoop = false end

local function wxStartFireflies()
    if WX.fireflyLoop then return end
    WX.fireflyLoop = true
    task.spawn(function()
        while WX.fireflyLoop and Config.Weather.Weather do
            task.wait(0.5)
            if not WX.fireflyLoop then break end
            local cam = Camera
            if not cam then break end
            local p = cam.CFrame.Position + Vector3.new(math.random(-30, 30), math.random(2, 8), math.random(-30, 30))
            local fly = create("Part", {
                Name = "CRYPTIX_Firefly",
                Size = Vector3.new(0.2, 0.2, 0.2),
                Anchored = true, CanCollide = false, CanQuery = false,
                Material = Enum.Material.Neon,
                Color = Color3.fromRGB(200, 255, 100),
            }, wxFolder())
            fly.CFrame = CFrame.new(p)
            create("PointLight", {
                Color = Color3.fromRGB(200, 255, 100),
                Brightness = 3, Range = 8,
            }, fly)
            task.delay(4, function() pcall(function() fly:Destroy() end) end)
        end
    end)
end

local function wxStopFireflies() WX.fireflyLoop = false end

local WX_SKY = {
    Space = {
        SkyboxBk = "rbxassetid://159454299", SkyboxDn = "rbxassetid://159454296",
        SkyboxFt = "rbxassetid://159454293", SkyboxLf = "rbxassetid://159454286",
        SkyboxRt = "rbxassetid://159454300", SkyboxUp = "rbxassetid://159454288",
    },
    Sunset = {
        SkyboxBk = "rbxassetid://264908339", SkyboxDn = "rbxassetid://264907909",
        SkyboxFt = "rbxassetid://264909420", SkyboxLf = "rbxassetid://264909758",
        SkyboxRt = "rbxassetid://264908886", SkyboxUp = "rbxassetid://264907379",
    },
    Clouds = {
        SkyboxBk = "rbxassetid://570557514", SkyboxDn = "rbxassetid://570557775",
        SkyboxFt = "rbxassetid://570557559", SkyboxLf = "rbxassetid://570557620",
        SkyboxRt = "rbxassetid://570557672", SkyboxUp = "rbxassetid://570557727",
    },
    Storm = {
        SkyboxBk = "rbxassetid://255027929", SkyboxDn = "rbxassetid://255027967",
        SkyboxFt = "rbxassetid://255027923", SkyboxLf = "rbxassetid://255027938",
        SkyboxRt = "rbxassetid://255027946", SkyboxUp = "rbxassetid://255027960",
    },
    Winter = {
        SkyboxBk = "rbxassetid://402229526", SkyboxDn = "rbxassetid://402229596",
        SkyboxFt = "rbxassetid://402229293", SkyboxLf = "rbxassetid://402229368",
        SkyboxRt = "rbxassetid://402229417", SkyboxUp = "rbxassetid://402229564",
    },
    Vaporwave = {
        SkyboxBk = "rbxassetid://1417494030", SkyboxDn = "rbxassetid://1417494146",
        SkyboxFt = "rbxassetid://1417494253", SkyboxLf = "rbxassetid://1417494402",
        SkyboxRt = "rbxassetid://1417494499", SkyboxUp = "rbxassetid://1417494643",
    },
}

local function wxClearSky()
    if WX.sky then pcall(function() WX.sky:Destroy() end); WX.sky = nil end
    for _, c in ipairs(WX.origSkies) do
        if c and c.Parent == nil then pcall(function() c.Parent = Lighting end) end
    end
    WX.origSkies = {}
end

local function wxApplySkybox(preset)
    wxClearSky()
    if preset == "Off" or not preset then return end
    local s = WX_SKY[preset]
    if not s then return end
    for _, c in ipairs(Lighting:GetChildren()) do
        if c:IsA("Sky") and not c:GetAttribute("CRYPTIX_Sky") then
            table.insert(WX.origSkies, c)
            pcall(function() c.Parent = nil end)
        end
    end
    local sky = create("Sky", { Name = "CRYPTIX_Sky" }, Lighting)
    sky:SetAttribute("CRYPTIX_Sky", true)
    for k, v in pairs(s) do sky[k] = v end
    if Config.Weather.SkyboxHideCelestial then
        sky.SunAngularSize = 0; sky.MoonAngularSize = 0; sky.StarCount = 0
        sky.CelestialBodiesShown = false
    else
        sky.CelestialBodiesShown = true
    end
    WX.sky = sky
end

local function wxToggleGodRays(on)
    if WX.rays then pcall(function() WX.rays:Destroy() end); WX.rays = nil end
    Config.Weather.WeatherGodRays = on
    if not on then return end
    WX.rays = create("SunRaysEffect", {
        Name = "CRYPTIX_Rays",
        Intensity = 0.15, Spread = 0.9,
    }, Lighting)
end

local function wxApplyType(name)
    name = wxNormType(name)
    if WX.currentType == name then return end
    WX.currentType = name
    wxClearParticles()
    wxStopStormLoop()
    wxStopAmbient()
    if name == "Off" then wxClearMood(); return end
    if name == "Rain" then
        table.insert(WX.layers, wxMakeParticleLayer("Rain", Config.Weather.WeatherIntensity))
        wxStartAmbient("rain")
        wxApplyMood("Rain")
        if Config.Weather.WeatherStorm then wxStartStormLoop() end
    elseif name == "Snow" then
        table.insert(WX.layers, wxMakeParticleLayer("Snow", Config.Weather.WeatherIntensity))
        wxStartAmbient("wind")
        wxApplyMood("Snow")
    elseif name == "BloodMoon" then
        table.insert(WX.layers, wxMakeParticleLayer("Rain", Config.Weather.WeatherIntensity * 0.5))
        wxApplyMood("BloodMoon")
    end
    wxStartFireflies()
end

local Weather = {}

function Weather.enable()
    Config.Weather.Weather = true
    wxFolder()
    wxStartFollow()
    wxApplyType(Config.Weather.WeatherType)
    if Config.Weather.WeatherMeteors then wxStartMeteors() end
    if Config.Weather.WeatherShootingStars then wxStartStars() end
    if Config.Weather.WeatherGodRays then wxToggleGodRays(true) end
    if Config.Weather.SkyboxPreset ~= "Off" then wxApplySkybox(Config.Weather.SkyboxPreset) end
    wxStartFireflies()
end

function Weather.disable()
    Config.Weather.Weather = false
    wxStopFollow()
    wxStopStormLoop()
    wxClearParticles()
    wxStopAmbient()
    wxStopMeteors()
    wxStopStars()
    wxStopFireflies()
    wxClearMood()
    if WX.rays then pcall(function() WX.rays:Destroy() end); WX.rays = nil end
    wxClearSky()
    WX.currentType = nil
end

function Weather.setType(name)
    name = wxNormType(name)
    Config.Weather.WeatherType = name
    if Config.Weather.Weather then
        WX.currentType = nil
        wxApplyType(name)
    end
end

function Weather.setIntensity(v)
    Config.Weather.WeatherIntensity = math.clamp(v, 0.15, 2)
    if not Config.Weather.Weather then return end
    for _, L in ipairs(WX.layers) do
        if L.emitter then
            pcall(wxTuneLayer, L, Config.Weather.WeatherIntensity)
            if L.baseRate then L.emitter.Rate = L.baseRate * Config.Weather.WeatherIntensity end
        end
    end
end

function Weather.setSoundVolume(v)
    Config.Weather.WeatherSoundVolume = v
    if WX.ambient then pcall(function() WX.ambient.Volume = v end) end
end

function Weather.toggleStorm(on)
    Config.Weather.WeatherStorm = on
    if not Config.Weather.Weather then return end
    if on then wxStartStormLoop() else wxStopStormLoop() end
end

function Weather.toggleMeteors(on)
    Config.Weather.WeatherMeteors = on
    if not Config.Weather.Weather then return end
    if on then wxStartMeteors() else wxStopMeteors() end
end

function Weather.toggleShootingStars(on)
    Config.Weather.WeatherShootingStars = on
    if not Config.Weather.Weather then return end
    if on then wxStartStars() else wxStopStars() end
end

function Weather.toggleMood(on)
    Config.Weather.WeatherMood = on
    if Config.Weather.Weather and WX.currentType then
        if on then wxApplyMood(WX.currentType) else wxClearMood() end
    end
end

function Weather.setSkybox(preset)
    Config.Weather.SkyboxPreset = preset
    wxApplySkybox(preset)
end

function Weather.toggleCelestial(hide)
    Config.Weather.SkyboxHideCelestial = hide
    if WX.sky then
        if hide then
            WX.sky.SunAngularSize = 0; WX.sky.MoonAngularSize = 0; WX.sky.StarCount = 0
            WX.sky.CelestialBodiesShown = false
        else
            WX.sky.SunAngularSize = 11; WX.sky.MoonAngularSize = 11; WX.sky.StarCount = 3000
            WX.sky.CelestialBodiesShown = true
        end
    end
end

function Weather.toggleGodRays(on) wxToggleGodRays(on) end

--====================================================
-- CROSSHAIR HIDE
--====================================================

local hiddenCrosshair = {}
local crosshairWatcher = nil

local function isCrosshairElement(d)
    if not (d:IsA("Frame") or d:IsA("ImageLabel") or d:IsA("TextLabel") or d:IsA("ScreenGui") or d:IsA("ImageButton")) then
        return false
    end
    local n = d.Name:lower()
    if n == "crosshair" or n == "reticle" then return true end
    if n:find("crosshair") or n:find("reticle") then return true end
    if n == "aimdot" or n == "centerdot" then return true end
    return false
end

local function hideGameCrosshair(on)
    if on then
        for _, d in ipairs(PlayerGui:GetDescendants()) do
            if isCrosshairElement(d) and not hiddenCrosshair[d] then
                pcall(function() d.Visible = false end)
                hiddenCrosshair[d] = true
            end
        end
        if not crosshairWatcher then
            crosshairWatcher = PlayerGui.DescendantAdded:Connect(function(d)
                if Config.Effects.Crosshair and Config.Effects.HideGameCrosshair and isCrosshairElement(d) then
                    task.defer(function()
                        pcall(function() d.Visible = false end)
                        hiddenCrosshair[d] = true
                    end)
                end
            end)
        end
    else
        for d in pairs(hiddenCrosshair) do
            pcall(function() d.Visible = true end)
            hiddenCrosshair[d] = nil
        end
        if crosshairWatcher then
            crosshairWatcher:Disconnect()
            crosshairWatcher = nil
        end
    end
end

--====================================================
-- ESP ENGINE
--====================================================

local espObjects = {}
local npcObjects = {}
local npcList = {}
local MAX_NPC = 150

local function npcAllowed(model)
    if not model or not model:IsA("Model") then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    if Config.ESP.MaleOnly and model.Name ~= "Male" then return false end
    return true
end

local function trackNPC(model)
    if npcList[model] or #npcList >= MAX_NPC then return end
    npcList[model] = true
    model.AncestryChanged:Connect(function()
        if not model:IsDescendantOf(Workspace) then
            npcList[model] = nil
            local o = npcObjects[model]
            if o then
                for _, d in pairs(o) do
                    if type(d) == "userdata" then removeDrawing(d) end
                end
                for _, arr in ipairs({ o.corners or {}, o.bones or {} }) do
                    for _, d in ipairs(arr) do removeDrawing(d) end
                end
                npcObjects[model] = nil
            end
        end
    end)
end

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LP then espObjects[p] = {} end
end
Players.PlayerAdded:Connect(function(p) if p ~= LP then espObjects[p] = {} end end)
Players.PlayerRemoving:Connect(function(p)
    local o = espObjects[p]
    if o then
        for _, d in pairs(o) do
            if type(d) == "userdata" then removeDrawing(d) end
        end
        for _, arr in ipairs({ o.corners or {}, o.bones or {} }) do
            for _, d in ipairs(arr) do removeDrawing(d) end
        end
        espObjects[p] = nil
    end
end)

Workspace.DescendantAdded:Connect(function(d)
    if d:IsA("Humanoid") then trackNPC(d.Parent) end
end)

task.spawn(function()
    local n = 0
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("Humanoid") then trackNPC(d.Parent) end
        n = n + 1
        if n % 2000 == 0 then task.wait() end
    end
end)

local BODY_PARTS = {
    Head = true, Torso = true, UpperTorso = true, LowerTorso = true,
    ["Left Arm"] = true, ["Right Arm"] = true,
    ["Left Leg"] = true, ["Right Leg"] = true,
    LeftUpperArm = true, RightUpperArm = true,
    LeftLowerArm = true, RightLowerArm = true,
    LeftHand = true, RightHand = true,
    LeftUpperLeg = true, RightUpperLeg = true,
    LeftLowerLeg = true, RightLowerLeg = true,
    LeftFoot = true, RightFoot = true,
}

local function createESPObjectSet()
    local o = {}
    if not HAS_DRAWING then return o end
    o.box       = makeDrawing("Square", { Thickness = 1.5, Filled = false, Visible = false })
    o.fill      = makeDrawing("Square", { Thickness = 0, Filled = true, Transparency = 0.88, Visible = false })
    o.name      = makeDrawing("Text", { Size = 14, Center = true, Outline = true, OutlineColor = Color3.new(0,0,0), Visible = false })
    o.distance  = makeDrawing("Text", { Size = 12, Center = true, Outline = true, OutlineColor = Color3.new(0,0,0), Visible = false })
    o.weapon    = makeDrawing("Text", { Size = 11, Center = true, Outline = true, OutlineColor = Color3.new(0,0,0), Visible = false })
    o.healthBg  = makeDrawing("Square", { Thickness = 0, Filled = true, Visible = false, Color = Color3.new(0,0,0) })
    o.health    = makeDrawing("Square", { Thickness = 0, Filled = true, Visible = false })
    o.tracer    = makeDrawing("Line", { Thickness = 1, Visible = false })
    o.headDot   = makeDrawing("Circle", { Thickness = 1.5, NumSides = 20, Filled = false, Visible = false })
    o.offscreenArrow = makeDrawing("Triangle", { Thickness = 2, Filled = true, Visible = false })
    o.offscreenDist  = makeDrawing("Text", { Size = 11, Center = true, Outline = true, OutlineColor = Color3.new(0,0,0), Visible = false })
    o.corners   = {}
    o.bones     = {}
    return o
end

local function ensureCorners(o)
    if #o.corners == 0 and HAS_DRAWING then
        for i = 1, 8 do
            o.corners[i] = makeDrawing("Line", { Thickness = 1.5, Visible = false })
        end
    end
    return o.corners
end

local function ensureBones(o, model)
    if not HAS_DRAWING then return o.bones end
    if not o.joints then
        o.joints = {}
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("Motor6D") and d.Part0 and d.Part1
               and d.Part0:IsA("BasePart") and d.Part1:IsA("BasePart")
               and BODY_PARTS[d.Part0.Name] and BODY_PARTS[d.Part1.Name] then
                o.joints[#o.joints + 1] = { d.Part0, d.Part1 }
            end
        end
    end
    while #o.bones < #o.joints do
        o.bones[#o.bones + 1] = makeDrawing("Line", { Thickness = 1.2, Visible = false })
    end
    return o.bones
end

local function hideAll(o)
    for _, k in ipairs({ "box", "fill", "name", "distance", "weapon", "healthBg", "health", "tracer", "headDot", "offscreenArrow", "offscreenDist" }) do
        if o[k] then o[k].Visible = false end
    end
    for _, l in ipairs(o.corners or {}) do l.Visible = false end
    for _, l in ipairs(o.bones or {}) do l.Visible = false end
end

local function boundingBox(model, cam, hrp)
    local ok, cf, size = pcall(model.GetBoundingBox, model)
    if not ok or size.Magnitude > 60 then cf, size = hrp.CFrame, Vector3.new(4, 6, 2) end
    local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
    for ix = -1, 1, 2 do
        for iy = -1, 1, 2 do
            for iz = -1, 1, 2 do
                local pt = cam:WorldToViewportPoint((cf * CFrame.new(
                    size.X / 2 * ix, size.Y / 2 * iy, size.Z / 2 * iz)).Position)
                if pt.Z <= 0 then return nil end
                if pt.X < minX then minX = pt.X end
                if pt.X > maxX then maxX = pt.X end
                if pt.Y < minY then minY = pt.Y end
                if pt.Y > maxY then maxY = pt.Y end
            end
        end
    end
    return minX, minY, maxX, maxY
end

local function renderOffscreenArrow(o, cam, vp, targetPos, color, dist)
    if not o.offscreenArrow then return end
    if dist > (Config.ESP.OffscreenMaxDist or 300) then
        o.offscreenArrow.Visible = false
        if o.offscreenDist then o.offscreenDist.Visible = false end
        return
    end
    local screen, onScreen = cam:WorldToViewportPoint(targetPos)
    if onScreen then
        o.offscreenArrow.Visible = false
        if o.offscreenDist then o.offscreenDist.Visible = false end
        return
    end
    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local dx, dy = screen.X - center.X, screen.Y - center.Y
    if screen.Z <= 0 then dx, dy = -dx, -dy end
    local dir = Vector2.new(dx, dy)
    if dir.Magnitude < 1 then
        o.offscreenArrow.Visible = false
        if o.offscreenDist then o.offscreenDist.Visible = false end
        return
    end
    dir = dir.Unit
    local margin = 60
    local halfW, halfH = vp.X / 2 - margin, vp.Y / 2 - margin
    local scale = math.min(halfW / math.max(math.abs(dir.X), 0.001), halfH / math.max(math.abs(dir.Y), 0.001))
    local edgePos = center + dir * scale
    local size = Config.ESP.OffscreenSize
    local perp = Vector2.new(-dir.Y, dir.X)
    local tip = edgePos + dir * size
    local baseL = edgePos - dir * (size * 0.4) + perp * (size * 0.5)
    local baseR = edgePos - dir * (size * 0.4) - perp * (size * 0.5)
    pcall(function()
        o.offscreenArrow.PointA = tip
        o.offscreenArrow.PointB = baseL
        o.offscreenArrow.PointC = baseR
        o.offscreenArrow.Color = color
        o.offscreenArrow.Visible = true
    end)
    if o.offscreenDist then
        o.offscreenDist.Visible = true
        o.offscreenDist.Text = string.format("%dm", math.floor(dist))
        o.offscreenDist.Position = edgePos - dir * (size + 12)
        o.offscreenDist.Color = color
    end
end

local function renderEntity(o, label, model, hum, hrp, cam, vp, color)
    local dist = (cam.CFrame.Position - hrp.Position).Magnitude
    local x0, y0, x1, y1
    if dist <= Config.ESP.MaxDist then
        x0, y0, x1, y1 = boundingBox(model, cam, hrp)
    end
    if not x0 or (y1 - y0) < 3 then
        hideAll(o)
        if Config.ESP.Offscreen then
            renderOffscreenArrow(o, cam, vp, hrp.Position, color, dist)
        end
        return
    end
    local margin = 60
    if x1 < -margin or x0 > vp.X + margin or y1 < -margin or y0 > vp.Y + margin then
        hideAll(o)
        if Config.ESP.Offscreen then
            renderOffscreenArrow(o, cam, vp, hrp.Position, color, dist)
        end
        return
    end
    local w, h = x1 - x0, y1 - y0
    local cx = (x0 + x1) / 2
    if o.offscreenArrow then o.offscreenArrow.Visible = false end
    if o.offscreenDist then o.offscreenDist.Visible = false end
    if Config.ESP.Box then
        if Config.ESP.BoxStyle == 1 then
            if o.box then
                o.box.Visible = true
                o.box.Position = Vector2.new(x0, y0)
                o.box.Size = Vector2.new(w, h)
                o.box.Color = color
            end
            for _, l in ipairs(o.corners or {}) do l.Visible = false end
        elseif o.box then
            o.box.Visible = false
        end
        if Config.ESP.BoxStyle == 2 then
            local corners = ensureCorners(o)
            local cl = math.min(math.max(8, math.min(w, h) * 0.25), math.min(w, h) * 0.4)
            local segs = {
                { x0, y0, x0 + cl, y0 }, { x0, y0, x0, y0 + cl },
                { x1, y0, x1 - cl, y0 }, { x1, y0, x1, y0 + cl },
                { x0, y1, x0 + cl, y1 }, { x0, y1, x0, y1 - cl },
                { x1, y1, x1 - cl, y1 }, { x1, y1, x1, y1 - cl },
            }
            for i = 1, 8 do
                local s = segs[i]
                local line = corners[i]
                if line then
                    line.From = Vector2.new(s[1], s[2])
                    line.To = Vector2.new(s[3], s[4])
                    line.Color = color
                    line.Visible = true
                end
            end
        end
    else
        if o.box then o.box.Visible = false end
        for _, l in ipairs(o.corners or {}) do l.Visible = false end
    end
    if o.fill then
        o.fill.Visible = Config.ESP.FillBox
        o.fill.Position = Vector2.new(x0, y0)
        o.fill.Size = Vector2.new(w, h)
        o.fill.Color = color
    end
    if Config.ESP.Skeleton and HAS_DRAWING then
        local bones = ensureBones(o, model)
        local used = 0
        for i, joint in ipairs(o.joints or {}) do
            local p0, p1 = joint[1], joint[2]
            if p0.Parent and p1.Parent then
                local a = cam:WorldToViewportPoint(p0.Position)
                local b = cam:WorldToViewportPoint(p1.Position)
                if a.Z > 0 and b.Z > 0 then
                    used = used + 1
                    local line = bones[used]
                    if line then
                        line.From = Vector2.new(a.X, a.Y)
                        line.To = Vector2.new(b.X, b.Y)
                        line.Color = color
                        line.Visible = true
                    end
                end
            end
        end
        for i = used + 1, #bones do bones[i].Visible = false end
    else
        for _, l in ipairs(o.bones or {}) do l.Visible = false end
    end
    if Config.ESP.HealthBar and hum.MaxHealth > 0 then
        local frac = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
        local barW = 3
        local barX = x0 - barW - 4
        if o.healthBg then
            o.healthBg.Visible = true
            o.healthBg.Position = Vector2.new(barX, y0)
            o.healthBg.Size = Vector2.new(barW, h)
        end
        if o.health then
            o.health.Visible = true
            o.health.Position = Vector2.new(barX, y0 + h * (1 - frac))
            o.health.Size = Vector2.new(barW, h * frac)
            o.health.Color = Color3.fromHSV(frac * 0.33, 1, 1)
        end
    else
        if o.healthBg then o.healthBg.Visible = false end
        if o.health then o.health.Visible = false end
    end
    local head = model:FindFirstChild("Head")
    if Config.ESP.HeadDot and o.headDot and head and head:IsA("BasePart") then
        local hp = cam:WorldToViewportPoint(head.Position)
        if hp.Z > 0 then
            o.headDot.Visible = true
            o.headDot.Position = Vector2.new(hp.X, hp.Y)
            o.headDot.Radius = math.clamp(h / 16, 2, 10)
            o.headDot.Color = color
        end
    elseif o.headDot then
        o.headDot.Visible = false
    end
    if o.name then
        o.name.Visible = Config.ESP.Name
        o.name.Text = label
        o.name.Position = Vector2.new(cx, y0 - 16)
        o.name.Color = color
    end
    if o.distance then
        o.distance.Visible = Config.ESP.Distance
        o.distance.Text = string.format("%dm", math.floor(dist))
        o.distance.Position = Vector2.new(cx, y1 + 2)
        o.distance.Color = color
    end
    local tool = Config.ESP.Weapon and model:FindFirstChildOfClass("Tool")
    if o.weapon then
        o.weapon.Visible = tool ~= nil
        if tool then
            o.weapon.Text = tool.Name
            o.weapon.Position = Vector2.new(cx, y1 + 16)
            o.weapon.Color = Color3.fromRGB(100, 180, 240)
        end
    end
    if o.tracer then
        local tracerOk = Config.ESP.Tracer and dist <= (Config.ESP.TracerMaxDist or 600)
        o.tracer.Visible = tracerOk
        if tracerOk then
            o.tracer.From = Vector2.new(vp.X / 2, vp.Y)
            o.tracer.To = Vector2.new(cx, y1)
            o.tracer.Color = color
        end
    end
end

local hlStore = {}
local function setHighlight(key, model, on, color, alpha)
    local h = hlStore[key]
    if on and model then
        if not h or not h.Parent then
            h = Instance.new("Highlight")
            h.FillTransparency = 1
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            local parent = getSafeHui() or CoreGui or PlayerGui
            if not parent then return end
            h.Parent = parent
            hlStore[key] = h
        end
        h.OutlineColor = color
        h.OutlineTransparency = alpha or Config.ESP.ChamsAlpha
        h.Adornee = model
        h.Enabled = true
    elseif h then
        h.Enabled = false
        h.Adornee = nil
    end
end

local function dropHighlight(key)
    local h = hlStore[key]
    if h then pcall(function() h:Destroy() end); hlStore[key] = nil end
end

local hiddenNameplates = {}
local function toggleNameplates(on)
    if on then
        for _, d in ipairs(Workspace:GetDescendants()) do
            if d:IsA("BillboardGui") and not hiddenNameplates[d] then
                local parent = d.Parent
                if parent and (parent:IsA("Model") or parent:IsA("BasePart")) then
                    d.Enabled = false
                    hiddenNameplates[d] = true
                end
            end
        end
    else
        for d in pairs(hiddenNameplates) do
            pcall(function() d.Enabled = true end)
            hiddenNameplates[d] = nil
        end
    end
end

local function updateESP()
    if not HAS_DRAWING then return end
    local vp = Camera.ViewportSize
    local camPos = Camera.CFrame.Position
    local plrColor = (COLORS[Config.ESP.ColorPreset] or COLORS[1])[2]
    local npcColor = (COLORS[Config.ESP.ColorPresetNPC] or COLORS[1])[2]
    local teamColor = (COLORS[Config.ESP.ColorPresetTeam] or COLORS[1])[2]
    local hlUsed = 0
    local chamsMaxDist = Config.ESP.ChamsMaxDist or 400
    if Config.ESP.Players and Config.ESP.Enabled then
        for plr, o in pairs(espObjects) do
            if not o or not o.box then
                o = createESPObjectSet()
                espObjects[plr] = o
            end
            local ch, hum, hrp = getChar(plr)
            local show = ch and (not Config.ESP.TeamCheck or isEnemy(plr))
            if show then
                local color = plrColor
                if Config.ESP.TeamCheck and not isEnemy(plr) then color = teamColor end
                renderEntity(o, plr.DisplayName, ch, hum, hrp, Camera, vp, color)
            else
                hideAll(o)
            end
            local dist = ch and hrp and (camPos - hrp.Position).Magnitude or math.huge
            if Config.ESP.Chams and show and dist <= chamsMaxDist and hlUsed < 30 then
                hlUsed = hlUsed + 1
                setHighlight(plr, ch, true, plrColor)
            else
                setHighlight(plr, nil, false)
            end
        end
    else
        for plr, o in pairs(espObjects) do
            hideAll(o)
            setHighlight(plr, nil, false)
        end
    end
    if Config.ESP.NPCs and Config.ESP.Enabled then
        for m in pairs(npcList) do
            if npcAllowed(m) then
                local hum = m:FindFirstChildOfClass("Humanoid")
                local hrp = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart or m:FindFirstChild("Head")
                if hum and hrp and hum.Health > 0 then
                    local o = npcObjects[m]
                    if not o then o = createESPObjectSet(); npcObjects[m] = o end
                    renderEntity(o, m.Name, m, hum, hrp, Camera, vp, npcColor)
                    local dist = (camPos - hrp.Position).Magnitude
                    if Config.ESP.Chams and dist <= chamsMaxDist and hlUsed < 30 then
                        hlUsed = hlUsed + 1
                        setHighlight(m, m, true, npcColor)
                    else
                        setHighlight(m, nil, false)
                    end
                else
                    if npcObjects[m] then hideAll(npcObjects[m]) end
                    setHighlight(m, nil, false)
                end
            else
                if npcObjects[m] then hideAll(npcObjects[m]) end
                setHighlight(m, nil, false)
            end
        end
    else
        for m, o in pairs(npcObjects) do
            hideAll(o)
            setHighlight(m, nil, false)
        end
    end
end

--====================================================
-- EFFECTS
--====================================================

local lightingOriginal = {}
local fogOriginal = {}

local function toggleFullbright(on)
    if on then
        if not lightingOriginal.saved then
            lightingOriginal = {
                Brightness = Lighting.Brightness,
                ClockTime = Lighting.ClockTime,
                Ambient = Lighting.Ambient,
                OutdoorAmbient = Lighting.OutdoorAmbient,
                GlobalShadows = Lighting.GlobalShadows,
                saved = true,
            }
        end
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.Ambient = Color3.fromRGB(200, 200, 200)
        Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
        Lighting.GlobalShadows = false
    elseif lightingOriginal.saved then
        Lighting.Brightness = lightingOriginal.Brightness
        Lighting.ClockTime = lightingOriginal.ClockTime
        Lighting.Ambient = lightingOriginal.Ambient
        Lighting.OutdoorAmbient = lightingOriginal.OutdoorAmbient
        Lighting.GlobalShadows = lightingOriginal.GlobalShadows
        lightingOriginal = {}
    end
end

local function toggleFog(on)
    if on then
        if not fogOriginal.saved then
            fogOriginal = {
                FogStart = Lighting.FogStart,
                FogEnd = Lighting.FogEnd,
                FogColor = Lighting.FogColor,
                saved = true,
            }
        end
        Lighting.FogEnd = 100
        Lighting.FogStart = 0
    elseif fogOriginal.saved then
        Lighting.FogStart = fogOriginal.FogStart
        Lighting.FogEnd = fogOriginal.FogEnd
        Lighting.FogColor = fogOriginal.FogColor
        fogOriginal = {}
    end
end

local fovOriginal = nil
local function updateFOV()
    if not Camera then return end
    if Config.Effects.FovEnabled then
        if not fovOriginal then fovOriginal = Camera.FieldOfView end
        Camera.FieldOfView = Config.Effects.FovValue
    elseif fovOriginal then
        Camera.FieldOfView = fovOriginal
        fovOriginal = nil
    end
end

local hiddenNVG = {}
local function toggleNoNVG(on)
    if on then
        for _, d in ipairs(LP:GetDescendants()) do
            if d:IsA("ScreenGui") or d:IsA("Frame") or d:IsA("ImageLabel") then
                local n = d.Name:lower()
                if n:find("nvg") or n:find("nightvision") or n:find("night_vision") then
                    d.Visible = false
                    hiddenNVG[d] = true
                end
            end
        end
    else
        for d in pairs(hiddenNVG) do
            pcall(function() d.Visible = true end)
            hiddenNVG[d] = nil
        end
    end
end

local function toggleThirdPerson(on)
    pcall(function()
        LP.CameraMode = on and Enum.CameraMode.Classic or Enum.CameraMode.LockFirstPerson
    end)
end

--====================================================
-- HUD OVERLAY
--====================================================

local overlayGui, crosshairGui, watermarkLabel, fpsLabel, lowHpVig
local fxLines = {}

local function buildOverlay()
    overlayGui = create("ScreenGui", {
        Name = "CRYPTIX_Overlay",
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        DisplayOrder = 999998,
    }, nil)
    attachGui(overlayGui)

    crosshairGui = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(22, 22),
        BackgroundTransparency = 1,
        Visible = false,
    }, overlayGui)

    fxLines.left  = create("Frame", { Size = UDim2.fromOffset(8, 2), Position = UDim2.new(0.5, -14, 0.5, -1), BackgroundColor3 = Theme.Text, BorderSizePixel = 0 }, crosshairGui)
    fxLines.right = create("Frame", { Size = UDim2.fromOffset(8, 2), Position = UDim2.new(0.5, 6, 0.5, -1),  BackgroundColor3 = Theme.Text, BorderSizePixel = 0 }, crosshairGui)
    fxLines.up    = create("Frame", { Size = UDim2.fromOffset(2, 8), Position = UDim2.new(0.5, -1, 0.5, -14), BackgroundColor3 = Theme.Text, BorderSizePixel = 0 }, crosshairGui)
    fxLines.down  = create("Frame", { Size = UDim2.fromOffset(2, 8), Position = UDim2.new(0.5, -1, 0.5, 6),  BackgroundColor3 = Theme.Text, BorderSizePixel = 0 }, crosshairGui)
    fxLines.dot   = create("Frame", { Size = UDim2.fromOffset(2, 2), Position = UDim2.new(0.5, -1, 0.5, -1), BackgroundColor3 = Theme.Text, BorderSizePixel = 0 }, crosshairGui)

    watermarkLabel = create("TextLabel", {
        Position = UDim2.fromOffset(14, 10),
        Size = UDim2.fromOffset(300, 20),
        BackgroundTransparency = 1,
        Text = "CRYPTIX // OBSIDIAN",
        TextColor3 = Theme.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextStrokeTransparency = 0.5,
    }, overlayGui)

    fpsLabel = create("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -18),
        Size = UDim2.fromOffset(400, 18),
        BackgroundTransparency = 1,
        Text = "60 FPS · 0 ms · 0 entities",
        TextColor3 = Theme.Accent,
        Font = Enum.Font.Code,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextStrokeTransparency = 0.4,
    }, overlayGui)

    lowHpVig = create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(200, 20, 20),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 999997,
    }, overlayGui)
    create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.4, 1),
            NumberSequenceKeypoint.new(1, 0.2),
        }),
        Rotation = 90,
    }, lowHpVig)
end

buildOverlay()

local function applyCrosshair()
    crosshairGui.Visible = Config.Effects.Crosshair
    local style = Config.Effects.CrosshairStyle
    fxLines.left.Visible  = style == 2
    fxLines.right.Visible = style == 2
    fxLines.up.Visible    = style == 2
    fxLines.down.Visible  = style == 2
    fxLines.dot.Visible   = style == 1
    crosshairGui.Size = style == 3 and UDim2.fromOffset(28, 28) or UDim2.fromOffset(22, 22)
end

local fpsDisplay = 60
local fpsCounter = 0
local lastFpsTime = os.clock()

--====================================================
-- OBSIDIAN GUI
--====================================================

local old = PlayerGui:FindFirstChild("CRYPTIX_OBSIDIAN")
if old then old:Destroy() end

local Screen = create("ScreenGui", {
    Name = "CRYPTIX_OBSIDIAN",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 100,
    Enabled = true,
}, PlayerGui)

local Main = create("Frame", {
    Size = UDim2.fromOffset(1120, 700),
    Position = UDim2.new(0.5, -560, 0.5, -350),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Visible = guiVisible,
}, Screen)

round(Main, 20)
outline(Main, Theme.Accent, 0.35)

create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 13, 39)),
        ColorSequenceKeypoint.new(0.5, Theme.Background),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(11, 8, 20)),
    }),
    Rotation = 35,
}, Main)

local Ambient = create("Frame", {
    Size = UDim2.fromOffset(450, 450),
    Position = UDim2.new(1, -320, 0, -250),
    BackgroundColor3 = Theme.Accent,
    BackgroundTransparency = 0.92,
    BorderSizePixel = 0,
}, Main)
round(Ambient, 250)

-- TITLEBAR

local Topbar = create("Frame", {
    Size = UDim2.new(1, 0, 0, 65),
    BackgroundColor3 = Theme.Sidebar,
    BackgroundTransparency = 0.1,
    BorderSizePixel = 0,
}, Main)

local Logo = panel(Topbar, UDim2.fromOffset(38, 38), UDim2.fromOffset(19, 13), Theme.Accent2)
create("UIGradient", {
    Color = ColorSequence.new(Theme.Accent, Theme.Accent2),
    Rotation = 135,
}, Logo)

local LogoText = text(Logo, "C", 22, UDim2.fromScale(0, 0), Enum.Font.GothamBlack)
LogoText.Size = UDim2.fromScale(1, 1)
LogoText.TextXAlignment = Enum.TextXAlignment.Center

text(Topbar, "CRYPTIX", 19, UDim2.fromOffset(68, 7), Enum.Font.GothamBlack)
text(Topbar, "O B S I D I A N", 9, UDim2.fromOffset(70, 32), Enum.Font.GothamBold, Theme.Accent)

local function windowButton(symbol, x, callback)
    local b = create("TextButton", {
        Size = UDim2.fromOffset(34, 34),
        Position = UDim2.new(1, x, 0, 15),
        BackgroundColor3 = Theme.Surface,
        Text = symbol,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 17,
        AutoButtonColor = false,
    }, Topbar)
    round(b, 9)
    b.MouseEnter:Connect(function() tween(b, { BackgroundColor3 = Theme.Hover }) end)
    b.MouseLeave:Connect(function() tween(b, { BackgroundColor3 = Theme.Surface }) end)
    b.MouseButton1Click:Connect(callback)
    return b
end

local minimized = false
windowButton("×", -49, function()
    guiVisible = false
    Config.Menu.Visible = false
    Main.Visible = false
    lockMouse()
end)
windowButton("−", -90, function()
    minimized = not minimized
    tween(Main, { Size = minimized and UDim2.fromOffset(1120, 65) or UDim2.fromOffset(1120, 700) }, 0.3)
end)

-- DRAGGING

local dragging, dragStart, originalPosition = false, nil, nil
Topbar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        originalPosition = Main.Position
    end
end)
UIS.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            originalPosition.X.Scale, originalPosition.X.Offset + delta.X,
            originalPosition.Y.Scale, originalPosition.Y.Offset + delta.Y
        )
    end
end)
UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)

-- SIDEBAR

local Sidebar = create("Frame", {
    Position = UDim2.fromOffset(0, 65),
    Size = UDim2.new(0, 215, 1, -65),
    BackgroundColor3 = Theme.Sidebar,
    BorderSizePixel = 0,
}, Main)

create("Frame", {
    Position = UDim2.fromOffset(214, 65),
    Size = UDim2.new(0, 1, 1, -65),
    BackgroundColor3 = Theme.Accent,
    BackgroundTransparency = 0.75,
    BorderSizePixel = 0,
}, Main)

text(Sidebar, "MAIN MENU", 10, UDim2.fromOffset(20, 23), Enum.Font.GothamBold, Theme.Muted)

local Navigation = create("Frame", {
    Position = UDim2.fromOffset(10, 55),
    Size = UDim2.new(1, -20, 0, 320),
    BackgroundTransparency = 1,
}, Sidebar)

create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, Navigation)

-- CONTENT

local Content = create("Frame", {
    Position = UDim2.fromOffset(230, 82),
    Size = UDim2.new(1, -250, 1, -105),
    BackgroundTransparency = 1,
}, Main)

local Pages = {}
local NavigationButtons = {}
local CurrentPage = nil

local function newPage(name)
    local page = create("ScrollingFrame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Accent,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.fromOffset(0, 0),
        Visible = false,
    }, Content)
    create("UIPadding", {
        PaddingRight = UDim.new(0, 12),
        PaddingBottom = UDim.new(0, 15),
    }, page)
    Pages[name] = page
    return page
end

local function setPage(name)
    if not Pages[name] then return end
    for pageName, page in pairs(Pages) do
        page.Visible = pageName == name
    end
    for pageName, item in pairs(NavigationButtons) do
        local active = pageName == name
        item.Indicator.Visible = active
        tween(item.Button, { BackgroundTransparency = active and 0.08 or 1 })
        tween(item.Title, { TextColor3 = active and Theme.Text or Theme.Muted })
        tween(item.Icon, { TextColor3 = active and Theme.Accent or Theme.Muted })
    end
    CurrentPage = name
end

local function nav(name, symbol)
    local b = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 45),
        BackgroundColor3 = Theme.Hover,
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, Navigation)
    round(b, 10)

    local indicator = create("Frame", {
        Position = UDim2.fromOffset(0, 10),
        Size = UDim2.fromOffset(3, 25),
        BackgroundColor3 = Theme.Accent,
        Visible = false,
    }, b)
    round(indicator, 5)

    local icon = text(b, symbol, 16, UDim2.fromOffset(12, 5), Enum.Font.GothamBold, Theme.Muted)
    icon.Size = UDim2.fromOffset(30, 35)
    icon.TextXAlignment = Enum.TextXAlignment.Center

    local title = text(b, name, 12, UDim2.fromOffset(52, 5), Enum.Font.GothamSemibold, Theme.Muted)
    title.Size = UDim2.new(1, -60, 0, 35)

    NavigationButtons[name] = { Button = b, Indicator = indicator, Title = title, Icon = icon }

    b.MouseEnter:Connect(function()
        if CurrentPage ~= name then tween(b, { BackgroundTransparency = 0.55 }) end
    end)
    b.MouseLeave:Connect(function()
        if CurrentPage ~= name then tween(b, { BackgroundTransparency = 1 }) end
    end)
    b.MouseButton1Click:Connect(function() setPage(name) end)
end

-- WIDGETS

local function makeToggle(parent, name, y, default, callback)
    local card = panel(parent, UDim2.new(1, -10, 0, 64), UDim2.fromOffset(5, y))
    text(card, name, 12, UDim2.fromOffset(16, 14), Enum.Font.GothamBold)

    local state = default
    local btn = create("TextButton", {
        Size = UDim2.fromOffset(48, 25),
        Position = UDim2.new(1, -65, 0.5, -12),
        BackgroundColor3 = state and Theme.Accent or Theme.Surface,
        Text = "", AutoButtonColor = false,
    }, card)
    round(btn, 20)

    local knob = create("Frame", {
        Size = UDim2.fromOffset(19, 19),
        Position = UDim2.fromOffset(state and 26 or 3, 3),
        BackgroundColor3 = Theme.Text, BorderSizePixel = 0,
    }, btn)
    round(knob, 20)

    btn.MouseButton1Click:Connect(function()
        state = not state
        tween(btn, { BackgroundColor3 = state and Theme.Accent or Theme.Surface })
        tween(knob, { Position = UDim2.fromOffset(state and 26 or 3, 3) })
        if callback then callback(state) end
        saveConfig()
    end)
end

local function makeSlider(parent, name, y, minV, maxV, step, default, callback, fmt)
    step = step or 1
    local card = panel(parent, UDim2.new(1, -10, 0, 72), UDim2.fromOffset(5, y))

    text(card, name, 12, UDim2.fromOffset(16, 10), Enum.Font.GothamBold)

    local valLbl = create("TextLabel", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -16, 0, 10),
        Size = UDim2.fromOffset(80, 20),
        BackgroundTransparency = 1,
        Text = fmt and fmt(default) or tostring(default),
        TextColor3 = Theme.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, card)

    local track = create("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 16, 1, -14),
        Size = UDim2.new(1, -32, 0, 6),
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
    }, card)
    round(track, 3)

    local fill = create("Frame", {
        Size = UDim2.new((default - minV) / (maxV - minV), 0, 1, 0),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
    }, track)
    round(fill, 3)

    local knob = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new((default - minV) / (maxV - minV), 0, 0.5, 0),
        Size = UDim2.fromOffset(14, 14),
        BackgroundColor3 = Theme.Text,
        BorderSizePixel = 0,
    }, track)
    round(knob, 7)

    local draggingS = false
    local function setFromX(x)
        local rel = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local v = minV + (maxV - minV) * rel
        v = math.clamp(math.floor(v / step + 0.5) * step, minV, maxV)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        knob.Position = UDim2.new(rel, 0, 0.5, 0)
        valLbl.Text = fmt and fmt(v) or tostring(v)
        if callback then callback(v) end
    end

    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            draggingS = true
            setFromX(i.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if draggingS and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            setFromX(i.Position.X)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            if draggingS then saveConfig() end
            draggingS = false
        end
    end)
end

local function makeCycle(parent, name, y, options, default, callback)
    local idx = 1
    for i, opt in ipairs(options) do
        if opt == default then idx = i; break end
    end

    local card = panel(parent, UDim2.new(1, -10, 0, 64), UDim2.fromOffset(5, y))
    text(card, name, 12, UDim2.fromOffset(16, 14), Enum.Font.GothamBold)

    local btn = create("TextButton", {
        Size = UDim2.fromOffset(120, 28),
        Position = UDim2.new(1, -135, 0.5, -14),
        BackgroundColor3 = Theme.Surface,
        Text = options[idx],
        TextColor3 = Theme.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = false,
    }, card)
    round(btn, 9)
    outline(btn, Theme.Accent, 0.7)

    btn.MouseEnter:Connect(function() tween(btn, { BackgroundColor3 = Theme.Hover }) end)
    btn.MouseLeave:Connect(function() tween(btn, { BackgroundColor3 = Theme.Surface }) end)

    btn.MouseButton1Click:Connect(function()
        idx = idx % #options + 1
        btn.Text = options[idx]
        if callback then callback(options[idx]) end
        saveConfig()
    end)
end

--====================================================
-- PAGES
--====================================================

local Dashboard = newPage("Dashboard")
text(Dashboard, "Dashboard", 29, UDim2.fromOffset(5, 5), Enum.Font.GothamBlack)
text(Dashboard, "Your personal digital environment.", 12, UDim2.fromOffset(7, 45), Enum.Font.Gotham, Theme.Muted)

local Hero = panel(Dashboard, UDim2.new(1, -10, 0, 155), UDim2.fromOffset(5, 88))
create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(66, 34, 103)),
        ColorSequenceKeypoint.new(0.6, Color3.fromRGB(35, 20, 55)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(17, 13, 28)),
    }),
    Rotation = 10,
}, Hero)
text(Hero, "WELCOME BACK", 10, UDim2.fromOffset(22, 18), Enum.Font.GothamBold, Theme.Accent)
text(Hero, "Enter the CRYPTIX universe.", 25, UDim2.fromOffset(21, 46), Enum.Font.GothamBlack)
text(Hero, "RightShift toggles this window.", 12, UDim2.fromOffset(23, 88), Enum.Font.Gotham, Color3.fromRGB(202, 186, 219))

local function statCard(name, value, symbol, x, color)
    local card = panel(Dashboard, UDim2.new(1/3, -12, 0, 108), UDim2.new(x, 5, 0, 258))
    text(card, symbol, 21, UDim2.fromOffset(14, 10), Enum.Font.GothamBold, Theme.Accent)
    text(card, name, 9, UDim2.fromOffset(14, 46), Enum.Font.GothamBold, Theme.Muted)
    text(card, value, 16, UDim2.fromOffset(14, 66), Enum.Font.GothamBold, color or Theme.Text)
    return card
end

statCard("ACCOUNT", LP.DisplayName, "◈", 0)
statCard("INTERFACE", "OBSIDIAN", "✦", 1/3)
statCard("SYSTEM", "OPERATIONAL", "●", 2/3, Theme.Green)

local Activity = panel(Dashboard, UDim2.new(1, -10, 0, 130), UDim2.fromOffset(5, 382))
text(Activity, "SYSTEM ACTIVITY", 11, UDim2.fromOffset(17, 12), Enum.Font.GothamBold)
text(Activity, "CRYPTIX OBSIDIAN initialized.", 12, UDim2.fromOffset(17, 45), Enum.Font.Gotham, Theme.Muted)
text(Activity, "●  Drawing API: " .. (HAS_DRAWING and "active" or "missing — ESP limited"), 10, UDim2.fromOffset(17, 78), Enum.Font.GothamMedium, HAS_DRAWING and Theme.Green or Theme.Red)

-- ESP PAGE

local ESPS = newPage("ESP")
text(ESPS, "ESP", 29, UDim2.fromOffset(5, 5), Enum.Font.GothamBlack)
text(ESPS, "Player & NPC visuals.", 12, UDim2.fromOffset(7, 45), Enum.Font.Gotham, Theme.Muted)

local espY = 88
makeToggle(ESPS, "ESP Enabled", espY, Config.ESP.Enabled, function(v) Config.ESP.Enabled = v end); espY += 74
makeToggle(ESPS, "Show Players", espY, Config.ESP.Players, function(v) Config.ESP.Players = v end); espY += 74
makeToggle(ESPS, "Show NPCs (bots)", espY, Config.ESP.NPCs, function(v) Config.ESP.NPCs = v end); espY += 74
makeToggle(ESPS, "BRM5: only 'Male' models", espY, Config.ESP.MaleOnly, function(v) Config.ESP.MaleOnly = v end); espY += 74
makeToggle(ESPS, "Team check", espY, Config.ESP.TeamCheck, function(v) Config.ESP.TeamCheck = v end); espY += 74

makeToggle(ESPS, "Box", espY, Config.ESP.Box, function(v) Config.ESP.Box = v end); espY += 74
makeCycle(ESPS, "Box style", espY, { "Full", "Corners" }, Config.ESP.BoxStyle == 1 and "Full" or "Corners", function(v) Config.ESP.BoxStyle = v == "Full" and 1 or 2 end); espY += 74
makeToggle(ESPS, "Fill box", espY, Config.ESP.FillBox, function(v) Config.ESP.FillBox = v end); espY += 74
makeToggle(ESPS, "Skeleton", espY, Config.ESP.Skeleton, function(v) Config.ESP.Skeleton = v end); espY += 74
makeToggle(ESPS, "Health bar", espY, Config.ESP.HealthBar, function(v) Config.ESP.HealthBar = v end); espY += 74
makeToggle(ESPS, "Name", espY, Config.ESP.Name, function(v) Config.ESP.Name = v end); espY += 74
makeToggle(ESPS, "Distance", espY, Config.ESP.Distance, function(v) Config.ESP.Distance = v end); espY += 74
makeToggle(ESPS, "Weapon", espY, Config.ESP.Weapon, function(v) Config.ESP.Weapon = v end); espY += 74
makeToggle(ESPS, "Head dot", espY, Config.ESP.HeadDot, function(v) Config.ESP.HeadDot = v end); espY += 74
makeToggle(ESPS, "Tracer", espY, Config.ESP.Tracer, function(v) Config.ESP.Tracer = v end); espY += 74
makeSlider(ESPS, "Tracer max dist", espY, 100, 2000, 50, Config.ESP.TracerMaxDist,
    function(v) Config.ESP.TracerMaxDist = v end,
    function(v) return v .. "m" end); espY += 82

makeToggle(ESPS, "Chams (Highlight)", espY, Config.ESP.Chams, function(v) Config.ESP.Chams = v end); espY += 74
makeSlider(ESPS, "Chams transparency", espY, 0, 1, 0.05, Config.ESP.ChamsAlpha,
    function(v) Config.ESP.ChamsAlpha = v end,
    function(v) return string.format("%.0f%%", v * 100) end); espY += 82
makeSlider(ESPS, "Chams max dist", espY, 50, 2000, 50, Config.ESP.ChamsMaxDist,
    function(v) Config.ESP.ChamsMaxDist = v end,
    function(v) return v .. "m" end); espY += 82

makeToggle(ESPS, "Off-screen arrows", espY, Config.ESP.Offscreen, function(v) Config.ESP.Offscreen = v end); espY += 74
makeSlider(ESPS, "Offscreen max dist", espY, 50, 2000, 50, Config.ESP.OffscreenMaxDist,
    function(v) Config.ESP.OffscreenMaxDist = v end,
    function(v) return v .. "m" end); espY += 82
makeSlider(ESPS, "Arrow size", espY, 8, 32, 1, Config.ESP.OffscreenSize,
    function(v) Config.ESP.OffscreenSize = v end,
    function(v) return v .. "px" end); espY += 82

makeSlider(ESPS, "Max distance", espY, 100, 5000, 50, Config.ESP.MaxDist,
    function(v) Config.ESP.MaxDist = v end,
    function(v) return v .. "m" end); espY += 82

makeCycle(ESPS, "Player color", espY, COLOR_NAMES, COLOR_NAMES[Config.ESP.ColorPreset], function(v)
    for i, n in ipairs(COLOR_NAMES) do if n == v then Config.ESP.ColorPreset = i; break end end
end); espY += 74
makeCycle(ESPS, "NPC color", espY, COLOR_NAMES, COLOR_NAMES[Config.ESP.ColorPresetNPC], function(v)
    for i, n in ipairs(COLOR_NAMES) do if n == v then Config.ESP.ColorPresetNPC = i; break end end
end); espY += 74
makeCycle(ESPS, "Team color", espY, COLOR_NAMES, COLOR_NAMES[Config.ESP.ColorPresetTeam], function(v)
    for i, n in ipairs(COLOR_NAMES) do if n == v then Config.ESP.ColorPresetTeam = i; break end end
end); espY += 74

makeToggle(ESPS, "Hide built-in nameplates", espY, Config.ESP.HideNameplates, function(v)
    Config.ESP.HideNameplates = v
    toggleNameplates(v)
end); espY += 74

-- EFFECTS PAGE

local FXS = newPage("Effects")
text(FXS, "Effects", 29, UDim2.fromOffset(5, 5), Enum.Font.GothamBlack)
text(FXS, "Lighting, camera, HUD.", 12, UDim2.fromOffset(7, 45), Enum.Font.Gotham, Theme.Muted)

local fxY = 88
makeToggle(FXS, "Fullbright", fxY, Config.Effects.Fullbright, function(v)
    Config.Effects.Fullbright = v; toggleFullbright(v)
end); fxY += 74
makeToggle(FXS, "Fog", fxY, Config.Effects.FogEnabled, function(v)
    Config.Effects.FogEnabled = v; toggleFog(v)
end); fxY += 74

makeToggle(FXS, "Custom FOV", fxY, Config.Effects.FovEnabled, function(v)
    Config.Effects.FovEnabled = v; updateFOV()
end); fxY += 74
makeSlider(FXS, "FOV value", fxY, 40, 120, 1, Config.Effects.FovValue,
    function(v) Config.Effects.FovValue = v; updateFOV() end,
    function(v) return tostring(v) end); fxY += 82
makeToggle(FXS, "Force third person", fxY, Config.Effects.ForceThirdPerson, function(v)
    Config.Effects.ForceThirdPerson = v; toggleThirdPerson(v)
end); fxY += 74

makeToggle(FXS, "Crosshair", fxY, Config.Effects.Crosshair, function(v)
    Config.Effects.Crosshair = v; applyCrosshair()
    hideGameCrosshair(Config.Effects.Crosshair and Config.Effects.HideGameCrosshair)
end); fxY += 74
makeCycle(FXS, "Crosshair style", fxY, { "Dot", "Cross", "Circle" },
    ({ "Dot", "Cross", "Circle" })[Config.Effects.CrosshairStyle] or "Cross",
    function(v)
        local map = { Dot = 1, Cross = 2, Circle = 3 }
        Config.Effects.CrosshairStyle = map[v] or 2
        applyCrosshair()
    end); fxY += 74
makeToggle(FXS, "Hide game crosshair", fxY, Config.Effects.HideGameCrosshair, function(v)
    Config.Effects.HideGameCrosshair = v
    hideGameCrosshair(Config.Effects.Crosshair and v)
end); fxY += 74
makeToggle(FXS, "Watermark", fxY, Config.Effects.Watermark, function(v) Config.Effects.Watermark = v end); fxY += 74
makeToggle(FXS, "FPS counter", fxY, Config.Effects.FPSCounter, function(v) Config.Effects.FPSCounter = v end); fxY += 74
makeToggle(FXS, "Ping counter", fxY, Config.Effects.PingCounter, function(v) Config.Effects.PingCounter = v end); fxY += 74
makeToggle(FXS, "No NVG overlay", fxY, Config.Effects.NoNVG, function(v)
    Config.Effects.NoNVG = v; toggleNoNVG(v)
end); fxY += 74
makeToggle(FXS, "Low HP Vignette", fxY, Config.Effects.LowHPVignette, function(v) Config.Effects.LowHPVignette = v end); fxY += 74
makeSlider(FXS, "Low HP threshold", fxY, 0.1, 0.8, 0.05, Config.Effects.LowHPThreshold,
    function(v) Config.Effects.LowHPThreshold = v end,
    function(v) return string.format("%.0f%%", v * 100) end); fxY += 82

-- WEATHER PAGE

local WS = newPage("Weather")
text(WS, "Weather", 29, UDim2.fromOffset(5, 5), Enum.Font.GothamBlack)
text(WS, "Atmosphere & sky.", 12, UDim2.fromOffset(7, 45), Enum.Font.Gotham, Theme.Muted)

local wY = 88
makeToggle(WS, "Enable Weather", wY, Config.Weather.Weather, function(v)
    Config.Weather.Weather = v
    if v then Weather.enable() else Weather.disable() end
end); wY += 74
makeCycle(WS, "Weather Type", wY, { "Rain", "Snow", "BloodMoon", "Off" },
    Config.Weather.WeatherType, function(v) Weather.setType(v) end); wY += 74
makeSlider(WS, "Intensity", wY, 0.15, 2.0, 0.05, Config.Weather.WeatherIntensity,
    function(v) Weather.setIntensity(v) end,
    function(v) return string.format("%.2f", v) end); wY += 82
makeSlider(WS, "Sound volume", wY, 0, 1, 0.05, Config.Weather.WeatherSoundVolume,
    function(v) Weather.setSoundVolume(v) end,
    function(v) return string.format("%.0f%%", v * 100) end); wY += 82
makeToggle(WS, "Mood lighting", wY, Config.Weather.WeatherMood, function(v) Weather.toggleMood(v) end); wY += 74

makeToggle(WS, "Storm mode", wY, Config.Weather.WeatherStorm, function(v) Weather.toggleStorm(v) end); wY += 74
makeToggle(WS, "Storm flash", wY, Config.Weather.WeatherStormFlash, function(v) Config.Weather.WeatherStormFlash = v end); wY += 74
makeSlider(WS, "Storm min interval", wY, 1, 30, 1, Config.Weather.WeatherStormMin,
    function(v) Config.Weather.WeatherStormMin = v end,
    function(v) return v .. "s" end); wY += 82
makeSlider(WS, "Storm variance", wY, 0, 30, 1, Config.Weather.WeatherStormVar,
    function(v) Config.Weather.WeatherStormVar = v end,
    function(v) return v .. "s" end); wY += 82

makeToggle(WS, "Meteors", wY, Config.Weather.WeatherMeteors, function(v) Weather.toggleMeteors(v) end); wY += 74
makeSlider(WS, "Meteor rate", wY, 0.25, 3, 0.05, Config.Weather.WeatherMeteorRate,
    function(v) Config.Weather.WeatherMeteorRate = v end,
    function(v) return string.format("%.2fx", v) end); wY += 82
makeToggle(WS, "Shooting stars", wY, Config.Weather.WeatherShootingStars, function(v) Weather.toggleShootingStars(v) end); wY += 74
makeSlider(WS, "Star rate", wY, 0.25, 3, 0.05, Config.Weather.WeatherStarRate,
    function(v) Config.Weather.WeatherStarRate = v end,
    function(v) return string.format("%.2fx", v) end); wY += 82

makeCycle(WS, "Skybox preset", wY, { "Off", "Space", "Sunset", "Clouds", "Storm", "Winter", "Vaporwave" },
    Config.Weather.SkyboxPreset, function(v) Weather.setSkybox(v) end); wY += 74
makeToggle(WS, "Hide celestial bodies", wY, Config.Weather.SkyboxHideCelestial, function(v) Weather.toggleCelestial(v) end); wY += 74

makeToggle(WS, "God rays", wY, Config.Weather.WeatherGodRays, function(v) Weather.toggleGodRays(v) end); wY += 74

-- SETTINGS PAGE

local Settings = newPage("Settings")
text(Settings, "Settings", 29, UDim2.fromOffset(5, 5), Enum.Font.GothamBlack)
text(Settings, "Config & interface.", 12, UDim2.fromOffset(7, 45), Enum.Font.Gotham, Theme.Muted)

local setY = 88

local SaveCard = panel(Settings, UDim2.new(1, -10, 0, 92), UDim2.fromOffset(5, setY))
text(SaveCard, "CONFIG", 10, UDim2.fromOffset(16, 10), Enum.Font.GothamBold, Theme.Muted)
local SaveBtn = create("TextButton", {
    Size = UDim2.fromOffset(140, 34),
    Position = UDim2.fromOffset(16, 40),
    BackgroundColor3 = Theme.Accent,
    Text = "Save Now",
    TextColor3 = Theme.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    AutoButtonColor = false,
}, SaveCard)
round(SaveBtn, 9)
SaveBtn.MouseButton1Click:Connect(function() saveConfig() end)

local ResetBtn = create("TextButton", {
    Size = UDim2.fromOffset(140, 34),
    Position = UDim2.fromOffset(170, 40),
    BackgroundColor3 = Color3.fromRGB(180, 50, 90),
    Text = "Reset File",
    TextColor3 = Theme.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    AutoButtonColor = false,
}, SaveCard)
round(ResetBtn, 9)
ResetBtn.MouseButton1Click:Connect(function()
    if typeof(delfile) == "function" then pcall(function() delfile(CONFIG_FILE) end) end
end)
setY += 102

local KeybindCard = panel(Settings, UDim2.new(1, -10, 0, 76), UDim2.fromOffset(5, setY))
text(KeybindCard, "TOGGLE KEY", 10, UDim2.fromOffset(16, 10), Enum.Font.GothamBold, Theme.Muted)
text(KeybindCard, "RightShift", 14, UDim2.fromOffset(16, 34), Enum.Font.GothamBold, Theme.Accent)
setY += 86

local ThemeCard = panel(Settings, UDim2.new(1, -10, 0, 105), UDim2.fromOffset(5, setY))
text(ThemeCard, "ACCENT COLOR", 10, UDim2.fromOffset(16, 10), Enum.Font.GothamBold, Theme.Muted)

local colors = {
    { "Purple", Color3.fromRGB(165, 91, 255) },
    { "Blue",   Color3.fromRGB(75, 135, 255) },
    { "Pink",   Color3.fromRGB(255, 91, 190) },
    { "Red",    Color3.fromRGB(255, 85, 110) },
}
for i, data in ipairs(colors) do
    local button = create("TextButton", {
        Size = UDim2.fromOffset(35, 35),
        Position = UDim2.fromOffset(16 + (i - 1) * 53, 48),
        BackgroundColor3 = data[2],
        Text = "",
        AutoButtonColor = false,
    }, ThemeCard)
    round(button, 11)
    outline(button, Theme.Text, 0.6)
    button.MouseButton1Click:Connect(function()
        Theme.Accent = data[2]
        for _, item in pairs(NavigationButtons) do
            item.Indicator.BackgroundColor3 = Theme.Accent
            item.Icon.TextColor3 = Theme.Accent
        end
        Logo.BackgroundColor3 = Theme.Accent
        Ambient.BackgroundColor3 = Theme.Accent
    end)
end

-- ABOUT PAGE

local About = newPage("About")
text(About, "About CRYPTIX", 29, UDim2.fromOffset(5, 5), Enum.Font.GothamBlack)

local AboutPanel = panel(About, UDim2.new(1, -10, 0, 220), UDim2.fromOffset(5, 90))
text(AboutPanel, "C", 75, UDim2.fromOffset(25, 30), Enum.Font.GothamBlack, Theme.Accent)
text(AboutPanel, "CRYPTIX", 24, UDim2.fromOffset(130, 48), Enum.Font.GothamBlack)
text(AboutPanel, "OBSIDIAN INTERFACE", 10, UDim2.fromOffset(132, 83), Enum.Font.GothamBold, Theme.Accent)
text(AboutPanel, "VERSION       3.0\nPLATFORM      ROBLOX\nDESIGN         PURPLE GLASS", 11, UDim2.fromOffset(25, 140), Enum.Font.GothamMedium, Theme.Muted)

-- NAV INITIALIZATION

nav("Dashboard", "⌂")
nav("ESP", "◉")
nav("Effects", "✦")
nav("Weather", "☁")
nav("Settings", "⚙")
nav("About", "◈")

-- PROFILE

local Profile = panel(Sidebar, UDim2.new(1, -22, 0, 75), UDim2.new(0, 11, 1, -92))
local Avatar = panel(Profile, UDim2.fromOffset(40, 40), UDim2.fromOffset(10, 17), Theme.Accent2)
local AvatarLetter = text(Avatar, string.sub(LP.DisplayName, 1, 1):upper(), 18, UDim2.fromOffset(0, 0), Enum.Font.GothamBlack)
AvatarLetter.Size = UDim2.fromScale(1, 1)
AvatarLetter.TextXAlignment = Enum.TextXAlignment.Center
text(Profile, LP.DisplayName, 11, UDim2.fromOffset(60, 15), Enum.Font.GothamBold)
text(Profile, "NEXUS MEMBER", 8, UDim2.fromOffset(60, 38), Enum.Font.GothamBold, Theme.Accent)

--====================================================
-- TOGGLE KEYBIND (RightShift) — first-person safe
--====================================================

UIS.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Config.Menu.Keybind then
        guiVisible = not guiVisible
        Config.Menu.Visible = guiVisible
        Screen.Enabled = true
        Main.Visible = guiVisible
        if guiVisible then
            unlockMouse()
            UIS.MouseIconEnabled = true
        else
            lockMouse()
        end
    end
end)

--====================================================
-- INITIALIZE
--====================================================

setPage("Dashboard")

Main.Size = UDim2.fromOffset(1080, 670)
tween(Main, { Size = UDim2.fromOffset(1120, 700) }, 0.5)

applyCrosshair()
if guiVisible then unlockMouse() end
if Config.Effects.Crosshair and Config.Effects.HideGameCrosshair then
    task.delay(0.5, function() hideGameCrosshair(true) end)
end
if Config.Weather.Weather then Weather.enable() end
if Config.ESP.HideNameplates then task.delay(0.5, function() toggleNameplates(true) end) end

--====================================================
-- MAIN LOOP
--====================================================

RunService.RenderStepped:Connect(function()
    fpsCounter = fpsCounter + 1
    local now = os.clock()
    if now - lastFpsTime >= 1 then
        fpsDisplay = math.floor(fpsCounter / (now - lastFpsTime) + 0.5)
        fpsCounter = 0
        lastFpsTime = now
    end

    local cam = Workspace.CurrentCamera
    if not cam then return end
    Camera = cam

    pcall(updateESP)
    pcall(updateFOV)

    if watermarkLabel and fpsLabel then
        watermarkLabel.Visible = Config.Effects.Watermark
        local show = Config.Effects.FPSCounter or Config.Effects.PingCounter
        fpsLabel.Visible = show
        if show then
            local n = 0
            for _ in pairs(espObjects) do n = n + 1 end
            for _ in pairs(npcList) do n = n + 1 end
            local parts = {}
            if Config.Effects.FPSCounter then table.insert(parts, string.format("%d FPS", fpsDisplay)) end
            if Config.Effects.PingCounter then table.insert(parts, string.format("%d ms", getPing())) end
            table.insert(parts, string.format("%d entities", n))
            fpsLabel.Text = table.concat(parts, "  ·  ")
        end
    end

    if lowHpVig then
        if Config.Effects.LowHPVignette then
            local ch = LP.Character
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            if hum and hum.MaxHealth > 0 then
                local ratio = hum.Health / hum.MaxHealth
                if ratio < Config.Effects.LowHPThreshold then
                    lowHpVig.Visible = true
                    lowHpVig.BackgroundTransparency = math.clamp(0.7 - (ratio * 0.5), 0.3, 1)
                else
                    lowHpVig.Visible = false
                end
            else
                lowHpVig.Visible = false
            end
        else
            lowHpVig.Visible = false
        end
    end
end)

--====================================================
-- UNLOAD
--====================================================

local function unload()
    Weather.disable()
    hideGameCrosshair(false)
    lockMouse()
    saveConfig()
    if Screen then pcall(function() Screen:Destroy() end) end
    if overlayGui then pcall(function() overlayGui:Destroy() end) end
    for _, d in ipairs(allDrawings) do removeDrawing(d) end
    allDrawings = {}
    for plr in pairs(espObjects) do dropHighlight(plr) end
    for m in pairs(npcObjects) do dropHighlight(m) end
    toggleNameplates(false)
    toggleFullbright(false)
    toggleFog(false)
    toggleNoNVG(false)
    if fovOriginal and Camera then Camera.FieldOfView = fovOriginal end
    if getgenv then getgenv().CRYPTIX_UNLOAD = nil end
end
if getgenv then getgenv().CRYPTIX_UNLOAD = unload end

task.spawn(function()
    while Screen and Screen.Parent do
        task.wait(15)
        saveConfig()
    end
end)

print("====================================")
print("       CRYPTIX // OBSIDIAN")
print("       VERSION 3.0")
print("       RightShift = toggle GUI")
print("====================================")
