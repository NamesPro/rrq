--[[
    RR INTERNAL - Rob Rush cheat suite
    ESP, chams, skeleton, radar, hit log, silent aim, auto fire, triggerbot,
    no spread, no recoil, movement tools, CarFly, keybinds, draggable hotkeys panel,
    config persistence, clean full unload.
    Menu: RightShift | Aim toggle: LeftAlt | Auto Fire toggle: T | CarFly toggle: G | AntiAim toggle: V
--]]

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local pl = Players.LocalPlayer

-- ============================================================
-- CONFIG
-- ============================================================
local cfg = {
    menuKey = Enum.KeyCode.RightShift,
    aimKey = Enum.KeyCode.LeftAlt,
    autoFireKey = Enum.KeyCode.T,
    carFlyKey = Enum.KeyCode.G,
    antiAimKey = Enum.KeyCode.V,

    esp = true,
    espBox = true,
    espHp = true,
    espName = true,
    espRole = true,
    espDist = true,
    espWeapon = true,
    espCash = true,
    espArmor = true,
    espSkeleton = false,
    visCheck = true,
    chams = true,
    radar = true,
    radarRange = 400,
    fovCircle = true,
    hitLog = true,
    hud = true,
    renderDist = 900,

    silentAim = true,
    aimOnKey = true,
    aimActive = false,
    autoFire = false,
    noSpread = false,
    noRecoil = false,
    triggerbot = false,
    ignoreKnocked = true,
    autoEquip = true,
    weaponSlot = "Auto",
    part = "All",
    filter = "All",
    targetPlayers = true,
    targetNpcs = true,
    fov = 220,
    maxDist = 450,
    fireDelay = 0.12,

    speedOn = false,
    speed = 22,
    antiAim = false,
    carFly = false,
    carFlySpeed = 90,
    showActive = true,
    radarX = nil,
    radarY = nil,
    radarInited = false,
    hotkeysX = nil,
    hotkeysY = nil,
    hotkeysInited = false,

    unloaded = false,
}

local C = {
    bg       = Color3.fromRGB(13, 15, 20),
    panel    = Color3.fromRGB(18, 21, 28),
    surface  = Color3.fromRGB(24, 28, 38),
    surface2 = Color3.fromRGB(34, 39, 53),
    border   = Color3.fromRGB(44, 50, 66),
    text     = Color3.fromRGB(232, 238, 247),
    muted    = Color3.fromRGB(138, 148, 167),
    accent   = Color3.fromRGB(94, 177, 255),
    accent2  = Color3.fromRGB(156, 120, 255),
    green    = Color3.fromRGB(112, 235, 158),
    red      = Color3.fromRGB(255, 104, 104),
    yellow   = Color3.fromRGB(255, 205, 106),
}

local FONT_MED  = Enum.Font.GothamMedium
local FONT_BOLD = Enum.Font.GothamBold
local FONT_REG  = Enum.Font.Gotham

-- ============================================================
-- HELPERS
-- ============================================================
local conns = {}
local function bind(signal, fn)
    local c = signal:Connect(fn)
    conns[#conns + 1] = c
    return c
end

local function inst(class, props)
    local o = Instance.new(class)
    for k, v in pairs(props) do
        if k ~= "Parent" then o[k] = v end
    end
    if props.Parent then o.Parent = props.Parent end
    return o
end

local function addCorner(o, r)
    return inst("UICorner", {CornerRadius = UDim.new(0, r), Parent = o})
end

local function addStroke(o, color, thick, trans)
    return inst("UIStroke", {
        Color = color, Thickness = thick or 1, Transparency = trans or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = o,
    })
end

local function addPadding(o, all)
    return inst("UIPadding", {
        PaddingTop = UDim.new(0, all), PaddingBottom = UDim.new(0, all),
        PaddingLeft = UDim.new(0, all), PaddingRight = UDim.new(0, all), Parent = o,
    })
end

local function getGuiParent()
    local ok, h = pcall(gethui)
    if ok and h then return h end
    local ok2, pg = pcall(function() return pl:WaitForChild("PlayerGui", 5) end)
    if ok2 and pg then return pg end
    return pl:WaitForChild("PlayerGui")
end

local guiParent = getGuiParent()

local function cleanOldTraces()
    local parents = {guiParent}
    local pg = pl:FindFirstChild("PlayerGui")
    if pg and pg ~= guiParent then parents[#parents + 1] = pg end
    for _, p in ipairs(parents) do
        for _, n in ipairs({"RRCheatUI", "RRCheat_ESP"}) do
            pcall(function()
                local old = p:FindFirstChild(n)
                if old then old:Destroy() end
            end)
        end
    end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("Highlight") and d.Name == "RRCheatCham" then
            pcall(function() d:Destroy() end)
        end
    end
end
pcall(function()
    if getgenv then
        local prev = getgenv().RRCheat_Unload
        if type(prev) == "function" then prev() end
        getgenv().RRCheat_Unload = nil
    end
end)
cleanOldTraces()

local gui, espGui
local okGui = pcall(function()
    gui = inst("ScreenGui", {
        Name = "RRCheatUI", ResetOnSpawn = false, DisplayOrder = 1000000,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = guiParent,
    })
    espGui = inst("ScreenGui", {
        Name = "RRCheat_ESP", ResetOnSpawn = false, IgnoreGuiInset = true,
        DisplayOrder = 999999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = guiParent,
    })
end)
if not okGui or not gui or not espGui then
    guiParent = pl:WaitForChild("PlayerGui")
    gui = inst("ScreenGui", {Name = "RRCheatUI", ResetOnSpawn = false, DisplayOrder = 1000000, Parent = guiParent})
    espGui = inst("ScreenGui", {Name = "RRCheat_ESP", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999999, Parent = guiParent})
end

-- ============================================================
-- MAIN WINDOW
-- ============================================================
local main = inst("Frame", {
    Parent = gui, Name = "Window", Active = true, ZIndex = 10,
    Size = UDim2.fromOffset(640, 460),
    Position = UDim2.new(0.5, -320, 0.5, -230),
    BackgroundColor3 = C.bg, BorderSizePixel = 0, ClipsDescendants = true,
})
addCorner(main, 14)
addStroke(main, C.border, 1, 0.15)

local header = inst("Frame", {
    Parent = main, Name = "Header", Active = true,
    Size = UDim2.new(1, 0, 0, 46),
    BackgroundColor3 = C.panel, BorderSizePixel = 0, ZIndex = 11,
})
inst("Frame", {
    Parent = header, Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = C.border, BorderSizePixel = 0,
})

local logo = inst("Frame", {
    Parent = header, Size = UDim2.fromOffset(26, 26), Position = UDim2.fromOffset(14, 10),
    BackgroundColor3 = C.accent, BorderSizePixel = 0,
})
addCorner(logo, 8)
inst("UIGradient", {
    Parent = logo, Rotation = 45,
    Color = ColorSequence.new(C.accent, C.accent2),
})
inst("TextLabel", {
    Parent = logo, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
    Text = "R", Font = FONT_BOLD, TextSize = 16, TextColor3 = C.bg, ZIndex = 2,
})

inst("TextLabel", {
    Parent = header, BackgroundTransparency = 1, Position = UDim2.fromOffset(50, 7),
    Size = UDim2.fromOffset(200, 18), Text = "ROB RUSH", Font = FONT_BOLD,
    TextSize = 15, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
})
inst("TextLabel", {
    Parent = header, BackgroundTransparency = 1, Position = UDim2.fromOffset(51, 23),
    Size = UDim2.fromOffset(200, 14), Text = "internal suite  v1.0", Font = FONT_MED,
    TextSize = 11, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left,
})

local skipDrag = false
local function headerBtn(text, xoff, color)
    local b = inst("TextButton", {
        Parent = header, Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, xoff, 0, 9),
        BackgroundColor3 = C.surface, BorderSizePixel = 0, AutoButtonColor = false,
        Text = text, Font = FONT_BOLD, TextSize = 16, TextColor3 = color or C.muted, ZIndex = 12,
    })
    addCorner(b, 8)
    b.MouseEnter:Connect(function() b.BackgroundColor3 = C.surface2 end)
    b.MouseLeave:Connect(function() b.BackgroundColor3 = C.surface end)
    b.InputBegan:Connect(function() skipDrag = true end)
    return b
end

local menuVisible = true
local unload -- forward declaration
local btnMin = headerBtn("-", -40, C.muted)
local btnClose = headerBtn("x", -72, C.red)
bind(btnMin.Activated, function()
    menuVisible = false
    main.Visible = false
end)
bind(btnClose.Activated, function()
    if unload then unload() end
end)

-- dragging
local dragging, dragStart, dragStartPos = false, Vector2.zero, UDim2.new()
bind(header.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if skipDrag then skipDrag = false; return end
        dragging = true
        dragStart = input.Position
        dragStartPos = main.Position
    end
end)
bind(UIS.InputChanged, function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            dragStartPos.X.Scale, dragStartPos.X.Offset + delta.X,
            dragStartPos.Y.Scale, dragStartPos.Y.Offset + delta.Y
        )
    end
end)
bind(UIS.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
        skipDrag = false
    end
end)

-- sidebar
local sidebar = inst("Frame", {
    Parent = main, Size = UDim2.new(0, 150, 1, -46), Position = UDim2.new(0, 0, 0, 46),
    BackgroundColor3 = C.panel, BorderSizePixel = 0,
})
inst("Frame", {
    Parent = sidebar, Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0),
    BackgroundColor3 = C.border, BorderSizePixel = 0,
})

local contentHolder = inst("Frame", {
    Parent = main, Size = UDim2.new(1, -150, 1, -46), Position = UDim2.new(0, 150, 0, 46),
    BackgroundTransparency = 1, BorderSizePixel = 0,
})

-- toast
local toastFrame = inst("Frame", {
    Parent = main, Size = UDim2.fromOffset(300, 32),
    Position = UDim2.new(0, 150 + 245, 1, -16), AnchorPoint = Vector2.new(0.5, 1),
    BackgroundColor3 = C.surface2, BorderSizePixel = 0, Visible = false, ZIndex = 50,
})
addCorner(toastFrame, 10)
addStroke(toastFrame, C.accent, 1, 0.25)
local toastLbl = inst("TextLabel", {
    Parent = toastFrame, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
    Font = FONT_MED, TextSize = 12, TextColor3 = C.text, Text = "", ZIndex = 51,
})
local toastSeq = 0
local function toast(msg)
    toastSeq = toastSeq + 1
    local my = toastSeq
    toastLbl.Text = msg
    toastFrame.Visible = true
    task.delay(1.8, function()
        if toastSeq == my and toastFrame and toastFrame.Parent then
            toastFrame.Visible = false
        end
    end)
end

-- sidebar status
local statusBox = inst("Frame", {
    Parent = sidebar, Size = UDim2.new(0, 134, 0, 64), Position = UDim2.new(0, 8, 1, -72),
    BackgroundColor3 = C.surface, BorderSizePixel = 0,
})
addCorner(statusBox, 10)
local statusTargets = inst("TextLabel", {
    Parent = statusBox, BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6),
    Size = UDim2.fromOffset(114, 14), Font = FONT_MED, TextSize = 11, TextColor3 = C.muted,
    TextXAlignment = Enum.TextXAlignment.Left, Text = "targets: 0",
})
local statusShots = inst("TextLabel", {
    Parent = statusBox, BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 24),
    Size = UDim2.fromOffset(114, 14), Font = FONT_MED, TextSize = 11, TextColor3 = C.accent,
    TextXAlignment = Enum.TextXAlignment.Left, Text = "shots: 0",
})
local statusArmor = inst("TextLabel", {
    Parent = statusBox, BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 42),
    Size = UDim2.fromOffset(114, 14), Font = FONT_MED, TextSize = 11, TextColor3 = C.text,
    TextXAlignment = Enum.TextXAlignment.Left, Text = "armor: -/-",
})

-- pages
local TABS = {"Visual", "Combat", "Movement", "Keys", "Misc", "Config"}
local pages = {}
local tabButtons = {}
local activeTab = "Visual"

