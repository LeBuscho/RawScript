if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local hoverHeight = 970
local selected = nil
local hovering = false
local autoView = false
local hoverConn = nil
local viewConn = nil
local wasAnchored = nil
local wasPlatformStand = nil

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()

local Window = Rayfield:CreateWindow({
    name = "CoolStudios Hover",
    subtitle = "Rayfield Gen2",
    sidebarLayout = true,
    profile = "CoolStudios",
    theme = "cobalt",
})

local function makeTab(name)
    local ok, tab = pcall(function()
        return Window:CreateTab(name)
    end)

    if ok and tab then
        return tab
    end

    ok, tab = pcall(function()
        return Window:CreateTab({
            name = name,
            Name = name
        })
    end)

    return ok and tab or nil
end

local tab = makeTab("Main")

if not tab then
    return
end

local function otherNames()
    local names = {}

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            table.insert(names, plr.Name)
        end
    end

    table.sort(names)
    return names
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
    if not selected then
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

        local target = Players:FindFirstChild(selected)
        local char = target and target.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")

        if hum then
            Camera.CameraType = Enum.CameraType.Custom
            Camera.CameraSubject = hum
        end
    end)
end

local dropdown = tab:CreateDropdown({
    name = "Spieler",
    options = otherNames(),
    placeholder = "Spieler wählen",

    callback = function(value)
        selected = value

        if autoView then
            startView()
        end
    end,
})

local function refresh()
    if selected and not Players:FindFirstChild(selected) then
        selected = nil
        stopHover()
        restoreCamera()
    end

    pcall(function()
        dropdown:Refresh(otherNames())
    end)
end

tab:CreateSlider({
    name = "Höhe",
    range = {-80, 975},
    increment = 5,
    suffix = "Studs",
    currentValue = hoverHeight,
    flag = "CoolStudiosHoverHeight",

    callback = function(value)
        hoverHeight = value
    end,
})

function stopHover()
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

        local target = selected and Players:FindFirstChild(selected)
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

tab:CreateToggle({
    name = "Auto View",
    currentValue = false,
    flag = "CoolStudiosAutoView",

    callback = function(value)
        if value then
            if not selected then
                Rayfield:Notify({
                    title = "Auto View",
                    content = "Wähle zuerst einen Spieler aus."
                })
                return
            end

            startView()
        else
            restoreCamera()
        end
    end,
})

tab:CreateToggle({
    name = "Über Spieler schweben",
    currentValue = false,
    flag = "CoolStudiosHover",

    callback = function(value)
        if value then
            if not selected then
                Rayfield:Notify({
                    title = "Hover",
                    content = "Wähle zuerst einen Spieler aus."
                })
                return
            end

            startHover()
        else
            stopHover()
        end
    end,
})

local antiAfkConn = LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new(0, 0))
    end)
end)

local playerAddedConn = Players.PlayerAdded:Connect(refresh)

local playerRemovingConn = Players.PlayerRemoving:Connect(function(player)
    if selected == player.Name then
        selected = nil
        stopHover()
        restoreCamera()
    end

    task.defer(refresh)
end)

local addedConn = LocalPlayer.CharacterAdded:Connect(function(character)
    stopHover()

    if autoView then
        task.wait(0.5)
        startView()
    end
end)

tab:CreateButton({
    name = "Unload",

    callback = function()
        stopHover()
        restoreCamera()

        addedConn:Disconnect()
        playerAddedConn:Disconnect()
        playerRemovingConn:Disconnect()
        antiAfkConn:Disconnect()

        Window:Unload()
    end,
})