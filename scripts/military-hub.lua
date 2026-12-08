if not game:IsLoaded() then game.Loaded:Wait() end
repeat task.wait() until game.Players.LocalPlayer

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
    Name = "Military Hub",
    LoadingTitle = "Military Hub",
    LoadingSubtitle = "by CoolStudios",
    Theme = "Amethyst",
    ConfigurationSaving = {Enabled = false},
    KeySystem = false
})

local MainTab = Window:CreateTab("Main")
local EspTab = Window:CreateTab("ESP")
local AimTab = Window:CreateTab("Aimbot")
local MoveTab = Window:CreateTab("Movement")
local MiscTab = Window:CreateTab("Misc")

local Config = {
    espEnabled = false,
    espNames = true,
    espHealth = true,
    espDistance = true,
    espSpeed = true,
    aimbot = false,
    aimKey = Enum.KeyCode.E,
    aimFov = 120,
    noclip = false,
    infJump = false,
    walkSpeed = 16,
    jumpPower = 50,
}

local espObjects = {}
local aimTarget = nil

local function getRoot()
    local c = LocalPlayer.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid()
    local c = LocalPlayer.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function getClosestPlayer()
    local closest, dist = nil, math.huge
    local root = getRoot()
    if not root then return nil end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local d = (hrp.Position - root.Position).Magnitude
                if d < dist then
                    closest = plr
                    dist = d
                end
            end
        end
    end
    return closest
end

local function getTargetInFov()
    local closest, dist = nil, Config.aimFov
    local mouse = UserInputService:GetMouseLocation()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local head = plr.Character:FindFirstChild("Head")
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            if head and hum and hum.Health > 0 then
                local pos, onScreen = Camera:WorldToViewportPoint(head.Position)
                if onScreen then
                    local d = (Vector2.new(pos.X, pos.Y) - mouse).Magnitude
                    if d < dist then
                        closest = plr
                        dist = d
                    end
                end
            end
        end
    end
    return closest
end

MainTab:CreateSection("Scripts")

MainTab:CreateButton({
    Name = "Invisible laden",
    Callback = function()
        pcall(function()
            loadstring(game:HttpGet("https://gistpad.com/raw/invisible-by-coolstudios"))()
        end)
        Rayfield:Notify({Title = "Military Hub", Content = "Invisible geladen", Duration = 3})
    end
})

MainTab:CreateButton({
    Name = "Fly2 laden",
    Callback = function()
        pcall(function()
            loadstring(game:HttpGet("https://gistpad.com/raw/fly2-by-coolstudios"))()
        end)
        Rayfield:Notify({Title = "Military Hub", Content = "Fly2 geladen", Duration = 3})
    end
})

MainTab:CreateButton({
    Name = "Beides laden",
    Callback = function()
        pcall(function()
            loadstring(game:HttpGet("https://gistpad.com/raw/invisible-by-coolstudios"))()
        end)
        task.wait(0.5)
        pcall(function()
            loadstring(game:HttpGet("https://gistpad.com/raw/fly2-by-coolstudios"))()
        end)
        Rayfield:Notify({Title = "Military Hub", Content = "Beide geladen", Duration = 3})
    end
})

EspTab:CreateToggle({
    Name = "ESP",
    CurrentValue = false,
    Callback = function(v) Config.espEnabled = v end
})

EspTab:CreateToggle({
    Name = "Name",
    CurrentValue = true,
    Callback = function(v) Config.espNames = v end
})

EspTab:CreateToggle({
    Name = "Health",
    CurrentValue = true,
    Callback = function(v) Config.espHealth = v end
})

EspTab:CreateToggle({
    Name = "Distance",
    CurrentValue = true,
    Callback = function(v) Config.espDistance = v end
})

EspTab:CreateToggle({
    Name = "Speed",
    CurrentValue = true,
    Callback = function(v) Config.espSpeed = v end
})

AimTab:CreateToggle({
    Name = "Aimbot",
    CurrentValue = false,
    Callback = function(v) Config.aimbot = v end
})

AimTab:CreateSlider({
    Name = "FOV",
    Range = {50, 500},
    Increment = 10,
    CurrentValue = 120,
    Callback = function(v) Config.aimFov = v end
})

AimTab:CreateKeybind({
    Name = "Aim Key",
    CurrentKeybind = "E",
    HoldToInteract = true,
    Callback = function() end
})

