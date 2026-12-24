--!nonstrict
-- HackerClient v2.1: white ESP + white tabbed terminal GUI for BRM5.
-- Place in StarterPlayer > StarterPlayerScripts.
-- F2 hides/shows the window, F3 toggles ESP.
-- Tracks: Players (PvP) + NPCs (BRM5 enemies = "Male" Models with Humanoid)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local CONFIG = {
    ToggleGuiKey = Enum.KeyCode.F2,
    ToggleEspKey = Enum.KeyCode.F3,
    RequireActiveMatch = false,   -- false = works everywhere (BRM5 openworld + matchmaking)
    Color = Color3.new(1, 1, 1),
    FillTransparency = 0.8,
    OutlineTransparency = 0,
    LabelInterval = 0.1,
    MaxLogLines = 50,
    DistanceMin = 100,
    DistanceMax = 2000,
    DistanceStep = 50,

    -- NPC (BRM5) settings
    NPCModelName = "Male",         -- BRM5 enemy model name. "" = any Model with Humanoid
    NPCRefreshInterval = 2,        -- seconds between workspace scans
    MaxNPCs = 100,                 -- cap for performance
}

local S = {
    Highlight = true,
    Names = true,
    Distance = true,
    Health = true,
    Tracers = true,
    TeamCheck = false,
    NPCs = true,
    MaxDistance = 1000,
}

local WHITE = Color3.new(1, 1, 1)
local INK = Color3.fromRGB(20, 20, 20)
local GREY = Color3.fromRGB(232, 232, 232)

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

---------------------------------------------------------------------------
-- GUI helpers
---------------------------------------------------------------------------

local function create(className, props)
    local instance = Instance.new(className)
    for key, value in pairs(props) do
        if key ~= "Parent" then
            instance[key] = value
        end
    end
    instance.Parent = props.Parent
    return instance
end

local function isPointerStart(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

local function isPointerMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
end

local function outline(parent, thickness)
    create("UIStroke", {
        Color = INK,
        Thickness = thickness,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
end

local screenGui = create("ScreenGui", {
    Name = "HackerGui",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    Parent = playerGui,
})

local overlay = create("ScreenGui", {
    Name = "HackerOverlay",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    Parent = playerGui,
})

local WINDOW_W, WINDOW_H, TITLE_H = 380, 400, 32

local window = create("Frame", {
    Name = "Window",
    Size = UDim2.fromOffset(WINDOW_W, WINDOW_H),
    Position = UDim2.fromOffset(40, 80),
    BackgroundColor3 = WHITE,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Parent = screenGui,
})
create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = window })
outline(window, 2)

local titleBar = create("Frame", {
    Name = "TitleBar",
    Size = UDim2.new(1, 0, 0, TITLE_H),
    BackgroundColor3 = GREY,
    BorderSizePixel = 0,
    Parent = window,
})
create("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -48, 1, 0),
    Position = UDim2.fromOffset(10, 0),
    Font = Enum.Font.Code,
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextColor3 = INK,
    Text = "> hacker_terminal   [F2 hide]",
    Parent = titleBar,
})
local minimizeButton = create("TextButton", {
    Name = "MinimizeButton",
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -6, 0.5, 0),
    Size = UDim2.fromOffset(28, 22),
    BackgroundColor3 = WHITE,
    AutoButtonColor = false,
    Font = Enum.Font.Code,
    TextSize = 16,
    TextColor3 = INK,
    Text = "-",
    Parent = titleBar,
})
create("UICorner", { CornerRadius = UDim.new(0, 4), Parent = minimizeButton })
outline(minimizeButton, 1.5)

local body = create("Frame", {
    Name = "Body",
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 1, -TITLE_H),
    Position = UDim2.fromOffset(0, TITLE_H),
    Parent = window,
})

local tabBar = create("Frame", {
    Name = "TabBar",
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -24, 0, 28),
    Position = UDim2.fromOffset(12, 8),
    Parent = body,
})
create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = tabBar,
})

local function makePage(name)
    local page = create("ScrollingFrame", {
        Name = name,
        Size = UDim2.new(1, -24, 1, -52),
        Position = UDim2.fromOffset(12, 42),
        BackgroundColor3 = GREY,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
        Parent = body,
    })
    create("UICorner", { CornerRadius = UDim.new(0, 4), Parent = page })
    create("UIPadding", {
        PaddingLeft = UDim.new(0, 4),
        PaddingRight = UDim.new(0, 4),
        PaddingTop = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 4),
        Parent = page,
    })
    create("UIListLayout", {
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = page,
    })
    return page
