--!nocheck
-- ╔════════════════════════════════════════════════════════════════════╗
-- ║  CRYPTIX BRM5 — ESP & Effects v2.3                                 ║
-- ║  Toggle menu: RightShift · Cursor unlocks when GUI opens           ║
-- ║  Config auto-save · FPS/MS counter · No loading screen             ║
-- ╚════════════════════════════════════════════════════════════════════╝

if getgenv and getgenv().CRYPTIX_V2_UNLOAD then
    pcall(getgenv().CRYPTIX_V2_UNLOAD)
end

-- ════════════════════════════════════════════════════════════════════
--  SERVICES
-- ════════════════════════════════════════════════════════════════════

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local Stats = game:GetService("Stats")

local LP = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local HAS_DRAWING = typeof(Drawing) == "table" or typeof(Drawing) == "userdata"
local IS_PC = UIS.MouseEnabled and UIS.KeyboardEnabled

-- ════════════════════════════════════════════════════════════════════
--  CONFIG
-- ════════════════════════════════════════════════════════════════════

local Config = {
    ESP = {
        Enabled    = true,
        Players    = true,
        NPCs       = true,
        MaleOnly   = true,
        TeamCheck  = true,
        MaxDist    = 1500,

        Box        = true,
        BoxStyle   = 2,
        FillBox    = false,

        Skeleton   = true,
        HealthBar  = true,
        Name       = true,
        Distance   = true,
        Weapon     = true,
        Tracer     = false,
        Chams      = true,
        ChamsAlpha = 0.30,
        HeadDot    = false,
        Offscreen  = true,
        OffscreenSize = 16,
        HideNameplates = false,

        ColorPreset      = 1,
        ColorPresetNPC   = 5,
        ColorPresetTeam  = 3,
    },
    Effects = {
        Fullbright    = false,
        FogEnabled    = false,
        FogDensity    = 0.5,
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
    },
    Menu = {
        Keybind = Enum.KeyCode.RightShift,
        Visible = true,
    },
}

-- ════════════════════════════════════════════════════════════════════
--  CONFIG PERSISTENCE
-- ════════════════════════════════════════════════════════════════════

local CONFIG_FILE = "cryptix_brm5_config.json"

local function encodeConfig()
    local out = {}
    for group, values in pairs(Config) do
        if type(values) == "table" then
            out[group] = {}
            for k, v in pairs(values) do
                if typeof(v) == "EnumItem" then
                    out[group][k] = "E|" .. v.EnumType.Name .. "|" .. v.Name
                elseif typeof(v) == "Color3" then
                    out[group][k] = "C|" .. v.R .. "|" .. v.G .. "|" .. v.B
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
                if type(v) == "string" then
                    if v:sub(1, 2) == "E|" then
                        local parts = string.split(v, "|")
                        local ok, ev = pcall(function() return Enum[parts[2]][parts[3]] end)
                        if ok and ev then Config[group][k] = ev end
                    elseif v:sub(1, 2) == "C|" then
                        local parts = string.split(v, "|")
                        local r, g, b = tonumber(parts[2]), tonumber(parts[3]), tonumber(parts[4])
                        if r and g and b then Config[group][k] = Color3.new(r, g, b) end
                    end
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

-- ════════════════════════════════════════════════════════════════════
--  COLOR PRESETS
-- ════════════════════════════════════════════════════════════════════

local COLORS = {
    { "Purple", Color3.fromRGB(180, 160, 255) },
    { "Red",    Color3.fromRGB(255, 70, 70)   },
    { "Blue",   Color3.fromRGB(100, 180, 240) },
    { "Green",  Color3.fromRGB(80, 220, 120)  },
    { "Orange", Color3.fromRGB(255, 160, 60)  },
    { "Cyan",   Color3.fromRGB(70, 200, 255)  },
    { "Pink",   Color3.fromRGB(255, 100, 200) },
    { "White",  Color3.fromRGB(240, 240, 245) },
    { "Yellow", Color3.fromRGB(255, 230, 80)  },
    { "Lime",   Color3.fromRGB(160, 255, 80)  },
    { "Gold",   Color3.fromRGB(255, 200, 50)  },
    { "Magenta", Color3.fromRGB(255, 50, 255) },
    { "Teal",   Color3.fromRGB(60, 220, 200)  },
    { "Coral",  Color3.fromRGB(255, 120, 110) },
}
local COLOR_NAMES = {}
for i, c in ipairs(COLORS) do COLOR_NAMES[i] = c[1] end

