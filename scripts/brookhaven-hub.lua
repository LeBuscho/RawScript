local VERSION = "1.1"

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local UIS = UserInputService
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

repeat
    task.wait(0.05)
until LocalPlayer

for _, p in ipairs({CoreGui, (gethui and gethui())}) do
    if p then
        for _, c in ipairs(p:GetChildren()) do
            if c.Name == "WindUI" or c.Name:sub(1, 7) == "WindUI/" or c.Name == "Rayfield" or c.Name:sub(1, 8) == "Rayfield" then
                pcall(function() c:Destroy() end)
            end
        end
    end
end

local Rayfield
for _ = 1, 5 do
    local ran, result = pcall(function()
        return loadstring(game:HttpGet("https://sirius.menu/gen2"))()
    end)
    if ran and result then
        Rayfield = result
        break
    end
    task.wait(0.4)
end
assert(Rayfield, "UI-Provider nicht erreichbar")

local Window = Rayfield:CreateWindow({
    Name = "Brookhaven Hub",
    Subtitle = "v" .. VERSION .. " | by CoolStudios",
    Theme = "amethyst",
    sidebarLayout = true,
    sidebarConfig = {
        minimized = false,
        toggleKeybind = Enum.KeyCode.LeftAlt,
    },
    LoadingTitle = "Brookhaven Hub",
    LoadingSubtitle = "by CoolStudios",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "BrookhavenHub",
        FileName = "config",
    },
})

task.wait(0.4)

local function notify(title, content, duration)
    pcall(function()
        Window:Notify({
            Title = title or "Brookhaven Hub",
            Content = content or "",
            Duration = duration or 3,
        })
    end)
end

local HoverTab = Window:CreateTab({ Name = "Hover", Icon = "cloud" })
local FlyTab = Window:CreateTab({ Name = "Fly", Icon = "feather" })
local InvisTab = Window:CreateTab({ Name = "Invisibility", Icon = "eye-off" })
local SettingsTab = Window:CreateTab({ Name = "Settings", Icon = "settings" })

local function getPlayerList()
    local names = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            table.insert(names, player.Name)
        end
    end
    table.sort(names)
    return names
end

local Unloaded = false
local Connections = {}

