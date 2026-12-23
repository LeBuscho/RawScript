if not game:IsLoaded() then
    game.Loaded:Wait()
end

repeat
    task.wait()
until game.Players.LocalPlayer

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local function destroyNetworkPause()
    pcall(function()
        local np = game:GetService("CoreGui").RobloxGui["CoreScripts/NetworkPause"]
        if np then
            np:Destroy()
        end
    end)
end

destroyNetworkPause()

local function getCamera()
    return workspace.CurrentCamera
end

local function getChar()
    return LocalPlayer.Character
end

local function getHum()
    local char = getChar()
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
    local char = getChar()
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function getSeat()
    local hum = getHum()
    return hum and hum.SeatPart or nil
end

local function getVehicle()
    local seat = getSeat()
    return seat and seat:FindFirstAncestorOfClass("Model") or nil
end

local function getMovePart(model)
    if not model then
        return nil
    end
    return model.PrimaryPart
        or model:FindFirstChildWhichIsA("VehicleSeat", true)
        or model:FindFirstChildWhichIsA("Seat", true)
        or model:FindFirstChildWhichIsA("BasePart", true)
end

local function isWheelPart(part)
    if not part or not part:IsA("BasePart") then
        return false
    end
    local current = part
    while current and current ~= workspace do
        local n = string.lower(current.Name)
        if string.find(n, "wheel", 1, true)
            or string.find(n, "tire", 1, true)
            or string.find(n, "tyre", 1, true)
            or string.find(n, "reifen", 1, true)
            or string.find(n, "rad", 1, true) then
            return true
        end
        current = current.Parent
    end
    return false
end

local function zeroVel(model)
    if not model then
        return
    end
    for _, part in ipairs(model:GetDescendants()) do
        if part:IsA("BasePart") then
            pcall(function()
                part.AssemblyLinearVelocity = Vector3.zero
                part.AssemblyAngularVelocity = Vector3.zero
            end)
        end
    end
end

local godmode = false
local antiSit = false
local antiVoid = false
local antiAfk = true
local antiTaser = false
local antiNetPause = true

local speedOn = false
local currentSpeed = 16

local noclipOn = false
local infJump = false

local clickFootTP = false
local pushObjects = false

local pushPower = 1000
local aimRange = 160
local tweenTime = 1.4

local massOn = false
local massDensity = 20

local walkFlyOn = false
local walkFlySpeed = 60
local accelOn = true
local accelFactor = 8
local flyVelocity = Vector3.zero

local selectedPlayer = "Niemand"

local freecamOn = false
local freecamSpeed = 60
local spectating = false

local freezeCFrame = nil

local fullbright = false
local espOn = false
local vehicleEspOn = false

local currentFOV = 70

local trollFly = false
local trollSpin = false
local trollInvisible = false

local trollFlySpeed = 60
local trollSpinSpeed = 8

local aimedName = "-"

local vehicleFlyOn = false
local vehicleFlySpeed = 500
local vehicleFlyBoost = 1500
local vehicleFlingOnTouch = true
local vehicleFlingPower = 5000

local vehicleNoclipOn = false
local vehicleHoverOn = false
local vehicleHoverHeight = 6
local vehicleFollowOn = false
local vehicleSpinOn = false
local vehicleSpinSpeed = 120
local vehicleMassOn = false
local vehicleMassDensity = 50
local vehicleInvisibleOn = false
local vehicleBoostPower = 300
local seatMaxSpeed = 200
local seatTorque = 200

local vehicleFlyBodyVel = nil
local vehicleFlyBodyGyro = nil
local vehicleFlyConn = nil

local antiRunOverOn = false
local antiRunOverRange = 30

local launchCarsOnTouch = false
local launchPower = 800

local heavyBodyOn = false
local heavyBodyDensity = 100

local ramRunning = false
local ramSpeed = 300
local ramSpinTime = 2
local ramSpinSpeed = 400
local ramArriveRange = 15
local ramTimeout = 15
local ramReenterOn = false
local ramMode = "Auto"
local ramLastMode = "-"

local touchFlingOn = false
local walkFlingOn = false
local touchFlingVelocity = 1300
local touchFlingDuration = 0.1
local autoReenterOn = true

local tfState = "idle"
local tfVelocityStart = 0
local tfVehicle = nil
local tfSeat = nil
local tfCFrame = nil
local tfContactLost = nil
local tfTouching = false
local tfConns = {}
local tfConnsVehicle = nil

local wfTargetPart = nil
local wfTouching = false
local wfStart = 0
local wfContactLost = nil
local wfConns = {}
local wfConnsChar = nil

local lastVehicle = nil

local espFolder = Instance.new("Folder")
espFolder.Name = "UniTurboESP"
espFolder.Parent = workspace

local vehicleEspFolder = Instance.new("Folder")
vehicleEspFolder.Name = "UniTurboVehicleESP"
vehicleEspFolder.Parent = workspace

local noclipConn = nil
local freecamConn = nil
local afkConn = nil
local moveConn = nil
local trollFlyConn = nil
local trollSpinConn = nil
local walkFlyConn = nil

local stopMove
local stopSpectate
local stopVehicleFly

local Window = Rayfield:CreateWindow({
    Name = "Universal Turbo v8.4.1",
    LoadingTitle = "Universal Turbo v8.4.1",
    LoadingSubtitle = "by CoolStudios",
    Theme = "Amethyst",
    ConfigurationSaving = {
        Enabled = false
    },
    Discord = {
        Enabled = false,
        Invite = "noinvitelink",
        RememberJoins = false
    },
    KeySystem = false
})

local InfoTab = Window:CreateTab("Info", nil)
local SchutzTab = Window:CreateTab("Schutz", nil)
local MoveTab = Window:CreateTab("Bewegung", nil)
local KraftTab = Window:CreateTab("Kraft", nil)
local FahrzeugTab = Window:CreateTab("Fahrzeug", nil)
local RammenTab = Window:CreateTab("Rammen", nil)
local ZerstoerTab = Window:CreateTab("Zerstören", nil)
local ObjekteTab = Window:CreateTab("Objekte", nil)
local SpielerTab = Window:CreateTab("Spieler", nil)
local VisualTab = Window:CreateTab("Visual", nil)
local ExtraTab = Window:CreateTab("Extra", nil)
local TrollTab = Window:CreateTab("TROLL", nil)

local function notify(title, content, duration)
    pcall(function()
        Rayfield:Notify({
            Title = title,
            Content = content,
            Duration = duration or 3
        })
    end)
end

local specGui = Instance.new("ScreenGui")
specGui.Name = "UniTurboSpectate"
specGui.ResetOnSpawn = false
specGui.IgnoreGuiInset = true
specGui.DisplayOrder = 3000
specGui.Enabled = false
specGui.Parent = PlayerGui

local specBtn = Instance.new("TextButton")
specBtn.AnchorPoint = Vector2.new(1, 1)
specBtn.Position = UDim2.new(1, -24, 1, -24)
specBtn.Size = UDim2.new(0, 170, 0, 46)
specBtn.BackgroundColor3 = Color3.fromRGB(150, 40, 55)
specBtn.Text = "Spectate aus"
specBtn.Font = Enum.Font.GothamBold
specBtn.TextColor3 = Color3.new(1, 1, 1)
specBtn.TextSize = 18
specBtn.Parent = specGui

Instance.new("UICorner", specBtn).CornerRadius = UDim.new(0, 12)

local aimGui = Instance.new("ScreenGui")
aimGui.Name = "UniTurboAim"
aimGui.ResetOnSpawn = false
aimGui.IgnoreGuiInset = true
aimGui.DisplayOrder = 2500
aimGui.Parent = PlayerGui

local aimLab = Instance.new("TextLabel")
aimLab.AnchorPoint = Vector2.new(0.5, 0)
aimLab.Position = UDim2.new(0.5, 0, 0, 70)
aimLab.Size = UDim2.new(0, 460, 0, 30)
aimLab.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
aimLab.BackgroundTransparency = 0.6
aimLab.TextColor3 = Color3.new(1, 1, 1)
aimLab.Font = Enum.Font.GothamBold
aimLab.TextSize = 16
aimLab.Text = ""
aimLab.Parent = aimGui

Instance.new("UICorner", aimLab).CornerRadius = UDim.new(0, 8)

local freecamPart = Instance.new("Part")
freecamPart.Name = "UniTurboFreecam"
freecamPart.Anchored = true
freecamPart.CanCollide = false
freecamPart.CanQuery = false
freecamPart.CanTouch = false
freecamPart.Transparency = 1
freecamPart.Size = Vector3.new(1, 1, 1)
freecamPart.Parent = workspace