-- ════════════════════════════════════════════════════════════════════
--  UTILS
-- ════════════════════════════════════════════════════════════════════

local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end

local function corner(o, r)
    new("UICorner", { CornerRadius = UDim.new(0, r or 6) }, o)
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

local function attachGui(sg)
    local parented = false
    if typeof(gethui) == "function" then
        local ok = pcall(function() sg.Parent = gethui() end)
        if ok and sg.Parent then parented = true end
    end
    if not parented then
        local ok = pcall(function() sg.Parent = CoreGui end)
        if ok and sg.Parent then parented = true end
    end
    if not parented then
        local pg = LP:FindFirstChildOfClass("PlayerGui")
        if not pg then pcall(function() pg = LP:WaitForChild("PlayerGui", 3) end) end
        if pg then
            local ok = pcall(function() sg.Parent = pg end)
            if ok and sg.Parent then parented = true end
        end
    end
    return parented
end

-- ════════════════════════════════════════════════════════════════════
--  MOUSE UNLOCK (cursor free when GUI open)
-- ════════════════════════════════════════════════════════════════════

local guiVisible = Config.Menu.Visible
local origMouseBehavior = nil
local origMouseIcon = nil
local mouseBindName = "CRYPTIX_MouseEnforce"
local mouseBound = false