local function bind(signal, fn)
    local connection = signal:Connect(fn)
    Connections[#Connections + 1] = connection
    return connection
end

local function section(tab, name)
    pcall(function()
        tab:CreateSection({ Name = name })
    end)
end

local ACCENT = Color3.fromRGB(168, 85, 247)

HoverTab:CreateParagraph({
    Name = "Hover & View",
    Content = "Schwebe über Spielern oder beobachte sie. Wähle zuerst einen Spieler aus.",
})

section(HoverTab, "Hover (CoolStudios)")

local hoverHeight = 970
local hoverSelected = nil
local hovering = false
local autoView = false
local hoverConn = nil
local viewConn = nil
local wasAnchored = nil
local wasPlatformStand = nil
local HoverDropdown

local function stopHover()
    hovering = false

    if hoverConn then
        hoverConn:Disconnect()
        hoverConn = nil
    end

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")

    if root and wasAnchored ~= nil then
        root.Anchored = wasAnchored
    end

    if hum and wasPlatformStand ~= nil then
        hum.PlatformStand = wasPlatformStand
    end

    wasAnchored = nil
    wasPlatformStand = nil
end

local function restoreCamera()
    autoView = false

    if viewConn then
        viewConn:Disconnect()
        viewConn = nil
    end

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    Camera.CameraType = Enum.CameraType.Custom

    if hum then
        Camera.CameraSubject = hum
    end
end

local function startView()
    if not hoverSelected then
        return
    end

    if viewConn then
        viewConn:Disconnect()
    end

    autoView = true

    viewConn = RunService.RenderStepped:Connect(function()
        if not autoView then
            return
        end

        local target = Players:FindFirstChild(hoverSelected)
        local char = target and target.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")

        if hum then
            Camera.CameraType = Enum.CameraType.Custom
            Camera.CameraSubject = hum
        end
    end)
end

local function startHover()
    if hovering then
        return
    end

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")

    if not hum or not root then
        return
    end

    hovering = true
    wasAnchored = root.Anchored
    wasPlatformStand = hum.PlatformStand

    hum.PlatformStand = true
    root.Anchored = true

    hoverConn = RunService.Heartbeat:Connect(function()
        if not hovering then
            return
        end

        local target = hoverSelected and Players:FindFirstChild(hoverSelected)
        local myChar = LocalPlayer.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

        if not target or not myRoot then
            return
        end

        local targetChar = target.Character
        local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")

        if not targetRoot then
            return
        end

        local pos = targetRoot.Position + Vector3.new(0, hoverHeight, 0)

        myRoot.CFrame = CFrame.new(
            pos,
            pos + targetRoot.CFrame.LookVector
        )

        myRoot.AssemblyLinearVelocity = Vector3.zero
        myRoot.AssemblyAngularVelocity = Vector3.zero
    end)
end

HoverDropdown = HoverTab:CreateDropdown({
    Name = "Spieler",
    Options = getPlayerList(),
    Callback = function(value)
        hoverSelected = type(value) == "table" and value[1] or value

        if autoView then
            startView()
        end
    end,
})

local function hoverRefresh()
    if hoverSelected and not Players:FindFirstChild(hoverSelected) then
        hoverSelected = nil
        stopHover()
        restoreCamera()
    end

    pcall(function()
        HoverDropdown:Refresh(getPlayerList())
    end)
end

HoverTab:CreateSlider({
    Name = "Höhe (Studs)",
    Range = { -80, 975 },
    Increment = 5,
    CurrentValue = hoverHeight,
    Callback = function(value)
        hoverHeight = value
    end,
})

HoverTab:CreateToggle({
    Name = "Auto View (Kamera folgt)",
    CurrentValue = false,
    Callback = function(value)
        if value then
            if not hoverSelected then
                notify("Auto View", "Wähle zuerst einen Spieler aus.")
                return
            end

            startView()
        else
            restoreCamera()
        end
    end,
})

HoverTab:CreateToggle({
    Name = "Über Spieler schweben",
    CurrentValue = false,
    Callback = function(value)
        if value then
            if not hoverSelected then
                notify("Hover", "Wähle zuerst einen Spieler aus.")
                return
            end

            startHover()
        else
            stopHover()
        end
    end,
})

HoverTab:CreateButton({
    Name = "Hover stoppen & Kamera zurücksetzen",
    Callback = function()
        stopHover()
        restoreCamera()
        notify("Hover", "Gestoppt")
    end,
})

section(HoverTab, "Status")

HoverTab:CreateParagraph({
    Name = "Tipp",
    Content = "Sidebar lässt sich mit ALT ein- und ausklappen.",
})

FlyTab:CreateParagraph({
    Name = "Fly",
    Content = "WASD bewegen, Space hoch, Strg runter. Taste F zum Schnell-Umschalten.",
})

section(FlyTab, "Fly (CoolStudios)")

local MIN_SPEED, MAX_SPEED = 10, 2000
local flySpeed = 408
local flying = false
local allowSit = true
local autoJump = true

local bodyVelocity, bodyGyro, flyConn, stateConn
local flyHum, flyRoot
local FlyToggle

local function getFlyParts()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    return char, hum, root
end

local function setFlyStates(hum, enabled)
    hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, enabled)
    hum:SetStateEnabled(Enum.HumanoidStateType.Landed, enabled)
    hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, enabled)
    hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, enabled)
    if not allowSit then
        hum:SetStateEnabled(Enum.HumanoidStateType.Seated, enabled)
    end
end

local function detachFly()
    if stateConn then stateConn:Disconnect() stateConn = nil end
    if bodyVelocity then bodyVelocity:Destroy() bodyVelocity = nil end
    if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end

    local hum = flyHum
    flyHum, flyRoot = nil, nil
    if hum and hum.Parent then
        hum.PlatformStand = false
        hum.AutoRotate = true
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
        hum:SetStateEnabled(Enum.HumanoidStateType.Landed, true)
        hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
        hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
        hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
    end
    return hum
end

local function attachFly(hum, root)
    flyHum, flyRoot = hum, root
    hum.PlatformStand = true
    hum.AutoRotate = false
    setFlyStates(hum, false)

    bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.Name = "FlyVelocity"
    bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bodyVelocity.Velocity = Vector3.zero
    bodyVelocity.Parent = root

    bodyGyro = Instance.new("BodyGyro")
    bodyGyro.Name = "FlyGyro"
    bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bodyGyro.P = 10000
    bodyGyro.D = 500
    bodyGyro.CFrame = root.CFrame
    bodyGyro.Parent = root

    stateConn = hum.StateChanged:Connect(function(_, new)
        if flying and new == Enum.HumanoidStateType.Seated and not allowSit then
            hum.Sit = false
        end
    end)