local camPart = Instance.new("Part")
camPart.Name = "UniTurboSpectateCam"
camPart.Anchored = true
camPart.CanCollide = false
camPart.CanQuery = false
camPart.CanTouch = false
camPart.Transparency = 1
camPart.Size = Vector3.new(1, 1, 1)
camPart.Parent = workspace

local function startSpectate(target)
    if not target or not target.Character then
        notify("Spectate", "Spieler nicht gefunden")
        return
    end
    local targetRoot = target.Character:FindFirstChild("HumanoidRootPart")
    if not targetRoot then
        return
    end
    spectating = true
    camPart.CFrame = targetRoot.CFrame
    task.spawn(function()
        while spectating and target.Parent do
            local char = target.Character
            if char then
                local tr = char:FindFirstChild("HumanoidRootPart")
                if tr then
                    camPart.CFrame = tr.CFrame
                end
            end
            task.wait(0.05)
        end
    end)
    local camera = getCamera()
    if camera then
        camera.CameraSubject = camPart
        camera.CameraType = Enum.CameraType.Custom
    end
    specGui.Enabled = true
end

stopSpectate = function()
    spectating = false
    specGui.Enabled = false
    local hum = getHum()
    local camera = getCamera()
    if hum and camera then
        camera.CameraSubject = hum
    end
end

specBtn.MouseButton1Click:Connect(function()
    stopSpectate()
end)

local function startFreecam()
    local root = getRoot()
    if not root then
        return
    end
    local camera = getCamera()
    if not camera then
        return
    end
    freecamOn = true
    freezeCFrame = root.CFrame
    root.Anchored = true
    freecamPart.CFrame = camera.CFrame
    freecamConn = RunService.RenderStepped:Connect(function(dt)
        if not freecamOn then
            return
        end
        local cam = getCamera()
        if not cam then
            return
        end
        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            move += freecamPart.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            move -= freecamPart.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            move -= freecamPart.CFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            move += freecamPart.CFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            move += Vector3.new(0, 1, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            move += Vector3.new(0, -1, 0)
        end
        local speed = freecamSpeed
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
            speed = freecamSpeed * 2
        end
        if move.Magnitude > 0 then
            freecamPart.CFrame = freecamPart.CFrame + move.Unit * speed * dt
        end
        cam.CFrame = freecamPart.CFrame
    end)
    notify("Freecam", "An | Shift+P = aus", 3)
end

local function stopFreecam()
    freecamOn = false
    if freecamConn then
        freecamConn:Disconnect()
        freecamConn = nil
    end
    local root = getRoot()
    if root then
        root.Anchored = false
    end
    local hum = getHum()
    local camera = getCamera()
    if hum and camera then
        camera.CameraSubject = hum
        camera.CameraType = Enum.CameraType.Custom
    end
end

local function getAimedObject()
    local camera = getCamera()
    if not camera then
        return nil
    end
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    local exclude = { espFolder, vehicleEspFolder, freecamPart, camPart }
    local char = getChar()
    if char then
        table.insert(exclude, char)
    end
    rayParams.FilterDescendantsInstances = exclude
    local result = workspace:Raycast(
        camera.CFrame.Position,
        camera.CFrame.LookVector * aimRange,
        rayParams
    )
    if not result then
        return nil
    end
    local model = result.Instance:FindFirstAncestorOfClass("Model")
    if model and model ~= char then
        return model
    end
    return result.Instance
end

stopMove = function()
    if moveConn then
        moveConn:Disconnect()
        moveConn = nil
    end
end

local function tweenObject(object, targetCFrame)
    local movePart = getMovePart(object)
    if not movePart then
        return
    end
    stopMove()
    local startCF = movePart.CFrame
    local elapsed = 0
    moveConn = RunService.Heartbeat:Connect(function(dt)
        elapsed += dt
        local alpha = math.min(elapsed / tweenTime, 1)
        local eased = alpha * alpha * (3 - 2 * alpha)
        movePart.CFrame = startCF:Lerp(targetCFrame, eased)
        if alpha >= 1 then
            stopMove()
        end
    end)
end

local vehicleCache = {}
local cacheDirty = true

workspace.ChildAdded:Connect(function()
    cacheDirty = true
end)

workspace.ChildRemoved:Connect(function()
    cacheDirty = true
end)

local function looksLikeVehicle(model)
    if not model:IsA("Model") then
        return false
    end
    for _, part in ipairs(model:GetDescendants()) do
        if part:IsA("VehicleSeat") or part:IsA("Seat") then
            return true
        end
    end
    return false
end

local function getAllVehicles()
    if cacheDirty then
        local newCache = {}
        for _, model in ipairs(workspace:GetChildren()) do
            if looksLikeVehicle(model) then
                table.insert(newCache, model)
            end
        end
        vehicleCache = newCache
        cacheDirty = false
    end
    return vehicleCache
end

local function getOwnVehicle()
    if lastVehicle and lastVehicle.Parent then
        return lastVehicle
    end
    local root = getRoot()
    local nearest = nil
    local nearestDist = math.huge
    for _, vehicle in ipairs(getAllVehicles()) do
        local movePart = getMovePart(vehicle)
        if movePart and root then
            local dist = (movePart.Position - root.Position).Magnitude
            if dist < nearestDist then
                nearestDist = dist
                nearest = vehicle
            end
        end
    end
    return nearest
end

local function applyMass(on)
    local root = getRoot()
    if not root then
        return
    end
    pcall(function()
        if on then
            root.CustomPhysicalProperties = PhysicalProperties.new(massDensity, 0.7, 0.3, 100, 100)
        else
            root.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0.5, 1, 1)
        end
    end)
end

local function applyHeavyBody(on)
    local root = getRoot()
    if not root then
        return
    end
    pcall(function()
        if on then
            root.CustomPhysicalProperties = PhysicalProperties.new(heavyBodyDensity, 0.7, 0.3, 100, 100)
        else
            root.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0.5, 1, 1)
        end
    end)
end

local function stopNearbyCars()
    local root = getRoot()
    if not root then
        return
    end
    for _, vehicle in ipairs(getAllVehicles()) do
        local movePart = getMovePart(vehicle)
        if movePart and (movePart.Position - root.Position).Magnitude <= antiRunOverRange then
            pcall(function()
                movePart.AssemblyLinearVelocity = Vector3.zero
                movePart.AssemblyAngularVelocity = Vector3.zero
            end)
        end
    end
end

local function checkCarTouch()
    local root = getRoot()
    if not root then
        return
    end
    for _, vehicle in ipairs(getAllVehicles()) do
        local movePart = getMovePart(vehicle)
        if movePart and (movePart.Position - root.Position).Magnitude <= antiRunOverRange then
            local velocity = movePart.AssemblyLinearVelocity
            if velocity.Magnitude > 8 then
                pcall(function()
                    movePart.AssemblyLinearVelocity = -velocity.Unit * launchPower
                end)
            end
        end
    end
end

local function flingOnTouch()
    if not vehicleFlyOn or not vehicleFlingOnTouch then
        return
    end
    local myVehicle = getVehicle()
    local myMovePart = myVehicle and getMovePart(myVehicle)
    if not myMovePart then
        return
    end
    local myPos = myMovePart.Position
    local flingRange = 12
    for _, vehicle in ipairs(getAllVehicles()) do
        if vehicle ~= myVehicle then
            local movePart = getMovePart(vehicle)
            if movePart then
                local dist = (movePart.Position - myPos).Magnitude
                if dist <= flingRange then
                    local direction = (movePart.Position - myPos).Unit
                    if direction.Magnitude < 0.1 then
                        direction = Vector3.new(0, 1, 0)
                    end
                    pcall(function()
                        movePart.AssemblyLinearVelocity = direction * vehicleFlingPower + Vector3.new(0, vehicleFlingPower * 0.5, 0)
                        movePart.AssemblyAngularVelocity = Vector3.new(
                            math.random(-50, 50),
                            math.random(-50, 50),
                            math.random(-50, 50)
                        )
                    end)
                end
            end
        end
    end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local targetRoot = player.Character:FindFirstChild("HumanoidRootPart")
            if targetRoot then
                local dist = (targetRoot.Position - myPos).Magnitude
                if dist <= flingRange then
                    local direction = (targetRoot.Position - myPos).Unit
                    if direction.Magnitude < 0.1 then
                        direction = Vector3.new(0, 1, 0)
                    end
                    pcall(function()
                        targetRoot.AssemblyLinearVelocity = direction * vehicleFlingPower + Vector3.new(0, vehicleFlingPower * 0.5, 0)
                        targetRoot.AssemblyAngularVelocity = Vector3.new(
                            math.random(-30, 30),
                            math.random(-30, 30),
                            math.random(-30, 30)
                        )
                    end)
                end
            end
        end
    end