end

local espPage = makePage("EspPage")
local logPage = makePage("LogPage")

local tabButtons = {}
local function showTab(name)
    espPage.Visible = name == "ESP"
    logPage.Visible = name == "LOG"
    for tabName, button in pairs(tabButtons) do
        local active = tabName == name
        button.BackgroundColor3 = active and INK or WHITE
        button.TextColor3 = active and WHITE or INK
    end
end

local function makeTab(name, order)
    local button = create("TextButton", {
        Name = "Tab_" .. name,
        LayoutOrder = order,
        Size = UDim2.fromOffset(90, 28),
        BackgroundColor3 = WHITE,
        AutoButtonColor = false,
        Font = Enum.Font.Code,
        TextSize = 15,
        TextColor3 = INK,
        Text = name,
        Parent = tabBar,
    })
    create("UICorner", { CornerRadius = UDim.new(0, 4), Parent = button })
    outline(button, 1.5)
    button.Activated:Connect(function() showTab(name) end)
    tabButtons[name] = button
end
makeTab("ESP", 1)
makeTab("LOG", 2)

local rowOrder = 0
local function nextOrder()
    rowOrder = rowOrder + 1
    return rowOrder
end

local function makeToggle(text, initial, onChanged, manual)
    local row = create("Frame", {
        Name = "Row_" .. text,
        LayoutOrder = nextOrder(),
        Size = UDim2.new(1, -8, 0, 30),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        Parent = espPage,
    })
    create("UICorner", { CornerRadius = UDim.new(0, 4), Parent = row })
    create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -80, 1, 0),
        Position = UDim2.fromOffset(8, 0),
        Font = Enum.Font.Code,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = INK,
        Text = text,
        Parent = row,
    })
    local button = create("TextButton", {
        Name = "Toggle_" .. text,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -6, 0.5, 0),
        Size = UDim2.fromOffset(60, 22),
        AutoButtonColor = false,
        Font = Enum.Font.Code,
        TextSize = 14,
        Parent = row,
    })
    create("UICorner", { CornerRadius = UDim.new(0, 4), Parent = button })
    outline(button, 1.5)

    local state = initial
    local function paint(value)
        state = value
        button.Text = value and "ON" or "OFF"
        button.BackgroundColor3 = value and INK or WHITE
        button.TextColor3 = value and WHITE or INK
    end
    paint(initial)
    button.Activated:Connect(function()
        local newValue = not state
        if not manual then paint(newValue) end
        onChanged(newValue)
    end)
    return paint
end

local function makeSlider(text, min, max, step, initial, onChanged)
    local row = create("Frame", {
        Name = "Row_" .. text,
        LayoutOrder = nextOrder(),
        Size = UDim2.new(1, -8, 0, 52),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        Parent = espPage,
    })
    create("UICorner", { CornerRadius = UDim.new(0, 4), Parent = row })
    local title = create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -12, 0, 22),
        Position = UDim2.fromOffset(8, 4),
        Font = Enum.Font.Code,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = INK,
        Text = "",
        Parent = row,
    })
    local track = create("Frame", {
        Name = "SliderTrack",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -28, 0, 20),
        Position = UDim2.fromOffset(14, 28),
        Parent = row,
    })
    local bar = create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Size = UDim2.new(1, 0, 0, 6),
        Position = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = GREY,
        BorderSizePixel = 0,
        Parent = track,
    })
    create("UICorner", { CornerRadius = UDim.new(0, 3), Parent = bar })
    local fill = create("Frame", {
        Name = "Fill",
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = INK,
        BorderSizePixel = 0,
        Parent = bar,
    })
    create("UICorner", { CornerRadius = UDim.new(0, 3), Parent = fill })
    local knob = create("Frame", {
        Name = "Knob",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.fromScale(0, 0.5),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        Parent = track,
    })
    create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = knob })
    outline(knob, 1.5)

    local value = initial
    local function paint(v)
        value = v
        local rel = (v - min) / (max - min)
        fill.Size = UDim2.fromScale(rel, 1)
        knob.Position = UDim2.fromScale(rel, 0.5)
        title.Text = string.format("%s: %d", text, math.floor(v + 0.5))
    end
    paint(initial)

    local function setFromX(x)
        local width = track.AbsoluteSize.X
        if width <= 0 then return end
        local rel = math.clamp((x - track.AbsolutePosition.X) / width, 0, 1)
        local v = min + math.floor((rel * (max - min)) / step + 0.5) * step
        if v ~= value then
            paint(v)
            onChanged(v)
        end
    end

    local sliding = false
    track.InputBegan:Connect(function(input)
        if isPointerStart(input) then
            sliding = true
            setFromX(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if sliding and isPointerMove(input) then setFromX(input.Position.X) end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if isPointerStart(input) then sliding = false end
    end)
end

local logLines = {}
local logCounter = 0

local function guiLog(text)
    logCounter = logCounter + 1
    local line = create("TextLabel", {
        LayoutOrder = logCounter,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -8, 0, 18),
        Font = Enum.Font.Code,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextColor3 = INK,
        Text = "> " .. text,
        Parent = logPage,
    })
    table.insert(logLines, line)
    while #logLines > CONFIG.MaxLogLines do
        table.remove(logLines, 1):Destroy()
    end
    logPage.CanvasPosition = Vector2.new(0, logPage.AbsoluteCanvasSize.Y)