end

local function stopFly(silent)
    if not flying then return end
    flying = false
    if flyConn then flyConn:Disconnect() flyConn = nil end

    local hum = detachFly()
    if hum and hum.Parent and autoJump then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
    if not silent then
        notify("Fly", "Aus")
    end
end

local function startFly()
    if flying then return end
    local _, hum, root = getFlyParts()
    if not hum or not root then
        notify("Fly", "Kein Character gefunden")
        return
    end

    flying = true
    attachFly(hum, root)

    flyConn = RunService.RenderStepped:Connect(function()
        if not flying then return end

        local _, targetHum, targetRoot = getFlyParts()
        if targetHum and targetRoot and targetRoot ~= flyRoot then
            detachFly()
            attachFly(targetHum, targetRoot)
        end

        if not bodyVelocity or not bodyGyro or not flyRoot or not flyRoot.Parent then
            stopFly(true)
            return
        end

        local cam = workspace.CurrentCamera
        local dir = Vector3.zero

        if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end

        if dir.Magnitude > 0 then
            bodyVelocity.Velocity = dir.Unit * flySpeed
        else
            bodyVelocity.Velocity = Vector3.zero
        end
        bodyGyro.CFrame = cam.CFrame
    end)

    notify("Fly", "An - WASD + Space/Ctrl")
end

FlyToggle = FlyTab:CreateToggle({
    Name = "Fly (Taste F)",
    CurrentValue = false,
    Callback = function(value)
        if value then
            startFly()
        else
            stopFly()
        end
    end,
})

FlyTab:CreateSlider({
    Name = "FlySpeed",
    Range = { MIN_SPEED, MAX_SPEED },
    Increment = 5,
    CurrentValue = flySpeed,
    Callback = function(value)
        flySpeed = value
    end,
})

section(FlyTab, "Optionen")

FlyTab:CreateToggle({
    Name = "Sitzen erlauben",
    CurrentValue = allowSit,
    Callback = function(value)
        allowSit = value
        if flyHum and flyHum.Parent then
            flyHum:SetStateEnabled(Enum.HumanoidStateType.Seated, allowSit)
        end
    end,
})

FlyTab:CreateToggle({
    Name = "Auto-Jump nach Landung",
    CurrentValue = autoJump,
    Callback = function(value)
        autoJump = value
    end,
})

InvisTab:CreateParagraph({
    Name = "Invisibility",
    Content = "Dein echter Charakter versteckt sich, ein Doppelgänger läuft für dich. Taste X zum Schnell-Umschalten. ESP erkennt andere unsichtbare Spieler.",
})

section(InvisTab, "Invisibility (GeileMeilen)")

local ANIM_IDS = {
    idle = "rbxassetid://507766666",
    walk = "rbxassetid://507777826",
    jump = "rbxassetid://507765000",
    fall = "rbxassetid://507767968",
}

local invisState = nil
local invisBusy = false
local InvisToggle
local EspToggle

local function loadTrack(animator, id, looped)
    local anim = Instance.new("Animation")
    anim.AnimationId = id
    local track = animator:LoadAnimation(anim)
    track.Priority = Enum.AnimationPriority.Action
    track.Looped = looped
    return track
end

local function attachTool(tool)
    if not invisState or not invisState.clone.Parent then return end
    local handle = tool:FindFirstChild("Handle")
    local hand = invisState.clone:FindFirstChild("RightHand") or invisState.clone:FindFirstChild("Right Arm")
    if not handle or not hand then return end

    for _, obj in ipairs(handle:GetChildren()) do
        if obj:IsA("Weld") or obj:IsA("WeldConstraint") then
            obj:Destroy()
        end
    end
    tool.Parent = invisState.clone

    local weld = Instance.new("Weld")
    weld.Name = "CloneToolWeld"
    weld.Part0 = hand
    weld.Part1 = handle
    weld.C0 = CFrame.new(0, -1, 0)
    weld.Parent = handle
    invisState.tool = tool
end

local function releaseTool(char)
    local tool = invisState and invisState.tool
    if not tool then return end
    local handle = tool:FindFirstChild("Handle")
    if handle then
        local weld = handle:FindFirstChild("CloneToolWeld")
        if weld then weld:Destroy() end
    end
    if char and char.Parent and tool.Parent then
        tool.Parent = char
    end
    invisState.tool = nil
end