end

local function startWalkFly()
    local root = getRoot()
    if not root then
        return
    end
    walkFlyOn = true
    flyVelocity = Vector3.zero
    local bodyVel = Instance.new("BodyVelocity")
    bodyVel.Name = "UniTurboFly"
    bodyVel.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    bodyVel.Velocity = Vector3.zero
    bodyVel.Parent = root
    walkFlyConn = RunService.RenderStepped:Connect(function(dt)
        if not walkFlyOn then
            return
        end
        local r = getRoot()
        local camera = getCamera()
        if not r or not camera then
            return
        end
        local camCF = camera.CFrame
        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            move += camCF.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            move -= camCF.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            move -= camCF.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            move += camCF.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            move += Vector3.new(0, 1, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            move += Vector3.new(0, -1, 0)
        end
        local speed = walkFlySpeed
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
            speed = walkFlySpeed * 2
        end
        local target = move.Magnitude > 0 and move.Unit * speed or Vector3.zero
        if accelOn then
            flyVelocity = flyVelocity:Lerp(target, math.min(accelFactor * dt, 1))
        else
            flyVelocity = target
        end
        bodyVel.Velocity = flyVelocity
        if move.Magnitude > 0 then
            local flatLook = camCF.LookVector
            flatLook = Vector3.new(flatLook.X, 0, flatLook.Z)
            if flatLook.Magnitude > 0.01 then
                local targetYaw = math.atan2(-flatLook.X, -flatLook.Z)
                local currentYaw = select(2, r.CFrame:ToOrientation())
                local diff = targetYaw - currentYaw
                while diff > math.pi do
                    diff -= math.pi * 2
                end
                while diff < -math.pi do
                    diff += math.pi * 2
                end
                r.CFrame = r.CFrame * CFrame.Angles(0, diff * math.min(accelFactor * dt, 1), 0)
            end
        end
    end)
    notify("WalkFly", "An | WASD + Space/Strg | Shift = 2x", 3)
end

local function stopWalkFly()
    walkFlyOn = false
    if walkFlyConn then
        walkFlyConn:Disconnect()
        walkFlyConn = nil
    end
    local root = getRoot()
    if root then
        local bodyVel = root:FindFirstChild("UniTurboFly")
        if bodyVel then
            bodyVel:Destroy()
        end
    end
    flyVelocity = Vector3.zero
end

local function startVehicleFly()
    local seat = getSeat()
    if not seat then
        notify("Vehicle Fly", "Du sitzt in keinem Auto")
        return
    end
    local vehicle = getVehicle()
    local movePart = vehicle and getMovePart(vehicle)
    if not movePart then
        notify("Vehicle Fly", "Kein MovePart gefunden")
        return
    end
    vehicleFlyOn = true
    vehicleFlyBodyVel = Instance.new("BodyVelocity")
    vehicleFlyBodyVel.Name = "VehicleFlyVel"
    vehicleFlyBodyVel.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    vehicleFlyBodyVel.P = 9e4
    vehicleFlyBodyVel.Velocity = Vector3.zero
    vehicleFlyBodyVel.Parent = movePart
    vehicleFlyBodyGyro = Instance.new("BodyGyro")
    vehicleFlyBodyGyro.Name = "VehicleFlyGyro"
    vehicleFlyBodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    vehicleFlyBodyGyro.P = 9e4
    vehicleFlyBodyGyro.CFrame = movePart.CFrame
    vehicleFlyBodyGyro.Parent = movePart
    local smoothVel = Vector3.zero
    vehicleFlyConn = RunService.Heartbeat:Connect(function()
        if not vehicleFlyOn then
            return
        end
        local currentSeat = getSeat()
        if not currentSeat then
            stopVehicleFly()
            return
        end
        local camera = getCamera()
        if not camera then
            return
        end
        local camCF = camera.CFrame
        local move = Vector3.zero
        local speed = vehicleFlySpeed
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
            speed = vehicleFlyBoost
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            move += camCF.LookVector * speed
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            move -= camCF.LookVector * speed
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            move -= camCF.RightVector * speed
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            move += camCF.RightVector * speed
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            move += Vector3.new(0, speed, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            move += Vector3.new(0, -speed, 0)
        end
        smoothVel = smoothVel:Lerp(move, 0.25)
        if vehicleFlyBodyVel then
            vehicleFlyBodyVel.Velocity = smoothVel
        end
        if vehicleFlyBodyGyro then
            local lookDir = camCF.LookVector
            lookDir = Vector3.new(lookDir.X, 0, lookDir.Z)
            if lookDir.Magnitude > 0.01 then
                local targetCF = CFrame.lookAt(movePart.Position, movePart.Position + lookDir.Unit)
                vehicleFlyBodyGyro.CFrame = vehicleFlyBodyGyro.CFrame:Lerp(targetCF, 0.15)
            end
        end
        flingOnTouch()
    end)
    notify("Vehicle Fly", "An | WASD + Space/Strg | Shift = Boost | Berührung = Fling", 3)
end

stopVehicleFly = function()
    vehicleFlyOn = false
    if vehicleFlyConn then
        vehicleFlyConn:Disconnect()
        vehicleFlyConn = nil
    end
    if vehicleFlyBodyVel then
        vehicleFlyBodyVel:Destroy()
        vehicleFlyBodyVel = nil
    end
    if vehicleFlyBodyGyro then
        vehicleFlyBodyGyro:Destroy()
        vehicleFlyBodyGyro = nil
    end
end

local function applyFullbright()
    Lighting.Brightness = 2
    Lighting.ClockTime = 14
    Lighting.FogEnd = 100000
    Lighting.GlobalShadows = false
    Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
end

local function createPlayerEsp(player)
    local data = {}
    if player.Character then
        local highlight = Instance.new("Highlight")
        highlight.Name = "PlayerESP"
        highlight.Adornee = player.Character
        highlight.FillColor = Color3.fromRGB(255, 60, 60)
        highlight.FillTransparency = 0.7
        highlight.OutlineTransparency = 0
        highlight.Parent = espFolder
        data.Highlight = highlight
        local head = player.Character:FindFirstChild("Head")
        if head then
            local tag = Instance.new("BillboardGui")
            tag.Name = "PlayerTag"
            tag.Size = UDim2.new(0, 100, 0, 30)
            tag.StudsOffset = Vector3.new(0, 2.5, 0)
            tag.AlwaysOnTop = true
            tag.Parent = head
            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(1, 0, 1, 0)
            label.BackgroundTransparency = 1
            label.Font = Enum.Font.GothamBold
            label.TextSize = 14
            label.TextColor3 = Color3.new(1, 1, 1)
            label.TextStrokeTransparency = 0.5
            label.Text = player.Name
            label.Parent = tag
            data.Tag = tag
        end
    end
    return data
end

local function setCharTrans(value)
    local char = getChar()
    if not char then
        return
    end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
            part.Transparency = value
        end
    end
end

local function setVehicleTrans(value)
    local vehicle = getVehicle()
    if not vehicle then
        return
    end
    for _, part in ipairs(vehicle:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Transparency = value
        end
    end
end

local function breakAllJoints(model)
    local count = 0
    for _, joint in ipairs(model:GetDescendants()) do
        if joint:IsA("Motor6D") or joint:IsA("Weld") or joint:IsA("WeldConstraint") then
            pcall(function()
                joint:Destroy()
                count += 1
            end)
        end
    end
    return count
end

local function removeWheels(model)
    local count = 0
    for _, part in ipairs(model:GetDescendants()) do
        if isWheelPart(part) then
            pcall(function()
                part:Destroy()
                count += 1
            end)
        end
    end
    return count
end

local function killEngine(model)
    local seat = model:FindFirstChildWhichIsA("VehicleSeat", true)
    if seat then
        pcall(function()
            seat.MaxSpeed = 0
            seat.Torque = 0
        end)
        return true
    end
    return false
end

local function repairEngine(model)
    local seat = model:FindFirstChildWhichIsA("VehicleSeat", true)
    if seat then
        pcall(function()
            seat.MaxSpeed = seatMaxSpeed
            seat.Torque = seatTorque
        end)
        return true
    end
    return false
end

local function applyDestroyMethod(model)
    breakAllJoints(model)
end

local function trollFlyToggle(value)
    trollFly = value
    if value then
        local root = getRoot()
        if root then
            local bodyVel = Instance.new("BodyVelocity")
            bodyVel.Name = "TrollFly"
            bodyVel.MaxForce = Vector3.new(1e9, 1e9, 1e9)
            bodyVel.Velocity = Vector3.zero
            bodyVel.Parent = root
            trollFlyConn = RunService.RenderStepped:Connect(function()
                if not trollFly then
                    return
                end
                local r = getRoot()
                local camera = getCamera()
                if r and camera then
                    local move = Vector3.zero
                    if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                        move += camera.CFrame.LookVector
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                        move -= camera.CFrame.LookVector
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                        move -= camera.CFrame.RightVector
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                        move += camera.CFrame.RightVector
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                        move += Vector3.new(0, 1, 0)
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                        move += Vector3.new(0, -1, 0)
                    end
                    if move.Magnitude > 0 then
                        bodyVel.Velocity = move.Unit * trollFlySpeed
                    else
                        bodyVel.Velocity = Vector3.zero
                    end
                end
            end)
        end
    else
        if trollFlyConn then
            trollFlyConn:Disconnect()
            trollFlyConn = nil
        end
        local root = getRoot()
        if root then
            local bodyVel = root:FindFirstChild("TrollFly")
            if bodyVel then
                bodyVel:Destroy()
            end
        end
    end
end

local function trollSpinStart()
    trollSpin = true
    local root = getRoot()
    if root then
        trollSpinConn = RunService.Heartbeat:Connect(function()
            if not trollSpin then
                return
            end
            local r = getRoot()
            if r then
                r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(trollSpinSpeed), 0)
            end
        end)
    end
end

local function trollSpinStop()
    trollSpin = false
    if trollSpinConn then
        trollSpinConn:Disconnect()
        trollSpinConn = nil
    end
end

local function trollSpinRandom()
    local root = getRoot()
    if root then
        root.CFrame = root.CFrame * CFrame.Angles(
            math.rad(math.random(-180, 180)),
            math.rad(math.random(-180, 180)),
            math.rad(math.random(-180, 180))
        )
    end
end

local function toggleInvisibility()
    trollInvisible = not trollInvisible
    setCharTrans(trollInvisible and 1 or 0)
    notify("Unsichtbar", trollInvisible and "An" or "Aus")
end

local function loadFly2()
    pcall(function()
        loadstring(game:HttpGet("https://gistpad.com/raw/fly2-by-coolstudios"))()
    end)
end

local function tpOwnCarToMe()
    local vehicle = getOwnVehicle()
    local root = getRoot()
    if vehicle and root then
        local movePart = getMovePart(vehicle)
        if movePart then
            movePart.CFrame = root.CFrame * CFrame.new(0, 5, 10)
            notify("TP", "Auto zu dir")
        end
    end
end

local function ramTargetPlayer()
    local target = Players:FindFirstChild(selectedPlayer)
    if not target or not target.Character then
        notify("Rammen", "Kein Ziel")
        return
    end
    local targetRoot = target.Character:FindFirstChild("HumanoidRootPart")
    if not targetRoot then
        return
    end
    local vehicle = getVehicle()
    if not vehicle then
        notify("Rammen", "Du sitzt in keinem Auto")
        return
    end
    ramRunning = true
    ramLastMode = ramMode
    local movePart = getMovePart(vehicle)
    if movePart then
        local startTime = os.clock()
        task.spawn(function()
            while ramRunning and os.clock() - startTime < ramTimeout do
                if not targetRoot.Parent then
                    break
                end
                local dist = (movePart.Position - targetRoot.Position).Magnitude
                if dist <= ramArriveRange then
                    break
                end
                local direction = (targetRoot.Position - movePart.Position).Unit
                movePart.AssemblyLinearVelocity = direction * ramSpeed
                task.wait(0.05)
            end
            ramRunning = false
        end)
    end
end

local function getFlyDir()
    local camera = getCamera()
    local dir
    if camera then
        dir = camera.CFrame.LookVector
        dir = Vector3.new(dir.X, 0, dir.Z)
    end
    if not dir or dir.Magnitude < 0.05 then
        dir = Vector3.new(0, 1, 0)
    end
    return dir.Unit
end

local function tfDisconnect()
    for _, conn in ipairs(tfConns) do
        pcall(function()
            conn:Disconnect()
        end)
    end
    tfConns = {}
    tfConnsVehicle = nil
end

local function tfResolveTarget(hit)
    if not hit then
        return false
    end
    if tfVehicle and hit:IsDescendantOf(tfVehicle) then
        return false
    end
    local char = hit:FindFirstAncestorOfClass("Model")
    if char and char:FindFirstChildOfClass("Humanoid") then
        return true
    end
    if hit:IsA("BasePart") and not hit.Anchored then
        return true
    end
    return false
end

local function tfAnchor(vehicle)
    for _, part in ipairs(vehicle:GetDescendants()) do
        if part:IsA("BasePart") and not part.Anchored then
            pcall(function()
                part.Anchored = true
            end)
        end
    end
end

local function tfUnanchor(vehicle)
    for _, part in ipairs(vehicle:GetDescendants()) do
        if part:IsA("BasePart") then
            pcall(function()
                part.Anchored = false
            end)
        end
    end
end

local function tfUnanchorChar(char)
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then
            p.Anchored = false
        end
    end
end

local function tfReenter()
    if not autoReenterOn or not tfSeat or not tfSeat.Parent then
        return
    end
    local hum = getHum()
    local char = getChar()
    if not hum or not char then
        return
    end
    task.spawn(function()
        local root = getRoot()
        if root and tfSeat then
            char:PivotTo(tfSeat.CFrame * CFrame.new(0, 1, 0))
        end
        task.wait(0.1)
        pcall(function()
            tfSeat:Sit(hum)
        end)
    end)
end

local function tfReset()
    local char = getChar()
    if char then
        tfUnanchorChar(char)
    end
    if tfVehicle then
        local movePart = getMovePart(tfVehicle)
        if movePart then
            pcall(function()
                movePart.AssemblyLinearVelocity = Vector3.zero
                movePart.AssemblyAngularVelocity = Vector3.zero
            end)
        end
        tfUnanchor(tfVehicle)
    end
    tfReenter()
    tfState = "idle"
    tfTouching = false
    tfContactLost = nil
end

local function tfBind()
    tfDisconnect()
    local vehicle = getVehicle()
    if not vehicle then
        return
    end
    for _, part in ipairs(vehicle:GetDescendants()) do
        if part:IsA("BasePart") then
            local conn = part.Touched:Connect(function(hit)
                if not touchFlingOn then
                    return
                end
                if not tfResolveTarget(hit) then
                    return
                end
                if tfState == "idle" then
                    local hum = getHum()
                    local char = getChar()
                    if hum and char then
                        tfCFrame = char:GetPivot()
                        tfVehicle = vehicle
                        tfSeat = hum.SeatPart
                        pcall(function()
                            hum.Sit = false
                        end)
                        for _, p in ipairs(char:GetDescendants()) do
                            if p:IsA("BasePart") then
                                p.Anchored = true
                            end
                        end
                        task.defer(function()
                            local movePart = getMovePart(vehicle)
                            if movePart then
                                pcall(function()
                                    movePart.Anchored = false
                                    movePart.AssemblyLinearVelocity = getFlyDir() * touchFlingVelocity
                                end)
                                tfState = "velocity"
                                tfVelocityStart = os.clock()
                                tfContactLost = nil
                            end
                        end)
                    end
                end
                tfTouching = true
            end)
            table.insert(tfConns, conn)
        end
    end
    tfConnsVehicle = vehicle
end

local function tfTick()
    if not touchFlingOn then
        return
    end
    local char = getChar()
    local now = os.clock()
    if tfState == "velocity" then
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then
                    p.Velocity = Vector3.zero
                    p.RotVelocity = Vector3.zero
                end
            end
        end
        local movePart = tfVehicle and getMovePart(tfVehicle)
        if movePart and tfTouching then
            tfContactLost = nil
            if now - tfVelocityStart >= touchFlingDuration then
                pcall(function()
                    movePart.AssemblyLinearVelocity = Vector3.zero
                    movePart.AssemblyAngularVelocity = Vector3.zero
                end)
                tfAnchor(tfVehicle)
                tfState = "anchored"
            end
        else
            tfContactLost = tfContactLost or now
            if now - tfContactLost > 0.05 then
                tfReset()
            end
        end
    elseif tfState == "anchored" then
        if not tfTouching then
            tfContactLost = tfContactLost or now
            if now - tfContactLost > 0.05 then
                tfReset()
            end
        else
            tfContactLost = nil
        end
    end
    tfTouching = false
end

local function stopTouchFling()
    touchFlingOn = false
    tfDisconnect()
    tfReset()
    tfVehicle = nil
    tfSeat = nil
end

local function wfResolveTarget(hit)
    if not hit then
        return false
    end
    local myChar = getChar()
    if myChar and (hit == myChar or hit:IsDescendantOf(myChar)) then
        return false
    end
    if hit:IsA("BasePart") and not hit.Anchored then
        return true
    end
    return false
end

local function wfDisconnect()
    for _, conn in ipairs(wfConns) do
        pcall(function()
            conn:Disconnect()
        end)
    end
    wfConns = {}
    wfConnsChar = nil
end

local function wfBind()
    wfDisconnect()
    local char = getChar()
    if not char then
        return
    end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            local conn = part.Touched:Connect(function(hit)
                if not walkFlingOn then
                    return
                end
                if not wfResolveTarget(hit) then
                    return
                end
                local now = os.clock()
                if wfTargetPart == nil or now - wfStart > touchFlingDuration then
                    local targetPart = hit
                    local model = hit:FindFirstAncestorOfClass("Model")
                    if model and model:FindFirstChildOfClass("Humanoid") then
                        targetPart = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
                    end
                    local dir = getFlyDir()
                    pcall(function()
                        targetPart.AssemblyLinearVelocity = dir * touchFlingVelocity
                    end)
                    wfTargetPart = targetPart
                    local root = getRoot()
                    if root then
                        pcall(function()
                            root.AssemblyLinearVelocity = dir * touchFlingVelocity
                        end)
                    end
                    wfStart = now
                end
                wfTouching = true
                wfContactLost = nil
            end)
            table.insert(wfConns, conn)
        end
    end
    wfConnsChar = char
end

local function wfReset()
    if wfTargetPart then
        pcall(function()
            wfTargetPart.AssemblyLinearVelocity = Vector3.zero
            wfTargetPart.AssemblyAngularVelocity = Vector3.zero
        end)
    end
    local root = getRoot()
    if root then
        pcall(function()
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end)
    end
    wfTargetPart = nil
    wfTouching = false
    wfContactLost = nil
end

local function wfTick()
    if not walkFlingOn then
        return
    end
    local now = os.clock()
    if wfTargetPart then
        if wfTouching then
            wfContactLost = nil
            if now - wfStart >= touchFlingDuration then
                wfReset()
            end
        else
            wfContactLost = wfContactLost or now
            if now - wfContactLost > 0.05 then
                wfReset()
            end
        end
        wfTouching = false
    end
end

local function stopWalkFling()
    walkFlingOn = false
    wfDisconnect()
    wfReset()
end

local function stopVehicleNoclip()
    vehicleNoclipOn = false
    local vehicle = getVehicle()
    if vehicle then
        for _, part in ipairs(vehicle:GetDescendants()) do
            if part:IsA("BasePart") and not isWheelPart(part) then
                pcall(function()
                    part.CanCollide = true
                end)
            end
        end
    end
end

InfoTab:CreateParagraph({
    Title = "Universal Turbo v8.4.1",
    Content = "by CoolStudios"
})

InfoTab:CreateParagraph({
    Title = "Hotkeys",
    Content = "B = Rammen | H = Auto zu dir | C = Objekte | V = WalkFly | M = Masse | N = Anti Überfahren | X = Panik | L = Fly2 | K = Zerstören | F = Boost | G = Bremse | Shift+P = Freecam | J = Vehicle Fly | T = Touch Fling | Y = Walk Fling | U = Vehicle Noclip"
})

SchutzTab:CreateToggle({
    Name = "Godmode",
    CurrentValue = false,
    Callback = function(value)
        godmode = value
    end
})

SchutzTab:CreateToggle({
    Name = "Anti Sit",
    CurrentValue = false,
    Callback = function(value)
        antiSit = value
    end
})

SchutzTab:CreateToggle({
    Name = "Anti Void",
    CurrentValue = false,
    Callback = function(value)
        antiVoid = value
    end
})

SchutzTab:CreateToggle({
    Name = "Anti AFK",
    CurrentValue = true,
    Callback = function(value)
        antiAfk = value
    end
})

SchutzTab:CreateToggle({
    Name = "Anti Taser",
    CurrentValue = false,
    Callback = function(value)
        antiTaser = value
    end
})

SchutzTab:CreateToggle({
    Name = "Anti Network Pause",
    CurrentValue = true,
    Callback = function(value)
        antiNetPause = value
    end
})

MoveTab:CreateToggle({
    Name = "Speed",
    CurrentValue = false,
    Callback = function(value)
        speedOn = value
        local hum = getHum()
        if hum then
            hum.WalkSpeed = value and currentSpeed or 16
        end
    end
})

MoveTab:CreateSlider({
    Name = "Speed Wert",
    Range = {16, 300},
    Increment = 1,
    CurrentValue = 16,
    Callback = function(value)
        currentSpeed = value
        if speedOn then
            local hum = getHum()
            if hum then
                hum.WalkSpeed = value
            end
        end
    end
})

MoveTab:CreateToggle({
    Name = "Noclip",
    CurrentValue = false,
    Callback = function(value)
        noclipOn = value
    end
})

MoveTab:CreateToggle({
    Name = "Infinite Jump",
    CurrentValue = false,
    Callback = function(value)
        infJump = value
    end
})

MoveTab:CreateToggle({
    Name = "Click TP (Mitteltaste)",
    CurrentValue = false,
    Callback = function(value)
        clickFootTP = value
    end
})

MoveTab:CreateToggle({
    Name = "WalkFly (V)",
    CurrentValue = false,
    Callback = function(value)
        if value then
            startWalkFly()
        else
            stopWalkFly()
        end
    end
})

MoveTab:CreateSlider({
    Name = "WalkFly Speed",
    Range = {20, 200},
    Increment = 5,
    CurrentValue = 60,
    Callback = function(value)
        walkFlySpeed = value
    end
})

MoveTab:CreateToggle({
    Name = "Freecam (Shift+P)",
    CurrentValue = false,
    Callback = function(value)
        if value then
            startFreecam()
        else
            stopFreecam()
        end
    end
})

MoveTab:CreateSlider({
    Name = "Freecam Speed",
    Range = {20, 200},
    Increment = 5,
    CurrentValue = 60,
    Callback = function(value)
        freecamSpeed = value
    end
})

KraftTab:CreateToggle({
    Name = "Masse (M)",
    CurrentValue = false,
    Callback = function(value)
        massOn = value
        applyMass(value)
    end
})

KraftTab:CreateSlider({
    Name = "Masse Dichte",
    Range = {1, 100},
    Increment = 1,
    CurrentValue = 20,
    Callback = function(value)
        massDensity = value
        if massOn then
            applyMass(true)
        end
    end
})

KraftTab:CreateToggle({
    Name = "Heavy Body",
    CurrentValue = false,
    Callback = function(value)
        heavyBodyOn = value
        applyHeavyBody(value)
    end
})

KraftTab:CreateSlider({
    Name = "Heavy Body Dichte",
    Range = {10, 500},
    Increment = 10,
    CurrentValue = 100,
    Callback = function(value)
        heavyBodyDensity = value
        if heavyBodyOn then
            applyHeavyBody(true)
        end
    end
})

KraftTab:CreateToggle({
    Name = "Anti Überfahren (N)",
    CurrentValue = false,
    Callback = function(value)
        antiRunOverOn = value
    end
})

KraftTab:CreateSlider({
    Name = "Anti Überfahren Radius",
    Range = {10, 100},
    Increment = 5,
    CurrentValue = 30,
    Callback = function(value)
        antiRunOverRange = value
    end
})

KraftTab:CreateToggle({
    Name = "Autos wegschleudern bei Berührung",
    CurrentValue = false,
    Callback = function(value)
        launchCarsOnTouch = value
    end
})

KraftTab:CreateSlider({
    Name = "Launch Power",
    Range = {100, 5000},
    Increment = 50,
    CurrentValue = 800,
    Callback = function(value)
        launchPower = value
    end
})

FahrzeugTab:CreateToggle({
    Name = "Vehicle Fly (J)",
    CurrentValue = false,
    Callback = function(value)
        if value then
            startVehicleFly()
        else
            stopVehicleFly()
        end
    end
})

FahrzeugTab:CreateSlider({
    Name = "Fly Speed",
    Range = {100, 2000},
    Increment = 50,
    CurrentValue = 500,
    Callback = function(value)
        vehicleFlySpeed = value
    end
})

FahrzeugTab:CreateSlider({
    Name = "Boost Speed (Shift)",
    Range = {500, 5000},
    Increment = 100,
    CurrentValue = 1500,
    Callback = function(value)
        vehicleFlyBoost = value
    end
})

FahrzeugTab:CreateToggle({
    Name = "Fling bei Berührung",
    CurrentValue = true,
    Callback = function(value)
        vehicleFlingOnTouch = value
    end
})

FahrzeugTab:CreateSlider({
    Name = "Fling Power",
    Range = {1000, 20000},
    Increment = 500,
    CurrentValue = 5000,
    Callback = function(value)
        vehicleFlingPower = value
    end
})

FahrzeugTab:CreateToggle({
    Name = "Vehicle Noclip (U)",
    CurrentValue = false,
    Callback = function(value)
        if value then
            vehicleNoclipOn = true
        else
            stopVehicleNoclip()
        end
    end
})

FahrzeugTab:CreateParagraph({
    Title = "Touch Fling (T)",
    Content = "Bei Beruehrung von Spieler/Auto: du wirst aus dem Sitz geholt und eingefroren, das Auto bekommt Velocity. Nach der Dauer oder Kontaktende: Velocity 0, Reset und du steigst automatisch wieder ein."
})

FahrzeugTab:CreateToggle({
    Name = "Touch Fling (T)",
    CurrentValue = false,
    Callback = function(value)
        if value then
            touchFlingOn = true
        else
            stopTouchFling()
        end
    end
})

FahrzeugTab:CreateToggle({
    Name = "Auto wieder einsteigen",
    CurrentValue = true,
    Callback = function(value)
        autoReenterOn = value
    end
})

FahrzeugTab:CreateParagraph({
    Title = "Walk Fling (Y)",
    Content = "Triffst du beim Laufen etwas, fliegst DU zusammen mit dem Ziel weg. Nach der Dauer oder Kontaktende wird alles auf 0 gesetzt."
})

FahrzeugTab:CreateToggle({
    Name = "Walk Fling (Y)",
    CurrentValue = false,
    Callback = function(value)
        if value then
            walkFlingOn = true
        else
            stopWalkFling()
        end
    end
})

FahrzeugTab:CreateSlider({
    Name = "Fling Velocity (T/Y)",
    Range = {100, 5000},
    Increment = 100,
    CurrentValue = 1300,
    Callback = function(value)
        touchFlingVelocity = value
    end
})

FahrzeugTab:CreateSlider({
    Name = "Velocity Dauer (T/Y)",
    Range = {0.01, 0.5},
    Increment = 0.01,
    CurrentValue = 0.1,
    Callback = function(value)
        touchFlingDuration = value
    end
})

FahrzeugTab:CreateToggle({
    Name = "Vehicle Hover",
    CurrentValue = false,
    Callback = function(value)
        vehicleHoverOn = value
    end
})

FahrzeugTab:CreateSlider({
    Name = "Hover Höhe",
    Range = {1, 20},
    Increment = 1,
    CurrentValue = 6,
    Callback = function(value)
        vehicleHoverHeight = value
    end
})

FahrzeugTab:CreateToggle({
    Name = "Vehicle Unsichtbar",
    CurrentValue = false,
    Callback = function(value)
        vehicleInvisibleOn = value
        setVehicleTrans(value and 1 or 0)
    end
})

FahrzeugTab:CreateSlider({
    Name = "Boost Power (F)",
    Range = {50, 1000},
    Increment = 10,
    CurrentValue = 300,
    Callback = function(value)
        vehicleBoostPower = value
    end
})

FahrzeugTab:CreateParagraph({
    Title = "Vehicle Fly + Fling",
    Content = "BodyVelocity 9e9 + BodyGyro. Auto schaut immer in Kamera-Richtung. WASD + Space/Strg | Shift = Boost. Berührung mit Auto/Spieler = Fling."
})

FahrzeugTab:CreateButton({
    Name = "Fly stoppen",
    Callback = function()
        stopVehicleFly()
        notify("Vehicle Fly", "Gestoppt")
    end
})

FahrzeugTab:CreateButton({
    Name = "Auto zu mir (H)",
    Callback = tpOwnCarToMe
})

RammenTab:CreateToggle({
    Name = "Auto Rammen",
    CurrentValue = false,
    Callback = function(value)
        if value then
            ramTargetPlayer()
        else
            ramRunning = false
        end
    end
})

RammenTab:CreateSlider({
    Name = "Ram Speed",
    Range = {50, 1000},
    Increment = 10,
    CurrentValue = 300,
    Callback = function(value)
        ramSpeed = value
    end
})

RammenTab:CreateSlider({
    Name = "Ram Timeout",
    Range = {5, 30},
    Increment = 1,
    CurrentValue = 15,
    Callback = function(value)
        ramTimeout = value
    end
})

RammenTab:CreateButton({
    Name = "Jetzt rammen (B)",
    Callback = ramTargetPlayer
})

ZerstoerTab:CreateParagraph({
    Title = "Zerstören",
    Content = "Nur lokal sichtbar wenn du nicht im Auto sitzt. Wenn du drin sitzt — dann sieht es jeder."
})

ZerstoerTab:CreateButton({
    Name = "Eigenes Auto: zerstören (Joints)",
    Callback = function()
        local vehicle = getVehicle()
        if vehicle then
            local count = breakAllJoints(vehicle)
            notify("Zerstören", count .. " Joints zerstört")
        else
            notify("Zerstören", "Du sitzt in keinem Auto")
        end
    end
})

ZerstoerTab:CreateButton({
    Name = "Eigenes Auto: Räder abwerfen",
    Callback = function()
        local vehicle = getVehicle()
        if vehicle then
            local count = removeWheels(vehicle)
            notify("Räder", count .. " Räder abgeworfen")
        else
            notify("Räder", "Du sitzt in keinem Auto")
        end
    end
})

ZerstoerTab:CreateButton({
    Name = "Eigenes Auto: Engine kill",
    Callback = function()
        local vehicle = getVehicle()
        if vehicle then
            local ok = killEngine(vehicle)
            notify("Engine", ok and "Engine zerstört" or "Kein VehicleSeat gefunden")
        else
            notify("Engine", "Du sitzt in keinem Auto")
        end
    end
})

ZerstoerTab:CreateButton({
    Name = "Eigenes Auto: Engine reparieren",
    Callback = function()
        local vehicle = getVehicle()
        if vehicle then
            local ok = repairEngine(vehicle)
            notify("Engine", ok and "Engine repariert" or "Kein VehicleSeat gefunden")
        else
            notify("Engine", "Du sitzt in keinem Auto")
        end
    end
})

ZerstoerTab:CreateButton({
    Name = "Eigenes Auto: Teile abwerfen",
    Callback = function()
        local vehicle = getVehicle()
        if vehicle then
            for _, part in ipairs(vehicle:GetDescendants()) do
                if part:IsA("BasePart") and not part.Anchored then
                    pcall(function()
                        part.AssemblyAngularVelocity = Vector3.new(
                            math.random(-80, 80),
                            math.random(-80, 80),
                            math.random(-80, 80)
                        )
                    end)
                end
            end
            notify("Teile", "Alle Teile abgeworfen")
        else
            notify("Teile", "Du sitzt in keinem Auto")
        end
    end
})

ZerstoerTab:CreateButton({
    Name = "Eigenes Auto: Scheiben zerschießen",
    Callback = function()
        local vehicle = getVehicle()
        if vehicle then
            local count = 0
            for _, part in ipairs(vehicle:GetDescendants()) do
                local name = string.lower(part.Name)
                if part:IsA("BasePart")
                    and (string.find(name, "window") or string.find(name, "glass") or string.find(name, "scheibe")) then
                    pcall(function()
                        part:Destroy()
                        count += 1
                    end)
                end
            end
            notify("Scheiben", count .. " Scheiben zerstört")
        else
            notify("Scheiben", "Du sitzt in keinem Auto")
        end
    end
})

ObjekteTab:CreateParagraph({
    Title = "Objekte schieben",
    Content = "LMB = weg | RMB = her | C = an/aus"
})

ObjekteTab:CreateToggle({
    Name = "Objekte schieben (LMB/RMB)",
    CurrentValue = false,
    Callback = function(value)
        pushObjects = value
        notify("Objekte schieben", value and "LMB = weg | RMB = her" or "Aus")
    end
})

ObjekteTab:CreateSlider({
    Name = "Schiebe-Stärke",
    Range = {20, 10000},
    Increment = 10,
    CurrentValue = 1000,
    Callback = function(value)
        pushPower = value
    end
})

ObjekteTab:CreateSlider({
    Name = "Reichweite",
    Range = {50, 500},
    Increment = 10,
    CurrentValue = 160,
    Callback = function(value)
        aimRange = value
    end
})

ObjekteTab:CreateSlider({
    Name = "Tween Dauer",
    Range = {0.4, 6},
    Increment = 0.1,
    CurrentValue = 1.4,
    Callback = function(value)
        tweenTime = value
    end
})

ObjekteTab:CreateButton({
    Name = "Objekt zum Spieler gleiten",
    Callback = function()
        local target = Players:FindFirstChild(selectedPlayer)
        local object = getAimedObject()
        if object and target and target.Character then
            local targetRoot = target.Character:FindFirstChild("HumanoidRootPart")
            if targetRoot then
                tweenObject(object, targetRoot.CFrame * CFrame.new(0, 5, 12))
            end
        end
    end
})

ObjekteTab:CreateButton({
    Name = "Objekt hochschleudern",
    Callback = function()
        local object = getAimedObject()
        if object then
            local movePart = getMovePart(object)
            if movePart then
                pcall(function()
                    movePart.AssemblyLinearVelocity = Vector3.new(0, pushPower, 0)
                    movePart.AssemblyAngularVelocity = Vector3.new(math.random(-50, 50), math.random(-50, 50), math.random(-50, 50))
                end)
            end
        end
    end
})

ObjekteTab:CreateButton({
    Name = "Tween stoppen",
    Callback = function()
        stopMove()
    end
})

local dropdown = SpielerTab:CreateDropdown({
    Name = "Spieler",
    Options = {"Niemand"},
    CurrentOption = {"Niemand"},
    MultipleOptions = false,
    Callback = function(option)
        if type(option) == "table" then
            selectedPlayer = option[1] or "Niemand"
        else
            selectedPlayer = option
        end
    end
})

local function refreshPlayers()
    local list = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            table.insert(list, player.Name)
        end
    end
    if #list == 0 then
        list = {"Niemand"}
    end
    pcall(function()
        dropdown:Refresh(list)
    end)
    if not table.find(list, selectedPlayer) then
        selectedPlayer = "Niemand"
    end
end

SpielerTab:CreateButton({
    Name = "Liste aktualisieren",
    Callback = refreshPlayers
})

SpielerTab:CreateButton({
    Name = "Spectate",
    Callback = function()
        startSpectate(Players:FindFirstChild(selectedPlayer))
    end
})

SpielerTab:CreateButton({
    Name = "Spectate aus",
    Callback = function()
        stopSpectate()
    end
})

SpielerTab:CreateButton({
    Name = "TP zu Spieler",
    Callback = function()
        local target = Players:FindFirstChild(selectedPlayer)
        if target and target.Character then
            local targetRoot = target.Character:FindFirstChild("HumanoidRootPart")
            local root = getRoot()
            if targetRoot and root then
                root.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
            end
        end
    end
})

VisualTab:CreateToggle({
    Name = "Fullbright",
    CurrentValue = false,
    Callback = function(value)
        fullbright = value == true
        if fullbright then
            applyFullbright()
        else
            Lighting.Brightness = 1
            Lighting.FogEnd = 1000
            Lighting.GlobalShadows = true
        end
    end
})

VisualTab:CreateSlider({
    Name = "FOV",
    Range = {50, 120},
    Increment = 1,
    CurrentValue = 70,
    Callback = function(value)
        currentFOV = value
    end
})

VisualTab:CreateToggle({
    Name = "Spieler ESP",
    CurrentValue = false,
    Callback = function(value)
        espOn = value
        if not value then
            espFolder:ClearAllChildren()
        end
    end
})

VisualTab:CreateToggle({
    Name = "Fahrzeug ESP",
    CurrentValue = false,
    Callback = function(value)
        vehicleEspOn = value
        if not value then
            vehicleEspFolder:ClearAllChildren()
        end
    end
})

ExtraTab:CreateButton({
    Name = "Rejoin",
    Callback = function()
        pcall(function()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end)
    end
})

ExtraTab:CreateButton({
    Name = "Fly2 laden",
    Callback = loadFly2
})

TrollTab:CreateToggle({
    Name = "Fly",
    CurrentValue = false,
    Callback = function(value)
        if value then
            stopWalkFly()
        end
        trollFlyToggle(value)
    end
})

TrollTab:CreateToggle({
    Name = "Spin",
    CurrentValue = false,
    Callback = function(value)
        if value then
            trollSpinStart()
        else
            trollSpinStop()
        end
    end
})

TrollTab:CreateButton({
    Name = "Troll Unsichtbar toggeln",
    Callback = toggleInvisibility
})

TrollTab:CreateButton({
    Name = "Troll Zufälliges Drehen",
    Callback = trollSpinRandom
})

UserInputService.InputBegan:Connect(function(input, processed)
    if processed then
        return
    end
    if input.KeyCode == Enum.KeyCode.C then
        pushObjects = not pushObjects
        notify("Objekte schieben", pushObjects and "An | LMB = weg | RMB = her" or "Aus", 3)
    end
    if input.KeyCode == Enum.KeyCode.V then
        if walkFlyOn then
            stopWalkFly()
            notify("WalkFly", "Aus")
        else
            startWalkFly()
        end
    end
    if input.KeyCode == Enum.KeyCode.M then
        massOn = not massOn
        applyMass(massOn)
        notify("Masse", massOn and ("An | Dichte " .. massDensity) or "Aus")
    end
    if input.KeyCode == Enum.KeyCode.N then
        antiRunOverOn = not antiRunOverOn
        notify("Anti Überfahren", antiRunOverOn and "An | Autos bremsen in deiner Nähe" or "Aus")
    end
    if input.KeyCode == Enum.KeyCode.L then
        loadFly2()
    end
    if input.KeyCode == Enum.KeyCode.B then
        ramTargetPlayer()
    end
    if input.KeyCode == Enum.KeyCode.J then
        if vehicleFlyOn then
            stopVehicleFly()
            notify("Vehicle Fly", "Aus")
        else
            startVehicleFly()
        end
    end
    if input.KeyCode == Enum.KeyCode.T then
        if touchFlingOn then
            stopTouchFling()
            notify("Touch Fling", "Aus", 3)
        else
            touchFlingOn = true
            notify("Touch Fling", "An", 3)
        end
    end
    if input.KeyCode == Enum.KeyCode.Y then
        if walkFlingOn then
            stopWalkFling()
            notify("Walk Fling", "Aus", 3)
        else
            walkFlingOn = true
            notify("Walk Fling", "An", 3)
        end
    end
    if input.KeyCode == Enum.KeyCode.U then
        if vehicleNoclipOn then
            stopVehicleNoclip()
            notify("Vehicle Noclip", "Aus", 3)
        else
            vehicleNoclipOn = true
            notify("Vehicle Noclip", "An", 3)
        end
    end
    if input.KeyCode == Enum.KeyCode.F then
        local vehicle = getVehicle()
        local movePart = vehicle and getMovePart(vehicle)
        local camera = getCamera()
        if movePart and camera then
            pcall(function()
                movePart.AssemblyLinearVelocity = camera.CFrame.LookVector * vehicleBoostPower
            end)
        end
    end
    if input.KeyCode == Enum.KeyCode.G then
        local vehicle = getVehicle()
        if vehicle then
            zeroVel(vehicle)
        end
    end
    if input.KeyCode == Enum.KeyCode.X then
        stopNearbyCars()
        notify("Panik", "Alle Autos in Nähe gestoppt")
    end
    if input.KeyCode == Enum.KeyCode.K then
        local vehicle = getVehicle()
        if vehicle then
            applyDestroyMethod(vehicle)
            notify("Zerstören", "Eigenes Auto zerstört")
        else
            notify("Zerstören", "Du sitzt in keinem Auto")
        end
    end
    if input.KeyCode == Enum.KeyCode.H then
        tpOwnCarToMe()
    end
    if input.KeyCode == Enum.KeyCode.P and UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
        if freecamOn then
            stopFreecam()
        else
            startFreecam()
        end
    end
    if input.UserInputType == Enum.UserInputType.MouseButton3 and not freecamOn then
        if clickFootTP then
            local mouse = LocalPlayer:GetMouse()
            local root = getRoot()
            if mouse.Hit and root then
                root.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))
            end
        end
    end
end)