end

local dragging = false
local dragStart, startPosition

titleBar.InputBegan:Connect(function(input)
    if isPointerStart(input) then
        dragging = true
        dragStart = input.Position
        startPosition = window.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and isPointerMove(input) then
        local delta = input.Position - dragStart
        window.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if isPointerStart(input) then dragging = false end
end)

local minimized = false
minimizeButton.Activated:Connect(function()
    minimized = not minimized
    body.Visible = not minimized
    window.Size = UDim2.fromOffset(WINDOW_W, minimized and TITLE_H or WINDOW_H)
    minimizeButton.Text = minimized and "+" or "-"
end)

---------------------------------------------------------------------------
-- ESP
---------------------------------------------------------------------------

local playerEntries = {}    -- [Player] = entry
local npcEntries = {}       -- [Model]  = entry
local espEnabled = false
local espConnections = {}
local labelElapsed = 0
local trackedLabel
local npcScanElapsed = 0

local function destroyVisuals(entry)
    if entry.highlight then entry.highlight:Destroy(); entry.highlight = nil end
    if entry.billboard then entry.billboard:Destroy(); entry.billboard = nil end
    if entry.tracer then entry.tracer:Destroy(); entry.tracer = nil end
    entry.label = nil
    entry.barBack = nil
    entry.barFill = nil
    entry.humanoid = nil
    entry.head = nil
    entry.model = nil
end

local function shouldTrackPlayer(player)
    if player == localPlayer then return false end
    if CONFIG.RequireActiveMatch and player:GetAttribute("InMatch") ~= true then return false end
    if S.TeamCheck and player.Team ~= nil and player.Team == localPlayer.Team then return false end
    return true
end

local function shouldTrackNPC(model)
    if not S.NPCs then return false end
    if not model or not model:IsA("Model") then return false end
    if model == localPlayer.Character then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    if CONFIG.NPCModelName ~= "" and model.Name ~= CONFIG.NPCModelName then return false end
    return true
end

local function formatText(entry, distance)
    local parts = {}
    if S.Names then
        local name
        if entry.player then
            name = entry.player.Name
        elseif entry.model then
            name = entry.model.Name
        end
        if name then table.insert(parts, name) end
    end
    if S.Distance then
        table.insert(parts, string.format("[%d studs]", math.floor(distance + 0.5)))
    end
    return table.concat(parts, "\n")
end

local function applyEntry(entry, distance)
    if not entry.head then return end
    local inRange = distance <= S.MaxDistance
    if entry.highlight then entry.highlight.Enabled = inRange and S.Highlight end
    if entry.billboard then entry.billboard.Enabled = inRange end

    if entry.label then
        local text = formatText(entry, distance)
        entry.label.Visible = text ~= ""
        entry.label.Text = text
    end

    if entry.barBack then
        entry.barBack.Visible = S.Health
        local humanoid = entry.humanoid
        if humanoid and humanoid.MaxHealth > 0 and entry.barFill then
            local ratio = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
            entry.barFill.Size = UDim2.fromScale(ratio, 1)
        end
    end