local function invisCleanup(restoreCharacter)
    local s = invisState
    if not s then return end
    invisState = nil

    for _, c in ipairs(s.connections) do
        c:Disconnect()
    end

    local char, hum, root = s.char, s.hum, s.root
    local cloneRoot = s.clone and s.clone:FindFirstChild("HumanoidRootPart")
    local target = cloneRoot and cloneRoot.CFrame

    invisState = s
    releaseTool(char)
    invisState = nil

    for _, track in pairs(s.tracks) do
        track:Stop(0)
    end

    if s.clone then s.clone:Destroy() end

    if restoreCharacter and char and char.Parent and hum and hum.Parent and root and root.Parent then
        root.Anchored = false
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        if target then root.CFrame = target end

        for inst, props in pairs(s.saved) do
            if inst.Parent then
                for name, value in pairs(props) do
                    inst[name] = value
                end
            end
        end

        hum.PlatformStand = false
        hum.Sit = false
        hum.WalkSpeed = s.walkSpeed
        hum.JumpPower = s.jumpPower
        hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        hum.HipHeight = s.hipHeight
        task.delay(0.05, function()
            if hum.Parent then hum.HipHeight = s.hipHeight end
        end)
        task.delay(0.2, function()
            if hum.Parent then hum.HipHeight = s.hipHeight end
        end)

        workspace.CurrentCamera.CameraSubject = hum
    end
end

local function invisEnable()
    if invisState then return false end

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health <= 0 then return false end

    local startCFrame = root.CFrame

    local wasArchivable = char.Archivable
    char.Archivable = true
    local clone = char:Clone()
    char.Archivable = wasArchivable

    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("LuaSourceContainer") or d:IsA("Tool") or d:IsA("BodyMover") then
            d:Destroy()
        end
    end
    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("BasePart") then
            d.Transparency = (d.Name == "HumanoidRootPart") and 1 or 0.5
            d.CanCollide = true
            d.Anchored = false
        elseif d:IsA("Decal") then
            d.Transparency = 0.5
        end
    end

    local cloneRoot = clone:FindFirstChild("HumanoidRootPart")
    local cloneHum = clone:FindFirstChildOfClass("Humanoid")
    if not cloneRoot or not cloneHum then
        clone:Destroy()
        return false
    end

    cloneHum.PlatformStand = false
    cloneHum.AutoRotate = true
    clone.Parent = workspace
    cloneRoot.CFrame = startCFrame
    cloneRoot.AssemblyLinearVelocity = Vector3.zero
    cloneHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

    local animator = cloneHum:FindFirstChildOfClass("Animator")
    if not animator then
        animator = Instance.new("Animator")
        animator.Parent = cloneHum
    end

    local tracks = {
        idle = loadTrack(animator, ANIM_IDS.idle, true),
        walk = loadTrack(animator, ANIM_IDS.walk, true),
        jump = loadTrack(animator, ANIM_IDS.jump, false),
        fall = loadTrack(animator, ANIM_IDS.fall, true),
    }

    invisState = {
        char = char,
        hum = hum,
        root = root,
        clone = clone,
        cloneHum = cloneHum,
        tracks = tracks,
        connections = {},
        saved = {},
        walkSpeed = hum.WalkSpeed,
        jumpPower = hum.JumpPower,
        hipHeight = hum.HipHeight,
        current = nil,
    }

    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then
            invisState.saved[d] = { Transparency = d.Transparency, CanCollide = d.CanCollide }
            d.Transparency = 1
            d.CanCollide = false
        elseif d:IsA("Decal") then
            invisState.saved[d] = { Transparency = d.Transparency }
            d.Transparency = 1
        end
    end

    local hiddenPosition = startCFrame.Position + Vector3.new(0, -500, 0)
    local hiddenCFrame = CFrame.new(hiddenPosition) * CFrame.Angles(math.pi, 0, 0)
    invisState.hiddenCFrame = hiddenCFrame
    root.CFrame = hiddenCFrame
    root.AssemblyLinearVelocity = Vector3.zero
    hum.PlatformStand = true
    hum.WalkSpeed = 0
    hum.JumpPower = 0

    table.insert(invisState.connections, RunService.Heartbeat:Connect(function()
        if not invisState or invisState.root ~= root or not root.Parent then return end
        if root.CFrame.Position ~= invisState.hiddenCFrame.Position or root.AssemblyLinearVelocity.Magnitude > 0.01 then
            root.CFrame = invisState.hiddenCFrame
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
    end))

    workspace.CurrentCamera.CameraSubject = cloneHum

    local tool = char:FindFirstChildOfClass("Tool")
    if tool then attachTool(tool) end

    table.insert(invisState.connections, char.ChildAdded:Connect(function(child)
        if child:IsA("Tool") then
            task.defer(attachTool, child)
        end
    end))

    table.insert(invisState.connections, hum.Died:Connect(function()
        invisCleanup(false)
        if InvisToggle then
            invisBusy = true
            InvisToggle:Set(false)
            invisBusy = false
        end
    end))

    table.insert(invisState.connections, RunService.RenderStepped:Connect(function()
        local s = invisState
        if not s then return end

        if not s.clone.Parent or s.cloneHum.Health <= 0 then
            invisCleanup(true)
            return
        end

        local flyingNow = flying == true

        if not flyingNow then
            s.cloneHum:Move(s.hum.MoveDirection, false)
            s.cloneHum.Jump = UIS:IsKeyDown(Enum.KeyCode.Space) or s.hum.Jump
        end

        local want = "idle"
        local floor = s.cloneHum.FloorMaterial
        if flyingNow then
            want = "idle"
        elseif floor == Enum.Material.Air then
            want = (s.clone.HumanoidRootPart.AssemblyLinearVelocity.Y > 1) and "jump" or "fall"
        elseif s.cloneHum.MoveDirection.Magnitude > 0.1 then
            want = "walk"
        end

        if want ~= s.current then
            if s.current then s.tracks[s.current]:Stop(0.1) end
            s.tracks[want]:Play(0.1)
            s.current = want
        end
    end))

    return true