for i, name in ipairs(TABS) do
    local page = inst("ScrollingFrame", {
        Parent = contentHolder, Name = name, Visible = (name == activeTab),
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 2,
        ScrollBarImageColor3 = C.accent, ClipsDescendants = true,
    })
    addPadding(page, 14)
    inst("UIListLayout", {
        Parent = page, FillDirection = Enum.FillDirection.Vertical,
        SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8),
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
    })
    pages[name] = {frame = page}

    local btn = inst("TextButton", {
        Parent = sidebar, Size = UDim2.new(0, 138, 0, 34), Position = UDim2.new(0, 6, 0, 10 + (i - 1) * 38),
        BackgroundColor3 = C.surface, BackgroundTransparency = (name == activeTab) and 0 or 1,
        BorderSizePixel = 0, AutoButtonColor = false, Text = "",
    })
    addCorner(btn, 9)
    local bar = inst("Frame", {
        Parent = btn, Size = UDim2.fromOffset(3, 18), Position = UDim2.new(0, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = C.accent, BorderSizePixel = 0,
        Visible = (name == activeTab),
    })
    addCorner(bar, 2)
    local lbl = inst("TextLabel", {
        Parent = btn, BackgroundTransparency = 1, Position = UDim2.fromOffset(18, 0),
        Size = UDim2.new(1, -18, 1, 0), Font = FONT_MED, TextSize = 13,
        TextColor3 = (name == activeTab) and C.text or C.muted,
        TextXAlignment = Enum.TextXAlignment.Left, Text = name,
    })
    tabButtons[name] = {btn = btn, bar = bar, lbl = lbl}

    bind(btn.Activated, function()
        activeTab = name
        for k, p in pairs(pages) do p.frame.Visible = (k == name) end
        for k, tb in pairs(tabButtons) do
            local on = (k == name)
            tb.bar.Visible = on
            tb.lbl.TextColor3 = on and C.text or C.muted
            tb.btn.BackgroundTransparency = on and 0 or 1
        end
    end)
    bind(btn.MouseEnter, function()
        if activeTab ~= name then btn.BackgroundTransparency = 0.5 end
    end)
    bind(btn.MouseLeave, function()
        if activeTab ~= name then btn.BackgroundTransparency = 1 end
    end)
end

-- ============================================================
-- WIDGETS
-- ============================================================
local orderCounter = 0
local function nextOrder()
    orderCounter = orderCounter + 1
    return orderCounter
end

local refreshers = {}

local function addSection(pageName, title)
    return inst("TextLabel", {
        Parent = pages[pageName].frame, BackgroundTransparency = 1,
        Size = UDim2.new(1, -8, 0, 24), LayoutOrder = nextOrder(),
        Font = FONT_BOLD, TextSize = 12, TextColor3 = C.accent,
        TextXAlignment = Enum.TextXAlignment.Left, Text = string.upper(title),
    })
end

local function styleRow(row)
    addCorner(row, 10)
    addStroke(row, C.border, 1, 0.45)
    bind(row.MouseEnter, function()
        if row.BackgroundTransparency == 0 then row.BackgroundColor3 = C.surface2 end
    end)
    bind(row.MouseLeave, function() row.BackgroundColor3 = C.surface end)
end

local function addToggle(pageName, label, key, onChange)
    local row = inst("Frame", {
        Parent = pages[pageName].frame, Size = UDim2.new(1, -8, 0, 36),
        BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = nextOrder(), Active = true,
    })
    styleRow(row)
    inst("TextLabel", {
        Parent = row, BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -70, 1, 0), Font = FONT_MED, TextSize = 13,
        TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Text = label,
    })
    local pill = inst("Frame", {
        Parent = row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(38, 20), BackgroundColor3 = C.surface2, BorderSizePixel = 0,
    })
    addCorner(pill, 10)
    local knob = inst("Frame", {
        Parent = pill, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0),
        Size = UDim2.fromOffset(16, 16), BackgroundColor3 = C.text, BorderSizePixel = 0, ZIndex = 2,
    })
    addCorner(knob, 8)
    local function refresh()
        pill.BackgroundColor3 = cfg[key] and C.accent or C.surface2
        knob.Position = UDim2.new(0, cfg[key] and 20 or 2, 0.5, 0)
    end
    refresh()
    refreshers[#refreshers + 1] = refresh
    bind(row.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            cfg[key] = not cfg[key]
            refresh()
            if onChange then task.spawn(onChange) end
        end
    end)
    return row
end

local function addSlider(pageName, label, key, min, max, step, fmt, onChange)
    local fmtStr = fmt or "%.0f"
    local row = inst("Frame", {
        Parent = pages[pageName].frame, Size = UDim2.new(1, -8, 0, 48),
        BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = nextOrder(),
    })
    addCorner(row, 10)
    addStroke(row, C.border, 1, 0.45)
    inst("TextLabel", {
        Parent = row, BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 5),
        Size = UDim2.new(1, -90, 0, 16), Font = FONT_MED, TextSize = 13,
        TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Text = label,
    })
    local valLbl = inst("TextLabel", {
        Parent = row, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -12, 0, 5), Size = UDim2.fromOffset(80, 16),
        Font = FONT_MED, TextSize = 12, TextColor3 = C.accent,
        TextXAlignment = Enum.TextXAlignment.Right, Text = "",
    })
    local track = inst("Frame", {
        Parent = row, Position = UDim2.fromOffset(12, 30), Size = UDim2.new(1, -24, 0, 6),
        BackgroundColor3 = C.surface2, BorderSizePixel = 0, Active = true,
    })
    addCorner(track, 3)
    local fill = inst("Frame", {
        Parent = track, Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.accent,
        BorderSizePixel = 0, ZIndex = 1,
    })
    addCorner(fill, 3)
    local knob = inst("Frame", {
        Parent = track, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(12, 12), BackgroundColor3 = C.text, BorderSizePixel = 0, ZIndex = 2,
    })
    addCorner(knob, 6)

    local function apply(v, fire)
        v = math.clamp(v, min, max)
        if step > 0 then
            v = min + math.floor((v - min) / step + 0.5) * step
        end
        v = math.clamp(v, min, max)
        cfg[key] = v
        local frac = (max > min) and ((v - min) / (max - min)) or 0
        fill.Size = UDim2.new(frac, 0, 1, 0)
        knob.Position = UDim2.new(frac, 0, 0.5, 0)
        valLbl.Text = string.format(fmtStr, v)
        if fire and onChange then task.spawn(onChange) end
    end
    apply(cfg[key], false)
    refreshers[#refreshers + 1] = function() apply(cfg[key], false) end

    local dragging = false
    local function setFromPos(pos)
        local x = math.clamp((pos.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
        apply(min + (max - min) * x, false)
    end
    bind(track.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setFromPos(input.Position)
        end
    end)
    bind(UIS.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setFromPos(input.Position)
        end
    end)
    bind(UIS.InputEnded, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            if onChange then task.spawn(onChange) end
        end
    end)
    return row
end

local function addCycle(pageName, label, key, options, onChange)
    local row = inst("Frame", {
        Parent = pages[pageName].frame, Size = UDim2.new(1, -8, 0, 36),
        BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = nextOrder(), Active = true,
    })
    styleRow(row)
    inst("TextLabel", {
        Parent = row, BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -140, 1, 0), Font = FONT_MED, TextSize = 13,
        TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Text = label,
    })
    local valLbl = inst("TextLabel", {
        Parent = row, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(130, 20),
        Font = FONT_MED, TextSize = 12, TextColor3 = C.accent,
        TextXAlignment = Enum.TextXAlignment.Right, Text = "",
    })
    local function indexOfCurrent()
        for i, v in ipairs(options) do
            if v == cfg[key] then return i end
        end
        return 1
    end
    local idx = indexOfCurrent()
    local function refresh()
        idx = indexOfCurrent()
        valLbl.Text = "< " .. tostring(options[idx]) .. " >"
    end
    refresh()
    refreshers[#refreshers + 1] = refresh
    bind(row.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            idx = indexOfCurrent()
            idx = (idx % #options) + 1
            cfg[key] = options[idx]
            refresh()
            if onChange then task.spawn(onChange) end
        end
    end)
    return row
end

local function addButton(pageName, label, color, onClick)
    local btn = inst("TextButton", {
        Parent = pages[pageName].frame, Size = UDim2.new(1, -8, 0, 36),
        BackgroundColor3 = C.surface, BorderSizePixel = 0, AutoButtonColor = false,
        LayoutOrder = nextOrder(), Font = FONT_BOLD, TextSize = 13,
        TextColor3 = color or C.text, Text = label,
    })
    addCorner(btn, 10)
    addStroke(btn, color or C.border, 1, color and 0.55 or 0.45)
    bind(btn.MouseEnter, function() btn.BackgroundColor3 = C.surface2 end)
    bind(btn.MouseLeave, function() btn.BackgroundColor3 = C.surface end)
    bind(btn.Activated, function() onClick() end)
    return btn
end

local function addNote(pageName, text, height)
    return inst("TextLabel", {
        Parent = pages[pageName].frame, BackgroundTransparency = 1,
        Size = UDim2.new(1, -8, 0, height or 32), LayoutOrder = nextOrder(),
        Font = FONT_REG, TextSize = 11, TextColor3 = C.muted,
        TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top, Text = text,
    })
end

local keyRows = {}
local bindingTarget = nil
local keybindDefs = {
    {key = "menuKey", label = "Toggle menu", status = "menu"},
    {key = "aimKey", label = "Toggle aim", status = "aim"},
    {key = "autoFireKey", label = "Toggle Auto Fire", status = "autofire"},
    {key = "carFlyKey", label = "Toggle CarFly", status = "carfly"},
    {key = "antiAimKey", label = "Toggle AntiAim", status = "antiaim"},
}

local function keyName(code)
    if not code then return "-" end
    local s = tostring(code)
    return (s:gsub("Enum%.KeyCode%.", ""))
end

local keysActiveLbl = nil
local hotkeysRefresh = nil

local function activeSummary()
    local parts = {}
    local function add(on, name)
        if on then parts[#parts + 1] = name end
    end
    if cfg.silentAim then
        if cfg.aimOnKey then
            add(true, "Silent aim " .. (cfg.aimActive and "[ON]" or "[OFF]"))
        else
            add(true, "Silent aim [ALWAYS]")
        end
    end
    add(cfg.autoFire, "Auto Fire [ON]")
    add(cfg.triggerbot, "Triggerbot")
    add(cfg.noSpread, "No Spread")
    add(cfg.noRecoil, "No Recoil")
    add(cfg.speedOn, "Speed " .. string.format("%.0f", cfg.speed))
    add(cfg.antiAim, "AntiAim")
    add(cfg.carFly, "CarFly " .. string.format("%.0f", cfg.carFlySpeed))
    add(cfg.chams, "Chams (players)")
    add(cfg.esp, "ESP (players)")
    add(cfg.espSkeleton, "Skeleton")
    add(cfg.radar, "Radar")
    add(cfg.hitLog, "Hit log")
    if #parts == 0 then return "none" end
    return table.concat(parts, " | ")
end

local function keySummary()
    return string.format("Menu: %s   Aim: %s   Auto Fire: %s   CarFly: %s   AntiAim: %s",
        keyName(cfg.menuKey), keyName(cfg.aimKey), keyName(cfg.autoFireKey), keyName(cfg.carFlyKey), keyName(cfg.antiAimKey))
end

local function refreshKeyRows()
    for _, def in ipairs(keybindDefs) do
        local row = keyRows[def.key]
        if row then
            if bindingTarget == def.key then
                row.btn.Text = "press a key..."
                row.btn.TextColor3 = C.yellow
            else
                row.btn.Text = keyName(cfg[def.key])
                row.btn.TextColor3 = C.accent
            end
            if def.status == "aim" then
                local on = cfg.silentAim and ((not cfg.aimOnKey) or cfg.aimActive)
                row.statusLbl.Text = "AIM: " .. (on and "ON" or "OFF")
                row.statusLbl.TextColor3 = on and C.green or C.muted
            elseif def.status == "autofire" then
                row.statusLbl.Text = "AUTO FIRE: " .. (cfg.autoFire and "ON" or "OFF")
                row.statusLbl.TextColor3 = cfg.autoFire and C.green or C.muted
            elseif def.status == "carfly" then
                row.statusLbl.Text = "CARFLY: " .. (cfg.carFly and "ON" or "OFF")
                row.statusLbl.TextColor3 = cfg.carFly and C.green or C.muted
            elseif def.status == "antiaim" then
                row.statusLbl.Text = "ANTIAIM: " .. (cfg.antiAim and "ON" or "OFF")
                row.statusLbl.TextColor3 = cfg.antiAim and C.green or C.muted
            else
                row.statusLbl.Text = string.format("menu: %s", menuVisible and "open" or "hidden")
                row.statusLbl.TextColor3 = C.muted
            end
        end
    end
    if keysActiveLbl then
        keysActiveLbl.Text = activeSummary()
    end
    if hotkeysRefresh then hotkeysRefresh() end
end

local function addKeybindRow(pageName, def)
    local row = inst("Frame", {
        Parent = pages[pageName].frame, Size = UDim2.new(1, -8, 0, 44),
        BackgroundColor3 = C.surface, BorderSizePixel = 0, LayoutOrder = nextOrder(),
    })
    styleRow(row)
    inst("TextLabel", {
        Parent = row, BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 5),
        Size = UDim2.new(1, -150, 0, 16), Font = FONT_MED, TextSize = 13,
        TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Text = def.label,
    })
    local statusLbl = inst("TextLabel", {
        Parent = row, BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 23),
        Size = UDim2.new(1, -150, 0, 14), Font = FONT_REG, TextSize = 11,
        TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left, Text = "",
    })
    local btn = inst("TextButton", {
        Parent = row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(120, 28), BackgroundColor3 = C.surface2, BorderSizePixel = 0,
        AutoButtonColor = false, Font = FONT_MED, TextSize = 12, TextColor3 = C.accent, Text = "",
    })
    addCorner(btn, 8)
    bind(btn.MouseEnter, function() if bindingTarget ~= def.key then btn.BackgroundColor3 = C.border end end)
    bind(btn.MouseLeave, function() btn.BackgroundColor3 = C.surface2 end)
    bind(btn.Activated, function()
        bindingTarget = (bindingTarget == def.key) and nil or def.key
        refreshKeyRows()
    end)
    keyRows[def.key] = {btn = btn, statusLbl = statusLbl}
end

-- ============================================================
-- CONFIG SAVE / LOAD
-- ============================================================
local cfgFile = "rrcheat_config.json"
local keybindKeys = {
    menuKey = true,
    aimKey = true,
    autoFireKey = true,
    carFlyKey = true,
    antiAimKey = true,
}

local function saveConfig()
    local data = {}
    for k, v in pairs(cfg) do
        if k ~= "unloaded" and k ~= "aimActive" and k ~= "autoFire" and v ~= nil then
            local t = typeof(v)
            if t == "EnumItem" then
                data[k] = v.Name
            elseif t ~= "Color3" then
                data[k] = v
            end
        end
    end
    local ok = pcall(function() writefile(cfgFile, HttpService:JSONEncode(data)) end)
    toast(ok and "config saved" or "save failed")
end

local function loadConfig(silent)
    local ok, raw = pcall(function() return readfile(cfgFile) end)
    if not ok or not raw or raw == "" then
        if not silent then toast("no config file") end
        return false
    end
    local ok2, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if not ok2 or type(data) ~= "table" then
        if not silent then toast("bad config") end
        return false
    end
    for k, v in pairs(data) do
        if k ~= "unloaded" and k ~= "aimActive" and k ~= "autoFire" and cfg[k] ~= nil then
            if keybindKeys[k] and type(v) == "string" then
                local ok3, enumVal = pcall(function() return Enum.KeyCode[v] end)
                if ok3 and typeof(enumVal) == "EnumItem" and enumVal ~= Enum.KeyCode.Unknown then
                    cfg[k] = enumVal
                end
            elseif typeof(cfg[k]) == typeof(v) then
                cfg[k] = v
            end
        end
    end
    cfg.speed = math.clamp(cfg.speed, 16, 22)
    cfg.part = (cfg.part == "Chest" and "All") or cfg.part
    if cfg.weaponSlot ~= "Auto" and cfg.weaponSlot ~= "Slot 0" and cfg.weaponSlot ~= "Slot 1" then
        cfg.weaponSlot = tonumber(cfg.weaponSlot) == 1 and "Slot 1" or (tonumber(cfg.weaponSlot) == 0 and "Slot 0" or "Auto")
    end
    for _, fn in ipairs(refreshers) do fn() end
    refreshKeyRows()
    if not silent then toast("config loaded") end
    return true
end

-- ============================================================
-- RUNTIME FORWARD DECLS
-- ============================================================
local getTargets, refreshTargetsNow, clearEspEntities

-- AntiAim runtime (server-side pose spoof, local character untouched)
local antiAimState = {
    char = nil,
    hum = nil,
    hrp = nil,
    fake = false,
    savedCF = nil,
    baseStrikes = nil,
}

-- ============================================================
-- PAGES CONTENT
-- ============================================================
-- Visual
addSection("Visual", "ESP")
addToggle("Visual", "ESP enabled", "esp")
addToggle("Visual", "Boxes", "espBox")
addToggle("Visual", "Health bars", "espHp")
addToggle("Visual", "Names", "espName")
addToggle("Visual", "Role tag", "espRole")
addToggle("Visual", "Distance", "espDist")
addToggle("Visual", "Weapon", "espWeapon")
addToggle("Visual", "Balance (cash in inventory)", "espCash")
addToggle("Visual", "Armor bar + value", "espArmor")
addToggle("Visual", "Skeleton", "espSkeleton")
addToggle("Visual", "Chams (players only)", "chams")
addToggle("Visual", "Visibility dim", "visCheck")
addSlider("Visual", "Render distance", "renderDist", 100, 3000, 25, "%.0f")

addNote("Visual", "Radar is draggable by its body and rotates with your camera so forward is always up. It renders the game's own city map tiles underneath the target dots.", 32)
addNote("Visual", "Balance shows the cash a player is carrying with them (RRDirtyCash, the cash item in the inventory), not the bank account (RRCash), in gold text. Above 9999 it shows 10к$, 11к$, 12к$ and so on. Armor reads RRArmor/RRArmorMax.", 52)
addSection("Visual", "Overlay")
addToggle("Visual", "Radar", "radar")
addSlider("Visual", "Radar range", "radarRange", 60, 1500, 20, "%.0f")
addToggle("Visual", "FOV circle", "fovCircle")
addToggle("Visual", "Hit log", "hitLog")
addToggle("Visual", "HUD", "hud")
addToggle("Visual", "Hotkeys panel (draggable)", "showActive")

-- Combat
addSection("Combat", "Aimbot")
addToggle("Combat", "Silent aim", "silentAim")
addToggle("Combat", "Aim key toggle", "aimOnKey")
addToggle("Combat", "Auto Fire", "autoFire")
addToggle("Combat", "Triggerbot (crosshair only)", "triggerbot")
addToggle("Combat", "Skip knocked / KO players", "ignoreKnocked")
addToggle("Combat", "No Spread", "noSpread")
addToggle("Combat", "No Recoil", "noRecoil")
addToggle("Combat", "Auto equip weapon", "autoEquip")
addCycle("Combat", "Target part", "part", {"All", "Head", "Chest", "Belly", "Legs"})
addCycle("Combat", "Target filter", "filter", {"All", "Criminal", "Police", "Officer", "Civilian"})
addToggle("Combat", "Target players", "targetPlayers")
addToggle("Combat", "Target NPCs", "targetNpcs")
addSlider("Combat", "FOV radius", "fov", 40, 700, 10, "%.0f")
addSlider("Combat", "Max distance", "maxDist", 50, 900, 10, "%.0f")
addSlider("Combat", "Fire delay", "fireDelay", 0.05, 0.60, 0.01, "%.2f")
addCycle("Combat", "Weapon slot", "weaponSlot", {"Auto", "Slot 0", "Slot 1"})
addNote("Combat", "Aim toggles with LeftAlt, Auto Fire with T. Weapon slot Auto follows the gun you hold and works with every gun. Target part All picks the visible body part closest to the crosshair, including players in cars. No Spread/No Recoil hook the game's GunFeel module.", 72)

-- Movement
addSection("Movement", "Character")
addToggle("Movement", "Speed hack", "speedOn")
addSlider("Movement", "Walk speed", "speed", 16, 22, 1, "%.0f")
addSection("Movement", "Anti-Aim")
addToggle("Movement", "AntiAim (server flip 180)", "antiAim")
addNote("Movement", "AntiAim leaves your own client completely normal: model visible, camera, WASD, aiming and shooting all stay untouched. Only the orientation sent to the server is changed: other players receive your character flipped 180 degrees while your position stays exactly where it is, so position checks and movement are never disturbed and turning it off deals no damage and causes no pull-back. It skips itself while knocked, dead, hidden, seated, swimming, climbing or in a car. Toggle with the AntiAim key (default V, rebind on Keys).", 88)
addSection("Movement", "Vehicle")
addToggle("Movement", "CarFly (drive seat, WASD + Space/Ctrl)", "carFly")
addSlider("Movement", "CarFly speed", "carFlySpeed", 20, 300, 5, "%.0f")
addNote("Movement", "Walk speed caps at 22. CarFly moves relative to your camera: W forward, S back, A left, D right, Space up, Ctrl down, and turns off vehicle collision while flying so you pass through anything. Toggle with the CarFly key (default G, rebind on Keys).", 60)

-- Keys
addSection("Keys", "Keybind list")
addNote("Keys", "Click a key box, then press any key to bind it. Escape cancels. Keybinds are saved and loaded with the config.", 44)
for _, def in ipairs(keybindDefs) do
    addKeybindRow("Keys", def)
end
addSection("Keys", "Active functions")
keysActiveLbl = inst("TextLabel", {
    Parent = pages["Keys"].frame, BackgroundColor3 = C.surface, BorderSizePixel = 0,
    Size = UDim2.new(1, -8, 0, 64), LayoutOrder = nextOrder(), Font = FONT_MED, TextSize = 12,
    TextColor3 = C.green, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Center, Text = "none",
})
addCorner(keysActiveLbl, 10)
addStroke(keysActiveLbl, C.border, 1, 0.45)
inst("UIPadding", {
    Parent = keysActiveLbl, PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
    PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
})
addButton("Keys", "Reset keybinds to defaults", nil, function()
    cfg.menuKey = Enum.KeyCode.RightShift
    cfg.aimKey = Enum.KeyCode.LeftAlt
    cfg.autoFireKey = Enum.KeyCode.T
    cfg.carFlyKey = Enum.KeyCode.G
    cfg.antiAimKey = Enum.KeyCode.V
    refreshKeyRows()
    toast("keybinds reset")
end)
addButton("Keys", "Reset active toggles", nil, function()
    cfg.aimActive = false
    cfg.autoFire = false
    cfg.carFly = false
    cfg.antiAim = false
    cfg.noSpread = false
    cfg.noRecoil = false
    for _, fn in ipairs(refreshers) do fn() end
    refreshKeyRows()
    toast("toggles reset")
end)

-- Misc
addSection("Misc", "Info")
addNote("Misc", "Menu: RightShift\nAim toggle: LeftAlt\nAuto Fire toggle: T\nCarFly toggle: G\nAntiAim toggle: V\nBind any key on the Keys tab. Hotkeys panel is shown on-screen and can be dragged anywhere. Active functions are shown on the Keys tab.", 104)
addSection("Misc", "Actions")
addButton("Misc", "Refresh targets list", nil, function()
    refreshTargetsNow()
    toast("targets: " .. #getTargets())
end)
addButton("Misc", "Clear entity cache", nil, function()
    clearEspEntities()
    toast("esp cache cleared")
end)

-- Config
addSection("Config", "Profile")
addButton("Config", "Save config", C.green, saveConfig)
addButton("Config", "Load config", C.accent, loadConfig)
addNote("Config", "Config auto-loads on startup when a saved profile exists. Save config stores toggles, sliders and keybinds.", 44)
addSection("Config", "Session")
addButton("Config", "Unload and clean all traces", C.red, function()
    if unload then unload() end
end)
addNote("Config", "Unload destroys both ScreenGuis, every Highlight, ESP frame and connection, restores AntiAim (your real pose is kept, nothing is left at the server pose), stops GunFeel hooks, clears car velocity, and restores WalkSpeed on your character. No globals, folders or hooks are left behind.", 60)

-- ============================================================
-- TARGETS
-- ============================================================
local targets = {}
local targetSet = {}
local targetIsPlayer = {}
local lastTargetRefresh = 0

local function roleColor(role)
    if role == "Criminal" then return C.red end
    if role == "Police" then return C.accent end
    if role == "Officer" then return C.yellow end
    if role == "Civilian" then return Color3.fromRGB(150, 205, 165) end
    return Color3.fromRGB(190, 200, 215)
end

local function fmtMoney(v)
    v = math.floor((tonumber(v) or 0) + 0.5)
    if v < 0 then v = 0 end
    if v > 9999 then
        return string.format("%dк$", v // 1000)
    end
    return tostring(v) .. "$"
end

-- cash on hand: the money a player is carrying in their inventory.
-- RRDirtyCash is that amount (the cash_1 item tooltip shows it as "Dirty cash");
-- RRInv only stores a single cash_1 stack marker without the amount.
-- RRCash is the bank account and is never used here.
local function onHandCash(p)
    local v = tonumber(p:GetAttribute("RRDirtyCash")) or 0
    if v < 0 then v = 0 end
    return v
end

local function matchesFilter(t)
    local f = cfg.filter
    if f == "All" then return true end
    return t.role == f
end

local function vehicleOf(hum)
    local seat = hum and hum.SeatPart
    if not seat then return nil end
    local cars = workspace:FindFirstChild("Cars")
    local anc = seat
    for _ = 1, 6 do
        if not anc or anc == workspace then break end
        if anc:IsA("Model") and (anc:GetAttribute("CarKey") ~= nil or (cars and anc.Parent == cars) or anc:FindFirstChild("Chassis")) then
            return anc
        end
        anc = anc.Parent
    end
    return nil
end

refreshTargetsNow = function()
    local list = {}
    local set = {}
    local isPlayer = {}
    local ch = pl.Character
    local myHr = ch and ch:FindFirstChild("HumanoidRootPart")
    local myPos = myHr and myHr.Position or Vector3.zero
    local maxR = math.max(cfg.renderDist, cfg.maxDist, cfg.radarRange) + 60

    if cfg.targetPlayers then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= pl and p.Character then
                local m = p.Character
                local hum = m:FindFirstChildOfClass("Humanoid")
                local hr = m:FindFirstChild("HumanoidRootPart")
                local head = m:FindFirstChild("RRHitHead") or m:FindFirstChild("Head")
                if hum and hum.Health > 0 and hr and head then
                    local d = (hr.Position - myPos).Magnitude
                    if d <= maxR then
                        local role = tostring(p:GetAttribute("RRRole") or "Civilian")
                        list[#list + 1] = {
                            model = m, hum = hum, hr = hr, head = head,
                            kind = "Player", name = p.Name, role = role, player = p,
                            cash = onHandCash(p),
                            vehicle = vehicleOf(hum),
                        }
                        set[m] = true
                        isPlayer[m] = true
                    end
                end
            end
        end
    end

    if cfg.targetNpcs then
        local folder = workspace:FindFirstChild("RRNpcs")
        if folder then
            for _, m in ipairs(folder:GetChildren()) do
                local hum = m:FindFirstChildOfClass("Humanoid")
                local hr = m:FindFirstChild("HumanoidRootPart")
                local head = m:FindFirstChild("RRHitHead") or m:FindFirstChild("Head")
                if hum and hum.Health > 0 and hr and head then
                    local d = (hr.Position - myPos).Magnitude
                    if d <= maxR then
                        local role = tostring(m:GetAttribute("RRKind") or "Civilian")
                        list[#list + 1] = {
                            model = m, hum = hum, hr = hr, head = head,
                            kind = "NPC", name = role, role = role,
                        }
                        set[m] = true
                        isPlayer[m] = false
                    end
                end
            end
        end
    end

    targets = list
    targetSet = set
    targetIsPlayer = isPlayer
    lastTargetRefresh = os.clock()
end

getTargets = function()
    return targets
end

-- ============================================================
-- RAYCAST / LOS
-- ============================================================
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function hasLOS(fromPos, part, model, vehicle)
    local ch = pl.Character
    if not ch or not part or not part.Parent then return false end
    rayParams.FilterDescendantsInstances = {ch}
    local res = workspace:Raycast(fromPos, part.Position - fromPos, rayParams)
    if not res then return true end
    if res.Instance:IsDescendantOf(model) then return true end
    if vehicle and res.Instance:IsDescendantOf(vehicle) then return true end
    return false
end

local losCache = {}

local function isVisibleCached(t, part, now)
    if not cfg.visCheck then return true end
    local e = losCache[t.model]
    if e and (now - e.t) < 0.25 then return e.v end
    local ch = pl.Character
    local head = ch and (ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart"))
    if not head then return false end
    local v = hasLOS(head.Position, part, t.model, t.vehicle)
    losCache[t.model] = {t = now, v = v}
    return v
end

local function w2s(pos)
    local sp, on = workspace.CurrentCamera:WorldToViewportPoint(pos)
    if on and sp.Z > 0 then
        return Vector2.new(sp.X, sp.Y), true
    end
    return Vector2.zero, false
end

-- ============================================================
-- ESP
-- ============================================================
local espEntries = {}
local chams = {}

local SKEL_PAIRS = {
    {"Head", "UpperTorso"},
    {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "LeftUpperArm"},
    {"LeftUpperArm", "LeftLowerArm"},
    {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"},
    {"RightUpperArm", "RightLowerArm"},
    {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"},
    {"LeftUpperLeg", "LeftLowerLeg"},
    {"LeftLowerLeg", "LeftFoot"},
    {"LowerTorso", "RightUpperLeg"},
    {"RightUpperLeg", "RightLowerLeg"},
    {"RightLowerLeg", "RightFoot"},
}

local function setLine(line, a, b, color, thick, transp)
    local dx, dy = b.X - a.X, b.Y - a.Y
    local len = math.sqrt(dx * dx + dy * dy)
    line.Position = UDim2.fromOffset(a.X, a.Y)
    line.Size = UDim2.fromOffset(math.max(len, 0.1), thick or 1.2)
    line.Rotation = math.deg(math.atan2(dy, dx))
    line.BackgroundColor3 = color
    line.BackgroundTransparency = transp or 0.25
    line.Visible = true
end

local function sanitizeInfoText(value)
    return (tostring(value):gsub("[<>]", ""))
end

local function createEspEntry(model)
    local frame = inst("Frame", {
        Parent = espGui, BackgroundTransparency = 1, BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0), Visible = false, ZIndex = 2,
    })
    local box = inst("Frame", {
        Parent = frame, BackgroundTransparency = 1, BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
    })
    local boxStroke = addStroke(box, C.text, 1.5, 0)
    local hpBg = inst("Frame", {
        Parent = frame, BackgroundColor3 = Color3.fromRGB(8, 10, 14), BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(0, -4, 0, 0),
        Size = UDim2.new(0, 4, 1, 0),
    })
    local hpFill = inst("Frame", {
        Parent = hpBg, BackgroundColor3 = C.green, BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0),
        Size = UDim2.new(1, 0, 1, 0),
    })
    local armBg = inst("Frame", {
        Parent = frame, BackgroundColor3 = Color3.fromRGB(8, 10, 14), BorderSizePixel = 0,
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(0, -10, 0, 0),
        Size = UDim2.new(0, 4, 1, 0), Visible = false,
    })
    local armFill = inst("Frame", {
        Parent = armBg, BackgroundColor3 = C.accent, BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0),
        Size = UDim2.new(1, 0, 1, 0),
    })
    local nameLbl = inst("TextLabel", {
        Parent = frame, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 0, -3), Size = UDim2.new(1, 200, 0, 14),
        Font = FONT_BOLD, TextSize = 12, TextColor3 = C.text,
        TextStrokeTransparency = 0.55, TextStrokeColor3 = Color3.new(0, 0, 0),
        Text = "", ZIndex = 3,
    })
    local infoLbl = inst("TextLabel", {
        Parent = frame, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 1, 3), Size = UDim2.new(1, 420, 0, 13),
        Font = FONT_MED, TextSize = 11, TextColor3 = C.muted,
        TextStrokeTransparency = 0.6, TextStrokeColor3 = Color3.new(0, 0, 0),
        RichText = true, Text = "", ZIndex = 3,
    })
    local skel = inst("Frame", {
        Parent = espGui, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(),
    })
    local lines = {}
    for i = 1, #SKEL_PAIRS do
        lines[i] = inst("Frame", {
            Parent = skel, BackgroundColor3 = C.text, BackgroundTransparency = 0.25,
            BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5),
            Size = UDim2.fromOffset(1, 1), Visible = false, ZIndex = 2,
        })
    end
    return {
        frame = frame, box = box, boxStroke = boxStroke,
        hpBg = hpBg, hpFill = hpFill, armBg = armBg, armFill = armFill,
        name = nameLbl, info = infoLbl,
        skel = skel, lines = lines,
    }
end

clearEspEntities = function()
    for model, e in pairs(espEntries) do
        if e.frame then e.frame:Destroy() end
        if e.skel then e.skel:Destroy() end
    end
    table.clear(espEntries)
    for model, hl in pairs(chams) do
        if hl then pcall(function() hl:Destroy() end) end
    end
    table.clear(chams)
    table.clear(losCache)
end

local function syncChams()
    for model, hl in pairs(chams) do
        if not cfg.chams or not targetIsPlayer[model] or not hl.Parent then
            pcall(function() hl:Destroy() end)
            chams[model] = nil
        end
    end
    if not cfg.chams then return end
    for _, t in ipairs(targets) do
        if t.kind == "Player" and t.hum.Health > 0 then
            local model = t.model
            local col = roleColor(t.role)
            local hl = chams[model]
            if not hl or not hl.Parent then
                for _, c in ipairs(model:GetChildren()) do
                    if c.Name == "RRCheatCham" then c:Destroy() end
                end
                hl = inst("Highlight", {
                    Name = "RRCheatCham", Parent = model, Adornee = model,
                    FillTransparency = 0.72, OutlineTransparency = 0,
                    DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
                })
                chams[model] = hl
            end
            hl.FillColor = col
            hl.OutlineColor = col
            hl.Enabled = true
        end
    end
end

local function purgeStrayChams()
    local allowed = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then allowed[p.Character] = true end
    end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("Highlight") and d.Name == "RRCheatCham" then
            if not d.Parent or not allowed[d.Parent] then
                pcall(function() d:Destroy() end)
            end
        end
    end
end
local function renderESP(now)
    syncChams()

    if not cfg.esp then
        for _, e in pairs(espEntries) do
            e.frame.Visible = false
            e.skel.Visible = false
        end
        return
    end

    local cam = workspace.CurrentCamera
    local camPos = cam.CFrame.Position
    local seen = {}

    for _, t in ipairs(targets) do
        local model = t.model
        local hr = t.hr
        local head = t.head
        -- visual overlays are players only, NPCs are never highlighted
        if t.kind == "Player" and hr and hr.Parent and head and head.Parent and t.hum.Health > 0 then
            local dist = (hr.Position - camPos).Magnitude
            if dist <= cfg.renderDist then
                local col = roleColor(t.role)

                local spTop, onTop = w2s(head.Position + Vector3.new(0, 0.5, 0))
                local spBot, onBot = w2s(hr.Position - Vector3.new(0, 3.0, 0))
                if onTop and onBot and spBot.Y > spTop.Y then
                    local rawH = spBot.Y - spTop.Y
                    if rawH > 0.2 and rawH < 4000 then
                        -- far targets shrink below a few pixels: keep a minimum
                        -- 6px box centered on the target instead of hiding them
                        local h = math.max(rawH, 6)
                        local w = math.clamp(rawH * 0.46, 6, 380)
                        local cx = (spTop.X + spBot.X) * 0.5
                        local cy = (spTop.Y + spBot.Y) * 0.5
                        local topY = cy - h * 0.5
                        local entry = espEntries[model]
                        if not entry then
                            entry = createEspEntry(model)
                            espEntries[model] = entry
                        end
                        seen[model] = true
                        entry.frame.Visible = true
                        entry.frame.Position = UDim2.fromOffset(cx, topY)
                        entry.frame.Size = UDim2.fromOffset(w, h)

                        local vis = isVisibleCached(t, head, now)
                        local dim = (not vis) and 0.5 or 0
                        entry.box.Visible = cfg.espBox
                        entry.boxStroke.Color = col
                        entry.boxStroke.Transparency = dim
                        entry.hpBg.Visible = cfg.espHp
                        entry.name.Visible = cfg.espName
                        if cfg.espHp then
                            local frac = math.clamp(t.hum.Health / math.max(1, t.hum.MaxHealth), 0, 1)
                            entry.hpFill.Size = UDim2.new(1, 0, frac, 0)
                            entry.hpFill.BackgroundColor3 = Color3.new(1 - 0.55 * frac, 0.35 + 0.60 * frac, 0.35 + 0.20 * frac)
                        end
                        entry.name.Text = tostring(t.name)
                        entry.name.TextColor3 = col
                        entry.name.TextTransparency = dim * 0.6
                        local armorN = tonumber(t.player:GetAttribute("RRArmor")) or 0
                        local armorMax = tonumber(t.player:GetAttribute("RRArmorMax")) or 0
                        local hasArmor = armorMax > 0 or armorN > 0
                        entry.armBg.Visible = cfg.espArmor and hasArmor
                        if cfg.espArmor and hasArmor then
                            local af = armorMax > 0 and math.clamp(armorN / armorMax, 0, 1) or 1
                            entry.armFill.Size = UDim2.new(1, 0, af, 0)
                            entry.armFill.BackgroundColor3 = af <= 0.3 and C.red or C.accent
                        end
                        local parts = {}
                        if cfg.espRole and t.kind == "Player" then parts[#parts + 1] = sanitizeInfoText(t.role) end
                        if cfg.espDist then parts[#parts + 1] = sanitizeInfoText(string.format("%dm", math.floor(dist))) end
                        if cfg.espWeapon and t.player then
                            local wp = t.player:GetAttribute("RREq_weapon_0")
                            if wp then parts[#parts + 1] = sanitizeInfoText(wp) end
                        end
                        if cfg.espCash then
                            parts[#parts + 1] = '<font color="#FFD166">cash ' .. fmtMoney(t.cash or 0) .. '</font>'
                        end
                        if cfg.espArmor and hasArmor then
                            if armorMax > 0 then
                                parts[#parts + 1] = sanitizeInfoText(string.format("armor %d/%d", math.floor(armorN), math.floor(armorMax)))
                            else
                                parts[#parts + 1] = sanitizeInfoText(string.format("armor %d", math.floor(armorN)))
                            end
                        end
                        entry.info.Visible = (#parts > 0)
                        entry.info.Text = table.concat(parts, " | ")
                        entry.info.TextTransparency = 0.15 + dim * 0.5

                        if cfg.espSkeleton then
                            entry.skel.Visible = true
                            for i, pair in ipairs(SKEL_PAIRS) do
                                local pa = model:FindFirstChild(pair[1])
                                local pb = model:FindFirstChild(pair[2])
                                local line = entry.lines[i]
                                if pa and pb and pa:IsA("BasePart") and pb:IsA("BasePart") then
                                    local a, onA = w2s(pa.Position)
                                    local b, onB = w2s(pb.Position)
                                    if onA and onB then
                                        setLine(line, a, b, col, 1.2, 0.25 + dim)
                                    else
                                        line.Visible = false
                                    end
                                else
                                    line.Visible = false
                                end
                            end
                        else
                            entry.skel.Visible = false
                        end
                    end
                end
            end
        end
    end

    for model, e in pairs(espEntries) do
        if not seen[model] then
            e.frame.Visible = false
            e.skel.Visible = false
        end
    end
end

-- ============================================================
-- RADAR
-- ============================================================
local RADAR_SIZE = 170
local radar = inst("Frame", {
    Parent = espGui, Name = "Radar", AnchorPoint = Vector2.new(0, 0),
    Position = UDim2.new(1, -16 - RADAR_SIZE, 0, 16), Size = UDim2.fromOffset(RADAR_SIZE, RADAR_SIZE),
    BackgroundColor3 = Color3.fromRGB(20, 28, 31), BorderSizePixel = 0, Visible = cfg.radar,
    ClipsDescendants = true, Active = true,
})
addCorner(radar, 12)
addStroke(radar, C.border, 1, 0.25)
local radarClip = inst("Frame", {
    Parent = radar, Name = "MapClip", Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, 0),
    BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true,
})
local radarMap = inst("Frame", {
    Parent = radarClip, Name = "MapRotator", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromOffset(RADAR_SIZE * 0.5, RADAR_SIZE * 0.5),
    Size = UDim2.fromOffset(RADAR_SIZE, RADAR_SIZE), BackgroundTransparency = 1, BorderSizePixel = 0,
})
inst("TextLabel", {
    Parent = radar, BackgroundTransparency = 1, Position = UDim2.fromOffset(9, 5),
    Size = UDim2.fromOffset(80, 12), Font = FONT_BOLD, TextSize = 10,
    TextColor3 = C.text, TextTransparency = 0.25, TextStrokeTransparency = 0.55, TextStrokeColor3 = Color3.new(0, 0, 0),
    TextXAlignment = Enum.TextXAlignment.Left, Text = "RADAR", ZIndex = 5,
})
local radarArrow = inst("TextLabel", {
    Parent = radar, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromOffset(RADAR_SIZE * 0.5, RADAR_SIZE * 0.5), Size = UDim2.fromOffset(22, 22),
    Font = FONT_BOLD, TextSize = 20, TextColor3 = C.accent, TextStrokeTransparency = 0.4,
    TextStrokeColor3 = Color3.new(0, 0, 0), Text = "▲", ZIndex = 6,
})
if not cfg.radarInited then
    local vp0 = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
    cfg.radarX = math.floor(vp0.X - RADAR_SIZE - 16)
    cfg.radarY = 16
    cfg.radarInited = true
end
local radarDots = {}
local radarMapData, radarTiles, lastMapTry = nil, {}, -10

local function loadRadarMap()
    if radarMapData then return true end
    lastMapTry = os.clock()
    local ok, md = pcall(function()
        local ps = pl:FindFirstChild("PlayerScripts")
        local cm = ps and ps:FindFirstChild("CityMapClient")
        local mdm = cm and cm:FindFirstChild("MapData")
        if not mdm then return nil end
        return require(mdm)
    end)
    if not ok or type(md) ~= "table" then return false end
    if type(md.xMin) ~= "number" or type(md.xMax) ~= "number" or type(md.zMin) ~= "number" or type(md.zMax) ~= "number" then return false end
    local cols = (md.tiles and tonumber(md.tiles.columns)) or 3
    local rows = (md.tiles and tonumber(md.tiles.rows)) or 2
    local imgs = (md.tiles and md.tiles.images) or {}
    if #imgs == 0 and md.image then imgs = {md.image}; cols, rows = 1, 1 end
    if #imgs == 0 then return false end
    radarMapData = {xMin = md.xMin, xMax = md.xMax, zMin = md.zMin, zMax = md.zMax, cols = cols, rows = rows}
    for i, img in ipairs(imgs) do
        radarTiles[i] = inst("ImageLabel", {
            Parent = radarMap, BackgroundTransparency = 1, BorderSizePixel = 0,
            Image = tostring(img), ScaleType = Enum.ScaleType.Stretch, ZIndex = 1,
            ImageTransparency = 0.05, Visible = false,
        })
    end
    return true
end
loadRadarMap()

-- radar drag
local radarDragging, radarDragStart, radarDragPos = false, Vector2.zero, Vector2.zero
bind(radar.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        radarDragging = true
        radarDragStart = input.Position
        radarDragPos = Vector2.new(radar.Position.X.Offset, radar.Position.Y.Offset)
    end
end)
bind(UIS.InputChanged, function(input)
    if radarDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - radarDragStart
        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
        local x = math.clamp(radarDragPos.X + delta.X, 0, math.max(0, vp.X - RADAR_SIZE))
        local y = math.clamp(radarDragPos.Y + delta.Y, 0, math.max(0, vp.Y - RADAR_SIZE))
        radar.Position = UDim2.fromOffset(x, y)
        cfg.radarX = math.floor(x)
        cfg.radarY = math.floor(y)
    end
end)
bind(UIS.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        radarDragging = false
    end
end)

local function updateRadar(now)
    radar.Visible = cfg.radar
    if not cfg.radar then return end
    if not radarDragging and cfg.radarX and cfg.radarY then
        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
        radar.Position = UDim2.fromOffset(
            math.clamp(cfg.radarX, 0, math.max(0, vp.X - RADAR_SIZE)),
            math.clamp(cfg.radarY, 0, math.max(0, vp.Y - RADAR_SIZE)))
    end
    if not radarMapData and (now - lastMapTry) > 2 then
        loadRadarMap()
    end
    local ch = pl.Character
    local myHr = ch and ch:FindFirstChild("HumanoidRootPart")
    if not myHr then return end
    local cam = workspace.CurrentCamera
    local look = cam and cam.CFrame.LookVector or Vector3.new(0, 0, -1)
    local lx, lz = look.X, look.Z
    if lx * lx + lz * lz < 0.0001 then lx, lz = 0, -1 end
    local headingRad = math.atan2(lx, -lz)
    radarMap.Rotation = -math.deg(headingRad)
    radarArrow.Rotation = math.deg(headingRad)

    local center = RADAR_SIZE * 0.5
    local maxR = center - 8
    local ppw = (center - 6) / math.max(60, cfg.radarRange)
    local px, pz = myHr.Position.X, myHr.Position.Z

    if radarMapData then
        local md = radarMapData
        local tw = (md.xMax - md.xMin) / md.cols
        local th = (md.zMax - md.zMin) / md.rows
        local tsx, tsy = tw * ppw, th * ppw
        for i, tile in ipairs(radarTiles) do
            local idx = i - 1
            local col = idx % md.cols
            local row = math.floor(idx / md.cols)
            if row < md.rows then
                tile.Visible = true
                tile.Size = UDim2.fromOffset(tsx + 0.5, tsy + 0.5)
                tile.Position = UDim2.fromOffset(
                    center + (md.xMin + col * tw - px) * ppw,
                    center + (md.zMin + row * th - pz) * ppw)
            else
                tile.Visible = false
            end
        end
    end

    local used = 0
    for _, t in ipairs(targets) do
        if t.hr and t.hr.Parent then
            local dx = (t.hr.Position.X - px) * ppw
            local dz = (t.hr.Position.Z - pz) * ppw
            if dx * dx + dz * dz <= maxR * maxR then
                used = used + 1
                local dot = radarDots[used]
                if not dot then
                    dot = inst("Frame", {
                        Parent = radarMap, Size = UDim2.fromOffset(6, 6),
                        BackgroundColor3 = C.text, BorderSizePixel = 0, ZIndex = 3,
                    })
                    addCorner(dot, 3)
                    inst("UIStroke", {Parent = dot, Color = Color3.new(0, 0, 0), Thickness = 1, Transparency = 0.35})
                    radarDots[used] = dot
                end
                dot.Visible = true
                dot.Position = UDim2.fromOffset(center + dx - 3, center + dz - 3)
                dot.BackgroundColor3 = roleColor(t.role)
                dot.ZIndex = 3
            end
        end
    end
    for i = used + 1, #radarDots do radarDots[i].Visible = false end
end

-- ============================================================
-- FOV CIRCLE / HUD / HIT LOG
-- ============================================================
local fovFrame = inst("Frame", {
    Parent = espGui, Name = "FovCircle", AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 40,
})
addCorner(fovFrame, 9999)
local fovStroke = addStroke(fovFrame, C.accent, 1.2, 0.55)

local hudLbl = inst("TextLabel", {
    Parent = espGui, Name = "Hud", BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 1, -12),
    Size = UDim2.fromOffset(760, 16), Font = FONT_MED, TextSize = 11,
    TextColor3 = C.text, TextTransparency = 0.25,
    TextStrokeTransparency = 0.6, TextStrokeColor3 = Color3.new(0, 0, 0),
    TextXAlignment = Enum.TextXAlignment.Left, Text = "", Visible = cfg.hud,
})

if not cfg.hotkeysInited then
    cfg.hotkeysX = 12
    cfg.hotkeysY = 12
    cfg.hotkeysInited = true
end

local HOTKEYS_W = 186
local hotkeysPanel = inst("Frame", {
    Parent = espGui, Name = "HotkeysPanel", Active = true,
    Position = UDim2.fromOffset(cfg.hotkeysX or 12, cfg.hotkeysY or 12),
    Size = UDim2.fromOffset(HOTKEYS_W, 0), AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1, BorderSizePixel = 0, Visible = cfg.showActive,
    ClipsDescendants = false,
})
inst("UIListLayout", {
    Parent = hotkeysPanel, FillDirection = Enum.FillDirection.Vertical,
    SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5),
    HorizontalAlignment = Enum.HorizontalAlignment.Left,
})
local hotkeysHeader = inst("Frame", {
    Parent = hotkeysPanel, Name = "Header", Active = true, LayoutOrder = 1,
    Size = UDim2.fromOffset(112, 28), BackgroundColor3 = Color3.fromRGB(16, 16, 18),
    BackgroundTransparency = 0.05, BorderSizePixel = 0,
})
addCorner(hotkeysHeader, 9)
addStroke(hotkeysHeader, Color3.fromRGB(58, 58, 64), 1, 0.3)
local iconHolder = inst("Frame", {
    Parent = hotkeysHeader, BackgroundTransparency = 1, BorderSizePixel = 0,
    Position = UDim2.fromOffset(10, 7), Size = UDim2.fromOffset(18, 14),
})
for i = 0, 2 do
    inst("Frame", {
        Parent = iconHolder, Position = UDim2.fromOffset(2 + i * 5, 1), Size = UDim2.fromOffset(3, 4),
        BackgroundColor3 = Color3.fromRGB(236, 236, 242), BorderSizePixel = 0,
    })
end
inst("Frame", {
    Parent = iconHolder, Position = UDim2.fromOffset(2, 8), Size = UDim2.fromOffset(14, 4),
    BackgroundColor3 = Color3.fromRGB(236, 236, 242), BorderSizePixel = 0,
})
inst("TextLabel", {
    Parent = hotkeysHeader, BackgroundTransparency = 1, Position = UDim2.fromOffset(36, 0),
    Size = UDim2.fromOffset(70, 28), Font = FONT_BOLD, TextSize = 13,
    TextColor3 = Color3.fromRGB(240, 240, 245), TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Hotkeys",
})
local hotkeyDefs = {
    {key = "menuKey", label = "Menu"},
    {key = "aimKey", label = "Aim", on = function() return cfg.silentAim and ((not cfg.aimOnKey) or cfg.aimActive) end},
    {key = "autoFireKey", label = "Auto Fire", on = function() return cfg.autoFire end},
    {key = "carFlyKey", label = "CarFly", on = function() return cfg.carFly end},
    {key = "antiAimKey", label = "AntiAim", on = function() return cfg.antiAim end},
}
local hotkeyRows = {}
for i, def in ipairs(hotkeyDefs) do
    local row = inst("Frame", {
        Parent = hotkeysPanel, Name = "Row_" .. def.label, LayoutOrder = i + 1,
        Size = UDim2.fromOffset(HOTKEYS_W, 20), BackgroundTransparency = 1, BorderSizePixel = 0,
    })
    local keyLbl = inst("TextLabel", {
        Parent = row, BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 0),
        Size = UDim2.fromOffset(82, 20), Font = FONT_BOLD, TextSize = 13,
        TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextStrokeTransparency = 0.5, TextStrokeColor3 = Color3.new(0, 0, 0),
        Text = keyName(cfg[def.key]),
    })
    local nameLbl = inst("TextLabel", {
        Parent = row, BackgroundTransparency = 1, Position = UDim2.fromOffset(100, 0),
        Size = UDim2.fromOffset(HOTKEYS_W - 100, 20), Font = FONT_MED, TextSize = 13,
        TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextStrokeTransparency = 0.5, TextStrokeColor3 = Color3.new(0, 0, 0),
        Text = def.label,
    })
    hotkeyRows[#hotkeyRows + 1] = {def = def, keyLbl = keyLbl, nameLbl = nameLbl}
end

local hotkeysDragging, hotkeysDragStart, hotkeysDragPos = false, Vector2.zero, Vector2.zero
local function hotkeysBeginDrag(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        hotkeysDragging = true
        hotkeysDragStart = input.Position
        hotkeysDragPos = Vector2.new(hotkeysPanel.Position.X.Offset, hotkeysPanel.Position.Y.Offset)
    end
end
bind(hotkeysPanel.InputBegan, hotkeysBeginDrag)
bind(hotkeysHeader.InputBegan, hotkeysBeginDrag)
bind(UIS.InputChanged, function(input)
    if hotkeysDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - hotkeysDragStart
        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
        local w = math.max(1, hotkeysPanel.AbsoluteSize.X)
        local h = math.max(1, hotkeysPanel.AbsoluteSize.Y)
        local x = math.clamp(hotkeysDragPos.X + delta.X, 0, math.max(0, vp.X - w))
        local y = math.clamp(hotkeysDragPos.Y + delta.Y, 0, math.max(0, vp.Y - h))
        hotkeysPanel.Position = UDim2.fromOffset(x, y)
        cfg.hotkeysX = math.floor(x)
        cfg.hotkeysY = math.floor(y)
    end
end)
bind(UIS.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        hotkeysDragging = false
    end
end)

hotkeysRefresh = function()
    hotkeysPanel.Visible = cfg.showActive
    if not cfg.showActive then return end
    if not hotkeysDragging and cfg.hotkeysX and cfg.hotkeysY then
        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
        local w = math.max(1, hotkeysPanel.AbsoluteSize.X)
        local h = math.max(1, hotkeysPanel.AbsoluteSize.Y)
        hotkeysPanel.Position = UDim2.fromOffset(
            math.clamp(cfg.hotkeysX, 0, math.max(0, vp.X - w)),
            math.clamp(cfg.hotkeysY, 0, math.max(0, vp.Y - h)))
    end
    for _, row in ipairs(hotkeyRows) do
        local on = row.def.on and row.def.on() or false
        row.keyLbl.Text = keyName(cfg[row.def.key])
        row.keyLbl.TextColor3 = on and C.green or C.text
        row.nameLbl.Text = row.def.label
        row.nameLbl.TextColor3 = on and C.green or C.text
    end
end

local hitContainer = inst("Frame", {
    Parent = espGui, Name = "HitLog", AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -166, 0, 174), Size = UDim2.fromOffset(150, 130),
    BackgroundTransparency = 1, BorderSizePixel = 0, Visible = cfg.hitLog,
})
inst("UIListLayout", {
    Parent = hitContainer, FillDirection = Enum.FillDirection.Vertical,
    SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3),
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
})
local logEntries = {}

local function addHitEntry(victimName, dmg, kind)
    if not cfg.hitLog then return end
    local col = C.text
    if kind == "head" then col = C.yellow elseif kind == "car" then col = C.accent2 elseif kind == "body" then col = Color3.fromRGB(235, 240, 250) end
    local lbl = inst("TextLabel", {
        Parent = hitContainer, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 15),
        Font = FONT_MED, TextSize = 12, TextColor3 = col, TextXAlignment = Enum.TextXAlignment.Right,
        TextStrokeTransparency = 0.55, TextStrokeColor3 = Color3.new(0, 0, 0),
        Text = string.format("%s  -%s %s", tostring(victimName), tostring(dmg), tostring(kind)),
        LayoutOrder = #logEntries + 1,
    })
    logEntries[#logEntries + 1] = {lbl = lbl, exp = os.clock() + 3.5, order = #logEntries + 1}
    if #logEntries > 8 then
        local old = table.remove(logEntries, 1)
        if old and old.lbl then old.lbl:Destroy() end
    end
end

local function updateLog(now)
    hitContainer.Visible = cfg.hitLog
    for i = #logEntries, 1, -1 do
        local e = logEntries[i]
        if now >= e.exp or not cfg.hitLog then
            if e.lbl then e.lbl:Destroy() end
            table.remove(logEntries, i)
        end
    end
end

-- ============================================================
-- COMBAT (SILENT AIM / TRIGGERBOT)
-- ============================================================
local Combat
local combatBound = false
local lastShot = 0
local shotsFired = 0

local function getCombat()
    if Combat and Combat.Parent then return Combat end
    local w = RS:FindFirstChild("RobRushWeapons")
    Combat = w and w:FindFirstChild("Combat") or nil
    if Combat and not combatBound then
        combatBound = true
        bind(Combat.OnClientEvent, function(...)
            local a = {...}
            if a[1] == "hit" and a[6] == pl then
                local victim = a[2]
                local vname = typeof(victim) == "Instance" and victim.Name or tostring(victim)
                local dmg = a[3]
                local kind = a[5]
                addHitEntry(vname, dmg, kind)
            end
        end)
    end
    return Combat
end
getCombat()

-- ============================================================
-- GUNFEEL HOOKS (NO SPREAD / NO RECOIL, ALL GUNS)
-- ============================================================
local gunFeelMod, gunFeelOrig, gunFeelWrapped = nil, {}, {}

local function restoreGunFeel()
    if gunFeelMod then
        for name, orig in pairs(gunFeelOrig) do
            pcall(function()
                if gunFeelMod[name] == gunFeelWrapped[name] then
                    gunFeelMod[name] = orig
                end
            end)
        end
    end
    gunFeelMod, gunFeelOrig, gunFeelWrapped = nil, {}, {}
end

local function hookGunFeel()
    local rw = RS:FindFirstChild("RobRushWeapons")
    local m = rw and rw:FindFirstChild("GunFeel")
    if not m then
        local rc = RS:FindFirstChild("RobRushCharacter")
        m = rc and rc:FindFirstChild("GunFeel")
    end
    if not m then return false end
    if gunFeelMod then return true end
    local ok, mod = pcall(require, m)
    if not ok or type(mod) ~= "table" then return false end
    gunFeelMod = mod
    local function wrap(name, factory)
        local orig = mod[name]
        if type(orig) ~= "function" then return end
        gunFeelOrig[name] = orig
        local w = factory(orig)
        gunFeelWrapped[name] = w
        mod[name] = w
    end
    wrap("computeShot", function(orig)
        return function(...)
            local r = orig(...)
            if cfg.noSpread and type(r) == "table" then
                local args = {...}
                local camCF = args[4]
                local exact = (typeof(camCF) == "CFrame" and not r.blocked) and camCF.LookVector or r.dir
                if exact then
                    r.dir = exact
                    if type(r.pellets) == "table" then
                        for i = 1, #r.pellets do r.pellets[i] = exact end
                    end
                end
                r.spreadX = 0
                r.spreadY = 0
            end
            return r
        end
    end)
    wrap("spreadStep", function(orig)
        return function(...)
            if cfg.noSpread then return end
            return orig(...)
        end
    end)
    wrap("spread", function(orig)
        return function(...)
            if cfg.noSpread then return 0 end
            return orig(...)
        end
    end)
    wrap("recoilShot", function(orig)
        return function(...)
            if cfg.noRecoil then return end
            return orig(...)
        end
    end)
    wrap("recoilStep", function(orig)
        return function(...)
            if cfg.noRecoil then return Vector2.zero end
            return orig(...)
        end
    end)
    wrap("kickShot", function(orig)
        return function(...)
            if cfg.noRecoil then return end
            return orig(...)
        end
    end)
    wrap("kickStep", function(orig)
        return function(...)
            if cfg.noRecoil then return 0, 0 end
            return orig(...)
        end
    end)
    wrap("pointKick", function(orig)
        return function(...)
            if cfg.noRecoil then return end
            return orig(...)
        end
    end)
    return true
end
hookGunFeel()

-- ============================================================
-- WEAPON SLOT / CAR HIT HELPERS
-- ============================================================
local CarHitMod, carHitTried = nil, false

local function getCarHit()
    if CarHitMod then return CarHitMod end
    if carHitTried then return nil end
    carHitTried = true
    local rc = RS:FindFirstChild("RobRushCharacter")
    local m = rc and rc:FindFirstChild("CarHit")
    if m then
        local ok, mod = pcall(require, m)
        if ok and type(mod) == "table" then CarHitMod = mod end
    end
    if not CarHitMod then carHitTried = false end
    return CarHitMod
end

local function currentWeaponSlot()
    local s = tonumber(pl:GetAttribute("RRWeaponSlot"))
    if s == 0 or s == 1 then return s end
    local ch = pl.Character
    local w = ch and ch:GetAttribute("Weapon")
    if w and w ~= "Fists" then
        for i = 0, 1 do
            if pl:GetAttribute("RREq_weapon_" .. i) == w then return i end
        end
    end
    return nil
end

local function resolveSlot()
    if cfg.weaponSlot == "Slot 0" then return 0 end
    if cfg.weaponSlot == "Slot 1" then return 1 end
    local cur = currentWeaponSlot()
    local ch = pl.Character
    local w = ch and ch:GetAttribute("Weapon")
    if cur and w and w ~= "Fists" then return cur end
    local best, bestMag
    for i = 0, 1 do
        local gun = pl:GetAttribute("RREq_weapon_" .. i)
        if gun and gun ~= "Fists" then
            local mag = tonumber(pl:GetAttribute("RRMag_" .. i)) or 0
            if not best or mag > bestMag then best, bestMag = i, mag end
        end
    end
    return best
end

-- Computes the car hit descriptor {car, localOrigin, localDir} the game expects when shooting
-- through/into a vehicle, and returns the actual occupant hit part when CarHit finds a person.
local function carCast(t, originPos, targetPos)
    local vehicle = t.vehicle
    if not vehicle or not vehicle.Parent then return nil end
    local mod = getCarHit()
    if not mod then return nil end
    local ok, shapes, chassis = pcall(mod.shapes, vehicle)
    if not ok or not shapes or not chassis or not chassis:IsA("BasePart") then return nil end
    local cf = chassis.CFrame
    local delta = targetPos - originPos
    if delta.Magnitude < 0.05 then return nil end
    local localOrigin = cf:PointToObjectSpace(originPos)
    local localDir = cf:VectorToObjectSpace(delta.Unit)
    local carInfo = {vehicle, localOrigin, localDir}
    local range = delta.Magnitude + 120
    local ok2, res, _, hit = pcall(mod.cast, vehicle, shapes, cf, localOrigin, localDir, range, pl.Character or pl)
    if ok2 and res == "person" and hit then
        return {ok = true, pos = hit.Position, inst = hit.Instance, info = carInfo}
    end
    if ok2 and (res == "body" or res == "through") then
        return {ok = false, info = carInfo}
    end
    return {ok = true, pos = targetPos, inst = nil}
end

local function addCandidate(list, seen, part)
    if part and part:IsA("BasePart") and part.Parent and not seen[part] then
        seen[part] = true
        list[#list + 1] = part
    end
end

local function candidateParts(t)
    local m = t.model
    local list, seen = {}, {}
    if cfg.part == "All" then
        -- all hitboxes first (server damage zones), then body limbs and root as fallback
        local names = {
            "RRHitHead", "Head", "Hitbox_Chest", "Hitbox_Belly", "Hitbox_Legs",
            "Hitbox_Arm", "Hitbox_LeftArm", "Hitbox_RightArm",
            "UpperTorso", "LowerTorso", "Torso",
            "LeftUpperArm", "LeftLowerArm", "LeftHand",
            "RightUpperArm", "RightLowerArm", "RightHand",
            "LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
            "RightUpperLeg", "RightLowerLeg", "RightFoot",
            "HumanoidRootPart",
        }
        for _, name in ipairs(names) do
            addCandidate(list, seen, m:FindFirstChild(name))
        end
        if #list == 0 then addCandidate(list, seen, t.hr) end
        return list
    end
    local p
    if cfg.part == "Head" then
        p = m:FindFirstChild("RRHitHead") or m:FindFirstChild("Head") or m:FindFirstChild("Hitbox_Chest")
    elseif cfg.part == "Legs" then
        p = m:FindFirstChild("Hitbox_Legs") or m:FindFirstChild("Hitbox_Chest") or m:FindFirstChild("HumanoidRootPart")
    elseif cfg.part == "Belly" then
        p = m:FindFirstChild("Hitbox_Belly") or m:FindFirstChild("Hitbox_Chest") or m:FindFirstChild("HumanoidRootPart")
    else
        p = m:FindFirstChild("Hitbox_Chest") or m:FindFirstChild("Hitbox_Belly") or m:FindFirstChild("HumanoidRootPart")
    end
    addCandidate(list, seen, p)
    if #list == 0 then addCandidate(list, seen, t.hr) end
    return list
end

local function isKnocked(model)
    if not model then return false end
    local st = model:GetAttribute("RRState")
    if st == "Knocked" or st == "KO" or st == "Dead" then return true end
    if model:GetAttribute("KnockedBy") ~= nil then
        local ke = model:GetAttribute("KnockEnd")
        if ke == nil or ke > workspace:GetServerTimeNow() then return true end
    end
    return false
end

local function combatStep(now)
    if not (cfg.silentAim or cfg.triggerbot or cfg.autoFire) then return end
    if not gunFeelMod then hookGunFeel() end
    local combat = getCombat()
    if not combat then return end
    local ch = pl.Character
    if not ch then return end
    local hum = ch:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end
    local head = ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart")
    if not head then return end
    local origin = head.Position

    local aimKeyOn = cfg.silentAim and ((not cfg.aimOnKey) or cfg.aimActive)
    local yesAim = aimKeyOn or cfg.autoFire
    local trig = cfg.triggerbot
    if not yesAim and not trig then return end
    local limit = yesAim and cfg.fov or 30
    if trig then limit = math.max(limit, 30) end

    local cam = workspace.CurrentCamera
    local center = cam.ViewportSize * 0.5
    local best, bestScore, bestPt, bestCar
    for _, t in ipairs(targets) do
        if matchesFilter(t) and t.hr and t.hr.Parent and t.hum.Health > 0
            and not (cfg.ignoreKnocked and isKnocked(t.model)) then
            local d3 = (t.hr.Position - origin).Magnitude
            if d3 <= cfg.maxDist then
                for _, pt in ipairs(candidateParts(t)) do
                    local sp, on = w2s(pt.Position)
                    if on then
                        local d2 = (sp - center).Magnitude
                        if d2 <= limit and (not bestScore or d2 < bestScore) then
                            if hasLOS(origin, pt, t.model, t.vehicle) then
                                local carRes = nil
                                if t.vehicle then
                                    carRes = carCast(t, origin, pt.Position)
                                    if carRes and not carRes.ok then
                                        carRes = false
                                    end
                                end
                                if carRes ~= false then
                                    best, bestScore, bestPt, bestCar = t, d2, pt, carRes
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    if not best then return end
    if (now - lastShot) < cfg.fireDelay then return end

    local slot = resolveSlot()
    if cfg.autoEquip then
        if not slot then return end
        local curSlot = currentWeaponSlot()
        local w = ch:GetAttribute("Weapon")
        if w == nil or w == "Fists" or curSlot ~= slot then
            combat:FireServer("equip", slot)
            lastShot = now
            return
        end
    end

    local magSlot = slot ~= nil and slot or (currentWeaponSlot() or 0)
    local mag = tonumber(pl:GetAttribute("RRMag_" .. tostring(magSlot)))
    if mag and mag <= 0 then
        if pl:GetAttribute("RRReloading") ~= true then
            pcall(function() combat:FireServer("reload") end)
        end
        return
    end

    local shotPos = (bestCar and bestCar.pos) or bestPt.Position
    local shotInst = (bestCar and bestCar.inst) or bestPt
    local carInfo = bestCar and bestCar.info or nil
    combat:FireServer("shoot", origin, shotPos, shotInst, carInfo)
    lastShot = now
    shotsFired = shotsFired + 1
end

-- ============================================================
-- MOVEMENT
-- ============================================================
local origHumanoid = {}
local lastCarChassis = nil
local lastCarFlyVehicle = nil
local carFlyCollide = {}

local function restoreCarCollide()
    for part, state in pairs(carFlyCollide) do
        if part and part.Parent then
            pcall(function() part.CanCollide = state end)
        end
    end
    table.clear(carFlyCollide)
    lastCarFlyVehicle = nil
end

local function setCarNoClip(vehicle)
    if lastCarFlyVehicle == vehicle then return end
    restoreCarCollide()
    lastCarFlyVehicle = vehicle
    if not vehicle then return end
    for _, d in ipairs(vehicle:GetDescendants()) do
        if d:IsA("BasePart") then
            carFlyCollide[d] = d.CanCollide
            pcall(function() d.CanCollide = false end)
        end
    end
end

local function movementStep(dt)
    local ch = pl.Character
    if not ch then return end
    local hum = ch:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    local orig = origHumanoid[hum]
    if not orig then
        orig = {walk = hum.WalkSpeed}
        origHumanoid[hum] = orig
    end

    if cfg.speedOn then
        hum.WalkSpeed = math.clamp(cfg.speed, 16, 22)
        orig.walkMod = true
    elseif orig.walkMod then
        hum.WalkSpeed = orig.walk
        orig.walkMod = false
    end
end

local function carFlyStep()
    local ch = pl.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    local vehicle = (cfg.carFly and seat) and vehicleOf(hum) or nil
    local chassis = vehicle and (vehicle:FindFirstChild("Chassis") or vehicle:FindFirstChild("Chassis", true)) or nil
    if not chassis then
        if lastCarChassis then
            if lastCarChassis.Parent then
                pcall(function()
                    lastCarChassis.AssemblyLinearVelocity = Vector3.zero
                    lastCarChassis.AssemblyAngularVelocity = Vector3.zero
                end)
            end
            lastCarChassis = nil
        end
        setCarNoClip(nil)
        return
    end
    lastCarChassis = chassis
    setCarNoClip(vehicle)
    -- camera-relative controls: W is always where the camera looks, D is screen-right.
    local cam = workspace.CurrentCamera
    local cf = cam and cam.CFrame or chassis.CFrame
    local look = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
    if look.Magnitude < 0.01 then look = Vector3.new(0, 0, -1) else look = look.Unit end
    local right = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z)
    if right.Magnitude < 0.01 then right = Vector3.new(1, 0, 0) else right = right.Unit end
    local dir = Vector3.zero
    if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + look end
    if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - look end
    if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + right end
    if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - right end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
    if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end
    if dir.Magnitude > 0 then dir = dir.Unit end
    local speed = math.clamp(cfg.carFlySpeed, 20, 300)
    chassis.AssemblyLinearVelocity = dir * speed
    chassis.AssemblyAngularVelocity = Vector3.zero
end

-- ============================================================
-- ANTI-AIM (server sees the character flipped 180 degrees;
-- local client keeps its real pose, physics, camera and shots)
-- ============================================================
local ANTI_AIM_BIND = "RRCheat_AntiAimRestore"
-- Rotation only: the position is never changed. Moving the root down or any
-- distance away made the server-side position checks fail and pulled the
-- player back while moving; flipping in place keeps the ground position valid.
local ANTI_AIM_ROT = CFrame.Angles(0, math.pi, 0)

local function antiAimRestore()
    local st = antiAimState
    if not st.fake then return end
    local hrp = st.hrp
    local cf = st.savedCF
    st.fake = false
    st.savedCF = nil
    if hrp and hrp.Parent and cf then
        pcall(function() hrp.CFrame = cf end)
    end
end

local function antiAimUsable(ch, hum, hrp)
    if not (cfg.antiAim and not cfg.unloaded) then return false end
    if not (ch and ch.Parent and hum and hum.Parent and hrp and hrp.Parent) then return false end
    if hum.Health <= 0 or hum.SeatPart ~= nil or hrp.Anchored then return false end
    if isKnocked(ch) then return false end
    local rrState = ch:GetAttribute("RRState")
    if rrState == "Hidden" or rrState == "Arrested" then return false end
    local hstate = hum:GetState()
    if hstate == Enum.HumanoidStateType.Dead or hstate == Enum.HumanoidStateType.Seated
        or hstate == Enum.HumanoidStateType.PlatformStanding
        or hstate == Enum.HumanoidStateType.Swimming
        or hstate == Enum.HumanoidStateType.Climbing then
        return false
    end
    if hum.FloorMaterial == Enum.Material.Water then return false end
    return true
end

local function antiAimDisable(msg)
    if not cfg.antiAim and not antiAimState.fake then return end
    cfg.antiAim = false
    antiAimRestore()
    antiAimState.char, antiAimState.hum, antiAimState.hrp, antiAimState.baseStrikes = nil, nil, nil, nil
    for _, fn in ipairs(refreshers) do fn() end
    refreshKeyRows()
    if msg then toast(msg) end
end

-- self armor: RRArmorMax may be missing on some vests, never show "-" for armor
local function selfArmorText()
    local armor = tonumber(pl:GetAttribute("RRArmor"))
    local armorMax = tonumber(pl:GetAttribute("RRArmorMax"))
    if armor == nil then return "-" end
    if armorMax ~= nil and armorMax > 0 then
        return string.format("%d/%d", math.floor(armor), math.floor(armorMax))
    end
    return tostring(math.floor(armor))
end

local function antiAimApplyFake()
    local st = antiAimState
    if cfg.unloaded or not cfg.antiAim then
        antiAimRestore()
        return
    end
    -- if a previous fake somehow survived its render restore, put the real
    -- pose back before capturing a fresh one (never leave the client flipped)
    if st.fake then antiAimRestore() end

    local ch = pl.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    if not antiAimUsable(ch, hum, hrp) then
        antiAimRestore()
        if not cfg.antiAim then
            st.char, st.hum, st.hrp, st.baseStrikes = nil, nil, nil, nil
        end
        return
    end

    local strikes = tonumber(pl:GetAttribute("RRACStrikes")) or 0
    if st.char ~= ch or st.hum ~= hum or st.hrp ~= hrp then
        antiAimRestore()
        st.char, st.hum, st.hrp = ch, hum, hrp
        st.baseStrikes = strikes
    elseif st.baseStrikes == nil then
        st.baseStrikes = strikes
    elseif strikes > st.baseStrikes then
        antiAimDisable("antiaim off: anti-cheat strike")
        return
    end

    -- Fake pose lives only between the deferred Heartbeat task (after every
    -- game Heartbeat callback, before Replication send) and the first render
    -- restore. Simulation, camera, input and shooting always see the real pose,
    -- while the replicated HRP orientation is flipped 180 in place (position
    -- untouched, so movement checks stay valid).
    local realCF = hrp.CFrame
    local fakeCF = CFrame.new(realCF.Position) * (ANTI_AIM_ROT * realCF.Rotation)
    st.savedCF = realCF
    local ok = pcall(function() hrp.CFrame = fakeCF end)
    if ok then
        st.fake = true
    else
        st.savedCF = nil
    end
end

local function antiAimHeartbeat()
    if cfg.unloaded then return end
    task.defer(antiAimApplyFake)
end

pcall(function()
    RunService:UnbindFromRenderStep(ANTI_AIM_BIND)
    RunService:BindToRenderStep(ANTI_AIM_BIND, Enum.RenderPriority.First.Value, function()
        if antiAimState.fake then antiAimRestore() end
    end)
end)

-- if rendering is paused/throttled the render restore above may not run;
-- PreSimulation (fires before any game rig callback because it is newest)
-- guarantees the real pose is back before physics ever simulates it
bind(RunService.PreSimulation, function()
    if antiAimState.fake then antiAimRestore() end
end)

do
    local guardEvent = RS:FindFirstChild("RRACGuardEvent")
    if guardEvent and guardEvent:IsA("RemoteEvent") then
        bind(guardEvent.OnClientEvent, function(msg)
            if msg == "lock" or msg == "blocked" then
                antiAimDisable("antiaim off: guard")
            end
        end)
    end
end

-- ============================================================
-- UNLOAD / CLEANUP
-- ============================================================
unload = function()
    if cfg.unloaded then return end
    cfg.unloaded = true

    pcall(antiAimRestore)
    pcall(function() RunService:UnbindFromRenderStep(ANTI_AIM_BIND) end)
    antiAimState.char, antiAimState.hum, antiAimState.hrp, antiAimState.baseStrikes = nil, nil, nil, nil

    -- restore movement state
    for hum, o in pairs(origHumanoid) do
        if hum and hum.Parent then
            pcall(function()
                hum.WalkSpeed = o.walk
            end)
        end
    end
    table.clear(origHumanoid)

    restoreGunFeel()

    if lastCarChassis then
        if lastCarChassis.Parent then
            pcall(function()
                lastCarChassis.AssemblyLinearVelocity = Vector3.zero
                lastCarChassis.AssemblyAngularVelocity = Vector3.zero
            end)
        end
        lastCarChassis = nil
    end
    pcall(restoreCarCollide)

    -- disconnect everything
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    table.clear(conns)

    -- chams / highlights
    for _, hl in pairs(chams) do pcall(function() if hl then hl:Destroy() end end) end
    table.clear(chams)
    for model, e in pairs(espEntries) do
        pcall(function() if e.frame then e.frame:Destroy() end end)
        pcall(function() if e.skel then e.skel:Destroy() end end)
    end
    table.clear(espEntries)
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("Highlight") and d.Name == "RRCheatCham" then
            pcall(function() d:Destroy() end)
        end
    end
    pcall(purgeStrayChams)

    -- destroy GUIs last
    pcall(function() if gui then gui:Destroy() end end)
    pcall(function() if espGui then espGui:Destroy() end end)
    gui = nil
    espGui = nil
    toastSeq = toastSeq + 1
    pcall(function()
        if getgenv and getgenv().RRCheat_Unload == unload then
            getgenv().RRCheat_Unload = nil
        end
    end)
end

-- ============================================================
-- LOOPS
-- ============================================================
bind(UIS.InputBegan, function(input)
    if antiAimState.fake then antiAimRestore() end
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    local code = input.KeyCode
    if not code or code == Enum.KeyCode.Unknown then return end

    if bindingTarget then
        if code == Enum.KeyCode.Escape then
            bindingTarget = nil
            toast("bind cancelled")
        else
            cfg[bindingTarget] = code
            bindingTarget = nil
            toast("bound to " .. keyName(code))
        end
        refreshKeyRows()
        return
    end

    if code == cfg.menuKey then
        menuVisible = not menuVisible
        main.Visible = menuVisible
        refreshKeyRows()
    elseif code == cfg.aimKey then
        cfg.aimActive = not cfg.aimActive
        for _, fn in ipairs(refreshers) do fn() end
        refreshKeyRows()
        toast("silent aim: " .. (cfg.aimActive and "ON" or "OFF"))
    elseif code == cfg.autoFireKey then
        cfg.autoFire = not cfg.autoFire
        for _, fn in ipairs(refreshers) do fn() end
        refreshKeyRows()
        toast("auto fire: " .. (cfg.autoFire and "ON" or "OFF"))
    elseif code == cfg.carFlyKey then
        cfg.carFly = not cfg.carFly
        for _, fn in ipairs(refreshers) do fn() end
        refreshKeyRows()
        toast("carfly: " .. (cfg.carFly and "ON" or "OFF"))
    elseif code == cfg.antiAimKey then
        cfg.antiAim = not cfg.antiAim
        if not cfg.antiAim then antiAimRestore() end
        for _, fn in ipairs(refreshers) do fn() end
        refreshKeyRows()
        toast("antiaim: " .. (cfg.antiAim and "ON" or "OFF"))
    end
end)

local lastRadar = 0
local lastHud = 0
local lastStatus = 0
local lastPurge = 0
local lastGunHook = 0

bind(RunService.Heartbeat, function()
    if cfg.unloaded then return end
    antiAimHeartbeat()
end)

bind(RunService.RenderStepped, function(dt)
    if cfg.unloaded then return end
    if antiAimState.fake then antiAimRestore() end
    local now = os.clock()

    if now - lastTargetRefresh > 0.35 then refreshTargetsNow() end
    if now - lastGunHook > 2 then
        lastGunHook = now
        if not gunFeelMod then hookGunFeel() end
    end

    renderESP(now)
    if now - lastPurge > 1.0 then
        lastPurge = now
        pcall(purgeStrayChams)
    end

    if now - lastRadar > 0.03 then
        lastRadar = now
        updateRadar(now)
    end
    updateLog(now)
    combatStep(now)
    movementStep(dt)
    carFlyStep()

    -- FOV circle centered on screen
    local cam = workspace.CurrentCamera
    local showFov = cfg.fovCircle and (cfg.silentAim or cfg.triggerbot or cfg.autoFire) and not cfg.unloaded
    fovFrame.Visible = showFov
    if showFov then
        local vp = cam.ViewportSize
        local r = cfg.fov
        fovFrame.Position = UDim2.fromOffset(vp.X * 0.5, vp.Y * 0.5)
        fovFrame.Size = UDim2.fromOffset(r * 2, r * 2)
        fovStroke.Color = cfg.autoFire and C.red or (cfg.aimActive and C.green or C.accent)
    end

    if now - lastHud > 0.15 then
        lastHud = now
        hudLbl.Visible = cfg.hud
        local slot = currentWeaponSlot() or resolveSlot() or 0
        local mag = pl:GetAttribute("RRMag_" .. tostring(slot))
        local aimTxt
        if cfg.autoFire then aimTxt = "AUTO"
        elseif cfg.silentAim then
            if cfg.aimOnKey then aimTxt = cfg.aimActive and "ON" or "off" else aimTxt = "on" end
        else aimTxt = "off" end
        local armorTxt = selfArmorText()
        hudLbl.Text = string.format("RR internal  |  aim: %s  |  targets: %d  |  mag: %s  |  shots: %d  |  armor: %s",
            aimTxt, #targets, tostring(mag or "-"), shotsFired, armorTxt)
    end

    if now - lastStatus > 0.25 then
        lastStatus = now
        statusTargets.Text = "targets: " .. tostring(#targets)
        statusShots.Text = "shots: " .. tostring(shotsFired)
        statusArmor.Text = "armor: " .. selfArmorText()
        local arm = tonumber(pl:GetAttribute("RRArmor"))
        local armMax = tonumber(pl:GetAttribute("RRArmorMax"))
        statusArmor.TextColor3 = (arm and armMax and armMax > 0 and (arm / armMax) <= 0.3) and C.red or C.text
        refreshKeyRows()
    end
end)

pcall(function()
    if getgenv then getgenv().RRCheat_Unload = unload end
end)

-- initial pass
refreshTargetsNow()
updateRadar(os.clock())
pcall(purgeStrayChams)
refreshKeyRows()
loadConfig(true)
toast("RR internal loaded  |  RightShift to toggle")