end

local function distanceTo(entry)
    local character = localPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if root and entry.head then
        return (entry.head.Position - root.Position).Magnitude
    end
    return 0
end

local function createVisuals(entry, model, head, humanoid, tracerName)
    destroyVisuals(entry)

    local highlight = Instance.new("Highlight")
    highlight.Name = "HackerEsp"
    highlight.Adornee = model
    highlight.FillColor = CONFIG.Color
    highlight.OutlineColor = CONFIG.Color
    highlight.FillTransparency = CONFIG.FillTransparency
    highlight.OutlineTransparency = CONFIG.OutlineTransparency
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = model

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "HackerEspLabel"
    billboard.Adornee = head
    billboard.Size = UDim2.fromOffset(160, 44)
    billboard.StudsOffset = Vector3.new(0, 2.8, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = head

    local label = Instance.new("TextLabel")
    label.Name = "Info"
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, 0, 0, 30)
    label.Font = Enum.Font.Code
    label.TextSize = 14
    label.TextColor3 = CONFIG.Color
    label.TextStrokeColor3 = Color3.new(0, 0, 0)
    label.TextStrokeTransparency = 0.3
    label.Text = tracerName
    label.Parent = billboard

    local barBack = Instance.new("Frame")
    barBack.Name = "HealthBack"
    barBack.AnchorPoint = Vector2.new(0.5, 0)
    barBack.Position = UDim2.new(0.5, 0, 0, 34)
    barBack.Size = UDim2.new(0.6, 0, 0, 5)
    barBack.BackgroundColor3 = Color3.new(0, 0, 0)
    barBack.BorderSizePixel = 0
    barBack.Parent = billboard

    local barFill = Instance.new("Frame")
    barFill.Name = "HealthFill"
    barFill.Size = UDim2.fromScale(1, 1)
    barFill.BackgroundColor3 = CONFIG.Color
    barFill.BorderSizePixel = 0
    barFill.Parent = barBack

    local tracer = Instance.new("Frame")
    tracer.Name = "Tracer_" .. tracerName
    tracer.AnchorPoint = Vector2.new(0.5, 0.5)
    tracer.BackgroundColor3 = CONFIG.Color
    tracer.BorderSizePixel = 0
    tracer.Size = UDim2.fromOffset(0, 1.5)
    tracer.Visible = false
    tracer.Parent = overlay
    outline(tracer, 1)

    entry.highlight = highlight
    entry.billboard = billboard
    entry.label = label
    entry.barBack = barBack
    entry.barFill = barFill
    entry.tracer = tracer
    entry.humanoid = humanoid
    entry.head = head
    entry.model = model
end

local function buildPlayerVisuals(entry, character)
    if not character then return end
    local head = character:WaitForChild("Head", 5)
    if not head or not head:IsA("BasePart") then return end
    if not espEnabled or playerEntries[entry.player] ~= entry
        or entry.player.Character ~= character
        or not character:IsDescendantOf(workspace) then return end
    local hum = character:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    createVisuals(entry, character, head, hum, entry.player.Name)
    applyEntry(entry, distanceTo(entry))
end

local function buildNPCVisuals(entry)
    local model = entry.model
    if not model or not model.Parent then return end
    if npcEntries[model] ~= entry then return end
    if not model:IsDescendantOf(workspace) then return end
    local head = model:FindFirstChild("Head")
        or model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("Torso")
        or model.PrimaryPart
    if not head or not head:IsA("BasePart") then return end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    createVisuals(entry, model, head, hum, model.Name)
    applyEntry(entry, distanceTo(entry))
end

local function untrackPlayer(player)
    local entry = playerEntries[player]
    if not entry then return end
    for _, c in ipairs(entry.connections) do c:Disconnect() end
    destroyVisuals(entry)
    playerEntries[player] = nil
end

local function trackPlayer(player)
    if playerEntries[player] or not shouldTrackPlayer(player) then return end
    local entry = { player = player, connections = {} }
    playerEntries[player] = entry

    table.insert(entry.connections, player.CharacterAdded:Connect(function(character)
        task.spawn(buildPlayerVisuals, entry, character)
    end))
    table.insert(entry.connections, player.CharacterRemoving:Connect(function()
        destroyVisuals(entry)
    end))

    if player.Character then
        task.spawn(buildPlayerVisuals, entry, player.Character)
    end