local function unlockMouse()
    if not IS_PC then return end
    if origMouseBehavior == nil then
        origMouseBehavior = UIS.MouseBehavior
        origMouseIcon = UIS.MouseIconEnabled
    end
    pcall(function()
        UIS.MouseBehavior = Enum.MouseBehavior.Default
        UIS.MouseIconEnabled = true
    end)
    if not mouseBound then
        pcall(function()
            RunService:BindToRenderStep(mouseBindName, Enum.RenderPriority.Last.Value + 100, function()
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

-- ════════════════════════════════════════════════════════════════════
--  DRAWING POOL
-- ════════════════════════════════════════════════════════════════════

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

-- ════════════════════════════════════════════════════════════════════
--  HIDE GAME CROSSHAIR (BRM5 built-in)
-- ════════════════════════════════════════════════════════════════════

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
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return end

    if on then
        for _, d in ipairs(pg:GetDescendants()) do
            if isCrosshairElement(d) and not hiddenCrosshair[d] then
                pcall(function() d.Visible = false end)
                hiddenCrosshair[d] = true
            end
        end
        if not crosshairWatcher then
            crosshairWatcher = pg.DescendantAdded:Connect(function(d)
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

-- ════════════════════════════════════════════════════════════════════
--  ENTITY TRACKING
-- ════════════════════════════════════════════════════════════════════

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
            if npcObjects[model] then
                for _, d in pairs(npcObjects[model]) do removeDrawing(d) end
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
    if espObjects[p] then
        for _, d in pairs(espObjects[p]) do removeDrawing(d) end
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

-- ════════════════════════════════════════════════════════════════════
--  ESP ENGINE
-- ════════════════════════════════════════════════════════════════════

local function createESPObjectSet()
    local o = {}
    if not HAS_DRAWING then return o end
    o.box       = makeDrawing("Square", { Thickness = 1.5, Filled = false, Visible = false })
    o.fill      = makeDrawing("Square", { Thickness = 0, Filled = true, Transparency = 0.85, Visible = false })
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
               and d.Part0:IsA("BasePart") and d.Part1:IsA("BasePart") then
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
    local screen, onScreen = cam:WorldToViewportPoint(targetPos)
    if onScreen then
        o.offscreenArrow.Visible = false
        if o.offscreenDist then o.offscreenDist.Visible = false end
        return
    end

    local center = Vector2.new(vp.X / 2, vp.Y / 2)
    local dir = Vector2.new(screen.X - center.X, screen.Y - center.Y)
    if dir.Magnitude < 1 then
        o.offscreenArrow.Visible = false
        if o.offscreenDist then o.offscreenDist.Visible = false end
        return
    end
    dir = dir.Unit

    local margin = 40
    local halfW, halfH = vp.X / 2 - margin, vp.Y / 2 - margin
    local scale = math.min(halfW / math.max(math.abs(dir.X), 0.001), halfH / math.max(math.abs(dir.Y), 0.001))
    local edgePos = center + dir * scale

    local size = Config.ESP.OffscreenSize
    local perp = Vector2.new(-dir.Y, dir.X)
    local tip = edgePos + dir * size
    local baseL = edgePos - dir * (size * 0.4) + perp * (size * 0.5)
    local baseR = edgePos - dir * (size * 0.4) - perp * (size * 0.5)

    o.offscreenArrow.PointA = tip
    o.offscreenArrow.PointB = baseL
    o.offscreenArrow.PointC = baseR
    o.offscreenArrow.Color = color
    o.offscreenArrow.Visible = true

    if o.offscreenDist then
        o.offscreenDist.Visible = true
        o.offscreenDist.Text = string.format("%dm", math.floor(dist))
        o.offscreenDist.Position = edgePos - dir * (size + 10)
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
        if Config.ESP.Offscreen and dist <= Config.ESP.MaxDist then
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
        elseif o.box then
            o.box.Visible = false
        end

        if Config.ESP.BoxStyle == 2 then
            local corners = ensureCorners(o)
            local cl = math.min(math.max(8, math.min(w, h) * 0.25), math.min(w, h) * 0.4)
            local segs = {
                { x0, y0, x0 + cl, y0 },
                { x0, y0, x0, y0 + cl },
                { x1, y0, x1 - cl, y0 },
                { x1, y0, x1, y0 + cl },
                { x0, y1, x0 + cl, y1 },
                { x0, y1, x0, y1 - cl },
                { x1, y1, x1 - cl, y1 },
                { x1, y1, x1, y1 - cl },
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
        o.tracer.Visible = Config.ESP.Tracer
        if Config.ESP.Tracer then
            o.tracer.From = Vector2.new(vp.X / 2, vp.Y)
            o.tracer.To = Vector2.new(cx, y1)
            o.tracer.Color = color
        end
    end
end

local hlStore = {}
local function setHighlight(key, model, on, color)
    local h = hlStore[key]
    if on and model then
        if not h or not h.Parent then
            h = Instance.new("Highlight")
            h.FillTransparency = 1
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            h.Parent = (typeof(gethui) == "function" and select(2, pcall(gethui))) or CoreGui or LP:WaitForChild("PlayerGui")
            hlStore[key] = h
        end
        h.OutlineColor = color
        h.OutlineTransparency = Config.ESP.ChamsAlpha
        h.Adornee = model
        h.Enabled = true
    elseif h then
        h.Enabled = false
        h.Adornee = nil
    end
end

local function dropHighlight(key)
    local h = hlStore[key]
    if h then pcall(function() h:Destroy() end) hlStore[key] = nil end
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
    local plrColor = COLORS[Config.ESP.ColorPreset][2]
    local npcColor = COLORS[Config.ESP.ColorPresetNPC][2]
    local teamColor = COLORS[Config.ESP.ColorPresetTeam][2]
    local hlUsed = 0

    if Config.ESP.Players then
        for plr, o in pairs(espObjects) do
            local ch, hum, hrp = getChar(plr)
            local show = Config.ESP.Enabled and ch and (not Config.ESP.TeamCheck or isEnemy(plr))
            if show then
                local color = plrColor
                if Config.ESP.TeamCheck and not isEnemy(plr) then color = teamColor end
                renderEntity(o, plr.DisplayName, ch, hum, hrp, Camera, vp, color)
            else
                hideAll(o)
            end
            if Config.ESP.Chams and show and (camPos - hrp.Position).Magnitude <= Config.ESP.MaxDist and hlUsed < 30 then
                hlUsed = hlUsed + 1
                setHighlight(plr, ch, true, plrColor)
            else
                setHighlight(plr, nil, false)
            end
        end
    else
        for plr, o in pairs(espObjects) do hideAll(o) setHighlight(plr, nil, false) end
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
                    if Config.ESP.Chams and hlUsed < 30 then
                        hlUsed = hlUsed + 1
                        setHighlight(m, m, true, npcColor)
                    else
                        setHighlight(m, nil, false)
                    end
                else
                    if npcObjects[m] then hideAll(npcObjects[m]) end
                    setHighlight(m, nil, false)
                end
            end
        end
    else
        for m, o in pairs(npcObjects) do hideAll(o) setHighlight(m, nil, false) end
    end
end

-- ════════════════════════════════════════════════════════════════════
--  EFFECTS
-- ════════════════════════════════════════════════════════════════════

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

-- ════════════════════════════════════════════════════════════════════
--  OVERLAY (crosshair + watermark + fps bottom-center)
-- ════════════════════════════════════════════════════════════════════

local overlayGui, crosshairGui, watermarkLabel, fpsLabel

local function buildOverlay()
    overlayGui = new("ScreenGui", {
        Name = "CRYPTIX_Overlay",
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        DisplayOrder = 999998,
    }, nil)
    attachGui(overlayGui)

    crosshairGui = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(22, 22),
        BackgroundTransparency = 1,
        Visible = false,
    }, overlayGui)

    local cL = new("Frame", { Size = UDim2.fromOffset(8, 2), Position = UDim2.new(0.5, -14, 0.5, -1), BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0 }, crosshairGui)
    local cR = new("Frame", { Size = UDim2.fromOffset(8, 2), Position = UDim2.new(0.5, 6, 0.5, -1), BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0 }, crosshairGui)
    local cU = new("Frame", { Size = UDim2.fromOffset(2, 8), Position = UDim2.new(0.5, -1, 0.5, -14), BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0 }, crosshairGui)
    local cD = new("Frame", { Size = UDim2.fromOffset(2, 8), Position = UDim2.new(0.5, -1, 0.5, 6), BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0 }, crosshairGui)
    local cDot = new("Frame", { Size = UDim2.fromOffset(2, 2), Position = UDim2.new(0.5, -1, 0.5, -1), BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0 }, crosshairGui)

    watermarkLabel = new("TextLabel", {
        Position = UDim2.fromOffset(14, 10),
        Size = UDim2.fromOffset(300, 20),
        BackgroundTransparency = 1,
        Text = "CRYPTIX BRM5",
        TextColor3 = Color3.fromRGB(180, 160, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextStrokeTransparency = 0.5,
    }, overlayGui)

    -- FPS + MS bottom-center
    fpsLabel = new("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, -18),
        Size = UDim2.fromOffset(400, 18),
        BackgroundTransparency = 1,
        Text = "60 FPS · 0 ms · 0 entities",
        TextColor3 = Color3.fromRGB(180, 160, 255),
        Font = Enum.Font.Code,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextStrokeTransparency = 0.4,
    }, overlayGui)

    local function setCrosshair()
        crosshairGui.Visible = Config.Effects.Crosshair
        local style = Config.Effects.CrosshairStyle
        cL.Visible = style == 2
        cR.Visible = style == 2
        cU.Visible = style == 2
        cD.Visible = style == 2
        cDot.Visible = style == 1
        if style == 3 then
            crosshairGui.Size = UDim2.fromOffset(28, 28)
        else
            crosshairGui.Size = UDim2.fromOffset(22, 22)
        end
    end
    setCrosshair()
    return setCrosshair
end

local applyCrosshair = buildOverlay()

-- FPS counter — FIXED: counts frames, not dt
local frameCount = 0
local fpsDisplay = 60
task.spawn(function()
    while true do
        task.wait(1)
        fpsDisplay = frameCount
        frameCount = 0
    end
end)

-- ════════════════════════════════════════════════════════════════════
--  GUI
-- ════════════════════════════════════════════════════════════════════

local C = {
    bg = Color3.fromRGB(14, 14, 22),
    panel = Color3.fromRGB(22, 22, 34),
    item = Color3.fromRGB(30, 30, 46),
    itemHover = Color3.fromRGB(40, 40, 60),
    accent = Color3.fromRGB(150, 90, 255),
    accent2 = Color3.fromRGB(70, 200, 255),
    text = Color3.fromRGB(235, 235, 245),
    dim = Color3.fromRGB(150, 150, 170),
    dimmer = Color3.fromRGB(90, 90, 115),
}

local guiRoot = nil

local function buildGUI()
    local sg = new("ScreenGui", {
        Name = "CRYPTIX",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 999999,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, nil)
    attachGui(sg)

    local main = new("Frame", {
        Size = UDim2.fromOffset(540, 420),
        Position = UDim2.new(0.5, -270, 0.5, -210),
        BackgroundColor3 = C.bg,
        BorderSizePixel = 0,
        Visible = guiVisible,
    }, sg)
    corner(main, 12)
    new("UIStroke", { Color = C.accent, Thickness = 1.2, Transparency = 0.4 }, main)
    guiRoot = main

    local header = new("Frame", {
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = C.panel,
        BorderSizePixel = 0,
    }, main)
    corner(header, 12)

    local logo = new("TextLabel", {
        Size = UDim2.fromOffset(200, 40),
        Position = UDim2.fromOffset(14, 0),
        BackgroundTransparency = 1,
        Text = "CRYPTIX",
        Font = Enum.Font.GothamBlack,
        TextSize = 20,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = C.accent,
    }, header)
    new("UIGradient", { Color = ColorSequence.new(C.accent, C.accent2) }, logo)

    new("TextLabel", {
        Size = UDim2.fromOffset(200, 40),
        Position = UDim2.new(1, -214, 0, 0),
        BackgroundTransparency = 1,
        Text = "v2.3 · RShift",
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextColor3 = C.dimmer,
    }, header)

    local closeBtn = new("TextButton", {
        Size = UDim2.fromOffset(28, 28),
        Position = UDim2.new(1, -36, 0.5, -14),
        BackgroundColor3 = C.item,
        Text = "×",
        TextColor3 = C.text,
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        BorderSizePixel = 0,
        AutoButtonColor = false,
    }, header)
    corner(closeBtn, 6)
    closeBtn.MouseButton1Click:Connect(function()
        guiVisible = false
        main.Visible = false
        saveConfig()
        lockMouse()
    end)

    local dragging, dragStart, startPos = false, nil, nil
    header.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = Vector2.new(i.Position.X, i.Position.Y)
            startPos = main.Position
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = Vector2.new(i.Position.X, i.Position.Y) - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    local tabBar = new("Frame", {
        Size = UDim2.new(0, 110, 1, -50),
        Position = UDim2.fromOffset(8, 46),
        BackgroundTransparency = 1,
    }, main)
    new("UIListLayout", { Padding = UDim.new(0, 6) }, tabBar)

    local content = new("Frame", {
        Size = UDim2.new(1, -134, 1, -54),
        Position = UDim2.fromOffset(126, 48),
        BackgroundTransparency = 1,
    }, main)

    local pages, tabBtns = {}, {}
    local currentTab = nil
    local function selectTab(name)
        for n, p in pairs(pages) do p.Visible = (n == name) end
        for n, b in pairs(tabBtns) do
            b.BackgroundColor3 = (n == name) and C.accent or C.item
            b.TextColor3 = (n == name) and Color3.new(1,1,1) or C.dim
        end
        currentTab = name
    end

    local function addTab(name)
        local b = new("TextButton", {
            Size = UDim2.new(1, 0, 0, 32),
            BackgroundColor3 = C.item,
            Text = name,
            Font = Enum.Font.GothamBold,
            TextSize = 13,
            TextColor3 = C.dim,
            AutoButtonColor = false,
            BorderSizePixel = 0,
        }, tabBar)
        corner(b, 6)
        b.MouseEnter:Connect(function()
            if currentTab ~= name then
                TweenService:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = C.itemHover }):Play()
            end
        end)
        b.MouseLeave:Connect(function()
            if currentTab ~= name then
                TweenService:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = C.item }):Play()
            end
        end)

        local p = new("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = C.accent,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
        }, content)
        new("UIListLayout", { Padding = UDim.new(0, 6) }, p)
        new("UIPadding", { PaddingRight = UDim.new(0, 6) }, p)

        pages[name], tabBtns[name] = p, b
        b.MouseButton1Click:Connect(function() selectTab(name) end)
        return p
    end

    local function section(page, text)
        new("TextLabel", {
            Size = UDim2.new(1, 0, 0, 20),
            BackgroundTransparency = 1,
            Text = text:upper(),
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = C.accent2,
        }, page)
    end

    local function toggle(page, text, tbl, key, onChange)
        local row = new("Frame", {
            Size = UDim2.new(1, 0, 0, 30),
            BackgroundColor3 = C.item,
            BorderSizePixel = 0,
        }, page)
        corner(row)
        new("TextLabel", {
            Size = UDim2.new(1, -60, 1, 0),
            Position = UDim2.fromOffset(10, 0),
            BackgroundTransparency = 1,
            Text = text,
            Font = Enum.Font.Gotham,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = C.text,
        }, row)
        local box = new("TextButton", {
            Size = UDim2.fromOffset(38, 18),
            Position = UDim2.new(1, -48, 0.5, -9),
            BackgroundColor3 = Color3.fromRGB(60, 60, 80),
            Text = "",
            AutoButtonColor = false,
            BorderSizePixel = 0,
        }, row)
        corner(box, 9)
        local knob = new("Frame", {
            Size = UDim2.fromOffset(14, 14),
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.new(1, 1, 1),
        }, box)
        corner(knob, 7)
        local function paint()
            local on = tbl[key]
            TweenService:Create(box, TweenInfo.new(0.15), {
                BackgroundColor3 = on and C.accent or Color3.fromRGB(60, 60, 80)
            }):Play()
            TweenService:Create(knob, TweenInfo.new(0.15), {
                Position = on and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2)
            }):Play()
        end
        knob.Position = tbl[key] and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2)
        paint()
        box.MouseButton1Click:Connect(function()
            tbl[key] = not tbl[key]
            paint()
            if onChange then onChange(tbl[key]) end
            saveConfig()
        end)
    end

    local function slider(page, text, tbl, key, min, max, step, fmt)
        step = step or 1
        local row = new("Frame", {
            Size = UDim2.new(1, 0, 0, 44),
            BackgroundColor3 = C.item,
            BorderSizePixel = 0,
        }, page)
        corner(row)
        local lbl = new("TextLabel", {
            Size = UDim2.new(1, -20, 0, 20),
            Position = UDim2.fromOffset(10, 3),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = C.text,
        }, row)
        local track = new("Frame", {
            Size = UDim2.new(1, -20, 0, 6),
            Position = UDim2.fromOffset(10, 29),
            BackgroundColor3 = Color3.fromRGB(55, 55, 75),
            BorderSizePixel = 0,
        }, row)
        corner(track, 3)
        local fill = new("Frame", {
            BackgroundColor3 = C.accent,
            BorderSizePixel = 0,
            Size = UDim2.fromScale(0, 1),
        }, track)
        corner(fill, 3)
        local function set(v)
            v = math.clamp(math.floor(v / step + 0.5) * step, min, max)
            tbl[key] = v
            fill.Size = UDim2.fromScale((v - min) / (max - min), 1)
            local display = fmt and fmt(v) or tostring(v)
            lbl.Text = text .. ": " .. display
        end
        set(tbl[key])
        local dragging2 = false
        local function fromInput(x)
            set(min + (max - min) * math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1))
        end
        track.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging2 = true
                fromInput(i.Position.X)
            end
        end)
        UIS.InputChanged:Connect(function(i)
            if dragging2 and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                fromInput(i.Position.X)
            end
        end)
        UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                if dragging2 then saveConfig() end
                dragging2 = false
            end
        end)
    end

    local function cycle(page, text, tbl, key, names)
        local b = new("TextButton", {
            Size = UDim2.new(1, 0, 0, 30),
            BackgroundColor3 = C.item,
            Font = Enum.Font.Gotham,
            TextSize = 13,
            TextColor3 = C.text,
            AutoButtonColor = false,
            BorderSizePixel = 0,
        }, page)
        corner(b)
        local function paint()
            tbl[key] = math.clamp(tbl[key], 1, #names)
            b.Text = text .. ": " .. names[tbl[key]]
        end
        paint()
        b.MouseButton1Click:Connect(function()
            tbl[key] = tbl[key] % #names + 1
            paint()
            saveConfig()
        end)
    end

    -- ESP TAB
    local espTab = addTab("ESP")

    section(espTab, "Master")
    toggle(espTab, "ESP Enabled", Config.ESP, "Enabled")
    toggle(espTab, "Show Players", Config.ESP, "Players")
    toggle(espTab, "Show NPCs (bots)", Config.ESP, "NPCs")
    toggle(espTab, "BRM5: only 'Male' models", Config.ESP, "MaleOnly")
    toggle(espTab, "Team check", Config.ESP, "TeamCheck")

    section(espTab, "Visual")
    toggle(espTab, "Box", Config.ESP, "Box")
    cycle(espTab, "Box style", Config.ESP, "BoxStyle", { "Full", "Corners" })
    toggle(espTab, "Fill box", Config.ESP, "FillBox")
    toggle(espTab, "Skeleton", Config.ESP, "Skeleton")
    toggle(espTab, "Health bar", Config.ESP, "HealthBar")
    toggle(espTab, "Name", Config.ESP, "Name")
    toggle(espTab, "Distance", Config.ESP, "Distance")
    toggle(espTab, "Weapon", Config.ESP, "Weapon")
    toggle(espTab, "Tracer", Config.ESP, "Tracer")
    toggle(espTab, "Chams (Highlight)", Config.ESP, "Chams")
    slider(espTab, "Chams alpha", Config.ESP, "ChamsAlpha", 0, 1, 0.05, function(v) return string.format("%.0f%%", v * 100) end)
    toggle(espTab, "Head dot", Config.ESP, "HeadDot")
    toggle(espTab, "Off-screen arrows", Config.ESP, "Offscreen")
    slider(espTab, "Arrow size", Config.ESP, "OffscreenSize", 8, 32, 1, function(v) return v .. "px" end)

    section(espTab, "Colors")
    cycle(espTab, "Player color", Config.ESP, "ColorPreset", COLOR_NAMES)
    cycle(espTab, "NPC color", Config.ESP, "ColorPresetNPC", COLOR_NAMES)
    cycle(espTab, "Team color", Config.ESP, "ColorPresetTeam", COLOR_NAMES)

    section(espTab, "Range")
    slider(espTab, "Max distance", Config.ESP, "MaxDist", 100, 5000, 50, function(v) return v .. "m" end)

    section(espTab, "BRM5 Specific")
    toggle(espTab, "Hide built-in nameplates", Config.ESP, "HideNameplates", toggleNameplates)

    -- EFFECTS TAB
    local effectsTab = addTab("Effects")

    section(effectsTab, "Lighting")
    toggle(effectsTab, "Fullbright", Config.Effects, "Fullbright", toggleFullbright)
    toggle(effectsTab, "Fog", Config.Effects, "FogEnabled", toggleFog)
    slider(effectsTab, "Fog density", Config.Effects, "FogDensity", 0, 1, 0.05, function(v) return string.format("%.0f%%", v * 100) end)

    section(effectsTab, "Camera")
    toggle(effectsTab, "Custom FOV", Config.Effects, "FovEnabled", updateFOV)
    slider(effectsTab, "FOV value", Config.Effects, "FovValue", 40, 120, 1, function(v) updateFOV() return tostring(v) end)
    toggle(effectsTab, "Force third person", Config.Effects, "ForceThirdPerson", toggleThirdPerson)

    section(effectsTab, "HUD")
    toggle(effectsTab, "Crosshair", Config.Effects, "Crosshair", function()
        applyCrosshair()
        hideGameCrosshair(Config.Effects.Crosshair and Config.Effects.HideGameCrosshair)
    end)
    cycle(effectsTab, "Crosshair style", Config.Effects, "CrosshairStyle", { "Dot", "Cross", "Circle" })
    toggle(effectsTab, "Hide game crosshair", Config.Effects, "HideGameCrosshair", function()
        hideGameCrosshair(Config.Effects.Crosshair and Config.Effects.HideGameCrosshair)
    end)
    toggle(effectsTab, "Watermark", Config.Effects, "Watermark")
    toggle(effectsTab, "FPS counter", Config.Effects, "FPSCounter")
    toggle(effectsTab, "Ping counter", Config.Effects, "PingCounter")
    toggle(effectsTab, "No NVG overlay", Config.Effects, "NoNVG", toggleNoNVG)

    -- FOOTER with buttons
    local resetBtn = new("TextButton", {
        Size = UDim2.fromOffset(120, 22),
        Position = UDim2.new(0, 8, 1, -28),
        BackgroundColor3 = C.item,
        Text = "Reset config",
        TextColor3 = C.dim,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = false,
        BorderSizePixel = 0,
    }, main)
    corner(resetBtn, 6)
    resetBtn.MouseEnter:Connect(function()
        TweenService:Create(resetBtn, TweenInfo.new(0.15), { BackgroundColor3 = C.danger or Color3.fromRGB(255, 90, 90) }):Play()
    end)
    resetBtn.MouseLeave:Connect(function()
        TweenService:Create(resetBtn, TweenInfo.new(0.15), { BackgroundColor3 = C.item }):Play()
    end)
    resetBtn.MouseButton1Click:Connect(function()
        if typeof(delfile) == "function" and typeof(CONFIG_FILE) == "string" then
            pcall(function() delfile(CONFIG_FILE) end)
        end
        resetBtn.Text = "Config deleted"
        task.delay(2, function()
            if resetBtn and resetBtn.Parent then resetBtn.Text = "Reset config" end
        end)
    end)

    local saveBtn = new("TextButton", {
        Size = UDim2.fromOffset(120, 22),
        Position = UDim2.new(0, 134, 1, -28),
        BackgroundColor3 = C.accent,
        Text = "Save config",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = false,
        BorderSizePixel = 0,
    }, main)
    corner(saveBtn, 6)
    saveBtn.MouseButton1Click:Connect(function()
        saveConfig()
        saveBtn.Text = "Saved!"
        task.delay(1.5, function()
            if saveBtn and saveBtn.Parent then saveBtn.Text = "Save config" end
        end)
    end)

    local footer = new("TextLabel", {
        Size = UDim2.new(1, -280, 0, 16),
        Position = UDim2.new(0, 270, 1, -25),
        BackgroundTransparency = 1,
        Text = "",
        Font = Enum.Font.Code,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = C.dimmer,
    }, main)

    task.spawn(function()
        while sg.Parent do
            task.wait(0.5)
            local n = 0
            for _ in pairs(espObjects) do n = n + 1 end
            for _ in pairs(npcList) do n = n + 1 end
            footer.Text = string.format("Drawing: %s · %d entities",
                HAS_DRAWING and "active" or "missing", n)
        end
    end)

    selectTab("ESP")
    return sg, main
end

-- ════════════════════════════════════════════════════════════════════
--  INPUT
-- ════════════════════════════════════════════════════════════════════

UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Config.Menu.Keybind then
        guiVisible = not guiVisible
        if guiRoot then guiRoot.Visible = guiVisible end
        if guiVisible then unlockMouse() else lockMouse() end
    end
end)

-- ════════════════════════════════════════════════════════════════════
--  MAIN LOOP
-- ════════════════════════════════════════════════════════════════════

RunService.RenderStepped:Connect(function(dt)
    frameCount = frameCount + 1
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
end)

-- ════════════════════════════════════════════════════════════════════
--  BOOT
-- ════════════════════════════════════════════════════════════════════

local sg, main = buildGUI()

if guiVisible then unlockMouse() end

if Config.Effects.Crosshair and Config.Effects.HideGameCrosshair then
    task.delay(0.5, function() hideGameCrosshair(true) end)
end

-- Unload handler
local function unload()
    hideGameCrosshair(false)
    lockMouse()
    saveConfig()
    if guiRoot then pcall(function() guiRoot.Parent:Destroy() end) end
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
    if getgenv then getgenv().CRYPTIX_V2_UNLOAD = nil end
end
if getgenv then getgenv().CRYPTIX_V2_UNLOAD = unload end

-- Auto-save every 15s while running
task.spawn(function()
    while true do
        task.wait(15)
        saveConfig()
    end
end)