UserInputService.JumpRequest:Connect(function()
    if freecamOn or walkFlyOn or vehicleFlyOn then
        return
    end
    if infJump then
        local hum = getHum()
        if hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    if vehicleFlyOn then
        stopVehicleFly()
    end
    if massOn then
        applyMass(true)
    end
    if heavyBodyOn then
        applyHeavyBody(true)
    end
    if trollInvisible then
        setCharTrans(1)
    end
    if speedOn and not freecamOn and not walkFlyOn then
        local hum = getHum()
        if hum then
            hum.WalkSpeed = currentSpeed
        end
    end
end)

local aimAccum = 0
local lastAimedObject = nil
local playerEspCache = {}

RunService.Heartbeat:Connect(function(dt)
    local hum = getHum()
    local root = getRoot()
    local camera = getCamera()
    local currentVehicle = getVehicle()
    if currentVehicle then
        lastVehicle = currentVehicle
    end
    specGui.Enabled = spectating
    if fullbright then
        applyFullbright()
    end
    if godmode and hum then
        pcall(function()
            hum.Health = math.max(hum.Health, hum.MaxHealth)
        end)
    end
    if antiTaser and hum then
        hum.PlatformStand = false
    end
    if antiSit and hum and hum.Sit and not hum.SeatPart then
        hum.Sit = false
    end
    if antiVoid and root and root.Position.Y < -50 and not freecamOn then
        root.CFrame = CFrame.new(0, 50, 0)
    end
    if speedOn and hum and not hum.SeatPart and not freecamOn and not walkFlyOn then
        hum.WalkSpeed = currentSpeed
    end
    if camera then
        camera.FieldOfView = currentFOV
    end
    if trollInvisible then
        setCharTrans(1)
    end
    if vehicleInvisibleOn then
        setVehicleTrans(1)
    end
    if freecamOn and root and freezeCFrame then
        root.Anchored = true
        root.CFrame = freezeCFrame
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end
    if antiRunOverOn and not freecamOn and not ramRunning then
        stopNearbyCars()
    end
    if launchCarsOnTouch and not freecamOn and not ramRunning then
        checkCarTouch()
    end
    if touchFlingOn then
        local vehicle = getVehicle()
        if vehicle and vehicle ~= tfConnsVehicle then
            tfBind()
        end
        tfTick()
    end
    if walkFlingOn then
        local char = getChar()
        if char and char ~= wfConnsChar then
            wfBind()
        end
        wfTick()
    end
    if vehicleNoclipOn then
        local vehicle = getVehicle()
        if vehicle then
            for _, part in ipairs(vehicle:GetDescendants()) do
                if part:IsA("BasePart") and not isWheelPart(part) and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end
    end
    if vehicleHoverOn and getSeat() and not ramRunning then
        local vehicle = getVehicle()
        local movePart = vehicle and getMovePart(vehicle)
        if movePart then
            local rayParams = RaycastParams.new()
            rayParams.FilterType = Enum.RaycastFilterType.Exclude
            local exclude = { vehicle, espFolder, vehicleEspFolder }
            local char = getChar()
            if char then
                table.insert(exclude, char)
            end
            rayParams.FilterDescendantsInstances = exclude
            local result = workspace:Raycast(
                movePart.Position,
                Vector3.new(0, -(vehicleHoverHeight + 5), 0),
                rayParams
            )
            if result then
                local vel = movePart.AssemblyLinearVelocity
                local height = movePart.Position.Y - result.Position.Y
                if height < vehicleHoverHeight then
                    vel = Vector3.new(vel.X, (vehicleHoverHeight - height) * 10, vel.Z)
                else
                    vel = Vector3.new(vel.X, math.min(vel.Y, 0), vel.Z)
                end
                pcall(function()
                    movePart.AssemblyLinearVelocity = vel
                end)
            end
        end
    end
    if pushObjects and not ramRunning then
        aimAccum += dt
        if aimAccum >= 0.1 then
            aimAccum = 0
            lastAimedObject = getAimedObject()
            aimedName = lastAimedObject and lastAimedObject.Name or "-"
        end
        local object = lastAimedObject
        if object then
            aimLab.Text = "Ziel: " .. object.Name .. " | LMB weg | RMB her"
        else
            aimLab.Text = "Kein Objekt im Fadenkreuz"
        end
        local lmb = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
        local rmb = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
        if object and (lmb or rmb) then
            local movePart = getMovePart(object)
            if movePart and camera then
                local direction = camera.CFrame.LookVector
                if rmb then
                    direction = -direction
                end
                pcall(function()
                    movePart.AssemblyLinearVelocity = direction.Unit * pushPower
                    movePart.AssemblyAngularVelocity = Vector3.zero
                end)
            end
        end
    elseif ramRunning then
        aimLab.Text = "RAMMEN läuft... | Modus: " .. ramLastMode
    elseif vehicleFlyOn then
        aimLab.Text = "Vehicle Fly | WASD + Space/Strg | Shift = Boost | Berührung = Fling"
    elseif touchFlingOn then
        aimLab.Text = "Touch Fling aktiv | Auto beruehren zum Flingen"
    elseif walkFlingOn then
        aimLab.Text = "Walk Fling aktiv | In Spieler/Teile laufen"
    elseif antiRunOverOn then
        aimLab.Text = "Anti Überfahren aktiv | Radius " .. antiRunOverRange
    elseif walkFlyOn then
        aimLab.Text = "WalkFly | WASD + Space/Strg"
    else
        aimLab.Text = freecamOn and "Freecam" or ""
    end
end)