end

local function untrackNPC(model)
    local entry = npcEntries[model]
    if not entry then return end
    for _, c in ipairs(entry.connections) do c:Disconnect() end
    destroyVisuals(entry)
    npcEntries[model] = nil
end

local function trackNPC(model)
    if npcEntries[model] then return end
    local count = 0
    for _ in pairs(npcEntries) do count = count + 1 end
    if count >= CONFIG.MaxNPCs then return end

    local entry = { model = model, isNPC = true, connections = {} }
    npcEntries[model] = entry

    table.insert(entry.connections, model.AncestryChanged:Connect(function()
        if not model:IsDescendantOf(workspace) then
            untrackNPC(model)
        end
    end))

    task.spawn(buildNPCVisuals, entry)
end

local function refreshNPCs()
    if not espEnabled or not S.NPCs then
        for model in pairs(npcEntries) do untrackNPC(model) end
        return
    end

    -- untrack ones that no longer qualify
    for model in pairs(npcEntries) do
        if not model.Parent or not shouldTrackNPC(model) then
            untrackNPC(model)
        end
    end

    -- scan for new ones
    local scanned = 0
    for _, desc in ipairs(workspace:GetDescendants()) do
        if desc:IsA("Model") and not npcEntries[desc] and shouldTrackNPC(desc) then
            trackNPC(desc)
            scanned = scanned + 1
        end
    end
    if scanned > 0 then
        guiLog(string.format("scanned %d new NPCs", scanned))
    end
end

local function refreshAll()
    if not espEnabled then return end

    for _, player in ipairs(Players:GetPlayers()) do
        if shouldTrackPlayer(player) then
            trackPlayer(player)
        else
            untrackPlayer(player)
        end
    end

    refreshNPCs()
end

local function applyAll()
    for _, entry in pairs(playerEntries) do applyEntry(entry, distanceTo(entry)) end
    for _, entry in pairs(npcEntries) do applyEntry(entry, distanceTo(entry)) end
end

local function updateTracer(entry, distance, camera)
    local tracer = entry.tracer
    if not tracer then return end
    if not (S.Tracers and camera and distance <= S.MaxDistance) then
        tracer.Visible = false
        return
    end
    local point = camera:WorldToViewportPoint(entry.head.Position)
    if point.Z <= 0 then
        tracer.Visible = false
        return
    end
    local size = camera.ViewportSize
    local originX, originY = size.X / 2, size.Y
    local dx, dy = point.X - originX, point.Y - originY
    tracer.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy), 1.5)
    tracer.Position = UDim2.fromOffset(originX + dx / 2, originY + dy / 2)
    tracer.Rotation = math.deg(math.atan2(dy, dx))
    tracer.Visible = true
end

local function onFrame(dt)
    labelElapsed = labelElapsed + dt
    local slow = labelElapsed >= CONFIG.LabelInterval
    if slow then labelElapsed = 0 end

    local camera = workspace.CurrentCamera
    local playerCount = 0
    local npcCount = 0

    for _, entry in pairs(playerEntries) do
        if entry.head then
            playerCount = playerCount + 1
            local distance = distanceTo(entry)
            if slow then applyEntry(entry, distance) end
            updateTracer(entry, distance, camera)
        end
    end

    for _, entry in pairs(npcEntries) do
        if entry.head then
            npcCount = npcCount + 1
            local distance = distanceTo(entry)
            if slow then applyEntry(entry, distance) end
            updateTracer(entry, distance, camera)
        end
    end

    if slow and trackedLabel then
        trackedLabel.Text = string.format("tracked: %d players  ·  %d NPCs", playerCount, npcCount)
    end

    -- periodic NPC rescan (in case DescendantAdded missed some)
    npcScanElapsed = npcScanElapsed + dt
    if npcScanElapsed >= CONFIG.NPCRefreshInterval then
        npcScanElapsed = 0
        task.spawn(refreshNPCs)
    end
end