MoveTab:CreateSlider({
    Name = "WalkSpeed",
    Range = {16, 300},
    Increment = 1,
    CurrentValue = 16,
    Callback = function(v)
        Config.walkSpeed = v
        local h = getHumanoid()
        if h then h.WalkSpeed = v end
    end
})

MoveTab:CreateSlider({
    Name = "JumpPower",
    Range = {50, 300},
    Increment = 1,
    CurrentValue = 50,
    Callback = function(v)
        Config.jumpPower = v
        local h = getHumanoid()
        if h then h.UseJumpPower = true h.JumpPower = v end
    end
})

MoveTab:CreateToggle({
    Name = "Noclip",
    CurrentValue = false,
    Callback = function(v) Config.noclip = v end
})

MoveTab:CreateToggle({
    Name = "Infinite Jump",
    CurrentValue = false,
    Callback = function(v) Config.infJump = v end
})

MiscTab:CreateButton({
    Name = "Rejoin",
    Callback = function()
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end
})

MiscTab:CreateButton({
    Name = "Unload",
    Callback = function()
        Config.espEnabled = false
        Config.aimbot = false
        Config.noclip = false
        for _, o in pairs(espObjects) do
            pcall(function() o.highlight:Destroy() end)
            pcall(function() o.billboard:Destroy() end)
        end
        espObjects = {}
        Rayfield:Destroy()
    end
})

UserInputService.JumpRequest:Connect(function()
    if Config.infJump then
        local h = getHumanoid()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

RunService.Stepped:Connect(function()
    if Config.noclip then
        local c = LocalPlayer.Character
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        end
    end
end)

local function createEsp(plr)
    if espObjects[plr] then return end
    local c = plr.Character
    local head = c and c:FindFirstChild("Head")
    if not head then return end

    local highlight = Instance.new("Highlight")
    highlight.FillTransparency = 0.5
    highlight.FillColor = Color3.fromRGB(255, 0, 0)
    highlight.OutlineColor = Color3.fromRGB(255, 0, 0)
    highlight.Parent = c

    local billboard = Instance.new("BillboardGui")
    billboard.Size = UDim2.new(0, 150, 0, 60)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = head

    local text = Instance.new("TextLabel")
    text.Size = UDim2.new(1, 0, 1, 0)
    text.BackgroundTransparency = 1
    text.TextColor3 = Color3.new(1, 1, 1)
    text.TextStrokeTransparency = 0.3
    text.Font = Enum.Font.SourceSansBold
    text.TextSize = 14
    text.Text = ""
    text.Parent = billboard

    espObjects[plr] = {highlight = highlight, billboard = billboard, text = text, char = c}
end

RunService.RenderStepped:Connect(function()
    if Config.espEnabled then
        local root = getRoot()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                local head = plr.Character:FindFirstChild("Head")
                if hrp and hum and head and hum.Health > 0 then
                    local o = espObjects[plr]
                    if not o or o.char ~= plr.Character then
                        if o then
                            pcall(function() o.highlight:Destroy() end)
                            pcall(function() o.billboard:Destroy() end)
                            espObjects[plr] = nil
                        end
                        createEsp(plr)
                        o = espObjects[plr]
                    end
                    if o and o.text then
                        local lines = {}
                        if Config.espNames then table.insert(lines, plr.DisplayName) end
                        if Config.espHealth then table.insert(lines, "HP: " .. math.floor(hum.Health)) end
                        if Config.espDistance and root then
                            table.insert(lines, math.floor((hrp.Position - root.Position).Magnitude) .. "m")
                        end
                        if Config.espSpeed then
                            table.insert(lines, math.floor(hrp.AssemblyLinearVelocity.Magnitude) .. " spd")
                        end
                        o.text.Text = table.concat(lines, "\n")
                    end
                else
                    local o = espObjects[plr]
                    if o then
                        pcall(function() o.highlight:Destroy() end)
                        pcall(function() o.billboard:Destroy() end)
                        espObjects[plr] = nil
                    end
                end
            end
        end
    else
        for plr, o in pairs(espObjects) do
            pcall(function() o.highlight:Destroy() end)
            pcall(function() o.billboard:Destroy() end)
            espObjects[plr] = nil
        end
    end

    if Config.aimbot and UserInputService:IsKeyDown(Config.aimKey) then
        local target = getTargetInFov()
        if target and target.Character then
            local head = target.Character:FindFirstChild("Head")
            if head then
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position)
            end
        end
    end
end)

Rayfield:Notify({Title = "Military Hub", Content = "geladen", Duration = 3})