end

InvisToggle = InvisTab:CreateToggle({
    Name = "Invisibility (Taste X)",
    CurrentValue = false,
    Callback = function(value)
        if invisBusy then return end
        if value then
            if not invisEnable() then
                invisBusy = true
                InvisToggle:Set(false)
                invisBusy = false
            end
        else
            invisCleanup(true)
        end
    end,
})

section(InvisTab, "Invis ESP (GeileMeilen)")

local esp = {
    enabled = false,
    normalColor = ACCENT,
    invisColor = Color3.fromRGB(255, 170, 0),
    objects = {},
    folder = nil,
    conn = nil,
}

local function isInvisUser(root)
    return root.CFrame.UpVector.Y < -0.95
end

local function createEsp(plr)
    local ghost = Instance.new("Part")
    ghost.Name = "Ghost_" .. plr.Name
    ghost.Anchored = true
    ghost.CanCollide = false
    ghost.CanQuery = false
    ghost.CanTouch = false
    ghost.Transparency = 1
    ghost.Size = Vector3.new(4, 5, 2)
    ghost.Parent = esp.folder

    local highlight = Instance.new("Highlight")
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillTransparency = 0.7
    highlight.OutlineTransparency = 0
    highlight.Enabled = false
    highlight.Parent = esp.folder

    local billboard = Instance.new("BillboardGui")
    billboard.Size = UDim2.new(0, 200, 0, 40)
    billboard.StudsOffset = Vector3.new(0, 3.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Enabled = false
    billboard.Parent = esp.folder

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.TextStrokeTransparency = 0
    label.Parent = billboard

    local obj = { ghost = ghost, highlight = highlight, billboard = billboard, label = label }
    esp.objects[plr] = obj
    return obj
end

local function hideEsp(obj)
    obj.highlight.Enabled = false
    obj.billboard.Enabled = false
    obj.highlight.Adornee = nil
    obj.billboard.Adornee = nil
end

local function removeEsp(plr)
    local obj = esp.objects[plr]
    if not obj then return end
    esp.objects[plr] = nil
    obj.ghost:Destroy()
    obj.highlight:Destroy()
    obj.billboard:Destroy()
end

local function updateEsp()
    local cam = workspace.CurrentCamera
    if not cam then return end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local obj = esp.objects[plr] or createEsp(plr)
            local char = plr.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")

            if not root then
                hideEsp(obj)
            else
                local invis = isInvisUser(root)
                local color = invis and esp.invisColor or esp.normalColor
                local pos

                if invis then
                    pos = root.Position + Vector3.new(0, 80, 0)
                    obj.ghost.CFrame = CFrame.new(pos)
                    obj.highlight.Adornee = obj.ghost
                    obj.billboard.Adornee = obj.ghost
                else
                    pos = root.Position
                    obj.highlight.Adornee = char
                    obj.billboard.Adornee = char:FindFirstChild("Head") or root
                end

                obj.highlight.FillColor = color
                obj.highlight.OutlineColor = color
                obj.label.TextColor3 = color
                obj.label.Text = (invis and "[INVIS] " or "") .. plr.Name .. "\n" .. math.floor((cam.CFrame.Position - pos).Magnitude) .. " studs"
                obj.highlight.Enabled = true
                obj.billboard.Enabled = true
            end
        end
    end
end

local function setEsp(on)
    if on == esp.enabled then return end
    esp.enabled = on

    if on then
        esp.folder = Instance.new("Folder")
        esp.folder.Name = "BrookhavenHubESP"
        esp.folder.Parent = workspace
        esp.conn = RunService.RenderStepped:Connect(updateEsp)
    else
        if esp.conn then
            esp.conn:Disconnect()
            esp.conn = nil
        end
        for plr in pairs(esp.objects) do
            removeEsp(plr)
        end
        if esp.folder then
            esp.folder:Destroy()
            esp.folder = nil
        end
    end
end

EspToggle = InvisTab:CreateToggle({
    Name = "ESP (Namen & Invis-Erkennung)",
    CurrentValue = false,
    Callback = function(value)
        setEsp(value)
    end,
})

InvisTab:CreateColorPicker({
    Name = "Farbe: Spieler",
    Color = esp.normalColor,
    Callback = function(color)
        esp.normalColor = color
    end,
})

InvisTab:CreateColorPicker({
    Name = "Farbe: Invis-Spieler",
    Color = esp.invisColor,
    Callback = function(color)
        esp.invisColor = color
    end,
})

section(SettingsTab, "Info")

SettingsTab:CreateParagraph({
    Name = "Credits",
    Content = "Brookhaven Hub v" .. VERSION .. "\nHover & Fly: CoolStudios\nInvisibility & ESP: GeileMeilen",
})

section(SettingsTab, "Aktionen")

SettingsTab:CreateButton({
    Name = "Alles stoppen",
    Callback = function()
        stopHover()
        restoreCamera()
        stopFly()
        invisCleanup(true)
        setEsp(false)
        notify("Brookhaven Hub", "Alle Features gestoppt")
    end,
})

SettingsTab:CreateButton({
    Name = "Unload",
    Callback = function()
        if Unloaded then return end
        Unloaded = true

        stopHover()
        restoreCamera()
        stopFly(true)
        invisCleanup(true)
        setEsp(false)

        for _, connection in ipairs(Connections) do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(Connections)

        if hoverConn then
            pcall(function() hoverConn:Disconnect() end)
        end
        if viewConn then
            pcall(function() viewConn:Disconnect() end)
        end

        pcall(function()
            Window:Unload()
        end)
    end,
})

bind(Players.PlayerAdded, function()
    task.wait(0.5)
    if not Unloaded then
        hoverRefresh()
    end
end)

bind(Players.PlayerRemoving, function(player)
    removeEsp(player)

    if hoverSelected == player.Name then
        hoverSelected = nil
        stopHover()
        restoreCamera()
    end

    task.defer(function()
        if not Unloaded then
            hoverRefresh()
        end
    end)
end)

bind(UIS.InputBegan, function(input, processed)
    if processed or Unloaded then return end

    if input.KeyCode == Enum.KeyCode.F then
        if flying then
            stopFly()
            pcall(function() FlyToggle:Set(false) end)
        else
            startFly()
            pcall(function() FlyToggle:Set(true) end)
        end
    elseif input.KeyCode == Enum.KeyCode.X then
        invisBusy = true
        if invisState then
            invisCleanup(true)
            pcall(function() InvisToggle:Set(false) end)
        else
            if invisEnable() then
                pcall(function() InvisToggle:Set(true) end)
            end
        end
        invisBusy = false
    end
end)

bind(LocalPlayer.Idled, function()
    if Unloaded then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new(0, 0))
    end)
end)

bind(LocalPlayer.CharacterAdded, function()
    if flying then
        flying = false
        if flyConn then flyConn:Disconnect() flyConn = nil end
        detachFly()
        pcall(function() FlyToggle:Set(false) end)
    end
    stopHover()
    if autoView then
        task.wait(0.5)
        startView()
    end
end)

bind(LocalPlayer.CharacterRemoving, function()
    invisCleanup(false)
    pcall(function() InvisToggle:Set(false) end)
    stopHover()
end)

notify("Brookhaven Hub", "v" .. VERSION .. " geladen | by CoolStudios", 4)