local function enableEsp()
    if espEnabled then return end
    espEnabled = true

    table.insert(espConnections, Players.PlayerAdded:Connect(function(p)
        if espEnabled and shouldTrackPlayer(p) then trackPlayer(p) end
    end))
    table.insert(espConnections, Players.PlayerRemoving:Connect(untrackPlayer))

    table.insert(espConnections, workspace.DescendantAdded:Connect(function(d)
        if not espEnabled or not S.NPCs then return end
        if d:IsA("Humanoid") and d.Parent and d.Parent:IsA("Model") then
            task.defer(function()
                if espEnabled and S.NPCs and shouldTrackNPC(d.Parent) and not npcEntries[d.Parent] then
                    trackNPC(d.Parent)
                end
            end)
        end
    end))

    table.insert(espConnections, RunService.RenderStepped:Connect(onFrame))
    refreshAll()
end

local function disableEsp()
    if not espEnabled then return end
    espEnabled = false

    for _, connection in ipairs(espConnections) do
        connection:Disconnect()
    end
    espConnections = {}

    for player in pairs(playerEntries) do untrackPlayer(player) end
    for model in pairs(npcEntries) do untrackNPC(model) end

    if trackedLabel then
        trackedLabel.Text = "tracked: 0 players  ·  0 NPCs"
    end
end

---------------------------------------------------------------------------
-- Permission + wiring
---------------------------------------------------------------------------

local function espPermitted()
    if not CONFIG.RequireActiveMatch then return true end
    return workspace:GetAttribute("MatchState") == "Active"
        and localPlayer:GetAttribute("EspAllowed") == true
end

local paintMaster

local function toggleEsp()
    if espEnabled then
        disableEsp()
    elseif espPermitted() then
        enableEsp()
    else
        guiLog("esp: denied (no active match / no access)")
        return
    end
    paintMaster(espEnabled)
    guiLog(espEnabled and "esp: online" or "esp: offline")
end

local function enforcePermission()
    if espEnabled and not espPermitted() then
        disableEsp()
        paintMaster(false)
        guiLog("esp: locked by match state")
    else
        refreshAll()
    end
end

-- ESP page rows
paintMaster = makeToggle("ESP master (F3)", false, toggleEsp, true)
makeToggle("Highlight", S.Highlight, function(v) S.Highlight = v; applyAll() end)
makeToggle("Names", S.Names, function(v) S.Names = v; applyAll() end)
makeToggle("Distance", S.Distance, function(v) S.Distance = v; applyAll() end)
makeToggle("Health bar", S.Health, function(v) S.Health = v; applyAll() end)
makeToggle("Tracers", S.Tracers, function(v) S.Tracers = v end)
makeToggle("Team check (players)", S.TeamCheck, function(v)
    S.TeamCheck = v
    refreshAll()
    guiLog(v and "team check: hiding teammates" or "team check: off")
end)
makeToggle("NPCs (BRM5 bots)", S.NPCs, function(v)
    S.NPCs = v
    refreshAll()
    guiLog(v and "NPCs: tracking enemies" or "NPCs: off")
end)
makeSlider("Max distance", CONFIG.DistanceMin, CONFIG.DistanceMax, CONFIG.DistanceStep, S.MaxDistance, function(v)
    S.MaxDistance = v
    applyAll()
end)
trackedLabel = create("TextLabel", {
    LayoutOrder = nextOrder(),
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -8, 0, 20),
    Font = Enum.Font.Code,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextColor3 = INK,
    Text = "tracked: 0 players  ·  0 NPCs",
    Parent = espPage,
})

local function watchPlayer(player)
    player:GetAttributeChangedSignal("InMatch"):Connect(enforcePermission)
    player:GetPropertyChangedSignal("Team"):Connect(enforcePermission)
end
for _, player in ipairs(Players:GetPlayers()) do watchPlayer(player) end
Players.PlayerAdded:Connect(watchPlayer)
workspace:GetAttributeChangedSignal("MatchState"):Connect(enforcePermission)
localPlayer:GetAttributeChangedSignal("EspAllowed"):Connect(enforcePermission)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == CONFIG.ToggleGuiKey then
        window.Visible = not window.Visible
    elseif input.KeyCode == CONFIG.ToggleEspKey then
        toggleEsp()
    end
end)

showTab("ESP")
guiLog("terminal ready")
guiLog("BRM5 mode: players + NPCs (Male models)")