RunService.Stepped:Connect(function()
    if noclipOn then
        local char = getChar()
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end
end)

task.spawn(function()
    while task.wait(2) do
        if antiNetPause then
            destroyNetworkPause()
        end
        if espOn then
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    local existing = playerEspCache[player]
                    if not existing
                        or not existing.Highlight
                        or not existing.Highlight.Parent
                        or existing.Highlight.Adornee ~= player.Character
                        or not existing.Tag
                        or not existing.Tag.Parent then
                        if existing then
                            if existing.Highlight then
                                existing.Highlight:Destroy()
                            end
                            if existing.Tag then
                                existing.Tag:Destroy()
                            end
                        end
                        playerEspCache[player] = createPlayerEsp(player)
                    end
                end
            end
            for player, data in pairs(playerEspCache) do
                if not player.Parent or not player.Character or not espOn then
                    if data then
                        if data.Highlight then
                            data.Highlight:Destroy()
                        end
                        if data.Tag then
                            data.Tag:Destroy()
                        end
                    end
                    playerEspCache[player] = nil
                end
            end
        else
            for player, data in pairs(playerEspCache) do
                if data then
                    if data.Highlight then
                        data.Highlight:Destroy()
                    end
                    if data.Tag then
                        data.Tag:Destroy()
                    end
                end
            end
            playerEspCache = {}
            espFolder:ClearAllChildren()
        end
        if vehicleEspOn then
            vehicleEspFolder:ClearAllChildren()
            for _, vehicle in ipairs(getAllVehicles()) do
                if vehicle.Parent then
                    local highlight = Instance.new("Highlight")
                    highlight.Name = "VehicleESP"
                    highlight.Adornee = vehicle
                    highlight.FillColor = Color3.fromRGB(255, 170, 40)
                    highlight.FillTransparency = 0.7
                    highlight.OutlineTransparency = 0
                    highlight.Parent = vehicleEspFolder
                end
            end
        else
            vehicleEspFolder:ClearAllChildren()
        end
        if antiAfk and not afkConn then
            afkConn = LocalPlayer.Idled:Connect(function()
                pcall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton2(Vector2.new())
                end)
            end)
        end
        if antiAfk == false and afkConn then
            afkConn:Disconnect()
            afkConn = nil
        end
    end
end)

refreshPlayers()

notify(
    "Universal Turbo v8.4.1",
    "Geladen | B = Rammen | H = Auto zu dir | C = Objekte | V = WalkFly | M = Masse | N = Anti Überfahren | X = Panik | L = Fly2 | K = Zerstören | F = Boost | G = Bremse | J = Vehicle Fly | T = Touch Fling | Y = Walk Fling | U = Vehicle Noclip | Shift+P Freecam",
    5
)